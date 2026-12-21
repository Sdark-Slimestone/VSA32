	.text
	.file	"stdio_float.c"
	.globl	vsa_emit_float                  # -- Begin function vsa_emit_float
	.p2align	2
	.type	vsa_emit_float,@function
vsa_emit_float:                         # @vsa_emit_float
# %bb.0:
	win 1
	addi r14, r30, -1440 | 	sw r1, -4(r30) | 	addi r1, r24, 0 | 	sw r2, -8(r30)
	sw r3, -12(r30) | 	sw r4, -16(r30) | 	addi r2, r25, 0 | 	lui r8, 524032
	sw r5, -20(r30) | 	sw r6, -24(r30) | 	addi r6, r0, 1 | 	addi r10, r8, 0
	sw r7, -28(r30) | 	addi r7, r0, 0 | 	addi r8, r0, -69 | 	lui r9, 524800
	add r25, r28, r8 | 	lw r4, 8(r2) | 	addi r8, r0, 223 | 	addi r9, r9, -1
	and r8, r28, r8 | 	addi r28, r0, 45 | 	add r9, r10, r9
	and r9, r27, r9 | 	blt r27, r7, .LBB0_4
# %bb.1:
	lbu r11, 0(r2) | 	addi r12, r0, 2 | 	addi r7, r0, 0 | 	addi r28, r0, 43
	and r12, r11, r12 | 	addi r6, r0, 1
	bne r12, r7, .LBB0_4
# %bb.2:
	addi r12, r0, 4 | 	addi r6, r0, 0 | 	addi r7, r0, 1
	and r11, r11, r12 | 	addi r28, r6, 0
	beq r11, r6, .LBB0_4
# %bb.3:
	addi r28, r0, 32 | 	addi r7, r0, 0 | 	addi r6, r0, 1
.LBB0_4:
	addi r11, r0, -1 | 	addi r12, r0, 0
	xor r11, r27, r11
	and r11, r11, r10
	bne r11, r12, .LBB0_17
# %bb.5:
	auipc_hi r11, .L.str | 	addi r8, r0, 255 | 	auipc_hi r10, .L.str.1 | 	auipc_hi r12, .L.str.2
	addi_lo r11, r11, .L.str | 	and r8, r25, r8 | 	addi_lo r10, r10, .L.str.1 | 	addi_lo r12, r12, .L.str.2
	pcmp.i p1, r8, 3, ltu | 	pcmp.i p2, r8, 3, ltu | 	or r9, r26, r9
	psel r10, r11, r10, p1 | 	auipc_hi r11, .L.str.3 | 	pcmp.i p3, r9, 0, eq
	addi_lo r11, r11, .L.str.3
	psel r8, r12, r11, p2 | 	addi r12, r0, 1 | 	addi r11, r0, 0
	psel r9, r8, r10, p3 | 	lw r8, 4(r2) | 	addi r10, r0, -3
	add r10, r8, r10 | 	pcmp.i p4, r8, 4, lt
	psel r8, r10, r11, !p4 | 	lbu r10, 0(r2)
	and r10, r10, r12
	bne r10, r11, .LBB0_14
# %bb.6:
	addi r10, r0, 0
	beq r8, r10, .LBB0_14
# %bb.7:
	addi r11, r0, 0 | 	addi r10, r8, 0
.LBB0_8:                                # =>This Inner Loop Header: Depth=1
	addi r13, r10, 0 | 	addi r16, r0, 0 | 	lw r17, 12(r1) | 	addi r12, r11, 0
	sub r11, r13, r16 | 	addi r10, r0, -1
	sltiu r11, r11, 1 | 	add r10, r13, r10
	sub r11, r12, r11 | 	beq r17, r16, .LBB0_10
# %bb.9:                                #   in Loop: Header=BB0_8 Depth=1
	lui r16, 65536 | 	addi r17, r0, 32
	addi r16, r16, 0
	sb r17, 0(r16) | 	jal r0, .LBB0_13
.LBB0_10:                               #   in Loop: Header=BB0_8 Depth=1
	lw r16, 0(r1) | 	addi r17, r0, 0
	beq r16, r17, .LBB0_13
# %bb.11:                               #   in Loop: Header=BB0_8 Depth=1
	lw r17, 8(r1) | 	lw r18, 4(r1)
	bgeu r17, r18, .LBB0_13
# %bb.12:                               #   in Loop: Header=BB0_8 Depth=1
	add r16, r16, r17 | 	addi r17, r0, 32
	sb r17, 0(r16)
.LBB0_13:                               #   in Loop: Header=BB0_8 Depth=1
	lw r16, 8(r1) | 	addi r17, r0, 1 | 	pcmp.i p1, r12, 0, eq
	add r16, r16, r17 | 	sltu r13, r17, r13
	sw r16, 8(r1) | 	addi r16, r0, 0
	sub r18, r12, r16
	sltu r18, r0, r18
	psel r12, r13, r18, p1
	and r12, r12, r17
	bne r12, r16, .LBB0_8
.LBB0_14:
	addi r10, r0, 0
	bne r7, r10, .LBB0_75
# %bb.15:
	lw r10, 12(r1) | 	addi r11, r0, 0
	beq r10, r11, .LBB0_71
# %bb.16:
	lui r10, 65536
	addi r10, r10, 0
	sb r28, 0(r10) | 	jal r0, .LBB0_74
.LBB0_17:
	addi r11, r0, 20 | 	addi r12, r0, 2047 | 	addi r13, r0, 0
	srl r11, r27, r11
	and r12, r11, r12 | 	or r11, r26, r9
	bne r11, r13, .LBB0_20
# %bb.18:
	addi r11, r0, 0
	bne r12, r11, .LBB0_20
# %bb.19:
	addi r9, r0, 48
	sb r9, -1420(r30) | 	addi r9, r0, 1
	sw r9, -588(r30) | 	jal r0, .LBB0_124
.LBB0_20:
	lui r11, 524800 | 	add r10, r10, r9 | 	pcmp.i p2, r12, 0, eq | 	pcmp.i p1, r12, 0, eq
	addi r11, r11, 0
	add r13, r10, r11 | 	addi r10, r0, -1075
	add r11, r12, r10 | 	addi r10, r0, -1074 | 	psel r16, r9, r13, p2 | 	lui r9, 16
	addi r9, r9, -1 | 	psel r10, r10, r11, p1
	bltu r9, r16, .LBB0_34
# %bb.21:
	addi r17, r0, 24 | 	addi r9, r0, 8 | 	lui r13, 1
	srl r17, r26, r17 | 	sll r9, r16, r9 | 	addi r13, r13, -256
	and r13, r9, r13
	or r13, r13, r17 | 	addi r17, r0, 16
	bltu r16, r17, .LBB0_22
	jal r0, .LBB0_35
.LBB0_22:
	addi r9, r0, 0
	bne r13, r9, .LBB0_36
# %bb.23:
	addi r9, r0, 12 | 	lui r13, 1
	srl r9, r26, r9 | 	addi r13, r13, -1
	and r13, r9, r13 | 	addi r9, r0, 0
.LBB0_24:
	addi r16, r0, 0
	beq r13, r16, .LBB0_26
# %bb.25:
	addi r17, r0, 2 | 	addi r16, r0, 1
	add r16, r9, r16 | 	sll r9, r9, r17 | 	addi r17, r30, -572
	add r9, r17, r9
	sw r13, 0(r9) | 	addi r9, r16, 0
.LBB0_26:
	lui r13, 1 | 	addi r16, r0, 1
	addi r13, r13, -1
	and r13, r26, r13 | 	blt r9, r16, .LBB0_32
# %bb.27:                               # %.preheader28
	addi r17, r9, 0 | 	addi r26, r0, 4 | 	addi r16, r30, -572
	blt r17, r26, .LBB0_31
# %bb.28:
	srwr 8, r0
	srwr 10, r0
	addi r24, r0, 8 | 	addi r23, r13, 0 | 	addi r19, r17, 0 | 	addi r17, r16, 0
	addi r26, r0, 1 | 	srwr 9, r24
.LBB0_29:                               # =>This Inner Loop Header: Depth=1
	lw r16, 0(r17) | 	lui r21, 244 | 	lui r20, 274878 | 	addi r18, r17, 4
	addi r22, r21, 576 | 	slli r21, r16, 12 | 	addi r16, r20, -381 | 	addi r20, r19, -1
	add r21, r21, r23
	mulhu r16, r21, r16
	srli r16, r16, 18
	mul r22, r16, r22
	sub r21, r21, r22
	sw r21, 0(r17) | 	rot 3 | 	bne r19, r26, .LBB0_29
# %bb.30:
	addi r13, r23, 0 | 	srwr 9, r0
	srwr 10, r0
	srwr 8, r0
	jal r0, .LBB0_32
