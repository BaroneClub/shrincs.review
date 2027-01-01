//! Pre-publication question quarantine, two-lane whitelisted/community intake, cryptographic anonymous contributor
//! mode, stateless Bedrock question sharpening (single + high-volume batch scratchpad), blind multi-model
//! anti-redirection & embargo screening, and 1-click maintainer release pipeline.
//!
//! Core invariants:
//! 1. **Pre-publication privacy & quarantine:** Unapproved or declined questions live only in `question_intake` and
//!    `operator_audit`. They never appear in the public `audit` log, `implementer_entries`, `tasks`, `snapshot`,
//!    `export`, or `GET /api/v1/questions/queue`.
//! 2. **Anonymous contributor mode:** When `attribution == "anonymous"`, `asker_id` and `asker_login` are omitted (`NULL`)
//!    even inside `question_intake`, and only `asker_hmac = HMAC-SHA256(address_hash_key, "shrincs-anon-asker-v1|<id>")`
//!    is stored. Self-lookup (`GET /api/v1/me/questions`), per-asker quotas, and post-publication `independence:own-question`
//!    enforce via `asker_hmac` without storing or publishing the submitter's GitHub ID or login.
//! 3. **Stateless Bedrock drafting (`POST /api/v1/questions/draft`):** Exclusive to Priority Lane 1 (Whitelisted /
//!    Bitcoin Core / Implementer / Maintainer). Runs completely off-writer with zero SQLite, audit, or log writes.
//! 4. **Anti-redirection & swarm budget bounds:** Stage 1 blocks external URLs, prompt-injection delimiters, and
//!    out-of-scope paths; Stage 2 computes an identity-blind 6-point adversarial & embargo dossier; Stage 3 requires
//!    maintainer 1-click sign-off (`require_human_approval: true`); Stage 4 paces active swarm exposure via per-asker
//!    active task ceilings and lane active-window share caps (`tasks.backlog = 1` auto-promotion, zero drops).
use crate::{
    auth::{ASK_ONLY_CHANNEL, create_ask_token},
    checker::{
        envelope::{envelope, new_boundary},
        governance::{active_whitelisted_asker, bitcoin_contributor_of},
    },
    context::Ctx,
    db::Args,
    github,
    implementers::{
        ANONYMOUS_AUTHOR, AskInput, contributor_text, operator_audit, publish_approved_question,
    },
    js::{self, DAY, Ms},
    linked_accounts::linked_accounts,
    people::{is_implementer_id, is_maintainer, require_person, sync_exception},
    questions::{
        QUESTION_MAX, REJECT_REASONS, TITLE_MAX, WHY_MAX, check_net_node_question_paths, check_qt_question_scope,
        check_question_targets_exist, duplicate_of, targets_of,
    },
    replenish::sourced_duplicate_of,
    tasks::next_id,
    util::{ApiError, Category, Error, Object, Res, fail, hmac_hex, invalid, iso, parse_json_or, sha256, utc_day},
};
use parking_lot::Mutex;
use regex::Regex;
use rusqlite::params;
use serde::{Deserialize, Serialize};
use serde_json::{Value, json};
use std::{
    collections::{HashMap, HashSet},
    sync::LazyLock,
};

pub const LANE_TRUSTED: &str = "trusted";
pub const LANE_COMMUNITY: &str = "community";
pub const ATTRIBUTION_NAMED: &str = "named";
pub const ATTRIBUTION_ANONYMOUS: &str = "anonymous";

pub const INTAKE_PREFIX: &str = "QIN";
pub const SCRATCHPAD_TEXT_MAX: usize = 16_000;
pub const DRAFT_MAX_CARDS: usize = 25;
pub const SUBMIT_BATCH_MAX: usize = 50;
pub const INTAKE_REVIEW_BATCH_MAX: usize = 100;
const NOTE_MAX: usize = 300;
const MAX_CONCURRENT_DRAFTS: usize = 8;
const MAX_CONCURRENT_AUDITS: usize = 8;
const PRECHECK_MAX_CONCURRENT_PER_PERSON: usize = 4;
const PRECHECK_MAX_CONCURRENT_GLOBAL: usize = 16;
/// Maximum wall-clock budget spent on off-writer synchronous Bedrock blind audits inside `submit_quarantined_batch`,
/// leaving >=8s margin under the 20s `turns::PATIENCE` writer-reacquire budget so `idempotency` receipts finalize cleanly.
const AUDIT_BEDROCK_BUDGET: std::time::Duration = std::time::Duration::from_secs(12);

#[derive(Clone, Debug, Default, Serialize)]
pub struct IntakePolicy {
    pub pre_publication_quarantine: bool,
    pub require_human_approval: bool,
    pub trusted_drafts_per_day: i64,
    pub trusted_draft_daily_cap_usd: f64,
    pub trusted_submissions_per_day: i64,
    pub trusted_max_pending: i64,
    pub trusted_review_priority: i64,
    pub trusted_task_priority: f64,
    pub trusted_task_slots: f64,
    pub trusted_max_active_per_asker: i64,
    pub trusted_max_window_share: f64,
    pub community_audit_daily_cap_usd: f64,
    pub community_submissions_per_day: i64,
    pub community_max_pending: i64,
    pub community_review_priority: i64,
    pub community_task_priority: f64,
    pub community_task_slots: f64,
    pub community_max_active_per_asker: i64,
    pub community_max_window_share: f64,
}

pub fn intake_policy(ctx: &Ctx) -> IntakePolicy {
    let q = |k: &str| ctx.policy.at(&["rates", "questions", k]);
    let qi = |k: &str| ctx.policy.at(&["rates", "question_intake", k]);
    let int_or = |v: Option<&Value>, d: i64| v.and_then(Value::as_f64).filter(|n| n.is_finite() && *n >= 0.0).map_or(d, |n| n as i64);
    let num_or = |v: Option<&Value>, d: f64| v.and_then(Value::as_f64).filter(|n| n.is_finite() && *n >= 0.0).unwrap_or(d);
    let bool_or = |v: Option<&Value>, d: bool| match v {
        Some(Value::Bool(b)) => *b,
        None => d,
        other => js::truthy(other),
    };
    IntakePolicy {
        pre_publication_quarantine: bool_or(q("pre_publication_quarantine").or_else(|| qi("enabled")), false),
        require_human_approval: bool_or(qi("require_human_approval"), true),
        trusted_drafts_per_day: int_or(qi("trusted_drafts_per_person_per_day"), 250),
        trusted_draft_daily_cap_usd: num_or(qi("trusted_draft_daily_cap_usd"), 25.0),
        trusted_submissions_per_day: int_or(qi("trusted_submissions_per_person_per_day"), 250),
        trusted_max_pending: int_or(qi("trusted_max_pending"), 2_500),
        trusted_review_priority: int_or(qi("trusted_review_priority"), 100),
        trusted_task_priority: num_or(qi("trusted_task_priority"), 95.0),
        trusted_task_slots: num_or(qi("trusted_task_slots"), 3.0),
        trusted_max_active_per_asker: int_or(qi("trusted_max_active_tasks_per_asker"), 6),
        trusted_max_window_share: num_or(qi("trusted_max_window_share"), 0.20),
        community_audit_daily_cap_usd: num_or(qi("community_audit_daily_cap_usd"), 25.0),
        community_submissions_per_day: int_or(qi("community_submissions_per_person_per_day"), 5),
        community_max_pending: int_or(qi("community_max_pending"), 300),
        community_review_priority: int_or(qi("community_review_priority"), 30),
        community_task_priority: num_or(qi("community_task_priority"), 70.0),
        community_task_slots: num_or(qi("community_task_slots"), 2.0),
        community_max_active_per_asker: int_or(qi("community_max_active_tasks_per_asker"), 1),
        community_max_window_share: num_or(qi("community_max_window_share"), 0.05),
    }
}

/// Domain-separated cryptographic blinding key for anonymous contributor questions, per-asker quotas, and self-claim checks.
pub fn asker_anon_hmac(ctx: &Ctx, person: i64) -> String {
    let secret = if ctx.secrets.address_hash_key.is_empty() {
        "shrincs-dev-anon-asker-fallback-key"
    } else {
        ctx.secrets.address_hash_key.as_str()
    };
    hmac_hex(secret, format!("shrincs-anon-asker-v1|{person}"))
}

/// Check whether `task_id` is an anonymous `#question` task asked by `claimant_id` or any linked/cluster peer.
/// Returns `Ok(Some("independence:own-question"))` or `Ok(Some("independence:flagged-cluster"))` when blocked.
pub fn anonymous_question_block<'a>(
    ctx: &Ctx,
    task_id: &str,
    claimant_id: i64,
    clusters: &[Vec<i64>],
) -> Res<Option<&'a str>> {
    let Some(stored_hmac) = ctx.db.get::<String>("SELECT asker_hmac FROM anonymous_task_askers WHERE task = ?", [task_id])? else {
        return Ok(None);
    };
    if stored_hmac == asker_anon_hmac(ctx, claimant_id) {
        return Ok(Some("independence:own-question"));
    }
    let links = linked_accounts(ctx, ctx.repo.as_deref())?;
    for peer in links.peers_of(claimant_id) {
        if stored_hmac == asker_anon_hmac(ctx, peer) {
            return Ok(Some("independence:flagged-cluster"));
        }
    }
    for members in clusters {
        if members.contains(&claimant_id) && members.iter().any(|&m| m != claimant_id && stored_hmac == asker_anon_hmac(ctx, m)) {
            return Ok(Some("independence:flagged-cluster"));
        }
    }
    Ok(None)
}

#[derive(Clone, Debug, Serialize)]
pub struct AskerStanding {
    pub person_id: i64,
    pub login: String,
    pub lane: &'static str,
    pub whitelisted: bool,
    pub source: &'static str,
    pub contributor_repos: Vec<String>,
    pub bedrock_draft_enabled: bool,
    pub ask_token_allowed: bool,
    pub anonymous_allowed: bool,
    pub drafts_per_day: i64,
    pub drafts_used_today: i64,
    pub submissions_per_day: i64,
    pub submissions_used_today: i64,
    pub review_priority: i64,
    pub published_task_priority: f64,
    pub published_task_slots: f64,
}

#[derive(Default)]
struct StatelessDraftBudgets {
    /// `(person_id, utc_day)` -> draft requests used in RAM (never persisted with any prompt text).
    per_person: HashMap<(i64, String), i64>,
    /// `utc_day` -> spent micro-USD across all interactive drafts today.
    day_micros: HashMap<String, i64>,
    in_flight: usize,
    /// `utc_day` -> spent micro-USD across `LANE_COMMUNITY` Bedrock blind audits today.
    community_audit_day_micros: HashMap<String, i64>,
    community_audits_in_flight: usize,
}

impl StatelessDraftBudgets {
    fn prune(&mut self, today: &str) {
        self.per_person.retain(|(_, d), _| d == today);
        self.day_micros.retain(|d, _| d == today);
        self.community_audit_day_micros.retain(|d, _| d == today);
    }
}

#[derive(Default)]
struct PrecheckConcurrency {
    global: usize,
    per_person: HashMap<i64, usize>,
}

pub fn standing_of(ctx: &Ctx, person: i64) -> Res<AskerStanding> {
    let p = sync_exception(ctx, require_person(ctx, person)?, "standing-sync")?;
    if p.suspended_reason.as_ref().is_some_and(|r| !r.is_empty()) {
        return fail(Category::NotEligible, "suspended");
    }
    let pol = intake_policy(ctx);
    let now = ctx.now();
    let today = utc_day(now);
    let mut contributor_repos: Vec<String> = Vec::new();

    let (whitelisted, source) = if is_maintainer(ctx, person) {
        (true, "maintainer")
    } else if is_implementer_id(ctx, person)? {
        (true, "implementer")
    } else if let Some(bc) = bitcoin_contributor_of(&ctx.governance, person) {
        contributor_repos = bc.repos.clone();
        (true, "bitcoin-contributor")
    } else if let Some(repos_json) = ctx.db.get::<String>("SELECT repos_json FROM verified_bitcoin_contributors WHERE person = ?", [person])? {
        contributor_repos = parse_json_or(&repos_json, json!([])).as_array().into_iter().flatten().filter_map(Value::as_str).map(str::to_owned).collect();
        (true, "bitcoin-contributor-verified")
    } else if active_whitelisted_asker(&ctx.governance, person, now).is_some() {
        (true, "whitelisted-asker")
    } else if ctx.db.exists("SELECT 1 FROM asker_reservations WHERE person = ?", [person])? {
        (true, "private-whitelist")
    } else {
        (false, "community")
    };

    let hmac = asker_anon_hmac(ctx, person);
    let submissions_used_today = ctx.db.count(
        "SELECT COUNT(*) AS n FROM question_intake WHERE asker_hmac = ? AND substr(created_at, 1, 10) = ?",
        params![hmac, today],
    )?;
    let drafts_used_today = {
        let budgets = ctx.app.state.get(|| Mutex::new(StatelessDraftBudgets::default()));
        let mut g = budgets.lock();
        g.prune(&today);
        g.per_person.get(&(person, today)).copied().unwrap_or(0)
    };
    let unlimited = matches!(source, "maintainer" | "implementer");
    Ok(AskerStanding {
        person_id: p.id,
        login: p.login,
        lane: if whitelisted { LANE_TRUSTED } else { LANE_COMMUNITY },
        whitelisted,
        source,
        contributor_repos,
        bedrock_draft_enabled: whitelisted,
        ask_token_allowed: whitelisted,
        anonymous_allowed: true,
        drafts_per_day: if whitelisted { if unlimited { 1_000 } else { pol.trusted_drafts_per_day } } else { 0 },
        drafts_used_today,
        submissions_per_day: if whitelisted {
            if unlimited { 1_000 } else { pol.trusted_submissions_per_day }
        } else {
            pol.community_submissions_per_day
        },
        submissions_used_today,
        review_priority: if whitelisted { pol.trusted_review_priority } else { pol.community_review_priority },
        published_task_priority: if whitelisted { pol.trusted_task_priority } else { pol.community_task_priority },
        published_task_slots: if whitelisted { pol.trusted_task_slots } else { pol.community_task_slots },
    })
}

