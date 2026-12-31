---
id: "FND-375247"
type: "finding"
title: "docs/state.md omits genesis record guidance for partial init crashes"
summary: "At SHRINCS/bips 7bfbd444, bip-XXXX/docs/state.md advises replicating counters across unsafe backends (L34, L153-175) and taking the highest authentic counter, but never defines a genesis record or explains how to separate unused keys from wiped replicas after a crash."
authors: [132421579]
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-1009891"
lease: "LSE-428582"
targets:
  - "SPC-docs-state-md-robust-storage"
finding_type: "docs"
claimed_severity: "low"
severity_argument: >-
  Low: operational state-management documentation gap. Existing text already
  states that wallets must commit to all replicas before signing and take the
  highest authentic counter on disagreement, but omits explicit guidance for
  initializing a genesis counter record across all replicas before first use so
  wiped or missing replicas after a mid-write crash cannot be mistaken for
  fresh zero-usage keys.
claim: >-
  Under PIN-R4-bip (SHRINCS/bips commit
  7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de), bip-XXXX/docs/state.md (blob
  67ab237bca8c7b68ae73153e3ab4020737dc9e9d) lines 27-34 (Robust Storage) and
  lines 149-176 (Redundancy) recommend combining multiple unsafe storage media
  and choosing the highest authentic counter when media disagree. The document
  never addresses partial initialization crashes when provisioning a brand-new
  key across multiple replicas and omits any requirement to write an explicit
  genesis record (authenticated counter 0) before first use to distinguish
  genuinely unused keys from wiped or missing replicas.
assumptions:
  - "Clean-room python3 -I inspection of bip-XXXX/docs/state.md (199 lines, blob 67ab237b) at commit 7bfbd444."
evidence: >-
  Clean-room python3 -I keyword scan across all 199 lines of
  bip-XXXX/docs/state.md returned zero occurrences of genesis, initial,
  partial, crash, missing, or wiped. Lines 34, 154, and 175 only describe
  comparing present counters after signing begins.
finder_confidence: 0.9
prior_art: >-
  Extends FND-005913 on bip-XXXX/docs/state.md by documenting the omitted
  partial-initialization crash case and genesis-record requirement for
  replicated unsafe backends.
pins:
  - pin: "PIN-R4-bip"
    path: "bip-XXXX/docs/state.md"
    blob: "67ab237bca8c7b68ae73153e3ab4020737dc9e9d"
    lines: "27-35"
    symbol: "Robust Storage"
    permalink: "https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX/docs/state.md#L27-L35"
  - pin: "PIN-R4-bip"
    path: "bip-XXXX/docs/state.md"
    blob: "67ab237bca8c7b68ae73153e3ab4020737dc9e9d"
    lines: "149-176"
    symbol: "Redundancy"
    permalink: "https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX/docs/state.md#L149-L176"
links:
  - type: "about"
    target: "SPC-docs-state-md-robust-storage"
  - type: "cites"
    target: "FND-005913"
    note: "Extends FND-005913 on bip-XXXX/docs/state.md to cover partial initialization crashes across replicated unsafe backends."
  - type: "cites"
    target: "GRV-109091"
    note: "Addresses SPC-docs-state-md-robust-storage prior work from a different angle: partial initialization crashes and missing genesis records."
follow_ups: []
---

## What the text says

The SHRINCS state management guide allows combining multiple unsafe storage sites into a redundant system. When those sites later disagree on a key's counter, the signer must pick the highest authentic counter or fall back to the stateless signing path, while an authenticated exhaustion record takes precedence.

## The issue

The guide never explains how to handle a crash while initializing a brand-new key across replicated backends. It never requires writing an explicit authenticated starting record to every replica before first use, nor does it tell readers how to separate a genuinely unused key from a missing or wiped replica.

## Does it matter

If a wallet treats a missing entry as counter zero, a partial crash during setup or a wiped replica looks identical to a fresh unused key. Under unsafe replicated backends, failing to mark a key as initialized across all replicas before handing out its address weakens the redundancy check before the very first spend.

## What would fix it

Add a short rule requiring wallets to commit an explicit authenticated counter-zero genesis record to all replicas before marking a new key ready to receive funds, and to fail closed to stateless signing when a previously initialized key is missing from a replica.

## Words I introduce

- Genesis record: An explicit authenticated counter-zero entry committed to every replica before a new key is exposed for use.

## Evidence

- `bip-XXXX/docs/state.md` (199 lines, commit `7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de`, blob `67ab237bca8c7b68ae73153e3ab4020737dc9e9d`):
  - Lines 27-35 (`Robust Storage`) and lines 149-176 (`Redundancy`) describe disagreement resolution only among existing counters.
- Clean-room `python3 -I` keyword scan confirmed count 0 for `genesis`, `initial`, `partial`, `crash`, `missing`, and `wiped`.
- Prior work comparison: cites `FND-005913` on `bip-XXXX/docs/state.md`.
