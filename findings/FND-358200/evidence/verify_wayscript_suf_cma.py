#!/usr/bin/env python3
"""
Reproducible verification script for FND-358200 (TASK-167473):
1. Verifies verbatim cross-BIP text between bip-wayscript.md (commit 411ae09456b2)
   and its normatively cited bip-0363.md (commit 19e39029f73f, linked at L657).
2. Illustrates the sequential-combiner asymmetry (bip-wayscript.md L184-192):
   because m_n = hash_TapCombine(m_{n-1} || sig_{n-1}) never binds sig_n back into
   earlier ECC components (0x41, 0x42, 0x43), if SHRINCS alone fails (e.g. via
   prohibited state-counter reuse, demonstrating the failure mode rather than an
   honest single-use break), a third party with zero secret keys can keep the
   unbroken ECC signature(s) unchanged and replace sig_n on identical m_n to
   produce two distinct valid hybrid witnesses with different wtxids.

Usage:
  python3 verify_wayscript_suf_cma.py \
    --wayscript /path/to/bip-wayscript.md \
    --bip363-dir /path/to/ext-bip363
"""
from __future__ import annotations

import argparse
import hashlib
import math
import pathlib
import sys
import time

SECP256K1_P = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFFFFFC2F
SECP256K1_N = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
SECP256K1_G = (
    0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798,
    0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8,
)


def tagged_hash(tag: str, msg: bytes) -> bytes:
    th = hashlib.sha256(tag.encode("utf-8")).digest()
    return hashlib.sha256(th + th + msg).digest()


def pt_add(p1, p2):
    if p1 is None:
        return p2
    if p2 is None:
        return p1
    x1, y1 = p1
    x2, y2 = p2
    if x1 == x2 and y1 != y2:
        return None
    if x1 == x2:
        lam = (3 * x1 * x1 * pow(2 * y1, SECP256K1_P - 2, SECP256K1_P)) % SECP256K1_P
    else:
        lam = ((y2 - y1) * pow(x2 - x1, SECP256K1_P - 2, SECP256K1_P)) % SECP256K1_P
    x3 = (lam * lam - x1 - x2) % SECP256K1_P
    y3 = (lam * (x1 - x3) - y1) % SECP256K1_P
    return (x3, y3)


def pt_mul(p, k: int):
    r = None
    cur = p
    while k:
        if k & 1:
            r = pt_add(r, cur)
        cur = pt_add(cur, cur)
        k >>= 1
    return r


