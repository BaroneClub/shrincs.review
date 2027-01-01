#!/usr/bin/env python3
"""What a general-purpose library hands out as "the compressed public key" of a
secp521r1 key, fed to the Wayscript key model of sec1_key_in_wayscript.py.

Uses pyca/cryptography (OpenSSL underneath) only to produce the standard
encoding; the pinned reference.py does the Wayscript-side decoding.

Usage: python3 -I library_export.py /path/to/bip-schnorr-secp521r1
"""
import importlib.util, os, sys
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.hazmat.primitives import serialization
import cryptography
refdir = sys.argv[1]
spec = importlib.util.spec_from_file_location("reference", os.path.join(refdir, "reference.py"))
ref = importlib.util.module_from_spec(spec); spec.loader.exec_module(ref)

print("cryptography", cryptography.__version__)
stats = {"t=0x02 right length, point_from_bytes fails": 0, "t=0x03 wrong length": 0, "other": 0}
for i in range(1, 41):                      # 40 deterministic private scalars
    d = int.from_bytes(__import__("hashlib").shake_256(b"m3-1/lib/%d" % i).digest(66), "big") % 2**521 % (ref.n - 1) + 1
    pub = ec.derive_private_key(d, ec.SECP521R1()).public_key()
    sec1 = pub.public_bytes(serialization.Encoding.X962, serialization.PublicFormat.CompressedPoint)
    assert len(sec1) == 67 and sec1[0] in (2, 3)
    t, key_data = sec1[0], sec1[1:]
    if t == 0x02 and len(key_data) == 66 and ref.point_from_bytes(key_data) is None:
        stats["t=0x02 right length, point_from_bytes fails"] += 1
    elif t == 0x03 and len(key_data) != 98:
        stats["t=0x03 wrong length"] += 1
    else:
        stats["other"] += 1
    if i == 1:
        print("example export (%d bytes): %s..." % (len(sec1), sec1[:6].hex()))
        # cross-check: the library's point is the reference's point
        P = ref.point_mul(ref.G, d)
        assert sec1 == bytes([2 + (P[1] & 1)]) + P[0].to_bytes(66, "big")
        print("correct Wayscript key        : %s..." % (bytes([2]) + ref.point_to_bytes(P))[:6].hex())
print(stats)
