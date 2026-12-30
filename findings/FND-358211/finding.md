---
id: "FND-358211"
type: "finding"
title: "bdk-hashcover miniscript Plan::scriptsig_size and witness_size undercount sh, wsh, sh(wsh), sh(wpkh)"
summary: "In SatoshiPortal/bdk-hashcover (miniscript branch at 6db34cb1, src/plan.rs:241-315), Plan::scriptsig_size and Plan::witness_size omit wrapped-SegWit push bytes and redeem/witness scripts, undercounting sh(wpkh) by 4 WU, wsh by varint(L)+L WU, sh(wsh) by 4+varint(L)+L WU, and sh by 4*(push(L)+L) WU."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-1005549"
lease: "LSE-409687"
targets:
  - "IMP-bdk-hashcover"
links:
  - type: "about"
    target: "IMP-bdk-hashcover"
    note: "Plan::scriptsig_size, Plan::witness_size, and Plan::satisfaction_weight undercounting in SatoshiPortal/bdk-hashcover miniscript branch"
  - type: "cites"
    target: "FND-019702"
    note: "Prior finding establishing Plan size undercounting in shrincsnet/rust-miniscript-dev; this finding verifies the same defect independently in SatoshiPortal/bdk-hashcover's separate miniscript branch (PIN-EXT-ext-bdk-hashcover-miniscript)."
  - type: "cites"
    target: "FND-149409"
    note: "Prior finding documenting the varint_len(wit.len()) vs varint_len(scriptsig_bytes) +8 WU bug in shrincsnet/rust-miniscript-dev; also present in bdk-hashcover's src/plan.rs:247."
  - type: "cites"
    target: "FND-046596"
    note: "Prior finding on IMP-bdk-hashcover; this finding addresses a distinct defect in the miniscript branch Plan size/weight methods (src/plan.rs:241-315)."
pins:
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/plan.rs"
    blob: "ce731cc6722bca63dd177c05cc49c5b3b0b9564f"
    lines: "241-315"
    symbol: "Plan::satisfaction_weight, Plan::scriptsig_size, Plan::witness_size, Plan::satisfy"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/plan.rs#L241-L315"
finding_type: "impl-bug"
claim: "In SatoshiPortal/bdk-hashcover's miniscript branch at commit 6db34cb14f8b40e9a9603f52b5036f554a472d39 (src/plan.rs:241-315, blob ce731cc6722bca63dd177c05cc49c5b3b0b9564f), Plan::scriptsig_size(), Plan::witness_size(), and Plan::satisfaction_weight() systematically undercount serialized input weight across all four P2SH/P2WSH descriptor families: (1) sh(wpkh(K)): scriptsig_size() returns 1+1+1+20 = 23 B (L251), omitting the 1-byte OP_PUSHBYTES_22 push opcode in unsigned_script_sig() (23 B payload + 1 B CompactSize = 24 B serialized), undercounting by 1 B = 4 WU; (2) wsh(ms): witness_size() (L262) measures only self.template, omitting the witness_script appended by Plan::satisfy (L308-313), undercounting by varint_len(L_ws) + L_ws WU (36 WU for 35 B pk(K); 303 WU for 300 B script); (3) sh(wsh(ms)): combines both defects — scriptsig_size() returns 1+1+1+32 = 35 B (L253) vs 36 B serialized (missing OP_PUSHBYTES_34, -4 WU) and witness_size() omits witness_script (-varint_len(L_ws) - L_ws WU), undercounting by 4 + varint_len(L_ws) + L_ws WU (40 WU for pk(K); 307 WU for 300 B script); and (4) sh(ms): Sh::plan_satisfaction builds self.template without redeem_script (and Plan::satisfy at L284-298 also omits it), so scriptsig_size() (L247) undercounts a valid P2SH spend (Sh::get_satisfaction) by 4*(push_opcode_len(L_rs) + L_rs) WU (144 WU for 35 B pk(K), plus +8 WU once scriptSig exceeds 252 B because witness_size uses varint_len(template.len()))."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml (matching FND-019702 3/3 valid/low on shrincsnet/rust-miniscript-dev): fee estimation and coin selection using Plan::satisfaction_weight underpay by 4 WU (sh(wpkh)) to hundreds/thousands of WU (wsh, sh(wsh), sh), which can cause transactions to miss target feerates or fail minimum-relay-fee policy, without causing fund loss or consensus invalidity on SegWit spends."
assumptions:
  - "A wallet or custom planner in SatoshiPortal/bdk-hashcover relies on Plan::scriptsig_size(), Plan::witness_size(), or Plan::satisfaction_weight() for sh(...), wsh(...), sh(wsh(...)), or sh(wpkh(...)) inputs."
  - "Clean-room serialization calculation and static source trace against pinned src/plan.rs (commit 6db34cb14f8b40e9a9603f52b5036f554a472d39); zero upstream binaries were executed."
