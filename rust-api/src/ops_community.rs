//! Reports on records, and the two badge actions: `report`, `confirmHuman`, `acceptAnswer`. The rest is in ops.rs.
use crate::{
    audit::{AuditInput, append_audit}, bugreport::seconds_until_utc_day_reset, context::Ctx, js, people::{is_badge, require_person},
    util::{ApiError, Category, Object, Res, aliased, canonical, fail, hmac_hex, invalid, sha256, utc_day},
};
use rusqlite::params;
use serde_json::{Value, json};

/// Reports a day (UTC), as for bug reports: every report stays in the database, the audit log and its exports.
/// Caps are isolated per report `kind` so high-volume `prior-work` traffic cannot DoS `content-concern` (#48696).
pub const REPORTS_PER_PERSON_PER_DAY: i64 = 25;
pub const PRIOR_WORK_REPORTS_PER_DAY: i64 = 5_000;
pub const CONTENT_CONCERN_REPORTS_PER_DAY: i64 = 1_000;
pub const REPORTS_PER_DAY: i64 = 500;

/// `/^[A-Za-z]+-[A-Za-z0-9-#]+$/`
fn is_object_id(s: &str) -> bool {
    s.len() <= 120 && s.split_once('-').is_some_and(|(p, n)| {
        !p.is_empty() && p.bytes().all(|b| b.is_ascii_alphabetic()) && !n.is_empty() && n.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'-' || b == b'#')
    })
}

/// True when `raw_url` points to a `/tasks/` page on `shrincs.review` (or `ctx.config.site_origin`) or to a repo
/// `tasks/` file on GitHub (`github.com` / `raw.githubusercontent.com`), which is self-referential and invalid as a
/// `prior-work` citation (#248248).
pub(crate) fn is_prior_work_task_url(ctx: &Ctx, raw_url: &str) -> bool {
    let trimmed = js::trim(raw_url);
    let Some(rest) = trimmed
        .strip_prefix("https://")
        .or_else(|| trimmed.strip_prefix("http://"))
        .or_else(|| {
            let lower = trimmed.get(..8).unwrap_or(trimmed).to_ascii_lowercase();
            if lower.starts_with("https://") {
                Some(&trimmed[8..])
            } else if lower.starts_with("http://") {
                Some(&trimmed[7..])
            } else {
                None
            }
        })
    else {
        return false;
    };
    let (authority, path_and_more) = match rest.find('/') {
        Some(idx) => (&rest[..idx], &rest[idx..]),
        None => (rest, "/"),
    };
    let host = authority
        .rsplit_once('@')
        .map_or(authority, |(_, h)| h)
        .split(':')
        .next()
        .unwrap_or("")
        .to_ascii_lowercase();
    let raw_path = path_and_more.split(['?', '#']).next().unwrap_or("/");
    let decoded = js::decode_uri_component(raw_path).unwrap_or_else(|| raw_path.to_owned());
    let mut norm_path = String::with_capacity(decoded.len() + 1);
    let mut prev_slash = false;
    for ch in decoded.chars() {
        let c = if ch == '\\' { '/' } else { ch.to_ascii_lowercase() };
        if c == '/' {
            if !prev_slash {
                norm_path.push('/');
            }
            prev_slash = true;
        } else {
            norm_path.push(c);
            prev_slash = false;
        }
    }
    if norm_path.contains("/tasks/task-") {
        return true;
    }
    let site_host = ctx
        .config
        .site_origin
        .trim_start_matches("https://")
        .trim_start_matches("http://")
        .split(['/', ':'])
        .next()
        .unwrap_or("")
        .to_ascii_lowercase();
    let is_site_host = host == "shrincs.review"
        || host.ends_with(".shrincs.review")
        || (!site_host.is_empty() && (host == site_host || host == format!("www.{site_host}")));
    if is_site_host && (norm_path == "/tasks" || norm_path.starts_with("/tasks/")) {
        return true;
    }
    let repo_prefix = format!("/{}/", ctx.config.content_repo.to_ascii_lowercase());
    if matches!(host.as_str(), "github.com" | "www.github.com" | "raw.githubusercontent.com")
        && let Some(sub) = norm_path.strip_prefix(&repo_prefix)
    {
        // Reject `blob/<ref>/tasks/...`, `tree/<ref>/tasks/...`, `raw/<ref>/tasks/...`, `<ref>/tasks/...`,
        // or `.../refs/heads/<ref>/tasks/...`, while keeping `/pull/...`, `/issues/...`, `/findings/...`, `/graveyard/...`.
        if !sub.starts_with("pull/") && !sub.starts_with("issues/") && !sub.starts_with("discussions/") {
            if sub == "tasks" || sub.starts_with("tasks/") || sub.contains("/tasks/") || sub.ends_with("/tasks") {
                return true;
            }
        }
    }
    false
}

