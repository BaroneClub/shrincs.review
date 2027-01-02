// `release-deployer` (T-25, ADRs 5050/5051/5100): dedicated in-AWS deployer for Sigstore-attested backend releases
// published by `.github/workflows/release.yml` (`backend-current`).
//
// Zero cloud credentials ever enter GitHub Actions:
//   1. Reads `backend-current` release -> downloads `backend-current.json`, streams `backend-release.tgz` to `/tmp`,
//      and downloads `backend-release.tgz.sigstore.json`.
//   2. Requires `github-actions[bot]` uploader on all three assets, monotonic `run_id`, `compare == ahead` on `main`
//      (plus optional `MIN_BACKEND_SHA` floor), and offline Sigstore DSSE verification against `trusted-roots.json`.
//   3. Safely scans & streams `backend-release.tgz` (`untar.ts`), verifying every member SHA-256 against
//      `bundle-manifest.json`:
//        - uploads changed `releases/api-host/<version>.tar.gz` and `releases/merge-train/<version>.tar.gz` to S3;
//        - updates changed `${lambdaNamePrefix}-*` Lambda function code hashes (`release-deployer` last, `edge-not-found`
//          excluded);
//        - invokes `sudo /usr/local/sbin/shrincs-install-release <version> <sha256>` over SSM on `api-host` and
//          `merge-train` when their archive digest changed (preserving on-host 300s `/healthz` auto-rollback);
//        - writes CAS `releases/_deploy/state.json` (`If-Match` / `If-None-Match: *`).
import { createHash } from "node:crypto";
import { AttestationError, verifyAttestation, type LoadedRoots } from "../site-deployer/attestation.ts";
import {
  MAIN_REF,
  MAX_BUNDLE_BYTES,
  MAX_POINTER_BYTES,
  PUBLISH_UPLOADER,
  type DownloadedArchive,
  type GithubPort,
  type ReleaseAsset,
} from "../site-deployer/handler.ts";
import { UnpackError, scanTarGzMap, streamSelectedTarGz, type TarGzInput, type UntarLimits } from "../site-deployer/untar.ts";

export const POINTER_ASSET = "backend-current.json";
export const BACKEND_ASSET = "backend-release.tgz";
export const BUNDLE_ASSET = "backend-release.tgz.sigstore.json";
export const STATE_KEY_SUFFIX = "_deploy/state.json";

const VERSION_RE = /^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$/;
const HEX64_RE = /^[0-9a-f]{64}$/;
const SHA40_RE = /^[0-9a-f]{40}$/;

export const BACKEND_UNTAR_LIMITS: UntarLimits = {
  maxCompressedBytes: 512 * 1024 * 1024,
  maxTotalBytes: 1536 * 1024 * 1024,
  maxFileBytes: 512 * 1024 * 1024,
  maxFiles: 256,
  maxPathLength: 256,
};

export interface BackendPointer {
  sha: string;
  run_id: number;
  digest: string; // "sha256:<64-hex>"
}

export interface BackendHostManifestEntry {
  version: string;
  artifact: string;
  archive_path: string;
  sha256: string;
  bytes: number;
}

export interface BackendLambdaManifestEntry {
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
  api_host: BackendHostManifestEntry;
  merge_train: BackendHostManifestEntry;
  lambdas: Record<string, BackendLambdaManifestEntry>;
}

export interface ReleaseDeployState {
  sha: string;
  run_id: number;
  digest: string;
  version: string;
  api_host_sha256: string;
  merge_train_sha256: string;
  lambdas: Record<string, string>; // functionName -> base64_sha256
  deployed_at: string;
}

export interface ReleaseStorePort {
  getState(key: string): Promise<{ state: ReleaseDeployState; etag: string } | undefined>;
  putState(key: string, state: ReleaseDeployState, ifMatch: string | undefined): Promise<void>;
  putArchive(key: string, body: Uint8Array): Promise<void>;
}

export interface LambdaCodePort {
  /** Map of deployed functionName -> live CodeSha256 (base64) for functions starting with `prefix`. */
  listFunctionsByPrefix(prefix: string): Promise<Record<string, string>>;
  updateFunctionCode(functionName: string, zipBytes: Uint8Array): Promise<{ codeSha256: string }>;
}

export interface HostInstallPort {
  installRelease(instanceId: string, version: string, sha256: string): Promise<void>;
}

