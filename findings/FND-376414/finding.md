---
id: FND-376414
type: finding
title: Wayscript required vectors omit truncated push with OP_SUCCESSx inside payload
summary: bip-wayscript.md L146 applies BIP342 from opcode decoding; BIP342 L56-62 fails a truncated push and succeeds only at a decoded OP_SUCCESSx. The eight required vectors L301-313 omit both, so a verifier that truncates the push or treats payload 0xbb as success passes them.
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
task: TASK-169632
lease: LSE-429873
finding_type: vector-gap
claim: bip-wayscript.md L146 applies BIP342 from opcode decoding, so under bip-0342.mediawiki L56-62 a 0xc2 script whose truncated push contains 0xbb in its available payload must fail at step 2.2. The required Test Vectors list (bip-wayscript.md L301-313) has no malformed-push or OP_SUCCESSx case, so a verifier that treats those payload bytes as success, or silently truncates the push, passes every required vector.
targets:
- SPC-waystone-pr1-script-exec-budget
claimed_severity: informational
assumptions:
- Read-only analysis of bip-wayscript.md and bip-0342.mediawiki at PIN-EXT-ext-waystone-pr1-wayscript (BitcoinWaystone/bips commit 411ae09456b249a0410ce0a06d2600cd4137f228); blob hashes verified locally.
- The Test Vectors list at L301-313 is a minimum set that a qualifying suite must include; no vector file or reference implementation exists in this pin (L297-303 are TK).
- The wrong verifiers named are plausible models of our own, not pinned implementations; no pinned code was executed.
evidence: 'Pins: bip-wayscript.md blob bbe36819e707c2c717e83e26086d982b05427224, lines 112-114 (rules apply only to leaf version 0xc2), 144-149 (apply BIP342 starting at opcode decoding), 297-303 (Reference Implementation TK, Test Vectors TK), 301-313 (eight required vector kinds). bip-0342.mediawiki blob d073b701ce785ab497d5d409640a16727af3a25b, lines 54-62 (opcodes decoded one by one; step 2.1 OP_SUCCESSx set includes 187-254; step 2.2 push extending past script end fails). Ran verify_decode_push.py with python3: it verified both blob hashes and line anchors, confirmed none of the eight required items mentions OP_SUCCESS, truncated, malformed, decode, pushdata or 0xbb, and modelled BIP342 step 2. For 4c ff + 10 bytes containing 0xbb at payload offset 2, len 12, the push requires 255 bytes after its length byte and fails at step 2.2; 0xbb is never at an opcode boundary. Controls: 0xbb at position 0 followed by a truncated push returns success at step 2.1; a complete 10-byte push 4c 0a +
  payload with 0xbb inside decodes to end without success; 4c alone fails at the missing length byte; a complete push followed by 0xbb at the next boundary returns success at step 2.1. Output: ALL CHECKS PASSED.'
finder_confidence: 0.9
prior_art: FND-357787 (over-length signature body), FND-365036 (wrong key_data length), FND-371108 (sigops budget cliff) and FND-357848 (large-element cap) report other omissions from the same required Test Vectors list, and GRV-220182 and GRV-227887 establish that Wayscript inherits BIP342 opcode decoding and that a decoded OP_SUCCESSx succeeds before budget or execution; GRV-225404 establishes that 0xbb inside a complete 521-byte push is payload data, not an opcode. None reports a truncated push whose available payload contains a success byte or the missing required vector for that decode rule, so this check adds that omitted case.
pins:
- pin: PIN-EXT-ext-waystone-pr1-wayscript
  path: bip-wayscript.md
  blob: bbe36819e707c2c717e83e26086d982b05427224
  lines: 144-149
  permalink: https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L144-L149
- pin: PIN-EXT-ext-waystone-pr1-wayscript
  path: bip-0342.mediawiki
  blob: d073b701ce785ab497d5d409640a16727af3a25b
  lines: 54-62
  permalink: https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-0342.mediawiki#L54-L62
