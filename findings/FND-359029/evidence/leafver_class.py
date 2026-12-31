# My own classification: can byte b be the FIRST opcode of a P2WSH witnessScript that executes successfully
# (legacy/segwit-v0 rules, any initial witness stack allowed, altstack empty, no open IF)?
always_fail = {0x50, 0x62, 0x65, 0x66, 0x6a, 0x89, 0x8a} | set(range(0xba, 0x100))   # reserved/VER/VERIF/VERNOTIF/RETURN/RESERVED1-2/undefined (0xba+ in v0)
disabled = {0x7e, 0x7f, 0x80, 0x81, 0x83, 0x84, 0x85, 0x86, 0x8d, 0x8e, 0x95, 0x96, 0x97, 0x98, 0x99}
context_fail = {0x67: 'OP_ELSE without IF', 0x68: 'OP_ENDIF without IF', 0x6c: 'OP_FROMALTSTACK with empty altstack'}
def valid_first(b): return not (b in always_fail or b in disabled or b in context_fail)
# sanity: rebuild BIP341's even list (v and v|1 both not valid first; v != 0x50)
bip341 = sorted(v for v in range(0, 256, 2) if v != 0x50 and not valid_first(v) and not valid_first(v | 1))
exp341 = sorted(set(range(0xc0, 0x100, 2)) | {0x66, 0x7e, 0x80, 0x84, 0x96, 0x98, 0xba, 0xbc, 0xbe})
print('BIP341 even list reproduced:', bip341 == exp341, len(bip341))
mine = {b for b in range(256) if not valid_first(b)} - {0x50, 0xc0, 0xc1}
bip = set(range(0xc2, 0x100)) | set(range(0xba, 0xc0)) | {0x62} | set(range(0x65, 0x69)) | {0x6a} | set(range(0x7e, 0x82)) | set(range(0x83, 0x87)) | {0x89, 0x8a, 0x8d, 0x8e} | set(range(0x95, 0x9a))
print('waystone list size', len(bip), 'my set size', len(mine))
print('in my set, not in L264 list:', [hex(b) for b in sorted(mine - bip)])
print('in L264 list, not in my set:', [hex(b) for b in sorted(bip - mine)])
# without the context rule for 0x6c
print('BIP341 list unaffected by 0x6c:', all((v not in (0x6c,)) for v in exp341), '(0x6d valid first ->', valid_first(0x6d), ')')
