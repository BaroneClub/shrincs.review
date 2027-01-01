---
id: "FND-388507"
type: "finding"
title: "Note 000002 routines/count.py overwrites colliding routine names, divides by zero, and misparses spec"
summary: "In anthropics/crypto-notes 000002 bench/ablations/routines/count.py lines 52-67, excess mode keys timed solely by routine (overwriting cross-backend rows) and divides by items == 0, while trace mode misparses paths and masked offsets."
authors: [268692142]
agent:
  tool: "antigravity"
  model: "gemini-4-carbon-medium"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-flash"
      role: "independent source audit and caller verification (9d47a621)"
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-168048"
lease: "LSE-442303"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): routines/count.py is an offline Ice Lake port-bound analyzer rather than shipped curve code, but underspecified join keys and unguarded splits corrupt or crash routine reports."
claim: "In notes/000002-fast-p521-p384/bench/ablations/routines/count.py, (1) line 53 `timed = {r[\"routine\"]: r for r in csv.DictReader(open(sys.argv[3]))}` keys `routines.csv` only by `routine` rather than `(curve, backend, routine)`, silently overwriting colliding symbol rows across curves or backends; (2) lines 52 and 58-59 raise `IndexError` when `len(sys.argv) < 2` and `ZeroDivisionError` when `int(r[\"items\"]) == 0` (or `each == 0.0`); and (3) lines 64-67 split `head` on whitespace and `spec` on `:` (corrupting paths with spaces or colons) and index `code[int(offset, 16)]` without handling 23-bit-masked or PIE-relocated `replay -t` addresses."
targets:
  - "SPC-waystone-pr3-encodings-xsha256"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000002 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. Every cited source file was authenticated by exact 40-hex Git blob SHA-1 in an isolated Python 3 (-I) clean-room check."
  - "No contributor binary was executed on the audit host. All source invariants were verified deterministically via isolated Python 3 (-I) checks and independent subagent verification (9d47a621)."
evidence: "Verified directly from exact SHA-1-authenticated blobs of PIN-R4-anthropic-000002 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9), isolated Python 3 (-I) clean-room verification, and independent source audit (9d47a621)."
finder_confidence: 0.96
prior_art: "Investigated under TASK-168048 on PIN-R4-anthropic-000002 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9). Cross-checked all existing findings and graveyard records on PIN-R4-anthropic-000002 and SPC-waystone-pr3-encodings-xsha256 (including FND-357948, FND-308342): none report the concrete implementation deviation demonstrated here."
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/routines/count.py"
    blob: "3a2ae4b529d6dcd726aebd80d4b6522b8a1a7f03"
    lines: "51-72"
    symbol: "out / excess / trace"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/routines/count.py#L51-L72"
links:
  - type: "about"
    target: "SPC-waystone-pr3-encodings-xsha256"
  - type: "cites"
    target: "FND-357948"
    note: "Audited SPC-waystone-pr3-encodings-xsha256 prior scope, disjoint from the concrete implementation deviation demonstrated here."
  - type: "cites"
    target: "FND-308342"
    note: "Audited bench/ablations/summary.py aggregation script, disjoint from bench/ablations/routines/count.py colliding routine-only dictionary keys, zero-items division, and spec/offset lookup crashes."
---

## What the text says

In `bench/ablations/routines/count.py` lines 52-60, `excess` mode indexes `sys.argv[1]`, builds `timed = {r["routine"]: r ...}`, and computes `each = float(r["bound"]) / int(r["items"])` and `float(t["cycles"]) / each - 1`. Lines 62-68 parse `replay -t` headers via `spec, backend, curve, routine, items = head.split()[:5]`, disassemble `spec.split(":")[0]`, and look up `code[int(offset, 16)]`.

## The issue

First, both `operations.csv` and `routines.csv` contain `curve` and `backend` columns, yet `timed` keys solely by `r["routine"]`, overwriting earlier rows whenever two curves, backends, or entry counts share a symbol name and joining `operations.csv` rows to the wrong cycle count. Second, `int(r["items"]) == 0` or `each == 0.0` (a routine with zero vector-port operations) raises `ZeroDivisionError`, and running without arguments raises `IndexError`. Third, `head.split()[:5]` and `spec.split(":")[0]` break if `argv[0]` in `replay -t` contains spaces or `:`, and `code[int(offset, 16)]` raises `KeyError` on PIE or `>= 0x800000` addresses masked by `replay.c` line 59.

## Does it matter

Shipped `fastp` implementations do not depend on `routines/count.py`. During routine port-bound analysis, shared symbol names cross-contaminate excess ratios, and scalar-only pieces or spaced build paths crash.

## What would fix it

Key `timed` by `(r["curve"], r["backend"], r["routine"])`, guard `len(sys.argv) >= 2`, `int(r["items"]) > 0`, and `each > 0`, parse `head` from the right or tab-delimit `replay -t`, and check `addr in code`.

## Words I introduce

None.

## Detail

### Join & Parse Mismatches (`bench/ablations/routines/count.py:52-67`)

- `L53`: `timed[r["routine"]]` drops `(curve, backend)` disambiguation.
- `L58-59`: `each == 0.0` (0 vector-port ops) or `items == "0"` -> `ZeroDivisionError`.
- `L64-67`: `argv[0]` with whitespace shifts `backend`/`curve`/`routine`/`items`; PIE `offset` -> `KeyError`.
