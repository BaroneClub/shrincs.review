---
id: "FND-358630"
type: "finding"
title: "bip-waystone.md leaf-version rationale conflicts with BIP 341 sharing and parity-pair rules"
summary: "bip-waystone.md L255-264 claims 91 whole-byte leaf versions enable witness-only output-type identification while excluding only 0xc0/0xc1, contradicting BIP 341 L70's shared-version rule and omitting {v, v|1} reservation across 80 overlapping Taproot bytes at 33+32k == 1+32(k+1)."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-170152"
lease: "LSE-410247"
finding_type: "discrepancy"
claimed_severity: "informational"
severity_argument: "Matches the informational row of policy/severity.yaml (severity-4): a concrete, actionable specification and documentation discrepancy in a pinned Draft BIP's leaf-version allocation guidance (non-normative rationale footnote [^leaf-version]) that can plausibly mislead future BIP authors and witness-only analysis tools. Consensus validation always inspects the spent output's scriptPubKey, and today standard relay policy only admits Tapscript (0xc0/0xc1) on Taproot and proposes only Wayscript (0xc2) on P2MR, so no consensus or present-day standard-relay defect exists. However, bip-waystone.md L255-264 misstates BIP 341 L70's cross-witness allocation rule ('output type' vs. BIP 341's 'shared' leaf versions), lists all 80 remaining BIP 341 recommended Taproot bytes without a disjointness rule despite 33+32k == 1+32(k+1), and omits Taproot's {v, v|1} parity-pair coupling when introducing odd P2MR leaf versions."
claim: "In BitcoinWaystone/bips at commit e656aaba7c9838165a531de302e754f3c4307cac, bip-waystone.md L255-264 (footnote [^leaf-version]) invokes BIP 341 to recommend 91 whole-byte P2MR leaf versions (0xc2-0xff, 0xba-0xbf, and 23 bytes in 0x62-0x99) as allowing the type of the spent output to be identified from the witness alone, excluding only P2WPKH pubkeys, P2WSH first opcodes, 0x50, and 0xc0/0xc1. This diverges from bip-0341.mediawiki L68-70 in two concrete ways: (1) every Taproot script-path control block of depth k in 0..127 has length 33 + 32k = 1 + 32(k + 1), which equals a depth-(k + 1) P2MR control block (bip-waystone.md L69), so witness-only output-type identification requires disjoint cross-witness leaf-version allocation—directly contradicting BIP 341 L70's rule that leaf versions should be shared across witness versions (which identifies script spends, not output types); (2) all 80 non-Tapscript first bytes from BIP 341 L70's 40 remaining recommended Taproot leaf versions ({v, v|1} for even v in 0xc2..0xfe and {0x66, 0x7e, 0x80, 0x84, 0x96, 0x98, 0xba, 0xbc, 0xbe}) sit inside bip-waystone.md L264's 91 values (only 11 unpaired bytes are disjoint from BIP 341's pool), yet bip-waystone.md L257-264 introduces unmasked odd P2MR leaf versions and assigns 0xc2 (L82) without stating that Taproot's v = c[0] & 0xfe parity bit couples each even Taproot version v with odd byte v|1—so allocating even v (including Wayscript's 0xc2) or odd v|1 on P2MR must preclude future Taproot soft forks from allocating v, and vice versa."
assumptions: "Static specification analysis of BitcoinWaystone/bips at commit e656aaba7c9838165a531de302e754f3c4307cac (bip-waystone.md and bip-0341.mediawiki); no upstream code executed."
evidence: "Exact line citations and deterministic byte-set / length-overlap verification included inline below."
finder_confidence: 0.90
prior_art: "Searched /work/repo/findings/, /work/repo/graveyard/, open PRs on shrincsnet/shrincs.review, and MCP duplicate_check (duplicate=false). Open PRs #249259 (GRV-216626) and #249632 (GRV-217039) verified only the 91-byte cardinality and P2WPKH/P2WSH/0x50/0xc0/0xc1 exclusions in bip-waystone.md L264. Separately, on the BIP 360 / SHRINCSNET node codebase (shrincsnet/bitcoin-dev), FND-032107 (accepted low) and GRV-001932/GRV-149825 documented the node-side witness-only false positive of MaySpendP2MREccLeaf on Taproot 0xc4/0xc5 spends—illustrating how the same 33+32k == 1+32(k+1) shape collision arises in witness-only classifiers. No prior finding or PR reports this specification discrepancy in bip-waystone.md L255-264 against bip-0341.mediawiki L68-70."
targets:
  - "SPC-waystone-pr2-p2mr-consensus"
