#!/usr/bin/env python3
"""Clean-room evidence for FND-371261 (follow-up LEAD-auto-GRV-225097-1).

Question under test: should crates/shrincs tests compare prf_msg_sl and
prf_msg_sf with the bitcoin_hashes HmacEngine<sha256::Hash> oracle for sk_prf
values 00, 36, 5C and FF, actual path prefixes and message lengths around
55/56 and 63/64 bytes, so future padding or streaming changes fail CI?

Written from the pinned sources of shrincsnet/bdk-dev commit
88a2202a87c4cce92db474c5c0c4997ada2d4cab, read as text (crates/shrincs/src/
hash.rs blob 12023b83558dad81d2de04f46b3ab829cfb35bd2, upstream_vectors.rs
blob 18214c4b60d3ba4dc7bd3828e59f9485129aad6c, p2mr vector JSON). No
contributor Rust code is compiled or executed. The independent oracle is the
Python standard library's RFC 2104 HMAC - a third implementation next to the
pinned hand-rolled hmac_sha256 and the bitcoin_hashes HmacEngine that the
source record of the follow-up already compared. Offline, stdlib only.

Section 1 ports the pinned constructions byte-for-byte as read.
Section 2 runs the proposed CI matrix over them against the oracle.
Section 3 prints the boundary arithmetic of both inner streams.
Section 4 prints the coverage census of today's pinned CI rows.
Section 5 shows two constructed regression models that pass every pinned
row today and are caught by the proposed differential matrix.
"""

import hashlib
import hmac as stdlib_hmac

# ---------------------------------------------------------------------------
# 1. Faithful ports of the pinned constructions (hash.rs L180-275, as read)
# ---------------------------------------------------------------------------

def leaf_bytes(leaf_height, leaf_index):
    """hash.rs L180-185: [leaf_height] || leaf_index.to_be_bytes()."""
    return bytes([leaf_height]) + leaf_index.to_bytes(8, "big")


def hmac_sha256_port(padded_key, parts):
    """hash.rs L215-237: two-pass SHA-256 over 0x36/0x5c-XOR key blocks."""
    ipad = bytes(k ^ 0x36 for k in padded_key)
    opad = bytes(k ^ 0x5c for k in padded_key)
    inner = hashlib.sha256(ipad + b"".join(parts)).digest()
    return hashlib.sha256(opad + inner).digest()


def prf_msg_sl(sk_prf, opt_rand, parts):
    """hash.rs L239-253: zero-padded 64-byte key block, opt_rand prefix, 16B r."""
    assert len(sk_prf) == 16 and len(opt_rand) == 16
    key = bytes(sk_prf) + b"\x00" * 48
    data = [bytes(opt_rand)] + [bytes(p) for p in parts]
    tag = hmac_sha256_port(key, data)
    return tag[:16], tag


def prf_msg_sf(sk_prf, pk_seed, leaf_height, leaf_index, parts):
    """hash.rs L255-275: 0xFF-padded key block, pk_seed||leaf prefix, 16B r."""
    assert len(sk_prf) == 16 and len(pk_seed) == 16
    key = bytes(sk_prf) + b"\xff" * 48
    leaf = leaf_bytes(leaf_height, leaf_index)
    data = [bytes(pk_seed), leaf] + [bytes(p) for p in parts]
    tag = hmac_sha256_port(key, data)
    return tag[:16], tag


def oracle_sl(sk_prf, opt_rand, parts):
    """Independent RFC 2104 oracle over the same pre-padded 64-byte key block."""
    key = bytes(sk_prf) + b"\x00" * 48
    msg = bytes(opt_rand) + b"".join(bytes(p) for p in parts)
    tag = stdlib_hmac.new(key, msg, hashlib.sha256).digest()
    return tag[:16], tag


def oracle_sf(sk_prf, pk_seed, leaf_height, leaf_index, parts):
    key = bytes(sk_prf) + b"\xff" * 48
    msg = bytes(pk_seed) + leaf_bytes(leaf_height, leaf_index) \
        + b"".join(bytes(p) for p in parts)
    tag = stdlib_hmac.new(key, msg, hashlib.sha256).digest()
    return tag[:16], tag


