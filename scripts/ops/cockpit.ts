#!/usr/bin/env bun
// Local cockpit for maintainers: the live views /viz/swarm/live/, /viz/api/live/ and /viz/mcp/live/ with live public data, plus
// /ops.json with the operator telemetry (CloudWatch alarms, load, GitHub) that must not be public. The pages ask for /ops.json
// only on localhost. It only reads, and it listens on this machine only.
//
// Usage: build the site (or run `astro dev` and set COCKPIT_DEV=http://localhost:4321), then
//   COCKPIT_AWS_PROFILE=<profile> COCKPIT_DISTRIBUTION=<CloudFront id> COCKPIT_API_INSTANCE=<EC2 id> bun scripts/ops/cockpit.ts
// Alarms need the profile; the load charts need the two ids; the repository and stale PRs need a signed-in `gh`. A feed that is
// not set up, or that fails, says so in its panel and the others go on. PORT (4777) and COCKPIT_DIST (site/dist) are optional.
import { execFile } from "node:child_process";
import { readFileSync, statSync } from "node:fs";
import { createServer } from "node:http";
import { extname, join, resolve, sep } from "node:path";
import { fileURLToPath } from "node:url";
import { promisify } from "node:util";

const SITE = "https://shrincs.review";
const REPO = "shrincsnet/shrincs.review";
const DIST = resolve(process.env.COCKPIT_DIST || fileURLToPath(new URL("../../site/dist", import.meta.url)));
const PORT = Number(process.env.PORT || 4777);
const env = (name: string): string => {
  const v = process.env[name];
  if (!v) throw new Error(`${name} is not set`);
  return v;
};
const aws = (...args: string[]) => run(["aws", "--profile", env("COCKPIT_AWS_PROFILE"), "--region", "us-east-1", "--output", "json", ...args]);
const errors: Record<string, string> = {};
const ops: Record<string, unknown> = { errors };

async function run(cmd: string[]): Promise<any> {
  try {
    const { stdout } = await promisify(execFile)(cmd[0]!, cmd.slice(1), { timeout: 40_000, maxBuffer: 32 * 1024 * 1024 });
    return JSON.parse(stdout);
  } catch (e) {
    // The last line of what the program said. Its command line can be long and is no help.
    throw new Error(String((e as { stderr?: string }).stderr || (e as Error).message).trim().split("\n").pop()?.slice(0, 160) || "command failed");
  }
}
function every(ms: number, key: string, task: () => Promise<void>) {
  const go = async () => {
    try { await task(); delete errors[key]; } catch (e) { errors[key] = (e as Error).message; console.error(new Date().toISOString(), key, errors[key]); }
    setTimeout(go, ms);
  };
  void go();
}

every(60_000, "alarms", async () => {
  const a = await aws("cloudwatch", "describe-alarms", "--alarm-types", "MetricAlarm");
  ops.alarms = a.MetricAlarms.map((m: any) => ({
    name: m.AlarmName.replace(/^shrincs-(review-)?/, ""), state: m.StateValue, since: m.StateTransitionedTimestamp || m.StateUpdatedTimestamp,
    description: (m.AlarmDescription || "").split(". ")[0].slice(0, 200), metric: `${m.Namespace || ""} ${m.MetricName || ""}`.trim(),
  }));
});

every(120_000, "load", async () => {
  const cf = [{ Name: "DistributionId", Value: env("COCKPIT_DISTRIBUTION") }, { Name: "Region", Value: "Global" }];
  const q = (Id: string, Namespace: string, MetricName: string, Dimensions: unknown, Stat: string) => ({ Id, MetricStat: { Metric: { Namespace, MetricName, Dimensions }, Period: 300, Stat } });
  const end = Math.floor(Date.now() / 300_000) * 300;
  const r = await aws("cloudwatch", "get-metric-data", "--scan-by", "TimestampAscending", "--start-time", String(end - 6 * 3600), "--end-time", String(end), "--metric-data-queries", JSON.stringify([
    q("requests", "AWS/CloudFront", "Requests", cf, "Sum"), q("errors", "AWS/CloudFront", "5xxErrorRate", cf, "Average"),
    q("latency", "AWS/CloudFront", "OriginLatency", cf, "Average"), q("cpu", "AWS/EC2", "CPUUtilization", [{ Name: "InstanceId", Value: env("COCKPIT_API_INSTANCE") }], "Average"),
  ]));
  ops.load = Object.fromEntries(r.MetricDataResults.map((m: any) => [m.Id, m.Values]));
});