- pin: PIN-EXT-ext-waystone-pr1-wayscript
  path: bip-wayscript.md
  blob: bbe36819e707c2c717e83e26086d982b05427224
  lines: 301-313
  permalink: https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L301-L313
- pin: PIN-EXT-ext-waystone-pr1-wayscript
  path: bip-wayscript.md
  blob: bbe36819e707c2c717e83e26086d982b05427224
  lines: 297-303
  permalink: https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L297-L303
- pin: PIN-EXT-ext-waystone-pr1-wayscript
  path: bip-wayscript.md
  blob: bbe36819e707c2c717e83e26086d982b05427224
  lines: 112-114
  permalink: https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L112-L114
links:
- type: about
  target: SPC-waystone-pr1-script-exec-budget
- type: cites
  target: FND-357787
- type: cites
  target: FND-365036
- type: cites
  target: FND-371108
- type: cites
  target: FND-357848
- type: cites
  target: GRV-220182
- type: cites
  target: GRV-227887
- type: cites
  target: GRV-225404
---

# Wayscript required vectors omit truncated push with OP_SUCCESSx inside payload

## What the text says

Wayscript applies BIP 342 from opcode decoding (bip-wayscript.md, lines 146-148). BIP 342 decodes the script into opcodes one by one: a listed success opcode makes validation succeed only when encountered, and a push opcode that would extend past the end of the script fails (bip-0342.mediawiki, lines 56-62). The required Test Vectors list names eight kinds of spend that must be included (bip-wayscript.md, lines 301-313).

## The issue

That list includes no truncated push and no success opcode, so it does not require a case where byte 0xbb (success opcode 187) lies inside the available bytes of a truncated push. Under lines 146-148 and 56-62 such a script must fail at the push decode step, because 0xbb is data, not a decoded opcode. A verifier that slices an over-long push to the bytes present, or scans those bytes for a success byte, accepts the script and still passes every listed kind.

## Does it matter

Implementers relying on the required list could ship a verifier that accepts a spend the specification requires to fail. The reference implementation and test vectors are placeholders at this revision (bip-wayscript.md, lines 297-303), so the list is the only stated test requirement.

## What would fix it

Add a required vector for a truncated push whose available bytes contain a success byte, expecting failure at the push decode step, plus a control where the same byte is a decoded opcode and validation succeeds.

## Words I introduce

- Truncated push: a push opcode whose declared data extends past the end of the script.
- Success byte: a byte whose value is a listed success opcode when encountered as an opcode.
- Available bytes: the bytes of the script remaining after a push length is read.

# Working notes — LSE-429873 / TASK-169632 (baseline R4)

## Lead

"Conversely, if a `0xc2` script contains a truncated push opcode (e.g. `OP_PUSHDATA1 0xff <only 10 bytes including 0xbb>`) where byte `0xbb` (`OP_SUCCESS187`) lies INSIDE the push payload rather than at an opcode boundary, does opcode decoding fail at BIP 342 step 2.2?"

Target: `SPC-waystone-pr1-script-exec-budget`.
Pin used: `PIN-EXT-ext-waystone-pr1-wayscript` (BitcoinWaystone/bips at `411ae09456b249a0410ce0a06d2600cd4137f228`), files `bip-wayscript.md` and `bip-0342.mediawiki`.

## Answer to the literal question

Yes. Wayscript limits its rules to leaf version `0xc2` (bip-wayscript.md L112-114) and applies
BIP 342 starting at opcode decoding (L144-149). BIP 342 L56-62 decodes the script into opcodes
one by one. Step 2.1 succeeds only when an opcode numbered in the listed range (including
187-254) is encountered; a byte inside a push payload is data and is not decoded as an opcode.
Step 2.2 fails a push opcode whose declared data extends past the end of the script. For
`4c ff` followed by only 10 bytes (one of them `bb`), total length 12, `OP_PUSHDATA1` declares
255 bytes of data; decoding reaches position 2 and needs 255 bytes, only 10 remain, so step 2.2
fails. The `0xbb` is never at an opcode boundary and step 2.1 is never reached.

## Blob/line verification

Locally computed git blob hashes (via hashlib "blob len\0content") match the pinned manifest:

- `bip-wayscript.md` = `bbe36819e707c2c717e83e26086d982b05427224` (663 lines)
- `bip-0342.mediawiki` = `d073b701ce785ab497d5d409640a16727af3a25b`

Key lines checked:

- bip-wayscript.md L112-114: scope is script path spends of P2MR outputs with leaf version `0xc2`.
- bip-wayscript.md L144-149: "At the script execution step of [BIP-Waystone], apply [BIP342]
  starting at opcode decoding, with the changes below..." The changes below (signature opcodes,
  large elements) do not alter opcode decoding or the OP_SUCCESSx set/order.
- bip-wayscript.md L201-206: 6,000-byte cap replaces the initial-stack 520-byte limit; "The
  520-byte limit on pushes in the script is unchanged." The lead example is 255 declared bytes
  (below 520) and is truncated, so it fails at decode step 2.2 before any push-size limit.
- bip-0342.mediawiki L52: BIP342 itself is for leaf version `0xc0`; it is reached for `0xc2`
  through Wayscript L146.
- bip-0342.mediawiki L56: "The script ... is decoded into opcodes, one by one".
- bip-0342.mediawiki L57: step 2.1, OP_SUCCESSx set includes 187-254, success only "if any
  opcode ... is encountered", and "This is true even if later bytes in the tapscript would
  fail to decode otherwise."
- bip-0342.mediawiki L62: step 2.2, "If any push opcode fails to decode because it would extend
  past the end of the tapscript, fail."
- bip-wayscript.md L297-303: Reference Implementation and Test Vectors are `TK` / `TK.` The
  Test Vectors paragraph says "Test vectors must include:".
- bip-wayscript.md L301-313: eight required vector kinds. None mentions OP_SUCCESSx, truncated
  push, malformed push, opcode decoding, PUSHDATA or 0xbb.

## Why the result is an informational vector-gap finding

The literal rule holds; the pinned text has no wrong rule and no implementation code at this pin.
But the required Test Vectors list leaves this specified accept/reject decision untested:

1. What written text requires the behaviour: Wayscript L146 incorporates BIP 342 from opcode
   decoding; BIP 342 L56-62 requires the example script to fail at step 2.2 and allows success
   at step 2.1 only for a decoded OP_SUCCESSx opcode.
2. What existing test is missing it: no vector file exists at the pin (L299, L303 are TK); the
   only stated test requirement is the eight-item list at L304-313, and none of the eight items
   requires a malformed/truncated push or an OP_SUCCESSx case.
3. Plausible wrong implementation: a decoder that slices an over-long push to the bytes present
   (e.g. Python slice, advancing past the end without failing) or scans the available payload
   bytes for an OP_SUCCESSx value before enforcing step 2.2. It accepts the lead script (or
   exits decode without failure) and changes the accept/reject result. It passes every listed
   vector kind because none requires a truncated push or an OP_SUCCESSx byte. The two controls
   in the script show the boundary distinction.

This is the same class as accepted sibling vector-gap findings on the same list and target
(FND-365036 for `key_data` length, FND-357787 for over-length signature body, FND-371108 for
the sigops budget cliff, FND-357848 for large-element rules), each of which names a distinct
missing rule. None covers opcode-decoding/OP_SUCCESSx vectors.

Severity: informational. The specification rule is clear; no reference implementation or
vector file exists at the pin, so no wrong runtime behaviour is demonstrated; the gap leaves
one specified decision untested. No low/medium consequence beyond untested coverage follows
from the pinned text alone.

## Script run

`verify_decode_push.py` (`python3 verify_decode_push.py`) verified both blob hashes and line
anchors, confirmed the eight list items contain none of the decode-related terms, and modelled
BIP342 step 2:

- `4c ff 00 11 bb 22 33 44 55 66 77 88` (len 12, `bb` at payload offset 2) -> `FAIL_2_2_PUSHDATA1`.
- `bb 4c ff ...` -> `SUCCESS_2_1` (success opcode at position 0, later truncation not decoded).
- `4c 0a ...` with `bb` inside payload -> `DECODED_END` (payload skipped as data, no success).
- `4c` alone -> `FAIL_2_2_LENBYTE`.
- `4c 0a ... bb` (payload then boundary `bb`) -> `SUCCESS_2_1`.

