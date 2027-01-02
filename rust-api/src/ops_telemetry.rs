//! O(1) lock-lightweight in-memory telemetry rings for MCP per-tool timings, HTTP route-family load,
//! live server semaphore/connection pools, and lease-prompting cadence.
//!
//! Zero SQLite writes, zero unbounded maps (every dimension uses a fixed static slot array), and zero PRNG draws
//! so deterministic replay traces and existing endpoints remain untouched.
use crate::{context::App, js, util::Ms};
use parking_lot::Mutex;
use serde_json::{Value, json};
use std::{
    collections::VecDeque,
    ffi::CString,
    os::unix::ffi::OsStrExt,
    path::PathBuf,
    sync::{
        Arc, OnceLock,
        atomic::{AtomicUsize, Ordering},
    },
};

const SEC_WINDOW: usize = 300;
const MIN_WINDOW: usize = 1440;
const LATENCY_BUCKETS: usize = 16;

/// Upper bounds (ms, inclusive except last bucket) for the 16-bucket log2 latency histogram.
const LATENCY_UPPER_MS: [u64; LATENCY_BUCKETS] = [
    1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, u64::MAX,
];

fn hist_bucket(ms: u64) -> usize {
    if ms <= 1 {
        0
    } else {
        let log = 64u32.saturating_sub(ms.saturating_sub(1).leading_zeros()) as usize;
        log.min(LATENCY_BUCKETS - 1)
    }
}

fn hist_percentile_ms(hist: &[u64; LATENCY_BUCKETS], pct: u64) -> u64 {
    let total: u64 = hist.iter().sum();
    if total == 0 {
        return 0;
    }
    let target = (total * pct).div_ceil(100);
    let mut seen = 0u64;
    for (i, &count) in hist.iter().enumerate() {
        seen += count;
        if seen >= target {
            return if i == LATENCY_BUCKETS - 1 { 16384 } else { LATENCY_UPPER_MS[i] };
        }
    }
    0
}

// ---- Fixed closed-vocabulary MCP tool & protocol slots --------------------------------------------------------------

pub const MCP_SLOTS: [&str; 32] = [
    "status",
    "search",
    "get",
    "graph_neighbors",
    "list_findings",
    "list_leads",
    "list_follow_ups",
    "list_tasks",
    "open_issues_map",
    "search_open_issues",
    "check_task_claim",
    "coverage",
    "baseline",
    "context_pack",
    "atlas_map",
    "topic_synthesis",
    "lineage_tree",
    "finding_web",
    "duplicate_check",
    "validate_draft",
    "protocol",
    "testing_guide",
    "draft_question",
    "ask_question",
    "question_queue",
    "report_bug",
    "rpc:initialize",
    "rpc:tools/list",
    "rpc:resources/read",
    "rpc:prompts/get",
    "rpc:ping",
    "rpc:other",
];

