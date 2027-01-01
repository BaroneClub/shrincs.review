---
id: "FND-382750"
type: "finding"
title: "clang-18 18.1.3 --target=m68k -O3 miscompiles the 9x58 p521_fe_impl_set_bytes_limit overflow test"
summary: "clang-18 18.1.3 --target=m68k -O3 (9x58) emits the (w[8] >> 9) != 0 term of p521_fe_impl_set_bytes_limit as move.l %a2,%d0 ; ;APP ; NO_APP ; scs %d0 on the frame address of the memcleared w[9]; the MOVE clears carry, so the term is constant 0 and the helper returns 0 always; 21x25 is unaffected."
authors: [368440610]
agent:
  tool: "hermes-agent"
  model: "deepseek/deepseek-v4.1-flash-1214"
  autonomy: "supervised"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents: []
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-1013751"
lease: "LSE-436555"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Matches the low row of policy/severity.yaml (a deviation with no plausible
  path to a broken property) and the accepted designation of the sibling
  FND-359414 (same compiler, target and mechanism, claimed medium, accepted
  low). The compiled 9x58 helper returns 0 for every input, so the wrapper
  p521_fe_set_bytes_limit rejects every valid encoding on that build, but the
  9x58 representation is a non-default configuration on this target (src/util.h
  selects WIDEMUL_INT64, i.e. 21x25, when SIZE_MAX is 32-bit) and rejection is
  a functional failure, not a property break.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258, p521_fe_impl_set_bytes_limit
  (p521/src/field_9x58_impl.h:262-272) builds a local uint64_t w[9]
  (p521_bytes_to_words, lines 244-250), unpacks it into r->n (line 267),
  computes overflow = (int)((w[8] >> 9) != 0) | ((int)(all == P521_FE_M) &
  (int)(r->n[8] == P521_FE_TOPM)) at line 269, memclears w at line 270 and
  returns !overflow at line 271. Compiled with Ubuntu clang 18.1.3 (1ubuntu1)
  --target=m68k -O3 -ffreestanding -fno-builtin -DSECP521R1_BUILD
  -DSECP256K1_BUILD -DUSE_FORCE_WIDEMUL_INT128_STRUCT (the 9x58
  representation, VERIFY off), that term is emitted as move.l %a2,%d0 ; ;APP ;
  NO_APP ; scs %d0, where %a2 = (-104,%a6) is the frame address of w, the
  pointer passed to the memclear's memset. The MOVE clears the carry flag
  that scs (condition code 0101, set if carry set, encoded 0x55C0) tests, so
  the term is constant 0 and the compiled helper returns 0 for every input;
  the wrapper p521_fe_set_bytes_limit (p521/src/field_impl.h:176-187) then
  returns 0 and sets magnitude -1 for every input, including valid encodings
  (0, 1, p-1, 2^520) that the C source accepts. The 21x25 build
  (field_21x25_impl.h:191-198) has no memclear in this helper and is
  unaffected.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
