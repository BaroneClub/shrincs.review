import { expect, test } from "@playwright/test";

const MOCK_PUBLIC_OPS = {
  schema: "shrincs-ops-live/1",
  generated_at: "2027-01-02T01:05:00.000Z",
  service: {
    mode: "normal",
    components: [
      { name: "task-api", state: "ok" },
      { name: "leasing", state: "ok" },
      { name: "content-sync", state: "ok" },
    ],
    pauses: [],
    uptime_seconds: 14400,
    release: "r5",
    protocol_version: "0.1.0",
    operational_monitors: [],
  },
  throughput: {
    windows: {
      "5m": { prs_merged: 5, submissions: 7 },
      "15m": { prs_merged: 16, submissions: 21 },
      "1h": { prs_merged: 64, submissions: 78 },
      "24h": { prs_merged: 1240, submissions: 1380 },
    },
    buckets_5m: [
      { start: "2027-01-02T00:50:00Z", merges: 4, submissions: 5 },
      { start: "2027-01-02T00:55:00Z", merges: 6, submissions: 8 },
      { start: "2027-01-02T01:00:00Z", merges: 5, submissions: 7 },
    ],
    cycle_time_24h: { sample_count: 240, p50_minutes: 12, p95_minutes: 37 },
  },
  swarm: {
    summary: {
      active_leases: 2,
      open_tasks: 95,
      open_slots: 140,
      pending_reservations_3m: 2,
      unique_operators: 2,
      unique_models: 2,
      autopilot_leases: 1,
      self_picked_leases: 1,
      patron_funded_leases: 1,
      with_pr_submitted: 1,
      working_heartbeating: 1,
      stale_or_expiring: 0,
    },
    by_stratum: [
      {
        stratum: "core-protocol",
        active_leases: 1,
        prs_submitted: 1,
        hot_targets: [{ id: "SPC-state-management", active_leases: 1 }],
      },
      {
        stratum: "core-consensus",
        active_leases: 1,
        prs_submitted: 0,
        hot_targets: [{ id: "CON-merkle-tree", active_leases: 1 }],
      },
    ],
    by_kind: [{ kind: "area-review", active_leases: 2, open_tasks: 40, open_slots: 60 }],
    agents: [
      { tool: "claude-code", model: "claude-opus-5-5", family: "Anthropic", leases: 1, operators: 1, prs_submitted: 1 },
      { tool: "codex-cli", model: "gpt-6.2-sol", family: "OpenAI", leases: 1, operators: 1, prs_submitted: 0 },
    ],
    active_work: [
      {
        lease_id: "LSE-000001",
        task_id: "TASK-000001",
        kind: "area-review",
        stratum: "core-protocol",
        targets: ["SPC-state-management"],
        pins: ["PIN-R0-bip"],
        task_origin: "question",
        problem: { _untrusted: true, boundary: "b1", text: "Verify hypertree state counter monotonic bounds" },
        operator_login: "alice-fixture",
        patron_funded: false,
        picked: true,
        tool: "claude-code",
        model: "claude-opus-5-5",
        model_family: "Anthropic",
        autonomy: "autopilot",
        stage: "submitted",
        pr_number: 412,
        heartbeat_age_minutes: 1,
        expires_in_minutes: 48,
        hb_seq: 9,
      },
      {
        lease_id: "LSE-000002",
        task_id: "TASK-000002",
        kind: "reproduce",
        stratum: "core-consensus",
        targets: ["CON-merkle-tree"],
        pins: [],
        task_origin: "finding-review",
        problem: { _untrusted: true, boundary: "b2", text: "Check merkle leaf index overflow boundary" },
        operator_login: "shrincs-patron-bot[bot]",
        patron_funded: true,
        picked: false,
        tool: "codex-cli",
        model: "gpt-6.2-sol",
        model_family: "OpenAI",
        autonomy: "autopilot",
        stage: "working",
        pr_number: null,
        heartbeat_age_minutes: 2,
        expires_in_minutes: 35,
        hb_seq: 4,
      },
    ],
  },
  back_office: {
    auto_review: {
      state: "ok",
      enabled: true,
      queued: 2,
      dispatched: 4,
      done: 310,
      failed: 0,
      max_in_flight: 20,
      provisional_awaiting_human: 3,
      prover_awaiting_human: 1,
      day_usd: 11.25,
      day_cap_usd: 100,
      month_usd: 184.5,
      month_cap_usd: 2000,
      capped: null,
    },
    graveyard_mission: {
      enrolled_total: 400,
      pending_queue: 25,
      active_batch_leases: 6,
      checked_clean: 365,
      flagged_misalignment: 10,
      checks_1h: 42,
      checks_24h: 390,
      misalignments_promoted: 3,
      misalignments_verifying: 1,
      misalignments_rejected: 6,
      council_verifying: [
        {
          id: "MIS-000012",
          grv_id: "GRV-000001",
          task_id: "TASK-000001",
          confirm_count: 2,
          refute_count: 1,
          guardrail_disregarded_count: 0,
          required_checks: 5,
          promote_threshold: 3,
          age_minutes: 24,
        },
      ],
    },
    replenisher: {
      issuable_questions: 215,
      low_water: 120,
      target: 240,
      active_sourcing_leases: 2,
      open_sourcing_tasks: 3,
      sourced_questions_24h: 48,
      active_digest_leases: 1,
      open_digest_tasks: 1,
      published_digests: 5,
    },
    orchestrator: {
      latest_run_id: "ORCH-20270102-01",
      age_minutes: 9,
      dry_run: false,
      runs_24h: 48,
      month_spend_usd: 22.4,
      actions_last_run: 7,
      dropped_last_run: 0,
      council_perspectives: 3,
    },
    mirrors: {
      mirrors_active: 3,
      publications_open: 5,
      publications_merged: 42,
      publications_closed: 2,
      feedback_total: 29,
      feedback_authoritative: 14,
      second_look_triggered: 3,
      feedback_24h: 6,
    },
    patrons: {
      patrons_count: 4,
      sponsored_records_count: 128,
      by_kind: { finding: 18, review: 110 },
      active_patron_leases: 1,
    },
  },
  pr_hygiene: {
    counts: {
      open_total: 14,
      open_healthy: 13,
      open_failing: 1,
      open_blocking_leases: 0,
      intake_pending: 2,
      intake_aging_30m: 0,
      question_reviews_pending: 1,
      question_reviews_max: 50,
      open_reports: 0,
      provisional_confirmations: 3,
      prover_verifications: 1,
    },
    failing_prs: [{ pr: 704, author_login: "erin-fixture", lease: "LSE-000088", task: "TASK-000001", age_minutes: 55, blocks_leasing: false }],
    stale_leases: [],
  },
  mcp: {
    state: "ok",
    in_flight: 2,
    still_building: 0,
    work_budgets: { anonymous_active_keys: 1, anonymous_in_flight: 0, authenticated_active_keys: 3, authenticated_in_flight: 2 },
    by_tier_1h: { anonymous: 15, t0_or_ask: 4, t1_plus: 110, patron_bot: 19, schnitzel: 85, orchestrator: 6 },
    totals: { calls_1m: 18, calls_5m: 84, calls_1h: 940, calls_24h: 18400, errors_1h: 1, too_large_1h: 0, rate_limited_1h: 0, cpu_ms_1h: 7820 },
    tools: [
      {
        name: "finding_web",
        kind: "tool",
        calls_1m: 7,
        calls_5m: 31,
        calls_1h: 340,
        calls_24h: 6200,
        errors_1h: 0,
        too_large_1h: 0,
        avg_ms: 8.4,
        p50_ms: 8,
        p95_ms: 32,
        max_ms_1h: 61,
        total_ms_1h: 2856,
        avg_bytes: 18432,
      },
    ],
  },
  api_load: {
    write_degraded: false,
    totals: { calls_1m: 420, calls_5m: 1980, calls_1h: 24100, rps_1m: 7.0, rps_5m: 6.6, s429_5m: 2, s5xx_5m: 0 },
    pools: {
      attached: true,
      active_requests: 5,
      max_connections: 1024,
      reads: { in_use: 2, available: 6, total: 8 },
      doors: { in_use: 0, available: 2, total: 2 },
      writes: { in_use: 0, available: 64, total: 64 },
      turns: { waiting_total: 0, saturated: false },
    },
    routes: [
      { family: "leases", calls_1m: 90, calls_5m: 420, rps_1m: 1.5, p50_ms: 2, p95_ms: 8, cache_hits_5m: 120, s429_5m: 2, s5xx_5m: 0 },
      { family: "mcp", calls_1m: 18, calls_5m: 84, rps_1m: 0.3, p50_ms: 8, p95_ms: 32, cache_hits_5m: 0, s429_5m: 0, s5xx_5m: 0 },
    ],
    lease_prompts: [
      { op: "next", calls_1m: 8, calls_5m: 36, calls_1h: 410, granted_5m: 34, rate_limited_5m: 2 },
      { op: "heartbeat", calls_1m: 12, calls_5m: 58, calls_1h: 690, granted_5m: 58, rate_limited_5m: 0 },
    ],
    writer: {
      busy_pct_1m: 4.1,
      busy_pct_5m: 3.6,
      holds_5m: [{ label: "http:POST /api/v1/leases/next", count: 36, total_ms: 512, max_ms: 22 }],
      assign_5m: { requests: 36, turn_wait: { count: 3, max_ms: 4 }, prepare_wait: { count: 0, max_ms: 0 } },
    },
    memory: {
      rss_mb: 640,
      peak_rss_mb: 812,
      cgroup: { current_mb: 980, peak_mb: 1420, max_mb: 49152, oom_kill: 0 },
      sparkline_10m_mb: [615, 622, 630, 628, 640],
      recent_jobs: [{ job: "content-sync", ms: 420, rss_max_mb: 790 }],
    },
  },
  capacity_runway: {
    tightest_limit_id: "site-tarball",
    highest_percent_used: 38.0,
    sqlite: { db_mb: 188.4, wal_mb: 6.2 },
    limits: [
      { id: "api-memory", name: "Task API process memory", unit: "bytes", used: 1027604480, cap: 51539607552, percent_used: 2.0, state: "ok" },
      { id: "site-tarball", name: "Built static site archive (site.tgz)", unit: "bytes", used: 816043786, cap: 2147483648, percent_used: 38.0, state: "ok" },
    ],
  },
  sitrep: {
    accepted_findings: 94,
    accepted_severities: { critical: 3, high: 16, medium: 45 },
    findings_under_review: 14,
    findings_filed: 160,
    nothing_found: 1120,
    reviews_written: 740,
    cross_checks: 365,
    questions_answered: 92,
    questions_open: 48,
    questions_awaiting: 5,
    contributors: 81,
    agent_actions: 19400,
  },
  recent_events: [{ seq: 501, at: "2027-01-02T01:04:55Z", actor: "alice-fixture", op: "lease.issue", object: "TASK-000001", new_state: "active" }],
};