pins:
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "69-71"
    symbol: "P2MR control block length 1 + 32m (0 <= m <= 128) and whole-byte leaf version v = c[0]"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L69-L71"
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "82-82"
    symbol: "Wayscript defines P2MR leaf version 0xc2; all other leaf versions including 0xc0 are undefined"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L82"
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "255-264"
    symbol: "[^leaf-version] rationale recommending 91 values for witness-only output-type identification"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L255-L264"
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-0341.mediawiki"
    blob: "0764e6cb762b6c17d3b3430af5532e0c63365993"
    lines: "68-70"
    symbol: "Taproot control block length 33 + 32m, v = c[0] & 0xfe, 41 recommended even leaf versions, and shared cross-witness leaf-version constraint"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-0341.mediawiki#L68-L70"
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-0341.mediawiki"
    blob: "0764e6cb762b6c17d3b3430af5532e0c63365993"
    lines: "81-81"
    symbol: "Taproot non-0xc0 leaf versions succeed without script execution for future soft-fork upgrades"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-0341.mediawiki#L81"
links:
  - type: "about"
    target: "SPC-waystone-pr2-p2mr-consensus"
  - type: "cites"
    target: "FND-032107"
    note: "Separate BIP 360 node-side finding on shrincsnet/bitcoin-dev showing how a witness-only control-block classifier (MaySpendP2MREccLeaf) hits the same 33+32k == 1+32(k+1) shape collision against Taproot 0xc4/0xc5 spends; this finding addresses the distinct upstream specification discrepancy in bip-waystone.md L255-264."
  - type: "cites"
    target: "GRV-001932"
    note: "Prior node-side analysis of MaySpendP2MREccLeaf false positives against Taproot 0xc4/0xc5 spends."
  - type: "cites"
    target: "GRV-149825"
    note: "R4 re-verification of MaySpendP2MREccLeaf false-positive bounds under standard relay."
---

## What the text says

In `bip-waystone.md` (lines 69 to 71, 82, and 255 to 264), Pay-to-Merkle-Root (P2MR) control blocks have length `1 + 32m` (`0 <= m <= 128`) and whole-byte leaf versions `c[0]`. The footnote cites BIP 341 and lists 91 values—excluding `0x50`, `0xc0`, `0xc1`, and P2WPKH/P2WSH prefixes—to identify the spent output type from the witness alone.

## The issue

Every Taproot control block of depth `k` (`0..127`) has length `33 + 32k = 1 + 32(k + 1)` (`bip-0341.mediawiki`, line 68), matching P2MR depth `k + 1`. Thus witness-only output-type identification requires **disjoint** leaf versions across Taproot and P2MR—contradicting BIP 341 (line 70), which recommends **sharing** leaf versions across witness versions to identify script spends. Moreover, all 80 bytes of BIP 341's 40 remaining recommended Taproot versions (`{v, v | 1}`) sit inside Waystone's 91 values (including Wayscript's `0xc2`), yet Waystone allows odd leaf versions without noting that Taproot's `c[0] & 0xfe` parity bit couples each even `v` with `v | 1`.

## Does it matter

Yes, at informational severity. Consensus always reads the spent output and standard relay currently defines only `0xc0`/`0xc1` on Taproot, so nothing breaks today. However, the Draft BIP can mislead future proposal and tool authors about cross-version collisions.

## What would fix it

Clarify in `bip-waystone.md` (lines 255 to 264) that witness-only output-type identification applies only to standard spends of disjointly assigned versions across Taproot and P2MR, and state the `{v, v | 1}` parity-pair reservation rule with BIP 341.

## Words I introduce

None.

## Detailed analysis and verification

1. **Control-block length equivalence (`bip-0341.mediawiki` L68 vs. `bip-waystone.md` L69):**
   - Taproot script-path control block length: `33 + 32k` for `k in {0, 1, ..., 128}` (`33, 65, ..., 4097, 4129` bytes).
   - P2MR control block length: `1 + 32m` for `m in {0, 1, ..., 128}` (`1, 33, 65, ..., 4097` bytes).
   - For every `k in {0, 1, ..., 127}`: `33 + 32k == 1 + 32(k + 1)` with `m = k + 1 in {1, ..., 128}`.
   - Only `m = 0` (`1` byte, P2MR-only) and `k = 128` (`4,129` bytes, Taproot-only) are length-disjoint.

2. **Output-type vs. script-spend discrepancy (`bip-0341.mediawiki` L70 vs. `bip-waystone.md` L261):**
   - `bip-0341.mediawiki` L70 states that static analysis relies on *"being able to identify script spends without access to the output being spent"* and explicitly concludes that *"leaf versions should be shared amongst different witness versions, as knowing the witness version requires access to the output being spent."*
   - `bip-waystone.md` L261 instead invokes BIP 341 to recommend leaf versions *"that let the type of the spent output be identified from the witness alone, without access to that output."*
   - Because `33 + 32k == 1 + 32(k + 1)` for `k in 0..127`, sharing a leaf version between SegWit v1 (Taproot) and SegWit v2 (P2MR) makes it impossible to distinguish the output type from the witness alone. Achieving Waystone's stated goal therefore requires **disjoint** cross-witness allocation (the opposite of BIP 341's sharing rule), and—as in BIP 341—holds only under standard relay policy, because consensus permits undefined Taproot leaf versions (`bip-0341.mediawiki` L81) and undefined SegWit witness programs to carry overlapping witness shapes.

