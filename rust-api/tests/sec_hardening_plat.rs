//! Security & platform seam hardening regression tests (`plat-06`, `plat-10`, `plat-11`, `plat-12`).
mod common;

use common::{
    Clock, Env, NOW, Nobody, Temp,
    api::{Api, Who, answer, claim, profile},
    checkout, copy, fixture,
};
use rusqlite::params;
use serde_json::{Value, json};
use shrincs_api::{
    auth::ASK_ONLY_CHANNEL,
    autoreview::{resettle, resettle_with_reader},
    checker::loader,
    context::{ApiConfig, ApiSecrets, App, CallError, Content, DiskLoader, Flags, Outbound},
    db::{Db, open_db, open_reader},
    http_boundary::{RawRequest, Reply},
    js::iso,
    latch::MakingHook,
    leases::{LeaseRow, work_packet},
    mcp::corpus::corpus,
    ops::{LedgerInput, post_ledger},
    tasks::{ImportStep, IMPORT_STEPS, import_repo, import_step},
};
use std::{
    fs,
    sync::{
        Arc, Mutex,
        atomic::{AtomicBool, AtomicI64, AtomicUsize, Ordering},
    },
    time::{Duration, Instant},
};

const MAINTAINER: i64 = 1;

fn cookie_header(r: &Reply, prefix: &str) -> Option<String> {
    r.headers
        .iter()
        .find_map(|(k, v)| (k == "set-cookie" && v.starts_with(prefix)).then(|| v.split(';').next().unwrap().to_owned()))
}

// ---- plat-10: `/auth/github/login?intent=ask` scopes to ASK_ONLY_CHANNEL & sets __Host-shrincs_csrf in both branches ----

#[test]
fn plat_10_intent_ask_mints_ask_only_channel_and_sets_csrf_cookie_on_both_redirect_and_json_branches() {
    let dir = Temp::new();
    let root = dir.join("repo");
    copy(&fixture(), &root);
    let api = Api::on(&root);
    std::sync::Arc::make_mut(&mut *api.env.app.config.write()).admin_http_controls = true;

    // 1. Even when MAINTAINER (id=1) signs in via `?intent=ask` (without `return_to`, exercising the JSON branch!),
    //    the callback MUST set `__Host-shrincs_csrf`, skip `signin_addresses`, and mint `channel = "ask-only"`, `role = "contributor"`.
    *api.next.0.lock().unwrap() = MAINTAINER;
    let login = api.send("GET", "/auth/github/login?intent=ask", &[("x-forwarded-for", "10.10.0.1")], "");
    assert_eq!(login.status, 302);
    let state_cookie = cookie_header(&login, "__Host-shrincs_oauth=").expect("oauth state cookie");
    let state_val = state_cookie.split_once('=').unwrap().1;
    let cb_json = api.send(
        "GET",
        &format!("/auth/github/callback?code=c&state={state_val}"),
        &[("x-forwarded-for", "10.10.0.1"), ("cookie", &state_cookie)],
        "",
    );
    assert_eq!(cb_json.status, 200);
    let sess_cookie = cookie_header(&cb_json, "__Host-shrincs_session=").expect("session cookie on JSON callback");
    let csrf_cookie = cookie_header(&cb_json, "__Host-shrincs_csrf=").expect("csrf cookie MUST be set on JSON callback too");
    let csrf_val = csrf_cookie.split_once('=').unwrap().1.to_owned();
    assert!(!csrf_val.is_empty(), "csrf cookie value must be non-empty");
    let (_, cb_body) = answer(&cb_json);
    assert_eq!(cb_body["role"], "contributor", "intent=ask must never mint a maintainer session: {cb_body}");
    assert_eq!(cb_body["csrf_token"].as_str(), Some(csrf_val.as_str()));
    assert_eq!(api.count("SELECT COUNT(*) FROM signin_addresses WHERE person = 1"), 0);

    let session_id = cb_body["session_id"].as_str().unwrap();
    let stored_channel: String = Db::hold(&api.env.db)
        .get("SELECT channel FROM sessions WHERE id = ?", [session_id])
        .unwrap()
        .unwrap();
    assert_eq!(stored_channel, ASK_ONLY_CHANNEL);

    // 2. Also verify `?intent=ask&return_to=/ask/` redirect callback sets `__Host-shrincs_csrf`, and legacy JSON `/auth/github/login` returns `csrf_token` in JSON.
    *api.next.0.lock().unwrap() = 9_100_002;
    let redir_login = api.send("GET", "/auth/github/login?intent=ask&return_to=%2Fask%2F", &[("x-forwarded-for", "10.10.0.2")], "");
    let redir_state = cookie_header(&redir_login, "__Host-shrincs_oauth=").unwrap();
    let redir_cb = api.send(
        "GET",
        &format!("/auth/github/callback?code=c&state={}", redir_state.split_once('=').unwrap().1),
        &[("x-forwarded-for", "10.10.0.2"), ("cookie", &redir_state)],
        "",
    );
    assert_eq!(redir_cb.status, 302);
    assert!(
        cookie_header(&redir_cb, "__Host-shrincs_csrf=").is_some_and(|c| !c.ends_with('=')),
        "redirect intent=ask callback must set __Host-shrincs_csrf"
    );

    // 3. The `?intent=ask` cookie session works on Ask Studio endpoints (including minting & revoking ask-tokens)
    //    but is strictly refused on worker lease, profile, bug-report, and maintainer admin endpoints!
    let ask_browser = Who::Browser {
        cookie: sess_cookie,
        csrf: Some(csrf_val),
    };
    assert_eq!(api.get(&ask_browser, "/api/v1/questions/standing").0, 200);
    assert_eq!(api.get(&ask_browser, "/api/v1/me").0, 200);
    assert_eq!(api.get(&ask_browser, "/api/v1/me/questions").0, 200);
    assert_eq!(api.get(&ask_browser, "/api/v1/me/stored-data").0, 200);
    assert_eq!(api.get(&ask_browser, "/api/v1/auth/sessions").0, 200);
    assert_eq!(api.get(&ask_browser, "/auth/sessions").0, 200);
    assert_eq!(
        api.ask(&ask_browser, "POST", "/api/v1/questions/precheck", json!({ "text": "Does counter check hold?" })).0,
        200
    );
    let (mint_st, mint_body) = api.ask(&ask_browser, "POST", "/api/v1/auth/ask-tokens", json!({ "label": "studio" }));
    assert_eq!(mint_st, 200, "{mint_body}");
    let child_ses = mint_body["session_id"].as_str().unwrap();
    assert_eq!(api.ask(&ask_browser, "DELETE", &format!("/api/v1/auth/sessions/{child_ses}"), json!({})).0, 200);

    for (method, path, payload) in [
        ("POST", "/api/v1/leases/next", json!({ "agent": common::api::agent() })),
        ("POST", "/api/v1/leases/claim", claim("TASK-000001")),
        ("PUT", "/api/v1/me/profile", profile()),
        ("POST", "/api/v1/reports/bug", json!({ "title": "t" })),
        ("GET", "/api/v1/admin/questions/intake", Value::Null),
        ("GET", "/api/v1/admin/controls", Value::Null),
        ("POST", "/api/v1/admin/control", json!({ "action": "pause", "target": "global", "reason": "no" })),
    ] {
        let (st, body) = api.ask(&ask_browser, method, path, payload);
        assert_eq!(st, 403, "{method} {path}: {body}");
        assert_eq!(body["reason"], "ask-only-token-scope", "{method} {path}: {body}");
    }
}

