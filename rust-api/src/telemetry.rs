//! Public request and MCP telemetry (GET /api/v1/telemetry/live): how often, how long and how many failed, by route and by MCP
//! tool. It is counted in memory since the process started and never reads the database, so a poll costs next to nothing.
//!
//! It is public. So it names route templates (`/api/v1/tasks/:id`), never a path, a query, an argument, an address or a person;
//! routes for operators and for our own services are one line, `internal`; and a tool name is one of ours or `unknown-tool`.
use crate::{app::{Lane, Route, plain, public_read}, context::{App, Ctx}, http_boundary::{Reply, TaskRequest}, js, util::Res};
use parking_lot::Mutex;
use serde_json::{Value, json};
use std::collections::{BTreeMap, VecDeque};

pub const ROUTES: &[Route] = &[plain("GET", "/api/v1/telemetry/live", Lane::Read, telemetry_live)];

/// One point of a series, in seconds, and how many of them are kept: ten minutes.
const STEP_SECS: i64 = 10;
const STEPS: i64 = 60;
/// Minutes kept by key.
const MINUTES: i64 = 60;
const RECENT: usize = 40;
/// Upper bounds of the time classes in milliseconds, for percentiles. The last class is open.
const BOUNDS: [u64; 15] = [1, 2, 5, 10, 25, 50, 100, 250, 500, 1_000, 2_500, 5_000, 10_000, 20_000, 30_000];

#[derive(Clone, Copy, Default, Debug, PartialEq, Eq)]
struct Agg {
    count: u64,
    errors: u64,
    /// Answers 4xx: the caller must change something or slow down. They are not failures of the service.
    refused: u64,
    total_ms: u64,
    max_ms: u64,
    classes: [u32; BOUNDS.len() + 1],
}

impl Agg {
    fn add(&mut self, ms: u64, ok: bool, refused: bool) {
        self.count += 1;
        self.errors += u64::from(!ok);
        self.refused += u64::from(refused);
        self.total_ms = self.total_ms.saturating_add(ms);
        self.max_ms = self.max_ms.max(ms);
        self.classes[BOUNDS.partition_point(|b| *b < ms)] += 1;
    }

    fn merge(&mut self, o: &Agg) {
        self.count += o.count;
        self.errors += o.errors;
        self.refused += o.refused;
        self.total_ms = self.total_ms.saturating_add(o.total_ms);
        self.max_ms = self.max_ms.max(o.max_ms);
        for (mine, theirs) in self.classes.iter_mut().zip(o.classes) {
            *mine += theirs;
        }
    }

    /// The upper bound of the class that holds the `pct`th percentile, and never more than the longest call.
    fn percentile(&self, pct: u64) -> u64 {
        let rank = (self.count * pct).div_ceil(100).max(1);
        let mut seen = 0;
        for (i, n) in self.classes.iter().enumerate() {
            seen += u64::from(*n);
            if seen >= rank {
                return BOUNDS.get(i).copied().unwrap_or(self.max_ms).min(self.max_ms);
            }
        }
        self.max_ms
    }

    fn to_json(self) -> Value {
        json!({
            "count": self.count, "errors": self.errors, "refused": self.refused, "avg_ms": self.total_ms / self.count.max(1),
            "p50_ms": self.percentile(50), "p95_ms": self.percentile(95), "max_ms": self.max_ms,
        })
    }
}

struct Call {
    at: js::Ms,
    name: &'static str,
    method: &'static str,
    ms: u64,
    ok: bool,
    refused: bool,
}

type Key = (&'static str, &'static str);

/// The calls of one kind (requests, or MCP calls).
#[derive(Default)]
struct Calls {
    steps: VecDeque<(i64, Agg)>,
    minutes: VecDeque<(i64, BTreeMap<Key, Agg>)>,
    recent: VecDeque<Call>,
}

/// The bucket of unit `t`, with those older than `keep` units dropped. A clock that moved back (tests) starts over.
fn bucket<B: Default>(all: &mut VecDeque<(i64, B)>, t: i64, keep: i64) -> &mut B {
    if all.back().is_some_and(|(u, _)| *u > t) {
        all.clear();
    }
    while all.front().is_some_and(|(u, _)| *u <= t - keep) {
        all.pop_front();
    }
    if all.back().is_none_or(|(u, _)| *u != t) {
        all.push_back((t, B::default()));
    }
    &mut all.back_mut().expect("the bucket of this unit").1
}

impl Calls {
    fn add(&mut self, c: Call) {
        bucket(&mut self.steps, c.at.div_euclid(STEP_SECS * 1_000), STEPS).add(c.ms, c.ok, c.refused);
        bucket(&mut self.minutes, c.at.div_euclid(60_000), MINUTES).entry((c.method, c.name)).or_default().add(c.ms, c.ok, c.refused);
        if self.recent.len() == RECENT {
            self.recent.pop_front();
        }
        self.recent.push_back(c);
    }

    fn window(&self, now: js::Ms, minutes: i64) -> Vec<(Key, Agg)> {
        let t = now.div_euclid(60_000);
        let mut by: BTreeMap<Key, Agg> = BTreeMap::new();
        for (_, b) in self.minutes.iter().filter(|(u, _)| *u > t - minutes && *u <= t) {
            for (key, a) in b {
                by.entry(*key).or_default().merge(a);
            }
        }
        let mut out: Vec<_> = by.into_iter().collect();
        out.sort_by(|a, b| b.1.count.cmp(&a.1.count).then_with(|| a.0.cmp(&b.0)));
        out
    }

