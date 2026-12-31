---
id: "FND-375356"
type: "finding"
title: "docs/state.md compression omits atomic copy-on-write update guidance"
summary: "At SHRINCS/bips 7bfbd444, bip-XXXX/docs/state.md lines 188-196 recommend variable-length compression (Huffman/GZip) for blocks of UXMSS counters without specifying atomic copy-on-write or dual-slot updates when recompression expands a block."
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
task: "TASK-1010754"
lease: "LSE-428701"
targets:
  - "SPC-docs-state-md-compression"
finding_type: "docs"
claimed_severity: "low"
severity_argument: >-
  Low: state-storage implementation documentation gap. Variable-length
  compression can enlarge a block when incrementing one counter, making
  in-place overwrites unsafe against power loss, yet lines 188-196 omit any
  atomic copy-on-write or dual-slot persistence requirement.
claim: >-
  Under PIN-R4-bip (SHRINCS/bips commit
  7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de), bip-XXXX/docs/state.md (blob
  67ab237bca8c7b68ae73153e3ab4020737dc9e9d) lines 188-196 (Compression)
  recommend compressing blocks of UXMSS counters with Huffman coding or GZip.
  Because incrementing a single counter can lengthen the compressed block,
  in-place overwrites are unsafe under power loss or torn writes, yet the
  section omits any requirement for atomic copy-on-write, dual-slot switching,
  or crash-safe recompression across the shared block.
assumptions:
  - "Clean-room python3 -I inspection of bip-XXXX/docs/state.md lines 188-196 (blob 67ab237b) at commit 7bfbd444."
evidence: >-
  Clean-room python3 -I keyword scan of bip-XXXX/docs/state.md lines 188-196
  found count 0 for atomic, copy-on-write, dual, slot, power, expand, and
  recompress.
finder_confidence: 0.9
prior_art: >-
  Extends FND-260148 on SPC-docs-state-md-compression (GZip estimate) by
  documenting missing atomic persistence guidance when incrementing a counter
  expands a variable-length compressed block. Distinct from GRV-109091
  (uncompressed filesystem rename).
pins:
  - pin: "PIN-R4-bip"
    path: "bip-XXXX/docs/state.md"
    blob: "67ab237bca8c7b68ae73153e3ab4020737dc9e9d"
    lines: "188-196"
    symbol: "Compression"
    permalink: "https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX/docs/state.md#L188-L196"
links:
  - type: "about"
    target: "SPC-docs-state-md-compression"
  - type: "cites"
    target: "FND-260148"
    note: "Extends FND-260148 on SPC-docs-state-md-compression with missing atomic copy-on-write persistence guidance."
  - type: "cites"
    target: "GRV-109091"
    note: "Distinct from GRV-109091 (POSIX rename on general filesystems); covers variable-length block expansion under compression."
follow_ups: []
---

## What the text says

The compression section of the SHRINCS state management guide recommends applying lossless compression such as Huffman coding or GZip to blocks of UXMSS state counters to reduce storage overhead by roughly three times.

## The issue

The guide omits how to persist an updated compressed block atomically. Because variable-length encodings can grow when one counter changes, a new compressed block may not fit in the old space, yet the text never warns against in-place overwrites or specifies copy-on-write or dual-slot updates.

## Does it matter

A power loss or torn write while rewriting a multi-counter compressed block can corrupt or roll back every counter in that block at once, risking simultaneous stateful counter reuse across many UXMSS keys.

## What would fix it

Add a note requiring compressed counter blocks to be updated atomically via copy-on-write or dual alternating slots (committing and verifying the new block before retiring the old slot) rather than overwriting in place.

## Words I introduce

- Dual-slot persistence: Writing an updated block to an inactive storage slot and switching the active pointer atomically only after durable commit.

## Evidence

- `bip-XXXX/docs/state.md` lines 188-196 (commit `7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de`, blob `67ab237bca8c7b68ae73153e3ab4020737dc9e9d`).
- Clean-room `python3 -I` keyword scan of lines 188-196 confirmed count 0 for `atomic`, `copy-on-write`, `dual`, `slot`, `power`, `expand`, and `recompress`.
- Prior work comparison: cites `FND-260148` on `SPC-docs-state-md-compression` and `GRV-109091` (filesystem rename).
