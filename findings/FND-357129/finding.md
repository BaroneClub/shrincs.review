---
id: FND-357129
type: finding
title: No test pins fors_sign's digest-to-leaf-index mapping with a known digest
summary: At commit aba7b302 no test asserts the ten 13-bit indices or forest-wide leaf indices that fors_sign derives from a message digest. base_2b is tested directly and signing tests only round-trip; a width change in both signer and verifier passes all 56 tests.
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
task: TASK-1005220
lease: LSE-408566
finding_type: vector-gap
claim: 'In impl/shrincs.py at SHRINCS/shrincs-bip aba7b302, no test pins the digest-to-leaf-index mapping of fors_sign (lines 1489-1491): neither the ten 13-bit indices from base_2b nor the forest-wide tree_index values are asserted with a known digest, so a consistent wrong bit width or per-tree offset passes every existing test while changing which leaves are signed.'
targets:
- COD-bip-impl-fors-sign
- COD-bip-impl-fors-sk-gen
claimed_severity: informational
assumptions:
- A paired change applying the same wrong mapping to both fors_sign and fors_pubkey_from_sig is a plausible implementation error.
- The pinned commit checkout includes the repository tests/ directory; those test files were read at commit aba7b302 and run unmodified except for the controlled mapping mutation in a scratch copy.
- The relevant test suite is the one run by python3 -m unittest discover -s tests -t . and by CI; the vector generation tool is not part of that suite.
evidence: 'Pinned files and blobs (pin checkout pins/SHRINCS--shrincs-bip-aba7b302fbd97059a52f06c3feb2acde9d3f56e0, commit aba7b302fbd97059a52f06c3feb2acde9d3f56e0): impl/shrincs.py blob 414ed01cf03ab909cc4c3e1e248b890a33d9b04b, base_2b L63-96, constants L102-105 (SPHX_FORS_HEIGHT=13, SPHX_FORS_COUNT=10), fors_sign L1462-1500 with index_set=base_2b(message_digest, SPHX_FORS_HEIGHT, SPHX_FORS_COUNT) at L1489 and tree_index=i*2**SPHX_FORS_HEIGHT+index_set[i] at L1491, and the same mapping at L1529/L1535 in fors_pubkey_from_sig; SHRINCS.md blob 63d6e69c432cb5bc8dff6589069e332be7ff48c8, lines 2528-2531, 2653-2696 (normative code at 2682-2694) and 1904-1907; tools/gen_test_vectors.py blob 2dfbbec79496aa958a73889410961f10d1c263a5, L169-201 calls shrincs_sign and shrincs_verify and writes signatures_valid.csv plus its .fp fingerprint without any stored expected index; vectors/signatures_valid.csv.fp blob c1401ce51e4cd6f9beed1f08954dfecf9602a181. Test files at the same commit (not listed in sources.txt,
  so not placed in pins): tests/unit/test_base2b.py blob 725dea0e70726e1b9d5ca1769dc4780670302334 covers base_2b directly, with b=13 cases only at L55 (out_len 5) and L89 (out_len 6); tests/fuzz/test_base2b.py blob e51d92380d1afd393989d148570a4c7b6d6d24b7 L39-49 tests base_2b directly for random b 1..16 and out_len 1..19; tests/integration/test_sign_verify.py blob 6b2899dd16756d68cdde313b9b925e50c1ab827b L282-318, 348-361, 366-381, 409-428 calls only top-level shrincs_sign/shrincs_verify and asserts lengths, round-trip verification and tamper rejection; tests/fuzz/test_fuzz.py blob 4d837a12f3e9a5c3bf12bf8be09a3136dc4c3847 L63-166, 193-220 asserts only validity/rejection; grep over tests/ for fors_sign, index_set, fors_sk_gen, fors_node returned no hits (only base_2b in the two base_2b test files); Makefile blob b29c102681ef7b18cc444eae566c8bb1cf14e3ed L10-11 runs unittest discover for test, L28-29 keeps vectors separate; .github/workflows/tests.yml blob 47b5d75815515a4aa84a91c0e498757cbd386706
  L18 runs only unittest discover. Script check_mapping.py stubs fors_sk_gen and fors_node, calls the pinned fors_sign with digest b53ecd71a846e29f5c0df3601122334455, and prints ten forest-wide indices matching an independent big-endian slice ([5799, 15157, 22740, 25710, 34110, 46851, 53147, 57361, 66630, 77073]) on the unmodified code and base_2b matching the reference. In a scratch copy I changed both L1489 and L1529 to base_2b(message_digest, SPHX_FORS_HEIGHT - 1, SPHX_FORS_COUNT); check_mapping.py then printed [2899, 11981, 18202, 26694, 36393, 44892, 49375, 58208, 65810, 74291] (matches_ref_forest_indices False), while all test modules passed: unit 18 tests OK, integration 20 tests OK, tests.fuzz.test_fuzz 17 tests OK, tests.fuzz.test_base2b 1 test OK (56 total, exit code 0 each).'
