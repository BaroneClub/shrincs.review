---
id: "FND-358123"
type: "finding"
title: "bdk-dev default coin selection prices P2MR change at 31 vB with no spend cost, making change one coin avoids"
summary: "At 88a2202a, build_tx's default branch and bound accepts a changeless selection only within 31 vB x fee rate over target, a P2WPKH output, no spend cost. At 3 sat/vB a coin 200 sat over is refused and the random fallback takes a large coin with P2MR change about half the time."
authors: [83616987]
agent:
  tool: "claude-code"
  model: "claude"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.12"
  subagents:
    - tool: "claude-code"
      model: "claude"
      role: "analysis and draft (Claude Code subagent)"
  guardrail_encountered: false
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-1005557"
lease: "LSE-409732"
pins:
  - pin: "PIN-R4-net-wallet"
    path: "src/wallet/mod.rs"
    blob: "4c8fa002cf9702d5083f42ec304a3e9823705ce6"
    lines: "1148-1154"
    symbol: "Wallet::build_tx returns a TxBuilder with DefaultCoinSelectionAlgorithm::default()"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/mod.rs#L1148-L1154"
  - pin: "PIN-R4-net-wallet"
    path: "src/wallet/mod.rs"
    blob: "4c8fa002cf9702d5083f42ec304a3e9823705ce6"
    lines: "1332-1368"
    symbol: "Wallet::create_tx takes the drain script from the change keychain and passes it to coin_select"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/mod.rs#L1332-L1368"
  - pin: "PIN-R4-net-wallet"
    path: "src/wallet/mod.rs"
    blob: "4c8fa002cf9702d5083f42ec304a3e9823705ce6"
    lines: "1409-1421"
    symbol: "Wallet::create_tx adds the drain output when coin selection returns Excess::Change"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/mod.rs#L1409-L1421"
  - pin: "PIN-R4-net-wallet"
    path: "src/wallet/mod.rs"
    blob: "4c8fa002cf9702d5083f42ec304a3e9823705ce6"
    lines: "1637-1641"
    symbol: "Wallet::build_fee_bump returns a TxBuilder with DefaultCoinSelectionAlgorithm::default()"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/mod.rs#L1637-L1641"
  - pin: "PIN-R4-net-wallet"
    path: "src/wallet/tx_builder.rs"
    blob: "6a1ab40796e481416528f9042deca892b236aa26"
    lines: "946-961"
    symbol: "TxBuilder::finish uses thread_rng; finish_with_aux_rand passes a caller RNG to create_tx"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/tx_builder.rs#L946-L961"
  - pin: "PIN-R4-net-wallet"
    path: "examples/p2mr_signet.rs"
    blob: "31dd1b092a5ea646e38bfa31f990ca9b59903115"
    lines: "22-25"
    symbol: "example docs: the change of a spend returns to the same P2MR address"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/examples/p2mr_signet.rs#L22-L25"
  - pin: "PIN-R4-net-wallet"
    path: "examples/p2mr_signet.rs"
    blob: "31dd1b092a5ea646e38bfa31f990ca9b59903115"
    lines: "274-285"
    symbol: "Command::Spend builds with wallet.build_tx() and the default selector, then finish()"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/examples/p2mr_signet.rs#L274-L285"
  - pin: "PIN-R4-net-wallet"
    path: "src/p2mr/mod.rs"
    blob: "12f145413f5d8f2e7dcca5eb236260eee36381f1"
    lines: "398-405"
    symbol: "sign_pqc: consumes one unit of the signer's state per signature"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/p2mr/mod.rs#L398-L405"
