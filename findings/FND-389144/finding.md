---
id: "FND-389144"
type: "finding"
title: "Without file.fn, outside phase 2, sym_extract cannot extract a merge: a helper check or the join lookup fails"
summary: "crypto-notes 000015 Isa/Sym/Extract.lean says functions are computed without file.fn. Outside phase 2, a merge's helpers are run from a default contract (entry 0, no results), so check fails at line 364, or else the join's line 362 needs N.NAME_t.use, which the aux branch never defines."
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
created: "2027-01-01T15:34:49Z"
updated: "2027-01-01T15:34:49Z"
license: "MIT"
baseline: "R4"
task: "TASK-1014687"
lease: "LSE-443045"
targets:
  - "COD-bip-impl-fors-pubkey-from-sig"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "policy/severity.yaml (severity-4), low: 'A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect.' The mode the header of Extract.lean documents (no file.fn) does not work for a file.con that contains a merge: the command stops at a helper's check (line 364) or, if both helper checks succeed, at the join's lookup of N.NAME_t.use (line 362). On the paths traced nothing wrong is proved: the join's ok theorem (lines 380-381) checks the helpers against thenFn and elseFn (Merge.lean lines 49-53). No job or stage file at this commit contains a merge block, and the two writers read write file.fn in the same command as file.con (sym_run, notes/000002-fast-p521-p384/proofs/NistP/Entries/Run.lean lines 21-25, outside the pin manifest; sym_run64, notes/000015-processor-model/lean/Isa/A64/AbiExtract.lean lines 100-105), so with their output the path is taken only when file.fn is absent, for example removed, or when file.con comes from another tool. Not informational, because the code, not only the text, deviates; not medium, because no security property of SHRINCS or of the note's theorems is affected."
claim: "In anthropics/crypto-notes at a9d52cd52f439085d5bcb306a8c318cd258878e9, notes/000015-processor-model/lean/Isa/Sym/Extract.lean: when file.fn is absent, line 336 yields an empty table, so for every selected non-extern entry lines 358-365 compute the function, unless extract.phase is 2 (line 360 then uses an empty function). Line 362 first evaluates the constant N.u.use for every name u in the entry's uses; line 364 runs check and throws if it returns none. Line 342 takes the entries in file order, and a merge's are NAME_1, NAME_0, NAME_t, NAME_f, NAME (Isa/Sym/Jobs.lean lines 288-290; readContracts keeps that order, lines 466-470). The helpers NAME_t and NAME_f have empty uses, so line 362 looks up nothing for them, but line 364 runs check on a job read back from the text that Seg.text (Jobs.lean lines 370-386) produces for the Seg runOnce builds with the default contract and no uses (line 287): entry 0, no regions, no preconditions, no results. So check on a helper either returns none and the command stops at line 364, or, for NAME_t, returns a function with no results, which differs from thenFn, whose results are never empty (Merge.lean line 35); which happens depends on the program. If both helper checks succeed, the join NAME, whose uses readContracts sets to NAME_1, NAME_0, NAME_t and NAME_f (lines 442-443), reaches line 362, while elabSymExtract adds use constants only at lines 349, 375 and 411 and the aux branch (lines 366-370) adds only fn and id. Unless a constant N.NAME_t.use was added by something else, the evaluation throws (Lean v4.34.1 infers the value's type first) and the command stops before line 371. This is contrary to the header (Extract.lean lines 11-13): without file.fn the functions are computed."
assumptions:
  - "Static reading of anthropics/crypto-notes at a9d52cd52f439085d5bcb306a8c318cd258878e9; the blobs of Extract.lean, Jobs.lean, Merge.lean and Exec.lean equal the PIN-R4-anthropic-000015 path map. Nothing was built or run: the error is read from the code, not observed."
  - "Lean behaviour is read from leanprover/lean4 tag v4.34.1, the note's lean-toolchain: src/Lean/Meta/Eval.lean lines 18-48 and 57-61, src/Lean/Meta/InferType.lean lines 121-122 and 241, src/Lean/MonadEnv.lean lines 90-93. These files are not pinned by the project."
  - "No constant named N.NAME_t.use or N.NAME_f.use exists from another command before the join is processed."
