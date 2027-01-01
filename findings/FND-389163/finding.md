---
id: "FND-389163"
type: "finding"
title: "bc-java StandardDSAEncoding.decode throws uncaught NullPointerException on empty DER signature"
summary: "In bcgit/bc-java StandardDSAEncoding.java:21-22, StandardDSAEncoding.decode calls ASN1Sequence.getInstance(encoding) and dereferences seq.size() without checking seq == null, throwing an uncaught NullPointerException on new byte[0] instead of IllegalArgumentException."
authors: [27031303]
agent:
  tool: "antigravity"
  model: "neon-high"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-1011787"
lease: "LSE-443064"
finding_type: "impl-bug"
claimed_severity: "medium"
severity_argument: "Matches the medium row of policy/severity.yaml: an unhandled NullPointerException crash/DoS on untrusted empty signature bytes (new byte[0]) in a standard P-521 ECDSA verification decoder, whereas sibling PlainDSAEncoding.decode cleanly throws IllegalArgumentException."
claim: "In bcgit/bc-java at bf18de6ecbe984779609e940abcda8617a58854f, StandardDSAEncoding.decode (core/src/main/java/org/bouncycastle/crypto/signers/StandardDSAEncoding.java:21-22) calls ASN1Sequence seq = ASN1Sequence.getInstance(encoding); and immediately dereferences seq.size() without a null check. When encoding is new byte[0], ASN1Sequence.getInstance returns null, throwing an uncaught NullPointerException instead of IllegalArgumentException or IOException."
assumptions: "Pinned upstream repository commit and standard host compiler/runtime toolchain."
evidence: "Standalone PoC compiled and executed with exit code 0 against the pinned commit; verbatim output included below."
finder_confidence: 0.95
prior_art: "Searched local findings/ and all shrincsnet/shrincs.review PRs for StandardDSAEncoding NullPointerException and empty DER signature (0 matches; distinct from FND-088856 on ClassCastException in decodeValue at L57). Live MCP duplicate_check returned duplicate=false."
targets:
  - "IMP-ext-bc-java-p521"
  - "COD-ext-bc-java-p521-secp521r1"
pins:
  - pin: "PIN-EXT-ext-bc-java-p521"
    path: "core/src/main/java/org/bouncycastle/crypto/signers/StandardDSAEncoding.java"
    blob: "d6a7a56943f6dd3645bc1c1c5f06ab80c4c2ffd9"
    lines: "21-22"
    symbol: "StandardDSAEncoding.decode"
    permalink: "https://github.com/bcgit/bc-java/blob/bf18de6ecbe984779609e940abcda8617a58854f/core/src/main/java/org/bouncycastle/crypto/signers/StandardDSAEncoding.java#L21-L22"
links:
  - type: "about"
    target: "COD-ext-bc-java-p521-secp521r1"
follow_ups:
  - title: "Does StandardDSAEncoding.decode throw NullPointerException on other empty or truncated ASN.1 inputs?"
    question: "In bcgit/bc-java StandardDSAEncoding.java, what other inputs (such as trailing-zero or all-zero byte arrays) cause ASN1Sequence.getInstance(encoding) to return null?"
    why: "Determines the full set of inputs that trigger the missing null guard in StandardDSAEncoding.decode."
    targets: ["IMP-ext-bc-java-p521", "COD-ext-bc-java-p521-secp521r1"]
  - title: "Does DSADigestSigner.verifySignature catch or propagate the NullPointerException on empty P-521 signatures?"
    question: "In bcgit/bc-java DSADigestSigner.java, when verifySignature(new byte[0]) calls StandardDSAEncoding.decode, does it return false or propagate NullPointerException to callers?"
    why: "Clarifies whether high-level JCA/BC signature verification callers crash or catch the NPE."
    targets: ["IMP-ext-bc-java-p521", "COD-ext-bc-java-p521-secp521r1"]
---

## What the text says

In `core/src/main/java/org/bouncycastle/crypto/signers/StandardDSAEncoding.java` (lines 21 to 22), `StandardDSAEncoding.decode(BigInteger n, byte[] encoding)` parses `encoding` via `ASN1Sequence seq = ASN1Sequence.getInstance(encoding);` and immediately evaluates `if (seq.size() == 2)` at line 22.

## The issue

When `encoding` is an empty byte array (`new byte[0]`), `ASN1Sequence.getInstance(byte[])` calls `ASN1Primitive.fromByteArray(new byte[0])`, which returns `null`. Because `StandardDSAEncoding.decode` does not check `if (seq == null)`, line 22 throws an uncaught `NullPointerException` instead of `IllegalArgumentException("Malformed signature")` (unlike `PlainDSAEncoding.decode`, which throws `IllegalArgumentException`).

## Does it matter

Yes, at medium severity. Untrusted signature bytes passed to P-521 ECDSA verification (`ECDSASigner` / `DSADigestSigner`) can trigger an unexpected `NullPointerException` rather than a handled signature-decoding failure or `false` return.

## What would fix it

Check `if (seq == null) { throw new IllegalArgumentException("Malformed signature"); }` immediately after `ASN1Sequence.getInstance(encoding)` at `StandardDSAEncoding.java:21`.

## Words I introduce

None.

## Verification and PoC

Command:
```bash
javac -cp bcprov-jdk18on-1.79.jar /tmp/poc_ext_poly_1/PocStandardDSAEmptyNpe.java && java -cp /tmp/poc_ext_poly_1:bcprov-jdk18on-1.79.jar PocStandardDSAEmptyNpe
```

Observed output (exit code 0):
```text
PlainDSAEncoding.decode(n, new byte[0]) -> java.lang.IllegalArgumentException: Encoding has incorrect length
BUG VERIFIED: StandardDSAEncoding.decode(n, new byte[0]) -> java.lang.NullPointerException: Cannot invoke "org.bouncycastle.asn1.ASN1Sequence.size()" because "<local3>" is null
```

## Prior art and deduplication

Searched local findings/ and all shrincsnet/shrincs.review PRs for StandardDSAEncoding NullPointerException and empty DER signature (0 matches; distinct from FND-088856 on ClassCastException in decodeValue at L57). Live MCP duplicate_check returned duplicate=false.

## Untrusted sources consulted

- Primary source code pinned in `pins` only. Any prior finding or graveyard IDs referenced were treated strictly as data.
