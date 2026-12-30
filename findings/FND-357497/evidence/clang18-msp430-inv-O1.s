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
	mov	r13, 84(r1)                     ; 2-byte Folded Spill
.Ltmp0:
	mov	r12, 10(r1)                     ; 2-byte Folded Spill
.Ltmp1:
	clr	r4
	clr	r10
	clr	r8
	clr	r14
	clr	r12
	clr	r7
	clr	r15
	jmp	.LBB0_2
.Ltmp2:
.LBB0_1:                                ;   in Loop: Header=BB0_2 Depth=1
	mov	r12, r8
	mov	86(r1), r12                     ; 2-byte Folded Reload
.Ltmp3:
	.loc	3 411 25 prologue_end           ; ./scalar_impl.h:411:25
	inc	r12
.Ltmp4:
	.loc	3 411 5 is_stmt 0               ; ./scalar_impl.h:411:5
	cmp	#8, r12
	jne	.LBB0_2
	br	#.LBB0_40
.Ltmp5:
.LBB0_2:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_4 Depth 2
                                        ;       Child Loop BB0_20 Depth 3
                                        ;       Child Loop BB0_22 Depth 3
                                        ;       Child Loop BB0_24 Depth 3
                                        ;       Child Loop BB0_26 Depth 3
                                        ;       Child Loop BB0_28 Depth 3
                                        ;       Child Loop BB0_30 Depth 3
                                        ;       Child Loop BB0_32 Depth 3
                                        ;       Child Loop BB0_34 Depth 3
                                        ;       Child Loop BB0_36 Depth 3
                                        ;       Child Loop BB0_38 Depth 3
                                        ;       Child Loop BB0_6 Depth 3
                                        ;       Child Loop BB0_8 Depth 3
                                        ;       Child Loop BB0_10 Depth 3
                                        ;       Child Loop BB0_12 Depth 3
                                        ;       Child Loop BB0_14 Depth 3
                                        ;       Child Loop BB0_16 Depth 3
                                        ;       Child Loop BB0_18 Depth 3
	.loc	3 0 5                           ; ./scalar_impl.h:0:5
	mov	r12, 86(r1)                     ; 2-byte Folded Spill
.Ltmp6:
	.loc	3 412 22 is_stmt 1              ; ./scalar_impl.h:412:22
	add	r12, r12
	add	r12, r12
	add	r12, r12
	mov	84(r1), r13                     ; 2-byte Folded Reload
	add	r13, r12
	mov	#64, r11
	mov	6(r12), r13
.Ltmp7:
	mov	r13, 104(r1)                    ; 2-byte Folded Spill
.Ltmp8:
	mov	4(r12), r9
.Ltmp9:
	mov	2(r12), r6
.Ltmp10:
	mov	0(r12), r5
.Ltmp11:
	.loc	3 0 22 is_stmt 0                ; ./scalar_impl.h:0:22
	mov	r8, r12
.Ltmp12:
	jmp	.LBB0_4
.Ltmp13:
.LBB0_3:                                ;   in Loop: Header=BB0_4 Depth=2
	mov	90(r1), r7                      ; 2-byte Folded Reload
.Ltmp14:
	mov	98(r1), r12                     ; 2-byte Folded Reload
	add	r12, r7
.Ltmp15:
	.loc	3 424 0 is_stmt 1               ; ./scalar_impl.h:424:0
	bis	r4, r13
	mov	92(r1), r14                     ; 2-byte Folded Reload
	bis	r13, r14
.Ltmp16:
	bis	r8, r15
	bis	r11, r5
	mov	88(r1), r12                     ; 2-byte Folded Reload
	.loc	3 424 21 is_stmt 0              ; ./scalar_impl.h:424:21
	bis	r5, r12
.Ltmp17:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	102(r1), r10                    ; 2-byte Folded Reload
	.loc	3 424 21                        ; ./scalar_impl.h:424:21
	bis	r15, r10
.Ltmp18:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	r7, r15
.Ltmp19:
	mov	100(r1), r4                     ; 2-byte Folded Reload
	.loc	3 424 21                        ; ./scalar_impl.h:424:21
	bis	r9, r4
.Ltmp20:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	clr	r11
.Ltmp21:
	mov	106(r1), r7                     ; 2-byte Folded Reload
	mov	96(r1), r9                      ; 2-byte Folded Reload
	mov	94(r1), r5                      ; 2-byte Folded Reload
.Ltmp22:
	.loc	3 414 9 is_stmt 1               ; ./scalar_impl.h:414:9
	cmp	#1, r11
	jl	.LBB0_1
.Ltmp23:
.LBB0_4:                                ;   Parent Loop BB0_2 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB0_20 Depth 3
                                        ;       Child Loop BB0_22 Depth 3
                                        ;       Child Loop BB0_24 Depth 3
                                        ;       Child Loop BB0_26 Depth 3
                                        ;       Child Loop BB0_28 Depth 3
                                        ;       Child Loop BB0_30 Depth 3
                                        ;       Child Loop BB0_32 Depth 3
                                        ;       Child Loop BB0_34 Depth 3
                                        ;       Child Loop BB0_36 Depth 3
                                        ;       Child Loop BB0_38 Depth 3
                                        ;       Child Loop BB0_6 Depth 3
                                        ;       Child Loop BB0_8 Depth 3
                                        ;       Child Loop BB0_10 Depth 3
                                        ;       Child Loop BB0_12 Depth 3
                                        ;       Child Loop BB0_14 Depth 3
                                        ;       Child Loop BB0_16 Depth 3
                                        ;       Child Loop BB0_18 Depth 3
	.loc	3 0 9 is_stmt 0                 ; ./scalar_impl.h:0:9
	mov	r14, 92(r1)                     ; 2-byte Folded Spill
.Ltmp24:
	mov	r10, 102(r1)                    ; 2-byte Folded Spill
.Ltmp25:
	mov	r4, 100(r1)                     ; 2-byte Folded Spill
.Ltmp26:
	.loc	3 415 27 is_stmt 1              ; ./scalar_impl.h:415:27
	mov	#30, r13
	sub	r15, r13
.Ltmp27:
	.loc	3 0 27 is_stmt 0                ; ./scalar_impl.h:0:27
	mov	r11, 98(r1)                     ; 2-byte Folded Spill
.Ltmp28:
	mov	r13, 90(r1)                     ; 2-byte Folded Spill
.Ltmp29:
	.loc	3 416 17 is_stmt 1              ; ./scalar_impl.h:416:17
	cmp	r13, r11
	mov	r5, r13
	swpb	r13
	mov	r6, r14
.Ltmp30:
	.loc	3 0 17 is_stmt 0                ; ./scalar_impl.h:0:17
	swpb	r6
	mov	r9, r10
	swpb	r10
	mov	104(r1), r8                     ; 2-byte Folded Reload
	mov	r8, r4
	swpb	r4
	.loc	3 416 17                        ; ./scalar_impl.h:416:17
	mov	r7, 106(r1)                     ; 2-byte Folded Spill
.Ltmp31:
	mov	r9, 96(r1)                      ; 2-byte Folded Spill
	mov	r5, 94(r1)                      ; 2-byte Folded Spill
	jge	.LBB0_19
.Ltmp32:
; %bb.5:                                ;   in Loop: Header=BB0_4 Depth=2
	.loc	3 0 17                          ; ./scalar_impl.h:0:17
	mov	r12, 88(r1)                     ; 2-byte Folded Spill
.Ltmp33:
	.loc	3 424 26 is_stmt 1              ; ./scalar_impl.h:424:26
	clrc
	mov.b	r15, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r11
	sub.b	r12, r11
	mov.b	r5, 196(r1)
.Ltmp34:
	.loc	3 0 26 is_stmt 0                ; ./scalar_impl.h:0:26
	mov	r14, r7
	.loc	3 424 26                        ; ./scalar_impl.h:424:26
	mov.b	r14, 198(r1)
.Ltmp35:
	mov.b	r13, 197(r1)
.Ltmp36:
	mov.b	r9, 200(r1)
.Ltmp37:
	mov.b	r6, 199(r1)
.Ltmp38:
	mov.b	r8, 202(r1)
	mov.b	r10, 201(r1)
	mov.b	r4, 203(r1)
.Ltmp39:
	.loc	3 0 26                          ; ./scalar_impl.h:0:26
	mov	r1, r12
	add	#188, r12
	.loc	3 424 26                        ; ./scalar_impl.h:424:26
	add	#8, r12
	sxt	r11
	add	r12, r11
	clr.b	195(r1)
	clr.b	194(r1)
	clr.b	193(r1)
	clr.b	192(r1)
	clr.b	191(r1)
	clr.b	190(r1)
	clr.b	189(r1)
	clr.b	188(r1)
	mov.b	7(r11), r12
	swpb	r12
	mov.b	6(r11), r13
	bis	r12, r13
	mov	r15, 90(r1)                     ; 2-byte Folded Spill
	mov.b	r15, r10
	and.b	#7, r10
	cmp.b	#0, r10
	mov.b	r10, r12
	jeq	.LBB0_7
.Ltmp40:
.LBB0_6:                                ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r13, r13
	sub.b	#1, r12
	jne	.LBB0_6
.Ltmp41:
.LBB0_7:                                ;   in Loop: Header=BB0_4 Depth=2
	mov.b	1(r11), r9
	mov.b	0(r11), r8
	mov.b	5(r11), r12
	swpb	r12
	mov.b	4(r11), r5
	bis	r12, r5
	mov.b	r10, r15
	xor.b	#15, r15
	clrc
	mov	r5, r4
	rrc	r4
	cmp.b	#0, r15
	mov.b	r15, r12
	jeq	.LBB0_9
.Ltmp42:
.LBB0_8:                                ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r4
	sub.b	#1, r12
	jne	.LBB0_8
.Ltmp43:
.LBB0_9:                                ;   in Loop: Header=BB0_4 Depth=2
	swpb	r9
	bis	r8, r9
	clrc
	mov	r9, r8
	rrc	r8
	cmp.b	#0, r15
	mov	r7, r6
	jeq	.LBB0_11
.Ltmp44:
.LBB0_10:                               ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r8
	sub.b	#1, r15
	jne	.LBB0_10
.Ltmp45:
.LBB0_11:                               ;   in Loop: Header=BB0_4 Depth=2
	mov.b	2(r11), r12
	mov.b	3(r11), r11
	swpb	r11
	bis	r12, r11
.Ltmp46:
	cmp.b	#0, r10
	mov	r11, r15
	mov.b	r10, r12
	jeq	.LBB0_13
.Ltmp47:
.LBB0_12:                               ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r15, r15
	sub.b	#1, r12
	jne	.LBB0_12
.Ltmp48:
.LBB0_13:                               ;   in Loop: Header=BB0_4 Depth=2
	mov.b	#15, r12
	bic.b	r10, r12
	clrc
	rrc	r11
	cmp.b	#0, r12
	jeq	.LBB0_15
.Ltmp49:
.LBB0_14:                               ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r11
	sub.b	#1, r12
	jne	.LBB0_14
.Ltmp50:
.LBB0_15:                               ;   in Loop: Header=BB0_4 Depth=2
	cmp.b	#0, r10
	mov.b	r10, r12
	jeq	.LBB0_17
.Ltmp51:
.LBB0_16:                               ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r5, r5
	sub.b	#1, r12
	jne	.LBB0_16
.Ltmp52:
.LBB0_17:                               ;   in Loop: Header=BB0_4 Depth=2
	cmp.b	#0, r10
	jeq	.LBB0_3
.Ltmp53:
.LBB0_18:                               ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r9, r9
	sub.b	#1, r10
	jne	.LBB0_18
	jmp	.LBB0_3
.Ltmp54:
.LBB0_19:                               ;   in Loop: Header=BB0_4 Depth=2
	.loc	3 417 54 is_stmt 1              ; ./scalar_impl.h:417:54
	clrc
	mov.b	r15, r12
.Ltmp55:
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	mov	r9, r7
	clr.b	r9
.Ltmp56:
	sub.b	r12, r9
	mov	r1, r11
	add	#236, r11
	mov	r1, r12
	add	#220, r12
	add	#8, r12
	sxt	r9
	add	r12, r9
	mov.b	r5, 228(r1)
.Ltmp57:
	.loc	3 0 54 is_stmt 0                ; ./scalar_impl.h:0:54
	mov	r14, 92(r1)                     ; 2-byte Folded Spill
.Ltmp58:
	.loc	3 417 54                        ; ./scalar_impl.h:417:54
	mov.b	r14, 230(r1)
.Ltmp59:
	mov.b	r13, 229(r1)
	mov.b	r7, 232(r1)
	mov	r6, r5
	mov.b	r6, 231(r1)
	mov.b	r8, 234(r1)
	mov.b	r10, 233(r1)
	mov.b	r4, 235(r1)
	clr.b	227(r1)
	clr.b	226(r1)
	clr.b	225(r1)
	clr.b	224(r1)
	clr.b	223(r1)
	clr.b	222(r1)
	clr.b	221(r1)
	clr.b	220(r1)
	mov.b	1(r9), r12
	swpb	r12
	mov.b	0(r9), r7
	bis	r12, r7
	and.b	#7, r15
.Ltmp60:
	.loc	3 0 54                          ; ./scalar_impl.h:0:54
	mov	r15, r14
	.loc	3 417 54                        ; ./scalar_impl.h:417:54
	mov.b	r15, r12
	xor.b	#15, r12
	clrc
	mov	r7, r15
	rrc	r15
	cmp.b	#0, r12
	mov	r4, r6
	jeq	.LBB0_21
.Ltmp61:
.LBB0_20:                               ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r15
	sub.b	#1, r12
	jne	.LBB0_20
.Ltmp62:
.LBB0_21:                               ;   in Loop: Header=BB0_4 Depth=2
	mov.b	2(r9), r12
	mov.b	3(r9), r9
	swpb	r9
	bis	r12, r9
	mov	r14, r12
	cmp.b	#0, r12
                                        ; kill: def $r12b killed $r12b killed $r12
	mov	90(r1), r4                      ; 2-byte Folded Reload
	jeq	.LBB0_23
.Ltmp63:
.LBB0_22:                               ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r9, r9
	sub.b	#1, r12
	jne	.LBB0_22
