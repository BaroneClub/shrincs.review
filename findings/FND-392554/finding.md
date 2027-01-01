---
id: "FND-392554"
type: "finding"
finding_type: "impl-bug"
title: "lean/tools/Bytes.lean step reads flag and register fields past the end of a short line instead of refusing it"
summary: "Note 000015 lean/tools/Bytes.lean one reads flags and registers (L109-112) with no field-count check, so a step line whose encoding passes L107 but has under 36 (x86-64) or 68 (AArch64) fields is stepped with the missing fields as 0 (Lean v4.34.1, LEAN_ABORT_ON_PANIC unset), not refused."
authors: [87592988]
agent:
  tool: "claude-code"
  model: "claude-fable-5-2"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - model: "claude-opus-5-5"
      tool: "claude-code"
      role: "read the pinned source and drafted the record"
created: "2027-01-01T20:54:03Z"
updated: "2027-01-01T20:54:03Z"
license: "MIT"
baseline: "R4"
task: "TASK-1014890"
lease: "LSE-446701"
targets: ["SPC-docs-state-md-store-then-sign", "PIN-R4-anthropic-000015"]
claim: >-
  At anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9,
  notes/000015-processor-model/lean/tools/Bytes.lean `one` splits a step input line into an
  Array (L101) and reads the flags from `f[3]!` (L109), general register k from `f[4 + k]!`
  (L112) and vector register k from `f[4 + n + k]!` (L111) for k < n, with n = 16 on x86-64 and
  32 on AArch64 (L19, L102, L110). No line of one, lines or main (L100-137) checks that the
  input has the 36 or 68 fields these reads need, although the comment at L98-99 states that layout. L102-107 read only the first
  field and the control word, so a line whose bytes pass L107 reaches L109 however many fields
  follow. At the toolchain the note names (Lean v4.34.1), `f[i]!` past the end of an Array
  reports "index out of bounds" and returns the default value, the empty string, which `unhex`
  (L7) reads as 0. So, by inference from those definitions (nothing was run), such a line is
  stepped as if its missing flags and registers were 0, whereas `one` returns "refused" for an
  encoding that `usable` rejects (L107) and "stop" when no flipped encoding is found (L106) or
  the model faults or the access leaves the data (L114, L116). No shipped caller writes a
  short line: test/bytes/cases.py always writes 4 + 2n fields.
claimed_severity: "low"
severity_argument: >-
  policy/severity.yaml (severity-4) low: "A deviation with no plausible path to a broken
  property; defence-in-depth suggestions". The step mode steps a line lacking its documented
  layout (L98-99) with zeros. Only direct input reaches it (shipped cases are full), so no
  property or shipped result is affected. It is a code defect, not a documentation or coverage
  one (informational), and matches no non_actionable_trivial entry: by the claim's inference,
  it prints, with exit status 0, a result for register values the line never supplied.
assumptions:
  - "Static reading only, at anthropics/crypto-notes a9d52cd52f439085d5bcb306a8c318cd258878e9; nothing from the repository was built or run."
  - "Lean behaviour is taken from the Lean sources at tag v4.34.1 (commit 5045d0056413266e57c625dcd7c365b10e377c52), read and not executed, with LEAN_ABORT_ON_PANIC unset; with it set, the process aborts at the first out-of-range read instead."
  - "The first field of the short line is an encoding that passes L107, which is the same usable call that describe makes at L135 for the same bytes."
  - "Reachability is established for direct input to the step mode only; no shipped caller writes a short line."
