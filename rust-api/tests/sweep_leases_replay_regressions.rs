//! Dedicated regression tests for:
//! - Issue #219207: Orphan closed-PR replacement grace (`pr_reconcile.rs`, `internal.rs`, `leases.rs`)
//! - Issue #248248: `/tasks/` URL rejection on `prior-work` reports & verified citation requirement on
//!   `already-reported` Class-7 demotion and `already-reported-unlinked` retirement (`ops_community.rs`, `leases.rs`, `tasks.rs`)
//! - Issue #238665: Off-writer SQLite `idempotency` replay on `POST /api/v1/leases/next` avoiding `503` load-shedding (`server.rs`, `mutation_boundary.rs`)
//! - Cross-partition seam for Issue #222637: `task_follow_up_max: 0` on `GET /internal/leases/verify` for terminal follow-up tasks (`leases.rs`, `ops.rs`)

mod common;

use common::{Env, NOW, Temp, checkout, fixture};
use rusqlite::params;
use serde_json::{Value, json};
use shrincs_api::{
    auth::{SessionOptions, create_session},
    checker::{
        loader,
        model::{FindingBundle, RecordFile},
    },
    context::{ApiConfig, ApiSecrets, App, CallError, Content, Ctx, DiskLoader, Flags, Outbound},
    db::{Db, DbOptions, open_db_with, open_reader},
    http_client::Stop,
    leases::{
        MAX_CLOSED_PR_REPLACEMENTS, claim_task, in_no_progress_grace, lease_row, link_submission, next_task,
        post_note, release, settle_lease,
    },
    ops::{handle_event, verify_lease},
    ops_community::report,
    pr_reconcile::{CheckedAt, reconcile_prs},
    server::{HttpListener, Server},
    tasks::{import_repo, settle_answered, task_row},
    turns::Class,
    util::{Category, Error, HOUR, MIN, Object, iso},
};
use std::{
    collections::HashMap,
    sync::{Arc, atomic::Ordering},
    time::Duration,
};
use tokio::net::TcpListener;

const PROFILE: &str = r#"{"tracks":["cryptography","engineering","formal-methods","general"],"tools":["python","lean"]}"#;

fn obj(v: Value) -> Object {
    v.as_object().expect("JSON object").clone()
}

fn agent(model: &str) -> Value {
    json!({
        "tool": "test-agent",
        "model": model,
        "autonomy": "supervised",
        "operator_reviewed": true,
        "protocol_version": "0.3.12"
    })
}

fn seed_person(ctx: &Ctx, id: i64, login: &str, tier: &str) {
    let at = iso(ctx.now());
    ctx.db
        .run(
            "INSERT INTO people (id, login, created_at, tier, tier_inputs, capability, updated_at)
             VALUES (?, ?, '2020-01-01T00:00:00.000Z', ?, '{}', ?, ?)",
            params![id, login, tier, PROFILE, at],
        )
        .unwrap();
}

fn seed_lead_task(ctx: &Ctx, id: &str, title: &str, priority: f64) {
    let at = iso(ctx.now());
    ctx.db
        .run(
            "INSERT INTO tasks (id, kind, title, scope, scope_by_maintainer, targets, baseline, pins,
                skill_track, min_tier, tools, slots, badge_slots, priority, points_basis, deliverable,
                base_state, synthetic, available_at, imported_at)
             VALUES (?, 'lead-research', ?, 'Check conformance invariant', 1, '[\"SPC-test\"]', 'R0', '[]',
                'general', 'T1', '[]', 1, 0, ?, '100', 'finding or graveyard',
                'open', 0, ?, ?)",
            params![id, title, priority, at, at],
        )
        .unwrap();
}

fn make_record(path: &str, id: &str, extra: Value) -> Arc<RecordFile> {
    let mut m = extra.as_object().cloned().unwrap_or_default();
    m.insert("id".into(), id.into());
    Arc::new(RecordFile {
        path: path.into(),
        data: Value::Object(m).into(),
        body: "Record body.".into(),
    })
}

// ---- Issue #219207: Orphan closed-PR grace & reopen silence refresh ----

struct StaticPullReader {
    pulls: HashMap<i64, Value>,
}

impl Outbound for StaticPullReader {
    fn call(&self, dep: &str, func: &str, args: &[Value]) -> Result<Value, CallError> {
        assert_eq!(dep, "pullReader");
        match func {
            "openPullNumbers" => Ok(json!([])),
            "pull" => {
                let pr = args.first().and_then(Value::as_i64).unwrap();
                Ok(self.pulls.get(&pr).cloned().unwrap_or(Value::Null))
            }
            _ => Err(CallError::NotPorted("test")),
        }
    }
}

