---
id: "FND-374301"
type: "finding"
title: "libsecp521r1 compact signature parser leaves prior signature intact on NULL input"
summary: "In rbitcoin-org/libsecp521r1, secp521r1_ecdsa_signature_parse_compact checks input132 for NULL before clearing *sig, leaving a prior valid signature in *sig on a 0 return under a returning illegal callback."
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
task: "TASK-1011134"
lease: "LSE-427317"
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "389-408"
    symbol: "secp521r1_ecdsa_signature_parse_compact"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L389-L408"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "278-290"
    symbol: "secp521r1_ec_pubkey_parse"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L278-L290"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/include/secp521r1.h"
    blob: "af846ba67a23e32a20e0dd7029c91af005a806dd"
    lines: "148-152"
    symbol: "secp521r1_context_set_illegal_callback"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1.h#L148-L152"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-137626"
  - type: "cites"
    target: "GRV-106217"
  - type: "cites"
    target: "FND-106430"
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
finding_type: "impl-bug"
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, secp521r1_ecdsa_signature_parse_compact (p521/src/p521_impl.h lines 389-408) runs ARG_CHECK(input132 != NULL) before zeroing *sig, so under a caller-installed returning illegal-argument callback, passing NULL for input132 returns 0 while leaving a previously parsed valid signature byte-identical in *sig, contrary to its own overflow failure path (line 405) and secp521r1_ec_pubkey_parse (lines 282-283)."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml and matches accepted low finding FND-137626 for the same check-before-clear ordering in secp521r1_hd_xpub_serialize: requires both a returning illegal-argument callback and a caller that mishandles the 0 return while reusing a signature struct."
assumptions:
  - "The caller installs a returning illegal-argument callback via secp521r1_context_set_illegal_callback, reuses a secp521r1_ecdsa_signature struct holding a prior valid signature, passes NULL for input132, and fails to gate downstream use on the 0 return value."
evidence: "C89 runner program (findings/FND-374301/evidence/repro_parse_compact_null.c) compiled with -O2 -std=c89 -pedantic -Wall -Wextra and linked directly against make -C p521 build/libsecp521r1.a at commit 5576d1da62415864b2046e0e208ad63f89d95258: Call A (NULL input132) prints ret=0 illegal_cb=1 S_identical_to_prior=1 S_all_zero=0; Call B (r=n overflow after reparsing) prints ret=0 illegal_cb=0 S_identical_to_prior=0 S_all_zero=1."
evidence_receipts:
  - claim: "Linked against make -C p521 build/libsecp521r1.a at commit 5576d1da with a returning illegal callback, secp521r1_ecdsa_signature_parse_compact(ctx, &S, NULL) returns 0 with S byte-identical to the prior valid signature, whereas overflow r=n returns 0 with S all zero."
    method: "runner"
    pin_index: 0
    result: "supports"
    evidence_path: "findings/FND-374301/evidence/repro_parse_compact_null.c"
    limitations: "Requires a caller-installed returning illegal-argument callback and a caller that ignores or mishandles the 0 return value after reusing a signature struct."
finder_confidence: 0.96
prior_art: "Checked live MCP duplicate_check (0 matches) and search. Extends FND-137626 (same check-before-clear ordering in secp521r1_hd_xpub_serialize) and FND-136863 (header omits output rule after returning callback); distinct from FND-106430 (packed66 pubkey/label serializers pre-zeroing output to a valid curve point), GRV-106217 (in-contract failures only), GRV-076059/GRV-090469 (ec_pubkey_parse clears first), and FND-126360 (fuzz reach of overflow path)."
---

## What the text says

In `rbitcoin-org/libsecp521r1`, `p521/src/p521_impl.h`, lines 389–408, `secp521r1_ecdsa_signature_parse_compact` validates `sig != NULL` and `input132 != NULL` with `ARG_CHECK`, then parses the two 66-byte scalars and zero-fills `*sig` with `memset(sig, 0, sizeof(*sig))` on overflow. By contrast, `secp521r1_ec_pubkey_parse` in the same file, lines 278–290, calls `memset(pubkey, 0, sizeof(*pubkey))` before `ARG_CHECK(input != NULL)`.

## The issue

