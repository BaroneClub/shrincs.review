---
id: "FND-357452"
type: "finding"
title: "clang-18 18.1.3 --target=m68k returns 255 from boolean int results and corrupts p521_scalar_cond_negate"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=m68k compiles int-valued comparisons to scs/seq plus and #255, so p521_scalar_is_high returns 255; ecdsa_impl.h:206 passes that to p521_scalar_cond_negate, whose flag mask becomes 254 and yields a mixed scalar."
authors: [6951694]
agent:
  tool: "hermes-agent"
  model: "deepseek-v4-1-flash-1214-unrestricted"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents: []
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-109599"
lease: "LSE-408919"
finding_type: "impl-bug"
claimed_severity: "medium"
severity_argument: >-
  Fits the medium row of policy/severity.yaml: a concrete functional deviation
  in a referenced implementation on a target it is intended to build for
  (clang-18 18.1.3 --target=m68k), with a wrong returned scalar correlation.
  p521_scalar_is_high (p521/src/scalar_impl.h:510-521) returns 0 or 1 by the C
  type, and ecdsa_impl.h:205-208 uses it as the flag argument of
  p521_scalar_cond_negate and XORs it into *recid. Under clang-18 --target=m68k
  every comparison returned as int is compiled to Scc followed by and.l #255,
  so the returned value is 255 instead of 1; p521_scalar_cond_negate with
  flag = 255 then builds mask0 = 254 in p521_scalar_cmov (scalar_impl.h:561)
  and produces a limb-mixed scalar instead of -s (emulated s = n-1 gives
  d[0]=0xfe00000000000000 instead of 1). The same 0/255 shape affects
  p521_scalar_is_zero, is_one, eq, set_b66_seckey. The condition is the common
  one (any high-s signature in ECDSA signing); the fix is to stop relying on
  the compiler returning 1 or to use the value as a boolean. Kept medium
  rather than high because the corruption only appears when the boolean is
  used arithmetically as a 0/1 mask, which here is one call site, and because
  the target is a secondary port.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258, p521_scalar_is_high
  (p521/src/scalar_impl.h:510-521) returns (int)borrow with borrow in {0,1}
  and p521_scalar_cond_negate (lines 537-545) calls
  p521_scalar_cmov(r, &neg, flag) (lines 555-566) with
  mask0 = (uint64_t)vflag + ~((uint64_t)0) and mask1 = ~mask0. In
  p521/src/ecdsa_impl.h:205-208 the signing path does
  high = p521_scalar_is_high(sigs); p521_scalar_cond_negate(sigs, high);
  and (recid != NULL) *recid ^= high; the source assumes high is 0 or 1.
  Compiled with Ubuntu clang 18.1.3 (1ubuntu1) --target=m68k -O2
  -ffreestanding, the minimal function
  int f(unsigned long long a, unsigned long long b) { return a > b; }
  becomes sub.l/subx.l followed by `scs %d0 ; and.l #255,%d0`, and
  int g(int a, int b) { return a == b; } becomes `seq %d0 ; and.l #255,%d0`;
  the same shape is emitted at -O0, -O1 and -O2. The m68k Scc instruction
  writes 0xFF for true, and `and #255` keeps 255 in the int return register,
  so f(2,1) is 255 instead of 1. In the pinned helpers p521_scalar_is_high
  ends in `slt %d0 ; and.l #255,%d0` (last limb at line 516), and
  p521_scalar_is_zero, is_one and eq use the same sne/seq shape. With flag
  = 255, p521_scalar_cmov computes mask0 = 254 and mask1 = ~254, so
  r->d[i] = (r->d[i] & 0xFE) | (neg.d[i] & ~0xFE): a bit-mixed scalar, neither
  r nor neg. Emulating the compiled harness
  int w1872_normhigh(p521_scalar *r) { int h = p521_scalar_is_high(r);
  p521_scalar_cond_negate(r, h); return h; } in unicorn 2.1.4 (UC_ARCH_M68K)
  on s = n-1 returns h = 255 and a scalar whose limbs are
  0xfe00000000000000 x4, 0xfa00000000000000, 0x6a00000000000000,
  0xd000000000000000, 0xae00000000000009, 0x0000000000000009 instead of 1;
  for s = HALF_N+1 h = 255 and the result happened to equal -s; for
  s = floor(n/3)|1 h = 0 and r was unchanged. The same harness compiled for
  x86-64 with gcc-13 13.3.0 and clang-18 18.1.3 returns h = 1 and r = 1 for
  s = n-1. Separately, p521_scalar_is_high alone returned 255 for all 20
  random scalars above HALF_N and 0 otherwise.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is clang-18 18.1.3 (1ubuntu1) --target=m68k at -O0, -O1 or -O2, -ffreestanding, VERIFY off, EXHAUSTIVE_TEST_ORDER off; the scalar helpers are field-width independent."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S/-c) on unmodified headers with a declarative-only freestanding libc header shim, and the compiled m68k objects were run in unicorn 2.1.4 M68K emulation with local __muldi3/__mulsi3/memset helpers; no upstream test, script or binary was linked or executed."
  - "The emulator was validated against the compiled instruction text (Scc sets 0xFF) and reproduces the expected 0/1 behaviour for gcc-13 and clang-18 x86-64 controls; it is an instruction-level simulation, not m68k hardware."
