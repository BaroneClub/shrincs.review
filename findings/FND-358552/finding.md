---
id: "FND-358552"
type: "finding"
title: "clang-18 18.1.3 --target=m68k: p521_ecmult_const_table_get passes flag 255 to p521_fe_impl_cmov"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=m68k compiles (int)(m == index) at ecmult_const_impl.h:52-53 to seq and and #255; p521_ecmult_const_table_get passes flag 255 to p521_fe_impl_cmov, whose mask0 becomes 254, so table selection returns bit-mixed coordinates for index 1..15."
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
task: "TASK-109958"
lease: "LSE-410168"
finding_type: "impl-bug"
claimed_severity: "medium"
severity_argument: >-
  Fits the medium row of policy/severity.yaml: a concrete functional deviation
  in a referenced implementation on a target it is intended to build for
  (clang-18 18.1.3 --target=m68k). p521_ecmult_const_table_get is the
  constant-time digit lookup of p521_ecmult_const, and on this build the
  selected coordinates are bit-mixed for every table index 1..15, so
  p521_ecmult_const returns a wrong point. Kept medium rather than high
  because the target is a secondary 32-bit port.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258, p521_ecmult_const_table_get
  (p521/src/ecmult_const_impl.h:41-58) scans pre[0..15] and at lines 52-53
  calls p521_fe_cmov(&r->x, &pre[m].x, (int)(m == index)) and
  p521_fe_cmov(&r->y, &pre[m].y, (int)(m == index)). p521_fe_impl_cmov
  (p521/src/field_21x25_impl.h:262-272; same shape in field_9x58_impl.h:
  339-349) computes mask0 = (uint32_t)vflag + ~((uint32_t)0), mask1 = ~mask0
  and assumes flag is 0 or 1 (VERIFY_CHECK is off). Compiled with Ubuntu
  clang 18.1.3 (1ubuntu1) --target=m68k -O1/-O2/-O3 -ffreestanding
  -fno-builtin -DSECP521R1_BUILD -DSECP256K1_BUILD (VERIFY off, 21x25
  default), the minimal function int h(int m, int i) { return (int)(m == i);
  } becomes sub.l/sub seq and.l #255, so h(2,2) is 255 instead of 1 (x86-64
  gcc-13 and clang-18 controls return 1). In p521_ecmult_const_table_get the
  -O2 loop body is sub.l %d6,%d0 ; seq %d0 ; and.l #255,%d3 before the
  jsr p521_fe_impl_cmov for both r->x and r->y. With flag = 255,
  mask0 = 0x000000FE and mask1 = 0xFFFFFF01, so the selected limb is
  (pre[0].limb & 0xFE) | (pre[index].limb & ~0xFE), a bit-mixed value.
  Emulating the compiled wrapper w1880_tg_run(pre, bits, r) in unicorn 2.1.4
  (UC_ARCH_M68K) with pre = the 16 odd multiples G..31G and bits = 0x10 |
  index (negative = 0): index 0 selects pre[0] correctly, while index 1, 2,
  5 and 15 return x and y different from pre[index] in all 21 limbs and
  exactly equal to the mask0=254 formula above (example x limb 0: index 1
  gives 0x37ad67 vs pre[1] 0x37ad7d; index 15 gives 0x16a8867 vs pre[15]
  0x16a8803). The -O1 and -O3 objects give the same result. p521_ecmult_const
  calls table_get for each 5-bit digit at lines 103 and 112.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is clang-18 18.1.3 (1ubuntu1) --target=m68k at -O1, -O2 or -O3, -ffreestanding -fno-builtin, VERIFY off, default 21x25 (SECP256K1_WIDEMUL_INT64) field representation; the same seq/and #255 flag appears in the 9x58 object."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S/-c) on unmodified headers with a declarative-only freestanding libc header shim, and the compiled m68k objects were run in unicorn 2.1.4 M68K emulation with local memcpy/memset/__mulsi3 helpers; no upstream test, script or binary was linked or executed."
  - "The emulator was validated against the compiled instruction text and against x86-64 gcc-13 and clang-18 controls for the same source; it is an instruction-level simulation, not m68k hardware."