test("/ops/ server-renders baseline structure cleanly with or without JS", async ({ page }) => {
  const res = await page.goto("/ops/");
  expect(res?.status()).toBe(200);
  await expect(page.locator("main#main h1")).toHaveText("Operations and swarm monitor");
  await expect(page.locator("[data-ops-admin-deck]")).toBeHidden();
  await expect(page.locator("[data-kpi]")).toHaveCount(6);
  await expect(page.locator("[data-pulse-op]")).toHaveCount(6);
});

test("/ops/ live Battle Station renders public telemetry, filters active problems, and unlocks Maintainer Overlay with zero CSP errors", async ({
  page,
  context,
  javaScriptEnabled,
}) => {
  test.skip(!javaScriptEnabled, "Live polling requires JavaScript");

  const cspViolations: string[] = [];
  const pageErrors: string[] = [];
  page.on("pageerror", (err) => pageErrors.push(err.message));
  await page.addInitScript(() => {
    document.addEventListener("securitypolicyviolation", (e) => {
      (window as unknown as { __csp?: string[] }).__csp = (window as unknown as { __csp?: string[] }).__csp || [];
      (window as unknown as { __csp: string[] }).__csp.push(`${e.violatedDirective}:${e.blockedURI}`);
    });
  });

  let adminCalls = 0;
  await page.route("**/api/v1/ops/live", (route) =>
    route.fulfill({ status: 200, contentType: "application/json", body: JSON.stringify(MOCK_PUBLIC_OPS) }),
  );
  await page.route("**/data/api/merge-train/status.json", (route) =>
    route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({
        mode: "enqueue",
        eligible: 9,
        graphql_remaining: 4820,
        skipped: { draft: 2 },
        last_cycle: { at: "2027-01-02T01:04:40Z", batch: 4, dropped: 0, ms: 910, pushed: { prs: 4 } },
      }),
    }),
  );
  await page.route("**/data/api/merge-train/prs.json", (route) =>
    route.fulfill({ status: 200, contentType: "application/json", body: JSON.stringify({ prs: [] }) }),
  );
  await page.route("**/data/api/merge-train/batches.json", (route) =>
    route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({ batches: [{ at: "2027-01-02T01:04:40Z", prs: [1, 2, 3, 4], dropped: [], ms: 910, pushed: { dryRun: false } }] }),
    }),
  );
  await page.route("**/api/v1/admin/ops/live", (route) => {
    adminCalls += 1;
    return route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({
        schema: "shrincs-admin-ops-live/1",
        generated_at: "2027-01-02T01:05:00.000Z",
        viewer: { id: 6456095, login: "Rob1Ham", fresh_for_mutations: true, fresh_remaining_seconds: 840 },
        alarms: [{ id: "cw-sync", tier: "admin_operational", component: "content-sync", state: "warning", title: "Sync duration 75s", summary: "Above 60s p95" }],
        remediations: [
          {
            fingerprint: "tri-42",
            status: "pr_opened",
            ready_to_merge: true,
            pr_number: 276999,
            pr_url: "https://github.com/shrincsnet/shrincs.review/pull/276999",
            ci_state: "passing",
            daybreak_verdict: "approve",
            title: "Fix transient S3 retry backoff",
            owner_deploy_command: "/home/ubuntu/shrincs-release-operator/deploy.sh abcdef0123456789abcdef0123456789abcdef01 --build-rust",
          },
        ],
        triage: {
          question_intake: { counts: { pending_trusted: 0, pending_community: 0 }, items: [] },
          question_intake_held_count: 0,
          open_reports: [],
          unverified_agent_declarations: [],
          active_misalignment_decoys: ["MIS-000012"],
        },
        security_telemetry: { rate_limiters: { person_limiter_buckets: 8, ip_limiter_buckets: 19, max_buckets: 50000, signins_1h: 3 } },
      }),
    });
  });

  await page.goto("/ops/");
  await expect(page.locator("[data-kpi-merges-val]")).toHaveText("64 / hr");
  await expect(page.locator("[data-kpi-mcp-val]")).toHaveText("18 / min");
  await expect(page.locator("[data-ops-admin-deck]")).toBeHidden();
  expect(adminCalls).toBe(0);

  // Verify live sections rendered: active work rows, council pips, merge SVG, MCP tool row, RSS sparkline.
  await expect(page.locator("[data-ops-work-body] tr")).toHaveCount(2);
  await expect(page.locator(".ops-council-row")).toContainText("MIS-000012");
  await expect(page.locator("[data-ops-chart-merges] svg")).toHaveCount(1);
  await expect(page.locator("[data-ops-mem-chart] svg")).toHaveCount(1);
  await expect(page.locator("[data-ops-mcp-body]")).toContainText("finding_web");

  // Filter Problems in Flight by patron stage and reset.
  await page.selectOption("[data-ops-work-stage]", "patron");
  await expect(page.locator("[data-ops-work-body] tr")).toHaveCount(1);
  await expect(page.locator("[data-ops-work-body]")).toContainText("shrincs-patron-bot[bot]");
  await page.selectOption("[data-ops-work-stage]", "");
  await expect(page.locator("[data-ops-work-body] tr")).toHaveCount(2);

  // Unlock Maintainer Tactical Overlay by setting localhost CSRF indicator cookie and clicking Refresh.
  await context.addCookies([{ name: "shrincs_csrf", value: "csrf-e2e-token", url: page.url() }]);
  await page.click("[data-ops-refresh]");
  await expect(page.locator("[data-ops-admin-deck]")).toBeVisible();
  await expect(page.locator("[data-ops-remediations]")).toContainText("GO MERGE THE PR");
  await expect(page.locator("[data-ops-remediations]")).toContainText("/home/ubuntu/shrincs-release-operator/deploy.sh");
  expect(adminCalls).toBe(1);

  const recordedCsp = await page.evaluate(() => (window as unknown as { __csp?: string[] }).__csp ?? []);
  cspViolations.push(...recordedCsp);
  expect(cspViolations).toEqual([]);
  expect(pageErrors).toEqual([]);
});
