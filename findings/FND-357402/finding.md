---
id: "FND-357402"
type: "finding"
title: "Cortex-M0 clang-18 9x58 spills secret limbs in modinv64_normalize_62 (-O2/-O3) and modinv64 (all opts)"
summary: "On pure-release Cortex-M0 clang-18 9x58, p521_modinv64_normalize_62 spills 16 secret limb/carry slots (64 B) at -O2/-O3 (0 at -O1/-Os) and p521_modinv64 spills 26-27 secret SafeGCD slots (104-108 B) across all opt levels."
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
task: "TASK-1005047"
lease: "LSE-408398"
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
    note: "Cortex-M0 clang-18 9x58 secret SafeGCD limb/intermediate spills in modinv64"
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
    note: "p521/src/modinv64_impl.h lines 88-134 and 491-534"
  - type: "cites"
    target: "FND-125478"
    note: "Extends FND-125478 (1-bit volatile sign masks) with a full slot-by-slot audit isolating 16 multi-bit secret limb/carry slots in normalize_62 (-O2/-O3) and 26-27 in modinv64 (all opts)."
  - type: "cites"
    target: "FND-180204"
    note: "Extends FND-180204 (non-volatile cond_negate) by separating public modulus reloads, zeta, pointers, and sign masks from genuine multi-word secret inversion intermediates."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modinv64_impl.h"
    blob: "b86d096474e36aac0f0ac0b19f8201af70af7ffb"
    lines: "88-134"
    symbol: "p521_modinv64_normalize_62"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv64_impl.h#L88-L134"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modinv64_impl.h"
    blob: "b86d096474e36aac0f0ac0b19f8201af70af7ffb"
    lines: "491-534"
    symbol: "p521_modinv64"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv64_impl.h#L491-L534"
finding_type: "impl-bug"
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, built for ARM Cortex-M0 with pure-release (-g0, 0 DWARF sections) Ubuntu clang-18 (18.1.3) --target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb and -DUSE_FORCE_WIDEMUL_INT128_STRUCT=1 (9x58 backend), an exact line-by-line slot-provenance audit against __aeabi_memclr8 ranges shows: (1) p521_modinv64_normalize_62 (modinv64_impl.h:88-134, clears t[9]) spills 16 genuine multi-bit secret limb/carry slots (64 B: 15 intermediate t[i] limb halves + 1 signed carry t[1] >> 62) outside cleared [sp+192..263] at -O2/-O3 (distinct from 2 1-bit limb-sign carries, 14 volatile cond_add/vcond_negate slots, 12 public modinfo->modulus.v[3..8] reloads, and 3 metadata slots), vs 0 secret limb/carry slots at -O1/-Os; and (2) p521_modinv64 (modinv64_impl.h:491-534, clears d,e,f,g,t = 320 B) spills 26 genuine multi-bit secret SafeGCD slots (104 B: 3 top-limb f.v[8]/g.v[8] halves, 10 transition-matrix t=(u,v,q,r) halves, and 13 __aeabi_lmul/cf/cg halves) outside cleared [sp+184..503] at -O1/-O2/-O3 and 27 slots (108 B) outside cleared [sp+192..511] at -Os (distinct from 2 zeta slots, 8 volatile/sign-ext slots, and 14 pointer/counter/constant slots)."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml (defense-in-depth stack-scrubbing bypass matching accepted Cortex-M0 compiler spill findings): p521_modinv64 and p521_modinv64_normalize_62 are called on secret projective coordinates (p521_fe_impl_inv) and secret scalars (p521_scalar_inverse), leaving 64 B and 104-108 B of multi-word SafeGCD intermediates unscrubbed on Cortex-M0 stacks, but exploitation requires a secondary local stack-read primitive and the default 21x25 (modinv32) backend avoids modinv64 entirely."
assumptions:
  - "rbitcoin-org/libsecp521r1 is compiled for ARM Cortex-M0 (thumbv6m) with the 9x58 backend (-DUSE_FORCE_WIDEMUL_INT128_STRUCT=1) under Ubuntu clang-18 18.1.3."
  - "A local stack-disclosure primitive (uninitialized stack reuse, crash dump, DMA/debug read, or interrupt handler) reads freed stack slots after p521_modinv64_normalize_62 or p521_modinv64 returns."
  - "Static pure-release (-g0, 0 DWARF sections verified via arm-none-eabi-readelf -S) cross-compilation (-S/-c) of unmodified pinned p521/src/secp521r1.c only; zero upstream binaries were executed."
