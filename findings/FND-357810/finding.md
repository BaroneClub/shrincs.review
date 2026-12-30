---
id: FND-357810
type: finding
title: Batch verification tests do not catch omitting the signature s < n check
summary: The secp521r1 Schnorr BIP requires BatchVerify to reject s >= n through sig_from_bytes and scalar_from_bytes_checked. Published vectors and formal batch checks still pass if a batch verifier omits that check; an allowed zero randomizer on invalid vector 82 exposes the difference.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-30'
updated: '2026-12-30'
license: MIT
baseline: R4
task: TASK-166449
lease: LSE-409425
finding_type: vector-gap
claim: 'The secp521r1 Schnorr BIP requires BatchVerify to decode each signature via sig_from_bytes and scalar_from_bytes_checked, rejecting s_i >= n before the equation (lines 172, 188, 307). However, every published signature vector and formal BatchVerify check still passes if a batch verifier omits that range check: only vector 82 has s_i >= n, its equation fails independently, and formal tests use only a non-zero randomizer; with the allowed randomizer a_2 = 0, omitting the check accepts vector 82 in a two-item batch where the specification requires rejection.'
targets:
- SPC-waystone-pr3-sign-verify-batch
- CON-bitcoin-waystone
claimed_severity: informational
assumptions:
- Evaluated at pinned BitcoinWaystone/bips commit 4e6529a7e412a38498730c7822c78ea8332fe367; blob hashes recomputed with git hash-object match the listed files.
- The formal Lean and Rocq BatchVerify interfaces take explicit randomizer lists without restricting entries to non-zero; the BIP text permits a_i in 0..2^128-1, so a zero randomizer is an allowed test input.
- Clean-room Python 3 stdlib affine P-521 arithmetic was used; no pinned upstream code was imported or executed, and no Lean/Rocq proof was compiled.
evidence: 'Source: bip-schnorr-secp521r1.md (blob b80141c5) L167-173 scalar_from_bytes_checked fails s>=n; L182-189 sig_from_bytes calls it; L295-316 BatchVerify calls sig_from_bytes at L307 and permits randomizers 0..2^128-1 at L304. test-vectors.csv (blob 19e3b5c3) has 91 signature rows; only vector 82 (line 84, s = n) has s >= n. test-vectors.py (blob 5077ba93) L232-239 explains why single-signature vectors cannot fail a missing range check. Formal specs Secp521r1Schnorr.lean (blob 6f7e5214) L354-373,441-456 and Secp521r1Schnorr.v (blob aaf2c527) L462-481,552-577 decode with sig_from_bytes; TestVectors.lean (blob e68c3c25) L62-74 and test-vectors-to-rocq.py (blob 5b91ad92) L35-37,97-110 test invalid rows only with randomizers(1)[0] = 311660050768162412007412831791921762585, non-zero. Scripts/check: check_pr3.py computed 2^521-n = 657877501894328237357444332315020117536923257219387276263472201219398408051703 (259 bits; fraction of valid scalars (2^521-n)/n ~ 2^-262.49) and confirmed parsed
  encodings n, n+1, 2^521-1 fail the checked parser. check_row82.py showed row 82 has s=n, s*G=O, R+eP non-infinity, so removing the check still rejects single verification. verify_test_gap.py showed row 82 with a_2=0: checked BatchVerify false, unchecked mutant true; with the formal nonzero randomizer both false; all 90 other signature rows have s<n.'
