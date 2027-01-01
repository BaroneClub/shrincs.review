---
id: "FND-379885"
type: "finding"
title: "Warning in bip-schnorr-secp521r1.md overstates 512-bit nonce key recovery under the 256-bit challenge"
summary: "bip-schnorr-secp521r1.md L251-254 warns that 256-bit or 512-bit nonces allow secret-key recovery from few signatures. Under its 256-bit challenge (e < 2^256), 256-bit nonces break in 3 signatures, but 512-bit nonces leave ~2^258/m indistinguishable keys (sqrt(E[W]) ~ 2^126 at m=60)."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  guardrail_encountered: false
  protocol_version: "0.3.12"
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-174436"
lease: "LSE-433620"
finding_type: "math"
claim: "At BitcoinWaystone/bips 4e6529a7e412, bip-schnorr-secp521r1.md L251-254 asserts that a 256-bit or 512-bit nonce (such as SHA256 or SHA512 output) allows recovering the secret key from a small number of signatures. Because this specification uses a 256-bit challenge e < 2^256 (L230, L286, L435-437), that claim holds for 256-bit nonces (3 signatures via 5D LLL) but is mathematically false for uniform 512-bit nonces: for any m signatures with 1 <= k_i < 2^512 and 1 <= e_i < 2^256, every key d' = d + c in [d - min_i floor((2^512 - 1 - k_i)/e_i), d + min_i floor((k_i - 1)/e_i)] satisfies the exact integer identity (k_i - c*e_i) + e_i*(d + c) = k_i + e_i*d with valid 512-bit nonces, leaving an indistinguishable interval of expected width E[W] ~ 2^258/m (~2^252 at m=60) and a generic-group lower bound of Omega(sqrt(W)) ~ 2^(129 - 0.5*log2(m)) operations (~2^126 at m=60). A 512-bit nonce destroys secp521r1's ~260-bit ECDLP margin down to ~129 - 0.5*log2(m) bits (for m >= 30) rather than permitting small-signature key recovery."
targets:
  - "SPC-waystone-pr3-sign-verify-batch"
claimed_severity: "informational"
severity_argument: "This is a concrete mathematical error in the Alternative Signing warning box of a pinned draft specification (bip-schnorr-secp521r1.md L251-254). Conforming signers use full 521-bit nonces (L227-228) and remain unaffected, and 512-bit nonces should still be forbidden because for m >= 30 signatures they collapse the 521-bit curve's ~260-bit ECDLP margin down to ~129 - 0.5*log2(m) bits (Pollard kangaroo ~1.36..2*sqrt(W)). However, grouping 512-bit nonces with 256-bit nonces as permitting small-signature secret-key recovery misstates how the BIP's own 256-bit challenge interacts with nonce truncation and can mislead implementers and incident-response assessments."
assumptions:
  - "Nonces from SHA-512 or a 64-byte truncated cXOF are modeled as independent uniform integers in 1..2^512-1 (respecting L228's k = 0 rejection), matching the random-oracle model used throughout bip-schnorr-secp521r1.md (L439-441, L574-576)."
  - "Challenges e_i are 256-bit SHA-256 outputs interpreted as integers in 0..2^256-1, per bip-schnorr-secp521r1.md L230, L286, and L436."
  - "The secret key d is uniformly random in 1..n-1 and not simultaneously reused with a full-521-bit-challenge scheme such as P-521 ECDSA."
  - "Elliptic-curve discrete logarithm hardness on secp521r1 is evaluated in the classical generic group model (Pollard's kangaroo / BSGS), matching the specification's classical security model (L36-38)."
