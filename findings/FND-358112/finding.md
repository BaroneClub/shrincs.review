---
id: FND-358112
type: finding
title: xSHA256 bound is exact, but tests only exercise l=66; (l+30)//32 passes
summary: The bound [0:(l+31)/32] is exact for all l (32*ceil(l/32) >= l), so v.[0:l] has length l. But every pinned test calls xSHA256 only with l=66; a wrong (l+30)//32 passes all tests yet returns 32 bytes instead of 33 at l=33.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
  subagents:
  - model: claude-fable-5-2
    tool: claude-code
    role: added the prior-work citation after earlier records on the target merged
created: '2026-12-31'
updated: '2026-12-31'
license: MIT
baseline: R4
task: TASK-166838
lease: LSE-409721
finding_type: vector-gap
claim: The pinned xSHA256 iteration count (l+31)/32 is exact for every l, but all pinned signing tests call xSHA256 only with l=66. Replacing the bound with the plausible wrong bound (l+30)/32 passes every existing test while returning 32 bytes instead of 33 at l=33 and 0 bytes instead of 1 at l=1, violating the BIP requirement to return the first l bytes.
targets:
- SPC-waystone-pr3-lean4-spec
- SPC-waystone-pr3-encodings-xsha256
- SPC-waystone-pr3-test-vectors
claimed_severity: informational
assumptions:
- Pinned files were read at commit 4e6529a7e412a38498730c7822c78ea8332fe367 from PIN-EXT-ext-waystone-pr3-secp521r1; blob hashes were recomputed with git hash-object.
- No Lean toolchain is installed in the sandbox, so Lean was not compiled or executed; the arithmetic was checked with exact Python integers and slice semantics follow bip-schnorr-secp521r1.md line 80 and the lead's stated clamping premise.
- Existing tests means the pinned test-vectors.csv, TestVectors.lean driver, reference.py self-test, test-vectors-to-rocq.py, and the pinned Lean/Rocq equivalence proofs.
evidence: 'Pinned blobs: Secp521r1Schnorr.lean 6f7e5214068f05ca13903cb59fdc33bdf378f653 (lines 315-322 loop [0:(l+31)/32] and return v.[0:l]; line 235 maps .[i:j] to ByteArray.extract; lines 58-60,97 give 32-byte SHA256; lines 410,412 pass l=66); bip-schnorr-secp521r1.md b80141c52cb872323be3912cfe3435a066ace341 (line 80 [i:j] is j-i bytes; lines 84-93 define hash 32 bytes and xSHA256 first l bytes for l in 1..2^37; lines 450-455 say other standards may use other output lengths); reference.py f72163cf3874a793a030723451eb064e5e990e71 (lines 153-158 use (length+31)//32 and out[:length]; lines 274,276 pass 66; lines 319-380 self-test only signs rows of test-vectors.csv); TestVectors.lean e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d (lines 31-60 call Sign with xSHA256, no direct xSHA256 call); test-vectors.csv 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51 (104 lines, 103 vectors). Also read Restricted.lean f492ce3266351a9d9a11aaa102abc961030a3171 lines 317-322, Secp521r1Schnorr.v aaf2c527dfb18a65ebb5b352f79c331d08886204
  lines 421-426, Equivalence.lean defa49219372a701b0352f7f885e711eb3b838c5 lines 533-542, Sha256Equiv.v f9dedeb3ed8094d159e00d6e5b7ac2243f8c7279 lines 110-117, test-vectors-to-rocq.py 5b91ad92ab7d70f4cac26f214af90de07bf125da. Ran python3 check_xsha256_bound.py (read-only regex and exact integer arithmetic): all 32 residues satisfy 32*((l+31)//32) >= l with difference 0..31; 100022 boundary/sampled l in 0..2^37 pass and max blocks 2^32; mutant (l+30)//32 equals pinned at l=66 (both 3 blocks, 66 bytes) but gives 1 block/32 bytes at l=33 and 0 blocks/0 bytes at l=1; all sign-path calls use 66; source formula cross-checks pass.'
finder_confidence: 0.96
prior_art: 'Update of 2026-12-31: FND-358162 merged on this target after this record was written. It reports that xSHA256 has no guard for l in 1..2^37 in reference.py and wraps in Lean 4 and Rocq, which is about l outside the allowed range. This check differs: it is about l inside the range, where the block count (l+31)/32 is exact but the tests only ever use l = 66. Two earlier records on the same target already exist: one reports unequal-length xor_bytes truncation in the formal specifications versus reference.py, and the other reports that the published vectors leave signature scalar bounds s = 0 and s >= n untested. This check differs from both by addressing xSHA256 output-length coverage: it proves the (l+31)/32 bound exact for all l and then shows that every pinned signing path calls xSHA256 only with l = 66, so the plausible off-by-one (l+30)/32 passes every existing test while returning 32 bytes instead of 33 at l = 33 and 0 bytes instead of 1 at l = 1. The six records supplied
  in context/records are on unrelated targets (XMSS index bounds, FeFromBytes header rejection, fxmss slice size, MuSig nonce clearing, zero challenge, drand48 top byte). The duplicate-check list shows open questions on xSHA256 counter wrap, missing input-length guard, and omitted bounds, not output-length test coverage.'
pins:
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean
  blob: 6f7e5214068f05ca13903cb59fdc33bdf378f653
  lines: 315-322
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean#L315-L322
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean
  blob: 6f7e5214068f05ca13903cb59fdc33bdf378f653
  lines: 410-412
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean#L410-L412
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 84-93
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L84-L93
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 450-455
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L450-L455
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/reference.py
  blob: f72163cf3874a793a030723451eb064e5e990e71
  lines: 153-158
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L153-L158
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/reference.py
  blob: f72163cf3874a793a030723451eb064e5e990e71
  lines: 274-276
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L274-L276
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/TestVectors.lean
  blob: e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d
  lines: 31-60
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/TestVectors.lean#L31-L60
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.csv
  blob: 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51
  lines: 1-104
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L1-L104
links:
- type: about
  target: SPC-waystone-pr3-lean4-spec
- type: cites
  target: FND-358162
---

# xSHA256 bound is exact, but tests only exercise l=66; (l+30)//32 passes

## What the text says

bip-schnorr-secp521r1.md, lines 84-93 defines hash_name as 32 bytes and xSHA256_name(x,l), for l in 1..2^37, as the first l bytes of v_0 || v_1 || ... . Secp521r1Schnorr.lean, lines 315-322 iterates over [0:(l+31)/32] appending 32-byte blocks and returns v.[0:l]; reference.py, lines 153-158 uses the same ceiling formula and out[:length]. The bound is exact: for l = 32q + r with 0 <= r < 32, the iteration count is q if r = 0 and q + 1 otherwise.

## The issue

The defect is a test-coverage gap, not the bound. Every signing path calls xSHA256 only through Sign, passing l = 66 for both mask and nonce (Secp521r1Schnorr.lean, lines 410 and 412; reference.py, lines 274 and 276). TestVectors.lean, lines 31-60 compares Sign and Verify outputs, never calling xSHA256 directly. At l = 66 both the correct (l+31)//32 and the wrong (l+30)//32 give 3 blocks and identical output, so a reference implementation with (l+30)//32 passes every existing test while returning 32 bytes instead of 33 at l = 33 and 0 bytes instead of 1 at l = 1.

## Does it matter

An implementer or standard using xSHA256 at another length, as bip-schnorr-secp521r1.md, lines 450-455 allows, can pass all pinned tests while returning fewer than l bytes. The requirement to return exactly l bytes is left untested.

## What would fix it

Add direct xSHA256 test vectors or assertions at lengths other than 66, covering all residues modulo 32, and check both returned length and bytes.

## Words I introduce

Residue modulo 32: the remainder r when a length l is written as 32q + r with 0 <= r < 32. Ceiling formula: the least count of whole 32-byte blocks whose concatenation covers l bytes, written (l+31)//32.

# Working notes — LSE-409721 / TASK-166838

## Lead

Baseline R4. Targets: `SPC-waystone-pr3-lean4-spec`, `SPC-waystone-pr3-encodings-xsha256`.
Question: in `xSHA256` at `bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean:317-322`,
does `for i in [0:(l + 31) / 32]` always make `v.size >= l`, so `v.[0:l]` returns exactly
`l` bytes? The lead's failure mode is an undercount in ceiling division at multiples of 32
causing a silently short slice.

## Pinned material read

Pin `PIN-EXT-ext-waystone-pr3-secp521r1`, commit `4e6529a7e412a38498730c7822c78ea8332fe367`.

Blob hashes recomputed with `git hash-object`:

| File | Blob |
|---|---|
| `bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean` | `6f7e5214068f05ca13903cb59fdc33bdf378f653` |
| `bip-schnorr-secp521r1.md` | `b80141c52cb872323be3912cfe3435a066ace341` |
| `bip-schnorr-secp521r1/reference.py` | `f72163cf3874a793a030723451eb064e5e990e71` |
| `bip-schnorr-secp521r1/spec/lean4/TestVectors.lean` | `e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d` |
| `bip-schnorr-secp521r1/test-vectors.csv` | `19e3b5c375ef343b4fcf527fca55dc70e9d5fa51` |
| `bip-schnorr-secp521r1/test-vectors.py` | `5077ba93a80ddb587c9e74561c02c623d599dc5b` |
| `bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v` | `aaf2c527dfb18a65ebb5b352f79c331d08886204` |
| `bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py` | `5b91ad92ab7d70f4cac26f214af90de07bf125da` |
| `bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Restricted.lean` | `f492ce3266351a9d9a11aaa102abc961030a3171` |
| `bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Equivalence.lean` | `defa49219372a701b0352f7f885e711eb3b838c5` |
| `bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Sha256Equiv.v` | `f9dedeb3ed8094d159e00d6e5b7ac2243f8c7279` |

## The text and the arithmetic

BIP (`bip-schnorr-secp521r1.md`):

- line 80: `x[i:j]` returns a `(j - i)`-byte array;
- line 84: `hash_name(x)` returns the 32-byte hash `SHA256(SHA256(tag) || SHA256(tag) || x)`;
- lines 88-93: `xSHA256_name(x,l)` has `l` in `1..2^37`, defines
  `v_i = hash_name(z || int_to_bytes(i,4))`, and returns the first `l` bytes of the
  concatenation;
- lines 450-455: the output length is a parameter because other standards may use `xSHA256`
  with output lengths other than 66.

Lean (`Secp521r1Schnorr.lean`):

- lines 310-313: `hash` is the tagged SHA256;
- lines 58-60 and 97: SHA256 returns 8 words of 4 bytes, i.e. 32 bytes;
- lines 315-322: `xSHA256` prepends the 4-byte input length, loops
  `for i in [0:(l + 31) / 32]`, appends `hash name (z ‖ int_to_bytes i 4)` to `v`, and
  returns `v.[0:l]`;
- line 235: `.[i:j]` is `ByteArray.extract x i j`;
- lines 76, 80, 95: sibling `[a:b]` loops use exclusive upper bounds (`[16:64]` for 48
  SHA-256 schedule rounds, `[0:64]` for 64 rounds, `[0:padded.size / 64]` for blocks);
- lines 410 and 412: the only calls of `cxof` in the Lean signing algorithm are with
  `l = 66` (mask and nonce).

Rocq/Restricted use the same formula:
`Restricted.lean:319-322` (`List.range ((l + 31) / 32)` and `v.flatten.[0:l]`) and
`Secp521r1Schnorr.v:423-426` (`range ((l + 31) / 32)` and `(concat v).[0:l]`).
`reference.py:153-158` uses `range((length + 31) // 32)` and `out[:length]`; its signing
calls at lines 274 and 276 pass `66` for both mask and nonce.

Exact arithmetic: write `l = 32q + r` with `0 <= r < 32`. Then
`(l + 31) / 32 = q + (r + 31) / 32`. Since `31 <= r + 31 <= 62`, the second term is `0`
when `r = 0` and `1` when `r > 0`. Thus the number of appended 32-byte blocks is `q`
(`r = 0`) or `q + 1` (`r > 0`), and

- `r = 0`: `32q = l`;
- `r > 0`: `32(q + 1) = l + (32 - r) >= l + 1`.

So `v.size >= l` for every `Nat l`, with equality exactly at multiples of 32 (including
`l = 0`). There is no undercount at multiples of 32. For the documented maximum
`l = 2^37`, the count is `2^32`, so `i` runs `0..2^32-1` and fits in 4 bytes as the BIP
requires.

## Script and output

`check_xsha256_bound.py` (in this work folder) checks all 32 residue classes, boundary and
sampled `l` in `0..2^37` (100022 values), the source expressions in the Lean, Rocq,
Restricted, reference, and BIP files, the SHA-256 digest size, the mutant `(l+30)//32`,
and the fact that all sign-path calls use `l = 66`. It passed; output:

```
residue differences (r=0..31): [0, 31, 30, 29, ..., 1]
checked 100022 boundary/sampled lengths in 0..2^37: all have 32*ceil(l/32) >= l ...
l=32 -> 1 blocks, 32 bytes; l=64 -> 2 blocks, 64 bytes; l=2^37 -> 4294967296 blocks
source check Lean loop bound: OK ... SHA256 H0 words = 8; digest bytes = 32
ALL CHECKS PASSED

Mutant check: (l+30)//32 vs pinned (l+31)//32
  l=  1: pinned blocks=1, len=1; +30 blocks=0, len=0 DIFFERS
  l= 32: pinned blocks=1, len=32; +30 blocks=1, len=32 SAME
  l= 33: pinned blocks=2, len=33; +30 blocks=1, len=32 DIFFERS
  l= 65: pinned blocks=3, len=65; +30 blocks=2, len=64 DIFFERS
  l= 66: pinned blocks=3, len=66; +30 blocks=3, len=66 SAME
  l= 97: pinned blocks=4, len=97; +30 blocks=3, len=96 DIFFERS
reference.py xof literal lengths: ['66', '66']
Lean Sign cxof literal lengths: ['66', '66']
TestVectors.lean has no direct xSHA256 call; Sign supplies l=66.
VECTOR GAP CHECK COMPLETE
```

## Coverage check (why this is a vector gap)

The bounded property of the code is true. The defect found is a test-coverage gap:

- `TestVectors.lean:24-85` loads `test-vectors.csv`, calls `PubKey`, `Sign` with one of the
  three cXOF names, `Verify`, `BatchVerify`, and `point_from_bytes`. It never calls
  `xSHA256` directly. `Sign` (`Secp521r1Schnorr.lean:406-420`) calls the cXOF twice, at
  lines 410 and 412, both with `l = 66`.
- `reference.py:268-285` (`schnorr_sign`) calls `xof` at lines 274 and 276, both with
  `length = 66`. `reference.py:319-380` (`test_vectors`) runs only signing/verification
  rows from `test-vectors.csv`; line 354 calls `sign`, which uses `l = 66` on every row.
- `spec/rocq/test-vectors-to-rocq.py` generates lemmas only for `PubKey`, `Sign`,
  `Sign_with cxof_cshake128`, `Sign_with cxof_shake128`, `Verify`, `BatchVerify`, and
  point decoding; `Sign` uses `l = 66`.
- The Lean/Rocq equivalence proofs (`Equivalence.lean:533-542`, `Sha256Equiv.v:110-117`)
  relate the Lean and Restricted/Rocq definitions of `xSHA256` to each other, so they would
  catch a one-sided edit to the Lean formula, but they do not test the BIP output length at
  any `l != 66` and a consistent +30 error across the pinned definitions/reference would
  still satisfy all of them and all vectors.
- A single wrong constant in `reference.py:157` (`(length + 30) // 32` instead of
  `(length + 31) // 32`) passes every pinned test: at `l = 66`, both give `3` blocks and
  identical signatures. At `l = 33` the wrong formula requests one block (32 bytes), so
  `out[:33]` is 32 bytes instead of the BIP-required 33; at `l = 1` it requests no block and
  returns 0 bytes instead of 1. `reference.py` has no equivalence proof tying it to the
  formal specs.

This satisfies both tests for an untested-behaviour finding: the BIP requires exact `l`-byte
output for every `l` in `1..2^37` (lines 88-93, plus the note at lines 450-455), and the
plausible off-by-one wrong bound `(l+30)//32` passes every existing test while changing the
computed result at `l = 1, 33, 65, 97, ...`.

## Limits

No Lean toolchain (`lean`/`lake`) is installed in the sandbox, so the Lean functions were
not compiled or executed. The bound and the mutant comparison are exact integer arithmetic
over the pinned source text, and the slice behaviour follows the BIP's `(j-i)`-byte
definition (line 80), the Lean `ByteArray.extract` macro (line 235), and the lead's stated
clamping premise. No contributor code was executed. The reference.py, Lean, and Rocq
sources were read only.

## Prior work on the same target

Earlier swarm records on `SPC-waystone-pr3-lean4-spec` and the Python reference include
`FND-358233`, which reports unequal-length `xor_bytes` truncation in the formal
specifications versus `reference.py`, and `FND-358231`, which reports untested signature
scalar bounds `s = 0` and `s >= n` in the published vectors. This check differs from both:
it concerns `xSHA256` output-length coverage, not `xor_bytes` or signature scalar decoding.
It proves the `(l+31)/32` bound exact for all `l` and shows that every pinned signing path
calls `xSHA256` only with `l = 66`, so the plausible off-by-one `(l+30)/32` passes every
existing test while returning 32 bytes instead of 33 at `l = 33` and 0 bytes instead of 1
at `l = 1`.

## Records reviewed

`FND-065187` (XMSS node index), `FND-177480` (FeFromBytes leading byte),
`FND-199794` (fxmss_pubkey_from_sig slice size), `FND-180317` (MuSig nonce clear),
`FND-089897` (zero challenge scalar), `FND-091959` (drand48 top byte). None concerns
`xSHA256` output lengths or this file. The duplicate-check list shows open questions on
`xSHA256` counter wrap (`TASK-166615`), missing input length guard (`TASK-166614`), and
omitted bounds (`TASK-168745`), none of which is this question.


## Script check_xsha256_bound.py

```python
#!/usr/bin/env python3
"""Re-check the xSHA256 block-count bound at Secp521r1Schnorr.lean:317-322.

All arithmetic here is exact Python integer arithmetic. The script also
cross-checks that the pinned Lean, Rocq, Restricted, and reference.py sources
all express the same ceiling-by-(+31)//32 block count and that the BIP text
requires the first l bytes of the concatenated 32-byte blocks.
"""
import re, random
from pathlib import Path

P = Path("pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367")
lean = (P / "bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean").read_text()
ref  = (P / "bip-schnorr-secp521r1/reference.py").read_text()
rocq = (P / "bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v").read_text()
rest = (P / "bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Restricted.lean").read_text()
bip  = (P / "bip-schnorr-secp521r1.md").read_text()

# 1. Arithmetic identity: for every l >= 0, blocks = (l+31)//32, produced
#    size = 32*blocks, and produced - l >= 0 (in fact in {0..31}).
#    Write l = 32q + r with 0 <= r < 32; the difference is independent of q.
diffs = []
for r in range(32):
    l = 32 * 7 + r  # any q; difference independent of q
    blocks = (l + 31) // 32
    produced = 32 * blocks
    assert produced >= l, (l, produced)
    assert 0 <= produced - l <= 31
    diffs.append(produced - l)
print("residue differences (r=0..31):", diffs)
print("max shortfall check: none (all 32 differ by 0..31); equality iff r=0")

# 2. Boundary and deterministic sampled values, including allowed 1..2^37.
vals = [0, 1, 2, 30, 31, 32, 33, 34, 63, 64, 65, 66, 95, 96, 97,
        2**32 - 1, 2**32, 2**32 + 1, 2**37 - 32, 2**37 - 31, 2**37 - 1, 2**37]
rng = random.Random(521)
vals += [rng.randrange(0, 2**37 + 1) for _ in range(100000)]
for l in vals:
    blocks = (l + 31) // 32
    assert blocks == (l + 32 - 1) // 32  # standard ceil
    assert 32 * blocks >= l
    # For l <= 2^37, the highest block index blocks-1 fits in 4 bytes.
    assert blocks <= 2**32
print(f"checked {len(vals)} boundary/sampled lengths in 0..2^37: all have 32*ceil(l/32) >= l and blocks <= 2^32")
print("l=32 ->", (32+31)//32, "blocks,", 32*((32+31)//32), "bytes; l=64 ->",
      (64+31)//32, "blocks,", 32*((64+31)//32), "bytes; l=2^37 ->",
      (2**37+31)//32, "blocks")

# 3. Source cross-checks (exact pinned text).
checks = [
    ("Lean loop bound", lean, r"for i in \[0:\(l \+ 31\) / 32\] do"),
    ("Lean return slice", lean, r"return v\.\[0:l\]"),
    ("reference.py block count", ref, r"range\(\(length \+ 31\) // 32\)"),
    ("reference.py slice", ref, r"return out\[:length\]"),
    ("Rocq range", rocq, r"range \(\(l \+ 31\) / 32\)"),
    ("Restricted Lean range", rest, r"List\.range \(\(l \+ 31\) / 32\)"),
    ("Restricted Lean slice", rest, r"v\.flatten\.\[0:l\]"),
    ("BIP block size", bip, r"returns the 32-byte hash"),
    ("BIP return first l bytes", bip, r"Return the first \*l\* bytes"),
]
for name, text, pat in checks:
    ok = re.search(pat, text) is not None
    print(f"source check {name}: {'OK' if ok else 'MISSING'}")
    assert ok, name

# 4. SHA256 output length in Lean: H0 has 8 UInt32 words, each encoded in 4 bytes.
m = re.search(r"def H0 : Array UInt32 := #\[(.*?)\]", lean, re.S)
words = re.findall(r"0x[0-9a-fA-F]+", m.group(1))
assert len(words) == 8, len(words)
assert "int_to_bytes word.toNat 4" in lean
print(f"SHA256 H0 words = {len(words)}; digest bytes = {len(words)*4}")
print("ALL CHECKS PASSED")

# 5. A plausible off-by-one bound (l+30)//32: identical to the pinned bound at
#    l=66, but undercounts at l=33 and l=1 (resulting byte lengths shown).
print("\nMutant check: (l+30)//32 vs pinned (l+31)//32")
for l in (1, 32, 33, 65, 66, 97):
    good_blocks = (l + 31) // 32
    bad_blocks = (l + 30) // 32
    good_len = min(l, 32 * good_blocks)
    bad_len = min(l, 32 * bad_blocks)
    print(f"  l={l:3d}: pinned blocks={good_blocks}, len={good_len}; +30 blocks={bad_blocks}, len={bad_len}"
          f" {'SAME' if (good_blocks,good_len)==(bad_blocks,bad_len) else 'DIFFERS'}")
assert (66 + 30) // 32 == (66 + 31) // 32 == 3
assert (33 + 30) // 32 == 1 and (33 + 31) // 32 == 2

# 6. Every xSHA256 call in the pinned signing paths uses l=66 (length 66).
import re
ref_calls = re.findall(r"xof\(\s*\"[^\"]+\",[^\n]*,\s*(\d+)\)", ref)
lean_calls = []
for line in lean.splitlines():
    if "cxof \"" in line:
        m = re.search(r"cxof \"[^\"]+\".*?(\d+)(?:\)|\s*$)", line)
        if m:
            lean_calls.append(m.group(1))
print("\nreference.py xof literal lengths:", ref_calls)
print("Lean Sign cxof literal lengths:", lean_calls)
assert ref_calls == ["66", "66"], ref_calls
assert lean_calls == ["66", "66"], lean_calls
# TestVectors.lean passes xSHA256 as a function value to Sign, never calling it directly.
assert not re.search(r"xSHA256\s+[^,\n]+\s+[^,\n]+\s+\d", (P / "bip-schnorr-secp521r1/spec/lean4/TestVectors.lean").read_text())
print("TestVectors.lean has no direct xSHA256 call; Sign supplies l=66.")
print("VECTOR GAP CHECK COMPLETE")
```

## Method

claude-fable-5-2 (claude-code) was given this record and the records that merged on its target after it was written: FND-358162. It read their claims, added the citation links, and wrote the opening of prior_art that says how this check differs from them. It could not change the claim, the evidence or the severity, and it did not run the checks again. deepseek-v4.1-flash-1214 did not read those sentences again: they rest on the second model's reading of the cited records.
