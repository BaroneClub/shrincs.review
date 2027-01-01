---
id: "FND-376942"
type: "finding"
title: "schnorr448 hash.hmacSha256 leaves unwiped Sha256.round inner_digest and PRK^0x5c across BIP-32 APIs"
summary: "In BP-WG/schnorr448, hash.hmacSha256 calls Zig 0.17.1 Sha256.round whose unwiped [64]u32 message schedule leaves 256-bit inner_digest (all 4 modes) and 128-256 bits of PRK^0x5c (ReleaseSafe/ReleaseSmall/Debug) on dead stack across all five BIP-32 C APIs."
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
task: "TASK-1011386"
lease: "LSE-430435"
pins:
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/hash.zig"
    blob: "0e6a7d0454b500b443bbc4e86eda1baf7bafd5e0"
    lines: "101-141"
    symbol: "hash.hmacSha256 calling std.crypto.hash.sha2.Sha256"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/hash.zig#L101-L141"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/bip32.zig"
    blob: "bfcd69fb196ceb55f14233c88dd82f4f694b7b3f"
    lines: "91-194"
    symbol: "BIP-32 masterFromSeed, deriveChildSecret, deriveChildPublicWithTweak, deriveChildPublic"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/bip32.zig#L91-L194"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "include/schnorr448.h"
    blob: "56882da8c8b8f608b5ac078170f5919a707eefa6"
    lines: "249-354"
    symbol: "BIP-32 C API secret-wiping contracts"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/include/schnorr448.h#L249-L354"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/c_api.zig"
    blob: "a0243f05045593318e11b63919b7326aa06f97f0"
    lines: "311-455"
    symbol: "BIP-32 C API wrappers"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/c_api.zig#L311-L455"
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
claim: "In BP-WG/schnorr448 at commit 96710ea251eceb396934b4457f611421f7b0b9f8, hash.hmacSha256 (src/hash.zig lines 101-141) wipes o_key_pad, inner_digest, and outer_hash via defer std.crypto.secureZero, yet delegates compression to Zig 0.17.1 std.crypto.hash.sha2.Sha256.round whose internal 64-word stack message schedule (var s: [64]u32) is never zeroed; across all five BIP-32 C entrypoints (master_from_seed, hardened and normal derive_xprv, derive_xpub, derive_xpub_tweak), live x86_64 dead-stack snapshots verified against an RFC 2104 oracle show full 256-bit inner_digest in all four Zig 0.17.1 modes (ReleaseFast/ReleaseSafe/ReleaseSmall/Debug) plus 128-bit PRK^0x5c in ReleaseSafe/ReleaseSmall and full 256-bit PRK^0x5c in Debug."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml: contradicts src/hash.zig lines 101-141 and include/schnorr448.h lines 249-354 by leaving 256-bit HMAC inner_digest (all modes) and 128-256 bits of secret PRK^0x5c (ReleaseSafe/ReleaseSmall/Debug) on dead stack across every BIP-32 derivation call; requires local stack-memory disclosure to recover."
assumptions:
  - "A caller invokes any of the five BIP-32 C entrypoints built with Zig 0.17.1 and an observer inspects dead stack frames after the call returns."
evidence: "Live x86_64 C snapshot harness (findings/FND-376942/evidence/repro_schnorr448_bip32_hmac_stack.c, 0xA5 pre-spray, global .bss buffers, control_noop=0 in all modes) verified against an independent Python RFC 2104 HMAC-SHA256 oracle across all four Zig 0.17.1 modes: all five BIP-32 entrypoints leak 256-bit full inner_digest in ReleaseFast, ReleaseSafe, ReleaseSmall, and Debug, plus 128-bit PRK^0x5c in ReleaseSafe and ReleaseSmall and full 256-bit PRK^0x5c in Debug."
evidence_receipts:
  - claim: "Live x86_64 dead-stack snapshots across all 4 Zig 0.17.1 modes (control_noop=0) verified against an RFC 2104 oracle prove all 5 BIP-32 entrypoints leak 256-bit inner_digest (all modes) and 128-bit (ReleaseSafe/ReleaseSmall) to 256-bit (Debug) PRK^0x5c."
    method: "runner"
    pin_index: 0
    result: "supports"
    evidence_path: "findings/FND-376942/evidence/repro_schnorr448_bip32_hmac_stack.c"
    limitations: "Measured on x86_64-linux with Zig 0.17.1 (16 KiB probe for release modes, 64 KiB probe for Debug); requires post-return dead-stack disclosure."
finder_confidence: 0.98
prior_art: "Checked live MCP duplicate_check (0 matches). Distinct from FND-321814 (AVR branch lowering) and prior stack-residue findings on MuSig2/Schnorr by-value copies; specifically isolates the unwiped std.crypto.hash.sha2.Sha256.round [64]u32 stack schedule inside hash.hmacSha256 across all five BIP-32 C APIs."
---

## What the text says

In `BP-WG/schnorr448`, `src/hash.zig`, lines 101–141, implements `hash.hmacSha256` directly over `std.crypto.hash.sha2.Sha256` so every secret temporary (`key_block`, `i_key_pad`, `o_key_pad`, `inner_hash`, `inner_digest`, `outer_hash`) is wiped via `defer std.crypto.secureZero`. Every BIP-32 entrypoint (`src/bip32.zig`, lines 91–194; `include/schnorr448.h`, lines 249–354) calls `hash.hmacSha256(&prk, ...)` as its final step and promises temporary wiping on all exit paths.

