import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from strauss_model import *
OOB = lambda a, i: a[i] if i >= 0 else 0         # prefix[-1]: memory before the array; modelled as 0
def mk(l622=None, l624=None, l625=None, l626=None, l628=None, stop=1):
    def f(count, prefix, zs, act, zinvs):
        u = pow(prefix[0] if l622 else prefix[count - 1], -1, p)
        m = count - 1
        for m in range(count - 1, stop - 1, -1):
            idx = {None: lambda: act[m], "m": lambda: m, "m-1": lambda: act[m - 1]}[l624]()
            if l625 == "prefix[m]":         zinvs[idx] = prefix[m] * u % p
            elif l625 == "prefix[m-2]":     zinvs[idx] = OOB(prefix, m - 2) * u % p
            elif l625 == "prefix[count-1]": zinvs[idx] = prefix[count - 1] * u % p
            elif l625 == "prefix[idx-1]":   zinvs[idx] = prefix[idx - 1] * u % p if idx - 1 < len(prefix) else 0
            elif l625 == "zinvs[m]":        zinvs[m] = prefix[m - 1] * u % p
            elif l625 == "u only":          zinvs[idx] = u
            else:                           zinvs[idx] = prefix[m - 1] * u % p
            if l626 == "deleted":           pass
            elif l626 == "zs[m]":           u = u * zs[m] % p
            elif l626 == "prefix[m]":       u = u * prefix[m] % p
            elif l626 == "zs[act[m-1]]":    u = u * zs[act[m - 1]] % p
            else:                           u = u * zs[idx] % p
        if count == 1 or stop == 1: m = 0 if count >= 1 else m
        if l628 == "deleted":               pass
        elif l628 == "zinvs[0]":            zinvs[0] = u
        elif l628 == "zinvs[m]":            zinvs[m] = u
        elif l628 == "zinvs[act[count-1]]": zinvs[act[count - 1]] = u
        elif l628 == "store z":             zinvs[act[0]] = prefix[0]
        else:                               zinvs[act[0]] = u
    return f
M = [("original", {}),
     ("L625 prefix[m-1] -> prefix[m]", dict(l625="prefix[m]")),
     ("L625 prefix[m-1] -> prefix[m-2]", dict(l625="prefix[m-2]")),
     ("L625 prefix[m-1] -> prefix[count-1]", dict(l625="prefix[count-1]")),
     ("L625 prefix[m-1] -> prefix[idx-1]", dict(l625="prefix[idx-1]")),
     ("L625 zinvs[idx] -> zinvs[m]", dict(l625="zinvs[m]")),
     ("L625 drop the prefix factor", dict(l625="u only")),
     ("L626 deleted", dict(l626="deleted")),
     ("L626 zs[idx] -> zs[m]", dict(l626="zs[m]")),
     ("L626 zs[idx] -> prefix[m]", dict(l626="prefix[m]")),
     ("L626 zs[idx] -> zs[active_idx[m-1]]", dict(l626="zs[act[m-1]]")),
     ("L628 deleted", dict(l628="deleted")),
     ("L628 zinvs[active_idx[0]] -> zinvs[0]", dict(l628="zinvs[0]")),
     ("L628 zinvs[active_idx[0]] -> zinvs[m]", dict(l628="zinvs[m]")),
     ("L628 zinvs[active_idx[0]] -> zinvs[active_idx[count-1]]", dict(l628="zinvs[act[count-1]]")),
     ("L628 store prefix[0] instead of u", dict(l628="store z")),
     ("L622 prefix[count-1] -> prefix[0]", dict(l622=1)),
     ("L624 active_idx[m] -> m", dict(l624="m")),
     ("L624 active_idx[m] -> active_idx[m-1]", dict(l624="m-1")),
     ("L623 m > 0 -> m > 1", dict(stop=2))]
part, parts = (int(sys.argv[1]), int(sys.argv[2])) if len(sys.argv) > 2 else (0, 1)
for i, (name, kw) in enumerate(M):
    if i % parts != part: continue
    bad = run(mk(**kw))
    print(f"{i:02d} {name:58s} caught by {len(bad):2d}/12: {', '.join(bad) if bad else 'SURVIVES'}")
