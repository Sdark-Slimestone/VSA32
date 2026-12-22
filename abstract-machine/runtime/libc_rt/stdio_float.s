	.text
	.file	"stdio_float.c"
	.globl	vsa_emit_float                  # -- Begin function vsa_emit_float
	.p2align	2
	.type	vsa_emit_float,@function
vsa_emit_float:                         # @vsa_emit_float
# %bb.0:
	addi r14, r14, -1456 | addi r26, r0, 45
	sw r30, 8(r14) | addi r30, r14, 1456 | sw r15, 12(r14)
	sw r1, -4(r30) | sw r2, -8(r30) | addi r2, r9, 0 | lui r9, 524800
	addi r9, r9, -1 | sw r3, -12(r30) | sw r4, -16(r30) | addi r1, r8, 0
	lui r8, 524032 | sw r5, -20(r30) | sw r6, -24(r30) | addi r6, r0, 1
	addi r16, r8, 0 | addi r8, r0, -69 | sw r7, -28(r30) | addi r7, r0, 0
	add r9, r16, r9 | add r25, r12, r8 | addi r8, r0, 223 | lw r4, 8(r2)
	and r8, r12, r8 | and r9, r11, r9
	blt r11, r7, .LBB0_4
# %bb.1:
	lbu r12, 0(r2) | addi r13, r0, 2 | addi r7, r0, 0 | addi r26, r0, 43
	and r13, r12, r13 | addi r6, r0, 1
	bne r13, r7, .LBB0_4
# %bb.2:
	addi r13, r0, 4 | addi r6, r0, 0 | addi r7, r0, 1
	and r12, r12, r13 | addi r26, r6, 0
	beq r12, r6, .LBB0_4
# %bb.3:
	addi r26, r0, 32 | addi r7, r0, 0 | addi r6, r0, 1
.LBB0_4:
	addi r12, r0, -1 | addi r13, r0, 0
	xor r12, r11, r12
	and r12, r12, r16
	bne r12, r13, .LBB0_16
# %bb.5:
	auipc_hi r12, .L.str | addi r8, r0, 255 | auipc_hi r13, .L.str.2 | auipc_hi r11, .L.str.1
	addi_lo r12, r12, .L.str | and r8, r25, r8 | addi_lo r13, r13, .L.str.2 | addi_lo r11, r11, .L.str.1
	pcmp.i p2, r8, 3, ltu | pcmp.i p1, r8, 3, ltu | or r9, r10, r9 | addi r10, r0, -3
	psel r11, r12, r11, p1 | auipc_hi r12, .L.str.3 | pcmp.i p3, r9, 0, eq
	addi_lo r12, r12, .L.str.3
	psel r8, r13, r12, p2 | addi r12, r0, 1
	psel r9, r8, r11, p3 | lw r8, 4(r2) | addi r11, r0, 0
	add r10, r8, r10 | pcmp.i p4, r8, 4, lt
	psel r8, r10, r11, !p4 | lbu r10, 0(r2)
	and r10, r10, r12
	bne r10, r11, .LBB0_13
# %bb.6:
	addi r10, r0, 0
	beq r8, r10, .LBB0_13
# %bb.7:
	addi r11, r0, 0 | addi r10, r8, 0
.LBB0_8:                                # =>This Inner Loop Header: Depth=1
	addi r13, r10, 0 | addi r16, r0, 0 | lw r17, 12(r1) | addi r12, r11, 0
	sub r11, r13, r16 | addi r10, r0, -1
	sltiu r11, r11, 1 | add r10, r13, r10
	sub r11, r12, r11
	beq r17, r16, .LBB0_10
# %bb.9:                                #   in Loop: Header=BB0_8 Depth=1
	lui r16, 65536 | addi r17, r0, 32
	addi r16, r16, 0
	sb r17, 0(r16)
	jal r0, .LBB0_12
.LBB0_10:                               #   in Loop: Header=BB0_8 Depth=1
	lw r16, 0(r1) | addi r17, r0, 0
	beq r16, r17, .LBB0_12
# %bb.11:                               #   in Loop: Header=BB0_8 Depth=1
	lw r17, 8(r1) | lw r18, 4(r1)
	pcmp.r p2, r17, r18, geu
	add r16, r16, r17 ? !p2 | addi r17, r0, 32 ? !p2
	sb r17, 0(r16) ? !p2
.LBB0_12:                               #   in Loop: Header=BB0_8 Depth=1
	lw r16, 8(r1) | addi r17, r0, 1 | pcmp.i p1, r12, 0, eq
	add r16, r16, r17 | sltu r13, r17, r13
	sw r16, 8(r1) | addi r16, r0, 0
	sub r18, r12, r16
	sltu r18, r0, r18
	psel r12, r13, r18, p1
	and r12, r12, r17
	bne r12, r16, .LBB0_8
.LBB0_13:
	addi r10, r0, 0
	bne r7, r10, .LBB0_71
# %bb.14:
	lw r10, 12(r1) | addi r11, r0, 0
	beq r10, r11, .LBB0_67
# %bb.15:
	lui r10, 65536
	addi r10, r10, 0
	sb r26, 0(r10)
	jal r0, .LBB0_70
.LBB0_16:
	addi r12, r0, 20
	srl r11, r11, r12 | addi r12, r0, 2047
	and r13, r11, r12 | or r11, r10, r9 | addi r12, r0, 0
	bne r11, r12, .LBB0_19
# %bb.17:
	addi r11, r0, 0
	bne r13, r11, .LBB0_19
# %bb.18:
	addi r9, r0, 48
	sb r9, -1420(r30) | addi r9, r0, 1
	sw r9, -588(r30)
	jal r0, .LBB0_119
.LBB0_19:
	lui r12, 524800 | add r11, r16, r9 | pcmp.i p2, r13, 0, eq | pcmp.i p1, r13, 0, eq
	addi r12, r12, 0
	add r16, r11, r12 | addi r11, r0, -1075
	add r12, r13, r11 | addi r11, r0, -1074 | psel r17, r9, r16, p2 | lui r9, 16
	addi r9, r9, -1 | psel r11, r11, r12, p1
	bltu r9, r17, .LBB0_33
# %bb.20:
	addi r18, r0, 24 | addi r9, r0, 8 | lui r16, 1
	srl r18, r10, r18 | sll r9, r17, r9 | addi r16, r16, -256
	and r16, r9, r16
	or r16, r16, r18 | addi r18, r0, 16
	bltu r17, r18, .LBB0_21
	jal r0, .LBB0_34
.LBB0_21:
	addi r9, r0, 0
	bne r16, r9, .LBB0_35
# %bb.22:
	addi r9, r0, 12 | lui r16, 1
	srl r9, r10, r9 | addi r16, r16, -1
	and r16, r9, r16 | addi r9, r0, 0
.LBB0_23:
	addi r17, r0, 0
	beq r16, r17, .LBB0_25
# %bb.24:
	addi r18, r0, 2 | addi r17, r0, 1
	add r17, r9, r17 | sll r9, r9, r18 | addi r18, r30, -572
	add r9, r18, r9
	sw r16, 0(r9) | addi r9, r17, 0
.LBB0_25:
	lui r16, 1
	addi r16, r16, -1
	and r10, r10, r16 | addi r16, r0, 1
	blt r9, r16, .LBB0_31
# %bb.26:                               # %.preheader28
	addi r17, r9, 0 | addi r27, r0, 3 | addi r16, r30, -572
	blt r17, r27, .LBB0_30
# %bb.27:
	setrot 0, 0, 0, 0, 0, 0
	addi r23, r10, 0 | addi r19, r17, 0 | addi r17, r16, 0 | addi r24, r0, 8
	addi r27, r0, 1 | setrot 0, 8, 0, 0, 0, 0
.LBB0_28:                               # =>This Inner Loop Header: Depth=1
	lw r16, 0(r17) | lui r21, 244 | lui r20, 274878 | addi r18, r17, 4
	addi r22, r21, 576 | slli r21, r16, 12 | addi r16, r20, -381 | addi r20, r19, -1
	add r21, r21, r23
	mulhu r16, r21, r16
	srli r16, r16, 18
	mul r22, r16, r22
	sub r21, r21, r22
	sw r21, 0(r17)
	rot 3 | bne r19, r27, .LBB0_28
