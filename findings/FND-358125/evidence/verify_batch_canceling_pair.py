#!/usr/bin/env python3
"""Clean-room stdlib Python 3 verifier for BatchVerify canceling-pair coverage gap.

Independently implements secp521r1 Schnorr Verify and BatchVerify strictly from
bip-schnorr-secp521r1.md (commit 4e6529a7e412a38498730c7822c78ea8332fe367),
with ZERO imports of upstream code.

Demonstrates:
1. Using test-vectors.csv (optional CLI arg) or the embedded valid vectors #0 and #1:
   perturbing s_0' = (s_0 + 1) mod n and s_1' = (s_1 - 1) mod n yields two
   individually invalid signatures (D_1 = +G, D_2 = -G, D_1 + D_2 = O).
2. Spec BatchVerify with harness randomizer a_2 = SHA256(0x00000000) mod 2^128
   returns False (rejects the canceling pair).
3. Broken unrandomized BatchVerify hardcoding a_i = 1 returns True (falsely
   accepts the canceling pair), yet passes 100% of both Lean 4 and Rocq batch
   suites (1 all-valid batch of 67 signatures + all 24 single-invalid pairs).
"""
from __future__ import annotations

import csv
import hashlib
import pathlib
import sys

# NIST P-521 / secp521r1 curve parameters (FIPS 186-5 / bip-schnorr-secp521r1.md)
P = (1 << 521) - 1
A = P - 3
B = 0x0051953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00
N = 0x01FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
GX = 0x00C6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66
GY = 0x011839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650
G = (GX, GY)


def point_add(p1, p2):
    if p1 is None:
        return p2
    if p2 is None:
        return p1
    x1, y1 = p1
    x2, y2 = p2
    if x1 == x2:
        if (y1 + y2) % P == 0:
            return None
        lam = (3 * x1 * x1 + A) * pow(2 * y1, -1, P) % P
    else:
        lam = (y2 - y1) * pow(x2 - x1, -1, P) % P
    x3 = (lam * lam - x1 - x2) % P
    y3 = (lam * (x1 - x3) - y1) % P
    return (x3, y3)


def point_neg(pt):
    if pt is None:
        return None
    return (pt[0], (-pt[1]) % P)


def point_mul(pt, k: int):
    k %= N
    res = None
    cur = pt
    while k > 0:
        if k & 1:
            res = point_add(res, cur)
        cur = point_add(cur, cur)
        k >>= 1
    return res


def tagged_hash(tag: str, msg: bytes) -> bytes:
    th = hashlib.sha256(tag.encode("utf-8")).digest()
    return hashlib.sha256(th + th + msg).digest()


