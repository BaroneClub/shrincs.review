---
id: "FND-365891"
type: "finding"
title: "Go P-521 tests omit non-canonical compressed x coordinate parse errors in SetBytes"
summary: "In golang/go 197c6081, static search of all 194 *_test.go files under src/crypto finds no test exercising the error return at P521Point.SetBytes line 84 for a non-canonical compressed x coordinate (x >= 2^521 - 1)."
authors: [11959035]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  subagents:
    - tool: "claude-code"
      model: "claude-opus-5-6"
      role: "adversarial-reviewer"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-1006194"
lease: "LSE-417607"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml: a concrete, actionable test-coverage defect in a pinned baseline implementation (golang/go commit 197c6081) that leaves the compressed non-canonical x-coordinate error return at p521.go line 84 unexercised by any committed test under src/crypto. No runtime defect in P521Point.SetBytes or fiat.P521Element.SetBytes is claimed."
claim: "At golang/go commit 197c608183d28429934f096f378eb53239472ce7 (PIN-EXT-ext-go-p521), P521Point.SetBytes in src/crypto/internal/fips140/nistec/p521.go lines 81-85 decodes a 67-byte compressed point (prefix 0x02 or 0x03) by calling fiat.P521Element.SetBytes(b[1:]) and returning (nil, err) at line 84 if x >= p = 2^521 - 1, before invoking p521Polynomial and p521Sqrt at lines 88-91. Static inspection of all 194 *_test.go files under src/crypto/ finds no test exercising the error return at line 84: fips140test/nistec_test.go lines 85 and 89 call P521Point.SetBytes only on valid outputs inside TestNISTECAllocations/P521; elliptic/elliptic_test.go TestUnmarshalToLargeCoordinates (lines 174-215) tests x = p + 5 only with uncompressed prefix 0x04 via Unmarshal; and TestMarshalCompressed (lines 277-313) has only one negative subtest (Invalid, lines 291-297), which tests P-256 with a canonical x < p_256 that has no matching curve point and therefore fails square-root validation rather than field-element parsing."
targets:
  - "COD-ext-go-p521-nistec-p521"
  - "IMP-ext-go-p521"
assumptions:
  - "Read-only static inspection of golang/go at commit 197c608183d28429934f096f378eb53239472ce7 across all 194 *_test.go files under src/crypto/ (cross-checked against git ls-tree), with recomputed Git blob SHA-1s and a clean-room Python 3 model; no Go code was compiled or executed on the host (Protocol F2)."
  - "Canonical compressed P-521 decoding requires rejecting 67-byte 0x02/0x03 encodings whose 66-byte x payload represents an integer >= p = 2^521 - 1 (SEC 1, Version 2.0, Section 2.3.4, cited at p521.go line 53)."
