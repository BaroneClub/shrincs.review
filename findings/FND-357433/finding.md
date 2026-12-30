---
id: "FND-357433"
type: "finding"
title: "clang-18 18.1.3 msp430 p521_scalar_mul: mod-n borrow chain secret branches"
summary: "At 5576d1da, clang-18 18.1.3 --target=msp430 lowers p521_scalar_mul's mod-n reduction (p521_u64_subb, scalar_impl.h:65-66) to 15/37/55/15 branches at -O1/-O2/-O3/-Os; MSP430 emulation shows lines 65-66 taking both directions at all four levels."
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
task: "TASK-109624"
lease: "LSE-408899"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_scalar_mul (p521/src/scalar_impl.h:288-332)
  multiplies the secret key sk at p521/src/modules/schnorrsig/main_impl.h:66
  and reduces mod n at scalar_impl.h:323-324 through p521_sc_gte_n (73-81) and
  p521_sc_csub_n (90-101), which call p521_u64_subb (59-70). On 16-bit MSP430
  with clang 18.1.3 at -O1, -O2, -O3 and -Os the 32-bit fallback at lines
  64-68 lowers to conditional jeq/jne branches on secret limbs and borrows;
  MSP430 simulator tracing on eight inputs shows branches at lines 65-66
  taking both directions at every level. An observer of timing, instruction
  path or branch state learns the secret limb borrow pattern. The product is
  unchanged; kept low following merged clang msp430 findings FND-170289
  (Clang 19.1.7 scalar helpers), FND-355028 (p521_scalar_cadd_bit) and
  FND-282117 (msp430-elf-gcc p521_mul_acc).
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_mul (p521/src/scalar_impl.h:288-332) builds prod through
  p521_mul_acc (130-149), splits and folds through p521_mul_acc at lines 296,
  308 and 320, and reduces mod n at lines 323-324 with p521_sc_gte_n (73-81)
  and p521_sc_csub_n (90-101); both call p521_u64_subb (59-70). On 16-bit
  MSP430 the 32-bit fallback at lines 64-68 is selected because the target has
  no native __int128. Compiled with Ubuntu clang 18.1.3 (1ubuntu1),
  --target=msp430, VERIFY off and EXHAUSTIVE_TEST_ORDER off at -O1, -O2, -O3
  and -Os (compile-only -S), a dedicated TU with the wrapper void
  w_mul(p521_scalar *r, const p521_scalar *a, const p521_scalar *b) {
  p521_scalar_mul(r, a, b); } has 15, 37, 55 and 15 conditional branches at
  -O1, -O2, -O3 and -Os (identical in the forced 9x58 field build), with
  secret-source sites at scalar_impl.h line 65 col 61 and line 66 cols
  29/41/47 and public sites at the p521_mul_acc loop latches (lines 300, 302,
  312, 314) and p521_sc_gte_n/p521_sc_csub_n loop latches (76, 92, 96). The
  compiled ELFs were run in the GNU MSP430 simulator msp430-elf-run on eight
  deterministic input pairs (zero, 2^521-1, 1 and five LCG-generated 521-bit
  values for a and b) with a RAM marker before each call; branches inside the
  w_mul PC range were tallied per input. At -O1 12 of 15 reached conditional
  branches take both directions, at -O2 16 of 35, at -O3 16 of 53 and at -Os
  12 of 15, including the subb sites at lines 65-66 at every level. Controls
  with the same probe on x86-64: clang-18 has 10/2/5/4 and gcc-13 13.3.0 has
  0/0/0/0 conditional jumps at -O1/-O2/-O3/-Os, only at p521_mul_acc and loop
  latches.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is 16-bit MSP430 compiled with clang 18.1.3 --target=msp430 at -O1, -O2, -O3 or -Os, VERIFY off, EXHAUSTIVE_TEST_ORDER off; the scalar code is the same in the default 21x25 and forced 9x58 field builds (verified: identical w_mul branch counts)."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S and -c) on unmodified headers with a declarative-only freestanding libc header shim. The compiled msp430 ELF was emulated instruction by instruction with msp430-elf-run (9.3.1.11), no hardware, no network, no syscalls; no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a p521_scalar_mul call learns the secret limb borrow comparisons; the product is unchanged."
  - "The task record for TASK-109624 cites p521_scalar_mul lines 151-156 for an aliasing question; the production function at the pin is p521/src/scalar_impl.h lines 288-332, which is what this record audits."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the pinned
  manifest: p521/src/scalar_impl.h 8278df4baf268279963cdadd4825db7f699ccb2d
  and p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42. The
  dedicated-TU wrapper over the unmodified scalar_impl.h has 15, 37, 55 and 15
  conditional branches at -O1, -O2, -O3 and -Os (10/35/54/10 at the subb sites
  lines 65-66). Emulation of the -O1..-Os ELFs with msp430-elf-run on eight
  input pairs (marker-segmented branch trace) shows, respectively, 12/16/16/12
  reached conditional branch instructions taking both directions, with varying
  secret sites at scalar_impl.h line 65 and line 66. Evidence file
  findings/FND-357433/evidence/clang-18-msp430-p521_scalar_mul.txt records
  commands, compiler version, per-level branch tables, the per-branch
  taken/not-taken tallies, the -O2 verbatim excerpt and the x86-64 controls;
  the per-level compiler output and the probe sources are in the same
  directory.