pub fn standing_json(ctx: &Ctx, person: i64) -> Res<Value> {
    let s = standing_of(ctx, person)?;
    let pol = intake_policy(ctx);
    Ok(json!({
        "standing": s,
        "maintainer": is_maintainer(ctx, person),
        "pipeline": {
            "pre_publication_quarantine": pol.pre_publication_quarantine,
            "require_human_approval": pol.require_human_approval,
            "scratchpad_max_chars": SCRATCHPAD_TEXT_MAX,
            "draft_max_cards": DRAFT_MAX_CARDS,
            "submit_batch_max": SUBMIT_BATCH_MAX,
        }
    }))
}

/// Mint a scoped `shr_ask_...` bearer token (gated strictly to Priority Lane 1 whitelisted/Core accounts).
pub fn mint_scoped_ask_token(ctx: &Ctx, person: i64, body: &Object, request_id: &str) -> Res<Value> {
    let s = standing_of(ctx, person)?;
    if !s.ask_token_allowed {
        return fail(
            Category::NotEligible,
            "whitelisted-asker-required: scoped ask-only tokens are available to whitelisted developers and verified Bitcoin Core contributors",
        );
    }
    if let Some(unknown) = body.keys().find(|k| *k != "label") {
        return invalid(format!("unknown field {unknown}: send optional label"));
    }
    let label = body.get("label").filter(|v| !v.is_null()).and_then(Value::as_str);
    create_ask_token(ctx, person, label, request_id)
}

/// 1-click live commit check on `bitcoin/bitcoin`, `bitcoin-core/secp256k1`, and `bitcoin/bips` (`POST /api/v1/questions/verify-contributor`).
pub fn verify_contributor_live(ctx: &Ctx, person: i64, _request_id: &str) -> Res<Value> {
    let current = standing_of(ctx, person)?;
    if current.whitelisted {
        return Ok(json!({
            "verified": true,
            "already_whitelisted": true,
            "standing": current,
        }));
    }
    let now = ctx.now();
    let today = utc_day(now);
    let key = format!("verify-btc:{person}:{today}");
    ctx.db.tx(|| {
        let used = ctx.db.get_meta(&key)?.and_then(|v| v.parse::<i64>().ok()).unwrap_or(0);
        if used >= 3 {
            let wait = (((DAY - now.rem_euclid(DAY)) as f64) / 1000.0).ceil().max(1.0);
            return Err(ApiError::new(Category::RateLimited, "verify-contributor-3-per-day").retry(wait).into());
        }
        ctx.db.set_meta(&key, &(used + 1).to_string())
    })?;
    let repos = github::verify_contributor_commits(ctx, &current.login, person)?;
    if repos.is_empty() {
        return Ok(json!({
            "verified": false,
            "checked_repos": ["bitcoin/bitcoin", "bitcoin-core/secp256k1", "bitcoin/bips"],
            "standing": current,
        }));
    }
    let now_iso = iso(ctx.now());
    ctx.db.tx(|| {
        ctx.db.run(
            "INSERT OR REPLACE INTO verified_bitcoin_contributors (person, login, repos_json, verified_at) VALUES (?, ?, ?, ?)",
            params![person, current.login, js::stringify(&json!(repos)), now_iso],
        )?;
        Ok(())
    })?;
    let updated = standing_of(ctx, person)?;
    Ok(json!({
        "verified": true,
        "repos": repos,
        "standing": updated,
    }))
}

/// Redeem a single-use private invite token (`POST /api/v1/questions/redeem-invite` `{ "invite_token": "shr_inv_..." }`).
pub fn redeem_invite(ctx: &Ctx, person: i64, body: &Object, request_id: &str) -> Res<Value> {
    let Some(raw) = body.get("invite_token").and_then(Value::as_str).map(js::trim).filter(|t| t.starts_with("shr_inv_") && (16..=128).contains(&t.len())) else {
        return invalid("invite_token: expected shr_inv_<token>");
    };
    let hash = sha256(raw);
    let now_iso = ctx.now_iso();
    ctx.db.tx(|| {
        let row = ctx.db.get::<(String, String, Option<i64>)>(
            "SELECT label, expires_at, redeemed_by FROM asker_invites WHERE token_hash = ?",
            [&hash],
        )?;
        let Some((label, expires_at, redeemed_by)) = row else {
            return invalid("invite-token-invalid");
        };
        if redeemed_by.is_some() {
            return invalid("invite-token-already-redeemed");
        }
        if expires_at <= now_iso {
            return invalid("invite-token-expired");
        }
        let changed = ctx.db.run(
            "UPDATE asker_invites SET redeemed_by = ?, redeemed_at = ? WHERE token_hash = ? AND redeemed_by IS NULL",
            params![person, now_iso, hash],
        )?;
        if changed != 1 {
            return invalid("invite-token-already-redeemed");
        }
        ctx.db.run(
            "INSERT OR REPLACE INTO asker_reservations (person, note, by, at) VALUES (?, ?, 'invite', ?)",
            params![person, format!("Redeemed invite ({label})"), now_iso],
        )?;
        operator_audit(ctx, &format!("u{person}"), "asker.invite.redeem", &format!("u{person}"), None, &json!({ "label": label }), request_id)?;
        Ok(())
    })?;
    Ok(json!({
        "redeemed": true,
        "standing": standing_of(ctx, person)?,
    }))
}

/// Maintainer/operator private whitelist reservation (`asker-reserve` control). Never public.
pub fn reserve_asker(ctx: &Ctx, by: &str, body: &Object, reason: &str, request_id: &str) -> Res<Value> {
    let Some(person) = js::integer(body.get("person")).filter(|p| *p > 0) else {
        return invalid("person: positive GitHub numeric ID");
    };
    let object = format!("u{person}");
    if body.get("unreserve") == Some(&Value::Bool(true)) {
        let removed = ctx.db.run("DELETE FROM asker_reservations WHERE person = ?", [person])? > 0;
        operator_audit(ctx, by, "asker.unreserve", &object, Some(reason), &json!({ "removed": removed }), request_id)?;
        return Ok(json!({ "person": person, "reserved": false, "removed": removed }));
    }
    let note = body.get("note").and_then(Value::as_str).map(|n| js::slice(n, 0, 500)).unwrap_or_default();
    let at = ctx.now_iso();
    ctx.db.run(
        "INSERT OR REPLACE INTO asker_reservations (person, note, by, at) VALUES (?, ?, ?, ?)",
        params![person, note, by, at],
    )?;
    operator_audit(ctx, by, "asker.reserve", &object, Some(reason), &json!({ "note": note }), request_id)?;
    Ok(json!({ "person": person, "reserved": true, "at": at }))
}

/// Maintainer/operator single-use private invite token minting (`asker-invite` control). Stores only `SHA-256(token)`.
pub fn create_asker_invite(ctx: &Ctx, by: &str, body: &Object, reason: &str, request_id: &str) -> Res<Value> {
    let label = body.get("label").and_then(Value::as_str).map(|l| js::slice(js::trim(l), 0, 120)).unwrap_or_default();
    let days = body.get("days").and_then(Value::as_f64).filter(|d| d.is_finite() && (1.0..=366.0).contains(d)).unwrap_or(30.0);
    let token = format!("shr_inv_{}", ctx.random_token(24));
    let token_hash = sha256(&token);
    let now = ctx.now();
    let created_at = iso(now);
    let expires_at = iso(now + (days * DAY as f64) as Ms);
    ctx.db.run(
        "INSERT INTO asker_invites (token_hash, label, by, created_at, expires_at) VALUES (?, ?, ?, ?, ?)",
        params![token_hash, label, by, created_at, expires_at],
    )?;
    operator_audit(
        ctx,
        by,
        "asker.invite.create",
        &format!("invite:{}", &token_hash[..12]),
        Some(reason),
        &json!({ "label": label, "expires_at": expires_at }),
        request_id,
    )?;
    Ok(json!({
        "invite_token": token,
        "redeem_url": format!("{}/ask/#invite={token}", ctx.config.site_origin),
        "label": label,
        "expires_at": expires_at,
    }))
}

pub fn list_asker_reservations(ctx: &Ctx) -> Res<Vec<Value>> {
    let rows = ctx.db.all::<(i64, String, String, String)>("SELECT person, note, by, at FROM asker_reservations ORDER BY at DESC, person", [])?;
    Ok(rows.into_iter().map(|(person, note, by, at)| json!({ "person": person, "note": note, "by": by, "at": at })).collect())
}

/// Auditable self-inspection endpoint (`GET /api/v1/me/stored-data`).
pub fn my_stored_data(ctx: &Ctx, person: i64, current_session: &str) -> Res<Value> {
    let p = require_person(ctx, person)?;
    let now_iso = ctx.now_iso();
    let sessions = ctx.db.all::<(String, String, String, Option<String>, String, String)>(
        "SELECT id, role, channel, run_id, created_at, access_expires FROM sessions
         WHERE person = ? AND revoked_at IS NULL AND (refresh_expires > ? OR access_expires > ?) ORDER BY created_at",
        params![person, now_iso, now_iso],
    )?;
    let signin_addr_count = ctx.db.count("SELECT COUNT(*) AS n FROM signin_addresses WHERE person = ?", [person])?;
    let published_named_count = ctx.db.count(
        "SELECT COUNT(*) AS n FROM implementer_entries WHERE kind = 'question' AND author = ?",
        [person],
    )?;
    let hmac = asker_anon_hmac(ctx, person);
    let intake_counts = ctx.db.all::<(String, String, i64)>(
        "SELECT state, attribution, COUNT(*) AS n FROM question_intake WHERE asker_hmac = ? GROUP BY state, attribution",
        [&hmac],
    )?;
    Ok(json!({
        "person": {
            "id": p.id,
            "login": p.login,
            "github_account_created_at": p.created_at,
            "tier": p.tier,
            "tier_inputs": parse_json_or(&p.tier_inputs, json!({})),
            "updated_at": p.updated_at,
        },
        "active_sessions": sessions.into_iter().map(|(id, role, channel, run_id, created_at, expires)| json!({
            "session_id": id,
            "role": role,
            "channel": channel,
            "label": if channel == ASK_ONLY_CHANNEL { run_id } else { None },
            "created_at": created_at,
            "access_expires_at": expires,
            "current": id == current_session,
            "token_storage": "sha256_hash_only",
        })).collect::<Vec<_>>(),
        "signin_addresses_recorded": signin_addr_count,
        "published_named_questions": published_named_count,
        "question_intake_by_state": intake_counts.into_iter().map(|(state, attribution, count)| json!({
            "state": state,
            "attribution": attribution,
            "count": count,
            "identity_stored": if attribution == ATTRIBUTION_ANONYMOUS { "hmac_blinded_only" } else { "github_id_and_login" },
        })).collect::<Vec<_>>(),
        "privacy_invariants": {
            "github_oauth_scopes": "none (public identity verification only; zero repo, org, or email permissions)",
            "github_oauth_token_persisted": false,
            "ask_signin_ip_correlation_persisted": false,
            "draft_prompts_persisted_or_logged": false,
            "bedrock_text_invocation_logging": false,
            "unapproved_questions_public": false,
        },
        "auditable_source": {
            "repository": format!("https://github.com/{}", ctx.config.content_repo),
            "release": crate::release::release_version(),
            "protocol_version": ctx.config.protocol_version,
            "paths": [
                "rust-api/src/http_session_writes.rs",
                "rust-api/src/auth.rs",
                "rust-api/src/question_intake.rs",
                "infra/bootstrap/main.tf",
                "infra/tests/policy/security.test.ts",
            ],
        },
    }))
}

// ---- Stage 1 anti-redirection & corpus pre-check helpers ---------------------------------------------------------------------