.LBB0_31:                               # =>This Inner Loop Header: Depth=1
	lw r18, 0(r16) | 	addi r19, r0, 12
	sll r18, r18, r19 | 	addi r19, r0, 18
	add r18, r18, r13 | 	lui r13, 274878
	addi r13, r13, -381
	mulhu r13, r18, r13
	srl r13, r13, r19 | 	lui r19, 244
	addi r19, r19, 576
	mul r19, r13, r19
	sub r18, r18, r19
	sw r18, 0(r16) | 	addi r18, r0, -1
	add r17, r17, r18 | 	addi r18, r0, 4
	add r16, r16, r18 | 	addi r18, r0, 0
	beq r17, r18, .LBB0_32
	jal r0, .LBB0_31
.LBB0_32:
	addi r16, r0, 0
	beq r13, r16, .LBB0_42
# %bb.33:
	addi r17, r0, 2 | 	addi r16, r0, 1
	add r16, r9, r16 | 	sll r9, r9, r17 | 	addi r17, r30, -572
	add r9, r17, r9
	sw r13, 0(r9) | 	addi r9, r16, 0 | 	jal r0, .LBB0_44
.LBB0_34:
	addi r9, r0, 8 | 	lui r13, 1
	sll r9, r16, r9 | 	addi r13, r13, -256 | 	addi r16, r0, 24
	and r13, r9, r13 | 	srl r16, r26, r16
	or r13, r13, r16
.LBB0_35:
	lui r16, 524287
	addi r16, r16, 0
	and r9, r9, r16
	or r16, r13, r9 | 	lui r9, 274878 | 	addi r13, r0, 18
	addi r9, r9, -381
	mulhu r9, r16, r9
	srl r13, r9, r13 | 	lui r9, 244
	addi r17, r9, 576
	mul r9, r13, r17
	sub r9, r16, r9
	sw r9, -572(r30) | 	addi r9, r0, 1 | 	bltu r16, r17, .LBB0_37
.LBB0_36:
	addi r17, r0, 2 | 	addi r16, r0, 1
	add r16, r9, r16 | 	sll r9, r9, r17 | 	addi r17, r30, -572
	add r9, r17, r9
	sw r13, 0(r9) | 	addi r9, r16, 0
.LBB0_37:
	addi r13, r0, 12 | 	lui r16, 1 | 	addi r17, r9, 0 | 	addi r27, r0, 4
	srl r13, r26, r13 | 	addi r16, r16, -1
	and r13, r13, r16 | 	addi r16, r30, -572 | 	blt r17, r27, .LBB0_41
# %bb.38:
	srwr 8, r0
	srwr 10, r0
	addi r24, r0, 8 | 	addi r23, r13, 0 | 	addi r19, r17, 0 | 	addi r17, r16, 0
	addi r27, r0, 1 | 	srwr 9, r24
.LBB0_39:                               # =>This Inner Loop Header: Depth=1
	lw r16, 0(r17) | 	lui r21, 244 | 	lui r20, 274878 | 	addi r18, r17, 4
	addi r22, r21, 576 | 	slli r21, r16, 12 | 	addi r16, r20, -381 | 	addi r20, r19, -1
	add r21, r21, r23
	mulhu r16, r21, r16
	srli r16, r16, 18
	mul r22, r16, r22
	sub r21, r21, r22
	sw r21, 0(r17) | 	rot 3 | 	bne r19, r27, .LBB0_39
# %bb.40:
	addi r13, r23, 0 | 	srwr 9, r0
	srwr 10, r0
	srwr 8, r0
	jal r0, .LBB0_24
.LBB0_41:                               # =>This Inner Loop Header: Depth=1
	lw r18, 0(r16) | 	addi r19, r0, 12
	sll r18, r18, r19 | 	addi r19, r0, 18
	add r18, r18, r13 | 	lui r13, 274878
	addi r13, r13, -381
	mulhu r13, r18, r13
	srl r13, r13, r19 | 	lui r19, 244
	addi r19, r19, 576
	mul r19, r13, r19
	sub r18, r18, r19
	sw r18, 0(r16) | 	addi r18, r0, -1
	add r17, r17, r18 | 	addi r18, r0, 4
	add r16, r16, r18 | 	addi r18, r0, 0
	beq r17, r18, .LBB0_24
	jal r0, .LBB0_41
.LBB0_42:
	addi r13, r0, 0
	bne r9, r13, .LBB0_44
# %bb.43:
	addi r9, r0, 0
	sw r9, -572(r30) | 	addi r9, r0, 1
.LBB0_44:
	addi r13, r0, 0
	blt r10, r13, .LBB0_57
# %bb.45:
	addi r10, r0, 1087
	bltu r12, r10, .LBB0_46
	jal r0, .LBB0_53
.LBB0_46:
	addi r12, r0, 1 | 	addi r10, r0, 0
	blt r11, r12, .LBB0_108
# %bb.47:
	addi r12, r0, 1
	blt r9, r12, .LBB0_108
# %bb.48:                               # %.preheader19
	addi r12, r0, 0 | 	addi r10, r30, -572 | 	addi r16, r9, 0
.LBB0_49:                               # =>This Inner Loop Header: Depth=1
	lw r13, 0(r10) | 	addi r17, r0, 18
	sll r13, r13, r11
	add r13, r13, r12 | 	lui r12, 274878
	addi r12, r12, -381
	mulhu r12, r13, r12
	srl r12, r12, r17 | 	lui r17, 244
	addi r17, r17, 576
	mul r17, r12, r17
	sub r17, r13, r17
	sw r17, 0(r10) | 	addi r17, r0, -1
	add r16, r16, r17 | 	addi r17, r0, 4
	add r10, r10, r17 | 	addi r17, r0, 0
	beq r16, r17, .LBB0_50
	jal r0, .LBB0_49
.LBB0_50:
	lui r11, 244 | 	addi r10, r0, 0
	addi r11, r11, 576
	bltu r13, r11, .LBB0_108
	jal r0, .LBB0_107
.LBB0_51:                               #   in Loop: Header=BB0_53 Depth=1
	addi r13, r0, 2 | 	addi r12, r0, 1
	add r12, r9, r12 | 	sll r9, r9, r13 | 	addi r13, r30, -572
	add r9, r13, r9
	sw r11, 0(r9) | 	addi r9, r12, 0
.LBB0_52:                               #   in Loop: Header=BB0_53 Depth=1
	addi r12, r0, 23 | 	addi r11, r0, -12
	add r11, r10, r11 | 	blt r12, r10, .LBB0_53
	jal r0, .LBB0_46
.LBB0_53:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_55 Depth 2
	addi r12, r0, 1 | 	addi r10, r11, 0
	blt r9, r12, .LBB0_52
# %bb.54:                               # %.preheader20
                                        #   in Loop: Header=BB0_53 Depth=1
	addi r11, r0, 0 | 	addi r12, r30, -572 | 	addi r13, r9, 0
.LBB0_55:                               #   Parent Loop BB0_53 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lw r16, 0(r12) | 	addi r17, r0, 12
	sll r16, r16, r17 | 	addi r17, r0, 18
	add r16, r16, r11 | 	lui r11, 274878
	addi r11, r11, -381
	mulhu r11, r16, r11
	srl r11, r11, r17 | 	lui r17, 244
	addi r17, r17, 576
	mul r17, r11, r17
	sub r17, r16, r17
	sw r17, 0(r12) | 	addi r17, r0, -1
	add r13, r13, r17 | 	addi r17, r0, 4
	add r12, r12, r17 | 	addi r17, r0, 0
	beq r13, r17, .LBB0_56
	jal r0, .LBB0_55
.LBB0_56:                               #   in Loop: Header=BB0_53 Depth=1
	lui r12, 244
	addi r12, r12, 576
	bltu r16, r12, .LBB0_52
	jal r0, .LBB0_51
.LBB0_57:
	addi r11, r0, 0 | 	addi r13, r0, 4
	sub r12, r11, r10 | 	addi r11, r0, 3
	and r11, r12, r11 | 	bltu r12, r13, .LBB0_65
# %bb.58:
	addi r13, r0, 2
	srl r12, r12, r13 | 	addi r13, r0, 0
.LBB0_59:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_61 Depth 2
	addi r16, r0, 1
	blt r9, r16, .LBB0_64
# %bb.60:                               # %.preheader26
                                        #   in Loop: Header=BB0_59 Depth=1
	addi r16, r0, 0 | 	addi r17, r30, -572 | 	addi r18, r9, 0
.LBB0_61:                               #   Parent Loop BB0_59 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lw r19, 0(r17) | 	addi r20, r0, 625
	mul r19, r19, r20 | 	addi r20, r0, 18
	add r19, r19, r16 | 	lui r16, 274878
	addi r16, r16, -381
	mulhu r16, r19, r16
	srl r16, r16, r20 | 	lui r20, 244
	addi r20, r20, 576
	mul r20, r16, r20
	sub r20, r19, r20
	sw r20, 0(r17) | 	addi r20, r0, -1
	add r18, r18, r20 | 	addi r20, r0, 4
	add r17, r17, r20 | 	addi r20, r0, 0
	beq r18, r20, .LBB0_62
	jal r0, .LBB0_61
