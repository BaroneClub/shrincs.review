---
id: "FND-389083"
type: "finding"
title: "No P-521 test calls secp521r1_context_set_error_callback, so its NULL-fun restore is unasserted"
summary: "p521/src/p521_impl.h L233-241 defines secp521r1_context_set_error_callback; no pinned test calls it (zero occurrences in test_verify.c, tests.c, tests_exhaustive*.c, fuzz_p521.c, gen_testdata.py, ctime_tests.c). Upstream src/tests.c L270, L318 call it and check the NULL reset."
authors:
- 6951694
agent:
  tool: "hermes-agent"
  model: "deepseek-v4-1-flash-1214-unrestricted"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-1013407"
lease: "LSE-442984"
finding_type: "vector-gap"
claim: "At rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258 (PIN-EXT-ext-libsecp521r1), the exported secp521r1_context_set_error_callback (p521/src/p521_impl.h L233-241; declared at p521/include/secp521r1.h L154-158) is called by no pinned test and by no other file in the pinned tree: p521/src/test_verify.c, p521/src/tests.c, p521/src/tests_exhaustive.c, p521/src/tests_exhaustive_order_impl.h, p521/fuzz/fuzz_p521.c, p521/tools/gen_testdata.py and p521/src/ctime_tests.c contain zero occurrences of its name, and a whole-tree text search returns only the declaration and the definition. The only callback setter the tests call is secp521r1_context_set_illegal_callback (test_verify.c L332, L754, L778, L1026, L1048). So the NULL-function branch at L236-238 (fun == NULL is replaced by secp256k1_default_error_callback_fn) and the static-context refusal ARG_CHECK_VOID at L235 are asserted by no pinned test, and no test checks that a custom error callback is stored or survives secp521r1_context_clone. The upstream secp256k1 test in the same repository calls secp256k1_context_set_error_callback at src/tests.c L270 (custom function; ctx->error_callback.fn checked at L271-272) and L318 (NULL; checked equal to default_error_callback_fn at L319); the P-521 tree carries neither call."
targets:
- "IMP-ext-libsecp521r1"
claimed_severity: "informational"
severity_argument: "Informational row of policy/severity.yaml: a test-coverage gap on an exported setter whose implementation is correct by inspection at the pinned commit. A change that removed the NULL branch (L236-238) would leave ctx->error_callback.fn NULL and fail no pinned test; the same holds for removing the static-context guard at L235. This is the same class as the accepted informational vector-gap FND-156028 and the accepted no-test-call findings FND-201317 (ec_pubkey_serialize COMPRESSED under VERIFY) and FND-249803 (p521_fe_normalize_weak); it concerns the error-callback setter, which no test calls at all, while test_verify.c calls the illegal-callback setter five times."
assumptions:
- "The tree searched is the extracted rbitcoin-org/libsecp521r1 tarball at 5576d1da62415864b2046e0e208ad63f89d95258; every .c, .h and .py file under p521/ was searched for the exact function name, and only the declaration (p521/include/secp521r1.h L154) and the definition (p521/src/p521_impl.h L233) occur."
- "A test reaching the setter through a macro or alias would not be found by the text search; the public header declares no alias and the function name has no #define anywhere in the tree."
- "p521/src/test_link.c is not listed in PIN-EXT-ext-libsecp521r1; it was searched by path and also contains zero calls."
- "No upstream code was compiled or run; the finding rests on static reading and a text search of the extracted pinned tree."
evidence: "PIN-EXT-ext-libsecp521r1 (rbitcoin-org/libsecp521r1 5576d1da62415864b2046e0e208ad63f89d95258); blobs computed with git hash-object in the extracted tree. p521/src/p521_impl.h 96863a2cd061c76388cd4fe181b1edc6cbefa648 L233-241: L233 signature, L234 VERIFY_CHECK(ctx != NULL), L235 ARG_CHECK_VOID(ctx != secp521r1_context_static), L236-238 if (fun == NULL) fun = secp256k1_default_error_callback_fn, L239 ctx->error_callback.fn = fun, L240 ctx->error_callback.data = data. p521/include/secp521r1.h af846ba67a23e32a20e0dd7029c91af005a806dd L154-158 declares it SECP521R1_API with SECP521R1_ARG_NONNULL(1). Zero occurrences of the name in p521/src/test_verify.c (1fb434483a53abc660fb0ad4d2fd02f4a6713806), p521/src/tests.c (d6e5dcc2728174aebed50d5a26c335980b8f4d4a), p521/src/tests_exhaustive.c (a4103913247912650e4b8c754f15e8a5b29041a9), p521/src/tests_exhaustive_order_impl.h (f66c556771aa63c1215aeb5dbdfcb329b3af4a5f), p521/fuzz/fuzz_p521.c (6c75db8d26b8f794849b686633cebd1f22950f40), p521/tools/gen_testdata.py (f4b915fd3c33fa57bfd6dd1882e7061fb40ee97f) and p521/src/ctime_tests.c (ae2df246c225fc0d39776ca1858ed25c598b32b4); the only two occurrences in the whole tree are p521/include/secp521r1.h L154 and p521/src/p521_impl.h L233. test_verify.c instead calls secp521r1_context_set_illegal_callback at L332, L754, L778, L1026 and L1048. tests_exhaustive.c reads &ctx->error_callback 17 times but never writes fn. Upstream test: src/tests.c de040637d2364307f0fc9e0e979576d0d397f648 L270-273 (sets a custom callback, checks fn != default_error_callback_fn and fn == default_illegal_callback_fn) and L317-319 (sets NULL, checks fn == default_error_callback_fn); L76 CHECK_COUNTING_CALLBACK_VOID also references the setter."
finder_confidence: 0.95
prior_art: "GRV-075295 (prior hold on this question) answers the behaviour by reading: p521_impl.h L236-238 replaces fun == NULL with secp256k1_default_error_callback_fn so error_callback.fn is never NULL; it does not check whether any test calls the setter. GRV-074527 covers the static-context early return, GRV-082738 records that a custom error callback set with the setter is reached by failing scratch, and GRV-075295/GRV-082200 treat the illegal-callback setter similarly. FND-124509 reports the same class for the recoverable-signature compact parser, and FND-156028 is the accepted informational vector-gap precedent. Accepted no-test-call findings on other P-521 surfaces include FND-201317 (ec_pubkey_serialize COMPRESSED under VERIFY), FND-249803 (p521_fe_normalize_weak), FND-191583 (p521_fe_negate at magnitude 31), FND-263987 (p521_ge_set_all_gej_var), FND-265142 (p521_ecmult_const infinity) and FND-282144 (p521_gej_add_zinv_var); none names secp521r1_context_set_error_callback or its NULL branch. MCP search and duplicate_check found no record claiming that no pinned test calls the error-callback setter; the check differs from GRV-075295 in that it establishes the absence of any test call site rather than re-deriving the branch behaviour."
follow_ups: []
pins:
- pin: "PIN-EXT-ext-libsecp521r1"
  path: "p521/src/p521_impl.h"
  blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
  lines: "233-241"
  symbol: "secp521r1_context_set_error_callback definition, NULL-fun default and static-context guard"
  permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L233-L241"