pub fn mcp_slot_index(method: &str, tool_name: Option<&str>) -> usize {
    match method {
        "tools/call" => {
            let Some(name) = tool_name else { return 31 };
            MCP_SLOTS[..26].iter().position(|&s| s == name).unwrap_or(31)
        }
        "initialize" => 26,
        "tools/list" => 27,
        "resources/read" | "resources/list" | "resources/templates/list" => 28,
        "prompts/get" | "prompts/list" => 29,
        "ping" => 30,
        _ => 31,
    }
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum McpCallerTier {
    Anonymous = 0,
    T0OrAsk = 1,
    T1Plus = 2,
    PatronBot = 3,
    Schnitzel = 4,
}

const MCP_TIER_NAMES: [&str; 5] = ["anonymous", "t0_or_ask", "t1_plus", "patron_bot", "schnitzel"];

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum McpRateLimitKind {
    AnonymousWork = 0,
    AuthWork = 1,
    PerPerson = 2,
    PerAddress = 3,
    PublicReads = 4,
}

const MCP_RL_NAMES: [&str; 5] = [
    "mcp-anonymous-work",
    "mcp-authenticated-work",
    "mcp-calls-per-person",
    "mcp-calls-per-address",
    "public-reads",
];

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum McpOutcome {
    Ok,
    InvalidParams,
    TooLarge,
    StillBuilding,
    Error,
}

#[derive(Clone, Copy, Default)]
struct McpSlotAgg {
    calls: u64,
    errors: u64,
    invalid_params: u64,
    too_large: u64,
    still_building: u64,
    total_ms: u64,
    max_ms: u64,
    total_bytes: u64,
    hist: [u64; LATENCY_BUCKETS],
}

impl McpSlotAgg {
    fn record(&mut self, ms: u64, bytes: usize, outcome: McpOutcome) {
        self.calls += 1;
        self.total_ms = self.total_ms.saturating_add(ms);
        self.max_ms = self.max_ms.max(ms);
        self.total_bytes = self.total_bytes.saturating_add(bytes as u64);
        self.hist[hist_bucket(ms)] += 1;
        match outcome {
            McpOutcome::Ok => {}
            McpOutcome::InvalidParams => {
                self.errors += 1;
                self.invalid_params += 1;
            }
            McpOutcome::TooLarge => {
                self.errors += 1;
                self.too_large += 1;
            }
            McpOutcome::StillBuilding => {
                self.errors += 1;
                self.still_building += 1;
            }
            McpOutcome::Error => {
                self.errors += 1;
            }
        }
    }

    fn merge(&mut self, o: &McpSlotAgg) {
        self.calls += o.calls;
        self.errors += o.errors;
        self.invalid_params += o.invalid_params;
        self.too_large += o.too_large;
        self.still_building += o.still_building;
        self.total_ms = self.total_ms.saturating_add(o.total_ms);
        self.max_ms = self.max_ms.max(o.max_ms);
        self.total_bytes = self.total_bytes.saturating_add(o.total_bytes);
        for (a, b) in self.hist.iter_mut().zip(&o.hist) {
            *a += *b;
        }
    }
}

#[derive(Clone)]
struct McpBucket {
    slots: [McpSlotAgg; MCP_SLOTS.len()],
    tiers: [u64; 5],
    rate_limits: [u64; 5],
}

impl Default for McpBucket {
    fn default() -> Self {
        Self {
            slots: [McpSlotAgg::default(); MCP_SLOTS.len()],
            tiers: [0; 5],
            rate_limits: [0; 5],
        }
    }
}

impl McpBucket {
    fn merge(&mut self, o: &McpBucket) {
        for (a, b) in self.slots.iter_mut().zip(&o.slots) {
            a.merge(b);
        }
        for (a, b) in self.tiers.iter_mut().zip(&o.tiers) {
            *a += *b;
        }
        for (a, b) in self.rate_limits.iter_mut().zip(&o.rate_limits) {
            *a += *b;
        }
    }
}

// ---- Fixed HTTP route-family & lease-prompting rings ----------------------------------------------------------------

pub const HTTP_FAMILIES: [&str; 8] = [
    "leases",
    "mcp",
    "node_ssr",
    "status_ops",
    "board_catalog",
    "questions_community",
    "internal",
    "auth_admin_other",
];

pub fn classify_http_family(path: &str) -> usize {
    if path.starts_with("/api/v1/leases") || path.starts_with("/api/v1/ids/reserve") {
        0
    } else if path == "/api/v1/mcp" {
        1
    } else if path.starts_with("/node/") {
        2
    } else if path.starts_with("/api/v1/status") || path.starts_with("/api/v1/ops") || path == "/healthz" {
        3
    } else if path.starts_with("/api/v1/board")
        || path.starts_with("/api/v1/tasks")
        || path.starts_with("/api/v1/queue")
        || path.starts_with("/api/v1/open-issues")
        || path.starts_with("/api/v1/leaderboards")
        || path.starts_with("/api/v1/snapshot")
    {
        4
    } else if path.starts_with("/api/v1/questions")
        || path.starts_with("/api/v1/misalignments")
        || path.starts_with("/api/v1/patrons")
        || path.starts_with("/api/v1/missions/graveyard")
        || path.starts_with("/api/v1/reports")
    {
        5
    } else if path == "/internal" || path.starts_with("/internal/") {
        6
    } else {
        7
    }
}

#[derive(Clone, Copy, Default)]
struct HttpFamilyAgg {
    calls: u64,
    s2xx: u64,
    s3xx: u64,
    s4xx: u64,
    s429: u64,
    s5xx: u64,
    cache_hits: u64,
    total_ms: u64,
    max_ms: u64,
    hist: [u64; LATENCY_BUCKETS],
}

impl HttpFamilyAgg {
    fn record(&mut self, status: u16, ms: u64, cache_hit: bool) {
        self.calls += 1;
        self.total_ms = self.total_ms.saturating_add(ms);
        self.max_ms = self.max_ms.max(ms);
        self.hist[hist_bucket(ms)] += 1;
        if cache_hit {
            self.cache_hits += 1;
        }
        if status == 429 {
            self.s429 += 1;
        } else if (200..300).contains(&status) {
            self.s2xx += 1;
        } else if (300..400).contains(&status) {
            self.s3xx += 1;
        } else if (400..500).contains(&status) {
            self.s4xx += 1;
        } else if status >= 500 {
            self.s5xx += 1;
        }
    }

    fn merge(&mut self, o: &HttpFamilyAgg) {
        self.calls += o.calls;
        self.s2xx += o.s2xx;
        self.s3xx += o.s3xx;
        self.s4xx += o.s4xx;
        self.s429 += o.s429;
        self.s5xx += o.s5xx;
        self.cache_hits += o.cache_hits;
        self.total_ms = self.total_ms.saturating_add(o.total_ms);
        self.max_ms = self.max_ms.max(o.max_ms);
        for (a, b) in self.hist.iter_mut().zip(&o.hist) {
            *a += *b;
        }
    }
}

/// Live lease-prompting cadence ("how many agents are prompting leases right now").
pub const LEASE_PROMPT_OPS: [&str; 6] = ["next", "claim", "reserve", "confirm", "heartbeat", "notes"];

fn classify_lease_prompt(method: &str, path: &str) -> Option<usize> {
    if method != "POST" {
        return None;
    }
    match path {
        "/api/v1/leases/next" => Some(0),
        "/api/v1/leases/claim" => Some(1),
        "/api/v1/leases/reserve" => Some(2),
        "/api/v1/leases/confirm" => Some(3),
        _ => {
            let rest = path.strip_prefix("/api/v1/leases/")?;
            let (_, action) = rest.split_once('/')?;
            match action {
                "heartbeat" => Some(4),
                "notes" => Some(5),
                _ => None,
            }
        }
    }
}

#[derive(Clone, Copy, Default)]
struct PromptAgg {
    total: u64,
    granted: u64,
    empty: u64,
    rate_limited: u64,
    refused: u64,
}

impl PromptAgg {
    fn record(&mut self, status: u16) {
        self.total += 1;
        match status {
            200 | 201 => self.granted += 1,
            204 => self.empty += 1,
            429 => self.rate_limited += 1,
            _ => self.refused += 1,
        }
    }
    fn merge(&mut self, o: &PromptAgg) {
        self.total += o.total;
        self.granted += o.granted;
        self.empty += o.empty;
        self.rate_limited += o.rate_limited;
        self.refused += o.refused;
    }
}

#[derive(Clone, Default)]
struct HttpBucket {
    families: [HttpFamilyAgg; HTTP_FAMILIES.len()],
    prompts: [PromptAgg; LEASE_PROMPT_OPS.len()],
}

impl HttpBucket {
    fn merge(&mut self, o: &HttpBucket) {
        for (a, b) in self.families.iter_mut().zip(&o.families) {
            a.merge(b);
        }
        for (a, b) in self.prompts.iter_mut().zip(&o.prompts) {
            a.merge(b);
        }
    }
}

// ---- Generic bounded monotonic ring ---------------------------------------------------------------------------------

struct TimeRing<B> {
    keep: usize,
    buckets: VecDeque<(i64, B)>,
}

impl<B: Default + Clone> TimeRing<B> {
    fn new(keep: usize) -> Self {
        Self { keep, buckets: VecDeque::new() }
    }

    fn at(&mut self, unit: i64) -> &mut B {
        if self.buckets.back().is_some_and(|(u, _)| *u > unit) {
            self.buckets.clear();
        }
        while self.buckets.front().is_some_and(|(u, _)| *u <= unit - self.keep as i64) {
            self.buckets.pop_front();
        }
        if self.buckets.back().is_none_or(|(u, _)| *u != unit) {
            self.buckets.push_back((unit, B::default()));
        }
        &mut self.buckets.back_mut().expect("current bucket").1
    }

    fn fold_window(&self, unit: i64, span: usize, mut merge: impl FnMut(&mut B, &B)) -> B {
        let mut out = B::default();
        for (_, b) in self.buckets.iter().filter(|(u, _)| *u > unit - span as i64 && *u <= unit) {
            merge(&mut out, b);
        }
        out
    }
}

// ---- Attached server pool sampler & storage probe -------------------------------------------------------------------

pub type PoolSampler = Arc<dyn Fn() -> Option<Value> + Send + Sync>;

pub struct OpsTelemetry {
    mcp_in_flight: AtomicUsize,
    mcp: Mutex<(TimeRing<McpBucket>, TimeRing<McpBucket>)>,
    http: Mutex<(TimeRing<HttpBucket>, TimeRing<HttpBucket>)>,
    pools: OnceLock<PoolSampler>,
    db_path: OnceLock<PathBuf>,
}

impl Default for OpsTelemetry {
    fn default() -> Self {
        Self {
            mcp_in_flight: AtomicUsize::new(0),
            mcp: Mutex::new((TimeRing::new(SEC_WINDOW), TimeRing::new(MIN_WINDOW))),
            http: Mutex::new((TimeRing::new(SEC_WINDOW), TimeRing::new(60))),
            pools: OnceLock::new(),
            db_path: OnceLock::new(),
        }
    }
}

pub struct McpInFlightGuard<'a>(&'a AtomicUsize);
impl Drop for McpInFlightGuard<'_> {
    fn drop(&mut self) {
        self.0.fetch_sub(1, Ordering::AcqRel);
    }
}