.LBB0_62:                               #   in Loop: Header=BB0_59 Depth=1
	lui r17, 244
	addi r17, r17, 576
	bltu r19, r17, .LBB0_64
# %bb.63:                               #   in Loop: Header=BB0_59 Depth=1
	addi r18, r0, 2 | 	addi r17, r0, 1
	add r17, r9, r17 | 	sll r9, r9, r18 | 	addi r18, r30, -572
	add r9, r18, r9
	sw r16, 0(r9) | 	addi r9, r17, 0
.LBB0_64:                               #   in Loop: Header=BB0_59 Depth=1
	addi r16, r0, 1
	add r13, r13, r16
	bne r13, r12, .LBB0_59
.LBB0_65:
	addi r12, r0, 1
	beq r11, r12, .LBB0_103
# %bb.66:
	addi r12, r0, 2
	beq r11, r12, .LBB0_100
# %bb.67:
	addi r12, r0, 3
	beq r11, r12, .LBB0_68
	jal r0, .LBB0_108
.LBB0_68:
	addi r12, r0, 1 | 	addi r11, r0, 0
	blt r9, r12, .LBB0_123
# %bb.69:                               # %.preheader25
	addi r12, r0, 0 | 	addi r11, r30, -572 | 	addi r13, r9, 0
.LBB0_70:                               # =>This Inner Loop Header: Depth=1
	lw r16, 0(r11) | 	addi r17, r0, 125
	mul r16, r16, r17 | 	addi r17, r0, 18
	add r16, r16, r12 | 	lui r12, 274878
	addi r12, r12, -381
	mulhu r12, r16, r12
	srl r12, r12, r17 | 	lui r17, 244
	addi r17, r17, 576
	mul r17, r12, r17
	sub r17, r16, r17
	sw r17, 0(r11) | 	addi r17, r0, -1
	add r13, r13, r17 | 	addi r17, r0, 4
	add r11, r11, r17 | 	addi r17, r0, 0
	beq r13, r17, .LBB0_106
	jal r0, .LBB0_70
.LBB0_71:
	lw r10, 0(r1) | 	addi r11, r0, 0
	beq r10, r11, .LBB0_74
# %bb.72:
	lw r11, 8(r1) | 	lw r12, 4(r1)
	bgeu r11, r12, .LBB0_74
# %bb.73:
	add r10, r10, r11
	sb r28, 0(r10)
.LBB0_74:
	lw r10, 8(r1) | 	addi r11, r0, 1
	add r10, r10, r11
	sw r10, 8(r1)
.LBB0_75:
	lw r11, 12(r1) | 	addi r12, r0, 0 | 	lbu r10, 0(r9)
	beq r11, r12, .LBB0_77
# %bb.76:
	lui r11, 65536
	addi r11, r11, 0
	sb r10, 0(r11) | 	jal r0, .LBB0_80
.LBB0_77:
	lw r12, 0(r1) | 	addi r13, r0, 0 | 	lw r11, 8(r1)
	bne r12, r13, .LBB0_78
	jal r0, .LBB0_99
.LBB0_78:
	lw r13, 4(r1)
	bgeu r11, r13, .LBB0_80
# %bb.79:
	add r11, r12, r11
	sb r10, 0(r11)
.LBB0_80:
	lw r10, 8(r1) | 	addi r11, r0, 1 | 	lw r12, 12(r1) | 	addi r13, r0, 0
	add r11, r10, r11
	sw r11, 8(r1)
	lbu r10, 1(r9) | 	beq r12, r13, .LBB0_82
# %bb.81:
	lui r11, 65536
	addi r11, r11, 0
	sb r10, 0(r11) | 	jal r0, .LBB0_85
.LBB0_82:
	lw r12, 0(r1) | 	addi r13, r0, 0
	beq r12, r13, .LBB0_85
# %bb.83:
	lw r13, 4(r1)
	bgeu r11, r13, .LBB0_85
# %bb.84:
	add r11, r12, r11
	sb r10, 0(r11)
.LBB0_85:
	lw r10, 8(r1) | 	addi r11, r0, 1 | 	addi r12, r0, 0
	add r10, r10, r11 | 	lw r11, 12(r1)
	sw r10, 8(r1)
	lbu r9, 2(r9) | 	beq r11, r12, .LBB0_87
# %bb.86:
	lui r10, 65536
	addi r10, r10, 0
	sb r9, 0(r10) | 	jal r0, .LBB0_90
.LBB0_87:
	lw r11, 0(r1) | 	addi r12, r0, 0
	beq r11, r12, .LBB0_90
# %bb.88:
	lw r12, 4(r1)
	bgeu r10, r12, .LBB0_90
# %bb.89:
	add r10, r11, r10
	sb r9, 0(r10)
.LBB0_90:
	lw r9, 8(r1) | 	addi r10, r0, 1
	add r9, r9, r10
	sw r9, 8(r1)
	lbu r11, 0(r2)
	and r10, r11, r10 | 	addi r11, r0, 0
	beq r10, r11, .LBB0_267
# %bb.91:
	addi r10, r0, 0
	beq r8, r10, .LBB0_267
# %bb.92:
	addi r10, r0, 0
.LBB0_93:                               # =>This Inner Loop Header: Depth=1
	addi r12, r8, 0 | 	addi r13, r0, 0 | 	lw r16, 12(r1) | 	addi r11, r10, 0
	sub r10, r12, r13 | 	addi r8, r0, -1
	sltiu r10, r10, 1 | 	add r8, r12, r8
	sub r10, r11, r10 | 	beq r16, r13, .LBB0_95
# %bb.94:                               #   in Loop: Header=BB0_93 Depth=1
	lui r9, 65536 | 	addi r13, r0, 32
	addi r9, r9, 0
	sb r13, 0(r9) | 	jal r0, .LBB0_98
.LBB0_95:                               #   in Loop: Header=BB0_93 Depth=1
	lw r13, 0(r1) | 	addi r16, r0, 0
	beq r13, r16, .LBB0_98
# %bb.96:                               #   in Loop: Header=BB0_93 Depth=1
	lw r16, 4(r1)
	bgeu r9, r16, .LBB0_98
# %bb.97:                               #   in Loop: Header=BB0_93 Depth=1
	add r9, r13, r9 | 	addi r13, r0, 32
	sb r13, 0(r9)
.LBB0_98:                               #   in Loop: Header=BB0_93 Depth=1
	addi r16, r0, 0 | 	addi r13, r0, 1 | 	pcmp.i p1, r11, 0, eq | 	lw r9, 8(r1)
	sub r17, r11, r16 | 	sltu r12, r13, r12 | 	add r9, r9, r13
	sltu r17, r0, r17 | 	sw r9, 8(r1)
	psel r11, r12, r17, p1
	and r11, r11, r13
	bne r11, r16, .LBB0_93
	jal r0, .LBB0_267
.LBB0_99:
	addi r10, r0, 1
	add r10, r11, r10
	sw r10, 8(r1) | 	jal r0, .LBB0_85
.LBB0_100:
	addi r12, r0, 1 | 	addi r11, r0, 0
	blt r9, r12, .LBB0_123
# %bb.101:                              # %.preheader24
	addi r12, r0, 0 | 	addi r11, r30, -572 | 	addi r13, r9, 0
.LBB0_102:                              # =>This Inner Loop Header: Depth=1
	lw r16, 0(r11) | 	addi r17, r0, 25
	mul r16, r16, r17 | 	addi r17, r0, 18
	add r16, r16, r12 | 	lui r12, 274878
	addi r12, r12, -381
	mulhu r12, r16, r12
	srl r12, r12, r17 | 	lui r17, 244
	addi r17, r17, 576
	mul r17, r12, r17
	sub r17, r16, r17
	sw r17, 0(r11) | 	addi r17, r0, -1
	add r13, r13, r17 | 	addi r17, r0, 4
	add r11, r11, r17 | 	addi r17, r0, 0
	beq r13, r17, .LBB0_106
	jal r0, .LBB0_102
.LBB0_103:
	addi r12, r0, 1 | 	addi r11, r0, 0
	blt r9, r12, .LBB0_123
# %bb.104:                              # %.preheader23
	addi r12, r0, 0 | 	addi r11, r30, -572 | 	addi r13, r9, 0
.LBB0_105:                              # =>This Inner Loop Header: Depth=1
	lw r16, 0(r11) | 	addi r17, r0, 5
	mul r16, r16, r17 | 	addi r17, r0, 18
	add r16, r16, r12 | 	lui r12, 274878
	addi r12, r12, -381
	mulhu r12, r16, r12
	srl r12, r12, r17 | 	lui r17, 244
	addi r17, r17, 576
	mul r17, r12, r17
	sub r17, r16, r17
	sw r17, 0(r11) | 	addi r17, r0, -1
	add r13, r13, r17 | 	addi r17, r0, 4
	add r11, r11, r17 | 	addi r17, r0, 0
	beq r13, r17, .LBB0_106
	jal r0, .LBB0_105
