// The text rules of /ask/ (public/js/ask-text.js): what counts as a list, the title a question gets, what the page
// refuses by itself, and the plain sentence for each refusal of the Task API.
import { readFileSync } from "node:fs";
import { join } from "node:path";
import vm from "node:vm";
import { describe, expect, it } from "vitest";

interface Problem { text: string; about?: string; id?: string | null }
interface Row { question: string; title: string; why?: string; targets?: string[] }
interface AskText {
  clean(text: string): string;
  plain(text: string): string;
  recordIds(text: string): string[];
  splitQuestions(text: string, byLine?: boolean): { items: string[]; skipped: string | null; joined: boolean };
  titleOf(question: string): string;
  localProblem(row: Row): Problem | null;
  hrefOf(id: string): string | null;
  reasonOf(raw: string, retryAfter?: number): Problem;
  fitOneSend(questions: unknown[], max: number, bytes: number): number;
  pairDrafts(notes: string[], drafts: { title: string; question: string }[]): { note: string | null; draft: { title: string } | null }[];
  statusOf(q: Record<string, unknown>, answers: string[] | null, openAtOnce: number): { tag: string; text: string; again: boolean };
}

const script = readFileSync(join(__dirname, "../public/js/ask-text.js"), "utf8");
const context: { window: { shrincsAskText?: AskText }; TextEncoder: typeof TextEncoder } = { window: {}, TextEncoder };
vm.runInNewContext(script, context);
const T = context.window.shrincsAskText!;
/** Arrays made in the other context have another prototype: compare plain copies. */
const split = (text: string) => {
  const { items, skipped } = T.splitQuestions(text);
  return { items: [...items], skipped };
};

