#!/usr/bin/env python3
"""Matrix table for the FND record: pinned impl/meta type-annotation probe."""
import signal, sys
sys.path.insert(0, ".")
from impl.meta.common import num_messages_sum, sha256_compressions
from impl.meta.stateful_params import StatefulParameterSet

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
        if isinstance(v, float) and v == v and v not in (float('inf'), float('-inf')) and abs(v) < 1e15 and v == int(v):
            return f"{v:g}"
        return repr(v)
    except TO:
        return "TIMEOUT"
    except Exception as e:
        signal.alarm(0)
        return f"{type(e).__name__}"


COLS = [
    ("chain_count()", lambda s: s.chain_count()),
    ("trail_bits()", lambda s: s.trail_bits()),
    ("trailing_index_max()", lambda s: s.trailing_index_max()),
    ("constant_sum()", lambda s: s.constant_sum()),
    ("chains_size()", lambda s: s.chains_size()),
    ("combine_cost()", lambda s: s.combine_cost()),
    ("wots_keygen_cost()", lambda s: s.wots_keygen_cost()),
    ("signature_size(1)", lambda s: s.signature_size(1)),
    ("signature_size(255)", lambda s: s.signature_size(255)),
    ("verify_compressions(1)", lambda s: s.verify_compressions(1)),
    ("verify_compressions_max()", lambda s: s.verify_compressions_max()),
    ("count_target_sum_messages(122)", lambda s: s.count_target_sum_messages(122)),
    ("grind_fail_probability_log2(1)", lambda s: s.grind_fail_probability_log2(1)),
    ("expected_grinding_attempts()", lambda s: s.expected_grinding_attempts()),
    ("uxmss_sign_compressions(5)", lambda s: s.uxmss_sign_compressions(5)),
    ("bxmss_sign_compressions(5)", lambda s: s.bxmss_sign_compressions(5)),
    ("uxmss_keygen_compressions(5)", lambda s: s.uxmss_keygen_compressions(5)),
    ("bxmss_keygen_compressions(5)", lambda s: s.bxmss_keygen_compressions(5)),
    ("wots_checksum_chains_hypothetical()", lambda s: s.wots_checksum_chains_hypothetical()),
    ("str(s)", lambda s: str(s)),
]

ROWS = [("4 (int)", 4), ("4.0", 4.0), ("3.5", 3.5), ("nan", float('nan')),
        ("inf", float('inf')), ("True", True), ("False", False), ("128 (int)", 128)]

print("| method | " + " | ".join(r[0] for r in ROWS) + " |")
print("|---|" + "---|" * len(ROWS))
for name, fn in COLS:
    cells = []
    for label, lw in ROWS:
        try:
            s = StatefulParameterSet(lw)
        except Exception as e:
            cells.append("CONSTRUCT " + type(e).__name__)
            continue
        cells.append(call(lambda fn=fn, s=s: fn(s)))
    print(f"| `{name}` | " + " | ".join(cells) + " |")

print()
print("== common.py helper table")
for s in (55, 56.0, 55.5, 119.5, float('nan'), float('inf'), True, False, "'56'", "None"):
    v = s if isinstance(s, str) and s in ("'56'", "None") else s
    arg = {'\'56\'': '56', 'None': None}.get(s, s) if isinstance(s, str) else s
    print(f"| `sha256_compressions({s!r})` | `{call(lambda a=arg: sha256_compressions(a))}` |")
print()
for a, lbl in [((16, 32, 240), "16, 32, 240"), ((16.0, 32, 240), "16.0, 32, 240"),
               ((16, 32.0, 240), "16, 32.0, 240"), ((16, 32, 240.0), "16, 32, 240.0"),
               ((16.5, 32, 240), "16.5, 32, 240"), ((True, 32, 240), "True, 32, 240"),
               ((False, 32, 240), "False, 32, 240"), ((16, True, 240), "16, True, 240"),
               ((16, 32, True), "16, 32, True"), ((16, 32, 1), "16, 32, 1")]:
    print(f"| `num_messages_sum({lbl})` | `{call(lambda a=a: num_messages_sum(*a))}` |")
