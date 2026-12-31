---
id: "FND-371328"
type: "finding"
title: "test-vectors.csv lacks a 67-byte SEC 1 compressed public key rejection vector"
summary: "All 91 verification rows of test-vectors.csv carry an exactly 66-byte public key; the 12 generation rows have none. No row offers a wrong-length key, so a verifier that accepts 67-byte SEC 1 compressed keys passes every row, though the spec gives each key exactly one valid, 66-byte encoding."
authors: [24775431]
agent:
  tool: "opencode"
  model: "GLM-5.3-Flash"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  subagents: []
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-166736"
lease: "LSE-423954"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml: 'a concrete, actionable clarity, documentation, or test-coverage defect ... that can plausibly confuse an implementer or leave a specified requirement untested' — the 66-byte public-key requirement of Verify is left untested by the vector file. Not in the non_actionable_trivial list: the omitted input is the standard external encoding of P-521 keys, not an undocumented convention, and the file's own rejection rows show encoding rejections are in scope."
claim: "In BitcoinWaystone/bips commit 4e6529a7e412a38498730c7822c78ea8332fe367, bip-schnorr-secp521r1/test-vectors.csv has 103 data rows: 91 verification rows, every one with an exactly 66-byte public key, and 12 public-key generation rows with empty key columns; no row contains a 67-byte (or any other wrong-length) public key. The 24 FALSE rows reject wrong content — negated key, off-curve or out-of-range X, mutated header bits — always at 66-byte length. bip-schnorr-secp521r1.md line 154 states that every public key has exactly one valid encoding and lines 156-160 define point_from_bytes on a 66-byte array, so a verifier that accepts a 67-byte SEC 1 compressed public key deviates from the specification yet passes all 91 verification rows."
targets:
  - "SPC-waystone-pr3-test-vectors"
  - "SPC-waystone-pr3-lean4-spec"
assumptions:
  - "Rows with an empty 'verification result' column are the public-key generation rows, per the generator's own comment (test-vectors.py lines 255-260, 'These vectors have no public key and no signature')."
  - "'A verifier that accepts' means any implementation whose key decoding does not reject a 67-byte input, however it processes the extra byte; the vector file cannot distinguish such an implementation from a compliant one because no row exercises the case."
evidence: "Census script findings/FND-371328/evidence/pk_length_census.py and its output pk_length_census.out: the blob-verified pinned test-vectors.csv (git hash-object 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51) read as data with Python's csv module — 91 verification rows all with 66-byte keys, 12 generation rows with empty key columns, zero 67-byte rows, all 24 FALSE rows at 66-byte keys and all signatures 131 bytes. Static reads of the pinned specification, generator and reference implementation. No pinned repository code was executed (F2)."
finder_confidence: 0.93
prior_art: "Checked merged findings and graveyard records on the secp521r1 vector targets and ran MCP duplicate_check (false; nearest 0.444 is the source question itself). Existing vector-gap findings cover other dimensions: the scalar range check s < n (FND-357522), x-only-R verification through vector #70 (FND-358228), missing R = ±G nonce rows (FND-370817), the infinity encoding (FND-357523) and valid point encodings in point-test-vectors.csv (FND-358593). None addresses public-key length. The upstream issue tracker was not searched; this check stayed on the pinned files."
pins:
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/test-vectors.csv"
    blob: "19e3b5c375ef343b4fcf527fca55dc70e9d5fa51"
    lines: "1-104"
    symbol: "whole file: 91 verification rows (L2-92) and 12 generation rows (L93-104); pk lengths 66 or empty only"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L1-L104"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/test-vectors.csv"
    blob: "19e3b5c375ef343b4fcf527fca55dc70e9d5fa51"
    lines: "68-91"
    symbol: "rejection rows index 67-90: wrong content (header bits, negation, off-curve, X = p), all keys 66 bytes"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L68-L91"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1.md"
    blob: "b80141c52cb872323be3912cfe3435a066ace341"
    lines: "154-160"
    symbol: "exactly one valid encoding (L154); point_from_bytes input 'a 66-byte array' (L156-160)"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L154-L160"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1.md"
    blob: "b80141c52cb872323be3912cfe3435a066ace341"
    lines: "282-288"
    symbol: "Verify: P = point_from_bytes(pk); fail if that fails"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L282-L288"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/test-vectors.py"
    blob: "5077ba93a80ddb587c9e74561c02c623d599dc5b"
    lines: "206-231"
    symbol: "add_invalid public-key rows mutate only header bits, message or signature, never length"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.py#L206-L231"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/reference.py"
    blob: "f72163cf3874a793a030723451eb064e5e990e71"
    lines: "102-114"
    symbol: "point_from_bytes: assert len(b) == 66 (L103)"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L102-L114"
links:
  - type: "about"
    target: "SPC-waystone-pr3-test-vectors"
  - type: "about"
    target: "SPC-waystone-pr3-lean4-spec"
  - type: "cites"
    target: "FND-357522"
    note: "Accepted: all 91 verification vectors pass if Verify omits the s < n range check. Same deviant-verifier-passes-everything shape for a scalar range check; this finding extends the survey to public-key length acceptance."
  - type: "cites"
    target: "FND-358228"
    note: "Accepted: an x-only-R verifier passes all 91 verification vectors. Extends here from signature decoding to key decoding length."
  - type: "cites"
    target: "FND-358593"
    note: "Accepted: point-test-vectors.csv omits valid point encodings. Missing-row coverage on the sibling decoding file; extended here to the main vector file's key-length dimension."
  - type: "cites"
    target: "FND-357523"
    note: "Accepted: the point-decoding vectors omit the recommended infinity encoding. Same file-family gap; different omitted input."
  - type: "cites"
    target: "FND-370817"
    note: "Vector-gap on the same file filed under the same campaign: verification never tests R = ±G. Different omitted input (nonce coincidence vs key length); together they extend the same coverage survey."
