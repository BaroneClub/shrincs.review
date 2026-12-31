#!/usr/bin/env python3
"""Check secp521r1 Schnorr test-vectors.csv for special R/P/G coincidences.

Usage: python3 check_vector_special_points.py [--csv PATH]
Reads the pinned CSV as data only; implements affine secp521r1 arithmetic in
plain Python; does not import or run any pinned repository code.
"""
import argparse, csv, hashlib
p = 2**521 - 1
n = 0x1FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
B = 0x51953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00
G = (0xC6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66,
     0x11839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650)
def add(P, Q):
    if P is None: return Q
    if Q is None: return P
    if P[0] == Q[0] and P[1] != Q[1]: return None
    if P == Q:
        if P[1] == 0: return None
        lam = (3*P[0]*P[0] - 3) * pow(2*P[1], -1, p) % p
    else:
        lam = (Q[1]-P[1]) * pow(Q[0]-P[0], -1, p) % p
    x = (lam*lam - P[0] - Q[0]) % p
    return (x, (lam*(P[0]-x) - P[1]) % p)
def mul(P, k):
    R = None
    while k:
        if k & 1: R = add(R, P)
        P = add(P, P); k >>= 1
    return R
def neg(P): return None if P is None else (P[0], (-P[1]) % p)
def point_from_bytes(bb):
    if len(bb) != 66: return None
    h = bb[0]
    if h < 8 or h > 11: return None
    u = (1 << 520) * (h & 1) + int.from_bytes(bb[1:66], 'big')
    if u >= p: return None
    c = (pow(u, 3, p) - 3*u + B) % p
    y = pow(c, (p+1)//4, p)
    if y*y % p != c: return None
    return (u, y if y % 2 == (h >> 1) & 1 else p-y)
def scalar_from_bytes(bb):
    if len(bb) != 66: return None
    h = bb[0]
    if h not in (16, 20): return None
    s = (1 << 520) * ((h >> 2) & 1) + int.from_bytes(bb[1:66], 'big')
    return s if s < n else None
def sig_from_bytes(bb):
    if len(bb) != 131: return None
    h = bb[0]
    if h < 24 or h > 31: return None
    R = point_from_bytes(bytes([h & 11]) + bb[1:66])
    s = scalar_from_bytes(bytes([h & 20]) + bb[66:131])
    if R is None or s is None: return None
    return R, s
def point_to_bytes(P):
    return bytes([8 + 2*(P[1] % 2) + (P[0] >> 520)]) + (P[0] % (1 << 520)).to_bytes(65, 'big')
def tagged(tag, msg):
    th = hashlib.sha256(tag.encode()).digest()
    return hashlib.sha256(th + th + msg).digest()
def verify(pub_hex, msg_hex, sig_hex):
    P = point_from_bytes(bytes.fromhex(pub_hex)) if pub_hex else None
    if P is None: return False
    rs = sig_from_bytes(bytes.fromhex(sig_hex)) if sig_hex else None
    if rs is None: return False
    R, s = rs
    msg = bytes.fromhex(msg_hex)
    e = int.from_bytes(tagged('secp521r1-schnorr/challenge', point_to_bytes(R) + point_to_bytes(P) + msg), 'big')
    return mul(G, s) == add(R, mul(P, e))
ap = argparse.ArgumentParser()
ap.add_argument('--csv', default='/Users/seth/repos/personal/shrincs-review/lanes/pins/PIN-EXT-ext-waystone-pr3-secp521r1/bip-schnorr-secp521r1/test-vectors.csv')
args = ap.parse_args()
rows = list(csv.DictReader(open(args.csv)))
Gneg = neg(G)
counts = {'R=P': [], 'R=-P': [], 'R=G': [], 'R=-G': [], 'P=G': [], 'P=-G': [], 'G=P_or_-P': []}
verified = true_rows = false_rows = key_only = 0
for idx, r in enumerate(rows):
    P = point_from_bytes(bytes.fromhex(r['public key'])) if r['public key'] else None
    rs = sig_from_bytes(bytes.fromhex(r['signature'])) if r['signature'] else None
    R = rs[0] if rs else None
    if P is not None and R is not None:
        if R == P: counts['R=P'].append(idx)
        if R == neg(P): counts['R=-P'].append(idx)
        if R == G: counts['R=G'].append(idx)
        if R == Gneg: counts['R=-G'].append(idx)
        if P == G: counts['P=G'].append(idx)
        if P == Gneg: counts['P=-G'].append(idx)
        if P in (G, Gneg): counts['G=P_or_-P'].append(idx)
    result_str = r['verification result']
    result = verify(r['public key'], r['message'], r['signature'])
    if result_str == 'TRUE':
        assert result, (idx, result, result_str); true_rows += 1; verified += 1
    elif result_str == 'FALSE':
        assert not result, (idx, result, result_str); false_rows += 1; verified += 1
    else:
        assert r['public key'] == '' and r['signature'] == '', idx
        key_only += 1
print('rows', len(rows), 'verification_rows', verified, 'true', true_rows, 'false', false_rows, 'key_only', key_only)
for k, v in counts.items(): print(k, v)
assert verified == 91 and true_rows == 67 and false_rows == 24 and key_only == 12
assert counts['R=P'] == [] and counts['R=-P'] == []
assert counts['R=G'] == [] and counts['R=-G'] == []
assert counts['P=-G'] == [4, 26, 48] and counts['P=G'] == []
print('PASS: no row has R equal to P, -P, G, or -G; only P=-G in rows 4,26,48')
