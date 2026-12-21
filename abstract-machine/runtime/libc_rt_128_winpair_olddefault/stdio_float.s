	.text
	.file	"stdio_float.c"
	.globl	vsa_emit_float                  # -- Begin function vsa_emit_float
	.p2align	2
	.type	vsa_emit_float,@function
vsa_emit_float:                         # @vsa_emit_float
# %bb.0:
	win 1
	.globl vsa_emit_float$win
vsa_emit_float$win:
	lui r8, 524032 | lui r9, 524800
	addi r10, r8, 0 | addi r8, r0, -69
	addi r9, r9, -1 | sw r1, -4(r30)
	sw r2, -8(r30) | sw r3, -12(r30)
	sw r4, -16(r30) | sw r5, -20(r30)
	addi r17, r25, 0 | addi r22, r0, 0
	add r9, r10, r9 | addi r14, r30, -1424
	addi r16, r24, 0 | add r20, r28, r8
	addi r8, r0, 223 | and r9, r27, r9
	and r8, r28, r8 | lw r19, 8(r17)
	addi r21, r0, 45 | addi r23, r0, 1
	blt r27, r22, .LBB0_4
# %bb.1:
	lbu r11, 0(r17) | addi r12, r0, 2
	and r12, r11, r12 | addi r22, r0, 0
	addi r21, r0, 43 | addi r23, r0, 1
	bne r12, r22, .LBB0_4
# %bb.2:
	addi r12, r0, 4 | addi r23, r0, 0
	and r11, r11, r12 | addi r22, r0, 1
	addi r21, r23, 0 | beq r11, r23, .LBB0_4
# %bb.3:
	addi r21, r0, 32 | addi r22, r0, 0
	addi r23, r0, 1
.LBB0_4:
	addi r11, r0, -1 | addi r12, r0, 0
	xor r11, r27, r11
	and r11, r11, r10
	bne r11, r12, .LBB0_46
# %bb.5:
	auipc_hi r11, .L.str | addi r8, r0, 255
	addi_lo r11, r11, .L.str | and r8, r20, r8
	auipc_hi r10, .L.str.1 | auipc_hi r12, .L.str.2 | pcmp.i p1, r8, 3, ltu
	addi_lo r10, r10, .L.str.1 | addi_lo r12, r12, .L.str.2 | pcmp.i p2, r8, 3, ltu
	psel r10, r11, r10, p1 | auipc_hi r11, .L.str.3 | or r9, r26, r9
	addi_lo r11, r11, .L.str.3 | pcmp.i p3, r9, 0, eq
	psel r8, r12, r11, p2 | addi r12, r0, 1 | addi r11, r0, 0
	psel r9, r8, r10, p3 | lw r8, 4(r17) | addi r10, r0, -3
	add r10, r8, r10 | pcmp.i p4, r8, 4, lt
	psel r8, r10, r11, !p4 | lbu r10, 0(r17)
	and r10, r10, r12
	bne r10, r11, .LBB0_14
# %bb.6:
	addi r10, r0, 0
	beq r8, r10, .LBB0_14
# %bb.7:
	addi r11, r0, 0 | addi r10, r8, 0
.LBB0_8:                                # =>This Inner Loop Header: Depth=1
	addi r13, r10, 0 | addi r18, r0, 0
	addi r12, r11, 0 | sub r11, r13, r18
	addi r10, r0, -1 | sltiu r11, r11, 1
	lw r19, 12(r16) | add r10, r13, r10
	sub r11, r12, r11 | beq r19, r18, .LBB0_10
# %bb.9:                                #   in Loop: Header=BB0_8 Depth=1
	lui r18, 65536 | addi r19, r0, 32
	addi r18, r18, 0
	sb r19, 0(r18) | jal r0, .LBB0_13
.LBB0_10:                               #   in Loop: Header=BB0_8 Depth=1
	lw r18, 0(r16) | addi r19, r0, 0
	beq r18, r19, .LBB0_13
# %bb.11:                               #   in Loop: Header=BB0_8 Depth=1
	lw r19, 8(r16) | lw r20, 4(r16)
	bgeu r19, r20, .LBB0_13
# %bb.12:                               #   in Loop: Header=BB0_8 Depth=1
	add r18, r18, r19 | addi r19, r0, 32
	sb r19, 0(r18)
.LBB0_13:                               #   in Loop: Header=BB0_8 Depth=1
	lw r18, 8(r16) | addi r19, r0, 1 | pcmp.i p1, r12, 0, eq
	add r18, r18, r19 | sltu r13, r19, r13
	sw r18, 8(r16) | addi r18, r0, 0
	sub r20, r12, r18
	sltu r20, r0, r20
	psel r12, r13, r20, p1
	and r12, r12, r19
	bne r12, r18, .LBB0_8
.LBB0_14:
	addi r10, r0, 0
	bne r22, r10, .LBB0_21
# %bb.15:
	lw r10, 12(r16) | addi r11, r0, 0
	beq r10, r11, .LBB0_17
# %bb.16:
	lui r10, 65536
	addi r10, r10, 0
	sb r21, 0(r10) | jal r0, .LBB0_20
.LBB0_46:
	addi r11, r0, 20 | addi r12, r0, 2047
	srl r11, r27, r11 | addi r13, r0, 0
	and r12, r11, r12 | or r11, r26, r9
	bne r11, r13, .LBB0_49
# %bb.47:
	addi r11, r0, 0
	bne r12, r11, .LBB0_49
# %bb.48:
	addi r9, r0, 48
	sb r9, -1412(r30) | addi r9, r0, 1
	sw r9, -580(r30) | jal r0, .LBB0_115
.LBB0_49:
	lui r11, 524800 | add r10, r10, r9 | pcmp.i p2, r12, 0, eq
	addi r11, r11, 0 | pcmp.i p1, r12, 0, eq
	add r13, r10, r11 | addi r10, r0, -1075
	psel r18, r9, r13, p2 | lui r9, 16 | add r11, r12, r10
	addi r9, r9, -1 | addi r10, r0, -1074
	psel r10, r10, r11, p1 | bltu r9, r18, .LBB0_57
# %bb.50:
	addi r24, r0, 24 | addi r9, r0, 8
	lui r13, 1 | srl r24, r26, r24
	sll r9, r18, r9 | addi r13, r13, -256
	and r13, r9, r13
	or r13, r13, r24 | addi r24, r0, 16
	bltu r18, r24, .LBB0_51
	jal r0, .LBB0_58
.LBB0_51:
	addi r9, r0, 0
	bne r13, r9, .LBB0_59
# %bb.52:
	addi r9, r0, 12 | lui r13, 1
	srl r9, r26, r9 | addi r13, r13, -1
	and r13, r9, r13 | addi r9, r0, 0
.LBB0_53:
	addi r18, r0, 0
	beq r13, r18, .LBB0_55
# %bb.54:
	addi r24, r0, 2 | addi r18, r0, 1
	add r18, r9, r18 | sll r9, r9, r24
	addi r24, r30, -564
	add r9, r24, r9
	sw r13, 0(r9) | addi r9, r18, 0
.LBB0_55:
	lui r13, 1 | addi r18, r0, 1
	addi r13, r13, -1
	and r13, r26, r13 | blt r9, r18, .LBB0_63
# %bb.56:                               # %.preheader28
	addi r18, r30, -564 | addi r24, r9, 0
.LBB0_62:                               # =>This Inner Loop Header: Depth=1
	lw r25, 0(r18) | addi r26, r0, 12
	sll r25, r25, r26 | addi r26, r0, 18
	add r25, r25, r13 | lui r13, 274878
	addi r13, r13, -381
	mulhu r13, r25, r13
	srl r13, r13, r26 | lui r26, 244
	addi r26, r26, 576
	mul r26, r13, r26
	sub r25, r25, r26
	sw r25, 0(r18) | addi r25, r0, -1
	add r24, r24, r25 | addi r25, r0, 4
	add r18, r18, r25 | addi r25, r0, 0
	beq r24, r25, .LBB0_63
	jal r0, .LBB0_62
.LBB0_63:
	addi r18, r0, 0
	beq r13, r18, .LBB0_65
