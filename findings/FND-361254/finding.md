---
id: FND-361254
type: finding
title: TestVectors.lean never calls SecKeyGen, so its rejection boundary and encoding are untested under lake test
summary: TestVectors.lean (lines 19-85) and test-vectors-to-rocq.py (lines 57-130) never call SecKeyGen; the CSV secret-key rows exercise PubKey and Sign instead. Removing or changing the d = 0 or d >= n check or the encoding in Secp521r1Schnorr.lean lines 379-381 leaves every lake test passing.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-31'
updated: '2026-12-31'
license: MIT
baseline: R4
task: TASK-166924
lease: LSE-412916
finding_type: vector-gap
claim: TestVectors.lean lines 19-85 and test-vectors-to-rocq.py lines 57-130 never call SecKeyGen, so the BIP's SecKeyGen rejection boundary (d = 0 or d >= n) and scalar_to_bytes return at Secp521r1Schnorr.lean lines 379-381 are untested by lake test; a SecKeyGen with the check removed or its bound changed to d > n passes every signature and point vector.
targets:
- SPC-waystone-pr3-lean4-spec
claimed_severity: informational
assumptions:
- Read-only inspection of the pinned Waystone/BitcoinWaystone files plus clean-room Python parsing and modeling; no upstream Lean, Rocq, or Python code was executed.
- No Lean toolchain was available on PATH (which lean and lake returned nothing), so verification is static plus the model in verify_seckeygen_coverage.py.
- The lakefile testDriver = "test_vectors" and root = "TestVectors" mean lake test runs TestVectors.lean; Equivalence.lean is in a separate proofs/rocq-lean4-equiv project and is not part of lake test.
evidence: 'All paths are under PIN-EXT-ext-waystone-pr3-secp521r1 (BitcoinWaystone/bips commit 4e6529a7e412a38498730c7822c78ea8332fe367); blob hashes computed with git hash-object. (1) bip-schnorr-secp521r1.md blob b80141c52cb872323be3912cfe3435a066ace341, lines 191-197: Secret Key Generation defines SecKeyGen as d uniform in 0..2^521-1, fail if d = 0 or d >= n, return scalar_to_bytes(d); line 329 says rows with an invalid secret key have empty public key/signature/result and PubKey and Sign fail; lines 337-339 say running lake test in the Lean 4 directory checks it against the test vectors. (2) spec/lean4/Secp521r1Schnorr.lean blob 6f7e5214068f05ca13903cb59fdc33bdf378f653, lines 335-336 scalar_to_bytes, 354-363 scalar_from_bytes_checked, 362-369 scalar_from_bytes_nonzero_checked, 377-381 SecKeyGen, 385-388 PubKey. (3) spec/lean4/TestVectors.lean blob e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d, lines 24-85 main: invalid-secret-key branch lines 35-45 calls PubKey at line 37 and Sign at line
  41 for xSHA256/cSHAKE128/SHAKE128; valid rows lines 47-60 call PubKey, Sign, Verify; BatchVerify lines 67-73; point vectors lines 75-84. A regex count in verify_seckeygen_coverage.py finds 0 occurrences of SecKeyGen in TestVectors.lean. (4) spec/lean4/lakefile.toml blob 659e43c5d1bf82565fd1b788f74d0ebdd862653d, line 3 testDriver = "test_vectors" and line 10 root = "TestVectors". (5) test-vectors.csv blob 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51, lines 1-104 hold 103 data rows: 66 signing, 12 invalid-secret-key rows at lines 93-104 (d=0 line 93, d=n line 94, d=n+1 line 95, d=2^521-1 line 96, eight malformed-header or public-key-as-secret-key rows lines 97-104), and 25 verify-only rows. Lines 93-96 are already encoded secret keys, not raw d inputs to SecKeyGen, and TestVectors.lean only passes them to PubKey and Sign. d=1 does not occur in any signing row; d=n-1 occurs three times as a signing key, again passed to PubKey and Sign, not to SecKeyGen. (6) spec/rocq/test-vectors-to-rocq.py blob
  5b91ad92ab7d70f4cac26f214af90de07bf125da: compute_fast lines 41-51 has cases for point_from_bytes, PubKey, Verify, Sign, Sign_with and BatchVerify only; main lines 57-130 emits PubKey, Sign, Sign_with, Verify, BatchVerify and point lemmas; regex count finds 0 SecKeyGen references. spec/rocq/Fast.v blob e5b57923c1f3759df8f6654cfcceb2c570750a9f has 0 SecKeyGen references. (7) proofs/rocq-lean4-equiv/Restricted.lean blob f492ce3266351a9d9a11aaa102abc961030a3171, lines 391-395 repeats the same SecKeyGen definition; proofs/rocq-lean4-equiv/Equivalence.lean blob defa49219372a701b0352f7f885e711eb3b838c5, lines 624-626 states theorem SecKeyGen_eq (d : Nat) comparing Lean SecKeyGen with Restricted.SecKeyGen by simp; this proof is in the separate equivalence project, is not run by lake test, and supplies no BIP-derived expected outputs. (8) reference.py has schnorr_seckey_gen at lines 256-260 but test-vectors.py never calls it (grep finds only the definition). (9) Clean-room run: python3 -I verify_seckeygen_coverage.py
  checked the above counts and modeled scalar_to_bytes and SecKeyGen on d=0,1,n-1,n,2^521-1: spec gives none, some, some, none, none for d=0,1,n-1,n,2^521-1; the check-removed mutant returns some for d=0,n,2^521-1; the d>n mutant accepts d=n; all mutants are indistinguishable by the test harness because it never calls SecKeyGen. test_network: none.'