#[test]
fn issue_219207_orphan_closed_pr_at_lease_cap_grants_replacement_grace_and_404_stays_denied() {
    let reader = StaticPullReader {
        pulls: HashMap::from([
            // PR 218897, 219018, 219019: real closed-unmerged PRs on GitHub whose pr.opened was missed (orphan submissions).
            (218897, json!({ "state": "closed", "merged": false, "author_id": 21901 })),
            (219018, json!({ "state": "closed", "merged": false, "author_id": 21901 })),
            (219019, json!({ "state": "closed", "merged": false, "author_id": 21901 })),
            // PR 999404: absent -> 404 bogus orphan submission (`None`).
        ]),
    };
    let env = Env::with(&fixture(), Box::new(reader));
    let ctx = env.app.ctx(Db::hold(&env.db));
    let holder = 21901_i64;
    // T1 contributor: concurrent active lease limit is 1 (`policy/tiers.yaml`).
    seed_person(&ctx, holder, "contributor-219207", "T1");
    seed_lead_task(&ctx, "TASK-990384", "Question: target A", 70.0);
    seed_lead_task(&ctx, "TASK-990385", "Question: target B", 70.0);
    seed_lead_task(&ctx, "TASK-990386", "Question: target C", 70.0);

    // Claim TASK-990384 and reserve FND-294770 under it.
    let pkt1 = claim_task(&ctx, holder, &obj(json!({ "task_id": "TASK-990384", "agent": agent("claude-fable-5-2") })), "c-1").unwrap();
    let lse1 = pkt1["lease"]["id"].as_str().unwrap().to_owned();
    ctx.db
        .run(
            "INSERT INTO lease_ids (id, lease, prefix, person, at, preallocated) VALUES ('FND-294770', ?, 'FND', ?, ?, 1)",
            params![lse1, holder, ctx.now_iso()],
        )
        .unwrap();

    // Link orphan PR #218897 as closing -> LSE-1 becomes `fulfilled`, freeing the holder's 1 active lease slot.
    let row1 = lease_row(&ctx, &lse1).unwrap().unwrap();
    let sub1 = link_submission(
        &ctx,
        &format!("u{holder}"),
        &row1,
        &obj(json!({ "pr": 218897, "closing": true, "finding_id": "FND-294770" })),
        "sub-218897",
    )
    .unwrap();
    assert_eq!(sub1["state"], "fulfilled");

    // Holder fills their concurrent active lease limit while LSE-1 is fulfilled, so `has_active_lease_room` is false.
    let p_row = shrincs_api::people::person_row(&ctx, holder).unwrap().unwrap();
    let cap = shrincs_api::people::limits(&ctx, &p_row, None).unwrap().leases as usize;
    assert!(cap >= 1);
    for idx in 0..cap {
        let tid = format!("TASK-99039{}", idx + 2);
        seed_lead_task(&ctx, &tid, &format!("Question: cap filler {idx}"), 70.0);
        let filler_lse = format!("LSE-cap-{idx}");
        let now_s = ctx.now_iso();
        let future_s = iso(ctx.now() + 8 * HOUR);
        ctx.db
            .run(
                "INSERT INTO leases (id, task, slot, holder, kind, agent, issued_at, last_heartbeat_at, expires_at, hard_deadline, state, last_checkpoint_at)
                 VALUES (?, ?, 1, ?, 'lead-research', '{}', ?, ?, ?, ?, 'active', ?)",
                params![filler_lse, tid, holder, now_s, now_s, future_s, future_s, now_s],
            )
            .unwrap();
    }

    // Advance clock past `SETTLE` (3 min) so `pr_reconcile` reconciles closed orphan PR #218897.
    env.clock.fetch_add(4 * MIN, Ordering::SeqCst);
    let mut checked = CheckedAt::new();
    let rec1 = reconcile_prs(&ctx, &mut checked, &|| false, &|_| {}).unwrap();
    assert!(rec1.closed.contains(&218897), "expected 218897 in {:?}", rec1.closed);

    // Because holder is at their active lease cap, LSE-1 cannot reopen to `active` and transitions to `released` (`no-progress`),
    // AND must carry `closed_pr_unmerged: true` so the 60-minute replacement-PR grace window applies!
    let released = lease_row(&ctx, &lse1).unwrap().unwrap();
    assert_eq!(released.state, "released");
    assert_eq!(released.release_reason.as_deref(), Some("no-progress"));

    // 16 minutes after original PR close: both `in_no_progress_grace`, `verify_lease` (`shrincs-gate`), and `link_submission` succeed!
    env.clock.fetch_add(16 * MIN, Ordering::SeqCst);
    assert!(in_no_progress_grace(&ctx, &released, ctx.now()).unwrap());
    let verified = verify_lease(&ctx, Some(&lse1), Some(&holder.to_string()), Some("FND-294770")).unwrap();
    assert_eq!(verified["valid"], true, "{verified}");
    assert_eq!(verified["in_grace"], true, "{verified}");

    // Replacement PR #219018 links and re-fulfills LSE-1!
    let rep1 = link_submission(
        &ctx,
        &format!("u{holder}"),
        &released,
        &obj(json!({ "pr": 219018, "closing": true, "finding_id": "FND-294770" })),
        "sub-219018",
    )
    .unwrap();
    assert_eq!(rep1["state"], "fulfilled");

    // 2nd orphan closed-unmerged PR (#219018) still gets grace (`count == 2 == MAX_CLOSED_PR_REPLACEMENTS`),
    // while a 3rd (#219019) exceeds `MAX_CLOSED_PR_REPLACEMENTS` and gets no grace.
    assert_eq!(MAX_CLOSED_PR_REPLACEMENTS, 2);
    env.clock.fetch_add(4 * MIN, Ordering::SeqCst);
    reconcile_prs(&ctx, &mut checked, &|| false, &|_| {}).unwrap();
    let released2 = lease_row(&ctx, &lse1).unwrap().unwrap();
    assert!(in_no_progress_grace(&ctx, &released2, ctx.now()).unwrap());
    link_submission(
        &ctx,
        &format!("u{holder}"),
        &released2,
        &obj(json!({ "pr": 219019, "closing": true, "finding_id": "FND-294770" })),
        "sub-219019",
    )
    .unwrap();

    env.clock.fetch_add(4 * MIN, Ordering::SeqCst);
    reconcile_prs(&ctx, &mut checked, &|| false, &|_| {}).unwrap();
    let released3 = lease_row(&ctx, &lse1).unwrap().unwrap();
    assert!(!in_no_progress_grace(&ctx, &released3, ctx.now()).unwrap(), "3rd closed orphan PR must exceed replacement cap");

    // Meanwhile, a 404 nonexistent orphan PR (#999404) still releases as `invalid-submission` with ZERO grace.
    let holder2 = 21902_i64;
    seed_person(&ctx, holder2, "contributor-404", "T1");
    let pkt3 = claim_task(&ctx, holder2, &obj(json!({ "task_id": "TASK-990386", "agent": agent("claude-fable-5-2") })), "c-3").unwrap();
    let lse3 = pkt3["lease"]["id"].as_str().unwrap().to_owned();
    let row3 = lease_row(&ctx, &lse3).unwrap().unwrap();
    link_submission(&ctx, &format!("u{holder2}"), &row3, &obj(json!({ "pr": 999404, "closing": true })), "sub-404").unwrap();
    env.clock.fetch_add(4 * MIN, Ordering::SeqCst);
    reconcile_prs(&ctx, &mut checked, &|| false, &|_| {}).unwrap();
    let bogus = lease_row(&ctx, &lse3).unwrap().unwrap();
    assert_eq!(bogus.state, "released");
    assert_eq!(bogus.release_reason.as_deref(), Some("invalid-submission"));
    assert!(!in_no_progress_grace(&ctx, &bogus, ctx.now()).unwrap());
    let v_bogus = verify_lease(&ctx, Some(&lse3), Some(&holder2.to_string()), None).unwrap();
    assert_eq!(v_bogus["valid"], false);
}

