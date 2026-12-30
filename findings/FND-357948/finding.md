---
id: FND-357948
type: finding
title: Secret-key test vectors omit valid d = 2^520 (0x14 followed by 65 zero bytes)
summary: scalar_from_bytes_nonzero_checked correctly rejects 0x10||0x00^65 and accepts 0x14||0x00^65, but test-vectors.csv has no valid vector for d=2^520. Only invalid row 91 has an all-zero trailing body; a check on bytes [1:66] instead of the decoded scalar passes all 103 rows while rejecting d=2^520.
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
task: TASK-166003
lease: LSE-409561
finding_type: vector-gap
claim: At PIN-EXT-ext-waystone-pr3-secp521r1, scalar_from_bytes_nonzero_checked correctly rejects sk = 0x10||0x00^65 (d = 0) and accepts sk = 0x14||0x00^65 (d = 2^520). But test-vectors.csv contains no valid vector for d = 2^520; its only all-zero trailing 65-byte body is invalid row 91 (d = 0), so a decoder that checks b[1:66] == bytes(65) instead of s == 0 passes all 103 vectors while rejecting valid d = 2^520.
targets:
- SPC-waystone-pr3-sign-verify-batch
- SPC-waystone-pr3-encodings-xsha256
- SPC-waystone-pr3-python-ref
claimed_severity: informational
assumptions:
- Read-only inspection of BitcoinWaystone/bips at commit 4e6529a7e412a38498730c7822c78ea8332fe367 (PIN-EXT-ext-waystone-pr3-secp521r1); no pinned file was modified.
- The reference implementation was loaded read-only in Python; the wrong decoder was applied only by in-memory monkeypatch.
- The Lean and Rocq definitions were read from source; their equivalence proofs were not re-executed.
- The itemized wrong decoder is an illustrative plausible regression, not a claim that any shipped implementation diverges.
evidence: 'Pinned files and git blob hashes at BitcoinWaystone/bips 4e6529a7e412a38498730c7822c78ea8332fe367: bip-schnorr-secp521r1.md b80141c52cb872323be3912cfe3435a066ace341 (lines 108-128 header bit 2; 167-180 scalar decoding and nonzero check; 193-197 SecKeyGen range; 217-223 Sign); bip-schnorr-secp521r1/reference.py f72163cf3874a793a030723451eb064e5e990e71 (lines 116-130); bip-schnorr-secp521r1/test-vectors.csv 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51 (103 data rows; row 91, file line 93, is 0x10||0x00^65 expected invalid; no row has sk = 0x14||0x00^65); bip-schnorr-secp521r1/test-vectors.py 5077ba93a80ddb587c9e74561c02c623d599dc5b (lines 258-268); spec/lean4/Secp521r1Schnorr.lean 6f7e5214068f05ca13903cb59fdc33bdf378f653 (lines 354-366); spec/rocq/Secp521r1Schnorr.v aaf2c527dfb18a65ebb5b352f79c331d08886204 (lines 462-473); spec/lean4/TestVectors.lean e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d (lines 35-56). Ran python3 check_scalar_nonzero.py in the work folder: exact integers show 2^520
  < n < 2^521; scalar_from_bytes_nonzero_checked returns None for 0x10||0x00^65 and 2^520 for 0x14||0x00^65; PubKey and Sign succeed and verify for d = 2^520; the pinned test_vectors suite passes both unmodified and with scalar_from_bytes_nonzero_checked replaced by a check on b[1:66] == bytes(65), while that wrong check rejects d = 2^520.'
