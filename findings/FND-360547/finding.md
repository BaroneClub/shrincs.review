---
id: FND-360547
type: finding
title: ChaCha20 32-bit counter repeats BatchVerify randomizers past u = 2^34 + 1
summary: bip-schnorr-secp521r1.md line 304 recommends RFC 8439 ChaCha20 with no capacity bound. Its 32-bit block counter repeats blocks after 2^32 blocks, so randomizers repeat at u > 2^34 + 1; crafted invalid signatures cancel and BatchVerify succeeds, contrary to line 316. Such batches exceed 2 TiB.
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
task: TASK-166411
lease: LSE-412199
finding_type: discrepancy
claim: bip-schnorr-secp521r1.md line 304 recommends RFC 8439 ChaCha20 keyed by seed as a safe CSPRNG for BatchVerify's u-1 128-bit randomizers, but RFC 8439's 32-bit block counter repeats its 64-byte blocks after 2^32 blocks (256 GiB, 2^34 randomizers at four per block). At u > 2^34 + 1 the randomizers repeat with period 2^34, so an adversary can place crafted invalid signatures D_i = delta*G and D_j = -delta*G at equal-weight positions (positions 2 and 2^34 + 2 for u = 2^34 + 2); their terms cancel and BatchVerify succeeds, contrary to line 316's statement that an invalid batch succeeds with at most negligible probability.
targets:
- SPC-waystone-pr3-sign-verify-batch
claimed_severity: low
severity_argument: 'The stated BatchVerify soundness bound (line 316: at most negligible probability when any signature is invalid) fails on a permitted input: with the line 304 recommended RFC 8439 ChaCha20 instantiation, u > 2^34 + 1 repeats randomizers and crafted invalid signatures cancel, so BatchVerify accepts them. Reaching this requires at least 2^34 + 2 signatures (>2.05 TiB of 131-byte signatures and >3.2 TiB of seed_hash input), far beyond a Bitcoin block or practical verifier; no plausible deployment path breaks, which matches the low row rather than a practical security failure.'
assumptions:
- RFC 8439 ChaCha20 is the IETF variant with a 32-bit block counter, 96-bit nonce, and 64-byte output blocks; the RFC is cited at line 304 but its text is not itself in sources.txt.
- The recommended CSPRNG maps consecutive 16-byte ChaCha20 output chunks to a_2..a_u in order, four per 64-byte block; consuming fewer chunks per block makes repetition occur no later than this.
- Any fixed nonce and initial counter (0 or 1) still gives period 2^32 blocks because the counter word is 32 bits.
- The algorithm places no upper bound on u; u is described only as the number of signatures.
- An adversary holding a secret key d for public key P can craft an invalid signature with chosen D = delta*G by taking R = kG, e = hash(point_to_bytes(R) || point_to_bytes(P) || m), and s = (k + e*d + delta) mod n; this uses only its own key and public algorithm steps.
evidence: 'Pinned files: bip-schnorr-secp521r1.md blob b80141c52cb872323be3912cfe3435a066ace341 lines 304-316 (BatchVerify and the soundness claim) and lines 597-615 (Footnote ^batch-randomizers: D_i definition, the 2^-128 argument, and the implicit CSPRNG-random-function condition); bip-0340.mediawiki blob f241effd77c275ee776ecf555629c9721a9d97ef line 205 uses the same unqualified ChaCha20 recommendation. No BatchVerify randomizer generator, ChaCha20 code, or BatchVerify test vector exists in the pinned reference.py/spec files (grep for batch/Chacha in reference.py, test-vectors.py, test-vectors.csv, spec, proofs found BatchVerify only as a function taking explicit randomizer list a, and no ChaCha20). Ran python3 check_chacha_wrap.py: standard RFC 8439 block function gives block(counter=0)==block(counter=2^32), block(counter=1)==block(counter=2^32+1), 2^32 blocks = 274,877,906,944 bytes = 256 GiB = 2^34 128-bit draws; u-1=2^34 at u=2^34+1 has no repeat; first repeated randomizer is a_{2^34+2}=a_2
  at u=2^34+2=17,179,869,186, chunk index 2^34; 131*u = 2,250,562,863,366 bytes = 2.047 TiB; minimal 205-byte z_i input gives 3,522,873,183,130 bytes = 3.203 TiB. Ran python3 check_cancel.py: with secp521r1 parameters and d=12345, constructed two validly encoded 131-byte signatures whose D points are delta*G and -delta*G for delta=7, both individual equations fail, D1+D2=infinity, and a*D1+a*D2=infinity when a_i=a_j=a, confirming the cancellation identity; the 2^34+2 batch is only conceptual (the script checks the two-signature algebra, not a full 17-billion-entry run).'