# %bb.64:
	addi r24, r0, 2 | addi r18, r0, 1
	add r18, r9, r18 | sll r9, r9, r24
	addi r24, r30, -564
	add r9, r24, r9
	sw r13, 0(r9) | addi r9, r18, 0
	jal r0, .LBB0_67
.LBB0_57:
	addi r9, r0, 8 | lui r13, 1
	sll r9, r18, r9 | addi r13, r13, -256
	addi r18, r0, 24 | and r13, r9, r13
	srl r18, r26, r18
	or r13, r13, r18
.LBB0_58:
	lui r18, 524287
	addi r18, r18, 0
	and r9, r9, r18
	or r18, r13, r9 | lui r9, 274878
	addi r9, r9, -381 | addi r13, r0, 18
	mulhu r9, r18, r9
	srl r13, r9, r13 | lui r9, 244
	addi r24, r9, 576
	mul r9, r13, r24
	sub r9, r18, r9
	sw r9, -564(r30) | addi r9, r0, 1
	bltu r18, r24, .LBB0_60
.LBB0_59:
	addi r24, r0, 2 | addi r18, r0, 1
	add r18, r9, r18 | sll r9, r9, r24
	addi r24, r30, -564
	add r9, r24, r9
	sw r13, 0(r9) | addi r9, r18, 0
.LBB0_60:
	addi r13, r0, 12 | lui r18, 1
	srl r13, r26, r13 | addi r18, r18, -1
	and r13, r13, r18 | addi r18, r30, -564
	addi r24, r9, 0
.LBB0_61:                               # =>This Inner Loop Header: Depth=1
	lw r25, 0(r18) | addi r27, r0, 12
	sll r25, r25, r27 | addi r27, r0, 18
	add r25, r25, r13 | lui r13, 274878
	addi r13, r13, -381
	mulhu r13, r25, r13
	srl r13, r13, r27 | lui r27, 244
	addi r27, r27, 576
	mul r27, r13, r27
	sub r25, r25, r27
	sw r25, 0(r18) | addi r25, r0, -1
	add r24, r24, r25 | addi r25, r0, 4
	add r18, r18, r25 | addi r25, r0, 0
	beq r24, r25, .LBB0_53
	jal r0, .LBB0_61
.LBB0_65:
	addi r13, r0, 0
	bne r9, r13, .LBB0_67
# %bb.66:
	addi r9, r0, 0
	sw r9, -564(r30) | addi r9, r0, 1
.LBB0_67:
	addi r13, r0, 0
	blt r10, r13, .LBB0_84
# %bb.68:
	addi r10, r0, 1087
	bltu r12, r10, .LBB0_75
	jal r0, .LBB0_69
.LBB0_75:
	addi r12, r0, 1 | addi r10, r0, 0
	blt r11, r12, .LBB0_80
# %bb.76:
	addi r12, r0, 1
	blt r9, r12, .LBB0_80
# %bb.77:                               # %.preheader19
	addi r12, r0, 0 | addi r10, r30, -564
	addi r18, r9, 0
.LBB0_78:                               # =>This Inner Loop Header: Depth=1
	lw r13, 0(r10) | addi r24, r0, 18
	sll r13, r13, r11
	add r13, r13, r12 | lui r12, 274878
	addi r12, r12, -381
	mulhu r12, r13, r12
	srl r12, r12, r24 | lui r24, 244
	addi r24, r24, 576
	mul r24, r12, r24
	sub r24, r13, r24
	sw r24, 0(r10) | addi r24, r0, -1
	add r18, r18, r24 | addi r24, r0, 4
	add r10, r10, r24 | addi r24, r0, 0
	beq r18, r24, .LBB0_79
	jal r0, .LBB0_78
.LBB0_79:
	lui r11, 244 | addi r10, r0, 0
	addi r11, r11, 576
	bltu r13, r11, .LBB0_80
	jal r0, .LBB0_102
.LBB0_73:                               #   in Loop: Header=BB0_69 Depth=1
	addi r13, r0, 2 | addi r12, r0, 1
	add r12, r9, r12 | sll r9, r9, r13
	addi r13, r30, -564
	add r9, r13, r9
	sw r11, 0(r9) | addi r9, r12, 0
.LBB0_74:                               #   in Loop: Header=BB0_69 Depth=1
	addi r12, r0, 23 | addi r11, r0, -12
	add r11, r10, r11 | blt r12, r10, .LBB0_69
	jal r0, .LBB0_75
.LBB0_69:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_71 Depth 2
	addi r12, r0, 1 | addi r10, r11, 0
	blt r9, r12, .LBB0_74
# %bb.70:                               # %.preheader20
                                        #   in Loop: Header=BB0_69 Depth=1
	addi r11, r0, 0 | addi r12, r30, -564
	addi r13, r9, 0
.LBB0_71:                               #   Parent Loop BB0_69 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lw r18, 0(r12) | addi r24, r0, 12
	sll r18, r18, r24 | addi r24, r0, 18
	add r18, r18, r11 | lui r11, 274878
	addi r11, r11, -381
	mulhu r11, r18, r11
	srl r11, r11, r24 | lui r24, 244
	addi r24, r24, 576
	mul r24, r11, r24
	sub r24, r18, r24
	sw r24, 0(r12) | addi r24, r0, -1
	add r13, r13, r24 | addi r24, r0, 4
	add r12, r12, r24 | addi r24, r0, 0
	beq r13, r24, .LBB0_72
	jal r0, .LBB0_71
.LBB0_72:                               #   in Loop: Header=BB0_69 Depth=1
	lui r12, 244
	addi r12, r12, 576
	bltu r18, r12, .LBB0_74
	jal r0, .LBB0_73
.LBB0_84:
	addi r11, r0, 0 | addi r13, r0, 4
	sub r12, r11, r10 | addi r11, r0, 3
	and r11, r12, r11 | bltu r12, r13, .LBB0_92
# %bb.85:
	addi r13, r0, 2
	srl r12, r12, r13 | addi r13, r0, 0
.LBB0_86:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_88 Depth 2
	addi r18, r0, 1
	blt r9, r18, .LBB0_91
# %bb.87:                               # %.preheader26
                                        #   in Loop: Header=BB0_86 Depth=1
	addi r18, r0, 0 | addi r24, r30, -564
	addi r25, r9, 0
.LBB0_88:                               #   Parent Loop BB0_86 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lw r26, 0(r24) | addi r27, r0, 625
	mul r26, r26, r27 | addi r27, r0, 18
	add r26, r26, r18 | lui r18, 274878
	addi r18, r18, -381
	mulhu r18, r26, r18
	srl r18, r18, r27 | lui r27, 244
	addi r27, r27, 576
	mul r27, r18, r27
	sub r27, r26, r27
	sw r27, 0(r24) | addi r27, r0, -1
	add r25, r25, r27 | addi r27, r0, 4
	add r24, r24, r27 | addi r27, r0, 0
	beq r25, r27, .LBB0_89
	jal r0, .LBB0_88
.LBB0_89:                               #   in Loop: Header=BB0_86 Depth=1
	lui r24, 244
	addi r24, r24, 576
	bltu r26, r24, .LBB0_91
# %bb.90:                               #   in Loop: Header=BB0_86 Depth=1
	addi r25, r0, 2 | addi r24, r0, 1
	add r24, r9, r24 | sll r9, r9, r25
	addi r25, r30, -564
	add r9, r25, r9
	sw r18, 0(r9) | addi r9, r24, 0
.LBB0_91:                               #   in Loop: Header=BB0_86 Depth=1
	addi r18, r0, 1
	add r13, r13, r18
	bne r13, r12, .LBB0_86
.LBB0_92:
	addi r12, r0, 1
	beq r11, r12, .LBB0_98
# %bb.93:
	addi r12, r0, 2
	beq r11, r12, .LBB0_103
# %bb.94:
	addi r12, r0, 3
	beq r11, r12, .LBB0_95
	jal r0, .LBB0_80
.LBB0_95:
	addi r12, r0, 1 | addi r11, r0, 0
	blt r9, r12, .LBB0_114
# %bb.96:                               # %.preheader25
	addi r12, r0, 0 | addi r11, r30, -564
	addi r13, r9, 0
