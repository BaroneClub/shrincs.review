#!/usr/bin/env python3
import ast, hashlib, sys, types
import os
PIN = os.environ.get("P2MR_PY", "test/functional/test_framework/p2mr.py")
raw = open(PIN, "rb").read()
blob = hashlib.sha1(b"blob %d\0" % len(raw) + raw).hexdigest()
print("blob", blob)
print("optimized", sys.flags.optimize, "__debug__", __debug__)
tree = ast.parse(raw.decode(), PIN)
fn = next(n for n in tree.body if isinstance(n, ast.FunctionDef) and n.name == "ecc_hybrid_secp256k1_pubkey")
mod = ast.Module(body=[fn], type_ignores=[])
ns = {"p521": types.SimpleNamespace(PUBKEY_SIZE=66)}
exec(compile(mod, PIN, "exec"), ns)
f = ns["ecc_hybrid_secp256k1_pubkey"]
secp = bytes(range(32))
cases = [
    ("p521=66,secp=32", bytes([2]) + bytes(65), secp),
    ("p521=empty,secp=32", b"", secp),
    ("p521=66,secp=empty", bytes([2]) + bytes(65), b""),
    ("p521=34,secp=32", bytes(34), secp),
]
for label, p521k, secpk in cases:
    try:
        out = f(p521k, secpk)
        print(f"{label}: returned {len(out)} bytes, eq_secp={out == secpk}")
    except AssertionError:
        print(f"{label}: AssertionError")
