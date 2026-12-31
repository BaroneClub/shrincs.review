---
id: FND-374278
type: finding
title: reference.py parameter order (msg, pubkey, sig) differs from BIP/Lean/Rocq Verify(pk, m, sig)
summary: The BIP and Lean/Rocq define Verify(pk,m,sig); reference.py:287 defines schnorr_verify(msg,pubkey,sig) with no note. With a 66-byte message no length check fires, so a BIP-order positional call silently binds pk as msg and msg as pubkey and returns a boolean for the transposed tuple.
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
task: TASK-166607
lease: LSE-427514
finding_type: discrepancy
claim: At BitcoinWaystone/bips commit 4e6529a7e412a38498730c7822c78ea8332fe367, reference.py line 287 defines schnorr_verify(msg, pubkey, sig) while bip-schnorr-secp521r1.md line 278 and both formal specifications define Verify(pk, m, sig), and the order difference is undocumented. Because a public key and a 66-byte message are both 66 bytes, a positional call in the BIP's Verify order binds the two arguments to each other's parameters and returns a boolean for the transposed tuple instead of raising.
targets:
- SPC-waystone-pr3-python-ref
- SPC-waystone-pr3-sign-verify-batch
claimed_severity: informational
assumptions:
- The BIP's algorithm notation Verify(pk, m, sig) and the formal definitions are the interface order an implementer who calls or ports reference.py would naturally supply, while reference.py's Python positional order is (msg, pubkey, sig).
- The pinned files are the complete published text; no pinned comment, docstring or note explains the message-first Python order.
- The reference implementation is demonstration-only per bip-schnorr-secp521r1.md lines 320-324, so this is a clarity/interface discrepancy rather than a scheme or production-implementation defect.
- Python allows positional calls, and reference.py marks no parameters keyword-only; keyword calls such as schnorr_verify(msg=..., pubkey=..., sig=...) work in the declared order.
evidence: 'Pinned files at PIN-EXT-ext-waystone-pr3-secp521r1 (BitcoinWaystone/bips commit 4e6529a7e412a38498730c7822c78ea8332fe367), blob hashes recomputed with git blob SHA-1 in check_param_order.py: bip-schnorr-secp521r1.md b80141c52cb872323be3912cfe3435a066ace341 lines 276-293, 318-324; reference.py f72163cf3874a793a030723451eb064e5e990e71 lines 268-302; test-vectors.py 5077ba93a80ddb587c9e74561c02c623d599dc5b lines 86-90, 175-179; test-vectors.csv 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51 line 6; Lean Secp521r1Schnorr.lean 6f7e5214068f05ca13903cb59fdc33bdf378f653 lines 393-399; Rocq Secp521r1Schnorr.v aaf2c527dfb18a65ebb5b352f79c331d08886204 lines 501-509; Restricted.lean f492ce3266351a9d9a11aaa102abc961030a3171 line 408. Ran python3 -I check_param_order.py: all 7 blobs matched; line 278 is ''Algorithm *Verify(pk, m, sig)*:'', line 287 is ''def schnorr_verify(msg: bytes, pubkey: bytes, sig: bytes) -> bool:''; 3 of 103 CSV rows have 66-byte messages (indices 4, 26, 48); on row 4 (pk=66
  bytes, msg=66 bytes, sig=131 bytes) the declared-order call schnorr_verify(msg,pk,sig) returns True, keyword call returns True, and BIP-order positional call schnorr_verify(pk,msg,sig) returns False with no exception because msg is not a valid point; a crafted 66-byte valid-point message made BIP-order positional call schnorr_verify(pk,msg,sig) return True while the named intended-tuple call schnorr_verify(msg=msg,pubkey=pk,sig=sig) returned False.'
