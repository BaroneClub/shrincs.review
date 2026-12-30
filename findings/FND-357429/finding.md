---
id: "FND-357429"
type: "finding"
title: "clang-18 18.1.3 s390x-linux-gnu lowers p521_scalar_half to a secret carry branch"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=s390x-linux-gnu (default z13, native __int128) lowers p521_scalar_half (scalar_impl.h:568-587) to a conditional carry branch at line 33 at -O2/-O3; the single site takes both ways in QEMU emulation."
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
task: "TASK-109824"
lease: "LSE-408895"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521/src/ecmult_const_impl.h:78-79 states
  ecmult_const is "constant time in secret scalar q (... so no q-dependent
  branches occur)" and line 97 calls p521_scalar_half(&s, &s) on s = (q +
  k_off) / 2. On s390x-linux-gnu with clang 18.1.3 at -O2/-O3 the inlined
  p521_u64_addc carry test at scalar_impl.h:33 compiles to a jle that chooses
  between the vgbm zero and all-ones constant vectors for the 128-bit carry;
  emulation shows that site taking both directions. An observer of timing,
  instruction path or branch state learns carries of the secret scalar q
  during p521_scalar_half. The result and carry are unchanged; kept low
  following merged findings FND-356316 and FND-280062.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_half (p521/src/scalar_impl.h:568-587) sets vodd = (int)(a->d[0]
  & 1ULL) and mask = -(uint64_t)vodd (lines 569-570), then loops nine limbs
  calling p521_u64_addc(&t[i], &carry, a->d[i], p521_sc_n[i] & mask, carry) at
  line 577 before shifting the 521-bit result right by one (lines 581-584). The
  C source has a volatile flag mask, a fixed loop and arithmetic only. On
  s390x-linux-gnu clang-18 18.1.3 defines __SIZEOF_INT128__ 16 and __ARCH__ 11,
  so src/util.h:326-329 selects SECP256K1_WIDEMUL_INT128 and
  SECP256K1_INT128_NATIVE and the native arm of p521_u64_addc (lines 32-35) is
  compiled: secp256k1_uint128 t = (secp256k1_uint128)a + b + cin; *sum =
  (uint64_t)t; *cout = (uint64_t)(t >> 64). With VERIFY off and
  EXHAUSTIVE_TEST_ORDER off, a noinline wrapper int w1838_half(p521_scalar *r,
  const p521_scalar *a) compiled with Ubuntu clang 18.1.3 (1ubuntu1)
  --target=s390x-linux-gnu (default command line, identical to -march=z13) has
  2, 1, 1 and 2 conditional branches at -O1, -O2, -O3 and -Os. At -O2 and -O3
  the single branch is a jle at line 33 after selecting the vgbm zero and
  all-ones constant vectors for the 128-bit carry around the loop's addc
  sequence; at -O1 and -Os the two branches are loop latches at lines 575 and
  581/582 (the carry test is if-converted). Emulating the compiled -O2/-O3
  binaries built from the same pinned header (freestanding ELF linked with
  Ubuntu LLD 18.1.3, run under qemu-s390x-static 8.2.2 with -singlestep -d exec)
  on ten canonical scalars (0, 1, 2, n-1, n-2, HALF_N, HALF_N+1, 2^520, n//3,
  (2^520)|1) returns r == a * 2^-1 mod n exactly on every input at
  -O1/-O2/-O3, and the single -O2/-O3 branch site (0x10014d8 jle) is taken in 8
  of the 10 runs and not taken in 2. Controls with the same probe:
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT gives 2, 0, 0 branches at -O1/-O2/-O3;
  -march=z196 gives 2, 0, 0; -march=z10 gives 2, 0, 0; -march=z15 gives 2, 1,
  1; x86-64 clang-18 gives 0 and x86-64 gcc-13 gives 2 at -O2.
targets:
  - "IMP-ext-libsecp521r1"
assumptions:
  - "Target is s390x-linux-gnu compiled with clang 18.1.3 (1ubuntu1) at -O2 or -O3 (default command line, identical to -march=z13, with the vector facility), VERIFY off, EXHAUSTIVE_TEST_ORDER off; __SIZEOF_INT128__ 16 selects the native 128-bit arm of p521_u64_addc (scalar_impl.h:32-35)."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; compilers were invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim. The compiled s390x objects were run under qemu-s390x-static 8.2.2 (TCG emulation), not on s390x hardware."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a p521_scalar_half call in ecmult_const learns the 128-bit carries and the parity-derived mask of the secret scalar q."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the pinned
  manifest: p521/src/scalar_impl.h 8278df4baf268279963cdadd4825db7f699ccb2d,
  p521/src/curves/secp521r1.h 76a696973965b6a16b1ebf3c4aab824aba6760aa,
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42,
  p521/src/ecmult_const_impl.h 9873ecf5e63834a4207bb501beac3e371c8aac2c. The
  noinline wrapper w1838_half has 2 conditional branches at -O1 (loop latches
  at lines 575 and 581), 1 at -O2 (jle at line 33) and 1 at -O3 (jle at line
  33). Emulation of the -O1..-O3 objects with qemu-s390x-static 8.2.2 on ten
  scalars returned r == a * 2^-1 mod n exactly on every input; the -O2/-O3
  branch site took both directions (taken 8, not taken 2) and at -O1 none did
  in the sample. Evidence file
  findings/FND-357429/evidence/clang-18-s390x-p521_scalar_half.txt records
  commands, compiler versions, the branch table, the .loc-attributed branch
  lists, verbatim excerpts, the emulation tallies and the controls.