finder_confidence: 0.86
prior_art: 'No record on this target (SPC-waystone-pr3-sign-verify-batch) appears in context; only REV-042259 reviews the target node. The nearby records concern other files: GRV-049302 and FND-074152/FND-330104 concern the separate bip-schnorr448sf.md batch ChaCha20 procedure (which explicitly requires fallback before stream exhaustion/wraparound at its line 175), and FND-025192 concerns a Rust prf_msg u32 block counter. None reports the missing capacity bound in bip-schnorr-secp521r1.md line 304.'
pins:
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 304-316
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L304-L316
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 597-615
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L597-L615
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-0340.mediawiki
  blob: f241effd77c275ee776ecf555629c9721a9d97ef
  lines: 196-215
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-0340.mediawiki#L196-L215
links:
- type: about
  target: SPC-waystone-pr3-sign-verify-batch
- type: cites
  target: GRV-049302
- type: cites
  target: FND-074152
- type: cites
  target: FND-330104
- type: cites
  target: FND-025192
- type: cites
  target: GRV-216672
- type: cites
  target: GRV-216347
---

# ChaCha20 32-bit counter repeats BatchVerify randomizers past u = 2^34 + 1

## What the text says

bip-schnorr-secp521r1.md, line 304, recommends RFC 8439 ChaCha20 keyed by seed to generate BatchVerify's 128-bit randomizers a_2..a_u, and lines 312-313 leave the CSPRNG choice local. Line 316 says an invalid batch succeeds with at most negligible probability; footnote lines 603-604 base this on uniform a_j and a CSPRNG acting as a random function, with no u bound.

## The issue

RFC 8439 ChaCha20 has a 32-bit block counter, so its 64-byte blocks repeat after 2^32 blocks (256 GiB). Four 128-bit randomizers per block therefore repeat with period 2^34, giving a_i = a_{i+2^34}. The draft bounds neither u nor the counter, and requires no reseeding or fallback. At u = 2^34 + 2, two crafted invalid signatures with D_i + D_j = the point at infinity at positions 2 and 2^34 + 2 have equal weights, cancel, and make BatchVerify succeed, contradicting line 316.

## Does it matter

An implementer following line 304 obtains a verifier that accepts a batch containing invalid signatures past u = 2^34 + 1. The smallest such batch has 2^34 + 2 signatures, about 2.05 TiB of signatures and over 3.2 TiB of seed_hash input, far beyond a Bitcoin block, so no realistic deployment is affected; the stated universal bound nevertheless fails on a permitted input.

## What would fix it

State the RFC 8439 limit (2^32 blocks, 256 GiB) and require reseeding or fallback to individual verification before wraparound, or restrict u to at most 2^34 + 1 and qualify line 316 accordingly.

## Words I introduce

block: one 64-byte ChaCha20 output. block counter: the 32-bit word RFC 8439 increments for each block. wraparound: the counter's return to an earlier value. period: the number of generated randomizers between a repeat.

# Working notes for LSE-412199

## Lead and pinned target

Task: TASK-166411, baseline R4.
Target: `SPC-waystone-pr3-sign-verify-batch`.
Only pinned file relevant to the lead:
`PIN-EXT-ext-waystone-pr3-secp521r1`, `bip-schnorr-secp521r1.md`, blob
`b80141c52cb872323be3912cfe3435a066ace341`, lines 304-316 and 597-615.
Cross-reference pin also checked: `bip-0340.mediawiki`, blob
`f241effd77c275ee776ecf555629c9721a9d97ef`, lines 196-215.

