// Lambda entrypoint for `release-deployer` (Node 22, ESM; T-25, ADRs 5050/5051/5100).
// Invoked asynchronously by `webhook-ingest` after a successful `release.yml` run on `main`, by an EventBridge
// schedule, or manually. Verifies the offline Sigstore attestation of `backend-current` and rolls changed Lambda
// zips and host archives (`api-host`, `merge-train`). Reserved concurrency 1; state written with S3 CAS (`If-Match`).
import {
  LambdaClient,
  ListFunctionsCommand,
  UpdateFunctionCodeCommand,
} from "@aws-sdk/client-lambda";
import {
  GetCommandInvocationCommand,
  SSMClient,
  SendCommandCommand,
} from "@aws-sdk/client-ssm";
import { LambdaInvoker } from "../lib/aws/lambda.ts";
import { S3ObjectStore } from "../lib/aws/s3.ts";
import type { SdkClient } from "../lib/aws/sdk.ts";
import { AnonymousTokenSource, BrokerTokenSource } from "../lib/broker-client.ts";
import { intEnv, makeLogger, readEnv, type Logger } from "../lib/env.ts";
import { GitHubClient, RateLimitedError } from "../lib/github.ts";
import type { FetchLike, FunctionInvoker, Sleep, TokenSource, VersionedObjectStore } from "../lib/ports.ts";
import type { LoadedRoots } from "../site-deployer/attestation.ts";
import {
  DEFAULT_PEEK_TIMEOUT_MS,
  SITE_DOWNLOAD_TIMEOUT_MS,
  githubPort,
  loadBundledRoots,
  readCapped,
} from "../site-deployer/main.ts";
import {
  POINTER_ASSET,
  deployBackendRelease,
  validateReleasePrefix,
  type HostInstallPort,
  type LambdaCodePort,
  type ReleaseDeployConfig,
  type ReleaseDeployResult,
  type ReleaseDeployState,
  type ReleaseStorePort,
} from "./handler.ts";

export const REQUIRED_ENV = [
  "ARTIFACTS_BUCKET",
  "API_HOST_INSTANCE_ID",
  "MERGE_TRAIN_INSTANCE_ID",
  "LAMBDA_NAME_PREFIX",
  "PLATFORM_REPO",
  "ATTESTATION_SIGNER_WORKFLOW",
  "BROKER_FUNCTION_NAME",
  "AWS_REGION",
] as const;

export const OPTIONAL_ENV = [
  "RELEASE_PREFIX",
  "RELEASE_TAG",
  "WORKFLOW_PATH",
  "ATTESTATION_REF",
  "MIN_BACKEND_SHA",
  "DEPLOY_HOSTS",
  "DEPLOY_LAMBDAS",
  "GITHUB_API_BASE",
  "GITHUB_CALL_BUDGET",
] as const;

export const DEFAULTS = {
  RELEASE_PREFIX: "releases/",
  RELEASE_TAG: "backend-current",
  WORKFLOW_PATH: ".github/workflows/release.yml",
  ATTESTATION_REF: "refs/heads/main",
} as const;

const WORKFLOW_RE = /^\.github\/workflows\/[A-Za-z0-9_.-]+\.ya?ml$/;
const INSTANCE_OR_DISABLED_RE = /^(?:i-[0-9a-f]{8,17}|disabled)$/;
const VERSION_RE = /^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$/;
const HEX64_RE = /^[0-9a-f]{64}$/;

export interface ReleaseDeployerConfig extends ReleaseDeployConfig {
  bucket: string;
  brokerFunctionName: string;
  region: string;
  githubApiBase?: string;
  callBudget: number;
}