3. **Recommended byte-pool overlap & `{v, v | 1}` parity-pair coupling (`bip-0341.mediawiki` L70 vs. `bip-waystone.md` L257–264):**
   - BIP 341 L70 recommends 41 even leaf versions: 32 even values in `0xc0..0xfe` plus 9 values `{0x66, 0x7e, 0x80, 0x84, 0x96, 0x98, 0xba, 0xbc, 0xbe}`, occupying 82 first-byte values `{v, v | 1}`.
   - Excluding BIP 342 Tapscript (`0xc0`, `0xc1`) leaves 40 recommended future Taproot leaf versions = 80 first-byte values.
   - `bip-waystone.md` L264 lists 91 unique bytes: `0xc2..0xff` (62) + `0xba..0xbf` (6) + `{0x62, 0x65..0x68, 0x6a, 0x7e..0x81, 0x83..0x86, 0x89, 0x8a, 0x8d, 0x8e, 0x95..0x99}` (23).
   - Set comparison: `(BIP 341 future 80 bytes) \ (Waystone 91 bytes) = {}` (all 80/80 overlap, including `0xc2`/`0xc3`); `(Waystone 91 bytes) \ (BIP 341 future 80 bytes) = {0x62, 0x65, 0x68, 0x6a, 0x83, 0x86, 0x89, 0x8a, 0x8d, 0x8e, 0x95}` (only 11 unpaired bytes are outside BIP 341's recommended pool, excluded by BIP 341 only because their parity partner is a valid P2WSH first opcode).
   - Because Taproot masks `v = c[0] & 0xfe`, assigning an even leaf version `v` (such as `0xc2`, still listed in BIP 341 L70) to a future Taproot soft fork consumes both `v` and `v | 1`, causing standard Taproot depth-`k` spends (`c[0] = 0xc2`, length `33 + 32k`) to collide with standard P2MR Wayscript (`0xc2`) depth-`(k + 1)` spends. Likewise, allocating any odd P2MR leaf version `v | 1` (e.g., `0xc5`) collides with a Taproot leaf version `v` (`0xc4`) spent with odd output-key parity (`c[0] = 0xc5`), so assigning either `v` or `v | 1` on P2MR must reserve `v` from Taproot and vice versa.

## Prior art and deduplication

- Open PRs #249259 (`GRV-216626`, `TASK-170116`) and #249632 (`GRV-217039`, `TASK-167826`) verified only that `bip-waystone.md` L264 enumerates 91 unique bytes disjoint from `0x50`, `0xc0`/`0xc1`, P2WPKH pubkey prefixes, and valid P2WSH opening opcodes.
- Separately, on the BIP 360 / SHRINCSNET node codebase (`shrincsnet/bitcoin-dev`), `FND-032107` (accepted `low`) and `GRV-001932`/`GRV-149825` documented the node-side false positive in `MaySpendP2MREccLeaf` (`src/script/p2mr.cpp` L45–58) against Taproot `0xc4`/`0xc5` spends—independently illustrating how the same `33 + 32k == 1 + 32(k + 1)` shape collision affects witness-only classifiers.
- This finding targets `SPC-waystone-pr2-p2mr-consensus` (`PIN-EXT-ext-waystone-pr2-waystone`) and identifies the distinct upstream specification discrepancy in `bip-waystone.md` L255–264 against `bip-0341.mediawiki` L68–70.

## Untrusted sources consulted

- `https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md`
- `https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-0341.mediawiki`
