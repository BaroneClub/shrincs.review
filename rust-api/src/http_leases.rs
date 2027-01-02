//! Public lease reads. The unauthenticated detail never includes notes; an authenticated holder may pass `?include_notes=1` for uncached note read-back.
use crate::{
    app::{Lane, Route, cached, plain, unauth_call}, auth,
    checker::{envelope::{envelope, new_boundary}, text::neutralize},
    context::Ctx, http_boundary::{Reply, TaskRequest, attempt, read_body}, http_internal::verify_request, http_mcp, js,
    leases::{active_holder_lease_ids, lease_row, maybe_elide_known_template, work_packet},
    mcp::tools::{ToolError, validate_draft_for_lease},
    snapshot::{LeaseSelection, read_leases},
    util::{Error, MIN, Res, iso, parse_json_or},
};
use serde_json::{Value, json};

/// `?include_grace=1` is a signed call: the cache wrapper passes it straight to the handler, which spends
/// `unauth_call(.., "internal")` and checks the signature.
pub const ROUTES: &[Route] = &[
    cached("/api/v1/leases", Lane::Read, list),
    cached("/api/v1/leases/:id", Lane::Read, detail),
    plain("POST", "/api/v1/leases/:id/presubmit", Lane::Read, presubmit),
];

fn list(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    // Match the cache bypass exactly, including the first value of a repeated parameter.
    if c.query("include_grace") == Some("1") {
        return signed_list(ctx, c);
    }
    if c.query("mine") == Some("1") {
        return mine_list(ctx, c);
    }
    let mut leases = json!(read_leases(ctx, LeaseSelection::Active)?);
    crate::issue_map::add_known_sublayers(ctx, &mut leases);
    Ok(Reply::json(200, &json!({ "generated_at": ctx.now_iso(), "leases": leases })))
}

/// The signed listing with the leases in their grace period. Only this one omits `generated_at`.
fn signed_list(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    match unauth_call(ctx, c, "internal").and_then(|()| verify_request(ctx, c, "")) {
        Ok(_) => {}
        // These failures are part of the route's contract, so its framework encodes them.
        Err(Error::Api(e)) => {
            let r = Reply::json(e.status, &e.to_json());
            return Ok(match e.retry_after { Some(s) => r.header("retry-after", js::number_text(s)), None => r });
        }
        Err(e) => return Err(e),
    }
    let grace = js::number_of(ctx.policy.at(&["leases", "grace_minutes"])) * MIN as f64;
    if !grace.is_finite() {
        return Err(Error::Internal("leases.grace_minutes is not a number".into()));
    }
    let since = iso((ctx.now() as f64 - grace) as i64);
    Ok(Reply::json_reply(&json!({ "leases": read_leases(ctx, LeaseSelection::GraceSince(&since))? })))
}

/// The authenticated holder's active, unexpired lease IDs. Holder-only discovery when the lease ID was lost with the
/// `/leases/next` response (issues 51930, 40184). Only IDs are listed; recover one work packet at a time with
/// `GET /leases/:id?include_packet=1`. Read only, no settlement or sweep.
fn mine_list(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    let Some(a) = auth::authenticate(ctx, c.header("authorization").as_deref(), c.header("cookie").as_deref())? else {
        return Ok(Reply::json(401, &json!({ "error": "unauthenticated" })));
    };
    let now = ctx.now_iso();
    let leases = active_holder_lease_ids(ctx, a.person, &now)?
        .into_iter().map(|id| json!({ "id": id })).collect::<Vec<Value>>();
    Ok(Reply::json_reply(&json!({ "generated_at": now, "leases": leases })))
}

fn detail(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    // Opt-in recovery read for a holder whose `/leases/next` reply was lost (issues 51930, 51776, 51501, 40184, 52198).
    if c.query("include_packet") == Some("1") {
        return holder_packet(ctx, c);
    }
    // Opt-in uncached holder-only note read-back (while public/non-holder detail responses stay note-free and
    // GET /api/v1/leases preserves its 15s public snapshot cache per REQ-604).
    if c.query("include_notes") == Some("1") {
        return holder_notes(ctx, c);
    }
    let Some(Value::Object(mut lease)) = read_leases(ctx, LeaseSelection::Id(c.param("id")))?.pop() else {
        return Ok(Reply::json(404, &json!({ "error": "invalid-input", "reason": "not-found: lease" })));
    };
    lease.shift_remove("notes");
    Ok(Reply::json(200, &lease.into()))
}