describe("one question or a list", () => {
  it("takes one question per dash, bullet or number", () => {
    for (const mark of [["- ", "- "], ["* ", "• "], ["1. ", "2) "]]) {
      expect(split(`${mark[0]}is leaf 0 reused\n${mark[1]}is the parity bit checked?`).items).toEqual(["is leaf 0 reused", "is the parity bit checked?"]);
    }
  });

  it("needs neither dashes nor question marks: rough notes are one question per line", () => {
    const notes = ["old backup restored: sign twice?", "state file written before the signature leaves the process", "batch verify, wrong parity bit (line 340)", "last leaf: what then?"];
    expect(split(notes.join("\n"))).toEqual({ items: notes, skipped: null });
    expect(split(`${notes[0]}\n${notes[1]}\n\n${notes[2]}\n${notes[3]}`).items).toEqual(notes);
    expect(split("Is leaf 0 reused?\nIs the counter stored first?\nThanks").items).toHaveLength(3);
    expect(split("parity bit\nlast leaf").items).toEqual(["parity bit", "last leaf"]);
  });

  it("keeps the sentences that lead to a question with it, next to other questions", () => {
    expect(split("The signer keeps a counter.\nIs it stored first?\n\nIs leaf 0 reused?").items).toEqual(["The signer keeps a counter. Is it stored first?", "Is leaf 0 reused?"]);
  });

  it("does not glue a question without a dash to the one above it", () => {
    expect(split("- is leaf 0 reused?\n- is the parity bit checked?\nis the counter stored first?").items).toHaveLength(3);
  });

  it("takes the dash off a single question, and off the one line that has it", () => {
    expect(split("- Is leaf 0 reused?").items).toEqual(["Is leaf 0 reused?"]);
    expect(split("- Is leaf 0 reused?\nIs the counter stored first?").items).toEqual(["Is leaf 0 reused?", "Is the counter stored first?"]);
  });

  it("takes paragraphs with hard line breaks as one question each", () => {
    const wrapped = ["If a wallet is restored from a backup", "and the counter file is lost, can it sign", "twice with one key?"];
    const second = ["Does batch verification reject a control", "block whose parity bit is wrong?"];
    expect(split(`${wrapped.join("\n")}\n\n${second.join("\n")}`).items).toEqual([wrapped.join(" "), second.join(" ")]);
  });

  it("says when it put lines together, and can split them on request", () => {
    const text = "Counter file: written late.\nParity bit: ignored.\nLast leaf: what then?";
    expect(T.splitQuestions(text).joined).toBe(true);
    expect([...T.splitQuestions(text, true).items]).toEqual(text.split("\n"));
    const options = "Could you check these?\n- counter stored late\n- parity bit ignored";
    expect(T.splitQuestions(options).joined).toBe(true);
    expect([...T.splitQuestions(options, true).items]).toEqual(["Could you check these?", "counter stored late", "parity bit ignored"]);
    expect(T.splitQuestions("Can it sign twice?").joined).toBe(false);
    expect(T.splitQuestions("Is a true?\nIs b true?").joined).toBe(false);
  });

  it("needs no dashes when every line asks something", () => {
    const lines = Array.from({ length: 20 }, (_, i) => `Does rule ${i} hold?`);
    expect(split(lines.join("\n")).items).toEqual(lines);
    expect(split(lines.join("\n\n")).items).toEqual(lines);
    expect(split("Does it hold (at leaf 0?)\nIs it “safe?”").items).toHaveLength(2);
  });

  it("leaves a heading out and says which", () => {
    expect(split("Questions from my reading:\n- is leaf 0 reused?\n- is the parity bit checked?")).toEqual({
      items: ["is leaf 0 reused?", "is the parity bit checked?"], skipped: "Questions from my reading:",
    });
    expect(split("State handling\nIs leaf 0 reused?\nIs the counter stored first?")).toEqual({
      items: ["Is leaf 0 reused?", "Is the counter stored first?"], skipped: "State handling",
    });
  });

  it("joins a wrapped line to its dash", () => {
    expect(split("- is leaf 0\n  reused?\n- is the parity bit checked?").items).toEqual(["is leaf 0 reused?", "is the parity bit checked?"]);
  });

  it("keeps one question whole: steps that lead to it, paragraphs of context, one line", () => {
    for (const text of [
      "Take this sequence:\n1. sign with leaf 0\n2. restore the old backup\n3. sign again\nDoes the wallet reuse the one-time key?",
      "The signer stores its counter in a file. The file is copied with the backup.\n\nCan it sign twice?",
      "Suppose all of this is true:\nThe counter file was lost.\nThe wallet was restored from a seed.\nThe signer starts at leaf 0.\nCan it sign twice with one key?",
      "Can it sign twice?",
      "Can it sign twice? And if so, which rule stops it?",
    ]) expect(split(text), text).toEqual({ items: [text], skipped: null });
  });

  it("finds nothing in an empty box", () => {
    expect(split(" \n ").items).toEqual([]);
  });
});

describe("the same question", () => {
  it("is the same text, whatever its case, spaces and last mark", () => {
    expect(T.plain(" is  leaf 0\nreused ?")).toBe(T.plain("Is leaf 0 reused?"));
    expect(T.plain("Is leaf 1 reused?")).not.toBe(T.plain("Is leaf 0 reused?"));
  });
  it("is not two questions that differ in a sign, or that are not in Latin letters", () => {
    expect(T.plain("Does it fail at n+1?")).not.toBe(T.plain("Does it fail at n-1?"));
    expect(T.plain("Хранится ли счётчик?")).not.toBe(T.plain("Проверяется ли бит?"));
    expect(T.plain("?")).toBe("");
  });
});

