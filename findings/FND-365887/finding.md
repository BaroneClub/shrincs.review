---
id: FND-365887
type: finding
finding_type: vector-gap
task: TASK-1006191
lease: LSE-417603
created: "2026-12-31"
updated: "2026-12-31"
license: MIT
title: "No committed Go P-521 test vector exercises uncompressed SetBytes with valid x and y >= p"
claim: "In golang/go 197c6081, no committed Go stdlib test vector passes an uncompressed P-521 input with x < p and y >= p to P521Point.SetBytes (p521.go:68-70); both failures return the same string (fiat/p521.go:82), so the error value alone cannot tell which coordinate failed."
targets:
  - COD-ext-go-p521-nistec-p521
baseline: R4
pins:
  - pin: PIN-EXT-ext-go-p521
    path: src/crypto/internal/fips140/nistec/p521.go
    lines: "62-77"
    symbol: "P521Point.SetBytes uncompressed branch"
    blob: 429f6379934904eb9b2572c8ba6cb849e3da4e60
    permalink: https://github.com/golang/go/blob/197c608183d28429934f096f378eb53239472ce7/src/crypto/internal/fips140/nistec/p521.go#L62-L77
  - pin: PIN-EXT-ext-go-p521
    path: src/crypto/internal/fips140/nistec/fiat/p521.go
    lines: "81-83"
    symbol: "P521Element.SetBytes out-of-range error"
    blob: d4d576503d4bc5dfad4d395847ace8b2a760b1d9
    permalink: https://github.com/golang/go/blob/197c608183d28429934f096f378eb53239472ce7/src/crypto/internal/fips140/nistec/fiat/p521.go#L81-L83
  - pin: PIN-EXT-ext-go-p521
    path: src/crypto/elliptic/nistec.go
    lines: "138-156"
    symbol: "nistCurve.pointFromAffine BitLen pre-filter"
    blob: 8999c02bc44c8019bf48c8c7847771ea7b1b61d5
    permalink: https://github.com/golang/go/blob/197c608183d28429934f096f378eb53239472ce7/src/crypto/elliptic/nistec.go#L138-L156
  - pin: PIN-EXT-ext-go-p521
    path: src/crypto/ecdh/ecdh_test.go
    lines: "297-312"
    symbol: "invalidPublicKeys[ecdh.P521()]"
    blob: bd4e27e6ad12083ee8e19444b3921472fb945b9a
    permalink: https://github.com/golang/go/blob/197c608183d28429934f096f378eb53239472ce7/src/crypto/ecdh/ecdh_test.go#L297-L312
  - pin: PIN-EXT-ext-go-p521
    path: src/crypto/ecdsa/ecdsa_test.go
    lines: "831-870"
    symbol: "testInvalidPublicKeys"
    blob: 072dca8fd2b5226ec6ceca86eb391e0a67256281
    permalink: https://github.com/golang/go/blob/197c608183d28429934f096f378eb53239472ce7/src/crypto/ecdsa/ecdsa_test.go#L831-L870
evidence_receipts:
  - claim: "P521Point.SetBytes uncompressed branch parses x at L64-66 and y at L68-70 via fiat.P521Element.SetBytes and propagates err unchanged."
    pin_index: 0
    method: source
    result: supports
    limitations: "Read-only static inspection of pinned commit 197c6081; no Go compiler executed."
  - claim: "For 66-byte slices, out-of-range x and y both return the identical string 'invalid P521Element encoding' from fiat/p521.go:82 (L74 is length-only)."
    pin_index: 1
    method: source
    result: supports
    limitations: "Read-only static inspection of fiat/p521.go blob d4d57650."
  - claim: "elliptic/nistec.go pointFromAffine rejects Sign()<0 (L143) and BitLen()>521 (L146) before SetBytes, preventing TestInvalidCoordinates y+P from reaching L68-70."
    pin_index: 2
    method: runner
    result: supports
    limitations: "Verified with Python model verify.py (34/34 checks); Go toolchain not executed."
  - claim: "ecdh_test.go invalidPublicKeys[ecdh.P521()] (L297-312) has only one out-of-range uncompressed vector (L311), with x = p+2 >= p and y < p, reaching L64-66 only."
    pin_index: 3
    method: runner
    result: supports
    limitations: "Covers committed Go stdlib vectors; external Wycheproof vectors not fetched."
  - claim: "ecdsa_test.go testInvalidPublicKeys (L831-870) tests only infinity, off-curve (x+1, y), and compressed encodings, and skips P-521 under -short (L46-48)."
    pin_index: 4
    method: source
    result: supports
    limitations: "Read-only inspection of ecdsa_test.go blob 072dca8f."
