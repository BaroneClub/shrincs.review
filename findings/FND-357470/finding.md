---
id: "FND-357470"
type: "finding"
title: "clang-18 18.1.3 s390x p521_scalar_set_b66_seckey inlines set_b66 to 41 branches at -O3"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=s390x-linux-gnu (z13, native __int128) inlines p521_scalar_set_b66 into p521_scalar_set_b66_seckey (scalar_impl.h:226-233) at -O3, giving the seckey wrapper 41 conditional branches on secret limbs; -O2 calls it out of line (29 in callee)."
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
task: "TASK-108765"
lease: "LSE-408956"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_scalar_set_b66_seckey is the 66-byte secret
  key and nonce load: p521_impl.h:538 and 546 call it on seckey66 and nonce66,
  then declassify only the returned valid bit. On s390x-linux-gnu with clang
  18.1.3 at -O3 the line-229 call inlines p521_scalar_set_b66 into the seckey
  wrapper, which then has 41 conditional branches on secret key limbs (37 at
  line 61, 3 at line 63, 1 at line 216); emulation shows 13 sites taking both
  directions. At -O2 the call stays out of line and the callee has 29 branches.
  An observer of timing, instruction path or branch state learns borrows and
  compares of the secret key. The validity bit and reduced scalar are
  unchanged; kept low following FND-356203 and FND-356486.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_set_b66_seckey (p521/src/scalar_impl.h:226-233) calls
  p521_scalar_set_b66(r, bin, &overflow) at line 229 on its 66-byte secret
  input, computes valid = (int)(!overflow) & (int)(!p521_scalar_is_zero(r)) at
  line 230, applies p521_scalar_cmov(r, &p521_scalar_zero, !valid) at line 231
  and returns valid. p521_scalar_set_b66 (lines 209-224) computes hi = w[8] >>
  9 at line 217, ov = (int)(hi != 0) | p521_sc_gte_n(w) at line 218, the
  overflow != NULL test at line 219, and calls p521_scalar_set_b66_wide at
  line 222; p521_sc_gte_n (lines 73-81) and p521_sc_csub_n (lines 90-102) call
  p521_u64_subb (lines 59-70), whose native arm at lines 60-63 is selected on
  s390x because __SIZEOF_INT128__ is 16. With VERIFY off and
  EXHAUSTIVE_TEST_ORDER off, a noinline wrapper int
  w1838_set_b66_seckey(p521_scalar *r, const unsigned char *b) compiled with
  Ubuntu clang 18.1.3 (1ubuntu1) --target=s390x-linux-gnu (default command
  line, identical to -march=z13) has 2, 0, 41 and 2 conditional branches at
  -O1, -O2, -O3 and -Os. At -O1 and -Os the two are loop latches of the inlined
  p521_scalar_is_zero (line 491) and p521_scalar_cmov (line 563) loops; lines
  230-231 are branchless at all four levels. At -O2 the wrapper has no branch
  because clang keeps the line-229 call out of line: p521_scalar_set_b66 has 29
  branches (1 at line 219, 26 at line 61, 2 at line 63), the set_b66 cell
  recorded in FND-356203. At -O3 clang inlines p521_scalar_set_b66 into the
  seckey wrapper, which then has 41 branches: 1 at line 216 (vecg/jlh on the
  top word), 37 at line 61 (clgrjhe, jlh, jl, jnl, je, cgije, cgijlh) and 3 at
  line 63 (jlh, je), against 39 in the standalone callee at the same level.
  Per limb clang compares a secret word with the constant n limb and branches
  around vchlgs and between constant-vector pairs. Emulating the compiled
  -O1..-O3 binaries built from the same pinned header (freestanding ELF linked
  with Ubuntu LLD 18.1.3, run under qemu-s390x-static 8.2.2 with -singlestep -d
  exec) on ten 66-byte big-endian inputs (0, 1, 2, n-1, n, n+1, 2^521-1, 2^521,
  2^528-1, pattern a5 3c..7e) returns valid == (0 < bin < n) and r == bin mod n
  (zeroed when invalid) exactly on every input at -O1/-O2/-O3; the emulation
  binary inlines set_b66 at all levels (15, 33 and 43 branches at -O1/-O2/-O3)
  and at -O3 13 of 43 branch sites take both directions (for example 0x100199e
  jl 6/4, 0x1001ad8 clgrjhe 3/7, 0x1001a6e cgije 5/5, 0x1001b98 jl 7/3); at -O2
  16 of 33. Controls with the same probe: the seckey wrapper is 4/0/0 with
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT, 2/0/0 with -march=z196, 2/0/0 with
  -march=z10 and 2/0/41 with -march=z15; the callee p521_scalar_set_b66 has 0
  with the forced struct, 1 at line 219 (overflow != NULL) with -march=z196,
  11/17 with -march=z10 and 29/39 with -march=z15 at -O2/-O3; x86-64 clang-18
  gives 0 and x86-64 gcc-13 gives 2 at -O2.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is s390x-linux-gnu compiled with clang 18.1.3 (1ubuntu1) at -O3 (default command line, identical to -march=z13, with the vector facility), VERIFY off, EXHAUSTIVE_TEST_ORDER off; __SIZEOF_INT128__ 16 selects the native 128-bit arms of p521_u64_subb (scalar_impl.h:60-63)."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; compilers were invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim. The compiled s390x objects were run under qemu-s390x-static 8.2.2 (TCG emulation), not on s390x hardware."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a p521_scalar_set_b66_seckey call learns borrow comparisons of the secret key or nonce bytes."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the pinned
  manifest: p521/src/scalar_impl.h 8278df4baf268279963cdadd4825db7f699ccb2d,
  p521/src/curves/secp521r1.h 76a696973965b6a16b1ebf3c4aab824aba6760aa,
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42, p521/src/p521_impl.h
  96863a2cd061c76388cd4fe181b1edc6cbefa648. The noinline wrapper
  w1838_set_b66_seckey has 2 conditional branches at -O1 (lines 491 and 563 loop
  latches), 0 at -O2 (out-of-line call to p521_scalar_set_b66, which has 29) and
  41 at -O3 (1 at line 216, 37 at line 61, 3 at line 63). Emulation of the
  -O1..-O3 objects with qemu-s390x-static 8.2.2 on ten 66-byte inputs returned
  valid and r == bin mod n (zeroed when invalid) exactly; at -O3 13 of 43 sites
  and at -O2 16 of 33 took both directions; at -O1 none did in the sample.
  Evidence file
  findings/FND-357470/evidence/clang-18-s390x-p521_scalar_set_b66_seckey.txt
  records commands, compiler versions, the branch table, the .loc-attributed
  branch lists, verbatim excerpts, the emulation tallies and the controls.
evidence_receipts:
  - claim: "p521_scalar_set_b66_seckey (scalar_impl.h:226-233) calls p521_scalar_set_b66 at line 229; set_b66 (209-224) has the hi test at lines 217-218 and calls set_b66_wide at line 222; p521_u64_subb native arm is lines 60-63."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=s390x-linux-gnu w1838_set_b66_seckey wrapper has 2/0/41/2 conditional branches at -O1/-O2/-O3/-Os; -march=z196 gives 2/0/0 and -DUSE_FORCE_WIDEMUL_INT128_STRUCT gives 4/0/0, while -march=z10 gives 2/0/0 and -march=z15 gives 2/0/41."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one noinline wrapper probe."
    evidence_path: "findings/FND-357470/evidence/clang-18-s390x-p521_scalar_set_b66_seckey.txt"
  - claim: "qemu-s390x-static 8.2.2 emulation of the compiled wrapper on ten 66-byte inputs returns valid and r == bin mod n exactly; the inlined binary has 15/33/43 branches and at -O3 13 of 43 and at -O2 16 of 33 sites take both directions."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Software emulation (qemu-user TCG) of compiled s390x machine code, not execution on s390x hardware; branch tallies are for the ten sampled inputs."
    evidence_path: "findings/FND-357470/evidence/clang-18-s390x-p521_scalar_set_b66_seckey.txt"
  - claim: "p521_impl.h:538 and 546 call p521_scalar_set_b66_seckey on seckey66 and nonce66."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites."
  - claim: "p521/README.md:65-71 lists constant-time scalar arithmetic among the constant-time secret paths."
    pin_index: 5
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README lines."
finder_confidence: 0.88
prior_art: "Checked merged records on main (refs/remotes/upstream/main) with MCP search on set_b66_seckey s390x, seckey inlined and duplicate_check. FND-356203 (merged) is the clang-18 18.1.3 s390x-linux-gnu p521_scalar_set_b66 cell (29/39 branches in the standalone callee); this record measures the set_b66_seckey caller, where -O3 inlines the callee into a 41-branch wrapper and -O2 keeps it out of line. FND-356486 (merged) is the clang-18 powerpc-linux-gnu set_b66_seckey line-218 path; FND-139327 (merged) is clang 21.1.8 on the line-218 and line-230-231 flag expressions; FND-355831 (merged) is s390x set_b66_wide; FND-356316 (merged) is s390x scalar_add. GRV-174347, GRV-079991 and GRV-210295 (merged) are source-level null results on *r clearing in this helper; GRV-090855 (merged) is a source-level null result on set_b66_wide at the top byte. No record covers the clang-18 18.1.3 s390x-linux-gnu lowering of the p521_scalar_set_b66_seckey wrapper."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "226-233"
    symbol: "p521_scalar_set_b66_seckey"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L226-L233"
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
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "536-548"
    symbol: "seckey and nonce set_b66_seckey calls"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L536-L548"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "176-207"
    symbol: "p521_scalar_set_b66_wide"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L176-L207"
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
    target: "FND-356203"
    note: "Merged clang-18 18.1.3 s390x-linux-gnu set_b66 finding measuring the standalone callee at 29/39; this record measures the set_b66_seckey caller with the -O3 inlined 41-branch wrapper and -O2 out-of-line call."
  - type: "cites"
    target: "FND-356486"
    note: "Merged clang-18 18.1.3 powerpc-linux-gnu set_b66_seckey line-218 path finding; different target."
  - type: "cites"
    target: "FND-139327"
    note: "Merged clang 21.1.8 finding on the line-218 and line-230-231 flag expressions; different compiler version and target."
  - type: "cites"
    target: "GRV-174347"
    note: "Merged source-level null result on *r clearing in set_b66_seckey; no compiled-lowering claim."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=s390x-linux-gnu lower p521_modinv64_divsteps_59 to secret branches?"
    question: "With clang-18 18.1.3 --target=s390x-linux-gnu (default command line, native __int128) at -O1, -O2, -O3 and -Os (VERIFY off), does p521_modinv64_divsteps_59 (p521/src/modinv64_impl.h:147-215) lower the volatile zeta and g masks and the 64-bit accumulators to conditional branches on secret field limbs, and how many per level?"
    why: "p521_fe_inv inlines this divsteps body on secret field limbs (ecmult_const_impl.h:82); the probe shows only 3 loop-counter branches in p521_fe_inv at -O2/-O3, so the inner divstep lowering for s390x-linux-gnu clang-18 18.1.3 is still unrecorded."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=s390x-linux-gnu lower p521_fe_add reduction to secret branches?"
    question: "With clang-18 18.1.3 --target=s390x-linux-gnu (default command line, native __int128) at -O1, -O2, -O3 and -Os (VERIFY off), does p521_fe_add (p521/src/field_21x25_impl.h) lower its 2^521-1 fold and carry to conditional branches on field limbs, and how many per level?"
    why: "The probe shows 1 branch at -O1 and 0 at -O2/-O3 for p521_fe_add; recording that negative result would close the field addition helper next to the scalar cells for this target."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 s390x p521_scalar_set_b66_seckey inlines set_b66 to 41 branches at -O3

## What the text says

p521_scalar_set_b66_seckey (p521/src/scalar_impl.h, lines 226-233) calls
p521_scalar_set_b66(r, bin, &overflow) at line 229, computes
valid = (int)(!overflow) & (int)(!p521_scalar_is_zero(r)) at line 230, applies
p521_scalar_cmov(r, &p521_scalar_zero, !valid) at line 231 and returns valid.
p521_scalar_set_b66 (lines 209-224) computes hi = w[8] >> 9 at line 217,
ov = (int)(hi != 0) | p521_sc_gte_n(w) at line 218 and calls
p521_scalar_set_b66_wide at line 222, whose p521_u64_subb uses the native arm
at lines 60-63.

## The issue

This finding is about libsecp521r1, not SHRINCS. Compiled with clang 18.1.3
for s390x-linux-gnu at -O3, the seckey wrapper inlines p521_scalar_set_b66 and
has 41 conditional branches: 1 at line 216, 37 at line 61 and 3 at line 63.
Emulation on ten 66-byte inputs shows 13 of 43 sites taking both directions
and returns the exact validity bit and reduced scalar. At -O2 the call stays
out of line (29 in the callee); at -O1 and -Os there are two loop latches.

## Does it matter

p521_impl.h:538 and 546 call this helper on the secret key and nonce bytes and
declassify only the returned bit. An observer of timing, instruction path or
branch state learns borrow comparisons of the secret key. The result is
unchanged.

## What would fix it

Use a mask-based borrow extraction that clang 18 keeps branch-free on s390x,
compile with -march=z196 or -DUSE_FORCE_WIDEMUL_INT128_STRUCT, or document the
limitation.

## Words I introduce

- native-int128 arm: the lines 60-63 branch selected when __SIZEOF_INT128__ is
  defined (here on s390x).
- z13 default: the clang 18.1.3 s390x-linux-gnu default command line emits the
  same code as -march=z13, with the vector facility.
- vecg / vchlgs / jlh: s390x vector-compare and compare-high instructions and
  the jump-if-low-or-high branch clang emits around them for 128-bit compares.

## Prior art and differences

FND-356203 (merged) is the clang-18 18.1.3 s390x-linux-gnu p521_scalar_set_b66
cell measured on the standalone callee (29 at -O2, 39 at -O3). This record
measures the set_b66_seckey caller: at -O3 clang inlines the callee and the
seckey wrapper itself has 41 branches (including the line-216 vector compare);
at -O2 the call stays out of line and the callee's 29 branches apply.
FND-356486 (merged) is the clang-18 18.1.3 powerpc-linux-gnu set_b66_seckey
line-218 path; FND-139327 (merged) is clang 21.1.8 on the line-218 and
line-230-231 flag expressions; FND-355831 (merged) is s390x set_b66_wide.
GRV-174347, GRV-079991 and GRV-210295 (merged) are source-level null results on
*r clearing in this helper, and GRV-090855 (merged) is a source-level null
result on set_b66_wide at the top byte. None reports the clang-18 18.1.3
--target=s390x-linux-gnu default lowering of the p521_scalar_set_b66_seckey
wrapper.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258. Wrapper int
w1838_set_b66_seckey(p521_scalar *r, const unsigned char *b) with noinline
calls p521_scalar_set_b66_seckey(r, b) over the unmodified pinned header with
VERIFY off, -g1, compile-only (-S). Counts are conditional branch instructions
attributed by .loc:

| clang-18 18.1.3 --target=s390x-linux-gnu | -O1 | -O2 | -O3 | -Os |
| --- | --- | --- | --- | --- |
| default command line (z13, native __int128), seckey wrapper | 2 | 0 | 41 (1@216, 37@61, 3@63) | 2 |
| standalone callee p521_scalar_set_b66 | 12 | 29 (1@219, 26@61, 2@63) | 39 (1@219, 35@61, 3@63) | 5 |
| -DUSE_FORCE_WIDEMUL_INT128_STRUCT, wrapper | 4 | 0 | 0 | 0 |
| -march=z196, wrapper | 2 | 0 | 0 | - |
| -march=z10, wrapper | 2 | 0 | 0 | - |
| -march=z15, wrapper | 2 | 0 | 41 | - |

Dynamic check: the same wrapper was linked into a freestanding s390x ELF
(static, -nostdlib, Ubuntu LLD 18.1.3) with ten 66-byte inputs selected by
argv, and run under qemu-s390x-static 8.2.2 with -singlestep -d exec. The
emulation binary inlines set_b66 at all levels (15, 33 and 43 branches) and
returned valid == (0 < bin < n) and r == bin mod n (zeroed when invalid)
exactly on every input at all three levels. At -O3 13 of 43 branch sites took
both directions; at -O2 16 of 33; at -O1 none did in the sample. The evidence
file findings/FND-357470/evidence/clang-18-s390x-p521_scalar_set_b66_seckey.txt
records the commands, versions, branch table, .loc-attributed branch lists,
verbatim excerpts, per-branch emulation tallies and controls.

The title's 41 refers to the -O3 conditional branch count in the probe seckey
wrapper.