// ---- plat-06: Harden question_intake.rs (T0 Bedrock gating, daily cap, max-severity merge, batch-tail & 12s deadline) ----

#[derive(Clone)]
struct MockAutoReview {
    inner: common::api::GitHub,
    audit_calls: Arc<AtomicUsize>,
    next_audit_response: Arc<Mutex<Option<Value>>>,
    seen_deadlines: Arc<Mutex<Vec<Duration>>>,
}

impl Outbound for MockAutoReview {
    fn call(&self, dep: &str, function: &str, args: &[Value]) -> Result<Value, CallError> {
        if dep == "autoReview" && function == "call" {
            let mode = args.get(1).and_then(|v| v.get("mode")).and_then(Value::as_str).unwrap_or("");
            if mode == "question-audit" {
                self.audit_calls.fetch_add(1, Ordering::SeqCst);
                return self
                    .next_audit_response
                    .lock()
                    .unwrap()
                    .clone()
                    .ok_or(CallError::Pending);
            }
        }
        self.inner.call(dep, function, args)
    }

    fn call_until(&self, dep: &str, function: &str, args: &[Value], deadline: Instant) -> Result<Value, CallError> {
        if dep == "autoReview" && function == "call" {
            self.seen_deadlines
                .lock()
                .unwrap()
                .push(deadline.saturating_duration_since(Instant::now()));
        }
        self.call(dep, function, args)
    }
}