Output ended with `ALL CHECKS PASSED`.

## Prior records read

Context records: FND-357671, FND-357787, FND-365036, GRV-229310, GRV-229803, GRV-229931.
Other records opened from the shared clone: FND-357811, FND-357848, FND-357790, FND-358182,
FND-363107, FND-371108, FND-372032, FND-192628, GRV-119970, GRV-156007, GRV-199721,
GRV-116861, GRV-216830, GRV-220182, GRV-222961, GRV-225404, GRV-225976, GRV-226992,
GRV-227083, GRV-227535, GRV-227887.

Closest prior work:

- GRV-220182 (same target) says Wayscript inherits BIP342 opcode decoding and that a malformed
  push preceding OP_SUCCESSx fails BAD_OPCODE, while a decoded OP_SUCCESSx succeeds. It does
  not address a success byte inside a truncated push's available payload.
- GRV-227887 (same target) says BIP342 L57 makes OP_SUCCESSx succeed at decoding before budget,
  cap, and Wayscript changes. Same omission.
- GRV-225404 (target SPC-waystone-pr1-large-elements) says `0xbb` inside a complete 521-byte
  push payload is not OP_SUCCESS187 and the push then fails the 520-byte limit. Our case is the
  truncated push (declared 255 bytes, only 10 present), which fails earlier at step 2.2, and we
  additionally identify the missing required vector.
- FND-192628 (hashstone implementation target) notes that GetOp skips push payloads in that
  implementation; it is implementation evidence on another target, not a Wayscript vector record
  and not a duplicate.

## Tool/process note

No compiler or node build was used: the lead is about specification decoding text, not compiled
behaviour. Nothing outside `the work folder` was written; `/data/repo` was read only.


## Script verify_decode_push.py

