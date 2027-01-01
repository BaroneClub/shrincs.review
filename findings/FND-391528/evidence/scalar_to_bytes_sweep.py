import sys
sys.path.insert(0,'/src/bip-schnorr-secp521r1')
import reference as r
print('optimize', sys.flags.optimize)
res={}
for k in range(-4,70):
    s=k*2**520+5
    try:
        enc=r.scalar_to_bytes(s)
        d=r.scalar_from_bytes_checked(enc)
        res[k]=('hdr',hex(enc[0]),'decodes' if d is not None else 'rejected')
    except Exception as e:
        res[k]=('raises',type(e).__name__)
import collections
print('decodes to some scalar:',[k for k,v in res.items() if v[-1]=='decodes'])
print('raises:',[k for k,v in res.items() if v[0]=='raises'][:3],'...',len([k for k,v in res.items() if v[0]=='raises']),'values of k, types',set(v[1] for v in res.values() if v[0]=='raises'))
print('k=-1..3:',[res[k] for k in (-1,0,1,2,3)])
print('alias check: any out-of-range s whose encoding decodes to a different scalar:', [k for k in res if k not in (0,1) and res[k][-1]=='decodes'])
