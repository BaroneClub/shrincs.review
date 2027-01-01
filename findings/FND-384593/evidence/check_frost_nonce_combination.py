#!/usr/bin/env python3
"""Own arithmetic model of BIP445 nonce combination; no upstream code imported."""
import hashlib

P = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFFFFFC2F
N = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
G = (
    0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798,
    0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8,
)


def add(a, b):
    if a is None:
        return b
    if b is None:
        return a
    x1, y1 = a
    x2, y2 = b
    if x1 == x2:
        if (y1 + y2) % P == 0:
            return None
        slope = (3 * x1 * x1) * pow(2 * y1, -1, P) % P
    else:
        slope = (y2 - y1) * pow(x2 - x1, -1, P) % P
    x3 = (slope * slope - x1 - x2) % P
    return x3, (slope * (x1 - x3) - y1) % P


def neg(a):
    return None if a is None else (a[0], (-a[1]) % P)


def mul(k, a=G):
    k %= N
    out = None
    while k:
        if k & 1:
            out = add(out, a)
        a = add(a, a)
        k >>= 1
    return out


def tagged(tag, data):
    th = hashlib.sha256(tag.encode()).digest()
    return hashlib.sha256(th + th + data).digest()


def scalar(data):
    return int.from_bytes(data, "big") % N


def xbytes(point):
    return point[0].to_bytes(32, "big")


def lagrange(ids, signer_id):
    num, den = 1, 1
    for other in ids:
        if other != signer_id:
            num = num * (other + 1) % N
            den = den * (other - signer_id) % N
    return num * pow(den, -1, N) % N


# Scalar sums above N are reduced by scalar multiplication and by BIP445's
# scalar operations. They are not a distinct nonce point or a rejection case.
assert mul(N + 3) == mul(3)
assert add(mul(N - 2), mul(5)) == mul(3)
print("sum above order: (N-2)G + 5G == 3G:", add(mul(N - 2), mul(5)) == mul(3))

# A 2-of-2 session with threshold secret 1 and shares f(x)=1+7x.
ids = [0, 1]
shares = [8, 15]
pubshares = [mul(d) for d in shares]
lambdas = [lagrange(ids, i) for i in ids]
assert lambdas == [2, N - 1]
Q = add(mul(lambdas[0], pubshares[0]), mul(lambdas[1], pubshares[1]))
assert Q == G and Q[1] % 2 == 0

# Both public-nonce components cancel. Every individual component is nonzero.
nonces = [(11, 13), (N - 11, N - 13)]
pubnonces = [(mul(k1), mul(k2)) for k1, k2 in nonces]
R1 = add(pubnonces[0][0], pubnonces[1][0])
R2 = add(pubnonces[0][1], pubnonces[1][1])
assert R1 is None and R2 is None
aggnonce = bytes(66)
msg = b"FROST nonce combination check"
b = scalar(tagged("BIP0445/noncecoef", len(ids).to_bytes(4, "big") + b"".join(i.to_bytes(4, "big") for i in ids) + aggnonce + xbytes(Q) + bytes([0]) + msg))
assert b != 0
R_prime = add(R1, mul(b, R2))
assert R_prime is None
R = G  # BIP445 GetSessionValues fallback
e = scalar(tagged("BIP0340/challenge", xbytes(R) + xbytes(Q) + msg))
assert e != 0

# BIP445 Sign and PartialSigVerifyInternal for each signer, without tweaks.
psigs = []
for i in (0, 1):
    k1, k2 = nonces[i]
    nonce_scalar = (k1 + b * k2) % N
    psig = (nonce_scalar + e * lambdas[i] * shares[i]) % N
    psigs.append(psig)
    lhs = mul(psig)
    rhs = add(add(pubnonces[i][0], mul(b, pubnonces[i][1])), mul(e * lambdas[i], pubshares[i]))
    print(f"partial {i + 1} verifies:", lhs == rhs)
    assert lhs == rhs

s = sum(psigs) % N
print("nonce coefficient b:", hex(b))
print("challenge e:", hex(e))
print("aggregate scalar equals e*threshold_secret:", s == e)
print("aggregate satisfies sG == G + eQ:", mul(s) == add(R, mul(e, Q)))
print("sG differs from the required point by -G:", add(mul(s), neg(add(R, mul(e, Q)))) == neg(G))
print("threshold secret recovered as s/e:", s * pow(e, -1, N) % N)
# This is only an equation control, not a remediation: the adjusted scalar
# still determines the same threshold secret after subtracting the control.
print("+1 equation-only control (not a remediation):", mul(s + 1) == add(R, mul(e, Q)))
print("threshold secret recovered after +1 control:", (s + 1 - 1) * pow(e, -1, N) % N)
assert s == e
assert mul(s) != add(R, mul(e, Q))
assert add(mul(s), neg(add(R, mul(e, Q)))) == neg(G)
assert s * pow(e, -1, N) % N == 1
assert mul(s + 1) == add(R, mul(e, Q))
assert (s + 1 - 1) * pow(e, -1, N) % N == 1
