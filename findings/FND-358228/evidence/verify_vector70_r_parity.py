#!/usr/bin/env python3
"""Standalone witness for FND-358228 (bip-schnorr-secp521r1 Vector #70).

Demonstrates that:
1. In bip-schnorr-secp521r1/test-vectors.py (L213) and test-vectors.csv (L72,
   index 70, "negated R (bit 1 of sig[0] is flipped)"), flipping bit 1 of sig[0]
   post-signing changes the challenge hash e' != e, so s*G - e'*P disagrees with
   R even on its X coordinate.
2. Consequently, a verifier that decodes P and (R, s) with point_from_bytes /
   sig_from_bytes, computes R' = s*G - e*P, and checks only x(R') == x(R)
   (omitting y(R') == y(R)) still rejects Vector #70 and passes all 91
   signature-verification rows (indices 0..90; 67 TRUE, 24 FALSE) of the 103
   data rows in test-vectors.csv (rows 91..102 are secret-key-only negative rows
   with empty pubkey/signature columns).
3. Yet the same x-only-R verifier accepts the deterministic challenge-consistent
   invalid signature (R_neg, s) constructed via insecure_schnorr_sign_fixed_nonce
   with d = 1, k = 1, m = 0x00^32, and R_bytes = point_to_bytes(-G), which the
   specified Verify rejects because s*G - e*P = +G != -G.

Usage:
  python3 verify_vector70_r_parity.py
  python3 verify_vector70_r_parity.py --csv /path/to/bip-schnorr-secp521r1/test-vectors.csv
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import sys
from typing import Optional, Tuple

Point = Tuple[int, int]

# secp521r1 domain parameters (bip-schnorr-secp521r1.md, Notation)
P_FIELD = (1 << 521) - 1
N_ORDER = 0x01FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
B_COEFF = 0x0051953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00
G: Point = (
    0x00C6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66,
    0x011839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650,
)

# Verbatim Vector #70 from pinned test-vectors.csv line 72 (commit 4e6529a7e412a38498730c7822c78ea8332fe367)
VEC70_PK = bytes.fromhex(
    "0A65E4CB08EC21839D486E92A685D82BE47E86E260DE91EE7EA4359271775C2C3933156060EE1A699101B5B7F31A96E845BF6E05E7C220CADA7095DA2CC74EF615E1"
)
VEC70_MSG = bytes.fromhex(
    "260188D185A1C1EA34A3C150F1B425039C9C6BB2BBD4741D3B3DCFB88552886C"
)
VEC70_SIG = bytes.fromhex(
    "180FBE7BE0EC323766D7DE45C27F2DA738D110D4CDF14F75D690519125E94BA3F113295F1CA28978D501CEE42D0C9A6E1BEFF70494A8FFD9378007BD6E379D4E4B450C82C5E0A1C268EB15B0AB2FE191FC47DA58BC53AEA528D22820D2AF927811B437F34102D44C972B99DE98F9D18BE69705FCB9593FB45149C397C28921EE032200"
)


def int_from_bytes(b: bytes) -> int:
    return int.from_bytes(b, "big")


def int_to_bytes(x: int, length: int) -> bytes:
    return x.to_bytes(length, "big")


def tagged_hash(tag: str, msg: bytes) -> bytes:
    th = hashlib.sha256(tag.encode("utf-8")).digest()
    return hashlib.sha256(th + th + msg).digest()


def point_negate(pt: Optional[Point]) -> Optional[Point]:
    if pt is None:
        return None
    return (pt[0], (P_FIELD - pt[1]) % P_FIELD)


def point_add(p1: Optional[Point], p2: Optional[Point]) -> Optional[Point]:
    if p1 is None:
        return p2
    if p2 is None:
        return p1
    x1, y1 = p1
    x2, y2 = p2
    if x1 == x2 and y1 != y2:
        return None
    if x1 == x2:
        lam = (3 * x1 * x1 - 3) * pow(2 * y1, -1, P_FIELD) % P_FIELD
    else:
        lam = (y2 - y1) * pow(x2 - x1, -1, P_FIELD) % P_FIELD
    x3 = (lam * lam - x1 - x2) % P_FIELD
    y3 = (lam * (x1 - x3) - y1) % P_FIELD
    return (x3, y3)


def point_mul(pt: Optional[Point], k: int) -> Optional[Point]:
    res: Optional[Point] = None
    addend = pt
    kk = k
    while kk > 0:
        if kk & 1:
            res = point_add(res, addend)
        addend = point_add(addend, addend)
        kk >>= 1
    return res


def point_to_bytes(pt: Point) -> bytes:
    px, py = pt
    hdr = 8 | ((py & 1) << 1) | ((px >> 520) & 1)
    return bytes([hdr]) + int_to_bytes(px & ((1 << 520) - 1), 65)


def point_from_bytes(b: bytes) -> Optional[Point]:
    if len(b) != 66:
        return None
    hdr = b[0]
    if hdr < 8 or hdr > 11:
        return None
    px = ((hdr & 1) << 520) | int_from_bytes(b[1:])
    if px >= P_FIELD:
        return None
    rhs = (pow(px, 3, P_FIELD) - 3 * px + B_COEFF) % P_FIELD
    py = pow(rhs, (P_FIELD + 1) >> 2, P_FIELD)
    if (py * py) % P_FIELD != rhs:
        return None
    want_odd = (hdr >> 1) & 1
    if (py & 1) != want_odd:
        py = P_FIELD - py
    return (px, py)


def sig_to_bytes(r_pt: Point, s: int) -> bytes:
    rb = point_to_bytes(r_pt)
    hdr = rb[0] | 16 | (((s >> 520) & 1) << 2)
    return bytes([hdr]) + rb[1:] + int_to_bytes(s & ((1 << 520) - 1), 65)


def sig_from_bytes(b: bytes) -> Optional[Tuple[Point, int]]:
    if len(b) != 131:
        return None
    hdr = b[0]
    if hdr < 24 or hdr > 31:
        return None
    r_pt = point_from_bytes(bytes([hdr & 11]) + b[1:66])
    if r_pt is None:
        return None
    s = (((hdr >> 2) & 1) << 520) | int_from_bytes(b[66:])
    if s >= N_ORDER:
        return None
    return (r_pt, s)


def compute_r_prime(msg: bytes, pubkey: bytes, sig: bytes) -> Optional[Tuple[Point, Optional[Point]]]:
    p_pt = point_from_bytes(pubkey)
    if p_pt is None:
        return None
    rs = sig_from_bytes(sig)
    if rs is None:
        return None
    r_pt, s = rs
    e = int_from_bytes(
        tagged_hash("secp521r1-schnorr/challenge", point_to_bytes(r_pt) + point_to_bytes(p_pt) + msg)
    )
    e_p = point_mul(p_pt, e)
    r_prime = point_add(point_mul(G, s), point_negate(e_p))
    return (r_pt, r_prime)


def spec_verify(msg: bytes, pubkey: bytes, sig: bytes) -> bool:
    res = compute_r_prime(msg, pubkey, sig)
    if res is None:
        return False
    r_pt, r_prime = res
    return r_prime is not None and r_prime == r_pt


def buggy_xonly_r_verify(msg: bytes, pubkey: bytes, sig: bytes) -> bool:
    """BIP340-style verifier: checks x(s*G - e*P) == x(R) and omits y(R') == y(R)."""
    res = compute_r_prime(msg, pubkey, sig)
    if res is None:
        return False
    r_pt, r_prime = res
    return r_prime is not None and r_prime[0] == r_pt[0]


def main() -> int:
    ap = argparse.ArgumentParser(description="Verify FND-358228 Vector #70 R y-parity coverage gap")
    ap.add_argument("--csv", type=str, default="", help="Optional path to bip-schnorr-secp521r1/test-vectors.csv")
    args = ap.parse_args()

    # 1. Check pinned Vector #70 directly: X coordinates already disagree because e' changed
    v70_res = compute_r_prime(VEC70_MSG, VEC70_PK, VEC70_SIG)
    assert v70_res is not None
    r70, r70_prime = v70_res
    assert r70_prime is not None
    assert r70_prime[0] != r70[0], "Expected Vector #70 X mismatch due to post-signing challenge shift"
    assert spec_verify(VEC70_MSG, VEC70_PK, VEC70_SIG) is False
    assert buggy_xonly_r_verify(VEC70_MSG, VEC70_PK, VEC70_SIG) is False
    print("[PASS] Vector #70 (L72): x(s*G - e'*P) != x(R), so buggy_xonly_r_verify returns False without checking y(R)")

    # 2. Construct deterministic challenge-consistent active negated-R witness (d=1, k=1, m=0^32, R=-G)
    d = 1
    k = 1
    p_pt = point_mul(G, d)
    assert p_pt is not None
    pk = point_to_bytes(p_pt)
    r_pos = point_mul(G, k)
    assert r_pos is not None
    r_neg = point_negate(r_pos)
    assert r_neg is not None
    r_neg_bytes = point_to_bytes(r_neg)
    msg = b"\x00" * 32
    e = int_from_bytes(tagged_hash("secp521r1-schnorr/challenge", r_neg_bytes + pk + msg))
    s = (k + e * d) % N_ORDER
    sig_neg_r = sig_to_bytes(r_neg, s)

    w_res = compute_r_prime(msg, pk, sig_neg_r)
    assert w_res is not None
    r_w, r_w_prime = w_res
    assert r_w_prime == r_pos
    assert r_w_prime[0] == r_w[0]
    assert r_w_prime[1] == (P_FIELD - r_w[1]) % P_FIELD and r_w_prime[1] != r_w[1]
    assert spec_verify(msg, pk, sig_neg_r) is False
    assert buggy_xonly_r_verify(msg, pk, sig_neg_r) is True
    print("[PASS] Active (-G, s) witness: spec_verify=False, buggy_xonly_r_verify=True (x matches, y negated)")
    print(f"  pk_hex      = {pk.hex().upper()}")
    print(f"  msg_hex     = {msg.hex().upper()}")
    print(f"  sig_neg_hex = {sig_neg_r.hex().upper()}")

    # 3. Optional full CSV sweep across all 103 data rows (91 verification rows + 12 secret-key-only rows)
    if args.csv:
        with open(args.csv, newline="", encoding="utf-8") as fh:
            data_rows = list(csv.reader(fh))[1:]
        assert len(data_rows) == 103, f"Expected 103 data rows, got {len(data_rows)}"
        checked = 0
        true_cnt = 0
        false_cnt = 0
        sk_only = 0
        caught = []
        for row in data_rows:
            idx, _sk, row_pk, _cxof, _aux, row_msg, row_sig, row_res, _comment = row
            if row_pk == "" or row_sig == "" or row_res == "":
                sk_only += 1
                continue
            expected = row_res == "TRUE"
            if expected:
                true_cnt += 1
            else:
                false_cnt += 1
            m_b = bytes.fromhex(row_msg)
            pk_b = bytes.fromhex(row_pk)
            sig_b = bytes.fromhex(row_sig)
            res_pair = compute_r_prime(m_b, pk_b, sig_b)
            spec_ok = res_pair is not None and res_pair[1] is not None and res_pair[1] == res_pair[0]
            buggy_ok = res_pair is not None and res_pair[1] is not None and res_pair[1][0] == res_pair[0][0]
            assert spec_ok == expected, f"spec_verify mismatch at row {idx}"
            if buggy_ok != expected:
                caught.append(int(idx))
            checked += 1
        assert checked == 91 and true_cnt == 67 and false_cnt == 24 and sk_only == 12
        assert caught == [], f"Unexpectedly caught at rows: {caught}"
        print(f"[PASS] Full CSV sweep: buggy_xonly_r_verify matches all {checked}/91 verification rows (67 TRUE, 24 FALSE; {sk_only} sk-only rows; 103 data rows total; 0 caught)")

    return 0


if __name__ == "__main__":
    sys.exit(main())
