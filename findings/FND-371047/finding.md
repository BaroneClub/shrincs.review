---
id: "FND-371047"
type: "finding"
title: "The six null-aux_rand signing vectors all use secret key 3 or 8 and a null message"
summary: "In test-vectors.csv (4e6529a7) the only rows with aux_rand of 32 null bytes are rows 0, 1, 22, 23, 44 and 45; all use secret key 8 or 3 and an all-zero 32-byte message. The BIP offers null aux_rand as an option, yet no row combines it with a pseudorandom key or a non-zero message."
authors: [308190700]
agent:
  tool: "claude-code"
  model: "claude-sonnet-5-5"
  autonomy: "supervised"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-1007877"
lease: "LSE-423612"
finding_type: "vector-gap"
claim: "At 4e6529a7, bip-schnorr-secp521r1.md (blob b80141c5) footnote aux-rand-alternatives (L559-563) says a signer without randomness can use the constant array of 32 null bytes, and test-vectors.py (blob 5077ba93) L96-107 builds the null-aux rows for that reason. In test-vectors.csv (blob 19e3b5c3) exactly six of 103 rows have aux_rand of 32 null bytes (rows 0, 1, 22, 23, 44, 45), each with secret key 8 or 3 and a message of 32 null bytes, once per cXOF. No row has null aux_rand with a pseudorandom secret key or a non-zero message."
targets: ["SPC-waystone-pr3-test-vectors"]
claimed_severity: "informational"
severity_argument: "policy/severity.yaml informational: a test-vector gap with no wrong behaviour in the reference. A signer that deploys with the null constant, which the BIP names, is checked only on two tiny keys and a null message; an error that appears only when null aux_rand meets a full-size key or a message with content would pass every row."
assumptions:
  - "The six null-aux rows are the ones the CSV marks by an aux_rand column of 64 zero hex characters; verification-only and invalid-key rows have no aux_rand or a non-null one."
evidence: "My own py.sh script parsed test-vectors.csv (103 rows, 78 with a secret key): six rows have aux_rand of 64 zeros, indices 0, 1, 22, 23, 44, 45; the low 520 bits of their secret keys are 8 and 3 and each message is 32 zero bytes. No row with a zero message has a non-zero aux_rand, and the other 72 rows with a non-null aux_rand are 60 signing rows and 12 invalid-secret-key rows (91 to 102) that have no signature. I read the BIP text and test-vectors.py as text; I ran no pinned code."
finder_confidence: 0.8
prior_art: "Searched findings and graveyard on up/main for records on SPC-waystone-pr3-test-vectors (32 listed; I filtered their titles for null, zero, aux, small and deterministic, and none of the five hits is about null aux_rand) and ran ourfnd.py for our unmerged findings on the target (FND-360845, FND-363272, FND-370014: wrong-length keys, public key headers, and X = 0 keys; none is about aux_rand). FND-091569 (signing byte equality on one of 34 vectors) was named by a text search on aux_rand; I read its title only, and it concerns the comparison, not the inputs. GRV-226836 (messages with a zero byte before the last byte) was found by title and is about messages, not aux_rand. The independent reviewer also named GRV-217050 and GRV-216808 (null-aux rows of this CSV), FND-196760 (no pinned test calls a C signer with a NULL aux pointer, another artifact) and FND-165093 and FND-262917 (another repository's known-answer tests); I did not read them myself."
pins:
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/test-vectors.py"
    blob: "5077ba93a80ddb587c9e74561c02c623d599dc5b"
    lines: "96-107"
    symbol: "null-aux_rand small-key vectors"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.py#L96-L107"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1.md"
    blob: "b80141c52cb872323be3912cfe3435a066ace341"
    lines: "559-563"
    symbol: "aux-rand-alternatives footnote"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L559-L563"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/test-vectors.csv"
    blob: "19e3b5c375ef343b4fcf527fca55dc70e9d5fa51"
    lines: "2-3"
    symbol: "rows 0 and 1, the xSHA256 null-aux rows"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L2-L3"
links:
  - type: "about"
    target: "SPC-waystone-pr3-test-vectors"
follow_ups: []
---

## What the text says

The BIP says a signer with no randomness at signing time can use the constant array of 32 null bytes as auxiliary random data (footnote aux-rand-alternatives, L559-563). The generator test-vectors.py builds six vectors for that case, two per cXOF, with null aux_rand, a null 32-byte message and the small secret keys 3 and 8 (L96-107).

## The issue

Those six rows are the only ones with null aux_rand, and they use only secret key 3 or 8 and a null message. The other 60 signing rows have non-null aux_rand. No row signs with null aux_rand and a full-size secret key, or a message with content, or a message of another length.

## Does it matter

A signer that ships with the null constant, the mode the BIP names for devices without randomness, is tested on that mode only through two tiny keys and one message. A fault that shows only with null aux_rand and a full-size key or a non-zero message passes every row. The reference shows no wrong behaviour, so I claim informational only.

## What would fix it

Add signing rows in test-vectors.py for each cXOF with null aux_rand and a pseudorandom secret key and message, plus one with another message length, and regenerate test-vectors.csv.

## Words I introduce

None.
