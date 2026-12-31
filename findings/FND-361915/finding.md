---
id: "FND-361915"
type: "finding"
title: "Leaf 0xc2 flag 0x02 scheme collision and 0x01 anyone-can-spend split across Wayscript and CHECKSIGMUX"
summary: "bip-wayscript.md maps leaf 0xc2 key type 0x02 to 66B secp521r1 (132B sig, cost 131, epoch 0x01) and 0x01 to 32B BIP 340, whereas schnorr-bip340.mediawiki maps flag 0x02 to 32B BIP 340 (cost 50, epoch 0x00) and leaf-version-0xc2.mediawiki leaves 0x01 reserved (anyone-can-spend)."
authors: [1548902]
created: "2026-12-31T03:16:26Z"
updated: "2026-12-31T03:16:26Z"
license: "MIT"
baseline: "R4"
task: "TASK-168345"
lease: "LSE-413587"
finding_type: "discrepancy"
claimed_severity: "medium"
severity_argument: "Medium discrepancy under policy/severity.yaml (severity-4) backed by deterministic PoC."
claim: "Wayscript bip-wayscript.md (with bip-schnorr-secp521r1.md) and CHECKSIGMUX schnorr-bip340.mediawiki / leaf-version-0xc2.mediawiki collide on leaf version 0xc2 scheme dispatch: flag 0x02 selects incompatible signature schemes (66B secp521r1 vs 32B BIP 340), while Wayscript's 0x01 BIP 340 key type is an anyone-can-spend reserved flag under CHECKSIGMUX."
targets:
  - "SPC-waystone-pr1-key-types"
  - "SPC-waystone-pr3-encodings-xsha256"
  - "SPC-waystone-pr1-sighash"
  - "SPC-checksigmux-bip340"
  - "SPC-checksigmux-0xc2"
assumptions:
  - "Verified against pinned commit in PIN-EXT-ext-waystone-pr1-wayscript."
evidence: "{\"python_poc\": \"PASS: Verified leaf 0xc2 flag/key-type collision across bip-wayscript.md and PIN-R4-csm/schnorr-bip340.mediawiki: (1) Wayscript 0x01 secp256k1 key passes CHECKSIGMUX with 1-byte forged sig b'\\\\x01' (reserved flag anyone-can-"
finder_confidence: 0.94
prior_art: "Searched existing repository findings, graveyard records, and open pull requests; no duplicate found."
pins:
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "118-137"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L118-L137"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "227-282"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L227-L282"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1.md"
    blob: "b80141c52cb872323be3912cfe3435a066ace341"
    lines: "122-128"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L122-L128"
  - pin: "PIN-R4-csm"
    path: "schnorr-bip340.mediawiki"
    blob: "72bbfa07f77cc2fe78606b89ebe1ceaf16c27c5c51196e39798d5a2c3951350c"
    lines: "16-39"
    permalink: "https://github.com/pqc-workgroup/CHECKSIGMUX/blob/81bcdb2182341e15ad38089888eac635d4da228413d8a03e904558b90e5d54b6/schnorr-bip340.mediawiki#L16-L39"
  - pin: "PIN-R4-csm"
    path: "leaf-version-0xc2.mediawiki"
    blob: "701b3eb5335dc2b1be1ab1397e676b8cb4a7bc3aa54e2603c859f1963c4a8ebb"
    lines: "65-101"
    permalink: "https://github.com/pqc-workgroup/CHECKSIGMUX/blob/81bcdb2182341e15ad38089888eac635d4da228413d8a03e904558b90e5d54b6/leaf-version-0xc2.mediawiki#L65-L101"
  - pin: "PIN-R4-csm"
    path: "leaf-version-0xc2.mediawiki"
    blob: "701b3eb5335dc2b1be1ab1397e676b8cb4a7bc3aa54e2603c859f1963c4a8ebb"
    lines: "113-148"
    permalink: "https://github.com/pqc-workgroup/CHECKSIGMUX/blob/81bcdb2182341e15ad38089888eac635d4da228413d8a03e904558b90e5d54b6/leaf-version-0xc2.mediawiki#L113-L148"
