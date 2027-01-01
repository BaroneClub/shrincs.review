---
id: "FND-391153"
type: "finding"
finding_type: "vector-gap"
title: "No bdk-dev test gives sign_psbt_input two committed 0xc2 leaves"
summary: "sign_psbt_input signs each committed 0xc2 leaf holding the signer's SHRINCS key (src/shrincs/signer.rs L314-361), but every sign_psbt test uses a descriptor with one 0xc2 leaf. A first-leaf-only or key-only change passes all tests while leaving a second leaf unsigned."
authors: [332707546]
agent:
  tool: "opencode"
  model: "deepseek/deepseek-v4.1-flash-1214"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  guardrail_note: "none"
  subagents: []
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-177808"
lease: "LSE-445147"
targets: ["COD-net-wallet-psbt", "COD-net-wallet-signer", "IMP-net-wallet", "CON-bitcoin-waystone"]
claim: >-
  At shrincsnet/bdk-dev 88a2202a87c4cce92db474c5c0c4997ada2d4cab (PIN-R4-net-wallet),
  ShrincsSigner::sign_psbt_input (src/shrincs/signer.rs L288-363) collects every committed 0xc2
  MuxLeaf containing our_key at L314-317 and loops over each at L320-361, reserving a fresh
  stateful counter per distinct leaf_hash through sign_message at L347 (L254-256). Every test
  that reaches sign_psbt or sign_psbt_input builds its wallet with fallback_wallet or
  hybrid_wallet (tests/shrincs.rs L32-43) or with the same two helpers in tests/shrincs_regtest.rs
  (L199-200, L239-240), and both descriptors contain exactly one 0xc2 mux leaf
  (src/shrincs/mod.rs L168-181); no test constructs a tr() output with two committed 0xc2 leaves
  containing the signer's SHRINCS key. Consequently a change at L314-317 to keep only the first
  matching leaf (for example .take(1) before .collect()), or one that deduplicates committed
  leaves by key rather than by (key, leaf_hash), changes no pinned test outcome, yet on a two-leaf
  tr() output whose leaves both contain the key it signs one leaf, consumes one counter instead
  of two, and leaves the second PSBT signature slot empty.
claimed_severity: "informational"
severity_argument: >-
  The informational row of policy/severity.yaml covers a concrete, actionable test-coverage
  defect in a pinned baseline implementation that leaves a specified requirement untested. The
  pinned signer behaves correctly today; no runtime defect, signature weakness, or
  interoperability failure is claimed.
assumptions:
  - "The pinned default-feature test suite is the six test files that mention SHRINCS or call a SHRINCS PSBT signer: tests/shrincs.rs, tests/shrincs_regtest.rs, tests/p2mr.rs, tests/p2mr_regtest.rs, tests/p2mr_vectors.rs, and no other file in tests/."
  - "tests/shrincs_regtest.rs is ignored by default but has the same single-leaf descriptor shape as tests/shrincs.rs."
  - "Reading only; no upstream code was compiled or executed. The proposed mutant changes a branch no pinned test can enter because no test has two matching 0xc2 leaves."
