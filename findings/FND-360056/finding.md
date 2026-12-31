---
id: "FND-360056"
type: "finding"
title: "clang-18 18.1.3 --target=avr atmega2560 miscompiles the p521_scalar_set_b66 read_be64 loop"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=avr -mmcu=atmega2560 at -O1/-O2/-Os emits ori-based word offsets on an unaligned stack base in the p521_scalar_set_b66 read_be64 loop; p521_scalar_set_b66(1) returns 0 instead of 1 (avr-gdb sim and qemu-system-avr)."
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
task: "TASK-108768"
lease: "LSE-411692"
finding_type: "impl-bug"
claimed_severity: "medium"
severity_argument: >-
  Fits the medium row of policy/severity.yaml: a concrete functional deviation
  in a referenced implementation on a target it is intended to build for
  (clang-18 18.1.3 --target=avr, -mmcu=atmega2560). p521_scalar_set_b66 is the
  66-byte scalar loader used by verification and key/nonce parsing, and on
  this build it returns zero for the canonical encoding of 1 at -O1/-O2/-Os
  and wrong limbs at -O0. Kept medium rather than high because the wrong code
  appears only at some optimisation levels on this secondary 8-bit target.
claim: >-
  In rbitcoin-org/libsecp521r1 at commit 5576d1da (PIN-EXT-ext-libsecp521r1),
  p521_scalar_set_b66_wide (p521/src/scalar_impl.h:176-207) fills uint64_t
  w[9] in the 8-iteration loop at lines 180-182, and p521_scalar_set_b66
  (lines 209-224) repeats the same loop at lines 213-215 before calling
  set_b66_wide at line 222. Built with clang-18 18.1.3 (1ubuntu1)
  --target=avr -mmcu=atmega2560 at -O1/-O2/-Os (VERIFY off, 21x25 default),
  the -O2 main of a wrapper calling p521_scalar_set_b66 on the 66-byte
  big-endian encoding of 1 has 262 instructions identical to the atmega328p
  build apart from addresses; it addresses w[i]'s four 16-bit words with
  ori r30,4 / ori r24,6 / plain / ori r20,2 on r20:r21 = r10+8*i, valid
  only when that base is 8-byte aligned. On atmega2560 (avr6, 3-byte CALL
  return address) the loop frame base Y is 0x21AE and r10=Y+1=0x21AF (low
  bits 0..2 set), so all four stores land at 0x21AF and w stays zero; on
  atmega328p (2-byte return) Y+1=0x8B0 is aligned and the same code returns
  1. Emulated with avr-gdb 13.2 target sim: p521_scalar_set_b66(1) gives
  d[0]=0 at -O1/-O2/-Os and d[0]=0x6d, d[8]=0x6a at -O0 (expected d[0]=1);
  -O3 gives 1. avr-gcc 7.3.0 at all -O levels and x86-64 gcc-13/clang-18
  return 1.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is clang-18 18.1.3 (1ubuntu1) --target=avr -mmcu=atmega2560 at -O0, -O1, -O2 or -Os, -ffreestanding -fno-builtin, VERIFY off, default 21x25 (SECP256K1_WIDEMUL_INT64) field representation; -O3 is the control."
  - "Source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only on unmodified headers with a declarative-only freestanding libc header shim, objects were linked with avr-gcc 7.3.0 crt0/libgcc for the same -mmcu, and the ELF was run under avr-gdb 13.2 target sim and qemu-system-avr 8.2.2; no upstream test, script or binary was linked or executed."
evidence: >-
  Compile-only assembly audit plus avr-gdb 13.2 target sim and
  qemu-system-avr 8.2.2 emulation of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the
  pin: p521/src/scalar_impl.h 8278df4baf268279963cdadd4825db7f699ccb2d,
  src/util.h 3a8797debe09271ebc3a9519e16d6a8fba2d48c3, p521/src/scalar.h
  164c97e260fc3186ec65b413963686a74d06971b, p521/src/field_impl.h
  9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46. clang-18 --target=avr
  -mmcu=atmega2560 -O2 compiles the loop of scalar_impl.h:180-182 (inlined
  secp256k1_read_be64, util.h:428-437) into four 16-bit stores at offsets
  4,6,0,2 selected by ori on the low byte of w+8*i. Running the -O2 wrapper
  in avr-gdb 13.2 target sim gives d[0]=0 for input 1 at -O1/-O2/-Os and
  d[0]=0x6d,d[8]=0x6a at -O0; qemu-system-avr -machine mega2560 reproduces
  OUT=0 at 0x800248; atmega328p clang-18, avr-gcc 7.3.0 and x86-64 controls
  return 1. The evidence file
  findings/FND-360056/evidence/clang-18-avr-atmega2560-set-b66.txt records the
  commands, versions, pin hashes, disassembly excerpt, SP/Y register values
  and the emulation transcripts.
evidence_receipts:
  - claim: "p521_scalar_set_b66_wide (scalar_impl.h:176-207) and p521_scalar_set_b66 (209-224) fill / read a local uint64_t w[9] with the 8-iteration secp256k1_read_be64 loop at lines 180-182 and 213-215."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=avr -mmcu=atmega2560 -O2 compiles the loop to ori-addressed stores (ori r30,4 / ori r24,6 / ori r20,2) on r20:r21 = r10 + 8*i with r10 = Y+1; the atmega2560 loop frame has Y=0x21AE and r10=0x21AF, so all four words store at 0x21AF."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S/-c) of the unmodified headers and a wrapper; the register values are read from the linked ELF under avr-gdb/qemu."
    evidence_path: "findings/FND-360056/evidence/clang-18-avr-atmega2560-set-b66.txt"
  - claim: "Emulating the compiled p521_scalar_set_b66 wrapper gives d[0]=0 for the encoding of 1 at -O1/-O2/-Os and d[0]=0x6d, d[8]=0x6a at -O0, while -O3, atmega328p clang-18, avr-gcc 7.3.0 at -O0..-Os/-O3 and x86-64 gcc-13/clang-18 give d[0]=1."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Instruction-level emulation of the linked AVR ELF (avr-gdb 13.2 target sim; key case reproduced with qemu-system-avr 8.2.2), not AVR hardware; one wrapper shape per optimisation level."
    evidence_path: "findings/FND-360056/evidence/clang-18-avr-atmega2560-set-b66.txt"
finder_confidence: 0.85
prior_art: "Checked merged records and open PRs with MCP search on clang-18 avr wrong result, avr set_b66 wrong limbs, avr miscompile uint64 loop, big-endian round-trip get_b66 set_b66, and gh pr list --state all --search 'avr miscompile' plus the lane drafts and wNNN notes. FND-295882 (accepted) and FND-174159 are AVR constant-time branch findings (avr-gcc 7.3.0 set_b66_seckey validity; avr-gcc 14 set_b66_wide bit-branching __muldi3); FND-225074, FND-296853, FND-297529 are clang-18 AVR secret-branch findings and report correct values. GRV-215293, GRV-079969, GRV-071773 and GRV-088998 are host-side null results on the get_b66/set_b66 round-trip. No record reports a clang-18 AVR wrong-result miscompile, the ori-addressed store, or p521_scalar_set_b66 returning zero for 1."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "176-182"
    symbol: "p521_scalar_set_b66_wide read_be64 loop"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L176-L182"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "209-224"
    symbol: "p521_scalar_set_b66"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L209-L224"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "428-437"
    symbol: "secp256k1_read_be64"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/util.h#L428-L437"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "GRV-215293"
    note: "Accepted host-side null result that get_b66 and set_b66 round-trip every a < n; this record reports the clang-18 AVR atmega2560 build where set_b66(1) returns 0."
  - type: "cites"
    target: "FND-295882"
    note: "Accepted avr-gcc 7.3.0 set_b66_seckey secret-branch finding (values correct); different compiler, mechanism and outcome."
follow_ups:
  - title: "Do other clang-18 atmega2560 loops that store uint64_t into a local array emit ori-addressed stores?"
    question: "With clang-18 18.1.3 --target=avr -mmcu=atmega2560 at -O1/-O2, do other pinned loops that store 64-bit values into a local array (for example p521_scalar_mul prod[], p521_mul_acc acc[], p521_modinv64 states, or the field 9x58 temporaries) also address 16-bit lanes with ori on an unaligned frame base and return wrong values?"
    why: "The scalar_set_b66 read_be64 loop is the first pinned atmega2560 loop found with ori-addressed stores; the same pattern may affect other 64-bit local arrays on this target."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: medium
  - title: "Does the ori-addressed store under clang-18 AVR also fire on atmega1280 or atmega1284p?"
    question: "On other >128 KB (3-byte CALL return address) AVR devices such as atmega1280/atmega2560 variants, and on 2-byte-PC devices with a differently padded caller frame, does clang-18 18.1.3 --target=avr miscompile the same ori-addressed 64-bit local array stores at -O1/-O2?"
    why: "The atmega328p build happens to be aligned while atmega2560 is shifted by the 3-byte return address; other avr6 devices and callers should show which builds are affected."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: medium
---

# clang-18 18.1.3 --target=avr atmega2560 miscompiles the p521_scalar_set_b66 read_be64 loop

## What the text says

