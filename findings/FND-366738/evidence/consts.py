# own check of the two invert_unwrap call sites (field.rs L559, L563-565 at 42d76c29); data only
p = 2**521 - 1
root = int("01fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffe", 16)
print("ROOT_OF_UNITY == p-1:", root == p - 1, "nonzero:", root % p != 0)
print("ROOT_OF_UNITY_INV == ROOT_OF_UNITY:", pow(root, -1, p) == root)
print("TWO_INV == 2^520:", pow(2, -1, p) == 2**520, "2*TWO_INV mod p == 1:", 2 * 2**520 % p == 1)
print("gcd(0,p) == p (so 0 has no inverse):", __import__("math").gcd(0, p) == p)
