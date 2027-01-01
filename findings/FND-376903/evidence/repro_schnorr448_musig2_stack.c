/* Reproducer for BP-WG/schnorr448@96710ea251ec MuSig2 nonce_gen & counter_nonce_gen
 * dead-stack residue on error paths (rc=-4 bad aggpk, rc=-109 oversized extra_in)
 * and success paths (rc=0) across all four Zig 0.17.1 optimization modes.
 */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "schnorr448.h"

#define STACK_PROBE_BYTES 16384

/* All inputs, outputs, and snapshots live in global .bss so the harness never
 * places sk, k1, or k2 on its own stack frame. */
static decaf448_seckey_t g_sk;
static decaf448_pubkey_t g_pk;
static decaf448_pubkey_t g_bad_aggpk;
static schnorr448_musig2_session_rand_t g_rand;
static schnorr448_musig2_secnonce_t g_secnonce;
static schnorr448_musig2_pubnonce_t g_pubnonce;
static uint8_t g_extra[16];
static uint8_t g_snap[STACK_PROBE_BYTES];

__attribute__((noinline))
static void spray_stack(void) {
    volatile uint8_t buf[STACK_PROBE_BYTES];
    size_t i;
    for (i = 0; i < STACK_PROBE_BYTES; i++) buf[i] = 0xA5;
}

__attribute__((noinline))
static void snap_stack(void) {
    volatile uint8_t buf[STACK_PROBE_BYTES];
    size_t i;
    for (i = 0; i < STACK_PROBE_BYTES; i++) g_snap[i] = buf[i];
}

__attribute__((noinline))
static int call_noop(void) {
    volatile int x = 1;
    return x - 1;
}

__attribute__((noinline))
static int call_ng_bad_aggpk(void) {
    return schnorr448_musig2_nonce_gen(&g_secnonce, &g_pubnonce, &g_rand, &g_sk, &g_pk, &g_bad_aggpk, NULL, NULL, 0);
}

__attribute__((noinline))
static int call_ng_big_extra(void) {
    return schnorr448_musig2_nonce_gen(&g_secnonce, &g_pubnonce, &g_rand, &g_sk, &g_pk, NULL, NULL, g_extra, (size_t)UINT32_MAX + 1u);
}

__attribute__((noinline))
static int call_ng_ok(void) {
    return schnorr448_musig2_nonce_gen(&g_secnonce, &g_pubnonce, &g_rand, &g_sk, &g_pk, NULL, NULL, NULL, 0);
}

__attribute__((noinline))
static int call_cng_bad_aggpk(void) {
    return schnorr448_musig2_counter_nonce_gen(&g_secnonce, &g_pubnonce, 42u, &g_sk, &g_pk, &g_bad_aggpk, NULL, NULL, 0);
}

__attribute__((noinline))
static int call_cng_big_extra(void) {
    return schnorr448_musig2_counter_nonce_gen(&g_secnonce, &g_pubnonce, 42u, &g_sk, &g_pk, NULL, NULL, g_extra, (size_t)UINT32_MAX + 1u);
}

__attribute__((noinline))
static int call_cng_ok(void) {
    return schnorr448_musig2_counter_nonce_gen(&g_secnonce, &g_pubnonce, 42u, &g_sk, &g_pk, NULL, NULL, NULL, 0);
}

static int count_matches(const uint8_t *needle, size_t nlen) {
    int count = 0;
    size_t i;
    int all_zero = 1;
    for (i = 0; i < nlen; i++) {
        if (needle[i] != 0) { all_zero = 0; break; }
    }
    if (all_zero) return 0;
    for (i = 0; i + nlen <= STACK_PROBE_BYTES; i++) {
        if (memcmp(&g_snap[i], needle, nlen) == 0) {
            count++;
            i += nlen - 1;
        }
    }
    return count;
}

static void run_case(const char *label, int (*fn)(void), int check_nonces) {
    int rc, sk_hits, k1_hits, k2_hits;
    memset(&g_secnonce, 0, sizeof(g_secnonce));
    memset(&g_pubnonce, 0, sizeof(g_pubnonce));
    spray_stack();
    rc = fn();
    snap_stack();
    sk_hits = count_matches(g_sk.bytes, 56);
    k1_hits = check_nonces ? count_matches(g_secnonce.k1.bytes, 56) : 0;
    k2_hits = check_nonces ? count_matches(g_secnonce.k2.bytes, 56) : 0;
    printf("  %-22s rc=%4d | sk_copies=%d | k1_copies=%d | k2_copies=%d\n",
           label, rc, sk_hits, k1_hits, k2_hits);
}

int main(void) {
    size_t i;
    int rc;
    {
        uint8_t seed[32];
        schnorr448_xprv_t xprv;
        schnorr448_xpub_t xpub;
        for (i = 0; i < 32; i++) seed[i] = (uint8_t)(0x31u + i * 3u);
        rc = schnorr448_bip32_master_from_seed(&xprv, seed, sizeof(seed));
        if (rc != SCHNORR448_OK) { fprintf(stderr, "master_from_seed failed: %d\n", rc); return 1; }
        rc = schnorr448_bip32_xpub_from_xprv(&xpub, &xprv);
        if (rc != SCHNORR448_OK) { fprintf(stderr, "xpub_from_xprv failed: %d\n", rc); return 1; }
        g_sk = xprv.seckey;
        g_pk = xpub.pubkey;
        memset(&xprv, 0, sizeof(xprv));
        memset(&xpub, 0, sizeof(xpub));
    }
    for (i = 0; i < 32; i++) g_rand.bytes[i] = (uint8_t)(0x77u ^ (i * 5u));
    /* Invalid aggpk: all 0xFF (not a canonical Decaf448 encoding) */
    memset(g_bad_aggpk.bytes, 0xFF, 56);

    run_case("control_noop", call_noop, 0);
    run_case("nonce_gen bad_aggpk", call_ng_bad_aggpk, 0);
    run_case("nonce_gen big_extra", call_ng_big_extra, 0);
    run_case("nonce_gen ok", call_ng_ok, 1);
    run_case("counter_ng bad_aggpk", call_cng_bad_aggpk, 0);
    run_case("counter_ng big_extra", call_cng_big_extra, 0);
    run_case("counter_ng ok", call_cng_ok, 1);
    return 0;
}
