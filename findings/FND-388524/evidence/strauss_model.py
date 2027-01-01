# Own model of p521_ecmult_strauss_batch (libsecp521r1 5576d1da, ecmult_impl.h L556-656) and of the
# Strauss calls in test_ecmult_multi_scratch (tests_exhaustive.c L56-149). Standard library only.
import hashlib, random, sys, time
t0 = time.time()
p = 2**521 - 1
n = int("01FF" + "FF"*31 + "FA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409", 16)
G = (0x00C6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66,
     0x011839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650)
W = 6; T = 1 << (W - 2)                          # default P521_WINDOW_A, ECMULT_TABLE_SIZE_A

def add(P, Q):                                   # chord and tangent, a = -3; b is never used
    if P is None: return Q
    if Q is None: return P
    if P[0] == Q[0]:
        if P[1] != Q[1] or P[1] == 0: return None
        l = (3*P[0]*P[0] - 3) * pow(2*P[1], -1, p) % p
    else:
        l = (Q[1] - P[1]) * pow(Q[0] - P[0], -1, p) % p
    x = (l*l - P[0] - Q[0]) % p
    return (x, (l*(P[0] - x) - P[1]) % p)
def mul(k, P):
    R = None
    while k:
        if k & 1: R = add(R, P)
        P = add(P, P); k >>= 1
    return R
assert mul(n, G) is None
def wnaf(k):                                     # odd digits |d| < 2^(W-1)
    out = []
    while k:
        d = 0
        if k & 1:
            d = k & ((1 << W) - 1)
            if d >= 1 << (W - 1): d -= 1 << W
            k -= d
        out.append(d); k >>= 1
    return out

# Test data: pts[i] = (i+2)G, pts[4] = infinity, scs[3] = scs[5] = 0, scs[0] = 5, scs[10] = 375,
# the others full width with odd indices high and even ones low (random stand-ins, own seed).
rnd = random.Random(521)
pts = [mul(i + 2, G) for i in range(11)]; pts[4] = None
scs = []
for i in range(11):
    if i in (0, 10): scs.append(i*37 + 5); continue
    k = rnd.getrandbits(521) % n or i + 7
    if (i & 1) != (k > n // 2): k = n - k
    scs.append(k)
scs[3] = scs[5] = 0
g_sc = n - 12345
zof = lambda P: int.from_bytes(hashlib.sha512(str(P).encode()).digest() * 2, "big") % (p - 1) + 1
table = {}                                       # (2j+1)P in global-z form: (x z^2, y z^3), z = zs[k]
for P in pts:
    if P is None: continue
    z = zof(P); Q, P2, row = P, add(P, P), []
    for j in range(T):
        row.append((Q[0]*z*z % p, Q[1]*z*z*z % p)); Q = add(Q, P2)
    table[P] = (z, row)

def unwind_orig(count, prefix, zs, act, zinvs):  # L619-628
    u = pow(prefix[count - 1], -1, p)            # L622
    for m in range(count - 1, 0, -1):            # L623
        idx = act[m]                             # L624
        zinvs[idx] = prefix[m - 1] * u % p       # L625
        u = u * zs[idx] % p                      # L626
    zinvs[act[0]] = u                            # L628

def batch(offset, chunk, unwind):                # L591-652; scratch arrays start zeroed (scratch_alloc memset)
    zs, zinvs, prefix, act, wn, tabs = [0]*chunk, [0]*chunk, [0]*chunk, [0]*chunk, {}, {}
    count = 0
    for k in range(chunk):
        sc, pt = scs[offset + k], pts[offset + k]
        if sc and pt is not None:
            wn[k] = wnaf(sc); zs[k], tabs[k] = table[pt]
            act[count] = k
            prefix[count] = zs[k] if count == 0 else prefix[count - 1] * zs[k] % p
            count += 1
    if count: unwind(count, prefix, zs, act, zinvs)
    aff = {}
    for m in range(count):                       # L629-632: apply_zinv with zinvs[idx]
        idx = act[m]; v = zinvs[idx]
        aff[idx] = [(X*v*v % p, Y*v*v*v % p) for X, Y in tabs[idx]]
    r = None
    for bit in range(max((len(wn[k]) for k in wn), default=0) - 1, -1, -1):
        r = add(r, r)
        for m in range(count):
            idx = act[m]
            if bit < len(wn[idx]) and wn[idx][bit]:
                d = wn[idx][bit]; X, Y = aff[idx][(abs(d) - 1) >> 1]
                r = add(r, (X, Y if d > 0 else (-Y) % p))
    return r

def multi(nn, with_g, max_chunk, unwind):        # L661-693 (Strauss branch only)
    acc = mul(g_sc, G) if with_g else None
    i = 0
    while i < nn:
        c = min(max_chunk, nn - i); acc = add(acc, batch(i, c, unwind)); i += c
    return acc
def ref(nn, with_g):
    return mul((g_sc if with_g else 0) + sum(scs[i]*(i + 2) for i in range(nn) if scs[i] and pts[i]) , G)
CALLS = [(s, nn, g) for nn in (2, 6, 11) for g in (0, 1) for s in ("chunk", "full")]
REF = {(nn, g): ref(nn, g) for nn in (2, 6, 11) for g in (0, 1)}
MAXC = {"chunk": 3, "full": 12}
def run(unwind):
    bad = []
    for s, nn, g in CALLS:
        try: ok = multi(nn, g, MAXC[s], unwind) == REF[(nn, g)]
        except Exception as e: ok = False
        if not ok: bad.append(f"{s} n={nn}{' +G' if g else ''}")
    return bad
