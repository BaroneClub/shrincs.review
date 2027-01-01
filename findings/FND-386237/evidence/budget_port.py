#!/usr/bin/env python3
"""L91-p2mr-budget-port: a tapscript that is valid in a P2TR script-path spend fails the
BIP342 sigops budget when the same tree is moved, unmodified, into a BIP360 P2MR output.
BIP360 L239: P2MR leaf 0xc0 scripts run 'according to the script rules specified in BIP 342'.
BIP342 L130: budget = 50 + serialized size of the input's witness; each executed signature
opcode with a non-empty signature subtracts 50; below zero -> fail immediately.
Real BIP340 signatures (bip-0340/reference.py from the pinned commit) and a BIP341/342
signature message are used so the P2TR spend is fully valid, not just within budget."""
import hashlib, struct, sys
sys.path.insert(0, __import__('os').path.dirname(__file__))
from bip340_reference import pubkey_gen, schnorr_sign, schnorr_verify, tagged_hash

def cs(n):
    if n < 0xfd: return bytes([n])
    if n <= 0xffff: return b'\xfd' + n.to_bytes(2, 'little')
    return b'\xfe' + n.to_bytes(4, 'little')
def ser(b): return cs(len(b)) + b
def sha(b): return hashlib.sha256(b).digest()
def leafhash(v, s): return tagged_hash("TapLeaf", bytes([v]) + ser(s))
def branch(a, b): return tagged_hash("TapBranch", min(a, b) + max(a, b))
def witness_size(stack): return len(cs(len(stack)) + b''.join(ser(e) for e in stack))

OP_DUP, OP_CHECKSIG, OP_CHECKSIGVERIFY = 0x76, 0xac, 0xad
def run_tapscript(script, stack, budget, msg):
    """Minimal BIP342 interpreter for push32 / OP_DUP / OP_CHECKSIG(VERIFY)."""
    i = 0; st = list(stack)
    while i < len(script):
        op = script[i]; i += 1
        if op == 0x20: st.append(script[i:i+32]); i += 32
        elif op == OP_DUP: st.append(st[-1])
        elif op in (OP_CHECKSIG, OP_CHECKSIGVERIFY):
            pk = st.pop(); sig = st.pop()
            if sig:
                budget -= 50
                if budget < 0: return False, "sigops budget exceeded (BIP342 L130)"
                ok = schnorr_verify(msg, pk, sig)
                if not ok: return False, "signature invalid"
            else: ok = False
            if op == OP_CHECKSIGVERIFY:
                if not ok: return False, "CHECKSIGVERIFY failed"
            else: st.append(b'\x01' if ok else b'')
        else: return False, "unsupported op"
    return (len(st) == 1 and st[0] == b'\x01'), ("ok" if len(st) == 1 and st[0] == b'\x01' else "bad final stack")

def sigmsg(spk, amount, leaf_h):
    # BIP341 SigMsg, SIGHASH_DEFAULT, one input, one output, ext_flag=1 (BIP342 extension)
    version = struct.pack('<i', 2); locktime = struct.pack('<I', 0)
    prevout = b'\x11' * 32 + struct.pack('<I', 0); seq = struct.pack('<I', 0xfffffffd)
    out = struct.pack('<q', amount - 1000) + ser(bytes([0x00, 0x14]) + b'\x22' * 20)
    m = bytes([0x00]) + version + locktime
    m += sha(prevout) + sha(struct.pack('<q', amount)) + sha(ser(spk)) + sha(seq) + sha(out)
    m += bytes([1 * 2 + 0])           # spend_type: ext_flag=1, no annex
    m += struct.pack('<I', 0)         # input_index
    m += leaf_h + bytes([0x00]) + struct.pack('<I', 0xffffffff)
    return tagged_hash("TapSighash", bytes([0x00]) + m)

sk = sha(b'L91-p2mr-budget-port/key')
pk = pubkey_gen(sk)
internal = pubkey_gen(sha(b'L91-p2mr-budget-port/internal'))

def tweak_out(internal_x, root):
    # P2TR output key Q = P + tH(P||root)G ; only its x coordinate and parity matter here
    from bip340_reference import lift_x, point_mul, point_add, G, x, has_even_y, int_from_bytes, bytes_from_int
    P = lift_x(int_from_bytes(internal_x)); t = int_from_bytes(tagged_hash("TapTweak", internal_x + root))
    Q = point_add(P, point_mul(G, t)); return bytes_from_int(x(Q)), 0 if has_even_y(Q) else 1

def demo(k, m):
    script = bytes([OP_DUP, 0x20]) + pk + bytes([OP_CHECKSIGVERIFY])
    script = script * k + bytes([0x20]) + pk + bytes([OP_CHECKSIG])
    lh = leafhash(0xc0, script)
    path = [sha(b'sib%d' % j) for j in range(m)]
    root = lh
    for e in path: root = branch(root, e)
    rows = []
    # P2TR
    qx, parity = tweak_out(internal, root)
    spk_tr = bytes([0x51, 0x20]) + qx
    sig = schnorr_sign(sigmsg(spk_tr, 100000, lh), sk, bytes(32))
    cb_tr = bytes([0xc0 | parity]) + internal + b''.join(path)
    w_tr = [sig, script, cb_tr]
    b_tr = 50 + witness_size(w_tr)
    rows.append(("P2TR", len(cb_tr), witness_size(w_tr), b_tr) + run_tapscript(script, [sig], b_tr, sigmsg(spk_tr, 100000, lh)))
    # BIP360 P2MR: same leaf, same tree, control byte 0xc1 (L153, L230)
    spk_mr = bytes([0x52, 0x20]) + root
    sig2 = schnorr_sign(sigmsg(spk_mr, 100000, lh), sk, bytes(32))
    cb_mr = bytes([0xc1]) + b''.join(path)
    # check the BIP360 Merkle path reproduces q (L231-238)
    k_ = leafhash(cb_mr[0] & 0xfe, script)
    for j in range(m): k_ = branch(k_, cb_mr[1+32*j:33+32*j])
    assert k_ == root
    w_mr = [sig2, script, cb_mr]
    b_mr = 50 + witness_size(w_mr)
    rows.append(("P2MR", len(cb_mr), witness_size(w_mr), b_mr) + run_tapscript(script, [sig2], b_mr, sigmsg(spk_mr, 100000, lh)))
    return script, rows

print("pk", pk.hex())
for m in (0, 1, 7):
    for k in range(6, 11):
        script, rows = demo(k, m)
        sigops = k + 1
        line = f"m={m} k={k} script_len={len(script)} sigops={sigops} need={50*sigops}"
        for name, cbl, ws, b, ok, why in rows:
            line += f" | {name}: cb={cbl} witness={ws} budget={b} -> {'VALID' if ok else 'FAIL'} ({why})"
        flag = "  <== valid in P2TR, fails in P2MR" if rows[0][4] and not rows[1][4] else ""
        print(line + flag)