evidence: "Statically cross-compiled unmodified pinned p521/src/secp521r1.c (commit 5576d1da62415864b2046e0e208ad63f89d95258) with pure-release (-g0, 0 DWARF sections) Ubuntu clang-18 18.1.3 (--target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb -DUSE_FORCE_WIDEMUL_INT128_STRUCT=1) across -O1, -O2, -O3, and -Os, auditing every [sp, #off] store slot line-by-line in evidence/cm0_clang18_modinv64_repro.md."
evidence_receipts:
  - claim: "p521_modinv64_normalize_62 (modinv64_impl.h:88-134) clears t[9] at L131 and p521_modinv64 (L491-534) clears d, e, f, g, and t at L529-533."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static inspection of p521/src/modinv64_impl.h:88-134 and 491-534 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - claim: "Pure-release (-g0) -S disassembly on Cortex-M0 clang-18 9x58 across -O1/-O2/-O3/-Os confirms 16 secret limb/carry spills (64 B) in normalize_62 at -O2/-O3 (0 at -O1/-Os) and 26-27 secret SafeGCD spills (104-108 B) in modinv64 across all opts."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Static compile-only (-S/-c) assembly audit with zero binary execution; recovering stack residue requires a secondary local stack-read primitive."
    evidence_path: "findings/FND-357402/evidence/cm0_clang18_modinv64_repro.md"
finder_confidence: 0.99
prior_art: "Extends FND-125478 (volatile sign masks cond_add and vcond_negate in p521_modinv64_normalize_62) and FND-180204 (non-volatile cond_negate) by performing an exact line-by-line slot-provenance audit on Cortex-M0 clang-18 9x58 across -O1/-O2/-O3/-Os that separates public modinfo->modulus words, zeta, pointers, and 1-bit masks from 16 multi-bit secret limb/carry slots in normalize_62 (-O2/-O3) and 26-27 secret SafeGCD slots in modinv64 (all opts)."
---

## What the text says

In rbitcoin-org/libsecp521r1, `p521/src/modinv64_impl.h` lines 88-134 define `p521_modinv64_normalize_62`, which clears its local `t[9]` buffer at line 131, and lines 491-534 define `p521_modinv64` (called on secrets via `p521_fe_impl_inv` and `p521_scalar_inverse`), which clears `d`, `e`, `f`, `g`, and `t` at lines 529-533.

## The issue

This finding is about the `rbitcoin-org/libsecp521r1` implementation. When built for ARM Cortex-M0 with the 9x58 backend using pure-release `clang-18`, `p521_modinv64_normalize_62` spills 16 genuine secret limb and carry slots (64 bytes) outside cleared `t[9]` at `-O2` and `-O3` (versus 0 at `-O1` and `-Os`), while `p521_modinv64` spills 26 genuine secret SafeGCD top-limb, transition-matrix, product, and accumulator slots (104 bytes) at `-O1`, `-O2`, and `-O3` and 27 slots (108 bytes) at `-Os` outside its cleared `d, e, f, g, t` region.

## Does it matter

Both `p521_fe_impl_inv` (called on secret projective coordinates during signing) and `p521_scalar_inverse` execute `p521_modinv64` and `p521_modinv64_normalize_62`. Leaving 64 to 108 bytes of multi-word SafeGCD intermediates and normalized secret limbs unscrubbed on the stack leaks substantially more secret state than the previously reported 1-bit sign masks.

## What would fix it

Build 32-bit Cortex-M0 targets with the default `21x25` (`modinv32`) backend rather than `9x58` (`modinv64`), keep `p521_modinv64_normalize_62` un-unrolled (`-O1`/`-Os`), and scrub the full `p521_modinv64` stack frame in an assembly epilogue if `9x58` must be used on Cortex-M0.

## Words I introduce

None.

## Detailed Analysis

Full reproducer, pure-release (`-g0`, 0 DWARF sections verified via `arm-none-eabi-readelf -S`) commands, and verbatim epilogue excerpts are in `evidence/cm0_clang18_modinv64_repro.md`.

### 1. `p521_modinv64_normalize_62` (`modinv64_impl.h:88-134`)

| Opt | Frame (`sub sp`) | Cleared `t[9]` | Outside slots | Genuine secret limbs/carries | 1-bit limb-sign carries | Volatile masks (`cond_add`/`negate`) | Public `modulus` | Metadata |
|---|---|---|---:|---:|---:|---:|---:|---:|
| `-O1` | `#108` | `[sp+32..103]` (72 B) | 7 | **0 (0 B)** | 0 | 4 (`[sp+16..28]`) | 0 | 3 (`[sp+4,8,12]`) |
| `-Os` | `#108` | `[sp+32..103]` (72 B) | 7 | **0 (0 B)** | 0 | 4 (`[sp+16..28]`) | 0 | 3 (`[sp+4,8,12]`) |
| `-O2` | `#268` | `[sp+192..263]` (72 B) | 47 | **16 (64 B)** | 2 | 14 | 12 | 3 |
| `-O3` | `#268` | `[sp+192..263]` (72 B) | 47 | **16 (64 B)** | 2 | 14 | 12 | 3 |

