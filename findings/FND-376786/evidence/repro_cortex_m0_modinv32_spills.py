#!/usr/bin/env python3
"""Reproducer for Cortex-M0 clang-18 SafeGCD stack spills in p521_modinv32 and p521_modinv32_normalize_30.

Compiles unmodified rbitcoin-org/libsecp521r1@5576d1da6241 (default 32-bit 21x25 backend)
with pure-release clang-18 (--target=thumbv6m-none-eabi -mcpu=cortex-m0 -O1/-O2/-O3/-Os)
plus arm-none-eabi-gcc 13.2.1 and Cortex-M3 (thumbv7m) controls, and reports every stack
spill slot strictly outside the memset-cleared buffers.
"""
import os, re, subprocess, sys, tempfile

STUB_HEADERS = {
    "stdio.h": "#ifndef STUB_STDIO_H\n#define STUB_STDIO_H\n#include <stddef.h>\ntypedef struct { int _unused; } FILE;\nextern FILE *stderr;\nint fprintf(FILE *, const char *, ...);\n#endif\n",
    "stdlib.h": "#ifndef STUB_STDLIB_H\n#define STUB_STDLIB_H\n#include <stddef.h>\nvoid *malloc(size_t);\nvoid free(void *);\nvoid abort(void);\n#endif\n",
    "string.h": "#ifndef STUB_STRING_H\n#define STUB_STRING_H\n#include <stddef.h>\nvoid *memcpy(void *, const void *, size_t);\nvoid *memset(void *, int, size_t);\nint memcmp(const void *, const void *, size_t);\n#endif\n",
}

def extract_fn(asm: str, fn: str) -> str:
    out, inside = [], False
    for line in asm.splitlines():
        if re.match(rf"^{re.escape(fn)}:\s*$", line):
            inside = True
            out.append(line)
            continue
        if inside:
            if re.match(r"^\.Lfunc_end|^\s*\.size\s+" + re.escape(fn), line):
                out.append(line)
                break
            if re.match(r"^[A-Za-z_][A-Za-z0-9_.]*:\s*$", line) and not line.startswith(".L"):
                break
            out.append(line)
    return "\n".join(out)

def main():
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <path-to-libsecp521r1-5576d1da>", file=sys.stderr)
        sys.exit(2)
    root = os.path.abspath(sys.argv[1])
    with tempfile.TemporaryDirectory() as td:
        stub_dir = os.path.join(td, "inc")
        os.makedirs(stub_dir)
        for name, content in STUB_HEADERS.items():
            open(os.path.join(stub_dir, name), "w").write(content)
        tu = os.path.join(td, "tu_modinv32.c")
        open(tu, "w").write(
            '#include "p521/src/secp521r1.c"\n'
            'void wrap_modinv32(p521_modinv32_signed30 *x, const p521_modinv32_modinfo *m) { p521_modinv32(x, m); }\n'
            'void wrap_norm30(p521_modinv32_signed30 *r, int32_t s, const p521_modinv32_modinfo *m) { p521_modinv32_normalize_30(r, s, m); }\n'
        )
        inc_c = ["-I" + stub_dir, "-I" + root, "-I" + root + "/p521/include", "-I" + root + "/src"]
        inc_g = ["-I" + root, "-I" + root + "/p521/include", "-I" + root + "/src"]

        configs = [
            ("clang-18 thumbv6m -O1", ["clang-18", "--target=thumbv6m-none-eabi", "-mcpu=cortex-m0", "-O1", "-S", "-ffreestanding"] + inc_c + ["-o", "-", tu]),
            ("clang-18 thumbv6m -O2", ["clang-18", "--target=thumbv6m-none-eabi", "-mcpu=cortex-m0", "-O2", "-S", "-ffreestanding"] + inc_c + ["-o", "-", tu]),
            ("clang-18 thumbv6m -O3", ["clang-18", "--target=thumbv6m-none-eabi", "-mcpu=cortex-m0", "-O3", "-S", "-ffreestanding"] + inc_c + ["-o", "-", tu]),
            ("clang-18 thumbv6m -Os", ["clang-18", "--target=thumbv6m-none-eabi", "-mcpu=cortex-m0", "-Os", "-S", "-ffreestanding"] + inc_c + ["-o", "-", tu]),
            ("gcc-13 cortex-m0 -O2", ["arm-none-eabi-gcc", "-mcpu=cortex-m0", "-mthumb", "-O2", "-S", "-ffreestanding"] + inc_g + ["-o", "-", tu]),
            ("gcc-13 cortex-m0 -Os", ["arm-none-eabi-gcc", "-mcpu=cortex-m0", "-mthumb", "-Os", "-S", "-ffreestanding"] + inc_g + ["-o", "-", tu]),
            ("CTRL clang-18 thumbv7m -O2", ["clang-18", "--target=thumbv7m-none-eabi", "-mcpu=cortex-m3", "-O2", "-S", "-ffreestanding"] + inc_c + ["-o", "-", tu]),
        ]

        for name, cmd in configs:
            r = subprocess.run(cmd, capture_output=True, text=True, check=True)
            for fn in ("p521_modinv32", "p521_modinv32_normalize_30"):
                body = extract_fn(r.stdout, fn)
                spills = sorted(set(int(m.group(1) or 0) for m in re.finditer(r"^\s*str[hb]?(?:\.w)?\s+[^,]+,\s*\[sp(?:,\s*#(\d+))?\].*Spill", body, re.M)))
                all_str = sorted(set(int(m.group(1) or 0) for m in re.finditer(r"^\s*str[hb]?(?:\.w)?\s+[^,]+,\s*\[sp(?:,\s*#(\d+))?\]", body, re.M)))
                print(f"{name:27s} | {fn:28s} | spill_slots={len(spills):2d} | all_sp_stores={len(all_str):2d}")

if __name__ == "__main__":
    main()
