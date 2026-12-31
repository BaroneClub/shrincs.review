---
id: "FND-377000"
type: "finding"
title: "Zig 0.17.1 scalar secureZero emits phantom zeros while spills persist"
summary: "Under Zig 0.17.1 ReleaseFast and ReleaseSafe, LLVM SROA lowers defer std.crypto.secureZero in decaf448 scalar helpers to volatile zero stores on unwritten phantom stack slots while leaving spilled secret limbs unwiped across x86_64, AArch64, Cortex-M4, and Cortex-M0."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
  subagents:
    - tool: "antigravity"
      model: "gemini"
      role: "clean-room re-derivation and draft"
    - tool: "antigravity"
      model: "gemini"
      role: "independent verification and consistency audit"
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-1011388"
lease: "LSE-430505"
pins:
  - pin: "PIN-EXT-ext-schnorr448"
    path: "include/schnorr448.h"
    blob: "56882da8c8b8f608b5ac078170f5919a707eefa6"
    lines: "194-208"
    symbol: "schnorr448_sign secret-wiping contract"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/include/schnorr448.h#L194-L208"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "README.md"
    blob: "f2dbc42172cb42bdf9b40dd12523da6d4e4929a1"
    lines: "796-865"
    symbol: "Disassembly, Zeroization & Stack-Budget Audit"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/README.md#L796-L865"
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
claim: "In BP-WG/schnorr448 at commit 96710ea251eceb396934b4457f611421f7b0b9f8 compiled with Zig 0.17.1 (ReleaseFast and ReleaseSafe), LLVM SROA lowers defer std.crypto.secureZero in deps/decaf448.zig/src/scalar.zig (scalar.condSubL, scalar.Scalar.add, and scalar.Scalar.fromBytesCanonical) into 8-16 volatile zero stores targeting unwritten phantom stack slots while leaving 3-56 spilled secret limb slots unwiped across x86_64, AArch64, Cortex-M4, and Cortex-M0; linked x86_64 libschnorr448.a disassembly shows disjoint phantom vs spill ranges and a live x86_64 schnorr448_sign 64 KiB dead-stack probe (control_noop=0) recovers 5-6 diff.limbs and all 14 sk limbs adjacent to 56-byte zero blocks."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml: defeats the explicit secret-wiping guarantee in include/schnorr448.h lines 195-197 and README.md lines 827 and 856 while emitting deceptive volatile zero stores in disassembly; exploitation requires local post-return dead-stack disclosure."
assumptions:
  - "A caller invokes schnorr448_sign or MuSig2 signing built with Zig 0.17.1 (ReleaseFast or ReleaseSafe), and a local observer inspects unzeroed dead stack frames after return."
evidence: "Four-ISA Zig 0.17.1 assembly slot audits (x86_64, AArch64, Cortex-M4, Cortex-M0 across ReleaseFast and ReleaseSafe), linked x86_64 libschnorr448.a objdump disassembly, and a live x86_64 schnorr448_sign 64 KiB dead-stack harness (findings/FND-377000/evidence/repro_schnorr448_phantom_zero_stack.c, control_noop=0): scalar.Scalar.add emits 14 phantom 4B zero stores and 0 wiped slots alongside 17-30 unwiped spill slots across all 4 ISAs; scalar.condSubL emits 8-14 phantom zero stores and 0 wiped slots alongside 10-24 unwiped spill slots in ReleaseFast; live schnorr448_sign recovers 6/14 (ReleaseFast) and 5/14 (ReleaseSafe) diff=sk-l limbs (with diff.limb[12] 4 bytes from a 56-byte zero block) and 14/14 sk limbs."
evidence_receipts:
  - claim: "Zig 0.17.1 ReleaseFast/ReleaseSafe emits 8-16 phantom 4B zero stores in scalar.condSubL, scalar.Scalar.add, and fromBytesCanonical while leaving 3-56 spill slots unwiped across 4 ISAs; live x86_64 schnorr448_sign (control_noop=0) recovers 5-6 diff.limbs and 14/14 sk limbs."
    method: "runner"
    pin_index: 0
    result: "supports"
    evidence_path: "findings/FND-377000/evidence/repro_schnorr448_phantom_zero_stack.c"
    limitations: "Live dead-stack execution ran on x86_64 Linux (control_noop=0); AArch64, Cortex-M4, and Cortex-M0 counts come from Zig 0.17.1 LLVM assembly slot audits."
