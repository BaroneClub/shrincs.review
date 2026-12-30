---
id: "FND-357941"
type: "finding"
title: "test-vectors-to-rocq.py emits unvalidated Rocq hex_digit and unhex allowing non-hex and odd-length strings"
summary: "test-vectors-to-rocq.py L24-33 embeds unvalidated Rocq hex_digit/unhex and interpolates raw CSV strings at L54-55 without Python hex checks. Non-hex ASCII silently maps to negative/out-of-range Z values or colliding nibbles, and odd-length strings drop the final nibble."
authors: [132421579]
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-166750"
lease: "LSE-409554"
finding_type: "impl-bug"
claim: "In BitcoinWaystone/bips at commit 4e6529a7e412a38498730c7822c78ea8332fe367, bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py never validates CSV hex fields in Python (unlike reference.py's bytes.fromhex) and interpolates them verbatim into generated Rocq definitions via line 55. Its emitted Rocq helper hex_digit (lines 24-26) maps every ASCII code point outside '0'-'9', 'A'-'F', 'a'-'f' into out-of-range or colliding integers (for example, ' ' -> -16, '\r' -> -35, '/' -> -1, ':' -> 3 colliding with '3', '@' -> 9 colliding with '9', 'G' -> -16, 'z' -> 35), violating Secp521r1Schnorr.v lines 20-22's byte domain 0..255. Furthermore, unhex (lines 29-33) silently drops a trailing odd character ('0' -> [], '00a' -> [0]). On negative-expected vectors (such as #67 or invalid point vector #2), corrupting leading hex bytes to 'GG' or '  ' yields header -272, which fails the header range check and still passes Qed silently."
targets:
  - "SPC-waystone-pr3-test-vectors"
  - "SPC-waystone-pr3-rocq-spec-equiv"
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml: a concrete validation bug in the pinned Rocq test-vector generator script. All 103 rows of test-vectors.csv and all 13 rows of point-test-vectors.csv currently contain valid even-length hex, so no shipped vector is corrupted today, and the formal specification itself is unaffected."
assumptions:
  - "Evaluated at PIN-EXT-ext-waystone-pr3-secp521r1 (BitcoinWaystone/bips branch bips-secp521r1 commit 4e6529a7e412a38498730c7822c78ea8332fe367)."
  - "Static inspection and clean-room python3 -I simulation of Rocq Z arithmetic in hex_digit/unhex; Rocq 9 was not run (protocol F2)."
evidence: "Static inspection of test-vectors-to-rocq.py (blob 5b91ad92ab7d70f4cac26f214af90de07bf125da) lines 24-33 (hex_digit/unhex) and lines 54-55 (raw string interpolation), plus Secp521r1Schnorr.v (blob aaf2c527dfb18a65ebb5b352f79c331d08886204) lines 20-22 (byte arrays are lists of Z in 0..255). Clean-room python3 -I confirms hex_digit maps ' '->-16, CR->-35, '/'->-1, ':'->3, '@'->9, 'G'->-16, 'z'->35; unhex yields '  '->[-272], CR+'0'->[-560], '0'->[], '00a'->[0], 'zz'->[595], '::'->[51], '@@'->[153], 'GG'->[-272]. Verified all 103 test-vectors.csv rows and 13 point-test-vectors.csv rows have 0 bad hex cells today. Mutating invalid vector #67 sig prefix to 'GG' or invalid point #2 prefix to '  ' yields h=-272, failing header checks (24..31 / 8..11) and silently passing Verify=false / point_from_bytes=None."
finder_confidence: 0.99
prior_art: "Checked synced main, top 100 open PRs on shrincsnet/shrincs.review, and live MCP duplicate_check (duplicate: false, matches: 0). No existing record covers unvalidated hex_digit/unhex in test-vectors-to-rocq.py."
pins:
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py"
    blob: "5b91ad92ab7d70f4cac26f214af90de07bf125da"
    lines: "24-33"
    symbol: "hex_digit / unhex"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py#L24-L33"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py"
    blob: "5b91ad92ab7d70f4cac26f214af90de07bf125da"
    lines: "54-55"
    symbol: "unhex"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py#L54-L55"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v"
    blob: "aaf2c527dfb18a65ebb5b352f79c331d08886204"
    lines: "20-22"
    symbol: "byte array domain note"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v#L20-L22"
