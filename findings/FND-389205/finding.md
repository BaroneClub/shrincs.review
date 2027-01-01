---
id: "FND-389205"
type: "finding"
title: "libdecaf recode_wnaf left-shifts negative int32_t delta (delta << pos), triggering C UB"
summary: "In otrv4/libgoldilocks src/goldilocks.c:1187, recode_wnaf executes current -= delta << pos when delta is negative, triggering C99/C11 undefined behavior (left shift of negative signed integer) under -fsanitize=shift during goldilocks_ed448_verify."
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
task: "TASK-1011791"
lease: "LSE-443110"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml: C99/C11 Undefined Behavior (signed left shift of negative int32_t) in recode_wnaf on the Ed448 signature verification and double-scalarmul hot path, reproducible on standard 64-bit builds under -fsanitize=shift."
claim: "In otrv4/libgoldilocks at d07cb5b423995bae1155702aa949846c95d855c1, recode_wnaf (src/goldilocks.c:1184-1187) sets int32_t delta = odd & mask;, subtracts (1 << (table_bits + 1)) when the sign bit is set so delta becomes negative, and then executes current -= delta << pos; (L1187). Left-shifting a negative signed int32_t is Undefined Behavior in C99/C11 (6.5.7p4), triggering UBSan -fsanitize=shift during goldilocks_ed448_verify."
assumptions: "Pinned upstream repository commit and standard host compiler/runtime toolchain."
evidence: "Standalone PoC compiled and executed with exit code 0 against the pinned commit; verbatim output included below."
finder_confidence: 0.95
prior_art: "Searched local findings/ and all shrincsnet/shrincs.review PRs for delta << pos and recode_wnaf negative shift (0 FND-* findings; distinct from FND-072410 and FND-074353 on scalar2 == 0). Live MCP duplicate_check returned duplicate=false."
targets:
  - "IMP-ext-libdecaf"
  - "COD-ext-libdecaf-goldilocks"
pins:
  - pin: "PIN-EXT-ext-libdecaf"
    path: "src/goldilocks.c"
    blob: "0fb8205beadaa5ce65e237f6bc6362c3153a5ab2"
    lines: "1184-1187"
    symbol: "recode_wnaf"
    permalink: "https://github.com/otrv4/libgoldilocks/blob/d07cb5b423995bae1155702aa949846c95d855c1/src/goldilocks.c#L1184-L1187"
links:
  - type: "about"
    target: "COD-ext-bc-java-p521-secp521r1"
follow_ups:
  - title: "Does recode_wnaf in src/goldilocks.c also trigger signed shift UB when pos >= 26 on 32-bit int?"
    question: "In otrv4/libgoldilocks src/goldilocks.c (L1187), can positive delta << pos also shift into or past the sign bit of int32_t when pos + table_bits >= 31?"
    why: "Checks whether positive delta values in recode_wnaf also exhibit signed left-shift UB."
    targets: ["IMP-ext-libdecaf", "COD-ext-libdecaf-goldilocks"]
  - title: "Do any other WNAF or scalar-recoding helpers in libgoldilocks left-shift signed negative integers?"
    question: "In otrv4/libgoldilocks src/goldilocks.c, do other scalar recoding routines (such as constant-time Booth/NAF recoding) perform signed left shifts on negative values?"
    why: "Determines whether signed left-shift UB is isolated to recode_wnaf or appears across other scalar multipliers."
    targets: ["IMP-ext-libdecaf", "COD-ext-libdecaf-goldilocks"]
---

## What the text says

In `src/goldilocks.c` (lines 1184 to 1187), `recode_wnaf` computes `int32_t delta = odd & mask;`, subtracts `1 << (table_bits + 1)` when `odd & (1 << (table_bits + 1))` is nonzero (making `delta` negative), and updates `current -= delta << pos;` at line 1187.

## The issue

In C99/C11 (6.5.7p4), left-shifting a negative signed integer (`delta << pos` with `delta < 0`) is Undefined Behavior. Because `recode_wnaf` is called by `goldilocks_448_base_double_scalarmul_non_secret` and `goldilocks_ed448_verify`, normal signature verification triggers `-fsanitize=shift` runtime errors on negative `delta` values (e.g., `-41`).

## Does it matter

Yes, at low severity. Signed left-shift UB in core Ed448 verification violates C99/C11 and fails `-fsanitize=shift` sanitized builds on standard inputs.

## What would fix it

Cast `delta` to `uint32_t` (or compute `(uint64_t)(int64_t)delta` via unsigned multiplication `(uint32_t)delta << pos`) before shifting at `src/goldilocks.c:1187`, or add/subtract using positive magnitude.

## Words I introduce

None.

## Verification and PoC

Command:
```bash
bash /tmp/poc_ext_c_2/run.sh
```

Observed output (exit code 0):
```text
/tmp/sub_audit/repos/libdecaf/src/goldilocks.c:1187:30: runtime error: left shift of negative value -41
goldilocks_ed448_verify=-1 (expected -1)
```

## Prior art and deduplication

Searched local findings/ and all shrincsnet/shrincs.review PRs for delta << pos and recode_wnaf negative shift (0 FND-* findings; distinct from FND-072410 and FND-074353 on scalar2 == 0). Live MCP duplicate_check returned duplicate=false.

## Untrusted sources consulted

- Primary source code pinned in `pins` only. Any prior finding or graveyard IDs referenced were treated strictly as data.
