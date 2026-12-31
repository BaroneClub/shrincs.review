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
	sub	#692, r1
	.cfi_def_cfa_offset 708
	.cfi_offset r4, -4
	.cfi_offset r5, -6
	.cfi_offset r6, -8
	.cfi_offset r7, -10
	.cfi_offset r8, -12
	.cfi_offset r9, -14
	.cfi_offset r10, -16
	mov	r13, 90(r1)                     ; 2-byte Folded Spill
.Ltmp0:
	mov	r12, 0(r1)                      ; 2-byte Folded Spill
.Ltmp1:
	clr	r11
	clr	r5
	clr	r6
	clr	r12
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	clr	r15
	clr	r9
	clr	r8
.Ltmp2:
.LBB0_1:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_2 Depth 2
                                        ;       Child Loop BB0_4 Depth 3
                                        ;       Child Loop BB0_6 Depth 3
                                        ;       Child Loop BB0_8 Depth 3
                                        ;       Child Loop BB0_10 Depth 3
                                        ;       Child Loop BB0_12 Depth 3
                                        ;       Child Loop BB0_14 Depth 3
                                        ;       Child Loop BB0_16 Depth 3
                                        ;       Child Loop BB0_18 Depth 3
                                        ;       Child Loop BB0_20 Depth 3
                                        ;       Child Loop BB0_22 Depth 3
                                        ;     Child Loop BB0_25 Depth 2
                                        ;     Child Loop BB0_27 Depth 2
                                        ;     Child Loop BB0_29 Depth 2
                                        ;     Child Loop BB0_31 Depth 2
                                        ;     Child Loop BB0_33 Depth 2
                                        ;     Child Loop BB0_35 Depth 2
                                        ;     Child Loop BB0_37 Depth 2
	mov	r15, 92(r1)                     ; 2-byte Folded Spill
.Ltmp3:
	.loc	3 412 22 prologue_end           ; ./scalar_impl.h:412:22
	add	r15, r15
	add	r15, r15
	add	r15, r15
	mov	90(r1), r13                     ; 2-byte Folded Reload
	add	r13, r15
	mov	#64, r7
.Ltmp4:
	.loc	3 414 9                         ; ./scalar_impl.h:414:9
	mov	r9, r12
	add	r12, r12
	add	r12, r12
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	6(r15), r13
.Ltmp5:
	mov	4(r15), r10
.Ltmp6:
	mov	2(r15), r14
.Ltmp7:
	mov	0(r15), r15
.Ltmp8:
	.loc	3 0 22 is_stmt 0                ; ./scalar_impl.h:0:22
	mov	r5, 104(r1)                     ; 2-byte Folded Spill
.Ltmp9:
	mov	r6, 98(r1)                      ; 2-byte Folded Spill
.Ltmp10:
	mov	100(r1), r12                    ; 2-byte Folded Reload
.Ltmp11:
	mov	r12, 96(r1)                     ; 2-byte Folded Spill
.Ltmp12:
	mov	r8, r4
.Ltmp13:
.LBB0_2:                                ;   Parent Loop BB0_1 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB0_4 Depth 3
                                        ;       Child Loop BB0_6 Depth 3
                                        ;       Child Loop BB0_8 Depth 3
                                        ;       Child Loop BB0_10 Depth 3
                                        ;       Child Loop BB0_12 Depth 3
                                        ;       Child Loop BB0_14 Depth 3
                                        ;       Child Loop BB0_16 Depth 3
                                        ;       Child Loop BB0_18 Depth 3
                                        ;       Child Loop BB0_20 Depth 3
                                        ;       Child Loop BB0_22 Depth 3
	.loc	3 415 27 is_stmt 1              ; ./scalar_impl.h:415:27
	mov	#30, r6
	sub	r4, r6
.Ltmp14:
	.loc	3 0 27 is_stmt 0                ; ./scalar_impl.h:0:27
	mov	r7, 100(r1)                     ; 2-byte Folded Spill
.Ltmp15:
	.loc	3 416 17 is_stmt 1              ; ./scalar_impl.h:416:17
	cmp	r6, r7
	mov	r11, 102(r1)                    ; 2-byte Folded Spill
.Ltmp16:
	jl	.LBB0_24
.Ltmp17:
; %bb.3:                                ;   in Loop: Header=BB0_2 Depth=2
	.loc	3 0 17 is_stmt 0                ; ./scalar_impl.h:0:17
	mov	r9, 98(r1)                      ; 2-byte Folded Spill
.Ltmp18:
	.loc	3 417 54 is_stmt 1              ; ./scalar_impl.h:417:54
	clrc
	mov.b	r4, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r7
	sub.b	r12, r7
	mov	r1, r12
	add	#220, r12
	add	#8, r12
	sxt	r7
	add	r12, r7
	mov	r13, r12
	swpb	r12
	mov	r10, r11
	swpb	r11
	mov	r14, r5
	swpb	r5
	mov	r15, r8
	swpb	r8
	mov.b	r15, 228(r1)
	mov.b	r14, 230(r1)
	mov.b	r8, 229(r1)
	mov.b	r10, 232(r1)
	mov.b	r5, 231(r1)
	mov.b	r13, 234(r1)
	mov	r11, 94(r1)                     ; 2-byte Folded Spill
	mov.b	r11, 233(r1)
	mov	r12, 96(r1)                     ; 2-byte Folded Spill
	mov.b	r12, 235(r1)
	clr.b	227(r1)
	clr.b	226(r1)
	clr.b	225(r1)
	clr.b	224(r1)
	clr.b	223(r1)
	clr.b	222(r1)
	clr.b	221(r1)
	clr.b	220(r1)
	mov.b	1(r7), r11
	swpb	r11
	mov.b	0(r7), r12
	bis	r11, r12
	and.b	#7, r4
.Ltmp19:
	mov.b	r4, r9
	xor.b	#15, r9
	clrc
	mov	r12, r11
	rrc	r11
	cmp.b	#0, r9
	jeq	.LBB0_5
.Ltmp20:
.LBB0_4:                                ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_2 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r11
	sub.b	#1, r9
	jne	.LBB0_4
.Ltmp21:
.LBB0_5:                                ;   in Loop: Header=BB0_2 Depth=2
	mov.b	2(r7), r9
	mov.b	3(r7), r7
	swpb	r7
	bis	r9, r7
	cmp.b	#0, r4
	mov.b	r4, r9
	jeq	.LBB0_7
.Ltmp22:
.LBB0_6:                                ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_2 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r7, r7
	sub.b	#1, r9
	jne	.LBB0_6
.Ltmp23:
.LBB0_7:                                ;   in Loop: Header=BB0_2 Depth=2
	bis	r11, r7
	.loc	3 417 21 is_stmt 0              ; ./scalar_impl.h:417:21
	mov	104(r1), r11                    ; 2-byte Folded Reload
	bis	r11, r7
	.loc	3 417 54                        ; ./scalar_impl.h:417:54
	cmp.b	#0, r4
	jeq	.LBB0_9
.Ltmp24:
.LBB0_8:                                ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_2 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r12, r12
	sub.b	#1, r4
	jne	.LBB0_8
.Ltmp25:
.LBB0_9:                                ;   in Loop: Header=BB0_2 Depth=2
	.loc	3 417 21                        ; ./scalar_impl.h:417:21
	mov	102(r1), r11                    ; 2-byte Folded Reload
	bis	r11, r12
	mov	r1, r11
	add	#236, r11
	.loc	3 418 29 is_stmt 1              ; ./scalar_impl.h:418:29
	mov	106(r1), r9                     ; 2-byte Folded Reload
	add	r9, r11
	mov	r12, 0(r11)
.Ltmp26:
	.loc	3 418 31 is_stmt 0              ; ./scalar_impl.h:418:31
	and	#16383, r7
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r7, 2(r11)
	.loc	3 419 19 is_stmt 1              ; ./scalar_impl.h:419:19
	mov.b	r15, 204(r1)
.Ltmp27:
	mov.b	r14, 206(r1)
.Ltmp28:
	mov.b	r8, 205(r1)
.Ltmp29:
	mov.b	r10, 208(r1)
.Ltmp30:
	mov.b	r5, 207(r1)
.Ltmp31:
	mov.b	r13, 210(r1)
