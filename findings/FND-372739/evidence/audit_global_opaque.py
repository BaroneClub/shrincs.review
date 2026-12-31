#!/usr/bin/env python3
"""Offline static audit of #[global] Opaque directives in bip-schnorr-secp521r1/proofs/rocq-lean4-equiv.

Reads commit-pinned files from a local directory (either a checkout of
BitcoinWaystone/bips at commit 4e6529a7e412a38498730c7822c78ea8332fe367 or a
flat directory of those files), verifies all 17 git blob SHA-1 hashes, and
checks every Opaque/Transparent/Require/Module directive and Fast.v tactic site.
"""

from __future__ import annotations

import argparse
import hashlib
import os
import re
import sys

PINNED_FILES = [
    ("bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v", "aaf2c527dfb18a65ebb5b352f79c331d08886204"),
    ("bip-schnorr-secp521r1/spec/rocq/Fast.v", "e5b57923c1f3759df8f6654cfcceb2c570750a9f"),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Imported.v", "8d76333eee828f035f5fb200ec3598762c714380"),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Prelude.v", "67c6d80af415955858ae0157f580990b308b5c60"),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Logic.v", "813d4fa9a041b248ea05625f0de737a0e522ac51"),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/NatLemmas.v", "7bff39574a0552ae67f1594d409c715b12929d1f"),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/NatBits.v", "3b0cd28442a8d72cdc50323a279db982a3191bc2"),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/IntLemmas.v", "32b03e183e1aaaa8f2e69ebfdd05bfdd942b8e62"),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/ListLemmas.v", "0ed286182bb9a6cb1cdcbd277981485d8d1ddd1f"),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Bytes.v", "725fdcf7d6deda88f6606031f8cffb44cdc539a2"),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Sha256Equiv.v", "f9dedeb3ed8094d159e00d6e5b7ac2243f8c7279"),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/CurveEquiv.v", "9b6812fa971ff740a24bd3c693d5a81a4dc9fc66"),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/EncodingEquiv.v", "86e1d44e621054e06dc5450190d3acf49800f217"),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/SchemeEquiv.v", "b1ff7b50aea5badfa4ade1599f2118e85c7f1608"),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/KeccakEquiv.v", "3f62b6aaefea6a693005d2960a66d29392c58d68"),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Equivalence.v", "4adb8fc4dca2803f81ebda470964118651f259f8"),
    ("bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/README.md", "084da78753352990f2f204be20ffa0efb47ab1bf"),
]

EQUIV_V_ORDER = [
    "Imported.v", "Prelude.v", "Logic.v", "NatLemmas.v", "NatBits.v",
    "IntLemmas.v", "ListLemmas.v", "Bytes.v", "Sha256Equiv.v",
    "CurveEquiv.v", "EncodingEquiv.v", "SchemeEquiv.v", "KeccakEquiv.v",
    "Equivalence.v",
]

OPAQUE_PRODUCERS = [
    "Bytes.v", "Sha256Equiv.v", "CurveEquiv.v",
    "EncodingEquiv.v", "SchemeEquiv.v", "KeccakEquiv.v",
]


def strip_rocq_comments(text: str) -> str:
    """Strip nested (* ... *) Rocq comments while preserving line numbers."""
    out: list[str] = []
    i, depth, n = 0, 0, len(text)
    while i < n:
        if text[i:i + 2] == "(*":
            depth += 1
            out.append("  ")
            i += 2
        elif text[i:i + 2] == "*)" and depth > 0:
            depth -= 1
            out.append("  ")
            i += 2
        elif depth > 0:
            out.append("\n" if text[i] == "\n" else " ")
            i += 1
        else:
            out.append(text[i])
            i += 1
    assert depth == 0, "Unclosed Rocq comment"
    return "".join(out)