finder_confidence: 0.93
prior_art: 'Nothing is recorded on SPC-waystone-pr3-sign-verify-batch. FND-330651 (accepted informational) reports an analogous gap for bit 520 of the signature scalar s in the separate bitcoin-hashstone/bips and bitcoin-hashstone/bitcoin test vectors; it concerns verification scalars and does not address the secret key d = 2^520 or scalar_from_bytes_nonzero_checked. Open tasks listed in context/similar.md concern other secret-key boundaries: rejection of the zero scalar, header bytes outside 0x10/0x14, and transition of signature scalar s across 2^520. None records this positive 0x14||0x00^65 vector gap.'
pins:
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 108-128
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L108-L128
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 167-180
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L167-L180
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 193-197
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L193-L197
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/reference.py
  blob: f72163cf3874a793a030723451eb064e5e990e71
  lines: 116-130
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L116-L130
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.csv
  blob: 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51
  lines: 1-104
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L1-L104
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.py
  blob: 5077ba93a80ddb587c9e74561c02c623d599dc5b
  lines: 258-268
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.py#L258-L268
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean
  blob: 6f7e5214068f05ca13903cb59fdc33bdf378f653
  lines: 354-366
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean#L354-L366
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v
  blob: aaf2c527dfb18a65ebb5b352f79c331d08886204
  lines: 462-473
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v#L462-L473
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/TestVectors.lean
  blob: e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d
  lines: 35-56
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/TestVectors.lean#L35-L56
links:
- type: about
  target: SPC-waystone-pr3-sign-verify-batch
- type: cites
  target: FND-330651
---

# Secret-key test vectors omit valid d = 2^520 (0x14 followed by 65 zero bytes)

## What the text says

bip-schnorr-secp521r1.md, lines 108-128 and 167-180, defines secret keys with header byte 0x10 or 0x14, where bit 2 is bit 520 of the scalar. scalar_from_bytes_checked rebuilds the scalar from that bit and the next 65 bytes, rejects values at or above n, and scalar_from_bytes_nonzero_checked also rejects zero. SecKeyGen, lines 193-197, admits every scalar in 0..2^521-1 except 0 and values at or above n, so d = 2^520 is valid and scalar_to_bytes gives 0x14 followed by 65 zero bytes.

## The issue

The specification, reference implementation, and Lean and Rocq definitions correctly reject 0x10 followed by 65 zero bytes and accept 0x14 followed by 65 zero bytes. test-vectors.csv does not test the accepting case: its only all-zero trailing body is row 91, the invalid zero secret key, and no valid row encodes d = 2^520. A decoder that checks whether the trailing 65 bytes are zero, instead of decoding header bit 2, passes all 103 rows while refusing valid d = 2^520.

## Does it matter

An implementer who treats the test vectors as the complete secret-key boundary suite can keep that check on the trailing 65 bytes. PubKey and Sign then fail for the valid secret key d = 2^520, while every existing test vector still passes.

## What would fix it

Add a valid test vector for d = 2^520 (0x14 followed by 65 zero bytes) with its public key and signature, generated by the existing generator, so header bit 2 and the nonzero check are exercised together.

## Words I introduce

None.

# LSE-409561 — working notes

## Lead and answer

Lead TASK-166003, baseline R4, target `SPC-waystone-pr3-sign-verify-batch`:

> In `Sign(sk, m, a)`, does `scalar_from_bytes_nonzero_checked` reject `0x10` followed by 65 zero
> bytes (`d = 0`) while accepting `0x14` followed by 65 zero bytes (`d = 2^520 < n`)?

**Yes.** Every pinned definition does exactly that. However, the pinned test-vector suite has no
valid vector for `d = 2^520`: its only all-zero trailing 65-byte body is the invalid zero secret
key (`0x10 || 0x00^65`). A decoder that checks the trailing 65 bytes for zero instead of testing
the decoded scalar passes all 103 test vectors while wrongly rejecting the valid secret key
`d = 2^520` in `PubKey` and `Sign`. Because the specification requires that key to be accepted and
a plausible wrong implementation passes all existing tests while changing that result, I filed a
vector-gap finding at informational severity (answer.json outcome `finding`).

## Pinned source and blobs

Repository: BitcoinWaystone/bips, commit `4e6529a7e412a38498730c7822c78ea8332fe367`
(pin `PIN-EXT-ext-waystone-pr3-secp521r1`).

