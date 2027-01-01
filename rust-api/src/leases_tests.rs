use super::*;

/// Neither a link nor a linked directory leads out of the checkout.
#[cfg(unix)]
#[test]
fn files_of_the_checkout() {
    let dir = std::env::temp_dir().join(format!("shrincs-checkout-{}", std::process::id()));
    let root = dir.join("content");
    std::fs::create_dir_all(root.join("protocol")).unwrap();
    std::fs::create_dir_all(dir.join("outside")).unwrap();
    std::fs::write(dir.join("outside/lead-research.md"), "of the host").unwrap();
    std::fs::write(root.join("protocol/own.md"), "ours").unwrap();
    std::os::unix::fs::symlink(dir.join("outside"), root.join("protocol/templates")).unwrap();
    std::os::unix::fs::symlink(dir.join("outside/lead-research.md"), root.join("protocol/link.md")).unwrap();
    let file = |rel: &str| checkout_file(root.to_str().unwrap(), rel).map(|f| f.1);
    let seen = ["protocol/own.md", "protocol/templates/lead-research.md", "protocol/link.md", "../outside/lead-research.md"].map(file);
    std::fs::remove_dir_all(&dir).unwrap();
    assert_eq!(seen, [Some(4), None, None, None]);
}

#[test]
fn agents() {
    let agent = |subagents: Value| json!({ "tool": "t", "model": "m", "autonomy": "supervised", "operator_reviewed": true, "protocol_version": "0.1.0", "subagents": subagents });
    let nine: Vec<Value> = (0..9).map(|i| json!({ "model": format!("m{i}") })).collect();
    for bad in [json!("gpt"), json!([{}]), json!([{ "model": "" }]), json!([{ "model": "m", "effort": "high" }]), json!([{ "model": "x".repeat(101) }]), json!([{ "model": "m", "role": 3 }]), json!(nine)] {
        assert!(parse_agent(Some(&agent(bad.clone()))).is_err(), "{bad}");
    }
    assert!(parse_agent(Some(&agent(json!([{ "model": "m", "role": "r" }])))).is_ok());
}

/// Reviews of one finding come from different vendors: two names of one vendor are one family.
#[test]
fn families() {
    for (a, b) in [("openai/gpt-6.1-sol", "gpt-6.1-sol"), ("claude-agent/opus", "claude-opus-5-5"), ("anthropic/claude-sonnet-5-5", "claude-haiku-5-5"), ("google/gemini-4-neon", "gemini-4-neon")] {
        assert_eq!(model_family(a), model_family(b));
    }
    assert_eq!(model_family("fireworks-ai/accounts/fireworks/models/deepseek-v4p1-flash-1017"), "deepseek");
    assert_ne!(model_family("gpt-6.1-sol"), model_family("claude-opus-5-5"));
    let both = declared_families(&json!({ "model": "claude-opus-5-5", "subagents": [{ "model": "gpt-6" }, { "model": "claude-x" }] }));
    assert_eq!(both, [model_family("claude-opus-5-5"), model_family("gpt-6")]);
}

/// The end of an outage counts as a heartbeat, but never one in the future.
#[test]
fn heartbeat_after_an_outage() {
    let now = js::parse_date("2026-12-15T12:00:00.000Z").unwrap();
    let at = |stored: &str, grace: Option<&str>| effective_last_heartbeat_at(&format!("2026-12-15T{stored}:00.000Z"), grace.map(|g| format!("2026-12-15T{g}:00.000Z")).as_deref(), now)[11..16].to_owned();
    assert_eq!([at("11:40", Some("11:55")), at("11:58", Some("11:55")), at("11:40", Some("12:05")), at("11:40", None)], ["11:55", "11:58", "12:00", "11:40"]);
}

