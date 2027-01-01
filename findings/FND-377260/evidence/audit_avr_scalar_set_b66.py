#!/usr/bin/env python3
"""Reproducible avr-gcc 7.3.0 audit of p521_scalar_set_b66 hi!=0 lowering."""
import os, re, sys, subprocess, tempfile

REPO = sys.argv[1] if len(sys.argv) > 1 else "/tmp/verify_libsecp521r1/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258"
STUB_INC = sys.argv[2] if len(sys.argv) > 2 else "/tmp/avr_stubs"

os.makedirs(STUB_INC, exist_ok=True)
for hdr in ("stdio.h", "stdlib.h", "string.h"):
    p = os.path.join(STUB_INC, hdr)
    if not os.path.exists(p):
        with open(p, "w") as f:
            if hdr == "string.h":
                f.write("#include <stddef.h>\nvoid *memcpy(void*,const void*,size_t);\nvoid *memset(void*,int,size_t);\nint memcmp(const void*,const void*,size_t);\n")
            elif hdr == "stdlib.h":
                f.write("#include <stddef.h>\nvoid abort(void);\nvoid *malloc(size_t);\nvoid free(void*);\n")
            else:
                f.write("#include <stddef.h>\ntypedef struct _FILE FILE;\nextern FILE *stderr;\nint fprintf(FILE*,const char*,...);\n")

with tempfile.TemporaryDirectory() as td:
    for backend, extra in [("21x25", []), ("9x58", ["-DUSE_FORCE_WIDEMUL_INT128_STRUCT=1"])]:
        for opt in ("-O1", "-O2", "-O3", "-Os"):
            asm_p = os.path.join(td, f"avr_{backend}_{opt[1:]}.s")
            cmd = [
                "avr-gcc", "-mmcu=atmega2560", "-ffreestanding", opt, "-S", "-g",
                "-DECMULT_WINDOW_SIZE=2", "-DCOMB_BLOCKS=1", "-DCOMB_TEETH=4",
                "-DENABLE_MODULE_SCHNORRSIG", "-DENABLE_MODULE_EXTRAKEYS",
                "-DENABLE_MODULE_HD", "-DENABLE_MODULE_SILENTPAYMENTS",
                f"-I{REPO}/include", f"-I{REPO}/src",
                f"-I{REPO}/p521/include", f"-I{REPO}/p521/src",
                "-isystem", STUB_INC,
                *extra,
                os.path.join(REPO, "p521/src/secp521r1.c"),
                "-o", asm_p,
            ]
            subprocess.run(cmd, check=True)
            with open(asm_p) as f:
                txt = f.read()
            for m in re.finditer(r'^(p521_scalar_set_b66[^:\s]*):\n(.*?)\.size\s+\1,', txt, re.M | re.S):
                fn, body = m.group(1), m.group(2)
                cmpdi = len(re.findall(r'\bcall\s+__cmpdi2_s8\b', body))
                breq = len(re.findall(r'\b(?:breq|brne)\b', body))
                print(f"{backend:5s} {opt:3s} | {fn:36s} | __cmpdi2_s8={cmpdi} | breq/brne={breq}")