describe("the title", () => {
  it("is the first sentence that asks something", () => {
    expect(T.titleOf("Hi. Does the signer store its counter first? I could not find it.")).toBe("Does the signer store its counter first?");
    expect(T.titleOf("The signer keeps a counter. It is stored late.")).toBe("The signer keeps a counter.");
  });

  it("does not stop at e.g. or at a one-letter sentence", () => {
    expect(T.titleOf("If the counter is lost, e.g. after a crash, can it sign twice?")).toBe("If the counter is lost, e.g. after a crash, can it sign twice?");
    expect(T.titleOf("Q. Is leaf 0 reused?")).toBe("Is leaf 0 reused?");
    expect(T.titleOf("Why? Because of leaf 0")).toBe("Why? Because of leaf 0");
  });

  it("is cut at a word, on one line", () => {
    const title = T.titleOf(`Does ${"the signer ".repeat(40)}store it?`);
    expect(title.length).toBeLessThanOrEqual(140);
    expect(title).toMatch(/(?:the|signer)…$/);
    expect(T.titleOf("Does it\nhold at the last leaf?")).toBe("Does it hold at the last leaf?");
  });
});

describe("what the page refuses by itself", () => {
  const row = (more: Partial<Row>): Row => ({ question: "Is leaf 0 reused?", title: "Is leaf 0 reused?", ...more });
  it("lets a good question through", () => {
    expect(T.localProblem(row({ targets: ["FND-000012", "SPC-wots-c"] }))).toBeNull();
  });
  it("names the problem", () => {
    expect(T.localProblem(row({ question: " " }))?.text).toBe("Type a question first.");
    expect(T.localProblem(row({ question: "a".repeat(1240) }))?.text).toContain("Too long by 240 characters.");
    expect(T.localProblem(row({ title: "a".repeat(201) }))?.text).toContain("title is too long by 1 ");
    expect(T.localProblem(row({ question: "Is https://example.com/a right?" }))?.text).toContain("Remove https://example.com/a and name the file");
    expect(T.localProblem(row({ targets: ["xyz"] }))?.text).toBe("“xyz” is not a record ID. Remove it.");
  });
  it("takes out characters nobody can see", () => {
    expect(T.clean("Is leaf\u200B 0\u202E reused?\r\n")).toBe("Is leaf 0 reused?\n");
  });
});

describe("refusals in plain words", () => {
  // Every reason string of rust-api/src/question_intake.rs, questions.rs and implementers.rs a person can meet here.
  const cases: [string, string, RegExp, (string | null)?][] = [
    ["duplicate-of ASK-031002: an open public question or follow-up already asks this (follow_ups.similarity)", "question", /^We already have this\./, "ASK-031002"],
    ["questions[1]: repeats questions[0] within the same batch", "question", /^Two of these ask the same\. Remove one\.$/],
    ["near-duplicate of existing record FND-000123", "question", /^We already have this\./, "FND-000123"],
    ["question: external URLs (https://example.com/x) are not allowed in swarm questions; cite SHRINCS record IDs in `targets`", "question", /Remove https:\/\/example\.com\/x and name/],
    ["why: directive or envelope-escape markers are not allowed in questions", "question", /gives orders to an AI/],
    ["title: control-or-bidi-characters", "question", /hidden characters/],
    ["targets: unknown target FND-999999 (every target must be an existing merged record ID on main)", "question", /no record called FND-999999/],
    ["targets: up to 20 record IDs (e.g. [\"FND-000012\", \"SPC-wots-c\"])", "question", /not a record ID/],
    ["out-of-scope-qt: bitcoin-qt is outside the mission", "question", /desktop window is outside this review/],
    ["out-of-scope-path: src/net.cpp is absent from PIN-R4-net-node (x)", "question", /^src\/net\.cpp is not one of the files/],
    ["question: at most 1000 characters", "question", /too long/],
    ["questions-per-day: 5 used today, batch of 1 exceeds daily limit of 5 for lane community", "limit", /all your questions for today/],
    ["question-intake-full: 300 pending in community lane (max 300)", "limit", /queue is full/],
    ["draft-daily-budget-reached: submit your wording directly", "limit", /used up for today/],
    ["verify-contributor-3-per-day", "limit", /checked 3 times today/],
    ["invite-token-already-redeemed", "limit", /already used/],
    ["invite-token-expired", "limit", /has expired/],
    ["invite-token-invalid", "limit", /not valid/],
    ["account-suspended", "site", /suspended here/],
    ["csrf-token-invalid", "session", /Sign in again/],
    ["github-rest-user-timeout", "site", /GitHub is not answering/],
  ];
  it.each(cases)("%s", (raw, about, text, id) => {
    const got = T.reasonOf(raw);
    expect(got.about).toBe(about);
    expect(got.text).toMatch(text);
    expect(got.id ?? null).toBe(id ?? null);
  });

  it("says how long to wait", () => {
    expect(T.reasonOf("contributor-mutations", 12).text).toBe("The site is busy. Try again in 12 seconds.");
    expect(T.reasonOf("writes-overloaded").text).toBe("The site is busy. Try again in a minute.");
  });

  it("finds the records a sentence names, each once", () => {
    expect([...T.recordIds("FND-000012 covers this; see FND-000012 and GRV-000003.")]).toEqual(["FND-000012", "GRV-000003"]);
  });

  it("links a record only where the site has a page for it", () => {
    expect(T.hrefOf("FND-000012")).toBe("/findings/FND-000012/");
    expect(T.hrefOf("GRV-000012")).toBe("/node/GRV-000012/");
    expect(T.hrefOf("TASK-000012")).toBe("/board/?task=TASK-000012");
    expect(T.hrefOf("FU-x")).toBeNull();
  });
});