finder_confidence: 0.9
prior_art: No prior finding exists on SPC-waystone-pr3-lean4-spec or on Waystone SecKeyGen/TestVectors.lean in findings/ or graveyard/ as checked at the shared clone; context/similar.md lists nearest records, none a duplicate. FND-196453 (accepted informational) reports that bitcoin-hashstone/bips PR 4's bip-p521-schnorr test-vectors.csv omits d=1 and has no out-of-range secret-key rows; that is a different BIP and CSV, where the CSV itself lacks invalid rows, whereas the Waystone CSV does contain invalid-secret-key rows lines 93-104 but TestVectors.lean routes them only through PubKey and Sign. FND-304631 (accepted informational) reports that no shipped libsecp521r1 test calls p521_scalar_is_one on a scalar with nonzero upper words; it is the same zero-caller test-gap pattern on a different target and function. GRV-107022 is a null result about bare 67-byte Waystone P-521 script keys and does not address SecKeyGen tests. FND-169283 is refuted/trivial on a P-521 cofactor question. This check
  differs by identifying the exact zero-call path in both Waystone test drivers, confirming that the existing invalid-secret-key rows do not reach SecKeyGen, and modeling the boundary mutants that pass all 103 rows and all point vectors.
pins:
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 191-197
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L191-L197
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 329-339
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L329-L339
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean
  blob: 6f7e5214068f05ca13903cb59fdc33bdf378f653
  lines: 335-389
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean#L335-L389
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/TestVectors.lean
  blob: e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d
  lines: 19-85
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/TestVectors.lean#L19-L85
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/lakefile.toml
  blob: 659e43c5d1bf82565fd1b788f74d0ebdd862653d
  lines: 3-10
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/lakefile.toml#L3-L10
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.csv
  blob: 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51
  lines: 1-104
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L1-L104
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py
  blob: 5b91ad92ab7d70f4cac26f214af90de07bf125da
  lines: 41-130
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py#L41-L130
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/Fast.v
  blob: e5b57923c1f3759df8f6654cfcceb2c570750a9f
  lines: 1-707
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/Fast.v#L1-L707
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Restricted.lean
  blob: f492ce3266351a9d9a11aaa102abc961030a3171
  lines: 391-395
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Restricted.lean#L391-L395
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Equivalence.lean
  blob: defa49219372a701b0352f7f885e711eb3b838c5
  lines: 624-626
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Equivalence.lean#L624-L626
links:
- type: about
  target: SPC-waystone-pr3-lean4-spec
- type: cites
  target: FND-196453
- type: cites
  target: FND-304631
- type: cites
  target: GRV-107022
- type: cites
  target: FND-169283
- type: cites
  target: FND-357943
- type: cites
  target: FND-357794
---

# TestVectors.lean never calls SecKeyGen, so its rejection boundary and encoding are untested under lake test

## What the text says

The BIP text's Secret Key Generation section (lines 193-197) says SecKeyGen takes a freshly generated uniformly random d in 0..2^521-1, fails if d = 0 or d >= n, and otherwise returns scalar_to_bytes(d). It also says lake test in the Lean 4 specification directory checks it against the test vectors (line 339).

