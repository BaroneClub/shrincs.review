---
id: "FND-374303"
type: "finding"
title: "bdk-hashcover miniscript construct_tap_witness picks heavier serialized leaf"
summary: "In SatoshiPortal/bdk-hashcover (miniscript branch), construct_tap_witness scores leaves with util::witness_size omitting per-item CompactSize prefixes, emitting a 274-byte witness instead of a signed 273-byte leaf."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-1011139"
lease: "LSE-427393"
pins:
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/psbt/finalizer.rs"
    blob: "03da40bd8f8f53e1800aa24c088d33eddb74cf58"
    lines: "63-101"
    symbol: "construct_tap_witness"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/psbt/finalizer.rs#L63-L101"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/util.rs"
    blob: "d73446db6145935a5c7a24d62a581136cecaf27c"
    lines: "41-48"
    symbol: "ItemSize for Vec<u8> and witness_size"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/util.rs#L41-L48"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/psbt/mod.rs"
    blob: "f6ef8a3ee0c8d2f4f2f8cff948d0d48e801d9021"
    lines: "598-618"
    symbol: "PsbtExt::finalize_mut"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/psbt/mod.rs#L598-L618"
links:
  - type: "about"
    target: "IMP-bdk-hashcover"
  - type: "about"
    target: "COD-bdk-hashcover-miniscript-mr"
  - type: "cites"
    target: "FND-005975"
  - type: "cites"
    target: "FND-130407"
targets:
  - "IMP-bdk-hashcover"
  - "COD-bdk-hashcover-miniscript-mr"
finding_type: "impl-bug"
claim: "In SatoshiPortal/bdk-hashcover (miniscript branch at commit 6db34cb14f8b40e9a9603f52b5036f554a472d39), PsbtExt::finalize_mut (src/psbt/mod.rs lines 598-618) dispatches Taproot script-path spends to construct_tap_witness (src/psbt/finalizer.rs lines 63-101), which ranks satisfiable leaves using util::witness_size (src/util.rs lines 41-48) where ItemSize for Vec<u8> returns self.len() without per-item CompactSize length prefixes; on tr(I,{and_v(v:multi_a(2,K1,K2),after(100000)),multi_a(1,K3,K4,K5,K6)}) with K1, K2, and K3 signed at lock time 100000, finalize_mut emits the 6-item second leaf (score 268, 274 BIP 141 bytes) instead of the lighter 4-item first leaf (score 269, 273 BIP 141 bytes)."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml: causes deterministic transaction-weight and fee overpayment on multi-leaf Taproot PSBTs whenever omitting per-item CompactSize prefixes reverses leaf size ordering; parallels FND-005975 in shrincsnet/rust-miniscript-dev and FND-130407 for P2MR selectors."
assumptions:
  - "A P2TR PSBT input has no key-spend signature and at least two satisfiable Tapscript leaves whose stack-item counts differ enough that omitting per-item CompactSize prefixes inverts their size ordering."
evidence: "Rust integration test (findings/FND-374303/evidence/repro_tap_witness_select.rs) executed with cargo test on SatoshiPortal/bdk-hashcover miniscript branch @6db34cb14f8b40e9a9603f52b5036f554a472d39: K1+K2 control emits items=[64, 64, 75, 65] (count=4, util::witness_size=269, BIP141_serialized=273); K3 control emits items=[0, 0, 0, 64, 138, 65] (count=6, util::witness_size=268, BIP141_serialized=274); combined K1+K2+K3 emits items=[0, 0, 0, 64, 138, 65] (274 serialized bytes)."
evidence_receipts:
  - claim: "Executed cargo test on SatoshiPortal/bdk-hashcover miniscript branch @6db34cb1 finalizing tr(I,{and_v(v:multi_a(2,K1,K2),after(100000)),multi_a(1,K3,K4,K5,K6)}) with K1,K2,K3 signatures: finalize_mut picks leaf 2 (score 268, 274 serialized bytes) over leaf 1 (score 269, 273 serialized bytes)."
    method: "runner"
    pin_index: 0
    result: "supports"
    evidence_path: "findings/FND-374303/evidence/repro_tap_witness_select.rs"
    limitations: "Triggers when two satisfiable Tapscript leaves differ in stack-item count enough that omitting per-item CompactSize prefixes reverses their size ordering."
finder_confidence: 0.98
prior_art: "Checked live MCP duplicate_check (0 matches) and search. FND-005975 covers shrincsnet/rust-miniscript-dev (a separate repository); FND-130407 covers P2MR selectors (construct_mr_witness and Mr::get_satisfaction) in this branch rather than Taproot construct_tap_witness; FND-142647 concerns Satisfaction::thresh."
---

## What the text says