finder_confidence: 0.93
prior_art: No prior record targets SPC-waystone-pr3-sign-verify-batch or this Waystone test gap (searched /data/repo findings and graveyard). Related records FND-090032 and FND-104686 concern omission of s<n in archived P-521 batch-soundness claims for the node (PIN-R4-net-node), not the Waystone PR 3 text or tests; FND-196274 concerns omitted weight independence in hashstone bip-p521-schnorr.md; FND-193436 records absence of batch vectors in that different hashstone specification. This check adds the Waystone BatchVerify decode requirement and a concrete zero-randomizer witness on existing vector 82.
pins:
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 144-154
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L144-L154
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 167-173
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L167-L173
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 182-189
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L182-L189
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 295-316
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L295-L316
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 303-304
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L303-L304
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 315-316
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L315-L316
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.csv
  blob: 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51
  lines: '2'
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L2
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.csv
  blob: 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51
  lines: '84'
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L84
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.py
  blob: 5077ba93a80ddb587c9e74561c02c623d599dc5b
  lines: 232-239
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.py#L232-L239
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean
  blob: 6f7e5214068f05ca13903cb59fdc33bdf378f653
  lines: 354-373
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean#L354-L373
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean
  blob: 6f7e5214068f05ca13903cb59fdc33bdf378f653
  lines: 441-456
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean#L441-L456
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/TestVectors.lean
  blob: e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d
  lines: 62-74
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/TestVectors.lean#L62-L74
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v
  blob: aaf2c527dfb18a65ebb5b352f79c331d08886204
  lines: 462-481
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v#L462-L481
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v
  blob: aaf2c527dfb18a65ebb5b352f79c331d08886204
  lines: 552-577
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v#L552-L577
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py
  blob: 5b91ad92ab7d70f4cac26f214af90de07bf125da
  lines: 35-37
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py#L35-L37
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py
  blob: 5b91ad92ab7d70f4cac26f214af90de07bf125da
  lines: 97-110
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py#L97-L110
links:
- type: about
  target: SPC-waystone-pr3-sign-verify-batch
- type: cites
  target: FND-090032
- type: cites
  target: FND-104686
- type: cites
  target: FND-196274
- type: cites
  target: FND-193436
---

# Batch verification tests do not catch omitting the signature s < n check

## What the text says

The BIP has scalar_from_bytes_checked reject scalars at least n (lines 167-173), sig_from_bytes fail if that check fails (lines 182-189), and BatchVerify decode signatures through sig_from_bytes (lines 305-308), rejecting s_i in n..2^521-1 before the equation.

## The issue

This is a test-coverage defect, not a missing check in the text. Only vector 82, "s is equal to the curve order" (test-vectors.csv line 84), has decoded s >= n. Its single-signature test fails the equation without the check, and formal batch checks pair it with a non-zero randomizer where the equation also fails. The other 90 signatures have s < n. A BatchVerify parsing raw 521-bit scalars without the check passes all published vectors and formal batch checks.

## Does it matter

The BIP requires BatchVerify to call sig_from_bytes and fail if it fails, because scalar_from_bytes_checked says "fail if s ≥ n" (lines 172-173, 307). A batch verifier omitting the check passes every existing test yet accepts invalid vector 82 in a two-item batch with allowed randomizer a_2 = 0 (lines 303-304), and accepts the alias (R, s+n) when s < 2^521-n where individual verification rejects both. Implementers can therefore ship a batch verifier that disagrees with single verification.

## What would fix it

Add a batch test using existing vector 82 with an explicit zero randomizer, expecting rejection at decoding, and direct checks that scalar_from_bytes_checked rejects n, n+1 and 2^521-1. No low-s signature is needed.

## Words I introduce

Test-coverage defect: a specified requirement that no published test distinguishes from a changed requirement. Alias: a second byte encoding of a signature whose scalar differs by n.

# Working notes for LSE-409425 (TASK-166449)

## Question and verdict

Lead question: consensus-splitting malleability if `BatchVerify` skips per-item
`s_i < n` before reducing `(s_1 + sum a_i*s_i) mod n`; specifically whether a
valid signature with `0 <= s_i < 2^521 - n` can be replaced by
`(R_i, s_i + n)` (bit 520 set, still 521 bits) and accepted by batch
verification while single verification rejects it deterministically.

