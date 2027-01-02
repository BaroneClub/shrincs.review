import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { deriveAll, deriveFinding } from "../src/derive.ts";
import {
  buildFindingWeb,
  buildKnowledgeAtlas,
  buildLeaseKnowledgeContext,
  buildTargetDossier,
} from "../src/knowledge-web.ts";
import { lintContent } from "../src/lint-content.ts";
import type {
  AgentDeclaration,
  FindingBundle,
  FindingFrontMatter,
  GraveyardFrontMatter,
  PointsPolicy,
  RepoContent,
} from "../src/model.ts";
import { findingPoints } from "../src/points.ts";
import { loadPolicy } from "../src/policy.ts";
import { validateRecord } from "../src/schema.ts";
import { extractMentionedPriorIds } from "../src/validate.ts";

const ROOT = resolve(import.meta.dirname, "../..");
const POLICY = loadPolicy(ROOT);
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

function makeFindingData(overrides: Partial<FindingFrontMatter> = {}): FindingFrontMatter {
  return {
    id: "FND-000501",
    type: "finding",
    title: "WOTS+C counter check skipped on partial witness",
    summary: "Counter check skipped.",
    authors: [10],
    agent: AGENT,
    created: "2027-01-01",
    updated: "2027-01-01",
    license: "MIT",
    finding_type: "impl-bug",
    claim: "Under partial witness, verify skips counter sum check.",
    targets: ["COD-net-node-p2mr"],
    baseline: "R4",
    claimed_severity: "high",
    severity_argument: "High per consensus-split row.",
    assumptions: ["none"],
    evidence: "source inspection",
    finder_confidence: 0.9,
    prior_art: "None.",
    task: "TASK-000100",
    lease: "LSE-000100",
    pins: [{ pin: "PIN-R4-net-node", path: "src/script/p2mr.cpp", blob: BLOB, lines: "120-160", symbol: "VerifyP2MR", permalink: `https://github.com/shrincsnet/bitcoin-dev/blob/${COMMIT}/src/script/p2mr.cpp#L120-L160` }],
    links: [{ type: "evidence", target: "COD-net-node-p2mr" }],
    ...overrides,
  };
}

function makeGraveyardData(overrides: Partial<GraveyardFrontMatter> = {}): GraveyardFrontMatter {
  return {
    id: "GRV-000601",
    type: "graveyard",
    title: "Control block parity bit check holds",
    summary: "Control byte parity bit check enforced.",
    authors: [11],
    agent: AGENT,
    created: "2027-01-01",
    updated: "2027-01-01",
    license: "MIT",
    kind: "null-result",
    reason_code: "claim-survived",
    subject: "COD-net-node-p2mr",
    baseline: "R4",
    task: "TASK-000100",
    lease: "LSE-000101",
    what_was_tried: "Checked control block first byte.",
    where_it_broke: "Low bit check enforced at line 88.",
    reusable_parts: "Control byte bitmask check.",
    pins: [{ pin: "PIN-R4-net-node", path: "src/script/p2mr.cpp", blob: BLOB, lines: "80-105", symbol: "CheckControlBlock", permalink: `https://github.com/shrincsnet/bitcoin-dev/blob/${COMMIT}/src/script/p2mr.cpp#L80-L105` }],
    links: [{ type: "about", target: "COD-net-node-p2mr" }],
    ...overrides,
  };
}

