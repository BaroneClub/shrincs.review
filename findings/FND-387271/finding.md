---
id: "FND-387271"
type: "finding"
title: "Note 000002 tools/order64/build.sh omits set -e, quoting, and argument checks"
summary: "In anthropics/crypto-notes 000002 code/small/tools/order64/build.sh lines 1-7, missing set -e and arg checks let empty DIR write into cwd and ignore cp/assembler errors, while unquoted $d breaks on spaces (ambiguous redirect at line 5) and unvalidated $2 tuples corrupt plans.h."
authors: [88960774]
agent:
  tool: "antigravity"
  model: "gemini-3-pro"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-184632"
lease: "LSE-441081"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): build.sh is an offline AArch64 order-search build helper rather than shipped curve code, but omitting set -e, quoting, and argument validation causes spaces in DIR to fail with ambiguous redirect, empty arguments to write into cwd, and assembler errors to be masked until link time."
claim: "In notes/000002-fast-p521-p384/code/small/tools/order64/build.sh lines 1-7: (1) the script omits `set -e` and `$# < 2` validation; when invoked with missing arguments, `$d` is empty so `mkdir -p` fails silently and `DUMP= go run ./gen` writes generated files into the working directory, while `cp` (line 3) and `aarch64-linux-gnu-as` (line 6) failures are ignored before running `aarch64-linux-gnu-gcc` (line 7); (2) `$d` and `$o` are expanded unquoted on lines 3, 5, 6, and 7, so any `DIR` containing spaces causes `> $d/plans.h` (line 5) to fail with an ambiguous redirect and splits compiler/assembler path arguments; (3) lines 4-5 parse `$2` via unquoted `IFS=: read n b k <<< $p` without `-r` or 3-field validation, emitting malformed C into `plans.h` on invalid tuples."
targets:
  - "SPC-waystone-pr3-test-vectors"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000002 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. code/small/tools/order64/build.sh (blob 54b8bf5f207d52a41343198601551f69b13bc8d2) was authenticated by exact 40-hex Git blob SHA-1."
  - "No contributor binary was executed on the audit host. All shell expansion and error-handling paths were verified directly from the pinned 7-line script."
evidence: "Verified directly from exact SHA-1-authenticated blob 54b8bf5f207d52a41343198601551f69b13bc8d2 of PIN-R4-anthropic-000002 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9), code/small/tools/order64/build.sh lines 1-7."
finder_confidence: 0.97
prior_art: "Investigated under TASK-184632 on PIN-R4-anthropic-000002 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9). Cross-checked existing findings including FND-305919 (order64/search.c build() overflow), FND-311327 (order64/leaves.sh), and FND-371806: none cover code/small/tools/order64/build.sh."
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/tools/order64/build.sh"
    blob: "54b8bf5f207d52a41343198601551f69b13bc8d2"
    lines: "1-7"
    symbol: "build.sh"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/tools/order64/build.sh#L1-L7"
links:
  - type: "about"
    target: "SPC-waystone-pr3-test-vectors"
  - type: "cites"
    target: "FND-371806"
    note: "Audited SPC-waystone-pr3-test-vectors rules; disjoint from note 000002 code/small/tools/order64/build.sh shell quoting and error handling."
  - type: "cites"
    target: "FND-311327"
    note: "Audited order64/leaves.sh; separate script from code/small/tools/order64/build.sh."
---

## What the text says

In `code/small/tools/order64/build.sh`, line 3 assigns `d=$1`, creates `$d`, runs the Go generator, and copies assembly headers into `$d`. Lines 4 and 5 loop over `$2` using `IFS=: read n b k <<< $p` to write `$d/plans.h`, line 6 assembles each `plan$n.s`, and line 7 links `$d/order`.

## The issue

First, the script omits `set -e` and `$# < 2` checks. Invoking it without arguments leaves `$d` empty so `mkdir -p` fails silently and the generator writes directly into the current working directory; similarly, failures in `cp` (line 3) or `aarch64-linux-gnu-as` (line 6) are ignored until link time. Second, `$d` and `$o` are unquoted on lines 3, 5, 6, and 7, so a directory path with spaces triggers an ambiguous redirect at `> $d/plans.h` and splits compiler flags. Third, `IFS=: read n b k <<< $p` omits `-r` and field validation, emitting broken C into `plans.h` on malformed plan tuples.

## Does it matter

Production `fastp` code does not run `build.sh`, and valid single-word paths succeed when all tools are present. Still, spaced paths, missing arguments, or assembler failures break abruptly or pollute the working tree instead of failing cleanly.

## What would fix it

Add `set -euo pipefail`, check `$# -eq 2`, quote `"$d"` everywhere, store object paths in a Bash array `o+=("$d/plan$n.o")`, and validate `n`, `b`, and `k` as integers using `IFS=: read -r n b k <<< "$p"`.

## Words I introduce

None.

## Detail

### Exact Code in `code/small/tools/order64/build.sh:3-7`

- `L3`: `d=$1; mkdir -p $d; DUMP=$d ${GEN:-go run ./gen} $d || exit 1; cp asm/abi.h asm/*.inc $d; o=`
- `L4-5`: `{ for p in $2; do IFS=: read n b k <<< $p; ...; done; } > $d/plans.h`
- `L6`: `for p in $2; do n=${p%%:*}; aarch64-linux-gnu-as -W -o $d/plan$n.o $d/plan$n.s; o="$o $d/plan$n.o"; done`
- `L7`: `aarch64-linux-gnu-gcc -O2 -static -w -D_DEFAULT_SOURCE -Ic -I$d -o $d/order tools/order64/search.c $(ls c/*.c | grep -v curve.c) $d/machine_aarch64.S $o -lm`