Verdict: **finding, informational, vector-gap**. The pinned secp521r1 Schnorr
BIP does **not** skip the check: `BatchVerify` calls `sig_from_bytes`, which
calls `scalar_from_bytes_checked`, which fails for `s >= n`. Thus the stated
text's `BatchVerify` rejects the `s_i + n` alias before evaluating the equation.
The concrete defect is that the pinned test assets do not distinguish enforcing
that check from omitting it in the batch parser. Every published signature
vector and formal `BatchVerify` check still passes if a batch verifier parses
raw 521-bit scalars without the `s < n` check, and an allowed zero randomizer
on existing invalid vector 82 exposes the difference immediately.

## Pinned files consulted

All under `pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367`
(`PIN-EXT-ext-waystone-pr3-secp521r1`):

- `bip-schnorr-secp521r1.md`, blob `b80141c52cb872323be3912cfe3435a066ace341`
  - L144-154 `sig_to_bytes` and the unique-encoding statement.
  - L167-173 `scalar_from_bytes_checked`: reconstructs 521-bit scalar from
    header bits 2 and 4, then `fail if s >= n`.
  - L182-189 `sig_from_bytes`: splits 131-byte signature, calls
    `point_from_bytes` and `scalar_from_bytes_checked`.
  - L295-316 `BatchVerify`: L304 randomizers in `0..2^128-1`; L307
    `(R_i, s_i) = sig_from_bytes(sig_i); fail if that fails`; L309 equation;
    L315-316 batch/single agreement and negligible failure statement.
- `bip-schnorr-secp521r1/reference.py`, blob `f72163cf3874a793a030723451eb064e5e990e71`
  - L116-124 same checked scalar decoder; L132-141 `sig_from_bytes`. No
    `BatchVerify` function in the reference implementation.
- `bip-schnorr-secp521r1/test-vectors.csv`, blob `19e3b5c375ef343b4fcf527fca55dc70e9d5fa51`
  - 103 rows total; 91 rows carry signatures. Only row index 82 (line 84,
    `s is equal to the curve order`, FALSE) has decoded `s >= n`, namely
    `s = n`. Every other signature row has `s < n`.
  - Row index 0 (line 2) is a valid signature used in formal batch checks.
- `bip-schnorr-secp521r1/test-vectors.py`, blob `5077ba93a80ddb587c9e74561c02c623d599dc5b`
  - L232-239 comment says whole-signature invalid vectors for missing checks
    on R and s cannot fail a verifier that merely omits those checks, and
    creates `s = n` at L239. This explains single-signature coverage only;
    it does not explain why batch tests never use the zero weight that lets a
    parse failure be observed while masking the equation residual.
- `bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean`, blob
  `6f7e5214068f05ca13903cb59fdc33bdf378f653`
  - L354-373 `scalar_from_bytes_checked` / `sig_from_bytes`; L441-456
    `BatchVerify` takes explicit randomizer array `a`, decodes each signature
    with `sig_from_bytes`, then accumulates `s := s + a[i]*s_i`.
- `bip-schnorr-secp521r1/spec/lean4/TestVectors.lean`, blob
  `e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d`
  - L62-74: checks BatchVerify for all valid rows and for each invalid row
    paired with valid row 0 using `randomizers 1`; `randomizers` returns
    `SHA256(int_to_bytes i 4) mod 2^128`. For i=0 this is
    `311660050768162412007412831791921762585`, non-zero.
- `bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v`, blob
  `aaf2c527dfb18a65ebb5b352f79c331d08886204`
  - L462-481 same checked scalar/signature decoding; L552-577 `batch_step`
    uses `sig_from_bytes`, caller supplies `a`; no range restriction on `a`.
- `bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py`, blob
  `5b91ad92ab7d70f4cac26f214af90de07bf125da`
  - L35-37 defines `randomizers`; L97-110 emits one BatchVerify lemma per
    invalid vector, always with `randomizers 1` (non-zero).
