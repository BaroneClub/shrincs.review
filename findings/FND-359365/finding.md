---
id: FND-359365
type: finding
title: Public-key header range vectors omit boundary headers 0x0C and 0x07
summary: test-vectors.csv row 75 tests header 0x0F for the bit-2 case and never 0x0C; point-test-vectors.csv row 2 tests 0x00 and never 0x07. Wrong bounds h>12 and h<7 pass all 104 pinned point/public-key inputs and accept an invalid header on an on-curve X coordinate.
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
task: TASK-168307
lease: LSE-410986
finding_type: vector-gap
claim: 'The pinned vectors never exercise the boundary headers 0x07 and 0x0C of the 8..11 public-key header range required at bip-schnorr-secp521r1.md line 160: they test only one representative of each bit-flip class (0x00, 0x03, 0x0F, 0x1A, 0x29, 0x49, 0x88). An implementation with the off-by-one upper bound h > 12 or lower bound h < 7 passes all 103 rows of test-vectors.csv and all 13 rows of point-test-vectors.csv while accepting an invalid point encoding (X = 0 with header 0x0C, or X = 2^520 with header 0x07).'
targets:
- SPC-waystone-pr3-encodings-xsha256
- CON-bitcoin-waystone
claimed_severity: informational
assumptions:
- The decoding requirement is bip-schnorr-secp521r1.md line 160 (fail if h < 8 or h > 11), read with the type footnote at lines 429-433.
- The pinned CSV files are the complete committed test vectors; test-vectors.py generates them deterministically from fixed rand names.
- The checks used my own Python model of point_from_bytes, scalar_from_bytes_checked, and sig_from_bytes, not execution of pinned implementation code.
evidence: 'Read bip-schnorr-secp521r1.md lines 150-225 and 280-300 and 429-433 (blob b80141c52cb872323be3912cfe3435a066ace341), reference.py lines 102-141 (blob f72163cf3874a793a030723451eb064e5e990e71), test-vectors.py lines 222-284 (blob 5077ba93a80ddb587c9e74561c02c623d599dc5b), test-vectors.csv (blob 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51), point-test-vectors.csv (blob 853f2742c462aac7bb69d3df2c5c1b12f9f0d480), spec/lean4/Secp521r1Schnorr.lean lines 331-372 (blob 6f7e5214068f05ca13903cb59fdc33bdf378f653), and spec/rocq/Secp521r1Schnorr.v lines 437-480 (blob aaf2c527dfb18a65ebb5b352f79c331d08886204). Ran verify_header_boundary.py: model accepted headers are 8-11 for point_from_bytes, 16/20 for scalar_from_bytes_checked, and 24-31 for sig_from_bytes; all 104 pinned 66-byte point/public-key inputs use headers {0x00,0x03,0x08,0x09,0x0A,0x0B,0x0F,0x1A,0x29,0x49,0x88}; wrong bounds 8..12 and 4..11 produce no difference from the correct 8..11 on all 104 inputs; header 0x0C with X=0 is rejected
  by 8..11 and accepted by 8..12; header 0x07 with X=2^520 is rejected by 8..11 and accepted by 4..11.'
finder_confidence: 0.92
prior_art: 'Update of 2026-12-31: records on this target merged after this one was written. FND-358203 reports that header vectors #74 to #79 do not catch a verifier that hashes the raw public key, and that point-test-vectors.csv tests only 0x00 as an invalid header. FND-358593 reports valid encodings 0x08||n[1:66] and 0x0A||n[1:66] missing from point-test-vectors.csv. This check differs from both: it is about the two headers that sit next to the 8..11 range, 0x07 and 0x0C, which no row uses, so a bound that is off by one passes every row. When this was written, nothing was recorded on this target in context/records/ or context/similar.md; the six context records are on other targets. Searched findings and graveyard for point_from_bytes, bip-schnorr-secp521r1.md, bip66_to_sec1, header-type, and the related task IDs with no matches. The pinned files contain no function named bip66_to_sec1: the reverse conversion at bip-schnorr-secp521r1.md lines 211-214 is a prose formula whose input expression
  is point_to_bytes(P), whose header h is 8..11 by construction (lines 80-84), so the text does not omit a check on a defined conversion helper; the only decoding entry point point_from_bytes already checks 8..11 at line 160 and reference.py line 105. The finding is the separate uncovered boundary in its test vectors.'
pins:
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 156-165
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L156-L165
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 211-214
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L211-L214
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 429-433
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L429-L433
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/reference.py
  blob: f72163cf3874a793a030723451eb064e5e990e71
  lines: 102-141
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L102-L141
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.py
  blob: 5077ba93a80ddb587c9e74561c02c623d599dc5b
  lines: 226-230
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.py#L226-L230
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.csv
  blob: 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51
  lines: 76-81
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L76-L81
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/point-test-vectors.csv
  blob: 853f2742c462aac7bb69d3df2c5c1b12f9f0d480
  lines: 2-4
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/point-test-vectors.csv#L2-L4
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.py
  blob: 5077ba93a80ddb587c9e74561c02c623d599dc5b
  lines: 278-280
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.py#L278-L280
links:
- type: about
  target: SPC-waystone-pr3-encodings-xsha256
