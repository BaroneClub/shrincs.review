---
id: "FND-358091"
type: "finding"
title: "bip-wayscript.md Test Vectors omits explicit 0x01 and 0x81 pair for self-annexed P2MR input"
summary: "bip-wayscript.md Test Vectors L311-313 do not require both hash_type 0x01 (self sha_annex omitted per L235) and 0x81 (self sha_annex included per L268-269) on a self-annexed P2MR input, letting a BIP 341 porting bug or dropped 0x81 sha_annex escape if only one hash_type is tested."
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
task: "TASK-167095"
lease: "LSE-409699"
finding_type: "vector-gap"
claim: "In BitcoinWaystone/bips at commit 411ae09456b249a0410ce0a06d2600cd4137f228, bip-wayscript.md section 'Test Vectors' (lines 301-314, still marked TK) lists required test cases including annex mutation on another P2MR input (line 311) and a P2MR input whose annex is the single byte 0x50 whose message differs from the same input without an annex (line 312). However, lines 311-313 never require exact-message vectors for a self-annexed P2MR input under both hash_type = 0x01 (where self sha_annex is removed per line 235 because sha_annexes commits to all P2MR annexes) and hash_type = 0x81 (SIGHASH_ANYONECANPAY, where self sha_annex is included per lines 268-269). Because spend_type (line 262) also flips from 2 to 3 when an annex is present, the 'differs' requirement on line 312 alone is satisfied even by a broken implementation that retains BIP 341 self sha_annex on 0x01 or drops self sha_annex on 0x81."
targets:
  - "SPC-waystone-pr1-sighash"
claimed_severity: "informational"
severity_argument: "Fits the informational calibration for vector-gap findings in policy/severity.yaml: the normative signature-message specification (lines 235, 253-258, 262, and 268-269) is unambiguous and internally consistent, and the test-vector list is still marked TK (line 303). Adding the explicit 0x01 and 0x81 pair closes a clear requirement gap before vectors are finalized."
assumptions:
  - "Evaluated at PIN-EXT-ext-waystone-pr1-wayscript (BitcoinWaystone/bips branch bip-wayscript commit 411ae09456b249a0410ce0a06d2600cd4137f228)."
  - "Static inspection and clean-room python3 -I field-layout and SHA-256 simulation of SigMsg (protocol F2)."
evidence: "Static inspection of bip-wayscript.md (blob bbe36819e707c2c717e83e26086d982b05427224) line 235 (removed sha_annex when not ANYONECANPAY), lines 253-258 (sha_annexes), line 262 (spend_type = 2 + annex_present), lines 268-269 (sha_annex included when ANYONECANPAY and annex_present == 1), and lines 301-314 (Test Vectors TK list). Clean-room python3 -I confirms: (1) under 0x01, retaining self sha_annex (BIP 341 porting bug) produces a different SHA-256 digest from the spec while still differing from no-annex; (2) under 0x81, dropping self sha_annex produces a different SHA-256 digest from the spec while spend_type=3 still makes with-annex differ from no-annex."
finder_confidence: 0.99
prior_art: "Checked synced main, top 100 open PRs on shrincsnet/shrincs.review, and live MCP duplicate_check (duplicate: false, matches: 0). No existing record covers this self-annex 0x01 vs 0x81 vector-list gap."
pins:
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "233-237"
    symbol: "Signature message (diff vs BIP 342)"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L233-L237"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "261-271"
    symbol: "Data about this input"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L261-L271"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "301-314"
    symbol: "Test Vectors"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L301-L314"
links:
  - type: "about"
    target: "SPC-waystone-pr1-sighash"
evidence_receipts:
  - claim: "Clean-room SigMsg field layout and SHA-256 simulation confirms retaining self sha_annex on 0x01 or dropping it on 0x81 alters the digest relative to spec while still passing a naive 'differs from no-annex' check when spend_type flips 2 -> 3."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Clean-room stdlib Python simulation of the annex field layout and SHA-256 digest separation; full transaction vectors are marked TK in bip-wayscript.md."
follow_ups: []
---

## What the text says

In `bip-wayscript.md`, non-`ANYONECANPAY` signature messages omit the input's own `sha_annex` (line 235) because `sha_annexes` covers all P2MR annexes (lines 253-258), while `SIGHASH_ANYONECANPAY` messages include `sha_annex` when `annex_present == 1` (lines 268-269). Line 262 sets `spend_type = 2 + annex_present`. Under `Test Vectors` (lines 301-314, marked `TK`), line 311 mutates another P2MR input's annex and line 312 requires a 1-byte `0x50` annex whose message differs from no-annex.

## The issue

The list omits requiring exact expected messages for a self-annexed P2MR input under both `0x01` (self `sha_annex` absent) and `0x81` (self `sha_annex` present). Testing one hash type, or only checking that the message differs from no-annex, misses retaining self `sha_annex` on `0x01` or dropping it on `0x81`.

## Does it matter

The normative rules are clear and vectors are still `TK` (line 303). Adding this bullet before authoring vectors prevents consensus bugs when porting BIP 341 sighash code.

## What would fix it

Extend line 312 to require exact-digest/signature vectors for a self-annexed P2MR input (including 1-byte `0x50`) under both `0x01` and `0x81`, plus negative checks for double-committed `0x01` or omitted `0x81` `sha_annex`.

## Words I introduce

None.

## Detailed write-up

### Clean-room `python3 -I` layout and mutant matrix

| Mode | `ht = 0x01` fields (no annex -> with `0x50`) | `ht = 0x81` fields (no annex -> with `0x50`) | Exact digest matches spec? |
| --- | --- | --- | --- |
| Spec (`bip-wayscript.md`) | `[sha_annexes]` -> `[sha_annexes]` (plus `spend_type` 2 -> 3) | `[]` -> `[self_sha_annex]` (plus `spend_type` 2 -> 3) | Yes |
| Mutant A (BIP 341 self `sha_annex` kept on `0x01`) | `[sha_annexes]` -> `[sha_annexes, self_sha_annex]` | `[]` -> `[self_sha_annex]` | No on `0x01` (`differs=True`!) |
| Mutant B (self `sha_annex` dropped on `0x81`) | `[sha_annexes]` -> `[sha_annexes]` | `[]` -> `[]` | No on `0x81` (`spend_type` 2 -> 3 still differs) |

SHA-256 digest comparisons on representative annex payloads (`annex = 0x50`) confirm `spec != Mutant A` on `0x01` and `spec != Mutant B` on `0x81`.
