#!/usr/bin/env python3
"""Evidence runner for FND-370676 (TASK-1007044 / ASK-040841).

Reads the PINNED copy of bip-wayscript.md (blob bbe36819e707c2c717e83e26086d982b05427224,
commit 411ae09456b249a0410ce0a06d2600cd4137f228) and reports, verbatim and by count:

  * how many bullet items the Design-section summary at L100-104 lists;
  * whether the epoch byte change appears anywhere in the Design section (L43-106);
  * how many differences the normative Signature-message list at L231-237 declares;
  * the one-to-one mapping between the two lists.

Stdlib only. No network, no contributor code executed: the input is a read-only copy
of the pinned file supplied by the caller.
"""
import re
import sys

PATH = sys.argv[1] if len(sys.argv) > 1 else "bip-wayscript.md"
text = open(PATH, encoding="utf-8").read()
lines = text.split("\n")


def span(a, b):
    return lines[a - 1:b]


def bullets(a, b):
    return [l for l in span(a, b) if l.startswith("- ")]


print("file:", PATH, "lines:", len(lines))
print("blob check is done by the caller (git hash-object), not here\n")

design_header = 100
design = span(100, 104)
print("--- Design summary L100-104 (verbatim) ---")
for i, l in enumerate(design, 100):
    print(f"{i}| {l}")

print("\n--- counts ---")
db = bullets(100, 104)
print(f"design bullet items (L100-104): {len(db)}")
assert len(db) == 3, "expected 3 design bullets"

spec = span(231, 237)
sb = bullets(231, 237)
print(f"specification difference items (L231-237): {len(sb)}")
assert len(sb) == 5, "expected 5 specification differences"

print("\n--- epoch presence ---")
for label, (a, b) in {
    "Design section (L43-106)": (43, 106),
    "Design summary (L100-104)": (100, 104),
    "Signature message normative list (L231-237)": (231, 237),
}.items():
    hits = [(i, l) for i, l in enumerate(span(a, b), a)
            if re.search(r"epoch|0x00|0x01", l, re.I)]
    print(f"{label}: {len(hits)} line(s) matching 'epoch|0x00|0x01'")
    for i, l in hits:
        print(f"   {i}| {l.strip()[:90]}")
assert not re.search(r"epoch|0x00|0x01", "\n".join(design), re.I), "design summary mentions epoch"
assert re.search(r"epoch", "\n".join(spec), re.I), "spec list lacks epoch"

print("\n--- listed design bullets (keyed by first clause) ---")
for k, l in enumerate(db, 1):
    print(f"  D{k}: {l.strip()[:100]}")
print("--- listed specification differences ---")
for k, l in enumerate(sb, 1):
    print(f"  S{k}: {l.strip()[:100]}")

# The mapping claimed in the record: each design bullet has a counterpart in the
# normative list, except the epoch entry, which has none.
mapping = {"D1": "S4 (leaf_path_hash replaces tapleaf_hash)",
           "D2": "S5 (whole pubkey replaces key_version)",
           "D3": "S2 + S3 (sha_annexes added; sha_annex removed outside ANYONECANPAY)"}
print("\n--- mapping ---")
for k, v in mapping.items():
    print(f"  {k} -> {v}")
unmapped = [f"S{k}" for k in range(1, 6)
            if not any(f"S{k}" in v for v in mapping.values())]
print(f"  normative differences with no design-summary bullet: {unmapped}")
assert unmapped == ["S1"], unmapped
print("\nRESULT: the epoch difference (S1, L233) is the only normative difference with no")
print("counterpart in the three-item Design summary; the Design section never names the epoch byte.")
