# Compare the witness shape of a BIP 341 script-path spend (leaf version 0xc2)
# with a Waystone P2MR spend, using the Python snippets of the pinned files.
import hashlib, re, subprocess
# secp256k1 helpers required by the BIP 341 snippets (written for this check).
p = 2**256 - 2**32 - 977
SECP256K1_ORDER = n = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
G = (0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798,
     0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8)
def x(P): return P[0]
def has_even_y(P): return P[1] % 2 == 0
def point_add(P1, P2):
    if P1 is None: return P2
    if P2 is None: return P1
    if P1[0] == P2[0] and P1[1] != P2[1]: return None
    if P1 == P2: lam = 3 * P1[0] * P1[0] * pow(2 * P1[1], p - 2, p) % p
    else: lam = (P2[1] - P1[1]) * pow(P2[0] - P1[0], p - 2, p) % p
    x3 = (lam * lam - P1[0] - P2[0]) % p
    return (x3, (lam * (P1[0] - x3) - P1[1]) % p)
def point_mul(P, k):
    R = None
    for i in range(256):
        if (k >> i) & 1: R = point_add(R, P)
        P = point_add(P, P)
    return R
def lift_x(xx):
    if xx >= p: return None
    c = (pow(xx, 3, p) + 7) % p
    y = pow(c, (p + 1) // 4, p)
    if pow(y, 2, p) != c: return None
    return (xx, y if y % 2 == 0 else p - y)
def int_from_bytes(b): return int.from_bytes(b, 'big')
def bytes_from_int(i): return i.to_bytes(32, 'big')
def tagged_hash(tag, msg):
    th = hashlib.sha256(tag.encode()).digest()
    return hashlib.sha256(th + th + msg).digest()
def cs(k): return bytes([k]) if k < 253 else b'\xfd' + k.to_bytes(2, 'little')
def ser_script(s): return cs(len(s)) + s

def blocks(path, pat):
    return '\n'.join(re.findall(pat, open(path).read(), re.S))
bip341 = blocks('bip-0341.mediawiki', r'<source lang="python">\n(.*?)</source>')
bipws = blocks('bip-waystone.md', r'```python\n(.*?)```')
ns341 = dict(globals()); exec(bip341, ns341)
nsws = {'hashlib': hashlib, 'ser_script': ser_script}; exec(bipws, nsws)
for f in ('bip-0341.mediawiki', 'bip-waystone.md'):
    print(f, 'blob', subprocess.run(['sh', '-c', f'printf "blob %s\\0" $(wc -c < {f}) | cat - {f} | sha1sum'],
          capture_output=True, text=True).stdout.split()[0])

# BIP 341 script-path validation (L66-80) for a P2TR output, written for this check.
def p2tr_script_path(spk, w):
    w = list(w)
    if len(w) >= 2 and w[-1][:1] == b'\x50': w.pop()
    s, c = w[-2], w[-1]
    if len(c) < 33 or len(c) > 33 + 128 * 32 or (len(c) - 33) % 32: return 'fail: control size'
    P = lift_x(int_from_bytes(c[1:33])); v = c[0] & 0xfe
    k = tagged_hash('TapLeaf', bytes([v]) + ser_script(s))
    for j in range((len(c) - 33) // 32):
        e = c[33 + 32 * j:65 + 32 * j]
        k = tagged_hash('TapBranch', min(k, e) + max(k, e))
    t = int_from_bytes(tagged_hash('TapTweak', c[1:33] + k))
    Q = point_add(P, point_mul(G, t))
    if x(Q) != int_from_bytes(spk[2:]) or (Q[1] & 1) != (c[0] & 1): return 'fail: commitment'
    return 'tapscript' if v == 0xc0 else 'succeed (unknown leaf version 0x%02x)' % v

NUMS = bytes.fromhex('50929b74c1a04954b78b4b6035e97a5e078a5a0f28ec96d547bfee9ace803ac0')
S = b'\x51'  # OP_TRUE leaf script
rows = []
for depth in range(0, 4):
    # P2TR: leaf (0xc2, S) at depth `depth`, siblings are Tapscript leaves
    tr = (0xc2, S)
    for d in range(depth): tr = [tr, (0xc0, bytes([0x52 + d, 0x75, 0x51]))]
    for r in range(64):  # internal key H + rG (BIP 341 L157), first one giving even parity
        ik = bytes_from_int(x(point_add(lift_x(int_from_bytes(NUMS)), point_mul(G, r)))) if r else NUMS
        spk_tr = ns341['taproot_output_script'](ik, tr)
        w_tr = ns341['taproot_sign_script'](ik, tr, 0, [])
        if w_tr[-1][0] == 0xc2: break
    # P2MR: leaf (0xc2, S) at depth depth+1
    mr = (0xc2, S)
    for d in range(depth + 1): mr = [mr, (0xc2, bytes([0x52 + d, 0x75, 0x51]))]
    spk_mr = nsws['p2mr_output_script'](mr)
    w_mr = nsws['p2mr_sign_script'](mr, 0, [])
    rows.append((depth, r, spk_tr[:2].hex(), len(w_tr), len(w_tr[-1]), hex(w_tr[-1][0]),
                 p2tr_script_path(spk_tr, w_tr), spk_mr[:2].hex(), len(w_mr), len(w_mr[-1]), hex(w_mr[-1][0])))
print('depth_tr | r | spk_tr | items_tr | len(c)_tr | c0_tr | BIP341 validation | spk_mr | items_mr | len(c)_mr | c0_mr')
for r in rows: print(' | '.join(map(str, r)))
same = all(r[4] == r[9] and r[5] == r[10] and r[3] == r[8] for r in rows)
print('witness shape identical (item count, control length, control byte) for all depths:', same)
