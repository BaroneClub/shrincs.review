# own classifier over invert_uses.txt (git grep output at 42d76c29): which lines call invert_vartime,
# and which of those sit in test code (a tests/ or dev.rs file, or after `mod tests` in the same file).
import sys, subprocess
rows = [l.rstrip("\n") for l in open(sys.argv[1]) if not l.startswith("#")]
vt = [r for r in rows if "invert_vartime" in r]
print("lines mentioning invert_vartime:", len(vt))
for r in vt: print("  ", r[:140])
testish = [r for r in vt if "/tests/" in r or r.startswith("primefield/src/dev.rs") or "benches/" in r]
print("of which in tests/, dev.rs (test macros) or benches/:", len(testish))
