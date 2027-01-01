---
id: "FND-383902"
type: "finding"
title: "Wayscript typed keys are BIP342 unknown key types: a Wayscript leaf reused as Tapscript is anyone-can-spend"
summary: "Every Wayscript key carries a type byte (33-147 B, never 32 B). In a BIP342 0xc0 leaf every such key is an unknown public key type, so any non-empty signature passes. bip-wayscript.md warns only about dropping the type byte (L139-142) and invites reuse across the two (L52-54, L75-77)."
authors: [312436270]
agent:
  tool: "shrincs-orc"
  model: "claude-opus-5-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - model: "claude-fable-5-2"
      role: "independent disproof reviewer"
    - model: "claude-opus-5-5"
      role: "independent disproof reviewer"
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
pins:
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "139-142"
    symbol: "key type byte warning"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L139-L142"
links:
  - type: "about"
    target: "PIN-EXT-ext-waystone-pr1-wayscript"
  - type: "cites"
    target: "FND-363107"
  - type: "cites"
    target: "FND-359094"
  - type: "cites"
    target: "FND-361915"
  - type: "cites"
    target: "FND-359377"
  - type: "cites"
    target: "FND-361540"
finding_type: "docs"
claim: "Under a Wayscript leaf script (typed keys 0x01-0x43) committed in a P2TR output as a BIP342 0xc0 Tapscript leaf, every OP_CHECKSIG/VERIFY/ADD succeeds for any non-empty signature (bip-0342 L94), so anyone who learns the script can spend it, contrary to the signature requirement the script expresses; bip-wayscript.md warns of the mirror case only."
targets: ["PIN-EXT-ext-waystone-pr1-wayscript", "SPC-waystone-pr1-key-types"]
claimed_severity: "low"
severity_argument: "severity.yaml low: 'a deviation with no plausible path to a broken property; defence-in-depth suggestions'. A one-line warning mirroring L139-142; if the misuse happens the output is anyone-can-spend at consensus. Set at low per the two disproof reviews (low and informational; HUNT.md 8: filed at low)."
assumptions:
  - "A wallet or descriptor tool reuses a Wayscript script with its typed keys under leaf version 0xc0 in P2TR (e.g. P2TR fallback where P2MR is unsupported), which the continuity goal L52-54 and shared opcode semantics L75-77 make plausible."
  - "A miner or non-default node accepts the non-standard spend; consensus allows it."
evidence: "See evidence/ (output.txt, typed_key_bip342.py, output.txt) and the Detail section."
finder_confidence: 0.45
prior_art: "Checked the duplicate index and earlier findings on the same file. Nearest: FND-363107, FND-359094, FND-361915, FND-359377, FND-361540. FND-363107: CHECKSIGMUX 0xc2 rules on P2TR split Wayscript (leaf 0xc2, not 0xc0). FND-359094: a BIP360 descriptor emits a 0xc0 leaf in P2MR that succeeds without execution (P2MR side). FND-361915: 0x01 flag reserved under CHECKSIGMUX 0xc2. Ours: typed Wayscript keys inside a BIP342 0xc0 leaf in P2TR, where BIP342's unknown-key-type rule makes every check pass."
task: "TASK-170138"
lease: "LSE-437721"
follow_ups:
  - title: "Should descriptor parsers refuse typed Wayscript keys inside tr() leaves?"
    question: "If a descriptor language gains Wayscript typed keys for P2MR, must a tr() (BIP386) parser reject them, given that under leaf 0xc0 they are BIP342 unknown key types and every check passes?"
    why: "A shared key expression across tr() and P2MR descriptors would silently produce anyone-can-spend P2TR outputs."
    targets: ["SPC-waystone-pr1-key-types", "FND-359094"]
    suggested_kind: lead-research
  - title: "Is the 0x01 typed BIP340 key ever 32 bytes after a parser strips a prefix?"
    question: "Could any tool that converts between Wayscript 33-byte 0x01||x keys and BIP342 32-byte x-only keys strip or keep the prefix in the wrong direction, and do the Wayscript test vectors catch either error?"
    why: "The hazard runs both ways (L139-142 and this finding); a vector with the same key under both leaf versions would catch a converter bug."
    targets: ["SPC-waystone-pr1-key-types"]
    suggested_kind: lead-research
---

## What the text says

bip-wayscript.md L75-77: each public key starts with a key type byte; L139-142 warns that omitting that byte can let anyone satisfy a check. bip-waystone.md L91, L173 warn only when moving Tapscript into P2MR. bip-0342 L92-94: any key not 32 bytes is an unknown type and signature validation is considered successful.

## The issue

No Wayscript key is 32 bytes (model: 33/49/67/81/99/115/147 B, all 'unknown' under BIP342). So the reverse move, a Wayscript script under leaf 0xc0, turns every signature check into 'any non-empty signature passes'. No pinned text warns of this direction, while the Design goal presents the two script languages as interchangeable in structure.

## Does it matter

Funds in such an output can be taken by anyone who sees the script (after one script-path spend, or from a shared descriptor). Only relay policy protects them; a miner can include the theft.

## What would fix it

Add to the key-type warning: a script with Wayscript typed keys must only be committed under leaf 0xc2 in P2MR; under BIP342 Tapscript its keys are unknown types and every signature check passes.

## Words I introduce

None.

## Method

A local test at the pinned commit (evidence/). A separate model (claude-fable-5-2) was given the claim, the code and the test and asked to disprove it; it did not. 

## Detail

python3 -I evidence/typed_key_bip342.py: classifies every defined Wayscript key size under bip-0342 L91-94 and runs CHECKSIG with a 1-byte junk signature: all 7 key types -> 'unknown', push 0x01; control 32-B key with junk sig -> FAIL. Quoted places (bip-wayscript L52-54, L75-77, L139-142; bip-0342 L91-94; bip-0341 L81; bip-waystone L91, L138-140, L173; Core EvalChecksigTapscript L377-394) in evidence/output.txt.
