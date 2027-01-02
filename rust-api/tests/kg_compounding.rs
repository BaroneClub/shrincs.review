//! End-to-end Rust tests for Knowledge-Graph compounding upgrades:
//! - MCP `target_dossier` & `finding_web` (`defect_class`, `variant_of`, `reusable_code_facts`, `tested_boundaries`)
//! - MCP `context_pack` closed-finding filtering (`include_closed` / `closed_omitted`) & `accepted > in_review` + severity + verified-hold ranking
//! - MCP `duplicate_check` hybrid BM25 + structural code-locus `pins` (`structural_duplicate`, `structural_matches`)
//! - `work_packet` `known_template_sha256` elision, `task.target_loci`, `nearest_prior_answers`, and `submission_skeleton`
//! - MCP `validate_draft` (`commit_message` trailers, `graveyard/GRV-*.md` deliverable `pr_title` without `branch`, `protocol 6.4`)
//! - Read-only `POST /api/v1/leases/:id/presubmit` (`Lane::Read`, no `Idempotency-Key`, pre-bound branch/task + `id.not-reserved`)
mod common;

use common::{Env, NOW, Nobody, Temp, content_tree};
use serde_json::{Value, json};
use shrincs_api::{
    auth::{SessionOptions, create_session},
    db::Db,
    http_boundary::RawRequest,
    js,
    mcp::tools::{ToolCaller, ToolError, call_tool},
};
use std::{fs, path::Path};

const BLOB_A: &str = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa";
const COMMIT_A: &str = "1111111111111111111111111111111111111111";

fn write_file(root: &Path, rel: &str, body: &str) {
    let p = root.join(rel);
    fs::create_dir_all(p.parent().unwrap()).unwrap();
    fs::write(p, body).unwrap();
}

fn call_json(ctx: &shrincs_api::context::Ctx, name: &str, args: Value) -> Value {
    let text = call_tool(ctx, name, Some(&args), &ToolCaller::default()).unwrap_or_else(|e| panic!("{name} failed: {e:?}"));
    serde_json::from_str(&text).unwrap()
}

fn http_req(env: &Env, method: &str, path: &str, query: &str, token: Option<&str>, body: Option<Value>) -> (u16, Value) {
    let mut headers = Vec::new();
    if let Some(t) = token {
        headers.push(("authorization".into(), format!("Bearer {t}")));
    }
    if body.is_some() {
        headers.push(("content-type".into(), "application/json".into()));
    }
    let raw = RawRequest {
        method: method.into(),
        path: path.into(),
        query: query.into(),
        headers,
        body: body.map_or_else(Vec::new, |v| v.to_string().into_bytes()),
    };
    let matched = env.app.route(method, &raw.path);
    let reply = env.app.run(matched, raw, Db::hold(&env.db));
    let val = js::parse(&String::from_utf8_lossy(&reply.body)).unwrap_or(Value::Null);
    (reply.status, val)
}

