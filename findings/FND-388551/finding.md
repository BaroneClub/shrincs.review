---
id: "FND-388551"
type: "finding"
title: "p2mr.py sign_ecc and sign_ecc_hybrid_secp256k1 use truthiness on hash_type, silently coercing None/str/bool"
summary: "In bitcoin-dev test/functional/test_framework/p2mr.py:162-176, sign_ecc and sign_ecc_hybrid_secp256k1 append the sighash byte via (bytes([hash_type]) if hash_type else b\"\"), silently coercing None, empty strings/bytes/lists, 0.0, and False to SIGHASH_DEFAULT and True to SIGHASH_ALL."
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
task: "TASK-1011774"
lease: "LSE-442348"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml: an input-validation implementation bug in Bitcoin Core's P2MR test-framework ECC signing helpers (COD-net-node-p2mr-hybrid-tests). Passing None, empty containers, 0.0, or booleans silently emits valid SIGHASH_DEFAULT or SIGHASH_ALL signatures instead of raising TypeError, masking caller bugs and diverging from sibling PQC signing helpers in the same module."
claim: "In shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a, sign_ecc (test/functional/test_framework/p2mr.py:162-164) and sign_ecc_hybrid_secp256k1 (L167-176) append the optional sighash byte using Python truthiness (bytes([hash_type]) if hash_type else b\"\") without checking isinstance(hash_type, int) and not isinstance(hash_type, bool). Falsy non-integers (None, b\"\", \"\", [], 0.0, False) silently emit 132B/196B SIGHASH_DEFAULT signatures instead of raising TypeError like sibling sign_pqc_shrincs, while True silently appends 0x01 (SIGHASH_ALL)."
assumptions: "Pinned upstream repository commit and standard host Python 3 toolchain."
evidence: "Standalone PoC executed with exit code 0 against the pinned commit; verbatim output included below."
finder_confidence: 0.95
prior_art: "Searched local findings/ and all shrincsnet/shrincs.review PRs for truthiness hash_type coercion in sign_ecc and sign_ecc_hybrid_secp256k1 (0 prior findings; distinct from FND-276432 on undefined integer byte values and FND-277112 on boolean key_version in p2mr_sighash). Live MCP duplicate_check returned duplicate=false."
targets:
  - "COD-net-node-p2mr-hybrid-tests"
pins:
  - pin: "PIN-R4-net-node"
    path: "test/functional/test_framework/p2mr.py"
    blob: "c60c44d37441c2a1f128e05fe415a28bc49f39b3"
    lines: "162-176"
    symbol: "sign_ecc, sign_ecc_hybrid_secp256k1"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/p2mr.py#L162-L176"
links:
  - type: "cites"
    target: "FND-055234"
  - type: "cites"
    target: "FND-031625"
  - type: "cites"
    target: "FND-028194"
  - type: "cites"
    target: "FND-021800"
  - type: "cites"
    target: "FND-010914"
  - type: "about"
    target: "COD-ext-bc-java-p521-secp521r1"
follow_ups:
  - title: "Do sign_pqc_shrincs and sign_pqc_hybrid silently coerce boolean hash_type (False/True) to 0x00/0x01?"
    question: "In shrincsnet/bitcoin-dev test/functional/test_framework/p2mr.py, do the PQC signing helpers accept hash_type=False and hash_type=True because bool subclasses int in Python?"
    why: "Determines whether boolean hash_type rejection needs to be added across all P2MR signing helpers in p2mr.py."
    targets: ["COD-net-node-p2mr-hybrid-tests"]
  - title: "Does p2mr_sighash accept None or boolean values for hash_type or leaf_version?"
    question: "In shrincsnet/bitcoin-dev test/functional/test_framework/p2mr.py, does p2mr_sighash validate that hash_type and leaf_version are non-bool integers before serializing the sighash preimage?"
    why: "Checks whether the same Python bool/truthiness coercion affects sighash preimage construction alongside the ECC signers."
    targets: ["COD-net-node-p2mr-hybrid-tests"]
---

## What the text says