export function loadConfig(env: Record<string, string | undefined> = process.env): ReleaseDeployerConfig {
  const e = readEnv(REQUIRED_ENV, OPTIONAL_ENV, env);
  const signer = /^([A-Za-z0-9-]{1,39}\/[A-Za-z0-9._-]{1,100})\/(\.github\/workflows\/[A-Za-z0-9_.-]+\.ya?ml)$/.exec(
    e.ATTESTATION_SIGNER_WORKFLOW,
  );
  if (!signer) {
    throw new Error("release-deployer: ATTESTATION_SIGNER_WORKFLOW must be <owner>/<repo>/.github/workflows/<file>.yml");
  }
  const [, signerRepo, signerPath] = signer as unknown as [string, string, string];
  if (signerRepo.toLowerCase() !== e.PLATFORM_REPO.toLowerCase()) {
    throw new Error(`release-deployer: ATTESTATION_SIGNER_WORKFLOW repo ${signerRepo} is not PLATFORM_REPO ${e.PLATFORM_REPO}`);
  }
  const workflowPath = e.WORKFLOW_PATH ?? signerPath;
  if (!WORKFLOW_RE.test(workflowPath) || workflowPath !== signerPath) {
    throw new Error("release-deployer: WORKFLOW_PATH must match ATTESTATION_SIGNER_WORKFLOW");
  }
  const ref = e.ATTESTATION_REF ?? DEFAULTS.ATTESTATION_REF;
  if (ref !== DEFAULTS.ATTESTATION_REF) {
    throw new Error("release-deployer: ATTESTATION_REF must be refs/heads/main");
  }
  if (!INSTANCE_OR_DISABLED_RE.test(e.API_HOST_INSTANCE_ID)) {
    throw new Error("release-deployer: API_HOST_INSTANCE_ID must be an instance ID or 'disabled'");
  }
  if (!INSTANCE_OR_DISABLED_RE.test(e.MERGE_TRAIN_INSTANCE_ID)) {
    throw new Error("release-deployer: MERGE_TRAIN_INSTANCE_ID must be an instance ID or 'disabled'");
  }
  if (!/^[a-z0-9][a-z0-9-]{1,40}$/.test(e.LAMBDA_NAME_PREFIX)) {
    throw new Error("release-deployer: LAMBDA_NAME_PREFIX is invalid");
  }
  const minSha = e.MIN_BACKEND_SHA;
  if (minSha !== undefined && !/^[0-9a-f]{40}$/.test(minSha)) {
    throw new Error("release-deployer: MIN_BACKEND_SHA must be a 40-hex commit");
  }

  return {
    bucket: e.ARTIFACTS_BUCKET,
    brokerFunctionName: e.BROKER_FUNCTION_NAME,
    region: e.AWS_REGION,
    repo: e.PLATFORM_REPO,
    releasePrefix: validateReleasePrefix(e.RELEASE_PREFIX ?? DEFAULTS.RELEASE_PREFIX),
    releaseTag: e.RELEASE_TAG ?? DEFAULTS.RELEASE_TAG,
    workflowPath,
    ref,
    minSha,
    lambdaNamePrefix: e.LAMBDA_NAME_PREFIX,
    apiHostInstanceId: e.API_HOST_INSTANCE_ID,
    mergeTrainInstanceId: e.MERGE_TRAIN_INSTANCE_ID,
    deployHosts: (e.DEPLOY_HOSTS ?? "true").toLowerCase() !== "false",
    deployLambdas: (e.DEPLOY_LAMBDAS ?? "true").toLowerCase() !== "false",
    githubApiBase: e.GITHUB_API_BASE,
    callBudget: intEnv(e.GITHUB_CALL_BUDGET, 30, 5, 200),
  };
}