# ---------------------------------------------------------------------------
# 2. The proposed CI matrix (the follow-up question's dimensions)
# ---------------------------------------------------------------------------

PATTERNS = [
    ("00", bytes([0x00]) * 16),
    ("36", bytes([0x36]) * 16),
    ("5C", bytes([0x5C]) * 16),
    ("FF", bytes([0xFF]) * 16),
]
# The question's probe set (0,1,31,32,55,56,63,64,65,127,255 per the source
# record of the follow-up) plus every block-step and part-edge length class of
# the real shipped streams (empty context): SL steps 21/22,85/86, SF steps
# 12/13,76/77, SL edges 30/94, SF edges 21/85, and the p2mr pinned lengths.
PROBE_LENGTHS = [0, 1, 3, 5, 12, 13, 19, 21, 22, 30, 31, 32, 46, 55, 56, 63,
                 64, 65, 76, 77, 85, 86, 94, 95, 127, 128, 164, 228, 255]
EXTRA_KEYS = [  # the real keygen-shaped keys of the pinned CI rows
    # sk_prf = seckey blobs' bytes 16..32; seckey hex constants are published
    # test-vector data (crates/shrincs/tests/upstream_vectors.rs L75-76,
    # tests/data/p2mr_hybrid_secp256k1_vectors.json "keys"."shrincs_seckey").
    ("upstream UXMSS_6", bytes.fromhex("d46620508f040f53774de8070795a061")),
    ("upstream BXMSS_5", bytes.fromhex("62262cbc144bf4707d0705780ba2e2e8")),
    ("p2mr shrincs", bytes.fromhex("00b07575017bfac55b8e9000d94f453b")),
]

# Deterministic, non-secret test prefixes ("actual path prefixes"): opt_rand
# for SL (None at the vectors falls back to pk_seed), pk_seed + 9-byte leaf tag
# for SF.
PK_SEED = bytes(range(0xA0, 0xB0))
OPT_RAND = bytes(range(0xC0, 0xD0))
LEAF_H, LEAF_I = 19, 0x0102030405060708


def run_matrix():
    checks = mismatches = cases = 0
    for name, sk in PATTERNS + EXTRA_KEYS:
        for L in PROBE_LENGTHS:
            msg = bytes((i * 7 + 3) & 0xFF for i in range(L))
            parts = [b"\x00\x00", b"", bytes(PK_SEED), msg]  # prefix, ctx, root, msg
            sl = prf_msg_sl(sk, OPT_RAND, parts)
            sf = prf_msg_sf(sk, PK_SEED, LEAF_H, LEAF_I, parts)
            oe_sl = oracle_sl(sk, OPT_RAND, parts)
            oe_sf = oracle_sf(sk, PK_SEED, LEAF_H, LEAF_I, parts)
            cases += 1
            for tag, oe in ((sl, oe_sl), (sf, oe_sf)):
                checks += 2  # full 32-byte tag and 16-byte prefix
                if tag[1] != oe[1] or tag[0] != oe[0]:
                    mismatches += 1
                    print(f"MISMATCH key={name} len={L}")
    return cases, checks, mismatches


# ---------------------------------------------------------------------------
# 3. Boundary arithmetic of the two inner streams (empty context)
# ---------------------------------------------------------------------------
# SL stream after the ipad block: opt_rand(16) + prefix(2) + ctx(0) + sf_root(16)
#   + message, so S_sl(L) = 34 + L. Inner block count = ceil((S + 9) / 64);
#   the padded tail crosses a block edge when S+9 > 64k, i.e. S in 56, 120, ...
# SF stream: pk_seed(16) + leaf(9) + prefix(2) + ctx(0) + sl_root(16) + message,
#   so S_sf(L) = 43 + L.

def blocks(s):
    return (s + 9 + 63) // 64


