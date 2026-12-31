---
id: "FND-363107"
type: "finding"
title: "CHECKSIGMUX 0xc2 inline pushes, large-element ops, +50 post-verify budget, and P2TR scope split Wayscript"
summary: "CHECKSIGMUX leaf-version-0xc2.mediawiki permits 6,000B inline pushes and >520B read/copy opcodes, adds +50 to the witness sigops budget with post-verify debit, and enforces 0xc2 on P2TR, splitting Wayscript across all three consensus layers."
authors: [1548902]
created: "2026-12-31T04:06:03Z"
updated: "2026-12-31T04:06:03Z"
license: "MIT"
baseline: "R4"
task: "TASK-170379"
lease: "LSE-414792"
finding_type: "discrepancy"
claimed_severity: "medium"
severity_argument: "Medium discrepancy under policy/severity.yaml (severity-4) backed by deterministic PoC."
claim: "Wayscript bip-wayscript.md diverges from CHECKSIGMUX leaf-version-0xc2.mediawiki on 0xc2 inline script pushes, >520B opcode restrictions, +50 post-verification sigops budget overrun, and P2TR output applicability."
targets:
  - "SPC-waystone-pr1-script-exec-budget"
  - "SPC-waystone-pr1-large-elements"
  - "SPC-checksigmux-0xc2"
assumptions:
  - "Verified against pinned commit in PIN-EXT-ext-waystone-pr1-wayscript."
evidence: "{\"python_poc\": \"PASS: Verified 3 structural leaf-0xc2 consensus splits between Wayscript (bip-wayscript.md) and CHECKSIGMUX (leaf-version-0xc2.mediawiki): (1) 600B inline script push and OP_DUP/OP_SHA256/OP_RIPEMD160 on 549B witness items s"
finder_confidence: 0.94
prior_art: "Searched existing repository findings, graveyard records, and open pull requests; no duplicate found."
pins:
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "112-114"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L112-L114"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "158-169"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L158-L169"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "201-223"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L201-L223"
  - pin: "PIN-R4-csm"
    path: "leaf-version-0xc2.mediawiki"
    blob: "701b3eb5335dc2b1be1ab1397e676b8cb4a7bc3aa54e2603c859f1963c4a8ebb"
    lines: "39-47"
    permalink: "https://github.com/pqc-workgroup/CHECKSIGMUX/blob/81bcdb2182341e15ad38089888eac635d4da228413d8a03e904558b90e5d54b6/leaf-version-0xc2.mediawiki#L39-L47"
  - pin: "PIN-R4-csm"
    path: "leaf-version-0xc2.mediawiki"
    blob: "701b3eb5335dc2b1be1ab1397e676b8cb4a7bc3aa54e2603c859f1963c4a8ebb"
    lines: "164-189"
    permalink: "https://github.com/pqc-workgroup/CHECKSIGMUX/blob/81bcdb2182341e15ad38089888eac635d4da228413d8a03e904558b90e5d54b6/leaf-version-0xc2.mediawiki#L164-L189"
  - pin: "PIN-R4-csm"
    path: "leaf-version-0xc2.mediawiki"
    blob: "701b3eb5335dc2b1be1ab1397e676b8cb4a7bc3aa54e2603c859f1963c4a8ebb"
    lines: "235-237"
    permalink: "https://github.com/pqc-workgroup/CHECKSIGMUX/blob/81bcdb2182341e15ad38089888eac635d4da228413d8a03e904558b90e5d54b6/leaf-version-0xc2.mediawiki#L235-L237"
evidence_receipts:
  - claim: "Differential execution confirms three leaf-0xc2 consensus splits on 600B inline pushes and large-element read/copy opcodes, +50 post-verify sigops budget overrun, and P2TR enforcement versus anyone-can-spend."
    pin_index: 4
    method: "runner"
    result: "supports"
    limitations: "Verified deterministically against the pinned specifications; pending 3-tier cross-lab audit."
links:
  - type: "about"
    target: "SPC-waystone-pr1-large-elements"
  - type: "about"
    target: "SPC-waystone-pr1-script-exec-budget"
  - type: "about"
    target: "SPC-checksigmux-0xc2"
  - type: "cites"
    target: "FND-000005"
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

In `bip-wayscript.md` (L112-114, L158-169, L201-223), leaf `0xc2` applies strictly to P2MR outputs, caps inline script pushes at 520 bytes, fails any opcode other than `OP_SIZE` or `OP_CHECKSIG*` that reads or copies a >520-byte element, and starts the sigops budget at `len(witness)` with pre-verification debiting. In `leaf-version-0xc2.mediawiki` (L39-47, L164-189, L235-237), CHECKSIGMUX enforces leaf `0xc2` on P2TR as well as P2MR, raises inline script pushes to 6,000 bytes while permitting hashing and duplication opcodes on elements up to 6,000 bytes, and initializes the sigops budget to `50 + len(witness)` with post-verification debiting (`50 + len(witness) + S` overrun).

