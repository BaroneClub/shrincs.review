/* C89 reproducer linked against pinned rbitcoin-org/libsecp521r1@5576d1da:
 *   make -C p521 build/libsecp521r1.a
 *   cc -std=c89 -pedantic -Wall -Wextra -Ip521/include repro_ecdsa_recover_null.c p521/build/libsecp521r1.a -o repro_ecdsa_recover_null
 *   ./repro_ecdsa_recover_null
 */
#include <stdio.h>
#include <string.h>
#include "secp521r1.h"
#include "secp521r1_recovery.h"

static int illegal_calls = 0;
static const char *last_illegal_msg = NULL;

static void counting_illegal_cb(const char *msg, void *data) {
    (void)data;
    illegal_calls++;
    last_illegal_msg = msg;
}

int main(void) {
    secp521r1_context *ctx;
    unsigned char seckey[66];
    unsigned char msg[64];
    secp521r1_ecdsa_recoverable_signature rsig;
    secp521r1_pubkey P, P_before, zeros;
    int ok_sign, ok_rec, ret_a, ret_b, ret_c;
    int a_same, a_zero, b_same, b_zero, c_zero;

    memset(seckey, 0, sizeof(seckey));
    seckey[65] = 7;
    memset(msg, 0x42, sizeof(msg));
    memset(&zeros, 0, sizeof(zeros));

    ctx = secp521r1_context_create(SECP521R1_CONTEXT_NONE);
    secp521r1_context_set_illegal_callback(ctx, counting_illegal_cb, NULL);

    ok_sign = secp521r1_ecdsa_sign_recoverable(ctx, &rsig, msg, seckey, NULL, NULL);
    ok_rec = secp521r1_ecdsa_recover(ctx, &P, &rsig, msg);
    memcpy(&P_before, &P, sizeof(P));

    printf("setup: sign=%d recover=%d P_is_zero=%d\n",
           ok_sign, ok_rec, memcmp(&P, &zeros, sizeof(P)) == 0);

    /* Call A: NULL msghash64 (exits at L130 before L133 memset) */
    illegal_calls = 0;
    ret_a = secp521r1_ecdsa_recover(ctx, &P, &rsig, NULL);
    a_same = (memcmp(&P, &P_before, sizeof(P)) == 0);
    a_zero = (memcmp(&P, &zeros, sizeof(P)) == 0);
    printf("call_A (NULL msghash64): ret=%d illegal_cb=%d msg=\"%s\" P_identical_to_prior=%d P_all_zero=%d\n",
           ret_a, illegal_calls, last_illegal_msg ? last_illegal_msg : "", a_same, a_zero);

    /* Call B: NULL signature (exits at L131 before L133 memset) */
    illegal_calls = 0;
    ret_b = secp521r1_ecdsa_recover(ctx, &P, NULL, msg);
    b_same = (memcmp(&P, &P_before, sizeof(P)) == 0);
    b_zero = (memcmp(&P, &zeros, sizeof(P)) == 0);
    printf("call_B (NULL signature): ret=%d illegal_cb=%d msg=\"%s\" P_identical_to_prior=%d P_all_zero=%d\n",
           ret_b, illegal_calls, last_illegal_msg ? last_illegal_msg : "", b_same, b_zero);

    /* Control C: invalid recid=9 (exits at L136 after L133 memset) */
    illegal_calls = 0;
    rsig.data[132] = 9;
    ret_c = secp521r1_ecdsa_recover(ctx, &P, &rsig, msg);
    c_zero = (memcmp(&P, &zeros, sizeof(P)) == 0);
    printf("control_C (bad recid=9): ret=%d illegal_cb=%d msg=\"%s\" P_all_zero=%d\n",
           ret_c, illegal_calls, last_illegal_msg ? last_illegal_msg : "", c_zero);

    secp521r1_context_destroy(ctx);
    return (ok_sign == 1 && ok_rec == 1 && ret_a == 0 && a_same && !a_zero && ret_b == 0 && b_same && !b_zero && ret_c == 0 && c_zero) ? 0 : 1;
}