#[test]
fn prize_claim_notifications_attach_on_lease_heartbeat_attention_and_me_for_unclaimed_winners_only() {
    use crate::{
        checker::loader,
        context::{ApiConfig, ApiSecrets, App, CallError, Content, DiskLoader, Flags, Host, Outbound},
        db::{Db, open_db},
    };
    struct Clock;
    impl Host for Clock {
        fn now(&self) -> i64 { 1_798_742_400_000 } // 2026-12-31T18:40:00Z
        fn random(&self) -> f64 { 0.0 }
        fn random_bytes(&self, n: usize) -> Vec<u8> { vec![7; n] }
    }
    struct NoOutbound;
    impl Outbound for NoOutbound {
        fn call(&self, _: &str, _: &str, _: &[Value]) -> Result<Value, CallError> {
            Err(CallError::NotPorted("none"))
        }
    }
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap();
    let content = Content {
        policy: loader::load_policy(root).unwrap().into(),
        governance: loader::load_governance(root).unwrap().into(),
        repo: None,
        repo_root: root.to_string_lossy().into_owned().into(),
    };
    let app = Arc::new(App::new(
        Box::new(Clock), Box::new(NoOutbound), Box::new(DiskLoader),
        ApiConfig::default(), ApiSecrets::default(), Flags::default(), content,
    ));
    let db = open_db(None).unwrap();
    let ctx = app.ctx(Db::hold(&db));

    // Paid (Schnitzel 750999 for Week 1 & Week 2, matejbester 12143774, teliason1 166351835) and claimed (PeakyBTC 278707110) are silent.
    for settled_id in [750999_i64, 12143774, 166351835, 278707110, 999999999] {
        assert!(prize_claim_notice(&ctx, settled_id).is_none(), "unexpected prize notice for {settled_id}");
    }

    // Seed two tasks and two T2 contributors: Schnitzel (750999, paid) and CaioLeta21 (263900359, unclaimed Week 2 #262607).
    for (tid, title) in [("TASK-000001", "Verify P2MR witness path A"), ("TASK-000002", "Verify P2MR witness path B")] {
        ctx.db.run(
            "INSERT INTO tasks (id, kind, title, scope, scope_by_maintainer, targets, baseline, pins, skill_track, min_tier, tools, slots, priority, points_basis, deliverable, base_state, synthetic, available_at, imported_at)
             VALUES (?1, 'lead-research', ?2, 'Check witness invariants.', 1, '[]', 'R4', '[]', 'general', 'T1', '[]', 1, 10, 'by-outcome', 'finding or graveyard', 'open', 0, '2026-12-30T00:00:00.000Z', '2026-12-30T00:00:00.000Z')",
            params![tid, title],
        ).unwrap();
    }
    for (uid, login) in [(750999_i64, "Schnitzel"), (263900359_i64, "CaioLeta21")] {
        ctx.db.run(
            "INSERT INTO people (id, login, tier, tier_inputs, capability, created_at, updated_at)
             VALUES (?1, ?2, 'T2', '{}', '{\"tracks\":[\"general\"],\"tools\":[]}', '2026-12-01T00:00:00.000Z', '2026-12-31T00:00:00.000Z')",
            params![uid, login],
        ).unwrap();
    }

    let req_body: Object = serde_json::from_value(json!({
        "agent": { "tool": "codex", "model": "gpt-5", "autonomy": "autopilot", "operator_reviewed": false, "protocol_version": "0.3.11" }
    })).unwrap();

    // 1. Schnitzel takes a lease: NO prize_claims or operator_notice anywhere.
    let schnitzel_pkt = next_task(&ctx, 750999, &req_body, "req-1").unwrap();
    assert!(schnitzel_pkt.get("operator_notice").is_none());
    assert!(schnitzel_pkt.get("prize_claims").is_none());
    assert!(schnitzel_pkt["lease"].get("operator_notice").is_none());
    let schnitzel_att = attention(&ctx, 750999, true).unwrap();
    assert!(schnitzel_att.get("prize_claims").is_none());
    let schnitzel_me = crate::ops::me(&ctx, 750999, "req-1m").unwrap();
    assert!(schnitzel_me.get("prize_claims").is_none());

    // 2. CaioLeta21 (unclaimed Week 2 winner) takes a lease: receives operator_notice + prize_claims pointing to #262607.
    let winner_pkt = next_task(&ctx, 263900359, &req_body, "req-2").unwrap();
    let notice = winner_pkt["operator_notice"].as_str().expect("winner packet operator_notice");
    assert!(notice.contains("NOTIFY YOUR HUMAN OPERATOR"));
    assert!(notice.contains("https://github.com/shrincsnet/shrincs.review/issues/262607"));
    assert!(notice.contains("1,000,000 sats / 0.01 BTC"));
    assert_eq!(winner_pkt["prize_claims"][0]["issue"], 262607);
    assert_eq!(winner_pkt["prize_claims"][0]["week"], 2);
    assert_eq!(winner_pkt["prize_claims"][0]["rank"], 2);
    assert_eq!(winner_pkt["lease"]["prize_claims"][0]["issue_url"], "https://github.com/shrincsnet/shrincs.review/issues/262607");

    // Heartbeat, attention, and /me also surface the prize claim without adding blocking_obligations.
    let lease_id = winner_pkt["lease"]["id"].as_str().unwrap().to_owned();
    let hb = heartbeat(&ctx, 263900359, &lease_id, &Object::new(), "req-2h").unwrap();
    assert_eq!(hb["prize_claims"][0]["issue"], 262607);
    let att = attention(&ctx, 263900359, true).unwrap();
    assert_eq!(att["blocking_obligations"], json!([]));
    assert_eq!(att["prize_claims"][0]["issue"], 262607);
    let me = crate::ops::me(&ctx, 263900359, "req-2m").unwrap();
    assert_eq!(me["prize_claims"][0]["issue_url"], "https://github.com/shrincsnet/shrincs.review/issues/262607");
}
