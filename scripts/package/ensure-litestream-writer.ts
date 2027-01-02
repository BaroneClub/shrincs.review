// Ensures `dist/cache/litestream-writer-<sha256>` (pinned in `infra/host/pins.json`) exists for `packageHost`.
// 1. Warm cache (`dist/cache/litestream-writer-<sha256>`): verifies SHA-256 + ELF64 aarch64 header and returns.
// 2. Cold CI runner: fetches `litestream-writer-<sha256>` from `LITESTREAM_WRITER_URL` or the repository's
//    `backend-current` GitHub Release (since the reference digest in `infra/host/pins.json` was produced on the
//    macOS arm64 admin builder; see `infra/host/README.md`) and strictly verifies SHA-256 + ELF64 aarch64 before
//    entering `dist/cache/`.
// 3. Fallback builder: downloads SHA-256-pinned Go 1.23.6 + Zig 0.15.2 plus the pinned Litestream commit and
//    invokes `scripts/package/build-litestream-writer.sh`.
import { spawnSync } from "node:child_process";
import { chmodSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { HEX64, loadPins } from "./host.ts";
import { sha256Hex } from "./util.ts";

export const LITESTREAM_REPO_URL = "https://github.com/benbjohnson/litestream.git";

export const PINNED_GO_1_23_6: Record<"x64" | "arm64", { url: string; sha256: string }> = {
  x64: {
    url: "https://go.dev/dl/go1.23.6.linux-amd64.tar.gz",
    sha256: "9379441ea310de000f33a4dc767bd966e72ab2826270e038e78b2c53c2e7802d",
  },
  arm64: {
    url: "https://go.dev/dl/go1.23.6.linux-arm64.tar.gz",
    sha256: "561c780e8f4a8955d32bf72e46af0b5ee5e0debe1e4633df9a03781878219202",
  },
};

export const PINNED_ZIG_0_15_2: Record<"x64" | "arm64", { url: string; sha256: string; dir: string }> = {
  x64: {
    url: "https://ziglang.org/download/0.15.2/zig-x86_64-linux-0.15.2.tar.xz",
    sha256: "02aa270f183da276e5b5920b1dac44a63f1a49e55050ebde3aecc9eb82f93239",
    dir: "zig-x86_64-linux-0.15.2",
  },
  arm64: {
    url: "https://ziglang.org/download/0.15.2/zig-aarch64-linux-0.15.2.tar.xz",
    sha256: "958ed7d1e00d0ea76590d27666efbf7a932281b3d7ba0c6b01b0ff26498f667f",
    dir: "zig-aarch64-linux-0.15.2",
  },
};

/** True when `b` is a 64-bit little-endian Linux ARM64 (`EM_AARCH64 = 183`) ELF executable or PIE. */
export function isAarch64Elf(b: Buffer): boolean {
  if (b.length < 20 || b[0] !== 0x7f || b.subarray(1, 4).toString("latin1") !== "ELF") return false;
  if (b[4] !== 2 || b[5] !== 1) return false;
  const type = b.readUInt16LE(16);
  const machine = b.readUInt16LE(18);
  return (type === 2 || type === 3) && machine === 183;
}

function detectGithubRepoSlug(repoRoot: string): string | undefined {
  const fromEnv = process.env.GITHUB_REPOSITORY?.trim();
  if (fromEnv && /^[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+$/.test(fromEnv)) return fromEnv;
  const r = spawnSync("git", ["config", "--get", "remote.origin.url"], { cwd: repoRoot, encoding: "utf8" });
  if (r.status !== 0) return undefined;
  const m = /github\.com[:/]([A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+?)(?:\.git)?\s*$/.exec(r.stdout);
  return m?.[1];
}

async function fetchVerified(url: string, expectedSha256: string, destFile: string): Promise<void> {
  const res = await fetch(url, { redirect: "follow" });
  if (!res.ok) throw new Error(`download ${url}: HTTP ${res.status}`);
  const buf = Buffer.from(await res.arrayBuffer());
  const actual = sha256Hex(buf);
  if (actual !== expectedSha256) {
    throw new Error(`REFUSING: ${url} sha256 mismatch (expected ${expectedSha256}, got ${actual})`);
  }
  writeFileSync(destFile, buf);
}

async function tryStageFromMirrors(urls: readonly string[], expectedSha256: string, destFile: string): Promise<boolean> {
  for (const url of urls) {
    const res = await fetch(url, { redirect: "follow" });
    if (res.status === 404) continue;
    if (!res.ok) throw new Error(`download ${url}: HTTP ${res.status}`);
    const buf = Buffer.from(await res.arrayBuffer());
    const actual = sha256Hex(buf);
    if (actual !== expectedSha256) {
      throw new Error(`REFUSING: ${url} sha256 mismatch (expected ${expectedSha256}, got ${actual})`);
    }
    if (!isAarch64Elf(buf)) {
      throw new Error(`REFUSING: ${url} is not a 64-bit little-endian ARM64 ELF binary`);
    }
    mkdirSync(resolve(destFile, ".."), { recursive: true });
    writeFileSync(destFile, buf, { mode: 0o755 });
    chmodSync(destFile, 0o755);
    console.log(`Downloaded and verified pinned Litestream writer (${expectedSha256}) from ${url}`);
    return true;
  }
  return false;
}

function runChecked(cmd: string, args: string[], opts: { cwd?: string; env?: NodeJS.ProcessEnv } = {}): void {
  const r = spawnSync(cmd, args, { stdio: "inherit", cwd: opts.cwd, env: opts.env });
  if (r.error) throw r.error;
  if (r.status !== 0) throw new Error(`${cmd} ${args.join(" ")} exited with status ${r.status}`);
}

export async function ensureLitestreamWriter(
  repoRoot = resolve(import.meta.dirname, "..", ".."),
  opts: { urls?: readonly string[] } = {},
): Promise<string> {
  const pins = loadPins(join(repoRoot, "infra", "host", "pins.json"));
  const digest = pins.litestream_writer.sha256;
  const commit = pins.litestream_writer.source_commit;
  if (!HEX64.test(digest)) {
    throw new Error(`REFUSING: invalid litestream_writer.sha256 pin "${digest}"`);
  }
  const cacheDir = join(repoRoot, "dist", "cache");
  const writerPath = join(cacheDir, `litestream-writer-${digest}`);

  if (existsSync(writerPath)) {
    const cached = readFileSync(writerPath);
    if (sha256Hex(cached) === digest && isAarch64Elf(cached)) {
      console.log(`Cached Litestream writer verified: ${writerPath}`);
      return writerPath;
    }
  }

  const candidateUrls: string[] = [];
  if (opts.urls) {
    candidateUrls.push(...opts.urls);
  } else {
    const envUrl = process.env.LITESTREAM_WRITER_URL?.trim();
    if (envUrl) candidateUrls.push(envUrl);
    const slug = detectGithubRepoSlug(repoRoot);
    if (slug) {
      candidateUrls.push(`https://github.com/${slug}/releases/download/backend-current/litestream-writer-${digest}`);
    }
  }

  if (candidateUrls.length > 0 && (await tryStageFromMirrors(candidateUrls, digest, writerPath))) {
    return writerPath;
  }

  const arch = process.arch === "arm64" ? "arm64" : process.arch === "x64" ? "x64" : undefined;
  if (!arch || process.platform !== "linux") {
    throw new Error(`unsupported host platform for building Litestream writer: ${process.platform}/${process.arch}`);
  }

  mkdirSync(cacheDir, { recursive: true });
  const work = mkdtempSync(join(tmpdir(), "shrincs-ls-toolchain-"));
  try {
    const goPin = PINNED_GO_1_23_6[arch];
    const zigPin = PINNED_ZIG_0_15_2[arch];
    const goTgz = join(work, "go.tar.gz");
    const zigTxz = join(work, "zig.tar.xz");

    await Promise.all([
      fetchVerified(goPin.url, goPin.sha256, goTgz),
      fetchVerified(zigPin.url, zigPin.sha256, zigTxz),
    ]);

    runChecked("tar", ["-C", work, "-xzf", goTgz]);
    runChecked("tar", ["-C", work, "-xJf", zigTxz]);

    const lsRepo = join(work, "litestream-src");
    mkdirSync(lsRepo, { recursive: true });
    runChecked("git", ["init", "--quiet"], { cwd: lsRepo });
    runChecked("git", ["remote", "add", "origin", LITESTREAM_REPO_URL], { cwd: lsRepo });
    runChecked("git", ["fetch", "--depth=1", "origin", commit], { cwd: lsRepo });
    runChecked("git", ["checkout", "--quiet", "FETCH_HEAD"], { cwd: lsRepo });

    const goBin = join(work, "go", "bin");
    const zigBin = join(work, zigPin.dir);
    const env: NodeJS.ProcessEnv = {
      ...process.env,
      PATH: `${goBin}:${zigBin}:${process.env.PATH ?? "/usr/local/bin:/usr/bin:/bin"}`,
    };

    runChecked("bash", [join(repoRoot, "scripts", "package", "build-litestream-writer.sh"), lsRepo], {
      cwd: repoRoot,
      env,
    });

    if (!existsSync(writerPath) || sha256Hex(readFileSync(writerPath)) !== digest) {
      throw new Error("Litestream writer missing or digest mismatch after build");
    }
    return writerPath;
  } finally {
    rmSync(work, { recursive: true, force: true });
  }
}

if (process.argv[1] && resolve(process.argv[1]) === resolve(import.meta.filename)) {
  ensureLitestreamWriter().catch((e: unknown) => {
    console.error((e as Error).message);
    process.exit(1);
  });
}