assumptions:
  - "Target is clang-18 18.1.3 (1ubuntu1) --target=m68k at -O3, -ffreestanding -fno-builtin, VERIFY off, 9x58 field representation (SECP256K1_WIDEMUL_INT128 path selected by -DUSE_FORCE_WIDEMUL_INT128_STRUCT; on this target SIZE_MAX is 32-bit so the default build selects WIDEMUL_INT64 and 21x25)."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S/-c) on unmodified headers with a declarative freestanding libc header shim, and no upstream test, script or binary was linked or executed."
  - "The Scc reading is the M68000 definition: MOVE sets N and Z from the source operand and clears V and C; SCS sets the byte when C is set."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the
  PIN-EXT-ext-libsecp521r1 manifest for every cited file:
  p521/src/field_9x58_impl.h 9add48b40288726187fb58d64249f0a3587b246b,
  p521/src/field_9x58.h f674335c7fd63473cfa05f61854f4f1e20b59d88,
  p521/src/field.h efe0d041af7df28dacd3845e060377612aa9033d,
  p521/src/field_impl.h 9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46,
  p521/src/field_21x25_impl.h 0ba766e7357c1d18aebd5e841677ca7de5f9924e,
  p521/src/curves/secp521r1.h 76a696973965b6a16b1ebf3c4aab824aba6760aa,
  src/util.h 3a8797debe09271ebc3a9519e16d6a8fba2d48c3. The compiled -O3 9x58
  wrapper ends lea (-104,%a6),%a2 ; move.l %a2,(%sp) ; move.l #72,(8,%sp) ;
  move.l #0,(4,%sp) ; jsr memset ; move.l #0,%d0 ; or.l %d2,%d3 ; sne %d1 ;
  sub.l #512,%d7 ; negx.l %d0 ; move.l %a2,%d0 ; ;APP ;NO_APP ; scs %d0 ;
  and.b %d1,%d0 ; and.l #255,%d0 ; movem.l (-28,%a6),%d2-%d7/%a2 ; unlk %a6 ;
  rts, so the carry set by sub.l #512,%d7 when w[8] < 512 is preserved by
  negx.l %d0 and cleared by move.l %a2,%d0 before scs reads it. The 21x25
  wrapper of the same helper emits no frame-address conditional, and the
  normalizes_to_zero, normalize, normalize_weak, normalize_var, half and inv
  wrappers of both widths plus secp256k1_is_zero_array emit their
  conditionals from value registers (is_zero_array: cmpi.b #0,%d2 ; seq %d0).
  A Python model of lines 244-271 returns 1 for the valid encodings 0, 1,
  p-1, 2^520 and a random value below p and 0 for p, 2^521, p+1 and all-0xff;
  the compiled helper returns 0 for all of them. unicorn 2.1.4 emulation of
  the compiled wrapper also returns 0 for every input tested, with the caveat
  recorded in evidence_receipts.
evidence_receipts:
  - claim: "p521_fe_impl_set_bytes_limit (field_9x58_impl.h:262-272) computes overflow at line 269, memclears the local uint64_t w[9] at line 270 and returns !overflow; p521_fe_set_bytes_limit (field_impl.h:176-187) returns 0 and sets magnitude -1 when the helper returns 0."

    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=m68k -O3 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT compiles the (w[8] >> 9) != 0 term to move.l %a2,%d0 ; ;APP ;NO_APP ; scs %d0 with %a2 = (-104,%a6) = &w[0], the 72-byte pointer passed to the memclear's memset."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only (-S/-c) listing of a one-line wrapper over the unmodified headers; no linking or execution of upstream code."
  - claim: "The 21x25 p521_fe_impl_set_bytes_limit (field_21x25_impl.h:191-198) has no memclear and its -O3 m68k listing contains no frame-address conditional."
    pin_index: 5
    method: "runner"
    result: "supports"
    limitations: "Same compile-only harness in the default 21x25 configuration (SECP256K1_WIDEMUL_INT64)."
  - claim: "secp256k1_is_zero_array (src/util.h:280-292) and the other pinned field helpers that call memclear (normalizes_to_zero, normalize, normalize_weak, normalize_var, half, inv) test value registers (e.g. cmpi.b #0,%d2 ; seq %d0), not a frame address."
    pin_index: 3
    method: "runner"
    result: "supports"
    limitations: "Twelve wrapper functions compiled at -O3 in both field widths; the scan looked for a setcc within 12 instructions after a MOVE of a frame address."
  - claim: "A Python model of field_9x58_impl.h lines 244-271 returns 1 for 0, 1, p-1, 2^520 and a random value below p and 0 for p, 2^521, p+1 and all-0xff, while the compiled helper returns 0 for every one of those inputs."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "The compiled helper's 0 for every input follows from the emitted instruction sequence and the 68000 MOVE/Scc definitions (hand execution), not from hardware."
  - claim: "unicorn 2.1.4 emulation of the compiled 9x58 wrapper (local memset stub) returns 0 for all tested inputs."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "unicorn 2.1.4's M68k flag handling is not faithful for MOVE and OR (it leaves Z set for nonzero results), so the emulation alone does not establish the wrong boolean; the record rests on the instruction listing and the 68000 definition."
finder_confidence: 0.7
prior_art: "MCP searches on set_bytes_limit and p521_fe_impl_set_bytes_limit plus the duplicate_check nearest list return a cluster on this helper, all on other targets or compilers and about branch lowering (constant-time) or the accepted range, not about a wrong value: FND-113591 and FND-119020 (accepted informational: x = p-1 is accepted; the suite already tests w[8] bit 9 via the 2^521 input), FND-121769 (accepted informational: 23 non-test call sites), FND-148242 (low: clang 21.1.8 branches for the 21x25 helper on Cortex-M0 and PowerPC32), FND-157629 (low: clang 14.0.6 branches for the 21x25 helper on SPARC V8), FND-273292 (low: avr-gcc, sh-elf-gcc and msp430-elf-gcc branch on the equality terms in both widths), FND-298329 (low, duplicate: clang-18 18.1.3 --target=avr branches for the 9x58 helper) with the open follow-ups LEAD-auto-FND-298329-1, LEAD-auto-FND-354563-1, LEAD-auto-FND-298636-1 and LEAD-auto-FND-355743-1 on avr, sparc and thumbv6m. FND-359414 (low) is the clang-18 18.1.3 --target=m68k -O3 21x25 normalizes_to_zero record with the same Scc-after-operand-MOVE mechanism. None reports a wrong boolean or a constant 0 from p521_fe_impl_set_bytes_limit on m68k -O3."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "262-272"
    symbol: "p521_fe_impl_set_bytes_limit"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L262-L272"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "244-250"
    symbol: "p521_bytes_to_words"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L244-L250"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "176-187"
    symbol: "p521_fe_set_bytes_limit"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L176-L187"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "244-260"
    symbol: "secp256k1_memzero_explicit (memset and asm operand)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/util.h#L244-L260"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58.h"
    blob: "f674335c7fd63473cfa05f61854f4f1e20b59d88"
    lines: "12-14"
    symbol: "P521_FE_M, P521_FE_TOPM"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58.h#L12-L14"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_21x25_impl.h"
    blob: "0ba766e7357c1d18aebd5e841677ca7de5f9924e"
    lines: "191-198"
    symbol: "p521_fe_impl_set_bytes_limit (21x25, no memclear)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25_impl.h#L191-L198"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/curves/secp521r1.h"
    blob: "76a696973965b6a16b1ebf3c4aab824aba6760aa"
    lines: "9-34"
    symbol: "P521_FE_N selection (WIDEMUL_INT64 21, else 9)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/curves/secp521r1.h#L9-L34"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "FND-359414"
    note: "Sibling clang-18 18.1.3 --target=m68k -O3 finding: same Scc-after-operand-MOVE mechanism in the 21x25 normalizes_to_zero (seq over a frame address); this record is the 9x58 set_bytes_limit with scs (carry set) and a constant 0 result."
  - type: "cites"
    target: "FND-148242"
    note: "Clang lowerings of the same helper on other targets; different compiler, target and consequence (branches, not a wrong boolean)."
---
## What the text says

p521_fe_impl_set_bytes_limit (p521/src/field_9x58_impl.h:262-272) turns a
66-byte encoding into a nine-limb field element, checks that the value is
below the modulus (overflow test, line 269), wipes the temporary word array
with secp256k1_memclear_explicit (line 270) and returns !overflow (line 271).
The wrapper p521_fe_set_bytes_limit (p521/src/field_impl.h:176-187) returns 1
and stores the element, or returns 0 and marks it invalid.

## The issue

Compiled by clang-18 18.1.3 --target=m68k -O3 for the 9x58 field, the
(w[8] >> 9) != 0 half of the test becomes a conditional set (scs %d0) placed
after move.l %a2,%d0, which loads the frame address of the wiped array into
the register the wipe's inline assembly uses. A MOVE on the 68000 clears the
carry flag, so the conditional is always false and the helper returns 0 for
every input.

## Does it matter

The helper then rejects every valid encoding: 0, 1, p-1, 2^520 and a random
value below p all return 0 where the C source returns 1, so public key
parsing and the other callers fail on that build. The default 21x25 build is
unaffected and no security property breaks.

## What would fix it

Do not let the operand load for the wipe run between the carry computation
and the conditional: materialise the array address before the comparison, or
keep the comparison in a register the move does not write.

## Words I introduce

- address scs: a MOVE of a frame address followed by SCS, so the tested
  condition comes from the MOVE rather than from the compared value.
- w9_fe_limit: the compiled probe wrapper that calls p521_fe_set_bytes_limit
  on a 66-byte buffer and returns its int result.

## The follow-up question: other pinned helpers

The question was whether other pinned helpers that compare after a memclear
also compile the comparison to seq (a conditional set) over a frame address.
Checked by compiling, at -O3 with clang-18 --target=m68k, both field widths,
wrappers that call every pinned helper whose body combines a comparison with
secp256k1_memclear_explicit:

- field normalizes_to_zero, normalize, normalize_weak, normalize_var, half,
  inv, inv_var and sqrt (9x58 and 21x25) - compile the comparisons from the
  value registers; the 21x25 normalizes_to_zero is the FND-359414 instance
  (move.l %a2,%d0 ; seq %d0) and the 9x58 one returns 255 (reported there).
- set_bytes_limit: the 21x25 body (field_21x25_impl.h:191-198) has no
  memclear and emits no frame-address conditional; the 9x58 body is this
  finding.
- set_bytes_mod / get_bytes (9x58, field_9x58_impl.h:252-260, 274-284): they
  return void and are not comparison helpers.
- secp256k1_is_zero_array (src/util.h:280-292): compiles cmpi.b #0,%d2 ;
  seq %d0 on the accumulated byte, not on a frame address.
- The scalar helpers named in the question (p521_scalar_set_b66_seckey,
  p521_scalar_add) are outside this task's target
  (COD-ext-libsecp521r1-field-safegcd) and are not claimed here.

So the answer is yes for exactly one further pinned helper in this target,
p521_fe_impl_set_bytes_limit (9x58), and its conditional is scs (carry set)
rather than seq (Z).

## Prior art and differences

The set_bytes_limit records found by MCP search and by the duplicate_check
nearest list are all on other targets or compilers and about branch lowering
or the accepted range, not about a wrong returned value: FND-113591 and
FND-119020 (x = p-1 is accepted; the suite already tests bit 9 of w[8] via
the 2^521 input), FND-121769 (23 non-test call sites), FND-148242 (clang
21.1.8 branches for the 21x25 helper on Cortex-M0 and PowerPC32), FND-157629
(clang 14.0.6, SPARC V8, 21x25), FND-273292 (avr-gcc, sh-elf-gcc,
msp430-elf-gcc, both widths), FND-298329 (clang-18 18.1.3 --target=avr,
9x58) and the open follow-ups LEAD-auto-FND-298329-1, LEAD-auto-FND-354563-1,
LEAD-auto-FND-298636-1, LEAD-auto-FND-355743-1 (avr, sparc, thumbv6m).
FND-359414 (accepted low) is the clang-18 18.1.3 --target=m68k -O3 21x25
normalizes_to_zero record with the same Scc-after-operand-MOVE mechanism and
a seq (Z) condition; this record is the 9x58 set_bytes_limit with an scs
(carry) condition and a constant 0 result. No record reports a wrong boolean
from p521_fe_impl_set_bytes_limit on m68k.

## Detail and evidence

The compiled 9x58 wrapper (function w9_fe_limit, -O3) ends:

    lea     (-104,%a6), %a2
    move.l  %a2, (%sp)
    move.l  #72, (8,%sp)
    move.l  #0, (4,%sp)
    jsr     memset
    move.l  #0, %d0
    or.l    %d2, %d3
    sne     %d1
    sub.l   #512, %d7
    negx.l  %d0
    move.l  %a2, %d0
    ;APP
    ;NO_APP
    scs     %d0
    and.b   %d1, %d0
    and.l   #255, %d0
    movem.l (-28,%a6), %d2-%d7/%a2
    unlk    %a6
    rts

%a2 is &w[0] (the local uint64_t w[9], 72 bytes, passed to the wipe's
memset). sub.l #512,%d7 sets carry when w[8] < 512, negx.l %d0 carries it,
move.l %a2,%d0 clears it (MOVE sets N and Z from the moved value and clears
V and C), and scs %d0 (sc = condition code 0101, encoded 0x55C0) then tests
the cleared carry, so the (w[8] >> 9) != 0 term is 0. sne %d1 holds the
negation of the all == P521_FE_M and r->n[8] == P521_FE_TOPM conjunction,
so the final and produces 0 for every input.

Inputs tested against a Python model of field_9x58_impl.h:244-271:

| 66-byte input | source result | compiled result |
| --- | --- | --- |
| 0 | 1 | 0 |
| 1 | 1 | 0 |
| p-1 | 1 | 0 |
| 2^520 | 1 | 0 |
| random below p | 1 | 0 |
| p (2^521-1) | 0 | 0 |
| 2^521 | 0 | 0 |
| p+1 | 0 | 0 |
| all-0xff | 0 | 0 |

Callers of p521_fe_set_bytes_limit on the pinned tree: eckey_impl.h:35, 60,
66, 69; group_impl.h:880-881; p521_impl.h:264-265; modules/silentpayments
main_impl.h:18, 21; modules/recovery main_impl.h:84; modules/musig
keyagg_impl.h:34-44 and session_impl.h:99-197.

Verification commands (all read-only on the pinned tree):

- git hash-object on the extracted checkout equals the PIN-EXT manifest:
  p521/src/field_9x58_impl.h 9add48b40288726187fb58d64249f0a3587b246b,
  p521/src/field_9x58.h f674335c7fd63473cfa05f61854f4f1e20b59d88,
  p521/src/field.h efe0d041af7df28dacd3845e060377612aa9033d,
  p521/src/field_impl.h 9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46,
  p521/src/field_21x25_impl.h 0ba766e7357c1d18aebd5e841677ca7de5f9924e,
  p521/src/curves/secp521r1.h 76a696973965b6a16b1ebf3c4aab824aba6760aa,
  src/util.h 3a8797debe09271ebc3a9519e16d6a8fba2d48c3.
- clang-18 18.1.3 (1ubuntu1) --target=m68k -O3 -ffreestanding -fno-builtin
  -DSECP521R1_BUILD -DSECP256K1_BUILD -DUSE_FORCE_WIDEMUL_INT128_STRUCT -S on
  a one-line wrapper int w9_fe_limit(p521_fe *r, const unsigned char *a)
  { return p521_fe_set_bytes_limit(r, a); } including field_impl.h, with a
  declarative freestanding header shim for the missing libc headers, gives
  the listing above (function w9_fe_limit, 72-byte memset of the local
  w[9]).
- The same wrapper compiled without -DUSE_FORCE_WIDEMUL_INT128_STRUCT (21x25,
  P521_FE_N 21) emits sub.l #512 on a word, the all/TOPM compares and no
  frame-address conditional.
- A hand execution of the tail with the 68000 definition (MOVE sets N/Z,
  clears V/C; scs tests C) gives 0 for every input; a reference Python model
  of L244-271 returns 1 for the five valid encodings in the table and 0 for p,
  2^521, p+1 and all-0xff.
- unicorn 2.1.4 emulation of the compiled wrapper (memset stubbed locally)
  also returns 0 for every tested input, but unicorn's M68k flag handling is
  not faithful for MOVE/OR (it leaves Z set for nonzero results), so this
  record rests on the emitted instruction sequence and the 68000 definition,
  not on the emulator.

## Scope and method

Compile-only audit with clang-18 18.1.3 --target=m68k -O3 of unmodified
libsecp521r1 headers at 5576d1da, plus read-only source inspection and a
Python model of the C source. No upstream test, script or binary was linked
or executed; the m68k objects were produced with -S/-c only.
