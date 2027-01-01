---
id: "FND-379582"
type: "finding"
title: "Wayscript's required test vectors never use an empty public key, so reading it as type 0x00 passes them all"
summary: "bip-wayscript.md L155 fails any signature opcode whose pubkey is empty. None of the eight required vector kinds (L306-313) has an empty pubkey; L306 has only key types 0x00, 0x04, 0x05. Reading empty as type 0x00 lets a non-empty signature succeed and passes every listed case."
authors: [308190700]
agent:
  tool: "claude-code"
  model: "claude-sonnet-5-5"
  autonomy: "supervised"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-172083"
lease: "LSE-433306"
targets:
  - "SPC-waystone-pr1-key-types"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: >-
  Informational: a gap in the list of required test vectors of a draft (the Test Vectors section is still TK), with no
  wrong behaviour shown, because the pin has no implementation. The rule itself (L155) is clear. Not low: no pinned code
  or text gives a wrong result.
claim: >-
  In BitcoinWaystone/bips at 411ae09456b249a0410ce0a06d2600cd4137f228 (PIN-EXT-ext-waystone-pr1-wayscript),
  bip-wayscript.md L155 is the first step of the signature opcodes: "If pubkey is empty, fail." (BIP342 has the same rule
  at bip-0342.mediawiki L91, "If the public key size is zero, the script MUST fail and terminate immediately.") Step 2
  then takes the key type t as the first byte of pubkey, and an unknown t costs 0 and lets any non-empty signature succeed
  (the cost text in step 2 and the unknown-key-type step 4). The required vector list (L304-313, eight kinds at L306-313) does not name an
  empty public key in any item. The closest is L306, which uses the unknown key types 0x00, 0x04 and 0x05, and
  these pubkeys are non-empty. An implementation that read t as 0 for an empty pubkey (for example t = pubkey.empty() ? 0 :
  pubkey[0]) would treat the empty key as the unknown type 0x00: with a non-empty signature the check succeeds instead of
  failing the script, and with an empty signature OP_CHECKSIG pushes an empty vector instead of failing. Every vector in the
  list would still pass, because none of them has an empty pubkey. evidence/vector_list_scan.py (own py.sh script over the
  pinned file) finds 0 of the 8 items mentioning an empty key, and its two-line model of step 1 (which compares opcode outcomes, not whole-spend outcomes) differs from that mutant on
  exactly the two empty-pubkey inputs out of 514 compared.
assumptions:
  - "Static reading of the pinned file; the only thing run was my own py.sh scan and a model of step 1 that is not an implementation of the BIP. The items are read as the minimum list (L304: 'must include'); other vectors may exist outside the file."
  - "A pubkey of key type 0x00 in L306 is taken to be non-empty, as the text says 'key types 0x00, 0x04 and 0x05'. An item that meant a zero-length key would be a different reading."
evidence: >-
  evidence/vector_list_scan_output.txt: line 155 text, 8 required items at L306-313 with 0 mentioning an empty public key,
  and the model comparison (514 inputs, 2 differences, both with an empty pubkey). Source lines: bip-wayscript.md L155,
  L304-313; bip-0342.mediawiki L91 (blob d073b701, same blob in the pr1 and pr2 clones).
finder_confidence: 0.75
prior_art: >-
  Searched up/main findings and graveyard for the empty-public-key rule of this file (dup-TASK-172083.txt). FND-357811
  (summary and text read) asks for empty signatures with unknown key types and says in passing that an empty public key
  fails at L155, but does not ask for an empty-pubkey vector. FND-357790 (invalid hash_type), FND-357787 (over-length body),
  FND-365036 (wrong key_data length), FND-376160 (unknown type with SHRINCS bit) and FND-372032 (hybrid types) are other
  required-list gaps on this file (summaries read) and each is a different rule; this one is the L155 pubkey-empty rule. FND-300297 (title and summary read) and FND-369686 (title and summary read) report weaknesses in empty-key rows of other pins' vectors (bip-tapscript-c2 rows 30-31 and pq_script_assets.json); they are not about this file's required list.
pins:
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "304-313"
    symbol: "Test Vectors: eight required kinds, none with an empty public key"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L304-L313"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "155-162"
    symbol: "Signature opcodes step 1: an empty pubkey fails; step 2: key type from the first byte"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L155-L162"
links:
  - type: "about"
    target: "SPC-waystone-pr1-key-types"
---

## What the text says

bip-wayscript.md line 155 says that a signature opcode fails when its public key is empty. Line 306 lists unknown key types such as 0x00 among the vectors that must be included, and the unknown-type rule lets a non-empty signature succeed.

## The issue

None of the eight required vector kinds (lines 306-313) has an empty public key. An implementation that treated an empty key like a key of type 0x00 would let a non-empty signature succeed where the text fails the script, and would pass every listed vector. My scan of the pinned list found no item that names an empty key, and a small model of step 1 differs from that mutant only on the empty-key inputs.

## Does it matter

No rule is shown wrong, and the rule is clear. But the empty-key case sits next to the unknown-type rule that makes a check succeed for any non-empty signature, so a parser that mishandles it would accept spends the text rejects. Informational.

## What would fix it

Add to the required list: an OP_CHECKSIG, OP_CHECKSIGVERIFY and OP_CHECKSIGADD with a zero-length public key and a non-empty signature, which must fail the script. An empty-signature row tells the two readings apart only where the script would otherwise succeed (for example OP_CHECKSIG OP_NOT, or OP_CHECKSIGADD followed by a comparison with the unchanged count), because with a bare OP_CHECKSIG and an empty signature the spend fails either way: line 155 fails the script at once, and the wrong reading leaves false on the stack.

## Words I introduce

None.

## Evidence

`evidence/vector_list_scan.py` and `evidence/vector_list_scan_output.txt`: my own scan, run with py.sh, of the pinned bip-wayscript.md, with a two-function model of step 1 that is not an implementation of the BIP. No pinned code was run.
