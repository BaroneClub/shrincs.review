# Model of bip-0342.mediawiki L86-103 (rules for signature opcodes) applied to Wayscript-typed keys.
# Shows: every Wayscript defined key (t||key_data) is "unknown public key type" under BIP342, so
# OP_CHECKSIG with ANY non-empty sig succeeds (no verification), i.e. a Wayscript leaf script
# committed at leaf version 0xc0 in a P2TR output is spendable by anyone who knows the script.
SIZES = {0x01:32, 0x02:66, 0x40:48}
def keylen(t): return 1 + sum(v for b,v in SIZES.items() if t & b)
def bip342_checksig(pubkey, sig, verify):
    if len(pubkey) == 0: return "FAIL"                     # L91
    if len(pubkey) == 32:                                   # L92-93
        if sig and not verify(pubkey, sig): return "FAIL"
    # else L94: unknown public key type, validation considered successful
    return "push 0x01" if sig else "push empty"            # L95-103
never = lambda pk, s: False   # a verifier that rejects everything: results show no verification happens
for t in (0x01,0x02,0x03,0x40,0x41,0x42,0x43):
    pk = bytes([t]) + b"\x11"*(keylen(t)-1)
    print(f"t=0x{t:02x} key {len(pk):3d} B  BIP342 class={'BIP340' if len(pk)==32 else 'unknown'}  CHECKSIG(sig=b'\\x00')-> {bip342_checksig(pk, b'\x00', never)}")
# control: the same 0x01 key without its type byte (32 B) is verified and the junk sig fails
print("control: 32-B x-only key, junk sig ->", bip342_checksig(b"\x11"*32, b"\x00", never))