## The issue

This is about the Lean 4 test driver, not the signing scheme. TestVectors.lean (lines 19-85) checks PubKey, Sign, Verify, BatchVerify, point_from_bytes and point_to_bytes, but never calls SecKeyGen. Rocq lemmas in test-vectors-to-rocq.py lines 57-130 cover the same functions, not SecKeyGen. The twelve invalid-secret-key rows (test-vectors.csv lines 93-104) encode 0, n, n+1 and 2^521-1, but TestVectors.lean feeds them to PubKey (line 37) and Sign (line 41), which do their own range checks. The boundary in Secp521r1Schnorr.lean lines 379-381 is never exercised.

## Does it matter

A SecKeyGen that removes fail if d = 0 or d >= n, weakens it to d > n, or returns a wrong encoding passes every test under lake test and the generated Rocq lemmas, since no test calls it. The proof of equivalence in Equivalence.lean lines 624-626 would reject a one-sided edit, but lake test does not run it and it compares two translations rather than expected values. The specification is correct today; the rejection and encoding rule is left untested.

## What would fix it

Add SecKeyGen checks in TestVectors.lean for d = 0 (none), d = 1 (some), d = n - 1 (some), d = n (none) and d = 2^521 - 1 (none), and matching lemmas in test-vectors-to-rocq.py.

## Words I introduce

test driver: the Lean file that lake test runs, namely TestVectors.lean. one-sided edit: changing only the Lean definition while the second form stays the same.

# TASK-166924 / LSE-412916 — `SecKeyGen` test coverage in the Waystone Lean 4 spec

**Answer:** Yes. `spec/lean4/TestVectors.lean` (lines 1-85) contains no call to
`Secp521r1Schnorr.SecKeyGen`, and neither does the Rocq vector translator
`spec/rocq/test-vectors-to-rocq.py` or `spec/rocq/Fast.v`. The pinned Lean
`SecKeyGen` at `spec/lean4/Secp521r1Schnorr.lean:379-381` therefore has zero
executable test coverage under `lake test`.

**Outcome:** `finding` — type `vector-gap`, claimed severity `informational`.

## Pinned source used

All citations are on `PIN-EXT-ext-waystone-pr3-secp521r1`
(`pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367`,
BitcoinWaystone/bips at `4e6529a7e412a38498730c7822c78ea8332fe367`). Blobs were
recomputed with `git hash-object`.

| Path (as `sources.txt` spells it) | Blob |
|---|---|
| `bip-schnorr-secp521r1.md` | `b80141c52cb872323be3912cfe3435a066ace341` |
| `bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean` | `6f7e5214068f05ca13903cb59fdc33bdf378f653` |
| `bip-schnorr-secp521r1/spec/lean4/TestVectors.lean` | `e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d` |
| `bip-schnorr-secp521r1/spec/lean4/lakefile.toml` | `659e43c5d1bf82565fd1b788f74d0ebdd862653d` |
| `bip-schnorr-secp521r1/test-vectors.csv` | `19e3b5c375ef343b4fcf527fca55dc70e9d5fa51` |
| `bip-schnorr-secp521r1/test-vectors.py` | `5077ba93a80ddb587c9e74561c02c623d599dc5b` |
| `bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py` | `5b91ad92ab7d70f4cac26f214af90de07bf125da` |
| `bip-schnorr-secp521r1/spec/rocq/Fast.v` | `e5b57923c1f3759df8f6654cfcceb2c570750a9f` |
| `bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Restricted.lean` | `f492ce3266351a9d9a11aaa102abc961030a3171` |
| `bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Equivalence.lean` | `defa49219372a701b0352f7f885e711eb3b838c5` |

## Requirement

`bip-schnorr-secp521r1.md:191-197` defines `SecKeyGen`:

- line 195: let `d` be a freshly generated uniformly random integer in `0..2^521-1`;
- line 196: fail if `d = 0` or `d >= n` (footnote `out-of-range` at line 502);
- line 197: return `scalar_to_bytes(d)`.

`bip-schnorr-secp521r1.md:337-339` says `lake test` in the Lean 4 directory
checks the formal specification against the test vectors. `lakefile.toml:3,10`
sets `testDriver = "test_vectors"` and `root = "TestVectors"`, so the executable
check is `TestVectors.lean`.