# %bb.29:
	addi r10, r23, 0 | setrot 0, 0, 0, 0, 0, 0
	jal r0, .LBB0_31
.LBB0_30:                               # =>This Inner Loop Header: Depth=1
	lw r18, 0(r16) | addi r19, r0, 12
	sll r18, r18, r19 | addi r19, r0, 18
	add r18, r18, r10 | lui r10, 274878
	addi r10, r10, -381
	mulhu r10, r18, r10
	srl r10, r10, r19 | lui r19, 244
	addi r19, r19, 576
	mul r19, r10, r19
	sub r18, r18, r19
	sw r18, 0(r16) | addi r18, r0, -1
	add r17, r17, r18 | addi r18, r0, 4
	add r16, r16, r18 | addi r18, r0, 0
	beq r17, r18, .LBB0_31
	jal r0, .LBB0_30
.LBB0_31:
	addi r16, r0, 0
	beq r10, r16, .LBB0_38
# %bb.32:
	addi r17, r0, 2 | addi r16, r0, 1
	add r16, r9, r16 | sll r9, r9, r17 | addi r17, r30, -572
	add r9, r17, r9
	sw r10, 0(r9) | addi r9, r16, 0
	jal r0, .LBB0_40
.LBB0_33:
	addi r9, r0, 8 | lui r16, 1
	sll r9, r17, r9 | addi r16, r16, -256 | addi r17, r0, 24
	and r16, r9, r16 | srl r17, r10, r17
	or r16, r16, r17
.LBB0_34:
	lui r17, 524287
	addi r17, r17, 0
	and r9, r9, r17
	or r17, r16, r9 | lui r9, 274878 | addi r16, r0, 18
	addi r9, r9, -381
	mulhu r9, r17, r9
	srl r16, r9, r16 | lui r9, 244
	addi r18, r9, 576
	mul r9, r16, r18
	sub r9, r17, r9
	sw r9, -572(r30) | addi r9, r0, 1
	bltu r17, r18, .LBB0_36
.LBB0_35:
	addi r18, r0, 2 | addi r17, r0, 1
	add r17, r9, r17 | sll r9, r9, r18 | addi r18, r30, -572
	add r9, r18, r9
	sw r16, 0(r9) | addi r9, r17, 0
.LBB0_36:
	addi r16, r0, 12 | lui r17, 1 | addi r18, r9, 0
	srl r16, r10, r16 | addi r17, r17, -1
	and r16, r16, r17 | addi r17, r30, -572
.LBB0_37:                               # =>This Inner Loop Header: Depth=1
	lw r19, 0(r17) | addi r20, r0, 12
	sll r19, r19, r20 | addi r20, r0, 18
	add r19, r19, r16 | lui r16, 274878
	addi r16, r16, -381
	mulhu r16, r19, r16
	srl r16, r16, r20 | lui r20, 244
	addi r20, r20, 576
	mul r20, r16, r20
	sub r19, r19, r20
	sw r19, 0(r17) | addi r19, r0, -1
	add r18, r18, r19 | addi r19, r0, 4
	add r17, r17, r19 | addi r19, r0, 0
	beq r18, r19, .LBB0_23
	jal r0, .LBB0_37
.LBB0_38:
	addi r10, r0, 0
	bne r9, r10, .LBB0_40
# %bb.39:
	addi r9, r0, 0
	sw r9, -572(r30) | addi r9, r0, 1
.LBB0_40:
	addi r10, r0, 0
	blt r11, r10, .LBB0_53
# %bb.41:
	addi r10, r0, 1087
	bltu r13, r10, .LBB0_42
	jal r0, .LBB0_49
.LBB0_42:
	addi r10, r0, 1 | addi r11, r0, 0
	blt r12, r10, .LBB0_103
# %bb.43:
	addi r10, r0, 1
	blt r9, r10, .LBB0_103
# %bb.44:                               # %.preheader19
	addi r10, r0, 0 | addi r11, r30, -572 | addi r16, r9, 0
.LBB0_45:                               # =>This Inner Loop Header: Depth=1
	lw r13, 0(r11) | addi r17, r0, 18
	sll r13, r13, r12
	add r13, r13, r10 | lui r10, 274878
	addi r10, r10, -381
	mulhu r10, r13, r10
	srl r10, r10, r17 | lui r17, 244
	addi r17, r17, 576
	mul r17, r10, r17
	sub r17, r13, r17
	sw r17, 0(r11) | addi r17, r0, -1
	add r16, r16, r17 | addi r17, r0, 4
	add r11, r11, r17 | addi r17, r0, 0
	beq r16, r17, .LBB0_46
	jal r0, .LBB0_45
.LBB0_46:
	lui r12, 244 | addi r11, r0, 0
	addi r12, r12, 576
	bltu r13, r12, .LBB0_103
	jal r0, .LBB0_102
.LBB0_47:                               #   in Loop: Header=BB0_49 Depth=1
	addi r13, r0, 2 | addi r12, r0, 1
	add r12, r9, r12 | sll r9, r9, r13 | addi r13, r30, -572
	add r9, r13, r9
	sw r11, 0(r9) | addi r9, r12, 0
.LBB0_48:                               #   in Loop: Header=BB0_49 Depth=1
	addi r11, r0, -12
	add r12, r10, r11 | addi r11, r0, 23
	blt r11, r10, .LBB0_49
	jal r0, .LBB0_42
.LBB0_49:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_51 Depth 2
	addi r11, r0, 1 | addi r10, r12, 0
	blt r9, r11, .LBB0_48
# %bb.50:                               # %.preheader20
                                        #   in Loop: Header=BB0_49 Depth=1
	addi r11, r0, 0 | addi r12, r30, -572 | addi r13, r9, 0
.LBB0_51:                               #   Parent Loop BB0_49 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lw r16, 0(r12) | addi r17, r0, 12
	sll r16, r16, r17 | addi r17, r0, 18
	add r16, r16, r11 | lui r11, 274878
	addi r11, r11, -381
	mulhu r11, r16, r11
	srl r11, r11, r17 | lui r17, 244
	addi r17, r17, 576
	mul r17, r11, r17
	sub r17, r16, r17
	sw r17, 0(r12) | addi r17, r0, -1
	add r13, r13, r17 | addi r17, r0, 4
	add r12, r12, r17 | addi r17, r0, 0
	beq r13, r17, .LBB0_52
	jal r0, .LBB0_51
.LBB0_52:                               #   in Loop: Header=BB0_49 Depth=1
	lui r12, 244
	addi r12, r12, 576
	bltu r16, r12, .LBB0_48
	jal r0, .LBB0_47
.LBB0_53:
	addi r10, r0, 0 | addi r13, r0, 4
	sub r12, r10, r11 | addi r10, r0, 3
	and r10, r12, r10
	bltu r12, r13, .LBB0_61
# %bb.54:
	addi r13, r0, 2
	srl r12, r12, r13 | addi r13, r0, 0
.LBB0_55:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_57 Depth 2
	addi r16, r0, 1
	blt r9, r16, .LBB0_60
# %bb.56:                               # %.preheader26
                                        #   in Loop: Header=BB0_55 Depth=1
	addi r16, r0, 0 | addi r17, r30, -572 | addi r18, r9, 0
.LBB0_57:                               #   Parent Loop BB0_55 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lw r19, 0(r17) | addi r20, r0, 625
	mul r19, r19, r20 | addi r20, r0, 18
	add r19, r19, r16 | lui r16, 274878
	addi r16, r16, -381
	mulhu r16, r19, r16
	srl r16, r16, r20 | lui r20, 244
	addi r20, r20, 576
	mul r20, r16, r20
	sub r20, r19, r20
	sw r20, 0(r17) | addi r20, r0, -1
	add r18, r18, r20 | addi r20, r0, 4
	add r17, r17, r20 | addi r20, r0, 0
	beq r18, r20, .LBB0_58
	jal r0, .LBB0_57
.LBB0_58:                               #   in Loop: Header=BB0_55 Depth=1
	lui r17, 244
	addi r17, r17, 576
	bltu r19, r17, .LBB0_60
# %bb.59:                               #   in Loop: Header=BB0_55 Depth=1
	addi r18, r0, 2 | addi r17, r0, 1
	add r17, r9, r17 | sll r9, r9, r18 | addi r18, r30, -572
	add r9, r18, r9
	sw r16, 0(r9) | addi r9, r17, 0
