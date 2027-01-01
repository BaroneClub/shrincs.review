import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { activeWhitelistedAsker, bitcoinContributorOf, validateGovernance } from "../src/governance.ts";
import { loadGovernance } from "../src/loader.ts";
import type { GovernanceRoster } from "../src/model.ts";

const REPO_ROOT = resolve(import.meta.dirname, "../..");

describe("governance/whitelisted-askers.yaml & governance/bitcoin-contributors.yaml", () => {
  it("loads live rosters cleanly with zero validation issues", () => {
    const g = loadGovernance(REPO_ROOT);
    expect(validateGovernance(g)).toEqual([]);
    expect(Array.isArray(g.whitelisted_askers)).toBe(true);
    expect((g.bitcoin_contributors ?? []).length).toBeGreaterThan(500);
    // Known Bitcoin Core / BIP contributor present by numeric ID.
    const sjors = bitcoinContributorOf(g, 10217);
    expect(sjors?.login).toBe("Sjors");
    expect(sjors?.repos).toContain("bitcoin/bitcoin");
  });

  it("defaults missing YAML files to empty arrays", () => {
    const dir = mkdtempSync(join(tmpdir(), "shrincs-ask-gov-"));
    try {
      const g = loadGovernance(dir);
      expect(g.whitelisted_askers).toEqual([]);
      expect(g.bitcoin_contributors).toEqual([]);
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
  });

  it("rejects duplicate IDs, non-maintainer grantors, invalid dates, and empty contributor repos", () => {
    const bad: GovernanceRoster = {
      maintainers: [{ id: 1, login: "Rob1Ham", since: "2026-12-01", reason: "owner", granted_by: "Rob1Ham" }],
      badges: [],
      exceptions: [],
      conflicts: [],
      whitelisted_askers: [
        { id: 10, login: "alice", reason: "researcher", granted_by: "Rob1Ham", granted_at: "2026-12-31", expires: "2027-06-30" },
        { id: 10, login: "alice2", reason: "dup", granted_by: "nobody", granted_at: "2026-12-31", expires: "2026-12-01" },
      ],
      bitcoin_contributors: [
        { id: 42, login: "dev1", repos: ["bitcoin/bitcoin", "bitcoin/bitcoin"] },
        { id: 42, login: "dev2", repos: [] },
      ],
    };
    const codes = validateGovernance(bad).map((i) => i.rule);
    expect(codes).toContain("governance.whitelisted-asker-duplicate");
    expect(codes).toContain("governance.whitelisted-asker-maintainer");
    expect(codes).toContain("governance.whitelisted-asker-expiry");
    expect(codes).toContain("governance.bitcoin-contributor-duplicate");
    expect(codes).toContain("governance.bitcoin-contributor-repos");
  });

  it("enforces granted_at <= day < expires on activeWhitelistedAsker", () => {
    const g: Pick<GovernanceRoster, "whitelisted_askers"> = {
      whitelisted_askers: [
        { id: 77, login: "cryptodev", reason: "audit", granted_by: "Rob1Ham", granted_at: "2026-12-31", expires: "2027-03-31" },
      ],
    };
    expect(activeWhitelistedAsker(g, 77, "2026-12-30")).toBeUndefined();
    expect(activeWhitelistedAsker(g, 77, "2026-12-31")?.login).toBe("cryptodev");
    expect(activeWhitelistedAsker(g, 77, "2027-03-31")).toBeUndefined();
  });
});