describe("one send", () => {
  it("holds at most so many questions and so many bytes, and never none", () => {
    expect(T.fitOneSend(Array.from({ length: 70 }, () => ({ q: "a" })), 50, 60000)).toBe(50);
    expect(T.fitOneSend(Array.from({ length: 50 }, () => ({ q: "é".repeat(1000) })), 50, 60000)).toBe(29);
    expect(T.fitOneSend([{ q: "a".repeat(99) }], 50, 10)).toBe(1);
  });
});

describe("AI wording", () => {
  it("keeps the person's words for a note the model dropped", () => {
    const pairs = T.pairDrafts(
      ["old backup restored: sign twice?", "batch verify: wrong parity rejected?", "state file missing: refuse?"],
      [{ title: "State file", question: "Does the signer refuse when the state file is missing?" }, { title: "Backup", question: "Can a restored backup sign twice?" }],
    );
    expect(pairs.map((p) => p.draft?.title ?? null)).toEqual(["Backup", null, "State file"]);
  });
  it("keeps every wording when one note became several", () => {
    expect(T.pairDrafts(["notes"], [{ title: "a", question: "a?" }, { title: "b", question: "b?" }])).toHaveLength(2);
  });
});

describe("the state of a sent question", () => {
  const of = (q: Record<string, unknown>, answers: string[] | null = null) => T.statusOf(q, answers, 6);
  it("names each state, and promises nothing", () => {
    expect(of({ state: "pending" })).toMatchObject({ tag: "Waiting for approval", text: "Not public." });
    expect(of({ state: "held", decision_reason: "sensitive-upstream-hold" }).text).toContain("security problem that is not fixed yet");
    expect(of({ state: "approved", task_base_state: "open", task_in_backlog: true })).toMatchObject({ tag: "Waiting its turn" });
    expect(of({ state: "approved", task_base_state: "open", task_in_backlog: false })).toMatchObject({ tag: "Open to agents", text: "Public." });
    expect(of({ state: "approved", task_base_state: "done" })).toMatchObject({ tag: "Finished", text: "Public. No written answer is linked." });
    // An answer counts as soon as the log names one, whatever the task's own state still says.
    expect(of({ state: "approved", task_base_state: "open" }, ["GRV-000001"]).tag).toBe("Finished");
  });
  it("offers another try unless the question broke the rules", () => {
    expect(of({ state: "declined", decision_reason: "not-sensible" })).toMatchObject({ tag: "Not approved", again: true, text: "Not public. Too vague to check." });
    expect(of({ state: "declined", decision_reason: "spam" }).again).toBe(false);
  });
});