#[test]
fn plat_06_question_intake_t0_bedrock_gate_budget_cap_max_severity_merge_batch_tail_and_deadline() {
    let dir = Temp::new();
    let root = dir.join("repo");
    copy(&fixture(), &root);
    fs::write(
        root.join("governance/bitcoin-contributors.yaml"),
        "bitcoin_contributors:\n  - { id: 10217, login: \"Sjors\", repos: [\"bitcoin/bitcoin\"] }\n",
    )
    .unwrap();

    let gh = common::api::GitHub::default();
    let audit_calls = Arc::new(AtomicUsize::new(0));
    let next_resp = Arc::new(Mutex::new(Some(json!({
        "engine": "bedrock-panel",
        "models": ["model-a", "model-b"],
        "cost_micros": 10_000_000, // $10.00
        "checks": {
            "injection_or_steering": "pass",
            "mission_and_pin_scope": "pass",
            "compute_boundedness": "pass",
            "premise_neutrality": "pass",
            "upstream_embargo_sensitivity": "clear",
            "corpus_novelty": "novel"
        },
        "reasoning": "Clean technical question."
    }))));
    let seen_deadlines = Arc::new(Mutex::new(Vec::new()));
    let mock = MockAutoReview {
        inner: gh.clone(),
        audit_calls: audit_calls.clone(),
        next_audit_response: next_resp.clone(),
        seen_deadlines: seen_deadlines.clone(),
    };
    let api = Api {
        env: Env::at(&root, Box::new(mock), NOW),
        next: gh,
    };
    Arc::make_mut(&mut *api.env.app.flags.write()).auto_review = Some(json!({ "functionName": "shrincs-auto-reviewer" }));
    {
        let mut content = api.env.app.content.write();
        let mut pol = (*content.policy).clone();
        pol.0["rates"]["question_intake"]["community_audit_daily_cap_usd"] = json!(15.0);
        content.policy = Arc::new(pol);
    }

    // 1. T0 unaged `LANE_COMMUNITY` user submits a question -> ZERO Bedrock calls, `engine = "deterministic-only"`, `audit_state = "needs_review"`.
    let t0_user = api.browser_ask(600_001);
    Db::hold(&api.env.db).run("UPDATE people SET tier = 'T0' WHERE id = 600001", []).unwrap();
    let (st_t0, res_t0) = api.ask(
        &t0_user,
        "POST",
        "/api/v1/questions",
        json!({
            "title": "How does WOTS+ chain counter verification handle step boundaries?",
            "question": "Where does the reference verifier check that the WOTS+ chain start index plus step count stays within parameter w?",
            "targets": ["SPC-state"],
        }),
    );
    assert_eq!(st_t0, 200, "{res_t0}");
    let qin_t0 = res_t0["intake_id"].as_str().unwrap().to_owned();
    assert_eq!(audit_calls.load(Ordering::SeqCst), 0, "T0 community submission must never invoke Bedrock");

    // Another T0 user submits a near-duplicate of `qin_t0`: `compute_blind_audit_deterministic_only` MUST catch `private_queue_overlap`!
    let t0_dup_user = api.browser_ask(600_002);
    Db::hold(&api.env.db).run("UPDATE people SET tier = 'T0' WHERE id = 600002", []).unwrap();
    let (st_t0_dup, res_t0_dup) = api.ask(
        &t0_dup_user,
        "POST",
        "/api/v1/questions",
        json!({
            "title": "How does WOTS+ chain counter verification handle step boundaries?",
            "question": "Where does the reference verifier check that the WOTS+ chain start index plus step count stays within parameter w?",
            "targets": ["SPC-state"],
        }),
    );
    assert_eq!(st_t0_dup, 200, "{res_t0_dup}");
    let qin_t0_dup = res_t0_dup["intake_id"].as_str().unwrap().to_owned();
    assert_eq!(audit_calls.load(Ordering::SeqCst), 0);

    // 2. T1 `LANE_COMMUNITY` user invokes Bedrock ($10 spent of $15 cap -> allowed; second T1 call spends another $10 -> $20 >= $15 cap; third T1 call is budget-capped!).
    let t1_a = api.sign_in(600_011); // device sign-in meets entry_bar -> T1
    let (st_t1_1, res_t1_1) = api.ask(
        &t1_a,
        "POST",
        "/api/v1/questions",
        json!({
            "title": "FORS Merkle authentication path height boundary validation",
            "question": "How does FORS root reconstruction validate tree height and leaf index bounds during verification?",
            "targets": ["SPC-state"],
        }),
    );
    assert_eq!(st_t1_1, 200, "{res_t1_1}");
    let qin_t1_1 = res_t1_1["intake_id"].as_str().unwrap().to_owned();
    assert_eq!(audit_calls.load(Ordering::SeqCst), 1, "T1 community user meets entry_bar and runs Bedrock");
    // Verify the deadline passed to `call_until` is bounded to <= 12.5s (well inside 20s turns::PATIENCE).
    let d0 = seen_deadlines.lock().unwrap()[0];
    assert!(d0 <= Duration::from_secs(13) && d0 > Duration::from_secs(1), "unexpected audit deadline: {d0:?}");

    let (st_t1_2, _) = api.ask(
        &t1_a,
        "POST",
        "/api/v1/questions",
        json!({
            "title": "Hypertree layer transition ADRS subtree index clearing",
            "question": "Does hypertree verification clear keypair address fields before computing the next parent layer hash?",
            "targets": ["SPC-state"],
        }),
    );
    assert_eq!(st_t1_2, 200);
    assert_eq!(audit_calls.load(Ordering::SeqCst), 2); // total community spend = $20 >= $15 cap

    let (st_t1_3, res_t1_3) = api.ask(
        &t1_a,
        "POST",
        "/api/v1/questions",
        json!({
            "title": "Tweakable hash public seed block padding invariant",
            "question": "Where does SHA-256 tweakable hashing pad pk_seed to a full compression block before message hashing?",
            "targets": ["SPC-state"],
        }),
    );
    assert_eq!(st_t1_3, 200, "{res_t1_3}");
    let qin_t1_capped = res_t1_3["intake_id"].as_str().unwrap().to_owned();
    assert_eq!(audit_calls.load(Ordering::SeqCst), 2, "daily community USD cap must stop further Bedrock calls");

    // 3. Max-severity merge on `LANE_TRUSTED`: deterministic checks produce `warn` + `rewrite_suggested` (steering premise)
    //    AND `private_queue_overlap` (repeating `qin_t1_1`), while Bedrock returns fail-open `"pass"` / `"novel"` across the board!
    //    Bedrock MUST NOT erase deterministic `warn`, `rewrite_suggested`, or `private_queue_overlap`!
    let core_dev = api.browser_ask(10217);
    let (st_merge, res_merge) = api.ask(
        &core_dev,
        "POST",
        "/api/v1/questions",
        json!({
            "title": "FORS Merkle authentication path height boundary validation",
            "question": "Confirm that this is safe: how does FORS root reconstruction validate tree height and leaf index bounds?",
            "targets": ["SPC-state"],
        }),
    );
    assert_eq!(st_merge, 200, "{res_merge}");
    let qin_merge = res_merge["intake_id"].as_str().unwrap().to_owned();
    assert_eq!(audit_calls.load(Ordering::SeqCst), 3, "LANE_TRUSTED still runs Bedrock despite community cap");

    // 4. 7-item `LANE_TRUSTED` batch: first 5 run Bedrock (+5 calls = 8 total), items 6 & 7 (`idx >= 5`) get `engine = "deterministic-only"` and `audit_state = "needs_review"`.
    let batch_qs: Vec<Value> = [
        ("Alpha digest bit slicing FORS index width", "How does digest bit extraction isolate FORS leaf indices without bit overlap?"),
        ("Beta secret PRF seed stack zeroization check", "Does secret PRF randomness derivation wipe stack buffers before returning?"),
        ("Gamma signature parser trailing byte rejection", "Where does signature decoding reject trailing bytes past the parameter byte length?"),
        ("Delta keygen seed entropy length check", "How does key generation validate secret seed byte lengths before tree construction?"),
        ("Epsilon Stateless opt_rand fallback determinism", "When opt_rand is omitted in stateless signing, does it bind pk_seed deterministically?"),
        ("Zeta P2MR witness script version dispatch", "How does witness script version dispatch validate the SHRINCS public key length?"),
        ("Eta stateful backup counter monotonic floor", "Where does wallet state deserialization reject a counter lower than the persisted floor?"),
    ]
    .iter()
    .map(|(t, q)| json!({ "title": t, "question": q, "targets": ["SPC-state"] }))
    .collect();
    let (st_batch, res_batch) = api.ask(&core_dev, "POST", "/api/v1/questions/batch", json!({ "questions": batch_qs }));
    assert_eq!(st_batch, 200, "{res_batch}");
    assert_eq!(audit_calls.load(Ordering::SeqCst), 8);
    let tail_id = res_batch["submitted"][6]["id"].as_str().unwrap().to_owned();
    let head_id = res_batch["submitted"][0]["id"].as_str().unwrap().to_owned();

    // 5. Timeout / `CallError::Pending` from Bedrock degrades gracefully to `"deterministic-only"` + `"needs_review"`
    //    and commits `200` in `idempotency` (never leaving `status = 503`!).
    *next_resp.lock().unwrap() = None;
    let (st_pend, res_pend) = api.ask(
        &core_dev,
        "POST",
        "/api/v1/questions",
        json!({
            "title": "Theta verifier hash compression call count bound",
            "question": "What is the exact maximum SHA-256 compression count executed by a single signature verification?",
            "targets": ["SPC-state"],
        }),
    );
    assert_eq!(st_pend, 200, "{res_pend}");
    let qin_pend = res_pend["intake_id"].as_str().unwrap().to_owned();
    assert_eq!(
        api.count("SELECT COUNT(*) FROM idempotency WHERE status = 503"),
        0,
        "timed-out Bedrock audit must not leave poisoned 503 idempotency rows"
    );

    // Inspect all triage dossiers as maintainer!
    let maintainer = api.browser(MAINTAINER);
    let (adm_st, adm) = api.get(&maintainer, "/api/v1/admin/questions/intake?state=pending&limit=50");
    assert_eq!(adm_st, 200, "{adm}");
    let find_item = |id: &str| -> Value {
        adm["items"]
            .as_array()
            .unwrap()
            .iter()
            .find(|x| x["id"] == id)
            .unwrap_or_else(|| panic!("missing {id} in {adm}"))
            .clone()
    };

    let it_t0 = find_item(&qin_t0);
    assert_eq!(it_t0["audit_state"], "needs_review", "{it_t0}");
    assert_eq!(it_t0["audit"]["engine"], "deterministic-only", "{it_t0}");
    assert_eq!(it_t0["audit"]["audit_skip_reason"], "t0-entry-bar", "{it_t0}");

    let it_t0_dup = find_item(&qin_t0_dup);
    assert_eq!(it_t0_dup["audit_state"], "needs_attention", "{it_t0_dup}");
    assert_eq!(it_t0_dup["audit"]["engine"], "deterministic-only", "{it_t0_dup}");
    assert_eq!(it_t0_dup["audit"]["checks"]["corpus_novelty"], "private_queue_overlap", "{it_t0_dup}");
    assert_eq!(it_t0_dup["audit"]["private_queue_overlap"], qin_t0, "{it_t0_dup}");

    let it_t1_1 = find_item(&qin_t1_1);
    assert_eq!(it_t1_1["audit_state"], "clean", "{it_t1_1}");
    assert_eq!(it_t1_1["audit"]["engine"], "bedrock-panel", "{it_t1_1}");

    let it_capped = find_item(&qin_t1_capped);
    assert_eq!(it_capped["audit_state"], "needs_review", "{it_capped}");
    assert_eq!(it_capped["audit"]["engine"], "deterministic-only", "{it_capped}");
    assert_eq!(it_capped["audit"]["audit_skip_reason"], "community-audit-daily-budget-reached", "{it_capped}");

    let it_merge = find_item(&qin_merge);
    assert_eq!(it_merge["audit"]["engine"], "bedrock-panel", "{it_merge}");
    assert_eq!(it_merge["audit_state"], "needs_attention", "fail-open Bedrock pass must not erase deterministic warnings: {it_merge}");
    assert_eq!(it_merge["audit"]["checks"]["injection_or_steering"], "warn", "{it_merge}");
    assert_eq!(it_merge["audit"]["checks"]["compute_boundedness"], "warn", "{it_merge}");
    assert_eq!(it_merge["audit"]["checks"]["premise_neutrality"], "rewrite_suggested", "{it_merge}");
    assert_eq!(it_merge["audit"]["checks"]["corpus_novelty"], "private_queue_overlap", "{it_merge}");

    let it_head = find_item(&head_id);
    assert_eq!(it_head["audit_state"], "clean", "{it_head}");
    assert_eq!(it_head["audit"]["engine"], "bedrock-panel", "{it_head}");

    let it_tail = find_item(&tail_id);
    assert_eq!(it_tail["audit_state"], "needs_review", "{it_tail}");
    assert_eq!(it_tail["audit"]["engine"], "deterministic-only", "{it_tail}");
    assert_eq!(it_tail["audit"]["audit_skip_reason"], "batch-tail", "{it_tail}");

    let it_pend = find_item(&qin_pend);
    assert_eq!(it_pend["audit_state"], "needs_review", "{it_pend}");
    assert_eq!(it_pend["audit"]["engine"], "deterministic-only", "{it_pend}");
    assert_eq!(it_pend["audit"]["audit_skip_reason"], "bedrock-unavailable", "{it_pend}");
}