#[test]
fn issue_219207_orphan_reopen_refreshes_stale_silence_expiry_and_webhook_no_progress_grants_grace() {
    let reader = StaticPullReader {
        pulls: HashMap::from([(219100, json!({ "state": "closed", "merged": false, "author_id": 21910 }))]),
    };
    let env = Env::with(&fixture(), Box::new(reader));
    let ctx = env.app.ctx(Db::hold(&env.db));
    let holder = 21910_i64;
    seed_person(&ctx, holder, "contributor-reopen", "T2");
    seed_lead_task(&ctx, "TASK-990390", "Question: reopen silence refresh", 70.0);
    seed_lead_task(&ctx, "TASK-990391", "Question: explicit no-progress close", 70.0);

    // 1. Lease fulfilled, then sits past its initial `expires_at` (while `hard_deadline` is still hours away)
    //    because fulfilled leases do not send heartbeats. Reopening on orphan PR close must refresh `expires_at`
    //    so `settle_lease` does not immediately expire it!
    let pkt = claim_task(&ctx, holder, &obj(json!({ "task_id": "TASK-990390", "agent": agent("claude-fable-5-2") })), "c-reopen").unwrap();
    let lse_id = pkt["lease"]["id"].as_str().unwrap().to_owned();
    let row = lease_row(&ctx, &lse_id).unwrap().unwrap();
    link_submission(&ctx, &format!("u{holder}"), &row, &obj(json!({ "pr": 219100, "closing": true })), "sub-219100").unwrap();

    // Advance 2 hours (past initial silence `expires_at`, well before `hard_deadline`).
    env.clock.fetch_add(2 * HOUR, Ordering::SeqCst);
    let mut checked = CheckedAt::new();
    reconcile_prs(&ctx, &mut checked, &|| false, &|_| {}).unwrap();
    settle_lease(&ctx, &lse_id, ctx.now(), None).unwrap();
    let reopened = lease_row(&ctx, &lse_id).unwrap().unwrap();
    assert_eq!(reopened.state, "active", "reopened lease must stay active with refreshed silence expiry");
    assert!(reopened.expires_at > ctx.now_iso());

    // 2. Explicit `pr.closed` webhook carrying `lease_release: "no-progress"` also marks `closed_pr_unmerged: true`.
    let pkt2 = claim_task(&ctx, holder, &obj(json!({ "task_id": "TASK-990391", "agent": agent("claude-fable-5-2") })), "c-wh").unwrap();
    let lse2_id = pkt2["lease"]["id"].as_str().unwrap().to_owned();
    let row2 = lease_row(&ctx, &lse2_id).unwrap().unwrap();
    link_submission(&ctx, &format!("u{holder}"), &row2, &obj(json!({ "pr": 219101, "closing": true })), "sub-219101").unwrap();
    handle_event(
        &ctx,
        &obj(json!({
            "type": "pr.closed",
            "pr": 219101,
            "lease": lse2_id,
            "lease_release": "no-progress",
            "reason": "gate-failed"
        })),
        "ev-close-219101",
    )
    .unwrap();
    let rel2 = lease_row(&ctx, &lse2_id).unwrap().unwrap();
    assert_eq!(rel2.state, "released");
    assert!(in_no_progress_grace(&ctx, &rel2, ctx.now()).unwrap());
}

// ---- Issue #248248: `/tasks/` prior-work URL rejection & verified citation requirement ----