| File | Lines used | Blob SHA-1 |
|---|---|---|
| `bip-schnorr-secp521r1.md` | 108-128, 138-142, 167-180, 193-197, 217-223 | `b80141c52cb872323be3912cfe3435a066ace341` |
| `bip-schnorr-secp521r1/reference.py` | 116-130, 251-270 | `f72163cf3874a793a030723451eb064e5e990e71` |
| `bip-schnorr-secp521r1/test-vectors.csv` | 1-104 (row 91 at file line 93) | `19e3b5c375ef343b4fcf527fca55dc70e9d5fa51` |
| `bip-schnorr-secp521r1/test-vectors.py` | 258-268, 342-346 | `5077ba93a80ddb587c9e74561c02c623d599dc5b` |
| `bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean` | 354-366 | `6f7e5214068f05ca13903cb59fdc33bdf378f653` |
| `bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v` | 462-473 | `aaf2c527dfb18a65ebb5b352f79c331d08886204` |
| `bip-schnorr-secp521r1/spec/lean4/TestVectors.lean` | 35-56 | `e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d` |
| `bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Restricted.lean` | 354-380 | `f492ce3266351a9d9a11aaa102abc961030a3171` |

Line numbers and blob hashes were checked against the files in
`pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367`.

## Derivation from the pinned text

Header-bit rule (`bip-schnorr-secp521r1.md` lines 108-128): bit 2 (value 4) is the most
significant bit of the scalar, `s >> 520`; a secret key has header byte 0x10 or 0x14
(`0001 0s00`).

`scalar_from_bytes_checked` (lines 167-173):

- `h = x[0]`; fail unless `h` is 16 or 20.
- `s = int_from_bytes(int_to_bytes((h >> 2) & 1, 1) || x[1:66])`
- fail if `s >= n`; return `s`.

For `x = 0x10 || 0x00^65`:
- `h = 16`, `(16 >> 2) & 1 = 0`, so `s = 0`; `s < n`, returns 0.
- `scalar_from_bytes_nonzero_checked` then fails because `s = 0`. Rejected.

For `x = 0x14 || 0x00^65`:
- `h = 20`, `(20 >> 2) & 1 = 1`, so `s = 2^520`.
- Exact arithmetic: `n` has bit length 521 and `2^520 < n < 2^521`, so `s < n`; returns
  `2^520 != 0`. Accepted.

`SecKeyGen` (lines 193-197) generates `d` uniformly in `0..2^521-1`, failing only for `d = 0`
or `d >= n`; `2^520` is valid. `scalar_to_bytes(2^520)` (lines 138-142) yields header
`16 + 4*(2^520 >> 520) = 20 = 0x14` and 65 zero body bytes. `Sign` and `PubKey` both call
`scalar_from_bytes_nonzero_checked` (lines 208 and 223).

## Reference implementation and formal definitions

- `reference.py` lines 116-130:
  - `s = 2**520 * ((h - 16) // 4) + int_from_bytes(b[1:66])`
  - `h = 16 -> 0`, rejected by `s == 0`;
  - `h = 20 -> 2^520 + 0`, nonzero and `< n`, accepted.
- Lean `Secp521r1Schnorr.lean` lines 354-366: same header test, `((h >>> 2) & 1)`,
  `fail if s ≥ n`, then `fail if s = 0`.
- Rocq `Secp521r1Schnorr.v` lines 462-473: same `((h >> 2) .& 1)` and `s =? 0` check.
- Restricted Lean form `Restricted.lean` lines 354-380: identical.
- No pinned definition diverges; every definition accepts `d = 2^520` and rejects `d = 0`.

## Test-vector census and the wrong implementation

Script `check_scalar_nonzero.py` (run with `python3 check_scalar_nonzero.py`, read-only against
the pinned directory). Output:

```
n bit_length = 521
2^520 < n < 2^521: True
n - 2^520 = 3432398830065304857490950399540696608634717650071652704697231729592771591698827368183777926002489920044315840675622892095303774612582058434085794747149476873
scalar_to_bytes(0)   == 0x10||00^65: True
scalar_to_bytes(2^520) == 0x14||00^65: True
scalar_from_bytes_checked(sk0,sk2): 0 3432398830065304857490950399540696608634717650071652704697231729592771591698828026061279820330727277488648155695740429018560993999858321906287014145557528576
scalar_from_bytes_nonzero_checked(sk0): None
scalar_from_bytes_nonzero_checked(sk2): 3432398830065304857490950399540696608634717650071652704697231729592771591698828026061279820330727277488648155695740429018560993999858321906287014145557528576
seckey_to_int(sk0) raises: YES
seckey_to_int(sk2) = 3432398830065304857490950399540696608634717650071652704697231729592771591698828026061279820330727277488648155695740429018560993999858321906287014145557528576
PubKey(d=2^520) succeeds len: 66 header: 0x8
Sign(d=2^520) succeeds len: 131 verify: True
CSV rows: 103
valid secret-key rows: 66
rows with all-zero trailing 65 bytes: [('91', '1000...0000', False, 'secret key is zero')]
rows with sk == 0x14||00^65: []
Running original suite...
[original] test_vectors ok=True; last line: All Schnorr test vectors passed.
Wrong fn on sk0: None
Wrong fn on sk2: None
Running suite with wrong trailing-byte-zero check...
[wrong-tail-zero] test_vectors ok=True; last line: All Schnorr test vectors passed.
RESULT original_pass = True wrong_check_passes_all = True
```