`-O2` and `-O3` emit identical 530-line assembly (modulo `.L` labels), as do `-O1` and `-Os` (160 lines):
- **16 genuine secret slots (64 B) at `-O2`/`-O3`:** 15 multi-bit intermediate `t[i]` limb halves (`[sp+12, 36, 52, 56, 92, 100, 108, 112, 120, 124, 128, 132, 136, 144, 152]`) plus 1 signed carry `t[1] >> 62` (`[sp+4]`).
- **2 1-bit limb-sign carries:** `[sp+16, 148]`.
- **14 `volatile` `cond_add`/`vcond_negate` mask slots:** `[sp+8, 24, 28, 40, 60, 72, 84, 88, 96, 140, 176, 180, 184, 188]`.
- **12 public `modinfo->modulus.v[3..8]` reloads:** `[sp+20, 32, 44, 48, 64, 68, 76, 80, 104, 116, 168, 172]`.
- **3 metadata slots:** `[sp+156]` (`r`), `[sp+160]` (`72`), `[sp+164]` (`&t[0] = sp+192`).

### 2. `p521_modinv64` (`modinv64_impl.h:491-534`)
Across all four optimization levels, Clang inlines both `p521_modinv64_divsteps_59` and `p521_modinv64_update_fg_62` into `p521_modinv64` (calling out only to `p521_modinv64_update_de_62`, `__aeabi_lmul`, and `p521_modinv64_normalize_62`). At `-O1`/`-O2`/`-O3`, `t` (`[sp+184..215]`, 32 B) is cleared via 8 unrolled `str r6, [sp, #184..212]` (`r6=0`) after the 4 `__aeabi_memclr8` calls on `d, e, f, g` (`[sp+216..503]`); at `-Os`, `t` is cleared via a 5th `__aeabi_memclr8` (`[sp+192..223]`, with `d, e, f, g` at `[sp+224..511]`).

| Opt | Frame (`sub sp`) | Cleared `d,e,f,g,t` (320 B) | Outside slots | Genuine secret SafeGCD slots | `zeta` slots | Volatile / sign-ext | Pointers / counters / consts |
|---|---|---|---:|---:|---:|---:|---:|
| `-O1` | `#508 + #16` (524 B) | `[sp+184..503]` | 50 | **26 (104 B)** | 2 | 8 | 14 |
| `-O2` | `#508 + #16` (524 B) | `[sp+184..503]` | 50 | **26 (104 B)** | 2 | 8 | 14 |
| `-O3` | `#508 + #16` (524 B) | `[sp+184..503]` | 50 | **26 (104 B)** | 2 | 8 | 14 |
| `-Os` | `#508 + #24` (532 B) | `[sp+192..511]` | 51 | **27 (108 B)** | 2 | 8 | 14 |

Line-by-line slot classification at `-O1`/`-O2`/`-O3`:
- **26 genuine multi-bit secret SafeGCD slots (104 B):**
  - 3 final top-limb `f.v[8]`/`g.v[8]` halves: `[sp+60, 64, 68]`.
  - 10 transition-matrix `t = (u, v, q, r)` halves (including 4 untouched unmasked high halves): `[sp+80, 84, 136, 140, 144, 148, 152, 160, 164, 168]`.
  - 13 `__aeabi_lmul` product and `cf`/`cg` 128-bit accumulator halves: `[sp+24, 28, 32, 36, 40, 44, 100, 112, 116, 120, 124, 132, 172]`.
- **2 `zeta` slots:** `[sp+12, 96]`.
- **8 volatile/sign-ext slots:** `[sp+72, 76, 88, 92, 504, 508, 512, 516]`.
- **14 pointer/counter/constant slots:** `[sp+0, 4, 8, 16, 20, 48, 52, 56, 104, 108, 128, 156, 176, 180]` (including `&g.v[i]`/`&f.v[i]` at `[sp+104, 108]` and loop stride `i*8` at `[sp+156]`).
- At `-Os`, the 27 genuine secret slots (108 B) are `[sp+28, 32, 36, 40, 44, 48, 64, 68, 72, 84, 88, 104, 116, 120, 128, 132, 136, 140, 144, 152, 156, 160, 168, 172, 176, 180, 184]` alongside 2 `zeta` (`[sp+16, 100]`), 8 volatile/sign-ext, and 14 pointer/counter/constant slots.
