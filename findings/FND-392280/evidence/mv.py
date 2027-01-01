import sys
sys.path.insert(0, sys.argv[1])
import reference as r
# B: xsha256 length prefix
raw = bytes(range(8))
a = r.xsha256('T', raw, 32); b = r.xsha256('T', memoryview(raw).cast('I'), 32)
print("B xsha256 bytes vs memoryview('I') same bytes equal?", a == b)
# B2: 132-byte buffer with 66 uint16 items, header item 16 (little endian 0x10 0x00)
d = 12345
buf = bytearray(132)
buf[0] = 16                       # item 0 = 16 on little-endian
buf[66:132] = r.int_to_bytes(d, 66)   # raw bytes 2..131 -> int value d (leading zeros)
mv = memoryview(bytes(buf)).cast('H')
print("B2 len(mv) =", len(mv), "nbytes =", mv.nbytes)
try:
    print("B2 seckey_to_int(132-byte buffer) =", r.seckey_to_int(mv), "(expected ValueError)")
except Exception as e:
    print("B2 seckey_to_int raised", type(e).__name__, e)
pk = r.schnorr_pubkey_gen(r.scalar_to_bytes(d))
print("B2 pubkey_gen(132-byte buffer) == pubkey_gen(canonical)?", r.schnorr_pubkey_gen(mv) == pk)
sig = r.schnorr_sign(b'msg', mv, bytes(32))
print("B2 sign with 132-byte buffer ok, verifies under canonical pk:", r.schnorr_verify(b'msg', pk, sig))
# pubkey as 132-byte buffer
pb = bytearray(132); pb[0] = pk[0]; pb[67:132] = pk[1:66]
pmv = memoryview(bytes(pb)).cast('H')
print("B2 verify(msg, 132-byte pubkey buffer, sig) =", r.schnorr_verify(b'msg', pmv, sig), "(expected ValueError: 66-byte array)")
# sig: 262 bytes cast to 'H' has len 131
sb = bytearray(262); sb[0] = sig[0]; sb[132:262] = sig[1:131]
smv = memoryview(bytes(sb)).cast('H')
try:
    print("B2 verify(msg, pk, 262-byte sig buffer) =", r.schnorr_verify(b'msg', pk, smv), "(expected ValueError: 131-byte array)")
except Exception as e:
    print("B2 verify(msg, pk, 262-byte sig buffer) raised", type(e).__name__, "(expected ValueError: 131-byte array)")
# contrast: plain bytes of the same 132 bytes
try: r.seckey_to_int(bytes(buf))
except ValueError as e: print("contrast: same 132 bytes as bytes ->", e)
try: r.schnorr_verify(b'msg', bytes(pb), sig)
except ValueError as e: print("contrast: 132-byte pubkey as bytes ->", e)
