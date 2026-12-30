---
id: "FND-358057"
type: "finding"
title: "Cortex-M0 clang-18 -O2/-O3 spills 14-16 raw secret t halves in secp521r1_adaptor_adapt outside cleared z, t, s"
summary: "Under pure-release Cortex-M0 clang-18 (21x25), inlining p521_scalar_set_b66_seckey in secp521r1_adaptor_adapt spills 14 raw secret t halves (56 B, 425 bits) at -O2 and 16 halves (64 B, 489 bits) at -O3 outside cleared z, t, s, even on failure paths; -O1, -Os, and GCC 13.2.1 spill 0."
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
task: "TASK-1005540"
lease: "LSE-409536"
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-schnorr-nonces-protections"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
    note: "Cortex-M0 clang-18 -O2/-O3 raw secret scalar spills in secp521r1_adaptor_adapt"
  - type: "about"
    target: "COD-ext-libsecp521r1-schnorr-nonces-protections"
    note: "p521/src/modules/schnorrsig/main_impl.h lines 251-274 and p521/src/ctime_tests.c lines 245-246"
  - type: "cites"
    target: "FND-323446"
    note: "Related Cortex-M0 clang-18 secret scalar stack-spill pattern in libsecp521r1."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/schnorrsig/main_impl.h"
    blob: "1388b9f9aba2f0ae14d5b561a090cee6b1fba50e"
    lines: "251-274"
    symbol: "secp521r1_adaptor_adapt"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L251-L274"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "245-246"
    symbol: "run_ctime_tests (adaptor_secret66)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L245-L246"
finding_type: "impl-bug"
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, secp521r1_adaptor_adapt (p521/src/modules/schnorrsig/main_impl.h:251-274) parses secret adaptor_secret66 (marked secret in p521/src/ctime_tests.c:245-246) into local scalar t via p521_scalar_set_b66_seckey and clears z, t, and s at lines 270-272. Under pure-release (-g0, 0 DWARF sections) Ubuntu clang-18 (18.1.3) --target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb (default 21x25 backend), inlining p521_scalar_set_b66_seckey spills unmodified raw 32-bit halves of t.d[0..8] strictly outside the three __aeabi_memclr8 regions (s=[sp+96..167], t=[sp+168..239], z=[sp+240..311]): 14 raw halves (56 B, 425 non-trivial secret bits: t.d[0..8].lo and t.d[0..4].hi) at [sp+0..52] under -O2, and 16 raw halves (64 B, 489 non-trivial secret bits = 93.9% of the 521-bit secret: t.d[0..8].lo and t.d[0..6].hi) at [sp+4..60, 68] under -O3. None of these spill slots are overwritten later in secp521r1_adaptor_adapt, including on failure paths where secp256k1_memczero zeroes sig132. By contrast, clang-18 -O1 (rolled inlined loop), clang-18 -Os (out-of-line call), and arm-none-eabi-gcc 13.2.1 (-O1/-O2/-O3/-Os, all out-of-line) spill 0 raw t.d[0..8] halves in secp521r1_adaptor_adapt."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml (defense-in-depth stack-scrubbing bypass matching accepted Cortex-M0 libsecp521r1 compiler spill findings): up to 489 of 521 bits (93.9%) of the secret adaptor scalar survive unscrubbed on the Cortex-M0 stack after secp521r1_adaptor_adapt returns at clang-18 -O3 (425 bits at -O2), even on failure paths, but exploitation requires a secondary local stack-disclosure primitive and clean controls exist (clang-18 -O1/-Os and arm-none-eabi-gcc 13.2.1)."
assumptions:
  - "rbitcoin-org/libsecp521r1 is compiled for ARM Cortex-M0 (thumbv6m, default 21x25 backend) under Ubuntu clang-18 18.1.3 at -O2 or -O3."
  - "A local stack-disclosure primitive (uninitialized stack reuse, crash dump, DMA/debug read, or interrupt handler) reads freed stack slots below [sp+96] after secp521r1_adaptor_adapt returns."
  - "Static pure-release (-g0, 0 DWARF sections verified via arm-none-eabi-readelf -S) cross-compilation (-S/-c) of unmodified pinned p521/src/secp521r1.c only; zero upstream binaries were executed."
evidence: "Statically cross-compiled unmodified pinned p521/src/secp521r1.c (commit 5576d1da62415864b2046e0e208ad63f89d95258) with pure-release (-g0) Ubuntu clang-18 18.1.3 and arm-none-eabi-gcc 13.2.1 across -O1, -O2, -O3, and -Os, auditing every [sp, #off] store in secp521r1_adaptor_adapt in evidence/cm0_clang18_adaptor_adapt_repro.md."
evidence_receipts:
  - claim: "secp521r1_adaptor_adapt (main_impl.h:251-274) parses secret adaptor_secret66 (ctime_tests.c:245-246) into t via p521_scalar_set_b66_seckey and clears z, t, and s at lines 270-272."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static inspection of p521/src/modules/schnorrsig/main_impl.h:251-274 and p521/src/ctime_tests.c:245-246 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - claim: "Pure-release (-g0) -S disassembly of secp521r1_adaptor_adapt on Cortex-M0 clang-18 confirms 14 raw t halves (56 B, 425 bits) spilled at -O2 and 16 halves (64 B, 489 bits) at -O3 outside cleared [sp+96..311], including on !valid paths, vs 0 under -O1, -Os, and GCC 13.2.1."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Static compile-only (-S/-c) assembly audit with zero binary execution; recovering stack residue requires a secondary local stack-read primitive."
    evidence_path: "findings/FND-358057/evidence/cm0_clang18_adaptor_adapt_repro.md"
