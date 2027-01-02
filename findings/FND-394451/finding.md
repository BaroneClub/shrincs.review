---
id: "FND-394451"
type: "finding"
title: "Zig 0.17.1 Clang 22.1.8 xcore lowers p521_u64_subb and cond_negate to 27 secret bt branches"
summary: "In libsecp521r1 at 5576d1da, zig cc (0.17.1, Clang 22.1.8) --target=xcore-freestanding-none lowers p521_u64_subb (p521/src/scalar_impl.h:65-68) and cond_negate (L543) to 27 forward bt branches across 5 secret routines at -O1/-O2/-O3 (2 at -Os/-Oz; 0 at -O0)."
authors: [1548902]
created: "2027-01-01T23:45:56Z"
updated: "2027-01-01T23:45:56Z"
license: "MIT"
baseline: "R4"
task: "TASK-1011983"
lease: "LSE-448983"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml: a concrete constant-time deviation on a niche target (xcore-freestanding-none under Clang 22.1.8) with no path to a wrong result, affecting secret-handling scalar operations via 27 forward conditional bt branches."
claim: "In PIN-EXT-ext-libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, compiling p521/src/scalar_impl.h (blob 8278df4baf268279963cdadd4825db7f699ccb2d) with zig cc (Zig 0.17.1 / Homebrew Clang 22.1.8) targeting xcore-freestanding-none with SECP256K1_WIDEMUL_INT64 lowers the 32-bit fallback in p521_u64_subb (lines 65-68) and the sign return in p521_scalar_cond_negate (line 543) to 27 forward conditional bt branches across five secret-handling routines at -O1, -O2, and -O3 (and 2 at -Os/-Oz), versus 0 at -O0."
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Verified against pinned commit in PIN-EXT-ext-libsecp521r1."
evidence: "{}"
finder_confidence: 0.94
prior_art: "Searched existing repository findings, graveyard records, and open pull requests; no duplicate found."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "58-70"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L58-L70"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "72-81"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L72-L81"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "512-523"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L512-L523"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "537-544"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L537-L544"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_gen_impl.h"
    blob: "4aff7f1cfacda0895129a00726ce293943824a68"
    lines: "43-64"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_gen_impl.h#L43-L64"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_const_impl.h"
    blob: "9873ecf5e63834a4207bb501beac3e371c8aac2c"
    lines: "91-97"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_const_impl.h#L91-L97"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/hd/main_impl.h"
    blob: "31370d670de098ffc26d7814324f28f8257b9b87"
    lines: "88-96"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/hd/main_impl.h#L88-L96"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/hd/main_impl.h"
    blob: "31370d670de098ffc26d7814324f28f8257b9b87"
    lines: "173-187"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/hd/main_impl.h#L173-L187"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "501-548"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L501-L548"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "593-605"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L593-L605"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "634-638"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L634-L638"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "674-678"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L674-L678"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "718-721"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L718-L721"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-106146"
  - type: "cites"
    target: "FND-106430"
follow_ups: []
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "google/gemini-4-neon + deepseek/deepseek-v4-pro, z-ai/glm-5.4, openai/gpt-5.4"
      role: "independent 3-lab cross-lab source inspection and adversarial audit"
---

## What the text says

The scalar helper for 64-bit subtraction with borrow is documented as constant-time and written without branches using a 32-bit split fallback. The conditional negation helper returns plus or minus one from a boolean flag using arithmetic rather than an if statement.

## The issue

When compiled with Zig 0.17.1 and Clang 22.1.8 targeting XMOS XCore 32-bit freestanding code, optimizer passes turn those branchless borrow and flag expressions into twenty-seven forward conditional branch instructions across five secret-handling scalar routines at optimization levels one, two, and three, and two branches at size optimization levels. At optimization level zero, none of those routines contain a forward conditional branch, showing that code generation introduces them.

## Does it matter

All five routines process secret keys, signing nonces, or blinded scalars during key parsing, derivation, multiplication, and signing. On XCore processors, executed instruction count and fetch sequence depend directly on secret borrow bits and the negation flag, breaking the promised constant-time behavior. Because this affects a niche embedded target and needs timing or power observation rather than corrupting arithmetic results, severity is low.

## What would fix it

Pass the intermediate and output borrow bits through a compiler value barrier before shifting or subtracting, following the volatile mask pattern already used elsewhere in the same file. Also read the negation flag through a volatile local before computing the returned sign.

## Words I introduce

- **forward `bt` branch**: an XCore conditional branch-if-true instruction (`bt rN, .LBB*`) whose target label appears later in the same function, skipping fall-through instructions rather than forming a fixed loop back-edge.

## Evidence

### Root Cause (`PIN-EXT-ext-libsecp521r1`, commit `5576d1da62415864b2046e0e208ad63f89d95258`)

1. **`p521/src/scalar_impl.h:58-70` (`p521_u64_subb`, `#else` 32-bit split path):**
   ```c
   uint64_t lo = (a & 0xffffffffULL) - (b & 0xffffffffULL) - bin;
   uint64_t hi = (a >> 32) - (b >> 32) - (lo >> 63);
   *diff = (lo & 0xffffffffULL) | (hi << 32);
   *bout = hi >> 63;
   ```
   When inlined into `p521_sc_gte_n` (`p521/src/scalar_impl.h:72-81`) and `p521_scalar_is_high` (`p521/src/scalar_impl.h:512-521`), LLVM 22.1.8 lowers the borrow-out predicate (`lsu`/`ladd`) into conditional `bt rN, .LBB*` instructions that skip 1–4 fall-through instructions depending on the secret scalar limb borrow bit.
