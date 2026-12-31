#!/usr/bin/env python3
"""Reproducible Zig 0.17.1 MSP430 jeq/jhs carry/borrow branch audit for BP-WG/schnorr448."""
import os, re, sys, subprocess, tempfile

ZIG = os.environ.get("ZIG", "/tmp/zig-x86_64-linux-0.17.1/zig")
REPO = sys.argv[1] if len(sys.argv) > 1 else "/tmp/verify_schnorr448"

KEYS = [
    "Fe.mul", "Fe.sq", "carryFold32", "carryFold64", "recombineKaratsuba",
    "Scalar.add", "Scalar.fromBytesCanonical", "Scalar.mul", "condSubL",
    "reduce28Limbs", "subRaw",
]

def parse_msp430(path):
    funcs, cur, buf = {}, None, []
    with open(path) as f:
        for line in f:
            s = line.strip()
            m = re.match(r'^"?(\.?L?[A-Za-z_][A-Za-z0-9_.$() ,{}]*)"?:$', s)
            if m and not re.match(r'^\.LBB\d+', m.group(1)):
                if cur: funcs[cur] = buf
                cur, buf = m.group(1), []
            elif cur is not None:
                if s.startswith(".size "):
                    buf.append(line); funcs[cur] = buf; cur, buf = None, []
                else:
                    buf.append(line)
    if cur: funcs[cur] = buf
    return funcs

with tempfile.TemporaryDirectory() as td:
    for mode in ("ReleaseFast", "ReleaseSafe", "ReleaseSmall"):
        asm = os.path.join(td, f"msp430_{mode}.s")
        cmd = [
            ZIG, "build-obj", "-O", mode,
            "-target", "msp430-freestanding-none", "-mcpu", "generic",
            f"-femit-asm={asm}", "-fno-emit-bin",
            "--dep", "decaf448",
            f"-Mroot={REPO}/src/c_api.zig",
            f"-Mdecaf448={REPO}/deps/decaf448.zig/src/root.zig",
        ]
        subprocess.run(cmd, cwd=REPO, check=True)
        funcs = parse_msp430(asm)
        print(f"=== MSP430 {mode} ===")
        for name in sorted(funcs):
            if not any(k in name for k in KEYS):
                continue
            lines = funcs[name]
            lpos = {m.group(1): i for i, l in enumerate(lines)
                    for m in [re.match(r'^(\.LBB[0-9_]+):', l.strip())] if m}
            fj = fh = bl = of = 0
            for i, l in enumerate(lines):
                m = re.match(r'^\s*(jeq|jz|jhs|jc|jne|jnz|jlo|jnc|jge|jl|jn)\s+(\.LBB[0-9_]+)', l)
                if not m: continue
                op, tgt = m.groups()
                if lpos.get(tgt, i + 1) < i: bl += 1
                elif op in ("jeq", "jz"): fj += 1
                elif op in ("jhs", "jc"): fh += 1
                else: of += 1
            print(f"  {name:40s} fwd_jeq={fj:3d} fwd_jhs={fh:3d} sum={fj+fh:3d} bwd_loop={bl:2d} other_fwd={of:2d}")