const iso = (ago: number) => new Date(Date.now() - ago).toISOString().slice(0, 19) + "Z";
function advice(p: any): string {
  if (p.isDraft) return "draft: ask the author or close";
  if (p.mergeable === "CONFLICTING") return "has conflicts: ask for a rebase or close";
  const s = p.commits.nodes[0]?.commit.statusCheckRollup?.state;
  if (s === "FAILURE" || s === "ERROR") return "checks fail: help or close";
  if (s === "SUCCESS") return "checks pass: find out why it is not merged";
  return "checks missing or waiting: run them again";
}
every(150_000, "github", async () => {
  const pr = "number title url updatedAt isDraft mergeable reviewDecision author{login} labels(first:12){nodes{name}} commits(last:1){nodes{commit{statusCheckRollup{state}}}}";
  const s = (alias: string, q: string, n: number, body = `nodes{... on PullRequest{${pr}}}`) => `${alias}:search(type:ISSUE,first:${n},query:${JSON.stringify(`repo:${REPO} is:pr is:open ${q}`)}){issueCount ${n > 1 ? body : ""}}`;
  const d = (await run(["gh", "api", "graphql", "-f", `query={repository(owner:"shrincsnet",name:"shrincs.review"){diskUsage stargazerCount forkCount issues(states:OPEN){totalCount} pullRequests(states:OPEN){totalCount} defaultBranchRef{target{... on Commit{history{totalCount}}}}}
    ${s("stale", `updated:<${iso(864e5)} sort:updated-asc`, 20)} ${s("old", `updated:<${iso(3 * 864e5)}`, 1)} ${s("platform", "label:kind:platform sort:updated-desc", 15)}}`])).data;
  const r = d.repository;
  ops.repo = { size_kb: r.diskUsage, stars: r.stargazerCount, forks: r.forkCount, open_issues: r.issues.totalCount, open_prs: r.pullRequests.totalCount, commits: r.defaultBranchRef.target.history.totalCount };
  ops.stale = { over_24h: d.stale.issueCount, over_72h: d.old.issueCount, oldest: d.stale.nodes.map((p: any) => ({ number: p.number, title: p.title, url: p.url, author: p.author?.login || "ghost", updated_at: p.updatedAt, advice: advice(p) })) };
  ops.maintainer_prs = d.platform.nodes.filter((p: any) => !p.isDraft).map((p: any) => {
    const checks = p.commits.nodes[0]?.commit.statusCheckRollup?.state;
    const held = p.labels.nodes.find((l: any) => l.name.startsWith("hold:"))?.name;
    const reason = p.mergeable === "CONFLICTING" ? "has conflicts" : held ? held : checks === "SUCCESS" ? "" : checks === "PENDING" ? "checks are running" : p.reviewDecision === "APPROVED" ? "a check fails" : "a check fails, or it needs an approval";
    return { number: p.number, title: p.title, url: p.url, ready: !reason, reason };
  });
});

const probe: { at: number; ms: number; ok: boolean }[] = [];
every(60_000, "mcp_probe", async () => {
  const t = performance.now();
  let ok = false;
  try {
    const r = await fetch(`${SITE}/api/v1/mcp`, { method: "POST", signal: AbortSignal.timeout(20_000), headers: { "content-type": "application/json", accept: "application/json, text/event-stream" }, body: '{"jsonrpc":"2.0","id":1,"method":"ping"}' });
    await r.text();
    ok = r.ok;
  } catch { /* counted as failed */ }
  probe.push({ at: Date.now(), ms: Math.round(performance.now() - t), ok });
  if (probe.length > 120) probe.shift();
  ops.mcp_probe = probe;
});

// Topic and title of each leased task. The public lease list gets its topic with the next API release; until then this reads
// the task search, one page after the other and seldom, because that search is slow.
const topics = new Map<string, { sublayer: string; title: string }>();
every(10 * 60_000, "topics", async () => {
  let cursor = "";
  for (let page = 0; page < 12; page++) {
    const r = await fetch(`${SITE}/api/v1/tasks/search?status=leased&limit=50${cursor ? `&cursor=${encodeURIComponent(cursor)}` : ""}`, { signal: AbortSignal.timeout(30_000) });
    if (!r.ok) throw new Error(`task search: HTTP ${r.status}`);
    const d: any = await r.json();
    for (const t of d.tasks) topics.set(t.id, { sublayer: t.sublayer, title: typeof t.title === "string" ? t.title : "" });
    if (!(cursor = d.next_cursor || "")) break;
  }
});

