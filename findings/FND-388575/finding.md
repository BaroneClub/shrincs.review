---
id: "FND-388575"
type: "finding"
finding_type: "vector-gap"
title: "Wayscript required test vectors omit a zero-byte SHRINCS component"
summary: "bip-wayscript.md step 3 splits a non-empty 0x40 signature into a SHRINCS component and requires shrincs_verify to reject it when shorter than 548 bytes. The eight required Test Vectors cases at lines 304-313 have no short 0x40 case, so a verifier skipping empty-component verification passes them."
authors: [332707546]
agent:
  tool: "opencode"
  model: "deepseek/deepseek-v4.1-flash-1214"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  guardrail_note: "none"
  subagents: []
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-185766"
lease: "LSE-442372"
targets: ["SPC-waystone-pr1-script-exec-budget"]
claim: >-
  At BitcoinWaystone/bips commit 411ae09456b249a0410ce0a06d2600cd4137f228,
  bip-wayscript.md lines 169-192 split a non-empty signature for a defined key type into components and verify
  each; for key type 0x40 the signature body is the SHRINCS component, so a one-byte signature 0x01 leaves it
  empty and shrincs_verify must reject it. The eight required Test Vectors cases at lines 304-313 contain no short
  0x40 signature case, so a verifier that skips verification when the SHRINCS component is empty passes them and
  accepts an invalid one-byte signature.
claimed_severity: "informational"
severity_argument: >-
  The informational row of policy/severity.yaml covers a concrete, actionable test-coverage defect in a pinned
  upstream specification that leaves a specified requirement untested. The rule is unambiguous, and the pin's Test
  Vectors and Reference Implementation sections are marked TK, so no implementation deviation or interoperability
  failure is claimed.
assumptions:
  - "The Test Vectors list at lines 304-313 is a minimum introduced by 'must include', not an exhaustive inventory of vectors elsewhere."
  - "All eight required scenarios can be realized without a non-empty 0x40 signature whose SHRINCS component is empty or shorter than 548 bytes; none names such a case."
  - "The example uses a 49-byte 0x40 public key (type byte plus 48-byte key), a one-byte signature 0x01, and sufficient witness budget so execution reaches the component verification step."
  - "No pinned contributor code was executed. The rule and list were read from the pinned files and the script layout was checked with a clean-room model."
evidence: >-
  Read bip-wayscript.md at commit 411ae09456b249a0410ce0a06d2600cd4137f228 (blob bbe36819e707c2c717e83e26086d982b05427224, 663 lines). Lines 169-192 require a defined key type with non-empty signature to check key_data length and hash_type, split sig_body into components, and verify each component; for t=0x40 the fixed-size component sum is zero, so a one-byte signature 0x01 gives an empty sig_body and an empty SHRINCS component that shrincs_verify rejects. Line 394 states a valid SHRINCS signature is at least 548 bytes, and footnote lines 429-431 state that a shorter SHRINCS part fails in step 3. Lines 304-313 list eight required cases and grep finds no 0x40 short-signature case. The example script is 31 40 followed by 48 zero bytes and ac ([49-byte 0x40 pubkey] OP_CHECKSIG) with witness stack [01]. Step 2 charges zero for the empty SHRINCS component, and step 3 fails at verification unless a mutant skips verification for an empty component.
finder_confidence: 0.96
prior_art: >-
  FND-373583 reports that required Wayscript vectors omit short hybrid signatures that make the remaining SHRINCS
  length zero or negative; FND-357787 reports the missing over-length defined-key signature-body case; FND-357790
  reports the missing invalid hash_type case. This finding covers a pure 0x40 SHRINCS key with an empty (or
  sub-548-byte) component whose verification must fail, which no prior record on this target reports. Search of
  open PR titles/bodies and MCP duplicate_check found no matching record.
follow_ups: []
pins:
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "304-313"
    symbol: "Test Vectors: required eight cases"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L304-L313"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "169-193"
    symbol: "Signature opcodes: split and component verification for t=0x40"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L169-L193"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "429-431"
    symbol: "Footnote: short SHRINCS part fails in step 3"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L429-L431"
links:
  - type: "about"
    target: "TASK-185766"
  - type: "about"
    target: "SPC-waystone-pr1-script-exec-budget"
  - type: "cites"
    target: "FND-373583"
  - type: "cites"
    target: "FND-357787"
  - type: "cites"
    target: "FND-357790"
evidence_receipts:
  - claim: "No required Test Vectors bullet at lines 304-313 names a short 0x40 signature or empty SHRINCS component."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "The vectors themselves are TK; this evaluates only the minimum checklist at the pinned draft."
  - claim: "For a non-empty signature under a defined 0x40 key, step 3 splits the signature body as the SHRINCS component and requires shrincs_verify to reject a short or empty component."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "The pin contains no Wayscript reference implementation or vector file to execute."
---

## What the text says

In bip-wayscript.md, lines 169-192 split a non-empty signature for a defined key type into components and verify each with its scheme. For key type 0x40 the signature body is the SHRINCS component, so a one-byte signature 0x01 leaves that component empty. Lines 304-313 list eight required cases.

## The issue

This concerns Wayscript, separate from SHRINCS itself. None of the listed cases gives a defined 0x40 key a non-empty signature whose SHRINCS component is empty or shorter than 548 bytes, and none requires that verification to fail. A vector set meeting only that list leaves the rejection untested.

## Does it matter

An implementation that skips SHRINCS verification when the component is empty, or accepts a short component, would accept an invalid one-byte signature under a 0x40 key where the rules require failure. It would still pass every listed case.

## What would fix it

Require a spend with a 49-byte 0x40 public key and the one-byte signature 0x01, plus one with a 1-to-547-byte SHRINCS component, that must fail. Give the witness enough budget that execution reaches component verification.

## Words I introduce

None.

## Reproduction

Use a leaf script containing the 49-byte public key `40` || 48 zero bytes followed by OP_CHECKSIG: script bytes `31 40` || 48×`00` || `ac`. Put the one-byte signature `01` on the initial witness stack, with any valid leaf script and control block for a P2MR output.

The signature is non-empty, so step 2 charges the SHRINCS component cost: the share of the signature after the hash type byte and fixed components, which here is zero bytes. The witness budget remains positive. In step 3 the defined type has 48-byte key_data, hash type `01` is allowed, and sig_body is empty; because the only component is SHRINCS, the empty body is assigned as an empty SHRINCS signature. Verification under `bitcoin0` must fail because no valid SHRINCS signature is shorter than 548 bytes. A verifier that returns success whenever the SHRINCS component is empty reaches step 5 with a non-empty signature, treats the check as successful and leaves a true stack result.

## Implementation boundary

bip-wayscript.md marks both Reference Implementation and Test Vectors as TK (lines 297-304), so no pinned Wayscript implementation or vector file exists at this commit. The script layout and step ordering follow the pinned text directly; no contributor or upstream code was executed.