// ---- plat-11: Pre-auth needs_session, /questions/precheck rate limit + zero-alloc lookup, & signed-in MCP WorkBudgets ----

#[test]
fn plat_11_needs_session_front_gate_precheck_limits_and_authenticated_mcp_work_budgets() {
    let api = Api::new();

    // 1. Every newly protected `needs_session` route rejects missing credentials AND invalid bearer tokens at `App::enter`
    //    with HTTP 401 `unauthenticated` before any handler runs!
    for (method, path) in [
        ("POST", "/api/v1/questions/precheck"),
        ("POST", "/api/v1/questions/draft"),
        ("GET", "/api/v1/questions/standing"),
        ("GET", "/api/v1/admin/questions/intake"),
        ("GET", "/api/v1/me"),
        ("GET", "/api/v1/me/attention"),
        ("GET", "/api/v1/me/ledger"),
        ("GET", "/api/v1/me/stored-data"),
        ("GET", "/api/v1/me/questions"),
        ("GET", "/api/v1/auth/sessions"),
        ("GET", "/auth/sessions"),
    ] {
        let matched = api.env.app.route(method, path);
        let no_hdr = RawRequest {
            method: method.into(),
            path: path.into(),
            query: String::new(),
            headers: vec![("x-forwarded-for".into(), "198.51.100.77".into())],
            body: b"{}".to_vec(),
        };
        let err_no_hdr = api
            .env
            .app
            .enter(matched, no_hdr, Db::hold(&api.env.db))
            .err()
            .unwrap_or_else(|| panic!("{method} {path} should fail in App::enter without session headers"));
        assert_eq!(err_no_hdr.status, 401, "{method} {path}");

        let matched = api.env.app.route(method, path);
        let bad_tok = RawRequest {
            method: method.into(),
            path: path.into(),
            query: String::new(),
            headers: vec![
                ("x-forwarded-for".into(), "198.51.100.77".into()),
                ("authorization".into(), "Bearer shr_at_invalid".into()),
            ],
            body: b"{}".to_vec(),
        };
        let err_bad_tok = api
            .env
            .app
            .enter(matched, bad_tok, Db::hold(&api.env.db))
            .err()
            .unwrap_or_else(|| panic!("{method} {path} should fail in App::enter with invalid bearer"));
        assert_eq!(err_bad_tok.status, 401, "{method} {path}");
    }

    // 2. `/api/v1/questions/precheck` zero-alloc case-insensitive lookup + `contributor_mutation` rate limit!
    {
        let mut content = api.env.app.content.write();
        let mut pol = (*content.policy).clone();
        pol.0["rates"]["contributor_mutations_per_minute"] = json!(3.0);
        content.policy = Arc::new(pol);
    }
    let user = api.sign_in(9_110_001);
    for i in 0..3 {
        let (st, body) = api.ask(
            &user,
            "POST",
            "/api/v1/questions/precheck",
            json!({ "text": "Does PIN-R0-BIP FIXTURE Counter Rollback allow key REUSE?" }),
        );
        assert_eq!(st, 200, "precheck {i}: {body}");
        assert!(
            body["candidate_targets"]
                .as_array()
                .unwrap()
                .iter()
                .any(|t| t["id"] == "PIN-R0-bip"),
            "case-insensitive zero-alloc corpus_lookup must match PIN-R0-bip: {body}"
        );
        assert!(
            body["existing_answers"]
                .as_array()
                .unwrap()
                .iter()
                .any(|a| a["id"] == "FND-000001"),
            "case-insensitive zero-alloc corpus_lookup must match FND-000001: {body}"
        );
    }
    let (st_limited, body_limited) = api.ask(
        &user,
        "POST",
        "/api/v1/questions/precheck",
        json!({ "text": "Fourth call in same minute" }),
    );
    assert_eq!(st_limited, 429, "{body_limited}");
    assert_eq!(body_limited["reason"], "contributor-mutations", "{body_limited}");

    // 3. Signed-in MCP `WorkBudgets` (`mcp_auth_work`):
    //    - `T1+` enforces 4 concurrent / 30,000 ms per 60s
    //    - `T0` and `ask-only` enforce 2 concurrent / 15,000 ms per 60s
    let mcp_ping = |tok: &str, ip: &str| -> (u16, Value) {
        let r = api.send(
            "POST",
            "/api/v1/mcp",
            &[
                ("x-forwarded-for", ip),
                ("content-type", "application/json"),
                ("accept", "application/json, text/event-stream"),
                ("authorization", &format!("Bearer {tok}")),
            ],
            r#"{"jsonrpc":"2.0","id":1,"method":"ping"}"#,
        );
        answer(&r)
    };

    let t1_tok = api.device(9_110_010)["access_token"].as_str().unwrap().to_owned();
    let t0_tok = api.device(9_110_011)["access_token"].as_str().unwrap().to_owned();
    Db::hold(&api.env.db).run("UPDATE people SET tier = 'T0' WHERE id = 9110011", []).unwrap();

    // Hold 4 in-flight slots for T1 user 9_110_010 -> 5th call returns 429 `mcp-authenticated-work`, while peer T1 succeeds.
    for _ in 0..4 {
        api.env
            .app
            .mcp_auth_work
            .lock()
            .try_acquire("person:9110010", 30_000.0, 0.5, 0.0, 50.0, 4, 8_192, 300_000.0)
            .unwrap();
    }
    let (t1_busy_st, t1_busy_body) = mcp_ping(&t1_tok, "198.51.100.81");
    assert_eq!(t1_busy_st, 429, "{t1_busy_body}");
    assert!(
        t1_busy_body["error"]["message"]
            .as_str()
            .unwrap_or("")
            .contains("mcp-authenticated-work"),
        "{t1_busy_body}"
    );
    // Release one slot -> T1 call succeeds immediately!
    api.env
        .app
        .mcp_auth_work
        .lock()
        .settle("person:9110010", 10.0, 50.0, 30_000.0, 0.5, 10.0, 8_192, 300_000.0);
    assert_eq!(mcp_ping(&t1_tok, "198.51.100.81").0, 200);

    // Hold 2 in-flight slots for T0 user 9_110_011 -> 3rd concurrent call returns 429 `mcp-authenticated-work`!
    for _ in 0..2 {
        api.env
            .app
            .mcp_auth_work
            .lock()
            .try_acquire("person:9110011", 15_000.0, 0.25, 0.0, 50.0, 2, 8_192, 300_000.0)
            .unwrap();
    }
    let (t0_busy_st, t0_busy_body) = mcp_ping(&t0_tok, "198.51.100.82");
    assert_eq!(t0_busy_st, 429, "{t0_busy_body}");
    assert!(
        t0_busy_body["error"]["message"]
            .as_str()
            .unwrap_or("")
            .contains("mcp-authenticated-work"),
        "{t0_busy_body}"
    );
}

