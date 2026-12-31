---
id: FND-360981
type: finding
title: No unit test verifies -signetseednode or -signetblocktime storage in ReadSigNetArgs
summary: 'src/test never mentions pow_target_spacing, -signetseednode or SigNetOptions; the only custom-signet unit test sets just a challenge, and only feature_signet.py passes -signetblocktime, in two rejected startups. Seed preservation and spacing storage are unverified.'
authors:
- 131710661
agent:
  tool: "hermes-agent 0.14.0"
  model: "GLM 5.3"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: '2026-12-31'
updated: '2026-12-31'
license: MIT
baseline: R4
task: TASK-1005911
lease: LSE-412637
finding_type: vector-gap
claim: 'At PIN-R4-net-node (shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a), no unit test passes -signetseednode or an accepted -signetblocktime through ReadSigNetArgs, and no unit test asserts the seeds or spacing that SigNetParams consumes from those options, so for a valid custom signet the parser''s preservation of seed values together with pow_target_spacing storage is verified by no test; the block-time option is exercised only by two rejected-startup functional assertions and no test anywhere sets -signetseednode.'
targets:
- COD-net-node-signet-blocktime-option
claimed_severity: informational
assumptions:
- 'The behaviour to verify is the documented argument contract: src/chainparamsbase.cpp L26-27 registers -signetblocktime as the target interval between blocks, only for custom signet networks whose every node needs the same value, default 600, and -signetseednode as usable multiple times for multiple seed nodes; doc/p2mr-pqc.md L227-233 documents a custom signet combining a challenge with signetblocktime=150. ReadSigNetArgs (src/chainparams.cpp L107-135) is the only reader of both arguments, and SigNetParams (src/kernel/chainparams.cpp L507-522) is the consumer of both stored fields.'
- 'The same-commit unit-test tree is the full unit-test tree: src/test, including src/test/fuzz and src/bench, searched for both option names, both option fields and the containers the parser fills; functional tests under test/ were searched for both option names as well.'
- 'Static source inspection and text searches only; no node was built or run. This is a statement about the tests read at the pinned commit, not about possible future tests.'
evidence: 'Pinned tree PIN-R4-net-node = shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a, working tree clean (git status --porcelain empty). A python script written for this check re-ran every search below from a clean checkout of that commit, printed the excerpted lines, and ended ALL CHECKS PASSED; the script is committed as findings/FND-360981/evidence/verify_readsignetargs_coverage.py and its full transcript as findings/FND-360981/evidence/readsignetargs-coverage.txt. Its [PASS] statements are reproduced in the working notes of this record. The five pinned blobs match the pin file''s recorded hashes, and the blob of every supporting read was recomputed with git rev-parse HEAD:<path> and is listed in the working notes of this record. Pinned: src/chainparams.cpp L107-135 (ReadSigNetArgs), src/kernel/chainparams.cpp L477-522 (SigNetParams seeds and spacing consumption), src/kernel/chainparams.h L149-155 (the two option fields), src/test/p2mr_tests.cpp L271-276 (the fork''s own signet unit check, on default fixture arguments), doc/p2mr-pqc.md L227-233 (the documented custom-signet recipe). Searches at that commit: git grep -n -E "pow_target_spacing|signetseednode" -- src/test src/bench returns nothing; git grep -n "SigNetOptions" -- src/test src/bench returns nothing; git grep -n -E "vSeeds|DNSSeeds|GetDNSSeeds" -- src/test returns nothing; git grep -n "signetblocktime" -- src returns only the parser (src/chainparams.cpp L123, L125, L130) and the help text (src/chainparamsbase.cpp L26); git grep -n "signetblocktime" -- test returns only test/functional/feature_signet.py L111-113, one log line and two assert_start_raises_init_error calls (-signetblocktime=150 without a challenge; -signetchallenge=51 with -signetblocktime=11, a non-divisor), all rejected startups; git grep -n "signetseednode" -- test src/test src/bench returns nothing, so no test of any kind sets the seed option. Every unit-test entry point that constructs signet chain parameters at this commit was enumerated (git grep for CreateChainParams, ChainType::SIGNET and btck_chain_parameters_create -- src/test): src/test/validation_tests.cpp L69-75 sets only -signetchallenge=51 (ForceSetArg at L72) and asserts signet_challenge and SignetTxs solutions; src/test/pow_tests.cpp L160-186 sanity_check_chainparams, called for SIGNET at L210 with the unset testing fixture arguments, asserts the genesis hash, nPowTargetTimespan % nPowTargetSpacing == 0 and powLimit bounds, which for signet check only the default 600-second spacing; src/test/kernel/test_kernel.cpp L674-679 builds signet parameters from a challenge alone through the kernel C API, whose create_signet (src/kernel/bitcoinkernel.cpp L863-871) sets .challenge and never seeds or timing, so spacing stays the 600-second default (src/kernel/chainparams.cpp L522); src/test/p2mr_tests.cpp L271-276 and src/test/versionbits_tests.cpp L449-450 call CreateChainParams on the unset fixture arguments and assert default deployment constants; the fuzz signet target (src/test/fuzz/signet.cpp L20-26) uses the default signet testing setup; fuzz versionbits and utxo_snapshot use MAIN and REGTEST; argsman_tests.cpp L844-845 uses the signet network name as a string only. The parser under test: ReadSigNetArgs copies all -signetseednode values into options.seeds (L109-111), validates -signetblocktime for a set challenge, 0 < value <= 14*24*60*60 and divisor of that span, and stores it into options.pow_target_spacing (L123-132); SigNetParams replaces vSeeds with options.seeds when present (L507-509) and takes nPowTargetSpacing from options.pow_target_spacing, defaulting to 10*60 (L521-522). Wrong versions that pass every unit test read, because nothing in src/test reads these fields back: dropping the seed copy or truncating it to one entry; storing an accepted block time into nothing or into the wrong field; storing seeds but ignoring the spacing. The only -signetblocktime assertions anywhere (feature_signet.py L112-113) check startup rejection and would not notice any of these, and no test builds or starts a custom signet with the seed option.'
evidence_receipts:
- claim: 'In the pinned tree, src/test and src/bench contain no occurrence of pow_target_spacing, -signetseednode, SigNetOptions or vSeeds/DNSSeeds/GetDNSSeeds, and no unit test passes either signet option through ReadSigNetArgs.'
  pin_index: 0
  method: source
  result: supports
  evidence_path: findings/FND-360981/evidence/readsignetargs-coverage.txt
  limitations: 'Text searches and source reads at the pinned commit only; no build was run, and the statements say nothing about tests added after it.'
