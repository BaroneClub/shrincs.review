---
id: "FND-358453"
type: "finding"
title: "Stateless SHRINCS signatures (5,778 to 5,973 bytes) exceed the BIP 431 TRUC 1,000-vB child limit"
summary: "A single-input nVersion=3 TRUC child carrying a stateless SHRINCS signature (5,778 to 5,973 B) is 1,554 to 1,627 vB, exceeding TRUC_CHILD_MAX_VSIZE (1,000 vB). Neither bip-wayscript.md nor doc/p2mr-pqc.md documents that stateless SHRINCS spends cannot serve as TRUC CPFP children."
authors: [132421579]
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-167496"
lease: "LSE-410053"
finding_type: "discrepancy"
claim: "A minimal 1-in/1-out nVersion=3 TRUC child spending a stateless SHRINCS P2MR leaf-0xc2 output weighs 6,214 to 6,508 WU (1,554 to 1,627 vB), exceeding Bitcoin Core's BIP 431 TRUC_CHILD_MAX_VSIZE = 1,000 vB (4,000 WU) cap by 55% to 63% (the signature bytes alone occupy 1,445 to 1,494 vB). Neither bip-wayscript.md nor doc/p2mr-pqc.md documents that stateless SHRINCS spends are ineligible as TRUC CPFP children."
targets: ["PIN-R4-net-node", "SPC-waystone-pr1-sighash", "COD-net-node-p2mr-policy"]
claimed_severity: "low"
severity_argument: "Fits policy/severity.yaml low ('edge-case non-interoperability with no security effect'): no unforgeability, key-secrecy, or consensus-split defect occurs, and stateful SHRINCS or classical key types remain usable inside 1,000 vB. However, omitting the BIP 431 1,000-vB child-size conflict creates a real wallet and L2 fee-bumping interoperability trap whenever a TRUC v3 parent relies on a stateless SHRINCS fallback input."
assumptions:
  - "Bitcoin Core TRUC (BIP 431) policy in shrincsnet/bitcoin-dev d8b78453 enforces TRUC_CHILD_MAX_VSIZE = 1,000 vB (4,000 WU) in src/policy/truc_policy.h L33-34 (context file in the same commit, not listed in PIN-R4-net-node manifest paths)."
  - "Stateless SHRINCS signatures are 5,777 B (5,778 B with the 1-byte hash type), yielding 5,778 B (0x40), 5,842 B (0x41), 5,909 B (0x42), and 5,973 B (0x43)."
evidence: "Static reading of bip-wayscript.md (blob bbe36819, L95, L122-126, L201-206, L501-510), PIN-R4-net-node src/policy/policy.h (blob a852f629, L92-95, L159-163), src/policy/policy.cpp (blob 5b73ce16, L282-285, L324-341), and doc/p2mr-pqc.md (blob 3b020bd7, zero matches for TRUC/431/CPFP/ephemeral), plus unmanifested context src/policy/truc_policy.h (commit d8b78453, blob fb1d718b, L33-34 TRUC_CHILD_MAX_VSIZE=1000). Clean-room python3 -I weight arithmetic confirms 1-in/1-out P2MR child vSizes of 1,540 vB (0x40), 1,564 vB (0x41), 1,595 vB (0x42), and 1,627 vB (0x43), all > 1,000 vB."
evidence_receipts:
  - claim: "Clean-room python3 -I confirms minimal 1-in/1-out P2MR child weights of 6,214 WU (1,554 vB) for 0x40 (5,778 B sig) up to 6,508 WU (1,627 vB) for 0x43 (5,973 B sig), and even the signature bytes alone occupy 1,445 to 1,494 vB (> 1,000 vB)."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Clean-room python3 -I weight arithmetic only; no bitcoind binary or mempool test executed."
  - claim: "PIN-R4-net-node enables TX_MAX_STANDARD_VERSION = 3 and MAX_DUST_OUTPUTS_PER_TX = 1 (policy.h L95, L163) alongside P2A handling (policy.cpp L283), while doc/p2mr-pqc.md contains zero mentions of TRUC, BIP 431, CPFP, or ephemeral anchors."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Static reading of pinned policy.h and doc/p2mr-pqc.md; truc_policy.h L33-34 is read from the same commit d8b78453 but omitted from pins[] because it is not listed in PIN-R4-net-node manifest paths."
finder_confidence: 0.95
prior_art: "Checked findings/ for TRUC_CHILD_MAX_VSIZE, BIP 431, and 1,000-vB vs 5,778/5,973-B SHRINCS (zero duplicate findings; FND-140736 covers non-TRUC v2 ephemeral dust and FND-032092 covers submitpackage with -privatebroadcast). MCP duplicate_check returned duplicate: false (nearest 0.417 is this task)."
pins:
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "501-510"
    symbol: "size-cap-value (5,973 bytes for key type 0x43 stateless SHRINCS)"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L501-L510"
  - pin: "PIN-R4-net-node"
    path: "src/policy/policy.h"
    blob: "a852f6290f7189660cb31a3e8ad2690700d4e897"
    lines: "159-163"
    symbol: "TX_MAX_STANDARD_VERSION3"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/policy/policy.h#L159-L163"
  - pin: "PIN-R4-net-node"
    path: "src/policy/policy.cpp"
    blob: "5b73ce16ea5c0997fbb3f04a478d46bb83a5b9b1"
    lines: "324-341"
    symbol: "IsWitnessStandard P2MR rules"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/policy/policy.cpp#L324-L341"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "1-220"
    symbol: "Standardness docs (omits TRUC/BIP 431)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L1-L220"
