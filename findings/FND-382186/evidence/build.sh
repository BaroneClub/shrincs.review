#!/bin/bash
# Rebuild unmodified pinned p521/src/secp521r1.c with Neon's flags, two clang releases.
set -e
R=/home/claude/ops37/up
OUT=/home/claude/ops37/asm
mkdir -p $OUT
ZR=$(python3 -c "import ziglang,os;print(os.path.dirname(ziglang.__file__))")
declare -A CC
CC[c18]="clang-18"
CC[c22]="python3 -m ziglang clang"
declare -A RES
RES[c18]=$(clang-18 -print-resource-dir)/include
RES[c22]=$ZR/lib/include
COMMON="-ffreestanding -nostdinc -isystem /home/claude/ops37/sysinc -I$R/p521/include -I$R/p521/src -I$R/src -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_SILENTPAYMENTS -std=c89 -g -S"
AVR21="--target=avr -mmcu=atmega2560 -DECMULT_WINDOW_SIZE=4 -DCOMB_BLOCKS=11 -DCOMB_TEETH=4 -DUSE_FORCE_WIDEMUL_INT64"
AVR9="--target=avr -mmcu=atmega2560 -DECMULT_WINDOW_SIZE=4 -DCOMB_BLOCKS=11 -DCOMB_TEETH=4 -DUSE_FORCE_WIDEMUL_INT128_STRUCT"
LA9="--target=loongarch32-unknown-elf -DECMULT_WINDOW_SIZE=13 -DUSE_FORCE_WIDEMUL_INT128_STRUCT"
for c in c18 c22; do
  for O in O1 O2 O3 Os; do
    for b in AVR21 AVR9 LA9; do
      f=$OUT/${c}_${b}_${O}.s
      ${CC[$c]} -isystem ${RES[$c]} $COMMON -$O ${!b} $R/p521/src/secp521r1.c -o $f 2> $OUT/${c}_${b}_${O}.err || echo "FAIL $c $b $O"
    done
  done
done
ls $OUT/*.s | wc -l
