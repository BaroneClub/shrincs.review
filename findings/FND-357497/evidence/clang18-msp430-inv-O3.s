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
	sub	#678, r1
	.cfi_def_cfa_offset 694
	.cfi_offset r4, -4
	.cfi_offset r5, -6
	.cfi_offset r6, -8
	.cfi_offset r7, -10
	.cfi_offset r8, -12
	.cfi_offset r9, -14
	.cfi_offset r10, -16
	mov	r13, r7
.Ltmp0:
	mov	r12, 0(r1)                      ; 2-byte Folded Spill
.Ltmp1:
	.loc	3 412 22 prologue_end           ; ./scalar_impl.h:412:22
	mov	6(r7), r14
.Ltmp2:
	mov	4(r7), r12
.Ltmp3:
	mov	2(r7), r13
.Ltmp4:
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	0(r7), 222(r1)
.Ltmp5:
	.loc	3 418 31 is_stmt 0              ; ./scalar_impl.h:418:31
	mov	r13, r15
	and	#16383, r15
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r15, 224(r1)
.Ltmp6:
	.loc	3 419 19 is_stmt 1              ; ./scalar_impl.h:419:19
	swpb	r13
.Ltmp7:
	mov	r12, r15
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
.Ltmp8:
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r13, 226(r1)
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	swpb	r12
.Ltmp9:
	mov	r14, r13
.Ltmp10:
	add	r13, r13
	add	r13, r13
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	bis	r13, r12
.Ltmp11:
	.loc	3 418 31                        ; ./scalar_impl.h:418:31
	and	#16383, r12
.Ltmp12:
	.loc	3 418 29 is_stmt 0              ; ./scalar_impl.h:418:29
	mov	r12, 228(r1)
.Ltmp13:
	.loc	3 412 22 is_stmt 1              ; ./scalar_impl.h:412:22
	mov	12(r7), r11
.Ltmp14:
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	mov	r11, r13
	swpb	r13
	mov.b	r13, r13
	clrc
	rrc	r13
	rra	r13
.Ltmp15:
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	14(r7), r12
.Ltmp16:
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	mov	r12, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	bis	r13, r10
.Ltmp17:
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	10(r7), r15
.Ltmp18:
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	mov	r15, r13
	swpb	r13
	mov.b	r13, r13
	clrc
	rrc	r13
	rra	r13
	add	r11, r11
.Ltmp19:
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	bis	r13, r11
.Ltmp20:
	.loc	3 417 21                        ; ./scalar_impl.h:417:21
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
.Ltmp21:
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	8(r7), r13
.Ltmp22:
	.loc	3 417 21                        ; ./scalar_impl.h:417:21
	mov	r13, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	bis	r14, r9
.Ltmp23:
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r9, 230(r1)
.Ltmp24:
	mov	r11, 234(r1)
.Ltmp25:
	.loc	3 418 31 is_stmt 0              ; ./scalar_impl.h:418:31
	and	#16383, r10
.Ltmp26:
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r10, 236(r1)
	.loc	3 417 21 is_stmt 1              ; ./scalar_impl.h:417:21
	add	r15, r15
.Ltmp27:
	add	r15, r15
	add	r15, r15
	add	r15, r15
	swpb	r13
.Ltmp28:
	mov.b	r13, r13
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	bis	r15, r13
.Ltmp29:
	.loc	3 418 31                        ; ./scalar_impl.h:418:31
	and	#16383, r13
	.loc	3 418 29 is_stmt 0              ; ./scalar_impl.h:418:29
	mov	r13, 232(r1)
.Ltmp30:
	.loc	3 412 22 is_stmt 1              ; ./scalar_impl.h:412:22
	mov	20(r7), r14
.Ltmp31:
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	mov	r14, r11
	mov.b	r11, r11
	swpb	r11
	add	r11, r11
	add	r11, r11
.Ltmp32:
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	18(r7), r13
.Ltmp33:
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	clrc
	mov	r13, r15
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	bis	r11, r15
.Ltmp34:
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	16(r7), r11
.Ltmp35:
	.loc	3 417 21                        ; ./scalar_impl.h:417:21
	mov	r11, r10
	swpb	r10
	mov.b	r10, r10
	and	#63, r13
.Ltmp36:
	swpb	r13
	bis	r10, r13
	swpb	r12
	mov.b	r12, r12
	mov.b	r11, r11
.Ltmp37:
	swpb	r11
	bis	r12, r11
.Ltmp38:
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	22(r7), r12
.Ltmp39:
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r11, 238(r1)
	mov	r13, 240(r1)
.Ltmp40:
	mov	r15, 242(r1)
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	mov	r12, r13
	mov.b	r13, r13
	swpb	r13
	add	r13, r13
	add	r13, r13
	clrc
	rrc	r14
.Ltmp41:
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	bis	r13, r14
.Ltmp42:
	.loc	3 418 31                        ; ./scalar_impl.h:418:31
	and	#16383, r14
.Ltmp43:
	.loc	3 418 29 is_stmt 0              ; ./scalar_impl.h:418:29
	mov	r14, 244(r1)
.Ltmp44:
	.loc	3 412 22 is_stmt 1              ; ./scalar_impl.h:412:22
	mov	24(r7), r13
.Ltmp45:
	.loc	3 417 21                        ; ./scalar_impl.h:417:21
	clrc
	mov	r13, r11
	rrc	r11
	rra	r11
	rra	r11
	rra	r11
.Ltmp46:
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	26(r7), r14
.Ltmp47:
	.loc	3 417 21                        ; ./scalar_impl.h:417:21
	mov	r14, r15
	mov.b	r15, r15
	swpb	r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	bis	r11, r15
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	mov.b	r13, r13
.Ltmp48:
	swpb	r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	bis	r12, r13
.Ltmp49:
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	28(r7), r12
.Ltmp50:
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	clrc
	mov	r12, r10
	rrc	r10
	rra	r10
.Ltmp51:
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	30(r7), r11
.Ltmp52:
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r10, 252(r1)
.Ltmp53:
	mov	r13, 246(r1)
.Ltmp54:
	.loc	3 418 31 is_stmt 0              ; ./scalar_impl.h:418:31
	and	#16383, r15
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r15, 248(r1)
	.loc	3 419 19 is_stmt 1              ; ./scalar_impl.h:419:19
	mov.b	r12, r12
	clrc
	rrc	r14
	rra	r14
	swpb	r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	bis	r14, r12
.Ltmp55:
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r12, 250(r1)
.Ltmp56:
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	38(r7), r14
.Ltmp57:
	mov	34(r7), r13
.Ltmp58:
	mov	36(r7), r12
.Ltmp59:
	mov	32(r7), r15
.Ltmp60:
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r11, 254(r1)
.Ltmp61:
	.loc	3 418 31 is_stmt 0              ; ./scalar_impl.h:418:31
	mov	r15, r11
	and	#16383, r11
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r11, 256(r1)
.Ltmp62:
	.loc	3 419 19 is_stmt 1              ; ./scalar_impl.h:419:19
	mov	r12, r10
	add	r10, r10
	add	r10, r10
	mov	r13, r11
	swpb	r11
	mov.b	r11, r11
	clrc
	rrc	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	bis	r10, r11
.Ltmp63:
	swpb	r15
	add	r13, r13
	add	r13, r13
	mov.b	r15, r15
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	bis	r13, r15
.Ltmp64:
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r15, 258(r1)
.Ltmp65:
	.loc	3 418 31 is_stmt 0              ; ./scalar_impl.h:418:31
	and	#16383, r11
.Ltmp66:
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r11, 260(r1)
.Ltmp67:
	.loc	3 419 19 is_stmt 1              ; ./scalar_impl.h:419:19
	mov	r14, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	swpb	r12
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	bis	r13, r12
.Ltmp68:
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	42(r7), r11
.Ltmp69:
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	mov	r11, r13
	swpb	r13
	mov.b	r13, r13
	clrc
	rrc	r13
	rra	r13
.Ltmp70:
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	44(r7), r15
.Ltmp71:
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	mov	r15, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	bis	r13, r10
.Ltmp72:
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	40(r7), r13
.Ltmp73:
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	mov	r13, r9
	swpb	r9
	mov.b	r9, r9
	clrc
	rrc	r9
	rra	r9
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	bis	r9, r11
.Ltmp74:
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
.Ltmp75:
	.loc	3 417 54                        ; ./scalar_impl.h:417:54
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	.loc	3 417 21 is_stmt 0              ; ./scalar_impl.h:417:21
	bis	r14, r13
.Ltmp76:
	.loc	3 412 22 is_stmt 1              ; ./scalar_impl.h:412:22
	mov	46(r7), r14
.Ltmp77:
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r12, 262(r1)
.Ltmp78:
	.loc	3 418 31 is_stmt 0              ; ./scalar_impl.h:418:31
	and	#16383, r13
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r13, 264(r1)
.Ltmp79:
	mov	r11, 266(r1)
.Ltmp80:
	.loc	3 418 31                        ; ./scalar_impl.h:418:31
	and	#16383, r10
.Ltmp81:
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r10, 268(r1)
.Ltmp82:
	.loc	3 419 19 is_stmt 1              ; ./scalar_impl.h:419:19
	mov	r14, r12
	mov.b	r12, r12
	swpb	r12
	swpb	r15
	mov.b	r15, r15
	bis	r12, r15
.Ltmp83:
	swpb	r14
	mov.b	r14, r14
.Ltmp84:
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	48(r7), r11
.Ltmp85:
	.loc	3 417 54                        ; ./scalar_impl.h:417:54
	mov	r11, r9
	and	#63, r9
	swpb	r9
	.loc	3 417 21 is_stmt 0              ; ./scalar_impl.h:417:21
	bis	r14, r9
.Ltmp86:
	.loc	3 412 22 is_stmt 1              ; ./scalar_impl.h:412:22
	mov	50(r7), r12
.Ltmp87:
	mov	52(r7), r13
.Ltmp88:
	mov	54(r7), r10
.Ltmp89:
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r15, 270(r1)
	mov	r9, 272(r1)
.Ltmp90:
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	mov	r10, r14
	mov.b	r14, r14
	swpb	r14
	add	r14, r14
	add	r14, r14
	clrc
	mov	r13, r9
	rrc	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	bis	r14, r9
.Ltmp91:
	mov.b	r13, r13
	swpb	r13
	add	r13, r13
	add	r13, r13
	clrc
	mov	r12, r14
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	bis	r13, r14
.Ltmp92:
	mov.b	r12, r12
	swpb	r12
	add	r12, r12
	add	r12, r12
	clrc
	rrc	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	bis	r12, r11
.Ltmp93:
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	mov	#13, r12
	mov	#58, r15
	mov	#52, r8
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	clrc
	rrc	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
.Ltmp94:
	.loc	3 0 19                          ; ./scalar_impl.h:0:19
	mov	r7, 108(r1)                     ; 2-byte Folded Spill
.Ltmp95:
.LBB0_1:                                ; =>This Inner Loop Header: Depth=1
	.loc	3 416 17 is_stmt 1              ; ./scalar_impl.h:416:17
	cmp	#30, r15
	jlo	.LBB0_4
.Ltmp96:
; %bb.2:                                ;   in Loop: Header=BB0_1 Depth=1
	.loc	3 0 17 is_stmt 0                ; ./scalar_impl.h:0:17
	mov	r1, r13
	add	#222, r13
.Ltmp97:
	.loc	3 418 29 is_stmt 1              ; ./scalar_impl.h:418:29
	add	r8, r13
	mov	r11, 0(r13)
	.loc	3 418 31 is_stmt 0              ; ./scalar_impl.h:418:31
	mov	r14, r11
.Ltmp98:
	and	#16383, r11
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r11, 2(r13)
	.loc	3 419 19 is_stmt 1              ; ./scalar_impl.h:419:19
	swpb	r14
.Ltmp99:
	mov	r9, r13
	add	r13, r13
	add	r13, r13
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	bis	r13, r14
.Ltmp100:
	swpb	r9
.Ltmp101:
	mov	r10, r13
	add	r13, r13
	add	r13, r13
	mov.b	r9, r9
	clrc
	rrc	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	bis	r13, r9
.Ltmp102:
	.loc	3 414 21                        ; ./scalar_impl.h:414:21
	add	#4, r8
.Ltmp103:
	.loc	3 418 25                        ; ./scalar_impl.h:418:25
	inc	r12
.Ltmp104:
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	swpb	r10
.Ltmp105:
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
.Ltmp106:
	.loc	3 420 22                        ; ./scalar_impl.h:420:22
	add	#-30, r15
.Ltmp107:
	.loc	3 414 9                         ; ./scalar_impl.h:414:9
	tst	r15
	mov	r14, r11
.Ltmp108:
	.loc	3 0 9 is_stmt 0                 ; ./scalar_impl.h:0:9
	mov	r9, r14
.Ltmp109:
	mov	r10, r9
.Ltmp110:
	clr	r10
.Ltmp111:
	.loc	3 414 9                         ; ./scalar_impl.h:414:9
	jne	.LBB0_1
.Ltmp112:
; %bb.3:
	.loc	3 0 9                           ; ./scalar_impl.h:0:9
	clr	r15
.Ltmp113:
	.loc	3 412 22 is_stmt 1              ; ./scalar_impl.h:412:22
	mov	62(r7), r13
.Ltmp114:
	mov	r13, 106(r1)                    ; 2-byte Folded Spill
.Ltmp115:
	mov	60(r7), r13
.Ltmp116:
	mov	r13, 104(r1)                    ; 2-byte Folded Spill
.Ltmp117:
	mov	58(r7), r10
.Ltmp118:
	mov	56(r7), r9
.Ltmp119:
	.loc	3 0 22 is_stmt 0                ; ./scalar_impl.h:0:22
	clr	r11
	clr	r14
	jmp	.LBB0_5
.Ltmp120:
.LBB0_4:
	.loc	3 412 22                        ; ./scalar_impl.h:412:22
	mov	62(r7), r13
.Ltmp121:
	mov	r13, 106(r1)                    ; 2-byte Folded Spill
.Ltmp122:
	mov	60(r7), r13
.Ltmp123:
	mov	r13, 104(r1)                    ; 2-byte Folded Spill
.Ltmp124:
	mov	58(r7), r10
.Ltmp125:
	mov	56(r7), r9
.Ltmp126:
.LBB0_5:
	.loc	3 417 54 is_stmt 1              ; ./scalar_impl.h:417:54
	clrc
	mov.b	r15, r13
	rrc.b	r13
	rra.b	r13
	rra.b	r13
	and.b	#7, r13
	clr.b	r5
	sub.b	r13, r5
	mov.b	r9, 214(r1)
	mov.b	r10, 216(r1)
	mov	r9, 100(r1)                     ; 2-byte Folded Spill
.Ltmp127:
	swpb	r9
	mov	r9, 98(r1)                      ; 2-byte Folded Spill
	mov.b	r9, 215(r1)
	mov	r10, 102(r1)                    ; 2-byte Folded Spill
.Ltmp128:
	swpb	r10
	mov	r10, 96(r1)                     ; 2-byte Folded Spill
	mov.b	r10, 217(r1)
	.loc	3 418 17                        ; ./scalar_impl.h:418:17
	mov	r12, r9
	add	r9, r9
	mov	r1, r7
.Ltmp129:
	.loc	3 0 17 is_stmt 0                ; ./scalar_impl.h:0:17
	add	#222, r7
	mov	r1, r13
	add	#206, r13
	.loc	3 417 54 is_stmt 1              ; ./scalar_impl.h:417:54
	add	#8, r13
	sxt	r5
	add	r13, r5
	clr.b	213(r1)
	clr.b	212(r1)
	clr.b	211(r1)
	clr.b	210(r1)
	clr.b	209(r1)
	clr.b	208(r1)
	clr.b	207(r1)
	clr.b	206(r1)
	mov.b	1(r5), r10
	swpb	r10
	mov.b	0(r5), r13
	bis	r10, r13
	mov.b	r15, r10
	and.b	#7, r10
	mov.b	r10, r6
	xor.b	#15, r6
	clrc
	mov	r13, r8
	rrc	r8
	cmp.b	#0, r6
	jeq	.LBB0_7
.Ltmp130:
.LBB0_6:                                ; =>This Inner Loop Header: Depth=1
	clrc
	rrc	r8
	sub.b	#1, r6
	jne	.LBB0_6
.Ltmp131:
.LBB0_7:
	.loc	3 0 0 is_stmt 0                 ; ./scalar_impl.h:0:0
	add	r9, r9
	.loc	3 417 54                        ; ./scalar_impl.h:417:54
	mov.b	2(r5), r4
	mov.b	3(r5), r6
	swpb	r6
	bis	r4, r6
	cmp.b	#0, r10
	jeq	.LBB0_10
.Ltmp132:
; %bb.8:
	.loc	3 0 54                          ; ./scalar_impl.h:0:54
	mov.b	r10, r5
.Ltmp133:
.LBB0_9:                                ; =>This Inner Loop Header: Depth=1
	.loc	3 417 54                        ; ./scalar_impl.h:417:54
	add	r6, r6
	sub.b	#1, r5
	jne	.LBB0_9
.Ltmp134:
.LBB0_10:
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	add	r9, r7
	.loc	3 417 54                        ; ./scalar_impl.h:417:54
	bis	r8, r6
	.loc	3 417 21                        ; ./scalar_impl.h:417:21
	bis	r14, r6
	.loc	3 417 54                        ; ./scalar_impl.h:417:54
	cmp.b	#0, r10
	jeq	.LBB0_12
.Ltmp135:
.LBB0_11:                               ; =>This Inner Loop Header: Depth=1
	add	r13, r13
	sub.b	#1, r10
	jne	.LBB0_11
.Ltmp136:
.LBB0_12:
	.loc	3 417 21                        ; ./scalar_impl.h:417:21
	bis	r11, r13
	.loc	3 418 29 is_stmt 1              ; ./scalar_impl.h:418:29
	mov	r13, 0(r7)
.Ltmp137:
	.loc	3 418 31 is_stmt 0              ; ./scalar_impl.h:418:31
	and	#16383, r6
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r6, 2(r7)
.Ltmp138:
	.loc	3 418 25                        ; ./scalar_impl.h:418:25
	inc	r12
.Ltmp139:
	.loc	3 420 22 is_stmt 1              ; ./scalar_impl.h:420:22
	mov	r15, r14
	add	#34, r14
.Ltmp140:
	.loc	3 414 9                         ; ./scalar_impl.h:414:9
	tst	r14
	jeq	.LBB0_27
.Ltmp141:
; %bb.13:
	.loc	3 0 9 is_stmt 0                 ; ./scalar_impl.h:0:9
	mov.b	#30, r13
.Ltmp142:
	.loc	3 419 19 is_stmt 1              ; ./scalar_impl.h:419:19
	sub.b	r15, r13
	mov	100(r1), r15                    ; 2-byte Folded Reload
	mov.b	r15, 190(r1)
	mov	102(r1), r15                    ; 2-byte Folded Reload
	mov.b	r15, 192(r1)
	mov	98(r1), r15                     ; 2-byte Folded Reload
	mov.b	r15, 191(r1)
	mov	104(r1), r11                    ; 2-byte Folded Reload
	mov.b	r11, 194(r1)
	mov	96(r1), r15                     ; 2-byte Folded Reload
	mov.b	r15, 193(r1)
	mov	106(r1), r15                    ; 2-byte Folded Reload
	mov.b	r15, 196(r1)
	swpb	r11
	mov.b	r11, 195(r1)
	swpb	r15
	mov.b	r15, 197(r1)
	clrc
	mov.b	r13, r15
	rrc.b	r15
	rra.b	r15
	rra.b	r15
	and.b	#7, r15
	mov	r1, r8
	add	#190, r8
	add	r15, r8
	mov	r1, r15
	add	#222, r15
	mov	r15, 104(r1)                    ; 2-byte Folded Spill
	clr.b	205(r1)
	clr.b	204(r1)
	clr.b	203(r1)
	clr.b	202(r1)
	clr.b	201(r1)
	clr.b	200(r1)
	clr.b	199(r1)
	clr.b	198(r1)
	mov.b	5(r8), r11
	swpb	r11
	mov.b	4(r8), r15
	bis	r11, r15
	and.b	#7, r13
	mov.b	#15, r11
	bic.b	r13, r11
	mov	r15, r10
	add	r10, r10
	cmp.b	#0, r11
	jeq	.LBB0_15
.Ltmp143:
.LBB0_14:                               ; =>This Inner Loop Header: Depth=1
	add	r10, r10
	sub.b	#1, r11
	jne	.LBB0_14
.Ltmp144:
.LBB0_15:
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	mov	r10, 106(r1)                    ; 2-byte Folded Spill
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	mov.b	3(r8), r4
	mov.b	7(r8), r10
	swpb	r10
	mov.b	6(r8), r11
	bis	r10, r11
	cmp.b	#0, r13
	jeq	.LBB0_18
.Ltmp145:
; %bb.16:
	.loc	3 0 19                          ; ./scalar_impl.h:0:19
	mov.b	r13, r10
.Ltmp146:
.LBB0_17:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	clrc
	rrc	r15
	sub.b	#1, r10
	jne	.LBB0_17
.Ltmp147:
.LBB0_18:
	swpb	r4
	mov.b	2(r8), r10
	mov.b	r13, r7
	xor.b	#15, r7
	mov	r11, r5
	add	r5, r5
	cmp.b	#0, r7
	jeq	.LBB0_21
.Ltmp148:
; %bb.19:
	.loc	3 0 19                          ; ./scalar_impl.h:0:19
	mov.b	r7, r6
.Ltmp149:
.LBB0_20:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	add	r5, r5
	sub.b	#1, r6
	jne	.LBB0_20
.Ltmp150:
.LBB0_21:
	bis	r10, r4
.Ltmp151:
	cmp.b	#0, r13
	mov	r4, r10
	jeq	.LBB0_24
.Ltmp152:
; %bb.22:
	.loc	3 0 19                          ; ./scalar_impl.h:0:19
	mov	r4, r10
	mov.b	r13, r6
.Ltmp153:
.LBB0_23:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	clrc
	rrc	r10
	sub.b	#1, r6
	jne	.LBB0_23
.Ltmp154:
.LBB0_24:
	add	r4, r4
	cmp.b	#0, r7
	jeq	.LBB0_28
.Ltmp155:
; %bb.25:
	.loc	3 0 19                          ; ./scalar_impl.h:0:19
	mov	108(r1), r6                     ; 2-byte Folded Reload
.Ltmp156:
.LBB0_26:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	add	r4, r4
	sub.b	#1, r7
	jne	.LBB0_26
	jmp	.LBB0_29
.Ltmp157:
.LBB0_27:
	.loc	3 0 19                          ; ./scalar_impl.h:0:19
	clr	r8
	clr	r10
	clr	r15
.Ltmp158:
	clr	r11
	clr	r14
.Ltmp159:
	mov	108(r1), r6                     ; 2-byte Folded Reload
	jmp	.LBB0_38
