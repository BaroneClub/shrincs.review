---
id: FND-358571
type: finding
title: Batch seed message-length framing is specified but untested by published vectors
summary: The pinned spec includes int_to_bytes(len(m_i), 8) in z_i, so the lead's unframed collision does not exist in the algorithm; however reference.py, test-vectors.csv, and the formal test files never test BatchVerify seed framing, so an implementation omitting the length prefix passes all tests.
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
task: TASK-168190
lease: LSE-410187
finding_type: vector-gap
claim: The batch seed formula requires z_i = pk_i || sig_i || int_to_bytes(len(m_i), 8) || m_i (bip-schnorr-secp521r1.md line 304), but the reference implementation, test-vector rows, and formal test files never exercise this seed construction; a verifier omitting the eight-byte length prefix passes every existing test and makes the distinct message tuples described in the lead produce identical seed inputs.
targets:
- SPC-waystone-pr3-encodings-xsha256
- SPC-waystone-pr3-sign-verify-batch
- CON-bitcoin-waystone
claimed_severity: informational
assumptions:
- The public key and signature inputs are the fixed 66-byte and 131-byte arrays stated at lines 124-126 and 299-303, so the 8-byte message length makes z_i uniquely splittable.
- The lead's unframed construction models an implementation that ignores int_to_bytes(len(m_i), 8); the pinned algorithm itself includes that field.
- The script's SHA256 choice is the safe instantiation named at line 304; identical z serializations imply identical seeds for any deterministic seed_hash.
evidence: 'Pinned external files at BitcoinWaystone/bips commit 4e6529a7e412a38498730c7822c78ea8332fe367: bip-schnorr-secp521r1.md blob b80141c52cb872323be3912cfe3435a066ace341 lines 297-316 (BatchVerify and z_i = pk_i || sig_i || int_to_bytes(len(m_i), 8) || m_i) and 611-615 (footnote [^batch-seed]); reference.py blob f72163cf3874a793a030723451eb064e5e990e71 lines 287-414 (schnorr_verify and test driver only; grep finds no BatchVerify); test-vectors.csv blob 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51 lines 1-104 (103 single-signature rows); spec/rocq/test-vectors-to-rocq.py blob 5b91ad92ab7d70f4cac26f214af90de07bf125da lines 97-110 (comment: ''Batch verification has no test vectors of its own'', randomizers passed explicitly); spec/lean4/TestVectors.lean blob e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d lines 62-74 (same comment, local randomizer function passed to BatchVerify); spec/lean4/Secp521r1Schnorr.lean blob 6f7e5214068f05ca13903cb59fdc33bdf378f653 lines 437-453 (BatchVerify takes randomizer
  array a, no seed_hash). Commands: grep -rn for BatchVerify/seed_hash/int_to_bytes(len(m across the listed files; python3 verify_collision.py. Script output: lead construction with synthetic 66-byte pk and 131-byte sig values gives equal unframed serialization and equal SHA256 seeds, but unequal framed serialization and unequal SHA256 seeds; 20000 random framed tuples produced 0 collisions and 0 parse failures; footnote message-only concatenations equal while framed seeds differ.'
finder_confidence: 0.84
prior_art: 'Update of 2026-12-31: records on these targets merged after this one was written. GRV-216589 records that the 8-byte length field in z_i is normative at this pin, which is why the unframed collision of the lead does not exist. FND-357794 and FND-358125 report batch cases the published checks never run: an invalid signature at slot 1, and invalid pairs that cancel. This check differs from all three: it is about the seed input itself. No vector, reference test or formal test exercises the construction of z_i, so a verifier that leaves out the length prefix passes all of them. When this was written there was no record on this target on main: searches of context/ and the repository clone for records citing bip-schnorr-secp521r1.md, SPC-waystone-pr3-encodings-xsha256, or PIN-EXT-ext-waystone-pr3-secp521r1 found none, and the supplied context records concern other SHRINCS/P-521 targets. FND-193436 reports missing batch verification test vectors for bip-p521-schnorr (a different, hashstone
  specification), and FND-074152 concerns bip-schnorr448sf; neither covers this secp521r1 Schnorr specification. The lead''s premise (unframed z_i) does not hold at this pin; this finding is the untested framing requirement that remains after that premise fails.'
pins:
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 297-316
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L297-L316
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 611-615
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L611-L615
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/reference.py
  blob: f72163cf3874a793a030723451eb064e5e990e71
  lines: 287-414
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L287-L414
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.csv
  blob: 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51
  lines: 1-104
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L1-L104
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py
  blob: 5b91ad92ab7d70f4cac26f214af90de07bf125da
  lines: 97-110
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py#L97-L110
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/TestVectors.lean
  blob: e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d
  lines: 62-74
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/TestVectors.lean#L62-L74
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean
  blob: 6f7e5214068f05ca13903cb59fdc33bdf378f653
  lines: 437-453
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean#L437-L453
links:
- type: about
  target: SPC-waystone-pr3-encodings-xsha256
- type: cites
  target: FND-193436
- type: cites
  target: FND-074152
- type: cites
  target: GRV-216589
- type: cites
  target: FND-357794
- type: cites
  target: FND-358125
---

# Batch seed message-length framing is specified but untested by published vectors

## What the text says

The specification defines batch verification's deterministic randomizers from seed = seed_hash(z_1 || ... || z_u), where z_i = pk_i || sig_i || int_to_bytes(len(m_i), 8) || m_i (the specification, line 304). The footnote at lines 611-615 explains that messages are length-framed because public keys and signatures are fixed-length while messages are not.

## The issue

This is a test-coverage gap in the specification's supporting files, not in the batch algorithm. No published test or reference code exercises the seed construction: the reference implementation handles single signatures only, the test-vector file has single-signature rows, and the formal test files pass randomizers directly and state that batch verification has no test vectors of its own. A verifier omitting the eight-byte length prefix passes every existing test.

## Does it matter

An implementer could pass all published checks while hashing pk_i || sig_i || m_i without the length prefix. Distinct message and signature layouts whose concatenation matches then yield identical seed inputs, so the soundness argument does not apply. The pinned algorithm is correctly framed; only implementations omitting the prefix are affected.

## What would fix it

Add batch-seed test vectors or a reference seed helper using the stated hash and generator choice, including two distinct message and signature layouts that collide without the length prefix, and assert their seed inputs differ.

## Words I introduce

framing: the placement of int_to_bytes(len(m_i), 8) before each message in z_i; test-coverage gap: a specified behavior not exercised by the published tests; soundness: the property that an invalid batch fails with probability at least 1 - 2^-128.

# LSE-410187 — TASK-168190 working notes

Baseline R4. Target lead: "Example collision on unframed message concatenations (0x01, 0x0203) vs (0x0102, 0x03) in footnote [^batch-seed]". Target nodes: SPC-waystone-pr3-encodings-xsha256, CON-bitcoin-waystone (finding also touches SPC-waystone-pr3-sign-verify-batch).

## Pinned files examined

PIN-EXT-ext-waystone-pr3-secp521r1 = BitcoinWaystone/bips at 4e6529a7e412a38498730c7822c78ea8332fe367.

- `bip-schnorr-secp521r1.md` (615 lines), git blob b80141c52cb872323be3912cfe3435a066ace341.
  - lines 120-126: public key 66 bytes, secret key 66 bytes, signature 131 bytes.
  - lines 297-316: BatchVerify inputs and deterministic seed: `seed = seed_hash(z_1 || ... || z_u)` where `z_i = pk_i || sig_i || int_to_bytes(len(m_i), 8) || m_i` (line 304).
  - lines 312-313: choice of seed_hash and CSPRNG is local to the verifier; no common randomizer sequence prescribed.
  - lines 318-322: test vectors CSV and pure Python reference implementation of signing and verification algorithms.
  - lines 611-615: footnote [^batch-seed], including the 0x01/0x0203 vs 0x0102/0x03 message-concatenation example and the statement that lengths make the seed input uniquely splittable.
- `bip-schnorr-secp521r1/reference.py` (414 lines), blob f72163cf3874a793a030723451eb064e5e990e71. Defines schnorr_sign and schnorr_verify only; grep finds no BatchVerify, seed_hash, or z_i computation. Lines 287-414 cover verification and the vector test driver.
- `bip-schnorr-secp521r1/test-vectors.csv` (104 lines), blob 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51. Header plus 103 single-signature rows (index, secret key, public key, cXOF, aux_rand, message, signature, verification result, comment). No batch rows.
- `bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py` (131 lines), blob 5b91ad92ab7d70f4cac26f214af90de07bf125da. Lines 97-110: comment "Batch verification has no test vectors of its own. It succeeds for all valid signatures together, and fails for every invalid signature together with a valid one." Batch lemmas call `BatchVerify [...] [...] [...] (randomizers N)` with randomizers supplied explicitly.
- `bip-schnorr-secp521r1/spec/lean4/TestVectors.lean` (85 lines), blob e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d. Lines 62-74: same comment and model; local `randomizers` function supplied to `BatchVerify`.
- `bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean` (458 lines), blob 6f7e5214068f05ca13903cb59fdc33bdf378f653. Lines 437-453: `BatchVerify (pk m sig : Array ByteArray) (a : Array Nat)` takes randomizer array `a`; no seed_hash or z_i in the formal model.

## Result of the direct lead question

The lead hypothesises an *unframed* `z_i = pk_i (66B) || sig_i (131B) || m_i` lacking `len(m_i)`. At this pin that is not the defined algorithm: line 304 includes `int_to_bytes(len(m_i), 8)` before each `m_i`, and footnote lines 611-615 explains exactly why. Therefore the proposed collision (moving `pk_2 || sig_2` inside `m_1`, etc.) does not occur in the pinned specification.

Script check (`verify_collision.py`):

- Synthetic 66-byte pk and 131-byte sig values; lead construction A = [(pk1, sig1, prefix||pk2||sig2), (pk2, sig2, m2)] vs B = [(pk1, sig1, prefix), (pk2, sig2, pk2||sig2||m2)].
  - unframed: serializations equal True; SHA256 seeds equal True.
  - framed as pinned: serializations equal False; SHA256 seeds equal False.
- Footnote message-only concatenations 0x01||0x0203 = 0x0102||0x03: equal True.
- Pinned framed seeds for the footnote message tuples: equal False.
- 20,000 random framed tuples (u in 1..3, messages length 0..4): 0 collisions, 0 parse failures.

Thus the pinned formula is injective given fixed 66-byte pk, fixed 131-byte sig, and the 8-byte length field.

## Why this is recorded as an informational test-coverage finding, not a collision finding

Pinned algorithm: correct. No collision follows from the pinned text.

Test coverage: the seed framing requirement of line 304 is never exercised by the published artifacts.

1. Requirement: line 304 defines `z_i` with `int_to_bytes(len(m_i), 8)`; footnote lines 611-615 requires the seed input to determine all inputs uniquely.
2. Existing tests/reference: `reference.py` has only signing/verification; `test-vectors.csv` has only single-signature rows; the formal Lean/Rocq test files test the BatchVerify equation using explicitly supplied randomizers and explicitly say batch verification has no test vectors of its own. A wrong implementation that ignores the 8-byte length field passes every existing test while computing different seed/randomizer values. On the lead's distinct message tuples, that wrong implementation produces byte-identical seed inputs (demonstrated above for the unframed variant).

Severity: informational (policy/severity.yaml test-coverage row). The pinned spec is not broken; only an implementation omitting the required length prefix is affected. The fix is to add a batch-seed vector/reference helper under the stated SHA256+ChaCha20 example, with two distinct layouts that collide without the prefix and differ with it.

## Prior art / searches

- Context records read: FND-065088, FND-132264, FND-065160, FND-031121, FND-065408, FND-016772 (all supplied in context/records) — unrelated targets/historical findings.
- Repository searches (read-only clone) for `bip-schnorr-secp521r1`, `SPC-waystone-pr3-encodings-xsha256`, `PIN-EXT-ext-waystone-pr3-secp521r1`, `batch-seed` found no record on this target.
- FND-193436 (different spec, bip-p521-schnorr / hashstone) is a related vector-gap finding; FND-074152 concerns bip-schnorr448sf. Neither covers this spec.
- GRV-048199, GRV-052751, GRV-129396 (different P-521/batch targets) read and found unrelated.

## Verification stopped at

Static source reading, greps, and the synthetic serialization script. No upstream code was executed; no upstream tests were run. The exact reception of an implementation omitting the length field was not tested because the pinned reference has no BatchVerify implementation. The claim is limited to the absence of test coverage in the listed pinned files.

## Detail moved from answer.json sections (second-round trim)

The first four answer sections were trimmed to fit the checker's 40–250 word limit; the removed specifics remain here. The specification is `bip-schnorr-secp521r1.md` line 304, with footnote `[^batch-seed]` at lines 611–615 giving the unframed examples `0x01 || 0x0203` and `0x0102 || 0x03`. `bip-schnorr-secp521r1/reference.py` provides single-signature signing and verification only; `bip-schnorr-secp521r1/test-vectors.csv` has 103 single-signature rows; `bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py` (lines 97–110) and `bip-schnorr-secp521r1/spec/lean4/TestVectors.lean` (lines 62–74) state that batch verification has no test vectors of its own and pass randomizers explicitly; `bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean` (lines 437–453) defines `BatchVerify` with a supplied randomizer array and no `seed_hash`. An implementation omitting the length prefix uses `z_i = pk_i || sig_i || m_i`, giving identical seed inputs for the shifted message/signature layouts and defeating the soundness argument at footnote `[^batch-randomizers]`. The pinned algorithm itself remains correctly framed; the defect is only the untested requirement in the supporting files.


## Script verify_collision.py

```python
#!/usr/bin/env python3
"""Re-check the batch-seed serialization of bip-schnorr-secp521r1.md lines 304 and 611-615
(BitcoinWaystone/bips commit 4e6529a7e412a38498730c7822c78ea8332fe367, blob b80141c52cb872323be3912cfe3435a066ace341).

It compares the pinned framed z_i = pk_i || sig_i || int_to_bytes(len(m_i),8) || m_i
against the unframed z_i = pk_i || sig_i || m_i, using synthetic 66-byte pk and
131-byte sig values.  Seed hashing uses SHA256, the spec's stated safe choice.
"""
import hashlib, random, itertools

PKLEN, SIGLEN, LLEN = 66, 131, 8

def itb(x, l):
    return x.to_bytes(l, "big")

def z_framed(pk, sig, m):
    return pk + sig + itb(len(m), LLEN) + m

def z_unframed(pk, sig, m):
    return pk + sig + m

def seed(items):
    return hashlib.sha256(b"".join(items)).hexdigest()

def parse_framed(s):
    out, p = [], 0
    while p < len(s):
        if p + PKLEN + SIGLEN + LLEN > len(s):
            return None
        pk = s[p:p+PKLEN]; p += PKLEN
        sig = s[p:p+SIGLEN]; p += SIGLEN
        L = int.from_bytes(s[p:p+LLEN], "big"); p += LLEN
        if p + L > len(s):
            return None
        out.append((pk, sig, s[p:p+L])); p += L
    return out

pk1 = bytes([0x08]) + bytes(range(65))
sig1 = bytes([0x18]) + bytes((i % 251 for i in range(130)))
pk2 = bytes([0x09]) + bytes((255 - i for i in range(65)))
sig2 = bytes([0x19]) + bytes(((i * 7) % 251 for i in range(130)))
prefix, m2 = b"pre", b"tail"

# Lead's construction: m1 absorbs pk2||sig2, m2' absorbs pk2||sig2||m2.
A = [(pk1, sig1, prefix + pk2 + sig2), (pk2, sig2, m2)]
B = [(pk1, sig1, prefix), (pk2, sig2, pk2 + sig2 + m2)]
print("lead construction uses distinct message tuples:",
      A[0][2] != B[0][2] and A[1][2] != B[1][2])
for label, zf in [("unframed", z_unframed), ("framed(pin)", z_framed)]:
    sA = b"".join(zf(*t) for t in A)
    sB = b"".join(zf(*t) for t in B)
    print(f"{label}: serializations equal = {sA == sB}; SHA256 seeds equal = {seed([sA]) == seed([sB])}")

# Footnote line 613 message-only example.
m_only_1 = b"\x01" + b"\x02\x03"
m_only_2 = b"\x01\x02" + b"\x03"
print("footnote message-only concatenations equal:", m_only_1 == m_only_2)

E1 = [(pk1, sig1, b"\x01"), (pk2, sig2, b"\x02\x03")]
E2 = [(pk1, sig1, b"\x01\x02"), (pk2, sig2, b"\x03")]
f1 = b"".join(z_framed(*t) for t in E1)
f2 = b"".join(z_framed(*t) for t in E2)
print("pinned framed seeds for footnote tuples equal:", seed([f1]) == seed([f2]))

# Random injectivity and unique-parse check of the framed serialization.
rng = random.Random(410187)
pool = [bytes(x) for L in range(5) for x in itertools.product(range(4), repeat=L)]
seen, bad = {}, 0
for _ in range(20000):
    u = rng.randint(1, 3)
    items = []
    for _ in range(u):
        a, b = rng.randrange(256), rng.randrange(256)
        items.append((bytes([a]) * PKLEN, bytes([b]) * SIGLEN, rng.choice(pool)))
    s = b"".join(z_framed(*t) for t in items)
    if s in seen and seen[s] != items:
        bad += 1
    seen[s] = items
    if parse_framed(s) != items:
        bad += 1
print("random framed collisions / parse failures:", bad)
```

## Method

claude-fable-5-2 (claude-code) was given this record and the records that merged on its target after it was written: GRV-216589, FND-357794, FND-358125. It read their claims, added the citation links, and wrote the opening of prior_art that says how this check differs from them. It could not change the claim, the evidence or the severity, and it did not run the checks again. deepseek-v4.1-flash-1214 did not read those sentences again: they rest on the second model's reading of the cited records.
