import { expect, test } from "@playwright/test";

test("Ask Studio signed-out view discloses auditable zero-permission GitHub login and scrubs invite hash", async ({
  page,
}, testInfo) => {
  await page.goto("/ask/?target=FND-000001#invite=shr_inv_secretInviteToken12345");
  if (testInfo.project.name !== "chromium-nojs") {
    // Invite token must be scrubbed from window.location.hash immediately when scripts run.
    expect(await page.evaluate(() => window.location.hash)).toBe("");
  }

  await expect(page.locator("[data-ask-signed-out]")).toBeVisible();
  await expect(page.locator("[data-ask-login]")).toHaveAttribute(
    "href",
    /\/auth\/github\/login\?intent=ask&return_to=/,
  );
  await expect(page.locator("[data-privacy-disclosure]")).toContainText("Zero GitHub permissions");
  await expect(page.locator("[data-privacy-disclosure]")).toContainText("No IP-to-account sign-in correlation");
  await expect(page.locator("[data-privacy-disclosure]")).toContainText("Cryptographic anonymous option");

  // Finding record page links directly into Ask Studio with pre-attached target.
  await page.goto("/findings/FND-000001/");
  await expect(page.locator("[data-ask-about-finding]")).toHaveAttribute("href", "/ask/?target=FND-000001");
});

test("Ask Studio unlocks batch scratchpad sharpening, anonymous submission, self-audit, and ask-only token for Bitcoin Core contributors", async ({
  page,
}, testInfo) => {
  test.skip(testInfo.project.name === "chromium-nojs", "Interactive Ask Studio flows require client scripts");
  let lastBatchPayload = null as { attribution?: string; questions?: unknown[] } | null;
  await page.context().addCookies([
    { name: "shrincs_csrf", value: "e2e-csrf-token", domain: "127.0.0.1", path: "/" },
  ]);

  await page.route("**/api/v1/status/live", async (route) => {
    await route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({ service: { release: "0123456789abcdef0123456789abcdef01234567" } }),
    });
  });

  await page.route("**/api/v1/questions/standing", async (route) => {
    await route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({
        maintainer: false,
        standing: {
          person_id: 10217,
          login: "Sjors",
          lane: "trusted",
          whitelisted: true,
          source: "bitcoin-contributor",
          contributor_repos: ["bitcoin/bitcoin", "bitcoin/bips"],
          bedrock_draft_enabled: true,
          ask_token_allowed: true,
          anonymous_allowed: true,
          drafts_per_day: 250,
          drafts_used_today: 1,
          submissions_per_day: 250,
          submissions_used_today: 0,
          review_priority: 100,
          published_task_priority: 95,
          published_task_slots: 3,
        },
      }),
    });
  });

  await page.route("**/api/v1/me/questions", async (route) => {
    await route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({
        questions: lastBatchPayload
          ? [
              {
                id: "QIN-000001",
                lane: "trusted",
                attribution: "anonymous",
                state: "pending",
                public: false,
                title: "Wallet backup restore stateful WOTS+ leaf counter fallback",
              },
            ]
          : [],
      }),
    });
  });

  await page.route("**/api/v1/questions/draft", async (route) => {
    await route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({
        stored: false,
        engine: "bedrock:global.amazon.ergo-1.0",
        existing_coverage_note: "FND-000001 covers basic counter persistence.",
        existing_answers: [
          {
            id: "FND-000001",
            kind: "finding",
            href: "/findings/FND-000001/",
            title: "Counter state persistence check",
          },
        ],
        drafts: [
          {
            title: "Wallet backup restore stateful WOTS+ leaf counter fallback",
            question: "Does restoring an older wallet backup reuse a stateful WOTS+ leaf, or fall back to stateless signing?",
            why: "Prevents WOTS+ one-time key reuse.",
            targets: ["FND-000001"],
            valid: true,
          },
          {
            title: "Batch witness verification control block parity check",
            question: "Does batch verification reject control blocks whose parity mismatches the tweaked key?",
            why: "Consensus verification parity.",
            targets: ["FND-000001"],
            valid: true,
          },
        ],
      }),
    });
  });

  await page.route("**/api/v1/questions/batch", async (route) => {
    lastBatchPayload = JSON.parse(route.request().postData() || "{}") as {
      attribution?: string;
      questions?: unknown[];
    };
    await route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({ count: 2, lane: "trusted", state: "pending-review", public: false, submitted: [] }),
    });
  });

  await page.route("**/api/v1/me/stored-data", async (route) => {
    await route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({ signin_addresses_recorded: 0, privacy_invariants: { github_oauth_token_persisted: false } }),
    });
  });

  await page.route("**/api/v1/auth/ask-tokens", async (route) => {
    await route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({
        status: "ok",
        channel: "ask-only",
        access_token: "shr_ask_testScopedToken1234567890",
      }),
    });
  });

  await page.goto("/ask/?target=FND-000001");
  await expect(page.locator("[data-ask-signed-in]")).toBeVisible();
  await expect(page.locator("[data-ask-who]")).toHaveText("@Sjors");
  await expect(page.locator("[data-ask-lane-badge]")).toContainText("Verified Bitcoin Core ecosystem contributor");
  await expect(page.locator("[data-target-chips]")).toContainText("FND-000001");

  // Paste multi-bullet scratchpad -> Hosted AI splits into 2 editable cards.
  await page.locator("[data-raw-notes]").fill("- backup restore leaf reuse?\n- batch verify parity?");
  await page.locator("[data-btn-sharpen]").click();
  await expect(page.locator("[data-existing-answers]")).toContainText("FND-000001");
  await expect(page.locator("[data-draft-cards] > li")).toHaveCount(2);
  await expect(page.locator("[data-submit-batch]")).toContainText("Queue all 2 questions");

  // Select Anonymous contributor and queue batch.
  await page.locator("input[name='ask-attribution'][value='anonymous']").check();
  await page.locator("[data-submit-batch]").click();
  expect(lastBatchPayload?.attribution).toBe("anonymous");
  const batchQuestions = Array.isArray(lastBatchPayload?.questions) ? lastBatchPayload.questions : [];
  expect(batchQuestions).toHaveLength(2);
  await expect(page.locator("[data-my-questions-list]")).toContainText("QIN-000001");
  await expect(page.locator("[data-my-questions-list]")).toContainText("Anonymous contributor");

  // Self-audit stored data & mint scoped ask-only token.
  await page.locator("[data-inspect-stored]").click();
  await expect(page.locator("[data-stored-json]")).toContainText('"signin_addresses_recorded": 0');
  await page.locator("[data-toggle-token-drawer]").click();
  await page.locator("[data-mint-ask-token]").click();
  await expect(page.locator("[data-ask-token-output]")).toContainText("shr_ask_testScopedToken1234567890");
});