The Lean definition `spec/lean4/Secp521r1Schnorr.lean:377-381` matches the BIP:

```
/-- `SecKeyGen()`, where the caller supplies `d`, a freshly generated uniformly
    random integer in the range 0..2^521-1. -/
def SecKeyGen (d : Nat) : Option ByteArray := do
  fail if d = 0 ∨ d ≥ n
  return scalar_to_bytes d
```

`scalar_to_bytes` is at `Secp521r1Schnorr.lean:335-336`, with no range check of
its own.

## What the executable tests actually call

`spec/lean4/TestVectors.lean` (blob `e68c3c25...`):

- lines 19-22: `readRows` reads a CSV minus its header.
- lines 24-32: `main` defaults to `../../test-vectors.csv` and
  `../../point-test-vectors.csv`; loops over signature rows.
- lines 35-45: when `pk == ""` (invalid secret key), it checks
  `PubKey (unhex sk) = none` at line 37 and `Sign ... = none` for
  `xSHA256`, `cxof_cshake128`, `cxof_shake128` at line 41.
- lines 47-60: for rows with a secret key and public key, it checks
  `PubKey` at line 47, `Sign` at line 54, `Verify` at line 58.
- lines 62-73: `BatchVerify` checks.
- lines 75-84: point vectors check `point_from_bytes` and `point_to_bytes`.

`SecKeyGen` does not occur anywhere in `TestVectors.lean` (grep and the Python
checker report 0 occurrences).

`spec/rocq/test-vectors-to-rocq.py` (blob `5b91ad92...`):

- lines 41-51: `compute_fast` matches `point_from_bytes`, `PubKey`, `Verify`,
  `Sign`, `Sign_with`, `BatchVerify`; no `SecKeyGen` case.
- lines 57-130: `main` emits only `PubKey`, `Sign`, `Sign_with`, `Verify`,
  `BatchVerify`, and `point_from_bytes`/`point_to_bytes` lemmas; no
  `SecKeyGen` lemma.

`spec/rocq/Fast.v` (blob `e5b57923...`) has 0 `SecKeyGen` occurrences.

So neither `lake test` nor the generated Rocq vector lemmas call `SecKeyGen`.

## CSV contents and why existing invalid rows do not cover `SecKeyGen`

`test-vectors.csv` (blob `19e3b5c3...`, lines 1-104) has 103 data rows:

- 66 signing rows (valid secret key and public key);
- 12 invalid-secret-key rows, lines 93-104 (`pk` empty);
- 25 verify-only rows (`sk` empty, `pk` present).

The invalid-secret-key rows at lines 93-96 encode:

- line 93: `d = 0`;
- line 94: `d = n`;
- line 95: `d = n + 1`;
- line 96: `d = 2^521 - 1` (= p);
- lines 97-104: eight secret keys with invalid header bits or a public key as
  the secret key.

These encoded keys are passed by `TestVectors.lean:37,41` to `PubKey` and `Sign`,
which call `scalar_from_bytes_nonzero_checked` (`Secp521r1Schnorr.lean:354-369`)
and enforce their own range check. They are never passed to `SecKeyGen`. Thus a
change to `SecKeyGen`'s check is invisible to the invalid-key rows.

No signing row has `d = 1`. Three signing rows have `d = n - 1`, again passed
only to `PubKey` and `Sign`. Even if a test row had `d = 1`, it would not test
`SecKeyGen` unless the harness calls `SecKeyGen` with it.

## Plausible wrong versions that pass all tests

The clean-room checker `verify_seckeygen_coverage.py` (in the work folder)
models the Lean definition and two mutants on the five cases the lead names:

| Input | Spec `SecKeyGen` | Check removed | Bound changed to `d > n` |
|---|---|---|---|
| `d = 0` | none | some (encodes 0) | none |
| `d = 1` | some | some | some |
| `d = n - 1` | some | some | some |
| `d = n` | none | some (encodes n) | some (accepts n) |
| `d = 2^521 - 1` | none | some (encodes p) | none |

Other plausible wrong versions also pass every existing test: replacing
`scalar_to_bytes d` by a wrong encoding, returning `some` unconditionally, or
encoding `d` as an ordinary 66-byte big-endian integer. None of these is called
by `TestVectors.lean` or `test-vectors-to-rocq.py`, so all 103 CSV rows and all
point rows still pass.

## The separate formal equivalence proof

