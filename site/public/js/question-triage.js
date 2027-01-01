// Maintainer 1-Click Pre-Publication Question Triage Console (/questions/triage/).
// Strict CSP: zero innerHTML, hardened __Host-shrincs_csrf, supports single & batch 1-click sign-off.
(() => {
  const root = document.querySelector("[data-question-triage]");
  if (!root || typeof fetch !== "function") return;

  const API = root.getAttribute("data-api-base") || "/api/v1";
  let items = [];
  let selectedIds = new Set();

  function $(sel, scope = root) {
    return scope.querySelector(sel);
  }

  function el(tag, cls, text) {
    const node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined && text !== null) node.textContent = String(text);
    return node;
  }

  function safeDecodeCookie(val) {
    try {
      return decodeURIComponent(val);
    } catch {
      return null;
    }
  }

  function readCsrfCookie() {
    const raw = typeof document.cookie === "string" ? document.cookie : "";
    if (!raw) return null;
    for (const part of raw.split(";")) {
      const kv = part.trim();
      if (kv.startsWith("__Host-shrincs_csrf=")) {
        const decoded = safeDecodeCookie(kv.slice("__Host-shrincs_csrf=".length));
        if (decoded) return decoded;
      } else if (window.location.protocol === "http:" && kv.startsWith("shrincs_csrf=")) {
        return safeDecodeCookie(kv.slice("shrincs_csrf=".length));
      }
    }
    return null;
  }

  function makeIdempotencyKey() {
    if (typeof crypto !== "undefined" && typeof crypto.randomUUID === "function") return crypto.randomUUID();
    return "tri-" + Date.now() + "-" + Math.random().toString(36).slice(2, 12);
  }

  async function loadQueue() {
    const stateSel = $("[data-triage-state]");
    const laneSel = $("[data-triage-lane]");
    const statusEl = $("[data-triage-status]");
    const state = stateSel ? stateSel.value : "pending";
    const lane = laneSel ? laneSel.value : "";
    const qs = new URLSearchParams({ state, ...(lane ? { lane } : {}), limit: "100" });

    const res = await fetch(API + "/admin/questions/intake?" + qs.toString(), {
      credentials: "same-origin",
      cache: "no-store",
      headers: { Accept: "application/json" },
    });
    if (res.status === 401 || res.status === 403) {
      const authBox = $("[data-triage-auth-needed]");
      if (authBox) {
        authBox.hidden = false;
        const loginA = $("[data-triage-login]", authBox);
        if (loginA) loginA.href = "/auth/github/login?return_to=" + encodeURIComponent(window.location.pathname);
      }
      if (statusEl) statusEl.textContent = "Fresh maintainer browser session (<= 15 min) required.";
      return;
    }
    const body = await res.json().catch(() => ({}));
    items = Array.isArray(body.items) ? body.items : [];
    selectedIds = new Set([...selectedIds].filter((id) => items.some((x) => x.id === id && x.state === "pending")));

    const counts = body.counts || {};
    if (statusEl) {
      statusEl.textContent =
        "Pending: " +
        (counts.pending_trusted || 0) +
        " Priority Lane 1 · " +
        (counts.pending_community || 0) +
        " Community Lane · " +
        (counts.approved || 0) +
        " Published";
    }
    renderItems();
  }

  async function sendDecisions(decisions) {
    const statusEl = $("[data-triage-status]");
    const csrf = readCsrfCookie();
    const headers = {
      Accept: "application/json",
      "Content-Type": "application/json",
      "Idempotency-Key": makeIdempotencyKey(),
    };
    if (csrf) headers["X-CSRF-Token"] = csrf;
    if (statusEl) statusEl.textContent = "Applying " + decisions.length + " decision(s)...";
    const res = await fetch(API + "/admin/questions/intake/review", {
      method: "POST",
      credentials: "same-origin",
      cache: "no-store",
      headers,
      body: JSON.stringify({ decisions }),
    });
    const body = await res.json().catch(() => ({}));
    if (!res.ok) {
      if (statusEl) statusEl.textContent = "Error: " + (body.reason || body.error || ("HTTP " + res.status));
      return;
    }
    await loadQueue();
  }

  function updateBatchControls() {
    const btn = $("[data-triage-approve-selected]");
    if (!btn) return;
    btn.disabled = selectedIds.size === 0;
    btn.textContent = "1-Click Approve Selected (" + selectedIds.size + ")";
  }

  function renderItems() {
    const listEl = $("[data-triage-list]");
    if (!listEl) return;
    listEl.replaceChildren();
    if (items.length === 0) {
      listEl.appendChild(el("li", "ask-card muted", "No questions match this filter."));
      updateBatchControls();
      return;
    }

    for (const item of items) {
      const li = el("li", "ask-draft-item");
      const top = el("div", "ask-draft-top");

      const left = el("div", "ask-actions");
      if (item.state === "pending" || item.state === "held") {
        const chk = document.createElement("input");
        chk.type = "checkbox";
        chk.checked = selectedIds.has(item.id);
        chk.addEventListener("change", () => {
          if (chk.checked) selectedIds.add(item.id);
          else selectedIds.delete(item.id);
          updateBatchControls();
        });
        left.appendChild(chk);
      }
      left.append(
        el("strong", "mono", item.id),
        el(
          "span",
          item.lane === "trusted" ? "ask-badge ask-badge-trusted" : "ask-badge ask-badge-warn",
          item.lane === "trusted" ? "Lane 1: Whitelisted/Core" : "Lane 2: Community",
        ),
        el(
          "span",
          item.audit_state === "clean"
            ? "ask-badge ask-badge-trusted"
            : item.audit_state === "high_risk"
              ? "ask-badge ask-badge-bad"
              : "ask-badge ask-badge-warn",
          "Audit: " + item.audit_state,
        ),
        el("span", "muted", "by " + (item.asker_login || "Anonymous contributor") + " [" + item.asker_fingerprint + "]"),
      );
      top.appendChild(left);
      li.appendChild(top);

      li.appendChild(el("h3", null, item.title_raw || ""));
      li.appendChild(el("p", null, item.question_raw || ""));
      if (item.why_raw) li.appendChild(el("p", "note", "Why: " + item.why_raw));
      if (Array.isArray(item.targets) && item.targets.length > 0) {
        li.appendChild(el("p", "mono note", "Targets: " + item.targets.join(", ")));
      }

      if (item.audit && item.audit.checks) {
        const checksRow = el("div", "triage-checks");
        for (const [k, v] of Object.entries(item.audit.checks)) {
          const ok = v === "pass" || v === "clear" || v === "novel";
          const bad = v === "block" || v === "hold_sensitive";
          checksRow.appendChild(
            el("span", ok ? "ask-badge ask-badge-trusted" : bad ? "ask-badge ask-badge-bad" : "ask-badge ask-badge-warn", k + ": " + v),
          );
        }
        li.appendChild(checksRow);
        if (item.audit.reasoning) {
          li.appendChild(el("p", "note", "Blind panel note: " + item.audit.reasoning));
        }
      }

      if (item.suggested && item.suggested.question) {
        const sugBox = el("div", "ask-privacy-box");
        sugBox.append(
          el("strong", null, "Suggested neutral canonical rewrite: "),
          el("p", null, item.suggested.title + " — " + item.suggested.question),
        );
        li.appendChild(sugBox);
      }

      if (item.state === "pending" || item.state === "held") {
        const actions = el("div", "ask-actions");
        const approveBtn = el("button", "btn btn-primary", "1-Click Approve & Publish");
        approveBtn.type = "button";
        approveBtn.addEventListener("click", () => sendDecisions([{ id: item.id, decision: "approve" }]));
        actions.appendChild(approveBtn);

        if (item.suggested && item.suggested.question) {
          const approveSugBtn = el("button", "btn", "Approve Neutralized Rewrite");
          approveSugBtn.type = "button";
          approveSugBtn.addEventListener("click", () => sendDecisions([{ id: item.id, decision: "approve_suggested" }]));
          actions.appendChild(approveSugBtn);
        }

        const holdBtn = el("button", "btn", "Hold (Upstream Sensitivity)");
        holdBtn.type = "button";
        holdBtn.addEventListener("click", () =>
          sendDecisions([{ id: item.id, decision: "hold_sensitive", reason: "sensitive-upstream-hold" }]),
        );
        actions.appendChild(holdBtn);

        for (const reason of ["off-topic", "duplicate", "redirection-or-unbounded", "spam"]) {
          const decBtn = el("button", "btn", "Decline: " + reason);
          decBtn.type = "button";
          decBtn.addEventListener("click", () => sendDecisions([{ id: item.id, decision: "decline", reason }]));
          actions.appendChild(decBtn);
        }
        li.appendChild(actions);
      } else if (item.published_ask_id) {
        li.appendChild(el("p", "mono note", "Published as " + item.published_ask_id + " -> " + (item.published_task_id || "")));
      }

      listEl.appendChild(li);
    }
    updateBatchControls();
  }

  const selectCleanBtn = $("[data-triage-select-clean]");
  if (selectCleanBtn) {
    selectCleanBtn.addEventListener("click", () => {
      for (const item of items) {
        const engine = String(item.audit?.engine || "");
        if (
          item.state === "pending" &&
          item.lane === "trusted" &&
          item.audit_state === "clean" &&
          engine.startsWith("bedrock") &&
          engine !== "bedrock-panel-fallback"
        ) {
          selectedIds.add(item.id);
        }
      }
      renderItems();
    });
  }

  const approveSelBtn = $("[data-triage-approve-selected]");
  if (approveSelBtn) {
    approveSelBtn.addEventListener("click", () => {
      const list = [...selectedIds].map((id) => ({ id, decision: "approve" }));
      if (list.length > 0) void sendDecisions(list);
    });
  }

  for (const sel of ["[data-triage-state]", "[data-triage-lane]"]) {
    const node = $(sel);
    if (node) node.addEventListener("change", () => void loadQueue());
  }
  const refreshBtn = $("[data-triage-refresh]");
  if (refreshBtn) refreshBtn.addEventListener("click", () => void loadQueue());

  void loadQueue();
})();