.Ltmp160:
.LBB0_28:
	mov	108(r1), r6                     ; 2-byte Folded Reload
.Ltmp161:
.LBB0_29:
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	mov.b	0(r8), r7
	mov.b	1(r8), r8
	swpb	r8
	bis	r7, r8
	cmp.b	#0, r13
	jeq	.LBB0_32
.Ltmp162:
; %bb.30:
	.loc	3 0 19                          ; ./scalar_impl.h:0:19
	mov.b	r13, r7
.Ltmp163:
.LBB0_31:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	clrc
	rrc	r8
	sub.b	#1, r7
	jne	.LBB0_31
.Ltmp164:
.LBB0_32:
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	mov	104(r1), r7                     ; 2-byte Folded Reload
	add	r7, r9
.Ltmp165:
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	cmp.b	#0, r13
	jeq	.LBB0_34
.Ltmp166:
.LBB0_33:                               ; =>This Inner Loop Header: Depth=1
	clrc
	rrc	r11
	sub.b	#1, r13
	jne	.LBB0_33
.Ltmp167:
.LBB0_34:
	.loc	3 0 0                           ; ./scalar_impl.h:0:0
	bis	r5, r15
.Ltmp168:
	mov	106(r1), r13                    ; 2-byte Folded Reload
	bis	r13, r10
.Ltmp169:
	bis	r4, r8
.Ltmp170:
	.loc	3 414 9 is_stmt 1               ; ./scalar_impl.h:414:9
	add	#4, r9
.Ltmp171:
.LBB0_35:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 416 17                        ; ./scalar_impl.h:416:17
	cmp	#30, r14
	jlo	.LBB0_38
.Ltmp172:
; %bb.36:                               ;   in Loop: Header=BB0_35 Depth=1
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r8, 0(r9)
	.loc	3 418 31 is_stmt 0              ; ./scalar_impl.h:418:31
	mov	r10, r13
	and	#16383, r13
	.loc	3 418 29                        ; ./scalar_impl.h:418:29
	mov	r13, 2(r9)
	.loc	3 419 19 is_stmt 1              ; ./scalar_impl.h:419:19
	swpb	r10
.Ltmp173:
	mov	r15, r13
	add	r13, r13
	add	r13, r13
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	bis	r13, r10
.Ltmp174:
	swpb	r15
.Ltmp175:
	mov	r11, r13
	add	r13, r13
	add	r13, r13
	mov.b	r15, r15
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	bis	r13, r15
.Ltmp176:
	.loc	3 414 21                        ; ./scalar_impl.h:414:21
	add	#4, r9
.Ltmp177:
	.loc	3 418 25                        ; ./scalar_impl.h:418:25
	inc	r12
.Ltmp178:
	.loc	3 419 19                        ; ./scalar_impl.h:419:19
	swpb	r11
.Ltmp179:
	mov.b	r11, r11
	clrc
	rrc	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
.Ltmp180:
	.loc	3 420 22                        ; ./scalar_impl.h:420:22
	add	#-30, r14
.Ltmp181:
	.loc	3 414 9                         ; ./scalar_impl.h:414:9
	tst	r14
	mov	r10, r8
.Ltmp182:
	.loc	3 0 9 is_stmt 0                 ; ./scalar_impl.h:0:9
	mov	r15, r10
.Ltmp183:
	mov	r11, r15
.Ltmp184:
	clr	r11
	.loc	3 414 9                         ; ./scalar_impl.h:414:9
	jne	.LBB0_35
.Ltmp185:
; %bb.37:
	.loc	3 0 9                           ; ./scalar_impl.h:0:9
	clr	r8
	clr	r10
	clr	r15
	clr	r14
.Ltmp186:
.LBB0_38:
	.loc	3 431 5 is_stmt 1               ; ./scalar_impl.h:431:5
	cmp	#18, r12
	jge	.LBB0_59
.Ltmp187:
; %bb.39:
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	clrc
	mov.b	r14, r13
	rrc.b	r13
	rra.b	r13
	rra.b	r13
	and.b	#7, r13
	clr.b	r5
	sub.b	r13, r5
	.loc	3 430 12 is_stmt 0              ; ./scalar_impl.h:430:12
	mov	70(r6), r13
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r13, 188(r1)
	.loc	3 430 12                        ; ./scalar_impl.h:430:12
	mov	68(r6), r9
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r9, 186(r1)
	.loc	3 430 12                        ; ./scalar_impl.h:430:12
	mov	66(r6), r7
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r7, 184(r1)
	.loc	3 430 12                        ; ./scalar_impl.h:430:12
	mov	64(r6), r6
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	r6, 182(r1)
	swpb	r13
	mov.b	r13, 189(r1)
	swpb	r9
	mov.b	r9, 187(r1)
	swpb	r7
	mov.b	r7, 185(r1)
	swpb	r6
	mov.b	r6, 183(r1)
	mov	r1, r13
	add	#174, r13
	add	#8, r13
	sxt	r5
	add	r13, r5
	clr.b	181(r1)
	clr.b	180(r1)
	clr.b	179(r1)
	clr.b	178(r1)
	clr.b	177(r1)
	clr.b	176(r1)
	clr.b	175(r1)
	clr.b	174(r1)
	mov.b	3(r5), r9
	swpb	r9
	mov.b	2(r5), r13
	bis	r9, r13
	and.b	#7, r14
.Ltmp188:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	#15, r9
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	bic.b	r14, r9
	clrc
	mov	r13, r7
	rrc	r7
	cmp.b	#0, r9
	jeq	.LBB0_41
.Ltmp189:
.LBB0_40:                               ; =>This Inner Loop Header: Depth=1
	clrc
	rrc	r7
	sub.b	#1, r9
	jne	.LBB0_40
.Ltmp190:
.LBB0_41:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	r7, 104(r1)                     ; 2-byte Folded Spill
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	mov.b	1(r5), r9
	swpb	r9
	mov.b	0(r5), r6
	bis	r9, r6
	mov.b	4(r5), r7
	mov.b	5(r5), r9
	swpb	r9
	bis	r7, r9
	mov.b	r14, r7
	xor.b	#15, r7
	clrc
	mov	r9, r4
	rrc	r4
	mov	r4, 108(r1)                     ; 2-byte Folded Spill
	cmp.b	#0, r7
	mov	r5, 106(r1)                     ; 2-byte Folded Spill
	jeq	.LBB0_44
.Ltmp191:
; %bb.42:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	r7, r4
.Ltmp192:
.LBB0_43:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	clrc
	mov	108(r1), r5                     ; 2-byte Folded Reload
	rrc	r5
	mov	r5, 108(r1)                     ; 2-byte Folded Spill
	sub.b	#1, r4
	jne	.LBB0_43
.Ltmp193:
.LBB0_44:
	clrc
	mov	r6, r4
	rrc	r4
	cmp.b	#0, r7
	mov	106(r1), r5                     ; 2-byte Folded Reload
	jeq	.LBB0_46
.Ltmp194:
.LBB0_45:                               ; =>This Inner Loop Header: Depth=1
	clrc
	rrc	r4
	sub.b	#1, r7
	jne	.LBB0_45
.Ltmp195:
.LBB0_46:
	mov.b	7(r5), r7
	cmp.b	#0, r14
	jeq	.LBB0_49
.Ltmp196:
; %bb.47:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	r14, r5
.Ltmp197:
.LBB0_48:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	add	r13, r13
	sub.b	#1, r5
	jne	.LBB0_48
.Ltmp198:
.LBB0_49:
	swpb	r7
	mov	106(r1), r5                     ; 2-byte Folded Reload
	mov.b	6(r5), r5
	mov	r5, 106(r1)                     ; 2-byte Folded Spill
	cmp.b	#0, r14
	jeq	.LBB0_52
.Ltmp199:
; %bb.50:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	r14, r5
.Ltmp200:
.LBB0_51:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	add	r9, r9
	sub.b	#1, r5
	jne	.LBB0_51
.Ltmp201:
.LBB0_52:
	mov	106(r1), r5                     ; 2-byte Folded Reload
	bis	r5, r7
	cmp.b	#0, r14
	jeq	.LBB0_55
.Ltmp202:
; %bb.53:
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov.b	r14, r5
.Ltmp203:
.LBB0_54:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 430 20                        ; ./scalar_impl.h:430:20
	add	r7, r7
	sub.b	#1, r5
	jne	.LBB0_54
.Ltmp204:
.LBB0_55:
	bis	r4, r13
	mov	104(r1), r5                     ; 2-byte Folded Reload
	bis	r5, r9
	mov	108(r1), r5                     ; 2-byte Folded Reload
	bis	r5, r7
.Ltmp205:
	cmp.b	#0, r14
	jeq	.LBB0_57
.Ltmp206:
.LBB0_56:                               ; =>This Inner Loop Header: Depth=1
	add	r6, r6
	sub.b	#1, r14
	jne	.LBB0_56
.Ltmp207:
.LBB0_57:
	.loc	3 430 9                         ; ./scalar_impl.h:430:9
	bis	r11, r7
.Ltmp208:
	bis	r15, r9
.Ltmp209:
	bis	r10, r13
.Ltmp210:
	bis	r8, r6
.Ltmp211:
	.loc	3 431 5 is_stmt 1               ; ./scalar_impl.h:431:5
	add	r12, r12
.Ltmp212:
	add	r12, r12
.Ltmp213:
.LBB0_58:                               ; =>This Inner Loop Header: Depth=1
	.loc	3 0 5 is_stmt 0                 ; ./scalar_impl.h:0:5
	mov	r1, r14
	add	#222, r14
.Ltmp214:
	.loc	3 432 21 is_stmt 1              ; ./scalar_impl.h:432:21
	add	r12, r14
	mov	r6, 0(r14)
	.loc	3 432 23 is_stmt 0              ; ./scalar_impl.h:432:23
	mov	r13, r15
	and	#16383, r15
	.loc	3 432 21                        ; ./scalar_impl.h:432:21
	mov	r15, 2(r14)
	.loc	3 433 13 is_stmt 1              ; ./scalar_impl.h:433:13
	swpb	r13
.Ltmp215:
	mov	r9, r14
	add	r14, r14
	add	r14, r14
	mov.b	r13, r13
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	bis	r14, r13
.Ltmp216:
	swpb	r9
.Ltmp217:
	mov	r7, r14
	add	r14, r14
	add	r14, r14
	mov.b	r9, r9
	clrc
	rrc	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	bis	r14, r9
.Ltmp218:
	swpb	r7
.Ltmp219:
	mov.b	r7, r7
	clrc
	rrc	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
.Ltmp220:
	.loc	3 431 16                        ; ./scalar_impl.h:431:16
	add	#4, r12
.Ltmp221:
	.loc	3 431 5 is_stmt 0               ; ./scalar_impl.h:431:5
	cmp	#72, r12
	mov	r13, r6
.Ltmp222:
	.loc	3 0 5                           ; ./scalar_impl.h:0:5
	mov	r9, r13
.Ltmp223:
	mov	r7, r9
.Ltmp224:
	clr	r7
.Ltmp225:
	.loc	3 431 5                         ; ./scalar_impl.h:431:5
	jne	.LBB0_58
.Ltmp226:
.LBB0_59:
	.loc	3 0 5                           ; ./scalar_impl.h:0:5
	mov	r1, r12
	add	#526, r12
	clr	r13
.Ltmp227:
	.file	4 "/home/marian/.hermes/cache/scratch" "w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h" md5 0x4bdc8c9df9399e03fba8949d3fee0c01
	.loc	4 398 28 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:398:28
	mov	r13, 88(r1)                     ; 2-byte Folded Spill
	mov	#72, r14
	call	#memset
.Ltmp228:
	.loc	4 0 28 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:28
	mov	r1, r12
	add	#454, r12
	.loc	4 399 28 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:399:28
	add	#4, r12
	clr	r13
	mov	#68, r14
	call	#memset
.Ltmp229:
	clr	456(r1)
	mov	#1, 454(r1)
.Ltmp230:
	.loc	4 0 28 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:28
	mov	r1, r12
	add	#382, r12
	.loc	4 400 41 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:400:41
	mov	#p521_const_modinfo_scalar, r13
.Ltmp231:
	mov	#72, r14
	call	#memcpy
.Ltmp232:
	.loc	4 0 41 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:41
	mov	r1, r12
	add	#310, r12
	mov	r1, r13
	add	#222, r13
	.loc	4 401 32 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:401:32
	mov	#72, r14
	call	#memcpy
.Ltmp233:
	.loc	4 0 32 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:32
	mov	#-1, r5
.Ltmp234:
	clr	r12
	mov	r12, 24(r1)                     ; 2-byte Folded Spill
	mov	#-1, r8
	jmp	.LBB0_61
.Ltmp235:
.LBB0_60:                               ;   in Loop: Header=BB0_61 Depth=1
	.loc	4 393 35 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:393:35
	mov	r7, 378(r1)
	mov	r4, 380(r1)
	.loc	4 392 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:392:35
	mov	r13, 450(r1)
	mov	r9, 452(r1)
.Ltmp236:
	.loc	4 0 35 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:35
	mov	6(r1), r12                      ; 2-byte Folded Reload
.Ltmp237:
	.loc	4 407 45 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:407:45
	inc	r12
.Ltmp238:
	.loc	4 407 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:407:5
	cmp	#43, r12
	mov	36(r1), r13                     ; 2-byte Folded Reload
.Ltmp239:
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r13, 24(r1)                     ; 2-byte Folded Spill
	mov	86(r1), r5                      ; 2-byte Folded Reload
.Ltmp240:
	mov	4(r1), r8                       ; 2-byte Folded Reload
.Ltmp241:
	.loc	4 407 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:407:5
	jne	.LBB0_61
	br	#.LBB0_99
.Ltmp242:
.LBB0_61:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_62 Depth 2
                                        ;     Child Loop BB0_73 Depth 2
                                        ;     Child Loop BB0_91 Depth 2
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r12, 6(r1)                      ; 2-byte Folded Spill
.Ltmp243:
	.loc	4 408 76 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:408:76
	mov	312(r1), r12
	mov	310(r1), r9
	.loc	4 408 58 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:408:58
	mov	384(r1), r15
	mov	382(r1), r11
	mov	#30, r10
	mov	#1, r4
	clr	r14
	clr	r13
	clr	r6
	mov	r9, 10(r1)                      ; 2-byte Folded Spill
	mov	r12, 12(r1)                     ; 2-byte Folded Spill
	mov	r12, 90(r1)                     ; 2-byte Folded Spill
	mov	r11, 8(r1)                      ; 2-byte Folded Spill
	mov	r11, 94(r1)                     ; 2-byte Folded Spill
	mov	r15, 2(r1)                      ; 2-byte Folded Spill
	mov	r15, 92(r1)                     ; 2-byte Folded Spill
	clr	r12
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
	mov	#1, r12
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	clr	r11
.Ltmp244:
.LBB0_62:                               ;   Parent Loop BB0_61 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	.loc	4 134 19 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:134:19
	mov	r14, 96(r1)                     ; 2-byte Folded Spill
	mov	r5, 86(r1)                      ; 2-byte Folded Spill
.Ltmp245:
	mov	r11, 80(r1)                     ; 2-byte Folded Spill
.Ltmp246:
	mov	r8, 82(r1)                      ; 2-byte Folded Spill
	mov	r9, 104(r1)                     ; 2-byte Folded Spill
	mov	r10, 84(r1)                     ; 2-byte Folded Spill
.Ltmp247:
	mov	r4, 108(r1)                     ; 2-byte Folded Spill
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
	mov	r12, 608(r1)
	mov	r12, 606(r1)
	.loc	4 136 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:136:16
	mov	r9, r12
	and	#1, r12
.Ltmp248:
	.loc	4 135 17                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:135:17
	mov	606(r1), r10
.Ltmp249:
	mov	608(r1), r11
.Ltmp250:
	.loc	4 136 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:136:12
	mov	r12, 294(r1)
	.loc	4 140 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:16
	mov	r11, r7
	xor	r14, r7
	.loc	4 140 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:25
	sub	r11, r7
.Ltmp251:
	.loc	4 140 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:16
	mov	r10, r8
	xor	r4, r8
.Ltmp252:
	.loc	4 140 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:25
	cmp	r10, r8
	mov	#1, r12
	bic	r2, r12
	sub	r12, r7
.Ltmp253:
	.loc	4 139 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:16
	mov	r11, r5
	mov	92(r1), r12                     ; 2-byte Folded Reload
.Ltmp254:
	mov	r12, 92(r1)                     ; 2-byte Folded Spill
.Ltmp255:
	xor	r12, r5
	.loc	4 139 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:25
	sub	r11, r5
.Ltmp256:
	.loc	4 139 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:16
	mov	r10, r9
	mov	94(r1), r12                     ; 2-byte Folded Reload
.Ltmp257:
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
.Ltmp258:
	xor	r12, r9
	.loc	4 139 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:25
	cmp	r10, r9
	mov	#1, r12
	bic	r2, r12
	sub	r12, r5
.Ltmp259:
	.loc	4 136 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:136:12
	clr	296(r1)
.Ltmp260:
	.loc	4 137 18                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:137:18
	mov	294(r1), r12
	.loc	4 137 17 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:137:17
	tst	r12
.Ltmp261:
	mov	r2, r14
	clr	r15
	sub	r12, r15
.Ltmp262:
	rra	r14
	mov	#1, r12
	bic	r14, r12
	add	296(r1), r12
	clr	r14
	sub	r12, r14
.Ltmp263:
	.loc	4 139 25 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:139:25
	sub	r10, r9
.Ltmp264:
	.loc	4 140 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:140:25
	sub	r10, r8
.Ltmp265:
	.loc	4 144 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:16
	and	r15, r8
.Ltmp266:
	.loc	4 143 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:16
	and	r15, r9
.Ltmp267:
	.loc	4 141 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:16
	mov	r10, r4
.Ltmp268:
	mov	r13, 106(r1)                    ; 2-byte Folded Spill
.Ltmp269:
	xor	r13, r4
	.loc	4 141 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:25
	cmp	r10, r4
	mov	r2, 78(r1)                      ; 2-byte Folded Spill
	sub	r10, r4
.Ltmp270:
	.loc	4 145 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:16
	and	r15, r4
.Ltmp271:
	.loc	4 147 15                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:147:15
	and	r10, r15
.Ltmp272:
	.loc	4 0 15 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:15
	mov	r15, r10
.Ltmp273:
	.loc	4 143 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:11
	mov	104(r1), r13                    ; 2-byte Folded Reload
.Ltmp274:
	add	r9, r13
.Ltmp275:
	mov	r13, 104(r1)                    ; 2-byte Folded Spill
.Ltmp276:
	mov	104(r1), r13                    ; 2-byte Folded Reload
.Ltmp277:
	cmp	r9, r13
.Ltmp278:
	mov	r2, r9
	mov	102(r1), r13                    ; 2-byte Folded Reload
.Ltmp279:
	.loc	4 144 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:11
	add	r8, r13
.Ltmp280:
	cmp	r8, r13
	mov	r2, r8
.Ltmp281:
	.loc	4 143 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:16
	mov	r14, 74(r1)                     ; 2-byte Folded Spill
	and	r14, r5
.Ltmp282:
	.loc	4 143 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:11
	mov	90(r1), r12                     ; 2-byte Folded Reload
.Ltmp283:
	add	r12, r5
	.loc	4 144 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:16
	and	r14, r7
.Ltmp284:
	.loc	4 144 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:11
	mov	98(r1), r12                     ; 2-byte Folded Reload
.Ltmp285:
	add	r12, r7
	mov	100(r1), r15                    ; 2-byte Folded Reload
.Ltmp286:
	.loc	4 145 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	add	r4, r15
.Ltmp287:
	.loc	4 153 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:16
	mov	r15, r12
	and	r10, r12
	mov	106(r1), r14                    ; 2-byte Folded Reload
.Ltmp288:
	.loc	4 153 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:11
	add	r12, r14
.Ltmp289:
	mov	r14, 106(r1)                    ; 2-byte Folded Spill
.Ltmp290:
	cmp	r12, r14
	mov	r2, 76(r1)                      ; 2-byte Folded Spill
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
.Ltmp291:
	.loc	4 152 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:16
	mov	r13, r12
	and	r10, r12
	.loc	4 152 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	mov	108(r1), r13                    ; 2-byte Folded Reload
.Ltmp292:
	add	r12, r13
.Ltmp293:
	mov	r13, 108(r1)                    ; 2-byte Folded Spill
.Ltmp294:
	mov	108(r1), r13                    ; 2-byte Folded Reload
.Ltmp295:
	cmp	r12, r13
.Ltmp296:
	mov	r2, r12
	.loc	4 151 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:16
	mov	104(r1), r14                    ; 2-byte Folded Reload
	and	r10, r14
	mov	94(r1), r13                     ; 2-byte Folded Reload
.Ltmp297:
	.loc	4 151 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	add	r14, r13
.Ltmp298:
	.loc	4 0 11                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r13, 94(r1)                     ; 2-byte Folded Spill
.Ltmp299:
	.loc	4 151 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	cmp	r14, r13
	mov	r2, r14
	.loc	4 144 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:144:11
	mov	#1, r13
	bic	r8, r13
	add	r7, r13
.Ltmp300:
	.loc	4 143 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:143:11
	mov	#1, r8
	bic	r9, r8
	add	r5, r8
.Ltmp301:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r8, 90(r1)                      ; 2-byte Folded Spill
	mov	r15, 100(r1)                    ; 2-byte Folded Spill
.Ltmp302:
	.loc	4 145 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	cmp	r4, r15
.Ltmp303:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r13, r7
.Ltmp304:
	.loc	4 145 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	mov	r2, r5
	.loc	4 149 22 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:22
	mov	86(r1), r13                     ; 2-byte Folded Reload
.Ltmp305:
	xor	r13, r10
.Ltmp306:
	.loc	4 0 22 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:22
	mov	r10, 86(r1)                     ; 2-byte Folded Spill
.Ltmp307:
	.loc	4 141 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:16
	mov	r11, r15
.Ltmp308:
	xor	r6, r15
	.loc	4 141 25 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:25
	sub	r11, r15
	mov	74(r1), r4                      ; 2-byte Folded Reload
.Ltmp309:
	.loc	4 147 15 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:147:15
	and	r4, r11
.Ltmp310:
	.loc	4 151 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:16
	and	r11, r8
	.loc	4 151 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	mov	92(r1), r13                     ; 2-byte Folded Reload
.Ltmp311:
	add	r13, r8
	mov	r7, 98(r1)                      ; 2-byte Folded Spill
.Ltmp312:
	.loc	4 152 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:16
	and	r11, r7
	.loc	4 152 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	mov	96(r1), r13                     ; 2-byte Folded Reload
.Ltmp313:
	add	r13, r7
	.loc	4 151 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	mov	#1, r13
