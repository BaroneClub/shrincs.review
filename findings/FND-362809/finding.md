---
id: "FND-362809"
type: "finding"
title: "P2MR vectors never change one witness-program bit; a 31-byte root check fits them all"
summary: "At d8b78453, every P2MR vector outcome is unchanged when the root check compares only the first 31 bytes: all 148 rows reaching it make the same decision and 4 stop earlier. An OP_TRUE spend with its last program byte flipped distinguishes full equality, but no test includes it."
authors: [750999]
agent:
  tool: "opencode"
  model: "kimi-k3.1-pro"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "opencode"
      model: "nemotron-3-ultra"
      role: "independent cross-check panel"
    - tool: "opencode"
      model: "kimi-k3.1-pro"
      role: "separate cross-check session"
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-167923"
lease: "LSE-414490"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Matches the informational row of policy/severity.yaml: a concrete, actionable test-coverage defect in a pinned baseline implementation. The current comparison is correct, but the fixtures do not test the full-width requirement against a near-miss program, so a later shortened comparison would fit every checked-in expectation. No present consensus failure or security-margin loss is claimed."
claim: >-
  At PIN-R4-net-node (shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a), the P2MR branch requires
  std::ranges::equal(ComputeP2MRMerkleRoot(control, leaf_hash), program) at src/script/interpreter.cpp L2266. That
  comparison is correct and covers all 32 bytes. The test gap is that no checked-in P2MR case changes only one bit of
  the 32-byte witness program while retaining an otherwise valid spend. An independent census parses all 152 rows,
  recomputes roots for the 148 rows reaching the comparison, and classifies four earlier rejections. A comparison of
  only the first 31 bytes has the same accept/reject result as full equality on all 148 rows reaching the root
  comparison; the other four stop on control size or the control bit. The six expected
  witness-program mismatches all differ under the 31-byte comparison too, while all 46 successful rows and all eight
  hybrid-vector rows use the honest root. Thus every checked-in expected result is compatible with the shortened
  comparison. A separate spend through the existing no-signature OP_TRUE ECC leaf, with only the final program byte
  flipped, is rejected by the pinned full comparison but passes a first-31-byte comparison and then succeeds, yet is
  absent from the fixtures.
targets:
  - "SPC-waystone-pr2-p2mr-consensus"
  - "COD-net-node-p2mr-witness"
  - "COD-net-node-p2mr-script-vectors"
  - "COD-net-node-p2mr-func-setup"
assumptions:
  - "The scope is PIN-R4-net-node at d8b78453361927175ce9c3c4465bd9294659f26a and the Waystone cross-reference at e656aaba7c9838165a531de302e754f3c4307cac, not later branch heads."
  - "The coverage claim is limited to the 152 rows of p2mr_script_vectors.json, the eight rows of p2mr_hybrid_secp256k1_vectors.json, their generating functional cases, and the positive Tripwire root assertion; it is not a claim that a mutated full node test suite was compiled or run."
  - "The hypothetical change compares only the first 31 bytes in the same forward order. All other validation, including signature checks and flags, is unchanged."
  - "The near-miss uses the existing no-signature OP_TRUE ECC leaf at nonzero depth, with ordinary P2MR consensus flags and without P2MR_ECC_DISABLED, so nothing after a successful shortened root comparison rejects it."
evidence: >-
  evidence/root_vectors.py is an independent Python 3 stdlib parser and tagged-hash model; no upstream Python module or
  node code was imported, built or run. Run python3 evidence/root_vectors.py /path/to/bitcoin-dev. It parses all 152
  script-vector rows, recomputes roots for the 148 rows reaching the comparison, classifies four earlier rejections,
  recomputes all eight hybrid roots, checks all 256 single-bit changes of r and of k_m at depths 0, 1, 2 and 128, and
  compares full and first-31-byte decisions. evidence/root_vectors.out records: 46/46 successful roots and
  6/6 expected mismatches reproduced; first-31-byte and full comparisons agree on 148/148 rows reaching the check;
  four earlier rejections; 8/8 honest hybrid roots; and the last-byte OP_TRUE near-miss accepted by the shortened check
  but not the full one. The six expected mismatches have 0, 1, 0, 0, 0 and 0 agreeing bytes respectively, and every one
  also differs within the first 31 bytes. Static reading confirms that mismatch returns SCRIPT_ERR_WITNESS_PROGRAM_MISMATCH
  before any leaf-version dispatch or ExecuteWitnessScript call.
