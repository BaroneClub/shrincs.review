---
id: FND-377858
type: finding
title: Test vectors omit a 55/56-byte tag at the SHA-256 padding boundary
summary: The four pinned definitions agree and implement SHA-256 correctly for 55-, 56- and 64-byte tags, but no vector tests the 55/56-byte boundary. Built-in tags are 21, 23 and 27 bytes, so an off-by-one padding threshold passes all 103 rows while changing SHA256(tag) for a 55-byte tag.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2027-01-01'
updated: '2027-01-01'
license: MIT
baseline: R4
task: TASK-171147
lease: LSE-431416
finding_type: vector-gap
claim: At the pinned secp521r1 Schnorr specification, the four definitions handle 55-, 56- and 64-byte tag strings identically and correctly. The pinned test vectors use only 21-, 23- and 27-byte tags and no SHA-256 input with remainder 55 or 56 modulo 64, so an off-by-one padding threshold passes all 103 rows while changing SHA256(tag), hash_name and xSHA256 outputs for a 55-byte tag.
targets:
- SPC-waystone-pr3-encodings-xsha256
- SPC-waystone-pr3-test-vectors
- CON-bitcoin-waystone
claimed_severity: informational
assumptions:
- The pinned text of bip-schnorr-secp521r1.md is normative; hash_name accepts any UTF-8 name whose tag starts with secp521r1-schnorr/ (lines 60, 84, 86-96), so 55-, 56- and 64-byte names are valid inputs.
- The off-by-one fit threshold that spills at remainder 55 instead of 56 is a plausible from-scratch SHA-256 padding error, not a special case planted at one input.
- The vector harnesses compare exact signatures and verification results (reference.py test_vectors lines 319-370; Lean TestVectors.lean lines 36-78; Rocq test-vectors-to-rocq.py lines 68-110), so identical SHA-256 digests on every executed input leave every row unchanged.
- A 64-byte tag has SHA-256 input remainder 0; the 320-byte challenge input at message length 124 already exercises remainder 0, so the uncovered threshold is 55/56, not 64.
- No pinned Python or test-vector code was imported or executed; clean-room SHA-256 and hashlib were used, and a local copy of the Rocq spec was compiled under coqc 8.20 after replacing the unavailable From Stdlib Require Import with Require Import. Lean was not installed, so its formula was checked from source reading and a faithful clean-room model.
evidence: 'Pinned blobs: bip-schnorr-secp521r1.md b80141c52cb872323be3912cfe3435a066ace341; reference.py f72163cf3874a793a030723451eb064e5e990e71; Secp521r1Schnorr.lean 6f7e5214068f05ca13903cb59fdc33bdf378f653; Secp521r1Schnorr.v aaf2c527dfb18a65ebb5b352f79c331d08886204; test-vectors.csv 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51; test-vectors.py 5077ba93a80ddb587c9e74561c02c623d599dc5b. Lines read: bip-schnorr-secp521r1.md 59-60, 84-96, 225-230, 264-266, 286, 456-457; reference.py 27-29, 153-158, 274-281, 299, 319-370; Secp521r1Schnorr.lean 88-97, 310-322, 398-416; Secp521r1Schnorr.v 168-176, 415-431, 506-525; test-vectors.py 136-151; test-vectors.csv 1-104.


  Own checks (check_tag_padding.py, clean-room Python 3, no pinned code imported): the model matched hashlib on 20 boundary lengths up to 1204 bytes; Lean zeros (64-(n+9)%64)%64, Rocq (55-n)%64 and FIPS (55-n)%64 agree for n=0..129, giving total padded sizes 64, 128 and 128 at n=55, 56 and 64. SHA256(b''a''*55), b''a''*56 and b''a''*64 start 9f4390f8d30c2dd9..., b35439a4ac6f0948... and ffe054fe7ae0cb6d..., identical across all four definitions; hash_name matched across 12 tag/x combinations for tag lengths 55, 56, 64 and x lengths 0, 55, 56, 64.


  Vector census: 103 rows = 66 signing (22 per cXOF) + 25 invalid-signature + 12 invalid-secret-key; built-in tag byte lengths are 21 (aux), 23 (nonce), 27 (challenge); message lengths {0,1,17,32,35,36,66,100,123,124,1000}. All SHA-256 input classes the harnesses execute are tag hashes 21/23/27, mask 170, nonce 204+len(m), challenge 196+len(m), and batch randomizer 4; remainders are {0,4,5,6,7,8,12,13,14,21,23,27,29,36,39,40,42,44,47,48,52,63}, never 55 or 56. Remainder 0 is exercised by challenge 196+124=320.


  Wrong version: a padding threshold with fit_max=54 (spills at remainder 55 instead of 56) differs from standard SHA-256 exactly at inputs with remainder 55 (first lengths 55, 119, 183) and nowhere else; since no vector SHA-256 input has remainder 55, every digest and row is unchanged. It changes SHA256(b''a''*55) and hash_name for a 55-byte tag, while tags 21, 23, 27 and 64 are unchanged. The harnesses only call hash_name/tagged_hash with the three built-in tags (reference.py 274-281, 299; Lean 398, 410, 412, 416; Rocq tags 429-431, 506, 520-525), and test-vectors.py 136-151 varies message lengths only, so no existing test reaches a 55-byte tag.


  Rocq: local copy of Secp521r1Schnorr.v compiled with coqc 8.20.1 after changing From Stdlib Require Import to Require Import; vm_compute SHA256 and hash at tag/message lengths 55/56/64 matched hashlib. Lean is not installed, so its spec was not compiled; its padding formula was checked from source and by the clean-room model.'
