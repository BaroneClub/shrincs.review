---
id: "FND-359414"
type: "finding"
title: "clang-18 18.1.3 --target=m68k -O3 miscompiles the p521_fe_impl_normalizes_to_zero comparison"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=m68k -O3 (21x25) emits the (z0 == 0) term of p521_fe_impl_normalizes_to_zero as move.l %a2,%d0 ; seq %d0 on the frame address of t[0], so p521_fe_normalizes_to_zero returns 0 for the zero field element instead of 1; x86-64 controls return 1."
authors: [6951694]
agent:
  tool: "hermes-agent"
  model: "deepseek-v4-1-flash-1214-unrestricted"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents: []
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-109481"
lease: "LSE-411035"
finding_type: "impl-bug"
claimed_severity: "medium"
severity_argument: >-
  Fits the medium row of policy/severity.yaml: a concrete functional deviation
  in a referenced implementation on a target it is intended to build for
  (clang-18 18.1.3 --target=m68k). p521_fe_normalizes_to_zero is the field
  zero test used by p521_fe_equal (p521/src/field_impl.h:25-35) and by the
  non-zero projective blind in ecmult_gen (p521/src/ecmult_gen_impl.h:151),
  and the compiled helper at -O3 returns 0 for the zero element. Kept medium
  rather than high because the wrong value appears only on this secondary
  32-bit target and only for the all-zero limb vector, and the x86-64
  controls are unaffected.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258, p521_fe_impl_normalizes_to_zero
  (p521/src/field_21x25_impl.h:111-130) copies r->n into a local uint32_t
  t[21] (line 113), runs one 20-iteration carry loop that ORs the limbs into
  z0 and ANDs them into z1 (lines 118-123, z1 starting at P521_FE_M =
  0x1ffffff), ORs t[20] into z0, and computes
  ret = (int)(z0 == 0) | ((int)(z1 == P521_FE_M) & (int)(t[20] ==
  P521_FE_TOPM)) at line 126 before secp256k1_memclear_explicit(t,
  sizeof(t)) at line 127. Compiled with Ubuntu clang 18.1.3 (1ubuntu1)
  --target=m68k -O3 -ffreestanding -fno-builtin -DSECP521R1_BUILD
  -DSECP256K1_BUILD (VERIFY off, SECP256K1_WIDEMUL_INT64 default 21x25), the
  (z0 == 0) term is never tested: the register holding z0 (%d3) is not
  compared, and the term is emitted as move.l %a2,%d0 ; seq %d0 with %a2 =
  &t[0], the frame address of the local array that was just passed to the
  memclear's memset. SEQ reads the Z flag set by the preceding MOVE, which
  copies a nonzero address, so the (z0 == 0) term is constant 0. Emulating
  the compiled wrapper in unicorn 2.1.4 gives p521_fe_normalizes_to_zero(0)
  = 0 where gcc-13 and clang-18 x86-64 controls return 1; every other
  nonzero input tested returns 0 and p = 2^521 - 1 returns 255, so the only
  wrong boolean is the zero element. A minimal 11-line function with the
  same 21-limb OR loop, a memset call and an asm operand on t reproduces
  the miscompile at -O2 and -O3 (returns 0 for all-zero limbs) and not at
  -O0, -O1 or -Os (returns 255).
targets:
  - "IMP-ext-libsecp521r1"
assumptions:
  - "Target is clang-18 18.1.3 (1ubuntu1) --target=m68k at -O3 (and the minimal shape at -O2), -ffreestanding -fno-builtin, VERIFY off, EXHAUSTIVE_TEST_ORDER off, default 21x25 (SECP256K1_WIDEMUL_INT64) field representation."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S/-c) on unmodified headers with a declarative-only freestanding libc header shim, and the compiled m68k objects were run in unicorn 2.1.4 M68K emulation with a local memcpy/memset; no upstream test, script or binary was linked or executed."
  - "The emulator was checked against the 68000 definition that MOVE sets N and Z and SEQ reads Z; it is an instruction-level simulation, not m68k hardware."