.LBB0_97:                               # =>This Inner Loop Header: Depth=1
	lw r18, 0(r11) | addi r24, r0, 125
	mul r18, r18, r24 | addi r24, r0, 18
	add r18, r18, r12 | lui r12, 274878
	addi r12, r12, -381
	mulhu r12, r18, r12
	srl r12, r12, r24 | lui r24, 244
	addi r24, r24, 576
	mul r24, r12, r24
	sub r24, r18, r24
	sw r24, 0(r11) | addi r24, r0, -1
	add r13, r13, r24 | addi r24, r0, 4
	add r11, r11, r24 | addi r24, r0, 0
	beq r13, r24, .LBB0_101
	jal r0, .LBB0_97
.LBB0_17:
	lw r10, 0(r16) | addi r11, r0, 0
	beq r10, r11, .LBB0_20
# %bb.18:
	lw r11, 8(r16) | lw r12, 4(r16)
	bgeu r11, r12, .LBB0_20
# %bb.19:
	add r10, r10, r11
	sb r21, 0(r10)
.LBB0_20:
	lw r10, 8(r16) | addi r11, r0, 1
	add r10, r10, r11
	sw r10, 8(r16)
.LBB0_21:
	lw r11, 12(r16) | addi r12, r0, 0
	lbu r10, 0(r9) | beq r11, r12, .LBB0_23
# %bb.22:
	lui r11, 65536
	addi r11, r11, 0
	sb r10, 0(r11) | jal r0, .LBB0_27
.LBB0_23:
	lw r12, 0(r16) | addi r13, r0, 0
	lw r11, 8(r16) | bne r12, r13, .LBB0_25
	jal r0, .LBB0_24
.LBB0_25:
	lw r13, 4(r16)
	bgeu r11, r13, .LBB0_27
# %bb.26:
	add r11, r12, r11
	sb r10, 0(r11)
.LBB0_27:
	lw r10, 8(r16) | addi r11, r0, 1
	add r11, r10, r11 | lw r12, 12(r16)
	sw r11, 8(r16) | addi r13, r0, 0
	lbu r10, 1(r9) | beq r12, r13, .LBB0_29
# %bb.28:
	lui r11, 65536
	addi r11, r11, 0
	sb r10, 0(r11) | jal r0, .LBB0_32
.LBB0_29:
	lw r12, 0(r16) | addi r13, r0, 0
	beq r12, r13, .LBB0_32
# %bb.30:
	lw r13, 4(r16)
	bgeu r11, r13, .LBB0_32
# %bb.31:
	add r11, r12, r11
	sb r10, 0(r11)
.LBB0_32:
	lw r10, 8(r16) | addi r11, r0, 1
	add r10, r10, r11 | lw r11, 12(r16)
	sw r10, 8(r16) | addi r12, r0, 0
	lbu r9, 2(r9) | beq r11, r12, .LBB0_34
# %bb.33:
	lui r10, 65536
	addi r10, r10, 0
	sb r9, 0(r10) | jal r0, .LBB0_37
.LBB0_34:
	lw r11, 0(r16) | addi r12, r0, 0
	beq r11, r12, .LBB0_37
# %bb.35:
	lw r12, 4(r16)
	bgeu r10, r12, .LBB0_37
# %bb.36:
	add r10, r11, r10
	sb r9, 0(r10)
.LBB0_37:
	lw r9, 8(r16) | addi r10, r0, 1
	add r9, r9, r10
	sw r9, 8(r16)
	lbu r11, 0(r17)
	and r10, r11, r10 | addi r11, r0, 0
	beq r10, r11, .LBB0_265
# %bb.38:
	addi r10, r0, 0
	beq r8, r10, .LBB0_265
# %bb.39:
	addi r10, r0, 0
.LBB0_40:                               # =>This Inner Loop Header: Depth=1
	addi r12, r8, 0 | addi r13, r0, 0
	addi r11, r10, 0 | sub r10, r12, r13
	addi r8, r0, -1 | sltiu r10, r10, 1
	lw r17, 12(r16) | add r8, r12, r8
	sub r10, r11, r10 | beq r17, r13, .LBB0_42
# %bb.41:                               #   in Loop: Header=BB0_40 Depth=1
	lui r9, 65536 | addi r13, r0, 32
	addi r9, r9, 0
	sb r13, 0(r9) | jal r0, .LBB0_45
.LBB0_42:                               #   in Loop: Header=BB0_40 Depth=1
	lw r13, 0(r16) | addi r17, r0, 0
	beq r13, r17, .LBB0_45
# %bb.43:                               #   in Loop: Header=BB0_40 Depth=1
	lw r17, 4(r16)
	bgeu r9, r17, .LBB0_45
# %bb.44:                               #   in Loop: Header=BB0_40 Depth=1
	add r9, r13, r9 | addi r13, r0, 32
	sb r13, 0(r9)
.LBB0_45:                               #   in Loop: Header=BB0_40 Depth=1
	addi r17, r0, 0 | addi r13, r0, 1 | pcmp.i p1, r11, 0, eq
	sub r18, r11, r17 | sltu r12, r13, r12
	sltu r18, r0, r18 | lw r9, 8(r16)
	psel r11, r12, r18, p1 | add r9, r9, r13
	and r11, r11, r13 | sw r9, 8(r16)
	bne r11, r17, .LBB0_40
	jal r0, .LBB0_265
.LBB0_24:
	addi r10, r0, 1
	add r10, r11, r10
	sw r10, 8(r16) | jal r0, .LBB0_32
.LBB0_103:
	addi r12, r0, 1 | addi r11, r0, 0
	blt r9, r12, .LBB0_114
# %bb.104:                              # %.preheader24
	addi r12, r0, 0 | addi r11, r30, -564
	addi r13, r9, 0
.LBB0_105:                              # =>This Inner Loop Header: Depth=1
	lw r18, 0(r11) | addi r24, r0, 25
	mul r18, r18, r24 | addi r24, r0, 18
	add r18, r18, r12 | lui r12, 274878
	addi r12, r12, -381
	mulhu r12, r18, r12
	srl r12, r12, r24 | lui r24, 244
	addi r24, r24, 576
	mul r24, r12, r24
	sub r24, r18, r24
	sw r24, 0(r11) | addi r24, r0, -1
	add r13, r13, r24 | addi r24, r0, 4
	add r11, r11, r24 | addi r24, r0, 0
	beq r13, r24, .LBB0_101
	jal r0, .LBB0_105
.LBB0_98:
	addi r12, r0, 1 | addi r11, r0, 0
	blt r9, r12, .LBB0_114
# %bb.99:                               # %.preheader23
	addi r12, r0, 0 | addi r11, r30, -564
	addi r13, r9, 0
.LBB0_100:                              # =>This Inner Loop Header: Depth=1
	lw r18, 0(r11) | addi r24, r0, 5
	mul r18, r18, r24 | addi r24, r0, 18
	add r18, r18, r12 | lui r12, 274878
	addi r12, r12, -381
	mulhu r12, r18, r12
	srl r12, r12, r24 | lui r24, 244
	addi r24, r24, 576
	mul r24, r12, r24
	sub r24, r18, r24
	sw r24, 0(r11) | addi r24, r0, -1
	add r13, r13, r24 | addi r24, r0, 4
	add r11, r11, r24 | addi r24, r0, 0
	beq r13, r24, .LBB0_101
	jal r0, .LBB0_100
.LBB0_101:
	lui r11, 244
	addi r11, r11, 576
	bltu r18, r11, .LBB0_80
.LBB0_102:
	addi r13, r0, 2 | addi r11, r0, 1
	add r11, r9, r11 | sll r9, r9, r13
	addi r13, r30, -564
	add r9, r13, r9
	sw r12, 0(r9) | addi r9, r11, 0
.LBB0_80:
	addi r12, r0, 1 | addi r11, r0, 0
	blt r9, r12, .LBB0_114
# %bb.81:                               # %.preheader17
	addi r11, r0, 0 | addi r13, r9, 0