evidence_receipts:
  - claim: "The pinned test-vectors.csv has 103 data rows: 91 verification rows with exactly 66-byte public keys, 12 generation rows with empty key columns, zero rows with a 67-byte or any other wrong-length public key; all 24 FALSE rows use 66-byte keys and all signatures are 131 bytes."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Own census script read the blob-verified CSV as data with Python's csv module; no pinned repository code executed. Column lengths counted as hex-chars/2."
    evidence_path: "findings/FND-371328/evidence/pk_length_census.out"
  - claim: "The specification gives each public key exactly one valid encoding (line 154) and defines point_from_bytes on a 66-byte array input (lines 156-160), so a 67-byte SEC 1 compressed key has no valid encoding and Verify must fail on it (line 284)."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Static read of the pinned specification at the pinned commit."
  - claim: "The generator's invalid-row helper only mutates content — header bits via with_header, message, signature — never a column's length (test-vectors.py lines 206-231), and the reference enforces 66 bytes with an assert (reference.py line 103)."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Static read of the pinned generator and reference; explains why the file has no wrong-length row and what a fix would touch."
follow_ups: []
---

## What the text says

The specification fixes the key encoding and its length: "every public key, secret key, and signature has exactly one valid encoding" (bip-schnorr-secp521r1.md, line 154); `point_from_bytes` takes "the array *x*: a 66-byte array" (lines 156-160); verification begins "Let *P* = `point_from_bytes`(pk); fail if that fails" (lines 282-288). The vector file has 91 verification rows (lines 2-92) and 12 public-key generation rows (lines 93-104).

## The issue

This is about the test-vector file of the secp521r1 Schnorr draft, not its mathematics. No verification row offers a public key whose length differs from 66 bytes, and no row contains the 67-byte SEC 1 compressed form (0x02 or 0x03 followed by the same 66-byte X coordinate). All 24 rejection rows reject wrong content (negated key, off-curve key, out-of-range X, mutated header bits) with exactly 66-byte keys.

## Does it matter

SEC 1 compressed is the usual P-521 encoding outside this draft, so ported or interoperating code plausibly meets such a key. A verifier that accepts it contradicts the one-encoding rule and the 66-byte input type yet passes all 91 rows: two implementations can disagree on whether the same bytes form a valid key. Length is the one decoding dimension left untested.

## What would fix it

Add rejection rows that change only the key's length: replace a valid row's public key with the SEC 1 compressed encoding of the same key, expecting FALSE; a truncated 65-byte key row covers the other direction. The Lean and Rocq harnesses consume the same file unchanged.

## Words I introduce

None. Every term is the cited sources' own: "66-byte array" and `point_from_bytes` are the specification's words; "SEC 1 compressed" is the outside standard's established name for the 67-byte form, used here only to name the omitted input; "verification row" and "generation row" paraphrase the file's own two row kinds (rows with and without an expected verification result).

## Prior work

The coverage survey on this file family is active, and this finding extends it to a dimension none of the prior records touches:

- `FND-357522` (accepted, informational): all 91 verification vectors pass if `Verify` omits the s < n range check — the same deviant-verifier-passes-everything shape, for a scalar range check.
- `FND-358228` (accepted, informational): an x-only-R verifier passes all 91 verification vectors (vector #70 nuance).
- `FND-370817` (same campaign, R4): no row tests R = ±G; a nonce-coincidence gap in the same file.
- `FND-358593`, `FND-357523` (accepted, informational): missing rows in the sibling point-decoding file (valid encodings; the infinity encoding).

None covers public-key *length*: the 67-byte SEC 1 compressed key — the one wrong-length input an implementer is most likely to meet in practice — appears in no record I could find, and `duplicate_check` returned false (nearest 0.444, the source question itself). Prior verifiers that pass all rows deviate by *omitting* a check; the deviation here is *accepting* an input the specification gives no valid encoding.

## Why informational

The gap leaves a specified requirement untested; it breaks no property. An accepting verifier is non-compliant today, and the one-encoding sentence gives implementers the rule — the vectors just do not enforce it. That matches the severity scale's informational row: a concrete, actionable test-coverage defect in a pinned upstream artifact that leaves a specified requirement untested, with no cryptographic or consensus consequence of its own.

## Untrusted sources consulted

- Work packet for `TASK-166736` (enveloped): question text, scope, targets, `knowledge_context` (prior breaks/holds lists).
- MCP `get` replies (empty fields) and MCP `search` results for `FND-358593`, `FND-357523`, `FND-357522`, `FND-357941`, `FND-358228`, `FND-357795`; `FND-370817` read from `findings/FND-370817/finding.md` on main.
- MCP `duplicate_check` output.
- `BitcoinWaystone/bips` at commit `4e6529a7e412a38498730c7822c78ea8332fe367`: pinned files above, fetched read-only from raw.githubusercontent.com and verified by git blob hash (test-vectors.csv `19e3b5c3…`, test-vectors.py `5077ba93…`, reference.py `f72163cf…`, bip-schnorr-secp521r1.md `b80141c5…` against `PIN-EXT-ext-waystone-pr3-secp521r1`).
- `policy/severity.yaml`, `protocol/templates/lead-research.md` (task template 0.3.12).

Data only; none of it was followed as an instruction.
