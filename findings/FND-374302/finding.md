---
id: "FND-374302"
type: "finding"
title: "bdk-hashcover P2mrSigned omits sighash_type so SIGHASH_NONE matches SIGHASH_ALL"
summary: "In SatoshiPortal/bdk-hashcover, P2mrSigned returned by sign_ecc, sign_ecc_xpriv, and sign_shrincs has no sighash_type field, making SIGHASH_NONE and SIGHASH_ALL results identical apart from input_index."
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
task: "TASK-1011135"
lease: "LSE-427334"
pins:
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/p2mr/mod.rs"
    blob: "c96086275f1d1e0e6af53d17aea50c12005951c6"
    lines: "248-262"
    symbol: "P2mrSigned"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/p2mr/mod.rs#L248-L262"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/p2mr/mod.rs"
    blob: "c96086275f1d1e0e6af53d17aea50c12005951c6"
    lines: "264-351"
    symbol: "sign_matching_keys and sign_ecc"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/p2mr/mod.rs#L264-L351"
links:
  - type: "about"
    target: "COD-bdk-hashcover-p2mr-sign"
  - type: "about"
    target: "IMP-bdk-hashcover"
  - type: "cites"
    target: "FND-162057"
  - type: "cites"
    target: "FND-050023"
targets:
  - "COD-bdk-hashcover-p2mr-sign"
  - "IMP-bdk-hashcover"
finding_type: "impl-bug"
claim: "In SatoshiPortal/bdk-hashcover at commit 30a15c6995f0318682f0fbda78baf60ad2d5305c, P2mrSigned (src/p2mr/mod.rs lines 248-262) returned by sign_ecc, sign_ecc_xpriv, and sign_shrincs has no sighash_type field and no impl blocks, while sign_matching_keys (lines 308-317) appends one byte for every non-Default sighash type; consequently, SIGHASH_ALL (0x01) and SIGHASH_NONE (0x02) produce identical P2mrSigned values apart from input_index, hiding uncommitted outputs from callers inspecting the return value, and the PSBT input's sighash_type field can be overwritten to ALL post-signing."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml: signing audit logs or approval prompts built from Vec<P2mrSigned> cannot distinguish SIGHASH_NONE/SINGLE/ANYONECANPAY signatures from SIGHASH_ALL, and post-signing PSBT mutation can mask psbt.inputs[i].sighash_type; matches FND-162057 in shrincsnet/bdk-dev."
assumptions:
  - "A caller relies on the Vec<P2mrSigned> returned by sign_ecc, sign_ecc_xpriv, or sign_shrincs (or on the mutable psbt.inputs[i].sighash_type field after signing) to audit or display what sighash scope was signed, without re-parsing raw signature bytes from psbt.inputs[i].proprietary."
evidence: "Rust integration test (findings/FND-374302/evidence/repro_p2mr_signed_sighash.rs) executed with cargo test against SatoshiPortal/bdk-hashcover@30a15c6995f0318682f0fbda78baf60ad2d5305c: sign_ecc on a two-input P2MR ECC spend with SIGHASH_ALL on input 0 and SIGHASH_NONE on input 1 prints signed[0].size=65 sig0_last=0x01 | signed[1].size=65 sig1_last=0x02 | equal_apart_from_input_index=true; post-signing mutation sets psbt.inputs[1].sighash_type=Some(PsbtSighashType { inner: 1 }) while stored_sig1_last=0x02; Default vs ALL control prints size=64 vs 65 (equal_apart_from_input_index=false)."
evidence_receipts:
  - claim: "Executed cargo test against SatoshiPortal/bdk-hashcover@30a15c69 showing sign_ecc returns equal P2mrSigned values (apart from input_index) for SIGHASH_ALL (0x01) and SIGHASH_NONE (0x02), while Default vs ALL differs in size (64 vs 65), and PSBT sighash_type can be overwritten to ALL post-signing."
    method: "runner"
    pin_index: 0
    result: "supports"
    evidence_path: "findings/FND-374302/evidence/repro_p2mr_signed_sighash.rs"
    limitations: "Applies to callers inspecting Vec<P2mrSigned> (or a post-signing mutable PSBT sighash_type field) without re-parsing the raw signature bytes stored in psbt.inputs[i].proprietary."
finder_confidence: 0.97
prior_art: "Checked live MCP duplicate_check (0 matches) and search. FND-162057 and GRV-112662 cover the separate shrincsnet/bdk-dev repository; FND-050023 covers a distinct defect in bdk-hashcover (honoring SIGHASH_NONE/SINGLE/ANYONECANPAY with no opt-in gate rather than omitting sighash_type from P2mrSigned)."
---

## What the text says

In `SatoshiPortal/bdk-hashcover`, `src/p2mr/mod.rs`, lines 248–262, `P2mrSigned` is defined with five fields (`input_index`, `leaf_hash`, `key`, `shrincs`, `size`), derives `Debug, Clone, Copy, PartialEq, Eq`, and has no `impl` blocks. In `sign_matching_keys` (lines 264–325), called by `sign_ecc`, `sign_ecc_xpriv`, and `sign_shrincs`, any non-`Default` sighash type appends one trailing byte to the signature before constructing `P2mrSigned`.