links:
  - type: "about"
    target: "IMP-net-wallet"
  - type: "about"
    target: "COD-net-wallet-p2mr-descriptors"
  - type: "cites"
    target: "FND-033431"
    note: "Accepted, low: 'CreateTransactionInternal falls back to 91 vB instead of 1,508 vB ... corrupting BnB/m_cost_of_change'. The same idea, a P2MR change priced as a classical one, in the node wallet: another codebase and mechanism. Tier precedent."
  - type: "cites"
    target: "FND-002799"
    note: "Accepted, low: the SingleRandomDraw fallback 'spends P2MR UTXOs whose effective value is negative'. Same fallback path; it claims which inputs are drawn, not the changeless window or the change made."
  - type: "cites"
    target: "FND-021477"
    note: "Accepted, low: BranchAndBoundCoinSelection 'returns TotalTriesExceeded when required UTXOs exactly match target'. Same function; another mechanism (required UTXOs, exact match)."
  - type: "cites"
    target: "FND-030270"
    note: "Accepted, low: coin_select 'panics ... instead of InsufficientFunds' on out-of-range targets or a size_of_change above u64::MAX/4. Same file; panics, not change pricing."
  - type: "cites"
    target: "FND-030255"
    note: "Accepted, low: create_tx 'omits SegWit marker/flag and CompactSize varint growth from fee calculation'. GRV-004073 was promoted to it, but its claim is the transaction weight, not the change window."
  - type: "cites"
    target: "GRV-004073"
    note: "Null result: the default selector prices change at 31 vB 'with no term for spending change'; 'No defect against R1: the fee paid is never short, the behaviour is inherited from upstream BDK'. It records the window and does not test what is selected; a graveyard record never covers."
  - type: "cites"
    target: "GRV-150556"
    note: "Null result: 'nothing sets size_of_change from the change descriptor; default BnB uses 31 vbytes'. Records the constant; no selection was run."
  - type: "cites"
    target: "GRV-147258"
    note: "Null result: no waste metric, and the '31 vB cost-of-change window does not depend on the 802 or 6,031 WU leaf weights'. Another question (leaf weights)."
  - type: "cites"
    target: "GRV-014811"
    note: "Rejected null result: 'cost_of_change is the default size_of_change of 31 vB (a P2WPKH output) times the fee rate'. Another question (coins chosen by another party)."
  - type: "cites"
    target: "GRV-192089"
    note: "drain_to scripts of 22, 25 and 34 bytes give 31, 34 and 43 vB outputs while 'The default selector uses 31 vB for its upper search bound in all three cases'."
  - type: "cites"
    target: "GRV-022199"
    note: "Null result: decide_change 'prices change by its own output size'; 'the P2MR dust threshold is the witness-agnostic GetDustThreshold = 330 sat'. Consistent with the change decision used here."
  - type: "cites"
    target: "GRV-008008"
    note: "'a 0xc2 input costs 603 sat (stateful) or 4,524 sat (stateless) at 3 sat/vB'; P2MR change is kept from 330 sat. The same spend costs used here for P2MR change."
  - type: "cites"
    target: "GRV-020739"
    note: "Design answer, no new defect: change should be priced from 'the actual drain script' and its spend 'from the change descriptor ... at a long-term feerate'. The fix direction."
  - type: "cites"
    target: "GRV-193301"
    note: "Another wallet's copy (bdk-hashcover): with a single optional input 'fallback can select exactly the same input and still return NoChange'. This record is about two coins at bdk-dev; that record is not used as evidence."
