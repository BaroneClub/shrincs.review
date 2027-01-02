// What a question page shows as its answer, and how an anonymous question reads, from the repo and snapshot joins in
// data.ts. The anonymous question is the JSON rust-api sends (question_projection in rust-api/src/questions.rs).
import { mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { afterAll, beforeAll, describe, expect, it, vi } from "vitest";
import { emptySnapshot, envelope, type GraveyardFrontMatter, type SnapshotAuditEntry, type SnapshotLease, type SnapshotPerson, type SnapshotQuestion } from "@shrincs/checker";
import { bundle, common, emptyRepo, findingData, rec } from "../../checker/test/fixtures.ts";
import { snapshotProblems } from "../../scripts/ops/site-snapshot-source.ts";
import { writePreloadedRepo } from "../src/lib/preload.ts";
import { trimSnapshotForSite } from "../src/lib/snapshot-trim.ts";

const NOW = "2026-12-21T14:00:00Z";

function question(n: number, extra: Partial<SnapshotQuestion> = {}): SnapshotQuestion {
  const id = `ASK-00000${n}`;
  const asker = extra.asker === undefined ? 7 : extra.asker;
  return {
    id, label: "Question", asker, asker_login: "asker-seven", at: `2026-12-0${n}T00:00:00Z`, targets: [], task: `TASK-00000${n}`, task_state: "done",
    state: "closed", priority: 5, title: envelope(`Title ${n}`, id, asker), question: envelope(`Question ${n}`, id, asker), why: null, ...extra,
  };
}

const grv = (id: string, extra: Partial<GraveyardFrontMatter>) =>
  rec(`graveyard/${id}.md`, {
    ...common(id, "graveyard", { kind: "null-result", subject: "SPC-shrincs", reason_code: "other", what_was_tried: "x", where_it_broke: "y", links: [] }), ...extra,
  } as unknown as GraveyardFrontMatter);

const snapshot = {
  ...emptySnapshot(NOW),
  questions: [
    question(1),
    question(2),
    question(3, { asker: null, asker_login: "Anonymous contributor", anonymous: true }),
    question(4, { task: null, task_state: null, state: "open" }),
    question(5),
    question(6),
    question(7),
  ],
  people: [{ id: 7, login: "asker-seven", tier: "T1", tier_inputs: {}, badge: false, maintainer: false, probation: false }] as SnapshotPerson[],
  leases: [{ id: "LSE-000006", task: "TASK-000006", slot: 1, holder: 7, holder_login: "asker-seven", kind: "lead-research", issued_at: NOW, state: "fulfilled" }] as unknown as SnapshotLease[],
};

const repo = emptyRepo({
  findings: [
    bundle(findingData("FND-000002", { task: "TASK-000001", links: [] })),
    bundle(findingData("FND-000001", { task: "TASK-000001", links: [] })),
    bundle(findingData("FND-000009", { task: "TASK-000099", links: [] })),
  ],
  graveyard: [
    grv("GRV-000003", { task: "TASK-000001", kind: "abandoned-approach", reason_code: "time-exhausted" }),
    grv("GRV-000002", { task: "TASK-000001", promoted_to_finding: "FND-000009" }),
    // Opens with question 2's ID but was written under another task: that task's answer, not this one's.
    grv("GRV-000005", { summary: "Answer to ASK-000002: no.", task: "TASK-000003", kind: "failed-refutation", reason_code: "claim-survived" }),
    grv("GRV-000006", { task: "TASK-000077" }),
    // Records from before the `task` field: the lease or the start of the summary tells the question.
    grv("GRV-000010", { lease: "LSE-000099", summary: "Answer to TASK-000002 (ASK-000002): Yes, both edits pass." }),
    grv("GRV-000011", { summary: "Answer to ASK-000002. Yes: already filed." }),
    grv("GRV-000012", { summary: "Null result for ASK-000002: no such check." }),
    grv("GRV-000013", { summary: "ASK-000002. The two agree." }),
    grv("GRV-000014", { lease: "LSE-000006", summary: "The digits come from the first 16 bytes." }),
    // These only mention a question: related records, not its answer.
    grv("GRV-000015", { summary: "The packet held neither the text of ASK-000007 nor the pinned file." }),
    grv("GRV-000016", { summary: "Answer to ASK-000099, see also ASK-000007." }),
  ],
});

let data: typeof import("../src/lib/data.ts");
let dir: string;
beforeAll(async () => {
  dir = mkdtempSync(join(tmpdir(), "question-answers-"));
  writeFileSync(join(dir, "snapshot.json"), JSON.stringify(trimSnapshotForSite(snapshot)));
  writePreloadedRepo(join(dir, "repo.json"), repo);
  vi.stubEnv("API_SNAPSHOT", join(dir, "snapshot.json"));
  vi.stubEnv("SHRINCS_PRELOADED_REPO_JSON", join(dir, "repo.json"));
  data = await import("../src/lib/data.ts");
});
afterAll(() => {
  vi.unstubAllEnvs();
  rmSync(dir, { recursive: true, force: true });
});

describe("the answer to a question", () => {
  it("reads every graveyard record's task once, however many pages ask", () => {
    let reads = 0;
    for (const g of data.repo.graveyard) {
      const task = g.data.task;
      Object.defineProperty(g.data, "task", { get: () => (reads++, task), enumerable: true, configurable: true });
    }
    for (let i = 0; i < 50; i++) for (const x of data.askedQuestions) data.answersOfQuestion(x.q.task);
    expect(reads).toBe(repo.graveyard.length);
  });

  it("lists the findings with their state, then the graveyard records with their kind and reason", () => {
    expect(data.answersOfQuestion("TASK-000001")).toEqual([
      { type: "finding", id: "FND-000001", state: "in-review" },
      { type: "finding", id: "FND-000002", state: "in-review" },
      // A null result a later finding replaced says so, and names the finding.
      { type: "graveyard", id: "GRV-000002", kind: "null-result", reason: "other", status: "deprecated", rechecks: [{ id: "FND-000009", state: "in-review" }] },
      { type: "graveyard", id: "GRV-000003", kind: "abandoned-approach", reason: "time-exhausted", status: null, rechecks: [] },
    ]);
  });

  it("links a record with no task through its lease, or through the question its summary opens with", () => {
    expect(data.answersOfQuestion("TASK-000002").map((a) => a.id)).toEqual(["GRV-000010", "GRV-000011", "GRV-000012", "GRV-000013"]);
    expect(data.answersOfQuestion("TASK-000006").map((a) => a.id)).toEqual(["GRV-000014"]);
  });

  it("keeps a record under the task it names, and does not take a mention for an answer", () => {
    expect(data.answersOfQuestion("TASK-000003").map((a) => a.id)).toEqual(["GRV-000005"]);
    expect(data.answersOfQuestion("TASK-000007")).toEqual([]);
    expect(data.mentionsOfAsk("ASK-000007").graveyard).toEqual(["GRV-000015", "GRV-000016"]);
  });

  it("is empty for a question with no task, no record, or a task that is not a question's", () => {
    for (const task of [null, "TASK-000005", "TASK-000077"]) expect(data.answersOfQuestion(task)).toEqual([]);
  });
});

describe("an anonymous question", () => {
  const audit: SnapshotAuditEntry = {
    seq: 1, at: NOW, actor: "anonymous", op: "question.ask", object: "ASK-000003", prior_state: null, new_state: "general", reason: null, hash: "0".repeat(64),
  } as unknown as SnapshotAuditEntry;

  it("does not get the snapshot refused", () => {
    expect(snapshotProblems({ ...snapshot, audit: [audit] }, { contentHasTasks: false }, Date.parse(NOW))).toEqual([]);
  });

  it("has no account: no profile, no invented name, and nobody else's list of questions", () => {
    const x = data.askedById.get("ASK-000003")!;
    expect(x.asker).toBeNull();
    expect(x.title).toBe("Title 3");
    expect(data.askerName(x.asker)).toBe("Anonymous contributor");
    expect(data.allPeopleIds().every((id) => Number.isInteger(id) && id > 0)).toBe(true);
    expect([...data.askedByAsker.keys()]).toEqual([7]);
    expect(data.askerName(7)).toBe("asker-seven");
  });

  it("is logged by an actor with no profile link", () => {
    expect(data.actorText("anonymous")).toEqual({ text: "Anonymous contributor", id: null });
    expect(data.actorText("u7")).toEqual({ text: "asker-seven", id: 7 });
    expect(data.actorText("system:rebuild")).toEqual({ text: "system:rebuild", id: null });
  });
});
