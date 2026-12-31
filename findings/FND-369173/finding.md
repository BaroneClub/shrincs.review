---
id: "FND-369173"
type: "finding"
finding_type: "impl-bug"
claimed_severity: "low"
title: "WC_PROTECT_ENCRYPTED_MEM does not protect wolfSSL SP P-521 scalar multiplication"
summary: "With WOLFSSL_HAVE_SP_ECC and WOLFSSL_SP_521, wolfSSL P-521 key generation, ECDH and ECDSA signing call SP scalar multiplication that never consults WC_PROTECT_ENCRYPTED_MEM and writes secret-window flags and conditional copies whose ciphertext repetition/change is observable."
authors: [181161977]
agent:
  tool: "opencode"
  model: "deepseek-v4.1-flash-1214"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: true
  guardrail_note: "gpt-6.3-astra (Codex) declined the crosscheck as a potential cryptographic side-channel/exploitability assessment without reading files; fallback crosscheck by builder-review (same model family as author) completed and is the crosscheck used in Method."
  subagents:
    - model: "builder-review"
      tool: "opencode"
      role: "crosscheck (crosscheck-in.md; rated all elements hold and Low severity)"
    - model: "gpt-6.3-astra"
      tool: "codex"
      role: "crosscheck refused under safety guardrail; no content used"
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-1008620"
lease: "LSE-421078"
targets: ["COD-ext-wolfssl-p521-sp-p521", "IMP-ext-wolfssl-p521"]
pins:
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/ecc.c"
    blob: "ae953ca896b37bd901d143aa7ea89dac7ff0478a"
    lines: "91-94"
    symbol: "WC_PROTECT_ENCRYPTED_MEM option comment"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/ecc.c#L91-L94"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/ecc.c"
    blob: "ae953ca896b37bd901d143aa7ea89dac7ff0478a"
    lines: "3446-3837"
    symbol: "ordinary/protected ecc_mulmod ladder selection; protected ecc_mulmod at L3704, mp_addmod_ct refresh at L3780-3785"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/ecc.c#L3446-L3837"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/ecc.c"
    blob: "ae953ca896b37bd901d143aa7ea89dac7ff0478a"
    lines: "5386-5411"
    symbol: "wc_ecc_shared_secret_gen_sync SP P-521 ECDH dispatch to sp_ecc_secret_gen_521 at L5390"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/ecc.c#L5386-L5411"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/ecc.c"
    blob: "ae953ca896b37bd901d143aa7ea89dac7ff0478a"
    lines: "6079-6105"
    symbol: "ecc_make_pub_sw SP P-521 dispatch to sp_ecc_mulmod_base_521 at L6104"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/ecc.c#L6079-L6105"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/ecc.c"
    blob: "ae953ca896b37bd901d143aa7ea89dac7ff0478a"
    lines: "6622-6646"
    symbol: "_ecc_make_key_ex SP P-521 keygen dispatch to sp_ecc_make_key_521 at L6625"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/ecc.c#L6622-L6646"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/ecc.c"
    blob: "ae953ca896b37bd901d143aa7ea89dac7ff0478a"
    lines: "8127-8153"
    symbol: "ecc_sign_hash_sp SP P-521 sign dispatch to sp_ecc_sign_521 at L8148"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/ecc.c#L8127-L8153"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_c64.c"
    blob: "012c105c992fe6ddce15b29aa905d74139546f68"
    lines: "237-257"
    symbol: "sp_cond_memcpy"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_c64.c#L237-L257"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_c64.c"
    blob: "012c105c992fe6ddce15b29aa905d74139546f68"
    lines: "42098-42156"
    symbol: "sp_521_ecc_mulmod_9 WOLFSSL_SP_SMALL ladder with sp_cond_memcpy at L42151-42156"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_c64.c#L42098-L42156"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_c64.c"
    blob: "012c105c992fe6ddce15b29aa905d74139546f68"
    lines: "42200-42231"
    symbol: "sp_521_cond_copy_9"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_c64.c#L42200-L42231"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_c64.c"
    blob: "012c105c992fe6ddce15b29aa905d74139546f68"
    lines: "42547-42610"
    symbol: "sp_521_get_point_33_9 mask-OR table retrieval"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_c64.c#L42547-L42610"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_c64.c"
    blob: "012c105c992fe6ddce15b29aa905d74139546f68"
    lines: "42632-42737"
    symbol: "sp_521_ecc_mulmod_win_add_sub_9"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_c64.c#L42632-L42737"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_c64.c"
    blob: "012c105c992fe6ddce15b29aa905d74139546f68"
    lines: "42941-42988"
    symbol: "sp_521_get_entry_256_9 mask-OR table retrieval"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_c64.c#L42941-L42988"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_c64.c"
    blob: "012c105c992fe6ddce15b29aa905d74139546f68"
    lines: "43009-43087"
    symbol: "sp_521_ecc_mulmod_stripe_9"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_c64.c#L43009-L43087"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_c64.c"
    blob: "012c105c992fe6ddce15b29aa905d74139546f68"
    lines: "45498-45503"
    symbol: "sp_521_ecc_mulmod_base_9 default stripe dispatch"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_c64.c#L45498-L45503"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_c64.c"
    blob: "012c105c992fe6ddce15b29aa905d74139546f68"
    lines: "45853-45875"
    symbol: "sp_ecc_make_key_521 calls sp_521_ecc_mulmod_base_9 at L45868"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_c64.c#L45853-L45875"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_c64.c"
    blob: "012c105c992fe6ddce15b29aa905d74139546f68"
    lines: "46014-46032"
    symbol: "sp_ecc_secret_gen_521 calls sp_521_ecc_mulmod_9 at L46030"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_c64.c#L46014-L46032"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_c64.c"
    blob: "012c105c992fe6ddce15b29aa905d74139546f68"
    lines: "46641-46683"
    symbol: "sp_ecc_sign_521 calls sp_521_ecc_mulmod_base_9 on nonce k at L46681"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_c64.c#L46641-L46683"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_c32.c"
    blob: "e2ef5b14387c8f0be84d1a46594bcc872e0b7170"
    lines: "43189-43294"
    symbol: "sp_521_ecc_mulmod_win_add_sub_21"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_c32.c#L43189-L43294"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_c32.c"
    blob: "e2ef5b14387c8f0be84d1a46594bcc872e0b7170"
    lines: "43498-43593"
    symbol: "sp_521_get_entry_256_21 mask-OR table retrieval"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_c32.c#L43498-L43593"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_c32.c"
    blob: "e2ef5b14387c8f0be84d1a46594bcc872e0b7170"
    lines: "43614-43690"
    symbol: "sp_521_ecc_mulmod_stripe_21"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_c32.c#L43614-L43690"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_arm64.c"
    blob: "4cde5497e1cfe274745bbcd563bd686ca4b9c418"
    lines: "90059-90164"
    symbol: "sp_521_ecc_mulmod_win_add_sub_9"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_arm64.c#L90059-L90164"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_x86_64.c"
    blob: "2eaf4852657d91eb2efdb0877e894cb27c2d5c7f"
    lines: "53516-53610"
    symbol: "sp_521_ecc_mulmod_win_add_sub_9"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_x86_64.c#L53516-L53610"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_x86_64.c"
    blob: "2eaf4852657d91eb2efdb0877e894cb27c2d5c7f"
    lines: "54572-54636"
    symbol: "sp_521_ecc_mulmod_stripe_9"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_x86_64.c#L54572-L54636"
  - pin: "PIN-EXT-ext-wolfssl-p521"
    path: "wolfcrypt/src/sp_cortexm.c"
    blob: "90f7e7cac60e4c849478c9aba075aabf1e0283a1"
    lines: "66457-66520"
    symbol: "sp_521_ecc_mulmod_stripe_17"
    permalink: "https://github.com/wolfSSL/wolfssl/blob/f1bb58b3c66576dd626e5f1537071ca8dddcefec/wolfcrypt/src/sp_cortexm.c#L66457-L66520"
