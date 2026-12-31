"""Run in the directory containing the two pinned CSVs with Python 3.12."""
import csv
from hashlib import sha256, shake_256

P = 2**521 - 1
B = int("0051953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109"
        "E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00", 16)


def rhs(x):
    return (x**3 - 3*x + B) % P


def decode(data):
    assert len(data) == 66
    h = data[0]
    if not 8 <= h <= 11:
        return "header"
    x = int.from_bytes(bytes([h & 1]) + data[1:], "big")
    if x >= P:
        return "range"
    c = rhs(x)
    y = pow(c, (P + 1) // 4, P)
    if y*y % P != c:
        return "square"
    return x, y if y % 2 == (h >> 1) % 2 else P - y


def reorder(data):
    return data[:1] + data[1:65][::-1] + data[65:]


with open("point-test-vectors.csv", newline="") as stream:
    points = list(csv.DictReader(stream))
blocks = []
for row in points:
    data = bytes.fromhex(row["encoded point"])
    blocks.append(data[1:65])
    assert reorder(data) == data
    result = decode(data)
    if row["X"]:
        assert result == (int(row["X"], 16), int(row["Y"], 16))
    else:
        assert isinstance(result, str)
print("zero, ff, total", blocks.count(bytes(64)), blocks.count(b"\xff"*64), len(blocks))

with open("test-vectors.csv", newline="") as stream:
    rows = {int(r["index"]): r for r in csv.DictReader(stream)}
keys = {i: bytes.fromhex(r["public key"]) for i, r in rows.items() if r["public key"]}
base = b"secp521r1-schnorr/test-vectors/public key not on the curve/X "
for i in (0, 1):
    u = int.from_bytes(shake_256(base + str(i).encode()).digest(66), "big") % (P + 1)
    assert u < P and pow(rhs(u), (P - 1)//2, P) == (1, P - 1)[i]
assert keys[71] == (8 * 2**520 + u).to_bytes(66, "big")
assert len(bytes.fromhex(rows[71]["signature"])) == 131
assert rows[71]["verification result"] == "FALSE"
print("key 71", sha256(keys[71]).hexdigest())
print("71..79", [decode(keys[i]) for i in range(71, 80)])
assert isinstance(decode(reorder(keys[71])), tuple)
positive = [k for i, k in keys.items() if rows[i]["verification result"] == "TRUE"]
assert all(isinstance(decode(k), tuple) for k in positive)
print("rejected after reversal", sum(decode(reorder(k)) == "square" for k in positive), len(positive))
control = bytes([8]) + bytes(range(3, 68))
x, y = decode(control)
assert x == int.from_bytes(control[1:], "big") and y % 2 == 0
print("control Y", f"{y:0132x}", "after reversal", decode(reorder(control)))