    fn to_json(&self, now: js::Ms) -> Value {
        let last = now.div_euclid(STEP_SECS * 1_000);
        // A step in which nothing happened is a zero, so every series has the same length.
        let series: Vec<Value> = (last - STEPS + 1..=last).map(|t| {
            let a = self.steps.iter().find(|(u, _)| *u == t).map(|(_, a)| *a).unwrap_or_default();
            json!({ "at": js::iso(t * STEP_SECS * 1_000), "count": a.count, "errors": a.errors, "avg_ms": a.total_ms / a.count.max(1), "max_ms": a.max_ms })
        }).collect();
        let list = |minutes: i64| -> (Value, Vec<Value>) {
            let rows = self.window(now, minutes);
            let mut all = Agg::default();
            rows.iter().for_each(|(_, a)| all.merge(a));
            (all.to_json(), rows.iter().map(|((method, name), a)| {
                let mut v = a.to_json();
                v["name"] = json!(name);
                v["method"] = json!(method);
                v
            }).collect())
        };
        let ((total_5m, by_5m), (total_1h, by_1h)) = (list(5), list(MINUTES));
        json!({
            "series_step_seconds": STEP_SECS, "series": series,
            "windows": { "5m": { "total": total_5m, "by_name": by_5m }, "1h": { "total": total_1h, "by_name": by_1h } },
            "recent": self.recent.iter().rev().map(|c| json!({ "at": js::iso(c.at), "name": c.name, "method": c.method, "ms": c.ms, "ok": c.ok })).collect::<Vec<_>>(),
        })
    }
}

#[derive(Default)]
struct Telemetry {
    api: Mutex<Calls>,
    mcp: Mutex<Calls>,
}

/// The public name of a route: its template, or `internal` for what only operators and our own services call.
fn public_name(route: Option<&'static Route>) -> Key {
    match route {
        None => ("", "no-route"),
        Some(r) if ["/internal", "/api/v1/admin"].iter().any(|p| r.path.starts_with(p)) => ("", "internal"),
        Some(r) => (r.method, r.path),
    }
}

/// One answered request. Only the server calls this. A client that went away before its answer is not counted.
pub(crate) fn note_request(app: &App, route: Option<&'static Route>, status: u16, ms: u64) {
    let (method, name) = public_name(route);
    app.state.get(Telemetry::default).api.lock().add(Call { at: app.host.now(), name, method, ms, ok: status < 500, refused: (400..500).contains(&status) });
}

/// One MCP call: the tool, or the protocol method for what is not a tool call.
pub(crate) fn note_mcp(app: &App, name: &'static str, method: &'static str, ms: u64, ok: bool) {
    app.state.get(Telemetry::default).mcp.lock().add(Call { at: app.host.now(), name, method, ms, ok, refused: false });
}

fn telemetry_live(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    public_read(ctx, c)?;
    let now = ctx.now();
    let t = ctx.app.state.get(Telemetry::default);
    let (api, mcp) = (t.api.lock().to_json(now), t.mcp.lock().to_json(now));
    Ok(Reply::json(200, &json!({ "schema": "shrincs-live-telemetry/1", "generated_at": js::iso(now), "api": api, "mcp": mcp })).header("cache-control", "no-store"))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn call(at: js::Ms, name: &'static str, ms: u64, ok: bool) -> Call {
        Call { at, name, method: "GET", ms, ok, refused: false }
    }

    #[test]
    fn counts_by_name_and_drops_what_is_old() {
        let mut c = Calls::default();
        let now = 10_000_000_000;
        c.add(call(now - 70 * 60_000, "old", 5, true));
        c.add(call(now - 20 * 60_000, "a", 100, true));
        for ms in [10, 10, 10, 900] {
            c.add(call(now, "a", ms, ms < 900));
        }
        let v = c.to_json(now);
        assert_eq!(v["series"].as_array().unwrap().len(), STEPS as usize);
        assert_eq!(v["series"][STEPS as usize - 1]["count"], 4);
        assert_eq!(v["series"][0]["count"], 0);
        let five = &v["windows"]["5m"]["by_name"];
        assert_eq!((five.as_array().unwrap().len(), &five[0]["count"], &five[0]["errors"]), (1, &json!(4), &json!(1)));
        assert_eq!((&five[0]["p50_ms"], &five[0]["p95_ms"], &five[0]["max_ms"]), (&json!(10), &json!(900), &json!(900)));
        assert_eq!((&v["windows"]["1h"]["total"]["count"], v["windows"]["1h"]["by_name"].as_array().unwrap().len()), (&json!(5), 1));
    }

    #[test]
    fn keeps_a_bounded_list_of_recent_calls_newest_first() {
        let mut c = Calls::default();
        for i in 0..100 {
            c.add(call(1_000_000 + i, "a", i as u64, true));
        }
        let v = c.to_json(1_000_100);
        assert_eq!((v["recent"].as_array().unwrap().len(), &v["recent"][0]["ms"]), (RECENT, &json!(99)));
    }

    #[test]
    fn a_refused_request_is_not_a_failure() {
        let mut c = Calls::default();
        c.add(Call { refused: true, ..call(1_000_000, "a", 1, true) });
        let total = &c.to_json(1_000_000)["windows"]["5m"]["total"];
        assert_eq!((&total["refused"], &total["errors"]), (&json!(1), &json!(0)));
    }

    #[test]
    fn a_clock_that_moves_back_starts_over() {
        let mut c = Calls::default();
        c.add(call(9_000_000, "a", 1, true));
        c.add(call(1_000_000, "a", 1, true));
        assert_eq!(c.to_json(1_000_000)["windows"]["1h"]["total"]["count"], 1);
    }

    #[test]
    fn operator_routes_are_one_line_and_no_name_is_a_real_path() {
        for r in crate::app::routes() {
            let (_, name) = public_name(Some(r));
            assert!(!name.contains("admin") && !name.starts_with("/internal"), "{name}");
        }
        assert_eq!(public_name(None).1, "no-route");
    }
}
