# Evidence: Cortex-M0 clang-18 9x58 `p521_fe_clear(&neg_y)` bypass in `p521_ecmult_const_table_get`

## Toolchain and pinned source
- **Repository / commit:** `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Compiler:** `Ubuntu clang version 18.1.3 (1ubuntu1)` (`--target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb -g0`)
- **DWARF check:** `arm-none-eabi-readelf -S secp521r1_9x58_O3.o | grep -i debug` -> **0 DWARF sections**

## Reproducer command
```sh
clang-18 --target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb -g0 -O2 -S \
  -isystem /usr/include/newlib -Iinclude -Isrc -Ip521/include -Ip521/src \
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT=1 \
  -DENABLE_MODULE_EXTRAKEYS=1 -DENABLE_MODULE_SCHNORRSIG=1 \
  -DENABLE_MODULE_HD=1 -DENABLE_MODULE_SILENTPAYMENTS=1 \
  p521/src/secp521r1.c -o secp521r1_9x58_O2.s
```
(Replace `-O2` with `-O1`, `-O3`, `-Os`, and omit `-DUSE_FORCE_WIDEMUL_INT128_STRUCT=1` for default `21x25`.)

## Exact limb-to-slot mapping (`9x58`, `-O2` and `-O3`, identical modulo `.L` labels)
Frame: `push {r4, r5, r6, r7, lr}` (20 B) + `sub sp, #236` (236 B) = **256 B**.  
Cleared `neg_y` buffer: `add r4, sp, #160; movs r1, #72; mov r0, r4; bl __aeabi_memclr8` -> **`[sp+160..231]` (72 B)**.  
Only store into `[sp+160..231]`: `str r0, [sp, #160]` (lines 60 and 427, `volatile int` selector flag; **0 `neg_y` limbs**).

Destination offsets in `r->y` (`r4` = `r`, `r0` = `r + 128`): `y.n[0..6]` at `[r4, #72..127]`, `y.n[7]` at `[r0, #0..7]`, `y.n[8]` at `[r0, #8..15]`.

| `y` limb half | Destination store (lines 512-617) | Unscrubbed `neg_y` spill slot | Unscrubbed `pre[index].y` spill slot |
|---|---|---|---|
| `n[0].lo` | `[r4, #72]` (L524) | `[sp+24]` (L464) | `[sp+108]` (L250) |
| `n[0].hi` | `[r4, #76]` (L599) | `[sp+136]` (L468) | `[sp+120]` (L260) |
| `n[1].lo` | `[r4, #80]` (L530) | `[sp+28]` (L457) | `[sp+104]` (L269) |
| `n[1].hi` | `[r4, #84]` (L587) | `[sp+128]` (L461) | `[sp+116]` (L280) |
| `n[2].lo` | `[r4, #88]` (L536) | `[sp+12]` (L478) | `[sp+96]` (L289) |
| `n[2].hi` | `[r4, #92]` (L581) | `[sp+52]` (L482) | `[sp+112]` (L299) |
| `n[3].lo` | `[r4, #96]` (L542) | `[sp+8]` (L492) | `[sp+80]` (L309) |
| `n[3].hi` | `[r4, #100]` (L569) | `[sp+44]` (L496) | `[sp+100]` (L320) |
| `n[4].lo` | `[r4, #104]` (L549) | `[sp+36]` (L485) | `[sp+72]` (L334) |
| `n[4].hi` | `[r4, #108]` (L575) | `[sp+48]` (L489) | `[sp+84]` (L340) |
| `n[5].lo` | `[r4, #112]` (L555) | `[sp+40]` (L471) | `[sp+68]` (L359) |
| `n[5].hi` | `[r4, #116]` (L593) | `[sp+132]` (L475) | `[sp+88]` (L352) |
| `n[6].lo` | `[r4, #120]` (L561) | `[sp+56]` (L444) | `[sp+64]` (L380) |
| `n[6].hi` | `[r4, #124]` (L611) | `[sp+148]` (L448) | `[sp+92]` (L373) |
| `n[7].lo` | `[r0, #0]` (L512) | in register `r5` (L497) | in register `r3` (L399) |
| `n[7].hi` | `[r0, #4]` (L617) | `[sp+140]` (L500) | `[sp+76]` (L393) |
| `n[8].lo` | `[r0, #8]` (L518) | `[sp+20]` (L451) | in register `r1` (L417) |
| `n[8].hi` | `[r0, #12]` (L605) | `[sp+144]` (L454) | `[sp+156]` (L410) |

- **Totals outside `[sp+160..231]`:** 17 `neg_y` halves (68 B) + 16 `pre[index].y` halves (64 B) = **33 coordinate halves (132 B)**; remaining 7 slots (`[sp+4, 16, 32, 60, 124, 152, 232]`) hold `negative`/mask flags and `r+128`.

## Key epilogue excerpt (`9x58 -O2/-O3`)
```asm
  612:  ldr   r3, [sp, #140]        @ 4-byte Reload  (neg_y.n[7].hi)
  613:  ands  r1, r3
  614:  ldr   r3, [sp, #76]         @ 4-byte Reload  (pre[index].y.n[7].hi)
  615:  ands  r2, r3
  616:  orrs  r2, r1
  617:  str   r2, [r0, #4]          @ r->y.n[7].hi
  618:  add   r4, sp, #160          @ &neg_y (never received any neg_y limb)
  619:  movs  r1, #72
  620:  mov   r0, r4
  621:  bl    __aeabi_memclr8
```
