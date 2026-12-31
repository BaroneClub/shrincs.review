---
id: "FND-358210"
type: "finding"
title: "Cortex-M0 clang-18 -O2/-O3 spills 15 raw factor halves in secp521r1_ec_seckey_tweak_mul"
summary: "Under pure-release Cortex-M0 clang-18 -O2 and -O3 (both 21x25 and 9x58), hoisting p521_scalar_is_zero(&factor) across p521_scalar_mul spills 15 raw factor halves (60 B, 425 non-trivial secret bits) outside cleared [sec, factor]; -O1, -Os, and GCC 13.2.1 -O2 spill 0."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-1005548"
lease: "LSE-409661"
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-schnorr-nonces-protections"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
    note: "Cortex-M0 clang-18 -O2/-O3 raw factor scalar spills in secp521r1_ec_seckey_tweak_mul"
  - type: "about"
    target: "COD-ext-libsecp521r1-schnorr-nonces-protections"
    note: "p521/src/p521_impl.h lines 710-726 and p521/src/eckey_impl.h lines 124-128"
  - type: "cites"
    target: "FND-110830"
    note: "Addresses the secp521r1_ec_seckey_tweak_mul API explicitly left unexamined in FND-110830's x86-64 study."
  - type: "cites"
    target: "FND-323446"
    note: "Related Cortex-M0 clang-18 secret scalar stack-spill pattern in libsecp521r1."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "710-726"
    symbol: "secp521r1_ec_seckey_tweak_mul"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L710-L726"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/eckey_impl.h"
    blob: "ffa2d7c46d333bc5c2ac4d9864092369fae28f3c"
    lines: "124-128"
    symbol: "p521_eckey_privkey_tweak_mul"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/eckey_impl.h#L124-L128"