This finding is about the external `rbitcoin-org/libsecp521r1` library, not the SHRINCS scheme itself. In `secp521r1_ecdsa_signature_parse_compact`, the `ARG_CHECK(input132 != NULL)` check runs before any clearing of `*sig`. When a context uses a returning illegal-argument callback and `*sig` already holds a valid signature, calling `secp521r1_ecdsa_signature_parse_compact(ctx, &S, NULL)` invokes the callback and returns `0`, yet leaves `S` byte-identical to the earlier valid signature rather than zeroing it as the overflow path does.

## Does it matter

Yes, at low severity. Callers that install a returning illegal-argument callback and reuse a `secp521r1_ecdsa_signature` struct across loop iterations can inadvertently pass a stale, well-formed prior signature to verification or serialization if they mishandle the `0` return, whereas an overflow failure on the same function leaves an all-zero invalid signature.

## What would fix it

Call `memset(sig, 0, sizeof(*sig))` immediately after `ARG_CHECK(sig != NULL)` and before `ARG_CHECK(input132 != NULL)` in `secp521r1_ecdsa_signature_parse_compact`, matching `secp521r1_ec_pubkey_parse`.

## Words I introduce

None.

---

## Detailed Analysis

### Code-level comparison

In `p521/src/p521_impl.h` (at `PIN-EXT-ext-libsecp521r1`, commit `5576d1da62415864b2046e0e208ad63f89d95258`):

- `secp521r1_ec_pubkey_parse` (lines 278–290) zeroes the output buffer *before* checking `input != NULL`:
  ```c
  ARG_CHECK(pubkey != NULL);
  memset(pubkey, 0, sizeof(*pubkey));
  ARG_CHECK(input != NULL);
  ```
- `secp521r1_ecdsa_signature_parse_compact` (lines 389–408) checks `input132 != NULL` *before* any zeroing of `*sig`:
  ```c
  VERIFY_CHECK(ctx != NULL);
  ARG_CHECK(sig != NULL);
  ARG_CHECK(input132 != NULL);

  p521_scalar_set_b66(&r, input132, &overflow);
  ret &= !overflow;
  p521_scalar_set_b66(&s, input132 + 66, &overflow);
  ret &= !overflow;
  if (ret) {
      secp521r1_ecdsa_signature_save(sig, &r, &s);
  } else {
      memset(sig, 0, sizeof(*sig));
  }
  return ret;
  ```
- `ARG_CHECK` (lines 40–45) invokes `ctx->illegal_callback` and returns `0`. When a caller installs a returning callback via `secp521r1_context_set_illegal_callback` (`p521/include/secp521r1.h` lines 148–152), `ARG_CHECK(input132 != NULL)` returns `0` immediately without touching `*sig`.

### Reproduction (Runner Evidence)

Compiled `findings/FND-374301/evidence/repro_parse_compact_null.c` as C89 (`cc -O2 -std=c89 -pedantic -Wall -Wextra`) and linked it directly against the pinned repository's own archive built with `make -C p521 build/libsecp521r1.a`:

```text
setup: parse_valid=1 S_is_zero=0
call_A (NULL input132): ret=0 illegal_cb=1 msg="input132 != NULL" S_identical_to_prior=1 S_all_zero=0
call_B (overflow r=n, reparse=1): ret=0 illegal_cb=0 S_identical_to_prior=0 S_all_zero=1
EXIT=0
```

- **Call A (`input132 = NULL`):** Returns `0`, fires the returning illegal callback (`"input132 != NULL"`), and leaves `S` byte-identical to the previously parsed valid signature (`S_identical_to_prior=1`, `S_all_zero=0`).
- **Call B (`r = n` overflow after reparsing the valid signature):** Returns `0` without firing the illegal callback and zeroes all bytes of `S` (`S_identical_to_prior=0`, `S_all_zero=1`).

### Prior-work relation

- `FND-137626` (accepted, low) established that this check-before-clear ordering on a `NULL` input with a returning illegal callback is a defect in `secp521r1_hd_xpub_serialize`.
- `FND-136863` (accepted, informational) notes that the header does not document an output rule after a returning callback.
- `GRV-106217` audited in-contract failures across pinned entry points and excluded `ARG_CHECK` precondition exits; `GRV-076059` and `GRV-090469` documented that `secp521r1_ec_pubkey_parse` clears first; `FND-126360` covered fuzz reach of the overflow path only. None recorded the stale-output behavior of `secp521r1_ecdsa_signature_parse_compact` on `NULL input132`.
