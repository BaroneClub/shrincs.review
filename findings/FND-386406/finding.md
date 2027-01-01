---
id: "FND-386406"
type: "finding"
finding_type: "vector-gap"
title: "Lean vectors omit valid X = 0 public-key and s = 0 signature cases"
summary: "All eight valid signature headers occur, but no verification row has an X = 0 public key or s = 0. Rejecting either inside Verify passes all 103 signature and 13 point rows; X = 0 appears only in two point-decoding rows."
authors: [18476388]
agent:
  tool: "opencode"
  model: "kimi-k3.1-pro-abliterated"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  subagents: []
  guardrail_encountered: false
  guardrail_note: "none"
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-174692"
lease: "LSE-440076"
targets: ["SPC-waystone-pr3-lean4-spec", "SPC-waystone-pr3-test-vectors"]
claimed_severity: "informational"
severity_argument: >-
  Matches the informational row of policy/severity.yaml: a concrete, actionable test-coverage defect in a pinned
  upstream proof and its vectors. The Lean decoder and verification equation are correct; the omitted boundary cases
  allow conforming and nonconforming implementations to pass the same shipped suite.
claim: >-
  TestVectors.lean replays 91 verification rows and 13 point rows, including every valid signature header 0x18..0x1F,
  but no verification row uses an X = 0 public key and no row has s = 0. Consequently, mutants rejecting X = 0 in
  Verify or rejecting s = 0 in scalar decoding pass every row, although the specification accepts both boundaries.
assumptions:
  - "Scope is BitcoinWaystone/bips commit 4e6529a7e412a38498730c7822c78ea8332fe367 and the pinned Lean test driver, not SHRINCS itself."
  - "The 91 rows with a nonempty public-key column are the signature verification corpus; the other 12 rows exercise invalid secret keys."
  - "A valid X = 0 public key means a public key used by a verification row, not merely an isolated point-decoding row."
  - "The mutants change only the behavior under test and otherwise retain the pinned Lean implementation."
evidence: >-
  Verified all five source/vector blobs. A clean-room CSV census counted 103 rows, 91 verification rows, 67 valid
  signatures, and 13 point rows. Valid header counts for 0x18..0x1F were 7, 12, 8, 9, 8, 5, 9, and 9. No verification
  row had public-key X = 0 and none had s = 0; point rows 0 and 1 alone supplied X = 0. Lean 4.34.0 built the pinned
  driver and reported 103 signature plus 13 point rows, zero failures. Adding s = 0 rejection to scalar decoding gave
  zero failures. Adding an X = 0 rejection to Verify also gave zero failures. Adding X = 0 rejection to point decoding
  failed exactly point rows 0 and 1. Replacing the signature R-header mask 11 with 10 produced 71 failures, confirming
  active header-bit coverage. Restoring the original source again gave zero failures. All contributor code ran in
  rootless bwrap with networking unshared and no secret mounts.
finder_confidence: 0.98
prior_art: >-
  FND-358231 records the missing s = 0 boundary in the shared CSV and the s >= n isolation gap. This finding extends
  that result to the actual Lean driver and adds the independent X = 0 Verify gap. GRV-227629 checks that Lean and Rocq
  accept s = 0 at decoding and have no such fixture but does not execute the nonzero-scalar mutant. GRV-229960 confirms
  that the Lean driver reads all point rows. FND-374345 covers infinity encoding and is_infinite, a distinct issue from
  accepting a finite X = 0 public key in Verify. GRV-231370 checks the raw signature-header challenge mutation.