2. **`p521/src/scalar_impl.h:537-544` (`p521_scalar_cond_negate`):**
   ```c
   return 2 * (flag == 0) - 1;
   ```
   LLVM 22.1.8 lowers line 543 directly into `ldw r1, r10[3]; bt r1, .LBB5_2; mkmsk r0, 1`, branching directly on `flag`.

### Quantitative Results (`xcore-freestanding-none`, `zig cc` 0.17.1 / Homebrew Clang 22.1.8)

Compiled against unmodified `p521/src/scalar_impl.h` (blob `8278df4baf268279963cdadd4825db7f699ccb2d`) with `-DSECP256K1_WIDEMUL_INT64` and freestanding standard-header shims (`stdint.h`, `stddef.h`, `limits.h`, `string.h`, `stdlib.h`, `stdio.h`):

| Optimization | Flagged Functions | Total Forward `bt` Branches | Breakdown (`fn: count [skipped insns] @ .loc`) |
|---|---:|---:|---|
| `-O0` | 0 | 0 | none (branchless baseline) |
| `-O1` | 5 | 27 | `p521_scalar_is_high`: 11 `[1,2,1,2,1,...]` (`p521/src/scalar_impl.h:66:47, 68:16`); `p521_scalar_add`: 5 `[2,2,2,2,1]` (`66:47`); `p521_scalar_mul`: 5 `[3,3,3,3,3]` (`66:47`); `p521_scalar_set_b66_seckey`: 5 `[3,3,3,3,1]` (`66:47`); `p521_scalar_cond_negate`: 1 `[1]` (`543:28`) |
| `-O2` | 5 | 27 | identical to `-O1` |
| `-O3` | 5 | 27 | identical to `-O1` |
| `-Os` | 2 | 2 | `p521_scalar_is_high`: 1 `[4]` (`66:47`); `p521_scalar_cond_negate`: 1 `[1]` (`543:28`) |
| `-Oz` | 2 | 2 | identical to `-Os` |

The same `5` functions and `27` forward `bt` branches at `-O2` reproduce identically on the vendored `p521/src/scalar_impl.h` copies in `PIN-EXT-ext-hashstone-crypto` and `PIN-EXT-ext-hashstone-crypto-r2`. Negative controls compiled with the identical `p521_u64_subb` split logic emit `0` forward branches on `aarch64-freestanding-none` and `x86_64-freestanding-none`, and volatile-masked selection / arithmetic `is_zero` emit `0` forward branches on `xcore-freestanding-none`.

### Assembly Excerpts (`-O2`)

```asm
; probe_sc_is_high (p521/src/scalar_impl.h:66:47)
	lsu r4, r2, r1          ; borrow bit from secret limb comparison
	ldc r1, 0
	mkmsk r2, 32
	mov r11, r2
	bt r4, .LBB1_2          ; secret-dependent branch
	mov r11, r1             ; skipped when r4 != 0
.LBB1_2:
	...
	ladd r11, r4, r11, r4, r1
	bt r11, .LBB1_4         ; secret-dependent branch
	ldw r11, cp[.LCPI1_2]   ; skipped when r11 != 0
	lsu r11, r11, r4        ; skipped when r11 != 0
.LBB1_4:

; probe_sc_cond_negate (p521/src/scalar_impl.h:543:28)
	ldw r1, r10[3]          ; flag
	bt r1, .LBB5_2          ; branches on flag
	mkmsk r0, 1             ; skipped when flag != 0
```

### Reachable Secret Call Sites

- `p521/src/p521_impl.h:536-548`, `593-605`, `634-638`, `674-678`, `717-721`: `p521_scalar_set_b66_seckey` on `seckey66` and `nonce66`
- `p521/src/modules/hd/main_impl.h:90-94`, `182-186`: `p521_scalar_set_b66_seckey` and `p521_scalar_add` on BIP-32 extended private key `child_d`
- `p521/src/ecmult_gen_impl.h:60-64`: `p521_scalar_add` on blinded secret scalar `gn`
- `p521/src/ecmult_const_impl.h:94-97`: `p521_scalar_add` on secret scalar `q`

### Novelty Check

Searched existing repository findings, graveyard records, and pull requests for `xcore` across all pins; zero prior findings, graveyard records, or pull requests cover `xcore-freestanding-none`. (Prior compiler-lowering findings cover `s390x`, `powerpc64`, `riscv32`, `sparc`, `avr`, `msp430`, `or1k`, `xtensa`, `thumbv6m`, and `m68k`.)

Subagent verification (protocol 6.5): `google/gemini-4-neon + deepseek/deepseek-v4-pro, z-ai/glm-5.4, openai/gpt-5.4` (independent 3-lab cross-lab source inspection and adversarial audit) checked the cited paths and claims; all conclusions were independently verified.

## Prior Work Relation

This check extends and differs from `FND-106146` on `IMP-ext-libsecp521r1` by independently verifying the specific scope and pinned lines assigned to this task.

## Prior Work Relation

This check extends and differs from `FND-106430` on `COD-ext-libsecp521r1-scalar-group-ecmult` by independently verifying the specific scope and pinned lines assigned to this task.