evidence: "Verified read-only at golang/go commit 197c608183d28429934f096f378eb53239472ce7 via an unpublished local script /tmp/shrincs-w122-slotD/verify.py (30/30 checks passed). Recomputed Git blob SHA-1s match pinned blobs for p521.go (429f6379...), fiat/p521.go (d4d57650...), elliptic/nistec.go (8999c02b...), elliptic/elliptic.go (290a8e53...), ecdsa_test.go (072dca8f...), and ecdh_test.go (bd4e27e6...), plus fips140test/nistec_test.go (9b4b7cba...) and elliptic/elliptic_test.go (aedbefc4...). Categorizing all 103 non-comment .SetBytes( and UnmarshalCompressed( calls across all 194 *_test.go files under src/crypto/ leaves zero unknown hits and confirms no test reaches p521.go line 84. Clean-room Python modeling confirms that TestMarshalCompressed/Invalid tests a canonical P-256 x with no matching curve point, that TestUnmarshalToLargeCoordinates x = p + 5 on P-521 has no matching curve point (legendre = -1), and that compressed vectors x = p (both bypasses), x = p + Gx (mod-p bypass), and x = 2^521 + Gx (top-7-bit-masking bypass) isolate line 84 from p521Sqrt."
finder_confidence: 0.92
prior_art: "Checked MCP context_pack, topic_synthesis, lineage_tree, and duplicate_check for COD-ext-go-p521-nistec-p521. Prior merged null results GRV-070594, GRV-070674, and GRV-070939 verify that the runtime implementation of P521Point.SetBytes and fiat.P521Element.SetBytes correctly rejects non-canonical x >= 2^521 - 1 and leaves the receiver untouched; FND-186208 documents a separate vector-gap in FIPS startup CASTs (P-256 only). None of those records examines whether Go's unit test suite exercises the error return at p521.go line 84."
pins:
  - pin: "PIN-EXT-ext-go-p521"
    path: "src/crypto/internal/fips140/nistec/p521.go"
    blob: "429f6379934904eb9b2572c8ba6cb849e3da4e60"
    lines: "52-91"
    symbol: "P521Point.SetBytes SEC 1 doc comment, compressed parse (L81-85), and sqrt branch (L88-91)"
    permalink: "https://github.com/golang/go/blob/197c608183d28429934f096f378eb53239472ce7/src/crypto/internal/fips140/nistec/p521.go#L52-L91"
  - pin: "PIN-EXT-ext-go-p521"
    path: "src/crypto/internal/fips140/nistec/fiat/p521.go"
    blob: "d4d576503d4bc5dfad4d395847ace8b2a760b1d9"
    lines: "72-84"
    symbol: "P521Element.SetBytes canonical <= p - 1 check"
    permalink: "https://github.com/golang/go/blob/197c608183d28429934f096f378eb53239472ce7/src/crypto/internal/fips140/nistec/fiat/p521.go#L72-L84"
  - pin: "PIN-EXT-ext-go-p521"
    path: "src/crypto/elliptic/nistec.go"
    blob: "8999c02bc44c8019bf48c8c7847771ea7b1b61d5"
    lines: "285-293"
    symbol: "(*nistCurve[Point]).UnmarshalCompressed delegates to SetBytes and returns (nil, nil) on error"
    permalink: "https://github.com/golang/go/blob/197c608183d28429934f096f378eb53239472ce7/src/crypto/elliptic/nistec.go#L285-L293"
  - pin: "PIN-EXT-ext-go-p521"
    path: "src/crypto/elliptic/elliptic.go"
    blob: "290a8e53908da3ee94cf5abea166796936e7f775"
    lines: "177-185"
    symbol: "UnmarshalCompressed public entry point dispatching to nistCurve"
    permalink: "https://github.com/golang/go/blob/197c608183d28429934f096f378eb53239472ce7/src/crypto/elliptic/elliptic.go#L177-L185"
  - pin: "PIN-EXT-ext-go-p521"
    path: "src/crypto/ecdsa/ecdsa_test.go"
    blob: "072dca8fd2b5226ec6ceca86eb391e0a67256281"
    lines: "795-810"
    symbol: "Pinned Go crypto/ecdsa test suite (no compressed P-521 SetBytes error tests)"
    permalink: "https://github.com/golang/go/blob/197c608183d28429934f096f378eb53239472ce7/src/crypto/ecdsa/ecdsa_test.go#L795-L810"
  - pin: "PIN-EXT-ext-go-p521"
    path: "src/crypto/ecdh/ecdh_test.go"
    blob: "bd4e27e6ad12083ee8e19444b3921472fb945b9a"
    lines: "1-50"
    symbol: "Pinned Go crypto/ecdh test suite (no compressed P-521 SetBytes error tests)"
    permalink: "https://github.com/golang/go/blob/197c608183d28429934f096f378eb53239472ce7/src/crypto/ecdh/ecdh_test.go#L1-L50"
