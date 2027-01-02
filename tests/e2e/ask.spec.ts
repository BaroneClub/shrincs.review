import { readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { expect, test, type Page, type Route } from "@playwright/test";

// /ask/ against a small stand-in for the Task API. Its refusals use the real reason strings of
// rust-api/src/question_intake.rs; what each one says in plain words is tested in site/test/ask-text.test.ts.

interface Question { title: string; question: string; why?: string; targets?: string[] }
interface Sent { attribution: string; questions: Question[]; key: string }
interface Fake {
  /** Null: signed out. */
  me: Record<string, unknown> | null;
  mine: Record<string, unknown>[];
  batches: Sent[];
  calls: string[];
  /** Answers the next sends in order; "ok" when it runs out. */
  onBatch: ((sent: Sent, route: Route) => Promise<boolean | void> | boolean | void)[];
  refuses: (q: Question) => string | null;
  draft: (body: { text: string; max_questions: number }) => unknown;
}

const json = (route: Route, body: unknown, status = 200) => route.fulfill({ status, contentType: "application/json", body: JSON.stringify(body) });
const COMMUNITY = {
  person_id: 7, login: "newcomer", lane: "community", whitelisted: false, source: "community", bedrock_draft_enabled: false,
  ask_token_allowed: false, drafts_per_day: 0, drafts_used_today: 0, submissions_per_day: 5, submissions_used_today: 0,
};
const TRUSTED = {
  ...COMMUNITY, person_id: 10217, login: "Sjors", lane: "trusted", whitelisted: true, source: "bitcoin-contributor",
  bedrock_draft_enabled: true, ask_token_allowed: true, drafts_per_day: 250, submissions_per_day: 250,
};
const TRUSTED_TWO = { ...TRUSTED, person_id: 2, login: "second" };
const LONG_LOGIN = "a".repeat(39);

const signIn = (page: Page, value = "e2e-csrf-token") =>
  page.context().addCookies([{ name: "shrincs_csrf", value, domain: "127.0.0.1", path: "/" }]);

async function fakeApi(page: Page, start: Partial<Fake> = {}): Promise<Fake> {
  const fake: Fake = { me: null, mine: [], batches: [], calls: [], onBatch: [], refuses: () => null, draft: () => ({}), ...start };
  await page.route("**/api/v1/**", async (route) => {
    const req = route.request();
    const url = new URL(req.url());
    const path = url.pathname.replace("/api/v1", "");
    fake.calls.push(`${req.method()} ${path}`);
    const body = req.method() === "GET" ? {} : JSON.parse(req.postData() || "{}");
    if (path === "/status/live") return json(route, { service: { release: "f3ca5a4fbd" } });
    if (path === "/audit") return json(route, { entries: url.searchParams.get("object") === "TASK-000003" ? [{ data: { answers: ["FND-000001"] } }] : [] });
    if (!fake.me) return json(route, { error: "unauthenticated" }, 401);
    if (path === "/questions/standing") return json(route, { maintainer: fake.me.source === "maintainer", standing: fake.me });
    if (path === "/me/questions") return json(route, { questions: fake.mine });
    if (path === "/questions/draft") return json(route, fake.draft(body));
    if (path === "/questions/precheck") {
      const reason = fake.refuses({ title: body.title, question: body.text, targets: body.targets });
      const dup = reason && /duplicate-of (\S+?):/.exec(reason);
      return json(route, { valid: !reason, validation_warning: reason, near_duplicate: dup ? dup[1] : null });
    }
    if (path === "/questions/batch") {
      const sent: Sent = { ...body, key: req.headers()["idempotency-key"] ?? "" };
      fake.batches.push(sent);
      const answer = fake.onBatch.shift();
      if (answer && (await answer(sent, route))) return;
      const reason = sent.questions.map(fake.refuses).find(Boolean);
      if (reason) return json(route, { error: "invalid-input", reason }, reason.startsWith("duplicate-of") ? 409 : 400);
      store(fake, sent);
      return json(route, { count: sent.questions.length, state: "pending-review", public: false });
    }
    return json(route, { error: "not-found" }, 404);
  });
  return fake;
}

function store(fake: Fake, sent: Sent) {
  for (const q of sent.questions) {
    fake.mine.unshift({
      id: `QIN-${String(fake.mine.length + 1).padStart(6, "0")}`, state: "pending", attribution: sent.attribution, title: q.title, question: q.question,
      why: q.why ?? null, targets: q.targets ?? [], created_at: new Date().toISOString(),
    });
  }
}

const box = (page: Page) => page.locator("[data-ask-box]");
const send = (page: Page) => page.locator("[data-ask-send]");
const status = (page: Page) => page.locator("[data-ask-status]");
const greeting = (page: Page) => page.locator("[data-ask-greeting]");
const rows = (page: Page) => page.locator("[data-ask-rows] > li");
const sentRows = (page: Page) => page.locator("[data-ask-sent-rows] > li");
const twenty = Array.from({ length: 20 }, (_, i) => `Does check number ${i + 1} hold when the counter is at its last leaf?`);

test("signed out: the page explains itself, and the finding pages link to it", async ({ page }, testInfo) => {
  const js = testInfo.project.name !== "chromium-nojs";
  await page.goto("/ask/?target=FND-000001#invite=shr_inv_secretInviteToken12345");
  // The invite and the record leave the address as soon as scripts run: neither stays in the history.
  if (js) expect(new URL(page.url()).search + new URL(page.url()).hash).toBe("");

  await expect(page.locator("h1")).toHaveText("Ask a question about SHRINCS");
  await expect(page.locator("[data-ask-signed-out]")).toBeVisible();
  await expect(page.locator("[data-ask-login]")).toHaveAttribute("href", "/auth/github/login?intent=ask&return_to=%2Fask%2F");
  const disclosure = page.locator("[data-privacy-disclosure]");
  await expect(disclosure).toContainText("We get no access to private email, repositories or organisations.");
  await expect(disclosure).toContainText("The log of these is permanent.");
  await expect(disclosure).toContainText("We have not set a date for deleting any of this.");
  // Without scripts the form cannot work: it is not there, and one line names the other way.
  await expect(box(page)).toBeVisible({ visible: js });
  await expect(page.locator("[data-ask-login]")).toBeVisible({ visible: js });
  await expect(page.locator("[data-ask-nojs]")).toBeVisible({ visible: !js });
  if (js) {
    await expect(greeting(page)).toHaveText("You have an invite. Sign in to use it.");
    await expect(page.locator("[data-ask-about]")).toContainText("About FND-000001");
  }
  // The example names a record these fixtures do not have, so it is left out.
  await expect(page.locator("[data-ask-example]")).toHaveCount(0);

  await page.goto("/findings/FND-000001/");
  await expect(page.locator("[data-ask-about-finding]")).toHaveAttribute("href", "/ask/?target=FND-000001");
});

test.describe("the form", () => {
  test.skip(({ javaScriptEnabled }) => !javaScriptEnabled, "the form needs scripts");

  test("signed out, the page asks the server nothing", async ({ page }) => {
    const fake = await fakeApi(page);
    await page.goto("/ask/");
    await box(page).fill("Is leaf 0 reused?");
    await expect(page.locator("[data-ask-login]")).toBeVisible();
    expect(fake.calls).toEqual([]);
  });

  test("typed text survives the sign-in, stays out of every address, and is sent with one request", async ({ page }) => {
    const fake = await fakeApi(page);
    const addresses: string[] = [];
    page.on("request", (r) => addresses.push(r.url()));
    // GitHub's part: the sign-in comes back to return_to with the session cookies set.
    await page.route("**/auth/github/login**", async (route) => {
      await signIn(page);
      fake.me = COMMUNITY;
      await route.fulfill({ status: 302, headers: { location: new URL(route.request().url()).searchParams.get("return_to")! } });
    });
    await page.goto("/ask/?target=FND-000001");
    await box(page).fill("Does restoring a secret backup reuse leaf 0?");
    await page.locator("[data-ask-login]").click();

    await expect(page.locator("[data-ask-who]")).toHaveText("@newcomer");
    await expect(greeting(page)).toHaveText("You are signed in. Your text is still here. Nothing has been sent.");
    await expect(box(page)).toHaveValue("Does restoring a secret backup reuse leaf 0?");
    await expect(page.locator("[data-ask-left]")).toHaveText("5 left today");
    expect(fake.batches).toHaveLength(0);

    await expect(send(page)).toHaveText("Send for approval as @newcomer");
    await send(page).click();
    await expect(status(page)).toContainText("Sent. It is waiting for a person to approve it. It is not public yet.");
    await expect(status(page)).toBeFocused();
    await expect(box(page)).toHaveValue("");
    await expect(sentRows(page)).toHaveCount(1);
    await expect(sentRows(page)).toContainText("Waiting for approval");
    await expect(page.locator("[data-ask-left]")).toHaveText("4 left today");
    expect(fake.batches).toHaveLength(1);
    expect(fake.batches[0]).toMatchObject({
      attribution: "named",
      questions: [{ title: "Does restoring a secret backup reuse leaf 0?", question: "Does restoring a secret backup reuse leaf 0?", targets: ["FND-000001"] }],
    });
    expect(fake.calls.filter((c) => c.startsWith("POST"))).toEqual(["POST /questions/batch"]);
    expect(addresses.filter((a) => /secret/i.test(a))).toEqual([]);
    // Sent text is not kept: a reload starts empty.
    await page.reload();
    await expect(page.locator("[data-ask-who]")).toHaveText("@newcomer");
    await expect(box(page)).toHaveValue("");
  });

  test("a browser that keeps nothing says so before the text is lost", async ({ page }) => {
    await fakeApi(page);
    await page.addInitScript(() => { Storage.prototype.setItem = () => { throw new Error("blocked"); }; });
    await page.route("**/auth/github/login**", (route) => route.fulfill({ status: 200, contentType: "text/html", body: "GitHub" }));
    await page.goto("/ask/");
    await box(page).fill("Is leaf 0 reused?");
    await page.locator("[data-ask-login]").click();
    await expect(status(page)).toContainText("This browser cannot keep your text. Copy it before you sign in");
    await expect(box(page)).toHaveValue("Is leaf 0 reused?");
    await page.locator("[data-ask-login]").click();
    await expect(page).toHaveURL(/\/auth\/github\/login/);
  });

  test("the choice of name is on the button, and says what Anonymous does not hide", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: TRUSTED });
    await page.goto("/ask/");
    await box(page).fill("Is leaf 0 reused?");
    await expect(page.locator("[data-ask-anonymous]")).toBeHidden();
    await page.getByLabel("Anonymous").check();
    await expect(page.locator("[data-ask-anonymous]")).toContainText("Our public log does show who signed in to ask");
    await expect(send(page)).toHaveText("Send for approval as Anonymous");
    await send(page).click();
    await expect(sentRows(page)).toContainText("as Anonymous");
    expect(fake.batches[0]!.attribution).toBe("anonymous");
  });

  test("20 questions on 20 lines: the refused one stays with its reason, the other 19 are sent in the same press", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, {
      me: TRUSTED,
      refuses: (q) => (q.question.startsWith("Does check number 7 ") ? "duplicate-of FND-000001: existing work already asks or answers this (follow_ups.similarity)" : null),
    });
    await page.goto("/ask/");
    await box(page).fill(["Notes from the BIP:", ...twenty].join("\n"));
    await expect(send(page)).toHaveText("Check my 20 questions");
    await send(page).click();
    await expect(page.locator("[data-ask-list-title]")).toHaveText("Check your 20 questions");
    await expect(page.locator("[data-ask-list-title]")).toBeFocused();
    await expect(page.locator("[data-ask-list-lead]")).toContainText("We left out “Notes from the BIP:” because it is not a question.");
    await expect(rows(page)).toHaveCount(20);
    expect(fake.calls.filter((c) => c.startsWith("POST"))).toEqual([]);

    await expect(send(page)).toHaveText("Send 20 for approval as @Sjors");
    await send(page).click();
    await expect(status(page)).toContainText("Sent 19. Question 7 was not sent. We already have this.");
    await expect(rows(page)).toHaveCount(1);
    await expect(rows(page)).toContainText("7.");
    await expect(rows(page).getByRole("link", { name: "FND-000001" })).toHaveAttribute("href", "/findings/FND-000001/");
    expect(fake.batches.map((b) => b.questions.length)).toEqual([20, 19]);
    expect(fake.batches[0]!.key).not.toBe(fake.batches[1]!.key);
    expect(fake.mine).toHaveLength(19);
    await expect(page.locator("[data-ask-list-lead]")).toHaveText("These were not sent. Edit or remove any of them.");

    // The one that stayed can be changed in place and sent.
    await page.getByRole("button", { name: "Edit question 7" }).click();
    await expect(page.getByLabel("Question 7")).toBeFocused();
    await page.getByLabel("Question 7").fill("Does the wallet refuse a counter that went backwards?");
    await page.getByRole("button", { name: "Done" }).click();
    await expect(page.getByRole("button", { name: "Edit question 7" })).toBeFocused();
    await send(page).click();
    await expect(status(page)).toContainText("Sent. It is waiting");
    expect(fake.batches[2]!.questions[0]).toMatchObject({ title: "Does the wallet refuse a counter that went backwards?" });
  });

  test("the page finds a link, a repeat and a long text before anything is sent", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: TRUSTED });
    await page.goto("/ask/");
    await box(page).fill(["Is leaf 0 reused?", "Is https://example.com/x right about leaf 1?", "is leaf 0 reused ?", `Is ${"very ".repeat(220)}long text refused?`].map((q) => `- ${q}`).join("\n"));
    await send(page).click();
    await expect(rows(page).nth(1)).toContainText("Web links are not allowed. Remove https://example.com/x");
    await expect(rows(page).nth(2)).toContainText("This repeats question 1.");
    await expect(rows(page).nth(3)).toContainText("Too long by");
    await expect(page.locator("[data-ask-summary]")).toContainText("3 need a change, first question 2. 1 ready.");
    // Opened a second time, the list is a new one: the link in the summary still finds its row.
    await page.getByRole("button", { name: "Back to my text" }).click();
    await send(page).click();
    await page.locator("[data-ask-summary]").getByRole("button", { name: "question 2" }).click();
    await expect(page.getByRole("button", { name: "Edit question 2" })).toBeFocused();
    await expect(send(page)).toHaveText("Send 1 for approval as @Sjors");
    for (const n of [2, 3, 4]) await page.getByRole("button", { name: `Remove question ${n}` }).click();
    await expect(page.getByRole("button", { name: "Edit question 1" })).toBeFocused();
    // Back to the text: what is left, not what was typed first.
    await page.getByRole("button", { name: "Back to my text" }).click();
    await expect(box(page)).toHaveValue("Is leaf 0 reused?");
    expect(fake.batches).toHaveLength(0);
  });

  test("several lines as one question, or split: the same text, one press apart, and seen before it is sent", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: COMMUNITY });
    await page.goto("/ask/");
    await box(page).fill("Is the counter stored first?\nAnd is it stored twice?");
    await send(page).click();
    await expect(rows(page)).toHaveCount(2);
    await page.getByRole("button", { name: "This is one question" }).click();
    await expect(rows(page)).toHaveCount(1);
    await page.getByRole("button", { name: "Split into 2 questions" }).click();
    await expect(rows(page)).toHaveCount(2);
    await page.getByRole("button", { name: "This is one question" }).click();
    await expect(send(page)).toHaveText("Send for approval as @newcomer");
    await send(page).click();
    await expect(status(page)).toContainText("Sent.");
    expect(fake.batches[0]!.questions.map((q) => q.question)).toEqual(["Is the counter stored first?\nAnd is it stored twice?"]);

    // Lines that seem to lead to one question stay together, but that guess is shown first.
    await box(page).fill("Counter file: written late.\nParity bit: ignored.\nLast leaf: what then?");
    await expect(send(page)).toHaveText("Check my question");
    await send(page).click();
    await expect(page.locator("[data-ask-list-title]")).toHaveText("Check your question");
    await page.getByRole("button", { name: "Split into 3 questions" }).click();
    await expect(rows(page)).toHaveCount(3);
    expect(fake.batches).toHaveLength(1);

    // An edit ends the choice, and the way back says what it would drop.
    await page.getByRole("button", { name: "Edit question 1" }).click();
    await page.locator(".ask-edit summary").click();
    await page.getByLabel("Why it matters (optional)").fill("A late counter can repeat.");
    await page.getByRole("button", { name: "Done" }).click();
    await expect(page.getByRole("button", { name: "This is one question" })).toBeHidden();
    await expect(page.locator("[data-ask-back]")).toHaveText("Back to my text (drops titles, reasons and records)");
  });

  test("an ordinary account hears about its limit before it sends, and only what fits goes out", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: { ...COMMUNITY, submissions_used_today: 2 } });
    await page.goto("/ask/");
    await expect(page.locator("[data-ask-word]")).toBeHidden();
    await box(page).fill(twenty.slice(0, 5).join("\n"));
    await send(page).click();
    await expect(page.locator("[data-ask-summary]")).toContainText("You have 3 left today. The other 2 wait in this tab.");
    await expect(page.locator("[data-ask-summary]")).toContainText("one of your questions is open to agents at a time");
    await expect(send(page)).toHaveText("Send 3 for approval as @newcomer");
    await send(page).click();
    await expect(status(page)).toContainText("Sent 3. The other 2 are still here, in this tab only. Keep it open, or copy them. You have sent all your questions for today.");
    await expect(rows(page)).toHaveCount(2);
    expect(fake.batches.map((b) => b.questions.length)).toEqual([3]);
  });

  test("more than one send: 60 questions go out as 50 and 10", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: TRUSTED });
    await page.goto("/ask/");
    await box(page).fill(Array.from({ length: 60 }, (_, i) => `Does rule ${i + 1} hold at the last leaf?`).join("\n"));
    await send(page).click();
    await send(page).click();
    await expect(status(page)).toContainText("Sent 60 questions.");
    expect(fake.batches.map((b) => b.questions.length)).toEqual([50, 10]);
    await expect(sentRows(page)).toHaveCount(10);
    await page.getByRole("button", { name: "Show more" }).click();
    await expect(sentRows(page)).toHaveCount(20);
  });

  test("a lost reply: the page looks in the list first, and a second press cannot store it twice", async ({ page }) => {
    await page.clock.install();
    await signIn(page);
    const fake = await fakeApi(page, {
      me: TRUSTED,
      onBatch: [
        async (sent, route) => { store(fake, sent); await route.abort(); return true; },
        async (_sent, route) => { await route.fulfill({ status: 504, contentType: "text/html", body: "<h1>Gateway Timeout</h1>" }); return true; },
      ],
    });
    await page.goto("/ask/");
    await box(page).fill("Is leaf 0 reused?");
    await send(page).click();
    await expect(status(page)).toContainText("Sent. It is waiting");
    expect(fake.batches).toHaveLength(1);

    // This one never arrived: the page says so, keeps the text, and the next press carries the same key.
    await box(page).fill("Is leaf 1 reused?");
    await send(page).click();
    await expect(status(page)).toHaveText("No reply from the server. Checking whether it arrived.");
    for (let i = 0; i < 7; i += 1) {
      await page.clock.runFor(5000);
      await page.evaluate(() => new Promise((done) => requestAnimationFrame(done)));
    }
    await expect.poll(async () => {
      await page.clock.runFor(5000);
      return status(page).textContent();
    }).toBe("It has not arrived. Your text is still here. Press Send again.");
    await expect(box(page)).toHaveValue("Is leaf 1 reused?");
    await send(page).click();
    await expect(status(page)).toContainText("Sent. It is waiting");
    expect(fake.batches[2]!.key).toBe(fake.batches[1]!.key);
    expect(fake.mine).toHaveLength(2);
  });

  test("a reload in the middle of a send does not offer the same question again", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: TRUSTED, onBatch: [() => new Promise<boolean>(() => {})] });
    await page.goto("/ask/");
    await box(page).fill("Is leaf 0 reused?");
    await send(page).click();
    await expect.poll(() => fake.batches.length).toBe(1);
    store(fake, fake.batches[0]!);
    await page.reload();
    await expect(greeting(page)).toHaveText("Your last send arrived. It is under “Questions you sent”.");
    await expect(box(page)).toHaveValue("");
  });

  test("a send that arrived does not clear what was typed after it", async ({ page }) => {
    await signIn(page);
    const question = { title: "Is leaf 0 reused?", question: "Is leaf 0 reused?" };
    const fake = await fakeApi(page, { me: TRUSTED });
    store(fake, { attribution: "named", questions: [question], key: "k" });
    await page.addInitScript((wire) => {
      sessionStorage.setItem("shrincs_ask_draft", JSON.stringify({ text: "Is leaf 1 reused?", attempt: { key: "k", wire, known: [], at: 0 } }));
    }, JSON.stringify({ attribution: "named", questions: [question] }));
    await page.goto("/ask/");
    await expect(greeting(page)).toHaveText("Your last send arrived. It is under “Questions you sent”.");
    await expect(box(page)).toHaveValue("Is leaf 1 reused?");
  });

  test("a double press on “Check my questions” opens the list and sends nothing", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: COMMUNITY });
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto("/ask/");
    await box(page).fill("Is leaf 0 reused?\nIs the counter stored first?");
    const at = (await send(page).boundingBox())!;
    await page.mouse.click(at.x + 40, at.y + 20);
    await page.mouse.click(at.x + 40, at.y + 20, { delay: 20 });
    await expect(rows(page)).toHaveCount(2);
    await expect(send(page)).toHaveAttribute("aria-disabled", "true");
    await expect(send(page)).not.toHaveAttribute("aria-disabled");
    expect(fake.batches).toHaveLength(0);
  });

  test("while a send is on its way nothing in it can be changed", async ({ page }) => {
    await signIn(page);
    let answer = () => {};
    const fake = await fakeApi(page, { me: TRUSTED, onBatch: [() => new Promise<void>((done) => { answer = done; })] });
    await page.goto("/ask/");
    await box(page).fill(twenty.slice(0, 3).join("\n"));
    await send(page).click();
    await send(page).click();
    await expect.poll(() => fake.batches.length).toBe(1);
    await expect(page.locator("[data-ask-list]")).toHaveJSProperty("inert", true);
    await expect(page.getByLabel("Anonymous")).toBeDisabled();
    answer();
    await expect(status(page)).toContainText("Sent 3 questions.");
    await expect(page.locator("[data-ask-list]")).toHaveJSProperty("inert", false);
    await expect(page.getByLabel("Anonymous")).toBeEnabled();
  });

  test("“The site is busy” after the server had stored it: found in the list, not sent twice", async ({ page }) => {
    await signIn(page);
    const overloaded = { error: "unavailable", reason: "writes-overloaded", retry_after: 5 };
    const fake = await fakeApi(page, {
      me: TRUSTED,
      onBatch: [
        async (sent, route) => { store(fake, sent); await json(route, overloaded, 503); return true; },
        async (_sent, route) => { await json(route, overloaded, 503); return true; },
      ],
    });
    await page.goto("/ask/");
    await box(page).fill("Is leaf 0 reused?");
    await send(page).click();
    await expect(status(page)).toContainText("Sent. It is waiting");
    await box(page).fill("Is leaf 1 reused?");
    await send(page).click();
    await expect(status(page)).toHaveText("The site is busy. Try again in 5 seconds.");
    await send(page).click();
    await expect(status(page)).toContainText("Sent. It is waiting");
    expect(fake.batches[2]!.key).toBe(fake.batches[1]!.key);
    expect(fake.mine).toHaveLength(2);
  });

  test("two questions the server takes for one: the second is marked, the others go", async ({ page }) => {
    await signIn(page);
    const reason = "questions[2]: repeats questions[0] within the same batch";
    const fake = await fakeApi(page, { me: TRUSTED, onBatch: [async (_s, route) => { await json(route, { error: "invalid-input", reason }, 400); return true; }] });
    await page.goto("/ask/");
    await box(page).fill(twenty.slice(0, 3).join("\n"));
    await send(page).click();
    await send(page).click();
    await expect(status(page)).toContainText("Sent 2. Question 3 was not sent. This asks the same as question 1. Remove one.");
    expect(fake.batches.map((b) => b.questions.length)).toEqual([3, 2]);
  });

  test("too many calls in one minute: the page waits and sends, it does not give up", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: TRUSTED, onBatch: [async (_s, route) => { await json(route, { error: "rate-limited", reason: "contributor-mutations", retry_after: 1 }, 429); return true; }] });
    await page.goto("/ask/");
    await box(page).fill("Is leaf 0 reused?");
    await send(page).click();
    await expect(status(page)).toContainText("Sent. It is waiting");
    expect(fake.batches).toHaveLength(2);
  });

  test("the day's count is read again with every press", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: { ...COMMUNITY, submissions_used_today: 5 } });
    await page.goto("/ask/");
    await expect(page.locator("[data-ask-left]")).toHaveText("0 left today, more at 00:00 UTC");
    await box(page).fill("Is leaf 0 reused?");
    await send(page).click();
    await expect(status(page)).toContainText("You have sent all your questions for today.");
    await expect(status(page)).toBeFocused();
    fake.me = { ...COMMUNITY };
    await send(page).click();
    await expect(status(page)).toContainText("Sent. It is waiting");
    await expect(page.locator("[data-ask-left]")).toHaveText("4 left today");
  });

  test("after a definite refusal the next try has a new key", async ({ page }) => {
    await signIn(page);
    const full = async (_sent: Sent, route: Route) => {
      await json(route, { error: "limit-reached", reason: "question-intake-full: 300 pending in community lane (max 300)", retry_after: 3600 }, 403);
      return true;
    };
    const fake = await fakeApi(page, { me: COMMUNITY, onBatch: [full] });
    await page.goto("/ask/");
    await box(page).fill("Is leaf 0 reused?");
    await send(page).click();
    await expect(status(page)).toHaveText("The approval queue is full. Try again in an hour.");
    await expect(box(page)).toHaveValue("Is leaf 0 reused?");
    await send(page).click();
    await expect(status(page)).toContainText("Sent.");
    expect(fake.batches[1]!.key).not.toBe(fake.batches[0]!.key);
  });

  test("a firewall page is not blamed on the text", async ({ page }) => {
    await signIn(page);
    await fakeApi(page, { me: COMMUNITY, onBatch: [async (_s, route) => { await route.fulfill({ status: 403, contentType: "text/html", body: "<h1>403</h1>" }); return true; }] });
    await page.goto("/ask/");
    await box(page).fill("Is leaf 0 reused?");
    await send(page).click();
    await expect(status(page)).toHaveText("Our firewall blocked this request. Wait five minutes and press Send again.");
  });

  test("another account signed in elsewhere: the button changes, and it takes a second press", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: TRUSTED });
    await page.goto("/ask/");
    await box(page).fill("Is leaf 0 reused?");
    await expect(send(page)).toHaveText("Send for approval as @Sjors");
    fake.me = COMMUNITY;
    await signIn(page, "another-session");
    await send(page).click();
    await expect(status(page)).toHaveText("You are now signed in as @newcomer. Check the name on the button, then press it again.");
    await expect(send(page)).toHaveText("Send for approval as @newcomer");
    expect(fake.batches).toHaveLength(0);
    await send(page).click();
    await expect(status(page)).toContainText("Sent.");
  });

  test("a session that ends keeps the list, and the next person on this tab does not get it", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: TRUSTED });
    await page.goto("/ask/");
    await box(page).fill(twenty.slice(0, 3).join("\n"));
    await send(page).click();
    fake.me = null;
    await send(page).click();
    await expect(status(page)).toContainText("Sign in again to send. Your text stays here.");
    await expect(page.locator("[data-ask-login]")).toBeFocused();
    await expect(rows(page)).toHaveCount(3);

    fake.me = TRUSTED;
    await page.reload();
    await expect(page.locator("[data-ask-who]")).toHaveText("@Sjors");
    await expect(rows(page)).toHaveCount(3);

    fake.me = null;
    await send(page).click();
    await expect(page.locator("[data-ask-login]")).toBeVisible();
    fake.me = COMMUNITY;
    await page.reload();
    await expect(page.locator("[data-ask-who]")).toHaveText("@newcomer");
    await expect(rows(page)).toHaveCount(0);
    await expect(box(page)).toHaveValue("");
  });

  test("what one account left on the screen is gone when another tab signs out or changes the account", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: TRUSTED });
    store(fake, { attribution: "anonymous", questions: [{ title: "My private question?", question: "My private question?" }], key: "k" });
    await page.route("**/api/v1/auth/ask-tokens", (route) => json(route, { access_token: "shr_ask_first_persons_token", access_expires_at: "2027-02-01T00:00:00Z" }));
    await page.goto("/ask/");
    await expect(sentRows(page)).toHaveCount(1);
    await page.locator("#ask-agent summary").click();
    await page.getByRole("button", { name: "Create a token" }).click();
    await expect(page.locator("#ask-token-text")).toHaveText("shr_ask_first_persons_token");

    fake.me = TRUSTED_TWO;
    fake.mine = [];
    await signIn(page, "another-session");
    await page.evaluate(() => document.dispatchEvent(new Event("visibilitychange")));
    await expect(page.locator("[data-ask-who]")).toHaveText("@second");
    await expect(page.locator("#ask-token-text")).toBeEmpty();
    await expect(sentRows(page)).toHaveCount(0);

    await page.context().clearCookies();
    await page.evaluate(() => document.dispatchEvent(new Event("visibilitychange")));
    await expect(page.locator("[data-ask-login]")).toBeVisible();
    await expect(page.locator("main")).not.toContainText("second");
  });

  test("text typed after a sign-out belongs to whoever signs in next", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: COMMUNITY });
    await page.route("**/api/v1/auth/sessions/current", (route) => json(route, {}));
    await page.route("**/auth/github/login**", async (route) => {
      fake.me = TRUSTED;
      await route.fulfill({ status: 302, headers: { location: "/ask/" } });
    });
    await page.goto("/ask/");
    await page.getByRole("button", { name: "Sign out" }).click();
    await expect(greeting(page)).toContainText("You are signed out.");
    await box(page).fill("Is leaf 0 reused?");
    await page.locator("[data-ask-login]").click();
    await expect(page.locator("[data-ask-who]")).toHaveText("@Sjors");
    await expect(box(page)).toHaveValue("Is leaf 0 reused?");
  });

  test("a server that does not answer is not a sign-out", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: TRUSTED });
    await page.route("**/api/v1/questions/standing", (route) => json(route, { error: "unavailable" }, 503), { times: 1 });
    await page.goto("/ask/");
    await expect(status(page)).toContainText("We could not check your sign-in.");
    await expect(page.locator("[data-ask-login]")).toBeHidden();
    await expect(page.locator("[data-ask-who]")).toHaveText("Sign-in not checked");
    await status(page).getByRole("button", { name: "Try again" }).click();
    await expect(page.locator("[data-ask-who]")).toHaveText("@Sjors");
    await expect(box(page)).toBeFocused();
    expect(fake.batches).toHaveLength(0);
  });

  test("sign-out counts only when the server confirms it", async ({ page }) => {
    await signIn(page);
    await fakeApi(page, { me: TRUSTED });
    let answer = 503;
    await page.route("**/api/v1/auth/sessions/current", (route) => json(route, {}, answer));
    await page.goto("/ask/");
    await box(page).fill("Is leaf 0 reused?");
    await page.getByRole("button", { name: "Sign out" }).click();
    await expect(status(page)).toHaveText("You are still signed in. Try again.");
    await expect(box(page)).toHaveValue("Is leaf 0 reused?");
    answer = 200;
    await page.getByRole("button", { name: "Sign out" }).click();
    await expect(greeting(page)).toContainText("You are signed out. On a shared computer, sign out of GitHub too.");
    await expect(box(page)).toHaveValue("");
    expect(await page.evaluate(() => sessionStorage.length)).toBe(0);
  });

  test("how a GitHub sign-in ended is said in words, and leaves the address", async ({ page }) => {
    await fakeApi(page);
    for (const [code, text] of [["cancelled", "You cancelled the sign-in."], ["suspended", "This account is suspended here"], ["busy", "Too many sign-ins right now."], ["expired", "took too long"], ["failed", "did not finish"]] as const) {
      await page.goto(`/ask/?signin=${code}`);
      await expect(status(page)).toContainText(text);
      expect(new URL(page.url()).search).toBe("");
    }
    await page.goto("/ask/?signin=constructor");
    await expect(status(page)).toBeEmpty();
    // The cookie of an ended session is still there: the reason is said after the server has answered.
    await signIn(page);
    await page.goto("/ask/?signin=cancelled");
    await expect(status(page)).toContainText("You cancelled the sign-in.");
    await page.evaluate(() => document.dispatchEvent(new Event("visibilitychange")));
    await expect(status(page)).toContainText("You cancelled the sign-in.");
  });

  test("an invite: used after sign-in, kept when the answer is lost, explained when it is no good", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: COMMUNITY });
    const answers: [number, unknown][] = [[503, { error: "unavailable" }], [400, { error: "invalid-input", reason: "invite-token-expired" }]];
    const codes: string[] = [];
    await page.route("**/api/v1/questions/redeem-invite", (route) => {
      codes.push((JSON.parse(route.request().postData()!) as { invite_token: string }).invite_token);
      const next = answers.shift();
      if (next) return json(route, next[1], next[0]);
      fake.me = { ...TRUSTED, source: "private-whitelist" };
      return json(route, { redeemed: true, standing: fake.me });
    });
    await page.goto("/ask/#invite=shr_inv_abcdefgh12345678");
    await expect(greeting(page)).toContainText("The site is busy.");
    await page.reload();
    await expect(greeting(page)).toContainText("This invite has expired. Ask the person who sent it for a new one.");
    await page.reload();
    await expect(page.locator("[data-ask-left]")).toHaveText("5 left today");
    expect(codes).toHaveLength(2);

    // A damaged link does not stop the page; the code can be typed in.
    await page.goto("/ask/?again#invite=%E0%A4%A");
    await expect(greeting(page)).toContainText("This invite link is not complete.");
    await page.locator("[data-ask-upgrade] summary").click();
    await page.getByLabel("Invite code").fill("shr_inv_secondcode123456");
    await page.getByRole("button", { name: "Use invite" }).dblclick();
    await expect(greeting(page)).toHaveText("Invite accepted. You can now send 250 questions a day, with AI help for the wording.");
    await expect(page.locator("[data-ask-role]")).toHaveText(", invited");
    await expect(page.locator("[data-ask-word]")).toBeVisible();
    expect(codes).toHaveLength(3);
  });

  test("an invite link opened in a tab that already shows the page", async ({ page }) => {
    await fakeApi(page);
    await page.goto("/ask/");
    await page.evaluate(() => { window.location.hash = "#invite=shr_inv_abcdefgh12345678"; });
    await expect(greeting(page)).toHaveText("You have an invite. Sign in to use it.");
    expect(new URL(page.url()).hash).toBe("");
  });

  test("“Help me word it” sends nothing for approval, and says which notes it did not reword", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, {
      me: TRUSTED,
      draft: () => ({
        engine: "bedrock", stored: false,
        existing_coverage_note: "FND-000001 covers part of this; FND-000002 does not.", existing_answers: [{ id: "FND-000001" }],
        drafts: [{ title: "Backup restore", question: "Does a wallet restored from an old backup reuse a one-time key?", why: "A one-time key signs once.", targets: ["FND-000001"], valid: true }],
      }),
    });
    await page.goto("/ask/");
    await box(page).fill("old backup restored: one-time key twice?\nbatch verify: parity?");
    await page.getByRole("button", { name: "Help me word it" }).click();
    await expect(page.locator("[data-ask-list-lead]")).toContainText("An AI model reworded these. Check that they still ask what you mean. Nothing has been sent yet. 1 note was not reworded and is here in your own words.");
    await expect(rows(page).nth(0)).toContainText("Does a wallet restored from an old backup reuse a one-time key?");
    await expect(rows(page).nth(0)).toContainText("Your note: old backup restored: one-time key twice?");
    await expect(rows(page).nth(1)).toContainText("batch verify: parity?");
    // The model says what may answer it already; only records the server found as well are named.
    await expect(page.locator("[data-ask-list-lead]")).toContainText("We may already have an answer: FND-000001. Read it before you send.");
    await expect(page.locator("[data-ask-list-lead] a")).toHaveAttribute("href", "/findings/FND-000001/");
    expect(fake.batches).toHaveLength(0);
    await send(page).click();
    await expect(status(page)).toContainText("Sent 2 questions.");
    expect(fake.batches[0]!.questions[0]).toMatchObject({ title: "Backup restore", why: "A one-time key signs once.", targets: ["FND-000001"] });
  });

  test("removing the only reworded question brings the person's own notes back", async ({ page }) => {
    await signIn(page);
    await fakeApi(page, { me: TRUSTED, draft: () => ({ engine: "bedrock", drafts: [{ title: "Backup", question: "Does an old backup reuse a key?", valid: true }] }) });
    await page.goto("/ask/");
    await box(page).fill("old backup: key twice");
    await page.getByRole("button", { name: "Help me word it" }).click();
    await page.getByRole("button", { name: "Remove question 1" }).click();
    await expect(box(page)).toHaveValue("old backup: key twice");
  });

  test("after a part was sent, the notes of that part do not come back", async ({ page }) => {
    await signIn(page);
    await fakeApi(page, {
      me: TRUSTED,
      draft: () => ({ engine: "bedrock", drafts: [{ title: "Backup", question: "Does an old backup reuse a key?", valid: true }, { title: "Parity", question: "Is a wrong parity bit refused?", valid: true }] }),
      refuses: (q) => (q.title === "Parity" ? "duplicate-of FND-000001: existing work already asks or answers this" : null),
    });
    await page.goto("/ask/");
    await box(page).fill("old backup: key twice\nparity: refused");
    await page.getByRole("button", { name: "Help me word it" }).click();
    await send(page).click();
    await expect(status(page)).toContainText("Sent 1. Question 2 was not sent.");
    await page.getByRole("button", { name: "Remove question 2" }).click();
    await expect(box(page)).toHaveValue("");
  });

  test("when the AI is down, the page keeps the person's words and does not call them reworded", async ({ page }) => {
    await signIn(page);
    await fakeApi(page, {
      me: TRUSTED,
      draft: () => ({ engine: "deterministic-fallback", drafts: [{ title: "x", question: "Does the pinned SHRINCS specification satisfy the expected invariant regarding: a?", valid: true }] }),
    });
    await page.goto("/ask/");
    await box(page).fill("old backup: reuse?");
    await page.getByRole("button", { name: "Help me word it" }).click();
    await expect(status(page)).toHaveText("AI wording is not working right now. You can still send your own words.");
    await expect(status(page)).toBeInViewport();
    await expect(box(page)).toHaveValue("old backup: reuse?");
    await box(page).fill("old backup: reuse?\nparity: checked?");
    await page.getByRole("button", { name: "Help me word it" }).click();
    await expect(page.locator("[data-ask-list-lead]")).toContainText("AI wording is not working right now. These are your own words.");
    await expect(rows(page).nth(0)).toContainText("old backup: reuse?");
  });

  const SENT_STATES = [
    { id: "QIN-7", state: "pending", title: "Question seven?" },
    { id: "QIN-6", state: "held", title: "Question six?", decision_reason: "sensitive-upstream-hold" },
    { id: "QIN-5", state: "declined", title: "Is SHRINCS safe?", attribution: "anonymous", why: "I want to know.", targets: ["FND-000002"], decision_reason: "not-sensible", decision_note: "Name one property." },
    { id: "QIN-4", state: "declined", title: "Buy now", decision_reason: "spam" },
    { id: "QIN-3", state: "approved", title: "Question three?", published_ask_id: "ASK-000001", published_task_id: "TASK-000003", task_base_state: "done" },
    { id: "QIN-2", state: "approved", title: "Question two?", published_ask_id: "ASK-999999", published_task_id: "TASK-000002", task_base_state: "open", task_in_backlog: true },
    { id: "QIN-1", state: "approved", title: "Question one?", published_ask_id: "ASK-999998", published_task_id: "TASK-000001", task_base_state: "done" },
  ].map((q, i) => ({ attribution: "named", question: q.title, created_at: `2027-01-01T10:00:0${9 - i}Z`, ...q }));

  test("every state of a sent question, in words", async ({ page }) => {
    await signIn(page);
    await fakeApi(page, { me: TRUSTED, mine: SENT_STATES });
    await page.goto("/ask/");
    const row = (title: string) => sentRows(page).filter({ hasText: title });
    await expect(row("Question seven?")).toContainText("Waiting for approval");
    await expect(row("Question six?")).toContainText("It can still be approved. It may touch a security problem that is not fixed yet.");
    await expect(row("Is SHRINCS safe?")).toContainText("Not public. Too vague to check.");
    await expect(row("Is SHRINCS safe?")).toContainText("Reviewer: “Name one property.”");
    await expect(row("Buy now")).toContainText("Against the rules.");
    await expect(row("Buy now").getByRole("button")).toHaveCount(0);
    await expect(row("Question three?").getByRole("link", { name: "Read the answer" })).toHaveAttribute("href", "/findings/FND-000001/");
    await expect(row("Question two?")).toContainText("Waiting its turn");
    await expect(row("Question one?")).toContainText("No written answer is linked.");
    // A page that the site has not built yet is not linked.
    await expect(row("Question one?").getByRole("link")).toHaveCount(0);
  });

  test("“Edit and send again” brings back the name choice, the reason and the records, and keeps the draft", async ({ page }) => {
    await signIn(page);
    const fake = await fakeApi(page, { me: TRUSTED, mine: [...SENT_STATES] });
    await page.goto("/ask/");
    await box(page).fill("Is leaf 0 reused?");
    await page.getByRole("button", { name: /^Edit and send again/ }).click();
    await expect(rows(page)).toHaveCount(2);
    await expect(rows(page).nth(0)).toContainText("Is leaf 0 reused?");
    await expect(page.getByLabel("Anonymous")).toBeChecked();
    await page.getByLabel("Question 2").fill("Is the public key bound to the message?");
    await send(page).click();
    await expect(status(page)).toContainText("Sent 2 questions.");
    expect(fake.batches[0]).toMatchObject({
      attribution: "anonymous",
      questions: [{ question: "Is leaf 0 reused?" }, { title: "Is the public key bound to the message?", why: "I want to know.", targets: ["FND-000002"] }],
    });
  });

  test("the folds: what is stored, a token for an agent, and the running version", async ({ page, context }) => {
    await context.grantPermissions(["clipboard-read", "clipboard-write"]);
    await signIn(page);
    await fakeApi(page, { me: TRUSTED });
    await page.route("**/api/v1/me/stored-data", (route) => json(route, {
      person: { id: 10217, login: "Sjors", tier: "T2" }, active_sessions: [{}], signin_addresses_recorded: 0,
      question_intake_by_state: [{ state: "pending", attribution: "named", count: 2 }, { state: "held", attribution: "anonymous", count: 1 }],
    }));
    await page.route("**/api/v1/auth/ask-tokens", (route) => json(route, { access_token: "shr_ask_testScopedToken1234567890", access_expires_at: "2027-02-01T00:00:00Z" }));
    await page.goto("/ask/");
    await page.locator("[data-privacy-disclosure] summary").click();
    await expect(page.locator("[data-ask-source]")).toHaveAttribute("href", /\/tree\/f3ca5a4fbd\/rust-api\/src$/);
    await page.getByRole("button", { name: "Show what you store about me" }).click();
    await expect(page.locator("[data-ask-stored-rows]")).toContainText("Questions waiting3");
    await page.locator("#ask-agent summary").click();
    await expect(page.getByRole("button", { name: "Copy the ask line" })).toBeVisible();
    await expect(page.getByRole("button", { name: "Copy the token" })).toBeHidden();
    await page.getByRole("button", { name: "Create a token" }).click();
    await expect(page.locator("[data-ask-token-status]")).toHaveText("Copy it now. It is shown once. It ends on 2027-02-01.");
    await page.getByRole("button", { name: "Copy the token" }).click();
    expect(await page.evaluate(() => navigator.clipboard.readText())).toBe("shr_ask_testScopedToken1234567890");
  });

  // The route lists of a11y.spec.ts and overflow.spec.ts see the signed-out page only.
  const axe = readFileSync(createRequire(createRequire(import.meta.url).resolve("@axe-core/playwright")).resolve("axe-core/axe.min.js"), "utf8");
  for (const theme of ["dark", "light"] as const) {
    test(`signed in and in the list, ${theme}: no axe violations, no sideways scroll, 44px targets`, async ({ page }) => {
      await signIn(page);
      await page.addInitScript({ content: axe });
      await page.addInitScript((t) => localStorage.setItem("shrincs-theme", t), theme);
      await fakeApi(page, { me: { ...TRUSTED, login: LONG_LOGIN }, mine: SENT_STATES });
      const check = async (what: string) => {
        for (const width of [1280, 390, 320]) {
          await page.setViewportSize({ width, height: 800 });
          expect(await page.evaluate(() => document.documentElement.scrollWidth - window.innerWidth), `${what} at ${width}px`).toBeLessThanOrEqual(0);
        }
        const small = await page.evaluate(() => [...document.querySelectorAll("main :is(button, input:not([type=radio]), textarea, summary, .ask-names label)")]
          .filter((e) => e.checkVisibility({ visibilityProperty: true }) && e.getBoundingClientRect().height < 43.5)
          .map((e) => `${e.tagName} ${e.textContent}`));
        expect(small, what).toEqual([]);
        const found = await page.evaluate(async () => {
          const run = (window as unknown as { axe: { run: (o: unknown) => Promise<{ violations: { id: string; nodes: { html: string }[] }[] }> } }).axe.run;
          return (await run({ runOnly: { type: "tag", values: ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"] } })).violations.map((v) => `${v.id}: ${v.nodes[0]!.html}`);
        });
        expect(found, what).toEqual([]);
      };
      await page.goto("/ask/");
      await expect(sentRows(page)).toHaveCount(7);
      await page.getByLabel("Anonymous").check();
      await check("signed in");
      await page.locator("[data-privacy-disclosure] summary").click();
      await page.locator("#ask-agent summary").click();
      await check("with the folds open");
      await box(page).fill([...twenty.slice(0, 19), `Is ${"x".repeat(1100)} refused?`].join("\n"));
      await send(page).click();
      await page.getByRole("button", { name: "Edit question 2", exact: true }).click();
      await page.locator(".ask-edit summary").click();
      await check("the list");
    });
  }
});