.LBB0_106:
	lui r11, 244
	addi r11, r11, 576
	bltu r16, r11, .LBB0_108
.LBB0_107:
	addi r13, r0, 2 | 	addi r11, r0, 1
	add r11, r9, r11 | 	sll r9, r9, r13 | 	addi r13, r30, -572
	add r9, r13, r9
	sw r12, 0(r9) | 	addi r9, r11, 0
.LBB0_108:
	addi r12, r0, 1 | 	addi r11, r0, 0
	blt r9, r12, .LBB0_123
# %bb.109:                              # %.preheader17
	addi r11, r0, 0 | 	addi r13, r9, 0
.LBB0_110:                              # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_113 Depth 2
                                        #     Child Loop BB0_118 Depth 2
                                        #     Child Loop BB0_120 Depth 2
	addi r12, r13, 0 | 	addi r13, r0, -1 | 	addi r16, r0, 2 | 	addi r17, r30, -572
	add r13, r12, r13
	sll r16, r13, r16
	add r16, r17, r16
	lw r16, 0(r16) | 	beq r12, r9, .LBB0_111
	jal r0, .LBB0_114
.LBB0_111:                              #   in Loop: Header=BB0_110 Depth=1
	addi r17, r0, 0
	beq r16, r17, .LBB0_115
# %bb.112:                              # %.preheader15
                                        #   in Loop: Header=BB0_110 Depth=1
	addi r17, r0, 0
.LBB0_113:                              #   Parent Loop BB0_110 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r19, r16, 0 | 	lui r16, 838861 | 	addi r18, r0, 3 | 	addi r20, r0, 10
	addi r16, r16, -819 | 	addi r21, r0, 48 | 	addi r22, r30, -580
	mulhu r16, r19, r16
	srl r16, r16, r18
	mul r18, r16, r20
	sub r18, r19, r18
	or r21, r18, r21 | 	addi r18, r0, 1
	add r18, r17, r18 | 	add r17, r22, r17
	sb r21, 0(r17) | 	addi r17, r18, 0 | 	bltu r19, r20, .LBB0_116
	jal r0, .LBB0_113
.LBB0_114:                              #   in Loop: Header=BB0_110 Depth=1
	lui r17, 838861 | 	addi r18, r0, 3 | 	addi r21, r30, -1420
	addi r17, r17, -819 | 	add r21, r21, r11
	mulhu r17, r16, r17
	srl r19, r17, r18 | 	addi r17, r0, 10
	mul r18, r19, r17
	sub r20, r16, r18 | 	addi r18, r0, 48
	or r20, r20, r18
	sb r20, 5(r21) | 	lui r20, 104858
	addi r20, r20, -1638
	mulhu r22, r19, r20
	mul r22, r22, r17
	sub r19, r19, r22 | 	addi r22, r0, 5
	or r19, r19, r18
	sb r19, 4(r21) | 	lui r19, 335544
	addi r19, r19, 1311
	mulhu r19, r16, r19
	srl r19, r19, r22
	mulhu r23, r19, r20
	mul r23, r23, r17
	sub r19, r19, r23 | 	addi r23, r0, 6
	or r19, r19, r18 | 	add r11, r11, r23
	sb r19, 3(r21) | 	lui r19, 67109
	addi r19, r19, -557
	mulhu r19, r16, r19
	srl r19, r19, r23
	mulhu r24, r19, r20
	mul r24, r24, r17
	sub r19, r19, r24 | 	addi r24, r0, 13
	or r19, r19, r18
	sb r19, 2(r21) | 	lui r19, 858993
	addi r19, r19, 1881
	mulhu r19, r16, r19 | 	srl r16, r16, r22
	srl r19, r19, r24
	mulhu r20, r19, r20
	mul r20, r20, r17
	sub r19, r19, r20 | 	addi r20, r0, 19
	or r19, r19, r18
	sb r19, 1(r21) | 	lui r19, 42950
	addi r19, r19, -1339
	mulhu r16, r16, r19 | 	addi r19, r0, 7
	srl r16, r16, r19 | 	lui r19, 13
	addi r19, r19, -819
	mul r19, r16, r19
	srl r19, r19, r20
	mul r17, r19, r17
	sub r16, r16, r17
	or r16, r16, r18
	sb r16, 0(r21) | 	jal r0, .LBB0_122
.LBB0_115:                              #   in Loop: Header=BB0_110 Depth=1
	addi r16, r0, 48 | 	addi r18, r0, 1
	sb r16, -580(r30)
.LBB0_116:                              #   in Loop: Header=BB0_110 Depth=1
	addi r17, r0, -1 | 	addi r26, r0, -1 | 	add r16, r18, r11
	add r17, r18, r17 | 	addi r18, r30, -1420
	sub r24, r17, r26 | 	addi r26, r0, 5 | 	add r11, r18, r11
	blt r24, r26, .LBB0_120
# %bb.117:                              #   in Loop: Header=BB0_110 Depth=1
	srwr 8, r0
	srwr 10, r0
	addi r26, r0, 1 | 	addi r21, r24, -1 | 	addi r24, r0, 8 | 	addi r17, r17, 0
	addi r22, r11, 0 | 	addi r27, r16, 0 | 	srwr 9, r24
	addi r23, r22, 1 | 	addi r18, r17, -1 | 	addi r16, r30, -580
	add r17, r16, r17 | 	rot 3
.LBB0_118:                              #   Parent Loop BB0_110 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lbu r19, 0(r16) | 	addi r16, r30, -580 | 	addi r18, r17, -1 | 	addi r23, r22, 1
	add r17, r16, r17 | 	sb r19, 0(r21) | 	addi r21, r20, -1 | 	rot 3 | 	bne r20, r26, .LBB0_118
# %bb.119:                              #   in Loop: Header=BB0_110 Depth=1
	lbu r19, 0(r16)
	sb r19, 0(r21) | 	rot 3
	srwr 9, r0
	srwr 10, r0
	srwr 8, r0
	addi r16, r27, 0 | 	jal r0, .LBB0_121
.LBB0_120:                              #   Parent Loop BB0_110 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r18, r30, -580 | 	addi r19, r0, 1
	add r18, r18, r17
	lbu r18, 0(r18)
	sb r18, 0(r11) | 	addi r18, r0, -1 | 	add r11, r11, r19
	add r17, r17, r18
	bne r17, r18, .LBB0_120
.LBB0_121:                              #   in Loop: Header=BB0_110 Depth=1
	addi r11, r16, 0
.LBB0_122:                              #   in Loop: Header=BB0_110 Depth=1
	addi r16, r0, 1
	blt r16, r12, .LBB0_110
.LBB0_123:
	sw r11, -588(r30) | 	add r9, r11, r10
.LBB0_124:
	addi r10, r0, 71 | 	sw r9, -584(r30) | 	sw r25, -1424(r30)
	sw r28, -1428(r30) | 	beq r8, r10, .LBB0_128
# %bb.125:
	addi r10, r0, 69
	bne r8, r10, .LBB0_138
# %bb.126:
	addi r8, r0, 6 | 	pcmp.i p1, r4, 0, lt | 	addi r5, r0, 1
	psel r3, r8, r4, p1 | 	addi r8, r30, -1420
	add r9, r3, r5 | 	jal r15, vsa_dec_round
	addi r8, r0, -1 | 	lw r13, -584(r30)
	add r12, r13, r8 | 	addi r8, r0, 0
	blt r8, r3, .LBB0_127
	jal r0, .LBB0_152
.LBB0_127:
	addi r4, r3, 0 | 	jal r0, .LBB0_153
.LBB0_128:
	addi r8, r0, 1 | 	pcmp.i p1, r4, 2, ltu | 	addi r9, r0, 6 | 	pcmp.i p2, r4, 0, lt
	psel r8, r4, r8, !p1
	psel r3, r9, r8, p2 | 	addi r8, r30, -1420
	addi r9, r3, 0 | 	jal r15, vsa_dec_round
	addi r8, r0, -1 | 	lw r13, -584(r30)
	add r12, r13, r8 | 	addi r8, r0, -3
	blt r13, r8, .LBB0_141
# %bb.129:
	bge r3, r13, .LBB0_130
	jal r0, .LBB0_141
.LBB0_130:
	lbu r8, 0(r2) | 	addi r9, r0, 8 | 	sub r4, r3, r13 | 	addi r5, r0, 1
	and r8, r8, r9 | 	addi r9, r0, 0
	bne r8, r9, .LBB0_151
# %bb.131:
	addi r8, r0, 1 | 	addi r5, r0, 0
	blt r4, r8, .LBB0_151
