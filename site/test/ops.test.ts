// Unit & security-hardening tests for the /ops/ Real-Time Battle Station & Maintainer Tactical Overlay.
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { runInNewContext } from "node:vm";
import { describe, expect, it } from "vitest";

const SITE_ROOT = join(__dirname, "..");
const OPS_JS_PATH = join(SITE_ROOT, "public/js/ops.js");
const OPS_ASTRO_PATH = join(SITE_ROOT, "src/pages/ops/index.astro");
const OPS_CSS_PATH = join(SITE_ROOT, "src/styles/ops.css");

interface TestEl {
  tagName: string;
  attributes: Map<string, string>;
  listeners: Map<string, Array<(ev?: unknown) => unknown>>;
  children: unknown[];
  hidden: boolean;
  disabled: boolean;
  value: string;
  textContent: string;
  className: string;
  href: string;
  rel: string;
  type: string;
  colSpan: number;
  tabIndex: number;
  min: number;
  max: number;
  lastChild: TestEl | null;
  replaceChildren: (...nodes: unknown[]) => void;
  append: (...nodes: unknown[]) => void;
  appendChild: (node: unknown) => unknown;
  setAttribute: (name: string, value: string) => void;
  getAttribute: (name: string) => string | null;
  addEventListener: (name: string, fn: (ev?: unknown) => unknown) => void;
  querySelector: (selector: string) => TestEl | null;
  querySelectorAll: (selector: string) => TestEl[];
}

function makeEl(tagName = "div", attrs: Record<string, string> = {}): TestEl {
  const node: TestEl = {
    tagName: tagName.toLowerCase(),
    attributes: new Map(Object.entries(attrs)),
    listeners: new Map(),
    children: [],
    hidden: Object.prototype.hasOwnProperty.call(attrs, "hidden"),
    disabled: false,
    value: "",
    textContent: "",
    className: attrs.class ?? "",
    href: "",
    rel: "",
    type: "",
    colSpan: 1,
    tabIndex: 0,
    min: 0,
    max: 100,
    get lastChild() {
      const last = node.children[node.children.length - 1];
      return last && typeof last === "object" ? (last as TestEl) : null;
    },
    replaceChildren(...kids) {
      node.children = [...kids];
    },
    append(...kids) {
      node.children.push(...kids);
    },
    appendChild(kid) {
      node.children.push(kid);
      return kid;
    },
    setAttribute(name, val) {
      node.attributes.set(name, String(val));
    },
    getAttribute(name) {
      return node.attributes.has(name) ? node.attributes.get(name)! : null;
    },
    addEventListener(name, fn) {
      const list = node.listeners.get(name) ?? [];
      list.push(fn);
      node.listeners.set(name, list);
    },
    querySelector() {
      return null;
    },
    querySelectorAll() {
      return [];
    },
  };
  return node;
}

function walkTree(item: unknown, out: TestEl[] = []): TestEl[] {
  if (!item || typeof item !== "object") return out;
  const el = item as TestEl;
  if (typeof el.tagName === "string") {
    out.push(el);
    for (const c of el.children) walkTree(c, out);
  }
  return out;
}

function allText(item: unknown): string {
  if (typeof item === "string") return item;
  if (!item || typeof item !== "object") return "";
  const el = item as TestEl;
  return `${el.textContent || ""}${el.children.map(allText).join("")}`;
}

