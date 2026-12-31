---
id: FND-357896
type: finding
title: Reference signer accepts short custom cXOF nonce output, yielding biased nonces
summary: In reference.py, schnorr_sign does not check the length of the xof nonce output; 32- or 64-byte output passes the range check and yields a valid signature with a 256-bit or 512-bit nonce, contrary to the 521-bit requirement. The mask length is guarded only by an assert disabled under python -O.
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
task: TASK-166656
lease: LSE-409511
finding_type: impl-bug
claim: 'In schnorr_sign (reference.py lines 268-285) the caller-supplied xof''s nonce output is accepted at any byte length: line 276 passes it to int_from_bytes and reduces modulo 2^521, and line 277 rejects only k=0 or k>=n, so a 32-byte or 64-byte output (always below n) yields a valid signature with a biased 256-bit or 512-bit nonce. The mask output length is guarded only by an assert in xor_bytes (line 73), which python -O removes, and no length check protects the nonce output, contrary to the 521-bit nonce requirement in bip-schnorr-secp521r1.md lines 251-254.'
targets:
- SPC-waystone-pr3-python-ref
- SPC-waystone-pr3-sign-verify-batch
claimed_severity: low
severity_argument: 'This is a missing interface precondition check on a caller-supplied function in a demonstration reference implementation. Every caller in the pinned tree passes a conforming cXOF returning 66 bytes for length 66 (reference.py lines 238-242 and 333/354; test-vectors.csv uses only xSHA256, cSHAKE128, and SHAKE128), so no current caller or test is affected. A named caller input changes the produced value: a custom xof returning 32 or 64 bytes yields a valid signature with a 256-bit or 512-bit nonce instead of failing, exposing fixed leading zero bits in every nonce, the condition the specification warning at lines 251-254 says permits secret-key recovery from a small number of signatures. The omitted validation is in the same class as the fixed-length checks siblings make, for which the project rule assigns low severity even when callers enforce the contract today; the reference implementation is explicitly demonstration-only and not for production.'
assumptions:
- The pinned reference.py and specification were read at BitcoinWaystone/bips commit 4e6529a7e412a38498730c7822c78ea8332fe367; the pinned files were never modified.
- The Python interpreter was CPython 3.13.5; the default run had assertions enabled and the separate run used python3 -O.
- A custom xof is any callable accepted by the CXOF type alias Callable[[str, bytes, int], bytes]; the alias does not encode an output-length guarantee, so a callable returning fewer than the requested bytes is expressible Python input.
- No caller in the pinned tree passes a non-conforming xof; xsha256, cxof_cshake128, and cxof_shake128 all return exactly the requested 66 bytes.
- The finding concerns signature generation only; verification cannot reject these signatures because s = (k + e*d) mod n is a valid signature for the short nonce k.
evidence: 'Pinned files: bip-schnorr-secp521r1/reference.py blob f72163cf3874a793a030723451eb064e5e990e71, lines 268-285 (schnorr_sign) and 72-74 (xor_bytes); bip-schnorr-secp521r1.md blob b80141c52cb872323be3912cfe3435a066ace341, lines 251-254 (521-bit nonce warning), 262-265 (other cXOFs), 86-93 (xSHA256 returns first l bytes), 225-228 (default signing). Script check_xof_length.py imports reference.py from the pin and tests four synthetic xofs with secret key d=1, 32-byte message, 32 null aux bytes. `python3 check_xof_length.py` (Python 3.13.5, asserts enabled): short32 and short64 (returning 32/64 bytes for both tags) raise AssertionError at xor_bytes line 73 before nonce derivation; aux66_nonce32 and aux66_nonce64 (returning xsha256''s 66 bytes for the aux tag and 32/64 bytes for the nonce tag) return a 131-byte signature that verifies true, with mask_len=66, t_len=66, nonce_out_len=32/64, recomputed k bit length 255/511, and 0<k<n true. `python3 -O check_xof_length.py` (asserts disabled):
  all four succeed, return verifying 131-byte signatures, with nonce_out_len 32/64, recomputed k bit length at most 256/512, and 0<k<n true; short32 gives mask_len=32, t_len=32, k bits 255, short64 gives mask_len=64, t_len=64, k bits 512. Arithmetic printed by the script: n.bit_length()=521; 2**512 < n, 2**520 < n, and 2**521 > n are all true, so every 32-, 64-, or 65-byte nonce is below n and passes line 277. Test coverage checked: test-vectors.csv has 22 rows each for xSHA256, cSHAKE128, and SHAKE128 and no row with a short-output cXOF; reference.py lines 238-242 define cxofs with only those three functions, and lines 333 and 354 call sign only with them.'
