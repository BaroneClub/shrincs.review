---
id: "FND-357240"
type: "finding"
title: "avr-gcc 7.3.0 lowers the p521_scalar_set_b66 line-218 hi != 0 test to a secret branch on AVR"
summary: "In libsecp521r1 at 5576d1da, avr-gcc 7.3.0 (atmega328p/atmega2560) lowers the p521_scalar_set_b66 line-218 hi != 0 term to call __cmpdi2_s8 followed by a breq/brne at -O1..-Os in both widths; simavr shows both directions; x86-64 controls have no secret branch."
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
task: "TASK-109598"
lease: "LSE-408680"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_scalar_set_b66 (p521/src/scalar_impl.h:209-224)
  computes ov = (int)(hi != 0) | p521_sc_gte_n(w) at line 218 with bitwise OR
  and no conditional in C; under avr-gcc (GCC) 7.3.0 at -O1, -O2, -O3 and -Os
  for atmega328p and atmega2560 the (int)(hi != 0) term compiles to a call of
  the libgcc helper __cmpdi2_s8 followed by a conditional branch on its result,
  where hi = w[8] >> 9 comes from the first two bytes of the 66-byte input.
  The function is reached on secret input at ecdsa_impl.h:196 (the r.x bytes of
  the nonce point during signing) and through p521_scalar_set_b66_seckey at
  p521_impl.h:595 with the secret key; a live simavr run shows the branch taken
  and not taken depending only on hi while the returned scalar and overflow flag
  stay correct. Returned values are unchanged; kept low following the sibling
  findings FND-290134, FND-295882 and FND-294350, all rated low.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_set_b66 (p521/src/scalar_impl.h:209-224) reads eight big-endian
  64-bit words into w[0..7] at lines 213-215, sets w[8] = (bin[0] << 8) | bin[1]
  at line 216, hi = w[8] >> 9 at line 217 (the top seven bits of bin[0]),
  ov = (int)(hi != 0) | p521_sc_gte_n(w) at line 218, writes *overflow at
  lines 219-221 when the pointer is non-NULL, and calls p521_scalar_set_b66_wide
  at line 222. The C source has only fixed loops, bitwise OR and one pointer
  test. Compiled with avr-gcc (GCC) 7.3.0 (Debian 1:7.3.0+Atmel3.7.0-1),
  -ffreestanding, VERIFY off, EXHAUSTIVE_TEST_ORDER off, for both
  -mmcu=atmega328p and -mmcu=atmega2560, at -O1, -O2, -O3 and -Os, and for both
  the default 21x25 width and -DUSE_FORCE_WIDEMUL_INT128_STRUCT (9x58), the
  emitted p521_scalar_set_b66 body has 3, 3, 2 and 3 conditional branches at
  -O1, -O2, -O3 and -Os (identical for both MCUs and both widths): at line 213
  (read loop latch, public), at line 219 (the overflow != NULL pointer test,
  public) and at line 218. The line-218 branch (breq at -O1, -O2 and -O3, brne
  at -Os) follows a call of the libgcc helper __cmpdi2_s8 that compares hi with
  zero; at -O2 atmega328p the sequence is call __lshrdi3 (hi = w[8] >> 9),
  ldi r26,0, call __cmpdi2_s8, breq .text+0xdcc8, and the branch target zeroes
  the r16:r17 pair that is ORed into the p521_sc_gte_n result at r30:r31, so
  the branch is taken exactly when hi == 0. A live simavr run of the linked
  atmega328p firmware over six 66-byte inputs (hi == 0 for bin[0] in {0x00,
  0x01}, hi != 0 for bin[0] in {0x02, 0xfe}) shows the line-218 branch taken
  for the hi == 0 inputs and not taken for the hi != 0 inputs at -O1, -O2, -O3
  and -Os, in both widths, with the firmware checking the returned scalar and
  overflow on every run (ok flag 0xAA). With the same probe gcc-13 13.3.0
  x86-64 has 0 conditional branches in p521_scalar_set_b66 at all four levels
  and both widths, and clang-18 18.1.3 x86-64 keeps only public loop latches
  and the overflow != NULL pointer test (8/3/1/7 branches for 21x25 and
  8/3/1/5 for 9x58 at -O1/-O2/-O3/-Os; the hi != 0 term is computed with
  setae/cmov).
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is an 8-bit AVR microcontroller (atmega328p or atmega2560) compiled with avr-gcc (GCC) 7.3.0 (Debian 1:7.3.0+Atmel3.7.0-1) at -O1, -O2, -O3 or -Os, -ffreestanding, VERIFY off, EXHAUSTIVE_TEST_ORDER off; the scalar helpers are field-width independent and the result is identical for the default 21x25 and the forced 9x58 (-DUSE_FORCE_WIDEMUL_INT128_STRUCT) builds."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; compile-only assembly (-S/-c) was produced from the unmodified headers, and the only executed code is a local firmware (fw_avr_setb66.c) that includes the unmodified headers and was run in simavr with the avr-gdb stub; no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count or power during p521_scalar_set_b66 learns the top-seven-bit zero test of the first input byte (bin[0] >> 1), i.e. whether bin[0] is 0x00 or 0x01; the returned scalar and overflow flag are unchanged."
evidence: >-
  Compile-only assembly audit plus live simavr execution of unmodified
  rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258.
  git hash-object matched the pinned manifest: p521/src/scalar_impl.h
  8278df4baf268279963cdadd4825db7f699ccb2d, p521/src/scalar.h
  164c97e260fc3186ec65b413963686a74d06971b, p521/src/p521_impl.h
  96863a2cd061c76388cd4fe181b1edc6cbefa648, p521/src/curves/secp521r1.h
  76a696973965b6a16b1ebf3c4aab824aba6760aa, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42, p521/src/ctime_tests.c
  ae2df246c225fc0d39776ca1858ed25c598b32b4, src/util.h
  3a8797debe09271ebc3a9519e16d6a8fba2d48c3; p521/src/ecdsa_impl.h
  f61260705520175d241c32ecf8130f8cc4021869 is not listed in the pin path
  manifest and is cited by path and blob. avr-gcc 7.3.0 -O1/-O2/-O3/-Os for
  atmega328p and atmega2560, 21x25 and 9x58: the p521_scalar_set_b66 body has
  3/3/2/3 conditional branches, three of them (two at -O3) at lines 213, 219
  and 218; the line-218 branch follows call __cmpdi2_s8 and is breq except at
  -Os where it is brne. Evidence file
  findings/FND-357240/evidence/avr-gcc-7.3.0-set_b66.txt records commands,
  compiler versions, pinned blob hashes, the per-level and per-mcu branch table,
  the line-218 addresses and the verbatim -O2 listing.
  findings/FND-357240/evidence/simavr-avr-gcc-7.3.0-set_b66.txt records the
  firmware, the six input vectors and the SREG transcript at the line-218
  branch (8 hits with Z=1, 4 with Z=0 per build) and the ok flag.