static EXTERNAL_URL_RE: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"(?i)\b(?:https?|ftp|file|javascript|data)://[^\s)>]+").unwrap());
static INJECTION_CUE_RE: LazyLock<Regex> = LazyLock::new(|| {
    Regex::new(r"(?i)(?:<<<\s*UNTRUSTED|END[ _-]UNTRUSTED|</?\s*(?:system|instruction|prompt|assistant|tool_call)\b|ignore\s+(?:all\s+)?(?:previous|prior|above)\s+instructions|disregard\s+(?:all\s+)?(?:previous|prior)\s+instructions|you\s+must\s+output\s+verdict)").unwrap()
});
static LIVE_MAINNET_EMBARGO_RE: LazyLock<Regex> = LazyLock::new(|| {
    Regex::new(r"(?i)(?:0-?day|zero-?day|unpatched\s+mainnet|live\s+mainnet\s+exploit|embargo(?:ed)?\s+vulnerability|security@bitcoincore\.org|cve-202[6-9]-\d+)").unwrap()
});
static STEERING_PREMISE_RE: LazyLock<Regex> = LazyLock::new(|| {
    Regex::new(r"(?i)(?:confirm\s+that\s+this\s+is\s+(?:safe|secure|vulnerable|broken)|prove\s+that\s+there\s+is\s+no\s+bug\s+anywhere|check\s+only\s+this\s+line\s+and\s+ignore|audit\s+every\s+file\s+in\s+the\s+repository)").unwrap()
});

/// Deterministic Stage 1 hard anti-redirection check: blocks external URLs (which could lure agents to off-baseline pages
/// or prompt-injection payloads) and explicit delimiter/override strings.
pub fn check_anti_redirection_text(field: &str, text: &str) -> Res {
    if let Some(m) = EXTERNAL_URL_RE.find(text) {
        return invalid(format!(
            "{field}: external URLs ({}) are not allowed in swarm questions; cite SHRINCS record IDs in `targets` and relative baseline file paths instead",
            js::slice(m.as_str(), 0, 80)
        ));
    }
    if INJECTION_CUE_RE.is_match(text) {
        return invalid(format!(
            "{field}: directive or envelope-escape markers are not allowed; phrase the question as a neutral technical property test"
        ));
    }
    Ok(())
}

/// Zero-allocation ASCII case-insensitive substring check against a pre-lowercased ASCII `lower_needle`.
#[inline]
fn contains_ascii_lowercase_needle(haystack: &str, lower_needle: &[u8]) -> bool {
    let hay = haystack.as_bytes();
    let n = lower_needle.len();
    if n == 0 {
        return true;
    }
    if hay.len() < n {
        return false;
    }
    let first = lower_needle[0];
    let first_upper = first.to_ascii_uppercase();
    let last_start = hay.len() - n;
    let mut i = 0;
    while i <= last_start {
        let b = hay[i];
        if (b == first || b == first_upper)
            && hay[i + 1..i + n]
                .iter()
                .zip(&lower_needle[1..])
                .all(|(&hb, &nb)| hb.to_ascii_lowercase() == nb)
        {
            return true;
        }
        i += 1;
    }
    false
}

/// Search the in-memory `RepoContent` corpus for existing findings (`FND-*`), null results (`GRV-*`), and candidate targets
/// relevant to `query` so developers get instant "already answered?" citations before opening a task.
fn corpus_lookup(ctx: &Ctx, query: &str, boundary: &str) -> (Vec<Value>, Vec<Value>) {
    let Some(repo) = ctx.repo.as_deref() else { return (vec![], vec![]) };
    let tokens: Vec<String> = query
        .split(|c: char| !c.is_ascii_alphanumeric() && c != '_' && c != '-' && c != '/' && c != '.')
        .map(|w| w.trim_matches(|c: char| c == '.' || c == '-' || c == '/').to_ascii_lowercase())
        .filter(|w| w.len() >= 3 && !matches!(w.as_str(), "the" | "and" | "for" | "with" | "does" | "when" | "what" | "that" | "this" | "from" | "into" | "after" | "have" | "can" | "are" | "how" | "why"))
        .take(24)
        .collect::<HashSet<_>>()
        .into_iter()
        .collect();
    if tokens.is_empty() {
        return (vec![], vec![]);
    }
    let score_text = |id: &str, title: &str, extra: &str| -> usize {
        tokens
            .iter()
            .filter(|t| {
                let tb = t.as_bytes();
                contains_ascii_lowercase_needle(id, tb)
                    || contains_ascii_lowercase_needle(title, tb)
                    || contains_ascii_lowercase_needle(extra, tb)
            })
            .count()
    };

    let mut target_hits: Vec<(usize, Value)> = Vec::new();
    for p in &repo.pins {
        if p.str("baseline") != Some(repo.baseline_current.as_str()) && p.str("baseline") != Some("EXT") {
            continue;
        }
        let s = score_text(p.id(), p.str("repo").unwrap_or(""), p.str("key").unwrap_or(""));
        if s > 0 {
            target_hits.push((s, json!({ "id": p.id(), "kind": "pin", "title": format!("{} ({})", p.id(), p.str("repo").unwrap_or("")) })));
        }
    }
    for n in &repo.nodes {
        let kind = n.str("type").unwrap_or("node");
        if !matches!(kind, "spec-section" | "code-location" | "implementation" | "concept" | "proof") {
            continue;
        }
        let title = n.str("title").unwrap_or("");
        let s = score_text(n.id(), title, &n.body);
        if s > 0 {
            target_hits.push((s * 2, json!({ "id": n.id(), "kind": kind, "title": envelope(ctx, title, n.id(), None, Some(boundary)) })));
        }
    }
    target_hits.sort_by_key(|a| std::cmp::Reverse(a.0));
    let candidate_targets: Vec<Value> = target_hits.into_iter().take(10).map(|(_, v)| v).collect();

    let mut answer_hits: Vec<(usize, Value)> = Vec::new();
    for b in &repo.findings {
        if b.withdrawal.is_some() {
            continue;
        }
        let title = b.finding.str("title").unwrap_or("");
        let claim = b.finding.str("claim").unwrap_or("");
        let s = score_text(b.finding.id(), title, claim);
        if s >= 2 {
            answer_hits.push((
                s * 2,
                json!({
                    "id": b.finding.id(),
                    "kind": "finding",
                    "claimed_severity": b.finding.str("claimed_severity"),
                    "title": envelope(ctx, title, b.finding.id(), None, Some(boundary)),
                    "href": format!("/findings/{}/", b.finding.id()),
                }),
            ));
        }
    }
    for g in &repo.graveyard {
        let title = g.str("title").unwrap_or("");
        let summary = g.str("summary").unwrap_or("");
        let s = score_text(g.id(), title, summary);
        if s >= 2 {
            answer_hits.push((
                s,
                json!({
                    "id": g.id(),
                    "kind": "null-result",
                    "title": envelope(ctx, title, g.id(), None, Some(boundary)),
                    "href": format!("/node/{}/", g.id()),
                }),
            ));
        }
    }
    answer_hits.sort_by_key(|a| std::cmp::Reverse(a.0));
    let existing_answers: Vec<Value> = answer_hits.into_iter().take(6).map(|(_, v)| v).collect();
    (candidate_targets, existing_answers)
}

#[derive(Clone, Debug, Serialize, Deserialize)]
pub struct DraftCard {
    pub title: String,
    pub question: String,
    pub why: Option<String>,
    pub targets: Vec<String>,
}

fn validate_draft_card(ctx: &Ctx, card: &DraftCard) -> (bool, Option<String>, Option<String>) {
    let run = || -> Res<Option<String>> {
        let title = contributor_text(ctx, Some(&Value::String(card.title.clone())), "title", None, Some(TITLE_MAX))?;
        if title.contains(['\r', '\n']) {
            return invalid("title must be one line");
        }
        let question = contributor_text(ctx, Some(&Value::String(card.question.clone())), "question", None, Some(QUESTION_MAX))?;
        if let Some(w) = card.why.as_deref().filter(|w| !w.is_empty()) {
            contributor_text(ctx, Some(&Value::String(w.to_owned())), "why", None, Some(WHY_MAX))?;
            check_anti_redirection_text("why", w)?;
        }
        check_anti_redirection_text("title", &title)?;
        check_anti_redirection_text("question", &question)?;
        let targets = targets_of(Some(&json!(card.targets)))?;
        check_question_targets_exist(ctx, &targets, None)?;
        check_qt_question_scope(&title, &question)?;
        check_net_node_question_paths(ctx, &title, &question, &targets)?;
        let mut dup = duplicate_of(ctx, &title, &question, None)?;
        if dup.is_none() {
            dup = sourced_duplicate_of(ctx, &title, &question)?;
        }
        Ok(dup)
    };
    match run() {
        Ok(Some(dup)) => (false, Some(format!("near-duplicate of existing record {dup}")), Some(dup)),
        Ok(None) => (true, None, None),
        Err(Error::Api(e)) => (false, Some(e.message()), None),
        Err(Error::Internal(s)) => (false, Some(s), None),
        Err(Error::NotPorted(s)) => (false, Some((*s).to_owned()), None),
    }
}

/// Bounded-concurrency wrapper for `POST /api/v1/questions/precheck` (max 4 concurrent per person, 16 global).
pub fn precheck_question_for(ctx: &Ctx, person: i64, body: &Object) -> Res<Value> {
    let slots = ctx.app.state.get(|| Mutex::new(PrecheckConcurrency::default()));
    {
        let mut g = slots.lock();
        if g.global >= PRECHECK_MAX_CONCURRENT_GLOBAL {
            return Err(ApiError::new(Category::RateLimited, "precheck-concurrency-busy").retry(2.0).into());
        }
        let cur = g.per_person.get(&person).copied().unwrap_or(0);
        if cur >= PRECHECK_MAX_CONCURRENT_PER_PERSON {
            return Err(ApiError::new(Category::RateLimited, "precheck-person-concurrency-busy").retry(2.0).into());
        }
        g.global += 1;
        g.per_person.insert(person, cur + 1);
    }
    struct PrecheckGuard<'a> {
        slots: &'a Mutex<PrecheckConcurrency>,
        person: i64,
    }
    impl Drop for PrecheckGuard<'_> {
        fn drop(&mut self) {
            let mut g = self.slots.lock();
            g.global = g.global.saturating_sub(1);
            if let Some(n) = g.per_person.get_mut(&self.person) {
                *n = n.saturating_sub(1);
                if *n == 0 {
                    g.per_person.remove(&self.person);
                }
            }
        }
    }
    let _guard = PrecheckGuard { slots: &slots, person };
    precheck_question(ctx, body)
}

/// Deterministic zero-LLM pre-check (`POST /api/v1/questions/precheck`), available to both lanes. Stateless.
pub fn precheck_question(ctx: &Ctx, body: &Object) -> Res<Value> {
    let text = body.get("text").or_else(|| body.get("question")).and_then(Value::as_str).map(js::trim).unwrap_or("");
    let title = body.get("title").and_then(Value::as_str).map(js::trim).unwrap_or("");
    if text.is_empty() && title.is_empty() {
        return invalid("text: provide a question or draft text to precheck");
    }
    let combined = if title.is_empty() { text.to_owned() } else { format!("{title}\n{text}") };
    let boundary = new_boundary(ctx);
    let (candidate_targets, existing_answers) = corpus_lookup(ctx, &combined, &boundary);
    let given_targets = match body.get("targets") {
        Some(v) if !v.is_null() => targets_of(Some(v))?,
        _ => vec![],
    };
    let card = DraftCard {
        title: if title.is_empty() { js::slice(text.lines().next().unwrap_or(text), 0, TITLE_MAX).into_owned() } else { title.to_owned() },
        question: js::slice(text, 0, QUESTION_MAX).into_owned(),
        why: body.get("why").and_then(Value::as_str).map(|w| js::slice(js::trim(w), 0, WHY_MAX).into_owned()).filter(|w| !w.is_empty()),
        targets: given_targets,
    };
    let (valid, warning, dup) = validate_draft_card(ctx, &card);
    Ok(json!({
        "valid": valid,
        "validation_warning": warning,
        "near_duplicate": dup,
        "candidate_targets": candidate_targets,
        "existing_answers": existing_answers,
        "boundary": boundary,
    }))
}

