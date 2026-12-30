#include "scalar_impl.h"
extern void w_inv(p521_scalar *r, const p521_scalar *a);
static uint32_t lcg(uint32_t *s){ *s = *s * 1664525u + 1013904223u; return *s; }
int main(void){
    p521_scalar a, r; int i;
    uint32_t s = SEED;
    for (i = 0; i < 9; i++) { uint64_t v = 0; int j; for (j = 0; j < 8; j++) v = (v << 8) | (uint64_t)(lcg(&s) >> 24); a.d[i] = v; }
    a.d[8] &= 0x1ffULL;
#ifdef ZERO
    for (i = 0; i < 9; i++) a.d[i] = 0;
#endif
#ifdef ONE
    for (i = 0; i < 9; i++) a.d[i] = 0;
    a.d[0] = 1;
#endif
#ifdef MAXV
    for (i = 0; i < 9; i++) a.d[i] = ~(uint64_t)0;
    a.d[8] &= 0x1ffULL;
#endif
    w_inv(&r, &a);
    return (int)(r.d[0] & 1);
}
