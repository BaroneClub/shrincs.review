// /ask/: sign in, type one question or many, send them for approval, and follow what was sent.
// The text rules (what is a list, titles, refusals in plain words) are in /js/ask-text.js.
// Strict CSP: an external file, no innerHTML, no inline style. Contributor text goes in as textContent only.
// The draft lives in this tab's sessionStorage until the server has accepted it. It never goes into an address.
(() => {
  const root = document.querySelector("[data-ask]");
  const T = window.shrincsAskText;
  if (!root || !T || typeof fetch !== "function") return;

  const API = "/api/v1";
  const DRAFT = "shrincs_ask_draft";
  const INVITE = "shrincs_ask_invite";
  const ANSWERS = "shrincs_ask_answers";
  const PAGE = 10;
  const SEND_BYTES = 60000;
  const AI_TEXT_MAX = 16000;
  const AI_GROUP = 10;
  const HEX_BOUNDARY_RE = /^[0-9a-f]{8,64}$/i;

  const $ = (name) => root.querySelector("[data-ask-" + name + "]");
  const box = $("box");
  const login = $("login");
  const sendButton = $("send");
  const wordButton = $("word");

  const state = {
    me: null, // the standing of the signed-in person
    csrf: null, // the cookie the standing was read with
    dead: null, // the cookie of a session that has ended
    signIn: null, // how a GitHub sign-in that failed ended, until it is said
    owner: null, // who wrote the draft, once known: it is dropped when somebody else signs in
    rows: null, // the list, or null while the box shows
    source: "", // the text the list was made from
    ai: false, // the list came from "Help me word it"
    touched: false, // a row was edited or removed
    lead: "",
    known: [], // records that may already answer the list, named by the model
    settling: false, // the list has just opened: the same button must not send it with the same press
    anonymous: false,
    targets: [],
    named: [], // the records this visit's address named
    attempt: null, // a send whose answer is not known yet: { key, wire, known, at }
    sent: null, // GET /me/questions, newest first; null until it was read
    asked: new Set(), // the texts of those that wait or were approved
    shown: PAGE,
    busy: "",
  };

  // ---- small parts ------------------------------------------------------------------------------------------------

  function el(tag, cls, text) {
    const node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined && text !== null) node.textContent = String(text);
    return node;
  }

  function link(href, text) {
    if (!/^\/(?!\/)/.test(href) && !/^https:\/\//i.test(href)) return el("span", "", text);
    const a = el("a", "", text);
    a.href = href;
    if (/^https:/i.test(href)) a.rel = "noopener";
    return a;
  }

  function linkButton(text, onPress, name) {
    const b = el("button", "ask-link", text);
    b.type = "button";
    if (name) b.setAttribute("aria-label", name);
    b.addEventListener("click", onPress);
    return b;
  }

  /** Fills a status line. `parts` are strings and nodes; the tone is "bad", "good" or nothing. */
  function say(node, tone, ...parts) {
    node.replaceChildren(...parts.filter((p) => p !== "" && p !== null && p !== undefined));
    if (tone) node.setAttribute("data-tone", tone);
    else node.removeAttribute("data-tone");
  }
  const status = (tone, ...parts) => say($("status"), tone, ...parts);
  const greet = (...parts) => say($("greeting"), "", ...parts);

  /** A refusal as parts of a status line: its sentence, with a link to the record it names. */
  function told(problem) {
    if (!problem.id) return [problem.text];
    const href = T.hrefOf(problem.id);
    return [problem.text + " ", href ? link(href, problem.id) : problem.id];
  }

  const plural = (n, one, many) => n + " " + (n === 1 ? one : many || one + "s");
  const pause = (ms) => new Promise((done) => setTimeout(done, ms));

  const store = {
    get(key) {
      try {
        return JSON.parse(sessionStorage.getItem(key) || "null");
      } catch {
        return null;
      }
    },
    set(key, value) {
      try {
        sessionStorage.setItem(key, JSON.stringify(value));
        return true;
      } catch {
        return false;
      }
    },
    drop(key) {
      try {
        sessionStorage.removeItem(key);
      } catch {
        // Storage is blocked: there is nothing to remove.
      }
    },
  };

  /** Text from the API. Contributor text comes wrapped in an untrusted envelope: only its content is shown. */
  function unwrapText(val) {
    if (typeof val === "string") return val;
    if (!val || val._untrusted !== true || typeof val.boundary !== "string" || typeof val.content !== "string") return "";
    if (!HEX_BOUNDARY_RE.test(val.boundary)) return "[malformed envelope]";
    return val.content.replace(/<<<(?:END_)?UNTRUSTED_[0-9a-fA-F]+>>>/g, "").trim();
  }

  function readCsrf() {
    const secure = window.location.protocol !== "http:";
    for (const name of secure ? ["__Host-shrincs_csrf="] : ["__Host-shrincs_csrf=", "shrincs_csrf="]) {
      const part = (document.cookie || "").split(";").map((c) => c.trim()).find((c) => c.startsWith(name));
      if (!part) continue;
      try {
        const value = decodeURIComponent(part.slice(name.length));
        if (value) return value;
      } catch {
        // A damaged cookie counts as none: the person signs in again.
      }
    }
    return null;
  }

  function newKey() {
    if (typeof crypto !== "undefined" && typeof crypto.randomUUID === "function") return crypto.randomUUID();
    return "ask-" + Date.now() + "-" + Math.random().toString(36).slice(2, 12);
  }

  /**
   * One API call; it never throws. `lost` means nobody knows whether the server did it: no answer, or a 5xx.
   * `blocked` is a refusal that is not the API's own (the firewall answers with a page, not JSON).
   */
  async function api(method, path, payload, { key, wait = 30000 } = {}) {
    const headers = { Accept: "application/json" };
    if (method !== "GET") {
      headers["Content-Type"] = "application/json";
      headers["Idempotency-Key"] = key || newKey();
      const csrf = readCsrf();
      if (csrf) headers["X-CSRF-Token"] = csrf;
    }
    const stop = new AbortController();
    const timer = setTimeout(() => stop.abort(), wait);
    try {
      const res = await fetch(API + path, {
        method, headers, credentials: "same-origin", cache: "no-store", signal: stop.signal,
        body: method === "GET" ? undefined : JSON.stringify(payload || {}),
      });
      const body = await res.json().catch(() => null);
      const reason = body ? String(body.reason || body.error || "") : "";
      return {
        ok: res.ok && body !== null,
        status: res.status,
        body: body || {},
        reason,
        lost: (res.ok && body === null) || (res.status >= 500 && !/writes-overloaded/.test(reason)),
        blocked: body === null && res.status >= 400 && res.status < 500,
      };
    } catch {
      return { ok: false, status: 0, body: {}, reason: "", lost: true, blocked: false };
    } finally {
      clearTimeout(timer);
    }
  }

  /** Why a call that is not a send failed, in one sentence. */
  function problemOf(res) {
    if (res.blocked) return { about: "site", text: "Our firewall blocked this request. Wait five minutes and try again.", id: null };
    if (res.status === 401) return { about: "session", text: "Sign in again to go on. Your text stays here.", id: null };
    if (res.status === 0) return { about: "site", text: "No connection. Try again.", id: null };
    return T.reasonOf(res.reason, res.body.retry_after);
  }

  // ---- the draft --------------------------------------------------------------------------------------------------

  const hasDraft = () => Boolean(box.value.trim() || (state.rows && state.rows.length));

  function save(leaving) {
    if (!hasDraft() && !state.targets.length && !state.attempt) {
      store.drop(DRAFT);
      return true;
    }
    return store.set(DRAFT, {
      text: box.value,
      rows: state.rows && state.rows.map(({ n, question, title, auto, why, targets, refusal, note }) => ({ n, question, title, auto, why, targets, refusal, note })),
      source: state.source,
      ai: state.ai,
      touched: state.touched,
      lead: state.lead,
      known: state.known,
      anonymous: state.anonymous,
      targets: state.targets,
      attempt: state.attempt,
      owner: state.owner,
      leaving: Boolean(leaving),
    });
  }

  function restore(draft) {
    box.value = typeof draft.text === "string" ? draft.text : "";
    state.rows = Array.isArray(draft.rows) && draft.rows.length ? draft.rows : null;
    state.source = draft.source || "";
    state.ai = Boolean(draft.ai);
    state.touched = Boolean(draft.touched);
    state.lead = draft.lead || "";
    state.known = Array.isArray(draft.known) ? draft.known : [];
    state.anonymous = Boolean(draft.anonymous);
    state.targets = Array.isArray(draft.targets) ? draft.targets.filter((t) => T.TARGET_ID_RE.test(t)) : [];
    state.attempt = draft.attempt || null;
    state.owner = draft.owner || null;
  }

  function clearDraft() {
    box.value = "";
    Object.assign(state, { rows: null, source: "", ai: false, touched: false, lead: "", known: [], targets: [], attempt: null, owner: state.me ? state.me.person_id : null });
    store.drop(DRAFT);
  }

  // ---- questions --------------------------------------------------------------------------------------------------

  function makeRow(question, n, more = {}) {
    return { n, question, title: T.titleOf(question), auto: true, why: "", targets: state.targets.slice(), refusal: null, note: "", ...more };
  }

  /** What is wrong with a question as it stands, or null. `before` maps the texts of the rows above it to their rows. */
  function rowProblem(row, before = new Map()) {
    const text = T.plain(row.question);
    const twin = text && before.get(text);
    if (text && !twin) before.set(text, row);
    const local = T.localProblem(row);
    if (local) return local;
    if (twin) return { text: "This repeats question " + twin.n + ". Remove one." };
    if (state.asked.has(text)) return { text: "You already sent this question. It is under “Questions you sent”." };
    return row.refusal;
  }

  const rowProblems = () => {
    const before = new Map();
    return state.rows.map((row) => rowProblem(row, before));
  };
  const readyRows = () => {
    const problems = rowProblems();
    return state.rows.filter((_, i) => !problems[i]);
  };
  const inBox = () => T.splitQuestions(box.value);

  const unlimited = () => Boolean(state.me) && /^(?:maintainer|implementer)$/.test(state.me.source);
  const leftToday = () => {
    if (!state.me) return 0;
    return unlimited() ? Infinity : Math.max(0, state.me.submissions_per_day - state.me.submissions_used_today);
  };
  const openAtOnce = () => Number(root.getAttribute(state.me && state.me.whitelisted ? "data-trusted-open" : "data-community-open")) || 0;
  const askerName = () => (state.anonymous ? "Anonymous" : "@" + (state.me ? state.me.login : ""));

  // ---- drawing ----------------------------------------------------------------------------------------------------

  const ROLES = {
    maintainer: "maintainer",
    implementer: "SHRINCS implementer",
    "bitcoin-contributor": "Bitcoin contributor",
    "bitcoin-contributor-verified": "Bitcoin contributor",
    "whitelisted-asker": "invited",
    "private-whitelist": "invited",
  };

  function drawAccount() {
    const me = state.me;
    $("who").textContent = me ? "@" + me.login : "Checking your sign-in";
    $("role").textContent = me && ROLES[me.source] ? ", " + ROLES[me.source] : "";
    $("left").textContent = !me ? "" : unlimited() ? "No daily limit" : leftToday() ? leftToday() + " left today" : "0 left today, more at 00:00 UTC";
    $("review").hidden = !me || me.source !== "maintainer";
    $("name-label").textContent = me ? "@" + me.login : "Your GitHub name";
    for (const input of root.querySelectorAll("input[name='ask-name']")) input.checked = (input.value === "anonymous") === state.anonymous;
    const trusted = Boolean(me && me.whitelisted);
    root.setAttribute("data-lane", trusted ? "trusted" : "community");
    $("label").textContent = trusted ? "Your questions, one or many" : "Your question";
    $("hint").textContent = trusted ? "Up to 50 at a time, each on its own line. No web links." : "More than one? Put each on its own line. No web links.";
    box.placeholder = trusted
      ? "Rough notes are fine. Example:\nold backup restored: can it sign twice with one key?\nbatch verify: is a wrong parity bit rejected?"
      : "Example: If a wallet is restored from an old backup, can it sign twice with the same one-time key?";
  }

  function setSession(name) {
    root.setAttribute("data-state", name);
    if (name === "out") {
      state.me = null;
      state.csrf = null;
    }
    drawAccount();
    draw();
    drawSent();
  }

  /** Everything that follows from the text, the list and the name choice. */
  function draw() {
    root.setAttribute("data-mode", state.rows ? "list" : "box");
    $("anonymous").hidden = !state.anonymous || root.getAttribute("data-state") === "out";
    const about = $("about-ids");
    about.replaceChildren(...state.targets.flatMap((id, i) => {
      const href = T.hrefOf(id);
      return [i ? ", " : "", href ? link(href, id) : id];
    }));
    $("about").hidden = !state.targets.length || Boolean(state.rows);

    let label;
    if (state.rows) {
      const ready = readyRows().length;
      const left = state.me ? Math.min(ready, leftToday()) : ready;
      label = "Send " + (state.rows.length > 1 && left ? left + " " : "") + "for approval as " + askerName();
      drawSummary(ready);
    } else {
      $("rows").replaceChildren();
      const { items, joined } = inBox();
      label = items.length > 1 ? "Check my " + items.length + " questions" : joined ? "Check my question" : "Send for approval as " + askerName();
      const long = items.length === 1 ? items[0].length : 0;
      const over = long > T.QUESTION_MAX;
      const count = $("count");
      count.hidden = long <= 900;
      count.textContent = long + " of " + T.QUESTION_MAX + " characters." + (over && !joined ? " Shorten it, or put each question on its own line." : "");
      if (over) count.setAttribute("data-tone", "bad");
      else count.removeAttribute("data-tone");
    }
    if (root.getAttribute("data-state") === "checking") label = "Send for approval";
    sendButton.textContent = state.busy || label;
    const off = Boolean(state.busy) || state.settling || root.getAttribute("data-state") === "checking";
    for (const b of [sendButton, wordButton]) {
      if (off) b.setAttribute("aria-disabled", "true");
      else b.removeAttribute("aria-disabled");
    }
  }

  function busy(label) {
    state.busy = label;
    // What is on its way cannot be changed any more, so nothing may look as if it could.
    box.readOnly = Boolean(label);
    $("list").inert = Boolean(label);
    $("names").disabled = Boolean(label);
    draw();
  }

  function drawSummary(ready) {
    const problems = rowProblems();
    const bad = state.rows.filter((_, i) => problems[i]);
    const parts = [];
    if (bad.length) {
      const first = bad[0];
      parts.push(
        bad.length === 1 ? "1 needs a change: " : bad.length + " need a change, first ",
        linkButton("question " + first.n, () => focusRow(state.rows.find((r) => r.n === first.n) || state.rows[0])),
        ". ",
      );
    }
    if (ready && state.rows.length > 1) parts.push(ready + " ready. ");
    if (state.me && ready > leftToday()) parts.push("You have " + leftToday() + " left today. The other " + (ready - leftToday()) + " wait in this tab. ");
    if (state.me && ready > openAtOnce()) {
      parts.push("Once approved, " + (openAtOnce() === 1 ? "one of your questions is" : "up to " + openAtOnce() + " of your questions are") + " open to agents at a time. The rest wait their turn.");
    }
    const key = parts.map((p) => (typeof p === "string" ? p : p.textContent)).join("");
    if ($("summary").textContent !== key) say($("summary"), "", ...parts);
  }

  function focusRow(row) {
    const item = row.node;
    const target = item && item.querySelector("textarea, .ask-row-acts button");
    if (!target) return;
    target.focus({ preventScroll: true });
    item.scrollIntoView({ block: "center" });
  }

  function drawRowProblem(row, problem) {
    row.problemNode.replaceChildren(...(problem ? told({ ...problem, text: "Needs a change. " + problem.text }) : []));
    row.problemNode.hidden = !problem;
    if (!row.input) return;
    if (problem) row.input.setAttribute("aria-invalid", "true");
    else row.input.removeAttribute("aria-invalid");
  }

  /** After a change in one row: every row's problem can change with it (a repeat, for one). */
  function refreshList() {
    const problems = rowProblems();
    state.rows.forEach((row, i) => drawRowProblem(row, problems[i]));
    drawListHead();
    save();
    draw();
  }

  function field(label, id, tag, value, onInput) {
    const name = el("label", "", label);
    name.htmlFor = id;
    const input = el(tag);
    input.id = id;
    input.value = value;
    if (tag === "textarea") input.rows = 3;
    input.addEventListener("input", () => {
      onInput(input.value);
      state.touched = true;
      refreshList();
    });
    return [name, input];
  }

  function drawRow(row) {
    const item = row.node || el("li", "ask-row");
    row.node = item;
    item.className = "ask-row" + (row.open ? " is-open" : "");
    const main = el("div", "ask-row-main");
    row.input = null;
    row.problemNode = el("p", "ask-row-problem");
    row.problemNode.id = "ask-row-" + row.n + "-problem";
    row.problemNode.hidden = true;
    main.append(row.problemNode);
    item.replaceChildren(el("span", "ask-row-n", row.n + "."), main);

    if (!row.open) {
      if (!row.auto && row.title !== row.question) main.append(el("p", "ask-row-title", row.title));
      main.append(el("p", "ask-row-text", row.question));
      if (row.why) main.append(el("p", "ask-row-more", "Why it matters: " + row.why));
      if (row.targets.length) main.append(el("p", "ask-row-more", "About " + row.targets.join(", ")));
      if (row.note) main.append(el("p", "ask-row-more", "Your note: " + T.cut(row.note, 240)));
      const acts = el("div", "ask-row-acts");
      acts.append(
        linkButton("Edit", () => openRow(row), "Edit question " + row.n),
        linkButton("Remove", () => removeRow(row), "Remove question " + row.n),
      );
      item.append(acts);
      return;
    }

    const edit = el("div", "ask-edit");
    const id = "ask-row-" + row.n + "-";
    let titleInput = null;
    const [questionLabel, question] = field("Question " + row.n, id + "question", "textarea", row.question, (v) => {
      row.question = v;
      row.refusal = null;
      if (row.auto) {
        row.title = T.titleOf(v);
        titleInput.value = row.title;
      }
    });
    question.rows = 4;
    question.setAttribute("aria-describedby", row.problemNode.id);
    row.input = question;
    const [titleLabel, title] = field("Title, shown in lists", id + "title", "input", row.title, (v) => {
      row.auto = !v.trim();
      row.title = v.trim() ? v : T.titleOf(row.question);
      row.refusal = null;
    });
    titleInput = title;
    const why = field("Why it matters (optional)", id + "why", "textarea", row.why, (v) => {
      row.why = v;
      row.refusal = null;
    });
    const records = field("Related records (optional, for example FND-000012)", id + "records", "input", row.targets.join(", "), (v) => {
      row.targets = [...new Set(v.split(/[\s,]+/).filter(Boolean))];
      row.refusal = null;
    });
    const more = el("details", "fold");
    const inner = el("div");
    inner.append(titleLabel, title, ...why, ...records);
    more.append(el("summary", "", "Title, why it matters, related records"), inner);
    const done = el("button", "btn", "Done");
    done.type = "button";
    done.addEventListener("click", () => {
      row.open = false;
      drawRow(row);
      refreshList();
      focusRow(row);
    });
    edit.append(questionLabel, question, more, done);
    main.append(edit);
  }

  function openRow(row) {
    if (state.busy) return;
    row.open = true;
    drawRow(row);
    refreshList();
    focusRow(row);
  }

  function removeRow(row) {
    if (state.busy) return;
    const at = state.rows.indexOf(row);
    state.rows.splice(at, 1);
    state.touched = true;
    row.node.remove();
    if (!state.rows.length) {
      // The wording was the model's: the person's own notes come back.
      if (state.ai) backToBox();
      else {
        clearDraft();
        draw();
        box.focus();
      }
      return;
    }
    refreshList();
    focusRow(state.rows[Math.min(at, state.rows.length - 1)]);
  }

  function drawListHead() {
    const n = state.rows.length;
    $("list-title").textContent = n === 1 ? "Check your question" : "Check your " + n + " questions";
    const known = state.known.flatMap((id, i) => {
      const href = T.hrefOf(id);
      return [i ? ", " : "", href ? link(href, id) : id];
    });
    $("list-lead").replaceChildren(state.lead, ...(known.length ? [" We may already have an answer: ", ...known, ". Read it before you send."] : []));
    const extras = state.rows.some((r) => r.why || !r.auto || r.targets.join() !== state.targets.join());
    $("back").textContent = state.ai ? "Start again from my text" : extras ? "Back to my text (drops titles, reasons and records)" : "Back to my text";
    // The same text read the other way: as one question, or line by line.
    const lines = state.ai || state.touched ? 0 : T.splitQuestions(state.source, true).items.length;
    $("one").hidden = lines < 2;
    $("one").textContent = n === 1 ? "Split into " + lines + " questions" : "This is one question";
  }

  function drawList() {
    for (const row of state.rows) drawRow(row);
    $("rows").replaceChildren(...state.rows.map((r) => r.node));
    refreshList();
  }

  function openList(rows, { ai = false, lead = "", known = [] } = {}) {
    Object.assign(state, { rows, ai, touched: false, source: box.value, lead, known, settling: true });
    setTimeout(() => {
      state.settling = false;
      draw();
    }, 600);
    status("");
    greet("");
    drawList();
    $("list-title").focus({ preventScroll: true });
    root.scrollIntoView({ block: "start" });
  }

  function readOtherWay() {
    const text = state.source;
    const { items, skipped } = state.rows.length > 1 ? { items: [T.clean(text).trim()], skipped: null } : T.splitQuestions(text, true);
    openList(items.map((q, i) => makeRow(q, i + 1)), { lead: leftOut(skipped) + OWN_WORDS });
  }

  /** After a send that left some behind: these are all there is now, and the page must not say that nothing was sent. */
  function keepUnsent() {
    Object.assign(state, { ai: false, touched: true, known: [], lead: "These were not sent. Edit or remove any of them." });
    drawList();
  }

  const OWN_WORDS = "Edit or remove any of them. Nothing has been sent yet.";
  const leftOut = (skipped) => (skipped ? "We left out “" + skipped + "” because it is not a question. " : "");

  function backToBox() {
    // The person's own words go back as they now stand; AI wording is given up for the text it came from.
    let text = state.source;
    if (!state.ai && state.touched) {
      text = state.rows.length === 1 ? state.rows[0].question : state.rows.map((r) => "- " + r.question.replace(/\s*\n\s*/g, " ")).join("\n");
    }
    Object.assign(state, { rows: null, ai: false, known: [] });
    box.value = text;
    status("");
    save();
    draw();
    box.focus();
  }

  // ---- sign-in ----------------------------------------------------------------------------------------------------

  /** Reads who is signed in. Only a 401 means nobody is; anything else means we do not know. */
  async function readStanding() {
    const csrf = readCsrf();
    const res = await api("GET", "/questions/standing");
    if (res.ok && res.body.standing) {
      state.me = res.body.standing;
      state.csrf = csrf;
      return "in";
    }
    return res.status === 401 ? "out" : "unknown";
  }

  /** Takes what belongs to one person off the screen. Their unsent text has its own rule, see start(). */
  function forgetPerson() {
    Object.assign(state, { sent: null, asked: new Set(), shown: PAGE });
    store.drop(ANSWERS);
    $("stored-rows").replaceChildren();
    $("stored-rows").hidden = true;
    $("token-box").hidden = true;
    root.querySelector("#ask-token-text").textContent = "";
    root.querySelector("#ask-invite-code").value = "";
    for (const name of ["token-status", "stored-status", "upgrade-status"]) say($(name), "");
  }

  function sessionEnded() {
    const at = document.activeElement;
    state.dead = readCsrf();
    forgetPerson();
    setSession("out");
    save();
    status("bad", "Sign in again to send. Your text stays here.");
    // The pressed button is gone: the one that replaces it gets the focus.
    if (!at || at === document.body || !at.checkVisibility()) login.focus();
  }

  /**
   * True when the account on the button is still the account that would send. Reads the standing every time: the day's
   * count changes at 00:00 UTC and in other tabs.
   */
  async function sameAccount(pressed = true) {
    const csrf = readCsrf();
    if (!csrf) {
      sessionEnded();
      return false;
    }
    const known = csrf === state.csrf;
    const before = state.me && state.me.person_id;
    const now = await readStanding();
    if (now === "out") {
      sessionEnded();
      return false;
    }
    if (now === "unknown") {
      if (known) return true;
      status("bad", "We could not check your sign-in. Try again in a minute.");
      return false;
    }
    drawAccount();
    draw();
    if (state.me.person_id === before) return true;
    state.owner = state.me.person_id;
    forgetPerson();
    drawSent();
    loadSent();
    save();
    status("bad", "You are now signed in as @" + state.me.login + ". Check the name on the button" + (pressed ? ", then press it again." : " before you send."));
    return false;
  }

  async function start(retry = false) {
    status("");
    setSession("checking");
    const now = await readStanding();
    if (now === "out") {
      state.dead = readCsrf();
      setSession("out");
      signedOutNote();
      if (retry) login.focus();
      return;
    }
    if (now === "unknown") {
      $("who").textContent = "Sign-in not checked";
      const again = linkButton("Try again", () => start(true));
      status("bad", "We could not check your sign-in.", again);
      if (retry) again.focus();
      return;
    }
    const draft = store.get(DRAFT);
    if (state.owner && state.owner !== state.me.person_id) {
      // Somebody else's words on a shared computer. The records this visit's address named are not.
      clearDraft();
      state.targets = state.named;
    }
    state.owner = state.me.person_id;
    setSession("in");
    if (state.rows) drawList();
    const back = draft && draft.leaving && hasDraft() ? "You are signed in. Your text is still here. Nothing has been sent." : "";
    if (back) greet(back);
    if (retry) (state.rows ? $("list-title") : box).focus();
    save();
    const [invite] = await Promise.all([useStoredInvite(), loadSent()]);
    if (invite) greet((back + " " + invite).trim());
    if (state.attempt) await settleAttempt();
  }

  /** What a signed-out person needs to know: how their sign-in ended, or that an invite is waiting. */
  function signedOutNote() {
    if (state.signIn) {
      status("bad", SIGN_IN_RESULTS[state.signIn] + (hasDraft() ? " Your text is still here." : ""));
      $("status").scrollIntoView({ block: "nearest" });
    } else if (store.get(INVITE)) greet("You have an invite. Sign in to use it.");
    state.signIn = null;
  }

  /** Uses the invite a link left in this tab. Returns the sentence that says what came of it. */
  async function useStoredInvite() {
    const code = store.get(INVITE);
    if (typeof code !== "string") return "";
    if (!state.me.whitelisted) return redeem(code);
    store.drop(INVITE);
    return "You did not need your invite, so it was not used.";
  }

  const UPGRADED = () => "You can now send " + state.me.submissions_per_day + " questions a day, with AI help for the wording.";

  async function redeem(code) {
    const res = await api("POST", "/questions/redeem-invite", { invite_token: code });
    // A definite answer uses the code up, good or bad. A lost one does not: the next visit tries again.
    if (res.ok || (res.status >= 400 && res.status < 500 && res.status !== 401 && res.status !== 429 && !res.blocked)) store.drop(INVITE);
    if (!res.ok) return problemOf(res).text;
    if (res.body.standing) state.me = res.body.standing;
    drawAccount();
    draw();
    return "Invite accepted. " + UPGRADED();
  }

  // ---- sending ----------------------------------------------------------------------------------------------------

  const wireOf = (row) => {
    const out = { title: T.clean(row.title).replace(/\s+/g, " ").trim(), question: T.clean(row.question).trim() };
    if (T.clean(row.why).trim()) out.why = T.clean(row.why).trim();
    if (row.targets.length) out.targets = row.targets;
    return out;
  };

  /** Whether the questions of a send are in the person's list: true, false, or null when the list cannot be read. */
  async function inSentList(attempt) {
    if (!(await readSent())) return null;
    const first = T.plain(JSON.parse(attempt.wire).questions[0].question);
    return state.sent.some((q) => q.state === "pending" && T.plain(unwrapText(q.question)) === first
      && (attempt.known ? !attempt.known.includes(q.id) : Date.parse(q.created_at) > attempt.at - 300000));
  }

  /**
   * Sends one batch. The same text sent again after a lost answer carries the same key, so the server stores it once;
   * after a definite answer the key is spent, because the server would repeat that answer for a day.
   */
  async function postBatch(payload) {
    const wire = JSON.stringify(payload);
    if (!state.attempt || state.attempt.wire !== wire) {
      state.attempt = { key: newKey(), wire, known: state.sent && state.sent.map((q) => q.id), at: Date.now() };
    }
    const attempt = state.attempt;
    save();
    status("", "Sending. This can take 20 seconds.");
    const res = await api("POST", "/questions/batch", payload, { key: attempt.key, wait: 60000 });
    if (/writes-overloaded/.test(res.reason)) {
      // Nearly always nothing was stored, but the server can also run out of time after storing. One look tells, and
      // the next press keeps the key, so it cannot be stored twice.
      if (!(await inSentList(attempt))) return res;
      state.attempt = null;
      save();
      return { ...res, ok: true };
    }
    if (!res.lost) {
      state.attempt = null;
      save();
      return res;
    }
    status("", "No reply from the server. Checking whether it arrived.");
    let found = null;
    for (let i = 0; i < 7 && found !== true; i += 1) {
      if (i) await pause(5000);
      const now = await inSentList(attempt);
      if (now !== null) found = now;
    }
    if (found === true) {
      state.attempt = null;
      save();
      return { ...res, ok: true, lost: false };
    }
    // The server answers this to a used key for a day. The list shows that nothing was stored, so the key is spent.
    if (found === false && /mutation-outcome-unknown/.test(res.reason)) {
      state.attempt = null;
      save();
    }
    return {
      ...res,
      text: found === false
        ? "It has not arrived. Your text is still here. Press Send again."
        : "We could not check whether it arrived. Look at “Questions you sent” before you send again.",
    };
  }

  /** A batch is refused as a whole. Marks the questions that caused it and returns them. */
  async function findRefused(batch, reason, problem) {
    const at = /questions\[(\d+)\]/.exec(reason);
    const twin = /repeats questions\[(\d+)\]/.exec(reason);
    if (at && batch[Number(at[1])]) {
      const row = batch[Number(at[1])];
      const other = twin && batch[Number(twin[1])];
      row.refusal = other ? { text: "This asks the same as question " + other.n + ". Remove one." } : problem;
      return [row];
    }
    if (batch.length === 1) {
      batch[0].refusal = problem;
      return batch.slice();
    }
    let checked = 0;
    const refused = [];
    const queue = batch.slice();
    const work = async () => {
      for (let row = queue.shift(); row; row = queue.shift()) {
        const wire = wireOf(row);
        const payload = { text: wire.question, title: wire.title, why: wire.why, targets: wire.targets };
        let res = await api("POST", "/questions/precheck", payload);
        for (let tries = 0; res.status === 429 && tries < 10; tries += 1) {
          await pause(Math.min(30, Number(res.body.retry_after) || 2) * 1000);
          res = await api("POST", "/questions/precheck", payload);
        }
        checked += 1;
        status("", "A question was refused. Finding out which: " + checked + " of " + batch.length + ".");
        if (res.ok && res.body.valid === false) {
          row.refusal = res.body.near_duplicate ? T.reasonOf("duplicate-of " + res.body.near_duplicate) : T.reasonOf(res.body.validation_warning);
          refused.push(row);
        } else if (!res.ok && T.reasonOf(res.reason).about === "question") {
          row.refusal = T.reasonOf(res.reason);
          refused.push(row);
        }
      }
    };
    await Promise.all([work(), work(), work()]);
    return refused;
  }

  /** Sends the rows in as many requests as it takes, but at most `max` questions: the number the button showed. */
  async function deliver(rows, max) {
    const perSend = state.me.whitelisted ? 50 : 5;
    const attribution = state.anonymous ? "anonymous" : "named";
    let queue = rows.slice();
    let sent = 0;
    let stop = null;
    while (queue.length && !stop) {
      if (!leftToday()) {
        stop = T.reasonOf("questions-per-day");
        break;
      }
      if (sent >= max) {
        stop = { text: "Press Send again for the rest." };
        break;
      }
      const batch = queue.slice(0, T.fitOneSend(queue.map(wireOf), Math.min(perSend, leftToday(), max - sent), SEND_BYTES));
      let res = await postBatch({ attribution, questions: batch.map(wireOf) });
      // Looking for a refused question uses up the calls of this minute: wait for the next one instead of giving up.
      for (let tries = 0; res.status === 429 && res.body.retry_after <= 30 && tries < 3; tries += 1) {
        await pause(res.body.retry_after * 1000);
        res = await postBatch({ attribution, questions: batch.map(wireOf) });
      }
      if (res.ok) {
        sent += batch.length;
        state.me.submissions_used_today += batch.length;
        queue = queue.slice(batch.length);
        if (state.rows) {
          state.rows = state.rows.filter((r) => !batch.includes(r));
          state.touched = true;
        } else box.value = "";
        save();
        continue;
      }
      if (/questions-per-day/.test(res.reason)) await readStanding();
      if (res.lost) stop = { text: res.text };
      else if (res.blocked) stop = { text: "Our firewall blocked this request. Wait five minutes and press Send again." };
      else {
        const problem = problemOf(res);
        if (problem.about !== "question") stop = problem;
        else {
          const refused = await findRefused(batch, res.reason, problem);
          if (!refused.length) stop = { ...problem, text: "One of these was refused, and we could not tell which. " + problem.text };
          queue = queue.filter((r) => !refused.includes(r));
        }
      }
    }
    return { sent, stop };
  }

  const SENT_ONE = "Sent. It is waiting for a person to approve it. It is not public yet. We send no email: come back to this page for the answer.";
  const sentMany = (n) => "Sent " + n + " questions. They are waiting for a person to approve them. They are not public yet. We send no email: come back to this page for the answers.";

  async function send() {
    if (state.busy || state.settling || root.getAttribute("data-state") !== "in") return;
    greet("");
    let rows;
    if (state.rows) {
      rows = readyRows();
      if (!rows.length) {
        status("bad", "Nothing is ready to send. Change or remove the marked questions.");
        focusRow(state.rows[0]);
        return;
      }
    } else {
      const { items, skipped, joined } = inBox();
      if (items.length > 1 || joined) {
        openList(items.map((q, i) => makeRow(q, i + 1)), { lead: leftOut(skipped) + OWN_WORDS });
        return;
      }
      const row = makeRow(items[0] || "", 1);
      const problem = rowProblem(row);
      if (problem) {
        status("bad", ...told(problem));
        backInBox();
        return;
      }
      rows = [row];
    }

    busy("Sending");
    let result = null;
    const single = !state.rows;
    const max = leftToday() || Infinity;
    try {
      if (await sameAccount()) result = await deliver(rows, max);
    } finally {
      busy("");
    }
    if (!result) {
      if (root.getAttribute("data-state") === "in") showStatus("nearest");
      return;
    }
    const { sent, stop } = result;
    if (stop && stop.about === "session") {
      sessionEnded();
      if (sent) status("bad", "Sent " + sent + ". Sign in again to send the rest. Your text stays here.");
      if (sent && state.rows && state.rows.length) keepUnsent();
      return;
    }

    const stays = state.rows ? state.rows.length : 0;
    if (sent && !stays) {
      clearDraft();
      status("good", sent === 1 ? SENT_ONE : sentMany(sent));
    } else if (single) {
      status("bad", ...told(stop || rows[0].refusal || { text: "The site is busy. Try again in a minute." }));
      save();
    } else {
      if (sent) keepUnsent();
      else drawList();
      const before = sent ? "Sent " + sent + ". " : "";
      const rest = stays === 1 ? "one is" : stays + " are";
      // Nobody keeps an unsent text: who is told to come back tomorrow must know that it lives in this tab only.
      const here = stop && stop.about === "limit" ? " still here, in this tab only. Keep it open, or copy them. " : " still here. ";
      if (stop) status("bad", before + (sent ? "The other " + rest + here : ""), ...told(stop));
      else if (stays === 1) status("bad", before + "Question " + state.rows[0].n + " was not sent. ", ...told(rowProblems()[0]));
      else status("bad", before + stays + " questions were not sent. The reason is above each one.");
    }
    drawAccount();
    draw();
    showStatus(sent ? "center" : "nearest");
    if (sent) loadSent();
  }

  /** A problem with the text in the box: the cursor goes there, and the reason under the button stays in view. */
  function backInBox() {
    box.focus({ preventScroll: true });
    $("status").scrollIntoView({ block: "nearest" });
  }

  /** What came of a press is read next, on a small screen and by a screen reader too. */
  function showStatus(block) {
    $("status").focus({ preventScroll: true });
    $("status").scrollIntoView({ block });
  }

  /** After a reload in the middle of a send: say whether it arrived, and do not offer to send it twice. */
  async function settleAttempt() {
    const attempt = state.attempt;
    const found = await inSentList(attempt);
    if (found === null || state.attempt !== attempt) return;
    if (found === false) {
      if (hasDraft()) greet("Your last send did not arrive. Your text is still here.");
      return;
    }
    const sent = JSON.parse(attempt.wire).questions.map((q) => T.plain(q.question));
    const gone = (text) => sent.includes(T.plain(text));
    state.attempt = null;
    // The box can hold something newer than what was sent: that stays.
    if (state.rows) state.rows = state.rows.filter((r) => !gone(r.question));
    if (state.rows ? !state.rows.length : inBox().items.every(gone)) clearDraft();
    else if (state.rows) keepUnsent();
    save();
    draw();
    greet("Your last send arrived. It is under “Questions you sent”.");
  }

  // ---- AI wording -------------------------------------------------------------------------------------------------

  async function wordIt() {
    if (state.busy || root.getAttribute("data-state") !== "in" || state.rows) return;
    greet("");
    const { items, skipped } = inBox();
    if (!items.length) {
      status("bad", "Type a question first.");
      backInBox();
      return;
    }
    const groups = [];
    for (const item of items) {
      const group = groups[groups.length - 1];
      if (group && group.length < AI_GROUP && group.join("\n").length + item.length + 30 < AI_TEXT_MAX) group.push(item);
      else groups.push([item]);
    }
    if (groups.some((g) => g.join("\n").length > AI_TEXT_MAX)) {
      status("bad", "That is too much text for one question. Put each question on its own line.");
      backInBox();
      return;
    }

    busy("Working");
    const results = groups.map(() => null);
    let done = 0;
    let stop = null;
    const progress = () => status("", "Wording your notes: " + done + " of " + items.length + " done. Keep this tab open.");
    const work = async (queue) => {
      for (let i = queue.shift(); i !== undefined && !stop; i = queue.shift()) {
        const notes = groups[i];
        const payload = {
          text: notes.length === 1 ? notes[0] : notes.map((n) => "- " + n.replace(/\s*\n\s*/g, " ")).join("\n"),
          // One long note may hold several questions; a list asks for one wording per line.
          max_questions: items.length === 1 ? AI_GROUP : notes.length,
        };
        if (state.targets.length) payload.context_targets = state.targets;
        const res = await api("POST", "/questions/draft", payload, { wait: 90000 });
        if (!res.ok) {
          const problem = problemOf(res);
          if (problem.about !== "site") stop = problem;
          results[i] = { problem };
        } else {
          const worded = String(res.body.engine || "").startsWith("bedrock");
          const drafts = (Array.isArray(res.body.drafts) ? res.body.drafts : []).map((d) => ({
            question: unwrapText(d.question), title: unwrapText(d.title), why: unwrapText(d.why), targets: Array.isArray(d.targets) ? d.targets : [],
            refusal: d.valid === false ? (d.near_duplicate ? T.reasonOf("duplicate-of " + d.near_duplicate) : T.reasonOf(d.validation_warning)) : null,
          })).filter((d) => d.question);
          // A reply that is not from the model is the person's text in a template: their own words are better.
          if (worded && drafts.length) {
            // The model's own sentence is not shown, only the records it names that the server found as well.
            const found = (Array.isArray(res.body.existing_answers) ? res.body.existing_answers : []).map((a) => a && a.id);
            results[i] = { drafts, known: T.recordIds(unwrapText(res.body.existing_coverage_note)).filter((id) => found.includes(id)) };
          }
        }
        done += notes.length;
        progress();
      }
    };
    try {
      if (!(await sameAccount())) return;
      progress();
      const queue = groups.map((_, i) => i);
      await Promise.all([work(queue), work(queue)]);
    } finally {
      busy("");
    }
    if (stop && stop.about === "session") {
      sessionEnded();
      return;
    }

    let missing = 0;
    let n = 0;
    const rows = groups.flatMap((notes, i) => {
      const pairs = results[i] && results[i].drafts ? T.pairDrafts(notes, results[i].drafts) : notes.map((note) => ({ note, draft: null }));
      return pairs.map(({ note, draft }) => {
        n += 1;
        if (!draft) {
          missing += 1;
          return makeRow(note, n);
        }
        return makeRow(draft.question, n, { title: draft.title || T.titleOf(draft.question), auto: !draft.title, why: draft.why, targets: draft.targets, refusal: draft.refusal, note: note || "" });
      });
    });
    const failed = stop || (results.find((r) => r && r.problem) || {}).problem;
    const reason = failed ? failed.text : "AI wording is not working right now.";
    if (missing === rows.length) {
      if (stop && stop.about === "question") status("bad", ...told(stop));
      else if (rows.length === 1) status("bad", reason + " You can still send your own words.");
      else openList(rows, { lead: reason + " These are your own words. " + leftOut(skipped) + OWN_WORDS });
      if (!state.rows) backInBox();
      return;
    }
    openList(rows, {
      ai: true,
      known: [...new Set(results.flatMap((r) => (r && r.known) || []))],
      lead: "An AI model reworded " + (rows.length === 1 ? "this. Check that it still asks" : "these. Check that they still ask") + " what you mean. Nothing has been sent yet."
        + (missing ? " " + plural(missing, "note was", "notes were") + " not reworded and " + (missing === 1 ? "is" : "are") + " here in your own words." : "")
        + (skipped ? " " + leftOut(skipped).trim() : ""),
    });
  }

  // ---- what the person sent ---------------------------------------------------------------------------------------

  async function readSent() {
    const res = await api("GET", "/me/questions");
    if (!res.ok || !Array.isArray(res.body.questions)) return false;
    state.asked = new Set(res.body.questions.filter((q) => /^(?:pending|held|approved)$/.test(q.state)).map((q) => T.plain(unwrapText(q.question))));
    state.sent = res.body.questions.slice().sort((a, b) => String(b.created_at).localeCompare(String(a.created_at)));
    return true;
  }

  async function loadSent(retry = false) {
    const ok = await readSent();
    if (root.getAttribute("data-state") !== "in") return;
    if (!ok) {
      $("sent").hidden = false;
      const again = linkButton("Try again", () => loadSent(true));
      say($("sent-status"), "bad", "We could not load your questions.", again);
      if (retry) again.focus();
      return;
    }
    say($("sent-status"), "");
    drawSent();
    if (retry) ($("sent").hidden ? box : $("sent-title")).focus();
    if (state.rows) refreshList();
  }

  function drawSent() {
    const signedIn = root.getAttribute("data-state") === "in";
    const all = signedIn ? state.sent || [] : [];
    $("sent").hidden = !all.length;
    $("next").hidden = all.length > 0;
    $("sent-rows").replaceChildren(...all.slice(0, state.shown).map(drawSentRow));
    $("more").hidden = all.length <= state.shown;
  }

  function drawSentRow(q) {
    const item = el("li", "row");
    const main = el("div", "row-main");
    const title = el("p", "row-title", unwrapText(q.title) || unwrapText(q.question));
    const meta = el("p", "row-meta");
    main.append(title, meta);
    item.append(main);
    const note = unwrapText(q.decision_note);

    const fill = (answers) => {
      const s = T.statusOf(q, answers, openAtOnce());
      const tag = el("span", "tag" + (s.tone ? " tag-" + s.tone : ""), s.tag);
      const parts = [tag];
      if (answers && answers.length) {
        const read = el("span");
        answers.slice(0, 3).forEach((id, i) => {
          const href = T.hrefOf(id);
          read.append(i ? ", " : "", href ? link(href, i ? id : "Read the answer") : id);
        });
        parts.push(read);
      } else if (s.text.trim()) parts.push(el("span", "", s.text.trim()));
      parts.push(el("span", "", (q.attribution === "anonymous" ? "Sent as Anonymous" : "Sent under your name") + (q.created_at ? ", " + String(q.created_at).slice(0, 10) : "")));
      if (note) parts.push(el("span", "ask-note-quote", "Reviewer: “" + note + "”"));
      if (s.again) parts.push(linkButton("Edit and send again", () => sendAgain(q), "Edit and send again: " + title.textContent));
      meta.replaceChildren(...parts);
    };
    fill(null);
    if (q.state === "approved") {
      lookUpAnswers(q).then((answers) => answers && fill(answers));
      publicPage(q).then((href) => href && title.replaceChildren(link(href, title.textContent)));
    }
    return item;
  }

  /** The records the public log names as answers to the question's task. Found ones are kept for this tab. */
  async function lookUpAnswers(q) {
    const task = q.published_task_id;
    if (!task) return null;
    const known = store.get(ANSWERS) || {};
    if (Array.isArray(known[task])) return known[task];
    const res = await api("GET", "/audit?object=" + encodeURIComponent(task) + "&op=task.answered");
    if (!res.ok || !Array.isArray(res.body.entries)) return null;
    const ids = [...new Set(res.body.entries.flatMap((e) => (e && e.data && Array.isArray(e.data.answers) ? e.data.answers : [])).map(String))];
    if (ids.length) store.set(ANSWERS, { ...store.get(ANSWERS), [task]: ids });
    return ids;
  }

  const pages = new Map();
  /** The question's public page, once the site has built it. */
  function publicPage(q) {
    const id = q.published_ask_id;
    if (!id) return Promise.resolve(null);
    if (!pages.has(id)) {
      const href = T.hrefOf(id);
      pages.set(id, href ? fetch(href, { method: "HEAD", credentials: "same-origin" }).then((r) => (r.ok ? href : null), () => null) : Promise.resolve(null));
    }
    return pages.get(id);
  }

  /** A question that was turned down goes back into the list, with what is already there, under the same name choice. */
  function sendAgain(q) {
    if (state.busy) return;
    const rows = state.rows ? state.rows.slice() : inBox().items.map((text, i) => makeRow(text, i + 1));
    const question = unwrapText(q.question);
    const n = rows.reduce((max, r) => Math.max(max, r.n), 0) + 1;
    const title = unwrapText(q.title);
    const row = makeRow(question, n, {
      title: title || T.titleOf(question), auto: !title || title === T.titleOf(question), why: unwrapText(q.why),
      targets: Array.isArray(q.targets) ? q.targets : [], open: true,
    });
    if (q.attribution === "anonymous") state.anonymous = true;
    else if (!rows.length) state.anonymous = false;
    const source = state.rows ? state.source : box.value;
    openList([...rows, row], { lead: "Change what the reviewer asked for, then send it again. Nothing has been sent yet." });
    state.source = source;
    state.touched = true;
    drawAccount();
    refreshList();
    focusRow(row);
  }

  // ---- the folds --------------------------------------------------------------------------------------------------

  async function checkCommits() {
    const line = $("upgrade-status");
    const button = $("verify");
    if (button.getAttribute("aria-disabled") === "true") return;
    button.setAttribute("aria-disabled", "true");
    say(line, "", "Asking GitHub.");
    const res = await api("POST", "/questions/verify-contributor", {});
    button.removeAttribute("aria-disabled");
    if (!res.ok) {
      const problem = problemOf(res);
      if (problem.about === "session") sessionEnded();
      say(line, "bad", problem.text);
      return;
    }
    if (!res.body.verified) {
      say(line, "", "GitHub shows no commits linked to this account in the three repositories. Commits under an email that is not linked to your account do not count. You can still ask.");
      return;
    }
    if (res.body.standing) state.me = res.body.standing;
    say(line, "");
    drawAccount();
    draw();
    const repos = Array.isArray(res.body.repos) ? res.body.repos.join(", ") : "";
    greet((repos ? "Found commits in " + repos + ". " : "") + UPGRADED());
    box.focus();
  }

  async function submitInvite(event) {
    event.preventDefault();
    const input = root.querySelector("#ask-invite-code");
    const line = $("upgrade-status");
    const button = $("invite").querySelector("button");
    if (button.getAttribute("aria-disabled") === "true") return;
    const code = T.clean(input.value).trim().replace(/^.*#invite=/, "");
    if (!code) {
      say(line, "bad", "Type your invite code first.");
      input.focus();
      return;
    }
    say(line, "", "Checking your invite.");
    button.setAttribute("aria-disabled", "true");
    const text = await redeem(code);
    button.removeAttribute("aria-disabled");
    if (state.me && state.me.whitelisted) {
      say(line, "");
      input.value = "";
      greet(text);
      box.focus();
    } else say(line, "bad", text);
  }

  async function signOut() {
    if (state.busy) return;
    const res = await api("DELETE", "/auth/sessions/current", {});
    if (!res.ok && res.status !== 401) {
      status("bad", "You are still signed in. Try again.");
      return;
    }
    clearDraft();
    store.drop(INVITE);
    forgetPerson();
    // What is typed from here on belongs to whoever signs in next.
    Object.assign(state, { anonymous: false, owner: null, dead: readCsrf() });
    setSession("out");
    greet("You are signed out. On a shared computer, ", link("https://github.com/logout", "sign out of GitHub too"), ".");
    login.focus();
  }

  async function showStored() {
    const line = $("stored-status");
    say(line, "", "Loading.");
    const res = await api("GET", "/me/stored-data");
    if (!res.ok) {
      say(line, "bad", problemOf(res).text);
      return;
    }
    const d = res.body;
    const person = d.person || {};
    const counts = {};
    for (const row of Array.isArray(d.question_intake_by_state) ? d.question_intake_by_state : []) counts[row.state] = (counts[row.state] || 0) + Number(row.count || 0);
    const rows = [
      ["Username", person.login],
      ["GitHub account number", person.id],
      ["GitHub account created", String(person.github_account_created_at || "").slice(0, 10)],
      ["Level on this site", person.tier],
      ["Active sign-ins and tokens", Array.isArray(d.active_sessions) ? d.active_sessions.length : null],
      ["Scrambled network addresses", d.signin_addresses_recorded],
      ["Questions waiting", (counts.pending || 0) + (counts.held || 0)],
      ["Questions approved", counts.approved || 0],
      ["Questions not approved", counts.declined || 0],
    ].filter(([, v]) => v !== undefined && v !== null && v !== "");
    $("stored-rows").replaceChildren(...rows.map(([name, value]) => {
      const group = el("div");
      group.append(el("dt", "", name), el("dd", "", value));
      return group;
    }));
    $("stored-rows").hidden = false;
    say(line, "", "This is not everything. It leaves out the text of your questions, your commit check, your invite, notes by maintainers, past sign-ins, log entries and backups. ", link(API + "/me/stored-data", "Open the raw data"));
  }

  async function createToken() {
    const line = $("token-status");
    const button = $("token");
    if (button.getAttribute("aria-disabled") === "true") return;
    button.setAttribute("aria-disabled", "true");
    const res = await api("POST", "/auth/ask-tokens", {});
    button.removeAttribute("aria-disabled");
    if (!res.ok || typeof res.body.access_token !== "string") {
      say(line, "bad", problemOf(res).text);
      return;
    }
    const ends = String(res.body.access_expires_at || "").slice(0, 10);
    root.querySelector("#ask-token-text").textContent = res.body.access_token;
    $("token-box").hidden = false;
    say(line, "good", "Copy it now. It is shown once." + (ends ? " It ends on " + ends + "." : ""));
  }

  /** Points "see the version this site runs now" at the release the API reports. */
  async function linkRelease() {
    const res = await api("GET", "/status/live");
    const release = res.ok && res.body.service ? String(res.body.service.release || "") : "";
    if (/^[0-9a-f]{7,40}$/i.test(release)) $("source").href = root.getAttribute("data-source") + "/tree/" + release + "/rust-api/src";
  }

  // ---- the address ------------------------------------------------------------------------------------------------

  const SIGN_IN_RESULTS = {
    cancelled: "You cancelled the sign-in.",
    expired: "The sign-in took too long, or was finished in another browser. Try again.",
    suspended: "This account is suspended here and cannot ask questions.",
    busy: "Too many sign-ins right now. Try again in a few minutes.",
    failed: "The GitHub sign-in did not finish. Try again in a minute.",
  };

  /** ?target= names the records a question is about, #invite= carries an invite, ?signin= says how a sign-in ended. */
  /** Keeps the code of an invite link in this tab. True when the address had one, complete or not. */
  function readInvite() {
    if (!window.location.hash.startsWith("#invite=")) return false;
    let invite = "";
    try {
      invite = decodeURIComponent(window.location.hash.slice("#invite=".length)).trim();
    } catch {
      // A damaged link: said below.
    }
    if (/^shr_inv_[A-Za-z0-9_-]{8,120}$/.test(invite)) store.set(INVITE, invite);
    else greet("This invite link is not complete. Ask the person who sent it to send it again. You can still ask without it.");
    return true;
  }

  function readAddress() {
    const params = new URLSearchParams(window.location.search);
    const targets = (params.get("target") || params.get("targets") || "").split(",").map((t) => t.trim()).filter((t) => T.TARGET_ID_RE.test(t));
    state.named = [...new Set(targets)].slice(0, 20);
    if (targets.length) state.targets = state.named;
    const invited = readInvite();
    const result = params.get("signin");
    // None of this belongs in the history or in a copied link.
    for (const key of ["target", "targets", "signin"]) params.delete(key);
    const query = params.toString();
    if (invited || result !== null || targets.length) {
      window.history.replaceState(null, "", window.location.pathname + (query ? "?" + query : ""));
    }
    return Object.keys(SIGN_IN_RESULTS).includes(result) ? result : null;
  }

  // ---- wiring -----------------------------------------------------------------------------------------------------

  let saveTimer = 0;
  box.addEventListener("input", () => {
    if ($("status").hasChildNodes() && !state.busy) status("");
    draw();
    clearTimeout(saveTimer);
    saveTimer = setTimeout(save, 250);
  });
  window.addEventListener("pagehide", () => {
    // After a press on "Sign in" the draft is saved already, with the mark that it is on its way to sign in.
    if (!state.leaving) save();
  });

  login.addEventListener("click", (event) => {
    if (event.button || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    clearTimeout(saveTimer);
    if (!save(true) && hasDraft() && !state.warned) {
      state.warned = true;
      status("bad", "This browser cannot keep your text. Copy it before you sign in, then press the button again.");
      return;
    }
    state.leaving = true;
    window.location.assign(login.href);
  });

  for (const input of root.querySelectorAll("input[name='ask-name']")) {
    input.addEventListener("change", () => {
      state.anonymous = input.value === "anonymous";
      save();
      draw();
    });
  }
  sendButton.addEventListener("click", send);
  wordButton.addEventListener("click", wordIt);
  $("back").addEventListener("click", () => !state.busy && backToBox());
  $("one").addEventListener("click", () => !state.busy && readOtherWay());
  $("about-remove").addEventListener("click", () => {
    state.targets = [];
    save();
    draw();
    box.focus();
  });
  $("more").addEventListener("click", () => {
    const from = state.shown;
    state.shown += PAGE;
    drawSent();
    const next = $("sent-rows").children[from];
    if (next) {
      next.tabIndex = -1;
      next.focus();
    }
  });
  $("verify").addEventListener("click", checkCommits);
  $("invite").addEventListener("submit", submitInvite);
  $("signout").addEventListener("click", signOut);
  $("stored").addEventListener("click", showStored);
  $("token").addEventListener("click", createToken);
  root.querySelector("[data-privacy-disclosure]").addEventListener("toggle", linkRelease, { once: true });

  // A sign-in that ended in another tab, or a page that came back from the browser's memory.
  const lookAgain = () => {
    // The cookie of an ended session stays in the browser: only a new one is worth asking about.
    const csrf = readCsrf();
    const session = root.getAttribute("data-state");
    if (state.busy) return;
    if (session === "out" && csrf && csrf !== state.dead) start();
    if (session === "in" && csrf !== state.csrf) sameAccount(false);
  };
  // An invite link opened in a tab that already shows this page changes only the part after the #.
  window.addEventListener("hashchange", async () => {
    if (!readInvite()) return;
    window.history.replaceState(null, "", window.location.pathname + window.location.search);
    if (!store.get(INVITE)) return;
    if (root.getAttribute("data-state") === "out") signedOutNote();
    if (root.getAttribute("data-state") === "in") greet(await useStoredInvite());
  });
  document.addEventListener("visibilitychange", () => document.visibilityState === "visible" && lookAgain());
  window.addEventListener("pageshow", (event) => {
    if (!event.persisted) return;
    state.leaving = false;
    lookAgain();
  });

  const draft = store.get(DRAFT);
  if (draft) restore(draft);
  state.signIn = readAddress();
  drawAccount();
  if (state.rows) drawList();
  draw();
  // No CSRF cookie means nobody can send from here, so there is nothing to ask the server about.
  if (readCsrf()) start();
  else signedOutNote();
})();