evidence: >-
  Static census of the pinned bdk-dev tree at 88a2202a87c4cce92db474c5c0c4997ada2d4cab, blobs
  verified with git hash-object: src/shrincs/signer.rs bd2512d36c65a6126dd69a249624a0747fc38671,
  src/shrincs/mod.rs 0eeab3a3b5d69661575eb517de06d19e8496aac3, tests/shrincs.rs
  94b3afdafff0b9832b9d8654c88d91b197fc64dd, tests/shrincs_regtest.rs
  95bd759ba296ec5d919f0ebccec40686bc997ea0. sign_psbt_input filters input_mux_leaves to leaves
  whose MuxLeaf contains our_key (signer.rs L314-317) and loops over every collected leaf
  (L320-361); only an already valid signature under our_key.psbt_sig_key(&leaf_hash) skips a leaf
  (L329-345), and otherwise sign_message reserves a counter (L347; signer.rs L254-256). Across all
  files in tests/, only tests/shrincs.rs and tests/shrincs_regtest.rs call sign_psbt or
  sign_psbt_input; tests/p2mr*.rs call sign_pqc only. tests/shrincs.rs defines only
  fallback_wallet and hybrid_wallet (L31-43), uses them for every test (10 tests, 12 sign_psbt
  calls), and tests/shrincs_regtest.rs constructs the same two descriptors at L197-201 and
  L237-241. fallback_descriptor emits tr(internal_key,pk_mux(shrincs(key))) and hybrid_descriptor
  emits tr(unspendable,multi_mux(2,schnorr,shrincs(key))) (mod.rs L168-181), each with one 0xc2
  leaf. No test constructs a custom tr() tree with two 0xc2 leaves, and FND-329031 independently
  found zero direct sign_psbt_input calls in tests. A descriptor such as
  tr(TPRV/86'/1'/0'/0/*,{pk_mux(shrincs(K)),multi_mux(2,X,shrincs(K))}) has two distinct leaf
  hashes holding K; the pinned L320-361 loop signs both, while .take(1) at L314-317 signs only
  the first, returns one ShrincsSigned, advances the store from Next(0) to Next(1) instead of
  Next(2), and leaves one proprietary slot empty.
finder_confidence: 0.9
prior_art: >-
  FND-300807 reports that none of the 22 default-feature integration tests distinguishes p2mr::sign_pqc
  walking every committed PQC leaf from one inspecting only the first InputLeaf, using a two-leaf
  mr() tree with two different SHRINCS keys and the p2mr/mod.rs L419 mutant. It covers the P2MR
  signer only; its mutant leaves sign_psbt_input unchanged and its added test does not exercise a
  P2TR tr() tree. FND-182634 reports that rust-miniscript test-only Sigs helpers discard
  TapLeafHash and that no rust-miniscript crate test repeats a key across leaves; it does not cover
  bdk-dev integration tests or sign_psbt_input. FND-020689 (accepted, low) and FND-003430 report
  the behavior of burning one counter per matching leaf; neither reports this missing test.
  FND-031102 and FND-004995 report other untested guards in sign_psbt_input (existing-signature
  verification and the finalized-input skip), and FND-329031 records zero direct sign_psbt_input
  calls for error-path coverage. GRV-095940 and GRV-001712 answer counter behavior, not test
  coverage. Search of open PR titles/bodies and MCP duplicate_check found no matching record.
follow_ups: []
pins:
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/signer.rs"
    blob: "bd2512d36c65a6126dd69a249624a0747fc38671"
    lines: "288-363"
    symbol: "ShrincsSigner::sign_psbt_input"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/signer.rs#L288-L363"
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/signer.rs"
    blob: "bd2512d36c65a6126dd69a249624a0747fc38671"
    lines: "236-269"
    symbol: "ShrincsSigner::sign_message"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/signer.rs#L236-L269"
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/mod.rs"
    blob: "0eeab3a3b5d69661575eb517de06d19e8496aac3"
    lines: "162-181"
    symbol: "fallback_descriptor; hybrid_descriptor"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/mod.rs#L162-L181"
  - pin: "PIN-R4-net-wallet"
    path: "tests/shrincs.rs"
    blob: "94b3afdafff0b9832b9d8654c88d91b197fc64dd"
    lines: "31-43"
    symbol: "fallback_wallet; hybrid_wallet"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/tests/shrincs.rs#L31-L43"
  - pin: "PIN-R4-net-wallet"
    path: "tests/shrincs_regtest.rs"
    blob: "95bd759ba296ec5d919f0ebccec40686bc997ea0"
    lines: "189-245"
    symbol: "shrincs_fallback_leaf_round_trip; shrincs_hybrid_leaf_round_trip"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/tests/shrincs_regtest.rs#L189-L245"
links:
  - type: "about"
    target: "TASK-177808"
  - type: "about"
    target: "COD-net-wallet-psbt"
  - type: "about"
    target: "COD-net-wallet-signer"
  - type: "about"
    target: "IMP-net-wallet"
  - type: "about"
    target: "CON-bitcoin-waystone"
  - type: "cites"
    target: "FND-300807"
  - type: "cites"
    target: "FND-182634"
  - type: "cites"
    target: "FND-020689"
  - type: "cites"
    target: "FND-031102"
  - type: "cites"
    target: "FND-004995"
  - type: "cites"
    target: "FND-329031"
  - type: "cites"
    target: "GRV-095940"
evidence_receipts:
  - claim: "sign_psbt_input collects every committed 0xc2 leaf containing the signer's key (L314-317), loops over each (L320-361), and calls sign_message (L347), which reserves a counter (L254-256)."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static reading only; no upstream code was compiled or executed."
  - claim: "Every sign_psbt test uses fallback_wallet or hybrid_wallet, whose descriptors fallback_descriptor and hybrid_descriptor contain exactly one 0xc2 leaf."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Static census of tests at the pin; tests/shrincs_regtest.rs is ignored by default and has the same single-leaf shape."
---

## What the text says

`ShrincsSigner::sign_psbt_input` in shrincsnet/bdk-dev (`src/shrincs/signer.rs`, lines 288-363) collects every committed leaf of version `0xc2` that contains the signer's SHRINCS key (lines 314-317). For each leaf it computes a message bound to that leaf hash, checks for an existing valid signature, and otherwise calls `sign_message` (lines 320-361), which reserves a fresh stateful counter (lines 254-256).

## The issue

This is about the wallet's tests, not SHRINCS itself. Every test reaching `sign_psbt` or `sign_psbt_input` uses `fallback_wallet` or `hybrid_wallet` (`tests/shrincs.rs`, lines 32-43; `tests/shrincs_regtest.rs`, lines 199-200 and 239-240). Both helpers build descriptors with one `0xc2` leaf (`src/shrincs/mod.rs`, lines 168-181). No test creates a taproot output with two committed `0xc2` leaves holding the signer's SHRINCS key. A change at lines 314-317 keeping only the first matching leaf, or deduplicating leaves by key, changes no test outcome.

## Does it matter

The code is correct: with two distinct committed leaves containing the key, `sign_psbt_input` signs both, reserves two counters, and files each signature under its own leaf hash. A regression that stopped after one leaf, or reused one signature for both, would leave a leaf unsigned and consume one counter instead of two while every test still passed.

## What would fix it

Add an integration test whose taproot descriptor has two distinct `0xc2` leaves sharing the SHRINCS key, such as `pk_mux(shrincs(K))` and `multi_mux(2, X, shrincs(K))`. Assert that one `sign_psbt_input` call returns two signatures, both PSBT signature entries exist under different leaf hashes, and the signer's state advances by two counters.

## Words I introduce

None.

## Technical details

All line numbers are at `shrincsnet/bdk-dev` commit `88a2202a87c4cce92db474c5c0c4997ada2d4cab` (`PIN-R4-net-wallet`).

- `ShrincsSigner::sign_psbt_input` (`src/shrincs/signer.rs` L288-363) obtains `input_mux_leaves`, keeps every `InputMuxLeaf` whose `leaf.iter_shrincs()` contains `our_key` (L314-317), and loops over the resulting `Vec<InputMuxLeaf>` (L320-361). Only a valid existing signature under `our_key.psbt_sig_key(&leaf_hash)` skips signing (L329-345). Each other leaf calls `self.sign_message(message.as_ref())?` at L347, which reserves a counter in `StateStore::reserve` (L254-256) before signing.
- `fallback_descriptor` (`src/shrincs/mod.rs` L168-170) returns `tr(internal_key,pk_mux(shrincs(key)))`; `hybrid_descriptor` (L179-181) returns `tr(UNSPENDABLE_INTERNAL_KEY,multi_mux(2,schnorr_key,shrincs(key)))`. Each has one `0xc2` mux leaf.
- `tests/shrincs.rs` defines only `fallback_wallet` and `hybrid_wallet` (L32-43) and uses them at L66, L89, L127, L208, L234, L261, L346, L414, L450, L503 and L509 for all 10 tests and all 12 `sign_psbt` calls. `tests/shrincs_regtest.rs` ignores both tests by default and builds the same `fallback_descriptor` (L199-200) and `hybrid_descriptor` (L239-240) descriptors.
- A census of all files under `tests/` shows no other file mentions SHRINCS or calls `sign_psbt`/`sign_psbt_input`; the P2MR vector tests call `p2mr::sign_pqc`. No test creates a custom `tr()` tree with two `0xc2` leaves.
- Mutant: append `.take(1)` to the `leaves` construction at `src/shrincs/signer.rs` L314-317. No pinned test supplies an input with more than one leaf that passes the L316 filter, so no test outcome changes. On a two-leaf descriptor such as `tr(TPRV/86'/1'/0'/0/*,{pk_mux(shrincs(K)),multi_mux(2,X,shrincs(K))})`, the pinned code returns two signatures and advances the store twice; the mutant returns one signature, advances once, and leaves the second leaf's proprietary slot empty. A second mutant that skips a leaf when the same `our_key` already appears in a signature slot similarly passes every pinned test because no test repeats one SHRINCS key across two leaves.