describe("Knowledge-Graph compounding schema, points, finding_web, and target_dossier", () => {
  it("validates defect_class and variant_of on findings, blocks self-variant, and scales variant points by 0.25x", () => {
    const valid = makeFindingData({
      id: "FND-000502",
      defect_class: "wots-counter-sum-bypass",
      variant_of: "FND-000501",
    });
    expect(validateRecord("finding", { path: "findings/FND-000502/finding.md", data: valid, body: "" })).toEqual([]);
    expect(extractMentionedPriorIds(valid as unknown as Record<string, unknown>, "")).toContain("FND-000501");

    const selfVar = makeFindingData({ id: "FND-000501", variant_of: "FND-000501" });
    const selfIssues = validateRecord("finding", { path: "findings/FND-000501/finding.md", data: selfVar, body: "" });
    expect(selfIssues.some((i) => i.rule === "finding.self-variant")).toBe(true);

    const badSlug = makeFindingData({ defect_class: "UPPER_CASE_BAD" });
    expect(validateRecord("finding", { path: "findings/FND-000501/finding.md", data: badSlug, body: "" }).length).toBeGreaterThan(0);

    const dctx = { policy: POLICY, people: () => ({ tier: "T2" as const, badge: false }), now: new Date("2027-01-02T00:00:00.000Z") };
    const acceptDec = (id: string, subject: string) => ({
      path: `findings/${subject}/decisions/${id}.md`,
      body: "Accepted.",
      data: {
        id,
        type: "decision" as const,
        title: "Accept",
        summary: "Accepted.",
        authors: [1],
        agent: AGENT,
        created: "2027-01-01",
        updated: "2027-01-01",
        license: "MIT" as const,
        subject,
        kind: "contested-adjudication" as const,
        outcome: "accepted" as const,
        verified_severity: "high" as const,
        reason: "Confirmed.",
      },
    });
    const canonicalBundle: FindingBundle = {
      dir: "findings/FND-000501",
      finding: { path: "findings/FND-000501/finding.md", data: makeFindingData(), body: "Body." },
      reviews: [],
      decisions: [acceptDec("DEC-000501", "FND-000501")],
      evidence: [],
    };
    const variantBundle: FindingBundle = {
      dir: "findings/FND-000502",
      finding: { path: "findings/FND-000502/finding.md", data: valid, body: "Body." },
      reviews: [],
      decisions: [acceptDec("DEC-000502", "FND-000502")],
      evidence: [],
    };
    const pointsPolicy = POLICY.points as PointsPolicy;
    const baseDrafts = findingPoints(
      canonicalBundle,
      deriveFinding(canonicalBundle, dctx),
      pointsPolicy,
      { ctx: dctx },
    );
    const varDrafts = findingPoints(
      variantBundle,
      deriveFinding(variantBundle, dctx),
      pointsPolicy,
      { ctx: dctx },
    );
    const baseFinder = baseDrafts.find((d) => d.event === "finding-accepted")!.centipoints;
    const varFinder = varDrafts.find((d) => d.event === "finding-accepted")!.centipoints;
    expect(POLICY.points.variant_finding_multiplier).toBe(0.25);
    expect(varFinder).toBe(Math.round(baseFinder * 0.25));
  });

  it("validates structured boundary_tested and reusable_claims on graveyard records and checks pin_index bounds", () => {
    const grv = makeGraveyardData({
      boundary_tested: {
        condition: "Control block parity and depth bounds",
        held_under: "Depths m in 1..128 on witness v2 P2MR",
        untested_beyond: "Empty m=0 anyone-can-spend tree in relay policy",
      },
      reusable_claims: [
        {
          pin_index: 0,
          lines: "84-96",
          symbol: "CheckControlBlock",
          kind: "invariant",
          fact: "CheckControlBlock rejects control blocks whose byte length is not 1 + 32*m for m <= 128.",
        },
      ],
    });
    expect(validateRecord("graveyard", { path: "graveyard/GRV-000601.md", data: grv, body: "" })).toEqual([]);
    expect(lintContent(grv.reusable_claims![0]!.fact, "graveyard/GRV-000601.md", POLICY.contentLint)).toEqual([]);

    const badPinIdx = makeGraveyardData({
      reusable_claims: [{ pin_index: 3, kind: "invariant", fact: "Out of bounds pin_index." }],
    });
    const issues = validateRecord("graveyard", { path: "graveyard/GRV-000601.md", data: badPinIdx, body: "" });
    expect(issues.some((i) => i.rule === "reusable_claim.pin-index")).toBe(true);
  });

  it("surfaces defect_class clusters, variant-of edges, reusable_code_facts, and target_dossier in Atlas & lease context", () => {
    const f1 = makeFindingData({ id: "FND-000501", defect_class: "wots-counter-sum-bypass" });
    const f2 = makeFindingData({
      id: "FND-000502",
      title: "WOTS+C counter check skipped on hybrid 0x03 witness",
      defect_class: "wots-counter-sum-bypass",
      variant_of: "FND-000501",
      pins: [{ pin: "PIN-R4-net-node", path: "src/script/p2mr.cpp", blob: BLOB, lines: "130-165", symbol: "VerifyP2MRHybrid", permalink: `https://github.com/shrincsnet/bitcoin-dev/blob/${COMMIT}/src/script/p2mr.cpp#L130-L165` }],
    });
    const grv = makeGraveyardData({
      boundary_tested: {
        condition: "Control block parity",
        held_under: "m in 1..128",
        untested_beyond: "m = 0 policy relay",
      },
      reusable_claims: [
        {
          pin_index: 0,
          lines: "84-96",
          symbol: "CheckControlBlock",
          kind: "invariant",
          fact: "Control block length is strictly 1 + 32*m bytes.",
        },
      ],
    });
    const repo: RepoContent = {
      root: "/tmp/kg-compounding",
      baselineCurrent: "R4",
      governance: { maintainers: [{ id: 1, login: "m", since: "2026-12-01", reason: "r", granted_by: "b" }], badges: [], exceptions: [], conflicts: [] },
      campaigns: [],
      people: [],
      reviews: [],
      decisions: [
        {
          path: "decisions/DEC-000601.md",
          body: "Verified hold.",
          data: {
            id: "DEC-000601",
            type: "decision",
            title: "Verify GRV-000601",
            summary: "Verified hold.",
            authors: [1],
            agent: AGENT,
            created: "2027-01-01",
            updated: "2027-01-01",
            license: "MIT",
            subject: "GRV-000601",
            kind: "contested-adjudication",
            outcome: "accepted",
            reason: "Independently verified.",
          },
        },
      ],
      coverage: [],
      tasks: [
        {
          path: "tasks/TASK-000100.md",
          body: "Check P2MR control block.",
          data: {
            id: "TASK-000100",
            type: "task",
            title: "Does P2MR interpreter enforce control block depth?",
            summary: "Check P2MR control block.",
            authors: [1],
            agent: AGENT,
            created: "2027-01-01",
            updated: "2027-01-01",
            license: "MIT",
            kind: "lead-research",
            scope: "Check control block.",
            targets: ["COD-net-node-p2mr"],
            baseline: "R4",
            skill_track: "engineering",
            min_tier: "T1",
            slots: 1,
            priority: 50,
            points_basis: "by-outcome",
            deliverable: "PR",
            source: "maintainer",
            created_by_pr: "#100",
          },
        },
      ],
      leads: [],
      pins: [
        {
          path: "baseline/R4/PIN-R4-net-node.md",
          body: "Node pin.",
          data: {
            id: "PIN-R4-net-node",
            type: "baseline-pin",
            title: "SHRINCSNET node",
            summary: "Node pin.",
            key: "net-node",
            baseline: "R4",
            role: "implementation",
            lane: "as-deployed",
            first_party: true,
            repo: "shrincsnet/bitcoin-dev",
            commit: COMMIT,
            object_format: "sha1",
            date_pinned: "2027-01-01",
            paths: { "src/script/p2mr.cpp": BLOB, "src/script/interpreter.cpp": BLOB },
            license: "MIT",
            family: "A",
            bip_window: "R4",
            constant_time_claim: false,
          },
        },
      ],
      nodes: [
        {
          path: "graph/code/COD-net-node-p2mr.md",
          body: "P2MR code.",
          data: {
            id: "COD-net-node-p2mr",
            type: "code-location",
            title: "P2MR script verification",
            summary: "P2MR code.",
            authors: [1],
            agent: AGENT,
            created: "2027-01-01",
            updated: "2027-01-01",
            license: "MIT",
            baseline: "R4",
            pins: [
              { pin: "PIN-R4-net-node", path: "src/script/p2mr.cpp", blob: BLOB, lines: "80-200", permalink: `https://github.com/shrincsnet/bitcoin-dev/blob/${COMMIT}/src/script/p2mr.cpp#L80-L200` },
              { pin: "PIN-R4-net-node", path: "src/script/interpreter.cpp", blob: BLOB, lines: "1400-1500", permalink: `https://github.com/shrincsnet/bitcoin-dev/blob/${COMMIT}/src/script/interpreter.cpp#L1400-L1500` },
            ],
          },
        },
      ],
      findings: [
        {
          dir: "findings/FND-000501",
          finding: { path: "findings/FND-000501/finding.md", data: f1, body: "B1" },
          reviews: [],
          decisions: [{ path: "findings/FND-000501/decisions/DEC-000501.md", body: "ok", data: { id: "DEC-000501", type: "decision", title: "Accept", summary: "ok", authors: [1], agent: AGENT, created: "2027-01-01", updated: "2027-01-01", license: "MIT", subject: "FND-000501", kind: "contested-adjudication", outcome: "accepted", verified_severity: "high", reason: "ok" } }],
          evidence: [],
        },
        {
          dir: "findings/FND-000502",
          finding: { path: "findings/FND-000502/finding.md", data: f2, body: "B2" },
          reviews: [],
          decisions: [{ path: "findings/FND-000502/decisions/DEC-000502.md", body: "ok", data: { id: "DEC-000502", type: "decision", title: "Accept", summary: "ok", authors: [1], agent: AGENT, created: "2027-01-01", updated: "2027-01-01", license: "MIT", subject: "FND-000502", kind: "contested-adjudication", outcome: "accepted", verified_severity: "medium", reason: "ok" } }],
          evidence: [],
        },
      ],
      graveyard: [{ path: "graveyard/GRV-000601.md", data: grv, body: "Hold body." }],
    };

    const derived = deriveAll(repo, { policy: POLICY, people: () => ({ tier: "T2", badge: false }), now: new Date("2027-01-02T00:00:00.000Z") });
    const atlas = buildKnowledgeAtlas(repo, { policy: POLICY, outcomes: derived.findings, nodeStatuses: derived.nodes });
    const web = buildFindingWeb(atlas, { target: "COD-net-node-p2mr" }, "bound123") as {
      edges: { from: string; to: string; relation: string }[];
      clusters: { by_defect_class: { defect_class: string; finding_count: number; finding_ids: string[] }[] };
    };
    expect(web.clusters.by_defect_class[0]).toMatchObject({
      defect_class: "wots-counter-sum-bypass",
      finding_count: 2,
      finding_ids: ["FND-000501", "FND-000502"],
    });
    expect(web.edges.some((e) => e.relation === "variant-of")).toBe(true);

    const dossier = buildTargetDossier(atlas, { target: "COD-net-node-p2mr" }, "bound123") as {
      counts: { accepted_findings: number; active_holds: number; verified_holds: number; reusable_claims: number };
      defect_classes: { defect_class: string; canonical_finding: string; variant_count: number }[];
      reusable_code_facts: { source_id: string; kind: string; path: string }[];
      unprobed_frontier: { unprobed_pin_paths: string[] };
    };
    expect(dossier.counts).toMatchObject({
      accepted_findings: 2,
      active_holds: 1,
      verified_holds: 1,
      reusable_claims: 1,
    });
    expect(dossier.defect_classes[0]).toMatchObject({
      defect_class: "wots-counter-sum-bypass",
      canonical_finding: "FND-000501",
      variant_count: 1,
    });
    expect(dossier.reusable_code_facts[0]).toMatchObject({
      source_id: "GRV-000601",
      kind: "invariant",
      path: "src/script/p2mr.cpp",
    });
    expect(dossier.unprobed_frontier.unprobed_pin_paths).toContain("net-node:src/script/interpreter.cpp");

    const leaseCtx = buildLeaseKnowledgeContext(
      atlas,
      {
        taskId: "TASK-000100",
        targets: ["COD-net-node-p2mr"],
        pins: ["PIN-R4-net-node"],
        siteOrigin: "https://shrincs.review",
        taskTitle: "Does P2MR interpreter enforce control block depth?",
      },
      "bound123",
    ) as {
      target_dossier: unknown;
      total_reusable_code_facts: number;
      direct_prior_matches: { id: string }[];
      recommended_mcp_calls: { tool: string; args: Record<string, unknown> }[];
    };
    expect(leaseCtx.target_dossier).not.toBeNull();
    expect(leaseCtx.total_reusable_code_facts).toBe(1);
    expect(leaseCtx.direct_prior_matches.some((m) => m.id === "GRV-000601")).toBe(true);
    expect(leaseCtx.recommended_mcp_calls.some((c) => c.tool === "target_dossier")).toBe(true);
    expect(leaseCtx.recommended_mcp_calls.some((c) => c.tool === "finding_web")).toBe(true);
    expect(
      leaseCtx.recommended_mcp_calls.some(
        (c) => c.tool === "context_pack" && c.args.compact === true && typeof c.args.question === "string",
      ),
    ).toBe(true);
  });
});
