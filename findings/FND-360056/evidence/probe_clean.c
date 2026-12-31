#include <stdint.h>
#include "scalar_impl.h"
volatile unsigned char INP[66];
volatile uint64_t OUT[10];
__asm__(".globl probe_done\nprobe_done: rjmp probe_done\n");
void probe_done(void);
int main(void){
    p521_scalar r; int ov, k;
    for (k = 0; k < 66; k++) INP[k] = 0;
    INP[65] = 1;
    p521_scalar_set_b66(&r, (const unsigned char *)INP, &ov);
    OUT[0] = r.d[0]; OUT[1] = r.d[8]; OUT[2] = (uint64_t)ov;
    probe_done(); return 0;
}