`proofs/rocq-lean4-equiv/Restricted.lean:391-395` repeats the same `SecKeyGen`
definition on the restricted form. `Equivalence.lean:624-626` proves

```
theorem SecKeyGen_eq (d : Nat) :
    (SecKeyGen d).map (·.data.toList) = Restricted.SecKeyGen d
```

A one-sided Lean-only edit to `SecKeyGen` (for example removing its range
check) would fail this proof build. However:

- `lake test` as configured by `spec/lean4/lakefile.toml` builds/runs
  `TestVectors`, not `proofs/rocq-lean4-equiv`;
- the theorem relates two formal translations to each other; it does not supply
  a BIP-derived expected accept/reject or encoding result in the executable
  vector harness;
- an implementation or both translations changed together would not be caught
  by the equivalence proof, and the published vectors would still not exercise
  `SecKeyGen`.

The executable test gap under `lake test` therefore remains. This is recorded
in the answer so a reviewer does not overstate the gap.

## Severity

`informational`, per `policy/severity.yaml`: a concrete test-coverage defect in
a pinned upstream specification that leaves a specified requirement untested.
The pinned Lean definition is correct today and no pinned implementation is
known wrong, so no runtime consequence supports `low` or higher. It is not
`trivial` because the BIP text at lines 193-197 explicitly requires the
`d = 0`/`d >= n` rejection and the `scalar_to_bytes(d)` return, and a plausible
wrong version passes every existing test.

## Prior art checked

- `context/records/`: FND-092687 (accepted), FND-158510 (accepted), FND-169283
  (refuted/trivial), FND-196453 (accepted), FND-208621, FND-304631 (accepted).
  FND-196453 is a related vector gap on the hashstone BIP CSV (missing d=1 and
  no out-of-range rows); FND-304631 is the same zero-test-caller pattern for
  `p521_scalar_is_one` in libsecp521r1. Neither is this Waystone target or
  `SecKeyGen`.
- `graveyard/GRV-107022.md`: null result on Waystone bare 67-byte
  P-521 script keys; unrelated.
- `/data/repo` search found no finding on `SPC-waystone-pr3-lean4-spec` or on
  Waystone `SecKeyGen` / `TestVectors.lean`.
- `context/similar.md` lists FND-304631, FND-169283, FND-196453, FND-092687,
  FND-158510, FND-208621 and others as similar wording only; no exact duplicate.

## Reproduction

`verify_seckeygen_coverage.py` (Python 3 stdlib only, run as
`python3 -I verify_seckeygen_coverage.py` in `the work folder`):

- counts algorithm references in `TestVectors.lean`, `test-vectors-to-rocq.py`,
  and `Fast.v` (all `SecKeyGen` counts are 0);
- prints `lakefile.toml`'s test driver configuration;
- lists every `SecKeyGen` occurrence in the pinned subdirectory (only
  definitions and the equivalence proof);
- parses `test-vectors.csv` and reports 103 rows = 66 signing + 12
  invalid-secret-key + 25 verify-only, with decoded invalid keys 0, n, n+1,
  p and no signing key `d = 1`;
- models spec and mutants on the five cases above.

No Lean/Rocq toolchain was available (`which lean lake` returned nothing); no
upstream code was executed. `test_network: none`.


## Script verify_seckeygen_coverage.py

