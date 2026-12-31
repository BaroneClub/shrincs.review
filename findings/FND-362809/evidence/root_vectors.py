#!/usr/bin/env python3
"""Independent byte-level checks for the Waystone P2MR root equality question.

This is a clean-room model written for this task. It reads JSON as data and does
not import or execute any upstream Python module.
"""
from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

NODE_ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("/work/scratch/bitcoin-dev")


def compact_size(n: int) -> bytes:
    assert 0 <= n < (1 << 64)
    if n < 253:
        return bytes([n])
    if n <= 0xFFFF:
        return b"\xfd" + n.to_bytes(2, "little")
    if n <= 0xFFFFFFFF:
        return b"\xfe" + n.to_bytes(4, "little")
    return b"\xff" + n.to_bytes(8, "little")


def tagged_hash(tag: str, msg: bytes) -> bytes:
    tag_hash = hashlib.sha256(tag.encode("ascii")).digest()
    return hashlib.sha256(tag_hash + tag_hash + msg).digest()


def leaf_hash(version: int, script: bytes) -> bytes:
    assert 0 <= version <= 255
    return tagged_hash("TapLeaf", bytes([version]) + compact_size(len(script)) + script)


def branch_hash(a: bytes, b: bytes) -> bytes:
    assert len(a) == len(b) == 32
    left, right = (a, b) if a < b else (b, a)
    return tagged_hash("TapBranch", left + right)


def merkle_root(version: int, script: bytes, path: bytes) -> bytes:
    assert len(path) % 32 == 0
    assert len(path) <= 32 * 128
    k = leaf_hash(version, script)
    for pos in range(0, len(path), 32):
        k = branch_hash(k, path[pos:pos + 32])
    return k


def one_bit_variants(value: bytes):
    for byte_pos in range(32):
        for bit_pos in range(8):
            changed = bytearray(value)
            changed[byte_pos] ^= 1 << bit_pos
            yield byte_pos, bit_pos, bytes(changed)


def check_spec_boundaries() -> None:
    cases = [
        (0, 0xC2, b"\x51", b""),
        (1, 0xC2, b"\x51", bytes(range(32))),
        (2, 0xC3, b"\x52", bytes(range(32)) + bytes(range(31, -1, -1))),
        (128, 0xC2, b"\x51", b"".join(hashlib.sha256(b"sibling-" + bytes([i])).digest() for i in range(128))),
    ]
    totals = {"controls": 0, "program_flips": 0, "root_flips": 0, "prefix_mutant_accepts": 0}
    for depth, version, script, path in cases:
        k_m = merkle_root(version, script, path)
        assert len(k_m) == 32
        script_pub_key = b"\x52\x20" + k_m
        assert len(script_pub_key) == 34
        r = script_pub_key[2:34]
        assert r == k_m
        assert k_m[::-1] != k_m  # Makes the no-reversal assertion non-vacuous.
        totals["controls"] += 1
        for _, _, changed_r in one_bit_variants(r):
            assert changed_r != k_m
            totals["program_flips"] += 1
            # A deliberately weakened 31-byte comparator accepts precisely the
            # eight changes in byte 31, showing the full-width test has teeth.
            if changed_r[:31] == k_m[:31]:
                totals["prefix_mutant_accepts"] += 1
        for _, _, changed_root in one_bit_variants(k_m):
            assert changed_root != r
            totals["root_flips"] += 1
        print(f"spec depth={depth}: exact control accepted; all 256 r flips and all 256 k_m flips differ; reversed root differs")
    assert totals == {"controls": 4, "program_flips": 1024, "root_flips": 1024, "prefix_mutant_accepts": 32}
    print("spec totals:", totals)


class Reader:
    def __init__(self, raw: bytes):
        self.raw = raw
        self.pos = 0

    def take(self, n: int) -> bytes:
        assert n >= 0 and self.pos + n <= len(self.raw)
        out = self.raw[self.pos:self.pos + n]
        self.pos += n
        return out

    def number(self, n: int) -> int:
        return int.from_bytes(self.take(n), "little")

    def varint(self) -> int:
        first = self.number(1)
        if first < 253:
            return first
        width = {253: 2, 254: 4, 255: 8}[first]
        return self.number(width)

    def blob(self) -> bytes:
        return self.take(self.varint())

    def done(self) -> None:
        assert self.pos == len(self.raw), (self.pos, len(self.raw))


def parse_prevout(hex_text: str) -> tuple[int, bytes]:
    r = Reader(bytes.fromhex(hex_text))
    value = r.number(8)
    script = r.blob()
    r.done()
    return value, script