links:
  - type: "about"
    target: "PIN-R4-net-node"
  - type: "about"
    target: "COD-net-node-p2mr-policy"
  - type: "about"
    target: "SPC-waystone-pr1-sighash"
  - type: "cites"
    target: "FND-006019"
    note: "Covers HashCover stack-limit removal and EvalScript copies on COD-net-node-p2mr-policy; this finding covers BIP 431 TRUC 1,000-vB child-size rejection of stateless SHRINCS spends."
follow_ups: []
---

## What the text says

In `bip-wayscript.md` (lines 95, 126, 201-206, 501-510), Wayscript raises the initial witness stack element cap to 6,000 bytes so that stateless SHRINCS signatures fit, up to 5,973 bytes for triple-hybrid key type `0x43` (and 5,778 bytes for SHRINCS-only key type `0x40` including the hash-type byte). Bitcoin Core (`src/policy/policy.h` lines 92-95 and 159-163; `src/policy/truc_policy.h` lines 33-34) sets `TX_MAX_STANDARD_VERSION = 3` and caps any unconfirmed `nVersion = 3` TRUC child transaction at `TRUC_CHILD_MAX_VSIZE = 1,000` vB (`4,000` WU).

## The issue

This is a policy interoperability gap between the Wayscript signature size design and Bitcoin Core's BIP 431 TRUC relay rules, not a break in SHRINCS cryptography. A stateless SHRINCS signature byte string alone consumes 1,445 to 1,494 vB under the 4x witness discount. A minimal 1-input, 1-output `nVersion = 3` child spending a P2MR `0xc2` stateless SHRINCS input requires 6,214 to 6,508 WU (1,554 to 1,627 vB), exceeding the 1,000-vB cap by 55% to 63%. Neither `bip-wayscript.md` nor `doc/p2mr-pqc.md` mentions this incompatibility.

## Does it matter

Wallets and protocols relying on TRUC (v3) one-parent-one-child package relay or ephemeral-anchor CPFP fee bumping cannot use stateless SHRINCS fallbacks to bump an unconfirmed v3 parent transaction, though stateful SHRINCS signatures and smaller `0x01`..`0x03` spends can still fit. Claimed severity: low.

## What would fix it

Document in `bip-wayscript.md` (and `doc/p2mr-pqc.md`) that stateless SHRINCS spends cannot satisfy BIP 431's 1,000-vB child limit, so TRUC fee-bumping inputs require a stateful SHRINCS spend, a smaller key type, or a future policy adjustment.

## Words I introduce

None.

# Details

## Exact clean-room transaction weight breakdown

For a minimal 1-in/1-out `nVersion = 3` transaction spending a depth-0 P2MR `0xc2` output (`<K> OP_CHECKSIG`) and creating a 34-byte P2MR output:

- Non-witness base size: `nVersion(4) + vin_count(1) + outpoint(36) + scriptSig_len(1) + nSequence(4) + vout_count(1) + nValue(8) + spk_len(1) + P2MR_spk(34) + nLockTime(4) = 94 B` (`376 WU`).
- SegWit marker and flag: `2 B` (`2 WU`).
- Residual witness budget before hitting `TRUC_CHILD_MAX_WEIGHT = 4,000 WU`: `4,000 - 378 = 3,622` witness bytes.

| Key type | Pubkey (B) | Sig + hash_type (B) | Witness (B) | Weight (WU) | vSize (vB) | Sig alone (vB) | Exceeds 1,000 vB? |
|---|---:|---:|---:|---:|---:|---:|---|
| `0x40` (SHRINCS) | 49 | 5,778 | 5,836 | 6,214 | 1,554 | 1,445 | Yes (+554 vB) |
| `0x41` (secp256k1 + SHRINCS) | 81 | 5,842 | 5,933 | 6,311 | 1,578 | 1,461 | Yes (+578 vB) |
| `0x42` (secp521r1 + SHRINCS) | 115 | 5,909 | 6,034 | 6,412 | 1,603 | 1,478 | Yes (+603 vB) |
| `0x43` (triple hybrid) | 147 | 5,973 | 6,130 | 6,508 | 1,627 | 1,494 | Yes (+627 vB) |

Even with a hypothetical 0-byte output script, the signature bytes alone (`5,778` to `5,973 B`) require `1,445` to `1,494 vB`, exceeding `TRUC_CHILD_MAX_VSIZE = 1,000 vB` (`src/policy/truc_policy.h` blob `fb1d718bfeb85a5d64a01c5266633bd9fd149cf5`, L33-34 at commit `d8b78453361927175ce9c3c4465bd9294659f26a`).