.Ltmp314:
	bic	r14, r13
	.loc	4 152 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	mov	#1, r9
	bic	r12, r9
	.loc	4 153 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:11
	mov	#1, r12
	mov	76(r1), r14                     ; 2-byte Folded Reload
	bic	r14, r12
	.loc	4 145 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	mov	#1, r14
	bic	r5, r14
	.loc	4 141 25                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:141:25
	mov	#1, r10
	mov	78(r1), r5                      ; 2-byte Folded Reload
	bic	r5, r10
	sub	r10, r15
.Ltmp315:
	.loc	4 145 16                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:16
	and	r4, r15
.Ltmp316:
	.loc	4 145 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:145:11
	mov	80(r1), r10                     ; 2-byte Folded Reload
.Ltmp317:
	add	r10, r15
	add	r14, r15
.Ltmp318:
	.loc	4 153 16 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:16
	mov	r15, r10
	and	r11, r10
	.loc	4 153 11 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:153:11
	add	r6, r10
	add	r12, r10
.Ltmp319:
	.loc	4 149 22 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:22
	mov	82(r1), r12                     ; 2-byte Folded Reload
.Ltmp320:
	xor	r12, r11
.Ltmp321:
	.loc	4 152 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:152:11
	add	r7, r9
.Ltmp322:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r15, r7
.Ltmp323:
	mov	r11, r15
	.loc	4 151 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:151:11
	add	r8, r13
.Ltmp324:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r13, 92(r1)                     ; 2-byte Folded Spill
.Ltmp325:
	mov	86(r1), r8                      ; 2-byte Folded Reload
	.loc	4 149 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:31
	tst	r8
	mov	r2, r12
.Ltmp326:
	rra	r12
	and	#1, r12
	sub	r12, r15
.Ltmp327:
	.loc	4 0 31 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	106(r1), r13                    ; 2-byte Folded Reload
.Ltmp328:
	.loc	4 157 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:157:11
	mov	r13, r6
	swpb	r6
	mov.b	r6, r6
	add	r10, r10
.Ltmp329:
	clrc
	rrc	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	bis	r10, r6
.Ltmp330:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	84(r1), r10                     ; 2-byte Folded Reload
.Ltmp331:
	mov	108(r1), r4                     ; 2-byte Folded Reload
.Ltmp332:
	.loc	4 156 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:156:11
	mov	r4, r14
	swpb	r14
	mov.b	r14, r14
	add	r9, r9
.Ltmp333:
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	bis	r9, r14
.Ltmp334:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	104(r1), r9                     ; 2-byte Folded Reload
.Ltmp335:
	mov	90(r1), r5                      ; 2-byte Folded Reload
.Ltmp336:
	.loc	4 155 11 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:155:11
	mov	r5, r12
	mov.b	r12, r12
	swpb	r12
	clrc
	rrc	r9
.Ltmp337:
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	bis	r12, r9
.Ltmp338:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r8, r12
	.loc	4 149 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:149:31
	add	#-1, r12
.Ltmp339:
	.loc	4 157 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:157:11
	add	r13, r13
.Ltmp340:
	.loc	4 156 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:156:11
	add	r4, r4
.Ltmp341:
	.loc	4 155 11                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:155:11
	clrc
	rrc	r5
.Ltmp342:
	.loc	4 0 11 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:11
	mov	r5, 90(r1)                      ; 2-byte Folded Spill
.Ltmp343:
	.loc	4 129 19 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:129:19
	add	#-1, r10
.Ltmp344:
	.loc	4 129 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:129:5
	tst	r10
	mov	r12, r5
	mov	r15, r8
	mov	r7, r11
	jne	.LBB0_62
.Ltmp345:
; %bb.63:                               ;   in Loop: Header=BB0_61 Depth=1
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r12, 86(r1)                     ; 2-byte Folded Spill
	mov	r14, 96(r1)                     ; 2-byte Folded Spill
.Ltmp346:
	mov	r15, 4(r1)                      ; 2-byte Folded Spill
	mov	r6, 92(r1)                      ; 2-byte Folded Spill
.Ltmp347:
	mov	r13, 106(r1)                    ; 2-byte Folded Spill
.Ltmp348:
	.loc	4 306 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:306:10
	mov	528(r1), r9
	mov	r9, r6
	swpb	r6
	sxt	r6
	rra	r6
	mov	98(r1), r13                     ; 2-byte Folded Reload
.Ltmp349:
	.loc	4 309 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:10
	mov	r13, r14
	swpb	r14
	sxt	r14
	rra	r14
	.loc	4 306 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:306:10
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	.loc	4 309 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:10
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	.loc	4 306 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:306:10
	mov	526(r1), r8
	mov	r8, 80(r1)                      ; 2-byte Folded Spill
	mov	r9, 108(r1)                     ; 2-byte Folded Spill
	.loc	4 309 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:21
	mov	r6, r10
	mov	r6, r11
	mov	102(r1), r12                    ; 2-byte Folded Reload
.Ltmp350:
	.loc	4 0 21 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:21
	mov	r14, 84(r1)                     ; 2-byte Folded Spill
	.loc	4 309 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:21
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp351:
	mov	r12, r5
	mov	r13, 94(r1)                     ; 2-byte Folded Spill
	mov	r14, 70(r1)                     ; 2-byte Folded Spill
	mov	r15, 76(r1)                     ; 2-byte Folded Spill
.Ltmp352:
	.loc	4 307 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:307:10
	mov	456(r1), r9
	mov	r9, r10
	swpb	r10
	sxt	r10
	rra	r10
	.loc	4 309 28                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:28
	mov	r7, r14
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
	mov	454(r1), r8
	mov	r8, 58(r1)                      ; 2-byte Folded Spill
	mov	r9, 62(r1)                      ; 2-byte Folded Spill
	mov	r10, 78(r1)                     ; 2-byte Folded Spill
	.loc	4 309 39                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:39
	mov	r10, r11
	mov	100(r1), r12                    ; 2-byte Folded Reload
.Ltmp353:
	mov	r7, r13
	mov	r14, 82(r1)                     ; 2-byte Folded Spill
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp354:
	.loc	4 0 39 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:39
	mov	r7, r10
.Ltmp355:
	.loc	4 309 39                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:39
	mov	r13, r7
	mov	r14, 68(r1)                     ; 2-byte Folded Spill
	mov	r15, 74(r1)                     ; 2-byte Folded Spill
	.loc	4 309 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	add	r12, r5
.Ltmp356:
	cmp	r12, r5
	mov	#1, r12
	bic	r2, r12
	mov	94(r1), r13                     ; 2-byte Folded Reload
	add	r7, r13
	mov	r12, 104(r1)                    ; 2-byte Folded Spill
	add	r12, r13
.Ltmp357:
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r5, 72(r1)                      ; 2-byte Folded Spill
.Ltmp358:
	.loc	4 312 45 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:312:45
	mov	r5, r12
	mov	r13, r5
.Ltmp359:
	mov	#27193, r14
	mov	#1622, r15
	call	#__mspabi_mpyl
.Ltmp360:
	.loc	4 0 45 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:45
	mov	24(r1), r9                      ; 2-byte Folded Reload
	.loc	4 301 40 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:301:40
	swpb	r9
	sxt	r9
	rra	r9
	mov	88(r1), r11                     ; 2-byte Folded Reload
	.loc	4 302 40                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:302:40
	swpb	r11
	sxt	r11
	rra	r11
	.loc	4 301 40                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:301:40
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
.Ltmp361:
	.loc	4 0 40 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:40
	mov	98(r1), r14                     ; 2-byte Folded Reload
.Ltmp362:
	.loc	4 304 13 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:13
	and	r9, r14
.Ltmp363:
	.loc	4 302 40                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:302:40
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
.Ltmp364:
	.loc	4 0 40 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:40
	mov	r10, 90(r1)                     ; 2-byte Folded Spill
.Ltmp365:
	.loc	4 304 24 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:24
	mov	r10, r15
	and	r11, r15
	.loc	4 304 19 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:19
	add	r14, r15
	mov	102(r1), r8                     ; 2-byte Folded Reload
.Ltmp366:
	.loc	4 0 19                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:19
	mov	r9, 24(r1)                      ; 2-byte Folded Spill
.Ltmp367:
	.loc	4 304 13                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:13
	and	r9, r8
.Ltmp368:
	.loc	4 0 13                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:13
	mov	100(r1), r14                    ; 2-byte Folded Reload
.Ltmp369:
	mov	r11, 88(r1)                     ; 2-byte Folded Spill
.Ltmp370:
	.loc	4 304 24                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:24
	and	r11, r14
.Ltmp371:
	.loc	4 304 19                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:304:19
	add	r14, r8
.Ltmp372:
	cmp	r14, r8
	mov	#1, r9
	bic	r2, r9
	add	r15, r9
.Ltmp373:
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
.Ltmp374:
	cmp	r14, r8
	mov	#1, r12
	bic	r2, r12
	sub	r12, r9
.Ltmp375:
	sub	r14, r8
.Ltmp376:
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
.Ltmp377:
	.loc	4 0 44 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:44
	mov	r9, 20(r1)                      ; 2-byte Folded Spill
.Ltmp378:
	mov	r10, 18(r1)                     ; 2-byte Folded Spill
	.loc	4 315 42                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:42
	mov	r10, r11
	mov	#25609, r12
	mov	#4408, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
.Ltmp379:
	mov	r12, 54(r1)                     ; 2-byte Folded Spill
	mov	r13, 60(r1)                     ; 2-byte Folded Spill
	mov	r14, 64(r1)                     ; 2-byte Folded Spill
	mov	r15, 66(r1)                     ; 2-byte Folded Spill
	.loc	4 309 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	cmp	r7, r5
	mov	r2, r12
	mov	r5, 94(r1)                      ; 2-byte Folded Spill
.Ltmp380:
	cmp	r7, r5
	jeq	.LBB0_65
.Ltmp381:
; %bb.64:                               ;   in Loop: Header=BB0_61 Depth=1
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r13
	bic	r12, r13
	mov	r13, 104(r1)                    ; 2-byte Folded Spill
.Ltmp382:
.LBB0_65:                               ;   in Loop: Header=BB0_61 Depth=1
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
	mov	80(r1), r8                      ; 2-byte Folded Reload
	mov	108(r1), r9                     ; 2-byte Folded Reload
	mov	r6, r10
	mov	r6, r11
	mov	r4, 108(r1)                     ; 2-byte Folded Spill
.Ltmp383:
	mov	r4, r12
	mov	r14, 80(r1)                     ; 2-byte Folded Spill
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp384:
	mov	r12, r4
