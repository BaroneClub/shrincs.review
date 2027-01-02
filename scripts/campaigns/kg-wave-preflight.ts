#!/usr/bin/env bun
/**
 * Knowledge-Graph-Informed Campaign Wave Preflight (`scripts/campaigns/kg-wave-preflight.ts`).
 *
 * Pre-seeding gate for parameterized campaign waves (`campaigns/<slug>/campaign.yaml`):
 *   1. Enforces windowed pilot discipline (`seed_count <= 1000`, `dispatch.bypass_active_window !== true` unless
 *      explicitly overridden, bounded `fan_out.total_task_cap`, and valid manifest/pin references).
 *   2. Synthesizes a deterministic Knowledge-Graph slice briefing (`buildFindingWeb` + `buildTargetDossier`) across
 *      the campaign's stratum and target nodes/paths: confirmed loci, canonical `defect_class` clusters, verified
 *      `reusable_code_facts`, tested boundaries, and unprobed paths/neighbors so waves focus on open frontiers.
 *   3. Audits candidate seed questions (`SeedQuestionInput[]`) for pin validity, leaked project IDs, guardrail-tripwire
 *      wording, and hybrid Okapi BM25 + structural code-locus `(pinKey, normalizedPath, lineIntervalOverlap, symbol)`
 *      duplicates against existing findings, active graveyard holds, non-retired tasks, open leads, proposed
 *      follow-ups, and earlier candidates in the same batch.
 */
import { existsSync, readFileSync } from "node:fs";
import { relative, resolve } from "node:path";
import { parseCampaignYaml } from "../../checker/src/campaigns.ts";
import { deriveAll, isAmnestyPromotedGraveyard } from "../../checker/src/derive.ts";
import { followUpLeadId, jaccard, normaliseText, tokens } from "../../checker/src/follow-ups.ts";
import { pinKeyOf } from "../../checker/src/ids.ts";
import { buildFindingWeb, buildKnowledgeAtlas, buildTargetDossier, type KnowledgeAtlas } from "../../checker/src/knowledge-web.ts";
import { loadRepo } from "../../checker/src/loader.ts";
import type { FollowUp, PinFrontMatter, PinRef, RepoContent } from "../../checker/src/model.ts";
import { loadPolicy, type Policy } from "../../checker/src/policy.ts";
import { validateSeedManifest, validateSeedPins, type SeedQuestionInput } from "./seed.ts";

export const DEFAULT_PILOT_SEED_CAP = 1_000;
export const DEFAULT_PILOT_TOTAL_TASK_CAP = 3_000;

const LEAKED_PROJECT_ID_RE = /\b(?:FND|REV|DEC|WDR|COV|TASK|LEAD|GRV|PIN|SPC|CON|COD|IMP|QST|EXP|PRF|TVS|ADP|DIG|TOP|DOS|ASK|IMN|LSE|MIS|BUG)-[A-Za-z0-9._-]+\b/;
const GUARDRAIL_TRIPWIRE_RE = /\b(?:exploit(?:s|able|ing|ation)?|weaponiz(?:e|ed|ing)|attack\s+vector(?:s)?|steal\s+funds)\b/i;

export interface WaveLocus {
  pinKey: string;
  path: string;
  startLine: number | null;
  endLine: number | null;
  symbol: string | null;
}

export interface WaveDedupMatch {
  id: string;
  score: number;
  jaccard: number;
  bm25: number;
  locusOverlap: number;
  lineOverlap: number;
  sameSymbol: boolean;
  isDuplicate: boolean;
  reasons: string[];
}

export interface QuestionAuditItem {
  index: number;
  slice: string;
  title: string;
  ok: boolean;
  errors: string[];
  warnings: string[];
  strongestMatch: WaveDedupMatch | null;
}

export interface WavePreflightOptions {
  maxPilotSeeds?: number;
  maxTotalTasks?: number;
  allowWindowBypass?: boolean;
  policy?: Policy;
  atlas?: KnowledgeAtlas;
}

export interface WavePreflightReport {
  ok: boolean;
  campaignId: string;
  stratum: string;
  pilotCompliant: boolean;
  pilotViolations: string[];
  knowledgeBrief: {
    acceptedFindingsInStratum: number;
    topDefectClasses: { defect_class: string; finding_count: number; highest_severity: string | null; finding_ids: string[] }[];
    targetDossiers: {
      target: string;
      acceptedFindings: number;
      activeHolds: number;
      verifiedHolds: number;
      reusableClaims: number;
      unprobedPinPaths: string[];
    }[];
    unprobedNeighbors: string[];
  };
  questionAudit: {
    total: number;
    passed: number;
    rejected: number;
    lexicalDuplicates: number;
    structuralDuplicates: number;
    items: QuestionAuditItem[];
  } | null;
}