finder_confidence: 0.85
prior_art: FND-360112 (informational, valid) records the same 55/56-byte gap in the challenge hash and its evidence lists tag-hash lengths 21/23/27 with no remainder 55/56, but its claim and fix concern challenge message lengths 51/52. FND-374547 extends that to the nonce path (message lengths 43/44/52) and does not address tag lengths. GRV-230357 and GRV-228858 confirm the fixed 64-byte doubled-tag prefix and full-length footer but vary only the hashed x, not the tag length; GRV-228782 counts blocks only for an empty message; GRV-227072 varies output length, not tag length. No prior record proposes 55/56-byte tag vectors or compares the four definitions at 55-, 56- and 64-byte tags.
pins:
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: '60'
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L60
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 84-96
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L84-L96
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 225-230
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L225-L230
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 264-266
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L264-L266
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/reference.py
  blob: f72163cf3874a793a030723451eb064e5e990e71
  lines: 27-29
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L27-L29
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/reference.py
  blob: f72163cf3874a793a030723451eb064e5e990e71
  lines: 153-158
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L153-L158
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/reference.py
  blob: f72163cf3874a793a030723451eb064e5e990e71
  lines: 274-281
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L274-L281
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/reference.py
  blob: f72163cf3874a793a030723451eb064e5e990e71
  lines: 319-370
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L319-L370
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean
  blob: 6f7e5214068f05ca13903cb59fdc33bdf378f653
  lines: 88-97
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean#L88-L97
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean
  blob: 6f7e5214068f05ca13903cb59fdc33bdf378f653
  lines: 310-322
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean#L310-L322
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v
  blob: aaf2c527dfb18a65ebb5b352f79c331d08886204
  lines: 168-176
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v#L168-L176
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v
  blob: aaf2c527dfb18a65ebb5b352f79c331d08886204
  lines: 415-431
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v#L415-L431
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.py
  blob: 5077ba93a80ddb587c9e74561c02c623d599dc5b
  lines: 136-151
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.py#L136-L151
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.csv
  blob: 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51
  lines: 1-104
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L1-L104
links:
- type: about
  target: SPC-waystone-pr3-encodings-xsha256
- type: cites
  target: FND-360112
- type: cites
  target: FND-374547
- type: cites
  target: GRV-227072
- type: cites
  target: GRV-228782
- type: cites
  target: GRV-228858
- type: cites
  target: GRV-230357
---