pub fn telemetry(app: &App) -> Arc<OpsTelemetry> {
    app.state.get(OpsTelemetry::default)
}

pub fn attach_pool_sampler(app: &App, sampler: PoolSampler) {
    let _ = telemetry(app).pools.set(sampler);
}

pub fn attach_db_path(app: &App, path: PathBuf) {
    let _ = telemetry(app).db_path.set(path);
}

/// Measures SQLite DB + WAL sizes and host volume usage via `statvfs` without ever exposing any host filesystem path.
pub fn storage_json(app: &App) -> Option<Value> {
    let telem = telemetry(app);
    let db_path = telem.db_path.get()?;
    let file_len = |p: &std::path::Path| std::fs::metadata(p).map(|m| m.len()).unwrap_or(0);
    let db_bytes = file_len(db_path);
    let mut wal_os = db_path.as_os_str().to_os_string();
    wal_os.push("-wal");
    let wal_bytes = file_len(std::path::Path::new(&wal_os));

    let probe_dir = db_path.parent().unwrap_or(db_path.as_path());
    let c_path = CString::new(probe_dir.as_os_str().as_bytes()).ok()?;
    let mut vfs: libc::statvfs = unsafe { std::mem::zeroed() };
    let rc = unsafe { libc::statvfs(c_path.as_ptr(), &mut vfs) };
    let mb = |b: u64| js::num(js::round((b as f64 / (1024.0 * 1024.0)) * 10.0) / 10.0);
    if rc != 0 || vfs.f_blocks == 0 {
        return Some(json!({
            "sqlite_db_mb": mb(db_bytes),
            "sqlite_wal_mb": mb(wal_bytes),
        }));
    }
    let frsize = if vfs.f_frsize > 0 { vfs.f_frsize as u64 } else { vfs.f_bsize as u64 };
    let total_bytes = (vfs.f_blocks as u64).saturating_mul(frsize);
    let avail_bytes = (vfs.f_bavail as u64).saturating_mul(frsize);
    let used_bytes = total_bytes.saturating_sub((vfs.f_bfree as u64).saturating_mul(frsize));
    let gib = |b: u64| js::num(js::round((b as f64 / (1024.0 * 1024.0 * 1024.0)) * 100.0) / 100.0);
    let pct = if total_bytes > 0 {
        js::round((used_bytes as f64 / total_bytes as f64) * 1000.0) / 10.0
    } else {
        0.0
    };
    Some(json!({
        "disk_total_bytes": total_bytes,
        "disk_used_bytes": used_bytes,
        "disk_avail_bytes": avail_bytes,
        "disk_total_gib": gib(total_bytes),
        "disk_used_gib": gib(used_bytes),
        "disk_avail_gib": gib(avail_bytes),
        "disk_used_pct": js::num(pct),
        "sqlite_db_mb": mb(db_bytes),
        "sqlite_wal_mb": mb(wal_bytes),
    }))
}

