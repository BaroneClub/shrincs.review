	.text
	.file	"probe_inv.c"
	.file	0 "/home/marian/.hermes/cache/scratch/w1870" "probe_inv.c" md5 0x9ded61b46651163f38a51e0caa1fbc76
w_inv:                                  ; @w_inv
.Lfunc_begin0:
	.loc	0 2 0                           ; probe_inv.c:2:0
	.cfi_sections .debug_frame
	.cfi_startproc
; %bb.0:
	push	r4
	.cfi_def_cfa_offset 4
	push	r5
	.cfi_def_cfa_offset 6
	push	r6
	.cfi_def_cfa_offset 8
	push	r7
	.cfi_def_cfa_offset 10
	push	r8
	.cfi_def_cfa_offset 12
	push	r9
	.cfi_def_cfa_offset 14
	push	r10
	.cfi_def_cfa_offset 16
	sub	#688, r1
	.cfi_def_cfa_offset 704
	.cfi_offset r4, -4
	.cfi_offset r5, -6
	.cfi_offset r6, -8
	.cfi_offset r7, -10
	.cfi_offset r8, -12
	.cfi_offset r9, -14
	.cfi_offset r10, -16
	mov	r13, 80(r1)                     ; 2-byte Folded Spill
.Ltmp0:
	mov	r12, 0(r1)                      ; 2-byte Folded Spill
.Ltmp1:
	clr	r10
	clr	r12
	mov	r12, 84(r1)                     ; 2-byte Folded Spill
	clr	r14
	clr	r4
	clr	r6
	clr	r15
	mov	r12, 96(r1)                     ; 2-byte Folded Spill
.Ltmp2:
.LBB0_1:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_3 Depth 2
                                        ;       Child Loop BB0_4 Depth 3
                                        ;         Child Loop BB0_7 Depth 4
                                        ;         Child Loop BB0_9 Depth 4
                                        ;         Child Loop BB0_11 Depth 4
                                        ;         Child Loop BB0_13 Depth 4
                                        ;         Child Loop BB0_15 Depth 4
                                        ;         Child Loop BB0_17 Depth 4
                                        ;         Child Loop BB0_19 Depth 4
                                        ;       Child Loop BB0_22 Depth 3
                                        ;       Child Loop BB0_24 Depth 3
                                        ;       Child Loop BB0_26 Depth 3
                                        ;       Child Loop BB0_28 Depth 3
                                        ;       Child Loop BB0_30 Depth 3
                                        ;       Child Loop BB0_32 Depth 3
                                        ;       Child Loop BB0_34 Depth 3
                                        ;       Child Loop BB0_36 Depth 3
                                        ;       Child Loop BB0_38 Depth 3
                                        ;       Child Loop BB0_40 Depth 3
	.loc	3 411 5 prologue_end            ; ./scalar_impl.h:411:5
	cmp	#8, r14
	jne	.LBB0_2
	br	#.LBB0_43
.Ltmp3:
.LBB0_2:                                ;   in Loop: Header=BB0_1 Depth=1
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	r14, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	mov	80(r1), r13                     ; 2-byte Folded Reload
	add	r13, r12
	mov	#64, r7
	mov	6(r12), r13
.Ltmp4:
	mov	r13, 92(r1)                     ; 2-byte Folded Spill
.Ltmp5:
	mov	4(r12), r11
.Ltmp6:
	mov	2(r12), r9
.Ltmp7:
	mov	0(r12), r12
.Ltmp8:
	.loc	3 0 22 is_stmt 0                ; ./scalar_impl.h:0:22
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
.Ltmp9:
	mov	r14, 86(r1)                     ; 2-byte Folded Spill
.Ltmp10:
.LBB0_3:                                ;   Parent Loop BB0_1 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB0_4 Depth 3
                                        ;         Child Loop BB0_7 Depth 4
                                        ;         Child Loop BB0_9 Depth 4
                                        ;         Child Loop BB0_11 Depth 4
                                        ;         Child Loop BB0_13 Depth 4
                                        ;         Child Loop BB0_15 Depth 4
                                        ;         Child Loop BB0_17 Depth 4
                                        ;         Child Loop BB0_19 Depth 4
                                        ;       Child Loop BB0_22 Depth 3
                                        ;       Child Loop BB0_24 Depth 3
                                        ;       Child Loop BB0_26 Depth 3
                                        ;       Child Loop BB0_28 Depth 3
                                        ;       Child Loop BB0_30 Depth 3
                                        ;       Child Loop BB0_32 Depth 3
                                        ;       Child Loop BB0_34 Depth 3
                                        ;       Child Loop BB0_36 Depth 3
                                        ;       Child Loop BB0_38 Depth 3
                                        ;       Child Loop BB0_40 Depth 3
	mov	r11, 90(r1)                     ; 2-byte Folded Spill
	mov	r9, 88(r1)                      ; 2-byte Folded Spill
.Ltmp11:
.LBB0_4:                                ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ; =>    This Loop Header: Depth=3
                                        ;         Child Loop BB0_7 Depth 4
                                        ;         Child Loop BB0_9 Depth 4
                                        ;         Child Loop BB0_11 Depth 4
                                        ;         Child Loop BB0_13 Depth 4
                                        ;         Child Loop BB0_15 Depth 4
                                        ;         Child Loop BB0_17 Depth 4
                                        ;         Child Loop BB0_19 Depth 4
	.loc	3 414 9 is_stmt 1               ; ./scalar_impl.h:414:9
	cmp	#1, r7
	jl	.LBB0_42
.Ltmp12:
; %bb.5:                                ;   in Loop: Header=BB0_4 Depth=3
	.loc	3 0 9 is_stmt 0                 ; ./scalar_impl.h:0:9
	mov	r6, 102(r1)                     ; 2-byte Folded Spill
.Ltmp13:
	mov	r4, 98(r1)                      ; 2-byte Folded Spill
.Ltmp14:
	.loc	3 415 27 is_stmt 1              ; ./scalar_impl.h:415:27
	mov	#30, r13
	sub	r10, r13