## What the pinned text says

`bip-schnorr-secp521r1.md` line 304 (inside `BatchVerify`):

> Generate *u-1* random integers *a<sub>2..u</sub>* in the range
> *0..2<sup>128</sup>-1*. ... A safe choice is to instantiate *seed_hash*
> with SHA256 and use ChaCha20 (RFC 8439) with key *seed* as a CSPRNG to
> generate 128-bit integers.

Lines 312-313 say the choice of `seed_hash` and CSPRNG is local to the
verifier and the example does not prescribe a common sequence.
Line 316 states:

> If at least one signature is invalid, *BatchVerify* succeeds with at most
> negligible probability.

Footnote `[^batch-randomizers]` (lines 597-615) defines
`D_i = s_i G - R_i - e_i P_i`, says `D_i` is infinity iff signature `i` is
valid, and argues that if some `j >= 2` is invalid, then `D_j` has order `n`,
so at most one `a_j` in `0..n-1` makes the sum infinity; it concludes a
probability of at most `2^-128` "if seed_hash and the CSPRNG behave like
random functions". No upper bound on `u` appears anywhere in the BatchVerify
section.

`bip-0340.mediawiki` line 205 has the same wording for BIP340's batch
verification: SHA256 + ChaCha20 with key `seed` as a safe CSPRNG, generating
256-bit integers, with the same unqualified soundness sentence at line 215.
So the issue is inherited from BIP340's text, not introduced only in the
secp521r1 draft; our lead is about the secp521r1 draft's 128-bit variant.

Nothing in the pinned files implements BatchVerify's randomizer generation or
ChaCha20. `reference.py` has no BatchVerify or ChaCha20; `test-vectors.py` and
`test-vectors.csv` have no batch vectors; the Rocq/Lean formal definitions of
`BatchVerify` take an explicit randomizer list `a` as input rather than
deriving it from ChaCha20 (e.g. `Secp521r1Schnorr.v:570`,
`Secp521r1Schnorr.lean:441`). Grep for `batch`/`chacha` over the pinned
reference/proof files found only explicit-`a` BatchVerify definitions.

## Arithmetic verified

RFC 8439 is the IETF ChaCha20 variant: 32-bit block counter word, 96-bit
nonce, 64-byte output block. The RFC text itself is not in `sources.txt`; it
is the standard cited at line 304. Any fixed key/nonce has a 32-bit counter
word, so after `2^32` blocks the counter word repeats.

Script `check_chacha_wrap.py` (independent RFC 8439 block implementation):
- `block(counter 0) == block(counter 2^32)` -> True
- `block(counter 1) == block(counter 2^32+1)` -> True
- `block(counter 2^32-1) != block(counter 0)` -> True
- 64-byte block, 4 x 128-bit randomizers per block
- `2^32` blocks = `2^38` bytes = 274,877,906,944 bytes = 256 GiB
- 128-bit draws per period = `4 * 2^32 = 2^34 = 17,179,869,184`
- BatchVerify generates `u-1` draws `a_2..a_u`.
  At `u = 2^34 + 1`, there are exactly `2^34` draws, no repeat.
  At `u = 2^34 + 2`, draw number `2^34+1` (index `a_{2^34+2}`) repeats
  `a_2`; chunk index `2^34`; period in `a_i` indices is `2^34`.
- lead's title threshold `u > 2^34 + 1` is correct under the natural
  4-draws-per-block contiguous layout. It is an upper bound on the first
  repeat: an implementation that consumes fewer than 4 draws per 64-byte
  block repeats no later than this.
- Starting counter 0 or 1 makes no difference to the period; both have
  `counter(t=2^32) == counter(t=0)`.
- If an implementation used the original DJB ChaCha20 variant (64-bit
  counter, 64-bit nonce) the period would be `2^64` blocks = `2^70` bytes =
  1 ZiB (draws `2^66`), but line 304 names the RFC 8439 variant, which has
  the 32-bit counter.

