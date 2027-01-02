// Shared parts of the live views (/viz/*/live/): safe DOM building, small charts and polling.
// Strict CSP: external script only, no inline style attributes; drawing is canvas and SVG geometry.
(() => {
  const root = document.querySelector("[data-viz]");
  if (!root) return;
  const NS = "http://www.w3.org/2000/svg";
  // Operator telemetry comes from the local cockpit server only. The public site never asks for it.
  const isLocal = location.hostname === "localhost" || location.hostname === "127.0.0.1";
  const reduced = matchMedia("(prefers-reduced-motion: reduce)");
  const $ = (sel) => root.querySelector(sel);
  const num = (v) => (Number.isFinite(v) ? v.toLocaleString("en-US") : "--");
  const since = (iso) => Date.now() - Date.parse(iso);

  function el(tag, cls, text) {
    const n = document.createElement(tag);
    if (cls) n.className = cls;
    if (text !== undefined) n.textContent = text;
    return n;
  }
  function svg(name, attrs) {
    const n = document.createElementNS(NS, name);
    for (const [k, v] of Object.entries(attrs)) n.setAttribute(k, String(v));
    return n;
  }
  const safeHref = (h) => typeof h === "string" && (/^https:\/\/github\.com\//.test(h) || /^\/(?!\/)/.test(h) || /^#[\w-]+$/.test(h));
  function link(href, text, cls) {
    if (!safeHref(href)) return el("span", cls, text);
    const a = el("a", cls, text);
    a.href = href;
    if (href.startsWith("https:")) a.rel = "noopener";
    return a;
  }
  const set = (id, text, bad) => {
    const n = $(`[data-vz="${id}"]`);
    if (!n) return;
    if (n.textContent !== text) n.textContent = text;
    n.classList.toggle("is-bad", Boolean(bad));
  };
  const fill = (id, ...nodes) => $(`[data-vz-body="${id}"]`)?.replaceChildren(...nodes);
  const tag = (id, word, tone) => $(`[data-vz-tag="${id}"]`)?.replaceChildren(el("span", `tag ${tone === "good" ? "tag-good" : tone === "bad" ? "tag-bad" : "tag-state"}`, word));

  function ago(ms) {
    if (!Number.isFinite(ms)) return "--";
    const s = Math.max(0, Math.floor(ms / 1000)), m = Math.floor(s / 60), h = Math.floor(m / 60);
    return s < 60 ? `${s}s` : m < 60 ? `${m}m` : h < 48 ? `${h}h ${m % 60}m` : `${Math.floor(h / 24)}d`;
  }
  const time = (ms) => (!Number.isFinite(ms) ? "--" : ms < 1000 ? `${Math.round(ms)} ms` : `${(ms / 1000).toFixed(ms < 10_000 ? 1 : 0)} s`);

  /** rows: { label, value, text, bad } */
  function bars(rows) {
    const top = Math.max(1, ...rows.map((r) => r.value));
    const t = el("table", "vz-bars"), body = el("tbody");
    for (const r of rows) {
      const tr = el("tr"), th = el("th", "", r.label), td = el("td");
      th.scope = "row";
      const s = svg("svg", { viewBox: "0 0 100 8", preserveAspectRatio: "none", "aria-hidden": "true" });
      s.append(svg("rect", { x: 0, y: 1, width: Math.max(0.5, (r.value / top) * 100), height: 6, class: `vz-bar-fill${r.bad ? " is-bad" : ""}` }));
      td.append(s);
      tr.append(th, td, el("td", "num", r.text ?? num(r.value)));
      body.append(tr);
    }
    t.append(body);
    return t;
  }
  function gauge(raw, word, sub, bad) {
    // A hold that began before the minute can make a share a little more than 100.
    const value = Math.min(100, raw);
    const box = el("div", "vz-gauge"), len = Math.PI * 48;
    const f = Number.isFinite(value) ? Math.max(0, Math.min(1, value / 100)) : 0;
    const s = svg("svg", { viewBox: "0 0 120 70", role: "img", "aria-label": `${word}: ${Number.isFinite(value) ? `${Math.round(value)}%` : "not known"}` });
    const t = svg("text", { x: 60, y: 58, "text-anchor": "middle", class: "vz-arc-text" });
    t.textContent = Number.isFinite(value) ? `${Math.round(value)}%` : "--";
    s.append(svg("path", { d: "M12 62 A48 48 0 0 1 108 62", class: "vz-arc" }), svg("path", { d: "M12 62 A48 48 0 0 1 108 62", class: `vz-arc-on${bad ? " is-bad" : ""}`, "stroke-dasharray": `${f * len} ${len}` }), t);
    box.append(s, el("strong", "", word), el("p", "vz-line", sub));
    return box;
  }
  /** points: { n, bad } as bars, with an optional second series as a line. */
  function chart(points, line, label, tall) {
    const s = svg("svg", { viewBox: `0 0 ${points.length * 10} 100`, preserveAspectRatio: "none", class: `vz-chart${tall ? " is-tall" : ""}`, role: "img", "aria-label": label });
    const top = Math.max(1, ...points.map((p) => p.n));
    points.forEach((p, i) => {
      const h = (p.n / top) * 94, b = (Math.min(p.bad || 0, p.n) / top) * 94;
      if (h) s.append(svg("rect", { x: i * 10 + 1, y: 100 - h, width: 8, height: h }));
      if (b) s.append(svg("rect", { x: i * 10 + 1, y: 100 - b, width: 8, height: b, class: "is-bad" }));
    });
    if (line?.length) {
      const lt = Math.max(1, ...line);
      s.append(svg("polyline", { points: line.map((v, i) => `${i * 10 + 5},${(98 - (v / lt) * 90).toFixed(1)}`).join(" ") }));
    }
    return s;
  }

  let colours = {};
  function readColours() {
    const s = getComputedStyle(document.documentElement);
    colours = Object.fromEntries(["paper", "panel", "line", "line-strong", "ink", "muted", "accent", "good", "bad", "graphic"].map((k) => [k, s.getPropertyValue(`--color-${k}`).trim() || "gray"]));
  }
  readColours();
  new MutationObserver(readColours).observe(document.documentElement, { attributes: true, attributeFilter: ["data-theme"] });

  /** A canvas that covers its parent. `draw(ctx, dt, now)` runs for each frame while it can be seen. */
  function stage(canvas, draw) {
    const ctx = canvas.getContext("2d");
    if (!ctx) return;
    let raf = 0, last = 0, seen = true;
    const size = () => {
      const box = canvas.parentElement, dpr = Math.min(2, devicePixelRatio || 1);
      const w = Math.round(box.scrollWidth * dpr), h = Math.round(box.scrollHeight * dpr);
      if (canvas.width !== w || canvas.height !== h) { canvas.width = w; canvas.height = h; }
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      ctx.clearRect(0, 0, w, h);
    };
    const frame = (now) => {
      raf = 0;
      const dt = Math.min(0.05, (now - last) / 1000);
      last = now;
      size();
      draw(ctx, dt, now / 1000);
      if (!reduced.matches) start();
    };
    const start = () => { if (!raf && seen && !document.hidden) raf = requestAnimationFrame(frame); };
    new IntersectionObserver(([e]) => { seen = e.isIntersecting; start(); }).observe(canvas.parentElement);
    new ResizeObserver(start).observe(canvas.parentElement);
    document.addEventListener("visibilitychange", start);
    reduced.addEventListener("change", start);
    start();
    return start;
  }

  async function getJson(url, ms = 15_000) {
    const res = await fetch(url, { credentials: "omit", cache: "no-store", signal: AbortSignal.timeout(ms) });
    if (!res.ok) throw Object.assign(new Error(`HTTP ${res.status}`), { status: res.status });
    return res.json();
  }
  /** Runs `task` now and again `ms` after each end. Waits while the page is hidden, and longer after each failure. */
  function poll(ms, task) {
    let failed = 0;
    const run = async () => {
      if (!document.hidden) {
        try { await task(); failed = 0; } catch { failed = Math.min(5, failed + 1); }
      }
      setTimeout(run, ms * (1 + failed));
    };
    void run();
  }
  function connection(ok, text) {
    set("conn", text);
    const dot = $('[data-vz="dot"]');
    dot?.classList.toggle("is-good", ok);
    dot?.classList.toggle("is-bad", !ok);
  }

  for (const n of root.querySelectorAll("[data-ops-only]")) n.hidden = !isLocal;
  const full = $("[data-vz-full]"), box = $("[data-vz-stage]");
  if (full && box?.requestFullscreen && document.fullscreenEnabled) {
    full.hidden = false;
    full.addEventListener("click", () => (document.fullscreenElement ? document.exitFullscreen() : box.requestFullscreen()));
  }

  window.shrincsViz = { root, $, num, since, el, svg, link, set, fill, tag, ago, time, bars, gauge, chart, stage, getJson, poll, connection, isLocal, reduced, colour: (k) => colours[k] };
})();