```python
#!/usr/bin/env python3
"""Check BIP342 opcode-decoding rules as applied to Wayscript 0xc2 leaves,
for a truncated OP_PUSHDATA1 whose available payload contains 0xbb.
Reads the pinned files, verifies blob hashes, and models step 2 of BIP342.
"""
import hashlib, sys

PIN = "pins/BitcoinWaystone--bips-411ae09456b249a0410ce0a06d2600cd4137f228"
W = PIN + "/bip-wayscript.md"
B = PIN + "/bip-0342.mediawiki"

def blob_sha1(path):
    data = open(path, "rb").read()
    return hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()

expected = {
    W: "bbe36819e707c2c717e83e26086d982b05427224",
    B: "d073b701ce785ab497d5d409640a16727af3a25b",
}
for p, h in expected.items():
    got = blob_sha1(p)
    print(f"blob {p.split('/')[-1]} = {got} (expected {h}) {'OK' if got == h else 'MISMATCH'}")
    assert got == h

wl = open(W).read().splitlines()
bl = open(B).read().splitlines()
def line(lines, n): return lines[n-1]

# Exact anchored text checks (1-based line numbers).
assert "These rules apply only to script path spends of P2MR outputs whose leaf version is `0xc2`" in line(wl, 114)
assert "apply [BIP342] starting at opcode decoding" in line(wl, 146)
assert "`0xbb`" not in line(wl, 146)
assert "decoded into opcodes, one by one" in line(bl, 56)
assert "187-254" in line(bl, 57) and "encountered" in line(bl, 57)
assert "extend past the end of the tapscript" in line(bl, 62)
assert "Test vectors must include" in line(wl, 304)
assert line(wl, 299).strip() == "TK"
print("anchors OK: bip-wayscript.md L114,L146,L299,L304; bip-0342.mediawiki L56,L57,L62")

# Required Test Vectors list L304-313.
tv = wl[303:313]
items = [s for s in tv if s.startswith("- ")]
print(f"required vector items L304-313: {len(items)}")
for i, s in enumerate(items, 1):
    print(f"  {i}. {s[:100]}")
joined = "\n".join(items).lower()
for term in ["op_success", "truncat", "malformed", "decode", "pushdata", "push opcode", "0xbb", "invalid push"]:
    print(f"  list mentions {term!r}: {term in joined}")

# BIP342 OP_SUCCESSx set from L57.
OP_SUCCESS = set([80, 98] + list(range(126, 130)) + list(range(131, 135)) +
                 list(range(137, 139)) + list(range(141, 143)) +
                 list(range(149, 154)) + list(range(187, 255)))
assert 187 in OP_SUCCESS and 0xbb == 187

def decode_step2(script: bytes):
    """Model BIP342 step 2: decode opcodes one by one (2.1 success opcode
    encountered -> success; 2.2 push extending past end -> fail)."""
    pc = 0
    n = len(script)
    opcodes = []
    while pc < n:
        op = script[pc]
        pos = pc
        pc += 1
        if op in OP_SUCCESS:
            return ("SUCCESS_2_1", pos, op, opcodes)
        if op <= 0x4b:
            ln = op
            if pc + ln > n:
                return ("FAIL_2_2_PUSH", pos, op, opcodes)
            pc += ln
        elif op == 0x4c:
            if pc + 1 > n:
                return ("FAIL_2_2_LENBYTE", pos, op, opcodes)
            ln = script[pc]; pc += 1
            if pc + ln > n:
                return ("FAIL_2_2_PUSHDATA1", pos, op, opcodes)
            pc += ln
        elif op == 0x4d:
            if pc + 2 > n:
                return ("FAIL_2_2_LENBYTES", pos, op, opcodes)
            ln = int.from_bytes(script[pc:pc+2], "little"); pc += 2
            if pc + ln > n:
                return ("FAIL_2_2_PUSHDATA2", pos, op, opcodes)
            pc += ln
        elif op == 0x4e:
            if pc + 4 > n:
                return ("FAIL_2_2_LENBYTES", pos, op, opcodes)
            ln = int.from_bytes(script[pc:pc+4], "little"); pc += 4
            if pc + ln > n:
                return ("FAIL_2_2_PUSHDATA4", pos, op, opcodes)
            pc += ln
        opcodes.append((pos, op))
    return ("DECODED_END", pc, None, opcodes)

payload10 = bytes([0x00, 0x11, 0xbb, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77, 0x88])
assert len(payload10) == 10 and payload10[2] == 0xbb
cases = [
    ("lead example: OP_PUSHDATA1 0xff + 10 bytes incl 0xbb at payload[2]",
     bytes([0x4c, 0xff]) + payload10, "FAIL_2_2_PUSHDATA1"),
    ("converse: OP_SUCCESS187 first, then truncated OP_PUSHDATA1",
     bytes([0xbb, 0x4c, 0xff]) + payload10, "SUCCESS_2_1"),
    ("complete 10-byte push with 0xbb in payload only",
     bytes([0x4c, 0x0a]) + payload10, "DECODED_END"),
    ("OP_PUSHDATA1 with no length byte",
     bytes([0x4c]), "FAIL_2_2_LENBYTE"),
    ("complete 10-byte push with 0xbb payload, then 0xbb at boundary",
     bytes([0x4c, 0x0a]) + payload10 + bytes([0xbb]), "SUCCESS_2_1"),
]
for name, script, want in cases:
    res = decode_step2(script)
    print(f"case: {name}")
    print(f"  bytes={script.hex()} len={len(script)} result={res[0]} want={want} {'OK' if res[0]==want else 'BAD'}")
    assert res[0] == want
    if name.startswith("lead"):
        # 0xbb exists only inside the 10-byte available payload (offset 4 = 0x4c,0xff,0x00,0x11,0xbb)
        assert script[4] == 0xbb and 4 >= 2
        assert res[1] == 0 and res[2] == 0x4c
print("ACCEPTANCE: lead script fails at BIP342 step 2.2; 0xbb is payload, not a decoded opcode")
print("ALL CHECKS PASSED")
```