pub fn enter_mcp(t: &OpsTelemetry) -> McpInFlightGuard<'_> {
    t.mcp_in_flight.fetch_add(1, Ordering::AcqRel);
    McpInFlightGuard(&t.mcp_in_flight)
}

pub fn record_mcp_rate_limit(app: &App, now_ms: Ms, kind: McpRateLimitKind, tier: McpCallerTier) {
    let (sec, min) = (now_ms.div_euclid(1_000), now_ms.div_euclid(60_000));
    let t = telemetry(app);
    let mut g = t.mcp.lock();
    let sb = g.0.at(sec);
    sb.rate_limits[kind as usize] += 1;
    sb.tiers[tier as usize] += 1;
    let mb = g.1.at(min);
    mb.rate_limits[kind as usize] += 1;
    mb.tiers[tier as usize] += 1;
}

pub fn record_mcp_call(
    app: &App,
    now_ms: Ms,
    slot: usize,
    tier: McpCallerTier,
    ms: u64,
    bytes: usize,
    outcome: McpOutcome,
) {
    let idx = slot.min(MCP_SLOTS.len() - 1);
    let (sec, min) = (now_ms.div_euclid(1_000), now_ms.div_euclid(60_000));
    let t = telemetry(app);
    let mut g = t.mcp.lock();
    let sb = g.0.at(sec);
    sb.slots[idx].record(ms, bytes, outcome);
    sb.tiers[tier as usize] += 1;
    let mb = g.1.at(min);
    mb.slots[idx].record(ms, bytes, outcome);
    mb.tiers[tier as usize] += 1;
}

