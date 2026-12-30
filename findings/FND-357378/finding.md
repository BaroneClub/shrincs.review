---
id: "FND-357378"
type: "finding"
title: "s390x-linux-gnu clang-18 18.1.3 p521_scalar_is_high 16 secret borrow branches"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=s390x-linux-gnu (default z13, native __int128) lowers p521_scalar_is_high (scalar_impl.h:510-521) to 16 conditional branches at -O2/-O3, all on the p521_u64_subb borrow at line 63; 11 sites take both ways in QEMU emulation."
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
task: "TASK-109574"
lease: "LSE-408836"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521_scalar_is_high carries an explicit
  constant-time contract in its own comment at scalar_impl.h:511 ("Return 1
  iff a > HALF_N = (n - 1) / 2 (constant time)"), and p521/README.md:65-71
  lists constant-time scalar arithmetic among the constant-time secret paths;
  the pin carries constant_time_claim: true. On s390x-linux-gnu with clang
  18.1.3 at -O2/-O3 the nine p521_u64_subb calls at line 518 compile to 16
  conditional branches at line 63 on secret borrow values; emulation shows 11
  sites taking both directions. An observer of timing, instruction path or
  branch state learns borrow comparisons of a against HALF_N. The return value
  is unchanged; kept low following merged compiler-branch findings for this
  helper on other targets (FND-356239, FND-352904, FND-353347, FND-356335).
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_is_high (p521/src/scalar_impl.h:510-521) computes HALF_N - a with
  nine calls to p521_u64_subb(&dummy, &borrow, p521_sc_half_n[i], a->d[i],
  borrow) in the loop at lines 516-519 and returns (int)borrow. The C source
  has only a fixed loop and arithmetic. On s390x-linux-gnu clang-18 18.1.3
  defines __SIZEOF_INT128__ 16 and __ARCH__ 11, so src/util.h:326-329 selects
  SECP256K1_WIDEMUL_INT128 and SECP256K1_INT128_NATIVE and the native arm of
  p521_u64_subb (lines 60-63) is compiled: secp256k1_uint128 t =
  (secp256k1_uint128)a - b - bin; *diff = (uint64_t)t; *bout = (uint64_t)(t >>
  127). With VERIFY off and EXHAUSTIVE_TEST_ORDER off, a noinline wrapper int
  w1838_is_high(const p521_scalar *a) compiled with Ubuntu clang 18.1.3
  (1ubuntu1) --target=s390x-linux-gnu (default command line, identical to
  -march=z13) has 3, 16, 16 and 3 conditional branches at -O1, -O2, -O3 and
  -Os. At -O1 the three are the line 516 loop latch (cgije) and two jlh at line
  63; at both -O2 and -O3 all 16 are at line 63, eight jl and eight jlh, with
  per-limb compares against the constant HALF_N limbs and branches around
  vchlgs and between constant-vector pairs, so the taken and not-taken paths
  execute different instructions. Emulating the compiled -O2/-O3 binaries
  built from the same pinned header (freestanding ELF linked with Ubuntu LLD
  18.1.3, run under qemu-s390x-static 8.2.2 with -singlestep -d exec) on ten
  canonical scalars (0, 1, 2, HALF_N-1, HALF_N, HALF_N+1, n-2, n-1, 2^520,
  n//3) returns 1 exactly when a > HALF_N on every input at -O1/-O2/-O3, and
  11 of the 16 branch sites at -O2 take both directions (for example 0x100150a
  jl taken 3 not taken 7, 0x1001548 jl 4/6, 0x10015c4 jl 4/6, 0x100162a jlh
  1/9); at -O3 the same 11 of 16 sites take both directions. Controls with the
  same probe: -DUSE_FORCE_WIDEMUL_INT128_STRUCT gives 1, 0, 0 branches at
  -O1/-O2/-O3; -march=z196 gives 1, 0, 0; -march=z10 gives 3, 5, 5; -march=z15
  gives 3, 16, 16; x86-64 clang-18 gives 0 and x86-64 gcc-13 gives 1 at -O2.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is s390x-linux-gnu compiled with clang 18.1.3 (1ubuntu1) at -O2 or -O3 (default command line, identical to -march=z13, with the vector facility), VERIFY off, EXHAUSTIVE_TEST_ORDER off; __SIZEOF_INT128__ 16 selects the native 128-bit arm of p521_u64_subb (scalar_impl.h:60-63)."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; compilers were invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim. The compiled s390x objects were run under qemu-s390x-static 8.2.2 (TCG emulation), not on s390x hardware."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a p521_scalar_is_high call learns the borrow propagation of a against HALF_N."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the pinned
  manifest: p521/src/scalar_impl.h 8278df4baf268279963cdadd4825db7f699ccb2d,
  p521/src/curves/secp521r1.h 76a696973965b6a16b1ebf3c4aab824aba6760aa,
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42, p521/src/p521_impl.h
  96863a2cd061c76388cd4fe181b1edc6cbefa648, p521/src/ecmult_impl.h
  013586ad1456fa80b01f699955f872480ee61c04. The noinline wrapper
  w1838_is_high has 3 conditional branches at -O1 (line 516 loop latch, two line
  63), 16 at -O2 (all line 63: eight jl, eight jlh) and 16 at -O3 (same).
  Emulation of the -O1..-O3 objects with qemu-s390x-static 8.2.2 on ten scalars
  returned 1 exactly when a > HALF_N on every input; at -O2 11 of 16 branch
  sites took both directions and at -O3 11 of 16; at -O1 none did in the
  sample. Evidence file
  findings/FND-357378/evidence/clang-18-s390x-p521_scalar_is_high.txt records
  commands, compiler versions, the branch table, the .loc-attributed branch
  lists, verbatim excerpts, the emulation tallies and the controls.
evidence_receipts:
  - claim: "p521_scalar_is_high (scalar_impl.h:510-521) comments constant time at line 511, calls p521_u64_subb at line 518, and p521_u64_subb's native arm is lines 60-63."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=s390x-linux-gnu w1838_is_high wrapper traces p521_scalar_is_high: 3/16/16/3 conditional branches at -O1/-O2/-O3/-Os; -march=z196 gives 1/0/0 and -DUSE_FORCE_WIDEMUL_INT128_STRUCT gives 1/0/0, while -march=z10 gives 3/5/5 and -march=z15 gives 3/16/16."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one noinline wrapper probe."
    evidence_path: "findings/FND-357378/evidence/clang-18-s390x-p521_scalar_is_high.txt"
  - claim: "qemu-s390x-static 8.2.2 emulation of the compiled wrapper on ten scalars returns 1 exactly when a > HALF_N; at -O2 11 of 16 and at -O3 11 of 16 branch sites take both directions; at -O1 none did in the sample."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Software emulation (qemu-user TCG) of compiled s390x machine code, not execution on s390x hardware; branch tallies are for the ten sampled scalars."
    evidence_path: "findings/FND-357378/evidence/clang-18-s390x-p521_scalar_is_high.txt"
  - claim: "secp521r1_ecdsa_signature_normalize calls p521_scalar_is_high(&s) at p521_impl.h:438, secp521r1_ecdsa_verify at line 469, and the P521_DEFINE_ECMULT_WNAF macro at ecmult_impl.h:146."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites; current callers pass signature scalars."
  - claim: "p521/README.md:65-71 lists constant-time scalar arithmetic among the constant-time secret paths."
    pin_index: 5
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README lines."
finder_confidence: 0.92
prior_art: "Checked merged records on main (refs/remotes/upstream/main) with MCP search on is_high s390x, high borrow and duplicate_check. FND-356239 (merged) is clang-18 18.1.3 powerpc-linux-gnu is_high with 8 subb branches; FND-352904 (merged) is clang-18 m68k is_high borrow loop; FND-353347 (merged) is clang 18.1.3 SPARC V8 is_high borrow chains; FND-356335 (merged) is clang-18 msp430 scalar_is_high; FND-344763 (merged) is clang-18 riscv32 is_high. FND-139340 (merged) reports clang 21.1.8 native addc/subb branches on s390x and powerpc64. FND-355575, FND-355831, FND-356203 and FND-356316 (merged) are the clang-18 18.1.3 s390x-linux-gnu cells for p521_sc_gte_n, set_b66_wide, set_b66 and scalar_add; GRV-191031 (merged) is a clang-18 18.1.3 null result for p521_u64_add3 on s390x/powerpc64/riscv64/mips64. No record covers p521_scalar_is_high lowered by clang-18 18.1.3 for s390x-linux-gnu."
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
    lines: "59-70"
    symbol: "p521_u64_subb"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L59-L70"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_impl.h"
    blob: "013586ad1456fa80b01f699955f872480ee61c04"
    lines: "134-149"
    symbol: "P521_DEFINE_ECMULT_WNAF is_high call"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_impl.h#L134-L149"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "430-442"
    symbol: "secp521r1_ecdsa_signature_normalize is_high call"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L430-L442"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "458-472"
    symbol: "secp521r1_ecdsa_verify is_high call"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L458-L472"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-356239"
    note: "Merged clang-18 18.1.3 powerpc-linux-gnu is_high finding; different target."
  - type: "cites"
    target: "FND-352904"
    note: "Merged clang-18 m68k is_high borrow loop finding; different target."
  - type: "cites"
    target: "FND-353347"
    note: "Merged clang-18 18.1.3 SPARC V8 is_high borrow finding; different target."
  - type: "cites"
    target: "FND-356335"
    note: "Merged clang-18 msp430 scalar_is_high finding; different target."
  - type: "cites"
    target: "FND-139340"
    note: "Merged clang 21.1.8 finding on p521_u64_addc/subb branches on s390x and powerpc64; different compiler version."
  - type: "cites"
    target: "FND-355575"
    note: "Merged clang-18 18.1.3 s390x-linux-gnu p521_sc_gte_n finding; different helper."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=s390x-linux-gnu lower p521_scalar_cond_negate to secret branches?"
    question: "With clang-18 18.1.3 --target=s390x-linux-gnu (default command line, native __int128) at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_cond_negate (p521/src/scalar_impl.h:537-544), calling p521_scalar_negate and p521_scalar_cmov on a secret flag, lower to conditional branches, and how many per level?"
    why: "This record measures p521_scalar_is_high; p521_scalar_cond_negate is its neighbour at lines 537-544 and is called on secret flags at p521_impl.h:206 and p521_impl.h:441, and no record gives its clang-18 18.1.3 s390x-linux-gnu lowering."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=s390x-linux-gnu compile p521_fe_mul and p521_fe_sqr without secret branches?"
    question: "With clang-18 18.1.3 --target=s390x-linux-gnu (default command line, native __int128) at -O1, -O2, -O3 and -Os (VERIFY off), do the 21x25 field helpers p521_fe_mul and p521_fe_sqr (p521/src/field_21x25_impl.h) compile without conditional branches on field limbs, and how many per level?"
    why: "The s390x-linux-gnu clang-18 findings so far cover scalar helpers only; the 21x25 field multiply/square are the dominant secret-dependent field operations on this target and no record gives their branch counts there."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# s390x-linux-gnu clang-18 18.1.3 p521_scalar_is_high 16 secret borrow branches

## What the text says

p521_scalar_is_high (p521/src/scalar_impl.h, lines 510-521) opens with the
comment "Return 1 iff a > HALF_N = (n - 1) / 2 (constant time)" at line 511,
then computes HALF_N - a with nine p521_u64_subb calls in the loop at lines
516-519 and returns (int)borrow. p521_u64_subb's native arm (lines 60-63)
computes secp256k1_uint128 t = (secp256k1_uint128)a - b - bin and
*bout = (uint64_t)(t >> 127).

## The issue

This finding is about libsecp521r1, not SHRINCS. Compiled with clang 18.1.3
for s390x-linux-gnu at -O2, a wrapper over p521_scalar_is_high has 16
conditional branches, all at line 63 on the borrow. Emulation on ten scalars
shows 11 of the 16 sites taking both directions and returns 1 exactly when
a > HALF_N. At -O1 and -Os there are 3 branches, none both-way in the sample.

## Does it matter

The helper's own comment promises constant time, and the callers at
p521_impl.h:438, p521_impl.h:469 and ecmult_impl.h:146 pass signature scalars.
An observer of timing, instruction path or branch state learns borrow
comparisons of a against HALF_N. The return value is unchanged.

## What would fix it

Use a mask-based borrow extraction that clang 18 keeps branch-free on s390x,
compile with -march=z196 or -DUSE_FORCE_WIDEMUL_INT128_STRUCT, or document the
limitation.

## Words I introduce

- native-int128 arm: the lines 60-63 branch selected when __SIZEOF_INT128__ is
  defined (here on s390x).
- z13 default: the clang 18.1.3 s390x-linux-gnu default command line emits the
  same code as -march=z13, with the vector facility.
- vchlgs / jlh: s390x compare-high and jump-if-low-or-high instructions clang
  emits around 128-bit borrow comparisons.

## Prior art and differences

FND-356239 (merged) is the clang-18 18.1.3 powerpc-linux-gnu is_high cell,
FND-352904 (merged) the m68k borrow loop, FND-353347 (merged) the SPARC V8
chains, FND-356335 (merged) the msp430 cell and FND-344763 (merged) the riscv32
cell. FND-139340 (merged) reports clang 21.1.8 native addc/subb branches on
s390x and powerpc64. FND-355575, FND-355831, FND-356203 and FND-356316 (merged)
are the other clang-18 18.1.3 s390x-linux-gnu cells (p521_sc_gte_n,
set_b66_wide, set_b66, scalar_add). None reports the clang-18 18.1.3
--target=s390x-linux-gnu default lowering of p521_scalar_is_high with
per-level counts and both-direction branch evidence.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258. Wrapper int w1838_is_high(const
p521_scalar *a) with noinline calls p521_scalar_is_high(a) over the unmodified
pinned header with VERIFY off, -g1, compile-only (-S). Counts are conditional
branch instructions attributed by .loc:

| clang-18 18.1.3 --target=s390x-linux-gnu | -O1 | -O2 | -O3 | -Os |
| --- | --- | --- | --- | --- |
| default command line (z13, native __int128) | 3 | 16 (16@63) | 16 (16@63) | 3 |
| -DUSE_FORCE_WIDEMUL_INT128_STRUCT | 1 | 0 | 0 | 1 |
| -march=z196 | 1 | 0 | 0 | - |
| -march=z10 | 3 | 5 | 5 | - |
| -march=z15 | 3 | 16 | 16 | - |

Dynamic check: the same wrapper was linked into a freestanding s390x ELF
(static, -nostdlib, Ubuntu LLD 18.1.3) with ten scalars selected by argv, and
run under qemu-s390x-static 8.2.2 with -singlestep -d exec. The 4-byte result
was 1 exactly when a > HALF_N on every input at all three levels. At -O2 11 of
16 branch sites took both directions; at -O3 11 of 16; at -O1 none did in the
sample. The evidence file
findings/FND-357378/evidence/clang-18-s390x-p521_scalar_is_high.txt records the
commands, versions, branch table, .loc-attributed branch lists, verbatim
excerpts, per-branch emulation tallies and controls.

The title's 16 refers to the -O2 and -O3 conditional branch counts in the
wrapper.