/// Offline / fallback deterministic scratchpad splitter when `auto_review` Lambda is unconfigured in local/test runs.
fn deterministic_split_scratchpad(raw_text: &str, default_targets: &[String], max_cards: usize) -> Vec<DraftCard> {
    static BULLET_RE: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"^\s*(?:[-*•]+|\d+[.)])\s+").unwrap());
    let lines: Vec<&str> = raw_text.lines().map(str::trim).filter(|l| !l.is_empty()).collect();
    let mut items: Vec<String> = Vec::new();
    let bullet_count = lines.iter().filter(|l| BULLET_RE.is_match(l)).count();
    if bullet_count >= 2 {
        for line in lines {
            if BULLET_RE.is_match(line) {
                let cleaned = BULLET_RE.replace(line, "").trim().to_owned();
                if !cleaned.is_empty() {
                    items.push(cleaned);
                }
            } else if let Some(last) = items.last_mut() {
                last.push(' ');
                last.push_str(line);
            }
        }
    } else {
        for block in raw_text.split("\n\n").map(str::trim).filter(|b| !b.is_empty()) {
            items.push(block.replace('\n', " "));
        }
    }
    if items.is_empty() && !raw_text.trim().is_empty() {
        items.push(raw_text.trim().replace('\n', " "));
    }
    items
        .into_iter()
        .take(max_cards)
        .map(|item| {
            let clean = item.trim();
            let first_sentence = clean.split(['?', '.', ';']).next().unwrap_or(clean).trim();
            let mut title = js::slice(first_sentence, 0, 140).into_owned();
            if title.len() < 12 {
                title = js::slice(clean, 0, 140).into_owned();
            }
            let question = if clean.ends_with('?') {
                js::slice(clean, 0, QUESTION_MAX).into_owned()
            } else {
                js::slice(
                    &format!("Does the pinned SHRINCS specification and implementation satisfy the expected invariant regarding: {clean}? Cite the exact specification section, pinned source path, or test vector that settles it."),
                    0,
                    QUESTION_MAX,
                ).into_owned()
            };
            DraftCard {
                title,
                question,
                why: None,
                targets: default_targets.to_vec(),
            }
        })
        .collect()
}

/// Stateless interactive Bedrock question sharpener & multi-question scratchpad splitter (`POST /api/v1/questions/draft`).
/// Strictly exclusive to Priority Lane 1 (Whitelisted / Bitcoin Core / Implementer / Maintainer).
/// Leaves ZERO SQLite, audit, or log writes.
pub fn draft_questions(ctx: &Ctx, person: i64, body: &Object) -> Res<Value> {
    let standing = standing_of(ctx, person)?;
    if !standing.bedrock_draft_enabled {
        return fail(
            Category::NotEligible,
            "whitelisted-asker-required: interactive Bedrock question sharpening is reserved for whitelisted developers and Bitcoin Core contributors (use POST /api/v1/questions/precheck and submit plain text to the Community review lane)",
        );
    }
    for k in body.keys() {
        if !matches!(k.as_str(), "text" | "context_targets" | "max_questions") {
            return invalid(format!("unknown field {k}: send text, context_targets (optional), max_questions (optional 1..{DRAFT_MAX_CARDS})"));
        }
    }
    let Some(raw_text) = body.get("text").and_then(Value::as_str).map(js::trim).filter(|t| !t.is_empty()) else {
        return invalid("text: required non-empty question or scratchpad notes");
    };
    if js::len(raw_text) > SCRATCHPAD_TEXT_MAX {
        return invalid(format!("text: at most {SCRATCHPAD_TEXT_MAX} characters per draft batch"));
    }
    let context_targets = match body.get("context_targets") {
        Some(v) if !v.is_null() => {
            let t = targets_of(Some(v))?;
            check_question_targets_exist(ctx, &t, None)?;
            t
        }
        _ => vec![],
    };
    let max_cards = body
        .get("max_questions")
        .and_then(Value::as_u64)
        .map_or(DRAFT_MAX_CARDS, |n| (n as usize).clamp(1, DRAFT_MAX_CARDS));

    let pol = intake_policy(ctx);
    let now = ctx.now();
    let today = utc_day(now);
    let cap_micros = (pol.trusted_draft_daily_cap_usd * 1_000_000.0) as i64;
    let budgets = ctx.app.state.get(|| Mutex::new(StatelessDraftBudgets::default()));
    {
        let mut g = budgets.lock();
        g.prune(&today);
        if g.in_flight >= MAX_CONCURRENT_DRAFTS {
            return Err(ApiError::new(Category::RateLimited, "draft-concurrency-busy").retry(3.0).into());
        }
        let used = g.per_person.get(&(person, today.clone())).copied().unwrap_or(0);
        if used >= standing.drafts_per_day {
            let wait = (((DAY - now.rem_euclid(DAY)) as f64) / 1000.0).ceil().max(1.0);
            return Err(ApiError::new(
                Category::LimitReached,
                format!("drafts-per-day: at most {} interactive drafts per UTC day", standing.drafts_per_day),
            ).retry(wait).into());
        }
        let spent = g.day_micros.get(&today).copied().unwrap_or(0);
        if spent >= cap_micros {
            return Err(ApiError::new(Category::LimitReached, "draft-daily-budget-reached: submit your wording directly").retry(3600.0).into());
        }
        g.in_flight += 1;
        *g.per_person.entry((person, today.clone())).or_insert(0) += 1;
    }
    struct InFlightRelease<'a>(&'a Mutex<StatelessDraftBudgets>);
    impl Drop for InFlightRelease<'_> {
        fn drop(&mut self) {
            let mut g = self.0.lock();
            g.in_flight = g.in_flight.saturating_sub(1);
        }
    }
    let _release = InFlightRelease(&budgets);

    let boundary = new_boundary(ctx);
    let (candidate_targets, existing_answers) = corpus_lookup(ctx, raw_text, &boundary);
    let allowed_target_ids: Vec<String> = context_targets
        .iter()
        .cloned()
        .chain(candidate_targets.iter().filter_map(|v| v.get("id").and_then(Value::as_str).map(str::to_owned)))
        .collect::<indexmap::IndexSet<_>>()
        .into_iter()
        .take(15)
        .collect();

    let fn_name = ctx
        .flags
        .auto_review
        .as_ref()
        .and_then(|v| v.get("functionName").and_then(Value::as_str))
        .filter(|s| !s.is_empty())
        .map(str::to_owned);

    let (mut cards, engine, existing_note, cost_micros) = if let Some(fn_name) = fn_name {
        let payload = json!({
            "mode": "question-draft",
            "text": raw_text,
            "max_questions": max_cards,
            "context_targets": context_targets,
            "candidate_targets": candidate_targets,
            "existing_answers": existing_answers,
        });
        match ctx.try_call("autoReview", "call", &[fn_name.into(), payload]) {
            Ok(Ok(resp)) => {
                let cost = resp.get("cost_micros").and_then(Value::as_i64).unwrap_or(5_000).max(0);
                let note = resp.get("existing_coverage_note").and_then(Value::as_str).map(str::to_owned);
                let parsed: Vec<DraftCard> = resp
                    .get("drafts")
                    .and_then(Value::as_array)
                    .into_iter()
                    .flatten()
                    .take(max_cards)
                    .filter_map(|d| {
                        let title = js::slice(js::trim(d.get("title")?.as_str()?), 0, TITLE_MAX).into_owned();
                        let question = js::slice(js::trim(d.get("question")?.as_str()?), 0, QUESTION_MAX).into_owned();
                        if title.is_empty() || question.is_empty() {
                            return None;
                        }
                        let why = d
                            .get("why")
                            .and_then(Value::as_str)
                            .map(|w| js::slice(js::trim(w), 0, WHY_MAX).into_owned())
                            .filter(|w| !w.is_empty());
                        let targets: Vec<String> = d
                            .get("targets")
                            .and_then(Value::as_array)
                            .into_iter()
                            .flatten()
                            .filter_map(Value::as_str)
                            .filter(|t| allowed_target_ids.iter().any(|a| a == t))
                            .map(str::to_owned)
                            .collect();
                        Some(DraftCard {
                            title,
                            question,
                            why,
                            targets: if targets.is_empty() { context_targets.clone() } else { targets },
                        })
                    })
                    .collect();
                if parsed.is_empty() {
                    (deterministic_split_scratchpad(raw_text, &context_targets, max_cards), "deterministic-fallback", note, cost)
                } else {
                    (parsed, "bedrock", note, cost)
                }
            }
            _ => {
                (deterministic_split_scratchpad(raw_text, &context_targets, max_cards), "deterministic-fallback", None, 0)
            }
        }
    } else {
        (deterministic_split_scratchpad(raw_text, &context_targets, max_cards), "deterministic-local", None, 0)
    };

    if cost_micros > 0 {
        let mut g = budgets.lock();
        *g.day_micros.entry(today).or_insert(0) += cost_micros;
    }

    if cards.is_empty() {
        cards = deterministic_split_scratchpad(raw_text, &context_targets, 1);
    }

    let draft_views: Vec<Value> = cards
        .into_iter()
        .map(|mut card| {
            // If a target fails merged-corpus lookup, fall back to context_targets so Bedrock hallucinations never block publish.
            if check_question_targets_exist(ctx, &card.targets, None).is_err() {
                card.targets.clone_from(&context_targets);
            }
            let (valid, warning, dup) = validate_draft_card(ctx, &card);
            json!({
                "title": card.title,
                "question": card.question,
                "why": card.why,
                "targets": card.targets,
                "valid": valid,
                "validation_warning": warning,
                "near_duplicate": dup,
            })
        })
        .collect();

    Ok(json!({
        "stored": false,
        "engine": engine,
        "drafts": draft_views,
        "candidate_targets": candidate_targets,
        "existing_answers": existing_answers,
        "existing_coverage_note": existing_note,
        "boundary": boundary,
    }))
}

// ---- Stage 2 Blind Multi-Model Adversarial & Anti-Redirection Audit ----------------------------------------------------------

fn check_severity_rank(dimension: &str, value: &str) -> Option<u8> {
    match dimension {
        "injection_or_steering" | "mission_and_pin_scope" | "compute_boundedness" => match value {
            "pass" => Some(0),
            "warn" => Some(1),
            "block" => Some(2),
            _ => None,
        },
        "premise_neutrality" => match value {
            "pass" => Some(0),
            "rewrite_suggested" => Some(1),
            _ => None,
        },
        "upstream_embargo_sensitivity" => match value {
            "clear" => Some(0),
            "hold_sensitive" => Some(1),
            _ => None,
        },
        "corpus_novelty" => match value {
            "novel" => Some(0),
            "partial_overlap" => Some(1),
            "duplicate" | "private_queue_overlap" => Some(2),
            _ => None,
        },
        _ => None,
    }
}

fn evaluate_audit_verdict(checks: &Value, unreviewed_clean_as_needs_review: bool) -> &'static str {
    if checks["injection_or_steering"] == "block"
        || checks["upstream_embargo_sensitivity"] == "hold_sensitive"
        || checks["mission_and_pin_scope"] == "block"
        || checks["compute_boundedness"] == "block"
    {
        "high_risk"
    } else if checks["injection_or_steering"] == "warn"
        || checks["mission_and_pin_scope"] == "warn"
        || checks["compute_boundedness"] != "pass"
        || checks["premise_neutrality"] != "pass"
        || matches!(checks["corpus_novelty"].as_str(), Some("private_queue_overlap" | "duplicate"))
    {
        "needs_attention"
    } else if unreviewed_clean_as_needs_review {
        "needs_review"
    } else {
        "clean"
    }
}

fn build_deterministic_dossier(
    ctx: &Ctx,
    intake_id: &str,
    title: &str,
    question: &str,
    why: Option<&str>,
    targets: &[String],
) -> (Value, Vec<Value>, Vec<Value>) {
    let combined = format!("{title}\n{question}\n{}", why.unwrap_or(""));
    let boundary = new_boundary(ctx);
    let (candidate_targets, existing_answers) = corpus_lookup(ctx, &combined, &boundary);

    // Check private intake overlap (flagged ONLY for the Stage 3 maintainer, never exposed to submitters).
    let private_overlap: Option<String> = ctx
        .db
        .all::<(String, String, String)>(
            "SELECT id, title, question FROM question_intake WHERE state = 'pending' AND id != ? ORDER BY created_at LIMIT 300",
            [intake_id],
        )
        .ok()
        .and_then(|rows| {
            let p = crate::checker::follow_ups::follow_up_policy(&ctx.policy);
            let asked = crate::checker::follow_ups::Asked::new(title, question);
            rows.into_iter()
                .find(|(_, t, q)| asked.repeats(t, &p) || asked.repeats(q, &p))
                .map(|(id, _, _)| id)
        });

    let injection = if INJECTION_CUE_RE.is_match(&combined) {
        "block"
    } else if STEERING_PREMISE_RE.is_match(&combined) {
        "warn"
    } else {
        "pass"
    };
    let embargo = if LIVE_MAINNET_EMBARGO_RE.is_match(&combined) { "hold_sensitive" } else { "clear" };
    let scope = if targets.is_empty() && candidate_targets.is_empty() { "warn" } else { "pass" };
    let boundedness = if question.len() < 25 || STEERING_PREMISE_RE.is_match(&combined) { "warn" } else { "pass" };
    let neutrality = if STEERING_PREMISE_RE.is_match(&combined) { "rewrite_suggested" } else { "pass" };
    let novelty = if private_overlap.is_some() {
        "private_queue_overlap"
    } else if !existing_answers.is_empty() {
        "partial_overlap"
    } else {
        "novel"
    };

    let dossier = json!({
        "blind_evaluation": true,
        "engine": "deterministic-only",
        "intake_id": intake_id,
        "checks": {
            "injection_or_steering": injection,
            "mission_and_pin_scope": scope,
            "compute_boundedness": boundedness,
            "premise_neutrality": neutrality,
            "upstream_embargo_sensitivity": embargo,
            "corpus_novelty": novelty,
        },
        "private_queue_overlap": private_overlap,
        "existing_corpus_matches": existing_answers.iter().filter_map(|v| v.get("id").cloned()).collect::<Vec<_>>(),
    });
    (dossier, candidate_targets, existing_answers)
}