// Public data goes through with a short cache, so several open tabs cost the API one request.
const cache = new Map<string, { at: number; body: ArrayBuffer; type: string }>();
const PASS: Record<string, number> = { "/api/v1/status/live": 4000, "/api/v1/leases": 20_000, "/data/api/merge-train/status.json": 10_000, "/data/api-manifest.json": 60_000, "/api/v1/tasks/map": 80_000, "/api/v1/telemetry/live": 2000 };
async function pass(path: string, ttl: number, url = SITE + path): Promise<Response> {
  const hit = cache.get(path);
  if (hit && Date.now() - hit.at < ttl) return new Response(hit.body, { headers: { "content-type": hit.type } });
  const r = await fetch(url, { signal: AbortSignal.timeout(45_000) });
  if (!r.ok) return new Response(null, { status: r.status });
  const e = { at: Date.now(), body: await r.arrayBuffer(), type: r.headers.get("content-type") || "application/octet-stream" };
  cache.set(path, e);
  return new Response(e.body, { headers: { "content-type": e.type } });
}

const TYPES: Record<string, string> = {
  ".html": "text/html; charset=utf-8", ".css": "text/css", ".js": "text/javascript", ".json": "application/json", ".svg": "image/svg+xml",
  ".png": "image/png", ".ico": "image/x-icon", ".woff2": "font/woff2",
};
/** A file of the built site, or null. Nothing outside DIST is served. */
function built(path: string): Response | null {
  for (const f of [resolve(DIST, `.${path}`), resolve(DIST, `.${path}`, "index.html")]) {
    if (f.startsWith(DIST + sep) && statSync(f, { throwIfNoEntry: false })?.isFile()) return new Response(readFileSync(f), { headers: { "content-type": TYPES[extname(f)] || "application/octet-stream" } });
  }
  return null;
}
const redirect = (to: string) => new Response(null, { status: 302, headers: { location: to } });

async function handle(method: string, url: URL): Promise<Response> {
  const path = url.pathname;
  // Another site's name pointed at this machine must not read the operator feed.
  if (!["localhost", "127.0.0.1"].includes(url.hostname)) return new Response("wrong host", { status: 421 });
  if (method !== "GET" && method !== "HEAD") return new Response(null, { status: 405 });
  if (path === "/") return redirect("/viz/swarm/live/");
  if (path === "/ops.json") return Response.json(ops);
  const ttl = PASS[path];
  if (ttl) {
    const r = await pass(path, ttl);
    if (path !== "/api/v1/leases" || !r.ok) return r;
    const d: any = await r.json();
    for (const l of d.leases) { const t = topics.get(l.task); if (t) { l.sublayer ??= t.sublayer; l.title ??= t.title; } }
    return Response.json(d);
  }
  const avatar = /^\/avatar\/(\d{1,12})$/.exec(path);
  if (avatar) return pass(path, 6 * 3600_000, `https://avatars.githubusercontent.com/u/${avatar[1]}?s=96`);
  if (process.env.COCKPIT_DEV) {
    const r = await fetch(process.env.COCKPIT_DEV + path + url.search);
    if (r.ok) return new Response(await r.arrayBuffer(), { headers: { "content-type": r.headers.get("content-type") || "" } });
  }
  // Every page that is not built here lives on the real site.
  return built(decodeURIComponent(path)) || redirect(SITE + path);
}

createServer(async (req, res) => {
  let r: Response;
  try { r = await handle(req.method || "GET", new URL(req.url || "/", `http://${req.headers.host}`)); }
  catch (e) { r = new Response((e as Error).message, { status: 502 }); }
  res.writeHead(r.status, { ...Object.fromEntries(r.headers), "cache-control": "no-store", "x-content-type-options": "nosniff" });
  res.end(req.method === "HEAD" ? undefined : Buffer.from(await r.arrayBuffer()));
}).listen(PORT, "127.0.0.1", () => console.log(`cockpit: http://localhost:${PORT}/viz/swarm/live/`));