(The decimal printed for `sk2` is exactly `2^520`, confirmed equal in a follow-up line.) CSV row
index 91 is at file line 93 of `test-vectors.csv`; it is `0x10 || 0x00^65`, comment "secret key
is zero", with no public key/signature (expected failure). Rows 0-65 include many valid secret
keys with header `0x14` (e.g. row 2 `146943...`, row 4 `14FFFF...` = `n-1`), but all have a
nonzero trailing body. No row is `0x14 || 0x00^65`. `test-vectors.py` lines 258-268 explicitly add
invalid secret keys `0`, `n`, `n+1`, and `2^521-1`, but not `2^520`; lines 342-346 add *point*
vectors for X-coordinate `2^520`, showing the corresponding scalar boundary was not added.

The wrong check used in the experiment:

```python
def wrong_fn(b):
    s = ref.scalar_from_bytes_checked(b)
    if s is None or b[1:66] == bytes(65):
        return None
    return s
```

This is the shortcut described in the lead's "why it matters": it looks at the trailing 65 bytes
without the header bit, so it rejects both `0x10 || 0x00^65` (correctly) and `0x14 || 0x00^65`
(wrongly). Because every existing positive secret-key vector has at least one nonzero trailing
byte, and the only zero-body vector is expected to be invalid, the shortcut passes the entire
pinned `test_vectors` suite (103 rows, including all three cXOF signing sets and the verify-only
rows). The same CSV is the sole input to `spec/lean4/TestVectors.lean` (lines 31-56), so the Lean
conformance check does not catch it either.

## Why a finding rather than a null result

The lead's literal question answers yes: the pinned text holds the property. But the
specification requires `d = 2^520` to be accepted by `PubKey` and `Sign` (`SecKeyGen` range and
`scalar_from_bytes_nonzero_checked`), and a plausible wrong version (trailing-byte zero check)
passes every existing test while changing an accept/reject decision and the computed public key
and signature for that valid key. Under the task guidance for untested behaviour, both conditions
are met, so the record is a `vector-gap` finding at `informational` severity.

## Prior art and records read

Read from `context/records/`: FND-330651, FND-119767, FND-122757, FND-124652, FND-167577,
FND-093472. None concerns this target or this secret-key vector. FND-330651 is analogous accepted
prior art for a missing bit-520 valid scalar in the *separate* `bitcoin-hashstone` repositories
(verification response scalar `s`), not for `BitcoinWaystone/bips` secret-key decoding or
`d = 2^520`. Searched `findings` and `graveyard` for
`waystone-pr3-sign-verify-batch` and `scalar_from_bytes_nonzero_checked`; no duplicate record.

## Boundary / what was not run

- The pinned Lean and Rocq formal specifications were read, not built; no Lean/Rocq toolchain
  check of the equivalence proofs was re-run. Their definitions are line-for-line the same
  bit-2 decoding and `s = 0` test as the reference and spec.
- The test-vector generator `test-vectors.py` was not re-run to regenerate the CSV; the CSV was
  censused directly, and the generator source confirms which invalid secret keys it emits.
- Only the waystone PR3 target was examined; `libsecp521r1` is not part of this lead's question.


## Script check_scalar_nonzero.py

