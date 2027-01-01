// Progressive-enhancement client for /ask/ (Ask Studio).
// Strict CSP: external script only, zero innerHTML/insertAdjacentHTML, zero inline styles, hardened __Host-shrincs_csrf
// cookie handling, safe untrusted-envelope unwrapping, and automatic URL-hash invite scrubbing.
(() => {
  const root = document.querySelector("[data-ask-studio]");
  if (!root || typeof fetch !== "function") return;

  const API = root.getAttribute("data-api-base") || "/api/v1";
  const SITE_ORIGIN = root.getAttribute("data-site-origin") || window.location.origin;
  const TARGET_ID_RE = /^[A-Z]{3,5}-[A-Za-z0-9.-]{1,120}$/;
  const HEX_BOUNDARY_RE = /^[0-9a-f]{8,64}$/i;

  let currentStanding = null;
  let contextTargets = [];
  let draftCards = [];

  function $(sel, scope = root) {
    return scope.querySelector(sel);
  }

  function el(tag, cls, text) {
    const node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined && text !== null) node.textContent = String(text);
    return node;
  }

  function isSafeHref(href) {
    return typeof href === "string" && (/^\/(?!\/)/.test(href) || /^https:\/\//i.test(href));
  }

  function safeLink(href, text, cls) {
    if (!isSafeHref(href)) return el("span", cls, text);
    const a = el("a", cls, text);
    a.href = href;
    if (/^https:/i.test(href)) a.rel = "noopener";
    return a;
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
    const parts = raw.split(";");
    let fallback = null;
    for (let i = 0; i < parts.length; i++) {
      const kv = parts[i].trim();
      if (kv.startsWith("__Host-shrincs_csrf=")) {
        const decoded = safeDecodeCookie(kv.slice("__Host-shrincs_csrf=".length));
        if (decoded) return decoded;
      } else if (window.location.protocol === "http:" && kv.startsWith("shrincs_csrf=")) {
        fallback = safeDecodeCookie(kv.slice("shrincs_csrf=".length));
      }
    }
    return window.location.protocol === "http:" ? fallback : null;
  }

  function unwrapText(val) {
    if (typeof val === "string") return val;
    if (!val || typeof val !== "object") return "";
    if (val._untrusted === true && typeof val.boundary === "string" && typeof val.content === "string") {
      if (!HEX_BOUNDARY_RE.test(val.boundary)) return "[malformed envelope]";
      const open = "<<<UNTRUSTED_" + val.boundary + ">>>";
      const close = "<<<END_UNTRUSTED_" + val.boundary + ">>>";
      let body = val.content;
      if (body.startsWith(open)) body = body.slice(open.length);
      if (body.endsWith(close)) body = body.slice(0, -close.length);
      return body.replace(/<<<(?:END_)?UNTRUSTED_[0-9a-fA-F]+>>>/g, "").trim();
    }
    return "";
  }

  function makeIdempotencyKey() {
    if (typeof crypto !== "undefined" && typeof crypto.randomUUID === "function") {
      return crypto.randomUUID();
    }
    return "ask-" + Date.now() + "-" + Math.random().toString(36).slice(2, 12);
  }

  async function apiGet(path) {
    const res = await fetch(API + path, {
      method: "GET",
      credentials: "same-origin",
      cache: "no-store",
      headers: { Accept: "application/json" },
    });
    const body = await res.json().catch(() => ({}));
    return { ok: res.ok, status: res.status, body };
  }

  async function apiPost(path, payload, withIdempotency = true) {
    const csrf = readCsrfCookie();
    const headers = {
      Accept: "application/json",
      "Content-Type": "application/json",
    };
    if (csrf) headers["X-CSRF-Token"] = csrf;
    if (withIdempotency) headers["Idempotency-Key"] = makeIdempotencyKey();
    const res = await fetch(API + path, {
      method: "POST",
      credentials: "same-origin",
      cache: "no-store",
      headers,
      body: JSON.stringify(payload || {}),
    });
    const body = await res.json().catch(() => ({}));
    return { ok: res.ok, status: res.status, body };
  }

  async function apiDelete(path) {
    const csrf = readCsrfCookie();
    const headers = {
      Accept: "application/json",
      "Content-Type": "application/json",
      "Idempotency-Key": makeIdempotencyKey(),
    };
    if (csrf) headers["X-CSRF-Token"] = csrf;
    const res = await fetch(API + path, {
      method: "DELETE",
      credentials: "same-origin",
      cache: "no-store",
      headers,
      body: "{}",
    });
    const body = await res.json().catch(() => ({}));
    return { ok: res.ok, status: res.status, body };
  }

  // Parse ?target=FND-000001,PIN-R4-net-node and #invite=shr_inv_...
  function parseInitialUrlContext() {
    const params = new URLSearchParams(window.location.search || "");
    const rawTargets = (params.get("target") || params.get("targets") || "")
      .split(",")
      .map((s) => s.trim())
      .filter((s) => TARGET_ID_RE.test(s));
    for (const t of rawTargets) {
      if (!contextTargets.includes(t) && contextTargets.length < 20) contextTargets.push(t);
    }

    let pendingInvite = null;
    const hash = window.location.hash || "";
    if (hash.startsWith("#invite=")) {
      const tok = decodeURIComponent(hash.slice("#invite=".length)).trim();
      if (/^shr_inv_[A-Za-z0-9_-]{10,120}$/.test(tok)) {
        pendingInvite = tok;
        try {
          sessionStorage.setItem("shrincs_pending_invite", tok);
        } catch {
          // ignore private-mode storage restriction
        }
      }
      // Scrub token from address bar immediately so it never lingers in history.
      if (window.history && typeof window.history.replaceState === "function") {
        window.history.replaceState(null, "", window.location.pathname + window.location.search);
      }
    } else {
      try {
        pendingInvite = sessionStorage.getItem("shrincs_pending_invite");
      } catch {
        pendingInvite = null;
      }
    }
    return pendingInvite;
  }

  function renderTargetChips() {
    const box = $("[data-target-chips]");
    if (!box) return;
    box.replaceChildren();
    for (const t of contextTargets) {
      const chip = el("span", "ask-chip");
      chip.append(el("span", null, t));
      const rm = el("button", null, "×");
      rm.type = "button";
      rm.setAttribute("aria-label", "Remove target " + t);
      rm.addEventListener("click", () => {
        contextTargets = contextTargets.filter((x) => x !== t);
        renderTargetChips();
      });
      chip.appendChild(rm);
      box.appendChild(chip);
    }
  }

  function renderExistingAnswers(answers, noteText) {
    const panel = $("[data-existing-answers]");
    if (!panel) return;
    panel.replaceChildren();
    const list = Array.isArray(answers) ? answers : [];
    if (list.length === 0 && !noteText) {
      panel.hidden = true;
      return;
    }
    panel.hidden = false;
    panel.appendChild(el("h3", null, "Related existing swarm findings & checks"));
    if (noteText) {
      panel.appendChild(el("p", "note", noteText));
    }
    const ul = el("ul", "rowlist");
    for (const item of list) {
      if (!item || typeof item.id !== "string") continue;
      const li = el("li");
      li.append(safeLink(item.href || ("/node/" + encodeURIComponent(item.id) + "/"), item.id, "mono"));
      li.append(el("span", "row-title", " — " + unwrapText(item.title)));
      if (item.kind) li.append(el("span", "row-meta", " (" + item.kind + ")"));
      ul.appendChild(li);
    }
    panel.appendChild(ul);
  }

  function renderDraftCards() {
    const wrap = $("[data-drafts-panel]");
    const listEl = $("[data-draft-cards]");
    const submitBtn = $("[data-submit-batch]");
    if (!wrap || !listEl || !submitBtn) return;

    listEl.replaceChildren();
    if (draftCards.length === 0) {
      wrap.hidden = true;
      return;
    }
    wrap.hidden = false;

    draftCards.forEach((card, idx) => {
      const li = el("li", "ask-draft-item");
      const top = el("div", "ask-draft-top");

      const includeLabel = el("label");
      const chk = document.createElement("input");
      chk.type = "checkbox";
      chk.checked = card.included !== false;
      chk.addEventListener("change", () => {
        card.included = chk.checked;
        updateBatchButtonLabel();
      });
      includeLabel.append(chk, el("strong", null, " Question #" + (idx + 1)));

      const badge = card.valid === false
        ? el("span", "ask-badge ask-badge-bad", card.validation_warning || "Needs edit")
        : el("span", "ask-badge ask-badge-trusted", "Pre-validated");

      const removeBtn = el("button", "btn", "Remove");
      removeBtn.type = "button";
      removeBtn.addEventListener("click", () => {
        draftCards.splice(idx, 1);
        renderDraftCards();
      });

      const rightTools = el("div", "ask-actions");
      rightTools.append(badge, removeBtn);
      top.append(includeLabel, rightTools);

      const titleField = el("div", "ask-field");
      titleField.appendChild(el("label", null, "Title (one line, <= 200 chars)"));
      const titleInput = el("input", "ask-input");
      titleInput.type = "text";
      titleInput.maxLength = 200;
      titleInput.value = card.title || "";
      titleInput.addEventListener("input", () => {
        card.title = titleInput.value;
      });
      titleField.appendChild(titleInput);

      const qField = el("div", "ask-field");
      qField.appendChild(el("label", null, "Decidable question (<= 1,000 chars)"));
      const qInput = el("textarea", "ask-textarea ask-textarea-compact");
      qInput.maxLength = 1000;
      qInput.value = card.question || "";
      qInput.addEventListener("input", () => {
        card.question = qInput.value;
      });
      qField.appendChild(qInput);

      const whyField = el("div", "ask-field");
      whyField.appendChild(el("label", null, "Why it matters (optional, <= 1,000 chars)"));
      const whyInput = el("input", "ask-input");
      whyInput.type = "text";
      whyInput.maxLength = 1000;
      whyInput.value = card.why || "";
      whyInput.addEventListener("input", () => {
        card.why = whyInput.value;
      });
      whyField.appendChild(whyInput);

      const targetsField = el("div", "ask-field");
      targetsField.appendChild(el("label", null, "Record / pin targets (comma-separated, optional)"));
      const targetsInput = el("input", "ask-input mono");
      targetsInput.type = "text";
      targetsInput.value = (card.targets || []).join(", ");
      targetsInput.addEventListener("input", () => {
        card.targets = targetsInput.value
          .split(",")
          .map((s) => s.trim())
          .filter(Boolean);
      });
      targetsField.appendChild(targetsInput);

      li.append(top, titleField, qField, whyField, targetsField);
      listEl.appendChild(li);
    });

    updateBatchButtonLabel();
  }

  function updateBatchButtonLabel() {
    const submitBtn = $("[data-submit-batch]");
    if (!submitBtn) return;
    const activeCount = draftCards.filter((c) => c.included !== false).length;
    submitBtn.disabled = activeCount === 0;
    submitBtn.textContent =
      activeCount <= 1
        ? "Queue question for pre-publication safety review"
        : "Queue all " + activeCount + " questions for pre-publication safety review";
  }

  async function refreshMyQuestions() {
    const box = $("[data-my-questions-list]");
    const section = $("[data-my-questions-section]");
    if (!box || !section) return;
    const res = await apiGet("/me/questions");
    if (!res.ok || !Array.isArray(res.body.questions)) return;
    section.hidden = false;
    box.replaceChildren();
    if (res.body.questions.length === 0) {
      box.appendChild(el("p", "muted", "No submitted questions yet."));
      return;
    }
    const ul = el("ul", "rowlist");
    for (const q of res.body.questions) {
      const li = el("li");
      const idSpan = el("span", "mono", q.id + " ");
      const stateBadge = el(
        "span",
        q.state === "approved"
          ? "ask-badge ask-badge-trusted"
          : q.state === "pending"
            ? "ask-badge ask-badge-warn"
            : "ask-badge ask-badge-bad",
        q.state === "pending" ? "in pre-publication review (private)" : q.state,
      );
      const attrNote = el(
        "span",
        "muted",
        " · " + (q.attribution === "anonymous" ? "Anonymous contributor" : "Named") + " · ",
      );
      li.append(idSpan, stateBadge, attrNote, el("strong", null, q.title || ""));
      if (q.published_ask_id) {
        li.append(el("span", null, " → "), safeLink("/questions/" + encodeURIComponent(q.published_ask_id) + "/", q.published_ask_id, "mono"));
      }
      if (q.published_task_id) {
        li.append(
          el("span", null, " ("),
          safeLink("/board/?task=" + encodeURIComponent(q.published_task_id), q.published_task_id, "mono"),
          el("span", null, q.task_in_backlog ? ", queued in auto-promote backlog)" : ", live in swarm window)"),
        );
      }
      if (q.decision_reason) {
        li.append(el("span", "muted", " — reason: " + q.decision_reason));
      }
      ul.appendChild(li);
    }
    box.appendChild(ul);
  }

  function applySignedInView(payload) {
    const signedOut = $("[data-ask-signed-out]");
    const signedIn = $("[data-ask-signed-in]");
    if (signedOut) signedOut.hidden = true;
    if (signedIn) signedIn.hidden = false;

    const st = payload.standing;
    currentStanding = st;

    const who = $("[data-ask-who]");
    if (who) who.textContent = "@" + st.login;

    const badge = $("[data-ask-lane-badge]");
    if (badge) {
      if (st.whitelisted) {
        badge.className = "ask-badge ask-badge-trusted";
        const srcMap = {
          "bitcoin-contributor": "Verified Bitcoin Core ecosystem contributor",
          "bitcoin-contributor-verified": "Verified Bitcoin Core ecosystem contributor",
          "whitelisted-asker": "Whitelisted researcher",
          "private-whitelist": "Invited researcher",
          implementer: "SHRINCS implementer",
          maintainer: "Platform maintainer",
        };
        badge.textContent = (srcMap[st.source] || "Whitelisted") + " · Priority Lane 1 (" + st.published_task_slots + " agents)";
      } else {
        badge.className = "ask-badge ask-badge-warn";
        badge.textContent = "Community Intake Lane · Lower Priority (" + st.submissions_per_day + "/day)";
      }
    }

    const quotaNote = $("[data-ask-quota]");
    if (quotaNote) {
      quotaNote.textContent = st.whitelisted
        ? "High-volume mode active: " +
          (st.drafts_per_day - st.drafts_used_today) +
          "/" +
          st.drafts_per_day +
          " hosted AI drafts and " +
          (st.submissions_per_day - st.submissions_used_today) +
          "/" +
          st.submissions_per_day +
          " question submissions remaining today (UTC). Paste single questions or a multi-bullet reading scratchpad."
        : "Community mode: " +
          (st.submissions_per_day - st.submissions_used_today) +
          "/" +
          st.submissions_per_day +
          " plain-text question submissions remaining today (UTC). Recent Bitcoin Core contributor or holding an invite? Unlock Priority Lane 1 below.";
    }

    const sharpenBtn = $("[data-btn-sharpen]");
    if (sharpenBtn) sharpenBtn.hidden = !st.bedrock_draft_enabled;

    const upgradeBox = $("[data-community-upgrade]");
    if (upgradeBox) upgradeBox.hidden = st.whitelisted;

    const tokenToggle = $("[data-toggle-token-drawer]");
    if (tokenToggle) tokenToggle.hidden = !st.ask_token_allowed;

    const triageLink = $("[data-maintainer-triage-link]");
    if (triageLink) triageLink.hidden = !payload.maintainer;

    const namedLabel = $("[data-attr-named-label]");
    if (namedLabel) namedLabel.textContent = "Attribute publicly to @" + st.login + " (once approved)";
  }

  async function initLiveReleaseLink() {
    const linkEl = $("[data-live-release-link]");
    if (!linkEl) return;
    try {
      const res = await fetch(API + "/status/live", { credentials: "omit", cache: "no-store" });
      if (!res.ok) return;
      const data = await res.json();
      const sha = data && data.service && typeof data.service.release === "string" ? data.service.release : "";
      if (/^[0-9a-f]{40}$/i.test(sha)) {
        linkEl.href = "https://github.com/shrincsnet/shrincs.review/tree/" + sha + "/rust-api/src";
        linkEl.textContent = "Audit exact deployed Rust API commit (" + sha.slice(0, 10) + ")";
      }
    } catch {
      // static fallback link remains intact
    }
  }

  function wireEvents() {
    const loginBtn = $("[data-ask-login]");
    if (loginBtn) {
      const ret = window.location.pathname + window.location.search;
      loginBtn.href = "/auth/github/login?intent=ask&return_to=" + encodeURIComponent(ret);
    }

    const addTargetBtn = $("[data-add-target]");
    const targetInput = $("[data-target-input]");
    if (addTargetBtn && targetInput) {
      const add = () => {
        const val = targetInput.value.trim();
        if (!val) return;
        for (const part of val.split(",").map((s) => s.trim()).filter(Boolean)) {
          if (TARGET_ID_RE.test(part) && !contextTargets.includes(part) && contextTargets.length < 20) {
            contextTargets.push(part);
          }
        }
        targetInput.value = "";
        renderTargetChips();
      };
      addTargetBtn.addEventListener("click", add);
      targetInput.addEventListener("keydown", (ev) => {
        if (ev.key === "Enter") {
          ev.preventDefault();
          add();
        }
      });
    }

    const statusMsg = $("[data-composer-status]");
    const setStatus = (msg) => {
      if (statusMsg) statusMsg.textContent = msg;
    };

    const sharpenBtn = $("[data-btn-sharpen]");
    const rawInput = $("[data-raw-notes]");
    if (sharpenBtn && rawInput) {
      sharpenBtn.addEventListener("click", async () => {
        const text = rawInput.value.trim();
        if (!text) {
          setStatus("Type a question or paste a bulleted list of scratchpad notes first.");
          return;
        }
        sharpenBtn.disabled = true;
        setStatus("Sharpening with zero-retention hosted AI & checking live corpus (nothing is stored or published)...");
        const res = await apiPost("/questions/draft", { text, context_targets: contextTargets }, false);
        sharpenBtn.disabled = false;
        if (!res.ok) {
          setStatus("Drafting refused: " + (res.body.reason || res.body.error || ("HTTP " + res.status)));
          return;
        }
        renderExistingAnswers(res.body.existing_answers, res.body.existing_coverage_note);
        const cards = Array.isArray(res.body.drafts) ? res.body.drafts : [];
        draftCards = cards.map((c) => ({
          included: true,
          title: c.title || "",
          question: c.question || "",
          why: c.why || "",
          targets: Array.isArray(c.targets) ? c.targets : contextTargets.slice(),
          valid: c.valid !== false,
          validation_warning: c.validation_warning || null,
        }));
        renderDraftCards();
        setStatus(
          "Prepared " +
            draftCards.length +
            " editable question card" +
            (draftCards.length === 1 ? "" : "s") +
            " (" +
            (res.body.engine || "stateless") +
            "). Review or edit below, then click Queue.",
        );
      });
    }

    const precheckBtn = $("[data-btn-precheck]");
    if (precheckBtn && rawInput) {
      precheckBtn.addEventListener("click", async () => {
        const text = rawInput.value.trim();
        if (!text) {
          setStatus("Type your question first.");
          return;
        }
        precheckBtn.disabled = true;
        setStatus("Checking corpus findings, candidate targets, and duplicates...");
        const res = await apiPost("/questions/precheck", { text, targets: contextTargets }, false);
        precheckBtn.disabled = false;
        if (!res.ok) {
          setStatus("Precheck error: " + (res.body.reason || res.body.error || ("HTTP " + res.status)));
          return;
        }
        renderExistingAnswers(res.body.existing_answers, null);
        const suggestedTargets =
          contextTargets.length > 0
            ? contextTargets.slice()
            : (res.body.candidate_targets || [])
                .slice(0, 3)
                .map((t) => t.id)
                .filter(Boolean);
        const firstLine = text.split("\n")[0].trim().slice(0, 180);
        draftCards = [
          {
            included: true,
            title: firstLine,
            question: text.slice(0, 1000),
            why: "",
            targets: suggestedTargets,
            valid: res.body.valid !== false,
            validation_warning: res.body.validation_warning || null,
          },
        ];
        renderDraftCards();
        setStatus("Ready to review and submit into the pre-publication quarantine.");
      });
    }

    const manualBtn = $("[data-btn-manual-card]");
    if (manualBtn && rawInput) {
      manualBtn.addEventListener("click", () => {
        const text = rawInput.value.trim();
        draftCards.push({
          included: true,
          title: text ? text.split("\n")[0].trim().slice(0, 180) : "",
          question: text ? text.slice(0, 1000) : "",
          why: "",
          targets: contextTargets.slice(),
          valid: true,
          validation_warning: null,
        });
        renderDraftCards();
      });
    }

    const submitBatchBtn = $("[data-submit-batch]");
    if (submitBatchBtn) {
      submitBatchBtn.addEventListener("click", async () => {
        const chosen = draftCards.filter((c) => c.included !== false);
        if (chosen.length === 0) return;
        const anonRadio = root.querySelector("input[name='ask-attribution'][value='anonymous']");
        const attribution = anonRadio && anonRadio.checked ? "anonymous" : "named";
        const payload = {
          attribution,
          questions: chosen.map((c) => ({
            title: (c.title || "").trim(),
            question: (c.question || "").trim(),
            ...(c.why && c.why.trim() ? { why: c.why.trim() } : {}),
            targets: Array.isArray(c.targets) ? c.targets : [],
            attribution,
          })),
        };
        submitBatchBtn.disabled = true;
        setStatus("Submitting " + chosen.length + " question(s) to private pre-publication safety quarantine...");
        const res = await apiPost("/questions/batch", payload, true);
        submitBatchBtn.disabled = false;
        if (!res.ok) {
          setStatus("Submission refused: " + (res.body.reason || res.body.error || ("HTTP " + res.status)));
          return;
        }
        draftCards = [];
        renderDraftCards();
        if (rawInput) rawInput.value = "";
        setStatus(
          "Queued " +
            res.body.count +
            " question(s) in the private pre-publication pipeline (" +
            res.body.lane +
            " lane). Nothing is public until approved.",
        );
        const stRes = await apiGet("/questions/standing");
        if (stRes.ok && stRes.body.standing) applySignedInView(stRes.body);
        await refreshMyQuestions();
      });
    }

    // 1-click live Bitcoin Core commit verification
    const verifyBtn = $("[data-verify-btc]");
    if (verifyBtn) {
      verifyBtn.addEventListener("click", async () => {
        verifyBtn.disabled = true;
        setStatus("Checking public merged commits in bitcoin/bitcoin, bitcoin-core/secp256k1, and bitcoin/bips...");
        const res = await apiPost("/questions/verify-contributor", {}, true);
        verifyBtn.disabled = false;
        if (res.ok && res.body.verified) {
          applySignedInView({ standing: res.body.standing, maintainer: false });
          setStatus("Verified public commits (" + (res.body.repos || []).join(", ") + ") — Priority Lane 1 unlocked!");
        } else {
          setStatus(
            res.ok
              ? "No public commits matched your GitHub numeric ID in bitcoin/bitcoin, secp256k1, or bips. You can still submit in the Community Lane."
              : "Verification check failed: " + (res.body.reason || res.body.error),
          );
        }
      });
    }

    // Invite code redemption
    const redeemBtn = $("[data-redeem-invite]");
    const inviteInput = $("[data-invite-input]");
    if (redeemBtn && inviteInput) {
      redeemBtn.addEventListener("click", async () => {
        const tok = inviteInput.value.trim();
        if (!tok) return;
        redeemBtn.disabled = true;
        const res = await apiPost("/questions/redeem-invite", { invite_token: tok }, true);
        redeemBtn.disabled = false;
        if (res.ok && res.body.redeemed) {
          inviteInput.value = "";
          applySignedInView({ standing: res.body.standing, maintainer: false });
          setStatus("Invite redeemed — Priority Lane 1 and hosted AI drafting unlocked!");
        } else {
          setStatus("Invite error: " + (res.body.reason || res.body.error || ("HTTP " + res.status)));
        }
      });
    }

    // Self-audit stored data drawer
    const inspectBtn = $("[data-inspect-stored]");
    const storedDrawer = $("[data-stored-drawer]");
    const storedPre = $("[data-stored-json]");
    if (inspectBtn && storedDrawer && storedPre) {
      inspectBtn.addEventListener("click", async () => {
        if (!storedDrawer.hidden) {
          storedDrawer.hidden = true;
          return;
        }
        storedDrawer.hidden = false;
        storedPre.textContent = "Loading exact SQLite projection...";
        const res = await apiGet("/me/stored-data");
        storedPre.textContent = res.ok ? JSON.stringify(res.body, null, 2) : "Error loading stored data.";
      });
    }

    // Scoped shr_ask_ token drawer
    const tokenToggle = $("[data-toggle-token-drawer]");
    const tokenDrawer = $("[data-token-drawer]");
    const mintTokenBtn = $("[data-mint-ask-token]");
    const tokenLabelInput = $("[data-ask-token-label]");
    const tokenOut = $("[data-ask-token-output]");
    if (tokenToggle && tokenDrawer) {
      tokenToggle.addEventListener("click", () => {
        tokenDrawer.hidden = !tokenDrawer.hidden;
      });
    }
    if (mintTokenBtn && tokenOut) {
      mintTokenBtn.addEventListener("click", async () => {
        mintTokenBtn.disabled = true;
        const label = tokenLabelInput ? tokenLabelInput.value.trim() : "";
        const res = await apiPost("/auth/ask-tokens", label ? { label } : {}, true);
        mintTokenBtn.disabled = false;
        if (!res.ok) {
          tokenOut.hidden = false;
          tokenOut.textContent = "Error: " + (res.body.reason || res.body.error);
          return;
        }
        const tok = res.body.access_token;
        tokenOut.hidden = false;
        tokenOut.textContent =
          "Scoped ask-only token (shown once; SHA-256 hash stored):\n" +
          tok +
          "\n\nClaude Code MCP setup:\nclaude mcp add --transport http shrincs-review " +
          SITE_ORIGIN +
          "/api/v1/mcp --header \"Authorization: Bearer " +
          tok +
          "\"";
      });
    }

    // 1-click sign out & session revocation
    const signOutBtn = $("[data-sign-out]");
    if (signOutBtn) {
      signOutBtn.addEventListener("click", async () => {
        signOutBtn.disabled = true;
        await apiDelete("/auth/sessions/current");
        window.location.reload();
      });
    }
  }

  async function boot() {
    const pendingInvite = parseInitialUrlContext();
    renderTargetChips();
    wireEvents();
    void initLiveReleaseLink();

    const stRes = await apiGet("/questions/standing");
    if (!stRes.ok || !stRes.body || !stRes.body.standing) {
      const signedOut = $("[data-ask-signed-out]");
      if (signedOut) signedOut.hidden = false;
      return;
    }

    applySignedInView(stRes.body);

    if (pendingInvite && !stRes.body.standing.whitelisted) {
      const red = await apiPost("/questions/redeem-invite", { invite_token: pendingInvite }, true);
      try {
        sessionStorage.removeItem("shrincs_pending_invite");
      } catch {
        // ignore
      }
      if (red.ok && red.body.standing) {
        applySignedInView({ standing: red.body.standing, maintainer: stRes.body.maintainer });
      }
    }

    await refreshMyQuestions();
  }

  void boot();
})();