finder_confidence: 0.82
prior_art: GRV-217052 and GRV-227946 checked reference.py's ValueError on wrong-length pubkeys/signatures against the BIP and Lean/Rocq and found the reporting difference explained, and FND-360126 reported that the vectors never test wrong-length keys or signatures; all three compare length handling, not parameter order. FND-357927, FND-360059 and FND-357664 cover other reference-versus-spec or vector questions (cXOF message bound, nonce boundary, point_mul range). None addresses the ordinal mismatch between Verify(pk, m, sig) in the BIP/formal specs and schnorr_verify(msg, pubkey, sig) in reference.py; this check extends the same reference-versus-spec comparison to positional binding when pk and message are equally long.
pins:
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 276-293
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L276-L293
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 318-324
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L318-L324
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/reference.py
  blob: f72163cf3874a793a030723451eb064e5e990e71
  lines: 268-302
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L268-L302
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean
  blob: 6f7e5214068f05ca13903cb59fdc33bdf378f653
  lines: 393-399
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean#L393-L399
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v
  blob: aaf2c527dfb18a65ebb5b352f79c331d08886204
  lines: 501-509
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v#L501-L509
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.py
  blob: 5077ba93a80ddb587c9e74561c02c623d599dc5b
  lines: 86-90
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.py#L86-L90
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.csv
  blob: 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51
  lines: '6'
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L6
links:
- type: about
  target: SPC-waystone-pr3-python-ref
- type: cites
  target: GRV-217052
- type: cites
  target: GRV-227946
- type: cites
  target: FND-360126
- type: cites
  target: FND-357927
- type: cites
  target: FND-360059
- type: cites
  target: FND-357664
---

# reference.py parameter order (msg, pubkey, sig) differs from BIP/Lean/Rocq Verify(pk, m, sig)

## What the text says

The BIP's Verification section defines Verify(pk, m, sig), with the 66-byte public key first, then the message, then the signature. The Lean 4 and Rocq specifications use the same order, and the BIP calls them step-by-step translations. It also links a demonstration-only pure Python reference implementation of the signing and verification algorithms.

## The issue

The reference implementation's verification function declares (msg, pubkey, sig), message first, and neither the BIP nor the file documents this. Both the public key and a 66-byte message are 66-byte arrays, so a positional call in the BIP's Verify(pk, m, sig) order passes both length checks and binds the two arrays to the other's parameter. It returns a boolean for the transposed tuple instead of rejecting the call.

## Does it matter

An implementer calling or porting the reference implementation in the BIP's argument order silently gets a wrong verification result for 66-byte messages. On test vector 4 the reversed call returns false without an exception; with a crafted valid-point message it returns true for a tuple the BIP's Verify rejects. The formal specifications and the scheme are unaffected, and the BIP warns against production use.

## What would fix it

Document the (msg, pubkey, sig) order beside the reference function and note the difference from the algorithm notation, or align the reference implementation and its callers with the BIP's (pk, m, sig) order.

## Words I introduce

Positional call: a call that supplies arguments in order rather than by parameter name. Transposed tuple: the pair formed when the public key and message arguments are bound to each other's parameters.

# Working notes for LSE-427514 (TASK-166607)

## Question examined

The lead asks why `bip-schnorr-secp521r1/reference.py` line 287 declares
`schnorr_verify(msg, pubkey, sig)` message-first while the BIP defines
`Verify(pk, m, sig)` (line 278) and the Lean 4 and Rocq specifications define
`Verify (pk m sig)`. It notes that when `len(msg) == 66` a call in BIP order
passes both length checks and silently evaluates the wrong tuple.

## Pinned files and blobs

Pin: `PIN-EXT-ext-waystone-pr3-secp521r1` (BitcoinWaystone/bips commit
`4e6529a7e412a38498730c7822c78ea8332fe367`).

Blob hashes recomputed with `git` blob SHA-1 by `check_param_order.py`:

| file | blob | lines read |
|---|---|---|
| `bip-schnorr-secp521r1.md` | `b80141c52cb872323be3912cfe3435a066ace341` | 276-293, 318-324 |
| `bip-schnorr-secp521r1/reference.py` | `f72163cf3874a793a030723451eb064e5e990e71` | 268-302 |
| `bip-schnorr-secp521r1/test-vectors.py` | `5077ba93a80ddb587c9e74561c02c623d599dc5b` | 86-90, 175-179 |
| `bip-schnorr-secp521r1/test-vectors.csv` | `19e3b5c375ef343b4fcf527fca55dc70e9d5fa51` | 1-6 |
| `bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean` | `6f7e5214068f05ca13903cb59fdc33bdf378f653` | 393-399 |
| `bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v` | `aaf2c527dfb18a65ebb5b352f79c331d08886204` | 501-509 |
| `bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Restricted.lean` | `f492ce3266351a9d9a11aaa102abc961030a3171` | 408 |

All seven hashes matched the expected values.

## Source facts

- `bip-schnorr-secp521r1.md:278`: `Algorithm *Verify(pk, m, sig)*:`
- `bip-schnorr-secp521r1.md:320-324`: the BIP links a "pure Python 3 reference
  implementation of the signing and verification algorithms", says running it
  checks the vectors, and says it is "for demonstration purposes only and must
  not be used in production environments."
- `bip-schnorr-secp521r1.md:336`: the formal specifications "are translations of
  the text of this document and follow the algorithms above step by step."
- `Secp521r1Schnorr.lean:394`: `def Verify (pk m sig : ByteArray) : Bool := ...`
- `Secp521r1Schnorr.v:502`: `Definition Verify (pk m sig : list Z) : bool := ...`
- `Restricted.lean:408`: `def Verify (pk m sig : Bytes) : Bool := ...`
- `reference.py:268`: `def schnorr_sign(msg: bytes, seckey: bytes, aux_rand: bytes, xof: CXOF = xsha256) -> bytes:`
- `reference.py:283`: internal call `if not schnorr_verify(msg, point_to_bytes(P), sig):`
- `reference.py:287`: `def schnorr_verify(msg: bytes, pubkey: bytes, sig: bytes) -> bool:`
- `test-vectors.py:89`: `assert schnorr_verify(msg, pubkey, sig)`
- `test-vectors.py:178`: `assert schnorr_verify(msg, pubkey, sig) == result`
- No docstring or comment near `schnorr_verify` states the parameter order or
  that it differs from the BIP algorithm notation. The reference implementation
  is internally consistent: both `schnorr_sign` and `schnorr_verify` put `msg`
  first, and every in-tree caller uses that order.

## Executed check

Script: `check_param_order.py` (in this work folder), run as
`python3 -I check_param_order.py`.

1. Recomputed and verified the seven blob hashes above.
2. Extracted the exact signature/definition lines above.
3. Parsed all 103 data rows of `test-vectors.csv`: three rows have a 66-byte
   message (indices 4, 26, 48).
4. Imported the pinned `reference.py` read-only and tested row 4
   (pk 66 bytes, msg 66 bytes, sig 131 bytes, expected TRUE):
   - declared order `schnorr_verify(msg, pk, sig)` -> `True`
   - keyword order `schnorr_verify(msg=..., pubkey=..., sig=...)` -> `True`
   - BIP positional order `schnorr_verify(pk, msg, sig)` -> `False`, no
     exception (message byte 0 is 0xFF, so `point_from_bytes(msg)` returns
     `None`)
5. Crafted a 66-byte message that is itself a valid encoded point (`pk2` for
   secret key 2), and signed the 66-byte victim public-key bytes as a message
   under `pk2`. Then:
   - BIP positional order `schnorr_verify(pk, pk2, sig2)` -> `True`
   - intended tuple via named parameters
     `schnorr_verify(msg=pk2, pubkey=pk, sig2)` -> `False`

Thus the silent transposition behavior is real for any message whose byte length
equals 66 (the public key length); it does not require the message to be a valid
point for the call to avoid errors, only to potentially return True on the
swapped tuple. Test vector 4 demonstrates the silent `False`; the crafted case
demonstrates silent `True` for a tuple the BIP's Verify rejects.

## Outcome reasoning

