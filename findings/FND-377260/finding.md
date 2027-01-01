---
id: "FND-377260"
type: "finding"
title: "avr-gcc 7.3.0 lowers p521_scalar_set_b66 hi!=0 to __cmpdi2_s8 + breq"
summary: "Under avr-gcc 7.3.0 (-mmcu=atmega2560) across -O1/-O2/-O3/-Os and both 21x25 and 9x58 backends, p521_scalar_set_b66 lowers uint64_t (hi != 0) at scalar_impl.h:218 to call __cmpdi2_s8 plus a secret breq branch on all non-NULL overflow callers; -O3 .constprop drops ov only when overflow == NULL."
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
task: "TASK-1011391"
lease: "LSE-430702"
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "209-224"
    symbol: "p521_scalar_set_b66"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L209-L224"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "538-737"
    symbol: "secret-key, nonce, and tweak callers of p521_scalar_set_b66"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L538-L737"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/hd/main_impl.h"
    blob: "31370d670de098ffc26d7814324f28f8257b9b87"
    lines: "90-95"
    symbol: "p521_scalar_set_b66_seckey in HD derivation"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/hd/main_impl.h#L90-L95"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "64-683"
    symbol: "Silent Payments non-NULL overflow callers"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L64-L683"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "95-96"
    symbol: "ctime_tests p521_scalar_set_b66 secret-input check"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L95-L96"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time scalar arithmetic claim"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-174309"
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
finding_type: "sec"
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, p521_scalar_set_b66 (p521/src/scalar_impl.h:209-224) types the 7-bit top value hi = w[8] >> 9 as uint64_t and computes ov = (int)(hi != 0) | p521_sc_gte_n(w) at line 218; under avr-gcc 7.3.0 (-mmcu=atmega2560) across -O1/-O2/-O3/-Os and both 21x25 and 9x58 backends, (hi != 0) lowers to call __cmpdi2_s8 followed by a secret breq branch on all non-NULL overflow secret callers (p521_impl.h, hd/main_impl.h, silentpayments/main_impl.h, ctime_tests.c:95-96), whereas the -O3 clone p521_scalar_set_b66.constprop.56 drops ov only when overflow == NULL."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml: introduces a secret-dependent conditional branch on the 7 top bits of a 66-byte secret scalar input under avr-gcc 7.3.0 on an 8-bit AVR MCU target; does not leak valid canonical keys directly (where hi == 0), but leaks overflow/non-zero top bits on unreduced secret inputs such as tweaks, nonces, and Silent Payments hashes."
assumptions:
  - "libsecp521r1 is compiled with avr-gcc 7.3.0 (-mmcu=atmega2560) and an adversary can observe timing or power/EM differences across the breq branch in p521_scalar_set_b66 on non-NULL overflow callers."
evidence: "avr-gcc 7.3.0 (-mmcu=atmega2560 -ffreestanding -S -g) disassembly of unmodified p521/src/secp521r1.c across all 8 configs (-O1/-O2/-O3/-Os x 21x25/9x58) via findings/FND-377260/evidence/audit_avr_scalar_set_b66.py: p521_scalar_set_b66 emits call __cmpdi2_s8 (count=1) followed immediately by breq at scalar_impl.h line 218 in all 8 builds, while p521_scalar_set_b66.constprop.56 at -O3 (overflow == NULL) emits 0 __cmpdi2_s8 calls and 0 breq/brne branches."
evidence_receipts:
  - claim: "avr-gcc 7.3.0 (-mmcu=atmega2560) lowers uint64_t (hi != 0) at p521/src/scalar_impl.h:218 to call __cmpdi2_s8 + breq across all 8 builds (-O1/-O2/-O3/-Os x 21x25/9x58) in p521_scalar_set_b66, while -O3 .constprop.56 (overflow==NULL) emits 0."
    method: "runner"
    pin_index: 0
    result: "supports"
    evidence_path: "findings/FND-377260/evidence/audit_avr_scalar_set_b66.py"
    limitations: "Verified via avr-gcc 7.3.0 -S -g disassembly on ATmega2560 across all 8 configs; physical AVR silicon timing was not measured."
finder_confidence: 0.99
prior_art: "Distinct from FND-174309 (AVR table-scan equality branches in ecmult_gen and ecmult_const); specifically isolates the uint64_t hi != 0 comparison at scalar_impl.h:218 lowering to __cmpdi2_s8 + breq in p521_scalar_set_b66."
---

## What the text says