.LBB0_82:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_108 Depth 2
                                        #     Child Loop BB0_111 Depth 2
	addi r12, r13, 0 | addi r13, r0, -1
	add r13, r12, r13 | addi r18, r0, 2
	sll r18, r13, r18 | addi r24, r30, -564
	add r18, r24, r18
	lw r18, 0(r18) | beq r12, r9, .LBB0_106
	jal r0, .LBB0_83
.LBB0_106:                              #   in Loop: Header=BB0_82 Depth=1
	addi r24, r0, 0
	beq r18, r24, .LBB0_109
# %bb.107:                              # %.preheader15
                                        #   in Loop: Header=BB0_82 Depth=1
	addi r24, r0, 0
.LBB0_108:                              #   Parent Loop BB0_82 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r26, r18, 0 | lui r18, 838861
	addi r18, r18, -819 | addi r25, r0, 3
	mulhu r18, r26, r18 | addi r27, r0, 10
	srl r18, r18, r25 | addi r28, r0, 48
	mul r25, r18, r27 | addi r29, r30, -572
	sub r25, r26, r25
	or r28, r25, r28 | addi r25, r0, 1
	add r25, r24, r25 | add r24, r29, r24
	sb r28, 0(r24) | addi r24, r25, 0
	bltu r26, r27, .LBB0_110
	jal r0, .LBB0_108
.LBB0_83:                               #   in Loop: Header=BB0_82 Depth=1
	lui r24, 838861 | addi r25, r0, 3
	addi r24, r24, -819 | addi r28, r30, -1412
	mulhu r24, r18, r24 | add r28, r28, r11
	srl r26, r24, r25 | addi r24, r0, 10
	mul r25, r26, r24
	sub r27, r18, r25 | addi r25, r0, 48
	or r27, r27, r25
	sb r27, 5(r28) | lui r27, 104858
	addi r27, r27, -1638
	mulhu r29, r26, r27
	mul r29, r29, r24
	sub r26, r26, r29 | addi r29, r0, 5
	or r26, r26, r25
	sb r26, 4(r28) | lui r26, 335544
	addi r26, r26, 1311
	mulhu r26, r18, r26
	srl r26, r26, r29
	mulhu r1, r26, r27
	mul r1, r1, r24
	sub r26, r26, r1 | addi r1, r0, 6
	or r26, r26, r25 | add r11, r11, r1
	sb r26, 3(r28) | lui r26, 67109
	addi r26, r26, -557
	mulhu r26, r18, r26
	srl r26, r26, r1
	mulhu r2, r26, r27
	mul r2, r2, r24
	sub r26, r26, r2 | addi r2, r0, 13
	or r26, r26, r25
	sb r26, 2(r28) | lui r26, 858993
	addi r26, r26, 1881
	mulhu r26, r18, r26 | srl r18, r18, r29
	srl r26, r26, r2
	mulhu r27, r26, r27
	mul r27, r27, r24
	sub r26, r26, r27 | addi r27, r0, 19
	or r26, r26, r25
	sb r26, 1(r28) | lui r26, 42950
	addi r26, r26, -1339
	mulhu r18, r18, r26 | addi r26, r0, 7
	srl r18, r18, r26 | lui r26, 13
	addi r26, r26, -819
	mul r26, r18, r26
	srl r26, r26, r27
	mul r24, r26, r24
	sub r18, r18, r24
	or r18, r18, r25
	sb r18, 0(r28) | jal r0, .LBB0_113
.LBB0_109:                              #   in Loop: Header=BB0_82 Depth=1
	addi r18, r0, 48 | addi r25, r0, 1
	sb r18, -572(r30)
.LBB0_110:                              #   in Loop: Header=BB0_82 Depth=1
	addi r24, r0, -1 | add r18, r25, r11
	add r24, r25, r24 | addi r25, r30, -1412
	add r11, r25, r11
.LBB0_111:                              #   Parent Loop BB0_82 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r25, r30, -572 | addi r26, r0, 1
	add r25, r25, r24
	lbu r25, 0(r25)
	sb r25, 0(r11) | addi r25, r0, -1
	add r24, r24, r25 | add r11, r11, r26
	bne r24, r25, .LBB0_111
# %bb.112:                              #   in Loop: Header=BB0_82 Depth=1
	addi r11, r18, 0
.LBB0_113:                              #   in Loop: Header=BB0_82 Depth=1
	addi r18, r0, 1
	blt r18, r12, .LBB0_82
.LBB0_114:
	sw r11, -580(r30) | add r9, r11, r10
.LBB0_115:
	addi r10, r0, 71 | sw r9, -576(r30)
	beq r8, r10, .LBB0_119
# %bb.116:
	addi r10, r0, 69
	bne r8, r10, .LBB0_138
# %bb.117:
	addi r8, r0, 6 | pcmp.i p1, r19, 0, lt | addi r1, r0, 1
	psel r2, r8, r19, p1 | addi r8, r30, -1412
	add r9, r2, r1 | jalwp r15, vsa_dec_round
	addi r8, r0, -1 | lw r13, -576(r30)
	add r12, r13, r8 | addi r8, r0, 0
	blt r8, r2, .LBB0_118
	jal r0, .LBB0_143
.LBB0_118:
	addi r19, r2, 0 | jal r0, .LBB0_144
.LBB0_119:
	addi r8, r0, 1 | pcmp.i p1, r19, 2, ltu | addi r9, r0, 6
	psel r8, r19, r8, !p1
	pcmp.i p2, r19, 0, lt
	psel r18, r9, r8, p2 | addi r8, r30, -1412
	addi r9, r18, 0 | jalwp r15, vsa_dec_round
	addi r8, r0, -1 | lw r13, -576(r30)
	add r12, r13, r8 | addi r8, r0, -3
	blt r13, r8, .LBB0_121
# %bb.120:
	bge r18, r13, .LBB0_130
	jal r0, .LBB0_121
.LBB0_130:
	lbu r8, 0(r17) | addi r9, r0, 8
	and r8, r8, r9 | addi r9, r0, 0
	sub r19, r18, r13 | addi r1, r0, 1
	bne r8, r9, .LBB0_142
# %bb.131:
	addi r8, r0, 1 | addi r1, r0, 0
	blt r19, r8, .LBB0_142
# %bb.132:
	addi r9, r0, 0 | addi r10, r0, -1
	addi r11, r30, -1412 | lw r8, -580(r30)
	sub r9, r9, r13 | add r10, r11, r10
.LBB0_133:                              # =>This Inner Loop Header: Depth=1
	addi r11, r0, 1
	blt r18, r11, .LBB0_136
# %bb.134:                              #   in Loop: Header=BB0_133 Depth=1
	blt r8, r18, .LBB0_136
# %bb.135:                              #   in Loop: Header=BB0_133 Depth=1
	add r11, r10, r18 | addi r19, r0, 48
	lbu r11, 0(r11)
	bne r11, r19, .LBB0_141
.LBB0_136:                              #   in Loop: Header=BB0_133 Depth=1
	addi r11, r0, -1 | addi r24, r0, 1
	add r18, r18, r11 | addi r19, r0, 0
	add r11, r9, r18
	add r11, r11, r24
	blt r24, r11, .LBB0_133
# %bb.137:
	addi r1, r19, 0 | jal r0, .LBB0_142
.LBB0_138:
	addi r8, r0, 6 | pcmp.i p1, r19, 0, lt | addi r1, r0, 1
	psel r19, r8, r19, p1 | addi r8, r0, 0
	blt r8, r19, .LBB0_140
# %bb.139:
	lbu r8, 0(r17) | addi r10, r0, 8
	and r8, r8, r10 | addi r10, r0, 3
	srl r1, r8, r10
.LBB0_140:
	add r9, r9, r19 | addi r8, r30, -1412
	jal r15, vsa_dec_round | win 1
	addi r12, r0, 0 | lw r13, -576(r30)
	jal r0, .LBB0_142
.LBB0_121:
	lbu r8, 0(r17) | addi r9, r0, 8
	and r8, r8, r9 | addi r9, r0, 0
	beq r8, r9, .LBB0_123
	jal r0, .LBB0_122
.LBB0_123:
	lw r8, -580(r30) | addi r10, r0, 2
	pcmp.r p1, r8, r18, lt | addi r1, r0, 0
	psel r9, r8, r18, p1
	blt r9, r10, .LBB0_124