/// Uncached authenticated holder-only read of a lease detail with its own notes (canonical neutralized + enveloped text).
/// Unauthenticated requests return 401; missing or non-holder leases share the public 404.
fn holder_notes(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    let Some(a) = auth::authenticate(ctx, c.header("authorization").as_deref(), c.header("cookie").as_deref())? else {
        return Ok(Reply::json(401, &json!({ "error": "unauthenticated" })));
    };
    let id = c.param("id");
    let Some(row) = lease_row(ctx, id)?.filter(|l| l.holder == a.person) else {
        return Ok(Reply::json(404, &json!({ "error": "invalid-input", "reason": "not-found: lease" })));
    };
    let Some(Value::Object(mut lease)) = read_leases(ctx, LeaseSelection::Id(&row.id))?.pop() else {
        return Ok(Reply::json(404, &json!({ "error": "invalid-input", "reason": "not-found: lease" })));
    };
    let boundary = new_boundary(ctx);
    let rows = ctx.db.all::<(i64, String, String, String, String, i64)>(
        "SELECT seq, type, at, content, flags, author FROM notes WHERE lease = ? ORDER BY seq LIMIT 250",
        [&row.id],
    )?;
    let notes: Vec<Value> = rows.into_iter().map(|(seq, kind, at, content, flags, author)| {
        let clean = neutralize(&content);
        let enveloped = envelope(ctx, &clean, &format!("{}#note-{seq}", row.id), Some(author), Some(&boundary));
        json!({
            "seq": seq, "type": kind, "at": at, "flags": parse_json_or(&flags, json!([])), "content": enveloped,
        })
    }).collect();
    lease.insert("boundary".into(), boundary.into());
    lease.insert("notes".into(), notes.into());
    Ok(Reply::json_reply(&lease.into()))
}

/// The authenticated holder's recovery read of an active, unexpired lease's work packet. Read only: no settlement or sweep.
/// Missing, non-holder, inactive and overdue leases share the public 404.
fn holder_packet(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    let Some(a) = auth::authenticate(ctx, c.header("authorization").as_deref(), c.header("cookie").as_deref())? else {
        return Ok(Reply::json(401, &json!({ "error": "unauthenticated" })));
    };
    let now = ctx.now_iso();
    let Some(lease) = lease_row(ctx, c.param("id"))?.filter(|l| {
        l.holder == a.person && l.state == "active" && l.expires_at > now && l.hard_deadline > now
    }) else {
        return Ok(Reply::json(404, &json!({ "error": "invalid-input", "reason": "not-found: lease" })));
    };
    let pkt = maybe_elide_known_template(work_packet(ctx, &lease)?, c.query("known_template_sha256"));
    Ok(Reply::json_reply(&pkt))
}

/// Read-only lease-bound draft preflight (`POST /api/v1/leases/:id/presubmit`, `Lane::Read`):
/// runs on a pooled read-only SQLite connection with zero writer contention and zero `Idempotency-Key` requirement.
/// Pre-binds `branch` and `task` from the holder's lease when omitted and checks schema, content/quote lint, pin
/// citations, link rules, prior-work citations, branch/task/lease binding, PR title/body F4+F5+form agreement,
/// commit trailers, and sequential record ID reservations.
fn presubmit(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    let auth = match attempt(http_mcp::limits_auth(ctx, c)) {
        Ok(Some(a)) => a,
        Ok(None) => return Ok(Reply::json(401, &json!({ "error": "unauthenticated" }))),
        Err(Error::Api(e)) => {
            let r = Reply::json(e.status, &e.to_json());
            return Ok(match e.retry_after {
                Some(s) => r.header("retry-after", js::number_text(s)),
                None => r,
            });
        }
        Err(e) => return Err(e),
    };
    let Some(lease) = lease_row(ctx, c.param("id"))?.filter(|l| l.holder == auth.person) else {
        return Ok(Reply::json(404, &json!({ "error": "invalid-input", "reason": "not-found: lease" })));
    };
    let max_bytes = ctx.policy.rate("mcp_body_limit_bytes", 131_072.0) as usize;
    let body = match attempt(read_body(c, max_bytes)) {
        Ok(b) => b,
        Err(Error::Api(e)) => return Ok(Reply::json(e.status, &e.to_json())),
        Err(e) => return Err(e),
    };
    let Some(Value::Object(args)) = js::parse(&body) else {
        return Ok(Reply::json(400, &json!({ "error": "invalid-input", "reason": "body must be a JSON object" })));
    };
    let lease_reserved = ctx.db.all::<String>("SELECT id FROM lease_ids WHERE lease = ? ORDER BY id", [&lease.id])?;
    let holder_reserved = ctx.db.all::<String>("SELECT id FROM lease_ids WHERE person = ? ORDER BY id", [auth.person])?;
    match validate_draft_for_lease(ctx, &lease, &lease_reserved, &holder_reserved, &args) {
        Ok(res) => Ok(Reply::json_reply(&res)),
        Err(ToolError::InvalidParams(msg) | ToolError::TooLarge(msg)) => {
            Ok(Reply::json(400, &json!({ "error": "invalid-input", "reason": msg })))
        }
        Err(ToolError::Other(e)) => Err(e),
    }
}
