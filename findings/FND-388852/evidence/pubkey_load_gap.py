"""Own model of secp521r1_pubkey_load (p521/src/p521_impl.h L262-272, libsecp521r1 5576d1da).

Standard library only. Part 1 runs the loader with each rejection removed in turn, on the input the
shipped tests use and on three inputs they do not use. Part 2 (optional argument: path of a p521/
source directory) lists every line of the shipped tests that writes into a public key or keypair
other than through the API. It reads the C files as text; nothing of the library is run.
"""
import os
import re
import sys

p = 2**521 - 1
a = p - 3
b = int("0051953eb9618e1c9a1f929a21a0b68540eea2da725b99b315f3b8b489918ef109e1"
        "56193951ec7e937b1652c0bd3bb1bf073573df883d2c34f1ef451fd46b503f00", 16)
n = 2**521 - int("05ae79787c40d069948033feb708f65a2fc44a36477663b851449048e16ec79bf7", 16)
G = (int("00c6858e06b70404e9cd9e3ecb662395b4429c648139053fb521f828af606b4d3dba"
         "a14b5e77efe75928fe1dc127a2ffa8de3348b3c1856a429bf97e7e31c2e5bd66", 16),
     int("011839296a789a3bc0045c8a5fb42c7d1bd998f54449579b446817afbd17273e662c"
         "97ee72995ef42640c550b9013fad0761353c7086a272c24088be94769fd16650", 16))


def add(P, Q):
    if P is None:
        return Q
    if Q is None:
        return P
    if P[0] == Q[0]:
        if (P[1] + Q[1]) % p == 0:
            return None
        m = (3 * P[0] * P[0] + a) * pow(2 * P[1], -1, p) % p
    else:
        m = (Q[1] - P[1]) * pow(Q[0] - P[0], -1, p) % p
    x = (m * m - P[0] - Q[0]) % p
    return x, (m * (P[0] - x) - P[1]) % p


def mul(k, P):
    R = None
    while k:
        if k & 1:
            R = add(R, P)
        P = add(P, P)
        k >>= 1
    return R


def on_curve(x, y):
    return (y * y - (x * x * x + a * x + b)) % p == 0


def limbs(buf, width, count):
    """Both field backends unpack the low 521 bits and drop the seven bits above them."""
    v = int.from_bytes(buf, "big") & p
    return [(v >> (width * i)) & ((1 << width) - 1) for i in range(count)]


def set_bytes_limit(buf, backend):
    width, count = {"9x58": (58, 9), "21x25": (25, 21)}[backend]
    d = limbs(buf, width, count)
    v = sum(x << (width * i) for i, x in enumerate(d))
    return v, (buf[0] >> 1) == 0 and v != p


def load(key, backend="9x58", drop=()):
    """Return 1 if the loader accepts the 132-byte key; drop names the removed rejections."""
    x, ok_x = set_bytes_limit(key[:66], backend)
    y, ok_y = set_bytes_limit(key[66:], backend)
    if not ok_x and "x range" not in drop:
        return 0
    if not ok_y and "y range" not in drop:
        return 0
    if y == 0 and "y = 0" not in drop:
        return 0
    if not on_curve(x, y) and "curve" not in drop:
        return 0
    return 1


def flip(key, pos, mask, how):
    k = bytearray(key)
    k[pos] = k[pos] ^ mask if how == "xor" else k[pos] | mask
    return bytes(k)


def part1():
    assert on_curve(*G) and mul(n, G) is None and mul(n - 1, G) == (G[0], p - G[1])
    sk = int("00fad06daa62ba3b25d2fb40133da757205de67f5bb0018fee8c86e1b68c7e75"
             "caa896eb32f1f47c70855836a6d16fcc1466f6d8fbec67db89ec0c08b0e996b83538", 16)
    Q = mul(sk, G)   # the key of test_recovery_and_callbacks (RFC 6979 A.2.7), test_verify.c L702-705
    pk = Q[0].to_bytes(66, "big") + Q[1].to_bytes(66, "big")
    inputs = [
        ("valid key (tests)", pk),
        ("zeroed key (tests)", bytes(132)),
        ("new: data[10] ^= 0x55", flip(pk, 10, 0x55, "xor")),
        ("new: data[0] |= 0x02", flip(pk, 0, 0x02, "or")),
        ("new: data[66] |= 0x02", flip(pk, 66, 0x02, "or")),
    ]
    variants = [("unchanged", ()), ("curve check removed", ("curve",)), ("x range check removed", ("x range",)),
                ("y range check removed", ("y range",)), ("y = 0 check removed", ("y = 0",)),
                ("y = 0 and curve removed", ("y = 0", "curve"))]
    for backend in ("9x58", "21x25"):
        print("backend", backend, "(1 = accepted, 0 = rejected)")
        print("  %-26s" % "variant", " | ".join(name for name, _ in inputs))
        for name, drop in variants:
            got = [load(k, backend, drop) for _, k in inputs]
            want = [1, 0, 0, 0, 0]
            old = "fails" if got[:2] != want[:2] else "pass"
            new = "fails" if got != want else "pass"
            print("  %-26s" % name, got, "shipped tests:", old, "| with the three new inputs:", new)


def part2(root):
    files = ["src/test_verify.c", "src/test_link.c", "src/tests.c", "src/tests_exhaustive.c",
             "src/tests_exhaustive_order_impl.h", "src/ctime_tests.c", "fuzz/fuzz_p521.c"]
    for f in files:
        text = open(os.path.join(root, f), encoding="utf-8", errors="replace").read()
        names = set()
        for decl in re.findall(r"\bsecp521r1_(?:pubkey|keypair)\s+([^;()]*);", text):
            for v in decl.split(","):
                names.add(re.sub(r"[\[=].*", "", v, flags=re.S).replace("*", "").strip())
        names |= {"scan_pubkey", "spend_pubkey", "output"}   # struct members of this type
        names.discard("")
        hits = []
        for i, line in enumerate(text.split("\n"), 1):
            for v in names:
                raw = r"\bmem\w+\(\s*(?:\([^)]*\)\s*)?&?(?:\w+(?:\.|->))?" + re.escape(v) + r"\b(?!\s*\[)"
                field = r"\b" + re.escape(v) + r"(?:\[[^]]*\])?\s*(?:\.|->)\s*data\b"
                cast = r"\(\s*(?:unsigned char|void|uint8_t|char)\s*\*+\s*\)\s*&?" + re.escape(v) + r"\b"
                if re.search(raw, line) or re.search(field, line) or re.search(cast, line):
                    hits.append((i, line.strip()))
                    break
        print("%-36s %2d names, direct writes: %s" % (f, len(names), hits or "none"))


if __name__ == "__main__":
    part1()
    if len(sys.argv) > 1:
        part2(sys.argv[1])