# %bb.125:                              # %.preheader9
	addi r10, r0, -1 | addi r11, r30, -1412
	add r10, r11, r10
.LBB0_126:                              # =>This Inner Loop Header: Depth=1
	addi r11, r0, -1
	add r18, r9, r11 | blt r8, r9, .LBB0_128
# %bb.127:                              #   in Loop: Header=BB0_126 Depth=1
	add r11, r10, r9 | addi r25, r0, 48
	lbu r24, 0(r11) | addi r1, r0, 1
	addi r11, r9, 0 | bne r24, r25, .LBB0_129
.LBB0_128:                              #   in Loop: Header=BB0_126 Depth=1
	addi r11, r0, 1 | addi r25, r0, 2
	add r24, r18, r11 | addi r1, r0, 0
	addi r9, r18, 0 | bltu r25, r24, .LBB0_126
	jal r0, .LBB0_129
.LBB0_122:
	addi r8, r0, -1 | addi r1, r0, 1
	add r2, r18, r8 | jal r0, .LBB0_144
.LBB0_124:
	addi r11, r9, 0
.LBB0_129:
	addi r8, r0, -1
	add r2, r11, r8 | jal r0, .LBB0_144
.LBB0_141:                              # %..loopexit12_crit_edge
	sub r19, r18, r13 | addi r1, r0, 1
.LBB0_142:
	addi r25, r0, 1 | addi r2, r0, 0 | pcmp.i p1, r13, 2, lt
	and r8, r1, r25 | add r10, r19, r25 | psel r24, r13, r25, !p1
	addi r9, r0, 31 | sub r11, r10, r2 | pcmp.i p3, r8, 0, ne
	sra r9, r19, r9 | sltiu r11, r11, 1 | psel r10, r10, r2, p3
	add r9, r9, r11 | pcmp.i p2, r8, 0, ne | add r8, r10, r24
	psel r9, r9, r2, p2 | sltu r10, r8, r10 | addi r18, r0, 2
	add r9, r9, r10 | jal r0, .LBB0_145
.LBB0_143:
	lbu r8, 0(r17) | addi r9, r0, 8
	and r8, r8, r9 | addi r9, r0, 3
	srl r1, r8, r9 | addi r2, r19, 0
.LBB0_144:
	addi r9, r0, 31 | addi r8, r0, 1
	sra r10, r12, r9 | and r8, r1, r8
	xor r11, r12, r10 | addi r24, r0, 3 | pcmp.i p3, r8, 0, ne
	sub r10, r11, r10 | addi r11, r0, 2 | pcmp.i p2, r8, 0, ne
	pcmp.i p1, r10, 100, ltu | addi r10, r0, 4 | sra r9, r2, r9
	add r10, r2, r10 | psel r18, r24, r11, !p1 | addi r25, r0, 0
	sltu r11, r10, r2 | psel r10, r10, r24, p3 | addi r24, r25, 0
	add r9, r9, r11 | add r8, r10, r18
	psel r9, r9, r25, p2 | sltu r10, r8, r10
	add r9, r9, r10
.LBB0_145:
	add r10, r8, r23 | lw r11, 4(r17)
	sltu r8, r10, r8 | sltu r26, r10, r11
	add r8, r9, r8 | addi r9, r0, 31
	sra r9, r11, r9 | lbu r27, 0(r17)
	slt r23, r8, r9 | pcmp.r p1, r9, r8, eq | sub r8, r9, r8
	psel r23, r26, r23, p1 | sltu r9, r11, r10 | addi r28, r0, 1
	sub r9, r8, r9 | sub r8, r11, r10 | pcmp.i p2, r23, 0, ne
	addi r26, r0, 0 | pcmp.i p3, r23, 0, ne | addi r23, r0, 17
	psel r10, r9, r26, p2 | and r23, r27, r23 | and r27, r27, r28
	psel r11, r8, r26, p3 | bne r27, r26, .LBB0_155
# %bb.146:
	addi r26, r0, 16
	beq r23, r26, .LBB0_155
# %bb.147:
	addi r26, r0, 0 | pcmp.i p1, r10, 0, eq
	sub r28, r11, r26 | slt r27, r10, r26
	sltiu r28, r28, 1
	psel r27, r28, r27, p1 | addi r28, r0, 1
	and r27, r27, r28
	bne r27, r26, .LBB0_155
# %bb.148:
	addi r26, r8, 0 | addi r27, r9, 0
.LBB0_149:                              # =>This Inner Loop Header: Depth=1
	addi r29, r26, 0 | addi r3, r0, 0
	addi r28, r27, 0 | sub r27, r29, r3
	addi r26, r0, -1 | sltiu r27, r27, 1
	lw r4, 12(r16) | add r26, r29, r26
	sub r27, r28, r27 | beq r4, r3, .LBB0_151
# %bb.150:                              #   in Loop: Header=BB0_149 Depth=1
	lui r3, 65536 | addi r4, r0, 32
	addi r3, r3, 0
	sb r4, 0(r3) | jal r0, .LBB0_154
.LBB0_151:                              #   in Loop: Header=BB0_149 Depth=1
	lw r3, 0(r16) | addi r4, r0, 0
	beq r3, r4, .LBB0_154
# %bb.152:                              #   in Loop: Header=BB0_149 Depth=1
	lw r4, 8(r16) | lw r5, 4(r16)
	bgeu r4, r5, .LBB0_154
# %bb.153:                              #   in Loop: Header=BB0_149 Depth=1
	add r3, r3, r4 | addi r4, r0, 32
	sb r4, 0(r3)
.LBB0_154:                              #   in Loop: Header=BB0_149 Depth=1
	lw r3, 8(r16) | addi r4, r0, 1 | pcmp.i p1, r28, 0, eq
	add r3, r3, r4 | sltu r29, r4, r29
	sw r3, 8(r16) | addi r3, r0, 0
	sub r5, r28, r3
	sltu r5, r0, r5
	psel r28, r29, r5, p1
	and r28, r28, r4
	bne r28, r3, .LBB0_149
.LBB0_155:
	addi r26, r0, 0
	bne r22, r26, .LBB0_162
# %bb.156:
	lw r22, 12(r16) | addi r26, r0, 0
	beq r22, r26, .LBB0_158
# %bb.157:
	lui r22, 65536
	addi r22, r22, 0
	sb r21, 0(r22) | jal r0, .LBB0_161
.LBB0_158:
	lw r22, 0(r16) | addi r26, r0, 0
	beq r22, r26, .LBB0_161
# %bb.159:
	lw r26, 8(r16) | lw r27, 4(r16)
	bgeu r26, r27, .LBB0_161
# %bb.160:
	add r22, r22, r26
	sb r21, 0(r22)
.LBB0_161:
	lw r21, 8(r16) | addi r22, r0, 1
	add r21, r21, r22
	sw r21, 8(r16)
.LBB0_162:
	addi r22, r0, 1 | lbu r21, 0(r17)
	and r21, r21, r22 | addi r22, r0, 16
	bne r23, r22, .LBB0_172
# %bb.163:
	addi r22, r0, 0
	bne r21, r22, .LBB0_172
# %bb.164:
	addi r21, r0, 0 | pcmp.i p1, r10, 0, eq
	sub r23, r11, r21 | slt r22, r10, r21
	sltiu r23, r23, 1
	psel r22, r23, r22, p1 | addi r23, r0, 1
	and r22, r22, r23
	bne r22, r21, .LBB0_172
# %bb.165:
	addi r21, r8, 0 | addi r22, r9, 0
.LBB0_166:                              # =>This Inner Loop Header: Depth=1
	addi r26, r21, 0 | addi r27, r0, 0
	addi r23, r22, 0 | sub r22, r26, r27
	addi r21, r0, -1 | sltiu r22, r22, 1
	lw r28, 12(r16) | add r21, r26, r21
	sub r22, r23, r22 | beq r28, r27, .LBB0_168
# %bb.167:                              #   in Loop: Header=BB0_166 Depth=1
	lui r27, 65536 | addi r28, r0, 48
	addi r27, r27, 0
	sb r28, 0(r27) | jal r0, .LBB0_171