evidence_receipts:
  - claim: "p521_scalar_mul (scalar_impl.h:288-332) folds through p521_mul_acc (130-149) and reduces mod n at lines 323-324 via p521_sc_gte_n (73-81) and p521_sc_csub_n (90-101), which call p521_u64_subb (59-70); the C code has only fixed loops and no secret branch."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=msp430 w_mul wrapper: 15/37/55/15 conditional branches at -O1/-O2/-O3/-Os, with secret-source sites at scalar_impl.h lines 65-66; x86-64 clang-18 and gcc-13 controls have 10/2/5/4 and 0/0/0/0 public loop-latch jumps."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe."
    evidence_path: "findings/FND-357433/evidence/clang-18-msp430-p521_scalar_mul.txt"
  - claim: "msp430-elf-run execution on eight input pairs shows 12/16/16/12 of the reached conditional branches taking both directions at -O1/-O2/-O3/-Os, with the varying secret sites at p521_u64_subb lines 65-66."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Software emulation of compiled msp430 machine code in the GNU MSP430 simulator, not execution on MSP430 hardware; branch tallies are for the eight sampled inputs (three edge cases and five LCG values)."
    evidence_path: "findings/FND-357433/evidence/clang-18-msp430-p521_scalar_mul.txt"
  - claim: "p521_scalar_mul is called on the secret key at p521/src/modules/schnorrsig/main_impl.h:66 (p521_scalar_mul(&s, &e, &sk)); p521/README.md:65-71 lists constant-time scalar arithmetic among the secret paths."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned caller and README lines."