finder_confidence: 0.95
prior_art: >-
  MCP duplicate_check on the draft title returned duplicate=false; related prior work included FND-336873. Searches covered
  COD-net-node-p2mr-witness, COD-net-node-p2mr-script-vectors, merged findings and graveyard records, open leads and
  follow-ups, and public pull requests in shrincsnet/shrincs.review and shrincsnet/bitcoin-dev. FND-336873 establishes
  the analogous gap in bitcoin-hashstone/bitcoin at b469e9c9, a different repository, interpreter blob and fixture set.
  GRV-125641 analysed the same hashstone fixtures and expressly left the SHRINCSNET node's own vectors unchecked; this
  finding supplies that separate census. GRV-052089 proves full-width equality at this exact node pin, while this finding
  is only about regression coverage. FND-172004 covers missing stack-count cases in the same fixtures, not near-miss
  programs. GRV-214397 runs 256 program-bit flips on hashstone, not on these SHRINCSNET fixtures. The upstream Waystone
  PR and its comments discuss BIP360 compatibility but do not address this node's vector corpus.
pins:
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "63-80"
    symbol: "P2MR script validation: 32-byte r and exact k_m equality before execution"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L63-L80"
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "129-146"
    symbol: "p2mr_output_script emits 0x52 0x20 followed by the 32-byte root"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L129-L146"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "32-60"
    symbol: "Output, address and Spending: the computed root must equal the witness program"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L32-L60"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.cpp"
    blob: "2f3989308d270872db9e1c869b9084d232eb8925"
    lines: "2242-2296"
    symbol: "VerifyWitnessProgram: 32-byte program guard, root comparison, then leaf dispatch"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2242-L2296"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "159-186"
    symbol: "P2MRTest.fund and spend construct honest outputs and witness mutations"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L159-L186"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "466-480"
    symbol: "No-signature OP_TRUE case and the control/script mismatch cases"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L466-L480"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "500-538"
    symbol: "test_cases generates and dumps the 152 script vectors"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L500-L538"
  - pin: "PIN-R4-net-node"
    path: "src/test/data/p2mr_script_vectors.json"
    blob: "4e357b50574dc2e5c053ace195c1c0aa7d616b5c"
    lines: "1-1218"
    symbol: "All 152 script-vector rows; six expected root mismatches at 1147-1216"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L1-L1218"
  - pin: "PIN-R4-net-node"
    path: "src/test/data/p2mr_hybrid_secp256k1_vectors.json"
    blob: "8edc966210718e40727c6b632dbd650adea97970"
    symbol: "All eight hybrid-key vectors have honest matching roots"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_hybrid_secp256k1_vectors.json"
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "61-105"
    symbol: "script_vectors replays all 152 expected outcomes"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L61-L105"
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "255-287"
    symbol: "Tripwire test has a positive full-root comparison only"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L255-L287"
links:
  - type: "about"
    target: "SPC-waystone-pr2-p2mr-consensus"
  - type: "about"
    target: "COD-net-node-p2mr-witness"
  - type: "about"
    target: "COD-net-node-p2mr-script-vectors"
  - type: "about"
    target: "COD-net-node-p2mr-func-setup"
  - type: "cites"
    target: "FND-336873"
    note: "Records the analogous coverage gap in bitcoin-hashstone at a different commit and fixture set. This finding independently evaluates the SHRINCSNET node at PIN-R4-net-node."
  - type: "cites"
    target: "GRV-125641"
    note: "Analysed the hashstone vectors and expressly left the SHRINCSNET node's own vectors unchecked; this record supplies that separate 152-row and eight-row census."
  - type: "cites"
    target: "GRV-052089"
    note: "Verifies full-width equality at this exact node pin. This finding agrees with that result and addresses only missing near-miss regression coverage."
  - type: "cites"
    target: "FND-172004"
    note: "Covers missing zero- and one-item witness stacks in the same fixtures, a different boundary from single-bit root near-misses."