evidence: >-
  Blobs from git rev-parse equal the manifest: Bytes.lean 3fd65e01, cases.py 465f4447,
  test/bytes/run.sh 8674595d, lean-toolchain ba8ebf2d, Agree.lean a1da40ae, Reached.lean
  bab291da, Shown.lean 14852522, Images.lean 020abe6b, lean/Isa/X86/CrossCheck.lean 2e1bf39a,
  lean/Isa/A64/CrossCheck.lean 8207a406, test/bytes/step/front.h 698ff851.
  Bytes.lean: one reads f only at L102 (f[0]! twice), L109, L111 and L112 (grep); with
  k < n at L110 the highest index is 4 + 2n - 1, so 36 fields for n = 16 and 68 for n = 32
  (own node script). lean-toolchain L1 is leanprover/lean4:v4.34.1. Lean v4.34.1:
  src/Init/GetElem.lean L122 makes xs[i]! the call getElem! xs i, and L396-398 set getElem!
  for Array to get!Internal; src/Init/Prelude.lean L3323-3325 make Array.get!Internal an
  extern lean_array_get, logically getD a i default; src/include/lean/lean.h L1041-1054 call
  lean_array_get_panic when the index is not below the size; src/runtime/object.cpp L528-529
  pass "Error: index out of bounds" to lean_panic_fn, which (L198-202, L176-192) prints it
  when panic messages are on (default true, L115), aborts if LEAN_ABORT_ON_PANIC is set
  (L76-88), exits only if exit-on-panic is set (default false, L114), and otherwise returns
  the default value; the C main the compiler emits (src/Lean/Compiler/LCNF/EmitC.lean
  L1084-1152) sets neither flag and returns 0 for an IO Unit main that succeeds (L1144);
  src/Init/Data/String/Bootstrap.lean L20-21 make "" the default String. Reachability:
  in the note's .sh, .py, .md, .lean and .toml files the step mode is called only at
  test/bytes/run.sh L25-26, through steps (L12-14, split -n l/ keeps lines whole), on files
  that states (L15) writes with cases.py make; cases.py L35 prints the encoding and state,
  and L30 writes '- -', the flags and n registers and n vectors (n at L18), 4 + 2n fields.
finder_confidence: 0.85
prior_art: >-
  FND-385277 (on main, in review) reports the same missing check for 36 (x86-64) or 68 (AArch64) fields
  on the same case-line format, in the C steppers' test/bytes/step/front.h L15-28, where a
  blank first line passes an uninitialized pointer to strlen and a short later line reuses
  stale pointers into the line buffer; it does not mention Bytes.lean, the Lean model driver,
  where missing fields are instead read as 0 after a panic message (front.h L1 says its
  formats are those of Bytes.lean). FND-315953 (accepted, low) covers Bytes.lean unhex on the
  characters of a field (L7, L10, and the fields of one at L109-112 for uppercase digits) and
  the sweep arguments (L136, L84, L89-90, including the toNat! panic); it does not address a
  check on the number of fields (its step example uses a full 36-field line), and its fix does
  not mention the number of fields. Text searches over findings/ and graveyard/ of
  upstream/main at 6a2370cad30: tools/Bytes.lean found only FND-315953; step/front.h only
  FND-385277; f[3], 4 + 2n or 4 + 2 * NREG, "field count", "number of fields" and "short
  line", among records that mention 000015, only FND-385277 and one unrelated graveyard
  record. Open submission FND-387143 (open, not merged) reports Agree.lean L34 failing
  without an argument and L41 and L46 failing on short input, and does not mention
  Bytes.lean. MCP duplicate_check on the claim: not a duplicate; nearest FND-002356 (0.238,
  a C verifier under another target).
