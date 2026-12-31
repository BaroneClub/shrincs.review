---
id: "FND-358616"
type: "finding"
title: "bip-waystone.md copies BIP341's taproot_tree_helper but omits the ser_script it calls and never names it"
summary: "bip-waystone.md at e656aaba says p2mr_output_script relies on tagged_hash and taproot_tree_helper, copied in (L105-126). taproot_tree_helper calls ser_script (L118), which the page never defines or names; BIP341 defines it in prose (L204). Run as given in a sandbox: NameError at L118."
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
finding_type: "docs"
task: "TASK-165501"
lease: "LSE-410233"
targets: ["SPC-waystone-pr2-python-helpers"]
claim: "At PIN-EXT-ext-waystone-pr2-waystone (BitcoinWaystone/bips e656aaba7c98), bip-waystone.md (blob 5a058c6f) says its Python algorithms rely on tagged_hash from BIP340 and taproot_tree_helper from BIP341, copied here unmodified (L105-106). The copied taproot_tree_helper calls ser_script (L118), which no block defines and the text never names, while BIP341 defines it in the sentence before its own copy of the function (bip-0341.mediawiki L204: a function that prefixes its input with a CompactSize-encoded length). Executed in order in a clean interpreter, p2mr_output_script raises NameError for ser_script at L118. A secondary, trivial point in the same blocks: hashlib (L110-111) is not imported either, as in BIP340 and BIP341 themselves."
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml: a documentation defect in a pinned spec's reference code with no wrong behaviour; the failure is a loud NameError. The encoding is recoverable from the page's own rule at L72 and from the linked BIP341, so the effect is only that the listed dependencies are incomplete and the code does not run as given; low would need wrong behaviour. The missing hashlib import alone would be trivial and is not the basis of this finding."
assumptions:
  - "bip-waystone.md was fetched from raw.githubusercontent.com at commit e656aaba7c9838165a531de302e754f3c4307cac and matches the pinned blob 5a058c6f8b4cdf093ff60449e61e902018ba35cd (git hash-object); a read-only copy is in src-cache/ext-waystone-pr2-waystone."
  - "The snippets are offered as runnable Python3 algorithms (L100: 'can be created and spent using the Python3 algorithms below'). BIP340 and BIP341 snippets also omit the import of hashlib; the ser_script gap is specific to this copy, since BIP341 defines it in its text."
evidence: "bip-waystone.md L72 states the leaf hash with compact_size(size of s), so the encoding itself is given elsewhere on the page. Sandbox run (agent-tools/sbx.sh: no network, source read-only at /src): python3 -I /work/run.py, my own harness in evidence/run.py, which extracts the four python blocks (first code lines 109, 115, 129, 152), executes them in order with their original line numbers and calls tagged_hash('TapLeaf', b'') and p2mr_output_script((0xc2, bytes([0x51]))). Output (evidence/output.txt): 'import hashlib anywhere: False'; NameError name 'hashlib' is not defined at bip-waystone.md line 110; NameError name 'ser_script' is not defined at line 118, also after hashlib is supplied. Static reading: L104-106 dependency sentence, L108-126 the two copied functions, bip-0341.mediawiki L204 (ser_script definition) at the same repository."
finder_confidence: 0.9
prior_art: "Searches (work-k/dup-FND-358616.txt): git grep on up/main over findings and graveyard for the target SPC-waystone-pr2-python-helpers, the pin id and bip-waystone.md found no record. ser_script records mentioning hashlib, tagged_hash or p2mr_output_script: GRV-128306 found that bip-0360.mediawiki defines neither tagged_hash nor ser_script and takes both from BIP 341; that is a null result on a different document whose text points to BIP 341 for them, while bip-waystone names its dependencies explicitly and leaves ser_script out. FND-191064 (BIP 360 tapleaf_hash leaf-version truncation) and FND-031478 (CHECKSIGMUX) are different defects."
links:
  - type: "about"
    target: "SPC-waystone-pr2-python-helpers"
  - type: "cites"
    target: "GRV-128306"
pins:
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "104-126"
    symbol: "tagged_hash and taproot_tree_helper snippets and their dependency sentence"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md?plain=1#L104-L126"
follow_ups: []
---

## What the text says

Waystone's BIP gives Python functions to build a P2MR output script and its spending witness. It says they rely on
`tagged_hash` from BIP340 and `taproot_tree_helper` from BIP341, and copies both into the page unmodified (L100-126).

## The issue

The copied `taproot_tree_helper` calls `ser_script` (L118), which the page neither defines nor names as a dependency.
BIP341 defines it in a sentence just before its own copy of the function: it prefixes the script with its
CompactSize length. That sentence was not carried over, so the page's dependency list is incomplete and running the
blocks stops with a NameError at line 118. (The blocks also never import `hashlib`, as in BIP340 and BIP341 themselves;
that alone is trivial.)

## Does it matter

Only a little. The error is loud, and the encoding can be recovered: the page's own rules give the leaf hash with the
CompactSize length (L72), and BIP341, which L106 links, defines `ser_script`. The defect is that the page lists its
dependencies and that list is incomplete, so the code it presents does not run as given.

## What would fix it

Add `ser_script` to the dependency sentence at L105-106, or carry over BIP341's sentence defining it (or a two-line
definition), and add `import hashlib` to the first block.

## Words I introduce

- none.

## Evidence

`evidence/` holds my harness (`run.py`), its output and the sandbox command. It executed only the four Python blocks of
the pinned file, inside sbx.sh, with no network.