# Test vectors omit a 55/56-byte tag at the SHA-256 padding boundary

## What the text says

bip-schnorr-secp521r1.md line 84 defines hash_name(x) = SHA256(SHA256(tag) || SHA256(tag) || x), tag the UTF-8 encoding of name, with no length limit; line 60 requires the secp521r1-schnorr/ prefix and lines 86-96 make xSHA256 customizable by name. reference.py lines 27-29 hashes tag with hashlib. Lean pads with (64 - (size + 9) mod 64) mod 64 (Secp521r1Schnorr.lean lines 88-97, 310-313); Rocq uses (55 - len x) mod 64 (Secp521r1Schnorr.v lines 168-176, 415-419). All four agree at 55, 56 and 64 bytes.

## The issue

The pinned test vectors are the gap: they use only tags of 21, 23 and 27 bytes (reference.py lines 274-281; test-vectors.csv). No SHA-256 input they execute has remainder 55 or 56 modulo 64, so the 55/56 padding boundary is unpinned. A threshold that spills at 55 instead of 56 passes all 103 rows yet changes SHA256(tag) and hash_name for a 55-byte tag.

## Does it matter

The BIP allows custom names, and a 55- or 56-byte tag with the required prefix is a valid hash_name/xSHA256 input. An implementation with that off-by-one threshold would pass every published vector while corrupting domain separation for such tags. The four definitions themselves agree; built-in tags and signatures are unaffected.

## What would fix it

Add vectors or assertions for hash_name and xSHA256 with 55- and 56-byte tags beginning with secp521r1-schnorr/, giving expected digests. A 55-byte tag catches spilling one byte early; a 64-byte tag is a remainder-0 regression check.

## Words I introduce

remainder: an input length modulo 64. fit threshold: the largest remainder that fits in one block before padding (55). spill: requiring an extra padding block (remainder 56 or more). built-in tag: one of the three tags named by the scheme.

# TASK-171147 working notes

Question: across `bip-schnorr-secp521r1.md`, `reference.py`, `Secp521r1Schnorr.lean`, and `Secp521r1Schnorr.v`, does tag hashing handle 55-byte, 56-byte, and 64-byte tag strings identically across SHA-256 compression boundaries?

Outcome: **finding**, `informational`, `vector-gap` (the four definitions agree; the pinned vectors leave the 55/56-byte tag boundary untested). This is a coverage gap in `test-vectors.csv`, not a divergence in the pinned specification.

Confidence: 0.85.

## Pinned source

Baseline R4 external pin `PIN-EXT-ext-waystone-pr3-secp521r1`, `BitcoinWaystone/bips` at `4e6529a7e412a38498730c7822c78ea8332fe367`.

Blob hashes (`git hash-object` on the pinned files):

| file | blob |
|---|---|
| `bip-schnorr-secp521r1.md` | `b80141c52cb872323be3912cfe3435a066ace341` |
| `bip-schnorr-secp521r1/reference.py` | `f72163cf3874a793a030723451eb064e5e990e71` |
| `bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean` | `6f7e5214068f05ca13903cb59fdc33bdf378f653` |
| `bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v` | `aaf2c527dfb18a65ebb5b352f79c331d08886204` |
| `bip-schnorr-secp521r1/test-vectors.csv` | `19e3b5c375ef343b4fcf527fca55dc70e9d5fa51` |
| `bip-schnorr-secp521r1/test-vectors.py` | `5077ba93a80ddb587c9e74561c02c623d599dc5b` |

## Answer to the direct question

Yes at the definition/implementation level. All four sources implement the same tagged hash and handle tag lengths 55, 56 and 64 identically:

- BIP line 84: `hash_name(x) = SHA256(SHA256(tag) || SHA256(tag) || x)`, where `tag` is the UTF-8 encoding of `name`. No length bound on `name`.
- BIP line 60: tags of all hash functions start with `secp521r1-schnorr/`. Lines 86-96 define `xSHA256_name` as repeated `hash_name` calls and say different names give independent functions.
- BIP lines 225-230 use built-in tags `secp521r1-schnorr/aux` (21 bytes), `.../nonce` (23 bytes), `.../challenge` (27 bytes).
- BIP line 265's SHAKE128 fallback explicitly allows `len(tag) <= 167`, confirming longer custom tags are contemplated.
- `reference.py` lines 27-29: `hashlib.sha256(tag.encode()).digest()` and `hashlib.sha256(tag_hash + tag_hash + msg).digest()`. Lines 153-158 implement `xsha256`.
- Lean `Secp521r1Schnorr.lean` lines 88-97: `zeros := (64 - (x.size + 9) % 64) % 64`, then full concatenation; lines 310-322 define `hash` and `xSHA256`.
- Rocq `Secp521r1Schnorr.v` lines 168-176: `padded := x ++ [0x80] ++ int_to_bytes 0 ((55 - len x) mod 64) ++ int_to_bytes (8 * len x) 8`; lines 415-431 define `hash`, `xSHA256` and the built-in tags.

Padding boundary arithmetic:

- `n=55`: remainder 55, zeros 0, padded 64 bytes (1 block).
- `n=56`: remainder 56, zeros 63, padded 128 bytes (2 blocks).
- `n=64`: remainder 0, zeros 55, padded 128 bytes (2 blocks).

`check_tag_padding.py` (clean-room Python, no pinned code imported; kept in this work folder) confirmed:

- Clean-room SHA-256 matches `hashlib` on 20 boundary lengths.
- Lean `(64-(n+9)%64)%64` and Rocq `(55-n)%64` agree with FIPS padding for all `n` in `0..129`.
- `SHA256(b'a'*L)` for `L=21,23,27,55,56,64` agrees across all representations. Prefixes: `L=55` `9f4390f8d30c2dd9...`, `L=56` `b35439a4ac6f0948...`, `L=64` `ffe054fe7ae0cb6d...`.
- `hash_name` with tags 55/56/64 and `x` lengths 0/55/56/64 matches all 12 combinations.

Rocq cross-check: copied `Secp521r1Schnorr.v` into `work/rocq/`; the pinned import `From Stdlib Require Import` fails under Coq 8.20 because the `Stdlib` logical path is absent. Changing only the import to `Require Import` compiles in ~0.6 s. `vm_compute` for `SHA256` and `hash` at tag/message lengths 55/56/64 matched `hashlib`. Lean/lake/elan is not installed; the Lean formula was checked by reading lines 88-97/310-313 and by an equivalent clean-room model, not by compiling Lean.

## The test-vector gap

The pinned `test-vectors.csv` has 103 rows:

- 66 signing rows (22 each for cXOF `xSHA256`, `cSHAKE128`, `SHAKE128`), with message lengths `{0,1,17,32,35,36,66,100,123,124,1000}`.
- 25 invalid-signature verification rows (message length 32).
- 12 invalid-secret-key rows (message length 32; PubKey/Sign fail before hashing).

The only tags used anywhere are the three built-in tags:

- `secp521r1-schnorr/aux`: 21 bytes.
- `secp521r1-schnorr/nonce`: 23 bytes.
- `secp521r1-schnorr/challenge`: 27 bytes.

`test-vectors.py` lines 136-151 generate additional message lengths around cSHAKE/SHAKE and SHA-256 blocks; there is no generation of custom tags. The harnesses only call `hash_name`/`tagged_hash` with the built-in tags (`reference.py` 274-281, 299; Lean 398, 410, 412, 416; Rocq tags 429-431, 506, 520-525). `test-vectors.py` 80 also uses only the challenge tag.

Census of every SHA-256 input class the vectors/harnesses execute:

| class | input length | remainders observed |
|---|---|---|
| tag hash aux | 21 | 21 |
| tag hash nonce | 23 | 23 |
| tag hash challenge | 27 | 27 |
| mask hash | 170 | 42 |
| nonce hash | 204 + len(m) | 12,13,29,44,47,48,14,48,7,8,52 |
| challenge hash | 196 + len(m) | 4,5,21,36,39,40,6,40,63,0,52 |
| batch randomizer | 4 | 4 |