- `bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Restricted.lean`, blob
  `f492ce3266351a9d9a11aaa102abc961030a3171`
  - L368-387, L451-471 same checked decode and batch accumulation.

Other pins checked for absence of a batch implementation: `PIN-R4-net-node`
(`src/crypto/p521.cpp`, `doc/p2mr-pqc.md`, no batch verifier in tree),
`PIN-EXT-ext-libsecp521r1` (no batch verifier), and pinned Waystone
`reference.py` (single verify only).

## Arithmetic checked

`check_pr3.py` (Python stdlib, exact integers):

- `p = 2^521 - 1`.
- `2^521 - n = 657877501894328237357444332315020117536923257219387276263472201219398408051703`
  = `0x5ae79787c40d069948033feb708f65a2fc44a36477663b851449048e16ec79bf7`,
  259 bits (`log2` ≈ 258.50628). Lead's "≈ 2^258.47 values" is slightly low
  but same magnitude; number of valid `s` with `s+n < 2^521` is `2^521-n`.
- Fraction of valid scalars with `s+n < 2^521` is `(2^521-n)/n` ≈ 9.58e-80
  = `2^-262.49`. So the alias exists mathematically for that range, but a
  random valid signature lands there only with probability ~2^-262.
- `2^520 < n`, so every `s+n` has bit 520 set; header bit 2 set.
- Only `k=1` alias fits in 521 bits; `2n > 2^521`.
- Reconstructed encodings of `n`, `n+1`, and `2^521-1` all fail the spec's
  `s >= n` condition in `scalar_from_bytes_checked`.

## Clean-room tests of existing vectors and mutants

`check_row82.py` (own affine P-521 arithmetic, constants copied from spec,
CSV parsed from pinned data; no upstream code imported/executed):

- Row 82 header byte `31`; R header `31 & 11 = 11`, scalar header
  `31 & 20 = 20`; decoded scalar is exactly `n`.
- Row 82: `s*G = O`, while `R + e*P` is not infinity. Therefore removing the
  `s < n` check from `sig_from_bytes` still makes single-signature verification
  return false on row 82.

`verify_test_gap.py` (same clean-room implementation; models both checked and
unchecked signature decoders and a two-item BatchVerify):

Output:

```
signature rows: 91 rows with raw s>=n: [('82', 'FALSE', 's is equal to the curve order', '0x1fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409')]
TestVectors.lean randomizers(1)[0] = 311660050768162412007412831791921762585 is zero? False
row0 Verify check=True: True
row82 Verify check=True: False check=False: False
BatchVerify [row0,row82] a2=test_nonzero check=True: False check=False: False
BatchVerify [row0,row82] a2=0 check=True: False check=False: True
scalar_from_bytes_checked(n) = None
scalar_from_bytes_checked(n+1) = None
scalar_from_bytes_checked(2^521-1) = None
```

Interpretation:

1. Removing the `s < n` check from the batch parser passes every existing
   single-signature vector: all valid rows have `s < n`, and every invalid row
   with `s < n` is unchanged. Row 82 (`s = n`) still fails the curve equation in
   single verification (`row82 Verify check=False: False`).
2. Removing the check also passes every formal BatchVerify test in both Lean
   and Rocq generation, because row 82 is paired with valid row 0 using the
   non-zero randomizer `311660050768162412007412831791921762585`; the row-82
   residual is non-zero and the batch equation fails anyway
   (`a2=test_nonzero check=False: False`).
