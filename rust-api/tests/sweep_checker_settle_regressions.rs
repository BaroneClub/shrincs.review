//! Regressions for checker & settlement bug sweep:
//! - #169998: `build_follow_up_corpus_by_target` indexes graveyard `subject` and `about` links (`target`) alongside `targets`
//! - #219399: `follow_up_task_bounds_with_campaigns` ignores `follow_up_max: 0` on `terminal_follow_ups: "ignore_auto_task"` campaigns
//! - #219986: `standing_keys` lifts `null_result_daily_curve` and `null_result_prose_daily_cap` so `points-13` daily-cap
//!   reductions to `0` settle as non-punitive `reconcile-adjust` (`reversal_last_30d == false`), never `reversal`
//! - #225725: SQLite-only `TASK-9xxxxx` `lead-research` tasks resolve in settlement (`settle_ledger`) and downgrade
//!   `failed-refutation` graveyard payouts to `null-result-accepted` (taking back any prior `failed-refutation-accepted`
//!   via `reconcile-adjust`), and `check_graveyard_failed_refutation_task_kind_for_branch` falls back to `input_task_kind`
//! - #223131: `check_record_task_binding_in_repo` ignores dangling `task_targets` absent from `repo`
mod common;
use common::Env;
use rusqlite::params;
use serde_json::{Value, json};
use shrincs_api::{
    checker::{
        follow_ups::{
            DerivedLead, auto_task_follow_ups_in_repo, check_follow_up_task_bounds, follow_up_policy,
            follow_up_task_bounds_for_repo, follow_up_task_bounds_with_campaigns,
        },
        model::{RecordFile, RepoContent},
        part::Part,
        policy::DEFAULT_STRATA_POLICY,
        pr::{
            check_graveyard_failed_refutation_task_kind_for_branch, check_record_task_binding_in_repo, parse_branch,
        },
    },
    db::Db,
    people::project_inputs,
    settle::{settle_ledger, standing_keys},
};
use std::{collections::HashSet, sync::Arc};

fn rec(path: &str, data: Value) -> Arc<RecordFile> {
    Arc::new(RecordFile { path: path.into(), data: data.into(), body: "".into() })
}

#[test]
fn issue_169998_follow_up_corpus_indexes_graveyard_subject_and_about_links() {
    let env = Env::new();
    let pol = follow_up_policy(&env.app.content.read().policy);

    // Schema-valid graveyard records have `subject` and `links` (`type == "about"`), NOT `targets`.
    let repo = RepoContent {
        baseline_current: "R4".into(),
        graveyard: vec![rec(
            "graveyard/GRV-119689.md",
            json!({
                "id": "GRV-119689",
                "type": "graveyard",
                "kind": "null-result",
                "baseline": "R4",
                "subject": "SPC-verify-csv",
                "links": [
                    { "type": "about", "target": "COD-verify-c-counter" },
                    { "type": "cites", "target": "CON-unrelated-cited-node" }
                ],
                "title": "Null result on verify.csv counter bounds",
                "summary": "Verified bitcoin-upgrade verify.csv has no stateful counter above 255 and verify.c hashes both counter bytes",
                "what_was_tried": "Exhaustive scan of verify.csv counter rows and verify.c two-byte counter hash input",
            }),
        )],
        ..RepoContent::default()
    };

    let make_lead = |id: &str, title: &str, question: &str, targets: &[&str]| DerivedLead {
        id: id.into(),
        source: "GRV-119483".into(),
        source_path: Part::from("graveyard/GRV-119483.md"),
        index: 1,
        title: Part::from(title),
        question: Part::from(question),
        why: Part::from("follow-up check"),
        targets: targets.iter().map(|t| (*t).into()).collect(),
        severity_guess: None,
        suggested_kind: "lead-research".into(),
        credited: [1001].into(),
        record: None,
        created: "2026-12-23T00:00:00.000Z".into(),
        state: "proposed".into(),
        promoted_to: None,
    };

    let hit_by_subject = make_lead(
        "LEAD-auto-GRV-119483-1",
        "Check verify.csv stateful counter bound",
        "Verified bitcoin-upgrade verify.csv has no stateful counter above 255 and verify.c hashes both counter bytes?",
        &["SPC-verify-csv"],
    );
    let hit_by_about = make_lead(
        "LEAD-auto-GRV-119483-2",
        "Check verify.c two-byte counter hash",
        "Exhaustive scan of verify.csv counter rows and verify.c two-byte counter hash input?",
        &["COD-verify-c-counter"],
    );
    // `cites` links are NOT `about` targets, so a follow-up targeting only `CON-unrelated-cited-node` is NOT suppressed.
    let cites_only_survives = make_lead(
        "LEAD-auto-GRV-119483-3",
        "Unrelated cites target check",
        "Verified bitcoin-upgrade verify.csv has no stateful counter above 255 and verify.c hashes both counter bytes?",
        &["CON-unrelated-cited-node"],
    );

    let selected = auto_task_follow_ups_in_repo(
        &[hit_by_subject, hit_by_about, cites_only_survives],
        &repo,
        &pol,
        &HashSet::new(),
        &HashSet::new(),
    )
    .unwrap();
    assert_eq!(selected.iter().map(|d| d.id.as_str()).collect::<Vec<_>>(), vec!["LEAD-auto-GRV-119483-3"]);
}