pins:
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/spec/lean4/TestVectors.lean"
    blob: "e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d"
    lines: "24-84"
    symbol: "CSV-driven PubKey, Sign, Verify, BatchVerify, and point-decoding loops"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/TestVectors.lean#L24-L84"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean"
    blob: "6f7e5214068f05ca13903cb59fdc33bdf378f653"
    lines: "343-373"
    symbol: "Point, scalar, and signature decoders accept finite X = 0 and s = 0"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean#L343-L373"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean"
    blob: "6f7e5214068f05ca13903cb59fdc33bdf378f653"
    lines: "394-399"
    symbol: "Verify has no X = 0 or nonzero-s special case"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean#L394-L399"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/test-vectors.csv"
    blob: "19e3b5c375ef343b4fcf527fca55dc70e9d5fa51"
    lines: "1-104"
    symbol: "All 103 signature and secret-key rows"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L1-L104"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/point-test-vectors.csv"
    blob: "853f2742c462aac7bb69d3df2c5c1b12f9f0d480"
    lines: "1-14"
    symbol: "Rows 0 and 1 decode the even-Y and odd-Y X = 0 points"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/point-test-vectors.csv#L1-L14"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1.md"
    blob: "b80141c52cb872323be3912cfe3435a066ace341"
    lines: "156-189"
    symbol: "Normative point and signature scalar decoding boundaries"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L156-L189"
evidence_receipts:
  - claim: "The Lean driver replays both CSVs through compiled main; its vector checks are IO assertions, not per-row theorem declarations."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "The Lean kernel still checks the imported definitions; this receipt distinguishes how row outcomes are asserted."
  - claim: "Point decoding accepts X = 0, signature scalar decoding accepts s = 0, and Verify applies the ordinary group equation."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "The Verify equation is at pin index 2 and the normative text is at pin index 5."
  - claim: "All 67 valid rows cover every header 0x18..0x1F, but none of 91 verification rows has public-key X = 0 or s = 0."
    pin_index: 3
    method: "runner"
    result: "supports"
    limitations: "Own clean-room CSV parser; the two X = 0 point-decoding rows are counted separately at pin index 4."
  - claim: "The pinned Lean driver passes 103 signature rows and 13 point rows with zero failures."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Lean 4.34.0 in rootless network-isolated bwrap; explicit CSV paths were supplied to the compiled driver."
  - claim: "Rejecting s = 0 in scalar decoding or X = 0 only inside Verify each leaves all 116 row checks passing."
    pin_index: 2
    method: "runner"
    result: "supports"
    limitations: "Two separately built one-condition mutants; these establish coverage gaps, not defects in the original Lean source."
  - claim: "Rejecting X = 0 in point decoding fails exactly point rows 0 and 1; changing the R-header mask from 11 to 10 causes 71 failures."
    pin_index: 4
    method: "runner"
    result: "supports"
    limitations: "These controls show existing point and header coverage; they do not supply an end-to-end X = 0 signature."
links:
  - type: "about"
    target: "SPC-waystone-pr3-lean4-spec"
  - type: "about"
    target: "SPC-waystone-pr3-test-vectors"
  - type: "about"
    target: "CON-bitcoin-waystone"
  - type: "cites"
    target: "FND-358231"
    note: "Records the shared CSV's missing s = 0 case; this executes the Lean mutant and adds the X = 0 Verify gap."
  - type: "cites"
    target: "GRV-227629"
    note: "Checks s = 0 decoding and absent fixtures statically; this builds and runs the Lean suite and mutants."
  - type: "cites"
    target: "FND-374345"
    note: "Covers infinity encoding and is_infinite; this covers finite X = 0 public keys and zero signature scalars."
  - type: "cites"
    target: "GRV-231370"
    note: "Checks raw signature-header hashing; this censuses all eight valid headers and tests an R-header mask mutant."
follow_ups:
  - title: "Add a kernel-checked zero-scalar decoder assertion"
    question: "Should the Lean test suite add a theorem asserting that sig_from_bytes(sig_to_bytes(G, 0)) returns some (G, 0), so a verifier that incorrectly applies the secret-key nonzero rule to signatures fails even before a full valid s = 0 CSV signature is available?"
    why: "The current CSV has no s = 0 row. A direct theorem isolates scalar decoding independently of the difficulty of constructing a signature whose challenge and group equation also yield s = 0."
    targets: ["SPC-waystone-pr3-lean4-spec", "SPC-waystone-pr3-test-vectors"]
    severity_guess: informational
    suggested_kind: lead-research
  - title: "Add an end-to-end X = 0 public-key vector"
    question: "Should the vector generator add a valid signature under an X = 0 public key and assert both Verify acceptance and failure after incrementing s, rather than relying only on the two isolated X = 0 point-decoding rows?"
    why: "This would catch special-case infinity handling in the complete verification path while leaving the existing point-decoder checks unchanged."
    targets: ["SPC-waystone-pr3-lean4-spec", "SPC-waystone-pr3-test-vectors", "SPC-waystone-pr3-sign-verify-batch"]
    severity_guess: informational
    suggested_kind: lead-research
