// Ensures `dist/cache/litestream-writer-<sha256>` (pinned in `infra/host/pins.json`) exists for `packageHost`.
// On a warm CI cache or admin box it verifies the SHA-256 and exits immediately. On a cold runner it downloads
// SHA-256-verified Go 1.23.6 and Zig 0.15.2 archives plus the pinned Litestream commit and invokes
// `scripts/package/build-litestream-writer.sh`.
import { spawnSync } from "node:child_process";
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { loadPins } from "./host.ts";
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

function runChecked(cmd: string, args: string[], opts: { cwd?: string; env?: NodeJS.ProcessEnv } = {}): void {
  const r = spawnSync(cmd, args, { stdio: "inherit", cwd: opts.cwd, env: opts.env });
  if (r.error) throw r.error;
  if (r.status !== 0) throw new Error(`${cmd} ${args.join(" ")} exited with status ${r.status}`);
}

export async function ensureLitestreamWriter(repoRoot = resolve(import.meta.dirname, "..", "..")): Promise<string> {
  const pins = loadPins(join(repoRoot, "infra", "host", "pins.json"));
  const digest = pins.litestream_writer.sha256;
  const commit = pins.litestream_writer.source_commit;
  const cacheDir = join(repoRoot, "dist", "cache");
  const writerPath = join(cacheDir, `litestream-writer-${digest}`);

  if (existsSync(writerPath) && sha256Hex(readFileSync(writerPath)) === digest) {
    console.log(`Cached Litestream writer verified: ${writerPath}`);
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
