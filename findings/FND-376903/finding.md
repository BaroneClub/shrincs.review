---
id: "FND-376903"
type: "finding"
title: "schnorr448 MuSig2 nonce_gen and counter_nonce_gen leak sk on errors and sk/k1/k2 on success"
summary: "In BP-WG/schnorr448, musig2.raw.nonceGenInto parses sk_ptr.* by value before validating aggpk and extra_in.len, leaving 1-13 intact 56-byte copies of long-term sk on dead stack on error returns and sk/k1/k2 on success across all four Zig 0.17.1 modes."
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
task: "TASK-1011382"
lease: "LSE-430377"
pins:
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/musig2.zig"
    blob: "1969a40bf1f0720fbd18d5e12cb7206264332dbc"
    lines: "825-848"
    symbol: "musig2.raw.nonceGenInto validation order and sk_ptr.* by-value parse"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/musig2.zig#L825-L848"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/musig2.zig"
    blob: "1969a40bf1f0720fbd18d5e12cb7206264332dbc"
    lines: "905-937"
    symbol: "musig2.raw.nonceGenInto toBytes() return and counterNonceGenInto"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/musig2.zig#L905-L937"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "include/schnorr448.h"
    blob: "56882da8c8b8f608b5ac078170f5919a707eefa6"
    lines: "440-474"
    symbol: "C API secret-wiping contract for nonce_gen and counter_nonce_gen"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/include/schnorr448.h#L440-L474"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/c_api.zig"
    blob: "a0243f05045593318e11b63919b7326aa06f97f0"
    lines: "533-630"
    symbol: "schnorr448_musig2_nonce_gen and schnorr448_musig2_counter_nonce_gen"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/c_api.zig#L533-L630"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "README.md"
    blob: "f2dbc42172cb42bdf9b40dd12523da6d4e4929a1"
    lines: "825-865"
    symbol: "Explicit defer zeroization contract"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/README.md#L825-L865"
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
claim: "In BP-WG/schnorr448 at commit 96710ea251eceb396934b4457f611421f7b0b9f8, musig2.raw.nonceGenInto (src/musig2.zig lines 836-846) passes sk_ptr.* by value to decaf448.Scalar.fromBytesCanonical at line 837 before validating public aggpk (line 841) and extra.len (line 846), leaving intact 56-byte copies of long-term sk on dead stack on error returns (rc=-4 bad aggpk, rc=-109 oversized extra_in) across all four Zig 0.17.1 modes (1-2 copies in ReleaseFast/ReleaseSafe, 1-4 in ReleaseSmall, 12-13 in Debug), and both schnorr448_musig2_nonce_gen and schnorr448_musig2_counter_nonce_gen also leave sk (all modes) and secret nonces k2 (ReleaseSafe/ReleaseSmall/Debug) and k1 (ReleaseSmall/Debug) on dead stack on rc=0 success, contrary to include/schnorr448.h lines 440-441 and 473-474."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml: breaks the explicit header contract in include/schnorr448.h lines 440-441 and 473-474 by leaving intact 56-byte copies of long-term sk on dead stack even on immediate error exits from invalid public inputs (and sk/k1/k2 on success), requiring local stack-memory disclosure to recover."
assumptions:
  - "A caller invokes schnorr448_musig2_nonce_gen (with non-NULL sk) or schnorr448_musig2_counter_nonce_gen built with Zig 0.17.1, and an observer later inspects unzeroed dead stack frames."