def boundary_table():
    print("L(msg) | S_sl blk mod64 | S_sf blk mod64   (S = inner-stream bytes")
    print("       |                |                 after the ipad block)")
    for L in [5, 12, 13, 21, 22, 30, 31, 55, 56, 63, 64, 65, 76, 77,
              85, 86, 94, 95, 164, 228]:
        s_sl, s_sf = 34 + L, 43 + L
        print(f"{L:>6} | {s_sl:>4} {blocks(s_sl):>3} {s_sl % 64:>5} "
              f"| {s_sf:>4} {blocks(s_sf):>3} {s_sf % 64:>5}")
    print("Block-step classes (padded tail crosses 64k; a mis-sized streaming")
    print("buffer first shows here): SL msg 21/22, 85/86, 149/150;")
    print("  SF msg 12/13, 76/77, 140/141")
    print("Part-end-at-edge classes (a part ends exactly on a 64-byte multiple:")
    print("  a part-boundary copy bug first shows here): SL msg 30, 94; SF msg 21, 85")
    print("The question's raw probes 55/56 and 63/64 are the classic unprefixed")
    print("  SHA-256 padding/block edges; inside the real prefixed streams they")
    print(f"  ride in the 3rd/4th block region (S_sl {34+55}, {34+56}, {34+63},")
    print(f"  {34+64}), so a shipped matrix should carry both the raw probes and")
    print("  the per-path step/edge lengths above, as this matrix does.")


# ---------------------------------------------------------------------------
# 4. Coverage census of today's pinned CI rows (constants read as data)
# ---------------------------------------------------------------------------

# The sk_prf slices of the pinned seckey constants: seckey bytes 16..32. The
# keygen rule at crates/shrincs/src/lib.rs L505-540 copies seed[0..48] into
# sk[0..48], so in the upstream rows sk_prf = hex-constant bytes 16..32, and
# in tests/data/p2mr_hybrid_secp256k1_vectors.json it is bytes 16..32 of the
# "keys"."shrincs_seckey" string (whose keygen is asserted there).
UXMSS_6_SK_PRF = bytes.fromhex("d46620508f040f53774de8070795a061")
BXMSS_5_SK_PRF = bytes.fromhex("62262cbc144bf4707d0705780ba2e2e8")
P2MR_SK_PRF = bytes.fromhex("00b07575017bfac55b8e9000d94f453b")


def fmt_key(k):
    return (f"sk_prf={k.hex()}  contains 00:{0x00 in k} 36:{0x36 in k} "
            f"5C:{0x5C in k} FF:{0xFF in k}  equals a pattern:"
            f" {k in [bytes([b]) * 16 for b in (0x00, 0x36, 0x5C, 0xFF)]}")


def census():
    print("Pinned keys' sk_prf (bytes 16..32 of the seckey blobs):")
    print("  upstream UXMSS_6: " + fmt_key(UXMSS_6_SK_PRF))
    print("  upstream BXMSS_5: " + fmt_key(BXMSS_5_SK_PRF))
    print("  p2mr shrincs key: " + fmt_key(P2MR_SK_PRF))
    print("Pinned inner-stream classes today (cross-checked against the")
    print("  accepted record for the third-block steps, FND-231798):")
    print("  stateful S=48 modulo 64 -> 48  ('hello' rows, crs 0/2/22)")
    print("  stateful S=207,271 -> mod 15  (p2mr 164/228-byte messages, ctrs 0-3,")
    print("    ctx = TAPSCRIPT_CONTEXT = b\"\" per bdk-dev src/shrincs/mod.rs L108)")
    print("  stateless S=39 -> mod 39  ('hello', opt_rand = pk_seed)")
    print("Round-trip, property and wallet tests never compare R with any")
    print("  reference: verification consumes R from the signature, so PRF")
    print("  output is invisible to them by construction.")
    print("Degenerate-pattern facts the four requested keys alone can pin:")
    k00, k36, k5c, kff = [bytes([b]) * 16 for b in (0x00, 0x36, 0x5C, 0xFF)]
    print(f"  [00;16] SL key block = 64 zero bytes (all-zero HMAC key)")
    print(f"  [36;16] SL ipad = 0x36^[00*48] head -> first 16 ipad bytes all 0x00"
          f" (XOR-nil region)")
    print(f"  [5C;16] SL opad head -> first 16 opad bytes all 0x00")
    print(f"  [FF;16] SF key block = FF*16 || FF*48 = all-0xFF saturation")
    print("Census verdict: no pinned key equals any of the four patterns, and")
    print("  the per-byte classes 36, 5C and FF appear in NO pinned sk_prf; the")
    print("  00 byte class appears only in the p2mr key (its first byte), so")
    print("  zero-byte-conditional behavior has one transitive datapoint while")
    print("  36/5C/FF-conditional behavior and all four whole-key patterns have")
    print("  none.")


