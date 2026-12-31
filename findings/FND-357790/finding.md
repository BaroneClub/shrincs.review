---
id: "FND-357790"
type: "finding"
title: "bip-wayscript's required test vector list has no case for an invalid hash_type byte such as 0x00 or 0x04"
summary: "bip-wayscript.md at 411ae094 makes a signature for a defined key type fail when its last byte is not 0x01-0x03 or 0x81-0x83, or is SINGLE with no matching output (L171-175). Its Test Vectors list (L301-313) names eight required cases and none of them exercises this reject rule."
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
targets: ["SPC-waystone-pr1-large-elements", "SPC-waystone-pr1-script-exec-budget"]
claim: "At PIN-EXT-ext-waystone-pr1-wayscript (BitcoinWaystone/bips 411ae09456b2), bip-wayscript.md step 3 of the signature opcodes (L171-175) fails a non-empty signature for a defined key type whose last byte hash_type is not one of 0x01, 0x02, 0x03, 0x81, 0x82, 0x83, or whose hash_type & 3 is SIGHASH_SINGLE with no output at the input's index. The Test Vectors section (L301-313) says what the vectors must include and lists eight cases; none has a signature ending in a disallowed hash_type (0x00, 0x04, 0x80, 0x84 or any other) or a SIGHASH_SINGLE signature without a matching output, so the required set would not catch an implementation that accepts these."
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml: a gap in the specification's required test vectors, with no wrong behaviour in the text itself. Step 3 states the rule clearly. Low would need wrong behaviour in a pinned implementation; the pin has no reference implementation (Reference Implementation is TK, L297-299), so none is shown."
assumptions:
  - "Static reading of bip-wayscript.md (blob bbe36819) at 411ae09456b249a0410ce0a06d2600cd4137f228, the only wayscript file the pin lists; nothing pinned was built or run."
  - "The Test Vectors section is the BIP's list of required cases (L304: 'Test vectors must include:'); the vectors themselves are still TK, so the gap is in that normative list."
  - "BIP341 already rejects an explicit 0x00 and undefined hash types for 65-byte secp256k1 signatures, and required bullet L307 incidentally catches the implicit 64-byte SIGHASH_DEFAULT; the uncovered cases are explicit disallowed bytes on the new variable-length SHRINCS and secp521r1 paths and SIGHASH_SINGLE without an output. This is why the gap matters, not a shown defect."
evidence: "bip-wayscript.md L169-175: 'Let hash_type be the last byte of sig ... If hash_type is not one of 0x01, 0x02, 0x03, 0x81, 0x82, 0x83, or if hash_type & 3 is SIGHASH_SINGLE and the transaction has no output with the same index as the input, fail.' This check comes before the signature message m (L176), the component split (L177-183) and every Verify or shrincs_verify call (L187-192), and 'fail' terminates execution (L146-148). L301-313: 'TK. Test vectors must include:' followed by eight bullets: undefined key types 0x00, 0x04, 0x05 (L306, key types, not hash types); key type 0x01 with no hash type byte or a BIP342 key_version 0x00 message (L307); shared first component key (L308); reordered hybrid components (L309); leaf at two depths (L310); annex changes on another input (L311); annex 0x50 (L312); non-P2MR inputs ending in 0x50 (L313). None names a disallowed hash_type byte or SIGHASH_SINGLE without an output. Footnote sighash-default (L445-448) explains that 0x00 is barred on purpose. Own python3 -I check (py.sh): for a minimal spend [6000-byte sig, script, 1-byte control], the step-2 budget is 6058 for key type 0x40 (cost 5999, 59 left) and 6042 for 0x01 (cost 50), so a 6000-byte signature reaches the hash_type check in step 3; 250 of the 256 byte values are disallowed."
finder_confidence: 0.85
prior_art: "Searches (work-k/dup-TASK-165151.txt): git grep on up/main over findings and graveyard for the pin id PIN-EXT-ext-waystone-pr1-wayscript, for the targets SPC-waystone-pr1-large-elements and SPC-waystone-pr1-script-exec-budget, and for hash_type or sighash among records on this pin: no record. The pin is new (2026-12-30). No earlier finding or null result covers the wayscript test vector list."
links:
  - type: "about"
    target: "SPC-waystone-pr1-large-elements"
  - type: "about"
    target: "SPC-waystone-pr1-script-exec-budget"
pins:
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "169-176"
    symbol: "Signature opcodes step 3: hash_type check"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md?plain=1#L169-L176"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "301-313"
    symbol: "Test Vectors: required cases"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md?plain=1#L301-L313"
follow_ups: []
---

## What the text says

For a defined key type with a non-empty signature, step 3 of the signature opcodes takes the last byte as `hash_type`
and fails the script unless it is `0x01`, `0x02`, `0x03`, `0x81`, `0x82` or `0x83`, or if it is `SIGHASH_SINGLE` with no
output at the input's index (L171-175). This comes before the message *m* and any verification. The Test Vectors section
is TK but lists what vectors must include (L304-313).

## The issue

None of the eight required cases tests this rule: no signature ending in `0x00`, `0x04`, `0x80`, `0x84` or another
disallowed value, and no `SIGHASH_SINGLE` without a matching output. The `0x00` and `0x04` in L306 are key types. So the
task's answer is yes by the text (a 6,000-byte signature ending in `0x00` or `0x04` fails at step 3, before *m* or
`shrincs_verify`), but no required vector checks it.

## Does it matter

Only for testing; the rule is clear. Reused BIP341 code already rejects an explicit `0x00` on a 65-byte secp256k1
signature, so the risk is mainly the new variable-length SHRINCS and secp521r1 paths, where no required case checks it.

## What would fix it

Add required cases: a defined key type (for example `0x01` and `0x40`) with a signature ending in `0x00`, `0x04`,
`0x80` or `0x84`, which fails; and `SIGHASH_SINGLE` (`0x03`, `0x83`) at an input with no matching output, which fails.

## Words I introduce

- *disallowed hash_type*: a last signature byte other than `0x01`, `0x02`, `0x03`, `0x81`, `0x82` or `0x83`.

## Evidence

All of it is static reading of `bip-wayscript.md` at the pinned commit; the line numbers are in the front matter. The
only computation was my own Python over the budget formula in step 2: for a spend with a 6,000-byte signature, a
one-key script and a one-byte control block, the budget is 6,058 for key type `0x40` (cost 5,999) and 6,042 for `0x01`
(cost 50), so the budget step does not fail first and the hash type check is reached. Nothing pinned was built or run.
