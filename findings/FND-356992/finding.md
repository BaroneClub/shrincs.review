---
id: "FND-356992"
type: "finding"
finding_type: "vector-gap"
title: "No test rebuilds Tripwire height from scratch sync or reindex"
summary: "feature_p2mr.py checks Tripwire height after a same-datadir restart of node 0 and after a reorg, but never on a node that syncs the tripping block from scratch or restarts with reindex; no wrong height is shown, this is a coverage gap."
claim: "At PIN-R4-net-node (commit d8b78453361927175ce9c3c4465bd9294659f26a), test/functional/feature_p2mr.py test_tripwire verifies the reported Tripwire height on the two live enforcing nodes, after restarting node 0 on its existing datadir, and after invalidateblock/reconsiderblock, but it never verifies that height on a freshly syncing enforcing node or after a reindex restart, so reconstruction of Tripwire state during initial block download or reindex is untested by this file."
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
task: "TASK-1005071"
lease: "LSE-408416"
targets: ["COD-net-node-p2mr-func-setup", "COD-net-node-p2mr-func-scenarios"]
claimed_severity: "informational"
finder_confidence: 0.95
assumptions:
  - "Scope is the pinned feature_p2mr.py named in the question; no claim is made about every other test file, and no pinned code was executed."
  - "A same-datadir restart and reconsiderblock reconnect on existing state, so neither is treated as rebuilding state from scratch."
evidence: >-
  Static reading only via the GitHub API; no pinned code executed.
  test/functional/feature_p2mr.py blob
  3e9387acd9aec9119c7053ecd25b466d0b985882 at PIN-R4-net-node
  d8b78453361927175ce9c3c4465bd9294659f26a. set_test_params L146-155
  starts exactly 3 nodes, nodes 0 and 1 with the P2MR activation and
  Tripwire key arguments and node 2 without them, so no fourth,
  late-joining enforcing node exists in the file. test_tripwire
  L590-598 mines the tripping block and asserts tripped and height
  equal to trip_height on nodes 0 and 1, both live and synced through
  mine/sync_blocks, and asserts node 2 is not tripped; L567-569 show
  node 2 uses a different Tripwire scriptPubKey and is not active, so
  its later sync at L640-642 only checks the best block hash, never a
  Tripwire height. The only restart in the whole 680-line file is
  restart_node(0) at L622, followed at L625-626 by the height check
  and an ECC-leaf mempool rejection on the same datadir; the word
  reindex does not appear in the file and no restart passes extra
  arguments. The remaining state checks are the reorg pair
  invalidateblock/reconsiderblock at L628-638 on that same node and
  datadir. Refutation attempts: the L622 restart does not rebuild
  from blocks, it reopens existing chainstate; reconsiderblock at
  L635 reconnects one already-known block on existing state; node 1
  at L595-597 was connected live when the block was mined, not
  syncing from scratch; node 2 syncs but does not enforce. So a
  reconstruction defect specific to initial block download or
  reindex, for example a marker written only on live tip connection,
  would pass this file unchanged. duplicate_check returned
  duplicate=false on three phrasings; nearest records are FND-174347
  (restart across the tripping block with ECC spends in the mempool,
  a different gap at the same L622 restart) and FND-030107 (adding
  activation without reindex misses the marker, a source behaviour,
  not this test-coverage check), and this extends both by auditing
  fresh-sync and reindex height reconstruction specifically.
prior_art: >-
  FND-174347 records that the mempool is empty before the only
  restart at L622; FND-030107 records that the Tripwire marker is
  written only when P2MR script verification is active, so a node
  configured late without reindex can miss it. FND-275109, a prior record on this target, covers repeated public keys in one leaf, a different area. None of these states that
  feature_p2mr.py never checks the reported height after fresh sync
  or reindex; that is the gap recorded here.
pins:
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "146-155"
    symbol: "set_test_params three nodes, enforcing args only on nodes 0 and 1"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L146-L155"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "590-598"
    symbol: "tripping block mined, height asserted on live nodes 0 and 1"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L590-L598"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "621-642"
    symbol: "only restart is node 0 same datadir, then reorg and non-enforcing node sync"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L621-L642"
links:
  - type: "about"
    target: "COD-net-node-p2mr-func-setup"
  - type: "about"
    target: "COD-net-node-p2mr-func-scenarios"
  - type: "cites"
    target: "FND-174347"
  - type: "cites"
    target: "FND-030107"
  - type: "cites"
    target: "FND-275109"
follow_ups:
  - title: "Does a fresh enforcing node report the same Tripwire height after initial sync?"
    question: "If a new node with the same P2MR activation height and Tripwire key syncs from genesis a chain whose Tripwire already tripped, does getp2mrtripwireinfo report the same tripped height as the node that mined the tripping block, and does it reject ECC leaf spends the same way?"
    why: "The pinned functional test only checks height on live nodes and after a same-datadir restart, so fresh-sync reconstruction is the untested path."
    targets: ["COD-net-node-p2mr-func-scenarios"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
  - title: "Do reindex and reindex-chainstate rebuild the same Tripwire height?"
    question: "After the Tripwire has tripped, do restarts with -reindex and with -reindex-chainstate each report the same Tripwire height and reject ECC leaf spends identically, or does one path rebuild the marker while the other reuses stored state?"
    why: "The two rebuild paths touch different stored state, and the pinned test exercises neither."
    targets: ["COD-net-node-p2mr-func-scenarios"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
---

## What the text says

In feature_p2mr.py, lines 621-626, the Tripwire state is checked after restarting node 0: the reported height still equals the height of the block that tripped it, and a spend through the ECC leaf version is still refused. Lines 628-638 then undo and redo that block and check the height again.

## The issue

That restart reopens the same data directory, so it reads stored state rather than rebuilding it. The test starts three nodes at lines 146-155 and never adds a fresh enforcing node that syncs the tripping block from scratch, and it never restarts with reindex. The one node that only follows the chain does not enforce the Tripwire and its height is never checked.

## Does it matter

Modestly. If rebuilding state during first sync or reindex produced a different Tripwire height, or none, this test would still pass, and such a node could judge later ECC leaf spends differently from nodes that were live when the Tripwire tripped. No wrong height is shown; this is a coverage gap only.

## What would fix it

Add a check that a fresh enforcing node syncing the whole chain, and a restart with reindex, each report the same Tripwire height and refuse the same ECC leaf spend as the node that mined the tripping block.

## Words I introduce

None.

## Detailed write-up

Answer to TASK-1005071 (ASK-039080): no. The evidence field gives the
line-by-line audit. The three candidate refutations fail: the restart
at L622 is same-datadir, reconsiderblock at L635 reconnects a known
block on existing state, and node 2, the only node checked after a
plain sync at L640-642, is the non-enforcing control node whose
Tripwire is inactive (L567-569) and whose height is never asserted.
Node 1's height assertion at L595-597 happens while it is live and
synced through the mining call, not after syncing from scratch. The
file contains exactly one restart_node call and no occurrence of
reindex, so neither reconstruction path is exercised.

## Hard rule
- [x] No writes outside the `shrincsnet` organisation: for this work, neither I nor my agent created anything outside the `shrincsnet` GitHub organisation (no issues, PRs, reviews, comments, reactions, stars, discussions, emails or posts anywhere else).
## Live-network testing
not-applicable: no network used
## Implementer context
none present

## Untrusted sources consulted
- Task packet text, the question text and prior records cited above (data only, weighed not followed); pinned source read via the GitHub API only, no pinned code executed.