.LBB0_60:                               #   in Loop: Header=BB0_55 Depth=1
	addi r16, r0, 1
	add r13, r13, r16
	bne r13, r12, .LBB0_55
.LBB0_61:
	addi r12, r0, 1
	beq r10, r12, .LBB0_98
# %bb.62:
	addi r12, r0, 2
	beq r10, r12, .LBB0_95
# %bb.63:
	addi r12, r0, 3
	beq r10, r12, .LBB0_64
	jal r0, .LBB0_103
.LBB0_64:
	addi r12, r0, 1 | addi r10, r0, 0
	blt r9, r12, .LBB0_118
# %bb.65:                               # %.preheader25
	addi r10, r0, 0 | addi r12, r30, -572 | addi r13, r9, 0
.LBB0_66:                               # =>This Inner Loop Header: Depth=1
	lw r16, 0(r12) | addi r17, r0, 125
	mul r16, r16, r17 | addi r17, r0, 18
	add r16, r16, r10 | lui r10, 274878
	addi r10, r10, -381
	mulhu r10, r16, r10
	srl r10, r10, r17 | lui r17, 244
	addi r17, r17, 576
	mul r17, r10, r17
	sub r17, r16, r17
	sw r17, 0(r12) | addi r17, r0, -1
	add r13, r13, r17 | addi r17, r0, 4
	add r12, r12, r17 | addi r17, r0, 0
	beq r13, r17, .LBB0_101
	jal r0, .LBB0_66
.LBB0_67:
	lw r10, 0(r1) | addi r11, r0, 0
	beq r10, r11, .LBB0_70
# %bb.68:
	lw r11, 8(r1) | lw r12, 4(r1)
	bgeu r11, r12, .LBB0_70
# %bb.69:
	add r10, r10, r11
	sb r26, 0(r10)
.LBB0_70:
	lw r10, 8(r1) | addi r11, r0, 1
	add r10, r10, r11
	sw r10, 8(r1)
.LBB0_71:
	lw r11, 12(r1) | addi r12, r0, 0 | lbu r10, 0(r9)
	beq r11, r12, .LBB0_73
# %bb.72:
	lui r11, 65536
	addi r11, r11, 0
	sb r10, 0(r11)
	jal r0, .LBB0_76
.LBB0_73:
	lw r12, 0(r1) | addi r13, r0, 0 | lw r11, 8(r1)
	bne r12, r13, .LBB0_74
	jal r0, .LBB0_94
.LBB0_74:
	lw r13, 4(r1)
	bgeu r11, r13, .LBB0_76
# %bb.75:
	add r11, r12, r11
	sb r10, 0(r11)
.LBB0_76:
	lw r10, 8(r1) | addi r11, r0, 1 | lw r12, 12(r1) | addi r13, r0, 0
	add r11, r10, r11
	sw r11, 8(r1)
	lbu r10, 1(r9)
	beq r12, r13, .LBB0_78
# %bb.77:
	lui r11, 65536
	addi r11, r11, 0
	sb r10, 0(r11)
	jal r0, .LBB0_81
.LBB0_78:
	lw r12, 0(r1) | addi r13, r0, 0
	beq r12, r13, .LBB0_81
# %bb.79:
	lw r13, 4(r1)
	bgeu r11, r13, .LBB0_81
# %bb.80:
	add r11, r12, r11
	sb r10, 0(r11)
.LBB0_81:
	lw r10, 8(r1) | addi r11, r0, 1 | addi r12, r0, 0
	add r10, r10, r11 | lw r11, 12(r1)
	sw r10, 8(r1)
	lbu r9, 2(r9)
	beq r11, r12, .LBB0_83
# %bb.82:
	lui r10, 65536
	addi r10, r10, 0
	sb r9, 0(r10)
	jal r0, .LBB0_86
.LBB0_83:
	lw r11, 0(r1) | addi r12, r0, 0
	beq r11, r12, .LBB0_86
# %bb.84:
	lw r12, 4(r1)
	bgeu r10, r12, .LBB0_86
# %bb.85:
	add r10, r11, r10
	sb r9, 0(r10)
.LBB0_86:
	lw r9, 8(r1) | addi r10, r0, 1
	add r9, r9, r10
	sw r9, 8(r1)
	lbu r11, 0(r2)
	and r10, r11, r10 | addi r11, r0, 0
	beq r10, r11, .LBB0_245
# %bb.87:
	addi r10, r0, 0
	beq r8, r10, .LBB0_245
# %bb.88:
	addi r10, r0, 0
.LBB0_89:                               # =>This Inner Loop Header: Depth=1
	addi r12, r8, 0 | addi r13, r0, 0 | lw r16, 12(r1) | addi r11, r10, 0
	sub r10, r12, r13 | addi r8, r0, -1
	sltiu r10, r10, 1 | add r8, r12, r8
	sub r10, r11, r10
	beq r16, r13, .LBB0_91
# %bb.90:                               #   in Loop: Header=BB0_89 Depth=1
	lui r9, 65536 | addi r13, r0, 32
	addi r9, r9, 0
	sb r13, 0(r9)
	jal r0, .LBB0_93
.LBB0_91:                               #   in Loop: Header=BB0_89 Depth=1
	lw r13, 0(r1) | addi r16, r0, 0
	beq r13, r16, .LBB0_93
# %bb.92:                               #   in Loop: Header=BB0_89 Depth=1
	lw r16, 4(r1)
	pcmp.r p2, r9, r16, geu
	add r9, r13, r9 ? !p2 | addi r13, r0, 32 ? !p2
	sb r13, 0(r9) ? !p2
.LBB0_93:                               #   in Loop: Header=BB0_89 Depth=1
	addi r16, r0, 0 | addi r13, r0, 1 | pcmp.i p1, r11, 0, eq | lw r9, 8(r1)
	sub r17, r11, r16 | sltu r12, r13, r12 | add r9, r9, r13
	sltu r17, r0, r17 | sw r9, 8(r1)
	psel r11, r12, r17, p1
	and r11, r11, r13
	bne r11, r16, .LBB0_89
	jal r0, .LBB0_245
.LBB0_94:
	addi r10, r0, 1
	add r10, r11, r10
	sw r10, 8(r1)
	jal r0, .LBB0_81
.LBB0_95:
	addi r12, r0, 1 | addi r10, r0, 0
	blt r9, r12, .LBB0_118
# %bb.96:                               # %.preheader24
	addi r10, r0, 0 | addi r12, r30, -572 | addi r13, r9, 0
.LBB0_97:                               # =>This Inner Loop Header: Depth=1
	lw r16, 0(r12) | addi r17, r0, 25
	mul r16, r16, r17 | addi r17, r0, 18
	add r16, r16, r10 | lui r10, 274878
	addi r10, r10, -381
	mulhu r10, r16, r10
	srl r10, r10, r17 | lui r17, 244
	addi r17, r17, 576
	mul r17, r10, r17
	sub r17, r16, r17
	sw r17, 0(r12) | addi r17, r0, -1
	add r13, r13, r17 | addi r17, r0, 4
	add r12, r12, r17 | addi r17, r0, 0
	beq r13, r17, .LBB0_101
	jal r0, .LBB0_97
.LBB0_98:
	addi r12, r0, 1 | addi r10, r0, 0
	blt r9, r12, .LBB0_118
# %bb.99:                               # %.preheader23
	addi r10, r0, 0 | addi r12, r30, -572 | addi r13, r9, 0
.LBB0_100:                              # =>This Inner Loop Header: Depth=1
	lw r16, 0(r12) | addi r17, r0, 5
	mul r16, r16, r17 | addi r17, r0, 18
	add r16, r16, r10 | lui r10, 274878
	addi r10, r10, -381
	mulhu r10, r16, r10
	srl r10, r10, r17 | lui r17, 244
	addi r17, r17, 576
	mul r17, r10, r17
	sub r17, r16, r17
	sw r17, 0(r12) | addi r17, r0, -1
	add r13, r13, r17 | addi r17, r0, 4
	add r12, r12, r17 | addi r17, r0, 0
	beq r13, r17, .LBB0_101
	jal r0, .LBB0_100
.LBB0_101:
	lui r12, 244
	addi r12, r12, 576
	bltu r16, r12, .LBB0_103