3. With the allowed randomizer `a_2 = 0` (BIP L304 permits `0..2^128-1`), the
   specification's checked decoder still rejects row 82 at L307 (`check=True:
   False`), while the unchecked batch parser accepts the invalid signature
   (`check=False: True`). Thus an existing fixture plus an allowed input
   distinguishes the required check; no low-s valid signature is needed.
4. For a real valid signature whose `s < 2^521-n`, the unchecked batch parser
   would also accept `(R, s+n)` for every randomizer because `(s+n)G=sG` and
   the challenge excludes `s`, while single verification rejects at L188/L172.
   This is the lead's alias scenario; its trigger fraction among random valid
   signatures is ~2^-262, so no concrete low-s valid vector was constructed and
   none is needed for the test-coverage finding.

## Prior records checked

Read `context/records/FND-090032.md`, `FND-104686.md`, `FND-112374.md`,
`FND-115955.md`, `FND-196274.md`, `FND-303944.md`, plus context summaries.
Related prior findings concern:
- `FND-090032`, `FND-104686`: omissions of `s < n` in archived batch-soundness
  claims for the node (`PIN-R4-net-node`), not the Waystone PR 3 text/tests.
- `FND-196274`: missing independence of batch weights in hashstone
  `bip-p521-schnorr.md`, different pinned specification.
- `FND-193436` (searched in `/data/repo`): no batch verification vectors in the
  hashstone P-521 BIP; distinct specification from Waystone PR 3.
No prior record targets `SPC-waystone-pr3-sign-verify-batch` or reports a
Waystone test gap for the `s < n` signature decoder. `context/records/` and
duplicate search over `/data/repo` found none.

## Boundary

- Verified source text and both formal specifications encode the required
  `s < n` check at signature decoding; so the pinned text itself does not have
  the hypothesised skipped check or consensus split.
- Verified the existing vector/formal BatchVerify tests do not distinguish
  omission of that check, using exact arithmetic on the pinned CSV and the
  allowed zero randomizer input accepted by the formal `BatchVerify` interface.
- Did not run Lean/Rocq/coqc or upstream Python; the mutant model is our
  clean-room implementation of the two algorithms, checked against the pinned
  equations. No valid signature with `s < 2^521-n` was searched for (~2^262
  work), and none is required to establish the test-coverage defect.

## Submission corrections (round 2)

- The first four finding sections were shortened to fit the 40-250 word
  limit; detailed arithmetic and test results remain in this report.
- The finding stands under the test-coverage rule. The BIP text requires
  `BatchVerify` to decode each signature through `sig_from_bytes` and
  `scalar_from_bytes_checked`, which says "fail if s >= n" (lines 172-173,
  182-189, 307). The plausible wrong version is a `BatchVerify` that parses
  raw 521-bit scalars and omits the range check; it passes every published
  vector and every formal `BatchVerify` check, yet accepts invalid vector 82
  in a two-item batch with the allowed randomizer `a_2 = 0` and accepts the
  `(R, s+n)` alias when `s < 2^521-n`, changing accept/reject decisions fixed
  by the BIP.
- The earlier severity sentence about deployment absence and claiming no
  security consequence was removed. Severity rests on the informational
  test-coverage row and the concrete accept/reject divergence for
  implementers and test authors.


## Script check_pr3.py

```python
#!/usr/bin/env python3
import csv, os, math
base='pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1'
p=2**521-1
n=0x1FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
print('p=',p)
print('n=',hex(n))
print('2^521 - n =', 2**521 - n, 'hex', hex(2**521 - n))
print('bit_length(2^521-n)=', (2**521-n).bit_length())
print('log2 approx=', math.log2(2**521-n))
print('fraction of s in [0,n) with s+n<2^521 =', (2**521-n)/n, 'log2=', math.log2((2**521-n)/n))
print('n bit_length=', n.bit_length(), '2^520 < n ?', n > 2**520)
print('max 521-bit scalar m = 2^521-1; aliases s+k*n below 2^521 for k=1 only?', 2*n > 2**521)

def parse_sig_s(sig):
    # spec sig_from_bytes L182-189, scalar part L172
    h=sig[0]
    if not (24 <= h <= 31): return None, 'bad h'
    x=bytes([h & 20])+sig[66:131]
    hh=x[0]
    if hh not in (16,20): return None, 'bad s header'
    s = 2**520 * ((hh >> 2) & 1) + int.from_bytes(x[1:66], 'big')
    return s, None

