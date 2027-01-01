#!/bin/bash
# Proof: check_all() in p521/tools/reference.py (libsecp521r1 @5576d1da) checks only with bare assert.
# Under python3 -O or PYTHONOPTIMIZE=1 a broken reference implementation prints "ALL ... MATCH ... bit-for-bit!" and exits 0.
# Usage: run_mutant.sh <path to a copy of p521/>
set -u
cd "$1"
sed -i '197s|\[r_enc, pk_enc, msg\]|[pk_enc, r_enc, msg]|' tools/reference.py   # swap challenge inputs
sed -n 197p tools/reference.py
echo "--- python3:"; python3 -I tools/reference.py 2>&1 | tail -3; echo "rc=${PIPESTATUS[0]}"
echo "--- python3 -O:"; python3 -I -O tools/reference.py 2>&1; echo "rc=$?"
echo "--- PYTHONOPTIMIZE=1 python3:"; PYTHONOPTIMIZE=1 python3 tools/reference.py 2>&1; echo "rc=$?"