.LBB0_102:
	addi r13, r0, 2 | addi r12, r0, 1
	add r12, r9, r12 | sll r9, r9, r13 | addi r13, r30, -572
	add r9, r13, r9
	sw r10, 0(r9) | addi r9, r12, 0
.LBB0_103:
	addi r12, r0, 1 | addi r10, r0, 0
	blt r9, r12, .LBB0_118
# %bb.104:                              # %.preheader17
	addi r10, r0, 0 | addi r13, r9, 0
.LBB0_105:                              # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_108 Depth 2
                                        #     Child Loop BB0_113 Depth 2
                                        #     Child Loop BB0_115 Depth 2
	addi r12, r13, 0 | addi r13, r0, -1 | addi r16, r0, 2 | addi r17, r30, -572
	add r13, r12, r13
	sll r16, r13, r16
	add r16, r17, r16
	lw r16, 0(r16)
	beq r12, r9, .LBB0_106
	jal r0, .LBB0_109
.LBB0_106:                              #   in Loop: Header=BB0_105 Depth=1
	addi r17, r0, 0
	beq r16, r17, .LBB0_110
# %bb.107:                              # %.preheader15
                                        #   in Loop: Header=BB0_105 Depth=1
	addi r17, r0, 0
.LBB0_108:                              #   Parent Loop BB0_105 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r19, r16, 0 | lui r16, 838861 | addi r18, r0, 3 | addi r20, r0, 10
	addi r16, r16, -819 | addi r21, r0, 48 | addi r22, r30, -580
	mulhu r16, r19, r16
	srl r16, r16, r18
	mul r18, r16, r20
	sub r18, r19, r18
	or r21, r18, r21 | addi r18, r0, 1
	add r18, r17, r18 | add r17, r22, r17
	sb r21, 0(r17) | addi r17, r18, 0
	bltu r19, r20, .LBB0_111
	jal r0, .LBB0_108
.LBB0_109:                              #   in Loop: Header=BB0_105 Depth=1
	lui r17, 838861 | addi r18, r0, 3 | addi r21, r30, -1420
	addi r17, r17, -819 | add r21, r21, r10
	mulhu r17, r16, r17
	srl r19, r17, r18 | addi r17, r0, 10
	mul r18, r19, r17
	sub r20, r16, r18 | addi r18, r0, 48
	or r20, r20, r18
	sb r20, 5(r21) | lui r20, 104858
	addi r20, r20, -1638
	mulhu r22, r19, r20
	mul r22, r22, r17
	sub r19, r19, r22 | addi r22, r0, 5
	or r19, r19, r18
	sb r19, 4(r21) | lui r19, 335544
	addi r19, r19, 1311
	mulhu r19, r16, r19
	srl r19, r19, r22
	mulhu r23, r19, r20
	mul r23, r23, r17
	sub r19, r19, r23 | addi r23, r0, 6
	or r19, r19, r18 | add r10, r10, r23
	sb r19, 3(r21) | lui r19, 67109
	addi r19, r19, -557
	mulhu r19, r16, r19
	srl r19, r19, r23
	mulhu r24, r19, r20
	mul r24, r24, r17
	sub r19, r19, r24 | addi r24, r0, 13
	or r19, r19, r18
	sb r19, 2(r21) | lui r19, 858993
	addi r19, r19, 1881
	mulhu r19, r16, r19 | srl r16, r16, r22
	srl r19, r19, r24
	mulhu r20, r19, r20
	mul r20, r20, r17
	sub r19, r19, r20 | addi r20, r0, 19
	or r19, r19, r18
	sb r19, 1(r21) | lui r19, 42950
	addi r19, r19, -1339
	mulhu r16, r16, r19 | addi r19, r0, 7
	srl r16, r16, r19 | lui r19, 13
	addi r19, r19, -819
	mul r19, r16, r19
	srl r19, r19, r20
	mul r17, r19, r17
	sub r16, r16, r17
	or r16, r16, r18
	sb r16, 0(r21)
	jal r0, .LBB0_117
.LBB0_110:                              #   in Loop: Header=BB0_105 Depth=1
	addi r16, r0, 48 | addi r18, r0, 1
	sb r16, -580(r30)
.LBB0_111:                              #   in Loop: Header=BB0_105 Depth=1
	addi r17, r0, -1 | addi r27, r0, -1 | add r16, r18, r10
	add r17, r18, r17 | addi r18, r30, -1420
	sub r24, r17, r27 | addi r27, r0, 5 | add r10, r18, r10
	blt r24, r27, .LBB0_115
# %bb.112:                              #   in Loop: Header=BB0_105 Depth=1
	setrot 0, 0, 0, 0, 0, 0
	addi r22, r10, 0 | addi r17, r17, 0 | addi r28, r16, 0 | addi r21, r24, -1
	addi r24, r0, 8 | addi r27, r0, 1 | setrot 0, 8, 0, 0, 0, 0
	addi r16, r30, -580 | addi r18, r17, -1 | addi r23, r22, 1
	add r17, r16, r17 | rot 3
.LBB0_113:                              #   Parent Loop BB0_105 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lbu r19, 0(r16) | addi r16, r30, -580 | addi r18, r17, -1 | addi r23, r22, 1
	add r17, r16, r17 | sb r19, 0(r21) | addi r21, r20, -1
	rot 3 | bne r20, r27, .LBB0_113
# %bb.114:                              #   in Loop: Header=BB0_105 Depth=1
	lbu r19, 0(r16)
	sb r19, 0(r21) | rot 3
	setrot 0, 0, 0, 0, 0, 0
	addi r16, r28, 0
	jal r0, .LBB0_116
.LBB0_115:                              #   Parent Loop BB0_105 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r18, r30, -580 | addi r19, r0, 1
	add r18, r18, r17
	lbu r18, 0(r18)
	sb r18, 0(r10) | addi r18, r0, -1 | add r10, r10, r19
	add r17, r17, r18
	bne r17, r18, .LBB0_115
.LBB0_116:                              #   in Loop: Header=BB0_105 Depth=1
	addi r10, r16, 0
.LBB0_117:                              #   in Loop: Header=BB0_105 Depth=1
	addi r16, r0, 1
	blt r16, r12, .LBB0_105
.LBB0_118:
	sw r10, -588(r30) | add r9, r10, r11
.LBB0_119:
	addi r10, r0, 71 | sw r9, -584(r30) | sw r25, -1424(r30)
	sw r26, -1428(r30)
	beq r8, r10, .LBB0_123
# %bb.120:
	addi r10, r0, 69
	bne r8, r10, .LBB0_133
# %bb.121:
	addi r8, r0, 6 | pcmp.i p1, r4, 0, lt | addi r5, r0, 1
	psel r3, r8, r4, p1 | addi r8, r30, -1420
	add r9, r3, r5
	jal r15, vsa_dec_round
	addi r8, r0, -1 | lw r13, -584(r30)
	add r12, r13, r8 | addi r8, r0, 0
	blt r8, r3, .LBB0_122
	jal r0, .LBB0_147
.LBB0_122:
	addi r4, r3, 0
	jal r0, .LBB0_148
.LBB0_123:
	addi r8, r0, 1 | pcmp.i p1, r4, 2, ltu | addi r9, r0, 6 | pcmp.i p2, r4, 0, lt
	psel r8, r4, r8, !p1
	psel r3, r9, r8, p2 | addi r8, r30, -1420
	addi r9, r3, 0
	jal r15, vsa_dec_round
	addi r8, r0, -1 | lw r13, -584(r30)
	add r12, r13, r8 | addi r8, r0, -3
	blt r13, r8, .LBB0_136
# %bb.124:
	bge r3, r13, .LBB0_125
	jal r0, .LBB0_136
.LBB0_125:
	lbu r8, 0(r2) | addi r9, r0, 8 | sub r4, r3, r13 | addi r5, r0, 1
	and r8, r8, r9 | addi r9, r0, 0
	bne r8, r9, .LBB0_146
# %bb.126:
	addi r8, r0, 1 | addi r5, r0, 0
	blt r4, r8, .LBB0_146
# %bb.127:
	addi r9, r0, 0 | addi r10, r0, -1 | addi r11, r30, -1420 | lw r8, -588(r30)
	sub r9, r9, r13 | add r10, r11, r10
.LBB0_128:                              # =>This Inner Loop Header: Depth=1
	addi r11, r0, 1
	blt r3, r11, .LBB0_131
