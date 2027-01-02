import { expect, test } from "@playwright/test";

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