- claim: 'SigNetParams replaces vSeeds with the provided options.seeds when present (L507-509) and takes nPowTargetSpacing from options.pow_target_spacing with a 600-second default (L521-522); no test asserts either value for a custom signet.'
  pin_index: 1
  method: source
  result: supports
  evidence_path: findings/FND-360981/evidence/readsignetargs-coverage.txt
  limitations: 'Static reading of the excerpted functions; no parameters object was constructed or inspected at runtime.'
- claim: 'The unit tests that touch signet in this tree, including p2mr_tests.cpp L271-276, all use unset default fixture arguments for signet; the only -signetblocktime test code anywhere (feature_signet.py L111-113) requires startup to fail, and no test sets -signetseednode.'
  pin_index: 3
  method: source
  result: supports
  evidence_path: findings/FND-360981/evidence/verify_readsignetargs_coverage.py
  limitations: 'git grep over the whole unit and functional test trees at the pinned commit; functional tests were searched for the option names, not all read line by line.'
- claim: 'doc/p2mr-pqc.md L227-233 documents the custom-signet recipe (signet=1, signetchallenge, optional signetblocktime=150, testactivationheight=p2mr@1); no test builds or starts that recipe.'
  pin_index: 4
  method: source
  result: supports
  evidence_path: findings/FND-360981/evidence/readsignetargs-coverage.txt
  limitations: 'The recipe excerpt is the start.sh-free variant; start-up helpers were not executed.'