evidence: "Traced src/plan.rs:241-315, src/descriptor/sh.rs:326-365 and 406-419, and src/util.rs:46-48 at pinned commit 6db34cb14f8b40e9a9603f52b5036f554a472d39, and verified exact planned vs serialized scriptSig, witness, and weight-unit deltas across all four descriptor types with evidence/bdk_hashcover_plan_size_calc.py."
evidence_receipts:
  - claim: "In src/plan.rs:241-315 at 6db34cb1, scriptsig_size returns 23 (ShWpkh, L251), 35 (ShWsh, L253), and witness_size(template) (Sh, L247), while witness_size (L262) omits witness_script pushed in Plan::satisfy (L308-313)."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static inspection of src/plan.rs:241-315, src/descriptor/sh.rs:326-365, and src/util.rs:46-48 at commit 6db34cb14f8b40e9a9603f52b5036f554a472d39."
  - claim: "Clean-room serialization calculation (bdk_hashcover_plan_size_calc.py) verifies exact deltas for 35 B pk(K): sh(wpkh) -4 WU, wsh -36 WU, sh(wsh) -40 WU, and sh -144 WU (vs valid P2SH spend; Plan::satisfy also omits redeem_script), scaling to 303-1,220 WU at 300 B."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Deterministic Python clean-room serialization check matching exact Bitcoin CompactSize and push-opcode rules against pinned src/plan.rs formulas."
    evidence_path: "findings/FND-358211/evidence/bdk_hashcover_plan_size_calc.py"
finder_confidence: 0.99
prior_art: "Extends FND-019702 and FND-149409 (which covered shrincsnet/rust-miniscript-dev only) by independently verifying all four descriptor families (sh, wsh, sh(wsh), sh(wpkh)) in SatoshiPortal/bdk-hashcover's separate miniscript branch (PIN-EXT-ext-bdk-hashcover-miniscript at 6db34cb1), quantifying exact byte/WU deltas, and noting that Plan::satisfy at L284-298 also omits redeem_script for legacy DescriptorType::Sh."
---

## What the text says

In `SatoshiPortal/bdk-hashcover`'s `miniscript` branch (`src/plan.rs` lines 241-315), `Plan::satisfaction_weight()` returns `self.witness_size() + self.scriptsig_size() * 4`. `Plan::scriptsig_size()` returns `witness_size(self.template.as_ref())` for legacy `sh(...)` (line 247), `1 + 1 + 1 + 20 = 23` for `sh(wpkh(...))` (line 251), `1 + 1 + 1 + 32 = 35` for `sh(wsh(...))` (line 253), and `1` for native `wsh(...)` (line 255). `Plan::witness_size()` returns `witness_size(self.template.as_ref())` for all SegWit descriptors (line 262).

## The issue

This finding is about the `SatoshiPortal/bdk-hashcover` miniscript implementation. All four descriptor families (`sh`, `wsh`, `sh(wsh)`, and `sh(wpkh)`) are undercounted by `Plan::scriptsig_size()`, `Plan::witness_size()`, and `Plan::satisfaction_weight()`: wrapped SegWit arms omit the outer script-push opcode (`OP_PUSHBYTES_22` / `OP_PUSHBYTES_34`), `wsh` and `sh(wsh)` omit the `witness_script` that `Plan::satisfy` appends at lines 308-313, and legacy `sh` omits the `redeem_script` (which `Plan::satisfy` at lines 284-298 also omits).

## Does it matter