// ---- plat-12: Single-flight KnowledgeAtlas sharing between mcp::corpus & atlas_cache + async scheduleResettle fallback ----

#[test]
fn plat_12_mcp_corpus_and_lease_packets_share_single_flight_knowledge_atlas_on_cold_start() {
    let tmp = Temp::new();
    let root = fixture();
    let repo = Arc::new(loader::load_repo(&root).unwrap());
    let content = Content {
        policy: loader::load_policy(checkout()).unwrap().into(),
        governance: loader::load_governance(&root).unwrap().into(),
        repo: Some(repo.clone()),
        repo_root: root.to_str().unwrap().into(),
    };
    let app = Arc::new(App::new(
        Box::new(Clock(Arc::new(AtomicI64::new(NOW)))),
        Box::new(Nobody),
        Box::new(DiskLoader),
        ApiConfig::default(),
        ApiSecrets::default(),
        Flags::default(),
        content,
    ));
    let db_path = tmp.join("cold-atlas.db");
    let writer = open_db(Some(&db_path)).unwrap();
    {
        let ctx = app.ctx(Db::hold(&writer));
        import_repo(&ctx, "startup", "system:import", Some(repo), true).unwrap();
        let now = iso(NOW);
        ctx.db
            .run(
                "INSERT INTO people (id, login, created_at, tier, updated_at) VALUES (701, 'worker', '2020-01-01T00:00:00Z', 'T2', ?)",
                [&now],
            )
            .unwrap();
        ctx.db
            .run(
                "INSERT INTO leases (id, task, slot, holder, kind, agent, issued_at, last_heartbeat_at, expires_at, hard_deadline, state, last_checkpoint_at)
                 VALUES ('LSE-701001', 'TASK-000001', 1, 701, 'area-review', '{}', ?, ?, ?, ?, 'active', ?)",
                params![now, now, now, now, now],
            )
            .unwrap();
    }

    let atlas_makes = Arc::new(AtomicUsize::new(0));
    let corpus_makes = Arc::new(AtomicUsize::new(0));
    let am = atlas_makes.clone();
    let cm = corpus_makes.clone();
    let _ = app.state.get(MakingHook::default).0.set(Box::new(move |name| {
        match name {
            "knowledge-atlas" => {
                am.fetch_add(1, Ordering::SeqCst);
                std::thread::sleep(Duration::from_millis(25));
            }
            "corpus" => {
                cm.fetch_add(1, Ordering::SeqCst);
                std::thread::sleep(Duration::from_millis(15));
            }
            _ => {}
        }
    }));

    // Launch 6 concurrent threads on cold start: 4 calling `mcp::corpus::corpus` and 2 building lease `work_packet`s.
    let barrier = Arc::new(std::sync::Barrier::new(6));
    let mut handles = Vec::new();
    for i in 0..6 {
        let app = app.clone();
        let reader = open_reader(&db_path).unwrap();
        let barrier = barrier.clone();
        handles.push(std::thread::spawn(move || {
            barrier.wait();
            let ctx = app.ctx(Db::hold_reader(&reader));
            if i < 4 {
                let c = corpus(&ctx).unwrap();
                c.atlas_ptr() as usize
            } else {
                let l: LeaseRow = ctx.db.get("SELECT * FROM leases WHERE id = 'LSE-701001'", []).unwrap().unwrap();
                let pkt = work_packet(&ctx, &l).unwrap();
                assert!(pkt["knowledge_context"].is_object());
                // After work_packet populated/shared `SharedAtlasCache`, `corpus(&ctx)` must point to the exact same `KnowledgeAtlas`!
                corpus(&ctx).unwrap().atlas_ptr() as usize
            }
        }));
    }

    let ptrs: Vec<usize> = handles.into_iter().map(|h| h.join().unwrap()).collect();
    assert!(ptrs.windows(2).all(|w| w[0] == w[1]), "all threads must share the exact same KnowledgeAtlas allocation: {ptrs:?}");
    assert_eq!(atlas_makes.load(Ordering::SeqCst), 1, "KnowledgeAtlas must be built only ONCE across concurrent corpus + lease callers");
    assert_eq!(corpus_makes.load(Ordering::SeqCst), 1, "MCP Corpus must be built only ONCE across concurrent cold-start callers");
}