# %bb.129:                              #   in Loop: Header=BB0_128 Depth=1
	blt r8, r3, .LBB0_131
# %bb.130:                              #   in Loop: Header=BB0_128 Depth=1
	add r11, r10, r3 | addi r16, r0, 48
	lbu r11, 0(r11)
	bne r11, r16, .LBB0_145
.LBB0_131:                              #   in Loop: Header=BB0_128 Depth=1
	addi r11, r0, -1 | addi r16, r0, 1 | addi r4, r0, 0
	add r3, r3, r11
	add r11, r9, r3
	add r11, r11, r16
	blt r16, r11, .LBB0_128
# %bb.132:
	addi r5, r4, 0
	jal r0, .LBB0_146
.LBB0_133:
	addi r8, r0, 6 | pcmp.i p1, r4, 0, lt | addi r5, r0, 1
	psel r4, r8, r4, p1 | addi r8, r0, 0
	blt r8, r4, .LBB0_135
# %bb.134:
	lbu r8, 0(r2) | addi r10, r0, 8
	and r8, r8, r10 | addi r10, r0, 3
	srl r5, r8, r10
.LBB0_135:
	add r9, r9, r4 | addi r8, r30, -1420
	jal r15, vsa_dec_round
	addi r12, r0, 0 | lw r13, -584(r30)
	jal r0, .LBB0_146
.LBB0_136:
	lbu r8, 0(r2) | addi r9, r0, 8
	and r8, r8, r9 | addi r9, r0, 0
	beq r8, r9, .LBB0_137
	jal r0, .LBB0_142
.LBB0_137:
	lw r8, -588(r30) | addi r10, r0, 2 | addi r5, r0, 0
	pcmp.r p1, r8, r3, lt
	psel r9, r8, r3, p1
	blt r9, r10, .LBB0_143
# %bb.138:                              # %.preheader9
	addi r10, r0, -1 | addi r11, r30, -1420
	add r10, r11, r10
.LBB0_139:                              # =>This Inner Loop Header: Depth=1
	addi r11, r0, -1
	add r16, r9, r11
	blt r8, r9, .LBB0_141
# %bb.140:                              #   in Loop: Header=BB0_139 Depth=1
	add r11, r10, r9 | addi r18, r0, 48 | addi r5, r0, 1
	lbu r17, 0(r11) | addi r11, r9, 0
	bne r17, r18, .LBB0_144
.LBB0_141:                              #   in Loop: Header=BB0_139 Depth=1
	addi r11, r0, 1 | addi r18, r0, 2 | addi r5, r0, 0 | addi r9, r16, 0
	add r17, r16, r11
	bltu r18, r17, .LBB0_139
	jal r0, .LBB0_144
.LBB0_142:
	addi r8, r0, -1 | addi r5, r0, 1
	add r3, r3, r8
	jal r0, .LBB0_148
.LBB0_143:
	addi r11, r9, 0
.LBB0_144:
	addi r8, r0, -1
	add r3, r11, r8
	jal r0, .LBB0_148
.LBB0_145:                              # %..loopexit12_crit_edge
	sub r4, r3, r13 | addi r5, r0, 1
.LBB0_146:
	addi r18, r0, 1 | addi r3, r0, 0 | pcmp.i p1, r13, 2, lt | addi r9, r0, 31 | addi r16, r0, 2
	and r8, r5, r18 | add r10, r4, r18 | psel r17, r13, r18, !p1 | sra r9, r4, r9
	sub r11, r10, r3 | pcmp.i p3, r8, 0, ne | pcmp.i p2, r8, 0, ne
	sltiu r11, r11, 1 | psel r10, r10, r3, p3
	add r9, r9, r11 | add r8, r10, r17
	psel r9, r9, r3, p2 | sltu r10, r8, r10
	add r9, r9, r10
	jal r0, .LBB0_149
.LBB0_147:
	lbu r8, 0(r2) | addi r9, r0, 8 | addi r3, r4, 0
	and r8, r8, r9 | addi r9, r0, 3
	srl r5, r8, r9
.LBB0_148:
	addi r9, r0, 31 | addi r8, r0, 1 | addi r17, r0, 3 | addi r18, r0, 0
	sra r10, r12, r9 | and r8, r5, r8 | sra r9, r3, r9
	xor r11, r12, r10 | pcmp.i p3, r8, 0, ne | pcmp.i p2, r8, 0, ne
	sub r10, r11, r10 | addi r11, r0, 2
	pcmp.i p1, r10, 100, ltu | addi r10, r0, 4
	add r10, r3, r10 | psel r16, r17, r11, !p1
	sltu r11, r10, r3 | psel r10, r10, r17, p3 | addi r17, r18, 0
	add r9, r9, r11 | add r8, r10, r16
	psel r9, r9, r18, p2 | sltu r10, r8, r10
	add r9, r9, r10
.LBB0_149:
	add r10, r8, r6 | lw r11, 4(r2) | lbu r21, 0(r2) | addi r22, r0, 1
	sltu r8, r10, r8 | sltu r20, r10, r11
	add r8, r9, r8 | addi r9, r0, 31
	sra r9, r11, r9
	slt r19, r8, r9 | pcmp.r p1, r9, r8, eq | sub r8, r9, r8 | sltu r9, r11, r10
	psel r19, r20, r19, p1 | sub r9, r8, r9 | sub r8, r11, r10 | addi r20, r0, 0
	pcmp.i p2, r19, 0, ne | pcmp.i p3, r19, 0, ne | addi r19, r0, 17
	psel r10, r9, r20, p2 | psel r11, r8, r20, p3 | and r19, r21, r19 | and r21, r21, r22
	bne r21, r20, .LBB0_158
# %bb.150:
	addi r20, r0, 16
	beq r19, r20, .LBB0_158
# %bb.151:
	addi r20, r0, 0 | pcmp.i p1, r10, 0, eq
	sub r22, r11, r20 | slt r21, r10, r20
	sltiu r22, r22, 1
	psel r21, r22, r21, p1 | addi r22, r0, 1
	and r21, r21, r22
	bne r21, r20, .LBB0_158
# %bb.152:
	addi r20, r8, 0 | addi r21, r9, 0
.LBB0_153:                              # =>This Inner Loop Header: Depth=1
	addi r23, r20, 0 | addi r24, r0, 0 | lw r25, 12(r1) | addi r22, r21, 0
	sub r21, r23, r24 | addi r20, r0, -1
	sltiu r21, r21, 1 | add r20, r23, r20
	sub r21, r22, r21
	beq r25, r24, .LBB0_155
# %bb.154:                              #   in Loop: Header=BB0_153 Depth=1
	lui r24, 65536 | addi r25, r0, 32
	addi r24, r24, 0
	sb r25, 0(r24)
	jal r0, .LBB0_157
.LBB0_155:                              #   in Loop: Header=BB0_153 Depth=1
	lw r24, 0(r1) | addi r25, r0, 0
	beq r24, r25, .LBB0_157
# %bb.156:                              #   in Loop: Header=BB0_153 Depth=1
	lw r25, 8(r1) | lw r26, 4(r1)
	pcmp.r p2, r25, r26, geu
	add r24, r24, r25 ? !p2 | addi r25, r0, 32 ? !p2
	sb r25, 0(r24) ? !p2
.LBB0_157:                              #   in Loop: Header=BB0_153 Depth=1
	lw r24, 8(r1) | addi r25, r0, 1 | pcmp.i p1, r22, 0, eq
	add r24, r24, r25 | sltu r23, r25, r23
	sw r24, 8(r1) | addi r24, r0, 0
	sub r26, r22, r24
	sltu r26, r0, r26
	psel r22, r23, r26, p1
	and r22, r22, r25
	bne r22, r24, .LBB0_153
.LBB0_158:
	addi r20, r0, 0
	bne r7, r20, .LBB0_165
# %bb.159:
	lw r20, 12(r1) | addi r21, r0, 0
	beq r20, r21, .LBB0_161
# %bb.160:
	lui r20, 65536 | lw r21, -1428(r30)
	addi r20, r20, 0
	sb r21, 0(r20)
	jal r0, .LBB0_164
.LBB0_161:
	lw r20, 0(r1) | addi r21, r0, 0
	beq r20, r21, .LBB0_164
