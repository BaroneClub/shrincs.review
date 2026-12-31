# Evidence: Cortex-M0 clang-18 9x58 secret SafeGCD spills in `p521_modinv64_normalize_62` and `p521_modinv64`

## Toolchain and pinned source
- **Repository / commit:** `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Compiler:** `Ubuntu clang version 18.1.3 (1ubuntu1)` (`--target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb -g0`)
- **DWARF check:** `arm-none-eabi-readelf -S secp521r1_9x58_O3.o | grep -i debug` -> **0 DWARF sections**

## Reproducer command
```sh
clang-18 --target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb -g0 -O3 -S \
  -isystem /usr/include/newlib -Iinclude -Isrc -Ip521/include -Ip521/src \
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT=1 \
  -DENABLE_MODULE_EXTRAKEYS=1 -DENABLE_MODULE_SCHNORRSIG=1 \
  -DENABLE_MODULE_HD=1 -DENABLE_MODULE_SILENTPAYMENTS=1 \
  p521/src/secp521r1.c -o secp521r1_9x58_O3.s
```
(Replace `-O3` with `-O1`, `-O2`, `-Os`.)

## 1. Exact slot-by-slot provenance in `p521_modinv64_normalize_62` (`modinv64_impl.h:88-134`)
- **`-O1` and `-Os` (identical 160 lines, `sub sp, #108`, cleared `t[9]` = `[sp+32..103]`):**
  - 7 outside slots: `[sp+16, 20, 24, 28]` (4 volatile mask slots), `[sp+4, 8, 12]` (3 pointer/constant slots) -> **0 genuine secret limb/carry spills**.
- **`-O2` and `-O3` (identical 530 lines, `sub sp, #268`, cleared `t[9]` = `[sp+192..263]`):**
  - 47 outside slots = `16 + 2 + 14 + 12 + 3`:
    - **16 genuine multi-bit secret limb/carry slots (64 B):** 15 intermediate `t[i]` limb halves (`[sp+12, 36, 52, 56, 92, 100, 108, 112, 120, 124, 128, 132, 136, 144, 152]`) + 1 signed carry `t[1] >> 62` (`[sp+4]`).
    - **2 1-bit limb-sign carry slots:** `[sp+16, 148]`.
    - **14 `volatile` `cond_add`/`vcond_negate` mask slots:** `[sp+8, 24, 28, 40, 60, 72, 84, 88, 96, 140, 176, 180, 184, 188]`.
    - **12 public `modinfo->modulus.v[3..8]` reloads:** `[sp+20, 32, 44, 48, 64, 68, 76, 80, 104, 116, 168, 172]`.
    - **3 metadata slots:** `[sp+156]` (`r`), `[sp+160]` (`72`), `[sp+164]` (`&t[0] = sp+192`).

### Key epilogue excerpt (`p521_modinv64_normalize_62`, `-O2/-O3`)
```asm
  501:  ldr   r3, [sp, #152]                  @ 4-byte Reload  (secret t limb half)
  502:  adds  r3, r3, r4
  503:  ldr   r4, [sp, #120]                  @ 4-byte Reload  (secret t limb half)
  504:  adcs  r6, r4
  ...
  518:  bl    __aeabi_memcpy8
  519:  mov   r0, r4                          @ &t[0] = sp+192
  520:  mov   r1, r5                          @ 72 bytes
  521:  bl    __aeabi_memclr8                 @ clears [sp+192..263] only
  524:  add   sp, #268
  525:  pop   {r4, r5, r6, r7, pc}
```

## 2. Exact slot-by-slot provenance in `p521_modinv64` (`modinv64_impl.h:491-534`)
Clang inlines `p521_modinv64_divsteps_59` and `p521_modinv64_update_fg_62` across all four optimization levels.
- **`-O1`, `-O2`, `-O3` (`sub sp, #508; sub sp, #16`, cleared `d,e,f,g,t` = `[sp+184..503]`, 320 B):**
  - 50 outside slots = `26 + 2 + 8 + 14`:
    - **26 genuine multi-bit secret SafeGCD slots (104 B):**
      - 3 final top-limb `f.v[8]`/`g.v[8]` halves: `[sp+60, 64, 68]` (`g.v[8].lo`, `f.v[8].lo`, top high half).
      - 10 transition-matrix `t = (u, v, q, r)` halves: `[sp+80, 84, 136, 140, 144, 148, 152, 160, 164, 168]` (including 4 untouched unmasked high halves).
      - 13 `__aeabi_lmul` product and `cf`/`cg` 128-bit accumulator halves: `[sp+24, 28, 32, 36, 40, 44, 100, 112, 116, 120, 124, 132, 172]`.
    - **2 `zeta` state slots:** `[sp+12, 96]` (public-or-secret step counter `zeta`, separated from limb arithmetic).
    - **8 volatile/sign-extension slots:** `[sp+72, 76, 88, 92, 504, 508, 512, 516]`.
    - **14 pointer/counter/constant slots:** `[sp+0, 4, 8, 16, 20, 48, 52, 56, 104, 108, 128, 156, 176, 180]` (including `&g.v[i]`/`&f.v[i]` at `[sp+104, 108]` and loop offset `i*8` at `[sp+156]`).
- **`-Os` (`sub sp, #508; sub sp, #24`, cleared `d,e,f,g,t` = `[sp+192..511]`, 320 B):**
  - 51 outside slots = `27 + 2 + 8 + 14`:
    - **27 genuine multi-bit secret SafeGCD slots (108 B):** `[sp+28, 32, 36, 40, 44, 48, 64, 68, 72, 84, 88, 104, 116, 120, 128, 132, 136, 140, 144, 152, 156, 160, 168, 172, 176, 180, 184]`.
    - **2 `zeta` slots:** `[sp+16, 100]`.
    - **8 volatile/sign-extension slots** and **14 pointer/counter/constant slots**.

### Key epilogue excerpt (`p521_modinv64`, `-O2/-O3`)
```asm
  916:  mov   r0, r5                          @ &d = sp+432 (72 B)
  918:  bl    __aeabi_memclr8
  921:  add   r5, sp, #360                    @ &e (72 B)
  924:  bl    __aeabi_memclr8
  927:  add   r5, sp, #288                    @ &f (72 B)
  930:  bl    __aeabi_memclr8
  933:  add   r5, sp, #216                    @ &g (72 B)
  936:  bl    __aeabi_memclr8
  939:  str   r6, [sp, #212]                  @ unrolled zero of t [sp+184..215] (32 B)
  ...
  946:  str   r6, [sp, #184]
  952:  mov   sp, r6
  953:  pop   {r4, r5, r6, r7, pc}
```
