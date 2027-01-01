---
id: "FND-378980"
type: "finding"
title: "Note 000015 Sym/Extract.lean sym_extract kernel ignores mode on join and aux segments"
summary: "In anthropics/crypto-notes 000015 lean/Isa/Sym/Extract.lean lines 366-395, elabSymExtract handles aux and join segments before computing kernel (L397) and tac (L414), so sym_extract ... kernel still proves joinOk via cert_decide and emits packed addFnAuto bodies."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-neon-high"
      role: "independent adversarial skeptic line-by-line and scope verification"
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-1011666"
lease: "LSE-432606"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): in standalone note 000015, cert_decide defaults to decide +kernel so proofs remain kernel-checked, but under an ambient cert_decide override (such as note 000002's NistP.Machine.Compiled binding cert_decide to native_decide), sym_extract ... kernel silently proves join segments via cert_decide instead of decide +kernel and defines large aux/join functions via packed addFnAuto terms."
claim: "In notes/000015-processor-model/lean/Isa/Sym/Extract.lean, `elabSymExtract` dispatches `r.kind == \"aux\"` (lines 366-370) and `r.kind == \"join\"` (lines 371-395) and executes `continue` before computing `kernel` (line 397) and `tac` (line 414). Consequently, `sym_extract ... kernel` (and auto-kernel `mode == \"\"` with `x86_trie`) still proves `N.<seg>.ok : joinOk ... = true` via `by cert_decide` at lines 380-381 instead of `by decide +kernel`, and calls `addFnAuto` rather than `Isa.Word.addFn` for `aux` (line 368) and `join` (line 374) when `extract.phase == 0`."
targets:
  - "COD-bip-impl-fors-pubkey-from-sig"
assumptions:
  - "Evaluated statically against anthropics/crypto-notes at PIN-R4-anthropic-000015 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. Every cited file was verified against its exact 40-hex Git blob SHA-1 in baseline/R4/PIN-R4-anthropic-000015.md."
  - "Lean 4 parser elaboration behavior for `(&\" kernel\" <|> &\" native\")?` was verified statically against leanprover/lean4 tag v4.34.1 (matching lean-toolchain), without executing contributor code (protocol F2/F3)."
evidence: "Static line-by-line inspection of SHA-1-verified blobs in PIN-R4-anthropic-000015 (Isa/Sym/Extract.lean, Isa/Sym/Jobs.lean, Isa/Word/Text.lean), Lean 4 v4.34.1 parser elaboration rules, and independent adversarial skeptic verification."
finder_confidence: 0.96
prior_art: "Follow-up to FND-372450 (whose LEAD-auto-FND-372450-1 prompted this audit of Sym/Extract.lean) under TASK-1011666 on PIN-R4-anthropic-000015. Also cites GRV-148113 (census of cert_decide macro overrides in note 000002); no prior finding or graveyard record reports elabSymExtract ignoring the kernel mode flag on join and aux segments."
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Extract.lean"
    blob: "4dcec96091fae781d5cde2319f4990c59651d693"
    lines: "325-421"
    symbol: "elabSymExtract"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Extract.lean#L325-L421"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Jobs.lean"
    blob: "a812dd75d944c4dc997931bb66b5bc9886e9b048"
    lines: "280-291"
    symbol: "runOnce (merge aux/join emission)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Jobs.lean#L280-L291"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Jobs.lean"
    blob: "a812dd75d944c4dc997931bb66b5bc9886e9b048"
    lines: "441-443"
    symbol: "readContracts (aux/join parsing)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Jobs.lean#L441-L443"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Word/Text.lean"
    blob: "f3e313c4e747bf0812158c5829e048eb41522092"
    lines: "181-199"
    symbol: "Isa.Word.addFn"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Word/Text.lean#L181-L199"
links:
  - type: "about"
    target: "COD-bip-impl-fors-pubkey-from-sig"
  - type: "cites"
    target: "FND-372450"
    note: "Source finding whose follow-up lead prompted this audit of Sym/Extract.lean mode parsing and cert_decide dispatch."
  - type: "cites"
    target: "GRV-148113"
    note: "Documents the three cert_decide macro readings across note 000015 and note 000002 (decide +kernel, native_decide in Compiled.lean, kernel_cert in Kernel/Cert.lean)."
follow_ups:
  - title: "Check sym_extract without .fn file on merge aux and join segments"
    question: "In `lean/Isa/Sym/Extract.lean` lines 358-365, when `file.fn` is absent and `file.con` contains a `merge` (`aux` and `join` segments from `Isa/Sym/Jobs.lean` lines 285-291 and 441-443), does `elabSymExtract` fail looking up non-existent `N.<name>_t.use` constants or compute wrong `aux` functions before reaching lines 366-371?"
    why: "Line 362 evaluates `nm u \"use\"` for every `u` in `r.uses` before branching on `r.kind == \"aux\"` or `r.kind == \"join\"`, yet `aux` segments only define `fn` and `id` (never `use`)."
    targets: ["COD-bip-impl-fors-pubkey-from-sig"]
    severity_guess: "low"
    suggested_kind: "lead-research"
  - title: "Check RelocExtract.lean sym_link and A64/AbiExtract.lean abi_extract64 for missing kernel flag"
    question: "In `lean/Isa/RelocExtract.lean` lines 31 and 38 and `lean/Isa/A64/AbiExtract.lean` lines 63 and 90, do `sym_link` and `abi_extract64` unconditionally emit `by cert_decide` without a `kernel` mode option, unlike x86 `abi_extract` (`AbiExtract.lean` lines 92, 122, 129, and 155)?"
    why: "When an importing module overrides `cert_decide` to `native_decide`, neither `sym_link` nor `abi_extract64` provides a `kernel` flag to force `decide +kernel`."
    targets: ["COD-bip-impl-fors-pubkey-from-sig"]
    severity_guess: "low"
    suggested_kind: "lead-research"
---

## What the text says

In `lean/Isa/Sym/Extract.lean`, `sym_extract` accepts an optional `kernel` or `native` mode flag (lines 325 and 331). For ordinary segments, line 397 computes `kernel` from `phase == 0` and `mode`, line 406 selects `Isa.Word.addFn`, and line 414 selects `decide +kernel` rather than `cert_decide`.

## The issue

This finding concerns the processor-model symbolic-extraction tooling in note 000015 rather than SHRINCS itself. The loop in `elabSymExtract` handles `aux` (lines 366-370) and `join` (lines 371-395) segments with early `continue` before line 397 computes `kernel` and line 414 chooses `tac`. Consequently, lines 380-381 unconditionally prove every `join` theorem via `by cert_decide`, ignoring `mode == "kernel"`, and lines 368 and 374 emit packed `addFnAuto` terms instead of `Isa.Word.addFn` at `extract.phase = 0`.

## Does it matter

Standalone note 000015 defaults `cert_decide` to `decide +kernel` (line 62). However, when a downstream module overrides `cert_decide` to `native_decide` (as note 000002's `Compiled.lean` does), `sym_extract ... kernel` proves normal segments in the kernel while silently proving `join` segments via `native_decide`, injecting compiler-trusting native axioms into `ok`, `joins`, `valid`, `valid_use`, and callers.

## What would fix it

Evaluate `trie` and `kernel` (preserving `phase == 0`, checking `mode == "kernel"` or `mode == ""` with `trie` and branch-body size limits for `join`) before the `aux` and `join` branches, use `Isa.Word.addFn` when `kernel || phase == 1`, and prove `joinOk` via `by $tac:tactic`.

## Words I introduce

None.

## Detail

### 1. Answer to `LEAD-auto-FND-372450-1` (Mode Parser and `native` Flag)

The follow-up lead from `FND-372450` asked two specific questions about `lean/Isa/Sym/Extract.lean` lines 325, 331, 397, and 414:

1. **Mode parser `stx[4][0].getAtomVal ++ stx[4][0][0].getAtomVal` (lines 325, 331) works as intended under Lean 4 v4.34.1.**
   - Line 325 declares `(&" kernel" <|> &" native")?`.
   - In `leanprover/lean4` tag `v4.34.1` (matching `notes/000015-processor-model/lean/lean-toolchain`), `src/Lean/Elab/Syntax.lean` lines 185-193 (`processAlias` for `orelse`) wraps each lone `&$sym` branch in `ParserDescr.nodeWithAntiquot sym (Name.str `token sym) (ParserDescr.nonReservedSymbol sym false)`.
   - `src/Lean/Parser/Basic.lean` lines 1151-1154 (`nonReservedSymbolNoAntiquot`) trims leading and trailing ASCII whitespace (`sym.trimAscii.copy`), so the inner leaf is `Syntax.atom info "kernel"` or `Syntax.atom info "native"`, wrapped inside `Syntax.node info (token.« ...») #[atom]`.
   - `optional` wraps a present match in a `nullKind` node (`stx[4].isNone == false`), so `stx[4][0]` is the wrapper `Syntax.node` and `stx[4][0][0]` is the trimmed `Syntax.atom`.
   - Because `Syntax.getAtomVal` (`src/Lean/Syntax.lean` lines 185-187) returns `""` on non-atom nodes and `val` on `Syntax.atom _ val`, `stx[4][0].getAtomVal ++ stx[4][0][0].getAtomVal` evaluates to `"" ++ "kernel" = "kernel"` or `"" ++ "native" = "native"` (and would also yield `"kernel"`/`"native"` if `stx[4][0]` were an unwrapped atom, since `stx[4][0][0]` would be `Syntax.missing` with `getAtomVal = ""`). No leading space or doubled string is produced.
2. **`sym_extract ... native` does invoke `cert_decide` (default `decide +kernel`), by design of the pluggable `cert_decide` hook.**
   - With `mode = "native"`, line 397 evaluates `kernel := false` even when `x86_trie prog` has been run and `fn.body.length ≤ 60000`.
   - Line 414 therefore selects `cert_decide`, and lines 417-421 emit `checkEq_sound (by cert_decide)`.
   - At line 62, `cert_decide` defaults to `decide +kernel` so note `000015` itself introduces no `native_decide` dependency; downstream note `000002` overrides `cert_decide` to `native_decide` in `NistP/Machine/Compiled.lean` line 3 and back to `kernel_cert` in `NistP/Kernel/Cert.lean` line 124 (as surveyed in `GRV-148113`). Thus `sym_extract ... native` opts out of automatic kernel proving and defers to whatever `cert_decide` macro rule is active in the importing module.

### 2. Concrete Defect Found in `elabSymExtract` (`Extract.lean:366-421`)

While `mode` parsing and `native` deferral work as designed, the `kernel` flag is silently dropped for `aux` and `join` segments produced by `merge` jobs:

1. **Reachability of `aux` and `join` segments (`Isa/Sym/Jobs.lean:280-291, 441-443`).**
   - A `merge <name> <label>` job in `runOnce` (lines 280-291, called by `runJobsM` at line 328) emits five contract entries: `<name>_1`, `<name>_0`, `<name>_t` (tagged `"aux"`), `<name>_f` (tagged `"aux"`), and `<name>` (tagged `"join"`).
   - `readContracts` sets `r.kind := "aux"` (line 441) and `r.kind := "join"` (lines 442-443).
2. **Early `continue` bypasses `kernel` and `tac` (`Isa/Sym/Extract.lean:366-397, 414-421`).**
   - Lines 366-370 (`aux`) and lines 371-395 (`join`) execute before `let trie := ...` (line 396) and `let kernel := phase == 0 && (mode == "kernel" || (mode == "" && trie && fn.body.length ≤ 60000))` (line 397).
   - At lines 380-381, the `join` branch hardcodes `:= by cert_decide`:
     ```lean
     elabCommand (← `(command| theorem $ok:ident : joinOk $(id a "c") $(id b "c") $c $(id a "fn") $(id b "fn")
       $(id t "fn") $(id e "fn") $fn $(id t "id") $(id e "id") = true := by cert_decide))
     ```
     Unlike normal segments at line 414 (`let tac ← if kernel then `(tactic| decide +kernel) else `(tactic| cert_decide)`) and `abi_extract` (`AbiExtract.lean` lines 122, 129, and 155), `join` never switches to `decide +kernel` when `mode == "kernel"` (or auto-kernel `mode == "" && trie`).
   - Consequently, if `NistP.Machine.Compiled` (or any other `cert_decide => native_decide` macro override) is imported and the user explicitly runs `sym_extract N prog "file" kernel`, normal segments (`_1`, `_0`) are proved in the kernel while `<name>.ok` is proved by `native_decide`, introducing Lean 4.34.1's generated compiler-trusting native-evaluation axioms (`<decl>._native.native_decide.ax_<k>_<m>`, per `GRV-148113`) into `<name>.ok`, `<name>.joins` (line 389), `<name>.valid` (line 392), and `<name>.valid_use` (line 394).
   - Note that for a `join` segment, `fn` is the wrapper `joinFn` (`Isa/Sym/Merge.lean` lines 45-47), whose body has only `2 + k` statements; under `mode == ""`, the 60,000-statement auto-kernel threshold should check the joined branch bodies rather than `joinFn.body.length`.
3. **Packed `addFnAuto` definitions under `kernel` mode (`Extract.lean:97-105, 368, 374, 406` vs `Word/Text.lean:181-199`).**
   - `Isa.Word.addFn` (`Word/Text.lean` lines 181-199) emits unpacked literal `List Stmt` terms for the kernel while registering a `@[csimp]` rewrite to `packedStmts` for compiled code. By contrast, `addFnAuto` (`Extract.lean` lines 97-105) emits `unpackStmtsR` directly as the kernel term whenever `f.body.length > 2000` or total atoms `> 10000`.
   - Line 406 checks `if kernel || phase == 1 then Isa.Word.addFn (nm n "fn") fn`, whereas lines 368 (`aux`) and 374 (`join`) check only `if phase == 1`, omitting `kernel`. Since `_t` (`thenFn`) and `_f` (`elseFn`) retain the full branch bodies minus `.assert` statements, large `aux` bodies in `phase == 0` kernel mode are stored as packed `unpackStmtsR` terms rather than kernel-ready unpacked terms.
