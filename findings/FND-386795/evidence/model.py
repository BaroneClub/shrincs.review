# my own model (not pinned code) of sha_scriptpubkeys framing in bip-wayscript.md L251 / BIP341 L109:
# SHA256 of all spent outputs' scriptPubKeys "serialized as script inside CTxOut" = CompactSize(len) || script, per input in order
import hashlib
def cs(n):
    return bytes([n]) if n<253 else b'\xfd'+n.to_bytes(2,'little') if n<=0xffff else b'\xfe'+n.to_bytes(4,'little')
def sha(spks, frame): return hashlib.sha256(b''.join(frame(s) for s in spks)).hexdigest()
correct=lambda s: cs(len(s))+s
mut_one_byte=lambda s: bytes([len(s)&0xff])+s      # mutant A: always a one-byte length
mut_none=lambda s: s                                # mutant B: no length prefix
P2MR=bytes([0x52,0x20])+bytes(32); P2TR=bytes([0x51,0x20])+bytes(32); P2A=bytes([0x51,0x02,0x4e,0x73])
print("P2MR framing:",correct(P2MR)[:3].hex(),"len",len(correct(P2MR)),"(0x22 = 34)")
print("252-byte script framing:",correct(bytes(252))[:2].hex(),"total",len(correct(bytes(252))),"; 253-byte:",correct(bytes(253))[:4].hex(),"total",len(correct(bytes(253))))
# every spent-output family the Test Vectors list names (P2MR, P2TR, P2A) plus P2WPKH, P2WSH, P2SH: lengths
fams={"P2MR":P2MR,"P2TR":P2TR,"P2A":P2A,"P2WPKH":bytes(22),"P2WSH":bytes(34),"P2SH":bytes(23)}
same=all(sha([P2MR,s],correct)==sha([P2MR,s],mut_one_byte) for s in fams.values())
print("named families: mutant A (one-byte length) gives the same sha_scriptpubkeys as the text:",same)
print("mutant B (no length) differs on the same cases:",not any(sha([P2MR,s],correct)==sha([P2MR,s],mut_none) for s in fams.values()))
# co-input scriptPubKey length sweep 0..10000 (bare script, consensus limit 10,000 bytes to execute)
eq=[n for n in range(0,10001) if sha([P2MR,bytes(n)],correct)==sha([P2MR,bytes(n)],mut_one_byte)]
print("lengths 0..10000 where mutant A equals the text:",len(eq),"; first length where it differs:",min(set(range(10001))-set(eq)),"; equal lengths are exactly 0..252:",eq==list(range(253)) or [e for e in eq if e<253]==list(range(253)))
print("equal lengths above 252 (256 wrap, len & 0xff equal to the CompactSize byte is impossible):",[n for n in eq if n>252][:5])
