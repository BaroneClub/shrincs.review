---
id: "FND-357497"
type: "finding"
title: "clang-18 18.1.3 msp430 p521_modinv32 update carries branch on secret limbs"
summary: "At 5576d1da, clang-18 18.1.3 --target=msp430 (default 21x25 build) lowers p521_modinv32_update_de_30/_fg_30 multipliers (modinv32_impl.h:308-309,314-315,322-323,377-378,385-386) to 16 secret branches in p521_scalar_inverse at -O1..-Oz; MSP430 emulation shows all 16 take both directions."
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
task: "TASK-109630"
lease: "LSE-408993"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_scalar_inverse (p521/src/scalar_impl.h:466-474)
  in the default 21x25 build calls p521_modinv32 (p521/src/modinv32_impl.h:
  397-425), whose update_de_30 (288-336) and update_fg_30 (368-394) multiply
  the secret 30-bit limbs by the secret transition matrix entries u, v, q, r
  at modinv32_impl.h:308-309, 314-315, 322-323, 377-378 and 385-386. On 16-bit
  MSP430 with clang 18.1.3 at -O1, -O2, -O3, -Os and -Oz those 64-bit
  multiply-adds lower to 16 conditional branches on secret limbs and carries;
  MSP430 simulator tracing on eight inputs shows all 16 taking both directions
  at every level. An observer of timing, instruction path or branch state
  learns bits of the secret limbs during the inverse. The inverse is unchanged;
  kept low following merged clang msp430 finding FND-163830 (Clang 22.1.8,
  medium) and FND-343672 (clang-18/22, 9x58 modinv64, low).
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_inverse (p521/src/scalar_impl.h:466-474) converts the scalar
  through p521_scalar_to_signed30 (407-435), calls p521_modinv32
  (modinv32_impl.h:397-425) and converts back through p521_scalar_from_signed30
  (437-464). In the default 21x25 build (no native __int128,
  SECP256K1_WIDEMUL_INT64) p521_modinv32 uses p521_modinv32_update_de_30
  (288-336) and p521_modinv32_update_fg_30 (368-394); their int64 expressions
  (int64_t)u * di + (int64_t)v * ei at lines 308-309 and 322-323, (int64_t)
  modinfo->modulus.v[0] * md at lines 314-315, and (int64_t)u * fi + (int64_t)v
  * gi at lines 377-378 and 385-386 carry secret matrix entries and secret
  limbs. Compiled with Ubuntu clang 18.1.3 (1ubuntu1), --target=msp430, VERIFY
  off and EXHAUSTIVE_TEST_ORDER off at -O1, -O2, -O3, -Os and -Oz
  (compile-only -S), a dedicated TU with void w_inv(p521_scalar *r, const
  p521_scalar *a) { p521_scalar_inverse(r, a); } has 148, 149, 133, 145 and 146
  conditional branches, of which 16 are at those modinv32_impl.h arithmetic
  lines at every level (the rest are the to/from_signed30 packing loops, whose
  conditions read only counters, and modinv32 loop latches). The compiled ELFs
  were run in the GNU MSP430 simulator msp430-elf-run on eight inputs (five
  LCG-generated 521-bit scalars, zero, one and 2^521-1); all 16 secret
  arithmetic branch instructions take both directions at every level (e.g. at
  -O2 line 308 col 26 taken 59, not taken 255; line 314 col 8 taken 54, not
  taken 241; line 322 col 12 taken 902, not taken 4850). Controls with the
  same probe on x86-64: clang-18 has 9/4/2/9/11 and gcc-13 13.3.0 has
  11/9/2/9/9 conditional jumps at -O1/-O2/-O3/-Os/-Oz, all loop latches.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is 16-bit MSP430 compiled with clang 18.1.3 --target=msp430 at -O1, -O2, -O3, -Os or -Oz, VERIFY off, EXHAUSTIVE_TEST_ORDER off, in the default 21x25 build; with -DUSE_FORCE_WIDEMUL_INT128_STRUCT (9x58) the same probe selects the p521_modinv64 inverse path (229 branches at -O2) and that different cell is FND-343672."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S and -c) on unmodified headers with a declarative-only freestanding libc header shim. The compiled msp430 ELF was emulated instruction by instruction with msp430-elf-run (9.3.1.11), no hardware, no network, no syscalls; no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a p521_scalar_inverse call learns the secret limb carry patterns of the modinv32 update steps; the inverse is unchanged."
  - "The task record for TASK-109630 cites p521_scalar_inverse lines 172-178; the production function at the pin is p521/src/scalar_impl.h lines 466-474 (the cited lines are in another build's inverse), which is what this record audits."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the pinned
  manifest: p521/src/scalar_impl.h 8278df4baf268279963cdadd4825db7f699ccb2d,
  p521/src/modinv32_impl.h c12dd1872493b669593e0f4769da8660484751cf and
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42. The dedicated-TU
  wrapper over the unmodified headers has 148, 149, 133, 145 and 146
  conditional branches at -O1, -O2, -O3, -Os and -Oz, with 16 at the modinv32
  arithmetic lines at every level. Emulation of the -O1..-Os ELFs with
  msp430-elf-run on eight inputs (one run per input, branch trace filtered to
  the w_inv symbol range) shows all 16 secret arithmetic branch instructions
  taking both directions at every level. Evidence file
  findings/FND-357497/evidence/clang-18-msp430-p521_scalar_inverse.txt records
  commands, compiler version, per-level branch tables, the per-branch
  taken/not-taken tallies, the -O2 verbatim excerpt and the x86-64 controls;
  the per-level compiler output and the probe sources are in the same
  directory.