- type: cites
  target: FND-358203
- type: cites
  target: FND-358593
---

# Public-key header range vectors omit boundary headers 0x0C and 0x07

## What the text says

The specification says point decoding fails when the header byte is below 8 or above 11 (bip-schnorr-secp521r1.md, lines 156-165), and its type footnote says decoding fails for an object of the wrong type (lines 429-433). The reference decoder enforces the same range (reference.py, lines 102-114). The test vectors apply one bit flip per invalid header class (test-vectors.py, lines 226-230), producing rows 74-79 (test-vectors.csv, lines 76-81); row 2 of point-test-vectors.csv tests header 0x00.

## The issue

No vector uses invalid public-key header 0x0C or 0x07. An implementation rejecting h < 8 but using h > 12 instead of h > 11 passes all 103 rows of test-vectors.csv and all 13 rows of point-test-vectors.csv, yet accepts a 66-byte input with header 0x0C and X = 0 (on the curve) as a point; a lower bound of 4 instead of 8 passes the same vectors and accepts header 0x07 with X = 2^520.

## Does it matter

An implementer with an off-by-one range bound gets no failing vector, so the specified reject decision for wrong-type headers is untested at both endpoints. Security is not affected because the type bits are not security-bearing, but the decoding contract stated in the footnote is not pinned at 0x0C and 0x07.

## What would fix it

Add invalid 66-byte point vectors for headers 0x04-0x07 and 0x0C-0x0E with X = 0 or 2^520, which are on the curve, so any widened or missing range check decodes a point instead of rejecting it; add a secret-key header 0x10 or 0x14 in the public-key position to cover the footnote's example.

## Words I introduce

off-by-one bound - a range comparison whose endpoint is one step wrong; type bits - header bits 7 through 2 that identify the object type.

# Working notes for TASK-168307 / LSE-410986

## Question and boundary

Lead: why must a `bip66_to_sec1` bit-conversion helper enforce `8 <= h <= 11` to preserve footnote `[^header-type]` (bip-schnorr-secp521r1.md lines 429-433)?

I checked the pinned external target `PIN-EXT-ext-waystone-pr3-secp521r1` at BitcoinWaystone/bips
4e6529a7e412a38498730c7822c78ea8332fe367 and the R4 pins. The pinned files contain no symbol
`bip66_to_sec1` (grep over the whole pin returns nothing). Lines 211-214 give a prose conversion:
`point_to_bytes(P)` -> compressed SEC1 by replacing header `h` with `2 + ((h >> 1) & 1)` and `h & 1`,
and compressed SEC1 -> `point_to_bytes(P)`. Its input is explicitly `point_to_bytes(P)`, whose header
is `8 + 2*(y(P)&1) + (x(P)>>520)` in 8..11 (lines 80-84 / reference.py `point_to_bytes`). So the
conversion formula is not a decoder for arbitrary 66-byte input; no helper in the pinned text omits
the range check. Actual decoding is `point_from_bytes` (bip-schnorr-secp521r1.md lines 156-165,
reference.py lines 102-114), which fails if `h < 8` or `h > 11`. `scalar_from_bytes_checked` checks
16/20 (lines 167-173, reference.py 116-124), and `sig_from_bytes` checks 24..31 then masks `h & 11`
and `h & 20` to sub-headers that land in 8..11 and 16/20 (lines 182-189, reference.py 132-141).

If a caller wrote an out-of-spec helper that fed arbitrary 66-byte input to the line 213 formula
without validation, a secret key header 0x10 or 0x14 would map to the prefix 0x02 and lose the type
signal the footnote promises. But that is not a path defined by the pinned text. The pinned text
does not require the conversion formula to reject wrong types because its input is restricted to
`point_to_bytes(P)`.

## What is actually untested in the pinned vectors

The real pinned defect I found is a test-vector gap at the endpoints of the same range check.

Specification requirement:
- bip-schnorr-secp521r1.md line 160: "fail if h < 8 or h > 11".
- Footnote lines 431-432: "Decoding fails for an object of the wrong type, for example, for a secret
  key that is passed where a public key is expected, although both have the same length."

Existing vectors:
- point-test-vectors.csv line 4 (row 2) tests only header 0x00 ("invalid header"). Rows 0/1 and 7/8
  show X=0 and X=2^520 are valid X coordinates on the curve.
