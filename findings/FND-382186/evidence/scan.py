#!/usr/bin/env python3
"""List conditional branches in one function of a clang .s file, grouped by the
source file:line of the .loc in force at the branch (inlined lines included).
usage: scan.py <file.s> <function> <arch avr|la> [file:line ...]  (filters, optional)"""
import re, sys, collections
path, fn, arch = sys.argv[1], sys.argv[2], sys.argv[3]
filt = sys.argv[4:]
BR = {"avr": r"^\s+(breq|brne|brlo|brsh|brcs|brcc|brlt|brge|brmi|brpl|brvs|brvc|cpse|sbrc|sbrs)\b",
      "la": r"^\s+(beq|bne|blt|bge|bltu|bgeu|beqz|bnez|bceqz|bcnez)\b"}[arch]
files = {}
inside = False
cur = None
hits = collections.OrderedDict()
first = {}
lines = open(path, errors="ignore").read().split("\n")
for i, l in enumerate(lines):
    m = re.match(r'^\s*\.file\s+(\d+)\s+"([^"]*)"(?:\s+"([^"]*)")?', l)
    if m:
        files[m.group(1)] = (m.group(3) or m.group(2)).split("/")[-1]
        continue
    if re.match(r"^" + re.escape(fn) + r":", l):
        inside = True; continue
    if not inside:
        continue
    if re.match(r"^\s*\.size\s+" + re.escape(fn) + r"\b", l) or re.match(r"^\.Lfunc_end", l):
        break
    m = re.match(r"^\s*\.loc\s+(\d+)\s+(\d+)", l)
    if m:
        cur = "%s:%s" % (files.get(m.group(1), m.group(1)), m.group(2)); continue
    if re.match(BR, l):
        k = cur or "?"
        hits[k] = hits.get(k, 0) + 1
        first.setdefault(k, i)
if not inside:
    print("FUNCTION NOT FOUND (inlined?)", fn); sys.exit(2)
tot = 0
for k, v in hits.items():
    if filt and not any(k == f or k.startswith(f + ":") for f in filt):
        continue
    tot += v
    print("%5d  %s  (first at asm line %d)" % (v, k, first[k] + 1))
print("TOTAL", tot)
