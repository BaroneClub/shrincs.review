---
id: "FND-377104"
type: "finding"
title: "Zig 0.17.1 MSP430 schnorr448 emits secret jeq/jhs carry/borrow branches"
summary: "Compiling BP-WG/schnorr448 with Zig 0.17.1 for MSP430 across ReleaseFast, ReleaseSafe, and ReleaseSmall lowers secret field and scalar carry/borrow chains into inline forward jeq/jhs branches (up to 106 in reduce28Limbs and 68 in Fe.mul, vs 0 in carryFold32)."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-1011389"
lease: "LSE-430556"
pins:
  - pin: "PIN-EXT-ext-schnorr448"
    path: "include/schnorr448.h"
    blob: "56882da8c8b8f608b5ac078170f5919a707eefa6"
    lines: "194-208"
    symbol: "schnorr448_sign constant-time contract"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/include/schnorr448.h#L194-L208"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "README.md"
    blob: "f2dbc42172cb42bdf9b40dd12523da6d4e4929a1"
    lines: "10-16"
    symbol: "Constant-time embedded design claims"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/README.md#L10-L16"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "README.md"
    blob: "f2dbc42172cb42bdf9b40dd12523da6d4e4929a1"
    lines: "806-852"
    symbol: "Freestanding target and constant-time audit guidance"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/README.md#L806-L852"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/c_api.zig"
    blob: "a0243f05045593318e11b63919b7326aa06f97f0"
    lines: "266-284"
    symbol: "schnorr448_sign"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/c_api.zig#L266-L284"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/schnorr.zig"
    blob: "23fa60ecdb375b0c8efcee25f505cf06657b0232"
    lines: "70-105"
    symbol: "sign"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/schnorr.zig#L70-L105"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/musig2.zig"
    blob: "1969a40bf1f0720fbd18d5e12cb7206264332dbc"
    lines: "1036-1057"
    symbol: "partialSign"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/musig2.zig#L1036-L1057"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/bip32.zig"
    blob: "bfcd69fb196ceb55f14233c88dd82f4f694b7b3f"
    lines: "127-151"
    symbol: "deriveChild"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/bip32.zig#L127-L151"
links:
  - type: "about"
    target: "COD-ext-schnorr448-c-api"
  - type: "about"
    target: "IMP-ext-schnorr448"
  - type: "cites"
    target: "FND-321814"
targets:
  - "COD-ext-schnorr448-c-api"
  - "IMP-ext-schnorr448"
finding_type: "sec"
claim: "In BP-WG/schnorr448 at commit 96710ea251eceb396934b4457f611421f7b0b9f8 compiled with Zig 0.17.1 for MSP430 (-target msp430-freestanding-none -mcpu=generic) across ReleaseFast, ReleaseSafe, and ReleaseSmall, LLVM lowers 32-bit and 64-bit carry/borrow chains in secret field and scalar arithmetic into inline forward jeq and jhs conditional branches (ReleaseFast: reduce28Limbs 106, Fe.mul 68, Fe.sq 53, carryFold64 42, condSubL 27, Scalar.mul 26, Scalar.add 25, fromBytesCanonical 8 carry + 1 error; ReleaseSmall: recombineKaratsuba 44, carryFold64 42, reduce28Limbs 32, looped Scalar.mul 5, Scalar.add 4, subRaw 3, condSubL 2), while field.carryFold32 emits 0 conditional branches in ReleaseFast and ReleaseSmall as a negative control."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml: introduces secret-dependent conditional carry/borrow branches (creating 1-to-2-cycle per-branch instruction-count and timing deltas on MSP430 per TI SLAU144/SLAU208) on a 16-bit freestanding MCU target not listed as an audited default target in README.md."
assumptions:
  - "BP-WG/schnorr448 is compiled with Zig 0.17.1 for 16-bit MSP430 (-target msp430-freestanding-none -mcpu=generic) and an adversary can measure fine-grained execution timing or power/EM traces of schnorr448_sign, MuSig2 partialSign, or BIP-32 child derivation."