def resolve_path(root: str, rel_path: str) -> str:
    full = os.path.join(root, rel_path)
    if os.path.isfile(full):
        return full
    flat = os.path.join(root, os.path.basename(rel_path))
    if os.path.isfile(flat):
        return flat
    raise FileNotFoundError(f"Missing {rel_path} (or flat {os.path.basename(rel_path)}) under {root}")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--dir", required=True, help="Local directory containing the pinned files")
    args = parser.parse_args()

    texts: dict[str, str] = {}
    for rel, exp_sha in PINNED_FILES:
        path = resolve_path(args.dir, rel)
        raw = open(path, "rb").read()
        got_sha = hashlib.sha1(f"blob {len(raw)}\0".encode() + raw).hexdigest()
        assert got_sha == exp_sha, f"Blob mismatch for {rel}: got {got_sha}, expected {exp_sha}"
        texts[os.path.basename(rel)] = raw.decode("utf-8")
    print(f"[PASS] Verified git blob SHA-1 for all {len(PINNED_FILES)} pinned files")

    # 1. Module alias in ListLemmas.v
    list_lines = texts["ListLemmas.v"].splitlines()
    assert list_lines[3].strip() == "Module R := Secp521r1Schnorr.", list_lines[3]
    print("[PASS] ListLemmas.v L4: Module R := Secp521r1Schnorr.")

    # 2. Secp521r1Schnorr.v top-level definitions and proof-intent header
    spec_lines = texts["Secp521r1Schnorr.v"].splitlines()
    assert "meant for proofs" in spec_lines[5], spec_lines[5]
    spec_clean = strip_rocq_comments(texts["Secp521r1Schnorr.v"])
    decls = re.findall(r"^(Definition|Fixpoint|Inductive)\s+([A-Za-z0-9_]+)", spec_clean, re.M)
    spec_defs = [name for kind, name in decls if kind in ("Definition", "Fixpoint")]
    spec_inds = [name for kind, name in decls if kind == "Inductive"]
    assert len(spec_defs) == 66 and spec_inds == ["Point"], (len(spec_defs), spec_inds)
    print(f"[PASS] Secp521r1Schnorr.v: {len(spec_defs)} Definition/Fixpoint + {len(spec_inds)} Inductive (Point)")

    # 3. Scan Opaque / Transparent / Strategy across all 14 equiv .v files
    all_directives = []
    r_opaque: list[str] = []
    other_opaque: list[str] = []
    transparent_hits = 0
    strategy_hits = 0

    for fn in EQUIV_V_ORDER:
        clean = strip_rocq_comments(texts[fn])
        transparent_hits += len(re.findall(r"\bTransparent\b", clean))
        strategy_hits += len(re.findall(r"\bStrategy\b", clean))
        for m in re.finditer(r"(#\[\w+\]\s*)?\bOpaque\b((?:(?!\.(?:\s|$)).)*)\.", clean, re.S):
            sl = clean[:m.start()].count("\n") + 1
            el = clean[:m.end()].count("\n") + 1
            attr = (m.group(1) or "").strip()
            syms = m.group(2).split()
            r_syms = [s for s in syms if s.startswith("R.")]
            o_syms = [s for s in syms if not s.startswith("R.")]
            all_directives.append((fn, sl, el, attr, o_syms, r_syms))
            r_opaque.extend(s[2:] for s in r_syms)
            other_opaque.extend(o_syms)

    assert len(all_directives) == 21, len(all_directives)
    assert all(attr == "#[global]" for _, _, _, attr, _, _ in all_directives)
    assert transparent_hits == 0 and strategy_hits == 0
    assert len(r_opaque) == 49 and len(set(r_opaque)) == 49
    assert len(other_opaque) == 75 and len(set(other_opaque)) == 75
    assert all(s in spec_defs for s in r_opaque)
    print(
        f"[PASS] Found {len(all_directives)} #[global] Opaque directives across 6 files "
        f"(0 #[export], 0 #[local], 0 Transparent, 0 Strategy): "
        f"{len(r_opaque)}/{len(spec_defs)} Secp521r1Schnorr defs + {len(other_opaque)} Lean/Restricted symbols"
    )
    for fn, sl, el, attr, o_syms, r_syms in all_directives:
        print(f"       {fn} L{sl}-{el}: {len(r_syms)} R.* ({', '.join(r_syms)}) + {len(o_syms)} non-R")

    # 4. Verify Require Import DAG proves #[export] Opaque preserves exact internal build visibility
    for idx, fn in enumerate(OPAQUE_PRODUCERS):
        mod_name = fn[:-2]
        later_files = EQUIV_V_ORDER[EQUIV_V_ORDER.index(fn) + 1:]
        for later in later_files:
            clean = strip_rocq_comments(texts[later])
            m = re.search(r"From\s+LeanEquiv\s+Require\s+(Import|Export)\s+([^.]+)\.", clean, re.S)
            assert m is not None, f"No LeanEquiv Require in {later}"
            assert m.group(1) == "Import", f"Unexpected {m.group(1)} in {later}"
            imported = m.group(2).split()
            assert mod_name in imported, f"{later} does not directly Require Import {mod_name}"
    print("[PASS] Every later module (through Equivalence.v) directly Require Import's all earlier Opaque modules; Equivalence.v uses Import, not Export")

    # 5. Verify KeccakEquiv.v manual change workarounds for Bytes.v-sealed R.elem / R.int_to_bytes / R.range
    keccak_lines = texts["KeccakEquiv.v"].splitlines()
    assert "change (nth (Z.to_nat j) R.keccak_rho 0 <= 64)." in keccak_lines[22]
    assert "change (R.int_to_bytes x l)" in keccak_lines[136]
    assert "(map Z.of_nat (seq 0 (Z.to_nat l))))." in keccak_lines[138]
    print("[PASS] KeccakEquiv.v L23 and L137-139 manually bypass Bytes.v L196 opacity via change")

    # 6. Verify Fast.v tactic sites unfolding/reducing the 49 sealed Secp521r1Schnorr constants
    fast_clean = strip_rocq_comments(texts["Fast.v"])
    fast_sites = []
    for lineno, line in enumerate(fast_clean.splitlines(), 1):
        for pat, kind in [
            (r"\bunfold\b([^.;]*)", "unfold"),
            (r"\bcbn\s*\[([^\]]*)\]", "cbn [...]"),
            (r"\bdelta\s*\[([^\]]*)\]", "cbv delta [...]"),
        ]:
            for m in re.finditer(pat, line):
                matched = [t for t in re.findall(r"[A-Za-z0-9_]+", m.group(1)) if t in r_opaque]
                if matched:
                    fast_sites.append((lineno, kind, matched))
    affected_in_fast = sorted({s for _, _, syms in fast_sites for s in syms})
    assert len(fast_sites) == 18 and len(affected_in_fast) == 9, (len(fast_sites), affected_in_fast)
    print(f"[PASS] Fast.v contains {len(fast_sites)} unfold/cbn/cbv-delta sites targeting {len(affected_in_fast)} sealed Secp521r1Schnorr defs: {affected_in_fast}")

    # 7. Verify README.md omits any mention of Opaque/Transparent
    assert not re.search(r"Opaque|Transparent", texts["README.md"], re.I)
    print("[PASS] proofs/rocq-lean4-equiv/README.md contains 0 mentions of Opaque or Transparent")
    return 0


if __name__ == "__main__":
    sys.exit(main())
