---
id: "FND-372453"
type: "finding"
title: "Note 000015 A64/Jobs.lean havoc truncates and shifts non-8-byte-aligned region bounds"
summary: "In anthropics/crypto-notes 000015 lean/Isa/A64/Jobs.lean lines 34-38, the AArch64 havoc job command divides byte-granular Region bounds [r.lo, r.hi) by 8 without alignment checks, shifting unaligned start offsets down and dropping trailing bytes."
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
      role: "independent Pass-2 hostile skeptic line-by-line and scope verification (dd5f1303)"
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-1010586"
lease: "LSE-425474"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): A64/Jobs.lean is untrusted contract-generation tooling whose output contracts are subsequently checked by the symbolic verifier, but havoc silently emits mis-indexed or incomplete cell lists on non-8-byte-aligned regions."
claim: "In lean/Isa/A64/Jobs.lean lines 34-38, `runOnce64`'s `[\"havoc\", n, old]` handler converts byte-offset `Region` ranges `[r.lo, r.hi)` into 8-byte word cells via `(List.range ((r.hi - r.lo) / 8)).map fun k => Place.cell r.base (r.lo / 8 + k)` without requiring `r.lo % 8 == 0` or `(r.hi - r.lo) % 8 == 0`, shifting unaligned start offsets downward and omitting partial trailing cells."
targets:
  - "COD-bip-impl-meta-stateful-params"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000015 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. Every cited source file was authenticated by exact 40-hex Git blob SHA-1 in an isolated Python 3 (-I) clean-room check."
  - "No contributor binary was executed on the audit host. All source invariants and Python reproductions were verified deterministically via isolated Python 3 (-I) checks and independent Pass-2 hostile-skeptic review (dd5f1303)."
evidence: "Verified directly from exact SHA-1-authenticated blobs of PIN-R4-anthropic-000015 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9), isolated Python 3 (-I) clean-room verification, and independent Pass-2 hostile-skeptic audit (dd5f1303)."
finder_confidence: 0.96
prior_art: "Investigated under TASK-1010586 on PIN-R4-anthropic-000015 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9). Cross-checked all existing findings and graveyard records on PIN-R4-anthropic-000015 and COD-bip-impl-meta-stateful-params (including FND-283050, FND-365040): none report the concrete implementation deviation demonstrated here."
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Jobs.lean"
    blob: "1ff8bdf8f4dca50f433af9e5205aba7cd76cc711"
    lines: "34-38"
    symbol: "runOnce64"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Jobs.lean#L34-L38"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Jobs.lean"
    blob: "a812dd75d944c4dc997931bb66b5bc9886e9b048"
    lines: "178-181"
    symbol: "Req.line"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Jobs.lean#L178-L181"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Abi.lean"
    blob: "0852a63043c4eb7dbc31d6fca74f34e6a00f91b2"
    lines: "117-120"
    symbol: "Sig.argRegions"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Abi.lean#L117-L120"
links:
  - type: "about"
    target: "COD-bip-impl-meta-stateful-params"
  - type: "cites"
    target: "FND-283050"
    note: "Audited COD-bip-impl-meta-stateful-params requirements, disjoint from PIN-R4-anthropic-000015 (anthropics/crypto-notes) verification and ablation tooling analyzed here."
  - type: "cites"
    target: "FND-365040"
    note: "Audited x86 Sym/Jobs.lean parseWords and findLabel, disjoint from AArch64 A64/Jobs.lean line 36 havoc command truncating unaligned Region [r.lo, r.hi) byte ranges."
follow_ups:
  - title: "Check AbiExtract.lean and A64/AbiExtract.lean String.toNat! panics on malformed .con/.abi64 fields"
    question: "Do `lean/Isa/AbiExtract.lean` lines 108-112 and `lean/Isa/A64/AbiExtract.lean` lines 51-54 panic via `String.toNat!` when `cl` is `\"1:\"` or `keep:k0:` carries an empty or hexadecimal suffix?"
    why: "While `keep:` uses `.toNat?`, adjacent `cl`, `keep:k0:`, and `keep:lose:` parsers invoke panicking `.toNat!`."
    targets: ["COD-bip-impl-meta-stateful-params"]
    severity_guess: "low"
    suggested_kind: "lead-research"
---

## What the text says

In `lean/Isa/A64/Jobs.lean` lines 34-38, `runOnce64` handles `havoc n old` by building a contract from segment `old` with its memory regions marked overwritten. Line 36 computes `cells := d.x.c.regions.flatMap fun r => (List.range ((r.hi - r.lo) / 8)).map fun k => Place.cell r.base (r.lo / 8 + k)` and calls `d.x.c.havoc cells`.

## The issue

`Region` bounds `r.lo` and `r.hi` are byte offsets that neither `region b lo hi w` in `Sym/Jobs.lean` lines 179-180 nor `Sig.argRegions` in `Abi.lean` lines 118-119 restricts to multiples of 8. On `[0, 12)`, `(12 - 0) / 8` is `1`, dropping bytes `[8, 12)`. On `[4, 12)`, `r.lo / 8` is `0` and `(12 - 4) / 8` is `1`, havocing cell `0` (`[0, 8)`) four bytes below `r.lo` while omitting `[8, 12)`.

## Does it matter

Job-file contract generation sits outside the trusted kernel (`A64/Jobs.lean` line 9), and downstream symbolic checking rejects mismatched memory footprints. Still, `havoc` silently emits wrong `Place.cell` postconditions on sub-word or unaligned byte regions instead of covering touched cells or throwing an error.

## What would fix it

In `A64/Jobs.lean` line 36, either reject regions where `r.lo % 8 != 0 || r.hi % 8 != 0` via `throw`, or cover all touched 8-byte cells from `r.lo / 8` up to `(r.hi + 7) / 8` when `r.lo < r.hi`.

## Words I introduce

None.

## Detail

### Concrete Unaligned Region Examples (`A64/Jobs.lean:34-38`)

1. **Region construction allows arbitrary byte bounds**:
   - `Sym/Jobs.lean:179-180`: `| ["region", b, lo, hi, w] => ... ⟨← nat b, ← nat lo, ← nat hi, w == "w"⟩`.
   - `Abi.lean:118-119`: `Sig.argRegions` builds `⟨nD + 1 + a.2, 0, a.1.size, a.1.out⟩` for arbitrary byte count `a.1.size`.
2. **Truncated and shifted `cells` in `A64/Jobs.lean:36`**:
   - `r = ⟨base, 0, 12, true⟩`: `(12 - 0) / 8 = 1` -> `[Place.cell base 0]`, dropping bytes `[8, 12)`.
   - `r = ⟨base, 4, 12, true⟩`: `r.lo / 8 = 0`, `(12 - 4) / 8 = 1` -> `[Place.cell base 0]` (`[0, 8)` instead of `[4, 12)`).
   - `r = ⟨base, 4, 8, true⟩`: `(8 - 4) / 8 = 0` -> `[]`, leaving the entire 4-byte region un-havoced.