Callers budgeting transaction weight or fees from `Plan::satisfaction_weight()` underpay by `4` weight units per `sh(wpkh)` input and by `36` to several thousand weight units per `wsh`, `sh(wsh)`, or `sh` input depending on script length, which can cause transactions to fall below target feerates or fail relay policy.

## What would fix it

Charge `1 + 1 + 1 + 1 + 20 = 24` bytes for `ShWpkh` and `1 + 1 + 1 + 1 + 32 = 36` bytes for `ShWsh` in `Plan::scriptsig_size()`, add `varint_len(L_ws) + L_ws` (and item-count varint delta) for `Wsh` and `ShWsh` in `Plan::witness_size()`, and include `redeem_script` push bytes plus `varint_len(scriptsig_bytes)` in both `Plan::scriptsig_size()` and `Plan::satisfy()` for legacy `Sh`.

## Words I introduce

None.

## Detailed Analysis

### Exact planned vs. serialized comparison (`pk(K)`, 72-byte ECDSA sig, 35-byte script)
Verified deterministically by `evidence/bdk_hashcover_plan_size_calc.py` against `src/plan.rs:241-315`, `src/descriptor/sh.rs:326-365` & `406-419`, and `src/util.rs:46-48` at commit `6db34cb14f8b40e9a9603f52b5036f554a472d39`:

| Descriptor | Planned `scriptSig` | Actual `scriptSig` | `dSS` | Planned witness | Actual witness | `dWit` | Planned WU | Actual WU | **Delta WU** |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `sh(pk(K))` *(vs valid P2SH spend)* | 74 B | 110 B | `+36 B` | 0 B | 0 B | `0 B` | 296 | 440 | **`+144 WU`** |
| `wsh(pk(K))` *(vs `Plan::satisfy`)* | 1 B | 1 B | `0 B` | 74 B | 110 B | `+36 B` | 78 | 114 | **`+36 WU`** |
| `sh(wsh(pk(K)))` *(vs `Plan::satisfy`)* | 35 B | 36 B | `+1 B` | 74 B | 110 B | `+36 B` | 214 | 254 | **`+40 WU`** |
| `sh(wpkh(K))` *(vs `Plan::satisfy`)* | 23 B | 24 B | `+1 B` | 108 B | 108 B | `0 B` | 200 | 204 | **`+4 WU`** |

### General undercount formulas
- **`sh(wpkh(K))`:** Constant **`4 WU`** (`scriptsig_size()` returns `23` at `L251`, missing `OP_PUSHBYTES_22`; `unsigned_script_sig()` at `src/descriptor/sh.rs:335-340` produces a `23 B` `ScriptBuf` = `24 B` with its `1 B` CompactSize prefix).
- **`wsh(ms)`:** **`varint_len(L_ws) + L_ws` WU** (plus `+2 WU` if witness item count crosses `252 -> 253`). At `L_ws = 300 B`, the undercount is **`303 WU`**; at a 3,600-byte standard witness script, **`3,603 WU`**.
- **`sh(wsh(ms))`:** **`4 + varint_len(L_ws) + L_ws` WU** (`35` vs `36 B` `scriptSig` for omitted `OP_PUSHBYTES_34`, plus omitted `witness_script`). At `L_ws = 300 B`, **`307 WU`**.
- **`sh(ms)`:** `Sh::plan_satisfaction` (`src/descriptor/sh.rs:416-417`) omits `redeem_script` from `self.template`, and `Plan::satisfy` (`src/plan.rs:284-298`) also omits pushing `redeem_script` (returning a `73 B` scriptSig / `74 B` serialized that fails P2SH consensus validation, unlike `Sh::get_satisfaction` at `src/descriptor/sh.rs:364`). Relative to a valid P2SH spend, `Plan::scriptsig_size()` undercounts by **`4 * (push_opcode_len(L_rs) + L_rs)` WU**, plus **`+8 WU`** whenever total `scriptSig` crosses `252 B` because `witness_size(self.template.as_ref())` (`src/util.rs:47`) encodes `varint_len(template.len())` instead of `varint_len(scriptsig_bytes)` (e.g., **`1,220 WU`** for a `300 B` redeem script).