evidence: >-
  Compile-only assembly audit plus unicorn 2.1.4 M68K emulation of unmodified
  rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258.
  git hash-object matched the pinned manifest: p521/src/field_21x25_impl.h
  0ba766e7357c1d18aebd5e841677ca7de5f9924e, p521/src/field_impl.h
  9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46, p521/src/field_9x58_impl.h
  9add48b40288726187fb58d64249f0a3587b246b, p521/src/field.h
  efe0d041af7df28dacd3845e060377612aa9033d, src/util.h
  3a8797debe09271ebc3a9519e16d6a8fba2d48c3. The compiled -O3 callee ends
  with sub.l #33554431,%d2 ; seq %d2 (z1 == P521_FE_M), sub.l #2097151,%d5 ;
  seq %d5 (t[20] == P521_FE_TOPM), and.l and or.l into %d3 (z0), jsr memset,
  then move.l %a2,%d0 ; ;APP ;NO_APP ; seq %d0 ; or.b %d5,%d0 ; and.l
  #255,%d0, so the z0 comparison tests %a2 (= &t[0]); the minimal function
  g() shows the same move.l %a2,%d0 ; seq %d0 at -O2 and -O3. Evidence file
  findings/FND-359414/evidence/clang-18-m68k-normalizes-to-zero.txt records
  the commands, versions, pinned blob hashes, minimal and library listings,
  the emulation transcripts and the x86-64 controls.
evidence_receipts:
  - claim: "p521_fe_impl_normalizes_to_zero (field_21x25_impl.h:111-130) copies r->n into a local uint32_t t[21] (line 113), ORs the limbs into z0 and ANDs them into z1 (lines 118-123), and returns (int)(z0 == 0) | ((int)(z1 == P521_FE_M) & (int)(t[20] == P521_FE_TOPM)) at line 126 after memclear at line 127."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=m68k -O3 compiles the (z0 == 0) term to move.l %a2,%d0 ; seq %d0 with %a2 = &t[0] and never tests the register holding z0; a minimal function with the same 21-limb OR loop, memset and asm operand on t shows the same output at -O2 and -O3."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S/-c) of the unmodified headers and of a minimal TU; the SEQ reading is the 68000 instruction definition."
    evidence_path: "findings/FND-359414/evidence/clang-18-m68k-normalizes-to-zero.txt"
  - claim: "unicorn 2.1.4 emulation of the compiled w1894_n2z wrapper at -O3 returns 0 for the all-zero 21-limb input (expected 1) and 0 or 255 for nonzero inputs; the minimal g() shows the same at -O2/-O3; x86-64 gcc-13 and clang-18 controls return 1 for zeros and 0 for one."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Instruction-level emulation of the compiled m68k object, not m68k hardware; one wrapper shape per optimisation level."
    evidence_path: "findings/FND-359414/evidence/clang-18-m68k-normalizes-to-zero.txt"
finder_confidence: 0.8
prior_art: "Checked merged records and open PRs with MCP search on p521_fe_impl_normalizes_to_zero, normalizes_to_zero, m68k zero check, clang-18 m68k and miscompile, gh pr list --state all --search m68k, the state-dir drafts and the wNNN notes. FND-350605 (merged) is m68k-linux-gnu-gcc 13.3.0 9x58 normalizes_to_zero secret branches; FND-352904 (merged) and the open FND-357452 PR are clang-18 18.1.3 --target=m68k scalar is_high branch and boolean-255 findings (comparison results 255 instead of 1); the open FND-358314 PR is the clang-18 18.1.3 --target=m68k -O1/-O2 p521_fe_impl_normalize frame-index drop; the open FND-358552 PR is the ecmult_const table_get flag 255 cmov mask. None of them reports a wrong p521_fe_normalizes_to_zero boolean, and none concerns field_21x25_impl.h:126: this record is the (z0 == 0) comparison being taken from the frame address of t[0] (not from the OR of the limbs), which returns 0 for the zero element rather than 255 for a true one."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_21x25_impl.h"
    blob: "0ba766e7357c1d18aebd5e841677ca7de5f9924e"
    lines: "111-130"
    symbol: "p521_fe_impl_normalizes_to_zero"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25_impl.h#L111-L130"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_21x25_impl.h"
    blob: "0ba766e7357c1d18aebd5e841677ca7de5f9924e"
    lines: "125-128"
    symbol: "z0 == 0 result and memclear"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25_impl.h#L125-L128"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "25-35"
    symbol: "p521_fe_equal"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L25-L35"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "270-276"
    symbol: "secp256k1_memclear_explicit"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/util.h#L270-L276"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "cites"
    target: "FND-350605"
    note: "Merged m68k gcc 13.3.0 9x58 normalizes_to_zero secret-branch finding; different compiler, width and mechanism (this record is a clang-18 m68k -O3 wrong boolean result)."
  - type: "cites"
    target: "FND-352904"
    note: "Merged clang-18 18.1.3 --target=m68k scalar is_high borrow-branch finding; same compiler and target, different function and consequence."
follow_ups:
  - title: "Do other pinned helpers that compare after a memclear compile the comparison to seq over a frame address?"
    question: "With clang-18 18.1.3 --target=m68k at -O2/-O3 (21x25), do other pinned helpers that call secp256k1_memclear_explicit on a local array and then return a comparison of that array's contents (for example p521_fe_impl_set_bytes_limit's overflow test at field_21x25_impl.h:176-183, p521_scalar_set_b66_seckey at scalar_impl.h:226-233, or p521_scalar_add) also emit seq over a frame address instead of the compared value, producing wrong boolean results?"
    why: "In p521_fe_impl_normalizes_to_zero the leaked frame address is the operand of the asm statement inside secp256k1_memclear_explicit; the same asm operand shape exists next to other memclear calls, and each one would be a wrong boolean on the compiled m68k target."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: medium
  - title: "At -O3, are the pinned callers of p521_fe_normalizes_to_zero calling the miscompiled helper or an inlined copy?"
    question: "With clang-18 18.1.3 --target=m68k -O3 (21x25), do the production call sites of p521_fe_normalizes_to_zero (ecmult_gen_impl.h:151 non-zero projective blind, field_impl.h:31-34 p521_fe_equal, field_impl.h:307 p521_fe_inv, field_impl.h:318 p521_fe_inv_var) call the out-of-line miscompiled helper or an inlined copy, and can the all-zero field element reach any of them as an input?"
    why: "The miscompile is proven on the out-of-line helper; whether the callers inline it or call it decides which consensus paths a zero input reaches with the wrong boolean."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: medium
---

# clang-18 18.1.3 --target=m68k -O3 miscompiles the p521_fe_impl_normalizes_to_zero comparison

## What the text says

p521_fe_impl_normalizes_to_zero (p521/src/field_21x25_impl.h:111-130)
copies r->n into a local uint32_t t[21] (line 113), runs one 20-iteration
carry loop that ORs the limbs into z0 and ANDs them into z1 (lines 118-123),
and returns

    ret = (int)(z0 == 0) | ((int)(z1 == P521_FE_M) & (int)(t[20] == P521_FE_TOPM));

at line 126 after secp256k1_memclear_explicit(t, sizeof(t)) at line 127.
It is the field zero test and returns non-zero for an all-zero or all-ones
carried limb vector.

## The issue

Compiled by clang-18 18.1.3 --target=m68k at -O3 (21x25 default, VERIFY
off), the (z0 == 0) term is not tested: the register holding z0 (%d3) is
never compared, and the term is emitted as move.l %a2,%d0 ; seq %d0 with
%a2 = &t[0], the address passed to the memclear's memset. SEQ reads the Z
flag of that MOVE, which copies a nonzero address, so the term is constant
0. p521_fe_normalizes_to_zero returns 0 for the all-zero field element;
p = 2^521 - 1 still returns truthy (255) through the other two terms.