def parse_transaction(hex_text: str) -> list[list[bytes]]:
    r = Reader(bytes.fromhex(hex_text))
    r.take(4)  # version
    has_witness = r.raw[r.pos:r.pos + 2] == b"\x00\x01"
    if has_witness:
        r.take(2)
    input_count = r.varint()
    for _ in range(input_count):
        r.take(32 + 4)
        r.blob()  # scriptSig
        r.take(4)
    output_count = r.varint()
    for _ in range(output_count):
        r.take(8)
        r.blob()
    witnesses: list[list[bytes]] = []
    if has_witness:
        for _ in range(input_count):
            witnesses.append([r.blob() for _ in range(r.varint())])
    r.take(4)  # locktime
    r.done()
    return witnesses


def check_node_vectors() -> None:
    path = NODE_ROOT / "src/test/data/p2mr_script_vectors.json"
    rows = json.loads(path.read_text())
    valid = mismatches = well_formed = skipped = 0
    mismatch_names = []
    mismatch_metrics = []
    first31_same_decision = 0
    programs = set()
    op_true_base = None
    for row in rows:
        _, script_pub_key = parse_prevout(row["prevout"])
        assert len(script_pub_key) == 34 and script_pub_key[:2] == b"\x52\x20"
        expected_root = script_pub_key[2:34]
        programs.add(expected_root)
        witnesses = parse_transaction(row["tx"])
        assert len(witnesses) == 1
        stack = list(witnesses[0])
        if len(stack) >= 3 and stack[-1].startswith(b"\x50"):
            stack.pop()
        if len(stack) < 2:
            skipped += 1
            continue
        control, script = stack[-1], stack[-2]
        if not (1 <= len(control) <= 4097 and (len(control) - 1) % 32 == 0):
            skipped += 1
            continue
        if not (control[0] & 1):
            skipped += 1
            continue
        well_formed += 1
        actual_root = merkle_root(control[0] & 0xFE, script, control[1:])
        equal = actual_root == expected_root
        if (actual_root[:31] == expected_root[:31]) == equal:
            first31_same_decision += 1
        # Once framing and the control bit pass, interpreter.cpp checks this
        # equality before any leaf-version dispatch or script execution. Thus
        # every other expected result requires a matching root.
        assert equal == (row["error"] != "Witness program hash mismatch"), row["comment"]
        if row["error"] is None:
            valid += 1
        if row["error"] == "Witness program hash mismatch":
            mismatches += 1
            mismatch_names.append(row["comment"])
            agreeing_bytes = sum(a == b for a, b in zip(actual_root, expected_root))
            differing_bits = sum((a ^ b).bit_count() for a, b in zip(actual_root, expected_root))
            mismatch_metrics.append((row["comment"], agreeing_bytes, differing_bits, actual_root[:31] == expected_root[:31]))
        if row["comment"] == "no signature in the ECC leaf version":
            op_true_base = (actual_root, expected_root, script)
    assert len(rows) == 152
    assert valid == 46
    assert mismatches == 6
    print(f"node vectors: rows={len(rows)}, valid root matches={valid}/46, expected-mismatch rows with actual mismatch={mismatches}/6, other well-formed rows={well_formed}, pre-root skipped={skipped}")
    print("expected-mismatch cases:", mismatch_names)
    for metric in mismatch_metrics:
        print("mismatch distance (agreeing bytes, differing bits, first31 equal):", metric)
    assert all(not prefix for _, _, _, prefix in mismatch_metrics)
    assert first31_same_decision == well_formed
    assert len(programs) == 1
    print(f"unique previous-output programs across all 152 rows = {len(programs)}")
    print(f"first31 comparator gives the full comparison's accept/reject decision on {first31_same_decision}/{well_formed} well-formed rows")
    assert op_true_base is not None
    actual_root, expected_root, script = op_true_base
    assert actual_root == expected_root and script == b"\x51"
    near_miss = bytearray(expected_root)
    near_miss[31] ^= 1
    assert actual_root != bytes(near_miss)
    assert actual_root[:31] == bytes(near_miss[:31])
    print("OP_TRUE near miss: root =", actual_root.hex())
    print("OP_TRUE near miss: last-byte-flipped program =", bytes(near_miss).hex())
    print("OP_TRUE near miss: full equality rejects; first31 comparator passes and OP_TRUE needs no signature")


def check_hybrid_vectors() -> None:
    path = NODE_ROOT / "src/test/data/p2mr_hybrid_secp256k1_vectors.json"
    document = json.loads(path.read_text())
    rows = document["vectors"]
    for row in rows:
        control = bytes.fromhex(row["control_block"])
        script = bytes.fromhex(row["leaf_script"])
        expected_root = bytes.fromhex(row["merkle_root"])
        script_pub_key = bytes.fromhex(row["script_pubkey"])
        assert script_pub_key == b"\x52\x20" + expected_root
        assert merkle_root(row["leaf_version"], script, control[1:]) == expected_root
    print(f"hybrid vectors: all {len(rows)}/{len(rows)} programs equal the honest computed root; no near-miss row")


if __name__ == "__main__":
    check_spec_boundaries()
    check_node_vectors()
    check_hybrid_vectors()
