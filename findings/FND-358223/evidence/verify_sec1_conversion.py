#!/usr/bin/env python3
"""Reproducible witness for SEC 1 <-> point_to_bytes(P) conversion recipes in
bip-schnorr-secp521r1.md (L211-213) at commit 4e6529a7e412a38498730c7822c78ea8332fe367.

Implements the normative secp521r1 encoding/decoding algorithms from
bip-schnorr-secp521r1.md (L132-174) and the literal byte-replacement recipes
from L212-213, verifying:
  1. Forward L212 omits h_0 in {0x02, 0x03} and h_1 in {0x00, 0x01} checks:
     - Truncated 67-byte prefix of uncompressed SEC 1 (-G, h_0=0x04, odd Y) maps
       via (0x04 & 1) == 0 to valid even-Y header 0x08, decoding to +G.
     - Hybrid SEC 1 prefixes h_0=0x06 / 0x07 map to valid headers 0x08 / 0x0A.
     - Malformed h_1=0x02 with h_0=0x02 carries into bit 1 (8 + 0 + 2 = 0x0A),
       decoding via point_from_bytes to the valid curve point (0, y_odd).
     - Malformed h_1=0x04 with h_0=0x02 yields h=0x0C, which point_from_bytes rejects.
  2. Reverse L213 omits 8 <= h <= 11 checks:
     - Any 66-byte secret key sk = scalar_to_bytes(d) (h=0x10 or 0x14) maps
       deterministically to 0x02 || 0x00 || sk[1:66], exposing the low 520 bits
       of d (dropping the MSB d >> 520 stored in bit 2 of h) under a valid SEC 1
       compressed prefix. Roughly half of such outputs (e.g. d=2, d=2^520+1) also
       decompress to a valid secp521r1 point; others (e.g. d=3, d=2^520+7) are
       non-QR while still leaking 520/521 scalar bits.
     - Normative point_from_bytes (L160) still rejects sk directly.
"""
from typing import Optional, Tuple

P = 2**521 - 1
N = 0x1FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
B = 0x51953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00
G = (
    0xC6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66,
    0x11839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650,
)


def scalar_to_bytes(s: int) -> bytes:
    assert 0 <= s < N
    return bytes([16 + 4 * (s >> 520)]) + s.to_bytes(66, "big")[1:]


def point_to_bytes(pt: Tuple[int, int]) -> bytes:
    x, y = pt
    return bytes([8 + 2 * (y & 1) + (x >> 520)]) + x.to_bytes(66, "big")[1:]


def point_from_bytes(b: bytes) -> Optional[Tuple[int, int]]:
    if len(b) != 66:
        return None
    h = b[0]
    if h < 8 or h > 11:
        return None
    u = int.from_bytes(bytes([h & 1]) + b[1:], "big")
    if u >= P:
        return None
    c = (pow(u, 3, P) - 3 * u + B) % P
    y = pow(c, (P + 1) // 4, P)
    if pow(y, 2, P) != c:
        return None
    if (y & 1) != ((h >> 1) & 1):
        y = P - y
    return (u, y)


def sec1_compressed_decompress(b: bytes) -> Optional[Tuple[int, int]]:
    if len(b) != 67 or b[0] not in (0x02, 0x03):
        return None
    x = int.from_bytes(b[1:], "big")
    if x >= P:
        return None
    c = (pow(x, 3, P) - 3 * x + B) % P
    y = pow(c, (P + 1) // 4, P)
    if pow(y, 2, P) != c:
        return None
    if (y & 1) != (b[0] & 1):
        y = P - y
    return (x, y)


def sec1_to_bip_literal(b: bytes) -> bytes:
    """Literal forward recipe from bip-schnorr-secp521r1.md L212."""
    h0, h1 = b[0], b[1]
    return bytes([8 + 2 * (h0 & 1) + h1]) + b[2:]


def bip_to_sec1_literal(b: bytes) -> bytes:
    """Literal reverse recipe from bip-schnorr-secp521r1.md L213."""
    h = b[0]
    return bytes([2 + ((h >> 1) & 1), h & 1]) + b[1:]


def main() -> None:
    # 1a. Forward L212: truncated 67-byte prefix of uncompressed SEC 1 (-G, odd Y)
    neg_g = (G[0], P - G[1])
    assert (neg_g[1] & 1) == 1
    uncompressed_neg_g = b"\x04" + neg_g[0].to_bytes(66, "big") + neg_g[1].to_bytes(66, "big")
    assert len(uncompressed_neg_g) == 133
    trunc_bip = sec1_to_bip_literal(uncompressed_neg_g[:67])
    assert trunc_bip[0] == 0x08
    decoded = point_from_bytes(trunc_bip)
    assert decoded == G and decoded != neg_g

    # 1b. Forward L212: hybrid prefixes 0x06 / 0x07 map to valid headers 0x08 / 0x0A
    hyb6 = sec1_to_bip_literal(b"\x06" + G[0].to_bytes(66, "big"))
    hyb7 = sec1_to_bip_literal(b"\x07" + neg_g[0].to_bytes(66, "big"))
    assert hyb6[0] == 0x08 and point_from_bytes(hyb6) == G
    assert hyb7[0] == 0x0A and point_from_bytes(hyb7) == neg_g

    # 1c. Forward L212: unmasked h1=0x02 carries into bit 1 -> valid 0x0A header
    carry_in = bytes([0x02, 0x02]) + bytes(65)
    carry_bip = sec1_to_bip_literal(carry_in)
    assert carry_bip[0] == 0x0A
    pt0 = point_from_bytes(carry_bip)
    assert pt0 is not None and pt0[0] == 0 and (pt0[1] & 1) == 1

    # 1d. Forward L212: h1=0x04 with even h0 yields h=0x0C, rejected by point_from_bytes
    overflow_bip = sec1_to_bip_literal(bytes([0x02, 0x04]) + bytes(65))
    assert overflow_bip[0] == 0x0C and point_from_bytes(overflow_bip) is None

    # 2. Reverse L213: 66-byte secret keys (h=0x10 and h=0x14) map to 0x02 0x00 || sk[1:66]
    cases = [
        (2, 0x10, True),
        (3, 0x10, False),
        ((1 << 520) + 1, 0x14, True),
        ((1 << 520) + 7, 0x14, False),
    ]
    for d, want_h, want_qr in cases:
        sk = scalar_to_bytes(d)
        assert len(sk) == 66 and sk[0] == want_h
        # Normative decoder L160 rejects secret keys as documented in [^header-type]
        assert point_from_bytes(sk) is None
        # Literal reverse recipe L213 strips header type bit and bit 2 (d >> 520)
        leaked = bip_to_sec1_literal(sk)
        assert len(leaked) == 67 and leaked[0] == 0x02 and leaked[1] == 0x00
        assert leaked[2:] == sk[1:]
        assert int.from_bytes(leaked[2:], "big") == (d & ((1 << 520) - 1))
        pt_leaked = sec1_compressed_decompress(leaked)
        assert (pt_leaked is not None) == want_qr

    print(
        "PASS: Forward L212 accepts h0=0x04/0x06/0x07 and carries h1=0x02->0x0A (x=0, y_odd); "
        "Reverse L213 maps sk (0x10/0x14) -> 0x02 0x00 || low_520(d) (QR for d=2, 2^520+1; non-QR for d=3, 2^520+7)."
    )


if __name__ == "__main__":
    main()