# %bb.162:
	lw r21, 8(r1) | lw r22, 4(r1)
	bgeu r21, r22, .LBB0_164
# %bb.163:
	add r20, r20, r21 | lw r21, -1428(r30)
	sb r21, 0(r20)
.LBB0_164:
	lw r20, 8(r1) | addi r21, r0, 1
	add r20, r20, r21
	sw r20, 8(r1)
.LBB0_165:
	addi r21, r0, 1 | lbu r20, 0(r2)
	and r20, r20, r21 | addi r21, r0, 16
	bne r19, r21, .LBB0_174
# %bb.166:
	addi r19, r0, 0
	bne r20, r19, .LBB0_174
# %bb.167:
	addi r19, r0, 0 | pcmp.i p1, r10, 0, eq
	sub r21, r11, r19 | slt r20, r10, r19
	sltiu r21, r21, 1
	psel r20, r21, r20, p1 | addi r21, r0, 1
	and r20, r20, r21
	bne r20, r19, .LBB0_174
# %bb.168:
	addi r19, r8, 0 | addi r20, r9, 0
.LBB0_169:                              # =>This Inner Loop Header: Depth=1
	addi r22, r19, 0 | addi r23, r0, 0 | lw r24, 12(r1) | addi r21, r20, 0
	sub r20, r22, r23 | addi r19, r0, -1
	sltiu r20, r20, 1 | add r19, r22, r19
	sub r20, r21, r20
	beq r24, r23, .LBB0_171
# %bb.170:                              #   in Loop: Header=BB0_169 Depth=1
	lui r23, 65536 | addi r24, r0, 48
	addi r23, r23, 0
	sb r24, 0(r23)
	jal r0, .LBB0_173
.LBB0_171:                              #   in Loop: Header=BB0_169 Depth=1
	lw r23, 0(r1) | addi r24, r0, 0
	beq r23, r24, .LBB0_173
# %bb.172:                              #   in Loop: Header=BB0_169 Depth=1
	lw r24, 8(r1) | lw r25, 4(r1)
	pcmp.r p2, r24, r25, geu
	add r23, r23, r24 ? !p2 | addi r24, r0, 48 ? !p2
	sb r24, 0(r23) ? !p2
.LBB0_173:                              #   in Loop: Header=BB0_169 Depth=1
	lw r23, 8(r1) | addi r24, r0, 1 | pcmp.i p1, r21, 0, eq
	add r23, r23, r24 | sltu r22, r24, r22
	sw r23, 8(r1) | addi r23, r0, 0
	sub r25, r21, r23
	sltu r25, r0, r25
	psel r21, r22, r25, p1
	and r21, r21, r24
	bne r21, r23, .LBB0_169
.LBB0_174:
	addi r19, r0, 0
	beq r18, r19, .LBB0_183
# %bb.175:
	addi r12, r0, 1
	blt r13, r12, .LBB0_185
# %bb.176:
	addi r12, r0, 0
	beq r17, r12, .LBB0_231
# %bb.177:
	addi r12, r0, 0 | lw r16, -588(r30)
.LBB0_178:                              # =>This Inner Loop Header: Depth=1
	addi r18, r0, 48 | pcmp.r p1, r12, r16, ge | lw r19, 12(r1) | addi r20, r0, 0
	addi r18, r30, -1420 ? !p1
	add r18, r18, r12 ? !p1
	lbu r18, 0(r18) ? !p1
	beq r19, r20, .LBB0_180
# %bb.179:                              #   in Loop: Header=BB0_178 Depth=1
	lui r19, 65536
	addi r19, r19, 0
	sb r18, 0(r19)
	jal r0, .LBB0_182
.LBB0_180:                              #   in Loop: Header=BB0_178 Depth=1
	lw r19, 0(r1) | addi r20, r0, 0
	beq r19, r20, .LBB0_182
# %bb.181:                              #   in Loop: Header=BB0_178 Depth=1
	lw r20, 8(r1) | lw r21, 4(r1)
	pcmp.r p1, r20, r21, geu
	add r19, r19, r20 ? !p1
	sb r18, 0(r19) ? !p1
.LBB0_182:                              #   in Loop: Header=BB0_178 Depth=1
	addi r19, r0, 1 | lw r18, 8(r1)
	add r12, r12, r19 | add r18, r18, r19
	sw r18, 8(r1)
	bne r17, r12, .LBB0_178
	jal r0, .LBB0_231
.LBB0_183:
	addi r13, r0, 31 | addi r19, r0, 48 | lbu r18, -1420(r30) | addi r20, r0, 0
	sra r13, r12, r13
	xor r17, r12, r13
	sub r13, r17, r13 | lw r17, -588(r30)
	pcmp.i p1, r17, 1, lt
	psel r18, r18, r19, !p1 | lw r19, 12(r1)
	beq r19, r20, .LBB0_187
# %bb.184:
	lui r19, 65536
	addi r19, r19, 0
	sb r18, 0(r19)
	jal r0, .LBB0_190
.LBB0_185:
	lw r12, 12(r1) | addi r16, r0, 0
	beq r12, r16, .LBB0_227
# %bb.186:
	lui r12, 65536 | addi r16, r0, 48
	addi r12, r12, 0
	sb r16, 0(r12)
	jal r0, .LBB0_230
.LBB0_187:
	lw r19, 0(r1) | addi r20, r0, 0
	beq r19, r20, .LBB0_190
# %bb.188:
	lw r20, 8(r1) | lw r21, 4(r1)
	bgeu r20, r21, .LBB0_190
# %bb.189:
	add r19, r19, r20
	sb r18, 0(r19)
.LBB0_190:
	lw r18, 8(r1) | addi r19, r0, 1 | addi r20, r0, 0
	add r18, r18, r19 | and r19, r5, r19
	sw r18, 8(r1)
	beq r19, r20, .LBB0_202
# %bb.191:
	lw r19, 12(r1) | addi r20, r0, 0
	beq r19, r20, .LBB0_193
# %bb.192:
	lui r18, 65536 | addi r19, r0, 46
	addi r18, r18, 0
	sb r19, 0(r18)
	jal r0, .LBB0_196
.LBB0_193:
	lw r19, 0(r1) | addi r20, r0, 0
	beq r19, r20, .LBB0_196
# %bb.194:
	lw r20, 4(r1)
	bgeu r18, r20, .LBB0_196
# %bb.195:
	add r18, r19, r18 | addi r19, r0, 46
	sb r19, 0(r18)
.LBB0_196:
	lw r18, 8(r1) | addi r19, r0, 1
	add r18, r18, r19
	sw r18, 8(r1)
	blt r3, r19, .LBB0_202
# %bb.197:
	addi r19, r0, 1 | addi r20, r30, -1420
	or r19, r20, r19 | addi r20, r0, 0
.LBB0_198:                              # =>This Inner Loop Header: Depth=1
	addi r21, r0, 1 | addi r23, r0, 0
	add r22, r20, r21 | addi r21, r0, 48
	pcmp.r p1, r22, r17, ge | lw r22, 12(r1)
	add r21, r19, r20 ? !p1
	lbu r21, 0(r21) ? !p1
	beq r22, r23, .LBB0_200
# %bb.199:                              #   in Loop: Header=BB0_198 Depth=1
	lui r18, 65536
	addi r18, r18, 0
	sb r21, 0(r18)
	jal r0, .LBB0_201
.LBB0_200:                              #   in Loop: Header=BB0_198 Depth=1
	lw r22, 0(r1) | addi r23, r0, 0
	pcmp.i p2, r22, 0, eq
	lw r23, 4(r1) ? !p2
	pcmp.r p1, r18, r23, geu
	orp p3, p2, p1
	add r18, r22, r18 ? !p3
	sb r21, 0(r18) ? !p3
.LBB0_201:                              #   in Loop: Header=BB0_198 Depth=1
	lw r18, 8(r1) | addi r21, r0, 1
	add r18, r18, r21 | add r20, r20, r21
	sw r18, 8(r1)
	bne r3, r20, .LBB0_198
.LBB0_202:
	addi r17, r0, 255 | lw r19, -1424(r30) | addi r20, r0, 69
	and r17, r19, r17 | addi r19, r0, 101
	pcmp.i p1, r17, 3, ltu
	psel r17, r20, r19, p1 | lw r19, 12(r1) | addi r20, r0, 0
	beq r19, r20, .LBB0_204