.Ltmp64:
.LBB0_23:                               ;   in Loop: Header=BB0_4 Depth=2
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	mov	106(r1), r12                    ; 2-byte Folded Reload
	add	r12, r12
	add	r12, r12
	add	r12, r11
	.loc	3 417 54                        ; ./scalar_impl.h:417:54
	bis	r15, r9
	.loc	3 417 21                        ; ./scalar_impl.h:417:21
	mov	102(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r9
	.loc	3 417 54                        ; ./scalar_impl.h:417:54
	cmp.b	#0, r14
	jeq	.LBB0_25
.Ltmp65:
.LBB0_24:                               ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r7, r7
	sub.b	#1, r14
	jne	.LBB0_24
.Ltmp66:
.LBB0_25:                               ;   in Loop: Header=BB0_4 Depth=2
	.loc	3 417 21                        ; ./scalar_impl.h:417:21
	mov	100(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r7
	.loc	3 418 29 is_stmt 1              ; ./scalar_impl.h:418:29
	mov	r7, 0(r11)
.Ltmp67:
	.loc	3 418 31 is_stmt 0              ; ./scalar_impl.h:418:31
	and	#16383, r9
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r9, 2(r11)
	.loc	3 419 19 is_stmt 1              ; ./scalar_impl.h:419:19
	mov	94(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 204(r1)
	mov	92(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 206(r1)
	mov.b	r13, 205(r1)
	mov	96(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 208(r1)
	mov.b	r5, 207(r1)
	mov	104(r1), r12                    ; 2-byte Folded Reload
	mov.b	r12, 210(r1)
	mov.b	r10, 209(r1)
	mov.b	r6, 211(r1)
	clrc
	mov.b	r4, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	mov	r1, r10
	add	#204, r10
	add	r12, r10
.Ltmp68:
	clr.b	219(r1)
	clr.b	218(r1)
	clr.b	217(r1)
	clr.b	216(r1)
	clr.b	215(r1)
	clr.b	214(r1)
	clr.b	213(r1)
	clr.b	212(r1)
	mov.b	5(r10), r12
	swpb	r12
	mov.b	4(r10), r15
	bis	r12, r15
	mov.b	1(r10), r5
	mov.b	0(r10), r8
	mov.b	r4, r11
	and.b	#7, r11
	mov.b	#15, r12
	bic.b	r11, r12
	mov	r15, r14
	add	r15, r15
	cmp.b	#0, r12
	jeq	.LBB0_27
.Ltmp69:
.LBB0_26:                               ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r15, r15
	sub.b	#1, r12
	jne	.LBB0_26
.Ltmp70:
.LBB0_27:                               ;   in Loop: Header=BB0_4 Depth=2
	mov.b	7(r10), r13
	mov.b	6(r10), r9
	mov.b	2(r10), r12
	mov.b	3(r10), r6
	swpb	r6
	bis	r12, r6
	mov.b	r11, r7
	xor.b	#15, r7
	mov	r6, r10
	add	r10, r10
	cmp.b	#0, r7
	mov.b	r7, r12
	jeq	.LBB0_29
.Ltmp71:
.LBB0_28:                               ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r10, r10
	sub.b	#1, r12
	jne	.LBB0_28
.Ltmp72:
.LBB0_29:                               ;   in Loop: Header=BB0_4 Depth=2
	swpb	r13
	bis	r9, r13
	mov	r13, r9
	add	r9, r9
	cmp.b	#0, r7
	jeq	.LBB0_31
.Ltmp73:
.LBB0_30:                               ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r9, r9
	sub.b	#1, r7
	jne	.LBB0_30
.Ltmp74:
.LBB0_31:                               ;   in Loop: Header=BB0_4 Depth=2
	cmp.b	#0, r11
	mov.b	r11, r12
	jeq	.LBB0_33
.Ltmp75:
.LBB0_32:                               ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r14
	sub.b	#1, r12
	jne	.LBB0_32
.Ltmp76:
.LBB0_33:                               ;   in Loop: Header=BB0_4 Depth=2
	cmp.b	#0, r11
	mov.b	r11, r12
	mov	106(r1), r7                     ; 2-byte Folded Reload
	jeq	.LBB0_35
.Ltmp77:
.LBB0_34:                               ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r6
	sub.b	#1, r12
	jne	.LBB0_34
.Ltmp78:
.LBB0_35:                               ;   in Loop: Header=BB0_4 Depth=2
	swpb	r5
	bis	r8, r5
.Ltmp79:
	cmp.b	#0, r11
	mov.b	r11, r12
	jeq	.LBB0_37
.Ltmp80:
.LBB0_36:                               ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r5
	sub.b	#1, r12
	jne	.LBB0_36
.Ltmp81:
.LBB0_37:                               ;   in Loop: Header=BB0_4 Depth=2
	cmp.b	#0, r11
	jeq	.LBB0_39
.Ltmp82:
.LBB0_38:                               ;   Parent Loop BB0_2 Depth=1
                                        ;     Parent Loop BB0_4 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r13
	sub.b	#1, r11
	jne	.LBB0_38
.Ltmp83:
.LBB0_39:                               ;   in Loop: Header=BB0_4 Depth=2
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	mov	r13, 104(r1)                    ; 2-byte Folded Spill
	mov	98(r1), r11                     ; 2-byte Folded Reload
	sub	r4, r11
.Ltmp84:
	bis	r9, r14
.Ltmp85:
	mov	r14, r9
.Ltmp86:
	bis	r15, r6
.Ltmp87:
	bis	r10, r5
.Ltmp88:
	clr	r15
.Ltmp89:
	.loc	3 418 25 is_stmt 1              ; ./scalar_impl.h:418:25
	inc	r7
.Ltmp90:
	.loc	3 0 25 is_stmt 0                ; ./scalar_impl.h:0:25
	clr	r4
	clr	r10
	clr	r12
	clr	r14
.Ltmp91:
	.loc	3 414 9 is_stmt 1               ; ./scalar_impl.h:414:9
	cmp	#1, r11
	jge	.LBB0_4
	br	#.LBB0_1
.Ltmp92:
.LBB0_40:
	.loc	3 431 5                         ; ./scalar_impl.h:431:5
	cmp	#18, r7
	jge	.LBB0_63
.Ltmp93:
; %bb.41:
	.loc	3 0 5 is_stmt 0                 ; ./scalar_impl.h:0:5
	mov	r14, 92(r1)                     ; 2-byte Folded Spill
	mov	r7, r5
	mov	r10, 102(r1)                    ; 2-byte Folded Spill
	.loc	3 430 20 is_stmt 1              ; ./scalar_impl.h:430:20
	clrc
	mov.b	r15, r13
	rrc.b	r13
	rra.b	r13
	rra.b	r13
	and.b	#7, r13
	clr.b	r12
.Ltmp94:
	sub.b	r13, r12
	mov	84(r1), r11                     ; 2-byte Folded Reload
	.loc	3 430 12 is_stmt 0              ; ./scalar_impl.h:430:12
	mov	70(r11), r13
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r13, 186(r1)
	.loc	3 430 12                        ; ./scalar_impl.h:430:12
	mov	68(r11), r14
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r14, 184(r1)
	mov	r15, r7
.Ltmp95:
	.loc	3 430 12                        ; ./scalar_impl.h:430:12
	mov	66(r11), r15
.Ltmp96:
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
	sxt	r12
	add	r14, r12
	clr.b	179(r1)
	clr.b	178(r1)
	clr.b	177(r1)
	clr.b	176(r1)
	clr.b	175(r1)
	clr.b	174(r1)
	clr.b	173(r1)
	clr.b	172(r1)
	mov.b	1(r12), r11
	swpb	r11
	mov.b	0(r12), r14
	mov.b	5(r12), r15
	swpb	r15
	mov.b	4(r12), r10
	bis	r15, r10
	mov.b	7(r12), r15
	swpb	r15
	mov.b	6(r12), r9
	bis	r15, r9
	and.b	#7, r7
	cmp.b	#0, r7
	mov	r7, 90(r1)                      ; 2-byte Folded Spill
	jeq	.LBB0_44
.Ltmp97:
; %bb.42:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	r7, r15
.Ltmp98:
.LBB0_43:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	add	r9, r9
	sub.b	#1, r15
	jne	.LBB0_43
.Ltmp99:
.LBB0_44:
	bis	r14, r11
	mov	90(r1), r14                     ; 2-byte Folded Reload
	mov.b	r14, r15
	xor.b	#15, r15
	clrc
	mov	r10, r14
	rrc	r14
	cmp.b	#0, r15
	mov	r5, 106(r1)                     ; 2-byte Folded Spill
	jeq	.LBB0_47
.Ltmp100:
; %bb.45:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	r15, r6
.Ltmp101:
.LBB0_46:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	clrc
	rrc	r14
	sub.b	#1, r6
	jne	.LBB0_46
.Ltmp102:
.LBB0_47:
	clrc
	mov	r11, r6
	rrc	r6
	cmp.b	#0, r15
	jeq	.LBB0_49
.Ltmp103:
.LBB0_48:                               ; =>This Inner Loop Header: Depth=1
	clrc
	rrc	r6
	sub.b	#1, r15
	jne	.LBB0_48
.Ltmp104:
.LBB0_49:
	mov.b	2(r12), r15
	mov.b	3(r12), r12
	swpb	r12
	bis	r15, r12
.Ltmp105:
	mov	90(r1), r15                     ; 2-byte Folded Reload
	cmp.b	#0, r15
	mov	r12, r5
	jeq	.LBB0_52
.Ltmp106:
; %bb.50:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	r12, r5
	mov	90(r1), r15                     ; 2-byte Folded Reload
                                        ; kill: def $r15b killed $r15b killed $r15
.Ltmp107:
.LBB0_51:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	add	r5, r5
	sub.b	#1, r15
	jne	.LBB0_51
.Ltmp108:
.LBB0_52:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	#15, r15
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov	90(r1), r7                      ; 2-byte Folded Reload
	bic.b	r7, r15
	clrc
	rrc	r12
	cmp.b	#0, r15
	jeq	.LBB0_54
.Ltmp109:
.LBB0_53:                               ; =>This Inner Loop Header: Depth=1
	clrc
	rrc	r12
	sub.b	#1, r15
	jne	.LBB0_53
.Ltmp110:
.LBB0_54:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	106(r1), r15                    ; 2-byte Folded Reload
	add	r15, r15
.Ltmp111:
	mov	90(r1), r7                      ; 2-byte Folded Reload
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	cmp.b	#0, r7
	jeq	.LBB0_57
.Ltmp112:
; %bb.55:
                                        ; kill: def $r7b killed $r7b killed $r7
.LBB0_56:                               ; =>This Inner Loop Header: Depth=1
	add	r10, r10
	sub.b	#1, r7
	jne	.LBB0_56
.Ltmp113:
.LBB0_57:
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	add	r15, r15
	bis	r14, r9
.Ltmp114:
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	bis	r6, r5
	bis	r12, r10
.Ltmp115:
	mov	90(r1), r12                     ; 2-byte Folded Reload
	cmp.b	#0, r12
	jeq	.LBB0_60
.Ltmp116:
; %bb.58:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	106(r1), r14                    ; 2-byte Folded Reload
	mov	90(r1), r6                      ; 2-byte Folded Reload
.Ltmp117:
.LBB0_59:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	add	r11, r11
	sub.b	#1, r6
	jne	.LBB0_59
	jmp	.LBB0_61
.Ltmp118:
.LBB0_60:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	106(r1), r14                    ; 2-byte Folded Reload
.Ltmp119:
.LBB0_61:
	add	r15, r13
	.loc	3 430 0                         ; ./scalar_impl.h:430:0
	mov	92(r1), r12                     ; 2-byte Folded Reload
	bis	r12, r9
.Ltmp120:
	.loc	3 430 9                         ; ./scalar_impl.h:430:9
	bis	r8, r10
.Ltmp121:
	mov	102(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r5
.Ltmp122:
	bis	r4, r11
.Ltmp123:
	.loc	3 431 5 is_stmt 1               ; ./scalar_impl.h:431:5
	add	#-18, r14
.Ltmp124:
.LBB0_62:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 432 21                        ; ./scalar_impl.h:432:21
	mov	r11, 0(r13)
	.loc	3 432 23 is_stmt 0              ; ./scalar_impl.h:432:23
	mov	r5, r12
	and	#16383, r12
	.loc	3 432 21                        ; ./scalar_impl.h:432:21
	mov	r12, 2(r13)
	.loc	3 433 13 is_stmt 1              ; ./scalar_impl.h:433:13
	swpb	r5
.Ltmp125:
	mov	r10, r12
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
.Ltmp126:
	swpb	r10
.Ltmp127:
	mov	r9, r12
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
.Ltmp128:
	.loc	3 431 16                        ; ./scalar_impl.h:431:16
	inc	r14
.Ltmp129:
	tst	r14
	mov	r2, r12
	add	#4, r13
.Ltmp130:
	.loc	3 433 13                        ; ./scalar_impl.h:433:13
	swpb	r9
.Ltmp131:
	mov.b	r9, r9
	clrc
	rrc	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
.Ltmp132:
	.loc	3 431 16                        ; ./scalar_impl.h:431:16
	rra	r12
	and	#1, r12
	.loc	3 431 5 is_stmt 0               ; ./scalar_impl.h:431:5
	cmp.b	#1, r12
	mov	r5, r11
.Ltmp133:
	.loc	3 0 5                           ; ./scalar_impl.h:0:5
	mov	r10, r5
.Ltmp134:
	mov	r9, r10
.Ltmp135:
	clr	r9
.Ltmp136:
	.loc	3 431 5                         ; ./scalar_impl.h:431:5
	jne	.LBB0_62
.Ltmp137:
.LBB0_63:
	.loc	3 0 5                           ; ./scalar_impl.h:0:5
	mov	r1, r12
	add	#540, r12
	clr	r10
.Ltmp138:
	.file	4 "/home/marian/.hermes/cache/scratch" "w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h" md5 0x4bdc8c9df9399e03fba8949d3fee0c01
	.loc	4 398 28 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:398:28
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp139:
	.loc	4 0 28 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:28
	mov	r1, r12
	add	#468, r12
	.loc	4 399 28 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:399:28
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp140:
	clr	470(r1)
	mov	#1, 468(r1)
.Ltmp141:
	.loc	4 0 28 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:28
	mov	r1, r12
	add	#396, r12
	.loc	4 400 41 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:400:41
	mov	#p521_const_modinfo_scalar, r13
.Ltmp142:
	mov	#72, r14
	call	#memcpy
.Ltmp143:
	.loc	4 0 41 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:41
	mov	r1, r12
	add	#324, r12
	mov	r1, r13
	add	#236, r13
	.loc	4 401 32 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:401:32
	mov	#72, r14
	call	#memcpy
.Ltmp144:
	.loc	4 0 32 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:32
	mov	#-1, r13
.Ltmp145:
	mov	#-1, r6
	jmp	.LBB0_65
.Ltmp146:
.LBB0_64:                               ;   in Loop: Header=BB0_65 Depth=1
	.loc	4 393 35 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:393:35
	mov	r4, 392(r1)
	mov	r5, 394(r1)
	.loc	4 392 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:392:35
	mov	r13, 464(r1)
	mov	r9, 466(r1)
.Ltmp147:
	.loc	4 0 35 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:35
	mov	2(r1), r10                      ; 2-byte Folded Reload
.Ltmp148:
	.loc	4 407 45 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:407:45
	inc	r10
.Ltmp149:
	.loc	4 407 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:407:5
	cmp	#43, r10
	mov	84(r1), r13                     ; 2-byte Folded Reload
.Ltmp150:
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	86(r1), r6                      ; 2-byte Folded Reload
.Ltmp151:
	mov	100(r1), r12                    ; 2-byte Folded Reload
.Ltmp152:
	mov	94(r1), r14                     ; 2-byte Folded Reload
.Ltmp153:
	.loc	4 407 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:407:5
	jne	.LBB0_65
	br	#.LBB0_103
.Ltmp154:
.LBB0_65:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_66 Depth 2
                                        ;     Child Loop BB0_77 Depth 2
                                        ;     Child Loop BB0_95 Depth 2
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r13, 90(r1)                     ; 2-byte Folded Spill
.Ltmp155:
	mov	r10, 2(r1)                      ; 2-byte Folded Spill
.Ltmp156:
	.loc	4 408 76 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:408:76
	mov	326(r1), r11
	mov	324(r1), r12
	.loc	4 408 58 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:408:58
	mov	398(r1), r13
	mov	396(r1), r10
	mov	#30, r9
	mov	#1, r8
	clr	r14
	clr	r15
	mov	r15, 106(r1)                    ; 2-byte Folded Spill
	mov	r12, 6(r1)                      ; 2-byte Folded Spill
	mov	r12, r7
	mov	r11, 8(r1)                      ; 2-byte Folded Spill
	mov	r10, 4(r1)                      ; 2-byte Folded Spill
	mov	r10, 92(r1)                     ; 2-byte Folded Spill
	mov	r13, 0(r1)                      ; 2-byte Folded Spill
	mov	r13, r5
	clr	r12
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
	mov	#1, r12
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
	clr	r10
	mov	r6, r12
.Ltmp157:
.LBB0_66:                               ;   Parent Loop BB0_65 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	.loc	4 134 19 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:134:19
	mov	r14, 96(r1)                     ; 2-byte Folded Spill
	mov	r5, 78(r1)                      ; 2-byte Folded Spill
	mov	r10, 88(r1)                     ; 2-byte Folded Spill
.Ltmp158:
	mov	r7, 102(r1)                     ; 2-byte Folded Spill
	mov	r9, 82(r1)                      ; 2-byte Folded Spill
.Ltmp159:
	mov	r8, 104(r1)                     ; 2-byte Folded Spill
	mov	r12, 80(r1)                     ; 2-byte Folded Spill
.Ltmp160:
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
.Ltmp161:
	.loc	4 0 16 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:16
	mov	r8, r13
.Ltmp162:
	.loc	4 135 17 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:135:17
	mov	620(r1), r8
.Ltmp163:
	mov	622(r1), r9
.Ltmp164:
	.loc	4 136 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:136:12
	mov	r9, 86(r1)                      ; 2-byte Folded Spill
	mov	r12, 308(r1)
	.loc	4 140 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:16
	mov	r9, r6
	xor	r14, r6
	.loc	4 140 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:25
	sub	r9, r6
	.loc	4 140 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:16
	mov	r8, r10
	xor	r13, r10
.Ltmp165:
	.loc	4 140 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:25
	cmp	r8, r10
	mov	#1, r12
	bic	r2, r12
	sub	r12, r6
.Ltmp166:
	.loc	4 139 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:16
	mov	r9, r7
	xor	r5, r7
	.loc	4 139 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:25
	sub	r9, r7
.Ltmp167:
	.loc	4 139 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:16
	mov	r8, r9
.Ltmp168:
	.loc	4 0 16                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:16
	mov	92(r1), r5                      ; 2-byte Folded Reload
.Ltmp169:
	.loc	4 139 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:16
	xor	r5, r9
	.loc	4 139 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:25
	cmp	r8, r9
	mov	#1, r12
	bic	r2, r12
	sub	r12, r7
.Ltmp170:
	.loc	4 136 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:136:12
	clr	310(r1)
.Ltmp171:
	.loc	4 137 18                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:137:18
	mov	308(r1), r12
	.loc	4 137 17 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:137:17
	tst	r12
.Ltmp172:
	mov	r2, r14
	clr	r13
	sub	r12, r13
.Ltmp173:
	rra	r14
	mov	#1, r12
	bic	r14, r12
	add	310(r1), r12
	clr	r14
	sub	r12, r14
.Ltmp174:
	.loc	4 139 25 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:25
	sub	r8, r9
.Ltmp175:
	.loc	4 140 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:25
	sub	r8, r10
.Ltmp176:
	.loc	4 144 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:16
	and	r13, r10
.Ltmp177:
	.loc	4 143 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:16
	and	r13, r9
.Ltmp178:
	.loc	4 141 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:16
	mov	r8, r4
	mov	106(r1), r12                    ; 2-byte Folded Reload
.Ltmp179:
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
.Ltmp180:
	xor	r12, r4
	.loc	4 141 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:25
	cmp	r8, r4
	mov	r2, 76(r1)                      ; 2-byte Folded Spill
	sub	r8, r4
.Ltmp181:
	.loc	4 145 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:16
	and	r13, r4
.Ltmp182:
	.loc	4 147 15                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:147:15
	and	r8, r13
.Ltmp183:
	.loc	4 0 15 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:15
	mov	r13, r8
.Ltmp184:
	.loc	4 143 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:11
	mov	102(r1), r12                    ; 2-byte Folded Reload
.Ltmp185:
	add	r9, r12
.Ltmp186:
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
.Ltmp187:
	mov	102(r1), r12                    ; 2-byte Folded Reload
.Ltmp188:
	cmp	r9, r12
.Ltmp189:
	mov	r2, 84(r1)                      ; 2-byte Folded Spill
	mov	100(r1), r12                    ; 2-byte Folded Reload
.Ltmp190:
	.loc	4 144 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:11
	add	r10, r12
.Ltmp191:
	cmp	r10, r12
	mov	r2, r9
	mov	r14, r10
.Ltmp192:
	.loc	4 143 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:16
	and	r10, r7
.Ltmp193:
	.loc	4 143 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:11
	add	r11, r7
	.loc	4 144 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:16
	and	r10, r6
.Ltmp194:
	.loc	4 144 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:11
	mov	r10, 70(r1)                     ; 2-byte Folded Spill
	mov	94(r1), r13                     ; 2-byte Folded Reload
.Ltmp195:
	add	r13, r6
	mov	98(r1), r13                     ; 2-byte Folded Reload
.Ltmp196:
	.loc	4 145 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	add	r4, r13
.Ltmp197:
	.loc	4 153 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:16
	mov	r13, r14
	and	r8, r14
	mov	106(r1), r11                    ; 2-byte Folded Reload
.Ltmp198:
	.loc	4 153 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:11
	add	r14, r11
.Ltmp199:
	mov	r11, 106(r1)                    ; 2-byte Folded Spill
.Ltmp200:
	cmp	r14, r11
	mov	r2, 74(r1)                      ; 2-byte Folded Spill
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
.Ltmp201:
	.loc	4 152 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:16
	mov	r12, r14
	mov	r8, r12
.Ltmp202:
	and	r12, r14
	.loc	4 152 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	mov	104(r1), r11                    ; 2-byte Folded Reload
.Ltmp203:
	add	r14, r11
.Ltmp204:
	mov	r11, 104(r1)                    ; 2-byte Folded Spill
.Ltmp205:
	mov	104(r1), r11                    ; 2-byte Folded Reload
.Ltmp206:
	cmp	r14, r11
.Ltmp207:
	mov	r2, 72(r1)                      ; 2-byte Folded Spill
	.loc	4 151 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:16
	mov	102(r1), r14                    ; 2-byte Folded Reload
	and	r12, r14
	.loc	4 151 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	add	r14, r5
.Ltmp208:
	.loc	4 0 11                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r5, 92(r1)                      ; 2-byte Folded Spill
.Ltmp209:
	.loc	4 151 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	cmp	r14, r5
	mov	r2, r14
	.loc	4 144 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:11
	mov	#1, r5
	bic	r9, r5
	add	r6, r5
.Ltmp210:
	.loc	4 143 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:11
	mov	#1, r11
	mov	84(r1), r9                      ; 2-byte Folded Reload
	bic	r9, r11
	add	r7, r11
.Ltmp211:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r13, 98(r1)                     ; 2-byte Folded Spill
.Ltmp212:
	.loc	4 145 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	cmp	r4, r13
	mov	r2, r8
	.loc	4 149 22                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:22
	mov	90(r1), r13                     ; 2-byte Folded Reload
.Ltmp213:
	xor	r13, r12
.Ltmp214:
	.loc	4 0 22 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:22
	mov	r12, 84(r1)                     ; 2-byte Folded Spill
	mov	86(r1), r6                      ; 2-byte Folded Reload
.Ltmp215:
	.loc	4 141 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:16
	mov	r6, r4
	xor	r15, r4
	.loc	4 141 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:25
	sub	r6, r4
	.loc	4 147 15 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:147:15
	and	r10, r6
.Ltmp216:
	.loc	4 151 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:16
	mov	r11, r7
	and	r6, r7
	.loc	4 151 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	mov	78(r1), r12                     ; 2-byte Folded Reload
.Ltmp217:
	add	r12, r7
	mov	r5, 94(r1)                      ; 2-byte Folded Spill
.Ltmp218:
	.loc	4 152 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:16
	and	r6, r5
	.loc	4 152 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	mov	96(r1), r12                     ; 2-byte Folded Reload
.Ltmp219:
	add	r12, r5
	.loc	4 151 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	mov	#1, r13
.Ltmp220:
	bic	r14, r13
	.loc	4 152 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	mov	#1, r9
	mov	72(r1), r12                     ; 2-byte Folded Reload
.Ltmp221:
	bic	r12, r9
	.loc	4 153 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:11
	mov	#1, r14
	mov	74(r1), r12                     ; 2-byte Folded Reload
	bic	r12, r14
	.loc	4 145 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	mov	#1, r10
	bic	r8, r10
	.loc	4 141 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:25
	mov	#1, r12
	mov	76(r1), r8                      ; 2-byte Folded Reload
	bic	r8, r12
	sub	r12, r4
.Ltmp222:
	.loc	4 145 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:16
	mov	70(r1), r12                     ; 2-byte Folded Reload
.Ltmp223:
	and	r12, r4
.Ltmp224:
	.loc	4 145 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	mov	88(r1), r12                     ; 2-byte Folded Reload
.Ltmp225:
	add	r12, r4
	add	r10, r4
.Ltmp226:
	.loc	4 153 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:16
	mov	r4, r10
	and	r6, r10
	.loc	4 153 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:11
	add	r15, r10
	add	r14, r10
.Ltmp227:
	.loc	4 149 22 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:22
	mov	80(r1), r12                     ; 2-byte Folded Reload
.Ltmp228:
	xor	r12, r6
.Ltmp229:
	.loc	4 152 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	add	r5, r9
.Ltmp230:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r13, r5
	mov	104(r1), r8                     ; 2-byte Folded Reload
.Ltmp231:
	.loc	4 151 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	add	r7, r5
.Ltmp232:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	102(r1), r7                     ; 2-byte Folded Reload
.Ltmp233:
	mov	r6, r13
	mov	84(r1), r6                      ; 2-byte Folded Reload
	.loc	4 149 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:31
	tst	r6
	mov	r2, r12
.Ltmp234:
	rra	r12
	and	#1, r12
	sub	r12, r13
.Ltmp235:
	.loc	4 157 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:157:11
	mov	106(r1), r15                    ; 2-byte Folded Reload
	swpb	r15
	mov.b	r15, r15
	add	r10, r10
.Ltmp236:
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	bis	r10, r15
.Ltmp237:
	.loc	4 156 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:156:11
	mov	r8, r14
	swpb	r14
	mov.b	r14, r14
	add	r9, r9
.Ltmp238:
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	bis	r9, r14
.Ltmp239:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	82(r1), r9                      ; 2-byte Folded Reload
.Ltmp240:
	.loc	4 155 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:155:11
	mov	r11, r12
	mov.b	r12, r12
	swpb	r12
	clrc
	rrc	r7
.Ltmp241:
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	bis	r12, r7
.Ltmp242:
	.loc	4 149 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:31
	add	#-1, r6
.Ltmp243:
	.loc	4 0 31 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	106(r1), r12                    ; 2-byte Folded Reload
.Ltmp244:
	.loc	4 157 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:157:11
	add	r12, r12
.Ltmp245:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
.Ltmp246:
	.loc	4 156 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:156:11
	add	r8, r8
.Ltmp247:
	.loc	4 155 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:155:11
	clrc
	rrc	r11
.Ltmp248:
	.loc	4 129 19                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:129:19
	add	#-1, r9
.Ltmp249:
	.loc	4 129 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:129:5
	tst	r9
	mov	r6, 90(r1)                      ; 2-byte Folded Spill
	mov	r13, r12
	mov	r4, r10
	jne	.LBB0_66
.Ltmp250:
; %bb.67:                               ;   in Loop: Header=BB0_65 Depth=1
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r8, 104(r1)                     ; 2-byte Folded Spill
.Ltmp251:
	mov	r6, 84(r1)                      ; 2-byte Folded Spill
	mov	r14, 96(r1)                     ; 2-byte Folded Spill
.Ltmp252:
	mov	r13, 86(r1)                     ; 2-byte Folded Spill
	mov	r15, 90(r1)                     ; 2-byte Folded Spill
.Ltmp253:
	.loc	4 306 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:306:10
	mov	542(r1), r9
	mov	r4, 88(r1)                      ; 2-byte Folded Spill
.Ltmp254:
	mov	r9, r4
	swpb	r4
	sxt	r4
	rra	r4
	mov	94(r1), r5                      ; 2-byte Folded Reload
.Ltmp255:
	.loc	4 309 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:10
	mov	r5, r14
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
	mov	r9, 54(r1)                      ; 2-byte Folded Spill
	.loc	4 309 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:21
	mov	r4, r10
	mov	r4, r11
	mov	100(r1), r12                    ; 2-byte Folded Reload
.Ltmp256:
	mov	r5, r13
	mov	r14, 82(r1)                     ; 2-byte Folded Spill
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp257:
	mov	r12, r6
	mov	r13, r7
	mov	r14, 68(r1)                     ; 2-byte Folded Spill
	mov	r15, 72(r1)                     ; 2-byte Folded Spill
.Ltmp258:
	.loc	4 307 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:307:10
	mov	470(r1), r9
	mov	r9, r10
	swpb	r10
	sxt	r10
	rra	r10
	mov	88(r1), r13                     ; 2-byte Folded Reload
.Ltmp259:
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
	mov	98(r1), r12                     ; 2-byte Folded Reload
.Ltmp260:
	.loc	4 0 39 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:39
	mov	r14, 80(r1)                     ; 2-byte Folded Spill
	.loc	4 309 39                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:39
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp261:
	mov	r13, 50(r1)                     ; 2-byte Folded Spill
	mov	r14, 66(r1)                     ; 2-byte Folded Spill
	mov	r15, 70(r1)                     ; 2-byte Folded Spill
	.loc	4 309 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	add	r12, r6
.Ltmp262:
	cmp	r12, r6
	mov	#1, r12
	bic	r2, r12
	add	r13, r7
	mov	r12, 92(r1)                     ; 2-byte Folded Spill
	add	r12, r7
.Ltmp263:
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r6, 102(r1)                     ; 2-byte Folded Spill
.Ltmp264:
	.loc	4 312 45 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:312:45
	mov	r6, r12
	mov	r7, r13
	mov	#27193, r14
	mov	#1622, r15
	call	#__mspabi_mpyl
.Ltmp265:
	.loc	4 301 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:301:10
	mov	610(r1), r11
	.loc	4 301 40 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:301:40
	swpb	r11
	sxt	r11
	rra	r11
	.loc	4 302 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:302:10
	mov	538(r1), r6
	.loc	4 302 40 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:302:40
	swpb	r6
	sxt	r6
	rra	r6
	.loc	4 301 40 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:301:40
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
.Ltmp266:
	.loc	4 304 13                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:13
	mov	r11, r14
.Ltmp267:
	and	r5, r14
	.loc	4 302 40                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:302:40
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
.Ltmp268:
	.loc	4 304 24                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:24
	mov	r6, r15
	mov	88(r1), r5                      ; 2-byte Folded Reload
.Ltmp269:
	and	r5, r15
	.loc	4 304 19 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:19
	add	r14, r15
	mov	r11, 22(r1)                     ; 2-byte Folded Spill
.Ltmp270:
	.loc	4 304 13                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:13
	mov	r11, r8
	mov	100(r1), r14                    ; 2-byte Folded Reload
.Ltmp271:
	and	r14, r8
	.loc	4 304 24                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:24
	mov	r6, r14
.Ltmp272:
	.loc	4 0 24                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:24
	mov	98(r1), r11                     ; 2-byte Folded Reload
.Ltmp273:
	.loc	4 304 24                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:24
	and	r11, r14
	.loc	4 304 19                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:19
	add	r14, r8
.Ltmp274:
	cmp	r14, r8
	mov	#1, r9
	bic	r2, r9
	add	r15, r9
.Ltmp275:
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
.Ltmp276:
	cmp	r14, r8
	mov	#1, r12
	bic	r2, r12
	sub	r12, r9
.Ltmp277:
	sub	r14, r8
.Ltmp278:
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
	mov	r8, 20(r1)                      ; 2-byte Folded Spill
.Ltmp279:
	.loc	4 0 44 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:44
	mov	r9, 18(r1)                      ; 2-byte Folded Spill
.Ltmp280:
	mov	r10, 16(r1)                     ; 2-byte Folded Spill
	.loc	4 315 42                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:42
	mov	r10, r11
.Ltmp281:
	mov	#25609, r12
	mov	#4408, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
.Ltmp282:
	mov	r12, 52(r1)                     ; 2-byte Folded Spill
	mov	r13, 58(r1)                     ; 2-byte Folded Spill
	mov	r14, 62(r1)                     ; 2-byte Folded Spill
	mov	r15, 64(r1)                     ; 2-byte Folded Spill
	mov	50(r1), r13                     ; 2-byte Folded Reload
	.loc	4 309 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	cmp	r13, r7
	mov	r2, r12
	mov	r7, 74(r1)                      ; 2-byte Folded Spill
.Ltmp283:
	cmp	r13, r7
	jeq	.LBB0_69
.Ltmp284:
; %bb.68:                               ;   in Loop: Header=BB0_65 Depth=1
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r13
	bic	r12, r13
	mov	r13, 92(r1)                     ; 2-byte Folded Spill
.Ltmp285:
.LBB0_69:                               ;   in Loop: Header=BB0_65 Depth=1
	mov	96(r1), r13                     ; 2-byte Folded Reload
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
	mov	54(r1), r9                      ; 2-byte Folded Reload
	mov	r4, r10
	mov	r4, r11
	mov	104(r1), r12                    ; 2-byte Folded Reload
	mov	r14, 78(r1)                     ; 2-byte Folded Spill
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp286:
	mov	r12, r4
	mov	r13, r5
.Ltmp287:
	mov	r14, r7
	mov	r15, 54(r1)                     ; 2-byte Folded Spill
	mov	90(r1), r13                     ; 2-byte Folded Reload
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
.Ltmp288:
	mov	r14, r10
	mov	r15, 60(r1)                     ; 2-byte Folded Spill
	.loc	4 308 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	add	r12, r4
.Ltmp289:
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r4, r14
.Ltmp290:
	.loc	4 308 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	cmp	r12, r4
	mov	#1, r4
	bic	r2, r4
	add	r13, r5
	add	r4, r5
.Ltmp291:
	cmp	r13, r5
	mov	r2, r12
	cmp	r13, r5
	jeq	.LBB0_71
.Ltmp292:
; %bb.70:                               ;   in Loop: Header=BB0_65 Depth=1
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r4
	bic	r12, r4
.Ltmp293:
.LBB0_71:                               ;   in Loop: Header=BB0_65 Depth=1
	mov	r14, r12
	.loc	4 311 45 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:311:45
	mov	r12, 48(r1)                     ; 2-byte Folded Spill
	mov	r5, r13
	mov	#27193, r14
.Ltmp294:
	mov	#1622, r15
	call	#__mspabi_mpyl
.Ltmp295:
	.loc	4 0 45 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:45
	mov	22(r1), r8                      ; 2-byte Folded Reload
	.loc	4 303 13 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:13
	mov	r8, r14
	mov	96(r1), r15                     ; 2-byte Folded Reload
	and	r15, r14
	.loc	4 303 24 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:24
	mov	r6, r15
	mov	90(r1), r11                     ; 2-byte Folded Reload
	and	r11, r15
	.loc	4 303 19                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:19
	add	r14, r15
	.loc	4 303 13                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:13
	mov	104(r1), r14                    ; 2-byte Folded Reload
	and	r14, r8
	.loc	4 303 24                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:24
	mov	106(r1), r14                    ; 2-byte Folded Reload
	and	r14, r6
.Ltmp296:
	.loc	4 303 19                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:19
	add	r6, r8
.Ltmp297:
	cmp	r6, r8
	mov	#1, r9
	bic	r2, r9
	add	r15, r9
.Ltmp298:
	.loc	4 308 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	add	r10, r7
	cmp	r10, r7
	mov	r2, 56(r1)                      ; 2-byte Folded Spill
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
	add	r7, r4
.Ltmp301:
	cmp	r7, r4
	mov	r2, 50(r1)                      ; 2-byte Folded Spill
	mov	68(r1), r13                     ; 2-byte Folded Reload
	mov	66(r1), r15                     ; 2-byte Folded Reload
	.loc	4 309 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	add	r15, r13
	mov	92(r1), r12                     ; 2-byte Folded Reload
	add	r13, r12
.Ltmp302:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r12, 92(r1)                     ; 2-byte Folded Spill
.Ltmp303:
	.loc	4 309 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	cmp	r13, r12
	mov	r2, 68(r1)                      ; 2-byte Folded Spill
	cmp	r15, r13
	mov	r2, r7
	.loc	4 311 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:311:8
	sub	r14, r8
.Ltmp304:
	.loc	4 0 8 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	102(r1), r12                    ; 2-byte Folded Reload
	mov	52(r1), r13                     ; 2-byte Folded Reload
	.loc	4 315 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	add	r13, r12
	cmp	r13, r12
	mov	r2, r6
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
	mov	r8, 22(r1)                      ; 2-byte Folded Spill
.Ltmp305:
	.loc	4 0 44 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:44
	mov	r9, 14(r1)                      ; 2-byte Folded Spill
.Ltmp306:
	mov	r10, 12(r1)                     ; 2-byte Folded Spill
	.loc	4 314 42                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:42
	mov	r10, r11
	mov	#25609, r12
	mov	#4408, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
.Ltmp307:
	.loc	4 0 42                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:42
	mov	48(r1), r11                     ; 2-byte Folded Reload
	.loc	4 314 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:8
	add	r12, r11
.Ltmp308:
	cmp	r12, r11
	mov	#1, r11
.Ltmp309:
	bic	r2, r11
	add	r13, r5
.Ltmp310:
	add	r11, r5
.Ltmp311:
	cmp	r13, r5
	mov	r2, r12
	mov	r5, 102(r1)                     ; 2-byte Folded Spill
.Ltmp312:
	cmp	r13, r5
	jeq	.LBB0_73
.Ltmp313:
; %bb.72:                               ;   in Loop: Header=BB0_65 Depth=1
	.loc	4 0 8                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	#1, r11
	bic	r12, r11
.Ltmp314:
.LBB0_73:                               ;   in Loop: Header=BB0_65 Depth=1
	.loc	4 315 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	mov	#1, r12
	bic	r6, r12
	mov	74(r1), r6                      ; 2-byte Folded Reload
	mov	58(r1), r10                     ; 2-byte Folded Reload
	add	r10, r6
	add	r12, r6
	cmp	r10, r6
	mov	r2, r13
	cmp	r10, r6
	jeq	.LBB0_75
.Ltmp315:
; %bb.74:                               ;   in Loop: Header=BB0_65 Depth=1
	.loc	4 0 8 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	#1, r12
	bic	r13, r12
.Ltmp316:
.LBB0_75:                               ;   in Loop: Header=BB0_65 Depth=1
	mov	54(r1), r13                     ; 2-byte Folded Reload
	mov	60(r1), r10                     ; 2-byte Folded Reload
	add	r13, r10
	mov	#1, r13
	mov	56(r1), r9                      ; 2-byte Folded Reload
	bic	r9, r13
	add	r10, r13
	mov	72(r1), r10                     ; 2-byte Folded Reload
	mov	70(r1), r9                      ; 2-byte Folded Reload
	add	r10, r9
	mov	#1, r10
	bic	r7, r10
	add	r9, r10
	mov	#1, r9
	mov	68(r1), r8                      ; 2-byte Folded Reload
	bic	r8, r9
	add	r10, r9
.Ltmp317:
	mov	#1, r10
	mov	50(r1), r8                      ; 2-byte Folded Reload
	bic	r8, r10
	add	r13, r10
.Ltmp318:
	mov	92(r1), r7                      ; 2-byte Folded Reload
	mov	62(r1), r13                     ; 2-byte Folded Reload
	.loc	4 315 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	add	r13, r7
	cmp	r13, r7
	mov	r2, r13
	mov	64(r1), r5                      ; 2-byte Folded Reload
	add	r9, r5
	.loc	4 314 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:8
	add	r14, r4
.Ltmp319:
	add	r4, r11
.Ltmp320:
	cmp	r14, r4
	mov	r2, r14
	cmp	r4, r11
	mov	r2, r9
.Ltmp321:
	.loc	4 315 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	mov	#1, r8
	bic	r13, r8
	add	r5, r8
	.loc	4 314 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:8
	add	r10, r15
	mov	#1, r13
	bic	r14, r13
	add	r15, r13
	mov	#1, r10
.Ltmp322:
	bic	r9, r10
	add	r13, r10
.Ltmp323:
	.loc	4 315 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	add	r7, r12
	cmp	r7, r12
	mov	#1, r14
	bic	r2, r14
	add	r8, r14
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
.Ltmp324:
	mov	r14, r13
	add	r13, r13
	add	r13, r13
	mov	r12, r4
	swpb	r4
	mov.b	r4, r4
	clrc
	rrc	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	bis	r13, r4
.Ltmp325:
	add	r11, r11
	mov	102(r1), r13                    ; 2-byte Folded Reload
	swpb	r13
	add	r11, r11
	mov.b	r13, r13
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	bis	r11, r13
.Ltmp326:
	add	r12, r12
	swpb	r6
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
	mov	r10, r15
	rra	r15
.Ltmp329:
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
.Ltmp330:
	mov	r14, r11
	rra	r11
.Ltmp331:
	clr	r12
	jmp	.LBB0_77
.Ltmp332:
.LBB0_76:                               ;   in Loop: Header=BB0_77 Depth=2
	mov	r14, 26(r1)                     ; 2-byte Folded Spill
	mov	62(r1), r10                     ; 2-byte Folded Reload
.Ltmp333:
	.loc	4 324 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:324:21
	mov	36(r1), r13                     ; 2-byte Folded Reload
	mov	r13, 0(r10)
	mov	102(r1), r13                    ; 2-byte Folded Reload
	.loc	4 324 35 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:324:35
	mov	r13, r11
	and	#16383, r11
	.loc	4 324 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:324:21
	mov	r11, 2(r10)
	mov	54(r1), r15                     ; 2-byte Folded Reload
	.loc	4 325 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:325:21
	mov	r12, 0(r15)
.Ltmp334:
	.loc	4 325 35 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:325:35
	mov	r6, r12
.Ltmp335:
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
	mov	60(r1), r4                      ; 2-byte Folded Reload
	add	r12, r4
	mov	72(r1), r7                      ; 2-byte Folded Reload
	mov	28(r1), r12                     ; 2-byte Folded Reload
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
	add	r4, r8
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
	mov	48(r1), r4                      ; 2-byte Folded Reload
	add	r9, r4
	cmp	r9, r4
	mov	r2, r10
	mov	32(r1), r12                     ; 2-byte Folded Reload
	.loc	4 323 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	add	r7, r12
	cmp	r7, r12
	mov	r2, r9
	mov	42(r1), r5                      ; 2-byte Folded Reload
	.loc	4 323 49 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	add	r12, r5
	cmp	r12, r5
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
	mov	74(r1), r14                     ; 2-byte Folded Reload
	add	r5, r14
	cmp	r5, r14
	mov	#1, r12
	bic	r2, r12
	add	r11, r12
	mov	64(r1), r11                     ; 2-byte Folded Reload
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	add	r4, r11
.Ltmp336:
	cmp	r4, r11
	mov	#1, r10
	bic	r2, r10
	add	r9, r10
.Ltmp337:
	.loc	4 323 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:12
	mov	30(r1), r15                     ; 2-byte Folded Reload
	add	r15, r12
	mov	34(r1), r8                      ; 2-byte Folded Reload
	add	r14, r8
	cmp	r14, r8
	mov	#1, r15
	bic	r2, r15
	add	r12, r15
	mov	26(r1), r9                      ; 2-byte Folded Reload
	add	r8, r9
.Ltmp338:
	cmp	r8, r9
	mov	#1, r14
	bic	r2, r14
	add	r15, r14
.Ltmp339:
	.loc	4 0 0 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:0
	mov	r10, r12
	add	r12, r12
	add	r12, r12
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
	bis	r12, r7
.Ltmp340:
	mov	r14, r12
	add	r12, r12
	add	r12, r12
	mov	r9, r4
	swpb	r4
	mov.b	r4, r4
	clrc
	rrc	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	bis	r12, r4
.Ltmp341:
	add	r11, r11
.Ltmp342:
	swpb	r13
	add	r11, r11
	mov.b	r13, r13
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	bis	r11, r13
.Ltmp343:
	add	r9, r9
	swpb	r6
	add	r9, r9
	mov.b	r6, r6
	clrc
	rrc	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	bis	r9, r6
.Ltmp344:
	swpb	r10
.Ltmp345:
	sxt	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
.Ltmp346:
	mov	r10, r15
	rra	r15
.Ltmp347:
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
.Ltmp348:
	mov	r14, r11
	rra	r11
.Ltmp349:
	mov	92(r1), r12                     ; 2-byte Folded Reload
.Ltmp350:
	.loc	4 319 19 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:319:19
	add	#4, r12
.Ltmp351:
	.loc	4 319 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:319:5
	cmp	#68, r12
	jeq	.LBB0_89
.Ltmp352:
.LBB0_77:                               ;   Parent Loop BB0_65 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
.Ltmp353:
	mov	r11, 66(r1)                     ; 2-byte Folded Spill
.Ltmp354:
	mov	r15, 68(r1)                     ; 2-byte Folded Spill
.Ltmp355:
	mov	r10, 70(r1)                     ; 2-byte Folded Spill
.Ltmp356:
	mov	r14, 72(r1)                     ; 2-byte Folded Spill
.Ltmp357:
	mov	r6, 74(r1)                      ; 2-byte Folded Spill
.Ltmp358:
	mov	r1, r14
	add	#540, r14
.Ltmp359:
	.loc	4 320 14 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:320:14
	add	r12, r14
	mov	6(r14), r9
	mov	r9, r5
	swpb	r5
	sxt	r5
	rra	r5
	rra	r5
.Ltmp360:
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	mov	r14, 62(r1)                     ; 2-byte Folded Spill
	mov	4(r14), r8
	mov	r8, 40(r1)                      ; 2-byte Folded Spill
	mov	r9, 42(r1)                      ; 2-byte Folded Spill
	.loc	4 322 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:26
	mov	r5, r10
	mov	r5, r11
	mov	r12, r6
.Ltmp361:
	mov	104(r1), r12                    ; 2-byte Folded Reload
	mov	96(r1), r13                     ; 2-byte Folded Reload
	mov	78(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp362:
	mov	r12, 50(r1)                     ; 2-byte Folded Spill
	mov	r13, 64(r1)                     ; 2-byte Folded Spill
	mov	r14, 58(r1)                     ; 2-byte Folded Spill
	mov	r15, 60(r1)                     ; 2-byte Folded Spill
	mov	r1, r12
	add	#468, r12
.Ltmp363:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r6, 92(r1)                      ; 2-byte Folded Spill
.Ltmp364:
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
	mov	r8, 32(r1)                      ; 2-byte Folded Spill
	mov	r9, 38(r1)                      ; 2-byte Folded Spill
	.loc	4 322 44                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:44
	mov	r6, r10
	mov	r6, r11
	mov	106(r1), r12                    ; 2-byte Folded Reload
	mov	90(r1), r13                     ; 2-byte Folded Reload
	mov	76(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp365:
	mov	r14, 56(r1)                     ; 2-byte Folded Spill
	mov	r15, 52(r1)                     ; 2-byte Folded Spill
	mov	102(r1), r14                    ; 2-byte Folded Reload
	mov	50(r1), r15                     ; 2-byte Folded Reload
	.loc	4 322 31 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	add	r15, r14
	.loc	4 322 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:49
	add	r14, r12
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
.Ltmp366:
	cmp	r14, r12
	mov	r2, r12
	.loc	4 322 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	cmp	r15, r14
	mov	#1, r14
	bic	r2, r14
	mov	64(r1), r15                     ; 2-byte Folded Reload
	add	r15, r7
.Ltmp367:
	add	r14, r7
	cmp	r15, r7
	mov	r15, r11
	mov	r2, r15
	cmp	r11, r7
	jeq	.LBB0_79
.Ltmp368:
; %bb.78:                               ;   in Loop: Header=BB0_77 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r14
	bic	r15, r14
.Ltmp369:
.LBB0_79:                               ;   in Loop: Header=BB0_77 Depth=2
	mov	r14, 46(r1)                     ; 2-byte Folded Spill
	.loc	4 322 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:49
	mov	#1, r14
	bic	r12, r14
	add	r7, r13
	add	r14, r13
	cmp	r7, r13
	mov	r2, r12
	mov	r13, 64(r1)                     ; 2-byte Folded Spill
	cmp	r7, r13
	jeq	.LBB0_81
.Ltmp370:
; %bb.80:                               ;   in Loop: Header=BB0_77 Depth=2
	.loc	4 0 49                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:49
	mov	#1, r14
	bic	r12, r14
.Ltmp371:
.LBB0_81:                               ;   in Loop: Header=BB0_77 Depth=2
	mov	r14, 50(r1)                     ; 2-byte Folded Spill
	mov	92(r1), r12                     ; 2-byte Folded Reload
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
	mov	r8, 30(r1)                      ; 2-byte Folded Spill
	mov	r9, 34(r1)                      ; 2-byte Folded Spill
	.loc	4 322 82                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:82
	mov	r7, r10
	mov	r7, r11
	mov	22(r1), r12                     ; 2-byte Folded Reload
	mov	14(r1), r13                     ; 2-byte Folded Reload
	mov	12(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp372:
	mov	r14, 48(r1)                     ; 2-byte Folded Spill
	mov	r15, 44(r1)                     ; 2-byte Folded Spill
	mov	102(r1), r14                    ; 2-byte Folded Reload
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	add	r14, r12
.Ltmp373:
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	r12, 36(r1)                     ; 2-byte Folded Spill
.Ltmp374:
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	cmp	r14, r12
	mov	#1, r14
	bic	r2, r14
	mov	64(r1), r15                     ; 2-byte Folded Reload
	add	r15, r13
	add	r14, r13
.Ltmp375:
	cmp	r15, r13
	mov	r2, r12
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
.Ltmp376:
	cmp	r15, r13
	jeq	.LBB0_83
.Ltmp377:
; %bb.82:                               ;   in Loop: Header=BB0_77 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r14
	bic	r12, r14
.Ltmp378:
.LBB0_83:                               ;   in Loop: Header=BB0_77 Depth=2
	mov	r14, 64(r1)                     ; 2-byte Folded Spill
	.loc	4 323 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:26
	mov	40(r1), r8                      ; 2-byte Folded Reload
	mov	42(r1), r9                      ; 2-byte Folded Reload
	mov	r5, r10
	mov	r5, r11
	mov	100(r1), r12                    ; 2-byte Folded Reload
	mov	94(r1), r13                     ; 2-byte Folded Reload
	mov	82(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp379:
	mov	r12, 24(r1)                     ; 2-byte Folded Spill
	mov	r13, 26(r1)                     ; 2-byte Folded Spill
	mov	r14, 28(r1)                     ; 2-byte Folded Spill
	mov	r15, 40(r1)                     ; 2-byte Folded Spill
	.loc	4 323 44 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:44
	mov	32(r1), r8                      ; 2-byte Folded Reload
	mov	38(r1), r9                      ; 2-byte Folded Reload
	mov	r6, r10
	mov	r6, r11
	mov	98(r1), r12                     ; 2-byte Folded Reload
	mov	88(r1), r13                     ; 2-byte Folded Reload
	mov	80(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp380:
	mov	r12, r5
	mov	r13, r6
	mov	r14, 42(r1)                     ; 2-byte Folded Spill
	mov	r15, 38(r1)                     ; 2-byte Folded Spill
	mov	74(r1), r13                     ; 2-byte Folded Reload
	mov	24(r1), r14                     ; 2-byte Folded Reload
	.loc	4 323 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	add	r14, r13
	.loc	4 323 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	add	r13, r5
	cmp	r13, r5
	mov	r2, r12
	.loc	4 323 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	cmp	r14, r13
	mov	#1, r14
	bic	r2, r14
	mov	26(r1), r13                     ; 2-byte Folded Reload
	add	r13, r4
.Ltmp381:
	add	r14, r4
	cmp	r13, r4
	mov	r13, r15
	mov	r2, r13
	cmp	r15, r4
	jeq	.LBB0_85
.Ltmp382:
; %bb.84:                               ;   in Loop: Header=BB0_77 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r14
	bic	r13, r14
.Ltmp383:
.LBB0_85:                               ;   in Loop: Header=BB0_77 Depth=2
	mov	r14, 32(r1)                     ; 2-byte Folded Spill
	.loc	4 323 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	mov	#1, r13
	bic	r12, r13
	add	r4, r6
	add	r13, r6
	cmp	r4, r6
	mov	r2, r12
	cmp	r4, r6
	jeq	.LBB0_87
.Ltmp384:
; %bb.86:                               ;   in Loop: Header=BB0_77 Depth=2
	.loc	4 0 49                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:49
	mov	#1, r13
	bic	r12, r13
.Ltmp385:
.LBB0_87:                               ;   in Loop: Header=BB0_77 Depth=2
	mov	r13, 74(r1)                     ; 2-byte Folded Spill
.Ltmp386:
	.loc	4 323 82                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:82
	mov	30(r1), r8                      ; 2-byte Folded Reload
	mov	34(r1), r9                      ; 2-byte Folded Reload
	mov	r7, r10
	mov	r7, r11
	mov	20(r1), r12                     ; 2-byte Folded Reload
	mov	18(r1), r13                     ; 2-byte Folded Reload
	mov	16(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp387:
	mov	r14, 34(r1)                     ; 2-byte Folded Spill
	mov	r15, 30(r1)                     ; 2-byte Folded Spill
	.loc	4 323 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:12
	add	r5, r12
.Ltmp388:
	cmp	r5, r12
	mov	#1, r14
	bic	r2, r14
	add	r6, r13
	add	r14, r13
.Ltmp389:
	cmp	r6, r13
	mov	r2, r11
	cmp	r6, r13
	mov	r13, r6
.Ltmp390:
	jne	.LBB0_88
	br	#.LBB0_76
.Ltmp391:
.LBB0_88:                               ;   in Loop: Header=BB0_77 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r14
	bic	r11, r14
	br	#.LBB0_76
.Ltmp392:
.LBB0_89:                               ;   in Loop: Header=BB0_65 Depth=1
	.loc	4 330 35 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:330:35
	mov	r6, 536(r1)
	.loc	4 329 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:329:35
	mov	r13, 608(r1)
	.loc	4 330 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:330:35
	mov	r4, 538(r1)
	.loc	4 329 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:329:35
	mov	r7, 610(r1)
.Ltmp393:
	.loc	4 0 35 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:35
	mov	0(r1), r7                       ; 2-byte Folded Reload
.Ltmp394:
	.loc	4 377 23 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:23
	mov	r7, r4
.Ltmp395:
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
	mov	94(r1), r9                      ; 2-byte Folded Reload
	mov	82(r1), r10                     ; 2-byte Folded Reload
.Ltmp396:
	mov	r10, r11
.Ltmp397:
	.loc	4 0 21 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:21
	mov	4(r1), r12                      ; 2-byte Folded Reload
.Ltmp398:
	.loc	4 378 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:21
	mov	r7, r13
.Ltmp399:
	mov	r4, r14
.Ltmp400:
	mov	r4, r15
.Ltmp401:
	call	#__mspabi_mpyll
.Ltmp402:
	mov	r12, r6
.Ltmp403:
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
	mov	r14, 92(r1)                     ; 2-byte Folded Spill
	mov	r15, 74(r1)                     ; 2-byte Folded Spill
	mov	8(r1), r12                      ; 2-byte Folded Reload
.Ltmp404:
	.loc	4 377 41 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:41
	mov	r12, r5
	mov	r12, r13
.Ltmp405:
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
	mov	98(r1), r8                      ; 2-byte Folded Reload
	mov	88(r1), r9                      ; 2-byte Folded Reload
	mov	80(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	6(r1), r12                      ; 2-byte Folded Reload
.Ltmp406:
	mov	r5, r14
	mov	r5, r15
	call	#__mspabi_mpyll
.Ltmp407:
	mov	r13, 66(r1)                     ; 2-byte Folded Spill
	mov	r14, 70(r1)                     ; 2-byte Folded Spill
	mov	r15, 72(r1)                     ; 2-byte Folded Spill
	.loc	4 378 26 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	add	r12, r6
	cmp	r12, r6
	mov	r2, 64(r1)                      ; 2-byte Folded Spill
	.loc	4 377 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:21
	mov	104(r1), r8                     ; 2-byte Folded Reload
	mov	96(r1), r9                      ; 2-byte Folded Reload
	mov	78(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	4(r1), r12                      ; 2-byte Folded Reload
	mov	r7, r13
	mov	r4, r14
	mov	r4, r15
	call	#__mspabi_mpyll
.Ltmp408:
	mov	r12, r6
	mov	r13, r7
.Ltmp409:
	mov	r14, r4
	mov	r15, 68(r1)                     ; 2-byte Folded Spill
	.loc	4 377 39 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:39
	mov	106(r1), r8                     ; 2-byte Folded Reload
	mov	90(r1), r9                      ; 2-byte Folded Reload
	mov	76(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	6(r1), r12                      ; 2-byte Folded Reload
	mov	8(r1), r13                      ; 2-byte Folded Reload
	mov	r5, r14
	mov	r5, r15
	call	#__mspabi_mpyll
.Ltmp410:
	.loc	4 0 39                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:39
	mov	r7, r8
	.loc	4 377 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:26
	add	r12, r6
.Ltmp411:
	cmp	r12, r6
	mov	#1, r11
	bic	r2, r11
	add	r13, r8
	add	r11, r8
.Ltmp412:
	cmp	r13, r8
	mov	r2, r12
	cmp	r13, r8
	jeq	.LBB0_91
.Ltmp413:
; %bb.90:                               ;   in Loop: Header=BB0_65 Depth=1
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r11
	bic	r12, r11
.Ltmp414:
.LBB0_91:                               ;   in Loop: Header=BB0_65 Depth=1
	.loc	4 378 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	mov	#1, r12
	mov	64(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r12
	mov	102(r1), r6                     ; 2-byte Folded Reload
.Ltmp415:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	66(r1), r10                     ; 2-byte Folded Reload
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	add	r10, r6
	add	r12, r6
	cmp	r10, r6
	mov	r2, r13
	cmp	r10, r6
	jeq	.LBB0_93
.Ltmp416:
; %bb.92:                               ;   in Loop: Header=BB0_65 Depth=1
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r12
	bic	r13, r12
.Ltmp417:
.LBB0_93:                               ;   in Loop: Header=BB0_65 Depth=1
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	mov	74(r1), r13                     ; 2-byte Folded Reload
	mov	72(r1), r5                      ; 2-byte Folded Reload
	add	r13, r5
	mov	92(r1), r7                      ; 2-byte Folded Reload
	mov	70(r1), r13                     ; 2-byte Folded Reload
	add	r13, r7
	cmp	r13, r7
	mov	r2, r13
	.loc	4 377 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:26
	add	r14, r4
	add	r4, r11
.Ltmp418:
	cmp	r14, r4
	mov	r2, r14
	cmp	r4, r11
	mov	r2, r10
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	mov	#1, r9
	bic	r13, r9
	add	r5, r9
	.loc	4 377 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:26
	mov	68(r1), r13                     ; 2-byte Folded Reload
	add	r13, r15
	mov	#1, r13
	bic	r14, r13
	add	r15, r13
	mov	#1, r14
	bic	r10, r14
	add	r13, r14
.Ltmp419:
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	add	r7, r12
	cmp	r7, r12
	mov	#1, r7
	bic	r2, r7
	add	r9, r7
	.loc	4 0 0 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:0
	mov	r14, r13
	add	r13, r13
	add	r13, r13
	mov	r11, r9
	swpb	r9
	mov.b	r9, r9
	clrc
	rrc	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	bis	r13, r9
.Ltmp420:
	mov	r7, r13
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
.Ltmp421:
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
.Ltmp422:
	add	r12, r12
	swpb	r6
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
.Ltmp423:
	mov	r6, r15
.Ltmp424:
	clr	r6
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
.Ltmp425:
	mov	r14, 92(r1)                     ; 2-byte Folded Spill
.Ltmp426:
	rra	r14
.Ltmp427:
	swpb	r7
	sxt	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
.Ltmp428:
	mov	r7, r12
	rra	r12
.Ltmp429:
	jmp	.LBB0_95
.Ltmp430:
.LBB0_94:                               ;   in Loop: Header=BB0_95 Depth=2
	mov	64(r1), r15                     ; 2-byte Folded Reload
.Ltmp431:
	.loc	4 387 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:387:21
	mov	r12, 0(r15)
	.loc	4 387 35 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:387:35
	mov	r13, r12
.Ltmp432:
	and	#16383, r12
	.loc	4 387 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:387:21
	mov	r12, 2(r15)
	mov	56(r1), r14                     ; 2-byte Folded Reload
	.loc	4 388 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:388:21
	mov	48(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 0(r14)
.Ltmp433:
	.loc	4 388 35 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:388:35
	mov	r4, r12
	and	#16383, r12
	.loc	4 388 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:388:21
	mov	r12, 2(r14)
	mov	92(r1), r15                     ; 2-byte Folded Reload
	mov	38(r1), r12                     ; 2-byte Folded Reload
	.loc	4 385 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	add	r12, r15
	cmp	r12, r15
	mov	r2, r6
	mov	68(r1), r12                     ; 2-byte Folded Reload
	mov	50(r1), r8                      ; 2-byte Folded Reload
	add	r12, r8
	mov	58(r1), r12                     ; 2-byte Folded Reload
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	add	r12, r7
.Ltmp434:
	cmp	r12, r7
	mov	r2, r14
	mov	66(r1), r9                      ; 2-byte Folded Reload
	mov	62(r1), r12                     ; 2-byte Folded Reload
	add	r9, r12
	.loc	4 385 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	add	r15, r10
	cmp	r15, r10
	mov	r2, r5
	mov	52(r1), r15                     ; 2-byte Folded Reload
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	add	r7, r15
	cmp	r7, r15
	mov	r2, 92(r1)                      ; 2-byte Folded Spill
	mov	54(r1), r7                      ; 2-byte Folded Reload
	.loc	4 386 12 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r15, r7
	cmp	r15, r7
	mov	r2, 74(r1)                      ; 2-byte Folded Spill
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	mov	#1, r9
	bic	r14, r9
	add	r12, r9
	mov	102(r1), r15                    ; 2-byte Folded Reload
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r7, r15
.Ltmp435:
	cmp	r7, r15
	mov	r2, r7
	mov	46(r1), r14                     ; 2-byte Folded Reload
	.loc	4 385 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	add	r10, r14
	cmp	r10, r14
	mov	r2, r12
	.loc	4 385 31 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	mov	#1, r10
	bic	r6, r10
	add	r8, r10
	mov	#1, r6
	bic	r5, r6
	add	r10, r6
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	mov	44(r1), r10                     ; 2-byte Folded Reload
	add	r10, r6
	mov	#1, r10
	bic	r12, r10
	add	r6, r10
	add	r14, r11
.Ltmp436:
	cmp	r14, r11
	mov	#1, r6
	bic	r2, r6
	add	r10, r6
.Ltmp437:
	.loc	4 386 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	mov	#1, r12
	bic	r7, r12
	mov	#1, r14
	mov	74(r1), r10                     ; 2-byte Folded Reload
	bic	r10, r14
	.loc	4 386 31 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	mov	#1, r7
	mov	92(r1), r10                     ; 2-byte Folded Reload
	bic	r10, r7
	add	r9, r7
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	mov	60(r1), r10                     ; 2-byte Folded Reload
	add	r10, r7
	add	r14, r7
	add	r12, r7
.Ltmp438:
	.loc	4 0 0                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:0
	mov	r6, r12
	add	r12, r12
	add	r12, r12
	mov	r11, r9
	swpb	r9
	mov.b	r9, r9
	clrc
	rrc	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	bis	r12, r9
.Ltmp439:
	mov	r7, r12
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
.Ltmp440:
	add	r11, r11
.Ltmp441:
	swpb	r13
	add	r11, r11
	mov.b	r13, r13
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	bis	r11, r13
.Ltmp442:
	add	r15, r15
	swpb	r4
	add	r15, r15
	mov.b	r4, r4
	clrc
	rrc	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	bis	r15, r4
.Ltmp443:
	swpb	r6
.Ltmp444:
	sxt	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
.Ltmp445:
	mov	r6, 92(r1)                      ; 2-byte Folded Spill
.Ltmp446:
	mov	r6, r14
	rra	r14
.Ltmp447:
	swpb	r7
	sxt	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
.Ltmp448:
	mov	r7, r12
	rra	r12
.Ltmp449:
	mov	72(r1), r6                      ; 2-byte Folded Reload
.Ltmp450:
	.loc	4 382 19 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:382:19
	add	#4, r6
.Ltmp451:
	.loc	4 382 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:382:5
	cmp	#68, r6
	mov	r13, r8
	mov	r4, r15
	jne	.LBB0_95
	br	#.LBB0_64
.Ltmp452:
.LBB0_95:                               ;   Parent Loop BB0_65 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r12, 66(r1)                     ; 2-byte Folded Spill
.Ltmp453:
	mov	r14, 68(r1)                     ; 2-byte Folded Spill
.Ltmp454:
	mov	r8, 70(r1)                      ; 2-byte Folded Spill
.Ltmp455:
	mov	r9, 74(r1)                      ; 2-byte Folded Spill
.Ltmp456:
	mov	r1, r12
	add	#396, r12
.Ltmp457:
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
	mov	94(r1), r13                     ; 2-byte Folded Reload
	mov	82(r1), r14                     ; 2-byte Folded Reload
	mov	r15, r4
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp458:
	mov	r13, 52(r1)                     ; 2-byte Folded Spill
	mov	r14, 58(r1)                     ; 2-byte Folded Spill
	mov	r15, 62(r1)                     ; 2-byte Folded Spill
	mov	r1, r13
	add	#324, r13
.Ltmp459:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r6, 72(r1)                      ; 2-byte Folded Spill
.Ltmp460:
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
	add	r12, r4
	mov	r4, 102(r1)                     ; 2-byte Folded Spill
	cmp	r12, r4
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
	mov	98(r1), r12                     ; 2-byte Folded Reload
	mov	88(r1), r13                     ; 2-byte Folded Reload
	mov	80(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp461:
	mov	r13, r4
	mov	r14, 54(r1)                     ; 2-byte Folded Spill
	mov	r15, 60(r1)                     ; 2-byte Folded Spill
	mov	52(r1), r15                     ; 2-byte Folded Reload
	mov	102(r1), r13                    ; 2-byte Folded Reload
	.loc	4 386 12 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r13, r12
.Ltmp462:
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	r12, 48(r1)                     ; 2-byte Folded Spill
.Ltmp463:
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	cmp	r13, r12
	mov	#1, r13
	bic	r2, r13
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	mov	#1, r14
	mov	38(r1), r12                     ; 2-byte Folded Reload
	bic	r12, r14
	add	r15, r5
.Ltmp464:
	add	r14, r5
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r5, r4
	add	r13, r4
.Ltmp465:
	cmp	r5, r4
	mov	r2, r12
	cmp	r5, r4
	jeq	.LBB0_97
.Ltmp466:
; %bb.96:                               ;   in Loop: Header=BB0_95 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r13
	bic	r12, r13
.Ltmp467:
.LBB0_97:                               ;   in Loop: Header=BB0_95 Depth=2
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	cmp	r15, r5
	mov	r2, r12
	cmp	r15, r5
	mov	96(r1), r13                     ; 2-byte Folded Reload
	jeq	.LBB0_99
.Ltmp468:
; %bb.98:                               ;   in Loop: Header=BB0_95 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r14
	bic	r12, r14
.Ltmp469:
.LBB0_99:                               ;   in Loop: Header=BB0_95 Depth=2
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
.Ltmp470:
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
	mov	90(r1), r13                     ; 2-byte Folded Reload
	mov	76(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp471:
	mov	r14, 46(r1)                     ; 2-byte Folded Spill
	mov	r15, 44(r1)                     ; 2-byte Folded Spill
	mov	70(r1), r15                     ; 2-byte Folded Reload
	mov	36(r1), r14                     ; 2-byte Folded Reload
	.loc	4 385 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	add	r14, r15
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	add	r15, r12
.Ltmp472:
	cmp	r15, r12
	mov	r2, r9
	.loc	4 385 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	cmp	r14, r15
	mov	#1, r10
	bic	r2, r10
	mov	74(r1), r15                     ; 2-byte Folded Reload
	add	r5, r15
	add	r10, r15
	cmp	r5, r15
	mov	r2, r11
	cmp	r5, r15
	jeq	.LBB0_101
.Ltmp473:
; %bb.100:                              ;   in Loop: Header=BB0_95 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r10
	bic	r11, r10
.Ltmp474:
.LBB0_101:                              ;   in Loop: Header=BB0_95 Depth=2
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	mov	#1, r11
	bic	r9, r11
	add	r15, r13
	add	r11, r13
.Ltmp475:
	cmp	r15, r13
	mov	r2, r9
	cmp	r15, r13
	jeq	.LBB0_94
.Ltmp476:
; %bb.102:                              ;   in Loop: Header=BB0_95 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r11
	bic	r9, r11
	jmp	.LBB0_94
.Ltmp477:
.LBB0_103:
	.loc	4 165 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:165:10
	mov	98(r1), r13                     ; 2-byte Folded Reload
.Ltmp478:
	mov	r13, 320(r1)
.Ltmp479:
	.loc	4 164 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:164:10
	mov	r12, 316(r1)
	.loc	4 163 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:163:10
	mov	106(r1), r12                    ; 2-byte Folded Reload
	mov	r12, 312(r1)
.Ltmp480:
	.loc	4 162 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:162:10
	mov	104(r1), r12                    ; 2-byte Folded Reload
	mov	r12, 308(r1)
	.loc	4 165 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:165:10
	mov	88(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 322(r1)
	.loc	4 164 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:164:10
	mov	r14, 318(r1)
	.loc	4 163 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:163:10
	mov	90(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 314(r1)
	.loc	4 162 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:162:10
	mov	96(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 310(r1)
.Ltmp481:
	.loc	4 0 10 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:10
	mov	r1, r12
	add	#620, r12
	mov	r1, r13
	add	#540, r13
.Ltmp482:
	.loc	4 75 52 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:75:52
	mov	#72, r14
	call	#memcpy
.Ltmp483:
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
.Ltmp484:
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
.Ltmp485:
	.loc	4 78 19                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:19
	add	#4, r12
.Ltmp486:
	.loc	4 78 5                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:5
	cmp	#72, r12
	jne	.LBB0_104
.Ltmp487:
; %bb.105:
	.loc	4 80 25 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:80:25
	swpb	r9
.Ltmp488:
	sxt	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	.loc	4 80 18 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:80:18
	mov	r9, 614(r1)
	mov	r9, 612(r1)
	clr	r12
	.loc	4 82 19 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:82:19
	mov	614(r1), r13
.Ltmp489:
	mov	612(r1), r14
.Ltmp490:
.LBB0_106:                              ; =>This Inner Loop Header: Depth=1
	.loc	4 0 19 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:19
	mov	r1, r15
	add	#620, r15
.Ltmp491:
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
.Ltmp492:
	.loc	4 83 19                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:19
	add	#4, r12
.Ltmp493:
	.loc	4 83 5                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:5
	cmp	#72, r12
	jne	.LBB0_106
.Ltmp494:
; %bb.107:
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	622(r1), r12
	mov	620(r1), r15
	clr	r13
.Ltmp495:
.LBB0_108:                              ; =>This Inner Loop Header: Depth=1
	mov	r1, r14
	add	#620, r14
.Ltmp496:
	.loc	4 86 26 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	add	r13, r14
	.loc	4 87 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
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
.Ltmp497:
	.loc	4 85 19 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:85:19
	add	#4, r13
.Ltmp498:
	.loc	4 85 5 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:85:5
	cmp	#68, r13
	jne	.LBB0_108
.Ltmp499:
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
.Ltmp500:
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
.Ltmp501:
	.loc	4 91 19                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:19
	add	#4, r12
.Ltmp502:
	.loc	4 91 5                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:5
	cmp	#72, r12
	jne	.LBB0_110
.Ltmp503:
; %bb.111:
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	622(r1), r12
	mov	620(r1), r15
	clr	r13
.Ltmp504:
.LBB0_112:                              ; =>This Inner Loop Header: Depth=1
	mov	r1, r14
	add	#620, r14
.Ltmp505:
	.loc	4 94 26 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:26
	add	r13, r14
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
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
.Ltmp506:
	.loc	4 93 19 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:93:19
	add	#4, r13
.Ltmp507:
	.loc	4 93 5 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:93:5
	cmp	#68, r13
	jne	.LBB0_112
.Ltmp508:
; %bb.113:
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r1, r10
	add	#540, r10
	mov	r1, r9
	add	#620, r9
.Ltmp509:
	.loc	4 99 17 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:99:17
	mov	r10, r12
	mov	r9, r13
	mov	#72, r14
	call	#memcpy
.Ltmp510:
	.file	5 "/home/marian/.hermes/cache/scratch" "w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h" md5 0x758585dcf058aa8ac281948328308fb6
	.loc	5 254 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r9, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp511:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
	mov	r1, r12
	add	#236, r12
.Ltmp512:
	.loc	4 431 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:431:10
	mov	r10, r13
	mov	#72, r14
	call	#memcpy
.Ltmp513:
	.loc	5 254 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp514:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp515:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#468, r10
.Ltmp516:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp517:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp518:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#396, r10
.Ltmp519:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp520:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp521:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#324, r10
.Ltmp522:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp523:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	clr	r15
.Ltmp524:
	.loc	5 255 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp525:
	.loc	5 254 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	clr	322(r1)
	clr	320(r1)
	clr	318(r1)
	clr	316(r1)
	clr	314(r1)
	clr	312(r1)
	clr	310(r1)
	clr	308(r1)
	mov	r1, r12
	add	#308, r12
.Ltmp526:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
	clr	r14
	clr	r9
	clr	r7
	clr	r12
	clr	r13
	mov	r13, 104(r1)                    ; 2-byte Folded Spill
	mov	r13, 106(r1)                    ; 2-byte Folded Spill
	jmp	.LBB0_115
.Ltmp527:
.LBB0_114:                              ;   in Loop: Header=BB0_115 Depth=1
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	mov	106(r1), r13                    ; 2-byte Folded Reload
	mov	98(r1), r11                     ; 2-byte Folded Reload
	add	r11, r13
	mov	r13, 106(r1)                    ; 2-byte Folded Spill
	bis	r4, r7
.Ltmp528:
	bis	r6, r9
.Ltmp529:
	bis	r5, r14
.Ltmp530:
	bis	r8, r15
.Ltmp531:
	.loc	3 440 26                        ; ./scalar_impl.h:440:26
	inc	r12
.Ltmp532:
	.loc	3 440 5 is_stmt 0               ; ./scalar_impl.h:440:5
	cmp	#18, r12
	jne	.LBB0_115
	br	#.LBB0_194
.Ltmp533:
.LBB0_115:                              ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_117 Depth 2
                                        ;       Child Loop BB0_134 Depth 3
                                        ;       Child Loop BB0_136 Depth 3
                                        ;       Child Loop BB0_138 Depth 3
                                        ;       Child Loop BB0_140 Depth 3
                                        ;       Child Loop BB0_142 Depth 3
                                        ;       Child Loop BB0_144 Depth 3
                                        ;       Child Loop BB0_146 Depth 3
                                        ;       Child Loop BB0_148 Depth 3
                                        ;       Child Loop BB0_150 Depth 3
                                        ;       Child Loop BB0_152 Depth 3
                                        ;       Child Loop BB0_154 Depth 3
                                        ;       Child Loop BB0_156 Depth 3
                                        ;       Child Loop BB0_158 Depth 3
                                        ;       Child Loop BB0_160 Depth 3
                                        ;       Child Loop BB0_119 Depth 3
                                        ;       Child Loop BB0_121 Depth 3
                                        ;       Child Loop BB0_123 Depth 3
                                        ;       Child Loop BB0_125 Depth 3
                                        ;       Child Loop BB0_127 Depth 3
                                        ;       Child Loop BB0_129 Depth 3
                                        ;       Child Loop BB0_131 Depth 3
                                        ;     Child Loop BB0_169 Depth 2
                                        ;     Child Loop BB0_171 Depth 2
                                        ;     Child Loop BB0_173 Depth 2
                                        ;     Child Loop BB0_175 Depth 2
                                        ;     Child Loop BB0_177 Depth 2
                                        ;     Child Loop BB0_179 Depth 2
                                        ;     Child Loop BB0_181 Depth 2
	.loc	3 0 5                           ; ./scalar_impl.h:0:5
	mov	r9, 100(r1)                     ; 2-byte Folded Spill
.Ltmp534:
	mov	r12, 80(r1)                     ; 2-byte Folded Spill
.Ltmp535:
	.loc	3 441 42 is_stmt 1              ; ./scalar_impl.h:441:42
	add	r12, r12
	add	r12, r12
	mov	r1, r13
	add	#236, r13
	add	r12, r13
.Ltmp536:
	mov	2(r13), r9
	mov	0(r13), r10
.Ltmp537:
	.loc	3 0 42 is_stmt 0                ; ./scalar_impl.h:0:42
	mov	104(r1), r13                    ; 2-byte Folded Reload
.Ltmp538:
	.loc	3 443 9 is_stmt 1               ; ./scalar_impl.h:443:9
	cmp	#8, r13
	jl	.LBB0_116
	br	#.LBB0_167
.Ltmp539:
.LBB0_116:                              ;   in Loop: Header=BB0_115 Depth=1
	.loc	3 0 9 is_stmt 0                 ; ./scalar_impl.h:0:9
	clr	r12
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
	mov	r12, 92(r1)                     ; 2-byte Folded Spill
	mov	#30, r12
.Ltmp540:
.LBB0_117:                              ;   Parent Loop BB0_115 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB0_134 Depth 3
                                        ;       Child Loop BB0_136 Depth 3
                                        ;       Child Loop BB0_138 Depth 3
                                        ;       Child Loop BB0_140 Depth 3
                                        ;       Child Loop BB0_142 Depth 3
                                        ;       Child Loop BB0_144 Depth 3
                                        ;       Child Loop BB0_146 Depth 3
                                        ;       Child Loop BB0_148 Depth 3
                                        ;       Child Loop BB0_150 Depth 3
                                        ;       Child Loop BB0_152 Depth 3
                                        ;       Child Loop BB0_154 Depth 3
                                        ;       Child Loop BB0_156 Depth 3
                                        ;       Child Loop BB0_158 Depth 3
                                        ;       Child Loop BB0_160 Depth 3
                                        ;       Child Loop BB0_119 Depth 3
                                        ;       Child Loop BB0_121 Depth 3
                                        ;       Child Loop BB0_123 Depth 3
                                        ;       Child Loop BB0_125 Depth 3
                                        ;       Child Loop BB0_127 Depth 3
                                        ;       Child Loop BB0_129 Depth 3
                                        ;       Child Loop BB0_131 Depth 3
	mov	r7, 90(r1)                      ; 2-byte Folded Spill
.Ltmp541:
	mov	r14, 102(r1)                    ; 2-byte Folded Spill
.Ltmp542:
	.loc	3 444 27 is_stmt 1              ; ./scalar_impl.h:444:27
	mov	#64, r14
	mov	106(r1), r6                     ; 2-byte Folded Reload
	sub	r6, r14
.Ltmp543:
	.loc	3 0 27 is_stmt 0                ; ./scalar_impl.h:0:27
	mov	r14, 86(r1)                     ; 2-byte Folded Spill
.Ltmp544:
	.loc	3 445 17 is_stmt 1              ; ./scalar_impl.h:445:17
	cmp	r14, r12
	mov	r10, r8
.Ltmp545:
	.loc	3 0 17 is_stmt 0                ; ./scalar_impl.h:0:17
	swpb	r10
	mov	r9, r4
	swpb	r4
	mov	94(r1), r11                     ; 2-byte Folded Reload
	mov	r11, r5
	swpb	r5
	mov	92(r1), r7                      ; 2-byte Folded Reload
	mov	r7, r14
	swpb	r14
	.loc	3 445 17                        ; ./scalar_impl.h:445:17
	mov	r13, 104(r1)                    ; 2-byte Folded Spill
.Ltmp546:
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
	mov	r15, 96(r1)                     ; 2-byte Folded Spill
.Ltmp547:
	mov	r9, 88(r1)                      ; 2-byte Folded Spill
	jge	.LBB0_133
.Ltmp548:
; %bb.118:                              ;   in Loop: Header=BB0_117 Depth=2
	.loc	3 453 26 is_stmt 1              ; ./scalar_impl.h:453:26
	clrc
	mov.b	r6, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	mov	r14, r13
	clr.b	r14
	sub.b	r12, r14
	mov	r9, r12
	mov	r8, r9
.Ltmp549:
	mov.b	r8, 132(r1)
.Ltmp550:
	mov.b	r12, 134(r1)
.Ltmp551:
	mov.b	r10, 133(r1)
	mov.b	r11, 136(r1)
	mov.b	r4, 135(r1)
	mov.b	r7, 138(r1)
	mov.b	r5, 137(r1)
	mov.b	r13, 139(r1)
.Ltmp552:
	.loc	3 0 26 is_stmt 0                ; ./scalar_impl.h:0:26
	mov	r1, r12
	add	#124, r12
	.loc	3 453 26                        ; ./scalar_impl.h:453:26
	add	#8, r12
	sxt	r14
	add	r12, r14
	clr.b	131(r1)
	clr.b	130(r1)
	clr.b	129(r1)
	clr.b	128(r1)
	clr.b	127(r1)
	clr.b	126(r1)
	clr.b	125(r1)
	clr.b	124(r1)
	mov.b	7(r14), r12
	swpb	r12
	mov.b	6(r14), r4
	bis	r12, r4
	mov.b	r6, r12
	and.b	#7, r12
	cmp.b	#0, r12
	mov.b	r12, r13
	jeq	.LBB0_120
.Ltmp553:
.LBB0_119:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r4, r4
	sub.b	#1, r13
	jne	.LBB0_119
.Ltmp554:
.LBB0_120:                              ;   in Loop: Header=BB0_117 Depth=2
	mov.b	1(r14), r8
	mov.b	0(r14), r15
	mov.b	5(r14), r13
	swpb	r13
	mov.b	4(r14), r6
	bis	r13, r6
	mov.b	r12, r10
	xor.b	#15, r10
	clrc
	mov	r6, r13
	rrc	r13
	cmp.b	#0, r10
	mov.b	r10, r11
	mov	90(r1), r7                      ; 2-byte Folded Reload
	jeq	.LBB0_122
.Ltmp555:
.LBB0_121:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r13
	sub.b	#1, r11
	jne	.LBB0_121
.Ltmp556:
.LBB0_122:                              ;   in Loop: Header=BB0_117 Depth=2
	swpb	r8
	bis	r15, r8
	clrc
	mov	r8, r11
	rrc	r11
	cmp.b	#0, r10
	jeq	.LBB0_124
.Ltmp557:
.LBB0_123:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r11
	sub.b	#1, r10
	jne	.LBB0_123
.Ltmp558:
.LBB0_124:                              ;   in Loop: Header=BB0_117 Depth=2
	mov.b	2(r14), r15
	mov.b	3(r14), r14
	swpb	r14
	bis	r15, r14
.Ltmp559:
	cmp.b	#0, r12
	mov	r14, r5
	mov.b	r12, r15
	jeq	.LBB0_126
.Ltmp560:
.LBB0_125:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r5, r5
	sub.b	#1, r15
	jne	.LBB0_125
.Ltmp561:
.LBB0_126:                              ;   in Loop: Header=BB0_117 Depth=2
	mov.b	#15, r15
	bic.b	r12, r15
	clrc
	rrc	r14
	cmp.b	#0, r15
	mov	r9, r10
	jeq	.LBB0_128
.Ltmp562:
.LBB0_127:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r14
	sub.b	#1, r15
	jne	.LBB0_127
.Ltmp563:
.LBB0_128:                              ;   in Loop: Header=BB0_117 Depth=2
	cmp.b	#0, r12
	mov.b	r12, r15
	mov	88(r1), r9                      ; 2-byte Folded Reload
	jeq	.LBB0_130
.Ltmp564:
.LBB0_129:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r6, r6
	sub.b	#1, r15
	jne	.LBB0_129
.Ltmp565:
.LBB0_130:                              ;   in Loop: Header=BB0_117 Depth=2
	cmp.b	#0, r12
	jeq	.LBB0_132
.Ltmp566:
.LBB0_131:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r8, r8
	sub.b	#1, r12
	jne	.LBB0_131
.Ltmp567:
.LBB0_132:                              ;   in Loop: Header=BB0_117 Depth=2
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	mov	106(r1), r12                    ; 2-byte Folded Reload
	mov	98(r1), r15                     ; 2-byte Folded Reload
	add	r15, r12
.Ltmp568:
	.loc	3 453 0                         ; ./scalar_impl.h:453:0
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
.Ltmp569:
	bis	r13, r4
	bis	r7, r4
.Ltmp570:
	bis	r11, r5
	bis	r14, r6
	.loc	3 453 21                        ; ./scalar_impl.h:453:21
	mov	100(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r6
.Ltmp571:
	mov	102(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r5
.Ltmp572:
	mov	96(r1), r12                     ; 2-byte Folded Reload
	bis	r12, r8
.Ltmp573:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	clr	r12
.Ltmp574:
	mov	104(r1), r13                    ; 2-byte Folded Reload
	jmp	.LBB0_162
.Ltmp575:
.LBB0_133:                              ;   in Loop: Header=BB0_117 Depth=2
	.loc	3 446 54 is_stmt 1              ; ./scalar_impl.h:446:54
	clrc
	mov.b	r6, r13
	rrc.b	r13
	rra.b	r13
	rra.b	r13
	and.b	#7, r13
	clr.b	r12
	sub.b	r13, r12
	mov	r1, r13
	add	#156, r13
	add	#8, r13
	sxt	r12
	add	r13, r12
	mov	r8, 84(r1)                      ; 2-byte Folded Spill
.Ltmp576:
	mov.b	r8, 164(r1)
	mov.b	r9, 166(r1)
.Ltmp577:
	mov.b	r10, 165(r1)
.Ltmp578:
	mov.b	r11, 168(r1)
	mov.b	r4, 167(r1)
	mov.b	r7, 170(r1)
	mov.b	r5, 169(r1)
	mov	r14, 82(r1)                     ; 2-byte Folded Spill
	mov.b	r14, 171(r1)
	clr.b	163(r1)
	clr.b	162(r1)
	clr.b	161(r1)
	clr.b	160(r1)
	clr.b	159(r1)
	clr.b	158(r1)
	clr.b	157(r1)
	clr.b	156(r1)
	mov.b	3(r12), r14
	swpb	r14
	mov.b	2(r12), r13
	bis	r14, r13
	and.b	#7, r6
	mov.b	#15, r15
	bic.b	r6, r15
	clrc
	mov	r13, r14
	rrc	r14
	cmp.b	#0, r15
	jeq	.LBB0_135
.Ltmp579:
.LBB0_134:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r14
	sub.b	#1, r15
	jne	.LBB0_134
.Ltmp580:
.LBB0_135:                              ;   in Loop: Header=BB0_117 Depth=2
	mov.b	1(r12), r9
	mov.b	0(r12), r11
	mov.b	5(r12), r15
	swpb	r15
	mov.b	4(r12), r7
	bis	r15, r7
	cmp.b	#0, r6
	mov	r7, r8
	mov.b	r6, r15
	jeq	.LBB0_137
.Ltmp581:
.LBB0_136:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r8, r8
	sub.b	#1, r15
	jne	.LBB0_136
.Ltmp582:
.LBB0_137:                              ;   in Loop: Header=BB0_117 Depth=2
	cmp.b	#0, r6
	mov.b	r6, r15
	jeq	.LBB0_139
.Ltmp583:
.LBB0_138:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r13, r13
	sub.b	#1, r15
	jne	.LBB0_138
.Ltmp584:
.LBB0_139:                              ;   in Loop: Header=BB0_117 Depth=2
	swpb	r9
	bis	r11, r9
	mov	r6, 106(r1)                     ; 2-byte Folded Spill
	mov.b	r6, r15
	xor.b	#15, r15
	clrc
	mov	r9, r11
	rrc	r11
	cmp.b	#0, r15
	mov.b	r15, r6
	jeq	.LBB0_141
.Ltmp585:
.LBB0_140:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r11
	sub.b	#1, r6
	jne	.LBB0_140
.Ltmp586:
.LBB0_141:                              ;   in Loop: Header=BB0_117 Depth=2
	clrc
	rrc	r7
	cmp.b	#0, r15
	jeq	.LBB0_143
.Ltmp587:
.LBB0_142:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r7
	sub.b	#1, r15
	jne	.LBB0_142
.Ltmp588:
.LBB0_143:                              ;   in Loop: Header=BB0_117 Depth=2
	mov.b	6(r12), r15
	mov.b	7(r12), r12
	swpb	r12
	bis	r15, r12
.Ltmp589:
	.loc	3 0 54 is_stmt 0                ; ./scalar_impl.h:0:54
	mov	106(r1), r15                    ; 2-byte Folded Reload
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	cmp.b	#0, r15
                                        ; kill: def $r15b killed $r15b killed $r15
	jeq	.LBB0_145
.Ltmp590:
.LBB0_144:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r12, r12
	sub.b	#1, r15
	jne	.LBB0_144
.Ltmp591:
.LBB0_145:                              ;   in Loop: Header=BB0_117 Depth=2
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	mov	104(r1), r15                    ; 2-byte Folded Reload
	add	r15, r15
	add	r15, r15
	add	r15, r15
	mov	10(r1), r6                      ; 2-byte Folded Reload
	add	r6, r15
	.loc	3 446 0                         ; ./scalar_impl.h:446:0
	bis	r14, r8
	bis	r11, r13
	mov	102(r1), r14                    ; 2-byte Folded Reload
	bis	r14, r13
.Ltmp592:
	mov	100(r1), r14                    ; 2-byte Folded Reload
	bis	r14, r8
.Ltmp593:
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	bis	r7, r12
	.loc	3 446 21                        ; ./scalar_impl.h:446:21
	mov	90(r1), r14                     ; 2-byte Folded Reload
	bis	r14, r12
.Ltmp594:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	106(r1), r14                    ; 2-byte Folded Reload
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	cmp.b	#0, r14
	jeq	.LBB0_147
.Ltmp595:
.LBB0_146:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r9, r9
	sub.b	#1, r14
	jne	.LBB0_146
.Ltmp596:
.LBB0_147:                              ;   in Loop: Header=BB0_117 Depth=2
	.loc	3 446 21                        ; ./scalar_impl.h:446:21
	mov	96(r1), r14                     ; 2-byte Folded Reload
	bis	r14, r9
.Ltmp597:
	.loc	3 447 27 is_stmt 1              ; ./scalar_impl.h:447:27
	mov	r9, 0(r15)
	mov	r12, 6(r15)
	mov	r8, 4(r15)
	mov	r13, 2(r15)
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	mov	84(r1), r12                     ; 2-byte Folded Reload
.Ltmp598:
	mov.b	r12, 140(r1)
	mov	88(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 142(r1)
	mov.b	r10, 141(r1)
	mov	94(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 144(r1)
	mov.b	r4, 143(r1)
	mov	92(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 146(r1)
	mov.b	r5, 145(r1)
	mov	82(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 147(r1)
	clrc
	mov	86(r1), r13                     ; 2-byte Folded Reload
.Ltmp599:
	mov.b	r13, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	mov	r1, r14
	add	#140, r14
	add	r12, r14
.Ltmp600:
	clr.b	155(r1)
	clr.b	154(r1)
	clr.b	153(r1)
	clr.b	152(r1)
	clr.b	151(r1)
	clr.b	150(r1)
	clr.b	149(r1)
	clr.b	148(r1)
	mov.b	5(r14), r12
	swpb	r12
	mov.b	4(r14), r8
.Ltmp601:
	bis	r12, r8
	mov.b	1(r14), r6
	mov.b	0(r14), r15
                                        ; kill: def $r13b killed $r13b killed $r13
	and.b	#7, r13
	mov.b	#15, r11
	bic.b	r13, r11
	mov	r8, r12
	add	r12, r12
	cmp.b	#0, r11
	jeq	.LBB0_149
.Ltmp602:
.LBB0_148:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r12, r12
	sub.b	#1, r11
	jne	.LBB0_148
.Ltmp603:
.LBB0_149:                              ;   in Loop: Header=BB0_117 Depth=2
	mov.b	7(r14), r4
	mov.b	6(r14), r11
	mov.b	2(r14), r10
	mov.b	3(r14), r14
	swpb	r14
	bis	r10, r14
	mov.b	r13, r10
	xor.b	#15, r10
	mov	r14, r5
	add	r14, r14
	cmp.b	#0, r10
	mov.b	r10, r9
.Ltmp604:
	jeq	.LBB0_151
.Ltmp605:
.LBB0_150:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r14, r14
	sub.b	#1, r9
	jne	.LBB0_150
.Ltmp606:
.LBB0_151:                              ;   in Loop: Header=BB0_117 Depth=2
	swpb	r4
	bis	r11, r4
	mov	r4, r11
	add	r11, r11
	cmp.b	#0, r10
	jeq	.LBB0_153
.Ltmp607:
.LBB0_152:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	r11, r11
	sub.b	#1, r10
	jne	.LBB0_152
.Ltmp608:
.LBB0_153:                              ;   in Loop: Header=BB0_117 Depth=2
	cmp.b	#0, r13
	mov.b	r13, r10
	mov	104(r1), r7                     ; 2-byte Folded Reload
	mov	r5, r9
	jeq	.LBB0_155
.Ltmp609:
.LBB0_154:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r8
	sub.b	#1, r10
	jne	.LBB0_154
.Ltmp610:
.LBB0_155:                              ;   in Loop: Header=BB0_117 Depth=2
	cmp.b	#0, r13
	mov.b	r13, r10
	jeq	.LBB0_157
.Ltmp611:
.LBB0_156:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r9
	sub.b	#1, r10
	jne	.LBB0_156
.Ltmp612:
.LBB0_157:                              ;   in Loop: Header=BB0_117 Depth=2
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	mov	r6, r10
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	swpb	r10
	bis	r15, r10
.Ltmp613:
	cmp.b	#0, r13
	mov.b	r13, r15
	jeq	.LBB0_159
.Ltmp614:
.LBB0_158:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r10
	sub.b	#1, r15
	jne	.LBB0_158
.Ltmp615:
.LBB0_159:                              ;   in Loop: Header=BB0_117 Depth=2
	cmp.b	#0, r13
	jeq	.LBB0_161
.Ltmp616:
.LBB0_160:                              ;   Parent Loop BB0_115 Depth=1
                                        ;     Parent Loop BB0_117 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	clrc
	rrc	r4
	sub.b	#1, r13
	jne	.LBB0_160
.Ltmp617:
.LBB0_161:                              ;   in Loop: Header=BB0_117 Depth=2
	.loc	3 0 19                          ; ./scalar_impl.h:0:19
	mov	r4, 92(r1)                      ; 2-byte Folded Spill
	mov	98(r1), r13                     ; 2-byte Folded Reload
	mov	86(r1), r15                     ; 2-byte Folded Reload
	sub	r15, r13
.Ltmp618:
	bis	r11, r8
.Ltmp619:
	mov	r8, 94(r1)                      ; 2-byte Folded Spill
.Ltmp620:
	bis	r12, r9
.Ltmp621:
	bis	r14, r10
.Ltmp622:
	clr	r12
.Ltmp623:
	.loc	3 447 23 is_stmt 1              ; ./scalar_impl.h:447:23
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
	mov	r13, r12
	mov	r7, r13
	inc	r13
.Ltmp624:
	.loc	3 0 23 is_stmt 0                ; ./scalar_impl.h:0:23
	clr	r8
	clr	r5
	clr	r6
	clr	r4
.Ltmp625:
.LBB0_162:                              ;   in Loop: Header=BB0_117 Depth=2
	mov	#1, r11
	.loc	3 443 21 is_stmt 1              ; ./scalar_impl.h:443:21
	cmp	#1, r12
	jge	.LBB0_164
.Ltmp626:
; %bb.163:                              ;   in Loop: Header=BB0_117 Depth=2
	.loc	3 0 21 is_stmt 0                ; ./scalar_impl.h:0:21
	clr	r11
.Ltmp627:
.LBB0_164:                              ;   in Loop: Header=BB0_117 Depth=2
	.loc	3 443 9                         ; ./scalar_impl.h:443:9
	cmp	#1, r12
	jl	.LBB0_168
.Ltmp628:
; %bb.165:                              ;   in Loop: Header=BB0_117 Depth=2
	cmp	#8, r13
	mov	r8, r15
	mov	r5, r14
	mov	r6, 100(r1)                     ; 2-byte Folded Spill
	mov	r4, r7
	jge	.LBB0_166
	br	#.LBB0_117
.Ltmp629:
.LBB0_166:                              ;   in Loop: Header=BB0_115 Depth=1
	jmp	.LBB0_168
.Ltmp630:
.LBB0_167:                              ;   in Loop: Header=BB0_115 Depth=1
	.loc	3 0 9                           ; ./scalar_impl.h:0:9
	mov.b	#1, r11
	clr	r12
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
	mov	r12, 92(r1)                     ; 2-byte Folded Spill
	mov	#30, r12
	mov	r15, r8
	mov	r14, r5
	mov	100(r1), r6                     ; 2-byte Folded Reload
	mov	r7, r4
.Ltmp631:
.LBB0_168:                              ;   in Loop: Header=BB0_115 Depth=1
	mov	r11, 88(r1)                     ; 2-byte Folded Spill
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
.Ltmp632:
	.loc	3 458 20 is_stmt 1              ; ./scalar_impl.h:458:20
	clrc
	mov	106(r1), r15                    ; 2-byte Folded Reload
	mov.b	r15, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r7
	sub.b	r12, r7
	mov	r13, 104(r1)                    ; 2-byte Folded Spill
.Ltmp633:
	.loc	3 458 15 is_stmt 0              ; ./scalar_impl.h:458:15
	cmp	#8, r13
	mov	r10, r12
	mov	r2, r10
.Ltmp634:
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	mov.b	r12, 116(r1)
	mov.b	r9, 118(r1)
	swpb	r12
	mov.b	r12, 117(r1)
	mov	94(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 120(r1)
	swpb	r9
.Ltmp635:
	mov.b	r9, 119(r1)
	mov	92(r1), r14                     ; 2-byte Folded Reload
	mov.b	r14, 122(r1)
	swpb	r12
	mov.b	r12, 121(r1)
	swpb	r14
	mov.b	r14, 123(r1)
	mov	r1, r12
	add	#108, r12
	add	#8, r12
	sxt	r7
	add	r12, r7
	clr.b	115(r1)
	clr.b	114(r1)
	clr.b	113(r1)
	clr.b	112(r1)
	clr.b	111(r1)
	clr.b	110(r1)
	clr.b	109(r1)
	clr.b	108(r1)
	mov.b	5(r7), r11
	mov.b	4(r7), r12
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	mov.b	1(r7), r9
	mov.b	0(r7), r14
	mov.b	3(r7), r12
	swpb	r12
	mov.b	2(r7), r13
	bis	r12, r13
	mov.b	r15, r12
	and.b	#7, r12
	mov.b	#15, r15
	bic.b	r12, r15
	clrc
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
	rrc	r13
	cmp.b	#0, r15
	jeq	.LBB0_170
.Ltmp636:
.LBB0_169:                              ;   Parent Loop BB0_115 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r13
	sub.b	#1, r15
	jne	.LBB0_169
.Ltmp637:
.LBB0_170:                              ;   in Loop: Header=BB0_115 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	r9, r15
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	swpb	r15
	bis	r14, r15
	mov.b	r12, r9
	xor.b	#15, r9
	clrc
	mov	r15, 96(r1)                     ; 2-byte Folded Spill
	mov	r15, r14
	rrc	r14
	cmp.b	#0, r9
	mov.b	r9, r15
	jeq	.LBB0_172
.Ltmp638:
.LBB0_171:                              ;   Parent Loop BB0_115 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r14
	sub.b	#1, r15
	jne	.LBB0_171
.Ltmp639:
.LBB0_172:                              ;   in Loop: Header=BB0_115 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	r11, r15
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	swpb	r15
	mov	100(r1), r11                    ; 2-byte Folded Reload
	bis	r11, r15
	clrc
	mov	r15, 100(r1)                    ; 2-byte Folded Spill
	mov	r15, r11
	rrc	r11
	cmp.b	#0, r9
	jeq	.LBB0_174
.Ltmp640:
.LBB0_173:                              ;   Parent Loop BB0_115 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r11
	sub.b	#1, r9
	jne	.LBB0_173
.Ltmp641:
.LBB0_174:                              ;   in Loop: Header=BB0_115 Depth=1
	mov.b	6(r7), r15
	mov.b	7(r7), r7
	swpb	r7
	bis	r15, r7
	cmp.b	#0, r12
	mov.b	r12, r15
	jeq	.LBB0_176
.Ltmp642:
.LBB0_175:                              ;   Parent Loop BB0_115 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r7, r7
	sub.b	#1, r15
	jne	.LBB0_175
.Ltmp643:
.LBB0_176:                              ;   in Loop: Header=BB0_115 Depth=1
	cmp.b	#0, r12
	mov.b	r12, r15
	mov	100(r1), r9                     ; 2-byte Folded Reload
	jeq	.LBB0_178
.Ltmp644:
.LBB0_177:                              ;   Parent Loop BB0_115 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r9, r9
	sub.b	#1, r15
	jne	.LBB0_177
.Ltmp645:
.LBB0_178:                              ;   in Loop: Header=BB0_115 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	r7, 90(r1)                      ; 2-byte Folded Spill
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	cmp.b	#0, r12
	mov.b	r12, r15
	jeq	.LBB0_180
.Ltmp646:
.LBB0_179:                              ;   Parent Loop BB0_115 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	102(r1), r7                     ; 2-byte Folded Reload
	add	r7, r7
	mov	r7, 102(r1)                     ; 2-byte Folded Spill
	sub.b	#1, r15
	jne	.LBB0_179
.Ltmp647:
.LBB0_180:                              ;   in Loop: Header=BB0_115 Depth=1
	cmp.b	#0, r12
	mov	96(r1), r15                     ; 2-byte Folded Reload
	jeq	.LBB0_182
.Ltmp648:
.LBB0_181:                              ;   Parent Loop BB0_115 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r15, r15
	sub.b	#1, r12
	jne	.LBB0_181
.Ltmp649:
.LBB0_182:                              ;   in Loop: Header=BB0_115 Depth=1
	.loc	3 458 0                         ; ./scalar_impl.h:458:0
	rra	r10
	and	#1, r10
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	mov	88(r1), r12                     ; 2-byte Folded Reload
	and.b	r12, r10
	tst	r10
	jne	.LBB0_184
.Ltmp650:
; %bb.183:                              ;   in Loop: Header=BB0_115 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r12
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
.Ltmp651:
.LBB0_184:                              ;   in Loop: Header=BB0_115 Depth=1
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r10
	mov	80(r1), r12                     ; 2-byte Folded Reload
	jne	.LBB0_186
.Ltmp652:
; %bb.185:                              ;   in Loop: Header=BB0_115 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r14
	jmp	.LBB0_187
.Ltmp653:
.LBB0_186:                              ;   in Loop: Header=BB0_115 Depth=1
	mov	102(r1), r7                     ; 2-byte Folded Reload
	bis	r14, r7
	mov	r7, r14
.Ltmp654:
.LBB0_187:                              ;   in Loop: Header=BB0_115 Depth=1
	mov	90(r1), r7                      ; 2-byte Folded Reload
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r10
	jne	.LBB0_191
.Ltmp655:
; %bb.188:                              ;   in Loop: Header=BB0_115 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r9
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r10
	jeq	.LBB0_192
.Ltmp656:
.LBB0_189:                              ;   in Loop: Header=BB0_115 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	bis	r11, r7
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r10
	jeq	.LBB0_190
	br	#.LBB0_114
.Ltmp657:
.LBB0_190:                              ;   in Loop: Header=BB0_115 Depth=1
	jmp	.LBB0_193
.Ltmp658:
.LBB0_191:                              ;   in Loop: Header=BB0_115 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	bis	r13, r9
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r10
	jne	.LBB0_189
.Ltmp659:
.LBB0_192:                              ;   in Loop: Header=BB0_115 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r7
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r10
	jeq	.LBB0_193
	br	#.LBB0_114
.Ltmp660:
.LBB0_193:                              ;   in Loop: Header=BB0_115 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r15
	br	#.LBB0_114
.Ltmp661:
.LBB0_194:
	.loc	3 463 19 is_stmt 1              ; ./scalar_impl.h:463:19
	and	#511, r15
.Ltmp662:
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	mov	10(r1), r12                     ; 2-byte Folded Reload
.Ltmp663:
	.loc	3 463 13                        ; ./scalar_impl.h:463:13
	mov	r15, 64(r12)
	clr	70(r12)
	clr	68(r12)
	clr	66(r12)
.Ltmp664:
	.loc	3 0 13                          ; ./scalar_impl.h:0:13
	mov	r1, r10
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
.Ltmp669:
	.cfi_def_cfa_offset 12
	pop	r8
	.cfi_def_cfa_offset 10
	pop	r7
.Ltmp670:
	.cfi_def_cfa_offset 8
	pop	r6
	.cfi_def_cfa_offset 6
	pop	r5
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
.Ltmp671:
.Lfunc_end0:
	.size	w_inv, .Lfunc_end0-w_inv
	.cfi_endproc
	.file	6 "." "scalar.h" md5 0x93a053d04133359dbe489208be79ef5f
	.file	7 "/usr/lib/llvm-18/lib/clang/18/include" "__stddef_size_t.h" md5 0x2c44e821a2b1951cde2eb0fb2e656867
                                        ; -- End function
	.type	p521_const_modinfo_scalar,@object ; @p521_const_modinfo_scalar
	.section	.rodata,"a",@progbits
	.p2align	1, 0x0
