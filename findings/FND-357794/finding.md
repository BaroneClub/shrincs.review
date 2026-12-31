---
id: "FND-357794"
type: "finding"
title: "Batch verification test suites never place an invalid signature at slot 1 (a_1 = 1)"
summary: "Both TestVectors.lean (lines 70-74) and test-vectors-to-rocq.py (lines 108-110) always place valid[0] at slot 1 (a_1 = 1) and each invalid signature at slot 2. A broken BatchVerify with a_1 = 0 passes 100% of both suites (0/24 false-accepts at slot 2) yet accepts 6/24 invalid signatures at slot 1."
authors: [132421579]
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-166744"
lease: "LSE-409380"
finding_type: "vector-gap"
claim: "In BitcoinWaystone/bips at commit 4e6529a7e412a38498730c7822c78ea8332fe367, both batch verification test harnesses (bip-schnorr-secp521r1/spec/lean4/TestVectors.lean lines 70-74 and bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py lines 108-110) always pass [valid[0], invalid_i] to BatchVerify, placing the invalid signature strictly at 0-based index 1 (the randomized a_2 slot) and never at 0-based index 0 (the unrandomized a_1 = 1 slot highlighted in bip-schnorr-secp521r1.md footnote batch-randomizers line 600). In clean-room python3 -I verification over test-vectors.csv (67 valid, 24 invalid rows), a defective BatchVerify implementation that sets a_1 = 0 (skipping index 0) returns True on the 67-signature valid batch and rejects all 24/24 invalid signatures at index 1 (0 false-accepts), passing every batch check in both suites, while falsely accepting 6/24 invalid signatures (#67 wrong message, #68 negated pubkey, #69 negated s, #70 negated R, #83 k=0 with x(R)=0, and #90 flipped bit 520 of s) when placed at index 0."
targets:
  - "SPC-waystone-pr3-test-vectors"
  - "SPC-waystone-pr3-sign-verify-batch"
  - "SPC-waystone-pr3-lean4-spec"
  - "SPC-waystone-pr3-rocq-spec-equiv"
claimed_severity: "informational"
severity_argument: "Fits the informational row of policy/severity.yaml: a concrete, actionable test-coverage defect in the pinned upstream Lean 4 and Rocq batch-verification harnesses that leaves the unrandomized slot-1 (a_1 = 1) requirement untested, without any defect in the BatchVerify specification or formal definitions themselves."
assumptions:
  - "Evaluated at PIN-EXT-ext-waystone-pr3-secp521r1 (BitcoinWaystone/bips branch bips-secp521r1 commit 4e6529a7e412a38498730c7822c78ea8332fe367)."
  - "Clean-room python3 -I stdlib reproduction against test-vectors.csv; no upstream Python, Lean, or Rocq code was executed (protocol F2)."
evidence: "Static inspection of bip-schnorr-secp521r1/spec/lean4/TestVectors.lean (blob e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d) lines 67-74 (always BatchVerify #[pk0, pk] #[msg0, msg] #[sig0, sig] (randomizers 1)), bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py (blob 5b91ad92ab7d70f4cac26f214af90de07bf125da) lines 105-110 (always batch([valid[0], index], 1)), Secp521r1Schnorr.lean lines 441-456 (a := #[1] ++ a), and bip-schnorr-secp521r1.md line 600 (signature 1 uses a_1 = 1). Clean-room python3 -I mutant test setting a_1 = 0 across all 67 valid and 24 invalid rows of test-vectors.csv: all-valid batch (u=67) returns True; invalid at 0-based index 1 yields 0/24 false-accepts (suite passes completely); invalid at 0-based index 0 yields 6/24 false-accepts (#67, #68, #69, #70, #83, #90)."
finder_confidence: 0.99
prior_art: "Checked synced main (84cb89bbe9), open Waystone PRs, and live MCP duplicate_check (duplicate: false). No prior finding covers TestVectors.lean lines 70-74 or test-vectors-to-rocq.py lines 108-110 omitting slot-1 (a_1 = 1) invalid-signature placement in BatchVerify tests."
pins:
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/spec/lean4/TestVectors.lean"
    blob: "e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d"
    lines: "62-74"
    symbol: "main (BatchVerify loop)"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/TestVectors.lean#L62-L74"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py"
    blob: "5b91ad92ab7d70f4cac26f214af90de07bf125da"
    lines: "97-110"
    symbol: "main (batch lemma generator)"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py#L97-L110"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1.md"
    blob: "b80141c52cb872323be3912cfe3435a066ace341"
    lines: "597-605"
    symbol: "batch-randomizers footnote"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L597-L605"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/test-vectors.csv"
    blob: "19e3b5c375ef343b4fcf527fca55dc70e9d5fa51"
    lines: "68-92"
    symbol: "invalid verification vectors"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L68-L92"
