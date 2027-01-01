#!/bin/bash
# usage: reproduce.sh <libsecp521r1 checkout at 5576d1da>   (works on copies under mktemp; checkout unchanged)
set -u
SRC=$(cd "$1" && pwd); W=$(mktemp -d)
F="-std=c89 -pedantic -Wno-long-long -Iinclude -Isrc -I../src"
git -C "$SRC" rev-parse HEAD; git -C "$SRC" rev-parse HEAD:p521/src/tests.c
grep -nE 'atoi|g_count' "$SRC/p521/src/tests.c"
cp -r "$SRC" "$W/orig"; cp -r "$SRC" "$W/mut"
# seeded bug: split_g word 2 uses the wrong shift (w0 + w1*2^261 != w)
sed -i '604s/<< 59/<< 58/' "$W/mut/p521/src/scalar_impl.h"
diff "$W/orig/p521/src/scalar_impl.h" "$W/mut/p521/src/scalar_impl.h"
for cc in gcc clang; do $cc --version | head -1
 for t in orig mut; do for v in "" -DVERIFY; do
  cd "$W/$t/p521"; $cc -O2 $F $v src/tests.c -o "$W/t" || exit 1
  for n in 1 64 1073741824 2147483647; do s=$(date +%s%N)
   "$W/t" $n >"$W/o" 2>&1; r=$?
   echo "$t $v count=$n exit=$r ms=$(( ($(date +%s%N)-s)/1000000 )) | $(tail -1 "$W/o")"; done
  # 2^29: field and scalar loops skipped, group loop long, so stop after 5 s
  timeout 5 stdbuf -oL "$W/t" 536870912 2>&1 | sed "s/^/$t $v count=536870912 (stopped at 5 s) | /"
 done; done; done 2>/dev/null
echo "--- UBSan, unmodified source, count=2147483647"
cd "$W/orig/p521"; gcc -O1 -fsanitize=undefined $F src/tests.c -o "$W/ub" && "$W/ub" 2147483647 2>&1; echo "exit=$?"
