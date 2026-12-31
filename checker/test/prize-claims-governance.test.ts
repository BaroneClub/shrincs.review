import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { loadGovernance, unclaimedPrizeClaims, validateGovernance, type GovernanceRoster } from "../src/index.ts";

const ROOT = resolve(import.meta.dirname, "..", "..");

describe("governance/prize-claims.yaml", () => {
  it("loads Week 1 and Week 2 winners cleanly, marks Schnitzel paid for both weeks, and lists unclaimed winners", () => {
    const g = loadGovernance(ROOT);
    expect(validateGovernance(g)).toEqual([]);
    expect(g.prize_claims).toHaveLength(10);

    // Schnitzel (750999) won in Week 1 and Week 2 and is confirmed paid for both.
    const schnitzelEntries = (g.prize_claims ?? []).filter((e) => e.id === 750999);
    expect(schnitzelEntries.map((e) => [e.week, e.status])).toEqual([
      [1, "paid"],
      [2, "paid"],
    ]);
    expect(unclaimedPrizeClaims(g, 750999)).toEqual([]);

    // Unclaimed Week 1 & Week 2 winners trigger claim notices.
    expect(unclaimedPrizeClaims(g, 81634424).map((e) => [e.week, e.rank, e.issue, e.sats])).toEqual([
      [1, 2, 209365, 1250000],
    ]);
    expect(unclaimedPrizeClaims(g, 263900359).map((e) => [e.week, e.rank, e.issue, e.sats])).toEqual([
      [2, 2, 262607, 1000000],
    ]);
  });

  it("rejects duplicate (week, id), duplicate (week, rank), and invalid dates", () => {
    const bad: GovernanceRoster = {
      maintainers: [{ id: 6456095, login: "Rob1Ham", since: "2026-12-10", reason: "owner", granted_by: "owner" }],
      badges: [],
      exceptions: [],
      conflicts: [],
      prize_claims: [
        { week: 1, rank: 1, id: 101, login: "alice", sats: 1000000, issue: 209365, claim_deadline: "2027-01-25", status: "unclaimed" },
        { week: 1, rank: 2, id: 101, login: "alice", sats: 1000000, issue: 209365, claim_deadline: "2027-01-25", status: "unclaimed" },
        { week: 1, rank: 1, id: 102, login: "bob", sats: 1000000, issue: 209365, claim_deadline: "not-a-date", status: "unclaimed" },
      ],
    };
    const rules = validateGovernance(bad).map((i) => i.rule);
    expect(rules).toContain("governance.prize-claim-duplicate");
    expect(rules).toContain("governance.prize-claim-rank-duplicate");
    expect(rules).toContain("governance.prize-claim-date");
  });
});