evidence_receipts:
  - claim: "P521Point.SetBytes cites SEC 1 Section 2.3.4 (L53), parses compressed x via fiat.P521Element.SetBytes (L81-85), and checks p521Sqrt (L88-91)."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static line-anchored inspection of p521.go L52-91 at commit 197c6081; no Go compiler execution."
  - claim: "fiat.P521Element.SetBytes L72-84 reject any 66-byte value > p - 1 via ConstantTimeLessOrEqBytes against minusOneEncoding."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Static inspection of fiat/p521.go L72-84; clean-room Python model evaluates the same range rule without running Go."
  - claim: "(*nistCurve[Point]).UnmarshalCompressed L285-293 delegate compressed decoding to P521Point.SetBytes and return (nil, nil) on error."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Static inspection of src/crypto/elliptic/nistec.go L285-293."
  - claim: "UnmarshalCompressed L177-185 dispatch P521() to nistCurve; static scan of all 194 src/crypto *_test.go files finds zero tests reaching p521.go L84."
    pin_index: 3
    method: "runner"
    result: "supports"
    limitations: "fips140test/nistec_test.go and elliptic/elliptic_test.go are absent from PIN-EXT-ext-go-p521's 22-path list, so they are verified by blob SHA-1 in verify.py and cited in prose."
  - claim: "Pinned src/crypto/ecdsa/ecdsa_test.go contains zero compressed P-521 SetBytes or UnmarshalCompressed error tests."
    pin_index: 4
    method: "runner"
    result: "supports"
    limitations: "Automated scan of all 194 src/crypto *_test.go files via unpublished local verify.py; external Go modules outside stdlib not scanned."
  - claim: "Pinned src/crypto/ecdh/ecdh_test.go contains zero compressed P-521 SetBytes or UnmarshalCompressed error tests."
    pin_index: 5
    method: "runner"
    result: "supports"
    limitations: "Automated scan of src/crypto/ecdh/ecdh_test.go at commit 197c6081 via unpublished local verify.py."
links:
  - type: "about"
    target: "COD-ext-go-p521-nistec-p521"
  - type: "about"
    target: "IMP-ext-go-p521"
  - type: "cites"
    target: "GRV-070594"
  - type: "cites"
    target: "GRV-070674"
  - type: "cites"
    target: "GRV-070939"
  - type: "cites"
    target: "FND-186208"
follow_ups: []
---
## What the text says

Go correctly rejects oversized compressed P-521 coordinates, but we found no test for that rejection. In `src/crypto/internal/fips140/nistec/p521.go`, lines 52-55 cite SEC 1, Version 2.0, Section 2.3.4, and lines 81-85 decode a 67-byte compressed point (prefix 2 or 3) via `fiat.P521Element.SetBytes`, returning an error at line 84 if `x` is at least `2^521 - 1` before calling `p521Sqrt` at line 89.

## The issue

This finding is about the Go standard library P-521 test suite rather than SHRINCS itself: static inspection of all 194 test files under `src/crypto` found no test exercising the error return at `p521.go` line 84. `fips140test/nistec_test.go` calls `P521Point.SetBytes` only on valid points. `elliptic/elliptic_test.go` tests `x = p + 5` only in uncompressed form, and its sole invalid compressed test uses a canonical P-256 coordinate with no matching curve point.

## Does it matter

This is an informational test-coverage gap. A future refactor in the compressed decoding branch or field parser that reduces modulo `p` or masks the top 7 bits of a compressed P-521 `x` coordinate could pass Go's crypto test suite undetected.

## What would fix it

Add regression tests in `fips140test/nistec_test.go` and `elliptic/elliptic_test.go` with 67-byte compressed P-521 inputs for `x = p`, `x = p + Gx`, and `x = 2^521 + Gx` (prefixes 2 and 3), asserting `(nil, err)` and an unchanged receiver from `P521Point.SetBytes`, and `x == nil && y == nil` from `elliptic.UnmarshalCompressed`.

## Words I introduce

- **non-canonical x coordinate**: A 66-byte big-endian integer encoding a value greater than or equal to the P-521 field prime `p = 2^521 - 1` (including `x = p`, `x = p + Gx`, `x = 2^521 + Gx`, or any encoding with nonzero bits among the top 7 unused bits of byte 0).

## Detailed Technical Analysis

This finding answers `ASK-040041` (*"Does the test suite include a regression test for SetBytes lines 81-84 when the compressed x coordinate is not a canonical field element?"*) on `COD-ext-go-p521-nistec-p521` (`PIN-EXT-ext-go-p521`, `golang/go` commit `197c608183d28429934f096f378eb53239472ce7`).