evidence: "Live x86_64 C harness (findings/FND-376903/evidence/repro_schnorr448_musig2_stack.c) using 0xA5 stack pre-spray and global .bss buffers (control_noop = 0 across all modes) linked against libschnorr448.a built with Zig 0.17.1 across ReleaseFast, ReleaseSafe, ReleaseSmall, and Debug: both nonce_gen and counter_nonce_gen leave sk_copies=1 on rc=-4 and sk_copies=2 on rc=-109 in ReleaseFast/ReleaseSafe (1/4 in ReleaseSmall, 12/13 in Debug), and leave sk=1 (all release modes; 5 in Debug), k2=1 (ReleaseSafe), k1=1/k2=3 (ReleaseSmall), and k1=5/k2=9 (Debug) on rc=0 success."
evidence_receipts:
  - claim: "Live x86_64 dead-stack harness linked against Zig 0.17.1 libschnorr448.a (all 4 modes, control_noop=0) proves nonce_gen and counter_nonce_gen leave intact 56-byte sk copies on rc=-4 and rc=-109 errors and sk/k1/k2 copies on rc=0 success."
    method: "runner"
    pin_index: 0
    result: "supports"
    evidence_path: "findings/FND-376903/evidence/repro_schnorr448_musig2_stack.c"
    limitations: "Measured on x86_64-linux with Zig 0.17.1; requires post-return dead-stack disclosure to recover the 56-byte copies."
finder_confidence: 0.98
prior_art: "Checked live MCP duplicate_check (duplicate: false; max similarity 0.333). Distinct from FND-321814 (AVR branch lowering) and prior stack-residue findings on partial_sign, deterministic_sign, sign, and BIP-32; specifically demonstrates sk exposure on invalid-public-input error exits in nonce_gen and counter_nonce_gen."
---

## What the text says

In `BP-WG/schnorr448`, `include/schnorr448.h`, lines 440–441 and 473–474, documents that `schnorr448_musig2_nonce_gen` and `schnorr448_musig2_counter_nonce_gen` wipe all staged secret temporaries before returning on both success and error paths. In `src/musig2.zig`, lines 825–848, `musig2.raw.nonceGenInto` validates `sk` at line 837 (`fromBytesCanonical(sk_ptr.*)`) before validating public `aggpk` (line 841) and `extra.len` (line 846), and returns `k1.toBytes()` and `k2.toBytes()` at lines 912–913.

## The issue

This finding is about the external `BP-WG/schnorr448` library, not the SHRINCS scheme itself. Because `musig2.raw.nonceGenInto` passes `sk_ptr.*` by value before checking `aggpk` and `extra.len`, calling `nonce_gen` or `counter_nonce_gen` with an invalid `aggpk` (`rc = -4`) or oversized `extra_in` (`rc = -109`) leaves intact 56-byte copies of long-term `sk` on the dead stack even though no nonce is generated. On success (`rc = 0`), both functions also leave `sk` (all four Zig 0.17.1 modes) and `k2`/`k1` (`ReleaseSafe`/`ReleaseSmall`/`Debug`) on the dead stack.

## Does it matter

Yes, at low severity. `nonce_gen` accepts `sk` only as optional entropy hardening, yet malformed public inputs trigger an immediate error exit leaving 1 to 13 intact 56-byte copies of long-term `sk` in dead stack memory, contradicting the error-path wiping contract.

## What would fix it

Validate `aggpk` and `extra.len` before touching `sk_ptr`, take `sk` by pointer in `fromBytesCanonical`, and write `k1`/`k2` via an out-pointer instead of returning `[56]u8` by value.

## Words I introduce

None.

---

## Detailed Analysis

### 1. Validation-Order & By-Value Copy Root Cause

In `src/musig2.zig` (at `PIN-EXT-ext-schnorr448`, commit `96710ea251eceb396934b4457f611421f7b0b9f8`):

- Lines 836–846: `nonceGenInto` dereferences `sk_ptr.*` by value at line 837 (`decaf448.Scalar.fromBytesCanonical(sk_ptr.*)`) *before* checking `aggpk` (line 841) and `extra.len > std.math.maxInt(u32)` (line 846). Even though `x.zeroize()` runs on `defer` (line 838) and `c_api.zig` zeroes `sk_buf`/`sk_copy` (lines 560, 618), the by-value 56-byte argument copies created for `fromBytesCanonical` sit in unnamed stack slots outside `secureZero`.
- Lines 912–913: `out_secnonce.k1 = k1.toBytes(); out_secnonce.k2 = k2.toBytes();` returns 56-byte arrays by value, leaving unwiped `k1`/`k2` copies on dead stack frames in `ReleaseSafe`, `ReleaseSmall`, and `Debug`.

### 2. Live 4-Mode Zig 0.17.1 Dead-Stack Measurements (Runner Evidence)