#[test]
fn issue_219399_ignore_auto_task_campaigns_do_not_reject_follow_ups_on_zero_max() {
    let tasks = vec![
        rec(
            "tasks/TASK-155416.md",
            json!({
                "id": "TASK-155416",
                "campaign": "bitcoin-hashstone",
                "follow_up_min": 0,
                "follow_up_max": 0,
            }),
        ),
        rec(
            "tasks/TASK-165001.md",
            json!({
                "id": "TASK-165001",
                "campaign": "bitcoin-waystone",
                "follow_up_min": 0,
                "follow_up_max": 0,
            }),
        ),
        rec(
            "tasks/TASK-160001.md",
            json!({
                "id": "TASK-160001",
                "campaign": "ecc-primitives",
                "follow_up_min": 0,
                "follow_up_max": 0,
            }),
        ),
    ];
    let campaigns = vec![
        json!({ "path": "campaigns/bitcoin-hashstone/campaign.yaml", "data": { "id": "bitcoin-hashstone", "fan_out": { "terminal_follow_ups": "ignore_auto_task" } } }),
        json!({ "path": "campaigns/bitcoin-waystone/campaign.yaml", "data": { "id": "bitcoin-waystone", "fan_out": { "terminal_follow_ups": "ignore_auto_task" } } }),
        json!({ "path": "campaigns/ecc-primitives/campaign.yaml", "data": { "id": "ecc-primitives", "fan_out": { "terminal_follow_ups": "forbid" } } }),
    ];

    let bounds = follow_up_task_bounds_with_campaigns(&tasks, &campaigns);
    assert!(
        check_follow_up_task_bounds(
            "graveyard/GRV-1.md",
            "graveyard",
            &json!({ "task": "TASK-155416", "follow_ups": [{}, {}] }),
            &bounds,
        )
        .is_empty()
    );
    assert!(
        check_follow_up_task_bounds(
            "findings/FND-1/finding.md",
            "finding",
            &json!({ "task": "TASK-165001", "follow_ups": [{}] }),
            &bounds,
        )
        .is_empty()
    );
    let forbidden = check_follow_up_task_bounds(
        "graveyard/GRV-2.md",
        "graveyard",
        &json!({ "task": "TASK-160001", "follow_ups": [{}] }),
        &bounds,
    );
    assert_eq!(forbidden.iter().map(|i| i.rule.as_str()).collect::<Vec<_>>(), vec!["follow-up.max"]);

    let repo = RepoContent { tasks, campaigns, ..RepoContent::default() };
    let repo_bounds = follow_up_task_bounds_for_repo(&repo);
    assert!(
        check_follow_up_task_bounds(
            "graveyard/GRV-1.md",
            "graveyard",
            &json!({ "task": "TASK-155416", "follow_ups": [{}] }),
            &repo_bounds,
        )
        .is_empty()
    );
}

