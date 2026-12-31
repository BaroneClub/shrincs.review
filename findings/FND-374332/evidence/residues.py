#!/usr/bin/env python3
"""Residues for the four inputs the follow-up names, and what the alternative implementation returns.

n = the P-521 group order (ORDER_HEX in p521/src/lib.rs, blob 36ac1bcb), 2^521 - something.
The Uint type for this scalar is 9 x 64 = 576 bits (crypto-bigint U576, Cargo.lock pins crypto-bigint 0.7.12).

For each input w we print w mod n, the value `from_uint_reduced` must produce after retrieval, and the
value a Reduce<Uint>-style single subtraction would leave (w - n when w >= n, else w). The second is the
implementation the vectors would have to separate from the real one.
"""
import os
import re
import sys

# The order comes from the pinned source, not from this file: ORDER_HEX in p521/src/lib.rs (blob 36ac1bcb),
# 64-bit arm (9 limbs).
REPO = sys.argv[1] if len(sys.argv) > 1 else "."
lib = open(os.path.join(REPO, "p521/src/lib.rs")).read()
hexes = re.findall(r'"([0-9a-f]{100,})"', lib)
n = int(max(hexes, key=len), 16)
assert n.bit_length() == 521, n.bit_length()
widths = sorted({len(h) * 4 for h in hexes})
print("ORDER_HEX arms in lib.rs: %d hex strings, bit widths %s (U544 on 32-bit, U576 on 64-bit)" % (len(hexes), widths))
cases = [
    ("w = n", n),
    ("w = 2n", 2 * n),
    ("w = 2^544 - 1 (largest 544-bit value)", (1 << 544) - 1),
    ("w = Uint::MAX = 2^576 - 1", (1 << 576) - 1),
]
print("n = ORDER_HEX (64-bit arm, 18 hex lines of 16 chars) = 2^521 - 2^? ; n bits = %d" % n.bit_length())
print("Uint width = 576 bits (9 limbs)")
print()
hdr = "%-40s %6s %-34s %s" % ("input", "bits", "w mod n (canonical)", "single subtraction: r >= n?")
print(hdr)
print("-" * len(hdr))
for name, w in cases:
    r = w - n if w >= n else w
    print("%-40s %6d %-34s %s (r = w %s n)" % (
        name, w.bit_length(), "0" if w % n == 0 else hex(w % n), r >= n,
        "-" if w >= n else "<"))
print()
print("A single subtraction leaves r >= n only for w >= 2n; w = n gives 0 either way.")
print("So of the four named inputs, only w = 2n, the 544-bit value and Uint::MAX separate full")
print("reduction from one subtraction. w = 2n is the cheapest such case: r = n exactly.")
print()
print("2n = " + hex(2 * n))
print("expected from_uint_unchecked(n).to_canonical()        = 0")
print("expected from_uint_unchecked(2n).to_canonical()       = 0")
print("expected from_uint_unchecked(2^544-1).to_canonical()  = " + hex(((1 << 544) - 1) % n))
print("expected from_uint_unchecked(Uint::MAX).to_canonical()= " + hex(((1 << 576) - 1) % n))
print()
print("Addition/multiplication on the same residues:")
w1, w2 = 2 * n, (1 << 576) - 1
print("  (2n mod n) + (Uint::MAX mod n) mod n = %s" % hex((w1 + w2) % n))
print("  (2n mod n) * (Uint::MAX mod n) mod n = %s" % hex((w1 * w2) % n))