#[test]
fn issue_248248_prior_work_rejects_task_urls_and_uncited_already_reported_neither_demotes_nor_retires() {
    let env = Env::new();
    // Inject existing valid (`GRV-100001`, `COV-100001`) and withdrawn/deprecated (`FND-999888`, `GRV-999888`) records into `ctx.repo`.
    {
        let mut content = env.app.content.write();
        let mut repo = loader::load_repo(&fixture()).unwrap();
        repo.graveyard.push(make_record("graveyard/GRV-100001.md", "GRV-100001", json!({ "type": "graveyard", "title": "Valid null result" })));
        repo.graveyard.push(make_record(
            "graveyard/GRV-999888.md",
            "GRV-999888",
            json!({ "type": "graveyard", "title": "Deprecated null result", "status": "deprecated" }),
        ));
        repo.coverage.push(make_record("coverage/COV-100001.md", "COV-100001", json!({ "type": "coverage", "task": "TASK-000001", "lease": "LSE-000001" })));
        repo.findings.push(FindingBundle {
            dir: "findings/FND-999888".into(),
            finding: make_record("findings/FND-999888/finding.md", "FND-999888", json!({ "type": "finding", "title": "Withdrawn" })),
            reviews: vec![],
            decisions: vec![],
            withdrawal: Some(make_record("findings/FND-999888/withdrawal.md", "WTH-999888", json!({}))),
            evidence: vec![],
        });
        content.repo = Some(Arc::new(repo));
    }

    let ctx = env.app.ctx(Db::hold(&env.db));
    ctx.db.run("DELETE FROM tasks", []).unwrap();
    for (id, login) in [(24801, "u1"), (24802, "u2"), (24803, "u3"), (24804, "u4"), (24805, "u5"), (24806, "u6")] {
        seed_person(&ctx, id, login, "T2");
    }

    // 1. `/tasks/` URLs on `POST /api/v1/reports/prior-work` must be rejected with HTTP 400 (`InvalidInput` / `invalid_url`),
    //    while `content-concern` on `/tasks/` and `prior-work` on `/findings/`, `/graveyard/`, `/pull/`, or external URLs succeed.
    for bad_url in [
        "https://shrincs.review/tasks/TASK-1003523",
        "https://shrincs.review/tasks/TASK-1003523.md",
        "https://www.shrincs.review/tasks/",
        "https://github.com/shrincsnet/shrincs.review/blob/main/tasks/TASK-1003523.md",
        "https://github.com/shrincsnet/shrincs.review/tree/main/tasks/TASK-1003523.md",
        "https://raw.githubusercontent.com/shrincsnet/shrincs.review/main/tasks/TASK-1003523.md",
        "https://shrincs.review/%74asks/TASK-1003523",
    ] {
        let err = report(
            &ctx,
            24801,
            "prior-work",
            &obj(json!({ "lease_id": "LSE-401089", "url": bad_url, "note": "self-ref" })),
            "req-bad-url",
        )
        .unwrap_err();
        match err {
            Error::Api(e) => {
                assert_eq!(e.category, Category::InvalidInput, "bad_url={bad_url}");
                assert!(e.reason.as_deref().unwrap_or("").contains("invalid_url"), "bad_url={bad_url}, reason={:?}", e.reason);
            }
            other => panic!("expected 400 InvalidInput for {bad_url}, got {other:?}"),
        }
    }

    // `content-concern` on a `/tasks/` URL remains allowed.
    let cc = report(
        &ctx,
        24801,
        "content-concern",
        &obj(json!({ "object_id": "TASK-1003523", "url": "https://shrincs.review/tasks/TASK-1003523", "reason": "prompt injection" })),
        "req-cc-ok",
    )
    .unwrap();
    assert_eq!(cc["state"], "open");

    // 2. Uncited `already-reported` releases (empty, free-text without a real record ID, or citing nonexistent/withdrawn/deprecated IDs)
    //    remain accepted (`200 OK`), yet do NOT demote a high-priority task to Class 7 and do NOT retire the task!
    seed_lead_task(&ctx, "TASK-248100", "High-priority question targeted by uncited spam", 95.0);
    seed_lead_task(&ctx, "TASK-248200", "Lower-priority fresh question", 55.0);

    // Three independent accounts claim TASK-248100 and release as `already-reported` WITHOUT valid citations:
    // - 24801: completely empty release
    let l1 = claim_task(&ctx, 24801, &obj(json!({ "task_id": "TASK-248100", "agent": agent("claude-opus-4-6") })), "c-u1").unwrap()["lease"]["id"]
        .as_str()
        .unwrap()
        .to_owned();
    let r1 = release(&ctx, 24801, &l1, &obj(json!({ "reason": "already-reported" })), "rel-u1").unwrap();
    assert!(r1.get("task_retired").is_none());

    // - 24802: note cites nonexistent FND-77777777 and withdrawn FND-999888
    let l2 = claim_task(&ctx, 24802, &obj(json!({ "task_id": "TASK-248100", "agent": agent("gpt-5") })), "c-u2").unwrap()["lease"]["id"]
        .as_str()
        .unwrap()
        .to_owned();
    post_note(&ctx, 24802, &l2, &obj(json!({ "type": "outcome", "content": "Duplicate of FND-77777777 and FND-999888" })), "note-u2").unwrap();
    let r2 = release(&ctx, 24802, &l2, &obj(json!({ "reason": "already-reported" })), "rel-u2").unwrap();
    assert!(r2.get("task_retired").is_none());

    // - 24803: note cites deprecated GRV-999888
    let l3 = claim_task(&ctx, 24803, &obj(json!({ "task_id": "TASK-248100", "agent": agent("gemini-2.5-pro") })), "c-u3").unwrap()["lease"]["id"]
        .as_str()
        .unwrap()
        .to_owned();
    let r3 = release(
        &ctx,
        24803,
        &l3,
        &obj(json!({ "reason": "already-reported", "note": "Already covered in GRV-999888" })),
        "rel-u3",
    )
    .unwrap();
    assert!(r3.get("task_retired").is_none(), "3 uncited/invalid releases must NOT retire TASK-248100");
    assert_eq!(task_row(&ctx, "TASK-248100").unwrap().unwrap().base_state, "open");

    // Next contributor (24804) calling `next_task` MUST still receive priority-95 `TASK-248100` ahead of priority-55 `TASK-248200`
    // because none of the 3 uncited releases demoted `TASK-248100` to Class 7!
    let next_for_u4 = next_task(&ctx, 24804, &obj(json!({ "agent": agent("claude-opus-4-6") })), "next-u4").unwrap();
    assert_eq!(next_for_u4["task"]["id"], "TASK-248100", "uncited already-reported must NOT demote priority-95 task to Class 7");
    let l4 = next_for_u4["lease"]["id"].as_str().unwrap().to_owned();

    // Passing a nonexistent or withdrawn ID in explicit `prior_record_ids` is rejected with 400 InvalidInput.
    for bad_id in ["FND-77777777", "FND-999888", "GRV-999888", "TASK-248100"] {
        let bad = release(
            &ctx,
            24804,
            &l4,
            &obj(json!({ "reason": "already-reported", "prior_record_ids": [bad_id] })),
            "rel-bad-prior-id",
        )
        .unwrap_err();
        assert!(matches!(bad, Error::Api(ref e) if e.category == Category::InvalidInput), "bad_id={bad_id}: {bad:?}");
    }

    // 3. Now 3 independent contributors release `TASK-248100` WITH verified citations:
    // - 24804 passes explicit `prior_record_ids: ["FND-000001"]` -> demotes TASK-248100 to Class 7!
    release(
        &ctx,
        24804,
        &l4,
        &obj(json!({ "reason": "already-reported", "prior_record_ids": ["FND-000001"] })),
        "rel-u4-cited",
    )
    .unwrap();

    // Verify Class-7 demotion now takes effect for contributor 24805: `next_task` offers priority-55 `TASK-248200` first!
    let next_for_u5 = next_task(&ctx, 24805, &obj(json!({ "agent": agent("gpt-5") })), "next-u5").unwrap();
    assert_eq!(next_for_u5["task"]["id"], "TASK-248200", "verified cited release must demote TASK-248100 behind fresh TASK-248200");
    release(&ctx, 24805, next_for_u5["lease"]["id"].as_str().unwrap(), &obj(json!({ "reason": "other", "note": "skipping" })), "rel-u5-other").unwrap();

    // - 24805 claims TASK-248100 and cites existing `GRV-100001` in outcome note (2nd cited reporter -> not yet retired, threshold is 3).
    let l5 = claim_task(&ctx, 24805, &obj(json!({ "task_id": "TASK-248100", "agent": agent("gpt-5") })), "c-u5").unwrap()["lease"]["id"]
        .as_str()
        .unwrap()
        .to_owned();
    let r5 = release(
        &ctx,
        24805,
        &l5,
        &obj(json!({ "reason": "already-reported", "note": "Hit prior-work daily limit; answered by GRV-100001" })),
        "rel-u5-cited",
    )
    .unwrap();
    assert!(r5.get("task_retired").is_none());
    assert_eq!(task_row(&ctx, "TASK-248100").unwrap().unwrap().base_state, "open");

    // - 24806 claims TASK-248100 and cites existing `COV-100001` -> 3rd independent verified reporter permanently retires TASK-248100!
    let l6 = claim_task(&ctx, 24806, &obj(json!({ "task_id": "TASK-248100", "agent": agent("gemini-2.5-pro") })), "c-u6").unwrap()["lease"]["id"]
        .as_str()
        .unwrap()
        .to_owned();
    let r6 = release(
        &ctx,
        24806,
        &l6,
        &obj(json!({ "reason": "already-reported", "prior_record_ids": ["COV-100001"] })),
        "rel-u6-cited",
    )
    .unwrap();
    assert_eq!(r6["task_retired"], json!(true));
    assert_eq!(task_row(&ctx, "TASK-248100").unwrap().unwrap().base_state, "done");
    assert_eq!(settle_answered(&ctx, "TASK-248100", "recheck", "system:dispatcher", None).unwrap(), None);
}

