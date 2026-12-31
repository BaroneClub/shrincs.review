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
	mov	r13, 96(r1)                     ; 2-byte Folded Spill
.Ltmp0:
	mov	r12, 0(r1)                      ; 2-byte Folded Spill
.Ltmp1:
	clr	r14
.Ltmp2:
	mov	r1, r12
	add	#236, r12
.Ltmp3:
	.loc	3 411 5 prologue_end            ; ./scalar_impl.h:411:5
	add	#4, r12
	mov	r12, 92(r1)                     ; 2-byte Folded Spill
	clr	r4
	clr	r11
	clr	r15
	clr	r12
	clr	r6
	clr	r13
	mov	r13, 106(r1)                    ; 2-byte Folded Spill
	jmp	.LBB0_3
.Ltmp4:
.LBB0_1:                                ;   in Loop: Header=BB0_3 Depth=1
	.loc	3 0 0 is_stmt 0                 ; ./scalar_impl.h:0:0
	mov	106(r1), r13                    ; 2-byte Folded Reload
	add	r9, r13
.Ltmp5:
	.loc	3 424 0 is_stmt 1               ; ./scalar_impl.h:424:0
	mov	r13, 106(r1)                    ; 2-byte Folded Spill
.Ltmp6:
	bis	r10, r11
	bis	r5, r15
	bis	r8, r15
.Ltmp7:
	mov	98(r1), r13                     ; 2-byte Folded Reload
	bis	r13, r11
