//! Maintainer commands.
use crate::{
    app::{self, Lane, Route, mutation, plain}, auth::{Auth, check_maintainer_fresh}, context::Ctx, http_boundary::{Reply, TaskRequest, attempt}, js,
    mutation_boundary::Access::{Maintainer, Steward}, ops::{self, ControlActor}, questions, util::{Object, Res},
};
use serde_json::Value;

/// Only reassignment permits a run credential in place of a fresh maintainer session. ADR 0030: the two control paths miss
/// routing altogether unless `admin_http_controls` is on (app.rs).
pub const ROUTES: &[Route] = &[
    mutation("POST", "/api/v1/admin/leases/:id/reassign", Steward, reassign),
    mutation("POST", "/api/v1/admin/leases/:id/revoke", Maintainer, revoke),
    mutation("POST", "/api/v1/admin/questions/review", Maintainer, review_questions),
    plain("GET", "/api/v1/admin/questions/intake", Lane::Try, list_question_intake),
    mutation("POST", "/api/v1/admin/questions/intake/review", Maintainer, review_question_intake),
    mutation("POST", "/api/v1/admin/prs/:pr/approve-runner", Maintainer, approve),
    plain("GET", "/api/v1/admin/ops/live", Lane::Try, admin_ops_live),
    mutation("POST", "/api/v1/admin/control", Maintainer, control),
    plain("GET", "/api/v1/admin/controls", Lane::Write, list),
];

fn actor(a: &Auth) -> String {
    if a.session.role == "orchestrator" { format!("orchestrator:{}", a.session.run_id.as_ref().unwrap_or(&a.session.id)) } else { format!("u{}", a.person) }
}

// Every command but the question review needs a top-level `reason`: each function in ops.rs looks at it first.

fn reassign(ctx: &Ctx, a: &Auth, body: &Object, c: &TaskRequest) -> Res<Value> {
    ops::reassign(ctx, &actor(a), c.param("id"), body, &c.request_id)
}

fn revoke(ctx: &Ctx, a: &Auth, body: &Object, c: &TaskRequest) -> Res<Value> {
    ops::revoke(ctx, &actor(a), c.param("id"), body, &c.request_id)
}

/// Question review validates each decision separately.
fn review_questions(ctx: &Ctx, a: &Auth, body: &Object, c: &TaskRequest) -> Res<Value> {
    questions::review_questions(ctx, a.person, body, &c.request_id)
}

fn list_question_intake(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    let a = attempt(app::require_auth(ctx, c))?;
    attempt(check_maintainer_fresh(ctx, &a))?;
    let limit = c.query("limit").and_then(|v| v.parse::<usize>().ok()).unwrap_or(100);
    Ok(Reply::json_reply(&attempt(crate::question_intake::admin_list_intake(
        ctx,
        c.query("state"),
        c.query("lane"),
        limit,
    ))?))
}

fn review_question_intake(ctx: &Ctx, a: &Auth, body: &Object, c: &TaskRequest) -> Res<Value> {
    crate::question_intake::admin_review_intake(ctx, a.person, body, &c.request_id)
}

fn approve(ctx: &Ctx, a: &Auth, body: &Object, c: &TaskRequest) -> Res<Value> {
    ops::approve_runner(ctx, a.person, js::to_number(c.param("pr")), body, &c.request_id)
}

fn control(ctx: &Ctx, a: &Auth, body: &Object, c: &TaskRequest) -> Res<Value> {
    ops::control(ctx, ControlActor::Person(a.person), body, &c.request_id)
}

/// A plain route: it checks the maintainer itself.
fn list(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    let a = attempt(app::require_auth(ctx, c))?;
    attempt(check_maintainer_fresh(ctx, &a))?;
    Ok(Reply::json_reply(&attempt(ops::list_controls(ctx))?))
}

/// Read-only Maintainer Tactical Overlay feed: accepts a 24h maintainer browser session and reports remaining 15m write freshness.
fn admin_ops_live(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    let a = attempt(app::require_auth(ctx, c))?;
    let viewer = attempt(crate::ops_live::check_maintainer_browser_read(ctx, &a))?;
    Ok(Reply::json_reply(&attempt(crate::ops_live::build_admin_ops_live(ctx, viewer))?)
        .header("x-robots-tag", "noindex, nofollow"))
}