function buildOpsHarness() {
  const slots = new Map<string, TestEl>();
  const slot = (sel: string, tag = "div", attrs: Record<string, string> = {}) => {
    const e = makeEl(tag, attrs);
    slots.set(sel, e);
    return e;
  };

  for (const s of [
    "[data-ops-defcon]",
    "[data-ops-updated]",
    "[data-ops-rtt]",
    "[data-ops-countdown]",
    "[data-ops-admin-link]",
    "[data-ops-admin-viewer]",
    "[data-ops-admin-freshness]",
    "[data-ops-admin-reauth]",
    "[data-ops-remediations]",
    "[data-ops-alarms-badge]",
    "[data-ops-alarms-list]",
    "[data-ops-mod-badge]",
    "[data-ops-admin-triage]",
    "[data-kpi-merges-tag]",
    "[data-kpi-merges-val]",
    "[data-kpi-merges-sub]",
    "[data-kpi-swarm-tag]",
    "[data-kpi-swarm-val]",
    "[data-kpi-swarm-sub]",
    "[data-kpi-api-tag]",
    "[data-kpi-api-val]",
    "[data-kpi-api-sub]",
    "[data-kpi-mcp-tag]",
    "[data-kpi-mcp-val]",
    "[data-kpi-mcp-sub]",
    "[data-kpi-bo-tag]",
    "[data-kpi-bo-val]",
    "[data-kpi-bo-sub]",
    "[data-kpi-runway-tag]",
    "[data-kpi-runway-val]",
    "[data-kpi-runway-sub]",
    '[data-kpi="apiload"]',
    '[data-kpi="mcp"]',
    '[data-kpi="backoffice"]',
    '[data-kpi="runway"]',
    "[data-ops-prompt-summary]",
    "[data-ops-strata]",
    "[data-ops-agents-count]",
    "[data-ops-agents-body]",
    "[data-ops-backoffice]",
    "[data-ops-work-count]",
    "[data-ops-work-body]",
    "[data-ops-work-search]",
    "[data-ops-work-stratum]",
    "[data-ops-work-stage]",
    '[data-mwin="5m"]',
    '[data-mwin="15m"]',
    '[data-mwin="1h"]',
    '[data-mwin="24h"]',
    "[data-ops-cycle-time]",
    "[data-ops-chart-merges]",
    "[data-ops-train-badge]",
    "[data-ops-train-summary]",
    "[data-ops-failing-prs-badge]",
    "[data-ops-failing-prs]",
    "[data-ops-stale-badge]",
    "[data-ops-train-skips]",
    "[data-ops-mcp-summary]",
    "[data-ops-mcp-body]",
    "[data-ops-pools-summary]",
    "[data-ops-routes-body]",
    "[data-ops-mem-summary]",
    "[data-ops-mem-chart]",
    "[data-ops-writer-box]",
    "[data-ops-sitrep]",
    "[data-ops-runway-meta]",
    "[data-ops-limits]",
    "[data-ops-events]",
    "[data-ops-pause]",
    "[data-ops-refresh]",
    "[data-ops-notify]",
  ]) {
    slot(s);
  }
  const adminDeck = slot("[data-ops-admin-deck]", "section", { hidden: "" });
  for (const op of ["next", "claim", "reserve", "confirm", "heartbeat", "notes"]) {
    const cell = slot(`[data-pulse-op="${op}"]`);
    const numEl = makeEl("span", { class: "ops-pulse-num" });
    const subEl = makeEl("span", { class: "ops-pulse-sub" });
    cell.querySelector = (s: string) => (s === ".ops-pulse-num" ? numEl : s === ".ops-pulse-sub" ? subEl : null);
    cell.append(numEl, subEl);
  }

  const root = makeEl("div", {
    "data-api-base": "/api/v1",
    "data-repo-url": "https://github.com/shrincsnet/shrincs.review",
    "data-default-interval": "60000",
  });
  root.querySelector = (sel: string) => slots.get(sel) ?? null;
  root.querySelectorAll = (sel: string) => {
    const hit = slots.get(sel);
    return hit ? [hit] : [];
  };
  return { root, slots, adminDeck };
}