// ---- Issue #238665: Off-writer idempotent `POST /api/v1/leases/next` replay under `Class::Assign` saturation ----

#[tokio::test(flavor = "multi_thread", worker_threads = 4)]
async fn issue_238665_idempotent_leases_next_replay_bypasses_assign_queue_saturation_without_503() {
    let tmp = Temp::new();
    let db_path = tmp.join("api-238665.sqlite");
    let writer = open_db_with(Some(&db_path), DbOptions::default()).unwrap();

    let root = fixture();
    let repo = Arc::new(loader::load_repo(&root).unwrap());
    let content = Content {
        policy: loader::load_policy(checkout()).unwrap().into(),
        governance: loader::load_governance(&root).unwrap().into(),
        repo: Some(repo.clone()),
        repo_root: root.to_str().unwrap().into(),
    };
    let clock = Arc::new(std::sync::atomic::AtomicI64::new(NOW));
    let app = Arc::new(App::new(
        Box::new(common::Clock(clock.clone())),
        Box::new(common::Nobody),
        Box::new(DiskLoader),
        ApiConfig::default(),
        ApiSecrets {
            internal_hmac_key: "hmac".into(),
            address_hash_key: "addr".into(),
            bot_request_key: "bot".into(),
            ..ApiSecrets::default()
        },
        Flags::default(),
        content,
    ));

    let token_alice: String;
    let token_bob: String;
    {
        let ctx = app.ctx(Db::hold(&writer));
        import_repo(&ctx, "startup", "system:import", Some(repo), true).unwrap();
        seed_person(&ctx, 15646612, "arjun7965", "T2");
        seed_person(&ctx, 15646613, "other-caller", "T2");
        seed_lead_task(&ctx, "TASK-996992", "Question: idempotent replay target 1", 80.0);
        seed_lead_task(&ctx, "TASK-996993", "Question: idempotent replay target 2", 75.0);
        token_alice = create_session(&ctx, 15646612, "contributor", "cli", SessionOptions::default())
            .unwrap()
            .access_token;
        token_bob = create_session(&ctx, 15646613, "contributor", "cli", SessionOptions::default())
            .unwrap()
            .access_token;
    }

    let readers = vec![open_reader(&db_path).unwrap(), open_reader(&db_path).unwrap()];
    let doors = vec![open_reader(&db_path).unwrap(), open_reader(&db_path).unwrap()];
    let health = open_reader(&db_path).unwrap();
    let stop = Stop::default();
    // With `connections = 8`, `Class::Assign` bound is `(8 * 1 / 8).max(1) == 1`.
    let server = Arc::new(Server::new(app.clone(), writer.clone(), readers, doors, health, stop.clone(), 8));
    let tcp = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let listener = HttpListener::start(tcp, server.clone(), 32, Duration::from_secs(30)).unwrap();
    let base_url = format!("http://{}", listener.addr);
    let client = reqwest::Client::builder().no_proxy().build().unwrap();

    let idem_key = "lease-next-after-996886-20261229T1818Z";
    let req_body = json!({ "agent": agent("gpt-6-luna") });

    let post_json = |path: &str, token: &str, key: &str, xff: &str, body: &Value| {
        client
            .post(format!("{base_url}{path}"))
            .header("authorization", format!("Bearer {token}"))
            .header("idempotency-key", key)
            .header("x-forwarded-for", xff)
            .header("content-type", "application/json")
            .body(body.to_string())
            .send()
    };

    // 1. Initial `POST /api/v1/leases/next` commits to SQLite `idempotency` and leaves in-memory `Claims`.
    let first_res = post_json("/api/v1/leases/next", &token_alice, idem_key, "10.0.0.1", &req_body).await.unwrap();
    assert_eq!(first_res.status().as_u16(), 200);
    assert!(first_res.headers().get("idempotent-replayed").is_none());
    let first_json: Value = serde_json::from_slice(&first_res.bytes().await.unwrap()).unwrap();
    let assigned_lease_id = first_json["lease"]["id"].as_str().unwrap().to_owned();

    // 2. Saturate `Class::Assign` completely so any request entering `self.write(Class::Assign)` is immediately shed with 503!
    let held_assign = server.turns.admit(Class::Assign).expect("take sole Class::Assign slot");
    assert!(server.turns.admit(Class::Assign).is_none(), "Class::Assign must be saturated");

    // Sanity check: a brand-new `Idempotency-Key` from Alice is shed with HTTP 503 while `Class::Assign` is full.
    let fresh_shed = post_json("/api/v1/leases/next", &token_alice, "fresh-uncommitted-key-0001", "10.0.0.2", &req_body)
        .await
        .unwrap();
    assert_eq!(fresh_shed.status().as_u16(), 503, "uncommitted new key must hit Class::Assign admission limit");

    // 3. Idempotent replay with `idem_key` while `Class::Assign` is saturated MUST return 200 OK immediately from `doors`!
    let replay_res = post_json("/api/v1/leases/next", &token_alice, idem_key, "10.0.0.3", &req_body).await.unwrap();
    assert_eq!(replay_res.status().as_u16(), 200, "committed idempotent replay must NEVER shed 503");
    assert_eq!(replay_res.headers().get("idempotent-replayed").and_then(|v| v.to_str().ok()), Some("true"));
    assert!(replay_res.headers().get("x-request-id").is_some());
    let replay_json: Value = serde_json::from_slice(&replay_res.bytes().await.unwrap()).unwrap();
    assert_eq!(replay_json["lease"]["id"], assigned_lease_id);
    assert_eq!(replay_json["task"]["id"], first_json["task"]["id"]);

    // 4. Same actor + same `idem_key` with mismatched payload or different route MUST return 409 IdempotencyConflict!
    let conflict_body_res = post_json(
        "/api/v1/leases/next",
        &token_alice,
        idem_key,
        "10.0.0.4",
        &json!({ "agent": agent("different-model") }),
    )
    .await
    .unwrap();
    assert_eq!(conflict_body_res.status().as_u16(), 409);

    let conflict_route_res = post_json("/api/v1/leases/claim", &token_alice, idem_key, "10.0.0.5", &req_body)
        .await
        .unwrap();
    assert_eq!(conflict_route_res.status().as_u16(), 409);

    // 5. Different actor (`token_bob`) sending the exact same `idem_key` and body MUST NOT read Alice's stored lease
    //    (hits `Class::Assign` saturation 503 while full, and gets Bob's own distinct lease once unsaturated).
    let bob_while_full = post_json("/api/v1/leases/next", &token_bob, idem_key, "10.0.0.6", &req_body).await.unwrap();
    assert_eq!(bob_while_full.status().as_u16(), 503);

    drop(held_assign);
    let bob_ok = post_json("/api/v1/leases/next", &token_bob, idem_key, "10.0.0.7", &req_body).await.unwrap();
    assert_eq!(bob_ok.status().as_u16(), 200);
    let bob_json: Value = serde_json::from_slice(&bob_ok.bytes().await.unwrap()).unwrap();
    assert_ne!(bob_json["lease"]["id"], assigned_lease_id);

    stop.stop();
}