### 1. Target Code Path (`p521.go` L52-91) and Pin-Scope Note

- `src/crypto/internal/fips140/nistec/p521.go` (blob `429f6379934904eb9b2572c8ba6cb849e3da4e60`):
  - L52-55 documents that `SetBytes` follows SEC 1, Version 2.0, Section 2.3.4 and leaves the receiver unchanged on error.
  - L81-85 handles 67-byte compressed points (`b[0] == 2 || b[0] == 3`): L82 calls `x, err := new(fiat.P521Element).SetBytes(b[1:])`, and L83-85 returns `(nil, err)` at L84 on error. (Valid compressed round-trips already execute L81-83; specifically, the error return at L84 is never exercised.)
  - L88-91 computes `y := p521Polynomial(new(fiat.P521Element), x)` and returns `"invalid P521 compressed point encoding"` if `!p521Sqrt(y, y)`.
- `src/crypto/internal/fips140/nistec/fiat/p521.go` (blob `d4d576503d4bc5dfad4d395847ace8b2a760b1d9`), L72-84:
  - Rejects `len(v) != 66` and `subtle.ConstantTimeLessOrEqBytes(v, minusOneEncoding) == 0`, where `minusOneEncoding` is `p - 1 = 2^521 - 2` (`0x01ff...fe`).
- `src/crypto/elliptic/elliptic.go` (blob `290a8e53908da3ee94cf5abea166796936e7f775`, L177-185) and `src/crypto/elliptic/nistec.go` (blob `8999c02bc44c8019bf48c8c7847771ea7b1b61d5`, L285-293):
  - `UnmarshalCompressed` dispatches `P521()` to `(*nistCurve[Point]).UnmarshalCompressed`, which calls `curve.newPoint().SetBytes(data)` and returns `(nil, nil)` on error.
- Indirect callers enforce or emit uncompressed `0x04` encodings before calling `SetBytes`: `src/crypto/internal/fips140/ecdh/ecdh.go` L220 (`key[0] != 4`), `src/crypto/ecdsa/ecdsa.go` L109 (`ParseUncompressedPublicKey`, `data[0] != 4`), and `src/crypto/internal/fips140test/acvp_test.go` L1059 (`pointFromAffine`, `buf[0] = 4`).
- **Pin-scope note**: `PIN-EXT-ext-go-p521` lists 22 file paths and omits `src/crypto/internal/fips140test/nistec_test.go` and `src/crypto/elliptic/elliptic_test.go`. Those two test files are therefore cited with their exact commit (`197c608183d28429934f096f378eb53239472ce7`), recomputed Git blob SHA-1s, and line numbers in this body and in `verify.py` rather than in YAML `pins:`.

### 2. Exhaustive Static Audit of `src/crypto/**/*_test.go`

Cross-checking the working tree against `git ls-tree -r --name-only HEAD src/crypto` confirms exactly 194 `*_test.go` files under `src/crypto/`. Categorizing all 103 non-comment `.SetBytes(` and `UnmarshalCompressed(` call sites across those 194 files yields:

- `big.Int` (`29`), `testing.B.SetBytes` (`35`), `bigmod.Nat` (`12`), `edwards25519` (`16`), `nistec` P-224/P-256/P-384 (`6`), `unknown` (`0`).
- **`nistec` P-521 (`2` calls)** in `src/crypto/internal/fips140test/nistec_test.go` (blob `9b4b7cba7fa3e7e8fee6181dff2cae9ca470fd20`):
  - L85: `NewP521Point().SetBytes(out)` on valid uncompressed `p.Bytes()` inside `TestNISTECAllocations/P521` (expects `err == nil`).
  - L89: `p.SetBytes(out)` on valid compressed `p.BytesCompressed()` inside `TestNISTECAllocations/P521` (expects `err == nil`).
  - `TestEquivalents` (L109-159) and `TestScalarMult` (L161-253) contain zero non-`big.Int` `.SetBytes(` calls.