Sizes at `u = 2^34 + 2 = 17,179,869,186`:
- 131-byte signatures: `131*u = 2,250,562,863,366` bytes = 2.0469 TiB
  (~2.2506 TB). The lead's ">2.2 TiB of signatures" is wrong if only
  signatures are counted (2.25 TB is >2.2 TB, but 2.05 TiB is not >2.2 TiB);
  it is true if minimal `z_i = pk(66) + sig(131) + len(8) + m` is counted
  (`205*u = 3,522,873,183,130` bytes = 3.203 TiB). This is a wording/size
  arithmetic slip in the lead, not a defect in pinned text; recorded here
  for the next reader.
- The lead's parenthetical "IETF 64-bit vs DJB 64-bit counter" is also
  reversed: IETF/RFC 8439 is 32-bit counter, DJB is 64-bit counter. The
  title's 32-bit RFC 8439 statement is the correct one.

## Whether the soundness bound actually fails

With repeated randomizers, at positions `i` and `j = i + 2^34` we have
`a_i = a_j`. The BatchVerify equation is equivalent to
`sum_i a_i D_i = O` (footnote line 599). If two invalid signatures have
`D_i + D_j = O`, their terms `a_i D_i + a_j D_j = a_i(D_i + D_j) = O`
cancel even though both individual signatures are invalid.

An adversary who knows a secret key `d` for `P = dG` can craft an invalid
signature with any chosen `D = delta G`: choose `R = kG`,
`e = hash_{secp521r1-schnorr/challenge}(point_to_bytes(R) ||
point_to_bytes(P) || m)`, set `s = (k + e*d + delta) mod n`; then
`sG = R + eP + delta G`, so `D = sG - R - eP = delta G`. Taking `delta` and
`-delta` at the two positions gives `D_i + D_j = O`. All other `u-2`
signatures can be valid (`D = O`). Then the batch equation holds and
BatchVerify returns success even though two signatures are invalid.

Script `check_cancel.py` checks this on the real secp521r1 parameters:
`d=12345`, `delta=7`, two messages and nonces; both signatures are 131 bytes,
both individual verification equations fail, `D1 == 7G`, `D2 == -7G`,
`D1 + D2 == infinity`, and `a*D1 + a*D2 == infinity` for a sample equal
weight `a`. The full `2^34+2` batch is not constructed/run (it would need
~2-3 TiB and billions of entries); the script verifies the algebraic core.

So line 316's unqualified statement ("if at least one signature is invalid,
BatchVerify succeeds with at most negligible probability") is false for the
line 304 recommended instantiation at `u > 2^34 + 1`. The specification
neither bounds `u`, nor states the RFC 8439 256 GiB capacity, nor requires
reseeding/re-keying or fallback to `Verify` before counter wraparound.

## Severity and scope judgment

This is a real discrepancy in the pinned specification text, but reaching it
requires `u >= 2^34 + 2` (17,179,869,186 signatures, >2.05 TiB of signature
bytes and >3.2 TiB of minimal `seed_hash` input). No Bitcoin block (4M weight
budget) or practical verifier can hold such a batch. The behavior is a
rare-trigger theoretical edge case with no plausible deployment path, so
`low` is the appropriate level (low row: deviation with no plausible path to
a broken property / rare trigger), not medium/high. It is not harmless/
trivial because line 316 states a universal soundness bound and line 304
calls the unqualified ChaCha20 choice safe; an implementer who follows it
with no capacity check gets a verifier that accepts crafted invalid
signatures past that bound.

## Prior records checked

Read in `context/records/`:
- `FND-025192`: XuJiandong/shrincs-rs `prf_msg` u32 block counter wrap at
  128 GiB (Rust implementation, different target). Not a duplicate.
- `FND-074152`: `bip-schnorr448sf.md` undefined CompactSize in deterministic
  ChaCha20 batch weight seed (separate golditree spec). Not a duplicate.
