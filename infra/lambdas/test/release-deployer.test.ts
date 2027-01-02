// release-deployer: offline Sigstore attestation verification, archive digest checks, S3 host staging,
// self-last Lambda update ordering, SSM host install invocation, and S3 CAS state progression.
import { createHash, generateKeyPairSync, sign, type KeyObject } from "node:crypto";
import { describe, expect, it } from "vitest";
import { createTarGz, type TarEntry } from "../../../scripts/package/tar.ts";
import { MemoryObjectStore } from "../lib/fakes.ts";
import {
  BACKEND_ASSET,
  BUNDLE_ASSET,
  POINTER_ASSET,
  deployBackendRelease,
  targetFunctionsForZip,
  type BackendBundleManifest,
  type HostInstallPort,
  type LambdaCodePort,
  type ReleaseDeployConfig,
} from "../release-deployer/handler.ts";
import { loadConfig, releaseStorePort } from "../release-deployer/main.ts";
import {
  FULCIO,
  GITHUB_ACTIONS_ISSUER,
  IN_TOTO_PAYLOAD_TYPE,
  IN_TOTO_STATEMENT_V1,
  SLSA_PROVENANCE_V1,
  loadTrustedRoots,
  pae,
  type TrustedRoot,
} from "../site-deployer/attestation.ts";
import * as d from "../site-deployer/der.ts";
import { PUBLISH_UPLOADER, type GithubPort, type ReleaseAsset } from "../site-deployer/handler.ts";

const REPO = "acme/platform";
const WORKFLOW = ".github/workflows/release.yml";
const SHA1 = "1111111111111111111111111111111111111111";
const SHA2 = "2222222222222222222222222222222222222222";
const T0 = new Date("2027-01-02T00:00:00Z");
const MIN = 60_000;
const YEAR = 365 * 24 * 3600_000;

const ec = () => generateKeyPairSync("ec", { namedCurve: "prime256v1" });
const ECDSA_SHA256 = d.seq(d.oid("1.2.840.10045.4.3.2"));
const dn = (cn?: string) => (cn ? d.seq(d.set(d.seq(d.oid("2.5.4.3"), d.utf8(cn)))) : d.seq());
const ext = (id: string, value: Uint8Array, critical = false) =>
  d.seq(d.oid(id), ...(critical ? [d.bool(true)] : []), d.octets(value));
let serial = 1;

function makeCert(s: {
  subject?: string;
  issuer: string;
  issuerKey: KeyObject;
  publicKey: KeyObject;
  notBefore: Date;
  notAfter: Date;
  ca?: boolean;
  extensions?: Uint8Array[];
}): Uint8Array {
  const exts = [...(s.extensions ?? [])];
  if (s.ca) {
    exts.push(
      ext("2.5.29.19", d.seq(d.bool(true)), true),
      ext("2.5.29.15", d.bitString(Uint8Array.of(0x06), 1), true),
    );
  }
  const spki = new Uint8Array(s.publicKey.export({ type: "spki", format: "der" }));
  const tbs = d.seq(
    d.ctx(0, d.int(2)),
    d.int(serial++),
    ECDSA_SHA256,
    dn(s.issuer),
    d.seq(d.utcTime(s.notBefore), d.utcTime(s.notAfter)),
    dn(s.subject),
    spki,
    d.ctx(3, d.seq(...exts)),
  );
  return d.seq(tbs, ECDSA_SHA256, d.bitString(new Uint8Array(sign("sha256", tbs, s.issuerKey))));
}

const b64 = (b: Uint8Array | string) => Buffer.from(b).toString("base64");
const sha256Hex = (b: Uint8Array) => createHash("sha256").update(b).digest("hex");
const sha256B64 = (b: Uint8Array) => createHash("sha256").update(b).digest("base64");

