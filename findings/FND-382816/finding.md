---
id: "FND-382816"
type: "finding"
title: "BIP-Waystone copies the BIP341 annex rule but drops its warning that an annex can cause permanent fund loss"
summary: "bip-waystone.md L67 takes over the annex rule but not the BIP341 note that the field is reserved and that users should not include one. bip-wayscript.md then signs annexes and asks for test vectors with them. Neither text says the field is reserved or unsafe to use."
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
    lines: "65-67"
    symbol: "Script validation rules, annex"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L65-L67"
links:
  - type: "about"
    target: "PIN-EXT-ext-waystone-pr2-waystone"
  - type: "cites"
    target: "FND-364479"
  - type: "cites"
    target: "FND-362045"
  - type: "cites"
    target: "FND-358587"
  - type: "cites"
    target: "FND-376160"
  - type: "cites"
    target: "FND-360252"
finding_type: "sec"
claim: "In BitcoinWaystone/bips at e656aaba, bip-waystone.md L67 takes the annex rule of BIP341 for P2MR inputs (\"this top element is called annex a and is removed from the witness stack\"). BIP341 attaches two things to that rule at bip-0341.mediawiki L63, which is on the same pin's path list: a footnote that states the purpose of the annex and warns \"Until the meaning of this field is defined by another softfork, users SHOULD NOT include annex in transactions, or it may lead to PERMANENT FUND LOSS\", and the sentence \"The annex (or the lack of thereof) is always covered by the signature and contributes to transaction weight, but is otherwise ignored during taproot validation.\" Waystone carries over neither. Its three mentions of the annex (L67, L80, L259) only define it and remove it; nothing in the specification, the wallet guidance (L84-104) or the rationale says that the field is reserved, what it is for, or that it should be left out. bip-wayscript.md at 411ae094 then treats annexes as a normal part of P2MR spends: it commits to them in the signature message (L234-241, L253-258), reasons about their effect on weight and feerate (L596-603) and requires test vectors with annexes (L311-313), again without any warning. A reader of the two documents is told how an annex is recognised and signed and is not told that putting one in a transaction is unsafe until a soft fork gives it a meaning."
targets: ["PIN-EXT-ext-waystone-pr2-waystone", "SPC-waystone-pr2-p2mr-consensus"]
claimed_severity: "low"
severity_argument: "policy/severity.yaml low: 'A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect.' The missing text is a guard for users: the loss needs a voluntary annex on a transaction that cannot be signed again and a later soft fork."
assumptions:
  - "The annex keeps the role BIP341 gives it: reserved for a later soft fork."
  - "bip-0341.mediawiki is on the same pin."
evidence: "See evidence/ (cited_lines.txt, output.txt) and the Detail section."
finder_confidence: 0.50
prior_art: "Checked the duplicate index and earlier findings on the same file. Nearest: FND-364479, FND-362045, FND-358587, FND-376160, FND-360252. FND-364479 (low) is nearest: third parties can add or change an annex on an unsigned co-input under one hash type. Its remedy overlaps, but its cause is malleability; here the cause is a warning dropped from the copied rule, with no third party. FND-362045 and FND-358587 are about other annex rules."
task: "TASK-167813"
lease: "LSE-436621"
follow_ups:
  - title: "What limits the size of a P2MR annex?"
    question: "Does any rule in bip-waystone.md at e656aaba or bip-wayscript.md at 411ae094 limit the size of an annex?"
    why: "It is not part of the initial stack, so the 6,000-byte element limit does not apply to it."
    targets: ["SPC-waystone-pr2-p2mr-consensus"]
    suggested_kind: lead-research
  - title: "Is the sentence on what the annex does missing on purpose?"
    question: "BIP341 and BIP360 say the annex is always covered by the signature and otherwise ignored. Is its absence from bip-waystone.md at e656aaba intended?"
    why: "For some spends the annex is not covered, so a correct statement is needed."
    targets: ["SPC-waystone-pr2-p2mr-consensus"]
    suggested_kind: lead-research
---

## What the text says

bip-waystone.md L67: 'this top element is called annex a and is removed from the witness stack.' BIP341 attaches a note to the same rule: until a soft fork defines the field, users SHOULD NOT include an annex, 'or it may lead to PERMANENT FUND LOSS'.

## The issue

The draft restates the rule in full but leaves out that note. Its three mentions of the annex only define and remove it. The wallet guidance does not mention it. bip-wayscript.md treats annexes as a normal part of a spend: it signs them, discusses their weight and requires vectors with them. Neither text says the field is reserved, what it is for, or that it should be left out.

## Does it matter

A transaction signed today with an annex, such as a pre-signed recovery whose keys are then destroyed, could become invalid if a later soft fork gives the field a meaning its bytes do not meet. The funds would be lost. BIP341 answers this with the warning. This is a gap in guidance, not a wrong consensus rule, and it needs a future change to cause harm.

## What would fix it

Carry over the purpose of the annex and the SHOULD NOT note next to the rule, and repeat it in the wallet guidance.

## Words I introduce

None.

## Method

A local test at the pinned commit (evidence/). A separate model (claude-fable-5-2) was given the claim, the code and the test and asked to disprove it; it did not. 

## Detail

Text comparison at the pinned commits. grep -n -i annex bip-waystone.md gives three lines (67, 80, 259), none a warning. grep -n -i "should not\|must not\|reserved" in both texts gives no line about the annex. bip-0341.mediawiki L63 holds the note. Every quoted place is in output.txt with file and lines.