- `FND-139339`: SHA-256 padding arithmetic discrepancy in GRV-086933
  (refuted trivial). Not related.
- `FND-330104`: `bip-schnorr448sf.md` Algorithm B omits prose Algorithm V
  fallback and hashes before length checks; its prose at line 175 explicitly
  mentions fallback on ChaCha20 stream exhaustion/before wraparound. This is
  the closest prior art but a different spec and different defect; it also
  highlights that the golditree spec does mention the wraparound, whereas
  the secp521r1 draft does not.
- `FND-351746`: libsecp521r1 comb-table size_t overflow (unrelated).
- `GRV-049302`: golditree `bip-schnorr448sf.md` deterministic ChaCha20
  stream starts at block zero with 96-bit zero nonce (different spec; no
  wraparound analysis).

No record in `context` concerns `SPC-waystone-pr3-sign-verify-batch` or
`bip-schnorr-secp521r1.md`; `REV-042259` is the only target-node record and
is a review of the node's summary. So `prior` is empty and prior_art cites
the nearby different-file records.

## Verification boundary

- Verified: the arithmetic of the RFC 8439 32-bit counter period, the
  randomizer index arithmetic, sizes, and the two-signature cancellation
  identity on secp521r1.
- Not verified from pinned files: RFC 8439's own text is not in `sources.txt`
  and was taken as the standard cited at line 304. No pinned implementation
  of BatchVerify's ChaCha20 randomizer generation exists to execute; the
  formal specs abstract the randomizers as an input list.
- Not run: a literal 17-billion-entry BatchVerify batch (infeasible in this
  round). The finding is a mathematical consequence plus a small
  counterexample for the cancellation algebra; no claim is made about any
  deployment where a batch is bounded below 2^34.


## Script check_cancel.py

```python
#!/usr/bin/env python3
"""Construct two invalid secp521r1 Schnorr signatures whose D points are
opposites, confirming that equal BatchVerify weights cancel them.

Uses the curve parameters from bip-schnorr-secp521r1.md lines 84-99.
No pinned code is executed; all arithmetic is local and independent.
"""
import hashlib

p = 2**521 - 1
n = 0x1FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
b = 0x51953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00
G = (0xC6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66,
     0x11839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650)


def add(P, Q):
    if P is None:
        return Q
    if Q is None:
        return P
    x1, y1 = P
    x2, y2 = Q
    if x1 == x2 and (y1 + y2) % p == 0:
        return None
    if P == Q:
        lam = ((3 * x1 * x1 - 3) * pow(2 * y1, -1, p)) % p
    else:
        lam = ((y2 - y1) * pow((x2 - x1) % p, -1, p)) % p
    x3 = (lam * lam - x1 - x2) % p
    return (x3, (lam * (x1 - x3) - y1) % p)


def mul(P, k):
    k %= n
    R = None
    while k:
        if k & 1:
            R = add(R, P)
        P = add(P, P)
        k >>= 1
    return R


def neg(P):
    return None if P is None else (P[0], (-P[1]) % p)


def point_to_bytes(P):
    return bytes([8 + 2 * (P[1] % 2) + (P[0] >> 520)]) + (P[0] % 2**520).to_bytes(65, "big")


def scalar_to_bytes(s):
    return bytes([16 + 4 * (s >> 520)]) + (s % 2**520).to_bytes(65, "big")


def sig_to_bytes(R, s):
    Rb = point_to_bytes(R)
    sb = scalar_to_bytes(s)
    return bytes([Rb[0] + sb[0]]) + Rb[1:] + sb[1:]


def tagged_hash(tag, msg):
    th = hashlib.sha256(tag.encode()).digest()
    return hashlib.sha256(th + th + msg).digest()


def challenge(R, P, m):
    return int.from_bytes(tagged_hash("secp521r1-schnorr/challenge",
                                      point_to_bytes(R) + point_to_bytes(P) + m), "big")


def make_sig(d, P, k, m, delta):
    """Return (R,s) with D = sG - R - eP = delta*G (invalid when delta != 0)."""
    R = mul(G, k)
    e = challenge(R, P, m)
    s = (k + e * d + delta) % n
    return R, s


def main():
    d = 12345
    P = mul(G, d)
    delta = 7
    m1, m2 = b"first", b"second"
    R1, s1 = make_sig(d, P, 111, m1, delta)
    R2, s2 = make_sig(d, P, 222, m2, -delta)
    # D_i = s_i G - R_i - e_i P
    D1 = add(add(mul(G, s1), neg(R1)), neg(mul(P, challenge(R1, P, m1))))
    D2 = add(add(mul(G, s2), neg(R2)), neg(mul(P, challenge(R2, P, m2))))
    print("s1 in [0,n):", 0 <= s1 < n, "s2 in [0,n):", 0 <= s2 < n)
    print("D1 == delta*G:", D1 == mul(G, delta))
    print("D2 == -delta*G:", D2 == neg(mul(G, delta)))
    print("D1 + D2 == infinity:", add(D1, D2) is None)
    print("both invalid (D != infinity):", D1 is not None and D2 is not None)
    print("individual verify equation fails for sig1:", add(mul(G, s1), neg(add(R1, mul(P, challenge(R1, P, m1))))) is not None)
    # Simulate the BatchVerify contribution for a repeated weight a:
    a = 0x1234567890ABCDEF1234567890ABCDEF  # stands for a_i == a_j
    contrib = add(mul(D1, a), mul(D2, a))
    print("a_i*D_i + a_j*D_j == infinity with a_i=a_j=a:", contrib is None)
    print("sig1 bytes:", len(sig_to_bytes(R1, s1)), "sig2 bytes:", len(sig_to_bytes(R2, s2)))


if __name__ == "__main__":
    main()
```


