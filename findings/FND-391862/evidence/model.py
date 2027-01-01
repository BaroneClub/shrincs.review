# my own model of hash_TapLeaf(v || compact_size(|s|) || s) framing; NOT pinned code.
import hashlib, struct
def cs(n):
    if n<253: return bytes([n])
    if n<=0xffff: return b'\xfd'+struct.pack('<H',n)
    if n<=0xffffffff: return b'\xfe'+struct.pack('<I',n)
    return b'\xff'+struct.pack('<Q',n)
def th(tag,m):
    t=hashlib.sha256(tag).digest(); return hashlib.sha256(t+t+m).digest()
def leaf(v,s,enc): return th(b'TapLeaf',bytes([v])+enc(len(s))+s)
mut={
 'one-byte length (len & 0xff)': lambda n: bytes([n&0xff]),
 'threshold at 252 (>=252 -> 0xfd)': lambda n: cs(n) if n!=252 else b'\xfd'+struct.pack('<H',n),
 'threshold at 65535 (>=65535 -> 0xfe)': lambda n: cs(n) if n!=65535 else b'\xfe'+struct.pack('<I',n),
 'no 0xfe form (65536+ as 0xfd, low 16 bits)': lambda n: cs(n) if n<65536 else b'\xfd'+struct.pack('<H',n&0xffff),
}
for n in (0,1,75,252,253,254,65535,65536):
    print(f'|s|={n:6d} compact_size={cs(n).hex()}')
lens=list(range(0,70001))
for name,f in mut.items():
    diff=[n for n in lens if f(n)!=cs(n)]
    lo=diff[0] if diff else None
    print(f'{name:45s} differs from the text at {len(diff):6d} of {len(lens)} lengths; lowest {lo}; in 0..179: {sum(1 for n in diff if n<=179)}; in 0..252: {sum(1 for n in diff if n<=252)}')
# leaf hash actually changes (not only the prefix)
s252=bytes(252); s253=bytes(253)
print('leaf hash differs under one-byte mutant: |s|=252',leaf(0xc2,s252,mut['one-byte length (len & 0xff)'])!=leaf(0xc2,s252,cs),' |s|=253',leaf(0xc2,s253,mut['one-byte length (len & 0xff)'])!=leaf(0xc2,s253,cs))