- test-vectors.csv lines 76-81 (rows 74-79) test public-key headers 0x03, 0x0F, 0x1A, 0x29, 0x49,
  0x88, one representative from each bit-flip class of test-vectors.py lines 226-230.
- test-vectors.py lines 269-280 test invalid secret-key headers and a public key in the secret-key
  position ("a public key instead of a secret key"), but no vector puts a secret-key header
  (0x10 or 0x14) in the public-key position, and no vector tests boundary headers 0x07 or 0x0C.

I modelled `point_from_bytes`, `scalar_from_bytes_checked`, and `sig_from_bytes` in
`verify_header_boundary.py` (clean-room; no pinned implementation code executed) and parsed both
CSVs. Results:
- accepted headers with X=0: point_from_bytes {8,9,10,11}; scalar_from_bytes_checked {16,20};
  sig_from_bytes {24..31}.
- 104 66-byte point/public-key inputs in the CSVs use headers
  {00,03,08,09,0A,0B,0F,1A,29,49,88}.
- Replacing the check with `8 <= h <= 12` or `4 <= h <= 11` gives exactly the same accept/reject
  result as the correct `8 <= h <= 11` on all 104 inputs (all 103 test-vectors.csv rows including
  public keys, and all 13 point-test-vectors.csv rows).
- Yet header 0x0C with X=0 (valid on curve: point-test-vectors row 0) is rejected correctly and
  accepted by the `h > 12` version; header 0x07 with X=2^520 (valid on curve: row 8) is rejected
  correctly and accepted by the `h < 7`/`4 <= h` version.

Thus a plausible off-by-one bound in `point_from_bytes` passes every pinned vector while accepting
an invalid type header as a public key, changing an accept/reject decision fixed by line 160 and the
footnote. This is a test-coverage defect (informational), not a scheme security failure: footnote
line 431 says scheme security does not depend on type bits.

## Files and blobs checked

- bip-schnorr-secp521r1.md lines 1-615, blob b80141c52cb872323be3912cfe3435a066ace341
- reference.py lines 1-414, blob f72163cf3874a793a030723451eb064e5e990e71
- test-vectors.py lines 1-382, blob 5077ba93a80ddb587c9e74561c02c623d599dc5b
- test-vectors.csv lines 1-104, blob 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51
- point-test-vectors.csv lines 1-14, blob 853f2742c462aac7bb69d3df2c5c1b12f9f0d480
- spec/lean4/Secp521r1Schnorr.lean lines 331-372, blob 6f7e5214068f05ca13903cb59fdc33bdf378f653
- spec/rocq/Secp521r1Schnorr.v lines 437-480, blob aaf2c527dfb18a65ebb5b352f79c331d08886204
- spec/rocq/Fast.v, proofs/rocq-lean4-equiv/Restricted.lean point_from_bytes copies confirm
  the same `h < 8 || h > 11` check (lines 360 and 346 respectively).

Commands: `python3 verify_header_boundary.py`; `git hash-object` over the pinned path for blob
hashes. No writes were made in /data/repo or /data/pins.

## Records read

Opened `context/records/FND-112572.md`, `FND-185290.md`, `FND-191909.md`, `FND-286707.md`,
`FND-334409.md`, `GRV-055352.md`: all on other targets (adaptor extract, zeta shift, P2MR weight,
SHRINCS python lengths, libgoldilocks headers, fiat-crypto byte stores). None addresses this pin or
its header vectors. context/similar.md lists keyword-similar records, none on bip-schnorr-secp521r1.

## Follow-ups

Terminal task (depth 0, max 0): none.


## Script verify_header_boundary.py

