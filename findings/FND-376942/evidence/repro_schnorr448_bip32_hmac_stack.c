/* Dead-stack snapshot harness for BP-WG/schnorr448@96710ea251ec BIP-32 C APIs.
 * Writes hex snapshots to stdout for independent RFC 2104 HMAC-SHA256 oracle verification.
 */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "schnorr448.h"

#define STACK_PROBE_BYTES 65536

static uint8_t g_seed[32];
static schnorr448_xprv_t g_parent_xprv;
static schnorr448_xpub_t g_parent_xpub;
static schnorr448_xprv_t g_out_xprv;
static schnorr448_xpub_t g_out_xpub;
static decaf448_tweak_t g_out_tweak;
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

__attribute__((noinline)) static int c_noop(void) { volatile int x = 1; return x - 1; }
__attribute__((noinline)) static int c_master(void) { return schnorr448_bip32_master_from_seed(&g_out_xprv, g_seed, sizeof(g_seed)); }
__attribute__((noinline)) static int c_xprv_hard(void) { return schnorr448_bip32_derive_xprv(&g_out_xprv, &g_parent_xprv, 0x80000007u); }
__attribute__((noinline)) static int c_xprv_norm(void) { return schnorr448_bip32_derive_xprv(&g_out_xprv, &g_parent_xprv, 7u); }
__attribute__((noinline)) static int c_xpub(void) { return schnorr448_bip32_derive_xpub(&g_out_xpub, &g_parent_xpub, 7u); }
__attribute__((noinline)) static int c_xpub_tweak(void) { return schnorr448_bip32_derive_xpub_tweak(&g_out_xpub, &g_out_tweak, &g_parent_xpub, 7u); }

static void dump_hex(const uint8_t *p, size_t n) {
    size_t i;
    for (i = 0; i < n; i++) printf("%02x", p[i]);
}

static void run_case(const char *name, int (*fn)(void)) {
    int rc;
    spray_stack();
    rc = fn();
    snap_stack();
    printf("CASE %s %d ", name, rc);
    dump_hex(g_snap, STACK_PROBE_BYTES);
    printf("\n");
}

int main(void) {
    size_t i;
    for (i = 0; i < 32; i++) g_seed[i] = (uint8_t)(0x41u + i * 5u);
    if (schnorr448_bip32_master_from_seed(&g_parent_xprv, g_seed, sizeof(g_seed)) != SCHNORR448_OK) return 1;
    if (schnorr448_bip32_xpub_from_xprv(&g_parent_xpub, &g_parent_xprv) != SCHNORR448_OK) return 1;

    printf("META seed "); dump_hex(g_seed, 32); printf("\n");
    printf("META parent_sk "); dump_hex(g_parent_xprv.seckey.bytes, 56); printf("\n");
    printf("META parent_cc "); dump_hex(g_parent_xprv.chain_code.bytes, 32); printf("\n");
    printf("META parent_pk "); dump_hex(g_parent_xpub.pubkey.bytes, 56); printf("\n");

    run_case("control_noop", c_noop);
    run_case("master_from_seed", c_master);
    run_case("derive_xprv_hard", c_xprv_hard);
    run_case("derive_xprv_norm", c_xprv_norm);
    run_case("derive_xpub", c_xpub);
    run_case("derive_xpub_tweak", c_xpub_tweak);
    return 0;
}