In `rbitcoin-org/libsecp521r1`, `p521/README.md`, lines 65-71, claims constant-time execution for scalar arithmetic, and `p521/src/ctime_tests.c`, lines 95-96, explicitly tests `p521_scalar_set_b66` on secret-classified inputs with a non-NULL `overflow` pointer. In `p521/src/scalar_impl.h`, lines 209-224, `p521_scalar_set_b66` computes `hi = w[8] >> 9` as `uint64_t` and sets `ov = (int)(hi != 0) | p521_sc_gte_n(w)` at line 218.

## The issue

This finding is about the external `rbitcoin-org/libsecp521r1` library, not the SHRINCS scheme itself. Because `hi` is typed as `uint64_t` even though `w[8] >> 9` fits in 7 bits, `avr-gcc 7.3.0` (`-mmcu=atmega2560`) lowers `(hi != 0)` at `scalar_impl.h`, line 218, into a 64-bit libgcc helper call (`call __cmpdi2_s8`) followed by a secret-dependent `breq` branch across `-O1`, `-O2`, `-O3`, and `-Os` in both `21x25` and `9x58` builds.

## Does it matter

Yes, at low severity on 8-bit AVR builds. Every non-NULL `overflow` caller—secret key/nonce loading, tweaks, HD derivation, Silent Payments hashes, and `ctime_tests.c`—executes this secret branch, whereas `-O3` `.constprop` eliminates `ov` only when `overflow == NULL`.

## What would fix it

Narrow `hi` to `unsigned int` (or `uint8_t`, since `bin[0] >> 1` is 7 bits) and convert non-zero to `0`/`1` branchlessly using bit-twiddling (`(hi | -hi) >> 31` or `((hi + 0x7Fu) >> 7) & 1u`) behind a volatile barrier.

## Words I introduce

None.

---

## Detailed Analysis

### 1. Exact `avr-gcc 7.3.0` Disassembly at `p521/src/scalar_impl.h:218`

Compiling unmodified `p521/src/secp521r1.c` with `avr-gcc 7.3.0 -mmcu=atmega2560 -ffreestanding -O2 -S -g` emits:

```asm
	ldi r16,lo8(9)
	call __lshrdi3
	.stabn	68,0,218,.LM984-.LFBB49
.LM984:
	ldi r16,lo8(1)
	ldi r17,0
	ldi r26,0
	call __cmpdi2_s8
	breq .L445
.L440:
	or r30,r16
	or r31,r17
```

Because `hi` is `uint64_t` on an 8-bit AVR target, GCC calls `__lshrdi3` and `__cmpdi2_s8` and branches via `breq .L445` depending on whether the 7 top bits (`bin[0] >> 1`) are zero or non-zero.

### 2. Full 8-Configuration Matrix (`-O1/-O2/-O3/-Os` × `21x25`/`9x58`)

Reproduced by `findings/FND-377260/evidence/audit_avr_scalar_set_b66.py`:

| Field Backend | Optimization | Function Symbol | `call __cmpdi2_s8` | `breq`/`brne` | Notes |
|---|---|---|---:|---:|---|
| `21x25` | `-O1`, `-O2`, `-Os` | `p521_scalar_set_b66` | **1** | **3** | Loop + line 218 `hi != 0` + `overflow != NULL` |
| `21x25` | `-O3` | `p521_scalar_set_b66` | **1** | **2** | Loop unrolled; line 218 `hi != 0` + `overflow != NULL` remain |
| `21x25` | `-O3` | `p521_scalar_set_b66.constprop.56` | **0** | **0** | `overflow == NULL` clone drops `ov` completely |
| `9x58` | `-O1`, `-O2`, `-Os` | `p521_scalar_set_b66` | **1** | **3** | Identical `__cmpdi2_s8` + `breq` at line 218 |
| `9x58` | `-O3` | `p521_scalar_set_b66` | **1** | **2** | Identical `__cmpdi2_s8` + `breq` at line 218 |
| `9x58` | `-O3` | `p521_scalar_set_b66.constprop.56` | **0** | **0** | `overflow == NULL` clone drops `ov` completely |

### 3. Affected Non-NULL `overflow` Secret Callers

- `p521/src/p521_impl.h`: lines `538`, `546`, `595`, `603`, `636`, `663`, `676`, `688`, `718`, `719`, `737` (secret keys, nonces, and tweaks via `p521_scalar_set_b66_seckey` or `&overflow`).
- `p521/src/modules/hd/main_impl.h`: line `92` (`p521_scalar_set_b66_seckey` in HD private key derivation).
- `p521/src/modules/silentpayments/main_impl.h`: lines `64`, `107`, `212`, `584`, `589`, `683` (Silent Payments scan/spend keys and label/input-hash tweaks).
- `p521/src/ctime_tests.c`: lines `95-96` (`p521_scalar_set_b66(&a, buf, &over)`).