finder_confidence: 0.96
prior_art: Nothing is recorded on this target in the supplied context; the supplied records concern other implementations or baselines. FND-183910 covers the net-node test-framework signer in test/functional/test_framework/crypto/p521.py and a verification-only test gap, not reference.py or its xof parameter. FND-188316 covers the separate hashstone reference signer's mask rationale and nonce width. FND-167025, FND-191190, FND-191671, and FND-191679 concern net-node or hashstone nonce/mask/aux behaviour. None checks the return length of a custom CXOF passed to reference.py's schnorr_sign.
pins:
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/reference.py
  blob: f72163cf3874a793a030723451eb064e5e990e71
  lines: 268-285
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L268-L285
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/reference.py
  blob: f72163cf3874a793a030723451eb064e5e990e71
  lines: 72-74
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L72-L74
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 251-254
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L251-L254
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 262-265
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L262-L265
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 86-93
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L86-L93
links:
- type: about
  target: SPC-waystone-pr3-python-ref
- type: cites
  target: FND-183910
- type: cites
  target: FND-188316
- type: cites
  target: FND-167025
- type: cites
  target: FND-191190
- type: cites
  target: FND-191671
- type: cites
  target: FND-191679
---

# Reference signer accepts short custom cXOF nonce output, yielding biased nonces

## What the text says

The secp521r1 Schnorr specification requires the nonce k to have the full 521-bit size (bip-schnorr-secp521r1.md, lines 251-254). It warns that 256-bit or 512-bit nonces are non-uniform and allow secret-key recovery from a few signatures. It permits replacing xSHA256 by another customizable extendable-output function for mask and nonce (lines 262-265), defined to return the requested l bytes (lines 86-93).

## The issue

In the Python reference implementation, schnorr_sign requests 66 bytes from the caller-supplied xof for mask and nonce (reference.py, lines 268-276). The mask length is checked only by an assertion in xor_bytes (line 73), disabled by python -O. The nonce output is never length-checked: line 276 interprets it with int_from_bytes and reduces modulo 2^521, while line 277 rejects only zero or values at least n. A 32- or 64-byte output is below n, so the function accepts it and returns a valid signature with a biased 256-bit or 512-bit nonce.

## Does it matter

A caller whose custom cXOF returns fewer than 66 bytes gets a valid signature instead of a failure. Every nonce then has fixed leading zero bits, contrary to the 521-bit requirement and its warning about secret-key recovery. The defect is in the demonstration reference code, not the signing algorithm.

## What would fix it

Check that both the mask and nonce outputs of xof are 66 bytes in schnorr_sign and fail otherwise, as the decoding helpers do for fixed-length inputs, with a check independent of assertions.

## Words I introduce

python -O: the CPython option that disables assert statements.

# Working notes for LSE-409511 (TASK-166656), baseline R4

## Lead

Question: if a caller passes a custom `xof: CXOF` to `schnorr_sign` at
`bip-schnorr-secp521r1/reference.py:268` that returns fewer than 66 bytes (e.g.
32 or 64 bytes), does `reference.py` fail or silently derive a biased < 521-bit
nonce `k`?

Targets named by the task: `SPC-waystone-pr3-python-ref`,
`SPC-waystone-pr3-sign-verify-batch`.
Pinned source: `PIN-EXT-ext-waystone-pr3-secp521r1`,
`pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367`
(BitcoinWaystone/bips at commit `4e6529a7e412a38498730c7822c78ea8332fe367`).

## Pinned files and blob hashes

- `bip-schnorr-secp521r1/reference.py`
  blob `f72163cf3874a793a030723451eb064e5e990e71`
  - lines 72-74: `xor_bytes` does `assert len(b0) == len(b1)` and then
    `zip(b0, b1)`, which truncates to the shorter input if assertions are off.
  - lines 146-151: comment says nonce derivation uses `xsha256`, signers may
    replace it by another cXOF; `CXOF = Callable[[str, bytes, int], bytes]`.
  - lines 238-242: `cxofs` contains only `xSHA256`, `cSHAKE128`, `SHAKE128`;
    all return exactly the requested length.
  - lines 268-285: `schnorr_sign`. Line 274 asks `xof` for 66 bytes for the
    mask; line 275 XORs it with `int_to_bytes(d, 66)`; line 276 asks `xof`
    for 66 bytes for the nonce and computes
    `int_from_bytes(...) % 2**521`; line 277 rejects only `k == 0 or k >= n`.
    Lines 279-284 compute `R`, challenge, `s`, serialize, self-verify, return.