finder_confidence: 0.99
prior_art: "Distinct from FND-323446 (secp521r1_keypair_tweak_add), FND-357400 (p521_ecmult_const_table_get), FND-357401 (p521_scalar_half), and FND-357402 (p521_modinv64): this finding audits secp521r1_adaptor_adapt on default 21x25 Cortex-M0 across clang-18 and arm-none-eabi-gcc 13.2.1, showing up to 489/521 bits of the adaptor secret survive outside cleared z, t, s even when secp256k1_memczero zeroes sig132."
---

## What the text says

In rbitcoin-org/libsecp521r1, `p521/src/modules/schnorrsig/main_impl.h` lines 251-274 define `secp521r1_adaptor_adapt`, which parses `adaptor_secret66` (marked secret in `p521/src/ctime_tests.c` lines 245-246) into local scalar `t` via `p521_scalar_set_b66_seckey`, zeroes `sig132` with `secp256k1_memczero` when `!valid`, and clears `z`, `t`, and `s` at lines 270-272.

## The issue

This finding is about the `rbitcoin-org/libsecp521r1` implementation. Under pure-release `clang-18` for ARM Cortex-M0 (default `21x25` backend), inlining `p521_scalar_set_b66_seckey` spills 14 unmodified raw 32-bit halves of `t` (56 bytes, 425 non-trivial secret bits) at `-O2` and 16 halves (64 bytes, 489 non-trivial secret bits) at `-O3` into stack slots `[sp+0..68]`, strictly outside the cleared `s`, `t`, and `z` buffers `[sp+96..311]`, and never overwrites them before returning.

## Does it matter

Up to 489 of 521 bits (93.9%) of the secret adaptor scalar remain intact on the Cortex-M0 stack after `secp521r1_adaptor_adapt` returns at `-O3` (425 bits at `-O2`), leaving only 32 secret bits (`t.d[7].hi`) unspilled. This holds even on failure paths where `secp256k1_memczero` zeroes `sig132`, defeating the explicit `p521_scalar_clear` scrub against local stack-read primitives.

## What would fix it

Mark `p521_scalar_set_b66_seckey` noinline (matching `clang-18 -Os` and `arm-none-eabi-gcc 13.2.1`, which spill 0 raw `t` halves in `secp521r1_adaptor_adapt`), compile for Cortex-M0 with `-Os` or `-O1`, or scrub the full callee stack frame in an assembly epilogue.

## Words I introduce

None.

## Detailed Analysis

Full reproducer commands, exact limb-to-slot table, and verbatim epilogue disassembly are in `evidence/cm0_clang18_adaptor_adapt_repro.md`.

### Compiler matrix (`21x25`, pure-release `-g0`, 0 DWARF sections)

| Compiler & Opt | `sub sp` | `set_b66_seckey` inlined? | Cleared `s, t, z` (216 B) | Unscrubbed raw `t.d[0..8]` halves | Canonical secret bits | Other outside slots |
|---|---|---|---:|---:|---:|---:|
| `clang-18 -O2` | `#316` | Yes (unrolled) | `[sp+96..311]` | **14 (56 B)** `[sp+0..52]` | **425 / 521** | 11 |
| `clang-18 -O3` | `#316` | Yes (unrolled) | `[sp+96..311]` | **16 (64 B)** `[sp+4..60, 68]` | **489 / 521** | 8 |
| `clang-18 -O1` | `#244` | Yes (rolled loop) | `[sp+24..239]` | **0 (0 B)** | **0** | 7 |
| `clang-18 -Os` | `#244` | No (`bl`) | `[sp+24..239]` | **0 (0 B)** | **0** | 7 |
| `gcc 13.2.1 -O1/-O2/-O3/-Os` | `#228..#236` | No (`bl`) | `s, t, z` | **0 (0 B)** | **0** | 1–3 |

### Failure-path persistence
At both `-O2` and `-O3`, `p521_scalar_set_b66(&t, adaptor_secret66, &overflow)` and the unrolled `is_zero`/masking sequence execute unconditionally before `secp256k1_memczero(sig132, 132, !valid)`. When `presig132` overflows (`valid == 0`), `secp256k1_memczero` zeroes `sig132` and the three `__aeabi_memclr8` calls wipe `[sp+96..311]`, while every single raw `t.d[0..8]` spill slot in `[sp+0..52]` (`-O2`) or `[sp+4..60, 68]` (`-O3`) is written once at lines 45-88 and never overwritten on either the success or failure path.
