# Evidence: Cortex-M0 clang-18 `-O2`/`-O3` raw `factor` scalar spills in `secp521r1_ec_seckey_tweak_mul`

## Toolchain and pinned source
- **Repository / commit:** `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Primary compiler:** `Ubuntu clang version 18.1.3 (1ubuntu1)` (`--target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb -g0`)
- **Control compiler:** `arm-none-eabi-gcc (15:13.2.rel1-2) 13.2.1 20231009` (`-mcpu=cortex-m0 -mthumb -g0`)
- **DWARF check:** `arm-none-eabi-readelf -S secp521r1_21x25_O3.o | grep -i debug` and `secp521r1_9x58_O3.o` -> **0 DWARF sections**

## Reproducer commands
```sh
# Primary (default 21x25; add -DUSE_FORCE_WIDEMUL_INT128_STRUCT=1 for 9x58; replace -O3 with -O1, -O2, -Os)
clang-18 --target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb -g0 -O3 -S \
  -isystem /usr/include/newlib -Iinclude -Isrc -Ip521/include -Ip521/src \
  -DENABLE_MODULE_EXTRAKEYS=1 -DENABLE_MODULE_SCHNORRSIG=1 \
  -DENABLE_MODULE_HD=1 -DENABLE_MODULE_SILENTPAYMENTS=1 \
  p521/src/secp521r1.c -o secp521r1_21x25_O3.s

# GCC 13.2.1 control (-O2)
arm-none-eabi-gcc -mcpu=cortex-m0 -mthumb -g0 -O2 -S \
  -Iinclude -Isrc -Ip521/include -Ip521/src \
  -DENABLE_MODULE_EXTRAKEYS=1 -DENABLE_MODULE_SCHNORRSIG=1 \
  -DENABLE_MODULE_HD=1 -DENABLE_MODULE_SILENTPAYMENTS=1 \
  p521/src/secp521r1.c -o secp521r1_21x25_gcc_O2.s
```

## Cleared buffers (`clang-18 -O2` and `-O3`, identical on both `21x25` and `9x58`)
Frame: `push {r4, r5, r6, r7, lr}` (20 B) + `sub sp, #252` (252 B) = **272 B**.  
Two `__aeabi_memclr8` calls wipe 144 bytes (`[sp+96..239]`):
- `sec`: `[sp+96..167]` (72 B)
- `factor`: `[sp+168..239]` (72 B; little-endian `factor.d[i].lo` at `168 + 8*i`, `factor.d[i].hi` at `172 + 8*i`)

## Exact raw `factor.d[0..8]` spill map outside `[sp+96..239]` (never overwritten before return)
Clang hoists and inlines `p521_scalar_is_zero(&factor)` across `bl p521_scalar_mul` (L192 at `-O2`, L193 at `-O3`), overwriting the earlier `sec` spills in `[sp+12..60]` with 15 unmodified raw 32-bit halves of `factor` in `[sp+4..60]` (and overwriting `[sp+64]` with `overflow` from `[sp+92]`):

| `factor` limb half | Source in `factor` | Spill slot (outside `[sp+96..239]`) | `-O2` line | `-O3` line | Canonical secret bits |
|---|---|---|---:|---:|---:|
| `factor.d[2].lo` | `[sp+184]` | `[sp+4]` | L186 | L187 | 32 |
| `factor.d[3].lo` | `[sp+192]` | `[sp+8]` | L184 | L185 | 32 |
| `factor.d[4].lo` | `[sp+200]` | `[sp+12]` | L182 | L183 | 32 |
| `factor.d[5].lo` | `[sp+208]` | `[sp+16]` | L180 | L181 | 32 |
| `factor.d[6].lo` | `[sp+216]` | `[sp+20]` | L178 | L179 | 32 |
| `factor.d[7].lo` | `[sp+224]` | `[sp+24]` | L176 | L177 | 32 |
| `factor.d[8].lo` | `[sp+232]` | `[sp+28]` | L174 | L175 | 9 |
| `factor.d[1].hi` | `[sp+180]` | `[sp+32]` | L171 | L172 | 32 |
| `factor.d[2].hi` | `[sp+188]` | `[sp+36]` | L169 | L170 | 32 |
| `factor.d[3].hi` | `[sp+196]` | `[sp+40]` | L167 | L168 | 32 |
| `factor.d[4].hi` | `[sp+204]` | `[sp+44]` | L165 | L166 | 32 |
| `factor.d[5].hi` | `[sp+212]` | `[sp+48]` | L163 | L164 | 32 |
| `factor.d[6].hi` | `[sp+220]` | `[sp+52]` | L161 | L162 | 32 |
| `factor.d[7].hi` | `[sp+228]` | `[sp+56]` | L159 | L160 | 32 |
| `factor.d[8].hi` | `[sp+236]` | `[sp+60]` | L157 | L158 | 0 (canonical) |

- **Totals outside `[sp+96..239]` (`-O2` and `-O3`, both `21x25` and `9x58`):** **15 unmodified raw halves of `factor` (60 B)** = **14 non-zero halves / 425 non-trivial secret bits** (`81.6%` of the 521-bit tweak scalar); only `factor.d[0].lo`, `factor.d[0].hi`, and `factor.d[1].lo` remain in registers (`r6, r4, r5`).
- **Remaining 10 outside slots (`[sp+64..92, 244, 248]`):** `overflow` flags, `ret`, pointers (`&sec`, `&factor`, `seckey66`), `1` constant, `volatile` cmov flag `[sp+248]`.
- **Clean controls (0 raw `factor` or `sec` halves spilled):**
  - `clang-18 -O1` (`21x25` and `9x58`, `sub sp, #172`, clears `sec=[sp+16..87]` and `factor=[sp+88..159]`): 6 metadata/flag slots outside cleared buffers, **0 secret limb spills**.
  - `clang-18 -Os` (`21x25` and `9x58`, `sub sp, #164`, clears `sec=[sp+16..87]` and `factor=[sp+88..159]`): 5 metadata/flag slots outside cleared buffers, **0 secret limb spills**.
  - `arm-none-eabi-gcc 13.2.1 -O2` (`21x25`, `sub sp, sp, #172`): 5 metadata/pointer slots outside cleared buffers, **0 secret limb spills**.