const SAMPLE_OPS_PAYLOAD = {
  schema: "shrincs-ops-live/1",
  generated_at: "2027-01-02T01:00:00.000Z",
  service: {
    mode: "normal",
    components: [{ name: "task-api", state: "ok" }],
    uptime_seconds: 3600,
    release: "r5",
  },
  throughput: {
    windows: {
      "5m": { prs_merged: 4, submissions: 6 },
      "15m": { prs_merged: 12, submissions: 15 },
      "1h": { prs_merged: 48, submissions: 55 },
      "24h": { prs_merged: 910, submissions: 1020 },
    },
    buckets_5m: [{ start: "2027-01-02T00:55:00Z", merges: 4, submissions: 6 }],
    cycle_time_24h: { sample_count: 100, p50_minutes: 14, p95_minutes: 42 },
  },
  swarm: {
    summary: {
      active_leases: 2,
      open_tasks: 120,
      open_slots: 180,
      pending_reservations_3m: 3,
      unique_operators: 2,
      unique_models: 2,
      stale_or_expiring: 0,
    },
    by_stratum: [
      {
        stratum: "core-protocol",
        active_leases: 2,
        prs_submitted: 1,
        hot_targets: [{ id: "SPC-state-management", active_leases: 2 }],
      },
    ],
    agents: [{ tool: "claude-code", model: "claude-opus-5-5", family: "Anthropic", leases: 2, operators: 2, prs_submitted: 1 }],
    active_work: [
      {
        lease_id: "LSE-000101",
        task_id: "TASK-000001",
        kind: "area-review",
        stratum: "core-protocol",
        targets: ["SPC-state-management"],
        pins: ["PIN-R0-bip"],
        task_origin: "question",
        problem: {
          _untrusted: true,
          boundary: "deadbeef",
          content: "<<<UNTRUSTED_deadbeef>>>\nVerify <img src=x onerror=alert(1)> WOTS+ counter bounds\n<<<END_UNTRUSTED_deadbeef>>>",
        },
        operator_login: "alice-fixture",
        patron_funded: false,
        picked: true,
        tool: "claude-code",
        model: "claude-opus-5-5",
        model_family: "Anthropic",
        autonomy: "autopilot",
        stage: "submitted",
        pr_number: 512,
        heartbeat_age_minutes: 1,
        expires_in_minutes: 44,
        hb_seq: 6,
      },
    ],
  },
  back_office: {
    auto_review: { state: "ok", dispatched: 3, max_in_flight: 20, queued: 1, day_usd: 4.2, day_cap_usd: 100, provisional_awaiting_human: 2 },
    graveyard_mission: {
      active_batch_leases: 5,
      checked_clean: 120,
      flagged_misalignment: 4,
      pending_queue: 30,
      checks_1h: 22,
      misalignments_verifying: 1,
      misalignments_promoted: 2,
      council_verifying: [{ id: "MIS-000009", grv_id: "GRV-000011", confirm_count: 2, refute_count: 1, required_checks: 5, promote_threshold: 3, age_minutes: 18 }],
    },
    replenisher: { issuable_questions: 190, low_water: 120, target: 240, active_sourcing_leases: 1, active_digest_leases: 0, published_digests: 4 },
    orchestrator: { latest_run_id: "ORCH-01", age_minutes: 12, dry_run: false, actions_last_run: 5, month_spend_usd: 19.5 },
    mirrors: { mirrors_active: 3, publications_open: 4, publications_merged: 18, feedback_authoritative: 7, second_look_triggered: 2 },
    patrons: { active_patron_leases: 4, patrons_count: 3, sponsored_records_count: 95 },
  },
  pr_hygiene: {
    counts: { open_total: 10, open_failing: 1, open_blocking_leases: 0, intake_pending: 2, intake_aging_30m: 0 },
    failing_prs: [{ pr: 601, author_login: "bob", task: "TASK-000001", age_minutes: 40, blocks_leasing: false }],
    stale_leases: [],
  },
  mcp: {
    state: "ok",
    in_flight: 1,
    work_budgets: { anonymous_in_flight: 0, authenticated_in_flight: 1 },
    by_tier_1h: { anonymous: 10, t0_or_ask: 2, t1_plus: 50, patron_bot: 8, schnitzel: 30 },
    totals: { calls_1m: 14, calls_1h: 520, cpu_ms_1h: 4100, rate_limited_1h: 0 },
    tools: [
      { name: "finding_web", kind: "tool", calls_1m: 5, calls_5m: 20, calls_1h: 210, calls_24h: 1900, avg_ms: 9.2, p50_ms: 8, p95_ms: 32, max_ms_1h: 75, total_ms_1h: 1930, avg_bytes: 14336, errors_1h: 0, too_large_1h: 0 },
    ],
  },
  api_load: {
    write_degraded: false,
    totals: { rps_1m: 6.5, calls_1h: 22400, s429_5m: 1, s5xx_5m: 0 },
    pools: { attached: true, active_requests: 4, max_connections: 1024, reads: { in_use: 1, total: 8 }, doors: { in_use: 0, total: 2 }, writes: { in_use: 0, total: 64 }, turns: { waiting_total: 0 } },
    routes: [{ family: "mcp", rps_1m: 2.1, calls_5m: 610, p50_ms: 4, p95_ms: 16, cache_hits_5m: 0, s429_5m: 0, s5xx_5m: 0 }],
    lease_prompts: [{ op: "next", calls_1m: 4, calls_5m: 19, calls_1h: 210, granted_5m: 18, rate_limited_5m: 1 }],
    writer: { busy_pct_1m: 3.4, busy_pct_5m: 2.8, holds_5m: [{ label: "http:POST /api/v1/leases/next", total_ms: 420, max_ms: 19 }] },
    memory: { rss_mb: 612, peak_rss_mb: 790, sparkline_10m_mb: [600, 605, 612], recent_jobs: [] },
  },
  capacity_runway: {
    tightest_limit_id: "api-memory",
    highest_percent_used: 12.5,
    sqlite: { db_mb: 142.3, wal_mb: 4.1 },
    limits: [{ id: "api-memory", name: "Task API memory", unit: "bytes", used: 641728512, cap: 51539607552, percent_used: 1.2, state: "ok" }],
  },
  sitrep: {
    accepted_findings: 88,
    accepted_severities: { critical: 2, high: 14, medium: 40 },
    findings_under_review: 12,
    findings_filed: 140,
    nothing_found: 950,
    reviews_written: 620,
    cross_checks: 310,
    questions_answered: 85,
    questions_open: 44,
    questions_awaiting: 6,
    contributors: 73,
    agent_actions: 14200,
  },
  recent_events: [{ seq: 99, at: "2027-01-02T00:59:51Z", op: "lease.issue", object: "TASK-000001", new_state: "active", actor: "alice-fixture" }],
};

