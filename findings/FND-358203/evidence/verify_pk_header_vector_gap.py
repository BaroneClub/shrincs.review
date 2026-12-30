#!/usr/bin/env python3
"""Standalone witness for FND-358203:
Demonstrates that bip-schnorr-secp521r1/test-vectors.py L226-230 (vectors #74-#79 in
test-vectors.csv L76-81) and point-test-vectors.csv L4 (0x00*66) fail to catch a verifier
that checks only bit 3 of pk[0] ((h & 8) != 0, ignoring bits 2, 4, 5, 6, and 7) when the
verifier hashes raw 66-byte input pk bytes instead of re-serializing point_to_bytes(P).

Usage:
    python3 verify_pk_header_vector_gap.py /path/to/bip-schnorr-secp521r1
"""
import csv
import os
import sys


def main() -> int:
    pr3_dir = sys.argv[1] if len(sys.argv) > 1 else "."
    sys.path.insert(0, os.path.abspath(pr3_dir))
    import reference as ref

    def buggy_point_from_bytes(b: bytes):
        """Checks bit 3 (contains a point) is set, but ignores pk[0] bits 2, 4, 5, 6, 7."""
        if len(b) != 66:
            return None
        h = b[0]
        if (h & 8) == 0:
            return None
        u = (1 << 520) * (h & 1) + ref.int_from_bytes(b[1:66])
        if u >= ref.p:
            return None
        c = (pow(u, 3, ref.p) - 3 * u + ref.b_coeff) % ref.p
        y = pow(c, (ref.p + 1) // 4, ref.p)
        if pow(y, 2, ref.p) != c:
            return None
        return (u, y if (y & 1) == ((h >> 1) & 1) else ref.p - y)

    def buggy_verify_raw_pk_hash(msg: bytes, pubkey: bytes, sig: bytes) -> bool:
        """Hashes raw 66-byte input pubkey directly instead of point_to_bytes(P)."""
        if len(pubkey) != 66 or len(sig) != 131:
            raise ValueError("bad length")
        P = buggy_point_from_bytes(pubkey)
        if P is None:
            return False
        rs = ref.sig_from_bytes(sig)
        if rs is None:
            return False
        R, s = rs
        e = ref.int_from_bytes(
            ref.tagged_hash("secp521r1-schnorr/challenge", ref.point_to_bytes(R) + pubkey + msg)
        )
        return ref.point_mul(ref.G, s) == ref.point_add(R, ref.point_mul(P, e))

    def buggy_verify_reserialize_pk(msg: bytes, pubkey: bytes, sig: bytes) -> bool:
        """Same buggy parser, but re-serializes point_to_bytes(P) per BIP Verify L286."""
        if len(pubkey) != 66 or len(sig) != 131:
            raise ValueError("bad length")
        P = buggy_point_from_bytes(pubkey)
        if P is None:
            return False
        rs = ref.sig_from_bytes(sig)
        if rs is None:
            return False
        R, s = rs
        e = ref.int_from_bytes(
            ref.tagged_hash("secp521r1-schnorr/challenge", ref.point_to_bytes(R) + ref.point_to_bytes(P) + msg)
        )
        return ref.point_mul(ref.G, s) == ref.point_add(R, ref.point_mul(P, e))

    # 1. Check test-vectors.csv (103 data rows: 91 verify rows + 12 invalid-sk rows)
    with open(os.path.join(pr3_dir, "test-vectors.csv"), newline="") as f:
        sig_rows = list(csv.reader(f))[1:]
    verify_rows = 0
    sk_only_rows = 0
    caught_raw = []
    caught_reser = []
    for row in sig_rows:
        idx, sk, pk, cxof, aux, msg, sig, res, comment = row
        if pk == "":
            sk_only_rows += 1
            continue
        verify_rows += 1
        expected = (res == "TRUE")
        m_b, pk_b, sig_b = bytes.fromhex(msg), bytes.fromhex(pk), bytes.fromhex(sig)
        if buggy_verify_raw_pk_hash(m_b, pk_b, sig_b) != expected:
            caught_raw.append(int(idx))
        if buggy_verify_reserialize_pk(m_b, pk_b, sig_b) != expected:
            caught_reser.append(int(idx))

    assert len(sig_rows) == 103 and verify_rows == 91 and sk_only_rows == 12
    assert caught_raw == [], f"Raw-pk buggy verifier unexpectedly caught on: {caught_raw}"
    assert caught_reser == [75, 76, 77, 78, 79], f"Expected re-serializing verifier to fail [75..79], got {caught_reser}"
    print(f"[PASS] test-vectors.csv ({len(sig_rows)} rows: {verify_rows} verify, {sk_only_rows} invalid-sk):")
    print(f"  buggy_verify_raw_pk_hash    : 91/91 match (0 caught)")
    print(f"  buggy_verify_reserialize_pk : caught on vectors {caught_reser} (confirming L226-227 holds only when re-serializing)")

    # 2. Check point-test-vectors.csv (13 data rows)
    with open(os.path.join(pr3_dir, "point-test-vectors.csv"), newline="") as f:
        pt_rows = list(csv.reader(f))[1:]
    caught_pt = []
    invalid_header_rows = []
    for row in pt_rows:
        idx, encoded, x_hex, y_hex, comment = row
        enc_b = bytes.fromhex(encoded)
        if enc_b[0] < 8 or enc_b[0] > 11:
            invalid_header_rows.append((int(idx), hex(enc_b[0])))
        P = buggy_point_from_bytes(enc_b)
        ok = (P is None) if x_hex == "" else (P is not None and P[0] == int(x_hex, 16) and P[1] == int(y_hex, 16))
        if not ok:
            caught_pt.append(int(idx))

    assert len(pt_rows) == 13 and caught_pt == [], f"Caught by point-test-vectors.csv: {caught_pt}"
    assert invalid_header_rows == [(2, "0x0")]
    print(f"[PASS] point-test-vectors.csv ({len(pt_rows)} rows): 13/13 match (sole invalid-header row: {invalid_header_rows})")

    # 3. Active challenge-consistent signatures for all 31 non-canonical masks of bits {2,4,5,6,7}
    d, k = 1, 1
    P = ref.point_mul(ref.G, d)
    pk_valid = ref.point_to_bytes(P)
    R = ref.point_mul(ref.G, k)
    R_bytes = ref.point_to_bytes(R)
    msg = b"\x00" * 32

    accepted_noncanon = 0
    for mask_idx in range(1, 32):
        hdr_mask = (
            (((mask_idx >> 0) & 1) << 2)
            | (((mask_idx >> 1) & 1) << 4)
            | (((mask_idx >> 2) & 1) << 5)
            | (((mask_idx >> 3) & 1) << 6)
            | (((mask_idx >> 4) & 1) << 7)
        )
        pk_bad = bytes([pk_valid[0] | hdr_mask]) + pk_valid[1:]
        e = ref.int_from_bytes(ref.tagged_hash("secp521r1-schnorr/challenge", R_bytes + pk_bad + msg))
        s = (k + e * d) % ref.n
        sig_active = ref.sig_to_bytes(R, s)
        assert ref.schnorr_verify(msg, pk_bad, sig_active) is False
        assert buggy_verify_raw_pk_hash(msg, pk_bad, sig_active) is True
        accepted_noncanon += 1
        if hdr_mask in (0x04, 0x10, 0x20, 0x40, 0x80):
            print(f"  single-bit witness pk[0]=0x{pk_bad[0]:02X}: reference=False, buggy_raw_pk=True")
            if hdr_mask == 0x20:
                print(f"    pk_bad_hex     = {pk_bad.hex().upper()}")
                print(f"    sig_active_hex = {sig_active.hex().upper()}")

    assert accepted_noncanon == 31
    print(f"[PASS] Accepted {accepted_noncanon}/31 non-canonical pk[0] masks (32 encodings per point) rejected by reference.py")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