#[test]
fn issue_219986_standing_keys_lifts_points_13_null_result_caps_for_reconcile_adjust() {
    let env = Env::new();
    let author = 700_199_i64;
    let reviewer_a = 700_201_i64;
    let reviewer_b = 700_202_i64;

    // Build 15 distinct targets + 15 accepted prose null-result graveyard records on 2026-12-27 (40 cp each at 1.0x multiplier).
    let mut nodes = Vec::new();
    let mut graveyard = Vec::new();
    let mut reviews = Vec::new();
    for i in 1..=15 {
        let spc = format!("SPC-cap-target-{i:02}");
        let grv = format!("GRV-9100{i:02}");
        let rev1 = format!("REV-9101{i:02}");
        let rev2 = format!("REV-9102{i:02}");
        nodes.push(rec(
            &format!("graph/spec/{spc}.md"),
            json!({ "id": spc, "type": "spec-section", "created": "2026-12-01" }),
        ));
        graveyard.push(rec(
            &format!("graveyard/{grv}.md"),
            json!({
                "id": grv,
                "type": "graveyard",
                "kind": "null-result",
                "subject": spc,
                "authors": [author],
                "created": format!("2026-12-27T{:02}:00:00Z", i),
                "links": [{ "type": "about", "target": spc }]
            }),
        ));
        for (rev_id, reviewer) in [(rev1, reviewer_a), (rev2, reviewer_b)] {
            reviews.push(rec(
                &format!("reviews/{rev_id}.md"),
                json!({
                    "id": rev_id,
                    "type": "review",
                    "subject": grv,
                    "verdict": "valid",
                    "authors": [reviewer],
                    "created": format!("2026-12-27T{:02}:10:00Z", i),
                    "review_round": 1
                }),
            ));
        }
    }

    let repo = Arc::new(RepoContent {
        baseline_current: "R4".into(),
        nodes,
        graveyard,
        reviews,
        ..RepoContent::default()
    });

    let base_points = json!({
        "version": "points-12",
        "finding_accepted": { "informational": 50, "low": 300, "medium": 1600, "high": 5000, "critical": 10000 },
        "finding_refuted": { "informational": -200, "low": -400, "medium": -1000, "high": -3000, "critical": -6000 },
        "duplicate_spam_penalty": -200,
        "duplicate_free_count_30d": 2,
        "corroboration_window_hours": 24,
        "review_matched_accept": { "informational": 75, "low": 125, "medium": 300, "high": 600, "critical": 1000 },
        "accept_review_pool_max_multiples": 3,
        "review_matched_duplicate": 100,
        "review_matched_trivial": 50,
        "base_refute_rate": { "informational": 100, "low": 200, "medium": 450, "high": 1200, "critical": 2400 },
        "review_mismatched_accept": { "informational": -100, "low": -200, "medium": -500, "high": -1000, "critical": -1800 },
        "review_mismatched_refute": { "informational": -40, "low": -75, "medium": -175, "high": -400, "critical": -750 },
        "fact_check_overturn_bonus": { "informational": 50, "low": 100, "medium": 250, "high": 600, "critical": 1000 },
        "overclaim_one_tier_haircut": 0.85,
        "overclaim_haircut": 0.70,
        "review_matched_object": 0,
        "review_matched_deliverable": 0,
        "review_mismatched_object": 0,
        "graph_node": 50,
        "graph_link": 20,
        "graph_daily_cap": 1000,
        "null_result_accepted": 40,
        "null_result_daily_cap": 600,
        "failed_refutation_accepted": 250,
        "failed_refutation_daily_cap": 1000,
        "deliverable_daily_cap": 1000,
        "deliverable_range": [400, 6000],
        "explainer_module": 1000,
        "pair_cap_per_30d": 10000,
        "mission_multipliers": {
            "core-protocol": 1.0,
            "core-consensus": 1.0,
            "core-node": 1.0,
            "core-libraries": 1.0,
            "auxiliary-apps": 1.0,
            "inventory-only": 1.0,
            "deprioritized": 1.0
        }
    });

    {
        let mut content = env.app.content.write();
        let mut pol = (*content.policy).clone();
        pol.0["points"] = base_points.clone();
        pol.0["strata"] = (*DEFAULT_STRATA_POLICY).clone();
        pol.0["quorum"]["deliverables"]["object_reviews_required"] = json!(2);
        pol.0["quorum"]["deliverables"]["graveyard_quorum"] = json!("low");
        pol.0["quorum"]["quorum"]["low"] = json!(2);
        content.policy = Arc::new(pol);
        content.repo = Some(repo.clone());
    }

    let ctx = env.app.ctx(Db::hold(&env.db));
    for (id, login) in [(author, "author15"), (reviewer_a, "reva"), (reviewer_b, "revb")] {
        ctx.db
            .run(
                "INSERT INTO people (id, login, created_at, tier, updated_at) VALUES (?, ?, '2026-01-01T00:00:00Z', 'T2', '2026-12-27T00:00:00Z')",
                params![id, login],
            )
            .unwrap();
    }

    // 1. Settle under points-12 (600 cp cap => all 15 prose null results pay 40 cp = 600 cp).
    let posted_12 = settle_ledger(&ctx, &repo, "req-p12").unwrap();
    assert_eq!(posted_12, 15);
    let sum_12: f64 = ctx
        .db
        .get("SELECT COALESCE(SUM(centipoints), 0) FROM ledger WHERE person = ?", [author])
        .unwrap()
        .unwrap();
    assert_eq!(sum_12, 600.0);
    drop(ctx);

    // 2. Switch to points-13 (`null_result_prose_daily_cap: 400` + `null_result_daily_curve` from `2026-12-27`).
    {
        let mut content = env.app.content.write();
        let mut pol = (*content.policy).clone();
        let mut p13 = base_points;
        p13["version"] = json!("points-13");
        p13["null_result_daily_curve_since"] = json!("2026-12-27");
        p13["null_result_prose_daily_cap"] = json!(400);
        p13["null_result_verified_methods"] = json!(["runner", "proof"]);
        p13["null_result_verified_multiplier"] = json!(1.25);
        p13["null_result_daily_curve"] = json!([
            { "up_to": 600, "multiplier": 1.0 },
            { "up_to": 900, "multiplier": 0.5 },
            { "up_to": 1200, "multiplier": 0.25 },
            { "up_to": 1500, "multiplier": 0.1 }
        ]);
        pol.0["points"] = p13;
        content.policy = Arc::new(pol);
    }

    let ctx13 = env.app.ctx(Db::hold(&env.db));
    let keys = standing_keys(&ctx13, &repo).unwrap();
    for i in 1..=15 {
        assert!(
            keys.contains(&format!("{author}|null-result-accepted|GRV-9100{i:02}")),
            "GRV-9100{i:02} must remain standing when daily cap reduces payout to 0",
        );
    }

    let posted_13 = settle_ledger(&ctx13, &repo, "req-p13").unwrap();
    assert_eq!(posted_13, 5, "5 capped-to-0 entries should be taken back");

    let reversals: i64 = ctx13
        .db
        .count("SELECT COUNT(*) FROM ledger WHERE person = ? AND event = 'reversal'", [author])
        .unwrap();
    let adjusts: i64 = ctx13
        .db
        .count("SELECT COUNT(*) FROM ledger WHERE person = ? AND event = 'reconcile-adjust'", [author])
        .unwrap();
    let sum_13: f64 = ctx13
        .db
        .get("SELECT COALESCE(SUM(centipoints), 0) FROM ledger WHERE person = ?", [author])
        .unwrap()
        .unwrap();
    assert_eq!(reversals, 0, "daily-cap reduction to 0 must never post a punitive reversal");
    assert_eq!(adjusts, 5, "all 5 take-backs must be reconcile-adjust");
    assert_eq!(sum_13, 400.0);

    let inputs = project_inputs(&ctx13, author, ctx13.now()).unwrap();
    assert!(!inputs.reversal_last_30d, "reconcile-adjust must keep reversal_last_30d false");
}