function makeCa(cn: string) {
  const root = ec();
  const inter = ec();
  const rootDer = makeCert({
    subject: `${cn} root`,
    issuer: `${cn} root`,
    issuerKey: root.privateKey,
    publicKey: root.publicKey,
    notBefore: new Date(T0.getTime() - YEAR),
    notAfter: new Date(T0.getTime() + YEAR),
    ca: true,
  });
  const interDer = makeCert({
    subject: `${cn} intermediate`,
    issuer: `${cn} root`,
    issuerKey: root.privateKey,
    publicKey: inter.publicKey,
    notBefore: new Date(T0.getTime() - YEAR),
    notAfter: new Date(T0.getTime() + YEAR),
    ca: true,
  });
  return { cn, root, inter, rootDer, interDer };
}

const FULCIO_CA = makeCa("test-fulcio");
const TSA = makeCa("test-tsa");
const TSA_LEAF = ec();
const TSA_LEAF_DER = makeCert({
  subject: "test-tsa signer",
  issuer: "test-tsa intermediate",
  issuerKey: TSA.inter.privateKey,
  publicKey: TSA_LEAF.publicKey,
  notBefore: new Date(T0.getTime() - YEAR),
  notAfter: new Date(T0.getTime() + YEAR),
});
const TLOG = ec();
const TLOG_SPKI = new Uint8Array(TLOG.publicKey.export({ type: "spki", format: "der" }));
const TLOG_ID = createHash("sha256").update(TLOG_SPKI).digest();

const TRUSTED: TrustedRoot = {
  mediaType: "application/vnd.dev.sigstore.trustedroot+json;version=0.1",
  certificateAuthorities: [
    {
      certChain: { certificates: [{ rawBytes: b64(FULCIO_CA.interDer) }, { rawBytes: b64(FULCIO_CA.rootDer) }] },
      validFor: { start: "2025-01-01T00:00:00Z" },
    },
  ],
  timestampAuthorities: [
    {
      certChain: {
        certificates: [
          { rawBytes: b64(TSA_LEAF_DER) },
          { rawBytes: b64(TSA.interDer) },
          { rawBytes: b64(TSA.rootDer) },
        ],
      },
      validFor: { start: "2025-01-01T00:00:00Z" },
    },
  ],
  tlogs: [
    {
      publicKey: {
        rawBytes: b64(TLOG_SPKI),
        keyDetails: "PKIX_ECDSA_P256_SHA_256",
        validFor: { start: "2025-01-01T00:00:00Z" },
      },
      logId: { keyId: b64(TLOG_ID) },
    },
  ],
};
const ROOTS = loadTrustedRoots([TRUSTED]);

function rfc3161(signature: Uint8Array, at: Date): Uint8Array {
  const sha256 = d.seq(d.oid("2.16.840.1.101.3.4.2.1"));
  const tstInfo = d.seq(
    d.int(1),
    d.oid("1.3.6.1.4.1.99999.1"),
    d.seq(sha256, d.octets(createHash("sha256").update(signature).digest())),
    d.int(serial++),
    d.generalizedTime(at),
  );
  const attrs = [
    d.seq(d.oid("1.2.840.113549.1.9.3"), d.set(d.oid("1.2.840.113549.1.9.16.1.4"))),
    d.seq(d.oid("1.2.840.113549.1.9.4"), d.set(d.octets(createHash("sha256").update(tstInfo).digest()))),
  ];
  const sig = new Uint8Array(sign("sha256", d.tlv(0x31, ...attrs), TSA_LEAF.privateKey));
  const signerInfo = d.seq(
    d.int(1),
    d.seq(dn("test-tsa intermediate"), d.int(1)),
    sha256,
    d.tlv(0xa0, ...attrs),
    ECDSA_SHA256,
    d.octets(sig),
  );
  const signedData = d.seq(
    d.int(3),
    d.set(sha256),
    d.seq(d.oid("1.2.840.113549.1.9.16.1.4"), d.ctx(0, d.octets(tstInfo))),
    d.set(signerInfo),
  );
  return d.seq(d.oid("1.2.840.113549.1.7.2"), d.ctx(0, signedData));
}