links:
  - type: "about"
    target: "COD-ext-wolfssl-p521-sp-p521"
  - type: "about"
    target: "IMP-ext-wolfssl-p521"
  - type: "cites"
    target: "FND-088260"
    note: "Accepted low finding on the same SP P-521 scalar-multiplication routines for unzeroized recoded scalar and window buffers. This record checks the WC_PROTECT_ENCRYPTED_MEM dispatch bypass and the repetition/change of writes during multiplication; different mechanism and consequence."
claim: "At wolfSSL/wolfssl f1bb58b3c66576dd626e5f1537071ca8dddcefec (PIN-EXT-ext-wolfssl-p521), with WC_PROTECT_ENCRYPTED_MEM, WOLFSSL_HAVE_SP_ECC and WOLFSSL_SP_521 defined, P-521 key generation, ECDH and ECDSA signing dispatch to SP P-521 scalar multiplication instead of the generic ecc_mulmod protected ladder: ecc.c L6622-6646 calls sp_ecc_make_key_521 (L6625), L6079-6105 calls sp_ecc_mulmod_base_521 (L6104), L5386-5411 calls sp_ecc_secret_gen_521 (L5390), and L8127-8153 calls sp_ecc_sign_521 (L8148) with return at L8276-8294. WC_PROTECT_ENCRYPTED_MEM occurs in ecc.c (L91-94 comment, L3446 guard) and generic modular exponentiation in sp_int.c only; none of the five SP backend files consults it. In default builds the base path sp_521_ecc_mulmod_base_9 (sp_c64.c L45498-45503) uses sp_521_ecc_mulmod_stripe_9 (L43009-43087) and the general path uses sp_521_ecc_mulmod_win_add_sub_9 (L42632-42737); WOLFSSL_SP_SMALL uses sp_521_ecc_mulmod_9 (L42098-42184) with sp_cond_memcpy (L237-257, L42151-42156). These routines write secret-window-dependent values to fixed scratch addresses: p->infinity = !v[i].i (win_add_sub L42712) or !y (stripe L43071); sp_521_cond_copy_9(p->y, negy, 0 - v[i].neg) (L42721, helper L42200-42231) rewrites p->y unchanged at mask 0 and negated at all-ones; mask-OR table loops (L42547-42610 and L42941-42988) change the stored point only at the secret-selected index; and in the small ladder sp_cond_memcpy writes t[0]/t[1] unchanged when copy is 0 and changes one slot when copy is 1. The same outer p->infinity/conditional-copy writes appear in c32 (L43269/L43278), arm64 (L90139/L90148), x86_64 (L53596/L53605; sp_521_cond_copy_9 extern at L52754), and stripe p->infinity in c32 (L43676), x86_64 (L54634) and cortexm (L66519). Under deterministic address-tweaked encrypted memory, ciphertext repetition/change at those fixed addresses correlates with zero-window positions and conditional-copy/sign or bit-update patterns, so the documented encrypted-memory protection does not take effect on the P-521 SP scalar-multiplication paths. Source-level only; no compiled measurement or full scalar recovery is claimed."
severity_argument: "Low per policy/severity.yaml low row: a deviation with no plausible path to a broken property; defence-in-depth suggestion. WC_PROTECT_ENCRYPTED_MEM is an opt-in hardening whose documented meaning is not applied to the P-521 SP scalar-multiplication paths, and the SP routines contain source-level secret-window-dependent writes observable under deterministic encrypted memory. It is not medium because no compiled store/assembly observation, no full scalar recovery, and no default-build breakout is shown; it is not informational because it is a concrete implementation deviation in a pinned baseline library with a security-hardening option, not only wording or test coverage."
assumptions:
  - "Static read-only inspection of the 11 PIN-EXT-ext-wolfssl-p521 blobs at wolfSSL/wolfssl f1bb58b3c66576dd626e5f1537071ca8dddcefec; no upstream code was built or executed (protocol F2)."
  - "The observer model is deterministic/address-tweaked encrypted memory, where repeating the same plaintext at a fixed address is observable as ciphertext repetition and a changed plaintext is observable as ciphertext change."
  - "Default cache-resistant build (ct=1, WC_NO_CACHE_RESISTANT not defined); WC_NO_CACHE_RESISTANT or WOLFSSL_SP_FAST_MODEXP_COPY would use secret-indexed addressing instead, which is a separate address leak not needed for this claim."
  - "Compiler inlining/register allocation could keep some scratch values in registers; the result is source-semantics level and supports Low, not a measured break."