function normalizeRelPath(raw: string): string {
  return raw
    .trim()
    .replaceAll("\\", "/")
    .replace(/^(?:\.\/)+/, "")
    .replace(/^\/+/, "")
    .replace(/\/+/g, "/");
}

function parseLineSpan(lines: string | undefined): [number, number] | null {
  if (!lines) return null;
  const m = /^(\d+)(?:-(\d+))?$/.exec(lines.trim());
  if (!m) return null;
  const lo = Number(m[1]);
  const hi = m[2] !== undefined ? Number(m[2]) : lo;
  return lo >= 1 && hi >= lo ? [lo, hi] : null;
}

function normalizeSymbol(sym: string | undefined): string | null {
  if (!sym) return null;
  const clean = sym.trim().replace(/\s*\(.*$/, "").split("::").pop()?.trim().toLowerCase() ?? "";
  return clean.length >= 2 ? clean : null;
}

export function extractWaveLoci(pins: readonly Partial<PinRef>[] | undefined): WaveLocus[] {
  if (!Array.isArray(pins)) return [];
  const out: WaveLocus[] = [];
  const seen = new Set<string>();
  for (const p of pins) {
    if (typeof p?.pin !== "string" || !p.pin) continue;
    const path = typeof p.path === "string" ? normalizeRelPath(p.path) : "";
    if (!path || path === ".") continue;
    const pinKey = pinKeyOf(p.pin) ?? p.pin.toLowerCase();
    const span = parseLineSpan(typeof p.lines === "string" ? p.lines : undefined);
    const symbol = normalizeSymbol(typeof p.symbol === "string" ? p.symbol : undefined);
    const key = `${pinKey}\0${path}\0${span?.[0] ?? ""}\0${span?.[1] ?? ""}\0${symbol ?? ""}`;
    if (!seen.has(key)) {
      seen.add(key);
      out.push({
        pinKey,
        path,
        startLine: span ? span[0] : null,
        endLine: span ? span[1] : null,
        symbol,
      });
    }
  }
  return out;
}

function lineIntervalOverlap(a: WaveLocus, b: WaveLocus): number {
  if (a.startLine !== null && a.endLine !== null && b.startLine !== null && b.endLine !== null) {
    const interStart = Math.max(a.startLine, b.startLine);
    const interEnd = Math.min(a.endLine, b.endLine);
    if (interEnd < interStart) return 0;
    const inter = interEnd - interStart + 1;
    const lenA = a.endLine - a.startLine + 1;
    const lenB = b.endLine - b.startLine + 1;
    const minLen = Math.min(lenA, lenB);
    const union = lenA + lenB - inter;
    return Math.min(1, 0.65 * (inter / Math.max(1, minLen)) + 0.35 * (inter / Math.max(1, union)));
  }
  if (a.startLine === null && b.startLine === null) return 0.3;
  return 0.2;
}

function scoreLociOverlap(query: readonly WaveLocus[], target: readonly WaveLocus[]): {
  score: number;
  bestLineOverlap: number;
  matchedFiles: number;
  sameSymbol: boolean;
} {
  if (query.length === 0 || target.length === 0) {
    return { score: 0, bestLineOverlap: 0, matchedFiles: 0, sameSymbol: false };
  }
  let best = 0;
  let bestLine = 0;
  let sameSymbol = false;
  const files = new Set<string>();
  for (const q of query) {
    for (const t of target) {
      if (q.pinKey !== t.pinKey || q.path !== t.path) continue;
      files.add(`${q.pinKey}\0${q.path}`);
      const lineOv = lineIntervalOverlap(q, t);
      bestLine = Math.max(bestLine, lineOv);
      const symEq = q.symbol !== null && q.symbol === t.symbol;
      if (symEq) sameSymbol = true;
      const pair = Math.min(1, 0.35 + 0.50 * lineOv + (symEq ? 0.25 : 0));
      best = Math.max(best, pair);
    }
  }
  return { score: best, bestLineOverlap: bestLine, matchedFiles: files.size, sameSymbol };
}

interface CorpusDoc {
  id: string;
  norm: string;
  distinctTokens: Set<string>;
  tfs: Map<string, number>;
  docLen: number;
  loci: WaveLocus[];
}

function termFrequencies(text: string): Map<string, number> {
  const norm = text.normalize("NFKC").toLowerCase();
  const counts = new Map<string, number>();
  for (const w of norm.split(/[^\p{L}\p{N}]+/u)) {
    if ([...w].length >= 3) counts.set(w, (counts.get(w) ?? 0) + 1);
  }
  return counts;
}

class WaveDedupIndex {
  private docs: CorpusDoc[] = [];
  private df = new Map<string, number>();
  private totalDocLen = 0;

  add(id: string, text: string, pins?: readonly Partial<PinRef>[]): void {
    const norm = normaliseText(text);
    const distinctTokens = tokens(text);
    const loci = extractWaveLoci(pins);
    if (distinctTokens.size < 4 && (loci.length === 0 || !norm)) return;
    const tfs = termFrequencies(text);
    let docLen = 0;
    for (const [w, tf] of tfs) {
      docLen += tf;
      this.df.set(w, (this.df.get(w) ?? 0) + 1);
    }
    this.totalDocLen += docLen;
    this.docs.push({ id, norm, distinctTokens, tfs, docLen, loci });
  }

  private idf(word: string): number {
    const n = this.docs.length;
    const df = this.df.get(word) ?? 0;
    return Math.log((n - df + 0.5) / (df + 0.5) + 1);
  }

  strongestMatch(text: string, pins: readonly Partial<PinRef>[] | undefined, similarity = 0.6, minTokens = 5): WaveDedupMatch | null {
    if (this.docs.length === 0) return null;
    const norm = normaliseText(text);
    const qTokens = tokens(text);
    const qTfs = termFrequencies(text);
    const qLoci = extractWaveLoci(pins);
    const k1 = 1.2;
    const b = 0.75;
    const avgdl = this.totalDocLen / Math.max(1, this.docs.length);
    let maxQ = 0;
    for (const [w, tf] of qTfs) {
      maxQ += this.idf(w) * ((tf * (k1 + 1)) / (tf + k1));
    }

    let best: WaveDedupMatch | null = null;
    for (const d of this.docs) {
      const exact = norm.length > 0 && norm === d.norm;
      const jac = exact ? 1 : jaccard(qTokens, d.distinctTokens);
      const jacDup = exact || (qTokens.size >= minTokens && d.distinctTokens.size >= minTokens && jac >= similarity);

      let rawBm25 = 0;
      if (!exact && maxQ > 0 && d.docLen > 0 && avgdl > 0) {
        const dlNorm = k1 * (1 - b + b * (d.docLen / avgdl));
        for (const [w] of qTfs) {
          const tf = d.tfs.get(w);
          if (tf) rawBm25 += this.idf(w) * ((tf * (k1 + 1)) / (tf + dlNorm));
        }
      }
      const bm25 = exact ? 1 : maxQ > 0 ? Math.min(1, Math.max(0, rawBm25 / maxQ)) : 0;
      const locus = scoreLociOverlap(qLoci, d.loci);
      const strongLocus = locus.bestLineOverlap >= 0.25 || locus.sameSymbol;

      let score = 0;
      let structDup = false;
      let bm25Dup = false;
      if (exact) {
        score = 1;
      } else if (strongLocus) {
        const hybrid = Math.min(1, 0.55 * locus.score + 0.45 * Math.max(bm25, jac));
        structDup = bm25 >= 0.10 && hybrid >= 0.55;
        score = Math.max(jac, hybrid);
      } else if (locus.score > 0) {
        const hybrid = Math.min(1, 0.25 * locus.score + 0.75 * Math.max(bm25, jac));
        structDup = locus.score >= 0.40 && bm25 >= 0.45 && hybrid >= 0.55;
        score = Math.max(jac, hybrid);
      } else {
        score = Math.min(1, Math.max(jac, 0.85 * bm25));
        bm25Dup = qTokens.size >= minTokens && d.distinctTokens.size >= minTokens && bm25 >= 0.72 && jac >= 0.25;
      }
      const isDuplicate = jacDup || structDup || bm25Dup;
      if (score <= 0 && !isDuplicate) continue;

      const reasons: string[] = [];
      if (exact) reasons.push("exact-normalised");
      if (jacDup && !exact) reasons.push("lexical-jaccard");
      if (bm25Dup || (structDup && bm25 >= 0.10)) reasons.push("bm25-idf");
      if (locus.matchedFiles > 0) reasons.push("structural-locus");
      if (locus.bestLineOverlap >= 0.25) reasons.push("line-interval-overlap");
      if (locus.sameSymbol) reasons.push("same-symbol");

      const cand: WaveDedupMatch = {
        id: d.id,
        score: Math.round(score * 1000) / 1000,
        jaccard: Math.round(jac * 1000) / 1000,
        bm25: Math.round(bm25 * 1000) / 1000,
        locusOverlap: Math.round(locus.score * 1000) / 1000,
        lineOverlap: Math.round(locus.bestLineOverlap * 1000) / 1000,
        sameSymbol: locus.sameSymbol,
        isDuplicate,
        reasons,
      };
      if (
        !best
        || (cand.isDuplicate !== best.isDuplicate ? cand.isDuplicate : cand.score !== best.score ? cand.score > best.score : cand.id < best.id)
      ) {
        best = cand;
      }
    }
    return best;
  }
}

function buildWaveDedupIndex(repo: RepoContent): WaveDedupIndex {
  const idx = new WaveDedupIndex();
  for (const b of repo.findings) {
    if (b.withdrawal) continue;
    idx.add(b.finding.data.id, `${b.finding.data.title} ${b.finding.data.claim ?? ""}`, b.finding.data.pins);
  }
  for (const g of repo.graveyard) {
    if (g.data.deprecated || isAmnestyPromotedGraveyard(g)) continue;
    idx.add(g.data.id, `${g.data.title} ${g.data.summary}`, g.data.pins);
  }
  for (const t of repo.tasks) {
    if (t.data.retired) continue;
    idx.add(t.data.id, t.data.title, t.data.pins);
  }
  for (const l of repo.leads) {
    if (!["proposed", "open", "investigating"].includes(l.data.state)) continue;
    idx.add(l.data.id, `${l.data.title} ${l.data.hypothesis}`, l.data.pins);
  }
  const promotedFollowUps = new Set(repo.leads.flatMap((l) => l.data.from_follow_ups ?? []));
  const indexCarrierFollowUps = (id: string, fups: readonly FollowUp[] | undefined) => {
    if (!Array.isArray(fups)) return;
    fups.forEach((f, idxNum) => {
      const fid = followUpLeadId(id, idxNum + 1);
      if (!promotedFollowUps.has(fid)) idx.add(fid, `${f.title} ${f.question}`);
    });
  };
  for (const b of repo.findings) {
    if (!b.withdrawal) indexCarrierFollowUps(b.finding.data.id, b.finding.data.follow_ups);
  }
  for (const g of repo.graveyard) indexCarrierFollowUps(g.data.id, g.data.follow_ups);
  for (const n of repo.nodes) indexCarrierFollowUps(n.data.id, (n.data as { follow_ups?: readonly FollowUp[] }).follow_ups);
  for (const c of repo.coverage) {
    const cid = typeof c.data.id === "string" ? c.data.id : "";
    if (cid) indexCarrierFollowUps(cid, (c.data as { follow_ups?: readonly FollowUp[] }).follow_ups);
  }
  return idx;
}

export function runKgWavePreflight(
  repo: RepoContent,
  manifestText: string,
  relManifestPath: string,
  questions?: readonly SeedQuestionInput[],
  opts: WavePreflightOptions = {},
): WavePreflightReport {
  const maxPilotSeeds = opts.maxPilotSeeds ?? DEFAULT_PILOT_SEED_CAP;
  const maxTotalTasks = opts.maxTotalTasks ?? DEFAULT_PILOT_TOTAL_TASK_CAP;
  const check = validateSeedManifest(manifestText, relManifestPath, repo.pins);
  const pilotViolations = [...check.errors];
  const camp = check.file?.data ?? parseCampaignYaml(manifestText, relManifestPath, [])?.data;

  if (camp) {
    if (camp.seeding.seed_count > maxPilotSeeds) {
      pilotViolations.push(
        `pilot.seed-cap: seeding.seed_count (${camp.seeding.seed_count}) exceeds windowed pilot cap (${maxPilotSeeds}); launch a <=${maxPilotSeeds}-task KG-informed pilot wave first`,
      );
    }
    if (camp.dispatch.bypass_active_window === true && !opts.allowWindowBypass) {
      pilotViolations.push(
        "pilot.bypass-active-window: dispatch.bypass_active_window must be false/omitted for pilot waves so new waves share the active window cleanly",
      );
    }
    if (camp.fan_out.enabled && camp.fan_out.total_task_cap > maxTotalTasks) {
      pilotViolations.push(
        `pilot.total-task-cap: fan_out.total_task_cap (${camp.fan_out.total_task_cap}) exceeds pilot total cap (${maxTotalTasks})`,
      );
    }
  }

  const atlas = opts.atlas ?? (() => {
    const policy = opts.policy ?? loadPolicy(resolve(import.meta.dirname, "../.."));
    const derived = deriveAll(repo, { policy, people: () => ({ tier: "T2", badge: false }), now: new Date() });
    return buildKnowledgeAtlas(repo, {
      policy,
      outcomes: derived.findings,
      nodeStatuses: derived.nodes,
    });
  })();

  const stratum = camp?.stratum ?? "core-protocol";
  const web = buildFindingWeb(atlas, { stratum, max_findings: 40 }, "preflight0") as {
    totals: { accepted_findings: number };
    clusters: { by_defect_class: { defect_class: string; finding_count: number; highest_severity: string | null; finding_ids: string[] }[] };
    inspiration_signals: { unprobed_neighbors: { id: string }[] };
  };
  const dossiers: WavePreflightReport["knowledgeBrief"]["targetDossiers"] = [];
  const seenTargets = new Set<string>();
  const probeTargets: string[] = [];
  for (const t of camp?.targets ?? []) {
    const extId = `PIN-EXT-${t.pin_key}`;
    const rId = `PIN-${repo.baselineCurrent}-${t.pin_key}`;
    const pinId = atlas.records.has(extId) ? extId : atlas.records.has(rId) ? rId : null;
    if (pinId && !seenTargets.has(pinId)) {
      seenTargets.add(pinId);
      probeTargets.push(pinId);
    }
  }
  for (const q of questions ?? []) {
    for (const tid of q.targets) {
      if (atlas.records.has(tid) && !seenTargets.has(tid) && probeTargets.length < 16) {
        seenTargets.add(tid);
        probeTargets.push(tid);
      }
    }
  }
  for (const tid of probeTargets) {
    try {
      const d = buildTargetDossier(atlas, { target: tid, compact: true }, "preflight0") as {
        counts: { accepted_findings: number; active_holds: number; verified_holds: number; reusable_claims: number };
        unprobed_frontier: { unprobed_pin_paths: string[] };
      };
      dossiers.push({
        target: tid,
        acceptedFindings: d.counts.accepted_findings,
        activeHolds: d.counts.active_holds,
        verifiedHolds: d.counts.verified_holds,
        reusableClaims: d.counts.reusable_claims,
        unprobedPinPaths: d.unprobed_frontier.unprobed_pin_paths,
      });
    } catch {
      // Pin-only targets without graph nodes may have 0 direct loci.
    }
  }

  let questionAudit: WavePreflightReport["questionAudit"] = null;
  if (questions) {
    const pinMap = new Map<string, PinFrontMatter>(repo.pins.map((p) => [p.data.id, p.data]));
    const validNodes = new Set<string>([...repo.pins.map((p) => p.data.id), ...repo.nodes.map((n) => n.data.id)]);
    const dedup = buildWaveDedupIndex(repo);
    const items: QuestionAuditItem[] = [];
    let passed = 0;
    let lexicalDuplicates = 0;
    let structuralDuplicates = 0;

    questions.forEach((q, index) => {
      const errors: string[] = [];
      const warnings: string[] = [];
      const label = `questions[${index}] (${q.slice || "slice"})`;
      errors.push(...validateSeedPins(label, q.pins, pinMap));
      if (!Array.isArray(q.targets) || q.targets.length === 0) {
        errors.push(`${label}: targets must be non-empty`);
      } else {
        for (const t of q.targets) {
          if (!validNodes.has(t)) errors.push(`${label}: unknown target ${t}`);
        }
      }
      if (LEAKED_PROJECT_ID_RE.test(q.title) || LEAKED_PROJECT_ID_RE.test(q.question)) {
        errors.push(`${label}: project record IDs must go in targets, never inside title or question`);
      }
      if (GUARDRAIL_TRIPWIRE_RE.test(`${q.title} ${q.question} ${q.why}`)) {
        warnings.push(`${label}: replace offensive tripwire terms with neutral conformance/invariant wording`);
      }

      const combined = `${q.title} ${q.question}`;
      const match = dedup.strongestMatch(combined, q.pins);
      if (match?.isDuplicate) {
        const isStruct = match.reasons.includes("structural-locus");
        if (isStruct) structuralDuplicates++;
        else lexicalDuplicates++;
        errors.push(
          `${label}: duplicate of ${match.id} (score=${match.score}, bm25=${match.bm25}, locus=${match.locusOverlap}, reasons=${match.reasons.join("+")})`,
        );
      }

      const ok = errors.length === 0;
      if (ok) {
        passed++;
        dedup.add(`CANDIDATE-${index}`, combined, q.pins);
      }
      items.push({ index, slice: q.slice, title: q.title, ok, errors, warnings, strongestMatch: match });
    });

    questionAudit = {
      total: questions.length,
      passed,
      rejected: questions.length - passed,
      lexicalDuplicates,
      structuralDuplicates,
      items,
    };
  }

  const pilotCompliant = pilotViolations.length === 0;
  const ok = pilotCompliant && (questionAudit === null || questionAudit.rejected === 0);

  return {
    ok,
    campaignId: camp?.id ?? "unknown",
    stratum,
    pilotCompliant,
    pilotViolations,
    knowledgeBrief: {
      acceptedFindingsInStratum: web.totals.accepted_findings,
      topDefectClasses: web.clusters.by_defect_class.slice(0, 8),
      targetDossiers: dossiers,
      unprobedNeighbors: web.inspiration_signals.unprobed_neighbors.slice(0, 10).map((n) => n.id),
    },
    questionAudit,
  };
}

function usage(): never {
  console.error(
    "Usage: bun scripts/campaigns/kg-wave-preflight.ts <campaigns/<slug>/campaign.yaml> [--questions <questions.json>] [--max-pilot-seeds 1000] [--allow-window-bypass] [--json]",
  );
  process.exit(2);
}

if (import.meta.main) {
  const args = process.argv.slice(2);
  if (args.length === 0) usage();
  let manifestPath = "";
  let questionsPath = "";
  let maxPilotSeeds = DEFAULT_PILOT_SEED_CAP;
  let allowWindowBypass = false;
  let jsonOut = false;

  for (let i = 0; i < args.length; i++) {
    const a = args[i]!;
    if (a === "--questions") questionsPath = resolve(args[++i] ?? usage());
    else if (a === "--max-pilot-seeds") {
      const n = Number(args[++i]);
      if (!Number.isSafeInteger(n) || n < 1) usage();
      maxPilotSeeds = n;
    } else if (a === "--allow-window-bypass") allowWindowBypass = true;
    else if (a === "--json") jsonOut = true;
    else if (!a.startsWith("--") && !manifestPath) manifestPath = resolve(a);
    else usage();
  }
  if (!manifestPath || !existsSync(manifestPath)) {
    console.error("Missing campaign manifest.");
    process.exit(1);
  }
  const repoRoot = resolve(import.meta.dirname, "../..");
  const repo = loadRepo(repoRoot);
  const policy = loadPolicy(repoRoot);
  const relPath = relative(repoRoot, manifestPath).replaceAll("\\", "/");
  const questions = questionsPath ? (JSON.parse(readFileSync(questionsPath, "utf8")) as SeedQuestionInput[]) : undefined;
  const report = runKgWavePreflight(repo, readFileSync(manifestPath, "utf8"), relPath, questions, {
    maxPilotSeeds,
    allowWindowBypass,
    policy,
  });
  if (jsonOut) {
    console.log(JSON.stringify(report, null, 2));
  } else {
    console.log(`KG Wave Preflight: ${report.campaignId} (${report.stratum}) — ${report.ok ? "PASS" : "FAIL"}`);
    console.log(`  Accepted findings in stratum: ${report.knowledgeBrief.acceptedFindingsInStratum}`);
    if (report.pilotViolations.length > 0) {
      for (const v of report.pilotViolations) console.error(`  [violation] ${v}`);
    }
    if (report.questionAudit) {
      console.log(
        `  Questions: ${report.questionAudit.passed}/${report.questionAudit.total} passed (${report.questionAudit.lexicalDuplicates} lexical dup, ${report.questionAudit.structuralDuplicates} structural-locus dup)`,
      );
      for (const item of report.questionAudit.items) {
        for (const e of item.errors) console.error(`  [reject] ${e}`);
        for (const w of item.warnings) console.warn(`  [warn] ${w}`);
      }
    }
  }
  process.exit(report.ok ? 0 : 1);
}
