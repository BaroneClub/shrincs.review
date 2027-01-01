	.text
	.file	"probe_neg.c"
	.globl	w1851_fe_negate                 ; -- Begin function w1851_fe_negate
	.p2align	1
	.type	w1851_fe_negate,@function
w1851_fe_negate:                        ; @w1851_fe_negate
.Lfunc_begin0:
	.file	0 "/home/dino/.hermes/profiles/foreman/cache/scratch/clangtest18" "probe_neg.c" md5 0xeaca39e5f4d46da8c4e500797512f239
	.loc	0 2 0                           ; probe_neg.c:2:0
	.cfi_sections .debug_frame
	.cfi_startproc
; %bb.0:
	push	r5
	.cfi_def_cfa_offset 4
	push	r6
	.cfi_def_cfa_offset 6
	push	r7
	.cfi_def_cfa_offset 8
	push	r8
	.cfi_def_cfa_offset 10
	push	r9
	.cfi_def_cfa_offset 12
	push	r10
	.cfi_def_cfa_offset 14
	.cfi_offset r5, -4
	.cfi_offset r6, -6
	.cfi_offset r7, -8
	.cfi_offset r8, -10
	.cfi_offset r9, -12
	.cfi_offset r10, -14
	.file	1 "libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src" "field_9x58_impl.h" md5 0x431b39454e7a895ca0e65f74665ed8a0
	.loc	1 291 23 prologue_end           ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	0(r13), r10
	.loc	1 291 21 is_stmt 0              ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-3, r10
	mov	r2, r14
	and	#1, r14
	.loc	1 291 23                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	2(r13), r11
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-1, r11
	mov	r14, r9
	jeq	.LBB0_2
; %bb.1:
	.loc	1 0 21                          ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:21
	clr	r9
.LBB0_2:
	mov	#-1, r15
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#-1, r8
	xor	4(r13), r8
	cmp	r9, r8
	mov	r2, r7
	sub	r9, r8
	add	r14, r11
	mov	#1, r14
	mov	#1, r9
	bic	r7, r9
	inv	r11
	add	6(r13), r9
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r11, 2(r12)
	mov	r8, 4(r12)
	mov	#-4, r11
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#-4, r8
	sub	r10, r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 0(r12)
	mov	#4095, r10
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#4095, r8
	sub	r9, r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 6(r12)
	.loc	1 291 23                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	8(r13), r9
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-3, r9
	mov	r2, r6
	and	#1, r6
	.loc	1 291 23                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	10(r13), r8
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-1, r8
	mov	r6, r7
	jeq	.LBB0_4
; %bb.3:
	.loc	1 0 21                          ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:21
	clr	r7
