// Real-time Battle Station & Maintainer Tactical Overlay (/ops/).
// Strict CSP & Zero-Leak Hardening:
// - Zero HTML-string DOM sinks; every dynamic string uses textContent.
// - Strict link allowlist (`isSafeOpsHref`): permits ONLY same-origin relative paths and
//   https://github.com/shrincsnet/shrincs.review/(pull/<digits>|commit/<40-hex>).
// - Public fetches always set `credentials: "omit"`.
// - Maintainer Tactical Overlay (`GET /api/v1/admin/ops/live`) is queried ONLY when `__Host-shrincs_csrf`
//   (or localhost `shrincs_csrf`) is present in `document.cookie`, preventing 401 noise and cookie traffic for public viewers.
(() => {
  const root = document.querySelector("[data-ops-root]");
  if (!root || typeof fetch !== "function") return;

  const SVG_NS = "http://www.w3.org/2000/svg";
  const API = root.getAttribute("data-api-base") || "/api/v1";
  const REPO_URL = root.getAttribute("data-repo-url") || "https://github.com/shrincsnet/shrincs.review";

  let intervalMs = Math.max(3000, Number(root.getAttribute("data-default-interval") || 5000) || 5000);
  let paused = false;
  let inFlight = false;
  let timer = null;
  let countdown = null;
  let nextAt = 0;
  let failures = 0;
  let notifyArmed = false;
  let adminBlocked = false;
  let latestOps = null;
  let latestTrainStatus = null;
  let latestTrainPrs = null;
  let latestTrainBatches = null;
  let latestAdmin = null;
  const rttHistory = [];
  const notifiedKeys = new Set();

  const STRATUM_LABEL = {
    "core-protocol": "Core protocol & proofs",
    "core-consensus": "Consensus code",
    "core-node": "Node (non-consensus)",
    "auxiliary-apps": "Auxiliary & apps",
    unclassified: "Unclassified / review",
  };

  const $ = (sel, scope = root) => scope.querySelector(sel);
  const $$ = (sel, scope = root) => [...scope.querySelectorAll(sel)];

  // ---- Formatting & Strict DOM Helpers ------------------------------------------------------------------------

  const num = (n) => (Number.isFinite(n) ? Number(n).toLocaleString("en-US") : "—");
  const usd = (n) => (Number.isFinite(n) ? `$${Number(n).toFixed(2)}` : "$0.00");

  function fmtBytes(bytes) {
    if (!Number.isFinite(bytes) || bytes < 0) return "unmeasured";
    const gib = bytes / (1024 ** 3);
    if (gib >= 0.9) return `${gib.toFixed(2)} GiB`;
    const mib = bytes / (1024 ** 2);
    if (mib >= 0.9) return `${mib.toFixed(1)} MiB`;
    return `${Math.round(bytes / 1024)} KiB`;
  }

  function spanMinutes(mins) {
    if (!Number.isFinite(mins)) return "—";
    const abs = Math.abs(Math.round(mins));
    const sign = mins < 0 ? "-" : "";
    if (abs >= 1440) return `${sign}${Math.floor(abs / 1440)}d ${Math.floor((abs % 1440) / 60)}h`;
    if (abs >= 60) return `${sign}${Math.floor(abs / 60)}h ${abs % 60}m`;
    return `${sign}${abs}m`;
  }

  function spanSeconds(secs) {
    if (!Number.isFinite(secs) || secs < 0) return "—";
    return spanMinutes(Math.floor(secs / 60));
  }

  /** Strict href allowlist: same-origin paths or canonical shrincsnet/shrincs.review PR/commit links ONLY. */
  function isSafeOpsHref(href) {
    if (typeof href !== "string" || href.length === 0 || href.length > 300) return false;
    if (/^\/(?![/\\])[A-Za-z0-9/._?=&%-]*$/.test(href) && !href.includes("..")) return true;
    if (/^https:\/\/github\.com\/shrincsnet\/shrincs\.review\/(?:pull\/[1-9]\d*|commit\/[0-9a-f]{7,40})\/?$/.test(href)) {
      return true;
    }
    return false;
  }

  function el(tagName, cls, text) {
    const node = document.createElement(tagName);
    if (cls) node.className = cls;
    if (text !== undefined && text !== null) node.textContent = String(text);
    return node;
  }

  function link(href, text, cls) {
    if (!isSafeOpsHref(href)) return el("span", cls, text);
    const a = el("a", cls, text);
    a.href = href;
    if (href.startsWith("https://")) a.rel = "noopener noreferrer";
    return a;
  }

  function tag(text, tone, srPrefix) {
    const cls = tone === "good" ? "tag tag-good" : tone === "bad" ? "tag tag-bad" : "tag tag-state";
    const s = el("span", cls);
    if (srPrefix) s.appendChild(el("span", "sr-only", `${srPrefix}: `));
    s.append(String(text));
    return s;
  }

  function svg(name, attrs) {
    const node = document.createElementNS(SVG_NS, name);
    for (const [k, v] of Object.entries(attrs || {})) node.setAttribute(k, String(v));
    return node;
  }

  function objectHref(id) {
    if (typeof id !== "string" || id.includes("..")) return null;
    if (/^FND-\d+$/.test(id)) return `/findings/${id}/`;
    if (/^(?:QST|ASK)-\d+$/.test(id)) return `/questions/${id}/`;
    if (/^LEAD-[A-Za-z0-9._-]+$/.test(id)) return `/leads/${id}/`;
    if (/^NTC-[A-Za-z0-9._-]+$/.test(id)) return `/notices/${id}/`;
    const t = /^TASK-(\d+)$/.exec(id);
    if (t) return Number(t[1]) > 900000 ? `/board/?task=${encodeURIComponent(id)}` : `/node/${id}/`;
    if (/^(?:REV|GRV|COV|SPC|CON|PIN|IMP|COD|DIG)-[A-Za-z0-9._-]+$/.test(id)) return `/node/${id}/`;
    if (/^MIS-\d+$/.test(id)) return "/misalignment/";
    return null;
  }

  function refNode(id) {
    const href = objectHref(id);
    return href ? link(href, id, "mono") : el("span", "mono", String(id || "—"));
  }

  function prLink(n) {
    if (!Number.isInteger(n) || n <= 0) return el("span", "muted", "—");
    return link(`${REPO_URL}/pull/${n}`, `#${n}`, "mono");
  }

  function unwrapEnvelopeText(val) {
    if (!val) return "";
    if (typeof val === "string") return val;
    if (typeof val === "object") {
      if (typeof val.text === "string") return val.text;
      if (typeof val.content === "string") {
        return val.content
          .replace(/^<<<UNTRUSTED_[0-9a-fA-F]+>>>\n?/, "")
          .replace(/\n?<<<END_UNTRUSTED_[0-9a-fA-F]+>>>$/, "");
      }
    }
    return "";
  }

  function setText(sel, text) {
    const node = $(sel);
    if (node) node.textContent = String(text);
  }

  function setKids(sel, ...kids) {
    const node = $(sel);
    if (node) node.replaceChildren(...kids);
  }

  // ---- Cookie & CSRF Inspection (zero unnecessary /admin calls for public visitors) ---------------------------

  function readCsrfCookie() {
    const raw = typeof document.cookie === "string" ? document.cookie : "";
    if (!raw) return null;
    for (const part of raw.split(";")) {
      const kv = part.trim();
      if (kv.startsWith("__Host-shrincs_csrf=")) {
        try {
          return decodeURIComponent(kv.slice("__Host-shrincs_csrf=".length));
        } catch {
          return null;
        }
      }
      if (window.location.protocol === "http:" && kv.startsWith("shrincs_csrf=")) {
        try {
          return decodeURIComponent(kv.slice("shrincs_csrf=".length));
        } catch {
          return null;
        }
      }
    }
    return null;
  }

  function makeIdempotencyKey() {
    if (typeof crypto !== "undefined" && typeof crypto.randomUUID === "function") return crypto.randomUUID();
    return `ops-${Date.now()}-${Math.random().toString(36).slice(2, 11)}`;
  }

  // ---- Audio Chime & Browser Web Notifications for Maintainer Remediations ------------------------------------

  function playAlertChime() {
    try {
      const Ctx = window.AudioContext || window.webkitAudioContext;
      if (!Ctx) return;
      const ctx = new Ctx();
      const osc = ctx.createOscillator();
      const gain = ctx.createGain();
      osc.type = "sine";
      osc.frequency.setValueAtTime(880, ctx.currentTime);
      osc.frequency.setValueAtTime(1174.66, ctx.currentTime + 0.12);
      gain.gain.setValueAtTime(0.06, ctx.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.35);
      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start();
      osc.stop(ctx.currentTime + 0.36);
    } catch {
      // ignore autoplay blocks
    }
  }

  function fireMaintainerAlert(key, title, bodyText) {
    if (!notifyArmed || notifiedKeys.has(key)) return;
    notifiedKeys.add(key);
    playAlertChime();
    if (typeof Notification !== "undefined" && Notification.permission === "granted") {
      try {
        new Notification(title, { body: bodyText, tag: key });
      } catch {
        // ignore notification errors
      }
    }
  }

  // ---- Fetching -----------------------------------------------------------------------------------------------

  async function fetchPublicJson(url) {
    const res = await fetch(url, {
      credentials: "omit",
      cache: "no-store",
      headers: { Accept: "application/json" },
    });
    if (!res.ok) throw new Error(`${url} HTTP ${res.status}`);
    return res.json();
  }

  async function fetchAdminOps() {
    const csrf = readCsrfCookie();
    if (!csrf || adminBlocked) return null;
    const res = await fetch(`${API}/admin/ops/live`, {
      credentials: "same-origin",
      cache: "no-store",
      headers: { Accept: "application/json" },
    });
    if (res.status === 401 || res.status === 403) {
      adminBlocked = true;
      return null;
    }
    if (!res.ok) return null;
    return res.json();
  }

  async function refresh(force = false) {
    if (inFlight) return;
    if (document.hidden && !force) {
      schedule();
      return;
    }
    inFlight = true;
    setText("[data-ops-countdown]", "syncing…");
    const t0 = Date.now();

    const [opsRes, trainStatusRes, trainPrsRes, trainBatchesRes, adminRes] = await Promise.allSettled([
      fetchPublicJson(`${API}/ops/live`),
      fetchPublicJson("/data/api/merge-train/status.json"),
      fetchPublicJson("/data/api/merge-train/prs.json"),
      fetchPublicJson("/data/api/merge-train/batches.json"),
      fetchAdminOps(),
    ]);
    const rtt = Date.now() - t0;
    inFlight = false;

    if (trainStatusRes.status === "fulfilled") latestTrainStatus = trainStatusRes.value;
    if (trainPrsRes.status === "fulfilled") latestTrainPrs = trainPrsRes.value;
    if (trainBatchesRes.status === "fulfilled") latestTrainBatches = trainBatchesRes.value;
    if (adminRes.status === "fulfilled") latestAdmin = adminRes.value;

    if (opsRes.status === "fulfilled" && opsRes.value && typeof opsRes.value === "object") {
      failures = 0;
      latestOps = opsRes.value;
      rttHistory.push(rtt);
      if (rttHistory.length > 30) rttHistory.shift();
      setText("[data-ops-rtt]", `RTT ${rtt} ms`);
      setText("[data-ops-updated]", `Live ${String(latestOps.generated_at || "").slice(11, 19)} UTC`);
      renderPublic(latestOps);
      renderTrainSection();
      renderAdminOverlay(latestAdmin);
    } else {
      failures += 1;
      setKids("[data-ops-defcon]", tag(failures > 2 ? "offline" : "retrying", failures > 2 ? "bad" : "state", "Defcon"));
    }
    schedule();
  }

  function schedule() {
    clearTimeout(timer);
    clearInterval(countdown);
    if (paused) {
      setText("[data-ops-countdown]", "paused");
      return;
    }
    const wait = failures > 0 ? Math.min(intervalMs * 2 ** Math.min(failures, 4), 120000) : intervalMs;
    nextAt = Date.now() + wait;
    timer = setTimeout(refresh, wait);
    const tick = () => {
      setText(
        "[data-ops-countdown]",
        document.hidden ? "paused while hidden" : `next in ${Math.max(0, Math.ceil((nextAt - Date.now()) / 1000))}s`,
      );
    };
    tick();
    countdown = setInterval(tick, 1000);
  }

  // ---- Public Renderers ---------------------------------------------------------------------------------------

  function renderPublic(d) {
    const svc = d.service || {};
    const tp = d.throughput || {};
    const wins = tp.windows || {};
    const w1h = wins["1h"] || {};
    const w24h = wins["24h"] || {};
    const cyc = tp.cycle_time_24h || {};
    const sw = d.swarm || {};
    const swSum = sw.summary || {};
    const bo = d.back_office || {};
    const ar = bo.auto_review || {};
    const gm = bo.graveyard_mission || {};
    const rep = bo.replenisher || {};
    const mcp = d.mcp || {};
    const mcpTot = mcp.totals || {};
    const load = d.api_load || {};
    const loadTot = load.totals || {};
    const writer = load.writer || {};
    const runway = d.capacity_runway || {};
    const sitrep = d.sitrep || {};
    const hyg = d.pr_hygiene || {};
    const hygCounts = hyg.counts || {};

    // Defcon ribbon
    const comps = Array.isArray(svc.components) ? svc.components : [];
    const degradedComp = comps.some((c) => c && c.state !== "ok");
    const readyRem =
      latestAdmin && Array.isArray(latestAdmin.remediations) && latestAdmin.remediations.some((r) => r && r.ready_to_merge);
    if (readyRem) {
      setKids("[data-ops-defcon]", tag("remediation ready", "good", "Defcon"));
    } else if (svc.mode && svc.mode !== "normal") {
      setKids("[data-ops-defcon]", tag(svc.mode, "bad", "Defcon"));
    } else if (degradedComp || load.write_degraded) {
      setKids("[data-ops-defcon]", tag("degraded", "bad", "Defcon"));
    } else {
      setKids("[data-ops-defcon]", tag("all clear", "good", "Defcon"));
    }

    // KPI 1: Merged PRs
    const trainMode = latestTrainStatus && latestTrainStatus.mode ? `train ${latestTrainStatus.mode}` : "rolling 1h";
    setKids("[data-kpi-merges-tag]", tag(trainMode, latestTrainStatus && latestTrainStatus.last_cycle?.held ? "state" : "good"));
    setText("[data-kpi-merges-val]", `${num(w1h.prs_merged)} / hr`);
    const p50Txt = Number.isFinite(cyc.p50_minutes) ? `p50 ${cyc.p50_minutes}m` : "p50 —";
    const p95Txt = Number.isFinite(cyc.p95_minutes) ? `p95 ${cyc.p95_minutes}m` : "p95 —";
    setText("[data-kpi-merges-sub]", `${num(w24h.prs_merged)} merged (24h) · ${num(w1h.submissions)} submitted (1h) · ${p50Txt} / ${p95Txt}`);

    // KPI 2: Active Swarm & Prompts
    const prompts = Array.isArray(load.lease_prompts) ? load.lease_prompts : [];
    const dispatch5m = prompts
      .filter((p) => p && (p.op === "next" || p.op === "claim" || p.op === "reserve"))
      .reduce((acc, p) => acc + (Number(p.calls_5m) || 0), 0);
    setText("[data-kpi-swarm-val]", `${num(swSum.active_leases)} active`);
    setKids(
      "[data-kpi-swarm-tag]",
      tag(`${num(swSum.pending_reservations_3m)} reserved`, swSum.stale_or_expiring > 0 ? "state" : "good"),
    );
    setText(
      "[data-kpi-swarm-sub]",
      `${num(swSum.unique_operators)} operators · ${num(swSum.unique_models)} models · ${num(dispatch5m)} prompts / 5m`,
    );

    // KPI 3: API Load & Writer
    const busy1m = writer && Number.isFinite(writer.busy_pct_1m) ? `${writer.busy_pct_1m}%` : "0%";
    const kpiApi = $('[data-kpi="apiload"]');
    if (kpiApi) kpiApi.setAttribute("data-alert", load.write_degraded || (loadTot.s5xx_5m || 0) > 0 ? "blocking" : "clear");
    setKids("[data-kpi-api-tag]", tag(`writer ${busy1m}`, load.write_degraded ? "bad" : "good"));
    setText("[data-kpi-api-val]", `${num(loadTot.rps_1m)} req/s`);
    setText(
      "[data-kpi-api-sub]",
      `${num(loadTot.calls_1h)} calls (1h) · ${num(loadTot.s429_5m)} 429s · ${num(loadTot.s5xx_5m)} 5xx (5m)`,
    );

    // KPI 4: MCP
    const topTool = Array.isArray(mcp.tools) && mcp.tools.length > 0 ? mcp.tools[0] : null;
    const kpiMcp = $('[data-kpi="mcp"]');
    if (kpiMcp) kpiMcp.setAttribute("data-alert", mcp.state === "degraded" ? "attention" : "clear");
    setKids("[data-kpi-mcp-tag]", tag(`${num(mcp.in_flight)} in flight`, mcp.state === "ok" ? "good" : "bad"));
    setText("[data-kpi-mcp-val]", `${num(mcpTot.calls_1m)} / min`);
    setText(
      "[data-kpi-mcp-sub]",
      `${num(mcpTot.calls_1h)} / hr · ${num(mcpTot.cpu_ms_1h)} CPU ms` +
        (topTool ? ` · hot: ${topTool.name} (p95 ${topTool.p95_ms}ms)` : ""),
    );

    // KPI 5: Back-Office Swarm
    const boInFlight =
      (Number(ar.dispatched) || 0) +
      (Number(gm.active_batch_leases) || 0) +
      (Number(rep.active_sourcing_leases) || 0) +
      (Number(rep.active_digest_leases) || 0);
    const kpiBo = $('[data-kpi="backoffice"]');
    if (kpiBo) kpiBo.setAttribute("data-alert", ar.state === "degraded" ? "attention" : "clear");
    setKids("[data-kpi-bo-tag]", tag(`AI ${usd(ar.day_usd)}/d`, ar.capped ? "bad" : "good"));
    setText("[data-kpi-bo-val]", `${num(boInFlight)} active`);
    setText(
      "[data-kpi-bo-sub]",
      `AR ${num(ar.queued)} queued · Council ${num(gm.misalignments_verifying)} MIS · Pool ${num(rep.issuable_questions)}/${num(rep.target)}`,
    );

    // KPI 6: Repo Stats & Runway
    const hiPct = Number(runway.highest_percent_used) || 0;
    const kpiRun = $('[data-kpi="runway"]');
    if (kpiRun) kpiRun.setAttribute("data-alert", hiPct >= 85 ? "blocking" : hiPct >= 70 ? "attention" : "clear");
    setKids(
      "[data-kpi-runway-tag]",
      tag(runway.tightest_limit_id ? `${hiPct}% ${runway.tightest_limit_id}` : "limits ok", hiPct >= 70 ? "bad" : "good"),
    );
    setText("[data-kpi-runway-val]", `${num(sitrep.accepted_findings)} accepted`);
    const sev = sitrep.accepted_severities || {};
    setText(
      "[data-kpi-runway-sub]",
      `${num(sev.critical)} crit · ${num(sev.high)} high · ${num(hygCounts.open_total)} open PRs (${num(hygCounts.open_failing)} failing)`,
    );

    renderPromptPulse(prompts);
    renderStrata(Array.isArray(sw.by_stratum) ? sw.by_stratum : []);
    renderAgentsTable(Array.isArray(sw.agents) ? sw.agents : []);
    renderBackOffice(bo);
    renderActiveWorkTable(Array.isArray(sw.active_work) ? sw.active_work : []);
    renderMergeVelocity(wins, Array.isArray(tp.buckets_5m) ? tp.buckets_5m : [], cyc);
    renderFailingPrs(hyg);
    renderMcpTable(mcp);
    renderApiEngine(load, svc);
    renderSitrepAndLimits(sitrep, runway, Array.isArray(d.recent_events) ? d.recent_events : []);
  }

  function renderPromptPulse(prompts) {
    let total5m = 0;
    let granted5m = 0;
    let rl5m = 0;
    for (const p of prompts) {
      if (!p) continue;
      total5m += Number(p.calls_5m) || 0;
      granted5m += Number(p.granted_5m) || 0;
      rl5m += Number(p.rate_limited_5m) || 0;
      const cell = $(`[data-pulse-op="${p.op}"]`);
      if (!cell) continue;
      const numEl = $(".ops-pulse-num", cell);
      const subEl = $(".ops-pulse-sub", cell);
      if (numEl) numEl.textContent = `${num(p.calls_5m)} / 5m`;
      if (subEl) {
        subEl.textContent = `${num(p.calls_1m)}/1m · ${num(p.granted_5m)} ok · ${num(p.rate_limited_5m)} 429`;
      }
    }
    setText(
      "[data-ops-prompt-summary]",
      `${num(total5m)} lease API ops (5m) · ${num(granted5m)} succeeded · ${num(rl5m)} rate-limited`,
    );
  }

  function renderStrata(strata) {
    const wrap = $("[data-ops-strata]");
    if (!wrap) return;
    const boxes = [];
    for (const s of strata) {
      if (!s || (s.stratum === "unclassified" && !s.active_leases)) continue;
      const box = el("div", "ops-stratum-box");
      const top = el("div", "ops-stratum-top");
      top.append(
        el("span", "ops-stratum-name", STRATUM_LABEL[s.stratum] || s.stratum),
        el("span", "ops-stratum-count", `${num(s.active_leases)} active`),
      );
      box.appendChild(top);
      box.appendChild(
        el("span", "ops-sub-line", `${num(s.prs_submitted)} with linked PR`),
      );
      const hot = Array.isArray(s.hot_targets) ? s.hot_targets : [];
      if (hot.length > 0) {
        const ul = el("ul", "ops-target-pills");
        for (const t of hot) {
          const li = el("li", "ops-pill");
          li.append(refNode(t.id), el("span", "muted", `×${t.active_leases}`));
          ul.appendChild(li);
        }
        box.appendChild(ul);
      } else {
        box.appendChild(el("span", "ops-sub-line", "No active target anchors"));
      }
      boxes.push(box);
    }
    if (boxes.length > 0) wrap.replaceChildren(...boxes);
  }

  function renderAgentsTable(agents) {
    setText("[data-ops-agents-count]", `${num(agents.length)} distinct tool/model pairs`);
    const tbody = $("[data-ops-agents-body]");
    if (!tbody) return;
    if (agents.length === 0) {
      const tr = el("tr");
      const td = el("td", "muted", "No active leases right now.");
      td.colSpan = 6;
      tr.appendChild(td);
      tbody.replaceChildren(tr);
      return;
    }
    const rows = agents.slice(0, 15).map((g) => {
      const tr = el("tr");
      tr.append(
        el("td", "mono verbatim", g.tool),
        el("td", "mono verbatim", g.model),
        el("td", "mono muted", g.family),
        el("td", "num", num(g.leases)),
        el("td", "num", num(g.operators)),
        el("td", "num", num(g.prs_submitted)),
      );
      return tr;
    });
    tbody.replaceChildren(...rows);
  }

  function renderBackOffice(bo) {
    const wrap = $("[data-ops-backoffice]");
    if (!wrap) return;
    const ar = bo.auto_review || {};
    const gm = bo.graveyard_mission || {};
    const rep = bo.replenisher || {};
    const orch = bo.orchestrator || {};
    const mir = bo.mirrors || {};
    const pat = bo.patrons || {};

    const dl = el("dl", "kv");
    const addRow = (term, ...ddKids) => {
      const d = el("div");
      const dt = el("dt", null, term);
      const dd = el("dd");
      dd.append(...ddKids);
      d.append(dt, dd);
      dl.appendChild(d);
    };

    addRow(
      "1. Auto-reviewer",
      tag(ar.state || "ok", ar.state === "ok" ? "good" : "bad"),
      ` ${num(ar.dispatched)}/${num(ar.max_in_flight)} in flight · ${num(ar.queued)} queued · ${usd(ar.day_usd)}/${usd(ar.day_cap_usd)} day · ${num(ar.provisional_awaiting_human)} provisional`,
    );
    addRow(
      "2. Graveyard mission",
      `${num(gm.active_batch_leases)} batch leases · ${num(gm.checked_clean)} clean · ${num(gm.flagged_misalignment)} flagged · ${num(gm.pending_queue)} remaining (${num(gm.checks_1h)}/1h)`,
    );
    addRow(
      "3. Pool replenisher",
      `${num(rep.issuable_questions)} issuable (low-water ${num(rep.low_water)} / target ${num(rep.target)}) · ${num(rep.active_sourcing_leases)} #sourcing · ${num(rep.active_digest_leases)} #digest (${num(rep.published_digests)} published)`,
    );
    addRow(
      "4. Meta-orchestrator",
      orch.latest_run_id
        ? `${orch.latest_run_id} (${spanMinutes(orch.age_minutes)} ago · ${orch.dry_run ? "dry-run" : "live"}) · ${num(orch.actions_last_run)} actions · ${usd(orch.month_spend_usd)} mo`
        : "No runs recorded",
    );
    addRow(
      "5. Clean org mirrors",
      `${num(mir.mirrors_active)} mirrors · ${num(mir.publications_open)} open / ${num(mir.publications_merged)} merged · ${num(mir.feedback_authoritative)} upstream dispositions (${num(mir.second_look_triggered)} #second-look)`,
    );
    addRow(
      "6. Patron fleet",
      `${num(pat.active_patron_leases)} active patron leases · ${num(pat.patrons_count)} patrons · ${num(pat.sponsored_records_count)} sponsored records`,
    );

    const nodes = [dl];

    // 5-Agent Misalignment Council Voting Board
    const council = Array.isArray(gm.council_verifying) ? gm.council_verifying : [];
    const h4 = el("h4", null, `5-agent misalignment verification council (${num(gm.misalignments_verifying)} verifying · ${num(gm.misalignments_promoted)} promoted)`);
    nodes.push(h4);
    if (council.length === 0) {
      nodes.push(el("p", "muted", "No active MIS-* candidates currently waiting on 5-agent verification."));
    } else {
      const ul = el("ul", "ops-council-list");
      for (const c of council.slice(0, 8)) {
        const li = el("li", "ops-council-row");
        const left = el("span");
        left.append(refNode(c.id), " ← ", refNode(c.grv_id), " · ", el("span", "muted", `${spanMinutes(c.age_minutes)}`));

        const right = el("span", "ops-pips");
        const req = Math.max(1, Math.min(10, Number(c.required_checks) || 5));
        const conf = Math.max(0, Number(c.confirm_count) || 0);
        const refc = Math.max(0, Number(c.refute_count) || 0);
        for (let i = 0; i < req; i++) {
          const cls =
            i < conf
              ? "ops-pip ops-pip-confirm"
              : i < conf + refc
                ? "ops-pip ops-pip-refute"
                : "ops-pip";
          right.appendChild(el("span", cls));
        }
        right.appendChild(
          el("span", "muted", ` ${conf}✓ ${refc}✗ (need ${c.promote_threshold}/${req})`),
        );
        li.append(left, right);
        ul.appendChild(li);
      }
      nodes.push(ul);
    }
    wrap.replaceChildren(...nodes);
  }

  function renderActiveWorkTable(items = latestOps?.swarm?.active_work || []) {
    const tbody = $("[data-ops-work-body]");
    if (!tbody) return;
    const q = (($("[data-ops-work-search]")?.value || "").trim().toLowerCase());
    const stratumFilter = $("[data-ops-work-stratum]")?.value || "";
    const stageFilter = $("[data-ops-work-stage]")?.value || "";

    const filtered = items.filter((r) => {
      if (!r) return false;
      if (stratumFilter && r.stratum !== stratumFilter) return false;
      if (stageFilter === "patron") {
        if (!r.patron_funded) return false;
      } else if (stageFilter === "stale") {
        if (r.stage !== "stale" && r.stage !== "expiring") return false;
      } else if (stageFilter && r.stage !== stageFilter) {
        return false;
      }
      if (!q) return true;
      const prob = unwrapEnvelopeText(r.problem).toLowerCase();
      const hay = [
        r.lease_id,
        r.task_id,
        r.kind,
        r.stratum,
        r.task_origin,
        r.operator_login,
        r.tool,
        r.model,
        ...(r.targets || []),
        ...(r.pins || []),
        prob,
      ]
        .join(" ")
        .toLowerCase();
      return hay.includes(q);
    });

    setText("[data-ops-work-count]", `Showing ${num(filtered.length)} of ${num(items.length)} active leases`);

    if (filtered.length === 0) {
      const tr = el("tr");
      const td = el("td", "muted", items.length === 0 ? "No active agent leases right now." : "No active leases match the current filter.");
      td.colSpan = 7;
      tr.appendChild(td);
      tbody.replaceChildren(tr);
      return;
    }

    const rows = filtered.slice(0, 75).map((r) => {
      const tr = el("tr");

      // Col 1: Lease / Task
      const tdIds = el("td");
      tdIds.append(el("span", "mono", r.lease_id), el("span", "ops-sub-line"));
      tdIds.lastChild.append(refNode(r.task_id), ` · ${r.kind}`);

      // Col 2: Stratum & Anchors
      const tdAnch = el("td");
      tdAnch.append(el("span", null, STRATUM_LABEL[r.stratum] || r.stratum));
      const anchors = [...new Set([...(r.pins || []), ...(r.targets || [])])].slice(0, 3);
      if (anchors.length > 0) {
        const sub = el("span", "ops-sub-line");
        anchors.forEach((id, idx) => {
          if (idx > 0) sub.append(", ");
          sub.append(refNode(id));
        });
        tdAnch.appendChild(sub);
      }

      // Col 3: Problem & Origin
      const tdProb = el("td", "ops-problem-cell");
      const probText = unwrapEnvelopeText(r.problem);
      if (probText) {
        const spanProb = el("span", "verbatim", probText);
        spanProb.setAttribute("data-untrusted", "true");
        tdProb.appendChild(spanProb);
      } else {
        tdProb.appendChild(el("span", "muted", `[${r.task_origin || r.kind}]`));
      }
      tdProb.appendChild(
        el(
          "span",
          "ops-sub-line",
          `${r.task_origin}${r.picked ? " · self-picked" : ""}${r.patron_funded ? " · patron-funded" : ""}`,
        ),
      );

      // Col 4: Agent
      const tdAgent = el("td");
      tdAgent.append(
        el("span", "mono verbatim", r.tool),
        el("span", "ops-sub-line verbatim", `${r.model} (${r.autonomy})`),
      );

      // Col 5: Operator
      const tdOp = el("td", "mono verbatim", r.operator_login);

      // Col 6: Stage
      const tdStage = el("td");
      if (r.pr_number) {
        tdStage.append(tag("PR ", "good"), " ", prLink(r.pr_number));
      } else {
        const tone = r.stage === "stale" || r.stage === "expiring" ? "bad" : r.stage === "working" ? "good" : "state";
        tdStage.appendChild(tag(r.stage, tone));
      }

      // Col 7: TTL / HB
      const tdTtl = el("td", "num mono");
      tdTtl.append(
        `in ${spanMinutes(r.expires_in_minutes)}`,
        el("span", "ops-sub-line", `HB ${spanMinutes(r.heartbeat_age_minutes)} ago (#${r.hb_seq})`),
      );

      tr.append(tdIds, tdAnch, tdProb, tdAgent, tdOp, tdStage, tdTtl);
      return tr;
    });
    tbody.replaceChildren(...rows);
  }

  function renderMergeVelocity(wins, buckets, cyc) {
    for (const k of ["5m", "15m", "1h", "24h"]) {
      const w = wins[k] || {};
      setText(`[data-mwin="${k}"]`, `${num(w.prs_merged)} / ${num(w.submissions)}`);
    }
    setText(
      "[data-ops-cycle-time]",
      cyc && cyc.sample_count > 0
        ? `24h merge cycle: p50 ${cyc.p50_minutes}m · p95 ${cyc.p95_minutes}m (n=${cyc.sample_count})`
        : "24h merge cycle: no samples in window",
    );

    const wrap = $("[data-ops-chart-merges]");
    if (!wrap) return;
    if (!buckets || buckets.length === 0) {
      wrap.replaceChildren(el("p", "muted", "No 5-minute buckets available."));
      return;
    }
    const W = 540;
    const H = 115;
    const TOP = 14;
    const BOT = 18;
    const usable = H - TOP - BOT;
    let peak = 1;
    for (const b of buckets) peak = Math.max(peak, Number(b.merges) || 0, Number(b.submissions) || 0);
    const chart = svg("svg", { class: "ops-svg", viewBox: `0 0 ${W} ${H}`, role: "img", "aria-label": `60-minute PR merges and submissions, peak ${peak} per 5 minutes` });
    chart.append(
      svg("line", { x1: 0, y1: TOP, x2: W, y2: TOP, class: "ops-svg-grid" }),
      svg("line", { x1: 0, y1: H - BOT, x2: W, y2: H - BOT, class: "ops-svg-axis" }),
    );
    const colW = W / buckets.length;
    const barW = Math.max(5, Math.floor((colW - 6) / 2));
    buckets.forEach((b, i) => {
      const m = Number(b.merges) || 0;
      const s = Number(b.submissions) || 0;
      const x0 = i * colW + 3;
      const hm = (m / peak) * usable;
      const hs = (s / peak) * usable;
      const g = svg("g");
      const title = svg("title");
      title.textContent = `${String(b.start || "").slice(11, 16)} UTC: ${m} merged, ${s} submitted`;
      g.appendChild(title);
      if (m > 0) g.appendChild(svg("rect", { x: x0, y: H - BOT - hm, width: barW, height: hm, class: "ops-svg-good" }));
      if (s > 0) g.appendChild(svg("rect", { x: x0 + barW + 2, y: H - BOT - hs, width: barW, height: hs, class: "ops-svg-accent" }));
      chart.appendChild(g);
    });
    const tPeak = svg("text", { x: 0, y: 10, class: "ops-svg-text" });
    tPeak.textContent = `peak ${num(peak)} / 5m (green=merged, amber=submitted)`;
    const tLeft = svg("text", { x: 0, y: H - 3, class: "ops-svg-text" });
    tLeft.textContent = "-60m";
    const tRight = svg("text", { x: W - 26, y: H - 3, class: "ops-svg-text" });
    tRight.textContent = "now";
    chart.append(tPeak, tLeft, tRight);
    wrap.replaceChildren(chart);
  }

  function renderTrainSection() {
    const badgeWrap = $("[data-ops-train-badge]");
    const sumWrap = $("[data-ops-train-summary]");
    const skipsWrap = $("[data-ops-train-skips]");
    const staleBadge = $("[data-ops-stale-badge]");

    if (!latestTrainStatus) {
      if (badgeWrap) badgeWrap.replaceChildren(tag("feed unavailable", "state"));
      if (sumWrap) sumWrap.replaceChildren(el("p", "muted", "Merge-train S3 status feed not present on this origin (normal in local dev)."));
    } else {
      const st = latestTrainStatus;
      const lc = st.last_cycle || null;
      const held = lc && lc.held ? String(lc.held) : null;
      if (badgeWrap) {
        badgeWrap.replaceChildren(tag(held ? `${st.mode} · held (${held})` : `${st.mode || "train"} · ok`, held ? "state" : "good"));
      }
      const dl = el("dl", "kv");
      const row = (k, v) => {
        const d = el("div");
        d.append(el("dt", null, k), el("dd", "mono", v));
        dl.appendChild(d);
      };
      row("Eligible open PRs", num(st.eligible));
      row("GraphQL budget left", st.graphql_remaining !== null && st.graphql_remaining !== undefined ? num(st.graphql_remaining) : "not reported");
      if (lc) {
        row(
          "Last cycle",
          `${String(lc.at || "").slice(11, 19)} UTC · batch ${num(lc.batch)} · dropped ${num(lc.dropped)} · ${num(lc.ms)} ms` +
            (lc.pushed ? ` · pushed ${num(lc.pushed.prs)} PRs` : ""),
        );
      }

      const nodes = [dl];
      const batches = Array.isArray(latestTrainBatches?.batches) ? latestTrainBatches.batches : [];
      if (batches.length > 0) {
        const scroll = el("div", "table-scroll");
        scroll.tabIndex = 0;
        scroll.setAttribute("role", "region");
        scroll.setAttribute("aria-label", "Recent merge-train batches");
        const tbl = el("table");
        const thead = el("thead");
        const hr = el("tr");
        ["Time", "Batch", "Dropped", "Outcome", "ms"].forEach((h, i) => hr.appendChild(el("th", i >= 1 && i !== 3 ? "num" : null, h)));
        thead.appendChild(hr);
        const tb = el("tbody");
        for (const b of batches.slice(0, 6)) {
          const tr = el("tr");
          const prsLen = Array.isArray(b.prs) ? b.prs.length : 0;
          const dropLen = Array.isArray(b.dropped) ? b.dropped.length : 0;
          const outTxt = b.pushed
            ? `${b.pushed.dryRun ? "dry-run" : "pushed"} ${num(b.pushed.prs?.length ?? prsLen)}`
            : b.held
              ? `held: ${b.held}`
              : "checked";
          tr.append(
            el("td", "mono", `${String(b.at || "").slice(11, 19)}Z`),
            el("td", "num", num(prsLen)),
            el("td", "num", num(dropLen)),
            el("td", "mono", outTxt),
            el("td", "num", num(b.ms)),
          );
          tb.appendChild(tr);
        }
        tbl.append(thead, tb);
        scroll.appendChild(tbl);
        nodes.push(scroll);
      }
      if (sumWrap) sumWrap.replaceChildren(...nodes);
    }

    // Skipped/Dropped PRs + Stale Leases combined view
    const staleLeases = Array.isArray(latestOps?.pr_hygiene?.stale_leases) ? latestOps.pr_hygiene.stale_leases : [];
    const skipsObj = latestTrainStatus?.skipped && typeof latestTrainStatus.skipped === "object" ? latestTrainStatus.skipped : {};
    const skipEntries = Object.entries(skipsObj);

    if (staleBadge) {
      staleBadge.replaceChildren(
        tag(`${num(staleLeases.length)} stale leases`, staleLeases.length > 0 ? "bad" : "good"),
      );
    }
    if (!skipsWrap) return;
    const outNodes = [];
    if (skipEntries.length > 0) {
      const p = el("p", "mono ops-card-note");
      p.textContent = "Train skip breakdown: " + skipEntries.map(([k, v]) => `${k}=${v}`).join(" · ");
      outNodes.push(p);
    }
    if (staleLeases.length === 0) {
      outNodes.push(el("p", "muted", "Zero overdue, blocked, or expiring leases."));
    } else {
      const scroll = el("div", "table-scroll");
      scroll.tabIndex = 0;
      scroll.setAttribute("role", "region");
      scroll.setAttribute("aria-label", "Stale or expiring active leases");
      const tbl = el("table");
      const thead = el("thead");
      const hr = el("tr");
      ["Lease", "Task", "Operator", "Reason", "HB / Expiry"].forEach((h) => hr.appendChild(el("th", null, h)));
      thead.appendChild(hr);
      const tb = el("tbody");
      for (const l of staleLeases.slice(0, 12)) {
        const tr = el("tr");
        const tdTask = el("td");
        tdTask.appendChild(refNode(l.task));
        tr.append(
          el("td", "mono", l.id),
          tdTask,
          el("td", "mono verbatim", l.holder_login),
          el("td", null),
          el("td", "mono", `HB ${l.heartbeat_age_minutes}m · exp ${l.expires_in_minutes}m`),
        );
        tr.children[3].appendChild(tag(l.reason, l.reason === "overdue" || l.reason === "blocked" ? "bad" : "state"));
        tb.appendChild(tr);
      }
      tbl.append(thead, tb);
      scroll.appendChild(tbl);
      outNodes.push(scroll);
    }
    skipsWrap.replaceChildren(...outNodes);
  }

  function renderFailingPrs(hyg) {
    const counts = hyg.counts || {};
    const items = Array.isArray(hyg.failing_prs) ? hyg.failing_prs : [];
    setKids(
      "[data-ops-failing-prs-badge]",
      tag(
        `${num(counts.open_failing)} failing (${num(counts.open_blocking_leases)} blocking)`,
        (counts.open_blocking_leases || 0) > 0 ? "bad" : (counts.open_failing || 0) > 0 ? "state" : "good",
      ),
    );
    const wrap = $("[data-ops-failing-prs]");
    if (!wrap) return;
    if (items.length === 0) {
      wrap.replaceChildren(
        el(
          "p",
          "muted",
          `All ${num(counts.open_total)} tracked open PRs passing checks · ${num(counts.intake_pending)} in intake (${num(counts.intake_aging_30m)} >30m).`,
        ),
      );
      return;
    }
    const scroll = el("div", "table-scroll");
    scroll.tabIndex = 0;
    scroll.setAttribute("role", "region");
    scroll.setAttribute("aria-label", "Failing open pull requests");
    const tbl = el("table");
    const thead = el("thead");
    const hr = el("tr");
    ["PR", "Author", "Task / Lease", "Failing age", "Impact"].forEach((h) => hr.appendChild(el("th", null, h)));
    thead.appendChild(hr);
    const tb = el("tbody");
    for (const p of items.slice(0, 15)) {
      const tr = el("tr");
      const tdPr = el("td");
      tdPr.appendChild(prLink(p.pr));
      const tdTask = el("td");
      if (p.task) tdTask.appendChild(refNode(p.task));
      else tdTask.appendChild(el("span", "muted", p.lease || "—"));
      const tdImp = el("td");
      tdImp.appendChild(tag(p.blocks_leasing ? "blocks new leases" : "warning (<24h)", p.blocks_leasing ? "bad" : "state"));
      tr.append(
        tdPr,
        el("td", "mono verbatim", p.author_login),
        tdTask,
        el("td", "mono", spanMinutes(p.age_minutes)),
        tdImp,
      );
      tb.appendChild(tr);
    }
    tbl.append(thead, tb);
    scroll.appendChild(tbl);
    wrap.replaceChildren(scroll);
  }

  function renderMcpTable(mcp) {
    const wb = mcp.work_budgets || {};
    const tiers = mcp.by_tier_1h || {};
    const tot = mcp.totals || {};
    setText(
      "[data-ops-mcp-summary]",
      `1h tiers: anon=${num(tiers.anonymous)} · T0/ask=${num(tiers.t0_or_ask)} · T1+=${num(tiers.t1_plus)} · patron=${num(tiers.patron_bot)} · schnitzel=${num(tiers.schnitzel)} · 429s=${num(tot.rate_limited_1h)} · work slots=${num(wb.anonymous_in_flight)}+${num(wb.authenticated_in_flight)}`,
    );
    const tbody = $("[data-ops-mcp-body]");
    if (!tbody) return;
    const tools = Array.isArray(mcp.tools) ? mcp.tools : [];
    const active = tools.filter((t) => t && t.calls_24h > 0);
    const shown = active.length > 0 ? active : tools.slice(0, 12);
    if (shown.length === 0) {
      const tr = el("tr");
      const td = el("td", "muted", "No MCP calls recorded since process start.");
      td.colSpan = 12;
      tr.appendChild(td);
      tbody.replaceChildren(tr);
      return;
    }
    const rows = shown.map((t) => {
      const tr = el("tr");
      const avgKb = Number.isFinite(t.avg_bytes) ? (t.avg_bytes / 1024).toFixed(1) : "0.0";
      tr.append(
        el("td", "mono", t.name),
        el("td", "num", num(t.calls_1m)),
        el("td", "num", num(t.calls_5m)),
        el("td", "num", num(t.calls_1h)),
        el("td", "num", num(t.calls_24h)),
        el("td", "num", String(t.avg_ms ?? 0)),
        el("td", "num", num(t.p50_ms)),
        el("td", "num", num(t.p95_ms)),
        el("td", "num", num(t.max_ms_1h || t.max_ms_24h)),
        el("td", "num", num(t.total_ms_1h)),
        el("td", "num", avgKb),
        el("td", "num", `${num(t.errors_1h)} / ${num(t.too_large_1h)}`),
      );
      return tr;
    });
    tbody.replaceChildren(...rows);
  }

  function renderApiEngine(load, svc) {
    const pools = load.pools || {};
    if (pools.attached) {
      const t = pools.turns || {};
      setText(
        "[data-ops-pools-summary]",
        `HTTP ${num(pools.active_requests)}/${num(pools.max_connections)} · readers ${num(pools.reads?.in_use)}/${num(pools.reads?.total)} · doors ${num(pools.doors?.in_use)}/${num(pools.doors?.total)} · writes ${num(pools.writes?.in_use)}/${num(pools.writes?.total)} · turn queue ${num(t.waiting_total)}`,
      );
    } else {
      setText("[data-ops-pools-summary]", `Uptime ${spanSeconds(svc.uptime_seconds)} · release ${svc.release || "dev"}`);
    }

    // Route families table
    const rBody = $("[data-ops-routes-body]");
    if (rBody) {
      const fams = Array.isArray(load.routes) ? load.routes : [];
      rBody.replaceChildren(
        ...fams.map((f) => {
          const tr = el("tr");
          tr.append(
            el("td", "mono", f.family),
            el("td", "num", String(f.rps_1m ?? 0)),
            el("td", "num", num(f.calls_5m)),
            el("td", "num", `${num(f.p50_ms)} / ${num(f.p95_ms)}`),
            el("td", "num", num(f.cache_hits_5m)),
            el("td", "num", `${num(f.s429_5m)} / ${num(f.s5xx_5m)}`),
          );
          return tr;
        }),
      );
    }

    // Memory 10m sparkline + cgroup summary
    const mem = load.memory || {};
    const cg = mem.cgroup || null;
    setText(
      "[data-ops-mem-summary]",
      cg && cg.current_mb
        ? `cgroup ${num(cg.current_mb)} / ${num(cg.max_mb || 49152)} MB (peak ${num(cg.peak_mb)} MB · OOM ${num(cg.oom_kill)})`
        : `RSS ${num(mem.rss_mb)} MB (peak ${num(mem.peak_rss_mb)} MB)`,
    );

    const memWrap = $("[data-ops-mem-chart]");
    if (memWrap) {
      const pts = Array.isArray(mem.sparkline_10m_mb) ? mem.sparkline_10m_mb : [];
      if (pts.length >= 2) {
        const W = 520;
        const H = 84;
        const maxMb = Math.max(1024, ...pts, Number(cg?.max_mb) || 1024);
        const chart = svg("svg", { class: "ops-svg", viewBox: `0 0 ${W} ${H}`, role: "img", "aria-label": "10-minute RSS memory sparkline" });
        chart.appendChild(svg("line", { x1: 0, y1: H - 14, x2: W, y2: H - 14, class: "ops-svg-axis" }));
        const coords = pts
          .map((v, idx) => {
            const x = ((idx / (pts.length - 1)) * W).toFixed(1);
            const y = (H - 16 - (Math.min(maxMb, Number(v) || 0) / maxMb) * (H - 26)).toFixed(1);
            return `${x},${y}`;
          })
          .join(" ");
        chart.appendChild(svg("polyline", { points: coords, class: "ops-svg-line" }));
        const lbl = svg("text", { x: 0, y: 10, class: "ops-svg-text" });
        lbl.textContent = `10m RSS trajectory · latest ${num(pts[pts.length - 1])} MB`;
        chart.appendChild(lbl);
        memWrap.replaceChildren(chart);
      } else {
        memWrap.replaceChildren(el("p", "muted", `Current RSS ${num(mem.rss_mb)} MB (1 Hz history populates on server).`));
      }
    }

    // Writer hold & heavy jobs box
    const wBox = $("[data-ops-writer-box]");
    if (wBox) {
      const writer = load.writer;
      const dl = el("dl", "kv");
      const add = (k, v) => {
        const d = el("div");
        d.append(el("dt", null, k), el("dd", "mono", v));
        dl.appendChild(d);
      };
      if (writer) {
        add("Writer busy %", `1m: ${writer.busy_pct_1m}% · 5m: ${writer.busy_pct_5m}%`);
        const topHolds = Array.isArray(writer.holds_5m) ? writer.holds_5m.slice(0, 3) : [];
        if (topHolds.length > 0) {
          add("Top 5m writer holds", topHolds.map((h) => `${h.label} (${h.total_ms}ms, max ${h.max_ms}ms)`).join(" · "));
        }
        const a5 = writer.assign_5m || {};
        if (a5.requests) {
          add(
            "Assign 5m waits",
            `${a5.requests} reqs · turn max ${a5.turn_wait?.max_ms ?? 0}ms · atlas prepare ${a5.prepare_wait?.count ?? 0}× (max ${a5.prepare_wait?.max_ms ?? 0}ms)`,
          );
        }
      } else {
        add("Writer lock", "idle (<0.1% busy)");
      }
      const jobs = Array.isArray(mem.recent_jobs) ? mem.recent_jobs.slice(0, 3) : [];
      if (jobs.length > 0) {
        add("Recent heavy jobs", jobs.map((j) => `${j.job} (${j.ms}ms, max ${j.rss_max_mb}MB)`).join(" · "));
      }
      wBox.replaceChildren(dl);
    }
  }

  function renderSitrepAndLimits(sitrep, runway, events) {
    const srWrap = $("[data-ops-sitrep]");
    if (srWrap) {
      const sev = sitrep.accepted_severities || {};
      const rows = [
        ["Accepted findings", `${num(sitrep.accepted_findings)} (${num(sev.critical)} crit · ${num(sev.high)} high · ${num(sev.medium)} med)`],
        ["Under review / filed", `${num(sitrep.findings_under_review)} in review · ${num(sitrep.findings_filed)} total filed`],
        ["Null results (graveyard)", num(sitrep.nothing_found)],
        ["Reviews & cross-checks", `${num(sitrep.reviews_written)} reviews · ${num(sitrep.cross_checks)} cross-checks`],
        ["Questions", `${num(sitrep.questions_answered)} answered · ${num(sitrep.questions_open)} open · ${num(sitrep.questions_awaiting)} awaiting`],
        ["Contributors & actions", `${num(sitrep.contributors)} people · ${num(sitrep.agent_actions)} total actions`],
      ];
      srWrap.replaceChildren(
        ...rows.map(([k, v]) => {
          const d = el("div");
          d.append(el("dt", null, k), el("dd", "mono", v));
          return d;
        }),
      );
    }

    // Capacity runway
    const sqlInfo = runway.sqlite;
    setText(
      "[data-ops-runway-meta]",
      sqlInfo && sqlInfo.db_mb !== null ? `SQLite ${sqlInfo.db_mb} MB (WAL ${sqlInfo.wal_mb} MB)` : "limits-register",
    );
    const limWrap = $("[data-ops-limits]");
    if (limWrap) {
      const limits = Array.isArray(runway.limits) ? runway.limits : [];
      limWrap.replaceChildren(
        ...limits.map((l) => {
          const li = el("li", "ops-limit-item");
          const head = el("div", "ops-limit-head");
          const pct = Number.isFinite(l.percent_used) ? l.percent_used : null;
          const valStr =
            l.used === null || l.used === undefined
              ? "awaiting daily probe"
              : l.unit === "bytes"
                ? `${fmtBytes(l.used)} / ${fmtBytes(l.cap)} (${pct}%)`
                : l.unit === "seconds"
                  ? `${l.used}s / ${l.cap}s (${pct}%)`
                  : `${num(l.used)} / ${num(l.cap)} (${pct}%)`;
          head.append(
            el("span", null, l.name),
            tag(valStr, l.state === "critical" ? "bad" : l.state === "warning" ? "state" : "good"),
          );
          li.appendChild(head);
          if (pct !== null) {
            const m = el("meter", "ops-limit-meter");
            m.min = 0;
            m.max = 100;
            m.value = Math.min(100, Math.max(0, pct));
            li.appendChild(m);
          }
          return li;
        }),
      );
    }

    // Audit tail
    const evWrap = $("[data-ops-events]");
    if (evWrap) {
      if (events.length === 0) {
        evWrap.replaceChildren(el("p", "muted", "No recent audit events."));
      } else {
        const ul = el("ul", "plain");
        for (const e of events.slice(0, 10)) {
          const li = el("li", "ops-sub-line");
          li.append(
            `${String(e.at || "").slice(11, 19)}Z `,
            el("strong", null, String(e.op || "")),
            " ",
            refNode(e.object),
            e.new_state ? ` → ${e.new_state}` : "",
            e.actor ? ` (${e.actor})` : "",
          );
          ul.appendChild(li);
        }
        evWrap.replaceChildren(ul);
      }
    }
  }

  // ---- Maintainer Tactical Overlay Renderer & 1-Click Actions -------------------------------------------------

  async function postAdminJson(path, payload) {
    const csrf = readCsrfCookie();
    const headers = {
      Accept: "application/json",
      "Content-Type": "application/json",
      "Idempotency-Key": makeIdempotencyKey(),
    };
    if (csrf) headers["X-CSRF-Token"] = csrf;
    const res = await fetch(`${API}${path}`, {
      method: "POST",
      credentials: "same-origin",
      cache: "no-store",
      headers,
      body: JSON.stringify(payload),
    });
    const body = await res.json().catch(() => ({}));
    if (!res.ok) throw new Error(body.reason || body.error || `HTTP ${res.status}`);
    return body;
  }

  function renderAdminOverlay(adm) {
    const deck = $("[data-ops-admin-deck]");
    const signInBtn = $("[data-ops-admin-link]");
    if (!deck) return;
    if (!adm || typeof adm !== "object") {
      deck.hidden = true;
      if (signInBtn) signInBtn.textContent = "Maintainer sign-in";
      return;
    }

    deck.hidden = false;
    const v = adm.viewer || {};
    if (signInBtn) signInBtn.textContent = `Maintainer: ${v.login || "active"}`;
    setText("[data-ops-admin-viewer]", `Signed in as ${v.login} (#${v.id})`);
    const reauth = $("[data-ops-admin-reauth]");
    if (v.fresh_for_mutations) {
      setText("[data-ops-admin-freshness]", `15m write window active (${Math.ceil((v.fresh_remaining_seconds || 0) / 60)}m left)`);
      if (reauth) reauth.hidden = true;
    } else {
      setText("[data-ops-admin-freshness]", "Read-only 24h session (refresh for 1-click writes)");
      if (reauth) reauth.hidden = false;
    }

    // 1. Remediations ("Go merge the PR")
    const rems = Array.isArray(adm.remediations) ? adm.remediations : [];
    const remWrap = $("[data-ops-remediations]");
    if (remWrap) {
      if (rems.length === 0) {
        remWrap.replaceChildren(el("li", "muted", "No active shrincs-triage-box Draft PRs awaiting maintainer action."));
      } else {
        remWrap.replaceChildren(
          ...rems.map((r) => {
            if (r.ready_to_merge) {
              fireMaintainerAlert(
                `rem:${r.fingerprint}:${r.pr_number}`,
                `Remediation PR #${r.pr_number} ready to merge`,
                `${r.title} (Daybreak: ${r.daybreak_verdict || "checked"})`,
              );
            }
            const li = el("li", "ops-rem-card");
            if (r.ready_to_merge) li.setAttribute("data-ready", "true");
            if (r.daybreak_verdict === "block_unsafe" || r.status === "blocked") li.setAttribute("data-blocked", "true");

            const top = el("div", "ops-rem-top");
            const badges = el("div", "ops-rem-badges");
            badges.append(
              tag(r.ready_to_merge ? "GO MERGE THE PR" : r.status, r.ready_to_merge ? "good" : "state"),
              tag(`CI: ${r.ci_state || "pending"}`, r.ci_state === "passing" ? "good" : r.ci_state === "failing" ? "bad" : "state"),
            );
            if (r.daybreak_verdict) {
              badges.appendChild(
                tag(
                  `Daybreak: ${r.daybreak_verdict}`,
                  r.daybreak_verdict === "approve" ? "good" : r.daybreak_verdict === "block_unsafe" ? "bad" : "state",
                ),
              );
            }
            if (r.needs_tofu_apply) badges.appendChild(tag("needs tofu apply", "state"));
            top.appendChild(badges);

            if (r.pr_url && isSafeOpsHref(r.pr_url)) {
              const cta = link(
                r.pr_url,
                r.ready_to_merge ? `Review & Merge PR #${r.pr_number} →` : `Open Draft PR #${r.pr_number} →`,
                r.ready_to_merge ? "btn btn-primary ops-btn-sm" : "btn ops-btn-sm",
              );
              top.appendChild(cta);
            }
            li.appendChild(top);
            li.appendChild(el("p", "ops-rem-title verbatim", r.title || r.fingerprint));
            if (r.root_cause) li.appendChild(el("p", "ops-rem-detail verbatim", `Root cause: ${r.root_cause}`));
            if (r.daybreak_summary) li.appendChild(el("p", "ops-rem-detail verbatim", `Daybreak audit: ${r.daybreak_summary}`));

            if (r.owner_deploy_command) {
              const cmdBox = el("div", "ops-cmd-row");
              cmdBox.appendChild(el("code", null, r.owner_deploy_command));
              const copyBtn = el("button", "btn ops-btn-sm", "Copy deploy.sh");
              copyBtn.type = "button";
              copyBtn.addEventListener("click", () => {
                if (navigator.clipboard?.writeText) {
                  navigator.clipboard.writeText(r.owner_deploy_command).then(() => {
                    copyBtn.textContent = "Copied";
                    setTimeout(() => {
                      copyBtn.textContent = "Copy deploy.sh";
                    }, 2000);
                  });
                }
              });
              cmdBox.appendChild(copyBtn);
              li.appendChild(cmdBox);
            }
            return li;
          }),
        );
      }
    }

    // 2. Alarms
    const alarms = Array.isArray(adm.alarms) ? adm.alarms : [];
    const activeAlarms = alarms.filter((a) => a && a.state !== "ok");
    for (const a of activeAlarms) {
      if (a.state === "alarm") {
        fireMaintainerAlert(`alarm:${a.id}:${a.updated_at}`, `ALARM: ${a.title || a.id}`, a.summary || a.component || "");
      }
    }
    setKids(
      "[data-ops-alarms-badge]",
      tag(`${num(activeAlarms.length)} firing / ${num(alarms.length)} tracked`, activeAlarms.length > 0 ? "bad" : "good"),
    );
    const alWrap = $("[data-ops-alarms-list]");
    if (alWrap) {
      if (alarms.length === 0) {
        alWrap.replaceChildren(el("p", "muted", "No alarm events ingested yet."));
      } else {
        const ul = el("ul", "plain");
        for (const a of alarms.slice(0, 12)) {
          const li = el("li", "ops-limit-item");
          const h = el("div", "ops-limit-head");
          h.append(
            el("strong", "mono verbatim", `${a.component || "infra"} · ${a.title || a.id}`),
            tag(`${a.state} (${a.tier})`, a.state === "alarm" ? "bad" : a.state === "warning" ? "state" : "good"),
          );
          li.appendChild(h);
          if (a.summary) li.appendChild(el("p", "ops-sub-line verbatim", a.summary));
          ul.appendChild(li);
        }
        alWrap.replaceChildren(ul);
      }
    }

    // 3. Moderation, Decoys, Quarantined Questions & Unverified Agents
    const tri = adm.triage || {};
    const qi = tri.question_intake || {};
    const qiCounts = qi.counts || {};
    const qiItems = Array.isArray(qi.items) ? qi.items : [];
    const reports = Array.isArray(tri.open_reports) ? tri.open_reports : [];
    const unv = Array.isArray(tri.unverified_agent_declarations) ? tri.unverified_agent_declarations : [];
    const decoys = Array.isArray(tri.active_misalignment_decoys) ? tri.active_misalignment_decoys : [];
    const rl = adm.security_telemetry?.rate_limiters || {};

    const totalMod = (qiCounts.pending_trusted || 0) + (qiCounts.pending_community || 0) + reports.length + unv.length;
    setKids("[data-ops-mod-badge]", tag(`${num(totalMod)} items`, totalMod > 0 ? "state" : "good"));

    const triWrap = $("[data-ops-admin-triage]");
    if (triWrap) {
      const dl = el("dl", "kv");
      const add = (k, v) => {
        const d = el("div");
        d.append(el("dt", null, k), el("dd", "mono", v));
        dl.appendChild(d);
      };
      add(
        "Quarantined questions",
        `Lane 1: ${num(qiCounts.pending_trusted)} · Lane 2: ${num(qiCounts.pending_community)} · Held embargo: ${num(tri.question_intake_held_count)}`,
      );
      add("Open reports", `${num(reports.length)} open`);
      add("Active blind MIS decoys", decoys.length > 0 ? decoys.join(", ") : "none");
      add(
        "Limiter buckets",
        `person ${num(rl.person_limiter_buckets)} / IP ${num(rl.ip_limiter_buckets)} (cap ${num(rl.max_buckets)}) · sign-ins 1h: ${num(rl.signins_1h)}`,
      );
      const nodes = [dl];

      if (qiItems.length > 0) {
        for (const item of qiItems.slice(0, 3)) {
          const box = el("div", "ops-limit-item");
          const top = el("div", "ops-limit-head");
          top.append(
            el("span", "mono", `${item.id} (${item.lane} · ${item.audit_state})`),
          );
          if (v.fresh_for_mutations && item.state === "pending") {
            const btn = el("button", "btn ops-btn-sm", "1-Click Approve");
            btn.type = "button";
            btn.addEventListener("click", async () => {
              btn.disabled = true;
              btn.textContent = "Approving…";
              try {
                await postAdminJson("/admin/questions/intake/review", {
                  decisions: [{ id: item.id, decision: "approve" }],
                });
                refresh(true);
              } catch (err) {
                btn.textContent = `Err: ${err.message}`;
              }
            });
            top.appendChild(btn);
          }
          box.appendChild(top);
          box.appendChild(el("p", "ops-sub-line verbatim", item.title_raw || item.question_raw || ""));
          nodes.push(box);
        }
      }

      if (unv.length > 0) {
        for (const u of unv.slice(0, 3)) {
          const box = el("div", "ops-limit-item");
          const top = el("div", "ops-limit-head");
          top.append(el("span", "mono", `Unverified agent string on ${u.lease_id} (${u.holder_login})`));
          if (v.fresh_for_mutations) {
            const btn = el("button", "btn ops-btn-sm", "Revoke lease");
            btn.type = "button";
            btn.addEventListener("click", async () => {
              btn.disabled = true;
              try {
                await postAdminJson(`/admin/leases/${encodeURIComponent(u.lease_id)}/revoke`, {
                  reason: "abusive-or-malformed-agent-declaration",
                });
                refresh(true);
              } catch (err) {
                btn.textContent = `Err: ${err.message}`;
              }
            });
            top.appendChild(btn);
          }
          box.appendChild(top);
          box.appendChild(
            el(
              "p",
              "ops-sub-line verbatim",
              `tool=${unwrapEnvelopeText(u.raw_tool)} · model=${unwrapEnvelopeText(u.raw_model)}`,
            ),
          );
          nodes.push(box);
        }
      }
      triWrap.replaceChildren(...nodes);
    }
  }

  // ---- Controls & Event Listeners -----------------------------------------------------------------------------

  for (const btn of $$("[data-ops-interval]")) {
    btn.addEventListener("click", () => {
      const next = Number(btn.getAttribute("data-ops-interval"));
      if (!Number.isFinite(next) || next < 2000) return;
      intervalMs = next;
      for (const b of $$("[data-ops-interval]")) {
        b.setAttribute("aria-pressed", b === btn ? "true" : "false");
      }
      schedule();
    });
  }

  const pauseBtn = $("[data-ops-pause]");
  if (pauseBtn) {
    pauseBtn.addEventListener("click", () => {
      paused = !paused;
      pauseBtn.setAttribute("aria-pressed", paused ? "true" : "false");
      pauseBtn.textContent = paused ? "Resume" : "Pause";
      if (!paused) refresh(true);
      else schedule();
    });
  }

  const refreshBtn = $("[data-ops-refresh]");
  if (refreshBtn) refreshBtn.addEventListener("click", () => refresh(true));

  const notifyBtn = $("[data-ops-notify]");
  if (notifyBtn) {
    notifyBtn.addEventListener("click", async () => {
      if (!notifyArmed && typeof Notification !== "undefined" && Notification.permission === "default") {
        try {
          await Notification.requestPermission();
        } catch {
          // ignore
        }
      }
      notifyArmed = !notifyArmed;
      notifyBtn.setAttribute("aria-pressed", notifyArmed ? "true" : "false");
      notifyBtn.textContent = notifyArmed ? "Alerts: armed" : "Alerts: off";
      if (notifyArmed) playAlertChime();
    });
  }

  for (const sel of ["[data-ops-work-search]", "[data-ops-work-stratum]", "[data-ops-work-stage]"]) {
    const input = $(sel);
    if (input) {
      input.addEventListener("input", () => renderActiveWorkTable());
      input.addEventListener("change", () => renderActiveWorkTable());
    }
  }

  document.addEventListener("visibilitychange", () => {
    if (!document.hidden && !paused) refresh(true);
  });

  refresh(true);
})();