evidence: >-
  Compile-only assembly audit plus unicorn 2.1.4 M68K emulation of unmodified
  rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258.
  git hash-object matched the pinned manifest: p521/src/ecmult_const_impl.h
  9873ecf5e63834a4207bb501beac3e371c8aac2c, p521/src/field_21x25_impl.h
  0ba766e7357c1d18aebd5e841677ca7de5f9924e, p521/src/field_9x58_impl.h
  9add48b40288726187fb58d64249f0a3587b246b, p521/src/field.h
  efe0d041af7df28dacd3845e060377612aa9033d, p521/src/field_impl.h
  9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46, p521/src/group.h
  ea63f532c92c0a352832d950a1f1f738dd79a781, p521/src/group_impl.h
  e4879a33d4acb762f2fd5531d3a1b34d925a21b7. clang-18 18.1.3 --target=m68k
  -O2: `seq %d0 ; and.l #255,%d0` for `return m == i` and `sub.l %d6,%d0 ;
  seq %d0 ; and.l #255,%d3` before the p521_fe_impl_cmov call in
  p521_ecmult_const_table_get. Emulation of the compiled w1880_tg_run returns
  bit-mixed coordinates for index 1..15 and pre[0] for index 0; x86-64
  controls return the selected table entry for all indices. Evidence file
  findings/FND-358552/evidence/clang-18-m68k-tableget-cmov.txt records the
  commands, versions, pinned blob hashes, minimal and library listings, the
  emulation transcripts and the controls.
evidence_receipts:
  - claim: "p521_ecmult_const_table_get (ecmult_const_impl.h:41-58) calls p521_fe_cmov at lines 52-53 with (int)(m == index) and p521_fe_impl_cmov (field_21x25_impl.h:262-272) computes mask0 = vflag + ~0, mask1 = ~mask0 assuming flag 0 or 1."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=m68k -O1/-O2/-O3 compiles (int)(m == index) to seq and and #255, so the flag passed to p521_fe_impl_cmov from p521_ecmult_const_table_get is 255 when the index matches."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S/-c) of a minimal TU and the unmodified headers; the Scc byte value 0xFF is the m68k ISA definition."
    evidence_path: "findings/FND-358552/evidence/clang-18-m68k-tableget-cmov.txt"
  - claim: "unicorn 2.1.4 emulation of the compiled w1880_tg_run at -O1/-O2/-O3 returns pre[index] for index 0 and the mask0=254 bit-mixed coordinates for index 1, 2, 5 and 15 in all 21 limbs; x86-64 controls return the selected table entry for all indices."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Instruction-level emulation of the compiled m68k object, not m68k hardware; a 16-entry table of odd multiples of the pinned generator and bits = 0x10 | index."
    evidence_path: "findings/FND-358552/evidence/clang-18-m68k-tableget-cmov.txt"
finder_confidence: 0.85
prior_art: "Checked merged records and open PRs with MCP search on ecmult_const_table_get, table_get flag 255 m68k, clang-18 m68k field and miscompile, gh pr list --state all --search m68k, and the lane drafts and wNNN notes. FND-173549 (merged) and FND-173690 (merged) report or1k-elf-gcc 14.2.0 and h8300-hms-gcc 3.4.6 lowering the same (int)(m == index) to secret branches (constant-time leak, correct output); FND-146763 and FND-154601 are the same branch class for clang PowerPC32 and SPARC V8; GRV-122415 is an x86-64 null on the table selection. FND-357452 (open PR) reports clang-18 m68k comparison results being 255 in p521_scalar_is_high/cond_negate. No record reports the clang-18 m68k flag 255 reaching p521_fe_impl_cmov from p521_ecmult_const_table_get or a wrong table selection on any target."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_const_impl.h"
    blob: "9873ecf5e63834a4207bb501beac3e371c8aac2c"
    lines: "41-58"
    symbol: "p521_ecmult_const_table_get"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_const_impl.h#L41-L58"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_const_impl.h"
    blob: "9873ecf5e63834a4207bb501beac3e371c8aac2c"
    lines: "51-54"
    symbol: "p521_ecmult_const_table_get scan"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_const_impl.h#L51-L54"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_21x25_impl.h"
    blob: "0ba766e7357c1d18aebd5e841677ca7de5f9924e"
    lines: "262-272"
    symbol: "p521_fe_impl_cmov"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25_impl.h#L262-L272"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "339-349"
    symbol: "p521_fe_impl_cmov"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L339-L349"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-173549"
    note: "Merged or1k-elf-gcc 14.2.0 finding on the same table scan lines: secret l.sfeq+l.bf branches with correct output; this record is the clang-18 m68k value defect (flag 255 corrupts the cmov mask) and returns wrong coordinates."
  - type: "cites"
    target: "FND-146763"
    note: "Merged clang PowerPC32 branch finding on the same table_get scan; different target, compiler and mechanism."
follow_ups:
  - title: "Do other clang-18 m68k comparison flags reach p521_fe_cmov or p521_scalar_cmov as 255?"
    question: "With clang-18 18.1.3 --target=m68k at -O1/-O2/-O3, which other pinned call sites pass a comparison result to p521_fe_cmov or p521_scalar_cmov without a 0/1 normalisation (for example ecmult_gen_impl.h:151/157, group_impl.h:800-802 or p521_scalar_cmov in scalar_impl.h:555), and do any return wrong values in the same way as p521_ecmult_const_table_get?"
    why: "This record covers (int)(m == index) in p521_ecmult_const_table_get; the same lowering can give flag 255 at other cmov call sites."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: medium
  - title: "Does p521_ecmult_const return a wrong point on clang-18 m68k for nonzero 5-bit digits?"
    question: "With clang-18 18.1.3 --target=m68k -O2, does the full p521_ecmult_const (p521/src/ecmult_const_impl.h:60-120) return a point different from q*P for secret digits whose first table index is 1..15, given that p521_ecmult_const_table_get returns bit-mixed coordinates for index 1..15?"
    why: "table_get is called at lines 103 and 112 for each 5-bit window; a full ecmult_const differential would show the size of the resulting point error."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: medium