function makeSigstoreBundle(opts: {
  digest: string;
  sha: string;
  runId: number;
  workflow?: string;
  ref?: string;
}): Uint8Array {
  const wf = opts.workflow ?? WORKFLOW;
  const ref = opts.ref ?? "refs/heads/main";
  const key = ec();
  const signer = `https://github.com/${REPO}/${wf}@${ref}`;
  const leafDer = makeCert({
    issuer: "test-fulcio intermediate",
    issuerKey: FULCIO_CA.inter.privateKey,
    publicKey: key.publicKey,
    notBefore: new Date(T0.getTime() - MIN),
    notAfter: new Date(T0.getTime() + 9 * MIN),
    extensions: [
      ext("2.5.29.15", d.bitString(Uint8Array.of(0x80), 7), true),
      ext("2.5.29.37", d.seq(d.oid("1.3.6.1.5.5.7.3.3"))),
      ext("2.5.29.17", d.seq(d.tlv(0x86, new TextEncoder().encode(signer))), true),
      ext(FULCIO.issuer, d.utf8(GITHUB_ACTIONS_ISSUER)),
      ext(FULCIO.buildSignerUri, d.utf8(signer)),
      ext(FULCIO.runnerEnvironment, d.utf8("github-hosted")),
      ext(FULCIO.sourceRepositoryUri, d.utf8(`https://github.com/${REPO}`)),
      ext(FULCIO.sourceRepositoryDigest, d.utf8(opts.sha)),
      ext(FULCIO.sourceRepositoryRef, d.utf8(ref)),
      ext(FULCIO.buildConfigUri, d.utf8(signer)),
      ext(FULCIO.buildTrigger, d.utf8("push")),
      ext(FULCIO.runInvocationUri, d.utf8(`https://github.com/${REPO}/actions/runs/${opts.runId}/attempts/1`)),
    ],
  });
  const statement = {
    _type: IN_TOTO_STATEMENT_V1,
    subject: [{ name: BACKEND_ASSET, digest: { sha256: opts.digest } }],
    predicateType: SLSA_PROVENANCE_V1,
    predicate: {
      buildDefinition: {
        buildType: "https://actions.github.io/buildtypes/workflow/v1",
        externalParameters: { workflow: { ref, repository: `https://github.com/${REPO}`, path: wf } },
        resolvedDependencies: [{ uri: `git+https://github.com/${REPO}@${ref}`, digest: { gitCommit: opts.sha } }],
      },
    },
  };
  const payload = Buffer.from(JSON.stringify(statement));
  const sig = new Uint8Array(sign("sha256", pae(IN_TOTO_PAYLOAD_TYPE, payload), key.privateKey));
  return Buffer.from(
    JSON.stringify({
      mediaType: "application/vnd.dev.sigstore.bundle.v0.3+json",
      verificationMaterial: {
        certificate: { rawBytes: b64(leafDer) },
        tlogEntries: [],
        timestampVerificationData: { rfc3161Timestamps: [{ signedTimestamp: b64(rfc3161(sig, T0)) }] },
      },
      dsseEnvelope: {
        payload: b64(payload),
        payloadType: IN_TOTO_PAYLOAD_TYPE,
        signatures: [{ sig: b64(sig), keyid: "" }],
      },
    }),
  );
}

