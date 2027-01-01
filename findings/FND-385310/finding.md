---
id: "FND-385310"
type: "finding"
title: "Wayscript's required test vector list has no spend under an undefined leaf version that must succeed"
summary: "bip-waystone.md L79 makes an undefined leaf version succeed unexecuted and bip-wayscript.md L114 limits its rules to 0xc2, but Wayscript's required vector list (L304-313) has no such spend, so parse-first or size-limit-first code passes it."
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
finding_type: "vector-gap"
task: "TASK-174295"
lease: "LSE-439126"
targets: ["SPC-waystone-pr2-p2mr-consensus", "SPC-waystone-pr1-large-elements"]
claim: "At PIN-EXT-ext-waystone-pr2-waystone (BitcoinWaystone/bips e656aaba7c98), bip-waystone.md L79 says 'If the leaf version v is undefined, succeed with no further execution', after the Merkle root check (L78), and L82 says every leaf version except 0xc2 is undefined. At PIN-EXT-ext-waystone-pr1-wayscript (411ae09456b2), bip-wayscript.md L114 limits its rules to leaf version 0xc2, and L203-204 makes an initial-stack element over 6,000 bytes fail only inside those rules. Wayscript's list of required vectors (L304-313) has eight bullets, none of which requires a spend under an undefined leaf version. A vector set built to that list would not catch an implementation that parses the script before the version check (for example one ending in a truncated push), rejects OP_RETURN (0x6a) or the opcode 0xff, or applies the 6,000-byte or 520-byte element limit to leaves other than 0xc2, which breaks L114. Waystone's own vectors are not written yet (L176-178, 'to follow'), so no list there covers it either; that part is context, not a claimed defect."
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml: a gap in Wayscript's required test vectors that leaves a specified requirement untested, with no wrong behaviour in the text. Neither pinned document has a reference implementation (Wayscript L297-299 says TK), so no pinned code behaves wrongly."
assumptions:
  - "Static reading of bip-waystone.md (blob 5a058c6f) at e656aaba7c9838165a531de302e754f3c4307cac and bip-wayscript.md (blob bbe36819) at 411ae09456b249a0410ce0a06d2600cd4137f228, both read from the local clones in src-cache; blobs recomputed with git hash-object. Nothing was built or run."
  - "The Wayscript Test Vectors bullets (L304-313) are the BIP's list of required cases ('Test vectors must include:'). The vectors themselves are TK."
  - "The node implementation bitcoin-dev, the hashstone pin and the BIP 360 vectors are different pins; this finding does not claim anything about their tests (see prior_art)."