- `bip-schnorr-secp521r1.md`
  blob `b80141c52cb872323be3912cfe3435a066ace341`
  - lines 86-93: `xSHA256_name(x,l)` returns the first `l` bytes.
  - lines 225-228: Default Signing: mask from `xSHA256(...,66)`, nonce from
    `xSHA256(...,66) mod 2^521`, fail if `k=0` or `k>=n`.
  - lines 251-254: warning: nonce `k` must have full 521-bit size; a 256-bit
    or 512-bit integer nonce is not uniform in `1..n-1` and allows secret-key
    recovery from a small number of signatures.
  - lines 262-265: Alternative Signing permits replacing `xSHA256` by another
    cXOF for both mask and nonce; examples return the first `l` bytes.
  - lines 320-324: reference implementation is for demonstration and must not
    be used in production.
  - lines 502-507: out-of-range check footnote; the checks guard against
    implementation mistakes such as a buffer for `xSHA256` output that is
    not written.

## Reproduction

Script: `check_xof_length.py` (imports the pinned
`reference.py`, never modifies it). Uses secret key `d = 1` (encoded with
`scalar_to_bytes`), 32 zero aux bytes, message `b"length check"`, and four
synthetic `xof` callables:

- `short32`: returns 32 bytes for every tag.
- `short64`: returns 64 bytes for every tag.
- `aux66_nonce32`: returns `xsha256`'s 66 bytes for the aux tag, 32 bytes for
  the nonce tag.
- `aux66_nonce64`: returns `xsha256`'s 66 bytes for the aux tag, 64 bytes for
  the nonce tag.

Commands and results (CPython 3.13.5):

`python3 check_xof_length.py` (asserts enabled):

```
n.bit_length() = 521
2**512 < n: True  2**520 < n: True  2**521 > n: True
short32: raised AssertionError at line 73 in xor_bytes
short64: raised AssertionError at line 73 in xor_bytes
aux66_nonce32: schnorr_sign returned 131 byte sig; verify: True
  mask_len=66 t_len=66 nonce_out_len=32 k_bits=255 0<k<n=True
aux66_nonce64: schnorr_sign returned 131 byte sig; verify: True
  mask_len=66 t_len=66 nonce_out_len=64 k_bits=511 0<k<n=True
```

`python3 -O check_xof_length.py` (asserts disabled):

```
n.bit_length() = 521
2**512 < n: True  2**520 < n: True  2**521 > n: True
short32: schnorr_sign returned 131 byte sig; verify: True
  mask_len=32 t_len=32 nonce_out_len=32 k_bits=255 0<k<n=True
short64: schnorr_sign returned 131 byte sig; verify: True
  mask_len=64 t_len=64 nonce_out_len=64 k_bits=512 0<k<n=True
aux66_nonce32: schnorr_sign returned 131 byte sig; verify: True
  mask_len=66 t_len=66 nonce_out_len=32 k_bits=255 0<k<n=True
aux66_nonce64: schnorr_sign returned 131 byte sig; verify: True
  mask_len=66 t_len=66 nonce_out_len=64 k_bits=511 0<k<n=True
```

The bit lengths 255 and 511 reflect leading zero bytes in these specific
outputs; the upper bound is at most 256 and 512 respectively. Any 32-, 64-, or
65-byte nonce output is less than `2**520 < n`, so line 277 never rejects it.

Key findings from the run:

1. With assertions enabled, a custom `xof` that returns a short value for all
   tags fails at `xor_bytes` line 73 before deriving `k` (the mask path).
2. That check does not cover the nonce path at all: if the aux-tag output is 66
   bytes and the nonce-tag output is short, `schnorr_sign` returns a valid
   signature even without `-O`.
3. Under `python3 -O`, the `xor_bytes` assertion is removed, the mask XOR
   truncates to the shorter mask length, and a short-output custom `xof` for
   all tags reaches line 276 and returns a valid signature with a 256- or
   512-bit nonce.
4. Self-verification at line 283 passes because the returned signature is
   mathematically valid for the short nonce `k`; verification cannot detect
   the weakness.

Detail moved from the answer's short sections: the missing check affects a caller
whose custom cXOF returns fewer than 66 bytes, including one that ignores the
requested length or returns short only for the nonce tag. The accepted signature
then has fixed leading zero bits in every nonce, contrary to the full 521-bit
requirement and its secret-key-recovery warning. The defect is in the
demonstration reference code, not the signing algorithm, and the fix is to check
both the mask and nonce outputs for 66 bytes independently of assertions.

## Test-coverage check

`test-vectors.csv` has 22 rows each for `xSHA256`, `cSHAKE128`, and `SHAKE128`
and no row for a short-output cXOF. `reference.py` lines 238-242 define only
those three functions in `cxofs`; lines 333 and 354 call `schnorr_sign` only
with them. No existing test passes a custom cXOF whose output is shorter than
the requested 66 bytes.

## Verdict and limits

Outcome: finding (`impl-bug`), claimed severity `low`.

