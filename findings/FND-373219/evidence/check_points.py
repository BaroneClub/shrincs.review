#!/usr/bin/env python3
"""Own clean-room check (A7) of point-test-vectors.csv against the spec algorithm
(bip-schnorr-secp521r1.md L97-106) and of which code paths the CSV can reach.
Does not import or execute reference.py or any other contributor/upstream code."""
import csv, sys
p = 2**521 - 1
n = 0x1FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
b = 0x51953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00

def ifb(hx): return int(hx, 16) if hx else None
def is_x(u):
    c = (pow(u, 3, p) - 3*u + b) % p
    y = pow(c, (p+1)//4, p)
    return pow(y, 2, p) == c

def point_from_bytes(xb):
    assert len(xb) == 66
    h = xb[0]
    if h < 8 or h > 11: return None
    u = 2**520 * (h & 1) + int.from_bytes(xb[1:66], 'big')
    if u >= p: return None
    c = (pow(u, 3, p) - 3*u + b) % p
    y = pow(c, (p+1)//4, p)
    if pow(y, 2, p) != c: return None
    return (u, y if y % 2 == (h >> 1) & 1 else p - y)

def point_to_bytes(P):
    xx, yy = P
    return bytes([8 + 2*(yy & 1) + (xx >> 520)]) + (xx % 2**520).to_bytes(65, 'big')

rows = list(csv.DictReader(open(sys.argv[1], newline='')))
print("rows:", len(rows))
bad = 0; ys = []; xs = []
for r in rows:
    enc = bytes.fromhex(r['encoded point'])
    P = point_from_bytes(enc)
    X = ifb(r['X']); Y = ifb(r['Y'])
    ok_valid = (X is not None and P is not None and P == (X, Y) and point_to_bytes(P) == enc)
    ok_invalid = (X is None and P is None)
    ok = ok_valid or ok_invalid
    if not ok: bad += 1
    if P is not None:
        xs.append(P[0]); ys.append(P[1])
    print("row %s hdr=0x%02x decoded=%s csv_valid=%s match=%s" % (r['index'], enc[0], 'None' if P is None else 'point', X is not None, ok))
print("mismatches:", bad)
print("decoded Y: any Y==0: %s ; any Y==p: %s ; any Y>=p: %s" % (any(y == 0 for y in ys), any(y == p for y in ys), any(y >= p for y in ys)))
print("decoded X: any X==0: %s ; max X == p-1: %s" % (any(x == 0 for x in xs), max(xs) == p-1))
print("p mod 4 == 3:", p % 4 == 3, "; n odd:", n % 2 == 1)
print("is_x(0,1,2,3):", [is_x(i) for i in range(4)])
print("is_x(2^520 + i) i=0..5:", [is_x(2**520 + i) for i in range(6)])
print("is_x(p - i) i=1..5:", [is_x(p - i) for i in range(1, 6)])
def poly_mul_mod(a, c, f):
    r = [0]*(len(a)+len(c)-1)
    for i, ai in enumerate(a):
        if ai:
            for j, cj in enumerate(c):
                r[i+j] = (r[i+j] + ai*cj) % p
    for k in range(len(r)-1, 2, -1):
        coef = r[k]
        if coef:
            r[k-3] = (r[k-3] - coef*b) % p
            r[k-2] = (r[k-2] + 3*coef) % p
            r[k] = 0
    return r[:3]
def poly_powmod(base, e, f):
    res = [1, 0, 0]; b_ = base[:]
    while e:
        if e & 1: res = poly_mul_mod(res, b_, f)
        b_ = poly_mul_mod(b_, b_, f)
        e >>= 1
    return res
f = [b % p, (-3) % p, 0, 1]
xp = poly_powmod([0, 1, 0], p, f)
print("X^p mod f =", [hex(v)[:12] for v in xp], "(equals X iff f has roots mod p)")
print("f has a root mod p (i.e. on-curve point with y=0 exists):", xp == [0, 1, 0])
def poly_mod(a, c):
    a = a[:]; inv = pow(c[-1], -1, p)
    while len(a) >= len(c) and a:
        lead = a[-1] * inv % p
        d = len(a) - len(c)
        for i in range(len(c)):
            a[d+i] = (a[d+i] - lead*c[i]) % p
        while a and a[-1] == 0: a.pop()
    return a
def poly_gcd(a, c):
    a = [v % p for v in a]; c = [v % p for v in c]
    while a and a[-1] == 0: a.pop()
    while c and c[-1] == 0: c.pop()
    while c:
        a, c = c, poly_mod(a, c)
    return a
xp_minus_x = xp[:]; xp_minus_x[1] = (xp_minus_x[1] - 1) % p
g = poly_gcd(f, xp_minus_x)
print("gcd(X^3 - 3X + b, X^p - X mod f) degree:", len(g)-1)