.LBB0_168:                              #   in Loop: Header=BB0_166 Depth=1
	lw r27, 0(r16) | addi r28, r0, 0
	beq r27, r28, .LBB0_171
# %bb.169:                              #   in Loop: Header=BB0_166 Depth=1
	lw r28, 8(r16) | lw r29, 4(r16)
	bgeu r28, r29, .LBB0_171
# %bb.170:                              #   in Loop: Header=BB0_166 Depth=1
	add r27, r27, r28 | addi r28, r0, 48
	sb r28, 0(r27)
.LBB0_171:                              #   in Loop: Header=BB0_166 Depth=1
	lw r27, 8(r16) | addi r28, r0, 1 | pcmp.i p1, r23, 0, eq
	add r27, r27, r28 | sltu r26, r28, r26
	sw r27, 8(r16) | addi r27, r0, 0
	sub r29, r23, r27
	sltu r29, r0, r29
	psel r23, r26, r29, p1
	and r23, r23, r28
	bne r23, r27, .LBB0_166
.LBB0_172:
	addi r21, r0, 0
	beq r25, r21, .LBB0_207
# %bb.173:
	addi r12, r0, 1
	blt r13, r12, .LBB0_180
# %bb.174:
	addi r12, r0, 0
	beq r24, r12, .LBB0_190
# %bb.175:
	addi r12, r0, 0 | lw r18, -580(r30)
.LBB0_176:                              # =>This Inner Loop Header: Depth=1
	addi r20, r0, 48 | bge r12, r18, .LBB0_178
# %bb.177:                              #   in Loop: Header=BB0_176 Depth=1
	addi r20, r30, -1412
	add r20, r20, r12
	lbu r20, 0(r20)
.LBB0_178:                              #   in Loop: Header=BB0_176 Depth=1
	lw r21, 12(r16) | addi r22, r0, 0
	beq r21, r22, .LBB0_186
# %bb.179:                              #   in Loop: Header=BB0_176 Depth=1
	lui r21, 65536
	addi r21, r21, 0
	sb r20, 0(r21) | jal r0, .LBB0_189
.LBB0_186:                              #   in Loop: Header=BB0_176 Depth=1
	lw r21, 0(r16) | addi r22, r0, 0
	beq r21, r22, .LBB0_189
# %bb.187:                              #   in Loop: Header=BB0_176 Depth=1
	lw r22, 8(r16) | lw r23, 4(r16)
	bgeu r22, r23, .LBB0_189
# %bb.188:                              #   in Loop: Header=BB0_176 Depth=1
	add r21, r21, r22
	sb r20, 0(r21)
.LBB0_189:                              #   in Loop: Header=BB0_176 Depth=1
	addi r21, r0, 1 | lw r20, 8(r16)
	add r12, r12, r21 | add r20, r20, r21
	sw r20, 8(r16) | bne r24, r12, .LBB0_176
	jal r0, .LBB0_190
.LBB0_207:
	addi r13, r0, 31 | addi r22, r0, 48
	sra r13, r12, r13 | lbu r21, -1412(r30)
	xor r19, r12, r13 | addi r23, r0, 0
	sub r13, r19, r13 | lw r19, -580(r30)
	pcmp.i p1, r19, 1, lt
	psel r21, r21, r22, !p1 | lw r22, 12(r16)
	beq r22, r23, .LBB0_209
# %bb.208:
	lui r22, 65536
	addi r22, r22, 0
	sb r21, 0(r22) | jal r0, .LBB0_212
.LBB0_180:
	lw r12, 12(r16) | addi r18, r0, 0
	beq r12, r18, .LBB0_182
# %bb.181:
	lui r12, 65536 | addi r18, r0, 48
	addi r12, r12, 0
	sb r18, 0(r12) | jal r0, .LBB0_185
.LBB0_209:
	lw r22, 0(r16) | addi r23, r0, 0
	beq r22, r23, .LBB0_212
# %bb.210:
	lw r23, 8(r16) | lw r24, 4(r16)
	bgeu r23, r24, .LBB0_212
# %bb.211:
	add r22, r22, r23
	sb r21, 0(r22)
.LBB0_212:
	lw r21, 8(r16) | addi r22, r0, 1
	add r21, r21, r22 | and r22, r1, r22
	addi r23, r0, 0 | sw r21, 8(r16)
	beq r22, r23, .LBB0_228
# %bb.213:
	lw r22, 12(r16) | addi r23, r0, 0
	beq r22, r23, .LBB0_215
# %bb.214:
	lui r21, 65536 | addi r22, r0, 46
	addi r21, r21, 0
	sb r22, 0(r21) | jal r0, .LBB0_218
.LBB0_215:
	lw r22, 0(r16) | addi r23, r0, 0
	beq r22, r23, .LBB0_218
# %bb.216:
	lw r23, 4(r16)
	bgeu r21, r23, .LBB0_218
# %bb.217:
	add r21, r22, r21 | addi r22, r0, 46
	sb r22, 0(r21)
.LBB0_218:
	lw r21, 8(r16) | addi r22, r0, 1
	add r21, r21, r22
	sw r21, 8(r16) | blt r2, r22, .LBB0_228
# %bb.219:
	addi r22, r0, 1 | addi r23, r30, -1412
	or r22, r23, r22 | addi r23, r0, 0
.LBB0_220:                              # =>This Inner Loop Header: Depth=1
	addi r24, r0, 1
	add r25, r23, r24 | addi r24, r0, 48
	bge r25, r19, .LBB0_222
# %bb.221:                              #   in Loop: Header=BB0_220 Depth=1
	add r24, r22, r23
	lbu r24, 0(r24)
.LBB0_222:                              #   in Loop: Header=BB0_220 Depth=1
	lw r25, 12(r16) | addi r26, r0, 0
	beq r25, r26, .LBB0_224
# %bb.223:                              #   in Loop: Header=BB0_220 Depth=1
	lui r21, 65536
	addi r21, r21, 0
	sb r24, 0(r21) | jal r0, .LBB0_227
.LBB0_224:                              #   in Loop: Header=BB0_220 Depth=1
	lw r25, 0(r16) | addi r26, r0, 0
	beq r25, r26, .LBB0_227
# %bb.225:                              #   in Loop: Header=BB0_220 Depth=1
	lw r26, 4(r16)
	bgeu r21, r26, .LBB0_227
# %bb.226:                              #   in Loop: Header=BB0_220 Depth=1
	add r21, r25, r21
	sb r24, 0(r21)
.LBB0_227:                              #   in Loop: Header=BB0_220 Depth=1
	lw r21, 8(r16) | addi r24, r0, 1
	add r21, r21, r24 | add r23, r23, r24
	sw r21, 8(r16) | bne r2, r23, .LBB0_220
.LBB0_228:
	addi r19, r0, 255 | addi r22, r0, 69
	and r19, r20, r19 | addi r20, r0, 101
	pcmp.i p1, r19, 3, ltu
	psel r19, r22, r20, p1 | lw r20, 12(r16) | addi r22, r0, 0
	beq r20, r22, .LBB0_230
# %bb.229:
	lui r20, 65536
	addi r20, r20, 0
	sb r19, 0(r20) | jal r0, .LBB0_234
.LBB0_230:
	lw r20, 0(r16) | addi r22, r0, 0
	bne r20, r22, .LBB0_232
	jal r0, .LBB0_231
.LBB0_232:
	lw r22, 4(r16)
	bgeu r21, r22, .LBB0_234
# %bb.233:
	add r20, r20, r21
	sb r19, 0(r20)
.LBB0_234:
	lw r19, 8(r16) | addi r20, r0, 1 | pcmp.i p1, r12, 0, lt
	addi r22, r0, 45 | lw r21, 12(r16)
	add r20, r19, r20 | addi r19, r0, 43
	sw r20, 8(r16) | psel r19, r22, r19, p1 | addi r22, r0, 0
	beq r21, r22, .LBB0_236
# %bb.235:
	lui r20, 65536
	addi r20, r20, 0
	sb r19, 0(r20) | jal r0, .LBB0_239
.LBB0_236:
	lw r21, 0(r16) | addi r22, r0, 0
	beq r21, r22, .LBB0_239
# %bb.237:
	lw r22, 4(r16)
	bgeu r20, r22, .LBB0_239