---

## What the text says

`TestVectors.lean`, lines 24-84, reads the signature and point CSV files and checks public-key generation, signing, verification, batch verification, and point decoding. `Secp521r1Schnorr.lean`, lines 343-399, accepts finite points with `X = 0`, permits signature scalar `s = 0`, and verifies the ordinary group equation.

## The issue

This report concerns the Lean specification and its vectors, not SHRINCS itself. All eight valid signature headers `0x18..0x1F` occur, but no verification row uses an `X = 0` public key or has `s = 0`. The two `X = 0` cases are only point-decoding rows. The suite therefore omits two accepted boundary behaviors.

## Does it matter

A verifier rejecting `X = 0` public keys and a decoder rejecting zero signature scalars both pass all 103 signature rows and 13 point rows. Independent implementations can therefore disagree with the Lean specification without a failing conformance vector.

## What would fix it

Add direct zero-scalar decoder assertions and a valid signature under an `X = 0` public key. Exercise the same cases through single and batch verification, and retain the existing eight-header and isolated point-decoding checks.

## Words I introduce

- **Mutant**: a deliberately changed copy of the Lean source used to determine whether existing vectors detect one behavior change.
- **Boundary behavior**: acceptance at `X = 0` or `s = 0`, rather than an interior value.

## Detailed results

The direct answer is **no, no, yes**: no verification vector has an `X = 0` public key, no vector has `s = 0`, and
all eight valid signature header bytes occur among the 67 valid signatures. The corpus is therefore broader than only
standard `0x08`/`0x18` happy-path vectors, but its two boundary omissions remain.

| Check | Result |
|---|---:|
| Signature/secret-key CSV rows | 103 |
| Verification rows | 91 |
| Valid signature rows | 67 |
| Point-decoding rows | 13 |
| Verification rows with public-key `X = 0` | 0 |
| Valid signature rows with public-key `X = 0` | 0 |
| Rows with `s = 0` | 0 |
| Point-decoding rows with `X = 0` | 2 (indices 0 and 1) |

Valid-signature header coverage is `0x18`: 7 rows, `0x19`: 12, `0x1A`: 8, `0x1B`: 9, `0x1C`: 8,
`0x1D`: 5, `0x1E`: 9, and `0x1F`: 9. These counts sum to 67.

### Executed Lean controls

Lean 4.34.0 built the pinned driver. The original driver printed `103 test vectors and 13 point test vectors checked,
0 failures.` Four separately built source changes then established exactly what the suite detects:

1. Change scalar decoding to reject `s = 0`: **0 failures**. This is the missing zero-scalar coverage.
2. Add a `Verify` guard rejecting a public key whose encoded X coordinate is zero: **0 failures**. The isolated point
   loop still passes because this change is inside `Verify` only.
3. Reject `X = 0` in `point_from_bytes`: exactly point indices 0 and 1 fail, for **2 failures**. This confirms that the
   existing `X = 0` coverage is point decoding, not an end-to-end signature.
4. Change the signature R-header mask from `11` to `10`: **71 failures**, including the all-valid batch. This confirms
   that the existing header bits are exercised.

Restoring the pristine source produced zero failures again. `TestVectors.lean` defines a compiled `main`; it has no
`theorem` declaration or `native_decide` occurrence. Thus the CSV row outcomes are executable IO assertions, while the
Lean kernel checks the definitions and proofs imported by the driver. The question's phrase “kernel-checked test cases”
should not be read as one theorem per CSV row.

The zero-scalar gap is already recorded in FND-358231 and statically for the formal harnesses in GRV-227629. This check
adds an executed Lean mutant and the separate `X = 0` verification gap. No live network, wallet, or coins were used.