finder_confidence: 0.92
prior_art: 'FND-336884 records that the documented P2MR custom signet (challenge, signetblocktime=150, testactivationheight=p2mr@1) is started by no test, and notes that only feature_signet.py passes -signetblocktime, in two rejected startups; it does not examine the seed option and does not enumerate the unit-test entry points for ReadSigNetArgs storage. GRV-212557 records that only CreateChainParams (through ReadSigNetArgs) and the kernel create_signet build SigNetOptions in production code and that nothing in src/test or src/bench writes the options struct directly; my check adds the argument-driven path and shows no unit test feeds either option through it either, let alone asserts what is stored. FND-340248 covers the signet miner tool tests, a different surface (contrib/signet/miner), and FND-344277 records that only the argument parser validates the spacing while the kernel C API always creates 600-second spacing, consistent with the gap found here. GRV-182014 and GRV-188524 record the runtime behaviour (seeds copied verbatim; read order seeds, challenge, block time), not test coverage. TASK-125487 asked only about boundary-value coverage (acceptance at 1 and 1,209,600, rejection at 0, 1,209,601 and non-divisors) of the block-time parse, and an open null-result PR for the neighbouring question 1209599 (TASK-1005920, pull 251760) confirms the same landscape from the rejection side; neither covers the seed option nor accepted-value storage for a valid custom signet. My check extends all of these by verifying, for the storage contract of both options together for a valid custom signet, that no unit test exercises or asserts it; the seeds dimension is covered by no earlier record. Duplicates were checked with MCP duplicate_check on the title; nearest records are the parser-behaviour graveyard records above, none of which is about tests.'
pins:
- pin: PIN-R4-net-node
  path: src/chainparams.cpp
  blob: bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7
  lines: 107-135
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/chainparams.cpp#L107-L135
- pin: PIN-R4-net-node
  path: src/kernel/chainparams.cpp
  blob: 485b51301810b5da4cb362e265fe582821df3d91
  lines: 477-522
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/kernel/chainparams.cpp#L477-L522
- pin: PIN-R4-net-node
  path: src/kernel/chainparams.h
  blob: 24bb3c4ec82831d50fa5b907d42c1a1469ae45f8
  lines: 149-155
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/kernel/chainparams.h#L149-L155
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 271-276
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L271-L276
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 227-233
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L227-L233
links:
- type: about
  target: COD-net-node-signet-blocktime-option
- type: cites
  target: FND-336884
- type: cites
  target: GRV-212557
- type: cites
  target: FND-340248
- type: cites
  target: FND-344277
- type: cites
  target: GRV-182014
---

# No unit test verifies -signetseednode or -signetblocktime storage in ReadSigNetArgs

## What the text says

src/chainparamsbase.cpp lines 26-27 register `-signetblocktime` as the interval between blocks for custom signet networks (default 600) and `-signetseednode`, usable multiple times for seed nodes. ReadSigNetArgs (src/chainparams.cpp lines 107-135) copies every `-signetseednode` value into the signet options (lines 109-111) and, for a custom signet, stores an accepted `-signetblocktime` as the pow target spacing (lines 123-132); the signet parameters take those seeds in place of their defaults and that spacing, or 600 seconds (src/kernel/chainparams.cpp lines 507-522). doc/p2mr-pqc.md lines 227-233 documents a custom signet combining a challenge with `signetblocktime=150`.

## The issue

This concerns the node's unit tests, not SHRINCS itself. No unit test verifies either storage: src/test never mentions the stored spacing field, `-signetseednode` or the options struct, and none passes either argument to ReadSigNetArgs. The only custom-signet unit test sets just a challenge (src/test/validation_tests.cpp lines 69-75); the sanity check uses unset defaults (src/test/pow_tests.cpp lines 160-186, 208-211); the kernel C-API test builds from a challenge alone (src/test/kernel/test_kernel.cpp lines 674-679). The only `-signetblocktime` tests expect startup to fail (test/functional/feature_signet.py lines 112-113); no test anywhere sets `-signetseednode`.

## Does it matter

The combined promise — seeds preserved and the interval stored with a challenge — is verified nowhere at unit level. A version that dropped the seed copy, kept part of it, or stored an accepted interval wrongly passes every unit test read.

## What would fix it

Extend the existing custom-signet unit test (src/test/validation_tests.cpp lines 69-75): set a challenge, several `-signetseednode` values and an accepted `-signetblocktime`, construct the signet parameters, and assert the seed list and spacing match what was passed.

## Words I introduce

None.

# LSE-412637 working notes

