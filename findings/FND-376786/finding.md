---
id: "FND-376786"
type: "finding"
title: "Cortex-M0 clang-18 spills secret SafeGCD words outside cleared buffers in p521_modinv32 and normalize_30"
summary: "Under pure-release Cortex-M0 clang-18 (-O1..-Os), p521_modinv32 spills 14+ non-zeta secret SafeGCD words outside cleared d/e/f/g/t, and p521_modinv32_normalize_30 spills 4 secret limbs at -O2 and 18 masked limbs/carries at -O3 outside cleared v[18]."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-1011307"
lease: "LSE-430224"
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modinv32_impl.h"
    blob: "c12dd1872493b669593e0f4769da8660484751cf"
    lines: "406-437"
    symbol: "p521_modinv32"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h#L406-L437"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modinv32_impl.h"
    blob: "c12dd1872493b669593e0f4769da8660484751cf"
    lines: "59-103"
    symbol: "p521_modinv32_normalize_30"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h#L59-L103"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time and secret-clearing claims for SafeGCD inversion"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "GRV-100653"
  - type: "cites"
    target: "FND-115480"
  - type: "cites"
    target: "FND-205414"
  - type: "cites"
    target: "FND-357401"
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
finding_type: "sec"
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258 (default 32-bit 21x25 backend), compiling unmodified p521/src/secp521r1.c with pure-release clang-18 (--target=thumbv6m-none-eabi -mcpu=cortex-m0) causes p521_modinv32 (p521/src/modinv32_impl.h:406-437) to spill 24 slots at -O2/-O3 (23 at -O1/-Os) strictly outside cleared d/e/f/g/t, with at least 14 distinct 32-bit slots (56 bytes) retaining non-zeta, non-mask secret SafeGCD state (transition matrix t, cf/cg carries, f/g limbs), and causes p521_modinv32_normalize_30 (lines 59-103) to spill 4 secret limbs (16 bytes) at -O2 and 18 masked limbs/carries (72 bytes) at -O3 strictly outside cleared v[18], breaking GRV-100653's single-word spill bound on Cortex-M0."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml and matches accepted low Cortex-M0 stack-spill finding FND-357401: leaves dozens of bytes of secret SafeGCD inversion state on the stack outside explicitly cleared buffers on every 32-bit scalar and field inversion, requiring local stack-memory disclosure to exploit."
assumptions:
  - "Unmodified p521/src/secp521r1.c (default 32-bit 21x25 backend) is compiled for ARM Cortex-M0 with clang-18 (-O1/-O2/-O3/-Os), and an attacker can later inspect unzeroed stack memory after a secret scalar or projective-Z field inversion returns."
evidence: "Executed findings/FND-376786/evidence/repro_cortex_m0_modinv32_spills.py on unmodified libsecp521r1@5576d1da with pure-release clang-18 18.1.3 (thumbv6m -O1/-O2/-O3/-Os) plus arm-none-eabi-gcc 13.2.1 (-O2/-Os) and clang-18 thumbv7m (-O2) controls. In p521_modinv32 at -O2/-O3, 24 spill slots [sp+4..sp+96] sit outside cleared [sp+100, sp+404), of which 14 slots (56 B) retain secret t/cf/cg/f/g words after subtracting zeta, pointers, loop counter, and masks; in p521_modinv32_normalize_30, 4 secret limb slots (16 B) at -O2 and 18 secret masked-limb/carry slots (72 B) at -O3 sit outside cleared v[18]."
evidence_receipts:
  - claim: "Pure-release clang-18 thumbv6m -S disassembly of libsecp521r1@5576d1da proves 14+ non-zeta secret SafeGCD spill slots (56 B) in p521_modinv32 (-O2/-O3) and 4 (-O2) / 18 (-O3) secret limb/carry slots in p521_modinv32_normalize_30 outside cleared buffers."
    method: "runner"
    pin_index: 0
    result: "supports"
    evidence_path: "findings/FND-376786/evidence/repro_cortex_m0_modinv32_spills.py"
    limitations: "Static assembly def-use audit on clang-18 18.1.3 and arm-none-eabi-gcc 13.2.1; requires post-return stack-memory disclosure to recover spilled SafeGCD words."
finder_confidence: 0.97
prior_art: "Checked live MCP duplicate_check (duplicate: false; max similarity 0.333 to FND-357401). Directly refutes GRV-100653's single-word spill bound on Cortex-M0 while explicitly subtracting already-known zeta omissions (FND-115480, FND-122391), volatile cond_add copies (FND-205414), public modinfo->modulus constants, and pointers."
---

