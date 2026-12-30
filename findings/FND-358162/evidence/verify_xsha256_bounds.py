#!/usr/bin/env python3
"""Reproducible witness for FND-358162 (xSHA256 output-length 1..2^37 guard omission).

Usage:
  python3 verify_xsha256_bounds.py --ref-dir <path/to/bip-schnorr-secp521r1>
  python3 verify_xsha256_bounds.py  (runs standalone arithmetic witness if --ref-dir omitted)
"""
from __future__ import annotations

import argparse
import pathlib
import sys


def lean_rocq_int_to_bytes(x: int, length: int) -> bytes:
    """Exact bit-truncation model of Lean 4 L33-34 and Rocq L96-97 int_to_bytes."""
    return bytes((x >> (8 * (length - 1 - i))) & 0xFF for i in range(length))


def main() -> int:
    ap = argparse.ArgumentParser(description="Verify FND-358162 xSHA256 bounds discrepancy")
    ap.add_argument("--ref-dir", type=str, default="", help="Path to pinned bip-schnorr-secp521r1 directory containing reference.py")
    args = ap.parse_args()

    # 1. Verify modular truncation in Lean 4 / Rocq int_to_bytes
    assert lean_rocq_int_to_bytes(2**32, 4) == lean_rocq_int_to_bytes(0, 4) == b"\x00\x00\x00\x00"
    assert (0 + 31) // 32 == 0
    assert (-1 + 31) // 32 == 0
    assert (-100 + 31) // 32 == -3
    assert list(range((0 + 31) // 32)) == []
    assert list(range((-1 + 31) // 32)) == []
    assert list(range((-100 + 31) // 32)) == []

    # 2. Verify Python int.to_bytes raises OverflowError at i = 2^32 (l > 2^37)
    try:
        (2**32).to_bytes(4, byteorder="big")
        raise AssertionError("expected OverflowError for (2**32).to_bytes(4, 'big')")
    except OverflowError:
        pass

    # 3. If pinned reference.py directory is supplied, verify directly against reference.xsha256
    if args.ref_dir:
        ref_dir = pathlib.Path(args.ref_dir).resolve()
        sys.path.insert(0, str(ref_dir))
        import reference as ref  # type: ignore[import-not-found]

        for bad_len in (0, -1, -100):
            out = ref.xsha256("secp521r1-schnorr/aux", b"abc", bad_len)
            assert out == b"", f"expected b'' for length={bad_len}, got {out!r}"
        try:
            ref.int_to_bytes(2**32, 4)
            raise AssertionError("expected OverflowError from reference.int_to_bytes(2**32, 4)")
        except OverflowError:
            pass
        print("[PASS] reference.py: xsha256 silently returns b'' for l in {0, -1, -100} and int_to_bytes(2**32, 4) raises OverflowError")
    else:
        print("[PASS] standalone model: int_to_bytes(2^32, 4) wraps to 00000000 in Lean/Rocq vs OverflowError in Python; range((l+31)//32) is empty for l <= 0")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