.Ltmp32:
	mov	94(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 209(r1)
.Ltmp33:
	mov	96(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 211(r1)
	clrc
	mov.b	r6, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	mov	r1, r14
	add	#204, r14
	add	r12, r14
.Ltmp34:
	clr.b	219(r1)
	clr.b	218(r1)
	clr.b	217(r1)
	clr.b	216(r1)
	clr.b	215(r1)
	clr.b	214(r1)
	clr.b	213(r1)
	clr.b	212(r1)
	mov.b	5(r14), r12
	swpb	r12
	mov.b	4(r14), r10
	bis	r12, r10
	mov.b	1(r14), r15
	mov.b	0(r14), r5
	mov.b	r6, r9
	and.b	#7, r9
	mov.b	#15, r13
	bic.b	r9, r13
	mov	r10, r12
	add	r12, r12
	cmp.b	#0, r13
	jeq	.LBB0_11
.Ltmp35:
.LBB0_10:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_2 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r12, r12
	sub.b	#1, r13
	jne	.LBB0_10
.Ltmp36:
.LBB0_11:                               ;   in Loop: Header=BB0_2 Depth=2
	mov.b	7(r14), r13
	mov.b	6(r14), r7
	mov.b	2(r14), r11
	mov.b	3(r14), r14
	swpb	r14
	bis	r11, r14
	mov.b	r9, r11
	xor.b	#15, r11
	mov	r14, r8
	add	r8, r8
	cmp.b	#0, r11
	mov.b	r11, r4
	jeq	.LBB0_13
.Ltmp37:
.LBB0_12:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_2 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r8, r8
	sub.b	#1, r4
	jne	.LBB0_12
.Ltmp38:
.LBB0_13:                               ;   in Loop: Header=BB0_2 Depth=2
	swpb	r13
	bis	r7, r13
	mov	r13, r4
	add	r4, r4
	cmp.b	#0, r11
	jeq	.LBB0_15
.Ltmp39:
.LBB0_14:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_2 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r4, r4
	sub.b	#1, r11
	jne	.LBB0_14
.Ltmp40:
.LBB0_15:                               ;   in Loop: Header=BB0_2 Depth=2
	cmp.b	#0, r9
	mov.b	r9, r11
	mov	100(r1), r7                     ; 2-byte Folded Reload
	jeq	.LBB0_17
.Ltmp41:
.LBB0_16:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_2 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r10
	sub.b	#1, r11
	jne	.LBB0_16
.Ltmp42:
.LBB0_17:                               ;   in Loop: Header=BB0_2 Depth=2
	cmp.b	#0, r9
	mov.b	r9, r11
	jeq	.LBB0_19
.Ltmp43:
.LBB0_18:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_2 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r14
	sub.b	#1, r11
	jne	.LBB0_18
.Ltmp44:
.LBB0_19:                               ;   in Loop: Header=BB0_2 Depth=2
	swpb	r15
	bis	r5, r15
.Ltmp45:
	cmp.b	#0, r9
	mov.b	r9, r11
	jeq	.LBB0_21
.Ltmp46:
.LBB0_20:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_2 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r15
	sub.b	#1, r11
	jne	.LBB0_20
.Ltmp47:
.LBB0_21:                               ;   in Loop: Header=BB0_2 Depth=2
	cmp.b	#0, r9
	jeq	.LBB0_23
.Ltmp48:
.LBB0_22:                               ;   Parent Loop BB0_1 Depth=1
                                        ;     Parent Loop BB0_2 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r13
	sub.b	#1, r9
	jne	.LBB0_22
.Ltmp49:
.LBB0_23:                               ;   in Loop: Header=BB0_2 Depth=2
	.loc	3 0 0 is_stmt 0                 ; ./scalar_impl.h:0:0
	sub	r6, r7
.Ltmp50:
	bis	r4, r10
.Ltmp51:
	bis	r12, r14
.Ltmp52:
	bis	r8, r15
.Ltmp53:
	clr	r11
.Ltmp54:
	.loc	3 414 9 is_stmt 1               ; ./scalar_impl.h:414:9
	mov	106(r1), r12                    ; 2-byte Folded Reload
	add	#4, r12
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
	mov	98(r1), r9                      ; 2-byte Folded Reload
.Ltmp55:
	.loc	3 418 25                        ; ./scalar_impl.h:418:25
	inc	r9
.Ltmp56:
	.loc	3 414 9                         ; ./scalar_impl.h:414:9
	cmp	#1, r7
	clr	r12
	mov	r12, 104(r1)                    ; 2-byte Folded Spill
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
	mov	r12, 96(r1)                     ; 2-byte Folded Spill
	clr	r4
	clr	r6
.Ltmp57:
	.loc	3 0 9 is_stmt 0                 ; ./scalar_impl.h:0:9
	clr	r5
	clr	r8
	.loc	3 414 9                         ; ./scalar_impl.h:414:9
	jge	.LBB0_2
	jmp	.LBB0_39
.Ltmp58:
.LBB0_24:                               ;   in Loop: Header=BB0_1 Depth=1
	.loc	3 424 26 is_stmt 1              ; ./scalar_impl.h:424:26
	clrc
	mov.b	r4, r11
	rrc.b	r11
	rra.b	r11
	rra.b	r11
	and.b	#7, r11
	clr.b	r7
	sub.b	r11, r7
	mov.b	r15, 196(r1)
	mov.b	r14, 198(r1)
	swpb	r15
.Ltmp59:
	mov.b	r15, 197(r1)
	mov.b	r10, 200(r1)
	swpb	r14
.Ltmp60:
	mov.b	r14, 199(r1)
	mov.b	r13, 202(r1)
	swpb	r10
.Ltmp61:
	mov.b	r10, 201(r1)
	swpb	r13
.Ltmp62:
	mov.b	r13, 203(r1)
.Ltmp63:
	.loc	3 0 26 is_stmt 0                ; ./scalar_impl.h:0:26
	mov	r1, r13
	add	#188, r13
	.loc	3 424 26                        ; ./scalar_impl.h:424:26
	add	#8, r13
	sxt	r7
	add	r13, r7
	clr.b	195(r1)
	clr.b	194(r1)
	clr.b	193(r1)
	clr.b	192(r1)
	clr.b	191(r1)
	clr.b	190(r1)
	clr.b	189(r1)
	clr.b	188(r1)
	mov.b	3(r7), r13
	swpb	r13
	mov.b	2(r7), r6
.Ltmp64:
	bis	r13, r6
	mov.b	r4, r13
	and.b	#7, r13
	mov.b	#15, r14
	bic.b	r13, r14
	clrc
	mov	r6, r8
	rrc	r8
	cmp.b	#0, r14
	jeq	.LBB0_26
.Ltmp65:
.LBB0_25:                               ;   Parent Loop BB0_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r8
	sub.b	#1, r14
	jne	.LBB0_25
.Ltmp66:
.LBB0_26:                               ;   in Loop: Header=BB0_1 Depth=1
	mov.b	7(r7), r5
	mov.b	6(r7), r15
	mov.b	5(r7), r11
	swpb	r11
	mov.b	4(r7), r10
	bis	r11, r10
	cmp.b	#0, r13
	mov	r10, r12
	mov.b	r13, r11
	jeq	.LBB0_28
.Ltmp67:
.LBB0_27:                               ;   Parent Loop BB0_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r12, r12
	sub.b	#1, r11
	jne	.LBB0_27
.Ltmp68:
.LBB0_28:                               ;   in Loop: Header=BB0_1 Depth=1
	.loc	3 0 26                          ; ./scalar_impl.h:0:26
	mov	r6, 106(r1)                     ; 2-byte Folded Spill
	.loc	3 424 26                        ; ./scalar_impl.h:424:26
	swpb	r5
	bis	r15, r5
	cmp.b	#0, r13
	mov.b	r13, r15
	jeq	.LBB0_30
.Ltmp69:
.LBB0_29:                               ;   Parent Loop BB0_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r5, r5
	sub.b	#1, r15
	jne	.LBB0_29
.Ltmp70:
.LBB0_30:                               ;   in Loop: Header=BB0_1 Depth=1
	clrc
	rrc	r10
	mov.b	r13, r6
	xor.b	#15, r6
	cmp.b	#0, r6
	mov.b	r6, r15
	jeq	.LBB0_32
.Ltmp71:
.LBB0_31:                               ;   Parent Loop BB0_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r10
	sub.b	#1, r15
	jne	.LBB0_31
.Ltmp72:
.LBB0_32:                               ;   in Loop: Header=BB0_1 Depth=1
	mov.b	0(r7), r11
	mov.b	1(r7), r15
	swpb	r15
	bis	r11, r15
.Ltmp73:
	clrc
	mov	r15, r11
	rrc	r11
	cmp.b	#0, r6
	jeq	.LBB0_34
.Ltmp74:
.LBB0_33:                               ;   Parent Loop BB0_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r11
	sub.b	#1, r6
	jne	.LBB0_33
.Ltmp75:
.LBB0_34:                               ;   in Loop: Header=BB0_1 Depth=1
	cmp.b	#0, r13
	mov.b	r13, r7
	mov	106(r1), r6                     ; 2-byte Folded Reload
	jeq	.LBB0_36
.Ltmp76:
.LBB0_35:                               ;   Parent Loop BB0_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r6, r6
	sub.b	#1, r7
	jne	.LBB0_35
.Ltmp77:
.LBB0_36:                               ;   in Loop: Header=BB0_1 Depth=1
	cmp.b	#0, r13
	jeq	.LBB0_38
.Ltmp78:
.LBB0_37:                               ;   Parent Loop BB0_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r15, r15
	sub.b	#1, r13
	jne	.LBB0_37
.Ltmp79:
.LBB0_38:                               ;   in Loop: Header=BB0_1 Depth=1
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	mov	100(r1), r13                    ; 2-byte Folded Reload
	add	r13, r4
.Ltmp80:
	.loc	3 424 0                         ; ./scalar_impl.h:424:0
	bis	r8, r12
	bis	r10, r5
	mov	96(r1), r13                     ; 2-byte Folded Reload
	bis	r13, r5
.Ltmp81:
	mov	98(r1), r13                     ; 2-byte Folded Reload
	bis	r13, r12
.Ltmp82:
	bis	r11, r6
	.loc	3 424 21                        ; ./scalar_impl.h:424:21
	mov	104(r1), r13                    ; 2-byte Folded Reload
	bis	r13, r6
.Ltmp83:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	102(r1), r11                    ; 2-byte Folded Reload
	.loc	3 424 21                        ; ./scalar_impl.h:424:21
	bis	r15, r11
.Ltmp84:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	r4, r8
.Ltmp85:
.LBB0_39:                               ;   in Loop: Header=BB0_1 Depth=1
	mov	r5, 100(r1)                     ; 2-byte Folded Spill
	mov	r6, r5
	mov	92(r1), r15                     ; 2-byte Folded Reload
	.loc	3 411 25 is_stmt 1              ; ./scalar_impl.h:411:25
	inc	r15
.Ltmp86:
	.loc	3 411 5 is_stmt 0               ; ./scalar_impl.h:411:5
	cmp	#8, r15
	mov	r12, r6
.Ltmp87:
	jeq	.LBB0_40
	br	#.LBB0_1
.Ltmp88:
.LBB0_40:
	.loc	3 431 5 is_stmt 1               ; ./scalar_impl.h:431:5
	cmp	#18, r9
	jge	.LBB0_63
.Ltmp89:
; %bb.41:
	.loc	3 0 5 is_stmt 0                 ; ./scalar_impl.h:0:5
	mov	r6, 106(r1)                     ; 2-byte Folded Spill
	mov	r11, 102(r1)                    ; 2-byte Folded Spill
	.loc	3 430 20 is_stmt 1              ; ./scalar_impl.h:430:20
	clrc
	mov	r8, r12
	mov.b	r12, r13
	rrc.b	r13
	rra.b	r13
	rra.b	r13
	and.b	#7, r13
	clr.b	r4
	sub.b	r13, r4
	mov	90(r1), r11                     ; 2-byte Folded Reload
	.loc	3 430 12 is_stmt 0              ; ./scalar_impl.h:430:12
	mov	70(r11), r13
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r13, 186(r1)
	.loc	3 430 12                        ; ./scalar_impl.h:430:12
	mov	68(r11), r14
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r14, 184(r1)
	.loc	3 430 12                        ; ./scalar_impl.h:430:12
	mov	66(r11), r15
.Ltmp90:
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r15, 182(r1)
	.loc	3 430 12                        ; ./scalar_impl.h:430:12
	mov	64(r11), r11
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r11, 180(r1)
	swpb	r13
	mov.b	r13, 187(r1)
	swpb	r14
	mov.b	r14, 185(r1)
	swpb	r15
	mov.b	r15, 183(r1)
	swpb	r11
	mov.b	r11, 181(r1)
	mov	r1, r13
	add	#236, r13
	mov	r1, r14
	add	#172, r14
	add	#8, r14
	sxt	r4
	add	r14, r4
	clr.b	179(r1)
	clr.b	178(r1)
	clr.b	177(r1)
	clr.b	176(r1)
	clr.b	175(r1)
	clr.b	174(r1)
	clr.b	173(r1)
	clr.b	172(r1)
	mov.b	1(r4), r11
	swpb	r11
	mov.b	0(r4), r8
.Ltmp91:
	mov.b	5(r4), r14
	swpb	r14
	mov.b	4(r4), r15
	bis	r14, r15
	mov.b	7(r4), r7
	swpb	r7
	mov.b	6(r4), r10
	bis	r7, r10
	and.b	#7, r12
	cmp.b	#0, r12
	jeq	.LBB0_44
.Ltmp92:
; %bb.42:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	r12, r7
.Ltmp93:
.LBB0_43:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	add	r10, r10
	sub.b	#1, r7
	jne	.LBB0_43
.Ltmp94:
.LBB0_44:
	bis	r8, r11
	mov.b	r12, r6
	xor.b	#15, r6
	clrc
	mov	r15, r14
	rrc	r14
	cmp.b	#0, r6
	jeq	.LBB0_47
.Ltmp95:
; %bb.45:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	r6, r7
.Ltmp96:
.LBB0_46:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	clrc
	rrc	r14
	sub.b	#1, r7
	jne	.LBB0_46
.Ltmp97:
.LBB0_47:
	clrc
	mov	r11, r7
	rrc	r7
	cmp.b	#0, r6
	mov	r14, 104(r1)                    ; 2-byte Folded Spill
	mov	r12, r8
	jeq	.LBB0_49
.Ltmp98:
.LBB0_48:                               ; =>This Inner Loop Header: Depth=1
	clrc
	rrc	r7
	sub.b	#1, r6
	jne	.LBB0_48
.Ltmp99:
.LBB0_49:
	mov.b	2(r4), r12
	mov.b	3(r4), r6
	swpb	r6
	bis	r12, r6
.Ltmp100:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	r8, r12
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	cmp.b	#0, r12
	mov	r6, r14
	jeq	.LBB0_52
.Ltmp101:
; %bb.50:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	r6, r14
	mov.b	r12, r8
.Ltmp102:
.LBB0_51:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	add	r14, r14
	sub.b	#1, r8
	jne	.LBB0_51
.Ltmp103:
.LBB0_52:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	#15, r8
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	bic.b	r12, r8
	clrc
	rrc	r6
	cmp.b	#0, r8
	jeq	.LBB0_54
.Ltmp104:
.LBB0_53:                               ; =>This Inner Loop Header: Depth=1
	clrc
	rrc	r6
	sub.b	#1, r8
	jne	.LBB0_53
.Ltmp105:
.LBB0_54:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	r9, 98(r1)                      ; 2-byte Folded Spill
.Ltmp106:
	add	r9, r9
.Ltmp107:
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	cmp.b	#0, r12
	jeq	.LBB0_57
.Ltmp108:
; %bb.55:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	r12, r4
.Ltmp109:
.LBB0_56:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	add	r15, r15
	sub.b	#1, r4
	jne	.LBB0_56
.Ltmp110:
.LBB0_57:
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	add	r9, r9
	mov	r9, r4
	mov	104(r1), r9                     ; 2-byte Folded Reload
	bis	r9, r10
.Ltmp111:
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	bis	r7, r14
	bis	r6, r15
.Ltmp112:
	cmp.b	#0, r12
	jeq	.LBB0_60
.Ltmp113:
; %bb.58:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	98(r1), r8                      ; 2-byte Folded Reload
.Ltmp114:
.LBB0_59:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	add	r11, r11
	sub.b	#1, r12
	jne	.LBB0_59
	jmp	.LBB0_61
.Ltmp115:
.LBB0_60:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	98(r1), r8                      ; 2-byte Folded Reload
.Ltmp116:
.LBB0_61:
	add	r4, r13
	.loc	3 430 0                         ; ./scalar_impl.h:430:0
	mov	100(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r10
.Ltmp117:
	.loc	3 430 9                         ; ./scalar_impl.h:430:9
	mov	106(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r15
.Ltmp118:
	bis	r5, r14
.Ltmp119:
	mov	102(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r11
.Ltmp120:
	.loc	3 431 5 is_stmt 1               ; ./scalar_impl.h:431:5
	add	#-18, r8
.Ltmp121:
.LBB0_62:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 432 21                        ; ./scalar_impl.h:432:21
	mov	r11, 0(r13)
	.loc	3 432 23 is_stmt 0              ; ./scalar_impl.h:432:23
	mov	r14, r12
	and	#16383, r12
	.loc	3 432 21                        ; ./scalar_impl.h:432:21
	mov	r12, 2(r13)
	.loc	3 433 13 is_stmt 1              ; ./scalar_impl.h:433:13
	swpb	r14
.Ltmp122:
	mov	r15, r12
	add	r12, r12
	add	r12, r12
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	bis	r12, r14
.Ltmp123:
	swpb	r15
.Ltmp124:
	mov	r10, r12
	add	r12, r12
	add	r12, r12
	mov.b	r15, r15
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	bis	r12, r15
.Ltmp125:
	.loc	3 431 16                        ; ./scalar_impl.h:431:16
	inc	r8
.Ltmp126:
	tst	r8
	mov	r2, r12
	add	#4, r13
.Ltmp127:
	.loc	3 433 13                        ; ./scalar_impl.h:433:13
	swpb	r10
.Ltmp128:
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
.Ltmp129:
	.loc	3 431 16                        ; ./scalar_impl.h:431:16
	rra	r12
	and	#1, r12
	.loc	3 431 5 is_stmt 0               ; ./scalar_impl.h:431:5
	cmp.b	#1, r12
	mov	r14, r11
.Ltmp130:
	.loc	3 0 5                           ; ./scalar_impl.h:0:5
	mov	r15, r14
.Ltmp131:
	mov	r10, r15
.Ltmp132:
	clr	r10
.Ltmp133:
	.loc	3 431 5                         ; ./scalar_impl.h:431:5
	jne	.LBB0_62
.Ltmp134:
.LBB0_63:
	.loc	3 0 5                           ; ./scalar_impl.h:0:5
	mov	r1, r12
	add	#540, r12
	clr	r13
.Ltmp135:
	.file	4 "/home/marian/.hermes/cache/scratch" "w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h" md5 0x4bdc8c9df9399e03fba8949d3fee0c01
	.loc	4 398 28 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:398:28
	mov	r13, 86(r1)                     ; 2-byte Folded Spill
	mov	#72, r14
	call	#memset
.Ltmp136:
	.loc	4 0 28 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:28
	mov	r1, r12
	add	#468, r12
	.loc	4 399 28 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:399:28
	add	#4, r12
	clr	r13
	mov	#68, r14
	call	#memset
.Ltmp137:
	clr	470(r1)
	mov	#1, 468(r1)
.Ltmp138:
	.loc	4 0 28 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:28
	mov	r1, r12
	add	#396, r12
	.loc	4 400 41 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:400:41
	mov	#p521_const_modinfo_scalar, r13
.Ltmp139:
	mov	#72, r14
	call	#memcpy
.Ltmp140:
	.loc	4 0 41 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:41
	mov	r1, r12
	add	#324, r12
	mov	r1, r13
	add	#236, r13
	.loc	4 401 32 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:401:32
	mov	#72, r14
	call	#memcpy
.Ltmp141:
	.loc	4 0 32 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:32
	mov	#-1, r15
.Ltmp142:
	clr	r12
	mov	r12, 24(r1)                     ; 2-byte Folded Spill
	mov	#-1, r11
.Ltmp143:
.LBB0_64:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_65 Depth 2
                                        ;     Child Loop BB0_75 Depth 2
                                        ;     Child Loop BB0_93 Depth 2
	mov	r15, 84(r1)                     ; 2-byte Folded Spill
.Ltmp144:
	mov	r12, 6(r1)                      ; 2-byte Folded Spill
.Ltmp145:
	.loc	4 408 76 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:408:76
	mov	326(r1), r8
	mov	324(r1), r12
	.loc	4 408 58 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:408:58
	mov	398(r1), r13
	mov	396(r1), r10
	mov	#30, r9
	mov	#1, r5
	clr	r14
	clr	r15
	mov	r15, 106(r1)                    ; 2-byte Folded Spill
	mov	r12, 10(r1)                     ; 2-byte Folded Spill
	mov	r12, r7
	mov	r8, 12(r1)                      ; 2-byte Folded Spill
	mov	r8, 90(r1)                      ; 2-byte Folded Spill
	mov	r11, r8
.Ltmp146:
	.loc	4 0 58                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:58
	mov	r10, 8(r1)                      ; 2-byte Folded Spill
	mov	r10, 92(r1)                     ; 2-byte Folded Spill
	mov	r13, 2(r1)                      ; 2-byte Folded Spill
	mov	r13, r11
	clr	r12
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
	mov	#1, r12
	mov	r12, 96(r1)                     ; 2-byte Folded Spill
	clr	r12
.Ltmp147:
.LBB0_65:                               ;   Parent Loop BB0_64 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	.loc	4 134 19 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:134:19
	mov	r14, 94(r1)                     ; 2-byte Folded Spill
	mov	r11, 76(r1)                     ; 2-byte Folded Spill
	mov	r8, 78(r1)                      ; 2-byte Folded Spill
	mov	r12, 80(r1)                     ; 2-byte Folded Spill
.Ltmp148:
	mov	r7, 102(r1)                     ; 2-byte Folded Spill
	mov	r9, 82(r1)                      ; 2-byte Folded Spill
.Ltmp149:
	mov	r5, 104(r1)                     ; 2-byte Folded Spill
	mov	r8, r12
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
	mov	r12, 622(r1)
	mov	r12, 620(r1)
	.loc	4 136 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:136:16
	mov	r7, r12
	and	#1, r12
.Ltmp150:
	.loc	4 135 17                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:135:17
	mov	620(r1), r10
.Ltmp151:
	mov	622(r1), r6
.Ltmp152:
	.loc	4 136 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:136:12
	mov	r12, 308(r1)
.Ltmp153:
	.loc	4 140 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:16
	mov	r6, r7
	xor	r14, r7
	.loc	4 140 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:25
	sub	r6, r7
.Ltmp154:
	.loc	4 140 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:16
	mov	r10, r8
	xor	r5, r8
.Ltmp155:
	.loc	4 140 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:25
	cmp	r10, r8
	mov	#1, r12
	bic	r2, r12
	sub	r12, r7
.Ltmp156:
	.loc	4 139 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:16
	mov	r6, r5
	xor	r11, r5
	.loc	4 139 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:25
	sub	r6, r5
.Ltmp157:
	.loc	4 139 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:16
	mov	r10, r9
.Ltmp158:
	.loc	4 0 16                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:16
	mov	92(r1), r12                     ; 2-byte Folded Reload
.Ltmp159:
	.loc	4 139 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:16
	mov	r12, 92(r1)                     ; 2-byte Folded Spill
.Ltmp160:
	xor	r12, r9
	.loc	4 139 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:25
	cmp	r10, r9
	mov	#1, r12
	bic	r2, r12
	sub	r12, r5
.Ltmp161:
	.loc	4 136 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:136:12
	clr	310(r1)
.Ltmp162:
	.loc	4 137 18                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:137:18
	mov	308(r1), r12
	.loc	4 137 17 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:137:17
	tst	r12
.Ltmp163:
	mov	r2, r14
	clr	r13
	sub	r12, r13
.Ltmp164:
	rra	r14
	mov	#1, r12
	bic	r14, r12
	add	310(r1), r12
	clr	r11
	sub	r12, r11
.Ltmp165:
	.loc	4 139 25 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:25
	sub	r10, r9
.Ltmp166:
	.loc	4 140 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:25
	sub	r10, r8
.Ltmp167:
	.loc	4 144 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:16
	and	r13, r8
.Ltmp168:
	.loc	4 143 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:16
	and	r13, r9
.Ltmp169:
	.loc	4 141 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:16
	mov	r10, r4
	mov	106(r1), r12                    ; 2-byte Folded Reload
.Ltmp170:
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
.Ltmp171:
	xor	r12, r4
	.loc	4 141 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:25
	cmp	r10, r4
	mov	r2, 74(r1)                      ; 2-byte Folded Spill
	sub	r10, r4
.Ltmp172:
	.loc	4 145 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:16
	and	r13, r4
.Ltmp173:
	.loc	4 147 15                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:147:15
	and	r10, r13
.Ltmp174:
	.loc	4 143 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:11
	mov	102(r1), r12                    ; 2-byte Folded Reload
.Ltmp175:
	add	r9, r12
.Ltmp176:
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
.Ltmp177:
	mov	102(r1), r12                    ; 2-byte Folded Reload
.Ltmp178:
	cmp	r9, r12
.Ltmp179:
	mov	r2, 70(r1)                      ; 2-byte Folded Spill
	mov	100(r1), r14                    ; 2-byte Folded Reload
.Ltmp180:
	.loc	4 144 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:11
	add	r8, r14
.Ltmp181:
	cmp	r8, r14
	mov	r2, r8
.Ltmp182:
	.loc	4 143 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:16
	mov	r11, 88(r1)                     ; 2-byte Folded Spill
	and	r11, r5
.Ltmp183:
	.loc	4 143 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:11
	mov	90(r1), r12                     ; 2-byte Folded Reload
.Ltmp184:
	add	r12, r5
	.loc	4 144 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:16
	and	r11, r7
.Ltmp185:
	.loc	4 144 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:11
	mov	98(r1), r12                     ; 2-byte Folded Reload
.Ltmp186:
	add	r12, r7
	mov	96(r1), r9                      ; 2-byte Folded Reload
.Ltmp187:
	.loc	4 145 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	add	r4, r9
.Ltmp188:
	.loc	4 153 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:16
	mov	r9, r12
.Ltmp189:
	and	r13, r12
	mov	106(r1), r11                    ; 2-byte Folded Reload
.Ltmp190:
	.loc	4 153 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:11
	add	r12, r11
.Ltmp191:
	mov	r11, 106(r1)                    ; 2-byte Folded Spill
.Ltmp192:
	cmp	r12, r11
	mov	r2, 72(r1)                      ; 2-byte Folded Spill
	mov	r14, 100(r1)                    ; 2-byte Folded Spill
.Ltmp193:
	.loc	4 152 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:16
	mov	r14, r12
	and	r13, r12
	.loc	4 152 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	mov	104(r1), r14                    ; 2-byte Folded Reload
.Ltmp194:
	add	r12, r14
.Ltmp195:
	mov	r14, 104(r1)                    ; 2-byte Folded Spill
.Ltmp196:
	mov	104(r1), r14                    ; 2-byte Folded Reload
.Ltmp197:
	cmp	r12, r14
.Ltmp198:
	mov	r2, 68(r1)                      ; 2-byte Folded Spill
	.loc	4 151 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:16
	mov	102(r1), r14                    ; 2-byte Folded Reload
	and	r13, r14
	mov	r13, r12
.Ltmp199:
	.loc	4 0 16 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:16
	mov	92(r1), r13                     ; 2-byte Folded Reload
.Ltmp200:
	.loc	4 151 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	add	r14, r13
.Ltmp201:
	.loc	4 0 11                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r13, 92(r1)                     ; 2-byte Folded Spill
.Ltmp202:
	.loc	4 151 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	cmp	r14, r13
	mov	r2, r14
	.loc	4 144 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:11
	mov	#1, r11
	bic	r8, r11
	add	r7, r11
.Ltmp203:
	.loc	4 143 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:11
	mov	#1, r8
	mov	70(r1), r10                     ; 2-byte Folded Reload
	bic	r10, r8
	add	r5, r8
.Ltmp204:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r8, 90(r1)                      ; 2-byte Folded Spill
	mov	r9, 96(r1)                      ; 2-byte Folded Spill
.Ltmp205:
	.loc	4 145 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	cmp	r4, r9
	mov	r2, r10
	.loc	4 149 22                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:22
	mov	84(r1), r13                     ; 2-byte Folded Reload
.Ltmp206:
	xor	r13, r12
.Ltmp207:
	.loc	4 0 22 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:22
	mov	r12, 84(r1)                     ; 2-byte Folded Spill
	.loc	4 141 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:16
	mov	r6, r4
	xor	r15, r4
	.loc	4 141 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:25
	sub	r6, r4
.Ltmp208:
	.loc	4 147 15 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:147:15
	mov	88(r1), r12                     ; 2-byte Folded Reload
.Ltmp209:
	and	r12, r6
.Ltmp210:
	.loc	4 151 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:16
	and	r6, r8
	.loc	4 151 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	mov	76(r1), r12                     ; 2-byte Folded Reload
.Ltmp211:
	add	r12, r8
	mov	r11, 98(r1)                     ; 2-byte Folded Spill
.Ltmp212:
	.loc	4 152 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:16
	mov	r11, r7
	and	r6, r7
	.loc	4 152 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	mov	94(r1), r12                     ; 2-byte Folded Reload
.Ltmp213:
	add	r12, r7
	.loc	4 151 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	mov	#1, r11
	bic	r14, r11
	.loc	4 152 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	mov	#1, r9
	mov	68(r1), r12                     ; 2-byte Folded Reload
.Ltmp214:
	bic	r12, r9
	.loc	4 153 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:11
	mov	#1, r12
	mov	72(r1), r13                     ; 2-byte Folded Reload
.Ltmp215:
	bic	r13, r12
	.loc	4 145 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	mov	#1, r14
	bic	r10, r14
	mov	104(r1), r5                     ; 2-byte Folded Reload
.Ltmp216:
	.loc	4 141 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:25
	mov	#1, r10
	mov	74(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r10
	sub	r10, r4
.Ltmp217:
	.loc	4 145 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:16
	mov	88(r1), r13                     ; 2-byte Folded Reload
.Ltmp218:
	and	r13, r4
.Ltmp219:
	.loc	4 145 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	mov	80(r1), r13                     ; 2-byte Folded Reload
.Ltmp220:
	add	r13, r4
	add	r14, r4
.Ltmp221:
	.loc	4 153 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:16
	mov	r4, r10
	and	r6, r10
	.loc	4 153 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:11
	add	r15, r10
	add	r12, r10
.Ltmp222:
	.loc	4 149 22 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:22
	mov	78(r1), r12                     ; 2-byte Folded Reload
.Ltmp223:
	xor	r12, r6
.Ltmp224:
	.loc	4 152 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	add	r7, r9
.Ltmp225:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	102(r1), r7                     ; 2-byte Folded Reload
.Ltmp226:
	mov	r6, r13
	.loc	4 151 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	add	r8, r11
.Ltmp227:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	84(r1), r6                      ; 2-byte Folded Reload
	.loc	4 149 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:31
	tst	r6
	mov	r2, r12
.Ltmp228:
	rra	r12
	and	#1, r12
	sub	r12, r13
.Ltmp229:
	.loc	4 0 31 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	106(r1), r8                     ; 2-byte Folded Reload
.Ltmp230:
	.loc	4 157 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:157:11
	mov	r8, r15
	swpb	r15
	mov.b	r15, r15
	add	r10, r10
.Ltmp231:
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	bis	r10, r15
.Ltmp232:
	.loc	4 156 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:156:11
	mov	r5, r14
	swpb	r14
	mov.b	r14, r14
	add	r9, r9
.Ltmp233:
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	bis	r9, r14
.Ltmp234:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	82(r1), r9                      ; 2-byte Folded Reload
.Ltmp235:
	mov	90(r1), r10                     ; 2-byte Folded Reload
.Ltmp236:
	.loc	4 155 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:155:11
	mov	r10, r12
	mov.b	r12, r12
	swpb	r12
	clrc
	rrc	r7
.Ltmp237:
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	bis	r12, r7
.Ltmp238:
	.loc	4 149 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:31
	add	#-1, r6
.Ltmp239:
	.loc	4 0 31 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	r8, r12
.Ltmp240:
	.loc	4 157 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:157:11
	add	r12, r12
.Ltmp241:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
.Ltmp242:
	.loc	4 156 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:156:11
	add	r5, r5
.Ltmp243:
	.loc	4 155 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:155:11
	clrc
	mov	r10, r12
.Ltmp244:
	rrc	r12
.Ltmp245:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r12, 90(r1)                     ; 2-byte Folded Spill
.Ltmp246:
	.loc	4 129 19 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:129:19
	add	#-1, r9
.Ltmp247:
	.loc	4 129 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:129:5
	tst	r9
	mov	r6, 84(r1)                      ; 2-byte Folded Spill
	mov	r13, r8
	mov	r4, r12
	jne	.LBB0_65
.Ltmp248:
; %bb.66:                               ;   in Loop: Header=BB0_64 Depth=1
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r6, 84(r1)                      ; 2-byte Folded Spill
	mov	r14, 94(r1)                     ; 2-byte Folded Spill
.Ltmp249:
	mov	r13, 4(r1)                      ; 2-byte Folded Spill
	mov	r15, 92(r1)                     ; 2-byte Folded Spill
.Ltmp250:
	.loc	4 306 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:306:10
	mov	542(r1), r9
	mov	r4, 88(r1)                      ; 2-byte Folded Spill
.Ltmp251:
	mov	r9, r4
	swpb	r4
	sxt	r4
	rra	r4
	mov	98(r1), r12                     ; 2-byte Folded Reload
.Ltmp252:
	.loc	4 309 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:10
	mov	r12, r14
	swpb	r14
	sxt	r14
	rra	r14
	.loc	4 306 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:306:10
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	.loc	4 309 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:10
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	.loc	4 306 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:306:10
	mov	540(r1), r8
	mov	r8, 78(r1)                      ; 2-byte Folded Spill
	mov	r9, 104(r1)                     ; 2-byte Folded Spill
	.loc	4 309 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:21
	mov	r4, r10
	mov	r12, r13
.Ltmp253:
	mov	r4, r11
	mov	100(r1), r12                    ; 2-byte Folded Reload
.Ltmp254:
	.loc	4 0 21 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:21
	mov	r14, 82(r1)                     ; 2-byte Folded Spill
	.loc	4 309 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:21
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp255:
	mov	r12, r6
	mov	r13, r7
	mov	r14, 68(r1)                     ; 2-byte Folded Spill
	mov	r15, 74(r1)                     ; 2-byte Folded Spill
.Ltmp256:
	.loc	4 307 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:307:10
	mov	470(r1), r9
	mov	r9, r10
	swpb	r10
	sxt	r10
	rra	r10
	mov	88(r1), r13                     ; 2-byte Folded Reload
.Ltmp257:
	.loc	4 309 28                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:28
	mov	r13, r14
	swpb	r14
	sxt	r14
	rra	r14
	.loc	4 307 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:307:10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	.loc	4 309 28                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:28
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	.loc	4 307 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:307:10
	mov	468(r1), r8
	mov	r8, 56(r1)                      ; 2-byte Folded Spill
	mov	r9, 60(r1)                      ; 2-byte Folded Spill
	mov	r10, 76(r1)                     ; 2-byte Folded Spill
	.loc	4 309 39                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:39
	mov	r10, r11
	mov	96(r1), r12                     ; 2-byte Folded Reload
.Ltmp258:
	.loc	4 0 39 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:39
	mov	r14, 80(r1)                     ; 2-byte Folded Spill
	.loc	4 309 39                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:39
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp259:
	mov	r13, 52(r1)                     ; 2-byte Folded Spill
	mov	r14, 66(r1)                     ; 2-byte Folded Spill
	mov	r15, 72(r1)                     ; 2-byte Folded Spill
	.loc	4 309 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	add	r12, r6
.Ltmp260:
	cmp	r12, r6
	mov	#1, r12
	bic	r2, r12
	add	r13, r7
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
	add	r12, r7
.Ltmp261:
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r6, 70(r1)                      ; 2-byte Folded Spill
.Ltmp262:
	.loc	4 312 45 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:312:45
	mov	r6, r12
	mov	r7, r13
	mov	#27193, r14
	mov	#1622, r15
	call	#__mspabi_mpyl
.Ltmp263:
	.loc	4 0 45 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:45
	mov	24(r1), r10                     ; 2-byte Folded Reload
	.loc	4 301 40 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:301:40
	swpb	r10
	sxt	r10
	rra	r10
	mov	86(r1), r11                     ; 2-byte Folded Reload
	.loc	4 302 40                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:302:40
	swpb	r11
	sxt	r11
	rra	r11
	.loc	4 301 40                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:301:40
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
.Ltmp264:
	.loc	4 0 40 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:40
	mov	98(r1), r14                     ; 2-byte Folded Reload
.Ltmp265:
	.loc	4 304 13 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:13
	and	r10, r14
.Ltmp266:
	.loc	4 302 40                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:302:40
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
.Ltmp267:
	.loc	4 0 40 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:40
	mov	88(r1), r15                     ; 2-byte Folded Reload
.Ltmp268:
	.loc	4 304 24 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:24
	and	r11, r15
.Ltmp269:
	.loc	4 304 19 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:19
	add	r14, r15
	mov	100(r1), r8                     ; 2-byte Folded Reload
.Ltmp270:
	.loc	4 0 19                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:19
	mov	r10, 24(r1)                     ; 2-byte Folded Spill
.Ltmp271:
	.loc	4 304 13                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:13
	and	r10, r8
.Ltmp272:
	.loc	4 0 13                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:13
	mov	96(r1), r14                     ; 2-byte Folded Reload
.Ltmp273:
	mov	r11, 86(r1)                     ; 2-byte Folded Spill
.Ltmp274:
	.loc	4 304 24                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:24
	and	r11, r14
.Ltmp275:
	.loc	4 304 19                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:19
	add	r14, r8
.Ltmp276:
	cmp	r14, r8
	mov	#1, r9
	bic	r2, r9
	add	r15, r9
.Ltmp277:
	.loc	4 312 60 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:312:60
	mov	r12, r14
	add	r8, r14
	cmp	r12, r14
	mov	#1, r12
	bic	r2, r12
	add	r9, r13
	add	r12, r13
	.loc	4 312 76 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:312:76
	and	#16383, r13
	.loc	4 312 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:312:8
	sub	r13, r9
.Ltmp278:
	cmp	r14, r8
	mov	#1, r12
	bic	r2, r12
	sub	r12, r9
.Ltmp279:
	sub	r14, r8
.Ltmp280:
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
.Ltmp281:
	.loc	4 0 44 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:44
	mov	r9, 20(r1)                      ; 2-byte Folded Spill
.Ltmp282:
	mov	r10, 18(r1)                     ; 2-byte Folded Spill
	.loc	4 315 42                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:42
	mov	r10, r11
	mov	#25609, r12
	mov	#4408, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
.Ltmp283:
	mov	r12, 54(r1)                     ; 2-byte Folded Spill
	mov	r13, 58(r1)                     ; 2-byte Folded Spill
	mov	r14, 62(r1)                     ; 2-byte Folded Spill
	mov	r15, 64(r1)                     ; 2-byte Folded Spill
	mov	52(r1), r13                     ; 2-byte Folded Reload
	.loc	4 309 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	cmp	r13, r7
	mov	r2, r12
	mov	r7, 90(r1)                      ; 2-byte Folded Spill
.Ltmp284:
	cmp	r13, r7
	jeq	.LBB0_68
.Ltmp285:
; %bb.67:                               ;   in Loop: Header=BB0_64 Depth=1
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r13
	bic	r12, r13
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
.Ltmp286:
.LBB0_68:                               ;   in Loop: Header=BB0_64 Depth=1
	mov	94(r1), r13                     ; 2-byte Folded Reload
	.loc	4 308 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:10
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
	.loc	4 308 21 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:21
	mov	78(r1), r8                      ; 2-byte Folded Reload
	mov	104(r1), r9                     ; 2-byte Folded Reload
	mov	r4, r10
	mov	r4, r11
	mov	r5, 104(r1)                     ; 2-byte Folded Spill
.Ltmp287:
	mov	r5, r12
	mov	r14, 78(r1)                     ; 2-byte Folded Spill
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp288:
	mov	r12, r5
.Ltmp289:
	mov	r13, r6
	mov	r14, r7
	mov	r15, 52(r1)                     ; 2-byte Folded Spill
	mov	92(r1), r13                     ; 2-byte Folded Reload
	.loc	4 308 28                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:28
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
	.loc	4 308 39                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:39
	mov	56(r1), r8                      ; 2-byte Folded Reload
	mov	60(r1), r9                      ; 2-byte Folded Reload
	mov	76(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	106(r1), r12                    ; 2-byte Folded Reload
	mov	r14, 76(r1)                     ; 2-byte Folded Spill
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp290:
	mov	r14, r10
	mov	r15, 56(r1)                     ; 2-byte Folded Spill
	.loc	4 308 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	add	r12, r5
.Ltmp291:
	cmp	r12, r5
	mov	#1, r15
	bic	r2, r15
	add	r13, r6
	add	r15, r6
.Ltmp292:
	cmp	r13, r6
	mov	r2, r12
	mov	r6, r4
.Ltmp293:
	cmp	r13, r6
	jeq	.LBB0_70
.Ltmp294:
; %bb.69:                               ;   in Loop: Header=BB0_64 Depth=1
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r15
	bic	r12, r15
.Ltmp295:
.LBB0_70:                               ;   in Loop: Header=BB0_64 Depth=1
	.loc	4 311 45 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:311:45
	mov	r5, r12
	mov	r4, r13
	mov	#27193, r14
	mov	r15, r6
	mov	#1622, r15
	call	#__mspabi_mpyl
.Ltmp296:
	.loc	4 303 13                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:13
	mov	94(r1), r14                     ; 2-byte Folded Reload
	mov	24(r1), r8                      ; 2-byte Folded Reload
	and	r8, r14
	.loc	4 303 24 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:24
	mov	92(r1), r15                     ; 2-byte Folded Reload
	mov	86(r1), r11                     ; 2-byte Folded Reload
	and	r11, r15
	.loc	4 303 19                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:19
	add	r14, r15
	.loc	4 303 13                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:13
	mov	104(r1), r14                    ; 2-byte Folded Reload
	and	r14, r8
	.loc	4 303 24                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:24
	mov	106(r1), r14                    ; 2-byte Folded Reload
	and	r14, r11
	.loc	4 303 19                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:19
	add	r11, r8
.Ltmp297:
	cmp	r11, r8
	mov	#1, r9
	bic	r2, r9
	add	r15, r9
.Ltmp298:
	.loc	4 308 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	add	r10, r7
	cmp	r10, r7
	mov	r2, 60(r1)                      ; 2-byte Folded Spill
	.loc	4 311 60                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:311:60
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
.Ltmp299:
	cmp	r14, r8
	mov	#1, r12
	bic	r2, r12
	sub	r12, r9
.Ltmp300:
	.loc	4 308 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	add	r7, r6
.Ltmp301:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r6, 86(r1)                      ; 2-byte Folded Spill
.Ltmp302:
	.loc	4 308 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	cmp	r7, r6
	mov	r2, 50(r1)                      ; 2-byte Folded Spill
	mov	68(r1), r13                     ; 2-byte Folded Reload
	mov	66(r1), r15                     ; 2-byte Folded Reload
	.loc	4 309 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	add	r15, r13
	mov	102(r1), r12                    ; 2-byte Folded Reload
	add	r13, r12
.Ltmp303:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
.Ltmp304:
	.loc	4 309 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	cmp	r13, r12
	mov	r2, 68(r1)                      ; 2-byte Folded Spill
	cmp	r15, r13
	mov	r2, 66(r1)                      ; 2-byte Folded Spill
	.loc	4 311 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:311:8
	sub	r14, r8
.Ltmp305:
	.loc	4 0 8 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	70(r1), r12                     ; 2-byte Folded Reload
	mov	54(r1), r13                     ; 2-byte Folded Reload
	.loc	4 315 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	add	r13, r12
	cmp	r13, r12
	mov	r2, r7
	.loc	4 314 44                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:44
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
	mov	r8, 24(r1)                      ; 2-byte Folded Spill
.Ltmp306:
	.loc	4 0 44 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:44
	mov	r9, 16(r1)                      ; 2-byte Folded Spill
.Ltmp307:
	mov	r10, 14(r1)                     ; 2-byte Folded Spill
	.loc	4 314 42                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:42
	mov	r10, r11
	mov	#25609, r12
	mov	#4408, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
.Ltmp308:
	.loc	4 314 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:8
	add	r12, r5
.Ltmp309:
	cmp	r12, r5
	mov	r4, r6
	mov	#1, r11
	bic	r2, r11
	add	r13, r6
	add	r11, r6
.Ltmp310:
	cmp	r13, r6
	mov	r2, r12
	cmp	r13, r6
	jeq	.LBB0_72
.Ltmp311:
; %bb.71:                               ;   in Loop: Header=BB0_64 Depth=1
	.loc	4 0 8                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	#1, r11
	bic	r12, r11
.Ltmp312:
.LBB0_72:                               ;   in Loop: Header=BB0_64 Depth=1
	.loc	4 315 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	mov	#1, r12
	bic	r7, r12
	mov	90(r1), r5                      ; 2-byte Folded Reload
.Ltmp313:
	.loc	4 0 8 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	58(r1), r10                     ; 2-byte Folded Reload
	.loc	4 315 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	add	r10, r5
	add	r12, r5
	cmp	r10, r5
	mov	r2, r13
	cmp	r10, r5
	jeq	.LBB0_74
.Ltmp314:
; %bb.73:                               ;   in Loop: Header=BB0_64 Depth=1
	.loc	4 0 8                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	#1, r12
	bic	r13, r12
.Ltmp315:
.LBB0_74:                               ;   in Loop: Header=BB0_64 Depth=1
	mov	56(r1), r4                      ; 2-byte Folded Reload
	mov	52(r1), r13                     ; 2-byte Folded Reload
	add	r13, r4
	mov	#1, r13
	mov	60(r1), r10                     ; 2-byte Folded Reload
	bic	r10, r13
	add	r4, r13
	mov	74(r1), r10                     ; 2-byte Folded Reload
	mov	72(r1), r9                      ; 2-byte Folded Reload
	add	r10, r9
	mov	#1, r10
	mov	66(r1), r8                      ; 2-byte Folded Reload
	bic	r8, r10
	add	r9, r10
	mov	#1, r9
	mov	68(r1), r8                      ; 2-byte Folded Reload
	bic	r8, r9
	add	r10, r9
.Ltmp316:
	mov	#1, r10
	mov	50(r1), r8                      ; 2-byte Folded Reload
	bic	r8, r10
	add	r13, r10
.Ltmp317:
	mov	102(r1), r7                     ; 2-byte Folded Reload
	mov	62(r1), r13                     ; 2-byte Folded Reload
	.loc	4 315 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	add	r13, r7
	cmp	r13, r7
	mov	r2, r13
	mov	64(r1), r4                      ; 2-byte Folded Reload
	add	r9, r4
	mov	86(r1), r9                      ; 2-byte Folded Reload
.Ltmp318:
	.loc	4 314 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:8
	add	r14, r9
	add	r9, r11
.Ltmp319:
	cmp	r14, r9
	mov	r2, r14
	cmp	r9, r11
	mov	r2, r9
	.loc	4 315 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	mov	#1, r8
	bic	r13, r8
	add	r4, r8
	.loc	4 314 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:8
	add	r10, r15
	mov	#1, r13
	bic	r14, r13
	add	r15, r13
	mov	#1, r10
.Ltmp320:
	bic	r9, r10
	add	r13, r10
.Ltmp321:
	.loc	4 315 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	add	r7, r12
	cmp	r7, r12
	mov	#1, r15
	bic	r2, r15
	add	r8, r15
	.loc	4 0 0 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:0
	mov	r10, r13
	add	r13, r13
	add	r13, r13
	mov	r11, r7
	swpb	r7
	mov.b	r7, r7
	clrc
	rrc	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	bis	r13, r7
.Ltmp322:
	mov	r15, r13
	add	r13, r13
	add	r13, r13
	mov	r12, r14
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	bis	r13, r14
.Ltmp323:
	mov	r14, 86(r1)                     ; 2-byte Folded Spill
.Ltmp324:
	add	r11, r11
	swpb	r6
	add	r11, r11
	mov.b	r6, r6
	clrc
	rrc	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	bis	r11, r6
.Ltmp325:
	add	r12, r12
	swpb	r5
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
.Ltmp326:
	mov	r5, 90(r1)                      ; 2-byte Folded Spill
.Ltmp327:
	swpb	r10
	sxt	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
.Ltmp328:
	mov	r10, r12
	rra	r12
.Ltmp329:
	swpb	r15
	sxt	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
.Ltmp330:
	mov	r15, 72(r1)                     ; 2-byte Folded Spill
.Ltmp331:
	mov	r15, r11
	rra	r11
.Ltmp332:
	mov	r6, r4
.Ltmp333:
	clr	r6
.Ltmp334:
.LBB0_75:                               ;   Parent Loop BB0_64 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	r11, 66(r1)                     ; 2-byte Folded Spill
.Ltmp335:
	mov	r12, 68(r1)                     ; 2-byte Folded Spill
.Ltmp336:
	mov	r10, 70(r1)                     ; 2-byte Folded Spill
.Ltmp337:
	mov	r1, r12
	add	#540, r12
.Ltmp338:
	.loc	4 320 14 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:320:14
	add	r6, r12
	mov	6(r12), r9
	mov	r9, r5
	swpb	r5
	sxt	r5
	rra	r5
	rra	r5
.Ltmp339:
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	mov	r12, 62(r1)                     ; 2-byte Folded Spill
	mov	4(r12), r8
	mov	r8, 40(r1)                      ; 2-byte Folded Spill
	mov	r9, 42(r1)                      ; 2-byte Folded Spill
	.loc	4 322 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:26
	mov	r5, r10
	mov	r5, r11
	mov	104(r1), r12                    ; 2-byte Folded Reload
	mov	94(r1), r13                     ; 2-byte Folded Reload
	mov	78(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp340:
	mov	r12, 50(r1)                     ; 2-byte Folded Spill
	mov	r13, 64(r1)                     ; 2-byte Folded Spill
	mov	r14, 58(r1)                     ; 2-byte Folded Spill
	mov	r15, 60(r1)                     ; 2-byte Folded Spill
	mov	r1, r12
	add	#468, r12
.Ltmp341:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r6, 102(r1)                     ; 2-byte Folded Spill
.Ltmp342:
	.loc	4 321 14 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:321:14
	add	r6, r12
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
	mov	r12, 54(r1)                     ; 2-byte Folded Spill
	mov	4(r12), r8
	mov	r8, 34(r1)                      ; 2-byte Folded Spill
	mov	r9, 38(r1)                      ; 2-byte Folded Spill
	.loc	4 322 44                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:44
	mov	r6, r10
	mov	r6, r11
	mov	106(r1), r12                    ; 2-byte Folded Reload
	mov	92(r1), r13                     ; 2-byte Folded Reload
	mov	76(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp343:
	mov	r14, 56(r1)                     ; 2-byte Folded Spill
	mov	r15, 52(r1)                     ; 2-byte Folded Spill
	mov	50(r1), r14                     ; 2-byte Folded Reload
	.loc	4 322 31 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	add	r14, r4
.Ltmp344:
	.loc	4 322 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:49
	add	r4, r12
	mov	r12, 74(r1)                     ; 2-byte Folded Spill
	cmp	r4, r12
	mov	r2, r12
	.loc	4 322 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	cmp	r14, r4
	mov	#1, r14
	bic	r2, r14
	mov	64(r1), r15                     ; 2-byte Folded Reload
	add	r15, r7
.Ltmp345:
	add	r14, r7
	cmp	r15, r7
	mov	r15, r11
	mov	r2, r15
	cmp	r11, r7
	jeq	.LBB0_77
.Ltmp346:
; %bb.76:                               ;   in Loop: Header=BB0_75 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r14
	bic	r15, r14
.Ltmp347:
.LBB0_77:                               ;   in Loop: Header=BB0_75 Depth=2
	mov	r14, 46(r1)                     ; 2-byte Folded Spill
	.loc	4 322 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:49
	mov	#1, r14
	bic	r12, r14
	add	r7, r13
	add	r14, r13
	cmp	r7, r13
	mov	r2, r12
	mov	r13, r4
	cmp	r7, r13
	jeq	.LBB0_79
.Ltmp348:
; %bb.78:                               ;   in Loop: Header=BB0_75 Depth=2
	.loc	4 0 49                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:49
	mov	#1, r14
	bic	r12, r14
.Ltmp349:
.LBB0_79:                               ;   in Loop: Header=BB0_75 Depth=2
	mov	r14, 50(r1)                     ; 2-byte Folded Spill
	mov	102(r1), r12                    ; 2-byte Folded Reload
	.loc	4 322 60                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:60
	mov	p521_const_modinfo_scalar+6(r12), r9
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
	mov	p521_const_modinfo_scalar+4(r12), r8
	mov	r8, 32(r1)                      ; 2-byte Folded Spill
	mov	r9, 28(r1)                      ; 2-byte Folded Spill
	.loc	4 322 82                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:82
	mov	r7, r10
	mov	r7, r11
	mov	24(r1), r12                     ; 2-byte Folded Reload
	mov	16(r1), r13                     ; 2-byte Folded Reload
	mov	14(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp350:
	mov	r14, 48(r1)                     ; 2-byte Folded Spill
	mov	r15, 44(r1)                     ; 2-byte Folded Spill
	mov	74(r1), r14                     ; 2-byte Folded Reload
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	add	r14, r12
.Ltmp351:
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	r12, 36(r1)                     ; 2-byte Folded Spill
.Ltmp352:
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	cmp	r14, r12
	mov	#1, r14
	bic	r2, r14
	add	r4, r13
	add	r14, r13
.Ltmp353:
	cmp	r4, r13
	mov	r2, r12
	mov	r13, 74(r1)                     ; 2-byte Folded Spill
.Ltmp354:
	cmp	r4, r13
	jeq	.LBB0_81
.Ltmp355:
; %bb.80:                               ;   in Loop: Header=BB0_75 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r14
	bic	r12, r14
.Ltmp356:
.LBB0_81:                               ;   in Loop: Header=BB0_75 Depth=2
	mov	r14, 64(r1)                     ; 2-byte Folded Spill
	.loc	4 323 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:26
	mov	40(r1), r8                      ; 2-byte Folded Reload
	mov	42(r1), r9                      ; 2-byte Folded Reload
	mov	r5, r10
	mov	r5, r11
	mov	100(r1), r12                    ; 2-byte Folded Reload
	mov	98(r1), r13                     ; 2-byte Folded Reload
	mov	82(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp357:
	mov	r12, 26(r1)                     ; 2-byte Folded Spill
	mov	r13, r4
	mov	r14, 30(r1)                     ; 2-byte Folded Spill
	mov	r15, 40(r1)                     ; 2-byte Folded Spill
	.loc	4 323 44 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:44
	mov	34(r1), r8                      ; 2-byte Folded Reload
	mov	38(r1), r9                      ; 2-byte Folded Reload
	mov	r6, r10
	mov	r6, r11
	mov	96(r1), r12                     ; 2-byte Folded Reload
	mov	88(r1), r13                     ; 2-byte Folded Reload
	mov	80(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp358:
	mov	r12, r5
	mov	r13, r6
	mov	r14, 42(r1)                     ; 2-byte Folded Spill
	mov	r15, 38(r1)                     ; 2-byte Folded Spill
	mov	90(r1), r13                     ; 2-byte Folded Reload
	mov	26(r1), r14                     ; 2-byte Folded Reload
	.loc	4 323 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	add	r14, r13
	.loc	4 323 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	add	r13, r5
	cmp	r13, r5
	mov	r2, r12
	.loc	4 323 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	cmp	r14, r13
	mov	#1, r15
	bic	r2, r15
	mov	86(r1), r14                     ; 2-byte Folded Reload
	add	r4, r14
	add	r15, r14
	cmp	r4, r14
	mov	r2, r13
	cmp	r4, r14
	jeq	.LBB0_83
.Ltmp359:
; %bb.82:                               ;   in Loop: Header=BB0_75 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r15
	bic	r13, r15
.Ltmp360:
.LBB0_83:                               ;   in Loop: Header=BB0_75 Depth=2
	mov	r15, 34(r1)                     ; 2-byte Folded Spill
	.loc	4 323 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	mov	#1, r13
	bic	r12, r13
	add	r14, r6
	add	r13, r6
	cmp	r14, r6
	mov	r2, r12
	cmp	r14, r6
	jeq	.LBB0_85
.Ltmp361:
; %bb.84:                               ;   in Loop: Header=BB0_75 Depth=2
	.loc	4 0 49                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:49
	mov	#1, r13
	bic	r12, r13
.Ltmp362:
.LBB0_85:                               ;   in Loop: Header=BB0_75 Depth=2
	mov	r13, 90(r1)                     ; 2-byte Folded Spill
	.loc	4 323 82                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:82
	mov	32(r1), r8                      ; 2-byte Folded Reload
	mov	28(r1), r9                      ; 2-byte Folded Reload
	mov	r7, r10
	mov	r7, r11
	mov	22(r1), r12                     ; 2-byte Folded Reload
	mov	20(r1), r13                     ; 2-byte Folded Reload
	mov	18(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp363:
	mov	r14, 86(r1)                     ; 2-byte Folded Spill
	mov	r15, 32(r1)                     ; 2-byte Folded Spill
	.loc	4 323 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:12
	add	r5, r12
.Ltmp364:
	cmp	r5, r12
	mov	r13, r5
	mov	#1, r13
	bic	r2, r13
	add	r6, r5
	add	r13, r5
.Ltmp365:
	cmp	r6, r5
	mov	r2, r11
	cmp	r6, r5
	jeq	.LBB0_87
.Ltmp366:
; %bb.86:                               ;   in Loop: Header=BB0_75 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r13
	bic	r11, r13
.Ltmp367:
.LBB0_87:                               ;   in Loop: Header=BB0_75 Depth=2
	mov	r13, 28(r1)                     ; 2-byte Folded Spill
	mov	62(r1), r10                     ; 2-byte Folded Reload
	.loc	4 324 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:324:21
	mov	36(r1), r14                     ; 2-byte Folded Reload
	mov	r14, 0(r10)
	mov	74(r1), r4                      ; 2-byte Folded Reload
	.loc	4 324 35 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:324:35
	mov	r4, r11
	and	#16383, r11
	.loc	4 324 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:324:21
	mov	r11, 2(r10)
	mov	54(r1), r15                     ; 2-byte Folded Reload
	.loc	4 325 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:325:21
	mov	r12, 0(r15)
.Ltmp368:
	.loc	4 325 35 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:325:35
	mov	r5, r12
.Ltmp369:
	and	#16383, r12
	.loc	4 325 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:325:21
	mov	r12, 2(r15)
	mov	70(r1), r10                     ; 2-byte Folded Reload
	mov	58(r1), r12                     ; 2-byte Folded Reload
	.loc	4 322 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	add	r12, r10
	cmp	r12, r10
	mov	r2, r11
	mov	68(r1), r12                     ; 2-byte Folded Reload
	mov	60(r1), r6                      ; 2-byte Folded Reload
	add	r12, r6
	mov	72(r1), r7                      ; 2-byte Folded Reload
	mov	30(r1), r12                     ; 2-byte Folded Reload
	.loc	4 323 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	add	r12, r7
	cmp	r12, r7
	mov	r2, r15
	mov	66(r1), r9                      ; 2-byte Folded Reload
	mov	40(r1), r14                     ; 2-byte Folded Reload
	add	r9, r14
	mov	46(r1), r9                      ; 2-byte Folded Reload
	.loc	4 322 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	add	r10, r9
	cmp	r10, r9
	mov	r2, r10
	mov	56(r1), r12                     ; 2-byte Folded Reload
	.loc	4 322 49 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:49
	add	r9, r12
	cmp	r9, r12
	mov	r2, r9
	.loc	4 322 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	mov	#1, r8
	bic	r11, r8
	add	r6, r8
	mov	#1, r11
	bic	r10, r11
	add	r8, r11
	.loc	4 322 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:49
	mov	52(r1), r10                     ; 2-byte Folded Reload
	add	r10, r11
	mov	#1, r10
	bic	r9, r10
	add	r11, r10
	mov	50(r1), r9                      ; 2-byte Folded Reload
	add	r12, r9
	cmp	r12, r9
	mov	#1, r11
	bic	r2, r11
	add	r10, r11
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	mov	44(r1), r12                     ; 2-byte Folded Reload
	add	r12, r11
	mov	48(r1), r6                      ; 2-byte Folded Reload
	add	r9, r6
	cmp	r9, r6
	mov	r2, r10
	mov	34(r1), r12                     ; 2-byte Folded Reload
	.loc	4 323 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	add	r7, r12
	cmp	r7, r12
	mov	r2, r9
	mov	42(r1), r13                     ; 2-byte Folded Reload
	.loc	4 323 49 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	add	r12, r13
	cmp	r12, r13
	mov	r2, r8
	.loc	4 323 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	mov	#1, r7
	bic	r15, r7
	add	r14, r7
	mov	#1, r12
	bic	r9, r12
	add	r7, r12
	.loc	4 323 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	mov	38(r1), r14                     ; 2-byte Folded Reload
	add	r14, r12
	.loc	4 322 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	mov	#1, r9
	bic	r10, r9
	add	r11, r9
	.loc	4 323 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	mov	#1, r11
	bic	r8, r11
	add	r12, r11
	mov	90(r1), r14                     ; 2-byte Folded Reload
	add	r13, r14
	cmp	r13, r14
	mov	#1, r12
	bic	r2, r12
	add	r11, r12
	mov	64(r1), r8                      ; 2-byte Folded Reload
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	add	r6, r8
.Ltmp370:
	cmp	r6, r8
	mov	#1, r10
	bic	r2, r10
	add	r9, r10
.Ltmp371:
	.loc	4 323 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:12
	mov	32(r1), r13                     ; 2-byte Folded Reload
	add	r13, r12
	mov	86(r1), r11                     ; 2-byte Folded Reload
	add	r14, r11
	cmp	r14, r11
	mov	#1, r15
	bic	r2, r15
	add	r12, r15
	mov	28(r1), r13                     ; 2-byte Folded Reload
	add	r11, r13
.Ltmp372:
	cmp	r11, r13
	mov	#1, r11
	bic	r2, r11
	add	r15, r11
.Ltmp373:
	.loc	4 0 0 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:0
	mov	r10, r12
	add	r12, r12
	add	r12, r12
	mov	r8, r7
	swpb	r7
	mov.b	r7, r7
	clrc
	rrc	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	bis	r12, r7
.Ltmp374:
	mov	r11, r12
	add	r12, r12
	add	r12, r12
	mov	r13, r14
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	bis	r12, r14
.Ltmp375:
	mov	r14, 86(r1)                     ; 2-byte Folded Spill
.Ltmp376:
	add	r8, r8
.Ltmp377:
	swpb	r4
	add	r8, r8
	mov.b	r4, r4
	clrc
	rrc	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	bis	r8, r4
.Ltmp378:
	add	r13, r13
	swpb	r5
	add	r13, r13
	mov.b	r5, r5
	clrc
	rrc	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	bis	r13, r5
.Ltmp379:
	mov	r5, 90(r1)                      ; 2-byte Folded Spill
.Ltmp380:
	swpb	r10
.Ltmp381:
	sxt	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
.Ltmp382:
	mov	r10, r12
	rra	r12
.Ltmp383:
	swpb	r11
	sxt	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
.Ltmp384:
	mov	r11, 72(r1)                     ; 2-byte Folded Spill
.Ltmp385:
	rra	r11
.Ltmp386:
	mov	102(r1), r6                     ; 2-byte Folded Reload
.Ltmp387:
	.loc	4 319 19 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:319:19
	add	#4, r6
.Ltmp388:
	.loc	4 319 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:319:5
	cmp	#68, r6
	jeq	.LBB0_88
	br	#.LBB0_75
.Ltmp389:
.LBB0_88:                               ;   in Loop: Header=BB0_64 Depth=1
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r7, 34(r1)                      ; 2-byte Folded Spill
	mov	r4, 74(r1)                      ; 2-byte Folded Spill
	mov	2(r1), r7                       ; 2-byte Folded Reload
.Ltmp390:
	.loc	4 377 23 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:23
	mov	r7, r4
	swpb	r4
	sxt	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	.loc	4 378 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:21
	mov	100(r1), r8                     ; 2-byte Folded Reload
	mov	98(r1), r9                      ; 2-byte Folded Reload
	mov	82(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	8(r1), r12                      ; 2-byte Folded Reload
.Ltmp391:
	mov	r7, r13
	mov	r4, r14
	mov	r4, r15
	call	#__mspabi_mpyll
.Ltmp392:
	mov	r12, r6
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
	mov	r14, 72(r1)                     ; 2-byte Folded Spill
	mov	r15, 70(r1)                     ; 2-byte Folded Spill
	mov	12(r1), r12                     ; 2-byte Folded Reload
.Ltmp393:
	.loc	4 377 41                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:41
	mov	r12, r5
	mov	r12, r13
.Ltmp394:
	swpb	r5
	sxt	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	.loc	4 378 39                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:39
	mov	96(r1), r8                      ; 2-byte Folded Reload
	mov	88(r1), r9                      ; 2-byte Folded Reload
	mov	80(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	10(r1), r12                     ; 2-byte Folded Reload
.Ltmp395:
	mov	r5, r14
	mov	r5, r15
	call	#__mspabi_mpyll
.Ltmp396:
	mov	r13, 62(r1)                     ; 2-byte Folded Spill
	mov	r14, 66(r1)                     ; 2-byte Folded Spill
	mov	r15, 68(r1)                     ; 2-byte Folded Spill
	.loc	4 378 26 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	add	r12, r6
	cmp	r12, r6
	mov	r2, 60(r1)                      ; 2-byte Folded Spill
	.loc	4 377 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:21
	mov	104(r1), r8                     ; 2-byte Folded Reload
	mov	94(r1), r9                      ; 2-byte Folded Reload
	mov	78(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	8(r1), r12                      ; 2-byte Folded Reload
	mov	r7, r13
	mov	r4, r14
	mov	r4, r15
	call	#__mspabi_mpyll
.Ltmp397:
	mov	r12, r6
	mov	r13, r7
.Ltmp398:
	mov	r14, r4
	mov	r15, 64(r1)                     ; 2-byte Folded Spill
	.loc	4 377 39 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:39
	mov	106(r1), r8                     ; 2-byte Folded Reload
	mov	92(r1), r9                      ; 2-byte Folded Reload
	mov	76(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	10(r1), r12                     ; 2-byte Folded Reload
	mov	12(r1), r13                     ; 2-byte Folded Reload
	mov	r5, r14
	mov	r5, r15
	call	#__mspabi_mpyll
.Ltmp399:
	.loc	4 0 39                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:39
	mov	r7, r8
	.loc	4 377 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:26
	add	r12, r6
.Ltmp400:
	cmp	r12, r6
	mov	#1, r11
	bic	r2, r11
	add	r13, r8
	add	r11, r8
.Ltmp401:
	cmp	r13, r8
	mov	r2, r12
	cmp	r13, r8
	jeq	.LBB0_90
.Ltmp402:
; %bb.89:                               ;   in Loop: Header=BB0_64 Depth=1
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r11
	bic	r12, r11
.Ltmp403:
.LBB0_90:                               ;   in Loop: Header=BB0_64 Depth=1
	.loc	4 378 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	mov	#1, r12
	mov	60(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r12
	mov	102(r1), r7                     ; 2-byte Folded Reload
	mov	62(r1), r10                     ; 2-byte Folded Reload
	add	r10, r7
	add	r12, r7
	cmp	r10, r7
	mov	r2, r13
	cmp	r10, r7
	jeq	.LBB0_92
.Ltmp404:
; %bb.91:                               ;   in Loop: Header=BB0_64 Depth=1
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r12
	bic	r13, r12
.Ltmp405:
.LBB0_92:                               ;   in Loop: Header=BB0_64 Depth=1
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	mov	70(r1), r13                     ; 2-byte Folded Reload
	mov	68(r1), r5                      ; 2-byte Folded Reload
	add	r13, r5
	mov	72(r1), r6                      ; 2-byte Folded Reload
.Ltmp406:
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	66(r1), r13                     ; 2-byte Folded Reload
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	add	r13, r6
	cmp	r13, r6
	mov	r2, r13
	.loc	4 377 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:26
	add	r14, r4
	add	r4, r11
.Ltmp407:
	cmp	r14, r4
	mov	r2, r14
	cmp	r4, r11
	mov	r2, r10
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	mov	#1, r9
	bic	r13, r9
	add	r5, r9
	.loc	4 377 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:26
	mov	64(r1), r13                     ; 2-byte Folded Reload
	add	r13, r15
	mov	#1, r13
	bic	r14, r13
	add	r15, r13
	mov	#1, r14
	bic	r10, r14
	add	r13, r14
.Ltmp408:
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	add	r6, r12
	cmp	r6, r12
	mov	#1, r4
	bic	r2, r4
	add	r9, r4
	.loc	4 0 0 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:0
	mov	r14, r13
	add	r13, r13
	add	r13, r13
	mov	r11, r10
	swpb	r10
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	bis	r13, r10
.Ltmp409:
	mov	r4, r13
	add	r13, r13
	add	r13, r13
	mov	r12, r5
	swpb	r5
	mov.b	r5, r5
	clrc
	rrc	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	bis	r13, r5
.Ltmp410:
	add	r11, r11
	swpb	r8
	add	r11, r11
	mov.b	r8, r8
	clrc
	rrc	r8
	rra	r8
	rra	r8
	rra	r8
	rra	r8
	rra	r8
	bis	r11, r8
.Ltmp411:
	add	r12, r12
	swpb	r7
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
.Ltmp412:
	.loc	4 330 35 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:330:35
	mov	90(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 536(r1)
.Ltmp413:
	.loc	4 329 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:329:35
	mov	74(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 608(r1)
	mov	r7, r15
	clr	r6
	.loc	4 330 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:330:35
	mov	86(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 538(r1)
	.loc	4 329 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:329:35
	mov	34(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 610(r1)
.Ltmp414:
	.loc	4 0 0 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:0
	swpb	r14
.Ltmp415:
	sxt	r14
.Ltmp416:
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
.Ltmp417:
	mov	r14, 90(r1)                     ; 2-byte Folded Spill
.Ltmp418:
	rra	r14
.Ltmp419:
	swpb	r4
	sxt	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
.Ltmp420:
	mov	r4, r12
	rra	r12
.Ltmp421:
.LBB0_93:                               ;   Parent Loop BB0_64 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	r12, 66(r1)                     ; 2-byte Folded Spill
.Ltmp422:
	mov	r14, 68(r1)                     ; 2-byte Folded Spill
.Ltmp423:
	mov	r8, 70(r1)                      ; 2-byte Folded Spill
.Ltmp424:
	mov	r10, 74(r1)                     ; 2-byte Folded Spill
.Ltmp425:
	mov	r1, r12
	add	#396, r12
.Ltmp426:
	.loc	4 383 14 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:383:14
	add	r6, r12
	mov	6(r12), r9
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
	mov	r12, 64(r1)                     ; 2-byte Folded Spill
	mov	4(r12), r8
	mov	r8, 44(r1)                      ; 2-byte Folded Spill
	mov	r9, 46(r1)                      ; 2-byte Folded Spill
	mov	r10, 50(r1)                     ; 2-byte Folded Spill
	.loc	4 386 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:26
	mov	r10, r11
	mov	100(r1), r12                    ; 2-byte Folded Reload
	mov	98(r1), r13                     ; 2-byte Folded Reload
	mov	82(r1), r14                     ; 2-byte Folded Reload
	mov	r15, r7
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp427:
	mov	r13, 52(r1)                     ; 2-byte Folded Spill
	mov	r14, 58(r1)                     ; 2-byte Folded Spill
	mov	r15, 62(r1)                     ; 2-byte Folded Spill
	mov	r1, r13
	add	#324, r13
.Ltmp428:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r6, 72(r1)                      ; 2-byte Folded Spill
.Ltmp429:
	.loc	4 384 14 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:384:14
	add	r6, r13
	mov	6(r13), r9
	mov	r9, r6
	swpb	r6
	sxt	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	add	r12, r7
	mov	r7, 102(r1)                     ; 2-byte Folded Spill
	cmp	r12, r7
	mov	r2, 38(r1)                      ; 2-byte Folded Spill
	.loc	4 384 14                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:384:14
	rra	r6
	mov	r13, 56(r1)                     ; 2-byte Folded Spill
	mov	4(r13), r8
	mov	r8, 40(r1)                      ; 2-byte Folded Spill
	mov	r9, 42(r1)                      ; 2-byte Folded Spill
	.loc	4 386 44                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:44
	mov	r6, r10
	mov	r6, r11
	mov	96(r1), r12                     ; 2-byte Folded Reload
	mov	88(r1), r13                     ; 2-byte Folded Reload
	mov	80(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp430:
	mov	r13, r7
	mov	r14, 54(r1)                     ; 2-byte Folded Spill
	mov	r15, 60(r1)                     ; 2-byte Folded Spill
	mov	52(r1), r15                     ; 2-byte Folded Reload
	mov	102(r1), r13                    ; 2-byte Folded Reload
	.loc	4 386 12 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r13, r12
.Ltmp431:
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	r12, 48(r1)                     ; 2-byte Folded Spill
.Ltmp432:
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	cmp	r13, r12
	mov	#1, r13
	bic	r2, r13
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	mov	#1, r14
	mov	38(r1), r12                     ; 2-byte Folded Reload
	bic	r12, r14
	add	r15, r5
.Ltmp433:
	add	r14, r5
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r5, r7
	add	r13, r7
.Ltmp434:
	cmp	r5, r7
	mov	r2, r12
	cmp	r5, r7
	jeq	.LBB0_95
.Ltmp435:
; %bb.94:                               ;   in Loop: Header=BB0_93 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r13
	bic	r12, r13
.Ltmp436:
.LBB0_95:                               ;   in Loop: Header=BB0_93 Depth=2
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	cmp	r15, r5
	mov	r2, r12
	cmp	r15, r5
	mov	94(r1), r13                     ; 2-byte Folded Reload
	jeq	.LBB0_97
.Ltmp437:
; %bb.96:                               ;   in Loop: Header=BB0_93 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r14
	bic	r12, r14
.Ltmp438:
.LBB0_97:                               ;   in Loop: Header=BB0_93 Depth=2
	mov	r14, 52(r1)                     ; 2-byte Folded Spill
	.loc	4 385 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:26
	mov	44(r1), r8                      ; 2-byte Folded Reload
	mov	46(r1), r9                      ; 2-byte Folded Reload
	mov	50(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	104(r1), r12                    ; 2-byte Folded Reload
	mov	78(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp439:
	mov	r12, 36(r1)                     ; 2-byte Folded Spill
	mov	r13, r5
	mov	r14, 38(r1)                     ; 2-byte Folded Spill
	mov	r15, 50(r1)                     ; 2-byte Folded Spill
	.loc	4 385 44 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:44
	mov	40(r1), r8                      ; 2-byte Folded Reload
	mov	42(r1), r9                      ; 2-byte Folded Reload
	mov	r6, r10
	mov	r6, r11
	mov	106(r1), r12                    ; 2-byte Folded Reload
	mov	92(r1), r13                     ; 2-byte Folded Reload
	mov	76(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp440:
	mov	r14, 46(r1)                     ; 2-byte Folded Spill
	mov	r15, 44(r1)                     ; 2-byte Folded Spill
	mov	70(r1), r11                     ; 2-byte Folded Reload
	mov	36(r1), r14                     ; 2-byte Folded Reload
	.loc	4 385 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	add	r14, r11
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	add	r11, r12
.Ltmp441:
	cmp	r11, r12
	mov	r2, r15
	.loc	4 385 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	cmp	r14, r11
	mov	#1, r10
	bic	r2, r10
	mov	74(r1), r9                      ; 2-byte Folded Reload
	add	r5, r9
	add	r10, r9
	cmp	r5, r9
	mov	r2, r11
	cmp	r5, r9
	jeq	.LBB0_99
.Ltmp442:
; %bb.98:                               ;   in Loop: Header=BB0_93 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r10
	bic	r11, r10
.Ltmp443:
.LBB0_99:                               ;   in Loop: Header=BB0_93 Depth=2
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	mov	#1, r8
	bic	r15, r8
	add	r9, r13
	add	r8, r13
.Ltmp444:
	cmp	r9, r13
	mov	r2, r15
	cmp	r9, r13
	jeq	.LBB0_101
.Ltmp445:
; %bb.100:                              ;   in Loop: Header=BB0_93 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r8
	bic	r15, r8
.Ltmp446:
.LBB0_101:                              ;   in Loop: Header=BB0_93 Depth=2
	mov	64(r1), r15                     ; 2-byte Folded Reload
	.loc	4 387 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:387:21
	mov	r12, 0(r15)
	.loc	4 387 35 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:387:35
	mov	r13, r12
.Ltmp447:
	and	#16383, r12
	.loc	4 387 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:387:21
	mov	r12, 2(r15)
	mov	56(r1), r15                     ; 2-byte Folded Reload
	.loc	4 388 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:388:21
	mov	48(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 0(r15)
.Ltmp448:
	.loc	4 388 35 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:388:35
	mov	r7, r12
	and	#16383, r12
	.loc	4 388 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:388:21
	mov	r12, 2(r15)
	mov	90(r1), r12                     ; 2-byte Folded Reload
	mov	38(r1), r14                     ; 2-byte Folded Reload
	.loc	4 385 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	add	r14, r12
	cmp	r14, r12
	mov	r2, r6
	mov	68(r1), r15                     ; 2-byte Folded Reload
	mov	50(r1), r14                     ; 2-byte Folded Reload
	add	r15, r14
	mov	58(r1), r15                     ; 2-byte Folded Reload
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	add	r15, r4
.Ltmp449:
	cmp	r15, r4
	mov	r2, r5
	mov	66(r1), r15                     ; 2-byte Folded Reload
	mov	62(r1), r11                     ; 2-byte Folded Reload
	add	r15, r11
	.loc	4 385 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	add	r12, r10
	cmp	r12, r10
	mov	r2, r12
	mov	52(r1), r15                     ; 2-byte Folded Reload
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	add	r4, r15
	cmp	r4, r15
	mov	r2, 90(r1)                      ; 2-byte Folded Spill
	mov	54(r1), r4                      ; 2-byte Folded Reload
	.loc	4 386 12 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r15, r4
	cmp	r15, r4
	mov	r2, 74(r1)                      ; 2-byte Folded Spill
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	mov	#1, r9
	bic	r5, r9
	add	r11, r9
	mov	102(r1), r15                    ; 2-byte Folded Reload
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r4, r15
.Ltmp450:
	cmp	r4, r15
	mov	r2, r5
	mov	46(r1), r11                     ; 2-byte Folded Reload
	.loc	4 385 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	add	r10, r11
	cmp	r10, r11
	mov	r2, r10
	.loc	4 385 31 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	mov	#1, r4
	bic	r6, r4
	add	r14, r4
	mov	#1, r6
	bic	r12, r6
	add	r4, r6
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	mov	44(r1), r12                     ; 2-byte Folded Reload
	add	r12, r6
	mov	#1, r12
	bic	r10, r12
	add	r6, r12
	add	r11, r8
.Ltmp451:
	cmp	r11, r8
	mov	#1, r6
	bic	r2, r6
	add	r12, r6
.Ltmp452:
	.loc	4 386 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	mov	#1, r12
	bic	r5, r12
	mov	#1, r14
	mov	74(r1), r11                     ; 2-byte Folded Reload
	bic	r11, r14
	.loc	4 386 31 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	mov	#1, r4
	mov	90(r1), r11                     ; 2-byte Folded Reload
	bic	r11, r4
	add	r9, r4
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	mov	60(r1), r11                     ; 2-byte Folded Reload
	add	r11, r4
	add	r14, r4
	add	r12, r4
.Ltmp453:
	.loc	4 0 0                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:0
	mov	r6, r12
	add	r12, r12
	add	r12, r12
	mov	r8, r10
	swpb	r10
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	bis	r12, r10
.Ltmp454:
	mov	r4, r12
	add	r12, r12
	add	r12, r12
	mov	r15, r5
	swpb	r5
	mov.b	r5, r5
	clrc
	rrc	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	bis	r12, r5
.Ltmp455:
	add	r8, r8
.Ltmp456:
	swpb	r13
	add	r8, r8
	mov.b	r13, r13
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	bis	r8, r13
.Ltmp457:
	add	r15, r15
	swpb	r7
	add	r15, r15
	mov.b	r7, r7
	clrc
	rrc	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	bis	r15, r7
.Ltmp458:
	swpb	r6
.Ltmp459:
	sxt	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
.Ltmp460:
	mov	r6, 90(r1)                      ; 2-byte Folded Spill
.Ltmp461:
	mov	r6, r14
	rra	r14
.Ltmp462:
	swpb	r4
	sxt	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
.Ltmp463:
	mov	r4, r12
	rra	r12
.Ltmp464:
	mov	72(r1), r6                      ; 2-byte Folded Reload
.Ltmp465:
	.loc	4 382 19 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:382:19
	add	#4, r6
.Ltmp466:
	.loc	4 382 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:382:5
	cmp	#68, r6
	mov	r13, r8
	mov	r7, r15
	jne	.LBB0_93
.Ltmp467:
; %bb.102:                              ;   in Loop: Header=BB0_64 Depth=1
	.loc	4 393 35 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:393:35
	mov	r7, 392(r1)
	mov	r5, 394(r1)
	.loc	4 392 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:392:35
	mov	r13, 464(r1)
	mov	r10, 466(r1)
.Ltmp468:
	.loc	4 0 35 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:35
	mov	6(r1), r12                      ; 2-byte Folded Reload
.Ltmp469:
	.loc	4 407 45 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:407:45
	inc	r12
.Ltmp470:
	.loc	4 407 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:407:5
	cmp	#43, r12
	mov	34(r1), r13                     ; 2-byte Folded Reload
.Ltmp471:
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r13, 24(r1)                     ; 2-byte Folded Spill
	mov	84(r1), r15                     ; 2-byte Folded Reload
.Ltmp472:
	mov	4(r1), r11                      ; 2-byte Folded Reload
.Ltmp473:
	mov	100(r1), r13                    ; 2-byte Folded Reload
	mov	98(r1), r14                     ; 2-byte Folded Reload
.Ltmp474:
	.loc	4 407 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:407:5
	jeq	.LBB0_103
	br	#.LBB0_64
.Ltmp475:
.LBB0_103:
	.loc	4 165 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:165:10
	mov	96(r1), r12                     ; 2-byte Folded Reload
.Ltmp476:
	mov	r12, 320(r1)
.Ltmp477:
	.loc	4 164 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:164:10
	mov	r13, 316(r1)
	.loc	4 163 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:163:10
	mov	106(r1), r12                    ; 2-byte Folded Reload
	mov	r12, 312(r1)
.Ltmp478:
	.loc	4 162 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:162:10
	mov	104(r1), r12                    ; 2-byte Folded Reload
	mov	r12, 308(r1)
	.loc	4 165 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:165:10
	mov	88(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 322(r1)
	.loc	4 164 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:164:10
	mov	r14, 318(r1)
	.loc	4 163 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:163:10
	mov	92(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 314(r1)
	.loc	4 162 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:162:10
	mov	94(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 310(r1)
.Ltmp479:
	.loc	4 0 10 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:10
	mov	r1, r12
	add	#620, r12
	mov	r1, r13
	add	#540, r13
.Ltmp480:
	.loc	4 75 52 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:75:52
	mov	#72, r14
	call	#memcpy
.Ltmp481:
	.loc	4 77 16                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:77:16
	mov	690(r1), r12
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
	mov	r12, 618(r1)
	mov	r12, 616(r1)
	clr	r12
.Ltmp482:
.LBB0_104:                              ; =>This Inner Loop Header: Depth=1
	.loc	4 78 79 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:79
	mov	616(r1), r13
	.loc	4 78 77 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	and	p521_const_modinfo_scalar(r12), r13
	mov	r1, r14
	add	#620, r14
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	add	r12, r14
	mov	0(r14), r15
	add	r15, r13
	cmp	r15, r13
	mov	r13, 0(r14)
	mov	#1, r13
	bic	r2, r13
	.loc	4 78 79                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:79
	mov	618(r1), r15
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	and	p521_const_modinfo_scalar+2(r12), r15
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	add	2(r14), r15
	add	r13, r15
	mov	r15, 2(r14)
.Ltmp483:
	.loc	4 78 19                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:19
	add	#4, r12
.Ltmp484:
	.loc	4 78 5                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:5
	cmp	#72, r12
	jne	.LBB0_104
.Ltmp485:
; %bb.105:
	.loc	4 80 25 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:80:25
	swpb	r10
.Ltmp486:
	sxt	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	.loc	4 80 18 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:80:18
	mov	r10, 614(r1)
	mov	r10, 612(r1)
	clr	r12
	.loc	4 82 19 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:82:19
	mov	614(r1), r13
.Ltmp487:
	mov	612(r1), r14
.Ltmp488:
.LBB0_106:                              ; =>This Inner Loop Header: Depth=1
	.loc	4 0 19 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:19
	mov	r1, r15
	add	#620, r15
.Ltmp489:
	.loc	4 83 55 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:55
	add	r12, r15
	.loc	4 83 60 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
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
.Ltmp490:
	.loc	4 83 19                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:19
	add	#4, r12
.Ltmp491:
	.loc	4 83 5                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:5
	cmp	#72, r12
	jne	.LBB0_106
.Ltmp492:
; %bb.107:
	.loc	4 86 21 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:21
	mov	622(r1), r12
	mov	620(r1), r15
	clr	r13
.Ltmp493:
.LBB0_108:                              ; =>This Inner Loop Header: Depth=1
	.loc	4 0 21 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:21
	mov	r1, r14
	add	#620, r14
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	add	r13, r14
	.loc	4 87 14 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	mov	r15, 0(r14)
	mov	r12, r15
	and	#16383, r15
	mov	r15, 2(r14)
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	.loc	4 86 18 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	4(r14), r11
	mov	r11, r15
	add	r12, r15
	cmp	r11, r15
	mov	#1, r11
	bic	r2, r11
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r12
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	6(r14), r12
	add	r11, r12
	mov	r15, 4(r14)
	mov	r12, 6(r14)
.Ltmp494:
	.loc	4 85 19 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:85:19
	add	#4, r13
.Ltmp495:
	.loc	4 85 5 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:85:5
	cmp	#68, r13
	jne	.LBB0_108
.Ltmp496:
; %bb.109:
	.loc	4 90 16 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:90:16
	mov	690(r1), r12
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
	mov	r12, 618(r1)
	mov	r12, 616(r1)
	clr	r12
.Ltmp497:
.LBB0_110:                              ; =>This Inner Loop Header: Depth=1
	.loc	4 91 79 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:79
	mov	616(r1), r13
	.loc	4 91 77 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	p521_const_modinfo_scalar(r12), r13
	mov	r1, r14
	add	#620, r14
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r12, r14
	mov	0(r14), r15
	add	r15, r13
	cmp	r15, r13
	mov	r13, 0(r14)
	mov	#1, r13
	bic	r2, r13
	.loc	4 91 79                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:79
	mov	618(r1), r15
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	p521_const_modinfo_scalar+2(r12), r15
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	2(r14), r15
	add	r13, r15
	mov	r15, 2(r14)
.Ltmp498:
	.loc	4 91 19                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:19
	add	#4, r12
.Ltmp499:
	.loc	4 91 5                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:5
	cmp	#72, r12
	jne	.LBB0_110
.Ltmp500:
; %bb.111:
	.loc	4 94 21 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:21
	mov	622(r1), r12
	mov	620(r1), r15
	clr	r13
.Ltmp501:
.LBB0_112:                              ; =>This Inner Loop Header: Depth=1
	.loc	4 0 21 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:21
	mov	r1, r14
	add	#620, r14
	.loc	4 94 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:26
	add	r13, r14
	.loc	4 95 14 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r15, 0(r14)
	mov	r12, r15
	and	#16383, r15
	mov	r15, 2(r14)
	.loc	4 94 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:26
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	.loc	4 94 18 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	mov	4(r14), r11
	mov	r11, r15
	add	r12, r15
	cmp	r11, r15
	mov	#1, r11
	bic	r2, r11
	.loc	4 94 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:26
	rra	r12
	.loc	4 94 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	6(r14), r12
	add	r11, r12
	mov	r15, 4(r14)
	mov	r12, 6(r14)
.Ltmp502:
	.loc	4 93 19 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:93:19
	add	#4, r13
.Ltmp503:
	.loc	4 93 5 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:93:5
	cmp	#68, r13
	jne	.LBB0_112
.Ltmp504:
; %bb.113:
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r1, r10
	add	#540, r10
	mov	r1, r9
	add	#620, r9
.Ltmp505:
	.loc	4 99 17 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:99:17
	mov	r10, r12
	mov	r9, r13
	mov	#72, r14
	call	#memcpy
.Ltmp506:
	.file	5 "/home/marian/.hermes/cache/scratch" "w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h" md5 0x758585dcf058aa8ac281948328308fb6
	.loc	5 254 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r9, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp507:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
	clr	r9
	mov	r1, r12
	add	#236, r12
.Ltmp508:
	.loc	4 431 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:431:10
	mov	r10, r13
	mov	#72, r14
	call	#memcpy
.Ltmp509:
	.loc	5 254 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp510:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp511:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#468, r10
.Ltmp512:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp513:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp514:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#396, r10
.Ltmp515:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp516:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp517:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#324, r10
.Ltmp518:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp519:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp520:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#308, r10
.Ltmp521:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#16, r14
	call	#memset
.Ltmp522:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
	clr	r10
	clr	r5
	clr	r6
	clr	r12
	clr	r14
	clr	r4
.Ltmp523:
.LBB0_114:                              ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_116 Depth 2
                                        ;       Child Loop BB0_118 Depth 3
                                        ;       Child Loop BB0_120 Depth 3
                                        ;       Child Loop BB0_122 Depth 3
                                        ;       Child Loop BB0_124 Depth 3
                                        ;       Child Loop BB0_126 Depth 3
                                        ;       Child Loop BB0_128 Depth 3
                                        ;       Child Loop BB0_130 Depth 3
                                        ;       Child Loop BB0_132 Depth 3
                                        ;       Child Loop BB0_134 Depth 3
                                        ;       Child Loop BB0_136 Depth 3
                                        ;       Child Loop BB0_138 Depth 3
                                        ;       Child Loop BB0_140 Depth 3
                                        ;       Child Loop BB0_142 Depth 3
                                        ;       Child Loop BB0_144 Depth 3
                                        ;     Child Loop BB0_151 Depth 2
                                        ;     Child Loop BB0_153 Depth 2
                                        ;     Child Loop BB0_155 Depth 2
                                        ;     Child Loop BB0_157 Depth 2
                                        ;     Child Loop BB0_159 Depth 2
                                        ;     Child Loop BB0_161 Depth 2
                                        ;     Child Loop BB0_163 Depth 2
                                        ;     Child Loop BB0_167 Depth 2
                                        ;     Child Loop BB0_169 Depth 2
                                        ;     Child Loop BB0_171 Depth 2
                                        ;     Child Loop BB0_173 Depth 2
                                        ;     Child Loop BB0_175 Depth 2
                                        ;     Child Loop BB0_177 Depth 2
                                        ;     Child Loop BB0_179 Depth 2
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r5, 96(r1)                      ; 2-byte Folded Spill
.Ltmp524:
	mov	r12, 76(r1)                     ; 2-byte Folded Spill
.Ltmp525:
	.loc	3 441 42 is_stmt 1              ; ./scalar_impl.h:441:42
	add	r12, r12
	add	r12, r12
	mov	r1, r13
	add	#236, r13
	add	r12, r13
.Ltmp526:
	mov	2(r13), r12
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
	mov	0(r13), r13
.Ltmp527:
	.loc	3 443 9                         ; ./scalar_impl.h:443:9
	cmp	#8, r14
	jge	.LBB0_149
.Ltmp528:
; %bb.115:                              ;   in Loop: Header=BB0_114 Depth=1
	mov	r14, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	mov	0(r1), r12                      ; 2-byte Folded Reload
	add	r12, r15
	mov	r15, 100(r1)                    ; 2-byte Folded Spill
	clr	r12
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
	mov	#30, r11
	mov	r9, 104(r1)                     ; 2-byte Folded Spill
.Ltmp529:
	.loc	3 0 9 is_stmt 0                 ; ./scalar_impl.h:0:9
	clr	r5
	mov	r14, r12
.Ltmp530:
.LBB0_116:                              ;   Parent Loop BB0_114 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB0_118 Depth 3
                                        ;       Child Loop BB0_120 Depth 3
                                        ;       Child Loop BB0_122 Depth 3
                                        ;       Child Loop BB0_124 Depth 3
                                        ;       Child Loop BB0_126 Depth 3
                                        ;       Child Loop BB0_128 Depth 3
                                        ;       Child Loop BB0_130 Depth 3
                                        ;       Child Loop BB0_132 Depth 3
                                        ;       Child Loop BB0_134 Depth 3
                                        ;       Child Loop BB0_136 Depth 3
                                        ;       Child Loop BB0_138 Depth 3
                                        ;       Child Loop BB0_140 Depth 3
                                        ;       Child Loop BB0_142 Depth 3
                                        ;       Child Loop BB0_144 Depth 3
	mov	r12, 90(r1)                     ; 2-byte Folded Spill
.Ltmp531:
	.loc	3 444 27 is_stmt 1              ; ./scalar_impl.h:444:27
	mov	#64, r14
	sub	r4, r14
.Ltmp532:
	.loc	3 445 17                        ; ./scalar_impl.h:445:17
	cmp	r14, r11
	mov	r11, 94(r1)                     ; 2-byte Folded Spill
.Ltmp533:
	mov	r10, 98(r1)                     ; 2-byte Folded Spill
.Ltmp534:
	mov	r6, 92(r1)                      ; 2-byte Folded Spill
.Ltmp535:
	jl	.LBB0_150
.Ltmp536:
; %bb.117:                              ;   in Loop: Header=BB0_116 Depth=2
	.loc	3 0 17 is_stmt 0                ; ./scalar_impl.h:0:17
	mov	104(r1), r12                    ; 2-byte Folded Reload
	mov	r12, 104(r1)                    ; 2-byte Folded Spill
.Ltmp537:
	.loc	3 446 54 is_stmt 1              ; ./scalar_impl.h:446:54
	clrc
	mov.b	r4, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r6
	sub.b	r12, r6
	mov	r13, r12
	mov.b	r12, 164(r1)
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	mov.b	r12, 140(r1)
	mov	106(r1), r13                    ; 2-byte Folded Reload
.Ltmp538:
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	mov.b	r13, 166(r1)
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	mov.b	r13, 142(r1)
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	swpb	r12
	mov.b	r12, 165(r1)
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	mov.b	r12, 141(r1)
	mov	r1, r12
	add	#156, r12
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	add	#8, r12
	sxt	r6
	add	r12, r6
	mov	102(r1), r9                     ; 2-byte Folded Reload
	mov.b	r9, 168(r1)
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	mov.b	r9, 144(r1)
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	swpb	r13
	mov.b	r13, 167(r1)
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	mov.b	r13, 143(r1)
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	mov.b	r5, 170(r1)
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	mov.b	r5, 146(r1)
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	swpb	r9
	mov.b	r9, 169(r1)
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	mov.b	r9, 145(r1)
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	swpb	r5
.Ltmp539:
	mov.b	r5, 171(r1)
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	mov.b	r5, 147(r1)
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	clr.b	163(r1)
	clr.b	162(r1)
	clr.b	161(r1)
	clr.b	160(r1)
	clr.b	159(r1)
	clr.b	158(r1)
	clr.b	157(r1)
	clr.b	156(r1)
	mov.b	3(r6), r12
	swpb	r12
	mov.b	2(r6), r15
	bis	r12, r15
.Ltmp540:
	.loc	3 0 54 is_stmt 0                ; ./scalar_impl.h:0:54
	mov	r14, 84(r1)                     ; 2-byte Folded Spill
.Ltmp541:
	.loc	3 448 19 is_stmt 1              ; ./scalar_impl.h:448:19
	mov.b	r14, r7
	clrc
	mov.b	r7, r8
	rrc.b	r8
	mov	r1, r5
	add	#140, r5
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	and.b	#7, r4
.Ltmp542:
	mov.b	#15, r12
	bic.b	r4, r12
	clrc
	mov	r15, r13
	rrc	r13
	cmp.b	#0, r12
	jeq	.LBB0_119
.Ltmp543:
.LBB0_118:                              ;   Parent Loop BB0_114 Depth=1
                                        ;     Parent Loop BB0_116 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r13
	sub.b	#1, r12
	jne	.LBB0_118
.Ltmp544:
.LBB0_119:                              ;   in Loop: Header=BB0_116 Depth=2
	.loc	3 0 54 is_stmt 0                ; ./scalar_impl.h:0:54
	mov	r13, 82(r1)                     ; 2-byte Folded Spill
	mov.b	5(r6), r12
	mov.b	4(r6), r13
	mov.b	1(r6), r14
	swpb	r14
	mov.b	0(r6), r10
	bis	r14, r10
.Ltmp545:
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	mov.b	r4, r9
	xor.b	#15, r9
	clrc
	mov	r10, r11
	rrc	r11
	cmp.b	#0, r9
	mov.b	r9, r14
	jeq	.LBB0_121
.Ltmp546:
.LBB0_120:                              ;   Parent Loop BB0_114 Depth=1
                                        ;     Parent Loop BB0_116 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r11
	sub.b	#1, r14
	jne	.LBB0_120
.Ltmp547:
.LBB0_121:                              ;   in Loop: Header=BB0_116 Depth=2
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	swpb	r12
	bis	r13, r12
.Ltmp548:
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	clrc
	mov	r12, r13
	rrc	r13
	cmp.b	#0, r9
	jeq	.LBB0_123
.Ltmp549:
.LBB0_122:                              ;   Parent Loop BB0_114 Depth=1
                                        ;     Parent Loop BB0_116 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r13
	sub.b	#1, r9
	jne	.LBB0_122
.Ltmp550:
.LBB0_123:                              ;   in Loop: Header=BB0_116 Depth=2
	mov.b	6(r6), r14
	mov.b	7(r6), r6
	swpb	r6
	bis	r14, r6
	cmp.b	#0, r4
	mov.b	r4, r14
	jeq	.LBB0_125
.Ltmp551:
.LBB0_124:                              ;   Parent Loop BB0_114 Depth=1
                                        ;     Parent Loop BB0_116 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r6, r6
	sub.b	#1, r14
	jne	.LBB0_124
.Ltmp552:
.LBB0_125:                              ;   in Loop: Header=BB0_116 Depth=2
	cmp.b	#0, r4
	mov.b	r4, r14
	jeq	.LBB0_127
.Ltmp553:
.LBB0_126:                              ;   Parent Loop BB0_114 Depth=1
                                        ;     Parent Loop BB0_116 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r12, r12
	sub.b	#1, r14
	jne	.LBB0_126
.Ltmp554:
.LBB0_127:                              ;   in Loop: Header=BB0_116 Depth=2
	cmp.b	#0, r4
	mov	r4, r9
	mov.b	r4, r14
	jeq	.LBB0_129
.Ltmp555:
.LBB0_128:                              ;   Parent Loop BB0_114 Depth=1
                                        ;     Parent Loop BB0_116 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r15, r15
	sub.b	#1, r14
	jne	.LBB0_128
.Ltmp556:
.LBB0_129:                              ;   in Loop: Header=BB0_116 Depth=2
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	rra.b	r8
	rra.b	r8
	and.b	#7, r8
	add	r8, r5
	.loc	3 448 19 is_stmt 1              ; ./scalar_impl.h:448:19
	clr.b	155(r1)
	clr.b	154(r1)
	clr.b	153(r1)
	clr.b	152(r1)
	clr.b	151(r1)
	clr.b	150(r1)
	clr.b	149(r1)
	clr.b	148(r1)
	mov.b	3(r5), r8
	mov.b	2(r5), r14
	mov	r14, 106(r1)                    ; 2-byte Folded Spill
	mov.b	5(r5), r4
	mov.b	4(r5), r14
.Ltmp557:
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	cmp.b	#0, r9
	jeq	.LBB0_131
.Ltmp558:
.LBB0_130:                              ;   Parent Loop BB0_114 Depth=1
                                        ;     Parent Loop BB0_116 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r10, r10
	sub.b	#1, r9
	jne	.LBB0_130
.Ltmp559:
.LBB0_131:                              ;   in Loop: Header=BB0_116 Depth=2
	.loc	3 0 0 is_stmt 0                 ; ./scalar_impl.h:0:0
	swpb	r4
	bis	r14, r4
.Ltmp560:
	.loc	3 448 19 is_stmt 1              ; ./scalar_impl.h:448:19
	mov.b	7(r5), r14
	mov	r14, 88(r1)                     ; 2-byte Folded Spill
	mov.b	6(r5), r14
	mov	r14, 78(r1)                     ; 2-byte Folded Spill
	mov.b	0(r5), r14
	mov	r14, 80(r1)                     ; 2-byte Folded Spill
	mov.b	1(r5), r14
	mov	r14, 86(r1)                     ; 2-byte Folded Spill
	and.b	#7, r7
	mov.b	#15, r14
	bic.b	r7, r14
	mov	r4, 102(r1)                     ; 2-byte Folded Spill
	add	r4, r4
	cmp.b	#0, r14
	jeq	.LBB0_133
.Ltmp561:
.LBB0_132:                              ;   Parent Loop BB0_114 Depth=1
                                        ;     Parent Loop BB0_116 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r4, r4
	sub.b	#1, r14
	jne	.LBB0_132
.Ltmp562:
.LBB0_133:                              ;   in Loop: Header=BB0_116 Depth=2
	.loc	3 0 0 is_stmt 0                 ; ./scalar_impl.h:0:0
	swpb	r8
	mov	106(r1), r14                    ; 2-byte Folded Reload
	bis	r14, r8
.Ltmp563:
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	mov.b	r7, r14
	xor.b	#15, r14
	mov	r8, 106(r1)                     ; 2-byte Folded Spill
	add	r8, r8
	cmp.b	#0, r14
	mov.b	r14, r9
	jeq	.LBB0_135
.Ltmp564:
.LBB0_134:                              ;   Parent Loop BB0_114 Depth=1
                                        ;     Parent Loop BB0_116 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r8, r8
	sub.b	#1, r9
	jne	.LBB0_134
.Ltmp565:
.LBB0_135:                              ;   in Loop: Header=BB0_116 Depth=2
	.loc	3 0 19                          ; ./scalar_impl.h:0:19
	mov	88(r1), r9                      ; 2-byte Folded Reload
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	swpb	r9
	mov	78(r1), r5                      ; 2-byte Folded Reload
	bis	r5, r9
	mov	r9, r5
	add	r9, r9
	cmp.b	#0, r14
	jeq	.LBB0_137
.Ltmp566:
.LBB0_136:                              ;   Parent Loop BB0_114 Depth=1
                                        ;     Parent Loop BB0_116 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r9, r9
	sub.b	#1, r14
	jne	.LBB0_136
.Ltmp567:
.LBB0_137:                              ;   in Loop: Header=BB0_116 Depth=2
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	bis	r13, r6
	mov	82(r1), r13                     ; 2-byte Folded Reload
	bis	r13, r12
	bis	r11, r15
	mov	98(r1), r13                     ; 2-byte Folded Reload
	bis	r13, r15
.Ltmp568:
	mov	96(r1), r13                     ; 2-byte Folded Reload
	bis	r13, r12
.Ltmp569:
	mov	92(r1), r13                     ; 2-byte Folded Reload
	bis	r13, r6
.Ltmp570:
	.loc	3 446 21 is_stmt 1              ; ./scalar_impl.h:446:21
	mov	104(r1), r13                    ; 2-byte Folded Reload
	bis	r13, r10
.Ltmp571:
	.loc	3 0 21 is_stmt 0                ; ./scalar_impl.h:0:21
	mov	100(r1), r13                    ; 2-byte Folded Reload
	.loc	3 447 27 is_stmt 1              ; ./scalar_impl.h:447:27
	mov	r10, 0(r13)
	mov	r6, 6(r13)
	mov	r12, 4(r13)
	mov	r15, 2(r13)
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	cmp.b	#0, r7
	mov.b	r7, r12
.Ltmp572:
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	mov	102(r1), r14                    ; 2-byte Folded Reload
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	jeq	.LBB0_139
.Ltmp573:
.LBB0_138:                              ;   Parent Loop BB0_114 Depth=1
                                        ;     Parent Loop BB0_116 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r14
	sub.b	#1, r12
	jne	.LBB0_138
.Ltmp574:
.LBB0_139:                              ;   in Loop: Header=BB0_116 Depth=2
	cmp.b	#0, r7
	mov.b	r7, r12
	mov	94(r1), r11                     ; 2-byte Folded Reload
	mov	86(r1), r15                     ; 2-byte Folded Reload
.Ltmp575:
	jeq	.LBB0_141
.Ltmp576:
.LBB0_140:                              ;   Parent Loop BB0_114 Depth=1
                                        ;     Parent Loop BB0_116 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	mov	106(r1), r13                    ; 2-byte Folded Reload
	rrc	r13
	mov	r13, 106(r1)                    ; 2-byte Folded Spill
	sub.b	#1, r12
	jne	.LBB0_140
.Ltmp577:
.LBB0_141:                              ;   in Loop: Header=BB0_116 Depth=2
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	swpb	r15
	mov	80(r1), r12                     ; 2-byte Folded Reload
	bis	r12, r15
.Ltmp578:
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	cmp.b	#0, r7
	mov.b	r7, r12
	jeq	.LBB0_143
.Ltmp579:
.LBB0_142:                              ;   Parent Loop BB0_114 Depth=1
                                        ;     Parent Loop BB0_116 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r15
	sub.b	#1, r12
	jne	.LBB0_142
.Ltmp580:
.LBB0_143:                              ;   in Loop: Header=BB0_116 Depth=2
	cmp.b	#0, r7
	jeq	.LBB0_145
.Ltmp581:
.LBB0_144:                              ;   Parent Loop BB0_114 Depth=1
                                        ;     Parent Loop BB0_116 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r5
	sub.b	#1, r7
	jne	.LBB0_144
.Ltmp582:
.LBB0_145:                              ;   in Loop: Header=BB0_116 Depth=2
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	mov	84(r1), r12                     ; 2-byte Folded Reload
	sub	r12, r11
.Ltmp583:
	clr	r12
	mov	r12, 104(r1)                    ; 2-byte Folded Spill
	mov	#1, r13
.Ltmp584:
	.loc	3 443 21 is_stmt 1              ; ./scalar_impl.h:443:21
	cmp	#1, r11
	mov	90(r1), r12                     ; 2-byte Folded Reload
	jge	.LBB0_147
.Ltmp585:
; %bb.146:                              ;   in Loop: Header=BB0_116 Depth=2
	.loc	3 0 21 is_stmt 0                ; ./scalar_impl.h:0:21
	clr	r13
.Ltmp586:
.LBB0_147:                              ;   in Loop: Header=BB0_116 Depth=2
	mov	r13, 88(r1)                     ; 2-byte Folded Spill
	bis	r9, r14
.Ltmp587:
	mov	r14, 102(r1)                    ; 2-byte Folded Spill
.Ltmp588:
	mov	106(r1), r13                    ; 2-byte Folded Reload
	bis	r4, r13
.Ltmp589:
	mov	r13, 106(r1)                    ; 2-byte Folded Spill
.Ltmp590:
	bis	r8, r15
.Ltmp591:
	mov	r15, r13
.Ltmp592:
	.loc	3 447 23 is_stmt 1              ; ./scalar_impl.h:447:23
	mov	r12, r14
	inc	r14
.Ltmp593:
	.loc	3 443 9                         ; ./scalar_impl.h:443:9
	cmp	#1, r11
	jl	.LBB0_165
.Ltmp594:
; %bb.148:                              ;   in Loop: Header=BB0_116 Depth=2
	mov	100(r1), r15                    ; 2-byte Folded Reload
	add	#8, r15
	mov	r15, 100(r1)                    ; 2-byte Folded Spill
	cmp	#7, r12
	clr	r10
	clr	r12
	mov	r12, 96(r1)                     ; 2-byte Folded Spill
	clr	r6
	mov	r14, r12
	clr	r4
	clr	r9
	clr	r8
	clr	r15
	clr	r7
	jl	.LBB0_116
	jmp	.LBB0_166
.Ltmp595:
.LBB0_149:                              ;   in Loop: Header=BB0_114 Depth=1
	.loc	3 0 9 is_stmt 0                 ; ./scalar_impl.h:0:9
	mov.b	#1, r12
	mov	r12, 88(r1)                     ; 2-byte Folded Spill
	mov	#30, r11
	mov	r4, 104(r1)                     ; 2-byte Folded Spill
.Ltmp596:
	clr	r12
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
	clr	r5
	mov	r10, r8
	mov	96(r1), r15                     ; 2-byte Folded Reload
	mov	r6, r7
	jmp	.LBB0_166
.Ltmp597:
.LBB0_150:                              ;   in Loop: Header=BB0_114 Depth=1
	mov	104(r1), r12                    ; 2-byte Folded Reload
	mov	r12, 104(r1)                    ; 2-byte Folded Spill
	mov	r13, r12
.Ltmp598:
	.loc	3 453 26 is_stmt 1              ; ./scalar_impl.h:453:26
	mov.b	r12, 132(r1)
	mov	106(r1), r15                    ; 2-byte Folded Reload
	mov.b	r15, 134(r1)
	swpb	r12
	mov.b	r12, 133(r1)
	mov	102(r1), r14                    ; 2-byte Folded Reload
.Ltmp599:
	mov.b	r14, 136(r1)
	mov	r15, r12
	swpb	r12
	mov.b	r12, 135(r1)
	mov.b	r5, 138(r1)
	mov	r14, r12
	swpb	r12
	mov.b	r12, 137(r1)
	mov	r5, r12
	swpb	r12
	mov.b	r12, 139(r1)
.Ltmp600:
	clrc
	mov.b	r4, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r15
	sub.b	r12, r15
	mov	r1, r12
	add	#124, r12
	add	#8, r12
	sxt	r15
	add	r12, r15
	clr.b	131(r1)
	clr.b	130(r1)
	clr.b	129(r1)
	clr.b	128(r1)
	clr.b	127(r1)
	clr.b	126(r1)
	clr.b	125(r1)
	clr.b	124(r1)
	mov.b	3(r15), r12
	swpb	r12
	mov.b	2(r15), r11
	bis	r12, r11
	mov	r4, 100(r1)                     ; 2-byte Folded Spill
	mov.b	r4, r14
	mov	r11, r4
	and.b	#7, r14
	mov.b	#15, r11
	bic.b	r14, r11
	clrc
	mov	r4, r12
	rrc	r12
	cmp.b	#0, r11
	jeq	.LBB0_152
.Ltmp601:
.LBB0_151:                              ;   Parent Loop BB0_114 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r12
	sub.b	#1, r11
	jne	.LBB0_151
.Ltmp602:
.LBB0_152:                              ;   in Loop: Header=BB0_114 Depth=1
	mov.b	7(r15), r10
	mov.b	6(r15), r11
	mov	r11, 86(r1)                     ; 2-byte Folded Spill
	mov.b	1(r15), r9
	mov.b	0(r15), r8
	mov.b	4(r15), r11
	mov.b	5(r15), r15
	swpb	r15
	bis	r11, r15
	mov.b	r14, r6
	xor.b	#15, r6
	clrc
	mov	r15, r11
	rrc	r11
	cmp.b	#0, r6
	mov.b	r6, r7
	jeq	.LBB0_154
.Ltmp603:
.LBB0_153:                              ;   Parent Loop BB0_114 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r11
	sub.b	#1, r7
	jne	.LBB0_153
.Ltmp604:
.LBB0_154:                              ;   in Loop: Header=BB0_114 Depth=1
	swpb	r9
	bis	r8, r9
	clrc
	mov	r9, r8
	rrc	r8
	cmp.b	#0, r6
	jeq	.LBB0_156
.Ltmp605:
.LBB0_155:                              ;   Parent Loop BB0_114 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r8
	sub.b	#1, r6
	jne	.LBB0_155
.Ltmp606:
.LBB0_156:                              ;   in Loop: Header=BB0_114 Depth=1
	cmp.b	#0, r14
	mov.b	r14, r7
	jeq	.LBB0_158
.Ltmp607:
.LBB0_157:                              ;   Parent Loop BB0_114 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r4, r4
	sub.b	#1, r7
	jne	.LBB0_157
.Ltmp608:
.LBB0_158:                              ;   in Loop: Header=BB0_114 Depth=1
	cmp.b	#0, r14
	mov.b	r14, r7
	clr.b	r6
	mov	r6, 88(r1)                      ; 2-byte Folded Spill
	jeq	.LBB0_160
.Ltmp609:
.LBB0_159:                              ;   Parent Loop BB0_114 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r15, r15
	sub.b	#1, r7
	jne	.LBB0_159
.Ltmp610:
.LBB0_160:                              ;   in Loop: Header=BB0_114 Depth=1
	.loc	3 0 26 is_stmt 0                ; ./scalar_impl.h:0:26
	mov	r10, r7
	.loc	3 453 26                        ; ./scalar_impl.h:453:26
	swpb	r7
	mov	86(r1), r10                     ; 2-byte Folded Reload
	bis	r10, r7
	cmp.b	#0, r14
	mov.b	r14, r10
	jeq	.LBB0_162
.Ltmp611:
.LBB0_161:                              ;   Parent Loop BB0_114 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r7, r7
	sub.b	#1, r10
	jne	.LBB0_161
.Ltmp612:
.LBB0_162:                              ;   in Loop: Header=BB0_114 Depth=1
	cmp.b	#0, r14
	mov	92(r1), r10                     ; 2-byte Folded Reload
	jeq	.LBB0_164
.Ltmp613:
.LBB0_163:                              ;   Parent Loop BB0_114 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r9, r9
	sub.b	#1, r14
	jne	.LBB0_163
.Ltmp614:
.LBB0_164:                              ;   in Loop: Header=BB0_114 Depth=1
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	mov	94(r1), r14                     ; 2-byte Folded Reload
	mov	100(r1), r6                     ; 2-byte Folded Reload
	add	r14, r6
.Ltmp615:
	.loc	3 453 0                         ; ./scalar_impl.h:453:0
	bis	r8, r4
	bis	r12, r15
	bis	r11, r7
	.loc	3 453 21                        ; ./scalar_impl.h:453:21
	bis	r10, r7
.Ltmp616:
	mov	96(r1), r12                     ; 2-byte Folded Reload
	bis	r12, r15
.Ltmp617:
	mov	98(r1), r12                     ; 2-byte Folded Reload
	bis	r12, r4
.Ltmp618:
	mov	104(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r9
.Ltmp619:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	clr	r11
.Ltmp620:
	mov	r6, 104(r1)                     ; 2-byte Folded Spill
.Ltmp621:
	mov	90(r1), r14                     ; 2-byte Folded Reload
.Ltmp622:
	mov	r4, r8
.Ltmp623:
	jmp	.LBB0_166
.Ltmp624:
.LBB0_165:                              ;   in Loop: Header=BB0_114 Depth=1
	clr	r9
	clr	r8
	clr	r15
	clr	r7
.Ltmp625:
.LBB0_166:                              ;   in Loop: Header=BB0_114 Depth=1
	mov	r7, 86(r1)                      ; 2-byte Folded Spill
	mov	r9, 90(r1)                      ; 2-byte Folded Spill
	mov	r8, 100(r1)                     ; 2-byte Folded Spill
	mov	88(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 88(r1)                     ; 2-byte Folded Spill
	mov	r11, 94(r1)                     ; 2-byte Folded Spill
.Ltmp626:
	.loc	3 458 20 is_stmt 1              ; ./scalar_impl.h:458:20
	clrc
	mov	104(r1), r10                    ; 2-byte Folded Reload
	mov.b	r10, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r6
	sub.b	r12, r6
	.loc	3 458 15 is_stmt 0              ; ./scalar_impl.h:458:15
	cmp	#8, r14
	mov	r2, r11
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	mov.b	r13, 116(r1)
	mov	106(r1), r12                    ; 2-byte Folded Reload
	mov.b	r12, 118(r1)
	swpb	r13
.Ltmp627:
	mov.b	r13, 117(r1)
	mov	102(r1), r9                     ; 2-byte Folded Reload
	mov.b	r9, 120(r1)
	swpb	r12
	mov.b	r12, 119(r1)
	mov.b	r5, 122(r1)
	swpb	r9
	mov.b	r9, 121(r1)
	swpb	r5
	mov.b	r5, 123(r1)
	mov	r1, r12
	add	#108, r12
	add	#8, r12
	sxt	r6
	add	r12, r6
	clr.b	115(r1)
	clr.b	114(r1)
	clr.b	113(r1)
	clr.b	112(r1)
	clr.b	111(r1)
	clr.b	110(r1)
	clr.b	109(r1)
	clr.b	108(r1)
	mov.b	5(r6), r7
	mov.b	4(r6), r13
	mov.b	1(r6), r9
	mov.b	0(r6), r8
	mov.b	3(r6), r12
	swpb	r12
	mov.b	2(r6), r4
	bis	r12, r4
	mov	r10, 104(r1)                    ; 2-byte Folded Spill
                                        ; kill: def $r10b killed $r10b killed $r10
	and.b	#7, r10
	mov.b	#15, r5
	bic.b	r10, r5
	clrc
	mov	r4, 98(r1)                      ; 2-byte Folded Spill
	mov	r4, r12
	rrc	r12
	cmp.b	#0, r5
	jeq	.LBB0_168
.Ltmp628:
.LBB0_167:                              ;   Parent Loop BB0_114 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r12
	sub.b	#1, r5
	jne	.LBB0_167
.Ltmp629:
.LBB0_168:                              ;   in Loop: Header=BB0_114 Depth=1
	swpb	r9
	bis	r8, r9
	mov.b	r10, r5
	xor.b	#15, r5
	clrc
	mov	r9, r8
	rrc	r8
	cmp.b	#0, r5
	mov.b	r5, r4
	jeq	.LBB0_170
.Ltmp630:
.LBB0_169:                              ;   Parent Loop BB0_114 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r8
	sub.b	#1, r4
	jne	.LBB0_169
.Ltmp631:
.LBB0_170:                              ;   in Loop: Header=BB0_114 Depth=1
	swpb	r7
	bis	r13, r7
	clrc
	mov	r7, 96(r1)                      ; 2-byte Folded Spill
	rrc	r7
	cmp.b	#0, r5
	jeq	.LBB0_172
.Ltmp632:
.LBB0_171:                              ;   Parent Loop BB0_114 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r7
	sub.b	#1, r5
	jne	.LBB0_171
.Ltmp633:
.LBB0_172:                              ;   in Loop: Header=BB0_114 Depth=1
	mov.b	6(r6), r5
	mov.b	7(r6), r4
	swpb	r4
	bis	r5, r4
	cmp.b	#0, r10
	mov.b	r10, r6
	jeq	.LBB0_174
.Ltmp634:
.LBB0_173:                              ;   Parent Loop BB0_114 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r4, r4
	sub.b	#1, r6
	jne	.LBB0_173
.Ltmp635:
.LBB0_174:                              ;   in Loop: Header=BB0_114 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	r4, 92(r1)                      ; 2-byte Folded Spill
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	cmp.b	#0, r10
	mov.b	r10, r6
	mov	96(r1), r5                      ; 2-byte Folded Reload
	jeq	.LBB0_176
.Ltmp636:
.LBB0_175:                              ;   Parent Loop BB0_114 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r5, r5
	sub.b	#1, r6
	jne	.LBB0_175
.Ltmp637:
.LBB0_176:                              ;   in Loop: Header=BB0_114 Depth=1
	cmp.b	#0, r10
	mov.b	r10, r6
	jeq	.LBB0_178
.Ltmp638:
.LBB0_177:                              ;   Parent Loop BB0_114 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	98(r1), r4                      ; 2-byte Folded Reload
	add	r4, r4
	mov	r4, 98(r1)                      ; 2-byte Folded Spill
	sub.b	#1, r6
	jne	.LBB0_177
.Ltmp639:
.LBB0_178:                              ;   in Loop: Header=BB0_114 Depth=1
	cmp.b	#0, r10
	jeq	.LBB0_180
.Ltmp640:
.LBB0_179:                              ;   Parent Loop BB0_114 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r9, r9
	sub.b	#1, r10
	jne	.LBB0_179
.Ltmp641:
.LBB0_180:                              ;   in Loop: Header=BB0_114 Depth=1
	.loc	3 458 0                         ; ./scalar_impl.h:458:0
	rra	r11
	and	#1, r11
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	mov	88(r1), r13                     ; 2-byte Folded Reload
	and.b	r13, r11
	tst	r11
	mov	94(r1), r4                      ; 2-byte Folded Reload
	jne	.LBB0_182
.Ltmp642:
; %bb.181:                              ;   in Loop: Header=BB0_114 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r4
.Ltmp643:
.LBB0_182:                              ;   in Loop: Header=BB0_114 Depth=1
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r11
	mov	104(r1), r13                    ; 2-byte Folded Reload
	jne	.LBB0_184
.Ltmp644:
; %bb.183:                              ;   in Loop: Header=BB0_114 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r10
	jmp	.LBB0_185
.Ltmp645:
.LBB0_184:                              ;   in Loop: Header=BB0_114 Depth=1
	mov	98(r1), r10                     ; 2-byte Folded Reload
	bis	r8, r10
.Ltmp646:
.LBB0_185:                              ;   in Loop: Header=BB0_114 Depth=1
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r11
	jne	.LBB0_187
.Ltmp647:
; %bb.186:                              ;   in Loop: Header=BB0_114 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r5
	jmp	.LBB0_188
.Ltmp648:
.LBB0_187:                              ;   in Loop: Header=BB0_114 Depth=1
	bis	r12, r5
.Ltmp649:
.LBB0_188:                              ;   in Loop: Header=BB0_114 Depth=1
	mov	76(r1), r12                     ; 2-byte Folded Reload
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r11
	jne	.LBB0_190
.Ltmp650:
; %bb.189:                              ;   in Loop: Header=BB0_114 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r6
	jmp	.LBB0_191
.Ltmp651:
.LBB0_190:                              ;   in Loop: Header=BB0_114 Depth=1
	mov	92(r1), r6                      ; 2-byte Folded Reload
	bis	r7, r6
.Ltmp652:
.LBB0_191:                              ;   in Loop: Header=BB0_114 Depth=1
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r11
	jne	.LBB0_193
.Ltmp653:
; %bb.192:                              ;   in Loop: Header=BB0_114 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r9
.Ltmp654:
.LBB0_193:                              ;   in Loop: Header=BB0_114 Depth=1
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	add	r13, r4
	mov	86(r1), r13                     ; 2-byte Folded Reload
	bis	r13, r6
.Ltmp655:
	bis	r15, r5
.Ltmp656:
	mov	100(r1), r13                    ; 2-byte Folded Reload
	bis	r13, r10
.Ltmp657:
	mov	90(r1), r13                     ; 2-byte Folded Reload
	bis	r13, r9
.Ltmp658:
	.loc	3 440 26 is_stmt 1              ; ./scalar_impl.h:440:26
	inc	r12
.Ltmp659:
	.loc	3 440 5 is_stmt 0               ; ./scalar_impl.h:440:5
	cmp	#18, r12
	jeq	.LBB0_194
	br	#.LBB0_114
.Ltmp660:
.LBB0_194:
	.loc	3 463 19 is_stmt 1              ; ./scalar_impl.h:463:19
	and	#511, r9
.Ltmp661:
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	mov	0(r1), r12                      ; 2-byte Folded Reload
.Ltmp662:
	.loc	3 463 13                        ; ./scalar_impl.h:463:13
	mov	r9, 64(r12)
	clr	70(r12)
	clr	68(r12)
	clr	66(r12)
.Ltmp663:
	.loc	3 0 13                          ; ./scalar_impl.h:0:13
	mov	r1, r10
.Ltmp664:
	add	#236, r10
.Ltmp665:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
.Ltmp666:
	call	#memset
.Ltmp667:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp668:
	.loc	0 2 77 epilogue_begin           ; probe_inv.c:2:77
	add	#692, r1
	.cfi_def_cfa_offset 16
	pop	r10
	.cfi_def_cfa_offset 14
	pop	r9
	.cfi_def_cfa_offset 12
	pop	r8
	.cfi_def_cfa_offset 10
	pop	r7
	.cfi_def_cfa_offset 8
	pop	r6
.Ltmp669:
	.cfi_def_cfa_offset 6
	pop	r5
.Ltmp670:
	.cfi_def_cfa_offset 4
	pop	r4
.Ltmp671:
	.cfi_def_cfa_offset 2
	.cfi_restore r4
	.cfi_restore r5
	.cfi_restore r6
	.cfi_restore r7
	.cfi_restore r8
	.cfi_restore r9
	.cfi_restore r10
	ret
.Ltmp672:
.Lfunc_end0:
	.size	w_inv, .Lfunc_end0-w_inv
	.cfi_endproc
	.file	6 "." "scalar.h" md5 0x93a053d04133359dbe489208be79ef5f
	.file	7 "/usr/lib/llvm-18/lib/clang/18/include" "__stddef_size_t.h" md5 0x2c44e821a2b1951cde2eb0fb2e656867
                                        ; -- End function
	.type	p521_const_modinfo_scalar,@object ; @p521_const_modinfo_scalar
	.section	.rodata,"a",@progbits
	.p2align	1, 0x0