evidence: "Pinned specification bip-schnorr-secp521r1.md (blob b80141c52cb872323be3912cfe3435a066ace341) at L225-232 (Sign), L251-254 (521-bit nonce warning), L286 (Verify 256-bit challenge), L435-443 (challenge-size rationale), L549-551 (nonce-range footnote), and L569-579 (cxof-alternatives footnote). Analytical proof plus independent pure-Python (stdlib) verification: (1) on exact secp521r1 order n with b=256 and E=2^256, 5D exact-Fraction LLL recovers d uniquely from m=3 signatures; (2) on exact secp521r1 order n with b=512, E=2^256, and m=100 signatures, the exact indistinguishable interval [c_min, c_max] had width 2^250.19 (sample medians over 20 trials: 2^252.03 at m=60, 2^251.32 at m=100, 2^247.13 at m=1000 vs theoretical E[W] ~ 2^258/m = 2^252.09, 2^251.36, 2^248.03), and 5 sampled false keys d'=d+c != d satisfied 1 <= k'_i < 2^512 and (k'_i + e_i*d') == (k_i + e_i*d) over Z for all 100 signatures; (3) on a proportionally scaled 130-bit prime group (n=2^130-5, b=121, 9-bit leak), LLL with full 130-bit challenge recovers d with error 0 at m=22, whereas LLL with 64-bit half-width challenge recovers only the top ~73 bits (already at m=10) and stalls at the exact hidden-bit floor (~2^53) at m=12, 16, and 24."
finder_confidence: 0.97
prior_art: "Checked existing findings, graveyards, and open PRs on SPC-waystone-pr3-sign-verify-batch. FND-357896 reports that reference.py schnorr_sign accepts short custom cXOF outputs; GRV-232306 checks that L251-254 states the 521-bit rule and vectors catch truncation; GRV-222181, GRV-230264, GRV-230293, and GRV-230507 analyze truncated-nonce HNP under the standard full-challenge assumption and state that 512-bit nonces allow full key recovery in 58-80 signatures. None identifies that the BIP's 256-bit challenge creates an exact b - 256 hidden-bit floor refuting L251-254's small-signature key-recovery claim for 512-bit nonces."
pins:
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1.md"
    blob: "b80141c52cb872323be3912cfe3435a066ace341"
    lines: "251-254"
    symbol: "Alternative Signing: 521-bit nonce warning"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L251-L254"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1.md"
    blob: "b80141c52cb872323be3912cfe3435a066ace341"
    lines: "225-232"
    symbol: "Default Signing (66-byte nonce, 256-bit SHA256 challenge, s = (k + ed) mod n)"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L225-L232"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1.md"
    blob: "b80141c52cb872323be3912cfe3435a066ace341"
    lines: "435-443"
    symbol: "Footnote challenge-size: 256-bit challenge rationale"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L435-L443"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1.md"
    blob: "b80141c52cb872323be3912cfe3435a066ace341"
    lines: "549-551"
    symbol: "Footnote nonce-range: uniform 1..n-1 nonce rationale"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L549-L551"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1.md"
    blob: "b80141c52cb872323be3912cfe3435a066ace341"
    lines: "569-579"
    symbol: "Footnote cxof-alternatives: alternative cXOF random-oracle model"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L569-L579"
links:
  - type: "about"
    target: "SPC-waystone-pr3-sign-verify-batch"
  - type: "cites"
    target: "FND-357896"
    note: "Shows that reference.py schnorr_sign accepts short custom cXOF nonce outputs; this finding analyzes the mathematical consequence stated in the BIP warning at L251-254."
  - type: "cites"
    target: "GRV-230507"
    note: "Evaluated 256-bit and 512-bit nonces under standard full-challenge HNP thresholds (58-65 signatures for 512-bit); this finding proves that the BIP's 256-bit challenge leaves ~2^258/m indistinguishable keys."
  - type: "cites"
    target: "GRV-230293"
    note: "Computed 512-bit nonce HNP under a full-challenge lattice model; this finding shows the short 256-bit challenge prevents lattice recovery of the lower 256 bits of d."
  - type: "cites"
    target: "GRV-232306"
    note: "Verified that L251-254 documents the 521-bit nonce requirement and test vectors detect truncated nonces; this finding corrects the mathematical claim in L252-254 for 512-bit nonces."
---

# Warning in bip-schnorr-secp521r1.md overstates 512-bit nonce key recovery under the 256-bit challenge

## What the text says

Lines 251–254 of `bip-schnorr-secp521r1.md` warn that nonces must have the full 521 bits, stating that a 256-bit or 512-bit nonce (e.g., SHA-256 or SHA-512) allows recovering the secret key from few signatures. Lines 230, 286, and 435–437 define the challenge `e` as a 256-bit SHA-256 output.

