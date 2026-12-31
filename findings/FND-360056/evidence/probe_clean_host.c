#include <stdio.h>
#include <stdint.h>
#include "scalar_impl.h"
static unsigned char INP[66];
int main(void){ p521_scalar r; int ov, k; for(k=0;k<66;k++) INP[k]=0; INP[65]=1;
  p521_scalar_set_b66(&r, INP, &ov);
  printf("d0=%016llx ov=%d\n", (unsigned long long)r.d[0], ov);
  return 0; }
