#include <stdint.h>
volatile unsigned char INP[66];
volatile uint64_t OUT[4];
static uint64_t rd(const unsigned char *p) {
    return ((uint64_t)p[0] << 56) | ((uint64_t)p[1] << 48) | ((uint64_t)p[2] << 40) | ((uint64_t)p[3] << 32) |
           ((uint64_t)p[4] << 24) | ((uint64_t)p[5] << 16) | ((uint64_t)p[6] << 8) | (uint64_t)p[7];
}
__asm__(".globl probe_done\nprobe_done: rjmp probe_done\n");
void probe_done(void);
int main(void){ uint64_t w[8]; int i, k;
    for (k=0;k<66;k++) INP[k]=0; INP[65]=1;
    for (i=0;i<8;i++) w[i] = rd((const unsigned char*)INP + 2 + 8*(7-i));
    OUT[0]=w[0]; OUT[1]=w[1];
    { uint64_t u[8]; u[0]=rd((const unsigned char*)INP+58); OUT[2]=0; OUT[3]=u[0]; }
    probe_done(); return 0; }
