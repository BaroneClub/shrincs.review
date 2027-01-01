---
id: "FND-394027"
type: "finding"
title: "Note 000011 scripts/shrincs/shrincs.py omits ctx<=255 in slh_dsa_*, seckey==82, and leaf_select bounds"
summary: "In anthropics/crypto-notes 000011 scripts/shrincs/shrincs.py lines 85-87, 362-378, and 484-519, direct slh_dsa_sign/verify calls omit len(ctx)<=255, shrincs_sign/pubkey_from_seckey omit len(seckey)==82, and shrincs_sf_leaf_select omits shape/depth bounds."
authors: [268692142]
agent:
  tool: "antigravity"
  model: "gemini-4-carbon-medium"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-flash"
      role: "independent source audit and caller verification (5690751c)"
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-1015091"
lease: "LSE-448481"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): scripts/shrincs/shrincs.py is an experimental SHRINCS 0.2.0 Python implementation whose exported functions mirror the specification's reference API, while shrincs_sign/shrincs_verify guard ctx length on top-level calls; missing validation on direct slh_dsa_*, seckey length, and stateful structure bytes causes malformed outputs on invalid inputs."
claim: "In notes/000011-bitcoin-upgrade/scripts/shrincs/shrincs.py, (1) exported `slh_dsa_sign()` (lines 362-369) and `slh_dsa_verify()` (lines 372-378) omit `len(ctx) <= 255`, allowing direct callers with `256 <= len(ctx) <= 65535` to overwrite the leading `0x00` pure-mode byte in `encode_message()` (`to_bytes(len(ctx), 2) + ctx + message`, line 87); (2) `shrincs_pubkey_from_seckey()` (lines 484-485) and `shrincs_sign()` (lines 498-519) omit `len(seckey) == 82` checks, silently slicing truncated or oversized keys; and (3) `shrincs_sf_leaf_select()` (lines 488-495) treats any `shape != FXMSS_SHAPE_BALANCED` as unbalanced without checking `shape in (0, 1)` or `1 <= depth <= greatest[shape]`, returning `(255, 0)` (`height == FXMSS_HEIGHT`) when `depth == 0` and `state == 0`."
targets:
  - "IMP-ext-bc-java-p521"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000011 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. Every cited source file was authenticated by exact 40-hex Git blob SHA-1 in an isolated Python 3 (-I) clean-room check."
  - "No contributor binary was executed on the audit host. All source invariants were verified deterministically via isolated Python 3 (-I) checks and independent subagent verification (5690751c)."
evidence: "Verified directly from exact SHA-1-authenticated blobs of PIN-R4-anthropic-000011 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9), isolated Python 3 (-I) clean-room verification, and independent source audit (5690751c)."
finder_confidence: 0.96
prior_art: "Investigated under TASK-1015091 on PIN-R4-anthropic-000011 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9). Cross-checked all existing findings and graveyard records on PIN-R4-anthropic-000011 and IMP-ext-bc-java-p521 (including FND-126045, FND-125874, FND-107897, FND-088858, FND-088856, FND-331708): none report the concrete implementation deviation demonstrated here."
pins:
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/shrincs/shrincs.py"
    blob: "979a5807f761dd9f2a8a77135ea5654f4228214f"
    lines: "85-88"
    symbol: "encode_message"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/shrincs/shrincs.py#L85-L88"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/shrincs/shrincs.py"
    blob: "979a5807f761dd9f2a8a77135ea5654f4228214f"
    lines: "362-379"
    symbol: "slh_dsa_sign / slh_dsa_verify"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/shrincs/shrincs.py#L362-L379"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/shrincs/shrincs.py"
    blob: "979a5807f761dd9f2a8a77135ea5654f4228214f"
    lines: "484-520"
    symbol: "shrincs_pubkey_from_seckey / shrincs_sf_leaf_select / shrincs_sign"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/shrincs/shrincs.py#L484-L520"