---

# clang-18 18.1.3 --target=m68k: p521_ecmult_const_table_get passes flag 255 to p521_fe_impl_cmov

## What the text says

p521_ecmult_const_table_get (p521/src/ecmult_const_impl.h:41-58) scans the
16-entry table and calls p521_fe_cmov at lines 52-53 with (int)(m == index).
p521_fe_impl_cmov (p521/src/field_21x25_impl.h:262-272, field_9x58_impl.h:
339-349) builds mask0 = flag + ~0 and mask1 = ~mask0 and assumes flag is 0 or
1.

## The issue

Compiled by clang-18 18.1.3 --target=m68k at -O1/-O2/-O3 (VERIFY off), the
comparison (int)(m == index) becomes seq then and #255, so a matching index
passes flag 255, not 1. mask0 becomes 254 and mask1 becomes ~254, so the
selected limb is (pre[0].limb & 0xFE) | (pre[index].limb & ~0xFE): a
bit-mixed value. Emulated, index 0 returns pre[0] correctly while index 1,
2, 5 and 15 return coordinates that differ from pre[index] in all limbs.

## Does it matter

p521_ecmult_const calls table_get for every 5-bit digit (lines 103 and 112),
so on this build the constant-time multiplication selects corrupted
coordinates for any digit with index 1..15, where the source expects
pre[index]. The comparison is the table scan itself, not the is_high borrow
reported separately.

## What would fix it

Normalise the flag to 0/1 before the cmov mask arithmetic (for example
(flag & 1) or a volatile 0/1 value), or fix the backend to emit 1 for a true
comparison.

## Words I introduce

- flag 255: the int value a true m68k comparison produces after seq + and
  #255.
- bit-mixed coordinate: (pre[0].limb & 0xFE) | (pre[index].limb & ~0xFE).
- w1880_tg_run: the emulated wrapper that calls p521_ecmult_const_table_get
  on a supplied 16-entry table.

## Prior art and differences

FND-173549 (merged) and FND-173690 (merged) report or1k-elf-gcc 14.2.0 and
h8300-hms-gcc 3.4.6 lowering the same (int)(m == index) to secret branches;
those findings are constant-time leaks that still select the right entry.
FND-146763 and FND-154601 are the same branch class for clang PowerPC32 and
SPARC V8; GRV-122415 is an x86-64 null on the table selection. FND-357452
(open PR) reports clang-18 m68k comparison results being 255 in
p521_scalar_is_high and p521_scalar_cond_negate. No record reports the
clang-18 m68k flag 255 reaching p521_fe_impl_cmov from
p521_ecmult_const_table_get or a wrong table selection on any target.

## Detail and evidence

The minimal function int h(int m, int i) { return (int)(m == i); } compiled
clang-18 --target=m68k -O2 is `sub.l (12,%a6),%d0 ; seq %d0 ; and.l #255,%d0`,
so h(2,2) is 255 and h(2,3) is 0; the gcc-13 and clang-18 x86-64 controls
return 1 and 0. In the -O2 table_get object the loop body contains
`sub.l %d6,%d0 ; seq %d0 ; move.l %d0,%d3 ; and.l #255,%d3` followed by
jsr p521_fe_impl_cmov for r->x and r->y; the same shape is present at -O1 and
-O3 and in the 9x58 object.

The emulated table was the 16 odd multiples G, 3G, ..., 31G in affine
coordinates encoded as 21x25 limbs, with bits = 0x10 | index. At -O1, -O2 and
-O3 the emulator returned pre[0] for index 0 and, for index 1, 2, 5 and 15,
x and y equal to (pre[0].limb & 0xFE) | (pre[index].limb & ~0xFE) in every
limb. The x86-64 controls (gcc-13 and clang-18) return the expected entry
for all 16 indices.

## Scope and method

Compile-only audit and unicorn 2.1.4 M68K emulation of unmodified
rbitcoin-org/libsecp521r1 at commit 5576d1da. Wrapper w1880_tg_run calls
p521_ecmult_const_table_get on a caller-supplied p521_ge table and output
struct; compiled -O1/-O2/-O3 -g with clang-18 --target=m68k, VERIFY off. No
upstream test, script or binary was linked or executed.
