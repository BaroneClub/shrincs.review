import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import type { SnapshotLedgerEntry } from "@shrincs/checker";
import { computeCycleEntrantsFromSnapshot } from "../../scripts/ops/lottery-draw-source.ts";
import {
  PRIZE_ELIGIBLE_FILTER_SINCE_MS,
  buildEffectiveAtBySeq,
  isPrizeEligibleLedgerEntry,
} from "../src/lib/leaderboard-telemetry.ts";

function mkEntry(
  seq: number,
  person: number,
  centipoints: number,
  event: string,
  subject: string,
  at: string,
  reverses: number | null = null,
): SnapshotLedgerEntry {
  return {
    seq,
    person,
    centipoints,
    event,
    subject,
    policy_version: "points-14",
    at,
    agent: null,
    reverses,
  };
}

describe("strictly go-forward BTC prize eligibility (>= 2027-01-01T18:00:00Z)", () => {
  it("preserves 100% of pre-cutoff mission & verification tickets and entrant hashes while excluding post-cutoff stamps", () => {
    expect(new Date(PRIZE_ELIGIBLE_FILTER_SINCE_MS).toISOString()).toBe("2027-01-01T18:00:00.000Z");

    // Week 3 runs 2026-12-29T14:00:00Z -> 2027-01-05T14:00:00Z (straddling the 2027-01-01T18:00:00Z go-forward boundary!)
    const week3Start = Date.parse("2026-12-29T14:00:00.000Z");
    const week3End = Date.parse("2027-01-05T14:00:00.000Z");

    const ledger: SnapshotLedgerEntry[] = [
      // Pre-cutoff Dec 30, 2026: 8 x 25 cp = 200 cp (2 tickets) from misalignment-verify-matched -> MUST STAY ELIGIBLE!
      mkEntry(1, 10, 200, "misalignment-verify-matched", "MIS-000100", "2026-12-30T15:00:00.000Z"),
      // Pre-cutoff Jan 1, 2027 17:59:59Z: 300 cp (3 tickets) from misalignment-promoted -> MUST STAY ELIGIBLE!
      mkEntry(2, 10, 300, "misalignment-promoted", "MIS-000101", "2027-01-01T17:59:59.000Z"),
      // Post-cutoff Jan 1, 2027 18:00:00Z: 500 cp from misalignment-verify-matched -> EXCLUDED go-forward!
      mkEntry(3, 10, 500, "misalignment-verify-matched", "MIS-000200", "2027-01-01T18:00:00.000Z"),
      // Post-cutoff Jan 2, 2027: 300 cp from misalignment-promoted -> EXCLUDED go-forward!
      mkEntry(4, 10, 300, "misalignment-promoted", "FND-000500", "2027-01-02T10:00:00.000Z"),
      // Post-cutoff Jan 2, 2027: 400 cp from genuine finding-accepted -> ELIGIBLE!
      mkEntry(5, 20, 400, "finding-accepted", "FND-000500", "2027-01-02T10:00:00.000Z"),
      // Post-cutoff Jan 2, 2027: 60 cp from misalignment-finding-origin-credit (real origin effort) -> ELIGIBLE!
      mkEntry(6, 30, 200, "misalignment-finding-origin-credit", "FND-000500", "2027-01-02T10:00:00.000Z"),
    ];
    const bySeq = new Map(ledger.map((e) => [e.seq, e]));
    const eff = buildEffectiveAtBySeq(ledger, bySeq);

    expect(isPrizeEligibleLedgerEntry(ledger[0]!, bySeq, eff.get(1)!)).toBe(true);
    expect(isPrizeEligibleLedgerEntry(ledger[1]!, bySeq, eff.get(2)!)).toBe(true);
    expect(isPrizeEligibleLedgerEntry(ledger[2]!, bySeq, eff.get(3)!)).toBe(false);
    expect(isPrizeEligibleLedgerEntry(ledger[3]!, bySeq, eff.get(4)!)).toBe(false);
    expect(isPrizeEligibleLedgerEntry(ledger[4]!, bySeq, eff.get(5)!)).toBe(true);
    expect(isPrizeEligibleLedgerEntry(ledger[5]!, bySeq, eff.get(6)!)).toBe(true);

    const out = computeCycleEntrantsFromSnapshot(
      {
        generated_at: "2027-01-05T14:05:00.000Z",
        ledger_max_seq: 6,
        people: [
          { id: 10, login: "alice", tier: "T2" },
          { id: 20, login: "bob", tier: "T2" },
          { id: 30, login: "carol", tier: "T2" },
        ],
        ledger,
      },
      new Set(),
      week3Start,
      week3End,
    );

    // Alice keeps her exact 500 cp (5 tickets) earned in 2026, while her post-2027 stamp events do not add tickets!
    expect(out.entrants.map((e) => ({ id: e.id, centipoints: e.centipoints, tickets: e.tickets }))).toEqual([
      { id: 10, centipoints: 500, tickets: 5 },
      { id: 20, centipoints: 400, tickets: 4 },
      { id: 30, centipoints: 200, tickets: 2 },
    ]);
    expect(out.totalTickets).toBe(11);
  });

  it("publishes the 2027-01-01T18:00:00Z cutoff and all four excluded event names in both /prizes/ rule blocks (#274437)", () => {
    const prizesAstro = readFileSync(resolve(import.meta.dirname, "../src/pages/prizes/index.astro"), "utf8");
    expect((prizesAstro.match(/2027-01-01T18:00:00Z/g) ?? []).length).toBeGreaterThanOrEqual(2);
    for (const ev of [
      "graveyard-mission-check",
      "misalignment-promoted",
      "misalignment-verify-matched",
      "misalignment-verify-mismatched",
    ]) {
      expect((prizesAstro.match(new RegExp(ev, "g")) ?? []).length).toBeGreaterThanOrEqual(2);
    }
  });
});