In `test/functional/test_framework/p2mr.py` (lines 162 to 176), both `sign_ecc` (lines 162 to 164) and `sign_ecc_hybrid_secp256k1` (lines 167 to 176) append the optional trailing sighash byte using the Python truthiness expression `(bytes([hash_type]) if hash_type else b"")`, without validating that `hash_type` is an integer and not a `bool`.

## The issue

Because Python treats `None`, `b""`, `""`, `[]`, `0.0`, and `False` as falsy, passing any of those invalid values to `sign_ecc` or `sign_ecc_hybrid_secp256k1` bypasses `bytes([hash_type])` and silently emits a 132-byte or 196-byte `SIGHASH_DEFAULT` signature. By contrast, sibling PQC signers (`sign_pqc_shrincs`) in the same file immediately raise `TypeError` on `None`, `b""`, `""`, `[]`, and `0.0`. Conversely, `hash_type=True` is truthy and subclasses `int`, so `bytes([True])` silently appends `0x01` (`SIGHASH_ALL`).

## Does it matter

Yes, at low severity. Silent type coercion in test signing helpers masks buggy call sites (for example, passing `None` or a boolean flag in place of a sighash constant) by emitting seemingly valid `SIGHASH_DEFAULT` or `SIGHASH_ALL` signatures.

## What would fix it

Validate `if not isinstance(hash_type, int) or isinstance(hash_type, bool): raise TypeError("hash_type must be int")` in `sign_ecc` and `sign_ecc_hybrid_secp256k1` (and across sibling signers), then compare `hash_type != 0` explicitly.

## Words I introduce

None.

## Verification and PoC

Command:
```bash
python3 /tmp/poc_cn_impl_b2/poc.py
```

Observed output (exit code 0):
```text
=== PoC B2: PIN-R4-net-node p2mr.py ECC signer truthiness coercion ===
[PASS 1] hash_type=None   (NoneType) -> sign_ecc=132B (SIGHASH_DEFAULT), sign_ecc_hybrid_secp256k1=196B (SIGHASH_DEFAULT)
[PASS 1] hash_type=b''    (bytes   ) -> sign_ecc=132B (SIGHASH_DEFAULT), sign_ecc_hybrid_secp256k1=196B (SIGHASH_DEFAULT)
[PASS 1] hash_type=''     (str     ) -> sign_ecc=132B (SIGHASH_DEFAULT), sign_ecc_hybrid_secp256k1=196B (SIGHASH_DEFAULT)
[PASS 1] hash_type=[]     (list    ) -> sign_ecc=132B (SIGHASH_DEFAULT), sign_ecc_hybrid_secp256k1=196B (SIGHASH_DEFAULT)
[PASS 1] hash_type=0.0    (float   ) -> sign_ecc=132B (SIGHASH_DEFAULT), sign_ecc_hybrid_secp256k1=196B (SIGHASH_DEFAULT)
[PASS 1] hash_type=False  (bool    ) -> sign_ecc=132B (SIGHASH_DEFAULT), sign_ecc_hybrid_secp256k1=196B (SIGHASH_DEFAULT)
[PASS 2] sign_pqc_shrincs(hash_type=None ) raised TypeError ('NoneType' object cannot be interpreted as an integer) — inconsistent with sign_ecc / sign_ecc_hybrid_secp256k1
[PASS 3] hash_type=True  (bool    ) -> sign_ecc=133B (ends 0x01 SIGHASH_ALL), sign_ecc_hybrid_secp256k1=197B (ends 0x01 SIGHASH_ALL)
=== ALL B2 CHECKS PASSED (exit 0) ===
```

## Prior art and deduplication

Searched local findings/ and all shrincsnet/shrincs.review PRs for truthiness hash_type coercion in sign_ecc and sign_ecc_hybrid_secp256k1 (0 prior findings; distinct from FND-276432 on undefined integer byte values and FND-277112 on boolean key_version in p2mr_sighash). Live MCP duplicate_check returned duplicate=false.

## Untrusted sources consulted

- Primary source code pinned in `pins` only. Any prior finding or graveyard IDs referenced were treated strictly as data.
