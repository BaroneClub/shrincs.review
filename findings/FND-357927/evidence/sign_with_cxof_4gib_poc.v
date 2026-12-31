From Stdlib Require Import ZArith List Bool.
Require Import Secp521r1Schnorr.
Local Open Scope Z_scope.

Theorem sign_with_cshake128_rejects_4gib :
  forall sk m a, len m = 2 ^ 32 - 132 -> Sign_with cxof_cshake128 sk m a = None.
Proof. intros sk m a Hm. unfold Sign_with. rewrite Hm. reflexivity. Qed.

Theorem sign_with_shake128_rejects_4gib :
  forall sk m a, len m = 2 ^ 32 - 132 -> Sign_with cxof_shake128 sk m a = None.
Proof. intros sk m a Hm. unfold Sign_with. rewrite Hm. reflexivity. Qed.

Print Assumptions sign_with_cshake128_rejects_4gib.
Print Assumptions sign_with_shake128_rejects_4gib.