evidence_receipts:
  - claim: "p521_scalar_half (scalar_impl.h:568-587) calls p521_u64_addc at line 577; p521_u64_addc native arm is lines 32-35."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=s390x-linux-gnu w1838_half wrapper traces p521_scalar_half: 2/1/1/2 conditional branches at -O1/-O2/-O3/-Os; -march=z196 gives 2/0/0 and -DUSE_FORCE_WIDEMUL_INT128_STRUCT gives 2/0/0, while -march=z10 gives 2/0/0 and -march=z15 gives 2/1/1."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one noinline wrapper probe."
    evidence_path: "findings/FND-357429/evidence/clang-18-s390x-p521_scalar_half.txt"
  - claim: "qemu-s390x-static 8.2.2 emulation of the compiled wrapper on ten scalars returns r == a * 2^-1 mod n exactly; the single -O2/-O3 branch site at 0x10014d8 jle is taken 8 and not taken 2; at -O1 none took both directions in the sample."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Software emulation (qemu-user TCG) of compiled s390x machine code, not execution on s390x hardware; branch tallies are for the ten sampled scalars."
    evidence_path: "findings/FND-357429/evidence/clang-18-s390x-p521_scalar_half.txt"
  - claim: "ecmult_const_impl.h:78-79 states ecmult_const is constant time in the secret scalar q, and line 97 calls p521_scalar_half(&s, &s)."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned comment and call site."
  - claim: "p521/README.md:65-71 lists constant-time scalar arithmetic among the constant-time secret paths."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README lines."
finder_confidence: 0.9
prior_art: "Checked merged records on main (refs/remotes/upstream/main) with MCP search on scalar_half s390x, half addc and duplicate_check. FND-280062 (merged) and FND-277736 (merged) are msp430-elf-gcc 9.3.1 findings on p521_scalar_half parity mask and addc carries; different compiler and target. FND-356316 (merged) is the clang-18 18.1.3 s390x-linux-gnu p521_scalar_add finding whose line-33 carry branch is the same inlined p521_u64_addc site in a different helper; FND-355575, FND-355831 and FND-356203 (merged) are the gte_n, set_b66_wide and set_b66 cells; FND-139340 (merged) reports clang 21.1.8 native addc/subb branches on s390x and powerpc64. No record covers p521_scalar_half lowered by clang-18 18.1.3 for s390x-linux-gnu."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "568-587"
    symbol: "p521_scalar_half"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L568-L587"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "31-42"
    symbol: "p521_u64_addc"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L31-L42"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_const_impl.h"
    blob: "9873ecf5e63834a4207bb501beac3e371c8aac2c"
    lines: "78-79"
    symbol: "constant time in secret scalar q comment"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_const_impl.h#L78-L79"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_const_impl.h"
    blob: "9873ecf5e63834a4207bb501beac3e371c8aac2c"
    lines: "96-97"
    symbol: "p521_scalar_add and p521_scalar_half calls on secret q"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_const_impl.h#L96-L97"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "cites"
    target: "FND-356316"
    note: "Merged clang-18 18.1.3 s390x-linux-gnu p521_scalar_add finding; same inlined p521_u64_addc line-33 carry branch in a different helper."
  - type: "cites"
    target: "FND-280062"
    note: "Merged msp430-elf-gcc 9.3.1.11 scalar_half parity mask and addc carries finding; different compiler and target."
  - type: "cites"
    target: "FND-139340"
    note: "Merged clang 21.1.8 finding on p521_u64_addc/subb branches on s390x and powerpc64; different compiler version."
  - type: "cites"
    target: "FND-355575"
    note: "Merged clang-18 18.1.3 s390x-linux-gnu p521_sc_gte_n finding; different helper."
