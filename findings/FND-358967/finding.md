---
id: FND-358967
type: finding
title: Rocq test-vector generator does not validate or escape CSV index and hex fields
summary: In test-vectors-to-rocq.py lines 54-55 and 62-95, CSV index and hex fields are inserted raw into Rocq identifiers and string literals. A hyphen or quote in the index or a quote in hex breaks syntax; a quote plus newline in hex emits an extra definition. Committed CSVs are well formed.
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
task: TASK-166752
lease: LSE-410588
finding_type: impl-bug
claim: In bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py (blob 5b91ad92ab7d70f4cac26f214af90de07bf125da) at commit 4e6529a7e412a38498730c7822c78ea8332fe367, lines 54-55, 62-95 and 112-125 insert the CSV index and hex fields into Rocq identifiers and string literals without validation or escaping, so a hyphen or quote in the index or a quote in a hex field produces invalid generated Rocq and a quote plus newline in a hex field emits an unintended Definition.
targets:
- SPC-waystone-pr3-test-vectors
- SPC-waystone-pr3-rocq-spec-equiv
claimed_severity: low
severity_argument: 'policy/severity.yaml low row: a deviation with no plausible path to a broken property and no security effect. A malformed CSV row (for example index 0-1, or a hex field containing a double quote) makes the converter emit Rocq text that the compiler rejects, or a quote plus newline makes it accept an extra Definition. The committed CSV files compile cleanly, and verification and the signature scheme are unaffected.'
assumptions:
- A malformed or hand-edited CSV row reaches test-vectors-to-rocq.py, as it does when regenerating TestVectors.v from the CSV files named by spec/rocq/Makefile lines 15-19.
- The committed test-vectors.csv and point-test-vectors.csv are well formed, so normal generation is unaffected.
- Coq 8.20.1 coqc was used for syntax checks because Rocq 9 is not installed here; only lexical and grammar treatment of string literals and identifiers is tested.
evidence: 'Pinned at PIN-EXT-ext-waystone-pr3-secp521r1, commit 4e6529a7e412a38498730c7822c78ea8332fe367. (1) bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py, blob 5b91ad92ab7d70f4cac26f214af90de07bf125da: lines 54-55 format Definition %s : list Z := unhex "%s". from raw name and data; lines 62-95 take index, sk, pk, aux, msg, sig and result from sig_rows and build the comment, Definition names (sk_/m_/aux_/pk_/sig_), Lemma names and batch index lists directly from index; lines 112-125 do the same with point_/point_vector_ for point_rows. (2) bip-schnorr-secp521r1/spec/rocq/Makefile, blob a000d30f268734976a7b18df0531d54786ef2bde, lines 15-19 regenerate TestVectors.v with python3 test-vectors-to-rocq.py ../../test-vectors.csv ../../point-test-vectors.csv and compile it. (3) bip-schnorr-secp521r1/test-vectors.csv, blob 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51, has 104 rows of 9 columns with indices 0..102 and uppercase hex; point-test-vectors.csv, blob 853f2742c462aac7bb69d3df2c5c1b12f9f0d480,
  has 14 rows of 5 columns; test-vectors.py, blob 5077ba93a80ddb587c9e74561c02c623d599dc5b, lines 284-291 and 365-374 write them with enumerate indices and bytes.hex().upper()/%0132X values. (4) reference.py, blob f72163cf3874a793a030723451eb064e5e990e71, lines 325-345 and 388-390 call bytes.fromhex on the same CSV columns, which rejects non-hex or odd-length input. Commands: python3 check_rocq_injection.py runs the pinned generator on crafted CSVs and checks the emitted Definition blocks with coqc 8.20.1. Valid row: coqc rc 0. Hex field BB"CC: Definition pk_0 : list Z := unhex "BB"CC". -> Lexer: Unterminated string. Index 0-1: Definition pk_0-1 : list Z := unhex "BB". -> def_body expected after ident_decl. Hex field with a double quote plus newline and a second Definition: emitted pk_0 and injected Definitions both compile (coqc rc 0). Duplicate index 0: pk_0 already exists. Raw newline or backslash in a hex field: compiles as a string literal. Running the pinned script on the committed
  CSVs produced 1818 lines with numeric indices only. Coq 8.20.1 was the only proof assistant available; the Makefile comment says Rocq 9 is required.'