export function releaseStorePort(store: VersionedObjectStore, bucket: string): ReleaseStorePort {
  return {
    async getState(key) {
      const obj = await store.getVersioned(bucket, key);
      if (!obj) return undefined;
      const state = JSON.parse(Buffer.from(obj.body).toString("utf8")) as ReleaseDeployState;
      return { state, etag: obj.etag };
    },
    async putState(key, state, ifMatch) {
      const payload = Buffer.from(`${JSON.stringify(state, null, 2)}\n`, "utf8");
      const ok =
        ifMatch === undefined
          ? await store.putIfAbsent(bucket, key, payload, { contentType: "application/json" })
          : await store.putIfMatch(bucket, key, payload, ifMatch, {
              contentType: "application/json",
              cacheControl: "no-cache",
            });
      if (!ok) throw new Error(`release-deployer: ${key} changed concurrently during deploy`);
    },
    async putArchive(key, body) {
      await store.put(bucket, key, Buffer.from(body.buffer, body.byteOffset, body.byteLength), {
        contentType: "application/gzip",
      });
    },
  };
}

export function awsLambdaCodePort(client: SdkClient = new LambdaClient({})): LambdaCodePort {
  return {
    async listFunctionsByPrefix(prefix) {
      const out: Record<string, string> = {};
      let marker: string | undefined;
      do {
        const res = await client.send(new ListFunctionsCommand({ Marker: marker, MaxItems: 50 }));
        for (const fn of (res.Functions ?? []) as { FunctionName?: string; CodeSha256?: string }[]) {
          if (typeof fn.FunctionName === "string" && fn.FunctionName.startsWith(prefix) && typeof fn.CodeSha256 === "string") {
            out[fn.FunctionName] = fn.CodeSha256;
          }
        }
        marker = typeof res.NextMarker === "string" && res.NextMarker ? res.NextMarker : undefined;
      } while (marker);
      return out;
    },
    async updateFunctionCode(functionName, zipBytes) {
      const res = await client.send(
        new UpdateFunctionCodeCommand({
          FunctionName: functionName,
          ZipFile: Buffer.from(zipBytes.buffer, zipBytes.byteOffset, zipBytes.byteLength),
        }),
      );
      if (typeof res.CodeSha256 !== "string" || !res.CodeSha256) {
        throw new Error(`UpdateFunctionCode(${functionName}) returned no CodeSha256`);
      }
      return { codeSha256: res.CodeSha256 };
    },
  };
}

export function awsSsmHostInstallPort(
  client: SdkClient = new SSMClient({}),
  sleep: Sleep = (ms) => new Promise((r) => setTimeout(r, ms)),
  maxPolls = 130,
  pollIntervalMs = 5000,
): HostInstallPort {
  return {
    async installRelease(instanceId, version, sha256) {
      if (!VERSION_RE.test(version) || !HEX64_RE.test(sha256)) {
        throw new Error("refusing host install with invalid version or sha256");
      }
      const sendRes = await client.send(
        new SendCommandCommand({
          InstanceIds: [instanceId],
          DocumentName: "AWS-RunShellScript",
          TimeoutSeconds: 660,
          Comment: `shrincs release-deployer ${version}`,
          Parameters: {
            commands: [`sudo /usr/local/sbin/shrincs-install-release ${version} ${sha256}`],
          },
        }),
      );
      const commandId = sendRes?.Command?.CommandId as string | undefined;
      if (!commandId) throw new Error(`SSM SendCommand to ${instanceId} returned no CommandId`);

      for (let i = 0; i < maxPolls; i++) {
        await sleep(pollIntervalMs);
        let inv: { Status?: string; StandardErrorContent?: string } | undefined;
        try {
          inv = await client.send(
            new GetCommandInvocationCommand({ CommandId: commandId, InstanceId: instanceId }),
          );
        } catch (err) {
          if ((err as { name?: string })?.name === "InvocationDoesNotExist") continue;
          throw err;
        }
        const status = inv?.Status ?? "Pending";
        if (status === "Success") return;
        if (status === "Failed" || status === "Cancelled" || status === "TimedOut" || status === "Cancelling") {
          throw new Error(
            `shrincs-install-release ${version} on ${instanceId} ended with ${status}: ${(inv?.StandardErrorContent ?? "").slice(0, 400)}`,
          );
        }
      }
      throw new Error(`timed out waiting for shrincs-install-release ${version} on ${instanceId}`);
    },
  };
}