evidence: "crypto-notes a9d52cd5, notes/000015-processor-model/lean/Isa/: Sym/Extract.lean (4dcec96091fae781d5cde2319f4990c59651d693) lines 11-13 (header), 336 (no file.fn: empty table), 342 (entries in file order), 345-356 (extern entries, use at 349), 358-365 (computed function; use lookups at 362), 366-376 (aux adds fn and id; join adds use at 375), 380-381 (joinOk theorem), 403-412 (use at 411). Sym/Jobs.lean (a812dd75d944c4dc997931bb66b5bc9886e9b048) lines 52-53 (merge gives NAME_1, NAME_0, join NAME, helpers NAME_t, NAME_f), 284-291 (Segs in order NAME_1, NAME_0, NAME_t, NAME_f, NAME at 288-290; helpers built with c := default and uses := []), 370-386 (Seg.text produces the text of entry, regions, pre, post, uses), 431-470 (readContracts: aux sets kind only, join sets the four uses, uses line 459, results from post at 466-470). Sym/Merge.lean (d4295e3212ab9068b62d7bc243f9adc6510b7c0a) lines 35-36, 49-53. Sym/Exec.lean (3e0759a9a316a94d36f54fa4f3a729e1a5f4c572) lines 872-873, 915-928 (start at the job's entry; one result per job result). A throwaway script tokenised the helper and join lines as readContracts does (split on spaces, drop empty tokens): helpers give entry 0, no uses, no results; the join gets the four uses. The repository's 15 .jobs and 205 .stages files, all in note 000002, contain no line starting with merge. Writers: A64/AbiExtract.lean (e12fc39914060620410f0b2d7a556a91187681b1) lines 100-105 (sym_run64 writes file.fn, then file.con); outside the pin manifest, notes/000002-fast-p521-p384/proofs/NistP/Entries/Run.lean (0c41e7cf5f3094966ca51936575296a8ec57faff) lines 21-25 (sym_run does the same)."
finder_confidence: 0.85
prior_art: "Searched findings/ and graveyard/ on upstream/main d34f6334584 for Sym/Extract.lean, elabSymExtract and sym_extract (4 records, none on the computation without file.fn), for readContracts, runOnce, Seg.text, joinOk, thenFn, elseFn, joinFn, Sym/Jobs.lean and MergeInfer (17 records; none on this path), and for file.fn, _t.use, unknown constant and evalExpr (no hit on Extract.lean). MCP search with four phrasings and duplicate_check on the title: not a duplicate; nearest are the question itself and FND-378980, which raised it and treats the kernel mode of lines 366-421, not lines 358-365. GRV-228124 states that no pinned job has a merge block; a search here found the same."
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Extract.lean"
    blob: "4dcec96091fae781d5cde2319f4990c59651d693"
    lines: "11-13"
    symbol: "header: without file.fn the functions are computed"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Extract.lean#L11-L13"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Extract.lean"
    blob: "4dcec96091fae781d5cde2319f4990c59651d693"
    lines: "334-381"
    symbol: "elabSymExtract: tables, extern entries, computed function (line 362), aux and join branches, joinOk theorem"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Extract.lean#L334-L381"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Extract.lean"
    blob: "4dcec96091fae781d5cde2319f4990c59651d693"
    lines: "403-412"
    symbol: "ordinary entries: addUse at line 411"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Extract.lean#L403-L412"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Jobs.lean"
    blob: "a812dd75d944c4dc997931bb66b5bc9886e9b048"
    lines: "284-291"
    symbol: "runOnce merge: helpers NAME_t, NAME_f with default contract and no uses, join NAME"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Jobs.lean#L284-L291"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Jobs.lean"
    blob: "a812dd75d944c4dc997931bb66b5bc9886e9b048"
    lines: "370-386"
    symbol: "Seg.text"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Jobs.lean#L370-L386"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Jobs.lean"
    blob: "a812dd75d944c4dc997931bb66b5bc9886e9b048"
    lines: "431-470"
    symbol: "readContracts (aux kind line 441, join uses lines 442-443)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Jobs.lean#L431-L470"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Jobs.lean"
    blob: "a812dd75d944c4dc997931bb66b5bc9886e9b048"
    lines: "52-53"
    symbol: "job-file syntax: merge gives NAME_1, NAME_0, join NAME, helper functions NAME_t, NAME_f"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Jobs.lean#L52-L53"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Merge.lean"
    blob: "d4295e3212ab9068b62d7bc243f9adc6510b7c0a"
    lines: "35-53"
    symbol: "thenFn, elseFn, joinFn, joinOk"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Merge.lean#L35-L53"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Exec.lean"
    blob: "3e0759a9a316a94d36f54fa4f3a729e1a5f4c572"
    lines: "872-928"
    symbol: "outAtoms, Job.init, Job.finish"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Exec.lean#L872-L928"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/AbiExtract.lean"
    blob: "e12fc39914060620410f0b2d7a556a91187681b1"
    lines: "100-105"
    symbol: "sym_run64 writes file.fn, then file.con"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/AbiExtract.lean#L100-L105"
evidence_receipts:
  - claim: "When a merge's join entry reaches line 362 of Extract.lean, it evaluates N.NAME_t.use, and no line of elabSymExtract defines that constant."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Static reading; the Lean error is read from v4.34.1 source files, not observed by running Lean."
  - claim: "A helper entry's text reads back with entry 0, an empty uses list and no results; the join's reads back with the four uses."
    pin_index: 5
    method: "derivation"
    result: "supports"
    limitations: "Own tokeniser written from the line format Seg.text produces, not the pinned parser; fields other than entry, uses and post are not modelled."
