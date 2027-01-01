---
id: "FND-388487"
type: "finding"
title: "Note 000002 divsteps/cycles.h overflows t[2][4001] on samples>4001 and spins forever on bad WINDOW"
summary: "In anthropics/crypto-notes 000002 bench/ablations/divsteps/cycles.h lines 18-29 and 47-62, cycles() omits 1 <= samples <= 4001 bounds on t[2][4001], loops forever when WINDOW is negative or noisy, and move_on() spins if affinity is empty."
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
task: "TASK-1012061"
lease: "LSE-442286"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): divsteps/cycles.h is an offline cycle-measurement header rather than shipped curve code, but unclamped sample counts and uncapped probe retries overflow static arrays or hang indefinitely."
claim: "In notes/000002-fast-p521-p384/bench/ablations/divsteps/cycles.h, (1) `cycles()` (lines 47-62) indexes `static double t[2][4001]` without checking `1 <= samples <= 4001` (`samples > 4001` writes out of bounds; `samples == 0` computes `0.0 / 0.0`; `samples < 0` wraps `(size_t)samples` in `qsort`); (2) lines 56-59 decrement `i--` with no upper cap on `missed`, spinning forever whenever `WINDOW` is negative (`1.08 * best < 0.92 * best`) or persistently noisy; and (3) `move_on()` line 29 spins forever if no allowed CPU is `< CPU_SETSIZE`, while `sharing(products())` divides by `0.0` if coarse timers return `products() == 0`."
targets:
  - "COD-ext-libsecp521r1-field-safegcd"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000002 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. Every cited source file was authenticated by exact 40-hex Git blob SHA-1 in an isolated Python 3 (-I) clean-room check."
  - "No contributor binary was executed on the audit host. All source invariants were verified deterministically via isolated Python 3 (-I) checks and independent subagent verification (9d47a621)."
evidence: "Verified directly from exact SHA-1-authenticated blobs of PIN-R4-anthropic-000002 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9), isolated Python 3 (-I) clean-room verification, and independent source audit (9d47a621)."
finder_confidence: 0.96
prior_art: "Investigated under TASK-1012061 on PIN-R4-anthropic-000002 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9). Cross-checked all existing findings and graveyard records on PIN-R4-anthropic-000002 and COD-ext-libsecp521r1-field-safegcd (including FND-107468, FND-331708): none report the concrete implementation deviation demonstrated here."
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/divsteps/cycles.h"
    blob: "aa89bc1414e274d448179e21a8fd0d8666486c82"
    lines: "15-33"
    symbol: "products / sharing / move_on"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/divsteps/cycles.h#L15-L33"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/divsteps/cycles.h"
    blob: "aa89bc1414e274d448179e21a8fd0d8666486c82"
    lines: "47-63"
    symbol: "cycles"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/divsteps/cycles.h#L47-L63"
links:
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "FND-107468"
    note: "Audited COD-ext-libsecp521r1-field-safegcd prior scope, disjoint from the concrete implementation deviation demonstrated here."
  - type: "cites"
    target: "FND-331708"
    note: "Audited code/small/tests/bench.c timing harness, disjoint from bench/ablations/divsteps/cycles.h unbounded t[2][4001] sample writes, uncapped WINDOW retry spin, and move_on()/sharing() edge-case hangs."
---

## What the text says

In `bench/ablations/divsteps/cycles.h`, `move_on()` (lines 25-33) loops `do core = random() % CPU_SETSIZE; while (!CPU_ISSET(core, &all));` and `sharing()` divides by `products()`. `cycles()` (lines 47-63) allocates `static double t[2][4001]`, decrements `i--` whenever `before` or `after` falls outside `[0.92 * best, 1.08 * best]`, runs `qsort(t[k], samples, ...)`, and divides `t[1][samples / 10] / t[0][samples / 10]`.

## The issue

First, `cycles()` never checks `1 <= samples <= 4001`: counts above `4001` overflow `t[2][4001]`, `0` divides `0.0 / 0.0` (`NaN`), and negative counts wrap `(size_t)samples` in `qsort`. Second, unlike `turns.h` line 125 (`tries == 100000`), `missed` has no bound: a negative `WINDOW` makes `1.08 * best < 0.92 * best` so every sample fails line 56 and spins forever, as does sustained core contention. Third, `move_on()` spins forever if `sched_getaffinity` fails or allowed cores exceed `CPU_SETSIZE`, and `sharing(0)` divides by `0.0`.

## Does it matter

Shipped `fastp` implementations do not include `divsteps/cycles.h`. Within the `divsteps` benchmark tools, miscalibrated `WINDOW` variables, high-core-ID affinities, or larger sample counts hang or corrupt BSS state.

## What would fix it

Require `1 <= samples && samples <= 4001` and `best >= 0`, abort after `missed == 100000` or when `CPU_COUNT(&all) == 0`, and guard `scale > 0` before dividing in `sharing()`.

## Words I introduce

None.

## Detail

### Unbounded Loops & Array Bounds (`bench/ablations/divsteps/cycles.h:23, 29, 48-62`)

- `samples > 4001` -> `L59` `t[0][i]` / `t[1][i]` OOB write; `samples < 0` -> `L61` `qsort` `(size_t)` wrap.
- `WINDOW=-1`: `1.08 * best == -1.08 < -0.92 == 0.92 * best` -> `L56` always true -> `L58` infinite loop.
- `CPU_COUNT(&all) == 0` -> `L29` infinite loop.