Answered as a finding at `informational` severity. The defect is the
undocumented parameter-order discrepancy between the BIP/formal `Verify(pk, m,
sig)` and the reference implementation's `schnorr_verify(msg, pubkey, sig)`.
The BIP/formal specs and the scheme itself are not wrong; `reference.py` is
internally consistent and its in-tree callers use its own order. The pinned
text does not state that Python callers will use BIP positional order, and the
BIP explicitly says the Python implementation is demonstration-only. However,
it is linked as the reference implementation of the algorithms and never notes
the order difference; because both pk and a 66-byte message are 66 bytes, a
BIP-order positional call gets no type/length error and silently evaluates the
transposed tuple (including a constructed True case). Fix: document the order
at the function or align with the BIP order.

## Prior records

Read: the six full records in `context/records/` (FND-357927, FND-359677 was
not there; present were FND-357927, FND-360059, FND-360112, FND-360126,
FND-373219, GRV-228828), plus the target records FND-357522, FND-357664,
FND-357896, FND-358228, FND-359626, FND-362278, GRV-217052, GRV-227462,
GRV-227620, GRV-227823, GRV-227946, and related records FND-357523,
FND-358112, FND-371767, FND-371707, GRV-219979, GRV-221433 (GRV-021433),
GRV-024110, GRV-227394, GRV-228576, GRV-228889, and older graveyard heads.

`GRV-217052` and `GRV-227946` establish that `reference.py` rejects wrong-length
pubkeys/signatures by `ValueError` while Lean/Rocq return false, with the BIP's
66/131-byte input preconditions making that difference explained.
`FND-360126` establishes that the CSV has no wrong-length verification rows.
Those checks concern lengths, not parameter order. No prior record found in the
repository (searches over `findings` and `graveyard` for
`schnorr_verify`, argument/parameter order, and `Verify(pk, m, sig)`) reports
this parameter-order discrepancy. The open tasks TASK-166608 and TASK-170731
ask analogous argument-order questions for `schnorr_sign` and `shrincs_verify`
but are not records and do not answer this lead.


## Script check_param_order.py

