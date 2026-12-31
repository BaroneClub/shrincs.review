# Sandbox check for FND-358616

Command (run through agent-tools/sbx.sh: no network, no home directory, source read-only at /src, 2 cores, 10-minute limit):

    sbx.sh sandbox-scratch/k-12604 src-cache/ext-waystone-pr2-waystone python3 -I /work/run.py

/src/bip-waystone.md is BitcoinWaystone/bips bip-waystone.md at e656aaba7c9838165a531de302e754f3c4307cac,
git blob 5a058c6f8b4cdf093ff60449e61e902018ba35cd (checked with git hash-object). run.py (my own harness, in this folder)
extracts the four ```python blocks, executes them in order in one namespace with their original line numbers, then
calls tagged_hash and p2mr_output_script, and calls p2mr_output_script again after supplying hashlib. Output is in
output.txt.
