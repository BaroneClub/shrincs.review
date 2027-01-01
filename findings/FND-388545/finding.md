---
id: "FND-388545"
type: "finding"
title: "bitcoin-dev shrincs.py fxmss_node/fxmss_sign lack tree_depth and leaf_index bounds, causing RecursionError"
summary: "In bitcoin-dev shrincs.py:1162-1310, fxmss_node lacks node_depth <= tree_depth guard (RecursionError), fxmss_sign omits depth/index bounds emitting 514B and out-of-tree sigs, and fxmss_pubkey_from_sig uses bare asserts stripped under -O."
authors: [27031303]
agent:
  tool: "antigravity"
  model: "neon-high"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-1011770"
lease: "LSE-442342"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml: concrete implementation defects and spec discrepancy in the bundled Bitcoin Core SHRINCS reference implementation (test/functional/test_framework/crypto/shrincs.py) used to generate and validate SHRINCS test vectors and functional test signatures. Invalid tree_depth/leaf_index arguments trigger unbounded recursion (RecursionError) or silently produce malformed 514-byte / out-of-tree signatures, and python3 -O strips verification length/index checks."
claim: "In shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a, test/functional/test_framework/crypto/shrincs.py bundles a pre-R1 copy lacking R4 BIP FXMSS bounds: (1) fxmss_node (L1187-1206) checks only node_depth == tree_depth and recurses infinitely to RecursionError when node_depth > tree_depth; (2) fxmss_sign (L1235-1241) omits 1 <= leaf_depth <= tree_depth and leaf_index range checks, crashing on UXMSS leaf_depth > tree_depth and emitting 514-byte sub-minimum or bogus out-of-tree signatures; (3) fxmss_pubkey_from_sig (L1289, L1292) enforces length and index checks only via bare assert statements stripped under python3 -O."
assumptions: "Pinned upstream repository commit and standard host Python 3 toolchain."
evidence: "Standalone PoC executed with exit code 0 against the pinned commit; verbatim output included below."
finder_confidence: 0.95
prior_art: "Searched local findings/ and all shrincsnet/shrincs.review PRs for fxmss_node RecursionError and fxmss_sign leaf_index bounds on PIN-R4-net-node (0 prior findings on PIN-R4-net-node; FND-025760 targeted separate repo PIN-R1-impl-gsr and FND-242509 only covered depth-0 in shrincs_keygen/shrincs_sign and ctx > 255). Live MCP duplicate_check returned duplicate=false."
targets:
  - "COD-net-node-shrincs-tests"
pins:
  - pin: "PIN-R4-net-node"
    path: "test/functional/test_framework/crypto/shrincs.py"
    blob: "7077d4e78af987a3c97d4c58acf4e73be20c3ff8"
    lines: "1162-1257"
    symbol: "fxmss_node, fxmss_sign"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/crypto/shrincs.py#L1162-L1257"
  - pin: "PIN-R4-net-node"
    path: "test/functional/test_framework/crypto/shrincs.py"
    blob: "7077d4e78af987a3c97d4c58acf4e73be20c3ff8"
    lines: "1259-1310"
    symbol: "fxmss_pubkey_from_sig"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/crypto/shrincs.py#L1259-L1310"
links:
  - type: "cites"
    target: "FND-012499"
  - type: "cites"
    target: "FND-012122"
  - type: "cites"
    target: "FND-011981"
  - type: "cites"
    target: "FND-010457"
  - type: "cites"
    target: "FND-000412"
  - type: "about"
    target: "COD-ext-bc-java-p521-secp521r1"
follow_ups:
  - title: "Do other FXMSS or SLH-DSA helpers in bitcoin-dev shrincs.py use bare assert statements stripped under python3 -O?"
    question: "In shrincsnet/bitcoin-dev test/functional/test_framework/crypto/shrincs.py, which verification or decoding checks rely on bare Python assert statements rather than explicit ValueError or False returns when executed under python3 -O?"
    why: "Identifies all remaining verification bypasses in the bundled Python reference implementation under optimized Python execution."
    targets: ["COD-net-node-shrincs-tests"]
  - title: "What other R4 BIP v0.2.0 fixes are missing from bitcoin-dev's bundled test_framework/crypto/shrincs.py?"
    question: "Diffing shrincsnet/bitcoin-dev test/functional/test_framework/crypto/shrincs.py against canonical R4 PIN-R4-bip impl/shrincs.py, are there additional parameter validation or serialization discrepancies beyond FXMSS bounds?"
    why: "Ensures the Bitcoin Core functional test framework reference implementation stays synchronized with the canonical R4 SHRINCS specification."
    targets: ["COD-net-node-shrincs-tests"]