evidence_receipts:
  - claim: "p521_scalar_set_b66 (scalar_impl.h:209-224) computes hi = w[8] >> 9 at line 217 and ov = (int)(hi != 0) | p521_sc_gte_n(w) at line 218 with bitwise OR and no conditional; *overflow is written at lines 219-221."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "avr-gcc 7.3.0 at -O1/-O2/-O3/-Os for atmega328p and atmega2560, 21x25 and 9x58, emits call __cmpdi2_s8 followed by a conditional branch attributed to scalar_impl.h:218 in p521_scalar_set_b66; the body has 3/3/2/3 branches (lines 213, 219 public and 218)."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S/-c) of unmodified headers through one wrapper probe; no dynamic measurement in this receipt."
    evidence_path: "findings/FND-357240/evidence/avr-gcc-7.3.0-set_b66.txt"
  - claim: "Live simavr execution of the linked atmega328p firmware shows the scalar_impl.h:218 branch taken for the hi == 0 vectors and not taken for the hi != 0 vectors at -O1/-O2/-O3/-Os in both widths, and the firmware ok flag reads 0xAA (returned scalar and overflow correct on all six vectors)."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Simulated execution (simavr AVR simulator, avr-gdb stub), six input classes, two repeats each, atmega328p only; atmega2560 was compiled but not simulated."
    evidence_path: "findings/FND-357240/evidence/simavr-avr-gcc-7.3.0-set_b66.txt"
  - claim: "Controls: gcc-13 13.3.0 x86-64 has 0 conditional branches in p521_scalar_set_b66 at -O1..-Os for both widths; clang-18 18.1.3 x86-64 keeps only public loop latches and the overflow != NULL pointer test and computes hi != 0 with setae/cmov."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only comparison on x86-64; no runtime measurement."
    evidence_path: "findings/FND-357240/evidence/avr-gcc-7.3.0-set_b66.txt"
  - claim: "p521_scalar_set_b66 is called on secret inputs at ecdsa_impl.h:196 (r.x bytes of the nonce point during signing) and via p521_scalar_set_b66_seckey at p521_impl.h:595; p521/README.md:65-71 lists constant-time scalar arithmetic among the constant-time secret paths."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README and p521_impl.h; ecdsa_impl.h is not listed in the pin path manifest and is cited by path and blob."