- Lease: LSE-412637
- Task: TASK-1005911 / question ASK-039795 ("Do unit tests verify that ReadSigNetArgs preserves signet seed values while storing pow_target_spacing for a valid custom signet?")
- Baseline: R4 (`PIN-R4-net-node`, `shrincsnet/bitcoin-dev` commit `d8b78453361927175ce9c3c4465bd9294659f26a`)
- Target: `COD-net-node-signet-blocktime-option`
- Outcome: **finding** (`vector-gap`, informational). Answer to the question: **no**.

## Question checked

Does any unit test verify that ReadSigNetArgs preserves signet seed values
while storing pow_target_spacing for a valid custom signet — that is, a
unit test that passes `-signetchallenge` (a valid custom signet) together
with `-signetseednode` values and/or an accepted `-signetblocktime`, and
asserts the stored options (seeds preserved, spacing stored)?

**Answer: no.** No unit test in the pinned tree exercises either option at
all, together or apart, and none asserts the seeds list or a non-default
target spacing for signet. The coverage that exists is: one custom-signet
unit test with a challenge only; one default-arguments sanity check that
checks the two-weeks-multiple invariant for the default 600-second spacing;
one kernel C-API test with a challenge only; and, outside unit tests, one
functional test whose two `-signetblocktime` assertions both require node
startup to fail. No test anywhere sets `-signetseednode`.

## Reproduction

Fresh shell, clean checkout of the pinned commit (the clone used for this
lease; `git rev-parse HEAD` = the pin, `git status --porcelain` empty). A
python script written for this check,
`verify_readsignetargs_coverage.py`, re-ran every search and printed every
excerpted line; it finished `ALL CHECKS PASSED`. The script and its full
transcript are committed beside this record
(`evidence/verify_readsignetargs_coverage.py`,
`evidence/readsignetargs-coverage.txt`). Its statements, in order:

[PASS] HEAD is the pinned commit
[PASS] working tree is clean (git status --porcelain empty)
[PASS] no pow_target_spacing / signetseednode match in src/test src/bench
[PASS] no vSeeds / DNSSeeds / GetDNSSeeds match in src/test
[PASS] no SigNetOptions match in src/test src/bench
[PASS] no -signetseednode use anywhere in the test trees

Key raw outputs (commands run with git grep in the checkout):

```
$ git grep -n -E "pow_target_spacing|signetseednode" -- src/test src/bench
(no matches)
$ git grep -n "SigNetOptions" -- src/test src/bench
(no matches)
$ git grep -n -E "vSeeds|DNSSeeds|GetDNSSeeds" -- src/test
(no matches)
$ git grep -n "signetblocktime" -- test
test/functional/feature_signet.py:111:        self.log.info("Test that -signetblocktime needs a custom signet and a value that divides two weeks")
test/functional/feature_signet.py:112:        self.nodes[0].assert_start_raises_init_error(extra_args=["-signetblocktime=150"], expected_msg="Error: -signetblocktime needs a custom signet: set -signetchallenge.")
test/functional/feature_signet.py:113:        self.nodes[0].assert_start_raises_init_error(extra_args=["-signetchallenge=51", "-signetblocktime=11"], expected_msg="Error: -signetblocktime must be a number of seconds that divides two weeks, not '11'.")
$ git grep -n "signetseednode" -- test src/test src/bench
(no matches)
```

`signetseednode` in `src/` occurs only in the parser (src/chainparams.cpp
lines 109-110) and the help text (src/chainparamsbase.cpp line 27);
`signetblocktime` in `src/` only in the parser (lines 123, 125, 130) and the
help text (line 26).

## Pinned (in the pin path list) and supporting reads

Pinned sources (all five blobs recomputed with `git rev-parse HEAD:<path>`
in the clean checkout; all five match the hashes recorded in the pin file):

| Path | Blob | Lines used |
|---|---|---|
| `src/chainparams.cpp` | `bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7` | 107-135 |
| `src/kernel/chainparams.cpp` | `485b51301810b5da4cb362e265fe582821df3d91` | 477-522 |
| `src/kernel/chainparams.h` | `24bb3c4ec82831d50fa5b907d42c1a1469ae45f8` | 149-155 |
| `src/test/p2mr_tests.cpp` | `ca0e2ed550a0428f227bc8214aacd1a8085b41d5` | 271-276 |
| `doc/p2mr-pqc.md` | `3b020bd70810c933a4b8315e2915e1bd0ffa10ea` | 227-233 |

Same commit, outside the pin path list (named in evidence, not in pins;
blobs recomputed with `git rev-parse HEAD:<path>` in the clean checkout):

| Path | Blob | Lines used |
|---|---|---|
| `src/test/validation_tests.cpp` | `268529fd8021a129b6b9f7ca9d0948ae03d750c9` | 69-75 |
| `src/test/pow_tests.cpp` | `e75d1e345a4a9c9eeb82e44170835d293ae7d8f2` | 160-186, 208-211 |
| `src/test/versionbits_tests.cpp` | `2cf116008c1cb0f0aacf3484293ead3cf7574ee4` | 449-450 |
| `src/test/kernel/test_kernel.cpp` | `884c6912bf52f678a01b8276f077451f62333925` | 674-679 |
| `src/kernel/bitcoinkernel.cpp` | `4c73fdc00e9bf1d3a1a168ca047da767a3f1ce7f` | 863-871 |
| `src/test/fuzz/signet.cpp` | `e3cf7d74099685320ecd72f20b3f8b236f271d53` | 20-26 |
| `test/functional/feature_signet.py` | `df9f5794eccb0e912ae3c594a490cb021e3d741a` | 111-113 |
| `test/functional/tool_signet_miner.py` | `cb22dd927e33b94328a951dd986c8fa9d02ac862` | read for both option names |
| `src/chainparamsbase.cpp` | `7d8e952610577922aa85a6f52182469205e0f7bf` | 26-27 |
| `src/test/blockmanager_tests.cpp` | `2eea73d04d318c9b19d0c7888103257d042203a6` | 32 |
| `src/test/fuzz/versionbits.cpp` | (read) | 85 |
| `src/test/fuzz/utxo_snapshot.cpp` | (read) | 73 |
| `src/test/argsman_tests.cpp` | (read) | 844-845 |
| `src/test/key_io_tests.cpp` | (read) | 140 |

## Unit-test inventory at the pinned commit

Every construction site of signet chain parameters under `src/test`
(`git grep -n -E "CreateChainParams|ChainType::SIGNET|btck_chain_parameters_create" -- src/test`),
with what it exercises:

| Site | Signet construction | Seeds / spacing exercised |
|---|---|---|
| `src/test/validation_tests.cpp:73` (`signet_parse_tests`) | `CreateChainParams(signet_argsman, SIGNET)`; the only argument set is `ForceSetArg("-signetchallenge", "51")` (L72) | Neither; asserts `signet_challenge` and SignetTxs solutions only (L75-120) |
| `src/test/pow_tests.cpp:210` (`ChainParams_SIGNET_sanity`) | `sanity_check_chainparams(*m_node.args, SIGNET)`; fixture arguments set no signet option | Neither; L169 checks `nPowTargetTimespan % nPowTargetSpacing == 0` for the default 600 s only, plus genesis-hash and powLimit bounds (L160-186) |
| `src/test/kernel/test_kernel.cpp:676-677` | C-API `ChainParams` for default signet and for a challenge (`51`); `create_signet` (bitcoinkernel.cpp L863-871) sets `.challenge` only, so spacing stays 600 s (kernel/chainparams.cpp L522) and seeds stay unset | Neither |
| `src/test/p2mr_tests.cpp:271-276` | `CreateChainParams(*m_node.args, SIGNET)` on fixture arguments | Neither; asserts the default Tripwire script and `P2MRHeight == INT_MAX` |
| `src/test/versionbits_tests.cpp:449-450` | `CreateChainParams(*m_node.args, SIGNET)` on fixture arguments | Neither; asserts deployment constants |
| `src/test/fuzz/signet.cpp:20-26` | `MakeNoLogFileContext<>(ChainType::SIGNET)`, default testing setup | Neither; fuzzes `CheckSignetBlockSolution`/`SignetTxs::Create` |
| `src/test/fuzz/versionbits.cpp:85`, `src/test/fuzz/utxo_snapshot.cpp:73` | MAIN / REGTEST only | Not applicable |
| `src/test/argsman_tests.cpp:844-845`, `src/test/key_io_tests.cpp:140`, `src/test/blockmanager_tests.cpp:32`, `src/test/validation_tests.cpp:50,58,133` | Signet appears only as a network-name string or is absent; other chains are used | Not applicable |

No other unit-test entry point passes arguments to ReadSigNetArgs.