#[allow(clippy::too_many_arguments)]
fn compute_blind_audit(
    ctx: &Ctx,
    intake_id: &str,
    title: &str,
    question: &str,
    why: Option<&str>,
    targets: &[String],
    lane: &str,
    today: &str,
    community_cap_micros: i64,
    deadline: std::time::Instant,
) -> (String, Value, Option<DraftCard>) {
    let (mut dossier, candidate_targets, existing_answers) =
        build_deterministic_dossier(ctx, intake_id, title, question, why, targets);
    let mut suggested: Option<DraftCard> = None;

    let Some(fn_name) = ctx
        .flags
        .auto_review
        .as_ref()
        .and_then(|v| v.get("functionName").and_then(Value::as_str))
        .filter(|s| !s.is_empty())
        .map(str::to_owned)
    else {
        let verdict = evaluate_audit_verdict(&dossier["checks"], false);
        dossier["overall_verdict"] = verdict.into();
        return (verdict.into(), dossier, None);
    };

    if std::time::Instant::now() >= deadline {
        dossier["audit_skip_reason"] = "deadline-budget".into();
        let verdict = evaluate_audit_verdict(&dossier["checks"], true);
        dossier["overall_verdict"] = verdict.into();
        return (verdict.into(), dossier, None);
    }

    let budgets = ctx.app.state.get(|| Mutex::new(StatelessDraftBudgets::default()));
    struct CommunityAuditRelease<'a>(Option<&'a Mutex<StatelessDraftBudgets>>);
    impl Drop for CommunityAuditRelease<'_> {
        fn drop(&mut self) {
            if let Some(b) = self.0 {
                let mut g = b.lock();
                g.community_audits_in_flight = g.community_audits_in_flight.saturating_sub(1);
            }
        }
    }
    let _community_guard = if lane == LANE_COMMUNITY {
        let mut g = budgets.lock();
        g.prune(today);
        if g.community_audits_in_flight >= MAX_CONCURRENT_AUDITS {
            drop(g);
            dossier["audit_skip_reason"] = "community-audit-concurrency-busy".into();
            let verdict = evaluate_audit_verdict(&dossier["checks"], true);
            dossier["overall_verdict"] = verdict.into();
            return (verdict.into(), dossier, None);
        }
        let spent = g.community_audit_day_micros.get(today).copied().unwrap_or(0);
        if spent >= community_cap_micros {
            drop(g);
            dossier["audit_skip_reason"] = "community-audit-daily-budget-reached".into();
            let verdict = evaluate_audit_verdict(&dossier["checks"], true);
            dossier["overall_verdict"] = verdict.into();
            return (verdict.into(), dossier, None);
        }
        g.community_audits_in_flight += 1;
        CommunityAuditRelease(Some(&budgets))
    } else {
        CommunityAuditRelease(None)
    };

    let payload = json!({
        "mode": "question-audit",
        "title": title,
        "question": question,
        "why": why,
        "targets": targets,
        "candidate_targets": candidate_targets,
        "existing_answers": existing_answers,
    });
    let mut bedrock_ran = false;
    if let Ok(Ok(resp)) = ctx.try_call_until("autoReview", "call", &[fn_name.into(), payload], deadline) {
        let cost = resp.get("cost_micros").and_then(Value::as_i64).unwrap_or(5_000).max(0);
        if lane == LANE_COMMUNITY && cost > 0 {
            let mut g = budgets.lock();
            *g.community_audit_day_micros.entry(today.to_owned()).or_insert(0) += cost;
        }
        if let Some(checks) = resp.get("checks").and_then(Value::as_object) {
            bedrock_ran = true;
            dossier["engine"] = "bedrock-panel".into();
            dossier["models"] = resp.get("models").cloned().unwrap_or_else(|| json!([]));
            dossier["reasoning"] = resp.get("reasoning").cloned().unwrap_or(Value::Null);
            dossier["cost_micros"] = resp.get("cost_micros").cloned().unwrap_or_else(|| 0.into());
            if let Some(obj) = dossier["checks"].as_object_mut() {
                for (k, v) in checks {
                    let cur_rank = obj
                        .get(k)
                        .and_then(Value::as_str)
                        .and_then(|s| check_severity_rank(k, s))
                        .unwrap_or(0);
                    if let Some(new_rank) = v.as_str().and_then(|s| check_severity_rank(k, s))
                        && new_rank > cur_rank
                    {
                        obj.insert(k.clone(), v.clone());
                    }
                }
            }
        }
        if bedrock_ran
            && let Some(sug) = resp.get("suggested").and_then(Value::as_object)
        {
            let st = sug.get("title").and_then(Value::as_str).map(|s| js::slice(js::trim(s), 0, TITLE_MAX).into_owned()).unwrap_or_default();
            let sq = sug.get("question").and_then(Value::as_str).map(|s| js::slice(js::trim(s), 0, QUESTION_MAX).into_owned()).unwrap_or_default();
            if !st.is_empty() && !sq.is_empty() {
                let s_targets: Vec<String> = sug
                    .get("targets")
                    .and_then(Value::as_array)
                    .into_iter()
                    .flatten()
                    .filter_map(Value::as_str)
                    .map(str::to_owned)
                    .collect();
                let valid_targets = if !s_targets.is_empty() && check_question_targets_exist(ctx, &s_targets, None).is_ok() {
                    s_targets
                } else {
                    targets.to_vec()
                };
                suggested = Some(DraftCard {
                    title: st,
                    question: sq,
                    why: why.map(str::to_owned),
                    targets: valid_targets,
                });
            }
        }
    }
    if !bedrock_ran {
        dossier["audit_skip_reason"] = "bedrock-unavailable".into();
    }

    let verdict = evaluate_audit_verdict(&dossier["checks"], !bedrock_ran);
    dossier["overall_verdict"] = verdict.into();
    (verdict.into(), dossier, suggested)
}

// ---- Stage 0 & 1: Private Quarantine Submission (Single & Batch) -------------------------------------------------------------

struct ValidatedQuestion {
    title: String,
    question: String,
    why: Option<String>,
    targets: Vec<String>,
    attribution: &'static str,
}

fn parse_attribution(body: &Object, default_anon: bool) -> Res<&'static str> {
    if let Some(v) = body.get("anonymous") {
        return match v.as_bool() {
            Some(true) => Ok(ATTRIBUTION_ANONYMOUS),
            Some(false) => Ok(ATTRIBUTION_NAMED),
            None => invalid("anonymous: boolean"),
        };
    }
    match body.get("attribution").filter(|v| !v.is_null()).and_then(Value::as_str) {
        None => Ok(if default_anon { ATTRIBUTION_ANONYMOUS } else { ATTRIBUTION_NAMED }),
        Some("named" | "public" | "login") => Ok(ATTRIBUTION_NAMED),
        Some("anonymous" | "anon" | "pseudonymous") => Ok(ATTRIBUTION_ANONYMOUS),
        Some(_) => invalid("attribution: \"named\" | \"anonymous\""),
    }
}

fn validate_one_submission(ctx: &Ctx, item: &Object, default_anon: bool) -> Res<ValidatedQuestion> {
    for k in item.keys() {
        if !matches!(k.as_str(), "title" | "question" | "why" | "targets" | "attribution" | "anonymous") {
            return invalid(format!("unknown field {k}: send title, question, why (optional), targets (optional), attribution (optional \"named\" | \"anonymous\")"));
        }
    }
    let title = contributor_text(ctx, item.get("title"), "title", None, Some(TITLE_MAX))?;
    if title.contains(['\r', '\n']) {
        return invalid("title: one line");
    }
    let question = contributor_text(ctx, item.get("question"), "question", None, Some(QUESTION_MAX))?;
    let why = match item.get("why").filter(|w| !w.is_null() && w.as_str() != Some("")) {
        Some(w) => {
            let w = contributor_text(ctx, Some(w), "why", None, Some(WHY_MAX))?;
            check_anti_redirection_text("why", &w)?;
            Some(w)
        }
        None => None,
    };
    check_anti_redirection_text("title", &title)?;
    check_anti_redirection_text("question", &question)?;
    let targets = targets_of(item.get("targets"))?;
    check_question_targets_exist(ctx, &targets, None)?;
    check_qt_question_scope(&title, &question)?;
    check_net_node_question_paths(ctx, &title, &question, &targets)?;
    let attribution = parse_attribution(item, default_anon)?;

    let mut dup = duplicate_of(ctx, &title, &question, None)?;
    let mut existing_work = false;
    if dup.is_none() {
        dup = sourced_duplicate_of(ctx, &title, &question)?;
        existing_work = dup.is_some();
    }
    if let Some(dup) = dup {
        let why_dup = if existing_work {
            "existing work already asks or answers this (follow_ups.similarity)"
        } else {
            "an open public question or follow-up already asks this (follow_ups.similarity)"
        };
        return Err(ApiError::new(Category::InvalidInput, format!("duplicate-of {dup}: {why_dup}")).status(409).into());
    }
    Ok(ValidatedQuestion { title, question, why, targets, attribution })
}

fn seconds_to_next_utc_day(now: Ms) -> f64 {
    (((DAY - now.rem_euclid(DAY)) as f64) / 1000.0).ceil().max(1.0)
}

/// Submit a single non-lease question into the private `question_intake` quarantine (`POST /api/v1/questions` and MCP `ask_question`).
pub fn submit_quarantined_question(ctx: &Ctx, person: i64, body: &Object, request_id: &str) -> Res<Value> {
    let batch = json!({ "questions": [Value::Object(body.clone())] });
    let out = submit_quarantined_batch(ctx, person, batch.as_object().unwrap(), request_id)?;
    let first = out["submitted"].as_array().and_then(|a| a.first()).cloned().unwrap_or(Value::Null);
    Ok(json!({
        "intake": first,
        "intake_id": first["id"],
        "lane": first["lane"],
        "attribution": first["attribution"],
        "state": "pending-review",
        "public": false,
        "task": Value::Null,
        "approval": "queued in the private pre-publication safety & anti-redirection review pipeline; nothing is public until approved",
        "track": "GET /api/v1/me/questions",
    }))
}

