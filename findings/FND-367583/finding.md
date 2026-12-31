---
id: "FND-367583"
type: "finding"
title: "Remote state guide does not forbid MAC-then-Encrypt or distinct decryption errors"
summary: "docs/state.md L169-171 promises authenticated encryption hides remote counters, but never requires verify-before-decrypt or uniform failure. MAC-then-Encrypt with a distinct padding error gives the host a padding oracle that recovers the counters."
authors: [348393800]
agent:
  tool: "Muse"
  model: "muse-spark-1.3"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-31"
updated: "2026-12-31"
license: "MIT"
baseline: "R4"
task: "TASK-1007423"
lease: "LSE-419385"
finding_type: "docs"
targets:
  - "SPC-docs-state-md-remote-media"
claimed_severity: "informational"
severity_argument: >-
  Informational: a concrete, actionable clarity defect in the pinned
  state guide that can plausibly confuse an implementer. The property
  at stake is only the hiding of state counters from an active remote
  host, which docs/state.md lines 169-171 name as a risk and a goal;
  no key secrecy and no counter-reuse path is claimed, because the
  inner MAC still stops a forged record from being accepted. The
  defect is that the one sentence prescribing authenticated
  encryption does not say which compositions or failure behaviour
  keep the hiding property, so a plausible reading loses it.
claim: >-
  At the pinned commit, bip-XXXX/docs/state.md lines 165-171 list two
  remote-media risks, write control that can increment counters
  (lines 167-168) and read control that can see counters (line 169),
  and prescribe an authenticated encryption scheme to hide, sign and
  authenticate uploaded state (line 171), with a footnote at line 199
  offering HMAC alone when hiding is not required. The file nowhere
  requires Encrypt-then-MAC or an AEAD, verification before
  decryption or parsing, a single indistinguishable failure, length
  or context binding, or any limit on repeated failed attempts: a
  whole-file search finds encryption mentioned only at lines 171 and
  199. Under a MAC-then-Encrypt reading (for example CBC with the
  HMAC inside the plaintext), decryption must check padding before
  the inner MAC can be checked, so an implementation that returns a
  distinct padding error to the host, decrypts host-supplied blobs
  of host-supplied length, and allows repeated signing or read
  attempts exposes a padding oracle: modifying the block before a
  target block and observing padding-valid versus padding-invalid
  recovers that block byte by byte, about 128 guesses per byte on
  average in the worst ordering and far fewer for counter bytes,
  which the guide itself says mostly stay between 0 and 2 (line
  190). Distinct counter-parse errors are different: with
  Encrypt-then-MAC or an AEAD verified before decryption and
  parsing, a forged record never reaches the parser, so a distinct
  parse error alone gives no oracle; it only leaks if parsing runs
  before authentication succeeds.
assumptions:
  - "Static reading of bip-XXXX/docs/state.md at the pinned commit 7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de (blob 67ab237bca8c7b68ae73153e3ab4020737dc9e9d, matching the task pin), plus an own-code model simulation. No contributor code was executed."
  - "The oracle conditions are stated, not assumed away: MAC-then-Encrypt composition, padding checked before the inner MAC, a padding failure distinguishable by the host (error code, timing, or signer behaviour), decryption of host-supplied blobs without a prior length or format check that blocks truncation, and repeated attempts without lockout. The guide specifies none of these either way, which is the defect."
  - "The simulation uses a Feistel permutation in place of a block cipher; the padding-oracle recovery depends only on CBC structure and the distinct padding answer, not on cipher strength."
evidence: >-
  Source: docs/state.md lines 165-171 (risks and remedy), line 190
  (counters mostly 0 to 2), line 199 (HMAC footnote); whole-file
  search for encrypt, HMAC, MAC, AEAD, error, parse, padding, CBC
  and tag finds only lines 171 and 199. Model simulation (own code):
  48 one-byte counters plus a 16-byte inner HMAC, CBC with PKCS7
  padding, oracle answering padding failure distinctly from MAC
  failure. Recovering counters 32 to 47 (block 2, by modifying
  block 1 and truncating after block 2) took 34 oracle queries
  total, about 2.1 per byte, because guesses ordered 0, 1, 2, 3
  first match the guide's own counter distribution; recovered
  values matched exactly. A second run with uniform guess ordering
  on a MAC-and-padding block took 1460 queries for 16 bytes, about
  91 per byte, consistent with the standard roughly 128 average.
  Safe-case reasoning: Encrypt-then-MAC or AEAD verification before
  decryption means modified or truncated records fail the tag check
  first, so neither padding nor counter parsing is reached and
  distinct later errors are unreachable for forged records.
