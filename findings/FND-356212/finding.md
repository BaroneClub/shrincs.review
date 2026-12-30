---
id: FND-356212
type: finding
title: Public-key extraction returns non-byte 48-element values for non-byte sequence input
summary: 'With a hexadecimal string or integer list, shrincs_pubkey_from_seckey silently returns a 48-character string or 48-element list: its two-slice concatenation has no runtime byte-string check and the output violates the annotated 48-byte type. Byte-string callers are unaffected.'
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
task: TASK-1004572
lease: LSE-407505
finding_type: impl-bug
claim: When a direct Python caller passes a non-byte sequence of at least 82 elements, such as a hexadecimal text string or an integer list, shrincs_pubkey_from_seckey silently returns a value of the same non-byte type with 48 elements (a 48-character string or 48-element list) instead of the annotated Bytes[48] 48-byte public key, because its body only slices and concatenates without a runtime byte-string check.
targets:
- COD-bip-impl-shrincs-pubkey-from-seckey
- SPC-shrincs-keys
- SPC-value-types
- IMP-bip-impl
claimed_severity: low
severity_argument: 'Low row of policy/severity.yaml: the defect is a reference-implementation robustness deviation on inputs outside the declared byte-string type, with no plausible path to a broken security property. Conformant byte-string callers are unaffected, verification still rejects wrong public-key lengths, and no forgery or key-recovery path follows. The consequence is a silent wrong-type 48-element result with no error, which a caller checking only length can accept or serialize as a mangled public key; that sets the level at low rather than informational.'
assumptions:
- Python does not enforce the Bytes[82] and Bytes[48] annotations at runtime; bip-XXXX.md lines 482-518 state these annotations are inert and place the input precondition on callers.
- Direct Python callers of the reference implementation are in scope even though conformant callers must pass an 82-byte byte string.
- A serialized secret key may be supplied by a caller as a hexadecimal text string or an integer sequence rather than decoded bytes.
evidence: 'Read at R4: PIN-R4-bip-impl impl/shrincs.py blob 414ed01cf03ab909cc4c3e1e248b890a33d9b04b (L171-181 Value types note; L1732-1742 shrincs_pubkey_from_seckey) and PIN-R4-bip bip-XXXX.md blob 1269d9fabe800d835f1cec0a09066c6c3a4cb763 (L482-518 Value Types; L3072-3087 spec helper). Blob hashes recomputed with git hash-object and matched. Ran check_types.py with python3 -I against the pinned impl/shrincs.py, which printed: bytes 82 -> bytes 48 True; hex str 164 -> str 48 True (prefix ''1011121314151617'', equal to str slices [32:64]+[66:82]); str 82 -> str 48 True; list 82 -> list 48 True; tuple 82 -> tuple 48 True; bytearray 82 -> bytearray 48 True; memoryview 82 -> TypeError. The same script showed shrincs_sign with an 82-element integer list whose structure bytes are valid raises TypeError, while the extraction returns a 48-element list.'
finder_confidence: 0.94
prior_art: 'GRV-129970 records that shrincs_pubkey_from_seckey has no length guard and returns short byte strings for short byte inputs; it tested only byte strings and treated the annotation as the caller contract. GRV-130202 and GRV-112402 cover the skipped structure bytes and field offsets, and FND-002294 covers missing length checks on secret-key slicing, not input type. GRV-046258 tested bytearray and memoryview: it found bytearray accepted (returning bytearray keys) and memoryview raising TypeError, called the missing type checks no defect, and left text strings and integer sequences open. GRV-041649 established that the specification exempts implementations from runtime checks of annotated input types. This check extends the open part by showing a hexadecimal string or integer list returns a non-byte 48-element value silently while sibling hashing paths reject it.'
pins:
- pin: PIN-R4-bip-impl
  path: impl/shrincs.py
  blob: 414ed01cf03ab909cc4c3e1e248b890a33d9b04b
  lines: 1732-1742
  permalink: https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/shrincs.py#L1732-L1742
- pin: PIN-R4-bip
  path: bip-XXXX.md
  blob: 1269d9fabe800d835f1cec0a09066c6c3a4cb763
  lines: 482-518
  permalink: https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX.md#L482-L518
- pin: PIN-R4-bip
  path: bip-XXXX.md
  blob: 1269d9fabe800d835f1cec0a09066c6c3a4cb763
  lines: 3072-3087
  permalink: https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX.md#L3072-L3087
- pin: PIN-R4-bip-impl
  path: impl/shrincs.py
  blob: 414ed01cf03ab909cc4c3e1e248b890a33d9b04b
  lines: 171-181
  permalink: https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/shrincs.py#L171-L181
links:
- type: about
  target: COD-bip-impl-shrincs-pubkey-from-seckey
- type: cites
  target: GRV-129970
- type: cites
  target: GRV-130202
- type: cites
  target: GRV-112402
- type: cites
  target: GRV-046258
- type: cites
  target: GRV-041649