pub fn record_http_call(app: &App, now_ms: Ms, method: &str, path: &str, status: u16, ms: u64, cache_hit: bool) {
    let fam = classify_http_family(path);
    let prompt = classify_lease_prompt(method, path);
    let (sec, min) = (now_ms.div_euclid(1_000), now_ms.div_euclid(60_000));
    let t = telemetry(app);
    let mut g = t.http.lock();
    let sb = g.0.at(sec);
    sb.families[fam].record(status, ms, cache_hit);
    if let Some(p) = prompt {
        sb.prompts[p].record(status);
    }
    let mb = g.1.at(min);
    mb.families[fam].record(status, ms, cache_hit);
    if let Some(p) = prompt {
        mb.prompts[p].record(status);
    }
}

/// Public snapshot of MCP per-tool timings, concurrency, and caller-tier load.
pub fn mcp_telemetry_json(app: &App, now_ms: Ms, mcp_state: &str) -> Value {
    let (sec, min) = (now_ms.div_euclid(1_000), now_ms.div_euclid(60_000));
    let t = telemetry(app);
    let in_flight = t.mcp_in_flight.load(Ordering::Acquire);
    let (w1m, w5m, w1h, w24h) = {
        let g = t.mcp.lock();
        (
            g.0.fold_window(sec, 60, McpBucket::merge),
            g.0.fold_window(sec, SEC_WINDOW, McpBucket::merge),
            g.1.fold_window(min, 60, McpBucket::merge),
            g.1.fold_window(min, MIN_WINDOW, McpBucket::merge),
        )
    };
    let (anon_entries, anon_keys_active, anon_in_flight) = app.mcp_work.lock().active_summary();
    let (auth_entries, auth_keys_active, auth_in_flight) = app.mcp_auth_work.lock().active_summary();
    let health = app.mcp_health_stats();

    let mut tools: Vec<(u64, u64, usize, Value)> = Vec::new();
    for (i, &name) in MCP_SLOTS.iter().enumerate() {
        let (s1m, s5m, s1h, s24h) = (&w1m.slots[i], &w5m.slots[i], &w1h.slots[i], &w24h.slots[i]);
        // Always include active tools and top read/write tools that have seen calls, or keep core tools visible.
        if s24h.calls == 0 && i >= 26 {
            continue;
        }
        let avg_ms = if s1h.calls > 0 {
            js::round((s1h.total_ms as f64 / s1h.calls as f64) * 10.0) / 10.0
        } else if s24h.calls > 0 {
            js::round((s24h.total_ms as f64 / s24h.calls as f64) * 10.0) / 10.0
        } else {
            0.0
        };
        let hist_src = if s1h.calls > 0 { &s1h.hist } else { &s24h.hist };
        let avg_bytes = s1h
            .total_bytes
            .checked_div(s1h.calls)
            .or_else(|| s24h.total_bytes.checked_div(s24h.calls))
            .unwrap_or(0);
        tools.push((
            s1h.total_ms,
            s24h.calls,
            i,
            json!({
                "name": name,
                "is_tool": i < 26,
                "calls_1m": s1m.calls,
                "calls_5m": s5m.calls,
                "calls_1h": s1h.calls,
                "calls_24h": s24h.calls,
                "avg_ms": js::num(avg_ms),
                "p50_ms": hist_percentile_ms(hist_src, 50),
                "p95_ms": hist_percentile_ms(hist_src, 95),
                "max_ms_1h": s1h.max_ms,
                "max_ms_24h": s24h.max_ms,
                "total_ms_1h": s1h.total_ms,
                "avg_bytes": avg_bytes,
                "errors_1h": s1h.errors,
                "invalid_params_1h": s1h.invalid_params,
                "too_large_1h": s1h.too_large,
                "still_building_1h": s1h.still_building,
            }),
        ));
    }
    tools.sort_by(|a, b| b.0.cmp(&a.0).then_with(|| b.1.cmp(&a.1)).then_with(|| a.2.cmp(&b.2)));

    let calls_sum = |b: &McpBucket| b.slots.iter().map(|s| s.calls).sum::<u64>();
    let errors_sum = |b: &McpBucket| b.slots.iter().map(|s| s.errors).sum::<u64>();
    let ms_sum = |b: &McpBucket| b.slots.iter().map(|s| s.total_ms).sum::<u64>();

    let tier_obj = |b: &McpBucket| -> Value {
        let mut m = serde_json::Map::new();
        for (k, &v) in MCP_TIER_NAMES.iter().zip(&b.tiers) {
            m.insert((*k).into(), v.into());
        }
        m.into()
    };
    let rl_obj = |b: &McpBucket| -> Value {
        let mut m = serde_json::Map::new();
        for (k, &v) in MCP_RL_NAMES.iter().zip(&b.rate_limits) {
            m.insert((*k).into(), v.into());
        }
        m.into()
    };

    json!({
        "state": mcp_state,
        "in_flight": in_flight,
        "rebuilding": health.rebuilding,
        "still_building_1m": health.still_building_1m,
        "still_building_5m": health.still_building_5m,
        "totals": {
            "calls_1m": calls_sum(&w1m),
            "calls_5m": calls_sum(&w5m),
            "calls_1h": calls_sum(&w1h),
            "calls_24h": calls_sum(&w24h),
            "errors_1h": errors_sum(&w1h),
            "cpu_ms_1m": ms_sum(&w1m),
            "cpu_ms_1h": ms_sum(&w1h),
            "rate_limited_5m": w5m.rate_limits.iter().sum::<u64>(),
            "rate_limited_1h": w1h.rate_limits.iter().sum::<u64>(),
        },
        "work_budgets": {
            "anonymous_active_callers": anon_keys_active,
            "anonymous_in_flight": anon_in_flight,
            "anonymous_tracked_entries": anon_entries,
            "authenticated_active_callers": auth_keys_active,
            "authenticated_in_flight": auth_in_flight,
            "authenticated_tracked_entries": auth_entries,
        },
        "by_tier_1h": tier_obj(&w1h),
        "by_tier_24h": tier_obj(&w24h),
        "rate_limits_1h": rl_obj(&w1h),
        "tools": tools.into_iter().map(|t| t.3).collect::<Vec<_>>(),
    })
}