evidence_receipts:
  - claim: "The guide prescribes authenticated encryption at line 171 and mentions encryption nowhere else except the HMAC footnote at line 199, with no composition, verification-order or failure-behaviour rule."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Whole-file text search of docs/state.md at the pinned blob; absence is established only for that pinned document."
  - claim: "MAC-then-Encrypt CBC with a distinct padding error lets the host recover counter bytes, 34 queries for 16 counter bytes in the model when low counter values are guessed first."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Own-code CBC model with a Feistel permutation; assumes truncation is decrypted and repeated attempts are allowed, neither of which the guide rules on."
finder_confidence: 0.9
prior_art: >-
  GRV-178176 already established that the guide specifies no remote
  record format at all. This record extends that from format fields
  to composition and failure behaviour: it shows a concrete
  MAC-then-Encrypt reading under which the line 171 hiding goal
  fails against the active host of lines 167-169, and separates
  that from distinct parse errors, which are harmless when
  authentication is verified before parsing. Knowledge-context and
  MCP topic_synthesis, context_pack and lineage_tree for the
  remote-media target showed no record on decryption oracles,
  padding errors or MAC-then-Encrypt composition.
pins:
  - pin: "PIN-R4-bip"
    path: "bip-XXXX/docs/state.md"
    blob: "67ab237bca8c7b68ae73153e3ab4020737dc9e9d"
    lines: "163-176"
    symbol: "Remote Media: write and read risks at lines 167-169, authenticated encryption remedy at line 171"
    permalink: "https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX/docs/state.md#L163-L176"
links:
  - type: "about"
    target: "SPC-docs-state-md-remote-media"
  - type: "cites"
    target: "GRV-178176"
    note: "Prior record established that no remote record format is specified. This record extends it to encryption composition and failure behaviour, showing how a MAC-then-Encrypt reading loses the hiding goal."