## What the text says

In `rbitcoin-org/libsecp521r1`, `p521/src/modinv32_impl.h`, lines 406–437, `p521_modinv32` runs constant-time SafeGCD inversion and calls `secp256k1_memclear_explicit` on local buffers `d`, `e`, `f`, `g`, and `t` before returning (lines 432–436). Similarly, `p521_modinv32_normalize_30` (lines 59–103) calls `secp256k1_memclear_explicit(v, sizeof(v))` at line 102 to scrub its 18-limb temporary array `v[18]`.

## The issue

This finding is about the external `rbitcoin-org/libsecp521r1` library, not the SHRINCS scheme itself. When compiled for ARM Cortex-M0 with `clang-18` (default 32-bit `21x25` backend), register pressure across the eight low Thumb-1 registers forces LLVM to spill multi-word secret SafeGCD intermediates onto stack slots strictly outside every cleared buffer. Even after subtracting `zeta`, `cond_add` masks, public modulus constants, and pointers, `p521_modinv32` retains at least 14 distinct 32-bit secret SafeGCD words (56 bytes) at `-O2` and `-O3`, and `p521_modinv32_normalize_30` retains 4 secret limbs (16 bytes) at `-O2` and 18 masked limbs and carry sums (72 bytes) at `-O3` strictly outside cleared `v[18]`.

## Does it matter

Yes, at low severity. Every 32-bit constant-time scalar and projective-Z field inversion runs `p521_modinv32` and `p521_modinv32_normalize_30`, leaving unzeroed secret inversion intermediates in dead stack frames after `secp256k1_memclear_explicit` returns.

## What would fix it

Build Cortex-M0 targets with `-fzero-call-used-regs` / stack-frame scrubbing wrappers around `p521_modinv32` (or mark `p521_modinv32_divsteps_30` and `p521_modinv32_update_fg_30` `noinline` and disable loop unrolling in `p521_modinv32_normalize_30` via `#pragma clang loop unroll(disable)`).

## Words I introduce

None.

---

## Detailed Analysis

### 1. Compiler Matrix Summary (Runner Evidence)

Executed `findings/FND-376786/evidence/repro_cortex_m0_modinv32_spills.py` against unmodified `p521/src/secp521r1.c` (at `PIN-EXT-ext-libsecp521r1`, commit `5576d1da62415864b2046e0e208ad63f89d95258`):