.Ltmp385:
	mov	r13, r5
	mov	r14, r7
	mov	r15, 56(r1)                     ; 2-byte Folded Spill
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
	mov	58(r1), r8                      ; 2-byte Folded Reload
	mov	62(r1), r9                      ; 2-byte Folded Reload
	mov	78(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	106(r1), r12                    ; 2-byte Folded Reload
	mov	r14, 78(r1)                     ; 2-byte Folded Spill
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp386:
	mov	r14, r10
	mov	r15, 62(r1)                     ; 2-byte Folded Spill
	.loc	4 308 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	add	r12, r4
.Ltmp387:
	cmp	r12, r4
	mov	#1, r6
	bic	r2, r6
	add	r13, r5
	add	r6, r5
.Ltmp388:
	cmp	r13, r5
	mov	r2, r12
	cmp	r13, r5
	jeq	.LBB0_67
.Ltmp389:
; %bb.66:                               ;   in Loop: Header=BB0_61 Depth=1
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r6
	bic	r12, r6
.Ltmp390:
.LBB0_67:                               ;   in Loop: Header=BB0_61 Depth=1
	.loc	4 311 45 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:311:45
	mov	r4, r12
	mov	r5, r13
	mov	#27193, r14
	mov	#1622, r15
	call	#__mspabi_mpyl
.Ltmp391:
	.loc	4 303 13                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:13
	mov	96(r1), r14                     ; 2-byte Folded Reload
	mov	24(r1), r8                      ; 2-byte Folded Reload
	and	r8, r14
	.loc	4 303 24 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:24
	mov	92(r1), r15                     ; 2-byte Folded Reload
	mov	88(r1), r11                     ; 2-byte Folded Reload
	and	r11, r15
	.loc	4 303 19                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:19
	add	r14, r15
	.loc	4 303 13                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:13
	mov	108(r1), r14                    ; 2-byte Folded Reload
	and	r14, r8
	.loc	4 303 24                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:24
	mov	106(r1), r14                    ; 2-byte Folded Reload
	and	r14, r11
	.loc	4 303 19                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:303:19
	add	r11, r8
.Ltmp392:
	cmp	r11, r8
	mov	#1, r9
	bic	r2, r9
	add	r15, r9
.Ltmp393:
	.loc	4 308 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	add	r10, r7
	cmp	r10, r7
	mov	r2, 58(r1)                      ; 2-byte Folded Spill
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
.Ltmp394:
	cmp	r14, r8
	mov	#1, r12
	bic	r2, r12
	sub	r12, r9
.Ltmp395:
	.loc	4 308 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	add	r7, r6
.Ltmp396:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r6, 88(r1)                      ; 2-byte Folded Spill
.Ltmp397:
	.loc	4 308 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:308:26
	cmp	r7, r6
	mov	r2, r6
	mov	70(r1), r13                     ; 2-byte Folded Reload
	mov	68(r1), r15                     ; 2-byte Folded Reload
	.loc	4 309 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	add	r15, r13
	mov	104(r1), r12                    ; 2-byte Folded Reload
	add	r13, r12
.Ltmp398:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r12, 104(r1)                    ; 2-byte Folded Spill
.Ltmp399:
	.loc	4 309 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:309:26
	cmp	r13, r12
	mov	r2, 70(r1)                      ; 2-byte Folded Spill
	cmp	r15, r13
	mov	r2, 68(r1)                      ; 2-byte Folded Spill
	.loc	4 311 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:311:8
	sub	r14, r8
.Ltmp400:
	.loc	4 0 8 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	72(r1), r12                     ; 2-byte Folded Reload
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
.Ltmp401:
	.loc	4 0 44 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:44
	mov	r9, 16(r1)                      ; 2-byte Folded Spill
.Ltmp402:
	mov	r10, 14(r1)                     ; 2-byte Folded Spill
	.loc	4 314 42                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:42
	mov	r10, r11
	mov	#25609, r12
	mov	#4408, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
.Ltmp403:
	.loc	4 314 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:8
	add	r12, r4
.Ltmp404:
	cmp	r12, r4
	mov	#1, r11
	bic	r2, r11
	add	r13, r5
.Ltmp405:
	add	r11, r5
.Ltmp406:
	cmp	r13, r5
	mov	r2, r12
	cmp	r13, r5
	jeq	.LBB0_69
.Ltmp407:
; %bb.68:                               ;   in Loop: Header=BB0_61 Depth=1
	.loc	4 0 8                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	#1, r11
	bic	r12, r11
.Ltmp408:
.LBB0_69:                               ;   in Loop: Header=BB0_61 Depth=1
	.loc	4 315 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	mov	#1, r12
	bic	r7, r12
	mov	94(r1), r4                      ; 2-byte Folded Reload
.Ltmp409:
	.loc	4 0 8 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	60(r1), r10                     ; 2-byte Folded Reload
	.loc	4 315 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	add	r10, r4
	add	r12, r4
	cmp	r10, r4
	mov	r2, r13
	cmp	r10, r4
	jeq	.LBB0_71
.Ltmp410:
; %bb.70:                               ;   in Loop: Header=BB0_61 Depth=1
	.loc	4 0 8                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:8
	mov	#1, r12
	bic	r13, r12
.Ltmp411:
.LBB0_71:                               ;   in Loop: Header=BB0_61 Depth=1
	mov	56(r1), r13                     ; 2-byte Folded Reload
	mov	62(r1), r10                     ; 2-byte Folded Reload
	add	r13, r10
	mov	#1, r13
	mov	58(r1), r9                      ; 2-byte Folded Reload
	bic	r9, r13
	add	r10, r13
	mov	76(r1), r10                     ; 2-byte Folded Reload
	mov	74(r1), r9                      ; 2-byte Folded Reload
	add	r10, r9
	mov	#1, r10
	mov	68(r1), r8                      ; 2-byte Folded Reload
	bic	r8, r10
	add	r9, r10
	mov	#1, r9
	mov	70(r1), r8                      ; 2-byte Folded Reload
	bic	r8, r9
	add	r10, r9
.Ltmp412:
	mov	#1, r10
	bic	r6, r10
	add	r13, r10
.Ltmp413:
	mov	104(r1), r7                     ; 2-byte Folded Reload
	mov	64(r1), r13                     ; 2-byte Folded Reload
	.loc	4 315 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	add	r13, r7
	cmp	r13, r7
	mov	r2, r13
	mov	66(r1), r6                      ; 2-byte Folded Reload
	add	r9, r6
	mov	88(r1), r9                      ; 2-byte Folded Reload
.Ltmp414:
	.loc	4 314 8 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:8
	add	r14, r9
	add	r9, r11
.Ltmp415:
	cmp	r14, r9
	mov	r2, r14
	cmp	r9, r11
	mov	r2, r9
	.loc	4 315 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:315:8
	mov	#1, r8
	bic	r13, r8
	add	r6, r8
	.loc	4 314 8                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:314:8
	add	r10, r15
	mov	#1, r13
	bic	r14, r13
	add	r15, r13
	mov	#1, r10
.Ltmp416:
	bic	r9, r10
	add	r13, r10
.Ltmp417:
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
.Ltmp418:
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
.Ltmp419:
	mov	r14, 88(r1)                     ; 2-byte Folded Spill
.Ltmp420:
	add	r11, r11
	swpb	r5
	add	r11, r11
	mov.b	r5, r5
	clrc
	rrc	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	bis	r11, r5
.Ltmp421:
	add	r12, r12
	swpb	r4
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
.Ltmp422:
	mov	r4, 94(r1)                      ; 2-byte Folded Spill
.Ltmp423:
	swpb	r10
	sxt	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
.Ltmp424:
	mov	r10, r12
	rra	r12
.Ltmp425:
	swpb	r15
	sxt	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
.Ltmp426:
	mov	r15, 74(r1)                     ; 2-byte Folded Spill
.Ltmp427:
	mov	r15, r11
	rra	r11
.Ltmp428:
	clr	r6
	jmp	.LBB0_73
.Ltmp429:
.LBB0_72:                               ;   in Loop: Header=BB0_73 Depth=2
	mov	r14, 34(r1)                     ; 2-byte Folded Spill
	mov	64(r1), r10                     ; 2-byte Folded Reload
.Ltmp430:
	.loc	4 324 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:324:21
	mov	38(r1), r14                     ; 2-byte Folded Reload
	mov	r14, 0(r10)
	mov	76(r1), r5                      ; 2-byte Folded Reload
	.loc	4 324 35 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:324:35
	mov	r5, r11
	and	#16383, r11
	.loc	4 324 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:324:21
	mov	r11, 2(r10)
	mov	56(r1), r15                     ; 2-byte Folded Reload
	.loc	4 325 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:325:21
	mov	r12, 0(r15)
.Ltmp431:
	.loc	4 325 35 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:325:35
	mov	r13, r12
.Ltmp432:
	and	#16383, r12
	.loc	4 325 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:325:21
	mov	r12, 2(r15)
	mov	72(r1), r10                     ; 2-byte Folded Reload
	mov	60(r1), r12                     ; 2-byte Folded Reload
	.loc	4 322 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	add	r12, r10
	cmp	r12, r10
	mov	r2, r11
	mov	70(r1), r12                     ; 2-byte Folded Reload
	mov	62(r1), r4                      ; 2-byte Folded Reload
	add	r12, r4
	mov	74(r1), r7                      ; 2-byte Folded Reload
	mov	32(r1), r12                     ; 2-byte Folded Reload
	.loc	4 323 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	add	r12, r7
	cmp	r12, r7
	mov	r2, r15
	mov	68(r1), r9                      ; 2-byte Folded Reload
	mov	42(r1), r14                     ; 2-byte Folded Reload
	add	r9, r14
	mov	48(r1), r9                      ; 2-byte Folded Reload
	.loc	4 322 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	add	r10, r9
	cmp	r10, r9
	mov	r2, r10
	mov	58(r1), r12                     ; 2-byte Folded Reload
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
	mov	54(r1), r10                     ; 2-byte Folded Reload
	add	r10, r11
	mov	#1, r10
	bic	r9, r10
	add	r11, r10
	mov	52(r1), r9                      ; 2-byte Folded Reload
	add	r12, r9
	cmp	r12, r9
	mov	#1, r11
	bic	r2, r11
	add	r10, r11
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	mov	46(r1), r12                     ; 2-byte Folded Reload
	add	r12, r11
	mov	50(r1), r4                      ; 2-byte Folded Reload
	add	r9, r4
	cmp	r9, r4
	mov	r2, r10
	.loc	4 323 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	add	r7, r6
	cmp	r7, r6
	mov	r2, r9
	mov	r6, r12
	mov	44(r1), r6                      ; 2-byte Folded Reload
	.loc	4 323 49 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	add	r12, r6
	cmp	r12, r6
	mov	r2, r8
	.loc	4 323 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	mov	#1, r7
	bic	r15, r7
	add	r14, r7
	mov	#1, r12
	bic	r9, r12
	add	r7, r12
	.loc	4 323 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	mov	40(r1), r14                     ; 2-byte Folded Reload
	add	r14, r12
	.loc	4 322 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	mov	#1, r9
	bic	r10, r9
	add	r11, r9
	.loc	4 323 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	mov	#1, r11
	bic	r8, r11
	add	r12, r11
	mov	94(r1), r14                     ; 2-byte Folded Reload
	add	r6, r14
	cmp	r6, r14
	mov	#1, r12
	bic	r2, r12
	add	r11, r12
	mov	66(r1), r8                      ; 2-byte Folded Reload
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	add	r4, r8
.Ltmp433:
	cmp	r4, r8
	mov	#1, r10
	bic	r2, r10
	add	r9, r10
.Ltmp434:
	.loc	4 323 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:12
	mov	36(r1), r15                     ; 2-byte Folded Reload
	add	r15, r12
	mov	88(r1), r11                     ; 2-byte Folded Reload
	add	r14, r11
	cmp	r14, r11
	mov	#1, r15
	bic	r2, r15
	add	r12, r15
	mov	34(r1), r9                      ; 2-byte Folded Reload
	add	r11, r9
.Ltmp435:
	cmp	r11, r9
	mov	#1, r11
	bic	r2, r11
	add	r15, r11
.Ltmp436:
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
.Ltmp437:
	mov	r11, r12
	add	r12, r12
	add	r12, r12
	mov	r9, r14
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
.Ltmp438:
	mov	r14, 88(r1)                     ; 2-byte Folded Spill
.Ltmp439:
	add	r8, r8
.Ltmp440:
	swpb	r5
	add	r8, r8
	mov.b	r5, r5
	clrc
	rrc	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	bis	r8, r5
.Ltmp441:
	add	r9, r9
	swpb	r13
	add	r9, r9
	mov.b	r13, r13
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	bis	r9, r13
.Ltmp442:
	mov	r13, 94(r1)                     ; 2-byte Folded Spill
.Ltmp443:
	swpb	r10
.Ltmp444:
	sxt	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
.Ltmp445:
	mov	r10, r12
	rra	r12
.Ltmp446:
	swpb	r11
	sxt	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
.Ltmp447:
	mov	r11, 74(r1)                     ; 2-byte Folded Spill
.Ltmp448:
	rra	r11
.Ltmp449:
	mov	104(r1), r6                     ; 2-byte Folded Reload
.Ltmp450:
	.loc	4 319 19 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:319:19
	add	#4, r6
.Ltmp451:
	.loc	4 319 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:319:5
	cmp	#68, r6
	jeq	.LBB0_85
.Ltmp452:
.LBB0_73:                               ;   Parent Loop BB0_61 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r11, 68(r1)                     ; 2-byte Folded Spill
.Ltmp453:
	mov	r12, 70(r1)                     ; 2-byte Folded Spill
.Ltmp454:
	mov	r10, 72(r1)                     ; 2-byte Folded Spill
.Ltmp455:
	mov	r1, r12
	add	#526, r12
.Ltmp456:
	.loc	4 320 14 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:320:14
	add	r6, r12
	mov	6(r12), r9
	mov	r9, r4
	swpb	r4
	sxt	r4
	rra	r4
	rra	r4
.Ltmp457:
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	mov	r12, 64(r1)                     ; 2-byte Folded Spill
	mov	4(r12), r8
	mov	r8, 42(r1)                      ; 2-byte Folded Spill
	mov	r9, 44(r1)                      ; 2-byte Folded Spill
	.loc	4 322 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:26
	mov	r4, r10
	mov	r4, r11
	mov	108(r1), r12                    ; 2-byte Folded Reload
	mov	96(r1), r13                     ; 2-byte Folded Reload
	mov	80(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp458:
	mov	r12, 52(r1)                     ; 2-byte Folded Spill
	mov	r13, 66(r1)                     ; 2-byte Folded Spill
	mov	r14, 60(r1)                     ; 2-byte Folded Spill
	mov	r15, 62(r1)                     ; 2-byte Folded Spill
	mov	r1, r12
	add	#454, r12
.Ltmp459:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r6, 104(r1)                     ; 2-byte Folded Spill
.Ltmp460:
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
	mov	r12, 56(r1)                     ; 2-byte Folded Spill
	mov	4(r12), r8
	mov	r8, 34(r1)                      ; 2-byte Folded Spill
	mov	r9, 40(r1)                      ; 2-byte Folded Spill
	.loc	4 322 44                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:44
	mov	r6, r10
	mov	r6, r11
	mov	106(r1), r12                    ; 2-byte Folded Reload
	mov	92(r1), r13                     ; 2-byte Folded Reload
	mov	78(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp461:
	mov	r14, 58(r1)                     ; 2-byte Folded Spill
	mov	r15, 54(r1)                     ; 2-byte Folded Spill
	mov	52(r1), r14                     ; 2-byte Folded Reload
	.loc	4 322 31 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	add	r14, r5
.Ltmp462:
	.loc	4 322 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:49
	add	r5, r12
	mov	r12, 76(r1)                     ; 2-byte Folded Spill
	cmp	r5, r12
	mov	r2, r12
	.loc	4 322 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:31
	cmp	r14, r5
	mov	#1, r14
	bic	r2, r14
	mov	66(r1), r15                     ; 2-byte Folded Reload
	add	r15, r7
.Ltmp463:
	add	r14, r7
	cmp	r15, r7
	mov	r15, r11
	mov	r2, r15
	cmp	r11, r7
	jeq	.LBB0_75
.Ltmp464:
; %bb.74:                               ;   in Loop: Header=BB0_73 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r14
	bic	r15, r14
.Ltmp465:
.LBB0_75:                               ;   in Loop: Header=BB0_73 Depth=2
	mov	r14, 48(r1)                     ; 2-byte Folded Spill
	.loc	4 322 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:49
	mov	#1, r14
	bic	r12, r14
	add	r7, r13
	add	r14, r13
	cmp	r7, r13
	mov	r2, r12
	mov	r13, r5
	cmp	r7, r13
	jeq	.LBB0_77
.Ltmp466:
; %bb.76:                               ;   in Loop: Header=BB0_73 Depth=2
	.loc	4 0 49                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:49
	mov	#1, r14
	bic	r12, r14
.Ltmp467:
.LBB0_77:                               ;   in Loop: Header=BB0_73 Depth=2
	mov	r14, 52(r1)                     ; 2-byte Folded Spill
	mov	104(r1), r12                    ; 2-byte Folded Reload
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
	mov	r9, 36(r1)                      ; 2-byte Folded Spill
	.loc	4 322 82                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:82
	mov	r7, r10
	mov	r7, r11
	mov	24(r1), r12                     ; 2-byte Folded Reload
	mov	16(r1), r13                     ; 2-byte Folded Reload
	mov	14(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp468:
	mov	r14, 50(r1)                     ; 2-byte Folded Spill
	mov	r15, 46(r1)                     ; 2-byte Folded Spill
	mov	76(r1), r14                     ; 2-byte Folded Reload
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	add	r14, r12
.Ltmp469:
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	r12, 38(r1)                     ; 2-byte Folded Spill
.Ltmp470:
	.loc	4 322 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:322:12
	cmp	r14, r12
	mov	#1, r14
	bic	r2, r14
	add	r5, r13
	add	r14, r13
.Ltmp471:
	cmp	r5, r13
	mov	r2, r12
	mov	r13, 76(r1)                     ; 2-byte Folded Spill
.Ltmp472:
	cmp	r5, r13
	jeq	.LBB0_79
.Ltmp473:
; %bb.78:                               ;   in Loop: Header=BB0_73 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r14
	bic	r12, r14
.Ltmp474:
.LBB0_79:                               ;   in Loop: Header=BB0_73 Depth=2
	mov	r14, 66(r1)                     ; 2-byte Folded Spill
	.loc	4 323 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:26
	mov	42(r1), r8                      ; 2-byte Folded Reload
	mov	44(r1), r9                      ; 2-byte Folded Reload
	mov	r4, r10
	mov	r4, r11
	mov	102(r1), r12                    ; 2-byte Folded Reload
	mov	98(r1), r13                     ; 2-byte Folded Reload
	mov	84(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp475:
	mov	r12, 26(r1)                     ; 2-byte Folded Spill
	mov	r13, 28(r1)                     ; 2-byte Folded Spill
	mov	r14, 32(r1)                     ; 2-byte Folded Spill
	mov	r15, 42(r1)                     ; 2-byte Folded Spill
	.loc	4 323 44 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:44
	mov	34(r1), r8                      ; 2-byte Folded Reload
	mov	40(r1), r9                      ; 2-byte Folded Reload
	mov	r6, r10
	mov	r6, r11
	mov	100(r1), r12                    ; 2-byte Folded Reload
	mov	90(r1), r13                     ; 2-byte Folded Reload
	mov	82(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp476:
	mov	r12, r5
	mov	r13, r4
	mov	r14, 44(r1)                     ; 2-byte Folded Spill
	mov	r15, 40(r1)                     ; 2-byte Folded Spill
	mov	94(r1), r13                     ; 2-byte Folded Reload
	mov	26(r1), r14                     ; 2-byte Folded Reload
	.loc	4 323 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	add	r14, r13
	.loc	4 323 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	add	r13, r5
	cmp	r13, r5
	mov	r2, r12
	.loc	4 323 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:31
	cmp	r14, r13
	mov	#1, r6
	bic	r2, r6
	mov	88(r1), r14                     ; 2-byte Folded Reload
	mov	28(r1), r13                     ; 2-byte Folded Reload
	add	r13, r14
	add	r6, r14
	cmp	r13, r14
	mov	r13, r15
	mov	r2, r13
	cmp	r15, r14
	jeq	.LBB0_81
.Ltmp477:
; %bb.80:                               ;   in Loop: Header=BB0_73 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r6
	bic	r13, r6
.Ltmp478:
.LBB0_81:                               ;   in Loop: Header=BB0_73 Depth=2
	.loc	4 323 49                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:49
	mov	#1, r13
	bic	r12, r13
	add	r14, r4
	add	r13, r4
	cmp	r14, r4
	mov	r2, r12
	cmp	r14, r4
	jeq	.LBB0_83
.Ltmp479:
; %bb.82:                               ;   in Loop: Header=BB0_73 Depth=2
	.loc	4 0 49                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:49
	mov	#1, r13
	bic	r12, r13
.Ltmp480:
.LBB0_83:                               ;   in Loop: Header=BB0_73 Depth=2
	mov	r13, 94(r1)                     ; 2-byte Folded Spill
	.loc	4 323 82                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:82
	mov	30(r1), r8                      ; 2-byte Folded Reload
	mov	36(r1), r9                      ; 2-byte Folded Reload
	mov	r7, r10
	mov	r7, r11
	mov	22(r1), r12                     ; 2-byte Folded Reload
	mov	20(r1), r13                     ; 2-byte Folded Reload
	mov	18(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp481:
	mov	r14, 88(r1)                     ; 2-byte Folded Spill
	mov	r15, 36(r1)                     ; 2-byte Folded Spill
	.loc	4 323 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:323:12
	add	r5, r12
.Ltmp482:
	cmp	r5, r12
	mov	#1, r14
	bic	r2, r14
	add	r4, r13
	add	r14, r13
.Ltmp483:
	cmp	r4, r13
	mov	r2, r11
	cmp	r4, r13
	jne	.LBB0_84
	br	#.LBB0_72
.Ltmp484:
.LBB0_84:                               ;   in Loop: Header=BB0_73 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r14
	bic	r11, r14
	br	#.LBB0_72
.Ltmp485:
.LBB0_85:                               ;   in Loop: Header=BB0_61 Depth=1
	mov	r7, 36(r1)                      ; 2-byte Folded Spill
	mov	r5, 76(r1)                      ; 2-byte Folded Spill
	mov	2(r1), r7                       ; 2-byte Folded Reload
.Ltmp486:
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
	mov	102(r1), r8                     ; 2-byte Folded Reload
	mov	98(r1), r9                      ; 2-byte Folded Reload
	mov	84(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	8(r1), r12                      ; 2-byte Folded Reload
.Ltmp487:
	mov	r7, r13
	mov	r4, r14
	mov	r4, r15
	call	#__mspabi_mpyll
.Ltmp488:
	mov	r12, r5
	mov	r13, 104(r1)                    ; 2-byte Folded Spill
	mov	r14, 74(r1)                     ; 2-byte Folded Spill
	mov	r15, 72(r1)                     ; 2-byte Folded Spill
	mov	12(r1), r12                     ; 2-byte Folded Reload
.Ltmp489:
	.loc	4 377 41                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:41
	mov	r12, r6
	mov	r12, r13
.Ltmp490:
	swpb	r6
	sxt	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	.loc	4 378 39                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:39
	mov	100(r1), r8                     ; 2-byte Folded Reload
	mov	90(r1), r9                      ; 2-byte Folded Reload
	mov	82(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	10(r1), r12                     ; 2-byte Folded Reload
.Ltmp491:
	mov	r6, r14
	mov	r6, r15
	call	#__mspabi_mpyll
.Ltmp492:
	mov	r13, 64(r1)                     ; 2-byte Folded Spill
	mov	r14, 68(r1)                     ; 2-byte Folded Spill
	mov	r15, 70(r1)                     ; 2-byte Folded Spill
	.loc	4 378 26 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	add	r12, r5
	cmp	r12, r5
	mov	r2, 62(r1)                      ; 2-byte Folded Spill
	.loc	4 377 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:21
	mov	108(r1), r8                     ; 2-byte Folded Reload
	mov	96(r1), r9                      ; 2-byte Folded Reload
	mov	80(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	8(r1), r12                      ; 2-byte Folded Reload
	mov	r7, r13
	mov	r4, r14
	mov	r4, r15
	call	#__mspabi_mpyll
.Ltmp493:
	mov	r12, r5
	mov	r13, r7
.Ltmp494:
	mov	r14, r4
	mov	r15, 66(r1)                     ; 2-byte Folded Spill
	.loc	4 377 39 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:39
	mov	106(r1), r8                     ; 2-byte Folded Reload
	mov	92(r1), r9                      ; 2-byte Folded Reload
	mov	78(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	10(r1), r12                     ; 2-byte Folded Reload
	mov	12(r1), r13                     ; 2-byte Folded Reload
	mov	r6, r14
	mov	r6, r15
	call	#__mspabi_mpyll
.Ltmp495:
	.loc	4 377 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:26
	add	r12, r5
.Ltmp496:
	cmp	r12, r5
	mov	#1, r11
	bic	r2, r11
	add	r13, r7
	add	r11, r7
.Ltmp497:
	cmp	r13, r7
	mov	r2, r12
	mov	r7, r5
.Ltmp498:
	cmp	r13, r7
	jeq	.LBB0_87
.Ltmp499:
; %bb.86:                               ;   in Loop: Header=BB0_61 Depth=1
	.loc	4 0 26                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r11
	bic	r12, r11
.Ltmp500:
.LBB0_87:                               ;   in Loop: Header=BB0_61 Depth=1
	.loc	4 378 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	mov	#1, r12
	mov	62(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r12
	mov	104(r1), r10                    ; 2-byte Folded Reload
	mov	64(r1), r9                      ; 2-byte Folded Reload
	add	r9, r10
	add	r12, r10
	cmp	r9, r10
	mov	r2, r13
	mov	r10, r7
	cmp	r9, r10
	jeq	.LBB0_89
.Ltmp501:
; %bb.88:                               ;   in Loop: Header=BB0_61 Depth=1
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	#1, r12
	bic	r13, r12
.Ltmp502:
.LBB0_89:                               ;   in Loop: Header=BB0_61 Depth=1
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	mov	72(r1), r13                     ; 2-byte Folded Reload
	mov	70(r1), r8                      ; 2-byte Folded Reload
	add	r13, r8
	mov	74(r1), r6                      ; 2-byte Folded Reload
	mov	68(r1), r13                     ; 2-byte Folded Reload
	add	r13, r6
	cmp	r13, r6
	mov	r2, r13
	.loc	4 377 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:26
	add	r14, r4
	add	r4, r11
.Ltmp503:
	cmp	r14, r4
	mov	r2, r14
	cmp	r4, r11
	mov	r2, r10
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	mov	#1, r9
	bic	r13, r9
	add	r8, r9
	.loc	4 377 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:377:26
	mov	66(r1), r13                     ; 2-byte Folded Reload
	add	r13, r15
	mov	#1, r13
	bic	r14, r13
	add	r15, r13
	mov	#1, r14
	bic	r10, r14
	add	r13, r14
.Ltmp504:
	.loc	4 378 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:378:26
	add	r6, r12
	cmp	r6, r12
	mov	#1, r6
	bic	r2, r6
	add	r9, r6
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
.Ltmp505:
	mov	r6, r13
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
.Ltmp506:
	add	r11, r11
	mov	r5, r15
	swpb	r15
	add	r11, r11
	mov.b	r15, r15
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	bis	r11, r15
.Ltmp507:
	add	r12, r12
	mov	r7, r11
	swpb	r11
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
.Ltmp508:
	.loc	4 330 35 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:330:35
	mov	94(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 522(r1)
.Ltmp509:
	.loc	4 329 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:329:35
	mov	76(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 594(r1)
	clr	r5
	.loc	4 330 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:330:35
	mov	88(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 524(r1)
	.loc	4 329 35                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:329:35
	mov	36(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 596(r1)
.Ltmp510:
	.loc	4 0 0 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:0
	swpb	r14
.Ltmp511:
	sxt	r14
.Ltmp512:
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
.Ltmp513:
	mov	r14, 94(r1)                     ; 2-byte Folded Spill
.Ltmp514:
	rra	r14
.Ltmp515:
	swpb	r6
	sxt	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
.Ltmp516:
	mov	r6, r12
	rra	r12
.Ltmp517:
	jmp	.LBB0_91
.Ltmp518:
.LBB0_90:                               ;   in Loop: Header=BB0_91 Depth=2
	mov	66(r1), r15                     ; 2-byte Folded Reload
.Ltmp519:
	.loc	4 387 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:387:21
	mov	r12, 0(r15)
	.loc	4 387 35 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:387:35
	mov	r13, r12
.Ltmp520:
	and	#16383, r12
	.loc	4 387 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:387:21
	mov	r12, 2(r15)
	mov	58(r1), r14                     ; 2-byte Folded Reload
	.loc	4 388 21 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:388:21
	mov	50(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 0(r14)
.Ltmp521:
	.loc	4 388 35 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:388:35
	mov	r7, r12
	and	#16383, r12
	.loc	4 388 21                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:388:21
	mov	r12, 2(r14)
	mov	94(r1), r15                     ; 2-byte Folded Reload
	mov	40(r1), r12                     ; 2-byte Folded Reload
	.loc	4 385 31 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	add	r12, r15
	cmp	r12, r15
	mov	r2, r5
	mov	70(r1), r12                     ; 2-byte Folded Reload
	mov	52(r1), r8                      ; 2-byte Folded Reload
	add	r12, r8
	mov	60(r1), r12                     ; 2-byte Folded Reload
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	add	r12, r6
.Ltmp522:
	cmp	r12, r6
	mov	r2, r14
	mov	68(r1), r9                      ; 2-byte Folded Reload
	mov	64(r1), r12                     ; 2-byte Folded Reload
	add	r9, r12
	.loc	4 385 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	add	r15, r10
	cmp	r15, r10
	mov	r2, r4
	mov	54(r1), r15                     ; 2-byte Folded Reload
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	add	r6, r15
	cmp	r6, r15
	mov	r2, 94(r1)                      ; 2-byte Folded Spill
	mov	56(r1), r6                      ; 2-byte Folded Reload
	.loc	4 386 12 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r15, r6
	cmp	r15, r6
	mov	r2, 76(r1)                      ; 2-byte Folded Spill
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	mov	#1, r9
	bic	r14, r9
	add	r12, r9
	mov	104(r1), r15                    ; 2-byte Folded Reload
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r6, r15
.Ltmp523:
	cmp	r6, r15
	mov	r2, r6
	mov	48(r1), r14                     ; 2-byte Folded Reload
	.loc	4 385 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	add	r10, r14
	cmp	r10, r14
	mov	r2, r12
	.loc	4 385 31 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	mov	#1, r10
	bic	r5, r10
	add	r8, r10
	mov	#1, r5
	bic	r4, r5
	add	r10, r5
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	mov	46(r1), r10                     ; 2-byte Folded Reload
	add	r10, r5
	mov	#1, r10
	bic	r12, r10
	add	r5, r10
	add	r14, r11
.Ltmp524:
	cmp	r14, r11
	mov	#1, r5
	bic	r2, r5
	add	r10, r5
.Ltmp525:
	.loc	4 386 12 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	mov	#1, r12
	bic	r6, r12
	mov	#1, r14
	mov	76(r1), r10                     ; 2-byte Folded Reload
	bic	r10, r14
	.loc	4 386 31 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	mov	#1, r6
	mov	94(r1), r10                     ; 2-byte Folded Reload
	bic	r10, r6
	add	r9, r6
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	mov	62(r1), r10                     ; 2-byte Folded Reload
	add	r10, r6
	add	r14, r6
	add	r12, r6
.Ltmp526:
	.loc	4 0 0                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:0
	mov	r5, r12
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
.Ltmp527:
	mov	r6, r12
	add	r12, r12
	add	r12, r12
	mov	r15, r4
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
.Ltmp528:
	add	r11, r11
.Ltmp529:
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
.Ltmp530:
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
.Ltmp531:
	swpb	r5
.Ltmp532:
	sxt	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
.Ltmp533:
	mov	r5, 94(r1)                      ; 2-byte Folded Spill
.Ltmp534:
	mov	r5, r14
	rra	r14
.Ltmp535:
	swpb	r6
	sxt	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
.Ltmp536:
	mov	r6, r12
	rra	r12
.Ltmp537:
	mov	74(r1), r5                      ; 2-byte Folded Reload
.Ltmp538:
	.loc	4 382 19 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:382:19
	add	#4, r5
.Ltmp539:
	.loc	4 382 5 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:382:5
	cmp	#68, r5
	mov	r13, r15
	mov	r7, r11
	jne	.LBB0_91
	br	#.LBB0_60
.Ltmp540:
.LBB0_91:                               ;   Parent Loop BB0_61 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	.loc	4 0 5                           ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:5
	mov	r12, 68(r1)                     ; 2-byte Folded Spill
.Ltmp541:
	mov	r14, 70(r1)                     ; 2-byte Folded Spill
.Ltmp542:
	mov	r15, 72(r1)                     ; 2-byte Folded Spill
.Ltmp543:
	mov	r9, 76(r1)                      ; 2-byte Folded Spill
.Ltmp544:
	mov	r1, r12
	add	#382, r12
.Ltmp545:
	.loc	4 383 14 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:383:14
	add	r5, r12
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
	mov	r12, 66(r1)                     ; 2-byte Folded Spill
	mov	4(r12), r8
	mov	r8, 46(r1)                      ; 2-byte Folded Spill
	mov	r9, 48(r1)                      ; 2-byte Folded Spill
	mov	r11, r7
	mov	r10, 52(r1)                     ; 2-byte Folded Spill
	.loc	4 386 26                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:26
	mov	r10, r11
	mov	102(r1), r12                    ; 2-byte Folded Reload
	mov	98(r1), r13                     ; 2-byte Folded Reload
	mov	84(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp546:
	mov	r13, 54(r1)                     ; 2-byte Folded Spill
	mov	r14, 60(r1)                     ; 2-byte Folded Spill
	mov	r15, 64(r1)                     ; 2-byte Folded Spill
	mov	r1, r13
	add	#310, r13
.Ltmp547:
	.loc	4 0 26 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:26
	mov	r5, 74(r1)                      ; 2-byte Folded Spill
.Ltmp548:
	.loc	4 384 14 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:384:14
	add	r5, r13
	mov	6(r13), r9
	mov	r9, r5
	swpb	r5
	sxt	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	add	r12, r7
	mov	r7, 104(r1)                     ; 2-byte Folded Spill
	cmp	r12, r7
	mov	r2, 40(r1)                      ; 2-byte Folded Spill
	.loc	4 384 14                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:384:14
	rra	r5
	mov	r13, 58(r1)                     ; 2-byte Folded Spill
	mov	4(r13), r8
	mov	r8, 42(r1)                      ; 2-byte Folded Spill
	mov	r9, 44(r1)                      ; 2-byte Folded Spill
	.loc	4 386 44                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:44
	mov	r5, r10
	mov	r5, r11
	mov	100(r1), r12                    ; 2-byte Folded Reload
	mov	90(r1), r13                     ; 2-byte Folded Reload
	mov	82(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp549:
	mov	r13, r7
	mov	r14, 56(r1)                     ; 2-byte Folded Spill
	mov	r15, 62(r1)                     ; 2-byte Folded Spill
	mov	54(r1), r15                     ; 2-byte Folded Reload
	mov	104(r1), r13                    ; 2-byte Folded Reload
	.loc	4 386 12 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r13, r12
.Ltmp550:
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	r12, 50(r1)                     ; 2-byte Folded Spill
.Ltmp551:
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	cmp	r13, r12
	mov	#1, r13
	bic	r2, r13
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	mov	#1, r14
	mov	40(r1), r12                     ; 2-byte Folded Reload
	bic	r12, r14
	add	r15, r4
.Ltmp552:
	add	r14, r4
	.loc	4 386 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:12
	add	r4, r7
	add	r13, r7
.Ltmp553:
	cmp	r4, r7
	mov	r2, r12
	cmp	r4, r7
	jeq	.LBB0_93
.Ltmp554:
; %bb.92:                               ;   in Loop: Header=BB0_91 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r13
	bic	r12, r13
.Ltmp555:
.LBB0_93:                               ;   in Loop: Header=BB0_91 Depth=2
	mov	r13, 104(r1)                    ; 2-byte Folded Spill
	.loc	4 386 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:386:31
	cmp	r15, r4
	mov	r2, r12
	cmp	r15, r4
	mov	96(r1), r13                     ; 2-byte Folded Reload
	jeq	.LBB0_95
.Ltmp556:
; %bb.94:                               ;   in Loop: Header=BB0_91 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r14
	bic	r12, r14
.Ltmp557:
.LBB0_95:                               ;   in Loop: Header=BB0_91 Depth=2
	mov	r14, 54(r1)                     ; 2-byte Folded Spill
	.loc	4 385 26 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:26
	mov	46(r1), r8                      ; 2-byte Folded Reload
	mov	48(r1), r9                      ; 2-byte Folded Reload
	mov	52(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	mov	108(r1), r12                    ; 2-byte Folded Reload
	mov	80(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp558:
	mov	r12, 38(r1)                     ; 2-byte Folded Spill
	mov	r13, r4
	mov	r14, 40(r1)                     ; 2-byte Folded Spill
	mov	r15, 52(r1)                     ; 2-byte Folded Spill
	.loc	4 385 44 is_stmt 0              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:44
	mov	42(r1), r8                      ; 2-byte Folded Reload
	mov	44(r1), r9                      ; 2-byte Folded Reload
	mov	r5, r10
	mov	r5, r11
	mov	106(r1), r12                    ; 2-byte Folded Reload
	mov	92(r1), r13                     ; 2-byte Folded Reload
	mov	78(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r15
	call	#__mspabi_mpyll
.Ltmp559:
	mov	r14, 48(r1)                     ; 2-byte Folded Spill
	mov	r15, 46(r1)                     ; 2-byte Folded Spill
	mov	72(r1), r15                     ; 2-byte Folded Reload
	mov	38(r1), r14                     ; 2-byte Folded Reload
	.loc	4 385 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	add	r14, r15
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	add	r15, r12
.Ltmp560:
	cmp	r15, r12
	mov	r2, r9
	.loc	4 385 31                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:31
	cmp	r14, r15
	mov	#1, r10
	bic	r2, r10
	mov	76(r1), r15                     ; 2-byte Folded Reload
	add	r4, r15
	add	r10, r15
	cmp	r4, r15
	mov	r2, r11
	cmp	r4, r15
	jeq	.LBB0_97
.Ltmp561:
; %bb.96:                               ;   in Loop: Header=BB0_91 Depth=2
	.loc	4 0 31                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:31
	mov	#1, r10
	bic	r11, r10
.Ltmp562:
.LBB0_97:                               ;   in Loop: Header=BB0_91 Depth=2
	.loc	4 385 12                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:385:12
	mov	#1, r11
	bic	r9, r11
	add	r15, r13
	add	r11, r13
.Ltmp563:
	cmp	r15, r13
	mov	r2, r9
	cmp	r15, r13
	jeq	.LBB0_90
.Ltmp564:
; %bb.98:                               ;   in Loop: Header=BB0_91 Depth=2
	.loc	4 0 12                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:12
	mov	#1, r11
	bic	r9, r11
	jmp	.LBB0_90
.Ltmp565:
.LBB0_99:
	.loc	4 163 10 is_stmt 1              ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:163:10
	mov	106(r1), r12                    ; 2-byte Folded Reload
.Ltmp566:
	mov	r12, 298(r1)
	mov	92(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 300(r1)
.Ltmp567:
	.loc	4 0 10 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:10
	mov	r1, r12
	add	#606, r12
	mov	r12, 38(r1)                     ; 2-byte Folded Spill
	mov	r1, r13
	add	#526, r13
.Ltmp568:
	.loc	4 75 52 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:75:52
	mov	r13, 36(r1)                     ; 2-byte Folded Spill
	mov	#72, r14
.Ltmp569:
	call	#memcpy
.Ltmp570:
	.loc	4 77 16                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:77:16
	mov	676(r1), r12
	.loc	4 77 43 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:77:43
	mov	r12, 84(r1)                     ; 2-byte Folded Spill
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
	mov	r12, 604(r1)
	mov	r12, 602(r1)
.Ltmp571:
	.loc	4 78 52 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	mov	606(r1), r12
.Ltmp572:
	.loc	4 78 77 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	mov	#25609, r13
	and	602(r1), r13
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	add	r12, r13
	mov	r13, 86(r1)                     ; 2-byte Folded Spill
	cmp	r12, r13
	mov	r2, 102(r1)                     ; 2-byte Folded Spill
	mov	610(r1), r13
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	mov	#4408, r10
	and	604(r1), r10
.Ltmp573:
	mov	#-9094, r14
	and	602(r1), r14
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	add	r13, r14
	mov	r14, 82(r1)                     ; 2-byte Folded Spill
	cmp	r13, r14
	mov	r2, r13
	mov	630(r1), r14
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	mov	#11710, r7
	and	604(r1), r7
.Ltmp574:
	mov	#6596, r12
	and	604(r1), r12
	mov	#31467, r5
.Ltmp575:
	and	602(r1), r5
.Ltmp576:
	mov	#11634, r15
	and	604(r1), r15
	mov	r15, 108(r1)                    ; 2-byte Folded Spill
.Ltmp577:
	mov	#28194, r8
.Ltmp578:
	and	602(r1), r8
.Ltmp579:
	mov	#2469, r15
	and	604(r1), r15
	mov	r15, r4
	mov	#-12229, r6
	and	602(r1), r6
.Ltmp580:
	mov	#12293, r15
	and	604(r1), r15
	mov	r15, 94(r1)                     ; 2-byte Folded Spill
	mov	#9180, r11
	and	602(r1), r11
.Ltmp581:
	mov	#-18436, r15
	and	602(r1), r15
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	add	r14, r15
	mov	r15, 96(r1)                     ; 2-byte Folded Spill
	cmp	r14, r15
	mov	r2, r14
	mov	626(r1), r15
	add	r15, r11
	mov	r11, 98(r1)                     ; 2-byte Folded Spill
	cmp	r15, r11
	mov	r2, 60(r1)                      ; 2-byte Folded Spill
	mov	618(r1), r15
	add	r15, r8
	mov	r8, 76(r1)                      ; 2-byte Folded Spill
	cmp	r15, r8
	mov	r2, 56(r1)                      ; 2-byte Folded Spill
	mov	614(r1), r15
	add	r15, r5
	mov	r5, 106(r1)                     ; 2-byte Folded Spill
	cmp	r15, r5
	mov	r2, 70(r1)                      ; 2-byte Folded Spill
	mov	634(r1), r15
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	mov	#14694, r8
	and	604(r1), r8
.Ltmp582:
	mov	#-4149, r11
	and	602(r1), r11
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	add	r15, r11
	mov	r11, 104(r1)                    ; 2-byte Folded Spill
	cmp	r15, r11
	mov	r2, 80(r1)                      ; 2-byte Folded Spill
	mov	622(r1), r15
	add	r15, r6
	mov	r6, 100(r1)                     ; 2-byte Folded Spill
	cmp	r15, r6
	mov	r2, 78(r1)                      ; 2-byte Folded Spill
	mov	#1, r15
	bic	r14, r15
	add	632(r1), r8
	add	r15, r8
	mov	r8, 68(r1)                      ; 2-byte Folded Spill
	mov	#1, r14
	bic	r13, r14
	add	612(r1), r7
	add	r14, r7
	mov	r7, 50(r1)                      ; 2-byte Folded Spill
	mov	#1, r13
	mov	102(r1), r14                    ; 2-byte Folded Reload
	bic	r14, r13
	add	608(r1), r10
	add	r13, r10
	mov	r10, 48(r1)                     ; 2-byte Folded Spill
	add	624(r1), r4
	mov	r4, 74(r1)                      ; 2-byte Folded Spill
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	mov	#8672, r6
	and	604(r1), r6
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	add	636(r1), r6
	add	616(r1), r12
	mov	r12, 52(r1)                     ; 2-byte Folded Spill
	mov	94(r1), r12                     ; 2-byte Folded Reload
	add	628(r1), r12
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
	mov	108(r1), r12                    ; 2-byte Folded Reload
	add	620(r1), r12
	mov	r12, 108(r1)                    ; 2-byte Folded Spill
.Ltmp583:
	.loc	4 77 16 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:77:16
	mov	674(r1), r12
.Ltmp584:
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
	mov	#20870, r4
	and	602(r1), r4
	mov	#16378, r8
	and	604(r1), r8
	.loc	4 78 52 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	add	640(r1), r8
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	mov	#16383, r7
	and	604(r1), r7
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	mov	638(r1), r12
.Ltmp585:
	.loc	4 78 79                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:79
	mov	r12, 32(r1)                     ; 2-byte Folded Spill
	mov	602(r1), r13
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	mov	642(r1), r12
	add	r12, r13
	mov	r13, 90(r1)                     ; 2-byte Folded Spill
	cmp	r12, r13
	mov	r2, 34(r1)                      ; 2-byte Folded Spill
	add	644(r1), r7
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	mov	#16383, r12
	and	604(r1), r12
.Ltmp586:
	.loc	4 78 79                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:79
	mov	602(r1), r13
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	mov	r13, 88(r1)                     ; 2-byte Folded Spill
	add	648(r1), r12
	mov	r12, 44(r1)                     ; 2-byte Folded Spill
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	mov	#16383, r12
	and	604(r1), r12
.Ltmp587:
	.loc	4 78 79                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:79
	mov	602(r1), r13
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	mov	r13, 66(r1)                     ; 2-byte Folded Spill
	mov	646(r1), r15
	add	652(r1), r12
	mov	r12, 46(r1)                     ; 2-byte Folded Spill
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	mov	#16383, r12
	and	604(r1), r12
.Ltmp588:
	.loc	4 78 79                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:79
	mov	602(r1), r13
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	mov	r13, 64(r1)                     ; 2-byte Folded Spill
	mov	650(r1), r13
	mov	r13, 30(r1)                     ; 2-byte Folded Spill
	add	656(r1), r12
	mov	r12, 72(r1)                     ; 2-byte Folded Spill
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	mov	#16383, r12
	and	604(r1), r12
.Ltmp589:
	.loc	4 78 79                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:79
	mov	602(r1), r13
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	mov	r13, 92(r1)                     ; 2-byte Folded Spill
	mov	654(r1), r13
	mov	r13, 28(r1)                     ; 2-byte Folded Spill
	add	660(r1), r12
	mov	r12, 42(r1)                     ; 2-byte Folded Spill
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	mov	#16383, r10
	and	604(r1), r10
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	mov	658(r1), r5
.Ltmp590:
	.loc	4 78 79                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:79
	mov	602(r1), r12
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	mov	r12, 58(r1)                     ; 2-byte Folded Spill
	add	664(r1), r10
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	mov	#16383, r11
	and	604(r1), r11
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	mov	662(r1), r14
.Ltmp591:
	.loc	4 78 79                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:79
	mov	602(r1), r12
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	mov	666(r1), r13
	add	r13, r12
	mov	r12, 62(r1)                     ; 2-byte Folded Spill
	cmp	r13, r12
	mov	r2, 26(r1)                      ; 2-byte Folded Spill
	mov	88(r1), r12                     ; 2-byte Folded Reload
	add	r15, r12
	mov	r12, 88(r1)                     ; 2-byte Folded Spill
	cmp	r15, r12
	mov	r2, 40(r1)                      ; 2-byte Folded Spill
	mov	#1, r12
	mov	56(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r12
	mov	108(r1), r13                    ; 2-byte Folded Reload
	add	r13, r12
	mov	r12, 56(r1)                     ; 2-byte Folded Spill
	mov	#1, r12
	mov	60(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r12
	mov	94(r1), r13                     ; 2-byte Folded Reload
	add	r13, r12
	mov	r12, 54(r1)                     ; 2-byte Folded Spill
	mov	58(r1), r12                     ; 2-byte Folded Reload
	add	r14, r12
	mov	r12, 58(r1)                     ; 2-byte Folded Spill
	cmp	r14, r12
	mov	r2, r12
	mov	32(r1), r13                     ; 2-byte Folded Reload
	add	r13, r4
	mov	r4, 94(r1)                      ; 2-byte Folded Spill
	cmp	r13, r4
	mov	r2, r13
	mov	#1, r15
	mov	70(r1), r14                     ; 2-byte Folded Reload
	bic	r14, r15
	mov	52(r1), r14                     ; 2-byte Folded Reload
	add	r14, r15
	mov	r15, 52(r1)                     ; 2-byte Folded Spill
	mov	66(r1), r14                     ; 2-byte Folded Reload
	mov	30(r1), r15                     ; 2-byte Folded Reload
	add	r15, r14
	mov	r14, 66(r1)                     ; 2-byte Folded Spill
	cmp	r15, r14
	mov	r2, 32(r1)                      ; 2-byte Folded Spill
	mov	64(r1), r14                     ; 2-byte Folded Reload
	mov	28(r1), r15                     ; 2-byte Folded Reload
	add	r15, r14
	mov	r14, 64(r1)                     ; 2-byte Folded Spill
	cmp	r15, r14
	mov	r2, 30(r1)                      ; 2-byte Folded Spill
	mov	92(r1), r14                     ; 2-byte Folded Reload
	add	r5, r14
	mov	r14, 92(r1)                     ; 2-byte Folded Spill
	cmp	r5, r14
	mov	r2, r5
	mov	#1, r15
	mov	80(r1), r14                     ; 2-byte Folded Reload
	bic	r14, r15
	add	r6, r15
	mov	r15, 70(r1)                     ; 2-byte Folded Spill
	mov	#1, r15
	bic	r13, r15
	add	r8, r15
	mov	#1, r13
	mov	26(r1), r14                     ; 2-byte Folded Reload
	bic	r14, r13
	add	668(r1), r11
	add	r13, r11
	mov	r11, 80(r1)                     ; 2-byte Folded Spill
	mov	#1, r13
	bic	r12, r13
	add	r10, r13
	mov	r13, r4
	mov	#1, r10
	mov	34(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r10
	add	r7, r10
	mov	#1, r12
	mov	78(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r12
	mov	74(r1), r13                     ; 2-byte Folded Reload
	add	r13, r12
	mov	r12, 60(r1)                     ; 2-byte Folded Spill
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	mov	#16383, r8
	and	604(r1), r8
.Ltmp592:
	.loc	4 78 79                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:79
	mov	602(r1), r11
	.loc	4 78 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:77
	mov	#2047, r12
	and	602(r1), r12
	mov	102(r1), r13                    ; 2-byte Folded Reload
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	add	r12, r13
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
	cmp	r12, r13
	mov	r2, r14
	mov	670(r1), r12
	add	r12, r11
	mov	r11, 74(r1)                     ; 2-byte Folded Spill
	cmp	r12, r11
	mov	r2, r12
.Ltmp593:
	.loc	4 80 25 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:80:25
	swpb	r9
.Ltmp594:
	sxt	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
.Ltmp595:
	.loc	4 78 79                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:79
	mov	604(r1), r11
.Ltmp596:
	.loc	4 80 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:80:18
	mov	r9, 600(r1)
	mov	r9, 598(r1)
.Ltmp597:
	.loc	4 78 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:78:52
	mov	#1, r11
	bic	r12, r11
	add	672(r1), r8
	add	r11, r8
	mov	#1, r12
	mov	40(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r12
	mov	44(r1), r13                     ; 2-byte Folded Reload
	add	r13, r12
	mov	r12, 78(r1)                     ; 2-byte Folded Spill
	mov	#1, r13
	bic	r14, r13
	mov	84(r1), r12                     ; 2-byte Folded Reload
	add	r12, r13
	mov	r13, 108(r1)                    ; 2-byte Folded Spill
	mov	#1, r12
	bic	r5, r12
	mov	42(r1), r13                     ; 2-byte Folded Reload
	add	r13, r12
	mov	r12, 44(r1)                     ; 2-byte Folded Spill
	mov	#1, r12
	mov	30(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r12
	mov	72(r1), r13                     ; 2-byte Folded Reload
	add	r13, r12
	mov	r12, 72(r1)                     ; 2-byte Folded Spill
	mov	#1, r7
	mov	32(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r7
	mov	46(r1), r13                     ; 2-byte Folded Reload
	add	r13, r7
.Ltmp598:
	.loc	4 82 19                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:82:19
	mov	600(r1), r14
.Ltmp599:
	.loc	4 0 19 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:19
	mov	48(r1), r6                      ; 2-byte Folded Reload
.Ltmp600:
	.loc	4 83 60 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r14, r6
.Ltmp601:
	mov	50(r1), r12                     ; 2-byte Folded Reload
	xor	r14, r12
.Ltmp602:
	mov	r12, 50(r1)                     ; 2-byte Folded Spill
	xor	r14, r8
.Ltmp603:
	.loc	4 0 60 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:60
	mov	r8, 84(r1)                      ; 2-byte Folded Spill
	mov	r10, r9
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r14, r9
.Ltmp604:
	.loc	4 0 60                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:60
	mov	68(r1), r10                     ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r14, r10
.Ltmp605:
	xor	r14, r4
.Ltmp606:
	.loc	4 0 60                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:60
	mov	80(r1), r5                      ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r14, r5
.Ltmp607:
	xor	r14, r15
.Ltmp608:
	.loc	4 0 60                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:60
	mov	r15, 40(r1)                     ; 2-byte Folded Spill
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	mov	54(r1), r12                     ; 2-byte Folded Reload
	xor	r14, r12
.Ltmp609:
	.loc	4 0 60                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:60
	mov	r12, 54(r1)                     ; 2-byte Folded Spill
	mov	70(r1), r11                     ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r14, r11
.Ltmp610:
	.loc	4 0 60                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:60
	mov	56(r1), r15                     ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r14, r15
.Ltmp611:
	.loc	4 0 60                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:60
	mov	60(r1), r13                     ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r14, r13
.Ltmp612:
	.loc	4 0 60                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:60
	mov	52(r1), r12                     ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r14, r12
.Ltmp613:
	xor	r14, r7
.Ltmp614:
	.loc	4 0 60                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:60
	mov	r7, 42(r1)                      ; 2-byte Folded Spill
	mov	72(r1), r8                      ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r14, r8
.Ltmp615:
	.loc	4 0 60                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:60
	mov	r8, 72(r1)                      ; 2-byte Folded Spill
	mov	44(r1), r8                      ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r14, r8
.Ltmp616:
	mov	108(r1), r7                     ; 2-byte Folded Reload
	xor	r14, r7
.Ltmp617:
	.loc	4 0 60                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:60
	mov	r7, 108(r1)                     ; 2-byte Folded Spill
	mov	78(r1), r7                      ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r14, r7
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	sub	r14, r12
	mov	r12, 52(r1)                     ; 2-byte Folded Spill
	mov	50(r1), r12                     ; 2-byte Folded Reload
	sub	r14, r12
	sub	r14, r6
	sub	r14, r13
	mov	r13, 60(r1)                     ; 2-byte Folded Spill
	sub	r14, r15
	mov	r15, 56(r1)                     ; 2-byte Folded Spill
	sub	r14, r11
	mov	r11, 70(r1)                     ; 2-byte Folded Spill
	sub	r14, r10
	mov	r10, 68(r1)                     ; 2-byte Folded Spill
	mov	54(r1), r10                     ; 2-byte Folded Reload
	sub	r14, r10
	sub	r14, r7
	mov	r7, 78(r1)                      ; 2-byte Folded Spill
	sub	r14, r9
	mov	r9, 46(r1)                      ; 2-byte Folded Spill
	mov	40(r1), r7                      ; 2-byte Folded Reload
	sub	r14, r7
	mov	108(r1), r13                    ; 2-byte Folded Reload
	sub	r14, r13
	mov	r13, 108(r1)                    ; 2-byte Folded Spill
	mov	84(r1), r13                     ; 2-byte Folded Reload
	sub	r14, r13
	mov	r13, 84(r1)                     ; 2-byte Folded Spill
	sub	r14, r5
	mov	r5, 80(r1)                      ; 2-byte Folded Spill
	sub	r14, r4
	mov	r4, r5
	sub	r14, r8
	mov	r8, r9
	mov	72(r1), r8                      ; 2-byte Folded Reload
	sub	r14, r8
	mov	42(r1), r11                     ; 2-byte Folded Reload
	sub	r14, r11
.Ltmp618:
	.loc	4 82 19 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:82:19
	mov	598(r1), r4
.Ltmp619:
	.loc	4 0 19 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:19
	mov	86(r1), r13                     ; 2-byte Folded Reload
.Ltmp620:
	.loc	4 83 60 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r13
	.loc	4 83 75 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r13, 86(r1)                     ; 2-byte Folded Spill
	cmp	r4, r13
	mov	#1, r14
.Ltmp621:
	bic	r2, r14
	sub	r14, r6
	mov	r6, 48(r1)                      ; 2-byte Folded Spill
	mov	82(r1), r13                     ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r13
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r13, 82(r1)                     ; 2-byte Folded Spill
	cmp	r4, r13
	mov	#1, r14
	bic	r2, r14
	sub	r14, r12
	mov	r12, 50(r1)                     ; 2-byte Folded Spill
	mov	106(r1), r12                    ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
	cmp	r4, r12
	mov	#1, r14
	bic	r2, r14
	mov	52(r1), r12                     ; 2-byte Folded Reload
	sub	r14, r12
	mov	r12, 52(r1)                     ; 2-byte Folded Spill
	mov	76(r1), r12                     ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r12, 76(r1)                     ; 2-byte Folded Spill
	cmp	r4, r12
	mov	#1, r14
	bic	r2, r14
	mov	56(r1), r12                     ; 2-byte Folded Reload
	sub	r14, r12
	mov	r12, 56(r1)                     ; 2-byte Folded Spill
	mov	100(r1), r12                    ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	cmp	r4, r12
	mov	#1, r14
	bic	r2, r14
	mov	60(r1), r12                     ; 2-byte Folded Reload
	sub	r14, r12
	mov	r12, 60(r1)                     ; 2-byte Folded Spill
	mov	98(r1), r12                     ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
	cmp	r4, r12
	mov	#1, r14
	bic	r2, r14
	sub	r14, r10
	mov	r10, 54(r1)                     ; 2-byte Folded Spill
	mov	96(r1), r12                     ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r12, 96(r1)                     ; 2-byte Folded Spill
	cmp	r4, r12
	mov	#1, r14
	bic	r2, r14
	mov	68(r1), r12                     ; 2-byte Folded Reload
	sub	r14, r12
	mov	r12, 68(r1)                     ; 2-byte Folded Spill
	mov	104(r1), r12                    ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r12, 104(r1)                    ; 2-byte Folded Spill
	cmp	r4, r12
	mov	#1, r14
	bic	r2, r14
	mov	70(r1), r12                     ; 2-byte Folded Reload
	sub	r14, r12
	mov	r12, 70(r1)                     ; 2-byte Folded Spill
	mov	94(r1), r12                     ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
	cmp	r4, r12
	mov	#1, r14
	bic	r2, r14
	sub	r14, r7
	mov	r7, 40(r1)                      ; 2-byte Folded Spill
	mov	90(r1), r12                     ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r12
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	mov	r12, 90(r1)                     ; 2-byte Folded Spill
	cmp	r4, r12
	mov	#1, r14
	bic	r2, r14
	mov	46(r1), r12                     ; 2-byte Folded Reload
	sub	r14, r12
	mov	r12, 46(r1)                     ; 2-byte Folded Spill
	mov	88(r1), r7                      ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r7
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r7
	mov	#1, r14
	bic	r2, r14
	mov	78(r1), r12                     ; 2-byte Folded Reload
	sub	r14, r12
	mov	r12, 78(r1)                     ; 2-byte Folded Spill
	mov	66(r1), r15                     ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r15
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r15
	mov	#1, r14
	bic	r2, r14
	sub	r14, r11
	mov	r11, 42(r1)                     ; 2-byte Folded Spill
	mov	64(r1), r6                      ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r6
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r6
	mov	#1, r14
	bic	r2, r14
	sub	r14, r8
	mov	r8, 72(r1)                      ; 2-byte Folded Spill
	mov	92(r1), r14                     ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r14
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r14
	mov	r14, r11
	mov	#1, r14
	bic	r2, r14
	sub	r14, r9
	mov	r9, 44(r1)                      ; 2-byte Folded Spill
	mov	58(r1), r8                      ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r8
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r8
	mov	#1, r14
	bic	r2, r14
	sub	r14, r5
	mov	r5, 34(r1)                      ; 2-byte Folded Spill
	mov	62(r1), r5                      ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r5
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r5
	mov	#1, r14
	bic	r2, r14
	mov	80(r1), r12                     ; 2-byte Folded Reload
	sub	r14, r12
	mov	r12, 80(r1)                     ; 2-byte Folded Spill
	mov	74(r1), r9                      ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r9
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r9
	mov	#1, r14
	bic	r2, r14
	mov	84(r1), r12                     ; 2-byte Folded Reload
	sub	r14, r12
	mov	r12, 84(r1)                     ; 2-byte Folded Spill
	mov	102(r1), r10                    ; 2-byte Folded Reload
	.loc	4 83 60                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:60
	xor	r4, r10
	.loc	4 83 75                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:83:75
	cmp	r4, r10
	mov	r10, r12
	mov	#1, r14
	bic	r2, r14
	mov	108(r1), r10                    ; 2-byte Folded Reload
	sub	r14, r10
	mov	r10, 108(r1)                    ; 2-byte Folded Spill
	mov	82(r1), r13                     ; 2-byte Folded Reload
	sub	r4, r13
	mov	106(r1), r14                    ; 2-byte Folded Reload
	sub	r4, r14
	mov	r14, 106(r1)                    ; 2-byte Folded Spill
	mov	76(r1), r10                     ; 2-byte Folded Reload
	sub	r4, r10
	mov	100(r1), r14                    ; 2-byte Folded Reload
	sub	r4, r14
	mov	r14, 100(r1)                    ; 2-byte Folded Spill
	mov	98(r1), r14                     ; 2-byte Folded Reload
	sub	r4, r14
	mov	r14, 98(r1)                     ; 2-byte Folded Spill
	mov	96(r1), r14                     ; 2-byte Folded Reload
	sub	r4, r14
	mov	r14, 96(r1)                     ; 2-byte Folded Spill
	mov	104(r1), r14                    ; 2-byte Folded Reload
	sub	r4, r14
	mov	r14, 104(r1)                    ; 2-byte Folded Spill
	mov	94(r1), r14                     ; 2-byte Folded Reload
	sub	r4, r14
	mov	r14, 94(r1)                     ; 2-byte Folded Spill
	mov	90(r1), r14                     ; 2-byte Folded Reload
	sub	r4, r14
	mov	r14, 90(r1)                     ; 2-byte Folded Spill
	sub	r4, r7
	mov	r7, 88(r1)                      ; 2-byte Folded Spill
	sub	r4, r15
	sub	r4, r6
	sub	r4, r11
	mov	r11, 92(r1)                     ; 2-byte Folded Spill
	sub	r4, r8
	sub	r4, r5
	mov	r5, 62(r1)                      ; 2-byte Folded Spill
	sub	r4, r9
	mov	r9, 74(r1)                      ; 2-byte Folded Spill
	sub	r4, r12
	mov	r12, 102(r1)                    ; 2-byte Folded Spill
	mov	86(r1), r12                     ; 2-byte Folded Reload
	sub	r4, r12
.Ltmp622:
	.loc	4 0 75                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:75
	mov	r12, 86(r1)                     ; 2-byte Folded Spill
.Ltmp623:
	.loc	4 86 26 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	48(r1), r14                     ; 2-byte Folded Reload
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	r14, r11
	rra	r11
	.loc	4 86 18 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	50(r1), r12                     ; 2-byte Folded Reload
	add	r12, r11
	add	r14, r13
	mov	r13, 82(r1)                     ; 2-byte Folded Spill
	cmp	r14, r13
	mov	#1, r7
	bic	r2, r7
	add	r11, r7
.Ltmp624:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r7, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	106(r1), r12                    ; 2-byte Folded Reload
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r14, r12
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
	cmp	r14, r12
	mov	r2, r11
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r14
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	52(r1), r12                     ; 2-byte Folded Reload
	add	r12, r14
	mov	#1, r12
	bic	r11, r12
	add	r14, r12
.Ltmp625:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r12, 52(r1)                     ; 2-byte Folded Spill
	mov	r12, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r14, r10
	mov	r10, 76(r1)                     ; 2-byte Folded Spill
	cmp	r14, r10
	mov	r2, r11
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r14
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	56(r1), r12                     ; 2-byte Folded Reload
	add	r12, r14
	mov	#1, r5
	bic	r11, r5
	add	r14, r5
.Ltmp626:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r5, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	100(r1), r12                    ; 2-byte Folded Reload
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r14, r12
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	cmp	r14, r12
	mov	r2, r11
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r14
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	60(r1), r12                     ; 2-byte Folded Reload
	add	r12, r14
	mov	#1, r12
	bic	r11, r12
	add	r14, r12
.Ltmp627:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r12, 60(r1)                     ; 2-byte Folded Spill
	mov	r12, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	98(r1), r12                     ; 2-byte Folded Reload
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r14, r12
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
	cmp	r14, r12
	mov	r2, r11
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r14
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	54(r1), r12                     ; 2-byte Folded Reload
	add	r12, r14
	mov	#1, r13
	bic	r11, r13
	add	r14, r13
.Ltmp628:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r13, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	96(r1), r12                     ; 2-byte Folded Reload
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r14, r12
	mov	r12, 96(r1)                     ; 2-byte Folded Spill
	cmp	r14, r12
	mov	r2, r10
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r14
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	68(r1), r12                     ; 2-byte Folded Reload
	add	r12, r14
	mov	#1, r11
	bic	r10, r11
	add	r14, r11
.Ltmp629:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r11, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	104(r1), r12                    ; 2-byte Folded Reload
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r14, r12
	mov	r12, 104(r1)                    ; 2-byte Folded Spill
	cmp	r14, r12
	mov	r2, r10
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r14
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	70(r1), r12                     ; 2-byte Folded Reload
	add	r12, r14
	mov	#1, r12
	bic	r10, r12
	add	r14, r12
.Ltmp630:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r12, 70(r1)                     ; 2-byte Folded Spill
	mov	r12, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	94(r1), r12                     ; 2-byte Folded Reload
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r14, r12
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
	cmp	r14, r12
	mov	r2, r10
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r14
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	40(r1), r12                     ; 2-byte Folded Reload
	add	r12, r14
	mov	#1, r12
	bic	r10, r12
	add	r14, r12
.Ltmp631:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r12, 68(r1)                     ; 2-byte Folded Spill
	mov	r12, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	90(r1), r12                     ; 2-byte Folded Reload
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r14, r12
	mov	r12, 90(r1)                     ; 2-byte Folded Spill
	cmp	r14, r12
	mov	r2, r10
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r14
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	46(r1), r12                     ; 2-byte Folded Reload
	add	r12, r14
	mov	#1, r12
	bic	r10, r12
	add	r14, r12
.Ltmp632:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r12, 56(r1)                     ; 2-byte Folded Spill
	mov	r12, r10
	swpb	r10
	sxt	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	mov	88(r1), r12                     ; 2-byte Folded Reload
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r10, r12
	mov	r12, 88(r1)                     ; 2-byte Folded Spill
	cmp	r10, r12
	mov	r2, r9
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r10
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	78(r1), r12                     ; 2-byte Folded Reload
	add	r12, r10
	mov	#1, r4
.Ltmp633:
	bic	r9, r4
	add	r10, r4
.Ltmp634:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r4, r12
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r12, r15
	mov	r15, 66(r1)                     ; 2-byte Folded Spill
	cmp	r12, r15
	mov	r2, r10
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r12
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	42(r1), r14                     ; 2-byte Folded Reload
	add	r14, r12
	mov	#1, r14
	bic	r10, r14
	add	r12, r14
.Ltmp635:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r14, 78(r1)                     ; 2-byte Folded Spill
	mov	r14, r12
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r12, r6
	mov	r6, 64(r1)                      ; 2-byte Folded Spill
	cmp	r12, r6
	mov	r2, r15
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r12
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	72(r1), r14                     ; 2-byte Folded Reload
	add	r14, r12
	mov	#1, r14
	bic	r15, r14
	add	r12, r14
.Ltmp636:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r14, 72(r1)                     ; 2-byte Folded Spill
	mov	r14, r12
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	92(r1), r14                     ; 2-byte Folded Reload
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r12, r14
	mov	r14, 92(r1)                     ; 2-byte Folded Spill
	cmp	r12, r14
	mov	r2, r15
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r12
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	44(r1), r14                     ; 2-byte Folded Reload
	add	r14, r12
	mov	#1, r14
	bic	r15, r14
	add	r12, r14
.Ltmp637:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r14, 54(r1)                     ; 2-byte Folded Spill
	mov	r14, r12
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r12, r8
	mov	r8, 58(r1)                      ; 2-byte Folded Spill
	cmp	r12, r8
	mov	r2, r15
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r12
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	34(r1), r14                     ; 2-byte Folded Reload
	add	r14, r12
	mov	#1, r14
	bic	r15, r14
	add	r12, r14
.Ltmp638:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r14, 50(r1)                     ; 2-byte Folded Spill
	mov	r14, r12
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	62(r1), r14                     ; 2-byte Folded Reload
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r12, r14
	mov	r14, 62(r1)                     ; 2-byte Folded Spill
	cmp	r12, r14
	mov	r2, r15
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r12
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	80(r1), r14                     ; 2-byte Folded Reload
	add	r14, r12
	mov	#1, r14
	bic	r15, r14
	add	r12, r14
.Ltmp639:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r14, 46(r1)                     ; 2-byte Folded Spill
	mov	r14, r12
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	74(r1), r14                     ; 2-byte Folded Reload
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r12, r14
	mov	r14, 74(r1)                     ; 2-byte Folded Spill
	cmp	r12, r14
	mov	r2, r15
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r12
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	84(r1), r14                     ; 2-byte Folded Reload
	add	r14, r12
	mov	#1, r14
	bic	r15, r14
	add	r12, r14
.Ltmp640:
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	mov	r14, 40(r1)                     ; 2-byte Folded Spill
	mov	r14, r12
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	102(r1), r14                    ; 2-byte Folded Reload
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	add	r12, r14
	mov	r14, 102(r1)                    ; 2-byte Folded Spill
	cmp	r12, r14
	mov	r2, r15
	.loc	4 86 26                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:26
	rra	r12
	.loc	4 86 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:86:18
	mov	108(r1), r14                    ; 2-byte Folded Reload
	add	r14, r12
	mov	#1, r14
	bic	r15, r14
	add	r12, r14
.Ltmp641:
	.loc	4 90 43 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:90:43
	mov	r14, 80(r1)                     ; 2-byte Folded Spill
	mov	r14, r12
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	.loc	4 90 14 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:90:14
	mov	r12, 604(r1)
	mov	r12, 602(r1)
	mov	48(r1), r12                     ; 2-byte Folded Reload
.Ltmp642:
	.loc	4 87 14 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r12
.Ltmp643:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	mov	#4408, r14
.Ltmp644:
	.loc	4 91 77 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	604(r1), r14
	.loc	4 91 52 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r12, r14
	mov	#25609, r12
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	602(r1), r12
	mov	86(r1), r15                     ; 2-byte Folded Reload
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r15, r12
	mov	r12, 44(r1)                     ; 2-byte Folded Spill
	cmp	r15, r12
	mov	r2, r9
.Ltmp645:
	.loc	4 87 14 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r7
.Ltmp646:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	mov	#11710, r12
.Ltmp647:
	.loc	4 91 77 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	604(r1), r12
	.loc	4 91 52 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r7, r12
	mov	r12, 86(r1)                     ; 2-byte Folded Spill
	mov	#-9094, r8
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	602(r1), r8
	mov	82(r1), r12                     ; 2-byte Folded Reload
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r12, r8
	cmp	r12, r8
	mov	r2, r10
.Ltmp648:
	.loc	4 87 14 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r5
.Ltmp649:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	mov	#31467, r15
.Ltmp650:
	.loc	4 91 77 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	602(r1), r15
	mov	#6596, r7
	and	604(r1), r7
.Ltmp651:
	.loc	4 0 77 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:77
	mov	#11634, r12
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	604(r1), r12
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r5, r12
	mov	r12, r5
	mov	#28194, r12
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	602(r1), r12
	mov	76(r1), r6                      ; 2-byte Folded Reload
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r6, r12
	mov	r12, 48(r1)                     ; 2-byte Folded Spill
	cmp	r6, r12
	mov	r2, 14(r1)                      ; 2-byte Folded Spill
	mov	52(r1), r12                     ; 2-byte Folded Reload
.Ltmp652:
	.loc	4 87 14 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r12
.Ltmp653:
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r7, r12
	mov	r12, 52(r1)                     ; 2-byte Folded Spill
	mov	106(r1), r12                    ; 2-byte Folded Reload
	add	r12, r15
	mov	r15, 42(r1)                     ; 2-byte Folded Spill
	cmp	r12, r15
	mov	r2, r15
	mov	#1, r12
	bic	r9, r12
	add	r14, r12
	mov	r12, r6
.Ltmp654:
	.loc	4 87 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	mov	r6, 32(r1)                      ; 2-byte Folded Spill
	and	#16383, r13
.Ltmp655:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	mov	#-12229, r14
.Ltmp656:
	.loc	4 91 77 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	602(r1), r14
	mov	#2469, r12
	and	604(r1), r12
.Ltmp657:
	.loc	4 0 77 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:77
	mov	#12293, r9
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	604(r1), r9
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r13, r9
	mov	r9, 108(r1)                     ; 2-byte Folded Spill
	mov	#9180, r13
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	602(r1), r13
	mov	98(r1), r9                      ; 2-byte Folded Reload
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r9, r13
	mov	r13, 82(r1)                     ; 2-byte Folded Spill
	cmp	r9, r13
	mov	r2, 106(r1)                     ; 2-byte Folded Spill
	mov	60(r1), r13                     ; 2-byte Folded Reload
.Ltmp658:
	.loc	4 87 14 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r13
.Ltmp659:
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r12, r13
	mov	r13, 60(r1)                     ; 2-byte Folded Spill
	mov	100(r1), r12                    ; 2-byte Folded Reload
	add	r12, r14
	mov	r14, 76(r1)                     ; 2-byte Folded Spill
	cmp	r12, r14
	mov	r2, 16(r1)                      ; 2-byte Folded Spill
.Ltmp660:
	.loc	4 87 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r11
.Ltmp661:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	mov	#14694, r12
.Ltmp662:
	.loc	4 91 77 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	604(r1), r12
	.loc	4 91 52 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r11, r12
	mov	r12, 24(r1)                     ; 2-byte Folded Spill
	mov	#-18436, r13
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	602(r1), r13
	mov	96(r1), r12                     ; 2-byte Folded Reload
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r12, r13
	mov	r13, 84(r1)                     ; 2-byte Folded Spill
	cmp	r12, r13
	mov	r2, 22(r1)                      ; 2-byte Folded Spill
	mov	#1, r12
	bic	r10, r12
	mov	86(r1), r13                     ; 2-byte Folded Reload
	add	r13, r12
.Ltmp663:
	.loc	4 0 52                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:52
	mov	r12, 18(r1)                     ; 2-byte Folded Spill
	mov	#-4149, r11
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	602(r1), r11
	mov	#8672, r10
	and	604(r1), r10
.Ltmp664:
	.loc	4 0 77                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:77
	mov	#20870, r12
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	602(r1), r12
	mov	#16378, r14
	and	604(r1), r14
	mov	90(r1), r7                      ; 2-byte Folded Reload
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	mov	r7, r13
	add	602(r1), r13
	mov	r13, 86(r1)                     ; 2-byte Folded Spill
	cmp	r7, r13
	mov	r2, 28(r1)                      ; 2-byte Folded Spill
.Ltmp665:
	.loc	4 87 14 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r4
.Ltmp666:
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	mov	#16383, r13
	and	604(r1), r13
.Ltmp667:
	mov	#16383, r9
	and	604(r1), r9
	.loc	4 91 52 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r4, r9
	mov	r9, 30(r1)                      ; 2-byte Folded Spill
	mov	88(r1), r9                      ; 2-byte Folded Reload
	mov	r9, r7
	add	602(r1), r7
	mov	r7, 100(r1)                     ; 2-byte Folded Spill
	cmp	r9, r7
	mov	r2, 26(r1)                      ; 2-byte Folded Spill
	mov	56(r1), r9                      ; 2-byte Folded Reload
.Ltmp668:
	.loc	4 87 14 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r9
.Ltmp669:
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r13, r9
	mov	r9, 56(r1)                      ; 2-byte Folded Spill
	mov	68(r1), r13                     ; 2-byte Folded Reload
.Ltmp670:
	.loc	4 87 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r13
.Ltmp671:
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r14, r13
	mov	r13, 68(r1)                     ; 2-byte Folded Spill
	mov	r12, r13
	mov	94(r1), r12                     ; 2-byte Folded Reload
	add	r12, r13
	mov	r13, 90(r1)                     ; 2-byte Folded Spill
	cmp	r12, r13
	mov	r2, 20(r1)                      ; 2-byte Folded Spill
	mov	#1, r12
	bic	r15, r12
	mov	52(r1), r13                     ; 2-byte Folded Reload
	add	r13, r12
	mov	r12, 34(r1)                     ; 2-byte Folded Spill
	mov	#1, r12
	mov	14(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r12
	add	r5, r12
.Ltmp672:
	.loc	4 0 52 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:52
	mov	r12, 52(r1)                     ; 2-byte Folded Spill
	mov	r6, r14
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
.Ltmp673:
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r8, r14
	cmp	r8, r14
	mov	r2, 6(r1)                       ; 2-byte Folded Spill
	mov	70(r1), r12                     ; 2-byte Folded Reload
.Ltmp674:
	.loc	4 87 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r12
.Ltmp675:
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r10, r12
	mov	r12, 70(r1)                     ; 2-byte Folded Spill
	mov	r11, r12
	mov	104(r1), r13                    ; 2-byte Folded Reload
	add	r13, r12
	mov	r12, 88(r1)                     ; 2-byte Folded Spill
	cmp	r13, r12
	mov	r2, 10(r1)                      ; 2-byte Folded Spill
	mov	66(r1), r9                      ; 2-byte Folded Reload
	mov	r9, r10
	add	602(r1), r10
.Ltmp676:
	.loc	4 91 77 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	mov	r10, 94(r1)                     ; 2-byte Folded Spill
	mov	#16383, r4
	and	604(r1), r4
	mov	64(r1), r11                     ; 2-byte Folded Reload
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	mov	r11, r15
	add	602(r1), r15
.Ltmp677:
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	mov	r15, 96(r1)                     ; 2-byte Folded Spill
	mov	#16383, r5
	and	604(r1), r5
	mov	92(r1), r7                      ; 2-byte Folded Reload
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	mov	r7, r8
	add	602(r1), r8
.Ltmp678:
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	mov	r8, 98(r1)                      ; 2-byte Folded Spill
	mov	#16383, r6
	and	604(r1), r6
	mov	58(r1), r13                     ; 2-byte Folded Reload
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	mov	r13, r12
	add	602(r1), r12
	mov	r12, 104(r1)                    ; 2-byte Folded Spill
	cmp	r13, r12
	mov	r2, 58(r1)                      ; 2-byte Folded Spill
	cmp	r11, r15
	mov	r2, 14(r1)                      ; 2-byte Folded Spill
	cmp	r9, r10
	mov	r2, 12(r1)                      ; 2-byte Folded Spill
	mov	#1, r12
	mov	16(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r12
	mov	60(r1), r13                     ; 2-byte Folded Reload
	add	r13, r12
	mov	r12, 60(r1)                     ; 2-byte Folded Spill
	mov	#1, r12
	mov	106(r1), r13                    ; 2-byte Folded Reload
	bic	r13, r12
	mov	108(r1), r13                    ; 2-byte Folded Reload
	add	r13, r12
.Ltmp679:
	.loc	4 0 52                          ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:52
	mov	r12, 64(r1)                     ; 2-byte Folded Spill
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	mov	#16383, r11
	and	604(r1), r11
	mov	62(r1), r10                     ; 2-byte Folded Reload
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	mov	r10, r13
	add	602(r1), r13
.Ltmp680:
	.loc	4 91 77                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	mov	r13, 106(r1)                    ; 2-byte Folded Spill
	mov	#16383, r15
	and	604(r1), r15
	mov	74(r1), r9                      ; 2-byte Folded Reload
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	mov	r9, r12
	add	602(r1), r12
	mov	r12, 108(r1)                    ; 2-byte Folded Spill
	cmp	r9, r12
	mov	r2, 16(r1)                      ; 2-byte Folded Spill
	cmp	r10, r13
	mov	r2, 62(r1)                      ; 2-byte Folded Spill
	cmp	r7, r8
	mov	r2, 8(r1)                       ; 2-byte Folded Spill
.Ltmp681:
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	mov	#1, r12
	mov	6(r1), r13                      ; 2-byte Folded Reload
	bic	r13, r12
	mov	18(r1), r13                     ; 2-byte Folded Reload
	add	r13, r12
.Ltmp682:
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	mov	#1, r13
	mov	22(r1), r10                     ; 2-byte Folded Reload
	bic	r10, r13
	mov	24(r1), r10                     ; 2-byte Folded Reload
	add	r10, r13
	mov	r13, 66(r1)                     ; 2-byte Folded Spill
	mov	40(r1), r13                     ; 2-byte Folded Reload
.Ltmp683:
	.loc	4 87 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r13
.Ltmp684:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	mov	#16383, r10
.Ltmp685:
	.loc	4 91 77 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	604(r1), r10
	.loc	4 91 52 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r13, r10
	mov	r10, 40(r1)                     ; 2-byte Folded Spill
	mov	46(r1), r9                      ; 2-byte Folded Reload
.Ltmp686:
	.loc	4 87 14 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r9
.Ltmp687:
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r15, r9
	mov	50(r1), r15                     ; 2-byte Folded Reload
.Ltmp688:
	.loc	4 87 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r15
.Ltmp689:
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r11, r15
	mov	54(r1), r10                     ; 2-byte Folded Reload
.Ltmp690:
	.loc	4 87 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r10
.Ltmp691:
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r6, r10
	mov	72(r1), r11                     ; 2-byte Folded Reload
.Ltmp692:
	.loc	4 87 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r11
.Ltmp693:
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r5, r11
	mov	78(r1), r13                     ; 2-byte Folded Reload
.Ltmp694:
	.loc	4 87 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:87:14
	and	#16383, r13
.Ltmp695:
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r4, r13
	mov	#1, r7
	mov	10(r1), r8                      ; 2-byte Folded Reload
	bic	r8, r7
	mov	70(r1), r8                      ; 2-byte Folded Reload
	add	r8, r7
	mov	#1, r8
	mov	20(r1), r6                      ; 2-byte Folded Reload
	bic	r6, r8
	mov	68(r1), r6                      ; 2-byte Folded Reload
	add	r6, r8
	mov	r8, 74(r1)                      ; 2-byte Folded Spill
	mov	#1, r8
	mov	28(r1), r6                      ; 2-byte Folded Reload
	bic	r6, r8
	mov	56(r1), r6                      ; 2-byte Folded Reload
	add	r6, r8
	mov	r8, 78(r1)                      ; 2-byte Folded Spill
	mov	#2047, r8
	.loc	4 91 77 is_stmt 0               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:77
	and	602(r1), r8
	mov	102(r1), r6                     ; 2-byte Folded Reload
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	add	r6, r8
	mov	r8, 92(r1)                      ; 2-byte Folded Spill
	cmp	r6, r8
	mov	r2, r6
	mov	#1, r4
	mov	26(r1), r8                      ; 2-byte Folded Reload
	bic	r8, r4
	mov	30(r1), r8                      ; 2-byte Folded Reload
	add	r8, r4
	mov	#1, r8
	mov	12(r1), r5                      ; 2-byte Folded Reload
	bic	r5, r8
	add	r13, r8
	mov	#1, r13
	mov	14(r1), r5                      ; 2-byte Folded Reload
	bic	r5, r13
	add	r11, r13
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
	mov	#1, r5
	mov	8(r1), r13                      ; 2-byte Folded Reload
	bic	r13, r5
	add	r10, r5
	mov	#1, r11
	mov	58(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r11
	add	r15, r11
	mov	#1, r13
	mov	62(r1), r15                     ; 2-byte Folded Reload
	bic	r15, r13
	add	r9, r13
	mov	#1, r10
	mov	16(r1), r15                     ; 2-byte Folded Reload
	bic	r15, r10
	mov	40(r1), r15                     ; 2-byte Folded Reload
	add	r15, r10
.Ltmp696:
	.loc	4 91 79                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:79
	mov	604(r1), r9
.Ltmp697:
	.loc	4 95 14 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r12, r9
	and	#16383, r9
	mov	r9, 612(r1)
	mov	r14, 610(r1)
	mov	32(r1), r14                     ; 2-byte Folded Reload
	and	#16383, r14
	mov	r14, 608(r1)
	mov	44(r1), r14                     ; 2-byte Folded Reload
	mov	r14, 606(r1)
.Ltmp698:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	swpb	r12
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	42(r1), r14                     ; 2-byte Folded Reload
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r14, r12
	cmp	r14, r12
	mov	r2, r14
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r12, 614(r1)
.Ltmp699:
	.loc	4 91 52                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:91:52
	mov	#1, r12
	bic	r6, r12
	mov	80(r1), r15                     ; 2-byte Folded Reload
	add	r15, r12
.Ltmp700:
	.loc	4 94 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	mov	#1, r15
	bic	r14, r15
	mov	34(r1), r14                     ; 2-byte Folded Reload
	add	r14, r15
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r15, r14
	and	#16383, r14
	mov	r14, 616(r1)
.Ltmp701:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	swpb	r15
	mov.b	r15, r15
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	mov	48(r1), r14                     ; 2-byte Folded Reload
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r14, r15
	cmp	r14, r15
	mov	#1, r14
	bic	r2, r14
	mov	52(r1), r9                      ; 2-byte Folded Reload
	add	r9, r14
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r15, 618(r1)
	mov	r14, r15
	and	#16383, r15
	mov	r15, 620(r1)
.Ltmp702:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	76(r1), r15                     ; 2-byte Folded Reload
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r15, r14
	cmp	r15, r14
	mov	#1, r15
	bic	r2, r15
	mov	60(r1), r9                      ; 2-byte Folded Reload
	add	r9, r15
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r14, 622(r1)
	mov	r15, r14
	and	#16383, r14
	mov	r14, 624(r1)
.Ltmp703:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	swpb	r15
	mov.b	r15, r15
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	mov	82(r1), r14                     ; 2-byte Folded Reload
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r14, r15
	cmp	r14, r15
	mov	#1, r14
	bic	r2, r14
	mov	64(r1), r9                      ; 2-byte Folded Reload
	add	r9, r14
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r15, 626(r1)
	mov	r14, r15
	and	#16383, r15
	mov	r15, 628(r1)
.Ltmp704:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	84(r1), r15                     ; 2-byte Folded Reload
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r15, r14
	cmp	r15, r14
	mov	#1, r15
	bic	r2, r15
	mov	66(r1), r9                      ; 2-byte Folded Reload
	add	r9, r15
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r14, 630(r1)
	mov	r15, r14
	and	#16383, r14
	mov	r14, 632(r1)
.Ltmp705:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	swpb	r15
	mov.b	r15, r15
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	mov	88(r1), r14                     ; 2-byte Folded Reload
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r14, r15
	cmp	r14, r15
	mov	#1, r14
	bic	r2, r14
	add	r7, r14
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r15, 634(r1)
	mov	r14, r15
	and	#16383, r15
	mov	r15, 636(r1)
.Ltmp706:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	90(r1), r15                     ; 2-byte Folded Reload
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r15, r14
	cmp	r15, r14
	mov	#1, r15
	bic	r2, r15
	mov	74(r1), r9                      ; 2-byte Folded Reload
	add	r9, r15
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r14, 638(r1)
	mov	r15, r14
	and	#16383, r14
	mov	r14, 640(r1)
.Ltmp707:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	swpb	r15
	mov.b	r15, r15
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	mov	86(r1), r14                     ; 2-byte Folded Reload
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r14, r15
	cmp	r14, r15
	mov	#1, r14
	bic	r2, r14
	mov	78(r1), r9                      ; 2-byte Folded Reload
	add	r9, r14
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r15, 642(r1)
	mov	r14, r15
	and	#16383, r15
	mov	r15, 644(r1)
.Ltmp708:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	100(r1), r15                    ; 2-byte Folded Reload
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r15, r14
	cmp	r15, r14
	mov	#1, r15
	bic	r2, r15
	add	r4, r15
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r14, 646(r1)
	mov	r15, r14
	and	#16383, r14
	mov	r14, 648(r1)
.Ltmp709:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	swpb	r15
	mov.b	r15, r15
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	mov	94(r1), r14                     ; 2-byte Folded Reload
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r14, r15
	cmp	r14, r15
	mov	#1, r14
	bic	r2, r14
	add	r8, r14
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r15, 650(r1)
	mov	r14, r15
	and	#16383, r15
	mov	r15, 652(r1)
.Ltmp710:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	96(r1), r15                     ; 2-byte Folded Reload
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r15, r14
	cmp	r15, r14
	mov	#1, r15
	bic	r2, r15
	mov	102(r1), r9                     ; 2-byte Folded Reload
	add	r9, r15
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r14, 654(r1)
	mov	r15, r14
	and	#16383, r14
	mov	r14, 656(r1)
.Ltmp711:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	swpb	r15
	mov.b	r15, r15
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	mov	98(r1), r14                     ; 2-byte Folded Reload
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r14, r15
	cmp	r14, r15
	mov	#1, r14
	bic	r2, r14
	add	r5, r14
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r15, 658(r1)
	mov	r14, r15
	and	#16383, r15
	mov	r15, 660(r1)
.Ltmp712:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	104(r1), r15                    ; 2-byte Folded Reload
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r15, r14
	cmp	r15, r14
	mov	#1, r15
	bic	r2, r15
	add	r11, r15
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r14, 662(r1)
	mov	r15, r14
	and	#16383, r14
	mov	r14, 664(r1)
.Ltmp713:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	swpb	r15
	mov.b	r15, r15
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	mov	106(r1), r14                    ; 2-byte Folded Reload
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r14, r15
	cmp	r14, r15
	mov	#1, r14
	bic	r2, r14
	add	r13, r14
	.loc	4 95 14                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	mov	r15, 666(r1)
	mov	r14, r13
	and	#16383, r13
	mov	r13, 668(r1)
.Ltmp714:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	108(r1), r13                    ; 2-byte Folded Reload
	.loc	4 94 18 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r13, r14
	cmp	r13, r14
	mov	#1, r13
	bic	r2, r13
	add	r10, r13
.Ltmp715:
	.loc	4 0 18 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:18
	mov	r13, r15
	swpb	r15
	mov.b	r15, r15
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	mov	92(r1), r11                     ; 2-byte Folded Reload
	.loc	4 94 18                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:94:18
	add	r11, r15
	cmp	r11, r15
	mov	r15, 674(r1)
	mov	#1, r15
	bic	r2, r15
	add	r12, r15
	mov	r15, 676(r1)
.Ltmp716:
	.loc	4 95 14 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:95:14
	and	#16383, r13
	mov	r13, 672(r1)
	mov	r14, 670(r1)
.Ltmp717:
	.loc	4 0 14 is_stmt 0                ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:0:14
	mov	36(r1), r10                     ; 2-byte Folded Reload
.Ltmp718:
	.loc	4 99 17 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:99:17
	mov	r10, r12
	mov	38(r1), r9                      ; 2-byte Folded Reload
	mov	r9, r13
	mov	#72, r14
	call	#memcpy
.Ltmp719:
	.file	5 "/home/marian/.hermes/cache/scratch" "w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h" md5 0x758585dcf058aa8ac281948328308fb6
	.loc	5 254 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r9, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp720:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
	mov	r1, r12
	add	#222, r12
.Ltmp721:
	.loc	4 431 10                        ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h:431:10
	mov	r10, r13
	mov	#72, r14
	call	#memcpy
.Ltmp722:
	.loc	5 254 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp723:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp724:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#454, r10
.Ltmp725:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp726:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp727:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#382, r10
.Ltmp728:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp729:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp730:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	mov	r1, r10
	add	#310, r10
.Ltmp731:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp732:
	.loc	5 0 5 is_stmt 0                 ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:0:5
	clr	r11
.Ltmp733:
	.loc	5 255 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp734:
	.loc	5 254 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	clr	308(r1)
	clr	306(r1)
	clr	304(r1)
	clr	302(r1)
	clr	300(r1)
	clr	298(r1)
	clr	296(r1)
	clr	294(r1)
	mov	r1, r12
	add	#294, r12
.Ltmp735:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp736:
	.loc	3 440 5                         ; ./scalar_impl.h:440:5
	mov	0(r1), r12                      ; 2-byte Folded Reload
	add	#8, r12
	mov	r12, 82(r1)                     ; 2-byte Folded Spill
	clr	r7
	clr	r14
	clr	r6
	clr	r12
	clr	r9
	clr	r5
	jmp	.LBB0_102
.Ltmp737:
.LBB0_100:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 5 is_stmt 0                 ; ./scalar_impl.h:0:5
	clr	r11
.Ltmp738:
.LBB0_101:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 458 20 is_stmt 1              ; ./scalar_impl.h:458:20
	mov	102(r1), r13                    ; 2-byte Folded Reload
	add	r13, r5
	mov	106(r1), r13                    ; 2-byte Folded Reload
	bis	r13, r6
.Ltmp739:
	mov	98(r1), r13                     ; 2-byte Folded Reload
	bis	r13, r14
.Ltmp740:
	mov	108(r1), r13                    ; 2-byte Folded Reload
	bis	r13, r7
.Ltmp741:
	bis	r10, r11
.Ltmp742:
	.loc	3 440 26                        ; ./scalar_impl.h:440:26
	inc	r12
.Ltmp743:
	.loc	3 440 5 is_stmt 0               ; ./scalar_impl.h:440:5
	cmp	#18, r12
	jne	.LBB0_102
	br	#.LBB0_185
.Ltmp744:
.LBB0_102:                              ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_107 Depth 2
                                        ;     Child Loop BB0_109 Depth 2
                                        ;     Child Loop BB0_111 Depth 2
                                        ;     Child Loop BB0_113 Depth 2
                                        ;     Child Loop BB0_115 Depth 2
                                        ;     Child Loop BB0_117 Depth 2
                                        ;     Child Loop BB0_119 Depth 2
                                        ;     Child Loop BB0_121 Depth 2
                                        ;     Child Loop BB0_123 Depth 2
                                        ;     Child Loop BB0_125 Depth 2
                                        ;     Child Loop BB0_127 Depth 2
                                        ;     Child Loop BB0_129 Depth 2
                                        ;     Child Loop BB0_131 Depth 2
                                        ;     Child Loop BB0_133 Depth 2
                                        ;     Child Loop BB0_137 Depth 2
                                        ;     Child Loop BB0_143 Depth 2
                                        ;     Child Loop BB0_145 Depth 2
                                        ;     Child Loop BB0_147 Depth 2
                                        ;     Child Loop BB0_149 Depth 2
                                        ;     Child Loop BB0_151 Depth 2
                                        ;     Child Loop BB0_153 Depth 2
                                        ;     Child Loop BB0_155 Depth 2
                                        ;     Child Loop BB0_159 Depth 2
                                        ;     Child Loop BB0_161 Depth 2
                                        ;     Child Loop BB0_163 Depth 2
                                        ;     Child Loop BB0_165 Depth 2
                                        ;     Child Loop BB0_167 Depth 2
                                        ;     Child Loop BB0_169 Depth 2
                                        ;     Child Loop BB0_171 Depth 2
	.loc	3 0 5                           ; ./scalar_impl.h:0:5
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
.Ltmp745:
	.loc	3 441 42 is_stmt 1              ; ./scalar_impl.h:441:42
	add	r12, r12
	add	r12, r12
	mov	r1, r13
	add	#222, r13
	add	r12, r13
.Ltmp746:
	mov	2(r13), r10
	mov	0(r13), r4
.Ltmp747:
	.loc	3 443 9                         ; ./scalar_impl.h:443:9
	cmp	#8, r9
	jge	.LBB0_105
.Ltmp748:
; %bb.103:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 445 17                        ; ./scalar_impl.h:445:17
	cmp	#34, r5
	mov	r11, 104(r1)                    ; 2-byte Folded Spill
.Ltmp749:
	jge	.LBB0_106
.Ltmp750:
; %bb.104:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 17 is_stmt 0                ; ./scalar_impl.h:0:17
	clr	r13
	mov	#30, r15
	clr	r11
.Ltmp751:
	jmp	.LBB0_142
.Ltmp752:
.LBB0_105:                              ;   in Loop: Header=BB0_102 Depth=1
	mov.b	#1, r13
	mov	r5, r12
	mov	#30, r5
.Ltmp753:
	mov	r11, 100(r1)                    ; 2-byte Folded Spill
.Ltmp754:
	mov	r7, 108(r1)                     ; 2-byte Folded Spill
.Ltmp755:
	clr	r7
	mov	r14, 98(r1)                     ; 2-byte Folded Spill
.Ltmp756:
	clr	r14
	mov	r6, 106(r1)                     ; 2-byte Folded Spill
.Ltmp757:
	br	#.LBB0_158
.Ltmp758:
.LBB0_106:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 446 54 is_stmt 1              ; ./scalar_impl.h:446:54
	clrc
	mov.b	r5, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r11
.Ltmp759:
	sub.b	r12, r11
	mov	r1, r12
	add	#158, r12
	add	#8, r12
	sxt	r11
	add	r12, r11
	mov	r10, r12
	swpb	r12
	mov	r4, r13
	swpb	r13
	mov.b	r4, 166(r1)
	mov	r10, 88(r1)                     ; 2-byte Folded Spill
.Ltmp760:
	mov.b	r10, 168(r1)
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
	mov.b	r13, 167(r1)
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
	mov.b	r12, 169(r1)
	clr.b	173(r1)
	clr.b	172(r1)
	clr.b	171(r1)
	clr.b	170(r1)
	clr.b	165(r1)
	clr.b	164(r1)
	clr.b	163(r1)
	clr.b	162(r1)
	clr.b	161(r1)
	clr.b	160(r1)
	clr.b	159(r1)
	clr.b	158(r1)
	mov.b	3(r11), r12
	swpb	r12
	mov.b	2(r11), r13
	bis	r12, r13
	mov.b	r5, r10
	and.b	#7, r10
	mov.b	#15, r12
	bic.b	r10, r12
	clrc
	mov	r13, 108(r1)                    ; 2-byte Folded Spill
	rrc	r13
	cmp.b	#0, r12
	jeq	.LBB0_108
.Ltmp761:
.LBB0_107:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r13
	sub.b	#1, r12
	jne	.LBB0_107
.Ltmp762:
.LBB0_108:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 54 is_stmt 0                ; ./scalar_impl.h:0:54
	mov	r13, 98(r1)                     ; 2-byte Folded Spill
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	mov.b	1(r11), r12
	mov.b	0(r11), r13
	mov	r13, 100(r1)                    ; 2-byte Folded Spill
	mov.b	5(r11), r15
	swpb	r15
	mov.b	4(r11), r13
	bis	r15, r13
	cmp.b	#0, r10
	mov	r13, r8
	mov.b	r10, r15
	jeq	.LBB0_110
.Ltmp763:
.LBB0_109:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r8, r8
	sub.b	#1, r15
	jne	.LBB0_109
.Ltmp764:
.LBB0_110:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 54                          ; ./scalar_impl.h:0:54
	mov	r4, 90(r1)                      ; 2-byte Folded Spill
.Ltmp765:
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	cmp.b	#0, r10
	mov.b	r10, r15
	jeq	.LBB0_112
.Ltmp766:
.LBB0_111:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	108(r1), r4                     ; 2-byte Folded Reload
	add	r4, r4
	mov	r4, 108(r1)                     ; 2-byte Folded Spill
	sub.b	#1, r15
	jne	.LBB0_111
.Ltmp767:
.LBB0_112:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 54                          ; ./scalar_impl.h:0:54
	mov	r12, r4
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	swpb	r4
	mov	100(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r4
	mov.b	r10, r12
	xor.b	#15, r12
	clrc
	mov	r4, 100(r1)                     ; 2-byte Folded Spill
	rrc	r4
	cmp.b	#0, r12
	mov.b	r12, r15
	jeq	.LBB0_114
.Ltmp768:
.LBB0_113:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r4
	sub.b	#1, r15
	jne	.LBB0_113
.Ltmp769:
.LBB0_114:                              ;   in Loop: Header=BB0_102 Depth=1
	clrc
	rrc	r13
	cmp.b	#0, r12
	jeq	.LBB0_116
.Ltmp770:
.LBB0_115:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r13
	sub.b	#1, r12
	jne	.LBB0_115
.Ltmp771:
.LBB0_116:                              ;   in Loop: Header=BB0_102 Depth=1
	mov.b	6(r11), r15
	mov.b	7(r11), r12
	swpb	r12
	bis	r15, r12
.Ltmp772:
	cmp.b	#0, r10
	mov.b	r10, r15
	jeq	.LBB0_118
.Ltmp773:
.LBB0_117:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r12, r12
	sub.b	#1, r15
	jne	.LBB0_117
.Ltmp774:
.LBB0_118:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 54                          ; ./scalar_impl.h:0:54
	mov	r9, 96(r1)                      ; 2-byte Folded Spill
.Ltmp775:
	mov	r9, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	mov	0(r1), r15                      ; 2-byte Folded Reload
	add	r11, r15
	.loc	3 446 0                         ; ./scalar_impl.h:446:0
	mov	98(r1), r9                      ; 2-byte Folded Reload
	bis	r9, r8
	mov	108(r1), r9                     ; 2-byte Folded Reload
	bis	r4, r9
	bis	r7, r9
.Ltmp776:
	bis	r14, r8
.Ltmp777:
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	bis	r13, r12
	.loc	3 446 21                        ; ./scalar_impl.h:446:21
	bis	r6, r12
.Ltmp778:
	.loc	3 446 54                        ; ./scalar_impl.h:446:54
	cmp.b	#0, r10
	mov	100(r1), r13                    ; 2-byte Folded Reload
	jeq	.LBB0_120
.Ltmp779:
.LBB0_119:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r13, r13
	sub.b	#1, r10
	jne	.LBB0_119
.Ltmp780:
.LBB0_120:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 446 21                        ; ./scalar_impl.h:446:21
	mov	104(r1), r14                    ; 2-byte Folded Reload
	bis	r14, r13
.Ltmp781:
	.loc	3 447 27 is_stmt 1              ; ./scalar_impl.h:447:27
	mov	r13, 0(r15)
	mov	r12, 6(r15)
	mov	r8, 4(r15)
	mov	r9, 2(r15)
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	mov.b	#64, r15
	sub.b	r5, r15
	mov	90(r1), r12                     ; 2-byte Folded Reload
.Ltmp782:
	mov.b	r12, 142(r1)
	mov	88(r1), r12                     ; 2-byte Folded Reload
	mov.b	r12, 144(r1)
	mov	102(r1), r12                    ; 2-byte Folded Reload
	mov.b	r12, 143(r1)
	mov	106(r1), r12                    ; 2-byte Folded Reload
	mov.b	r12, 145(r1)
	clrc
	mov.b	r15, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	mov	r1, r14
	add	#142, r14
	add	r12, r14
.Ltmp783:
	.loc	3 443 21                        ; ./scalar_impl.h:443:21
	cmp	#34, r5
	mov	r2, 108(r1)                     ; 2-byte Folded Spill
.Ltmp784:
	.loc	3 448 19                        ; ./scalar_impl.h:448:19
	clr.b	157(r1)
	clr.b	156(r1)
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
	mov.b	5(r14), r12
	swpb	r12
	mov.b	4(r14), r9
	bis	r12, r9
	mov.b	1(r14), r4
	mov.b	0(r14), r12
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
	and.b	#7, r15
	mov.b	#15, r12
	bic.b	r15, r12
	mov	r9, r10
	add	r9, r9
	cmp.b	#0, r12
	jeq	.LBB0_122
.Ltmp785:
.LBB0_121:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r9, r9
	sub.b	#1, r12
	jne	.LBB0_121
.Ltmp786:
.LBB0_122:                              ;   in Loop: Header=BB0_102 Depth=1
	mov.b	7(r14), r13
	mov.b	6(r14), r8
	mov.b	2(r14), r12
	mov.b	3(r14), r14
	swpb	r14
	bis	r12, r14
	mov.b	r15, r7
	xor.b	#15, r7
	mov	r14, r6
	add	r14, r14
	cmp.b	#0, r7
	mov.b	r7, r12
	jeq	.LBB0_124
.Ltmp787:
.LBB0_123:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r14, r14
	sub.b	#1, r12
	jne	.LBB0_123
.Ltmp788:
.LBB0_124:                              ;   in Loop: Header=BB0_102 Depth=1
	swpb	r13
	bis	r8, r13
	mov	r13, 92(r1)                     ; 2-byte Folded Spill
	mov	r13, r8
	add	r8, r8
	cmp.b	#0, r7
	jeq	.LBB0_126
.Ltmp789:
.LBB0_125:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r8, r8
	sub.b	#1, r7
	jne	.LBB0_125
.Ltmp790:
.LBB0_126:                              ;   in Loop: Header=BB0_102 Depth=1
	cmp.b	#0, r15
	mov.b	r15, r7
	jeq	.LBB0_128
.Ltmp791:
.LBB0_127:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r10
	sub.b	#1, r7
	jne	.LBB0_127
.Ltmp792:
.LBB0_128:                              ;   in Loop: Header=BB0_102 Depth=1
	cmp.b	#0, r15
	mov.b	r15, r7
	jeq	.LBB0_130
.Ltmp793:
.LBB0_129:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r6
	sub.b	#1, r7
	jne	.LBB0_129
.Ltmp794:
.LBB0_130:                              ;   in Loop: Header=BB0_102 Depth=1
	swpb	r4
	mov	106(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r4
.Ltmp795:
	cmp.b	#0, r15
	mov.b	r15, r13
	jeq	.LBB0_132
.Ltmp796:
.LBB0_131:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r4
	sub.b	#1, r13
	jne	.LBB0_131
.Ltmp797:
.LBB0_132:                              ;   in Loop: Header=BB0_102 Depth=1
	cmp.b	#0, r15
	mov	r10, r7
	jeq	.LBB0_134
.Ltmp798:
.LBB0_133:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	mov	92(r1), r12                     ; 2-byte Folded Reload
	rrc	r12
	mov	r12, 92(r1)                     ; 2-byte Folded Spill
	sub.b	#1, r15
	jne	.LBB0_133
.Ltmp799:
.LBB0_134:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	mov	108(r1), r12                    ; 2-byte Folded Reload
	rra	r12
	mov	#1, r13
	bic	r12, r13
	bis	r8, r7
.Ltmp800:
	mov	r6, r10
	bis	r9, r10
.Ltmp801:
	bis	r14, r4
.Ltmp802:
	mov	96(r1), r12                     ; 2-byte Folded Reload
.Ltmp803:
	.loc	3 447 23 is_stmt 1              ; ./scalar_impl.h:447:23
	mov	r12, r8
	inc	r8
.Ltmp804:
	.loc	3 449 22                        ; ./scalar_impl.h:449:22
	mov	r5, r15
	add	#-34, r15
.Ltmp805:
	.loc	3 443 9                         ; ./scalar_impl.h:443:9
	cmp	#7, r12
	jeq	.LBB0_184
.Ltmp806:
; %bb.135:                              ;   in Loop: Header=BB0_102 Depth=1
	cmp	#34, r5
	mov	92(r1), r14                     ; 2-byte Folded Reload
	jeq	.LBB0_183
.Ltmp807:
; %bb.136:                              ;   in Loop: Header=BB0_102 Depth=1
	mov	82(r1), r12                     ; 2-byte Folded Reload
	add	r12, r11
.Ltmp808:
.LBB0_137:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	.loc	3 445 17                        ; ./scalar_impl.h:445:17
	cmp	#64, r15
	jl	.LBB0_141
.Ltmp809:
; %bb.138:                              ;   in Loop: Header=BB0_137 Depth=2
	.loc	3 447 27                        ; ./scalar_impl.h:447:27
	mov	r4, 0(r11)
	mov	r10, 2(r11)
	mov	r7, 4(r11)
	mov	r14, 6(r11)
.Ltmp810:
	.loc	3 443 21                        ; ./scalar_impl.h:443:21
	cmp	#64, r15
	mov	r2, r12
	rra	r12
	mov	#1, r13
	bic	r12, r13
	clr	r12
.Ltmp811:
	.loc	3 449 22                        ; ./scalar_impl.h:449:22
	mov	r15, r5
	add	#-64, r5
.Ltmp812:
	.loc	3 447 23                        ; ./scalar_impl.h:447:23
	mov	r8, r9
	inc	r9
.Ltmp813:
	.loc	3 443 9                         ; ./scalar_impl.h:443:9
	cmp	#64, r15
	jeq	.LBB0_140
.Ltmp814:
; %bb.139:                              ;   in Loop: Header=BB0_137 Depth=2
	add	#8, r11
	cmp	#7, r8
	mov	r5, r15
	mov	r9, r8
	jl	.LBB0_137
.Ltmp815:
.LBB0_140:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 9 is_stmt 0                 ; ./scalar_impl.h:0:9
	clr	r15
	mov	r15, 100(r1)                    ; 2-byte Folded Spill
	mov	r15, 108(r1)                    ; 2-byte Folded Spill
	mov	r15, 98(r1)                     ; 2-byte Folded Spill
	mov	r15, 106(r1)                    ; 2-byte Folded Spill
	jmp	.LBB0_158
.Ltmp816:
.LBB0_141:                              ;   in Loop: Header=BB0_102 Depth=1
	clr	r12
	mov	r12, 104(r1)                    ; 2-byte Folded Spill
	mov	r7, r13
	clr	r7
.Ltmp817:
	mov	r14, r11
	clr	r14
.Ltmp818:
	clr	r6
	mov	r8, r9
	clr	r5
.Ltmp819:
.LBB0_142:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 453 26 is_stmt 1              ; ./scalar_impl.h:453:26
	mov.b	r4, 134(r1)
	mov.b	r10, 136(r1)
	mov	r4, 90(r1)                      ; 2-byte Folded Spill
.Ltmp820:
	mov	r4, r12
	swpb	r12
	mov.b	r12, 135(r1)
	mov.b	r13, 138(r1)
	mov	r10, 88(r1)                     ; 2-byte Folded Spill
.Ltmp821:
	mov	r10, r12
	swpb	r12
	mov.b	r12, 137(r1)
	mov.b	r11, 140(r1)
	mov	r13, 96(r1)                     ; 2-byte Folded Spill
	mov	r13, r12
	swpb	r12
	mov.b	r12, 139(r1)
	mov	r11, 92(r1)                     ; 2-byte Folded Spill
	mov	r11, r12
	swpb	r12
	mov.b	r12, 141(r1)
.Ltmp822:
	clrc
	mov.b	r5, r12
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r13
	clr.b	r8
	sub.b	r12, r8
	mov	r1, r12
	add	#126, r12
	add	#8, r12
	sxt	r8
	add	r12, r8
	clr.b	133(r1)
	clr.b	132(r1)
	clr.b	131(r1)
	clr.b	130(r1)
	clr.b	129(r1)
	clr.b	128(r1)
	clr.b	127(r1)
	clr.b	126(r1)
	mov.b	3(r8), r12
	swpb	r12
	mov.b	2(r8), r10
	bis	r12, r10
	mov	r5, 102(r1)                     ; 2-byte Folded Spill
	mov.b	r5, r12
	and.b	#7, r12
	mov.b	#15, r11
	bic.b	r12, r11
	clrc
	mov	r10, 108(r1)                    ; 2-byte Folded Spill
	rrc	r10
	cmp.b	#0, r11
	jeq	.LBB0_144
.Ltmp823:
.LBB0_143:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r10
	sub.b	#1, r11
	jne	.LBB0_143
.Ltmp824:
.LBB0_144:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 26 is_stmt 0                ; ./scalar_impl.h:0:26
	mov	r10, 86(r1)                     ; 2-byte Folded Spill
	.loc	3 453 26                        ; ./scalar_impl.h:453:26
	mov.b	7(r8), r11
	mov	r11, 106(r1)                    ; 2-byte Folded Spill
	mov.b	6(r8), r11
	mov	r11, 84(r1)                     ; 2-byte Folded Spill
	mov.b	1(r8), r4
	mov.b	0(r8), r11
	mov	r11, 100(r1)                    ; 2-byte Folded Spill
	mov.b	4(r8), r11
	mov.b	5(r8), r5
	swpb	r5
	bis	r11, r5
	mov.b	r12, r10
	xor.b	#15, r10
	clrc
	mov	r5, r8
	rrc	r8
	cmp.b	#0, r10
	mov.b	r10, r11
	jeq	.LBB0_146
.Ltmp825:
.LBB0_145:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r8
	sub.b	#1, r11
	jne	.LBB0_145
.Ltmp826:
.LBB0_146:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 26                          ; ./scalar_impl.h:0:26
	mov	r4, r11
	.loc	3 453 26                        ; ./scalar_impl.h:453:26
	swpb	r11
	mov	100(r1), r4                     ; 2-byte Folded Reload
	bis	r4, r11
	clrc
	mov	r11, 100(r1)                    ; 2-byte Folded Spill
	mov	r11, r4
	rrc	r4
	cmp.b	#0, r10
	jeq	.LBB0_148
.Ltmp827:
.LBB0_147:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r4
	sub.b	#1, r10
	jne	.LBB0_147
.Ltmp828:
.LBB0_148:                              ;   in Loop: Header=BB0_102 Depth=1
	cmp.b	#0, r12
	mov.b	r12, r11
	jeq	.LBB0_150
.Ltmp829:
.LBB0_149:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	108(r1), r10                    ; 2-byte Folded Reload
	add	r10, r10
	mov	r10, 108(r1)                    ; 2-byte Folded Spill
	sub.b	#1, r11
	jne	.LBB0_149
.Ltmp830:
.LBB0_150:                              ;   in Loop: Header=BB0_102 Depth=1
	cmp.b	#0, r12
	mov.b	r12, r11
	mov	88(r1), r10                     ; 2-byte Folded Reload
	jeq	.LBB0_152
.Ltmp831:
.LBB0_151:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r5, r5
	sub.b	#1, r11
	jne	.LBB0_151
.Ltmp832:
.LBB0_152:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 26                          ; ./scalar_impl.h:0:26
	mov	r5, 98(r1)                      ; 2-byte Folded Spill
	mov	106(r1), r5                     ; 2-byte Folded Reload
	.loc	3 453 26                        ; ./scalar_impl.h:453:26
	swpb	r5
	mov	84(r1), r11                     ; 2-byte Folded Reload
	bis	r11, r5
	cmp.b	#0, r12
	mov.b	r12, r11
	jeq	.LBB0_154
.Ltmp833:
.LBB0_153:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r5, r5
	sub.b	#1, r11
	jne	.LBB0_153
.Ltmp834:
.LBB0_154:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 26                          ; ./scalar_impl.h:0:26
	mov	r5, 106(r1)                     ; 2-byte Folded Spill
	.loc	3 453 26                        ; ./scalar_impl.h:453:26
	cmp.b	#0, r12
	mov	100(r1), r5                     ; 2-byte Folded Reload
	jeq	.LBB0_156
.Ltmp835:
.LBB0_155:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r5, r5
	sub.b	#1, r12
	jne	.LBB0_155
.Ltmp836:
.LBB0_156:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 26                          ; ./scalar_impl.h:0:26
	mov	102(r1), r11                    ; 2-byte Folded Reload
	add	r15, r11
.Ltmp837:
	mov	108(r1), r12                    ; 2-byte Folded Reload
	.loc	3 453 0                         ; ./scalar_impl.h:453:0
	bis	r4, r12
	mov	98(r1), r15                     ; 2-byte Folded Reload
	mov	86(r1), r4                      ; 2-byte Folded Reload
	bis	r4, r15
	mov	106(r1), r4                     ; 2-byte Folded Reload
	bis	r8, r4
	.loc	3 453 21                        ; ./scalar_impl.h:453:21
	bis	r6, r4
.Ltmp838:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	r4, 106(r1)                     ; 2-byte Folded Spill
.Ltmp839:
	.loc	3 453 21                        ; ./scalar_impl.h:453:21
	bis	r14, r15
.Ltmp840:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	r15, 98(r1)                     ; 2-byte Folded Spill
.Ltmp841:
	.loc	3 453 21                        ; ./scalar_impl.h:453:21
	bis	r7, r12
.Ltmp842:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	r12, 108(r1)                    ; 2-byte Folded Spill
.Ltmp843:
	.loc	3 453 21                        ; ./scalar_impl.h:453:21
	mov	104(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r5
.Ltmp844:
	.loc	3 0 21                          ; ./scalar_impl.h:0:21
	mov	r5, 100(r1)                     ; 2-byte Folded Spill
.Ltmp845:
	mov	r11, r12
.Ltmp846:
	clr	r5
.Ltmp847:
	mov	90(r1), r4                      ; 2-byte Folded Reload
.Ltmp848:
	mov	96(r1), r7                      ; 2-byte Folded Reload
.Ltmp849:
.LBB0_157:                              ;   in Loop: Header=BB0_102 Depth=1
	mov	92(r1), r14                     ; 2-byte Folded Reload
.Ltmp850:
.LBB0_158:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 458 20 is_stmt 1              ; ./scalar_impl.h:458:20
	clrc
	mov	r12, r8
	rrc.b	r12
	rra.b	r12
	rra.b	r12
	and.b	#7, r12
	clr.b	r6
	sub.b	r12, r6
	mov	r9, 96(r1)                      ; 2-byte Folded Spill
	.loc	3 458 15 is_stmt 0              ; ./scalar_impl.h:458:15
	cmp	#8, r9
	mov	r2, r15
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	mov.b	r4, 118(r1)
	mov.b	r10, 120(r1)
	swpb	r4
	mov.b	r4, 119(r1)
	mov.b	r7, 122(r1)
	swpb	r10
	mov.b	r10, 121(r1)
	mov.b	r14, 124(r1)
	swpb	r7
	mov.b	r7, 123(r1)
	swpb	r14
	mov.b	r14, 125(r1)
	mov	r1, r12
	add	#110, r12
	add	#8, r12
	sxt	r6
	add	r12, r6
	clr.b	117(r1)
	clr.b	116(r1)
	clr.b	115(r1)
	clr.b	114(r1)
	clr.b	113(r1)
	clr.b	112(r1)
	clr.b	111(r1)
	clr.b	110(r1)
	mov.b	5(r6), r14
	mov.b	4(r6), r12
	mov	r12, 92(r1)                     ; 2-byte Folded Spill
	mov.b	1(r6), r11
	mov.b	0(r6), r10
	mov.b	3(r6), r12
	swpb	r12
	mov.b	2(r6), r7
	bis	r12, r7
	mov	r8, 102(r1)                     ; 2-byte Folded Spill
	mov.b	r8, r9
	and.b	#7, r9
	mov.b	#15, r4
	bic.b	r9, r4
	clrc
	mov	r7, r12
	rrc	r12
	cmp.b	#0, r4
	jeq	.LBB0_160
.Ltmp851:
.LBB0_159:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r12
	sub.b	#1, r4
	jne	.LBB0_159
.Ltmp852:
.LBB0_160:                              ;   in Loop: Header=BB0_102 Depth=1
	swpb	r11
	bis	r10, r11
	mov	r11, r4
	mov.b	r9, r11
	xor.b	#15, r11
	clrc
	mov	r4, 104(r1)                     ; 2-byte Folded Spill
	rrc	r4
	cmp.b	#0, r11
	mov.b	r11, r10
	jeq	.LBB0_162
.Ltmp853:
.LBB0_161:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r4
	sub.b	#1, r10
	jne	.LBB0_161
.Ltmp854:
.LBB0_162:                              ;   in Loop: Header=BB0_102 Depth=1
	swpb	r14
	mov	92(r1), r10                     ; 2-byte Folded Reload
	bis	r10, r14
	clrc
	mov	r14, r8
	rrc	r8
	cmp.b	#0, r11
	jeq	.LBB0_164
.Ltmp855:
.LBB0_163:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	clrc
	rrc	r8
	sub.b	#1, r11
	jne	.LBB0_163
.Ltmp856:
.LBB0_164:                              ;   in Loop: Header=BB0_102 Depth=1
	mov.b	6(r6), r11
	mov.b	7(r6), r6
	swpb	r6
	bis	r11, r6
	cmp.b	#0, r9
	mov.b	r9, r11
	jeq	.LBB0_166
.Ltmp857:
.LBB0_165:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r6, r6
	sub.b	#1, r11
	jne	.LBB0_165
.Ltmp858:
.LBB0_166:                              ;   in Loop: Header=BB0_102 Depth=1
	cmp.b	#0, r9
	mov.b	r9, r11
	jeq	.LBB0_168
.Ltmp859:
.LBB0_167:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r14, r14
	sub.b	#1, r11
	jne	.LBB0_167
.Ltmp860:
.LBB0_168:                              ;   in Loop: Header=BB0_102 Depth=1
	cmp.b	#0, r9
	mov.b	r9, r11
	jeq	.LBB0_170
.Ltmp861:
.LBB0_169:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r7, r7
	sub.b	#1, r11
	jne	.LBB0_169
.Ltmp862:
.LBB0_170:                              ;   in Loop: Header=BB0_102 Depth=1
	cmp.b	#0, r9
	mov	104(r1), r11                    ; 2-byte Folded Reload
	jeq	.LBB0_172
.Ltmp863:
.LBB0_171:                              ;   Parent Loop BB0_102 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	r11, r11
	sub.b	#1, r9
	jne	.LBB0_171
.Ltmp864:
.LBB0_172:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 458 0                         ; ./scalar_impl.h:458:0
	rra	r15
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	and.b	r13, r15
	tst	r15
	jne	.LBB0_174
.Ltmp865:
; %bb.173:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r5
.Ltmp866:
.LBB0_174:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r15
	mov	96(r1), r9                      ; 2-byte Folded Reload
	jne	.LBB0_179
.Ltmp867:
; %bb.175:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r7
	mov	100(r1), r10                    ; 2-byte Folded Reload
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r15
	jeq	.LBB0_180
.Ltmp868:
.LBB0_176:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	bis	r12, r14
	mov	94(r1), r12                     ; 2-byte Folded Reload
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r15
	jeq	.LBB0_181
.Ltmp869:
.LBB0_177:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	bis	r8, r6
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r15
	jeq	.LBB0_178
	br	#.LBB0_101
.Ltmp870:
.LBB0_178:                              ;   in Loop: Header=BB0_102 Depth=1
	br	#.LBB0_100
.Ltmp871:
.LBB0_179:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	bis	r4, r7
	mov	100(r1), r10                    ; 2-byte Folded Reload
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r15
	jne	.LBB0_176
.Ltmp872:
.LBB0_180:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r14
	mov	94(r1), r12                     ; 2-byte Folded Reload
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r15
	jne	.LBB0_177
.Ltmp873:
.LBB0_181:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	clr	r6
	.loc	3 458 20                        ; ./scalar_impl.h:458:20
	tst	r15
	jeq	.LBB0_182
	br	#.LBB0_101
.Ltmp874:
.LBB0_182:                              ;   in Loop: Header=BB0_102 Depth=1
	br	#.LBB0_100
.Ltmp875:
.LBB0_183:                              ;   in Loop: Header=BB0_102 Depth=1
	.loc	3 0 20                          ; ./scalar_impl.h:0:20
	mov	r8, r9
	mov	r15, r5
	clr	r12
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	mov	r12, 108(r1)                    ; 2-byte Folded Spill
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
	jmp	.LBB0_158
.Ltmp876:
.LBB0_184:                              ;   in Loop: Header=BB0_102 Depth=1
	mov	r8, r9
	mov	r15, r5
	clr	r12
	mov	r12, 100(r1)                    ; 2-byte Folded Spill
	mov	r12, 108(r1)                    ; 2-byte Folded Spill
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
	jmp	.LBB0_157
.Ltmp877:
.LBB0_185:
	.loc	3 463 19 is_stmt 1              ; ./scalar_impl.h:463:19
	and	#511, r11
.Ltmp878:
	.loc	3 0 19 is_stmt 0                ; ./scalar_impl.h:0:19
	mov	0(r1), r12                      ; 2-byte Folded Reload
.Ltmp879:
	.loc	3 463 13                        ; ./scalar_impl.h:463:13
	mov	r11, 64(r12)
	clr	70(r12)
	clr	68(r12)
	clr	66(r12)
.Ltmp880:
	.loc	3 0 13                          ; ./scalar_impl.h:0:13
	mov	r1, r10
	add	#222, r10
.Ltmp881:
	.loc	5 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
.Ltmp882:
	call	#memset
.Ltmp883:
	.loc	5 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp884:
	.loc	0 2 77 epilogue_begin           ; probe_inv.c:2:77
	add	#678, r1
	.cfi_def_cfa_offset 16
	pop	r10
	.cfi_def_cfa_offset 14
	pop	r9
.Ltmp885:
	.cfi_def_cfa_offset 12
	pop	r8
	.cfi_def_cfa_offset 10
	pop	r7
.Ltmp886:
	.cfi_def_cfa_offset 8
	pop	r6
.Ltmp887:
	.cfi_def_cfa_offset 6
	pop	r5
.Ltmp888:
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
.Ltmp889:
.Lfunc_end0:
	.size	w_inv, .Lfunc_end0-w_inv
	.cfi_endproc
	.file	6 "." "scalar.h" md5 0x93a053d04133359dbe489208be79ef5f
	.file	7 "/usr/lib/llvm-18/lib/clang/18/include" "__stddef_size_t.h" md5 0x2c44e821a2b1951cde2eb0fb2e656867
                                        ; -- End function
	.type	p521_const_modinfo_scalar,@object ; @p521_const_modinfo_scalar
	.section	.rodata,"a",@progbits
	.p2align	1, 0x0