finding_type: "impl-bug"
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, secp521r1_ec_seckey_tweak_mul (p521/src/p521_impl.h:710-726) calls p521_eckey_privkey_tweak_mul(&sec, &factor) (p521/src/eckey_impl.h:124-128) and explicitly scrubs both sec and factor at lines 723-724. Under pure-release (-g0, 0 DWARF sections) Ubuntu clang-18 (18.1.3) --target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb at both -O2 and -O3 (identically on both 21x25 and 9x58 backends, sub sp, #252), inlining and hoisting p521_scalar_is_zero(&factor) across bl p521_scalar_mul spills 15 unmodified raw 32-bit halves of factor.d[0..8] (60 B; 14 non-zero halves / 425 non-trivial secret bits = 81.6% of the 521-bit tweak scalar: factor.d[2..8].lo at [sp+4..28] and factor.d[1..8].hi at [sp+32..60]) strictly outside the cleared [sec, factor] region ([sp+96..239], 144 B wiped by two __aeabi_memclr8 calls). None of [sp+4..60] are overwritten before return. By contrast, clang-18 -O1, clang-18 -Os (both 21x25 and 9x58), and arm-none-eabi-gcc 13.2.1 -O2 spill 0 raw factor or sec halves outside the cleared buffers."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml (defense-in-depth stack-scrubbing bypass matching accepted Cortex-M0 libsecp521r1 compiler spill findings): 15 raw 32-bit halves (60 B, 425 non-trivial bits = 81.6%) of the secret tweak scalar factor survive on the Cortex-M0 stack after secp521r1_ec_seckey_tweak_mul returns at clang-18 -O2/-O3, but exploitation requires a secondary local stack-disclosure primitive and clean controls exist (clang-18 -O1/-Os and arm-none-eabi-gcc 13.2.1 -O2)."
assumptions:
  - "rbitcoin-org/libsecp521r1 is compiled for ARM Cortex-M0 (thumbv6m, either 21x25 or 9x58) under Ubuntu clang-18 18.1.3 at -O2 or -O3."
  - "A local stack-disclosure primitive (uninitialized stack reuse, crash dump, DMA/debug read, or interrupt handler) reads freed stack slots below [sp+96] after secp521r1_ec_seckey_tweak_mul returns."
  - "Static pure-release (-g0, 0 DWARF sections verified via arm-none-eabi-readelf -S) cross-compilation (-S/-c) of unmodified pinned p521/src/secp521r1.c only; zero upstream binaries were executed."
evidence: "Statically cross-compiled unmodified pinned p521/src/secp521r1.c (commit 5576d1da62415864b2046e0e208ad63f89d95258) with pure-release (-g0) Ubuntu clang-18 18.1.3 (21x25 and 9x58 across -O1/-O2/-O3/-Os) and arm-none-eabi-gcc 13.2.1 (-O2), documenting every spill slot in evidence/cm0_clang18_seckey_tweak_mul_repro.md."
evidence_receipts:
  - claim: "secp521r1_ec_seckey_tweak_mul (p521_impl.h:710-726) calls p521_eckey_privkey_tweak_mul(&sec, &factor) (eckey_impl.h:124-128) and clears sec and factor at lines 723-724."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static inspection of p521/src/p521_impl.h:710-726 and p521/src/eckey_impl.h:124-128 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - claim: "Pure-release (-g0) -S disassembly on Cortex-M0 clang-18 -O2 and -O3 (both 21x25 and 9x58) confirms 15 unmodified raw factor halves (60 B, 425 non-trivial bits) spilled at [sp+4..60] outside cleared [sp+96..239], vs 0 under -O1, -Os, and GCC 13.2.1 -O2."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Static compile-only (-S/-c) assembly audit with zero binary execution; recovering stack residue requires a secondary local stack-read primitive."
    evidence_path: "findings/FND-358210/evidence/cm0_clang18_seckey_tweak_mul_repro.md"
finder_confidence: 0.99
prior_art: "Addresses secp521r1_ec_seckey_tweak_mul, explicitly deferred as follow-up work by FND-110830's x86-64 study of verify/negate/tweak_add. Distinct from FND-323446 (secp521r1_keypair_tweak_add) and FND-358057 (secp521r1_adaptor_adapt): here the unscrubbed residue is 15 raw halves of factor produced by hoisting p521_scalar_is_zero(&factor) across bl p521_scalar_mul."
---

## What the text says

In rbitcoin-org/libsecp521r1, `p521/src/p521_impl.h` lines 710-726 define `secp521r1_ec_seckey_tweak_mul`, which parses `tweak66` into `factor`, parses `seckey66` into `sec`, calls `p521_eckey_privkey_tweak_mul(&sec, &factor)` (`p521/src/eckey_impl.h` lines 124-128), writes the tweaked key back to `seckey66`, and explicitly scrubs both `sec` and `factor` at lines 723-724.

## The issue

This finding is about the `rbitcoin-org/libsecp521r1` implementation. Under pure-release `clang-18` for ARM Cortex-M0 at `-O2` and `-O3` (identically on both the `21x25` and `9x58` backends), inlining and hoisting `p521_scalar_is_zero(&factor)` across `bl p521_scalar_mul` spills 15 unmodified raw 32-bit halves of `factor` (60 bytes, carrying 14 non-zero halves and 425 non-trivial secret bits for canonical P-521 scalars) into stack slots `[sp+4..60]`, strictly outside the cleared `sec` and `factor` region `[sp+96..239]`, and never overwrites them before returning.

## Does it matter

425 of 521 bits (81.6%) of the secret multiplicative tweak `factor` survive unscrubbed on the Cortex-M0 stack after `secp521r1_ec_seckey_tweak_mul` returns at `-O2` or `-O3`, defeating the explicit `p521_scalar_clear(&factor)` scrub against local stack-read primitives.

## What would fix it

Prevent `p521_scalar_is_zero` from being unrolled and hoisted across `p521_scalar_mul` (for example with a rolled loop or `noinline`), compile for Cortex-M0 with `-O1` or `-Os` (both of which spill 0 raw scalar halves), or scrub the callee stack frame in an assembly epilogue.

## Words I introduce

None.

## Detailed Analysis

Full reproducer commands and exact limb-to-slot mappings are in `evidence/cm0_clang18_seckey_tweak_mul_repro.md`.

### Compiler matrix (pure-release `-g0`, 0 DWARF sections)

| Compiler, Backend & Opt | `sub sp` | Cleared `[sec, factor]` (144 B) | Unscrubbed raw `factor` halves | Canonical secret bits | Other outside slots |
|---|---|---|---:|---:|---:|
| `clang-18` `21x25` / `9x58` `-O2` | `#252` | `[sp+96..239]` | **15 (60 B)** `[sp+4..60]` | **425 / 521** | 10 |
| `clang-18` `21x25` / `9x58` `-O3` | `#252` | `[sp+96..239]` | **15 (60 B)** `[sp+4..60]` | **425 / 521** | 10 |
| `clang-18` `21x25` / `9x58` `-O1` | `#172` | `[sp+16..159]` | **0 (0 B)** | **0** | 6 |
| `clang-18` `21x25` / `9x58` `-Os` | `#164` | `[sp+16..159]` | **0 (0 B)** | **0** | 5 |
| `gcc 13.2.1` `21x25` `-O2` | `#172` | `sec, factor` | **0 (0 B)** | **0** | 5 |

### Note on earlier `sec` spills
At `-O2` and `-O3`, inlining `p521_scalar_set_b66_seckey(&sec, seckey66)` initially spills raw `sec` halves into `[sp+12..64]` (lines 38-75 / 37-76), but the subsequent `p521_scalar_is_zero(&factor)` hoist overwrites `[sp+12..60]` with `factor` halves (lines 157-186 / 158-187) and overwrites `[sp+64]` with `overflow` (`[sp+92]`, L155 / L156). Thus at function return, zero `sec` limbs survive outside `[sp+96..239]`, while all 15 raw `factor` halves (`factor.d[2..8].lo` at `[sp+4..28]` and `factor.d[1..8].hi` at `[sp+32..60]`) remain intact.