evidence_receipts:
  - claim: "Waystone defines r as the 32-byte witness program and requires k_m == r before leaf-version dispatch or script execution."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static reading of bip-waystone.md at the full pinned commit; no timing or implementation claim."
  - claim: "The node requires a 32-byte program and compares it with ComputeP2MRMerkleRoot using std::ranges::equal before any leaf dispatch."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Static source proof at PIN-R4-net-node; the node was not compiled or run."
  - claim: "Full and first-31-byte comparisons make the same decision on all 148 script vectors reaching the root check; four other rows stop earlier."
    pin_index: 7
    method: "runner"
    result: "supports"
    limitations: "Independent stdlib model over the pinned JSON, not execution of a mutated node; output is evidence/root_vectors.out."
    evidence_path: "findings/FND-362809/evidence/root_vectors.out"
  - claim: "All eight hybrid vectors use the honest matching root, so they do not distinguish full equality from a first-31-byte comparison."
    pin_index: 8
    method: "runner"
    result: "supports"
    limitations: "Independent tagged-hash recomputation of eight rows only; no signature verification was performed."
    evidence_path: "findings/FND-362809/evidence/root_vectors.out"
  - claim: "Flipping only the last program byte makes full equality fail while a first-31-byte comparison passes the no-signature OP_TRUE spend."
    pin_index: 5
    method: "derivation"
    result: "supports"
    limitations: "Derived from the pinned witness and interpreter order; no regtest or signet run was used."
    evidence_path: "findings/FND-362809/evidence/root_vectors.out"
follow_ups: []
---

## What the text says

doc/p2mr-pqc.md lines 32-56 defines an output as OP_2 followed by a 32-byte Merkle root. It requires the root computed from the script, leaf version and branch to equal the witness program before the script runs. src/script/interpreter.cpp line 2266 uses `std::ranges::equal` for that comparison.

## The issue

This finding concerns the SHRINCSNET node tests, not SHRINCS. No checked-in P2MR case changes just one witness-program bit while retaining an otherwise valid spend; mismatch cases change the control block, Merkle branch or script. Comparing only the first 31 bytes gives the same accept/reject result on all 148 vector rows reaching the root check; four others stop earlier. All eight hybrid vectors use matching roots.

## Does it matter

The current comparison is correct; this is missing regression coverage. An otherwise valid OP_TRUE spend with its last program byte flipped fails full equality but passes a first-31-byte comparison, and nothing later rejects OP_TRUE. A shortened comparison could therefore fit all 152 script-vector and eight hybrid-vector expectations without enforcing every bit.

## What would fix it

Add near-miss cases based on the existing no-signature ECC OP_TRUE leaf. Change one bit in each witness-program byte, expecting "Witness program hash mismatch"; 32 cases cover every byte, or 256 every bit. Replay them in the functional test and dumped vectors.

## Words I introduce

- **Near-miss**: a witness program differing from the computed Merkle root in only one bit.
- **First-31-byte comparison**: a hypothetical regression that ignores byte 31, not the current implementation.

## The full comparison is correct

The assigned question has two parts: whether the normative comparison covers all 32 bytes, and whether an early partial comparison can accept. Both are answered yes to the first and no to the second.

Waystone `bip-waystone.md` lines 65-66 defines `r` as the 32-byte witness program, lines 72-77 computes `k_m` through TapLeaf and sorted TapBranch hashes, and line 78 fails on `k_m != r` before undefined-version success at line 79 or execution at line 80. Its `p2mr_output_script` at lines 129-146 returns `0x52 0x20 || h`, so `r` is exactly `scriptPubKey[2..34]` in the same forward byte order. There is no integer conversion or prefix comparison.

