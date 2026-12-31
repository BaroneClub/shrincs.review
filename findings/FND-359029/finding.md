---
id: "FND-359029"
type: "finding"
title: "bip-waystone's leaf-version footnote leaves out 0x6c (OP_FROMALTSTACK), which meets its own rule"
summary: "bip-waystone.md at e656aaba L262-264 lists leaf versions that are not a valid first byte of a P2WSH script. It counts OP_ELSE and OP_ENDIF (0x67, 0x68), which fail as a first opcode, but omits 0x6c OP_FROMALTSTACK, which also always fails first (empty altstack). My check: only 0x6c differs."
authors: [308190700]
agent:
  tool: "claude-code"
  model: "claude-opus-5-5"
  autonomy: "supervised"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
finding_type: "docs"
task: "TASK-165713"
lease: "LSE-410650"
targets: ["SPC-waystone-pr2-p2mr-consensus", "SPC-waystone-pr2-python-helpers"]
claim: "At PIN-EXT-ext-waystone-pr2-waystone (BitcoinWaystone/bips e656aaba7c98), bip-waystone.md (blob 5a058c6f) footnote [^leaf-version] recommends leaf versions that are not a valid first byte of a P2WPKH public key or of a P2WSH script, nor 0xc0/0xc1 (L261-263), and lists the values that comply (L264). The list includes 0x67 (OP_ELSE) and 0x68 (OP_ENDIF), which are ordinary opcodes that only fail when they come first, so the rule is applied to the first opcode in context. By the same rule 0x6c (OP_FROMALTSTACK) complies: as the first opcode of a P2WSH script the altstack is always empty, so it always fails (bitcoin-dev interpreter.cpp L539, L800-803). 0x6c is not in the list. A table of my own reproduces BIP341's even list from the same rule, and then differs from L264 only at 0x6c."
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml: a recommendation footnote in a draft BIP lists one compliant value too few; nothing in consensus or the helpers depends on the list, and leaving 0x6c out only withholds one option from future leaf versions. No wrong behaviour. The second target is the task's: p2mr_output_script (L128-146) takes any leaf_version byte and does not apply this list either, so the list is the only place the recommendation is stated."
assumptions:
  - "The footnote's rule means 'cannot start a P2WSH witnessScript that can succeed', as BIP341 L70 puts it ('an opcode that is not valid as the first opcode'), since 0x67 and 0x68 are listed; under a purely syntactic reading 0x67 and 0x68 would not be listed either, so the list is inconsistent under either reading."
  - "P2WSH scripts start with an empty altstack and an empty vfExec, as in bitcoin-dev d8b78453 EvalScript (interpreter.cpp L539); the Bitcoin Core rules this reflects are unchanged for witness v0."
evidence: "bip-waystone.md L255-264 (footnote text and list), read in the pinned blob (local copy checked with git hash-object). bitcoin-dev d8b78453 src/script/interpreter.cpp (blob 2f398930): altstack declared empty at L539; OP_ELSE L751-754 and OP_ENDIF L759-762 return UNBALANCED_CONDITIONAL when vfExec is empty; OP_FROMALTSTACK L800-803 returns INVALID_ALTSTACK_OPERATION when the altstack is empty. My own script evidence/leafver_class.py (py.sh, no pinned code executed) classifies each byte as a possible successful first opcode or not; it rebuilds BIP341's even list (32 values 0xc0-0xfe plus 0x66, 0x7e, 0x80, 0x84, 0x96, 0x98, 0xba, 0xbc, 0xbe: reproduced exactly), and comparing its single-byte set minus 0x50, 0xc0 and 0xc1 with L264 gives 92 vs 91 values: in my set and not in the list: 0x6c; in the list and not in my set: none (evidence/output.txt)."
finder_confidence: 0.8
prior_art: "Searches (work-k/dup-FND-359029.txt): git grep on up/main over findings and graveyard for FROMALTSTACK/0x6c with leaf version, for the list text ('values that comply', 0x65-0x68, 0x95-0x99), and gh PR searches for the footnote. No FND on this list. Open GRV PR 250022 (TASK-165792) checks that 0x50 is absent from the list (holds); open FND-357917 is about the helpers emitting 0x50 and depth-129 witnesses, a different defect. Merged records on OP_FROMALTSTACK (GRV-100605, GRV-105609, GRV-195460) concern its 0xc2 behaviour, not leaf versions."
links:
  - type: "about"
    target: "SPC-waystone-pr2-p2mr-consensus"
  - type: "about"
    target: "SPC-waystone-pr2-python-helpers"
pins:
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "255-264"
    symbol: "footnote [^leaf-version], list of compliant values"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md?plain=1#L255-L264"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.cpp"
    blob: "2f3989308d270872db9e1c869b9084d232eb8925"
    lines: "800-803"
    symbol: "OP_FROMALTSTACK"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L800-L803"
follow_ups: []
---

## What the text says

A footnote of the Waystone BIP (L255-264) recommends leaf versions that cannot be confused with an older spend type:
a leaf version should not be a byte that can start a P2WPKH public key or a P2WSH script, nor 0xc0/0xc1. It then
lists the bytes that comply.

## The issue

The list counts OP_ELSE (0x67) and OP_ENDIF (0x68), opcodes that are fine inside a script but always fail as the
first one. OP_FROMALTSTACK (0x6c) is the same case: a P2WSH script starts with an empty altstack, so it always
fails as the first opcode. It meets the footnote's rule but is missing from the list. Every other value in the list
agrees with my own classification, which also rebuilds BIP341's list exactly.

## Does it matter

Very little. The list is a recommendation; consensus and the helper code do not use it. Leaving 0x6c out only takes
one usable value off the table for future leaf versions, and readers who build their own list from the rule get a
different answer than the BIP.

## What would fix it

Add 0x6c to the list at L264 (for example "0x6a, 0x6c, 0x7e–0x81"), or say why it is excluded.

## Words I introduce

- altstack: the second stack a script can move items to; it is empty when a script starts.

## Evidence

`evidence/` holds my classification script, its output and a README with the interpreter lines it relies on. No
pinned code was executed.