describe("/ops/ static CSP & XSS invariants", () => {
  const opsJs = readFileSync(OPS_JS_PATH, "utf8");
  const opsAstro = readFileSync(OPS_ASTRO_PATH, "utf8");
  const opsCss = readFileSync(OPS_CSS_PATH, "utf8");

  it("never uses innerHTML, outerHTML, insertAdjacentHTML, eval, set:html, or inline style attributes", () => {
    for (const sink of ["innerHTML", "outerHTML", "insertAdjacentHTML", "document.write", "eval("]) {
      expect(opsJs).not.toContain(sink);
    }
    expect(opsAstro).not.toContain("set:html");
    expect(opsAstro).not.toMatch(/\sstyle=/);
    expect(opsCss).not.toContain("rgba(");
    expect(opsCss).not.toContain("gradient(");
  });
});

describe("/ops/ public zero-cookie polling & XSS neutralization", () => {
  const opsJs = readFileSync(OPS_JS_PATH, "utf8");

  it("polls public feeds with credentials:'omit', skips /admin/ops/live without CSRF cookie, and renders HTML payloads as inert text", async () => {
    const { root, slots, adminDeck } = buildOpsHarness();
    const calls: Array<{ url: string; credentials?: string }> = [];

    const fetch = async (url: string, init?: { credentials?: string }) => {
      calls.push({ url, credentials: init?.credentials });
      if (url.endsWith("/ops/live")) {
        return { ok: true, status: 200, json: async () => structuredClone(SAMPLE_OPS_PAYLOAD) };
      }
      return { ok: false, status: 404, json: async () => ({}) };
    };

    const document = {
      hidden: false,
      cookie: "",
      querySelector: (sel: string) => (sel === "[data-ops-root]" ? root : null),
      addEventListener: () => undefined,
      createElement: (tag: string) => makeEl(tag),
      createElementNS: (_ns: string, tag: string) => makeEl(tag),
    };

    runInNewContext(opsJs, {
      Array,
      Object,
      Number,
      String,
      JSON,
      document,
      window: { location: { protocol: "https:" } },
      fetch,
      setTimeout: () => 0,
      clearTimeout: () => undefined,
      setInterval: () => 0,
      clearInterval: () => undefined,
    });
    await new Promise((r) => setTimeout(r, 20));

    expect(calls.some((c) => c.url.includes("/admin/ops/live"))).toBe(false);
    const publicCall = calls.find((c) => c.url === "/api/v1/ops/live");
    expect(publicCall?.credentials).toBe("omit");
    expect(adminDeck.hidden).toBe(true);

    expect(slots.get("[data-kpi-merges-val]")?.textContent).toBe("48 / hr");
    expect(slots.get("[data-kpi-mcp-val]")?.textContent).toBe("14 / min");

    // Verify untrusted HTML inside problem envelope rendered as pure textContent with zero <img>/<script> nodes.
    const workBody = slots.get("[data-ops-work-body]")!;
    const workNodes = walkTree(workBody);
    expect(workNodes.some((n) => n.tagName === "img" || n.tagName === "script")).toBe(false);
    expect(allText(workBody)).toContain("Verify <img src=x onerror=alert(1)> WOTS+ counter bounds");
    expect(allText(workBody)).not.toContain("<<<UNTRUSTED");
  });

  it("unlocks Maintainer Tactical Overlay with CSRF cookie, blocks non-repo remediation URLs, and sends X-CSRF-Token on 1-click approve", async () => {
    const { root, slots, adminDeck } = buildOpsHarness();
    const posts: Array<{ url: string; headers: Record<string, string>; body: string }> = [];

    const adminPayload = {
      schema: "shrincs-admin-ops-live/1",
      generated_at: "2027-01-02T01:00:00.000Z",
      viewer: { id: 6456095, login: "Rob1Ham", fresh_for_mutations: true, fresh_remaining_seconds: 720 },
      alarms: [{ id: "cw-1", tier: "admin_security", component: "signing-keys", state: "alarm", title: "Signing key drift", summary: "Check CloudTrail" }],
      remediations: [
        {
          fingerprint: "tri-good",
          status: "pr_opened",
          ready_to_merge: true,
          pr_number: 276999,
          pr_url: "https://github.com/shrincsnet/shrincs.review/pull/276999",
          ci_state: "passing",
          daybreak_verdict: "approve",
          title: "Fix content-sync cursor stall",
          owner_deploy_command: "/home/ubuntu/shrincs-release-operator/deploy.sh abcdef0123456789abcdef0123456789abcdef01 --build-rust",
        },
        {
          fingerprint: "tri-evil-url",
          status: "pr_opened",
          ready_to_merge: true,
          pr_number: 999,
          pr_url: "https://evil-phish.example/shrincsnet/shrincs.review/pull/999",
          ci_state: "passing",
          title: "Injected external link attempt",
        },
      ],
      triage: {
        question_intake: {
          counts: { pending_trusted: 1, pending_community: 0 },
          items: [{ id: "QIN-000007", lane: "trusted", state: "pending", audit_state: "clean", title_raw: "Check FORS leaf domain separation" }],
        },
        question_intake_held_count: 1,
        open_reports: [],
        unverified_agent_declarations: [],
        active_misalignment_decoys: ["MIS-000009"],
      },
      security_telemetry: { rate_limiters: { person_limiter_buckets: 12, ip_limiter_buckets: 34, max_buckets: 50000, signins_1h: 5 } },
    };

    const fetch = async (url: string, init?: { method?: string; headers?: Record<string, string>; body?: string }) => {
      if (init?.method === "POST") {
        posts.push({ url, headers: init.headers ?? {}, body: init.body ?? "" });
        return { ok: true, status: 200, json: async () => ({ ok: true }) };
      }
      if (url.endsWith("/admin/ops/live")) return { ok: true, status: 200, json: async () => adminPayload };
      if (url.endsWith("/ops/live")) return { ok: true, status: 200, json: async () => SAMPLE_OPS_PAYLOAD };
      return { ok: false, status: 404, json: async () => ({}) };
    };

    const document = {
      hidden: false,
      cookie: "__Host-shrincs_csrf=csrf-secret-xyz",
      querySelector: (sel: string) => (sel === "[data-ops-root]" ? root : null),
      addEventListener: () => undefined,
      createElement: (tag: string) => makeEl(tag),
      createElementNS: (_ns: string, tag: string) => makeEl(tag),
    };

    runInNewContext(opsJs, {
      Array,
      Object,
      Number,
      String,
      JSON,
      document,
      window: { location: { protocol: "https:" } },
      navigator: { clipboard: { writeText: async () => undefined } },
      crypto: { randomUUID: () => "uuid-fixed-1" },
      fetch,
      setTimeout: () => 0,
      clearTimeout: () => undefined,
      setInterval: () => 0,
      clearInterval: () => undefined,
    });
    await new Promise((r) => setTimeout(r, 20));

    expect(adminDeck.hidden).toBe(false);
    const remSlot = slots.get("[data-ops-remediations]")!;
    expect(allText(remSlot)).toContain("GO MERGE THE PR");
    expect(allText(remSlot)).toContain("/home/ubuntu/shrincs-release-operator/deploy.sh abcdef0123456789abcdef0123456789abcdef01 --build-rust");

    // Canonical repo PR link is rendered; evil external phishing pr_url is rejected!
    const remLinks = walkTree(remSlot).filter((n) => n.tagName === "a");
    expect(remLinks.map((a) => a.href)).toEqual(["https://github.com/shrincsnet/shrincs.review/pull/276999"]);

    // Trigger 1-Click Approve on QIN-000007 and verify CSRF + idempotency headers.
    const triSlot = slots.get("[data-ops-admin-triage]")!;
    const approveBtn = walkTree(triSlot).find((n) => n.tagName === "button" && n.textContent === "1-Click Approve");
    expect(approveBtn).toBeDefined();
    const clickFn = approveBtn!.listeners.get("click")?.[0];
    await clickFn?.();
    expect(posts).toHaveLength(1);
    expect(posts[0]?.url).toBe("/api/v1/admin/questions/intake/review");
    expect(posts[0]?.headers["X-CSRF-Token"]).toBe("csrf-secret-xyz");
    expect(JSON.parse(posts[0]?.body ?? "{}")).toEqual({ decisions: [{ id: "QIN-000007", decision: "approve" }] });
  });
});