.LBB0_4:
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	add	r6, r8
	mov	#-1, r6
	xor	12(r13), r6
	cmp	r7, r6
	mov	#1, r5
	bic	r2, r5
	add	14(r13), r5
	inv	r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 10(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	sub	r7, r6
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r6, 12(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#-4, r8
	sub	r9, r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 8(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#4095, r9
	sub	r5, r9
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r9, 14(r12)
	.loc	1 291 23                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	16(r13), r9
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-3, r9
	mov	r2, r6
	and	#1, r6
	.loc	1 291 23                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	18(r13), r8
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-1, r8
	mov	r6, r7
	jeq	.LBB0_6
; %bb.5:
	.loc	1 0 21                          ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:21
	clr	r7
.LBB0_6:
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	add	r6, r8
	mov	#-1, r6
	xor	20(r13), r6
	cmp	r7, r6
	mov	#1, r5
	bic	r2, r5
	add	22(r13), r5
	inv	r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 18(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	sub	r7, r6
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r6, 20(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#-4, r8
	sub	r9, r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 16(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#4095, r9
	sub	r5, r9
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r9, 22(r12)
	.loc	1 291 23                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	24(r13), r9
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-3, r9
	mov	r2, r6
	and	#1, r6
	.loc	1 291 23                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	26(r13), r8
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-1, r8
	mov	r6, r7
	jeq	.LBB0_8
; %bb.7:
	.loc	1 0 21                          ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:21
	clr	r7
.LBB0_8:
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	add	r6, r8
	mov	#-1, r6
	xor	28(r13), r6
	cmp	r7, r6
	mov	#1, r5
	bic	r2, r5
	add	30(r13), r5
	inv	r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 26(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	sub	r7, r6
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r6, 28(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#-4, r8
	sub	r9, r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 24(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#4095, r9
	sub	r5, r9
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r9, 30(r12)
	.loc	1 291 23                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	32(r13), r9
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-3, r9
	mov	r2, r6
	and	#1, r6
	.loc	1 291 23                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	34(r13), r8
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-1, r8
	mov	r6, r7
	jeq	.LBB0_10
; %bb.9:
	.loc	1 0 21                          ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:21
	clr	r7
.LBB0_10:
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	add	r6, r8
	mov	#-1, r6
	xor	36(r13), r6
	cmp	r7, r6
	mov	#1, r5
	bic	r2, r5
	add	38(r13), r5
	inv	r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 34(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	sub	r7, r6
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r6, 36(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#-4, r8
	sub	r9, r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 32(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#4095, r9
	sub	r5, r9
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r9, 38(r12)
	.loc	1 291 23                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	40(r13), r9
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-3, r9
	mov	r2, r6
	and	#1, r6
	.loc	1 291 23                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	42(r13), r8
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-1, r8
	mov	r6, r7
	jeq	.LBB0_12
; %bb.11:
	.loc	1 0 21                          ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:21
	clr	r7
.LBB0_12:
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	add	r6, r8
	mov	#-1, r6
	xor	44(r13), r6
	cmp	r7, r6
	mov	#1, r5
	bic	r2, r5
	add	46(r13), r5
	inv	r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 42(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	sub	r7, r6
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r6, 44(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#-4, r8
	sub	r9, r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 40(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#4095, r9
	sub	r5, r9
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r9, 46(r12)
	.loc	1 291 23                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	48(r13), r9
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-3, r9
	mov	r2, r6
	and	#1, r6
	.loc	1 291 23                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	50(r13), r8
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-1, r8
	mov	r6, r7
	jeq	.LBB0_14
; %bb.13:
	.loc	1 0 21                          ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:21
	clr	r7
.LBB0_14:
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	add	r6, r8
	mov	#-1, r6
	xor	52(r13), r6
	cmp	r7, r6
	mov	#1, r5
	bic	r2, r5
	add	54(r13), r5
	inv	r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 50(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	sub	r7, r6
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r6, 52(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#-4, r8
	sub	r9, r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 48(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#4095, r9
	sub	r5, r9
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r9, 54(r12)
	.loc	1 291 23                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	56(r13), r9
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-3, r9
	mov	r2, r6
	and	#1, r6
	.loc	1 291 23                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:23
	mov	58(r13), r8
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	cmp	#-1, r8
	mov	r6, r7
	jeq	.LBB0_16
; %bb.15:
	.loc	1 0 21                          ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:21
	clr	r7
.LBB0_16:
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	add	r6, r8
	mov	#-1, r6
	xor	60(r13), r6
	cmp	r7, r6
	mov	#1, r5
	bic	r2, r5
	add	62(r13), r5
	inv	r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 58(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	sub	r7, r6
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r6, 60(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	mov	#-4, r8
	sub	r9, r8
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r8, 56(r12)
	.loc	1 291 21                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	sub	r5, r10
	.loc	1 291 17                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	mov	r10, 62(r12)
	.loc	1 293 32 is_stmt 1              ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:293:32
	xor	68(r13), r15
	.loc	1 293 34 is_stmt 0              ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:293:34
	mov	64(r13), r8
	.loc	1 293 32                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:293:32
	cmp	#-3, r8
	mov	r2, r9
	and	#1, r9
	.loc	1 293 34                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:293:34
	mov	66(r13), r10
	.loc	1 293 32                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:293:32
	cmp	#-1, r10
	mov	r9, r7
	jeq	.LBB0_18
; %bb.17:
	.loc	1 0 32                          ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:32
	clr	r7
.LBB0_18:
	.loc	1 293 32                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:293:32
	cmp	r7, r15
	bic	r2, r14
	add	70(r13), r14
	sub	r7, r15
	sub	r8, r11
	.loc	1 293 13                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:293:13
	mov	r15, 68(r12)
	mov	r11, 64(r12)
	.loc	1 293 32                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:293:32
	add	r9, r10
	inv	r10
	.loc	1 293 13                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:293:13
	mov	r10, 66(r12)
	mov	#2047, r13
	.loc	1 293 32                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:293:32
	sub	r14, r13
	.loc	1 293 13                        ; libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:293:13
	mov	r13, 70(r12)
.Ltmp0:
	.loc	0 2 78 is_stmt 1                ; probe_neg.c:2:78
	clr	r12
	.loc	0 2 78 epilogue_begin is_stmt 0 ; probe_neg.c:2:78
	pop	r10
	.cfi_def_cfa_offset 12
	pop	r9
	.cfi_def_cfa_offset 10
	pop	r8
	.cfi_def_cfa_offset 8
	pop	r7
	.cfi_def_cfa_offset 6
	pop	r6
	.cfi_def_cfa_offset 4
	pop	r5
	.cfi_def_cfa_offset 2
	.cfi_restore r5
	.cfi_restore r6
	.cfi_restore r7
	.cfi_restore r8
	.cfi_restore r9
	.cfi_restore r10
	ret
.Ltmp1:
.Lfunc_end0:
	.size	w1851_fe_negate, .Lfunc_end0-w1851_fe_negate
	.cfi_endproc
                                        ; -- End function
	.section	.debug_abbrev,"",@progbits
	.byte	1                               ; Abbreviation Code
	.byte	17                              ; DW_TAG_compile_unit
	.byte	1                               ; DW_CHILDREN_yes
	.byte	37                              ; DW_AT_producer
	.byte	37                              ; DW_FORM_strx1
	.byte	19                              ; DW_AT_language
	.byte	5                               ; DW_FORM_data2
	.byte	3                               ; DW_AT_name
	.byte	37                              ; DW_FORM_strx1
	.byte	114                             ; DW_AT_str_offsets_base
	.byte	23                              ; DW_FORM_sec_offset
	.byte	16                              ; DW_AT_stmt_list
	.byte	23                              ; DW_FORM_sec_offset
	.byte	27                              ; DW_AT_comp_dir
	.byte	37                              ; DW_FORM_strx1
	.byte	17                              ; DW_AT_low_pc
	.byte	27                              ; DW_FORM_addrx
	.byte	18                              ; DW_AT_high_pc
	.byte	6                               ; DW_FORM_data4
	.byte	115                             ; DW_AT_addr_base
	.byte	23                              ; DW_FORM_sec_offset
	.byte	0                               ; EOM(1)
	.byte	0                               ; EOM(2)
	.byte	2                               ; Abbreviation Code
	.byte	46                              ; DW_TAG_subprogram
	.byte	0                               ; DW_CHILDREN_no
	.byte	3                               ; DW_AT_name
	.byte	37                              ; DW_FORM_strx1
	.byte	32                              ; DW_AT_inline
	.byte	33                              ; DW_FORM_implicit_const
	.byte	1
	.byte	0                               ; EOM(1)
	.byte	0                               ; EOM(2)
	.byte	3                               ; Abbreviation Code
	.byte	46                              ; DW_TAG_subprogram
	.byte	1                               ; DW_CHILDREN_yes
	.byte	17                              ; DW_AT_low_pc
	.byte	27                              ; DW_FORM_addrx
	.byte	18                              ; DW_AT_high_pc
	.byte	6                               ; DW_FORM_data4
	.byte	122                             ; DW_AT_call_all_calls
	.byte	25                              ; DW_FORM_flag_present
	.byte	3                               ; DW_AT_name
	.byte	37                              ; DW_FORM_strx1
	.byte	0                               ; EOM(1)
	.byte	0                               ; EOM(2)
	.byte	4                               ; Abbreviation Code
	.byte	29                              ; DW_TAG_inlined_subroutine
	.byte	0                               ; DW_CHILDREN_no
	.byte	49                              ; DW_AT_abstract_origin
	.byte	19                              ; DW_FORM_ref4
	.byte	17                              ; DW_AT_low_pc
	.byte	27                              ; DW_FORM_addrx
	.byte	18                              ; DW_AT_high_pc
	.byte	6                               ; DW_FORM_data4
	.byte	88                              ; DW_AT_call_file
	.byte	11                              ; DW_FORM_data1
	.byte	89                              ; DW_AT_call_line
	.byte	11                              ; DW_FORM_data1
	.byte	87                              ; DW_AT_call_column
	.byte	11                              ; DW_FORM_data1
	.byte	0                               ; EOM(1)
	.byte	0                               ; EOM(2)
	.byte	0                               ; EOM(3)
	.section	.debug_info,"",@progbits
.Lcu_begin0:
	.long	.Ldebug_info_end0-.Ldebug_info_start0 ; Length of Unit
.Ldebug_info_start0:
	.short	5                               ; DWARF version number
	.byte	1                               ; DWARF Unit Type
	.byte	4                               ; Address Size (in bytes)
	.long	.debug_abbrev                   ; Offset Into Abbrev. Section
	.byte	1                               ; Abbrev [1] 0xc:0x2f DW_TAG_compile_unit
	.byte	0                               ; DW_AT_producer
	.short	29                              ; DW_AT_language
	.byte	1                               ; DW_AT_name
	.long	.Lstr_offsets_base0             ; DW_AT_str_offsets_base
	.long	.Lline_table_start0             ; DW_AT_stmt_list
	.byte	2                               ; DW_AT_comp_dir
	.byte	0                               ; DW_AT_low_pc
	.long	.Lfunc_end0-.Lfunc_begin0       ; DW_AT_high_pc
	.long	.Laddr_table_base0              ; DW_AT_addr_base
	.byte	2                               ; Abbrev [2] 0x23:0x2 DW_TAG_subprogram
	.byte	3                               ; DW_AT_name
                                        ; DW_AT_inline
	.byte	3                               ; Abbrev [3] 0x25:0x15 DW_TAG_subprogram
	.byte	0                               ; DW_AT_low_pc
	.long	.Lfunc_end0-.Lfunc_begin0       ; DW_AT_high_pc
                                        ; DW_AT_call_all_calls
	.byte	4                               ; DW_AT_name
	.byte	4                               ; Abbrev [4] 0x2c:0xd DW_TAG_inlined_subroutine
	.long	35                              ; DW_AT_abstract_origin
	.byte	0                               ; DW_AT_low_pc
	.long	.Ltmp0-.Lfunc_begin0            ; DW_AT_high_pc
	.byte	0                               ; DW_AT_call_file
	.byte	2                               ; DW_AT_call_line
	.byte	53                              ; DW_AT_call_column
	.byte	0                               ; End Of Children Mark
	.byte	0                               ; End Of Children Mark
.Ldebug_info_end0:
	.section	.debug_str_offsets,"",@progbits
	.long	24                              ; Length of String Offsets Set
	.short	5
	.short	0
.Lstr_offsets_base0:
	.section	.debug_str,"MS",@progbits,1
.Linfo_string0:
	.asciz	"Ubuntu clang version 18.1.3 (1ubuntu1)" ; string offset=0
.Linfo_string1:
	.asciz	"probe_neg.c"                   ; string offset=39
.Linfo_string2:
	.asciz	"/home/dino/.hermes/profiles/foreman/cache/scratch/clangtest18" ; string offset=51
.Linfo_string3:
	.asciz	"p521_fe_impl_negate_unchecked" ; string offset=113
.Linfo_string4:
	.asciz	"w1851_fe_negate"               ; string offset=143
	.section	.debug_str_offsets,"",@progbits
	.long	.Linfo_string0
	.long	.Linfo_string1
	.long	.Linfo_string2
	.long	.Linfo_string3
	.long	.Linfo_string4
	.section	.debug_addr,"",@progbits
	.long	.Ldebug_addr_end0-.Ldebug_addr_start0 ; Length of contribution
.Ldebug_addr_start0:
	.short	5                               ; DWARF version number
	.byte	4                               ; Address size
	.byte	0                               ; Segment selector size
.Laddr_table_base0:
	.long	.Lfunc_begin0
.Ldebug_addr_end0:
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
	.section	.debug_line,"",@progbits
.Lline_table_start0:
