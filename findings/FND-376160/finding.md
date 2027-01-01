---
id: FND-376160
type: finding
title: Wayscript test vectors omit an unknown key type carrying the SHRINCS bit
summary: bip-wayscript.md L306 names only undefined key types 0x00, 0x04 and 0x05, all with bit 0x40 clear. An implementation charging the variable SHRINCS cost for any type with bit 0x40 set can pass every required vector but reject a valid 0x44 spend with a 5,000-byte signature and a tight budget.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-31'
updated: '2026-12-31'
license: MIT
baseline: R4
task: TASK-169220
lease: LSE-429616
finding_type: vector-gap
claim: At bip-wayscript.md commit 411ae094 (blob bbe36819), lines 301-313 require undefined key types only through examples 0x00, 0x04 and 0x05, all with bit 0x40 clear, although lines 128-137 and 164 give every unknown key type cost 0. An implementation that charges the variable SHRINCS component size whenever bit 0x40 is set, without checking definedness, passes all eight required vector kinds but rejects a valid 0x44 spend with a non-empty 5,000-byte signature once repeated 0x01 checks leave the remaining signature operation budget below the signature length.
targets:
- SPC-waystone-pr1-key-types
- SPC-waystone-pr1-script-exec-budget
claimed_severity: informational
assumptions:
- At PIN-EXT-ext-waystone-pr1-wayscript (BitcoinWaystone/bips 411ae09456b2), bip-wayscript.md is the only pinned Wayscript specification; Reference Implementation and Test Vectors are marked TK (lines 297-303), so the required Test Vectors bullets are the minimum normative test suite.
- A vector suite satisfying lines 301-313 may use 0x00, 0x04 and 0x05 for the undefined-key bullet and defined key types for every other bullet.
- The repeated 0x01 check uses one valid BIP340 signature and key for the input's signature message; the clean-room check models serialized-witness and budget arithmetic, not secp256k1 verification.
- The witness layout is a P2MR script-path spend with a 1-byte control block 0xc2; the signature operation budget is per input and starts at the serialized witness size with no +50 (lines 159-168 and 425-428).
- The named wrong implementation has the definedness check removed from the variable SHRINCS cost branch, so it charges the SHRINCS component size (|sig|-1 after the hash type byte, or |sig| = 5,000) for any unknown t with bit 0x40 set while returning 0 for unknown t with bit 0x40 clear.
evidence: 'Read bip-wayscript.md at BitcoinWaystone/bips commit 411ae09456b249a0410ce0a06d2600cd4137f228 (blob bbe36819e707c2c717e83e26086d982b05427224, 663 lines). Lines 124-137 give bit masks, definedness (t != 0x00 and all set bits in {0x01,0x02,0x40}), and unknown cost 0 (line 136-137); line 164 repeats ''An unknown key type costs 0''; lines 159-168 subtract the cost from a budget equal to the serialized witness size (no +50, footnote lines 425-428) and fail below zero; lines 193-194 skip verification for an unknown non-empty signature; lines 301-313 list eight required Test Vectors bullets, with only line 306 naming undefined types (0x00, 0x04, 0x05, all bit 0x40 clear). Reference Implementation and Test Vectors are TK (lines 297-303); grep for ''wayscript'' across /data/pins matched only bip-wayscript.md and bip-waystone.md, so no Wayscript implementation or vector file exists at this pin. Clean-room script check_l306_0x44.py (python3 -I) implements CompactSize witness-size accounting
  and the cost rule, and models a wrong implementation whose SHRINCS-bit cost branch omits definedness: in the ordering with 0x44 first and repeated 0x01 checks after, witness [sig01 65B, pk01 33B, sig44 5,000B, pk44 1B, script 216B = ac 6b (6e ad)*106 6d 6c, ctrl 1B] has 6 elements, serialized size W=5,325, correct cost 0+106*50=5,300 (remaining 25, valid), while the wrong version charges 4,999 (or 5,000) on 0x44 and fails at the seventh 0x01 check with remaining -24 (or -25); N=107 makes the correct version fail too (cost 5,350 > W=5,327). In the symmetric ordering with 106 repeated 0x01 checks before the 0x44 check, witness [sig44, pk44, sig01, pk01, script 214B = (6e ad)*106 6d ac, ctrl] has W=5,323; remaining at the 0x44 check is 23 (<5,000), correct accepts, wrong version fails at that check with remaining -4,976 (cost 4,999) or -4,977 (cost 5,000); N=107 fails even correctly with -25 before 0x44. A lone 0x44 check with the 5,000-byte sig has 4 elements and W=5,010; the wrong debit
  4,999 leaves 11, so the tight budget from additional checks is necessary. Minimal 1-byte-signature L306-style spends for 0x00, 0x04 and 0x05 have 4 elements and W=9; the wrong version charges 0 on all three because bit 0x40 is clear. Every other required bullet (lines 307-313) uses defined key types, leaves, annexes or non-P2MR outputs whose costs and outcomes are identical under the wrong version. No duplicate was found in context/4-duplicate_check.json or by grep of findings and graveyard.'
finder_confidence: 0.95
prior_art: On SPC-waystone-pr1-key-types, GRV-227484 confirms 0x04 is an unknown key type with cost 0 and any non-empty signature passes (lines 128, 136-137, 193-199) and notes line 306 lists 0x04, but does not discuss undefined types carrying bit 0x40 or the variable SHRINCS debit. GRV-228328 confirms 0x05 is treated as unknown before any component decomposition, costing 0 (lines 128, 136-137, 164, 193-194, 416-419), but likewise leaves bit 0x40 and the required vector list unaddressed. FND-371812 reports that the required list omits equal-length signatures with different SHRINCS offsets (661-byte 0x40 at offset 0 and 0x41 at offset 64); our check differs by using an undefined type with bit 0x40 set (0x44) and a tight signature operation budget, not equal-length component splitting. Nearby Test Vectors omissions are FND-357790 (invalid hash_type), FND-357811 (empty signature for unknown keys), FND-357848 (large elements), FND-358091 (0x01/0x81 self-annex pair), FND-365036 (wrong-length
  key_data), FND-357787 (over-length sig_body), FND-371108 (sigops budget cliff), and FND-372032 (defined key types 0x02-0x43 and three-stage TapCombine); none requires an unknown type with bit 0x40 set or a wrong SHRINCS debit on an unknown type. FND-362746 compares Hashstone's unknown-key cost 50 with Wayscript's cost 0 but does not address the required vectors; FND-359479 concerns line 308 cross-key commitment. No existing record reports this gap.
pins:
- pin: PIN-EXT-ext-waystone-pr1-wayscript
  path: bip-wayscript.md
  blob: bbe36819e707c2c717e83e26086d982b05427224
  lines: 122-137
  permalink: https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L122-L137
- pin: PIN-EXT-ext-waystone-pr1-wayscript
  path: bip-wayscript.md
  blob: bbe36819e707c2c717e83e26086d982b05427224
  lines: 150-199
  permalink: https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L150-L199
- pin: PIN-EXT-ext-waystone-pr1-wayscript
  path: bip-wayscript.md
  blob: bbe36819e707c2c717e83e26086d982b05427224
  lines: 297-313
  permalink: https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L297-L313
- pin: PIN-EXT-ext-waystone-pr1-wayscript
  path: bip-wayscript.md
  blob: bbe36819e707c2c717e83e26086d982b05427224
  lines: 416-431
  permalink: https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L416-L431
links:
- type: about
  target: SPC-waystone-pr1-key-types
- type: cites
  target: GRV-227484
- type: cites
  target: FND-371812
- type: cites
  target: GRV-228328
- type: cites
  target: FND-357790
- type: cites
  target: FND-357811
- type: cites
  target: FND-357848
- type: cites
  target: FND-358091
- type: cites
  target: FND-365036
- type: cites
  target: FND-357787
- type: cites
  target: FND-371108
- type: cites
  target: FND-372032
- type: cites
  target: FND-362746
- type: cites
  target: FND-359479
---

# Wayscript test vectors omit an unknown key type carrying the SHRINCS bit

## What the text says

bip-wayscript.md defines a key type as unknown when it is 0x00 or sets a bit outside 0x01, 0x02 and 0x40, gives every unknown key type cost 0, and accepts any non-empty signature for it (lines 128-137, 164, 193-199). Its Test Vectors section, still marked TK, requires spends with undefined key types such as 0x00, 0x04 and 0x05 that succeed at consensus as unknown key types (lines 301-306).

## The issue

This finding is about the Wayscript draft specification, not SHRINCS itself. The three named undefined types all leave bit 0x40 clear, so the required list does not force a spend with an undefined type carrying the SHRINCS bit, such as 0x44, where the variable SHRINCS cost could be charged by mistake.

## Does it matter

Lines 136-137 and 164 require the unknown type 0x44 to cost 0, yet no bullet in lines 301-313 requires an undefined type with bit 0x40 set. A verifier that charges the SHRINCS component size whenever bit 0x40 is set, without first applying the unknown-type cost, passes all eight required vector kinds but rejects a valid 0x44 spend when repeated 0x01 checks leave less signature operation budget than the signature length.

## What would fix it

Add a required vector with key type 0x44 (0x40 | 0x04) and a 5,000-byte signature on an input whose remaining signature operation budget is below 5,000 when the check runs, for example using repeated 0x01 checks; the spend must succeed.

## Words I introduce

None.

# Report for LSE-429616 / TASK-169220

Lead: Gap in L306 example unknown types (`0x00`, `0x04`, `0x05`): adding `0x44`
(`0x40 | 0x04`) to catch wrong SHRINCS variable-cost debits.

Outcome: **finding**, `vector-gap`, informational, on
`SPC-waystone-pr1-key-types` (with `SPC-waystone-pr1-script-exec-budget` as the
adjacent budget node).

Pinned source: `PIN-EXT-ext-waystone-pr1-wayscript`, `bip-wayscript.md`,
BitcoinWaystone/bips commit `411ae09456b249a0410ce0a06d2600cd4137f228`,
blob `bbe36819e707c2c717e83e26086d982b05427224`, 663 lines.

## What the pinned text says

- Key types, lines 118-142: a public key is `t || key_data`. `t` is a
  *defined key type* if it is not `0x00` and every set bit is one of `0x01`
  (secp256k1), `0x02` (secp521r1) or `0x40` (SHRINCS). Every other value of
  `t`, including any value that sets another bit, is an *unknown key type*,
  "whose cost is 0" (lines 136-137).
- Script execution, lines 156-168: step 2 subtracts the cost of `t` from the
  signature operation budget. "An unknown key type costs 0" (line 164). A
  defined key type costs the sum of its components' costs; a SHRINCS component
  costs the size of its component signature, the part of `sig` left after the
  hash type byte and the fixed components. The budget starts at the serialized
  witness size, including the CompactSize element count, every element's
  CompactSize length and bytes, script, control block and annex (lines
  159-163, 425-428). Execution fails only when the budget is below zero (line
  168).
- Lines 169-194: step 3 (hash type, key_data length, body length, split,
  TapCombine, verification) runs only for a defined key type. For an unknown
  key type and a non-empty signature, verification is skipped and treated as
  successful (lines 193-194). Steps 4-5 finish the opcode as in BIP342.
- Test Vectors, lines 301-313: still marked `TK` (line 303). The required list
  says "Test vectors must include:" and its first bullet (line 306) is:
  "spends with undefined key types such as `0x00`, `0x04`, and `0x05` (the
  secp256k1 bit with an undefined bit), which succeed at consensus as unknown
  key types". The remaining bullets (lines 307-313) cover a `0x01` bad hash
  type/key_version, hybrid shared-first-component keys, reordered hybrid
  components, a leaf at two depths, annex changes on another input, a
  single-byte `0x50` annex, and non-P2MR outputs whose last witness element
  starts with `0x50`.

## The issue

All three examples named at line 306 (`0x00`, `0x04`, `0x05`) leave bit `0x40`
clear. `0x44` is `0x40 | 0x04`; because it sets bit `0x04`, outside the three
assigned bits, lines 128 and 136 make it an unknown key type with cost 0 under
line 164, and any non-empty signature succeeds under lines 193-194. Yet no
bullet in lines 301-313 requires a spend with an unknown key type that has
bit `0x40` set, or an unknown-type signature large enough (and budget tight
enough) for a wrongly computed SHRINCS debit to matter.

No pinned Wayscript implementation or completed vector file exists at this
pin: Reference Implementation and Test Vectors are both `TK` (lines 297-303).
A grep for "wayscript" across `/data/pins` matched only `bip-wayscript.md`
and `bip-waystone.md`. So the required Test Vectors list in `bip-wayscript.md`
lines 301-313 is the only test specification to inspect.

## The two test-coverage questions

**1. What requires the untested behaviour?**

`bip-wayscript.md` lines 136-137: "Every other value of *t*, including any
with a bit set other than these three, denotes an unknown key type, whose
cost is 0." Line 164 repeats: "An unknown key type costs 0." Lines 193-194
require that a non-empty signature under an unknown key type succeeds at step
4. Therefore a `0x44` public key with a non-empty signature must succeed
whenever the correct total cost (0 for that check, plus the costs of other
checks) fits in the serialized witness budget.

**2. Which existing test misses the case, and what wrong implementation
survives it?**

The only test specification is the required list at lines 301-313. Its only
undefined-key bullet is line 306, naming `0x00`, `0x04` and `0x05`, all with
bit `0x40` clear. The other seven bullets (lines 307-313) use defined key
types (0x01, hybrids, leaves, annexes) or other output types; their costs are
identical under the correct rule and the wrong version below.

Named plausible wrong version: the definedness check is removed from the
variable SHRINCS cost branch in step 2, so the verifier computes the SHRINCS
component size whenever `(t & 0x40) != 0`, while fixed-component costs still
follow the defined-type table and unknown types without bit `0x40` still cost
0. This is not a special case planted at `0x44`: it affects every unknown type
from `0x44` through `0x7F` and every unknown type with bit `0x40` set and any
higher undefined bit (for example `0xC0`-`0xFF`).

Under this version:

- `0x00`, `0x04` and `0x05` cost 0 (bit `0x40` clear), so every minimal
  L306-style vector (even a 1-byte signature, witness size 9) passes.
- Defined key types `0x40`-`0x43` still pay the same SHRINCS component size as
  the specification, so all defined-type required vectors behave identically.
- A `0x44` input with a 5,000-byte non-empty signature and total correct cost
  close to the witness size is rejected because the wrong version charges
  4,999 bytes (or 5,000 if it charges `|sig|` before removing the hash type
  byte). This flips a required accept decision (lines 136-137, 164, 193-194).

The prompt's test-coverage rule is therefore satisfied: the requirement is
written, the required list misses it, and a plausible wrong implementation
passes every required bullet while changing an accept/reject result the
requirement fixes.

## Clean-room arithmetic check

Script: `check_l306_0x44.py` (Python 3, run with `python3 -I`; no upstream
code executed). It implements CompactSize witness-size accounting per lines
159-163 and models the cost rule of lines 159-168. It does not perform
secp256k1/BIP340 verification; the repeated `0x01` check is assumed to use a
valid signature for the input message.

### Why a lone `0x44` check does not catch the bug

A lone `0x44` spend with a 5,000-byte signature, one-byte `0x44` public key,
script `ac` (OP_CHECKSIG) and one-byte control block `0xc2` has 4 witness
elements and serialized size:

- count: 1 byte (`0x04`)
- sig 5,000 bytes: 3 + 5,000 = 5,003
- pubkey 1 byte: 1 + 1 = 2
- script 1 byte: 1 + 1 = 2
- control 1 byte: 1 + 1 = 2

Total `W = 5,010`. The wrong SHRINCS debit is 4,999 (or 5,000), leaving 11
(or 10) of budget, so a single check still passes. This is why the lead's
"remaining budget < 5,000" condition, supplied by additional checks, is
needed.

### `0x44` first, followed by repeated `0x01` checks

Witness elements (bottom to top): `sig01` (65 bytes: 64-byte body + hash type
`0x01`), `pk01` (33 bytes: `0x01 || 32-byte key`), `sig44` (5,000 bytes),
`pk44` (1 byte, `0x44`), script, control block (`0xc2`). Six witness elements.

Script (216 bytes for N = 106):
`0xac 0x6b` (OP_CHECKSIG on `0x44`, OP_TOALTSTACK), `(0x6e 0xad) * 106`
(OP_2DUP OP_CHECKSIGVERIFY), `0x6d 0x6c` (OP_2DROP, OP_FROMALTSTACK). The
stored `0x01` result is restored last, so the clean stack ends with `[1]`.
Each `OP_2DUP OP_CHECKSIGVERIFY` repeats the valid `0x01` check and costs 50.

Witness serialized size `W = 5,325`:

| Element | Serialized bytes |
|---|---:|
| count (6 elements) | 1 |
| `sig01` 65B | 1 + 65 = 66 |
| `pk01` 33B | 1 + 33 = 34 |
| `sig44` 5,000B | 3 + 5,000 = 5,003 |
| `pk44` 1B | 1 + 1 = 2 |
| script 216B | 1 + 216 = 217 |
| control 1B | 1 + 1 = 2 |
| **Total** | **5,325** |

Correct costs: `0x44` = 0; 106 × `0x01` = 5,300; remaining budget = 25 ≥ 0,
so the spend succeeds. Wrong version: `0x44` charged 4,999 (or 5,000); after
the 0x44 check budget is 326 (or 325); after six `0x01` checks it is 26 (or
25); the seventh `0x01` check takes it to −24 (or −25), so the spend fails.
N = 107 makes the correct version fail too (cost 5,350 > W = 5,327),
confirming the boundary.

### Symmetric ordering: repeated `0x01` checks before the `0x44` check

Witness elements (bottom to top): `sig44` (5,000B), `pk44` (1B), `sig01`
(65B), `pk01` (33B), script, control (`0xc2`). Script (214 bytes for N = 106):
`(0x6e 0xad) * 106` (repeated `0x01` checks on the top pair), `0x6d` (drop
the remaining `sig01`/`pk01`), `0xac` (OP_CHECKSIG on `sig44`/`pk44`, leaving
`[1]`).

`W = 5,323` (same element sizes, script 214 instead of 216). After 106
`0x01` checks (cost 5,300), remaining budget at the `0x44` check is 23, which
is below 5,000. Correct version: `0x44` costs 0, success. Wrong version:
`0x44` costs 4,999 (or 5,000) → budget −4,976 (or −4,977), failure at that
check. N = 107 leaves −25 before the `0x44` check and fails even correctly.

This ordering matches the literal condition "remaining signature operation
budget < 5,000 when the `0x44` check runs" as well.

### Minimal L306 examples under the named wrong version

For each `t` in {0x00, 0x04, 0x05}, the witness
`[sig (1B), pubkey (t, 1B), script (0xac, 1B), control (0xc2, 1B)]` has 4
elements and `W = 9`. Correct cost is 0 and the spend succeeds. The named
wrong version returns cost 0 for all three because bit `0x40` is clear, so it
passes every minimal L306-style vector. (A different, cruder wrong
version that charges 50 whenever bit `0x01` is set would be caught by a
minimal `0x05` vector; the named version is specifically the SHRINCS-branch
definedness omission, which is not.)

## Why the other required bullets do not catch it

| Bullet | Lines | Why the wrong version behaves identically |
|---|---|---|
| undefined types 0x00, 0x04, 0x05 succeed | 306 | bit 0x40 clear; wrong version charges 0 |
| 0x01 wrong hash type or key_version 0x00 fails | 307 | defined type; same cost 50; both reject at step 3 |
| hybrid same-type keys sharing first component | 308 | defined types; same component costs; both fail verification for the other key |
| hybrid components in another order fail | 309 | defined types; same costs; both fail verification |
| leaf at two depths | 310 | defined-type verification case; same cost; both fail wrong path |
| annex changed on another P2MR input | 311 | defined-type sighash case; same cost; both follow same message |
| annex single byte 0x50 | 312 | defined-type sighash case; same cost |
| non-P2MR last witness 0x50 | 313 | outside Wayscript signature opcode path; both behave the same |

Thus a vector suite satisfying only the eight required bullets can use 0x00,
0x04 and 0x05 for all undefined-key cases and defined types everywhere else;
the wrong version passes all eight required kinds.

## Fix

Add a required bullet to Test Vectors lines 301-313: a spend with key type
`0x44` (`0x40 | 0x04`) and a non-empty signature whose length exceeds the
remaining signature operation budget at that check (for example a 5,000-byte
signature on an input whose other checks leave under 5,000, using repeated
`0x01` checks), which must succeed at consensus as an unknown key type. Also
cover at least one unknown type with bit `0x40` set and no undefined bit in
`0x01`/`0x02` is impossible because any such with only 0x40 bits is defined;
`0x44` or `0x45` etc. are the natural examples. This pins the cost-0 rule for
unknown types that carry the SHRINCS bit.

## Prior art and differences

- `GRV-227484` (on this target) answers that `0x04` is an unknown key type
  with cost 0 and any non-empty signature passes (lines 128, 136-137,
  193-199) and notes line 306 lists `0x04`. It does not discuss the missing
  unknown type with bit `0x40` set or the variable SHRINCS cost debit.
- `GRV-228328` (on this target) answers that a pre-fork node treats `0x05` as
  unknown before decomposing it into `0x01` plus `0x04`, with cost 0 and any
  non-empty signature accepted (lines 128, 136-137, 164, 193-194, 416-419).
  It does not discuss unknown types with bit `0x40` or the required vector
  list.
- `FND-371812` (on this target) reports that lines 301-313 omit two
  successful equal-length signatures with different SHRINCS offsets (661-byte
  `0x40` with SHRINCS at offset 0 and 661-byte `0x41` with SHRINCS at offset
  64), allowing a length-only split bug. Our case is different: an
  undefined type with bit `0x40` set (`0x44`) and a tight budget exposing a
  wrong SHRINCS variable-cost debit; it is not about equal-length splits.
- Other Test Vectors omissions nearby: `FND-357790` (invalid `hash_type`),
  `FND-357811` (empty signature for unknown keys), `FND-357848` (large
  elements), `FND-358091` (0x01/0x81 self-annex pair), `FND-365036`
  (wrong-length `key_data`), `FND-371108` (sigops budget cliff), `FND-372032`
  (defined key types 0x02-0x43 and three-stage TapCombine), `FND-357787`
  (over-length sig body). None requires an unknown type with bit `0x40` set
  or a wrong SHRINCS debit on an unknown type.
- `FND-362746` compares Hashstone's cost schedule (unknown=50) with
  Wayscript's (unknown=0) but does not concern the required test vector list.
- `FND-359479` concerns line 308 cross-key commitment; `FND-361915`,
  `FND-361946`, `FND-362279` concern cross-implementation scheme/mux splits;
  none reports this vector gap.

## Searches and boundary

- Checked context/duplicate_check: no duplicate record; the hits were open
  question tasks (`TASK-189651`, `TASK-179207`, etc.), not findings or
  graveyard answers.
- Grepped `findings` and `graveyard` for `0x44` and
  Wayscript/unknown-cost terms; no existing record states this.
