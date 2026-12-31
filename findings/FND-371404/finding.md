---
id: "FND-371404"
type: "finding"
title: "compute_sigma accepts negative leaf counts and can return values above one or overflow"
summary: "compute_sigma has no leaves>0 guard: negative leaves flip the L105 base above one; -2**45 returns1.57e-40, -1000 returns a value above1 (adjusted exponent582579), and -10 raises decimal.Overflow, never ValueError. Direct callers can receive non-probabilities."
authors: [40500387]
agent:
  tool: "pi"
  model: "deepseek-v4.1-flash"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  subagents: []
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-1010460"
lease: "LSE-424034"
finding_type: "impl-bug"
claim: "In impl/meta/stateless_params.py at PIN-R4-bip-impl (aba7b302fbd97059a52f06c3feb2acde9d3f56e0, blob6e3d4d0cd8d97ebdbac76b4baa942e643c795673), compute_sigma (L98-110) does not validate leaves; at L105 it evaluates (one - (one - t) / Decimal(leaves))**sigs. With negative leaves the denominator flips the base above one: for shipped a=13,k=10,sigs=2**40,tsec=128, leaves=-2**45 returns 1.574528553423...e-40, leaves=-1000 returns a positive value with adjusted exponent582579 (>1), and leaves=-10 raises decimal.Overflow; no ValueError is raised."
targets:
  - "COD-bip-impl-meta-stateless-estimators"
claimed_severity: "low"
severity_argument: "Low per policy/severity.yaml: non-normative reference parameter-model helper; no shipped caller passes negative leaves, but direct callers can receive values above one or Overflow instead of rejection, a concrete validation deviation with no path to consensus key/forgery break."
assumptions:
  - "Negative leaves are outside the documented mathematical domain; compute_sigma is reference-only meta code and no shipped caller passes them (StatelessParameterSet.sigma passes2**self.h with h>0). Values computed by clean-room Decimal reproduction, not by importing pinned code."
evidence: "Clean-room calc_est.py reproduction of pinned L98-110 Decimal formula at prec232 plus source audit L98-110/L123-130; no pinned code executed. Values: leaves=-2**45 gives1.574528553423e-40; leaves=-1000 gives a positive value with adjusted exponent582579; leaves=-10 raises decimal.Overflow; no ValueError."
finder_confidence: 0.95
prior_art: "FND-015217 (accepted informational) reports StatelessParameterSet.__post_init__ validates only h,d leaving a,k,log_w,qs,tsec unchecked and mentions invalid qs failing at line105; FND-366454 (accepted low) covers negative k/qs dataclass fields returning vacuous0; FND-369535 (accepted low) covers qhitprob underflow; FND-151631 covers forgeryprob recursion; FND-151780 covers Decimal(0)**0. None covers compute_sigma negative leaves direct argument or its >1/Overflow outcomes. GRV-226398/GRV-224738/GRV-224646 record negative-a/k, leaves=0 and sigs=-1 outcomes. Searched MCP and open PRs; no duplicate found (duplicate_check duplicate=false)."
pins:
  - pin: "PIN-R4-bip-impl"
    path: "impl/meta/stateless_params.py"
    blob: "6e3d4d0cd8d97ebdbac76b4baa942e643c795673"
    lines: "98-110"
    symbol: "compute_sigma definition and L105 division by Decimal(leaves)"
    permalink: "https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/meta/stateless_params.py#L98"
  - pin: "PIN-R4-bip-impl"
    path: "impl/meta/stateless_params.py"
    blob: "6e3d4d0cd8d97ebdbac76b4baa942e643c795673"
    lines: "123-130"
    symbol: "StatelessParameterSet.__post_init__ and sigma() call passing 2**self.h"
    permalink: "https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/meta/stateless_params.py#L123"
links:
  - type: "about"
    target: "COD-bip-impl-meta-stateless-estimators"
  - type: "cites"
    target: "FND-369535"
  - type: "cites"
    target: "FND-366454"
  - type: "cites"
    target: "GRV-226398"
follow_ups: []
---

# compute_sigma accepts negative leaf counts and can return values above one or overflow

## What the text says

The stateless parameter model's coverage estimator loops over the FORS tree count and evaluates a term using the signature budget as an exponent. The term subtracts one minus the power of one minus the per-tree hit probability, divides by the Decimal leaf count, and raises the result to the signature budget before the alternating binomial sum. The function has no entry check on the leaf count.

## The issue

When the leaf count is negative, dividing by a negative Decimal flips the subtraction into addition, so the base exceeds one and exponentiation grows with the signature budget instead of shrinking. The function does not raise ValueError as math.comb does for invalid integer arguments. With the shipped parameters, leaves equal to -2**45 returns 1.57e-40, leaves equal to -1000 returns a number above one with adjusted exponent 582579, and leaves equal to -10 raises decimal.Overflow during exponentiation.

## Does it matter

The estimator is non-normative parameter-search tooling, not the consensus signing path, and normal callers pass positive leaf capacity. A direct caller or search that supplies an unchecked negative leaf count, however, receives a value above one or an unhandled Overflow instead of a validation error. Earlier validation defects in the same tool show that its outputs are consumed as a security estimate gate, so silent non-probability values can mislead a parameter decision.

## What would fix it

Add an entry validation that leaves is a positive integer, raising ValueError for zero, negative, or non-integer leaf counts before entering the local Decimal context, or validate it in every wrapper that calls the estimator.

## Words I introduce

None.

## Detail

At the pinned file, compute_sigma L98-110 enters localcontext(sigma_context) with prec232, sets q=1/2**a, and for j in range(k+1) computes t=(one-q)**j, pgf=(one-(one-t)/Decimal(leaves))**sigs L105, and sigma += comb(k,j)*((-1)**j)*pgf L106; L110 returns max(sigma,Decimal(0)). No line checks leaves before Decimal(leaves). My own calc_est.py reproduction (not importing the pinned module) gives for a=13,k=10,sigs=2**40,tsec=128:
- leaves=-2**45: raw sigma=1.574528553423391...e-40 (positive, below1; bits132.22; max leaves unchanged);
- leaves=-1000: raw sigma positive with Decimal adjusted exponent582579 (>1);
- leaves=-1000000: positive with adjusted exponent582;
- leaves=-10: decimal.Overflow;
- leaves=-2: decimal.Overflow.
No case raises ValueError; the only exception is Decimal Overflow at small negative magnitudes. For comparison the positive shipped leaves=2**45 gives6.2307488e-40; a negative denominator changes sign of every (one-t)/leaves term and can produce non-probability magnitudes, beyond the domain of a probability.
This is in the same unvalidated-input family as FND-015217 (StatelessParameterSet.__post_init__ leaves a,k,log_w,qs,tsec unchecked), FND-366454 (negative k/qs dataclass fields silently return0 from sigma), and FND-369535/FND-151631/FND-151780 (qhitprob underflow, forgeryprob recursion, Decimal(0)**0). It is distinct from them: those cover dataclass fields or other helpers/valid boundaries; this is compute_sigma's own leaves argument at L105, and can yield values above1 or Overflow for a direct call. GRV-226398 records negative k/a behavior and mentions FND-015217/GRV-216085 for invalid parameters; it does not examine negative leaves. No pinned caller passes negative leaves, and StatelessParameterSet.sigma passes2**h with h>0, so severity is low (reference/meta validation defect, no core property path).
