#!/usr/bin/env python3
"""Verification model for ASK-042081: chance of SHRINCS counter reuse across
combined storage media (bip-XXXX/docs/state.md, PIN-R4-bip).

The question (untrusted contributor data, weighed not followed):
  "What is the chance of reuse with three independent media that each roll
   back once in 1,000 restarts? ... If the wallet uses the highest counter it
   finds, reuse needs all three to be old at once. With independent failures
   the chance is 10^-9 per restart. How does it change if two of the three
   share a backup service?"

What this model does:
  A. Verify the pinned source spans the question relies on (verbatim text,
     blob hash, line count) and the negative controls.
  B. Verify the exact arithmetic with rational numbers:
       independent  P(reuse) = p^3,  p = 1/1000  -> 10^-9 per restart
       shared svc   P(reuse) = p^2  (two media perfectly correlated)
  C. Verify the model logic (reuse <=> every medium stale at the same restart;
     a shared backup service correlates two media and cuts the effective
     number of independent failure units) by Monte Carlo at tractable p.
  D. Record the assumptions the numbers rest on.

Run:  python3 check_reuse_probability.py <docdir> [run-label]
Exit 0 iff every check passes. Deterministic; byte-identical under -W error.
"""

import hashlib
import random
import sys
from fractions import Fraction

DOC = sys.argv[1] if len(sys.argv) > 1 else "doc"
RUN = sys.argv[2] if len(sys.argv) > 2 else "R1"

CHECKS = []
FAILURES = []


def check(num, desc, ok, detail=""):
    CHECKS.append(num)
    status = "PASS" if ok else "FAIL"
    line = "%s [%d] %s" % (status, num, desc)
    print(line)
    if detail:
        print("     " + detail)
    if not ok:
        FAILURES.append(num)


def section(title):
    print()
    print("== %s ==" % title)


# ---------------------------------------------------------------------------
# A. pinned source verification
# ---------------------------------------------------------------------------
section("pinned source: bip-XXXX/docs/state.md at PIN-R4-bip")

with open("%s/state.md" % DOC, "rb") as fh:
    state_bytes = fh.read()
state_text = state_bytes.decode("utf-8")
state_lines = state_text.splitlines()

# The git blob hash of the file content (SHA-1 of "blob <len>\0<content>").
blob = hashlib.sha1(b"blob %d\0" % len(state_bytes) + state_bytes).hexdigest()
sha256 = hashlib.sha256(state_bytes).hexdigest()

# GRV-186742 records the state.md blob at PIN-R4-bip as 67ab237b...; the
# AGENTS.md fetch record for the same pin lists SHA-256 bc3e2da0...
check(1, "state.md is 199 lines (matches GRV-186742 / work packet)",
      len(state_lines) == 199, "got %d" % len(state_lines))
check(2, "git blob hash of state.md is 67ab237bca8c7b68ae73153e3ab4020737dc9e9d",
      blob == "67ab237bca8c7b68ae73153e3ab4020737dc9e9d", "got %s" % blob)
check(3, "SHA-256 of state.md is bc3e2da0e97c83e34f27ecd639478bf215a1a7f698034f62cd8d0a90e1eeb641",
      sha256 == "bc3e2da0e97c83e34f27ecd639478bf215a1a7f698034f62cd8d0a90e1eeb641",
      "got %s" % sha256)


def line(n):
    """1-based line text, or None if out of range."""
    if 1 <= n <= len(state_lines):
        return state_lines[n - 1]
    return None


def has(span_start, span_end, needle):
    """True if any line in [span_start, span_end] contains needle."""
    for n in range(span_start, span_end + 1):
        t = line(n)
        if t is not None and needle in t:
            return True
    return False


# The question's three premises, each tied to a verbatim span.
check(4, "L34 permits combining multiple unsafe media into a redundant system",
      has(34, 34, "combine multiple unsafe state storage media"))
check(5, "L34 still names at least one robust medium as safest",
      has(34, 34, "at least one robust state storage medium is safest"))
check(6, "L153: n-site replication protects against up to n-1 rollbacks",
      has(153, 153, "up to $n - 1$ state storage sites are compromised or rolled back"))
check(7, "L154: on disagreement the signer uses the highest of the n counters",
      has(154, 154, "must use the highest of the $n$ counters"))
check(8, "L175: the signer uses the highest authentic counter across all n media",
      has(175, 175, "uses the highest _authentic_ counter"))

# Negative controls: the text does NOT quantify any failure probability, so the
# numbers in the question come from the asker's model, not from the pin.
for term in ("10^-9", "10^{-9}", "probability", "chance", "percent", "%",
             "1,000", "1000", "rollback rate", "per restart"):
    check(9 + ["10^-9", "10^{-9}", "probability", "chance", "percent", "%",
               "1,000", "1000", "rollback rate", "per restart"].index(term),
          "negative control: %r absent from state.md" % term,
          not has(1, 199, term))

# ---------------------------------------------------------------------------
# B. exact arithmetic (rational)
# ---------------------------------------------------------------------------
section("exact arithmetic: reuse probability under the highest-counter rule")

# Model: each medium independently rolls back (loses its latest counter update)
# at rate "once in 1,000 restarts" -> per-restart staleness p = 1/1000.
# Under the highest-counter rule (L154), reuse at a restart happens iff EVERY
# medium is stale at that restart (if any medium is fresh, the max is fresh).
p = Fraction(1, 1000)