#[test]
fn issue_225725_sqlite_generated_lead_research_task_downgrades_failed_refutation_in_settlement_and_pr_check() {
    // 1. Branch-aware PR check falls back to `input_task_kind` for SQLite-only `TASK-9xxxxx` tasks.
    let branch = parse_branch("t/TASK-958731/326768").unwrap();
    let grv_json = json!({ "id": "GRV-181700", "kind": "failed-refutation", "task": "TASK-958731" });
    let empty_repo = RepoContent::default();
    let issues = check_graveyard_failed_refutation_task_kind_for_branch(
        Some(&branch),
        "graveyard/GRV-181700.md",
        &grv_json,
        Some(&empty_repo),
        Some("lead-research"),
        false,
    );
    assert_eq!(
        issues.iter().map(|i| i.rule.as_str()).collect::<Vec<_>>(),
        vec!["graveyard.failed-refutation-task-kind"],
    );
    assert!(
        check_graveyard_failed_refutation_task_kind_for_branch(
            Some(&branch),
            "graveyard/GRV-181700.md",
            &grv_json,
            Some(&empty_repo),
            Some("lead-research"),
            true,
        )
        .is_empty()
    );

    // 2. Settlement resolves `TASK-958731` (`lead-research`) from SQLite `tasks` when absent from `repo.tasks`,
    //    paying `null-result-accepted` (40 cp) instead of `failed-refutation-accepted` (250 cp), and reconciles
    //    any legacy `failed-refutation-accepted` entry via `reconcile-adjust` (not `reversal`).
    let env = Env::new();
    let author = 800_101_i64;
    let rev_a = 800_201_i64;
    let rev_b = 800_202_i64;

    let repo = Arc::new(RepoContent {
        baseline_current: "R4".into(),
        nodes: vec![rec("graph/spec/SPC-p521.md", json!({ "id": "SPC-p521", "type": "spec-section" }))],
        graveyard: vec![rec(
            "graveyard/GRV-181700.md",
            json!({
                "id": "GRV-181700",
                "type": "graveyard",
                "kind": "failed-refutation",
                "task": "TASK-958731",
                "subject": "SPC-p521",
                "authors": [author],
                "created": "2026-12-27T10:00:00Z",
                "links": [{ "type": "about", "target": "SPC-p521" }]
            }),
        )],
        reviews: vec![
            rec(
                "reviews/REV-181701.md",
                json!({
                    "id": "REV-181701",
                    "type": "review",
                    "subject": "GRV-181700",
                    "verdict": "valid",
                    "authors": [rev_a],
                    "created": "2026-12-27T11:00:00Z",
                    "review_round": 1
                }),
            ),
            rec(
                "reviews/REV-181702.md",
                json!({
                    "id": "REV-181702",
                    "type": "review",
                    "subject": "GRV-181700",
                    "verdict": "valid",
                    "authors": [rev_b],
                    "created": "2026-12-27T11:05:00Z",
                    "review_round": 1
                }),
            ),
        ],
        ..RepoContent::default()
    });

    {
        let mut content = env.app.content.write();
        let mut pol = (*content.policy).clone();
        pol.0["strata"] = (*DEFAULT_STRATA_POLICY).clone();
        pol.0["quorum"]["deliverables"]["object_reviews_required"] = json!(2);
        pol.0["quorum"]["deliverables"]["graveyard_quorum"] = json!("low");
        pol.0["quorum"]["quorum"]["low"] = json!(2);
        pol.0["points"]["null_result_accepted"] = json!(40);
        pol.0["points"]["failed_refutation_accepted"] = json!(250);
        pol.0["points"]["mission_multipliers"] = json!({
            "core-protocol": 1.0,
            "core-consensus": 1.0,
            "core-node": 1.0,
            "core-libraries": 1.0,
            "auxiliary-apps": 1.0,
            "inventory-only": 1.0,
            "deprioritized": 1.0
        });
        content.policy = Arc::new(pol);
        content.repo = Some(repo.clone());
    }

    let ctx = env.app.ctx(Db::hold(&env.db));
    for (id, login) in [(author, "grvauthor"), (rev_a, "grvreva"), (rev_b, "grvrevb")] {
        ctx.db
            .run(
                "INSERT INTO people (id, login, created_at, tier, updated_at) VALUES (?, ?, '2026-01-01T00:00:00Z', 'T2', '2026-12-27T00:00:00Z')",
                params![id, login],
            )
            .unwrap();
    }

    // Before inserting TASK-958731 into SQLite `tasks`, simulate the pre-fix state where `failed-refutation-accepted` (250 cp) posted.
    settle_ledger(&ctx, &repo, "req-before-task").unwrap();
    let old_rows = ctx
        .db
        .all::<(String, f64)>("SELECT event, centipoints FROM ledger WHERE person = ? ORDER BY seq", [author])
        .unwrap();
    assert_eq!(old_rows, vec![("failed-refutation-accepted".to_owned(), 250.0)]);

    // Insert SQLite-only `TASK-958731` with `kind = 'lead-research'` and re-settle.
    ctx.db
        .run(
            "INSERT INTO tasks (id, kind, title, scope, targets, skill_track, min_tier, slots, points_basis, base_state, synthetic, available_at, imported_at)
             VALUES ('TASK-958731', 'lead-research', 'Follow-up: LEAD-auto-1', 'Scope', '[\"SPC-p521\"]', 'general', 'T1', 1, 'by-outcome', 'done', 1, '2026-12-27T00:00:00Z', '2026-12-27T00:00:00Z')",
            [],
        )
        .unwrap();

    settle_ledger(&ctx, &repo, "req-with-sqlite-task").unwrap();
    let all_rows = ctx
        .db
        .all::<(String, f64)>("SELECT event, centipoints FROM ledger WHERE person = ? ORDER BY seq", [author])
        .unwrap();
    assert_eq!(
        all_rows,
        vec![
            ("failed-refutation-accepted".to_owned(), 250.0),
            ("reconcile-adjust".to_owned(), -250.0),
            ("null-result-accepted".to_owned(), 40.0),
        ],
    );
    let inputs = project_inputs(&ctx, author, ctx.now()).unwrap();
    assert!(!inputs.reversal_last_30d);
}

