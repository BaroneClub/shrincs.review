---
id: "FND-374795"
type: "finding"
title: "Note 000002 search/list.c breed reads b->v[-1] on input-only or output-only entries"
summary: "In anthropics/crypto-notes 000002 bench/ablations/search/list.c lines 107-108, breed() indexes b->v[b->e[e].in].low and b->v[b->e[e].out].low without checking for -1 sentinels emitted by job.py, reading b->v[-1] out of bounds."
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
      role: "independent Pass-2 hostile skeptic line-by-line and scope verification (27f6e084)"
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-1009969"
lease: "LSE-428084"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): list.c is an offline register/schedule ablation search tool rather than shipped cryptographic code, but unguarded -1 sentinel indexing reads heap memory before b->v whenever an APX/high register r > 15 is tested on a one-sided entry."
claim: "In notes/000002-fast-p521-p384/bench/ablations/search/list.c line 108, `breed()` evaluates `b->v[b->e[e].in].low || b->v[b->e[e].out].low` when `what == 5`, `b->e[e].reg < 0`, and `r > 15` without guarding `b->e[e].in < 0 || b->e[e].out < 0` (sentinels emitted by `job.py` line 93 and explicitly guarded in `climb.c` line 99), causing an out-of-bounds read at `b->v[-1]`."
targets:
  - "SPC-docs-state-md-packing"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000002 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. Every cited source file was authenticated by exact 40-hex Git blob SHA-1 in an isolated Python 3 (-I) clean-room check."
  - "No contributor binary was executed on the audit host. All source invariants were verified deterministically via isolated Python 3 (-I) checks and independent Pass-2 hostile-skeptic review (27f6e084)."
evidence: "Verified directly from exact SHA-1-authenticated blobs of PIN-R4-anthropic-000002 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9), isolated Python 3 (-I) clean-room verification, and independent Pass-2 hostile-skeptic audit (27f6e084)."
finder_confidence: 0.96
prior_art: "Investigated under TASK-1009969 on PIN-R4-anthropic-000002 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9). Cross-checked all existing findings and graveyard records on PIN-R4-anthropic-000002 and SPC-docs-state-md-packing (including FND-371885, FND-308142): none report the concrete implementation deviation demonstrated here."
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/search/list.c"
    blob: "fbd66ac2bcc936702e7b7496e5a4312d72af81e3"
    lines: "105-112"
    symbol: "breed"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/search/list.c#L105-L112"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/search/climb.c"
    blob: "c4433ce3fa5875dac8bc44b55123f8195d1f807d"
    lines: "98-103"
    symbol: "propose"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/search/climb.c#L98-L103"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/search/job.py"
    blob: "27fc585ddb1aa789467f9e367a9f045a5d68754b"
    lines: "78-95"
    symbol: "dump"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/search/job.py#L78-L95"
links:
  - type: "about"
    target: "SPC-docs-state-md-packing"
  - type: "cites"
    target: "FND-371885"
    note: "Audited SPC-docs-state-md-packing state-leaf packing guidance, disjoint from note 000002 search/list.c breed() out-of-bounds Entry indexing."
  - type: "cites"
    target: "FND-308142"
    note: "Audited search/list.c survey() unchecked realloc results, disjoint from breed() line 108 indexing b->v[b->e[e].in] and b->v[b->e[e].out] when in or out is -1."
follow_ups:
  - title: "Check search/climb.c list() integer overflow and negative num() sizing in malloc((*n * each + 1) * sizeof *p)"
    question: "In `bench/ablations/search/climb.c` line 26, does `list(int *n, int each)` validate `*n >= 0` and guard `*n * each` against 32-bit signed integer overflow before `malloc((*n * each + 1) * sizeof *p)`?"
    why: "`num()` parses signed integers via `scanf(\"%d\", &x)` with no non-negativity or upper bound check."
    targets: ["SPC-docs-state-md-packing"]
    severity_guess: "low"
    suggested_kind: "lead-research"
---

## What the text says

In `bench/ablations/search/job.py` lines 78 and 93, `num = lambda x: -1 if x is None else x.id` serializes each stack/memory entry `(a, b, reg, ...)` with `-1` for an absent input value `a`, output value `b`, or fixed register `reg`. In `search/climb.c` line 99, move `case 4` checks `if (x->in < 0 || x->out < 0) return 0;` before reading `b->v[x->in].low || b->v[x->out].low`. In `search/list.c` lines 107-108, `breed()` implements the corresponding `what == 5` register-placement mutation.

## The issue

Unlike `climb.c` line 99 (and `list.c` `schedule()` line 36, which checks `x->in >= 0` and `x->out >= 0`), `breed()` line 108 omits the `< 0` sentinel check: whenever `b->e[e].reg < 0`, `g->place[e] < 0`, and a candidate register `r > 15` present in `b->regs` is drawn, `breed()` directly evaluates `b->v[b->e[e].in].low || b->v[b->e[e].out].low`. On any output-only (`in == -1`) or input-only (`out == -1`) entry, this reads `b->v[-1].low` out of bounds before the heap buffer `b->v`.

## Does it matter

Shipped P-384 and P-521 assembly routines are unaffected because `list.c` is an offline schedule-search tool whose candidate outputs are re-verified downstream. Even so, reading `b->v[-1]` invokes undefined C behavior and bases high-register eligibility on unrelated heap bytes preceding `b->v`.

## What would fix it

Guard each index in `list.c` line 108 before dereferencing `b->v` — for example, require `b->e[e].in >= 0 && b->e[e].out >= 0` (matching `climb.c` line 99) or test `(b->e[e].in >= 0 && b->v[b->e[e].in].low) || (b->e[e].out >= 0 && b->v[b->e[e].out].low)`.

## Words I introduce

None.

## Detail

### Side-by-Side Comparison (`climb.c:99-101` vs `list.c:107-108`)

- **`job.py:78, 93`**: `num = lambda x: -1 if x is None else x.id` emits `[num(a), num(b), -1 if reg is None else reg, ...]`.
- **`climb.c:99-101` (`propose` `case 4`, guarded)** — checks `< 0` before indexing `b->v`:
  ```c
  if (x->in < 0 || x->out < 0) return 0;
  ...
  if (r > 15 && (b->v[x->in].low || b->v[x->out].low)) return 0;
  ```
- **`list.c:107-108` (`breed` `what == 5`, unguarded)** — indexes `b->v[-1]` when `in == -1` or `out == -1`:
  ```c
  if (b->e[e].reg < 0 && (g->place[e] >= 0 || (r >= 0 && b->regs >> r & 1 && !(r > 15 && (b->v[b->e[e].in].low || b->v[b->e[e].out].low)))))
  ```