The code accepts a short nonce output and produces a valid signature with a
biased 256/512-bit nonce rather than failing, while the mask path at least has
an assertion (disabled under `-O`). This is the missing-validation case: a
caller-supplied function's output-length precondition is enforced by one path
via an assertion and never on the nonce path, contrary to the 521-bit nonce
requirement and its warning. All callers in the pinned tree pass conforming
cXOFs, so no existing caller/test is affected; the reference implementation is
explicitly demonstration-only.

Verification stopped at establishing the nonce bit width and valid signature.
No lattice/HNP key-recovery experiment was run; that consequence is the
specification's own stated warning at lines 251-254. The finding does not claim
a defect in the default `xSHA256` path or in conforming cXOFs.

## Adjacent observation (not part of this lead)

The formal specifications also accept a short custom cXOF:
`bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean` lines 406-420 and
`bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v` lines 516-529 call `cxof`
without checking its returned length; their `xor_bytes` truncates via
`Array.zipWith` (Lean lines 40-42) and `combine` (Rocq lines 104-106). Their
headers (Lean lines 19-20, Rocq lines 27-28) say inputs violating the BIP's
input requirements, such as byte arrays of the wrong length, make the
algorithms fail. This is on other graph targets than the lead named and is left
outside this answer.

## Prior-record check

Read the supplied context records `FND-167025`, `FND-183910`, `FND-188316`,
`FND-191190`, `FND-191671`, `FND-191679`. None concerns this pinned waystone
PR3 `reference.py` or custom cXOF output length; they cover net-node test
framework or hashstone reference behavior at earlier baselines. No record on
this target was found in the clone's findings/graveyard under the target name
or `bip-schnorr-secp521r1/reference.py`.


## Script check_xof_length.py

```python
#!/usr/bin/env python3
"""Reproduce how reference.py treats a custom CXOF that returns fewer than 66 bytes.

Run once as `python3 check_xof_length.py` and once as `python3 -O check_xof_length.py`.
The pinned file is read, never modified.
"""
import hashlib
import importlib.util
import sys

REF = "pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py"
spec = importlib.util.spec_from_file_location("waystone_ref", REF)
ref = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ref)

asserts_enabled = __debug__
print("python:", sys.version.split()[0], "asserts_enabled:", asserts_enabled)
print("n.bit_length() =", ref.n.bit_length())
print("2**512 < n:", 2**512 < ref.n, " 2**520 < n:", 2**520 < ref.n, " 2**521 > n:", 2**521 > ref.n)

sk = ref.scalar_to_bytes(1)          # secret key d = 1
msg = b"length check"
aux = bytes(32)

def hshort(tag, msg, length, size):
    return hashlib.sha512(tag.encode() + msg).digest()[:size]

def short32(tag, msg, length):
    return hshort(tag, msg, length, 32)

def short64(tag, msg, length):
    return hshort(tag, msg, length, 64)

def aux66_nonce32(tag, msg, length):
    if tag.endswith("/aux"):
        return ref.xsha256(tag, msg, length)
    return hshort(tag, msg, length, 32)

def aux66_nonce64(tag, msg, length):
    if tag.endswith("/aux"):
        return ref.xsha256(tag, msg, length)
    return hshort(tag, msg, length, 64)

def recompute_k(xof):
    d = ref.seckey_to_int(sk)
    P = ref.point_mul(ref.G, d)
    mask = xof("secp521r1-schnorr/aux", aux + ref.point_to_bytes(P), 66)
    t = ref.xor_bytes(ref.int_to_bytes(d, 66), mask)
    nonce_out = xof("secp521r1-schnorr/nonce", t + ref.point_to_bytes(P) + msg, 66)
    k = ref.int_from_bytes(nonce_out) % 2**521
    return len(mask), len(t), len(nonce_out), k

for name, xof in [("short32", short32), ("short64", short64),
                  ("aux66_nonce32", aux66_nonce32), ("aux66_nonce64", aux66_nonce64)]:
    print("\n===", name, "===")
    try:
        sig = ref.schnorr_sign(msg, sk, aux, xof)
        ok = ref.schnorr_verify(msg, ref.schnorr_pubkey_gen(sk), sig)
        print("schnorr_sign returned", len(sig), "byte sig; verify:", ok)
        lm, lt, ln, k = recompute_k(xof)
        print("mask_len=%d t_len=%d nonce_out_len=%d k_bits=%d 0<k<n=%s"
              % (lm, lt, ln, k.bit_length(), 0 < k < ref.n))
        print("signature R header byte:", sig[0] & 11)
    except Exception as e:
        print("raised", type(e).__name__, ":", str(e))
        tb = sys.exc_info()[2]
        while tb.tb_next:
            tb = tb.tb_next
        print("at line", tb.tb_lineno, "in", tb.tb_frame.f_code.co_name)
```