.Ltmp15:
	.loc	3 0 27 is_stmt 0                ; ./scalar_impl.h:0:27
	mov	r7, 100(r1)                     ; 2-byte Folded Spill
	.loc	3 416 17 is_stmt 1              ; ./scalar_impl.h:416:17
	cmp	r13, r7
	mov	94(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r5
	swpb	r5
	mov	r9, r12
	swpb	r12
	mov	r11, r8
	swpb	r8
	mov	92(r1), r7                      ; 2-byte Folded Reload
	mov	r7, r4
	swpb	r4
	jge	.LBB0_21
.Ltmp16:
; %bb.6:                                ;   in Loop: Header=BB0_4 Depth=3
	.loc	3 424 26                        ; ./scalar_impl.h:424:26
	clrc
	mov.b	r10, r13
.Ltmp17:
	rrc.b	r13
	rra.b	r13
	rra.b	r13
	and.b	#7, r13
	clr.b	r6
	sub.b	r13, r6
	mov.b	r14, 192(r1)
	mov.b	r9, 194(r1)
	mov.b	r5, 193(r1)
	mov.b	r11, 196(r1)
	mov.b	r12, 195(r1)
	mov.b	r7, 198(r1)
	mov.b	r8, 197(r1)
	mov.b	r4, 199(r1)
.Ltmp18:
	.loc	3 0 26 is_stmt 0                ; ./scalar_impl.h:0:26
	mov	r1, r12
	add	#184, r12
	.loc	3 424 26                        ; ./scalar_impl.h:424:26
	add	#8, r12
	sxt	r6
	add	r12, r6
	clr.b	191(r1)
	clr.b	190(r1)
	clr.b	189(r1)
	clr.b	188(r1)
	clr.b	187(r1)
	clr.b	186(r1)
	clr.b	185(r1)
	clr.b	184(r1)
	mov.b	7(r6), r13
	swpb	r13
	mov.b	6(r6), r12
	bis	r13, r12
	mov	r10, r11
	mov.b	r10, r13
	and.b	#7, r13
	cmp.b	#0, r13
	mov.b	r13, r14
	jeq	.LBB0_8
.Ltmp19:
.LBB0_7:                                ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ;       Parent Loop BB0_4 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	add	r12, r12
	sub.b	#1, r14
	jne	.LBB0_7
.Ltmp20:
.LBB0_8:                                ;   in Loop: Header=BB0_4 Depth=3
	mov.b	1(r6), r14
	mov.b	0(r6), r8
	mov.b	5(r6), r10
.Ltmp21:
	swpb	r10
	mov.b	4(r6), r5
	bis	r10, r5
	mov.b	r13, r7
	xor.b	#15, r7
	clrc
	mov	r5, r4
	rrc	r4
	cmp.b	#0, r7
	mov.b	r7, r10
	jeq	.LBB0_10
.Ltmp22:
.LBB0_9:                                ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ;       Parent Loop BB0_4 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	clrc
	rrc	r4
	sub.b	#1, r10
	jne	.LBB0_9
.Ltmp23:
.LBB0_10:                               ;   in Loop: Header=BB0_4 Depth=3
	swpb	r14
	bis	r8, r14
	clrc
	mov	r14, r8
	rrc	r8
	cmp.b	#0, r7
	jeq	.LBB0_12
.Ltmp24:
.LBB0_11:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ;       Parent Loop BB0_4 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	clrc
	rrc	r8
	sub.b	#1, r7
	jne	.LBB0_11
.Ltmp25:
.LBB0_12:                               ;   in Loop: Header=BB0_4 Depth=3
	mov.b	2(r6), r10
	mov.b	3(r6), r6
	swpb	r6
	bis	r10, r6
.Ltmp26:
	cmp.b	#0, r13
	mov	r6, r7
	mov.b	r13, r10
	jeq	.LBB0_14
.Ltmp27:
.LBB0_13:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ;       Parent Loop BB0_4 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	add	r7, r7
	sub.b	#1, r10
	jne	.LBB0_13
.Ltmp28:
.LBB0_14:                               ;   in Loop: Header=BB0_4 Depth=3
	mov.b	#15, r10
	bic.b	r13, r10
	clrc
	rrc	r6
	cmp.b	#0, r10
	jeq	.LBB0_16
.Ltmp29:
.LBB0_15:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ;       Parent Loop BB0_4 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	clrc
	rrc	r6
	sub.b	#1, r10
	jne	.LBB0_15
.Ltmp30:
.LBB0_16:                               ;   in Loop: Header=BB0_4 Depth=3
	cmp.b	#0, r13
	mov.b	r13, r10
	jeq	.LBB0_18
.Ltmp31:
.LBB0_17:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ;       Parent Loop BB0_4 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	add	r5, r5
	sub.b	#1, r10
	jne	.LBB0_17
.Ltmp32:
.LBB0_18:                               ;   in Loop: Header=BB0_4 Depth=3
	cmp.b	#0, r13
	jeq	.LBB0_20
.Ltmp33:
.LBB0_19:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ;       Parent Loop BB0_4 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	add	r14, r14
	sub.b	#1, r13
	jne	.LBB0_19
.Ltmp34:
.LBB0_20:                               ;   in Loop: Header=BB0_4 Depth=3
	.loc	3 0 26                          ; ./scalar_impl.h:0:26
	mov	r11, r10
	mov	100(r1), r13                    ; 2-byte Folded Reload
	add	r13, r10
.Ltmp35:
	.loc	3 424 0                         ; ./scalar_impl.h:424:0
	bis	r4, r12
	mov	96(r1), r13                     ; 2-byte Folded Reload
	bis	r12, r13
.Ltmp36:
	mov	r13, 96(r1)                     ; 2-byte Folded Spill
.Ltmp37:
	bis	r8, r7
	bis	r6, r5
	.loc	3 424 21                        ; ./scalar_impl.h:424:21
	bis	r5, r15
.Ltmp38:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	102(r1), r6                     ; 2-byte Folded Reload
	.loc	3 424 21                        ; ./scalar_impl.h:424:21
	bis	r7, r6
.Ltmp39:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	98(r1), r4                      ; 2-byte Folded Reload
	.loc	3 424 21                        ; ./scalar_impl.h:424:21
	bis	r14, r4
.Ltmp40:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	clr	r7
.Ltmp41:
	mov	86(r1), r14                     ; 2-byte Folded Reload
	mov	90(r1), r11                     ; 2-byte Folded Reload
	mov	88(r1), r9                      ; 2-byte Folded Reload
	jmp	.LBB0_4
.Ltmp42:
.LBB0_21:                               ;   in Loop: Header=BB0_3 Depth=2
	.loc	3 417 54 is_stmt 1              ; ./scalar_impl.h:417:54
	clrc
	mov	r14, r15
.Ltmp43:
	mov.b	r10, r14
	rrc.b	r14
	rra.b	r14
	rra.b	r14
	and.b	#7, r14
	mov	r7, r6
	clr.b	r7
	sub.b	r14, r7
	mov	r1, r14
	add	#232, r14
	mov	r14, 96(r1)                     ; 2-byte Folded Spill
	mov	r1, r14
	add	#216, r14
	add	#8, r14
	sxt	r7
	add	r14, r7
	mov.b	r15, 224(r1)
	mov.b	r9, 226(r1)
	mov.b	r5, 225(r1)
	mov.b	r11, 228(r1)
	mov.b	r12, 227(r1)
	mov.b	r6, 230(r1)
	mov.b	r8, 229(r1)
	mov.b	r4, 231(r1)
	clr.b	223(r1)
	clr.b	222(r1)
	clr.b	221(r1)
	clr.b	220(r1)
	clr.b	219(r1)
	clr.b	218(r1)
	clr.b	217(r1)
	clr.b	216(r1)
	mov.b	1(r7), r14
	swpb	r14
	mov.b	0(r7), r15
	bis	r14, r15
	and.b	#7, r10
.Ltmp44:
	.loc	3 0 54 is_stmt 0                ; ./scalar_impl.h:0:54
	mov	r10, r11
	.loc	3 417 54                        ; ./scalar_impl.h:417:54
	mov.b	r10, r6
	xor.b	#15, r6
	clrc
	mov	r15, 82(r1)                     ; 2-byte Folded Spill
	mov	r15, r14
	rrc	r14
	cmp.b	#0, r6
	jeq	.LBB0_23
.Ltmp45:
.LBB0_22:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r14
	sub.b	#1, r6
	jne	.LBB0_22
.Ltmp46:
.LBB0_23:                               ;   in Loop: Header=BB0_3 Depth=2
	mov.b	2(r7), r10
	mov.b	3(r7), r7
	swpb	r7
	bis	r10, r7
	mov	r11, r10
	cmp.b	#0, r10
                                        ; kill: def $r10b killed $r10b killed $r10
	jeq	.LBB0_25
.Ltmp47:
.LBB0_24:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r7, r7
	sub.b	#1, r10
	jne	.LBB0_24
.Ltmp48:
.LBB0_25:                               ;   in Loop: Header=BB0_3 Depth=2
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	mov	84(r1), r10                     ; 2-byte Folded Reload
	add	r10, r10
	add	r10, r10
	mov	96(r1), r15                     ; 2-byte Folded Reload
	add	r10, r15
	mov	r15, r10
	.loc	3 417 54                        ; ./scalar_impl.h:417:54
	bis	r14, r7
	mov	102(r1), r9                     ; 2-byte Folded Reload
	.loc	3 417 21                        ; ./scalar_impl.h:417:21
	bis	r7, r9
	.loc	3 417 54                        ; ./scalar_impl.h:417:54
	cmp.b	#0, r11
	mov	82(r1), r14                     ; 2-byte Folded Reload
	jeq	.LBB0_27
.Ltmp49:
.LBB0_26:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r14, r14
	sub.b	#1, r11
	jne	.LBB0_26
.Ltmp50:
.LBB0_27:                               ;   in Loop: Header=BB0_3 Depth=2
	.loc	3 0 54                          ; ./scalar_impl.h:0:54
	mov	98(r1), r15                     ; 2-byte Folded Reload
	.loc	3 417 21                        ; ./scalar_impl.h:417:21
	bis	r14, r15
	.loc	3 418 29 is_stmt 1              ; ./scalar_impl.h:418:29
	mov	r15, 0(r10)
.Ltmp51:
	.loc	3 418 31 is_stmt 0              ; ./scalar_impl.h:418:31
	and	#16383, r9
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r9, 2(r10)
	.loc	3 419 19 is_stmt 1              ; ./scalar_impl.h:419:19
	mov	94(r1), r14                     ; 2-byte Folded Reload
	mov.b	r14, 200(r1)
	mov	88(r1), r14                     ; 2-byte Folded Reload
	mov.b	r14, 202(r1)
	mov.b	r5, 201(r1)
	mov	90(r1), r14                     ; 2-byte Folded Reload
	mov.b	r14, 204(r1)
	mov.b	r12, 203(r1)
	mov	92(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 206(r1)
	mov.b	r8, 205(r1)
	mov.b	r4, 207(r1)
	clrc
	mov.b	r13, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	mov	r1, r14
	add	#200, r14
	add	r12, r14
.Ltmp52:
	clr.b	215(r1)
	clr.b	214(r1)
	clr.b	213(r1)
	clr.b	212(r1)
	clr.b	211(r1)
	clr.b	210(r1)
	clr.b	209(r1)
	clr.b	208(r1)
	mov.b	5(r14), r12
	swpb	r12
	mov.b	4(r14), r11
	bis	r12, r11
	mov.b	1(r14), r4
	mov.b	0(r14), r12
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
	mov.b	r13, r9
	and.b	#7, r9
	mov.b	#15, r15
	bic.b	r9, r15
	mov	r11, r12
	add	r12, r12
	cmp.b	#0, r15
	jeq	.LBB0_29
.Ltmp53:
.LBB0_28:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r12, r12
	sub.b	#1, r15
	jne	.LBB0_28
.Ltmp54:
.LBB0_29:                               ;   in Loop: Header=BB0_3 Depth=2
	mov.b	7(r14), r15
	mov.b	6(r14), r5
	mov.b	2(r14), r10
	mov.b	3(r14), r8
	swpb	r8
	bis	r10, r8
	mov.b	r9, r7
	xor.b	#15, r7
	mov	r8, r6
	add	r8, r8
	cmp.b	#0, r7
	mov.b	r7, r14
	jeq	.LBB0_31
.Ltmp55:
.LBB0_30:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r8, r8
	sub.b	#1, r14
	jne	.LBB0_30
.Ltmp56:
.LBB0_31:                               ;   in Loop: Header=BB0_3 Depth=2
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	mov	r15, r14
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	swpb	r14
	bis	r5, r14
	mov	r14, 92(r1)                     ; 2-byte Folded Spill
	add	r14, r14
	cmp.b	#0, r7
	jeq	.LBB0_33
.Ltmp57:
.LBB0_32:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r14, r14
	sub.b	#1, r7
	jne	.LBB0_32
.Ltmp58:
.LBB0_33:                               ;   in Loop: Header=BB0_3 Depth=2
	cmp.b	#0, r9
	mov.b	r9, r10
	mov	100(r1), r7                     ; 2-byte Folded Reload
	jeq	.LBB0_35
.Ltmp59:
.LBB0_34:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r11
	sub.b	#1, r10
	jne	.LBB0_34
.Ltmp60:
.LBB0_35:                               ;   in Loop: Header=BB0_3 Depth=2
	cmp.b	#0, r9
	mov.b	r9, r10
	jeq	.LBB0_37
.Ltmp61:
.LBB0_36:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r6
	sub.b	#1, r10
	jne	.LBB0_36
.Ltmp62:
.LBB0_37:                               ;   in Loop: Header=BB0_3 Depth=2
	swpb	r4
	mov	102(r1), r15                    ; 2-byte Folded Reload
	bis	r15, r4
.Ltmp63:
	cmp.b	#0, r9
	mov.b	r9, r10
	jeq	.LBB0_39
.Ltmp64:
.LBB0_38:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r4
	sub.b	#1, r10
	jne	.LBB0_38
.Ltmp65:
.LBB0_39:                               ;   in Loop: Header=BB0_3 Depth=2
	.loc	3 0 19                          ; ./scalar_impl.h:0:19
	mov	r4, 94(r1)                      ; 2-byte Folded Spill
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	cmp.b	#0, r9
	jeq	.LBB0_41
.Ltmp66:
.LBB0_40:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_3 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	mov	92(r1), r15                     ; 2-byte Folded Reload
	rrc	r15
	mov	r15, 92(r1)                     ; 2-byte Folded Spill
	sub.b	#1, r9
	jne	.LBB0_40
.Ltmp67:
.LBB0_41:                               ;   in Loop: Header=BB0_3 Depth=2
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	sub	r13, r7
.Ltmp68:
	bis	r14, r11
.Ltmp69:
	mov	r6, r9
	bis	r12, r9
.Ltmp70:
	mov	94(r1), r12                     ; 2-byte Folded Reload
	bis	r8, r12
.Ltmp71:
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
.Ltmp72:
	clr	r10
.Ltmp73:
	.loc	3 418 25 is_stmt 1              ; ./scalar_impl.h:418:25
	mov	84(r1), r12                     ; 2-byte Folded Reload
	inc	r12
.Ltmp74:
	.loc	3 0 25 is_stmt 0                ; ./scalar_impl.h:0:25
	mov	r12, 84(r1)                     ; 2-byte Folded Spill
.Ltmp75:
	clr	r4
	clr	r6
	clr	r15
	clr	r12
	mov	r12, 96(r1)                     ; 2-byte Folded Spill
	mov	86(r1), r14                     ; 2-byte Folded Reload
	jmp	.LBB0_3
.Ltmp76:
.LBB0_42:                               ;   in Loop: Header=BB0_1 Depth=1
	.loc	3 411 25 is_stmt 1              ; ./scalar_impl.h:411:25
	inc	r14
.Ltmp77:
	.loc	3 0 25 is_stmt 0                ; ./scalar_impl.h:0:25
	br	#.LBB0_1
.Ltmp78:
.LBB0_43:
	mov	r15, 100(r1)                    ; 2-byte Folded Spill
.Ltmp79:
	.loc	3 430 20 is_stmt 1              ; ./scalar_impl.h:430:20
	clrc
	mov.b	r10, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r5
	sub.b	r12, r5
	mov	80(r1), r15                     ; 2-byte Folded Reload
	.loc	3 430 12 is_stmt 0              ; ./scalar_impl.h:430:12
	mov	70(r15), r12
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r12, 182(r1)
	.loc	3 430 12                        ; ./scalar_impl.h:430:12
	mov	68(r15), r13
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r13, 180(r1)
	.loc	3 430 12                        ; ./scalar_impl.h:430:12
	mov	66(r15), r14
.Ltmp80:
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r14, 178(r1)
	.loc	3 430 12                        ; ./scalar_impl.h:430:12
	mov	64(r15), r15
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r15, 176(r1)
	swpb	r12
	mov.b	r12, 183(r1)
	swpb	r13
	mov.b	r13, 181(r1)
	swpb	r14
	mov.b	r14, 179(r1)
	swpb	r15
	mov.b	r15, 177(r1)
	mov	r1, r12
	add	#168, r12
	add	#8, r12
	sxt	r5
	add	r12, r5
	clr.b	175(r1)
	clr.b	174(r1)
	clr.b	173(r1)
	clr.b	172(r1)
	clr.b	171(r1)
	clr.b	170(r1)
	clr.b	169(r1)
	clr.b	168(r1)
	mov.b	3(r5), r13
	swpb	r13
	mov.b	2(r5), r12
	bis	r13, r12
	and.b	#7, r10
.Ltmp81:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	#15, r13
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	bic.b	r10, r13
	clrc
	mov	r12, r8
	rrc	r8
	cmp.b	#0, r13
	jeq	.LBB0_45
.Ltmp82:
.LBB0_44:                               ; =>This Inner Loop Header: Depth=1
	clrc
	rrc	r8
	sub.b	#1, r13
	jne	.LBB0_44
.Ltmp83:
.LBB0_45:
	mov.b	1(r5), r13
	swpb	r13
	mov.b	0(r5), r9
	bis	r13, r9
	mov.b	4(r5), r14
	mov.b	5(r5), r13
	swpb	r13
	bis	r14, r13
	mov	r10, r11
                                        ; kill: def $r10b killed $r10b killed $r10
	xor.b	#15, r10
	clrc
	mov	r13, r14
	rrc	r14
	cmp.b	#0, r10
	jeq	.LBB0_48
.Ltmp84:
; %bb.46:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	r10, r15
.Ltmp85:
.LBB0_47:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	clrc
	rrc	r14
	sub.b	#1, r15
	jne	.LBB0_47
.Ltmp86:
.LBB0_48:
	clrc
	mov	r9, r15
	rrc	r15
	cmp.b	#0, r10
	jeq	.LBB0_50
.Ltmp87:
.LBB0_49:                               ; =>This Inner Loop Header: Depth=1
	clrc
	rrc	r15
	sub.b	#1, r10
	jne	.LBB0_49
.Ltmp88:
.LBB0_50:
	mov.b	7(r5), r10
	mov	r11, r7
	cmp.b	#0, r7
	jeq	.LBB0_53
.Ltmp89:
; %bb.51:
                                        ; kill: def $r7b killed $r7b killed $r7
.LBB0_52:                               ; =>This Inner Loop Header: Depth=1
	add	r12, r12
	sub.b	#1, r7
	jne	.LBB0_52
.Ltmp90:
.LBB0_53:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	r6, 102(r1)                     ; 2-byte Folded Spill
.Ltmp91:
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	swpb	r10
	mov.b	6(r5), r7
	mov	r11, r6
	cmp.b	#0, r6
	jeq	.LBB0_56
.Ltmp92:
; %bb.54:
                                        ; kill: def $r6b killed $r6b killed $r6
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	100(r1), r5                     ; 2-byte Folded Reload
.Ltmp93:
.LBB0_55:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	add	r13, r13
	sub.b	#1, r6
	jne	.LBB0_55
	jmp	.LBB0_57
.Ltmp94:
.LBB0_56:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	100(r1), r5                     ; 2-byte Folded Reload
.Ltmp95:
.LBB0_57:
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	bis	r7, r10
	mov	r11, r7
	cmp.b	#0, r7
	jeq	.LBB0_60
.Ltmp96:
; %bb.58:
                                        ; kill: def $r7b killed $r7b killed $r7
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	102(r1), r6                     ; 2-byte Folded Reload
.Ltmp97:
.LBB0_59:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	add	r10, r10
	sub.b	#1, r7
	jne	.LBB0_59
	jmp	.LBB0_61
.Ltmp98:
.LBB0_60:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	102(r1), r6                     ; 2-byte Folded Reload
.Ltmp99:
.LBB0_61:
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	cmp.b	#0, r11
	jeq	.LBB0_63
.Ltmp100:
.LBB0_62:                               ; =>This Inner Loop Header: Depth=1
	add	r9, r9
	sub.b	#1, r11
	jne	.LBB0_62
.Ltmp101:
.LBB0_63:
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	bis	r15, r12
	bis	r8, r13
	bis	r14, r10
.Ltmp102:
	mov	84(r1), r14                     ; 2-byte Folded Reload
	.loc	3 431 5 is_stmt 1               ; ./scalar_impl.h:431:5
	cmp	#19, r14
	jge	.LBB0_65
.Ltmp103:
; %bb.64:
	.loc	3 0 5 is_stmt 0                 ; ./scalar_impl.h:0:5
	mov	#18, r14
.Ltmp104:
.LBB0_65:
	mov	96(r1), r15                     ; 2-byte Folded Reload
	bis	r15, r10
.Ltmp105:
	bis	r5, r13
.Ltmp106:
	bis	r6, r12
.Ltmp107:
	bis	r4, r9
.Ltmp108:
	mov	84(r1), r8                      ; 2-byte Folded Reload
	.loc	3 431 5                         ; ./scalar_impl.h:431:5
	sub	r8, r14
	add	r8, r8
	add	r8, r8
.Ltmp109:
.LBB0_66:                               ; =>This Inner Loop Header: Depth=1
	tst	r14
	jeq	.LBB0_68
.Ltmp110:
; %bb.67:                               ;   in Loop: Header=BB0_66 Depth=1
	.loc	3 0 5                           ; ./scalar_impl.h:0:5
	mov	r1, r15
	add	#232, r15
.Ltmp111:
	.loc	3 432 21 is_stmt 1              ; ./scalar_impl.h:432:21
	add	r8, r15
	mov	r9, 0(r15)
	.loc	3 432 23 is_stmt 0              ; ./scalar_impl.h:432:23
	mov	r12, r11
	and	#16383, r11
	.loc	3 432 21                        ; ./scalar_impl.h:432:21
	mov	r11, 2(r15)
	.loc	3 433 13 is_stmt 1              ; ./scalar_impl.h:433:13
	swpb	r12
.Ltmp112:
	mov	r13, r15
	add	r15, r15
	add	r15, r15
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	bis	r15, r12
.Ltmp113:
	swpb	r13
.Ltmp114:
	mov	r10, r15
	add	r15, r15
	add	r15, r15
	mov.b	r13, r13
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	bis	r15, r13
.Ltmp115:
	.loc	3 431 5                         ; ./scalar_impl.h:431:5
	add	#-1, r14
	add	#4, r8
.Ltmp116:
	.loc	3 433 13                        ; ./scalar_impl.h:433:13
	swpb	r10
.Ltmp117:
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
.Ltmp118:
	.loc	3 0 13 is_stmt 0                ; ./scalar_impl.h:0:13
	mov	r12, r9
.Ltmp119:
	mov	r13, r12
.Ltmp120:
	mov	r10, r13
.Ltmp121:
	clr	r10
.Ltmp122:
	jmp	.LBB0_66
.Ltmp123:
.LBB0_68:
	mov	r1, r12
	add	#536, r12
	clr	r13
.Ltmp124:
	.file	4 "/home/marian/.hermes/cache/scratch" "w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h" md5 0x4bdc8c9df9399e03fba8949d3fee0c01
	.loc	4 398 28 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:398:28
	mov	r13, 76(r1)                     ; 2-byte Folded Spill
	mov	#72, r14
	call	#memset
.Ltmp125:
	.loc	4 0 28 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:28
	mov	r1, r12
	add	#464, r12
	.loc	4 399 28 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:399:28
	add	#4, r12
	clr	r13
	mov	#68, r14
	call	#memset
.Ltmp126:
	clr	466(r1)
	mov	#1, 464(r1)
.Ltmp127:
	.loc	4 0 28 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:28
	mov	r1, r12
	add	#392, r12
	.loc	4 400 41 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:400:41
	mov	#p521_const_modinfo_scalar, r13
.Ltmp128:
	mov	#72, r14
	call	#memcpy
.Ltmp129:
	.loc	4 0 41 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:41
	mov	r1, r12
	add	#320, r12
	mov	r1, r13
	add	#232, r13
	.loc	4 401 32 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:401:32
	mov	#72, r14
	call	#memcpy
.Ltmp130:
	.loc	4 0 32 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:32
	mov	#-1, r12
.Ltmp131:
	mov	r12, 64(r1)                     ; 2-byte Folded Spill
	clr	r13
	clr	r11
                                        ; implicit-def: $r12
                                        ; kill: killed $r12
                                        ; implicit-def: $r12
                                        ; kill: killed $r12
	clr	r12
	mov	#-1, r10
.Ltmp132:
.LBB0_69:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_71 Depth 2
                                        ;     Child Loop BB0_82 Depth 2
                                        ;     Child Loop BB0_101 Depth 2
	.loc	4 407 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:407:5
	cmp	#43, r12
	jne	.LBB0_70
	br	#.LBB0_112
.Ltmp133:
.LBB0_70:                               ;   in Loop: Header=BB0_69 Depth=1
	.loc	4 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r13, 62(r1)                     ; 2-byte Folded Spill
	mov	r12, 6(r1)                      ; 2-byte Folded Spill
.Ltmp134:
	clr	r12
	mov	r12, 86(r1)                     ; 2-byte Folded Spill
	mov	#1, r12
.Ltmp135:
	.loc	4 408 76 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:408:76
	mov	r12, 92(r1)                     ; 2-byte Folded Spill
	mov	322(r1), r13
	mov	320(r1), r14
	.loc	4 408 58 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:408:58
	mov	394(r1), r15
	mov	392(r1), r11
	mov	#30, r7
	clr	r12
	mov	r12, 90(r1)                     ; 2-byte Folded Spill
	mov	r12, 88(r1)                     ; 2-byte Folded Spill
	mov	r11, 8(r1)                      ; 2-byte Folded Spill
	mov	r11, 84(r1)                     ; 2-byte Folded Spill
	mov	r15, 2(r1)                      ; 2-byte Folded Spill
	mov	r15, r11
	mov	r14, 10(r1)                     ; 2-byte Folded Spill
	mov	r13, 4(r1)                      ; 2-byte Folded Spill
	mov	r13, 82(r1)                     ; 2-byte Folded Spill
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
	mov	#1, r12
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
	clr	r12
	mov	r12, 96(r1)                     ; 2-byte Folded Spill
.Ltmp136:
.LBB0_71:                               ;   Parent Loop BB0_69 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	.loc	4 129 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:129:5
	tst	r7
	mov	r10, 74(r1)                     ; 2-byte Folded Spill
	jeq	.LBB0_73
.Ltmp137:
; %bb.72:                               ;   in Loop: Header=BB0_71 Depth=2
	.loc	4 134 19                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:134:19
	mov	r10, r12
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	.loc	4 134 12 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:134:12
	mov	r12, 618(r1)
	mov	r12, 616(r1)
	.loc	4 136 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:136:16
	mov	r14, r13
	and	#1, r13
.Ltmp138:
	.loc	4 135 17                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:135:17
	mov	616(r1), r12
.Ltmp139:
	mov	618(r1), r10
.Ltmp140:
	.loc	4 136 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:136:12
	mov	r13, 304(r1)
	.loc	4 140 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:16
	mov	r10, r8
	mov	96(r1), r13                     ; 2-byte Folded Reload
	mov	r13, 96(r1)                     ; 2-byte Folded Spill
	xor	r13, r8
	.loc	4 140 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:25
	sub	r10, r8
	.loc	4 140 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:16
	mov	r12, r15
	mov	102(r1), r13                    ; 2-byte Folded Reload
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
	xor	r13, r15
	.loc	4 140 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:25
	cmp	r12, r15
	mov	#1, r13
	bic	r2, r13
	sub	r13, r8
.Ltmp141:
	.loc	4 139 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:16
	mov	r10, r5
	xor	r11, r5
	.loc	4 139 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:25
	sub	r10, r5
	.loc	4 139 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:16
	mov	r12, r6
	mov	r11, 78(r1)                     ; 2-byte Folded Spill
.Ltmp142:
	.loc	4 0 16                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:16
	mov	84(r1), r11                     ; 2-byte Folded Reload
	.loc	4 139 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:16
	xor	r11, r6
	.loc	4 139 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:25
	cmp	r12, r6
	mov	#1, r13
	bic	r2, r13
	sub	r13, r5
.Ltmp143:
	.loc	4 136 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:136:12
	clr	306(r1)
.Ltmp144:
	.loc	4 137 18                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:137:18
	mov	304(r1), r13
	.loc	4 137 17 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:137:17
	tst	r13
	mov	r14, 94(r1)                     ; 2-byte Folded Spill
.Ltmp145:
	mov	r2, r14
	clr	r9
	sub	r13, r9
.Ltmp146:
	rra	r14
	mov	#1, r13
	bic	r14, r13
	add	306(r1), r13
	mov	r7, 80(r1)                      ; 2-byte Folded Spill
.Ltmp147:
	clr	r7
	sub	r13, r7
.Ltmp148:
	.loc	4 139 25 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:25
	sub	r12, r6
.Ltmp149:
	.loc	4 140 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:25
	sub	r12, r15
.Ltmp150:
	.loc	4 144 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:16
	and	r9, r15
.Ltmp151:
	.loc	4 143 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:16
	and	r9, r6
.Ltmp152:
	.loc	4 141 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:16
	mov	r12, r13
	mov	100(r1), r4                     ; 2-byte Folded Reload
	xor	r4, r13
	.loc	4 141 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:25
	cmp	r12, r13
	mov	r2, 72(r1)                      ; 2-byte Folded Spill
	sub	r12, r13
.Ltmp153:
	.loc	4 145 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:16
	and	r9, r13
.Ltmp154:
	.loc	4 147 15                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:147:15
	and	r12, r9
.Ltmp155:
	.loc	4 143 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:11
	mov	94(r1), r12                     ; 2-byte Folded Reload
	add	r6, r12
.Ltmp156:
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
.Ltmp157:
	mov	94(r1), r12                     ; 2-byte Folded Reload
.Ltmp158:
	cmp	r6, r12
.Ltmp159:
	mov	r2, 70(r1)                      ; 2-byte Folded Spill
	mov	90(r1), r14                     ; 2-byte Folded Reload
	.loc	4 144 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:11
	add	r15, r14
.Ltmp160:
	cmp	r15, r14
	mov	r2, 68(r1)                      ; 2-byte Folded Spill
	.loc	4 143 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:16
	and	r7, r5
.Ltmp161:
	.loc	4 143 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:11
	mov	82(r1), r12                     ; 2-byte Folded Reload
	add	r12, r5
	.loc	4 144 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:16
	and	r7, r8
.Ltmp162:
	.loc	4 144 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:11
	mov	r7, 66(r1)                      ; 2-byte Folded Spill
	mov	88(r1), r12                     ; 2-byte Folded Reload
	add	r12, r8
	mov	92(r1), r15                     ; 2-byte Folded Reload
	.loc	4 145 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	add	r13, r15
.Ltmp163:
	.loc	4 153 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:16
	mov	r15, r12
	and	r9, r12
	.loc	4 153 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:11
	add	r12, r4
.Ltmp164:
	mov	r4, 100(r1)                     ; 2-byte Folded Spill
.Ltmp165:
	cmp	r12, r4
	mov	r2, 82(r1)                      ; 2-byte Folded Spill
	mov	r14, 90(r1)                     ; 2-byte Folded Spill
.Ltmp166:
	.loc	4 152 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:16
	and	r9, r14
	mov	102(r1), r12                    ; 2-byte Folded Reload
	.loc	4 152 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	add	r14, r12
.Ltmp167:
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
.Ltmp168:
	cmp	r14, r12
	mov	r2, r12
	.loc	4 151 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:16
	mov	94(r1), r14                     ; 2-byte Folded Reload
	and	r9, r14
	.loc	4 151 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	add	r14, r11
.Ltmp169:
	.loc	4 0 11                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r11, 84(r1)                     ; 2-byte Folded Spill
.Ltmp170:
	.loc	4 151 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	cmp	r14, r11
	mov	r2, r14
	.loc	4 144 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:11
	mov	#1, r6
	mov	68(r1), r11                     ; 2-byte Folded Reload
	bic	r11, r6
	add	r8, r6
.Ltmp171:
	.loc	4 143 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:11
	mov	#1, r4
	mov	70(r1), r11                     ; 2-byte Folded Reload
	bic	r11, r4
	add	r5, r4
.Ltmp172:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r15, 92(r1)                     ; 2-byte Folded Spill
.Ltmp173:
	.loc	4 145 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	cmp	r13, r15
	mov	r2, r15
	.loc	4 149 22                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:22
	mov	64(r1), r13                     ; 2-byte Folded Reload
	xor	r13, r9
.Ltmp174:
	.loc	4 141 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:16
	mov	r10, r8
	mov	98(r1), r13                     ; 2-byte Folded Reload
	mov	r13, 98(r1)                     ; 2-byte Folded Spill
	xor	r13, r8
	.loc	4 141 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:25
	sub	r10, r8
	.loc	4 147 15 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:147:15
	and	r7, r10
.Ltmp175:
	.loc	4 151 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:16
	mov	r4, r13
	and	r10, r13
	.loc	4 151 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	mov	78(r1), r11                     ; 2-byte Folded Reload
	add	r11, r13
	mov	r6, 88(r1)                      ; 2-byte Folded Spill
.Ltmp176:
	.loc	4 152 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:16
	and	r10, r6
	.loc	4 152 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	mov	96(r1), r11                     ; 2-byte Folded Reload
	add	r11, r6
	.loc	4 151 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	mov	#1, r11
	bic	r14, r11
	.loc	4 152 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	mov	#1, r5
	bic	r12, r5
	.loc	4 153 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:11
	mov	#1, r14
	mov	82(r1), r12                     ; 2-byte Folded Reload
	bic	r12, r14
	.loc	4 145 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	mov	#1, r12
	bic	r15, r12
	.loc	4 141 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:25
	mov	#1, r15
	mov	72(r1), r7                      ; 2-byte Folded Reload
	bic	r7, r15
	sub	r15, r8
.Ltmp177:
	.loc	4 145 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:16
	mov	66(r1), r15                     ; 2-byte Folded Reload
.Ltmp178:
	and	r15, r8
.Ltmp179:
	.loc	4 0 16 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:16
	mov	80(r1), r7                      ; 2-byte Folded Reload
	.loc	4 145 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	mov	86(r1), r15                     ; 2-byte Folded Reload
.Ltmp180:
	add	r15, r8
	add	r12, r8
.Ltmp181:
	.loc	4 153 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:16
	mov	r8, r12
	and	r10, r12
	.loc	4 153 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:11
	mov	98(r1), r15                     ; 2-byte Folded Reload
	add	r15, r12
	add	r14, r12
.Ltmp182:
	.loc	4 0 11                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	94(r1), r14                     ; 2-byte Folded Reload
.Ltmp183:
	.loc	4 149 22 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:22
	mov	74(r1), r15                     ; 2-byte Folded Reload
	xor	r15, r10
.Ltmp184:
	.loc	4 152 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	add	r6, r5
.Ltmp185:
	.loc	4 151 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	add	r13, r11
.Ltmp186:
	.loc	4 149 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:31
	tst	r9
	mov	r2, r13
	rra	r13
	and	#1, r13
	sub	r13, r10
.Ltmp187:
	.loc	4 0 31 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	100(r1), r15                    ; 2-byte Folded Reload
.Ltmp188:
	.loc	4 157 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:157:11
	mov	r15, r13
	swpb	r13
	mov.b	r13, r13
	add	r12, r12
.Ltmp189:
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	bis	r12, r13
.Ltmp190:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r13, 98(r1)                     ; 2-byte Folded Spill
.Ltmp191:
	mov	102(r1), r13                    ; 2-byte Folded Reload
.Ltmp192:
	.loc	4 156 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:156:11
	mov	r13, r12
	swpb	r12
	mov.b	r12, r12
	add	r5, r5
.Ltmp193:
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	bis	r5, r12
.Ltmp194:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r12, 96(r1)                     ; 2-byte Folded Spill
.Ltmp195:
	.loc	4 155 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:155:11
	mov	r4, r12
	mov.b	r12, r12
	swpb	r12
	clrc
	rrc	r14
.Ltmp196:
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	bis	r12, r14
.Ltmp197:
	.loc	4 129 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:129:5
	add	#-1, r7
.Ltmp198:
	.loc	4 149 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:31
	add	#-1, r9
.Ltmp199:
	.loc	4 0 31 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	r15, r12
.Ltmp200:
	.loc	4 157 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:157:11
	add	r12, r12
.Ltmp201:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
.Ltmp202:
	mov	r13, r12
.Ltmp203:
	.loc	4 156 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:156:11
	add	r12, r12
.Ltmp204:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
.Ltmp205:
	.loc	4 155 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:155:11
	clrc
	rrc	r4
.Ltmp206:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r4, 82(r1)                      ; 2-byte Folded Spill
.Ltmp207:
	mov	r8, 86(r1)                      ; 2-byte Folded Spill
.Ltmp208:
	mov	r9, 64(r1)                      ; 2-byte Folded Spill
.Ltmp209:
	jmp	.LBB0_71
.Ltmp210:
.LBB0_73:                               ;   in Loop: Header=BB0_69 Depth=1
	.loc	4 306 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:306:10
	mov	538(r1), r9
	mov	r9, r7
	swpb	r7
	sxt	r7
	rra	r7
.Ltmp211:
	.loc	4 0 10 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:10
	mov	96(r1), r12                     ; 2-byte Folded Reload
	.loc	4 308 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:10
	mov	r12, r14
	mov	r12, r13
	mov	r13, 96(r1)                     ; 2-byte Folded Spill
	swpb	r14
	sxt	r14
	rra	r14
	.loc	4 306 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:306:10
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	.loc	4 308 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:10
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	.loc	4 306 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:306:10
	mov	536(r1), r8
	mov	r8, 68(r1)                      ; 2-byte Folded Spill
	mov	r9, 82(r1)                      ; 2-byte Folded Spill
	.loc	4 308 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:21
	mov	r7, r10
	mov	r7, r11
	mov	102(r1), r12                    ; 2-byte Folded Reload
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
	mov	r14, 72(r1)                     ; 2-byte Folded Spill
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp212:
	mov	r12, r6
	mov	r13, r5
	mov	r14, 58(r1)                     ; 2-byte Folded Spill
	mov	r15, 80(r1)                     ; 2-byte Folded Spill
.Ltmp213:
	.loc	4 307 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:307:10
	mov	466(r1), r9
	mov	r9, r4
	swpb	r4
	sxt	r4
	rra	r4
	mov	98(r1), r12                     ; 2-byte Folded Reload
	.loc	4 308 28                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:28
	mov	r12, r14
	mov	r12, r13
	mov	r13, 98(r1)                     ; 2-byte Folded Spill
	swpb	r14
	sxt	r14
	rra	r14
	.loc	4 307 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:307:10
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	.loc	4 308 28                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:28
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	.loc	4 307 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:307:10
	mov	464(r1), r8
	mov	r8, 50(r1)                      ; 2-byte Folded Spill
	mov	r9, 66(r1)                      ; 2-byte Folded Spill
	.loc	4 308 39                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:39
	mov	r4, r10
	mov	r4, r11
	mov	100(r1), r12                    ; 2-byte Folded Reload
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	mov	r14, 70(r1)                     ; 2-byte Folded Spill
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp214:
	mov	r13, r11
	mov	r11, 48(r1)                     ; 2-byte Folded Spill
	mov	r14, 52(r1)                     ; 2-byte Folded Spill
	mov	r15, 78(r1)                     ; 2-byte Folded Spill
	.loc	4 308 26 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	add	r12, r6
.Ltmp215:
	cmp	r12, r6
	mov	#1, r12
	bic	r2, r12
	add	r11, r5
	mov	r12, 84(r1)                     ; 2-byte Folded Spill
	add	r12, r5
.Ltmp216:
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r5, 94(r1)                      ; 2-byte Folded Spill
	mov	r6, 60(r1)                      ; 2-byte Folded Spill
.Ltmp217:
	.loc	4 311 45 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:311:45
	mov	r6, r12
	mov	r5, r13
.Ltmp218:
	mov	#27193, r14
	mov	#1622, r15
	call	#__mspabi_mpyl
.Ltmp219:
	.loc	4 0 45 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:45
	mov	76(r1), r6                      ; 2-byte Folded Reload
	.loc	4 302 40 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:302:40
	swpb	r6
	sxt	r6
	rra	r6
.Ltmp220:
	.loc	4 0 40 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:40
	mov	62(r1), r5                      ; 2-byte Folded Reload
	.loc	4 301 40 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:301:40
	swpb	r5
	sxt	r5
	rra	r5
	.loc	4 302 40                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:302:40
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
.Ltmp221:
	.loc	4 303 24                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:24
	mov	98(r1), r14                     ; 2-byte Folded Reload
	and	r6, r14
	.loc	4 301 40                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:301:40
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
.Ltmp222:
	.loc	4 303 13                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:13
	mov	96(r1), r15                     ; 2-byte Folded Reload
	and	r5, r15
	.loc	4 303 19 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:19
	add	r14, r15
	.loc	4 303 24                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:24
	mov	100(r1), r8                     ; 2-byte Folded Reload
	and	r6, r8
	.loc	4 303 13                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:13
	mov	102(r1), r14                    ; 2-byte Folded Reload
	and	r5, r14
	.loc	4 303 19                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:19
	add	r14, r8
.Ltmp223:
	cmp	r14, r8
	mov	#1, r9
	bic	r2, r9
	add	r15, r9
.Ltmp224:
	.loc	4 311 60 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:311:60
	mov	r12, r14
	add	r8, r14
	cmp	r12, r14
	mov	#1, r12
	bic	r2, r12
	add	r9, r13
	add	r12, r13
	.loc	4 311 76 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:311:76
	and	#16383, r13
	.loc	4 311 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:311:8
	sub	r13, r9
.Ltmp225:
	cmp	r14, r8
	mov	#1, r12
	bic	r2, r12
	sub	r12, r9
.Ltmp226:
	sub	r14, r8
.Ltmp227:
	.loc	4 314 44 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:44
	mov	r9, r10
	swpb	r10
	sxt	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	mov	r8, 20(r1)                      ; 2-byte Folded Spill
.Ltmp228:
	.loc	4 0 44 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:44
	mov	r9, 18(r1)                      ; 2-byte Folded Spill
.Ltmp229:
	mov	r10, 16(r1)                     ; 2-byte Folded Spill
	.loc	4 314 42                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:42
	mov	r10, r11
	mov	#25609, r12
	mov	#4408, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
.Ltmp230:
	mov	r12, 42(r1)                     ; 2-byte Folded Spill
	mov	r13, 44(r1)                     ; 2-byte Folded Spill
	mov	r14, 54(r1)                     ; 2-byte Folded Spill
	mov	r15, 56(r1)                     ; 2-byte Folded Spill
	.loc	4 304 24 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:24
	mov	92(r1), r13                     ; 2-byte Folded Reload
	mov	r6, 76(r1)                      ; 2-byte Folded Spill
.Ltmp231:
	and	r6, r13
.Ltmp232:
	.loc	4 0 24 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:24
	mov	94(r1), r14                     ; 2-byte Folded Reload
.Ltmp233:
	.loc	4 304 13                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:13
	mov	90(r1), r12                     ; 2-byte Folded Reload
	mov	r5, 62(r1)                      ; 2-byte Folded Spill
.Ltmp234:
	and	r5, r12
.Ltmp235:
	.loc	4 304 19                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:19
	add	r12, r13
.Ltmp236:
	.loc	4 0 19                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:19
	mov	r13, 22(r1)                     ; 2-byte Folded Spill
.Ltmp237:
	.loc	4 304 19                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:19
	cmp	r12, r13
	mov	r2, 46(r1)                      ; 2-byte Folded Spill
	mov	48(r1), r13                     ; 2-byte Folded Reload
	.loc	4 308 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	cmp	r13, r14
	mov	r2, r12
.Ltmp238:
	cmp	r13, r14
	jeq	.LBB0_75
.Ltmp239:
; %bb.74:                               ;   in Loop: Header=BB0_69 Depth=1
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r13
	bic	r12, r13
	mov	r13, 84(r1)                     ; 2-byte Folded Spill
.Ltmp240:
.LBB0_75:                               ;   in Loop: Header=BB0_69 Depth=1
	mov	88(r1), r13                     ; 2-byte Folded Reload
	.loc	4 309 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:10
	mov	r13, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	.loc	4 309 21 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:21
	mov	68(r1), r8                      ; 2-byte Folded Reload
	mov	82(r1), r9                      ; 2-byte Folded Reload
	mov	r7, r10
	mov	r7, r11
	mov	90(r1), r12                     ; 2-byte Folded Reload
	mov	r14, 68(r1)                     ; 2-byte Folded Spill
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp241:
	mov	r12, r6
	mov	r13, r7
	mov	r14, r5
	mov	r15, 48(r1)                     ; 2-byte Folded Spill
	mov	86(r1), r13                     ; 2-byte Folded Reload
	.loc	4 309 28                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:28
	mov	r13, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	.loc	4 309 39                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:39
	mov	50(r1), r8                      ; 2-byte Folded Reload
	mov	66(r1), r9                      ; 2-byte Folded Reload
	mov	r4, r10
	mov	r4, r11
	mov	92(r1), r12                     ; 2-byte Folded Reload
	mov	r14, 66(r1)                     ; 2-byte Folded Spill
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp242:
	mov	r14, r10
	mov	r15, 50(r1)                     ; 2-byte Folded Spill
	.loc	4 309 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	add	r12, r6
.Ltmp243:
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r6, 82(r1)                      ; 2-byte Folded Spill
.Ltmp244:
	.loc	4 309 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	cmp	r12, r6
	mov	#1, r4
	bic	r2, r4
	add	r13, r7
	add	r4, r7
.Ltmp245:
	cmp	r13, r7
	mov	r2, r12
	cmp	r13, r7
	jeq	.LBB0_77
.Ltmp246:
; %bb.76:                               ;   in Loop: Header=BB0_69 Depth=1
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r4
	bic	r12, r4
.Ltmp247:
.LBB0_77:                               ;   in Loop: Header=BB0_69 Depth=1
	.loc	4 312 45 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:312:45
	mov	82(r1), r12                     ; 2-byte Folded Reload
	mov	r7, r13
	mov	#27193, r14
	mov	#1622, r15
	call	#__mspabi_mpyl
.Ltmp248:
	.loc	4 0 45 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:45
	mov	58(r1), r9                      ; 2-byte Folded Reload
	mov	52(r1), r14                     ; 2-byte Folded Reload
	.loc	4 308 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	add	r14, r9
	cmp	r14, r9
	mov	r2, 58(r1)                      ; 2-byte Folded Spill
	.loc	4 309 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	add	r10, r5
	cmp	r10, r5
	mov	r2, 40(r1)                      ; 2-byte Folded Spill
.Ltmp249:
	.loc	4 312 60                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:312:60
	mov	r12, r14
	mov	22(r1), r15                     ; 2-byte Folded Reload
	add	r15, r14
	cmp	r12, r14
	mov	r2, r12
	.loc	4 309 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	add	r5, r4
.Ltmp250:
	cmp	r5, r4
	mov	r2, 52(r1)                      ; 2-byte Folded Spill
	mov	84(r1), r11                     ; 2-byte Folded Reload
	.loc	4 308 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	add	r9, r11
.Ltmp251:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r11, 84(r1)                     ; 2-byte Folded Spill
.Ltmp252:
	.loc	4 308 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	cmp	r9, r11
	mov	r2, r5
	.loc	4 312 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:312:8
	cmp	r14, r15
	mov	r2, r15
.Ltmp253:
	.loc	4 0 8 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	60(r1), r11                     ; 2-byte Folded Reload
	mov	42(r1), r10                     ; 2-byte Folded Reload
	.loc	4 314 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:8
	add	r10, r11
.Ltmp254:
	cmp	r10, r11
	mov	#1, r11
.Ltmp255:
	bic	r2, r11
	mov	44(r1), r9                      ; 2-byte Folded Reload
	mov	94(r1), r10                     ; 2-byte Folded Reload
	add	r9, r10
	mov	r11, r6
	add	r11, r10
.Ltmp256:
	cmp	r9, r10
	mov	r2, r11
	mov	r10, 94(r1)                     ; 2-byte Folded Spill
.Ltmp257:
	cmp	r9, r10
	jeq	.LBB0_79
.Ltmp258:
; %bb.78:                               ;   in Loop: Header=BB0_69 Depth=1
	.loc	4 0 8 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	#1, r6
	bic	r11, r6
.Ltmp259:
.LBB0_79:                               ;   in Loop: Header=BB0_69 Depth=1
	mov	86(r1), r11                     ; 2-byte Folded Reload
	mov	76(r1), r10                     ; 2-byte Folded Reload
	and	r11, r10
	mov	88(r1), r11                     ; 2-byte Folded Reload
	mov	62(r1), r8                      ; 2-byte Folded Reload
	and	r11, r8
	add	r10, r8
	mov	#1, r9
	mov	46(r1), r11                     ; 2-byte Folded Reload
	bic	r11, r9
	add	r8, r9
	mov	#1, r11
	bic	r12, r11
	add	r9, r13
	add	r11, r13
	and	#16383, r13
	sub	r13, r9
	mov	#1, r12
	bic	r15, r12
	sub	r12, r9
.Ltmp260:
	mov	22(r1), r8                      ; 2-byte Folded Reload
	sub	r14, r8
.Ltmp261:
	.loc	4 315 44 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:44
	mov	r9, r10
	swpb	r10
	sxt	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	mov	r8, 22(r1)                      ; 2-byte Folded Spill
.Ltmp262:
	.loc	4 0 44 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:44
	mov	r9, 14(r1)                      ; 2-byte Folded Spill
.Ltmp263:
	mov	r10, 12(r1)                     ; 2-byte Folded Spill
	.loc	4 315 42                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:42
	mov	r10, r11
	mov	#25609, r12
	mov	#4408, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
.Ltmp264:
	.loc	4 0 42                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:42
	mov	82(r1), r11                     ; 2-byte Folded Reload
	.loc	4 315 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	add	r12, r11
	cmp	r12, r11
	mov	#1, r10
	bic	r2, r10
	add	r13, r7
.Ltmp265:
	add	r10, r7
	cmp	r13, r7
	mov	r2, r12
	cmp	r13, r7
	jeq	.LBB0_81
.Ltmp266:
; %bb.80:                               ;   in Loop: Header=BB0_69 Depth=1
	.loc	4 0 8                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	#1, r10
	bic	r12, r10
.Ltmp267:
.LBB0_81:                               ;   in Loop: Header=BB0_69 Depth=1
	mov	80(r1), r12                     ; 2-byte Folded Reload
	mov	78(r1), r11                     ; 2-byte Folded Reload
	add	r12, r11
	mov	48(r1), r12                     ; 2-byte Folded Reload
	mov	50(r1), r9                      ; 2-byte Folded Reload
	add	r12, r9
	mov	#1, r13
	mov	40(r1), r12                     ; 2-byte Folded Reload
	bic	r12, r13
	add	r9, r13
	mov	#1, r12
	mov	58(r1), r9                      ; 2-byte Folded Reload
	bic	r9, r12
	add	r11, r12
	mov	#1, r9
	bic	r5, r9
	add	r12, r9
.Ltmp268:
	mov	#1, r12
	mov	52(r1), r11                     ; 2-byte Folded Reload
	bic	r11, r12
	add	r13, r12
.Ltmp269:
	mov	84(r1), r5                      ; 2-byte Folded Reload
	mov	54(r1), r13                     ; 2-byte Folded Reload
	.loc	4 314 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:8
	add	r13, r5
	cmp	r13, r5
	mov	r2, r11
	mov	56(r1), r8                      ; 2-byte Folded Reload
	add	r9, r8
	mov	#1, r13
	bic	r11, r13
	add	r8, r13
	.loc	4 315 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	add	r14, r4
.Ltmp270:
	add	r4, r10
	cmp	r4, r10
	mov	r2, r8
	cmp	r14, r4
	mov	r2, r14
	mov	r6, r9
.Ltmp271:
	.loc	4 314 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:8
	add	r5, r9
.Ltmp272:
	cmp	r5, r9
	mov	#1, r4
	bic	r2, r4
	.loc	4 315 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	mov	#1, r11
	bic	r8, r11
	mov	#1, r8
	bic	r14, r8
	add	r12, r15
	add	r8, r15
	add	r11, r15
	.loc	4 314 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:8
	add	r13, r4
.Ltmp273:
	.loc	4 0 8 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	94(r1), r6                      ; 2-byte Folded Reload
	clr	r5
.Ltmp274:
.LBB0_82:                               ;   Parent Loop BB0_69 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	swpb	r6
	mov	r9, r12
	add	r12, r12
	add	r12, r12
	mov.b	r6, r6
	clrc
	rrc	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	bis	r12, r6
.Ltmp275:
	mov	r6, 94(r1)                      ; 2-byte Folded Spill
.Ltmp276:
	swpb	r7
	mov	r10, r12
	add	r12, r12
	add	r12, r12
	mov.b	r7, r7
	clrc
	rrc	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	bis	r12, r7
.Ltmp277:
	swpb	r9
	mov	r4, r12
	add	r12, r12
	add	r12, r12
	mov.b	r9, r9
	clrc
	rrc	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	bis	r12, r9
.Ltmp278:
	mov	r9, 84(r1)                      ; 2-byte Folded Spill
.Ltmp279:
	swpb	r10
	mov	r15, r12
	add	r12, r12
	add	r12, r12
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	bis	r12, r10
.Ltmp280:
	.loc	4 319 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:319:5
	cmp	#68, r5
	mov	r10, r6
.Ltmp281:
	jeq	.LBB0_96
.Ltmp282:
; %bb.83:                               ;   in Loop: Header=BB0_82 Depth=2
	.loc	4 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r4, 80(r1)                      ; 2-byte Folded Spill
	mov	r15, 82(r1)                     ; 2-byte Folded Spill
	mov	r1, r12
	add	#536, r12
.Ltmp283:
	.loc	4 320 14 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:320:14
	add	r5, r12
	mov	6(r12), r9
	mov	r9, r4
	swpb	r4
	sxt	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	mov	r12, 62(r1)                     ; 2-byte Folded Spill
	mov	4(r12), r8
	mov	r8, 42(r1)                      ; 2-byte Folded Spill
	mov	r9, 46(r1)                      ; 2-byte Folded Spill
	.loc	4 323 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:26
	mov	r4, r10
	mov	r4, r11
	mov	90(r1), r12                     ; 2-byte Folded Reload
	mov	88(r1), r13                     ; 2-byte Folded Reload
	mov	68(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp284:
	mov	r12, 48(r1)                     ; 2-byte Folded Spill
	mov	r13, 76(r1)                     ; 2-byte Folded Spill
	mov	r14, 50(r1)                     ; 2-byte Folded Spill
	mov	r15, 58(r1)                     ; 2-byte Folded Spill
	mov	r1, r12
	add	#464, r12
.Ltmp285:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r5, 78(r1)                      ; 2-byte Folded Spill
.Ltmp286:
	.loc	4 321 14 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:321:14
	add	r5, r12
	mov	6(r12), r9
	mov	r9, r5
	swpb	r5
	sxt	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	mov	r12, 60(r1)                     ; 2-byte Folded Spill
	mov	4(r12), r8
	mov	r8, 36(r1)                      ; 2-byte Folded Spill
	mov	r9, 40(r1)                      ; 2-byte Folded Spill
	.loc	4 323 44                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:44
	mov	r5, r10
	mov	r5, r11
	mov	92(r1), r12                     ; 2-byte Folded Reload
	mov	86(r1), r13                     ; 2-byte Folded Reload
	mov	66(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp287:
	mov	r14, 56(r1)                     ; 2-byte Folded Spill
	mov	r15, 52(r1)                     ; 2-byte Folded Spill
	mov	48(r1), r14                     ; 2-byte Folded Reload
	.loc	4 323 31 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	add	r14, r7
.Ltmp288:
	.loc	4 323 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	add	r7, r12
	mov	r12, 54(r1)                     ; 2-byte Folded Spill
	cmp	r7, r12
	mov	r2, r12
	.loc	4 323 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	cmp	r14, r7
	mov	#1, r14
	bic	r2, r14
	mov	76(r1), r15                     ; 2-byte Folded Reload
	add	r15, r6
.Ltmp289:
	add	r14, r6
	cmp	r15, r6
	mov	r15, r11
	mov	r2, r15
	cmp	r11, r6
	jeq	.LBB0_85
.Ltmp290:
; %bb.84:                               ;   in Loop: Header=BB0_82 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r14
	bic	r15, r14
.Ltmp291:
.LBB0_85:                               ;   in Loop: Header=BB0_82 Depth=2
	mov	r14, 44(r1)                     ; 2-byte Folded Spill
	.loc	4 323 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	mov	#1, r14
	bic	r12, r14
	add	r6, r13
	add	r14, r13
	cmp	r6, r13
	mov	r2, r12
	mov	r13, 76(r1)                     ; 2-byte Folded Spill
	cmp	r6, r13
	jeq	.LBB0_87
.Ltmp292:
; %bb.86:                               ;   in Loop: Header=BB0_82 Depth=2
	.loc	4 0 49                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:49
	mov	#1, r14
	bic	r12, r14
.Ltmp293:
.LBB0_87:                               ;   in Loop: Header=BB0_82 Depth=2
	mov	r14, 48(r1)                     ; 2-byte Folded Spill
	.loc	4 322 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:26
	mov	42(r1), r8                      ; 2-byte Folded Reload
	mov	46(r1), r9                      ; 2-byte Folded Reload
	mov	r4, r10
	mov	r4, r11
	mov	102(r1), r12                    ; 2-byte Folded Reload
	mov	96(r1), r13                     ; 2-byte Folded Reload
	mov	72(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp294:
	mov	r12, r6
	mov	r13, r4
	mov	r14, 32(r1)                     ; 2-byte Folded Spill
	mov	r15, 38(r1)                     ; 2-byte Folded Spill
	.loc	4 322 44 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:44
	mov	36(r1), r8                      ; 2-byte Folded Reload
	mov	40(r1), r9                      ; 2-byte Folded Reload
	mov	r5, r10
	mov	r5, r11
	mov	100(r1), r12                    ; 2-byte Folded Reload
	mov	98(r1), r13                     ; 2-byte Folded Reload
	mov	70(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp295:
	mov	r12, r5
	mov	r13, r7
	mov	r14, 46(r1)                     ; 2-byte Folded Spill
	mov	r15, 42(r1)                     ; 2-byte Folded Spill
	mov	94(r1), r13                     ; 2-byte Folded Reload
	.loc	4 322 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	add	r6, r13
	.loc	4 322 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:49
	add	r13, r5
	cmp	r13, r5
	mov	r2, r12
	.loc	4 322 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	cmp	r6, r13
	mov	#1, r15
	bic	r2, r15
	mov	84(r1), r14                     ; 2-byte Folded Reload
	add	r4, r14
	add	r15, r14
	cmp	r4, r14
	mov	r2, r13
	cmp	r4, r14
	jeq	.LBB0_89
.Ltmp296:
; %bb.88:                               ;   in Loop: Header=BB0_82 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r15
	bic	r13, r15
.Ltmp297:
.LBB0_89:                               ;   in Loop: Header=BB0_82 Depth=2
	mov	r15, 34(r1)                     ; 2-byte Folded Spill
	.loc	4 322 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:49
	mov	#1, r13
	bic	r12, r13
	add	r14, r7
	add	r13, r7
	cmp	r14, r7
	mov	r2, r12
	cmp	r14, r7
	mov	80(r1), r4                      ; 2-byte Folded Reload
	jeq	.LBB0_91
.Ltmp298:
; %bb.90:                               ;   in Loop: Header=BB0_82 Depth=2
	.loc	4 0 49                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:49
	mov	#1, r13
	bic	r12, r13
.Ltmp299:
.LBB0_91:                               ;   in Loop: Header=BB0_82 Depth=2
	mov	r13, 40(r1)                     ; 2-byte Folded Spill
	mov	78(r1), r12                     ; 2-byte Folded Reload
	.loc	4 322 60                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:60
	mov	p521_const_modinfo_scalar+6(r12), r9
	mov	r9, r10
	swpb	r10
	sxt	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	mov	p521_const_modinfo_scalar+4(r12), r8
	.loc	4 322 82                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:82
	mov	r10, r11
	mov	20(r1), r12                     ; 2-byte Folded Reload
	mov	18(r1), r13                     ; 2-byte Folded Reload
	mov	16(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp300:
	mov	r14, 36(r1)                     ; 2-byte Folded Spill
	mov	r15, 30(r1)                     ; 2-byte Folded Spill
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	add	r5, r12
.Ltmp301:
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	r12, 28(r1)                     ; 2-byte Folded Spill
.Ltmp302:
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	cmp	r5, r12
	mov	#1, r14
	bic	r2, r14
	add	r7, r13
	add	r14, r13
.Ltmp303:
	cmp	r7, r13
	mov	r2, r12
	mov	r13, 94(r1)                     ; 2-byte Folded Spill
.Ltmp304:
	cmp	r7, r13
	jeq	.LBB0_93
.Ltmp305:
; %bb.92:                               ;   in Loop: Header=BB0_82 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r14
	bic	r12, r14
.Ltmp306:
.LBB0_93:                               ;   in Loop: Header=BB0_82 Depth=2
	mov	r14, 84(r1)                     ; 2-byte Folded Spill
	swpb	r4
	sxt	r4
	mov	82(r1), r5                      ; 2-byte Folded Reload
	swpb	r5
	sxt	r5
	rra	r4
	rra	r5
	rra	r4
	rra	r5
	rra	r4
	rra	r5
	rra	r4
	rra	r5
	rra	r4
	rra	r5
	rra	r4
.Ltmp307:
	rra	r5
.Ltmp308:
	mov	r4, 80(r1)                      ; 2-byte Folded Spill
.Ltmp309:
	rra	r4
.Ltmp310:
	mov	r5, 82(r1)                      ; 2-byte Folded Spill
.Ltmp311:
	rra	r5
.Ltmp312:
	.loc	4 323 82 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:82
	mov	r10, r11
	mov	22(r1), r12                     ; 2-byte Folded Reload
	mov	14(r1), r13                     ; 2-byte Folded Reload
	mov	12(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp313:
	mov	r12, r9
	mov	r14, 26(r1)                     ; 2-byte Folded Spill
	mov	r15, 24(r1)                     ; 2-byte Folded Spill
	mov	54(r1), r14                     ; 2-byte Folded Reload
	.loc	4 323 12 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:12
	add	r14, r9
.Ltmp314:
	cmp	r14, r9
	mov	#1, r12
	bic	r2, r12
	mov	76(r1), r14                     ; 2-byte Folded Reload
	add	r14, r13
	add	r12, r13
.Ltmp315:
	cmp	r14, r13
	mov	r2, r11
	mov	r13, 54(r1)                     ; 2-byte Folded Spill
.Ltmp316:
	cmp	r14, r13
	jeq	.LBB0_95
.Ltmp317:
; %bb.94:                               ;   in Loop: Header=BB0_82 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r12
	bic	r11, r12
.Ltmp318:
.LBB0_95:                               ;   in Loop: Header=BB0_82 Depth=2
	mov	r12, 76(r1)                     ; 2-byte Folded Spill
	mov	80(r1), r6                      ; 2-byte Folded Reload
	mov	32(r1), r12                     ; 2-byte Folded Reload
	.loc	4 322 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	add	r12, r6
	cmp	r12, r6
	mov	r2, r8
	mov	38(r1), r12                     ; 2-byte Folded Reload
	add	r4, r12
	mov	82(r1), r11                     ; 2-byte Folded Reload
	mov	50(r1), r13                     ; 2-byte Folded Reload
	.loc	4 323 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	add	r13, r11
	cmp	r13, r11
	mov	r2, r15
	mov	58(r1), r7                      ; 2-byte Folded Reload
	add	r5, r7
	mov	44(r1), r14                     ; 2-byte Folded Reload
	add	r11, r14
	cmp	r11, r14
	mov	r2, r5
.Ltmp319:
	.loc	4 0 31 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	56(r1), r13                     ; 2-byte Folded Reload
	.loc	4 323 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	add	r14, r13
	cmp	r14, r13
	mov	r2, r11
	.loc	4 323 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	mov	#1, r4
.Ltmp320:
	bic	r15, r4
	add	r7, r4
	mov	34(r1), r15                     ; 2-byte Folded Reload
	.loc	4 322 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	add	r6, r15
	cmp	r6, r15
	mov	r2, 80(r1)                      ; 2-byte Folded Spill
	mov	46(r1), r14                     ; 2-byte Folded Reload
	.loc	4 322 49 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:49
	add	r15, r14
	cmp	r15, r14
	mov	r2, 82(r1)                      ; 2-byte Folded Spill
	.loc	4 322 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	mov	#1, r10
	bic	r8, r10
	add	r12, r10
	mov	94(r1), r6                      ; 2-byte Folded Reload
	.loc	4 324 35 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:324:35
	mov	r6, r8
	and	#16383, r8
	mov	62(r1), r7                      ; 2-byte Folded Reload
	.loc	4 324 21 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:324:21
	mov	r8, 2(r7)
	mov	28(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 0(r7)
.Ltmp321:
	.loc	4 0 21                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:21
	mov	54(r1), r7                      ; 2-byte Folded Reload
	.loc	4 325 35 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:325:35
	mov	r7, r8
	and	#16383, r8
	mov	60(r1), r15                     ; 2-byte Folded Reload
	.loc	4 325 21 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:325:21
	mov	r8, 2(r15)
	mov	r9, 0(r15)
	.loc	4 323 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	mov	#1, r12
	bic	r5, r12
	add	r4, r12
	.loc	4 323 49 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	mov	52(r1), r15                     ; 2-byte Folded Reload
	add	r15, r12
	mov	#1, r8
	bic	r11, r8
	add	r12, r8
	mov	48(r1), r15                     ; 2-byte Folded Reload
	add	r13, r15
	cmp	r13, r15
	mov	#1, r12
	bic	r2, r12
	add	r8, r12
	.loc	4 322 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	mov	#1, r9
.Ltmp322:
	mov	80(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r9
	add	r10, r9
	mov	76(r1), r10                     ; 2-byte Folded Reload
	.loc	4 322 49 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:49
	mov	42(r1), r13                     ; 2-byte Folded Reload
	add	r13, r9
	.loc	4 323 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:12
	mov	24(r1), r13                     ; 2-byte Folded Reload
	add	r13, r12
	mov	26(r1), r8                      ; 2-byte Folded Reload
	add	r15, r8
	cmp	r15, r8
	mov	r2, r15
	.loc	4 322 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:49
	mov	#1, r11
	mov	82(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r11
	add	r9, r11
	mov	40(r1), r9                      ; 2-byte Folded Reload
	add	r14, r9
	cmp	r14, r9
	mov	#1, r13
	bic	r2, r13
	add	r11, r13
	.loc	4 322 12 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	mov	30(r1), r14                     ; 2-byte Folded Reload
	add	r14, r13
	mov	36(r1), r14                     ; 2-byte Folded Reload
	add	r9, r14
	cmp	r9, r14
	mov	#1, r11
	bic	r2, r11
	add	r13, r11
	.loc	4 323 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:12
	mov	#1, r13
	bic	r15, r13
	add	r12, r13
	add	r8, r10
.Ltmp323:
	cmp	r8, r10
	mov	r2, r12
	mov	84(r1), r9                      ; 2-byte Folded Reload
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	add	r14, r9
.Ltmp324:
	cmp	r14, r9
	mov	#1, r4
	bic	r2, r4
	.loc	4 323 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:12
	mov	#1, r15
	bic	r12, r15
	add	r13, r15
.Ltmp325:
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	add	r11, r4
.Ltmp326:
	.loc	4 0 12 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	78(r1), r5                      ; 2-byte Folded Reload
.Ltmp327:
	.loc	4 319 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:319:5
	add	#4, r5
.Ltmp328:
	.loc	4 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	br	#.LBB0_82
.Ltmp329:
.LBB0_96:                               ;   in Loop: Header=BB0_69 Depth=1
	mov	r6, 76(r1)                      ; 2-byte Folded Spill
	mov	2(r1), r6                       ; 2-byte Folded Reload
.Ltmp330:
	.loc	4 377 23 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:23
	mov	r6, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	.loc	4 377 21 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:21
	mov	102(r1), r8                     ; 2-byte Folded Reload
	mov	96(r1), r9                      ; 2-byte Folded Reload
	mov	72(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	8(r1), r12                      ; 2-byte Folded Reload
	mov	r6, r13
	mov	r14, 58(r1)                     ; 2-byte Folded Spill
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp331:
	mov	r12, 80(r1)                     ; 2-byte Folded Spill
	mov	r13, 82(r1)                     ; 2-byte Folded Spill
	mov	r14, 62(r1)                     ; 2-byte Folded Spill
	mov	r15, 78(r1)                     ; 2-byte Folded Spill
	mov	4(r1), r5                       ; 2-byte Folded Reload
.Ltmp332:
	.loc	4 377 41                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:41
	mov	r5, r4
	swpb	r4
	sxt	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	.loc	4 377 39                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:39
	mov	100(r1), r8                     ; 2-byte Folded Reload
	mov	98(r1), r9                      ; 2-byte Folded Reload
	mov	70(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	10(r1), r12                     ; 2-byte Folded Reload
	mov	r5, r13
	mov	r4, r14
	mov	r4, r15
	call	#__mspabi_mpyll
.Ltmp333:
	mov	r14, 60(r1)                     ; 2-byte Folded Spill
	mov	r15, 56(r1)                     ; 2-byte Folded Spill
	mov	80(r1), r14                     ; 2-byte Folded Reload
	.loc	4 377 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:26
	add	r14, r12
.Ltmp334:
	cmp	r14, r12
	mov	#1, r14
	bic	r2, r14
	mov	82(r1), r12                     ; 2-byte Folded Reload
.Ltmp335:
	add	r12, r13
	add	r14, r13
.Ltmp336:
	cmp	r12, r13
	mov	r12, r15
	mov	r2, r12
	mov	r13, 80(r1)                     ; 2-byte Folded Spill
.Ltmp337:
	cmp	r15, r13
	jeq	.LBB0_98
.Ltmp338:
; %bb.97:                               ;   in Loop: Header=BB0_69 Depth=1
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r14
	bic	r12, r14
.Ltmp339:
.LBB0_98:                               ;   in Loop: Header=BB0_69 Depth=1
	mov	r14, 82(r1)                     ; 2-byte Folded Spill
	.loc	4 378 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:21
	mov	90(r1), r8                      ; 2-byte Folded Reload
	mov	88(r1), r9                      ; 2-byte Folded Reload
	mov	68(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	8(r1), r12                      ; 2-byte Folded Reload
	mov	r6, r13
	mov	58(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp340:
	mov	r12, r6
.Ltmp341:
	mov	r13, 52(r1)                     ; 2-byte Folded Spill
	mov	r14, 54(r1)                     ; 2-byte Folded Spill
	mov	r15, 58(r1)                     ; 2-byte Folded Spill
	.loc	4 378 39 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:39
	mov	92(r1), r8                      ; 2-byte Folded Reload
	mov	86(r1), r9                      ; 2-byte Folded Reload
	mov	66(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	10(r1), r12                     ; 2-byte Folded Reload
	mov	r5, r13
	mov	r4, r14
	mov	r4, r15
	call	#__mspabi_mpyll
.Ltmp342:
	mov	r13, r4
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	add	r6, r12
	cmp	r6, r12
	mov	#1, r5
.Ltmp343:
	bic	r2, r5
	mov	52(r1), r12                     ; 2-byte Folded Reload
	add	r12, r4
	add	r5, r4
	cmp	r12, r4
	mov	r12, r13
	mov	r2, r12
	cmp	r13, r4
	jeq	.LBB0_100
.Ltmp344:
; %bb.99:                               ;   in Loop: Header=BB0_69 Depth=1
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r5
	bic	r12, r5
.Ltmp345:
.LBB0_100:                              ;   in Loop: Header=BB0_69 Depth=1
	mov	78(r1), r13                     ; 2-byte Folded Reload
	.loc	4 377 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:26
	mov	56(r1), r12                     ; 2-byte Folded Reload
	add	r12, r13
	mov	62(r1), r12                     ; 2-byte Folded Reload
	mov	60(r1), r10                     ; 2-byte Folded Reload
	add	r12, r10
	cmp	r12, r10
	mov	#1, r12
	bic	r2, r12
	add	r13, r12
	mov	54(r1), r11                     ; 2-byte Folded Reload
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	add	r11, r14
	add	r14, r5
	cmp	r14, r5
	mov	r2, r13
	cmp	r11, r14
	mov	r2, r14
	mov	58(r1), r6                      ; 2-byte Folded Reload
	add	r15, r6
	mov	82(r1), r11                     ; 2-byte Folded Reload
	.loc	4 377 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:26
	add	r10, r11
.Ltmp346:
	cmp	r10, r11
	mov	#1, r8
	bic	r2, r8
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	mov	#1, r15
	bic	r13, r15
	mov	#1, r9
	bic	r14, r9
	add	r6, r9
	add	r15, r9
	.loc	4 377 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:26
	add	r12, r8
.Ltmp347:
	.loc	4 330 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:330:35
	mov	r7, 532(r1)
.Ltmp348:
	.loc	4 329 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:329:35
	mov	94(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 604(r1)
	clr	r7
	.loc	4 330 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:330:35
	mov	76(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 534(r1)
	.loc	4 329 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:329:35
	mov	84(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 606(r1)
.Ltmp349:
	.loc	4 0 35 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:35
	mov	80(r1), r13                     ; 2-byte Folded Reload
.Ltmp350:
.LBB0_101:                              ;   Parent Loop BB0_69 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	swpb	r13
	mov	r11, r12
	add	r12, r12
	add	r12, r12
	mov.b	r13, r13
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	bis	r12, r13
.Ltmp351:
	swpb	r4
	mov	r5, r12
	add	r12, r12
	add	r12, r12
	mov.b	r4, r4
	clrc
	rrc	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	bis	r12, r4
.Ltmp352:
	swpb	r11
	mov	r8, 78(r1)                      ; 2-byte Folded Spill
	mov	r8, r12
	add	r12, r12
	add	r12, r12
	mov.b	r11, r11
	clrc
	rrc	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	bis	r12, r11
.Ltmp353:
	swpb	r5
	mov	r9, r12
	add	r12, r12
	add	r12, r12
	mov.b	r5, r5
	clrc
	rrc	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	bis	r12, r5
.Ltmp354:
	.loc	4 382 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:382:5
	cmp	#68, r7
	jeq	.LBB0_111
.Ltmp355:
; %bb.102:                              ;   in Loop: Header=BB0_101 Depth=2
	.loc	4 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r9, 60(r1)                      ; 2-byte Folded Spill
	mov	r13, 80(r1)                     ; 2-byte Folded Spill
.Ltmp356:
	mov	r11, 82(r1)                     ; 2-byte Folded Spill
.Ltmp357:
	mov	r1, r12
	add	#392, r12
.Ltmp358:
	.loc	4 383 14 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:383:14
	add	r7, r12
	mov	6(r12), r9
	mov	r9, r6
	swpb	r6
	sxt	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	mov	r12, 58(r1)                     ; 2-byte Folded Spill
	mov	4(r12), r8
	mov	r8, 38(r1)                      ; 2-byte Folded Spill
	mov	r9, 40(r1)                      ; 2-byte Folded Spill
	.loc	4 386 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:26
	mov	r6, r10
	mov	r6, r11
	mov	90(r1), r12                     ; 2-byte Folded Reload
	mov	88(r1), r13                     ; 2-byte Folded Reload
	mov	68(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp359:
	mov	r12, 50(r1)                     ; 2-byte Folded Spill
	mov	r13, 94(r1)                     ; 2-byte Folded Spill
	mov	r14, 48(r1)                     ; 2-byte Folded Spill
	mov	r15, 56(r1)                     ; 2-byte Folded Spill
	mov	r1, r12
	add	#320, r12
.Ltmp360:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r7, 62(r1)                      ; 2-byte Folded Spill
.Ltmp361:
	.loc	4 384 14 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:384:14
	add	r7, r12
	mov	6(r12), r9
	mov	r9, r7
	swpb	r7
	sxt	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	mov	r12, 52(r1)                     ; 2-byte Folded Spill
	mov	4(r12), r8
	mov	r8, 32(r1)                      ; 2-byte Folded Spill
	mov	r9, 36(r1)                      ; 2-byte Folded Spill
	.loc	4 386 44                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:44
	mov	r7, r10
	mov	r7, r11
	mov	92(r1), r12                     ; 2-byte Folded Reload
	mov	86(r1), r13                     ; 2-byte Folded Reload
	mov	66(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp362:
	mov	r14, 46(r1)                     ; 2-byte Folded Spill
	mov	r15, 54(r1)                     ; 2-byte Folded Spill
	mov	50(r1), r14                     ; 2-byte Folded Reload
	.loc	4 386 31 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	add	r14, r4
.Ltmp363:
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r4, r12
.Ltmp364:
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	r12, 44(r1)                     ; 2-byte Folded Spill
.Ltmp365:
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	cmp	r4, r12
	mov	r2, r12
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	cmp	r14, r4
	mov	#1, r15
	bic	r2, r15
	mov	94(r1), r14                     ; 2-byte Folded Reload
	add	r14, r5
.Ltmp366:
	add	r15, r5
	cmp	r14, r5
	mov	r14, r11
	mov	r2, r14
	cmp	r11, r5
	jeq	.LBB0_104
.Ltmp367:
; %bb.103:                              ;   in Loop: Header=BB0_101 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r15
	bic	r14, r15
.Ltmp368:
.LBB0_104:                              ;   in Loop: Header=BB0_101 Depth=2
	mov	r15, 42(r1)                     ; 2-byte Folded Spill
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	mov	#1, r14
	bic	r12, r14
	add	r5, r13
	add	r14, r13
.Ltmp369:
	cmp	r5, r13
	mov	r2, r12
	mov	r13, 94(r1)                     ; 2-byte Folded Spill
.Ltmp370:
	cmp	r5, r13
	jeq	.LBB0_106
.Ltmp371:
; %bb.105:                              ;   in Loop: Header=BB0_101 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r14
	bic	r12, r14
.Ltmp372:
.LBB0_106:                              ;   in Loop: Header=BB0_101 Depth=2
	mov	r14, 50(r1)                     ; 2-byte Folded Spill
	.loc	4 385 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:26
	mov	38(r1), r8                      ; 2-byte Folded Reload
	mov	40(r1), r9                      ; 2-byte Folded Reload
	mov	r6, r10
	mov	r6, r11
	mov	102(r1), r12                    ; 2-byte Folded Reload
	mov	96(r1), r13                     ; 2-byte Folded Reload
	mov	72(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp373:
	mov	r12, r6
	mov	r13, r4
	mov	r14, 34(r1)                     ; 2-byte Folded Spill
	mov	r15, 40(r1)                     ; 2-byte Folded Spill
	.loc	4 385 44 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:44
	mov	32(r1), r8                      ; 2-byte Folded Reload
	mov	36(r1), r9                      ; 2-byte Folded Reload
	mov	r7, r10
	mov	r7, r11
	mov	100(r1), r12                    ; 2-byte Folded Reload
	mov	98(r1), r13                     ; 2-byte Folded Reload
	mov	70(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp374:
	mov	r14, 36(r1)                     ; 2-byte Folded Spill
	mov	r15, 38(r1)                     ; 2-byte Folded Spill
	mov	80(r1), r11                     ; 2-byte Folded Reload
	.loc	4 385 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	add	r6, r11
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	add	r11, r12
.Ltmp375:
	cmp	r11, r12
	mov	r2, r9
	.loc	4 385 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	cmp	r6, r11
	mov	#1, r11
	bic	r2, r11
	mov	82(r1), r8                      ; 2-byte Folded Reload
	add	r4, r8
	add	r11, r8
	cmp	r4, r8
	mov	r2, r10
	cmp	r4, r8
	jeq	.LBB0_108
.Ltmp376:
; %bb.107:                              ;   in Loop: Header=BB0_101 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r11
	bic	r10, r11
.Ltmp377:
.LBB0_108:                              ;   in Loop: Header=BB0_101 Depth=2
	mov	78(r1), r4                      ; 2-byte Folded Reload
	swpb	r4
	sxt	r4
	mov	60(r1), r7                      ; 2-byte Folded Reload
	swpb	r7
	sxt	r7
	rra	r4
	rra	r7
	rra	r4
	rra	r7
	rra	r4
	rra	r7
	rra	r4
	rra	r7
	rra	r4
	rra	r7
	rra	r4
.Ltmp378:
	rra	r7
.Ltmp379:
	mov	r4, r6
	rra	r6
.Ltmp380:
	mov	r7, r5
.Ltmp381:
	rra	r7
.Ltmp382:
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	mov	#1, r14
	bic	r9, r14
	add	r8, r13
	add	r14, r13
.Ltmp383:
	cmp	r8, r13
	mov	r2, r9
	cmp	r8, r13
	jeq	.LBB0_110
.Ltmp384:
; %bb.109:                              ;   in Loop: Header=BB0_101 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r14
	bic	r9, r14
.Ltmp385:
.LBB0_110:                              ;   in Loop: Header=BB0_101 Depth=2
	mov	r14, 80(r1)                     ; 2-byte Folded Spill
	mov	34(r1), r15                     ; 2-byte Folded Reload
	.loc	4 385 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	add	r15, r4
.Ltmp386:
	cmp	r15, r4
	mov	r2, r8
	mov	40(r1), r14                     ; 2-byte Folded Reload
	add	r6, r14
	mov	r5, r9
	mov	48(r1), r15                     ; 2-byte Folded Reload
	.loc	4 386 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	add	r15, r9
	cmp	r15, r9
	mov	r2, r5
.Ltmp387:
	.loc	4 0 31 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	56(r1), r15                     ; 2-byte Folded Reload
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	add	r7, r15
	mov	42(r1), r10                     ; 2-byte Folded Reload
	add	r9, r10
	cmp	r9, r10
	mov	r2, 82(r1)                      ; 2-byte Folded Spill
	.loc	4 387 35 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:387:35
	mov	r13, r7
.Ltmp388:
	and	#16383, r7
	mov	58(r1), r6                      ; 2-byte Folded Reload
.Ltmp389:
	.loc	4 387 21 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:387:21
	mov	r7, 2(r6)
	mov	r12, 0(r6)
.Ltmp390:
	.loc	4 0 21                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:21
	mov	94(r1), r12                     ; 2-byte Folded Reload
	.loc	4 388 35 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:388:35
	and	#16383, r12
	mov	52(r1), r7                      ; 2-byte Folded Reload
	.loc	4 388 21 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:388:21
	mov	r12, 2(r7)
	mov	44(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 0(r7)
	mov	46(r1), r12                     ; 2-byte Folded Reload
	.loc	4 386 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r10, r12
	cmp	r10, r12
	mov	r2, r9
	mov	50(r1), r6                      ; 2-byte Folded Reload
	add	r12, r6
.Ltmp391:
	cmp	r12, r6
	mov	r2, r12
	.loc	4 385 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	add	r4, r11
	cmp	r4, r11
	mov	r2, r4
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	mov	#1, r7
	bic	r5, r7
	add	r15, r7
	mov	36(r1), r15                     ; 2-byte Folded Reload
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	add	r11, r15
	cmp	r11, r15
	mov	r2, r11
	.loc	4 385 31 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	mov	#1, r5
	bic	r8, r5
	add	r14, r5
	mov	80(r1), r10                     ; 2-byte Folded Reload
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	add	r15, r10
.Ltmp392:
	cmp	r15, r10
	mov	r2, r14
	.loc	4 385 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	mov	#1, r8
	bic	r4, r8
	add	r5, r8
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	mov	38(r1), r15                     ; 2-byte Folded Reload
	add	r15, r8
	mov	#1, r15
	bic	r11, r15
	add	r8, r15
	mov	#1, r8
	bic	r14, r8
	.loc	4 386 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	mov	#1, r14
	bic	r12, r14
	mov	#1, r11
	bic	r9, r11
	.loc	4 386 31 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	mov	#1, r12
	mov	82(r1), r9                      ; 2-byte Folded Reload
	bic	r9, r12
	mov	r12, r9
	add	r7, r9
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	mov	54(r1), r12                     ; 2-byte Folded Reload
	add	r12, r9
	add	r11, r9
	add	r14, r9
.Ltmp393:
	.loc	4 385 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	add	r15, r8
.Ltmp394:
	.loc	4 0 12 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	62(r1), r7                      ; 2-byte Folded Reload
.Ltmp395:
	.loc	4 382 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:382:5
	add	#4, r7
.Ltmp396:
	.loc	4 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r10, r11
.Ltmp397:
	mov	94(r1), r4                      ; 2-byte Folded Reload
	mov	r6, r5
.Ltmp398:
	jmp	.LBB0_101
.Ltmp399:
.LBB0_111:                              ;   in Loop: Header=BB0_69 Depth=1
	.loc	4 393 35 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:393:35
	mov	r4, 388(r1)
	mov	r5, 390(r1)
	.loc	4 392 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:392:35
	mov	r13, 460(r1)
	mov	r11, 462(r1)
.Ltmp400:
	.loc	4 0 35 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:35
	mov	6(r1), r12                      ; 2-byte Folded Reload
.Ltmp401:
	.loc	4 407 45 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:407:45
	inc	r12
.Ltmp402:
	.loc	4 0 45 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:45
	mov	84(r1), r13                     ; 2-byte Folded Reload
.Ltmp403:
	mov	74(r1), r10                     ; 2-byte Folded Reload
	br	#.LBB0_69
.Ltmp404:
.LBB0_112:
	.loc	4 163 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:163:10
	mov	100(r1), r12                    ; 2-byte Folded Reload
.Ltmp405:
	mov	r12, 308(r1)
	mov	98(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 310(r1)
	clr	r12
.Ltmp406:
.LBB0_113:                              ; =>This Inner Loop Header: Depth=1
	.loc	4 75 5                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:75:5
	cmp	#72, r12
	jeq	.LBB0_115
.Ltmp407:
; %bb.114:                              ;   in Loop: Header=BB0_113 Depth=1
	.loc	4 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r1, r13
	add	#536, r13
.Ltmp408:
	.loc	4 75 54                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:75:54
	add	r12, r13
	mov	r1, r14
	add	#616, r14
	.loc	4 75 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:75:52
	add	r12, r14
	mov	2(r13), 2(r14)
	mov	0(r13), 0(r14)
.Ltmp409:
	.loc	4 75 5                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:75:5
	add	#4, r12
.Ltmp410:
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	jmp	.LBB0_113
.Ltmp411:
.LBB0_115:
	.loc	4 77 16 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:77:16
	mov	686(r1), r12
.Ltmp412:
	.loc	4 77 43 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:77:43
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	.loc	4 77 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:77:14
	mov	r12, 614(r1)
	mov	r12, 612(r1)
	clr	r12
.Ltmp413:
.LBB0_116:                              ; =>This Inner Loop Header: Depth=1
	.loc	4 78 5 is_stmt 1                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:5
	cmp	#72, r12
	jeq	.LBB0_118
.Ltmp414:
; %bb.117:                              ;   in Loop: Header=BB0_116 Depth=1
	.loc	4 78 79 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:79
	mov	612(r1), r13
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	and	p521_const_modinfo_scalar(r12), r13
	mov	r1, r14
	add	#616, r14
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	add	r12, r14
	mov	0(r14), r15
	add	r15, r13
	cmp	r15, r13
	mov	r13, 0(r14)
	mov	#1, r13
	bic	r2, r13
	.loc	4 78 79                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:79
	mov	614(r1), r15
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	and	p521_const_modinfo_scalar+2(r12), r15
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	add	2(r14), r15
	add	r13, r15
	mov	r15, 2(r14)
.Ltmp415:
	.loc	4 78 5                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:5
	add	#4, r12
.Ltmp416:
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	jmp	.LBB0_116
.Ltmp417:
.LBB0_118:
	.loc	4 80 25 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:80:25
	swpb	r11
.Ltmp418:
	sxt	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	.loc	4 80 18 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:80:18
	mov	r11, 610(r1)
	mov	r11, 608(r1)
	clr	r12
.Ltmp419:
	.loc	4 82 19 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:82:19
	mov	610(r1), r13
.Ltmp420:
	mov	608(r1), r14
.Ltmp421:
.LBB0_119:                              ; =>This Inner Loop Header: Depth=1
	.loc	4 83 5                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:5
	cmp	#72, r12
	jeq	.LBB0_121
.Ltmp422:
; %bb.120:                              ;   in Loop: Header=BB0_119 Depth=1
	.loc	4 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r1, r15
	add	#616, r15
.Ltmp423:
	.loc	4 83 55                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:55
	add	r12, r15
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r14, r11
	xor	0(r15), r11
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r14, r11
	mov	r2, r10
	sub	r14, r11
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r11, 0(r15)
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r13, r11
	xor	2(r15), r11
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r13, r11
	mov	#1, r9
	bic	r10, r9
	sub	r9, r11
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r11, 2(r15)
.Ltmp424:
	.loc	4 83 5                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:5
	add	#4, r12
.Ltmp425:
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	jmp	.LBB0_119
.Ltmp426:
.LBB0_121:
	clr	r12
.Ltmp427:
.LBB0_122:                              ; =>This Inner Loop Header: Depth=1
	.loc	4 85 5 is_stmt 1                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:85:5
	cmp	#68, r12
	jeq	.LBB0_124
.Ltmp428:
; %bb.123:                              ;   in Loop: Header=BB0_122 Depth=1
	.loc	4 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r1, r13
	add	#616, r13
.Ltmp429:
	.loc	4 86 21 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:21
	add	r12, r13
	mov	2(r13), r14
	.loc	4 87 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	mov	r14, r15
	and	#16383, r15
	mov	r15, 2(r13)
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	.loc	4 86 18 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	4(r13), r15
	mov	r15, r11
	add	r14, r11
	cmp	r15, r11
	mov	r11, 4(r13)
	mov	#1, r15
	bic	r2, r15
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r14
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	6(r13), r14
	add	r15, r14
	mov	r14, 6(r13)
.Ltmp430:
	.loc	4 85 5 is_stmt 1                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:85:5
	add	#4, r12
.Ltmp431:
	.loc	4 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	jmp	.LBB0_122
.Ltmp432:
.LBB0_124:
	.loc	4 90 16 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:90:16
	mov	686(r1), r12
.Ltmp433:
	.loc	4 90 43 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:90:43
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	.loc	4 90 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:90:14
	mov	r12, 614(r1)
	mov	r12, 612(r1)
	clr	r12
.Ltmp434:
.LBB0_125:                              ; =>This Inner Loop Header: Depth=1
	.loc	4 91 5 is_stmt 1                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:5
	cmp	#72, r12
	jeq	.LBB0_127
.Ltmp435:
; %bb.126:                              ;   in Loop: Header=BB0_125 Depth=1
	.loc	4 91 79 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:79
	mov	612(r1), r13
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	p521_const_modinfo_scalar(r12), r13
	mov	r1, r14
	add	#616, r14
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r12, r14
	mov	0(r14), r15
	add	r15, r13
	cmp	r15, r13
	mov	r13, 0(r14)
	mov	#1, r13
	bic	r2, r13
	.loc	4 91 79                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:79
	mov	614(r1), r15
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	p521_const_modinfo_scalar+2(r12), r15
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	2(r14), r15
	add	r13, r15
	mov	r15, 2(r14)
.Ltmp436:
	.loc	4 91 5                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:5
	add	#4, r12
.Ltmp437:
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	jmp	.LBB0_125
.Ltmp438:
.LBB0_127:
	clr	r12
.Ltmp439:
.LBB0_128:                              ; =>This Inner Loop Header: Depth=1
	.loc	4 93 5 is_stmt 1                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:93:5
	cmp	#68, r12
	jeq	.LBB0_130
.Ltmp440:
; %bb.129:                              ;   in Loop: Header=BB0_128 Depth=1
	.loc	4 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r1, r13
	add	#616, r13
.Ltmp441:
	.loc	4 94 21 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:21
	add	r12, r13
	mov	2(r13), r14
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r14, r15
	and	#16383, r15
	mov	r15, 2(r13)
	.loc	4 94 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:26
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	.loc	4 94 18 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	mov	4(r13), r15
	mov	r15, r11
	add	r14, r11
	cmp	r15, r11
	mov	r11, 4(r13)
	mov	#1, r15
	bic	r2, r15
	.loc	4 94 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:26
	rra	r14
	.loc	4 94 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	6(r13), r14
	add	r15, r14
	mov	r14, 6(r13)
.Ltmp442:
	.loc	4 93 5 is_stmt 1                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:93:5
	add	#4, r12
.Ltmp443:
	.loc	4 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	jmp	.LBB0_128
.Ltmp444:
.LBB0_130:
	clr	r12
.Ltmp445:
.LBB0_131:                              ; =>This Inner Loop Header: Depth=1
	.loc	4 98 5 is_stmt 1                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:98:5
	cmp	#72, r12
	jeq	.LBB0_133
.Ltmp446:
; %bb.132:                              ;   in Loop: Header=BB0_131 Depth=1
	.loc	4 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r1, r13
	add	#616, r13
.Ltmp447:
	.loc	4 99 19 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:99:19
	add	r12, r13
	mov	r1, r14
	add	#536, r14
	.loc	4 99 17 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:99:17
	add	r12, r14
	mov	2(r13), 2(r14)
	mov	0(r13), 0(r14)
.Ltmp448:
	.loc	4 98 5 is_stmt 1                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:98:5
	add	#4, r12
.Ltmp449:
	.loc	4 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	jmp	.LBB0_131
.Ltmp450:
.LBB0_133:
	mov	r1, r10
	add	#616, r10
	clr	r9
.Ltmp451:
	.file	5 "/home/marian/.hermes/cache/scratch" "w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h" md5 0x758585dcf058aa8ac281948328308fb6
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
.Ltmp452:
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp453:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
	mov	r1, r12
	add	#232, r12
	mov	r1, r10
	add	#536, r10
.Ltmp454:
	.loc	4 431 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:431:10
	mov	r10, r13
	mov	#72, r14
	call	#memcpy
.Ltmp455:
	.loc	5 254 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp456:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp457:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#464, r10
.Ltmp458:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp459:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp460:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#392, r10
.Ltmp461:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp462:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp463:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#320, r10
.Ltmp464:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp465:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp466:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#304, r10
.Ltmp467:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#16, r14
	call	#memset
.Ltmp468:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
	clr	r12
	mov	r12, 92(r1)                     ; 2-byte Folded Spill
	clr	r13
	clr	r7
	clr	r6
	clr	r5
.Ltmp469:
.LBB0_134:                              ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_136 Depth 2
                                        ;       Child Loop BB0_137 Depth 3
                                        ;         Child Loop BB0_141 Depth 4
                                        ;         Child Loop BB0_143 Depth 4
                                        ;         Child Loop BB0_145 Depth 4
                                        ;         Child Loop BB0_147 Depth 4
                                        ;         Child Loop BB0_149 Depth 4
                                        ;         Child Loop BB0_151 Depth 4
                                        ;         Child Loop BB0_153 Depth 4
                                        ;       Child Loop BB0_156 Depth 3
                                        ;       Child Loop BB0_158 Depth 3
                                        ;       Child Loop BB0_160 Depth 3
                                        ;       Child Loop BB0_162 Depth 3
                                        ;       Child Loop BB0_164 Depth 3
                                        ;       Child Loop BB0_166 Depth 3
                                        ;       Child Loop BB0_168 Depth 3
                                        ;       Child Loop BB0_170 Depth 3
                                        ;       Child Loop BB0_172 Depth 3
                                        ;       Child Loop BB0_174 Depth 3
                                        ;       Child Loop BB0_176 Depth 3
                                        ;       Child Loop BB0_178 Depth 3
                                        ;       Child Loop BB0_180 Depth 3
                                        ;       Child Loop BB0_182 Depth 3
                                        ;     Child Loop BB0_187 Depth 2
                                        ;     Child Loop BB0_189 Depth 2
                                        ;     Child Loop BB0_191 Depth 2
                                        ;     Child Loop BB0_193 Depth 2
                                        ;     Child Loop BB0_195 Depth 2
                                        ;     Child Loop BB0_197 Depth 2
                                        ;     Child Loop BB0_199 Depth 2
	.loc	3 440 5                         ; ./scalar_impl.h:440:5
	cmp	#18, r12
	jne	.LBB0_135
	br	#.LBB0_214
.Ltmp470:
.LBB0_135:                              ;   in Loop: Header=BB0_134 Depth=1
	.loc	3 0 5 is_stmt 0                 ; ./scalar_impl.h:0:5
	mov	r12, 82(r1)                     ; 2-byte Folded Spill
.Ltmp471:
	.loc	3 441 42 is_stmt 1              ; ./scalar_impl.h:441:42
	add	r12, r12
	add	r12, r12
	mov	r1, r14
	add	#232, r14
	add	r12, r14
	clr	r10
.Ltmp472:
	mov	2(r14), r12
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
	mov	0(r14), r11
.Ltmp473:
	.loc	3 0 42 is_stmt 0                ; ./scalar_impl.h:0:42
	mov	r9, r14
	clr	r9
.Ltmp474:
	mov	#30, r8
	mov	r13, 96(r1)                     ; 2-byte Folded Spill
.Ltmp475:
	mov	r7, 100(r1)                     ; 2-byte Folded Spill
.Ltmp476:
	mov	r6, 98(r1)                      ; 2-byte Folded Spill
.Ltmp477:
	mov	r5, 94(r1)                      ; 2-byte Folded Spill
.Ltmp478:
.LBB0_136:                              ;   Parent Loop BB0_134 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB0_137 Depth 3
                                        ;         Child Loop BB0_141 Depth 4
                                        ;         Child Loop BB0_143 Depth 4
                                        ;         Child Loop BB0_145 Depth 4
                                        ;         Child Loop BB0_147 Depth 4
                                        ;         Child Loop BB0_149 Depth 4
                                        ;         Child Loop BB0_151 Depth 4
                                        ;         Child Loop BB0_153 Depth 4
                                        ;       Child Loop BB0_156 Depth 3
                                        ;       Child Loop BB0_158 Depth 3
                                        ;       Child Loop BB0_160 Depth 3
                                        ;       Child Loop BB0_162 Depth 3
                                        ;       Child Loop BB0_164 Depth 3
                                        ;       Child Loop BB0_166 Depth 3
                                        ;       Child Loop BB0_168 Depth 3
                                        ;       Child Loop BB0_170 Depth 3
                                        ;       Child Loop BB0_172 Depth 3
                                        ;       Child Loop BB0_174 Depth 3
                                        ;       Child Loop BB0_176 Depth 3
                                        ;       Child Loop BB0_178 Depth 3
                                        ;       Child Loop BB0_180 Depth 3
                                        ;       Child Loop BB0_182 Depth 3
	mov	r9, 88(r1)                      ; 2-byte Folded Spill
	mov	r11, 90(r1)                     ; 2-byte Folded Spill
.Ltmp479:
.LBB0_137:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ; =>    This Loop Header: Depth=3
                                        ;         Child Loop BB0_141 Depth 4
                                        ;         Child Loop BB0_143 Depth 4
                                        ;         Child Loop BB0_145 Depth 4
                                        ;         Child Loop BB0_147 Depth 4
                                        ;         Child Loop BB0_149 Depth 4
                                        ;         Child Loop BB0_151 Depth 4
                                        ;         Child Loop BB0_153 Depth 4
	.loc	3 443 9 is_stmt 1               ; ./scalar_impl.h:443:9
	cmp	#1, r8
	mov	r9, r5
	swpb	r5
	mov	r10, r7
	swpb	r7
	mov	102(r1), r4                     ; 2-byte Folded Reload
	swpb	r4
	mov	r11, r6
	swpb	r6
	jge	.LBB0_138
	br	#.LBB0_184
.Ltmp480:
.LBB0_138:                              ;   in Loop: Header=BB0_137 Depth=3
	mov	92(r1), r12                     ; 2-byte Folded Reload
	cmp	#8, r12
	jl	.LBB0_139
	br	#.LBB0_184
.Ltmp481:
.LBB0_139:                              ;   in Loop: Header=BB0_137 Depth=3
	.loc	3 444 27                        ; ./scalar_impl.h:444:27
	mov	#64, r13
	sub	r14, r13
.Ltmp482:
	.loc	3 445 17                        ; ./scalar_impl.h:445:17
	cmp	r13, r8
	jge	.LBB0_155
.Ltmp483:
; %bb.140:                              ;   in Loop: Header=BB0_137 Depth=3
	.loc	3 0 17 is_stmt 0                ; ./scalar_impl.h:0:17
	mov	r14, r15
	mov	r8, r14
.Ltmp484:
	.loc	3 453 26 is_stmt 1              ; ./scalar_impl.h:453:26
	clrc
	mov.b	r15, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r8
	sub.b	r12, r8
	mov.b	r11, 112(r1)
.Ltmp485:
	mov	102(r1), r12                    ; 2-byte Folded Reload
	mov.b	r12, 114(r1)
.Ltmp486:
	mov.b	r6, 113(r1)
	mov	r10, r11
	mov.b	r10, 116(r1)
.Ltmp487:
	mov.b	r4, 115(r1)
.Ltmp488:
	mov.b	r9, 118(r1)
	mov.b	r7, 117(r1)
	mov.b	r5, 119(r1)
.Ltmp489:
	.loc	3 0 26 is_stmt 0                ; ./scalar_impl.h:0:26
	mov	r1, r12
	add	#104, r12
	.loc	3 453 26                        ; ./scalar_impl.h:453:26
	add	#8, r12
	sxt	r8
	add	r12, r8
	clr.b	111(r1)
	clr.b	110(r1)
	clr.b	109(r1)
	clr.b	108(r1)
	clr.b	107(r1)
	clr.b	106(r1)
	clr.b	105(r1)
	clr.b	104(r1)
	mov.b	7(r8), r12
	swpb	r12
	mov.b	6(r8), r13
.Ltmp490:
	bis	r12, r13
	mov	r15, r9
	mov.b	r15, r7
	and.b	#7, r7
	cmp.b	#0, r7
	mov.b	r7, r12
	jeq	.LBB0_142
.Ltmp491:
.LBB0_141:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ;       Parent Loop BB0_137 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	add	r13, r13
	sub.b	#1, r12
	jne	.LBB0_141
.Ltmp492:
.LBB0_142:                              ;   in Loop: Header=BB0_137 Depth=3
	mov.b	1(r8), r15
	mov.b	0(r8), r6
	mov.b	5(r8), r12
	swpb	r12
	mov.b	4(r8), r5
	bis	r12, r5
	mov.b	r7, r10
	xor.b	#15, r10
	clrc
	mov	r5, r4
	rrc	r4
	cmp.b	#0, r10
	mov.b	r10, r12
	jeq	.LBB0_144
.Ltmp493:
.LBB0_143:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ;       Parent Loop BB0_137 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	clrc
	rrc	r4
	sub.b	#1, r12
	jne	.LBB0_143
.Ltmp494:
.LBB0_144:                              ;   in Loop: Header=BB0_137 Depth=3
	swpb	r15
	bis	r6, r15
	clrc
	mov	r15, r6
	rrc	r6
	cmp.b	#0, r10
	jeq	.LBB0_146
.Ltmp495:
.LBB0_145:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ;       Parent Loop BB0_137 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	clrc
	rrc	r6
	sub.b	#1, r10
	jne	.LBB0_145
.Ltmp496:
.LBB0_146:                              ;   in Loop: Header=BB0_137 Depth=3
	mov.b	2(r8), r12
	mov.b	3(r8), r8
	swpb	r8
	bis	r12, r8
.Ltmp497:
	cmp.b	#0, r7
	mov	r8, r10
	mov.b	r7, r12
	jeq	.LBB0_148
.Ltmp498:
.LBB0_147:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ;       Parent Loop BB0_137 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	add	r10, r10
	sub.b	#1, r12
	jne	.LBB0_147
.Ltmp499:
.LBB0_148:                              ;   in Loop: Header=BB0_137 Depth=3
	mov.b	#15, r12
	bic.b	r7, r12
	clrc
	rrc	r8
	cmp.b	#0, r12
	jeq	.LBB0_150
.Ltmp500:
.LBB0_149:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ;       Parent Loop BB0_137 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	clrc
	rrc	r8
	sub.b	#1, r12
	jne	.LBB0_149
.Ltmp501:
.LBB0_150:                              ;   in Loop: Header=BB0_137 Depth=3
	cmp.b	#0, r7
	mov.b	r7, r12
	jeq	.LBB0_152
.Ltmp502:
.LBB0_151:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ;       Parent Loop BB0_137 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	add	r5, r5
	sub.b	#1, r12
	jne	.LBB0_151
.Ltmp503:
.LBB0_152:                              ;   in Loop: Header=BB0_137 Depth=3
	cmp.b	#0, r7
	jeq	.LBB0_154
.Ltmp504:
.LBB0_153:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ;       Parent Loop BB0_137 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	add	r15, r15
	sub.b	#1, r7
	jne	.LBB0_153
.Ltmp505:
.LBB0_154:                              ;   in Loop: Header=BB0_137 Depth=3
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	add	r14, r9
.Ltmp506:
	mov	r9, r14
.Ltmp507:
	.loc	3 453 0                         ; ./scalar_impl.h:453:0
	bis	r4, r13
	mov	94(r1), r12                     ; 2-byte Folded Reload
	bis	r13, r12
.Ltmp508:
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
.Ltmp509:
	bis	r6, r10
	bis	r8, r5
	.loc	3 453 21                        ; ./scalar_impl.h:453:21
	mov	98(r1), r12                     ; 2-byte Folded Reload
	bis	r5, r12
.Ltmp510:
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
.Ltmp511:
	mov	100(r1), r12                    ; 2-byte Folded Reload
	bis	r10, r12
.Ltmp512:
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
.Ltmp513:
	mov	96(r1), r12                     ; 2-byte Folded Reload
	bis	r15, r12
.Ltmp514:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	r12, 96(r1)                     ; 2-byte Folded Spill
.Ltmp515:
	clr	r8
.Ltmp516:
	mov	r11, r10
	mov	90(r1), r11                     ; 2-byte Folded Reload
	mov	88(r1), r9                      ; 2-byte Folded Reload
	jmp	.LBB0_137
.Ltmp517:
.LBB0_155:                              ;   in Loop: Header=BB0_136 Depth=2
	.loc	3 446 54 is_stmt 1              ; ./scalar_impl.h:446:54
	clrc
	mov.b	r14, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r15
	sub.b	r12, r15
	mov	r1, r12
	add	#136, r12
	add	#8, r12
	sxt	r15
	add	r12, r15
	mov.b	r11, 144(r1)
.Ltmp518:
	mov	102(r1), r12                    ; 2-byte Folded Reload
	mov.b	r12, 146(r1)
.Ltmp519:
	mov.b	r6, 145(r1)
	mov.b	r10, 148(r1)
	mov.b	r4, 147(r1)
	mov.b	r9, 150(r1)
	mov.b	r7, 149(r1)
	mov.b	r5, 151(r1)
	clr.b	143(r1)
	clr.b	142(r1)
	clr.b	141(r1)
	clr.b	140(r1)
	clr.b	139(r1)
	clr.b	138(r1)
	clr.b	137(r1)
	clr.b	136(r1)
	mov.b	3(r15), r12
	swpb	r12
	mov	r15, 84(r1)                     ; 2-byte Folded Spill
	mov.b	2(r15), r9
	bis	r12, r9
	and.b	#7, r14
.Ltmp520:
	mov.b	#15, r15
	bic.b	r14, r15
	clrc
	mov	r9, 86(r1)                      ; 2-byte Folded Spill
	rrc	r9
	cmp.b	#0, r15
	jeq	.LBB0_157
.Ltmp521:
.LBB0_156:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r9
	sub.b	#1, r15
	jne	.LBB0_156
.Ltmp522:
.LBB0_157:                              ;   in Loop: Header=BB0_136 Depth=2
	.loc	3 0 54 is_stmt 0                ; ./scalar_impl.h:0:54
	mov	r9, 76(r1)                      ; 2-byte Folded Spill
	mov	84(r1), r11                     ; 2-byte Folded Reload
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	mov.b	1(r11), r9
	mov.b	0(r11), r15
	mov.b	5(r11), r12
	swpb	r12
	mov.b	4(r11), r11
	bis	r12, r11
	cmp.b	#0, r14
	mov	r11, 72(r1)                     ; 2-byte Folded Spill
	mov.b	r14, r12
	jeq	.LBB0_159
.Ltmp523:
.LBB0_158:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r11, r11
	sub.b	#1, r12
	jne	.LBB0_158
.Ltmp524:
.LBB0_159:                              ;   in Loop: Header=BB0_136 Depth=2
	.loc	3 0 54                          ; ./scalar_impl.h:0:54
	mov	r8, 80(r1)                      ; 2-byte Folded Spill
	mov	r10, 78(r1)                     ; 2-byte Folded Spill
.Ltmp525:
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	cmp.b	#0, r14
	mov.b	r14, r12
	jeq	.LBB0_161
.Ltmp526:
.LBB0_160:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	mov	86(r1), r10                     ; 2-byte Folded Reload
	add	r10, r10
	mov	r10, 86(r1)                     ; 2-byte Folded Spill
	sub.b	#1, r12
	jne	.LBB0_160
.Ltmp527:
.LBB0_161:                              ;   in Loop: Header=BB0_136 Depth=2
	.loc	3 0 54                          ; ./scalar_impl.h:0:54
	mov	r11, 70(r1)                     ; 2-byte Folded Spill
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	swpb	r9
	bis	r15, r9
	mov.b	r14, r10
	xor.b	#15, r10
	clrc
	mov	r9, r8
	rrc	r8
	cmp.b	#0, r10
	mov.b	r10, r12
	jeq	.LBB0_163
.Ltmp528:
.LBB0_162:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r8
	sub.b	#1, r12
	jne	.LBB0_162
.Ltmp529:
.LBB0_163:                              ;   in Loop: Header=BB0_136 Depth=2
	.loc	3 0 54                          ; ./scalar_impl.h:0:54
	mov	r9, 74(r1)                      ; 2-byte Folded Spill
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	clrc
	mov	72(r1), r11                     ; 2-byte Folded Reload
	rrc	r11
	cmp.b	#0, r10
	jeq	.LBB0_165
.Ltmp530:
.LBB0_164:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r11
	sub.b	#1, r10
	jne	.LBB0_164
.Ltmp531:
.LBB0_165:                              ;   in Loop: Header=BB0_136 Depth=2
	.loc	3 0 54                          ; ./scalar_impl.h:0:54
	mov	84(r1), r9                      ; 2-byte Folded Reload
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	mov.b	6(r9), r12
	mov.b	7(r9), r15
	swpb	r15
	bis	r12, r15
.Ltmp532:
	cmp.b	#0, r14
	mov.b	r14, r12
	jeq	.LBB0_167
.Ltmp533:
.LBB0_166:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r15, r15
	sub.b	#1, r12
	jne	.LBB0_166
.Ltmp534:
.LBB0_167:                              ;   in Loop: Header=BB0_136 Depth=2
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	mov	92(r1), r10                     ; 2-byte Folded Reload
	add	r10, r10
	add	r10, r10
	add	r10, r10
	mov	0(r1), r12                      ; 2-byte Folded Reload
	add	r12, r10
	.loc	3 446 0                         ; ./scalar_impl.h:446:0
	mov	76(r1), r12                     ; 2-byte Folded Reload
	mov	70(r1), r9                      ; 2-byte Folded Reload
	bis	r12, r9
	mov	86(r1), r12                     ; 2-byte Folded Reload
	bis	r8, r12
	mov	100(r1), r8                     ; 2-byte Folded Reload
	bis	r12, r8
.Ltmp535:
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	mov	r8, 100(r1)                     ; 2-byte Folded Spill
.Ltmp536:
	mov	98(r1), r12                     ; 2-byte Folded Reload
	.loc	3 446 0                         ; ./scalar_impl.h:446:0
	bis	r9, r12
.Ltmp537:
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	bis	r11, r15
	mov	94(r1), r8                      ; 2-byte Folded Reload
	.loc	3 446 21                        ; ./scalar_impl.h:446:21
	bis	r15, r8
.Ltmp538:
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	cmp.b	#0, r14
	mov	74(r1), r11                     ; 2-byte Folded Reload
	jeq	.LBB0_169
.Ltmp539:
.LBB0_168:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r11, r11
	sub.b	#1, r14
	jne	.LBB0_168
.Ltmp540:
.LBB0_169:                              ;   in Loop: Header=BB0_136 Depth=2
	.loc	3 0 54                          ; ./scalar_impl.h:0:54
	mov	96(r1), r14                     ; 2-byte Folded Reload
	.loc	3 446 21                        ; ./scalar_impl.h:446:21
	bis	r11, r14
.Ltmp541:
	.loc	3 447 27 is_stmt 1              ; ./scalar_impl.h:447:27
	mov	r14, 0(r10)
	mov	r8, 6(r10)
	mov	r12, 4(r10)
	mov	100(r1), r12                    ; 2-byte Folded Reload
.Ltmp542:
	mov	r12, 2(r10)
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	mov	90(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 120(r1)
	mov	102(r1), r12                    ; 2-byte Folded Reload
	mov.b	r12, 122(r1)
	mov.b	r6, 121(r1)
	mov	78(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 124(r1)
	mov.b	r4, 123(r1)
	mov	88(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 126(r1)
	mov.b	r7, 125(r1)
	mov.b	r5, 127(r1)
	clrc
	mov.b	r13, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	mov	r1, r15
	add	#120, r15
	add	r12, r15
.Ltmp543:
	clr.b	135(r1)
	clr.b	134(r1)
	clr.b	133(r1)
	clr.b	132(r1)
	clr.b	131(r1)
	clr.b	130(r1)
	clr.b	129(r1)
	clr.b	128(r1)
	mov.b	5(r15), r12
	swpb	r12
	mov.b	4(r15), r14
.Ltmp544:
	bis	r12, r14
	mov.b	1(r15), r9
	mov.b	0(r15), r6
	mov.b	r13, r8
.Ltmp545:
	and.b	#7, r8
	mov.b	#15, r12
	bic.b	r8, r12
	mov	r14, r11
	add	r14, r14
	cmp.b	#0, r12
	jeq	.LBB0_171
.Ltmp546:
.LBB0_170:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r14, r14
	sub.b	#1, r12
	jne	.LBB0_170
.Ltmp547:
.LBB0_171:                              ;   in Loop: Header=BB0_136 Depth=2
	mov.b	7(r15), r4
	mov.b	6(r15), r5
	mov.b	2(r15), r12
	mov.b	3(r15), r7
	swpb	r7
	bis	r12, r7
	mov.b	r8, r10
	xor.b	#15, r10
	mov	r7, 102(r1)                     ; 2-byte Folded Spill
	add	r7, r7
	cmp.b	#0, r10
	mov.b	r10, r12
	jeq	.LBB0_173
.Ltmp548:
.LBB0_172:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r7, r7
	sub.b	#1, r12
	jne	.LBB0_172
.Ltmp549:
.LBB0_173:                              ;   in Loop: Header=BB0_136 Depth=2
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	mov	r4, r15
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	swpb	r15
	bis	r5, r15
	mov	r15, r5
	add	r15, r15
	cmp.b	#0, r10
	jeq	.LBB0_175
.Ltmp550:
.LBB0_174:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r15, r15
	sub.b	#1, r10
	jne	.LBB0_174
.Ltmp551:
.LBB0_175:                              ;   in Loop: Header=BB0_136 Depth=2
	cmp.b	#0, r8
	mov.b	r8, r12
	mov	r11, r10
	jeq	.LBB0_177
.Ltmp552:
.LBB0_176:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r10
	sub.b	#1, r12
	jne	.LBB0_176
.Ltmp553:
.LBB0_177:                              ;   in Loop: Header=BB0_136 Depth=2
	cmp.b	#0, r8
	mov.b	r8, r12
	mov	r9, r11
	jeq	.LBB0_179
.Ltmp554:
.LBB0_178:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	mov	102(r1), r9                     ; 2-byte Folded Reload
	rrc	r9
	mov	r9, 102(r1)                     ; 2-byte Folded Spill
	sub.b	#1, r12
	jne	.LBB0_178
.Ltmp555:
.LBB0_179:                              ;   in Loop: Header=BB0_136 Depth=2
	swpb	r11
	bis	r6, r11
.Ltmp556:
	cmp.b	#0, r8
	mov.b	r8, r12
	mov	r5, r9
	jeq	.LBB0_181
.Ltmp557:
.LBB0_180:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r11
	sub.b	#1, r12
	jne	.LBB0_180
.Ltmp558:
.LBB0_181:                              ;   in Loop: Header=BB0_136 Depth=2
	cmp.b	#0, r8
	jeq	.LBB0_183
.Ltmp559:
.LBB0_182:                              ;   Parent Loop BB0_134 Depth=1
                                        ;     Parent Loop BB0_136 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r9
	sub.b	#1, r8
	jne	.LBB0_182
.Ltmp560:
.LBB0_183:                              ;   in Loop: Header=BB0_136 Depth=2
	.loc	3 0 19                          ; ./scalar_impl.h:0:19
	mov	80(r1), r8                      ; 2-byte Folded Reload
	sub	r13, r8
.Ltmp561:
	bis	r15, r10
.Ltmp562:
	mov	102(r1), r12                    ; 2-byte Folded Reload
	bis	r14, r12
.Ltmp563:
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
.Ltmp564:
	bis	r7, r11
.Ltmp565:
	clr	r14
.Ltmp566:
	.loc	3 447 23 is_stmt 1              ; ./scalar_impl.h:447:23
	mov	92(r1), r12                     ; 2-byte Folded Reload
	inc	r12
.Ltmp567:
	.loc	3 0 23 is_stmt 0                ; ./scalar_impl.h:0:23
	mov	r12, 92(r1)                     ; 2-byte Folded Spill
.Ltmp568:
	clr	r12
	mov	r12, 96(r1)                     ; 2-byte Folded Spill
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
	.loc	3 452 13 is_stmt 1              ; ./scalar_impl.h:452:13
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
	br	#.LBB0_136
.Ltmp569:
.LBB0_184:                              ;   in Loop: Header=BB0_134 Depth=1
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	clrc
	mov.b	r14, r13
	rrc.b	r13
	.loc	3 458 15 is_stmt 0              ; ./scalar_impl.h:458:15
	mov	92(r1), r12                     ; 2-byte Folded Reload
	cmp	#8, r12
	mov	r2, 88(r1)                      ; 2-byte Folded Spill
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	mov.b	r11, 160(r1)
.Ltmp570:
	mov	102(r1), r12                    ; 2-byte Folded Reload
	mov.b	r12, 162(r1)
.Ltmp571:
	mov.b	r6, 161(r1)
	mov.b	r10, 164(r1)
.Ltmp572:
	mov.b	r4, 163(r1)
.Ltmp573:
	mov.b	r9, 166(r1)
	mov.b	r7, 165(r1)
	mov.b	r5, 167(r1)
	mov	#1, r12
	mov	r8, r9
.Ltmp574:
	.loc	3 443 21 is_stmt 1              ; ./scalar_impl.h:443:21
	cmp	#1, r8
	jge	.LBB0_186
.Ltmp575:
; %bb.185:                              ;   in Loop: Header=BB0_134 Depth=1
	.loc	3 0 21 is_stmt 0                ; ./scalar_impl.h:0:21
	clr	r12
.Ltmp576:
.LBB0_186:                              ;   in Loop: Header=BB0_134 Depth=1
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
.Ltmp577:
	.loc	3 458 0 is_stmt 1               ; ./scalar_impl.h:458:0
	rra.b	r13
	rra.b	r13
	and.b	#7, r13
	clr.b	r10
	sub.b	r13, r10
	mov	r1, r12
	add	#152, r12
	.loc	3 458 20 is_stmt 0              ; ./scalar_impl.h:458:20
	add	#8, r12
	sxt	r10
	add	r12, r10
	clr.b	159(r1)
	clr.b	158(r1)
	clr.b	157(r1)
	clr.b	156(r1)
	clr.b	155(r1)
	clr.b	154(r1)
	clr.b	153(r1)
	clr.b	152(r1)
	mov.b	3(r10), r12
	swpb	r12
	mov.b	2(r10), r7
	bis	r12, r7
	mov.b	1(r10), r13
	mov.b	0(r10), r8
	mov.b	r14, r12
	and.b	#7, r12
	mov.b	#15, r6
	bic.b	r12, r6
	clrc
	mov	r7, r15
	rrc	r15
	cmp.b	#0, r6
	jeq	.LBB0_188
.Ltmp578:
.LBB0_187:                              ;   Parent Loop BB0_134 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r15
	sub.b	#1, r6
	jne	.LBB0_187
.Ltmp579:
.LBB0_188:                              ;   in Loop: Header=BB0_134 Depth=1
	mov.b	5(r10), r6
	mov.b	4(r10), r4
	mov.b	6(r10), r11
	mov.b	7(r10), r5
	swpb	r5
	bis	r11, r5
	cmp.b	#0, r12
	mov.b	r12, r11
	jeq	.LBB0_190
.Ltmp580:
.LBB0_189:                              ;   Parent Loop BB0_134 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r5, r5
	sub.b	#1, r11
	jne	.LBB0_189
.Ltmp581:
.LBB0_190:                              ;   in Loop: Header=BB0_134 Depth=1
	swpb	r6
	bis	r4, r6
	mov.b	r12, r11
	xor.b	#15, r11
	clrc
	mov	r6, r10
	rrc	r10
	cmp.b	#0, r11
	mov.b	r11, r4
	jeq	.LBB0_192
.Ltmp582:
.LBB0_191:                              ;   Parent Loop BB0_134 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r10
	sub.b	#1, r4
	jne	.LBB0_191
.Ltmp583:
.LBB0_192:                              ;   in Loop: Header=BB0_134 Depth=1
	cmp.b	#0, r12
	mov.b	r12, r4
	jeq	.LBB0_194
.Ltmp584:
.LBB0_193:                              ;   Parent Loop BB0_134 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r6, r6
	sub.b	#1, r4
	jne	.LBB0_193
.Ltmp585:
.LBB0_194:                              ;   in Loop: Header=BB0_134 Depth=1
	swpb	r13
	bis	r8, r13
	clrc
	mov	r13, r8
	rrc	r8
	cmp.b	#0, r11
	jeq	.LBB0_196
.Ltmp586:
.LBB0_195:                              ;   Parent Loop BB0_134 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r8
	sub.b	#1, r11
	jne	.LBB0_195
.Ltmp587:
.LBB0_196:                              ;   in Loop: Header=BB0_134 Depth=1
	cmp.b	#0, r12
	mov.b	r12, r11
	mov	88(r1), r4                      ; 2-byte Folded Reload
	jeq	.LBB0_198
.Ltmp588:
.LBB0_197:                              ;   Parent Loop BB0_134 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r7, r7
	sub.b	#1, r11
	jne	.LBB0_197
.Ltmp589:
.LBB0_198:                              ;   in Loop: Header=BB0_134 Depth=1
	cmp.b	#0, r12
	jeq	.LBB0_200
.Ltmp590:
.LBB0_199:                              ;   Parent Loop BB0_134 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r13, r13
	sub.b	#1, r12
	jne	.LBB0_199
.Ltmp591:
.LBB0_200:                              ;   in Loop: Header=BB0_134 Depth=1
	.loc	3 458 0                         ; ./scalar_impl.h:458:0
	rra	r4
	mov	102(r1), r12                    ; 2-byte Folded Reload
	and	r12, r4
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	and	#1, r4
	tst	r4
	jne	.LBB0_202
.Ltmp592:
; %bb.201:                              ;   in Loop: Header=BB0_134 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r9
.Ltmp593:
.LBB0_202:                              ;   in Loop: Header=BB0_134 Depth=1
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r4
	mov	82(r1), r12                     ; 2-byte Folded Reload
	jne	.LBB0_204
.Ltmp594:
; %bb.203:                              ;   in Loop: Header=BB0_134 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r7
	jmp	.LBB0_205
.Ltmp595:
.LBB0_204:                              ;   in Loop: Header=BB0_134 Depth=1
	bis	r8, r7
.Ltmp596:
.LBB0_205:                              ;   in Loop: Header=BB0_134 Depth=1
	mov	94(r1), r11                     ; 2-byte Folded Reload
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r4
	jne	.LBB0_207
.Ltmp597:
; %bb.206:                              ;   in Loop: Header=BB0_134 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r6
	jmp	.LBB0_208
.Ltmp598:
.LBB0_207:                              ;   in Loop: Header=BB0_134 Depth=1
	bis	r15, r6
.Ltmp599:
.LBB0_208:                              ;   in Loop: Header=BB0_134 Depth=1
	mov	100(r1), r15                    ; 2-byte Folded Reload
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r4
	jne	.LBB0_210
.Ltmp600:
; %bb.209:                              ;   in Loop: Header=BB0_134 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r5
	jmp	.LBB0_211
.Ltmp601:
.LBB0_210:                              ;   in Loop: Header=BB0_134 Depth=1
	bis	r10, r5
.Ltmp602:
.LBB0_211:                              ;   in Loop: Header=BB0_134 Depth=1
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r4
	jne	.LBB0_213
.Ltmp603:
; %bb.212:                              ;   in Loop: Header=BB0_134 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r13
.Ltmp604:
.LBB0_213:                              ;   in Loop: Header=BB0_134 Depth=1
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	add	r14, r9
	mov	96(r1), r14                     ; 2-byte Folded Reload
.Ltmp605:
	bis	r14, r13
.Ltmp606:
	bis	r11, r5
.Ltmp607:
	mov	98(r1), r14                     ; 2-byte Folded Reload
	bis	r14, r6
.Ltmp608:
	bis	r15, r7
.Ltmp609:
	.loc	3 440 26 is_stmt 1              ; ./scalar_impl.h:440:26
	inc	r12
.Ltmp610:
	.loc	3 0 26 is_stmt 0                ; ./scalar_impl.h:0:26
	br	#.LBB0_134
.Ltmp611:
.LBB0_214:
	.loc	3 463 19 is_stmt 1              ; ./scalar_impl.h:463:19
	and	#511, r13
.Ltmp612:
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	mov	0(r1), r12                      ; 2-byte Folded Reload
.Ltmp613:
	.loc	3 463 13                        ; ./scalar_impl.h:463:13
	mov	r13, 64(r12)
	clr	70(r12)
	clr	68(r12)
	clr	66(r12)
.Ltmp614:
	.loc	3 0 13                          ; ./scalar_impl.h:0:13
	mov	r1, r10
	add	#232, r10
.Ltmp615:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp616:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp617:
	.loc	0 2 77 epilogue_begin           ; probe_inv.c:2:77
	add	#688, r1
	.cfi_def_cfa_offset 16
	pop	r10
	.cfi_def_cfa_offset 14
	pop	r9
.Ltmp618:
	.cfi_def_cfa_offset 12
	pop	r8
	.cfi_def_cfa_offset 10
	pop	r7
.Ltmp619:
	.cfi_def_cfa_offset 8
	pop	r6
.Ltmp620:
	.cfi_def_cfa_offset 6
	pop	r5
.Ltmp621:
	.cfi_def_cfa_offset 4
	pop	r4
	.cfi_def_cfa_offset 2
	.cfi_restore r4
	.cfi_restore r5
	.cfi_restore r6
	.cfi_restore r7
	.cfi_restore r8
	.cfi_restore r9
	.cfi_restore r10
	ret
.Ltmp622:
.Lfunc_end0:
	.size	w_inv, .Lfunc_end0-w_inv
	.cfi_endproc
	.file	6 "." "scalar.h" md5 0x93a053d04133359dbe489208be79ef5f
	.file	7 "/usr/lib/llvm-18/lib/clang/18/include" "__stddef_size_t.h" md5 0x2c44e821a2b1951cde2eb0fb2e656867
                                        ; -- End function
	.type	p521_const_modinfo_scalar,@object ; @p521_const_modinfo_scalar
	.section	.rodata,"a",@progbits
	.p2align	1, 0x0