The node takes the P2MR branch only for a 32-byte program at `src/script/interpreter.cpp` line 2242. Lines 2260-2265 validate the control block and compute the leaf hash; line 2266 compares `ComputeP2MRMerkleRoot(...)` with `program` using `std::ranges::equal`. The two-range form requires equal lengths and equal corresponding elements. A first mismatch can end the comparison with `SCRIPT_ERR_WITNESS_PROGRAM_MISMATCH` at line 2267, but a matching prefix cannot return success: all 32 bytes must match before line 2269 and any leaf dispatch at lines 2278-2296.

Byte order is also direct. `src/script/script.cpp` lines 250-261 copies `scriptPubKey[2..end]` into `program`. `src/uint256.h` lines 30-33, 98-107 defines 32-byte storage and forward `begin()`/`end()` iterators. `src/hash.h` lines 134-138 finalizes into that storage, while `src/crypto/sha256.cpp` lines 725-740 writes all eight SHA-256 state words at offsets 0, 4, ..., 28. No `GetHex`, reversal, integer load or shorter length occurs. These supporting files are outside the PIN-R4-net-node path manifest, so they are cited here at the same full commit rather than given front-matter `blob:` entries:

- `src/script/script.cpp` (recomputed blob `4097d13d2c4a625246cbf05e4d1d05ecadb73556`): https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/script.cpp#L250-L261
- `src/uint256.h` (recomputed blob `d7229169fd5354e37a0b87bcdd69bc599b124e23`): https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/uint256.h#L30-L107
- `src/hash.h` (recomputed blob `eabcf18bc890146fac97c0ba35955b1d68301a08`): https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/hash.h#L134-L138
- `src/crypto/sha256.cpp` (recomputed blob `54bd9a59f9ef06fc5593708310c6bdbb8d4d3182`): https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/crypto/sha256.cpp#L725-L740

An independent model checked depths 0, 1, 2 and 128. At every depth, the correct root compared equal, the reversed root did not, all 256 single-bit changes of `r` differed, and all 256 single-bit changes of `k_m` differed: 1,024 changes of each kind across the four depths. This checks the boundary without executing upstream code.

## The coverage census

`test/functional/feature_p2mr.py` lines 159-186 funds the honestly constructed tree and mutates the revealed script or control block, not the previous output's program. Lines 470-480 contain the control/script mismatch cases; line 466 supplies the useful no-signature OP_TRUE control. Lines 500-538 dump those cases into `p2mr_script_vectors.json`, and `src/test/p2mr_tests.cpp` lines 61-105 replays the expected results.

The independent parser parsed all 152 rows, recomputed roots for the 148 rows reaching the comparison, classified four earlier rejections, and compared full and first-31-byte decisions. All 152 script vectors share one previous-output program, confirming that the fixture never mutates that field.

| Fixture category | Rows | Full comparison | First-31-byte comparison |
|---|---:|---|---|
| Successful script vectors (`error: null`) | 46 | match on all 46 | match on all 46 |
| Expected `Witness program hash mismatch` | 6 | mismatch on all 6 | mismatch on all 6 |
| Other errors reaching the root comparison | 96 | match, preserving the later error | match, preserving the later error |
| Stopped before root comparison | 4 | three control-size errors and one control-bit error | unchanged before comparison |
| Hybrid-key vectors | 8 | honest root on all 8 | same prefix on all 8 |

Thus the full and shortened comparisons have the same Boolean result on all 148 script vectors reaching the check. The other four never reach it. The six expected mismatches are not near-misses: their computed and expected roots have respectively 0, 1, 0, 0, 0 and 0 agreeing byte positions, and all six differ within the first 31 bytes. The Tripwire unit assertion at `src/test/p2mr_tests.cpp` lines 255-287 is also positive only and cannot exercise a near-miss rejection.

## The missing OP_TRUE near-miss

The existing `ecc_true` case needs no signature and executes `OP_TRUE` at nonzero depth. Its computed root is:

`c33a0854f8b5ef91ba988d30355e1f480e7ffee37ff8b63968d4ddf6d2847628`

Changing only the last program bit gives this different program:

`c33a0854f8b5ef91ba988d30355e1f480e7ffee37ff8b63968d4ddf6d2847629`

The pinned full comparison rejects that spend at line 2267. A first-31-byte comparison accepts it because bytes 0-30 are unchanged. With ordinary P2MR consensus flags and no ECC-disabled flag, execution then reaches the OP_TRUE leaf and succeeds; there is no signature or later false stack result to preserve the expected rejection. The two comparisons therefore differ on a valid, small test case, but not on any checked-in case.

The appropriate severity is informational. The pinned implementation performs the correct full comparison; the defect is the lack of regression evidence for that requirement.

## Reproduction

Run the independent stdlib script against the pinned node checkout:

```text
python3 findings/FND-362809/evidence/root_vectors.py /path/to/bitcoin-dev
```

Its complete output is in `evidence/root_vectors.out`. The important lines are:

```text
first31 comparator gives the full comparison's accept/reject decision on 148/148 well-formed rows
OP_TRUE near miss: full equality rejects; first31 comparator passes and OP_TRUE needs no signature
hybrid vectors: all 8/8 programs equal the honest computed root; no near-miss row
```

The script also verifies all 256 single-bit changes of `r` and `k_m` at each of four depths. No upstream code or contributor evidence was executed. The independent model ran only as Python 3; no node binary or prebuilt artifact was run. The model's SHA-256 is `84fba20d44d67da8864d426a4fbba9b4bfdd4c18f1f03f79ea4ed688c066e233`.

## Prior work and scope

`FND-336873` reports the analogous gap in bitcoin-hashstone. This finding does not reuse its mutation results or fixture census: it evaluates different pinned sources and obtains a separately computed distribution, with one of the six SHRINCSNET mismatch rows having one agreeing byte. `GRV-125641` explicitly left the SHRINCSNET vectors unchecked. `GRV-052089` and `GRV-214397` support the correctness of full equality but do not test this fixture set. `FND-172004` concerns stack counts, not root near-misses. Public listings of the node repository's pull requests through number 142 contain no P2MR near-miss program vector; its PR 109 concerns SHRINCS signature roots instead.

## Attribution

- `shrincsnet/bitcoin-dev` at commit `d8b78453361927175ce9c3c4465bd9294659f26a`, https://github.com/shrincsnet/bitcoin-dev/tree/d8b78453361927175ce9c3c4465bd9294659f26a, licensed under the MIT License. First party (ADR 0023, Template C). The two 32-byte values above are public output commitments, not secret key material.
- **PIN-EXT-ext-waystone-pr2-waystone** (`CC0-1.0 OR MIT`): `BitcoinWaystone/bips` at commit `e656aaba7c9838165a531de302e754f3c4307cac`, `bip-waystone.md`, https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md. Licensed as stated in that document. Read only; not copied into this repository.

## Method

The pinned commits and all front-matter blobs were recomputed locally. The full Waystone document, full P2MR helper files, all 2,524 lines of `interpreter.cpp`, the functional P2MR test, both vector files and the relevant hashing/storage code were read as data. An independent Python stdlib model parsed every fixture, recomputed tagged hashes and exhaustive single-bit boundaries, and produced the included output. Earlier findings and null results, open leads and follow-ups, and upstream issues and pull requests were checked before selecting the narrow vector-gap claim. No live or local network was used.

An independent panel (nemotron-3-ultra, kimi-k3.1-pro (a separate session)) was given this draft and the pinned sources for an independent cross-check. nemotron-3-ultra returned pass, independently confirming the full-width comparison, vector census, mismatch distances, hybrid roots, and OP_TRUE boundary. kimi-k3.1-pro returned revise: it reproduced the counts but identified three overbroad statements that said roots were recomputed for all 152 script vectors, although the model classifies four rows before calling its root function. I checked evidence/root_vectors.py lines 170-183 and agreed: it parses all 152 rows, computes roots for the 148 rows reaching the comparison, and classifies four earlier rejections. I narrowed the claim, front-matter evidence, and coverage-census wording accordingly; the substantive 148/152 result and finding are unchanged. No panel point was overruled.