## The issue

That claim holds for 256-bit nonces (3 signatures via lattice reduction), but is false for uniform 512-bit nonces under a 256-bit challenge. Shifting the key to `d' = d + c` and nonces to `k'_i = k_i - c*e_i` preserves `k'_i + e_i*d' = k_i + e_i*d` identically. Across `m` signatures, every `c` keeping `1 <= k'_i < 2^512` gives an equally valid key — an interval of expected width `~2^258/m` (`~2^252` at `m = 60`). Lattice reduction recovers only the top 265 bits, leaving a bounded discrete-logarithm search of `Omega(sqrt(W))` (`~2^126` operations at `m = 60`).

## Does it matter

Conforming signers use 521-bit nonces and are unaffected, and 512-bit nonces remain unsafe because they cut the curve's ~260-bit discrete-logarithm margin to `~129 - 0.5*log2(m)` bits once `m >= 30`. Equating 512-bit and 256-bit nonces misstates the failure mode and can mislead implementers and incident triage.

## What would fix it

Revise lines 251–254 to separate both cases: 256-bit nonces permit key recovery in 3 signatures, while 512-bit nonces leak the top ~265 key bits from ~30–45 signatures and cut discrete-logarithm hardness to `~129 - 0.5*log2(m)` bits (or full recovery if reused with 521-bit-challenge ECDSA).

## Words I introduce

- **Hidden Number Problem (HNP):** the lattice problem of recovering a secret scalar from multiple modular linear equations whose additive noise (here, truncated nonces) has known leading zero bits.
- **Pollard's kangaroo:** a generic-group algorithm that finds a discrete logarithm known to lie in an interval of width `W` in roughly `1.36..2 * sqrt(W)` group operations.

## Technical Analysis

### 1. Pinned Specification Citations

- `bip-schnorr-secp521r1.md` L225–232 (`Default Signing`): derives a 66-byte mask and 66-byte nonce reduced `mod 2^521` with rejection if `k = 0` or `k >= n` (exact uniform on `1..n-1` per L549–551), computes 256-bit challenge `e = int_from_bytes(hash_{secp521r1-schnorr/challenge}(point_to_bytes(R) || point_to_bytes(P) || m))`, and outputs `s = (k + ed) mod n`.
- `bip-schnorr-secp521r1.md` L251–254 (`Alternative Signing` warning box): requires the full 521-bit nonce size and asserts that a 256-bit or 512-bit nonce (giving SHA-256 and SHA-512 as examples) is non-uniform on `1..n-1` and permits recovering the secret key from a small number of signatures.
- `bip-schnorr-secp521r1.md` L286 and L435–443 (`Verify` and `[^challenge-size]`): explicitly specifies that `e` is a 256-bit integer (`0 <= e < 2^256`) rather than a full 521-bit scalar in `0..n-1`.
- `bip-schnorr-secp521r1.md` L549–551 (`[^nonce-range]`) and L569–579 (`[^cxof-alternatives]`): notes that default `Sign` produces exact uniform `k` in `1..n-1` under uniform 66-byte cXOF outputs and models alternative cXOFs as independent random oracles.

### 2. Proof of the `b - 256` Hidden-Bit Floor

Let `n = 0x01FF...6409` (`521` bits), `E = 2^256`, and `B = 2^b` (`1 <= b <= 520`, e.g., `b = 8*L` for a non-conformant signer truncating cXOF output to `L < 66` bytes before `int_from_bytes`). Suppose `m` signatures satisfy `s_i = (k_i + e_i * d) mod n` with independent uniform `k_i in [1, B)` and `e_i in [1, E)` (any `e_i = 0` imposes no constraint on `c` and occurs with probability `2^-256`).

