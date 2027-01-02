// Packs `dist/lambda`, `dist/api-host`, and `dist/merge-train` into one deterministic archive
// `dist/backend-release.tgz` for `.github/workflows/release.yml` and `infra/lambdas/release-deployer/`.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import type { HostManifest } from "./host.ts";
import type { LambdaManifest } from "./lambdas.ts";
import { createTarGz, type TarEntry } from "./tar.ts";
import type { TrainManifest } from "./train.ts";
import { HEX64, VERSION_RE, sha256B64, sha256Hex } from "./util.ts";

export interface BackendHostEntry {
  version: string;
  artifact: string;
  archive_path: string;
  sha256: string;
  bytes: number;
}

export interface BackendLambdaEntry {
  name: string;
  zip: string;
  archive_path: string;
  sha256: string;
  base64_sha256: string;
  bytes: number;
}

export interface BackendBundleManifest {
  schema: "shrincs-backend-bundle/1";
  version: string;
  git_commit: string;
  api_host: BackendHostEntry;
  merge_train: BackendHostEntry;
  lambdas: Record<string, BackendLambdaEntry>;
}

export function packageBackendBundle(opts?: {
  distDir?: string;
  outPath?: string;
  gitCommit?: string;
}): { outPath: string; sha256: string; bytes: number; manifest: BackendBundleManifest } {
  const repoRoot = resolve(import.meta.dirname, "..", "..");
  const distDir = resolve(opts?.distDir ?? join(repoRoot, "dist"));
  const outPath = resolve(opts?.outPath ?? join(distDir, "backend-release.tgz"));

  const lambdaManifestPath = join(distDir, "lambda", "manifest.json");
  const apiManifestPath = join(distDir, "api-host", "manifest.json");
  const trainManifestPath = join(distDir, "merge-train", "manifest.json");

  for (const p of [lambdaManifestPath, apiManifestPath, trainManifestPath]) {
    if (!existsSync(p)) throw new Error(`missing required package manifest: ${p}`);
  }

  const lambdaManifest = JSON.parse(readFileSync(lambdaManifestPath, "utf8")) as LambdaManifest;
  const apiManifest = JSON.parse(readFileSync(apiManifestPath, "utf8")) as HostManifest;
  const trainManifest = JSON.parse(readFileSync(trainManifestPath, "utf8")) as TrainManifest;

  if (apiManifest.version !== trainManifest.version || apiManifest.version !== lambdaManifest.version) {
    throw new Error(
      `version mismatch across packaged artifacts: lambda=${lambdaManifest.version}, api=${apiManifest.version}, train=${trainManifest.version}`,
    );
  }
  const version = apiManifest.version;
  if (!VERSION_RE.test(version)) throw new Error(`invalid release version: ${version}`);

  const gitCommit = (opts?.gitCommit ?? apiManifest.git_commit).toLowerCase();
  if (!/^[0-9a-f]{40}$/.test(gitCommit)) throw new Error(`invalid 40-char git_commit: ${gitCommit}`);

  const entries: TarEntry[] = [];
  const lambdas: Record<string, BackendLambdaEntry> = {};

  for (const fn of [...lambdaManifest.functions].sort((a, b) => a.name.localeCompare(b.name))) {
    // CloudFront Lambda@Edge (`edge-not-found`) requires versioned x86_64 edge associations managed by OpenTofu.
    if (fn.name === "edge-not-found") continue;
    const zipBytes = readFileSync(join(distDir, "lambda", fn.zip));
    const digest = sha256Hex(zipBytes);
    const b64 = sha256B64(zipBytes);
    if (digest !== fn.sha256 || b64 !== fn.base64_sha256) {
      throw new Error(`lambda digest mismatch for ${fn.zip}`);
    }
    const archivePath = `lambda/${fn.zip}`;
    entries.push({ name: archivePath, data: zipBytes, mode: 0o644 });
    lambdas[fn.name] = {
      name: fn.name,
      zip: fn.zip,
      archive_path: archivePath,
      sha256: digest,
      base64_sha256: b64,
      bytes: zipBytes.byteLength,
    };
  }

  const apiTarBytes = readFileSync(join(distDir, "api-host", apiManifest.artifact));
  const apiSha = sha256Hex(apiTarBytes);
  if (!HEX64.test(apiManifest.sha256) || apiSha !== apiManifest.sha256) {
    throw new Error(`api-host tarball sha256 mismatch: ${apiSha} !== ${apiManifest.sha256}`);
  }
  const apiArchivePath = `api-host/${apiManifest.artifact}`;
  entries.push({ name: apiArchivePath, data: apiTarBytes, mode: 0o644 });

  const trainTarBytes = readFileSync(join(distDir, "merge-train", trainManifest.artifact));
  const trainSha = sha256Hex(trainTarBytes);
  if (!HEX64.test(trainManifest.sha256) || trainSha !== trainManifest.sha256) {
    throw new Error(`merge-train tarball sha256 mismatch: ${trainSha} !== ${trainManifest.sha256}`);
  }
  const trainArchivePath = `merge-train/${trainManifest.artifact}`;
  entries.push({ name: trainArchivePath, data: trainTarBytes, mode: 0o644 });

  const manifest: BackendBundleManifest = {
    schema: "shrincs-backend-bundle/1",
    version,
    git_commit: gitCommit,
    api_host: {
      version,
      artifact: apiManifest.artifact,
      archive_path: apiArchivePath,
      sha256: apiSha,
      bytes: apiTarBytes.byteLength,
    },
    merge_train: {
      version,
      artifact: trainManifest.artifact,
      archive_path: trainArchivePath,
      sha256: trainSha,
      bytes: trainTarBytes.byteLength,
    },
    lambdas,
  };

  const manifestBytes = Buffer.from(`${JSON.stringify(manifest, null, 2)}\n`, "utf8");
  entries.push({ name: "bundle-manifest.json", data: manifestBytes, mode: 0o644 });

  const archiveBytes = createTarGz(entries);
  mkdirSync(dirname(outPath), { recursive: true });
  writeFileSync(outPath, archiveBytes);
  const sha256 = sha256Hex(archiveBytes);
  writeFileSync(`${outPath}.sha256`, `${sha256}  backend-release.tgz\n`);
  return { outPath, sha256, bytes: archiveBytes.byteLength, manifest };
}

if (process.argv[1] && resolve(process.argv[1]) === resolve(import.meta.filename)) {
  const res = packageBackendBundle();
  console.log(`${res.sha256}  ${res.outPath} (${res.bytes} bytes)`);
}