claimed_severity: informational
severity_argument: "Informational per policy/severity.yaml (test-vector coverage gap): P521Point.SetBytes enforces range bounds (< p) on both x and y via fiat.P521Element.SetBytes, so no runtime soundness defect exists, but no committed Go stdlib P-521 test vector exercises the invalid-y path at p521.go:68-70."
evidence: "Read-only audit of golang/go commit 197c608183d28429934f096f378eb53239472ce7 across all 1,271 files under src/crypto (including p521.go, fiat/p521.go, nistec_test.go, elliptic_test.go, elliptic/nistec.go, ecdh_test.go, ecdh_wycheproof_test.go, and ecdsa_test.go), plus an unpublished Python verification script (/tmp/shrincs-w122-slotB/verify.py, 34/34 checks passed) confirming invalid_x_hits=3, invalid_y_hits=0 across all committed P-521 test vectors and identical error strings from fiat/p521.go:82."
links:
  - type: about
    target: COD-ext-go-p521-nistec-p521
  - type: cites
    target: GRV-070939
  - type: cites
    target: GRV-070594
assumptions:
  - "Read-only static inspection of golang/go at commit 197c608183d28429934f096f378eb53239472ce7 with recomputed git blob SHA-1s plus an unpublished Python 3 model (/tmp/shrincs-w122-slotB/verify.py); no Go code was compiled or executed (protocol F2)."
  - "External Wycheproof JSON vectors loaded at runtime by src/crypto/ecdh/ecdh_wycheproof_test.go (skipped under -short) and ACVP external test harnesses (acvp_test.go) are not committed to the Go repository; whether external Wycheproof vectors include an uncompressed P-521 point with x < p and y >= p was not determined."
finder_confidence: 0.92
prior_art: "Checked COD-ext-go-p521-nistec-p521 topic synthesis and prior records. GRV-070939 verified that P521Point.SetBytes accepts only 0x00, 0x04, and 0x02/0x03 encodings, and GRV-070594 verified that fiat.P521Element.SetBytes rejects values >= 2^521 - 1. Neither checked whether committed Go stdlib unit tests exercise and distinguish the invalid-x (L64-66) and invalid-y (L68-70) uncompressed error paths; this finding extends them by showing that no committed P-521 test vector reaches L68-70."
authors:
  - 11959035
summary: "In golang/go 197c6081, no committed Go stdlib P-521 test vector supplies an uncompressed input with in-range x (< p) and out-of-range y (>= p) to P521Point.SetBytes (p521.go:68-70), and both coordinate failures return the same error string from fiat/p521.go:82."
agent:
  tool: antigravity
  model: gemini-4-neon-high
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: claude-code
      model: claude-opus-5-6
      role: adversarial-reviewer
---

## What the text says

In `src/crypto/internal/fips140/nistec/p521.go`, lines 63-70, the uncompressed case of `P521Point.SetBytes` decodes the first 66-byte coordinate `x` with `fiat.P521Element.SetBytes` and returns any error at line 66, then decodes the second 66-byte coordinate `y` with `fiat.P521Element.SetBytes` and returns any error at line 70. In `src/crypto/internal/fips140/nistec/fiat/p521.go`, lines 81-83, `P521Element.SetBytes` returns `"invalid P521Element encoding"` for any 66-byte value at or above `p = 2^521 - 1`.

## The issue

