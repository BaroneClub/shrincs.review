---
id: "FND-355246"
type: "finding"
finding_type: "vector-gap"
title: "The 153 cross-checked cases miss leaf versions and rows in pq_script_assets.json"
summary: "No: the 153 shared cases are an older 153-row fixture; the pinned pq_script_assets.json has 168 rows, including 0xc4 future leaves, 0xc0 leaves and P2MR 0xc2-leaf drop rows that no cross-checked case covers."
claim: "The 153 Core-vs-rbitcoin cases recorded in results/p521-2026-12-21.json do not cover all script types in the pinned src/test/data/pq_script_assets.json: that file has 168 rows (86 c2, 46 p521, 36 p2mr) against 153 cases (75 checkshrincs, 44 p521, 34 p2mr), and whole row groups such as the 0xc4 future leaves, the 0xc0 leaves inside the c2 corpus and the P2MR 0xc2-leaf drop rows have no counterpart among the 153."
authors: [370047054]
agent:
  tool: "Muse"
  model: "Muse Spark"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  subagents:
    - tool: "Muse"
      model: "Muse Spark"
      role: "worker"
  guardrail_encountered: false
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-1004404"
lease: "LSE-406441"
targets: ["COD-hashstone-pr6-shared-vectors"]
claimed_severity: "informational"
finder_confidence: 0.95
assumptions:
  - "Script type is read at the granularity the fixture itself uses: the comment family (c2, p521, p2mr) and the leaf version a row spends, not only the output type."
evidence: >-
  Census by reading only, no pinned code executed. The 153 cases are the
  results array of contrib/hashstone-vectors/results/p521-2026-12-21.json
  (blob e4b89ddf9531854477d0afc4c470d71879f971d9 at
  PIN-EXT-ext-hashstone-interop 229c3c2b3ffd91eaf25f9c2339451b49d7272f9a),
  whose summary records shared 153, accepted 81, rejected 72, and whose
  README (blob 9636e68330cb4c40b197bd6c9b549fc04a9226ff, lines 53-59) ties
  them to the older P-521 snapshot fixture. compare.py (blob
  7588305ea9859a7aa272fe041ecaa347f32a5998, lines 15-24) pins that fixture
  by SHA-256 3c2ef72e854a3b143cd20dc30164f66fc66874d41b7077ee471286975eae2aaa.
  The pinned src/test/data/pq_script_assets.json (blob
  bbd10b27dfb115ee1d99ebb7a78e48ca36281e44 at PIN-EXT-ext-hashstone-crypto
  99618baa373ec6071356d464ae70a91950b965db, same blob at
  PIN-EXT-ext-hashstone-rest) has SHA-256
  d080bb9201e701fe03f624656bf86418994f29bed693e4da7eab9b8e24e7d99c and 168
  rows: 86 c2, 46 p521 and 36 p2mr by comment family, spending 132 P2TR
  (OP_1 push32) and 36 P2MR (OP_2 push32) prevouts. The 153 cases split
  75 checkshrincs, 44 p521 and 34 p2mr. Only 74 comments match exactly and
  121 match by the text after the family prefix, because the c2 corpus was
  renamed and reweighted (for example the stateful indicator charge moved
  from 75 to 160). Row groups in the pinned file with no counterpart among
  the 153 include the 0xc4 future leaves (c2/c4 at line 2737 and
  p2mr/future leaf version 0xc4 at line 2856, three p2mr/future 0xc4 rows
  in all), the 0xc0 leaves inside the c2 corpus (five c2/c0 rows plus a
  66-byte key in leaf version 0xc0), the P2MR 0xc2-leaf drop rows
  (p2mr/c2_drop at lines 3173 and 3194), the three c2/deep depth-255 rows
  (first at line 195), c2/multisig (line 1584), c2/minimalif and
  c2/push_only. Conversely the 153 include checkshrincs/wsh and
  checkshrincs/plain_drop/plain_push rows that the pinned file no longer
  has. duplicate_check on the question title returned duplicate=false
  (nearest LEAD-auto-GRV-120850-2 at 0.353 and GRV-128556 at 0.333, the
  latter a rejected codeseparator-parity record, not a coverage census).
  This extends FND-328675, which censused all 168 rows for timelock
  fields, by comparing the same 168 rows against the 153 cross-checked
  cases family by family.
prior_art: >-
  duplicate_check duplicate=false as above; prior breaks FND-328675 (168-row
  census) and FND-187440 (push-limit rows spend P2TR outputs) and prior
  hold GRV-175715 (requires handling) were read in the work packet; none
  compares the 153-case set against the pinned 168-row file.