finder_confidence: 0.98
prior_art: "Distinct from FND-321814 (AVR branch lowering) and prior source-level by-value copy findings on schnorr448; specifically demonstrates compiler-level LLVM SROA phantom volatile zero stores targeting unwritten stack allocas alongside unwiped spilled secret limbs across four ISAs."
---

## What the text says

In `BP-WG/schnorr448`, `include/schnorr448.h`, lines 194-208, promises that `schnorr448_sign` wipes all internal secret temporaries before returning on both success and error paths. `README.md`, lines 825-827 and 856, advises auditors to inspect release disassembly to confirm that volatile `secureZero` stores survive optimization.

## The issue

This finding is about the external `BP-WG/schnorr448` library, not the SHRINCS scheme itself. Under Zig 0.17.1 (`ReleaseFast` and `ReleaseSafe`), LLVM SROA promotes the live `diff.limbs` and `sum.limbs` arrays in `deps/decaf448.zig/src/scalar.zig` (`scalar.condSubL`, `scalar.Scalar.add`, `scalar.Scalar.fromBytesCanonical`) into virtual registers and spills them to separate stack slots, while lowering `defer std.crypto.secureZero` to volatile zero stores aimed at unwritten phantom stack slots.

## Does it matter

Yes, at low severity. Across `x86_64`, AArch64, Cortex-M4, and Cortex-M0, release disassembly still shows 8 to 16 volatile zero stores per helper—passing the `README.md` disassembly check—while leaving 3 to 56 real spilled limb slots unwiped. Live `x86_64` `schnorr448_sign` dead-stack inspection recovers spilled `diff` and `sk` limbs directly adjacent to 56-byte zero blocks.

## What would fix it

Perform scalar reductions and wipes through a non-promoted buffer behind an opaque compiler barrier, and scrub stack frames at the C ABI boundary rather than relying on post-SROA `defer std.crypto.secureZero` on local by-value structs.

## Words I introduce

None.

---

## Detailed Analysis

### 1. Root Cause in `deps/decaf448.zig/src/scalar.zig`

`schnorr448_sign` (`src/c_api.zig:266-284`, `src/schnorr.zig:70-105`) and `musig2.partialSign` (`src/musig2.zig:1036-1057`) call `decaf448` scalar helpers whose temporary limb structs are wiped via `defer wipe(&diff.limbs)` / `defer wipe(&sum.limbs)` (`std.crypto.secureZero(u32, buf)`):

- `scalar.Scalar.fromBytesCanonical` (`deps/decaf448.zig/src/scalar.zig:54-68`)
- `scalar.Scalar.add` (`deps/decaf448.zig/src/scalar.zig:96-100`)
- `scalar.condSubL` (`deps/decaf448.zig/src/scalar.zig:235-246`)

Because the arithmetic consumes `diff.limbs` / `sum.limbs` as SSA values while `secureZero` runs only in the epilogue, LLVM SROA promotes the live limbs to registers (which register allocation then spills to fresh stack slots) and keeps a disjoint 56-byte stack alloca solely to satisfy the volatile zero stores. That phantom alloca is never written with secret data; the real spilled secret limbs live at adjacent offsets and are never cleared.

### 2. Four-ISA Zig 0.17.1 Assembly Slot Audit

Compiling `src/c_api.zig` with `-Mdecaf448=deps/decaf448.zig/src/root.zig` using Zig `0.17.1` across `x86_64-linux-gnu`, `aarch64-linux-gnu`, `thumb-freestanding-none -mcpu=cortex_m4` (`README.md:807`), and `thumb-freestanding-none -mcpu=cortex_m0`, classifying every 4-byte stack slot as **phantom** (written only with zero), **unwiped** (written with non-zero spill data, never zeroed), or **wiped** (written with non-zero data and then zeroed):

