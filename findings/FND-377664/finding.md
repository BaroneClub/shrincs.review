---
id: "FND-377664"
type: "finding"
title: "Note 000002 verification/roots.c named leaks asprintf buffers across race iterations"
summary: "In anthropics/crypto-notes 000002 bench/ablations/verification/roots.c lines 349-382 and race.h lines 16-50, named() allocates heap strings via asprintf that enter_form() and race() copy via snprintf and never free."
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
      role: "independent Pass-2 hostile skeptic line-by-line and scope verification (1536cefe)"
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-165518"
lease: "LSE-431213"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): roots.c is a short-lived verification ablation benchmark rather than library code, but forgetting every asprintf pointer when race() resets entered = 0 causes definite heap leaks under LeakSanitizer."
claim: "In notes/000002-fast-p521-p384/bench/ablations/verification/roots.c lines 349-382 and bench/ablations/verification/race.h lines 16-50, `named()` allocates heap strings via `asprintf(&s, ...)` at lines 367, 372, and 378 and stores them in `forms[]` via `enter_form()`, after which `race()` copies `f->name` into `turn_t` and resets `entered = 0` (line 49) without ever freeing any `named()` buffer."
targets:
  - "SPC-waystone-pr2-python-helpers"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000002 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. Every cited source file was authenticated by exact 40-hex Git blob SHA-1 in an isolated Python 3 (-I) clean-room check."
  - "No contributor binary was executed on the audit host. All source invariants were verified deterministically via isolated Python 3 (-I) checks and independent Pass-2 hostile-skeptic review (1536cefe)."
evidence: "Verified directly from exact SHA-1-authenticated blobs of PIN-R4-anthropic-000002 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9), isolated Python 3 (-I) clean-room verification, and independent Pass-2 hostile-skeptic audit (1536cefe)."
finder_confidence: 0.96
prior_art: "Investigated under TASK-165518 on PIN-R4-anthropic-000002 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9). Cross-checked all existing findings and graveyard records on PIN-R4-anthropic-000002 and SPC-waystone-pr2-python-helpers (including FND-357834, GRV-164820): none report the concrete implementation deviation demonstrated here."
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/verification/roots.c"
    blob: "37a07ea02a332e7f8316e9738c165cd803dd753f"
    lines: "349-383"
    symbol: "named / main"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/verification/roots.c#L349-L383"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/verification/race.h"
    blob: "1e3942b4484651fe3a69531b3a9bff5e2f6956ac"
    lines: "16-50"
    symbol: "enter_form / race"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/verification/race.h#L16-L50"
links:
  - type: "about"
    target: "SPC-waystone-pr2-python-helpers"
  - type: "cites"
    target: "FND-357834"
    note: "Audited SPC-waystone-pr2-python-helpers helper functions, disjoint from note 000002 bench/ablations/verification/roots.c named() asprintf heap leak."
  - type: "cites"
    target: "GRV-164820"
    note: "Audited verification per-key tables and y >= p rejection without checking roots.c lines 349-382 named() asprintf allocations leaked by race()."
---

## What the text says

In `bench/ablations/verification/roots.c` lines 349-353, `named()` formats benchmark labels into heap-allocated strings using `asprintf(&s, format, what, a, c)` and returns `s`. Inside `main()` lines 359-382, each `(bits, backend)` iteration passes `named(...)` strings as `name` and `base` to `enter_form()` (`race.h` lines 16-19) and then calls `race()` (`race.h` lines 34-50), which registers each `turn_t` and resets `entered = 0`.

## The issue

`turn()` (`bench/ablations/turns.h` lines 32-44) copies `f->name` into its fixed `char form[64]` array via `snprintf`, and `race()` uses `f->base` only in `strcmp(b->name, f->base)` at line 46 before setting `entered = 0` at line 49 and overwriting `forms[]` on the next iteration. Neither `roots.c` nor `race.h` ever calls `free()` on the pointers returned by `named()`, leaking every `asprintf` allocation.

## Does it matter

Production `fastp` callers do not link `roots.c`, and the total leaked memory over one benchmark invocation is a few kilobytes reclaimed at process exit. However, running the ablation suite under `-fsanitize=address` (LeakSanitizer) or `valgrind` reports definite heap leaks on every `roots` timing run.

## What would fix it

Track `named()` pointers in a small per-iteration array `char *allocs[64]` in `roots.c` (or copy `name` and `base` into fixed `char[64]` fields inside `struct form` in `race.h`) and `free()` them right after `race()` returns.

## Words I introduce

None.

## Detail

### Allocation Lifecycle Trace (`roots.c:349-382` -> `race.h:16-50` -> `turns.h:32-44`)

1. `roots.c:367`: `char *base = named("%s of %d", "decompress", count, 0);` (`asprintf` #1 per `count` in `{1,2,4,8,16}`).
2. `roots.c:372`: `named("%s in %d of %d", ...)` passed directly into `enter_form(...)` without saving the pointer.
3. `roots.c:378`: two `named("%s in %d", ...)` calls passed directly into `enter_form(...)` for `squaring`.
4. `race.h:37, 46, 49`: `turn()` copies `f->name` via `snprintf`, `strcmp` resolves `f->base`, and `entered = 0` drops all references without `free()`.