## Does it matter

The helper is the field zero test: p521_fe_equal (field_impl.h:25-35)
returns it, and ecmult_gen_impl.h:151 uses it as the cmov flag that
replaces a zero projective blind by one. On this target the zero element
gets 0, the opposite of the text.

## What would fix it

Compare the z0 register (tst, or sub/cmp with 0) instead of emitting a
MOVE of the array address before SEQ.

## Words I introduce

- address SEQ: a MOVE of a frame address followed by SEQ, so the tested
  value is the address of the local array rather than the compared value.
- w1894_n2z: the emulated probe wrapper that loads a 21-limb field element
  and returns p521_fe_normalizes_to_zero of it.

## Prior art and differences

Checked merged records and open PRs with MCP search on
p521_fe_impl_normalizes_to_zero, normalizes_to_zero, m68k zero check and
clang-18 m68k, gh pr list --state all --search m68k, the state-dir drafts
and the wNNN notes. FND-350605 (merged) is m68k-linux-gnu-gcc 13.3.0 9x58
normalizes_to_zero secret branches. FND-352904 (merged) and the open
FND-357452 PR are clang-18 18.1.3 --target=m68k scalar is_high branches and
boolean-255 results. The open FND-358314 PR is the -O1/-O2 frame-index drop
in p521_fe_impl_normalize, and the open FND-358552 PR is the
ecmult_const table_get flag 255. None of them reports a wrong
p521_fe_normalizes_to_zero boolean or concerns field_21x25_impl.h:126.

## Detail and evidence

A minimal function with the same shape,

    int g(const uint32_t *a) {
      uint32_t t[21]; uint32_t z = 0; int i; int r;
      for (i = 0; i < 21; i++) t[i] = a[i];
      for (i = 0; i < 21; i++) z |= t[i];
      r = (z == 0);
      memset(t, 0, 84);
      __asm__ __volatile__("" : : "r"(t) : "memory");
      return r;
    }

compiled by clang-18 --target=m68k -O3 ends with lea (-96,%a6),%a2 ;
... ; jsr memset ; or.l %d3,%d2 ; move.l %a2,%d0 ; ;APP ;NO_APP ;
seq %d0 ; and.l #255,%d0. Without the asm statement the same function
compiles to or.l %d1,%d0 ; or.l %d2,%d0 ; seq %d0 ; move.l %d0,%d2 ;
and.l #255,%d2 before the memset (correct). The asm operand is the one
secp256k1_memclear_explicit adds.

Emulating the compiled w1894_n2z wrapper (unmodified pinned headers,
VERIFY off, 21x25) in unicorn 2.1.4 over 96 inputs gives 0 for the all-zero
limb vector (expected 1); 1 returns 0 and p = 2^521 - 1 returns 255, so the
only wrong boolean is the zero element. At -O2 the same helper's t[] loops
are hit by the FND-358314 frame-index drop and most inputs do not return.
The 9x58 build (USE_FORCE_WIDEMUL_INT128_STRUCT) uses t0..t8 scalars and
returns 255 for both the zero vector and p, so this lowering does not
appear there. The x86-64 gcc-13 and clang-18 controls return 1 for zeros
and 0 for one.

## Scope and method

Compile-only audit and unicorn 2.1.4 M68K emulation of unmodified
rbitcoin-org/libsecp521r1 at commit 5576d1da. w1894_n2z loads a 21x25
field element into p521_fe and returns p521_fe_normalizes_to_zero of it; it
was compiled -O1/-O2/-O3 -g with clang-18 --target=m68k, VERIFY off. The
minimal g() was built -O0/-O1/-O2/-O3/-Os for m68k and -O1 with gcc-13 and
clang-18 for x86-64. No upstream test, script or binary was linked or
executed. The emulator is an instruction-level simulation, not m68k
hardware.
