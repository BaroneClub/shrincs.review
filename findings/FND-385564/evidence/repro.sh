#!/bin/sh
# Usage: bash repro.sh <clean checkout of rbitcoin-org/libsecp521r1 at 5576d1da62415864b2046e0e208ad63f89d95258>
# Uses a scratch copy for the two mutants; the checkout is not changed.
set -u
R=$(cd "$1" && pwd); W=$(mktemp -d)
bld() { ${CC:-gcc} -O2 -std=c89 -I$1/p521/include -I$1/p521/src -I$1/src $3 $1/p521/src/tests.c -o $2 2>/dev/null; }
run() { s=$(date +%s%N); "$W/$1" $2 >$W/o 2>&1; r=$?; echo "$1 count=$2 rc=$r $(( ($(date +%s%N)-s)/1000000 ))ms :: $(tail -1 $W/o)"; }
bld $R $W/clean ""; bld $R $W/clean_int64 -DUSE_FORCE_WIDEMUL_INT64
for n in 64 1073741824 2147483647; do run clean $n; run clean_int64 $n; done
cp -r $R $W/m1; sed -i '215s/return -1/return 1/' $W/m1/p521/src/field_9x58_impl.h; bld $W/m1 $W/mutant_cmp_var ""
cp -r $R $W/m2; sed -i '366s/~mask0/0/' $W/m2/p521/src/field_9x58_impl.h; bld $W/m2 $W/mutant_storage_cmov ""
for n in 64 1 1073741824 2147483647; do run mutant_cmp_var $n; run mutant_storage_cmov $n; done
${CC:-gcc} -O1 -g -fsanitize=undefined -std=c89 -I$R/p521/include -I$R/p521/src -I$R/src $R/p521/src/tests.c -o $W/ubsan 2>/dev/null
$W/ubsan 1073741824 2>&1 | sed "s#$R/##"
