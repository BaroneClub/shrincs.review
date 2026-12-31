---
id: "FND-358107"
type: "finding"
title: "bdk-hashcover create_from_two_path_descriptor builds a wallet from tr() and sortedmulti with a 3-path key"
summary: "At 30a15c69, Wallet::create_from_two_path_descriptor documents an error for a non-2-path multipath descriptor, yet builds a wallet from tr(K/<0;1;2>/*,pk(L/<0;1>/*)) and wsh(sortedmulti(1,A/<0;1>/*,B/<0;1;2>/*)); neither keychain derives the 3rd path. Swapped counts error."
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
task: "TASK-1005553"
lease: "LSE-409716"
evidence_receipts:
  - claim: "make_two_path_descriptor_to_extract returns MultiPath only for a non-multipath descriptor or a split whose length is not 2, then returns the split entry at index 0 or 1; no step compares the keys' multipath path counts."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static reading with git show at 30a15c69 of params.rs L15-39 and L125-136, and of create_with_params and check_wallet_descriptor; the pinned code was not built or run."
  - claim: "The constructor's doc says it returns an error if the descriptor is not a 2-path multipath descriptor; the crate's test covers single-path, xprv, wpkh(<0;1;2>) and garbage input, and no test in the pin uses unequal multipath counts."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Reading of mod.rs L291-354 and L3720-3748, plus git grep at 30a15c69 over the whole tree for create_from_two_path_descriptor, new_two_path and '<0;1;2>'; callers outside the pin were not searched."
  - claim: "into_single_descriptors takes the number of copies from the first multipath key it visits and errors only when a later key lacks the chosen path index; Tr visits leaf keys before the internal key."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Reading with git show at miniscript branch 6db34cb1 of src/descriptor/mod.rs L869-922 and tr.rs L643-650; sortedmulti.rs L109-113 and segwitv0.rs L285-292 for written key order. Not compiled or run."
  - claim: "An own stdlib model of the constructor path gives Ok(wallet) with paths 0 and 1 only for tr(K/<0;1;2>/*,pk(L/<0;1>/*)) and wsh(sortedmulti(1,A/<0;1>/*,B/<0;1;2>/*)), MultipathDescLenMismatch for the swapped counts, and MultiPath for wpkh(K/<0;1;2>/*)."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Model of the logic, not the pinned code: the pin has no Cargo.lock, so sandbox-fetch refuses it, and the miniscript branch's two lockfiles fail cargo vendor --locked. Parse and network acceptance are taken from reading."
pins:
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/wallet/params.rs"
    blob: "b07425885168a8165207ceee938f59a8497e6ee5"
    lines: "15-39"
    symbol: "make_two_path_descriptor_to_extract: is_multipath, into_single_descriptors, len != 2 check, index selection"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/wallet/params.rs#L15-L39"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/wallet/mod.rs"
    blob: "4f5bac55ad034d712456f06d1a67939639d6fc8d"
    lines: "291-354"
    symbol: "Wallet::create_from_two_path_descriptor (documented errors L302-304) and Wallet::create_with_params"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/wallet/mod.rs#L291-L354"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/wallet/mod.rs"
    blob: "4f5bac55ad034d712456f06d1a67939639d6fc8d"
    lines: "3720-3748"
    symbol: "test_create_two_path_wallet_invalid_descriptor"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/wallet/mod.rs#L3720-L3748"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/descriptor/mod.rs"
    blob: "c06a0a7c97daeae2a0b82cdb6bd23ea4d35bacd9"
    lines: "306-340"
    symbol: "check_wallet_descriptor: hardened steps, leftover multipath, sanity_check"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/descriptor/mod.rs#L306-L340"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mod.rs"
    blob: "c1f344b69d164eaeb1b79b362cd12fe56a352305"
    lines: "869-922"
    symbol: "Descriptor::into_single_descriptors"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mod.rs#L869-L922"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/tr.rs"
    blob: "faf943931852b30d043459c8e520fb2b297cfa64"
    lines: "643-650"
    symbol: "Tr::for_each_key: script-leaf keys before the internal key"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/tr.rs#L643-L650"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/sortedmulti.rs"
    blob: "5b7079292636f79a553612fdee4a0c055b7e9e4b"
    lines: "109-113"
    symbol: "SortedMultiVec::for_each_key: keys in written order"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/sortedmulti.rs#L109-L113"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/segwitv0.rs"
    blob: "b04c1ad3a080d6202745572290c6087dede64bbf"
    lines: "285-292"
    symbol: "Wsh::for_each_key delegates to the sortedmulti key list"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/segwitv0.rs#L285-L292"