# %bb.132:
	addi r9, r0, 0 | 	addi r10, r0, -1 | 	addi r11, r30, -1420 | 	lw r8, -588(r30)
	sub r9, r9, r13 | 	add r10, r11, r10
.LBB0_133:                              # =>This Inner Loop Header: Depth=1
	addi r11, r0, 1
	blt r3, r11, .LBB0_136
# %bb.134:                              #   in Loop: Header=BB0_133 Depth=1
	blt r8, r3, .LBB0_136
# %bb.135:                              #   in Loop: Header=BB0_133 Depth=1
	add r11, r10, r3 | 	addi r16, r0, 48
	lbu r11, 0(r11)
	bne r11, r16, .LBB0_150
.LBB0_136:                              #   in Loop: Header=BB0_133 Depth=1
	addi r11, r0, -1 | 	addi r16, r0, 1 | 	addi r4, r0, 0
	add r3, r3, r11
	add r11, r9, r3
	add r11, r11, r16
	blt r16, r11, .LBB0_133
# %bb.137:
	addi r5, r4, 0 | 	jal r0, .LBB0_151
.LBB0_138:
	addi r8, r0, 6 | 	pcmp.i p1, r4, 0, lt | 	addi r5, r0, 1
	psel r4, r8, r4, p1 | 	addi r8, r0, 0
	blt r8, r4, .LBB0_140
# %bb.139:
	lbu r8, 0(r2) | 	addi r10, r0, 8
	and r8, r8, r10 | 	addi r10, r0, 3
	srl r5, r8, r10
.LBB0_140:
	add r9, r9, r4 | 	addi r8, r30, -1420 | 	jal r15, vsa_dec_round
	addi r12, r0, 0 | 	lw r13, -584(r30) | 	jal r0, .LBB0_151
.LBB0_141:
	lbu r8, 0(r2) | 	addi r9, r0, 8
	and r8, r8, r9 | 	addi r9, r0, 0
	beq r8, r9, .LBB0_142
	jal r0, .LBB0_147
.LBB0_142:
	lw r8, -588(r30) | 	addi r10, r0, 2 | 	addi r5, r0, 0
	pcmp.r p1, r8, r3, lt
	psel r9, r8, r3, p1
	blt r9, r10, .LBB0_148
# %bb.143:                              # %.preheader9
	addi r10, r0, -1 | 	addi r11, r30, -1420
	add r10, r11, r10
.LBB0_144:                              # =>This Inner Loop Header: Depth=1
	addi r11, r0, -1
	add r16, r9, r11 | 	blt r8, r9, .LBB0_146
# %bb.145:                              #   in Loop: Header=BB0_144 Depth=1
	add r11, r10, r9 | 	addi r18, r0, 48 | 	addi r5, r0, 1
	lbu r17, 0(r11) | 	addi r11, r9, 0
	bne r17, r18, .LBB0_149
.LBB0_146:                              #   in Loop: Header=BB0_144 Depth=1
	addi r11, r0, 1 | 	addi r18, r0, 2 | 	addi r5, r0, 0 | 	addi r9, r16, 0
	add r17, r16, r11
	bltu r18, r17, .LBB0_144
	jal r0, .LBB0_149
.LBB0_147:
	addi r8, r0, -1 | 	addi r5, r0, 1
	add r3, r3, r8 | 	jal r0, .LBB0_153
.LBB0_148:
	addi r11, r9, 0
.LBB0_149:
	addi r8, r0, -1
	add r3, r11, r8 | 	jal r0, .LBB0_153
.LBB0_150:                              # %..loopexit12_crit_edge
	sub r4, r3, r13 | 	addi r5, r0, 1
.LBB0_151:
	addi r18, r0, 1 | 	addi r3, r0, 0 | 	pcmp.i p1, r13, 2, lt | 	addi r9, r0, 31 | 	addi r16, r0, 2
	and r8, r5, r18 | 	add r10, r4, r18 | 	psel r17, r13, r18, !p1 | 	sra r9, r4, r9
	sub r11, r10, r3 | 	pcmp.i p3, r8, 0, ne | 	pcmp.i p2, r8, 0, ne
	sltiu r11, r11, 1 | 	psel r10, r10, r3, p3
	add r9, r9, r11 | 	add r8, r10, r17
	psel r9, r9, r3, p2 | 	sltu r10, r8, r10
	add r9, r9, r10 | 	jal r0, .LBB0_154
.LBB0_152:
	lbu r8, 0(r2) | 	addi r9, r0, 8 | 	addi r3, r4, 0
	and r8, r8, r9 | 	addi r9, r0, 3
	srl r5, r8, r9
.LBB0_153:
	addi r9, r0, 31 | 	addi r8, r0, 1 | 	addi r17, r0, 3 | 	addi r18, r0, 0
	sra r10, r12, r9 | 	and r8, r5, r8 | 	sra r9, r3, r9
	xor r11, r12, r10 | 	pcmp.i p3, r8, 0, ne | 	pcmp.i p2, r8, 0, ne
	sub r10, r11, r10 | 	addi r11, r0, 2
	pcmp.i p1, r10, 100, ltu | 	addi r10, r0, 4
	add r10, r3, r10 | 	psel r16, r17, r11, !p1
	sltu r11, r10, r3 | 	psel r10, r10, r17, p3 | 	addi r17, r18, 0
	add r9, r9, r11 | 	add r8, r10, r16
	psel r9, r9, r18, p2 | 	sltu r10, r8, r10
	add r9, r9, r10
.LBB0_154:
	add r10, r8, r6 | 	lw r11, 4(r2) | 	lbu r21, 0(r2) | 	addi r22, r0, 1
	sltu r8, r10, r8 | 	sltu r20, r10, r11
	add r8, r9, r8 | 	addi r9, r0, 31
	sra r9, r11, r9
	slt r19, r8, r9 | 	pcmp.r p1, r9, r8, eq | 	sub r8, r9, r8 | 	sltu r9, r11, r10
	psel r19, r20, r19, p1 | 	sub r9, r8, r9 | 	sub r8, r11, r10 | 	addi r20, r0, 0
	pcmp.i p2, r19, 0, ne | 	pcmp.i p3, r19, 0, ne | 	addi r19, r0, 17
	psel r10, r9, r20, p2 | 	psel r11, r8, r20, p3 | 	and r19, r21, r19 | 	and r21, r21, r22
	bne r21, r20, .LBB0_164
# %bb.155:
	addi r20, r0, 16
	beq r19, r20, .LBB0_164
# %bb.156:
	addi r20, r0, 0 | 	pcmp.i p1, r10, 0, eq
	sub r22, r11, r20 | 	slt r21, r10, r20
	sltiu r22, r22, 1
	psel r21, r22, r21, p1 | 	addi r22, r0, 1
	and r21, r21, r22
	bne r21, r20, .LBB0_164
# %bb.157:
	addi r20, r8, 0 | 	addi r21, r9, 0
.LBB0_158:                              # =>This Inner Loop Header: Depth=1
	addi r23, r20, 0 | 	addi r24, r0, 0 | 	lw r25, 12(r1) | 	addi r22, r21, 0
	sub r21, r23, r24 | 	addi r20, r0, -1
	sltiu r21, r21, 1 | 	add r20, r23, r20
	sub r21, r22, r21 | 	beq r25, r24, .LBB0_160
# %bb.159:                              #   in Loop: Header=BB0_158 Depth=1
	lui r24, 65536 | 	addi r25, r0, 32
	addi r24, r24, 0
	sb r25, 0(r24) | 	jal r0, .LBB0_163
.LBB0_160:                              #   in Loop: Header=BB0_158 Depth=1
	lw r24, 0(r1) | 	addi r25, r0, 0
	beq r24, r25, .LBB0_163
# %bb.161:                              #   in Loop: Header=BB0_158 Depth=1
	lw r25, 8(r1) | 	lw r26, 4(r1)
	bgeu r25, r26, .LBB0_163
# %bb.162:                              #   in Loop: Header=BB0_158 Depth=1
	add r24, r24, r25 | 	addi r25, r0, 32
	sb r25, 0(r24)
.LBB0_163:                              #   in Loop: Header=BB0_158 Depth=1
	lw r24, 8(r1) | 	addi r25, r0, 1 | 	pcmp.i p1, r22, 0, eq
	add r24, r24, r25 | 	sltu r23, r25, r23
	sw r24, 8(r1) | 	addi r24, r0, 0
	sub r26, r22, r24
	sltu r26, r0, r26
	psel r22, r23, r26, p1
	and r22, r22, r25
	bne r22, r24, .LBB0_158
.LBB0_164:
	addi r20, r0, 0
	bne r7, r20, .LBB0_171
# %bb.165:
	lw r20, 12(r1) | 	addi r21, r0, 0
	beq r20, r21, .LBB0_167