evidence_receipts:
  - claim: "p521_scalar_inverse (scalar_impl.h:466-474) calls p521_modinv32 (modinv32_impl.h:397-425) in the default build; update_de_30 (288-336) and update_fg_30 (368-394) multiply secret limbs by secret matrix entries at lines 308-309, 314-315, 322-323, 377-378, 385-386; no secret branch in C."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=msp430 w_inv wrapper: 148/149/133/145/146 conditional branches at -O1/-O2/-O3/-Os/-Oz, with 16 secret-source sites at modinv32_impl.h lines 308-309, 314-315, 322-323, 377-378 and 385-386; x86-64 clang-18 and gcc-13 controls have 9/4/2/9/11 and 11/9/2/9/9 loop-latch jumps."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe."
    evidence_path: "findings/FND-357497/evidence/clang-18-msp430-p521_scalar_inverse.txt"
  - claim: "msp430-elf-run execution on eight inputs shows all 16 secret arithmetic branch instructions taking both directions at -O1/-O2/-O3/-Os, at modinv32_impl.h lines 308-309, 314-315, 322-323, 377-378 and 385-386."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Software emulation of compiled msp430 machine code in the GNU MSP430 simulator, not execution on MSP430 hardware; branch tallies are for the eight sampled inputs."
    evidence_path: "findings/FND-357497/evidence/clang-18-msp430-p521_scalar_inverse.txt"
  - claim: "p521_scalar_inverse is called on the secret nonce at p521/src/ecdsa_impl.h:202 (the pin does not list ecdsa_impl.h; blob f61260705520175d241c32ecf8130f8cc4021869); p521/README.md:65-71 lists constant-time scalar arithmetic among the secret paths."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned caller and README lines."
finder_confidence: 0.9
prior_art: "Checked merged records on main with MCP search on clang-18 msp430 p521_modinv32, modinv32 update_de update_fg and msp430 scalar_inverse; gh pr list --state all for 'modinv32 msp430'; the lane drafts and wNNN_progress notes; and duplicate_check on the finding title and both follow-up titles. Same helper family records: FND-163830 (Clang 22.1.8 msp430 p521_modinv32, medium), FND-260453 (msp430-elf-gcc p521_modinv32) and FND-343672 (Clang 18 and 22 msp430 9x58 p521_modinv64, low); none is clang-18 18.1.3 msp430 in the default 21x25/modinv32 build. FND-170289 (Clang 19.1.7 msp430 scalar_impl.h helpers) is a different compiler version and function set. FND-352923, FND-355028, FND-355764, FND-356335 and FND-357202 cover other scalar functions on the same compiler and target. No record reports the clang-18 18.1.3 --target=msp430 lowering of the p521_modinv32 update multipliers; the emulated branches at lines 308-386 were checked in both directions."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "466-474"
    symbol: "p521_scalar_inverse (default 21x25 build)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L466-L474"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modinv32_impl.h"
    blob: "c12dd1872493b669593e0f4769da8660484751cf"
    lines: "397-425"
    symbol: "p521_modinv32"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h#L397-L425"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modinv32_impl.h"
    blob: "c12dd1872493b669593e0f4769da8660484751cf"
    lines: "288-336"
    symbol: "p521_modinv32_update_de_30"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h#L288-L336"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modinv32_impl.h"
    blob: "c12dd1872493b669593e0f4769da8660484751cf"
    lines: "368-394"
    symbol: "p521_modinv32_update_fg_30"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h#L368-L394"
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
    target: "FND-163830"
    note: "Clang 22.1.8 msp430 p521_modinv32 update carries; different compiler version."
  - type: "cites"
    target: "FND-343672"
    note: "Clang 18 and 22 msp430 9x58 p521_modinv64 update helpers; different field build and helper."
  - type: "cites"
    target: "FND-260453"
    note: "msp430-elf-gcc p521_modinv32 carries; different compiler."
  - type: "cites"
    target: "FND-355028"
    note: "Same compiler and target but p521_scalar_cadd_bit; different function."
