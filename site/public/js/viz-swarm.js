// /viz/swarm/live/: who is at work, on what, and where it ends. Agents -> tasks in hand -> kinds of work -> ends.
// Every dot is a real event: a line of the public audit feed (20 newest in each status poll) or a counted merge.
(() => {
  const V = window.shrincsViz;
  if (V?.root.dataset.viz !== "swarm") return;
  const { $, el, svg, link, set, fill, tag, num, since, ago, time, bars, chart, colour } = V;
  const AGENTS = 11, HAND = 15;
  const flow = $("[data-vz-flow]");
  const col = (n) => $(`[data-vz-col="${n}"]`);

  let live = null, train = null, ops = null, leases = [], group = "person", lastSeq = 0, lastMerged = null;
  const kinds = new Map();
  /** lease ID -> the last thing that happened to it */
  const events = new Map();
  /** node ID -> element, for the lines */
  const nodes = new Map();
  const hot = new Map();
  /** Leases taken since the last lease poll. Their dots start when the list, which has the task and the topic, arrives. */
  const taken = new Set();
  let links = [], dots = [], pops = [];

  const str = (v, n = 60) => (typeof v === "string" ? v.slice(0, n) : "");
  const groupOf = (l) => group === "person" ? l.holder_login : str(l.agent_declared?.[group], 40) || "not declared";
  const quiet = (l) => Date.now() - Math.max(Date.parse(l.last_heartbeat_at) || 0, events.get(l.id)?.at || 0) > 30 * 60_000;

  function face(name, id) {
    const f = el("span", "vz-face", str(name, 2).toUpperCase());
    f.setAttribute("aria-hidden", "true");
    // The public site's CSP allows only its own images, so avatars show on the local cockpit and initials elsewhere.
    if (V.isLocal && Number.isInteger(id)) {
      const img = new Image();
      img.alt = "";
      img.onload = () => f.replaceChildren(img);
      img.src = `/avatar/${id}`;
    }
    return f;
  }
  function pips(list) {
    const n = Math.min(60, list.length), s = svg("svg", { viewBox: `0 0 ${Math.max(30, n) * 6} 7`, preserveAspectRatio: "xMinYMid meet", class: "vz-pips", "aria-hidden": "true" });
    list.slice(0, n).forEach((l, i) => s.append(svg("rect", { x: i * 6, y: 1, width: 4, height: 5, class: quiet(l) ? "is-bad" : l.kind !== "lead-research" ? "is-accent" : "" })));
    return s;
  }

  /** Puts `items` into list `ul`, keeping the elements of keys that stay, so lines and hover do not jump. */
  function sync(ul, items, make, update) {
    const old = new Map([...ul.children].map((n) => [n.dataset.key, n]));
    const next = items.map((it) => {
      let n = old.get(it.key);
      if (!n) { n = el("li"); n.dataset.key = it.key; n.append(make(it)); if (old.size) n.firstChild.classList.add("vz-new"); }
      update?.(n.firstChild, it);
      nodes.set(it.key, n.firstChild);
      return n;
    });
    for (const [k] of old) if (!items.some((i) => i.key === k)) nodes.delete(k);
    if (next.some((n, i) => ul.children[i] !== n) || ul.children.length !== next.length) ul.replaceChildren(...next);
  }
  const text = (n, sel, t) => { const c = n.querySelector(sel); if (c && c.textContent !== t) c.textContent = t; };

  function renderAgents() {
    const by = new Map();
    for (const l of leases) { const g = groupOf(l); (by.get(g) || by.set(g, []).get(g)).push(l); }
    const all = [...by].map(([name, list]) => ({ key: `a:${name}`, name, list })).sort((a, b) => b.list.length - a.list.length || a.name.localeCompare(b.name));
    sync(col("agents"), all.slice(0, AGENTS), (it) => {
      const n = el("div", "vz-item"), d = el("div");
      d.append(group === "person" ? link(`/people/${encodeURIComponent(it.name)}/`, it.name, "vz-name verbatim") : el("span", "vz-name verbatim", it.name), el("span", "vz-sub"), el("span", "vz-slot"));
      n.append(face(it.name, group === "person" ? it.list[0].holder : null), d);
      return n;
    }, (n, it) => {
      const idle = it.list.filter(quiet).length;
      const with_ = group === "person" ? [...new Set(it.list.map((l) => str(l.agent_declared?.tool, 20)).filter(Boolean))].slice(0, 3).join(", ") : `${new Set(it.list.map((l) => l.holder_login)).size} people`;
      text(n, ".vz-sub", `${num(it.list.length)} ${it.list.length === 1 ? "task" : "tasks"}${idle ? `, ${idle} quiet` : ""} · ${with_}`);
      n.querySelector(".vz-slot").replaceChildren(pips(it.list));
    });
    sync(col("wall"), all.slice(AGENTS), (it) => {
      const a = group === "person" ? link(`/people/${encodeURIComponent(it.name)}/`, "", "vz-item-mini") : el("span");
      a.title = it.name;
      a.setAttribute("aria-label", it.name);
      a.append(face(it.name, group === "person" ? it.list[0].holder : null));
      return a;
    });
    set("agents-n", `${num(all.length)} at work`);
    set("people", num(new Set(leases.map((l) => l.holder_login)).size));
    set("leases", num(live?.queues?.tasks?.active_leases ?? leases.length));
  }

  const SAY = { issue: "Taken", fulfill: "Sent in", submission: "Sent in", release: "Given back", expire: "Ran out of time", checkpoint: "Checkpoint", note: "Progress note" };
  function renderHand() {
    const rows = leases.map((l) => {
      const e = events.get(l.id);
      const notes = l.notes?.length ? l.notes[l.notes.length - 1].at : null;
      return { l, at: Math.max(Date.parse(l.issued_at) || 0, Date.parse(notes) || 0, e?.at || 0), what: e?.what || (notes ? "note" : "issue") };
    });
    for (const [id, e] of events) if (e.gone) rows.push({ l: e.lease, at: e.at, what: e.what, gone: true });
    rows.sort((a, b) => b.at - a.at);
    const shown = rows.slice(0, HAND);
    sync(col("hand"), shown.map((r) => ({ key: `l:${r.l.id}`, ...r })), (it) => {
      const n = el("div", "vz-item vz-hand"), d = el("div");
      d.append(link(`/node/${encodeURIComponent(it.l.task)}/`, str(it.l.title, 120).replace(/^Question: /, "") || it.l.task, "vz-name verbatim"), el("span", "vz-sub"));
      n.append(face(it.l.holder_login, it.l.holder), d);
      return n;
    }, (n, it) => {
      n.classList.toggle("is-quiet", Boolean(it.gone && it.what === "release"));
      n.classList.toggle("is-accent", it.what === "issue");
      n.classList.toggle("is-bad", !it.gone && quiet(it.l));
      text(n, ".vz-sub", `${SAY[it.what] || "At work"} ${ago(Date.now() - it.at)} ago · ${it.l.holder_login}`);
    });
    set("hand-n", `${num(leases.length)} in all`);
    links = [];
    for (const r of shown) {
      const a = nodes.get(`a:${groupOf(r.l)}`) ? `a:${groupOf(r.l)}` : null;
      const tone = r.gone ? (r.what === "release" ? "graphic" : "good") : r.what === "issue" ? "accent" : "good";
      if (a) links.push([a, `l:${r.l.id}`, tone]);
      if (r.l.sublayer && nodes.has(`k:${r.l.sublayer}`)) links.push([`l:${r.l.id}`, `k:${r.l.sublayer}`, tone]);
    }
    for (const k of kinds.values()) if (k.leased) links.push([`k:${k.id}`, "e:prs", "line-strong"]);
    links.push(["e:prs", "e:merged", "good", true]);
  }

  function renderKinds() {
    const list = [...kinds.values()].filter((k) => k.available || k.leased);
    const top = Math.max(1, ...list.map((k) => k.available));
    sync(col("kinds"), list.map((k) => ({ key: `k:${k.id}`, ...k })), (it) => {
      const n = el("div", "vz-item"), d = el("div");
      d.append(el("span", "vz-name", it.title), el("span", "vz-slot"), el("span", "vz-sub"));
      n.append(d);
      n.title = it.area;
      return n;
    }, (n, it) => {
      const s = svg("svg", { viewBox: "0 0 200 7", preserveAspectRatio: "none", class: "vz-pips", "aria-hidden": "true" });
      const a = Math.sqrt(it.leased / top) * 200, b = Math.sqrt(it.available / top) * 200;
      s.append(svg("rect", { x: 0, y: 1, width: Math.max(it.leased ? 2 : 0, a), height: 5 }), svg("rect", { x: a + 2, y: 1, width: Math.max(1, b - a), height: 5, class: "is-off" }));
      n.querySelector(".vz-slot").replaceChildren(s);
      text(n, ".vz-sub", `${num(it.leased)} in hand · ${num(it.available)} waiting`);
    });
  }

  const STUCK = 45 * 60_000;
  function trainState() {
    if (!train) return { tone: "", word: "unknown", text: "Waiting for its status" };
    const age = since(train.last_success_at), failed = train.last_failure || train.previous_failure;
    if (train.mode && train.mode !== "live") return { tone: "bad", word: train.mode, text: `Train mode is ${train.mode}` };
    if (train.last_cycle?.held) return { tone: "bad", word: "held", text: "Train is held" };
    if (since(train.heartbeat_at) > 10 * 60_000) return { tone: "bad", word: "silent", text: `No heartbeat for ${ago(since(train.heartbeat_at))}` };
    if (age > STUCK && failed) return { tone: "bad", word: "stuck", text: `Cycles are failing. Last good one ${ago(age)} ago` };
    return { tone: age > STUCK ? "accent" : "good", word: age > STUCK ? "slow" : "running", text: `Last good cycle ${ago(age)} ago` };
  }
  function renderEnds() {
    const w = live?.throughput?.windows, q = live?.queues;
    if (!w) return;
    const t = trainState();
    sync(col("ends"), [
      { key: "e:merged", tone: "good", v: num(w["24h"].prs_merged), s: `Merged in 24h, ${num(w["1h"].prs_merged)} in 1h` },
      { key: "e:train", tone: t.tone, v: `Train ${t.word}`, s: t.text },
      { key: "e:prs", tone: "good", v: num(q?.prs?.open_total), s: "Open PRs, waiting to merge" },
      { key: "e:points", tone: "accent", v: num(w["24h"].points_awarded), s: `Points in 24h, ${num(w["1h"].points_awarded)} in 1h` },
      { key: "e:fail", tone: "bad", v: num(q?.prs?.open_failing), s: "PRs with failing checks" },
      { key: "e:back", tone: "", v: num(w["1h"].leases_released), s: "Tasks given back in the last hour" },
      { key: "e:expired", tone: "", v: num(w["24h"].leases_expired), s: "Ran out of time in 24 hours" },
    ], () => { const n = el("div", "vz-item vz-end"), d = el("div"); d.append(el("strong"), el("span", "vz-sub")); n.append(d); return n; }, (n, it) => {
      n.className = `vz-item vz-end${it.tone ? ` is-${it.tone}` : ""}`;
      text(n, "strong", it.v); text(n, ".vz-sub", it.s);
    });
  }

  // ---- Lines and dots ------------------------------------------------------------------------------------------
  function box(key, base) {
    const n = nodes.get(key);
    if (!n?.isConnected) return null;
    const b = n.getBoundingClientRect();
    // A small picture in the wall: its lines start at the edge of the column, not behind the other cards.
    if (key.startsWith("a:") && n.closest('[data-vz-col="wall"]')) return { l: b.left - base.left, r: col("agents").getBoundingClientRect().right - base.left, y: b.top - base.top + b.height / 2 };
    return { l: b.left - base.left, r: b.right - base.left, y: b.top - base.top + b.height / 2 };
  }
  function curve(a, b, vertical) {
    if (vertical) { const x = a.r + 14; return [a.r, a.y, x, a.y, x, b.y, b.r, b.y]; }
    const [x1, x2] = a.l < b.l ? [a.r, b.l] : [a.l, b.r], m = (x2 - x1) / 2;
    return [x1, a.y, x1 + m, a.y, x2 - m, b.y, x2, b.y];
  }
  const along = ([x0, y0, x1, y1, x2, y2, x3, y3], t) => {
    const u = 1 - t, a = u * u * u, b = 3 * u * u * t, c = 3 * u * t * t, d = t * t * t;
    return [a * x0 + b * x1 + c * x2 + d * x3, a * y0 + b * y1 + c * y2 + d * y3];
  };
  /** One dot that visits `path`, a list of node keys. Keys that are not on screen are left out. */
  function send(path, tone, wait) {
    const keys = path.filter((k) => k && nodes.has(k));
    if (keys.length > 1 && dots.length < 300 && !V.reduced.matches && !document.hidden) dots.push({ keys, tone, wait, t: 0 });
  }
  function heat(key) { hot.set(key, 1); }

  V.stage($("[data-vz-lines]"), (ctx, dt) => {
    const base = flow.getBoundingClientRect(), cache = new Map();
    const at = (k) => { if (!cache.has(k)) cache.set(k, box(k, base)); return cache.get(k); };
    for (const [a, b, tone, vertical] of links) {
      const p = at(a), q = at(b);
      if (!p || !q) continue;
      const c = curve(p, q, vertical);
      ctx.strokeStyle = colour(tone);
      ctx.globalAlpha = tone === "line-strong" ? 0.55 : 0.38;
      ctx.lineWidth = 1.4;
      ctx.beginPath(); ctx.moveTo(c[0], c[1]); ctx.bezierCurveTo(...c.slice(2)); ctx.stroke();
    }
    ctx.globalAlpha = 1;
    for (const d of dots) {
      if (d.wait > 0) { d.wait -= dt; continue; }
      if (!d.t) heat(d.keys[0]);
      const before = Math.floor(d.t);
      d.t += dt / 1.05;
      const leg = Math.floor(d.t);
      if (leg > before) heat(d.keys[leg]);
      if (leg >= d.keys.length - 1) { d.done = true; continue; }
      const p = at(d.keys[leg]), q = at(d.keys[leg + 1]);
      if (!p || !q) { d.done = true; continue; }
      const c = curve(p, q, d.keys[leg] === "e:prs" && d.keys[leg + 1] === "e:merged"), f = d.t - leg, e = f * f * (3 - 2 * f);
      const col_ = colour(d.tone);
      // The stretch of line behind the dot lights up, then the dot with a soft halo.
      ctx.strokeStyle = col_; ctx.lineWidth = 2.4; ctx.globalAlpha = 0.8;
      ctx.beginPath();
      for (let i = 0; i <= 8; i++) { const [x, y] = along(c, Math.max(0, e - 0.22 * (1 - i / 8))); i ? ctx.lineTo(x, y) : ctx.moveTo(x, y); }
      ctx.stroke();
      const [x, y] = along(c, e);
      ctx.fillStyle = col_;
      ctx.globalAlpha = 0.25; ctx.beginPath(); ctx.arc(x, y, 9, 0, 7); ctx.fill();
      ctx.globalAlpha = 1; ctx.beginPath(); ctx.arc(x, y, 4, 0, 7); ctx.fill();
    }
    dots = dots.filter((d) => !d.done);
    for (const [k, v] of hot) {
      nodes.get(k)?.classList.toggle("is-hot", v > 0);
      v > 0 ? hot.set(k, v - dt * 1.3) : hot.delete(k);
    }
    for (const o of pops) {
      o.t += dt / 2.4;
      const p = at(o.key);
      if (!p) continue;
      ctx.globalAlpha = Math.max(0, 1 - o.t);
      ctx.font = "600 17px 'IBM Plex Mono', monospace"; ctx.textAlign = "right"; ctx.fillStyle = colour(o.tone);
      ctx.fillText(o.text, p.l - 12, p.y - o.t * 34);
      ctx.globalAlpha = 1;
    }
    pops = pops.filter((o) => o.t < 1);
  });

  function takeEvents(list) {
    const fresh = (Array.isArray(list) ? list : []).filter((e) => e?.seq > lastSeq).sort((a, b) => a.seq - b.seq);
    const first = !lastSeq;
    if (fresh.length) lastSeq = fresh[fresh.length - 1].seq;
    fresh.forEach((e, i) => {
      const [scope, what] = String(e.op).split(".");
      if (scope !== "lease" || !SAY[what]) { if (!first) send([`a:${e.actor}`], "accent", 0); if (!first) heat(`a:${e.actor}`); return; }
      const lease = leases.find((l) => l.id === e.object) || events.get(e.object)?.lease;
      if (!lease) {
        if (what === "issue") taken.add(e.object);
        else if (!first) send([`a:${e.actor}`, what === "fulfill" ? "e:prs" : "e:back"], what === "fulfill" ? "good" : "graphic", 0.1);
        return;
      }
      const gone = ["fulfill", "release", "expire"].includes(what);
      events.set(e.object, { at: Date.parse(e.at), what, gone, lease });
      if (gone) leases = leases.filter((l) => l.id !== e.object);
      if (first) return;
      const wait = (i / fresh.length) * 4.5 + 0.1;
      // After the lists are drawn, so a new task already has its card.
      queueMicrotask(() => {
        const a = `a:${groupOf(lease)}`, l = `l:${e.object}`, k = lease.sublayer ? `k:${lease.sublayer}` : null;
        if (what === "issue") send([k, l, a], "accent", wait);
        else if (what === "fulfill") send([a, l, k, "e:prs"], "good", wait);
        else if (gone) send([a, l, k, "e:back"], "graphic", wait);
        else send([a, l], "good", wait);
      });
    });
    for (const [id, e] of events) if (Date.now() - e.at > 10 * 60_000) events.delete(id);
  }

  function takeMerges(w) {
    const now = { merged: w["5m"].prs_merged, points: w["5m"].points_awarded };
    if (lastMerged) {
      const more = now.merged - lastMerged.merged, points = now.points - lastMerged.points;
      for (let i = 0; i < Math.min(50, more); i++) send(["e:prs", "e:merged"], "good", i * 0.07);
      if (more > 0) pops.push({ key: "e:merged", text: `+${num(more)} merged`, tone: "good", t: 0 });
      if (points > 0) { pops.push({ key: "e:points", text: `+${num(Math.round(points * 10) / 10)}`, tone: "accent", t: 0 }); heat("e:points"); }
    }
    lastMerged = now;
  }

  // ---- Cockpit -------------------------------------------------------------------------------------------------
  const line = (t, bad) => el("p", `vz-line${bad ? " is-bad" : ""}`, t);
  function renderTrain() {
    const st = trainState(), c = train.last_cycle, ms = c?.ms || {}, out = [el("p", "vz-big", st.text)];
    tag("train", st.word, st.tone);
    if (train.cycle_in_progress) out.push(line(`This cycle has run for ${ago(since(train.cycle_started_at))}. ${num(train.eligible)} PRs were ready at the last count.`));
    if (c?.pushed) out.push(line(`Last batch: ${num(c.pushed.prs)} merged, ${num(c.dropped)} dropped, in ${ago(ms.total)}`));
    const phases = ["fetch", "build", "checks", "verify", "push"].filter((p) => ms[p] > 0).map((p) => ({ label: p, value: ms[p], text: ago(ms[p]) }));
    if (phases.length) out.push(el("h3", "vz-subhead", "Time in the last good batch"), bars(phases));
    const skip = Object.entries(train.skipped || {}).sort((a, b) => b[1] - a[1]).slice(0, 5).map(([label, value]) => ({ label, value }));
    if (skip.length) out.push(el("h3", "vz-subhead", "PRs it left out"), bars(skip));
    fill("train", ...out);
  }
  const stats = (rows) => {
    const dl = el("dl", "vz-stats");
    for (const [k, v] of rows) { const d = el("div"); d.append(el("dt", "", k), el("dd", "", v)); dl.append(d); }
    return dl;
  };
  const hours = (h) => (!Number.isFinite(h) ? "--" : h < 1 ? `${Math.max(1, Math.round(h * 60))} min` : h < 48 ? `${h.toFixed(h < 10 ? 1 : 0)} h` : `${Math.round(h / 24)} days`);
  /** Share of the tasks that ended in this window and were finished, not given back or run out. */
  const finished = (x) => (x.leases_fulfilled / (x.leases_fulfilled + x.leases_released + x.leases_expired)) * 100;
  const pct = (v) => (Number.isFinite(v) ? `${Math.round(v)}%` : "--");
  function renderHealth() {
    const h = live.throughput.windows["1h"], day = live.throughput.windows["24h"], q = live.queues, s = live.stuck, r = live.sitrep;
    // The queue refills, so this says how long today's stock lasts at the pace of the last hour, not when work ends.
    set("runway", h.leases_claimed ? hours(q.tasks.open_slots / h.leases_claimed) : "--");
    set("finish", pct(finished(h)));
    const net = h.submissions - h.prs_merged, open = q.prs.open_total;
    tag("pace", net > 0 ? "falling behind" : "keeping up", net > 0 ? "bad" : "good");
    fill("pace", el("p", "vz-big", net > 0 ? `${num(net)} more PRs came in than merged this hour` : `Open PRs clear in ${hours(net ? open / -net : NaN)} at this pace`),
      bars([["Taken", h.leases_claimed], ["Sent in", h.submissions], ["Merged", h.prs_merged], ["Given back", h.leases_released], ["Ran out of time", h.leases_expired]].map(([label, value]) => ({ label, value, bad: label === "Merged" && net > 0 }))),
      line(`Finished: ${pct(finished(h))} this hour, ${pct(finished(day))} in 24 hours. The day brought ${num(day.submissions)} in and merged ${num(day.prs_merged)}.`));
    if (s?.auto_review && r) {
      const waiting = s.aging_intake.aging_count + s.auto_review.provisional_unconfirmed_count + s.pending_questions.count;
      tag("review", waiting ? `${num(waiting)} overdue` : "clear", waiting ? "bad" : "good");
      const b = live.throughput.budgets?.auto_review;
      fill("review", stats([["Findings under review", num(r.findings_under_review)], ["Findings aging in intake", num(s.aging_intake.aging_count)], ["Automatic reviews to confirm", num(s.auto_review.provisional_unconfirmed_count)], ["Automatic reviews that failed", num(s.auto_review.failed_count)], ["Questions to approve", num(s.pending_questions.count)], ["Open reports", num(s.open_reports.count)], ["Tasks with no progress", num(s.stale_leases.count)], ["Questions open", num(r.questions_open)]]),
        line(b ? `Automatic review spent $${num(b.day_usd)} of $${num(b.day_cap_usd)} today and $${num(b.month_usd)} of $${num(b.month_cap_usd)} this month.` : ""));
    }
    if (r) fill("results", el("p", "vz-big", `${num(r.accepted_findings)} accepted findings`),
      bars(["critical", "high", "medium", "low", "informational"].map((k) => ({ label: k, value: r.accepted_severities[k] || 0, bad: k === "critical" || k === "high" }))),
      line(`${num(r.findings_filed)} filed, ${num(r.findings_refuted)} refuted, ${num(r.findings_duplicate)} duplicates. ${num(r.nothing_found)} tasks ended with nothing found. ${num(r.contributors)} contributors so far.`));
  }
  function renderLive() {
    const w = live.throughput.windows, b = live.throughput.buckets_5m || [], f = live.stuck?.failing_prs;
    const axis = el("p", "vz-axis");
    axis.append(el("span", "", "1 hour ago"), el("span", "", "now"));
    fill("merges", el("p", "vz-big", `${num(w["1h"].prs_merged)} merged, ${num(w["1h"].submissions)} sent in`), chart(b.map((x) => ({ n: x.merges })), null, "Merged PRs in each 5 minutes"), axis,
      el("h3", "vz-subhead", "Sent in"), chart(b.map((x) => ({ n: x.submissions })), null, "Submissions in each 5 minutes"));
    if (f) {
      tag("failing", num(f.count), f.count ? "bad" : "good");
      const ul = el("ul", "vz-list");
      for (const p of (f.items || []).slice(0, 12)) {
        const li = el("li");
        li.append(link(p.pr_url, `#${p.pr}`, "mono"), ` ${str(p.author_login)}`, line(`${p.task || "no task"} · failing for ${ago(p.age_minutes * 60_000)}${p.blocks_leasing ? " · blocks new tasks for its author" : ""}`));
        ul.append(li);
      }
      fill("failing", ul);
    }
  }
  function renderOps() {
    const bad = (k) => (ops.errors?.[k] ? [line(`Could not refresh: ${ops.errors[k]}`, true)] : []);
    const al = ops.alarms || [], firing = al.filter((a) => a.state === "ALARM");
    tag("alarms", firing.length ? `${firing.length} firing` : al.length ? "all clear" : "waiting", firing.length ? "bad" : "good");
    const lamps = svg("svg", { viewBox: `0 0 300 ${Math.max(1, Math.ceil(al.length / 30)) * 10}`, class: "vz-lamps", role: "img", "aria-label": `${firing.length} of ${al.length} alarms are firing` });
    [...firing, ...al.filter((a) => a.state !== "ALARM")].forEach((a, i) => {
      const r = svg("rect", { x: (i % 30) * 10 + 1, y: Math.floor(i / 30) * 10 + 1, width: 8, height: 8, class: `lamp${a.state === "ALARM" ? " is-bad" : a.state === "OK" ? " is-good" : ""}` }), t = svg("title", {});
      t.textContent = `${a.name}: ${a.state}`; r.append(t); lamps.append(r);
    });
    const ul = el("ul", "vz-list");
    for (const a of firing.sort((x, y) => Date.parse(y.since) - Date.parse(x.since))) { const li = el("li", "is-bad"); li.append(el("strong", "", a.name), ` for ${ago(since(a.since))}`, line(a.description || a.metric)); ul.append(li); }
    fill("alarms", ...bad("alarms"), lamps, ul);
    const r = ops.repo;
    if (r) {
      fill("repo", ...bad("github"), stats([["Open PRs", num(r.open_prs)], ["Open issues", num(r.open_issues)], ["Commits on main", num(r.commits)], ["Size on GitHub", `${(r.size_kb / 1e6).toFixed(1)} GB`], ["Forks", num(r.forks)], ["Stars", num(r.stars)]]));
    } else fill("repo", ...bad("github"));
    const s = ops.stale;
    if (s) {
      tag("stale", `${num(s.over_24h)} quiet for a day`, s.over_24h ? "bad" : "good");
      const list = el("ul", "vz-list");
      for (const p of s.oldest) { const li = el("li"); li.append(link(p.url, `#${p.number}`, "mono"), ` ${str(p.title, 90)}`, line(`${p.author} · quiet for ${ago(since(p.updated_at))} · ${p.advice}`)); list.append(li); }
      fill("stale", line(`${num(s.over_72h)} have been quiet for 3 days or more.`), list);
    } else fill("stale", ...bad("github"));
  }
  /** What a maintainer should do now, the most urgent first. */
  function renderActions() {
    const list = [], add = (rank, title, why, href, word) => list.push({ rank, title, why, href, word });
    const t = trainState();
    if (train && t.tone === "bad") add(0, "Fix the merge train", t.text, "https://github.com/shrincsnet/shrincs.review/blob/main/docs/runbooks/merge-train.md", "Open runbook");
    for (const p of ops?.maintainer_prs || []) p.ready ? add(1, `Merge PR #${p.number}`, `${p.title} · checks pass`, p.url, "Go merge") : add(3, `Unblock PR #${p.number}`, `${p.title} · ${p.reason}`, p.url, "Open PR");
    for (const c of live?.service?.components || []) if (c.state !== "ok") add(c.state === "down" ? 0 : 2, `Check ${c.name}`, `The API says it is ${c.state}`, "/status/live/", "Open status");
    const firing = (ops?.alarms || []).filter((a) => a.state === "ALARM" && !a.name.endsWith("merge-train-no-push")), fresh = firing.filter((a) => since(a.since) < 864e5);
    for (const a of fresh) add(2, `Look at ${a.name}`, `${(a.description || a.metric).replace(/\.$/, "")}. Firing for ${ago(since(a.since))}`);
    if (firing.length > fresh.length) add(4, `Clear ${firing.length - fresh.length} old alarms`, "Firing for more than a day");
    const f = live?.stuck?.failing_prs?.count;
    if (f) add(4, `Help or close ${num(f)} failing PRs`, "The oldest are listed below", "/status/live/#triage-h", "Show all");
    const rv = live?.stuck;
    if (rv?.auto_review?.provisional_unconfirmed_count) add(3, `Confirm ${num(rv.auto_review.provisional_unconfirmed_count)} automatic reviews`, "They wait for a person", "/status/live/#triage-h", "Show all");
    if (rv?.aging_intake?.aging_count) add(3, `Triage ${num(rv.aging_intake.aging_count)} findings`, "They have waited too long in intake", "/status/live/#triage-h", "Show all");
    if (ops?.stale?.over_24h) add(4, `Help or close ${num(ops.stale.over_24h)} stale PRs`, "Quiet for more than a day", "#stale-h", "Show them");
    list.sort((a, b) => a.rank - b.rank);
    const ol = el("ol", "vz-actions");
    for (const a of list.slice(0, 12)) {
      const li = el("li", a.rank <= 1 ? "is-now" : ""), d = el("div");
      d.append(el("strong", "", a.title), line(a.why));
      li.append(d);
      if (a.href) li.append(link(a.href, a.word, `btn${a.rank === 1 ? " btn-primary" : ""}`));
      ol.append(li);
    }
    fill("actions", list.length ? ol : line("Nothing needs a maintainer right now."));
    const now = list.filter((a) => a.rank <= 1).length;
    tag("actions", now ? `${now} urgent` : list.length ? `${list.length} to do` : "clear", now ? "bad" : list.length ? "" : "good");
  }

  // ---- Polling -------------------------------------------------------------------------------------------------
  function renderFlow() { renderEnds(); renderKinds(); renderAgents(); renderHand(); }
  V.poll(5000, async () => {
    try { live = await V.getJson("/api/v1/status/live", 40_000); } catch (e) { V.connection(false, live ? `No answer. Last update ${ago(since(live.generated_at))} ago` : "No answer yet, trying again"); throw e; }
    const w = live.throughput.windows, q = live.queues;
    set("queue", num(q.tasks.open_slots));
    set("offer", num(q.task_window?.on_offer));
    for (const h of ["1h", "24h"]) { set(`merged${h}`, num(w[h].prs_merged)); set(`points${h}`, num(w[h].points_awarded)); }
    takeEvents(live.recent_events);
    renderFlow(); takeMerges(w); renderLive(); renderHealth(); renderActions();
    V.connection(true, `Live · ${num(w["5m"].audit_events)} events in 5 minutes`);
  });
  V.poll(20_000, async () => {
    const d = await V.getJson("/api/v1/leases", 20_000);
    leases = d.leases.filter((l) => l?.state === "active" && typeof l.holder_login === "string" && !events.get(l.id)?.gone);
    for (const l of leases) { const e = events.get(l.id); if (e) e.lease = l; }
    renderFlow();
    let n = 0;
    for (const l of leases) if (taken.has(l.id)) send([l.sublayer && `k:${l.sublayer}`, `l:${l.id}`, `a:${groupOf(l)}`], "accent", 0.2 + n++ * 0.25);
    taken.clear();
  });
  V.poll(90_000, async () => {
    const d = await V.getJson("/api/v1/tasks/map", 30_000);
    for (const a of d.areas) for (const s of a.sublayers) kinds.set(s.id, { id: s.id, title: str(s.title), area: str(a.title), available: s.counts.available, leased: s.counts.leased });
    renderFlow();
  });
  V.poll(20_000, async () => {
    const t = await V.getJson("/data/api/merge-train/status.json");
    if (t?.schema !== "shrincs-merge-train-status/1") return;
    train = t; renderTrain(); renderEnds(); renderActions();
  });
  if (V.isLocal) V.poll(20_000, async () => { ops = await V.getJson("/ops.json"); renderOps(); renderActions(); });
  for (const b of V.root.querySelectorAll("[data-group]")) b.addEventListener("click", () => {
    group = b.dataset.group;
    for (const o of V.root.querySelectorAll("[data-group]")) o.setAttribute("aria-pressed", String(o === b));
    for (const n of ["agents", "wall"]) col(n).replaceChildren();
    for (const k of [...nodes.keys()]) if (k.startsWith("a:")) nodes.delete(k);
    renderFlow();
  });
})();
