---
id: "FND-357838"
type: "finding"
title: "taproot_tree_helper silently drops extra leaves when given a list of length >= 3"
summary: "bip-waystone.md copies taproot_tree_helper (L115-125) without checking len(script_tree) == 2 despite docstrings specifying a two-element list. On a 3-leaf flat list, p2mr_output_script returns the 2-leaf scriptPubKey (silently dropping leaf 2) and p2mr_sign_script(..., 2, []) raises IndexError."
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
task: "TASK-165604"
lease: "LSE-409453"
finding_type: "impl-bug"
claim: "In BitcoinWaystone/bips at commit e656aaba7c9838165a531de302e754f3c4307cac, bip-waystone.md lines 133 and 156 document script_tree as either a (leaf_version, script) tuple or 'a list of two elements, each with the same structure as script_tree itself'. However, taproot_tree_helper (lines 115-125, copied unmodified from BIP 341) never validates len(script_tree) == 2 and unconditionally accesses script_tree[0] and script_tree[1]. When passed a flat list of 3 or more leaves, p2mr_output_script silently discards index 2 and beyond, returning the exact same 34-byte scriptPubKey as the 2-leaf prefix while returning len(info) == 2. Subsequent p2mr_sign_script(flat3, 2, []) raises IndexError: list index out of range."
targets:
  - "SPC-waystone-pr2-python-helpers"
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml: a concrete input-validation bug in the non-consensus Python helper snippet copied from BIP 341 (bip-waystone.md line 106). Valid binary trees behave identically, but passing a flat list of 3+ leaves silently drops spending branches from the committed Merkle root instead of failing fast with ValueError."
assumptions:
  - "Evaluated at PIN-EXT-ext-waystone-pr2-waystone (BitcoinWaystone/bips branch 2026-12-bip-waystone commit e656aaba7c9838165a531de302e754f3c4307cac)."
  - "Static inspection and clean-room python3 -I execution of the helper snippet with a local compact_size-based ser_script definition (protocol F2)."
evidence: "Static inspection of bip-waystone.md (blob 5a058c6f8b4cdf093ff60449e61e902018ba35cd) lines 115-125 (taproot_tree_helper accesses script_tree[0] and script_tree[1] with no length or type check) and lines 131-133, 154-156 (docstrings require a tuple or a list of two elements). Clean-room python3 -I execution on flat2 = [(0xc2, b'\x51'), (0xc2, b'\x52')] vs flat3 = [(0xc2, b'\x51'), (0xc2, b'\x52'), (0xc2, b'\x53')] yields len(info2)=2, len(info3)=2, spk3==spk2 is True, leaf2 absent from info3, and p2mr_sign_script(flat3, 2, []) raises IndexError: list index out of range."
finder_confidence: 0.99
prior_art: "Checked synced main (84cb89bbe9) and top 100 open PRs on shrincsnet/shrincs.review. No existing record covers missing len(script_tree) == 2 validation in bip-waystone.md taproot_tree_helper."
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
    lines: "129-164"
    symbol: "p2mr_output_script / p2mr_sign_script"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L129-L164"
links:
  - type: "about"
    target: "SPC-waystone-pr2-python-helpers"
evidence_receipts:
  - claim: "Given a flat 3-leaf list flat3, taproot_tree_helper returns len(info) == 2 and the exact same scriptPubKey as flat2, silently dropping the third leaf, while p2mr_sign_script(flat3, 2, []) raises IndexError."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Clean-room stdlib Python 3 execution using compact_size(len(s)) + s for ser_script, which is referenced but omitted in bip-waystone.md."
follow_ups: []
---

## What the text says

Both `p2mr_output_script` (lines 131-133) and `p2mr_sign_script` (lines 154-156) specify that `script_tree` is either a `(leaf_version, script)` tuple or a list of two elements, each having the same structure. The helper `taproot_tree_helper` (lines 115-125) is copied unmodified from BIP 341.

## The issue

When `script_tree` is not a `tuple`, `taproot_tree_helper` immediately recurses on `script_tree[0]` and `script_tree[1]` without checking `isinstance(script_tree, list)` or `len(script_tree) == 2`. Any element at index 2 or higher is silently ignored.

## Does it matter

Valid binary trees work as expected, and consensus validation is unaffected. However, a caller that accidentally passes a flat list of three or more leaves (for example, `[leaf0, leaf1, leaf2]` instead of `[[leaf0, leaf1], leaf2]`) receives a valid-looking 34-byte P2MR output script that omits `leaf2` and all subsequent leaves from the Merkle root. Attempting to spend `leaf2` later via `p2mr_sign_script(flat3, 2, [])` raises `IndexError`, and the coins are unspendable via the dropped branch.

## What would fix it

Guard the non-tuple branch of `taproot_tree_helper` with `if not isinstance(script_tree, list) or len(script_tree) != 2: raise ValueError("script_tree must be a (leaf_version, script) tuple or a 2-element list")`.

## Words I introduce

None.

## Detailed write-up

### Exact behavior at lines 115-125

```python
def taproot_tree_helper(script_tree):
    if isinstance(script_tree, tuple):
        leaf_version, script = script_tree
        h = tagged_hash("TapLeaf", bytes([leaf_version]) + ser_script(script))
        return ([((leaf_version, script), bytes())], h)
    left, left_h = taproot_tree_helper(script_tree[0])
    right, right_h = taproot_tree_helper(script_tree[1])
    ret = [(l, c + right_h) for l, c in left] + [(l, c + left_h) for l, c in right]
    if right_h < left_h:
        left_h, right_h = right_h, left_h
    return (ret, tagged_hash("TapBranch", left_h + right_h))
```

No check verifies `len(script_tree) == 2`. Note that `p2mr_output_script` also has no way to detect the omission because `info` already lacks the dropped leaves.

### Clean-room `python3 -I` reproduction results

With `flat2 = [(0xc2, b"\x51"), (0xc2, b"\x52")]` and `flat3 = [(0xc2, b"\x51"), (0xc2, b"\x52"), (0xc2, b"\x53")]`:

- `len(info2) == 2`
- `len(info3) == 2`
- `p2mr_output_script(flat3) == p2mr_output_script(flat2)` is `True`
- `p2mr_sign_script(flat3, 2, [])` raises `IndexError: list index out of range`

### Note on origin

`bip-waystone.md` line 106 notes `taproot_tree_helper` is copied unmodified from BIP 341, so this same missing length check is inherited from BIP 341's illustrative snippet. Adding a two-line check prevents silent branch loss in wallets adapting the snippet directly.