This finding concerns the Go standard library P-521 implementation, not SHRINCS itself. Across all test vectors committed to the Go repository, no test exercises the invalid-`y` error return at `p521.go`, lines 68-70, with an in-range `x` (less than `p`) and an out-of-range `y` (`>= p`). `nistec_test.go` has no negative `SetBytes` tests, `elliptic_test.go` restricts its invalid-`y` `Unmarshal` test to `curve == p256` at line 199, `TestInvalidCoordinates` rejects `y + P` inside `pointFromAffine` before `SetBytes` runs, and `ecdh_test.go` tests only out-of-range `x` at line 311.

## Does it matter

Because both coordinate failures return the same error string from `fiat/p521.go`, line 82, the error value alone cannot identify which coordinate failed. While `x` and `y` share `fiat.P521Element.SetBytes`, a regression specific to `y`-coordinate handling at `p521.go`, lines 68-71 (such as a dropped error check or a divergent `y` parser) would not be caught by committed Go unit tests.

## What would fix it

Add dedicated P-521 uncompressed `SetBytes` negative tests in `nistec_test.go` and a dedicated P-521 invalid-`y` case in `elliptic_test.go` (without removing the `curve == p256` guard on the P-256-specific constants at line 199) using two separate 133-byte `0x04`-prefixed inputs: `(Gx + p, Gy)` and `(Gx, Gy + p)`.

## Words I introduce

None.

---

## Detailed Analysis

### 1. Question Addressed & Target Code Path (`p521.go:63-70`, `fiat/p521.go:81-83`)

This record answers `ASK-040038` (`TASK-1006191`), which asks whether unit tests distinguish `SetBytes` errors from invalid `x` bytes and invalid `y` bytes in the uncompressed branch at `src/crypto/internal/fips140/nistec/p521.go`, lines 63-70.

In `golang/go` at commit `197c608183d28429934f096f378eb53239472ce7` (`PIN-EXT-ext-go-p521`), `P521Point.SetBytes` (`src/crypto/internal/fips140/nistec/p521.go`, blob `429f6379934904eb9b2572c8ba6cb849e3da4e60`, lines 62-77) handles the 133-byte uncompressed SEC 1 encoding as follows:

- **L63**: `case len(b) == 1+2*p521ElementLength && b[0] == 4:` (`p521ElementLength = 66` at L18).
- **L64-67**: parses `x` from `b[1 : 1+p521ElementLength]` via `new(fiat.P521Element).SetBytes(...)`; returns `nil, err` at L66 on error.
- **L68-71**: parses `y` from `b[1+p521ElementLength:]` via `new(fiat.P521Element).SetBytes(...)`; returns `nil, err` at L70 on error.
- **L72-74**: checks `p521CheckOnCurve(x, y)`.

In `src/crypto/internal/fips140/nistec/fiat/p521.go` (blob `d4d576503d4bc5dfad4d395847ace8b2a760b1d9`), both slices passed from `p521.go` L64 and L68 have exact length 66, so the length check at L73-75 (`len(v) != 66`) is unreachable; out-of-range (`>= p`) `x` and `y` both fail at **L81-83** (`subtle.ConstantTimeLessOrEqBytes(v, minusOneEncoding) == 0`), returning `errors.New("invalid P521Element encoding")` at **L82**. Because `P521Point.SetBytes` propagates `err` unchanged, the returned error value alone cannot identify whether `x` or `y` failed — distinct inputs (one with out-of-range `x` and in-range `y`, and one with in-range `x` and out-of-range `y`) are required to exercise and distinguish both error paths.

### 2. Repo-Wide Audit of Committed Go Unit Tests (`src/crypto`, 1,271 Files)

A full scan of `git ls-tree -r HEAD src/crypto` (1,271 files) at commit `197c608183d28429934f096f378eb53239472ce7` enumerated all 15 direct `nistec` point `.SetBytes(` call sites (7 non-test callers in `src/crypto/elliptic/nistec.go` L155/272/289, `src/crypto/internal/fips140/ecdh/ecdh.go` L228/259, and `src/crypto/internal/fips140/ecdsa/ecdsa.go` L192/478, plus 8 test calls in `src/crypto/internal/fips140test/nistec_test.go`), all 23 `*_test.go` files mentioning `P521` or `secp521r1` (including `x509`, `tls`, `hpke`, `fips140only`, `fips140test`, `ecdh`, `ecdsa`, and `elliptic`), and all 21 committed 133-byte `0x04`-prefixed hex literals across `src/crypto` (5 in `ecdh_test.go`, 16 in `hpke/testdata/rfc9180.json`). Zero committed 133-byte literals have in-range `x` (`< p`) and out-of-range `y` (`>= p`).