links:
  - type: "about"
    target: "SPC-waystone-pr3-test-vectors"
  - type: "about"
    target: "SPC-waystone-pr3-rocq-spec-equiv"
evidence_receipts:
  - claim: "Clean-room simulation of test-vectors-to-rocq.py hex_digit and unhex maps non-hex ASCII to out-of-range/colliding Z values, drops odd trailing characters, and lets corrupted negative vectors pass header rejection."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Clean-room stdlib Python simulation of Rocq Z arithmetic; Rocq 9 was not executed (protocol F2)."
follow_ups: []
---

## What the text says

`test-vectors-to-rocq.py` converts CSV test vectors into Rocq lemmas by emitting raw string literals into `unhex "..."` (lines 54-55), accompanied by a Rocq `hex_digit` function (lines 24-26) using two range cutoffs (`v <? 58` and `v <? 71`) and a recursive `unhex` function (lines 29-33) matching pairs of characters.

## The issue

Neither the Python generator nor the emitted Rocq parser validates that characters lie in `0-9`, `A-F`, or `a-f` or that string length is even. Any non-hex ASCII character silently produces an out-of-range integer (including negative integers below `0` and values above `255`) or collides with a valid hex digit, violating the `0..255` byte-array invariant stated in `Secp521r1Schnorr.v` lines 20-22. Odd-length strings silently drop their final character.

## Does it matter

All currently pinned CSV files (103 rows in `test-vectors.csv` and 13 rows in `point-test-vectors.csv`) contain only valid even-length hex, so shipped lemmas are unaffected. However, if a future CSV edit introduces whitespace, a carriage return, punctuation, or a stray nibble, `reference.py` raises `ValueError` via `bytes.fromhex`, whereas `test-vectors-to-rocq.py` silently emits corrupted `list Z` definitions. On negative test vectors (expecting `false` or `None`), corrupted headers still fail verification and pass `Qed`.

## What would fix it

Validate every CSV hex field in Python via `bytes.fromhex(data)` (which checks both hex alphabet and even length) before emitting Rocq output, and optionally emit explicit byte lists or fail on non-hex/odd input in Rocq.

## Words I introduce

None.

## Detailed write-up

### Exact `hex_digit` outputs (clean-room `python3 -I`)

| Character | ASCII code | `hex_digit(c)` | Note |
| --- | ---: | ---: | --- |
| `' '` (space) | 32 | `-16` | Below `0` |
| CR (carriage return) | 13 | `-35` | Below `0` |
| `'/'` | 47 | `-1` | Below `0` |
| `':'` | 58 | `3` | Collides with `'3'` |
| `'@'` | 64 | `9` | Collides with `'9'` |
| `'G'` | 71 | `-16` | Below `0` |
| `'z'` | 122 | `35` | Above `15` |

### Exact `unhex` outputs

- `unhex("  ")` = `[-272]`
- `unhex(CR + "0")` = `[-560]`
- `unhex("0")` = `[]` (odd nibble dropped)
- `unhex("00a")` = `[0]` (odd nibble dropped)
- `unhex("zz")` = `[595]` (exceeds `255`)
- `unhex("::")` = `[51]` (collides with `0x33`)
- `unhex("@@")` = `[153]` (collides with `0x99`)
- `unhex("GG")` = `[-272]`

### Negative-vector silent pass check

- Mutating invalid signature vector `#67` (`result=FALSE`) to start with `"GG"` gives header `h = -272` (outside `24..31`), so `Verify` returns `false` and `vector_67_Verify` still succeeds.
- Mutating invalid point vector `#2` (`x=''`) to start with `"  "` gives header `h = -272` (outside `8..11`), so `point_from_bytes` returns `None` and `point_vector_2` still succeeds.

### Pinned CSV audit

- `test-vectors.csv` (103 data rows, columns 1, 2, 4, 5, 6): `0` bad hex cells.
- `point-test-vectors.csv` (13 data rows, columns 1, 2, 3): `0` bad hex cells.
