---
id: "FND-391862"
type: "finding"
title: "Wayscript's required test vector list has no leaf script of 253 bytes or more (CompactSize in k_0)"
summary: "bip-wayscript.md binds every signature to k_0 = hash_TapLeaf(v || compact_size(|s|) || s) (L276-278, BIP-Waystone L72), but no bullet of the Test Vectors list (L304-313) needs a script of 253+ bytes, so a one-byte length prefix passes."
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
task: "TASK-178326"
lease: "LSE-445858"
targets: ["SPC-waystone-pr1-hybrid-combiner"]
claim: "At PIN-EXT-ext-waystone-pr1-wayscript (BitcoinWaystone/bips 411ae09456b2), the signature message of bip-wayscript.md contains leaf_path_hash = hash_TapLeafPath(tapleaf_hash || merkle_path) (L276-278), where tapleaf_hash is the leaf hash k_0 of BIP-Waystone, which BIP-Waystone (PIN-EXT-ext-waystone-pr2-waystone, bip-waystone.md L72) defines as hash_TapLeaf(v || compact_size(size of s) || s). compact_size is one byte for a script of up to 252 bytes, 0xfd plus two bytes for 253 to 65,535 bytes, and 0xfe plus four bytes from 65,536. The Test Vectors list (L304-313, 'Test vectors must include:') has eight bullets and none asks for a leaf script of a particular length, let alone 252, 253, 65,535 or 65,536 bytes. A vector set that meets every bullet can therefore use only scripts of at most 252 bytes, and on such a set a one-byte length that truncates (wrong from 253), a switch to the three-byte form one length too late (wrong only at 253), a missing five-byte form (wrong from 65,536) all go unnoticed; a switch one length too early (wrong only at 252) is also not required to be caught."
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml: a gap in a required test vector list that leaves a specified framing rule untested, with no wrong behaviour in the text. BIP-Waystone's own Test Vectors section (L176-178) only says vectors are to follow, so a reviewer may place the case there; Wayscript signatures commit to k_0, so the Wayscript list is a fair target too. The pinned document has no reference implementation (L297-299, TK), so no pinned code behaves wrongly."
assumptions:
  - "Static reading of bip-wayscript.md (blob bbe36819) at 411ae09456b249a0410ce0a06d2600cd4137f228 and of bip-waystone.md (blob 5a058c6f) at e656aaba7c9838165a531de302e754f3c4307cac, both from the local clones in src-cache."
  - "The bullets at L304-313 are the BIP's list of required cases ('Test vectors must include:'); the vectors themselves are TK. A vector author could add a long script anyway, but the list does not ask for it."
  - "evidence/model.py is my own model of the length prefix and of four wrong prefixes, not pinned code; it is not a runner receipt."
