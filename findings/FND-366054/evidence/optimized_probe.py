#!/usr/bin/env python3
"""Two focused probes: (a) the 4.0/3.5 rows with explicit float repr,
(b) the nan/inf/False rows under -O (bare asserts stripped)."""
import signal, sys
sys.path.insert(0, ".")
from impl.meta.stateful_params import StatefulParameterSet
print("python", sys.version.split()[0], "optimize:", sys.flags.optimize)

class TO(Exception):
    pass

def _a(s, f):
    raise TO()

signal.signal(signal.SIGALRM, _a)


def call(fn, tmo=5):
    signal.alarm(tmo)
    try:
        v = fn()
        signal.alarm(0)
        return f"{v!r}"
    except TO:
        return "TIMEOUT"
    except Exception as e:
        signal.alarm(0)
        return f"{type(e).__name__}: {e}"


COLS = [("chain_count()", lambda s: s.chain_count()),
        ("trail_bits()", lambda s: s.trail_bits()),
        ("trailing_index_max()", lambda s: s.trailing_index_max()),
        ("constant_sum()", lambda s: s.constant_sum()),
        ("signature_size(1)", lambda s: s.signature_size(1)),
        ("verify_compressions_max()", lambda s: s.verify_compressions_max()),
        ("wots_keygen_cost()", lambda s: s.wots_keygen_cost()),
        ("wots_checksum_chains_hypothetical()", lambda s: s.wots_checksum_chains_hypothetical())]

for lw in (4.0, 3.5, float('nan'), float('inf'), False):
    print(f"\n== log_w={lw!r}")
    s = StatefulParameterSet(lw)
    for n, f in COLS:
        print(f"   {n:38s} {call(lambda f=f, s=s: f(s))}")