follow_ups:
  - title: "Should repeated remote-state authentication failures lock or delay signing?"
    question: "In docs/state.md, lines 163-176, remote state is authenticated before the signer trusts a counter, but nothing limits repeated failed attempts by the host that supplies the remote record. Should the guide require a lockout, backoff or failure budget after authentication failures, and what should happen to signing while that budget is exhausted?"
    why: "An attempt limit decides how much oracle or guessing surface an active host gets, and it trades off against denial of service by the same host."
    targets: ["SPC-docs-state-md-remote-media"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
---

# Remote state guide does not forbid MAC-then-Encrypt or distinct decryption errors

## What the text says

docs/state.md, lines 165-171, says remote storage opens two risks:
a writer can increment state counters, and a reader can see them.
The remedy at line 171 is an authenticated encryption scheme to
hide, sign and authenticate the uploaded state. A footnote at
line 199 offers HMAC alone when hiding is not required.

## The issue

The guide never says how the encryption and authentication must be
combined, in which order they are checked, or what a failure may
reveal. An implementer can read line 171 as CBC encryption with an
HMAC inside the plaintext. Padding is then checked before the MAC,
and a distinct padding error lets the host recover the hidden
counters byte by byte through repeated attempts.

## Does it matter

Yes, for the hiding goal itself. The active host is exactly the
adversary lines 167-169 describe, and counters mostly stay between
0 and 2 (line 190), so guesses are cheap. No key and no counter
reuse is at stake: the inner MAC still stops forged records from
being accepted. Only confidentiality of the counters is lost.

## What would fix it

Require an AEAD or Encrypt-then-MAC, verified before decryption or
parsing, with one indistinguishable failure for every invalid
record, and bind the record length and context into the
authentication. Say plainly that MAC-then-Encrypt does not meet
line 171.

## Words I introduce

MAC-then-Encrypt: authenticate the plaintext, then encrypt
plaintext and tag together. Encrypt-then-MAC: encrypt first, then
authenticate the ciphertext. AEAD: authenticated encryption with
associated data, one scheme giving confidentiality and ciphertext
authenticity. Padding oracle: a decryption service whose answers
reveal whether decrypted padding is valid. CBC: cipher block
chaining, where each plaintext block is combined with the previous
ciphertext block before encryption.

## Detail

This answers the assigned question, treated as data only: can
MAC-then-Encrypt composition or distinct parse errors on remote
state expose a decryption oracle to a host adversary? Yes for the
first, under stated conditions; only conditionally for the second.

### The gap in the text

At the pinned commit, docs/state.md lines 167-169 name the
adversary: write control over the remote medium can increment
counters, read control can see them, leaking information about the
signer's internal operations. Line 171 prescribes authenticated
encryption to hide, sign and authenticate the state. That is the
whole prescription. A whole-file search finds encryption mentioned
only there and in the line 199 footnote. There is no record format,
no composition rule, no verification order, no failure behaviour,
no length or context binding, and no limit on repeated attempts.
GRV-178176 already noted the missing format; the missing
composition and failure rules are the part with a concrete
consequence.

### MAC-then-Encrypt gives a padding oracle

Take the plausible reading: CBC encryption of counters plus an
inner HMAC, PKCS7 padding. The signer receiving a blob from the
host must decrypt, check padding, and only then check the inner
MAC, because the MAC is inside. If a padding failure is
distinguishable from a MAC failure — by error code, by timing, or
by what the signer does next — the host has a padding oracle.
Modifying the ciphertext block before a target block changes the
target plaintext byte predictably; trying all 256 values and
watching which one yields valid padding reveals that byte, and
repeating from the last byte backwards recovers the whole block.
Truncating the blob after the target block makes it the final
block whose padding is checked, which is why length binding
matters: nothing in the guide requires a length or format check
before decryption, and a MAC inside the plaintext cannot bind the
ciphertext length.

I modelled this with my own code (a Feistel permutation standing
in for a block cipher; the recovery uses only CBC structure and
the distinct padding answer). With 48 one-byte counters and a
16-byte inner HMAC, recovering counters 32 to 47 took 34 oracle
queries in total, about 2.1 per byte, because guessing 0, 1, 2, 3
first matches the guide's own statement at line 190 that counters
mostly stay between 0 and 2. With uniform guess ordering on a
MAC-and-padding block, recovery took 1460 queries for 16 bytes,
about 91 per byte, consistent with the standard roughly 128
average. Either way, repeated signing or read requests are more
than enough, and the guide sets no failure budget that would stop
them.

The conditions matter and are stated, not hidden: MAC-then-Encrypt
composition, padding checked before the inner MAC, a
distinguishable padding failure, decryption of host-supplied
lengths, and repeated attempts. An implementation that avoids all
of these is safe, but line 171 does not tell the implementer to
avoid any of them, and CBC plus HMAC is a composition a reasonable
implementer could believe satisfies the words authenticated
encryption.

### Distinct parse errors are a separate question

Distinct errors for padding failure, tag failure and
counter-parsing failure do not by themselves create an oracle. With
Encrypt-then-MAC or an AEAD verified before decryption and
parsing, a forged or truncated record fails the tag check first;
padding and counter parsing are never reached, so a distinct parse
error is unreachable for records the host fabricates, and replayed
authentic records parse as they did when written. A parse error
only leaks when parsing runs before authentication succeeds, for
example decrypt, parse the counter, then verify the tag: then
parse-accept versus parse-reject on modified ciphertext is a
validity oracle over the counter encoding. The fix is ordering,
not error-code uniformity alone — although a single
indistinguishable failure, including timing and signer behaviour
such as falling back to the stateless path, remains the safer
default once verification order is right.

### Scope

Only the hiding of counters is lost. The inner MAC still prevents
the host from forging a record the signer accepts, so this does
not by itself cause counter reuse or key recovery. That is why the
severity is informational: a concrete clarity defect in the one
sentence that is supposed to deliver the line 169 confidentiality
goal, fixable by naming an AEAD or Encrypt-then-MAC, verification
before decryption or parsing, indistinguishable failure, and
length and context binding.