def point_from_bytes(b: bytes):
    if len(b) != 66:
        return None
    hdr = b[0]
    if hdr < 8 or hdr > 11:
        return None
    y_odd = (hdr >> 1) & 1
    x_hi = hdr & 1
    x = (x_hi << 520) | int.from_bytes(b[1:], "big")
    if x >= P:
        return None
    rhs = (pow(x, 3, P) + A * x + B) % P
    y = pow(rhs, (P + 1) // 4, P)
    if (y * y) % P != rhs:
        return None
    if (y & 1) != y_odd:
        y = P - y
    return (x, y)


def point_to_bytes(pt) -> bytes:
    x, y = pt
    hdr = 8 | ((y & 1) << 1) | (x >> 520)
    return bytes([hdr]) + (x & ((1 << 520) - 1)).to_bytes(65, "big")


def sig_from_bytes(sig: bytes):
    if len(sig) != 131:
        return None
    hdr = sig[0]
    if hdr < 24 or hdr > 31:
        return None
    r_hdr = 8 | (hdr & 3)
    R = point_from_bytes(bytes([r_hdr]) + sig[1:66])
    if R is None:
        return None
    s_hi = (hdr >> 2) & 1
    s = (s_hi << 520) | int.from_bytes(sig[66:131], "big")
    if s >= N:
        return None
    return (R, s)


def sig_to_bytes(R, s: int) -> bytes:
    rb = point_to_bytes(R)
    hdr = 24 | ((s >> 520) << 2) | (rb[0] & 3)
    return bytes([hdr]) + rb[1:] + (s & ((1 << 520) - 1)).to_bytes(65, "big")


def verify(pk: bytes, msg: bytes, sig: bytes) -> bool:
    P_pt = point_from_bytes(pk)
    rs = sig_from_bytes(sig)
    if P_pt is None or rs is None:
        return False
    R, s = rs
    e = int.from_bytes(
        tagged_hash("secp521r1-schnorr/challenge", point_to_bytes(R) + point_to_bytes(P_pt) + msg),
        "big",
    )
    return point_mul(G, s) == point_add(R, point_mul(P_pt, e))


def batch_verify(pks, msgs, sigs, a_rand) -> bool:
    if not (len(pks) == len(msgs) == len(sigs) and len(a_rand) + 1 == len(pks) and len(pks) >= 1):
        return False
    weights = [1] + list(a_rand)
    s_sum = 0
    T = None
    for i in range(len(pks)):
        P_i = point_from_bytes(pks[i])
        rs = sig_from_bytes(sigs[i])
        if P_i is None or rs is None:
            return False
        R_i, s_i = rs
        e_i = int.from_bytes(
            tagged_hash("secp521r1-schnorr/challenge", point_to_bytes(R_i) + point_to_bytes(P_i) + msgs[i]),
            "big",
        )
        s_sum = (s_sum + weights[i] * s_i) % N
        T = point_add(T, point_mul(R_i, weights[i]))
        T = point_add(T, point_mul(P_i, (weights[i] * e_i) % N))
    return point_mul(G, s_sum) == T


def broken_unrandomized_batch_verify(pks, msgs, sigs, a_rand) -> bool:
    return batch_verify(pks, msgs, sigs, [1] * len(a_rand))


def harness_randomizers(count: int) -> list[int]:
    return [int.from_bytes(hashlib.sha256(i.to_bytes(4, "big")).digest(), "big") % (1 << 128) for i in range(count)]


# Embedded valid test vectors #0 and #1 from bip-schnorr-secp521r1/test-vectors.csv
VEC0_PK = bytes.fromhex("080822C40FB6301F7262A8348396B010E25BD4E29D8A9B003E0A8B8A3B05F826298F5BFEA5B8579F49F08B598C1BC8D79E1AB56289B5A6F4040586F9EA54AA78CE68")
VEC0_MSG = bytes.fromhex("0000000000000000000000000000000000000000000000000000000000000000")
VEC0_SIG = bytes.fromhex("1FBFCBAB3BDBF214B230871BADD4B26DC8104724668343E03A52C064F60488ACA40C9E37C7567CDC75D67FA19BDD4A80F2C521903FB9DA9549EA0B05DA99BC7CBB80A7B681FEE4A6D8C2729BF8B615E20CA5EBAD0F16F6515C2A307D2B5771399A7B036A98E9FE8A7B97FDB2B291DE1EF9A2209C2109DC746358EBAD245E1B93A50887")

VEC1_PK = bytes.fromhex("0BA73D352443DE29195DD91D6A64B5959479B52A6E5B123D9AB9E5AD7A112D7A8DD1AD3F164A3A4832051DA6BD16B59FE21BAEB490862C32EA05A5919D2EDE37AD7D")
VEC1_MSG = bytes.fromhex("0000000000000000000000000000000000000000000000000000000000000000")
VEC1_SIG = bytes.fromhex("1AD3D16923E7CF845A36F7C708DAE0A108A2C7FE64DF149A36F220DCF52C17081A91A58C90558EE79470E23705C1F3625D34C6BAC01787FE697D68DE0EE44C4A11119964F2618053A83B79446EA84C7C5726F0C33B8D0E7F34801042DA5F2A928ACDC37E1E7626CB0BB9831C30AB43D82C715F34D87773F92D59E7022F920E6F021C63")


def main() -> int:
    # 1. Standalone canceling-pair witness (s_0' = (s_0 + 1) mod n, s_1' = (s_1 - 1) mod n)
    assert verify(VEC0_PK, VEC0_MSG, VEC0_SIG) is True
    assert verify(VEC1_PK, VEC1_MSG, VEC1_SIG) is True
    R0, s0 = sig_from_bytes(VEC0_SIG)
    R1, s1 = sig_from_bytes(VEC1_SIG)
    sig0_bad = sig_to_bytes(R0, (s0 + 1) % N)
    sig1_bad = sig_to_bytes(R1, (s1 - 1) % N)

    # Confirm D_1 = +G, D_2 = -G, D_1 + D_2 = O
    P0, P1 = point_from_bytes(VEC0_PK), point_from_bytes(VEC1_PK)
    e0 = int.from_bytes(tagged_hash("secp521r1-schnorr/challenge", point_to_bytes(R0) + point_to_bytes(P0) + VEC0_MSG), "big")
    e1 = int.from_bytes(tagged_hash("secp521r1-schnorr/challenge", point_to_bytes(R1) + point_to_bytes(P1) + VEC1_MSG), "big")
    D1 = point_add(point_mul(G, (s0 + 1) % N), point_neg(point_add(R0, point_mul(P0, e0))))
    D2 = point_add(point_mul(G, (s1 - 1) % N), point_neg(point_add(R1, point_mul(P1, e1))))
    assert D1 == G, "Expected D_1 == +G"
    assert D2 == point_neg(G), "Expected D_2 == -G"
    assert point_add(D1, D2) is None, "Expected D_1 + D_2 == O"

    assert verify(VEC0_PK, VEC0_MSG, sig0_bad) is False
    assert verify(VEC1_PK, VEC1_MSG, sig1_bad) is False

    a2_list = harness_randomizers(1)
    assert batch_verify([VEC0_PK, VEC1_PK], [VEC0_MSG, VEC1_MSG], [sig0_bad, sig1_bad], a2_list) is False
    assert broken_unrandomized_batch_verify([VEC0_PK, VEC1_PK], [VEC0_MSG, VEC1_MSG], [sig0_bad, sig1_bad], a2_list) is True
    print(f"PASS_WITNESS: Verify(sig0_bad)=False Verify(sig1_bad)=False D1=+G D2=-G D1+D2=O BatchVerify(a2={a2_list[0]})=False UnrandomizedBatchVerify(a2=1)=True")

    # 2. Optional full test-vectors.csv suite check (all-valid 67 + 24 single-invalid pairs)
    if len(sys.argv) >= 2:
        csv_path = pathlib.Path(sys.argv[1])
        valid, invalid = [], []
        with csv_path.open(newline="", encoding="utf-8") as f:
            for row in list(csv.reader(f))[1:]:
                idx, _sk, pk, _cxof, _aux, msg, sig, res, _comment = row
                if not pk:
                    continue
                tup = (bytes.fromhex(pk), bytes.fromhex(msg), bytes.fromhex(sig))
                if res == "TRUE":
                    valid.append(tup)
                else:
                    invalid.append((int(idx),) + tup)
        assert broken_unrandomized_batch_verify(
            [v[0] for v in valid], [v[1] for v in valid], [v[2] for v in valid], harness_randomizers(len(valid) - 1)
        ) is True
        pk0, m0, s0_b = valid[0]
        for idx, pk, m, sig in invalid:
            assert broken_unrandomized_batch_verify([pk0, pk], [m0, m], [s0_b, sig], a2_list) is False
        print(f"PASS_SUITE: unrandomized BatchVerify (a_i=1) passes 100% of Lean/Rocq batch tests (1 all-valid of {len(valid)} + {len(invalid)}/24 invalid pairs rejected)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