# %bb.166:
	lui r20, 65536 | 	lw r21, -1428(r30)
	addi r20, r20, 0
	sb r21, 0(r20) | 	jal r0, .LBB0_170
.LBB0_167:
	lw r20, 0(r1) | 	addi r21, r0, 0
	beq r20, r21, .LBB0_170
# %bb.168:
	lw r21, 8(r1) | 	lw r22, 4(r1)
	bgeu r21, r22, .LBB0_170
# %bb.169:
	add r20, r20, r21 | 	lw r21, -1428(r30)
	sb r21, 0(r20)
.LBB0_170:
	lw r20, 8(r1) | 	addi r21, r0, 1
	add r20, r20, r21
	sw r20, 8(r1)
.LBB0_171:
	addi r21, r0, 1 | 	lbu r20, 0(r2)
	and r20, r20, r21 | 	addi r21, r0, 16
	bne r19, r21, .LBB0_181
# %bb.172:
	addi r19, r0, 0
	bne r20, r19, .LBB0_181
# %bb.173:
	addi r19, r0, 0 | 	pcmp.i p1, r10, 0, eq
	sub r21, r11, r19 | 	slt r20, r10, r19
	sltiu r21, r21, 1
	psel r20, r21, r20, p1 | 	addi r21, r0, 1
	and r20, r20, r21
	bne r20, r19, .LBB0_181
# %bb.174:
	addi r19, r8, 0 | 	addi r20, r9, 0
.LBB0_175:                              # =>This Inner Loop Header: Depth=1
	addi r22, r19, 0 | 	addi r23, r0, 0 | 	lw r24, 12(r1) | 	addi r21, r20, 0
	sub r20, r22, r23 | 	addi r19, r0, -1
	sltiu r20, r20, 1 | 	add r19, r22, r19
	sub r20, r21, r20 | 	beq r24, r23, .LBB0_177
# %bb.176:                              #   in Loop: Header=BB0_175 Depth=1
	lui r23, 65536 | 	addi r24, r0, 48
	addi r23, r23, 0
	sb r24, 0(r23) | 	jal r0, .LBB0_180
.LBB0_177:                              #   in Loop: Header=BB0_175 Depth=1
	lw r23, 0(r1) | 	addi r24, r0, 0
	beq r23, r24, .LBB0_180
# %bb.178:                              #   in Loop: Header=BB0_175 Depth=1
	lw r24, 8(r1) | 	lw r25, 4(r1)
	bgeu r24, r25, .LBB0_180
# %bb.179:                              #   in Loop: Header=BB0_175 Depth=1
	add r23, r23, r24 | 	addi r24, r0, 48
	sb r24, 0(r23)
.LBB0_180:                              #   in Loop: Header=BB0_175 Depth=1
	lw r23, 8(r1) | 	addi r24, r0, 1 | 	pcmp.i p1, r21, 0, eq
	add r23, r23, r24 | 	sltu r22, r24, r22
	sw r23, 8(r1) | 	addi r23, r0, 0
	sub r25, r21, r23
	sltu r25, r0, r25
	psel r21, r22, r25, p1
	and r21, r21, r24
	bne r21, r23, .LBB0_175
.LBB0_181:
	addi r19, r0, 0
	beq r18, r19, .LBB0_193
# %bb.182:
	addi r12, r0, 1
	blt r13, r12, .LBB0_195
# %bb.183:
	addi r12, r0, 0
	beq r17, r12, .LBB0_248
# %bb.184:
	addi r12, r0, 0 | 	lw r16, -588(r30)
.LBB0_185:                              # =>This Inner Loop Header: Depth=1
	addi r18, r0, 48 | 	bge r12, r16, .LBB0_187
# %bb.186:                              #   in Loop: Header=BB0_185 Depth=1
	addi r18, r30, -1420
	add r18, r18, r12
	lbu r18, 0(r18)
.LBB0_187:                              #   in Loop: Header=BB0_185 Depth=1
	lw r19, 12(r1) | 	addi r20, r0, 0
	beq r19, r20, .LBB0_189
# %bb.188:                              #   in Loop: Header=BB0_185 Depth=1
	lui r19, 65536
	addi r19, r19, 0
	sb r18, 0(r19) | 	jal r0, .LBB0_192
.LBB0_189:                              #   in Loop: Header=BB0_185 Depth=1
	lw r19, 0(r1) | 	addi r20, r0, 0
	beq r19, r20, .LBB0_192
# %bb.190:                              #   in Loop: Header=BB0_185 Depth=1
	lw r20, 8(r1) | 	lw r21, 4(r1)
	bgeu r20, r21, .LBB0_192
# %bb.191:                              #   in Loop: Header=BB0_185 Depth=1
	add r19, r19, r20
	sb r18, 0(r19)
.LBB0_192:                              #   in Loop: Header=BB0_185 Depth=1
	addi r19, r0, 1 | 	lw r18, 8(r1)
	add r12, r12, r19 | 	add r18, r18, r19
	sw r18, 8(r1) | 	bne r17, r12, .LBB0_185
	jal r0, .LBB0_248
.LBB0_193:
	addi r13, r0, 31 | 	addi r19, r0, 48 | 	lbu r18, -1420(r30) | 	addi r20, r0, 0
	sra r13, r12, r13
	xor r17, r12, r13
	sub r13, r17, r13 | 	lw r17, -588(r30)
	pcmp.i p1, r17, 1, lt
	psel r18, r18, r19, !p1 | 	lw r19, 12(r1)
	beq r19, r20, .LBB0_197
# %bb.194:
	lui r19, 65536
	addi r19, r19, 0
	sb r18, 0(r19) | 	jal r0, .LBB0_200
.LBB0_195:
	lw r12, 12(r1) | 	addi r16, r0, 0
	beq r12, r16, .LBB0_244
# %bb.196:
	lui r12, 65536 | 	addi r16, r0, 48
	addi r12, r12, 0
	sb r16, 0(r12) | 	jal r0, .LBB0_247
.LBB0_197:
	lw r19, 0(r1) | 	addi r20, r0, 0
	beq r19, r20, .LBB0_200
# %bb.198:
	lw r20, 8(r1) | 	lw r21, 4(r1)
	bgeu r20, r21, .LBB0_200
# %bb.199:
	add r19, r19, r20
	sb r18, 0(r19)
.LBB0_200:
	lw r18, 8(r1) | 	addi r19, r0, 1 | 	addi r20, r0, 0
	add r18, r18, r19 | 	and r19, r5, r19
	sw r18, 8(r1) | 	beq r19, r20, .LBB0_216
# %bb.201:
	lw r19, 12(r1) | 	addi r20, r0, 0
	beq r19, r20, .LBB0_203
# %bb.202:
	lui r18, 65536 | 	addi r19, r0, 46
	addi r18, r18, 0
	sb r19, 0(r18) | 	jal r0, .LBB0_206
.LBB0_203:
	lw r19, 0(r1) | 	addi r20, r0, 0
	beq r19, r20, .LBB0_206
# %bb.204:
	lw r20, 4(r1)
	bgeu r18, r20, .LBB0_206
# %bb.205:
	add r18, r19, r18 | 	addi r19, r0, 46
	sb r19, 0(r18)
.LBB0_206:
	lw r18, 8(r1) | 	addi r19, r0, 1
	add r18, r18, r19
	sw r18, 8(r1) | 	blt r3, r19, .LBB0_216
# %bb.207:
	addi r19, r0, 1 | 	addi r20, r30, -1420
	or r19, r20, r19 | 	addi r20, r0, 0
.LBB0_208:                              # =>This Inner Loop Header: Depth=1
	addi r21, r0, 1
	add r22, r20, r21 | 	addi r21, r0, 48
	bge r22, r17, .LBB0_210
# %bb.209:                              #   in Loop: Header=BB0_208 Depth=1
	add r21, r19, r20
	lbu r21, 0(r21)
.LBB0_210:                              #   in Loop: Header=BB0_208 Depth=1
	lw r22, 12(r1) | 	addi r23, r0, 0
	beq r22, r23, .LBB0_212
# %bb.211:                              #   in Loop: Header=BB0_208 Depth=1
	lui r18, 65536
	addi r18, r18, 0
	sb r21, 0(r18) | 	jal r0, .LBB0_215
.LBB0_212:                              #   in Loop: Header=BB0_208 Depth=1
	lw r22, 0(r1) | 	addi r23, r0, 0
	beq r22, r23, .LBB0_215
# %bb.213:                              #   in Loop: Header=BB0_208 Depth=1
	lw r23, 4(r1)
	bgeu r18, r23, .LBB0_215
# %bb.214:                              #   in Loop: Header=BB0_208 Depth=1
	add r18, r22, r18
	sb r21, 0(r18)
.LBB0_215:                              #   in Loop: Header=BB0_208 Depth=1
	lw r18, 8(r1) | 	addi r21, r0, 1
	add r18, r18, r21 | 	add r20, r20, r21
	sw r18, 8(r1) | 	bne r3, r20, .LBB0_208