/// Public snapshot of HTTP route-family load, lease-prompting pulse, and server pool pressure.
pub fn http_load_json(app: &App, now_ms: Ms) -> Value {
    let (sec, min) = (now_ms.div_euclid(1_000), now_ms.div_euclid(60_000));
    let t = telemetry(app);
    let (w1m, w5m, w1h) = {
        let g = t.http.lock();
        (
            g.0.fold_window(sec, 60, HttpBucket::merge),
            g.0.fold_window(sec, SEC_WINDOW, HttpBucket::merge),
            g.1.fold_window(min, 60, HttpBucket::merge),
        )
    };

    let families: Vec<Value> = HTTP_FAMILIES
        .iter()
        .enumerate()
        .map(|(i, &name)| {
            let (f1m, f5m, f1h) = (&w1m.families[i], &w5m.families[i], &w1h.families[i]);
            let hist_src = if f5m.calls > 0 { &f5m.hist } else { &f1h.hist };
            let avg_ms = if f5m.calls > 0 {
                js::round((f5m.total_ms as f64 / f5m.calls as f64) * 10.0) / 10.0
            } else if f1h.calls > 0 {
                js::round((f1h.total_ms as f64 / f1h.calls as f64) * 10.0) / 10.0
            } else {
                0.0
            };
            json!({
                "family": name,
                "calls_1m": f1m.calls,
                "calls_5m": f5m.calls,
                "calls_1h": f1h.calls,
                "rps_1m": js::num(js::round((f1m.calls as f64 / 60.0) * 100.0) / 100.0),
                "s2xx_5m": f5m.s2xx,
                "s3xx_5m": f5m.s3xx,
                "s4xx_5m": f5m.s4xx,
                "s429_5m": f5m.s429,
                "s5xx_5m": f5m.s5xx,
                "cache_hits_5m": f5m.cache_hits,
                "avg_ms": js::num(avg_ms),
                "p50_ms": hist_percentile_ms(hist_src, 50),
                "p95_ms": hist_percentile_ms(hist_src, 95),
                "max_ms_5m": f5m.max_ms,
            })
        })
        .collect();

    let prompts: Vec<Value> = LEASE_PROMPT_OPS
        .iter()
        .enumerate()
        .map(|(i, &op)| {
            let (p1m, p5m, p1h) = (&w1m.prompts[i], &w5m.prompts[i], &w1h.prompts[i]);
            json!({
                "op": op,
                "calls_1m": p1m.total,
                "calls_5m": p5m.total,
                "calls_1h": p1h.total,
                "granted_5m": p5m.granted,
                "empty_5m": p5m.empty,
                "rate_limited_5m": p5m.rate_limited,
                "refused_5m": p5m.refused,
            })
        })
        .collect();

    let calls_1m: u64 = w1m.families.iter().map(|f| f.calls).sum();
    let calls_5m: u64 = w5m.families.iter().map(|f| f.calls).sum();
    let calls_1h: u64 = w1h.families.iter().map(|f| f.calls).sum();
    let s429_5m: u64 = w5m.families.iter().map(|f| f.s429).sum();
    let s5xx_5m: u64 = w5m.families.iter().map(|f| f.s5xx).sum();

    let pools = t
        .pools
        .get()
        .and_then(|sample| sample())
        .unwrap_or_else(|| json!({ "attached": false }));

    json!({
        "totals": {
            "calls_1m": calls_1m,
            "calls_5m": calls_5m,
            "calls_1h": calls_1h,
            "rps_1m": js::num(js::round((calls_1m as f64 / 60.0) * 100.0) / 100.0),
            "rps_5m": js::num(js::round((calls_5m as f64 / 300.0) * 100.0) / 100.0),
            "s429_5m": s429_5m,
            "s5xx_5m": s5xx_5m,
        },
        "pools": pools,
        "routes": families,
        "lease_prompts": prompts,
    })
}