Detailed findings across the relevant test suites (note: `src/crypto/internal/fips140test/nistec_test.go`, `src/crypto/elliptic/elliptic_test.go`, and `src/crypto/ecdh/ecdh_wycheproof_test.go` are not listed in `PIN-EXT-ext-go-p521`'s file list, so their commit-pinned blob hashes and permalinks are recorded here in prose rather than YAML `pins:`):

1. **`src/crypto/internal/fips140test/nistec_test.go`** (blob `9b4b7cba7fa3e7e8fee6181dff2cae9ca470fd20`, `https://github.com/golang/go/blob/197c608183d28429934f096f378eb53239472ce7/src/crypto/internal/fips140test/nistec_test.go`):
   - Contains exactly 8 point `.SetBytes(` calls across the entire file: L28, L32 (P-224), L47, L51 (P-256), L66, L70 (P-384), and L85, L89 (P-521), all inside `TestNISTECAllocations` on valid `p.Bytes()` / `p.BytesCompressed()` outputs asserting `err == nil`. Zero negative `SetBytes` tests exist in `nistec_test.go` or `src/crypto/internal/fips140/nistec/*_test.go`.
2. **`src/crypto/elliptic/elliptic_test.go`** (blob `aedbefc4cadcb4ba3717d190e737f820ced13c2b`, `https://github.com/golang/go/blob/197c608183d28429934f096f378eb53239472ce7/src/crypto/elliptic/elliptic_test.go`) + **`src/crypto/elliptic/nistec.go`** (blob `8999c02bc44c8019bf48c8c7847771ea7b1b61d5`):
   - `testAllCurves` (L38-40) runs `if testing.Short() { tests = tests[:1] }`, skipping P-521 entirely under `-short`.
   - `TestUnmarshalToLargeCoordinates` (L172-215): tests `x = P + 5` (out-of-range `x`, in-range `y`) on all curves (L184-197), reaching `p521.go:64-66`. Note that for P-521, `5^3 - 3*5 + B` is a non-residue mod `p` (`y_5_is_qr = False`), so `math/big`'s `y.ModSqrt(y, p)` returns `nil` and leaves `y = poly(x) mod p` unchanged; thus this case reaches L64-66, though `(5, y)` is off-curve so it would still fail `p521CheckOnCurve` if the `x` range check were removed. Crucially, the invalid-`y` subtest (L199-214) is gated by `if curve == p256 {` at L199 (using hardcoded P-256 coordinates that would panic on P-224 and be off-curve on P-521), so P-521 never runs an invalid-`y` case.
   - `TestInvalidCoordinates` (L220-275): calls `curve.IsOnCurve(x, y)` -> `pointFromAffine(x, y)` (`src/crypto/elliptic/nistec.go:138-156`). All invalid-`y` cases (`-y`, `y - P`, `y + P`, `y + 2^535`) are rejected at L143 (`y.Sign() < 0`) or L146 (`y.BitLen() > 521`, since for any `y >= 1`, `(y + P).BitLen() >= 522 > 521`) before `P521Point.SetBytes` is called. Only `checkIsOnCurveFalse("P, y", p, yy)` at L272 has `BitLen == 521` and reaches `SetBytes`, hitting `x = P` (L64-66); no `(x, P)` case exists.
3. **`src/crypto/ecdh/ecdh_test.go`** (blob `bd4e27e6ad12083ee8e19444b3921472fb945b9a`):
   - `invalidPublicKeys[ecdh.P521()]` (L297-312) contains 3 uncompressed 133-byte `0x04`-prefixed vectors: two off-curve points with in-range coordinates (L308-309, hitting L72-74) and one out-of-range encoding at **L311** (`x = 2^521 + 1 = p + 2 >= p`, `y < p`), which hits L64-66 and never reaches L68-70.
4. **`src/crypto/ecdh/ecdh_wycheproof_test.go`** (blob `04ce0579e93e0188a398d1a8063d5767dc5ffe4e`, `https://github.com/golang/go/blob/197c608183d28429934f096f378eb53239472ce7/src/crypto/ecdh/ecdh_wycheproof_test.go#L16-L67`):
   - `TestSecpECDHWycheproof` (L16-67) is an in-repo test that fetches external Wycheproof vectors (`github.com/c2sp/wycheproof`, `ecdh_secp521r1_ecpoint_test.json`) at runtime via `wycheproof.LoadVectorFile` -> `cryptotest.FetchModule`, and skips under `-short` (`testenv.SkipIfShortAndSlow`). Those external JSON files are not committed to `golang/go` and were not fetched or inspected, so whether external Wycheproof vectors contain an uncompressed P-521 input with `x < p` and `y >= p` is undetermined.
5. **`src/crypto/ecdsa/ecdsa_test.go`** (blob `072dca8fd2b5226ec6ceca86eb391e0a67256281`):
   - `testAllCurves` (L46-48) skips P-521 under `-short` (`tests = tests[:1]`). `testInvalidPublicKeys` (L831-870) tests only infinity (`0x00` and `0x04 || 0..0`), off-curve `(x + 1, y)` (hitting L72-74), and compressed encodings (rejected before `SetBytes`).

### 3. Primary Regression Witness & Relation to Prior Work

`GRV-070939` and `GRV-070594` established that `P521Point.SetBytes` and `fiat.P521Element.SetBytes` enforce strict SEC 1 shape and `< 2^521 - 1` bounds without reducing modulo `p`. This finding (`FND-365887`) extends them to committed test-suite coverage: across all committed P-521 tests in `src/crypto`, the invalid-`x` branch (`p521.go:64-66`) is reached 3 times (branch reach; note `LargeCoords` has `y_5_is_qr = False`) while the invalid-`y` branch (`p521.go:68-70`) is reached **0** times. Because `fiat/p521.go:82` returns the same error string for both coordinates, the error value alone cannot identify which coordinate failed; separate inputs are needed to verify both paths.

As a regression test for `y`-specific handling at `p521.go:68-71`, **`(Gx, Gy + p)`** is the proper primary witness: because P-521 has 7 unused top bits in its 66-byte encoding (`2^528 - 1 > 2p`), `Gy + p` fits in 66 bytes (`522 <= 528` bits) and reduces mod `p` to `(Gx, Gy)` which **is** on the curve, so an `err != nil` test fails if and only if the `y` range check is broken or skipped. By contrast, `(Gx, p)` reduces mod `p` to `(Gx, 0)`, which is off-curve on P-521 (no 2-torsion), so `p521CheckOnCurve` would still reject it even without the `y` range check.

### 4. Verification Output (Unpublished `/tmp/shrincs-w122-slotB/verify.py`)

Note: `/tmp/shrincs-w122-slotB/verify.py` is a local verification script not committed to this PR. Its verbatim stdout on `golang/go` commit `197c608183d28429934f096f378eb53239472ce7` is:

```text
=== 1. Commit & Blob Hash Verification ===
[PASS] pinned_commit :: HEAD=197c608183d28429934f096f378eb53239472ce7
[PASS] blob_match:src/crypto/internal/fips140/nistec/p521.go :: sha1=429f6379934904eb9b2572c8ba6cb849e3da4e60
[PASS] blob_match:src/crypto/internal/fips140/nistec/fiat/p521.go :: sha1=d4d576503d4bc5dfad4d395847ace8b2a760b1d9
[PASS] blob_match:src/crypto/internal/fips140test/nistec_test.go :: sha1=9b4b7cba7fa3e7e8fee6181dff2cae9ca470fd20
[PASS] blob_match:src/crypto/elliptic/elliptic_test.go :: sha1=aedbefc4cadcb4ba3717d190e737f820ced13c2b
[PASS] blob_match:src/crypto/elliptic/nistec.go :: sha1=8999c02bc44c8019bf48c8c7847771ea7b1b61d5
[PASS] blob_match:src/crypto/ecdh/ecdh_test.go :: sha1=bd4e27e6ad12083ee8e19444b3921472fb945b9a
[PASS] blob_match:src/crypto/ecdh/ecdh_wycheproof_test.go :: sha1=04ce0579e93e0188a398d1a8063d5767dc5ffe4e
[PASS] blob_match:src/crypto/ecdsa/ecdsa_test.go :: sha1=072dca8fd2b5226ec6ceca86eb391e0a67256281

=== 2. Line-Anchored Source Checks ===
[PASS] p521.go:18_elem_len :: const p521ElementLength = 66
[PASS] p521.go:63_uncompressed_case :: case len(b) == 1+2*p521ElementLength && b[0] == 4:
[PASS] p521.go:64_66_x_parse :: L64=x, err := new(fiat.P521Element).SetBytes(b[1 : 1+p521ElementLength]) | L66=return nil, err
[PASS] p521.go:68_70_y_parse :: L68=y, err := new(fiat.P521Element).SetBytes(b[1+p521ElementLength:]) | L70=return nil, err
[PASS] fiat/p521.go:81_83_range_error_string :: L81=if subtle.ConstantTimeLessOrEqBytes(v, minusOneEncoding) == 0 { | L82=return nil, errors.New("invalid P521Element encoding")
[PASS] nistec_test.go_all_point_setbytes_calls_positive :: total=8, lines=[28, 32, 47, 51, 66, 70, 85, 89]
[PASS] elliptic_test.go:38_short_skips_p521 :: L38-39=if testing.Short() { tests = tests[:1]
[PASS] elliptic_test.go:199_invalid_y_gated_to_p256_only :: L199=if curve == p256 {
[PASS] elliptic_test.go:272_only_x_eq_P_tested :: L272=checkIsOnCurveFalse("P, y", p, yy)
[PASS] ecdsa_test.go:46_short_skips_p521 :: L46-47=if testing.Short() { tests = tests[:1]
[PASS] elliptic/nistec.go:146_bitlen_prefilter :: L146=if x.BitLen() > curve.params.BitSize || y.BitLen() > curve.params.BitSize {
[PASS] ecdh_wycheproof_test.go_loads_external_p521_vectors :: fetches external github.com/c2sp/wycheproof vectors at runtime (skipped under -short)

=== 3. Repo-Wide src/crypto Scan (Callers & Committed 0x04 P-521 Vectors) ===
[PASS] src_crypto_file_count :: files=1271
[PASS] repo_wide_direct_nistec_setbytes_callers :: count=15, non_test=['src/crypto/elliptic/nistec.go:155', 'src/crypto/elliptic/nistec.go:272', 'src/crypto/elliptic/nistec.go:289', 'src/crypto/internal/fips140/ecdh/ecdh.go:228', 'src/crypto/internal/fips140/ecdh/ecdh.go:259', 'src/crypto/internal/fips140/ecdsa/ecdsa.go:192', 'src/crypto/internal/fips140/ecdsa/ecdsa.go:478']
[PASS] repo_wide_p521_test_files :: count=23
[PASS] repo_wide_committed_133B_hex_literals :: total=21, bad_x=1, valid_x_and_bad_y=0

=== 4. Exhaustive Classification of Committed P-521 Uncompressed Error Inputs ===
[PASS] generator_on_curve :: G is on P-521
  elliptic_test.go:TestOffCurve (1,1)                  -> uncompressed_off_curve_L72_74 (err='P521 point not on curve')
  elliptic_test.go:TestInfinity (0,0)                  -> uncompressed_off_curve_L72_74 (err='P521 point not on curve')
[PASS] p_plus_5_y_in_range :: y_5_is_qr=False, y_5<p=True
  elliptic_test.go:LargeCoords (P+5, y)                -> uncompressed_invalid_x_L64_66 (err='invalid P521Element encoding')
[PASS] x_eq_0_has_valid_y :: yy_0.bit_length=521
  elliptic_test.go:InvalidCoords(-x, y)                -> pointFromAffine_negative_L144 (err='negative coordinate')
  elliptic_test.go:InvalidCoords(x, -y)                -> pointFromAffine_negative_L144 (err='negative coordinate')
  elliptic_test.go:InvalidCoords(x-P, y)               -> pointFromAffine_negative_L144 (err='negative coordinate')
  elliptic_test.go:InvalidCoords(x, y-P)               -> pointFromAffine_negative_L144 (err='negative coordinate')
  elliptic_test.go:InvalidCoords(x+P, y)               -> pointFromAffine_overflow_L147 (err='overflowing coordinate')
  elliptic_test.go:InvalidCoords(x, y+P)               -> pointFromAffine_overflow_L147 (err='overflowing coordinate')
  elliptic_test.go:InvalidCoords(x+2^535, y)           -> pointFromAffine_overflow_L147 (err='overflowing coordinate')
  elliptic_test.go:InvalidCoords(x, y+2^535)           -> pointFromAffine_overflow_L147 (err='overflowing coordinate')
  elliptic_test.go:InvalidCoords(P, yy)                -> uncompressed_invalid_x_L64_66 (err='invalid P521Element encoding')
[PASS] ecdh_p521_block_found
[PASS] ecdh_p521_uncompressed_count :: count=3
  ecdh_test.go:invalidPubKey#1(x>=p:False,y>=p:False)  -> uncompressed_off_curve_L72_74 (err='P521 point not on curve')
  ecdh_test.go:invalidPubKey#2(x>=p:False,y>=p:False)  -> uncompressed_off_curve_L72_74 (err='P521 point not on curve')
  ecdh_test.go:invalidPubKey#3(x>=p:True,y>=p:False)   -> uncompressed_invalid_x_L64_66 (err='invalid P521Element encoding')
  ecdsa_test.go:InvalidPubKey(NotOnCurve)              -> uncompressed_off_curve_L72_74 (err='P521 point not on curve')
[PASS] invalid_x_reached_but_invalid_y_unreached :: invalid_x_hits=3, invalid_y_hits=0

=== 5. Regression Witnesses & Error-String Ambiguity ===
[PASS] gy_plus_p_fits_in_66_bytes_and_reduces_on_curve :: (Gy+p).bit_length=522 <= 528, (Gx, (Gy+p) mod p) on curve
[PASS] gx_p_reduces_off_curve :: (Gx, 0) is off-curve, so y=p would still fail p521CheckOnCurve without range check
[PASS] witness_x_vs_y_distinct_branches_identical_error :: b1=uncompressed_invalid_x_L64_66, b2=uncompressed_invalid_y_L68_70, err='invalid P521Element encoding'

SUMMARY: 34/34 checks passed.
```

## Method & Subagent Review

- **Method**: Read-only sparse checkout of `golang/go` `src/crypto` (1,271 files) at pinned commit `197c608183d28429934f096f378eb53239472ce7` (`PIN-EXT-ext-go-p521`), git blob SHA-1 verification across all 8 directly inspected files, repo-wide caller and committed-vector scan, line-anchored source checks, and an unpublished Python 3 model (`/tmp/shrincs-w122-slotB/verify.py`, 34/34 checks passed). No Go code was compiled or executed on the host (protocol F2).
- **Subagent Review**: `claude-code` (`claude-opus-5-6`, role `adversarial-reviewer`) performed a text-only adversarial review of the pasted draft, PR body, and `verify.py` with no tools, no repository access, and without running `verify.py`. Its first pass returned `REVISE`; the primary agent applied all revisions (narrowing scope to committed Go repo vectors, adding the repo-wide `src/crypto` scan, fixing `fiat/p521.go:82` and `ecdh_test.go:311` line attributions, replacing the unsafe `p256`-guard removal recommendation, making `(Gx, Gy + p)` the primary regression witness, and documenting `-short` and Wycheproof caveats) and re-ran `verify.py` (34/34 passed) and `validate-draft`.