Built `libschnorr448.a` with Zig `0.17.1` across all four optimization modes and ran `findings/FND-376903/evidence/repro_schnorr448_musig2_stack.c` (`0xA5` 16 KiB pre-spray, all inputs/outputs/snapshots in global `.bss`, `control_noop = 0` in every mode):

```text
=== ZIG 0.17.1 ReleaseFast ===
  control_noop           rc=   0 | sk_copies=0 | k1_copies=0 | k2_copies=0
  nonce_gen bad_aggpk    rc=  -4 | sk_copies=1 | k1_copies=0 | k2_copies=0
  nonce_gen big_extra    rc=-109 | sk_copies=2 | k1_copies=0 | k2_copies=0
  nonce_gen ok           rc=   0 | sk_copies=1 | k1_copies=0 | k2_copies=0
  counter_ng bad_aggpk   rc=  -4 | sk_copies=1 | k1_copies=0 | k2_copies=0
  counter_ng big_extra   rc=-109 | sk_copies=2 | k1_copies=0 | k2_copies=0
  counter_ng ok          rc=   0 | sk_copies=1 | k1_copies=0 | k2_copies=0
=== ZIG 0.17.1 ReleaseSafe ===
  control_noop           rc=   0 | sk_copies=0 | k1_copies=0 | k2_copies=0
  nonce_gen bad_aggpk    rc=  -4 | sk_copies=1 | k1_copies=0 | k2_copies=0
  nonce_gen big_extra    rc=-109 | sk_copies=2 | k1_copies=0 | k2_copies=0
  nonce_gen ok           rc=   0 | sk_copies=1 | k1_copies=0 | k2_copies=1
  counter_ng bad_aggpk   rc=  -4 | sk_copies=1 | k1_copies=0 | k2_copies=0
  counter_ng big_extra   rc=-109 | sk_copies=2 | k1_copies=0 | k2_copies=0
  counter_ng ok          rc=   0 | sk_copies=1 | k1_copies=0 | k2_copies=1
=== ZIG 0.17.1 ReleaseSmall ===
  control_noop           rc=   0 | sk_copies=0 | k1_copies=0 | k2_copies=0
  nonce_gen bad_aggpk    rc=  -4 | sk_copies=1 | k1_copies=0 | k2_copies=0
  nonce_gen big_extra    rc=-109 | sk_copies=4 | k1_copies=0 | k2_copies=0
  nonce_gen ok           rc=   0 | sk_copies=1 | k1_copies=1 | k2_copies=3
  counter_ng bad_aggpk   rc=  -4 | sk_copies=1 | k1_copies=0 | k2_copies=0
  counter_ng big_extra   rc=-109 | sk_copies=4 | k1_copies=0 | k2_copies=0
  counter_ng ok          rc=   0 | sk_copies=1 | k1_copies=1 | k2_copies=3
=== ZIG 0.17.1 Debug ===
  control_noop           rc=   0 | sk_copies=0 | k1_copies=0 | k2_copies=0
  nonce_gen bad_aggpk    rc=  -4 | sk_copies=12 | k1_copies=0 | k2_copies=0
  nonce_gen big_extra    rc=-109 | sk_copies=13 | k1_copies=0 | k2_copies=0
  nonce_gen ok           rc=   0 | sk_copies=5 | k1_copies=5 | k2_copies=9
  counter_ng bad_aggpk   rc=  -4 | sk_copies=12 | k1_copies=0 | k2_copies=0
  counter_ng big_extra   rc=-109 | sk_copies=13 | k1_copies=0 | k2_copies=0
  counter_ng ok          rc=   0 | sk_copies=5 | k1_copies=5 | k2_copies=9
```

### 3. Prior-work relation

- Distinct from `FND-321814` (AVR branch lowering) and prior stack-residue findings covering `partial_sign`, `deterministic_sign`, `sign`, and BIP-32; specifically proves `sk` exposure on invalid-public-input error exits (`rc = -4`, `rc = -109`) as well as `sk`/`k1`/`k2` on success in `nonce_gen` and `counter_nonce_gen`.