follow_ups:
  - title: "Does clang-18 18.1.3 s390x lower p521_scalar_mul product accumulation to secret branches?"
    question: "With clang-18 18.1.3 --target=s390x-linux-gnu (default command line, native __int128) at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_mul (p521/src/scalar_impl.h:288-332) lower its p521_mul_acc product accumulation and the m2 reduction to conditional branches on secret limbs, and how many per level?"
    why: "p521_scalar_mul is the other scalar operation on secret values (p521_ecmult_gen, p521_impl.h:571) and its product accumulation is not covered by the scalar_mul follow-up that only asks about the inlined p521_sc_gte_n call."
    targets: ["IMP-ext-libsecp521r1"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=s390x-linux-gnu lower p521_fe_inv divsteps to secret branches?"
    question: "With clang-18 18.1.3 --target=s390x-linux-gnu (default command line, native __int128) at -O1, -O2, -O3 and -Os (VERIFY off), does p521_fe_inv (p521/src/field_impl.h:306-310, calling p521_modinv64_divsteps_59 and update_de_62) lower the divstep masks and 128-bit accumulators to conditional branches on secret field limbs, and how many per level?"
    why: "ecmult_const calls p521_fe_inv(&zinv, &globalz) at ecmult_const_impl.h:82 with the comment constant time in secret scalar q; the probe shows 3 loop-counter branches at -O2/-O3 and no record covers the divstep body on s390x-linux-gnu."
    targets: ["IMP-ext-libsecp521r1"]
    severity_guess: low
---

# clang-18 18.1.3 s390x-linux-gnu lowers p521_scalar_half to a secret carry branch

## What the text says

p521_scalar_half (p521/src/scalar_impl.h, lines 568-587) sets the volatile
parity mask vodd and mask (lines 569-570), then loops nine limbs calling
p521_u64_addc(&t[i], &carry, a->d[i], p521_sc_n[i] & mask, carry) at line 577
before shifting the result right by one (lines 581-584). p521_u64_addc's
native arm (lines 32-35) computes secp256k1_uint128 t = a + b + cin and
extracts *cout = (uint64_t)(t >> 64).

## The issue

This finding is about libsecp521r1, not SHRINCS. Compiled with clang 18.1.3
for s390x-linux-gnu at -O2 and -O3, a wrapper over p521_scalar_half has one
conditional branch, a jle at line 33 on the 128-bit carry. Emulation on ten
scalars shows that site taken in 8 runs and not taken in 2, and returns
a * 2^-1 mod n exactly. At -O1 and -Os the two branches are loop latches.

## Does it matter

ecmult_const calls p521_scalar_half on the secret scalar-derived s at
ecmult_const_impl.h:97 under a comment promising constant time in q. An
observer of timing, instruction path or branch state learns carries of q. The
result is unchanged.

## What would fix it

Use a mask-based carry extraction that clang 18 keeps branch-free on s390x,
compile with -march=z196 or -DUSE_FORCE_WIDEMUL_INT128_STRUCT, or document the
limitation.

## Words I introduce

- native-int128 arm: the lines 32-35 branch selected when __SIZEOF_INT128__ is
  defined (here on s390x).
- z13 default: the clang 18.1.3 s390x-linux-gnu default command line emits the
  same code as -march=z13, with the vector facility.
- vgbm: s390x vector-generate-mask instruction clang uses to materialize the
  zero and all-ones 16-byte constants selected by the line-33 jle.

## Prior art and differences

FND-280062 and FND-277736 (merged) are msp430-elf-gcc 9.3.1 findings on
p521_scalar_half parity masks and addc carries; different compiler and target.
FND-356316 (merged) is the clang-18 18.1.3 s390x-linux-gnu p521_scalar_add
finding, whose line-33 jle is the same inlined p521_u64_addc site inside a
different helper. FND-355575, FND-355831 and FND-356203 (merged) are the
gte_n, set_b66_wide and set_b66 cells. FND-139340 (merged) reports clang 21.1.8
native addc/subb branches on s390x and powerpc64. None reports the clang-18
18.1.3 --target=s390x-linux-gnu default lowering of p521_scalar_half with
per-level counts and both-direction branch evidence.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258. Wrapper int w1838_half(p521_scalar
*r, const p521_scalar *a) with noinline calls p521_scalar_half(r, a) over the
unmodified pinned header with VERIFY off, -g1, compile-only (-S). Counts are
conditional branch instructions attributed by .loc:

| clang-18 18.1.3 --target=s390x-linux-gnu | -O1 | -O2 | -O3 | -Os |
| --- | --- | --- | --- | --- |
| default command line (z13, native __int128) | 2 | 1 (1@33) | 1 (1@33) | 2 |
| -DUSE_FORCE_WIDEMUL_INT128_STRUCT | 2 | 0 | 0 | 2 |
| -march=z196 | 2 | 0 | 0 | - |
| -march=z10 | 2 | 0 | 0 | - |
| -march=z15 | 2 | 1 | 1 | - |

Dynamic check: the same wrapper was linked into a freestanding s390x ELF
(static, -nostdlib, Ubuntu LLD 18.1.3) with ten scalars selected by argv, and
run under qemu-s390x-static 8.2.2 with -singlestep -d exec. The 72-byte result
equalled a * 2^-1 mod n on every input at all three levels. The single -O2/-O3
branch site at 0x10014d8 jle was taken 8 and not taken 2; at -O1 no site took
both directions in the sample. The evidence file
findings/FND-357429/evidence/clang-18-s390x-p521_scalar_half.txt records the
commands, versions, branch table, .loc-attributed branch lists, verbatim
excerpts, per-branch emulation tallies and controls.

The title's secret carry branch is the single -O2/-O3 jle at line 33 in the
wrapper.