export interface ReleaseDeployConfig {
  repo: string;
  releasePrefix: string; // default "releases/"
  releaseTag: string; // default "backend-current"
  workflowPath: string; // default ".github/workflows/release.yml"
  ref?: string; // default "refs/heads/main"
  minSha?: string;
  uploader?: string;
  lambdaNamePrefix: string; // e.g. "shrincs-review"
  apiHostInstanceId: string;
  mergeTrainInstanceId: string; // "disabled" skips merge-train host install
  deployHosts: boolean;
  deployLambdas: boolean;
  limits?: UntarLimits;
}

export interface ReleaseDeployDeps {
  github: GithubPort;
  store: ReleaseStorePort;
  lambdas: LambdaCodePort;
  hosts: HostInstallPort;
  roots: LoadedRoots;
  log?: (msg: string, fields?: Record<string, unknown>) => void;
}

export type ReleaseDeployResult =
  | { outcome: "no-release" }
  | { outcome: "up-to-date"; sha: string; run_id: number }
  | { outcome: "rate-limited"; wait_ms: number }
  | { outcome: "rejected"; code: string; reason: string }
  | {
      outcome: "deployed";
      sha: string;
      run_id: number;
      version: string;
      updated_lambdas: string[];
      updated_hosts: ("api-host" | "merge-train")[];
    };

function sha256Hex(bytes: Uint8Array): string {
  return createHash("sha256").update(bytes).digest("hex");
}

function sha256Base64(bytes: Uint8Array): string {
  return createHash("sha256").update(bytes).digest("base64");
}

export function validateReleasePrefix(prefix: string): string {
  if (!/^[a-z0-9][a-z0-9/_-]{0,62}\/$/.test(prefix) || prefix.includes("//") || prefix.includes("..")) {
    throw new Error(`release-deployer: invalid RELEASE_PREFIX ${JSON.stringify(prefix)}`);
  }
  return prefix;
}

export function parseBackendPointer(bytes: Uint8Array): BackendPointer {
  let raw: unknown;
  try {
    raw = JSON.parse(Buffer.from(bytes).toString("utf8"));
  } catch {
    throw new Error("pointer is not valid JSON");
  }
  const p = raw as Partial<BackendPointer> | null;
  if (
    !p ||
    typeof p !== "object" ||
    typeof p.sha !== "string" ||
    !SHA40_RE.test(p.sha) ||
    typeof p.digest !== "string" ||
    !/^sha256:[0-9a-f]{64}$/.test(p.digest) ||
    typeof p.run_id !== "number" ||
    !Number.isInteger(p.run_id) ||
    p.run_id <= 0 ||
    p.run_id > Number.MAX_SAFE_INTEGER
  ) {
    throw new Error("pointer fields {sha, run_id, digest} are invalid");
  }
  return { sha: p.sha, run_id: p.run_id, digest: p.digest };
}

function validateManifest(raw: unknown, expectedCommit: string): BackendBundleManifest {
  const m = raw as BackendBundleManifest | null;
  if (!m || typeof m !== "object" || m.schema !== "shrincs-backend-bundle/1") {
    throw new Error("unsupported bundle-manifest.json schema");
  }
  if (typeof m.version !== "string" || !VERSION_RE.test(m.version)) {
    throw new Error("invalid bundle-manifest version");
  }
  if (typeof m.git_commit !== "string" || m.git_commit !== expectedCommit) {
    throw new Error(`bundle-manifest git_commit ${String(m.git_commit)} !== pointer sha ${expectedCommit}`);
  }
  for (const [label, host] of [
    ["api_host", m.api_host],
    ["merge_train", m.merge_train],
  ] as const) {
    if (
      !host ||
      host.version !== m.version ||
      typeof host.archive_path !== "string" ||
      !HEX64_RE.test(host.sha256) ||
      typeof host.bytes !== "number" ||
      host.bytes <= 0
    ) {
      throw new Error(`invalid ${label} entry in bundle-manifest.json`);
    }
  }
  if (!m.lambdas || typeof m.lambdas !== "object") {
    throw new Error("missing lambdas map in bundle-manifest.json");
  }
  for (const [key, fn] of Object.entries(m.lambdas)) {
    if (
      !fn ||
      fn.name !== key ||
      !/^[a-z0-9][a-z0-9-]*$/.test(fn.name) ||
      !HEX64_RE.test(fn.sha256) ||
      typeof fn.base64_sha256 !== "string" ||
      typeof fn.archive_path !== "string"
    ) {
      throw new Error(`invalid lambda manifest entry: ${key}`);
    }
  }
  return m;
}