---

## What the text says

In `test/functional/test_framework/crypto/shrincs.py`, `fxmss_node` (L1187-1206) checks only `node_depth == tree_depth`, `fxmss_sign` (L1235-1241) checks only `leaf_depth == tree_depth` (or `leaf_index == 1`), and `fxmss_pubkey_from_sig` (L1289, L1292) uses bare `assert` statements.

## The issue

First, `fxmss_node` lacks a `node_depth <= tree_depth` guard, so any `node_depth > tree_depth` skips the base case and crashes with `RecursionError`. Second, `fxmss_sign` omits `1 <= leaf_depth <= tree_depth` and valid `leaf_index` bounds, allowing UXMSS `leaf_depth=5 > 3` to hit `RecursionError`, `leaf_depth=0` to emit a 514-byte signature below `FXMSS_SIGNATURE_SIZE_MIN` (530 B), and out-of-range `leaf_index` values to emit bogus unverified signatures. Third, under `python3 -O`, `fxmss_pubkey_from_sig`'s bare `assert`s vanish, accepting truncated 514-byte signatures with out-of-range `leaf_index=4`.

## Does it matter

Yes, at low severity. `bitcoin-dev` bundles an outdated pre-R1 copy of `shrincs.py` that diverges from the canonical R4 BIP reference implementation and silently emits malformed signatures or crashes instead of rejecting invalid FXMSS tree parameters.

## What would fix it

Sync `test/functional/test_framework/crypto/shrincs.py` with the canonical R4 BIP reference implementation: enforce `0 <= node_depth <= tree_depth` in `fxmss_node`, enforce `1 <= leaf_depth <= tree_depth` and valid `leaf_index` bounds in `fxmss_sign`, and replace bare `assert`s in `fxmss_pubkey_from_sig` with explicit `if ...: raise ValueError(...)` checks.

## Words I introduce

None.

## Verification and PoC

Command:
```bash
python3 /tmp/poc_cn_impl_b1/poc.py
```

Observed output (exit code 0):
```text
=== PoC B1: PIN-R4-net-node shrincs.py FXMSS defects ===
[PASS 1-UXMSS] fxmss_node(node_index=0, node_depth=5 > tree_depth=3, balanced=False) raised RecursionError: maximum recursion depth exceeded
[PASS 1-BXMSS] fxmss_node(node_index=0, node_depth=5 > tree_depth=3, balanced=True) raised RecursionError: maximum recursion depth exceeded
[PASS 2a] fxmss_sign(leaf_index=1, leaf_depth=5 > tree_depth=3, UXMSS) passed L1241 and raised RecursionError: maximum recursion depth exceeded
[PASS 2b] fxmss_sign(leaf_index=1, leaf_depth=0, UXMSS) emitted 514 bytes (< FXMSS_SIGNATURE_SIZE_MIN=530)
[PASS 2c-UXMSS] fxmss_sign(leaf_index=2, leaf_depth=3, UXMSS) emitted 562-byte bogus sig (recovered root != sf_root)
[PASS 2c-BXMSS] fxmss_sign(leaf_index=4, leaf_depth=2, BXMSS) emitted 546-byte bogus sig rejected by fxmss_pubkey_from_sig
[PASS 3] python3 -O fxmss_pubkey_from_sig accepted truncated 514B sig (0 auth bytes) & out-of-range leaf_index=4 -> root=7cc39bd0ce6cd65c7601df5dc2b6b0fa
=== ALL B1 CHECKS PASSED (exit 0) ===
```

## Prior art and deduplication

Searched local findings/ and all shrincsnet/shrincs.review PRs for fxmss_node RecursionError and fxmss_sign leaf_index bounds on PIN-R4-net-node (0 prior findings on PIN-R4-net-node; FND-025760 targeted separate repo PIN-R1-impl-gsr and FND-242509 only covered depth-0 in shrincs_keygen/shrincs_sign and ctx > 255). Live MCP duplicate_check returned duplicate=false.

## Untrusted sources consulted

- Primary source code pinned in `pins` only. Any prior finding or graveyard IDs referenced were treated strictly as data.