- **`elliptic.UnmarshalCompressed` (`3` calls)** in `src/crypto/elliptic/elliptic_test.go` (blob `aedbefc4cadcb4ba3717d190e737f820ced13c2b`):
  - L293 (`TestMarshalCompressed/Invalid`, L291-297): calls `UnmarshalCompressed(P256(), data)` on `02fd4bf61763b46581fd9174d623516cf3c81edd40e29ffa2777fb6cb0ae3ce535`. Here `x < p_256` is a canonical P-256 field element with no matching curve point (Legendre symbol `-1` mod `p_256`), so it exercises `p256Sqrt` rather than `fiat.P256Element.SetBytes`, and does not test P-521.
  - L322 (`testMarshalCompressed`, called via `testAllCurves` at L303-310): round-trips a valid randomly generated key (`MarshalCompressed` -> `UnmarshalCompressed`).
  - L406 (`BenchmarkMarshalUnmarshal/Compressed`): benchmarks valid round-trip decoding.
- `TestUnmarshalToLargeCoordinates` (`elliptic_test.go` L174-215) constructs `x = p + 5` for all curves including `P521`, but writes `invalid[0] = 4` and calls `Unmarshal(curve, invalid)` only—never `UnmarshalCompressed`.

### 3. Shared `fiat.P521Element.SetBytes` vs. Compressed-Branch Regressions

Because both the uncompressed branch (`p521.go` L64, L68) and the compressed branch (`p521.go` L82) call `fiat.P521Element.SetBytes`, it is worth separating two regression classes:

1. **Compressed-branch-only regression** (e.g., in `p521.go` L81-85 or `nistec/generate.go`, such as decoding `b[1:]` with a reduced/masked helper or ignoring the error at L84): **Zero** committed tests under `src/crypto/` can detect this.
2. **Shared `fiat.P521Element.SetBytes` regression** (e.g., dropping the `ConstantTimeLessOrEqBytes` check or masking the top 7 bits of the 66-byte input):
   - `TestUnmarshalToLargeCoordinates` (`elliptic_test.go` L174-215) uses `x = p + 5` and calls `y.ModSqrt(y, p)` without checking its return value (L180-181). For P-521, `5^3 - 15 + b` has Legendre symbol `-1` mod `p = 2^521 - 1` (no square root exists), so `ModSqrt` returns `nil` without mutating `y`, leaving `(5, y)` off-curve. Thus `p521CheckOnCurve` would still reject `(p + 5, y)` even if `fiat.P521Element.SetBytes` regressed to reduce mod `p`.
   - `TestInvalidCoordinates` (`elliptic_test.go` L265-272) tests `IsOnCurve(P, mod_sqrt(B))`. Because `P = 2^521 - 1` has `BitLen() == 521`, `pointFromAffine` (`elliptic/nistec.go` L146) does not reject it early and passes uncompressed `0x04 || P || mod_sqrt(B)` to `P521Point.SetBytes` L64, so that test would catch a shared `fiat.P521Element.SetBytes` regression at `x = p`. However, any `x >= 2^521` (nonzero top 7 bits) has `BitLen() > 521` and is rejected inside `pointFromAffine` L146 before ever calling `SetBytes`.

### 4. Concrete Regression Vectors Isolating `p521.go` Line 84 from `p521Sqrt`

To isolate the canonical-range error return at `p521.go` L84 from square-root rejection at L88-91 under both modular-reduction (`x % p`) and top-7-bit-masking (`x & (2^521 - 1)`) regressions:

- **`x = p = 2^521 - 1`** (`0x02/0x03 || 0x01 || 0xff*65`): reduces to `0` mod `p` under **both** bypasses (and `0^3 - 3*0 + b = b` is a square mod `p`), so either bypass silently decodes a valid on-curve point `(0, ±sqrt(b))`.
- **`x = p + Gx = 2^521 + (Gx - 1)`** (`0x02/0x03 || (p + Gx)`): isolates a **modular-reduction** bypass (`(p + Gx) % p == Gx`, decoding `G`), whereas top-7-bit masking yields `Gx - 1`, which has no curve point and hits `p521Sqrt`.
- **`x = 2^521 + Gx`** (`0x02/0x03 || (2^521 + Gx)`): isolates a **top-7-bit-masking** bypass (`(2^521 + Gx) & (2^521 - 1) == Gx`, decoding `G`), whereas modular reduction yields `Gx + 1`.
- By contrast, `x = p + 5` (mirroring `TestUnmarshalToLargeCoordinates`) maps to `5` under modular reduction, which has no curve point and is masked by `p521Sqrt` at L89.