finder_confidence: 0.9
prior_art: "Checked merged records and open PRs with MCP search on avr-gcc 7.3.0 p521_scalar_set_b66, avr-gcc 7.3.0 scalar_add/is_high/cadd_bit, set_b66 hi != 0, and gh pr list --state all for 'p521_scalar_set_b66', 'avr-gcc 7.3.0', 'set_b66 hi' and 'm68k'; the state-dir drafts and wNNN progress notes; and duplicate_check on the finding title and both follow-up titles (all duplicate: false). FND-294350 (merged) reports or1k-elf-gcc 13.2.0 branching on p521_scalar_set_b66 hi != 0 at line 218; FND-356243 (merged) reports sparc clang-18 9x58 set_b66 line-218 branches; FND-356074 (merged) is clang-18 ppc32 set_b66 overflow-flag branch; FND-356203 (merged) is clang-18 s390x set_b66; FND-295882 (merged) is avr-gcc 7.3.0 on p521_scalar_set_b66_seckey line 230, not the line-218 branch inside set_b66 (its follow-up LEAD-auto-FND-295882-1 asks this exact question); FND-355395 (merged) is avr-gcc 7.3.0 9x58 normalize line 64; FND-280535 (merged) is avr-gcc 7.3.0 9x58 field mul/sqr. Closed PR 209550 (FND-275973, closed 2026-12-27 by the gate file-size failure on an oversized evidence file) claimed msp430-elf-gcc 9.3.1 and avr-gcc 7.3.0 on the same line-218 hi test without execution evidence; it never merged and its msp430 part remains unreported on main, so this record states the avr-gcc 7.3.0 cell with both widths, per-level counts and a live simavr run. None of the merged records reports the avr-gcc 7.3.0 9x58/21x25 lowering of p521_scalar_set_b66 line 218 with runtime branch-direction evidence."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "209-224"
    symbol: "p521_scalar_set_b66"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L209-L224"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "59-70"
    symbol: "p521_u64_subb"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L59-L70"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "73-81"
    symbol: "p521_sc_gte_n"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L73-L81"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar.h"
    blob: "164c97e260fc3186ec65b413963686a74d06971b"
    lines: "40-48"
    symbol: "p521_scalar_set_b66 declaration at L42"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar.h#L40-L48"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "590-598"
    symbol: "secp521r1_ec_seckey_verify calls p521_scalar_set_b66_seckey"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L590-L598"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-294350"
    note: "Merged or1k-elf-gcc 13.2.0 finding on the same p521_scalar_set_b66 line-218 hi != 0 test; different compiler and target."
  - type: "cites"
    target: "FND-295882"
    note: "Merged avr-gcc 7.3.0 finding on p521_scalar_set_b66_seckey line 230; this record is the line-218 branch inside p521_scalar_set_b66 itself."
  - type: "cites"
    target: "FND-356243"
    note: "Merged clang-18 sparc 9x58 set_b66 line-218 finding; different compiler and target."
  - type: "cites"
    target: "FND-355395"
    note: "Merged avr-gcc 7.3.0 9x58 normalize line-64 finding; different function and mechanism."
  - type: "cites"
    target: "FND-280535"
    note: "Merged avr-gcc 7.3.0 9x58 field mul/sqr branches; different function."
follow_ups:
  - title: "At atmega2560 with avr-gcc 14.3.0, is the p521_scalar_set_b66 overflow zero test branchless?"
    question: "With avr-gcc 14.3.0 at -mmcu=atmega2560 and -mmcu=atmega328p at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_set_b66 (p521/src/scalar_impl.h:209-224) compile the (int)(hi != 0) term at line 218 to a conditional branch on hi, and how many branches remain in the body per level?"
    why: "FND-174159 (merged) reports avr-gcc 14 bit-branching libgcc __muldi3 in p521_scalar_mul and set_b66_wide, not the line-218 hi test; this record covers avr-gcc 7.3.0 and FND-294350 is or1k."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang-18 --target=avr compile the p521_scalar_set_b66 overflow zero test to a branch?"
    question: "With clang-18 18.1.3 --target=avr -mmcu=atmega328p and -mmcu=atmega2560 at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_set_b66 (p521/src/scalar_impl.h:209-224) compile the (int)(hi != 0) term at line 218 to a conditional branch, or does the AVR clang backend emit a branchless set or compare?"
    why: "FND-296355 (merged) reports clang-18 AVR scalar_cond_negate and is_zero branches, and FND-299049 its is_zero and 9x58 work; no record reports clang-18 AVR on p521_scalar_set_b66 itself, where avr-gcc 7.3.0 branches."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# avr-gcc 7.3.0 lowers the p521_scalar_set_b66 line-218 hi != 0 test to a secret branch on AVR