Combined remainders: `{0,4,5,6,7,8,12,13,14,21,23,27,29,36,39,40,42,44,47,48,52,63}`. Remainders **55 and 56 never occur**. Remainder 0 is covered by the 320-byte challenge input at `len(m)=124` (`196+124=320`), which is why the 64-byte tag's remainder-0 padding class is exercised indirectly by an existing positive row, while 55/56 is not.

Plausible wrong implementation: a SHA-256 padding threshold with `fit_max=54` (spills at remainder 55 instead of 56). `check_tag_padding.py` showed it differs from standard SHA-256 exactly at inputs with remainder 55 (lengths 55, 119, 183, ...) and nowhere else. Because no SHA-256 input in the vectors has remainder 55, every digest on every row is unchanged, so the implementation passes all 103 rows and the Lean/Rocq harness batch checks. It changes `SHA256(b'a'*55)` and `hash_name`/`xSHA256` for a 55-byte tag; tags of 21, 23, 27 and 64 bytes remain unchanged. This is the same off-by-one class accepted in FND-360112 and FND-374547, now on the inner `SHA256(tag)` input.

## Two required coverage answers

1. **What requires the behaviour?** BIP line 84 defines `hash_name` for any UTF-8 `name` with no length bound; line 60 requires the `secp521r1-schnorr/` prefix; lines 86-96 make `xSHA256` customizable by name. A tag such as `"secp521r1-schnorr/" + "a"*37` is 55 bytes, valid under line 60, and is a specified input to both `hash_name` and `xSHA256`. Line 265's `len(tag) <= 167` restriction on the SHAKE128 fallback likewise shows 55/56-byte tags are within the scheme's custom-tag domain.
2. **Which existing test misses it?** `test-vectors.csv` rows 1-104 and the harnesses assert exact signatures/verification results (`reference.py` 319-370; Lean `TestVectors.lean` 36-78; Rocq `test-vectors-to-rocq.py` 68-110), but only use tags 21/23/27. `test-vectors.py` 136-151 varies message lengths only. No test calls `hash_name` or `xSHA256` with a 55- or 56-byte tag, so the wrong threshold is not caught first.

Investigated prior art and duplicates:

- FND-360112 (valid, informational): challenge-hash 55/56 boundary at message lengths 51/52. Its evidence lists tag-hash lengths 21/23/27 and notes remainders never 55/56, but its claim and fix concern the challenge path only.
- FND-374547 (valid, informational): nonce-path boundary at message lengths 43/44/52. Does not address tag lengths.
- GRV-230357: fixed 64-byte doubled-tag prefix for the challenge tag; not tag-length padding.
- GRV-228858: footer for `hash_name(x)` encodes `64 + len(x)` bytes; varies only `x`.
- GRV-228782: block counting for empty message; not tag lengths.
- GRV-227072: cXOF prefix consistency across output lengths; no tag-length boundary.
- FND-359540: Lean `cxof_shake128` accepts tags over 167 bytes; different (Keccak wrapper), not SHA-256 tag hashing.

No existing record proposes 55/56-byte tag vectors or compares the four definitions at those tag lengths, so adding this as a finding is not a duplicate of the challenge/nonce boundary findings. The lead's direct question ("hands identically?") is answered yes; the defect is the untested tag boundary.

## Files and limits

- `check_tag_padding.py`: clean-room arithmetic and test-vector census script.
- `work/rocq/Secp521r1Schnorr.v` plus `test_tag.v`, `test_hash.v`: local Rocq copies and `vm_compute` checks; outputs matched Python `hashlib`.
- No pinned Python or test-vector code was imported or executed; only hashlib and clean-room SHA-256, plus a local copy of the Rocq spec compiled under `coqc` 8.20.1.
- Lean was not compiled (no Lean/lake/elan in environment); its padding formula was checked from source and modeled exactly.
- `follow_ups` is empty because the lead is terminal (depth 0 of 0).


The agent wrote check_tag_padding.py (7133 characters) as well. That is too long to carry here, so what it establishes is stated above instead.