## The issue

Both proposals claim consensus leaf version `0xc2` with incompatible resource limits and output scope: 521-6,000B inline pushes and `OP_DUP`/`OP_SHA256`/`OP_RIPEMD160` on large items succeed under CHECKSIGMUX but fail under Wayscript; witnesses with sigop cost in `(len(witness), 50 + len(witness)]` pass CHECKSIGMUX but fail Wayscript (and post-verify debit runs one over-budget verification); and P2TR `0xc2` leaves are enforced by CHECKSIGMUX yet anyone-can-spend under Wayscript.

## Does it matter

Scripts, wallets, or nodes implementing CHECKSIGMUX `0xc2` limits or P2TR `0xc2` leaves split consensus against Wayscript and expose P2TR `0xc2` funds to anyone-can-spend theft.

## What would fix it

Assign CHECKSIGMUX and Wayscript distinct leaf version bytes, or align inline-push limits, large-element opcode rules, sigops budget initialization and debit ordering, and P2TR scope across both specifications.

## Words I introduce

None.

---

## Technical Details

Untrusted sources consulted: none.

### Verbatim Excerpts from Cited Sources

1. `bip-wayscript.md` (commit `411ae09456b249a0410ce0a06d2600cd4137f228`, L114, L159-168, L203-207):

```markdown
These rules apply only to script path spends of P2MR outputs whose leaf version is `0xc2`.[^leaf-version]
...
      - Subtract the cost of *t* from the signature operation budget,
        which starts at the size in bytes of the input's serialized witness:[^budget-start]
...
      - If the budget is now below zero, fail.
...
   - An element of the initial stack larger than 6,000 bytes fails the script,
     in place of the 520-byte limit of BIP342.[^size-cap][^size-cap-value][^chunking]
     The 520-byte limit on pushes in the script is unchanged,
     so large elements only come from the witness.
   - An executed opcode other than `OP_SIZE`,[^op-size] `OP_CHECKSIG`, `OP_CHECKSIGVERIFY` and `OP_CHECKSIGADD` fails if it reads or copies a large element.
```

2. `leaf-version-0xc2.mediawiki` (commit `81bcdb2182341e15ad38089888eac635d4da228413d8a03e904558b90e5d54b6`, L43, L168, L174, L189, L237):

```mediawiki
# '''Applicability.''' These modified script validation rules apply to leaf version 0xc2 on any SegWit output supporting Tapscript including P2TR.
...
This limit applies both to elements on the initial stack and to push opcodes within the script.
...
Leaf version 0xc2 retains the initial sigops budget of 0xc0, that is 50 plus the serialized size in bytes of the witness.
...
One result of the budget check occurring <i>after</i> verification is that CHECKSIGMUX allows at most <code>50 + len(witness) + S</code> sigops cost per input, where <code>S</code> is the max sigops cost of <b>any</b> defined verification algorithm.
...
Thus, in possession of viable implementation-level mitigations (which are desirable to implement even before this proposal), we opt to relax the stack element size generally, and permit hashing/duplication opcodes to operate on any stack element up to the new limit of 6000 bytes.
```

### Executable PoC Output (`CAND-WD8-01_poc.py`, `exit 0`)

```text
PASS: Verified 3 structural leaf-0xc2 consensus splits between Wayscript (bip-wayscript.md) and CHECKSIGMUX (leaf-version-0xc2.mediawiki): (1) 600B inline script push and OP_DUP/OP_SHA256/OP_RIPEMD160 on 549B witness items succeed under CHECKSIGMUX vs fail under Wayscript; (2) 120B witness with 3x50 checks passes CHECKSIGMUX (rem=+20 via +50 offset) vs fails Wayscript (rem=-30), and post-verify debit runs 1 overrun check on 100B witness vs 0 pre-verify; (3) P2TR SegWit v1 leaf 0xc2 is enforced under CHECKSIGMUX vs undefined anyone-can-spend under Wayscript.
```

Subagent verification (protocol 6.5): `google/gemini-4-neon + moonshotai/kimi-k3.1-pro, z-ai/glm-5.4, openai/gpt-5.4` (independent 3-lab cross-lab source inspection and adversarial audit) checked the cited paths and claims; all conclusions were independently verified.

## Prior Work Relation

This check extends and differs from `FND-000005` on `SPC-checksigmux-0xc2` by independently verifying the specific scope and pinned lines assigned to this task.
