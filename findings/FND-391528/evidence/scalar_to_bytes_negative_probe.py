import sys
sys.path.insert(0,'/src/bip-schnorr-secp521r1')
import reference as r
print('optimize', sys.flags.optimize)
G=r.G
def t(label,f):
    try: print(label,'->',f())
    except BaseException as e: print(label,'-> raises',type(e).__name__)
# range of s for which a 66-byte array comes back
t('s=-4*2**520 - 1', lambda: r.scalar_to_bytes(-4*2**520-1).hex()[:6])
t('s=-4*2**520', lambda: r.scalar_to_bytes(-4*2**520).hex()[:6])
t('s=60*2**520 - 1', lambda: r.scalar_to_bytes(60*2**520-1).hex()[:6])
t('s=60*2**520', lambda: r.scalar_to_bytes(60*2**520).hex()[:6])
# negative s with s>>520 == -2 gives header 8, a public key header
s=-2**521 + r.x(G)
enc=r.scalar_to_bytes(s)
print('header for s=-2^521+x(G):', hex(enc[0]))
print('scalar_to_bytes(-2^521+x(G)) == point_to_bytes(G):', enc==r.point_to_bytes(G))
print('point_from_bytes(enc) == G:', r.point_from_bytes(enc)==G)
print('scalar_from_bytes_checked(enc):', r.scalar_from_bytes_checked(enc))
ok=0
for j in range(40):
    e=r.scalar_to_bytes(-2**521+j)
    if r.point_from_bytes(e) is not None: ok+=1
print('s=-2^521+j, j=0..39: point_from_bytes accepts', ok, 'of 40')
# all headers reachable
hs=set()
for k in range(-4,60):
    hs.add(r.scalar_to_bytes(k*2**520+5)[0])
print('headers for k=-4..59:', sorted(hex(h) for h in hs)[:8], '...', len(hs))
# headers that fall in the valid public-key range 8..11
print('k with header 8..11:', [k for k in range(-4,60) if 8<=r.scalar_to_bytes(k*2**520+5)[0]<=11])