# %bb.238:
	add r20, r21, r20
	sb r19, 0(r20)
.LBB0_239:
	lw r19, 8(r16) | addi r20, r0, 1
	add r19, r19, r20 | addi r20, r0, 0
	sw r19, 8(r16) | beq r12, r20, .LBB0_243
# %bb.240:                              # %.preheader
	addi r12, r0, 0
.LBB0_241:                              # =>This Inner Loop Header: Depth=1
	addi r20, r12, 0 | addi r21, r13, 0
	lui r12, 838861 | addi r13, r0, 3
	addi r12, r12, -819 | addi r22, r0, 10
	mulhu r12, r21, r12 | addi r23, r0, 48
	srl r13, r12, r13 | addi r24, r30, -564
	mul r12, r13, r22
	sub r12, r21, r12
	or r23, r12, r23 | addi r12, r0, 1
	add r12, r20, r12 | add r20, r24, r20
	sb r23, 0(r20) | bltu r21, r22, .LBB0_242
	jal r0, .LBB0_241
.LBB0_242:
	bgeu r12, r18, .LBB0_250
	jal r0, .LBB0_244
.LBB0_243:
	addi r12, r0, 48
	sb r12, -564(r30) | addi r12, r0, 1
.LBB0_244:                              # =>This Inner Loop Header: Depth=1
	lw r13, 12(r16) | addi r20, r0, 0
	beq r13, r20, .LBB0_246
# %bb.245:                              #   in Loop: Header=BB0_244 Depth=1
	lui r13, 65536 | addi r19, r0, 48
	addi r13, r13, 0
	sb r19, 0(r13) | jal r0, .LBB0_249
.LBB0_246:                              #   in Loop: Header=BB0_244 Depth=1
	lw r13, 0(r16) | addi r20, r0, 0
	beq r13, r20, .LBB0_249
# %bb.247:                              #   in Loop: Header=BB0_244 Depth=1
	lw r20, 4(r16)
	bgeu r19, r20, .LBB0_249
# %bb.248:                              #   in Loop: Header=BB0_244 Depth=1
	add r13, r13, r19 | addi r19, r0, 48
	sb r19, 0(r13)
.LBB0_249:                              #   in Loop: Header=BB0_244 Depth=1
	lw r13, 8(r16) | addi r19, r0, 1
	add r19, r13, r19 | addi r13, r0, -1
	add r18, r18, r13 | sw r19, 8(r16)
	beq r12, r18, .LBB0_250
	jal r0, .LBB0_244
.LBB0_250:
	addi r13, r0, -1
	add r12, r12, r13
.LBB0_251:                              # =>This Inner Loop Header: Depth=1
	addi r13, r30, -564 | lw r18, 12(r16)
	add r13, r13, r12 | addi r20, r0, 0
	lbu r13, 0(r13) | beq r18, r20, .LBB0_253
# %bb.252:                              #   in Loop: Header=BB0_251 Depth=1
	lui r18, 65536
	addi r18, r18, 0
	sb r13, 0(r18) | jal r0, .LBB0_256
.LBB0_253:                              #   in Loop: Header=BB0_251 Depth=1
	lw r18, 0(r16) | addi r20, r0, 0
	beq r18, r20, .LBB0_256
# %bb.254:                              #   in Loop: Header=BB0_251 Depth=1
	lw r20, 4(r16)
	bgeu r19, r20, .LBB0_256
# %bb.255:                              #   in Loop: Header=BB0_251 Depth=1
	add r18, r18, r19
	sb r13, 0(r18)
.LBB0_256:                              #   in Loop: Header=BB0_251 Depth=1
	lw r13, 8(r16) | addi r18, r0, 1
	add r20, r12, r18 | add r19, r13, r18
	addi r13, r0, -1 | sw r19, 8(r16)
	add r13, r12, r13
	addi r12, r13, 0 | blt r18, r20, .LBB0_251
	jal r0, .LBB0_257
.LBB0_182:
	lw r12, 0(r16) | addi r18, r0, 0
	beq r12, r18, .LBB0_185
# %bb.183:
	lw r18, 8(r16) | lw r20, 4(r16)
	bgeu r18, r20, .LBB0_185
# %bb.184:
	add r12, r12, r18 | addi r18, r0, 48
	sb r18, 0(r12)
.LBB0_185:
	lw r12, 8(r16) | addi r18, r0, 1
	add r12, r12, r18
	sw r12, 8(r16)
.LBB0_190:
	addi r12, r0, 1 | addi r18, r0, 0
	and r12, r1, r12
	beq r12, r18, .LBB0_257
# %bb.191:
	lw r12, 12(r16) | addi r18, r0, 0
	beq r12, r18, .LBB0_193
# %bb.192:
	lui r12, 65536 | addi r18, r0, 46
	addi r12, r12, 0
	sb r18, 0(r12) | jal r0, .LBB0_196
.LBB0_193:
	lw r12, 0(r16) | addi r18, r0, 0
	beq r12, r18, .LBB0_196
# %bb.194:
	lw r18, 8(r16) | lw r20, 4(r16)
	bgeu r18, r20, .LBB0_196
# %bb.195:
	add r12, r12, r18 | addi r18, r0, 46
	sb r18, 0(r12)
.LBB0_196:
	lw r12, 8(r16) | addi r20, r0, 1
	add r18, r12, r20
	sw r18, 8(r16) | blt r19, r20, .LBB0_257
# %bb.197:
	lw r12, -580(r30)
.LBB0_198:                              # =>This Inner Loop Header: Depth=1
	addi r21, r0, 0 | addi r20, r0, 48
	blt r13, r21, .LBB0_201
# %bb.199:                              #   in Loop: Header=BB0_198 Depth=1
	bge r13, r12, .LBB0_201
# %bb.200:                              #   in Loop: Header=BB0_198 Depth=1
	addi r20, r30, -1412
	add r20, r20, r13
	lbu r20, 0(r20)
.LBB0_201:                              #   in Loop: Header=BB0_198 Depth=1
	lw r21, 12(r16) | addi r22, r0, 0
	beq r21, r22, .LBB0_203
# %bb.202:                              #   in Loop: Header=BB0_198 Depth=1
	lui r18, 65536
	addi r18, r18, 0
	sb r20, 0(r18) | jal r0, .LBB0_206
.LBB0_203:                              #   in Loop: Header=BB0_198 Depth=1
	lw r21, 0(r16) | addi r22, r0, 0
	beq r21, r22, .LBB0_206
# %bb.204:                              #   in Loop: Header=BB0_198 Depth=1
	lw r22, 4(r16)
	bgeu r18, r22, .LBB0_206
# %bb.205:                              #   in Loop: Header=BB0_198 Depth=1
	add r18, r21, r18
	sb r20, 0(r18)
.LBB0_206:                              #   in Loop: Header=BB0_198 Depth=1
	addi r20, r0, 1 | addi r21, r0, -1
	lw r18, 8(r16) | add r19, r19, r21
	add r18, r18, r20 | add r13, r13, r20
	addi r20, r0, 0 | sw r18, 8(r16)
	beq r19, r20, .LBB0_257
	jal r0, .LBB0_198
.LBB0_257:
	lbu r12, 0(r17) | addi r13, r0, 1
	and r12, r12, r13 | addi r13, r0, 0
	beq r12, r13, .LBB0_265
# %bb.258:
	addi r12, r0, 0 | pcmp.i p1, r10, 0, eq
	sub r11, r11, r12 | slt r13, r10, r12
	sltiu r11, r11, 1
	psel r10, r11, r13, p1 | addi r11, r0, 1
	and r10, r10, r11
	bne r10, r12, .LBB0_265
	jal r0, .LBB0_259
.LBB0_265:
	lw r5, -20(r30) | lw r4, -16(r30)
	lw r3, -12(r30) | lw r2, -8(r30)
	lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.LBB0_263:                              #   in Loop: Header=BB0_259 Depth=1
	add r12, r12, r13 | addi r13, r0, 32
	sb r13, 0(r12)