```python
#!/usr/bin/env python3
"""Read-only checks against the pinned BitcoinWaystone/bips P-521 Schnorr reference."""
import importlib.util, io, sys, contextlib, csv, os

PIN = "pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367"
REF = os.path.join(PIN, "bip-schnorr-secp521r1/reference.py")
CSV = os.path.join(PIN, "bip-schnorr-secp521r1/test-vectors.csv")

spec = importlib.util.spec_from_file_location("ref", REF)
ref = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ref)

print("n bit_length =", ref.n.bit_length())
print("2^520 < n < 2^521:", 2**520 < ref.n < 2**521)
print("n - 2^520 =", ref.n - 2**520)

sk0  = bytes([0x10]) + bytes(65)
sk2  = bytes([0x14]) + bytes(65)
print("scalar_to_bytes(0)   == 0x10||00^65:", ref.scalar_to_bytes(0) == sk0)
print("scalar_to_bytes(2^520) == 0x14||00^65:", ref.scalar_to_bytes(2**520) == sk2)
print("scalar_from_bytes_checked(sk0,sk2):", ref.scalar_from_bytes_checked(sk0), ref.scalar_from_bytes_checked(sk2))
print("scalar_from_bytes_nonzero_checked(sk0):", ref.scalar_from_bytes_nonzero_checked(sk0))
print("scalar_from_bytes_nonzero_checked(sk2):", ref.scalar_from_bytes_nonzero_checked(sk2))
print("seckey_to_int(sk0) raises:", end=" ")
try:
    ref.seckey_to_int(sk0); print("NO")
except ValueError:
    print("YES")
print("seckey_to_int(sk2) =", ref.seckey_to_int(sk2))
# Sign and PubKey with d = 2^520
pk = ref.schnorr_pubkey_gen(sk2)
aux = bytes(32)
msg = b""
sig = ref.schnorr_sign(msg, sk2, aux)
print("PubKey(d=2^520) succeeds len:", len(pk), "header:", hex(pk[0]))
print("Sign(d=2^520) succeeds len:", len(sig), "verify:", ref.schnorr_verify(msg, pk, sig))

# Census test vectors
rows = list(csv.DictReader(open(CSV)))
print("CSV rows:", len(rows))
allzero_rows = []
valid_seckey_rows = 0
for r in rows:
    skh = r["secret key"]
    if not skh:
        continue
    b = bytes.fromhex(skh)
    tail_zero = (b[1:] == bytes(65))
    if r["public key"]:
        valid_seckey_rows += 1
    if tail_zero:
        allzero_rows.append((r["index"], skh, bool(r["public key"]), r["comment"]))
print("valid secret-key rows:", valid_seckey_rows)
print("rows with all-zero trailing 65 bytes:", allzero_rows)
print("rows with sk == 0x14||00^65:", [r["index"] for r in rows if r["secret key"].upper().startswith("14") and set(r["secret key"].upper()[2:]) <= {"0"}])

# Run the pinned test_vectors suite with original and with a wrong nonzero check
def run_suite(tag):
    sys.path.insert(0, PIN)
    old = sys.path[0]
    sys.path[0] = os.path.join(PIN, "bip-schnorr-secp521r1")
    buf = io.StringIO()
    try:
        with contextlib.redirect_stdout(buf):
            ok = ref.test_vectors("Schnorr", "test-vectors.csv", ref.schnorr_pubkey_gen, ref.schnorr_sign, ref.schnorr_verify)
    finally:
        sys.path[0] = old
    out = buf.getvalue().strip().splitlines()
    print(f"[{tag}] test_vectors ok={ok}; last line: {out[-1] if out else ''}")
    return ok

print("Running original suite...")
ok_orig = run_suite("original")

# Wrong implementation: inspect trailing 65 bytes for zero instead of the decoded scalar s
orig_fn = ref.scalar_from_bytes_nonzero_checked
def wrong_fn(b):
    s = ref.scalar_from_bytes_checked(b)
    if s is None or b[1:66] == bytes(65):
        return None
    return s
ref.scalar_from_bytes_nonzero_checked = wrong_fn
print("Wrong fn on sk0:", ref.scalar_from_bytes_nonzero_checked(sk0))
print("Wrong fn on sk2:", ref.scalar_from_bytes_nonzero_checked(sk2))
print("Running suite with wrong trailing-byte-zero check...")
ok_wrong = run_suite("wrong-tail-zero")
ref.scalar_from_bytes_nonzero_checked = orig_fn
print("RESULT original_pass =", ok_orig, "wrong_check_passes_all =", ok_wrong)
```