evidence: "Static read of pinned blobs: ecc.c (ae953ca8) L91-94, L3446-3837, L5386-5411, L6079-6105, L6622-6646, L8127-8153, L8276-8294; sp_c64.c (012c105c) L237-257, L42098-42156, L42200-42231, L42547-42610, L42632-42737, L42941-42988, L43009-43087, L45498-45503, L45853-45875, L46014-46032, L46641-46683; sp_c32.c (e2ef5b14) L43189-43294, L43498-43593, L43614-43690; sp_arm64.c (4cde5497) L90059-90164; sp_x86_64.c (2eaf4852) L52754, L53516-53610, L54572-54636, L56145-56155; sp_cortexm.c (90f7e7ca) L66357-66436, L66457-66520; sp_int.c (e275dce5) macro occurrences only in generic modular exponentiation (L112, L5327-5329, L5706, L13578-14249). All 11 pin blob hashes rechecked. No executed evidence; A7 script not needed. Quote-check and builder-review crosscheck agree Low."
finder_confidence: 0.78
prior_art: "Checked prior records on COD-ext-wolfssl-p521-sp-p521 including FND-088260 (SP P-521 recoding/window buffers left uncleansed, Low), FND-088267 (ECDH shared secret/Z^-1 uncleansed), FND-130992 (sp_521_mod_9), FND-106226/FND-106331/FND-107496, and holds GRV-089591, GRV-088214, GRV-070566. None covers WC_PROTECT_ENCRYPTED_MEM dispatch or ciphertext repetition/change during SP scalar multiplication. Search for WC_PROTECT_ENCRYPTED_MEM / encrypted memory found no prior record on this defect; duplicate_check on the draft title returned duplicate=false (nearest 0.313)."
---