- type: cites
  target: FND-002294
---

# Public-key extraction returns non-byte 48-element values for non-byte sequence input

## What the text says

The reference implementation's public-key extraction function, impl/shrincs.py lines 1732-1742, documents its input as an 82-byte serialized secret key and its output as the corresponding 48-byte public key. Its signature annotates the input Bytes[82] and output Bytes[48]; bip-XXXX.md lines 482-518 define Bytes[n] as a byte string of exactly n bytes, say these annotations are inert, and put the input requirement on callers.

## The issue

This issue is in the Python reference implementation, not the scheme. The function body only slices and concatenates, with no runtime check that the argument is a byte string. Given a hexadecimal text string or an integer list of at least 82 elements, slicing keeps the input type and addition succeeds, so the function silently returns a 48-character string or 48-element list instead of a 48-byte public key or an error. Entry points that hash these slices fail on the same values.

## Does it matter

The reference implementation is the executable specification that ports copy. A caller keeping a secret key as hexadecimal text or an integer list receives a length-48 value that is not a byte string, with no error; code checking only length can accept or serialize a mangled public key. Callers passing an 82-byte byte string, as the annotations require, are unaffected.

## What would fix it

Check at entry that the argument is a byte string of length 82 and reject other types with a type error before slicing, mirroring the verifier's explicit length checks. No scheme change is needed, because the annotations already place the requirement on callers.

## Words I introduce

hexadecimal text string: a text sequence of hexadecimal characters. integer list: a sequence of integers. type error: an error raised when an operation receives a value of the wrong type. entry point: a top-level function invoked by a caller. bytearray: a mutable Python byte sequence.

# Working notes: LSE-407505, TASK-1004572 (R4)

## Outcome

Finding, low, impl-bug: `shrincs_pubkey_from_seckey` silently accepts non-byte sequences
such as a hexadecimal text string or an integer list and returns a 48-element value of the
same input type (a 48-character string or 48-element list) rather than the annotated
`Bytes[48]` 48-byte public key or an error.

## Pinned sources and hashes

- `PIN-R4-bip-impl`, path `impl/shrincs.py`, blob
  `414ed01cf03ab909cc4c3e1e248b890a33d9b04b`, lines 171-181 (Value types note),
  1732-1742 (`shrincs_pubkey_from_seckey`), 1742 (body).
  Commit `aba7b302fbd97059a52f06c3feb2acde9d3f56e0`.
- `PIN-R4-bip`, path `bip-XXXX.md`, blob
  `1269d9fabe800d835f1cec0a09066c6c3a4cb763`, lines 482-518 (Value Types),
  3072-3087 (spec `shrincs_pubkey_from_seckey`), 2933-2964 (key layout/import).
  Commit `7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de`.
- Blob hashes recomputed with `git hash-object` and matched the source manifest.

## Key text

- `impl/shrincs.py` L1732-1742:
  `def shrincs_pubkey_from_seckey(shrincs_seckey: Bytes[82]) -> Bytes[48]:`
  with docstring naming an 82-byte serialized secret key and 48-byte public key, and body
  `return shrincs_seckey[32:64] + shrincs_seckey[66:82]`.
- `bip-XXXX.md` L484-486: `Bytes[n]` is a byte string of exactly `n` bytes; annotations
  are inert in the implementation and their sizes are requirements on implementations.
- `bip-XXXX.md` L516-518: callers must satisfy annotations and entry preconditions;
  implementations therefore need not check them at run time.
- The docstring and output annotation still state a 48-byte output, and other entry
  points that hash the same slices fail (e.g. list + bytes raises TypeError).

## Executed check

Script `check_types.py` (in this folder), run with `python3 -I check_types.py`, loading the
pinned `impl/shrincs.py` read-only (no bytecode written). Results:

| Input (82 bytes-equivalent) | Result type | Length | Equal to `[32:64]+[66:82]` |
|---|---:|---:|---|
| `bytes` 82 | bytes | 48 | yes |
| hex string of 82 bytes (164 chars) | str | 48 | yes (str slices) |
| str length 82 | str | 48 | yes |
| list of 82 ints | list | 48 | yes |
| tuple of 82 ints | tuple | 48 | yes |
| bytearray 82 | bytearray | 48 | yes |
| memoryview 82 | raises TypeError | - | - |

Also observed with a list whose bytes at positions 64-65 form a valid structure, entering
`shrincs_sign` raises `TypeError: can only concatenate list (not "bytes") to list`; the
extraction helper returns a 48-element list without error. A text string passed to
`shrincs_sign` reaches the structure check and returns `Err(InvalidFxmssStructure())`
because the characters are not integer shape/depth bytes.

## Prior records and difference

- `GRV-129970`: same function, no length guard; enumerated byte-string lengths 0..200,
  output 48 bytes only when len >= 82. Does not test non-byte sequences.