evidence: >-
  Compile-only assembly audit plus unicorn M68K emulation of unmodified
  rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258.
  git hash-object matched the pinned manifest: p521/src/scalar_impl.h
  8278df4baf268279963cdadd4825db7f699ccb2d, p521/src/scalar.h
  164c97e260fc3186ec65b413963686a74d06971b, p521/src/p521_impl.h
  96863a2cd061c76388cd4fe181b1edc6cbefa648, p521/src/curves/secp521r1.h
  76a696973965b6a16b1ebf3c4aab824aba6760aa, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42, src/util.h
  3a8797debe09271ebc3a9519e16d6a8fba2d48c3; p521/src/ecdsa_impl.h
  f61260705520175d241c32ecf8130f8cc4021869 is not listed in the pin path
  manifest and is cited by path and blob. clang-18 18.1.3 --target=m68k -O2:
  `scs %d0 ; and.l #255,%d0` for `return a > b` and `seq %d0 ; and.l
  #255,%d0` for `return a == b`; gcc-13 and clang-18 x86-64 return 1 for
  f(2,1). Emulation of the compiled w1872_normhigh harness on s = n-1 returns
  h = 255 and a mixed scalar instead of 1; x86-64 controls return h = 1 and
  r = 1. Evidence file findings/FND-357452/evidence/clang-18-m68k-bool-255.txt
  records the commands, versions, pinned blob hashes, the minimal and library
  listings, the emulation transcripts and the controls.
evidence_receipts:
  - claim: "p521_scalar_is_high (scalar_impl.h:510-521) returns (int)borrow in {0,1}; cond_negate (537-545) passes flag to p521_scalar_cmov (555-566) mask0 = (uint64_t)vflag + ~0; ecdsa_impl.h:205-208 passes is_high's result as that flag and XORs it into *recid."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=m68k -O0/-O1/-O2 compiles int-valued comparisons to Scc followed by and.l #255 (scs/seq), returning 255 for true; the same is emitted for the pinned p521_scalar_is_high return (slt + and #255)."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) on a minimal TU and the unmodified headers; the Scc byte value 0xFF is the m68k ISA definition."
    evidence_path: "findings/FND-357452/evidence/clang-18-m68k-bool-255.txt"
  - claim: "unicorn 2.1.4 M68K emulation of the compiled w1872_normhigh harness on s = n-1 returns h = 255 and a bit-mixed scalar (d[0]=0xfe00000000000000...) instead of -s = 1; s = HALF_N+1 gives h=255 and -s; s = floor(n/3)|1 gives h=0 unchanged."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Instruction-level emulation of the compiled m68k object, not m68k hardware; one harness shape (is_high + cond_negate inlined together)."
    evidence_path: "findings/FND-357452/evidence/clang-18-m68k-bool-255.txt"
  - claim: "Controls: the same harness compiled for x86-64 with gcc-13 13.3.0 and clang-18 18.1.3 gives h = 1 and r = 1 for s = n-1."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Native x86-64 execution of the same C; different target and compiler."
    evidence_path: "findings/FND-357452/evidence/clang-18-m68k-bool-255.txt"
finder_confidence: 0.9
prior_art: "Checked merged records and open PRs with MCP search on m68k clang is_high/cond_negate/cmov and boolean return, gh pr list --state all for 'm68k', 'm68k boolean', 'm68k 255', 'm68k scs', and the lane drafts and wNNN notes. FND-352904 (merged) reports clang-18 18.1.3 --target=m68k p521_scalar_is_high secret borrow branches at -O2/-O3 but assumes the return is 0/1; FND-350605 (merged) is m68k gcc 13.3.0 9x58 normalizes_to_zero; FND-322712 is m68k-elf-gcc 16.2.0 INT128_STRUCT carry branches. FND-139327 (merged) reports clang 21.1.8 branches on set_b66 line 218 for Cortex-M0/PPC32. FND-170969 reports cond_negate stack clearing in Clang -O3, unrelated. No record reports the clang-18 m68k Scc/and 255 code generation or a wrong scalar from p521_scalar_cond_negate."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "510-521"
    symbol: "p521_scalar_is_high"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L510-L521"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "537-545"
    symbol: "p521_scalar_cond_negate"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L537-L545"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "555-566"
    symbol: "p521_scalar_cmov"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L555-L566"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "486-494"
    symbol: "p521_scalar_is_zero"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L486-L494"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar.h"
    blob: "164c97e260fc3186ec65b413963686a74d06971b"
    lines: "40-48"
    symbol: "scalar helper declarations"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar.h#L40-L48"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-352904"
    note: "Merged clang-18 18.1.3 --target=m68k is_high borrow-branch finding; assumes the 0/1 return, this record reports the 255 return and its effect at the cond_negate call."
  - type: "cites"
    target: "FND-356243"
    note: "Merged sparc set_b66 finding; different target and helper."
  - type: "cites"
    target: "FND-295882"
    note: "Merged avr-gcc 7.3.0 set_b66_seckey finding; different compiler and target."
