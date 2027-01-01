
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include <string.h>
#include "schnorr448.h"

#define PROBE_BYTES 65536

static decaf448_seckey_t g_sk;
static schnorr448_digest_t g_digest;
static schnorr448_aux_rand_t g_aux;
static schnorr448_sig_t g_sig;
static uint8_t g_snap[PROBE_BYTES];
static int g_rc = 0;

__attribute__((noinline))
static void spray_stack(void) {
    volatile uint8_t buf[PROBE_BYTES];
    for (size_t i = 0; i < PROBE_BYTES; i++) buf[i] = 0xA5;
}

__attribute__((noinline))
static void control_noop(void) {
    __asm__ volatile("" ::: "memory");
}

__attribute__((noinline))
static void run_sign(void) {
    g_rc = schnorr448_sign(&g_sig, &g_sk, &g_digest, &g_aux);
}

__attribute__((noinline))
static void capture_stack(void) {
    uint8_t buf[PROBE_BYTES];
    volatile uint8_t *p = (volatile uint8_t *)buf;
    for (size_t i = 0; i < PROBE_BYTES; i++) g_snap[i] = p[i];
}

int main(int argc, char **argv) {
    const uint8_t sk_init[56] = { 0x11, 0x18, 0x1f, 0x26, 0x2d, 0x34, 0x3b, 0x42, 0x49, 0x50, 0x57, 0x5e, 0x65, 0x6c, 0x73, 0x7a, 0x81, 0x88, 0x8f, 0x96, 0x9d, 0xa4, 0xab, 0xb2, 0xb9, 0xc0, 0xc7, 0xce, 0xd5, 0x14, 0x1b, 0x22, 0x29, 0x30, 0x37, 0x3e, 0x45, 0x4c, 0x53, 0x5a, 0x61, 0x68, 0x6f, 0x76, 0x7d, 0x84, 0x8b, 0x92, 0x99, 0xa0, 0xa7, 0xae, 0xb5, 0xbc, 0xc3, 0x10 };
    const uint8_t diff_init[56] = { 0x1e, 0xd3, 0xc6, 0x7a, 0x9a, 0x71, 0xc2, 0x1e, 0xf4, 0xc0, 0x91, 0xd0, 0xf2, 0xa9, 0x06, 0x59, 0xf1, 0x51, 0xb9, 0xe7, 0x53, 0xc9, 0x5c, 0xee, 0xcf, 0x9c, 0xfd, 0x51, 0xd6, 0x14, 0x1b, 0x22, 0x29, 0x30, 0x37, 0x3e, 0x45, 0x4c, 0x53, 0x5a, 0x61, 0x68, 0x6f, 0x76, 0x7d, 0x84, 0x8b, 0x92, 0x99, 0xa0, 0xa7, 0xae, 0xb5, 0xbc, 0xc3, 0xd0 };
    memcpy(g_sk.bytes, sk_init, 56);
    for (int i = 0; i < 32; i++) {
        g_digest.bytes[i] = (uint8_t)(0x30 + i);
        g_aux.bytes[i] = (uint8_t)(0x80 + i);
    }

    int is_ctrl = (argc > 1 && strcmp(argv[1], "ctrl") == 0);
    spray_stack();
    if (is_ctrl) {
        control_noop();
    } else {
        run_sign();
    }
    capture_stack();

    uint32_t diff_limbs[14], sk_limbs[14];
    memcpy(diff_limbs, diff_init, 56);
    memcpy(sk_limbs, sk_init, 56);

    int diff_found = 0, sk_found = 0;
    printf("mode=%s rc=%d\n", is_ctrl ? "ctrl" : "sign", g_rc);
    for (int i = 0; i < 14; i++) {
        uint8_t pat[4];
        memcpy(pat, &diff_limbs[i], 4);
        int cnt = 0;
        size_t first_off = 0;
        for (size_t off = 0; off + 4 <= PROBE_BYTES; off += 4) {
            if (memcmp(&g_snap[off], pat, 4) == 0) {
                if (cnt == 0) first_off = off;
                cnt++;
            }
        }
        if (cnt > 0) {
            diff_found++;
            printf("  diff.limb[%2d] = 0x%08x : %d hit(s), first_off=%zu\n", i, diff_limbs[i], cnt, first_off);
        }
    }
    for (int i = 0; i < 14; i++) {
        uint8_t pat[4];
        memcpy(pat, &sk_limbs[i], 4);
        int cnt = 0;
        size_t first_off = 0;
        for (size_t off = 0; off + 4 <= PROBE_BYTES; off += 4) {
            if (memcmp(&g_snap[off], pat, 4) == 0) {
                if (cnt == 0) first_off = off;
                cnt++;
            }
        }
        if (cnt > 0) {
            sk_found++;
        }
    }
    // Find contiguous 56-byte zero blocks
    int zero56 = 0;
    uint8_t z56[56];
    memset(z56, 0, 56);
    for (size_t off = 0; off + 56 <= PROBE_BYTES; off += 4) {
        if (memcmp(&g_snap[off], z56, 56) == 0) {
            printf("  zero56 block at off=%zu\n", off);
            zero56++;
            off += 52;
        }
    }
    printf("SUMMARY: diff_limbs_recovered=%d/14 sk_limbs_recovered=%d/14 zero56_blocks=%d\n",
           diff_found, sk_found, zero56);
    return 0;
}
