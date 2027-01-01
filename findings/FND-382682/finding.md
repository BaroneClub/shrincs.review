---
id: "FND-382682"
type: "finding"
title: "FixedArrayBuffer::operator=(const Block&) omits return statement, causing unconditional C++ UB"
summary: "In otrv4/libgoldilocks at d07cb5b4, FixedArrayBuffer<Size>::operator=(const Block&) in secure_buffer.hxx (lines 359-361) declares return type FixedArrayBuffer& but omits return *this, causing unconditional C++ undefined behavior on every non-throwing call."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-neon-high"
      role: "independent adversarial finding skeptic"
created: "2027-01-01"
updated: "2027-01-01"
license: "MIT"
baseline: "R4"
task: "TASK-1012750"
lease: "LSE-436487"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml (severity-4): a non-security C++ wrapper implementation bug with no plausible path to a broken cryptographic property. Flowing off the end of the public value-returning operator FixedArrayBuffer<Size>::operator=(const Block&) is unconditional C++ undefined behavior ([stmt.return]/2), causing compilers to emit traps (e.g., Clang -O0 ud2/brk), omit the epilogue or miscompile/elide the non-throwing path under optimization, abort immediately under UBSan (-fsanitize=return), or return an uninitialized reference register to callers."
claim: "In otrv4/libgoldilocks at d07cb5b423995bae1155702aa949846c95d855c1 (PIN-EXT-ext-libdecaf), src/public_include/goldilocks/secure_buffer.hxx lines 359-361 define public member function `inline FixedArrayBuffer& operator=(const Block &b)` as `{ *this = FixedBlock<Size>(b); }` with no `return` statement. Whenever a caller assigns a `Block` (or derived `Buffer`) of matching length `Size` to a `FixedArrayBuffer<Size>`, overload resolution selects lines 359-361 as the exact/standard-conversion match, constructs `FixedBlock<Size>(b)` without throwing, assigns via lines 349-351, and flows off the closing brace of a non-void function without returning a value, triggering unconditional C++ undefined behavior ([stmt.return]/2)."
targets:
  - "COD-ext-libdecaf-goldilocks"
assumptions:
  - "Static read-only inspection of otrv4/libgoldilocks at commit d07cb5b423995bae1155702aa949846c95d855c1 (PIN-EXT-ext-libdecaf); no upstream code was compiled or executed."
  - "ISO C++11/14/17/20 standard semantics ([stmt.return]/2) when including public headers via <goldilocks.hxx> or <goldilocks/point_448.hxx>."
evidence: "Static line-by-line verification of src/public_include/goldilocks/secure_buffer.hxx (L239, L244-258, L295, L323, L328-376) and overload-resolution trace across FixedArrayBuffer::operator= overloads (L349-361), plus exhaustive alignment audit of secure_buffer.hxx, point_448.hxx, point_448.h, goldilocks.c, goldilocks_gen_tables.c, and word.h for LEAD-auto-FND-354068-2."
finder_confidence: 0.98
prior_art: "Searched all local findings/ (zero prior findings mention FixedArrayBuffer) and open shrincsnet/shrincs.review PRs (sibling FND-381283 covers word.h LP64 EINVAL). Prior finding FND-354068 covers alignof_precomputed_s; FND-334409 covers standalone header includes and OwnedOrUnowned::operator=(OwnedOrUnowned&&); FND-074450 covers SanitizingAllocator::deallocate. Bounded graveyard record GRV-047551 briefly noted the missing return in prose while closing a different wrapper-zeroization question without opening a finding. Live MCP duplicate_check returned duplicate=false."
pins:
  - pin: "PIN-EXT-ext-libdecaf"
    path: "src/public_include/goldilocks/secure_buffer.hxx"
    blob: "614137e691b7f24b4081d3aad59623918c36817b"
    lines: "328-361"
    symbol: "FixedArrayBuffer::operator=(const Block &)"
    permalink: "https://github.com/otrv4/libgoldilocks/blob/d07cb5b423995bae1155702aa949846c95d855c1/src/public_include/goldilocks/secure_buffer.hxx#L328-L361"
  - pin: "PIN-EXT-ext-libdecaf"
    path: "src/public_include/goldilocks/secure_buffer.hxx"
    blob: "614137e691b7f24b4081d3aad59623918c36817b"
    lines: "244-258"
    symbol: "FixedBlock::FixedBlock(const Block &)"
    permalink: "https://github.com/otrv4/libgoldilocks/blob/d07cb5b423995bae1155702aa949846c95d855c1/src/public_include/goldilocks/secure_buffer.hxx#L244-L258"