finder_confidence: 0.9
prior_art: "Checked merged records on main with MCP search on clang-18 msp430 p521_scalar_mul, msp430 scalar_mul secret branches and p521_u64_subb msp430 clang-18; gh pr list --state all for 'scalar_mul msp430'; the lane drafts and wNNN_progress notes; and duplicate_check on the finding title and both follow-up titles. Same function records are for other compiler/target pairs: FND-282117 (msp430-elf-gcc 9.3.1.11 p521_mul_acc), FND-171169 (Clang msp430 field mul/sqr) and LEAD-auto-GRV-214860-1 (open follow-up on the 9/55 seam shifts); none is clang-18 --target=msp430 p521_scalar_mul. Same compiler and target but different functions: FND-352923 (cond_negate), FND-355028 (cadd_bit), FND-355764 (set_b66_wide), FND-356335 (is_high) and FND-357202 (p521_scalar_add). FND-170289 reports Clang 19.1.7 msp430 scalar_impl.h carry/borrow helpers (a different compiler version). No record reports the clang-18 18.1.3 --target=msp430 lowering of p521_scalar_mul; the emulated branches at lines 65-66 were checked in both directions."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "288-332"
    symbol: "p521_scalar_mul"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L288-L332"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "59-70"
    symbol: "p521_u64_subb"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L59-L70"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/schnorrsig/main_impl.h"
    blob: "1388b9f9aba2f0ae14d5b561a090cee6b1fba50e"
    lines: "60-70"
    symbol: "schnorrsig sign p521_scalar_mul(&s, &e, &sk)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L60-L70"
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
    target: "FND-355028"
    note: "Same compiler and target but p521_scalar_cadd_bit; different function."
  - type: "cites"
    target: "FND-352923"
    note: "Same compiler and target but p521_scalar_cond_negate; different function."
  - type: "cites"
    target: "FND-170289"
    note: "Clang 19.1.7 msp430 scalar_impl.h carry/borrow helpers; different compiler version."
  - type: "cites"
    target: "FND-282117"
    note: "msp430-elf-gcc 9.3.1.11 p521_mul_acc; different compiler."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=msp430 branch in p521_scalar_negate's zero mask and subb chain?"
    question: "With clang-18 18.1.3 --target=msp430 at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_negate (p521/src/scalar_impl.h:523-537) lower its volatile !p521_scalar_is_zero zero test and inlined p521_u64_subb chain (lines 64-68) to conditional branches on secret limbs, and how many per level?"
    why: "This record measures p521_scalar_mul and FND-355028/FND-352923/FND-357202 measure cadd_bit, cond_negate and add on the same compiler and target; no record reports the clang-18 msp430 lowering of p521_scalar_negate's own zero mask and subb chain."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=msp430 branch in p521_mul_acc's add3 multiply accumulate?"
    question: "With clang-18 18.1.3 --target=msp430 at -O1, -O2, -O3 and -Os (VERIFY off), does p521_mul_acc (p521/src/scalar_impl.h:130-149) lower its inlined p521_mul64 (116-124) and p521_u64_add3 (45-56) arithmetic to conditional branches on secret limbs, and how many per level?"
    why: "This record measures the p521_scalar_mul reduction branches at p521_u64_subb lines 65-66; no record reports whether the multiply-accumulate body itself branches at p521_mul64 lines 116-124 or p521_u64_add3 lines 45-56 for this compiler and target."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 msp430 p521_scalar_mul: mod-n borrow chain secret branches

## What the text says

p521_scalar_mul (p521/src/scalar_impl.h lines 288-332) builds the product
through p521_mul_acc (lines 130-149) and folds mod n at lines 323-324 with
p521_sc_gte_n (73-81) and p521_sc_csub_n (90-101), both calling
p521_u64_subb (59-70). On 16-bit MSP430 the 32-bit fallback at lines 64-68 is
selected because the target has no native __int128. p521/README.md:65-71 lists
constant-time scalar arithmetic among the secret paths; the caller at
p521/src/modules/schnorrsig/main_impl.h:66 multiplies the secret key sk.

## The issue

Compiled with clang 18.1.3 --target=msp430 at -O1, -O2, -O3 and -Os, the
wrapper has 15/37/55/15 conditional branches. The GNU MSP430 simulator on
eight input pairs shows 12/16/16/12 reached branches taking both directions,
with secret sites at subb lines 65-66 at every level, beside the public
p521_mul_acc latches 300/302/312/314 and the loop latches 76, 92 and 96.
x86-64 controls have only 10/2/5/4 (clang-18) and 0/0/0/0 (gcc-13) public
loop-latch jumps.

## Does it matter

Those branches compare secret limbs and borrows, so timing or branch state
leaks the secret scalar's borrow pattern; the product is unchanged.

## What would fix it

Use branchless borrow extraction in the p521_u64_subb fallback, or a compiler
barrier, or document the 16-bit-target limitation.

## Words I introduce

- 32-bit fallback: the #else branch of p521_u64_subb at scalar_impl.h lines
  64-68, selected when the target has no native __int128.
- msp430-elf-run: the GNU MSP430 instruction-set simulator used here to tally
  per-branch taken/not-taken outcomes of the compiled code.

## Prior art and differences

FND-282117 covers msp430-elf-gcc p521_mul_acc, FND-171169 covers Clang msp430
field mul/sqr, and FND-357202/FND-355028/FND-352923/FND-356335 cover other
scalar functions for clang-18 msp430. No record reports the clang-18 18.1.3
--target=msp430 lowering of p521_scalar_mul.
