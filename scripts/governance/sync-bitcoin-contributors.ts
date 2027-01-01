#!/usr/bin/env bun
/**
 * Sync deterministic GitHub numeric contributor IDs from `bitcoin/bitcoin`,
 * `bitcoin-core/secp256k1`, and `bitcoin/bips` into `governance/bitcoin-contributors.yaml`.
 *
 * Keys strictly on immutable GitHub numeric `id` (`type === "User"`, non-bot) so handle
 * renames cannot spoof or lose Priority Lane 1 question-asking standing.
 */
import { execFileSync } from "node:child_process";
import { writeFileSync } from "node:fs";
import { join, resolve } from "node:path";

export const BITCOIN_CONTRIBUTOR_REPOS = [
  "bitcoin/bitcoin",
  "bitcoin-core/secp256k1",
  "bitcoin/bips",
] as const;

export type BitcoinContributorRepo = (typeof BITCOIN_CONTRIBUTOR_REPOS)[number];

interface GhContributor {
  id?: unknown;
  login?: unknown;
  type?: unknown;
}

interface MergedEntry {
  id: number;
  login: string;
  repos: BitcoinContributorRepo[];
}

function fetchRepoContributorsWithGh(repo: BitcoinContributorRepo): GhContributor[] {
  const raw = execFileSync(
    "gh",
    ["api", "--paginate", `/repos/${repo}/contributors?per_page=100`, "--jq", ".[] | {id: .id, login: .login, type: .type}"],
    { encoding: "utf8", maxBuffer: 64 * 1024 * 1024 },
  );
  const out: GhContributor[] = [];
  for (const line of raw.split("\n")) {
    const trimmed = line.trim();
    if (!trimmed) continue;
    out.push(JSON.parse(trimmed) as GhContributor);
  }
  return out;
}

function yamlQuote(s: string): string {
  return JSON.stringify(s);
}

export function renderBitcoinContributorsYaml(entries: readonly MergedEntry[], syncedDate: string): string {
  const lines = [
    "# Known contributors to Bitcoin Core ecosystem repositories (Ask Studio Priority Lane 1).",
    "# Generated deterministically by `bun scripts/governance/sync-bitcoin-contributors.ts` from public GitHub contributor",
    "# lists for `bitcoin/bitcoin`, `bitcoin-core/secp256k1`, and `bitcoin/bips`.",
    "# Matched strictly by immutable GitHub numeric `id` (SEC-30). Contributors whose first commit landed after",
    `# ${syncedDate} can also self-verify in 1 click via POST /api/v1/questions/verify-contributor.`,
    "bitcoin_contributors:",
  ];
  if (entries.length === 0) {
    lines[lines.length - 1] = "bitcoin_contributors: []";
    return `${lines.join("\n")}\n`;
  }
  for (const e of entries) {
    const repos = `[${e.repos.map(yamlQuote).join(", ")}]`;
    lines.push(`  - { id: ${e.id}, login: ${yamlQuote(e.login)}, repos: ${repos} }`);
  }
  return `${lines.join("\n")}\n`;
}

if (import.meta.main) {
  const root = resolve(import.meta.dir, "../..");
  const outPath = join(root, "governance/bitcoin-contributors.yaml");
  const byId = new Map<number, MergedEntry>();

  for (const repo of BITCOIN_CONTRIBUTOR_REPOS) {
    const rows = fetchRepoContributorsWithGh(repo);
    for (const row of rows) {
      if (row.type !== "User") continue;
      if (typeof row.id !== "number" || !Number.isSafeInteger(row.id) || row.id <= 0) continue;
      if (typeof row.login !== "string" || !row.login || row.login.endsWith("[bot]")) continue;
      const existing = byId.get(row.id);
      if (existing) {
        existing.login = row.login;
        if (!existing.repos.includes(repo)) existing.repos.push(repo);
      } else {
        byId.set(row.id, { id: row.id, login: row.login, repos: [repo] });
      }
    }
  }

  const sorted = [...byId.values()].sort((a, b) => a.id - b.id);
  const today = new Date().toISOString().slice(0, 10);
  writeFileSync(outPath, renderBitcoinContributorsYaml(sorted, today), "utf8");
  console.log(`Wrote ${sorted.length} contributors across ${BITCOIN_CONTRIBUTOR_REPOS.length} repos to ${outPath}`);
}