## What the text says

p521_scalar_set_b66 (p521/src/scalar_impl.h:209-224) forms hi = w[8] >> 9 at
line 217 and ov = (int)(hi != 0) | p521_sc_gte_n(w) at line 218 with bitwise
OR and no conditional; *overflow is written at lines 219-221 and
p521_scalar_set_b66_wide called at line 222.

## The issue

This finding is about libsecp521r1, not SHRINCS itself. Compiled with avr-gcc
7.3.0 for ATmega328P and ATmega2560 at -O1, -O2, -O3 and -Os (21x25 and
9x58), the emitted body has 3, 3, 2 and 3 conditional branches. Lines 213
and 219 are public loop and pointer tests; line 218 follows call __cmpdi2_s8
on hi (breq at -O1..-O3, brne at -Os). In a simavr run of the linked firmware
over six 66-byte inputs the branch was not taken on the 8 hits with hi == 0
and taken on the 4 hits with hi != 0 at every level, with correct results.
x86-64 gcc-13 and clang-18 keep no secret branch there.

## Does it matter

The helper runs on secret nonce and key bytes (ecdsa_impl.h:196,
p521_impl.h:595). Timing or power learns whether bin[0] is 0x00 or 0x01;
returned values are unchanged.

## What would fix it

Mask or fold hi so avr-gcc 7.3.0 does not call __cmpdi2_s8, or document the
branch.

## Words I introduce

- hi: w[8] >> 9, the top seven bits of the first input byte bin[0].
- line-218 branch: the conditional branch at scalar_impl.h:218 emitted after
  call __cmpdi2_s8, breq at -O1/-O2/-O3 and brne at -Os.
- 9x58 / 21x25: the two field backends selected by
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT and the default 64-bit build; the scalar
  helpers are the same source for both.

## Prior art and differences

FND-294350 (merged) reports or1k-elf-gcc 13.2.0 branching on the same line-218
hi != 0 test; FND-356243 (merged) reports clang-18 sparc 9x58 set_b66 line-218
branches; FND-356074 and FND-356203 (merged) are clang-18 ppc32 and s390x
set_b66 findings; FND-139327 (merged) reports clang 21.1.8 on line 218 for
Cortex-M0/PPC32. FND-295882 (merged) is the avr-gcc 7.3.0 finding on
p521_scalar_set_b66_seckey line 230 (its first follow-up question asks about
this line-218 branch inside set_b66). FND-355395 (merged) reports avr-gcc
7.3.0 9x58 normalize line 64 and FND-280535 (merged) its 9x58 field mul/sqr.
A closed, unmerged PR 209550 (FND-275973) claimed the msp430-elf-gcc 9.3.1
and avr-gcc 7.3.0 line-218 hi test from assembly only; it was closed on
2026-12-27 after failing the gate file-size rule on an oversized evidence
file, and no merged record covers the avr-gcc 7.3.0 cell. This record adds the
per-level and per-mcu counts for both widths and a live simavr run showing the
branch taken and not taken.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258. Wrapper int w1872_set_b66(p521_scalar
*r, const unsigned char *bin, int *ov) calls p521_scalar_set_b66(r, bin, ov)
over the unmodified pinned header with VERIFY off; counts are conditional
branch instructions in the emitted p521_scalar_set_b66 body, attributed with
avr-addr2line to scalar_impl.h lines:

| avr-gcc 7.3.0 | -O1 | -O2 | -O3 | -Os |
| --- | --- | --- | --- | --- |
| atmega328p 9x58 | 3 (213,219,218) | 3 (213,219,218) | 2 (219,218) | 3 (213,219,218 brne) |
| atmega2560 9x58 | 3 (213,219,218) | 3 (213,219,218) | 2 (219,218) | 3 (213,219,218 brne) |
| atmega328p 21x25 | 3 (213,219,218) | 3 (213,219,218) | 2 (219,218) | 3 (213,219,218 brne) |
| atmega2560 21x25 | 3 (213,219,218) | 3 (213,219,218) | 2 (219,218) | 3 (213,219,218 brne) |

Dynamic check: the same header was included in the freestanding firmware
fw_avr_setb66.c (six 66-byte vectors, each twice), linked with avr-libc and
run under simavr with the avr-gdb stub; the line-218 branch was reached 12
times per build with Z=1 on the 8 hi == 0 hits and Z=0 on the 4 hi != 0 hits,
at -O1, -O2, -O3 and -Os for atmega328p in both widths, and the return values
matched on every vector. The evidence files record commands, versions, the
branch table, the -O2 listing and the transcripts.

The title's line-218 refers to scalar_impl.h:218 in the pinned header.