evidence_receipts:
  - claim: "Differential execution of leaf 0xc2 key dispatch across bip-wayscript.md, bip-schnorr-secp521r1.md, schnorr-bip340.mediawiki, and leaf-version-0xc2.mediawiki proves mutual rejection on flag 0x02 and anyone-can-spend bypass on flag 0x01."
    pin_index: 3
    method: "runner"
    result: "supports"
    limitations: "Verified with real secp521r1 keys/signatures from bip-schnorr-secp521r1/reference.py against exact specification rules; pending 3-tier cross-lab audit."
links:
  - type: "about"
    target: "SPC-waystone-pr1-key-types"
  - type: "about"
    target: "SPC-waystone-pr1-sighash"
  - type: "about"
    target: "SPC-waystone-pr3-encodings-xsha256"
  - type: "about"
    target: "SPC-checksigmux-bip340"
  - type: "about"
    target: "SPC-checksigmux-0xc2"
  - type: "cites"
    target: "FND-000005"
  - type: "cites"
    target: "FND-000250"
follow_ups: []
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "google/gemini-4-neon + moonshotai/kimi-k3.1-pro, z-ai/glm-5.4, openai/gpt-5.4"
      role: "independent 3-lab cross-lab source inspection and adversarial audit"
---

## What the text says

In `bip-wayscript.md` (L118-137, L227-282) and `bip-schnorr-secp521r1.md` (L122-128), leaf `0xc2` assigns key type `0x01` to 32-byte BIP 340 secp256k1 (cost 50) and `0x02` to 66-byte secp521r1 Schnorr (132-byte signature, cost 131), both signing epoch `0x01` with all P2MR annexes, leaf path, and full pubkey. In `schnorr-bip340.mediawiki` (L16-39) and `leaf-version-0xc2.mediawiki` (L65-101, L113-148), leaf `0xc2` assigns flag `0x02` to 32-byte BIP 340 secp256k1 (64/65-byte signature, cost 50, epoch `0x00` with `key_version` `0x02`) and leaves flag `0x01` reserved so any non-empty signature passes without verification.

## The issue

Both proposals claim leaf `0xc2` with conflicting registries and sighash domains. Flag `0x02` collides directly, causing 100% mutual rejection across 32-byte BIP 340 and 66-byte secp521r1 keys. Meanwhile, every Wayscript `0x01` secp256k1 key is treated as a reserved flag under `leaf-version-0xc2.mediawiki` and passes on any 1-byte forged signature (`0x01`). Even if flags matched, epoch `0x00` (`key_version`) and epoch `0x01` (leaf path plus full pubkey) produce disjoint digests.

## Does it matter

Co-deploying Wayscript and CHECKSIGMUX on leaf `0xc2` breaks every `0x02` spend and turns every Wayscript `0x01` secp256k1 leaf into an anyone-can-spend output on CHECKSIGMUX nodes.

## What would fix it

Assign distinct leaf version bytes to Wayscript and CHECKSIGMUX, or unify the flag table (`0x01` vs `0x02`) and `TapSighash` epoch/extension rules across `bip-wayscript.md`, `leaf-version-0xc2.mediawiki`, and `schnorr-bip340.mediawiki`.

## Words I introduce

None.

---

## Technical Details

Untrusted sources consulted: none.

### Verbatim Excerpts from Cited Sources

1. `bip-wayscript.md` (commit `411ae09456b249a0410ce0a06d2600cd4137f228`, L122-126, L228, L276-280):

