#!/usr/bin/env python3
"""How much work a WOTS+C forgery costs after k signatures on one leaf, over many random
trials (parameters of BIP363 pin 19e39029: 32 chains, 4 bits each, constant sum 240).
Each honest signature's index set is uniform over the sets with the constant sum.
Work = expected number of grind evaluations = 16^32 / #{J : J[i] >= lo[i], sum(J) = 240}."""
import math, random, statistics, sys
N, W, SUM = 32, 16, 240
def sample(rng):
    while True:
        j = [rng.randrange(W) for _ in range(N)]
        if sum(j) == SUM: return j
def count(lo):
    ways = {0: 1}
    for l in lo:
        nxt = {}
        for s, c in ways.items():
            for v in range(l, W): nxt[s + v] = nxt.get(s + v, 0) + c
        ways = nxt
    return ways.get(SUM, 0)
rng = random.Random(20270101); trials = int(sys.argv[1]) if len(sys.argv) > 1 else 400
print("k | log2(work): min / median / max over %d trials" % trials)
for k in (2, 3, 4, 5):
    w = []
    for _ in range(trials):
        sets = [sample(rng) for _ in range(k)]
        lo = [min(s[i] for s in sets) for i in range(N)]
        w.append(128 - math.log2(count(lo)))
    print("%d | %.1f / %.1f / %.1f" % (k, min(w), statistics.median(w), max(w)))
