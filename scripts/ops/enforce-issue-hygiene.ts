#!/usr/bin/env bun
// Standalone + scheduled Issue & Comment Hygiene Auto-Enforcer.
//
// Shares the exact same `infra/lambdas/hygiene/spam-guard.ts` rule engine as the real-time hygiene Lambda,
// running on GitHub Actions' isolated GITHUB_TOKEN (`contents: read`, `issues: write`) so overflow enforcement
// never consumes `shrincs-review-bot`'s 5,000 req/hr quota.
//
// Usage:
//   bun scripts/ops/enforce-issue-hygiene.ts [--since-minutes 60] [--dry-run | --apply] [--block-org]
//   bun scripts/ops/enforce-issue-hygiene.ts --help
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import { join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import {
  evaluateSpamGuard,
  parseExtraBlockedDomains,
  REMOVED_MALWARE_ISSUE_BODY,
  REMOVED_MALWARE_ISSUE_TITLE,
  REMOVED_UNTRUSTED_ISSUE_BODY,
  REMOVED_UNTRUSTED_ISSUE_TITLE,
  UNTRUSTED_COMMENT_GUIDANCE,
  type SpamGuardPerson,
  type SpamGuardSurface,
  type SpamGuardVerdict,
} from "../../infra/lambdas/hygiene/spam-guard.ts";

export const DEFAULT_REPO = "shrincsnet/shrincs.review";
export const DEFAULT_API_BASE = "https://api.github.com";

export interface EnforceArgs {
  repo: string;
  sinceMinutes: number;
  apply: boolean;
  blockOrg: boolean;
  knownContributors?: string;
  peopleDir: string;
  maintainersFile?: string;
  maxWrites: number;
  guidanceReplies: boolean;
  skipPrComments: boolean;
  enforceNonTextWithoutRoster: boolean;
  help: boolean;
}

export interface GhIssueItem {
  number: number;
  title: string;
  body: string | null;
  state: string;
  updated_at?: string;
  author_association?: string | null;
  user: { id: number; login: string; type?: string } | null;
  pull_request?: unknown;
}

export interface GhCommentItem {
  id: number;
  node_id?: string | null;
  body: string | null;
  updated_at?: string;
  issue_url: string;
  author_association?: string | null;
  user: { id: number; login: string; type?: string } | null;
}

export interface EnforceActionRecord {
  surface: SpamGuardSurface;
  number: number;
  commentId?: number;
  authorLogin: string | null;
  authorId: number | null;
  authorAssociation: string | null;
  trust: SpamGuardVerdict["trust"];
  ruleId: SpamGuardVerdict["ruleId"];
  action: SpamGuardVerdict["action"];
  reasons: string[];
  bodySha256: string;
  promptInjection: boolean;
  applied: boolean;
  skippedReason?: string;
  blocked?: "blocked" | "unavailable" | "skipped";
}

export interface EnforceSummary {
  repo: string;
  since: string;
  dryRun: boolean;
  scannedIssues: number;
  scannedComments: number;
  flagged: EnforceActionRecord[];
  writesUsed: number;
  budgetCapped: boolean;
}

/** Enforces protocol F4: writes are permitted only inside `shrincsnet/*`. */
export function assertAllowedRepo(repo: string): void {
  if (!/^shrincsnet\/[A-Za-z0-9._-]+$/i.test(repo)) {
    throw new Error(`refused repo "${repo}": writes are restricted to shrincsnet/*`);
  }
}

export function parseArgs(argv: readonly string[], env: Record<string, string | undefined> = process.env): EnforceArgs {
  const out: EnforceArgs = {
    repo: env.GITHUB_REPOSITORY && /^shrincsnet\//i.test(env.GITHUB_REPOSITORY) ? env.GITHUB_REPOSITORY : DEFAULT_REPO,
    sinceMinutes: 60,
    apply: false,
    blockOrg: false,
    peopleDir: "people",
    maxWrites: 50,
    guidanceReplies: env.SPAM_GUARD_GUIDANCE_REPLIES !== "false",
    skipPrComments: false,
    enforceNonTextWithoutRoster: false,
    help: false,
  };
  for (let i = 0; i < argv.length; i++) {
    const k = argv[i]!;
    const val = (): string => {
      const v = argv[++i];
      if (v === undefined || v.startsWith("--")) throw new Error(`${k} requires a value`);
      return v;
    };
    const posInt = (name: string): number => {
      const n = Number(val());
      if (!Number.isInteger(n) || n <= 0) throw new Error(`${name} must be a positive integer`);
      return n;
    };
    switch (k) {
      case "--help":
      case "-h":
        out.help = true;
        break;
      case "--repo":
        out.repo = val();
        break;
      case "--since-minutes":
        out.sinceMinutes = posInt("--since-minutes");
        break;
      case "--dry-run":
        out.apply = false;
        break;
      case "--apply":
        out.apply = true;
        break;
      case "--block-org":
        out.blockOrg = true;
        break;
      case "--known-contributors":
        out.knownContributors = val();
        break;
      case "--people-dir":
        out.peopleDir = val();
        break;
      case "--maintainers-file":
        out.maintainersFile = val();
        break;
      case "--max-writes":
        out.maxWrites = posInt("--max-writes");
        break;
      case "--no-guidance":
        out.guidanceReplies = false;
        break;
      case "--skip-pr-comments":
        out.skipPrComments = true;
        break;
      case "--enforce-non-text-without-roster":
        out.enforceNonTextWithoutRoster = true;
        break;
      default:
        throw new Error(`unknown option: ${k}`);
    }
  }
  assertAllowedRepo(out.repo);
  return out;
}

/** Extract strictly the YAML front-matter block (`---` at byte 0 through closing `---`), never the Markdown body. */
function extractYamlFrontMatterBlock(text: string): string | null {
  const clean = text.startsWith("\uFEFF") ? text.slice(1) : text;
  const open = /^---[ \t]*\r?\n/.exec(clean);
  if (!open) return null;
  const rest = clean.slice(open[0].length);
  const close = /^(?:---|\.\.\.)[ \t]*(?:\r?\n|$)/m.exec(rest);
  if (!close) return null;
  return rest.slice(0, close.index);
}

/** Extract a top-level `login:` value from a YAML block without trusting nested or Markdown body lines. */
function extractYamlTopLevelLogin(yamlBlock: string): string | null {
  for (const rawLine of yamlBlock.split(/\r?\n/)) {
    const m = /^login[ \t]*:[ \t]*(?:"([A-Za-z0-9-]+)"|'([A-Za-z0-9-]+)'|([A-Za-z0-9-]+))[ \t]*(?:#.*)?$/.exec(rawLine);
    if (m) return m[1] ?? m[2] ?? m[3] ?? null;
  }
  return null;
}

/** Parse `login` entries under the top-level `maintainers:` sequence in `governance/maintainers.yaml` (zero npm deps). */
function parseMaintainersYamlLogins(text: string): string[] {
  const logins: string[] = [];
  let inMaintainers = false;
  for (const rawLine of text.split(/\r?\n/)) {
    const trimmed = rawLine.trim();
    if (!trimmed || trimmed.startsWith("#")) continue;
    if (/^[A-Za-z0-9_-]+[ \t]*:/.test(rawLine)) {
      inMaintainers = /^maintainers[ \t]*:[ \t]*(?:#.*)?$/.test(rawLine);
      continue;
    }
    if (!inMaintainers) continue;
    const m = /^[ \t]+(?:-[ \t]+)?login[ \t]*:[ \t]*(?:"([A-Za-z0-9-]+)"|'([A-Za-z0-9-]+)'|([A-Za-z0-9-]+))[ \t]*(?:#.*)?$/.exec(
      rawLine,
    );
    const login = m?.[1] ?? m?.[2] ?? m?.[3];
    if (login) logins.push(login);
  }
  return logins;
}

/**
 * Loads known contributor logins from `people/` (login presence only — NEVER trusting self-authored `people/*` files
 * for `maintainer`, `tier`, or `mergedCount`), `--known-contributors`, and CODEOWNERS-protected `maintainersFile`
 * (`governance/maintainers.yaml`).
 */
export function loadKnownContributors(opts: {
  peopleDir?: string;
  knownContributors?: string;
  maintainersFile?: string;
}): Map<string, SpamGuardPerson> {
  const out = new Map<string, SpamGuardPerson>();

  const normalizeKey = (login: string): string | null => {
    const k = login.trim().toLowerCase();
    return /^[a-z0-9](?:[a-z0-9-]{0,38})$/.test(k) ? k : null;
  };

  if (opts.peopleDir && existsSync(opts.peopleDir) && statSync(opts.peopleDir).isDirectory()) {
    for (const entry of readdirSync(opts.peopleDir)) {
      if (entry.startsWith(".")) continue;
      const full = join(opts.peopleDir, entry);
      if (!statSync(full).isFile()) continue;
      const ext = entry.slice(entry.lastIndexOf(".")).toLowerCase();
      if (![".md", ".yaml", ".yml", ".json"].includes(ext)) continue;
      try {
        const text = readFileSync(full, "utf8");
        let login: string | null = null;
        if (ext === ".json") {
          const parsed = JSON.parse(text) as Record<string, unknown>;
          if (typeof parsed.login === "string") login = parsed.login;
        } else if (ext === ".md") {
          const fm = extractYamlFrontMatterBlock(text);
          if (fm !== null) login = extractYamlTopLevelLogin(fm);
        } else {
          const block = text.startsWith("---") ? (extractYamlFrontMatterBlock(text) ?? "") : text;
          login = extractYamlTopLevelLogin(block);
        }
        const key = login ? normalizeKey(login) : null;
        if (key && !out.has(key)) {
          // Never trust `people/*` for `maintainer`, `tier`, or `mergedCount`.
          out.set(key, {});
        }
      } catch {
        // Ignore malformed optional people files; fail closed to untrusted.
      }
    }
  }

  if (opts.knownContributors) {
    const addEarned = (login: string) => {
      const key = normalizeKey(login);
      if (!key) return;
      const prev = out.get(key) ?? {};
      out.set(key, { ...prev, mergedCount: Math.max(1, prev.mergedCount ?? 0) });
    };
    const spec = opts.knownContributors.trim();
    if (spec && existsSync(spec) && statSync(spec).isFile()) {
      for (const line of readFileSync(spec, "utf8").split(/\r?\n/)) {
        const clean = line.replace(/#.*$/, "").trim();
        if (clean) addEarned(clean);
      }
    } else if (spec) {
      for (const part of spec.split(/[\s,]+/)) {
        if (part.trim()) addEarned(part);
      }
    }
  }

  if (opts.maintainersFile) {
    const mf = opts.maintainersFile.trim();
    if (mf && existsSync(mf) && statSync(mf).isFile()) {
      for (const login of parseMaintainersYamlLogins(readFileSync(mf, "utf8"))) {
        const key = normalizeKey(login);
        if (!key) continue;
        const prev = out.get(key) ?? {};
        out.set(key, { ...prev, maintainer: true });
      }
    }
  }

  return out;
}

export function issueNumberFromUrl(issueUrl: string): number {
  const m = /\/issues\/(\d+)$/.exec(issueUrl);
  return m ? Number(m[1]) : 0;
}

function parseNextLink(header: string | null): string | undefined {
  if (!header) return undefined;
  for (const part of header.split(",")) {
    const m = /<([^>]+)>\s*;\s*rel="next"/.exec(part.trim());
    if (m) return m[1];
  }
  return undefined;
}

export interface EnforceDeps {
  token?: string;
  apiBase?: string;
  fetch?: typeof globalThis.fetch;
  now?: () => number;
  extraBlockedDomains?: readonly string[];
}

export async function runEnforceIssueHygiene(args: EnforceArgs, deps: EnforceDeps = {}): Promise<EnforceSummary> {
  assertAllowedRepo(args.repo);
  const fetchFn = deps.fetch ?? globalThis.fetch;
  const apiBase = (deps.apiBase ?? DEFAULT_API_BASE).replace(/\/+$/, "");
  const origin = new URL(apiBase).origin;
  const token = deps.token ?? process.env.GITHUB_TOKEN ?? process.env.GH_TOKEN ?? "";
  const nowMs = deps.now ?? Date.now;
  const sinceIso = new Date(nowMs() - args.sinceMinutes * 60_000).toISOString();
  const extraBlockedDomains = deps.extraBlockedDomains ?? parseExtraBlockedDomains(process.env.SPAM_GUARD_EXTRA_DOMAINS);
  const contributorRoster = loadKnownContributors({
    peopleDir: args.peopleDir,
    knownContributors: args.knownContributors,
  });
  const hasContributorRoster = contributorRoster.size > 0;
  const knownPeople = args.maintainersFile
    ? loadKnownContributors({
        peopleDir: args.peopleDir,
        knownContributors: args.knownContributors,
        maintainersFile: args.maintainersFile,
      })
    : contributorRoster;

  const headers = (): Record<string, string> => ({
    accept: "application/vnd.github+json",
    "x-github-api-version": "2022-11-28",
    "user-agent": "shrincs-issue-hygiene-guard",
    ...(token ? { authorization: `Bearer ${token}` } : {}),
  });

  const ghGet = async <T>(url: string): Promise<{ status: number; data: T; next?: string }> => {
    const u = new URL(url, apiBase);
    if (u.origin !== origin) throw new Error(`refusing cross-origin request to ${u.origin}`);
    const res = await fetchFn(u.toString(), { method: "GET", headers: headers() });
    if (!res.ok) {
      throw new Error(`GitHub GET ${u.pathname} failed with ${res.status}`);
    }
    const data = (await res.json()) as T;
    return { status: res.status, data, next: parseNextLink(res.headers.get("link")) };
  };

  const ghWrite = async (method: "PATCH" | "POST" | "PUT" | "DELETE", path: string, body?: unknown, allowStatuses: readonly number[] = []): Promise<number> => {
    // Protocol F4 guard
    const lower = path.toLowerCase();
    if (!lower.startsWith("/repos/shrincsnet/") && !lower.startsWith("/orgs/shrincsnet/")) {
      throw new Error(`refusing write outside shrincsnet: ${method} ${path}`);
    }
    const res = await fetchFn(`${apiBase}${path}`, {
      method,
      headers: {
        ...headers(),
        ...(body !== undefined ? { "content-type": "application/json" } : {}),
      },
      body: body !== undefined ? JSON.stringify(body) : undefined,
    });
    if (!res.ok && !allowStatuses.includes(res.status)) {
      throw new Error(`GitHub ${method} ${path} failed with ${res.status}`);
    }
    return res.status;
  };

  const paginate = async <T>(initialUrl: string, maxPages: number): Promise<T[]> => {
    const items: T[] = [];
    let next: string | undefined = initialUrl;
    for (let page = 0; next && page < maxPages; page++) {
      const r: { status: number; data: T[]; next?: string } = await ghGet<T[]>(next);
      items.push(...r.data);
      next = r.next;
    }
    return items;
  };

  const repoPath = `/repos/${args.repo}`;
  const org = args.repo.split("/")[0]!;

  // 1. Fetch open issues updated in window
  const issuesUrl = `${apiBase}${repoPath}/issues?state=open&sort=updated&direction=desc&since=${encodeURIComponent(sinceIso)}&per_page=100`;
  const rawIssues = await paginate<GhIssueItem>(issuesUrl, 5);
  const issueMeta = new Map<number, { authorId: number | null; isPr: boolean }>();
  const openIssues: GhIssueItem[] = [];
  for (const item of rawIssues) {
    const isPr = item.pull_request !== undefined && item.pull_request !== null;
    issueMeta.set(item.number, { authorId: item.user?.id ?? null, isPr });
    if (!isPr) openIssues.push(item);
  }

  // 2. Fetch issue/PR comments updated in window
  const commentsUrl = `${apiBase}${repoPath}/issues/comments?sort=updated&direction=desc&since=${encodeURIComponent(sinceIso)}&per_page=100`;
  const comments = await paginate<GhCommentItem>(commentsUrl, 10);

  let writesUsed = 0;
  let budgetCapped = false;
  const guidancePosted = new Set<number>();
  const flagged: EnforceActionRecord[] = [];

  const claimWrite = (): boolean => {
    if (writesUsed >= args.maxWrites) {
      budgetCapped = true;
      return false;
    }
    writesUsed++;
    return true;
  };

  const lookupPerson = (login: string | null | undefined): SpamGuardPerson | undefined =>
    login ? knownPeople.get(login.toLowerCase()) : undefined;

  // 3. Evaluate open issues
  for (const issue of openIssues) {
    const authorLogin = issue.user?.login ?? null;
    const authorId = issue.user?.id ?? null;
    const verdict = evaluateSpamGuard({
      surface: "issue",
      action: "opened",
      title: issue.title,
      body: issue.body ?? "",
      authorLogin,
      authorId,
      authorType: issue.user?.type ?? null,
      authorAssociation: issue.author_association ?? null,
      isOwnThread: true,
      person: lookupPerson(authorLogin),
      extraBlockedDomains,
    });
    if (verdict.action === "allow" && !verdict.promptInjection) continue;

    const record: EnforceActionRecord = {
      surface: "issue",
      number: issue.number,
      authorLogin,
      authorId,
      authorAssociation: issue.author_association ?? null,
      trust: verdict.trust,
      ruleId: verdict.ruleId,
      action: verdict.action,
      reasons: verdict.reasons,
      bodySha256: verdict.bodySha256,
      promptInjection: verdict.promptInjection,
      applied: false,
    };

    if (args.apply && verdict.action === "scrub-close-lock-and-block") {
      if (claimWrite()) {
        const st = await ghWrite("PATCH", `${repoPath}/issues/${issue.number}`, {
          title: REMOVED_MALWARE_ISSUE_TITLE,
          body: REMOVED_MALWARE_ISSUE_BODY,
          state: "closed",
          state_reason: "not_planned",
        }, [403, 404, 422]);
        record.applied = st >= 200 && st < 300;
        if (!record.applied) record.skippedReason = `http-${st}`;
        if (record.applied && claimWrite()) {
          await ghWrite("PUT", `${repoPath}/issues/${issue.number}/lock`, { lock_reason: "spam" }, [403, 404, 422]);
        }
        if (args.blockOrg && verdict.shouldBlock && verdict.trust === "untrusted" && authorLogin && claimWrite()) {
          const bst = await ghWrite("PUT", `/orgs/${encodeURIComponent(org)}/blocks/${encodeURIComponent(authorLogin)}`, undefined, [204, 403, 404, 422]);
          record.blocked = bst >= 200 && bst < 300 ? "blocked" : "unavailable";
        }
      }
    } else if (args.apply && verdict.action === "scrub-close-untrusted-markup") {
      if (!hasContributorRoster && !args.enforceNonTextWithoutRoster) {
        record.skippedReason = "no-contributor-roster";
      } else if (claimWrite()) {
        const st = await ghWrite("PATCH", `${repoPath}/issues/${issue.number}`, {
          title: REMOVED_UNTRUSTED_ISSUE_TITLE,
          body: REMOVED_UNTRUSTED_ISSUE_BODY,
          state: "closed",
          state_reason: "not_planned",
        }, [403, 404, 422]);
        record.applied = st >= 200 && st < 300;
        if (!record.applied) record.skippedReason = `http-${st}`;
      }
    }
    flagged.push(record);
  }

  // 4. Evaluate issue & PR comments
  for (const comment of comments) {
    const issueNumber = issueNumberFromUrl(comment.issue_url);
    const authorLogin = comment.user?.login ?? null;
    const authorId = comment.user?.id ?? null;
    const person = lookupPerson(authorLogin);
    let meta = issueMeta.get(issueNumber);
    if (args.skipPrComments && meta?.isPr) continue;

    // Pure CPU pre-check with zero extra GETs on benign comments!
    let verdict = evaluateSpamGuard({
      surface: meta?.isPr ? "pr_comment" : "issue_comment",
      action: "created",
      body: comment.body ?? "",
      authorLogin,
      authorId,
      authorType: comment.user?.type ?? null,
      authorAssociation: comment.author_association ?? null,
      isOwnThread: meta !== undefined && authorId !== null && meta.authorId !== null && authorId === meta.authorId,
      person,
      extraBlockedDomains,
    });
    if (verdict.action === "allow" && !verdict.promptInjection) continue;

    // Lazy lookup of issue ownership ONLY when a comment actually triggered a non-exempt rule and wasn't in openIssues.
    if (meta === undefined && issueNumber > 0 && verdict.trust === "untrusted") {
      try {
        const fetched = await ghGet<GhIssueItem>(`${apiBase}${repoPath}/issues/${issueNumber}`);
        meta = {
          authorId: fetched.data.user?.id ?? null,
          isPr: fetched.data.pull_request !== undefined && fetched.data.pull_request !== null,
        };
        issueMeta.set(issueNumber, meta);
        if (args.skipPrComments && meta.isPr) continue;
        verdict = evaluateSpamGuard({
          surface: meta.isPr ? "pr_comment" : "issue_comment",
          action: "created",
          body: comment.body ?? "",
          authorLogin,
          authorId,
          authorType: comment.user?.type ?? null,
          authorAssociation: comment.author_association ?? null,
          isOwnThread: authorId !== null && meta.authorId !== null && authorId === meta.authorId,
          person,
          extraBlockedDomains,
        });
        if (verdict.action === "allow" && !verdict.promptInjection) continue;
      } catch {
        // Keep fail-closed verdict if parent issue lookup fails.
      }
    }

    const surface: SpamGuardSurface = meta?.isPr ? "pr_comment" : "issue_comment";
    const record: EnforceActionRecord = {
      surface,
      number: issueNumber,
      commentId: comment.id,
      authorLogin,
      authorId,
      authorAssociation: comment.author_association ?? null,
      trust: verdict.trust,
      ruleId: verdict.ruleId,
      action: verdict.action,
      reasons: verdict.reasons,
      bodySha256: verdict.bodySha256,
      promptInjection: verdict.promptInjection,
      applied: false,
    };

    if (args.apply && verdict.action === "delete-and-block") {
      if (claimWrite()) {
        const st = await ghWrite("DELETE", `${repoPath}/issues/comments/${comment.id}`, undefined, [403, 404, 422]);
        record.applied = st >= 200 && st < 300;
        if (!record.applied) record.skippedReason = `http-${st}`;
        // Zero reply comment on malware deletions!
        if (args.blockOrg && verdict.shouldBlock && verdict.trust === "untrusted" && authorLogin && claimWrite()) {
          const bst = await ghWrite("PUT", `/orgs/${encodeURIComponent(org)}/blocks/${encodeURIComponent(authorLogin)}`, undefined, [204, 403, 404, 422]);
          record.blocked = bst >= 200 && bst < 300 ? "blocked" : "unavailable";
        }
      }
    } else if (args.apply && verdict.action === "delete-untrusted-non-text") {
      if (!hasContributorRoster && !args.enforceNonTextWithoutRoster) {
        record.skippedReason = "no-contributor-roster";
      } else if (claimWrite()) {
        const st = await ghWrite("DELETE", `${repoPath}/issues/comments/${comment.id}`, undefined, [403, 404, 422]);
        record.applied = st >= 200 && st < 300;
        if (!record.applied) record.skippedReason = `http-${st}`;
        // Polite guidance at most once per issue per run; NEVER blocks the user!
        if (record.applied && args.guidanceReplies && verdict.notifyGuidance && issueNumber > 0 && !guidancePosted.has(issueNumber) && claimWrite()) {
          guidancePosted.add(issueNumber);
          await ghWrite("POST", `${repoPath}/issues/${issueNumber}/comments`, { body: UNTRUSTED_COMMENT_GUIDANCE }, [403, 404, 422]);
        }
      }
    }

    flagged.push(record);
  }

  return {
    repo: args.repo,
    since: sinceIso,
    dryRun: !args.apply,
    scannedIssues: openIssues.length,
    scannedComments: comments.length,
    flagged,
    writesUsed,
    budgetCapped,
  };
}

function usage(): string {
  return [
    "Usage: bun scripts/ops/enforce-issue-hygiene.ts [options]",
    "",
    "Options:",
    "  --repo <owner/name>          Target shrincsnet/* repo (default: shrincsnet/shrincs.review)",
    "  --since-minutes <N>          Scan issues/comments updated within N minutes (default: 60)",
    "  --dry-run                    Report findings without mutating GitHub (default)",
    "  --apply                      Execute moderation actions via GitHub API",
    "  --block-org                  Also attempt org-block on untrusted malware accounts (requires --apply)",
    "  --known-contributors <spec>  File path or comma-separated logins with earned contributor trust",
    "  --people-dir <dir>           Directory of contributor profiles (default: people)",
    "  --maintainers-file <path>    CODEOWNERS-protected maintainers roster (default: governance/maintainers.yaml)",
    "  --max-writes <N>             Safety cap on GitHub writes per run (default: 50)",
    "  --no-guidance                Suppress polite guidance comments on untrusted-non-text deletions",
    "  -h, --help                   Show this help",
  ].join("\n");
}

const isMain = process.argv[1] !== undefined && resolve(process.argv[1]) === resolve(fileURLToPath(import.meta.url));
if (isMain) {
  const args = parseArgs(process.argv.slice(2));
  if (args.help) {
    console.log(usage());
    process.exit(0);
  }
  const summary = await runEnforceIssueHygiene(args);
  // Sanitized JSON summary only (never raw untrusted payload text).
  console.log(JSON.stringify(summary, null, 2));
}
