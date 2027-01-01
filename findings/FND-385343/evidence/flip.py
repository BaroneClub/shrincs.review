# One bit flip in a Huffman-coded block of UXMSS state counters (state.md L192-193).
import random, gzip, zlib, heapq
random.seed(7)
N=256
ctr=[random.choice([0,0,1,1,2,2,3,4]) for _ in range(N)]
# canonical Huffman over symbols 0..256 with frequencies from a "typical" distribution (L190)
freq={s:1 for s in range(257)}; freq.update({0:400,1:300,2:200,3:60,4:30})
h=[[f,[s,'']] for s,f in freq.items()]; heapq.heapify(h)
while len(h)>1:
    a=heapq.heappop(h); b=heapq.heappop(h)
    for p in a[1:]: p[1]='0'+p[1]
    for p in b[1:]: p[1]='1'+p[1]
    heapq.heappush(h,[a[0]+b[0]]+a[1:]+b[1:])
code={s:c for s,c in h[0][1:]}; dec={c:s for s,c in code.items()}
bits=''.join(code[c] for c in ctr)
def decode(b):
    out=[];cur=''
    for x in b:
        cur+=x
        if cur in dec: out.append(dec[cur]); cur=''
    return out
assert decode(bits)==ctr
worst=None
lowered_counts=[]
for i in range(len(bits)):
    fb=bits[:i]+('1' if bits[i]=='0' else '0')+bits[i+1:]
    d=decode(fb)[:N]
    d+= [0]*(N-len(d))
    low=[k for k in range(N) if d[k]<ctr[k]]
    lowered_counts.append(len(low))
    if worst is None or len(low)>worst[1]: worst=(i,len(low))
print("block: %d counters, %d Huffman bits"%(N,len(bits)))
print("flips tried:",len(bits))
print("flips that lower >=1 counter (reuse risk): %d"%sum(1 for x in lowered_counts if x>0))
print("flips that lower >=10 counters: %d"%sum(1 for x in lowered_counts if x>=10))
print("worst single flip: bit %d lowers %d of %d counters"%(worst+(N,)))
# same for raw 1-byte array
raw=bytes(ctr); lr=[]
for i in range(len(raw)*8):
    b=bytearray(raw); b[i//8]^=1<<(i%8)
    lr.append(sum(1 for k in range(N) if b[k]<ctr[k]))
print("raw 1-byte array: max counters lowered by one flip: %d"%max(lr))
# gzip: CRC32 check
gz=bytearray(gzip.compress(raw)); gz[15]^=1
try: gzip.decompress(bytes(gz)); print("gzip flip: accepted")
except Exception as e: print("gzip flip: rejected (%s)"%type(e).__name__)
# raw deflate (no CRC), as a lean implementation might store
df=bytearray(zlib.compress(raw)[2:-4]); hits=0; tot=0
for i in range(len(df)*8):
    b=bytearray(df); b[i//8]^=1<<(i%8); tot+=1
    try:
        o=zlib.decompressobj(-15).decompress(bytes(b))[:N]
        if len(o)==N and any(o[k]<ctr[k] for k in range(N)): hits+=1
    except Exception: pass
print("raw deflate (no CRC): %d of %d single flips decode to a full block with a lowered counter"%(hits,tot))
