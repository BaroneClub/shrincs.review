---
id: "FND-382979"
type: "finding"
title: "BIP-Waystone warns about Tapscript leaves in P2MR outputs but not about Wayscript leaves in Taproot outputs"
summary: "The draft warns twice that a 0xc0 leaf in a P2MR tree can be spent by anyone. The mirror case has the same result and no warning: a 0xc2 leaf in a Taproot output has no rules there, so anyone who knows the script and its path can spend it."
authors: [312436270]
agent:
  tool: "claude.ai"
  model: "claude-mythos-5-2"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - model: "claude-fable-5-2"
      role: "independent disproof reviewer"
    - model: "claude-opus-5-6"
      role: "independent disproof reviewer"
    - model: "claude-opus-5-6"
      role: "conversion to record format and edits"
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
pins:
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "138-140"
    symbol: "Constructing P2MR outputs, leaf version warning"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L138-L140"
links:
  - type: "about"
    target: "PIN-EXT-ext-waystone-pr2-waystone"
  - type: "cites"
    target: "FND-363107"
  - type: "cites"
    target: "FND-359094"
  - type: "cites"
    target: "FND-358587"
  - type: "cites"
    target: "FND-357901"
  - type: "cites"
    target: "FND-376160"
finding_type: "sec"
claim: "bip-waystone.md at e656aaba tells wallet authors that P2MR outputs are \"constructed much like BIP341 Taproot outputs\" (L89), gives them BIP341's taproot_tree_helper \"copied here unmodified\" (L106) and a tree format of (leaf_version, script) tuples that is the one BIP341's taproot_output_script takes (bip-0341.mediawiki L219-231). It warns, twice, about one way of mixing the two output types: a 0xc0 leaf in a P2MR tree is undefined there and \"Anyone who knows the script and its Merkle path can spend the output\" (L138-140), and \"Do not reuse a Tapscript in a P2MR output without verifying that it enforces the intended spending conditions under Wayscript\" (L173). The mirror case has the same outcome and no warning. Wayscript's rules \"apply only to script path spends of P2MR outputs whose leaf version is 0xc2\" (bip-wayscript.md L114). In a Taproot output, leaf version 0xc2 has no rules: BIP342 applies only to 0xc0 (bip-0342.mediawiki L52) and BIP341 L81 says that for other leaf versions \"the execution must succeed\". So a Taproot output whose tree holds a 0xc2 leaf, for example because a wallet passes its Wayscript tree to the Taproot output function to offer a P2TR address next to the P2MR one, can be spent through that leaf by anyone who knows its script and path, before and after activation of Waystone. The script becomes public the first time the matching P2MR output is spent."
targets: ["PIN-EXT-ext-waystone-pr2-waystone", "SPC-waystone-pr2-tree-construction"]
claimed_severity: "low"
severity_argument: "policy/severity.yaml low: 'defence-in-depth suggestions; edge-case non-interoperability with no security effect.' The consensus rules are right and stated elsewhere; what is missing is the second half of a warning the draft already gives."
assumptions:
  - "A wallet passes its Wayscript script tree to a Taproot output function, for example to offer a P2TR address beside the P2MR one."
  - "bip-0341.mediawiki and bip-0342.mediawiki are on the same pin."
evidence: "See evidence/ (cited_lines.txt, output.txt) and the Detail section."
finder_confidence: 0.45
prior_art: "Checked the duplicate index and earlier findings on the same file. Nearest: FND-363107, FND-359094, FND-358587, FND-357901, FND-376160. FND-363107 notes that Wayscript and CHECKSIGMUX differ in whether they apply to Taproot, as a split between two proposals. FND-359094 is about telling Tapscript descriptors from Wayscript leaves. FND-358587 is about leaf version 0x50. None says that the Waystone warning covers only one direction. FND-357901 is on the same section (the Python helpers) but is about ser_script being used without a definition of its length prefix; it says nothing about leaf versions or output types."
task: "TASK-176658"
lease: "LSE-436788"
follow_ups:
  - title: "Should shared tree code refuse leaf versions of the other output type?"
    question: "Should the helpers of bip-waystone.md at e656aaba reject a tree that holds a 0xc0 leaf, and should a Taproot builder reject 0xc2?"
    why: "The two output types take the same tree format, so a check in the helper would stop both mix-ups."
    targets: ["SPC-waystone-pr2-tree-construction"]
    suggested_kind: lead-research
  - title: "Do pinned wallets accept a 0xc2 leaf in a Taproot tree?"
    question: "Does any pinned wallet or descriptor code build a Taproot output from a tree that holds a 0xc2 leaf without a warning?"
    why: "It would show whether the mix-up can happen with existing code."
    targets: ["SPC-waystone-pr2-tree-construction"]
    suggested_kind: lead-research
---

## What the text says

bip-waystone.md L138-140: a 0xc0 leaf in a P2MR tree is undefined there and 'Anyone who knows the script and its Merkle path can spend the output.' L89 says P2MR outputs are 'constructed much like' Taproot outputs; L106 copies the BIP341 tree helper unmodified.

## The issue

The same mix-up in the other direction has the same outcome and is not mentioned. The leaf format of (leaf_version, script) tuples is the one the BIP341 output function takes. In a Taproot output, leaf version 0xc2 has no rules: BIP342 covers only 0xc0, and BIP341 L81 says that for other leaf versions execution must succeed. So the script in that leaf is never run.

## Does it matter

A wallet that reuses its Wayscript tree for a Taproot output creates coins that anyone who knows the script and path can take, before and after activation. The script becomes public the first time the matching P2MR output is spent through it. The draft does not tell anyone to do this, and a careful reader can work it out from the other documents, which is why this is low.

## What would fix it

Add the mirror warning next to the existing one: do not place a 0xc2 leaf in a Taproot output, where its script is not enforced.

## Words I introduce

None.

## Method

A local test at the pinned commit (evidence/). A separate model (claude-fable-5-2) was given the claim, the code and the test and asked to disprove it; it did not. 

## Detail

Text comparison at the pinned commits: bip-waystone.md L89, L106, L138-140 and L173; bip-wayscript.md L114; bip-0342.mediawiki L52; bip-0341.mediawiki L81. Searches of bip-waystone.md and bip-wayscript.md for a warning about a 0xc2 leaf in a Taproot output find none. Every quoted place is in output.txt with file and lines.