/// Maintainer-only rate-limiter resident bucket telemetry (anti-abuse visibility, omitted from public tier).
pub fn admin_rate_limiter_json(app: &App) -> Value {
    let person_buckets = app.limiter.lock().resident_buckets();
    let ip_buckets = app.ip_limiter.lock().resident_buckets();
    let max_buckets = crate::ratelimit::RateLimiter::max_buckets();
    let (anon_entries, anon_active, anon_inflight) = app.mcp_work.lock().active_summary();
    let (auth_entries, auth_active, auth_inflight) = app.mcp_auth_work.lock().active_summary();
    json!({
        "person_limiter_buckets": person_buckets,
        "ip_limiter_buckets": ip_buckets,
        "max_buckets": max_buckets,
        "mcp_anonymous_work": { "entries": anon_entries, "active_keys": anon_active, "in_flight": anon_inflight },
        "mcp_authenticated_work": { "entries": auth_entries, "active_keys": auth_active, "in_flight": auth_inflight },
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn histogram_percentiles_and_tool_slots_are_exact_and_bounded() {
        assert_eq!(mcp_slot_index("tools/call", Some("context_pack")), 13);
        assert_eq!(mcp_slot_index("tools/call", Some("finding_web")), 17);
        assert_eq!(mcp_slot_index("tools/call", Some("nonexistent_attack_tool")), 31);
        assert_eq!(mcp_slot_index("initialize", None), 26);

        let mut agg = McpSlotAgg::default();
        for &ms in &[1, 2, 3, 4, 5, 10, 20, 50, 120, 900] {
            agg.record(ms, 4096, McpOutcome::Ok);
        }
        agg.record(250, 0, McpOutcome::TooLarge);
        assert_eq!(agg.calls, 11);
        assert_eq!(agg.errors, 1);
        assert_eq!(agg.too_large, 1);
        assert!(hist_percentile_ms(&agg.hist, 50) <= 16);
        assert!(hist_percentile_ms(&agg.hist, 95) >= 256);
    }

    #[test]
    fn lease_prompt_and_family_classification() {
        assert_eq!(classify_http_family("/api/v1/leases/next"), 0);
        assert_eq!(classify_http_family("/api/v1/mcp"), 1);
        assert_eq!(classify_http_family("/node/FND-000001/"), 2);
        assert_eq!(classify_http_family("/api/v1/ops/live"), 3);
        assert_eq!(classify_lease_prompt("POST", "/api/v1/leases/next"), Some(0));
        assert_eq!(classify_lease_prompt("POST", "/api/v1/leases/LSE-000123/heartbeat"), Some(4));
        assert_eq!(classify_lease_prompt("GET", "/api/v1/leases"), None);
    }
}