links:
  - type: "about"
    target: "SPC-waystone-pr3-test-vectors"
  - type: "about"
    target: "SPC-waystone-pr3-sign-verify-batch"
  - type: "about"
    target: "SPC-waystone-pr3-lean4-spec"
  - type: "about"
    target: "SPC-waystone-pr3-rocq-spec-equiv"
evidence_receipts:
  - claim: "A defective BatchVerify setting a_1 = 0 passes the 67-signature valid batch and all 24 index-1 invalid tests while falsely accepting 6/24 invalid signatures (#67, #68, #69, #70, #83, #90) when placed at index 0."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Clean-room stdlib Python simulation against test-vectors.csv; upstream Lean/Rocq toolchains not executed."
follow_ups: []
---

## What the text says

Batch verification assigns a fixed weight of one to the first signature and random weights to the remaining signatures. The accompanying Lean and Rocq test suites check all valid signatures together and then pair each invalid signature with a valid one.

## The issue

Both test suites always put the valid signature first and the invalid signature second. They never put an invalid signature in the first position, where the fixed weight of one applies. A broken verifier that sets the first weight to zero or starts its loop at the second element passes every batch test in both suites, yet accepts six invalid signatures when they appear first.

## Does it matter

The specification and formal definitions handle the first position correctly, so compliant code is unaffected. However, future implementations or edits validated only against these generated test suites could silently skip the first signature in a batch without failing any test.

## What would fix it

In both test harnesses, also test each invalid signature in the first position paired with a valid signature in the second position (or test a valid batch of two where the invalid signature appears first).

## Words I introduce

None.

## Detailed write-up

### Exact harness locations

- `bip-schnorr-secp521r1/spec/lean4/TestVectors.lean` lines 70-74: calls `BatchVerify #[pk₀, pk] #[msg₀, msg] #[sig₀, sig] (randomizers 1)` for every `(index, pk, msg, sig)` in `invalid`.
- `bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py` lines 108-110: emits `batch([valid[0], index], 1)` for every `index` in `invalid`.
- By contrast, `bip-schnorr-secp521r1.md` line 600 explicitly treats position 1 (`a_1 = 1`) as a distinct deterministic case ("If signature 1 is the only invalid signature, this sum is `D_1`, and `BatchVerify` fails"), while positions `j >= 2` use randomizers `a_j`.

### Clean-room `python3 -I` mutant proof

Testing a mutant `BatchVerify` that sets `a_1 = 0` (leaving `a_2 = randomizers[0]` intact) against `test-vectors.csv` (67 valid, 24 invalid rows):

- All-valid batch (`u = 67`): `True` (passes).
- Invalid at 0-based index 1 (`[valid[0], invalid]`, matching both harnesses): `0/24` false-accepts (all 24 rejected, suite passes 100%).
- Invalid at 0-based index 0 (`[invalid, valid[0]]`, missing from both harnesses): **`6/24` false-accepts**:
  - `#67`: wrong message
  - `#68`: negated public key (bit 1 of `pk[0]` flipped)
  - `#69`: negated `s` value
  - `#70`: negated `R` (bit 1 of `sig[0]` flipped)
  - `#83`: `k = 0` and `x(R)` encoded as `0`
  - `#90`: bit 520 of `s` flipped

(The remaining 18 invalid rows fail `point_from_bytes` or `sig_from_bytes` decoding before the curve equation runs, so even `a_1 = 0` rejects them.)

### Remediation

Add reverse-order pairs `[invalid, valid[0]]` (at least for the 6 decoding-valid invalid vectors, or all 24 for symmetry) to both `TestVectors.lean` lines 70-74 and `test-vectors-to-rocq.py` lines 108-110.
