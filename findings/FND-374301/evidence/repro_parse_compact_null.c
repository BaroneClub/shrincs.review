#include <stdio.h>
#include <string.h>
#include "secp521r1.h"

static int illegal_calls = 0;
static const char *last_illegal_msg = NULL;

static void counting_illegal_cb(const char *msg, void *data) {
    (void)data;
    illegal_calls++;
    last_illegal_msg = msg;
}

int main(void) {
    /* P-521 group order n (66-byte big-endian) */
    static const unsigned char p521_n[66] = {
        0x01, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff,
        0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff,
        0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff,
        0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff,
        0xff, 0xfa, 0x51, 0x86, 0x87, 0x83, 0xbf, 0x2f,
        0x96, 0x6b, 0x7f, 0xcc, 0x01, 0x48, 0xf7, 0x09,
        0xa5, 0xd0, 0x3b, 0xb5, 0xc9, 0xb8, 0x89, 0x9c,
        0x47, 0xae, 0xbb, 0x6f, 0xb7, 0x1e, 0x91, 0x38,
        0x64, 0x09
    };
    secp521r1_context *ctx;
    unsigned char valid_compact[132];
    unsigned char overflow_compact[132];
    secp521r1_ecdsa_signature S, S_before, zeros;
    int ok_init, ret_a, ok_reparse, ret_b;
    int a_same, a_zero, b_same, b_zero;

    memset(valid_compact, 0, sizeof(valid_compact));
    valid_compact[65] = 1;   /* r = 1 */
    valid_compact[131] = 2;  /* s = 2 */

    memcpy(overflow_compact, p521_n, 66); /* r = n (overflow) */
    memset(overflow_compact + 66, 0, 66);
    overflow_compact[131] = 2;            /* s = 2 */

    memset(&zeros, 0, sizeof(zeros));

    ctx = secp521r1_context_create(SECP521R1_CONTEXT_NONE);
    secp521r1_context_set_illegal_callback(ctx, counting_illegal_cb, NULL);

    ok_init = secp521r1_ecdsa_signature_parse_compact(ctx, &S, valid_compact);
    memcpy(&S_before, &S, sizeof(S));
    printf("setup: parse_valid=%d S_is_zero=%d\n",
           ok_init, memcmp(&S, &zeros, sizeof(S)) == 0);

    /* Call A: NULL input132 */
    illegal_calls = 0;
    ret_a = secp521r1_ecdsa_signature_parse_compact(ctx, &S, NULL);
    a_same = (memcmp(&S, &S_before, sizeof(S)) == 0);
    a_zero = (memcmp(&S, &zeros, sizeof(S)) == 0);
    printf("call_A (NULL input132): ret=%d illegal_cb=%d msg=\"%s\" S_identical_to_prior=%d S_all_zero=%d\n",
           ret_a, illegal_calls, last_illegal_msg ? last_illegal_msg : "", a_same, a_zero);

    /* Re-parse valid signature, then Call B: overflow (r = n) */
    ok_reparse = secp521r1_ecdsa_signature_parse_compact(ctx, &S, valid_compact);
    illegal_calls = 0;
    ret_b = secp521r1_ecdsa_signature_parse_compact(ctx, &S, overflow_compact);
    b_same = (memcmp(&S, &S_before, sizeof(S)) == 0);
    b_zero = (memcmp(&S, &zeros, sizeof(S)) == 0);
    printf("call_B (overflow r=n, reparse=%d): ret=%d illegal_cb=%d S_identical_to_prior=%d S_all_zero=%d\n",
           ok_reparse, ret_b, illegal_calls, b_same, b_zero);

    secp521r1_context_destroy(ctx);
    return (ok_init == 1 && ok_reparse == 1 && ret_a == 0 && a_same && !a_zero && ret_b == 0 && !b_same && b_zero) ? 0 : 1;
}