finder_confidence: 0.94
prior_art: No record exists on SPC-waystone-pr3-test-vectors or SPC-waystone-pr3-rocq-spec-equiv (the context pack reports prior_findings 0 and null_results 0). FND-007608 reports a parallel defect in another repository's Rue test generator (unvalidated vector names and 0x hex literals); it is prior art for the pattern, not the same file or target. At this task's baseline the pinned file is bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py (blob 5b91ad92ab7d70f4cac26f214af90de07bf125da), whose lines 54-55, 62-95 and 112-125 interpolate CSV fields into generated Rocq. Open tasks listed in the duplicate check cover other issues in this file (odd-length unhex truncation, compute_fast, missing SecKeyGen, Makefile regeneration, batch ordering), not CSV index/hex validation or escaping.
pins:
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py
  blob: 5b91ad92ab7d70f4cac26f214af90de07bf125da
  lines: 54-55
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py#L54-L55
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py
  blob: 5b91ad92ab7d70f4cac26f214af90de07bf125da
  lines: 62-95
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py#L62-L95
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py
  blob: 5b91ad92ab7d70f4cac26f214af90de07bf125da
  lines: 112-125
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py#L112-L125
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/Makefile
  blob: a000d30f268734976a7b18df0531d54786ef2bde
  lines: 15-19
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/Makefile#L15-L19
links:
- type: about
  target: SPC-waystone-pr3-test-vectors
- type: cites
  target: FND-007608
- type: cites
  target: FND-357941
---

# Rocq test-vector generator does not validate or escape CSV index and hex fields

## What the text says

test-vectors-to-rocq.py, lines 54-55, formats each Rocq Definition by inserting a name and hex data field into a quoted string literal. Lines 62-95 and 112-125 build names such as sk_%s or point_%s from the CSV index and pass hex columns to unhex unchanged. spec/rocq/Makefile, lines 15-19, runs the script on the CSV files and compiles the generated TestVectors.v.

## The issue

This is a defect in the test-vector converter, not the signature scheme. The committed CSV files use decimal indices and hexadecimal fields, so the normal build is fine. On a malformed row, the converter emits invalid Rocq or unintended definitions: a hyphen or double quote in the index breaks the generated Definition name, and a double quote in a hex field leaves the string literal unterminated. A double quote followed by a newline in a hex field ends the Definition early and inserts another that the Rocq compiler accepts. A backslash or raw newline inside a hex field does not break parsing, but passes non-hex characters into unhex.

## Does it matter

A developer who edits or extends the CSV files and runs make can get an unexplained Rocq parse error, or silently get an extra Definition in TestVectors.v. The committed files and verification are unaffected; the scheme's security properties do not change.

## What would fix it

Validate each row before formatting: require the index to be decimal digits, reject duplicate indices, and require each hex field to match [0-9A-Fa-f]* before quoting. On a failed check, report the row and exit nonzero instead of writing the Definition.

## Words I introduce

None.

# LSE-410588 working notes

## Question

TASK-166752 asks whether `test-vectors-to-rocq.py` lines 54-55 and 63-95, by
formatting `'Definition sk_%s : list Z := unhex "%s".'` without validating the
CSV index/hex fields, break generated Rocq syntax or inject definitions on
malformed CSV input.

## Pinned material checked

Pin: `PIN-EXT-ext-waystone-pr3-secp521r1`, BitcoinWaystone/bips at
`4e6529a7e412a38498730c7822c78ea8332fe367` (baseline EXT).

| file | blob (git hash-object) | checked lines |
|---|---|---|
| `bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py` | `5b91ad92ab7d70f4cac26f214af90de07bf125da` | 1-131, especially 54-55, 62-95, 112-125 |
| `bip-schnorr-secp521r1/spec/rocq/Makefile` | `a000d30f268734976a7b18df0531d54786ef2bde` | 1-25 |
| `bip-schnorr-secp521r1/test-vectors.csv` | `19e3b5c375ef343b4fcf527fca55dc70e9d5fa51` | all 104 rows |
| `bip-schnorr-secp521r1/point-test-vectors.csv` | `853f2742c462aac7bb69d3df2c5c1b12f9f0d480` | all 14 rows |
| `bip-schnorr-secp521r1/test-vectors.py` | `5077ba93a80ddb587c9e74561c02c623d599dc5b` | 284-291, 365-374 |
| `bip-schnorr-secp521r1/reference.py` | `f72163cf3874a793a030723451eb064e5e990e71` | 307-414 |
| `bip-schnorr-secp521r1.md` | `b80141c52cb872323be3912cfe3435a066ace341` | 300-350 |
| `bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v` | `aaf2c527dfb18a65ebb5b352f79c331d08886204` | 1-62 |

`spec/rocq/.gitignore` ignores `/TestVectors.v`, so `make` regenerates it from
the two CSVs through the Python script. `spec/rocq/Makefile` lines 15-19:

```
TestVectors.v: test-vectors-to-rocq.py ../../test-vectors.csv ../../point-test-vectors.csv
	python3 $^ > $@
TestVectors.vo: TestVectors.v Fast.vo
	$(ROCQ) compile $<
```