follow_ups:
  - title: "Does clang-19.1.7 --target=msp430 lower the p521_modinv32 update multipliers to secret branches?"
    question: "With clang-19.1.7 --target=msp430 at -O1, -O2, -O3 and -Os (VERIFY off), do p521_modinv32_update_de_30 and p521_modinv32_update_fg_30 (p521/src/modinv32_impl.h:288-336 and 368-394) lower the same int64 multiply-add lines 308-309, 314-315, 322-323, 377-378 and 385-386 to conditional branches, and how many per level?"
    why: "FND-163830 measured Clang 22.1.8 and this record measures clang-18 18.1.3 on the same helper lines; no record reports the intermediate Clang 19.1.7 msp430 lowering of the p521_modinv32 update multipliers."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=msp430 branch in p521_modinv32_divsteps_30 on secret masks?"
    question: "With clang-18 18.1.3 --target=msp430 at -O1, -O2, -O3 and -Os (VERIFY off), does p521_modinv32_divsteps_30 (p521/src/modinv32_impl.h:117-183) lower its volatile c1/c2 mask arithmetic and 30-iteration loop to conditional branches on secret f and g bits, and how many per level?"
    why: "This record measures the update_de_30/update_fg_30 multipliers; the divsteps_30 producer of the transition matrix is a separate helper whose mask arithmetic is branchless on Clang ARM64/x86-64, and no record reports its clang-18 msp430 lowering."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 msp430 p521_modinv32 update carries branch on secret limbs

## What the text says

In the default 21x25 build, p521_scalar_inverse (p521/src/scalar_impl.h:
466-474) calls p521_modinv32 (p521/src/modinv32_impl.h:397-425), whose
update_de_30 (288-336) and update_fg_30 (368-394) multiply secret limbs by the
secret transition matrix entries at lines 308-309, 314-315, 322-323, 377-378
and 385-386. The C code has only fixed loops. p521/README.md:65-71 lists
constant-time scalar arithmetic among the secret paths; the caller is the
nonce inverse at p521/src/ecdsa_impl.h:202.

## The issue

Compiled with clang 18.1.3 --target=msp430 at -O1, -O2, -O3, -Os and -Oz, the
wrapper has 148/149/133/145/146 conditional branches, 16 of them at those
modinv32 arithmetic lines. The GNU MSP430 simulator on eight inputs shows all
16 taking both directions at every level, beside counter-only packing loops
and loop latches. x86-64 controls have 9/4/2/9/11 (clang-18) and 11/9/2/9/9
(gcc-13) loop-latch jumps.

## Does it matter

Those branches carry secret limbs and matrix entries, so timing or branch
state leaks bits of the secret during the inverse; the result is unchanged.

## What would fix it

Use branchless 64-bit multiply-add carry extraction in the modinv32 update
helpers, or a compiler barrier, or document the 16-bit-target limitation.

## Words I introduce

- update_de_30 / update_fg_30: the two p521_modinv32 transition-matrix
  application helpers at modinv32_impl.h lines 288-336 and 368-394.
- msp430-elf-run: the GNU MSP430 instruction-set simulator used here to tally
  per-branch taken/not-taken outcomes of the compiled code.

## Prior art and differences

FND-163830 covers Clang 22.1.8 msp430 p521_modinv32 and FND-260453 covers
msp430-elf-gcc; FND-343672 covers clang-18/22 msp430 9x58 p521_modinv64.
FND-352923/FND-355028/FND-356335/FND-357202 cover other scalar functions for
clang-18 msp430. No record reports the clang-18 18.1.3 --target=msp430
lowering of the p521_modinv32 update multipliers.