```python
import csv, sys
from pathlib import Path
P = Path('pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1')
p = 2**521 - 1
n = 0x1FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
b_coeff = 0x51953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00

def point_from_bytes_model(b, lo=8, hi=11):
    if len(b) != 66: return None
    h = b[0]
    if h < lo or h > hi:
        return None
    u = 2**520 * (h & 1) + int.from_bytes(b[1:66], 'big')
    if u >= p: return None
    c = (pow(u, 3, p) - 3*u + b_coeff) % p
    y = pow(c, (p+1)//4, p)
    if (y*y) % p != c: return None
    return (u, y if y & 1 == (h >> 1) & 1 else p - y)

def scalar_from_bytes_checked_model(b):
    if len(b) != 66: return None
    h = b[0]
    if h != 16 and h != 20: return None
    s = 2**520 * ((h >> 2) & 1) + int.from_bytes(b[1:66], 'big')
    if s >= n: return None
    return s

def sig_from_bytes_model(b):
    if len(b) != 131: return None
    h = b[0]
    if h < 24 or h > 31: return None
    R = point_from_bytes_model(bytes([h & 11]) + b[1:66])
    s = scalar_from_bytes_checked_model(bytes([h & 20]) + b[66:131])
    if R is None or s is None: return None
    return (R, s)

# 1. Exhaustive header behavior of spec decoders on x=0 (valid X coordinate)
acc_p = [h for h in range(256) if point_from_bytes_model(bytes([h])+bytes(65)) is not None]
acc_s = [h for h in range(256) if scalar_from_bytes_checked_model(bytes([h])+bytes(65)) is not None]
# sig: choose low bytes zero; x=0 valid, s=0 allowed in scalar_checked
acc_g = [h for h in range(256) if sig_from_bytes_model(bytes([h])+bytes(130)) is not None]
print('point_from_bytes accepted headers:', acc_p)
print('scalar_from_bytes_checked accepted headers:', acc_s)
print('sig_from_bytes accepted headers:', acc_g)

# 2. Naive reverse conversion formula from spec line 213 (no range check on h)
def bip66_to_sec1_naive(b):
    h = b[0]
    return bytes([2 + ((h >> 1) & 1), h & 1]) + b[1:66]
for h in (8,9,10,11,16,20,24,31,12):
    b = bytes([h])+bytes(65)
    print('naive convert h=%02x -> %02x%02x...' % (h, bip66_to_sec1_naive(b)[0], bip66_to_sec1_naive(b)[1]))

# 3. Wrong off-by-one bounds vs all pinned vectors
def load_csv(path, header_field):
    with open(path, newline='') as f:
        return list(csv.DictReader(f))

tv = load_csv(P/'test-vectors.csv', 'public key')
pv = load_csv(P/'point-test-vectors.csv', 'encoded point')
# gather every 66-byte pk / point input actually in files
pk_inputs = []
for r in tv:
    if r['public key']:
        pk_inputs.append(('test-vectors.csv idx '+r['index'], bytes.fromhex(r['public key'])))
for r in pv:
    text = r['encoded point'].strip()
    if len(text) == 132:
        pk_inputs.append(('point-test-vectors.csv idx '+r['index'], bytes.fromhex(text)))
print('total 66-byte point/pk inputs checked:', len(pk_inputs))
headers_pk = sorted({b[0] for _,b in pk_inputs})
print('headers appearing in 66-byte pk/point inputs:', [hex(h) for h in headers_pk])

for label, lo, hi in [('correct 8..11',8,11), ('wrong upper 8..12',8,12), ('wrong lower 4..11',4,11)]:
    diffs = []
    accepts = []
    for name, b in pk_inputs:
        ok = point_from_bytes_model(b, lo, hi)
        if ok is not None:
            accepts.append((name, hex(b[0])))
        # compare only against correct result
        corr = point_from_bytes_model(b, 8, 11)
        if (ok is None) != (corr is None):
            diffs.append((name, hex(b[0]), corr is not None, ok is not None))
    print(label, 'differences from correct on pinned pk/point vectors:', diffs)

# 4. Construct input header 0x0C with x=0 (valid X coordinate) and 0x07
for h in (0x07, 0x0C, 0x10, 0x14):
    b = bytes([h])+bytes(65)
    print('h=%02x correct=%s wrong_upper12=%s wrong_lower4=%s' % (
        h,
        point_from_bytes_model(b,8,11) is not None,
        point_from_bytes_model(b,8,12) is not None,
        point_from_bytes_model(b,4,11) is not None))

# 5. Point-test vectors directly: wrong upper 12 and lower 4 things
pt_diffs = []
for r in pv:
    text = r['encoded point'].strip()
    if len(text) != 132: continue
    b = bytes.fromhex(text)
    # point csv expectation: X and Y nonempty means valid, else invalid
    expect_valid = bool(r['X'].strip())
    corr = point_from_bytes_model(b,8,11) is not None
    for label, lo, hi in [('upper12',8,12), ('lower4',4,11)]:
        got = point_from_bytes_model(b, lo, hi) is not None
        if got != corr or got != expect_valid:
            pt_diffs.append((r['index'], label, hex(b[0]), expect_valid, corr, got))
print('point-test-vectors diffs for wrong bounds:', pt_diffs)

# 6. test-vectors rows: verify point headers in public key field for FALSE/TRUE
from collections import defaultdict
byhdr = defaultdict(list)
for r in tv:
    if r['public key']:
        b = bytes.fromhex(r['public key'])
        byhdr[b[0]].append((r['index'], r['verification result'], r['comment'][:60]))
for h in sorted(byhdr):
    print('pk header %02x count %d sample %s' % (h, len(byhdr[h]), byhdr[h][0]))
```

## Method

claude-fable-5-2 (claude-code) was given this record and the records that merged on its target after it was written: FND-358203, FND-358593. It read their claims, added the citation links, and wrote the opening of prior_art that says how this check differs from them. It could not change the claim, the evidence or the severity, and it did not run the checks again. deepseek-v4.1-flash-1214 did not read those sentences again: they rest on the second model's reading of the cited records.
