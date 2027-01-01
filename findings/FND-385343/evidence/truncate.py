# Demonstrates: a compressed UXMSS counter block (state.md L188-195) cut short
# decodes without error under a streaming zlib decoder, and the guide gives no
# rule for the key count, so a reader that fills absent keys with the sparse
# default 0 (state.md L131) reports used keys as fresh.
import zlib, gzip, random
random.seed(1)
n = 4096
ctr = bytes(random.choice([0,0,0,1,1,2,3]) for _ in range(n))  # 1-byte counters, L19
blob = gzip.compress(ctr)
print("counters", n, "compressed", len(blob))
for cut in (len(blob)-8, len(blob)//2):
    t = blob[:cut]
    try:
        gzip.decompress(t); print("gzip.decompress cut", cut, "-> no error")
    except Exception as e:
        print("gzip.decompress cut", cut, "->", type(e).__name__, e)
    d = zlib.decompressobj(16+zlib.MAX_WBITS)
    out = d.decompress(t)
    print("zlib.decompressobj cut", cut, "-> no exception, got", len(out), "of", n, "counters, eof =", d.eof)
    filled = out + bytes(n-len(out))  # absent keys default to 0 (sparse zero leaf, L131)
    used_as_fresh = sum(1 for i in range(len(out), n) if ctr[i] > 0)
    print("   keys with counter>0 now read as 0:", used_as_fresh)
# Huffman padding: code 0->'0', 1->'10', 2->'110', 3->'111'; byte-align with zero bits
code = {0:'0',1:'10',2:'110',3:'111'}
vals=[1,2,1]
bits=''.join(code[v] for v in vals); pad=(-len(bits))%8; bits_p=bits+'0'*pad
def dec(b):
    inv={v:k for k,v in code.items()}; out=[];cur=''
    for c in b:
        cur+=c
        if cur in inv: out.append(inv[cur]);cur=''
    return out
print("huffman", vals, "bits", len(bits), "pad", pad, "-> decodes to", dec(bits_p))