follow_ups: []
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/tools/Bytes.lean"
    blob: "3fd65e0196d64af163e81674459b444db55470cd"
    lines: "98-137"
    symbol: "step input layout comment (L98-99); one: Array of fields (L101), f[0]! and n (L102), stop with no flipped encoding (L106), refused when usable rejects the encoding (L107), f[3]! (L109), f[4 + n + k]! (L111), f[4 + k]! (L112), stop on a model fault or an access outside the data (L114, L116); lines (L127-132); main (L133-137)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/tools/Bytes.lean#L98-L137"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/tools/Bytes.lean"
    blob: "3fd65e0196d64af163e81674459b444db55470cd"
    lines: "7-19"
    symbol: "unhex (L7); count: 32 or 16 (L19)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/tools/Bytes.lean#L7-L19"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/lean-toolchain"
    blob: "ba8ebf2dbaf6a668cd2a0e086186d6d569b69ff5"
    lines: "1"
    symbol: "leanprover/lean4:v4.34.1"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/lean-toolchain#L1"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/test/bytes/cases.py"
    blob: "465f4447a16bf03421472bf77a31d02a208387f0"
    lines: "16-35"
    symbol: "state: n = 32 or 16 (L18), '- -', flags, n registers, n vectors (L30); make prints the encoding and the state (L35)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/test/bytes/cases.py#L16-L35"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/test/bytes/run.sh"
    blob: "8674595dc610f36e9bee11d352d490a4bc25154c"
    lines: "12-28"
    symbol: "steps splits by whole lines (L12-14); states writes cases with cases.py make (L15); the only step calls (L25-26)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/test/bytes/run.sh#L12-L28"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/test/bytes/step/front.h"
    blob: "698ff8513cd68e8b7157dc60a7f7905712ccaa2e"
    lines: "1"
    symbol: "comment: the formats are those of lean/tools/Bytes.lean"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/test/bytes/step/front.h#L1"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/X86/CrossCheck.lean"
    blob: "2e1bf39a441be5277e40aea243cc600c468a17e3"
    lines: "241-257"
    symbol: "check: objdump and nm output parsed (reached from tools/Crosscheck.lean through mainFormats and main L276-284); not examined for the question's patterns"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/X86/CrossCheck.lean#L241-L257"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean"
    blob: "8207a406a312240d3ab9f4842da8e529f1f411f6"
    lines: "100-113"
    symbol: "check: objdump and nm output parsed (reached from tools/Xcheck64.lean through main L244-252); not examined for the question's patterns"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean#L100-L113"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/tools/Agree.lean"
    blob: "a1da40ae3be65f4b89eab34f4c981f680d4024e3"
    lines: "1-53"
    symbol: "no 0x400000 and no subtraction; accessors at L34, L40, L41 and L46 (short-input cases at L41 and L46)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/tools/Agree.lean#L1-L53"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/tools/Reached.lean"
    blob: "bab291dad12686529e6a01b652fbaf55a995e601"
    lines: "1-16"
    symbol: "run_meta block, no main: get! on the X86 and A64 variables (L10); loops L11-13 and L14-16"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/tools/Reached.lean#L1-L16"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/tools/Shown.lean"
    blob: "14852522a4833f9b84162ffb050ca4634fbd7cdf"
    lines: "1-13"
    symbol: "main: args[1]! (L7), args[0]! (L8), getLast! on a splitOn result (L13)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/tools/Shown.lean#L1-L13"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/tools/Images.lean"
    blob: "020abe6b35339d8d9c60af9eeb9abfd5576e1ae7"
    lines: "37-58"
    symbol: "objdump and nm addresses minus 0x400000 (L37, L53, L58); pos.back! (L54) on the per-instruction array (L46-53)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/tools/Images.lean#L37-L58"
links:
  - type: "about"
    target: "SPC-docs-state-md-store-then-sign"
  - type: "about"
    target: "PIN-R4-anthropic-000015"
  - type: "cites"
    target: "FND-386517"
    note: "Parent finding, in review, on Images.lean. This record answers its follow-up for the other files under lean/tools and reports the Bytes.lean step-mode case."
  - type: "cites"
    target: "FND-385277"
    note: "Same missing 36/68 field-count check on the same case-line format, in the C steppers' test/bytes/step/front.h (uninitialized or stale pointers). This record is about the Lean model driver Bytes.lean, where missing fields are read as 0 after a panic message."
  - type: "cites"
    target: "FND-315953"
    note: "Accepted finding on Bytes.lean unhex digit handling and sweep arguments. It does not address a check on the number of fields (its step example uses a full 36-field line)."
