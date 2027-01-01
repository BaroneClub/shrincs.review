#!/usr/bin/env python3
"""Pre-hashing without domain separation, as bip-schnorr-secp521r1.md (pin
4e6529a7) leaves it after dropping BIP340's "Domain Separation" section.

An application follows the BIP's advice ("Pre-hashing is recommended ... in
applications that deal with large messages", L516) in the plain way: it signs
SHA256(document) with the pinned default Sign. A caller who may choose the
document obtains a signature that Verify accepts on a Wayscript signature
message m = hash_TapSighash(0x01 || msg) (bip-wayscript.md L227-228), because
the preimage of a tagged hash is itself a byte string. The two methods that
BIP340 recommends (bip-0340.mediawiki L255-258) both stop this.

Usage: python3 -I prehash_cross_context.py /path/to/bip-schnorr-secp521r1
"""
import hashlib, importlib.util, os, sys
refdir = sys.argv[1]
spec = importlib.util.spec_from_file_location("reference", os.path.join(refdir, "reference.py"))
ref = importlib.util.module_from_spec(spec); spec.loader.exec_module(ref)

def rnd(name, l): return hashlib.shake_256(("m3-2/" + name).encode()).digest(l)

d = ref.int_from_bytes(rnd("secret key", 66)) % 2**521
sk = ref.scalar_to_bytes(d); pk = ref.schnorr_pubkey_gen(sk)

# The Bitcoin side: some Wayscript signature message. Its fields do not matter
# here; any byte string stands for "msg" of bip-wayscript.md L229.
wayscript_msg = rnd("fields of a Wayscript signature message", 250)
m = ref.tagged_hash("TapSighash", b"\x01" + wayscript_msg)          # what OP_CHECKSIG verifies (L228)

# The other application: signs documents, pre-hashed with plain SHA256.
def app_sign_plain_prehash(document: bytes) -> bytes:
    return ref.schnorr_sign(hashlib.sha256(document).digest(), sk, rnd("aux", 32))

tag = hashlib.sha256(b"TapSighash").digest()
document = tag + tag + b"\x01" + wayscript_msg                        # chosen by the caller
sig = app_sign_plain_prehash(document)
print("plain SHA256 pre-hash : document is %d bytes; signature verifies on the Wayscript message m: %s"
      % (len(document), ref.schnorr_verify(m, pk, sig)))

# An application that signs short messages as they are (no pre-hash) and lets the caller choose them.
sig_raw = ref.schnorr_sign(m, sk, rnd("aux 2", 32))
print("no pre-hash, 32-byte caller-chosen message: verifies on m:", ref.schnorr_verify(m, pk, sig_raw))

# BIP340's first method: pre-hash with hash_name, name unique to the context.
def app_sign_tagged_prehash(document: bytes) -> bytes:
    return ref.schnorr_sign(ref.tagged_hash("foo-app/signed-bar", document), sk, rnd("aux 3", 32))
print("BIP340 method 1 (tagged pre-hash): verifies on m:", ref.schnorr_verify(m, pk, app_sign_tagged_prehash(document)))

# BIP340's second method: a 33-byte context prefix, so the message is never 32 bytes long.
def app_sign_prefixed(message: bytes) -> bytes:
    return ref.schnorr_sign(b"foo-app/signed-bar".ljust(33, b"\x00") + message, sk, rnd("aux 4", 32))
print("BIP340 method 2 (33-byte prefix)  : verifies on m:", ref.schnorr_verify(m, pk, app_sign_prefixed(m)))