#[test]
fn target_dossier_context_pack_ranking_and_structural_duplicate_check() {
    let tmp = Temp::new();
    content_tree(&tmp.0, None);

    write_file(
        &tmp.0,
        "baseline/R0/PIN-R0-net-node.md",
        &format!(
            "---\nid: PIN-R0-net-node\ntype: baseline-pin\ntitle: Node pin\nsummary: Node pin.\nkey: net-node\nbaseline: R0\nrole: implementation\nlane: as-deployed\nfirst_party: true\nrepo: shrincsnet/bitcoin-dev\ncommit: \"{COMMIT_A}\"\nobject_format: sha1\npaths:\n  src/script/p2mr.cpp: \"{BLOB_A}\"\n  src/script/interpreter.cpp: \"{BLOB_A}\"\nlicense: MIT\nfamily: A\nbip_window: R0\nconstant_time_claim: false\n---\n"
        ),
    );
    write_file(
        &tmp.0,
        "graph/code/COD-p2mr.md",
        &format!(
            "---\nid: COD-p2mr\ntype: code-location\ntitle: P2MR verifier\nsummary: P2MR code.\nauthors: [1]\ncreated: \"2026-12-10\"\nupdated: \"2026-12-10\"\nlicense: MIT\nbaseline: R0\npins:\n  - pin: PIN-R0-net-node\n    path: src/script/p2mr.cpp\n    blob: \"{BLOB_A}\"\n    lines: \"100-220\"\n    permalink: \"https://github.com/shrincsnet/bitcoin-dev/blob/{COMMIT_A}/src/script/p2mr.cpp#L100-L220\"\n  - pin: PIN-R0-net-node\n    path: src/script/interpreter.cpp\n    blob: \"{BLOB_A}\"\n    lines: \"400-460\"\n    permalink: \"https://github.com/shrincsnet/bitcoin-dev/blob/{COMMIT_A}/src/script/interpreter.cpp#L400-L460\"\n---\n"
        ),
    );

    // Background findings so domain boilerplate gets realistic IDF.
    for n in 1..=12 {
        write_file(
            &tmp.0,
            &format!("tasks/TASK-0009{n:02}.md"),
            &format!(
                "---\nid: TASK-0009{n:02}\ntype: task\ntitle: Check general module {n} state handling\nsummary: General task {n}.\nauthors: [1]\ncreated: \"2026-12-01\"\nupdated: \"2026-12-01\"\nlicense: MIT\nkind: lead-research\nscope: Check module {n}.\ntargets: [COD-p2mr]\nbaseline: R0\nskill_track: engineering\nmin_tier: T1\nslots: 1\npriority: 5\npoints_basis: by-outcome\ndeliverable: PR\nsource: maintainer\ncreated_by_pr: \"#1\"\n---\n"
            ),
        );
    }

    // Accepted high finding (older date) with defect_class.
    write_file(
        &tmp.0,
        "findings/FND-000201/finding.md",
        &format!(
            "---\nid: FND-000201\ntype: finding\ntitle: P2MR witness verification skips sighash flag validation\nsummary: Sighash flag check skipped.\nauthors: [2]\ncreated: \"2026-12-05\"\nupdated: \"2026-12-05\"\nlicense: MIT\nfinding_type: impl-bug\ndefect_class: sighash-flag-canonicality\nclaim: Sighash flag skipped.\ntargets: [COD-p2mr]\nbaseline: R0\nclaimed_severity: high\nseverity_argument: High.\nassumptions: [none]\nevidence: src\nfinder_confidence: 0.9\nprior_art: None.\ntask: TASK-000001\nlease: LSE-000201\npins: [{{ pin: PIN-R0-net-node, path: src/script/p2mr.cpp, blob: \"{BLOB_A}\", lines: \"140-170\", symbol: \"EvalChecksigP2MR\" }}]\n---\nBody.\n"
        ),
    );
    write_file(
        &tmp.0,
        "findings/FND-000201/decisions/DEC-000201.md",
        "---\nid: DEC-000201\ntype: decision\ntitle: Accept FND-000201\nsummary: Confirmed.\nauthors: [1]\ncreated: \"2026-12-06\"\nupdated: \"2026-12-06\"\nlicense: MIT\nsubject: FND-000201\nkind: contested-adjudication\noutcome: accepted\nverified_severity: high\nreason: Confirmed.\n---\n",
    );

    // Accepted variant finding.
    write_file(
        &tmp.0,
        "findings/FND-000202/finding.md",
        &format!(
            "---\nid: FND-000202\ntype: finding\ntitle: P2MR hybrid 0x03 witness skips sighash flag validation\nsummary: Variant on hybrid 0x03.\nauthors: [3]\ncreated: \"2026-12-08\"\nupdated: \"2026-12-08\"\nlicense: MIT\nfinding_type: impl-bug\ndefect_class: sighash-flag-canonicality\nvariant_of: FND-000201\nclaim: Variant.\ntargets: [COD-p2mr]\nbaseline: R0\nclaimed_severity: low\nseverity_argument: Low.\nassumptions: [none]\nevidence: src\nfinder_confidence: 0.9\nprior_art: Cites FND-000201.\ntask: TASK-000001\nlease: LSE-000202\npins: [{{ pin: PIN-R0-net-node, path: src/script/p2mr.cpp, blob: \"{BLOB_A}\", lines: \"155-185\", symbol: \"EvalChecksigP2MR\" }}]\n---\nBody.\n"
        ),
    );
    write_file(
        &tmp.0,
        "findings/FND-000202/decisions/DEC-000202.md",
        "---\nid: DEC-000202\ntype: decision\ntitle: Accept FND-000202\nsummary: Confirmed.\nauthors: [1]\ncreated: \"2026-12-09\"\nupdated: \"2026-12-09\"\nlicense: MIT\nsubject: FND-000202\nkind: contested-adjudication\noutcome: accepted\nverified_severity: low\nreason: Confirmed.\n---\n",
    );

    // Newer refuted finding (must be omitted from context_pack prior_findings by default!).
    write_file(
        &tmp.0,
        "findings/FND-000203/finding.md",
        &format!(
            "---\nid: FND-000203\ntype: finding\ntitle: Spurious newest refuted finding on P2MR\nsummary: Refuted.\nauthors: [4]\ncreated: \"2026-12-15\"\nupdated: \"2026-12-15\"\nlicense: MIT\nfinding_type: impl-bug\nclaim: False.\ntargets: [COD-p2mr]\nbaseline: R0\nclaimed_severity: critical\nseverity_argument: Crit.\nassumptions: [none]\nevidence: src\nfinder_confidence: 0.5\nprior_art: None.\ntask: TASK-000001\nlease: LSE-000203\npins: [{{ pin: PIN-R0-net-node, path: src/script/p2mr.cpp, blob: \"{BLOB_A}\", lines: \"110-120\" }}]\n---\nBody.\n"
        ),
    );
    write_file(
        &tmp.0,
        "findings/FND-000203/decisions/DEC-000203.md",
        "---\nid: DEC-000203\ntype: decision\ntitle: Refute FND-000203\nsummary: Refuted.\nauthors: [1]\ncreated: \"2026-12-15\"\nupdated: \"2026-12-15\"\nlicense: MIT\nsubject: FND-000203\nkind: contested-adjudication\noutcome: refuted\nreason: Wrong.\n---\n",
    );

    // Verified graveyard hold with structured boundary_tested + reusable_claims + confirming decision (older than unverified GRV-000302).
    write_file(
        &tmp.0,
        "graveyard/GRV-000301.md",
        &format!(
            "---\nid: GRV-000301\ntype: graveyard\ntitle: Control block depth parity check holds\nsummary: Verified control block depth.\nauthors: [5]\ncreated: \"2026-12-04\"\nupdated: \"2026-12-04\"\nlicense: MIT\nkind: null-result\nreason_code: claim-survived\nsubject: COD-p2mr\nbaseline: R0\nwhat_was_tried: Runner test.\nwhere_it_broke: Enforced.\nreusable_parts: Depth bound.\nboundary_tested:\n  condition: Control block byte length\n  held_under: m in 1..128\n  untested_beyond: m = 0 relay policy\nreusable_claims:\n  - pin_index: 0\n    lines: \"102-114\"\n    symbol: CheckControlBlock\n    kind: invariant\n    fact: \"Control block byte length must equal 1 + 32*m for m <= 128.\"\npins: [{{ pin: PIN-R0-net-node, path: src/script/p2mr.cpp, blob: \"{BLOB_A}\", lines: \"100-118\", symbol: \"CheckControlBlock\" }}]\nlinks: [{{ type: about, target: COD-p2mr }}]\n---\nHold.\n"
        ),
    );
    write_file(
        &tmp.0,
        "decisions/DEC-000301.md",
        "---\nid: DEC-000301\ntype: decision\ntitle: Verify GRV-000301\nsummary: Verified.\nauthors: [1]\ncreated: \"2026-12-05\"\nupdated: \"2026-12-05\"\nlicense: MIT\nsubject: GRV-000301\nkind: contested-adjudication\noutcome: accepted\nreason: Verified.\n---\n",
    );
    write_file(
        &tmp.0,
        "graveyard/GRV-000302.md",
        &format!(
            "---\nid: GRV-000302\ntype: graveyard\ntitle: Newer prose-only graveyard note\nsummary: Prose check.\nauthors: [6]\ncreated: \"2026-12-14\"\nupdated: \"2026-12-14\"\nlicense: MIT\nkind: null-result\nreason_code: claim-survived\nsubject: COD-p2mr\nbaseline: R0\nwhat_was_tried: Read code.\nwhere_it_broke: Looks fine.\nreusable_parts: None.\npins: [{{ pin: PIN-R0-net-node, path: src/script/p2mr.cpp, blob: \"{BLOB_A}\", lines: \"190-205\" }}]\nlinks: [{{ type: about, target: COD-p2mr }}]\n---\nHold.\n"
        ),
    );

    let env = Env::with(&tmp.0, Box::new(Nobody));
    let ctx = env.app.ctx(Db::hold(&env.db));

    // 1. MCP target_dossier
    let dossier = call_json(&ctx, "target_dossier", json!({ "target": "COD-p2mr" }));
    assert_eq!(dossier["counts"]["accepted_findings"], 2);
    assert_eq!(dossier["counts"]["closed_findings"], 1);
    assert_eq!(dossier["counts"]["verified_holds"], 1);
    assert_eq!(dossier["counts"]["reusable_claims"], 1);
    assert_eq!(dossier["defect_classes"][0]["defect_class"], "sighash-flag-canonicality");
    assert_eq!(dossier["defect_classes"][0]["canonical_finding"], "FND-000201");
    assert_eq!(dossier["defect_classes"][0]["variant_count"], 1);
    assert_eq!(dossier["reusable_code_facts"][0]["source_id"], "GRV-000301");
    assert!(
        dossier["unprobed_frontier"]["unprobed_pin_paths"]
            .as_array()
            .unwrap()
            .iter()
            .any(|p| p == "net-node:src/script/interpreter.cpp")
    );

    // 2. MCP context_pack filters closed findings by default and ranks accepted high > accepted low, verified hold > prose hold
    let pack = call_json(&ctx, "context_pack", json!({ "target": "COD-p2mr", "per_section": 5 }));
    assert_eq!(pack["prior_findings"]["closed_omitted"], 1);
    let f_ids: Vec<&str> = pack["prior_findings"]["items"].as_array().unwrap().iter().filter_map(|x| x["id"].as_str()).collect();
    assert_eq!(f_ids, vec!["FND-000201", "FND-000202"]);
    assert_eq!(pack["prior_findings"]["items"][0]["facts"]["defect_class"], "sighash-flag-canonicality");
    assert_eq!(pack["prior_findings"]["items"][1]["facts"]["variant_of"], "FND-000201");
    let hold_ids: Vec<&str> = pack["null_results"]["items"].as_array().unwrap().iter().filter_map(|x| x["id"].as_str()).collect();
    assert_eq!(hold_ids[0], "GRV-000301", "runner-verified hold must outrank newer prose-only hold");

    let pack_closed = call_json(&ctx, "context_pack", json!({ "target": "COD-p2mr", "include_closed": true, "per_section": 5 }));
    let f_ids_closed: Vec<&str> = pack_closed["prior_findings"]["items"].as_array().unwrap().iter().filter_map(|x| x["id"].as_str()).collect();
    assert_eq!(f_ids_closed, vec!["FND-000201", "FND-000202", "FND-000203"]);

    // 3. MCP duplicate_check with pins catches paraphrased same-locus duplicate
    let dup = call_json(
        &ctx,
        "duplicate_check",
        json!({
            "title": "Sighash check bypassed during witness script execution",
            "pins": [{ "pin": "PIN-R0-net-node", "path": "src/script/p2mr.cpp", "lines": "145-168", "symbol": "EvalChecksigP2MR" }]
        }),
    );
    assert_eq!(dup["structural_duplicate"], true, "{dup}");
    assert_eq!(dup["structural_matches"][0]["id"], "FND-000201");
}

