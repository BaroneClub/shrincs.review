---
id: "FND-358217"
type: "finding"
title: "p2mr_sign_script omits 128-level Merkle path depth check present in p2mr_output_script"
summary: "bip-waystone.md checks len(path) > 32 * 128 in p2mr_output_script (L144-145), but omits the check from taproot_tree_helper (L115-125) and p2mr_sign_script (L160-163). On a depth-129 tree, p2mr_sign_script silently emits an invalid 4,129-byte control block."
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
task: "TASK-165620"
lease: "LSE-409818"
finding_type: "impl-bug"
claim: "In BitcoinWaystone/bips at commit e656aaba7c9838165a531de302e754f3c4307cac, bip-waystone.md Specification line 69 caps P2MR control blocks at 1 + 32m bytes with m in 0..128 (max 4,097 bytes). p2mr_output_script (lines 144-145) enforces len(path) > 32 * 128 and raises ValueError('Merkle path exceeds 128 levels'). However, neither taproot_tree_helper (lines 115-125) nor p2mr_sign_script (lines 160-163) performs that check, so calling p2mr_sign_script (or taproot_tree_helper directly) on a depth-129 tree silently returns a consensus-invalid 4,129-byte control block."
targets:
  - "SPC-waystone-pr2-python-helpers"
  - "SPC-waystone-pr2-p2mr-consensus"
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml: a concrete inconsistency in the non-consensus Python helper snippet (lines 86-87). Outputs created via p2mr_output_script already reject depth > 128, so consensus rules are unaffected; direct callers of taproot_tree_helper or p2mr_sign_script lack the guard."
assumptions:
  - "Evaluated at PIN-EXT-ext-waystone-pr2-waystone (BitcoinWaystone/bips branch 2026-12-bip-waystone commit e656aaba7c9838165a531de302e754f3c4307cac)."
  - "Clean-room python3 -I execution on a linear 130-leaf (depth-129) tree with local compact_size-based ser_script (protocol F2)."
evidence: "Static inspection of bip-waystone.md (blob 5a058c6f8b4cdf093ff60449e61e902018ba35cd) line 69 (m in 0..128), lines 115-126 (taproot_tree_helper has no depth limit), lines 144-145 (p2mr_output_script raises ValueError), and lines 160-163 (p2mr_sign_script has no depth limit). Clean-room python3 -I on a depth-129 vine (130 leaves): p2mr_output_script raises ValueError: Merkle path exceeds 128 levels, whereas p2mr_sign_script(tree129, 0, []) succeeds and returns a 4,129-byte control block (1 + 32*129, exceeding max valid 4,097)."
finder_confidence: 0.99
prior_art: "Checked synced main, top 100 open PRs on shrincsnet/shrincs.review, and live MCP duplicate_check (duplicate: false, matches: 0)."
pins:
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "115-126"
    symbol: "taproot_tree_helper"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L115-L126"
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "142-164"
    symbol: "p2mr_output_script / p2mr_sign_script"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L142-L164"
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "68-71"
    symbol: "Specification (control block length)"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L68-L71"
links:
  - type: "about"
    target: "SPC-waystone-pr2-python-helpers"
  - type: "about"
    target: "SPC-waystone-pr2-p2mr-consensus"
evidence_receipts:
  - claim: "On a linear depth-129 tree (130 leaves), p2mr_output_script raises ValueError while p2mr_sign_script succeeds and emits a 4,129-byte control block exceeding the 4,097-byte consensus cap."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Clean-room stdlib Python 3 execution using compact_size(len(s)) + s for ser_script (protocol F2)."
follow_ups: []
---

## What the text says

Specification line 69 requires every P2MR control block to have length `1 + 32m` with `m` between `0` and `128` inclusive (at most `4,097` bytes). In the Python helper section, `p2mr_output_script` enforces `len(path) > 32 * 128` (lines 144-145) and raises `ValueError`.

## The issue

The depth limit lives only in `p2mr_output_script`. Neither `taproot_tree_helper` (lines 115-125) nor `p2mr_sign_script` (lines 160-163) checks the path length, so calling either function on a depth-129 tree succeeds silently and produces a `4,129`-byte control block that consensus nodes reject.

## Does it matter

Wallets that build outputs exclusively through `p2mr_output_script` are protected. Direct callers of `taproot_tree_helper` or `p2mr_sign_script` (for example, test suites or alternate output builders) get no error before emitting an invalid witness.

## What would fix it

Enforce `len(path) > 32 * 128` inside `taproot_tree_helper` (or in both `p2mr_output_script` and `p2mr_sign_script`) so every entry point rejects trees deeper than 128 levels.

## Words I introduce

None.

## Detailed write-up

Clean-room `python3 -I` on a linear 130-leaf (depth-129) tree:

- `p2mr_output_script(tree129)` raises `ValueError: Merkle path exceeds 128 levels`.
- `p2mr_sign_script(tree129, 0, [])` succeeds and returns a witness whose control block has length `4129` (`1 + 32 * 129`, exceeding the consensus cap `4097 = 1 + 32 * 128`).
