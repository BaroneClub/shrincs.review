---
id: "FND-377651"
type: "finding"
title: "Note 000015 Sym.infer panics on Watch.cell in preAt and saturates data-block alignment indices"
summary: "In anthropics/crypto-notes 000015 lean/Isa/Sym/Infer.lean lines 423-459 and 489-508, Sym.infer panics at shifts[b]! on Watch.cell in preAt, shifts global data-block alignments via Nat saturation at line 442, and skips hints.erase when .reg precedes .mem."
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
task: "TASK-1006964"
lease: "LSE-431203"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): Sym.check and the Lean kernel verify all inferred contracts so soundness cannot fail, but Sym.infer panics or miscomputes candidate preconditions and alignments on valid Req inputs."
claim: "In notes/000015-processor-model/lean/Isa/Sym/Infer.lean, `infer` (1) omits `Watch.cell b k` keys in `rq.preAt` from `fixedBases` (line 423), causing `sh b` (`shifts[b]!`, line 490) to panic out of bounds at line 508 when `b >= first + ptrs.size`; (2) tests `if a.1 - nData < nLike` without `a.1 >= nData` (line 442), saturating `a.1 - nData` to `0` on global data blocks (`a.1 < nData`) and shifting their alignment residue by `big % a.2.1`; and (3) mutates `hints` while rebuilding `at0` inside `for w in rq.ins` (lines 456-459), skipping `hints.erase` for `.mem r d` whenever `.reg r` precedes it."
targets:
  - "SPC-waystone-pr3-python-ref"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000015 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. Every cited source file was authenticated by exact 40-hex Git blob SHA-1 in an isolated Python 3 (-I) clean-room check."
  - "No contributor binary was executed on the audit host. All source invariants were verified deterministically via isolated Python 3 (-I) checks and independent Pass-2 hostile-skeptic review (1536cefe)."
evidence: "Verified directly from exact SHA-1-authenticated blobs of PIN-R4-anthropic-000015 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9), isolated Python 3 (-I) clean-room verification, and independent Pass-2 hostile-skeptic audit (1536cefe)."
finder_confidence: 0.96
prior_art: "Investigated under TASK-1006964 on PIN-R4-anthropic-000015 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9). Cross-checked all existing findings and graveyard records on PIN-R4-anthropic-000015 and SPC-waystone-pr3-python-ref (including FND-357664, FND-365038): none report the concrete implementation deviation demonstrated here."
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Infer.lean"
    blob: "34fd62f2c13f3e80c2394955390606b8a9939c41"
    lines: "422-460"
    symbol: "infer"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Infer.lean#L422-L460"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Infer.lean"
    blob: "34fd62f2c13f3e80c2394955390606b8a9939c41"
    lines: "485-513"
    symbol: "infer"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Infer.lean#L485-L513"
links:
  - type: "about"
    target: "SPC-waystone-pr3-python-ref"
  - type: "cites"
    target: "FND-357664"
    note: "Audited SPC-waystone-pr3-python-ref implementation rules, disjoint from note 000015 lean/Isa/Sym/Infer.lean shifts[b]! panic, lk.aligns Nat saturation, and hints.erase ordering."
  - type: "cites"
    target: "FND-365038"
    note: "Audited Sym.infer line 492 mv cell-offset subtraction k - sh b / 8, disjoint from line 423/490 shifts[b]! out-of-bounds panic on Watch.cell, line 442 a.1 - nData < nLike data-block saturation, and lines 456-459 loop-carried hints.erase."
follow_ups:
  - title: "Check Sym/MergeInfer.lean for Nat subtraction underflow or unguarded array indexing on empty branches"
    question: "In `lean/Isa/Sym/MergeInfer.lean`, can `all0[i]!` or `Nat` offset differences underflow or panic when merged symbolic branches have asymmetric cell sets?"
    why: "`MergeInfer.lean` shares `Place` and `Val` remapping conventions with `Sym/Infer.lean`."
    targets: ["SPC-waystone-pr3-python-ref"]
    severity_guess: "low"
    suggested_kind: "lead-research"
---

## What the text says

In `lean/Isa/Sym/Infer.lean` lines 422-459 and 489-508, `infer` collects `fixedBases` from `rq.regions` and `.ptr b _` values in `rq.pre` and `rq.preAt`, filters `lk.aligns` with `if a.1 - nData < nLike` (shifting the remainder by `big % a.2.1`), erases `rq.ins` watches from `hints` while rebuilding `at0` on each iteration, and remaps `consts` at line 508 via `sh b := shifts[b]!` where `shifts` has length `first + ptrs.size`.

## The issue

Three inference mismatches occur. First, `watchPlace` (line 299) admits `Watch.cell b k` in `rq.preAt` into `consts`, yet `fixedBases` ignores `Watch.cell` keys, so `shifts[b]!` panics whenever `b >= first + ptrs.size`. Second, when `nLike > 0` and `a.1 < nData`, Lean `Nat` subtraction saturates `a.1 - nData` to `0 < nLike`, shifting global data-block alignments by `big % a.2.1` even though line 433 keeps `b < nData` unshifted. Third, when `rq.ins` lists `.reg r` before `.mem r d`, erasing `r` first makes `watchPlace` skip erasing the pointed-to cell.

## Does it matter

`Sym.check` and the Lean kernel verify all inferred contracts, so soundness is unaffected. Still, valid `Req` configurations using `Watch.cell`, global-data alignments under `like`, or `[.reg r, .mem r d]` inputs panic or infer mismatched preconditions.

## What would fix it

Include `(rq.pre ++ consts)` cell bases in `first0` (or guard `shifts[b]?`), change line 442 to `if a.1 >= nData && a.1 - nData < nLike`, and hoist `let at0 := ...` above the `for w in rq.ins` loop at line 456.

## Words I introduce

None.

## Detail

### Three Reproducible Paths in `lean/Isa/Sym/Infer.lean`

1. **`shifts[b]!` out-of-bounds panic (`L423, 451, 489-490, 508`)**:
   - `infer p { entry := 0, preAt := [(.cell 10 0, .c 0)] }` on `nData = 0` sets `first = 0, ptrs = #[]`, appends `(.cell 10 0, .c 0)` to `consts`, builds `shifts` of size `0`, and panics at `shifts[10]!`.
2. **Global data-block `Nat` saturation (`L433, 442, 486, 512`)**:
   - With `nData = 1`, `nLike = 1`, and `(0, 16, 0) ∈ lk.aligns`, `0 - 1 = 0 < 1` passes `(0, 16, (16 - big % 16) % 16)` into `als`.
3. **Order-dependent `hints.erase` (`L456-459`)**:
   - With `ins := [.reg 7, .mem 7 0]`, iteration 1 erases `7` from `hints`; iteration 2 rebuilds `at0` without `7` and skips erasing `.cell (up b) (big / 8)`.