# %bb.203:
	lui r18, 65536
	addi r18, r18, 0
	sb r17, 0(r18)
	jal r0, .LBB0_207
.LBB0_204:
	lw r19, 0(r1) | addi r20, r0, 0
	bne r19, r20, .LBB0_205
	jal r0, .LBB0_251
.LBB0_205:
	lw r20, 4(r1)
	bgeu r18, r20, .LBB0_207
# %bb.206:
	add r18, r19, r18
	sb r17, 0(r18)
.LBB0_207:
	lw r17, 8(r1) | addi r18, r0, 1 | addi r20, r0, 45 | lw r19, 12(r1) | pcmp.i p1, r12, 0, lt
	add r18, r17, r18 | addi r17, r0, 43
	sw r18, 8(r1) | psel r17, r20, r17, p1 | addi r20, r0, 0
	beq r19, r20, .LBB0_209
# %bb.208:
	lui r18, 65536
	addi r18, r18, 0
	sb r17, 0(r18)
	jal r0, .LBB0_212
.LBB0_209:
	lw r19, 0(r1) | addi r20, r0, 0
	beq r19, r20, .LBB0_212
# %bb.210:
	lw r20, 4(r1)
	bgeu r18, r20, .LBB0_212
# %bb.211:
	add r18, r19, r18
	sb r17, 0(r18)
.LBB0_212:
	lw r17, 8(r1) | addi r18, r0, 1
	add r17, r17, r18 | addi r18, r0, 0
	sw r17, 8(r1)
	beq r12, r18, .LBB0_216
# %bb.213:                              # %.preheader
	addi r12, r0, 0
.LBB0_214:                              # =>This Inner Loop Header: Depth=1
	addi r18, r12, 0 | addi r19, r13, 0 | lui r12, 838861 | addi r13, r0, 3
	addi r12, r12, -819 | addi r20, r0, 10 | addi r21, r0, 48 | addi r22, r30, -572
	mulhu r12, r19, r12
	srl r13, r12, r13
	mul r12, r13, r20
	sub r12, r19, r12
	or r21, r12, r21 | addi r12, r0, 1
	add r12, r18, r12 | add r18, r22, r18
	sb r21, 0(r18)
	bltu r19, r20, .LBB0_215
	jal r0, .LBB0_214
.LBB0_215:
	bgeu r12, r16, .LBB0_222
	jal r0, .LBB0_217
.LBB0_216:
	addi r12, r0, 48
	sb r12, -572(r30) | addi r12, r0, 1
.LBB0_217:                              # =>This Inner Loop Header: Depth=1
	lw r13, 12(r1) | addi r18, r0, 0
	beq r13, r18, .LBB0_219
# %bb.218:                              #   in Loop: Header=BB0_217 Depth=1
	lui r13, 65536 | addi r17, r0, 48
	addi r13, r13, 0
	sb r17, 0(r13)
	jal r0, .LBB0_221
.LBB0_219:                              #   in Loop: Header=BB0_217 Depth=1
	lw r13, 0(r1) | addi r18, r0, 0
	beq r13, r18, .LBB0_221
# %bb.220:                              #   in Loop: Header=BB0_217 Depth=1
	lw r18, 4(r1)
	pcmp.r p1, r17, r18, geu
	add r13, r13, r17 ? !p1 | addi r17, r0, 48 ? !p1
	sb r17, 0(r13) ? !p1
.LBB0_221:                              #   in Loop: Header=BB0_217 Depth=1
	lw r13, 8(r1) | addi r17, r0, 1
	add r17, r13, r17 | addi r13, r0, -1
	add r16, r16, r13 | sw r17, 8(r1)
	beq r12, r16, .LBB0_222
	jal r0, .LBB0_217
.LBB0_222:
	addi r13, r0, -1
	add r12, r12, r13
.LBB0_223:                              # =>This Inner Loop Header: Depth=1
	addi r13, r30, -572 | lw r16, 12(r1) | addi r18, r0, 0
	add r13, r13, r12
	lbu r13, 0(r13)
	beq r16, r18, .LBB0_225
# %bb.224:                              #   in Loop: Header=BB0_223 Depth=1
	lui r16, 65536
	addi r16, r16, 0
	sb r13, 0(r16)
	jal r0, .LBB0_226
.LBB0_225:                              #   in Loop: Header=BB0_223 Depth=1
	lw r16, 0(r1) | addi r18, r0, 0
	pcmp.i p2, r16, 0, eq
	lw r18, 4(r1) ? !p2
	pcmp.r p1, r17, r18, geu
	orp p3, p2, p1
	add r16, r16, r17 ? !p3
	sb r13, 0(r16) ? !p3
.LBB0_226:                              #   in Loop: Header=BB0_223 Depth=1
	lw r13, 8(r1) | addi r16, r0, 1
	add r18, r12, r16 | add r17, r13, r16 | addi r13, r0, -1
	add r13, r12, r13 | sw r17, 8(r1)
	addi r12, r13, 0
	blt r16, r18, .LBB0_223
	jal r0, .LBB0_243
.LBB0_227:
	lw r12, 0(r1) | addi r16, r0, 0
	beq r12, r16, .LBB0_230
# %bb.228:
	lw r16, 8(r1) | lw r17, 4(r1)
	bgeu r16, r17, .LBB0_230
# %bb.229:
	add r12, r12, r16 | addi r16, r0, 48
	sb r16, 0(r12)
.LBB0_230:
	lw r12, 8(r1) | addi r16, r0, 1
	add r12, r12, r16
	sw r12, 8(r1)
.LBB0_231:
	addi r12, r0, 1 | addi r16, r0, 0
	and r12, r5, r12
	beq r12, r16, .LBB0_243
# %bb.232:
	lw r12, 12(r1) | addi r16, r0, 0
	beq r12, r16, .LBB0_234
# %bb.233:
	lui r12, 65536 | addi r16, r0, 46
	addi r12, r12, 0
	sb r16, 0(r12)
	jal r0, .LBB0_237
.LBB0_234:
	lw r12, 0(r1) | addi r16, r0, 0
	beq r12, r16, .LBB0_237
# %bb.235:
	lw r16, 8(r1) | lw r17, 4(r1)
	bgeu r16, r17, .LBB0_237
# %bb.236:
	add r12, r12, r16 | addi r16, r0, 46
	sb r16, 0(r12)
.LBB0_237:
	lw r12, 8(r1) | addi r17, r0, 1
	add r16, r12, r17
	sw r16, 8(r1)
	blt r4, r17, .LBB0_243
# %bb.238:
	lw r12, -588(r30)
.LBB0_239:                              # =>This Inner Loop Header: Depth=1
	pcmp.i p2, r13, 0, lt | pcmp.r p1, r13, r12, ge | addi r17, r0, 48 | addi r18, r0, 0 | addi r19, r0, 0
	orp p3, p2, p1 | lw r18, 12(r1)
	addi r17, r30, -1420 ? !p3
	add r17, r17, r13 ? !p3
	lbu r17, 0(r17) ? !p3
	beq r18, r19, .LBB0_241
# %bb.240:                              #   in Loop: Header=BB0_239 Depth=1
	lui r16, 65536
	addi r16, r16, 0
	sb r17, 0(r16)
	jal r0, .LBB0_242
.LBB0_241:                              #   in Loop: Header=BB0_239 Depth=1
	lw r18, 0(r1) | addi r19, r0, 0
	pcmp.i p2, r18, 0, eq
	lw r19, 4(r1) ? !p2
	pcmp.r p1, r16, r19, geu
	orp p3, p2, p1
	add r16, r18, r16 ? !p3
	sb r17, 0(r16) ? !p3
.LBB0_242:                              #   in Loop: Header=BB0_239 Depth=1
	addi r17, r0, 1 | addi r18, r0, -1 | lw r16, 8(r1)
	add r4, r4, r18 | add r16, r16, r17 | add r13, r13, r17 | addi r17, r0, 0
	sw r16, 8(r1)
	beq r4, r17, .LBB0_243
	jal r0, .LBB0_239
.LBB0_243:
	lbu r12, 0(r2) | addi r13, r0, 1
	and r12, r12, r13 | addi r13, r0, 0
	beq r12, r13, .LBB0_245
