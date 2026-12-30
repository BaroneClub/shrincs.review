#!/usr/bin/env python3
"""Reproducible witness for bip-waystone.md P2MR helper and leaf_version 0x50 checks.

Implements the normative P2MR validation rules from bip-waystone.md (lines 65-82)
and the inline Python3 wallet helpers from bip-waystone.md (lines 109-164) at
commit e656aaba7c9838165a531de302e754f3c4307cac, using CompactSize-prefixed
ser_script as specified in BIP341 (bip-0341.mediawiki, line 204).
"""
import hashlib


def compact_size(n: int) -> bytes:
    if n < 253:
        return bytes([n])
    if n <= 0xFFFF:
        return b"\xfd" + n.to_bytes(2, "little")
    if n <= 0xFFFFFFFF:
        return b"\xfe" + n.to_bytes(4, "little")
    return b"\xff" + n.to_bytes(8, "little")


def ser_script(s: bytes) -> bytes:
    return compact_size(len(s)) + s


def tagged_hash(tag: str, msg: bytes) -> bytes:
    tag_hash = hashlib.sha256(tag.encode()).digest()
    return hashlib.sha256(tag_hash + tag_hash + msg).digest()


def taproot_tree_helper(script_tree):
    if isinstance(script_tree, tuple):
        leaf_version, script = script_tree
        h = tagged_hash("TapLeaf", bytes([leaf_version]) + ser_script(script))
        return ([((leaf_version, script), bytes())], h)
    left, left_h = taproot_tree_helper(script_tree[0])
    right, right_h = taproot_tree_helper(script_tree[1])
    ret = [(l, c + right_h) for l, c in left] + [(l, c + left_h) for l, c in right]
    if right_h < left_h:
        left_h, right_h = right_h, left_h
    return (ret, tagged_hash("TapBranch", left_h + right_h))


def p2mr_output_script(script_tree):
    info, h = taproot_tree_helper(script_tree)
    if any(len(path) > 32 * 128 for _, path in info):
        raise ValueError("Merkle path exceeds 128 levels")
    return bytes([0x52, 0x20]) + h


def p2mr_sign_script(script_tree, script_num, inputs):
    info, _ = taproot_tree_helper(script_tree)
    (leaf_version, script), path = info[script_num]
    control_block = bytes([leaf_version]) + path
    return inputs + [script, control_block]


def p2mr_validate(spk: bytes, witness: list[bytes]) -> tuple[bool, str]:
    """Normative P2MR validation per bip-waystone.md lines 65-82."""
    assert len(spk) == 34 and spk[:2] == b"\x52\x20"
    r = spk[2:]
    w = list(witness)
    # Line 67: single non-iterative annex removal
    if len(w) >= 2 and len(w[-1]) > 0 and w[-1][0] == 0x50:
        w.pop()
    # Line 68: empty or 1 element fails
    if len(w) <= 1:
        return False, "fail:L68_witness_too_short"
    # Line 69: control block c must have length 1 + 32*m with 0 <= m <= 128
    c = w.pop()
    if len(c) == 0 or (len(c) - 1) % 32 != 0:
        return False, "fail:L69_bad_control_block_len"
    m = (len(c) - 1) // 32
    if m > 128:
        return False, "fail:L69_merkle_depth_gt_128"
    # Lines 70-71: script s and leaf version v = c[0]
    s = w.pop()
    v = c[0]
    # Lines 72-78: TapLeaf / TapBranch Merkle proof
    k = tagged_hash("TapLeaf", bytes([v]) + ser_script(s))
    for j in range(m):
        e = c[1 + 32 * j : 33 + 32 * j]
        k = tagged_hash("TapBranch", k + e) if k < e else tagged_hash("TapBranch", e + k)
    if k != r:
        return False, "fail:L78_merkle_root_mismatch"
    # Line 79 & 82: undefined leaf versions (everything except 0xc2) succeed immediately
    if v != 0xC2:
        return True, f"succeed:L79_undefined_leaf_version_0x{v:02x}"
    return True, "execute:L80_wayscript_0xc2"


def main() -> None:
    # 1. leaf_version == 0x50 accepted by both helpers; witness fails without annex
    tree_50 = (0x50, b"\x51")  # OP_TRUE (length 1)
    spk_50 = p2mr_output_script(tree_50)
    w_empty = p2mr_sign_script(tree_50, 0, [])
    ok_empty, reason_empty = p2mr_validate(spk_50, w_empty)
    assert not ok_empty and reason_empty == "fail:L68_witness_too_short"

    # Non-empty inputs: after L67 strips control block, >=2 items remain; fails L78 (len(s)==1)
    w_nonempty_1b = p2mr_sign_script(tree_50, 0, [b"\x01"])
    ok_ne1, reason_ne1 = p2mr_validate(spk_50, w_nonempty_1b)
    assert not ok_ne1 and reason_ne1 == "fail:L78_merkle_root_mismatch"

    # Non-empty inputs with 2-byte script: after L67 strips control block, script fails L69 length
    tree_50_2b = (0x50, b"\x51\x51")
    spk_50_2b = p2mr_output_script(tree_50_2b)
    w_nonempty_2b = p2mr_sign_script(tree_50_2b, 0, [b"\x01"])
    ok_ne2, reason_ne2 = p2mr_validate(spk_50_2b, w_nonempty_2b)
    assert not ok_ne2 and reason_ne2 == "fail:L69_bad_control_block_len"

    # Appending dummy annex b"\x50": L67 strips dummy annex once, L72-78 verifies root, L79 succeeds
    ok_annex, reason_annex = p2mr_validate(spk_50, w_empty + [b"\x50"])
    assert ok_annex and reason_annex == "succeed:L79_undefined_leaf_version_0x50"

    # 2. Depth-129 tree: p2mr_output_script raises ValueError (L144-145), p2mr_sign_script succeeds
    tree_129 = (0xC2, b"\x51")
    for i in range(129):
        tree_129 = [tree_129, (0xC2, b"\x51" + bytes([i % 256]))]
    try:
        p2mr_output_script(tree_129)
        raise AssertionError("expected ValueError for depth 129")
    except ValueError:
        pass
    w_129 = p2mr_sign_script(tree_129, 0, [])
    assert len(w_129[-1]) == 1 + 32 * 129
    _, root_129 = taproot_tree_helper(tree_129)
    ok_129, reason_129 = p2mr_validate(b"\x52\x20" + root_129, w_129)
    assert not ok_129 and reason_129 == "fail:L69_merkle_depth_gt_128"

    print(
        f"PASS: 0x50 empty={reason_empty}, 0x50 nonempty_1b={reason_ne1}, "
        f"0x50 nonempty_2b={reason_ne2}, 0x50 dummy_annex={reason_annex}, "
        f"depth129_sign_len={len(w_129[-1])} ({reason_129})"
    )


if __name__ == "__main__":
    main()
