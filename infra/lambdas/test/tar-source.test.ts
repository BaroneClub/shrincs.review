import { existsSync, mkdtempSync, readdirSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { randomBytes } from "node:crypto";
import { gzipSync } from "node:zlib";
import { afterEach, describe, expect, it } from "vitest";
import { ArchiveCheckout, OverlayArchiveCheckout } from "../hygiene/archive-checkout.ts";
import { HeadTrees, HYGIENE_SPOOL_TAR_LIMITS, makeGithubPort, type TrustedConfig } from "../hygiene/adapters.ts";
import type { GitHubClient } from "../lib/github.ts";
import { DEFAULT_TAR_LIMITS, extractTarGz } from "../lib/tar.ts";

const dirs: string[] = [];
afterEach(() => dirs.splice(0).forEach((d) => rmSync(d, { recursive: true, force: true })));
const scratch = () => {
  const d = mkdtempSync(join(tmpdir(), "tar-source-"));
  dirs.push(d);
  return d;
};

/** Yields `chunks` one at a time and records how many were pulled and whether the source was closed. */
function source(chunks: () => Iterator<Buffer>) {
  const s = { pulled: 0, closed: false };
  const iterable = {
    async *[Symbol.asyncIterator]() {
      const it = chunks();
      try {
        for (let r = it.next(); !r.done; r = it.next()) {
          s.pulled++;
          yield r.value;
        }
      } finally {
        s.closed = true;
      }
    },
  };
  return { s, iterable };
}

const settle = () => new Promise((resolve) => setTimeout(resolve, 50));

describe("extractTarGz stops reading its source after a failure", () => {
  it("when the input is not gzip", async () => {
    const chunk = Buffer.alloc(64 * 1024, 0x41);
    const { s, iterable } = source(function* () {
      for (let i = 0; i < 10_000; i++) yield chunk;
    });
    await expect(extractTarGz(iterable, scratch())).rejects.toThrow();
    await settle();
    expect(s.closed).toBe(true);
    expect(s.pulled).toBeLessThan(100);
  });

  it("when a limit inside the parser is exceeded", async () => {
    // Incompressible, so most of the compressed stream is still unread when the decompressed limit trips.
    const gz = gzipSync(randomBytes(4 * 1024 * 1024));
    const slice = 16 * 1024;
    const total = Math.ceil(gz.length / slice);
    const { s, iterable } = source(function* () {
      for (let i = 0; i < gz.length; i += slice) yield gz.subarray(i, i + slice);
    });
    await expect(extractTarGz(iterable, scratch(), { ...DEFAULT_TAR_LIMITS, maxTotalBytes: 64 * 1024 })).rejects.toThrow(/decompressed stream limit/);
    await settle();
    expect(s.closed).toBe(true);
    expect(s.pulled).toBeLessThan(total / 4);
  });
});

describe("default limits (2026-12-24: main passed 2 GiB unpacked / ~312k tar entries / 422 MiB compressed)", () => {
  it("leave the content repository room to grow, and fit the disk of the Lambdas that unpack it", () => {
    const MiB = 1024 * 1024;
    expect(DEFAULT_TAR_LIMITS.maxCompressedBytes).toBe(2 * 1024 * MiB);
    expect(DEFAULT_TAR_LIMITS.maxTotalBytes).toBe(4 * 1024 * MiB);
    expect(DEFAULT_TAR_LIMITS.maxEntries).toBe(4_000_000);
    expect(DEFAULT_TAR_LIMITS.maxFileBytes).toBe(20 * MiB);
    // Room to grow over main on 2026-12-24 (e402017: 2,149,611,520 bytes unpacked, 442,798,264 compressed, ~312k entries).
    expect(DEFAULT_TAR_LIMITS.maxTotalBytes).toBeGreaterThanOrEqual(1.8 * 2_149_611_520);
    expect(DEFAULT_TAR_LIMITS.maxCompressedBytes).toBeGreaterThanOrEqual(4 * 442_798_264);
    expect(DEFAULT_TAR_LIMITS.maxEntries).toBeGreaterThanOrEqual(10 * 312_000);

    const tf = readFileSync(new URL("../../modules/github-app-broker/main.tf", import.meta.url), "utf8");
    const m = /lookup\(\{ hygiene = (\d+), sweeper = (\d+) \}, each\.key, 512\)/.exec(tf);
    expect(m, "ephemeral_storage sizes").not.toBeNull();
    const [hygieneMiB, sweeperMiB] = m!.slice(1).map(Number);
    // hygiene streams full trees into a zstd block-compressed spool; sweeper uses a selective disk path filter.
    expect(hygieneMiB! * MiB).toBeGreaterThanOrEqual(2 * DEFAULT_TAR_LIMITS.maxTotalBytes);
    expect(sweeperMiB! * MiB).toBeGreaterThanOrEqual(DEFAULT_TAR_LIMITS.maxTotalBytes);
  });
});

function tarEntry(name: string, data: string | Buffer, type = "0", mode = "0000644"): Buffer {
  const body = typeof data === "string" ? Buffer.from(data, "utf8") : data;
  const h = Buffer.alloc(512);
  h.write(name, 0, 100, "utf8");
  h.write(`${mode}\0`, 100, 8, "ascii");
  h.write("0000000\0", 108, 8, "ascii");
  h.write("0000000\0", 116, 8, "ascii");
  h.write(`${body.length.toString(8).padStart(11, "0")}\0`, 124, 12, "ascii");
  h.write("00000000000\0", 136, 12, "ascii");
  h.fill(0x20, 148, 156);
  h.write(type, 156, 1, "ascii");
  h.write("ustar\0", 257, 6, "ascii");
  h.write("00", 263, 2, "ascii");
  let sum = 0;
  for (let i = 0; i < 512; i++) sum += h[i]!;
  h.write(`${sum.toString(8).padStart(6, "0")}\0 `, 148, 8, "ascii");
  const pad = (512 - (body.length % 512)) % 512;
  return Buffer.concat([h, body, Buffer.alloc(pad)]);
}

function makeTgz(...entries: Buffer[]): Buffer {
  return gzipSync(Buffer.concat([...entries, Buffer.alloc(1024)]));
}

describe("extractTarGz predicate path filter", () => {
  it("materializes only matching paths while preserving symlink, traversal, executable, and limit checks", async () => {
    const dir = scratch();
    const seenByFilter: string[] = [];
    const sunk: string[] = [];
    const archive = makeTgz(
      tarEntry("repo/findings/FND-000001/finding.md", "kept-finding"),
      tarEntry("repo/tasks/TASK-000001.md", Buffer.alloc(4096, 0x78)), // filtered out & larger than maxFileBytes below
      tarEntry("repo/scripts/run.sh", "#!/bin/sh\n", "0", "0000755"),
      tarEntry("repo/findings/link", "", "2"),
      tarEntry("repo/../escape.md", "bad"),
      tarEntry("repo/../bad-link", "", "2"),
      tarEntry("repo/../bad-dir/", "", "5"),
    );

    const keep = (relPath: string) => {
      seenByFilter.push(relPath);
      return relPath.startsWith("findings/");
    };
    const r = await extractTarGz(
      [archive],
      dir,
      { ...DEFAULT_TAR_LIMITS, maxFileBytes: 1024 },
      keep,
      (abs) => sunk.push(abs),
    );

    expect(r.files).toBe(1);
    expect(r.bytes).toBe("kept-finding".length);
    expect(r.skipped).toEqual([]); // filtered-out oversized file is skipped by filter, not reported as oversized
    expect(r.special).toEqual(["findings/link", "repo/../escape.md", "repo/../bad-link", "repo/../bad-dir/"]);
    expect(r.executable).toEqual(["scripts/run.sh"]);
    expect(sunk).toEqual([join(dir, "findings/FND-000001/finding.md")]);
    expect(seenByFilter).toEqual(["findings/FND-000001/finding.md", "tasks/TASK-000001.md", "scripts/run.sh"]);
    expect(existsSync(join(dir, "tasks/TASK-000001.md"))).toBe(false);
    expect(existsSync(join(dir, "..", "escape.md"))).toBe(false);

    // The archive-wide stream limit (4x maxTotalBytes by default) still rejects tar-bombs the predicate filters out.
    const bomb = makeTgz(tarEntry("repo/tasks/big.bin", Buffer.alloc(300_000)));
    await expect(
      extractTarGz([bomb], scratch(), { maxCompressedBytes: 1e9, maxTotalBytes: 64 * 1024, maxEntries: 10, maxFileBytes: 1e9 }, () => false),
    ).rejects.toThrow(/decompressed stream limit/);
  });
});

// 2026-12-24 00:34-13:34Z: mirror-sync keeps a few MiB of a 2.15 GB repository, but every skipped byte counted toward
// maxTotalBytes, so 46 runs failed at the 2 GiB cap.
describe("extractTarGz charges maxTotalBytes only to kept files", () => {
  const limits = { maxCompressedBytes: 1e9, maxTotalBytes: 64 * 1024, maxEntries: 10, maxFileBytes: 1e9 };

  it("extracts a filtered slice when the skipped entries exceed maxTotalBytes", async () => {
    const dir = scratch();
    const archive = makeTgz(
      tarEntry("repo/tasks/a.bin", Buffer.alloc(100_000)),
      tarEntry("repo/config/mirrors.yaml", "version: 1\n"),
      tarEntry("repo/tasks/b.bin", Buffer.alloc(100_000)),
    );
    const r = await extractTarGz([archive], dir, limits, (p) => p.startsWith("config/"));
    expect(r).toMatchObject({ files: 1, bytes: "version: 1\n".length });
    expect(readFileSync(join(dir, "config/mirrors.yaml"), "utf8")).toBe("version: 1\n");
    expect(existsSync(join(dir, "tasks"))).toBe(false);
  });

  it("still fails when the kept entries exceed maxTotalBytes, before writing the file that crosses it", async () => {
    const dir = scratch();
    const archive = makeTgz(tarEntry("repo/config/a.bin", Buffer.alloc(40_000)), tarEntry("repo/config/b.bin", Buffer.alloc(40_000)));
    await expect(extractTarGz([archive], dir, limits, (p) => p.startsWith("config/"))).rejects.toThrow(/decompressed limit/);
    expect(existsSync(join(dir, "config/a.bin"))).toBe(true);
    expect(existsSync(join(dir, "config/b.bin"))).toBe(false);
    await expect(extractTarGz([archive], scratch(), limits)).rejects.toThrow(/decompressed limit/);
  });

  it("honours an explicit maxStreamBytes", async () => {
    const archive = makeTgz(tarEntry("repo/tasks/a.bin", Buffer.alloc(100_000)));
    await expect(extractTarGz([archive], scratch(), { ...limits, maxStreamBytes: 50_000 }, () => false)).rejects.toThrow(/decompressed stream limit/);
  });
});

describe("spool-backed ArchiveCheckout and conflict-PR head extraction", () => {
  it("streams multi-megabyte tarballs into an unlinked zstd block spool with zero loose files and COW ref-counting", async () => {
    expect(HYGIENE_SPOOL_TAR_LIMITS.maxTotalBytes).toBe(16 * 1024 * 1024 * 1024);
    const root = scratch();
    const spoolDir = scratch();
    // 70 files x 48 KiB = 3.36 MiB (> 6 x 512 KiB blocks, exercising LRU eviction past 4 blocks) + 1 x 700 KiB file.
    const entries: Buffer[] = [];
    const expected = new Map<string, string>();
    for (let i = 0; i < 70; i++) {
      const rel = `tasks/TASK-${String(i + 1).padStart(6, "0")}.md`;
      const body = `---\nid: TASK-${String(i + 1).padStart(6, "0")}\n---\n` + `line-${i}-content-padding\n`.repeat(2000);
      expected.set(rel, body);
      entries.push(tarEntry(`repo/${rel}`, body));
    }
    const largeRel = "findings/FND-000001/finding.md";
    const largeBody = "---\nid: FND-000001\n---\n" + "large-finding-paragraph-text\n".repeat(26_000);
    expected.set(largeRel, largeBody);
    entries.push(tarEntry(`repo/${largeRel}`, largeBody));
    entries.push(tarEntry("repo/findings/FND-000001/evidence/blob.bin", Buffer.alloc(32_000, 7)));

    const archive = makeTgz(...entries);
    const base = new ArchiveCheckout(root, 512 * 1024 * 1024, 4_000_000, spoolDir);
    await extractTarGz([archive], root, HYGIENE_SPOOL_TAR_LIMITS, undefined, base.add.bind(base));
    // Unlinked spool leaves zero visible entries in both `root` and `spoolDir`.
    expect(readdirSync(root)).toEqual([]);
    expect(readdirSync(spoolDir)).toEqual([]);
    // Read an unsealed pending slice before seal(), then seal() and verify compression ratio.
    expect(base.read(join(root, "tasks/TASK-000070.md"))).toBe(expected.get("tasks/TASK-000070.md"));
    base.seal();
    const rawTotal = [...expected.values()].reduce((acc, s) => acc + Buffer.byteLength(s), 0);
    expect(base.spooledCompressedBytes).toBeGreaterThan(0);
    expect(base.spooledCompressedBytes).toBeLessThan(rawTotal / 4);

    // Random-access across all 7+ blocks to exercise readCache hits and evictions, plus non-needsBytes evidence.
    for (const i of [1, 15, 30, 45, 60, 70, 2, 16, 31, 46, 61]) {
      const rel = `tasks/TASK-${String(i).padStart(6, "0")}.md`;
      expect(base.read(join(root, rel))).toBe(expected.get(rel));
    }
    expect(base.read(join(root, largeRel))).toBe(largeBody);
    expect(base.readBytes(join(root, "findings/FND-000001/evidence/blob.bin")).length).toBe(0);

    // forkWithDelta retains the shared spool even after `base.close()` releases the parent handle.
    const addedPath = join(root, "tasks/TASK-999999.md");
    const deletedPath = join(root, "tasks/TASK-000001.md");
    const forked = base.forkWithDelta(new Map([[addedPath, Buffer.from("added-task", "utf8")]]), new Set([deletedPath]));
    expect(forked).toBeDefined();
    const overlay = new OverlayArchiveCheckout(
      forked!,
      new Map([[join(root, "tasks/TASK-888888.md"), Buffer.from("overlay-task", "utf8")]]),
      new Set([join(root, "tasks/TASK-000002.md")]),
    );
    base.close();

    expect(forked!.exists(deletedPath)).toBe(false);
    expect(forked!.read(addedPath)).toBe("added-task");
    expect(forked!.read(join(root, "tasks/TASK-000050.md"))).toBe(expected.get("tasks/TASK-000050.md"));
    expect(forked!.read(join(root, largeRel))).toBe(largeBody);
    expect(overlay.exists(join(root, "tasks/TASK-000002.md"))).toBe(false);
    expect(overlay.read(join(root, "tasks/TASK-888888.md"))).toBe("overlay-task");
    expect(overlay.read(join(root, "tasks/TASK-000035.md"))).toBe(expected.get("tasks/TASK-000035.md"));
    forked!.close();
  });

  it("extracts only changed head files on mergeable=false conflict PRs without unpacking the whole repository", async () => {
    const sha = "c".repeat(40);
    const archive = makeTgz(
      tarEntry("repo/tasks/TASK-000001.md", "changed-on-conflict-pr"),
      tarEntry("repo/graveyard/GRV-000001.md", "unrelated-huge-corpus-file"),
    );
    let downloads = 0;
    const gh = {
      repo: "shrincsnet/shrincs.review",
      getPr: async () => ({
        number: 77,
        state: "open",
        draft: false,
        mergeable: false,
        title: "TASK-000001: test",
        body: "",
        changed_files: 1,
        user: { id: 1, login: "alice" },
        head: { sha, ref: "t/TASK-000001", repo: { full_name: "shrincsnet/shrincs.review" } },
        base: { sha: "b".repeat(40), ref: "main" },
      }),
      listPrFiles: async () => [{ filename: "tasks/TASK-000001.md", status: "added" }],
      downloadArchive: async () => {
        downloads++;
        return { body: new Response(new Uint8Array(archive)).body };
      },
    } as unknown as GitHubClient;

    const headScratch = scratch();
    const trees = new HeadTrees(gh, headScratch);
    try {
      const trusted = { sha: "b".repeat(40), policy: {} as never, governance: { maintainers: [] } as never } as TrustedConfig;
      const port = makeGithubPort(gh, trees, trusted, { kind: "pull_request.opened", delivery: "d1", repo: "shrincsnet/shrincs.review", pr: 77 } as never);
      const files = await port.listFiles(77);
      expect(files).toEqual([{ path: "tasks/TASK-000001.md", status: "added", bytes: "changed-on-conflict-pr".length, binary: false }]);
      expect(await port.readFile(sha, "tasks/TASK-000001.md")).toBe("changed-on-conflict-pr");
      // Subsequent head-tree validation reuses the spooled checkout from that single tarball download.
      await trees.loadValidationRepo(sha, []);
      expect(downloads).toBe(1);
      // Only the single changed file was written under headScratch, never graveyard/GRV-000001.md.
      const subdirs = readdirSync(headScratch);
      expect(subdirs).toHaveLength(1);
      expect(existsSync(join(headScratch, subdirs[0]!, "tasks/TASK-000001.md"))).toBe(true);
      expect(existsSync(join(headScratch, subdirs[0]!, "graveyard/GRV-000001.md"))).toBe(false);
    } finally {
      trees.cleanup();
    }
  });
});