```python
#!/usr/bin/env python3
"""Check whether the pinned Lean/Rocq test harnesses call SecKeyGen,
and model the BIP boundary cases versus plausible mutants."""
import csv, os, re, sys

ROOT = "pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367"
BASE = os.path.join(ROOT, "bip-schnorr-secp521r1")

n = 0x01FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
p = 2**521 - 1

def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()

# 1. Direct calls in the executable test drivers and helper files.
lean_test = read(os.path.join(BASE, "spec/lean4/TestVectors.lean"))
rocq_gen = read(os.path.join(BASE, "spec/rocq/test-vectors-to-rocq.py"))
fast_v = read(os.path.join(BASE, "spec/rocq/Fast.v"))
lakefile = read(os.path.join(BASE, "spec/lean4/lakefile.toml"))

print("=== Driver references to the algorithm names ===")
for label, text in [("TestVectors.lean", lean_test),
                    ("test-vectors-to-rocq.py", rocq_gen),
                    ("Fast.v", fast_v)]:
    for name in ["SecKeyGen", "PubKey", "Sign", "Verify", "BatchVerify"]:
        # word-ish count; ignore Lean definition names inside comments not relevant here
        cnt = len(re.findall(r'\b' + name + r'\b', text))
        print(f"{label:26s} {name:11s} {cnt}")
    assert "SecKeyGen" not in text, label

print("\n=== Lean lake test driver ===")
for line in lakefile.splitlines():
    if line.strip():
        print(line)

# What functions TestVectors.lean calls (all identifiers after 'Secp521r1Schnorr' open)
print("\n=== TestVectors.lean explicit calls in main ===")
for i, line in enumerate(lean_test.splitlines(), 1):
    for name in ["SecKeyGen", "PubKey", "Sign", "Verify", "BatchVerify", "point_from_bytes", "point_to_bytes"]:
        if re.search(r'\b' + name + r'\b', line):
            print(f"L{i}: {line.strip()}")

# 2. Inspect all references to SecKeyGen across the pinned subdirectory.
print("\n=== Every SecKeyGen reference in the pinned subdirectory ===")
for dirpath, _, files in os.walk(BASE):
    for fn in sorted(files):
        fp = os.path.join(dirpath, fn)
        try:
            text = read(fp)
        except UnicodeDecodeError:
            continue
        for i, line in enumerate(text.splitlines(), 1):
            if "SecKeyGen" in line:
                rel = os.path.relpath(fp, ROOT)
                print(f"{rel}:{i}: {line.strip()[:140]}")

# 3. CSV rows: show invalid secret keys and check d=1 presence.
print("\n=== CSV secret-key rows ===")
rows = list(csv.reader(open(os.path.join(BASE, "test-vectors.csv"), newline="")))[1:]
print("total data rows:", len(rows))
signing = [r for r in rows if r[1] != "" and r[2] != ""]
invalid_sk = [r for r in rows if r[1] != "" and r[2] == ""]
verify_only = [r for r in rows if r[1] == "" and r[2] != ""]
print("signing rows:", len(signing), "invalid-secret-key rows:", len(invalid_sk), "verify-only rows:", len(verify_only))
def decode_sk(hexs):
    b = bytes.fromhex(hexs)
    h = b[0]
    if h not in (16, 20):
        return None
    return ((h - 16)//4) * 2**520 + int.from_bytes(b[1:], "big")
vals = []
for r in signing:
    d = decode_sk(r[1])
    vals.append(d)
print("signing d values == 1:", [d for d in vals if d == 1])
print("signing d values == n-1:", [d for d in vals if d == n-1])
for r in invalid_sk:
    d = decode_sk(r[1])
    print(f"invalid row {r[0].rjust(3)}: d={d if d is None else (hex(d) if d > 2**64 else d)} comment={r[8][:80]}")

# 4. Model SecKeyGen (BIP lines 193-197) on the five lead cases.
def scalar_to_bytes(d):
    # Lean lines 335-336 / BIP scalar_to_bytes, with no range check of its own
    return bytes([16 + 4 * (d >> 520)]) + (d % 2**520).to_bytes(65, "big")

def spec(d):
    if d == 0 or d >= n:
        return None
    return scalar_to_bytes(d)

def mutant_drop(d):
    return scalar_to_bytes(d)   # check removed

def mutant_gt(d):
    if d == 0 or d > n:
        return None
    return scalar_to_bytes(d)   # d = n accepted

cases = [("d=0", 0), ("d=1", 1), ("d=n-1", n-1), ("d=n", n), ("d=2^521-1", p)]
print("\n=== SecKeyGen expected vs mutants ===")
for label, d in cases:
    s = spec(d)
    md = mutant_drop(d)
    mg = mutant_gt(d)
    print(f"{label:12s} spec={'none' if s is None else 'some('+s[:2].hex()+'...)' :>16s} "
          f"drop={'none' if md is None else 'some'} gt={'none' if mg is None else 'some'}")
    if label in ("d=0", "d=n", "d=2^521-1"):
        assert s is None and md is not None
        assert (mg is not None) == (label == "d=n")
    else:
        assert s is not None and md is not None and mg is not None
print("\nNo call to SecKeyGen in TestVectors.lean or test-vectors-to-rocq.py; mutants return Some where BIP requires failure.")
```

## Records on this target

Added by the operator's tooling on 2026-12-31: FND-357943 and FND-357794 are earlier records on this target. This record was written without them and is not compared with them here.