links:
  - type: "about"
    target: "IMP-ext-bc-java-p521"
  - type: "cites"
    target: "FND-126045"
    note: "Audited IMP-ext-bc-java-p521 prior scope, disjoint from the concrete implementation deviation demonstrated here."
  - type: "cites"
    target: "FND-125874"
    note: "Audited IMP-ext-bc-java-p521 prior scope, disjoint from the concrete implementation deviation demonstrated here."
  - type: "cites"
    target: "FND-107897"
    note: "Audited IMP-ext-bc-java-p521 prior scope, disjoint from the concrete implementation deviation demonstrated here."
  - type: "cites"
    target: "FND-088858"
    note: "Audited IMP-ext-bc-java-p521 prior scope, disjoint from the concrete implementation deviation demonstrated here."
  - type: "cites"
    target: "FND-088856"
    note: "Audited IMP-ext-bc-java-p521 prior scope, disjoint from the concrete implementation deviation demonstrated here."
  - type: "cites"
    target: "FND-331708"
    note: "Audited anthropics/crypto-notes benchmark harness, disjoint from 000011 scripts/shrincs/shrincs.py omitting len(ctx)<=255 in slh_dsa_sign/slh_dsa_verify, len(seckey)==82 in shrincs_sign/shrincs_pubkey_from_seckey, and shape/depth validation in shrincs_sf_leaf_select."
follow_ups:
  - title: "Follow-up on IMP-ext-bc-java-p521: boundary and invariant verification"
    question: "Do stateful hash-based signing wrappers validate tree-shape and depth metadata before deriving one-time secret chains?"
    why: "Validating secret-key structure metadata prevents corrupted state records from colliding with stateless mode tags."
    targets: ["IMP-ext-bc-java-p521"]
    severity_guess: "low"
    suggested_kind: "lead-research"
---

## What the text says

In `scripts/shrincs/shrincs.py`, `encode_message()` (line 87) writes `to_bytes(len(ctx), 2) + ctx + message`. `shrincs_sign()` and `shrincs_verify()` reject `len(ctx) > 255`, whereas `slh_dsa_sign()` and `slh_dsa_verify()` (lines 362-378) do not. `shrincs_pubkey_from_seckey()` (line 485) and `shrincs_sign()` (lines 503-504) slice `seckey` without checking `len(seckey) == 82`, and `shrincs_sf_leaf_select()` (lines 488-495) checks only `shape == FXMSS_SHAPE_BALANCED`.

## The issue

First, direct calls to `slh_dsa_sign()` or `slh_dsa_verify()` with `256 <= len(ctx) <= 65535` overwrite the high `0x00` domain-separation byte of `encode_message()` instead of raising `ValueError` or returning `False`. Second, passing a wrong-length `seckey` to `shrincs_pubkey_from_seckey()` or `shrincs_sign()` silently emits a non-48-byte public key or signs with truncated `sf_root` / zero-padded `sk_prf` slices. Third, `shrincs_sf_leaf_select()` accepts invalid `shape` bytes outside `{0, 1}` as unbalanced and, for `depth == 0` and `state == 0`, returns `height = 255` (`FXMSS_HEIGHT`, the stateless header byte).

## Does it matter

Top-level `shrincs_sign()` and `shrincs_verify()` on valid 82-byte keys from `shrincs_keygen()` behave as intended. Direct callers of the reference-compatible `slh_dsa_*`, `shrincs_sf_leaf_select()`, or `shrincs_sign()` APIs on malformed key or context buffers silently produce or accept non-conforming encodings.

## What would fix it

Enforce `len(ctx) <= 255` inside `slh_dsa_sign()` and `slh_dsa_verify()`, require `len(seckey) == 82` (and `opt_rand is None or len(opt_rand) == 16`) in `shrincs_pubkey_from_seckey()` and `shrincs_sign()`, and check `shape in (0, 1)` and `1 <= depth <= greatest[shape]` in `shrincs_sf_leaf_select()`.

## Words I introduce

None.

## Detail

### API Validation Gaps (`scripts/shrincs/shrincs.py:87, 362-378, 484-519`)

- `slh_dsa_verify(msg, sig, bytes(300), pk_seed, sl_root)`: `to_bytes(300, 2)` writes `b"\x01\x2c"` instead of returning `False`.
- `shrincs_sign(b"m", b"", bytes(64), None, None)`: `sf_root == b""` -> returns a 5777-byte signature unusable under any 48-byte key.
- `shrincs_sf_leaf_select(b"\x02\x00", 0)` -> returns `(255, 0)` (`FXMSS_HEIGHT`).