#[test]
fn work_packet_enrichments_validate_draft_trailers_and_lease_presubmit_route() {
    let tmp = Temp::new();
    content_tree(&tmp.0, None);
    let today = js::slice(&js::iso(NOW), 0, 10).into_owned();

    write_file(
        &tmp.0,
        "protocol/templates/lead-research.md",
        "Template version: 1.4 (protocol 0.3.13)\n\n# Lead Research Template\n",
    );

    write_file(
        &tmp.0,
        "baseline/R0/PIN-R0-net-node.md",
        &format!(
            "---\nid: PIN-R0-net-node\ntype: baseline-pin\ntitle: Node pin\nsummary: Node pin.\nkey: net-node\nbaseline: R0\nrole: implementation\nlane: as-deployed\nfirst_party: true\nrepo: shrincsnet/bitcoin-dev\ncommit: \"{COMMIT_A}\"\nobject_format: sha1\npaths:\n  src/script/p2mr.cpp: \"{BLOB_A}\"\nlicense: MIT\nfamily: A\nbip_window: R0\nconstant_time_claim: false\n---\n"
        ),
    );
    write_file(
        &tmp.0,
        "graph/code/COD-p2mr.md",
        &format!(
            "---\nid: COD-p2mr\ntype: code-location\ntitle: P2MR verifier\nsummary: P2MR code.\nauthors: [1]\ncreated: \"2026-12-01\"\nupdated: \"2026-12-01\"\nlicense: MIT\nbaseline: R0\npins:\n  - pin: PIN-R0-net-node\n    path: src/script/p2mr.cpp\n    blob: \"{BLOB_A}\"\n    lines: \"120-180\"\n    permalink: \"https://github.com/shrincsnet/bitcoin-dev/blob/{COMMIT_A}/src/script/p2mr.cpp#L120-L180\"\n---\n"
        ),
    );
    write_file(
        &tmp.0,
        "findings/FND-000111/finding.md",
        &format!(
            "---\nid: FND-000111\ntype: finding\ntitle: P2MR witness verification skips sighash flag validation\nsummary: Sighash flag skipped.\nauthors: [2]\ncreated: \"2026-12-01\"\nupdated: \"2026-12-01\"\nlicense: MIT\nfinding_type: impl-bug\ndefect_class: sighash-flag-canonicality\nclaim: Skipped.\ntargets: [COD-p2mr]\nbaseline: R0\nclaimed_severity: high\nseverity_argument: High.\nassumptions: [none]\nevidence: src\nfinder_confidence: 0.9\nprior_art: None.\ntask: TASK-000001\nlease: LSE-000111\npins: [{{ pin: PIN-R0-net-node, path: src/script/p2mr.cpp, blob: \"{BLOB_A}\", lines: \"130-165\", symbol: \"EvalChecksigP2MR\" }}]\n---\nBody.\n"
        ),
    );
    write_file(
        &tmp.0,
        "tasks/TASK-000401.md",
        &format!(
            "---\nid: TASK-000401\ntype: task\ntitle: Does P2MR witness verification enforce sighash flag bounds?\nsummary: Check P2MR sighash flag.\nauthors: [1]\ncreated: \"2026-12-02\"\nupdated: \"2026-12-02\"\nlicense: MIT\nkind: lead-research\nscope: Check EvalChecksigP2MR sighash handling.\ntargets: [COD-p2mr]\nbaseline: R0\npins: [{{ pin: PIN-R0-net-node, path: src/script/p2mr.cpp, blob: \"{BLOB_A}\", lines: \"130-170\" }}]\nskill_track: engineering\nmin_tier: T1\nslots: 1\npriority: 50\npoints_basis: by-outcome\ndeliverable: PR\nsource: maintainer\ncreated_by_pr: \"#401\"\nscope_author_maintainer: true\n---\n**Question:** Does P2MR witness verification enforce sighash flag bounds?\n"
        ),
    );

    let env = Env::with(&tmp.0, Box::new(Nobody));
    let (holder_token, other_token) = {
        let ctx = env.app.ctx(Db::hold(&env.db));
        for (id, login) in [(42, "holder"), (43, "other")] {
            ctx.db
                .run(
                    "INSERT INTO people (id, login, created_at, tier, tier_inputs, capability, updated_at) VALUES (?, ?, '2020-01-01T00:00:00.000Z', 'T2', '{}', '{\"tracks\":[\"engineering\"]}', ?)",
                    rusqlite::params![id, login, js::iso(NOW)],
                )
                .unwrap();
        }
        let at = js::iso(NOW);
        ctx.db
            .run(
                "INSERT INTO leases (id, task, slot, holder, kind, agent, issued_at, last_heartbeat_at, expires_at, hard_deadline, state, last_checkpoint_at)
                 VALUES ('LSE-000401', 'TASK-000401', 1, 42, 'lead-research', '{}', ?1, ?1, ?2, ?3, 'active', ?1)",
                rusqlite::params![at, js::iso(NOW + 3_600_000), js::iso(NOW + 86_400_000)],
            )
            .unwrap();
        ctx.db
            .run(
                "INSERT INTO lease_ids (id, lease, prefix, person, at, preallocated) VALUES ('FND-000401', 'LSE-000401', 'FND', 42, ?1, 1)",
                rusqlite::params![at],
            )
            .unwrap();
        let t1 = create_session(&ctx, 42, "contributor", "device", SessionOptions::default()).unwrap().access_token;
        let t2 = create_session(&ctx, 43, "contributor", "device", SessionOptions::default()).unwrap().access_token;
        (t1, t2)
    };

    // 1. Recover work packet: check target_loci, nearest_prior_answers, submission_skeleton, and known_template_sha256 elision.
    let (status, pkt) = http_req(&env, "GET", "/api/v1/leases/LSE-000401", "include_packet=1", Some(&holder_token), None);
    assert_eq!(status, 200, "{pkt}");
    assert!(pkt["task"]["template_text"].is_string());
    let tpl_sha = pkt["task"]["template_sha256"].as_str().unwrap().to_owned();
    assert_eq!(pkt["task"]["target_loci"][0]["path"], "src/script/p2mr.cpp");
    assert!(pkt["task"]["target_loci"][0]["permalink"].as_str().unwrap().contains("#L130-L170"));
    assert_eq!(pkt["nearest_prior_answers"][0]["id"], "FND-000111");
    assert_eq!(pkt["submission_skeleton"]["deliverable_branch"], "t/TASK-000401/000401");
    assert_eq!(pkt["submission_skeleton"]["alt_deliverable_branch"], "t/TASK-000401/LSE-000401");
    assert_eq!(pkt["submission_skeleton"]["finding_branch_pattern"], "t/TASK-000401/000401/FND-000401");
    assert_eq!(pkt["submission_skeleton"]["sweeper_stale_close_hours"], 12);
    assert_eq!(pkt["submission_skeleton"]["no_progress_release_minutes"], 150);

    let (status2, pkt_elided) = http_req(
        &env,
        "GET",
        "/api/v1/leases/LSE-000401",
        &format!("include_packet=1&known_template_sha256={tpl_sha}"),
        Some(&holder_token),
        None,
    );
    assert_eq!(status2, 200);
    assert!(pkt_elided["task"].get("template_text").is_none());
    assert_eq!(pkt_elided["task"]["template_omitted"], "matched-known-sha256");
    assert_eq!(pkt_elided["task"]["template_sha256"], tpl_sha);

    // 2. MCP validate_draft protocol 6.4 error string, commit_message trailers, and graveyard pr_title without branch.
    {
        let ctx = env.app.ctx(Db::hold(&env.db));
        let bad_branch = call_tool(
            &ctx,
            "validate_draft",
            Some(&json!({ "path": "graveyard/GRV-000999.md", "content": "---\nid: GRV-000999\n---\n", "branch": "bad-branch" })),
            &ToolCaller::default(),
        )
        .unwrap_err();
        assert!(matches!(bad_branch, ToolError::InvalidParams(ref m) if m.contains("protocol 6.4")), "{bad_branch:?}");

        let grv_draft = format!(
            "---\nid: GRV-000901\ntype: graveyard\ntitle: Sighash check holds under standard flags\nsummary: Cites FND-000111.\nauthors: [42]\nagent:\n  tool: claude-code\n  model: claude-opus-5-5\n  autonomy: supervised\n  operator_reviewed: true\n  protocol_version: \"0.3.13\"\n  guardrail_encountered: false\ncreated: \"{today}\"\nupdated: \"{today}\"\nlicense: MIT\nkind: null-result\nreason_code: claim-survived\nsubject: COD-p2mr\ntask: TASK-000401\nlease: LSE-000401\nwhat_was_tried: Checked flags.\nwhere_it_broke: Enforced.\nreusable_parts: Flag check.\nboundary_tested:\n  condition: Sighash byte\n  held_under: Standard relay\n  untested_beyond: Non-standard consensus\nreusable_claims:\n  - pin_index: 0\n    lines: \"135-145\"\n    kind: invariant\n    fact: \"Standardness check rejects unknown sighash flags.\"\npins:\n  - pin: PIN-R0-net-node\n    path: src/script/p2mr.cpp\n    blob: \"{BLOB_A}\"\n    lines: \"135-145\"\n    permalink: \"https://github.com/shrincsnet/bitcoin-dev/blob/{COMMIT_A}/src/script/p2mr.cpp#L135-L145\"\nlinks:\n  - type: about\n    target: COD-p2mr\n  - type: cites\n    target: FND-000111\n---\nChecked and cites FND-000111.\n"
        );
        let vd_bad = call_json(
            &ctx,
            "validate_draft",
            json!({
                "path": "graveyard/GRV-000901.md",
                "content": grv_draft,
                "pr_title": "GRV-000901: wrong graveyard title prefix",
                "commit_message": "Subject without trailers"
            }),
        );
        let rules: Vec<&str> = vd_bad["issues"].as_array().unwrap().iter().filter_map(|i| i["rule"].as_str()).collect();
        assert!(rules.contains(&"pr.title"), "graveyard pr_title without branch must check deliverable title format: {rules:?}");
        assert!(rules.contains(&"pr.trailers"), "missing commit trailers must fail pr.trailers: {rules:?}");
    }

    // 3. POST /api/v1/leases/:id/presubmit (no Idempotency-Key header!): 401 unauth, 404 non-holder, catches unreserved GRV-000901, then passes once reserved!
    let grv_draft = format!(
        "---\nid: GRV-000901\ntype: graveyard\ntitle: Sighash check holds under standard flags\nsummary: Cites FND-000111.\nauthors: [42]\nagent:\n  tool: claude-code\n  model: claude-opus-5-5\n  autonomy: supervised\n  operator_reviewed: true\n  protocol_version: \"0.3.13\"\n  guardrail_encountered: false\ncreated: \"{today}\"\nupdated: \"{today}\"\nlicense: MIT\nkind: null-result\nreason_code: claim-survived\nsubject: COD-p2mr\nbaseline: R0\ntask: TASK-000401\nlease: LSE-000401\nwhat_was_tried: Checked flags.\nwhere_it_broke: Enforced.\nreusable_parts: Flag check.\nboundary_tested:\n  condition: Sighash byte\n  held_under: Standard relay\n  untested_beyond: Non-standard consensus\nreusable_claims:\n  - pin_index: 0\n    lines: \"135-145\"\n    kind: invariant\n    fact: \"Standardness check rejects unknown sighash flags.\"\npins:\n  - pin: PIN-R0-net-node\n    path: src/script/p2mr.cpp\n    blob: \"{BLOB_A}\"\n    lines: \"135-145\"\n    permalink: \"https://github.com/shrincsnet/bitcoin-dev/blob/{COMMIT_A}/src/script/p2mr.cpp#L135-L145\"\nlinks:\n  - type: about\n    target: COD-p2mr\n  - type: cites\n    target: FND-000111\n---\nChecked and cites FND-000111.\n"
    );
    let (s_unauth, _) = http_req(&env, "POST", "/api/v1/leases/LSE-000401/presubmit", "", None, Some(json!({ "path": "graveyard/GRV-000901.md", "content": grv_draft })));
    assert_eq!(s_unauth, 401);
    let (s_other, _) = http_req(&env, "POST", "/api/v1/leases/LSE-000401/presubmit", "", Some(&other_token), Some(json!({ "path": "graveyard/GRV-000901.md", "content": grv_draft })));
    assert_eq!(s_other, 404);

    let valid_pr_body = "## Record\n```yaml\ntask: TASK-000401\nlease: LSE-000401\n```\n- [x] No writes outside the `shrincsnet` organisation\n";
    let valid_commit = "TASK-000401 lead-research: sighash check holds\n\nAgent: claude-code/claude-opus-5-5\nTask: TASK-000401\nSigned-off-by: Holder <42+holder@users.noreply.github.com>";

    let (s_unres, res_unres) = http_req(
        &env,
        "POST",
        "/api/v1/leases/LSE-000401/presubmit",
        "",
        Some(&holder_token),
        Some(json!({
            "path": "graveyard/GRV-000901.md",
            "content": grv_draft,
            "pr_title": "TASK-000401 lead-research: sighash check holds",
            "pr_body": valid_pr_body,
            "commit_message": valid_commit
        })),
    );
    assert_eq!(s_unres, 200, "{res_unres}");
    assert_eq!(res_unres["ok"], false);
    assert!(
        res_unres["issues"].as_array().unwrap().iter().any(|i| i["rule"] == "id.not-reserved"),
        "expected id.not-reserved before GRV reservation: {res_unres}"
    );

    // Reserve GRV-000901 to holder 42 and re-run presubmit -> ok: true!
    {
        let ctx = env.app.ctx(Db::hold(&env.db));
        ctx.db
            .run(
                "INSERT INTO lease_ids (id, lease, prefix, person, at, preallocated) VALUES ('GRV-000901', 'LSE-000401', 'GRV', 42, ?1, 0)",
                rusqlite::params![js::iso(NOW)],
            )
            .unwrap();
    }
    let (s_ok, res_ok) = http_req(
        &env,
        "POST",
        "/api/v1/leases/LSE-000401/presubmit",
        "",
        Some(&holder_token),
        Some(json!({
            "path": "graveyard/GRV-000901.md",
            "content": grv_draft,
            "pr_title": "TASK-000401 lead-research: sighash check holds",
            "pr_body": valid_pr_body,
            "commit_message": valid_commit
        })),
    );
    assert_eq!(s_ok, 200, "{res_ok}");
    assert_eq!(res_ok["ok"], true, "expected clean presubmit pass: {res_ok}");
    assert_eq!(res_ok["lease_bound"]["effective_branch"], "t/TASK-000401/000401");
}
