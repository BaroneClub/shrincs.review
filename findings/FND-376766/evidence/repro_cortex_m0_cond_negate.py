#!/usr/bin/env python3
"""Reproducer for Cortex-M0 Thumb-1 branch lowering of p521_scalar_cond_negate L543.

Compiles unmodified rbitcoin-org/libsecp521r1@5576d1da6241 (p521/src/secp521r1.c)
with two separate translation units:
  - w_cn:         returns p521_scalar_cond_negate(r, flag)  (sign-consuming caller)
  - w_cn_discard: (void)p521_scalar_cond_negate(r, flag)    (sign-discarding caller, like ctime_tests.c:102)
across clang-18 (thumbv6m -O1/-O2/-O3/-Os/-Oz), arm-none-eabi-gcc 13.2.1
(-mcpu=cortex-m0 -mthumb -O1/-O2/-O3/-Os), and Cortex-M3 / x86-64 controls.
"""
import os, re, subprocess, sys, tempfile

BRANCH_RE = re.compile(
    r"^\s*(b(?:eq|ne|cs|hs|cc|lo|mi|pl|vs|vc|hi|ls|ge|lt|gt|le)(?:\.[nw])?|cbz|cbnz|it[te]{0,3}|j[a-z]{1,3})\b",
    re.I,
)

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

def check_tu(cmd_prefix, tu_path: str, fn_name: str):
    r = subprocess.run(cmd_prefix + [tu_path], capture_output=True, text=True, check=True)
    asm = r.stdout
    fns = [fn_name] + re.findall(r"^(p521_scalar_cond_negate[^\s:]*):", asm, re.M)
    found = {}
    for f in fns:
        fa = extract_fn(asm, f)
        brs = [l.strip() for l in fa.splitlines() if BRANCH_RE.match(l)]
        if brs:
            found[f] = brs
    return found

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
        tu_keep = os.path.join(td, "tu_w_cn.c")
        tu_disc = os.path.join(td, "tu_w_cn_discard.c")
        open(tu_keep, "w").write('#include "p521/src/secp521r1.c"\nint w_cn(p521_scalar *r, int flag) { return p521_scalar_cond_negate(r, flag); }\n')
        open(tu_disc, "w").write('#include "p521/src/secp521r1.c"\nvoid w_cn_discard(p521_scalar *r, int flag) { (void)p521_scalar_cond_negate(r, flag); }\n')

        inc_clang = ["-I" + stub_dir, "-I" + root, "-I" + root + "/p521/include", "-I" + root + "/src"]
        inc_gcc = ["-I" + root, "-I" + root + "/p521/include", "-I" + root + "/src"]

        configs = [
            ("clang-18 thumbv6m -O1", ["clang-18", "--target=thumbv6m-none-eabi", "-mcpu=cortex-m0", "-O1", "-S", "-ffreestanding"] + inc_clang + ["-o", "-"]),
            ("clang-18 thumbv6m -O2", ["clang-18", "--target=thumbv6m-none-eabi", "-mcpu=cortex-m0", "-O2", "-S", "-ffreestanding"] + inc_clang + ["-o", "-"]),
            ("clang-18 thumbv6m -O3", ["clang-18", "--target=thumbv6m-none-eabi", "-mcpu=cortex-m0", "-O3", "-S", "-ffreestanding"] + inc_clang + ["-o", "-"]),
            ("clang-18 thumbv6m -Os", ["clang-18", "--target=thumbv6m-none-eabi", "-mcpu=cortex-m0", "-Os", "-S", "-ffreestanding"] + inc_clang + ["-o", "-"]),
            ("clang-18 thumbv6m -Oz", ["clang-18", "--target=thumbv6m-none-eabi", "-mcpu=cortex-m0", "-Oz", "-S", "-ffreestanding"] + inc_clang + ["-o", "-"]),
            ("gcc-13 cortex-m0 -O1", ["arm-none-eabi-gcc", "-mcpu=cortex-m0", "-mthumb", "-O1", "-S", "-ffreestanding"] + inc_gcc + ["-o", "-"]),
            ("gcc-13 cortex-m0 -O2", ["arm-none-eabi-gcc", "-mcpu=cortex-m0", "-mthumb", "-O2", "-S", "-ffreestanding"] + inc_gcc + ["-o", "-"]),
            ("gcc-13 cortex-m0 -O3", ["arm-none-eabi-gcc", "-mcpu=cortex-m0", "-mthumb", "-O3", "-S", "-ffreestanding"] + inc_gcc + ["-o", "-"]),
            ("gcc-13 cortex-m0 -Os", ["arm-none-eabi-gcc", "-mcpu=cortex-m0", "-mthumb", "-Os", "-S", "-ffreestanding"] + inc_gcc + ["-o", "-"]),
            ("CTRL clang-18 thumbv7m -O2", ["clang-18", "--target=thumbv7m-none-eabi", "-mcpu=cortex-m3", "-O2", "-S", "-ffreestanding"] + inc_clang + ["-o", "-"]),
            ("CTRL gcc-13 cortex-m3 -Os", ["arm-none-eabi-gcc", "-mcpu=cortex-m3", "-mthumb", "-Os", "-S", "-ffreestanding"] + inc_gcc + ["-o", "-"]),
            ("CTRL clang-18 x86_64 -O2", ["clang-18", "-O2", "-S"] + inc_gcc + ["-o", "-"]),
        ]

        for name, cmd in configs:
            b_keep = check_tu(cmd, tu_keep, "w_cn")
            b_disc = check_tu(cmd, tu_disc, "w_cn_discard")
            print(f"{name:27s} | w_cn={b_keep} | w_cn_discard={b_disc}")

if __name__ == "__main__":
    main()