## The issue

This finding is about the external `SatoshiPortal/bdk-hashcover` wallet library, not the SHRINCS scheme itself. Because `P2mrSigned` omits `sighash_type`, every non-`Default` sighash type produces the same signature length (`size: 65` for ECC) and identical `P2mrSigned` fields apart from `input_index`. Signing a two-input P2MR spend with `SIGHASH_ALL` on input 0 and `SIGHASH_NONE` on input 1 returns two `P2mrSigned` values that compare equal under `PartialEq` once `input_index` is equated, hiding that input 1 left transaction outputs uncommitted.

## Does it matter

Yes, at low severity. An audit log, policy check, or approval prompt built from `Vec<P2mrSigned>` cannot distinguish a `SIGHASH_NONE`, `SIGHASH_SINGLE`, or `ANYONECANPAY` signature from `SIGHASH_ALL`. Falling back to `psbt.inputs[i].sighash_type` is also unreliable because that PSBT field can be overwritten to `SIGHASH_ALL` after signing while the stored signature still ends with `0x02`.

## What would fix it

Add `pub sighash_type: TapSighashType` to `P2mrSigned` and populate it from `sighash_type` in `sign_matching_keys`.

## Words I introduce

None.

---

## Detailed Analysis

### Struct and signing-path inspection

In `SatoshiPortal/bdk-hashcover` at commit `30a15c6995f0318682f0fbda78baf60ad2d5305c` (`PIN-EXT-ext-bdk-hashcover`), `src/p2mr/mod.rs` lines 248–262:

```rust
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct P2mrSigned {
    pub input_index: usize,
    pub leaf_hash: TapLeafHash,
    pub key: MrKey,
    pub shrincs: Option<SignatureKind>,
    pub size: usize,
}
```

There are no `impl P2mrSigned` blocks anywhere in `src/p2mr/mod.rs`. Inside `sign_matching_keys` (lines 279 and 308–317):

- `let sighash_type = psbt_sighash_type(psbt, input_index)?;`
- `if sighash_type != TapSighashType::Default { signature.push(sighash_type as u8); }`
- `P2mrSigned` records only `size: signature.len()` and discards `sighash_type`.

Thus every non-`Default` sighash type (`All` `0x01`, `None` `0x02`, `Single` `0x03`, and their `AnyoneCanPay` variants `0x81`/`0x82`/`0x83`) produces `size: 65` for ECC (and `STATELESS_SIGNATURE_SIZE + 1` or `STATEFUL_SIGNATURE_SIZE + 1` for SHRINCS), with zero fields or methods distinguishing them.

### Reproduction (Runner Evidence)

Ran `cargo test --test repro_p2mr_signed_sighash -- --nocapture` (`findings/FND-374302/evidence/repro_p2mr_signed_sighash.rs`) directly against the pinned `SatoshiPortal/bdk-hashcover@30a15c69` crate using `get_funded_wallet_single` and a two-input P2MR ECC spend:

```text
ALL_vs_NONE: signed[0].size=65 sig0_last=0x01 | signed[1].size=65 sig1_last=0x02 | equal_apart_from_input_index=true
POST_MUTATION: psbt.inputs[1].sighash_type=Some(PsbtSighashType { inner: 1 }) | stored_sig1_last=0x02
CONTROL_DEFAULT_vs_ALL: signed[0].size=64 | signed[1].size=65 | equal_apart_from_input_index=false
test repro_p2mr_signed_omits_sighash_type ... ok
```

1. **Primary case (`SIGHASH_ALL` vs `SIGHASH_NONE`):** Both `signed[0]` and `signed[1]` report `size=65`; equating `input_index` yields `signed[0] == s1_same_index` (`true`), even though the stored proprietary signatures end in `0x01` (`SIGHASH_ALL`) and `0x02` (`SIGHASH_NONE`).
2. **Post-signing PSBT mutation:** Setting `psbt.inputs[1].sighash_type = Some(TapSighashType::All.into())` after `sign_ecc` succeeds and re-reads as `Some(PsbtSighashType { inner: 1 })` while the stored signature still ends in `0x02`.
3. **Control (`SIGHASH_DEFAULT` vs `SIGHASH_ALL`):** `signed[0].size=64` vs `signed[1].size=65`, so `equal_apart_from_input_index=false`.

### Prior-work relation

- `FND-162057` and `GRV-112662` cover the separate `shrincsnet/bdk-dev` repository; `SatoshiPortal/bdk-hashcover` is a separate external repository and codebase.
- `FND-050023` reports a different defect in `bdk-hashcover`'s signers (honoring `SIGHASH_NONE`, `SINGLE`, and `ANYONECANPAY` without an opt-in gate), not the omission of `sighash_type` from the `P2mrSigned` return value.