## The issue

This finding is about the external `BP-WG/schnorr448` library, not the SHRINCS scheme itself. Although `hash.hmacSha256` wipes its own local `Sha256` structs and key pads, Zig 0.17.1's `Sha256.round` allocates an internal 64-word stack message schedule (`var s: [64]u32`) that it never zeroes. Across all five BIP-32 C entrypoints (`master_from_seed`, hardened and normal `derive_xprv`, `derive_xpub`, `derive_xpub_tweak`), dead stack frames retain full 256-bit `inner_digest` in all four Zig 0.17.1 modes plus 128-bit (`ReleaseSafe`/`ReleaseSmall`) to 256-bit (`Debug`) `PRK ^ 0x5c`.

## Does it matter

Yes, at low severity. In `master_from_seed` and hardened `derive_xprv`, `PRK` is the secret intermediate key deriving both child secret key and chain code, so leaving `PRK ^ 0x5c` and `inner_digest` on dead stack contradicts the HMAC wiping guarantee.

## What would fix it

Replace `std.crypto.hash.sha2.Sha256` inside `hash.hmacSha256` with an in-crate SHA-256 compression function that calls `std.crypto.secureZero` on its `[64]u32` message schedule before returning.

## Words I introduce

None.

---

## Detailed Analysis

### 1. Root Cause in `src/hash.zig` and `std.crypto.hash.sha2.Sha256.round`

In `src/hash.zig` (at `PIN-EXT-ext-schnorr448`, commit `96710ea251eceb396934b4457f611421f7b0b9f8`), lines 134–140:
- `outer_hash.update(&o_key_pad)` compresses the 64-byte block `PRK ^ 0x5c || 0x5c^32` inside `Sha256.round`, loading its 16 big-endian 32-bit words into `var s: [64]u32` on `Sha256.round`'s stack frame.
- `outer_hash.update(&inner_digest); outer_hash.final(&out);` compresses `inner_digest || 0x80 || 0^23 || be64(768)` in `Sha256.round`, leaving all eight 32-bit words of `inner_digest` in `s[0..8]` on the dead stack frame.
- Because `defer std.crypto.secureZero(u8, std.mem.asBytes(&outer_hash))` only zeroes the `Sha256` struct in `hmacSha256`'s frame and cannot reach `Sha256.round`'s callee frame, the unwiped `[64]u32` schedule persists after all five BIP-32 C entrypoints return.

### 2. Live 4-Mode Zig 0.17.1 Dead-Stack Measurements (Runner Evidence)

Built `libschnorr448.a` with Zig `0.17.1` across all four optimization modes, ran `findings/FND-376942/evidence/repro_schnorr448_bip32_hmac_stack.c` (`0xA5` pre-spray, global `.bss` buffers, `control_noop = 0` in all modes), and matched against an independent Python RFC 2104 `hmac`/`hashlib` oracle:

```text
=== ZIG 0.17.1 ReleaseFast (16 KiB probe) ===
  control_noop       rc= 0 | inner_digest=  0b (full=False) | PRK^0x5c=  0b (full=False)
  master_from_seed   rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=  0b (full=False)
  derive_xprv_hard   rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=  0b (full=False)
  derive_xprv_norm   rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=  0b (full=False)
  derive_xpub        rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=  0b (full=False)
  derive_xpub_tweak  rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=  0b (full=False)
=== ZIG 0.17.1 ReleaseSafe (16 KiB probe) ===
  control_noop       rc= 0 | inner_digest=  0b (full=False) | PRK^0x5c=  0b (full=False)
  master_from_seed   rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=128b (full=False)
  derive_xprv_hard   rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=128b (full=False)
  derive_xprv_norm   rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=128b (full=False)
  derive_xpub        rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=128b (full=False)
  derive_xpub_tweak  rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=128b (full=False)
=== ZIG 0.17.1 ReleaseSmall (16 KiB probe) ===
  control_noop       rc= 0 | inner_digest=  0b (full=False) | PRK^0x5c=  0b (full=False)
  master_from_seed   rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=128b (full=False)
  derive_xprv_hard   rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=128b (full=False)
  derive_xprv_norm   rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=128b (full=False)
  derive_xpub        rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=128b (full=False)
  derive_xpub_tweak  rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=128b (full=False)
=== ZIG 0.17.1 Debug (64 KiB probe) ===
  control_noop       rc= 0 | inner_digest=  0b (full=False) | PRK^0x5c=  0b (full=False)
  master_from_seed   rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=256b (full=True)
  derive_xprv_hard   rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=256b (full=True)
  derive_xprv_norm   rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=256b (full=True)
  derive_xpub        rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=256b (full=True)
  derive_xpub_tweak  rc= 0 | inner_digest=256b (full=True)  | PRK^0x5c=256b (full=True)
```

### 3. Prior-work relation

- Distinct from `FND-321814` (AVR branch lowering) and from MuSig2/Schnorr by-value argument copy findings; specifically isolates `std.crypto.hash.sha2.Sha256.round`'s unwiped `[64]u32` stack message schedule inside `hash.hmacSha256` across all five BIP-32 C entrypoints.