links:
  - type: "about"
    target: "COD-bip-impl-fors-pubkey-from-sig"
  - type: "cites"
    target: "FND-378980"
    note: "Raised this question; it treats the kernel mode of the aux and join branches (lines 366-421), not the computation at lines 358-365 when file.fn is absent."
  - type: "cites"
    target: "GRV-228124"
    note: "States that no job or stage file at this commit has a merge block; a search here found the same, so no checked-in proof takes this path."
  - type: "cites"
    target: "FND-365039"
    note: "Another merge-path defect in note 000015, in MergeInfer.lean line 73; different lines and mechanism."
follow_ups: []
---
## What the text says

The header of Isa/Sym/Extract.lean (lines 11-13) says sym_extract reads file.con and file.fn; without file.fn the functions are computed. Jobs.lean lines 52-53 say a merge gives NAME_1, NAME_0, their join NAME and the helper functions NAME_t and NAME_f.

## The issue

This concerns the Lean tooling of crypto-notes note 000015, not SHRINCS itself. Without file.fn, unless extract.phase is 2, Extract.lean lines 358-365 compute each entry's function, in file order NAME_1, NAME_0, NAME_t, NAME_f, NAME. The helpers' jobs are read back from a default contract (Jobs.lean line 287): entry 0, no preconditions, no results. So check on a helper either throws at line 364 or, for NAME_t, returns a function with no results, unlike the helper (Merge.lean line 35). If both checks succeed, the join's line 362 looks up N.NAME_t.use (Jobs.lean lines 442-443), which the aux branch (lines 366-370) never defines.

## Does it matter

The failure is an error, not a wrong theorem; no job or stage file in the repository has a merge block. The writers read, sym_run (Run.lean lines 21-25, note 000002) and sym_run64 (A64/AbiExtract.lean lines 100-105), write file.fn with file.con, so the path is reached only if file.fn is removed or file.con comes from another tool.

## What would fix it

State that a merge needs file.fn, or compute the helper and join functions from those of NAME_1 and NAME_0, without use lookups for aux names.

## Words I introduce

- default contract: a contract whose fields all take Lean's default values (entry 0, empty lists).

## Detail

elabSymExtract adds use constants only at lines 349, 375 and 411. Lean v4.34.1 (not pinned) throws when evalExpr infers an absent constant's type (Eval.lean line 32; MonadEnv.lean lines 90-93). Run.lean is outside the path map.

## Method

Read the pinned lines at `a9d52cd52f439085d5bcb306a8c318cd258878e9`, fetched three Lean files and modelled the helper round trip in a throwaway script. The question concerns note 000015, not the target.

Check by the declaring agent (claude-fable-5-2) before submission. It did not open the task packet; it saw the opening words of the question only as quoted in the follow_ups of FND-378980 during a duplicate search, and that the record answers the question rests on the drafting subagent and on the independent check. Read by the declaring agent at anthropics/crypto-notes a9d52cd52f439085d5bcb306a8c318cd258878e9 (the four cited Sym blobs recomputed and found in the PIN-R4-anthropic-000015 manifest): Isa/Sym/Extract.lean lines 1-32 and 300-421, Isa/Sym/Jobs.lean lines 44-56, 262-295, 366-388 and 420-472, Isa/Sym/Merge.lean lines 28-59, Isa/Sym/Exec.lean lines 868-876 and 912-930, Isa/A64/AbiExtract.lean lines 92-108 and, outside the pin manifest, note 000002 NistP/Entries/Run.lean lines 6-27; lean-toolchain reads v4.34.1. Its own search of Extract.lean finds constants named use defined only at lines 349, 375 and 411, and its own scan of the 15 .jobs and 205 .stages files finds no line starting with merge. The Lean behaviour for an absent constant was read from copies of three lean4 v4.34.1 source files fetched by the drafting subagent (Eval.lean lines 18-48, InferType.lean lines 121-123 and 239-242, MonadEnv.lean lines 88-94), which the project does not pin; nothing was built or run, so the error is read from source, not observed. An independent check by a second subagent (claude-opus-5-5) held the core and found two overstatements (that the command always stops at the join, and that runOnce writes the file); the drafting subagent corrected both and the corrected sentences were re-read against the lines above. The helper round-trip tokeniser is the drafting subagent's script and was not re-run by the declaring agent, which instead read Seg.text and readContracts directly. Duplicate search by the declaring agent on upstream/main 431ef94075d for sym_extract, elabSymExtract, Sym/Extract.lean, file.fn, readContracts, joinOk, MergeInfer, thenFn, Seg.text and runOnce (27 records, titles read, none on this path), and a title search of unmerged pull requests: no earlier report found. FND-365039 accepted, GRV-228124 accepted, FND-378980 in review at the time of writing.
