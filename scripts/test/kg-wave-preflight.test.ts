import { describe, expect, it } from "vitest";
import type { AgentDeclaration, RepoContent } from "../../checker/src/model.ts";
import { runKgWavePreflight } from "../campaigns/kg-wave-preflight.ts";
import type { SeedQuestionInput } from "../campaigns/seed.ts";

const COMMIT = "1111111111111111111111111111111111111111";
const BLOB = "2222222222222222222222222222222222222222";
const AGENT: AgentDeclaration = {
  tool: "claude-code",
  model: "claude-opus-5-5",
  autonomy: "supervised",
  operator_reviewed: true,
  protocol_version: "0.3.13",
  guardrail_encountered: false,
};

function makeFixtureRepo(): RepoContent {
  return {
    root: "/tmp/kg-wave-preflight-fixture",
    baselineCurrent: "R4",
    governance: {
      maintainers: [{ id: 1, login: "maint", since: "2026-12-01", reason: "founder", granted_by: "bootstrap" }],
      badges: [],
      exceptions: [],
      conflicts: [],
    },
    campaigns: [],
    people: [],
    reviews: [],
    decisions: [],
    coverage: [],
    tasks: [],
    leads: [],
    pins: [
      {
        path: "baseline/external/PIN-EXT-ext-pilot.md",
        body: "Pilot pin.",
        data: {
          id: "PIN-EXT-ext-pilot",
          type: "baseline-pin",
          title: "Pilot repository pin",
          summary: "Pinned commit for KG wave preflight testing.",
          license: "MIT",
          baseline: "EXT",
          key: "ext-pilot",
          repo: "shrincsnet/pilot-lib",
          commit: COMMIT,
          object_format: "sha1",
          role: "reference",
          family: "A",
          bip_window: "n/a",
          constant_time_claim: false,
          date_pinned: "2027-01-01",
          paths: {
            "src/verifier.rs": BLOB,
            "src/batch.rs": BLOB,
          },
        },
      },
    ],
    nodes: [
      {
        path: "graph/code/COD-pilot-verifier.md",
        body: "Verifier node.",
        data: {
          id: "COD-pilot-verifier",
          type: "code-location",
          title: "Pilot verifier entrypoints",
          summary: "Verifier module.",
          authors: [1],
          agent: AGENT,
          created: "2027-01-01",
          updated: "2027-01-01",
          license: "MIT",
          baseline: "R4",
          pins: [
            { pin: "PIN-EXT-ext-pilot", path: "src/verifier.rs", blob: BLOB, lines: "100-180", permalink: `https://github.com/shrincsnet/pilot-lib/blob/${COMMIT}/src/verifier.rs#L100-L180` },
            { pin: "PIN-EXT-ext-pilot", path: "src/batch.rs", blob: BLOB, lines: "10-90", permalink: `https://github.com/shrincsnet/pilot-lib/blob/${COMMIT}/src/batch.rs#L10-L90` },
          ],
        },
      },
    ],
    findings: [
      {
        dir: "findings/FND-000101",
        evidence: [],
        decisions: [
          {
            path: "findings/FND-000101/decisions/DEC-000101.md",
            body: "Accepted.",
            data: {
              id: "DEC-000101",
              type: "decision",
              title: "Accept FND-000101",
              summary: "Confirmed.",
              authors: [1],
              agent: AGENT,
              created: "2027-01-01",
              updated: "2027-01-01",
              license: "MIT",
              subject: "FND-000101",
              kind: "contested-adjudication",
              outcome: "accepted",
              verified_severity: "high",
              reason: "Confirmed.",
            },
          },
        ],
        reviews: [],
        finding: {
          path: "findings/FND-000101/finding.md",
          body: "Body.",
          data: {
            id: "FND-000101",
            type: "finding",
            title: "Signature verifier skips sighash flag bounds check on malformed witness",
            summary: "Sighash flag check skipped.",
            authors: [2],
            agent: AGENT,
            created: "2027-01-01",
            updated: "2027-01-01",
            license: "MIT",
            finding_type: "impl-bug",
            defect_class: "sighash-flag-canonicality",
            claim: "Under non-canonical sighash byte, verify_sig accepts invalid flag.",
            targets: ["COD-pilot-verifier"],
            baseline: "R4",
            claimed_severity: "high",
            severity_argument: "High.",
            assumptions: ["none"],
            evidence: "source",
            finder_confidence: 0.9,
            prior_art: "None.",
            task: "TASK-000001",
            lease: "LSE-000001",
            pins: [{ pin: "PIN-EXT-ext-pilot", path: "src/verifier.rs", blob: BLOB, lines: "120-150", symbol: "verify_sig" }],
          },
        },
      },
    ],
    graveyard: [
      {
        path: "graveyard/GRV-000201.md",
        body: "Hold.",
        data: {
          id: "GRV-000201",
          type: "graveyard",
          title: "Single-input public key length check holds",
          summary: "Checked 49-byte key prefix.",
          authors: [3],
          agent: AGENT,
          created: "2027-01-01",
          updated: "2027-01-01",
          license: "MIT",
          kind: "null-result",
          reason_code: "claim-survived",
          subject: "COD-pilot-verifier",
          what_was_tried: "Checked key length.",
          where_it_broke: "Length enforced.",
          reusable_parts: "49-byte check.",
          boundary_tested: {
            condition: "Key prefix parsing",
            held_under: "Single-signature verify_sig path",
            untested_beyond: "Batch verifier path in src/batch.rs",
          },
          reusable_claims: [
            { pin_index: 0, lines: "102-112", symbol: "parse_pk", kind: "invariant", fact: "parse_pk rejects any slice whose length is not 49 bytes." },
          ],
          pins: [{ pin: "PIN-EXT-ext-pilot", path: "src/verifier.rs", blob: BLOB, lines: "100-115", symbol: "parse_pk" }],
        },
      },
    ],
  };
}