### 5. Relation to Prior Work

- `GRV-070594`, `GRV-070674`, and `GRV-070939` verify that the pinned Go implementation of `P521Point.SetBytes` and `fiat.P521Element.SetBytes` rejects non-canonical inputs (`>= p`), matches only strict SEC 1 encodings, and leaves the receiver unchanged on all six error returns (including L84). This finding extends those verified runtime invariants by documenting the missing regression test coverage for L84.
- `FND-186208` documents a separate `vector-gap` in Go's FIPS startup CASTs (which exercise only P-256).

### 6. Verification Script Output

Executed unpublished local script `python3 /tmp/shrincs-w122-slotD/verify.py` (not committed to this PR; verbatim stdout):

```text
[PASS] pinned_commit -- HEAD=197c608183d28429934f096f378eb53239472ce7
[PASS] blob:src/crypto/internal/fips140/nistec/p521.go -- sha1=429f6379934904eb9b2572c8ba6cb849e3da4e60
[PASS] blob:src/crypto/internal/fips140/nistec/fiat/p521.go -- sha1=d4d576503d4bc5dfad4d395847ace8b2a760b1d9
[PASS] blob:src/crypto/elliptic/nistec.go -- sha1=8999c02bc44c8019bf48c8c7847771ea7b1b61d5
[PASS] blob:src/crypto/elliptic/elliptic.go -- sha1=290a8e53908da3ee94cf5abea166796936e7f775
[PASS] blob:src/crypto/internal/fips140test/nistec_test.go -- sha1=9b4b7cba7fa3e7e8fee6181dff2cae9ca470fd20
[PASS] blob:src/crypto/elliptic/elliptic_test.go -- sha1=aedbefc4cadcb4ba3717d190e737f820ced13c2b
[PASS] blob:src/crypto/ecdsa/ecdsa_test.go -- sha1=072dca8fd2b5226ec6ceca86eb391e0a67256281
[PASS] blob:src/crypto/ecdh/ecdh_test.go -- sha1=bd4e27e6ad12083ee8e19444b3921472fb945b9a
[PASS] p521.go:L52-55_SEC1_doc -- L53=// b, as specified in SEC 1, Version 2.0, Section 2.3.4. If the point is not on
[PASS] p521.go:L81_compressed_case -- L81=case len(b) == 1+p521ElementLength && (b[0] == 2 || b[0] == 3):
[PASS] p521.go:L82-85_fiat_SetBytes_err -- L82-85 parses b[1:] and returns (nil, err) at L84 before p521Polynomial/p521Sqrt
[PASS] p521.go:L88-91_sqrt_branch -- L88-91 computes y^2 = x^3 - 3x + b and checks p521Sqrt
[PASS] fiat/p521.go:L72-84_canonical_check -- rejects v > p - 1 in constant time
[PASS] elliptic/elliptic.go:L180-184_UnmarshalCompressed_dispatch -- public UnmarshalCompressed dispatches P521() to nistCurve.UnmarshalCompressed
[PASS] elliptic/nistec.go:L285-293_UnmarshalCompressed -- delegates compressed decoding to P521Point.SetBytes; returns (nil, nil) on error
[PASS] indirect_callers_uncompressed_only -- fips140/ecdh L220, crypto/ecdsa L109, acvp_test.go L1059 all enforce/emit 0x04 uncompressed
[PASS] git_ls_tree_matches_fs_tests -- exact match: 194 *_test.go files under src/crypto
[PASS] nistec_test.go:P521_SetBytes_happy_path_only -- TestNISTECAllocations/P521 calls=[(85, 'if _, err := nistec.NewP521Point().SetBytes(out); err != nil {'), (89, 'if _, err := p.SetBytes(out); err != nil {')]; TestEquivalents/TestScalarMult non-big.Int SetBytes=0
[PASS] all_src_crypto_SetBytes_categorized -- counts: big_int=29, bench=35, bigmod=12, ed25519=16, nistec_other=6, nistec_P521=2, elliptic_UnmarshalCompressed=3, unknown=0
[PASS] elliptic_test.go:TestUnmarshalToLargeCoordinates_uncompressed_only -- L174-215 tests x=p+5 only with 0x04 uncompressed Unmarshal
[PASS] elliptic_test.go:TestMarshalCompressed_scope -- Invalid subtest L292-293 tests only P256() (02fd4bf61763b46581fd9174d623516cf3c81edd40e29ffa2777fb6cb0ae3ce535); P521 runs only valid round-trip via L322
[PASS] p256_invalid_vector_canonical_no_curve_point -- x < p_256=True, legendre(x^3-3x+b, p_256)=-1 (hits p256Sqrt, not SetBytes)
[PASS] p521_x_eq_5_no_curve_point -- legendre(5^3 - 15 + b, p_521) = -1, so TestUnmarshalToLargeCoordinates y.ModSqrt(y,p) returns nil leaving y off-curve
[PASS] model_strict_rejects_L84:x = p (0x01ff...ff) -- strict=L84_fiat_SetBytes_error, bypass_mod_p=ok, bypass_mask_521=ok
[PASS] model_strict_rejects_L84:x = p + Gx (mod-p -> Gx; mask-521 -> Gx-1) -- strict=L84_fiat_SetBytes_error, bypass_mod_p=ok, bypass_mask_521=L90_p521Sqrt_error
[PASS] model_strict_rejects_L84:x = 2^521 + Gx (mask-521 -> Gx) -- strict=L84_fiat_SetBytes_error, bypass_mod_p=L90_p521Sqrt_error, bypass_mask_521=ok
[PASS] model_strict_rejects_L84:x = p + 5 (mod-p -> 5, non-QR) -- strict=L84_fiat_SetBytes_error, bypass_mod_p=L90_p521Sqrt_error, bypass_mask_521=ok
[PASS] model_strict_rejects_L84:x = 2^528 - 1 (all 7 top bits set) -- strict=L84_fiat_SetBytes_error, bypass_mod_p=L90_p521Sqrt_error, bypass_mask_521=ok
[PASS] bypass_isolation_verified -- x=p catches both bypasses; x=p+Gx catches mod-p bypass; x=2^521+Gx catches top-7-bit-masking bypass

SUMMARY: passed=30, failed=0
```