links:
  - type: "about"
    target: "COD-bdk-hashcover-wallet-integration"
  - type: "about"
    target: "IMP-bdk-hashcover"
  - type: "cites"
    target: "FND-163958"
    note: "Accepted, low. Claims that for a tr() descriptor with internal key <0;1;2> and one leaf key <0;1>, 'into_single_descriptors returns Ok with two descriptors, dropping the internal key's third path'. Its claim is the miniscript split; it does not name the wallet constructor, its documented refusal or the params.rs count check. Its fix would also close this case."
  - type: "cites"
    target: "FND-166027"
    note: "Accepted, low. Claims wsh(sortedmulti) with mismatched counts parses and 'into_single_descriptors uses the first key's 2 paths, returns 2 descriptors, dropping the 3rd silently'. The miniscript split again, not the wallet constructor."
  - type: "cites"
    target: "FND-320267"
    note: "Accepted, medium. Names create_from_two_path_descriptor and states 'bdk-hashcover invokes it before checking len != 2'; its claim is memory and CPU amplification before that check, not acceptance of unequal path counts."
  - type: "cites"
    target: "FND-247238"
    note: "Maintainer decision, low. The tr() split 'drops a leaf's third multipath path silently in one leaf order'; miniscript only, no wallet constructor."
  - type: "cites"
    target: "FND-026552"
    note: "Accepted, low. The same parse gap for sortedmulti and tr in shrincsnet/rust-miniscript-dev, another repository."
  - type: "cites"
    target: "GRV-105011"
    note: "mr() 'already rejects unequal multipath counts at parse time; tr() gap is FND-163958'. Why mr() is outside this claim."
finding_type: "impl-bug"
claim: "In SatoshiPortal/bdk-hashcover at 30a15c6995f0318682f0fbda78baf60ad2d5305c, with miniscript patched to branch commit 6db34cb14f8b40e9a9603f52b5036f554a472d39, Wallet::create_from_two_path_descriptor (src/wallet/mod.rs L325-330) documents that it returns an error if the descriptor is 'not a 2-path multipath descriptor' (L302-304). Its extractor make_two_path_descriptor_to_extract (src/wallet/params.rs L15-39) refuses only a non-multipath descriptor (L25-27) or a split whose length is not 2 (L33-35) and does not compare the keys' path counts. into_single_descriptors (miniscript src/descriptor/mod.rs L869-922) takes the count from the first multipath key it visits, and Tr visits leaf keys before the internal key (tr.rs L643-650) while wsh(sortedmulti) visits keys as written. So for tr(K/<0;1;2>/*,pk(L/<0;1>/*)) and wsh(sortedmulti(1,A/<0;1>/*,B/<0;1;2>/*)) with tpub keys on Testnet, the split returns two descriptors, the length check passes, check_wallet_descriptor (src/descriptor/mod.rs L306-340) finds nothing, and create_wallet_no_persist returns a wallet whose External keychain uses path 0 and Internal path 1 of every key; path 2 of K (or B) is derived by neither keychain and no error is returned. With the counts swapped, the same call returns Err(Miniscript(MultipathDescLenMismatch)); wpkh(K/<0;1;2>/*) returns Err(MultiPath) as the crate's test expects (L3738-3742)."
targets: ["COD-bdk-hashcover-wallet-integration", "IMP-bdk-hashcover"]
claimed_severity: "low"
severity_argument: "Low (policy/severity.yaml low row). CALIBRATION 1 case 3: the code breaks its own documented contract (an error is promised, a wallet is returned). Precedent first: the closest decided findings with the same mechanism and kind of impact, FND-163958 and FND-166027 (the split one layer down), were accepted at low. No medium clause fits: the input already breaks BIP 389's equal-length rule, no key or counter is exposed, and no defined address on the dropped branch exists for the two-path key. The code is unchanged since the pin's evaluation diff base and reached through the fork's public API (CALIBRATION 2.1), which keeps it at low."
assumptions:
  - "A caller passes a multipath descriptor whose keys have 2 and 3 paths to create_from_two_path_descriptor, by mistake or from another tool, and relies on the documented error to catch input that is not 2-path."
  - "The keys are tpub keys and the network is Testnet, so the network-kind check passes; the keys are distinct, so sanity_check on each split descriptor passes."
  - "Parse acceptance of these tr() and sortedmulti shapes is as read here and as FND-163958 and FND-166027 state; it was not run."
