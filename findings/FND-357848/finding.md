---
id: "FND-357848"
type: "finding"
title: "bip-wayscript's required test vectors lack a case for the 6,000-byte element cap or large-element opcode rules"
summary: "bip-wayscript.md at 411ae094 fails a script for an initial-stack element over 6,000 bytes and for an opcode other than OP_SIZE or a signature opcode that reads or copies an element over 520 bytes (L201-221). Its required Test Vectors list (L301-313) names no case for either rule."
authors: [308190700]
agent:
  tool: "claude-code"
  model: "claude-opus-5-5"
  autonomy: "supervised"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
finding_type: "vector-gap"
task: "TASK-165151"
lease: "LSE-409369"
targets: ["SPC-waystone-pr1-large-elements"]
claim: "At PIN-EXT-ext-waystone-pr1-wayscript (BitcoinWaystone/bips 411ae09456b2), bip-wayscript.md section 2, Large elements (L201-221), makes an initial-stack element larger than 6,000 bytes fail the script and makes every executed opcode other than OP_SIZE, OP_CHECKSIG, OP_CHECKSIGVERIFY and OP_CHECKSIGADD fail if it reads or copies an element larger than 520 bytes, with a per-opcode table (OP_TUCK top, OP_OVER second, OP_2OVER third and fourth, OP_PICK top and copied, OP_ROLL top, moves allowed). The Test Vectors section (L301-313) lists eight required cases, none of which has an element of 6,000 or 6,001 bytes, an element of 521 bytes, or any opcode applied to a large element, so the required set would not catch an implementation that keeps the 520-byte limit, uses another cap, or allows or forbids the wrong opcodes."
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml: a gap in the specification's required test vectors, with no wrong behaviour in the text itself. Low would need wrong behaviour in a pinned implementation; the pin has no reference implementation (Reference Implementation is TK, L297-299)."
assumptions:
  - "Static reading of bip-wayscript.md (blob bbe36819) at 411ae09456b249a0410ce0a06d2600cd4137f228, the only wayscript file the pin lists; nothing pinned was built or run."
  - "The Test Vectors section is the BIP's list of required cases (L304: 'Test vectors must include:'); the vectors themselves are still TK, so the gap is in that normative list."
  - "This is a separate gap from FND-357790 (same list, hash_type rule): each needs its own added bullets and concerns a different rule."
evidence: "bip-wayscript.md L201-221: 'An element larger than 520 bytes is a large element. An element of the initial stack larger than 6,000 bytes fails the script, in place of the 520-byte limit of BIP342 ... An executed opcode other than OP_SIZE, OP_CHECKSIG, OP_CHECKSIGVERIFY and OP_CHECKSIGADD fails if it reads or copies a large element ... Moving or removing a large element is allowed', then the table of OP_DROP ... OP_DEPTH (none), OP_TUCK, OP_OVER, OP_2OVER, OP_PICK, OP_ROLL and 'any other'. Footnotes size-cap-value (L501), op-size (L517-519) and large-elements (L521-549) give the reasons. L301-313: 'TK. Test vectors must include:' then eight bullets on undefined key types, key type 0x01 without a hash type byte, shared hybrid component keys, reordered hybrid components, a leaf at two depths, annex changes on another input, annex 0x50, and non-P2MR inputs ending in 0x50. grep over the file for 6,000, 6001, 521, large element and OP_SIZE finds no hit inside L301-313."
finder_confidence: 0.85
prior_art: "Searches (work-k/dup-FND-357848.txt): git grep on up/main over findings and graveyard for the pin id PIN-EXT-ext-waystone-pr1-wayscript, the target SPC-waystone-pr1-large-elements and the second target of the task, and for large element and 6,000 on this pin: no record. FND-357790 (filed in the same task, same list) covers the hash_type rule only."
links:
  - type: "about"
    target: "SPC-waystone-pr1-large-elements"
pins:
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "201-221"
    symbol: "Script execution 2: Large elements"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md?plain=1#L201-L221"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "301-313"
    symbol: "Test Vectors: required cases"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md?plain=1#L301-L313"
follow_ups: []
---

## What the text says

Wayscript lets initial-stack elements in a P2MR leaf be up to 6,000 bytes and calls anything over 520 bytes a large
element. A larger initial-stack element fails the script. An executed opcode other than `OP_SIZE` and the three
signature opcodes fails if it reads or copies a large element; moving or dropping one is allowed, and a table gives the
rule per stack opcode (L201-221). The Test Vectors section is TK but lists what vectors must include (L304-313).

## The issue

None of the eight required cases touches either rule: no 6,000-byte element (accepted) or 6,001-byte one (fails), no
521-byte element, and no opcode applied to a large element, neither the allowed ones (`OP_SIZE`, `OP_DROP`, `OP_ROLL`)
nor the failing ones (`OP_DUP`, `OP_EQUAL`, `OP_PICK` copying it). Vectors built to this list would pass an
implementation that keeps the 520-byte limit, uses another cap, or gets the table wrong.

## Does it matter

Only for testing; the rules themselves are clear. But these boundaries and the per-opcode table are where independent
implementations are most likely to differ, and a difference there splits consensus.

## What would fix it

Add required cases: an initial-stack element of exactly 6,000 bytes that succeeds and one of 6,001 bytes that fails; a
521-byte element measured by `OP_SIZE` and moved by `OP_SWAP`, `OP_ROLL` and the altstack opcodes, which succeeds; and
the same element read or copied by `OP_DUP`, `OP_EQUAL`, `OP_TUCK`, `OP_OVER` and `OP_PICK`, which fails.

## Words I introduce

- none beyond the BIP's own *large element*.

## Evidence

Static reading of `bip-wayscript.md` at the pinned commit; the lines are in the front matter. Nothing pinned was built
or run.