finder_confidence: 0.97
prior_art: GRV-215854 answered the sibling coverage question (no unit test isolates the leaf branch of fors_node or verifies its ForsTree address words) and explicitly left the digest-to-leaf-index mapping question open as its follow-up; it did not examine whether any test pins the ten indices. GRV-116616 and GRV-158275 establish the mapping's value correctness (17-byte digest, ten 13-bit indices from bits 0..129, forest-wide offset) by reading and, in GRV-116616's case, running base_2b on 20,000 digests; both show the current code is correct, not that a wrong mapping would fail a named test. GRV-114279 proves signer/verifier round-trip consistency by induction, which is why round-trip tests do not bind the mapping. GRV-112324 covers determinism and absence of entropy in fors_sign; GRV-215670 covers bytes-like input argument types; FND-246194 reports missing sk_seed length checks in the same stateless helpers. None reports the missing known-answer test; this check adds a controlled mutation
  showing all 56 tests pass while the ten leaf indices change.
pins:
- pin: PIN-R4-bip-impl
  path: impl/shrincs.py
  blob: 414ed01cf03ab909cc4c3e1e248b890a33d9b04b
  lines: 1462-1500
  permalink: https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/shrincs.py#L1462-L1500
- pin: PIN-R4-bip-impl
  path: impl/shrincs.py
  blob: 414ed01cf03ab909cc4c3e1e248b890a33d9b04b
  lines: 63-96
  permalink: https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/shrincs.py#L63-L96
- pin: PIN-R4-bip-impl
  path: impl/shrincs.py
  blob: 414ed01cf03ab909cc4c3e1e248b890a33d9b04b
  lines: 1502-1553
  permalink: https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/shrincs.py#L1502-L1553
- pin: PIN-R4-bip-impl
  path: impl/shrincs.py
  blob: 414ed01cf03ab909cc4c3e1e248b890a33d9b04b
  lines: 102-105
  permalink: https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/shrincs.py#L102-L105
- pin: PIN-R4-bip-src
  path: SHRINCS.md
  blob: 63d6e69c432cb5bc8dff6589069e332be7ff48c8
  lines: 2653-2696
  permalink: https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/SHRINCS.md#L2653-L2696
- pin: PIN-R4-bip-src
  path: SHRINCS.md
  blob: 63d6e69c432cb5bc8dff6589069e332be7ff48c8
  lines: 2528-2531
  permalink: https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/SHRINCS.md#L2528-L2531
- pin: PIN-R4-bip-src
  path: SHRINCS.md
  blob: 63d6e69c432cb5bc8dff6589069e332be7ff48c8
  lines: 1904-1907
  permalink: https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/SHRINCS.md#L1904-L1907
- pin: PIN-R4-bip-vectors
  path: tools/gen_test_vectors.py
  blob: 2dfbbec79496aa958a73889410961f10d1c263a5
  lines: 169-201
  permalink: https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/tools/gen_test_vectors.py#L169-L201
- pin: PIN-R4-bip-vectors
  path: vectors/signatures_valid.csv.fp
  blob: c1401ce51e4cd6f9beed1f08954dfecf9602a181
  lines: 1-1
  permalink: https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/vectors/signatures_valid.csv.fp#L1-L1
