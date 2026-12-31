# Evidence: Cortex-M0 clang-18 `-O3` secret scalar spills in `p521_scalar_half`

## Toolchain and pinned source
- **Repository / commit:** `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Compiler:** `Ubuntu clang version 18.1.3 (1ubuntu1)` (`--target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb -g0`)
- **DWARF check:** `arm-none-eabi-readelf -S secp521r1_21x25_O3.o | grep -i debug` and `secp521r1_9x58_O3.o` -> **0 DWARF sections**

## Reproducer command
```sh
clang-18 --target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb -g0 -O3 -S \
  -isystem /usr/include/newlib -Iinclude -Isrc -Ip521/include -Ip521/src \
  -DENABLE_MODULE_EXTRAKEYS=1 -DENABLE_MODULE_SCHNORRSIG=1 \
  -DENABLE_MODULE_HD=1 -DENABLE_MODULE_SILENTPAYMENTS=1 \
  p521/src/secp521r1.c -o secp521r1_21x25_O3.s
```
(Add `-DUSE_FORCE_WIDEMUL_INT128_STRUCT=1` for `9x58`, and replace `-O3` with `-Os` for the clean control. Both `21x25` and `9x58` emit identical 358-line `p521_scalar_half` assembly at `-O3` and identical 109-line assembly at `-Os` modulo `.L` labels.)

## Exact spill classification (`-O3`, `sub sp, #172`, 192 B total frame)
- **Cleared buffer:** `add r4, sp, #96; movs r1, #72; mov r0, r4; bl __aeabi_memclr8` (L330-333) -> **`[sp+96..167]` (72 B)**.
- **15 spilled `t[0..7]` halves (60 B, 480 bits) outside `[sp+96..167]`:**
  `[sp+8, 32, 36, 40, 44, 52, 56, 60, 64, 68, 72, 76, 80, 84, 88]` — all 15 are reloaded into `[sp+96..152]` at L299-329 immediately before `__aeabi_memclr8` wipes `[sp+96..167]`, leaving the 15 original spill slots untouched.
- **5 raw `a->d[6..8]` input halves (20 B; 4 non-zero halves / 105 non-trivial secret bits for canonical P-521 scalars):**
  - `[sp+4]` = `a->d[6].lo` (`[r1, #48]`, L144-145; 32 bits)
  - `[sp+12]` = `a->d[7].lo` (`[r1, #56]`, L142-143; 32 bits)
  - `[sp+16]` = `a->d[7].hi` (`[r1, #60]`, L156-157; 32 bits)
  - `[sp+20]` = `a->d[8].lo` (`[r1, #64]`, L140-141; 9 non-trivial bits for canonical `n < 2^521`)
  - `[sp+28]` = `a->d[8].hi` (`[r1, #68]`, L154-155; `0` for canonical scalars where `d[8] <= 0x1ff`)
  - **Combined:** **20 spilled halves (80 B)** = **19 non-zero halves / 585 non-trivial secret bits** (`15*32 + 3*32 + 9`).
- **4 remaining outside slots:** `[sp+168]` (`vodd`, 1-bit parity), `[sp+24]` (`r`), `[sp+48]` (`0`), `[sp+92]` (`mask = -vodd`).

## Key epilogue excerpt (`-O3`, 1-indexed lines inside `p521_scalar_half`)
```asm
  299:  ldr   r2, [sp, #40]                   @ 4-byte Reload
  300:  str   r2, [sp, #96]
  ... (13 more reloads from [sp+76,72,88,84,64,80,60,36,56,32,52,8,44] into [sp+100..148])
  327:  ldr   r0, [sp, #68]                   @ 4-byte Reload
  328:  add   r2, sp, #152
  329:  stm   r2!, {r0, r1, r6}
  330:  add   r4, sp, #96
  331:  movs  r1, #72
  332:  mov   r0, r4
  333:  bl    __aeabi_memclr8
  336:  add   sp, #172
  337:  pop   {r4, r5, r6, r7, pc}
```

## `-Os` clean control (`sub sp, #100`, 120 B frame, 109 lines)
- Cleared buffer: `[sp+24..95]` (`add r5, sp, #24`, 72 B).
- Only 6 outside slots: `[sp+4]` (`r`), `[sp+8]` (`~0`), `[sp+12]` (`mask_hi`), `[sp+16]` (`mask_lo`), `[sp+20]` (`a`), `[sp+96]` (`vodd`) -> **0 multi-bit secret scalar limbs spilled**.

## Post-L97 caller-relative stack overwrite inside `p521_ecmult_const` (`-O3`)
Relative to caller stack pointer `SP_c`, `p521_scalar_half`'s 20 secret slots sit at `[SP_c - 188 .. SP_c - 104]` (`SP_c - 192 + off`):
- **`9x58 -O3`:** Immediately following `p521_ecmult_const_table_get` (256 B frame) directly writes **20/20** slots on its first call.
- **`21x25 -O3`:** Immediately following `p521_ecmult_const_table_get` (144 B frame, `[SP_c - 144 .. SP_c]`) directly writes only **10/20** (`half [sp+52..88]`), leaving the deepest **10/20** (`half [sp+4..44]`, including all 5 raw `a->d[6..8]` halves) outside `table_get`'s own frame until nested callees and `p521_gej_double` (792 B, directly writing **20/20**) and `p521_gej_add_ge` (1,416 B) overwrite the entire 192 B region before `p521_ecmult_const` returns.
