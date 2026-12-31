# Evidence for FND-359029

Command (outside the sandbox, own code only, no pinned code executed):
`agent-tools/py.sh fnd359029/evidence/leafver_class.py > output.txt` (python3 -I, 4 GB cap).

`leafver_class.py` is my own table of which bytes can be the first executed opcode of a segwit v0 (P2WSH)
witnessScript that succeeds (with any initial witness stack, an empty altstack and no open IF). It checks itself by
rebuilding BIP341's even leaf-version list from the same rule (v and v|1 both not valid first, v != 0x50), then
compares the single-byte set (minus 0x50, 0xc0, 0xc1) with the list at bip-waystone.md L264.

The three context rules come from bitcoin-dev d8b78453 src/script/interpreter.cpp (blob 2f398930):
OP_ELSE L751-754 and OP_ENDIF L759-762 fail with an empty vfExec; OP_FROMALTSTACK L800-803 fails with an empty
altstack; the altstack is a local vector declared empty in EvalScript at L539.

Output: see output.txt (only 0x6c differs).