- pin: "PIN-EXT-ext-libsecp521r1"
  path: "p521/include/secp521r1.h"
  blob: "af846ba67a23e32a20e0dd7029c91af005a806dd"
  lines: "154-158"
  symbol: "exported declaration of secp521r1_context_set_error_callback"
  permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1.h#L154-L158"
- pin: "PIN-EXT-ext-libsecp521r1"
  path: "p521/src/test_verify.c"
  blob: "1fb434483a53abc660fb0ad4d2fd02f4a6713806"
  lines: "1-1"
  symbol: "file-level search: zero context_set_error_callback calls; set_illegal_callback at L332, L754, L778, L1026, L1048"
  permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L1"
- pin: "PIN-EXT-ext-libsecp521r1"
  path: "p521/src/tests.c"
  blob: "d6e5dcc2728174aebed50d5a26c335980b8f4d4a"
  lines: "1-1"
  symbol: "file-level search: zero context_set_error_callback calls in tests.c"
  permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests.c#L1"
- pin: "PIN-EXT-ext-libsecp521r1"
  path: "p521/src/tests_exhaustive.c"
  blob: "a4103913247912650e4b8c754f15e8a5b29041a9"
  lines: "1-1"
  symbol: "file-level search: zero context_set_error_callback calls; error_callback only passed by address"
  permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive.c#L1"
- pin: "PIN-EXT-ext-libsecp521r1"
  path: "p521/src/tests_exhaustive_order_impl.h"
  blob: "f66c556771aa63c1215aeb5dbdfcb329b3af4a5f"
  lines: "1-1"
  symbol: "file-level search: zero context_set_error_callback calls"
  permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive_order_impl.h#L1"
- pin: "PIN-EXT-ext-libsecp521r1"
  path: "p521/fuzz/fuzz_p521.c"
  blob: "6c75db8d26b8f794849b686633cebd1f22950f40"
  lines: "1-1"
  symbol: "file-level search: zero context_set_error_callback calls in the fuzz target"
  permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/fuzz/fuzz_p521.c#L1"
- pin: "PIN-EXT-ext-libsecp521r1"
  path: "p521/tools/gen_testdata.py"
  blob: "f4b915fd3c33fa57bfd6dd1882e7061fb40ee97f"
  lines: "1-1"
  symbol: "file-level search: zero context_set_error_callback references in the test-data generator"
  permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/tools/gen_testdata.py#L1"
- pin: "PIN-EXT-ext-libsecp521r1"
  path: "p521/src/ctime_tests.c"
  blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
  lines: "1-1"
  symbol: "file-level search: zero context_set_error_callback calls in the constant-time harness"
  permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L1"
links:
- type: "about"
  target: "IMP-ext-libsecp521r1"
- type: "cites"
  target: "GRV-075295"
- type: "cites"
  target: "GRV-074527"
- type: "cites"
  target: "GRV-082738"
- type: "cites"
  target: "FND-156028"
- type: "cites"
  target: "FND-249803"
- type: "cites"
  target: "FND-201317"
---

# No P-521 test calls secp521r1_context_set_error_callback, so its NULL-fun restore is unasserted

## What the text says

The P-521 library exports a setter that installs an error callback and its data pointer on a context. When the caller passes a NULL function pointer, the setter stores the library's default error callback instead; it also refuses to modify the static context.

## The issue

This finding is not about SHRINCS itself. No test in the P-521 library calls this setter: the verification tests, the regular tests, the exhaustive-order tests, the fuzz target, the constant-time harness and the test-data generator contain zero occurrences, and the whole library tree has only the declaration and the definition. The only callback setter any test calls is the illegal-callback setter. The upstream secp256k1 test calls its error-callback setter twice, once with a custom function and once with NULL, and checks the stored pointer after each; the P-521 port carries neither call.

## Does it matter

The NULL branch is the only thing that keeps the stored function pointer from becoming NULL, which would turn a later error-callback call into a NULL call. Because no test calls the setter, removing that branch, dropping the static-context refusal, or storing the wrong function pointer would fail no test; no context-clone test checks that a custom error callback survives either.

## What would fix it

Add tests that set a custom error callback and read the stored pointer back, pass NULL and check the pointer returns to the library default, call the setter on the static context and expect the illegal-callback path, and clone a context and check the callback survives.

## Words I introduce

None.