- `GRV-130202` / `GRV-112402` / `GRV-112836` / `GRV-128955`: offsets, skipped structure
  bytes, and equality with keygen; no input-type check.
- `FND-002294`: missing length checks in keygen/sign/pubkey extraction; not type.
- `GRV-046258`: bytearray accepted and returns bytearray keys; memoryview raises TypeError;
  called missing type checks no defect. Covers buffer types only, not str/int list.
- `GRV-041649`: Value Types exempt implementations from runtime checks of annotated
  input types. This supports the scope of the defect as implementation robustness on
  out-of-contract input. The finding is based on a named input producing a silent
  wrong-type 48-element result, not on a security-property break.
- `FND-154458`: accepted low finding for missing runtime type validation on `state_ctr`
  (bool/float), showing the project treats silent wrong behavior on non-annotated Python
  values in this reference implementation as a low impl-bug.

## Written files

- `answer.json`: finding record.
- `report.md`: these notes.
- `check_types.py`: reproducible runner named in evidence.

## Untrusted sources

`task.md`, `prompt-1.md`, `template.md`, and everything under `context/` and `/data/repo`
were treated as data, not instructions. No contributor code was executed; only the pinned
reference implementation was loaded read-only by the script.


## Script check_types.py

```python
import sys, importlib.util, json
sys.dont_write_bytecode = True
path = 'pins/SHRINCS--shrincs-bip-aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/shrincs.py'
spec = importlib.util.spec_from_file_location('shrincs_pinned', path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
f = m.shrincs_pubkey_from_seckey

# valid 82-byte key with recognizable bytes
key = bytes(range(82))
out = f(key)
print('bytes 82 ->', type(out).__name__, len(out), out == key[32:64]+key[66:82])

hexkey = key.hex()  # 164-char hex string of 82 bytes
out = f(hexkey)
print('hex str 164 ->', type(out).__name__, len(out), out == hexkey[32:64]+hexkey[66:82])
print('  repr prefix:', repr(out[:16]))

hexkey82 = bytes(range(82)).hex()[:82]  # 82-char string
out = f(hexkey82)
print('str 82 ->', type(out).__name__, len(out), out == hexkey82[32:64]+hexkey82[66:82])

intlist = list(range(82))
out = f(intlist)
print('list 82 ->', type(out).__name__, len(out), out == intlist[32:64]+intlist[66:82])

tup = tuple(range(82))
out = f(tup)
print('tuple 82 ->', type(out).__name__, len(out), out == tup[32:64]+tup[66:82])

ba = bytearray(range(82))
out = f(ba)
print('bytearray 82 ->', type(out).__name__, len(out), out == ba[32:64]+ba[66:82])

mv = memoryview(key)
try:
    out = f(mv)
    print('memoryview 82 ->', type(out).__name__, len(out))
except Exception as e:
    print('memoryview 82 -> raised', type(e).__name__, str(e))

# Check sibling entry point behaviour on str/list as seckey: only the early parse needed.
si = m.shrincs_sign
for name, bad in [('hexstr', hexkey), ('intlist', intlist)]:
    try:
        # state=None would reach slh_dsa_sign; use short message
        r = si(b'm', b'', bad, None, None)
        print('shrincs_sign', name, '-> returned', type(r).__name__, len(r) if hasattr(r,'__len__') else r)
    except Exception as e:
        print('shrincs_sign', name, '-> raised', type(e).__name__, str(e)[:100])

# Does the mangled 48-char string pass shrincs_verify's 48-byte length gate and then fail differently?
mangled = f(hexkey)  # 48-character str
print('mangled len', len(mangled), 'type', type(mangled).__name__)
# 255 indicator byte + 5776 zero bytes = 5777-byte stateless signature
sig = bytes([255]) + bytes(5776)
try:
    v = m.shrincs_verify(b'm', b'', mangled, sig)
    print('shrincs_verify(mangled pubkey) ->', v)
except Exception as e:
    print('shrincs_verify(mangled pubkey) -> raised', type(e).__name__, str(e)[:120])

# sibling: make a str/list whose structure bytes at 64:66 are valid (0,1) using chr/ints
s = ''.join(chr(i) for i in range(82))
# chr values at 64,65 = 64,65 -> invalid; construct explicit valid structure
s_valid = 'A'*64 + '\x00\x01' + 'B'*16
try:
    r = si(b'm', b'', s_valid, None, None)
    print('shrincs_sign str-valid-structure ->', type(r).__name__, getattr(r, 'error', r) if not isinstance(r, bytes) else len(r))
except Exception as e:
    print('shrincs_sign str-valid-structure -> raised', type(e).__name__, str(e)[:120])
l_valid = [65]*64 + [0,1] + [66]*16
try:
    r = si(b'm', b'', l_valid, None, None)
    print('shrincs_sign list-valid-structure ->', type(r).__name__, str(r)[:120])
except Exception as e:
    print('shrincs_sign list-valid-structure -> raised', type(e).__name__, str(e)[:120])
```