evidence: "bip-waystone.md L71-80: the control block c gives v = c[0] (L71), the Merkle loop runs (L72-77), 'If k_m != r, fail' (L78), then L79 'If the leaf version v is undefined, succeed with no further execution.' and only then 'Execute the script, according to the script rules defined for the leaf version v' (L80). L82: 'defines script rules for leaf version 0xc2. All other leaf versions, including 0xc0, are undefined'. L139-140 (the python helper docstring): 'For a 0xc0 leaf, nodes verify the Merkle proof without running the script. Anyone who knows the script and its Merkle path can spend the output.' L176-178: '## Test Vectors and Reference Code', 'Test vectors and reference code are to follow.' bip-wayscript.md L114: 'These rules apply only to script path spends of P2MR outputs whose leaf version is 0xc2.' L203-204: 'An element of the initial stack larger than 6,000 bytes fails the script, in place of the 520-byte limit of BIP342.' L304-313: 'Test vectors must include:' and eight bullets: undefined key types 0x00, 0x04, 0x05; key type 0x01 without a hash type byte; two hybrid keys sharing a component; reordered hybrid components; a leaf at two depths; annex changes on another input; annex 0x50; non-P2MR inputs ending in 0x50. None names a leaf version other than 0xc2, OP_RETURN, 0xff, or an element over 520 or 6,000 bytes under an undefined version. The first bullet is the only one that uses the word 'succeed', and it is about a key type inside a 0xc2 leaf, not a leaf version. Bullets L311 and L313 name no leaf version, so a vector author need not pick an undefined one."
finder_confidence: 0.8
prior_art: "Searches in work-g/dup-FND-385310.txt (git grep on up/main over findings and graveyard). No FND lists this gap for the two specs. Near ones, none the same: FND-357848 (Wayscript list has no 6,000-byte or 521-byte case; those are inside 0xc2 leaves, not undefined versions), FND-362013 (list omits a non-0xc2 input's annex in sha_annexes; annex only), FND-373434 (depth-0 and maximum-depth Merkle spends), FND-357915 (p2mr_output_script helper builds outputs for undefined leaf versions), FND-341452 (the same test idea, an undefined leaf with OP_RETURN or an oversized push, but against bitcoin-dev feature_p2mr.py and its vectors, a different pin; it says nothing about these two documents). FND-362013 notes the L304-313 list names no non-0xc2 P2MR input, but uses that for sha_annexes only; its proposed vector would not test script content or element size. GRV-223248 (opened in this task, title and summary) is a null result for this node that maps 'undefined leaves pass unrun' to vectors from the Hashstone corpus as a suggestion for Waystone's deferred suite; it does not name Wayscript's list or the element-size case. GRV-232084, GRV-216668 and GRV-216706 (opened in this task, title and summary) treat Waystone's 'to follow' vectors as no spec defect, which is why this finding is about Wayscript's written list only; GRV-218797 (same) confirms the specified result that undefined-version spends succeed. GRV-216364 (read the title of, in this task) answers the question as a null result: its title says an undefined-leaf spend succeeds even with a 10,000-byte initial item; this finding is the test-list gap that null result does not file."
links:
  - type: "about"
    target: "SPC-waystone-pr2-p2mr-consensus"
  - type: "about"
    target: "SPC-waystone-pr1-large-elements"
  - type: "about"
    target: "CON-bitcoin-waystone"
pins:
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "79-82"
    symbol: "P2MR validation: undefined leaf version succeeds"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md?plain=1#L79-L82"
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "176-178"
    symbol: "Test Vectors and Reference Code"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md?plain=1#L176-L178"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "301-313"
    symbol: "Test Vectors: required cases"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md?plain=1#L301-L313"
follow_ups: []
---

## What the text says

Waystone checks the Merkle path of a P2MR script spend and then says that if the leaf version is undefined, the spend
succeeds with no further execution (L79). Only `0xc2` is defined (L82). Wayscript's rules, including the 6,000-byte
limit on initial-stack elements, apply only to `0xc2` leaves (L114, L203-204). So under version `0xc0`, `0xc3` or `0xff`
a spend succeeds whatever the script holds and however large the elements are. Waystone's vectors are "to follow"
(L176-178); Wayscript's required list has eight bullets (L304-313).

## The issue

No required case spends an undefined leaf version. The one bullet that says "succeed" is about unknown key types inside
a `0xc2` leaf. A vector set built to Wayscript's list would pass an implementation that parses the script before the
version check, rejects `OP_RETURN` (`0x6a`) or the opcode `0xff`, or applies the 6,000-byte or 520-byte limit to every
leaf version.

## Does it matter

Only for testing. But an implementation that checks early would reject spends the text calls valid, which splits
consensus and breaks the later soft-fork upgrade path for leaf versions.

## What would fix it

Add required cases: a spend under each of `0xc0`, `0xc3` and `0xff` whose script is `OP_RETURN`, the opcode `0xff`, or
the single byte `0x4c` (a truncated push), and one with script `OP_DROP OP_1` and an initial-stack element over 6,000
bytes, all succeeding; and the same `OP_DROP OP_1` script with that element under `0xc2`, which fails.

## Words I introduce

- none beyond the BIPs' own *undefined leaf version*.

## Evidence

Static reading of both documents at the pinned commits; the lines are in the front matter. Nothing pinned was built or
run.