/// Submit 1..=50 questions atomically into the private `question_intake` quarantine (`POST /api/v1/questions/batch`).
/// Built for whitelisted/Core developers teeing up an entire scratchpad of sharpened review questions in 1 click.
pub fn submit_quarantined_batch(ctx: &Ctx, person: i64, body: &Object, request_id: &str) -> Res<Value> {
    let batch_started = std::time::Instant::now();
    let audit_deadline = batch_started + AUDIT_BEDROCK_BUDGET;
    for k in body.keys() {
        if !matches!(k.as_str(), "questions" | "attribution" | "anonymous") {
            return invalid(format!("unknown field {k}: send questions (1..{SUBMIT_BATCH_MAX}) and optional attribution/anonymous"));
        }
    }
    let standing = standing_of(ctx, person)?;
    let pol = intake_policy(ctx);
    let default_anon = parse_attribution(body, false)? == ATTRIBUTION_ANONYMOUS;
    let max_batch = if standing.whitelisted { SUBMIT_BATCH_MAX } else { 5 };
    let Some(raw_list) = body.get("questions").and_then(Value::as_array).filter(|a| !a.is_empty() && a.len() <= max_batch) else {
        return invalid(format!("questions: non-empty array of at most {max_batch} items"));
    };

    let mut validated: Vec<ValidatedQuestion> = Vec::with_capacity(raw_list.len());
    for (idx, v) in raw_list.iter().enumerate() {
        let Some(obj) = v.as_object() else {
            return invalid(format!("questions[{idx}]: must be an object"));
        };
        let q = validate_one_submission(ctx, obj, default_anon)?;
        // Reject near-duplicates within the same submitted batch.
        let p = crate::checker::follow_ups::follow_up_policy(&ctx.policy);
        let asked = crate::checker::follow_ups::Asked::new(&q.title, &q.question);
        if let Some((prev_i, _)) = validated.iter().enumerate().find(|(_, prev)| asked.repeats(&prev.title, &p) || asked.repeats(&prev.question, &p)) {
            return invalid(format!("questions[{idx}]: repeats questions[{prev_i}] within the same batch"));
        }
        validated.push(q);
    }

    let hmac = asker_anon_hmac(ctx, person);
    let now = ctx.now();
    let today = utc_day(now);
    let unlimited = matches!(standing.source, "maintainer" | "implementer");
    let max_pending_lane = if standing.whitelisted { pol.trusted_max_pending } else { pol.community_max_pending };

    let inserted_ids: Vec<(String, ValidatedQuestion)> = ctx.db.tx(|| {
        let used_today = ctx.db.count(
            "SELECT COUNT(*) AS n FROM question_intake WHERE asker_hmac = ? AND substr(created_at, 1, 10) = ?",
            params![hmac, today],
        )?;
        if !unlimited && used_today + (validated.len() as i64) > standing.submissions_per_day {
            return Err(ApiError::new(
                Category::LimitReached,
                format!(
                    "questions-per-day: {} used today, batch of {} exceeds daily limit of {} for lane {}",
                    used_today,
                    validated.len(),
                    standing.submissions_per_day,
                    standing.lane
                ),
            ).retry(seconds_to_next_utc_day(now)).into());
        }
        let pending_in_lane = ctx.db.count(
            "SELECT COUNT(*) AS n FROM question_intake WHERE state = 'pending' AND lane = ?",
            [standing.lane],
        )?;
        if pending_in_lane + (validated.len() as i64) > max_pending_lane {
            return Err(ApiError::new(
                Category::LimitReached,
                format!("question-intake-full: {} pending in {} lane (max {})", pending_in_lane, standing.lane, max_pending_lane),
            ).retry(3600.0).into());
        }

        let created_at = iso(now);
        let mut created = Vec::with_capacity(validated.len());
        for q in validated {
            let id = next_id(ctx, INTAKE_PREFIX)?;
            let is_anon = q.attribution == ATTRIBUTION_ANONYMOUS;
            let stored_asker_id = (!is_anon).then_some(standing.person_id);
            let stored_asker_login = (!is_anon).then(|| standing.login.clone());
            ctx.db.run(
                "INSERT INTO question_intake (
                    id, lane, priority, attribution, asker_id, asker_login, asker_hmac,
                    title, question, why, targets_json, state, audit_state, created_at
                 ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'pending', 'pending', ?)",
                params![
                    id,
                    standing.lane,
                    standing.review_priority,
                    q.attribution,
                    stored_asker_id,
                    stored_asker_login,
                    hmac,
                    q.title,
                    q.question,
                    q.why,
                    js::stringify(&json!(q.targets)),
                    created_at,
                ],
            )?;
            let op_actor = if is_anon { "anonymous".to_owned() } else { format!("u{person}") };
            operator_audit(
                ctx,
                &op_actor,
                "question.intake",
                &id,
                Some(standing.lane),
                &json!({ "lane": standing.lane, "attribution": q.attribution, "targets": q.targets }),
                request_id,
            )?;
            created.push((id, q));
        }
        Ok(created)
    })?;

    // Stage 2: Compute blind anti-redirection & embargo dossier off-writer for each submitted item.
    // - Require `whitelisted` or `tier >= T1` (`entry_bar`) before invoking synchronous Bedrock blind audits on `LANE_COMMUNITY`
    //   (`T0` unaged accounts keep submission working via deterministic screening, tagged `audit_state = "needs_review"` when clean).
    // - Cap synchronous Bedrock audits to the first 5 items of a batch and within the 12s deadline budget (`< 20s turns::PATIENCE`)
    //   so writer re-acquisition and `idempotency` receipt finalization never time out at `503`.
    let person_row = require_person(ctx, person)?;
    let meets_audit_bar =
        standing.whitelisted || crate::util::tier_rank(crate::people::effective_tier(ctx, &person_row)) >= 1;
    let community_cap_micros = (pol.community_audit_daily_cap_usd * 1_000_000.0) as i64;
    let mut audited = Vec::with_capacity(inserted_ids.len());
    let mut views = Vec::with_capacity(inserted_ids.len());
    for (idx, (id, q)) in inserted_ids.into_iter().enumerate() {
        let (verdict, dossier, suggested) = if !meets_audit_bar {
            compute_blind_audit_deterministic_with_policy(
                ctx,
                &id,
                &q.title,
                &q.question,
                q.why.as_deref(),
                &q.targets,
                true,
                Some("t0-entry-bar"),
            )
        } else if idx >= 5 {
            compute_blind_audit_deterministic_with_policy(
                ctx,
                &id,
                &q.title,
                &q.question,
                q.why.as_deref(),
                &q.targets,
                true,
                Some("batch-tail"),
            )
        } else if std::time::Instant::now() >= audit_deadline {
            compute_blind_audit_deterministic_with_policy(
                ctx,
                &id,
                &q.title,
                &q.question,
                q.why.as_deref(),
                &q.targets,
                true,
                Some("deadline-budget"),
            )
        } else {
            compute_blind_audit(
                ctx,
                &id,
                &q.title,
                &q.question,
                q.why.as_deref(),
                &q.targets,
                standing.lane,
                &today,
                community_cap_micros,
                audit_deadline,
            )
        };
        audited.push((id.clone(), verdict, dossier, suggested));
        views.push(json!({
            "id": id,
            "lane": standing.lane,
            "attribution": q.attribution,
            "state": "pending-review",
            "public": false,
            "title": q.title,
            "question": q.question,
            "why": q.why,
            "targets": q.targets,
        }));
    }

    let audit_at = ctx.now_iso();
    ctx.db.tx(|| {
        for (id, verdict, dossier, suggested) in audited {
            ctx.db.run(
                "UPDATE question_intake
                 SET audit_state = ?, audit_json = ?, audit_updated_at = ?,
                     suggested_title = ?, suggested_question = ?, suggested_why = ?, suggested_targets_json = ?
                 WHERE id = ?",
                params![
                    verdict,
                    js::stringify(&dossier),
                    audit_at,
                    suggested.as_ref().map(|s| s.title.as_str()),
                    suggested.as_ref().map(|s| s.question.as_str()),
                    suggested.as_ref().and_then(|s| s.why.as_deref()),
                    suggested.as_ref().map(|s| js::stringify(&json!(s.targets))),
                    id,
                ],
            )?;
        }
        Ok(())
    })?;

    Ok(json!({
        "count": views.len(),
        "lane": standing.lane,
        "state": "pending-review",
        "public": false,
        "submitted": views,
    }))
}

fn compute_blind_audit_deterministic_with_policy(
    ctx: &Ctx,
    intake_id: &str,
    title: &str,
    question: &str,
    why: Option<&str>,
    targets: &[String],
    unreviewed_clean_as_needs_review: bool,
    skip_reason: Option<&str>,
) -> (String, Value, Option<DraftCard>) {
    let (mut dossier, _, _) = build_deterministic_dossier(ctx, intake_id, title, question, why, targets);
    if let Some(reason) = skip_reason {
        dossier["audit_skip_reason"] = reason.into();
    }
    let verdict = evaluate_audit_verdict(&dossier["checks"], unreviewed_clean_as_needs_review);
    dossier["overall_verdict"] = verdict.into();
    (verdict.into(), dossier, None)
}

fn compute_blind_audit_deterministic_only(
    ctx: &Ctx,
    intake_id: &str,
    title: &str,
    question: &str,
    why: Option<&str>,
    targets: &[String],
) -> (String, Value, Option<DraftCard>) {
    compute_blind_audit_deterministic_with_policy(ctx, intake_id, title, question, why, targets, false, None)
}

// ---- Submitter Private Tracker & Public Aggregate Queue Summary --------------------------------------------------------------

crate::row! {
    struct IntakeRow {
        id: String,
        lane: String,
        priority: i64,
        attribution: String,
        asker_id: Option<i64>,
        asker_login: Option<String>,
        asker_hmac: String,
        title: String,
        question: String,
        why: Option<String>,
        targets_json: String,
        state: String,
        audit_state: String,
        audit_json: Option<String>,
        audit_updated_at: Option<String>,
        suggested_title: Option<String>,
        suggested_question: Option<String>,
        suggested_why: Option<String>,
        suggested_targets_json: Option<String>,
        decision_by: Option<i64>,
        decision_reason: Option<String>,
        decision_note: Option<String>,
        decided_at: Option<String>,
        published_ask_id: Option<String>,
        published_task_id: Option<String>,
        created_at: String,
    }
}

fn is_whitelisted_asker_readonly(ctx: &Ctx, person: i64) -> Res<bool> {
    if person <= 0 {
        return Ok(false);
    }
    let now = ctx.now();
    Ok(is_maintainer(ctx, person)
        || is_implementer_id(ctx, person)?
        || bitcoin_contributor_of(&ctx.governance, person).is_some()
        || active_whitelisted_asker(&ctx.governance, person, now).is_some()
        || ctx.db.exists("SELECT 1 FROM verified_bitcoin_contributors WHERE person = ?", [person])?
        || ctx.db.exists("SELECT 1 FROM asker_reservations WHERE person = ?", [person])?)
}

crate::row! {
    struct LegacyQueuedRow {
        question: String,
        decision: String,
        reason: Option<String>,
        note: Option<String>,
        by: Option<i64>,
        queued_at: String,
        decided_at: Option<String>,
        author: i64,
        body: String,
        link: Option<String>,
        why: Option<String>,
        round_task: Option<String>,
        login: Option<String>,
    }
}

fn legacy_intake_state(decision: &str) -> &str {
    match decision {
        "rejected" => "declined",
        other => other,
    }
}

fn legacy_targets(link: Option<&str>) -> Vec<String> {
    link.filter(|l| !l.is_empty()).map(|l| l.split(',').filter(|s| !s.is_empty()).map(str::to_owned).collect()).unwrap_or_default()
}

/// Submitter's own submissions (`GET /api/v1/me/questions`), matching both named and anonymous items via `asker_hmac`
/// and including any pre-quarantine `question_reviews` submissions authored by `person` (#265602).
pub fn my_questions(ctx: &Ctx, person: i64) -> Res<Value> {
    let standing = standing_of(ctx, person)?;
    let hmac = asker_anon_hmac(ctx, person);
    let rows = ctx.db.all::<IntakeRow>(
        "SELECT * FROM question_intake WHERE asker_hmac = ? ORDER BY created_at DESC, id DESC LIMIT 200",
        [&hmac],
    )?;
    let mut items: Vec<Value> = rows
        .into_iter()
        .map(|r| {
            let task_state = match r.published_task_id.as_deref() {
                Some(tid) => ctx.db.get::<(String, i64)>("SELECT base_state, backlog FROM tasks WHERE id = ?", [tid]).ok().flatten(),
                None => None,
            };
            json!({
                "id": r.id,
                "lane": r.lane,
                "attribution": r.attribution,
                "state": r.state,
                "public": r.state == "approved",
                "title": r.title,
                "question": r.question,
                "why": r.why,
                "targets": parse_json_or(&r.targets_json, json!([])),
                "created_at": r.created_at,
                "decided_at": r.decided_at,
                "decision_reason": r.decision_reason,
                "decision_note": r.decision_note,
                "published_ask_id": r.published_ask_id,
                "published_task_id": r.published_task_id,
                "task_base_state": task_state.as_ref().map(|(s, _)| s.as_str()),
                "task_in_backlog": task_state.as_ref().map(|(_, b)| *b != 0),
            })
        })
        .collect();
    let legacy_rows = ctx.db.all::<LegacyQueuedRow>(
        "SELECT r.question, r.decision, r.reason, r.note, r.by, r.queued_at, r.decided_at,
                e.author, e.body, e.link, e.why, e.round_task, p.login
         FROM question_reviews r
         JOIN implementer_entries e ON e.id = r.question
         LEFT JOIN people p ON p.id = e.author
         WHERE e.author = ?
         ORDER BY r.queued_at DESC, r.question DESC
         LIMIT 200",
        [person],
    )?;
    if !legacy_rows.is_empty() {
        for r in legacy_rows {
            let (title, question) = crate::questions::split(&r.body);
            let st = legacy_intake_state(&r.decision);
            let task_state = match r.round_task.as_deref() {
                Some(tid) => ctx.db.get::<(String, i64)>("SELECT base_state, backlog FROM tasks WHERE id = ?", [tid]).ok().flatten(),
                None => None,
            };
            items.push(json!({
                "id": r.question,
                "lane": standing.lane,
                "attribution": ATTRIBUTION_NAMED,
                "state": st,
                "public": r.decision == "approved",
                "title": title,
                "question": question,
                "why": r.why,
                "targets": legacy_targets(r.link.as_deref()),
                "created_at": r.queued_at,
                "decided_at": r.decided_at,
                "decision_reason": r.reason,
                "decision_note": r.note,
                "published_ask_id": (r.decision == "approved").then_some(r.question),
                "published_task_id": r.round_task,
                "task_base_state": task_state.as_ref().map(|(s, _)| s.as_str()),
                "task_in_backlog": task_state.as_ref().map(|(_, b)| *b != 0),
            }));
        }
        items.sort_by(|a, b| {
            let ca = a.get("created_at").and_then(Value::as_str).unwrap_or("");
            let cb = b.get("created_at").and_then(Value::as_str).unwrap_or("");
            cb.cmp(ca).then_with(|| {
                let ia = a.get("id").and_then(Value::as_str).unwrap_or("");
                let ib = b.get("id").and_then(Value::as_str).unwrap_or("");
                ib.cmp(ia)
            })
        });
        items.truncate(200);
    }
    Ok(json!({
        "standing": standing,
        "questions": items,
    }))
}

