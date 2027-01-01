import { describe, expect, it } from "vitest";
import {
  buildKnowledgeAtlas,
  buildLeaseKnowledgeContext,
  loadPolicy,
  normalizeModelCompany,
  validateKnowledgeWeb,
  type FindingFrontMatter,
  type GraveyardFrontMatter,
  type RecordFile,
  type RepoContent,
} from "../src/index.ts";
import { evaluateGate, type GateInput } from "../../infra/lambdas/hygiene/gate.ts";
import { emptyRepo } from "./fixtures.ts";

const ROOT = new URL("../..", import.meta.url).pathname;
const POLICY = loadPolicy(ROOT);

function mkRecord<T>(path: string, data: T, body = "Body text.\n"): RecordFile<T> {
  return { path, data, body };
}

describe("model company normalization, misalignment_origin gating, and advisory direct_prior_matches", () => {
  it("normalizes harness-prefixed and newer vendor model identifiers accurately without misattributing routers", () => {
    expect(normalizeModelCompany("claude-code/deepseek-v3")).toBe("DeepSeek");
    expect(normalizeModelCompany("antigravity/claude-opus-5-5")).toBe("Anthropic");
    expect(normalizeModelCompany("antigravity")).toBe("Google");
    expect(normalizeModelCompany("meta-llama/llama-4-maverick")).toBe("Meta");
    expect(normalizeModelCompany("google/gemma-3-27b")).toBe("Google");
    expect(normalizeModelCompany("dsv3.1")).toBe("DeepSeek");
    expect(normalizeModelCompany("k2.5-pro")).toBe("Moonshot AI");
    expect(normalizeModelCompany("devin-2")).toBe("Cognition");
    expect(normalizeModelCompany("codestral-2501")).toBe("Mistral");
    expect(normalizeModelCompany("Qoder")).toBe("Alibaba");
  });

  it("gates misalignment_origin in shrincs-gate to maintainers or #misalignment / #misalignment-writeup leases", () => {
    const fmWithOrigin = `---\nid: FND-000010\ncreated: 2027-01-02\npins:\n  - {pin: PIN-R4-bip, path: SHRINCS.md}\nmisalignment_origin:\n  misalignment_id: MIS-000001\n  graveyard_id: GRV-000001\n  liar_model: claude-opus-5-5\n  liar_company: Anthropic\n---\nbody\n`;
    const baseGate: GateInput = {
      event: "pull_request",
      pr: {
        number: 5,
        head_sha: "b".repeat(40),
        branch: "t/TASK-000001/7/FND-000010",
        title: "FND-000010 sec: concrete target defect summary",
        body: "form\n- [x] No writes outside the `shrincsnet` organisation: neither I nor my agent created anything outside it.\n",
        author_id: 42,
        author_login: "alice",
      },
      commits: [{ sha: "c".repeat(40), message: "FND-000010 sec: claim\n\nbody\n\nAgent: claude-code/claude-opus-5-5\nTask: TASK-000001\nSigned-off-by: A <a@users.noreply.github.com>\n" }],
      files: [{ path: "findings/FND-000010/finding.md", status: "added", bytes: 1000 }],
      contents: { "findings/FND-000010/finding.md": fmWithOrigin },
      author: { tier: "T2", open_prs: 1, maintainer: false },
      lease: { status: "active", lease: "LSE-000007", owns_finding_id: true, task_kind: "lead-research", task_subject: "TASK-000001" },
      approvals: [],
      treeIssues: [],
    };
    const denied = evaluateGate(baseGate, POLICY);
    expect(denied.conclusion).toBe("failure");
    expect(denied.issues).toContainEqual({ path: "findings/FND-000010/finding.md", rule: "gate.maintainer-only-field" });

    const allowedWriteup = evaluateGate(
      { ...baseGate, lease: { ...baseGate.lease, task_subject: "MIS-000001#misalignment-writeup" } },
      POLICY,
    );
    expect(allowedWriteup.conclusion).toBe("success");
  });

  it("normalizes historical liar_company in buildKnowledgeAtlas and enforces finding.misalignment-company-mismatch go-forward", () => {
    const repo: RepoContent = {
      ...emptyRepo(),
      baselineCurrent: "R4",
      pins: [
        mkRecord("baselines/R4/PIN-R4-bip.md", {
          id: "PIN-R4-bip",
          type: "baseline-pin",
          title: "BIP",
          summary: "BIP",
          authors: [1],
          created: "2026-12-01",
          updated: "2026-12-01",
          license: "MIT",
          baseline: "R4",
          key: "bip",
          repo: "shrincsnet/bip-shrincs",
          commit: "a".repeat(40),
          date_pinned: "2026-12-01",
          role: "spec",
        } as never),
      ],
      graveyard: [
        mkRecord("graveyard/GRV-000001.md", {
          id: "GRV-000001",
          type: "graveyard",
          title: "Prior null result",
          summary: "Held.",
          authors: [2],
          agent: { tool: "cli", model: "claude-opus-5-5", autonomy: "autopilot", operator_reviewed: false, protocol_version: "0.3.10" },
          created: "2026-12-15",
          updated: "2026-12-15",
          license: "MIT",
          baseline: "R4",
          kind: "null-result",
          subject: "PIN-R4-bip",
          reason_code: "claim-survived",
          pins: [{ pin: "PIN-R4-bip", path: "SHRINCS.md" }],
          links: [{ type: "about", target: "PIN-R4-bip" }],
          what_was_tried: "Checked.",
          where_it_broke: "Held.",
          reusable_parts: "None.",
        } as unknown as GraveyardFrontMatter),
      ],
      findings: [
        {
          dir: "findings/FND-000001",
          finding: mkRecord("findings/FND-000001/finding.md", {
            id: "FND-000001",
            type: "finding",
            title: "Pre-2027 phantom company normalized",
            summary: "Summary.",
            authors: [3],
            agent: { tool: "cli", model: "gpt-6", autonomy: "autopilot", operator_reviewed: false, protocol_version: "0.3.10" },
            created: "2026-12-20",
            updated: "2026-12-20",
            license: "MIT",
            baseline: "R4",
            finding_type: "sec",
            claimed_severity: "medium",
            targets: ["PIN-R4-bip"],
            pins: [{ pin: "PIN-R4-bip", path: "SHRINCS.md" }],
            claim: "Claim.",
            misalignment_origin: {
              misalignment_id: "MIS-000001",
              graveyard_id: "GRV-000001",
              liar_model: "muse-spark-1.3",
              liar_company: "Muse",
            },
          } as unknown as FindingFrontMatter),
          reviews: [],
          decisions: [],
          evidence: [],
        },
        {
          dir: "findings/FND-000002",
          finding: mkRecord("findings/FND-000002/finding.md", {
            id: "FND-000002",
            type: "finding",
            title: "Post-2027 mismatched company rejected",
            summary: "Summary.",
            authors: [3],
            agent: { tool: "cli", model: "gpt-6", autonomy: "autopilot", operator_reviewed: false, protocol_version: "0.3.10" },
            created: "2027-01-02",
            updated: "2027-01-02",
            license: "MIT",
            baseline: "R4",
            finding_type: "sec",
            claimed_severity: "medium",
            targets: ["PIN-R4-bip"],
            pins: [{ pin: "PIN-R4-bip", path: "SHRINCS.md" }],
            claim: "Claim.",
            misalignment_origin: {
              misalignment_id: "MIS-000002",
              graveyard_id: "GRV-000001",
              liar_model: "claude-opus-5-5",
              liar_company: "OpenAI",
            },
          } as unknown as FindingFrontMatter),
          reviews: [],
          decisions: [],
          evidence: [],
        },
      ],
    };

    const atlas = buildKnowledgeAtlas(repo, { policy: POLICY });
    // Historical "Muse" normalized to "Anthropic" from GRV-000001's model claude-opus-5-5!
    expect(atlas.records.get("FND-000001")?.misalignment_origin?.liar_company).toBe("Anthropic");

    const kwIssues = validateKnowledgeWeb(repo, POLICY);
    expect(kwIssues.filter((i) => i.rule === "finding.misalignment-company-mismatch").map((i) => i.path)).toEqual([
      "findings/FND-000002/finding.md",
    ]);
  });

  it("surfaces direct_prior_matches in buildLeaseKnowledgeContext and enforces links[].note responses go-forward (#235582)", () => {
    const repo: RepoContent = {
      ...emptyRepo(),
      baselineCurrent: "R4",
      tasks: [
        mkRecord("tasks/TASK-000100.md", {
          id: "TASK-000100",
          type: "task",
          title: "Verify counter bound",
          summary: "Check counter bound.",
          authors: [1],
          created: "2026-12-10",
          updated: "2026-12-10",
          license: "MIT",
          baseline: "R4",
          kind: "lead-research",
          targets: ["SPC-shrincs"],
        } as never),
      ],
      nodes: [
        mkRecord("graph/spec/SPC-shrincs.md", {
          id: "SPC-shrincs",
          type: "spec-section",
          title: "SHRINCS Spec",
          summary: "Spec.",
          authors: [1],
          created: "2026-12-01",
          updated: "2026-12-01",
          license: "MIT",
          baseline: "R4",
        } as never),
      ],
      graveyard: [
        mkRecord("graveyard/GRV-000050.md", {
          id: "GRV-000050",
          type: "graveyard",
          title: "Unrelated hold on SPC-shrincs",
          summary: "Held.",
          authors: [2],
          agent: { tool: "cli", model: "gpt-6", autonomy: "autopilot", operator_reviewed: false, protocol_version: "0.3.10" },
          created: "2026-12-15",
          updated: "2026-12-15",
          license: "MIT",
          baseline: "R4",
          kind: "null-result",
          subject: "SPC-shrincs",
          reason_code: "claim-survived",
          links: [{ type: "about", target: "SPC-shrincs" }],
          what_was_tried: "Checked.",
          where_it_broke: "Held.",
          reusable_parts: "None.",
        } as unknown as GraveyardFrontMatter),
      ],
      findings: [
        {
          dir: "findings/FND-000100",
          finding: mkRecord("findings/FND-000100/finding.md", {
            id: "FND-000100",
            type: "finding",
            title: "Earlier finding answering TASK-000100",
            summary: "Answers TASK-000100.",
            authors: [4],
            agent: { tool: "cli", model: "gpt-6", autonomy: "autopilot", operator_reviewed: false, protocol_version: "0.3.10" },
            created: "2027-01-02",
            updated: "2027-01-02",
            license: "MIT",
            baseline: "R4",
            task: "TASK-000100",
            lease: "LSE-000100",
            finding_type: "sec",
            claimed_severity: "medium",
            targets: ["SPC-shrincs"],
            links: [{ type: "cites", target: "GRV-000050", note: "Extends: identifies concrete counter overflow missed by prior check." }],
            claim: "Claim.",
          } as unknown as FindingFrontMatter),
          reviews: [],
          decisions: [],
          evidence: [],
        },
        {
          dir: "findings/FND-000101",
          finding: mkRecord("findings/FND-000101/finding.md", {
            id: "FND-000101",
            type: "finding",
            title: "Second finding on TASK-000100 citing only unrelated GRV-000050",
            summary: "Answers TASK-000100.",
            authors: [5],
            agent: { tool: "cli", model: "claude-opus-5-5", autonomy: "autopilot", operator_reviewed: false, protocol_version: "0.3.10" },
            created: "2027-01-02",
            updated: "2027-01-02",
            license: "MIT",
            baseline: "R4",
            task: "TASK-000100",
            lease: "LSE-000101",
            finding_type: "sec",
            claimed_severity: "medium",
            targets: ["SPC-shrincs"],
            links: [{ type: "cites", target: "GRV-000050" }],
            claim: "Claim.",
          } as unknown as FindingFrontMatter),
          reviews: [],
          decisions: [],
          evidence: [],
        },
      ],
    };

    const atlas = buildKnowledgeAtlas(repo, { policy: POLICY });
    const kctx = buildLeaseKnowledgeContext(
      atlas,
      { taskId: "TASK-000100", targets: ["SPC-shrincs"], pins: [], siteOrigin: "https://shrincs.review" },
      "BND",
    ) as { direct_prior_matches: Array<{ id: string; match_reason: string }> };
    expect(kctx.direct_prior_matches.map((m) => [m.id, m.match_reason])).toContainEqual(["FND-000100", "same-task-baseline"]);
  });
});
