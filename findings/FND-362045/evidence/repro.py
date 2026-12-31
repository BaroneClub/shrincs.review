"""Mixed P2TR + P2MR transaction: does a non-ANYONECANPAY signature on the P2TR input fix the P2MR input's annex?
Standard library only, no network. Models BIP341 key-path spends, the P2MR rules of bip-waystone.md and the
signature message of bip-wayscript.md. Exit status 0 means every check below held.
Optional argument: path to the pinned bip-wayscript.md, to check that the quoted sentence is there."""
import hashlib, struct, sys

P = 2**256 - 2**32 - 977
N = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
G = (0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798,
     0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8)
sha = lambda b: hashlib.sha256(b).digest()
i2b = lambda i: i.to_bytes(32, "big")
b2i = lambda b: int.from_bytes(b, "big")


def tagged(tag, m):
    t = sha(tag.encode())
    return sha(t + t + m)


def add(a, b):
    if a is None: return b
    if b is None: return a
    if a[0] == b[0] and a[1] != b[1]: return None
    l = 3 * a[0] * a[0] * pow(2 * a[1], -1, P) if a == b else (b[1] - a[1]) * pow(b[0] - a[0], -1, P)
    x = (l * l - a[0] - b[0]) % P
    return x, (l * (a[0] - x) - a[1]) % P


def mul(p, k):
    r = None
    while k:
        if k & 1: r = add(r, p)
        p, k = add(p, p), k >> 1
    return r