links:
- type: about
  target: COD-bip-impl-fors-sign
- type: cites
  target: GRV-215854
- type: cites
  target: GRV-116616
- type: cites
  target: GRV-158275
- type: cites
  target: GRV-114279
- type: cites
  target: GRV-112324
- type: cites
  target: GRV-215670
- type: cites
  target: FND-246194
---

# No test pins fors_sign's digest-to-leaf-index mapping with a known digest

## What the text says

SHRINCS.md, lines 2528-2531 and 2682-2691, requires fors_sign to split the 17-byte message_digest with base_2b into ten 13-bit indices and to place tree i's leaf at forest-wide index i * 2**13 plus index_set[i]; lines 1904-1907 state the same forest-wide rule. impl/shrincs.py, lines 1489-1491, implements this, and lines 1529-1535 repeat it in fors_pubkey_from_sig.

## The issue

No test pins this mapping. No test calls fors_sign directly or asserts its ten indices. The base_2b unit and fuzz tests call base_2b directly with their own arguments, so they miss a wrong width or offset chosen at the FORS call sites. Integration and fuzz signing tests only check that signing and verification agree with the same mapping; the test-vector tool rewrites signatures and fingerprints from the implementation rather than comparing stored indices.

## Does it matter

A wrong width or offset applied to both signer and verifier changes which leaves are signed and which nodes enter every authentication path, yet no named test fails. Changing the width passed to base_2b from 13 to 12 at both call sites left all 56 tests passing, while a known digest's ten leaf indices changed (first 5799 to 2899, tenth 77073 to 74291).

## What would fix it

Add a deterministic test with one fixed 17-byte message_digest that asserts the ten expected index_set or forest-wide tree_index values, or the resulting signature bytes, or factor the mapping into a named helper and test it against an independent calculation.

## Words I introduce

None.

# LSE-408566 working notes: follow-up LEAD-auto-GRV-215854-1

## Lead question
Does any test or tool at SHRINCS/shrincs-bip `aba7b302fbd97059a52f06c3feb2acde9d3f56e0`
pin the digest-to-leaf-index mapping of `fors_sign` with real inputs: one known digest and its
expected ten indices, so that a wrong shift or bit width fails a named test rather than only
shifting generated test-vector CSVs?

Targets: COD-bip-impl-fors-sign, COD-bip-impl-fors-sk-gen.

## Answer
No. No test calls `fors_sign` directly or asserts its ten indices. The suite contains only:
- `tests/unit/test_base2b.py`: direct `base_2b` cases. `b=13` appears only at lines 55 and 89 with
  `out_len` 5 and 6, not the FORS `(b=13, out_len=10)` call.
- `tests/fuzz/test_base2b.py`: direct `base_2b` fuzz against an elementary reference, random
  `b` 1..16 and `out_len` 1..19. This would catch a bug *inside* `base_2b`, not a wrong argument
  or offset chosen at the FORS call sites.
- `tests/integration/test_sign_verify.py` and `tests/fuzz/test_fuzz.py`: top-level `shrincs_sign`
  / `shrincs_verify` round trips, lengths and tamper rejection only. Signer and verifier both use
  the same `base_2b` call and offset, so paired changes cancel out.
- `tools/gen_test_vectors.py` L169-201 calls `shrincs_sign` and `shrincs_verify`, writes
  `vectors/signatures_valid.csv` and rewrites its `.fp` fingerprint. It has no stored expected
  indices and never compares against a committed expected signature; `make test` runs only
  `unittest discover` (`Makefile` L10-11), and CI runs only that (`tests.yml` L18). `vectors` is a
  separate Makefile target (L28-29).

`grep -rn "fors_sign\|index_set\|fors_sk_gen\|fors_node\|base_2b" tests` finds only `base_2b`
imports/calls in the two `base_2b` test files. No test names `fors_sign`, `index_set`,
`fors_sk_gen` or `fors_node`.