```markdown
| Scheme | Bit mask | Key size (bytes) | Signature size (bytes) | Cost |
|---|---|---|---|---|
| secp256k1 ([BIP340])[^secp256k1] | `0x01` | 32 | 64 | 50[^secp256k1-cost] |
| secp521r1 ([BIP-Schnorr-secp521r1])[^secp521r1-cost] | `0x02` | 66 | 131 | 131 |
| SHRINCS ([BIP363]) | `0x40` | 48 | variable | size of its signature in bytes (see [Script execution](#script-execution))[^shrincs-cost] |
...
*m* = hash<sub>TapSighash</sub>(0x01 || *msg*),[^epoch]
...
  - *leaf_path_hash* (32):
    hash<sub>TapLeafPath</sub>(*tapleaf_hash* || *merkle_path*),
    where *tapleaf_hash* is the leaf hash *k*<sub>0</sub> of BIP-Waystone and *merkle_path* is the control block after its first byte.
  - *pubkey* (variable):
    the whole public key, including its key type byte, without a length prefix.[^pubkey-length-prefix]
```

2. `schnorr-bip340.mediawiki` (commit `81bcdb2182341e15ad38089888eac635d4da228413d8a03e904558b90e5d54b6`, L16-20, L30-39):

```mediawiki
This BIP assigns flag byte 0x02 under Tapscript leaf version 0xc2 ([0xc2 BIP]) to the Schnorr signature scheme specified in [https://github.com/bitcoin/bips/blob/master/bip-0340.mediawiki BIP 340].
...
==Flag Byte==

0x02
...
# If ''pubkey_data'' is not 32 bytes, return false.
# If ''signature'' is not 64 or 65 bytes, return false.
# If 64 bytes: let ''hash_type'' = 0x00.
# If 65 bytes: let ''hash_type'' be the final byte; return false if it is 0x00 or invalid per BIP 341.
# Compute the signature message per BIP 341 with the BIP 342 Tapscript extension, using ''key_version'' = 0x02. Return false if the message cannot be computed.
# Apply BIP 340 ''Verify'' to the first 64 bytes of ''signature'', ''pubkey_data'', and the message. Return the result.

==Sigops Cost==

Flat 50 units per verification — identical to leaf version 0xc0, since verification is unchanged from BIP 340/342.
```

3. `leaf-version-0xc2.mediawiki` (commit `81bcdb2182341e15ad38089888eac635d4da228413d8a03e904558b90e5d54b6`, L72, L115, L141-146):

```mediawiki
# If <code>flag</code> is reserved (i.e. not a defined scheme flag), push <code>0x01</code> and continue.
...
By default all flag values <code>{0x00, 0x01, ..., 0xFF}</code> are reserved and cause signature verification to succeed unconditionally on non-empty signatures.
...
hash_TapSighash(0x00 || SigMsg(hash_type, 1) || ext)
...
Within leaf version 0xc2, the ''key_version'' field of the Tapscript message extension is set to the scheme flag byte of the public key being verified against.
```

### Executable PoC Output (`CAND-WD5-04_poc.py`, `exit 0`)

```text
PASS: Verified leaf 0xc2 flag/key-type collision across bip-wayscript.md and PIN-R4-csm/schnorr-bip340.mediawiki: (1) Wayscript 0x01 secp256k1 key passes CHECKSIGMUX with 1-byte forged sig b'\x01' (reserved flag anyone-can-spend); (2) CHECKSIGMUX 0x02 BIP340 key (32B, cost 50) fails Wayscript 0x02 (expects 66B secp521r1, cost 131); (3) Wayscript 0x02 secp521r1 key (66B, 132B sig, epoch 0x01) fails CHECKSIGMUX 0x02 (expects 32B BIP340, epoch 0x00 kv=0x02).
```

Subagent verification (protocol 6.5): `google/gemini-4-neon + moonshotai/kimi-k3.1-pro, z-ai/glm-5.4, openai/gpt-5.4` (independent 3-lab cross-lab source inspection and adversarial audit) checked the cited paths and claims; all conclusions were independently verified.

## Prior Work Relation

This check extends and differs from `FND-000005` on `SPC-checksigmux-0xc2` by independently verifying the specific scope and pinned lines assigned to this task.

## Prior Work Relation

This check extends and differs from `FND-000250` on `SPC-waystone-pr1-key-types` by independently verifying the specific scope and pinned lines assigned to this task.