test("Maintainer triage console supports 1-click batch sign-off of clean Priority Lane 1 questions", async ({
  page,
}, testInfo) => {
  test.skip(testInfo.project.name === "chromium-nojs", "Interactive triage console requires client scripts");
  let approvedDecisions: unknown[] = [];

  await page.route(/\/api\/v1\/admin\/questions\/intake/, async (route) => {
    if (route.request().method() === "POST") {
      const body = JSON.parse(route.request().postData() || "{}") as { decisions: unknown[] };
      approvedDecisions = body.decisions;
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({ results: [{ id: "QIN-000001", decision: "approved", ask_id: "ASK-000099", task: "TASK-900123" }], counts: {} }),
      });
      return;
    }
    await route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({
        counts: { pending_trusted: approvedDecisions.length ? 0 : 2, pending_community: 0, approved: approvedDecisions.length },
        items: approvedDecisions.length
          ? []
          : [
              {
                id: "QIN-000001",
                lane: "trusted",
                priority: 100,
                attribution: "anonymous",
                asker_login: "Anonymous contributor",
                asker_fingerprint: "a1b2c3d4e5f6",
                title_raw: "Wallet backup restore stateful WOTS+ leaf counter fallback",
                question_raw: "Does restoring an older backup reuse a leaf?",
                targets: ["FND-000001"],
                state: "pending",
                audit_state: "clean",
                audit: {
                  engine: "bedrock-panel",
                  checks: {
                    injection_or_steering: "pass",
                    mission_and_pin_scope: "pass",
                    compute_boundedness: "pass",
                    premise_neutrality: "pass",
                    upstream_embargo_sensitivity: "clear",
                    corpus_novelty: "novel",
                  },
                  reasoning: "Clean bounded invariant check.",
                },
              },
              {
                id: "QIN-000002",
                lane: "trusted",
                priority: 100,
                attribution: "anonymous",
                asker_login: "Anonymous contributor",
                asker_fingerprint: "b2c3d4e5f6a1",
                title_raw: "Deterministic-only unverified fallback item must not auto-select",
                question_raw: "Does fallback skip 1-click bulk clean selection?",
                targets: ["FND-000001"],
                state: "pending",
                audit_state: "clean",
                audit: {
                  engine: "deterministic-only",
                  checks: {
                    injection_or_steering: "pass",
                    mission_and_pin_scope: "pass",
                    compute_boundedness: "pass",
                    premise_neutrality: "pass",
                    upstream_embargo_sensitivity: "clear",
                    corpus_novelty: "novel",
                  },
                  reasoning: "Bedrock panel unavailable; requires manual review.",
                },
              },
            ],
      }),
    });
  });

  await page.goto("/questions/triage/");
  await expect(page.locator("[data-triage-list]")).toContainText("QIN-000001");
  await expect(page.locator("[data-triage-list]")).toContainText("Lane 1: Whitelisted/Core");
  await page.locator("[data-triage-select-clean]").click();
  await expect(page.locator("[data-triage-approve-selected]")).toHaveText("1-Click Approve Selected (1)");
  await page.locator("[data-triage-approve-selected]").click();
  await expect.poll(() => approvedDecisions).toEqual([{ id: "QIN-000001", decision: "approve" }]);
});
