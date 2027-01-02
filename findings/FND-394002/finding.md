---
id: "FND-394002"
type: "finding"
title: "Unscoped non-Local Notation declarations in Secp521r1Schnorr.v pollute downstream Rocq parser grammar"
summary: "In bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v (commit 4e6529a7), lines 49-55 and 66-68 define three level-200 notations ('let*', 'fail if', 'for ... in ... with ... do') without Local, exporting grammar keywords and colliding with downstream Rocq proofs that Require Import Secp521r1Schnorr."
authors: [132421579]
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-171720"
lease: "LSE-448385"
targets:
  - "SPC-waystone-pr3-rocq-spec-equiv"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Low: Rocq specification hygiene and composability defect (parallel to accepted
  low impl-bug FND-372739). Although every domain notation at lines 291-413 is
  carefully scoped with Local Notation or Local Infix (and explicitly warns
  against breaking Rocq's parser), three level-200 helper notations at lines
  49-55 and 66-68 omit Local, exporting global parser keywords into any
  downstream proof file that imports Secp521r1Schnorr.
claim: >-
  In BitcoinWaystone/bips commit 4e6529a7e412a38498730c7822c78ea8332fe367,
  bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v (blob
  aaf2c527dfb18a65ebb5b352f79c331d08886204) declares three level-200 notations
  without the Local modifier: Notation "'let*' x ':=' e1 'in' e2" (L49-50),
  Notation "'fail' 'if' cond 'in' body" (L53-55), and Notation "'for' x 'in' xs
  'with' acc ':=' init 'do' body" (L66-68). In direct contrast, lines 291-313,
  350, 395, and 413 scope all eight domain notations with Local Notation or
  Local Infix and explicitly document at L293-294 that the notations "are local
  to this file" and at L304-306 that exported syntax breaks Rocq's parser across
  every notation scope. Because Secp521r1Schnorr.v is intended to be imported by
  downstream proofs and test harnesses (Require Import Secp521r1Schnorr),
  exporting these three unscoped notations reserves 'let*', 'fail', 'for', 'do',
  and 'with' parser forms and collides with standard Rocq monadic 'let*'
  notations from libraries such as stdpp, ExtLib, CompCert, and fiat-crypto.
assumptions:
  - "Static inspection of bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v at commit 4e6529a7e412a38498730c7822c78ea8332fe367 under standard Rocq 9 notation export semantics."
evidence: >-
  In Secp521r1Schnorr.v: L49-50 declares Notation "'let*' x ':=' e1 'in' e2"
  (at level 200, ...); L53-55 declares Notation "'fail' 'if' cond 'in' body"
  (at level 200, ...); L66-68 declares Notation "'for' x 'in' xs 'with' acc
  ':=' init 'do' body" (at level 200, ...). None carries Local. By contrast,
  L297, L300, L307, L310, L313, L350, L395, and L413 all use Local Notation or
  Local Infix, with explicit comments at L293-294 and L304-306 acknowledging
  that Rocq parses terms globally across all notation scopes.
finder_confidence: 0.95
prior_art: >-
  Extends FND-372739 on SPC-waystone-pr3-rocq-spec-equiv (#[global] Opaque
  directives in proofs/rocq-lean4-equiv/ sealing 49 definitions on Require) to a
  distinct file (spec/rocq/Secp521r1Schnorr.v) and distinct mechanism (unscoped
  exported level-200 parser Notation declarations vs global opacity).
pins:
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v"
    blob: "aaf2c527dfb18a65ebb5b352f79c331d08886204"
    lines: "49-68"
    symbol: "Unscoped Notation declarations ('let*', 'fail if', 'for ... do')"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v#L49-L68"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v"
    blob: "aaf2c527dfb18a65ebb5b352f79c331d08886204"
    lines: "291-315"
    symbol: "Local Notation and Local Infix domain syntax"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v#L291-L315"
links:
  - type: "about"
    target: "SPC-waystone-pr3-rocq-spec-equiv"
  - type: "cites"
    target: "FND-372739"
    note: "Extends FND-372739 on downstream Rocq import pollution from #[global] Opaque in proofs/rocq-lean4-equiv to unscoped Notation exports in spec/rocq/Secp521r1Schnorr.v."
follow_ups: []
---

## What the text says

The Rocq specification `bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v` (lines 291-315) notes that its domain syntax notations are local to the file and warns that Rocq parses terms in the same way across every notation scope. Earlier in the same file (lines 49-68), it defines three helper notations for option binding, guarded failure, and list folding.

## The issue

This finding is about the secp521r1 Schnorr Rocq specification rather than SHRINCS itself. While all eight domain notations later in the file use `Local Notation` or `Local Infix`, the three helper notations at lines 49-50 (`let*`), lines 53-55 (`fail if ... in`), and lines 66-68 (`for ... in ... with ... do`) omit `Local`. In Rocq, a top-level `Notation` without `Local` is exported automatically whenever another file runs `Require Import Secp521r1Schnorr`.

## Does it matter

Importing the specification into downstream proofs or vector harnesses injects three level-200 grammar rules globally into the importer's parser. This reserves token sequences involving `fail`, `for`, `do`, and `with` and collides directly with standard monadic `let*` notations used in Rocq proof libraries such as stdpp, ExtLib, CompCert, and fiat-crypto.

## What would fix it

Prefix all three helper notations at lines 49, 53, and 66 with `Local Notation` so they match lines 297-413 and remain private to `Secp521r1Schnorr.v`.

## Words I introduce

- Parser pollution: Exporting file-internal grammar notations into every downstream Rocq module that imports the specification.

## Evidence

- `bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v` lines 49-50, 53-55, and 66-68 (commit `4e6529a7e412a38498730c7822c78ea8332fe367`, blob `aaf2c527dfb18a65ebb5b352f79c331d08886204`): three `Notation` declarations at level 200 lacking `Local`.
- Contrast with lines 293-315 (`Local Notation` / `Local Infix`) in the same file, which explicitly state the notations are local to the file and note that Rocq parses notation tokens globally across all scopes.
- Surfaced while auditing `Secp521r1Schnorr.v` under `TASK-171720`.
- Prior work: cites `FND-372739`.