| Target ISA | Mode | Function | Phantom 4B Zero Slots | Unwiped 4B Spill Slots | Properly Wiped 4B Slots |
|---|---|---|---:|---:|---:|
| `x86_64` | `ReleaseFast` | `scalar.Scalar.add` | 14 | 17 | 0 |
| `x86_64` | `ReleaseFast` | `scalar.condSubL` | 14 | 11 | 0 |
| `x86_64` | `ReleaseFast` | `scalar.Scalar.fromBytesCanonical` | 14 | 3 | 14 |
| `x86_64` | `ReleaseSafe` | `scalar.Scalar.add` | 14 | 17 | 0 |
| `x86_64` | `ReleaseSafe` | `scalar.condSubL` | 0 | 52 | 14 |
| `x86_64` | `ReleaseSafe` | `scalar.Scalar.fromBytesCanonical` | 14 | 3 | 14 |
| `aarch64` | `ReleaseFast` | `scalar.Scalar.add` | 14 | 20 | 0 |
| `aarch64` | `ReleaseFast` | `scalar.condSubL` | 8 | 24 | 0 |
| `aarch64` | `ReleaseFast` | `scalar.Scalar.fromBytesCanonical` | 0 | 4 | 14 |
| `aarch64` | `ReleaseSafe` | `scalar.Scalar.add` | 14 | 20 | 0 |
| `aarch64` | `ReleaseSafe` | `scalar.condSubL` | 0 | 56 | 8 |
| `aarch64` | `ReleaseSafe` | `scalar.Scalar.fromBytesCanonical` | 0 | 4 | 14 |
| `cortex_m4` | `ReleaseFast` & `ReleaseSafe` | `scalar.Scalar.add` | 14 | 30 | 0 |
| `cortex_m4` | `ReleaseFast` & `ReleaseSafe` | `scalar.condSubL` | 14 | 22 | 0 |
| `cortex_m4` | `ReleaseFast` & `ReleaseSafe` | `scalar.Scalar.fromBytesCanonical` | 16 | 5 | 12 |
| `cortex_m0` | `ReleaseFast` & `ReleaseSafe` | `scalar.Scalar.add` | 14 | 30 | 0 |
| `cortex_m0` | `ReleaseFast` & `ReleaseSafe` | `scalar.condSubL` | 14 | 22 | 0 |
| `cortex_m0` | `ReleaseFast` & `ReleaseSafe` | `scalar.Scalar.fromBytesCanonical` | 16 | 5 | 12 |

### 3. Linked `x86_64` Archive Disassembly (`libschnorr448.a`, `ReleaseFast`)

Disassembling `zig-out/lib/libschnorr448.a` (`objdump -d -M intel`) confirms the exact disjoint stack ranges:

- `scalar.condSubL` (137 lines): **14 phantom zero slots** at `[rbp-144 .. rbp-92]` (`0` wiped), next to **10 unwiped spill slots** at `[rbp-88]` and `[rbp-76 .. rbp-44]`.
- `scalar.Scalar.add` (101 lines): **14 phantom zero slots** at `[rbp-164 .. rbp-112]` (`0` wiped), next to **17 unwiped spill slots** at `[rbp-108 .. rbp-44]`.
- `scalar.Scalar.fromBytesCanonical` (195 lines): **14 phantom zero slots** at `[rbp-160 .. rbp-108]`, plus **3 unwiped spill slots** at `[rbp-164]`, `[rbp-104]`, `[rbp-100]`.

### 4. Live `x86_64` `schnorr448_sign` 64 KiB Dead-Stack Recovery

Linking `findings/FND-377000/evidence/repro_schnorr448_phantom_zero_stack.c` against `libschnorr448.a` (all inputs/outputs in global `.bss`, 64 KiB stack pre-sprayed with `0xA5`, `control_noop` negative control):

- **Negative control (`control_noop`, `ReleaseFast` and `ReleaseSafe`)**: `diff_limbs_recovered = 0/14`, `sk_limbs_recovered = 0/14`, `zero56_blocks = 0`.
- **Live `schnorr448_sign` (`ReleaseFast`, `rc = 0`)**: recovers **6/14 `diff = sk - l` limbs** (`diff.limb[8..13]`, with `diff.limb[12]` at offset `62584` directly 4 bytes adjacent to a 56-byte zero block at offset `62588`), **14/14 `sk` limbs**, and **20** contiguous 56-byte zero blocks.
- **Live `schnorr448_sign` (`ReleaseSafe`, `rc = 0`)**: recovers **5/14 `diff = sk - l` limbs** (`diff.limb[8..12]`, with `diff.limb[12]` at offset `62680` directly 4 bytes adjacent to a 56-byte zero block at offset `62684`), **14/14 `sk` limbs**, and **20** contiguous 56-byte zero blocks.

## Subagent Verification

- `clean-room re-derivation and draft`: compiled `BP-WG/schnorr448` (`96710ea251ec`) with Zig `0.17.1` across all four target ISAs and both `ReleaseFast`/`ReleaseSafe` modes, audited stack-slot store classes, and executed the live `x86_64` `schnorr448_sign` dead-stack harness.
- `independent verification and consistency audit`: independently verified linked `libschnorr448.a` `objdump -d` offsets (`[rbp-144..rbp-92]` vs `[rbp-88..-44]`), verified `control_noop = 0` on both `ReleaseFast` and `ReleaseSafe`, and confirmed all source line numbers and blob SHAs against pinned commit `96710ea251ec`.
