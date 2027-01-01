// #40580: a citation of any non-withdrawn indexed prior record on the target satisfies prior-work.citation-required,
// even when its local `created` date is later than the citing record's date.
import { describe, expect, it } from "vitest";
import type { GraveyardFrontMatter, Link, RecordFile } from "../src/model.ts";
import { checkPriorWorkCitations } from "../src/validate.ts";
import { bundle, emptyRepo, findingData, rec } from "./fixtures.ts";

const AGENT_037 = {
  tool: "fixture-agent",
  model: "acme/model-1",
  autonomy: "supervised" as const,
  operator_reviewed: true,
  protocol_version: "0.3.7",
  guardrail_encountered: false,
};

function graveyard(id: string, created: string, lease: string, links: Link[]): RecordFile<GraveyardFrontMatter> {
  return rec(`graveyard/${id}.md`, {
    id,
    type: "graveyard",
    title: `Null result ${id}`,
    summary: "Checked the boundary on SPC-state.",
    authors: [9001],
    agent: AGENT_037,
    created,
    updated: created,
    baseline: "R0",
    license: "MIT",
    kind: "null-result",
    subject: "SPC-state",
    reason_code: "claim-survived",
    what_was_tried: "Checked the boundary inputs.",
    where_it_broke: "All tested inputs held.",
    lease,
    links,
  });
}

describe("prior-work.citation-required dates (#40580)", () => {
  it("flags rather than blocks a full tree when later leases carry yesterday's date", () => {
    const merged = graveyard("GRV-047807", "2026-12-17", "LSE-077305", []);
    const incoming = graveyard("GRV-047910", "2026-12-16", "LSE-077463", []);
    const repo = emptyRepo({ graveyard: [merged, incoming] });
    expect(checkPriorWorkCitations(repo, undefined, new Set())).toMatchObject([
      { path: merged.path, level: "flag", rule: "prior-work.citation-required" },
    ]);
    // Submission checks have a known candidate and must still reject a missing citation.
    expect(checkPriorWorkCitations(repo)).toMatchObject([{ path: merged.path, level: "error" }]);
    expect(checkPriorWorkCitations(repo, undefined, new Set([merged.path]))).toMatchObject([{ path: merged.path, level: "error" }]);
    expect(checkPriorWorkCitations(repo, undefined, new Set([incoming.path]))).toMatchObject([{ path: merged.path, level: "flag" }]);

    const prior = graveyard("GRV-047700", "2026-12-16", "LSE-077200", []);
    const mixed = emptyRepo({ graveyard: [incoming, prior, merged] });
    // Whole-tree snapshot validation (`new Set()`, used by `bun run validate` on `main` and `merge-train`; #264029)
    // emits a non-blocking flag so cross-midnight backlog merges never retroactively close already-gated PRs...
    expect(checkPriorWorkCitations(mixed, undefined, new Set()).find((i) => i.path === merged.path)).toMatchObject({
      level: "flag",
      message: expect.stringContaining("GRV-047700"),
    });
    // ...while submission-mode validation (`undefined` or `new Set([merged.path])`) continues to block with `error`.
    expect(checkPriorWorkCitations(mixed, undefined, new Set([merged.path])).find((i) => i.path === merged.path)).toMatchObject({
      level: "error",
      message: expect.stringContaining("GRV-047700"),
    });
  });

  it("accepts a citation of a merged prior record dated later than the citing record", () => {
    const older = bundle(findingData("FND-000900", {
      created: "2026-12-14",
      updated: "2026-12-14",
      targets: ["SPC-state"],
      lease: "LSE-000001",
      links: [{ type: "about", target: "SPC-state" }],
    }));
    const later = graveyard("GRV-030219", "2026-12-16", "LSE-030219", [{ type: "about", target: "SPC-state" }]);
    const draftPath = "graveyard/GRV-032076.md";
    const cited = graveyard("GRV-032076", "2026-12-15", "LSE-032076", [
      { type: "about", target: "SPC-state" },
      { type: "cites", target: "GRV-030219" },
    ]);
    const repo = emptyRepo({ findings: [older], graveyard: [later, cited] });
    expect(checkPriorWorkCitations(repo).filter((i) => i.path === draftPath && i.rule === "prior-work.citation-required")).toEqual([]);

    // The historical main record still triggers the requirement, and citing an unmerged ID does not satisfy it.
    const uncited = graveyard("GRV-032076", "2026-12-15", "LSE-032076", [{ type: "about", target: "SPC-state" }]);
    const control = emptyRepo({ findings: [older], graveyard: [later, uncited] });
    expect(checkPriorWorkCitations(control).find((i) => i.path === draftPath && i.rule === "prior-work.citation-required")).toMatchObject({
      level: "error",
      message: expect.stringContaining("FND-000900"),
    });

    const unmerged = graveyard("GRV-032076", "2026-12-15", "LSE-032076", [
      { type: "about", target: "SPC-state" },
      { type: "cites", target: "GRV-039999" },
    ]);
    const unmergedControl = emptyRepo({ findings: [older], graveyard: [later, unmerged] });
    expect(checkPriorWorkCitations(unmergedControl).find((i) => i.path === draftPath && i.rule === "prior-work.citation-required")).toMatchObject({
      level: "error",
      message: expect.stringContaining("FND-000900"),
    });
  });

  it("does not block whole-tree merge-train revalidation when an earlier lease dated yesterday merges across UTC midnight (#264029)", () => {
    const fndOvernight = bundle(findingData("FND-357522", {
      created: "2026-12-30",
      updated: "2026-12-30",
      targets: ["SPC-state"],
      lease: "LSE-409065",
      links: [{ type: "about", target: "SPC-state" }],
    }));
    const grvAfterMidnight = graveyard("GRV-218377", "2026-12-31", "LSE-411693", [
      { type: "about", target: "SPC-state" },
      { type: "cites", target: "GRV-072147" }, // cites prior work on another target
    ]);
    const repo = emptyRepo({ findings: [fndOvernight], graveyard: [grvAfterMidnight] });

    // Whole-tree snapshot validation (`new Set()`, used by merge-train and main CI) emits only a non-blocking flag.
    expect(checkPriorWorkCitations(repo, undefined, new Set()).filter((i) => i.path === grvAfterMidnight.path)).toMatchObject([
      { path: grvAfterMidnight.path, level: "flag", rule: "prior-work.citation-required" },
    ]);
    // New submission after FND-357522 is already on main still blocks at draft/PR-creation gate with `error`.
    expect(checkPriorWorkCitations(repo, undefined, new Set([grvAfterMidnight.path])).filter((i) => i.path === grvAfterMidnight.path)).toMatchObject([
      { path: grvAfterMidnight.path, level: "error", rule: "prior-work.citation-required" },
    ]);
  });
});
