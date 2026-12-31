#!/usr/bin/env python3
"""Classify every mention of the scalar constructor/retrieval surface in the pinned tree.

Input: from_uint_uses.txt, produced in the pinned clone (42d76c29f2663c334b344ed75310259d09223a96) by
  git grep -n -E 'from_uint_unchecked|from_uint_reduced|from_uint[(]|to_canonical' -- p521 primefield primeorder
Also needs: tests.txt  = `git grep -n '#\[test\]' -- p521 primefield primeorder`

Output (stdout): for each mention, the line and its classification, then the test functions that the
scalar's only test entry point (primefield::test_primefield!) expands to, then the assertions:
  A1 no mention of from_uint_unchecked / from_uint_reduced / to_canonical sits inside a #[cfg(test)] module
     or in a dev.rs test macro;
  A2 no test function name mentions uint, canonical, reduce, residue or max;
  A3 'Uint::MAX' does not occur anywhere in the pinned tree.
"""
import os
import re
import subprocess
import sys

REPO = sys.argv[1] if len(sys.argv) > 1 else "."


def sh(cmd):
    return subprocess.run(cmd, shell=True, cwd=REPO, capture_output=True, text=True).stdout


uses = [l.rstrip("\n") for l in open("evidence/from_uint_uses.txt") if l.strip()]
# start line of each file's `mod tests {` (a #[cfg(test)] module); dev.rs files are test macros.
modtests = {}
for line in sh("git grep -n 'mod tests' -- p521 primefield primeorder").splitlines():
    path, ln, _ = line.split(":", 2)
    modtests[path] = min(int(ln), modtests.get(path, 10**9))

print("== mention classification (%d mentions) ==" % len(uses))
in_test = 0
for u in uses:
    path, ln, src = u.split(":", 2)
    ln = int(ln)
    if path.endswith("/dev.rs"):
        where = "TEST-MACRO (primefield/primeorder dev.rs)"
        in_test += 1
    elif path in modtests and ln > modtests[path]:
        where = "TEST-MODULE (> mod tests L%d)" % modtests[path]
        in_test += 1
    else:
        where = "production"
    print("%-40s L%-5d %-32s %s" % (path, ln, where, src.strip()[:70]))

print("\n== test functions behind the scalar's only test entry point ==")
dev = open(os.path.join(REPO, "p521/src/arithmetic/scalar.rs")).read()
entry = re.search(r"primefield::(\w+)!\(Scalar, Uint\)", dev).group(1)
print("scalar.rs entry point: primefield::%s!(Scalar, Uint)" % entry)
devsrc = open(os.path.join(REPO, "primefield/src/dev.rs")).read()
chain = [entry]
seen, names = set(), []
while chain:
    m = chain.pop()
    if m in seen:
        continue
    seen.add(m)
    body = re.search(r"macro_rules! %s \{(.*?)\n\}\n" % m, devsrc, re.S)
    if not body:
        print("  (macro %s not found)" % m)
        continue
    b = body.group(1)
    for sub in re.findall(r"\$crate::(\w+)!", b):
        chain.append(sub)
    for fn in re.findall(r"#\[test\]\s*fn (\w+)", b):
        if fn not in names:
            names.append(fn)
print("macros expanded: %s" % ", ".join(sorted(seen)))
print("%d test functions:" % len(names))
for n in names:
    print("  %s" % n)

print("\n== checks ==")
print("A1 mentions inside test code: %d" % in_test)
kw = ("uint", "canon", "reduc", "residue", "max")
hits = [n for n in names if any(k in n for k in kw)]
print("A2 test names about the uint/canonical/reduction surface: %s" % (hits or "none"))
maxs = sh("git grep -n 'Uint::MAX' -- .").strip()
print("A3 'Uint::MAX' occurrences in the whole pinned tree: %d" % (len(maxs.splitlines()) if maxs else 0))
tests = sh("git grep -n '#\\[test\\]' -- p521").splitlines()
print("p521 #[test] attributes outside the two dev macros: %d" % len(tests))
for t in tests:
    print("  " + t)
