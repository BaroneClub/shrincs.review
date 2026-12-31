# Trace of bip-wayscript.md L155-199 for pubkey [0x01] with empty and non-empty sig, OP_CHECKSIG; contrast BIP342 L92-94 (1-byte key = unknown type).
import sys, re
md = open(sys.argv[1]).read().split('\n'); rows = {}
for ln in md[121:127]:
    c=[x.strip() for x in ln.split('|')]
    if len(c) > 5 and c[2].startswith('`0x'): rows[int(c[2].strip('`'),16)] = (int(c[3]), int(c[4]) if c[4] != 'variable' else None, re.match(r'\d+', c[5]).group(0) if c[5][0].isdigit() else c[5])
DEF = sum(rows)
def wayscript(pubkey, sig, budget):
    tr = []
    if not pubkey: return tr + ['1: fail (empty pubkey)']
    t, kd = pubkey[0], pubkey[1:]; tr.append('1: pass')
    defined = t != 0 and (t & ~DEF) == 0
    if sig:
        cost = sum(int(rows[b][2]) for b in rows if t & b) if defined else 0
        budget -= cost; tr.append('2: charge %d, budget %d' % (cost, budget))
        if budget < 0: return tr + ['2: fail']
    else: tr.append('2: skip (sig empty)')
    if defined and sig:
        exp = sum(rows[b][0] for b in rows if t & b)
        if len(kd) != exp: return tr + ['3: fail (key_data %d != %d)' % (len(kd), exp)]
    else: tr.append('3: skip')
    if not defined and sig: return tr + ['4: unknown type, success']
    tr.append('4: skip')
    return tr + ['5: ' + ('push 0x01' if sig else 'failed check, push empty vector')]
def bip342(pubkey, sig):
    if not pubkey: return 'fail'
    if len(pubkey) == 32: return 'BIP340 verify'
    return 'unknown type: ' + ('success, push 0x01' if sig else 'push empty vector')
for sig in (b'', bytes(64) + b'\x01'):
    print("sig %2d B | Wayscript:" % len(sig), ' ; '.join(wayscript(b'\x01', sig, 1000)), "| BIP342 1-byte key:", bip342(b'\x01', sig))