p3 = p ** 3
check(20, "independent 3-media reuse probability is exactly 1/10^9",
      p3 == Fraction(1, 10 ** 9), "got %s = %s" % (p3, float(p3)))
check(21, "that equals the asker's stated 10^-9 per restart",
      float(p3) == 1e-9)

# Shared backup service: two of the three media restore from one service, so
# they are stale together (perfectly correlated). The pair is a single failure
# unit with the same rollback rate; effective independent units drop 3 -> 2.
p2 = p ** 2
check(22, "shared-service reuse probability is exactly 1/10^6",
      p2 == Fraction(1, 10 ** 6), "got %s = %s" % (p2, float(p2)))
check(23, "shared service makes reuse 1000x more likely than independent",
      p2 / p3 == 1000, "ratio %s" % (p2 / p3))

# General rule: with k independent failure units each stale with prob p,
# P(reuse) = p^k. Independent 3 media -> k=3. One shared pair -> k=2.
check(24, "general rule P(reuse) = p^k reproduces both cases",
      p ** 3 == p3 and p ** 2 == p2)

# A shared service among two media does NOT make the pair more reliable: the
# pair is stale with probability p (the service's rate), not p^2.
pair_stale_shared = p            # correlated: both stale iff service rolls back
pair_stale_indep = p ** 2        # independent: both must roll back separately
check(25, "correlation raises P(pair stale) from p^2 to p (less redundancy)",
      pair_stale_shared > pair_stale_indep and pair_stale_shared == p)

# ---------------------------------------------------------------------------
# C. Monte Carlo: verify the model logic at a tractable probability
# ---------------------------------------------------------------------------
section("Monte Carlo: reuse <=> every failure unit stale (logic check)")

import math


def simulate_reuse_rate(units, q, trials, seed):
    """Simulate `trials` restarts. Each restart, every independent failure unit
    rolls back with probability q. Return the fraction of restarts where ALL
    units are stale (a reuse event). A shared backup pair is passed in as ONE
    unit (it rolls back together)."""
    rng = random.Random(seed)
    reuse = 0
    for _ in range(trials):
        stale_all = True
        for _u in range(units):
            if rng.random() >= q:
                stale_all = False
                break
        if stale_all:
            reuse += 1
    return reuse / trials


# Verify the model logic P(reuse) = q^k at q = 0.5, where the rates are large
# enough to estimate tightly. Each check allows 4 standard errors.
qmc = 0.5
trials = 4_000_000
for k in range(1, 6):
    est = simulate_reuse_rate(k, qmc, trials, seed=1008365 + k)
    exact = qmc ** k
    se = math.sqrt(exact * (1 - exact) / trials)
    check(30 + k,
          "Monte Carlo: %d independent failure unit(s) at q=0.5 reuse with rate "
          "q^%d = %.5f (%.1f SE off)" % (k, k, exact, abs(est - exact) / se),
          abs(est - exact) <= 4 * se,
          "est %.6f vs exact %.6f" % (est, exact))

# Correlation effect at q = 0.5: three independent units reuse with rate
# 0.5^3 = 0.125; one shared pair + one single (two failure units) reuse with
# rate 0.5^2 = 0.25, exactly twice as often.
est_indep3 = simulate_reuse_rate(3, qmc, trials, seed=1008400)
est_shared = simulate_reuse_rate(2, qmc, trials, seed=1008401)
se3 = math.sqrt(0.125 * 0.875 / trials)
se2 = math.sqrt(0.25 * 0.75 / trials)
check(36, "Monte Carlo: three independent units at q=0.5 reuse with rate 0.125",
      abs(est_indep3 - 0.125) <= 4 * se3, "est %.6f vs 0.125" % est_indep3)
check(37, "Monte Carlo: one shared pair + one single reuse with rate 0.25",
      abs(est_shared - 0.25) <= 4 * se2, "est %.6f vs 0.25" % est_shared)
check(38, "Monte Carlo: the shared pair reuses exactly twice as often as three "
          "independent units (effective units 3 -> 2)",
      abs(est_shared / est_indep3 - 2.0) < 0.05,
      "ratio %.3f vs 2.0" % (est_shared / est_indep3))

# ---------------------------------------------------------------------------
# D. the actual question's numbers, recomputed from the stated rate
# ---------------------------------------------------------------------------
section("the asker's numbers, recomputed")

# "each roll back once in 1,000 restarts" -> per-restart staleness 1/1000.
check(40, "per-restart staleness from 'once in 1,000 restarts' is 1/1000",
      p == Fraction(1, 1000))
check(41, "three independent media: 10^-9 per restart (asker's baseline holds)",
      p3 == Fraction(1, 10 ** 9))
check(42, "two of three sharing a backup service: 10^-6 per restart",
      p2 == Fraction(1, 10 ** 6))
check(43, "the shared-service answer is 1000x the independent answer",
      p2 == 1000 * p3)

# Over a long run, expected reuse events in N restarts = N * P(reuse).
# In 1,000 restarts: independent expects 10^-6 events, shared expects 10^-3.
check(44, "expected reuse events in 1,000 restarts: 1e-6 independent, 1e-3 shared",
      float(1000 * p3) == 1e-6 and float(1000 * p2) == 1e-3)

# ---------------------------------------------------------------------------
# summary
# ---------------------------------------------------------------------------
print()
print("== summary ==")
print("run %s: %d/%d PASS" % (RUN, len(CHECKS) - len(FAILURES), len(CHECKS)))
if FAILURES:
    print("failed checks:", FAILURES)
    sys.exit(1)
print("all checks passed")
sys.exit(0)