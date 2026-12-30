# Evidence: Cortex-M0 clang-18 `-O2`/`-O3` secret `t` spills in `secp521r1_adaptor_adapt`

## Toolchain and pinned source
- **Repository / commit:** `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Primary compiler:** `Ubuntu clang version 18.1.3 (1ubuntu1)` (`--target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb -g0`)
- **Control compiler:** `arm-none-eabi-gcc (15:13.2.rel1-2) 13.2.1 20231009` (`-mcpu=cortex-m0 -mthumb -g0`)
- **DWARF check:** `arm-none-eabi-readelf -S secp521r1_21x25_O3.o | grep -i debug` -> **0 DWARF sections**

## Reproducer commands
```sh
# Primary (default 21x25 backend; replace -O3 with -O1, -O2, -Os)
clang-18 --target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb -g0 -O3 -S \
  -isystem /usr/include/newlib -Iinclude -Isrc -Ip521/include -Ip521/src \
  -DENABLE_MODULE_EXTRAKEYS=1 -DENABLE_MODULE_SCHNORRSIG=1 \
  -DENABLE_MODULE_HD=1 -DENABLE_MODULE_SILENTPAYMENTS=1 \
  p521/src/secp521r1.c -o secp521r1_21x25_O3.s

# GCC 13.2.1 control (replace -O3 with -O1, -O2, -Os)
arm-none-eabi-gcc -mcpu=cortex-m0 -mthumb -g0 -O3 -S \
  -Iinclude -Isrc -Ip521/include -Ip521/src \
  -DENABLE_MODULE_EXTRAKEYS=1 -DENABLE_MODULE_SCHNORRSIG=1 \
  -DENABLE_MODULE_HD=1 -DENABLE_MODULE_SILENTPAYMENTS=1 \
  p521/src/secp521r1.c -o secp521r1_21x25_gcc_O3.s
```

## Cleared buffers in `secp521r1_adaptor_adapt` (`clang-18 -O2` and `-O3`)
Frame: `push {r4, r5, r6, r7, lr}` (20 B) + `sub sp, #316` (316 B) = **336 B**.  
Three `__aeabi_memclr8` calls wipe 216 bytes (`[sp+96..311]`):
- `s`: `[sp+96..167]` (72 B)
- `t`: `[sp+168..239]` (72 B; little-endian `t.d[i].lo` at `168 + 8*i`, `t.d[i].hi` at `172 + 8*i`)
- `z`: `[sp+240..311]` (72 B)

## Exact raw `t.d[0..8]` spill map outside `[sp+96..311]` (never overwritten before return)

| `t` limb half | Source in `t` | `clang-18 -O2` spill slot (1-indexed line) | `clang-18 -O3` spill slot (1-indexed line) | Canonical secret bits |
|---|---|---|---|---:|
| `t.d[0].lo` | `[sp+168]` | `[sp+0]` (L51) | `[sp+12]` (L45) | 32 |
| `t.d[1].lo` | `[sp+176]` | `[sp+32]` (L53) | `[sp+44]` (L47) | 32 |
| `t.d[2].lo` | `[sp+184]` | `[sp+24]` (L56) | `[sp+36]` (L50) | 32 |
| `t.d[3].lo` | `[sp+192]` | `[sp+20]` (L59) | `[sp+32]` (L53) | 32 |
| `t.d[4].lo` | `[sp+200]` | `[sp+16]` (L62) | `[sp+28]` (L56) | 32 |
| `t.d[5].lo` | `[sp+208]` | `[sp+12]` (L65) | `[sp+24]` (L59) | 32 |
| `t.d[6].lo` | `[sp+216]` | `[sp+8]` (L68) | `[sp+20]` (L62) | 32 |
| `t.d[7].lo` | `[sp+224]` | `[sp+4]` (L71) | `[sp+16]` (L65) | 32 |
| `t.d[8].lo` | `[sp+232]` | `[sp+28]` (L74) | `[sp+40]` (L68) | 9 |
| `t.d[0].hi` | `[sp+172]` | `[sp+52]` (L77) | `[sp+68]` (L71) | 32 |
| `t.d[1].hi` | `[sp+180]` | `[sp+48]` (L79) | `[sp+60]` (L73) | 32 |
| `t.d[2].hi` | `[sp+188]` | `[sp+44]` (L82) | `[sp+56]` (L76) | 32 |
| `t.d[3].hi` | `[sp+196]` | `[sp+40]` (L85) | `[sp+52]` (L79) | 32 |
| `t.d[4].hi` | `[sp+204]` | `[sp+36]` (L88) | `[sp+48]` (L82) | 32 |
| `t.d[5].hi` | `[sp+212]` | register `r6` | `[sp+8]` (L85) | 32 |
| `t.d[6].hi` | `[sp+220]` | register `r5` | `[sp+4]` (L88) | 32 |
| `t.d[7].hi` | `[sp+228]` | register `r3` | register `r6` | 32 (not spilled) |
| `t.d[8].hi` | `[sp+236]` | register `r2` | register `r3` | 0 (canonical) |

- **`clang-18 -O2` total:** **14 unmodified raw halves (56 B, 425 non-trivial secret bits)** at `[sp+0..52]`; remaining 11 outside slots (`[sp+56..92, 312]`) hold pointers/flags/overflow/inlined `get_b66` scratch.
- **`clang-18 -O3` total:** **16 unmodified raw halves (64 B, 489 non-trivial secret bits = 93.9% of the 521-bit secret)** at `[sp+4..60, 68]`; remaining 8 outside slots (`[sp+64, 72, 76, 80, 84, 88, 92, 312]`) hold pointers/flags/overflow/`volatile` mask.
- **Failure path (`!valid`):** `p521_scalar_set_b66(&t, adaptor_secret66, &overflow)` and the spill sequence execute unconditionally before `secp256k1_memczero(sig132, 132, !valid)`, and no instruction on the failure path overwrites `[sp+0..52]` (`-O2`) or `[sp+4..60, 68]` (`-O3`).
- **Clean controls (0 `t.d[0..8]` halves spilled in `secp521r1_adaptor_adapt`):**
  - `clang-18 -O1` (`sub sp, #244`, clears `[sp+24..239]`): inlines `p521_scalar_set_b66_seckey` as a rolled loop; only 7 metadata/flag slots outside `[sp+24..239]`.
  - `clang-18 -Os` (`sub sp, #244`, clears `[sp+24..239]`): keeps `p521_scalar_set_b66_seckey` out-of-line (`bl p521_scalar_set_b66_seckey` at L38); 0 secret limb spills.
  - `arm-none-eabi-gcc 13.2.1` (`-O1`, `-O2`, `-O3`, `-Os`): keeps `p521_scalar_set_b66_seckey` out-of-line across all four optimization levels; 0 secret limb spills in `secp521r1_adaptor_adapt`.

## Key epilogue excerpt (`clang-18 -O3`)
```asm
  294:  add   r6, sp, #240            @ &z
  295:  movs  r4, #72
  296:  mov   r0, r6
  297:  mov   r1, r4
  298:  bl    __aeabi_memclr8         @ clears [sp+240..311]
  301:  add   r6, sp, #168            @ &t
  304:  bl    __aeabi_memclr8         @ clears [sp+168..239]
  307:  add   r6, sp, #96             @ &s
  310:  bl    __aeabi_memclr8         @ clears [sp+96..167]
  314:  add   sp, #316                @ [sp+4..60, 68] (16 raw t halves) untouched
  315:  pop   {r4, r5, r6, r7, pc}
```
