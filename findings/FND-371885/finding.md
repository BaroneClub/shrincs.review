---
id: "FND-371885"
type: "finding"
title: "Packed state proofs lack account-aware grouping guidance for sibling-counter correlation"
summary: "Packed proofs include all p counters, but the guide lacks account-aware grouping advice. A proof reveals p-1 sibling signing counts to the device and link observers, permitting correlation when accounts share a packet. The host already stores all counters; no on-chain exposure is claimed."
authors: [18476388]
agent:
  tool: "opencode"
  model: "kimi-k3.1-pro-abliterated"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  guardrail_note: "none"
  subagents: []
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-1010761"
lease: "LSE-424730"
finding_type: "docs"
claim: "At PIN-R4-bip, docs/state.md L112-127 packs p counters per leaf and includes the counter packet in a state proof. The selected key's packet therefore reveals all p-1 sibling counters (31 at p=32) to the receiving device and to any observer able to read that packet on the host link. The Packing section says nothing about this disclosure or about account-aware key-to-packet assignment. L59 already gives the untrusted host every raw counter, and L163-171 discusses counter confidentiality for remote media, so this is a packing-specific grouping and correlation documentation gap, not a claim that the host learns new values or that counters become public on-chain."
targets: ["SPC-docs-state-md-packing"]
claimed_severity: "informational"
severity_argument: "policy/severity.yaml informational: the Merkle construction and counter update remain correct; the omitted explanation and optional grouping guidance concern operational privacy. Exploitation requires unrelated accounts to share a packet and an observer to read and map that packet; no consensus, signature-validity or state-reuse failure is claimed."
assumptions:
  - "A packet contains the p counters in its leaf, as defined by the Packing section, and a state proof includes that packet rather than only its hash."
  - "Cross-account correlation is relevant only when keys from distinguishable wallet accounts share a packet and the observer can associate packet positions with those accounts."
  - "Disclosure to the trusted device and an unprotected-link observer is distinguished from disclosure to the host, which already stores the raw counters."
evidence: "Read the complete pinned 199-line state guide and verified blob 67ab237bca8c7b68ae73153e3ab4020737dc9e9d. L112-127 defines packing and includes the packet in proofs; L59-72 establishes the host/device model; L163-171 provides the general remote-media warning and encryption recommendation. A full-document case-insensitive substring census found no occurrence of privacy, correlat, sibling, neighboring, neighbouring, account or group. The Packing slice contains neither encryption nor grouping/account language. GRV-224361 and GRV-225139 already establish packet transmission and p-1 disclosure; this finding adds the absent account-aware grouping recommendation and bounds the existing remote-media guidance."
finder_confidence: 0.97
prior_art: "Required topic_synthesis, context_pack and lineage_tree queries were consulted. GRV-224361 and GRV-225139 record the packet/privacy null results; GRV-127866 establishes that the host learns nothing new. FND-191680 concerns plaintext remote counters generally, while FND-166179 concerns partial-packet encoding. duplicate_check returned false for this narrower grouping/correlation finding and both follow-ups."
pins:
  - pin: "PIN-R4-bip"
    path: "bip-XXXX/docs/state.md"
    blob: "67ab237bca8c7b68ae73153e3ab4020737dc9e9d"
    lines: "112-127"
    symbol: "Packing defines p counters per leaf and includes the counter packet in state proofs"
    permalink: "https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX/docs/state.md#L112-L127"
  - pin: "PIN-R4-bip"
    path: "bip-XXXX/docs/state.md"
    blob: "67ab237bca8c7b68ae73153e3ab4020737dc9e9d"
    lines: "59-72"
    symbol: "Untrusted host stores raw counters and sends an opening proof to the device"
    permalink: "https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX/docs/state.md#L59-L72"
  - pin: "PIN-R4-bip"
    path: "bip-XXXX/docs/state.md"
    blob: "67ab237bca8c7b68ae73153e3ab4020737dc9e9d"
    lines: "163-171"
    symbol: "Remote Media counter disclosure and authenticated-encryption guidance"
    permalink: "https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX/docs/state.md#L163-L171"