// ---- Cross-partition seam for Issue #222637: `task_follow_up_max: 0` in `verify_lease` ----

#[test]
fn issue_222637_verify_lease_exposes_task_follow_up_max_zero_only_for_terminal_follow_up_tasks() {
    let env = Env::new();
    let ctx = env.app.ctx(Db::hold(&env.db));
    let holder = 222637_i64;
    seed_person(&ctx, holder, "contributor-222637", "T2");
    let now = ctx.now_iso();

    // 1. Terminal `LEAD-auto-*` task (`follow_up_depth = 1, max_follow_up_depth = 1, follow_up_max = NULL`):
    //    `follow_up_contract` is terminal (`allowed_max == 0`), so `verify_lease` MUST include `"task_follow_up_max": 0`.
    ctx.db
        .run(
            "INSERT INTO tasks (id, kind, title, scope, scope_by_maintainer, targets, baseline, pins,
                skill_track, min_tier, tools, slots, badge_slots, priority, points_basis, deliverable,
                base_state, synthetic, subject, subject_round, available_at, imported_at,
                follow_up_depth, max_follow_up_depth, follow_up_min, follow_up_max)
             VALUES ('TASK-958726', 'lead-research', 'Follow-up: LEAD-auto-GRV-189000-1', 'Terminal follow-up', 1,
                '[\"COD-test\"]', 'R0', '[]', 'general', 'T1', '[]', 1, 0, 50, 'by-outcome', 'finding or graveyard',
                'open', 1, 'LEAD-auto-GRV-189000-1', 1, ?1, ?1, 1, 1, 0, NULL)",
            [&now],
        )
        .unwrap();
    let pkt_term = claim_task(&ctx, holder, &obj(json!({ "task_id": "TASK-958726", "agent": agent("claude-fable-5-2") })), "c-term").unwrap();
    assert_eq!(pkt_term["task"]["follow_up_contract"]["terminal"], json!(true));
    assert_eq!(pkt_term["task"]["follow_up_contract"]["allowed_max"], json!(0));
    let lse_term = pkt_term["lease"]["id"].as_str().unwrap();
    let v_term = verify_lease(&ctx, Some(lse_term), Some(&holder.to_string()), None).unwrap();
    assert_eq!(v_term["valid"], json!(true));
    assert_eq!(v_term["task_follow_up_max"], json!(0), "terminal LEAD-auto task must serialize task_follow_up_max: 0: {v_term}");

    // 2. Explicit `follow_up_max = 0` SQLite task also serializes `"task_follow_up_max": 0`.
    ctx.db
        .run(
            "INSERT INTO tasks (id, kind, title, scope, scope_by_maintainer, targets, baseline, pins,
                skill_track, min_tier, tools, slots, badge_slots, priority, points_basis, deliverable,
                base_state, synthetic, available_at, imported_at, follow_up_depth, max_follow_up_depth, follow_up_max)
             VALUES ('TASK-958727', 'lead-research', 'Explicit zero cap', 'No follow-ups', 1,
                '[\"COD-test\"]', 'R0', '[]', 'general', 'T1', '[]', 1, 0, 50, '100', 'finding or graveyard',
                'open', 0, ?1, ?1, 0, NULL, 0)",
            [&now],
        )
        .unwrap();
    let pkt_zero = claim_task(&ctx, holder, &obj(json!({ "task_id": "TASK-958727", "agent": agent("claude-fable-5-2") })), "c-zero").unwrap();
    let lse_zero = pkt_zero["lease"]["id"].as_str().unwrap();
    let v_zero = verify_lease(&ctx, Some(lse_zero), Some(&holder.to_string()), None).unwrap();
    assert_eq!(v_zero["task_follow_up_max"], json!(0));

    // 3. Non-terminal tasks (normal tasks and depth-0 tasks with `max_follow_up_depth = 1`) MUST OMIT `task_follow_up_max`!
    ctx.db
        .run(
            "INSERT INTO tasks (id, kind, title, scope, scope_by_maintainer, targets, baseline, pins,
                skill_track, min_tier, tools, slots, badge_slots, priority, points_basis, deliverable,
                base_state, synthetic, available_at, imported_at, follow_up_depth, max_follow_up_depth, follow_up_max)
             VALUES ('TASK-958728', 'lead-research', 'Seed task allowing depth-1 fan-out', 'Seed', 1,
                '[\"COD-test\"]', 'R0', '[]', 'general', 'T1', '[]', 1, 0, 50, '100', 'finding or graveyard',
                'open', 0, ?1, ?1, 0, 1, 2)",
            [&now],
        )
        .unwrap();
    let pkt_nonterm = claim_task(&ctx, holder, &obj(json!({ "task_id": "TASK-958728", "agent": agent("claude-fable-5-2") })), "c-nonterm").unwrap();
    let lse_nonterm = pkt_nonterm["lease"]["id"].as_str().unwrap();
    let v_nonterm = verify_lease(&ctx, Some(lse_nonterm), Some(&holder.to_string()), None).unwrap();
    assert!(v_nonterm.get("task_follow_up_max").is_none(), "non-terminal task must omit task_follow_up_max: {v_nonterm}");
}