.LBB0_216:
	addi r17, r0, 255 | 	lw r19, -1424(r30) | 	addi r20, r0, 69
	and r17, r19, r17 | 	addi r19, r0, 101
	pcmp.i p1, r17, 3, ltu
	psel r17, r20, r19, p1 | 	lw r19, 12(r1) | 	addi r20, r0, 0
	beq r19, r20, .LBB0_218
# %bb.217:
	lui r18, 65536
	addi r18, r18, 0
	sb r17, 0(r18) | 	jal r0, .LBB0_221
.LBB0_218:
	lw r19, 0(r1) | 	addi r20, r0, 0
	bne r19, r20, .LBB0_219
	jal r0, .LBB0_274
.LBB0_219:
	lw r20, 4(r1)
	bgeu r18, r20, .LBB0_221
# %bb.220:
	add r18, r19, r18
	sb r17, 0(r18)
.LBB0_221:
	lw r17, 8(r1) | 	addi r18, r0, 1 | 	addi r20, r0, 45 | 	lw r19, 12(r1) | 	pcmp.i p1, r12, 0, lt
	add r18, r17, r18 | 	addi r17, r0, 43
	sw r18, 8(r1) | 	psel r17, r20, r17, p1 | 	addi r20, r0, 0
	beq r19, r20, .LBB0_223
# %bb.222:
	lui r18, 65536
	addi r18, r18, 0
	sb r17, 0(r18) | 	jal r0, .LBB0_226
.LBB0_223:
	lw r19, 0(r1) | 	addi r20, r0, 0
	beq r19, r20, .LBB0_226
# %bb.224:
	lw r20, 4(r1)
	bgeu r18, r20, .LBB0_226
# %bb.225:
	add r18, r19, r18
	sb r17, 0(r18)
.LBB0_226:
	lw r17, 8(r1) | 	addi r18, r0, 1
	add r17, r17, r18 | 	addi r18, r0, 0
	sw r17, 8(r1) | 	beq r12, r18, .LBB0_230
# %bb.227:                              # %.preheader
	addi r12, r0, 0
.LBB0_228:                              # =>This Inner Loop Header: Depth=1
	addi r18, r12, 0 | 	addi r19, r13, 0 | 	lui r12, 838861 | 	addi r13, r0, 3
	addi r12, r12, -819 | 	addi r20, r0, 10 | 	addi r21, r0, 48 | 	addi r22, r30, -572
	mulhu r12, r19, r12
	srl r13, r12, r13
	mul r12, r13, r20
	sub r12, r19, r12
	or r21, r12, r21 | 	addi r12, r0, 1
	add r12, r18, r12 | 	add r18, r22, r18
	sb r21, 0(r18) | 	bltu r19, r20, .LBB0_229
	jal r0, .LBB0_228
.LBB0_229:
	bgeu r12, r16, .LBB0_237
	jal r0, .LBB0_231
.LBB0_230:
	addi r12, r0, 48
	sb r12, -572(r30) | 	addi r12, r0, 1
.LBB0_231:                              # =>This Inner Loop Header: Depth=1
	lw r13, 12(r1) | 	addi r18, r0, 0
	beq r13, r18, .LBB0_233
# %bb.232:                              #   in Loop: Header=BB0_231 Depth=1
	lui r13, 65536 | 	addi r17, r0, 48
	addi r13, r13, 0
	sb r17, 0(r13) | 	jal r0, .LBB0_236
.LBB0_233:                              #   in Loop: Header=BB0_231 Depth=1
	lw r13, 0(r1) | 	addi r18, r0, 0
	beq r13, r18, .LBB0_236
# %bb.234:                              #   in Loop: Header=BB0_231 Depth=1
	lw r18, 4(r1)
	bgeu r17, r18, .LBB0_236
# %bb.235:                              #   in Loop: Header=BB0_231 Depth=1
	add r13, r13, r17 | 	addi r17, r0, 48
	sb r17, 0(r13)
.LBB0_236:                              #   in Loop: Header=BB0_231 Depth=1
	lw r13, 8(r1) | 	addi r17, r0, 1
	add r17, r13, r17 | 	addi r13, r0, -1
	add r16, r16, r13 | 	sw r17, 8(r1)
	beq r12, r16, .LBB0_237
	jal r0, .LBB0_231
.LBB0_237:
	addi r13, r0, -1
	add r12, r12, r13
.LBB0_238:                              # =>This Inner Loop Header: Depth=1
	addi r13, r30, -572 | 	lw r16, 12(r1) | 	addi r18, r0, 0
	add r13, r13, r12
	lbu r13, 0(r13) | 	beq r16, r18, .LBB0_240
# %bb.239:                              #   in Loop: Header=BB0_238 Depth=1
	lui r16, 65536
	addi r16, r16, 0
	sb r13, 0(r16) | 	jal r0, .LBB0_243
.LBB0_240:                              #   in Loop: Header=BB0_238 Depth=1
	lw r16, 0(r1) | 	addi r18, r0, 0
	beq r16, r18, .LBB0_243
# %bb.241:                              #   in Loop: Header=BB0_238 Depth=1
	lw r18, 4(r1)
	bgeu r17, r18, .LBB0_243
# %bb.242:                              #   in Loop: Header=BB0_238 Depth=1
	add r16, r16, r17
	sb r13, 0(r16)
.LBB0_243:                              #   in Loop: Header=BB0_238 Depth=1
	lw r13, 8(r1) | 	addi r16, r0, 1
	add r18, r12, r16 | 	add r17, r13, r16 | 	addi r13, r0, -1
	add r13, r12, r13 | 	sw r17, 8(r1)
	addi r12, r13, 0 | 	blt r16, r18, .LBB0_238
	jal r0, .LBB0_265
.LBB0_244:
	lw r12, 0(r1) | 	addi r16, r0, 0
	beq r12, r16, .LBB0_247
# %bb.245:
	lw r16, 8(r1) | 	lw r17, 4(r1)
	bgeu r16, r17, .LBB0_247
# %bb.246:
	add r12, r12, r16 | 	addi r16, r0, 48
	sb r16, 0(r12)
.LBB0_247:
	lw r12, 8(r1) | 	addi r16, r0, 1
	add r12, r12, r16
	sw r12, 8(r1)
.LBB0_248:
	addi r12, r0, 1 | 	addi r16, r0, 0
	and r12, r5, r12
	beq r12, r16, .LBB0_265
# %bb.249:
	lw r12, 12(r1) | 	addi r16, r0, 0
	beq r12, r16, .LBB0_251
# %bb.250:
	lui r12, 65536 | 	addi r16, r0, 46
	addi r12, r12, 0
	sb r16, 0(r12) | 	jal r0, .LBB0_254
.LBB0_251:
	lw r12, 0(r1) | 	addi r16, r0, 0
	beq r12, r16, .LBB0_254
# %bb.252:
	lw r16, 8(r1) | 	lw r17, 4(r1)
	bgeu r16, r17, .LBB0_254
# %bb.253:
	add r12, r12, r16 | 	addi r16, r0, 46
	sb r16, 0(r12)
.LBB0_254:
	lw r12, 8(r1) | 	addi r17, r0, 1
	add r16, r12, r17
	sw r16, 8(r1) | 	blt r4, r17, .LBB0_265
# %bb.255:
	lw r12, -588(r30)
.LBB0_256:                              # =>This Inner Loop Header: Depth=1
	addi r18, r0, 0 | 	addi r17, r0, 48
	blt r13, r18, .LBB0_259
# %bb.257:                              #   in Loop: Header=BB0_256 Depth=1
	bge r13, r12, .LBB0_259
# %bb.258:                              #   in Loop: Header=BB0_256 Depth=1
	addi r17, r30, -1420
	add r17, r17, r13
	lbu r17, 0(r17)
.LBB0_259:                              #   in Loop: Header=BB0_256 Depth=1
	lw r18, 12(r1) | 	addi r19, r0, 0
	beq r18, r19, .LBB0_261
# %bb.260:                              #   in Loop: Header=BB0_256 Depth=1
	lui r16, 65536
	addi r16, r16, 0
	sb r17, 0(r16) | 	jal r0, .LBB0_264
.LBB0_261:                              #   in Loop: Header=BB0_256 Depth=1
	lw r18, 0(r1) | 	addi r19, r0, 0
	beq r18, r19, .LBB0_264
# %bb.262:                              #   in Loop: Header=BB0_256 Depth=1
	lw r19, 4(r1)
	bgeu r16, r19, .LBB0_264
# %bb.263:                              #   in Loop: Header=BB0_256 Depth=1
	add r16, r18, r16
	sb r17, 0(r16)