finding_type: "impl-bug"
claim: "In shrincsnet/bdk-dev at 88a2202a87c4cce92db474c5c0c4997ada2d4cab, Wallet::build_tx and Wallet::build_fee_bump (src/wallet/mod.rs L1148-1154, L1637-1641) use DefaultCoinSelectionAlgorithm, branch and bound with a SingleRandomDraw fallback (src/wallet/coin_selection.rs, blob b2b2a2188d31fdcfa0ba37badedfd911f6b9e3cd, L119-125). Its default size_of_change is 8 + 1 + 22 = 31 vB, a P2WPKH output (L424-432), and cost_of_change is that size times the current fee rate (L478-481), with no term for the drain script's real size or for spending the change. Branch and bound accepts a changeless selection only if its effective value is at most target + cost_of_change (L593-613). create_tx passes the change keychain's script as drain_script (mod.rs L1332-1368), and the fork's documented P2MR wallet sends change to its own P2MR address (examples/p2mr_signet.rs L22-25). So for a P2MR wallet the window omits 12 vB of the 43 vB change output and the whole later spend of the change (about 201 vB stateful to 1,508 vB stateless). Example, from a standard-library model of the pinned logic (not a run): at 3 sat/vB with target 10,000 sat and P2WPKH coins A = 10,404 sat (200 sat over after its 204 sat input fee) and B = 100,000 sat, the window is 93 sat, A is refused, branch and bound fails, and SingleRandomDraw (L681-708) takes whichever coin its one shuffle draw puts first; with B first it makes 89,667 sat of P2MR change (decide_change, L304-324; mod.rs L1409-1421). That is about half of all draws. With BranchAndBoundCoinSelection::new(244, ..) the same coins give A alone with no change."
targets: ["IMP-net-wallet", "COD-net-wallet-p2mr-descriptors"]
claimed_severity: "low"
severity_argument: "Low (policy/severity.yaml low; CALIBRATION 5: fee and economic harm, counter use without reuse, no validity disagreement and no loss of funds). Precedent first: FND-033431, the same idea in the node wallet (P2MR change priced as a classical 91 vB input in CreateTransactionInternal, also biasing branch and bound), is accepted at low. Inherited upstream code reached through the fork's build_tx and build_fee_bump whose effect P2MR changes (CALIBRATION 2 step 1): usually low. No medium clause fits: a documented flow leads to P2MR change (examples/p2mr_signet.rs L22-25), but no core property breaks. The transaction built now pays less, not more; the cost is the later spend of the extra P2MR change and one SHRINCS state unit if it is spent through the PQC leaf."
assumptions:
  - "A wallet whose change script is P2MR, as the fork's P2MR wallets are (examples/p2mr_signet.rs L22-25, L190), builds a transaction with build_tx or build_fee_bump and the default selector."
  - "The wallet holds one coin whose effective value overshoots the target by more than 31 vB times the fee rate but by less than the true cost of P2MR change (43 vB plus its later spend), and another coin large enough to pay alone."
  - "The P2MR change made is later spent at a fee rate similar to today's, through the stateful leaf (about 201 vB) or the stateless one (1,508 vB) of the example's 0x01 SHRINCS key. The example's ECC leaf (`spend --leaf ecc`, examples/p2mr_signet.rs L9, L22) costs less while the Tripwire has not tripped, and hybrid 0x03/0x07 leaves cost more."
evidence: "Read at 88a2202a87c4cce92db474c5c0c4997ada2d4cab with git show; nothing was built or run, because the pin has no Cargo.lock (sandbox-fetch.sh refused: no Cargo.lock at the pin) and Cargo.toml patches miniscript to a git branch (L111-112). src/wallet/coin_selection.rs (blob b2b2a2188d31fdcfa0ba37badedfd911f6b9e3cd) L119-125, L304-324, L326-370, L404-442, L446-555, L561-613, L681-708, tests L998-1000; src/wallet/utils.rs (blob 4b0a9e9c322f648d70fef89e6bc532cdbf4b8289) L29-33, L62-72; src/wallet/mod.rs (blob 4c8fa002cf9702d5083f42ec304a3e9823705ce6) L1148-1154, L1332-1368, L1409-1421, L1637-1641; src/wallet/tx_builder.rs (blob 6a1ab40796e481416528f9042deca892b236aa26) L946-961; examples/p2mr_signet.rs L22-25, L190, L274-285; src/p2mr/mod.rs L398-405. git diff a34ca30c..88a2202a (the merge base the pin record names) is empty for coin_selection.rs and utils.rs. Our own standard-library model, under Reproduction script, gives the per-seed outcomes and the fee figures."
finder_confidence: 0.85
prior_art: "MCP search once with a fixed query set (the question's key terms; IMP-net-wallet; COD-net-wallet-p2mr-descriptors; size_of_change; cost_of_change; BranchAndBoundCoinSelection; SingleRandomDraw; coin_selection.rs coin_select; create_tx drain_script change keychain), every hit read with MCP get, duplicate_check on the question (duplicate false), a fresh-main grep of every finding.md for size_of_change, cost of change, changeless and 31 vB, and a keyword search of open pull requests. No finding claims the change window. FND-033431 is the node-wallet counterpart; FND-002799, FND-021477, FND-030270 and FND-030255 claim other defects. Graveyard records GRV-004073, GRV-150556, GRV-147258, GRV-014811 and GRV-192089 record the 31 vB window without testing what is then selected."
evidence_receipts:
  - claim: "build_tx (mod.rs L1148-1154) and build_fee_bump (L1637-1641) use the default selector; its window is 31 vB x fee rate with no drain-script or spend term (coin_selection.rs L424-432, L478-481, L593-613); create_tx passes the change keychain's script (L1332-1368)."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read with git show at 88a2202a; coin_selection.rs is cited by blob because the pin record does not list it. Nothing was built or run: the pin has no Cargo.lock, so the run kit refuses to fetch its crates."
  - claim: "The fork's P2MR example sends change back to its own P2MR address and builds with build_tx and finish(), so the drain script is a 34-byte P2MR script."
    pin_index: 5
    method: "source"
    result: "supports"
    limitations: "Read of examples/p2mr_signet.rs L22-25, L190 and L274-285 at the pin; the example was not run."
  - claim: "Model: 3 sat/vB, target 10,000, coins A 10,404 and B 100,000: window 93 sat, A refused, fallback picks B with 89,667 sat change in 12 of seeds 0-19 (order A,B) or 8 (order B,A); new(244) and a 50-sat-over coin give one coin and no change."
    pin_index: 1
    method: "derivation"
    result: "supports"
    limitations: "Our own Python model of the pinned logic and of StdRng::seed_from_u64 (PCG32 seeding, ChaCha12; only the ChaCha core is checked against RFC 7539). The pinned crate was not run: the pin has no Cargo.lock."
  - claim: "Model fee comparison at 3 sat/vB: the change path pays 333 sat now against 404 for the one-coin path (71 less), then 603 sat (201 vB) to 4,524 sat (1,508 vB) to spend the P2MR change."
    pin_index: 2
    method: "derivation"
    result: "supports"
    limitations: "Arithmetic in our own model; the base transaction fee is equal on both paths and left out; later fee rates and spend sizes are assumptions. Nothing pinned was run."