links:
  - type: "about"
    target: "COD-ext-libdecaf-goldilocks"
  - type: "cites"
    target: "FND-354068"
    note: "Parent finding whose terminal follow-up LEAD-auto-FND-354068-2 prompted this audit of secure_buffer.hxx and point_448.hxx."
  - type: "cites"
    target: "GRV-047551"
    note: "Earlier graveyard record that listed this missing return among wrapper-local observations without opening a finding; this finding isolates and verifies the unconditional C++ UB defect."
  - type: "cites"
    target: "FND-334409"
    note: "Disjoint finding covering standalone C++11 header includes and OwnedOrUnowned::operator=(OwnedOrUnowned&&) type errors at secure_buffer.hxx:445-453."
---

## What the text says

In `src/public_include/goldilocks/secure_buffer.hxx` (lines 328 to 376), the public C++ template `goldilocks::FixedArrayBuffer<Size>` provides a stack-allocated, self-zeroizing fixed-length buffer with three public copy-assignment overloads: `operator=(const FixedBlock<Size> &b)` (lines 349 to 351), `operator=(const FixedArrayBuffer<Size> &b)` (lines 354 to 356), and `operator=(const Block &b)` (lines 359 to 361). The first two overloads copy `Size` bytes into `storage` and end with `return *this;`.

## The issue

This finding is about the `otrv4/libgoldilocks` C++ wrapper header, not the SHRINCS protocol specification. In `src/public_include/goldilocks/secure_buffer.hxx` (lines 359 to 361), `FixedArrayBuffer<Size>::operator=(const Block &b)` is declared to return `FixedArrayBuffer&`, yet its body contains only `*this = FixedBlock<Size>(b);` with no `return` statement. Whenever a caller assigns a `Block` or derived `Buffer` whose length equals `Size` to a `FixedArrayBuffer<Size>`, execution completes the delegated copy and flows off the end of a non-void function without returning a value.

## Does it matter

Yes, at low severity. Under ISO C++ (`[stmt.return]/2`), flowing off the end of a value-returning function is unconditional undefined behavior even when the caller ignores the return value. Compilers commonly emit a trap instruction (such as Clang `-O0` `ud2`/`brk`), omit the epilogue or miscompile/elide the non-throwing path under optimization, and abort immediately under `-fsanitize=return`; compilers that return without trapping hand an uninitialized register to callers chaining assignment or binding the returned reference. Decaf448 cryptographic soundness is unaffected.

## What would fix it

Change line 360 of `src/public_include/goldilocks/secure_buffer.hxx` from `*this = FixedBlock<Size>(b);` to `return *this = FixedBlock<Size>(b);` (or add `return *this;` before the closing brace on line 361).

## Words I introduce

None.

## Detail

### 1. Missing `return` statement and overload resolution in `FixedArrayBuffer<Size>`

In `src/public_include/goldilocks/secure_buffer.hxx` (`614137e691b7f24b4081d3aad59623918c36817b`, lines 349–361, comments omitted):

```cpp
    inline FixedArrayBuffer& operator=(const FixedBlock<Size> &b) GOLDILOCKS_NOEXCEPT {
        memcpy(storage,b.data(),Size); return *this;
    }

    inline FixedArrayBuffer& operator=(const FixedArrayBuffer<Size> &b) GOLDILOCKS_NOEXCEPT {
        memcpy(storage,b.data(),Size); return *this;
    }

    inline FixedArrayBuffer& operator=(const Block &b) /*throw(LengthException)*/ {
        *this = FixedBlock<Size>(b);
    }
```

