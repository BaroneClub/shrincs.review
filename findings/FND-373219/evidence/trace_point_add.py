#!/usr/bin/env python3
"""Own clean-room transcription of the pinned reference.py point_add/point_mul/verify
algorithm (bip-schnorr-secp521r1.md L97-106, L108-130; reference.py L42-64, L287-303)
and a branch trace over every row of test-vectors.csv and point-test-vectors.csv.
No upstream or contributor code is imported or executed."""
import csv, hashlib, sys
p = 2**521 - 1
n = 0x1FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
b = 0x51953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00
G = (0xC6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66,
     0x11839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650)

C = dict(calls=0, inf1=0, inf2=0, cancel_L47=0, double_L50_y0=0, double=0, add=0, y0_in=0, yp_in=0, y_ge_p=0, max_y=0, min_y=p)
class Cnt(dict):
    def __missing__(self, k): return 0
C = Cnt(C)

def point_add(P1, P2, guard=True, cancel=True):
    C['calls'] += 1
    for Q in (P1, P2):
        if Q is not None:
            yy = Q[1]
            if yy == 0: C['y0_in'] += 1
            if yy == p: C['yp_in'] += 1
            if yy >= p: C['y_ge_p'] += 1
            C['max_y'] = max(C['max_y'], yy); C['min_y'] = min(C['min_y'], yy)
    if P1 is None: C['inf1'] += 1; return P2
    if P2 is None: C['inf2'] += 1; return P1
    if (P1[0] == P2[0]) and (P1[1] != P2[1]):
        C['cancel_L47'] += 1
        return None if cancel else 'L47_MUTANT'
    if P1 == P2:
        if P1[1] == 0:
            C['double_L50_y0'] += 1
            return None if guard else 'NO_GUARD_RAISE'
        C['double'] += 1
        lam = ((3 * P1[0] * P1[0] - 3) * pow(2 * P1[1], -1, p)) % p
    else:
        C['add'] += 1
        lam = ((P2[1] - P1[1]) * pow(P2[0] - P1[0], -1, p)) % p
    x3 = (lam * lam - P1[0] - P2[0]) % p
    return (x3, (lam * (P1[0] - x3) - P1[1]) % p)

def point_mul(P, k, guard=True, cancel=True):
    R = None
    for i in range(521):
        if (k >> i) & 1:
            R = point_add(R, P, guard, cancel)
        P = point_add(P, P, guard, cancel)
    return R

def point_from_bytes(bts):
    assert len(bts) == 66
    h = bts[0]
    if h < 8 or h > 11: return None
    u = 2**520 * (h & 1) + int.from_bytes(bts[1:66], 'big')
    if u >= p: return None
    c = (pow(u, 3, p) - 3 * u + b) % p
    yy = pow(c, (p + 1) // 4, p)
    if pow(yy, 2, p) != c: return None
    return (u, yy if yy % 2 == (h >> 1) & 1 else p - yy)

def scalar_from_bytes_checked(bts):
    assert len(bts) == 66
    h = bts[0]
    if h != 16 and h != 20: return None
    s = 2**520 * ((h - 16) // 4) + int.from_bytes(bts[1:66], 'big')
    if s >= n: return None
    return s

def sig_from_bytes(bts):
    assert len(bts) == 131
    h = bts[0]
    if h < 24 or h > 31: return None
    R = point_from_bytes(bytes([h & 11]) + bts[1:66])
    s = scalar_from_bytes_checked(bytes([h & 20]) + bts[66:131])
    if R is None or s is None: return None
    return (R, s)

def point_to_bytes(P):
    return bytes([8 + 2 * (P[1] % 2) + (P[0] >> 520)]) + (P[0] % 2**520).to_bytes(65, 'big')

def tagged(tag, msg):
    th = hashlib.sha256(tag.encode()).digest()
    return hashlib.sha256(th + th + msg).digest()

def verify(msg, pk, sig, guard=True, cancel=True):
    P = point_from_bytes(pk)
    if P is None: return False
    Rs = sig_from_bytes(sig)
    if Rs is None: return False
    R, s = Rs
    e = int.from_bytes(tagged("secp521r1-schnorr/challenge", point_to_bytes(R) + point_to_bytes(P) + msg))
    return point_mul(G, s, guard, cancel) == point_add(R, point_mul(P, e, guard, cancel), guard, cancel)

print("== point-test-vectors.csv: point_add calls during decoding/probing ==")
rows = list(csv.DictReader(open(sys.argv[1], newline='')))
for r in rows:
    enc = bytes.fromhex(r['encoded point'])
    P = point_from_bytes(enc)
    if P is not None: point_to_bytes(P)
print("rows:", len(rows), "point_add counters after all rows:", dict(C))

C.clear(); C['min_y'] = p
rows = list(csv.DictReader(open(sys.argv[2], newline='')))
print("\n== test-vectors.csv: branch trace over %d rows ==" % len(rows))
res_mismatch = 0; guard_mismatch = 0; cancel_mismatch = 0; valid_rows = 0; skipped = 0
for r in rows:
    if r['public key'] == '':
        skipped += 1
        continue
    pk = bytes.fromhex(r['public key']); sig = bytes.fromhex(r['signature']); msg = bytes.fromhex(r['message'])
    want = r['verification result'] == 'TRUE'
    got = verify(msg, pk, sig, True, True)
    got_g = verify(msg, pk, sig, False, True)      # y=0 guard removed
    got_c = verify(msg, pk, sig, True, False)      # L47 cancellation disabled
    if got != want: res_mismatch += 1
    if got_g != got: guard_mismatch += 1
    if got_c != got: cancel_mismatch += 1
    if want: valid_rows += 1
print("rows:", len(rows), "skipped (empty public key):", skipped, "want TRUE rows:", valid_rows)
print("result mismatches vs CSV (own model):", res_mismatch)
print("verdict changed when y=0 guard removed (L50-51):", guard_mismatch)
print("verdict changed when L47 cancellation disabled:", cancel_mismatch)
print("point_add call counters:", {k: C[k] for k in ('calls','inf1','inf2','cancel_L47','double_L50_y0','double','add','y0_in','yp_in','y_ge_p')})
print("min Y: %x ; max Y: %x (p=%x)" % (C['min_y'], C['max_y'], p))
print("\n== direct off-curve probes (not in any CSV) ==")
for Q in [(0, 0), (1, 0), (0, p)]:
    C.clear(); C['min_y'] = p
    try:
        out = point_add(Q, Q)
        print("point_add(%s, %s) -> %s" % (Q, Q, out))
    except ValueError as ex:
        print("point_add(%s, %s) raises ValueError: %s" % (Q, Q, ex))