| Toolchain & Flags | Function | Cleared Range(s) | Compiler-Tagged Spill Slots Outside Cleared |
|---|---|---|---|
| `clang-18 thumbv6m -O1` | `p521_modinv32` | `[sp+92, sp+396)` (`t,g,f,e,d`) | **23** (`[sp+0..sp+88]`) |
| `clang-18 thumbv6m -O2` | `p521_modinv32` | `[sp+100, sp+404)` (`t,g,f,e,d`) | **24** (`[sp+4..sp+96]`) |
| `clang-18 thumbv6m -O3` | `p521_modinv32` | `[sp+100, sp+404)` (`t,g,f,e,d`) | **24** (`[sp+4..sp+96]`) |
| `clang-18 thumbv6m -Os` | `p521_modinv32` | `[sp+92, sp+396)` (`t,g,f,e,d`) | **23** (`[sp+0..sp+88]`) |
| `clang-18 thumbv6m -O1` | `p521_modinv32_normalize_30` | `[sp+12, sp+84)` (`v[18]`) | **1** (`[sp+0]`, pointer/mask) |
| `clang-18 thumbv6m -O2` | `p521_modinv32_normalize_30` | `[sp+28, sp+100)` (`v[18]`) | **5** (`[sp+0..sp+16]`; **4** secret limbs) |
| `clang-18 thumbv6m -O3` | `p521_modinv32_normalize_30` | `[sp+172, sp+244)` (`v[18]`) | **41** (`[sp+0..sp+160]`; **18** secret limbs/carries) |
| `clang-18 thumbv6m -Os` | `p521_modinv32_normalize_30` | `[sp+12, sp+84)` (`v[18]`) | **1** (`[sp+0]`, pointer/mask) |
| `gcc-13 cortex-m0 -O2` (ctrl) | `p521_modinv32_normalize_30` | `v[18]` | **0** spill-tagged (`2` total `sp` stores; rolled loop) |
| `gcc-13 cortex-m0 -Os` (ctrl) | `p521_modinv32_normalize_30` | `v[18]` | **0** spill-tagged (`3` total `sp` stores; rolled loop) |
| `clang-18 thumbv7m -O2` (ctrl) | `p521_modinv32` / `normalize_30` | `t..d` / `v[18]` | **14** / **18** spill-tagged (fewer than M0's 24 / 41 at `-O3`) |

### 2. Per-Slot Def-Use Classification (Pure-Release `clang-18 thumbv6m`)

#### A. `p521_modinv32` (`-O2` / `-O3`, cleared `[sp+100, sp+404)`)
Inlining `p521_modinv32_divsteps_30` and `p521_modinv32_update_fg_30` into `p521_modinv32` produces 24 outside spill slots `[sp+4..sp+96]` plus `sp+404, sp+408`:
- **Subtracted (excluded):** `sp+4..sp+24` (frame pointers / argument addresses), `sp+76` (`zeta`, already in `FND-115480`/`FND-122391`), `sp+96` (overwritten by inner-loop offset `r1`), `sp+404`/`sp+408` (volatile `cond_add` / sign masks, `FND-205414`).
- **Retained non-`zeta`, non-mask secret SafeGCD words (`14` distinct 32-bit slots, `56` bytes):**
  - `sp+28, sp+32, sp+36, sp+40`: secret `f` and `g` limbs (`ldr r0, [r0, #68/#72]` from `f` at `sp+188` and `g` at `sp+116`) and their 64-bit sign extensions (`asrs r1, r0, #31`).
  - `sp+44, sp+48, sp+52, sp+56`: 64-bit `__aeabi_lmul` products and `cf`/`cg` carry accumulators (`adds`/`adcs`/`asrs #30`).
  - `sp+60, sp+64, sp+68, sp+72, sp+80, sp+84, sp+88, sp+92`: transition matrix `t` entries (`u, v, q, r`) and their sign extensions (`adds`, `lsls #1`, `asrs #31`).

#### B. `p521_modinv32_normalize_30` (`-O2`, cleared `[sp+28, sp+100)`)
- **Subtracted:** `sp+16` (pointer `r`), `sp+20` and `sp+24` (`cond_add` masks, `FND-205414`).
- **Retained secret limbs (`4` slots, `16` bytes):**
  - `sp+0` (last written L43): input limb `r->v[15]` (`ldr r1, [r0, #44]`).
  - `sp+4` (last written L368): normalized limb `v[15]` (`ldr r1, [sp, #88]`).
  - `sp+8` (last written L364): normalized limb `v[9]` (`ldr r1, [sp, #64]`).
  - `sp+12` (last written L362): normalized limb `v[8]` (`ldr r1, [sp, #60]`).

#### C. `p521_modinv32_normalize_30` (`-O3`, cleared `[sp+172, sp+244)`)
Full loop unrolling creates 43 outside stack slots `[sp+0..sp+168]`:
- **Subtracted:** `sp+0..12, 20..28, 36, 44, 52, 60, 72, 76, 84` (public `modinfo->modulus.v[i]` loads from `[r2, #off]`), `sp+32, 40, 48, 56, 64, 68, 80, 164, 168` (`cond_add` copies from `[sp, #168]`), `sp+136` (pointer `r`).
- **Retained secret masked limbs & carry sums (`18` slots, `72` bytes):**
  - `sp+16` (L368): secret limb carry sum `adds r1, r6, r3; adds r0, r1, r0`.
  - `sp+88, 92, 96, 100, 104, 108, 112` (L370–489): masked secret normalized limbs `v[i] & M30`.
  - `sp+116, 120, 124, 128, 132` (L255–531): secret intermediate limb sums and `asrs #30` carries.
  - `sp+140, 144, 148, 152, 156, 160` (L415–435): masked secret normalized limbs `v[i] & M30`.

### 3. Prior-work relation

- Directly refutes `GRV-100653`'s single-word spill bound on ARM Cortex-M0 (`clang-18` `-O1/-O2/-O3/-Os`).
- Explicitly subtracts `FND-115480`/`FND-122391` (`zeta`) and `FND-205414` (`cond_add` volatile copies), and extends `FND-357401` (`p521_scalar_half` Cortex-M0 unrolling spills) to the SafeGCD inversion path.