# Parse CSV rows (handle quoted commas with csv)
with open(os.path.join(base,'test-vectors.csv'), newline='') as f:
    rows=list(csv.reader(f))
header=rows[0]
print('header', header)
print('num rows', len(rows)-1)
sig_ge_n=[]
for row in rows[1:]:
    idx, sk, pk, cxof, aux, msg, sig, result, comment = row
    if sig=='':
        continue
    sb=bytes.fromhex(sig)
    s,err=parse_sig_s(sb)
    # raw 521-bit value even if >=n
    if err is None and s>=n:
        sig_ge_n.append((idx,result,comment,s==n,s-n))
print('rows with parsed s>=n:', len(sig_ge_n))
for x in sig_ge_n:
    print(x[:4], 's-n bits=', x[4].bit_length())

# Check which rows have s in range where s+n fits 521 bits (none expected)
small_s=[]
for row in rows[1:]:
    idx, sk, pk, cxof, aux, msg, sig, result, comment = row
    if sig=='':
        continue
    s,err=parse_sig_s(bytes.fromhex(sig))
    if err is None and result=='TRUE' and s < 2**521 - n:
        small_s.append((idx, hex(s)))
print('TRUE rows with s<2^521-n:', small_s)

# Show example: take row 0 valid signature s and if s+n fits? report; and show scalar parser rejects arbitrary s+n encoding
row0=rows[1]
sb0=bytes.fromhex(row0[6])
s0,err=parse_sig_s(sb0)
print('row0 index',row0[0],'result',row0[7],'s0 bitlen',s0.bit_length(),'s0+n < 2^521?', s0+n < 2**521)
# Build alias s'=n (row82 scalar) etc
for name, val in [('n',n),('n+1',n+1),('2^521-1',2**521-1)]:
    # encode scalar_to_bytes-like raw header (bit520)
    hdr = 20 if (val>>520)&1 else 16
    sb = bytes([hdr]) + val.to_bytes(66,'big')[1:]
    s,err=parse_sig_s(bytes([24]) + b'\0'*65 + sb[1:]) if False else (None,None)
    # use scalar_from_bytes_checked directly
    h=20 if (val>>520)&1 else 16
    x=bytes([h])+val.to_bytes(66,'big')[1:]
    hh=x[0]
    sarr = 2**520*((hh>>2)&1)+int.from_bytes(x[1:66],'big')
    print(name, 'reconstruct', sarr==val, '>=n', sarr>=n, 'rejected by scalar_from_bytes_checked?', sarr>=n, 'bitlen', val.bit_length())
```


## Script check_row82.py

```python
#!/usr/bin/env python3
import csv,hashlib
base='pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1'
p=2**521-1
n=0x1FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
b=0x51953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00
G=(0xC6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66,
   0x11839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650)
def add(P,Q):
    if P is None:return Q
    if Q is None:return P
    x1,y1=P;x2,y2=Q
    if x1==x2 and y1!=y2:return None
    if P==Q:
        if y1==0:return None
        lam=((3*x1*x1-3)*pow(2*y1,-1,p))%p
    else:
        lam=((y2-y1)*pow(x2-x1,-1,p))%p
    x3=(lam*lam-x1-x2)%p
    return (x3,(lam*(x1-x3)-y1)%p)
def mul(P,k):
    R=None
    for i in range(k.bit_length()):
        if (k>>i)&1: R=add(R,P)
        P=add(P,P)
    return R
def intb(x): return int.from_bytes(x,'big')
def point_to_bytes(P):
    x,y=P
    return bytes([8+2*(y&1)+(x>>520)])+x.to_bytes(66,'big')[1:66]