## What the text says

`wolfcrypt/src/ecc.c` (lines 91-94) documents `WC_PROTECT_ENCRYPTED_MEM` as enabling implementations that protect data that is in encrypted memory; when defined, generic `ecc_mulmod` uses an alternative ladder (lines 3446 and 3704). The single-precision P-521 code in `wolfcrypt/src/sp_c64.c` and its sibling backends implements a separate windowed scalar multiplication.

## The issue

This finding is about wolfSSL's P-521 implementation, not SHRINCS itself. With `WOLFSSL_HAVE_SP_ECC` and `WOLFSSL_SP_521` defined, P-521 key generation, ECDH and ECDSA signing dispatch to SP P-521 routines before the generic protected ladder, and the SP backend files never consult `WC_PROTECT_ENCRYPTED_MEM`. Those routines write secret-window-dependent values to fixed scratch addresses: the `p->infinity` flag is set from the recoded window digit, `p->y` is conditionally rewritten by the window sign, and mask-OR table selection changes the stored value only at the selected index.

## Does it matter

An observer of deterministic encrypted memory can compare ciphertext repetition and change at those addresses, so zero-window positions and conditional-copy patterns correlate with the private scalar or nonce. The documented encrypted-memory protection does not take effect on the P-521 SP scalar-multiplication paths. This is a defence-in-depth loss; no compiled measurement or full scalar recovery is claimed.

## What would fix it

Disable the SP P-521 dispatch when `WC_PROTECT_ENCRYPTED_MEM` is defined so the generic protected ladder runs, implement the protected write pattern in SP P-521 scalar multiplication, or document that the option does not cover SP P-521 code.

## Words I introduce

None.

## Method

Static read-only inspection of the 11 pinned blobs at wolfSSL/wolfssl f1bb58b3c66576dd626e5f1537071ca8dddcefec after two independent analyses and a quote-check pass that recomputed every blob hash and verified every cited quote and line range; no upstream code was built or executed. `builder-review` (same model family as the author, via opencode) was given crosscheck-in.md with the surviving claim and exact citations; it reported all claim elements hold at source level and rated the severity low. I checked its citations against the pinned source and agreed, keeping the caveats that no compiled store measurement, full scalar recovery or x86_64 getter-body verification is available. `gpt-6.3-astra` via Codex was given the same crosscheck input but declined it as a potential cryptographic side-channel assessment without reading the files; its refusal is disclosed under `guardrail_encountered` and no content from it is used.

---

## Technical Analysis

`WC_PROTECT_ENCRYPTED_MEM` guards the generic `ecc_mulmod` implementation in wolfSSL's `wolfcrypt/src/ecc.c`: `#ifndef WC_PROTECT_ENCRYPTED_MEM` at L3446 selects the ordinary ladder, and the `#else` branch at L3652 defines the protected ladder at L3704 with `M_POINTS 5` (`TMP_IDX`), alternating `set = 2 - set`, conditional swaps into the other point pair (`ecc_cond_swap_into_ct`, L3679-3686), and six `mp_addmod_ct` calls at L3780-3785 that refresh `R[set + 1]`'s projective representation. The macro also guards generic modular-exponentiation ladders in `sp_int.c`, but it occurs nowhere in `sp_c64.c`, `sp_c32.c`, `sp_x86_64.c`, `sp_arm64.c`, `sp_cortexm.c`, `sp.h`, `sp_int.h`, or `ecc.h`.

When `WOLFSSL_HAVE_SP_ECC` and `WOLFSSL_SP_521` are defined, the three P-521 operations dispatch to SP code before the generic ladder:

- Key generation: `_ecc_make_key_ex` calls `sp_ecc_make_key_521` (ecc.c L6623-6625); `sp_ecc_make_key_521` calls `sp_521_ecc_mulmod_base_9` (sp_c64.c L45865-45868). The public-key recomputation path `ecc_make_pub_sw` calls `sp_ecc_mulmod_base_521` (ecc.c L6102-6104), which also calls `sp_521_ecc_mulmod_base_9` (sp_c64.c L45672-45684). In the default build `sp_521_ecc_mulmod_base_9` calls `sp_521_ecc_mulmod_stripe_9` (sp_c64.c L45498-45503).
- ECDH: `wc_ecc_shared_secret_gen_sync` calls `sp_ecc_secret_gen_521` (ecc.c L5387-5390), which calls `sp_521_ecc_mulmod_9` (sp_c64.c L46028-46030). Without `FP_ECC`, `sp_521_ecc_mulmod_9` returns `sp_521_ecc_mulmod_win_add_sub_9` (sp_c64.c L43198-43202); with `FP_ECC` it may use either the same window routine or `sp_521_ecc_mulmod_stripe_9` (L43256-43261).
- ECDSA signing: `ecc_sign_hash_sp` calls `sp_ecc_sign_521` (ecc.c L8127-8153, call at L8148), and `wc_ecc_sign_hash_ex` returns its result at L8276-8294. `sp_ecc_sign_521` computes the nonce `k` and calls `sp_521_ecc_mulmod_base_9` (sp_c64.c L46673-46681).

The writes used by these scalar-multiplication routines:

- `sp_521_ecc_mulmod_win_add_sub_9` (sp_c64.c L42632-42737) recodes the secret scalar into `ecc_recode_521 v[87]` (L42641, L42693). Each of the 87 loop iterations fills fixed scratch point `p` from the precomputed table using `sp_521_get_point_33_9` (L42547-42610; mask-OR accumulator loop L42580-42609 changes value only when `i == idx`), writes `p->infinity = !v[i].i` (L42712), computes `negy = p521_mod - p->y` and calls `sp_521_cond_copy_9(p->y, negy, (sp_digit)0 - v[i].neg)` (L42719-42721), then adds `p` into `rt` (L42722). `sp_521_cond_copy_9` (L42200-42231) stores every limb as `r[i] ^= (r[i] ^ a[i]) & m`; with `m = 0` the stored words are unchanged, with `m = all-ones` they become the negated value.
- `sp_521_ecc_mulmod_stripe_9` (L43009-43087) extracts 8-bit stripes `y` from the scalar over 65 iterations (L43036-43041, L43052-43058), fills `p` using `sp_521_get_entry_256_9` (L42941-42988; mask-OR accumulator loop L42965-42987), writes `p->infinity = !y` (L43071), then adds `p` into `rt` (L43072).
- With `WOLFSSL_SP_SMALL`, `sp_521_ecc_mulmod_9` (L42098-42184) is a 521-step ladder whose per-bit step calls `sp_cond_memcpy(&t[0], &t[2], y, ...)` and `sp_cond_memcpy(&t[1], &t[2], y^1, ...)` (L42151-42156). `sp_cond_memcpy` (L237-257) always stores at the destination, altering it only when `copy != 0`; when `copy == 0` it writes the same words back. The source comment at L42146-42149 claims only that no store address depends on the secret bit `y`.

The same outer writes are present in the companion backends: `p->infinity = !v[i].i` and `sp_521_cond_copy_*` in `sp_c32.c` L43269/L43278, `sp_arm64.c` L90139/L90148, and `sp_x86_64.c` L53596/L53605 (with `sp_521_cond_copy_9` declared extern at L52754); stripe `p->infinity = !y` in `sp_c32.c` L43676, `sp_x86_64.c` L54634, and `sp_cortexm.c` L66519. The mask-OR retrieval loops were verified in `sp_c64.c`, `sp_c32.c` (L43498-43593), and `sp_cortexm.c` (L66357-66436); arm64 retrieval helpers accumulate in locals and store once, and x86_64 retrieval helpers are extern assembly outside the pinned files, so the claim does not attribute the loop pattern to them.

Under an address-tweaked deterministic memory-encryption observer, comparing ciphertext at the fixed `p`/`t` addresses across writes reveals whether the stored value changed. The binary `p->infinity` flag changes exactly when a recoded window or stripe is zero; the conditional copy changes `p->y` exactly when the recoded sign is set; the mask-OR accumulator changes at the secret-selected table index; and `sp_cond_memcpy` updates only the secret-selected ladder slot. This contrasts with the generic protected ladder's alternating-pair copy and `R[set + 1]` refresh. No build or runtime measurement was performed; the conclusion is source-level and supports Low severity as a defence-in-depth deviation.