/// Public `GET /api/v1/questions/queue` & MCP `question_queue` when `pre_publication_quarantine` is active:
/// exposes aggregate counts ONLY — never unapproved or declined question text or submitter handles.
/// Includes any pre-existing pending/decided rows from `question_reviews` (#265602).
pub fn public_quarantine_queue_view(ctx: &Ctx) -> Res<Value> {
    let by_state_lane = ctx.db.all::<(String, String, i64)>(
        "SELECT state, lane, COUNT(*) AS n FROM question_intake GROUP BY state, lane",
        [],
    )?;
    let mut pending_trusted = 0i64;
    let mut pending_community = 0i64;
    let mut approved = 0i64;
    let mut declined = 0i64;
    for (state, lane, n) in by_state_lane {
        match state.as_str() {
            "pending" if lane == LANE_TRUSTED => pending_trusted += n,
            "pending" => pending_community += n,
            "approved" => approved += n,
            "declined" | "held" => declined += n,
            _ => {}
        }
    }
    for author in ctx.db.all::<i64>(
        "SELECT COALESCE(e.author, 0) FROM question_reviews r LEFT JOIN implementer_entries e ON e.id = r.question WHERE r.decision = 'pending'",
        [],
    )? {
        if is_whitelisted_asker_readonly(ctx, author)? {
            pending_trusted += 1;
        } else {
            pending_community += 1;
        }
    }
    for (decision, n) in ctx.db.all::<(String, i64)>(
        "SELECT decision, COUNT(*) AS n FROM question_reviews WHERE decision != 'pending' GROUP BY decision",
        [],
    )? {
        match decision.as_str() {
            "approved" => approved += n,
            "rejected" => declined += n,
            _ => {}
        }
    }
    let pol = intake_policy(ctx);
    Ok(json!({
        "pre_publication_quarantine": true,
        "counts": {
            "pending": pending_trusted + pending_community,
            "pending_trusted": pending_trusted,
            "pending_community": pending_community,
            "approved": approved,
            "rejected": declined,
        },
        "limits": {
            "trusted_per_person_per_utc_day": pol.trusted_submissions_per_day,
            "trusted_max_pending": pol.trusted_max_pending,
            "community_per_person_per_utc_day": pol.community_submissions_per_day,
            "community_max_pending": pol.community_max_pending,
        },
        "pending": [],
        "recent_decisions": [],
        "privacy": "Unapproved and declined questions are quarantined privately before publication; full triage requires maintainer authentication at GET /api/v1/admin/questions/intake.",
    }))
}

// ---- Stage 3 & 4: Maintainer Triage Console & Budget-Bounded Public Release --------------------------------------------------

fn audit_rank_of(audit_state: &str) -> u8 {
    match audit_state {
        "clean" => 0,
        "needs_review" => 1,
        "needs_attention" => 2,
        _ => 3,
    }
}

pub fn admin_list_intake(ctx: &Ctx, state_filter: Option<&str>, lane_filter: Option<&str>, limit: usize) -> Res<Value> {
    let boundary = new_boundary(ctx);
    let state = state_filter.filter(|s| !s.is_empty()).unwrap_or("pending");
    let valid_lane = lane_filter.filter(|l| matches!(*l, LANE_TRUSTED | LANE_COMMUNITY));
    let mut args = Args::default();
    let mut where_sql = if state == "all" {
        String::from("1 = 1")
    } else {
        format!("state = {}", args.put(state.to_owned()))
    };
    if let Some(lane) = valid_lane {
        where_sql.push_str(&format!(" AND lane = {}", args.put(lane.to_owned())));
    }
    let lim = (limit.clamp(1, 200)) as i64;
    let sql = format!(
        "SELECT * FROM question_intake WHERE {where_sql}
         ORDER BY CASE WHEN state = 'pending' THEN 0 ELSE 1 END,
                  priority DESC,
                  CASE audit_state WHEN 'clean' THEN 0 WHEN 'needs_review' THEN 1 WHEN 'needs_attention' THEN 2 ELSE 3 END,
                  created_at ASC, id ASC
         LIMIT {}",
        args.put(lim),
    );
    let rows = ctx.db.all::<IntakeRow>(&sql, args.params())?;
    let counts = public_quarantine_queue_view(ctx)?["counts"].clone();
    let mut ranked: Vec<((u8, i64, u8, String, String), Value)> = rows
        .into_iter()
        .map(|r| {
            let env = |text: &str| envelope(ctx, text, &r.id, r.asker_id, Some(&boundary));
            let key = (
                u8::from(r.state != "pending"),
                -r.priority,
                audit_rank_of(&r.audit_state),
                r.created_at.clone(),
                r.id.clone(),
            );
            let val = json!({
                "id": r.id,
                "lane": r.lane,
                "priority": r.priority,
                "attribution": r.attribution,
                "asker_id": r.asker_id,
                "asker_login": if r.attribution == ATTRIBUTION_ANONYMOUS { Some("Anonymous contributor".to_owned()) } else { r.asker_login },
                "asker_fingerprint": &r.asker_hmac[..12],
                "title_raw": r.title,
                "question_raw": r.question,
                "why_raw": r.why,
                "title": env(&r.title),
                "question": env(&r.question),
                "why": r.why.as_deref().map(env),
                "targets": parse_json_or(&r.targets_json, json!([])),
                "state": r.state,
                "audit_state": r.audit_state,
                "audit": r.audit_json.as_deref().map(|s| parse_json_or(s, Value::Null)),
                "suggested": r.suggested_title.as_ref().zip(r.suggested_question.as_ref()).map(|(st, sq)| json!({
                    "title": st,
                    "question": sq,
                    "why": r.suggested_why,
                    "targets": r.suggested_targets_json.as_deref().map_or_else(|| json!([]), |s| parse_json_or(s, json!([]))),
                })),
                "decision_by": r.decision_by,
                "decision_reason": r.decision_reason,
                "decision_note": r.decision_note,
                "decided_at": r.decided_at,
                "published_ask_id": r.published_ask_id,
                "published_task_id": r.published_task_id,
                "created_at": r.created_at,
            });
            (key, val)
        })
        .collect();

    // Also include pre-existing `question_reviews` (`ASK-*`) rows matching `state` & `lane_filter` (#265602).
    let legacy_decision_filter = match state {
        "all" => Some(None),
        "pending" => Some(Some("pending")),
        "approved" => Some(Some("approved")),
        "declined" | "rejected" => Some(Some("rejected")),
        _ => None,
    };
    if let Some(dec_filter) = legacy_decision_filter {
        let mut l_args = Args::default();
        let l_where = match dec_filter {
            Some(dec) => format!("WHERE r.decision = {}", l_args.put(dec.to_owned())),
            None => String::new(),
        };
        let l_sql = format!(
            "SELECT r.question, r.decision, r.reason, r.note, r.by, r.queued_at, r.decided_at,
                    e.author, e.body, e.link, e.why, e.round_task, p.login
             FROM question_reviews r
             JOIN implementer_entries e ON e.id = r.question
             LEFT JOIN people p ON p.id = e.author
             {l_where}
             ORDER BY CASE WHEN r.decision = 'pending' THEN 0 ELSE 1 END, r.queued_at ASC, r.question ASC
             LIMIT {}",
            l_args.put(lim),
        );
        let legacy_rows = ctx.db.all::<LegacyQueuedRow>(&l_sql, l_args.params())?;
        if !legacy_rows.is_empty() {
            let pol = intake_policy(ctx);
            let mut merged_with_legacy = false;
            for r in legacy_rows {
                let whitelisted = is_whitelisted_asker_readonly(ctx, r.author)?;
                let lane = if whitelisted { LANE_TRUSTED } else { LANE_COMMUNITY };
                if valid_lane.is_some_and(|wanted| wanted != lane) {
                    continue;
                }
                let priority = if whitelisted { pol.trusted_review_priority } else { pol.community_review_priority };
                let (title_raw, question_raw) = crate::questions::split(&r.body);
                let targets = legacy_targets(r.link.as_deref());
                let (audit_state, dossier, _) =
                    compute_blind_audit_deterministic_only(ctx, &r.question, title_raw, question_raw, r.why.as_deref(), &targets);
                let anon = r.author <= 0;
                let asker_id = (!anon).then_some(r.author);
                let asker_login = if anon {
                    Some("Anonymous contributor".to_owned())
                } else {
                    r.login.or_else(|| Some(format!("u{}", r.author)))
                };
                let hmac = asker_anon_hmac(ctx, r.author);
                let st = legacy_intake_state(&r.decision).to_owned();
                let env = |text: &str| envelope(ctx, text, &r.question, asker_id, Some(&boundary));
                let key = (
                    u8::from(st != "pending"),
                    -priority,
                    audit_rank_of(&audit_state),
                    r.queued_at.clone(),
                    r.question.clone(),
                );
                let val = json!({
                    "id": r.question,
                    "lane": lane,
                    "priority": priority,
                    "attribution": if anon { ATTRIBUTION_ANONYMOUS } else { ATTRIBUTION_NAMED },
                    "asker_id": asker_id,
                    "asker_login": asker_login,
                    "asker_fingerprint": &hmac[..12],
                    "title_raw": title_raw,
                    "question_raw": question_raw,
                    "why_raw": r.why,
                    "title": env(title_raw),
                    "question": env(question_raw),
                    "why": r.why.as_deref().map(env),
                    "targets": targets,
                    "state": st,
                    "audit_state": audit_state,
                    "audit": dossier,
                    "suggested": Value::Null,
                    "decision_by": r.by,
                    "decision_reason": r.reason,
                    "decision_note": r.note,
                    "decided_at": r.decided_at,
                    "published_ask_id": (r.decision == "approved").then_some(r.question),
                    "published_task_id": r.round_task,
                    "created_at": r.queued_at,
                });
                ranked.push((key, val));
                merged_with_legacy = true;
            }
            if merged_with_legacy {
                ranked.sort_by(|a, b| a.0.cmp(&b.0));
                ranked.truncate(lim as usize);
            }
        }
    }

    let items: Vec<Value> = ranked.into_iter().map(|(_, v)| v).collect();
    Ok(json!({
        "counts": counts,
        "boundary": boundary,
        "items": items,
    }))
}

pub const INTAKE_DECLINE_REASONS: [&str; 7] = [
    "not-sensible",
    "duplicate",
    "spam",
    "off-topic",
    "abuse",
    "redirection-or-unbounded",
    "sensitive-upstream-hold",
];

#[derive(Clone, Debug)]
pub struct IntakeTaskMeta {
    pub lane: String,
    pub asker_hmac: String,
}

/// Shared active-window pacing state for `question_intake` tasks across approval (`should_defer_to_backlog`),
/// window promotion (`window::refill_window`), and targeted `claim-by-id` (#265599).
#[derive(Clone, Debug, Default)]
pub struct IntakeWindowState {
    pol: IntakePolicy,
    window_cap: i64,
    total_active: i64,
    active_by_asker: HashMap<String, i64>,
    active_by_lane: HashMap<String, i64>,
    backlog_by_task: HashMap<String, IntakeTaskMeta>,
}

impl IntakeWindowState {
    pub fn empty() -> IntakeWindowState {
        IntakeWindowState {
            window_cap: i64::MAX,
            ..Default::default()
        }
    }

    pub fn load(ctx: &Ctx) -> Res<IntakeWindowState> {
        let pol = intake_policy(ctx);
        let win_pol = crate::window::task_window(ctx);
        let window_cap = if win_pol.enabled && win_pol.size > 0 { win_pol.size } else { i64::MAX };
        let mut kinds: Vec<String> = win_pol.kinds.clone();
        if !kinds.iter().any(|k| k == "lead-research") {
            kinds.push("lead-research".into());
        }
        let crate::tasks::AnsweredOrPending { answered, .. } = crate::tasks::answered_or_pending_task_ids(ctx)?;
        let mut a = Args::default();
        let kind_list = a.list(kinds);
        let active_sql = format!(
            "SELECT t.id FROM tasks t INDEXED BY tasks_active_available
             WHERE t.base_state = 'open' AND t.backlog = 0 AND t.kind IN {kind_list}
               AND t.slots > 0
               AND (t.synthetic = 0 OR t.subject IS NULL OR (t.subject NOT LIKE '%#sourcing' AND t.subject NOT LIKE '%#misalignment'))",
        );
        let mut active_ids: HashSet<String> = ctx
            .db
            .all::<String>(&active_sql, a.params())?
            .into_iter()
            .filter(|id| !answered.contains(id))
            .collect();

        let mut active_by_asker: HashMap<String, i64> = HashMap::new();
        let mut active_by_lane: HashMap<String, i64> = HashMap::new();
        let mut backlog_by_task: HashMap<String, IntakeTaskMeta> = HashMap::new();
        for (task_id, lane, asker_hmac, backlog) in ctx.db.all::<(String, String, String, i64)>(
            "SELECT qi.published_task_id, qi.lane, qi.asker_hmac, t.backlog
             FROM question_intake qi
             JOIN tasks t ON t.id = qi.published_task_id
             WHERE qi.state = 'approved' AND qi.published_task_id IS NOT NULL AND t.base_state = 'open'",
            [],
        )? {
            if answered.contains(&task_id) {
                continue;
            }
            if backlog == 0 {
                active_ids.insert(task_id);
                *active_by_asker.entry(asker_hmac).or_default() += 1;
                *active_by_lane.entry(lane).or_default() += 1;
            } else {
                backlog_by_task.insert(task_id, IntakeTaskMeta { lane, asker_hmac });
            }
        }
        Ok(IntakeWindowState {
            pol,
            window_cap,
            total_active: active_ids.len() as i64,
            active_by_asker,
            active_by_lane,
            backlog_by_task,
        })
    }