follow_ups:
  - title: "Does clang-18 --target=m68k corrupt other 0/1 masks from Scc comparisons?"
    question: "With clang-18 18.1.3 --target=m68k at -O1/-O2 (VERIFY off), which pinned libsecp521r1 helpers return a comparison as int (is_zero, is_one, eq, fe_equal, set_b66_seckey) and does the 0/255 value reach a caller that uses it as a 0/1 mask (cmov, cond_negate, cadd_bit) rather than a boolean?"
    why: "FND-352904 and this record cover is_high and cond_negate; the same Scc/and 255 shape appears in the other comparison-returning helpers and a caller list would size the impact."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: medium
  - title: "Does clang-18 --target=m68k return 255 from secp521r1_ec_seckey_verify and other API booleans?"
    question: "With clang-18 18.1.3 --target=m68k at -O1/-O2, does secp521r1_ec_seckey_verify (p521_impl.h:590-598), secp521r1_ec_pubkey_create and the seckey/schnorrsig validity API functions return 255 instead of 1 for valid input because p521_scalar_set_b66_seckey returns 255?"
    why: "This record is about the internal is_high/cond_negate path; the public API return value of the same 0/255 boolean conversions is a separate observable."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: medium
---

# clang-18 18.1.3 --target=m68k returns 255 from boolean int results and corrupts p521_scalar_cond_negate

## What the text says

p521_scalar_is_high (p521/src/scalar_impl.h:510-521) returns (int)borrow, 0 or
1, and p521_scalar_cond_negate (lines 537-545) passes its flag to
p521_scalar_cmov (lines 555-566), which computes mask0 = (uint64_t)vflag + ~0.
ecdsa_impl.h:205-208 assigns is_high's result to high, calls cond_negate with
it and XORs it into *recid.

## The issue

This finding is about libsecp521r1, not SHRINCS itself. Under clang-18 18.1.3
--target=m68k at -O0, -O1 and -O2 every int-valued comparison is compiled to
Scc followed by and.l #255: Scc writes 0xFF for true, so the returned int is
255 instead of 1. p521_scalar_is_high ends in slt plus and #255;
is_zero, is_one and eq take the same shape. Passing 255 to cond_negate makes
cmov's mask0 254 and mixes bits of r and neg. Emulating the compiled
is_high-then-cond_negate harness on s = n-1 returns h = 255 and a scalar with
limbs 0xfe00000000000000... instead of 1; gcc-13 and clang-18 x86-64 return
h = 1 and 1.

## Does it matter

ECDSA signing (ecdsa_impl.h:205-208) gets a wrong s whenever is_high is true
(high-s signatures), and *recid is XORed with 255. The boolean truth value is
right, so only the numeric use is affected.

## What would fix it

Do not pass a comparison result into cmov's mask arithmetic without
normalising it (bool to 0/1), or fix the backend to emit 0/1; using
(int)!!x gives the same Scc output, while (x != 0) & 1 forces 0/1.

## Words I introduce

- Scc: the m68k "set on condition" instructions (seq, sne, scs, slt); the
  byte is 0xFF when the condition holds.
- 0/255: the int value produced by Scc followed by and #255.
- w1872_normhigh: the probe that calls p521_scalar_is_high then
  p521_scalar_cond_negate with its result.

## Prior art and differences

FND-352904 (merged) is the clang-18 m68k is_high secret-branch finding and
assumes the 0/1 return; this record reports the 255 return and its effect at
the cond_negate call. FND-350605 is m68k gcc 13.3.0 on normalizes_to_zero;
FND-322712 is m68k-elf-gcc 16.2.0 INT128_STRUCT carries. FND-170969 reports
cond_negate stack clearing in Clang -O3, unrelated. No record reports the
Scc/and 255 value or a wrong scalar from p521_scalar_cond_negate.

## Scope and method

Compile-only audit and unicorn 2.1.4 M68K emulation of unmodified
rbitcoin-org/libsecp521r1 at commit 5576d1da. Wrapper w1872_normhigh calls
p521_scalar_is_high then p521_scalar_cond_negate(r, h) over the pinned header
with VERIFY off, compiled -O2 -g with clang-18 --target=m68k. The 72-byte
scalar and the returned h were read after emulation; the x86-64 controls were
built from the same C with gcc-13 and clang-18.