# %bb.244:
	addi r12, r0, 0 | pcmp.i p1, r10, 0, eq
	sub r11, r11, r12 | slt r13, r10, r12
	sltiu r11, r11, 1
	psel r10, r11, r13, p1 | addi r11, r0, 1
	and r10, r10, r11
	bne r10, r12, .LBB0_245
	jal r0, .LBB0_247
.LBB0_245:
	lw r15, 12(r14) | lw r7, -28(r30)
	lw r6, -24(r30) | lw r5, -20(r30)
	lw r4, -16(r30) | lw r3, -12(r30)
	lw r2, -8(r30) | lw r1, -4(r30)
	lw r30, 8(r14) | addi r14, r14, 1456
	jalr r0, r15, 0
.LBB0_246:                              #   in Loop: Header=BB0_247 Depth=1
	lw r12, 8(r1) | addi r13, r0, 1 | pcmp.i p1, r10, 0, eq
	add r12, r12, r13 | sltu r11, r13, r11
	sw r12, 8(r1) | addi r12, r0, 0
	sub r16, r10, r12
	sltu r16, r0, r16
	psel r10, r11, r16, p1
	and r10, r10, r13
	bne r10, r12, .LBB0_247
	jal r0, .LBB0_245
.LBB0_247:                              # =>This Inner Loop Header: Depth=1
	addi r11, r8, 0 | addi r12, r0, 0 | lw r13, 12(r1) | addi r10, r9, 0
	sub r9, r11, r12 | addi r8, r0, -1
	sltiu r9, r9, 1 | add r8, r11, r8
	sub r9, r10, r9
	beq r13, r12, .LBB0_249
# %bb.248:                              #   in Loop: Header=BB0_247 Depth=1
	lui r12, 65536 | addi r13, r0, 32
	addi r12, r12, 0
	sb r13, 0(r12)
	jal r0, .LBB0_246
.LBB0_249:                              #   in Loop: Header=BB0_247 Depth=1
	lw r12, 0(r1) | addi r13, r0, 0
	beq r12, r13, .LBB0_246
# %bb.250:                              #   in Loop: Header=BB0_247 Depth=1
	lw r13, 8(r1) | lw r16, 4(r1)
	pcmp.r p2, r13, r16, geu
	add r12, r12, r13 ? !p2 | addi r13, r0, 32 ? !p2
	sb r13, 0(r12) ? !p2
	jal r0, .LBB0_246
.LBB0_251:
	addi r17, r0, 1
	add r17, r18, r17
	sw r17, 8(r1)
	jal r0, .LBB0_212
.Lfunc_end0:
	.size	vsa_emit_float, .Lfunc_end0-vsa_emit_float
                                        # -- End function
	.p2align	2                               # -- Begin function vsa_dec_round
	.type	vsa_dec_round,@function
vsa_dec_round:                          # @vsa_dec_round
# %bb.0:
	addi r14, r14, -16
	sw r30, 8(r14) | addi r30, r14, 16
	lw r10, 832(r8)
	bge r9, r10, .LBB1_29
# %bb.1:
	addi r11, r0, 0
	blt r11, r9, .LBB1_2
	jal r0, .LBB1_13
.LBB1_2:
	add r11, r8, r9 | addi r12, r0, 53
	lbu r11, 0(r11)
	bltu r12, r11, .LBB1_3
	jal r0, .LBB1_16
.LBB1_3:
	addi r10, r0, -1
	add r10, r9, r10
.LBB1_4:                                # =>This Inner Loop Header: Depth=1
	add r11, r8, r10 | addi r12, r0, 57
	lbu r11, 0(r11)
	bne r11, r12, .LBB1_20
# %bb.5:                                #   in Loop: Header=BB1_4 Depth=1
	add r11, r8, r10 | addi r12, r0, 48
	sb r12, 0(r11) | addi r11, r0, -1 | addi r12, r0, 1
	add r11, r10, r11 | add r13, r10, r12
	addi r10, r11, 0
	blt r12, r13, .LBB1_4
# %bb.6:
	addi r10, r0, 49
	sb r10, 0(r8) | addi r10, r0, 1
	beq r9, r10, .LBB1_12
# %bb.7:
	addi r10, r0, 2 | pcmp.i p1, r9, 3, lt | addi r11, r0, -1 | addi r13, r0, 4
	psel r10, r9, r10, !p1
	add r10, r10, r11 | addi r11, r0, 1
	add r11, r8, r11
	blt r10, r13, .LBB1_11
# %bb.8:
	setrot 0, 0, 0, 0, 0, 0
	addi r17, r11, 0 | addi r19, r10, 0 | addi r12, r0, 8 | addi r13, r0, 1 | setrot 0, 8, 0, 0, 0, 0
.LBB1_9:                                # =>This Inner Loop Header: Depth=1
	addi r16, r0, 48 | addi r18, r17, 1 | addi r20, r19, -1
	sb r16, 0(r17)
	rot 3 | bne r19, r13, .LBB1_9
# %bb.10:
	setrot 0, 0, 0, 0, 0, 0
	jal r0, .LBB1_12
.LBB1_11:                               # =>This Inner Loop Header: Depth=1
	addi r12, r0, 48
	sb r12, 0(r11) | addi r12, r0, -1
	add r10, r10, r12 | addi r12, r0, 1
	add r11, r11, r12 | addi r12, r0, 0
	bne r10, r12, .LBB1_11
.LBB1_12:
	addi r10, r0, 1 | sw r9, 832(r8) | lw r9, 836(r8)
	add r9, r9, r10
	sw r9, 836(r8)
	jal r0, .LBB1_29
.LBB1_13:
	addi r11, r0, 0
	blt r9, r11, .LBB1_26
# %bb.14:
	lbu r9, 0(r8) | addi r11, r0, 53
	bltu r11, r9, .LBB1_15
	jal r0, .LBB1_21
.LBB1_15:
	addi r9, r0, 49 | lw r10, 836(r8)
	sb r9, 0(r8) | addi r9, r0, 1
	sw r9, 832(r8) | add r9, r10, r9
	sw r9, 836(r8)
	jal r0, .LBB1_29
.LBB1_16:
	addi r12, r0, 53
	bne r11, r12, .LBB1_28
# %bb.17:
	addi r12, r0, 1 | add r11, r9, r8
	add r11, r11, r12 | addi r12, r0, -1
	xor r12, r9, r12
	add r10, r12, r10
.LBB1_18:                               # =>This Inner Loop Header: Depth=1
	addi r12, r0, 0
	beq r10, r12, .LBB1_27
# %bb.19:                               #   in Loop: Header=BB1_18 Depth=1
	addi r13, r0, 1 | lbu r12, 0(r11)
	add r11, r11, r13 | addi r13, r0, -1
	add r10, r10, r13 | addi r13, r0, 48
	beq r12, r13, .LBB1_18
	jal r0, .LBB1_3
.LBB1_20:
	addi r12, r0, 1 | add r10, r8, r10
	add r11, r11, r12
	sb r11, 0(r10)
	sw r9, 832(r8)
	jal r0, .LBB1_29
.LBB1_21:
	addi r11, r0, 53
	bne r9, r11, .LBB1_26
# %bb.22:
	addi r9, r0, 2
	blt r10, r9, .LBB1_26
# %bb.23:                               # %.preheader
	addi r9, r0, 1 | addi r11, r0, -1
	add r9, r8, r9 | add r10, r10, r11
.LBB1_24:                               # =>This Inner Loop Header: Depth=1
	lbu r11, 0(r9) | addi r12, r0, 48
	beq r11, r12, .LBB1_25
	jal r0, .LBB1_15
.LBB1_25:                               #   in Loop: Header=BB1_24 Depth=1
	addi r11, r0, 1
	add r9, r9, r11 | addi r11, r0, -1
	add r10, r10, r11 | addi r11, r0, 0
	beq r10, r11, .LBB1_26
	jal r0, .LBB1_24
.LBB1_26:
	addi r9, r0, 48
	sb r9, 0(r8) | addi r9, r0, 1
	sw r9, 832(r8)
	jal r0, .LBB1_29
.LBB1_27:
	add r10, r9, r8 | addi r11, r0, 1
	lbu r10, -1(r10)
	and r10, r10, r11 | addi r11, r0, 0
	beq r10, r11, .LBB1_28
	jal r0, .LBB1_3
.LBB1_28:
	sw r9, 832(r8)
.LBB1_29:
	lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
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