function buildBackendArchive(opts: {
  version: string;
  commit: string;
  apiTar?: Uint8Array;
  trainTar?: Uint8Array;
  lambdas?: Record<string, Uint8Array>;
}) {
  const apiBytes = opts.apiTar ?? Buffer.from(`api-host-${opts.version}`);
  const trainBytes = opts.trainTar ?? Buffer.from(`merge-train-${opts.version}`);
  const lambdaInputs = opts.lambdas ?? {
    hygiene: Buffer.from("hygiene-v1"),
    broker: Buffer.from("broker-v1"),
    "release-deployer": Buffer.from("release-deployer-v1"),
  };
  const entries: TarEntry[] = [
    { name: `api-host/api-host-${opts.version}.tar.gz`, data: apiBytes },
    { name: `merge-train/merge-train-${opts.version}.tar.gz`, data: trainBytes },
  ];
  const lambdas: BackendBundleManifest["lambdas"] = {};
  for (const [name, bytes] of Object.entries(lambdaInputs)) {
    const archivePath = `lambda/${name}.zip`;
    entries.push({ name: archivePath, data: bytes });
    lambdas[name] = {
      name,
      zip: `${name}.zip`,
      archive_path: archivePath,
      sha256: sha256Hex(bytes),
      base64_sha256: sha256B64(bytes),
      bytes: bytes.byteLength,
    };
  }
  const manifest: BackendBundleManifest = {
    schema: "shrincs-backend-bundle/1",
    version: opts.version,
    git_commit: opts.commit,
    api_host: {
      version: opts.version,
      artifact: `api-host-${opts.version}.tar.gz`,
      archive_path: `api-host/api-host-${opts.version}.tar.gz`,
      sha256: sha256Hex(apiBytes),
      bytes: apiBytes.byteLength,
    },
    merge_train: {
      version: opts.version,
      artifact: `merge-train-${opts.version}.tar.gz`,
      archive_path: `merge-train/merge-train-${opts.version}.tar.gz`,
      sha256: sha256Hex(trainBytes),
      bytes: trainBytes.byteLength,
    },
    lambdas,
  };
  entries.push({ name: "bundle-manifest.json", data: Buffer.from(JSON.stringify(manifest)) });
  const archive = createTarGz(entries);
  return { archive, digest: sha256Hex(archive), manifest };
}

function baseCfg(over: Partial<ReleaseDeployConfig> = {}): ReleaseDeployConfig {
  return {
    repo: REPO,
    releasePrefix: "releases/",
    releaseTag: "backend-current",
    workflowPath: WORKFLOW,
    lambdaNamePrefix: "shrincs-review",
    apiHostInstanceId: "i-01111111111111111",
    mergeTrainInstanceId: "i-02222222222222222",
    deployHosts: true,
    deployLambdas: true,
    ...over,
  };
}

function fakeGithub(opts: {
  sha: string;
  runId: number;
  archive: Uint8Array;
  bundle: Uint8Array;
  digestOverride?: string;
  uploader?: string;
  compareStatus?: "ahead" | "behind" | "identical" | "diverged";
}): GithubPort {
  const uploader = opts.uploader ?? PUBLISH_UPLOADER;
  const pointer = Buffer.from(
    JSON.stringify({
      sha: opts.sha,
      run_id: opts.runId,
      digest: `sha256:${opts.digestOverride ?? sha256Hex(opts.archive)}`,
    }),
  );
  const assets: ReleaseAsset[] = [
    { id: 1, name: POINTER_ASSET, size: pointer.byteLength, uploader },
    { id: 2, name: BACKEND_ASSET, size: opts.archive.byteLength, uploader },
    { id: 3, name: BUNDLE_ASSET, size: opts.bundle.byteLength, uploader },
  ];
  return {
    async getRelease() {
      return { assets };
    },
    async downloadAsset(asset) {
      if (asset.name === POINTER_ASSET) return pointer;
      if (asset.name === BACKEND_ASSET) return opts.archive;
      if (asset.name === BUNDLE_ASSET) return opts.bundle;
      throw new Error(`unexpected asset ${asset.name}`);
    },
    async compare() {
      return opts.compareStatus ?? "ahead";
    },
  };
}