```python
#!/usr/bin/env python3
"""Check reference.py schnorr_verify parameter order against BIP/Lean/Rocq."""
import csv, hashlib, importlib.util, os, sys

PIN = "pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367"
FILES = {
    "bip-schnorr-secp521r1/reference.py": "f72163cf3874a793a030723451eb064e5e990e71",
    "bip-schnorr-secp521r1.md": "b80141c52cb872323be3912cfe3435a066ace341",
    "bip-schnorr-secp521r1/test-vectors.py": "5077ba93a80ddb587c9e74561c02c623d599dc5b",
    "bip-schnorr-secp521r1/test-vectors.csv": "19e3b5c375ef343b4fcf527fca55dc70e9d5fa51",
    "bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean": "6f7e5214068f05ca13903cb59fdc33bdf378f653",
    "bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v": "aaf2c527dfb18a65ebb5b352f79c331d08886204",
    "bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Restricted.lean": "f492ce3266351a9d9a11aaa102abc961030a3171",
}

def git_blob(p):
    b = open(p, "rb").read()
    return hashlib.sha1(b"blob %d\0" % len(b) + b).hexdigest()

print("== pinned blob hashes ==")
contents = {}
for rel, expected in FILES.items():
    p = os.path.join(PIN, rel)
    got = git_blob(p)
    contents[rel] = open(p, encoding="utf-8").read().splitlines()
    print(f"{rel}: {got} {'OK' if got == expected else 'MISMATCH expected '+expected}")

print("\n== key lines (1-based) ==")
for rel, ln in [
    ("bip-schnorr-secp521r1.md", 278),
    ("bip-schnorr-secp521r1/reference.py", 268),
    ("bip-schnorr-secp521r1/reference.py", 283),
    ("bip-schnorr-secp521r1/reference.py", 287),
    ("bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean", 394),
    ("bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v", 502),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Restricted.lean", 408),
    ("bip-schnorr-secp521r1/test-vectors.py", 89),
    ("bip-schnorr-secp521r1/test-vectors.py", 178),
]:
    print(f"{rel}:{ln}: {contents[rel][ln-1].strip()}")

print("\n== CSV rows with 66-byte messages ==")
rows = list(csv.reader(contents["bip-schnorr-secp521r1/test-vectors.csv"]))[1:]
len66 = []
for row in rows:
    idx, sk, pk, cxof, aux, msg_hex, sig_hex, result, comment = row
    ml = len(bytes.fromhex(msg_hex))
    if ml == 66:
        len66.append((idx, pk, msg_hex, sig_hex, result, comment))
print("indices:", [(x[0], x[4]) for x in len66])
print("total rows:", len(rows), "66-byte-message rows:", len(len66))

# Import pinned reference.py read-only (it only defines functions; main is guarded).
spec = importlib.util.spec_from_file_location("pinned_reference", os.path.join(PIN, "bip-schnorr-secp521r1/reference.py"))
ref = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ref)

print("\n== call-order check on test vector #4 (message length 66) ==")
row = next(r for r in rows if r[0] == "4")
idx, sk_hex, pk_hex, cxof, aux_hex, msg_hex, sig_hex, result_str, comment = row
pk = bytes.fromhex(pk_hex)
msg = bytes.fromhex(msg_hex)
sig = bytes.fromhex(sig_hex)
print("index:", idx, "len(pk):", len(pk), "len(msg):", len(msg), "len(sig):", len(sig),
      "expected:", result_str, "comment:", comment[:80])
print("correct positional order schnorr_verify(msg, pubkey, sig):",
      ref.schnorr_verify(msg, pk, sig))
print("keyword order schnorr_verify(msg=..., pubkey=..., sig=...):",
      ref.schnorr_verify(msg=msg, pubkey=pk, sig=sig))
try:
    swapped = ref.schnorr_verify(pk, msg, sig)
    print("BIP positional order schnorr_verify(pk, msg, sig): returned", swapped, "no exception")
except Exception as e:
    print("BIP positional order raised:", type(e).__name__, e)
print("point_from_bytes(msg) is None?", ref.point_from_bytes(msg) is None, "(message header byte:", msg[0], ")")

print("\n== crafted 66-byte valid message under swapped binding ==")
# Under the declared API, choose pubkey param = valid 66-byte point (from CSV row 4 msg? use point_to_bytes(2G)).
# Use scalar d=2 for the 'pubkey' second argument, and target pk bytes = victim public key bytes used as message.
# To keep runtime short, sign pk bytes (message) under key d=2, then call with first arg=pk (intended pk) and
# second arg=msg=pk2 bytes.  This is exactly the BIP-order call schnorr_verify(pk, msg, sig).
try:
    d2 = (2).to_bytes(66, "big")
    # scalar_to_bytes d=2 (header 0x10) via reference helper
    sk2 = ref.scalar_to_bytes(2)
    pk2 = ref.schnorr_pubkey_gen(sk2)
    # message = victim pk bytes (66 bytes)
    aux = bytes(32)
    sig2 = ref.schnorr_sign(pk, sk2, aux, ref.xsha256)
    r_correct = ref.schnorr_verify(pk, pk2, sig2)  # intended BIP Verify(pk, pk2, sig2)
    r_swapped = ref.schnorr_verify(pk, pk2, sig2)  # same call! careful
    # We want BIP-order call schnorr_verify(pk_intended, msg_intended, sig) -> ref params (msg=pk_intended, pubkey=msg_intended).
    # That call is ref.schnorr_verify(pk, pk2, sig2): msg=target pk bytes, pubkey=attacker pk2.  It returns True.
    # Under intended tuple Verify(pk_intended=pk, m=msg_intended=pk2, sig2), sig2 signs pk under pk2, so it is invalid.
    # Simulate a correct-order verifier by calling ref with named params as intended:
    r_intended = ref.schnorr_verify(msg=pk2, pubkey=pk, sig=sig2)
    print("BIP-order call ref.schnorr_verify(pk, msg=pk2, sig2):", r_correct)
    print("intended-tuple named call ref.schnorr_verify(msg=pk2, pubkey=pk, sig2):", r_intended)
except Exception as e:
    print("crafted check error:", type(e).__name__, e)
```
