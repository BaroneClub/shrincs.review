#!/usr/bin/env python3
"""A SEC 1 compressed secp521r1 public key placed in a Wayscript leaf.

Models only the key handling of bip-wayscript.md (pin 411ae094), "Key types"
L118-137 and "Script execution" step 3 L169-192, and uses the pinned
reference.py of bip-schnorr-secp521r1 (pin 4e6529a7) for the component check.

Usage: python3 -I sec1_key_in_wayscript.py /path/to/bip-schnorr-secp521r1
"""
import hashlib, importlib.util, os, sys
refdir = sys.argv[1]
spec = importlib.util.spec_from_file_location("reference", os.path.join(refdir, "reference.py"))
ref = importlib.util.module_from_spec(spec); spec.loader.exec_module(ref)

# bip-wayscript.md L122-126: scheme -> (bit mask, key size)
KEY_SIZE = {0x01: 32, 0x02: 66, 0x40: 48}

def wayscript_key(pubkey: bytes):
    """Returns (t, verdict) for a pubkey as step 3 of the signature opcodes treats it
    when the signature is not empty."""
    t, key_data = pubkey[0], pubkey[1:]
    defined = t != 0 and (t & ~0x43) == 0            # L128
    if not defined:
        return t, "unknown key type: any non-empty signature passes (L193-194)"
    expected = sum(size for bit, size in KEY_SIZE.items() if t & bit)   # L134
    if len(key_data) != expected:
        return t, "defined key type, key_data is %d bytes, expected %d: every non-empty signature fails (L170)" % (len(key_data), expected)
    if t == 0x02:
        P = ref.point_from_bytes(key_data)           # Verify of BIP-Schnorr-secp521r1, first step
        if P is None:
            return t, "defined key type 0x02, key_data has the right length (66), but point_from_bytes fails: every non-empty signature fails (L190-192)"
        return t, "valid secp521r1 key"
    return t, "defined key type, right length (component keys not decoded by this model)"

def sec1_compressed(P):
    return bytes([2 + (ref.y(P) & 1)]) + ref.int_to_bytes(ref.x(P), 66)

def bip_pubkey(P):
    return ref.point_to_bytes(P)

def demo(d):
    P = ref.point_mul(ref.G, d)
    sec1 = sec1_compressed(P)
    right = bytes([0x02]) + bip_pubkey(P)
    print("  Y is", "even" if ref.y(P) % 2 == 0 else "odd")
    print("  SEC 1 compressed key      : %d bytes, first bytes %s" % (len(sec1), sec1[:3].hex()))
    print("  correct Wayscript key     : %d bytes, first bytes %s" % (len(right), right[:3].hex()))
    print("  differing byte positions  :", [i for i in range(67) if sec1[i] != right[i]])
    t, verdict = wayscript_key(sec1)
    print("  SEC 1 key in a leaf  -> t = 0x%02x: %s" % (t, verdict))
    t, verdict = wayscript_key(right)
    print("  correct key in a leaf -> t = 0x%02x: %s" % (t, verdict))
    # The owner signs correctly; the check against the SEC 1 bytes still cannot pass.
    sk = ref.scalar_to_bytes(d)
    msg = hashlib.sha256(b"any 32-byte Wayscript message").digest()
    sig = ref.schnorr_sign(msg, sk, bytes(32))
    print("  owner's signature verifies under the correct key_data   :", ref.schnorr_verify(msg, right[1:], sig))
    print("  same signature under the SEC 1 key's 66 bytes of key_data:", ref.schnorr_verify(msg, sec1[1:], sig))

def rnd_d(name):
    return ref.int_from_bytes(hashlib.shake_256(("m3-1/" + name).encode()).digest(66)) % 2**521

# one key with even Y and one with odd Y
i, seen = 0, set()
while len(seen) < 2:
    d = rnd_d("key %d" % i); i += 1
    par = ref.y(ref.point_mul(ref.G, d)) & 1
    if par in seen: continue
    seen.add(par)
    print("secp521r1 key %d" % len(seen)); demo(d)

# no 66-byte key_data that starts with a SEC 1 X-coordinate byte can ever decode
print("point_from_bytes accepts a first byte of 0x00 or 0x01:",
      any(ref.point_from_bytes(bytes([h]) + bytes(65)) is not None for h in (0, 1)),
      "(header must be 8..11, bip-schnorr-secp521r1.md L160)")

# secp256k1: the 33-byte compressed keys used throughout Bitcoin
for prefix in (0x02, 0x03):
    t, verdict = wayscript_key(bytes([prefix]) + bytes(32))
    print("33-byte compressed secp256k1 key with prefix 0x%02x -> t = 0x%02x: %s" % (prefix, t, verdict))
for name, key in (("x-only key without prefix, first byte 0x7f", bytes([0x7f]) + bytes(31)),
                  ("65-byte uncompressed secp256k1 key (0x04)", bytes([0x04]) + bytes(64)),
                  ("66-byte BIP-Schnorr-secp521r1 key without prefix (0x09)", bytes([0x09]) + bytes(65))):
    t, verdict = wayscript_key(key)
    print("%s -> t = 0x%02x: %s" % (name, t, verdict))