/** Map `infra/lambdas/<dir>` package name to deployed function name (`${prefix}-<dir>`, except `broker` fan-out). */
export function targetFunctionsForZip(
  zipLambdaName: string,
  liveFunctions: Record<string, string>,
  prefix: string,
): string[] {
  if (zipLambdaName === "edge-not-found") return [];
  if (zipLambdaName === "broker") {
    // All single-caller GitHub App brokers share `broker.zip` except `mirror-bridge` brokers if they use broker.zip too.
    const brokerPrefix = `${prefix}-broker-`;
    return Object.keys(liveFunctions)
      .filter((fn) => fn.startsWith(brokerPrefix))
      .sort();
  }
  const exact = `${prefix}-${zipLambdaName}`;
  return exact in liveFunctions ? [exact] : [];
}

async function readAllEntriesFromArchive(
  source: TarGzInput,
  wantedPaths: ReadonlySet<string>,
  limits: UntarLimits,
): Promise<Map<string, Uint8Array>> {
  const out = new Map<string, Uint8Array>();
  if (wantedPaths.size === 0) return out;
  for await (const file of streamSelectedTarGz(source, wantedPaths, limits)) {
    out.set(file.path, file.body);
  }
  return out;
}

export async function deployBackendRelease(
  cfg: ReleaseDeployConfig,
  deps: ReleaseDeployDeps,
  now: () => Date = () => new Date(),
): Promise<ReleaseDeployResult> {
  const log = deps.log ?? (() => {});
  const reject = (code: string, reason: string): ReleaseDeployResult => {
    log("rejected", { code, reason });
    return { outcome: "rejected", code, reason };
  };

  const stateKey = `${cfg.releasePrefix}${STATE_KEY_SUFFIX}`;
  const currentState = await deps.store.getState(stateKey);
  const prev = currentState?.state;

  // Cheap public pointer peek on scheduled invocations before touching GitHub REST API quota.
  if (prev && deps.github.peekPointer) {
    const peekBytes = await deps.github.peekPointer();
    if (peekBytes) {
      try {
        const peeked = parseBackendPointer(peekBytes);
        if (peeked.run_id === prev.run_id && peeked.sha === prev.sha && peeked.digest === prev.digest) {
          log("up-to-date", { sha: prev.sha, run_id: prev.run_id, via: "peek" });
          return { outcome: "up-to-date", sha: prev.sha, run_id: prev.run_id };
        }
      } catch {
        // Fall through to authenticated REST release verification.
      }
    }
  }

  const rel = await deps.github.getRelease(cfg.releaseTag);
  if (!rel) {
    log("no-release", { tag: cfg.releaseTag });
    return { outcome: "no-release" };
  }

  const findAsset = (name: string): ReleaseAsset | undefined => rel.assets.find((a) => a.name === name);
  const pointerAsset = findAsset(POINTER_ASSET);
  const archiveAsset = findAsset(BACKEND_ASSET);
  const bundleAsset = findAsset(BUNDLE_ASSET);
  if (!pointerAsset || !archiveAsset || !bundleAsset) {
    return reject("missing-asset", `release ${cfg.releaseTag} must carry ${POINTER_ASSET}, ${BACKEND_ASSET}, and ${BUNDLE_ASSET}`);
  }

  const requiredUploader = cfg.uploader ?? PUBLISH_UPLOADER;
  for (const a of [pointerAsset, archiveAsset, bundleAsset]) {
    if (a.uploader !== requiredUploader) {
      return reject("bad-uploader", `${a.name} uploader ${JSON.stringify(a.uploader)} !== ${requiredUploader}`);
    }
  }

  let pointer: BackendPointer;
  try {
    pointer = parseBackendPointer(await deps.github.downloadAsset(pointerAsset, MAX_POINTER_BYTES));
  } catch (err) {
    return reject("bad-pointer", (err as Error).message);
  }

  if (prev && pointer.run_id === prev.run_id && pointer.sha === prev.sha && pointer.digest === prev.digest) {
    log("up-to-date", { sha: prev.sha, run_id: prev.run_id });
    return { outcome: "up-to-date", sha: prev.sha, run_id: prev.run_id };
  }
  if (prev && pointer.run_id <= prev.run_id) {
    return reject("stale-run", `run ${pointer.run_id} is not newer than deployed run ${prev.run_id}`);
  }

  if (cfg.minSha && pointer.sha !== cfg.minSha) {
    const floorStatus = await deps.github.compare(cfg.minSha, pointer.sha);
    if (floorStatus !== "ahead") {
      return reject("below-floor", `${pointer.sha} is ${floorStatus} relative to MIN_BACKEND_SHA ${cfg.minSha}`);
    }
  }
  if (prev && pointer.sha !== prev.sha) {
    const status = await deps.github.compare(prev.sha, pointer.sha);
    if (status !== "ahead") {
      return reject("not-ahead", `${pointer.sha} is ${status} relative to deployed ${prev.sha}`);
    }
  }

  const limits = cfg.limits ?? BACKEND_UNTAR_LIMITS;
  let downloaded: DownloadedArchive | undefined;
  let archiveSource: TarGzInput;
  let actualDigest: string;

  try {
    const bundlePromise = deps.github.downloadAsset(bundleAsset, MAX_BUNDLE_BYTES);
    if (deps.github.downloadAssetToFile) {
      downloaded = await deps.github.downloadAssetToFile(archiveAsset, limits.maxCompressedBytes);
      actualDigest = downloaded.digest;
      archiveSource = downloaded.source;
    } else {
      const bytes = await deps.github.downloadAsset(archiveAsset, limits.maxCompressedBytes);
      actualDigest = sha256Hex(bytes);
      archiveSource = bytes;
    }
    const bundleBytes = await bundlePromise;

    const expectedDigest = pointer.digest.slice("sha256:".length);
    if (actualDigest !== expectedDigest) {
      return reject("digest-mismatch", `archive sha256 ${actualDigest} !== pointer ${expectedDigest}`);
    }

    try {
      verifyAttestation(
        Buffer.from(bundleBytes).toString("utf8"),
        {
          repo: cfg.repo,
          workflowPath: cfg.workflowPath,
          ref: cfg.ref ?? MAIN_REF,
          digest: actualDigest,
          sha: pointer.sha,
          runId: pointer.run_id,
          subjectName: BACKEND_ASSET,
        },
        deps.roots,
      );
    } catch (err) {
      if (err instanceof AttestationError) return reject(`attestation:${err.code}`, err.message);
      throw err;
    }

    let scannedHashes: Map<string, string>;
    try {
      scannedHashes = await scanTarGzMap(archiveSource, limits);
    } catch (err) {
      if (err instanceof UnpackError) return reject("unpack", err.message);
      throw err;
    }
    if (!scannedHashes.has("bundle-manifest.json")) {
      return reject("missing-manifest", "backend-release.tgz has no bundle-manifest.json");
    }

    const manifestMap = await readAllEntriesFromArchive(archiveSource, new Set(["bundle-manifest.json"]), limits);
    let manifest: BackendBundleManifest;
    try {
      manifest = validateManifest(
        JSON.parse(Buffer.from(manifestMap.get("bundle-manifest.json")!).toString("utf8")),
        pointer.sha,
      );
    } catch (err) {
      return reject("invalid-manifest", (err as Error).message);
    }

    // Cross-check every archive entry digest declared in bundle-manifest.json against the scanned tar entries.
    for (const host of [manifest.api_host, manifest.merge_train]) {
      if (scannedHashes.get(host.archive_path) !== host.sha256) {
        return reject("host-digest-mismatch", `${host.archive_path} digest does not match bundle-manifest.json`);
      }
    }
    for (const fn of Object.values(manifest.lambdas)) {
      if (scannedHashes.get(fn.archive_path) !== fn.sha256) {
        return reject("lambda-digest-mismatch", `${fn.archive_path} digest does not match bundle-manifest.json`);
      }
    }

    const needApiHost =
      cfg.deployHosts &&
      cfg.apiHostInstanceId !== "disabled" &&
      manifest.api_host.sha256 !== prev?.api_host_sha256;
    const needTrainHost =
      cfg.deployHosts &&
      cfg.mergeTrainInstanceId !== "disabled" &&
      manifest.merge_train.sha256 !== prev?.merge_train_sha256;

    const liveLambdas = cfg.deployLambdas
      ? await deps.lambdas.listFunctionsByPrefix(`${cfg.lambdaNamePrefix}-`)
      : {};

    const selfFnName = `${cfg.lambdaNamePrefix}-release-deployer`;
    const pendingLambdaUpdates: { functionName: string; entry: BackendLambdaManifestEntry }[] = [];
    if (cfg.deployLambdas) {
      for (const entry of Object.values(manifest.lambdas)) {
        for (const fnName of targetFunctionsForZip(entry.name, liveLambdas, cfg.lambdaNamePrefix)) {
          if (liveLambdas[fnName] !== entry.base64_sha256) {
            pendingLambdaUpdates.push({ functionName: fnName, entry });
          }
        }
      }
      // Always update release-deployer itself last among all Lambda functions.
      pendingLambdaUpdates.sort((a, b) => {
        const aSelf = a.functionName === selfFnName ? 1 : 0;
        const bSelf = b.functionName === selfFnName ? 1 : 0;
        return aSelf - bSelf || a.functionName.localeCompare(b.functionName);
      });
    }

    const neededArchivePaths = new Set<string>();
    if (needApiHost) neededArchivePaths.add(manifest.api_host.archive_path);
    if (needTrainHost) neededArchivePaths.add(manifest.merge_train.archive_path);
    for (const u of pendingLambdaUpdates) neededArchivePaths.add(u.entry.archive_path);

    const extracted = await readAllEntriesFromArchive(archiveSource, neededArchivePaths, limits);

    // 1. Stage changed host tarballs to S3 artifacts bucket before invoking on-host installers.
    if (needApiHost) {
      const body = extracted.get(manifest.api_host.archive_path)!;
      if (sha256Hex(body) !== manifest.api_host.sha256) throw new Error("api-host archive stream hash mismatch");
      await deps.store.putArchive(`${cfg.releasePrefix}api-host/${manifest.version}.tar.gz`, body);
    }
    if (needTrainHost) {
      const body = extracted.get(manifest.merge_train.archive_path)!;
      if (sha256Hex(body) !== manifest.merge_train.sha256) throw new Error("merge-train archive stream hash mismatch");
      await deps.store.putArchive(`${cfg.releasePrefix}merge-train/${manifest.version}.tar.gz`, body);
    }

    // 2. Update changed Lambda functions (with release-deployer ordered last).
    const updatedLambdas: string[] = [];
    const nextLambdaState: Record<string, string> = { ...liveLambdas };
    for (const { functionName, entry } of pendingLambdaUpdates) {
      const zipBytes = extracted.get(entry.archive_path)!;
      if (sha256Base64(zipBytes) !== entry.base64_sha256) {
        throw new Error(`lambda zip base64 sha256 mismatch for ${entry.zip}`);
      }
      const res = await deps.lambdas.updateFunctionCode(functionName, zipBytes);
      nextLambdaState[functionName] = res.codeSha256;
      updatedLambdas.push(functionName);
    }

    // 3. Roll host releases sequentially (`api-host` then `merge-train`); on-host installer auto-rolls back on failure.
    const updatedHosts: ("api-host" | "merge-train")[] = [];
    if (needApiHost) {
      await deps.hosts.installRelease(cfg.apiHostInstanceId, manifest.version, manifest.api_host.sha256);
      updatedHosts.push("api-host");
    }
    if (needTrainHost) {
      await deps.hosts.installRelease(cfg.mergeTrainInstanceId, manifest.version, manifest.merge_train.sha256);
      updatedHosts.push("merge-train");
    }

    const nextState: ReleaseDeployState = {
      sha: pointer.sha,
      run_id: pointer.run_id,
      digest: pointer.digest,
      version: manifest.version,
      api_host_sha256: needApiHost ? manifest.api_host.sha256 : (prev?.api_host_sha256 ?? manifest.api_host.sha256),
      merge_train_sha256: needTrainHost
        ? manifest.merge_train.sha256
        : (prev?.merge_train_sha256 ?? manifest.merge_train.sha256),
      lambdas: nextLambdaState,
      deployed_at: now().toISOString(),
    };
    await deps.store.putState(stateKey, nextState, currentState?.etag);

    log("deployed", {
      sha: pointer.sha,
      run_id: pointer.run_id,
      version: manifest.version,
      updated_lambdas: updatedLambdas.length,
      updated_hosts: updatedHosts,
    });
    return {
      outcome: "deployed",
      sha: pointer.sha,
      run_id: pointer.run_id,
      version: manifest.version,
      updated_lambdas: updatedLambdas,
      updated_hosts: updatedHosts,
    };
  } finally {
    await downloaded?.cleanup();
  }
}