.LBB0_264:                              #   in Loop: Header=BB0_259 Depth=1
	lw r12, 8(r16) | addi r13, r0, 1 | pcmp.i p1, r10, 0, eq
	add r12, r12, r13 | sltu r11, r13, r11
	sw r12, 8(r16) | addi r12, r0, 0
	sub r17, r10, r12
	sltu r17, r0, r17
	psel r10, r11, r17, p1
	and r10, r10, r13
	bne r10, r12, .LBB0_259
	jal r0, .LBB0_265
.LBB0_259:                              # =>This Inner Loop Header: Depth=1
	addi r11, r8, 0 | addi r12, r0, 0
	addi r10, r9, 0 | sub r9, r11, r12
	addi r8, r0, -1 | sltiu r9, r9, 1
	lw r13, 12(r16) | add r8, r11, r8
	sub r9, r10, r9 | beq r13, r12, .LBB0_261
# %bb.260:                              #   in Loop: Header=BB0_259 Depth=1
	lui r12, 65536 | addi r13, r0, 32
	addi r12, r12, 0
	sb r13, 0(r12) | jal r0, .LBB0_264
.LBB0_261:                              #   in Loop: Header=BB0_259 Depth=1
	lw r12, 0(r16) | addi r13, r0, 0
	beq r12, r13, .LBB0_264
# %bb.262:                              #   in Loop: Header=BB0_259 Depth=1
	lw r13, 8(r16) | lw r17, 4(r16)
	bgeu r13, r17, .LBB0_264
	jal r0, .LBB0_263
.LBB0_231:
	addi r19, r0, 1
	add r19, r21, r19
	sw r19, 8(r16) | jal r0, .LBB0_239
.Lfunc_end0:
	.size	vsa_emit_float, .Lfunc_end0-vsa_emit_float
                                        # -- End function
	.p2align	2                               # -- Begin function vsa_dec_round
	.type	vsa_dec_round,@function
vsa_dec_round:                          # @vsa_dec_round
# %bb.0:
	win 1
vsa_dec_round$win:
	lw r8, 832(r24) | addi r14, r30, 0
	bge r25, r8, .LBB1_30
# %bb.1:
	addi r9, r0, 0
	blt r9, r25, .LBB1_2
	jal r0, .LBB1_14
.LBB1_2:
	add r9, r24, r25 | addi r10, r0, 53
	lbu r9, 0(r9)
	bltu r10, r9, .LBB1_3
	jal r0, .LBB1_17
.LBB1_3:
	addi r8, r0, -1
	add r8, r25, r8
.LBB1_4:                                # =>This Inner Loop Header: Depth=1
	add r9, r24, r8 | addi r10, r0, 57
	lbu r9, 0(r9)
	bne r9, r10, .LBB1_21
# %bb.5:                                #   in Loop: Header=BB1_4 Depth=1
	add r9, r24, r8 | addi r10, r0, 48
	sb r10, 0(r9) | addi r9, r0, -1
	addi r10, r0, 1 | add r9, r8, r9
	add r11, r8, r10 | addi r8, r9, 0
	blt r10, r11, .LBB1_4
# %bb.6:
	addi r8, r0, 49
	sb r8, 0(r24) | addi r8, r0, 1
	beq r25, r8, .LBB1_12
# %bb.7:
	addi r8, r0, 2 | pcmp.i p1, r25, 3, lt | addi r9, r0, -1
	psel r8, r25, r8, !p1 | addi r11, r0, 8
	add r8, r8, r9 | addi r9, r0, 1
	add r9, r24, r9 | blt r8, r11, .LBB1_11
# %bb.8:
	srwr 8, r0
	srwr 10, r0
	addi r10, r0, 8 | addi r17, r9, 0
	addi r19, r8, 0 | addi r11, r0, 1 | srwr 9, r10
.LBB1_9:                                # =>This Inner Loop Header: Depth=1
	addi r16, r0, 48 | addi r18, r17, 1
	sb r16, 0(r17) | addi r20, r19, -1
	rot 3 | bne r19, r11, .LBB1_9
# %bb.10:
	srwr 9, r0
	srwr 10, r0
	srwr 8, r0
	jal r0, .LBB1_12
.LBB1_11:                               # =>This Inner Loop Header: Depth=1
	addi r10, r0, 48
	sb r10, 0(r9) | addi r10, r0, -1
	add r8, r8, r10 | addi r10, r0, 1
	add r9, r9, r10 | addi r10, r0, 0
	bne r8, r10, .LBB1_11
.LBB1_12:
	lw r8, 836(r24) | addi r9, r0, 1
	sw r25, 832(r24) | add r8, r8, r9
.LBB1_13:
	sw r8, 836(r24)
	jalr r0, r31, 0 | win -1
.LBB1_14:
	addi r9, r0, 0
	blt r25, r9, .LBB1_27
# %bb.15:
	lbu r9, 0(r24) | addi r10, r0, 53
	bltu r10, r9, .LBB1_16
	jal r0, .LBB1_22
.LBB1_16:
	addi r8, r0, 49 | lw r9, 836(r24)
	sb r8, 0(r24) | addi r8, r0, 1
	sw r8, 832(r24) | add r8, r9, r8
	jal r0, .LBB1_13
.LBB1_17:
	addi r10, r0, 53
	bne r9, r10, .LBB1_29
# %bb.18:
	addi r10, r0, 1 | add r9, r25, r24
	add r9, r9, r10 | addi r10, r0, -1
	xor r10, r25, r10
	add r8, r10, r8
.LBB1_19:                               # =>This Inner Loop Header: Depth=1
	addi r10, r0, 0
	beq r8, r10, .LBB1_28
# %bb.20:                               #   in Loop: Header=BB1_19 Depth=1
	addi r11, r0, 1 | lbu r10, 0(r9)
	add r9, r9, r11 | addi r11, r0, -1
	add r8, r8, r11 | addi r11, r0, 48
	beq r10, r11, .LBB1_19
	jal r0, .LBB1_3
.LBB1_21:
	addi r10, r0, 1 | add r8, r24, r8
	add r9, r9, r10
	sb r9, 0(r8)
	sw r25, 832(r24)
	jalr r0, r31, 0 | win -1
.LBB1_22:
	addi r10, r0, 53
	bne r9, r10, .LBB1_27
# %bb.23:
	addi r9, r0, 2
	blt r8, r9, .LBB1_27
# %bb.24:                               # %.preheader
	addi r9, r0, 1 | addi r10, r0, -1
	add r9, r24, r9 | add r8, r8, r10
.LBB1_25:                               # =>This Inner Loop Header: Depth=1
	lbu r10, 0(r9) | addi r11, r0, 48
	beq r10, r11, .LBB1_26
	jal r0, .LBB1_16
.LBB1_26:                               #   in Loop: Header=BB1_25 Depth=1
	addi r10, r0, 1
	add r9, r9, r10 | addi r10, r0, -1
	add r8, r8, r10 | addi r10, r0, 0
	beq r8, r10, .LBB1_27
	jal r0, .LBB1_25
.LBB1_27:
	addi r8, r0, 48
	sb r8, 0(r24) | addi r8, r0, 1
	sw r8, 832(r24)
	jalr r0, r31, 0 | win -1
.LBB1_28:
	add r8, r25, r24 | addi r9, r0, 1
	lbu r8, -1(r8)
	and r8, r8, r9 | addi r9, r0, 0
	beq r8, r9, .LBB1_29
	jal r0, .LBB1_3
.LBB1_29:
	sw r25, 832(r24)
.LBB1_30:
	jalr r0, r31, 0 | win -1
.Lfunc_end1:
	.size	vsa_dec_round, .Lfunc_end1-vsa_dec_round
                                        # -- End function
	.type	.L.str,@object                  # @.str
	.section	.rodata.str1.1,"aMS",@progbits,1
.L.str:
	.asciz	"NAN"
	.size	.L.str, 4

	.type	.L.str.1,@object                # @.str.1
.L.str.1:
	.asciz	"nan"
	.size	.L.str.1, 4

	.type	.L.str.2,@object                # @.str.2
.L.str.2:
	.asciz	"INF"
	.size	.L.str.2, 4

	.type	.L.str.3,@object                # @.str.3
.L.str.3:
	.asciz	"inf"
	.size	.L.str.3, 4

	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