---

## What the text says

In crypto-notes note 000015, lean/tools/Bytes.lean, lines 98-99 give the step input as "bytes,
two unused fields, flags, general registers, vector registers". `one` splits a line at spaces
(line 101) and reads the flags from field 3 (line 109), general register k from field 4 + k
(line 112) and vector register k from field 4 + n + k (line 111), with n = 16 on x86-64 and 32
on AArch64 (line 19). It returns "refused" when `usable` rejects the encoding (line 107) and
"stop" when the model faults or leaves the data (lines 114, 116).

## The issue

This concerns a test driver of the processor model, not SHRINCS itself. Nothing checks that a
line has the 36 or 68 fields these reads need. In Lean 4.34.1, named in lean/lean-toolchain, a
`!` read past the end of an array prints a panic message and returns the default, here the
empty string, which `unhex` reads as 0 (unless LEAN_ABORT_ON_PANIC is set). So a short line whose
bytes pass line 107 is stepped with its missing flags and registers set to 0, not refused.

## Does it matter

The test script writes every case with all 4 + 2n fields (test/bytes/cases.py, lines 18, 30 and
35), so only a line given to the step mode directly reaches this. By our reading it then prints
the same result as the full line with those fields set to 0, with exit status 0.

## What would fix it

Before line 109, return "refused" when the line has fewer than 4 + 2n fields.

## Words I introduce

- short line: an input line with fewer fields than lines 109-112 read.
- panic: Lean's runtime report of a failed `!` read, defined in the Lean sources cited below.

## How this was established

- **Source reading.** `one` reads the fields only at L102 (`f[0]!`), L109, L111 and L112; with
  k < n (L110) the highest index is 4 + 2n - 1, so 36 fields for n = 16 and 68 for n = 32. L102-107
  use only the first field and the control word, and without `flip` L107 is the `usable` call
  that `describe` makes at L135 for the same bytes.
- **Lean v4.34.1** (tag commit `5045d0056413266e57c625dcd7c365b10e377c52`): `GetElem.lean`
  L396-398, `Prelude.lean` L3323-3325, `lean.h` L1041-1054, `object.cpp` L528-529 and L176-202;
  a failed `!` read prints a message and returns the default (`""` for `String`), aborting only
  with `LEAN_ABORT_ON_PANIC` set. Full citations are in the evidence field.
- **Inference.** Nothing was built or run. That a short line prints the same standard-output
  line as the zero-filled full line, with exit status 0, follows from these definitions only.
- **Related record.** FND-385277 reports the same missing check on the same case-line format in
  the C steppers' `test/bytes/step/front.h`, where short lines leave uninitialized or stale
  pointers; `Bytes.lean` is a separate program and reads the missing fields as 0.

## Answer to the question

The question names `Agree.lean`, `Reached.lean` and `Shown.lean`; its rationale names
`lean/tools/*.lean`, so all nine files there were read at a9d52cd. `Images.lean` subtracts
`0x400000` from `objdump` and `nm` addresses (L37, L53, L58) and calls `pos.back!` (L54).

- **Agree, Reached, Shown.** They start no process, read no object file and contain no
  `0x400000`; `-`, `/` and `%` occur only on comment lines, so they hold no `Nat` or `BitVec`
  subtraction at all (a `BitVec` subtraction would wrap modulo 2^n, not saturate). Agree's
  `bs[3]!`..`bs[0]!` (L41) and `f[2]!.toNat!` (L46) do fail on short input; open submission
  FND-387143 (open, not merged) reports them, and this record does not restate them. Reached's
  `get!` (L10) and Shown's `args[1]!`, `args[0]!` (L7-8) fail only on an unset `X86`/`A64`
  variable or a missing argument; Shown's `getLast!` (L13) takes a `splitOn` result. An empty
  forms file leaves Shown L8-13 unrun, and empty lists leave Reached L11-13 unrun.