Trace for any public C++ caller including `<goldilocks.hxx>` or `<goldilocks/point_448.hxx>` (which pulls in `<goldilocks/common.h>`, `<stdlib.h>`, `<string.h>`, and `<goldilocks/secure_buffer.hxx>`):

1. **Reachability via standard C++ overload resolution:** Name lookup for `operator=` in `FixedArrayBuffer<Size>` finds its own declarations at lines 349, 354, and 359 (hiding the private deleted `operator=(const Block&) const` declarations in `Block` L239, `Buffer` L295, and `FixedBuffer` L323). Given `goldilocks::FixedArrayBuffer<N> dst;` and either a `goldilocks::Block src(ptr, N);` or a `goldilocks::Buffer src(ptr, N);` (`Buffer` inherits publicly from `Block` at line 261), `dst = src;` considers those three public overloads:
   - Line 349 (`const FixedBlock<N>&`) requires a user-defined conversion via `FixedBlock<N>::FixedBlock(const Block&)` (lines 247–249).
   - Line 354 (`const FixedArrayBuffer<N>&`) is not viable because `FixedArrayBuffer(const Block&)` (line 364) is `explicit`.
   - Line 359 (`const Block&`) is an exact match for `Block` (and a derived-to-base standard conversion for `Buffer`), so overload resolution unconditionally selects line 359.
2. **Normal non-throwing completion hits the closing brace:** When `src.size() == N`, `FixedBlock<N>(b)` (lines 247–249) checks `if (Size != b.size()) throw LengthException();` and succeeds without throwing. The prvalue `FixedBlock<N>` is an exact match for line 349 (delegating without recursing, as `FixedArrayBuffer(const FixedBlock<N>&)` at line 344 is `explicit`), which copies `Size` bytes and returns `*this`. Line 360 discards that return value, and control reaches line 361 (`}`) with no `return` statement.
3. **Unconditional C++ Undefined Behavior:** Per ISO C++ (`[stmt.return]/2`; C++11 §6.6.3/2, C++17 §9.6.3/2, C++20 §8.7.3/2), flowing off the end of a function returning a non-`void` type is undefined behavior regardless of whether the caller uses the returned reference. Clang emits a trap (`ud2`/`brk`) at `-O0` and lowers the fall-off to `unreachable` under `-O1`/`-O2` (emitting a trap, omitting the epilogue, or miscompiling/eliding the non-throwing path), `-fsanitize=return` (UBSan) aborts immediately, and compilers that return normally leave an uninitialized return register for chained assignment (`a = b = src;`) or reference binding (`auto &r = (dst = src);`).
4. **Why existing tests missed it:** Across `src/public_include/goldilocks/` (`ed448.hxx`, `point_448.hxx`) and `test/` (`test_goldilocks.cxx`, `bench_goldilocks.cxx`), `FixedArrayBuffer` instances are default-constructed, `NOINIT`-constructed, `Rng&`-constructed, or copy-constructed (and populated via `memcpy`, `rng.read`, or C calls), never assigned from `Block` via `operator=(const Block&)`.

### 2. Complete answer to terminal follow-up `LEAD-auto-FND-354068-2` (`TASK-1012750`)

Auditing the full pinned `otrv4/libgoldilocks` tree at `d07cb5b423995bae1155702aa949846c95d855c1` (`PIN-EXT-ext-libdecaf`) for the follow-up alignment question ("do any other exported opaque struct alignment constants, `OwnedOrUnowned` wrappers, or table generators allocate `gf_448_s`-containing structs using an alignment smaller than 32 bytes?") confirms **no additional `OwnedOrUnowned` subclass or exported `alignof_` constant exists beyond `precomputed_s`**:

- **Exported opaque struct alignment constants:** `goldilocks_448_alignof_precomputed_s` (`src/public_include/goldilocks/point_448.h:79`, defined at `src/goldilocks.c:66`) is the sole exported opaque-struct alignment constant in the library. All other `gf_448_s`-containing public types are complete types (`gf_448_s` at `point_448.h:33-35` carries `__attribute__((aligned(32)))` directly, and `goldilocks_448_point_s` at `point_448.h:66-70` inherits 32-byte alignment from its `gf_448_p` members); `goldilocks_448_scalar_s`, `goldilocks_keccak_sponge_s`, and `goldilocks_keccak_prng_s` contain no `gf_448_s`.
- **`OwnedOrUnowned` wrappers:** `Ed448Goldilocks::Precomputed` (`src/public_include/goldilocks/point_448.hxx:588-670`) is the sole subclass/instantiation of `OwnedOrUnowned<T, Wrapped>` (`secure_buffer.hxx:394-455`) in the codebase, already covered by `FND-354068` (and LP64 `EINVAL` in sibling `TASK-1012749`). `Ed448Goldilocks::Point` (`point_448.hxx:245-576`) embeds `goldilocks_448_point_p` by value rather than through `OwnedOrUnowned`.
- **Table generators:** `src/goldilocks_gen_tables.c` is the sole table generator. Its two `posix_memalign` calls (lines 75 and 82, for `precomputed_s` and the `niels_s` WNAF table sized by `sizeof_precomputed_wnafs` at `goldilocks.c:1234`) both reuse `API_NS(alignof_precomputed_s)`, already cited in `FND-354068`. Its emitted static tables (`precomputed_base_as_fe` at lines 103–105 and `precomputed_wnaf_as_fe` at lines 114–116) have element type `const gf` (`gf_448_s`, already `aligned(32)`), so appending `VECTOR_ALIGNED` does not reduce alignment below 32 bytes under GCC/Clang attribute rules.
- **Other allocators:** `SanitizingAllocator<T, alignment = 0>` (`secure_buffer.hxx:41-76, 463-483`) is instantiated in-tree only as `SecureBuffer` (`unsigned char`, alignment 1, no `gf_448_s`), though external callers instantiating it for `Ed448Goldilocks::Point` with default `alignment = 0` or through `rebind<U>` (line 53, which drops explicit `alignment`, already noted in `FND-074450`) would fall back to `malloc`. Internal helper `malloc_vector` (`src/include/word.h:227-237`) also passes `sizeof(big_register_t)` to `posix_memalign` but has zero callers in the repository.

### 3. Scope, prior art, and deduplication

- **Scope (`policy/severity.yaml` `severity-4`):** Non-security `low` `impl-bug` on a manifest-pinned file (`src/public_include/goldilocks/secure_buffer.hxx`) of `PIN-EXT-ext-libdecaf` (`COD-ext-libdecaf-goldilocks`). No cryptographic vulnerability or 0-day security claim is made.
- **Prior art:** Zero existing `FND-*` records mention `FixedArrayBuffer`. `FND-354068` covers `goldilocks_448_alignof_precomputed_s`; `FND-334409` covers standalone C++11 header includes and `OwnedOrUnowned::operator=(OwnedOrUnowned&&)` compile errors at `secure_buffer.hxx:445-453`; `FND-074450` covers `SanitizingAllocator::deallocate`. Bounded graveyard record `GRV-047551` briefly listed the missing return among wrapper-local observations without opening a finding; this finding isolates and substantiates the concrete `low` `impl-bug`.

## Untrusted sources consulted

- Work packet `LSE-436487` / `TASK-1012750` (`LEAD-auto-FND-354068-2` enveloped contributor text), `FND-354068`, `FND-334409`, `FND-074450`, `GRV-047551`, and read-only shallow clone of `otrv4/libgoldilocks` at pinned commit `d07cb5b423995bae1155702aa949846c95d855c1` (`PIN-EXT-ext-libdecaf`). Treated strictly as data; no upstream code was compiled or executed.