/// POST /api/v1/reports/*. `kind` is "prior-work" or "content-concern" (REQ-556, REQ-573).
pub fn report(ctx: &Ctx, person: i64, kind: &str, body: &Object, request_id: &str) -> Res<Value> {
    // protocol.txt 5.7 sends "lease_id" and 9.3 sends "object_id"; "object" is the original name. All are accepted.
    let object = aliased(body, &["object", "object_id", "lease_id"])?;
    let Some(object) = object.and_then(Value::as_str).filter(|o| is_object_id(o)) else { return invalid("object id (object, object_id or lease_id)") };
    let url = body.get("url").and_then(Value::as_str).map(js::trim);
    let is_url = |u: &str| js::len(u) <= 500 && js::regex(r#"^https?:\/\/[^\s<>"]+$"#, "i").expect("url pattern").is_match(u);
    if url.is_some_and(|u| !is_url(u)) {
        return invalid("url must be a valid http(s) URL (<= 500 chars)");
    }
    if kind == "prior-work" {
        let Some(u) = url else {
            return invalid("url required");
        };
        if is_prior_work_task_url(ctx, u) {
            return invalid("invalid_url: prior-work url must cite an answering record or external prior art, not a /tasks/ task URL");
        }
    }
    // protocol.txt 9.3 names the free text "reason"; "note" is the original name. Both are accepted.
    let note = aliased(body, &["note", "reason"])?.and_then(Value::as_str).map(|t| js::slice(t, 0, 3000));
    ctx.db.tx(|| {
        require_person(ctx, person)?;
        let now = ctx.now_iso();
        let (mine, all) = ctx.db.get::<(Option<i64>, i64)>(
            "SELECT SUM(reporter = ?) AS mine, COUNT(*) AS n FROM reports WHERE at >= ? AND kind = ?",
            params![person, utc_day(ctx.now()), kind],
        )?.unwrap_or_default();
        let global_cap = match kind {
            "prior-work" => PRIOR_WORK_REPORTS_PER_DAY,
            "content-concern" => CONTENT_CONCERN_REPORTS_PER_DAY,
            _ => REPORTS_PER_DAY,
        };
        if mine.unwrap_or(0) >= REPORTS_PER_PERSON_PER_DAY {
            return Err(ApiError::new(Category::LimitReached, "reports-per-person-per-day").retry(seconds_until_utc_day_reset(ctx.now())).into());
        }
        if all >= global_cap {
            return Err(ApiError::new(Category::LimitReached, format!("{kind}-reports-per-day")).retry(seconds_until_utc_day_reset(ctx.now())).into());
        }
        let id = format!("RPT-{}", ctx.random_token(8));
        ctx.db.run(
            "INSERT INTO reports (id, kind, reporter, object, url, note, at, state) VALUES (?, ?, ?, ?, ?, ?, ?, 'open')", params![id, kind, person, object, url, note, now],
        )?;
        append_audit(ctx, AuditInput {
            at: now.clone(), actor: format!("u{person}"), op: if kind == "prior-work" { "report.prior-work" } else { "report.content-concern" }, object: object.into(),
            new_state: Some("open".into()), request_id: request_id.into(), data: json!({ "report": id, "url": url }), ..Default::default()
        })?;
        let triage = format!("TRI-{}", ctx.random_token(8));
        ctx.db.run("INSERT INTO triage_proposals (id, source_report, object, at, state) VALUES (?, ?, ?, ?, 'proposed')", params![triage, id, object, now])?;
        append_audit(ctx, AuditInput {
            at: now, actor: "system:dispatcher".into(), op: "triage.propose", object: triage.clone(), new_state: Some("proposed".into()), reason: Some(format!("{kind} report {id}")),
            request_id: request_id.into(), ..Default::default()
        })?;
        Ok(json!({ "report": id, "triage_proposal": triage, "state": "open" }))
    })
}

// ---- badge actions (REQ-512, REQ-1005) ----------------------------------------------------------------------------------------

pub fn confirm_human(ctx: &Ctx, person: i64, review: &str, request_id: &str) -> Res<Value> {
    if !review.strip_prefix("REV-").is_some_and(|n| n.len() >= 6 && n.bytes().all(|b| b.is_ascii_digit())) {
        return invalid("review id");
    }
    if !is_badge(ctx, person) {
        return fail(Category::NotEligible, "badge-required");
    }
    ctx.db.tx(|| {
        if let Some((by, at)) = ctx.db.get::<(i64, String)>("SELECT person, at FROM human_confirmations WHERE review = ?", [review])? {
            return if by == person { Ok(json!({ "review": review, "confirmed_at": at })) } else { fail(Category::NotEligible, "confirmed-by-another-person") };
        }
        if !ctx.db.exists("SELECT 1 AS x FROM lease_ids WHERE id = ? AND person = ?", params![review, person])? {
            return fail(Category::NotEligible, "review-not-assigned-to-caller");
        }
        let now = ctx.now_iso();
        ctx.db.run("INSERT INTO human_confirmations (review, person, at) VALUES (?, ?, ?)", params![review, person, now])?;
        append_audit(ctx, AuditInput {
            at: now.clone(), actor: format!("u{person}"), op: "review.confirm-human", object: review.into(), new_state: Some("confirmed".into()), request_id: request_id.into(),
            ..Default::default()
        })?;
        Ok(json!({ "review": review, "confirmed_at": now }))
    })
}

/// Queues a signed request for the bot. `discussion` is a number as sent; NaN when it was none.
pub fn accept_answer(ctx: &Ctx, person: i64, discussion: f64, body: &Object, request_id: &str) -> Res<Value> {
    if !is_badge(ctx, person) {
        return fail(Category::NotEligible, "badge-required");
    }
    let Some(discussion) = js::integer(Some(&js::num(discussion))).filter(|d| *d >= 1) else { return invalid("discussion") };
    let Some(comment) = body.get("comment_id").and_then(Value::as_str).filter(|c| !c.is_empty()) else { return invalid("comment_id") };
    let id = format!("BOT-{}", &sha256(format!("{discussion}:{comment}"))[..16]);
    ctx.db.tx(|| {
        if let Some(at) = ctx.db.get::<String>("SELECT at FROM bot_requests WHERE id = ?", [&id])? {
            return Ok(json!({ "request": id, "state": "queued", "at": at }));
        }
        let now = ctx.now_iso();
        let payload = canonical(&json!({ "op": "markDiscussionCommentAsAnswer", "discussion": discussion, "comment_id": comment, "on_behalf_of": person, "at": now }));
        let signature = format!("sha256={}", hmac_hex(&ctx.secrets.bot_request_key, &payload));
        ctx.db.run("INSERT INTO bot_requests (id, kind, payload, signature, at, state) VALUES (?, 'accept-answer', ?, ?, ?, 'queued')", [&id, &payload, &signature, &now])?;
        append_audit(ctx, AuditInput {
            at: now.clone(), actor: format!("u{person}"), op: "question.accept-answer", object: format!("discussion:{discussion}"), new_state: Some("queued".into()),
            request_id: request_id.into(), data: json!({ "request": id, "comment_id": comment }), ..Default::default()
        })?;
        Ok(json!({ "request": id, "state": "queued", "at": now }))
    })
}