The Makefile comment (line 3) says Rocq 9 is needed. Only Coq 8.20.1
(`/usr/bin/coqc`) is installed here; I used it for lexical/grammar checks of
generated lines. The constructs involved (identifier lexical class and
double-quoted string literal, where `""` gives a quote and backslash is
ordinary) are the same in Coq 8.20.1.

## What the script does

- Lines 54-55:
  `return 'Definition %s : list Z := unhex "%s".' % (name, data)`
  with no validation or escaping of either argument.
- Lines 62-95 (signature CSV): `index` is used in the comment at 63, in
  Definition names at 67-69, 79-84, and in Lemma names at 70, 74, 87, 89, 93,
  and indirectly in batch names at 101-109. `sk`, `pk`, `aux`, `msg`, `sig`
  are passed raw to `unhex`.
- Lines 112-125 (point CSV): same for `point_%s` and `point_vector_%s` with
  `index` and `encoded`.
- There is no validation of `index` as digits, no duplicate-index check, and
  no check that hex fields match `^[0-9A-Fa-f]*$`.
- The committed CSVs are well formed: indices are 0..102 / 0..12 and byte
  fields are uppercase hex. `test-vectors.py` produces them with `enumerate`
  and `.hex().upper()` / `"%0132X"`, so the normal build is unaffected.
- `reference.py` uses `bytes.fromhex` on the same CSV columns (lines 325-345,
  388-390), which rejects non-hex or odd-length input; the Rocq converter does
  not have an equivalent check.

## Reproduction