evidence: "bip-wayscript.md L276-278: 'leaf_path_hash (32): hash_TapLeafPath(tapleaf_hash || merkle_path), where tapleaf_hash is the leaf hash k_0 of BIP-Waystone and merkle_path is the control block after its first byte.' L236 says leaf_path_hash takes the place of tapleaf_hash. bip-waystone.md L72 (pr2 pin): 'Let k_0 = hash_TapLeaf(v || compact_size(size of s) || s); also call it the leaf hash.' bip-wayscript.md L304-313: 'Test vectors must include:' then eight bullets: undefined key types 0x00, 0x04, 0x05; key type 0x01 without a hash type byte or with the BIP342 message; two hybrid keys sharing a component; hybrid components in another order; a leaf at two depths; annex changes on other P2MR inputs; a single-byte 0x50 annex; P2TR, P2A and other outputs whose last witness element starts with 0x50. None states a script length. bip-0342.mediawiki L128 (pinned with Wayscript): the 10,000-byte script limit does not apply to tapscript; size is bounded only by block weight, so scripts of 253, 65,535 and 65,536 bytes are all valid leaves. evidence/model.py (py.sh, my own model) gives compact_size 0xfc for 252, 0xfdfd00 for 253, 0xfdffff for 65,535 and 0xfe00000100 for 65,536. Over lengths 0 to 70,000 it finds: a one-byte length prefix (len & 0xff, which truncates) differs from the text at 69,748 lengths, the lowest being 253 and none at 252 or below; a threshold one off at 252 differs at one length (252); one off at 65,535 differs at one length (65,535); a missing 0xfe form differs at 4,465 lengths from 65,536. No mutant differs for any length up to 179. As a cross-check on a different pin, in bip-tapscript-c2/test-vectors.json (PIN-EXT-ext-hashstone-bips at 621d3bb8) the second-to-last witness element, taken as the leaf script, is at most 179 bytes in the 16 P2MR rows (spent scriptPubKey starts 5220), while the 184 P2TR rows include 12 with 253 bytes or more, including 253 and 254 (calc9907d.py); this is a heuristic read of the witness, and those vectors are not the Wayscript list. Nothing from any pin was executed."
finder_confidence: 0.6
prior_art: "Searches are in work-g/dup-FND-391862.txt. No FND on up/main names the leaf script length or compact_size(size of s) in the Wayscript vector list. Near ones, none the same: FND-386795 (ours, pending; spent scriptPubKey of 253+ bytes in sha_scriptpubkeys), FND-375620 (253-byte annex length in sha_annexes), FND-373434 (control block depth 0 and maximum depth), FND-188980 (CompactSize prefix of SHRINCS budget rows in the Hashstone vectors), FND-357848 (6,000-byte element cap and large-element rules). FND-357901 and FND-358216 (the Waystone helper snippets call ser_script without defining its length prefix) are docs findings about a missing definition, not about test vectors. FND-021800 (nearest: the same length rule, with fix lengths 252, 253, 65,535 and 65,536 and a byte-order point, but for the R1 node script fixture files, not the Wayscript required list) and FND-378975 (the same Wayscript list, a leaf with more than 201 non-push opcodes; its example leaf is about 203 bytes) are cited as prior art. FND-386795 (ours, open) is the same list and the same 253 boundary for a different field: it needs a long spent scriptPubKey of a co-input, this one a long leaf script of the P2MR input; neither case covers the other, since a long co-input script does not lengthen the leaf and a long leaf leaves the P2MR output script at 34 bytes. GRV-235131 (read in this task) finds no defect in how Wayscript defers k_0 to Waystone; it concerns the rule, not the required list. Each other record is a different field or rule. GRV-216296 and GRV-216535 (read in this task) cover opcode positions, not the leaf hash."
links:
  - type: "about"
    target: "SPC-waystone-pr1-hybrid-combiner"
  - type: "about"
    target: "CON-bitcoin-waystone"
pins:
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "274-278"
    symbol: "Signature message: leaf_path_hash built from k_0"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md?plain=1#L274-L278"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "301-313"
    symbol: "Test Vectors: required cases"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md?plain=1#L301-L313"
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "68-73"
    symbol: "k_0 = hash_TapLeaf(v || compact_size(size of s) || s)"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md?plain=1#L68-L73"
follow_ups: []
---

## What the text says

Every Wayscript signature commits to the leaf through leaf_path_hash (L276-278), which uses the leaf hash k_0 of
BIP-Waystone. That hash covers the leaf version, a CompactSize length of the script, and the script (bip-waystone.md
L72). A CompactSize is one byte up to 252, three bytes from 253 to 65,535, and five bytes from 65,536. Wayscript lists
eight kinds of required test vector (L304-313).

## The issue

None of the eight bullets asks for a leaf script of a given length, so a set meeting all of them can use only scripts of
at most 252 bytes. On such a set a truncated one-byte length (wrong from 253), a switch to three bytes one length too
late (wrong only at 253), or a missing five-byte form (wrong from 65,536) goes unnoticed.

## Does it matter

Only for testing. The wrong implementation computes a different leaf hash, Merkle root and signature message at those
lengths. The bullet at L308 (two hybrid keys of one type) gives a leaf of about 300 bytes only for type 0x43; types
0x41, 0x03 or 0x42 stay near 168 to 236 bytes, and the bullet does not name the type.

## What would fix it

Add required valid leaves of 252, 253 and 65,535 bytes (and 65,536 or 66,051 if practical), each spent once correctly
and once with a signature made over a k_0 with a wrong length prefix, which must fail.

## Words I introduce

- none.