def point_from_bytes(bts):
    if len(bts)!=66:return None
    h=bts[0]
    if h<8 or h>11:return None
    u=2**520*(h&1)+intb(bts[1:66])
    if u>=p:return None
    c=(pow(u,3,p)-3*u+b)%p
    y=pow(c,(p+1)//4,p)
    if (y*y)%p!=c:return None
    return (u, y if y%2==(h>>1)&1 else p-y)
def scalar_from_bytes(x, check=True):
    h=x[0]
    if h not in (16,20):return None
    s=2**520*((h>>2)&1)+intb(x[1:66])
    if check and s>=n:return None
    return s
def sig_from_bytes(bts, check=True):
    if len(bts)!=131:return None
    h=bts[0]
    if h<24 or h>31:return None
    R=point_from_bytes(bytes([h&11])+bts[1:66])
    s=scalar_from_bytes(bytes([h&20])+bts[66:131], check)
    if R is None or s is None:return None
    return R,s
def tagged(tag,msg):
    t=hashlib.sha256(tag.encode()).digest()
    return intb(hashlib.sha256(t+t+msg).digest())
rows=list(csv.reader(open(base+'/test-vectors.csv',newline='')))[1:]
# find row 82
row=[r for r in rows if r[0]=='82'][0]
pk,msg,sig=bytes.fromhex(row[2]),bytes.fromhex(row[5]),bytes.fromhex(row[6])
P=point_from_bytes(pk); Rb=bytes([sig[0]&11])+sig[1:66]; R=point_from_bytes(Rb)
e=tagged('secp521r1-schnorr/challenge', point_to_bytes(R)+point_to_bytes(P)+msg)
sv=scalar_from_bytes(bytes([sig[0]&20])+sig[66:131], check=False)
print('row82 header h=',sig[0],'s raw bitlen=',sv.bit_length(),'s==n?',sv==n)
# compute R + eP and sG
RHS=add(R,mul(P,e))
LHS0=mul(G,sv % n) # if unreduced/s=n, scalar mul mathematically zero
LHSn=mul(G,sv)
print('R + eP is infinity?',RHS is None)
print('sG (s=n) is infinity?',LHSn is None,'(s mod n)G infinity?',LHS0 is None)
print('mutant Verify with s<n check removed:', LHSn==RHS)
```


## Script verify_test_gap.py

```python
#!/usr/bin/env python3
"""Clean-room check of Waystone P-521 BatchVerify s<n parse check and test gap.
Uses only Python stdlib and pinned CSV data; does not import pinned code."""
import csv, hashlib
BASE='pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1'
p=2**521-1
n=0x1FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
b=0x51953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00
G=(0xC6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66,
   0x11839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650)
def add(P,Q):
    if P is None: return Q
    if Q is None: return P
    x1,y1=P; x2,y2=Q
    if x1==x2 and y1!=y2: return None
    if P==Q:
        if y1==0: return None
        lam=((3*x1*x1-3)*pow(2*y1,-1,p))%p
    else:
        lam=((y2-y1)*pow(x2-x1,-1,p))%p
    x3=(lam*lam-x1-x2)%p
    return (x3,(lam*(x1-x3)-y1)%p)
def mul(P,k):
    R=None
    # k may exceed n (e.g. sum); reduce by actual bits naturally; use exact repeated-add definition
    while k:
        if k&1: R=add(R,P)
        P=add(P,P); k>>=1
    return R
def intb(x): return int.from_bytes(x,'big')
def point_to_bytes(P):
    x,y=P
    return bytes([8+2*(y&1)+(x>>520)])+x.to_bytes(66,'big')[1:66]
def point_from_bytes(bts):
    if len(bts)!=66: return None
    h=bts[0]
    if h<8 or h>11: return None
    u=2**520*(h&1)+intb(bts[1:66])
    if u>=p: return None
    c=(pow(u,3,p)-3*u+b)%p
    y=pow(c,(p+1)//4,p)
    if (y*y)%p!=c: return None
    return (u, y if y%2==(h>>1)&1 else p-y)
def scalar_from_bytes_checked(x):
    if len(x)!=66: return None
    h=x[0]
    if h not in (16,20): return None
    s=2**520*((h>>2)&1)+intb(x[1:66])
    if s>=n: return None
    return s
def sig_from_bytes(bts, check=True):
    if len(bts)!=131: return None
    h=bts[0]
    if h<24 or h>31: return None
    R=point_from_bytes(bytes([h&11])+bts[1:66])
    if check:
        s=scalar_from_bytes_checked(bytes([h&20])+bts[66:131])
    else:
        hh=h&20
        if hh not in (16,20): s=None
        else: s=2**520*((hh>>2)&1)+intb(bts[66:131])
    if R is None or s is None: return None
    return R,s
def tagged(tag,msg):
    t=hashlib.sha256(tag.encode()).digest()
    return intb(hashlib.sha256(t+t+msg).digest())
def verify(pk,msg,sig,check=True):
    P=point_from_bytes(pk)
    dec=sig_from_bytes(sig,check)
    if P is None or dec is None: return False
    R,s=dec
    e=tagged('secp521r1-schnorr/challenge',point_to_bytes(R)+point_to_bytes(P)+msg)
    return mul(G,s)==add(R,mul(P,e))
def batchverify(items, a, check=True):
    # items: list (pk, msg, sig); a: list of u-1 randomizers (a1=1 prepended)
    if not (len(items)>=1 and len(a)+1==len(items)): return False
    weights=[1]+list(a)
    ssum=0; T=None
    for (pk,msg,sig),ai in zip(items,weights):
        P=point_from_bytes(pk); dec=sig_from_bytes(sig,check)
        if P is None or dec is None: return False
        R,s=dec
        e=tagged('secp521r1-schnorr/challenge',point_to_bytes(R)+point_to_bytes(P)+msg)
        ssum += ai*s
        T=add(add(T,mul(R,ai)),mul(P,ai*e))
    return mul(G,ssum)==T

rows=list(csv.reader(open(BASE+'/test-vectors.csv',newline='')))[1:]
sigrows=[r for r in rows if r[6]!='']
ge_n=[]
for r in sigrows:
    h=bytes.fromhex(r[6])[0]
    hh=h&20
    s=2**520*((hh>>2)&1)+intb(bytes.fromhex(r[6])[66:131])
    if s>=n: ge_n.append((r[0],r[7],r[8],hex(s)))
print('signature rows:',len(sigrows),'rows with raw s>=n:',ge_n)
row0=next(r for r in rows if r[0]=='0')
row82=next(r for r in rows if r[0]=='82')
item0=(bytes.fromhex(row0[2]),bytes.fromhex(row0[5]),bytes.fromhex(row0[6]))
item82=(bytes.fromhex(row82[2]),bytes.fromhex(row82[5]),bytes.fromhex(row82[6]))
r0=SHA=hashlib.sha256((0).to_bytes(4,'big')).digest()
a_test=intb(r0)%2**128
print('TestVectors.lean randomizers(1)[0] =',a_test,'is zero?',a_test==0)
print('row0 Verify check=True:',verify(*item0,True))
print('row82 Verify check=True:',verify(*item82,True),'check=False:',verify(*item82,False))
print('BatchVerify [row0,row82] a2=test_nonzero check=True:',batchverify([item0,item82],[a_test],True),
      'check=False:',batchverify([item0,item82],[a_test],False))
print('BatchVerify [row0,row82] a2=0 check=True:',batchverify([item0,item82],[0],True),
      'check=False:',batchverify([item0,item82],[0],False))
# show raw scalar n and n+1 rejected by checked parser
for val in (n,n+1,2**521-1):
    hdr=20 if (val>>520)&1 else 16
    enc=bytes([hdr])+val.to_bytes(66,'big')[1:]
    print('scalar_from_bytes_checked(%s) ='%val, scalar_from_bytes_checked(enc))
```