Script: `check_rocq_injection.py` (also referenced in
`reusable_parts`). It runs the pinned generator on crafted CSVs and feeds the
generated `Definition` paragraphs into `coqc` with a stub `unhex` (because the
full PREAMBLE's `From Stdlib` and the spec files require Rocq 9).

`python3 check_rocq_injection.py` output:

```
CASE valid
  valid: block_lines=5 coqc_rc=0 err=''
CASE quote_in_hex
  quote_in_hex: block_lines=5 coqc_rc=1 err='... Error: Syntax Error: Lexer: Unterminated string'
    'Definition pk_0 : list Z := unhex "BB"CC".'
CASE hyphen_in_index
  hyphen_in_index: block_lines=5 coqc_rc=1 err='... Error: Syntax error: [def_body] expected after [ident_decl] (in [gallina]).'
    'Definition pk_0-1 : list Z := unhex "BB".'
CASE newline_quote_inject_hex
  newline_quote_inject_hex: block_lines=6 coqc_rc=0 err=''
    'Definition pk_0 : list Z := unhex "AA".'
    'Definition injected : list Z := unhex "AA".'
CASE newline_in_hex
  newline_in_hex: block_lines=6 coqc_rc=0 err=''
    'Definition pk_0 : list Z := unhex "BB'
    'CC".'
CASE backslash_in_hex
  backslash_in_hex: block_lines=5 coqc_rc=0 err=''
    'Definition pk_0 : list Z := unhex "BB\CC".'
CASE duplicate_index
  duplicate_index: block_lines=10 coqc_rc=1 err='... Error: pk_0 already exists.'
```

Also ran the pinned generator on the committed CSV files:
`python3 test-vectors-to-rocq.py test-vectors.csv point-test-vectors.csv`
produced 1818 lines and exited 0, with only decimal indices and uppercase hex
in generated `unhex` literals.

## Calibration of the lead's premise

The lead says any quote, backslash, newline, or hyphen in the index or hex
column produces invalid Rocq or unintended definitions. The verified cases are
narrower:

- **Index**: hyphen or quote breaks the identifier; a newline breaks the
  item; duplicate numeric indices collide with `already exists`. Non-numeric
  but identifier-safe text (e.g. `abc`) can still generate valid Rocq names.
- **Hex field**: a double quote breaks the string literal, and a quote plus a
  newline can terminate the Definition and inject another (accepts cleanly).
  A raw newline or backslash inside the string literal **does not break Rocq
  parsing** (verified with Coq 8.20.1); it does pass non-hex characters into
  `unhex`, producing unintended numeric values. A hyphen inside the string is
  also just parsed as a string character.
- So the core lack of validation/escaping is real and demonstrated for the
  specified injection/syntax consequence, but the "backslash/newline in hex"
  part of the lead's *why it matters* is overstated.

## Outcome choice

Finding, `low` severity (`impl-bug`).

Reasoning: a missing check in shipped code that produces invalid generated
source or an extra Definition on an input one can name is a code defect, not a
test-coverage gap. The committed CSVs are well formed, so there is no security
or consensus consequence; the low severity row covers a deviation with no
plausible path to a broken property and edge-case non-interoperability with no
security effect.

Prior art: `FND-007608` (accepted) is a parallel defect in another
repository's Rue test generator, where unvalidated vector names and hex fields
are interpolated into generated test source. It is not the same file/target,
so not a duplicate, but it supports treating this class as a finding. At this
task's baseline the pinned file is
`bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py` (blob
`5b91ad92ab7d70f4cac26f214af90de07bf125da`), whose lines 54-55, 62-95 and
112-125 interpolate CSV fields into generated Rocq. No record exists on
`SPC-waystone-pr3-test-vectors` or `SPC-waystone-pr3-rocq-spec-equiv` (context
pack prior_findings 0, null_results 0). Open tasks in the duplicate-check
context cover other issues in this file (odd-length `unhex`, `compute_fast`,
missing SecKeyGen, Makefile regeneration, batch ordering), none on CSV
validation/escaping.

## Files

- `answer.json` — final structured answer
- `check_rocq_injection.py` — re-runnable check script
- `work/check_output.txt` — captured script output


## Script check_rocq_injection.py

```python
#!/usr/bin/env python3
"""Re-check test-vectors-to-rocq.py:54-55,63-95 CSV validation/injection.

Runs the pinned generator on crafted CSVs and checks the generated Definition
lines with coqc (Coq 8.20.1 here; syntax of string/identifier literals unchanged).
Usage: python3 check_rocq_injection.py [test-vectors-to-rocq.py]
"""
import csv, os, subprocess, sys

PIN = sys.argv[1] if len(sys.argv) > 1 else (
    "pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367/"
    "bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py")
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "work_check")
os.makedirs(OUT, exist_ok=True)

HEADER = "index,secret key,public key,cXOF,aux_rand,message,signature,verification result,comment\n"
POINT = "index,encoded point,X,Y,comment\n"

def make_csv(name, body):
    d = os.path.join(OUT, name)
    os.makedirs(d, exist_ok=True)
    sig = os.path.join(d, "sig.csv")
    pt = os.path.join(d, "point.csv")
    with open(sig, "w", newline="") as f:
        f.write(HEADER + body)
    with open(pt, "w", newline="") as f:
        f.write(POINT)
    return sig, pt, d

def generated(pin, sig, pt):
    r = subprocess.run(["python3", pin, sig, pt], capture_output=True, text=True)
    assert r.returncode == 0, r.stderr
    return r.stdout

WRAP = """Require Import ZArith List String Ascii.
Import ListNotations.
Local Open Scope Z_scope.
Parameter unhex : string -> list Z.
"""

def coqc_defs(name, out, d):
    # Collect every generated definition paragraph (one per input row, plus any
    # injected Definition line inside it). Continuation lines of multiline
    # string literals remain part of their paragraph.
    paras = out.split("\n\n")
    block = []
    for para in paras:
        ls = para.splitlines()
        if any(ln.startswith("Definition pk_") for ln in ls):
            block.extend(ls)
    defs = [ln for ln in block if ln.strip()]
    fn = os.path.join(d, "wrap.v")
    with open(fn, "w") as f:
        f.write(WRAP + "\n".join(defs) + "\n")
    r = subprocess.run(["coqc", fn], capture_output=True, text=True)
    err = (r.stderr + r.stdout).strip().replace("\n", " | ")[:240]
    print(f"  {name}: block_lines={len(block)} coqc_rc={r.returncode} err={err!r}")
    for ln in block[:4]:
        print("    " + repr(ln))
    return r.returncode, block

cases = [
    # name, body after header
    ("valid", "0,AA,BB,xSHA256,AA,AA,AA,TRUE,\n"),
    ("quote_in_hex", '0,AA,"BB""CC",xSHA256,AA,AA,AA,TRUE,\n'),
    ("hyphen_in_index", "0-1,AA,BB,xSHA256,AA,AA,AA,TRUE,\n"),
    ("newline_quote_inject_hex",
     '0,AA,"AA"".\nDefinition injected : list Z := unhex ""AA",xSHA256,AA,AA,AA,TRUE,\n'),
    ("newline_in_hex", '0,AA,"BB\nCC",xSHA256,AA,AA,AA,TRUE,\n'),
    ("backslash_in_hex", '0,AA,"BB\\CC",xSHA256,AA,AA,AA,TRUE,\n'),
    ("duplicate_index", "0,AA,BB,xSHA256,AA,AA,AA,TRUE,\n0,AA,CC,xSHA256,AA,AA,AA,TRUE,\n"),
]

for name, body in cases:
    sig, pt, d = make_csv(name, body)
    out = generated(PIN, sig, pt)
    print("CASE", name)
    coqc_defs(name, out, d)
```

## Records on this target

Added by the operator's tooling on 2026-12-31: FND-357941 is an earlier record on this target. This record was written without it and is not compared with it here.
