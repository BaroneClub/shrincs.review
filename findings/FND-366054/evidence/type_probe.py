#!/usr/bin/env python3
"""Type-annotation probe for PIN-R4-bip-impl impl/meta/common.py and stateful_params.py.

Blobs (git hash-object, verified against baseline/R4/PIN-R4-bip-impl.md):
  impl/meta/common.py          3f459567217102c53b6778f91086ca083ec665f6
  impl/meta/stateful_params.py e068dca0460b7ecc8f4a23d71c2a31e3a3c92747
"""
import math, signal, sys
sys.path.insert(0, ".")
from impl.meta.common import num_messages_sum, sha256_compressions
from impl.meta.stateful_params import StatefulParameterSet

class TO(Exception):
    pass

def _alarm(signum, frame):
    raise TO("5s alarm")

signal.signal(signal.SIGALRM, _alarm)


def show(label, fn, tmo=5):
    signal.alarm(tmo)
    try:
        v = fn()
        signal.alarm(0)
        print(f"{label:52s} -> {v!r:26.26s} type={type(v).__name__}", flush=True)
    except TO:
        print(f"{label:52s} -> TIMEOUT >{tmo}s (unbounded loop)", flush=True)
    except Exception as e:
        signal.alarm(0)
        print(f"{label:52s} -> RAISES {type(e).__name__}: {e}", flush=True)


print("== sha256_compressions(size) ; int baselines")
for s in (0, 55, 56, 119, 120):
    show(f"sha256_compressions({s})", lambda s=s: sha256_compressions(s))
print("-- non-int inputs")
for s in (55.5, 56.0, 119.5, 120.0, float('nan'), float('inf'), float('-inf'), True, False):
    show(f"sha256_compressions({s!r})", lambda s=s: sha256_compressions(s))
print("-- str / None")
for s in ('56', None):
    show(f"sha256_compressions({s!r})", lambda s=s: sha256_compressions(s))

print()
print("== num_messages_sum(w, l1, p) ; int baselines")
for a in ((16, 32, 240), (16, 31, 240), (2, 128, 127)):
    show(f"num_messages_sum{a}", lambda a=a: num_messages_sum(*a))
print("-- non-int inputs")
cases = [
    ((16.0, 32, 240), "w float 16.0"), ((16, 32.0, 240), "l1 float 32.0"),
    ((16, 32, 240.0), "p float 240.0"), ((16.5, 32, 240), "w float 16.5"),
    ((True, 32, 240), "w bool True"), ((False, 32, 240), "w bool False"),
    ((16, 32, True), "p bool True"), ((16, True, 240), "l1 bool True"),
    ((16.0, 32, 240.0), "w,p float"),
]
for a, why in cases:
    show(f"num_messages_sum{a} [{why}]", lambda a=a: num_messages_sum(*a))

print()
print("== StatefulParameterSet(log_w) ; int baseline log_w=4")
sps = StatefulParameterSet(4)
print("chain_count", sps.chain_count(), "trail_bits", sps.trail_bits(),
      "constant_sum", sps.constant_sum(), flush=True)
methods = [
    ("str()", lambda s: str(s)),
    ("chain_count()", lambda s: s.chain_count()),
    ("trail_bits()", lambda s: s.trail_bits()),
    ("count_target_sum_messages(122)", lambda s: s.count_target_sum_messages(122)),
    ("target_sum_fail_probability_log2(122,1)", lambda s: s.target_sum_fail_probability_log2(122, 1)),
    ("trailing_index_max()", lambda s: s.trailing_index_max()),
    ("constant_sum()", lambda s: s.constant_sum()),
    ("chains_size()", lambda s: s.chains_size()),
    ("combine_cost()", lambda s: s.combine_cost()),
    ("wots_keygen_cost()", lambda s: s.wots_keygen_cost()),
    ("grind_fail_probability_log2(1)", lambda s: s.grind_fail_probability_log2(1)),
    ("expected_grinding_attempts()", lambda s: s.expected_grinding_attempts()),
    ("signature_size(1)", lambda s: s.signature_size(1)),
    ("signature_size(255)", lambda s: s.signature_size(255)),
    ("verify_compressions(1)", lambda s: s.verify_compressions(1)),
    ("verify_compressions_min()", lambda s: s.verify_compressions_min()),
    ("verify_compressions_max()", lambda s: s.verify_compressions_max()),
    ("verify_compressions_per_byte(5)", lambda s: s.verify_compressions_per_byte(5)),
    ("uxmss_sign_compressions(5)", lambda s: s.uxmss_sign_compressions(5)),
    ("bxmss_sign_compressions(5)", lambda s: s.bxmss_sign_compressions(5)),
    ("uxmss_keygen_compressions(5)", lambda s: s.uxmss_keygen_compressions(5)),
    ("bxmss_keygen_compressions(5)", lambda s: s.bxmss_keygen_compressions(5)),
    ("wots_checksum_chains_hypothetical()", lambda s: s.wots_checksum_chains_hypothetical()),
]

def run_set(label, log_w):
    print(f"\n-- StatefulParameterSet(log_w={log_w!r}) [{label}]", flush=True)
    try:
        s = StatefulParameterSet(log_w)
    except Exception as e:
        print(f"   CONSTRUCTION RAISES {type(e).__name__}: {e}", flush=True)
        return
    print(f"   constructed: {s!r}", flush=True)
    for name, fn in methods:
        show("     " + name, lambda fn=fn, s=s: fn(s))

for label, lw in [("whole-number float", 4.0), ("non-integral float", 4.5),
                  ("float nan", float('nan')), ("float inf", float('inf')),
                  ("bool True", True), ("bool False", False),
                  ("int 128 (single chain)", 128), ("int 3.5", 3.5)]:
    run_set(label, lw)