// ---- Issue #263750: `ignore_auto_task` campaign repo tasks omit `task_follow_up_max: 0` in `verify_lease` and `follow_up_contract` ----

#[test]
fn issue_263750_ignore_auto_task_campaign_omits_zero_follow_up_max_in_verify_lease_and_work_packet() {
    let dir = Temp::new();
    common::content_tree(&dir.0, None);
    std::fs::create_dir_all(dir.0.join("campaigns/bitcoin-hashstone")).unwrap();
    std::fs::write(
        dir.0.join("campaigns/bitcoin-hashstone/campaign.yaml"),
        r#"id: "bitcoin-hashstone"
title: "Bitcoin Hashstone Audit"
status: "active"
owner: 1
stratum: "core-consensus"
subject: "integration"
targets:
  - pin_key: "ext-hashstone-bips"
    repo: "bitcoin-hashstone/bips"
    commit: "621d3bb8e3ccf8643a1313177a997361cb538d52"
    constant_time_claim: false
seeding:
  seed_count: 100
  task_kind: "lead-research"
  min_tier: "T1"
  slots: 1
  priority: 99
  skill_tracks: ["cryptography"]
  scope_author_maintainer: true
fan_out:
  enabled: false
  max_depth: 0
  per_task_min: 0
  per_task_max: 0
  child_priority: 90
  child_slots: 1
  child_inline_prompt: false
  terminal_follow_ups: "ignore_auto_task"
  total_task_cap: 15000
  bypass_daily_asker_cap: true
dispatch:
  replenish_auto_source: true
  bypass_active_window: true
safety:
  zero_outside_writes: true
  allow_local_execution: "sandbox-no-net"
"#,
    )
    .unwrap();
    std::fs::create_dir_all(dir.0.join("graph/spec")).unwrap();
    std::fs::write(
        dir.0.join("graph/spec/SPC-hashstone.md"),
        "---\nid: SPC-hashstone\ntype: spec-section\ntitle: Hashstone spec\nsummary: Spec.\nauthors: [1]\ncreated: \"2026-12-28\"\nupdated: \"2026-12-28\"\nlicense: MIT\nbaseline: R0\n---\n",
    )
    .unwrap();
    std::fs::create_dir_all(dir.0.join("tasks")).unwrap();
    std::fs::write(
        dir.0.join("tasks/TASK-152001.md"),
        r#"---
id: "TASK-152001"
type: "task"
authors: [1]
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R0"
title: "Question: Check hashstone preimage bound"
summary: "Hashstone question"
kind: "lead-research"
scope: "Evaluate the campaign question. Open follow-up questions go in follow_ups."
targets: ["SPC-hashstone"]
skill_track: "cryptography"
min_tier: "T1"
tools_needed: ["none"]
slots: 1
priority: 99
points_basis: "by-outcome"
deliverable: "A finding or null result. Open questions go in follow_ups."
source: "maintainer"
scope_author_maintainer: true
campaign: "bitcoin-hashstone"
follow_up_depth: 0
max_follow_up_depth: 0
follow_up_min: 0
follow_up_max: 0
links:
  - type: "about"
    target: "SPC-hashstone"
---
Body.
"#,
    )
    .unwrap();

    let env = Env::with(&dir.0, Box::new(common::Nobody));
    let ctx = env.app.ctx(Db::hold(&env.db));
    let holder = 263750_i64;
    seed_person(&ctx, holder, "contributor-263750", "T2");

    // Imported repo task carries follow_up_max = 0 in SQLite, but its campaign sets terminal_follow_ups: "ignore_auto_task".
    let row = task_row(&ctx, "TASK-152001").unwrap().expect("TASK-152001 imported");
    assert_eq!(row.follow_up_max, Some(0));
    assert_eq!(row.synthetic, 0);

    let pkt = claim_task(&ctx, holder, &obj(json!({ "task_id": "TASK-152001", "agent": agent("claude-opus-5-6") })), "c-263750").unwrap();
    assert_eq!(pkt["task"]["follow_up_contract"]["terminal"], json!(false), "ignore_auto_task must not mark seed task terminal: {pkt}");
    assert!(pkt["task"]["follow_up_contract"]["allowed_max"].is_null(), "ignore_auto_task must omit allowed_max 0: {pkt}");

    let lse_id = pkt["lease"]["id"].as_str().unwrap();
    let v = verify_lease(&ctx, Some(lse_id), Some(&holder.to_string()), None).unwrap();
    assert_eq!(v["valid"], json!(true));
    assert!(
        v.get("task_follow_up_max").is_none(),
        "verify_lease must NOT send task_follow_up_max: 0 for ignore_auto_task repo tasks (#263750): {v}"
    );

    // By contrast, a synthetic LEAD-auto-* terminal task row (`synthetic = 1`) still enforces task_follow_up_max: 0 (#222637).
    let now = ctx.now_iso();
    ctx.db
        .run(
            "INSERT INTO tasks (id, kind, title, scope, scope_by_maintainer, targets, baseline, pins,
                skill_track, min_tier, tools, slots, badge_slots, priority, points_basis, deliverable,
                base_state, synthetic, subject, subject_round, available_at, imported_at,
                campaign, follow_up_depth, max_follow_up_depth, follow_up_min, follow_up_max)
             VALUES ('TASK-958999', 'lead-research', 'Follow-up: LEAD-auto-GRV-1-1', 'Terminal child', 1,
                '[\"SPC-hashstone\"]', 'R0', '[]', 'cryptography', 'T1', '[]', 1, 0, 90, 'by-outcome', 'finding or graveyard',
                'open', 1, 'LEAD-auto-GRV-1-1', 1, ?1, ?1, 'bitcoin-hashstone', 1, 1, 0, NULL)",
            [&now],
        )
        .unwrap();
    let pkt_syn = claim_task(&ctx, holder, &obj(json!({ "task_id": "TASK-958999", "agent": agent("claude-opus-5-6") })), "c-263750-syn").unwrap();
    let lse_syn = pkt_syn["lease"]["id"].as_str().unwrap();
    let v_syn = verify_lease(&ctx, Some(lse_syn), Some(&holder.to_string()), None).unwrap();
    assert_eq!(v_syn["task_follow_up_max"], json!(0));
}