p521_scalar_set_b66_wide (p521/src/scalar_impl.h:176-207) fills a local
uint64_t w[9] with the 8-iteration loop at lines 180-182,
`w[i] = secp256k1_read_be64(bin + 2 + 8 * (7 - i))`, folds the top seven bits
with p521_mul64 and p521_u64_add3 loops, reduces with p521_sc_gte_n and
p521_sc_csub_n, and clears w. p521_scalar_set_b66 (lines 209-224) repeats the
same 8-iteration loop at lines 213-215 for the overflow test and calls
p521_scalar_set_b66_wide at line 222.

## The issue

Built by clang-18 18.1.3 --target=avr -mmcu=atmega2560 at -O1/-O2/-Os (VERIFY
off, 21x25 default), the inlined loop at lines 180-182 does not produce the
expected limbs: p521_scalar_set_b66 on the 66-byte big-endian encoding of 1
returns d[0]=0 (expected 1). At -O0 the same call returns d[0]=0x6d and
d[8]=0x6a. At -O3 the result is correct.

## Does it matter

p521_scalar_set_b66 is the 66-byte scalar decoder used by verification and by
key/nonce parsing (p521_impl.h callers). On an atmega2560 build at -O1/-O2/-Os
it maps the scalar 1 to 0 and corrupts other limbs; any signature or key
operation that consumes that scalar sees a different value. The same source
compiled for atmega328p, with avr-gcc 7.3.0 for atmega2560, or for x86-64
returns 1.

## What would fix it

Compile with -O3 on this target, or make the AVR backend emit adiw/add-based
addresses instead of ori on the low byte for 16-bit word lanes, or align the
local 8-byte object. The pinned source itself does not depend on the frame
address.

## Words I introduce

- ori-addressed store: clang-18 AVR selects the four 16-bit lanes of an
  8-byte object with `ori r30,2|4|6` on the base pointer, which equals adding
  2/4/6 only when the low three bits of the base are zero.
- 3-byte return address: on avr6 devices (atmega2560) CALL pushes three bytes
  instead of two, shifting SP by one relative to atmega328p and leaving the
  loop frame base at 0x21AF instead of an 8-aligned address.

## Prior art and differences

Checked merged records and open PRs with MCP search on clang-18 avr wrong
result, avr set_b66 wrong limbs, avr miscompile uint64 loop, big-endian
round-trip get_b66 set_b66, gh pr list --state all --search 'avr miscompile',
and the lane drafts and notes. The existing AVR findings are constant-time
branch findings with correct values: FND-295882 (accepted, avr-gcc 7.3.0
set_b66_seckey validity branches), FND-174159 (avr-gcc 14 set_b66_wide
bit-branching libgcc __muldi3), FND-225074, FND-296853 and FND-297529
(clang-18 AVR secret branches). GRV-215293 and the other round-trip nulls
answer host builds. No record reports a clang-18 AVR wrong result, the ori
word-store pattern, or p521_scalar_set_b66 returning zero for 1.

## Detail and evidence

The -O2 main of the wrapper compiled for atmega2560 and atmega328p is the same
262 instructions apart from symbol addresses and high-byte address constants.
The loop frame has Y=0x21AE on atmega2560 (avr-gdb SP=0x21AB after the 3-byte
CALL at probe_done, Y=0x21AE; qemu-system-avr PC 0x110 SP 0x21ab Y 0x21ae) and
Y=0x8AF on atmega328p. r10 = Y+1 is 0x21AF (low three bits 111) on atmega2560
and 0x8B0 (low three bits 000) on atmega328p. The compiler then emits
`ori r30,4`, `ori r24,6`, no ori, `ori r20,2` for the four 16-bit words of
w[i]; on atmega2560 all four ori results equal 0x21AF, so every word is stored
at the same address and w reads zero. qemu-system-avr shows OUT=0 at 0x800248
in the same run where OUT[3]=rd(INP+58)=1. Full transcript, disassembly excerpt
and control outputs are in
findings/FND-360056/evidence/clang-18-avr-atmega2560-set-b66.txt; the probe
sources are alongside it.

## Scope and method

Compile-only audit and instruction-level emulation of unmodified
rbitcoin-org/libsecp521r1 at commit 5576d1da. Wrappers call the pinned
p521_scalar_set_b66 on a 66-byte buffer and copy r.d[0], r.d[8], ov out; they
were compiled -O0..-O3/-Os -ffreestanding -fno-builtin, VERIFY off, with
clang-18 --target=avr for atmega2560/atmega328p, and with avr-gcc 7.3.0 for
controls, linked with avr-gcc crt0/libgcc, and run under avr-gdb 13.2 target
sim (key case under qemu-system-avr 8.2.2). x86-64 gcc-13 and clang-18
controls were built from the same C. No upstream test, script or binary was
linked or executed.