.LBB0_264:                              #   in Loop: Header=BB0_256 Depth=1
	addi r17, r0, 1 | 	addi r18, r0, -1 | 	lw r16, 8(r1)
	add r4, r4, r18 | 	add r16, r16, r17 | 	add r13, r13, r17 | 	addi r17, r0, 0
	sw r16, 8(r1) | 	beq r4, r17, .LBB0_265
	jal r0, .LBB0_256
.LBB0_265:
	lbu r12, 0(r2) | 	addi r13, r0, 1
	and r12, r12, r13 | 	addi r13, r0, 0
	beq r12, r13, .LBB0_267
# %bb.266:
	addi r12, r0, 0 | 	pcmp.i p1, r10, 0, eq
	sub r11, r11, r12 | 	slt r13, r10, r12
	sltiu r11, r11, 1
	psel r10, r11, r13, p1 | 	addi r11, r0, 1
	and r10, r10, r11
	bne r10, r12, .LBB0_267
	jal r0, .LBB0_270
.LBB0_267:
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.LBB0_268:                              #   in Loop: Header=BB0_270 Depth=1
	add r12, r12, r13 | 	addi r13, r0, 32
	sb r13, 0(r12)
.LBB0_269:                              #   in Loop: Header=BB0_270 Depth=1
	lw r12, 8(r1) | 	addi r13, r0, 1 | 	pcmp.i p1, r10, 0, eq
	add r12, r12, r13 | 	sltu r11, r13, r11
	sw r12, 8(r1) | 	addi r12, r0, 0
	sub r16, r10, r12
	sltu r16, r0, r16
	psel r10, r11, r16, p1
	and r10, r10, r13
	bne r10, r12, .LBB0_270
	jal r0, .LBB0_267
.LBB0_270:                              # =>This Inner Loop Header: Depth=1
	addi r11, r8, 0 | 	addi r12, r0, 0 | 	lw r13, 12(r1) | 	addi r10, r9, 0
	sub r9, r11, r12 | 	addi r8, r0, -1
	sltiu r9, r9, 1 | 	add r8, r11, r8
	sub r9, r10, r9 | 	beq r13, r12, .LBB0_272
# %bb.271:                              #   in Loop: Header=BB0_270 Depth=1
	lui r12, 65536 | 	addi r13, r0, 32
	addi r12, r12, 0
	sb r13, 0(r12) | 	jal r0, .LBB0_269
.LBB0_272:                              #   in Loop: Header=BB0_270 Depth=1
	lw r12, 0(r1) | 	addi r13, r0, 0
	beq r12, r13, .LBB0_269
# %bb.273:                              #   in Loop: Header=BB0_270 Depth=1
	lw r13, 8(r1) | 	lw r16, 4(r1)
	bgeu r13, r16, .LBB0_269
	jal r0, .LBB0_268
.LBB0_274:
	addi r17, r0, 1
	add r17, r18, r17
	sw r17, 8(r1) | 	jal r0, .LBB0_226
.Lfunc_end0:
	.size	vsa_emit_float, .Lfunc_end0-vsa_emit_float
                                        # -- End function
	.p2align	2                               # -- Begin function vsa_dec_round
	.type	vsa_dec_round,@function
vsa_dec_round:                          # @vsa_dec_round
# %bb.0:
	win 1
	lw r8, 832(r24) | 	addi r14, r30, 0
	bge r25, r8, .LBB1_30
# %bb.1:
	addi r9, r0, 0
	blt r9, r25, .LBB1_2
	jal r0, .LBB1_14
.LBB1_2:
	add r9, r24, r25 | 	addi r10, r0, 53
	lbu r9, 0(r9)
	bltu r10, r9, .LBB1_3
	jal r0, .LBB1_17
.LBB1_3:
	addi r8, r0, -1
	add r8, r25, r8
.LBB1_4:                                # =>This Inner Loop Header: Depth=1
	add r9, r24, r8 | 	addi r10, r0, 57
	lbu r9, 0(r9)
	bne r9, r10, .LBB1_21
# %bb.5:                                #   in Loop: Header=BB1_4 Depth=1
	add r9, r24, r8 | 	addi r10, r0, 48
	sb r10, 0(r9) | 	addi r9, r0, -1 | 	addi r10, r0, 1
	add r9, r8, r9 | 	add r11, r8, r10
	addi r8, r9, 0 | 	blt r10, r11, .LBB1_4
# %bb.6:
	addi r8, r0, 49
	sb r8, 0(r24) | 	addi r8, r0, 1
	beq r25, r8, .LBB1_12
# %bb.7:
	addi r8, r0, 2 | 	pcmp.i p1, r25, 3, lt | 	addi r9, r0, -1 | 	addi r11, r0, 6
	psel r8, r25, r8, !p1
	add r8, r8, r9 | 	addi r9, r0, 1
	add r9, r24, r9 | 	blt r8, r11, .LBB1_11
# %bb.8:
	srwr 8, r0
	srwr 10, r0
	addi r10, r0, 8 | 	addi r17, r9, 0 | 	addi r19, r8, 0 | 	addi r11, r0, 1
	srwr 9, r10
.LBB1_9:                                # =>This Inner Loop Header: Depth=1
	addi r16, r0, 48 | 	addi r18, r17, 1 | 	addi r20, r19, -1
	sb r16, 0(r17) | 	rot 3 | 	bne r19, r11, .LBB1_9
# %bb.10:
	srwr 9, r0
	srwr 10, r0
	srwr 8, r0
	jal r0, .LBB1_12
.LBB1_11:                               # =>This Inner Loop Header: Depth=1
	addi r10, r0, 48
	sb r10, 0(r9) | 	addi r10, r0, -1
	add r8, r8, r10 | 	addi r10, r0, 1
	add r9, r9, r10 | 	addi r10, r0, 0
	bne r8, r10, .LBB1_11
.LBB1_12:
	lw r8, 836(r24) | 	addi r9, r0, 1 | 	sw r25, 832(r24)
	add r8, r8, r9
.LBB1_13:
	sw r8, 836(r24)
	win -1
	jalr r0, r15, 0
.LBB1_14:
	addi r9, r0, 0
	blt r25, r9, .LBB1_27
# %bb.15:
	lbu r9, 0(r24) | 	addi r10, r0, 53
	bltu r10, r9, .LBB1_16
	jal r0, .LBB1_22
.LBB1_16:
	addi r8, r0, 49 | 	lw r9, 836(r24)
	sb r8, 0(r24) | 	addi r8, r0, 1
	sw r8, 832(r24) | 	add r8, r9, r8 | 	jal r0, .LBB1_13
.LBB1_17:
	addi r10, r0, 53
	bne r9, r10, .LBB1_29
# %bb.18:
	addi r10, r0, 1 | 	add r9, r25, r24
	add r9, r9, r10 | 	addi r10, r0, -1
	xor r10, r25, r10
	add r8, r10, r8
.LBB1_19:                               # =>This Inner Loop Header: Depth=1
	addi r10, r0, 0
	beq r8, r10, .LBB1_28
# %bb.20:                               #   in Loop: Header=BB1_19 Depth=1
	addi r11, r0, 1 | 	lbu r10, 0(r9)
	add r9, r9, r11 | 	addi r11, r0, -1
	add r8, r8, r11 | 	addi r11, r0, 48
	beq r10, r11, .LBB1_19
	jal r0, .LBB1_3
.LBB1_21:
	addi r10, r0, 1 | 	add r8, r24, r8
	add r9, r9, r10
	sb r9, 0(r8)
	sw r25, 832(r24)
	win -1
	jalr r0, r15, 0
.LBB1_22:
	addi r10, r0, 53
	bne r9, r10, .LBB1_27
# %bb.23:
	addi r9, r0, 2
	blt r8, r9, .LBB1_27
# %bb.24:                               # %.preheader
	addi r9, r0, 1 | 	addi r10, r0, -1
	add r9, r24, r9 | 	add r8, r8, r10
.LBB1_25:                               # =>This Inner Loop Header: Depth=1
	lbu r10, 0(r9) | 	addi r11, r0, 48
	beq r10, r11, .LBB1_26
	jal r0, .LBB1_16
.LBB1_26:                               #   in Loop: Header=BB1_25 Depth=1
	addi r10, r0, 1
	add r9, r9, r10 | 	addi r10, r0, -1
	add r8, r8, r10 | 	addi r10, r0, 0
	beq r8, r10, .LBB1_27
	jal r0, .LBB1_25
.LBB1_27:
	addi r8, r0, 48
	sb r8, 0(r24) | 	addi r8, r0, 1
	sw r8, 832(r24)
	win -1
	jalr r0, r15, 0
.LBB1_28:
	add r8, r25, r24 | 	addi r9, r0, 1
	lbu r8, -1(r8)
	and r8, r8, r9 | 	addi r9, r0, 0
	beq r8, r9, .LBB1_29
	jal r0, .LBB1_3
.LBB1_29:
	sw r25, 832(r24)
.LBB1_30:
	win -1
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