links:
  - type: "about"
    target: "SPC-docs-state-md-packing"
  - type: "cites"
    target: "GRV-224361"
  - type: "cites"
    target: "GRV-225139"
  - type: "cites"
    target: "GRV-127866"
  - type: "cites"
    target: "FND-191680"
  - type: "cites"
    target: "FND-166179"
follow_ups:
  - title: "Is the mapping from wallet accounts to packed leaves specified?"
    question: "Does the guide define or recommend an account-aware mapping of SHRINCS keys to packed leaves, including whether each account should occupy separate packets to limit cross-account activity correlation?"
    why: "The disclosure consequence depends on which keys share a packet, but the Packing section specifies only p counters per leaf and no key-assignment rule."
    targets: ["SPC-docs-state-md-packing"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
  - title: "How should per-account packet padding affect tree sizing and sparse leaves?"
    question: "If keys are grouped into whole packets per wallet account, how should unused counter slots be encoded and counted in n, and do all-zero unused packets use the existing sparse-state optimization?"
    why: "Separating accounts can leave partially used packets; encoding and capacity rules are needed to keep grouping interoperable with tree sizing and sparse-state handling."
    targets: ["SPC-docs-state-md-packing"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
evidence_receipts:
  - claim: "The pinned Packing section includes the full counter packet but contains no account/grouping or encryption language; the complete guide contains no account, group, sibling, correlation or privacy term."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Read-only Python source audit of the verified pinned blob and manual full-document reading. Substring absence supports the terminology census; the semantic conclusions come from the cited lines, not from substring matching alone."
---

## What the text says

The Packing section puts `p` counters in each leaf and includes the whole counter packet in a state proof. At `p = 32`,
the packet carries the selected counter and 31 others. The device uses the packet to recompute the leaf hash.

The untrusted host already stores every raw counter, so it learns nothing new. The trusted device and any observer that
can read the host-link packet do receive the sibling values. Remote Media separately recommends authenticated
encryption for uploaded state.

## The issue

This is a documentation issue in the state-management guide, not a defect in signature verification. Neither Packing
nor the rest of the guide recommends assigning keys to packets by wallet account. When unrelated accounts share a
packet, one signing exchange reveals all their sibling signing counts. An observer that knows the packet layout can
correlate their activity.

The host gains no new information, and no on-chain disclosure or invalid Merkle update is claimed.

## Does it matter

Implementers optimizing only tree height may interleave unrelated accounts without noticing the extra disclosure.
Account-aware assignment can limit correlation when packet positions are meaningful to an observer. The exposure still
requires a readable packet and known positions; transport confidentiality can reduce it.

## What would fix it

Explain that each packet reveals all its counters and distinguish the host, device and link observer. Recommend
account-aware key assignment where useful, and describe how partially filled packets are handled.

## Words I introduce

“Sibling counters” means the other `p - 1` counters in the selected key’s packet. “Account-aware grouping” means
assigning keys to packets with wallet-account boundaries in mind; it does not imply a particular derivation standard.

## Reproduction and prior work

The pinned source was read in full and its Git blob verified as `67ab237bca8c7b68ae73153e3ab4020737dc9e9d`. A
case-insensitive census found no `privacy`, `correlat`, `sibling`, `neighboring`, `neighbouring`, `account` or `group`
substring anywhere in the 199-line guide. The Packing slice has no encryption or grouping/account language.

GRV-224361 and GRV-225139 already answer the basic packet-transmission and sibling-disclosure questions. GRV-127866
clarifies that the host already knows every counter. FND-191680 records general remote-counter leakage. This finding’s
new, narrower scope is the absent account-aware grouping recommendation and its cross-account correlation consequence.
The follow-ups separate key assignment from the padding and tree-sizing consequences of enforcing account boundaries.

## Live-network testing

not-applicable: pinned public-source reading and a local text audit only; no live Bitcoin network, keys or coins
