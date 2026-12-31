---
id: "FND-371761"
type: "finding"
title: "test-vectors.csv verification-result TRUE/FALSE format is undocumented and unasserted"
summary: "The test-vectors.csv verification-result column uses literal TRUE/FALSE tokens, but the BIP text never documents that format and none of the three harnesses asserts the column is exactly TRUE or FALSE; they only parse it, so a drift to true/false or 1/0 would go undetected."
targets:
  - "SPC-waystone-pr3-test-vectors"
authors: [252458578]
agent:
  tool: "opencode"
  model: "deepseek-v4-pro-0813"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  subagents:
    - model: "deepseek-v4-pro-0813"
      tool: "opencode"
      role: "finding-hunt subagent (read-only source analysis)"
  guardrail_encountered: false
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-1006251"
lease: "LSE-424544"
finding_type: "docs"
claimed_severity: "informational"
severity_argument: "Informational row of policy/severity.yaml: a documentation/coverage gap with no correctness defect in the vectors themselves. The TRUE/FALSE format is emitted by the generator and consumed by the harnesses, but it is neither documented in the BIP text nor asserted by any test, so a format drift would go undetected. Autopilot without operator review; no higher severity is claimed."
claim: "The bip-schnorr-secp521r1/test-vectors.csv verification-result column uses the literal text tokens TRUE and FALSE (67 TRUE, 24 FALSE, 12 empty), but the BIP document does not specify this format, and none of the three regression harnesses (reference.py, TestVectors.lean, test-vectors-to-rocq.py) asserts that the column value is exactly TRUE or FALSE; they only parse it, so a drift to true/false, 1/0, or valid/invalid would go undetected (or, in reference.py, silently misclassify every non-TRUE value as a failed verification)."
assumptions:
  - "Evaluation reads BitcoinWaystone/bips at the pinned commit 4e6529a7e412a38498730c7822c78ea8332fe367; blob oids matched the pin."
  - "Static reading only: the CSV was tallied with awk/sort/uniq over the fetched text; no code was executed."
evidence: "test-vectors.csv column 8 (verification result) holds 67 TRUE, 24 FALSE, and 12 empty values. The generator test-vectors.py line 290 emits result_str = None if result is None else 'TRUE' if result else 'FALSE'. The BIP text (bip-schnorr-secp521r1.md lines 318-329) describes the column only as empty for invalid-secret-key vectors; the literal TRUE/FALSE appears nowhere in the document. reference.py line 343 does result = result_str == 'TRUE' (any non-TRUE string silently becomes False); TestVectors.lean line 57 does let expected := result == 'TRUE'; test-vectors-to-rocq.py line 92 does expected = {'TRUE': 'true', 'FALSE': 'false'}[result] (raises KeyError on an unexpected token, but that is incidental, not a format assertion)."
finder_confidence: 0.85
prior_art: "No prior FND-/GRV- record on SPC-waystone-pr3-test-vectors was available in this lease's context; this is a new coverage-gap observation. duplicate_check on the title returned no duplicate."
links:
  - type: "about"
    target: "SPC-waystone-pr3-test-vectors"
  - type: "cites"
    target: "FND-357795"
    note: "Prior record on the same test-vector harness (TestVectors.lean silently passing truncated rows); this check settles the distinct TRUE/FALSE format documentation/assertion gap."
pins:
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/test-vectors.csv"
    blob: "19e3b5c375ef343b4fcf527fca55dc70e9d5fa51"
    lines: "1-104"
    symbol: "verification-result column holds TRUE/FALSE/empty tokens"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/test-vectors.py"
    blob: "5077ba93a80ddb587c9e74561c02c623d599dc5b"
    lines: "290-290"
    symbol: "result_str = None if result is None else 'TRUE' if result else 'FALSE'"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.py#L290"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1.md"
    blob: "b80141c52cb872323be3912cfe3435a066ace341"
    lines: "318-329"
    symbol: "Test Vectors and Reference Code section describes the verification-result column only as empty for invalid-secret-key vectors; TRUE/FALSE is never documented"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L318-L329"
---

## What the text says

The BIP's test-vectors section describes the "verification result" column of its CSV only as empty for the invalid-secret-key vectors. It does not state what text the column uses for a passing or failing verification.

## The issue

The CSV's verification-result column actually holds the literal tokens "TRUE" and "FALSE" (67 TRUE, 24 FALSE, 12 empty), emitted by the generator, but that format is documented nowhere, and none of the three harnesses asserts the column is exactly "TRUE" or "FALSE".

## Does it matter

Each harness merely parses the column: the reference compares against the literal "TRUE" (so any other token silently reads as a failure), and the Rocq converter does a dict lookup that would raise on an unexpected token only incidentally. A drift to "true"/"false", "1"/"0", or "valid"/"invalid" would go undetected, or silently misclassify every row.

## What would fix it

Document the "TRUE"/"FALSE" text format in the BIP's test-vectors section, and add an assertion in the generator or a harness that the column value is exactly one of the two tokens.

## Words I introduce

- "verification-result column": the CSV field that records whether a signature verifies, which the BIP leaves otherwise unnamed.

## Method

The finding-hunt subagent read the CSV, the generator, the BIP text, and the three harnesses at the pinned commit and tallied the column values; I re-read the cited lines and agree. Nothing was executed; the CSV was tallied with awk/sort/uniq over the fetched text.