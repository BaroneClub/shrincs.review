From Stdlib Require Import ZArith List Lia.
Import ListNotations.
Require Import Secp521r1Schnorr.
Local Open Scope Z_scope.

Theorem xSHA256_zero_length_returns_empty :
  forall tag x, xSHA256 tag x 0 = [].
Proof.
  intros tag x. unfold xSHA256. reflexivity.
Qed.

Lemma int_to_bytes_4_counter_collision :
  int_to_bytes (2 ^ 32) 4 = int_to_bytes 0 4.
Proof.
  vm_compute. reflexivity.
Qed.

Theorem xSHA256_block_2p32_equals_block_0 :
  forall tag x,
    let z := int_to_bytes (len x) 4 ++ x in
    hash tag (z ++ int_to_bytes (2 ^ 32) 4) = hash tag (z ++ int_to_bytes 0 4).
Proof.
  intros tag x z. rewrite int_to_bytes_4_counter_collision. reflexivity.
Qed.

Theorem xSHA256_len_prefix_2p32_collides_with_0 :
  forall (x : list Z), len x = 2 ^ 32 ->
    int_to_bytes (len x) 4 = int_to_bytes (len (@nil Z)) 4.
Proof.
  intros x Hlen. rewrite Hlen. vm_compute. reflexivity.
Qed.

Print Assumptions xSHA256_zero_length_returns_empty.
Print Assumptions xSHA256_block_2p32_equals_block_0.
Print Assumptions xSHA256_len_prefix_2p32_collides_with_0.