evidence: "Zig 0.17.1 MSP430 assembly generated from unmodified BP-WG/schnorr448 (96710ea251ec) across ReleaseFast, ReleaseSafe, and ReleaseSmall and classified by findings/FND-377104/evidence/audit_msp430_branches.py (separating backward loop jumps from forward carry/borrow jeq/jhs jumps, with field.carryFold32=0 negative control in ReleaseFast and ReleaseSmall)."
evidence_receipts:
  - claim: "Zig 0.17.1 MSP430 assembly of BP-WG/schnorr448 emits inline forward jeq/jhs carry/borrow branches in ReleaseFast (106 reduce28Limbs, 68 Fe.mul, 53 Fe.sq, 42 carryFold64, 27 condSubL, 26 Scalar.mul, 25 Scalar.add, 8+1 fromBytesCanonical) and ReleaseSmall, with carryFold32=0 control."
    method: "runner"
    pin_index: 0
    result: "supports"
    evidence_path: "findings/FND-377104/evidence/audit_msp430_branches.py"
    limitations: "Verified via Zig 0.17.1 MSP430 assembly inspection and branch classification; hardware cycle deltas are cited from TI MSP430 SLAU144/SLAU208 rather than measured on physical silicon."
finder_confidence: 0.98
prior_art: "Distinct from FND-321814 (AVR target branch lowering); demonstrates inline jeq/jhs carry/borrow branch emission on the 16-bit MSP430 LLVM backend across ReleaseFast, ReleaseSafe, and ReleaseSmall with carryFold32=0 negative control."
---

## What the text says

In `BP-WG/schnorr448`, `include/schnorr448.h`, lines 194-208, states that `schnorr448_sign` executes in constant time with respect to `sk`, `aux_rand`, and the internal nonce `k`. `README.md`, lines 10-16 and 852, presents constant-time arithmetic for valid secret values as a design goal across freestanding targets while noting that assurance depends on the exact compiler and hardware.

## The issue

This finding is about the external `BP-WG/schnorr448` library, not the SHRINCS scheme itself. When compiled with Zig 0.17.1 for 16-bit MSP430 (`-target msp430-freestanding-none -mcpu=generic`) across `ReleaseFast`, `ReleaseSafe`, and `ReleaseSmall`, LLVM lowers 32-bit and 64-bit carry and borrow chains in secret field and scalar arithmetic (`deps/decaf448.zig/src/field.zig` and `scalar.zig`) into inline forward `jeq` and `jhs` conditional branches.

## Does it matter

Yes, at low severity for MSP430 deployments. In `ReleaseFast`, `reduce28Limbs` emits 106 forward `jeq`/`jhs` branches, `Fe.mul` emits 68, `Fe.sq` emits 53, `carryFold64` emits 42, `condSubL` emits 27, `Scalar.mul` emits 26, `Scalar.add` emits 25, and `fromBytesCanonical` emits 8 carry branches (plus 1 error check), while `carryFold32` emits 0 as a clean control. On MSP430 (TI SLAU144/SLAU208), taken versus skipped branch bodies create 1-to-2-cycle timing deltas per carry/borrow.

## What would fix it

Add an explicit compile-time target guard rejecting unaudited 16-bit MSP430 builds (or emit branchless MSP430 `addc`/`subc` carry-chain assembly) and add an automated disassembly branch check to CI for supported embedded targets.

## Words I introduce

None.

---

## Detailed Analysis

### 1. Reachability from Public C and Zig APIs

Every affected field and scalar routine in `deps/decaf448.zig` lies directly on secret-dependent signing and derivation paths in `BP-WG/schnorr448`:

- `schnorr448_sign` (`src/c_api.zig:266-284` -> `src/schnorr.zig:70-105`): calls `Scalar.fromBytesCanonical(sk)`, `Scalar.fromBytesWide` (`reduce28Limbs`), scalar multiplication (`Fe.mul`, `Fe.sq`, `carryFold64`, `recombineKaratsuba`), `Scalar.mul`, `Scalar.add`, and `condSubL`.
- `musig2.partialSign` (`src/musig2.zig:1036-1057`): calls `Scalar.fromBytesCanonical`, `Scalar.mul`, `Scalar.add`, and `condSubL` on secret key and nonce scalars.
- `bip32.deriveChild` (`src/bip32.zig:127-151`): calls `Scalar.fromBytesCanonical` and `Scalar.add` (`condSubL`) on secret child key tweaks.