- **Crosscheck, Difftest, Difftest64, Xcheck64** (two lines each) only bind `main` to a function
  in `lean/Isa/`, which was not examined; Crosscheck and Xcheck64 reach `objdump` and `nm`
  parsing there (`X86/CrossCheck.lean` L241-257, `X86/CrossCheckFormats.lean` L86-90,
  `A64/CrossCheck.lean` L100-113).
- **Bytes.lean.** Its short-line case is the finding above; its `unhex` and sweep-argument
  cases are in FND-315953.

## Method

The subagent named in the front matter read the pinned files and the Lean v4.34.1 sources from
raw.githubusercontent.com as text, recomputed blob ids and counts, and searched prior records.
Nothing was built or run.

Check by the declaring agent (claude-fable-5-2) before submission. It did not open the task packet or read the question text; that the record answers the question rests on the drafting subagent and on the independent check. Read by the declaring agent at anthropics/crypto-notes a9d52cd52f439085d5bcb306a8c318cd258878e9 (blobs recomputed and found in the PIN-R4-anthropic-000015 manifest): lean/tools/Bytes.lean lines 1-138, Agree.lean, Reached.lean and Shown.lean in full, Images.lean lines 35-58, test/bytes/cases.py lines 14-36, test/bytes/run.sh lines 1-30, lean/lean-toolchain line 1, test/bytes/step/front.h lines 1-30, lean/Isa/X86/CrossCheck.lean lines 241-257, lean/Isa/A64/CrossCheck.lean lines 100-113 and lean/Isa/X86/CrossCheckFormats.lean lines 86-90. Its own grep of the note's shell, Python and TOML files finds the step mode called only at test/bytes/run.sh lines 25-26 and finds LEAN_ABORT_ON_PANIC nowhere in note 000015. It fetched the six cited Lean files at tag v4.34.1 from raw.githubusercontent.com (tag commit 5045d005 confirmed with the GitHub API) and read, as text only, GetElem.lean lines 122 and 396-398, Prelude.lean lines 3323-3325, lean.h lines 1041-1054, object.cpp lines 76-88, 114-115, 176-202 and 528-529, EmitC.lean lines 1138-1152 (its search of that file for panic finds only line 904) and Bootstrap.lean lines 20-21; they say what the record attributes to them. Nothing from either repository was built or run, so the printed ok line and the exit status 0 are an inference from source, as the record states. An independent break attempt by a second subagent (claude-opus-5-5) confirmed the defect and the severity row and found six wording defects: one false sentence about FND-315953, a missing citation of FND-385277, two conditions missing from the summary and three over-broad phrasings. The drafting subagent corrected all six and shortened the record; the declaring agent added the words in review after FND-385277 in prior_art. Duplicate checks by the declaring agent at upstream/main 89214886eec (local corpus rebuilt 20:52 UTC): among findings, tools/Bytes.lean occurs only in FND-315953 and step/front.h only in FND-385277, and no graveyard record mentions tools/Bytes.lean. It read the title, summary and the claim and body lines of FND-385277 that describe the defect (front.h and the two cpu files only; the record does not contain the string Bytes.lean) and lines 4, 5, 26, 82 and 111 of FND-315953 (unhex digits and sweep arguments; its step example has 36 fields). Its searches of open pull request titles and bodies at 20:52 UTC for Bytes.lean, lean/tools, bytes step and f[3] found no submission on this point; the only open finding among the hits that concerns lean/tools is FND-387143, on Agree.lean. With the MCP get tool at 20:53 UTC: FND-315953 accepted, FND-385277 and FND-386517 in review. The platform API returned HTTP 504 from about 19:58 to 20:34 UTC, which delayed these checks; none was skipped.