## Script check_chacha_wrap.py

```python
#!/usr/bin/env python3
"""Check the RFC 8439 ChaCha20 32-bit block-counter wraparound arithmetic
and the BatchVerify randomizer-index consequences for the secp521r1 Schnorr
draft (bip-schnorr-secp521r1.md line 304).

The ChaCha20 block function implemented here is the standard RFC 8439
IETF variant: 32-bit block counter, 96-bit nonce, 64-byte output block.
It is used only to show what the 32-bit counter does; no pinned source is
executed.
"""
import struct

MASK32 = (1 << 32) - 1
MASK128 = (1 << 128) - 1


def rotl32(v, c):
    return ((v << c) & MASK32) | (v >> (32 - c))


def qr(x, a, b, c, d):
    x[a] = (x[a] + x[b]) & MASK32; x[d] = rotl32(x[d] ^ x[a], 16)
    x[c] = (x[c] + x[d]) & MASK32; x[b] = rotl32(x[b] ^ x[c], 12)
    x[a] = (x[a] + x[b]) & MASK32; x[d] = rotl32(x[d] ^ x[a], 8)
    x[c] = (x[c] + x[d]) & MASK32; x[b] = rotl32(x[b] ^ x[c], 7)


def chacha20_block(key32: bytes, counter: int, nonce12: bytes) -> bytes:
    assert len(key32) == 32 and len(nonce12) == 12
    counter &= MASK32  # RFC 8439 counter is one 32-bit word
    state = list(struct.unpack("<4I", b"expand 32-byte k"))
    state += list(struct.unpack("<8I", key32))
    state.append(counter)
    state += list(struct.unpack("<3I", nonce12))
    assert len(state) == 16
    x = state[:]
    for _ in range(10):
        qr(x, 0, 4, 8, 12); qr(x, 1, 5, 9, 13)
        qr(x, 2, 6, 10, 14); qr(x, 3, 7, 11, 15)
        qr(x, 0, 5, 10, 15); qr(x, 1, 6, 11, 12)
        qr(x, 2, 7, 8, 13); qr(x, 3, 4, 9, 14)
    out = [(x[i] + state[i]) & MASK32 for i in range(16)]
    return struct.pack("<16I", *out)


def main():
    key = bytes(range(32))
    nonce = bytes(12)
    b0 = chacha20_block(key, 0, nonce)
    b1 = chacha20_block(key, 1, nonce)
    b_wrap = chacha20_block(key, 1 << 32, nonce)
    b_max = chacha20_block(key, (1 << 32) - 1, nonce)
    print("block size bytes:", len(b0))
    print("counter 0 == counter 2^32:", b0 == b_wrap)
    print("counter 1 == counter 2^32+1:", b1 == chacha20_block(key, (1 << 32) + 1, nonce))
    print("counter 0 != counter 1:", b0 != b1)
    print("counter 2^32-1 != counter 0:", b_max != b0)

    blocks = 1 << 32
    block_bytes = 64
    stream_bytes = blocks * block_bytes
    print("blocks per period:", blocks)
    print("stream bytes per period:", stream_bytes)
    print("stream GiB per period:", stream_bytes // (1 << 30))
    print("stream GiB (binary) exact:", stream_bytes / (1 << 30))

    # 128-bit randomizers, four per 64-byte block
    ints_per_block = block_bytes // 16
    ints_per_period = blocks * ints_per_block
    print("128-bit randomizers per 64-byte block:", ints_per_block)
    print("128-bit randomizers per counter period:", ints_per_period, "= 2^%d" % (ints_per_period.bit_length() - 1))

    # BatchVerify generates u-1 randomizers a_2..a_u.
    # a_2 is chunk index 0 (block 0, bytes 0..15); a_{2^34+2} is chunk 2^34.
    def chunk_index(ai_index):
        # ai_index is i in a_i, a_2 is the first generated draw
        assert ai_index >= 2
        return ai_index - 2

    first_repeat_i = 2 + ints_per_period
    print("u at exact capacity (u-1 = 2^34):", ints_per_period + 1)
    print("first repeated randomizer index (a_i = a_2):", first_repeat_i)
    print("u threshold for repetition: u >", first_repeat_i - 1)
    print("chunk index of a_2:", chunk_index(2), "chunk index of repeated a_i:", chunk_index(first_repeat_i))
    print("period in a_i indices:", ints_per_period)
    print("chunks a_2..a_5 occupy block 0 offsets:", [chunk_index(i) * 16 for i in range(2, 6)])

    # Consequence sizes for u = first_repeat_i
    u = first_repeat_i
    sig_bytes = 131
    pk_bytes = 66
    lenfield = 8
    sig_total = u * sig_bytes
    z_min_total = u * (pk_bytes + sig_bytes + lenfield)
    print("u =", u)
    print("u-1 =", u - 1)
    print("131*u signature bytes:", sig_total)
    print("131*u TiB:", sig_total / (1 << 40))
    print("131*u TB (10^12):", sig_total / 10**12)
    print("minimal z_i bytes (pk66+sig131+len8+msg0) per tuple:", pk_bytes + sig_bytes + lenfield)
    print("minimal total z bytes for u tuples:", z_min_total)
    print("minimal total z TiB:", z_min_total / (1 << 40))

    # Counter sequence check: starting at either 0 or 1, the counter word
    # repeats with period 2^32 blocks.
    for start in (0, 1):
        # algebraic check at t = 2^32 (no 4-billion-iteration loop)
        c0 = (start + 0) & MASK32
        c1 = (start + blocks) & MASK32
        print("start=%d: counter at t=0 is %d, at t=2^32 is %d, equal=%s" %
              (start, c0, c1, c0 == c1))

    # Verify the BatchVerify cancellation identity symbolically mod n is not
    # needed; demonstrate scalar arithmetic with a small toy n.
    n = 101  # toy prime for the identity only
    delta = 7
    a = 123456789012345678901234567890123456789 % n
    d1, d2 = delta % n, (-delta) % n
    print("toy cancellation: a*d1 + a*d2 mod n =", (a * d1 + a * d2) % n)


if __name__ == "__main__":
    main()
```

## Records on this target

Added by the operator's tooling on 2026-12-31: GRV-216672 and GRV-216347 are earlier records on this target. This record was written without them and is not compared with them here.