.Ltmp8:
	bis	r12, r4
	.loc	3 424 21 is_stmt 0              ; ./scalar_impl.h:424:21
	mov	104(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r4
.Ltmp9:
	mov	100(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r14
.Ltmp10:
.LBB0_2:                                ;   in Loop: Header=BB0_3 Depth=1
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	102(r1), r12                    ; 2-byte Folded Reload
	.loc	3 411 25 is_stmt 1              ; ./scalar_impl.h:411:25
	inc	r12
.Ltmp11:
	.loc	3 411 5 is_stmt 0               ; ./scalar_impl.h:411:5
	cmp	#8, r12
	jne	.LBB0_3
	br	#.LBB0_46
.Ltmp12:
.LBB0_3:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_6 Depth 2
                                        ;     Child Loop BB0_8 Depth 2
                                        ;     Child Loop BB0_10 Depth 2
                                        ;     Child Loop BB0_13 Depth 2
                                        ;     Child Loop BB0_15 Depth 2
                                        ;     Child Loop BB0_17 Depth 2
                                        ;     Child Loop BB0_19 Depth 2
                                        ;     Child Loop BB0_21 Depth 2
                                        ;     Child Loop BB0_23 Depth 2
                                        ;     Child Loop BB0_25 Depth 2
                                        ;     Child Loop BB0_27 Depth 2
                                        ;     Child Loop BB0_33 Depth 2
                                        ;     Child Loop BB0_35 Depth 2
                                        ;     Child Loop BB0_37 Depth 2
                                        ;     Child Loop BB0_39 Depth 2
                                        ;     Child Loop BB0_41 Depth 2
                                        ;     Child Loop BB0_43 Depth 2
                                        ;     Child Loop BB0_45 Depth 2
	.loc	3 0 5                           ; ./scalar_impl.h:0:5
	mov	r4, 104(r1)                     ; 2-byte Folded Spill
.Ltmp13:
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
.Ltmp14:
	.loc	3 412 22 is_stmt 1              ; ./scalar_impl.h:412:22
	add	r12, r12
	add	r12, r12
	add	r12, r12
	mov	96(r1), r13                     ; 2-byte Folded Reload
	add	r13, r12
	mov	#64, r9
	mov	6(r12), r7
.Ltmp15:
	mov	4(r12), r4
.Ltmp16:
	mov	2(r12), r5
.Ltmp17:
	mov	0(r12), r10
.Ltmp18:
	.loc	3 0 22 is_stmt 0                ; ./scalar_impl.h:0:22
	mov	106(r1), r13                    ; 2-byte Folded Reload
.Ltmp19:
	.loc	3 416 17 is_stmt 1              ; ./scalar_impl.h:416:17
	cmp	#-34, r13
	jge	.LBB0_5
.Ltmp20:
; %bb.4:                                ;   in Loop: Header=BB0_3 Depth=1
	.loc	3 0 17 is_stmt 0                ; ./scalar_impl.h:0:17
	mov	r14, 100(r1)                    ; 2-byte Folded Spill
.Ltmp21:
	mov	104(r1), r12                    ; 2-byte Folded Reload
	mov	r12, 104(r1)                    ; 2-byte Folded Spill
	mov	r11, 98(r1)                     ; 2-byte Folded Spill
.Ltmp22:
	mov	r15, r8
	jmp	.LBB0_32
.Ltmp23:
.LBB0_5:                                ;   in Loop: Header=BB0_3 Depth=1
	.loc	3 417 54 is_stmt 1              ; ./scalar_impl.h:417:54
	clrc
	mov.b	r13, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r8
	sub.b	r12, r8
	mov.b	r10, 228(r1)
	mov.b	r5, 230(r1)
	mov	r10, r12
	swpb	r12
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
	mov.b	r12, 229(r1)
	mov	r5, r12
	swpb	r12
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
	mov.b	r12, 231(r1)
	mov	r1, r12
	add	#236, r12
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	mov	r1, r12
	add	#220, r12
	add	#8, r12
	sxt	r8
	add	r12, r8
	clr.b	227(r1)
	clr.b	226(r1)
	clr.b	225(r1)
	clr.b	224(r1)
	clr.b	223(r1)
	clr.b	222(r1)
	clr.b	221(r1)
	clr.b	220(r1)
	mov	r13, r15
.Ltmp24:
	mov.b	1(r8), r13
	swpb	r13
	mov.b	0(r8), r12
	bis	r13, r12
	mov.b	r15, r11
.Ltmp25:
	and.b	#7, r11
	mov.b	r11, r13
	xor.b	#15, r13
	clrc
	mov	r12, r15
	rrc	r15
	cmp.b	#0, r13
	jeq	.LBB0_7
.Ltmp26:
.LBB0_6:                                ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r15
	sub.b	#1, r13
	jne	.LBB0_6
.Ltmp27:
.LBB0_7:                                ;   in Loop: Header=BB0_3 Depth=1
	mov.b	2(r8), r9
	mov.b	3(r8), r13
	swpb	r13
	bis	r9, r13
	cmp.b	#0, r11
	mov.b	r11, r8
	jeq	.LBB0_9
.Ltmp28:
.LBB0_8:                                ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r13, r13
	sub.b	#1, r8
	jne	.LBB0_8
.Ltmp29:
.LBB0_9:                                ;   in Loop: Header=BB0_3 Depth=1
	cmp.b	#0, r11
	jeq	.LBB0_11
.Ltmp30:
.LBB0_10:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r12, r12
	sub.b	#1, r11
	jne	.LBB0_10
.Ltmp31:
.LBB0_11:                               ;   in Loop: Header=BB0_3 Depth=1
	.loc	3 0 0 is_stmt 0                 ; ./scalar_impl.h:0:0
	mov	r6, r8
	add	r8, r8
	add	r8, r8
	mov	100(r1), r11                    ; 2-byte Folded Reload
	add	r8, r11
	.loc	3 417 0                         ; ./scalar_impl.h:417:0
	bis	r15, r13
	.loc	3 417 21                        ; ./scalar_impl.h:417:21
	mov	104(r1), r15                    ; 2-byte Folded Reload
	bis	r15, r13
	bis	r14, r12
	.loc	3 418 29 is_stmt 1              ; ./scalar_impl.h:418:29
	mov	r12, 0(r11)
.Ltmp32:
	.loc	3 418 31 is_stmt 0              ; ./scalar_impl.h:418:31
	and	#16383, r13
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r13, 2(r11)
.Ltmp33:
	.loc	3 418 25                        ; ./scalar_impl.h:418:25
	inc	r6
.Ltmp34:
	.loc	3 0 25                          ; ./scalar_impl.h:0:25
	mov	106(r1), r13                    ; 2-byte Folded Reload
	.loc	3 420 22 is_stmt 1              ; ./scalar_impl.h:420:22
	mov	r13, r9
	add	#34, r9
.Ltmp35:
	.loc	3 414 9                         ; ./scalar_impl.h:414:9
	cmp	#1, r9
	jl	.LBB0_29
.Ltmp36:
; %bb.12:                               ;   in Loop: Header=BB0_3 Depth=1
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	mov.b	#30, r12
	sub.b	r13, r12
	mov.b	r10, 204(r1)
	mov.b	r5, 206(r1)
	mov	98(r1), r13                     ; 2-byte Folded Reload
	mov.b	r13, 205(r1)
	mov.b	r4, 208(r1)
	mov	94(r1), r13                     ; 2-byte Folded Reload
	mov.b	r13, 207(r1)
	mov.b	r7, 210(r1)
	swpb	r4
	mov.b	r4, 209(r1)
	swpb	r7
	mov.b	r7, 211(r1)
	clrc
	mov.b	r12, r13
	rrc.b	r13
	rra.b	r13
	rra.b	r13
	and.b	#7, r13
	mov	r1, r14
	add	#204, r14
	add	r13, r14
	clr.b	219(r1)
	clr.b	218(r1)
	clr.b	217(r1)
	clr.b	216(r1)
	clr.b	215(r1)
	clr.b	214(r1)
	clr.b	213(r1)
	clr.b	212(r1)
	mov.b	5(r14), r13
	swpb	r13
	mov.b	4(r14), r4
	bis	r13, r4
	and.b	#7, r12
	mov.b	#15, r13
	bic.b	r12, r13
	mov	r4, r15
	add	r15, r15
	cmp.b	#0, r13
	jeq	.LBB0_14
.Ltmp37:
.LBB0_13:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r15, r15
	sub.b	#1, r13
	jne	.LBB0_13
.Ltmp38:
.LBB0_14:                               ;   in Loop: Header=BB0_3 Depth=1
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	mov	r15, 106(r1)                    ; 2-byte Folded Spill
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	mov.b	1(r14), r10
	mov.b	0(r14), r13
	mov	r13, 104(r1)                    ; 2-byte Folded Spill
	mov.b	7(r14), r7
	mov.b	6(r14), r15
	mov.b	2(r14), r13
	mov.b	3(r14), r5
	swpb	r5
	bis	r13, r5
	mov.b	r12, r11
	xor.b	#15, r11
	mov	r5, r14
	add	r14, r14
	cmp.b	#0, r11
	mov.b	r11, r13
	jeq	.LBB0_16
.Ltmp39:
.LBB0_15:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r14, r14
	sub.b	#1, r13
	jne	.LBB0_15
.Ltmp40:
.LBB0_16:                               ;   in Loop: Header=BB0_3 Depth=1
	swpb	r7
	bis	r15, r7
	mov	r7, r15
	add	r15, r15
	cmp.b	#0, r11
	jeq	.LBB0_18
.Ltmp41:
.LBB0_17:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r15, r15
	sub.b	#1, r11
	jne	.LBB0_17
.Ltmp42:
.LBB0_18:                               ;   in Loop: Header=BB0_3 Depth=1
	cmp.b	#0, r12
	mov.b	r12, r13
	jeq	.LBB0_20
.Ltmp43:
.LBB0_19:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r4
	sub.b	#1, r13
	jne	.LBB0_19
.Ltmp44:
.LBB0_20:                               ;   in Loop: Header=BB0_3 Depth=1
	cmp.b	#0, r12
	mov.b	r12, r13
	jeq	.LBB0_22
.Ltmp45:
.LBB0_21:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r5
	sub.b	#1, r13
	jne	.LBB0_21
.Ltmp46:
.LBB0_22:                               ;   in Loop: Header=BB0_3 Depth=1
	swpb	r10
	mov	104(r1), r13                    ; 2-byte Folded Reload
	bis	r13, r10
.Ltmp47:
	cmp.b	#0, r12
	mov.b	r12, r13
	jeq	.LBB0_24
.Ltmp48:
.LBB0_23:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r10
	sub.b	#1, r13
	jne	.LBB0_23
.Ltmp49:
.LBB0_24:                               ;   in Loop: Header=BB0_3 Depth=1
	cmp.b	#0, r12
	jeq	.LBB0_26
.Ltmp50:
.LBB0_25:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r7
	sub.b	#1, r12
	jne	.LBB0_25
.Ltmp51:
.LBB0_26:                               ;   in Loop: Header=BB0_3 Depth=1
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	mov	92(r1), r12                     ; 2-byte Folded Reload
	add	r12, r8
	bis	r15, r4
.Ltmp52:
	mov	106(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r5
.Ltmp53:
	bis	r14, r10
.Ltmp54:
	.loc	3 414 9 is_stmt 1               ; ./scalar_impl.h:414:9
	mov	r9, r12
	mov	#30, r13
	call	#__mspabi_divu
.Ltmp55:
	mov	r6, r13
	add	r12, r13
.Ltmp56:
.LBB0_27:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	.loc	3 416 17                        ; ./scalar_impl.h:416:17
	tst	r12
	jeq	.LBB0_31
.Ltmp57:
; %bb.28:                               ;   in Loop: Header=BB0_27 Depth=2
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r10, 0(r8)
	.loc	3 418 31 is_stmt 0              ; ./scalar_impl.h:418:31
	mov	r5, r14
	and	#16383, r14
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r14, 2(r8)
	.loc	3 419 19 is_stmt 1              ; ./scalar_impl.h:419:19
	swpb	r5
.Ltmp58:
	mov	r4, r14
	add	r14, r14
	add	r14, r14
	mov.b	r5, r5
	clrc
	rrc	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	bis	r14, r5
.Ltmp59:
	swpb	r4
.Ltmp60:
	mov	r7, r14
	add	r14, r14
	add	r14, r14
	mov.b	r4, r4
	clrc
	rrc	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	bis	r14, r4
.Ltmp61:
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	clr	r14
.Ltmp62:
	.loc	3 414 21 is_stmt 1              ; ./scalar_impl.h:414:21
	add	#4, r8
.Ltmp63:
	add	#-1, r12
.Ltmp64:
	.loc	3 418 25                        ; ./scalar_impl.h:418:25
	inc	r6
.Ltmp65:
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	swpb	r7
	mov.b	r7, r7
	clrc
	rrc	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
.Ltmp66:
	.loc	3 420 22                        ; ./scalar_impl.h:420:22
	add	#-30, r9
.Ltmp67:
	.loc	3 414 9                         ; ./scalar_impl.h:414:9
	tst	r9
	mov	r5, r10
.Ltmp68:
	.loc	3 0 9 is_stmt 0                 ; ./scalar_impl.h:0:9
	mov	r4, r5
.Ltmp69:
	mov	r7, r4
.Ltmp70:
	clr	r7
	.loc	3 414 9                         ; ./scalar_impl.h:414:9
	jne	.LBB0_27
	jmp	.LBB0_30
.Ltmp71:
.LBB0_29:                               ;   in Loop: Header=BB0_3 Depth=1
	.loc	3 0 9                           ; ./scalar_impl.h:0:9
	clr	r14
.Ltmp72:
.LBB0_30:                               ;   in Loop: Header=BB0_3 Depth=1
	clr	r4
	clr	r11
	clr	r15
	clr	r12
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
	jmp	.LBB0_2
.Ltmp73:
.LBB0_31:                               ;   in Loop: Header=BB0_3 Depth=1
	clr	r12
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	mov	r12, 104(r1)                    ; 2-byte Folded Spill
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
	clr	r8
	mov	r13, r6
.Ltmp74:
	clr	r13
.Ltmp75:
.LBB0_32:                               ;   in Loop: Header=BB0_3 Depth=1
	.loc	3 424 26 is_stmt 1              ; ./scalar_impl.h:424:26
	clrc
	mov.b	r13, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r14
	sub.b	r12, r14
	mov.b	r10, 196(r1)
	mov.b	r5, 198(r1)
	swpb	r10
.Ltmp76:
	mov.b	r10, 197(r1)
	mov.b	r4, 200(r1)
	swpb	r5
.Ltmp77:
	mov.b	r5, 199(r1)
	mov.b	r7, 202(r1)
	swpb	r4
.Ltmp78:
	mov.b	r4, 201(r1)
	swpb	r7
.Ltmp79:
	mov.b	r7, 203(r1)
.Ltmp80:
	.loc	3 0 26 is_stmt 0                ; ./scalar_impl.h:0:26
	mov	r1, r12
	add	#188, r12
	.loc	3 424 26                        ; ./scalar_impl.h:424:26
	add	#8, r12
	sxt	r14
	add	r12, r14
	clr.b	195(r1)
	clr.b	194(r1)
	clr.b	193(r1)
	clr.b	192(r1)
	clr.b	191(r1)
	clr.b	190(r1)
	clr.b	189(r1)
	clr.b	188(r1)
	mov.b	3(r14), r12
	swpb	r12
	mov.b	2(r14), r4
	bis	r12, r4
	mov	r13, 106(r1)                    ; 2-byte Folded Spill
	mov.b	r13, r7
	and.b	#7, r7
	mov.b	#15, r12
	bic.b	r7, r12
	clrc
	mov	r4, r10
	rrc	r10
	cmp.b	#0, r12
	jeq	.LBB0_34
.Ltmp81:
.LBB0_33:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r10
	sub.b	#1, r12
	jne	.LBB0_33
.Ltmp82:
.LBB0_34:                               ;   in Loop: Header=BB0_3 Depth=1
	mov.b	7(r14), r15
	mov.b	6(r14), r12
	mov.b	5(r14), r13
	swpb	r13
	mov.b	4(r14), r5
	bis	r13, r5
	cmp.b	#0, r7
	mov	r5, r11
	mov.b	r7, r13
	jeq	.LBB0_36
.Ltmp83:
.LBB0_35:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r11, r11
	sub.b	#1, r13
	jne	.LBB0_35
.Ltmp84:
.LBB0_36:                               ;   in Loop: Header=BB0_3 Depth=1
	swpb	r15
	bis	r12, r15
	cmp.b	#0, r7
	mov.b	r7, r12
	jeq	.LBB0_38
.Ltmp85:
.LBB0_37:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r15, r15
	sub.b	#1, r12
	jne	.LBB0_37
.Ltmp86:
.LBB0_38:                               ;   in Loop: Header=BB0_3 Depth=1
	clrc
	rrc	r5
	mov.b	r7, r13
	xor.b	#15, r13
	cmp.b	#0, r13
	mov.b	r13, r12
	jeq	.LBB0_40
.Ltmp87:
.LBB0_39:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r5
	sub.b	#1, r12
	jne	.LBB0_39
.Ltmp88:
.LBB0_40:                               ;   in Loop: Header=BB0_3 Depth=1
	mov.b	0(r14), r12
	mov.b	1(r14), r14
	swpb	r14
	bis	r12, r14
.Ltmp89:
	clrc
	mov	r14, r12
	rrc	r12
	cmp.b	#0, r13
	jeq	.LBB0_42
.Ltmp90:
.LBB0_41:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r12
	sub.b	#1, r13
	jne	.LBB0_41
.Ltmp91:
.LBB0_42:                               ;   in Loop: Header=BB0_3 Depth=1
	cmp.b	#0, r7
	mov.b	r7, r13
	jeq	.LBB0_44
.Ltmp92:
.LBB0_43:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r4, r4
	sub.b	#1, r13
	jne	.LBB0_43
.Ltmp93:
.LBB0_44:                               ;   in Loop: Header=BB0_3 Depth=1
	cmp.b	#0, r7
	jne	.LBB0_45
	br	#.LBB0_1
.Ltmp94:
.LBB0_45:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r14, r14
	sub.b	#1, r7
	jne	.LBB0_45
	br	#.LBB0_1
.Ltmp95:
.LBB0_46:
	.loc	3 431 5 is_stmt 1               ; ./scalar_impl.h:431:5
	cmp	#18, r6
	jge	.LBB0_71
.Ltmp96:
; %bb.47:
	.loc	3 0 5 is_stmt 0                 ; ./scalar_impl.h:0:5
	mov	r4, 104(r1)                     ; 2-byte Folded Spill
	.loc	3 430 20 is_stmt 1              ; ./scalar_impl.h:430:20
	clrc
	mov	106(r1), r4                     ; 2-byte Folded Reload
	mov.b	r4, r12
.Ltmp97:
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r5
	sub.b	r12, r5
	mov	96(r1), r9                      ; 2-byte Folded Reload
	.loc	3 430 12 is_stmt 0              ; ./scalar_impl.h:430:12
	mov	70(r9), r12
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r12, 186(r1)
	.loc	3 430 12                        ; ./scalar_impl.h:430:12
	mov	68(r9), r13
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r13, 184(r1)
	.loc	3 430 12                        ; ./scalar_impl.h:430:12
	mov	66(r9), r10
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r10, 182(r1)
	.loc	3 430 12                        ; ./scalar_impl.h:430:12
	mov	64(r9), r9
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r9, 180(r1)
	swpb	r12
	mov.b	r12, 187(r1)
	swpb	r13
	mov.b	r13, 185(r1)
	swpb	r10
	mov.b	r10, 183(r1)
	swpb	r9
	mov.b	r9, 181(r1)
	mov	r1, r10
	add	#236, r10
	mov	r1, r12
	add	#172, r12
	add	#8, r12
	sxt	r5
	add	r12, r5
	clr.b	179(r1)
	clr.b	178(r1)
	clr.b	177(r1)
	clr.b	176(r1)
	clr.b	175(r1)
	clr.b	174(r1)
	clr.b	173(r1)
	clr.b	172(r1)
	mov.b	1(r5), r7
	swpb	r7
	mov.b	0(r5), r12
	mov.b	5(r5), r13
	swpb	r13
	mov.b	4(r5), r9
	bis	r13, r9
	mov.b	7(r5), r13
	swpb	r13
	mov.b	6(r5), r8
	bis	r13, r8
	and.b	#7, r4
	cmp.b	#0, r4
	mov	r4, 106(r1)                     ; 2-byte Folded Spill
	jeq	.LBB0_50
.Ltmp98:
; %bb.48:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	r4, r13
.Ltmp99:
.LBB0_49:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	add	r8, r8
	sub.b	#1, r13
	jne	.LBB0_49
.Ltmp100:
.LBB0_50:
	bis	r12, r7
	mov	106(r1), r12                    ; 2-byte Folded Reload
                                        ; kill: def $r12b killed $r12b killed $r12
	xor.b	#15, r12
	clrc
	mov	r9, r4
	rrc	r4
	cmp.b	#0, r12
	jeq	.LBB0_53
.Ltmp101:
; %bb.51:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	r12, r13
.Ltmp102:
.LBB0_52:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	clrc
	rrc	r4
	sub.b	#1, r13
	jne	.LBB0_52
.Ltmp103:
.LBB0_53:
	clrc
	mov	r7, r13
	rrc	r13
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
	cmp.b	#0, r12
	mov	r4, 100(r1)                     ; 2-byte Folded Spill
	jeq	.LBB0_56
.Ltmp104:
; %bb.54:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	106(r1), r13                    ; 2-byte Folded Reload
.Ltmp105:
.LBB0_55:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	clrc
	mov	102(r1), r4                     ; 2-byte Folded Reload
	rrc	r4
	mov	r4, 102(r1)                     ; 2-byte Folded Spill
	sub.b	#1, r12
	jne	.LBB0_55
	jmp	.LBB0_57
.Ltmp106:
.LBB0_56:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	106(r1), r13                    ; 2-byte Folded Reload
.Ltmp107:
.LBB0_57:
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	2(r5), r12
	mov.b	3(r5), r4
	swpb	r4
	bis	r12, r4
.Ltmp108:
	cmp.b	#0, r13
	mov	r4, r5
	jeq	.LBB0_60
.Ltmp109:
; %bb.58:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	r4, r5
	mov.b	r13, r12
.Ltmp110:
.LBB0_59:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	add	r5, r5
	sub.b	#1, r12
	jne	.LBB0_59
.Ltmp111:
.LBB0_60:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	#15, r12
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	bic.b	r13, r12
	clrc
	rrc	r4
	cmp.b	#0, r12
	jeq	.LBB0_62
.Ltmp112:
.LBB0_61:                               ; =>This Inner Loop Header: Depth=1
	clrc
	rrc	r4
	sub.b	#1, r12
	jne	.LBB0_61
.Ltmp113:
.LBB0_62:
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	mov	r6, r12
	add	r12, r12
.Ltmp114:
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	cmp.b	#0, r13
	jeq	.LBB0_65
.Ltmp115:
; %bb.63:
                                        ; kill: def $r13b killed $r13b killed $r13
.LBB0_64:                               ; =>This Inner Loop Header: Depth=1
	add	r9, r9
	sub.b	#1, r13
	jne	.LBB0_64
.Ltmp116:
.LBB0_65:
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	add	r12, r12
	mov	100(r1), r13                    ; 2-byte Folded Reload
	bis	r13, r8
.Ltmp117:
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov	102(r1), r13                    ; 2-byte Folded Reload
	bis	r13, r5
	bis	r4, r9
.Ltmp118:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	106(r1), r13                    ; 2-byte Folded Reload
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	cmp.b	#0, r13
	jeq	.LBB0_68
.Ltmp119:
; %bb.66:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	104(r1), r4                     ; 2-byte Folded Reload
.Ltmp120:
.LBB0_67:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	add	r7, r7
	sub.b	#1, r13
	jne	.LBB0_67
	jmp	.LBB0_69
.Ltmp121:
.LBB0_68:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	104(r1), r4                     ; 2-byte Folded Reload
.Ltmp122:
.LBB0_69:
	add	r12, r10
	.loc	3 430 0                         ; ./scalar_impl.h:430:0
	bis	r15, r8
.Ltmp123:
	.loc	3 430 9                         ; ./scalar_impl.h:430:9
	bis	r11, r9
.Ltmp124:
	bis	r4, r5
.Ltmp125:
	bis	r14, r7
.Ltmp126:
	.loc	3 431 5 is_stmt 1               ; ./scalar_impl.h:431:5
	add	#-18, r6
.Ltmp127:
.LBB0_70:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 432 21                        ; ./scalar_impl.h:432:21
	mov	r7, 0(r10)
	.loc	3 432 23 is_stmt 0              ; ./scalar_impl.h:432:23
	mov	r5, r12
	and	#16383, r12
	.loc	3 432 21                        ; ./scalar_impl.h:432:21
	mov	r12, 2(r10)
	.loc	3 433 13 is_stmt 1              ; ./scalar_impl.h:433:13
	swpb	r5
.Ltmp128:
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
.Ltmp129:
	swpb	r9
.Ltmp130:
	mov	r8, r12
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
.Ltmp131:
	.loc	3 431 16                        ; ./scalar_impl.h:431:16
	inc	r6
.Ltmp132:
	tst	r6
	mov	r2, r12
	add	#4, r10
.Ltmp133:
	.loc	3 433 13                        ; ./scalar_impl.h:433:13
	swpb	r8
.Ltmp134:
	mov.b	r8, r8
	clrc
	rrc	r8
	rra	r8
	rra	r8
	rra	r8
	rra	r8
	rra	r8
.Ltmp135:
	.loc	3 431 16                        ; ./scalar_impl.h:431:16
	rra	r12
	and	#1, r12
	.loc	3 431 5 is_stmt 0               ; ./scalar_impl.h:431:5
	cmp.b	#1, r12
	mov	r5, r7
.Ltmp136:
	.loc	3 0 5                           ; ./scalar_impl.h:0:5
	mov	r9, r5
.Ltmp137:
	mov	r8, r9
.Ltmp138:
	clr	r8
.Ltmp139:
	.loc	3 431 5                         ; ./scalar_impl.h:431:5
	jne	.LBB0_70
.Ltmp140:
.LBB0_71:
	.loc	3 0 5                           ; ./scalar_impl.h:0:5
	mov	r1, r12
	add	#540, r12
	clr	r13
.Ltmp141:
	.file	4 "/home/marian/.hermes/cache/scratch" "w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h" md5 0x4bdc8c9df9399e03fba8949d3fee0c01
	.loc	4 398 28 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:398:28
	mov	r13, 86(r1)                     ; 2-byte Folded Spill
	mov	#72, r14
	call	#memset
.Ltmp142:
	.loc	4 0 28 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:28
	mov	r1, r12
	add	#468, r12
	.loc	4 399 28 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:399:28
	add	#4, r12
	clr	r13
	mov	#68, r14
	call	#memset
.Ltmp143:
	clr	470(r1)
	mov	#1, 468(r1)
.Ltmp144:
	.loc	4 0 28 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:28
	mov	r1, r12
	add	#396, r12
	.loc	4 400 41 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:400:41
	mov	#p521_const_modinfo_scalar, r13
.Ltmp145:
	mov	#72, r14
	call	#memcpy
.Ltmp146:
	.loc	4 0 41 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:41
	mov	r1, r12
	add	#324, r12
	mov	r1, r13
	add	#236, r13
	.loc	4 401 32 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:401:32
	mov	#72, r14
	call	#memcpy
.Ltmp147:
	.loc	4 0 32 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:32
	mov	#-1, r15
.Ltmp148:
	clr	r12
	mov	r12, 24(r1)                     ; 2-byte Folded Spill
	mov	#-1, r11
	jmp	.LBB0_73
.Ltmp149:
.LBB0_72:                               ;   in Loop: Header=BB0_73 Depth=1
	.loc	4 393 35 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:393:35
	mov	r7, 392(r1)
	mov	r5, 394(r1)
	.loc	4 392 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:392:35
	mov	r13, 464(r1)
	mov	r10, 466(r1)
.Ltmp150:
	.loc	4 0 35 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:35
	mov	6(r1), r12                      ; 2-byte Folded Reload
.Ltmp151:
	.loc	4 407 45 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:407:45
	inc	r12
.Ltmp152:
	.loc	4 407 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:407:5
	cmp	#43, r12
	mov	34(r1), r13                     ; 2-byte Folded Reload
.Ltmp153:
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r13, 24(r1)                     ; 2-byte Folded Spill
	mov	84(r1), r15                     ; 2-byte Folded Reload
.Ltmp154:
	mov	4(r1), r11                      ; 2-byte Folded Reload
.Ltmp155:
	mov	100(r1), r13                    ; 2-byte Folded Reload
	mov	98(r1), r14                     ; 2-byte Folded Reload
.Ltmp156:
	.loc	4 407 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:407:5
	jne	.LBB0_73
	br	#.LBB0_111
.Ltmp157:
.LBB0_73:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_74 Depth 2
                                        ;     Child Loop BB0_85 Depth 2
                                        ;     Child Loop BB0_103 Depth 2
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r15, 84(r1)                     ; 2-byte Folded Spill
.Ltmp158:
	mov	r12, 6(r1)                      ; 2-byte Folded Spill
.Ltmp159:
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
.Ltmp160:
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
.Ltmp161:
.LBB0_74:                               ;   Parent Loop BB0_73 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	.loc	4 134 19 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:134:19
	mov	r14, 94(r1)                     ; 2-byte Folded Spill
	mov	r11, 76(r1)                     ; 2-byte Folded Spill
	mov	r8, 78(r1)                      ; 2-byte Folded Spill
	mov	r12, 80(r1)                     ; 2-byte Folded Spill
.Ltmp162:
	mov	r7, 102(r1)                     ; 2-byte Folded Spill
	mov	r9, 82(r1)                      ; 2-byte Folded Spill
.Ltmp163:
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
.Ltmp164:
	.loc	4 135 17                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:135:17
	mov	620(r1), r10
.Ltmp165:
	mov	622(r1), r6
.Ltmp166:
	.loc	4 136 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:136:12
	mov	r12, 308(r1)
.Ltmp167:
	.loc	4 140 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:16
	mov	r6, r7
	xor	r14, r7
	.loc	4 140 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:25
	sub	r6, r7
.Ltmp168:
	.loc	4 140 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:16
	mov	r10, r8
	xor	r5, r8
.Ltmp169:
	.loc	4 140 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:25
	cmp	r10, r8
	mov	#1, r12
	bic	r2, r12
	sub	r12, r7
.Ltmp170:
	.loc	4 139 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:16
	mov	r6, r5
	xor	r11, r5
	.loc	4 139 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:25
	sub	r6, r5
.Ltmp171:
	.loc	4 139 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:16
	mov	r10, r9
.Ltmp172:
	.loc	4 0 16                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:16
	mov	92(r1), r12                     ; 2-byte Folded Reload
.Ltmp173:
	.loc	4 139 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:16
	mov	r12, 92(r1)                     ; 2-byte Folded Spill
.Ltmp174:
	xor	r12, r9
	.loc	4 139 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:25
	cmp	r10, r9
	mov	#1, r12
	bic	r2, r12
	sub	r12, r5
.Ltmp175:
	.loc	4 136 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:136:12
	clr	310(r1)
.Ltmp176:
	.loc	4 137 18                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:137:18
	mov	308(r1), r12
	.loc	4 137 17 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:137:17
	tst	r12
.Ltmp177:
	mov	r2, r14
	clr	r13
	sub	r12, r13
.Ltmp178:
	rra	r14
	mov	#1, r12
	bic	r14, r12
	add	310(r1), r12
	clr	r11
	sub	r12, r11
.Ltmp179:
	.loc	4 139 25 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:25
	sub	r10, r9
.Ltmp180:
	.loc	4 140 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:25
	sub	r10, r8
.Ltmp181:
	.loc	4 144 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:16
	and	r13, r8
.Ltmp182:
	.loc	4 143 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:16
	and	r13, r9
.Ltmp183:
	.loc	4 141 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:16
	mov	r10, r4
	mov	106(r1), r12                    ; 2-byte Folded Reload
.Ltmp184:
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
.Ltmp185:
	xor	r12, r4
	.loc	4 141 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:25
	cmp	r10, r4
	mov	r2, 74(r1)                      ; 2-byte Folded Spill
	sub	r10, r4
.Ltmp186:
	.loc	4 145 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:16
	and	r13, r4
.Ltmp187:
	.loc	4 147 15                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:147:15
	and	r10, r13
.Ltmp188:
	.loc	4 143 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:11
	mov	102(r1), r12                    ; 2-byte Folded Reload
.Ltmp189:
	add	r9, r12
.Ltmp190:
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
.Ltmp191:
	mov	102(r1), r12                    ; 2-byte Folded Reload
.Ltmp192:
	cmp	r9, r12
.Ltmp193:
	mov	r2, 70(r1)                      ; 2-byte Folded Spill
	mov	100(r1), r14                    ; 2-byte Folded Reload
.Ltmp194:
	.loc	4 144 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:11
	add	r8, r14
.Ltmp195:
	cmp	r8, r14
	mov	r2, r8
.Ltmp196:
	.loc	4 143 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:16
	mov	r11, 88(r1)                     ; 2-byte Folded Spill
	and	r11, r5
.Ltmp197:
	.loc	4 143 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:11
	mov	90(r1), r12                     ; 2-byte Folded Reload
.Ltmp198:
	add	r12, r5
	.loc	4 144 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:16
	and	r11, r7
.Ltmp199:
	.loc	4 144 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:11
	mov	98(r1), r12                     ; 2-byte Folded Reload
.Ltmp200:
	add	r12, r7
	mov	96(r1), r9                      ; 2-byte Folded Reload
.Ltmp201:
	.loc	4 145 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	add	r4, r9
.Ltmp202:
	.loc	4 153 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:16
	mov	r9, r12
.Ltmp203:
	and	r13, r12
	mov	106(r1), r11                    ; 2-byte Folded Reload
.Ltmp204:
	.loc	4 153 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:11
	add	r12, r11
.Ltmp205:
	mov	r11, 106(r1)                    ; 2-byte Folded Spill
.Ltmp206:
	cmp	r12, r11
	mov	r2, 72(r1)                      ; 2-byte Folded Spill
	mov	r14, 100(r1)                    ; 2-byte Folded Spill
.Ltmp207:
	.loc	4 152 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:16
	mov	r14, r12
	and	r13, r12
	.loc	4 152 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	mov	104(r1), r14                    ; 2-byte Folded Reload
.Ltmp208:
	add	r12, r14
.Ltmp209:
	mov	r14, 104(r1)                    ; 2-byte Folded Spill
.Ltmp210:
	mov	104(r1), r14                    ; 2-byte Folded Reload
.Ltmp211:
	cmp	r12, r14
.Ltmp212:
	mov	r2, 68(r1)                      ; 2-byte Folded Spill
	.loc	4 151 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:16
	mov	102(r1), r14                    ; 2-byte Folded Reload
	and	r13, r14
	mov	r13, r12
.Ltmp213:
	.loc	4 0 16 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:16
	mov	92(r1), r13                     ; 2-byte Folded Reload
.Ltmp214:
	.loc	4 151 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	add	r14, r13
.Ltmp215:
	.loc	4 0 11                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r13, 92(r1)                     ; 2-byte Folded Spill
.Ltmp216:
	.loc	4 151 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	cmp	r14, r13
	mov	r2, r14
	.loc	4 144 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:11
	mov	#1, r11
	bic	r8, r11
	add	r7, r11
.Ltmp217:
	.loc	4 143 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:11
	mov	#1, r8
	mov	70(r1), r10                     ; 2-byte Folded Reload
	bic	r10, r8
	add	r5, r8
.Ltmp218:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r8, 90(r1)                      ; 2-byte Folded Spill
	mov	r9, 96(r1)                      ; 2-byte Folded Spill
.Ltmp219:
	.loc	4 145 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	cmp	r4, r9
	mov	r2, r10
	.loc	4 149 22                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:22
	mov	84(r1), r13                     ; 2-byte Folded Reload
.Ltmp220:
	xor	r13, r12
.Ltmp221:
	.loc	4 0 22 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:22
	mov	r12, 84(r1)                     ; 2-byte Folded Spill
	.loc	4 141 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:16
	mov	r6, r4
	xor	r15, r4
	.loc	4 141 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:25
	sub	r6, r4
.Ltmp222:
	.loc	4 147 15 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:147:15
	mov	88(r1), r12                     ; 2-byte Folded Reload
.Ltmp223:
	and	r12, r6
.Ltmp224:
	.loc	4 151 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:16
	and	r6, r8
	.loc	4 151 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	mov	76(r1), r12                     ; 2-byte Folded Reload
.Ltmp225:
	add	r12, r8
	mov	r11, 98(r1)                     ; 2-byte Folded Spill
.Ltmp226:
	.loc	4 152 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:16
	mov	r11, r7
	and	r6, r7
	.loc	4 152 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	mov	94(r1), r12                     ; 2-byte Folded Reload
.Ltmp227:
	add	r12, r7
	.loc	4 151 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	mov	#1, r11
	bic	r14, r11
	.loc	4 152 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	mov	#1, r9
	mov	68(r1), r12                     ; 2-byte Folded Reload
.Ltmp228:
	bic	r12, r9
	.loc	4 153 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:11
	mov	#1, r12
	mov	72(r1), r13                     ; 2-byte Folded Reload
.Ltmp229:
	bic	r13, r12
	.loc	4 145 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	mov	#1, r14
	bic	r10, r14
	mov	104(r1), r5                     ; 2-byte Folded Reload
.Ltmp230:
	.loc	4 141 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:25
	mov	#1, r10
	mov	74(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r10
	sub	r10, r4
.Ltmp231:
	.loc	4 145 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:16
	mov	88(r1), r13                     ; 2-byte Folded Reload
.Ltmp232:
	and	r13, r4
.Ltmp233:
	.loc	4 145 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	mov	80(r1), r13                     ; 2-byte Folded Reload
.Ltmp234:
	add	r13, r4
	add	r14, r4
.Ltmp235:
	.loc	4 153 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:16
	mov	r4, r10
	and	r6, r10
	.loc	4 153 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:11
	add	r15, r10
	add	r12, r10
.Ltmp236:
	.loc	4 149 22 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:22
	mov	78(r1), r12                     ; 2-byte Folded Reload
.Ltmp237:
	xor	r12, r6
.Ltmp238:
	.loc	4 152 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	add	r7, r9
.Ltmp239:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	102(r1), r7                     ; 2-byte Folded Reload
.Ltmp240:
	mov	r6, r13
	.loc	4 151 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	add	r8, r11
.Ltmp241:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	84(r1), r6                      ; 2-byte Folded Reload
	.loc	4 149 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:31
	tst	r6
	mov	r2, r12
.Ltmp242:
	rra	r12
	and	#1, r12
	sub	r12, r13
.Ltmp243:
	.loc	4 0 31 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	106(r1), r8                     ; 2-byte Folded Reload
.Ltmp244:
	.loc	4 157 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:157:11
	mov	r8, r15
	swpb	r15
	mov.b	r15, r15
	add	r10, r10
.Ltmp245:
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	bis	r10, r15
.Ltmp246:
	.loc	4 156 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:156:11
	mov	r5, r14
	swpb	r14
	mov.b	r14, r14
	add	r9, r9
.Ltmp247:
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	bis	r9, r14
.Ltmp248:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	82(r1), r9                      ; 2-byte Folded Reload
.Ltmp249:
	mov	90(r1), r10                     ; 2-byte Folded Reload
.Ltmp250:
	.loc	4 155 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:155:11
	mov	r10, r12
	mov.b	r12, r12
	swpb	r12
	clrc
	rrc	r7
.Ltmp251:
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	bis	r12, r7
.Ltmp252:
	.loc	4 149 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:31
	add	#-1, r6
.Ltmp253:
	.loc	4 0 31 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	r8, r12
.Ltmp254:
	.loc	4 157 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:157:11
	add	r12, r12
.Ltmp255:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
.Ltmp256:
	.loc	4 156 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:156:11
	add	r5, r5
.Ltmp257:
	.loc	4 155 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:155:11
	clrc
	mov	r10, r12
.Ltmp258:
	rrc	r12
.Ltmp259:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r12, 90(r1)                     ; 2-byte Folded Spill
.Ltmp260:
	.loc	4 129 19 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:129:19
	add	#-1, r9
.Ltmp261:
	.loc	4 129 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:129:5
	tst	r9
	mov	r6, 84(r1)                      ; 2-byte Folded Spill
	mov	r13, r8
	mov	r4, r12
	jne	.LBB0_74
.Ltmp262:
; %bb.75:                               ;   in Loop: Header=BB0_73 Depth=1
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r6, 84(r1)                      ; 2-byte Folded Spill
	mov	r14, 94(r1)                     ; 2-byte Folded Spill
.Ltmp263:
	mov	r13, 4(r1)                      ; 2-byte Folded Spill
	mov	r15, 92(r1)                     ; 2-byte Folded Spill
.Ltmp264:
	.loc	4 306 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:306:10
	mov	542(r1), r9
	mov	r4, 88(r1)                      ; 2-byte Folded Spill
.Ltmp265:
	mov	r9, r4
	swpb	r4
	sxt	r4
	rra	r4
	mov	98(r1), r12                     ; 2-byte Folded Reload
.Ltmp266:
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
.Ltmp267:
	mov	r4, r11
	mov	100(r1), r12                    ; 2-byte Folded Reload
.Ltmp268:
	.loc	4 0 21 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:21
	mov	r14, 82(r1)                     ; 2-byte Folded Spill
	.loc	4 309 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:21
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp269:
	mov	r12, r6
	mov	r13, r7
	mov	r14, 68(r1)                     ; 2-byte Folded Spill
	mov	r15, 74(r1)                     ; 2-byte Folded Spill
.Ltmp270:
	.loc	4 307 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:307:10
	mov	470(r1), r9
	mov	r9, r10
	swpb	r10
	sxt	r10
	rra	r10
	mov	88(r1), r13                     ; 2-byte Folded Reload
.Ltmp271:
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
.Ltmp272:
	.loc	4 0 39 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:39
	mov	r14, 80(r1)                     ; 2-byte Folded Spill
	.loc	4 309 39                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:39
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp273:
	mov	r13, 52(r1)                     ; 2-byte Folded Spill
	mov	r14, 66(r1)                     ; 2-byte Folded Spill
	mov	r15, 72(r1)                     ; 2-byte Folded Spill
	.loc	4 309 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	add	r12, r6
.Ltmp274:
	cmp	r12, r6
	mov	#1, r12
	bic	r2, r12
	add	r13, r7
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
	add	r12, r7
.Ltmp275:
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r6, 70(r1)                      ; 2-byte Folded Spill
.Ltmp276:
	.loc	4 312 45 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:312:45
	mov	r6, r12
	mov	r7, r13
	mov	#27193, r14
	mov	#1622, r15
	call	#__mspabi_mpyl
.Ltmp277:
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
.Ltmp278:
	.loc	4 0 40 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:40
	mov	98(r1), r14                     ; 2-byte Folded Reload
.Ltmp279:
	.loc	4 304 13 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:13
	and	r10, r14
.Ltmp280:
	.loc	4 302 40                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:302:40
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
.Ltmp281:
	.loc	4 0 40 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:40
	mov	88(r1), r15                     ; 2-byte Folded Reload
.Ltmp282:
	.loc	4 304 24 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:24
	and	r11, r15
.Ltmp283:
	.loc	4 304 19 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:19
	add	r14, r15
	mov	100(r1), r8                     ; 2-byte Folded Reload
.Ltmp284:
	.loc	4 0 19                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:19
	mov	r10, 24(r1)                     ; 2-byte Folded Spill
.Ltmp285:
	.loc	4 304 13                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:13
	and	r10, r8
.Ltmp286:
	.loc	4 0 13                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:13
	mov	96(r1), r14                     ; 2-byte Folded Reload
.Ltmp287:
	mov	r11, 86(r1)                     ; 2-byte Folded Spill
.Ltmp288:
	.loc	4 304 24                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:24
	and	r11, r14
.Ltmp289:
	.loc	4 304 19                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:19
	add	r14, r8
.Ltmp290:
	cmp	r14, r8
	mov	#1, r9
	bic	r2, r9
	add	r15, r9
.Ltmp291:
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
.Ltmp292:
	cmp	r14, r8
	mov	#1, r12
	bic	r2, r12
	sub	r12, r9
.Ltmp293:
	sub	r14, r8
.Ltmp294:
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
.Ltmp295:
	.loc	4 0 44 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:44
	mov	r9, 20(r1)                      ; 2-byte Folded Spill
.Ltmp296:
	mov	r10, 18(r1)                     ; 2-byte Folded Spill
	.loc	4 315 42                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:42
	mov	r10, r11
	mov	#25609, r12
	mov	#4408, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
.Ltmp297:
	mov	r12, 54(r1)                     ; 2-byte Folded Spill
	mov	r13, 58(r1)                     ; 2-byte Folded Spill
	mov	r14, 62(r1)                     ; 2-byte Folded Spill
	mov	r15, 64(r1)                     ; 2-byte Folded Spill
	mov	52(r1), r13                     ; 2-byte Folded Reload
	.loc	4 309 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	cmp	r13, r7
	mov	r2, r12
	mov	r7, 90(r1)                      ; 2-byte Folded Spill
.Ltmp298:
	cmp	r13, r7
	jeq	.LBB0_77
.Ltmp299:
; %bb.76:                               ;   in Loop: Header=BB0_73 Depth=1
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r13
	bic	r12, r13
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
.Ltmp300:
.LBB0_77:                               ;   in Loop: Header=BB0_73 Depth=1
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
.Ltmp301:
	mov	r5, r12
	mov	r14, 78(r1)                     ; 2-byte Folded Spill
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp302:
	mov	r12, r5
.Ltmp303:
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
.Ltmp304:
	mov	r14, r10
	mov	r15, 56(r1)                     ; 2-byte Folded Spill
	.loc	4 308 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	add	r12, r5
.Ltmp305:
	cmp	r12, r5
	mov	#1, r15
	bic	r2, r15
	add	r13, r6
	add	r15, r6
.Ltmp306:
	cmp	r13, r6
	mov	r2, r12
	mov	r6, r4
.Ltmp307:
	cmp	r13, r6
	jeq	.LBB0_79
.Ltmp308:
; %bb.78:                               ;   in Loop: Header=BB0_73 Depth=1
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r15
	bic	r12, r15
.Ltmp309:
.LBB0_79:                               ;   in Loop: Header=BB0_73 Depth=1
	.loc	4 311 45 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:311:45
	mov	r5, r12
	mov	r4, r13
	mov	#27193, r14
	mov	r15, r6
	mov	#1622, r15
	call	#__mspabi_mpyl
.Ltmp310:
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
.Ltmp311:
	cmp	r11, r8
	mov	#1, r9
	bic	r2, r9
	add	r15, r9
.Ltmp312:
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
.Ltmp313:
	cmp	r14, r8
	mov	#1, r12
	bic	r2, r12
	sub	r12, r9
.Ltmp314:
	.loc	4 308 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	add	r7, r6
.Ltmp315:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r6, 86(r1)                      ; 2-byte Folded Spill
.Ltmp316:
	.loc	4 308 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	cmp	r7, r6
	mov	r2, 50(r1)                      ; 2-byte Folded Spill
	mov	68(r1), r13                     ; 2-byte Folded Reload
	mov	66(r1), r15                     ; 2-byte Folded Reload
	.loc	4 309 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	add	r15, r13
	mov	102(r1), r12                    ; 2-byte Folded Reload
	add	r13, r12
.Ltmp317:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
.Ltmp318:
	.loc	4 309 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	cmp	r13, r12
	mov	r2, 68(r1)                      ; 2-byte Folded Spill
	cmp	r15, r13
	mov	r2, 66(r1)                      ; 2-byte Folded Spill
	.loc	4 311 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:311:8
	sub	r14, r8
.Ltmp319:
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
.Ltmp320:
	.loc	4 0 44 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:44
	mov	r9, 16(r1)                      ; 2-byte Folded Spill
.Ltmp321:
	mov	r10, 14(r1)                     ; 2-byte Folded Spill
	.loc	4 314 42                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:42
	mov	r10, r11
	mov	#25609, r12
	mov	#4408, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
.Ltmp322:
	.loc	4 314 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:8
	add	r12, r5
.Ltmp323:
	cmp	r12, r5
	mov	r4, r6
	mov	#1, r11
	bic	r2, r11
	add	r13, r6
	add	r11, r6
.Ltmp324:
	cmp	r13, r6
	mov	r2, r12
	cmp	r13, r6
	jeq	.LBB0_81
.Ltmp325:
; %bb.80:                               ;   in Loop: Header=BB0_73 Depth=1
	.loc	4 0 8                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	#1, r11
	bic	r12, r11
.Ltmp326:
.LBB0_81:                               ;   in Loop: Header=BB0_73 Depth=1
	.loc	4 315 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	mov	#1, r12
	bic	r7, r12
	mov	90(r1), r5                      ; 2-byte Folded Reload
.Ltmp327:
	.loc	4 0 8 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	58(r1), r10                     ; 2-byte Folded Reload
	.loc	4 315 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	add	r10, r5
	add	r12, r5
	cmp	r10, r5
	mov	r2, r13
	cmp	r10, r5
	jeq	.LBB0_83
.Ltmp328:
; %bb.82:                               ;   in Loop: Header=BB0_73 Depth=1
	.loc	4 0 8                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	#1, r12
	bic	r13, r12
.Ltmp329:
.LBB0_83:                               ;   in Loop: Header=BB0_73 Depth=1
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
.Ltmp330:
	mov	#1, r10
	mov	50(r1), r8                      ; 2-byte Folded Reload
	bic	r8, r10
	add	r13, r10
.Ltmp331:
	mov	102(r1), r7                     ; 2-byte Folded Reload
	mov	62(r1), r13                     ; 2-byte Folded Reload
	.loc	4 315 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	add	r13, r7
	cmp	r13, r7
	mov	r2, r13
	mov	64(r1), r4                      ; 2-byte Folded Reload
	add	r9, r4
	mov	86(r1), r9                      ; 2-byte Folded Reload
.Ltmp332:
	.loc	4 314 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:8
	add	r14, r9
	add	r9, r11
.Ltmp333:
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
.Ltmp334:
	bic	r9, r10
	add	r13, r10
.Ltmp335:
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
.Ltmp336:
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
.Ltmp337:
	mov	r14, 86(r1)                     ; 2-byte Folded Spill
.Ltmp338:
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
.Ltmp339:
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
.Ltmp340:
	mov	r5, 90(r1)                      ; 2-byte Folded Spill
.Ltmp341:
	swpb	r10
	sxt	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
.Ltmp342:
	mov	r10, r12
	rra	r12
.Ltmp343:
	swpb	r15
	sxt	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
.Ltmp344:
	mov	r15, 72(r1)                     ; 2-byte Folded Spill
.Ltmp345:
	mov	r15, r11
	rra	r11
.Ltmp346:
	mov	r6, r4
.Ltmp347:
	clr	r6
	jmp	.LBB0_85
.Ltmp348:
.LBB0_84:                               ;   in Loop: Header=BB0_85 Depth=2
	mov	r13, 28(r1)                     ; 2-byte Folded Spill
	mov	62(r1), r10                     ; 2-byte Folded Reload
.Ltmp349:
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
.Ltmp350:
	.loc	4 325 35 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:325:35
	mov	r5, r12
.Ltmp351:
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
.Ltmp352:
	cmp	r6, r8
	mov	#1, r10
	bic	r2, r10
	add	r9, r10
.Ltmp353:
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
.Ltmp354:
	cmp	r11, r13
	mov	#1, r11
	bic	r2, r11
	add	r15, r11
.Ltmp355:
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
.Ltmp356:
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
.Ltmp357:
	mov	r14, 86(r1)                     ; 2-byte Folded Spill
.Ltmp358:
	add	r8, r8
.Ltmp359:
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
.Ltmp360:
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
.Ltmp361:
	mov	r5, 90(r1)                      ; 2-byte Folded Spill
.Ltmp362:
	swpb	r10
.Ltmp363:
	sxt	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
.Ltmp364:
	mov	r10, r12
	rra	r12
.Ltmp365:
	swpb	r11
	sxt	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
.Ltmp366:
	mov	r11, 72(r1)                     ; 2-byte Folded Spill
.Ltmp367:
	rra	r11
.Ltmp368:
	mov	102(r1), r6                     ; 2-byte Folded Reload
.Ltmp369:
	.loc	4 319 19 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:319:19
	add	#4, r6
.Ltmp370:
	.loc	4 319 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:319:5
	cmp	#68, r6
	jeq	.LBB0_97
.Ltmp371:
.LBB0_85:                               ;   Parent Loop BB0_73 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r11, 66(r1)                     ; 2-byte Folded Spill
.Ltmp372:
	mov	r12, 68(r1)                     ; 2-byte Folded Spill
.Ltmp373:
	mov	r10, 70(r1)                     ; 2-byte Folded Spill
.Ltmp374:
	mov	r1, r12
	add	#540, r12
.Ltmp375:
	.loc	4 320 14 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:320:14
	add	r6, r12
	mov	6(r12), r9
	mov	r9, r5
	swpb	r5
	sxt	r5
	rra	r5
	rra	r5
.Ltmp376:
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
.Ltmp377:
	mov	r12, 50(r1)                     ; 2-byte Folded Spill
	mov	r13, 64(r1)                     ; 2-byte Folded Spill
	mov	r14, 58(r1)                     ; 2-byte Folded Spill
	mov	r15, 60(r1)                     ; 2-byte Folded Spill
	mov	r1, r12
	add	#468, r12
.Ltmp378:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r6, 102(r1)                     ; 2-byte Folded Spill
.Ltmp379:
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
.Ltmp380:
	mov	r14, 56(r1)                     ; 2-byte Folded Spill
	mov	r15, 52(r1)                     ; 2-byte Folded Spill
	mov	50(r1), r14                     ; 2-byte Folded Reload
	.loc	4 322 31 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	add	r14, r4
.Ltmp381:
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
.Ltmp382:
	add	r14, r7
	cmp	r15, r7
	mov	r15, r11
	mov	r2, r15
	cmp	r11, r7
	jeq	.LBB0_87
.Ltmp383:
; %bb.86:                               ;   in Loop: Header=BB0_85 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r14
	bic	r15, r14
.Ltmp384:
.LBB0_87:                               ;   in Loop: Header=BB0_85 Depth=2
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
	jeq	.LBB0_89
.Ltmp385:
; %bb.88:                               ;   in Loop: Header=BB0_85 Depth=2
	.loc	4 0 49                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:49
	mov	#1, r14
	bic	r12, r14
.Ltmp386:
.LBB0_89:                               ;   in Loop: Header=BB0_85 Depth=2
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
.Ltmp387:
	mov	r14, 48(r1)                     ; 2-byte Folded Spill
	mov	r15, 44(r1)                     ; 2-byte Folded Spill
	mov	74(r1), r14                     ; 2-byte Folded Reload
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	add	r14, r12
.Ltmp388:
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	r12, 36(r1)                     ; 2-byte Folded Spill
.Ltmp389:
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	cmp	r14, r12
	mov	#1, r14
	bic	r2, r14
	add	r4, r13
	add	r14, r13
.Ltmp390:
	cmp	r4, r13
	mov	r2, r12
	mov	r13, 74(r1)                     ; 2-byte Folded Spill
.Ltmp391:
	cmp	r4, r13
	jeq	.LBB0_91
.Ltmp392:
; %bb.90:                               ;   in Loop: Header=BB0_85 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r14
	bic	r12, r14
.Ltmp393:
.LBB0_91:                               ;   in Loop: Header=BB0_85 Depth=2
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
.Ltmp394:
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
.Ltmp395:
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
	jeq	.LBB0_93
.Ltmp396:
; %bb.92:                               ;   in Loop: Header=BB0_85 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r15
	bic	r13, r15
.Ltmp397:
.LBB0_93:                               ;   in Loop: Header=BB0_85 Depth=2
	mov	r15, 34(r1)                     ; 2-byte Folded Spill
	.loc	4 323 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	mov	#1, r13
	bic	r12, r13
	add	r14, r6
	add	r13, r6
	cmp	r14, r6
	mov	r2, r12
	cmp	r14, r6
	jeq	.LBB0_95
.Ltmp398:
; %bb.94:                               ;   in Loop: Header=BB0_85 Depth=2
	.loc	4 0 49                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:49
	mov	#1, r13
	bic	r12, r13
.Ltmp399:
.LBB0_95:                               ;   in Loop: Header=BB0_85 Depth=2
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
.Ltmp400:
	mov	r14, 86(r1)                     ; 2-byte Folded Spill
	mov	r15, 32(r1)                     ; 2-byte Folded Spill
	.loc	4 323 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:12
	add	r5, r12
.Ltmp401:
	cmp	r5, r12
	mov	r13, r5
	mov	#1, r13
	bic	r2, r13
	add	r6, r5
	add	r13, r5
.Ltmp402:
	cmp	r6, r5
	mov	r2, r11
	cmp	r6, r5
	jne	.LBB0_96
	br	#.LBB0_84
.Ltmp403:
.LBB0_96:                               ;   in Loop: Header=BB0_85 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r13
	bic	r11, r13
	br	#.LBB0_84
.Ltmp404:
.LBB0_97:                               ;   in Loop: Header=BB0_73 Depth=1
	mov	r7, 34(r1)                      ; 2-byte Folded Spill
	mov	r4, 74(r1)                      ; 2-byte Folded Spill
	mov	2(r1), r7                       ; 2-byte Folded Reload
.Ltmp405:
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
.Ltmp406:
	mov	r7, r13
	mov	r4, r14
	mov	r4, r15
	call	#__mspabi_mpyll
.Ltmp407:
	mov	r12, r6
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
	mov	r14, 72(r1)                     ; 2-byte Folded Spill
	mov	r15, 70(r1)                     ; 2-byte Folded Spill
	mov	12(r1), r12                     ; 2-byte Folded Reload
.Ltmp408:
	.loc	4 377 41                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:41
	mov	r12, r5
	mov	r12, r13
.Ltmp409:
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
.Ltmp410:
	mov	r5, r14
	mov	r5, r15
	call	#__mspabi_mpyll
.Ltmp411:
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
.Ltmp412:
	mov	r12, r6
	mov	r13, r7
.Ltmp413:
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
.Ltmp414:
	.loc	4 0 39                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:39
	mov	r7, r8
	.loc	4 377 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:26
	add	r12, r6
.Ltmp415:
	cmp	r12, r6
	mov	#1, r11
	bic	r2, r11
	add	r13, r8
	add	r11, r8
.Ltmp416:
	cmp	r13, r8
	mov	r2, r12
	cmp	r13, r8
	jeq	.LBB0_99
.Ltmp417:
; %bb.98:                               ;   in Loop: Header=BB0_73 Depth=1
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r11
	bic	r12, r11
.Ltmp418:
.LBB0_99:                               ;   in Loop: Header=BB0_73 Depth=1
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
	jeq	.LBB0_101
.Ltmp419:
; %bb.100:                              ;   in Loop: Header=BB0_73 Depth=1
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r12
	bic	r13, r12
.Ltmp420:
.LBB0_101:                              ;   in Loop: Header=BB0_73 Depth=1
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	mov	70(r1), r13                     ; 2-byte Folded Reload
	mov	68(r1), r5                      ; 2-byte Folded Reload
	add	r13, r5
	mov	72(r1), r6                      ; 2-byte Folded Reload
.Ltmp421:
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	66(r1), r13                     ; 2-byte Folded Reload
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	add	r13, r6
	cmp	r13, r6
	mov	r2, r13
	.loc	4 377 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:26
	add	r14, r4
	add	r4, r11
.Ltmp422:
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
.Ltmp423:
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
.Ltmp424:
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
.Ltmp425:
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
.Ltmp426:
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
.Ltmp427:
	.loc	4 330 35 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:330:35
	mov	90(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 536(r1)
.Ltmp428:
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
.Ltmp429:
	.loc	4 0 0 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:0
	swpb	r14
.Ltmp430:
	sxt	r14
.Ltmp431:
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
.Ltmp432:
	mov	r14, 90(r1)                     ; 2-byte Folded Spill
.Ltmp433:
	rra	r14
.Ltmp434:
	swpb	r4
	sxt	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
.Ltmp435:
	mov	r4, r12
	rra	r12
.Ltmp436:
	jmp	.LBB0_103
.Ltmp437:
.LBB0_102:                              ;   in Loop: Header=BB0_103 Depth=2
	mov	64(r1), r15                     ; 2-byte Folded Reload
.Ltmp438:
	.loc	4 387 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:387:21
	mov	r12, 0(r15)
	.loc	4 387 35 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:387:35
	mov	r13, r12
.Ltmp439:
	and	#16383, r12
	.loc	4 387 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:387:21
	mov	r12, 2(r15)
	mov	56(r1), r15                     ; 2-byte Folded Reload
	.loc	4 388 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:388:21
	mov	48(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 0(r15)
.Ltmp440:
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
.Ltmp441:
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
.Ltmp442:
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
.Ltmp443:
	cmp	r11, r8
	mov	#1, r6
	bic	r2, r6
	add	r12, r6
.Ltmp444:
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
.Ltmp445:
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
.Ltmp446:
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
.Ltmp447:
	add	r8, r8
.Ltmp448:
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
.Ltmp449:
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
.Ltmp450:
	swpb	r6
.Ltmp451:
	sxt	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
.Ltmp452:
	mov	r6, 90(r1)                      ; 2-byte Folded Spill
.Ltmp453:
	mov	r6, r14
	rra	r14
.Ltmp454:
	swpb	r4
	sxt	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
.Ltmp455:
	mov	r4, r12
	rra	r12
.Ltmp456:
	mov	72(r1), r6                      ; 2-byte Folded Reload
.Ltmp457:
	.loc	4 382 19 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:382:19
	add	#4, r6
.Ltmp458:
	.loc	4 382 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:382:5
	cmp	#68, r6
	mov	r13, r8
	mov	r7, r15
	jne	.LBB0_103
	br	#.LBB0_72
.Ltmp459:
.LBB0_103:                              ;   Parent Loop BB0_73 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r12, 66(r1)                     ; 2-byte Folded Spill
.Ltmp460:
	mov	r14, 68(r1)                     ; 2-byte Folded Spill
.Ltmp461:
	mov	r8, 70(r1)                      ; 2-byte Folded Spill
.Ltmp462:
	mov	r10, 74(r1)                     ; 2-byte Folded Spill
.Ltmp463:
	mov	r1, r12
	add	#396, r12
.Ltmp464:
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
.Ltmp465:
	mov	r13, 52(r1)                     ; 2-byte Folded Spill
	mov	r14, 58(r1)                     ; 2-byte Folded Spill
	mov	r15, 62(r1)                     ; 2-byte Folded Spill
	mov	r1, r13
	add	#324, r13
.Ltmp466:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r6, 72(r1)                      ; 2-byte Folded Spill
.Ltmp467:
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
.Ltmp468:
	mov	r13, r7
	mov	r14, 54(r1)                     ; 2-byte Folded Spill
	mov	r15, 60(r1)                     ; 2-byte Folded Spill
	mov	52(r1), r15                     ; 2-byte Folded Reload
	mov	102(r1), r13                    ; 2-byte Folded Reload
	.loc	4 386 12 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r13, r12
.Ltmp469:
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	r12, 48(r1)                     ; 2-byte Folded Spill
.Ltmp470:
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	cmp	r13, r12
	mov	#1, r13
	bic	r2, r13
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	mov	#1, r14
	mov	38(r1), r12                     ; 2-byte Folded Reload
	bic	r12, r14
	add	r15, r5
.Ltmp471:
	add	r14, r5
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r5, r7
	add	r13, r7
.Ltmp472:
	cmp	r5, r7
	mov	r2, r12
	cmp	r5, r7
	jeq	.LBB0_105
.Ltmp473:
; %bb.104:                              ;   in Loop: Header=BB0_103 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r13
	bic	r12, r13
.Ltmp474:
.LBB0_105:                              ;   in Loop: Header=BB0_103 Depth=2
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	cmp	r15, r5
	mov	r2, r12
	cmp	r15, r5
	mov	94(r1), r13                     ; 2-byte Folded Reload
	jeq	.LBB0_107
.Ltmp475:
; %bb.106:                              ;   in Loop: Header=BB0_103 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r14
	bic	r12, r14
.Ltmp476:
.LBB0_107:                              ;   in Loop: Header=BB0_103 Depth=2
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
.Ltmp477:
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
.Ltmp478:
	mov	r14, 46(r1)                     ; 2-byte Folded Spill
	mov	r15, 44(r1)                     ; 2-byte Folded Spill
	mov	70(r1), r11                     ; 2-byte Folded Reload
	mov	36(r1), r14                     ; 2-byte Folded Reload
	.loc	4 385 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	add	r14, r11
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	add	r11, r12
.Ltmp479:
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
	jeq	.LBB0_109
.Ltmp480:
; %bb.108:                              ;   in Loop: Header=BB0_103 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r10
	bic	r11, r10
.Ltmp481:
.LBB0_109:                              ;   in Loop: Header=BB0_103 Depth=2
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	mov	#1, r8
	bic	r15, r8
	add	r9, r13
	add	r8, r13
.Ltmp482:
	cmp	r9, r13
	mov	r2, r15
	cmp	r9, r13
	jeq	.LBB0_102
.Ltmp483:
; %bb.110:                              ;   in Loop: Header=BB0_103 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r8
	bic	r15, r8
	jmp	.LBB0_102
.Ltmp484:
.LBB0_111:
	.loc	4 165 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:165:10
	mov	96(r1), r12                     ; 2-byte Folded Reload
.Ltmp485:
	mov	r12, 320(r1)
.Ltmp486:
	.loc	4 164 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:164:10
	mov	r13, 316(r1)
	.loc	4 163 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:163:10
	mov	106(r1), r12                    ; 2-byte Folded Reload
	mov	r12, 312(r1)
.Ltmp487:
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
.Ltmp488:
	.loc	4 0 10 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:10
	mov	r1, r12
	add	#620, r12
	mov	r1, r13
	add	#540, r13
.Ltmp489:
	.loc	4 75 52 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:75:52
	mov	#72, r14
	call	#memcpy
.Ltmp490:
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
.Ltmp491:
.LBB0_112:                              ; =>This Inner Loop Header: Depth=1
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
.Ltmp492:
	.loc	4 78 19                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:19
	add	#4, r12
.Ltmp493:
	.loc	4 78 5                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:5
	cmp	#72, r12
	jne	.LBB0_112
.Ltmp494:
; %bb.113:
	.loc	4 80 25 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:80:25
	swpb	r10
.Ltmp495:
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
	.loc	4 82 19 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:82:19
	mov	614(r1), r9
.Ltmp496:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r12
	xor	650(r1), r12
	.loc	4 83 75 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r9, r12
	mov	r12, r13
.Ltmp497:
	.loc	4 82 19 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:82:19
	mov	612(r1), r4
.Ltmp498:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r12
	xor	648(r1), r12
	.loc	4 83 75 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r12, 104(r1)                    ; 2-byte Folded Spill
	cmp	r4, r12
	mov	#1, r12
	bic	r2, r12
	sub	r12, r13
.Ltmp499:
	.loc	4 0 75                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:75
	mov	r13, 106(r1)                    ; 2-byte Folded Spill
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r12
	xor	646(r1), r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r9, r12
	mov	r12, r13
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r12
	xor	644(r1), r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	cmp	r4, r12
	mov	#1, r12
	bic	r2, r12
	sub	r12, r13
.Ltmp500:
	.loc	4 0 75                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:75
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r12
	xor	642(r1), r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r9, r12
	mov	r12, r13
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r6
	xor	640(r1), r6
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r6
	mov	#1, r12
	bic	r2, r12
	sub	r12, r13
.Ltmp501:
	.loc	4 0 75                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:75
	mov	r13, 98(r1)                     ; 2-byte Folded Spill
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r7
	xor	638(r1), r7
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r9, r7
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r11
	xor	636(r1), r11
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r11
	mov	#1, r12
	bic	r2, r12
	sub	r12, r7
.Ltmp502:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r5
	xor	634(r1), r5
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r9, r5
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r15
	xor	632(r1), r15
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r15
	mov	#1, r12
	bic	r2, r12
	sub	r12, r5
.Ltmp503:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r13
	xor	630(r1), r13
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r9, r13
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r12
	xor	628(r1), r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r12
	mov	#1, r10
	bic	r2, r10
	sub	r10, r13
.Ltmp504:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r10
	xor	626(r1), r10
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r9, r10
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r14
	xor	624(r1), r14
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r14
	mov	#1, r8
	bic	r2, r8
	sub	r8, r10
	sub	r4, r14
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r14, 624(r1)
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r4, r12
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r12, 628(r1)
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r4, r15
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r15, 632(r1)
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r4, r11
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r11, 636(r1)
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r4, r6
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r6, 640(r1)
	mov	100(r1), r12                    ; 2-byte Folded Reload
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r4, r12
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r12, 644(r1)
	mov	104(r1), r12                    ; 2-byte Folded Reload
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r4, r12
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r12, 648(r1)
	mov	r10, 626(r1)
	mov	r13, 630(r1)
	mov	r5, 634(r1)
	mov	r7, 638(r1)
	mov	98(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 642(r1)
	mov	102(r1), r12                    ; 2-byte Folded Reload
	mov	r12, 646(r1)
	mov	106(r1), r12                    ; 2-byte Folded Reload
	mov	r12, 650(r1)
.Ltmp505:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r15
	xor	622(r1), r15
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r9, r15
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r11
	xor	620(r1), r11
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r11
	mov	#1, r12
	bic	r2, r12
	sub	r12, r15
.Ltmp506:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r10
	xor	654(r1), r10
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r9, r10
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r12
	xor	652(r1), r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
	cmp	r4, r12
	mov	#1, r12
	bic	r2, r12
	sub	r12, r10
	sub	r4, r11
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r11, 620(r1)
	mov	r15, 622(r1)
.Ltmp507:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r12
	xor	666(r1), r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r9, r12
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r13
	xor	664(r1), r13
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r13
	mov	#1, r14
	bic	r2, r14
	sub	r14, r12
.Ltmp508:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r7
	xor	662(r1), r7
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r9, r7
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r5
	xor	660(r1), r5
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r5
	mov	#1, r14
	bic	r2, r14
	sub	r14, r7
.Ltmp509:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r6
	xor	658(r1), r6
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r9, r6
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r14
	xor	656(r1), r14
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r14
	mov	#1, r8
	bic	r2, r8
	sub	r8, r6
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r10, 654(r1)
	mov	106(r1), r10                    ; 2-byte Folded Reload
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r4, r10
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r10, 652(r1)
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r4, r14
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r14, 656(r1)
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r4, r5
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r5, 660(r1)
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r4, r13
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r13, 664(r1)
.Ltmp510:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r13
	xor	668(r1), r13
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r13, r14
	sub	r4, r14
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r14, 668(r1)
	mov	r6, 658(r1)
	mov	r7, 662(r1)
	mov	r12, 666(r1)
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r13
	mov	r2, r12
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r13
	xor	670(r1), r13
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r9, r13
	mov	#1, r14
	bic	r12, r14
	sub	r14, r13
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r13, 670(r1)
.Ltmp511:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r12
	xor	672(r1), r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r12, r13
	sub	r4, r13
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r14
	xor	674(r1), r14
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r13, 672(r1)
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r12
	mov	r2, r12
	sub	r9, r14
	mov	#1, r13
	bic	r12, r13
	sub	r13, r14
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r14, 674(r1)
.Ltmp512:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r12
	xor	676(r1), r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r12, r13
	sub	r4, r13
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r14
	xor	678(r1), r14
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r13, 676(r1)
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r12
	mov	r2, r12
	sub	r9, r14
	mov	#1, r13
	bic	r12, r13
	sub	r13, r14
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r14, 678(r1)
.Ltmp513:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r12
	xor	680(r1), r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r12, r13
	sub	r4, r13
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r14
	xor	682(r1), r14
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r13, 680(r1)
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r12
	mov	r2, r12
	sub	r9, r14
	mov	#1, r13
	bic	r12, r13
	sub	r13, r14
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r14, 682(r1)
.Ltmp514:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r12
	xor	684(r1), r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r12, r13
	sub	r4, r13
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r14
	xor	686(r1), r14
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r13, 684(r1)
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r12
	mov	r2, r12
	sub	r9, r14
	mov	#1, r13
	bic	r12, r13
	sub	r13, r14
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r14, 686(r1)
.Ltmp515:
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r4, r12
	xor	688(r1), r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r12
	mov	r2, r13
	sub	r4, r12
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	r9, r14
	xor	690(r1), r14
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r12, 688(r1)
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r9, r14
	mov	#1, r12
	bic	r13, r12
	sub	r12, r14
	.loc	4 83 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:52
	mov	r14, 690(r1)
	clr	r12
.Ltmp516:
.LBB0_114:                              ; =>This Inner Loop Header: Depth=1
	.loc	4 0 52                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:52
	mov	r1, r13
	add	#620, r13
.Ltmp517:
	.loc	4 86 26 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	add	r12, r13
	.loc	4 87 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	mov	r11, 0(r13)
	mov	r15, r14
	and	#16383, r14
	mov	r14, 2(r13)
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	swpb	r15
	sxt	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	.loc	4 86 18 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	4(r13), r14
	mov	r14, r11
	add	r15, r11
	cmp	r14, r11
	mov	#1, r14
	bic	r2, r14
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r15
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	6(r13), r15
	add	r14, r15
	mov	r11, 4(r13)
	mov	r15, 6(r13)
.Ltmp518:
	.loc	4 85 19 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:85:19
	add	#4, r12
.Ltmp519:
	.loc	4 85 5 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:85:5
	cmp	#68, r12
	jne	.LBB0_114
.Ltmp520:
; %bb.115:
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
.Ltmp521:
.LBB0_116:                              ; =>This Inner Loop Header: Depth=1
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
.Ltmp522:
	.loc	4 91 19                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:19
	add	#4, r12
.Ltmp523:
	.loc	4 91 5                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:5
	cmp	#72, r12
	jne	.LBB0_116
.Ltmp524:
; %bb.117:
	.loc	4 94 21 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:21
	mov	622(r1), r12
	mov	620(r1), r15
	clr	r13
.Ltmp525:
.LBB0_118:                              ; =>This Inner Loop Header: Depth=1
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
.Ltmp526:
	.loc	4 93 19 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:93:19
	add	#4, r13
.Ltmp527:
	.loc	4 93 5 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:93:5
	cmp	#68, r13
	jne	.LBB0_118
.Ltmp528:
; %bb.119:
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r1, r10
	add	#540, r10
	mov	r1, r9
.Ltmp529:
	add	#620, r9
.Ltmp530:
	.loc	4 99 17 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:99:17
	mov	r10, r12
	mov	r9, r13
	mov	#72, r14
	call	#memcpy
.Ltmp531:
	.file	5 "/home/marian/.hermes/cache/scratch" "w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h" md5 0x758585dcf058aa8ac281948328308fb6
	.loc	5 254 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r9, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp532:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
	mov	r1, r12
	add	#236, r12
.Ltmp533:
	.loc	4 431 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:431:10
	mov	r10, r13
	mov	#72, r14
	call	#memcpy
.Ltmp534:
	.loc	5 254 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp535:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp536:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#468, r10
.Ltmp537:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp538:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp539:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#396, r10
.Ltmp540:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp541:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp542:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#324, r10
.Ltmp543:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp544:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	clr	r11
.Ltmp545:
	.loc	5 255 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp546:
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
.Ltmp547:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp548:
	.loc	3 440 5                         ; ./scalar_impl.h:440:5
	mov	0(r1), r12                      ; 2-byte Folded Reload
	add	#8, r12
	mov	r12, 80(r1)                     ; 2-byte Folded Spill
	clr	r7
	clr	r14
	clr	r6
	clr	r12
	clr	r8
	clr	r5
	jmp	.LBB0_121
.Ltmp549:
.LBB0_120:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	mov	100(r1), r13                    ; 2-byte Folded Reload
	add	r13, r5
	mov	104(r1), r13                    ; 2-byte Folded Reload
	bis	r13, r6
.Ltmp550:
	mov	96(r1), r13                     ; 2-byte Folded Reload
	bis	r13, r14
.Ltmp551:
	mov	106(r1), r13                    ; 2-byte Folded Reload
	bis	r13, r7
.Ltmp552:
	bis	r10, r11
.Ltmp553:
	.loc	3 440 26                        ; ./scalar_impl.h:440:26
	inc	r12
.Ltmp554:
	.loc	3 440 5 is_stmt 0               ; ./scalar_impl.h:440:5
	cmp	#18, r12
	jne	.LBB0_121
	br	#.LBB0_205
.Ltmp555:
.LBB0_121:                              ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_126 Depth 2
                                        ;     Child Loop BB0_128 Depth 2
                                        ;     Child Loop BB0_130 Depth 2
                                        ;     Child Loop BB0_132 Depth 2
                                        ;     Child Loop BB0_134 Depth 2
                                        ;     Child Loop BB0_136 Depth 2
                                        ;     Child Loop BB0_138 Depth 2
                                        ;     Child Loop BB0_140 Depth 2
                                        ;     Child Loop BB0_142 Depth 2
                                        ;     Child Loop BB0_144 Depth 2
                                        ;     Child Loop BB0_146 Depth 2
                                        ;     Child Loop BB0_148 Depth 2
                                        ;     Child Loop BB0_150 Depth 2
                                        ;     Child Loop BB0_152 Depth 2
                                        ;     Child Loop BB0_156 Depth 2
                                        ;     Child Loop BB0_164 Depth 2
                                        ;     Child Loop BB0_166 Depth 2
                                        ;     Child Loop BB0_168 Depth 2
                                        ;     Child Loop BB0_170 Depth 2
                                        ;     Child Loop BB0_172 Depth 2
                                        ;     Child Loop BB0_174 Depth 2
                                        ;     Child Loop BB0_176 Depth 2
                                        ;     Child Loop BB0_179 Depth 2
                                        ;     Child Loop BB0_181 Depth 2
                                        ;     Child Loop BB0_183 Depth 2
                                        ;     Child Loop BB0_185 Depth 2
                                        ;     Child Loop BB0_187 Depth 2
                                        ;     Child Loop BB0_189 Depth 2
                                        ;     Child Loop BB0_191 Depth 2
	.loc	3 0 5                           ; ./scalar_impl.h:0:5
	mov	r12, 90(r1)                     ; 2-byte Folded Spill
.Ltmp556:
	.loc	3 441 42 is_stmt 1              ; ./scalar_impl.h:441:42
	add	r12, r12
	add	r12, r12
	mov	r1, r13
	add	#236, r13
	add	r12, r13
.Ltmp557:
	mov	2(r13), r10
	mov	0(r13), r4
.Ltmp558:
	.loc	3 443 9                         ; ./scalar_impl.h:443:9
	cmp	#8, r8
	jge	.LBB0_124
.Ltmp559:
; %bb.122:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 445 17                        ; ./scalar_impl.h:445:17
	cmp	#34, r5
	mov	r11, 102(r1)                    ; 2-byte Folded Spill
.Ltmp560:
	jge	.LBB0_125
.Ltmp561:
; %bb.123:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 17 is_stmt 0                ; ./scalar_impl.h:0:17
	clr	r13
	mov	#30, r15
	clr	r11
.Ltmp562:
	jmp	.LBB0_163
.Ltmp563:
.LBB0_124:                              ;   in Loop: Header=BB0_121 Depth=1
	mov	r4, 92(r1)                      ; 2-byte Folded Spill
.Ltmp564:
	mov.b	#1, r13
	mov	r5, r12
	clr	r4
	mov	#30, r5
.Ltmp565:
	mov	r11, 98(r1)                     ; 2-byte Folded Spill
.Ltmp566:
	mov	r7, 106(r1)                     ; 2-byte Folded Spill
.Ltmp567:
	clr	r7
	mov	r14, 96(r1)                     ; 2-byte Folded Spill
.Ltmp568:
	mov	r6, 104(r1)                     ; 2-byte Folded Spill
.Ltmp569:
	br	#.LBB0_178
.Ltmp570:
.LBB0_125:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 446 54 is_stmt 1              ; ./scalar_impl.h:446:54
	clrc
	mov.b	r5, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r11
.Ltmp571:
	sub.b	r12, r11
	mov	r1, r12
	add	#156, r12
	add	#8, r12
	sxt	r11
	add	r12, r11
	mov	r10, r12
	swpb	r12
	mov	r4, r13
	swpb	r13
	mov.b	r4, 164(r1)
	mov	r10, 88(r1)                     ; 2-byte Folded Spill
.Ltmp572:
	mov.b	r10, 166(r1)
	mov	r13, 98(r1)                     ; 2-byte Folded Spill
	mov.b	r13, 165(r1)
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	mov.b	r12, 167(r1)
	clr.b	171(r1)
	clr.b	170(r1)
	clr.b	169(r1)
	clr.b	168(r1)
	clr.b	163(r1)
	clr.b	162(r1)
	clr.b	161(r1)
	clr.b	160(r1)
	clr.b	159(r1)
	clr.b	158(r1)
	clr.b	157(r1)
	clr.b	156(r1)
	mov.b	3(r11), r12
	swpb	r12
	mov.b	2(r11), r13
	bis	r12, r13
	mov.b	r5, r10
	and.b	#7, r10
	mov.b	#15, r12
	bic.b	r10, r12
	clrc
	mov	r13, 106(r1)                    ; 2-byte Folded Spill
	rrc	r13
	cmp.b	#0, r12
	jeq	.LBB0_127
.Ltmp573:
.LBB0_126:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r13
	sub.b	#1, r12
	jne	.LBB0_126
.Ltmp574:
.LBB0_127:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 54 is_stmt 0                ; ./scalar_impl.h:0:54
	mov	r13, 94(r1)                     ; 2-byte Folded Spill
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	mov.b	1(r11), r13
	mov.b	0(r11), r12
	mov.b	5(r11), r15
	swpb	r15
	mov.b	4(r11), r9
	bis	r15, r9
	cmp.b	#0, r10
	mov	r9, 104(r1)                     ; 2-byte Folded Spill
	mov.b	r10, r15
	jeq	.LBB0_129
.Ltmp575:
.LBB0_128:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r9, r9
	sub.b	#1, r15
	jne	.LBB0_128
.Ltmp576:
.LBB0_129:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 54                          ; ./scalar_impl.h:0:54
	mov	r4, 92(r1)                      ; 2-byte Folded Spill
.Ltmp577:
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	cmp.b	#0, r10
	mov.b	r10, r15
	jeq	.LBB0_131
.Ltmp578:
.LBB0_130:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	106(r1), r4                     ; 2-byte Folded Reload
	add	r4, r4
	mov	r4, 106(r1)                     ; 2-byte Folded Spill
	sub.b	#1, r15
	jne	.LBB0_130
.Ltmp579:
.LBB0_131:                              ;   in Loop: Header=BB0_121 Depth=1
	swpb	r13
	bis	r12, r13
	mov.b	r10, r12
	xor.b	#15, r12
	clrc
	mov	r13, 96(r1)                     ; 2-byte Folded Spill
	rrc	r13
	cmp.b	#0, r12
	mov.b	r12, r15
	jeq	.LBB0_133
.Ltmp580:
.LBB0_132:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r13
	sub.b	#1, r15
	jne	.LBB0_132
.Ltmp581:
.LBB0_133:                              ;   in Loop: Header=BB0_121 Depth=1
	clrc
	mov	104(r1), r15                    ; 2-byte Folded Reload
	rrc	r15
	cmp.b	#0, r12
	jeq	.LBB0_135
.Ltmp582:
.LBB0_134:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r15
	sub.b	#1, r12
	jne	.LBB0_134
.Ltmp583:
.LBB0_135:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 54                          ; ./scalar_impl.h:0:54
	mov	r15, 104(r1)                    ; 2-byte Folded Spill
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	mov.b	6(r11), r15
	mov.b	7(r11), r12
	swpb	r12
	bis	r15, r12
.Ltmp584:
	cmp.b	#0, r10
	mov.b	r10, r15
	jeq	.LBB0_137
.Ltmp585:
.LBB0_136:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r12, r12
	sub.b	#1, r15
	jne	.LBB0_136
.Ltmp586:
.LBB0_137:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	mov	r8, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	mov	0(r1), r15                      ; 2-byte Folded Reload
	add	r11, r15
	.loc	3 446 0                         ; ./scalar_impl.h:446:0
	mov	94(r1), r4                      ; 2-byte Folded Reload
	bis	r4, r9
	mov	106(r1), r4                     ; 2-byte Folded Reload
	bis	r13, r4
	bis	r7, r4
.Ltmp587:
	bis	r14, r9
.Ltmp588:
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	mov	104(r1), r13                    ; 2-byte Folded Reload
	bis	r13, r12
	.loc	3 446 21                        ; ./scalar_impl.h:446:21
	bis	r6, r12
.Ltmp589:
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	cmp.b	#0, r10
	mov	96(r1), r13                     ; 2-byte Folded Reload
	jeq	.LBB0_139
.Ltmp590:
.LBB0_138:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r13, r13
	sub.b	#1, r10
	jne	.LBB0_138
.Ltmp591:
.LBB0_139:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 54                          ; ./scalar_impl.h:0:54
	mov	r8, 94(r1)                      ; 2-byte Folded Spill
.Ltmp592:
	.loc	3 446 21                        ; ./scalar_impl.h:446:21
	mov	102(r1), r14                    ; 2-byte Folded Reload
	bis	r14, r13
.Ltmp593:
	.loc	3 447 27 is_stmt 1              ; ./scalar_impl.h:447:27
	mov	r13, 0(r15)
	mov	r12, 6(r15)
	mov	r9, 4(r15)
	mov	r4, 2(r15)
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	mov.b	#64, r15
	sub.b	r5, r15
	mov	92(r1), r12                     ; 2-byte Folded Reload
.Ltmp594:
	mov.b	r12, 140(r1)
	mov	88(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 142(r1)
	mov	98(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 141(r1)
	mov	100(r1), r12                    ; 2-byte Folded Reload
	mov.b	r12, 143(r1)
	clrc
	mov.b	r15, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	mov	r1, r14
	add	#140, r14
	add	r12, r14
.Ltmp595:
	.loc	3 443 21                        ; ./scalar_impl.h:443:21
	cmp	#34, r5
	mov	r2, 106(r1)                     ; 2-byte Folded Spill
.Ltmp596:
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	clr.b	155(r1)
	clr.b	154(r1)
	clr.b	153(r1)
	clr.b	152(r1)
	clr.b	151(r1)
	clr.b	150(r1)
	clr.b	149(r1)
	clr.b	148(r1)
	clr.b	147(r1)
	clr.b	146(r1)
	clr.b	145(r1)
	clr.b	144(r1)
	mov.b	5(r14), r12
	swpb	r12
	mov.b	4(r14), r9
	bis	r12, r9
	mov.b	1(r14), r13
	mov.b	0(r14), r12
	mov	r12, 104(r1)                    ; 2-byte Folded Spill
	and.b	#7, r15
	mov.b	#15, r12
	bic.b	r15, r12
	mov	r9, r6
	add	r9, r9
	cmp.b	#0, r12
	jeq	.LBB0_141
.Ltmp597:
.LBB0_140:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r9, r9
	sub.b	#1, r12
	jne	.LBB0_140
.Ltmp598:
.LBB0_141:                              ;   in Loop: Header=BB0_121 Depth=1
	mov.b	7(r14), r4
	mov.b	6(r14), r8
	mov.b	2(r14), r12
	mov.b	3(r14), r14
	swpb	r14
	bis	r12, r14
	mov.b	r15, r7
	xor.b	#15, r7
	mov	r14, r10
	add	r14, r14
	cmp.b	#0, r7
	mov.b	r7, r12
	jeq	.LBB0_143
.Ltmp599:
.LBB0_142:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r14, r14
	sub.b	#1, r12
	jne	.LBB0_142
.Ltmp600:
.LBB0_143:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	mov	r4, r12
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	swpb	r12
	bis	r8, r12
	mov	r12, 86(r1)                     ; 2-byte Folded Spill
	mov	r12, r8
	add	r8, r8
	cmp.b	#0, r7
	jeq	.LBB0_145
.Ltmp601:
.LBB0_144:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r8, r8
	sub.b	#1, r7
	jne	.LBB0_144
.Ltmp602:
.LBB0_145:                              ;   in Loop: Header=BB0_121 Depth=1
	cmp.b	#0, r15
	mov.b	r15, r7
	mov	r13, r4
	jeq	.LBB0_147
.Ltmp603:
.LBB0_146:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r6
	sub.b	#1, r7
	jne	.LBB0_146
.Ltmp604:
.LBB0_147:                              ;   in Loop: Header=BB0_121 Depth=1
	cmp.b	#0, r15
	mov.b	r15, r7
	jeq	.LBB0_149
.Ltmp605:
.LBB0_148:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r10
	sub.b	#1, r7
	jne	.LBB0_148
.Ltmp606:
.LBB0_149:                              ;   in Loop: Header=BB0_121 Depth=1
	swpb	r4
	mov	104(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r4
.Ltmp607:
	cmp.b	#0, r15
	mov.b	r15, r13
	jeq	.LBB0_151
.Ltmp608:
.LBB0_150:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r4
	sub.b	#1, r13
	jne	.LBB0_150
.Ltmp609:
.LBB0_151:                              ;   in Loop: Header=BB0_121 Depth=1
	cmp.b	#0, r15
	mov	r6, r7
	mov	86(r1), r6                      ; 2-byte Folded Reload
	jeq	.LBB0_153
.Ltmp610:
.LBB0_152:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r6
	sub.b	#1, r15
	jne	.LBB0_152
.Ltmp611:
.LBB0_153:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 19                          ; ./scalar_impl.h:0:19
	mov	106(r1), r12                    ; 2-byte Folded Reload
	rra	r12
	mov	#1, r13
	bic	r12, r13
	bis	r8, r7
.Ltmp612:
	bis	r9, r10
.Ltmp613:
	bis	r14, r4
.Ltmp614:
	mov	94(r1), r12                     ; 2-byte Folded Reload
.Ltmp615:
	.loc	3 447 23 is_stmt 1              ; ./scalar_impl.h:447:23
	mov	r12, r9
	inc	r9
.Ltmp616:
	.loc	3 449 22                        ; ./scalar_impl.h:449:22
	mov	r5, r15
	add	#-34, r15
.Ltmp617:
	.loc	3 443 9                         ; ./scalar_impl.h:443:9
	cmp	#7, r12
	jeq	.LBB0_160
.Ltmp618:
; %bb.154:                              ;   in Loop: Header=BB0_121 Depth=1
	cmp	#34, r5
	jeq	.LBB0_160
.Ltmp619:
; %bb.155:                              ;   in Loop: Header=BB0_121 Depth=1
	mov	80(r1), r12                     ; 2-byte Folded Reload
	add	r12, r11
.Ltmp620:
.LBB0_156:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	.loc	3 445 17                        ; ./scalar_impl.h:445:17
	cmp	#64, r15
	jl	.LBB0_162
.Ltmp621:
; %bb.157:                              ;   in Loop: Header=BB0_156 Depth=2
	.loc	3 447 27                        ; ./scalar_impl.h:447:27
	mov	r4, 0(r11)
	mov	r10, 2(r11)
	mov	r7, 4(r11)
	mov	r6, 6(r11)
.Ltmp622:
	.loc	3 443 21                        ; ./scalar_impl.h:443:21
	cmp	#64, r15
	mov	r2, r12
	rra	r12
	mov	#1, r13
	bic	r12, r13
	clr	r12
.Ltmp623:
	.loc	3 449 22                        ; ./scalar_impl.h:449:22
	mov	r15, r5
	add	#-64, r5
.Ltmp624:
	.loc	3 447 23                        ; ./scalar_impl.h:447:23
	mov	r9, r8
	inc	r8
.Ltmp625:
	.loc	3 443 9                         ; ./scalar_impl.h:443:9
	cmp	#64, r15
	jeq	.LBB0_159
.Ltmp626:
; %bb.158:                              ;   in Loop: Header=BB0_156 Depth=2
	add	#8, r11
	cmp	#7, r9
	mov	r5, r15
	mov	r8, r9
	jl	.LBB0_156
.Ltmp627:
.LBB0_159:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 9 is_stmt 0                 ; ./scalar_impl.h:0:9
	mov	r4, 92(r1)                      ; 2-byte Folded Spill
	clr	r14
	mov	r14, 98(r1)                     ; 2-byte Folded Spill
	mov	r14, 106(r1)                    ; 2-byte Folded Spill
	mov	r14, 96(r1)                     ; 2-byte Folded Spill
	mov	r14, 104(r1)                    ; 2-byte Folded Spill
	jmp	.LBB0_161
.Ltmp628:
.LBB0_160:                              ;   in Loop: Header=BB0_121 Depth=1
	mov	r4, 92(r1)                      ; 2-byte Folded Spill
.Ltmp629:
	mov	r9, r8
	mov	r15, r5
	clr	r12
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
	mov	r12, 96(r1)                     ; 2-byte Folded Spill
	mov	r12, 104(r1)                    ; 2-byte Folded Spill
.Ltmp630:
.LBB0_161:                              ;   in Loop: Header=BB0_121 Depth=1
	mov	r6, r4
	jmp	.LBB0_178
.Ltmp631:
.LBB0_162:                              ;   in Loop: Header=BB0_121 Depth=1
	clr	r12
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
	mov	r7, r13
	clr	r7
.Ltmp632:
	clr	r14
	mov	r6, r11
	clr	r6
.Ltmp633:
	mov	r9, r8
	clr	r5
.Ltmp634:
.LBB0_163:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 453 26 is_stmt 1              ; ./scalar_impl.h:453:26
	mov.b	r4, 132(r1)
	mov.b	r10, 134(r1)
	mov	r4, 92(r1)                      ; 2-byte Folded Spill
.Ltmp635:
	mov	r4, r12
	swpb	r12
	mov.b	r12, 133(r1)
	mov.b	r13, 136(r1)
	mov	r10, 88(r1)                     ; 2-byte Folded Spill
.Ltmp636:
	swpb	r10
	mov.b	r10, 135(r1)
	mov.b	r11, 138(r1)
	mov	r13, 94(r1)                     ; 2-byte Folded Spill
	mov	r13, r12
	swpb	r12
	mov.b	r12, 137(r1)
	mov	r11, 86(r1)                     ; 2-byte Folded Spill
	mov	r11, r12
	swpb	r12
	mov.b	r12, 139(r1)
.Ltmp637:
	clrc
	mov.b	r5, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r13
	clr.b	r9
	sub.b	r12, r9
	mov	r1, r12
	add	#124, r12
	add	#8, r12
	sxt	r9
	add	r12, r9
	clr.b	131(r1)
	clr.b	130(r1)
	clr.b	129(r1)
	clr.b	128(r1)
	clr.b	127(r1)
	clr.b	126(r1)
	clr.b	125(r1)
	clr.b	124(r1)
	mov.b	3(r9), r12
	swpb	r12
	mov.b	2(r9), r10
	bis	r12, r10
	mov	r5, 100(r1)                     ; 2-byte Folded Spill
	mov.b	r5, r12
	and.b	#7, r12
	mov.b	#15, r11
	bic.b	r12, r11
	clrc
	mov	r10, 106(r1)                    ; 2-byte Folded Spill
	rrc	r10
	cmp.b	#0, r11
	jeq	.LBB0_165
.Ltmp638:
.LBB0_164:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r10
	sub.b	#1, r11
	jne	.LBB0_164
.Ltmp639:
.LBB0_165:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 26 is_stmt 0                ; ./scalar_impl.h:0:26
	mov	r10, 84(r1)                     ; 2-byte Folded Spill
	.loc	3 453 26                        ; ./scalar_impl.h:453:26
	mov.b	7(r9), r11
	mov	r11, 104(r1)                    ; 2-byte Folded Spill
	mov.b	6(r9), r11
	mov	r11, 82(r1)                     ; 2-byte Folded Spill
	mov.b	1(r9), r4
	mov.b	0(r9), r11
	mov	r11, 98(r1)                     ; 2-byte Folded Spill
	mov.b	4(r9), r11
	mov.b	5(r9), r5
	swpb	r5
	bis	r11, r5
	mov.b	r12, r10
	xor.b	#15, r10
	clrc
	mov	r5, r9
	rrc	r9
	cmp.b	#0, r10
	mov.b	r10, r11
	jeq	.LBB0_167
.Ltmp640:
.LBB0_166:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r9
	sub.b	#1, r11
	jne	.LBB0_166
.Ltmp641:
.LBB0_167:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 26                          ; ./scalar_impl.h:0:26
	mov	r4, r11
	.loc	3 453 26                        ; ./scalar_impl.h:453:26
	swpb	r11
	mov	98(r1), r4                      ; 2-byte Folded Reload
	bis	r4, r11
	clrc
	mov	r11, 98(r1)                     ; 2-byte Folded Spill
	mov	r11, r4
	rrc	r4
	cmp.b	#0, r10
	jeq	.LBB0_169
.Ltmp642:
.LBB0_168:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r4
	sub.b	#1, r10
	jne	.LBB0_168
.Ltmp643:
.LBB0_169:                              ;   in Loop: Header=BB0_121 Depth=1
	cmp.b	#0, r12
	mov.b	r12, r11
	jeq	.LBB0_171
.Ltmp644:
.LBB0_170:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	106(r1), r10                    ; 2-byte Folded Reload
	add	r10, r10
	mov	r10, 106(r1)                    ; 2-byte Folded Spill
	sub.b	#1, r11
	jne	.LBB0_170
.Ltmp645:
.LBB0_171:                              ;   in Loop: Header=BB0_121 Depth=1
	cmp.b	#0, r12
	mov.b	r12, r11
	mov	88(r1), r10                     ; 2-byte Folded Reload
	jeq	.LBB0_173
.Ltmp646:
.LBB0_172:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r5, r5
	sub.b	#1, r11
	jne	.LBB0_172
.Ltmp647:
.LBB0_173:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 26                          ; ./scalar_impl.h:0:26
	mov	r5, 96(r1)                      ; 2-byte Folded Spill
	mov	104(r1), r5                     ; 2-byte Folded Reload
	.loc	3 453 26                        ; ./scalar_impl.h:453:26
	swpb	r5
	mov	82(r1), r11                     ; 2-byte Folded Reload
	bis	r11, r5
	cmp.b	#0, r12
	mov.b	r12, r11
	jeq	.LBB0_175
.Ltmp648:
.LBB0_174:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r5, r5
	sub.b	#1, r11
	jne	.LBB0_174
.Ltmp649:
.LBB0_175:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 26                          ; ./scalar_impl.h:0:26
	mov	r5, 104(r1)                     ; 2-byte Folded Spill
	.loc	3 453 26                        ; ./scalar_impl.h:453:26
	cmp.b	#0, r12
	mov	98(r1), r5                      ; 2-byte Folded Reload
	jeq	.LBB0_177
.Ltmp650:
.LBB0_176:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r5, r5
	sub.b	#1, r12
	jne	.LBB0_176
.Ltmp651:
.LBB0_177:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 26                          ; ./scalar_impl.h:0:26
	mov	100(r1), r11                    ; 2-byte Folded Reload
	add	r15, r11
.Ltmp652:
	mov	106(r1), r12                    ; 2-byte Folded Reload
	.loc	3 453 0                         ; ./scalar_impl.h:453:0
	bis	r4, r12
	mov	96(r1), r15                     ; 2-byte Folded Reload
	mov	84(r1), r4                      ; 2-byte Folded Reload
	bis	r4, r15
	mov	104(r1), r4                     ; 2-byte Folded Reload
	bis	r9, r4
	.loc	3 453 21                        ; ./scalar_impl.h:453:21
	bis	r6, r4
.Ltmp653:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	r4, 104(r1)                     ; 2-byte Folded Spill
.Ltmp654:
	.loc	3 453 21                        ; ./scalar_impl.h:453:21
	bis	r14, r15
.Ltmp655:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	r15, 96(r1)                     ; 2-byte Folded Spill
.Ltmp656:
	.loc	3 453 21                        ; ./scalar_impl.h:453:21
	bis	r7, r12
.Ltmp657:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
.Ltmp658:
	.loc	3 453 21                        ; ./scalar_impl.h:453:21
	mov	102(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r5
.Ltmp659:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	r5, 98(r1)                      ; 2-byte Folded Spill
.Ltmp660:
	mov	r11, r12
.Ltmp661:
	clr	r5
.Ltmp662:
	mov	94(r1), r7                      ; 2-byte Folded Reload
.Ltmp663:
	mov	86(r1), r4                      ; 2-byte Folded Reload
.Ltmp664:
.LBB0_178:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 458 20 is_stmt 1              ; ./scalar_impl.h:458:20
	clrc
	mov	r12, r9
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r6
	sub.b	r12, r6
	mov	r8, 94(r1)                      ; 2-byte Folded Spill
	.loc	3 458 15 is_stmt 0              ; ./scalar_impl.h:458:15
	cmp	#8, r8
	mov	r2, r15
	mov	92(r1), r12                     ; 2-byte Folded Reload
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	mov.b	r12, 116(r1)
	mov.b	r10, 118(r1)
	swpb	r12
	mov.b	r12, 117(r1)
	mov.b	r7, 120(r1)
	swpb	r10
	mov.b	r10, 119(r1)
	mov.b	r4, 122(r1)
	swpb	r7
	mov.b	r7, 121(r1)
	swpb	r4
	mov.b	r4, 123(r1)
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
	mov.b	5(r6), r14
	mov.b	4(r6), r12
	mov	r12, 92(r1)                     ; 2-byte Folded Spill
	mov.b	1(r6), r11
	mov.b	0(r6), r10
	mov.b	3(r6), r12
	swpb	r12
	mov.b	2(r6), r7
	bis	r12, r7
	mov	r9, 100(r1)                     ; 2-byte Folded Spill
	mov.b	r9, r8
	and.b	#7, r8
	mov.b	#15, r4
	bic.b	r8, r4
	clrc
	mov	r7, r12
	rrc	r12
	cmp.b	#0, r4
	jeq	.LBB0_180
.Ltmp665:
.LBB0_179:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r12
	sub.b	#1, r4
	jne	.LBB0_179
.Ltmp666:
.LBB0_180:                              ;   in Loop: Header=BB0_121 Depth=1
	swpb	r11
	bis	r10, r11
	mov	r11, r4
	mov.b	r8, r11
	xor.b	#15, r11
	clrc
	mov	r4, 102(r1)                     ; 2-byte Folded Spill
	rrc	r4
	cmp.b	#0, r11
	mov.b	r11, r10
	jeq	.LBB0_182
.Ltmp667:
.LBB0_181:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r4
	sub.b	#1, r10
	jne	.LBB0_181
.Ltmp668:
.LBB0_182:                              ;   in Loop: Header=BB0_121 Depth=1
	swpb	r14
	mov	92(r1), r10                     ; 2-byte Folded Reload
	bis	r10, r14
	clrc
	mov	r14, r9
	rrc	r9
	cmp.b	#0, r11
	jeq	.LBB0_184
.Ltmp669:
.LBB0_183:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r9
	sub.b	#1, r11
	jne	.LBB0_183
.Ltmp670:
.LBB0_184:                              ;   in Loop: Header=BB0_121 Depth=1
	mov.b	6(r6), r11
	mov.b	7(r6), r6
	swpb	r6
	bis	r11, r6
	cmp.b	#0, r8
	mov.b	r8, r11
	jeq	.LBB0_186
.Ltmp671:
.LBB0_185:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r6, r6
	sub.b	#1, r11
	jne	.LBB0_185
.Ltmp672:
.LBB0_186:                              ;   in Loop: Header=BB0_121 Depth=1
	cmp.b	#0, r8
	mov.b	r8, r11
	jeq	.LBB0_188
.Ltmp673:
.LBB0_187:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r14, r14
	sub.b	#1, r11
	jne	.LBB0_187
.Ltmp674:
.LBB0_188:                              ;   in Loop: Header=BB0_121 Depth=1
	cmp.b	#0, r8
	mov.b	r8, r11
	jeq	.LBB0_190
.Ltmp675:
.LBB0_189:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r7, r7
	sub.b	#1, r11
	jne	.LBB0_189
.Ltmp676:
.LBB0_190:                              ;   in Loop: Header=BB0_121 Depth=1
	cmp.b	#0, r8
	mov	102(r1), r11                    ; 2-byte Folded Reload
	jeq	.LBB0_192
.Ltmp677:
.LBB0_191:                              ;   Parent Loop BB0_121 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r11, r11
	sub.b	#1, r8
	jne	.LBB0_191
.Ltmp678:
.LBB0_192:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 458 0                         ; ./scalar_impl.h:458:0
	rra	r15
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	and.b	r13, r15
	tst	r15
	jne	.LBB0_194
.Ltmp679:
; %bb.193:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r5
.Ltmp680:
.LBB0_194:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r15
	mov	94(r1), r8                      ; 2-byte Folded Reload
	jne	.LBB0_196
.Ltmp681:
; %bb.195:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r7
	jmp	.LBB0_197
.Ltmp682:
.LBB0_196:                              ;   in Loop: Header=BB0_121 Depth=1
	bis	r4, r7
.Ltmp683:
.LBB0_197:                              ;   in Loop: Header=BB0_121 Depth=1
	mov	98(r1), r10                     ; 2-byte Folded Reload
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r15
	jne	.LBB0_199
.Ltmp684:
; %bb.198:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r14
	jmp	.LBB0_200
.Ltmp685:
.LBB0_199:                              ;   in Loop: Header=BB0_121 Depth=1
	bis	r12, r14
.Ltmp686:
.LBB0_200:                              ;   in Loop: Header=BB0_121 Depth=1
	mov	90(r1), r12                     ; 2-byte Folded Reload
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r15
	jne	.LBB0_203
.Ltmp687:
; %bb.201:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r6
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r15
	jeq	.LBB0_202
	br	#.LBB0_120
.Ltmp688:
.LBB0_202:                              ;   in Loop: Header=BB0_121 Depth=1
	jmp	.LBB0_204
.Ltmp689:
.LBB0_203:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	bis	r9, r6
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r15
	jeq	.LBB0_204
	br	#.LBB0_120
.Ltmp690:
.LBB0_204:                              ;   in Loop: Header=BB0_121 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r11
	br	#.LBB0_120
.Ltmp691:
.LBB0_205:
	.loc	3 463 19 is_stmt 1              ; ./scalar_impl.h:463:19
	and	#511, r11
.Ltmp692:
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	mov	0(r1), r12                      ; 2-byte Folded Reload
.Ltmp693:
	.loc	3 463 13                        ; ./scalar_impl.h:463:13
	mov	r11, 64(r12)
	clr	70(r12)
	clr	68(r12)
	clr	66(r12)
.Ltmp694:
	.loc	3 0 13                          ; ./scalar_impl.h:0:13
	mov	r1, r10
	add	#236, r10
.Ltmp695:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
.Ltmp696:
	call	#memset
.Ltmp697:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp698:
	.loc	0 2 77 epilogue_begin           ; probe_inv.c:2:77
	add	#692, r1
	.cfi_def_cfa_offset 16
	pop	r10
	.cfi_def_cfa_offset 14
	pop	r9
	.cfi_def_cfa_offset 12
	pop	r8
.Ltmp699:
	.cfi_def_cfa_offset 10
	pop	r7
.Ltmp700:
	.cfi_def_cfa_offset 8
	pop	r6
.Ltmp701:
	.cfi_def_cfa_offset 6
	pop	r5
.Ltmp702:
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
.Ltmp703:
.Lfunc_end0:
	.size	w_inv, .Lfunc_end0-w_inv
	.cfi_endproc
	.file	6 "." "scalar.h" md5 0x93a053d04133359dbe489208be79ef5f
	.file	7 "/usr/lib/llvm-18/lib/clang/18/include" "__stddef_size_t.h" md5 0x2c44e821a2b1951cde2eb0fb2e656867
                                        ; -- End function
	.type	p521_const_modinfo_scalar,@object ; @p521_const_modinfo_scalar
	.section	.rodata,"a",@progbits
	.p2align	1, 0x0