evidence: "Read with git show and git grep, nothing built or run. PIN-EXT-ext-bdk-hashcover at 30a15c6995f0318682f0fbda78baf60ad2d5305c: src/wallet/params.rs (blob b07425885168a8165207ceee938f59a8497e6ee5) L15-39, L125-136, L193-195; src/wallet/mod.rs (blob 4f5bac55ad034d712456f06d1a67939639d6fc8d) L291-354, L3720-3748; src/descriptor/mod.rs (blob c06a0a7c97daeae2a0b82cdb6bd23ea4d35bacd9) L82-102, L134-210, L306-340; Cargo.toml [patch.crates-io] miniscript rev 6db34cb1. PIN-EXT-ext-bdk-hashcover-miniscript at 6db34cb14f8b40e9a9603f52b5036f554a472d39: src/descriptor/mod.rs (blob c1f344b69d164eaeb1b79b362cd12fe56a352305) L723-788, L869-922; src/descriptor/tr.rs (blob faf943931852b30d043459c8e520fb2b297cfa64) L643-650; src/descriptor/sortedmulti.rs (blob 5b7079292636f79a553612fdee4a0c055b7e9e4b) L109-113; src/descriptor/segwitv0.rs (blob b04c1ad3a080d6202745572290c6087dede64bbf) L285-292; src/miniscript/context.rs L273-307; src/lib.rs L171. Whole-tree git grep at 30a15c69 for create_from_two_path_descriptor, new_two_path and '<0;1;2>'. Own stdlib model (two_path_model.py, under Reproduction script) restates the path and prints the six cases."
finder_confidence: 0.85
prior_art: "MCP search once with a fixed query set (create_from_two_path_descriptor; two-path descriptor wallet refuses non-2-path multipath; make_two_path_descriptor_to_extract; into_single_descriptors drops multipath branch; tr() internal key multipath <0;1;2> leaf <0;1>; wsh(sortedmulti) mismatched multipath lengths; COD-bdk-hashcover-wallet-integration; IMP-bdk-hashcover; src/wallet/params.rs; check_wallet_descriptor), the relevant hits read with MCP get, plus duplicate_check (duplicate false). FND-163958 and FND-166027 claim the miniscript split for these shapes; FND-320267 names the constructor for memory use before its length check. None claims that the wallet constructor accepts unequal counts against its documented refusal. FND-163958's fix would also close this case; this record differs in entry point, failing site and the broken documented contract (CALIBRATION 4). Earlier findings on COD-bdk-hashcover-wallet-integration (FND-046713 fee bumps and foreign SHRINCS witness weight, FND-047551 PSBT leaf depth, FND-047575 sighash types, FND-047589 finalization, FND-047646 mixed-leaf fee estimate) are about transactions and PSBTs; none covers building a wallet from a multipath descriptor."
follow_ups: []
---

# bdk-hashcover create_from_two_path_descriptor builds a wallet from tr() and sortedmulti with a 3-path key

## What the text says

The wallet's two-path constructor says it builds a wallet from a descriptor with exactly two paths, one for receiving and one for change. Its documentation promises an error if the descriptor is "not a 2-path multipath descriptor" (src/wallet/mod.rs lines 302-304), and the crate's own test expects a three-path single-key descriptor to be refused.

## The issue

The constructor's only count check asks whether splitting the descriptor gave two pieces. The splitter takes its count from the first key with several paths that it happens to visit. In a taproot descriptor it visits the script keys before the internal key, and in a sorted multisig it visits keys in written order. So if that first key has two paths and a later key has three, the split gives two pieces, the check passes, and a wallet is built. The third path of the later key is used by neither the receive nor the change side. With the counts the other way round, the same call fails.

## Does it matter

A wallet is returned for input the constructor promises to reject. One declared branch is never derived or watched, and nothing tells the user. The input already breaks the multipath rule, and no key or coins are exposed, so the harm is small.

## What would fix it

Before splitting, check that every key with several paths has exactly two, and return the documented error otherwise. Add these two descriptors and their swapped versions to the constructor's invalid-input test.

## Words I introduce

- **Path count:** the number of choices in a key's `<...;...>` step, such as two in `<0;1>`.
- **Split:** turning one multipath descriptor into one plain descriptor per path.
- **Branch:** the addresses made from one path of a key.

## Technical details

