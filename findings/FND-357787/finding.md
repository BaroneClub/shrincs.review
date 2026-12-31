---
id: "FND-357787"
type: "finding"
title: "Wayscript required test-vector list has no over-length signature body case for a defined key type"
summary: "At bip-wayscript 411ae09, step 1.3 (L178-180) fails a sig_body longer than the fixed size when no SHRINCS component is present, but the Test Vectors list (L301-313) has no case with a valid 64-byte signature plus extra bytes, so ignoring trailing bytes passes it."
authors: [308190700]
agent:
  tool: "claude-code"
  model: "claude-sonnet-5-5"
  autonomy: "supervised"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
finding_type: "vector-gap"
task: "TASK-165149"
lease: "LSE-409366"
targets: ["SPC-waystone-pr1-script-exec-budget"]
claim: "At PIN-EXT-ext-waystone-pr1-wayscript (BitcoinWaystone/bips bip-wayscript at 411ae094), script execution step 1.3 (bip-wayscript.md L178-180) fails a signature whose sig_body is longer than the sum of the fixed component signature sizes when the key type has no SHRINCS component (64 bytes for 0x01). The Test Vectors section (L301-313) lists eight required groups, and none has a sig_body longer than the key type allows; the 'no hash type byte' group (L307) gives a body that is too short. An implementation that ignores or truncates bytes past the fixed size, accepting a valid 64-byte signature followed by padding and an allowed hash type byte, would therefore pass every listed vector. That behaviour would also make the witness malleable, against the non-malleability goal at L62-64."
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml: a vector or test gap in a draft BIP whose Test Vectors and Reference Implementation sections are both still TK. No wrong behaviour is shown, because no implementation exists at the pin; the text of the rules is consistent."
assumptions:
  - "Static reading of bip-wayscript.md at commit 411ae09456b249a0410ce0a06d2600cd4137f228 (blob bbe36819e707c2c717e83e26086d982b05427224); the pin is a prose BIP and the repository has no implementation or vector file for it (Reference Implementation L297-299 is TK)."
  - "The Test Vectors list is introduced as vectors that 'must include' these items. I read it as a minimum, not as an exhaustive list, so the gap is that the minimum omits these cases, not that the final vector file will."
  - "The model in evidence/model_step13.py is my own transcription of L150-207 and L203-207 for key type 0x01; it is not an implementation of the BIP and is not run against any pinned code."
evidence: "bip-wayscript.md L301-313 lists eight vector groups: undefined key types that succeed; key type 0x01 with no hash type byte or a key_version 0x00 message; two hybrid keys sharing a first component; hybrid components in another order; a leaf at two depths; annex changes on other P2MR inputs; a single-byte 0x50 annex; non-P2MR inputs ending in a 0x50 element. The no-hash-type-byte case gives a 63-byte body (too short) and the reordered-component case keeps the total length, so neither reaches the 'longer than' branch at L178-180. evidence/model_step13.py (python3 -I via py.sh, my own transcription of the rules for key type 0x01, not pinned code) gives: element length 65 reaches BIP340 verification, 66 to 6,000 fail at step 1.3 as too long, 6,001 fails the initial-stack cap; its witness size omits the script and control block, so its budget figures are lower bounds. Nothing from the pin was executed."
finder_confidence: 0.55
prior_art: "Searched findings and graveyard on up/main (dup-FND-357787.txt; queries waystone-pr1, wayscript, SPC-waystone, bitcoin-waystone): no finding mentions this file or target (some GRV records mention the Waystone proposal generally); FND-315806 is the same kind of gap for the P-521 Schnorr verifier in another spec. Near findings on other artifacts: FND-187440 (6,000/6,001-byte push in Hashstone P2MR vectors), FND-187340, FND-091558, FND-186986. A sibling runner draft (FND-357848, not on up/main when checked) covers the cap and large-element opcode rules on the same list; this finding covers only the over-length check."
links:
  - type: "about"
    target: "SPC-waystone-pr1-script-exec-budget"
pins:
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "301-313"
    symbol: "Test Vectors"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L301-L313"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "150-185"
    symbol: "Script execution: signature opcodes"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L150-L185"
follow_ups: []
---

## What the text says

Step 1.3 of Wayscript script execution (L178-180) fails a signature whose `sig_body`, the signature minus its hash type
byte, is shorter than the fixed component sizes, or longer when the key type has no SHRINCS component. For key type
`0x01` the body must be exactly 64 bytes. The Test Vectors section (L301-313) is still `TK.` and lists eight groups it
must include.

## The issue

None of the eight groups has a body longer than the key type allows. The "no hash type byte" case gives a 63-byte body,
and the reordered-component case keeps the total length. So an implementation that ignores bytes past the fixed size
would pass every listed vector while accepting a witness a correct one rejects. Only a vector whose first 64 body bytes
are a valid signature, followed by extra bytes and an allowed hash type byte, separates the two.

## Does it matter

Mildly. Ignored trailing bytes would let a third party change the witness without invalidating the signature, against
the non-malleability goal (L62-64). No wrong behaviour is claimed: there is no implementation at the pin.

## What would fix it

Add vectors for key type `0x01` with a valid 64-byte BIP340 signature followed by 1, 455 and 5,935 extra bytes and an
allowed hash type byte (all fail at step 1.3), and the same for a hybrid type without SHRINCS such as `0x03`.

## Words I introduce

- **Trailing bytes**: bytes of a signature body after the key type's fixed signature size.