function makeManifest(seedCount: number, bypassWindow: boolean): string {
  return `id: pilot-wave
title: "Pilot KG Wave"
status: active
owner: 1
stratum: auxiliary-apps
subject: reference
targets:
  - pin_key: ext-pilot
    repo: shrincsnet/pilot-lib
    commit: "${COMMIT}"
    constant_time_claim: false
seeding:
  seed_count: ${seedCount}
  task_kind: lead-research
  min_tier: T1
  slots: 1
  priority: 45
  skill_tracks: [cryptography]
  scope_author_maintainer: true
fan_out:
  enabled: true
  max_depth: 1
  per_task_min: 0
  per_task_max: 2
  child_priority: 44
  child_slots: 1
  child_inline_prompt: true
  terminal_follow_ups: forbid
  total_task_cap: 1500
  bypass_daily_asker_cap: false
dispatch:
  max_window_share_pct: 20
  replenish_auto_source: false
  bypass_active_window: ${bypassWindow}
safety:
  zero_outside_writes: true
  allow_local_execution: none
`;
}

describe("KG-informed campaign wave preflight", () => {
  it("enforces <=1000-task windowed pilot bounds and synthesizes defect_class + target_dossier briefings", () => {
    const repo = makeFixtureRepo();
    const oversized = runKgWavePreflight(repo, makeManifest(2500, true), "campaigns/pilot-wave/campaign.yaml");
    expect(oversized.ok).toBe(false);
    expect(oversized.pilotCompliant).toBe(false);
    expect(oversized.pilotViolations.some((v) => v.includes("pilot.seed-cap"))).toBe(true);
    expect(oversized.pilotViolations.some((v) => v.includes("pilot.bypass-active-window"))).toBe(true);

    const validQuestions: SeedQuestionInput[] = [
      {
        slice: "batch-verifier",
        title: "Does batch signature verification enforce canonical sighash byte bounds across all inputs?",
        question: "In src/batch.rs lines 20-75, does verify_batch validate every input's sighash flag byte against the allowed set before aggregating transcript hashes, or can a non-canonical flag bypass per-input checks?",
        why: "A divergent sighash check between single and batch verification would split batch and single-input acceptance.",
        targets: ["COD-pilot-verifier"],
        pins: [{ pin: "PIN-EXT-ext-pilot", path: "src/batch.rs", lines: "20-75", symbol: "verify_batch" }],
      },
    ];
    const clean = runKgWavePreflight(repo, makeManifest(1, false), "campaigns/pilot-wave/campaign.yaml", validQuestions);
    expect(clean.ok).toBe(true);
    expect(clean.knowledgeBrief.acceptedFindingsInStratum).toBe(1);
    expect(clean.knowledgeBrief.topDefectClasses[0]?.defect_class).toBe("sighash-flag-canonicality");
    const codDossier = clean.knowledgeBrief.targetDossiers.find((d) => d.target === "COD-pilot-verifier");
    expect(codDossier).toBeDefined();
    expect(codDossier?.acceptedFindings).toBe(1);
    expect(codDossier?.reusableClaims).toBe(1);
    expect(codDossier?.unprobedPinPaths).toContain("PIN-EXT-ext-pilot:src/batch.rs");
    expect(clean.questionAudit?.passed).toBe(1);
  });

  it("catches paraphrased structural code-locus duplicates and leaked project IDs", () => {
    const repo = makeFixtureRepo();
    const candidates: SeedQuestionInput[] = [
      {
        slice: "dup-locus",
        title: "Witness sighash byte validation during single-signature check",
        question: "When verify_sig processes a witness with an unrecognised sighash byte in src/verifier.rs, does it reject the signature?",
        why: "Malformed sighash acceptance breaks consensus conformance.",
        targets: ["COD-pilot-verifier"],
        pins: [{ pin: "PIN-EXT-ext-pilot", path: "src/verifier.rs", lines: "122-148", symbol: "verify_sig" }],
      },
      {
        slice: "leaked-id",
        title: "Does FND-000101 also affect batch verification?",
        question: "Check whether batch verification repeats FND-000101.",
        why: "Consistency check.",
        targets: ["COD-pilot-verifier"],
        pins: [{ pin: "PIN-EXT-ext-pilot", path: "src/batch.rs", lines: "15-50" }],
      },
    ];
    const report = runKgWavePreflight(repo, makeManifest(2, false), "campaigns/pilot-wave/campaign.yaml", candidates);
    expect(report.ok).toBe(false);
    expect(report.questionAudit?.rejected).toBe(2);
    expect(report.questionAudit?.structuralDuplicates).toBe(1);
    expect(report.questionAudit?.items[0]?.strongestMatch?.id).toBe("FND-000101");
    expect(report.questionAudit?.items[1]?.errors.some((e) => e.includes("project record IDs"))).toBe(true);
  });
});