All lines are read with `git show` in `SatoshiPortal/bdk-hashcover` at `30a15c6995f0318682f0fbda78baf60ad2d5305c` (`PIN-EXT-ext-bdk-hashcover`) and, for the miniscript code, at branch commit `6db34cb14f8b40e9a9603f52b5036f554a472d39` (`PIN-EXT-ext-bdk-hashcover-miniscript`), which the wallet's `Cargo.toml` pins through `[patch.crates-io]`. Nothing was built or run (see Limits).

### The constructor path

- `Wallet::create_from_two_path_descriptor` ([mod.rs L291-L330](https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/wallet/mod.rs#L291-L330)) documents its errors at L302-304 and calls `CreateParams::new_two_path`, which installs the extractor with index 0 for the External keychain and index 1 for the Internal one (params.rs L125-136).
- `make_two_path_descriptor_to_extract` ([params.rs L15-L39](https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/wallet/params.rs#L15-L39)) parses the input (L23), returns `DescriptorError::MultiPath` if no key is multipath (L25-27), splits it with `into_single_descriptors` (L29-31), returns `MultiPath` if the result does not have two entries (L33-35), and otherwise returns the entry at its index (L37).
- `Wallet::create_with_params` (mod.rs L335-354) runs both extractors and `check_wallet_descriptor` on each result. That check ([descriptor/mod.rs L306-L340](https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/descriptor/mod.rs#L306-L340)) refuses hardened steps, a leftover multipath key and `sanity_check` failures. After the split no key is multipath, and with distinct keys sanity passes.
- Parsing from a string (descriptor/mod.rs L82-102) calls `parse_descriptor` and then checks only the network kind of each key (L134-210). Neither step compares path counts.

### The split

- `into_single_descriptors` ([miniscript mod.rs L869-L922](https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mod.rs#L869-L922)) visits keys with `for_any_key`, pushes one copy per path of the first multipath key it meets and stops counting (L873-889). Each copy `i` then takes path `i` of every multipath key and errors with `MultipathDescLenMismatch` only if that path is missing (L903-908).
- `Tr::for_each_key` ([tr.rs L643-L650](https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/tr.rs#L643-L650)) visits the script-leaf keys first and the internal key last. In `tr(K/<0;1;2>/*,pk(L/<0;1>/*))`, L (two paths) sets the count to two; K has paths 0 and 1, so no error, and K's path 2 is never taken.
- `wsh(sortedmulti(...))` visits keys as written (segwitv0.rs L285-292, sortedmulti.rs L109-113). In `wsh(sortedmulti(1,A/<0;1>/*,B/<0;1;2>/*))`, A sets the count to two and B's path 2 is never taken.
- The one count check outside `mr()` runs inside a single Miniscript's top-level check (context.rs L273-307). A tr() internal key and a sortedmulti key list are not inside one, and `parse_descriptor` (mod.rs L723-788) parses as `Descriptor<String>`, whose keys report zero paths (lib.rs L171).

### What the wallet ends up with

For the tr() case the External keychain is `tr(K/0/*,pk(L/0/*))` and the Internal one `tr(K/1/*,pk(L/1/*))`; for the sortedmulti case `wsh(sortedmulti(1,A/0/*,B/0/*))` and `wsh(sortedmulti(1,A/1/*,B/1/*))` (own model, below). The keys keep their origin and xpub; only the path step changes. No keychain contains path 2.

### Tests and callers

A whole-tree `git grep` at 30a15c69 for `create_from_two_path_descriptor` and `new_two_path` finds the definition (mod.rs L325-329, params.rs L125), the doc example (L313), `test_create_two_path_wallet` (a valid `<0;1>` wpkh, L3686-3690), `test_create_two_path_wallet_invalid_descriptor` (L3720-3748: single path, xprv, `wpkh(.../<0;1;2>/*)`, garbage) and a valid `<0;1>` use in tests/persisted_wallet.rs L408. A grep for `<0;1;2>` finds only L3739. No test at 30a15c69 uses keys with unequal path counts. At 6db34cb1 the miniscript tests do only for shapes refused at parse: `wsh(andor(pk(..),older(..),pk(..)))` with `<0;1>` and `<0;1;2;3;4>` keys or `<0;1;2;3>` and `<0;1;2>` keys (src/descriptor/mod.rs L2059-2060, `multipath_descriptors`) and an `mr()` pair (mr.rs L1733). None covers tr(), sortedmulti or the constructor.

### Own model

`two_path_model.py` (under Reproduction script) is our own standard-library script, run with `python3 -I`. It restates the visit order, the split and the wallet checks in our own words and prints, for each input, the result and both keychains. It does not run the pinned code. Output: `Ok(wallet)` with K's path 2 (B's path 2) never derived for the two main inputs, `Err(Miniscript(MultipathDescLenMismatch))` for both swapped inputs, `Err(MultiPath)` for `wpkh(K/<0;1;2>/*)`, and `Ok(wallet)` with nothing dropped for `wpkh(K/<0;1>/*)`.

### Scope

Targets: `COD-bdk-hashcover-wallet-integration` (the `Wallet` constructor and its parameters) and `IMP-bdk-hashcover`. `mr()` descriptors are outside this claim: they refuse unequal counts when parsed (GRV-105011). The code is unchanged between the pin record's evaluation diff base `87b2510e` and the pin (`git diff` on params.rs is empty), and that base used crates.io miniscript 12.3.8, so it is inherited from upstream (inferred) and reached through the fork's public API.

### Severity

Low. The code breaks its documented error contract (CALIBRATION 1 case 3). The split defect one layer down was ruled low in FND-163958 and FND-166027. No medium clause fits: no key, counter or coins are exposed, and the input already breaks BIP 389.

### Relation to earlier records

- FND-163958 (accepted, low) claims the same split result for this tr() shape in the miniscript code: "into_single_descriptors returns Ok with two descriptors, dropping the internal key's third path". FND-166027 (accepted, low) claims it for wsh(sortedmulti): "returns 2 descriptors, dropping the 3rd silently". Their bodies say a wallet would never watch the dropped branch, but their claims do not name `create_from_two_path_descriptor`, its documented refusal or the params.rs count check.
- FND-320267 (accepted, medium) names the constructor and that it calls the split "before checking len != 2"; its claim is memory and CPU use, not acceptance of unequal counts.
- What differs (CALIBRATION 4): another crate and public entry point (the wallet at 30a15c69, not the miniscript branch), another failing site (the constructor's own count check, params.rs L33-35, which trusts the split), and another consequence (a broken documented error contract).
- FND-163958's fix, comparing every key's count when parsing or splitting, would also close this case. The fix here, in params.rs, keeps the constructor's contract whatever the split does.
- Also related: FND-247238 (a tr() leaf-order variant, miniscript only) and FND-026552 (the same parse gap in shrincsnet/rust-miniscript-dev).

### The strongest case against this finding

It is the known split defect seen from one caller, and one upstream fix closes both. A reviewer may call it a duplicate of FND-163958. But that record claims the splitter. This one claims that a public wallet constructor returns a wallet where its own documentation promises an error, at a check of its own that can be fixed alone.

### Limits

- Nothing pinned was executed. bdk-hashcover at 30a15c69 has no `Cargo.lock` (its `.gitignore` lists it), so our sealed run kit refuses to fetch its dependencies, and both lockfiles on the miniscript branch (`Cargo-recent.lock`, `Cargo-minimal.lock`) fail `cargo vendor --locked` because they no longer match the manifest. The result rests on reading and our own model.
- The model assumes the parse and network steps accept these inputs, as read above and as FND-163958 and FND-166027 state.
- Whether any tool would ever send coins to a third-path address of such a descriptor was not studied; a BIP 389 tool should refuse the descriptor (inferred).

## Subagent verification

A claude subagent researched and drafted this record, a separate claude session checked every statement against the pin as a clean-room red team and its corrections are applied, and the operator checked the key line citations against the pin.

## Reproduction script

`two_path_model.py`, our own code, run with `python3 -I two_path_model.py`:

```python
# Own stdlib model (not pinned code) of the path
#   Wallet::create_from_two_path_descriptor -> make_two_path_descriptor_to_extract -> into_single_descriptors
#   -> check_wallet_descriptor, as read at bdk-hashcover 30a15c69 and its miniscript branch 6db34cb1.
# A descriptor is modelled as: kind, and an ordered list of (name, paths) keys in the order the crate's
# for_each_key visits them (tr: script-leaf keys, then the internal key; wsh(sortedmulti): keys as written;
# wpkh: its one key). paths=None means a single-path key.

def visit_order(desc):
    kind, keys = desc
    if kind == "tr":            # keys = [internal, leaf...]; leaves are visited before the internal key
        return keys[1:] + keys[:1]
    return list(keys)           # wsh(sortedmulti) and wpkh: written order

def split(desc):
    """Model of into_single_descriptors: the first multipath key visited fixes the count;
    each copy i picks path i of every multipath key, error if a key has no path i."""
    order = visit_order(desc)
    count = None
    for _, paths in order:
        if paths is not None:
            count = len(paths)
            break
    if count is None:
        return "single", [desc]
    out = []
    for i in range(count):
        new_keys = []
        for name, paths in desc[1]:
            if paths is None:
                new_keys.append((name, None, None))
            elif i < len(paths):
                new_keys.append((name, None, paths[i]))
            else:
                return "Err(Miniscript(MultipathDescLenMismatch))", None
        out.append((desc[0], new_keys))
    return "ok", out

def wallet_create(desc):
    """Model of make_two_path_descriptor_to_extract (index 0 and 1) plus check_wallet_descriptor."""
    if all(p is None for _, p in desc[1]):
        return "Err(MultiPath)", None                     # not multipath
    status, descs = split(desc)
    if status != "ok":
        return status, None
    if len(descs) != 2:
        return "Err(MultiPath)", None
    # check_wallet_descriptor: each extracted descriptor must have no multipath key left
    for d in descs:
        assert all(len(k) == 3 for k in d[1])
    return "Ok(wallet)", descs

def show(d):
    kind, keys = d
    s = [f"{n}/{p}/*" for n, _, p in keys]
    if kind == "tr":
        return f"tr({s[0]},pk({s[1]}))"
    if kind == "wsh-sortedmulti":
        return "wsh(sortedmulti(1," + ",".join(s) + "))"
    return f"wpkh({s[0]})"

cases = [
    ("tr(K/<0;1;2>/*,pk(L/<0;1>/*))",               ("tr", [("K", [0, 1, 2]), ("L", [0, 1])])),
    ("tr(K/<0;1>/*,pk(L/<0;1;2>/*))  [swapped]",    ("tr", [("K", [0, 1]), ("L", [0, 1, 2])])),
    ("wsh(sortedmulti(1,A/<0;1>/*,B/<0;1;2>/*))",   ("wsh-sortedmulti", [("A", [0, 1]), ("B", [0, 1, 2])])),
    ("wsh(sortedmulti(1,A/<0;1;2>/*,B/<0;1>/*)) [swapped]", ("wsh-sortedmulti", [("A", [0, 1, 2]), ("B", [0, 1])])),
    ("wpkh(K/<0;1;2>/*)  [control, crate test]",    ("wpkh", [("K", [0, 1, 2])])),
    ("wpkh(K/<0;1>/*)    [control, two-path]",      ("wpkh", [("K", [0, 1])])),
]
for label, desc in cases:
    status, descs = wallet_create(desc)
    print(label)
    print("  result:", status)
    if descs:
        print("  External:", show(descs[0]))
        print("  Internal:", show(descs[1]))
        declared = {n: p for n, p in desc[1] if p}
        derived = {}
        for d in descs:
            for n, _, p in d[1]:
                derived.setdefault(n, set()).add(p)
        dropped = {n: sorted(set(p) - derived[n]) for n, p in declared.items() if set(p) - derived[n]}
        print("  declared paths never derived by any keychain:", dropped or "none")
```

Output (exact):

```
tr(K/<0;1;2>/*,pk(L/<0;1>/*))
  result: Ok(wallet)
  External: tr(K/0/*,pk(L/0/*))
  Internal: tr(K/1/*,pk(L/1/*))
  declared paths never derived by any keychain: {'K': [2]}
tr(K/<0;1>/*,pk(L/<0;1;2>/*))  [swapped]
  result: Err(Miniscript(MultipathDescLenMismatch))
wsh(sortedmulti(1,A/<0;1>/*,B/<0;1;2>/*))
  result: Ok(wallet)
  External: wsh(sortedmulti(1,A/0/*,B/0/*))
  Internal: wsh(sortedmulti(1,A/1/*,B/1/*))
  declared paths never derived by any keychain: {'B': [2]}
wsh(sortedmulti(1,A/<0;1;2>/*,B/<0;1>/*)) [swapped]
  result: Err(Miniscript(MultipathDescLenMismatch))
wpkh(K/<0;1;2>/*)  [control, crate test]
  result: Err(MultiPath)
wpkh(K/<0;1>/*)    [control, two-path]
  result: Ok(wallet)
  External: wpkh(K/0/*)
  Internal: wpkh(K/1/*)
  declared paths never derived by any keychain: none
```