describe("release-deployer", () => {
  it("verifies real Sigstore attestation, updates changed Lambdas (self last), stages S3 host tarballs, and invokes SSM host installers", async () => {
    const s3 = new MemoryObjectStore();
    const store = releaseStorePort(s3, "artifacts-bucket");
    const built = buildBackendArchive({ version: "111111111111", commit: SHA1 });
    const bundle = makeSigstoreBundle({ digest: built.digest, sha: SHA1, runId: 500 });

    const liveFns: Record<string, string> = {
      "shrincs-review-hygiene": "old-hash",
      "shrincs-review-broker-hygiene": "old-broker",
      "shrincs-review-broker-merge": sha256B64(Buffer.from("broker-v1")), // already up to date!
      "shrincs-review-release-deployer": "old-self",
      "shrincs-review-edge-not-found": "edge-never-touched",
    };
    const updateOrder: string[] = [];
    const lambdas: LambdaCodePort = {
      async listFunctionsByPrefix() {
        return { ...liveFns };
      },
      async updateFunctionCode(fn, zipBytes) {
        updateOrder.push(fn);
        const h = sha256B64(zipBytes);
        liveFns[fn] = h;
        return { codeSha256: h };
      },
    };

    const hostCalls: { instanceId: string; version: string; sha256: string }[] = [];
    const hosts: HostInstallPort = {
      async installRelease(instanceId, version, sha256) {
        hostCalls.push({ instanceId, version, sha256 });
      },
    };

    const res = await deployBackendRelease(baseCfg(), {
      github: fakeGithub({ sha: SHA1, runId: 500, archive: built.archive, bundle }),
      store,
      lambdas,
      hosts,
      roots: ROOTS,
    });

    expect(res).toEqual({
      outcome: "deployed",
      sha: SHA1,
      run_id: 500,
      version: "111111111111",
      updated_lambdas: [
        "shrincs-review-broker-hygiene",
        "shrincs-review-hygiene",
        "shrincs-review-release-deployer",
      ],
      updated_hosts: ["api-host", "merge-train"],
    });
    // Self (`release-deployer`) is updated strictly last, and unchanged `broker-merge` + `edge-not-found` are skipped.
    expect(updateOrder).toEqual([
      "shrincs-review-broker-hygiene",
      "shrincs-review-hygiene",
      "shrincs-review-release-deployer",
    ]);
    expect(hostCalls).toEqual([
      { instanceId: "i-01111111111111111", version: "111111111111", sha256: built.manifest.api_host.sha256 },
      { instanceId: "i-02222222222222222", version: "111111111111", sha256: built.manifest.merge_train.sha256 },
    ]);
    expect(await s3.get("artifacts-bucket", "releases/api-host/111111111111.tar.gz")).toBeDefined();
    expect(await s3.get("artifacts-bucket", "releases/merge-train/111111111111.tar.gz")).toBeDefined();

    // Second poll of same release is an immediate up-to-date no-op.
    const res2 = await deployBackendRelease(baseCfg(), {
      github: fakeGithub({ sha: SHA1, runId: 500, archive: built.archive, bundle }),
      store,
      lambdas,
      hosts,
      roots: ROOTS,
    });
    expect(res2).toEqual({ outcome: "up-to-date", sha: SHA1, run_id: 500 });

    // Next release that changes ONLY one Lambda skips host S3 uploads and SSM host restarts completely!
    const built2 = buildBackendArchive({
      version: "222222222222",
      commit: SHA2,
      apiTar: Buffer.from("api-host-111111111111"), // identical bytes -> identical sha256!
      trainTar: Buffer.from("merge-train-111111111111"), // identical bytes -> identical sha256!
      lambdas: {
        hygiene: Buffer.from("hygiene-v2-changed"),
        broker: Buffer.from("broker-v1"),
        "release-deployer": Buffer.from("release-deployer-v1"),
      },
    });
    const bundle2 = makeSigstoreBundle({ digest: built2.digest, sha: SHA2, runId: 501 });
    const res3 = await deployBackendRelease(baseCfg(), {
      github: fakeGithub({ sha: SHA2, runId: 501, archive: built2.archive, bundle: bundle2 }),
      store,
      lambdas,
      hosts,
      roots: ROOTS,
    });
    expect(res3).toEqual({
      outcome: "deployed",
      sha: SHA2,
      run_id: 501,
      version: "222222222222",
      updated_lambdas: ["shrincs-review-hygiene"],
      updated_hosts: [],
    });
    expect(hostCalls).toHaveLength(2);
  });

  it("rejects bad uploaders, forged workflow attestations, stale run_ids, and behind commits", async () => {
    const s3 = new MemoryObjectStore();
    const store = releaseStorePort(s3, "artifacts-bucket");
    const built = buildBackendArchive({ version: "111111111111", commit: SHA1 });
    const validBundle = makeSigstoreBundle({ digest: built.digest, sha: SHA1, runId: 500 });
    const wrongWorkflowBundle = makeSigstoreBundle({
      digest: built.digest,
      sha: SHA1,
      runId: 500,
      workflow: ".github/workflows/site.yml",
    });

    const noopLambdas: LambdaCodePort = {
      listFunctionsByPrefix: async () => ({}),
      updateFunctionCode: async () => ({ codeSha256: "" }),
    };
    const noopHosts: HostInstallPort = { installRelease: async () => {} };

    const badUploader = await deployBackendRelease(baseCfg(), {
      github: fakeGithub({ sha: SHA1, runId: 500, archive: built.archive, bundle: validBundle, uploader: "mallory" }),
      store,
      lambdas: noopLambdas,
      hosts: noopHosts,
      roots: ROOTS,
    });
    expect(badUploader).toMatchObject({ outcome: "rejected", code: "bad-uploader" });

    const badWorkflow = await deployBackendRelease(baseCfg(), {
      github: fakeGithub({ sha: SHA1, runId: 500, archive: built.archive, bundle: wrongWorkflowBundle }),
      store,
      lambdas: noopLambdas,
      hosts: noopHosts,
      roots: ROOTS,
    });
    expect(badWorkflow.outcome).toBe("rejected");
    if (badWorkflow.outcome === "rejected") expect(badWorkflow.code).toMatch(/^attestation:/);

    await deployBackendRelease(baseCfg(), {
      github: fakeGithub({ sha: SHA1, runId: 500, archive: built.archive, bundle: validBundle }),
      store,
      lambdas: noopLambdas,
      hosts: noopHosts,
      roots: ROOTS,
    });

    const behind = await deployBackendRelease(baseCfg(), {
      github: fakeGithub({
        sha: SHA2,
        runId: 501,
        archive: built.archive,
        bundle: validBundle,
        compareStatus: "behind",
      }),
      store,
      lambdas: noopLambdas,
      hosts: noopHosts,
      roots: ROOTS,
    });
    expect(behind).toMatchObject({ outcome: "rejected", code: "not-ahead" });
  });

  it("validates loadConfig and broker zip fan-out mapping", () => {
    expect(
      targetFunctionsForZip(
        "broker",
        {
          "shrincs-review-broker-hygiene": "a",
          "shrincs-review-broker-train": "b",
          "shrincs-review-hygiene": "c",
        },
        "shrincs-review",
      ),
    ).toEqual(["shrincs-review-broker-hygiene", "shrincs-review-broker-train"]);
    expect(targetFunctionsForZip("edge-not-found", { "shrincs-review-edge-not-found": "x" }, "shrincs-review")).toEqual([]);

    const cfg = loadConfig({
      ARTIFACTS_BUCKET: "bkt",
      API_HOST_INSTANCE_ID: "i-0123456789abcdef0",
      MERGE_TRAIN_INSTANCE_ID: "disabled",
      LAMBDA_NAME_PREFIX: "shrincs-review",
      PLATFORM_REPO: REPO,
      ATTESTATION_SIGNER_WORKFLOW: `${REPO}/${WORKFLOW}`,
      BROKER_FUNCTION_NAME: "none",
      AWS_REGION: "us-east-1",
    });
    expect(cfg.releaseTag).toBe("backend-current");
    expect(cfg.mergeTrainInstanceId).toBe("disabled");
  });
});