- Read `bip-wayscript.md` at the pinned blob in full and verified every cited
  1-based line number.
- Did not execute contributor code; no Wayscript reference implementation
  exists at this pin (`TK`). The clean-room script covers witness-size and
  budget arithmetic only, not BIP340 verification or transaction serialization
  beyond the witness-size rule quoted at lines 159-163.

## Files used

- `PIN-EXT-ext-waystone-pr1-wayscript bip-wayscript.md`
  (blob `bbe36819e707c2c717e83e26086d982b05427224`, 663 lines)
- `check_l306_0x44.py` (clean-room arithmetic; output hashes
  in the script run)
- `findings/FND-371812/finding.md`, `FND-371108/finding.md`,
  `FND-372032/finding.md`, `FND-357790/finding.md`, `FND-357811/finding.md`,
  `FND-357848/finding.md`, `FND-365036/finding.md`, `FND-358091/finding.md`,
  `FND-359479/finding.md`, `FND-361915/finding.md`, `FND-361946/finding.md`,
  `FND-362279/finding.md`, `FND-362746/finding.md`, and graveyard records
  `GRV-227484.md`, `GRV-228328.md`


## Script check_l306_0x44.py

```python
#!/usr/bin/env python3
# Clean-room arithmetic check for the L306 unknown-type 0x44 vector gap.
# No upstream code is executed; only the serialized-witness budget rule of
# bip-wayscript.md L159-168 is modelled.
import hashlib

def compact_size(n: int) -> bytes:
    if n < 0xfd:
        return bytes([n])
    if n <= 0xffff:
        return b'\xfd' + n.to_bytes(2, 'little')
    if n <= 0xffffffff:
        return b'\xfe' + n.to_bytes(4, 'little')
    return b'\xff' + n.to_bytes(8, 'little')

def witness_size(elems):
    return sum(len(compact_size(len(e))) + len(e) for e in elems) + len(compact_size(len(elems)))

DEFINED_BITS = 0x01 | 0x02 | 0x40

def is_defined(t: int) -> bool:
    return t != 0 and (t & ~DEFINED_BITS) == 0

def cost_correct(t, sig_len):
    if not is_defined(t):
        return 0
    c = 0
    if t & 0x01: c += 50
    if t & 0x02: c += 131
    if t & 0x40: c += sig_len - 1  # SHRINCS component size after hash type byte
    return c

def cost_bug(t, sig_len):
    # Plausible wrong version: the definedness check is removed from the
    # variable SHRINCS cost branch, so any t with bit 0x40 set is charged the
    # SHRINCS component size (sig_len - 1 after the hash type byte), while
    # fixed-component costs still follow the defined-type rules and unknown
    # types without 0x40 cost 0.
    if is_defined(t):
        c = 0
        if t & 0x01: c += 50
        if t & 0x02: c += 131
        if t & 0x40: c += sig_len - 1
        return c
    if t & 0x40:
        return sig_len - 1
    return 0

def run_script_check(script_checks, budget, cost_fn):
    # script_checks: list of (t, sig_len) in execution order
    b = budget
    for i, (t, sig_len) in enumerate(script_checks):
        b -= cost_fn(t, sig_len)
        if b < 0:
            return False, i, b
    return True, None, b

# Build the witness: [sig01(64+1), pk01(32+1), sig5000(5000), pk44(1), script, ctrl]
# Script order: 0x44 OP_CHECKSIG (ac), OP_DROP (75), then N times
# (OP_2DUP (6e), OP_CHECKSIGVERIFY (ad)) -> N reused 0x01 checks, then OP_2DROP (6d).
for N in (106, 107):
    sig01 = bytes(65)
    pk01 = b'\x01' + bytes(32)
    sig5000 = bytes(5000)
    pk44 = b'\x44'
    # Valid clean-stack script: 0x44 OP_CHECKSIG, move result to altstack,
    # N times (OP_2DUP OP_CHECKSIGVERIFY), OP_2DROP, OP_FROMALTSTACK -> [1].
    script = bytes.fromhex('ac6b') + bytes.fromhex('6ead') * N + bytes.fromhex('6d6c')
    ctrl = b'\xc2'
    elems = [sig01, pk01, sig5000, pk44, script, ctrl]
    W = witness_size(elems)
    checks = [(0x44, len(sig5000))] + [(0x01, len(sig01))] * N
    ok_c, fail_i_c, rem_c = run_script_check(checks, W, cost_correct)
    ok_b, fail_i_b, rem_b = run_script_check(checks, W, cost_bug)
    print(f"N={N} script_len={len(script)} W={W} correct_total={0+50*N} "
          f"correct_ok={ok_c} final_remaining={rem_c} mutant_ok={ok_b} "
          f"mutant_fail_check_index={fail_i_b} mutant_remaining_at_fail={rem_b}")
    # Compare with the single-check 0x44-only witness (no reusable checks)
    elems_single = [sig01, pk01, sig5000, pk44, bytes.fromhex('ac75'), ctrl]
    # Actually drop sig01/pk01 for a minimal lone 0x44 check
    elems_lone = [sig5000, pk44, bytes.fromhex('ac'), ctrl]
    Wl = witness_size(elems_lone)
    print(f"  lone 0x44 5000B witness: W={Wl} correct={cost_correct(0x44,5000)} "
          f"mutant={cost_bug(0x44,5000)} mutant_survives={Wl - cost_bug(0x44,5000) >= 0}")

# Required L306 examples are all unknown with bit 0x40 clear.
for t in (0x00, 0x04, 0x05, 0x44):
    print(f"t=0x{t:02x} defined={is_defined(t)} correct_cost(100B)={cost_correct(t,100)} "
          f"mutant_cost(100B)={cost_bug(t,100)}")

# A minimal L306-style spend with a tiny signature remains valid under both
# implementations for 0x00, 0x04, 0x05 (bit 0x40 clear).
for t in (0x00, 0x04, 0x05):
    sig = b'\x01'
    pk = bytes([t])
    script = bytes.fromhex('ac')
    ctrl = b'\xc2'
    W = witness_size([sig, pk, script, ctrl])
    ok_c = W - cost_correct(t, len(sig)) >= 0
    ok_b = W - cost_bug(t, len(sig)) >= 0
    print(f"minimal t=0x{t:02x}: W={W} correct_ok={ok_c} mutant_ok={ok_b}")

print("sha256(script_after_216B)=", hashlib.sha256(bytes.fromhex('ac6b')+bytes.fromhex('6ead')*106+bytes.fromhex('6d6c')).hexdigest())

print("\nVariant: reusable 0x01 checks BEFORE the 0x44 check (remaining <5000 at 0x44)")
for N in (105, 106, 107):
    sig44 = bytes(5000)
    pk44 = b'\x44'
    sig01 = bytes(65)
    pk01 = b'\x01' + bytes(32)
    # stack bottom->top: [sig44, pk44, sig01, pk01]; script: (2dup checksigverify)^N, 2drop,
    # then OP_CHECKSIG on sig44/pk44.
    script = bytes.fromhex('6ead') * N + bytes.fromhex('6dac')
    ctrl = b'\xc2'
    elems = [sig44, pk44, sig01, pk01, script, ctrl]
    W = witness_size(elems)
    checks = [(0x01, len(sig01))] * N + [(0x44, len(sig44))]
    ok_c, fail_i_c, rem_c = run_script_check(checks, W, cost_correct)
    # at the 0x44 check under correct impl, budget before it is W - 50*N
    before_44 = W - 50*N
    ok_b, fail_i_b, rem_b = run_script_check(checks, W, cost_bug)
    print(f"N={N} L={len(script)} W={W} before_0x44_remaining={before_44} "
          f"correct_ok={ok_c} final_remaining={rem_c} mutant_ok={ok_b} "
          f"mutant_fail_check_index={fail_i_b} remaining_at_fail={rem_b}")
```
