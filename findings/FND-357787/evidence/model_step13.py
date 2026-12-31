# Own model of bip-wayscript.md L150-207 for key type t=0x01 (secp256k1 only), transcribed from the spec text.
# Not the pinned code: the pin is a prose BIP, there is no implementation (Reference Implementation section says TK).
def cs(n): return 1 if n<253 else 3 if n<=0xffff else 5
def witness_size(elems): return cs(len(elems))+sum(cs(len(e))+len(e) for e in elems)  # omits script and control block: lower bound
HT={1,2,3,0x81,0x82,0x83}
def checksig(sig, pubkey, other_elems):
    stack=[sig]+other_elems  # initial-stack check
    for e in stack:
        if len(e)>6000: return 'fail: initial stack element > 6000 (L2 bullet 1)'
    budget=witness_size([sig,pubkey]+other_elems)
    if len(pubkey)==0: return 'fail 1.1'
    t=pubkey[0]; kd=pubkey[1:]
    if len(sig)==0: return 'empty sig: push empty, no budget, no verify (1.5)'
    budget-=50 if t==1 else 0
    if budget<0: return 'fail 1.2 budget'
    if len(kd)!=32: return 'fail 1.3 key_data length'
    ht=sig[-1]; body=sig[:-1]
    if ht not in HT: return 'fail 1.3 hash_type'
    if len(body)<64 or len(body)>64: return 'fail 1.3 sig_body length (%s)'%('short' if len(body)<64 else 'long')
    return 'reach BIP340 verify'
pk=bytes([1])+bytes(32)
import collections
for L in (0,1,64,65,66,520,521,6000,6001):
    print(L, checksig(bytes([1])*L, pk, [b'\x00'*64]))
# sweep: with valid hash type 0x01
c=collections.Counter(checksig(bytes(L-1)+b'\x01', pk, []) for L in range(1,6001))
print(c)
# the 6000-byte case: exempt from large-element check because only OP_CHECKSIG consumes it; budget margin
s=bytes(5999)+b'\x01'
print('budget at start', witness_size([s,pk]), 'after cost', witness_size([s,pk])-50)
# with last byte not a hash type
print(checksig(bytes(6000), pk, []))
# BIP342 analogue for comparison: BIP342 fails when len not in (64,65)