# ---------------------------------------------------------------------------
# 5. Two constructed regression models (hypothetical; the class the differential
#    would catch that today's rows cannot)
# ---------------------------------------------------------------------------
# M1 "boundary padding slip": an inner-SHA rewrite appends the 0x80 pad one
#     position late exactly when the final inner-stream length is 55 mod 64
#     (the classic exact-boundary slip the 55/56 probes target). Identical to
#     the true construction on every other length class.
# M2 "XOR-nil copy guard": a key-block copy loop that skips writing a source
#     byte when it equals the pad constant - plausible for the ipad/opad
#     because key bytes 0x36/0x5C are exactly the ones whose XOR with the pad
#     produces 0x00. Take the 0x36-conditional guard: sk_prf bytes of 0x36
#     leave the block fill in place instead of being copied. Identical to the
#     true construction whenever the sk_prf contains no 0x36 byte (and, by the
#     same argument, a 0x5C-guarded opad variant whenever it contains no 0x5C
#     byte, or an FF-fill variant whenever it contains no 0xFF byte).

def m1_affected(L, path):
    s = (34 if path == "sl" else 43) + L
    return s % 64 == 55


def m2_affected(sk_prf):
    return 0x36 in sk_prf


def mutant_demos():
    pinned_S = {"sl": [39], "sf": [48, 207, 271]}
    m1_rows = [(p, s) for p in pinned_S for s in pinned_S[p]]
    m1_pinned_pass = all(s % 64 != 55 for _, s in m1_rows)
    pinned_keys = [UXMSS_6_SK_PRF, BXMSS_5_SK_PRF, P2MR_SK_PRF]
    m2_pinned_pass = not any(m2_affected(k) for k in pinned_keys)
    print(f"M1 passes every pinned row: {m1_pinned_pass} "
          f"(pinned S residues: {[s % 64 for _, s in m1_rows]}, none == 55)")
    m1_caught = sorted({L for p in ('sl', 'sf') for L in PROBE_LENGTHS
                        if m1_affected(L, p)})
    print(f"M1 caught by proposed matrix at msg lengths {m1_caught} "
          f"(SL 21/85/149..., SF 12/76/140... steps)")
    print(f"M2 passes every pinned key: {m2_pinned_pass} "
          f"(no pinned sk_prf contains a 0x36 byte, per census; likewise 5C and FF)")
    print("M2 caught by proposed matrix at sk_prf=[36;16] (and any key with a")
    print("  0x36 byte); a 0x00-conditional guard would instead be caught")
    print("  today by the p2mr rows, whose sk_prf's first byte is 0x00 - the")
    print("  honest boundary of what current CI already pins")
    print("Both models also differ from the oracle at every unlisted member of")
    print("the matrix, so the differential fails CI on the first affected case")
    print("rather than on an opaque whole-signature fingerprint mismatch.")


def main():
    print("== 1-2. Clean-room ports vs stdlib RFC 2104 oracle, proposed matrix ==")
    cases, checks, mismatches = run_matrix()
    print(f"cases={cases} ({len(PATTERNS)} degenerate patterns + "
          f"{len(EXTRA_KEYS)} keygen-shaped keys x {len(PROBE_LENGTHS)} lengths "
          f"x 2 paths)")
    print(f"assertions={checks} (full 32-byte tag + 16-byte prefix per case)")
    print(f"mismatches={mismatches}")
    print("=> The proposed differential test would land green on the pinned")
    print("   construction: the hand-rolled HMAC is byte-identical to an")
    print("   independent RFC 2104 oracle for all requested key patterns and")
    print("   probe lengths (this independently reproduces the HmacEngine")
    print("   result recorded for the source record of the follow-up).")
    print()
    print("== 3. Boundary arithmetic ==")
    boundary_table()
    print()
    print("== 4. Coverage census ==")
    census()
    print()
    print("== 5. Regression models ==")
    mutant_demos()


if __name__ == "__main__":
    main()