async function peekBackendPointerPublic(
  fetchFn: FetchLike,
  repo: string,
  tag: string,
  timeoutMs = DEFAULT_PEEK_TIMEOUT_MS,
): Promise<Uint8Array | undefined> {
  const url = `https://github.com/${repo}/releases/download/${encodeURIComponent(tag)}/${POINTER_ASSET}`;
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const res = await fetchFn(url, {
      method: "GET",
      redirect: "follow",
      signal: controller.signal,
      headers: { accept: "application/octet-stream" },
    });
    if (!res.ok || !res.body) {
      await res.body?.cancel().catch(() => {});
      return undefined;
    }
    const len = Number(res.headers.get("content-length"));
    return await readCapped(res.body, Number.isFinite(len) && len > 0 ? len : undefined, 4096);
  } catch {
    return undefined;
  } finally {
    clearTimeout(timer);
  }
}

export interface ReleaseDeployerPorts {
  invoker: FunctionInvoker;
  store: VersionedObjectStore;
  lambdas: LambdaCodePort;
  hosts: HostInstallPort;
  tokens?: TokenSource;
  fetch?: FetchLike;
  sleep?: Sleep;
  roots?: LoadedRoots;
  logger?: Logger;
  now?: () => Date;
  spillDir?: string;
}

export function makeReleaseDeployer(cfg: ReleaseDeployerConfig, ports: ReleaseDeployerPorts) {
  const log = ports.logger ?? makeLogger({ fn: "release-deployer" });
  const tokens =
    ports.tokens ??
    (cfg.brokerFunctionName === "none"
      ? new AnonymousTokenSource()
      : new BrokerTokenSource(ports.invoker, cfg.brokerFunctionName));
  const roots = ports.roots ?? loadBundledRoots();
  const store = releaseStorePort(ports.store, cfg.bucket);

  return async (event?: unknown): Promise<ReleaseDeployResult> => {
    const delivery =
      typeof (event as { delivery?: unknown } | null)?.delivery === "string"
        ? (event as { delivery: string }).delivery
        : undefined;
    const gh = new GitHubClient({
      tokens,
      repo: cfg.repo,
      baseUrl: cfg.githubApiBase,
      fetch: ports.fetch,
      sleep: ports.sleep,
      budget: cfg.callBudget,
      downloadTimeoutMs: SITE_DOWNLOAD_TIMEOUT_MS,
    });
    const fetchFn: FetchLike = ports.fetch ?? ((input, init) => fetch(input, init));
    const peek =
      delivery === undefined && !cfg.githubApiBase
        ? () => peekBackendPointerPublic(fetchFn, cfg.repo, cfg.releaseTag)
        : undefined;

    try {
      return await deployBackendRelease(
        cfg,
        {
          github: githubPort(gh, peek, ports.spillDir),
          store,
          lambdas: ports.lambdas,
          hosts: ports.hosts,
          roots,
          log: (msg, fields) =>
            msg === "rejected"
              ? log.warn(`release-deployer.${msg}`, { delivery, ...fields })
              : log.info(`release-deployer.${msg.replace(/\s+/g, "-")}`, { delivery, ...fields }),
        },
        ports.now,
      );
    } catch (err) {
      if (err instanceof RateLimitedError) {
        log.warn("release-deployer.rate-limited", { delivery, wait_ms: err.waitMs });
        return { outcome: "rate-limited", wait_ms: err.waitMs };
      }
      throw err;
    }
  };
}

let h: ReturnType<typeof makeReleaseDeployer> | undefined;
export async function handler(event?: unknown): Promise<ReleaseDeployResult> {
  h ??= makeReleaseDeployer(loadConfig(), {
    invoker: new LambdaInvoker(),
    store: new S3ObjectStore(),
    lambdas: awsLambdaCodePort(),
    hosts: awsSsmHostInstallPort(),
  });
  return h(event);
}
