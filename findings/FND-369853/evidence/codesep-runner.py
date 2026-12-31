#!/usr/bin/env python3
"""Count OP_CODESEPARATOR positions in the pinned shared script vectors, and show
what a non-zero position would add. Read-only; nothing of the pinned project is built.

Run from a directory that holds the pinned files:
  src/test/data/pq_script_assets.json                    (git blob bbd10b27dfb115ee1d99ebb7a78e48ca36281e44)
  tf/test_framework/{messages,script,key,util}.py ...    (test framework of the same commit)
  tf/test_framework/crypto/shrincs.py                    (git blob 292e9629c2bab2ada4ba9607a247293ee7c7f3c8)
"""
import json
import sys

d = './src/'
sys.path.insert(0, './tf')
from test_framework.messages import CTransaction, CTxOut, from_hex          # noqa: E402
from test_framework.script import TaprootSignatureHash                       # noqa: E402
from test_framework.crypto.shrincs import shrincs_verify                     # noqa: E402

rows = json.load(open(d + 'pq_script_assets.json'))


def ops(script):
    """Yield (opcode_index, byte_offset, opcode) with push data skipped."""
    i = 0
    idx = 0
    while i < len(script):
        op = script[i]
        off = i
        i += 1
        if op <= 75:
            i += op
        elif op == 76:
            i += 1 + script[i]
        elif op == 77:
            i += 2 + int.from_bytes(script[i:i + 2], 'little')
        elif op == 78:
            i += 4 + int.from_bytes(script[i:i + 4], 'little')
        yield idx, off, op
        idx += 1


# 1. Which rows run OP_CODESEPARATOR at all, and where in their leaf script?
hits = []
leafver = {}
for row in rows:
    for side in ('success', 'failure'):
        if side not in row:
            continue
        w = [bytes.fromhex(e) for e in row[side]['witness']]
        if len(w) < 2:
            continue
        script, ctrl = w[-2], w[-1]
        if len(ctrl) >= 33 and not len(ctrl) % 32 - 1:
            leafver[ctrl[0] & 0xfe] = leafver.get(ctrl[0] & 0xfe, 0) + 1
        sep = [(idx, off) for idx, off, op in ops(script) if op == 0xab]
        if sep:
            hits.append((row['comment'], side, ctrl[0] & 0xfe, len(script), sep))

print('rows', len(rows), 'spend sides parsed', sum(leafver.values()), 'leaf version counts',
      {hex(k): v for k, v in sorted(leafver.items())})
print('spend sides whose leaf script runs OP_CODESEPARATOR:', len(hits))
for h in hits:
    print('  ', h)

# 2. Reproduce the codesep row's signature message with the reference implementation,
#    and show which of the two values the row actually commits to.
c2 = [r for r in rows if r['comment'] == 'c2/codesep: signature with codeseparator position 0'][0]
tx = from_hex(CTransaction(), c2['tx'])
spent = [from_hex(CTxOut(), p) for p in c2['prevouts']]
sig, script, ctrl = [bytes.fromhex(e) for e in c2['success']['witness']]
pk = script[2:50]
msgs = {}
for pos in (0, 0xffffffff, 1, 3):
    msgs[pos] = TaprootSignatureHash(tx, spent, 0, 0, scriptpath=True, leaf_script=script,
                                     leaf_ver=ctrl[0] & 0xfe, codeseparator_pos=pos, key_version=3)
    print(f'code separator position {pos:#010x}: message {msgs[pos].hex()} '
          f'verifies signature {shrincs_verify(msgs[pos], sig, b"bitcoin/tapscript", pk)}')

# 3. Control: the two field values that occur in the file are palindromes under byte
#    reversal, so a big-endian encoder produces the same message everywhere.
for pos in (0, 0xffffffff, 3):
    le = pos.to_bytes(4, 'little')
    be = pos.to_bytes(4, 'big')
    print(f'field bytes for {pos:#010x}: little-endian {le.hex()} big-endian {be.hex()} '
          f'identical {le == be}')