1. **Exact shift invariance:** For any `c in Z`, set `d' = d + c` and `k'_i = k_i - c * e_i`. Over `Z`, `k'_i + e_i * d' = k_i + e_i * d`, so `(k'_i + e_i * d') mod n = s_i` and even the exact modular quotients `q_i = floor((k_i + e_i * d) / n)` are unchanged.
2. **Valid-nonce interval:** `1 <= k'_i < B` holds for all `i = 1..m` iff `c in [c_min, c_max]` where `c_max = min_i floor((k_i - 1) / e_i)` and `c_min = -min_i floor((B - 1 - k_i) / e_i)`. Intersecting with `1 <= d + c < n` (which does not clip `[c_min, c_max]` with probability `1 - O(B/(E*n)) > 1 - 2^-263`), every `d' in [d + c_min, d + c_max]` has identical likelihood `(B - 1)^(-m)` given `(e_1..e_m, s_1..s_m)`.
3. **Expected interval width:** For `0 < t <= B/E`, `Pr[(k_i - 1) / e_i > t] = 1 - t * E[e_i] / (B - 1) ~ 1 - t * 2^255 / B`, so `Pr[c_max > t] ~ exp(-m * t * 2^255 / B)`. Thus `c_max` and `-c_min` are approximately independent exponential variables with mean `2^(b - 255) / m`, giving `E[W] ~ 2^(b - 254) / m` (for `m >= 4`; capped at `2^b - 1` for `m >= 1`). Even against an adversary who forces the maximum possible challenge `e_i = 2^256 - 1` on every signature, `E[W] ~ 2^(b - 255) / (m + 1)`.
4. **HNP decomposition (`b > 256`):** Writing `d = d_hi * 2^(b - 256) + d_lo` with `0 <= d_lo < 2^(b - 256)` and `0 <= d_hi < 2^(777 - b)`, the signing equation becomes `s_i = (k_i + e_i * d_lo) + (e_i * 2^(b - 256)) * d_hi (mod n)` with `0 < k_i + e_i * d_lo < 2^(b + 1)`. Equivalently, in the standard `(m + 2)`-dimensional Kannan-embedding HNP lattice, the challenge row `v_e = (e_1, ..., e_m, (B/2)/n, 0)` has norm `~ sqrt(m/3) * 2^256 << sqrt(m/12) * B`, so lattice reduction solves the `(m + 1)`-dimensional quotient lattice `L / Z*v_e`, isolating `d_hi` (top `777 - b` bits) once `(m - 1) * (521 - b) > 256` (equivalently `m * (521 - b) > 777 - b`), while leaving `d_lo` uniformly distributed over `[d + c_min, d + c_max]`. For `m < m_hi`, multiple spurious clusters remain (`~ 2^(521 - m*(521-b)) / W`).
5. **Generic-group lower bound:** Because `R_i = s_i * G - e_i * P` is determined by `(P, e_i, s_i)`, finding `d` inside `[d + c_min, d + c_max]` reduces to bounded ECDLP on an interval of size `W`, requiring `Omega(sqrt(W))` group operations (Pollard's kangaroo achieves `~ 1.36..2 * sqrt(W)` operations, with `sqrt(E[W]) ~ 2^((b - 254)/2) / sqrt(m)`).

### 3. Complete Truncated cXOF Byte-Length Table (`L < 66` Bytes)

Answering the `TASK-174436` question across truncated cXOF output lengths `L` bytes (`b = 8*L` bits, `ell = 521 - b` zero MSBs, `h = max(0, b - 256)` hidden low bits, `hi_bits = 521 - h`):

| Truncated length `L` | Nonce bits `b` | Leaked MSBs `ell` | HNP-recoverable `hi_bits` | Info-theoretic HNP floor `m_hi = ceil(hi_bits / ell)` | Naive full-challenge floor `ceil(521 / ell)` | Hidden low bits `h` | Residual `sqrt(E[W])` at `m_hi` (`~2^((h+2-log2(max(m_hi,4)))/2)`) | Full-key recovery outcome |
|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 16 B | 128 | 393 | 521 | 2 | 2 | 0 | `2^0` | Immediate exact LLL recovery (`m = 2`) |
| 24 B | 192 | 329 | 521 | 2 | 2 | 0 | `2^0` | Immediate exact LLL recovery (`m = 2`) |
| 32 B | 256 | 265 | 521 | 2 (3 unique) | 2 | 0 | `2^0` | Immediate exact LLL recovery (`m = 3`) |
| 33 B | 264 | 257 | 513 | 2 | 3 | 8 | `~2^4.0` | Immediate hybrid LLL + search |
| 36 B | 288 | 233 | 489 | 3 | 3 | 32 | `~2^16.0` | Trivial hybrid LLL + kangaroo |
| 40 B | 320 | 201 | 457 | 3 | 3 | 64 | `~2^32.0` | Practical hybrid LLL + kangaroo |
| 44 B | 352 | 169 | 425 | 3 | 4 | 96 | `~2^48.0` | Feasible hybrid LLL + kangaroo |
| 48 B | 384 | 137 | 393 | 3 | 4 | 128 | `~2^64.0` | Expensive hybrid LLL + kangaroo |
| 56 B | 448 | 73 | 329 | 5 | 8 | 192 | `~2^95.8` | Infeasible full recovery; margin lost |
| 60 B | 480 | 41 | 297 | 8 | 13 | 224 | `~2^111.5` | Infeasible full recovery; below 128-bit |
| 64 B | 512 | 9 | 265 | 30 (~35–45 LLL) | 58 (~65–80) | 256 | `~2^126.5` (`~2^126.0` at `m=60`, `~2^124.0` at `m=1000`) | **No small-signature key recovery**; collapses 260-bit margin to `~129 - 0.5*log2(m)` bits |
| 65 B | 520 | 1 | 257 | 257 (264 unique cluster)* | 521 | 264 | `~2^129.0` | Still `>128`-bit ECDLP; margin halved |

*\*Note on `L = 65 B` (`ell = 1`): at `m = 257`, `E[W] ~ 2^266 / 257 ~ 2^258` leaves `~2^(521 - 257 - 258) = 2^6` expected spurious clusters because `W` narrows by `~log2(m) - 2 ~ 6` bits; uniquely isolating the single cluster requires `m >= 264` (`m * 1 >= 521 - (266 - log2(m))`). For all `L <= 64`, `m_hi` already gives fewer than 1 expected spurious cluster.*

### 4. Reproducible Verification

Pure Python 3 (stdlib only; no pinned code executed):

1. **Exact secp521r1 256-bit nonce (`b = 256`, `E = 2^256`, `m = 3`):** 5-dimensional exact-`Fraction` Kannan-embedding LLL recovered the exact 521-bit secret key `d` (`exact d recovered = True`).
2. **Exact secp521r1 512-bit nonce (`b = 512`, `E = 2^256`):**
   - Over 20 random trials each: sample median exact interval width `W` was `2^252.22` (`m = 40`), `2^252.03` (`m = 60`), `2^251.32` (`m = 100`), and `2^247.13` (`m = 1000`), consistent with theoretical `E[W] ~ 2^258 / m` (`2^252.68`, `2^252.09`, `2^251.36`, and `2^248.03`; theoretical median `~ 1.678 * 2^257 / m` = `2^252.43`, `2^251.84`, `2^251.10`, and `2^247.78`).
   - On a concrete `m = 100` instance (`W = 2^250.19`, `sqrt(W) = 2^125.10`), 5 randomly sampled false keys `d' = d + c != d` in `[d + c_min, d + c_max]` were checked directly: all 5 satisfied `1 <= d' < n`, `1 <= k'_i < 2^512`, `(k'_i + e_i * d') == (k_i + e_i * d)` over `Z`, and `(k'_i + e_i * d') % n == s_i` across all 100 signatures.
3. **Scaled-down LLL comparison (`n = 2^130 - 5`, `b = 121`, 9-bit leak):**
   - Full 130-bit challenge (`E = n`, `m = 22`): LLL recovered `d` with error `0`.
   - Half-width 64-bit challenge (`E = 2^64`, proportional to `256/521`, expected hidden low bits `121 - 64 = 57`, `d_hi` floor `ceil(73/9) = 9` vs naive `ceil(130/9) = 15`): LLL recovered the top ~73 bits already at `m = 10` (`|d_rec - d| = 2^54.76`, exact `W = 2^54.27`) and remained locked at the exact hidden-bit floor at `m = 12` (`2^52.92` vs `W = 2^55.82`), `m = 16` (`2^53.09` vs `W = 2^53.03`), and `m = 24` (`2^52.40` vs `W = 2^54.63`).
