#!/usr/bin/env python3
"""Own census code over the pinned test-vector file, read as data.

Verifies, for every data row of bip-schnorr-secp521r1/test-vectors.csv at
BitcoinWaystone/bips commit 4e6529a7e412a38498730c7822c78ea8332fe367
(git blob 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51, verified with
`git hash-object` before this run), the byte length of the "public key"
column, the row type (verification vs generation) and, for FALSE rows,
that the public key length is always 66. Prints a histogram and per-row
detail. No pinned repository code is executed (F2).
"""
import csv
import sys
from collections import Counter

path = sys.argv[1] if len(sys.argv) > 1 else "test-vectors.csv"
rows = list(csv.DictReader(open(path)))

def blen(s):
    return len(s) // 2

verif = [r for r in rows if r["verification result"].strip() != ""]
gen = [r for r in rows if r["verification result"].strip() == ""]
print(f"total data rows: {len(rows)}")
print(f"verification rows (non-empty expected result): {len(verif)}")
print(f"generation rows (empty expected result): {len(gen)}")

lens = Counter(blen(r["public key"]) for r in rows)
print("public key byte-length histogram over all rows:", dict(sorted(lens.items())))

vlens = Counter(blen(r["public key"]) for r in verif)
print("verification rows only:", dict(sorted(vlens.items())))

wrong = [r for r in verif if blen(r["public key"]) != 66]
print(f"verification rows with public key length != 66: {len(wrong)}")
for r in wrong:
    print("  index", r["index"], "len", blen(r["public key"]))

sec1 = [r for r in rows if blen(r["public key"]) == 67]
print(f"rows with a 67-byte public key (SEC 1 compressed shape): {len(sec1)}")

false_rows = [r for r in verif if r["verification result"].strip().upper() == "FALSE"]
print(f"FALSE verification rows: {len(false_rows)}; their pk lengths:",
      sorted(set(blen(r["public key"]) for r in false_rows)))
sig_lens = Counter(blen(r["signature"]) for r in verif)
print("signature byte-length histogram over verification rows:", dict(sorted(sig_lens.items())))