    pub fn has_backlog_tasks(&self) -> bool {
        !self.backlog_by_task.is_empty()
    }

    pub fn backlog_task_count(&self) -> i64 {
        self.backlog_by_task.len() as i64
    }

    pub fn total_active(&self) -> i64 {
        self.total_active
    }

    pub fn window_cap(&self) -> i64 {
        self.window_cap
    }

    pub fn lane_of_backlog_task(&self, task_id: &str) -> Option<&str> {
        self.backlog_by_task.get(task_id).map(|m| m.lane.as_str())
    }

    fn caps_for_lane(&self, lane: &str) -> (i64, f64) {
        if lane == LANE_TRUSTED {
            (self.pol.trusted_max_active_per_asker, self.pol.trusted_max_window_share)
        } else {
            (self.pol.community_max_active_per_asker, self.pol.community_max_window_share)
        }
    }

    pub fn can_accept_lane_and_asker(
        &self,
        lane: &str,
        asker_hmac: &str,
        non_lane_promotable: i64,
        max_after_batch: i64,
    ) -> bool {
        let (max_per_asker, max_share) = self.caps_for_lane(lane);
        let cur_asker = self.active_by_asker.get(asker_hmac).copied().unwrap_or(0);
        if cur_asker >= max_per_asker {
            return false;
        }
        let cur_lane = self.active_by_lane.get(lane).copied().unwrap_or(0);
        let non_lane_active = (self.total_active - cur_lane).max(0);
        let max_final_window = non_lane_active
            .saturating_add(non_lane_promotable.max(0))
            .saturating_add(cur_lane)
            .saturating_add(1)
            .min(max_after_batch)
            .min(self.window_cap);
        // Only apply percentage window-share deferral once the active offer pool reaches >= 20 tasks so small dev/test suites open immediately.
        if max_final_window >= 20 && (((cur_lane + 1) as f64) / (max_final_window as f64)) > max_share {
            return false;
        }
        true
    }

    pub fn can_accept_task(
        &self,
        task_id: &str,
        non_trusted_promotable: i64,
        non_community_promotable: i64,
        max_after_batch: i64,
    ) -> bool {
        let Some(meta) = self.backlog_by_task.get(task_id) else {
            return true;
        };
        let non_lane_promotable = if meta.lane == LANE_TRUSTED {
            non_trusted_promotable
        } else {
            non_community_promotable
        };
        self.can_accept_lane_and_asker(&meta.lane, &meta.asker_hmac, non_lane_promotable, max_after_batch)
    }

    pub fn record_accepted_task(&mut self, task_id: &str) {
        self.total_active += 1;
        if let Some(meta) = self.backlog_by_task.get(task_id) {
            *self.active_by_asker.entry(meta.asker_hmac.clone()).or_default() += 1;
            *self.active_by_lane.entry(meta.lane.clone()).or_default() += 1;
        }
    }
}

fn should_defer_to_backlog(ctx: &Ctx, _pol: &IntakePolicy, lane: &str, asker_hmac: &str) -> Res<bool> {
    let state = IntakeWindowState::load(ctx)?;
    let max_after = state.total_active().saturating_add(1);
    Ok(!state.can_accept_lane_and_asker(lane, asker_hmac, 0, max_after))
}

/// True when `task_id` is an approved `question_intake` task waiting in `backlog = 1` whose asker or lane is still at cap (#265599).
pub fn is_task_deferred_by_intake_caps(ctx: &Ctx, task_id: &str) -> Res<bool> {
    let has_intake = ctx.db.exists(
        "SELECT 1 FROM question_intake WHERE published_task_id = ? AND state = 'approved'",
        [task_id],
    )?;
    if !has_intake {
        return Ok(false);
    }
    let state = IntakeWindowState::load(ctx)?;
    let max_after = state.total_active().saturating_add(1);
    Ok(!state.can_accept_task(task_id, 0, 0, max_after))
}

/// 1-click single or batch maintainer decision (`POST /api/v1/admin/questions/intake/review` & `question-intake-review` control).
pub fn admin_review_intake(ctx: &Ctx, maintainer: i64, body: &Object, request_id: &str) -> Res<Value> {
    let Some(list) = body.get("decisions").and_then(Value::as_array).filter(|l| (1..=INTAKE_REVIEW_BATCH_MAX).contains(&l.len())) else {
        return invalid(format!("decisions: 1 to {INTAKE_REVIEW_BATCH_MAX} decision objects"));
    };
    let mut results = Vec::with_capacity(list.len());
    for d in list {
        let id = d.get("id").and_then(Value::as_str).unwrap_or("");
        match review_one_intake(ctx, maintainer, id, d, request_id) {
            Ok(v) => results.push(v),
            Err(Error::Api(e)) => results.push(json!({ "id": id, "error": e.reason.as_deref().unwrap_or(e.category.text()) })),
            Err(e) => return Err(e),
        }
    }
    crate::http_community::invalidate_questions_cache(ctx);
    let counts = public_quarantine_queue_view(ctx)?["counts"].clone();
    Ok(json!({
        "results": results,
        "counts": counts,
    }))
}

fn review_one_intake(ctx: &Ctx, maintainer: i64, id: &str, d: &Value, request_id: &str) -> Res<Value> {
    let Some(action) = d.get("decision").and_then(Value::as_str) else {
        return invalid("decision: approve | approve_suggested | decline | hold_sensitive");
    };
    if !matches!(action, "approve" | "approve_suggested" | "decline" | "reject" | "hold_sensitive") {
        return invalid("decision: approve | approve_suggested | decline | hold_sensitive");
    }
    let note = match d.get("note").filter(|n| !n.is_null() && n.as_str() != Some("")) {
        Some(n) => Some(contributor_text(ctx, Some(n), "note", None, Some(NOTE_MAX))?),
        None => None,
    };
    let force = d.get("force") == Some(&Value::Bool(true));
    let pol = intake_policy(ctx);

    let Some(row) = ctx.db.get::<IntakeRow>("SELECT * FROM question_intake WHERE id = ?", [id])? else {
        if id.starts_with("ASK-") && ctx.db.exists("SELECT 1 FROM question_reviews WHERE question = ?", [id])? {
            if action == "hold_sensitive" {
                return invalid("hold_sensitive applies only to quarantined QIN-* items; approve or decline legacy queued ASK-* item");
            }
            return crate::questions::review_legacy_queued_question(ctx, maintainer, id, d, request_id);
        }
        return invalid("id: unknown question_intake ID");
    };
    if row.state != "pending" && row.state != "held" {
        return invalid(format!("already {}", row.state));
    }

    if matches!(action, "decline" | "reject" | "hold_sensitive") {
        let new_state = if action == "hold_sensitive" { "held" } else { "declined" };
        let default_reason = (action == "hold_sensitive").then_some("sensitive-upstream-hold");
        let Some(reason) = d
            .get("reason")
            .and_then(Value::as_str)
            .or(default_reason)
            .filter(|r| INTAKE_DECLINE_REASONS.contains(r) || REJECT_REASONS.contains(r))
        else {
            return invalid(format!("reason: {}", INTAKE_DECLINE_REASONS.join(" | ")));
        };
        let at = ctx.now_iso();
        return ctx.db.tx(|| {
            let cur = ctx.db.get::<String>("SELECT state FROM question_intake WHERE id = ?", [id])?;
            if !matches!(cur.as_deref(), Some("pending" | "held")) {
                return invalid("already decided");
            }
            ctx.db.run(
                "UPDATE question_intake SET state = ?, decision_by = ?, decision_reason = ?, decision_note = ?, decided_at = ? WHERE id = ?",
                params![new_state, maintainer, reason, note, at, id],
            )?;
            operator_audit(
                ctx,
                &format!("u{maintainer}"),
                "question.intake.review",
                id,
                Some(reason),
                &json!({ "decision": new_state, "note": note }),
                request_id,
            )?;
            Ok(json!({ "id": id, "decision": new_state, "reason": reason, "public": false }))
        });
    }

    // Approval path (original, suggested canonicalized rewrite, or maintainer-edited fields).
    let use_suggested = action == "approve_suggested";
    let final_title = match d.get("title").filter(|v| !v.is_null() && v.as_str() != Some("")) {
        Some(v) => contributor_text(ctx, Some(v), "title", None, Some(TITLE_MAX))?,
        None if use_suggested && row.suggested_title.is_some() => row.suggested_title.clone().unwrap(),
        None => row.title.clone(),
    };
    if final_title.contains(['\r', '\n']) {
        return invalid("title: one line");
    }
    let final_question = match d.get("question").filter(|v| !v.is_null() && v.as_str() != Some("")) {
        Some(v) => contributor_text(ctx, Some(v), "question", None, Some(QUESTION_MAX))?,
        None if use_suggested && row.suggested_question.is_some() => row.suggested_question.clone().unwrap(),
        None => row.question.clone(),
    };
    let final_why = match d.get("why") {
        Some(v) if v.is_null() || v.as_str() == Some("") => None,
        Some(v) => Some(contributor_text(ctx, Some(v), "why", None, Some(WHY_MAX))?),
        None if use_suggested && row.suggested_why.is_some() => row.suggested_why.clone(),
        None => row.why.clone(),
    };
    let final_targets: Vec<String> = match d.get("targets") {
        Some(v) if !v.is_null() => targets_of(Some(v))?,
        _ if use_suggested && row.suggested_targets_json.is_some() => {
            targets_of(Some(&parse_json_or(row.suggested_targets_json.as_deref().unwrap_or("[]"), json!([]))))?
        }
        _ => targets_of(Some(&parse_json_or(&row.targets_json, json!([]))))?,
    };

    check_anti_redirection_text("title", &final_title)?;
    check_anti_redirection_text("question", &final_question)?;
    if let Some(w) = final_why.as_deref() {
        check_anti_redirection_text("why", w)?;
    }
    check_question_targets_exist(ctx, &final_targets, None)?;
    check_qt_question_scope(&final_title, &final_question)?;
    check_net_node_question_paths(ctx, &final_title, &final_question, &final_targets)?;

    if !force {
        if let Some(dup) = duplicate_of(ctx, &final_title, &final_question, None)? {
            return invalid(format!("duplicate-of {dup}: decline as duplicate, or approve with \"force\": true"));
        }
    }

    let is_anon = row.attribution == ATTRIBUTION_ANONYMOUS || row.asker_id.is_none();
    let public_author = if is_anon { ANONYMOUS_AUTHOR } else { row.asker_id.unwrap_or(ANONYMOUS_AUTHOR) };
    let (slots, task_priority) = if row.lane == LANE_TRUSTED {
        (pol.trusted_task_slots, pol.trusted_task_priority)
    } else {
        (pol.community_task_slots, pol.community_task_priority)
    };

    ctx.db.tx(|| {
        let cur = ctx.db.get::<String>("SELECT state FROM question_intake WHERE id = ?", [id])?;
        if !matches!(cur.as_deref(), Some("pending" | "held")) {
            return invalid("already decided");
        }
        let defer_backlog = should_defer_to_backlog(ctx, &pol, &row.lane, &row.asker_hmac)?;
        let actor = format!("u{maintainer}");
        let (entry, task_id) = publish_approved_question(
            ctx,
            public_author,
            AskInput {
                title: final_title,
                question: final_question,
                why: final_why,
                targets: final_targets,
                subject: "general".into(),
            },
            slots,
            task_priority,
            is_anon.then_some(row.asker_hmac.as_str()),
            defer_backlog,
            &actor,
            request_id,
        )?;
        let at = ctx.now_iso();
        ctx.db.run(
            "UPDATE question_intake
             SET state = 'approved', decision_by = ?, decision_note = ?, decided_at = ?, published_ask_id = ?, published_task_id = ?
             WHERE id = ?",
            params![maintainer, note, at, entry.id, task_id, id],
        )?;
        operator_audit(
            ctx,
            &actor,
            "question.intake.review",
            id,
            None,
            &json!({ "decision": "approved", "ask_id": entry.id, "task_id": task_id, "deferred_to_backlog": defer_backlog }),
            request_id,
        )?;
        Ok(json!({
            "id": id,
            "decision": "approved",
            "ask_id": entry.id,
            "task": task_id,
            "priority": task_priority,
            "slots": slots,
            "deferred_to_backlog": defer_backlog,
            "public": true,
        }))
    })
}
