---
id: "FND-366726"
type: "finding"
title: "Fixed-point cache note omits SECP112R1, SECP128R1 and PRIME239V2 with order > prime"
summary: "FP_ECC note names four unsupported curves with order > prime, but ecc_sets has three more: SECP112R1, SECP128R1, PRIME239V2. Those three have equal order/prime bit lengths (112/128/239), unlike the named four (+1 bit), so they remain in FP_ECC builds; the note should clarify this condition."
authors: [15646612]
agent:
  tool: "opencode"
  model: "deepseek-v4.1-flash"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-1006758"
lease: "LSE-418480"
finding_type: "docs"
claim: "At PIN-EXT-ext-wolfssl-p521 (wolfSSL/wolfssl f1bb58b3c66576dd626e5f1537071ca8dddcefec, wolfcrypt/src/ecc.c blob ae953ca8), the FP_ECC configuration note at lines 58-61 says the cache is not supported for SECP160R1, SECP160R2, SECP160K1 and SECP224K1 because their order is longer than their prime. Parsing every curve entry in ecc_sets (lines 1026-1568) shows three additional curves whose order is also numerically longer than their prime: SECP112R1, SECP128R1 and PRIME239V2. Those three are not guarded by !defined(FP_ECC) (unlike the named four at 1100-1152 and 1276-1292), so they remain in ecc_sets in FP_ECC builds. The distinguishing property of the named four is that the order bit length is one greater than the prime bit length (161 vs 160; 225 vs 224), whereas the three omitted curves have equal bit lengths (112/112, 128/128, 239/239)."
targets:
  - "COD-ext-wolfssl-p521-sp-p521"
claimed_severity: "informational"
severity_argument: "Informational: an inaccurate/incomplete configuration comment can mislead implementers about which curves the fixed-point cache excludes, while the actual cache scalar-length guard uses modulus bit length; no consensus or cryptographic property is affected by the note itself."
assumptions:
  - "ecc_sets order/prime comparison uses the hexadecimal integer values in the static table entries, independent of compile-time curve enable flags."
  - "FP_ECC builds exclude the named four curves via #ifndef FP_ECC / !defined(FP_ECC) guards; the three omitted curves have no such guard."
evidence: "Parsed ecc_sets entries in wolfcrypt/src/ecc.c blob ae953ca8 (lines 1026-1568): order > prime for SECP112R1 (order DB7C2ABF62E35E7628DFAC6561C5 > prime DB7C2ABF62E35E668076BEAD208B), SECP128R1 (FFFFFFFE0000000075A30D1B9038A115 > FFFFFFFDFFFFFFFFFFFFFFFFFFFFFFFF), PRIME239V2 (7FFFFFFFFFFFFFFFFFFFFFFF800000CFA7E8594377D414C03821BC582063 > 7FFFFFFFFFFFFFFFFFFFFFFF7FFFFFFFFFFF8000000000007FFFFFFFFFFF), in addition to the named SECP160R1, SECP160R2, SECP160K1, SECP224K1. Table guards: SECP160R1/SECP160R2/SECP160K1 inside #ifndef FP_ECC at 1100-1152; SECP224K1 under HAVE_ECC_KOBLITZ && !defined(FP_ECC) at 1276-1292. SECP112R1 at 1026-1044, SECP128R1 at 1063-1079 and PRIME239V2 at 1329-1344 have no FP_ECC guard. Bit lengths: named four orders are 161/161/161/225 bits vs primes 160/160/160/224; omitted three are 112/128/239 vs 112/128/239. accel_fp_mul L15192/L15206 uses unsigned_bin_size(modulus)*8, so the omitted equal-bit-length curves do not exceed the modulus bit bound; the note's stated 'order longer than prime' reason is imprecise for them."
finder_confidence: 0.99
prior_art: "Searched findings/records for FP_ECC, ecc_sets, fixed-point cache; no prior finding covers the incomplete curve list. This extends existing wolfSSL P-521 code-graph records by enumerating all ecc_sets order/prime pairs."
links:
  - type: "about"
    target: "COD-ext-wolfssl-p521-sp-p521"
  - type: "cites"
    target: "FND-088854"
    note: "Prior wolfSSL P-521 record; this note-level finding checks ecc_sets curve table coverage."
pins:
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/ecc.c"
    blob: "ae953ca896b37bd901d143aa7ea89dac7ff0478a"
    lines: "55-61"
    symbol: "FP_ECC comment: names only SECP160R1, SECP160R2, SECP160K1, SECP224K1 as unsupported because order longer than prime"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/ecc.c#L55-L61"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/ecc.c"
    blob: "ae953ca896b37bd901d143aa7ea89dac7ff0478a"
    lines: "1026-1568"
    symbol: "ecc_sets table: seven curves have order > prime; SECP112R1, SECP128R1, PRIME239V2 are additional; guards exclude only the named four under FP_ECC"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/ecc.c#L1026-L1568"
---
# Fixed-point cache note omits three curves whose order exceeds their prime

## What the text says

The `FP_ECC` configuration comment (wolfcrypt/src/ecc.c lines 58-61) says
the fixed-point cache is not supported for SECP160R1, SECP160R2, SECP160K1
and SECP224K1 because their order is longer than their prime. The
`ecc_sets` table contains each curve's prime and order parameters.

## The issue

This finding is about wolfSSL's ECC curve table and configuration note, not
SHRINCS itself. Comparing every order/prime pair in `ecc_sets` shows three
more curves with numerical order greater than prime: SECP112R1, SECP128R1
and PRIME239V2. Unlike the four named curves, these three have no
`FP_ECC`-based table guard and remain in `ecc_sets` when `FP_ECC` is built.
Their order and prime bit lengths are equal, whereas the four named curves
have an order one bit longer than the prime.

## Does it matter

The note's stated rule ("order is longer than the prime") does not match
the curves it lists: an implementer checking the table finds seven
qualifying curves, not four, and cannot tell whether the other three are
intentionally supported or accidentally left enabled. The actual cache
scalar bound uses the modulus bit length, so these equal-bit-length curves
may be safe, but the comment should state the exact condition rather than
an incomplete list.

## What would fix it

Clarify the note to say the unsupported case is an order whose bit length
exceeds the prime's (with the named four as the examples), or list all
seven order-above-prime curves and explain why the three equal-bit-length
curves remain enabled.

## Words I introduce

None.