def lift_x(x: int):
    if x >= SECP256K1_P:
        return None
    y_sq = (pow(x, 3, SECP256K1_P) + 7) % SECP256K1_P
    y = pow(y_sq, (SECP256K1_P + 1) // 4, SECP256K1_P)
    if (y * y) % SECP256K1_P != y_sq:
        return None
    return (x, y if y % 2 == 0 else SECP256K1_P - y)


def bip340_pubkey(seckey_int: int) -> bytes:
    return pt_mul(SECP256K1_G, seckey_int)[0].to_bytes(32, "big")


def bip340_sign(msg: bytes, seckey_int: int, aux_rand: bytes) -> bytes:
    P = pt_mul(SECP256K1_G, seckey_int)
    d = seckey_int if P[1] % 2 == 0 else SECP256K1_N - seckey_int
    pk = P[0].to_bytes(32, "big")
    t = bytes(a ^ b for a, b in zip(d.to_bytes(32, "big"), tagged_hash("BIP0340/aux", aux_rand)))
    k0 = int.from_bytes(tagged_hash("BIP0340/nonce", t + pk + msg), "big") % SECP256K1_N
    assert k0 != 0
    R = pt_mul(SECP256K1_G, k0)
    k = k0 if R[1] % 2 == 0 else SECP256K1_N - k0
    rx = R[0].to_bytes(32, "big")
    e = int.from_bytes(tagged_hash("BIP0340/challenge", rx + pk + msg), "big") % SECP256K1_N
    s = (k + e * d) % SECP256K1_N
    return rx + s.to_bytes(32, "big")


def bip340_verify(pk: bytes, msg: bytes, sig: bytes) -> bool:
    if len(pk) != 32 or len(sig) != 64:
        return False
    P = lift_x(int.from_bytes(pk, "big"))
    r = int.from_bytes(sig[:32], "big")
    s = int.from_bytes(sig[32:], "big")
    if P is None or r >= SECP256K1_P or s >= SECP256K1_N:
        return False
    e = int.from_bytes(tagged_hash("BIP0340/challenge", sig[:32] + pk + msg), "big") % SECP256K1_N
    R = pt_add(pt_mul(SECP256K1_G, s), pt_mul((P[0], SECP256K1_P - P[1]), e))
    return R is not None and R[1] % 2 == 0 and R[0] == r


def exact_wots_c_forge_prob(min_idx: list[int], target: int = 240) -> float:
    dp = {0: 1}
    for m in min_idx:
        ndp: dict[int, int] = {}
        for s, c in dp.items():
            for v in range(m, 16):
                ns = s + v
                if ns <= target:
                    ndp[ns] = ndp.get(ns, 0) + c
        dp = ndp
    return dp.get(target, 0) / (16 ** len(min_idx))


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--wayscript", required=True, help="Path to pinned bip-wayscript.md")
    ap.add_argument("--bip363-dir", required=True, help="Path to pinned SHRINCS/bips checkout (commit 19e39029)")
    args = ap.parse_args()

    ws_path = pathlib.Path(args.wayscript)
    b363_dir = pathlib.Path(args.bip363_dir)
    sys.path.insert(0, str(b363_dir / "bip-0363" / "impl"))
    import shrincs  # noqa: E402

    ws_text = " ".join(ws_path.read_text(encoding="utf-8").split())
    b363_text = " ".join((b363_dir / "bip-0363.md").read_text(encoding="utf-8").split())

    assert "Third parties cannot change a valid signature, including a hybrid one, into another valid one, which would change the wtxid." in ws_text
    assert "so a hybrid signature is strongly unforgeable (SUF-CMA) if its last component is" in ws_text
    assert "19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md" in ws_text
    assert "This specification claims no other security property for SHRINCS signatures, such as strong unforgeability (SUF-CMA)" in b363_text
    assert "Signers and verifiers of SHRINCS **must not depend on unproven security properties.**" in b363_text
    print("[1] Cross-BIP normative discrepancy verified verbatim at pinned commits.")

    def wayscript_verify_0x41(pubkey: bytes, m1: bytes, sig_with_ht: bytes) -> bool:
        if len(pubkey) != 1 + 32 + 48 or pubkey[0] != 0x41 or len(sig_with_ht) < 65:
            return False
        if sig_with_ht[-1] not in (0x01, 0x02, 0x03, 0x81, 0x82, 0x83):
            return False
        sig_body = sig_with_ht[:-1]
        pk1, pk2 = pubkey[1:33], pubkey[33:81]
        sig1, sig2 = sig_body[:64], sig_body[64:]
        m2 = tagged_hash("TapCombine", m1 + sig1)
        return bip340_verify(pk1, m1, sig1) and shrincs.shrincs_verify(m2, sig2, b"bitcoin0", pk2)

    seckey_ec = 0x123456789ABCDEF0123456789ABCDEF0123456789ABCDEF0123456789ABCDEF
    pk_ec = bip340_pubkey(seckey_ec)
    sk_seed, sk_prf, pk_seed = bytes(range(16)), bytes(range(16, 32)), bytes(range(32, 48))
    sl_root = bytes([0x42] * 16)
    sf_struct = bytes([shrincs.FXMSS_SHAPE_UNBALANCED, 1])
    sf_root = shrincs.fxmss_node(sk_seed, 0, shrincs.FXMSS_HEIGHT, pk_seed, shrincs.FXMSS_SHAPE_UNBALANCED, 1)
    sk_sh = sk_seed + sk_prf + pk_seed + sl_root + sf_struct + sf_root
    pk_sh = pk_seed + sl_root + sf_root
    hybrid_pk = bytes([0x41]) + pk_ec + pk_sh
    ctx = b"bitcoin0"
    m1 = tagged_hash("TapSighash", b"\x01\x01" + hybrid_pk + b"\xff\xff\xff\xff")

    min_idx = [15] * 32
    best_val: list[bytes | None] = [None] * 32
    observed = []
    for j in range(4):
        aux = hashlib.sha256(f"aux_rand_{j}".encode()).digest()
        sig1 = bip340_sign(m1, seckey_ec, aux)
        m2 = tagged_hash("TapCombine", m1 + sig1)
        sig2 = shrincs.shrincs_sign(m2, ctx, sk_sh, 0, None)
        full_sig = sig1 + sig2 + b"\x01"
        assert wayscript_verify_0x41(hybrid_pk, m1, full_sig)
        observed.append((sig1, m2, sig2, full_sig))

        ind = sig2[0]
        lh = ind
        ld = shrincs.FXMSS_HEIGHT - lh
        idx_sz = shrincs.ceildiv(min(ld, shrincs.FXMSS_INDEX_BITS), 8)
        li = shrincs.from_bytes(sig2[17 : 17 + idx_sz])
        R, fx = sig2[1:17], sig2[17 + idx_sz :]
        ctr = shrincs.from_bytes(fx[0:2])
        chains = [fx[2 + 16 * i : 2 + 16 * (i + 1)] for i in range(32)]
        bm = bytes([0, len(ctx)]) + ctx + sl_root + m2
        md = shrincs.H_msg_sf(R, pk_seed, sf_root, lh, li, bm)
        idxs = shrincs.wots_c_map_digest(pk_seed, md, lh, li, ctr)
        assert idxs is not None
        for i in range(32):
            if idxs[i] < min_idx[i]:
                min_idx[i], best_val[i] = idxs[i], chains[i]
        p = exact_wots_c_forge_prob(min_idx)
        print(f"    k={j + 1} reuse(s) on q=0 -> sum(min_idx)={sum(min_idx):3d}/240, exact cost = 2^{-math.log2(p):.2f} SHA-256 calls")

    sig1_orig, m2_orig, sig2_orig, full_sig_orig = observed[0]
    ind = sig2_orig[0]
    lh = ind
    ld = shrincs.FXMSS_HEIGHT - lh
    idx_sz = shrincs.ceildiv(min(ld, shrincs.FXMSS_INDEX_BITS), 8)
    li = shrincs.from_bytes(sig2_orig[17 : 17 + idx_sz])
    auth_orig = sig2_orig[17 + idx_sz + 2 + 32 * 16 :]
    adrs10 = shrincs.WotsCGrind(lh, li).serialize()[:10]
    base_hasher = hashlib.sha256(pk_seed + bytes(48) + adrs10)
    bm_orig = bytes([0, len(ctx)]) + ctx + sl_root + m2_orig
    min_pairs = [(min_idx[2 * i], min_idx[2 * i + 1]) for i in range(16)]

    t0 = time.time()
    alt_sig2 = None
    for r_int in range(1, 200):
        R_try = r_int.to_bytes(16, "big")
        md = shrincs.H_msg_sf(R_try, pk_seed, sf_root, lh, li, bm_orig)
        h_md = base_hasher.copy()
        h_md.update(md + bytes(8))
        for ctr_try in range(65536):
            h = h_md.copy()
            h.update(ctr_try.to_bytes(2, "big"))
            d = h.digest()
            ok_all = True
            s = 0
            for i in range(16):
                b = d[i]
                hi, lo = b >> 4, b & 15
                mhi, mlo = min_pairs[i]
                if hi < mhi or lo < mlo:
                    ok_all = False
                    break
                s += hi + lo
            if ok_all and s == 240:
                idxs_f = [n for i in range(16) for n in (d[i] >> 4, d[i] & 15)]
                alt_chains = b"".join(
                    shrincs.wots_c_chain_iter(best_val[i], min_idx[i], idxs_f[i], pk_seed, lh, li, i)
                    for i in range(32)
                )
                candidate = bytes([ind]) + R_try + sig2_orig[17 : 17 + idx_sz] + shrincs.to_bytes(ctr_try, 2) + alt_chains + auth_orig
                if candidate != sig2_orig:
                    alt_sig2 = candidate
                    break
        if alt_sig2 is not None:
            break

    assert alt_sig2 is not None
    full_sig_alt = sig1_orig + alt_sig2 + b"\x01"
    assert full_sig_alt != full_sig_orig
    assert wayscript_verify_0x41(hybrid_pk, m1, full_sig_orig)
    assert wayscript_verify_0x41(hybrid_pk, m1, full_sig_alt)

    wtxid_orig = hashlib.sha256(hashlib.sha256(b"tx_body" + full_sig_orig).digest()).hexdigest()
    wtxid_alt = hashlib.sha256(hashlib.sha256(b"tx_body" + full_sig_alt).digest()).hexdigest()
    assert wtxid_orig != wtxid_alt
    print(f"[2] Illustrative SHRINCS-only failure demonstration (0x41, 0 secret keys) succeeded in {time.time() - t0:.2f}s:")
    print(f"    orig wtxid = {wtxid_orig}")
    print(f"    alt  wtxid = {wtxid_alt}")
    print("    both pass Wayscript 0x41 verification (BIP340 + BIP363 bitcoin0): True")


if __name__ == "__main__":
    main()