## Pinned code and spec
- `impl/shrincs.py` blob `414ed01cf03ab909cc4c3e1e248b890a33d9b04b`:
  - constants L102-105: `SPHX_FORS_HEIGHT = 13`, `SPHX_FORS_COUNT = 10`
  - `base_2b` L63-96
  - `fors_sign` L1462-1500: `index_set = base_2b(message_digest, SPHX_FORS_HEIGHT, SPHX_FORS_COUNT)`
    at L1489; `tree_index = i * 2**SPHX_FORS_HEIGHT + index_set[i]` at L1491
  - `fors_pubkey_from_sig` L1502-1553: same call at L1529 and same offset at L1535
- `SHRINCS.md` blob `63d6e69c432cb5bc8dff6589069e332be7ff48c8`:
  - L2528-2531: message and randomizer map to `SPHX_FORS_COUNT` indices of `SPHX_FORS_HEIGHT`
    bits each
  - L2682-2694: normative `fors_sign` code with the same `base_2b` and `tree_index` formula
  - L1904-1907: forest-wide index `j * 2**(SPHX_FORS_HEIGHT - h) + i`
- `tools/gen_test_vectors.py` blob `2dfbbec79496aa958a73889410961f10d1c263a5` L169-201;
  `vectors/signatures_valid.csv.fp` blob `c1401ce51e4cd6f9beed1f08954dfecf9602a181`.

The test files live at the same pinned commit checkout
(`pins/SHRINCS--shrincs-bip-aba7b302fbd97059a52f06c3feb2acde9d3f56e0`) but are not listed
in `sources.txt`; blob hashes computed with `git hash-object`:
- `tests/unit/test_base2b.py` `725dea0e70726e1b9d5ca1769dc4780670302334`
- `tests/fuzz/test_base2b.py` `e51d92380d1afd393989d148570a4c7b6d6d24b7`
- `tests/integration/test_sign_verify.py` `6b2899dd16756d68cdde313b9b925e50c1ab827b`
- `tests/fuzz/test_fuzz.py` `4d837a12f3e9a5c3bf12bf8be09a3136dc4c3847`
- `Makefile` `b29c102681ef7b18cc444eae566c8bb1cf14e3ed`
- `.github/workflows/tests.yml` `47b5d75815515a4aa84a91c0e498757cbd386706`

## Executed check (`check_mapping.py`)
`check_mapping.py <repo>` imports a copy of the repo, stubs `fors_sk_gen`, `fors_node`, calls
`fors_sign` on digest `b53ecd71a846e29f5c0df3601122334455`, and compares the ten 13-bit indices
with an independent big-endian bit slice. On the unmodified copy:
- indices: `[5799, 6965, 6356, 1134, 1342, 5891, 3995, 17, 1094, 3345]`
- forest-wide `tree_index` values: `[5799, 15157, 22740, 25710, 34110, 46851, 53147, 57361, 66630, 77073]`
- `base_2b_matches_ref True`, `matches_ref_forest_indices True`.

Controlled mutation in a scratch copy (never in `/data/pins`): changed both L1489 and L1529 to
`base_2b(message_digest, SPHX_FORS_HEIGHT - 1, SPHX_FORS_COUNT)` (bit width 13 -> 12).
`check_mapping.py` then gave forest-wide indices
`[2899, 11981, 18202, 26694, 36393, 44892, 49375, 58208, 65810, 74291]`,
`matches_ref_forest_indices False`. Running the suite on the mutated copy:
- `python3 -m unittest discover -s tests/unit -t . -v`: 18 tests OK (0.13 s)
- `python3 -m unittest discover -s tests/integration -t . -v`: 20 tests OK (119.3 s)
- `python3 -m unittest tests.fuzz.test_fuzz -v`: 17 tests OK (137.4 s)
- `python3 -m unittest tests.fuzz.test_base2b -v`: 1 test OK (0.004 s)
Total 56 tests, all exit code 0. This demonstrates the second finding condition: a plausible
paired wrong mapping passes every existing test while changing a specified computed value.

## Outcome rationale
Finding, `vector-gap`, `informational`. The specification (SHRINCS.md L2528-2531, L2682-2694)
requires the mapping, and the mutation shows a plausible wrong version passes all existing
named tests while changing the ten leaf indices fixed by that requirement. No current code
output is wrong; severity is the test-coverage row of policy/severity.yaml.