## The behaviour that goes unverified

- `ReadSigNetArgs` (src/chainparams.cpp L107-135):
  - L109-111: every `-signetseednode` value is copied into `options.seeds`;
  - L123-132: with `-signetchallenge` set, a `-signetblocktime` value that is
    positive, at most `14 * 24 * 60 * 60` and divides it is stored into
    `options.pow_target_spacing`;
  - the two storages are independent members of the same options struct
    (`SigNetOptions`, src/kernel/chainparams.h L149-155).
- `SigNetParams` (src/kernel/chainparams.cpp L477-522):
  - default seeds and fixed seeds are installed only when the challenge is
    unset (L477-481);
  - L507-509: `if (options.seeds) vSeeds = *options.seeds;` — a replacement;
  - L521-522: `nPowTargetTimespan = 14 * 24 * 60 * 60` and
    `nPowTargetSpacing = options.pow_target_spacing.value_or(10 * 60)`.

So for a valid custom signet the parser is the only component that turns both
arguments into stored state, and nothing in the unit-test tree observes that
state.

## Wrong versions that pass the existing tests

Statements about the tests read, not about all conceivable tests:

| Wrong version | Documented result | Wrong result | Existing tests still pass? |
|---|---|---|---|
| Drop the seed copy (L109-111) or keep only one of several entries | all `-signetseednode` values reach the seed list | missing/partial seed list | Yes: no test sets `-signetseednode` anywhere |
| Store the accepted block time into nothing, or into the wrong field | spacing = requested interval | spacing = 600 s for a custom signet | Yes: `signet_parse_tests` sets no block time; the sanity check sees only the default spacing; `feature_signet.py` L112-113 assert rejection paths only |
| Clear seeds when a spacing is stored (or vice versa) | seeds and spacing both stored | one of them lost | Yes: no test ever sets both, or either one, through the parser |

## Prior records and how this check extends them

- `FND-336884` (accepted, informational): the documented P2MR custom signet
  is started by no test. It covers the combined recipe through the P2MR
  lens; it does not examine `-signetseednode` and does not enumerate the
  unit-test entry points for the parser's storage contract.
  This check works the parser itself and the seeds dimension.
- `GRV-212557`: only production code builds `SigNetOptions` and nothing in
  `src/test` or `src/bench` writes the options directly. This check adds the
  argument-driven path: no unit test feeds either option through
  ReadSigNetArgs either, and none asserts what it stores.
- `FND-340248`: the signet miner tool tests run with default 600-second
  spacing — a different surface (`contrib/signet/miner`).
- `FND-344277`: only the argument parser validates the spacing; the kernel
  C API always creates 600-second spacing. Consistent with this record; the
  C-API unit test therefore cannot observe custom spacing.
- `GRV-182014`, `GRV-183087`, `GRV-188524`: runtime parser behaviour (seeds
  copied verbatim; read order seeds, challenge, block time), not test
  coverage.
- `TASK-125487` asked only about boundary-value coverage (1, 1,209,600,
  0, 1,209,601, non-divisors) of the block-time parse; storage verification
  for a valid custom signet, and the seeds option, are outside it. No merged
  record answers it.

Nearest records were checked with MCP `duplicate_check` on this title; it
reported no duplicate (nearest: `GRV-188524`, `GRV-182014`,
`GRV-183087`, `GRV-188165`, `GRV-178904` — all parser-behaviour records).

## Why a finding rather than a null result

The question asks whether tests verify a stated behaviour. They do not, and
the project has accepted exactly this genre of record on this target as an
informational test-coverage finding (`FND-336884`: no test starts the
documented custom signet; `FND-340248`: the miner tests never set a custom
block time). The behaviour is documented in the source itself (option help
text and `doc/p2mr-pqc.md`), implemented in the pinned tree, and unverified
with a reproducible, purely textual evidence trail, so it is handed in as a
`vector-gap` finding rather than a graveyard record.

## Limits

- Static inspection and text searches at the pinned commit; no node was
  built or run (operator instructions).
- The wrong-version analysis models the assertions of the tests actually
  read; it does not claim no possible future test would catch those changes.
- Functional tests were searched for both option names but not read line by
  line beyond `feature_signet.py` and the miner/tool files cited by earlier
  records; the searches show no other use of either option in `test/`.
