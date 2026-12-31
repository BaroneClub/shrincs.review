#!/usr/bin/env python3
"""Compare base_2b between pinned bitcoin-gsr/shrincs-gsr@83ec6cc7 (impl/shrincs.py)
and pinned SHRINCS/shrincs-bip@aba7b302 (impl/shrincs.py) by importing both files directly.

Usage:
  python3 compare_base_2b.py <path/to/gsr/impl/shrincs.py> <path/to/bip/impl/shrincs.py>
"""
import importlib.util
import sys


def load_mod(name: str, path: str):
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    assert spec and spec.loader
    spec.loader.exec_module(mod)
    return mod


def call_base_2b(fn, x: bytes, b: int, outlen: int):
    try:
        return ("RETURN", fn(x, b, outlen))
    except Exception as exc:
        return ("RAISE", type(exc).__name__)


def main() -> int:
    if len(sys.argv) != 3:
        print("usage: compare_base_2b.py <gsr_shrincs.py> <r4_shrincs.py>", file=sys.stderr)
        return 2
    gsr = load_mod("gsr_shrincs", sys.argv[1])
    r4 = load_mod("r4_shrincs", sys.argv[2])

    x16 = bytes(range(0x10, 0x20))
    cases = [
        ("b=0, outlen=3", b"\x01", 0, 3),
        ("empty x, outlen=0", b"", 4, 0),
        ("short x (16B < 20B), b=4, outlen=40", x16, 4, 40),
        ("control (16B, b=4, outlen=32)", x16, 4, 32),
    ]
    for label, x, b, outlen in cases:
        gr = call_base_2b(gsr.base_2b, x, b, outlen)
        rr = call_base_2b(r4.base_2b, x, b, outlen)
        print(f"{label}: gsr={gr} | r4={rr} | match={gr == rr}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