def lift(x):
    y = pow(x**3 + 7, (P + 1) // 4, P)
    assert y * y % P == (x**3 + 7) % P
    return x, y if y % 2 == 0 else P - y


def sign(m, d):  # BIP340 with a zero auxiliary value
    p = mul(G, d)
    d = d if p[1] % 2 == 0 else N - d
    k = b2i(tagged("BIP0340/nonce", i2b(d ^ b2i(tagged("BIP0340/aux", bytes(32)))) + i2b(p[0]) + m)) % N
    r = mul(G, k)
    k = k if r[1] % 2 == 0 else N - k
    e = b2i(tagged("BIP0340/challenge", i2b(r[0]) + i2b(p[0]) + m)) % N
    return i2b(r[0]) + i2b((k + e * d) % N)


def verify(m, pk, s):
    e = b2i(tagged("BIP0340/challenge", s[:32] + pk + m)) % N
    r = add(mul(G, b2i(s[32:])), mul(lift(b2i(pk)), N - e))
    return r is not None and r[1] % 2 == 0 and r[0] == b2i(s[:32])


def cs(n): return bytes([n]) if n < 253 else b"\xfd" + struct.pack("<H", n)
def ser(b): return cs(len(b)) + b


class Tx:
    """vin: list of (outpoint, sequence, amount, spent scriptPubKey); vout: list of (amount, scriptPubKey)."""
    def __init__(self, vin, vout, wit): self.vin, self.vout, self.wit = vin, vout, wit
    def outs(self): return b"".join(struct.pack("<q", a) + ser(s) for a, s in self.vout)
    def base(self): return cs(len(self.vin)) + b"".join(o + b"\x00" + struct.pack("<I", q) for o, q, _, _ in self.vin) + cs(len(self.vout)) + self.outs()
    def txid(self): return sha(sha(struct.pack("<i", 2) + self.base() + bytes(4)))[::-1].hex()
    def full(self): return struct.pack("<i", 2) + b"\x00\x01" + self.base() + b"".join(cs(len(w)) + b"".join(map(ser, w)) for w in self.wit) + bytes(4)
    def wtxid(self): return sha(sha(self.full()))[::-1].hex()
    def weight(self): return 3 * (8 + len(self.base())) + len(self.full())


is_p2mr = lambda spk: len(spk) == 34 and spk[:2] == b"\x52\x20"
annex_of = lambda w: w[-1] if len(w) >= 2 and w[-1][:1] == b"\x50" else None


def common(tx):
    v = tx.vin
    return [sha(b"".join(o for o, _, _, _ in v)), sha(b"".join(struct.pack("<q", a) for _, _, a, _ in v)),
            sha(b"".join(ser(s) for _, _, _, s in v)), sha(b"".join(struct.pack("<I", q) for _, q, _, _ in v))]


def bip341_msg(tx, i, ht):
    """BIP341 key-path message for hash types 0x00 and 0x01 (every input and every output is signed)."""
    a = annex_of(tx.wit[i])
    m = bytes([ht]) + struct.pack("<i", 2) + bytes(4) + b"".join(common(tx)) + sha(tx.outs())
    return tagged("TapSighash", b"\x00" + m + bytes([a is not None]) + struct.pack("<I", i) + (sha(ser(a)) if a else b""))


def wayscript_msg(tx, i, ht, pubkey, leaf, path):
    """bip-wayscript.md, Signature message, for hash types 0x01 (ALL) and 0x81 (ALL | ANYONECANPAY)."""
    a, acp = annex_of(tx.wit[i]), ht & 0x80
    m = bytes([ht]) + struct.pack("<i", 2) + bytes(4)
    if not acp:
        ann = b"".join(ser(annex_of(w) or b"") if is_p2mr(s) else b"\x00" for w, (_, _, _, s) in zip(tx.wit, tx.vin))
        m += b"".join(common(tx)) + sha(ann)
    m += sha(tx.outs()) + bytes([2 + (a is not None)])
    o, q, amt, spk = tx.vin[i]
    m += o + struct.pack("<q", amt) + ser(spk) + struct.pack("<I", q) + (sha(ser(a)) if a else b"") if acp else struct.pack("<I", i)
    return tagged("TapSighash", b"\x01" + m + tagged("TapLeafPath", leaf + path) + pubkey + b"\xff" * 4)


leaf_hash = lambda s: tagged("TapLeaf", b"\xc2" + ser(s))


def p2mr_hashlock_ok(spk, wit):
    """P2MR rules of bip-waystone.md for a leaf 'OP_SHA256 <h> OP_EQUAL', which checks no signature."""
    w = wit[:-1] if annex_of(wit) else list(wit)
    if len(w) < 2: return False
    *stack, s, c = w
    if len(c) % 32 != 1 or c[0] != 0xC2: return False
    k = leaf_hash(s)
    for j in range(1, len(c), 32): k = tagged("TapBranch", min(k, c[j:j + 32]) + max(k, c[j:j + 32]))
    return k == spk[2:] and s[:2] == b"\xa8\x20" and s[34:] == b"\x87" and len(stack) == 1 and sha(stack[0]) == s[2:34]


def key_path_ok(tx, i):
    s = tx.wit[i][0]
    ht = 0 if len(s) == 64 else s[64]
    return verify(bip341_msg(tx, i, ht), tx.vin[i][3][2:], s[:64])


if len(sys.argv) > 1:
    t = " ".join(open(sys.argv[1], encoding="utf-8").read().split())
    assert "if a signature in the transaction does not use `SIGHASH_ANYONECANPAY`, the annex of every input that spends a P2MR output" in t
    print("the design goal under test is in", sys.argv[1])

# BIP340 test vector 0 pins the signature code to the published scheme.
assert sign(bytes(32), 3).hex().upper().startswith("E907831F80848D1069A5371B402410364BDF1C5F8307B0084C55F1CE2DCA8215")

d = 0x1234567890ABCDEF
p2tr = b"\x51\x20" + i2b(mul(G, d)[0])
pre = b"preimage known to the spender"
lock = b"\xa8\x20" + sha(pre) + b"\x87"
p2mr = b"\x52\x20" + leaf_hash(lock)
vin = [(sha(b"a") + bytes(4), 0xFFFFFFFD, 100_000, p2tr), (sha(b"b") + bytes(4), 0xFFFFFFFD, 50_000, p2mr)]
vout = [(149_000, b"\x00\x14" + bytes(20))]
annex = b"\x50" + bytes(9_999)

for ht in (0x00, 0x01):
    tx = Tx(vin, vout, [[b""], [pre, lock, b"\xc2"]])
    tx.wit[0] = [sign(bip341_msg(tx, 0, ht), d) + (bytes([ht]) if ht else b"")]
    alt = Tx(vin, vout, [tx.wit[0], tx.wit[1] + [annex]])  # changed without the private key
    for t in (tx, alt): assert key_path_ok(t, 0) and p2mr_hashlock_ok(p2mr, t.wit[1])
    assert tx.txid() == alt.txid() and tx.wtxid() != alt.wtxid()
    print(f"P2TR signature, hash type {ht:#04x}: both transactions valid; same txid; wtxid changed; weight {tx.weight()} -> {alt.weight()}")

# Negative control: the same signature must fail when something it does commit to changes.
bad = Tx(vin, [(148_999, vout[0][1])], tx.wit)
assert not key_path_ok(bad, 0)
print("control: changing an output amount invalidates the P2TR signature")
# The P2TR input's own annex is committed, so that check is live too.
own = Tx(vin, vout, [tx.wit[0] + [b"\x50"], tx.wit[1]])
assert not key_path_ok(own, 0)
print("control: adding an annex to the P2TR input itself invalidates its signature")

# Positive control: a Wayscript signature on input 0 behaves as the document says.
pk = b"\x01" + i2b(mul(G, d)[0])
script = ser(pk) + b"\xac"
vin2 = [(vin[0][0], vin[0][1], vin[0][2], b"\x52\x20" + leaf_hash(script)), vin[1]]
w0 = [b"sig", script, b"\xc2"]
msg = lambda extra, ht: wayscript_msg(Tx(vin2, vout, [w0, [pre, lock, b"\xc2"] + extra]), 0, ht, pk, leaf_hash(script), b"")
assert msg([], 0x01) != msg([annex], 0x01) and msg([], 0x81) == msg([annex], 0x81)
print("control: a Wayscript 0x01 message changes with the other input's annex; a 0x81 message does not")
print("ALL CHECKS PASSED")