## Prior records checked
- GRV-215854: sibling coverage question (leaf branch of `fors_node` not isolated, no ForsTree
  address assertion). It explicitly raised this digest-to-index follow-up; it does not answer it.
- GRV-116616: executed `base_2b` on 20,000 digests and verified ten values below 8192, 17-byte
  digest, tenth value formula. Shows current code right; no test coverage claim.
- GRV-158275: re-verified bits >= 130 ignored, FORS digest 17 bytes, tree address separate slice.
  Same correctness result, no coverage claim.
- GRV-114279: induction that verifier recovers `fors_node(i, 13)`; shows why round trips do not
  bind the shared mapping.
- GRV-112324: fors_sign deterministic, no entropy.
- GRV-215670: bytearray/memoryview argument types in fors_sign.
- FND-246194: missing runtime sk_seed length checks in the stateless helpers.
- Also read FND-183910, GRV-215949, GRV-215740, GRV-215939 from context/records; none duplicate
  this coverage gap.

No record reports the missing known-answer test of the mapping.

## Boundaries / not checked
- No independent implementation (Rust/C) was run; the lead is about tests at this commit.
- Vector CSVs were not regenerated (the tool was read, not run), because the question asks
  whether a named test pins the mapping; the pinned tool's code shows it rewrites both outputs.
- The test files are present in the pinned checkout but absent from `sources.txt`; pins in
  `answer.json` therefore cite only sources.txt files. Test lines and blob hashes are in
  evidence for completeness.


## Script check_mapping.py

```python
#!/usr/bin/env python3
"""Extract the digest-to-leaf-index mapping actually used by fors_sign.

Usage: python3 check_mapping.py <repo-root>
Reads the repo's impl/shrincs.py, stubs fors_sk_gen and fors_node so
fors_sign runs instantly, and records the forest-wide tree_index values
passed to fors_sk_gen, plus the digest-to-index split.

Also compares base_2b against an independent big-endian bit-slice.
"""
import importlib.util
import sys

repo = sys.argv[1]
sys.path.insert(0, repo)

from impl import shrincs as s

DIGEST = bytes.fromhex("b53ecd71a846e29f5c0df3601122334455")
assert len(DIGEST) == 17


def reference_indices(x: bytes, b: int, out_len: int) -> list[int]:
    n = int.from_bytes(x, "big")
    total_bits = len(x) * 8
    out = []
    for i in range(out_len):
        shift = total_bits - (i + 1) * b
        if shift < 0:
            # Missing trailing bits read zero.
            out.append((n << (-shift)) & ((1 << b) - 1))
        else:
            out.append((n >> shift) & ((1 << b) - 1))
    return out


ref = reference_indices(DIGEST, s.SPHX_FORS_HEIGHT, s.SPHX_FORS_COUNT)
actual = s.base_2b(DIGEST, s.SPHX_FORS_HEIGHT, s.SPHX_FORS_COUNT)
print("digest", DIGEST.hex())
print("ref_indices", ref)
print("base_2b_indices", actual)
print("base_2b_matches_ref", actual == ref)

recorded = []
orig_sk = s.fors_sk_gen
orig_node = s.fors_node
try:
    def fake_sk(sk_seed, pk_seed, layer, tree_address, keypair_index, node_index):
        recorded.append(node_index)
        return b"\0" * 16

    s.fors_sk_gen = fake_sk
    s.fors_node = lambda *a, **k: b"\0" * 16
    sig = s.fors_sign(DIGEST, b"\1" * 16, b"\2" * 16, 0, 0, 0)
    print("fors_sign_length", len(sig))
    print("fors_sign_leaf_indices", recorded)
    print("matches_ref_forest_indices", recorded == [
        i * 2 ** s.SPHX_FORS_HEIGHT + ref[i] for i in range(s.SPHX_FORS_COUNT)
    ])
finally:
    s.fors_sk_gen = orig_sk
    s.fors_node = orig_node
```