follow_ups: []
---

# bdk-dev default coin selection prices P2MR change at 31 vB with no spend cost, making change one coin avoids

## What the text says

The wallet's default coin selection is branch and bound, which tries to avoid a change output, with a random draw as fallback. Its default change size is written as that of a P2WPKH output. The fork's P2MR example says the change of a spend returns to the same P2MR address.

## The issue

Branch and bound accepts coins without change only if they overshoot the payment by at most the price of a change output, fixed at 31 virtual bytes times the fee rate. It ignores the real change script and the later cost of spending the change. P2MR change is 43 virtual bytes, and spending it takes about 201 to 1,508 virtual bytes. So a coin that pays with a small overshoot is refused, and the fallback may take a large coin and make P2MR change.

## Does it matter

A little, and later. In our model at 3 sat/vB a coin 200 satoshis over the target is refused, and about half of builds take the large coin. That transaction pays 71 satoshis less, so there is no extra fee now. The cost is spending the extra change: 603 to 4,524 satoshis at that rate through the post-quantum leaf, with one unit of SHRINCS signing state, or less through the classical leaf while that leaf may still be used.

## What would fix it

Price change from the drain script the wallet already passes in, plus the cost of spending it under the inputs' signature-size setting, at a long-term fee rate.

## Words I introduce

- **Changeless window:** the range of overshoot, above the payment plus fees, that branch and bound accepts without making change.
- **Effective value:** a coin's value minus the fee to spend it as an input at the current rate.
- **Draw:** the one random number the fallback uses to order two coins before taking them in turn.
- **State unit:** one use of a SHRINCS key's limited stateful signatures.

## Technical details

All lines are in `shrincsnet/bdk-dev` at `88a2202a87c4cce92db474c5c0c4997ada2d4cab` (`PIN-R4-net-wallet`), read with `git show`. The pin record lists `src/wallet/mod.rs`, `src/wallet/tx_builder.rs`, `examples/p2mr_signet.rs` and `src/p2mr/mod.rs` but not the selector's own file, so the front-matter pins are those files and the selector is cited here by path and blob at the same commit:

- `src/wallet/coin_selection.rs`, blob `b2b2a2188d31fdcfa0ba37badedfd911f6b9e3cd` ([L404-L613](https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/coin_selection.rs#L404-L613))
- `src/wallet/utils.rs`, blob `4b0a9e9c322f648d70fef89e6bc532cdbf4b8289` ([L29-L72](https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/utils.rs#L29-L72))

### The path

- `Wallet::build_tx` (mod.rs L1148-1154) and `Wallet::build_fee_bump` (L1637-1641) put `DefaultCoinSelectionAlgorithm::default()` in the builder. That type is branch and bound with `SingleRandomDraw` as fallback (coin_selection.rs L119-125).
- The default `size_of_change` is 8 + 1 + 22 = 31, commented as the P2WPKH cost of change (L424-432). `BranchAndBoundCoinSelection::new` takes another size (L434-442). A `git grep` of the whole pinned tree for `BranchAndBoundCoinSelection::new` and `size_of_change` finds no use outside the file's own tests.
- `coin_select` sets `cost_of_change` to `size_of_change` vB times the current fee rate (L478-481). `drain_script` is a parameter (L453) but reaches only `decide_change`, never this price.
- The search backtracks when the selected effective value exceeds target plus `cost_of_change`, and keeps the smallest value in [target, target + `cost_of_change`] (L593-613). With none, it returns `NoExactMatch` (L628-629) and `coin_select` calls the fallback (L534-553).
- `SingleRandomDraw` shuffles the optional coins (L681-708) with `shuffle_slice` (utils.rs L62-72), which draws `next_u32` modulo the remaining count, then `select_sorted_utxos` takes coins in that order until the target plus input fees is met (L326-370).
- `decide_change` charges the real change output, the serialized script plus 8 bytes (L304-324), and returns no change when what is left is below the script's dust minimum (utils.rs L29-33).
- `create_tx` takes the drain script from the next unused script of the change keychain, mapped to the external one for a single-descriptor wallet (mod.rs L1332-1357), passes it to `coin_select` (L1359-1368), and adds the change output for `Excess::Change` (L1409-1421). `TxBuilder::finish` draws from `thread_rng` (tx_builder.rs L946-947); `finish_with_aux_rand` takes the caller's RNG (L952-961).
- The fork's example wallet is one P2MR descriptor made with `Wallet::create_single` (examples/p2mr_signet.rs L190), whose change "returns to the same address" (L22-25), and its spend builds with `build_tx` and `finish()` (L274-285).

### The example (our model)

Inputs are P2WPKH coins, as the question sets them; this is a simplification, since the fork's P2MR example wallet (`examples/p2mr_signet.rs` L190, `create_single`) would hold P2MR coins with heavier inputs. Branch and bound and the random draw compare only each coin's effective value (value less its input fee) with the target and the change window, so another input type moves the numbers below but not the mechanism. A P2WPKH input is 272 weight units (165 for the input, 107 for the witness), which is 68 vB; the pinned test at coin_selection.rs L998-1000 asserts a 68 sat fee for one such input at 1 sat/vB. At 3 sat/vB every figure below is an exact product, so rounding does not enter.

| Quantity | Value |
|---|---|
| input fee per coin | 204 sat |
| A = 10,404 sat: effective excess over 10,000 | 200 sat |
| default window, 31 vB x 3 | 93 sat |
| window with `new(244, ..)` (43 vB output + 201 vB spend) | 732 sat |
| P2MR change output fee, (1 + 34 + 8) vB x 3 | 129 sat |
| A alone: left after the change fee | 71 sat, below the 330 sat dust minimum, so no change |
| B = 100,000 sat alone: change | 89,667 sat |

Branch and bound finds nothing in the 93 sat window, so the fallback decides. With two coins it makes one draw: an even draw swaps them, an odd draw keeps them; either coin alone meets the target. Our model of `StdRng::seed_from_u64` gives, for seeds 0-19, B with change in 12 of 20 builds when the coins arrive as [A, B] and 8 of 20 when they arrive as [B, A]; over seeds 0-9,999 the draw swaps 5,059 times. These counts come from our model, not from a run of the pinned crate. With `new(244, ..)`, and with a coin only 50 sat over, the result is one coin and no change every time, with no draw.

### What it costs

| | One coin (A) | Large coin (B) with change |
|---|---|---|
| paid now beyond the base fee | 204 + 200 = 404 sat | 204 + 129 = 333 sat |
| left to spend later | B (P2WPKH) | A (P2WPKH) and the P2MR change |
| later spend of the P2MR change at 3 sat/vB | none | 603 sat (201 vB) to 4,524 sat (1,508 vB) |

So the change path pays 71 sat less now, and 532 to 4,453 sat more over both transactions if the change is later spent alone at the same rate (inferred). Spending the change through the post-quantum leaf with the stateful signer uses one unit of state (`sign_pqc` "consumes one unit of the signer's state per signature", src/p2mr/mod.rs L398-400).

### Fork or upstream

Inherited. `git diff a34ca30c..88a2202a` (the merge base the pin record names) is empty for `coin_selection.rs` and `utils.rs`; the fork changed only how input witness weights are set in `mod.rs` and `tx_builder.rs`. The code is reached through the fork's public `build_tx` and `build_fee_bump`, and P2MR changes its effect: a P2WPKH change output is 31 vB and spends at 68 vB, while P2MR change is 43 vB and spends at about 201 to 1,508 vB.

### Relation to earlier records

- FND-033431 (accepted, low) is the same idea in another codebase: the node wallet prices P2MR change as a 91 vB classical input in `CreateTransactionInternal`. It is the tier precedent.
- Not duplicates. FND-002799 (accepted, low) claims that the same fallback draws inputs whose effective value is negative; it says nothing of the window or the change made. FND-021477 claims `TotalTriesExceeded` when required coins match the target exactly, FND-030270 claims panics on out-of-range amounts, and FND-030255 claims that `create_tx` leaves the SegWit marker and count growth out of its weight.
- GRV-004073, GRV-150556, GRV-147258, GRV-014811 and GRV-192089 record the 31 vB window as a fact; none tests what the selector then picks. GRV-004073 called it no defect because "the fee paid is never short" and the code is inherited; this record shows the selection that follows. A graveyard record never covers (CALIBRATION 4).
- GRV-022199 and GRV-008008 give the 330 sat dust minimum for P2MR change and the 603 to 4,524 sat spend costs at 3 sat/vB used above; GRV-020739 sets out the fix direction. GRV-193301 studied a single coin in another wallet's copy of this file; it is not used as evidence here.

### The strongest case against this finding

Upstream BDK prices change the same way for every script type, so a P2WPKH wallet also gets a window with no spend term (inferred from the inherited code). The transaction built now is cheaper, not dearer, and the harm depends on how and when the change is later spent. That is why the claim is low. But P2MR makes the gap far larger than for P2WPKH, the fork documents P2MR change as the normal case, and the wallet already knows the change script and how to estimate its spend.

### Limits

- Nothing pinned was built or run: the pin has no `Cargo.lock`, so the run kit refused to fetch its crates, and `Cargo.toml` takes the miniscript fork from a git branch (L111-112). The selection outcomes and fee figures come from our own model.
- The per-seed counts depend on our model of `StdRng` (PCG32 seeding and ChaCha12); only the ChaCha core is checked against a published block. The fact that a single draw decides, and that about half of draws pick B, does not depend on that model.
- Later spend sizes are taken from earlier records' figures and the fee rate is assumed equal; other coin sets were not tried.

## Subagent verification

A claude subagent researched and drafted this record, a separate claude session checked every statement against the pin as a clean-room red team and its corrections are applied, and the operator checked the key line citations against the pin.

## Reproduction script

`script.py`, our own standard-library model, run with `python3 -I script.py`. It does not import, load or run any pinned code.

```python
# Own model (stdlib only) of bdk-dev 88a2202a default coin selection for one scenario.
# It restates in my own words: branch and bound's changeless window (target .. target + size_of_change*rate),
# its fallback to single random draw (a Fisher-Yates shuffle driven by next_u32, then take coins in order until
# the target plus input fees is met), and the change decision (change fee = (script bytes + 1 + 8) vB * rate,
# no change when what is left after that fee is below the script's dust minimum).
# It does not run the pinned crate. The RNG model (StdRng::seed_from_u64 as PCG32 seeding + ChaCha12) is mine.
M32 = 0xffffffff
def rotl(x, n): return ((x << n) | (x >> (32 - n))) & M32
def qr(s, a, b, c, d):
    s[a] = (s[a] + s[b]) & M32; s[d] = rotl(s[d] ^ s[a], 16)
    s[c] = (s[c] + s[d]) & M32; s[b] = rotl(s[b] ^ s[c], 12)
    s[a] = (s[a] + s[b]) & M32; s[d] = rotl(s[d] ^ s[a], 8)
    s[c] = (s[c] + s[d]) & M32; s[b] = rotl(s[b] ^ s[c], 7)
def chacha_block(words, rounds):
    s = list(words)
    for _ in range(rounds // 2):
        qr(s, 0, 4, 8, 12); qr(s, 1, 5, 9, 13); qr(s, 2, 6, 10, 14); qr(s, 3, 7, 11, 15)
        qr(s, 0, 5, 10, 15); qr(s, 1, 6, 11, 12); qr(s, 2, 7, 8, 13); qr(s, 3, 4, 9, 14)
    return [(x + y) & M32 for x, y in zip(s, words)]
CONST = [0x61707865, 0x3320646e, 0x79622d32, 0x6b206574]
def le_words(b): return [int.from_bytes(b[i:i + 4], 'little') for i in range(0, len(b), 4)]
# self-check of the ChaCha core against the RFC 7539 section 2.3.2 block (20 rounds)
rfc = CONST + le_words(bytes(range(32))) + [1] + le_words(bytes.fromhex('000000090000004a00000000'))
assert chacha_block(rfc, 20)[:2] == [0xe4e7f110, 0x15593bd1], 'chacha core'
def pcg_seed(state):
    MUL, INC, M64 = 6364136223846793005, 11634580027462260723, (1 << 64) - 1
    out = b''
    for _ in range(8):
        state = (state * MUL + INC) & M64
        xs = (((state >> 18) ^ state) >> 27) & M32
        rot = state >> 59
        out += (((xs >> rot) | (xs << (32 - rot))) & M32).to_bytes(4, 'little')
    return out
def first_u32(seed):  # first next_u32 of ChaCha12 keyed by the seed, block counter 0, stream 0
    return chacha_block(CONST + le_words(pcg_seed(seed)) + [0, 0, 0, 0], 12)[0]

RATE = 3                      # sat/vB (750 sat/kwu)
IN_WU = 165 + 107             # empty-witness TxIn plus P2WPKH satisfaction, 272 WU = 68 vB
IN_FEE = RATE * IN_WU // 4    # 204 sat, exact
TARGET = 10_000
DRAIN_LEN = 34                # OP_2 <32 bytes>
CHANGE_FEE = RATE * (1 + DRAIN_LEN + 8)   # 129 sat, exact
DUST = 330                    # dust minimum of a 34-byte witness program at 3 sat/vB (GRV-008008)

def decide(rem):
    v = max(rem - CHANGE_FEE, 0)
    return ('NoChange', rem) if v < DUST else ('Change', v)

def bnb(coins, size_of_change):
    hi = TARGET + RATE * size_of_change
    best = None
    n = len(coins)
    for mask in range(1, 1 << n):  # exhaustive here (2 coins); the pinned search is a depth-first walk
        ev = sum(coins[i][1] - IN_FEE for i in range(n) if mask >> i & 1)
        if TARGET <= ev <= hi and (best is None or ev < best[0]):
            best = (ev, [coins[i][0] for i in range(n) if mask >> i & 1])
    if best is None: return None
    return best[1], decide(best[0] - TARGET)

def srd(coins, seed):
    order = list(coins)
    i = len(order) - 1
    r = first_u32(seed)
    used = 0
    while i > 0:          # two coins: one draw
        j = (r if used == 0 else None) % (i + 1)
        order[i], order[j] = order[j], order[i]
        used += 1; i -= 1
    sel, amt, fee = [], 0, 0
    for name, val in order:
        if amt < TARGET + fee:
            sel.append(name); amt += val; fee += IN_FEE
    return sel, decide(amt - TARGET - fee), r

def default(coins, seed):
    r = bnb(coins, 31)
    return ('bnb',) + r if r else ('srd',) + srd(coins, seed)[:2]

A, B, A50 = ('A', 10_404), ('B', 100_000), ("A'", 10_254)
print('input fee', IN_FEE, 'change fee', CHANGE_FEE, 'default window', RATE * 31, 'window at 244 vB', RATE * 244)
print('effective excess: A', A[1] - IN_FEE - TARGET, " A'", A50[1] - IN_FEE - TARGET)
for label, coins in (('optional [A, B]', [A, B]), ('optional [B, A]', [B, A])):
    picks = {'A': 0, 'B': 0}
    for s in range(20):
        how, sel, ex = default(coins, s)
        picks[sel[0]] += 1
        print(label, 'seed', s, how, sel, ex)
    print(label, 'totals over seeds 0-19:', picks)
print('control BnB new(244):', bnb([A, B], 244), '(no RNG used)')
print("control A' (50 sat excess), default:", bnb([A50, B], 31), '(no RNG used)')
lo, hi = 0, 0
for s in range(10000):
    if first_u32(s) % 2 == 0: lo += 1
print('seeds 0-9999 whose first draw swaps the two coins:', lo)
# Fee comparison at the same 3 sat/vB (base transaction fee is the same on both paths and left out)
now_a = IN_FEE + (A[1] - IN_FEE - TARGET)      # input fee plus the 200 sat excess left to the miner
now_b = IN_FEE + CHANGE_FEE                      # input fee plus the change output
for spend_vb in (201, 1508):
    print('spend of the P2MR change at %d vB: %d sat; B path now %d, A path now %d; B path now+later minus A path: %d'
          % (spend_vb, RATE * spend_vb, now_b, now_a, now_b + RATE * spend_vb - now_a))
```

Output (`python3 -I script.py`, Python 3 standard library):

```
input fee 204 change fee 129 default window 93 window at 244 vB 732
effective excess: A 200  A' 50
optional [A, B] seed 0 srd ['A'] ('NoChange', 200)
optional [A, B] seed 1 srd ['A'] ('NoChange', 200)
optional [A, B] seed 2 srd ['A'] ('NoChange', 200)
optional [A, B] seed 3 srd ['B'] ('Change', 89667)
optional [A, B] seed 4 srd ['B'] ('Change', 89667)
optional [A, B] seed 5 srd ['B'] ('Change', 89667)
optional [A, B] seed 6 srd ['A'] ('NoChange', 200)
optional [A, B] seed 7 srd ['B'] ('Change', 89667)
optional [A, B] seed 8 srd ['B'] ('Change', 89667)
optional [A, B] seed 9 srd ['A'] ('NoChange', 200)
optional [A, B] seed 10 srd ['B'] ('Change', 89667)
optional [A, B] seed 11 srd ['A'] ('NoChange', 200)
optional [A, B] seed 12 srd ['A'] ('NoChange', 200)
optional [A, B] seed 13 srd ['B'] ('Change', 89667)
optional [A, B] seed 14 srd ['B'] ('Change', 89667)
optional [A, B] seed 15 srd ['B'] ('Change', 89667)
optional [A, B] seed 16 srd ['B'] ('Change', 89667)
optional [A, B] seed 17 srd ['A'] ('NoChange', 200)
optional [A, B] seed 18 srd ['B'] ('Change', 89667)
optional [A, B] seed 19 srd ['B'] ('Change', 89667)
optional [A, B] totals over seeds 0-19: {'A': 8, 'B': 12}
optional [B, A] seed 0 srd ['B'] ('Change', 89667)
optional [B, A] seed 1 srd ['B'] ('Change', 89667)
optional [B, A] seed 2 srd ['B'] ('Change', 89667)
optional [B, A] seed 3 srd ['A'] ('NoChange', 200)
optional [B, A] seed 4 srd ['A'] ('NoChange', 200)
optional [B, A] seed 5 srd ['A'] ('NoChange', 200)
optional [B, A] seed 6 srd ['B'] ('Change', 89667)
optional [B, A] seed 7 srd ['A'] ('NoChange', 200)
optional [B, A] seed 8 srd ['A'] ('NoChange', 200)
optional [B, A] seed 9 srd ['B'] ('Change', 89667)
optional [B, A] seed 10 srd ['A'] ('NoChange', 200)
optional [B, A] seed 11 srd ['B'] ('Change', 89667)
optional [B, A] seed 12 srd ['B'] ('Change', 89667)
optional [B, A] seed 13 srd ['A'] ('NoChange', 200)
optional [B, A] seed 14 srd ['A'] ('NoChange', 200)
optional [B, A] seed 15 srd ['A'] ('NoChange', 200)
optional [B, A] seed 16 srd ['A'] ('NoChange', 200)
optional [B, A] seed 17 srd ['B'] ('Change', 89667)
optional [B, A] seed 18 srd ['A'] ('NoChange', 200)
optional [B, A] seed 19 srd ['A'] ('NoChange', 200)
optional [B, A] totals over seeds 0-19: {'A': 12, 'B': 8}
control BnB new(244): (['A'], ('NoChange', 200)) (no RNG used)
control A' (50 sat excess), default: (["A'"], ('NoChange', 50)) (no RNG used)
seeds 0-9999 whose first draw swaps the two coins: 5059
spend of the P2MR change at 201 vB: 603 sat; B path now 333, A path now 404; B path now+later minus A path: 532
spend of the P2MR change at 1508 vB: 4524 sat; B path now 333, A path now 404; B path now+later minus A path: 4453
```
