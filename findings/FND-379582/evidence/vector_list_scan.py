# Own scan of the pinned bip-wayscript.md (blob bbe36819) plus a tiny model of step 1 of the signature opcodes.
import re
P='/home/redbeard/Work/SHRINCS/src-cache/ext-waystone-pr1-wayscript/bip-wayscript.md'
L=open(P,encoding='utf-8').read().split('\n')
print('line 155:',L[154].strip())
items=[(i+1,l) for i,l in enumerate(L) if 306<=i+1<=313]
print('required items (L306-313):',len(items))
for n,l in items:
    hit=re.search(r'empty (public )?key|empty pubkey|zero-length (public )?key|no public key',l,re.I)
    print(n,'mentions an empty public key:',bool(hit))
# model: outcome of one OP_CHECKSIG for (pubkey, sig) with no budget/crypto; 'ok' = continues, 'fail' = script fails
def spec(pk,sig):
    if len(pk)==0: return 'fail'                      # L155
    if len(sig)==0: return 'push-empty'               # step 5, empty sig
    return 'ok' if pk[0] not in (1,2,3,0x40,0x41,0x42,0x43) else 'needs-verify'
def mutant(pk,sig):                                   # empty pubkey read as key type 0x00
    t=pk[0] if pk else 0
    if len(sig)==0: return 'push-empty'
    return 'ok' if t not in (1,2,3,0x40,0x41,0x42,0x43) else 'needs-verify'
pks=[b'']+[bytes([t]) for t in range(256)]
sigs=[b'',b'\x01']
diff=[(pk.hex(),sg.hex(),spec(pk,sg),mutant(pk,sg)) for pk in pks for sg in sigs if spec(pk,sg)!=mutant(pk,sg)]
print('cases compared:',len(pks)*len(sigs),'differences:',len(diff))
for d in diff: print(' pubkey=%r sig=%r spec=%s mutant=%s'%d)