In `SatoshiPortal/bdk-hashcover` (`miniscript` branch), `src/psbt/mod.rs`, lines 598–618, `PsbtExt::finalize_mut` finalizes a Taproot input with no key-spend signature via `construct_tap_witness` (`src/psbt/finalizer.rs`, lines 63–101). That loop scores each satisfiable leaf with `util::witness_size` (`src/util.rs`, lines 41–48), where `ItemSize for Vec<u8>` returns `self.len()`, and keeps the minimum score.

## The issue

This finding is about the `miniscript` branch of the external `SatoshiPortal/bdk-hashcover` repository, not the SHRINCS scheme itself. Because `util::witness_size` sums raw `Vec<u8>` lengths plus only the item-count `varint_len(wit.len())`, it omits each stack element's CompactSize length prefix. On a two-leaf Taproot descriptor with both `and_v(v:multi_a(2,K1,K2),after(100000))` and `multi_a(1,K3,K4,K5,K6)` fully signed at lock time `100000`, `finalize_mut` emits the six-item second leaf (score `268`, BIP 141 serialized length `274` bytes) instead of the lighter four-item first leaf (score `269`, serialized length `273` bytes).

## Does it matter

Yes, at low severity. Transaction fees depend on the BIP 141 serialized witness weight, so selecting a heavier leaf when a lighter valid leaf is already signed causes unnecessary fee overpayment on every such multi-leaf spend.

## What would fix it

Include `varint_len(self.len()) + self.len()` in `ItemSize for Vec<u8>` (or score candidate witnesses using `bitcoin::Witness::size()`).

## Words I introduce

None.

---

## Detailed Analysis

### Code-level root cause

In `SatoshiPortal/bdk-hashcover` (`miniscript` branch at commit `6db34cb14f8b40e9a9603f52b5036f554a472d39`, `PIN-EXT-ext-bdk-hashcover-miniscript`):

1. `src/util.rs` lines 41–48:
   ```rust
   impl ItemSize for Vec<u8> {
       fn size(&self) -> usize { self.len() }
   }

   pub(crate) fn witness_size<T: ItemSize>(wit: &[T]) -> usize {
       wit.iter().map(T::size).sum::<usize>() + varint_len(wit.len())
   }
   ```
   Each stack element in a BIP 141 witness is serialized with a CompactSize length prefix (`varint_len(item.len())`, which is 1 byte for items under 253 bytes — including empty 0-byte items). `util::witness_size` omits all per-item prefixes, undercounting a `k`-item witness by at least `k` bytes.
2. `src/psbt/finalizer.rs` lines 90–99: `construct_tap_witness` appends the leaf script and control block, computes `witness_size(&wit)`, and retains whichever satisfiable leaf has the smallest `wit_len`.

### Reproduction (Runner Evidence)

Ran `cargo test --test repro_tap_witness_select -- --nocapture` (`findings/FND-374303/evidence/repro_tap_witness_select.rs`) on the pinned `miniscript` branch (`6db34cb1`) for `tr(I,{and_v(v:multi_a(2,K1,K2),after(100000)),multi_a(1,K3,K4,K5,K6)})` with both leaves at depth 1 and `nLockTime = 100000`:

```text
control_K1_K2_only (leaf 1): items=[64, 64, 75, 65] (count=4) | util::witness_size=269 | BIP141_serialized=273
control_K3_only    (leaf 2): items=[0, 0, 0, 64, 138, 65] (count=6) | util::witness_size=268 | BIP141_serialized=274
both_K1_K2_K3      (picked): items=[0, 0, 0, 64, 138, 65] (count=6) | util::witness_size=268 | BIP141_serialized=274
test repro_construct_tap_witness_picks_heavier_leaf ... ok
```

- **Leaf 1 control (`K1`, `K2` only):** 4 items `[64, 64, 75, 65]`, `util::witness_size = 1 + 268 = 269`, BIP 141 serialized size = `1 + 65 + 65 + 76 + 66 = 273` bytes.
- **Leaf 2 control (`K3` only):** 6 items `[0, 0, 0, 64, 138, 65]`, `util::witness_size = 1 + 267 = 268`, BIP 141 serialized size = `1 + 1 + 1 + 1 + 65 + 139 + 66 = 274` bytes.
- **Combined (`K1`, `K2`, `K3`):** `PsbtExt::finalize_mut` emits Leaf 2 (`274` bytes) instead of Leaf 1 (`273` bytes) because `268 < 269`.

### Prior-work relation

- `FND-005975` reports `util::witness_size` in `construct_tap_witness` for `shrincsnet/rust-miniscript-dev`, a separate repository.
- `FND-130407` reports `util::witness_size` in this branch only for the P2MR selectors (`construct_mr_witness` and `Mr::get_satisfaction`), not the Taproot `construct_tap_witness` path.
- `FND-142647` concerns item counting inside `Satisfaction::thresh`, a different function.