### 2. Zig 0.17.1 MSP430 Branch Audit (`-target msp430-freestanding-none -mcpu=generic`)

Compiling `src/c_api.zig` with `-Mdecaf448=deps/decaf448.zig/src/root.zig` using Zig `0.17.1` and classifying every conditional jump in `findings/FND-377104/evidence/audit_msp430_branches.py` (separating backward loop branches from forward `jeq`/`jhs` carry/borrow branches):

| Function | `ReleaseFast` fwd `jeq`+`jhs` | `ReleaseSafe` fwd `jeq`+`jhs` | `ReleaseSmall` fwd `jeq`+`jhs` | Notes |
|---|---:|---:|---:|---|
| `scalar.reduce28Limbs` | **106** (`105` `jeq`, `1` `jhs`) | **106** (`105` `jeq`, `1` `jhs`) | **32** (`32` `jeq`, looped) | 2 backward loop jumps excluded |
| `field.Fe.mul` | **68** (`68` `jeq`) | **28** (`28` `jeq`) | 0 (calls `recombineKaratsuba`/`carryFold64`) | Inlined Karatsuba in `ReleaseFast` |
| `field.Fe.sq` | **53** (`50` `jeq`, `3` `jhs`) | **32** (`29` `jeq`, `3` `jhs`) | 0 (calls helpers) | 6 backward loop jumps excluded |
| `field.recombineKaratsuba` | (inlined into `Fe.mul`/`Fe.sq`) | **151** (`151` `jeq`) | **44** (`44` `jeq`) | Out-of-line in `ReleaseSafe`/`ReleaseSmall` |
| `field.carryFold64` | **42** (`40` `jeq`, `2` `jhs`) | **72** (`70` `jeq`, `2` `jhs`) | **42** (`40` `jeq`, `2` `jhs`) | Identical 42 branches in Fast & Small |
| `scalar.condSubL` | **27** (`14` `jeq`, `13` `jhs`) | **27** (`14` `jeq`, `13` `jhs`) | **2** (`2` `jeq`, looped) | Secret `subRaw` borrow chain |
| `scalar.Scalar.mul` | **26** (`26` `jeq`) | **26** (`26` `jeq`) | **5** (`5` `jeq`, looped) | Secret scalar multiply |
| `scalar.Scalar.add` | **25** (`13` `jeq`, `12` `jhs`) | **25** (`13` `jeq`, `12` `jhs`) | **4** (`3` `jeq`, `1` `jhs`, looped) | Secret `addRaw` + `condSubL` |
| `scalar.Scalar.fromBytesCanonical` | **9** (`8` carry + `1` error `jeq`) | **9** (`8` carry + `1` error `jeq`) | **5** (`5` `jeq`, looped) | Secret key load |
| `scalar.subRaw` | (inlined) | (inlined) | **3** (`2` `jeq`, `1` `jhs`, looped) | Out-of-line in `ReleaseSmall` |
| `field.carryFold32` (**control**) | **0** | 15 (safety traps) | **0** | Clean zero-branch negative control |

### 3. Hardware Timing Mechanism (TI SLAU144 / SLAU208)

On the 16-bit MSP430 architecture (TI MSP430x2xx Family User's Guide SLAU144 / MSP430x5xx SLAU208), conditional jumps (`jeq`/`jhs`) take 2 clock cycles regardless of taken/not-taken, **but** LLVM uses them to jump over 1-to-2-cycle carry/borrow adjustment instructions (`inc`/`adc`/`add #1`/`dec`/`subc`), producing a direct 1-to-2-cycle execution-time delta on every secret-dependent carry or borrow bit across the 14-limb scalar and 16-limb field chains.