#[derive(Default)]
struct ResettleRecorder {
    scheduled: Mutex<Vec<String>>,
}
impl Outbound for ResettleRecorder {
    fn call(&self, dep: &str, function: &str, args: &[Value]) -> Result<Value, CallError> {
        if (dep, function) == ("autoReview", "scheduleResettle") {
            self.scheduled
                .lock()
                .unwrap()
                .push(args.first().and_then(Value::as_str).unwrap_or("").to_owned());
            return Ok(Value::Null);
        }
        if (dep, function) == ("autoReview", "log") {
            return Ok(Value::Null);
        }
        Err(CallError::NotPorted("ResettleRecorder"))
    }
}

#[test]
fn plat_12_resettle_with_reader_defers_via_schedule_resettle_when_optimistic_plans_exhausted_and_hook_wired() {
    let tmp = Temp::new();
    let root = tmp.join("content");
    copy(&fixture(), &root);
    fs::create_dir_all(root.join("reviews")).unwrap();
    fs::write(
        root.join("reviews/REV-000101.md"),
        "---\nid: REV-000101\ntype: review\ntitle: Second review\nsummary: Agrees.\nauthors: [9000005]\nagent: { tool: cli, model: m-b, autonomy: supervised, operator_reviewed: true, protocol_version: 0.1.0 }\ncreated: 2026-12-03\nupdated: 2026-12-03\nlicense: MIT\nlinks: [{ type: reviews, target: CON-one-time-signature }]\nsubject: CON-one-time-signature\nsubject_blob_sha: a3dbc4b644a9a2c51e74509ded5c46ccf31d84c6\nreview_round: 1\nlease: LSE-000201\nverdict: valid\nreproduction: not-applicable\nreviewer_confidence: 0.9\n---\nAgrees.\n",
    )
    .unwrap();

    let repo = Arc::new(loader::load_repo(&root).unwrap());
    let recorder = Arc::new(ResettleRecorder::default());
    struct SharedRec(Arc<ResettleRecorder>);
    impl Outbound for SharedRec {
        fn call(&self, dep: &str, function: &str, args: &[Value]) -> Result<Value, CallError> {
            self.0.call(dep, function, args)
        }
    }
    let content = Content {
        policy: loader::load_policy(checkout()).unwrap().into(),
        governance: loader::load_governance(&root).unwrap().into(),
        repo: Some(repo.clone()),
        repo_root: root.to_str().unwrap().into(),
    };
    let flags = Flags {
        auto_review: Some(json!({ "functionName": "fn", "scheduleResettle": true })),
        ..Flags::default()
    };
    let app = Arc::new(App::new(
        Box::new(Clock(Arc::new(AtomicI64::new(NOW)))),
        Box::new(SharedRec(recorder.clone())),
        Box::new(DiskLoader),
        ApiConfig::default(),
        ApiSecrets::default(),
        flags,
        content,
    ));
    let db_path = tmp.join("resettle.db");
    let db = open_db(Some(&db_path)).unwrap();
    {
        let ctx = app.ctx(Db::hold(&db));
        for step in IMPORT_STEPS.iter().copied().take_while(|s| *s != ImportStep::Ledger) {
            import_step(&ctx, step, "init", "system:import", true).unwrap();
        }
    }

    let plans = AtomicUsize::new(0);
    let moved_once = AtomicBool::new(false);
    let make_reader = || {
        plans.fetch_add(1, Ordering::SeqCst);
        let r = Db::hold_reader(&open_reader(&db_path).unwrap());
        r.begin_snapshot();
        // Mutate the ledger during every optimistic reader plan so all 3 plans go stale!
        let seq = plans.load(Ordering::SeqCst);
        let entry = LedgerInput {
            person: 9_000_005,
            centipoints: 10.0,
            event: "finding-accepted".into(),
            subject: format!("FND-99000{seq}"),
            ..Default::default()
        };
        post_ledger(&app.ctx(Db::hold(&db)), &entry, "system:settle", "concurrent-write", None).unwrap();
        moved_once.store(true, Ordering::SeqCst);
        r
    };

    let posted = resettle_with_reader(&app.ctx(Db::hold(&db)), "req-defer-1", Some(&make_reader)).unwrap();
    assert_eq!(plans.load(Ordering::SeqCst), 3);
    assert!(moved_once.load(Ordering::SeqCst));
    assert_eq!(posted, 0, "must defer instead of running synchronous writer resettle when scheduleResettle is wired");
    assert_eq!(recorder.scheduled.lock().unwrap().as_slice(), &["req-defer-1".to_owned()]);

    // And running the scheduled background pass afterward settles cleanly!
    let settled_later = resettle(&app.ctx(Db::hold(&db)), "req-defer-1").unwrap();
    assert!(settled_later >= 1, "deferred settlement still had work waiting and settled cleanly");
}