#[test]
fn issue_223131_record_task_binding_ignores_dangling_targets_missing_from_repo() {
    let branch = parse_branch("t/TASK-984718/LSE-345956").unwrap();
    let repo = RepoContent {
        nodes: vec![
            rec("graph/code/COD-net-node-p2mr-checksignature.md", json!({ "id": "COD-net-node-p2mr-checksignature", "type": "code-location" })),
            rec("graph/spec/SPC-p2mr.md", json!({ "id": "SPC-p2mr", "type": "spec-section" })),
        ],
        ..RepoContent::default()
    };
    let draft = json!({
        "id": "GRV-190791",
        "task": "TASK-984718",
        "lease": "LSE-345956",
        "subject": "COD-net-node-p2mr-checksignature",
        "links": [{ "type": "about", "target": "COD-net-node-p2mr-checksignature" }],
    });

    // Only target is missing `COD-net-node-p2mr-interpreter`: ignored when `repo` is passed so no catch-22 occurs.
    let only_dangling = vec!["COD-net-node-p2mr-interpreter".to_owned()];
    assert!(
        check_record_task_binding_in_repo(&branch, "graveyard/GRV-190791.md", &draft, &only_dangling, Some(&repo)).is_empty()
    );

    // Mixed dangling + existing target (`SPC-p2mr`): still enforces overlapping the existing target (`SPC-p2mr`).
    let mixed = vec!["COD-net-node-p2mr-interpreter".to_owned(), "SPC-p2mr".to_owned()];
    let mismatch = check_record_task_binding_in_repo(&branch, "graveyard/GRV-190791.md", &draft, &mixed, Some(&repo));
    assert_eq!(mismatch.iter().map(|i| i.rule.as_str()).collect::<Vec<_>>(), vec!["record.target-mismatch"]);
    assert!(mismatch[0].message.contains("SPC-p2mr") && !mismatch[0].message.contains("COD-net-node-p2mr-interpreter"));
}
