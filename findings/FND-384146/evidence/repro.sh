#!/bin/bash
# usage: repro.sh <libsecp521r1 checkout at 5576d1da>. Compiles p521/src/secp521r1.c for x86-32 with and without CMOV and prints
# every conditional jump / CMOV of four functions, with the source line clang attaches to it (-g .loc).
R="$1/p521"; CC=${CC:-clang-18}; cd "$(dirname "$0")"; mkdir -p out stub
printf 'typedef struct _FILE FILE; extern FILE *stderr; int fprintf(FILE *, const char *, ...);\n' > stub/stdio.h
printf '#include <stddef.h>\nvoid *malloc(size_t); void free(void *); void abort(void);\n' > stub/stdlib.h
printf '#include <stddef.h>\nvoid *memcpy(void *, const void *, size_t); void *memmove(void *, const void *, size_t); void *memset(void *, int, size_t); int memcmp(const void *, const void *, size_t);\n' > stub/string.h
M="-DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_SILENTPAYMENTS"
$CC --version | head -1; git -C "$1" rev-parse HEAD
for w in INT64 INT128_STRUCT; do for m in i586 pentium-mmx i686; do for o in O1 O2 O3 Os Oz; do
 s=out/$w.$m.$o.s; $CC --target=i386-unknown-linux-gnu -march=$m -$o -g -std=c89 -ffreestanding -nostdlibinc -DUSE_FORCE_WIDEMUL_$w $M -Istub -I$R/include -I$R/src -I$R/../src -S $R/src/secp521r1.c -o $s 2>out/err || { tail -3 out/err; continue; }
 python3 -I - $s $w $m $o <<'P'
import re,sys
s,w,m,o=sys.argv[1:]
T=open(s).read().split('\n'); files={}
for l in T:
    x=re.match(r'\s*\.file\s+(\d+)\s+(?:"[^"]*"\s+)?"([^"]+)"',l)
    if x: files[x[1]]=x[2].split('/')[-1]
want={'p521_scalar_set_b66_seckey':[('scalar_impl.h',230),('scalar_impl.h',231)],'secp521r1_ec_seckey_tweak_add_helper':[('p521_impl.h',664)],'secp521r1_ec_seckey_tweak_mul':[('p521_impl.h',720)],'secp521r1_adaptor_extract':[('main_impl.h',309)]}
fn=None;loc=None;r={f:[] for f in want};seen=set()
for l in T:
    x=re.match(r'^([A-Za-z_]\w*):',l)
    if x: fn=x[1]; seen.add(fn)
    x=re.match(r'\s*\.loc\s+(\d+)\s+(\d+)',l)
    if x: loc=(files.get(x[1]),int(x[2]))
    if fn in want and re.match(r'\s*(j(?!mp)[a-z]+|cmov[a-z]+|set[a-z]+)\s',l) and loc in want[fn]: r[fn].append(l.split()[0])
print(w,m,o,' | '.join('%s: %s'%(f.replace('secp521r1_','').replace('p521_scalar_',''),(','.join(r[f]) or 'none') if f in seen else 'inlined') for f in want))
P
done; done; done