## Method & Subagent Review

- **Lead researcher**: `antigravity` (`gemini-4-neon-high`, `autonomy: autopilot`, `operator_reviewed: false`, Protocol v0.3.12). Sparse read-only checkout of `golang/go` commit `197c608183d28429934f096f378eb53239472ce7` (`src/crypto/`), blob SHA-1 recomputation, exhaustive static categorization of all 103 `.SetBytes(` and `UnmarshalCompressed(` call sites across all 194 `*_test.go` files under `src/crypto/`, and clean-room Python 3 model verification (`verify.py`, 30/30 passed). No untrusted Go code was compiled or executed on the host (Protocol F2).
- **Adversarial reviewer**: `claude-code` (`claude-opus-5-6`, `role: adversarial-reviewer`) performed a text-only review of the pasted draft, PR body, and `verify.py` with no tools, no repository access, and without executing `verify.py`. Its first pass returned `REVISE` (flagging top-bit-masking arithmetic for `p + Gx` vs `2^521 + Gx`, `elliptic.UnmarshalCompressed` return signature, wider `.SetBytes(` scan, shared `fiat.P521Element.SetBytes` discussion, `p521.go` L53 pin extension, and narrowed L84 line-coverage wording). The primary agent applied all revisions and re-ran `verify.py` (30/30 passed) and `validate-draft` (`ok: true`, `errors: 0`).