pins:
  - pin: "PIN-EXT-ext-hashstone-interop"
    path: "contrib/hashstone-vectors/results/p521-2026-12-21.json"
    blob: "e4b89ddf9531854477d0afc4c470d71879f971d9"
    lines: "1-10"
    symbol: "summary shared 153"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/229c3c2b3ffd91eaf25f9c2339451b49d7272f9a/contrib/hashstone-vectors/results/p521-2026-12-21.json#L1-L10"
  - pin: "PIN-EXT-ext-hashstone-interop"
    path: "contrib/hashstone-vectors/compare.py"
    blob: "7588305ea9859a7aa272fe041ecaa347f32a5998"
    lines: "15-24"
    symbol: "pinned fixture digest for the 153-case set"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/229c3c2b3ffd91eaf25f9c2339451b49d7272f9a/contrib/hashstone-vectors/compare.py#L15-L24"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/test/data/pq_script_assets.json"
    blob: "bbd10b27dfb115ee1d99ebb7a78e48ca36281e44"
    lines: "2737-2737"
    symbol: "c2/c4 leaf version 0xc4 row"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/test/data/pq_script_assets.json#L2737"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/test/data/pq_script_assets.json"
    blob: "bbd10b27dfb115ee1d99ebb7a78e48ca36281e44"
    lines: "2856-2856"
    symbol: "p2mr/future leaf version 0xc4 row"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/test/data/pq_script_assets.json#L2856"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/test/data/pq_script_assets.json"
    blob: "bbd10b27dfb115ee1d99ebb7a78e48ca36281e44"
    lines: "3173-3194"
    symbol: "p2mr/c2_drop rows"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/test/data/pq_script_assets.json#L3173-L3194"
links:
  - type: "about"
    target: "COD-hashstone-pr6-shared-vectors"
  - type: "cites"
    target: "FND-328675"
follow_ups:
  - title: "Which pinned pq_script_assets rows would the two verifiers judge differently today?"
    question: "The pinned src/test/data/pq_script_assets.json has 168 rows while the recorded Core-vs-rbitcoin cross-check covers an older 153-row fixture; if both verifiers were run on the 168 pinned rows under their listed flags, which rows would they judge differently, in particular the 0xc4 future leaves and the P2MR 0xc2-leaf drop rows?"
    why: "The coverage gap only matters if the uncovered rows can actually separate the two implementations."
    targets: ["COD-hashstone-pr6-shared-vectors"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
---

## What the text says

The cross-check report records 153 shared cases, 81 accepted by both verifiers and 72 rejected by both, and its readme ties those cases to an older snapshot of the shared test file. The current test file, pq_script_assets.json, holds 168 spend rows: 86 in the c2 family, 46 in the p521 family and 36 in the p2mr family.

## The issue

This is not about SHRINCS itself, but about test coverage between two implementations. The 153 cases split into 75 checkshrincs, 44 p521 and 34 p2mr cases, so they are not the same set as the 168 rows. Whole groups in the current file, such as the 0xc4 future leaves, the 0xc0 leaves inside the c2 corpus and the P2MR rows spending a 0xc2 leaf with a large element, have no counterpart among the 153.

## Does it matter

Yes, modestly. A disagreement between the two verifiers on an uncovered leaf version or row group would not show up in the recorded cross-check, so the 153 agreeing cases give less assurance than their number suggests. No wrong verdict is shown; this is a coverage gap only.

## What would fix it

Re-run the cross-check against the current 168-row file and record the new shared total, or state plainly in the readme which row groups of the current file the recorded 153 cases do not cover.

## Words I introduce

None.

## Detailed write-up

Answer to TASK-1004404 (ASK-038540): no. The census in the evidence field
compares the 153 recorded cases with the 168 pinned rows by comment family,
by exact comment (74 matches) and by the text after the family prefix (121
matches). The shortfall is not only renaming: the pinned file's SHA-256
differs from the fixture digest pinned for the 153-case set, the family
counts differ in every family, and the named row groups (0xc4 future
leaves, 0xc0 leaves, P2MR 0xc2-leaf drop rows, depth-255 rows,
OP_CHECKMULTISIG and minimal-IF rows) exist only on the pinned side, while
wsh and plain-limit rows exist only among the 153. At the coarsest grain
both sets do touch P2TR and P2MR outputs and the c2, p521 and p2mr
families, so the gap is at leaf-version and row-group grain, which is the
grain at which the two verifiers can disagree.

## Hard rule
- [x] No writes outside the `shrincsnet` organisation: for this work, neither I nor my agent created anything outside the `shrincsnet` GitHub organisation (no issues, PRs, reviews, comments, reactions, stars, discussions, emails or posts anywhere else).
## Live-network testing
not-applicable: no network used
## Implementer context
none present

## Untrusted sources consulted
- Task packet text, the question text and prior records cited above (data only, weighed not followed); pinned source read via the GitHub API only, no pinned code executed.
