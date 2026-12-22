	.text
	.file	"stdio.c"
	.globl	vprintf                         # -- Begin function vprintf
	.p2align	2
	.type	vprintf,@function
vprintf:                                # @vprintf
# %bb.0:
	addi r14, r14, -32 | addi r10, r0, 0 | addi r11, r9, 0 | addi r9, r8, 0
	sw r30, 8(r14) | addi r30, r14, 32 | sw r15, 12(r14)
	sw r10, -16(r30) | sw r10, -12(r30)
	sw r10, -8(r30) | addi r10, r0, 1
	sw r10, -4(r30) | addi r10, r30, -16
	addi r8, r10, 0 | addi r10, r11, 0
	jal r15, vsa_vformat
	lw r15, 12(r14) | lw r30, 8(r14) | addi r14, r14, 32
	jalr r0, r15, 0
.Lfunc_end0:
	.size	vprintf, .Lfunc_end0-vprintf
                                        # -- End function
	.p2align	2                               # -- Begin function vsa_vformat
	.type	vsa_vformat,@function
vsa_vformat:                            # @vsa_vformat
# %bb.0:
	addi r14, r14, -64
	sw r30, 8(r14) | addi r30, r14, 64 | sw r15, 12(r14)
	sw r1, -4(r30) | sw r2, -8(r30)
	sw r3, -12(r30) | sw r4, -16(r30)
.LBB1_1:                                # =>This Loop Header: Depth=1
                                        #     Child Loop BB1_2 Depth 2
                                        #     Child Loop BB1_11 Depth 2
                                        #     Child Loop BB1_31 Depth 2
                                        #     Child Loop BB1_41 Depth 2
                                        #     Child Loop BB1_44 Depth 2
                                        #     Child Loop BB1_93 Depth 2
                                        #     Child Loop BB1_109 Depth 2
	addi r11, r0, 2
	add r11, r9, r11
.LBB1_2:                                #   Parent Loop BB1_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lbu r12, 0(r9) | addi r13, r0, 0
	beq r12, r13, .LBB1_141
# %bb.3:                                #   in Loop: Header=BB1_2 Depth=2
	addi r13, r0, 37
	beq r12, r13, .LBB1_10
# %bb.4:                                #   in Loop: Header=BB1_2 Depth=2
	addi r13, r0, 1 | addi r16, r0, 0
	add r9, r9, r13 | lw r13, 12(r8)
	beq r13, r16, .LBB1_6
# %bb.5:                                #   in Loop: Header=BB1_2 Depth=2
	lui r13, 65536
	addi r13, r13, 0
	sb r12, 0(r13)
	jal r0, .LBB1_9
.LBB1_6:                                #   in Loop: Header=BB1_2 Depth=2
	lw r13, 0(r8) | addi r16, r0, 0
	beq r13, r16, .LBB1_9
# %bb.7:                                #   in Loop: Header=BB1_2 Depth=2
	lw r16, 8(r8) | lw r17, 4(r8)
	pcmp.r p1, r16, r17, geu
	add r13, r13, r16 ? !p1
	sb r12, 0(r13) ? !p1
.LBB1_9:                                #   in Loop: Header=BB1_2 Depth=2
	lw r12, 8(r8) | addi r13, r0, 1
	add r12, r12, r13 | add r11, r11, r13
	sw r12, 8(r8)
	jal r0, .LBB1_2
.LBB1_10:                               #   in Loop: Header=BB1_1 Depth=1
	addi r13, r0, 0 | addi r9, r0, -1
	sb r13, -32(r30) | sw r13, -28(r30)
	sw r9, -24(r30) | sw r13, -20(r30)
.LBB1_11:                               #   Parent Loop BB1_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lbu r9, -1(r11) | addi r12, r0, 42
	blt r12, r9, .LBB1_18
	jal r0, .LBB1_12
.LBB1_18:                               #   in Loop: Header=BB1_11 Depth=2
	addi r12, r0, 43
	beq r9, r12, .LBB1_25
# %bb.19:                               #   in Loop: Header=BB1_11 Depth=2
	addi r12, r0, 45
	beq r9, r12, .LBB1_23
# %bb.20:                               #   in Loop: Header=BB1_11 Depth=2
	addi r12, r0, 48
	beq r9, r12, .LBB1_29
	jal r0, .LBB1_21
.LBB1_29:                               #   in Loop: Header=BB1_11 Depth=2
	addi r9, r0, 16
	jal r0, .LBB1_24
.LBB1_12:                               #   in Loop: Header=BB1_11 Depth=2
	addi r12, r0, 32
	beq r9, r12, .LBB1_27
# %bb.13:                               #   in Loop: Header=BB1_11 Depth=2
	addi r12, r0, 35
	beq r9, r12, .LBB1_28
	jal r0, .LBB1_14
.LBB1_28:                               #   in Loop: Header=BB1_11 Depth=2
	addi r9, r0, 8
	jal r0, .LBB1_24
.LBB1_27:                               #   in Loop: Header=BB1_11 Depth=2
	addi r9, r0, 4
	jal r0, .LBB1_24
.LBB1_23:                               #   in Loop: Header=BB1_11 Depth=2
	addi r9, r0, 1
.LBB1_24:                               #   in Loop: Header=BB1_11 Depth=2
	or r13, r13, r9
	sb r13, -32(r30)
	jal r0, .LBB1_26
.LBB1_25:                               #   in Loop: Header=BB1_11 Depth=2
	addi r9, r0, 2
	or r13, r13, r9
	sb r13, -32(r30)
.LBB1_26:                               #   in Loop: Header=BB1_11 Depth=2
	addi r9, r0, 1
	add r11, r11, r9
	jal r0, .LBB1_11
.LBB1_14:                               #   in Loop: Header=BB1_1 Depth=1
	addi r12, r0, 42
	beq r9, r12, .LBB1_15
	jal r0, .LBB1_21
.LBB1_15:                               #   in Loop: Header=BB1_1 Depth=1
	addi r9, r0, 4 | lw r16, 0(r10)
	add r2, r10, r9 | addi r9, r0, -1
	blt r9, r16, .LBB1_17
# %bb.16:                               #   in Loop: Header=BB1_1 Depth=1
	lui r12, 24414 | addi r9, r0, 1 | lui r10, 499874
	addi r12, r12, 256 | addi r10, r10, -257 | or r13, r13, r9 | addi r9, r0, 0
	sub r9, r9, r16 | or r10, r12, r10 | lui r12, 524288 | sb r13, -32(r30)
	addi r12, r12, 0
	pcmp.r p1, r16, r12, eq
	psel r16, r10, r9, p1
.LBB1_17:                               #   in Loop: Header=BB1_1 Depth=1
	sw r16, -28(r30)
	lbu r9, 0(r11)
	jal r0, .LBB1_35
.LBB1_21:                               #   in Loop: Header=BB1_1 Depth=1
	addi r12, r0, -48 | addi r16, r0, 255 | addi r17, r0, 9
	add r12, r9, r12
	and r12, r12, r16 | addi r16, r0, -1
	add r11, r11, r16 | addi r16, r0, 0
	bltu r17, r12, .LBB1_22
# %bb.30:                               # %.preheader3
                                        #   in Loop: Header=BB1_1 Depth=1
	lui r12, 24414 | addi r16, r0, 0
	addi r12, r12, 256
.LBB1_31:                               #   Parent Loop BB1_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	bge r16, r12, .LBB1_33
# %bb.32:                               #   in Loop: Header=BB1_31 Depth=2
	addi r17, r0, 255
	and r9, r9, r17 | addi r17, r0, 10
	mul r16, r16, r17
	add r9, r9, r16 | addi r16, r0, -48
	add r16, r9, r16
	sw r16, -28(r30)
.LBB1_33:                               #   in Loop: Header=BB1_31 Depth=2
	addi r9, r0, 1 | addi r18, r0, 255 | addi r19, r0, 10
	add r17, r11, r9 | lbu r9, 1(r11) | addi r11, r0, -48
	add r11, r9, r11
	and r18, r11, r18 | addi r11, r17, 0
	bltu r18, r19, .LBB1_31
# %bb.34:                               #   in Loop: Header=BB1_1 Depth=1
	addi r2, r10, 0 | addi r11, r17, 0
.LBB1_35:                               #   in Loop: Header=BB1_1 Depth=1
	addi r10, r0, 255
	and r9, r9, r10 | addi r10, r0, 46
	bne r9, r10, .LBB1_43
# %bb.36:                               #   in Loop: Header=BB1_1 Depth=1
	lbu r12, 1(r11) | addi r10, r0, 42 | addi r9, r0, 1
	add r9, r11, r9
	beq r12, r10, .LBB1_39
	jal r0, .LBB1_37
.LBB1_39:                               #   in Loop: Header=BB1_1 Depth=1
	lw r10, 0(r2) | addi r12, r0, -1 | addi r9, r0, 4
	pcmp.i p1, r10, 0, lt | add r9, r2, r9
	psel r10, r10, r12, !p1 | addi r2, r9, 0
	sw r10, -24(r30) | addi r10, r0, 2
	add r11, r11, r10
	jal r0, .LBB1_43
.LBB1_22:                               #   in Loop: Header=BB1_1 Depth=1
	addi r2, r10, 0
	jal r0, .LBB1_35
.LBB1_37:                               #   in Loop: Header=BB1_1 Depth=1
	addi r10, r0, -48 | addi r11, r0, 255 | addi r17, r0, 9
	add r10, r12, r10
	and r11, r10, r11 | addi r10, r0, 0
	bltu r17, r11, .LBB1_38
# %bb.40:                               # %.preheader
                                        #   in Loop: Header=BB1_1 Depth=1
	lui r11, 24414 | addi r10, r0, 0
	addi r17, r11, 256
.LBB1_41:                               #   Parent Loop BB1_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r18, r0, 255 | addi r19, r0, 10 | addi r20, r0, -48 | pcmp.r p1, r10, r17, lt
	and r11, r12, r18
	mul r12, r10, r19
	add r11, r12, r11 | lbu r12, 1(r9)
	add r11, r11, r20
	psel r10, r11, r10, p1 | addi r11, r0, 1
	add r11, r9, r11 | add r9, r12, r20
	and r18, r9, r18 | addi r9, r11, 0
	bltu r18, r19, .LBB1_41
	jal r0, .LBB1_42
.LBB1_38:                               #   in Loop: Header=BB1_1 Depth=1
	addi r11, r9, 0
.LBB1_42:                               #   in Loop: Header=BB1_1 Depth=1
	sw r10, -24(r30)
.LBB1_43:                               #   in Loop: Header=BB1_1 Depth=1
	addi r17, r0, 0
.LBB1_44:                               #   Parent Loop BB1_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lbu r12, 0(r11) | addi r9, r0, 107
	blt r9, r12, .LBB1_50
	jal r0, .LBB1_45
.LBB1_50:                               #   in Loop: Header=BB1_44 Depth=2
	addi r9, r0, 108
	beq r12, r9, .LBB1_60
# %bb.51:                               #   in Loop: Header=BB1_44 Depth=2
	addi r9, r0, 116
	beq r12, r9, .LBB1_53
# %bb.52:                               #   in Loop: Header=BB1_44 Depth=2
	addi r9, r0, 122
	beq r12, r9, .LBB1_53
	jal r0, .LBB1_48
.LBB1_53:                               #   in Loop: Header=BB1_44 Depth=2
	addi r17, r0, 5
.LBB1_54:                               #   in Loop: Header=BB1_44 Depth=2
	addi r9, r0, 1 | sw r17, -20(r30)
	add r11, r11, r9
	jal r0, .LBB1_44
.LBB1_45:                               #   in Loop: Header=BB1_44 Depth=2
	addi r9, r0, 104
	beq r12, r9, .LBB1_55
# %bb.46:                               #   in Loop: Header=BB1_44 Depth=2
	addi r9, r0, 106
	beq r12, r9, .LBB1_63
	jal r0, .LBB1_47
.LBB1_63:                               #   in Loop: Header=BB1_44 Depth=2
	addi r17, r0, 6
	jal r0, .LBB1_54
.LBB1_55:                               #   in Loop: Header=BB1_44 Depth=2
	addi r9, r0, 1 | lbu r10, 1(r11) | addi r12, r0, 104
	add r9, r11, r9
	bne r10, r12, .LBB1_58
# %bb.56:                               #   in Loop: Header=BB1_44 Depth=2
	addi r17, r0, 1
.LBB1_57:                               #   in Loop: Header=BB1_44 Depth=2
	addi r9, r0, 2 | sw r17, -20(r30)
	add r11, r11, r9
	jal r0, .LBB1_44
.LBB1_60:                               #   in Loop: Header=BB1_44 Depth=2
	addi r9, r0, 1 | lbu r10, 1(r11) | addi r12, r0, 108
	add r9, r11, r9
	bne r10, r12, .LBB1_62
# %bb.61:                               #   in Loop: Header=BB1_44 Depth=2
	addi r17, r0, 4
	jal r0, .LBB1_57
.LBB1_62:                               #   in Loop: Header=BB1_44 Depth=2
	addi r17, r0, 3
	jal r0, .LBB1_59
.LBB1_58:                               #   in Loop: Header=BB1_44 Depth=2
	addi r17, r0, 2
.LBB1_59:                               #   in Loop: Header=BB1_44 Depth=2
	sw r17, -20(r30) | addi r11, r9, 0
	jal r0, .LBB1_44
.LBB1_47:                               #   in Loop: Header=BB1_1 Depth=1
	addi r9, r0, 0
	beq r12, r9, .LBB1_141
.LBB1_48:                               #   in Loop: Header=BB1_1 Depth=1
	addi r10, r0, -37 | addi r9, r0, 1
	add r10, r12, r10 | add r9, r11, r9 | addi r11, r0, 83
	bltu r11, r10, .LBB1_128
# %bb.49:                               #   in Loop: Header=BB1_1 Depth=1
	addi r11, r0, 2
	sll r10, r10, r11 | auipc_hi r11, .LJTI1_0
	addi_lo r11, r11, .LJTI1_0
	add r10, r10, r11
	lw r10, 0(r10)
	add r10, r10, r11
	jalr r0, r10, 0
.LBB1_121:                              #   in Loop: Header=BB1_1 Depth=1
	addi r10, r0, 7 | addi r11, r0, -8 | addi r13, r0, 4 | addi r1, r8, 0
	add r10, r2, r10 | addi r3, r9, 0
	and r11, r10, r11 | addi r10, r0, 8
	add r2, r11, r10 | lw r10, 0(r11) | or r11, r11, r13 | addi r13, r30, -32
	addi r9, r13, 0 | lw r11, 0(r11)
	jal r15, vsa_emit_float
	addi r9, r3, 0 | addi r8, r1, 0 | addi r10, r2, 0
	jal r0, .LBB1_1
.LBB1_77:                               #   in Loop: Header=BB1_1 Depth=1
	addi r10, r0, 5 | addi r11, r0, 4
	and r10, r17, r10
	bne r10, r11, .LBB1_79
# %bb.78:                               #   in Loop: Header=BB1_1 Depth=1
	addi r10, r0, 7 | addi r11, r0, -8 | addi r13, r0, 4
	add r10, r2, r10
	and r11, r10, r11 | addi r10, r0, 8
	add r2, r11, r10 | lw r10, 0(r11) | or r11, r11, r13
	lw r11, 0(r11)
	jal r0, .LBB1_80
.LBB1_79:                               #   in Loop: Header=BB1_1 Depth=1
	addi r10, r0, 4 | addi r11, r0, 0
	add r13, r2, r10 | lw r10, 0(r2)
	addi r2, r13, 0
.LBB1_80:                               #   in Loop: Header=BB1_1 Depth=1
	addi r13, r0, 2
	beq r17, r13, .LBB1_83
# %bb.81:                               #   in Loop: Header=BB1_1 Depth=1
	pcmp.i p1, r17, 1, ne | addi r13, r0, 1
	addi r11, r0, 255 ? !p1
	and r10, r10, r11 ? !p1 | addi r11, r0, 0 ? !p1
	jal r0, .LBB1_84
.LBB1_64:                               #   in Loop: Header=BB1_1 Depth=1
	addi r10, r0, 5 | addi r11, r0, 4
	and r10, r17, r10
	bne r10, r11, .LBB1_66
# %bb.65:                               #   in Loop: Header=BB1_1 Depth=1
	addi r10, r0, 7 | addi r11, r0, -8 | addi r12, r0, 4
	add r10, r2, r10
	and r11, r10, r11 | addi r10, r0, 8
	add r2, r11, r10 | lw r10, 0(r11) | or r11, r11, r12
	lw r11, 0(r11)
	jal r0, .LBB1_67
.LBB1_83:                               #   in Loop: Header=BB1_1 Depth=1
	lui r11, 16
	addi r11, r11, -1
	and r10, r10, r11 | addi r11, r0, 0
.LBB1_84:                               #   in Loop: Header=BB1_1 Depth=1
	addi r16, r0, 120 | addi r17, r0, 0 | addi r13, r0, 8
	beq r12, r16, .LBB1_87
# %bb.85:                               #   in Loop: Header=BB1_1 Depth=1
	addi r16, r0, 111
	beq r12, r16, .LBB1_89
# %bb.86:                               #   in Loop: Header=BB1_1 Depth=1
	addi r13, r0, 88
	bne r12, r13, .LBB1_88
.LBB1_87:                               #   in Loop: Header=BB1_1 Depth=1
	addi r13, r0, 88
	sub r12, r12, r13 | addi r13, r0, 16
	sltiu r17, r12, 1
	jal r0, .LBB1_89
.LBB1_90:                               #   in Loop: Header=BB1_1 Depth=1
	addi r11, r0, -1 | addi r10, r0, 4 | addi r17, r0, 0 | pcmp.i p1, r16, 2, lt | lw r12, 0(r2)
	add r11, r16, r11 | addi r16, r0, 1 | add r10, r2, r10
	and r13, r13, r16 | psel r11, r11, r17, !p1
	bne r13, r17, .LBB1_99
# %bb.91:                               #   in Loop: Header=BB1_1 Depth=1
	addi r13, r0, 0
	beq r11, r13, .LBB1_99
# %bb.92:                               #   in Loop: Header=BB1_1 Depth=1
	addi r16, r0, 0 | addi r13, r11, 0
.LBB1_93:                               #   Parent Loop BB1_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r18, r13, 0 | addi r19, r0, 0 | lw r20, 12(r8) | addi r17, r16, 0
	sub r16, r18, r19 | addi r13, r0, -1
	sltiu r16, r16, 1 | add r13, r18, r13
	sub r16, r17, r16
	beq r20, r19, .LBB1_95
# %bb.94:                               #   in Loop: Header=BB1_93 Depth=2
	lui r19, 65536 | addi r20, r0, 32
	addi r19, r19, 0
	sb r20, 0(r19)
	jal r0, .LBB1_98
.LBB1_95:                               #   in Loop: Header=BB1_93 Depth=2
	lw r19, 0(r8) | addi r20, r0, 0
	beq r19, r20, .LBB1_98
# %bb.96:                               #   in Loop: Header=BB1_93 Depth=2
	lw r20, 8(r8) | lw r21, 4(r8)
	pcmp.r p2, r20, r21, geu
	add r19, r19, r20 ? !p2 | addi r20, r0, 32 ? !p2
	sb r20, 0(r19) ? !p2
.LBB1_98:                               #   in Loop: Header=BB1_93 Depth=2
	lw r19, 8(r8) | addi r20, r0, 1 | pcmp.i p1, r17, 0, eq
	add r19, r19, r20 | sltu r18, r20, r18
	sw r19, 8(r8) | addi r19, r0, 0
	sub r21, r17, r19
	sltu r21, r0, r21
	psel r17, r18, r21, p1
	and r17, r17, r20
	bne r17, r19, .LBB1_93
.LBB1_99:                               #   in Loop: Header=BB1_1 Depth=1
	lw r13, 12(r8) | addi r16, r0, 0
	beq r13, r16, .LBB1_101
# %bb.100:                              #   in Loop: Header=BB1_1 Depth=1
	lui r13, 65536
	addi r13, r13, 0
	sb r12, 0(r13)
	jal r0, .LBB1_104
.LBB1_122:                              #   in Loop: Header=BB1_1 Depth=1
	lw r10, 12(r8) | addi r11, r0, 0
	beq r10, r11, .LBB1_124
# %bb.123:                              #   in Loop: Header=BB1_1 Depth=1
	lui r10, 65536 | addi r11, r0, 37
	addi r10, r10, 0
	sb r11, 0(r10)
	jal r0, .LBB1_127
.LBB1_66:                               #   in Loop: Header=BB1_1 Depth=1
	addi r10, r0, 4 | addi r11, r0, 31
	add r12, r2, r10 | lw r10, 0(r2)
	sra r11, r10, r11 | addi r2, r12, 0
.LBB1_67:                               #   in Loop: Header=BB1_1 Depth=1
	addi r12, r0, 2
	beq r17, r12, .LBB1_70
# %bb.68:                               #   in Loop: Header=BB1_1 Depth=1
	addi r12, r0, 1
	bne r17, r12, .LBB1_71
# %bb.69:                               #   in Loop: Header=BB1_1 Depth=1
	addi r12, r0, 24 | addi r11, r0, 31
	sll r10, r10, r12
	sra r11, r10, r11 | sra r10, r10, r12
	jal r0, .LBB1_71
.LBB1_88:                               #   in Loop: Header=BB1_1 Depth=1
	addi r17, r0, 0 | addi r13, r0, 10
.LBB1_89:                               #   in Loop: Header=BB1_1 Depth=1
	addi r16, r30, -32 | addi r18, r0, -16 | addi r4, r14, 0 | addi r12, r0, 0
	addi r1, r8, 0 | addi r3, r9, 0 | addi r9, r16, 0 | add r14, r4, r18
	sw r12, -12(r4) | sw r17, -16(r4)
	jal r15, vsa_emit_integer
	addi r9, r3, 0 | addi r8, r1, 0 | addi r14, r4, 0 | addi r10, r2, 0
	jal r0, .LBB1_1
.LBB1_117:                              #   in Loop: Header=BB1_1 Depth=1
	lw r10, 0(r2) | addi r3, r9, 0 | addi r9, r0, 4
	add r4, r2, r9 | addi r9, r0, 0
	bne r10, r9, .LBB1_119
	jal r0, .LBB1_118
.LBB1_119:                              #   in Loop: Header=BB1_1 Depth=1
	addi r16, r0, -16 | addi r2, r14, 0 | addi r11, r0, 0 | addi r1, r8, 0
	add r14, r2, r16 | addi r16, r0, 1 | addi r9, r30, -32 | addi r13, r0, 16
	addi r12, r11, 0 | sw r16, -12(r2) | sw r11, -16(r2)
	jal r15, vsa_emit_integer
	addi r8, r1, 0 | addi r14, r2, 0
.LBB1_120:                              #   in Loop: Header=BB1_1 Depth=1
	addi r2, r4, 0 | addi r9, r3, 0
	addi r10, r2, 0
	jal r0, .LBB1_1
.LBB1_116:                              #   in Loop: Header=BB1_1 Depth=1
	addi r10, r0, 4 | addi r11, r30, -32 | addi r1, r8, 0
	add r3, r2, r10 | lw r10, 0(r2) | addi r2, r9, 0 | addi r9, r11, 0
	jal r15, vsa_emit_str
	addi r9, r2, 0 | addi r2, r3, 0 | addi r8, r1, 0
	addi r10, r2, 0
	jal r0, .LBB1_1
.LBB1_128:                              #   in Loop: Header=BB1_1 Depth=1
	lw r10, 12(r8) | addi r11, r0, 0
	beq r10, r11, .LBB1_130
# %bb.129:                              #   in Loop: Header=BB1_1 Depth=1
	lui r10, 65536 | addi r11, r0, 37
	addi r10, r10, 0
	sb r11, 0(r10)
	jal r0, .LBB1_134
.LBB1_70:                               #   in Loop: Header=BB1_1 Depth=1
	addi r12, r0, 16 | addi r11, r0, 31
	sll r10, r10, r12
	sra r11, r10, r11 | sra r10, r10, r12
.LBB1_71:                               #   in Loop: Header=BB1_1 Depth=1
	addi r12, r0, -1
	blt r12, r11, .LBB1_73
	jal r0, .LBB1_72
.LBB1_73:                               #   in Loop: Header=BB1_1 Depth=1
	addi r12, r0, 2 | addi r17, r0, 0
	and r16, r13, r12 | addi r12, r0, 43
	bne r16, r17, .LBB1_74
# %bb.75:                               #   in Loop: Header=BB1_1 Depth=1
	addi r12, r0, 32 | addi r3, r9, 0 | addi r9, r0, 3
	sll r9, r13, r9
	and r12, r9, r12
.LBB1_76:                               #   in Loop: Header=BB1_1 Depth=1
	addi r16, r0, -16 | addi r4, r14, 0 | addi r9, r30, -32 | addi r1, r8, 0
	add r14, r4, r16 | addi r16, r0, 0 | addi r13, r0, 10
	sw r16, -12(r4) | sw r16, -16(r4)
	jal r15, vsa_emit_integer
	addi r8, r1, 0 | addi r14, r4, 0 | addi r9, r3, 0 | addi r10, r2, 0
	jal r0, .LBB1_1
.LBB1_72:                               #   in Loop: Header=BB1_1 Depth=1
	addi r3, r9, 0 | addi r9, r0, 0 | addi r12, r0, 45
	sub r13, r9, r10 | sub r10, r10, r9
	sltu r10, r0, r10
	add r10, r11, r10
	sub r11, r9, r10 | addi r10, r13, 0
	jal r0, .LBB1_76
.LBB1_74:                               #   in Loop: Header=BB1_1 Depth=1
	addi r3, r9, 0
	jal r0, .LBB1_76
.LBB1_101:                              #   in Loop: Header=BB1_1 Depth=1
	lw r13, 0(r8) | addi r16, r0, 0
	beq r13, r16, .LBB1_104
# %bb.102:                              #   in Loop: Header=BB1_1 Depth=1
	lw r16, 8(r8) | lw r17, 4(r8)
	pcmp.r p1, r16, r17, geu
	add r13, r13, r16 ? !p1
	sb r12, 0(r13) ? !p1
.LBB1_104:                              #   in Loop: Header=BB1_1 Depth=1
	lw r12, 8(r8) | addi r13, r0, 1
	add r12, r12, r13
	sw r12, 8(r8)
	lbu r16, -32(r30)
	and r13, r16, r13 | addi r16, r0, 0
	beq r13, r16, .LBB1_105
# %bb.106:                              #   in Loop: Header=BB1_1 Depth=1
	addi r13, r0, 0
	beq r11, r13, .LBB1_107
# %bb.108:                              #   in Loop: Header=BB1_1 Depth=1
	addi r13, r0, 0
.LBB1_109:                              #   Parent Loop BB1_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r17, r11, 0 | addi r18, r0, 0 | lw r19, 12(r8) | addi r16, r13, 0
	sub r13, r17, r18 | addi r11, r0, -1
	sltiu r13, r13, 1 | add r11, r17, r11
	sub r13, r16, r13
	beq r19, r18, .LBB1_111
# %bb.110:                              #   in Loop: Header=BB1_109 Depth=2
	lui r12, 65536 | addi r18, r0, 32
	addi r12, r12, 0
	sb r18, 0(r12)
	jal r0, .LBB1_114
.LBB1_111:                              #   in Loop: Header=BB1_109 Depth=2
	lw r18, 0(r8) | addi r19, r0, 0
	beq r18, r19, .LBB1_114
# %bb.112:                              #   in Loop: Header=BB1_109 Depth=2
	lw r19, 4(r8)
	pcmp.r p2, r12, r19, geu
	add r12, r18, r12 ? !p2 | addi r18, r0, 32 ? !p2
	sb r18, 0(r12) ? !p2
.LBB1_114:                              #   in Loop: Header=BB1_109 Depth=2
	addi r19, r0, 0 | addi r18, r0, 1 | pcmp.i p1, r16, 0, eq | lw r12, 8(r8)
	sub r20, r16, r19 | sltu r17, r18, r17 | add r12, r12, r18
	sltu r20, r0, r20 | sw r12, 8(r8)
	psel r16, r17, r20, p1
	and r16, r16, r18
	bne r16, r19, .LBB1_109
# %bb.115:                              #   in Loop: Header=BB1_1 Depth=1
	addi r2, r10, 0
	jal r0, .LBB1_1
.LBB1_124:                              #   in Loop: Header=BB1_1 Depth=1
	lw r10, 0(r8) | addi r11, r0, 0
	beq r10, r11, .LBB1_127
# %bb.125:                              #   in Loop: Header=BB1_1 Depth=1
	lw r11, 8(r8) | lw r12, 4(r8)
	pcmp.r p1, r11, r12, geu
	add r10, r10, r11 ? !p1 | addi r11, r0, 37 ? !p1
	sb r11, 0(r10) ? !p1
.LBB1_127:                              #   in Loop: Header=BB1_1 Depth=1
	lw r10, 8(r8) | addi r11, r0, 1
	add r10, r10, r11
	sw r10, 8(r8) | addi r10, r2, 0
	jal r0, .LBB1_1
.LBB1_118:                              #   in Loop: Header=BB1_1 Depth=1
	addi r1, r8, 0 | lw r10, -20(r30) | lw r9, -32(r30)
	sw r10, -36(r30) | lw r10, -28(r30)
	sw r10, -44(r30) | addi r10, r0, -1 | sw r9, -48(r30)
	sw r10, -40(r30) | addi r10, r0, 239
	and r9, r9, r10 | auipc_hi r10, vsa_vformat.nil
	addi_lo r10, r10, vsa_vformat.nil | sb r9, -48(r30) | addi r9, r30, -48
	jal r15, vsa_emit_str
	addi r8, r1, 0
	jal r0, .LBB1_120
.LBB1_130:                              #   in Loop: Header=BB1_1 Depth=1
	lw r11, 0(r8) | addi r13, r0, 0 | lw r10, 8(r8)
	bne r11, r13, .LBB1_132
	jal r0, .LBB1_131
.LBB1_132:                              #   in Loop: Header=BB1_1 Depth=1
	lw r13, 4(r8)
	pcmp.r p1, r10, r13, geu
	add r10, r11, r10 ? !p1 | addi r11, r0, 37 ? !p1
	sb r11, 0(r10) ? !p1
.LBB1_134:                              #   in Loop: Header=BB1_1 Depth=1
	lw r10, 8(r8) | addi r13, r0, 1 | lw r11, 12(r8)
	add r10, r10, r13 | addi r13, r0, 0
	sw r10, 8(r8)
	beq r11, r13, .LBB1_136
# %bb.135:                              #   in Loop: Header=BB1_1 Depth=1
	lui r10, 65536
	addi r10, r10, 0
	sb r12, 0(r10)
	jal r0, .LBB1_139
.LBB1_136:                              #   in Loop: Header=BB1_1 Depth=1
	lw r11, 0(r8) | addi r13, r0, 0
	pcmp.i p2, r11, 0, eq
	lw r13, 4(r8) ? !p2
	pcmp.r p1, r10, r13, geu
	orp p3, p2, p1
	add r10, r11, r10 ? !p3
	sb r12, 0(r10) ? !p3
.LBB1_139:                              #   in Loop: Header=BB1_1 Depth=1
	lw r10, 8(r8) | addi r11, r0, 1
	add r10, r10, r11
	sw r10, 8(r8) | addi r10, r2, 0
	jal r0, .LBB1_1
.LBB1_107:                              #   in Loop: Header=BB1_1 Depth=1
	addi r2, r10, 0
	jal r0, .LBB1_1
.LBB1_105:                              #   in Loop: Header=BB1_1 Depth=1
	addi r2, r10, 0
	jal r0, .LBB1_1
.LBB1_131:                              #   in Loop: Header=BB1_1 Depth=1
	addi r11, r0, 1
	add r10, r10, r11
	sw r10, 8(r8)
	jal r0, .LBB1_139
.LBB1_141:
	lw r8, 8(r8) | lw r15, 12(r14)
	lw r4, -16(r30) | lw r3, -12(r30)
	lw r2, -8(r30) | lw r1, -4(r30)
	lw r30, 8(r14) | addi r14, r14, 64
	jalr r0, r15, 0
.Lfunc_end1:
	.size	vsa_vformat, .Lfunc_end1-vsa_vformat
	.section	.rodata,"a",@progbits
	.p2align	2, 0x0
.LJTI1_0:
	.long	.LBB1_122-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_121-.LJTI1_0
	.long	.LBB1_121-.LJTI1_0
	.long	.LBB1_121-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_77-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_90-.LJTI1_0
	.long	.LBB1_64-.LJTI1_0
	.long	.LBB1_121-.LJTI1_0
	.long	.LBB1_121-.LJTI1_0
	.long	.LBB1_121-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_64-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_77-.LJTI1_0
	.long	.LBB1_117-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_116-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_77-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_128-.LJTI1_0
	.long	.LBB1_77-.LJTI1_0
                                        # -- End function
	.text
	.globl	printf                          # -- Begin function printf
	.p2align	2
	.type	printf,@function
printf:                                 # @printf
# %bb.0:
	addi r14, r14, -48 | addi r9, r0, 0 | addi r10, r8, 0
	sw r30, 8(r14) | addi r30, r14, 48 | sw r15, 12(r14)
	sw r30, -20(r30) | sw r9, -16(r30)
	sw r9, -12(r30) | sw r9, -8(r30) | addi r9, r0, 1
	sw r9, -4(r30) | addi r9, r30, -16
	addi r8, r9, 0 | addi r9, r10, 0 | addi r10, r30, 0
	jal r15, vsa_vformat
	lw r15, 12(r14) | lw r30, 8(r14) | addi r14, r14, 48
	jalr r0, r15, 0
.Lfunc_end2:
	.size	printf, .Lfunc_end2-printf
                                        # -- End function
	.globl	vfprintf                        # -- Begin function vfprintf
	.p2align	2
	.type	vfprintf,@function
vfprintf:                               # @vfprintf
# %bb.0:
	addi r14, r14, -32 | addi r8, r0, 0
	sw r30, 8(r14) | addi r30, r14, 32 | sw r15, 12(r14)
	sw r8, -16(r30) | sw r8, -12(r30)
	sw r8, -8(r30) | addi r8, r0, 1
	sw r8, -4(r30) | addi r8, r30, -16
	jal r15, vsa_vformat
	lw r15, 12(r14) | lw r30, 8(r14) | addi r14, r14, 32
	jalr r0, r15, 0
.Lfunc_end3:
	.size	vfprintf, .Lfunc_end3-vfprintf
                                        # -- End function
	.globl	fprintf                         # -- Begin function fprintf
	.p2align	2
	.type	fprintf,@function
fprintf:                                # @fprintf
# %bb.0:
	addi r14, r14, -48 | addi r8, r0, 0
	sw r30, 8(r14) | addi r30, r14, 48 | sw r15, 12(r14)
	sw r30, -20(r30) | sw r8, -16(r30) | addi r10, r30, 0
	sw r8, -12(r30) | sw r8, -8(r30) | addi r8, r0, 1
	sw r8, -4(r30) | addi r8, r30, -16
	jal r15, vsa_vformat
	lw r15, 12(r14) | lw r30, 8(r14) | addi r14, r14, 48
	jalr r0, r15, 0
.Lfunc_end4:
	.size	fprintf, .Lfunc_end4-fprintf
                                        # -- End function
	.globl	vsprintf                        # -- Begin function vsprintf
	.p2align	2
	.type	vsprintf,@function
vsprintf:                               # @vsprintf
# %bb.0:
	addi r14, r14, -48
	sw r15, 12(r14) | sw r30, 8(r14) | addi r30, r14, 48
	sw r2, -8(r30) | addi r2, r0, 0 | sw r1, -4(r30) | addi r1, r8, 0
	lui r8, 524288 | sw r2, -12(r30) | sw r2, -16(r30)
	addi r8, r8, -1 | sw r1, -24(r30)
	sw r8, -20(r30) | addi r8, r30, -24
	jal r15, vsa_vformat
	beq r1, r2, .LBB5_2
# %bb.1:
	add r9, r1, r8 | addi r10, r0, 0
	sb r10, 0(r9)
.LBB5_2:
	lw r15, 12(r14) | lw r2, -8(r30)
	lw r1, -4(r30) | lw r30, 8(r14) | addi r14, r14, 48
	jalr r0, r15, 0
.Lfunc_end5:
	.size	vsprintf, .Lfunc_end5-vsprintf
                                        # -- End function
	.globl	sprintf                         # -- Begin function sprintf
	.p2align	2
	.type	sprintf,@function
sprintf:                                # @sprintf
# %bb.0:
	addi r14, r14, -48
	sw r30, 8(r14) | sw r15, 12(r14) | addi r30, r14, 48
	sw r1, -4(r30) | sw r2, -8(r30) | addi r10, r30, 0 | addi r1, r8, 0
	sw r30, -28(r30) | sw r1, -24(r30) | addi r2, r0, 0 | lui r8, 524288
	sw r2, -16(r30) | sw r2, -12(r30) | addi r8, r8, -1
	sw r8, -20(r30) | addi r8, r30, -24
	jal r15, vsa_vformat
	beq r1, r2, .LBB6_2
# %bb.1:
	add r9, r1, r8 | addi r10, r0, 0
	sb r10, 0(r9)
.LBB6_2:
	lw r15, 12(r14) | lw r2, -8(r30)
	lw r1, -4(r30) | lw r30, 8(r14) | addi r14, r14, 48
	jalr r0, r15, 0
.Lfunc_end6:
	.size	sprintf, .Lfunc_end6-sprintf
                                        # -- End function
	.globl	vsnprintf                       # -- Begin function vsnprintf
	.p2align	2
	.type	vsnprintf,@function
vsnprintf:                              # @vsnprintf
# %bb.0:
	addi r14, r14, -48
	sw r30, 8(r14) | addi r30, r14, 48 | sw r15, 12(r14)
	sw r1, -4(r30) | addi r1, r8, 0 | addi r8, r0, -1 | sw r2, -8(r30)
	addi r2, r9, 0 | sw r3, -12(r30) | addi r3, r0, 0 | sw r1, -28(r30)
	add r8, r2, r8 | sw r3, -20(r30) | sw r3, -16(r30)
	sltu r9, r2, r8
	pcmp.i p1, r9, 0, ne | addi r9, r10, 0 | addi r10, r11, 0
	psel r8, r3, r8, p1
	sw r8, -24(r30) | addi r8, r30, -28
	jal r15, vsa_vformat
	beq r1, r3, .LBB7_3
# %bb.1:
	addi r9, r0, 0
	beq r2, r9, .LBB7_3
# %bb.2:
	addi r9, r0, -1 | pcmp.r p1, r8, r2, ltu | addi r10, r0, 0
	add r9, r2, r9
	psel r9, r8, r9, p1
	add r9, r1, r9
	sb r10, 0(r9)
.LBB7_3:
	lw r15, 12(r14) | lw r3, -12(r30)
	lw r2, -8(r30) | lw r1, -4(r30)
	lw r30, 8(r14) | addi r14, r14, 48
	jalr r0, r15, 0
.Lfunc_end7:
	.size	vsnprintf, .Lfunc_end7-vsnprintf
                                        # -- End function
	.globl	snprintf                        # -- Begin function snprintf
	.p2align	2
	.type	snprintf,@function
snprintf:                               # @snprintf
# %bb.0:
	addi r14, r14, -48
	sw r30, 8(r14) | addi r30, r14, 48 | sw r15, 12(r14)
	sw r1, -4(r30) | addi r1, r8, 0 | addi r8, r0, -1 | sw r2, -8(r30)
	addi r2, r9, 0 | sw r3, -12(r30) | addi r3, r0, 0 | sw r30, -32(r30)
	add r8, r2, r8 | sw r1, -28(r30) | sw r3, -20(r30)
	sltu r9, r2, r8 | sw r3, -16(r30)
	pcmp.i p1, r9, 0, ne | addi r9, r10, 0 | addi r10, r30, 0
	psel r8, r3, r8, p1
	sw r8, -24(r30) | addi r8, r30, -28
	jal r15, vsa_vformat
	beq r1, r3, .LBB8_3
# %bb.1:
	addi r9, r0, 0
	beq r2, r9, .LBB8_3
# %bb.2:
	addi r9, r0, -1 | pcmp.r p1, r8, r2, ltu | addi r10, r0, 0
	add r9, r2, r9
	psel r9, r8, r9, p1
	add r9, r1, r9
	sb r10, 0(r9)
.LBB8_3:
	lw r15, 12(r14) | lw r3, -12(r30)
	lw r2, -8(r30) | lw r1, -4(r30)
	lw r30, 8(r14) | addi r14, r14, 48
	jalr r0, r15, 0
.Lfunc_end8:
	.size	snprintf, .Lfunc_end8-snprintf
                                        # -- End function
	.globl	putchar                         # -- Begin function putchar
	.p2align	2
	.type	putchar,@function
putchar:                                # @putchar
# %bb.0:
	lui r9, 65536 | addi r14, r14, -16
	addi r9, r9, 0 | sw r30, 8(r14) | addi r30, r14, 16
	sb r8, 0(r9) | addi r9, r0, 255
	and r8, r8, r9 | lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
.Lfunc_end9:
	.size	putchar, .Lfunc_end9-putchar
                                        # -- End function
	.globl	puts                            # -- Begin function puts
	.p2align	2
	.type	puts,@function
puts:                                   # @puts
# %bb.0:
	addi r14, r14, -16 | addi r10, r0, 0
	sw r30, 8(r14) | addi r30, r14, 16
	lbu r9, 0(r8)
	beq r9, r10, .LBB10_3
# %bb.1:                                # %.preheader
	addi r10, r0, 1
	add r8, r8, r10
.LBB10_2:                               # =>This Inner Loop Header: Depth=1
	lui r10, 65536
	addi r10, r10, 0
	sb r9, 0(r10) | addi r10, r0, 1
	lbu r9, 0(r8) | add r8, r8, r10 | addi r10, r0, 0
	bne r9, r10, .LBB10_2
.LBB10_3:
	lui r8, 65536 | addi r9, r0, 10
	addi r8, r8, 0
	sb r9, 0(r8) | addi r8, r0, 0
	lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
.Lfunc_end10:
	.size	puts, .Lfunc_end10-puts
                                        # -- End function
	.globl	fputc                           # -- Begin function fputc
	.p2align	2
	.type	fputc,@function
fputc:                                  # @fputc
# %bb.0:
	lui r9, 65536 | addi r14, r14, -16
	addi r9, r9, 0 | sw r30, 8(r14) | addi r30, r14, 16
	sb r8, 0(r9) | addi r9, r0, 255
	and r8, r8, r9 | lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
.Lfunc_end11:
	.size	fputc, .Lfunc_end11-fputc
                                        # -- End function
	.globl	putc                            # -- Begin function putc
	.p2align	2
	.type	putc,@function
putc:                                   # @putc
# %bb.0:
	lui r9, 65536 | addi r14, r14, -16
	addi r9, r9, 0 | sw r30, 8(r14) | addi r30, r14, 16
	sb r8, 0(r9) | addi r9, r0, 255
	and r8, r8, r9 | lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
.Lfunc_end12:
	.size	putc, .Lfunc_end12-putc
                                        # -- End function
	.globl	fputs                           # -- Begin function fputs
	.p2align	2
	.type	fputs,@function
fputs:                                  # @fputs
# %bb.0:
	addi r14, r14, -16 | addi r10, r0, 0
	sw r30, 8(r14) | addi r30, r14, 16
	lbu r9, 0(r8)
	beq r9, r10, .LBB13_3
# %bb.1:                                # %.preheader
	addi r10, r0, 1
	add r8, r8, r10
.LBB13_2:                               # =>This Inner Loop Header: Depth=1
	lui r10, 65536
	addi r10, r10, 0
	sb r9, 0(r10) | addi r10, r0, 1
	lbu r9, 0(r8) | add r8, r8, r10 | addi r10, r0, 0
	bne r9, r10, .LBB13_2
.LBB13_3:
	addi r8, r0, 0 | lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
.Lfunc_end13:
	.size	fputs, .Lfunc_end13-fputs
                                        # -- End function
	.globl	fwrite                          # -- Begin function fwrite
	.p2align	2
	.type	fwrite,@function
fwrite:                                 # @fwrite
# %bb.0:
	addi r14, r14, -16 | addi r11, r0, 0
	mul r9, r10, r9 | sw r30, 8(r14) | addi r30, r14, 16
	beq r9, r11, .LBB14_6
# %bb.1:
	addi r12, r0, 6
	blt r9, r12, .LBB14_5
# %bb.2:
	setrot 0, 0, 0, 0, 0, 0
	addi r20, r8, 0 | addi r23, r9, -1 | addi r11, r0, 8 | addi r12, r0, 1 | setrot 0, 8, 0, 0, 0, 0
	lui r17, 65536 | addi r21, r20, 1 | rot 3
.LBB14_3:                               # =>This Inner Loop Header: Depth=1
	addi r18, r16, 0 | lbu r16, 0(r19) | lui r17, 65536 | addi r21, r20, 1
	sb r16, 0(r18) | addi r23, r22, -1
	rot 3 | bne r22, r12, .LBB14_3
# %bb.4:
	addi r18, r16, 0 | lbu r16, 0(r19)
	sb r16, 0(r18) | rot 3
	setrot 0, 0, 0, 0, 0, 0
	jal r0, .LBB14_6
.LBB14_5:                               # =>This Inner Loop Header: Depth=1
	lbu r11, 0(r8) | lui r12, 65536
	addi r12, r12, 0
	sb r11, 0(r12) | addi r11, r0, -1
	add r9, r9, r11 | addi r11, r0, 1
	add r8, r8, r11 | addi r11, r0, 0
	bne r9, r11, .LBB14_5
.LBB14_6:
	addi r8, r10, 0 | lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
.Lfunc_end14:
	.size	fwrite, .Lfunc_end14-fwrite
                                        # -- End function
	.globl	fflush                          # -- Begin function fflush
	.p2align	2
	.type	fflush,@function
fflush:                                 # @fflush
# %bb.0:
	addi r14, r14, -16 | addi r8, r0, 0
	sw r30, 8(r14) | addi r30, r14, 16
	lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
.Lfunc_end15:
	.size	fflush, .Lfunc_end15-fflush
                                        # -- End function
	.globl	getchar                         # -- Begin function getchar
	.p2align	2
	.type	getchar,@function
getchar:                                # @getchar
# %bb.0:
	addi r14, r14, -16 | lui r8, 65536 | addi r9, r0, 1 | addi r10, r0, 0
	sw r30, 8(r14) | addi r8, r8, 5 | addi r30, r14, 16
	lbu r8, 0(r8)
	and r9, r8, r9 | addi r8, r0, -1
	beq r9, r10, .LBB16_2
# %bb.1:
	lui r8, 65536
	addi r8, r8, 0
	lbu r8, 0(r8)
.LBB16_2:
	lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
.Lfunc_end16:
	.size	getchar, .Lfunc_end16-getchar
                                        # -- End function
	.globl	fgetc                           # -- Begin function fgetc
	.p2align	2
	.type	fgetc,@function
fgetc:                                  # @fgetc
# %bb.0:
	addi r14, r14, -16 | addi r9, r8, 0 | auipc_hi r8, stdin
	sw r30, 8(r14) | addi_lo r8, r8, stdin | addi r30, r14, 16
	lw r10, 0(r8) | addi r8, r0, -1
	bne r10, r9, .LBB17_3
# %bb.1:
	lui r8, 65536 | addi r9, r0, 1 | addi r10, r0, 0
	addi r8, r8, 5
	lbu r8, 0(r8)
	and r9, r8, r9 | addi r8, r0, -1
	beq r9, r10, .LBB17_3
# %bb.2:
	lui r8, 65536
	addi r8, r8, 0
	lbu r8, 0(r8)
.LBB17_3:
	lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
.Lfunc_end17:
	.size	fgetc, .Lfunc_end17-fgetc
                                        # -- End function
	.globl	getc                            # -- Begin function getc
	.p2align	2
	.type	getc,@function
getc:                                   # @getc
# %bb.0:
	addi r14, r14, -16 | addi r9, r8, 0 | auipc_hi r8, stdin
	sw r30, 8(r14) | addi_lo r8, r8, stdin | addi r30, r14, 16
	lw r10, 0(r8) | addi r8, r0, -1
	bne r10, r9, .LBB18_3
# %bb.1:
	lui r8, 65536 | addi r9, r0, 1 | addi r10, r0, 0
	addi r8, r8, 5
	lbu r8, 0(r8)
	and r9, r8, r9 | addi r8, r0, -1
	beq r9, r10, .LBB18_3
# %bb.2:
	lui r8, 65536
	addi r8, r8, 0
	lbu r8, 0(r8)
.LBB18_3:
	lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
.Lfunc_end18:
	.size	getc, .Lfunc_end18-getc
                                        # -- End function
	.p2align	2                               # -- Begin function vsa_emit_integer
	.type	vsa_emit_integer,@function
vsa_emit_integer:                       # @vsa_emit_integer
# %bb.0:
	addi r19, r10, 0 | addi r14, r14, -96
	sw r30, 8(r14) | addi r30, r14, 96 | sw r15, 12(r14)
	sw r1, -4(r30) | addi r1, r11, 0 | addi r11, r0, 0 | sw r2, -8(r30)
	or r10, r19, r1 | sw r3, -12(r30) | sw r4, -16(r30)
	sw r5, -20(r30) | sw r6, -24(r30)
	sw r7, -28(r30) | lw r2, 4(r30)
	lw r4, 0(r30) | sw r19, -68(r30)
	bne r10, r11, .LBB19_1
	jal r0, .LBB19_7
.LBB19_1:
	addi r10, r0, 0
	bne r1, r10, .LBB19_9
# %bb.2:
	addi r10, r0, 16
	beq r13, r10, .LBB19_87
# %bb.3:
	addi r10, r0, 10
	beq r13, r10, .LBB19_84
# %bb.4:
	addi r10, r0, 8
	bne r13, r10, .LBB19_89
# %bb.5:                                # %.preheader10
	addi r11, r0, 0
.LBB19_6:                               # =>This Inner Loop Header: Depth=1
	addi r17, r19, 0 | addi r10, r0, 7 | addi r18, r30, -60 | addi r16, r0, 48
	and r10, r17, r10
	or r16, r10, r16 | addi r10, r0, 1
	add r10, r11, r10 | add r11, r18, r11 | addi r18, r0, 8
	sb r16, 0(r11) | addi r11, r0, 3
	srl r19, r17, r11 | addi r11, r10, 0
	bltu r17, r18, .LBB19_97
	jal r0, .LBB19_6
.LBB19_7:
	lw r10, 8(r9) | addi r11, r0, 0
	beq r10, r11, .LBB19_13
# %bb.8:
	addi r10, r0, 48 | addi r19, r0, 8 | addi r16, r0, 0
	sb r10, -60(r30) | addi r10, r0, 3
	lbu r17, 0(r9)
	and r18, r17, r19
	srl r11, r18, r10 | addi r10, r0, 1
	bne r13, r19, .LBB19_16
	jal r0, .LBB19_98
.LBB19_9:
	addi r10, r0, 16
	beq r13, r10, .LBB19_81
# %bb.10:
	addi r10, r0, 8
	bne r13, r10, .LBB19_83
# %bb.11:                               # %.preheader12
	addi r17, r0, 0 | addi r11, r19, 0 | addi r16, r1, 0
.LBB19_12:                              # =>This Inner Loop Header: Depth=1
	addi r20, r30, -60 | addi r10, r0, 7 | addi r18, r0, 48 | pcmp.i p1, r16, 0, eq | addi r19, r0, 1
	and r10, r11, r10
	or r18, r10, r18 | add r10, r17, r19 | add r17, r20, r17 | addi r20, r0, 29
	sll r20, r16, r20 | sb r18, 0(r17) | addi r17, r0, 3
	srl r18, r11, r17 | srl r17, r16, r17
	or r18, r18, r20 | addi r20, r0, 8 | addi r16, r17, 0 | addi r17, r10, 0
	sltu r11, r11, r20 | addi r20, r0, 0
	psel r11, r11, r20, p1
	and r19, r11, r19 | addi r11, r18, 0
	bne r19, r20, .LBB19_97
	jal r0, .LBB19_12
.LBB19_13:
	lbu r17, 0(r9) | addi r18, r0, 8 | addi r11, r0, 3 | addi r16, r0, 0
	and r10, r17, r18
	srl r11, r10, r11
	bne r13, r18, .LBB19_103
# %bb.14:
	addi r18, r0, 0
	bne r10, r18, .LBB19_15
	jal r0, .LBB19_103
.LBB19_15:
	addi r10, r0, 48 | addi r11, r0, 1 | addi r16, r0, 0
	sb r10, -60(r30) | addi r10, r11, 0
.LBB19_16:
	addi r18, r0, 0
	bne r2, r18, .LBB19_19
# %bb.17:
	addi r18, r0, 16
	sub r13, r13, r18 | addi r18, r0, 0
	sltiu r13, r13, 1
	and r11, r13, r11 | lw r13, -68(r30)
	or r13, r13, r1
	beq r13, r18, .LBB19_20
# %bb.18:
	addi r13, r0, 0
	beq r11, r13, .LBB19_20
.LBB19_19:
	addi r13, r0, 48 | addi r11, r30, -63 | addi r18, r0, 120 | pcmp.i p1, r4, 0, eq
	add r11, r11, r16
	sb r13, 0(r11) | addi r13, r0, 88
	psel r13, r18, r13, p1 | addi r18, r0, 2
	or r16, r16, r18 | sb r13, 1(r11)
.LBB19_20:
	lw r18, 8(r9) | addi r19, r0, 0 | lw r20, 4(r9)
	sub r11, r18, r10 | pcmp.r p1, r10, r18, lt
	psel r13, r11, r19, p1 | sub r11, r12, r19
	sltu r11, r0, r11
	add r11, r10, r11
	add r11, r11, r16
	add r11, r11, r13
	sub r21, r20, r11 | pcmp.r p2, r11, r20, lt | addi r20, r0, 1
	and r20, r17, r20 | psel r11, r21, r19, p2
	bne r20, r19, .LBB19_30
# %bb.21:
	addi r19, r0, 16
	and r17, r17, r19 | addi r19, r0, 0
	sub r17, r17, r19 | addi r19, r0, -1
	sltiu r17, r17, 1 | slt r18, r19, r18
	or r17, r17, r18 | addi r18, r0, 1
	bne r17, r18, .LBB19_30
# %bb.22:
	addi r17, r0, 1
	blt r11, r17, .LBB19_30
# %bb.23:
	addi r18, r0, 0 | addi r17, r11, 0
.LBB19_24:                              # =>This Inner Loop Header: Depth=1
	addi r20, r17, 0 | addi r21, r0, 0 | lw r22, 12(r8) | addi r19, r18, 0
	sub r18, r20, r21 | addi r17, r0, -1
	sltiu r18, r18, 1 | add r17, r20, r17
	sub r18, r19, r18
	beq r22, r21, .LBB19_26
# %bb.25:                               #   in Loop: Header=BB19_24 Depth=1
	lui r21, 65536 | addi r22, r0, 32
	addi r21, r21, 0
	sb r22, 0(r21)
	jal r0, .LBB19_29
.LBB19_26:                              #   in Loop: Header=BB19_24 Depth=1
	lw r21, 0(r8) | addi r22, r0, 0
	beq r21, r22, .LBB19_29
# %bb.27:                               #   in Loop: Header=BB19_24 Depth=1
	lw r22, 8(r8) | lw r23, 4(r8)
	pcmp.r p2, r22, r23, geu
	add r21, r21, r22 ? !p2 | addi r22, r0, 32 ? !p2
	sb r22, 0(r21) ? !p2
.LBB19_29:                              #   in Loop: Header=BB19_24 Depth=1
	lw r21, 8(r8) | addi r22, r0, 1 | pcmp.i p1, r19, 0, eq
	add r21, r21, r22 | sltu r20, r22, r20
	sw r21, 8(r8) | addi r21, r0, 0
	sub r23, r19, r21
	sltu r23, r0, r23
	psel r19, r20, r23, p1
	and r19, r19, r22
	bne r19, r21, .LBB19_24
.LBB19_30:
	addi r17, r0, 0
	beq r12, r17, .LBB19_37
# %bb.31:
	lw r17, 12(r8) | addi r18, r0, 0
	beq r17, r18, .LBB19_33
# %bb.32:
	lui r17, 65536
	addi r17, r17, 0
	sb r12, 0(r17)
	jal r0, .LBB19_36
.LBB19_33:
	lw r17, 0(r8) | addi r18, r0, 0
	beq r17, r18, .LBB19_36
# %bb.34:
	lw r18, 8(r8) | lw r19, 4(r8)
	bgeu r18, r19, .LBB19_36
# %bb.35:
	add r17, r17, r18
	sb r12, 0(r17)
.LBB19_36:
	lw r12, 8(r8) | addi r17, r0, 1
	add r12, r12, r17
	sw r12, 8(r8)
.LBB19_37:
	addi r12, r0, 1
	blt r16, r12, .LBB19_45
# %bb.38:
	addi r12, r30, -63
.LBB19_39:                              # =>This Inner Loop Header: Depth=1
	lw r18, 12(r8) | addi r19, r0, 0 | lbu r17, 0(r12)
	beq r18, r19, .LBB19_41
# %bb.40:                               #   in Loop: Header=BB19_39 Depth=1
	lui r18, 65536
	addi r18, r18, 0
	sb r17, 0(r18)
	jal r0, .LBB19_44
.LBB19_41:                              #   in Loop: Header=BB19_39 Depth=1
	lw r18, 0(r8) | addi r19, r0, 0
	beq r18, r19, .LBB19_44
# %bb.42:                               #   in Loop: Header=BB19_39 Depth=1
	lw r19, 8(r8) | lw r20, 4(r8)
	pcmp.r p1, r19, r20, geu
	add r18, r18, r19 ? !p1
	sb r17, 0(r18) ? !p1
.LBB19_44:                              #   in Loop: Header=BB19_39 Depth=1
	lw r17, 8(r8) | addi r18, r0, 1
	add r17, r17, r18 | add r12, r12, r18
	sw r17, 8(r8) | addi r17, r0, -1
	add r16, r16, r17 | addi r17, r0, 0
	bne r16, r17, .LBB19_39
.LBB19_45:
	lbu r12, 0(r9) | addi r16, r0, 17
	and r12, r12, r16 | addi r16, r0, 16
	bne r12, r16, .LBB19_55
# %bb.46:
	lw r12, 8(r9) | addi r16, r0, -1
	blt r16, r12, .LBB19_55
# %bb.47:
	addi r12, r0, 1
	blt r11, r12, .LBB19_55
# %bb.48:
	addi r16, r0, 0 | addi r12, r11, 0
.LBB19_49:                              # =>This Inner Loop Header: Depth=1
	addi r18, r12, 0 | addi r19, r0, 0 | lw r20, 12(r8) | addi r17, r16, 0
	sub r16, r18, r19 | addi r12, r0, -1
	sltiu r16, r16, 1 | add r12, r18, r12
	sub r16, r17, r16
	beq r20, r19, .LBB19_51
# %bb.50:                               #   in Loop: Header=BB19_49 Depth=1
	lui r19, 65536 | addi r20, r0, 48
	addi r19, r19, 0
	sb r20, 0(r19)
	jal r0, .LBB19_54
.LBB19_51:                              #   in Loop: Header=BB19_49 Depth=1
	lw r19, 0(r8) | addi r20, r0, 0
	beq r19, r20, .LBB19_54
# %bb.52:                               #   in Loop: Header=BB19_49 Depth=1
	lw r20, 8(r8) | lw r21, 4(r8)
	pcmp.r p2, r20, r21, geu
	add r19, r19, r20 ? !p2 | addi r20, r0, 48 ? !p2
	sb r20, 0(r19) ? !p2
.LBB19_54:                              #   in Loop: Header=BB19_49 Depth=1
	lw r19, 8(r8) | addi r20, r0, 1 | pcmp.i p1, r17, 0, eq
	add r19, r19, r20 | sltu r18, r20, r18
	sw r19, 8(r8) | addi r19, r0, 0
	sub r21, r17, r19
	sltu r21, r0, r21
	psel r17, r18, r21, p1
	and r17, r17, r20
	bne r17, r19, .LBB19_49
.LBB19_55:
	addi r12, r0, 1
	blt r13, r12, .LBB19_63
# %bb.56:
	addi r12, r0, 0
.LBB19_57:                              # =>This Inner Loop Header: Depth=1
	addi r17, r13, 0 | addi r18, r0, 0 | addi r16, r12, 0 | addi r12, r0, -1
	lw r19, 12(r8) | add r13, r17, r12 | sub r12, r17, r18
	sltiu r12, r12, 1
	sub r12, r16, r12
	beq r19, r18, .LBB19_59
# %bb.58:                               #   in Loop: Header=BB19_57 Depth=1
	lui r18, 65536 | addi r19, r0, 48
	addi r18, r18, 0
	sb r19, 0(r18)
	jal r0, .LBB19_62
.LBB19_59:                              #   in Loop: Header=BB19_57 Depth=1
	lw r18, 0(r8) | addi r19, r0, 0
	beq r18, r19, .LBB19_62
# %bb.60:                               #   in Loop: Header=BB19_57 Depth=1
	lw r19, 8(r8) | lw r20, 4(r8)
	pcmp.r p2, r19, r20, geu
	add r18, r18, r19 ? !p2 | addi r19, r0, 48 ? !p2
	sb r19, 0(r18) ? !p2
.LBB19_62:                              #   in Loop: Header=BB19_57 Depth=1
	lw r18, 8(r8) | addi r19, r0, 1 | pcmp.i p1, r16, 0, eq
	add r18, r18, r19 | sltu r17, r19, r17
	sw r18, 8(r8) | addi r18, r0, 0
	sub r20, r16, r18
	sltu r20, r0, r20
	psel r16, r17, r20, p1
	and r16, r16, r19
	bne r16, r18, .LBB19_57
.LBB19_63:
	addi r12, r0, 1
	blt r10, r12, .LBB19_71
# %bb.64:
	addi r12, r0, -1 | addi r13, r30, -60
	add r12, r13, r12
.LBB19_65:                              # =>This Inner Loop Header: Depth=1
	addi r13, r10, 0 | addi r10, r0, -1 | lw r16, 12(r8) | addi r17, r0, 0
	add r10, r13, r10 | add r13, r12, r13
	lbu r13, 0(r13)
	beq r16, r17, .LBB19_67
# %bb.66:                               #   in Loop: Header=BB19_65 Depth=1
	lui r16, 65536
	addi r16, r16, 0
	sb r13, 0(r16)
	jal r0, .LBB19_70
.LBB19_67:                              #   in Loop: Header=BB19_65 Depth=1
	lw r16, 0(r8) | addi r17, r0, 0
	beq r16, r17, .LBB19_70
# %bb.68:                               #   in Loop: Header=BB19_65 Depth=1
	lw r17, 8(r8) | lw r18, 4(r8)
	pcmp.r p1, r17, r18, geu
	add r16, r16, r17 ? !p1
	sb r13, 0(r16) ? !p1
.LBB19_70:                              #   in Loop: Header=BB19_65 Depth=1
	lw r13, 8(r8) | addi r16, r0, 1
	add r13, r13, r16
	sw r13, 8(r8) | add r13, r10, r16
	bltu r16, r13, .LBB19_65
.LBB19_71:
	lbu r9, 0(r9) | addi r10, r0, 1
	and r9, r9, r10 | addi r10, r0, 0
	beq r9, r10, .LBB19_80
# %bb.72:
	addi r9, r0, 1
	blt r11, r9, .LBB19_80
# %bb.73:
	addi r9, r0, 0
.LBB19_74:                              # =>This Inner Loop Header: Depth=1
	addi r12, r11, 0 | addi r13, r0, 0 | addi r10, r9, 0 | addi r9, r0, -1
	lw r16, 12(r8) | add r11, r12, r9 | sub r9, r12, r13
	sltiu r9, r9, 1
	sub r9, r10, r9
	beq r16, r13, .LBB19_76
# %bb.75:                               #   in Loop: Header=BB19_74 Depth=1
	lui r13, 65536 | addi r16, r0, 32
	addi r13, r13, 0
	sb r16, 0(r13)
	jal r0, .LBB19_79
.LBB19_76:                              #   in Loop: Header=BB19_74 Depth=1
	lw r13, 0(r8) | addi r16, r0, 0
	beq r13, r16, .LBB19_79
# %bb.77:                               #   in Loop: Header=BB19_74 Depth=1
	lw r16, 8(r8) | lw r17, 4(r8)
	pcmp.r p2, r16, r17, geu
	add r13, r13, r16 ? !p2 | addi r16, r0, 32 ? !p2
	sb r16, 0(r13) ? !p2
.LBB19_79:                              #   in Loop: Header=BB19_74 Depth=1
	lw r13, 8(r8) | addi r16, r0, 1 | pcmp.i p1, r10, 0, eq
	add r13, r13, r16 | sltu r12, r16, r12
	sw r13, 8(r8) | addi r13, r0, 0
	sub r17, r10, r13
	sltu r17, r0, r17
	psel r10, r12, r17, p1
	and r10, r10, r16
	bne r10, r13, .LBB19_74
.LBB19_80:
	lw r15, 12(r14) | lw r7, -28(r30)
	lw r6, -24(r30) | lw r5, -20(r30)
	lw r4, -16(r30) | lw r3, -12(r30)
	lw r2, -8(r30) | lw r1, -4(r30)
	lw r30, 8(r14) | addi r14, r14, 96
	jalr r0, r15, 0
.LBB19_81:
	auipc_hi r10, .L.str | auipc_hi r11, .L.str.1 | pcmp.i p1, r4, 0, eq | addi r18, r0, 0 | addi r16, r19, 0
	addi_lo r10, r10, .L.str | addi_lo r11, r11, .L.str.1 | addi r17, r1, 0
	psel r11, r11, r10, p1
.LBB19_82:                              # =>This Inner Loop Header: Depth=1
	addi r21, r30, -60 | addi r10, r0, 15 | pcmp.i p1, r17, 0, eq | addi r20, r0, 1
	and r10, r16, r10
	add r10, r11, r10
	lbu r19, 0(r10) | add r10, r18, r20 | add r18, r21, r18 | addi r21, r0, 28
	sll r21, r17, r21 | sb r19, 0(r18) | addi r18, r0, 4
	srl r19, r16, r18 | srl r18, r17, r18
	or r19, r19, r21 | addi r21, r0, 16 | addi r17, r18, 0 | addi r18, r10, 0
	sltu r16, r16, r21 | addi r21, r0, 0
	psel r16, r16, r21, p1
	and r20, r16, r20 | addi r16, r19, 0
	bne r20, r21, .LBB19_97
	jal r0, .LBB19_82
.LBB19_83:
	addi r6, r9, 0 | addi r9, r19, 0 | addi r10, r30, -60 | addi r5, r8, 0
	addi r8, r10, 0 | addi r10, r1, 0 | addi r7, r12, 0 | addi r3, r13, 0
	jal r15, vsa_utoa10_64
	addi r9, r6, 0 | addi r11, r0, 8 | addi r16, r0, 3 | addi r13, r3, 0
	lbu r17, 0(r9) | addi r12, r7, 0 | addi r10, r8, 0 | addi r8, r5, 0
	and r11, r17, r11
	srl r11, r11, r16 | addi r16, r0, 0
	jal r0, .LBB19_16
.LBB19_84:
	addi r10, r0, 100 | addi r11, r0, 0
	bltu r19, r10, .LBB19_92
# %bb.85:                               # %.preheader7
	addi r11, r0, 0 | addi r10, r19, 0
.LBB19_86:                              # =>This Inner Loop Header: Depth=1
	addi r16, r10, 0 | lui r10, 335544 | addi r17, r0, 5 | lui r18, 838861
	addi r10, r10, 1311 | addi r18, r18, -819 | addi r19, r0, 3 | addi r20, r30, -60
	mulhu r10, r16, r10 | add r20, r20, r11
	srl r10, r10, r17 | addi r17, r0, -100
	mul r17, r10, r17
	add r17, r17, r16
	mulhu r18, r17, r18
	srl r18, r18, r19 | addi r19, r0, 10
	mul r19, r18, r19
	sub r17, r17, r19 | addi r19, r0, 48
	or r17, r17, r19
	sb r17, 0(r20) | add r17, r18, r19 | addi r18, r0, 2
	add r11, r11, r18 | sb r17, 1(r20) | lui r17, 2
	addi r17, r17, 1807
	bltu r17, r16, .LBB19_86
	jal r0, .LBB19_94
.LBB19_87:
	auipc_hi r10, .L.str | auipc_hi r11, .L.str.1 | pcmp.i p1, r4, 0, eq | addi r16, r0, 0 | addi r17, r19, 0
	addi_lo r10, r10, .L.str | addi_lo r11, r11, .L.str.1
	psel r11, r11, r10, p1
.LBB19_88:                              # =>This Inner Loop Header: Depth=1
	addi r18, r17, 0 | addi r10, r0, 15 | addi r19, r30, -60
	and r10, r18, r10
	add r10, r11, r10
	lbu r17, 0(r10) | addi r10, r0, 1
	add r10, r16, r10 | add r16, r19, r16 | addi r19, r0, 16
	sb r17, 0(r16) | addi r16, r0, 4
	srl r17, r18, r16 | addi r16, r10, 0
	bltu r18, r19, .LBB19_97
	jal r0, .LBB19_88
.LBB19_89:
	addi r10, r0, 100 | addi r11, r0, 0
	bltu r19, r10, .LBB19_93
# %bb.90:                               # %.preheader
	addi r11, r0, 0 | addi r10, r19, 0
.LBB19_91:                              # =>This Inner Loop Header: Depth=1
	addi r16, r10, 0 | lui r10, 335544 | addi r17, r0, 5 | lui r18, 838861
	addi r10, r10, 1311 | addi r18, r18, -819 | addi r19, r0, 3 | addi r20, r30, -60
	mulhu r10, r16, r10 | add r20, r20, r11
	srl r10, r10, r17 | addi r17, r0, -100
	mul r17, r10, r17
	add r17, r17, r16
	mulhu r18, r17, r18
	srl r18, r18, r19 | addi r19, r0, 10
	mul r19, r18, r19
	sub r17, r17, r19 | addi r19, r0, 48
	or r17, r17, r19
	sb r17, 0(r20) | add r17, r18, r19 | addi r18, r0, 2
	add r11, r11, r18 | sb r17, 1(r20) | lui r17, 2
	addi r17, r17, 1807
	bltu r17, r16, .LBB19_91
	jal r0, .LBB19_94
.LBB19_103:
	addi r10, r16, 0
	jal r0, .LBB19_16
.LBB19_92:
	addi r10, r19, 0
	jal r0, .LBB19_94
.LBB19_93:
	addi r10, r19, 0
.LBB19_94:
	addi r16, r30, -60 | addi r17, r0, 10
	add r16, r16, r11
	bltu r10, r17, .LBB19_96
# %bb.95:
	addi r17, r0, 255 | addi r18, r0, 205 | addi r19, r30, -60
	and r17, r10, r17 | add r19, r19, r11
	mul r17, r17, r18 | addi r18, r0, 11
	srl r17, r17, r18 | addi r18, r0, 10
	mul r18, r17, r18
	sub r10, r10, r18 | addi r18, r0, 48
	or r10, r10, r18 | or r17, r17, r18
	sb r10, 0(r19) | addi r10, r0, 2
	add r10, r11, r10 | sb r17, 1(r16)
	jal r0, .LBB19_97
.LBB19_96:
	addi r16, r0, 48 | addi r17, r30, -60
	or r16, r10, r16 | addi r10, r0, 1
	or r10, r11, r10 | add r11, r17, r11
	sb r16, 0(r11)
.LBB19_97:
	lbu r17, 0(r9) | addi r19, r0, 8 | addi r11, r0, 3 | addi r16, r0, 0
	and r18, r17, r19
	srl r11, r18, r11
	bne r13, r19, .LBB19_16
.LBB19_98:
	addi r19, r0, 0
	bne r18, r19, .LBB19_99
	jal r0, .LBB19_16
.LBB19_99:
	addi r11, r30, -60 | addi r19, r0, 48 | addi r16, r0, 0
	add r11, r10, r11
	lbu r18, -1(r11) | addi r11, r0, 1
	beq r18, r19, .LBB19_16
# %bb.100:
	lw r18, 8(r9) | addi r16, r0, 0 | addi r11, r0, 1
	blt r10, r18, .LBB19_16
# %bb.101:
	addi r11, r0, 48
	sb r11, -63(r30) | addi r11, r0, 1
	addi r16, r11, 0
	jal r0, .LBB19_16
.Lfunc_end19:
	.size	vsa_emit_integer, .Lfunc_end19-vsa_emit_integer
                                        # -- End function
	.p2align	2                               # -- Begin function vsa_emit_str
	.type	vsa_emit_str,@function
vsa_emit_str:                           # @vsa_emit_str
# %bb.0:
	auipc_hi r11, .L.str.2 | addi r14, r14, -16 | pcmp.i p1, r10, 0, eq
	addi_lo r11, r11, .L.str.2 | sw r30, 8(r14) | addi r30, r14, 16
	psel r11, r11, r10, p1 | addi r10, r0, 0
.LBB20_1:                               # =>This Inner Loop Header: Depth=1
	add r12, r11, r10 | addi r13, r0, 1
	lbu r12, 0(r12) | add r10, r10, r13 | addi r13, r0, 0
	bne r12, r13, .LBB20_1
# %bb.2:
	addi r13, r0, -1 | lw r12, 8(r9) | addi r17, r0, 1 | addi r16, r0, 0
	add r10, r10, r13
	pcmp.r p1, r12, r10, ltu
	psel r12, r12, r10, p1 | lw r10, 4(r9)
	sub r13, r10, r12 | pcmp.r p2, r12, r10, lt
	psel r10, r13, r16, p2 | lbu r13, 0(r9)
	and r13, r13, r17
	bne r13, r16, .LBB20_11
# %bb.3:
	addi r13, r0, 1
	blt r10, r13, .LBB20_11
# %bb.4:
	addi r16, r0, 0 | addi r13, r10, 0
.LBB20_5:                               # =>This Inner Loop Header: Depth=1
	addi r18, r13, 0 | addi r19, r0, 0 | lw r20, 12(r8) | addi r17, r16, 0
	sub r16, r18, r19 | addi r13, r0, -1
	sltiu r16, r16, 1 | add r13, r18, r13
	sub r16, r17, r16
	beq r20, r19, .LBB20_7
# %bb.6:                                #   in Loop: Header=BB20_5 Depth=1
	lui r19, 65536 | addi r20, r0, 32
	addi r19, r19, 0
	sb r20, 0(r19)
	jal r0, .LBB20_10
.LBB20_7:                               #   in Loop: Header=BB20_5 Depth=1
	lw r19, 0(r8) | addi r20, r0, 0
	beq r19, r20, .LBB20_10
# %bb.8:                                #   in Loop: Header=BB20_5 Depth=1
	lw r20, 8(r8) | lw r21, 4(r8)
	pcmp.r p2, r20, r21, geu
	add r19, r19, r20 ? !p2 | addi r20, r0, 32 ? !p2
	sb r20, 0(r19) ? !p2
.LBB20_10:                              #   in Loop: Header=BB20_5 Depth=1
	lw r19, 8(r8) | addi r20, r0, 1 | pcmp.i p1, r17, 0, eq
	add r19, r19, r20 | sltu r18, r20, r18
	sw r19, 8(r8) | addi r19, r0, 0
	sub r21, r17, r19
	sltu r21, r0, r21
	psel r17, r18, r21, p1
	and r17, r17, r20
	bne r17, r19, .LBB20_5
.LBB20_11:
	addi r13, r0, 0
	beq r12, r13, .LBB20_19
# %bb.12:
	addi r13, r0, 0
	addi r16, r13, 0
.LBB20_13:                              # =>This Inner Loop Header: Depth=1
	add r17, r11, r13 | lw r18, 12(r8) | addi r19, r0, 0
	lbu r17, 0(r17)
	beq r18, r19, .LBB20_15
# %bb.14:                               #   in Loop: Header=BB20_13 Depth=1
	lui r18, 65536
	addi r18, r18, 0
	sb r17, 0(r18)
	jal r0, .LBB20_18
.LBB20_15:                              #   in Loop: Header=BB20_13 Depth=1
	lw r18, 0(r8) | addi r19, r0, 0
	beq r18, r19, .LBB20_18
# %bb.16:                               #   in Loop: Header=BB20_13 Depth=1
	lw r19, 8(r8) | lw r20, 4(r8)
	pcmp.r p2, r19, r20, geu
	add r18, r18, r19 ? !p2
	sb r17, 0(r18) ? !p2
.LBB20_18:                              #   in Loop: Header=BB20_13 Depth=1
	lw r17, 8(r8) | addi r18, r0, 1
	add r17, r17, r18 | add r13, r13, r18
	sw r17, 8(r8) | addi r17, r0, 0
	sub r19, r13, r17
	sltiu r19, r19, 1
	add r16, r16, r19 | sltu r19, r13, r12
	pcmp.i p1, r16, 0, eq
	psel r19, r19, r17, p1
	and r18, r19, r18
	bne r18, r17, .LBB20_13
.LBB20_19:
	lbu r9, 0(r9) | addi r11, r0, 1
	and r9, r9, r11 | addi r11, r0, 0
	beq r9, r11, .LBB20_28
# %bb.20:
	addi r9, r0, 1
	blt r10, r9, .LBB20_28
# %bb.21:
	addi r9, r0, 0
.LBB20_22:                              # =>This Inner Loop Header: Depth=1
	addi r12, r10, 0 | addi r13, r0, 0 | addi r11, r9, 0 | addi r9, r0, -1
	lw r16, 12(r8) | add r10, r12, r9 | sub r9, r12, r13
	sltiu r9, r9, 1
	sub r9, r11, r9
	beq r16, r13, .LBB20_24
# %bb.23:                               #   in Loop: Header=BB20_22 Depth=1
	lui r13, 65536 | addi r16, r0, 32
	addi r13, r13, 0
	sb r16, 0(r13)
	jal r0, .LBB20_27
.LBB20_24:                              #   in Loop: Header=BB20_22 Depth=1
	lw r13, 0(r8) | addi r16, r0, 0
	beq r13, r16, .LBB20_27
# %bb.25:                               #   in Loop: Header=BB20_22 Depth=1
	lw r16, 8(r8) | lw r17, 4(r8)
	pcmp.r p2, r16, r17, geu
	add r13, r13, r16 ? !p2 | addi r16, r0, 32 ? !p2
	sb r16, 0(r13) ? !p2
.LBB20_27:                              #   in Loop: Header=BB20_22 Depth=1
	lw r13, 8(r8) | addi r16, r0, 1 | pcmp.i p1, r11, 0, eq
	add r13, r13, r16 | sltu r12, r16, r12
	sw r13, 8(r8) | addi r13, r0, 0
	sub r17, r11, r13
	sltu r17, r0, r17
	psel r11, r12, r17, p1
	and r11, r11, r16
	bne r11, r13, .LBB20_22
.LBB20_28:
	lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
.Lfunc_end20:
	.size	vsa_emit_str, .Lfunc_end20-vsa_emit_str
                                        # -- End function
	.p2align	2                               # -- Begin function vsa_utoa10_64
	.type	vsa_utoa10_64,@function
vsa_utoa10_64:                          # @vsa_utoa10_64
# %bb.0:
	lui r12, 16 | addi r14, r14, -48 | addi r11, r0, 4 | addi r13, r0, 0
	addi r12, r12, 0 | sw r30, 8(r14) | addi r30, r14, 48 | srl r11, r10, r11
	bltu r10, r12, .LBB21_2
# %bb.1:
	lui r12, 1 | lui r13, 65535
	addi r12, r12, -1 | addi r13, r13, 0
	and r11, r11, r12 | addi r12, r0, 4
	srl r12, r10, r12
	and r12, r12, r13 | addi r13, r0, 18
	or r12, r12, r11 | lui r11, 274878
	addi r11, r11, -381
	mulhu r11, r12, r11
	srl r11, r11, r13 | lui r13, 244
	addi r13, r13, 576
	mul r13, r11, r13
	sub r12, r12, r13 | addi r13, r0, 1
	sw r12, -32(r30)
.LBB21_2:
	addi r12, r0, 0
	beq r11, r12, .LBB21_4
# %bb.3:
	addi r16, r0, 2 | addi r12, r0, 1
	add r12, r13, r12 | sll r13, r13, r16 | addi r16, r30, -32
	add r13, r16, r13
	sw r11, 0(r13) | addi r11, r0, 8
	sll r10, r10, r11 | lui r11, 1
	addi r11, r11, -256
	and r10, r10, r11 | addi r11, r0, 24
	srl r11, r9, r11
	or r13, r10, r11
	jal r0, .LBB21_5
.LBB21_4:
	lui r12, 1 | addi r11, r0, 8 | lui r16, 16
	addi r12, r12, -256 | sll r11, r10, r11 | addi r16, r16, 0
	and r11, r11, r12 | addi r12, r0, 24
	srl r12, r9, r12
	or r13, r11, r12 | addi r12, r0, 1 | addi r11, r0, 0
	bltu r10, r16, .LBB21_8
.LBB21_5:
	addi r10, r30, -32 | addi r11, r12, 0
.LBB21_6:                               # =>This Inner Loop Header: Depth=1
	lw r16, 0(r10) | addi r17, r0, 12
	sll r16, r16, r17 | addi r17, r0, 18
	add r16, r16, r13 | lui r13, 274878
	addi r13, r13, -381
	mulhu r13, r16, r13
	srl r13, r13, r17 | lui r17, 244
	addi r17, r17, 576
	mul r17, r13, r17
	sub r16, r16, r17
	sw r16, 0(r10) | addi r16, r0, -1
	add r11, r11, r16 | addi r16, r0, 4
	add r10, r10, r16 | addi r16, r0, 0
	beq r11, r16, .LBB21_7
	jal r0, .LBB21_6
.LBB21_7:
	addi r11, r12, 0
.LBB21_8:
	addi r10, r0, 0
	beq r13, r10, .LBB21_10
# %bb.9:
	addi r12, r0, 2 | addi r10, r0, 1
	add r10, r11, r10 | sll r11, r11, r12 | addi r12, r30, -32
	add r11, r12, r11
	sw r13, 0(r11) | addi r11, r10, 0
.LBB21_10:
	lui r12, 1 | addi r10, r0, 12
	addi r12, r12, -1 | srl r10, r9, r10
	and r10, r10, r12 | addi r12, r0, 1
	blt r11, r12, .LBB21_16
# %bb.11:                               # %.preheader4
	addi r13, r11, 0 | addi r25, r0, 3 | addi r12, r30, -32
	blt r13, r25, .LBB21_15
# %bb.12:
	setrot 0, 0, 0, 0, 0, 0
	addi r23, r10, 0 | addi r17, r12, 0 | addi r19, r13, 0 | addi r24, r0, 8
	addi r25, r0, 1 | setrot 0, 8, 0, 0, 0, 0
.LBB21_13:                              # =>This Inner Loop Header: Depth=1
	lw r16, 0(r17) | lui r21, 244 | lui r20, 274878 | addi r18, r17, 4
	addi r22, r21, 576 | slli r21, r16, 12 | addi r16, r20, -381 | addi r20, r19, -1
	add r21, r21, r23
	mulhu r16, r21, r16
	srli r16, r16, 18
	mul r22, r16, r22
	sub r21, r21, r22
	sw r21, 0(r17)
	rot 3 | bne r19, r25, .LBB21_13
# %bb.14:
	addi r10, r23, 0 | setrot 0, 0, 0, 0, 0, 0
	jal r0, .LBB21_16
.LBB21_15:                              # =>This Inner Loop Header: Depth=1
	lw r16, 0(r12) | addi r17, r0, 12
	sll r16, r16, r17 | addi r17, r0, 18
	add r16, r16, r10 | lui r10, 274878
	addi r10, r10, -381
	mulhu r10, r16, r10
	srl r10, r10, r17 | lui r17, 244
	addi r17, r17, 576
	mul r17, r10, r17
	sub r16, r16, r17
	sw r16, 0(r12) | addi r16, r0, -1
	add r13, r13, r16 | addi r16, r0, 4
	add r12, r12, r16 | addi r16, r0, 0
	beq r13, r16, .LBB21_16
	jal r0, .LBB21_15
.LBB21_16:
	addi r12, r0, 0
	beq r10, r12, .LBB21_18
# %bb.17:
	addi r13, r0, 2 | addi r12, r0, 1
	add r12, r11, r12 | sll r11, r11, r13 | addi r13, r30, -32
	add r11, r13, r11
	sw r10, 0(r11) | addi r11, r12, 0
.LBB21_18:
	lui r10, 1
	addi r10, r10, -1
	and r9, r9, r10 | addi r10, r0, 1
	blt r11, r10, .LBB21_24
# %bb.19:                               # %.preheader2
	addi r12, r11, 0 | addi r24, r0, 3 | addi r10, r30, -32
	blt r12, r24, .LBB21_23
# %bb.20:
	setrot 0, 0, 0, 0, 0, 0
	addi r23, r9, 0 | addi r17, r10, 0 | addi r19, r12, 0 | addi r13, r0, 8
	addi r24, r0, 1 | setrot 0, 8, 0, 0, 0, 0
.LBB21_21:                              # =>This Inner Loop Header: Depth=1
	lw r16, 0(r17) | lui r21, 244 | lui r20, 274878 | addi r18, r17, 4
	addi r22, r21, 576 | slli r21, r16, 12 | addi r16, r20, -381 | addi r20, r19, -1
	add r21, r21, r23
	mulhu r16, r21, r16
	srli r16, r16, 18
	mul r22, r16, r22
	sub r21, r21, r22
	sw r21, 0(r17)
	rot 3 | bne r19, r24, .LBB21_21
# %bb.22:
	addi r9, r23, 0 | setrot 0, 0, 0, 0, 0, 0
	jal r0, .LBB21_24
.LBB21_23:                              # =>This Inner Loop Header: Depth=1
	lw r13, 0(r10) | addi r16, r0, 12
	sll r13, r13, r16 | addi r16, r0, 18
	add r13, r13, r9 | lui r9, 274878
	addi r9, r9, -381
	mulhu r9, r13, r9
	srl r9, r9, r16 | lui r16, 244
	addi r16, r16, 576
	mul r16, r9, r16
	sub r13, r13, r16
	sw r13, 0(r10) | addi r13, r0, -1
	add r12, r12, r13 | addi r13, r0, 4
	add r10, r10, r13 | addi r13, r0, 0
	beq r12, r13, .LBB21_24
	jal r0, .LBB21_23
.LBB21_24:
	addi r10, r0, 0
	beq r9, r10, .LBB21_27
# %bb.25:
	addi r12, r0, 2 | addi r10, r0, 1
	add r10, r11, r10 | sll r11, r11, r12 | addi r12, r30, -32
	add r11, r12, r11
	sw r9, 0(r11) | addi r11, r10, 0
.LBB21_26:
	addi r10, r0, 1 | addi r9, r0, 0
	blt r11, r10, .LBB21_36
	jal r0, .LBB21_29
.LBB21_27:
	addi r9, r0, 0
	bne r11, r9, .LBB21_26
# %bb.28:
	addi r9, r0, 0 | addi r11, r0, 1
	sw r9, -32(r30)
.LBB21_29:
	addi r9, r0, -1 | addi r19, r0, 0
	add r10, r11, r9 | addi r9, r0, 1 | addi r20, r19, 0
	add r12, r8, r9 | addi r9, r0, 2
	add r13, r8, r9 | addi r9, r0, 3
	add r16, r8, r9 | addi r9, r0, 4
	add r17, r8, r9 | addi r9, r0, 5
	add r18, r8, r9
.LBB21_30:                              # =>This Loop Header: Depth=1
                                        #     Child Loop BB21_32 Depth 2
	addi r9, r0, 2 | addi r21, r30, -32
	sll r9, r19, r9
	add r9, r21, r9
	lw r21, 0(r9)
	beq r19, r10, .LBB21_31
	jal r0, .LBB21_33
.LBB21_31:                              #   in Loop: Header=BB21_30 Depth=1
	addi r9, r0, 0 | addi r22, r0, 48 | addi r23, r0, 1 | addi r24, r8, 0
	beq r21, r9, .LBB21_34
.LBB21_32:                              #   Parent Loop BB21_30 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lui r9, 838861 | addi r22, r21, 0 | addi r21, r0, 3 | addi r23, r0, 10
	addi r9, r9, -819 | addi r24, r0, 48
	mulhu r9, r22, r9
	srl r21, r9, r21
	mul r9, r21, r23
	sub r9, r22, r9
	or r24, r9, r24 | addi r9, r0, 1
	add r9, r20, r9 | add r20, r8, r20
	sb r24, 0(r20) | addi r20, r9, 0
	bltu r22, r23, .LBB21_35
	jal r0, .LBB21_32
.LBB21_33:                              #   in Loop: Header=BB21_30 Depth=1
	lui r9, 838861 | addi r22, r0, 3 | add r25, r8, r20
	addi r9, r9, -819
	mulhu r9, r21, r9
	srl r23, r9, r22 | addi r9, r0, 10
	mul r22, r23, r9
	sub r24, r21, r22 | addi r22, r0, 48
	or r24, r24, r22
	sb r24, 0(r25) | lui r24, 104858
	addi r24, r24, -1638
	mulhu r25, r23, r24
	mul r25, r25, r9
	sub r23, r23, r25 | add r25, r12, r20
	or r23, r23, r22
	sb r23, 0(r25) | lui r23, 335544 | addi r25, r0, 5
	addi r23, r23, 1311
	mulhu r23, r21, r23
	srl r23, r23, r25
	mulhu r26, r23, r24
	mul r26, r26, r9
	sub r23, r23, r26 | add r26, r13, r20
	or r23, r23, r22
	sb r23, 0(r26) | lui r23, 67109
	addi r23, r23, -557
	mulhu r26, r21, r23 | addi r23, r0, 6
	srl r26, r26, r23
	mulhu r27, r26, r24
	mul r27, r27, r9
	sub r26, r26, r27 | add r27, r16, r20
	or r26, r26, r22
	sb r26, 0(r27) | lui r26, 858993 | addi r27, r0, 13
	addi r26, r26, 1881
	mulhu r26, r21, r26 | srl r21, r21, r25 | addi r25, r0, 19
	srl r26, r26, r27
	mulhu r24, r26, r24
	mul r24, r24, r9
	sub r24, r26, r24 | add r26, r17, r20
	or r24, r24, r22
	sb r24, 0(r26) | lui r24, 42950
	addi r24, r24, -1339
	mulhu r21, r21, r24 | addi r24, r0, 7
	srl r21, r21, r24 | lui r24, 13
	addi r24, r24, -819
	mul r24, r21, r24
	srl r24, r24, r25
	mul r9, r24, r9 | addi r24, r18, 0
	sub r9, r21, r9
	or r22, r9, r22
.LBB21_34:                              #   in Loop: Header=BB21_30 Depth=1
	add r9, r20, r23 | add r20, r24, r20
	sb r22, 0(r20)
.LBB21_35:                              #   in Loop: Header=BB21_30 Depth=1
	addi r20, r0, 1
	add r19, r19, r20 | addi r20, r9, 0
	bne r19, r11, .LBB21_30
.LBB21_36:
	addi r8, r9, 0 | lw r30, 8(r14) | addi r14, r14, 48
	jalr r0, r15, 0
.Lfunc_end21:
	.size	vsa_utoa10_64, .Lfunc_end21-vsa_utoa10_64
                                        # -- End function
	.type	vsa_stdin_obj,@object           # @vsa_stdin_obj
	.section	.sbss,"aw",@nobits
	.p2align	2, 0x0
vsa_stdin_obj:
	.zero	4
	.size	vsa_stdin_obj, 4

	.type	stdin,@object                   # @stdin
	.section	.sdata,"aw",@progbits
	.globl	stdin
	.p2align	2, 0x0
stdin:
	.long	vsa_stdin_obj
	.size	stdin, 4

	.type	vsa_stdout_obj,@object          # @vsa_stdout_obj
	.p2align	2, 0x0
vsa_stdout_obj:
	.long	1                               # 0x1
	.size	vsa_stdout_obj, 4

	.type	stdout,@object                  # @stdout
	.globl	stdout
	.p2align	2, 0x0
stdout:
	.long	vsa_stdout_obj
	.size	stdout, 4

	.type	vsa_stderr_obj,@object          # @vsa_stderr_obj
	.p2align	2, 0x0
vsa_stderr_obj:
	.long	2                               # 0x2
	.size	vsa_stderr_obj, 4

	.type	stderr,@object                  # @stderr
	.globl	stderr
	.p2align	2, 0x0
stderr:
	.long	vsa_stderr_obj
	.size	stderr, 4

	.type	vsa_vformat.nil,@object         # @vsa_vformat.nil
	.section	.rodata,"a",@progbits
vsa_vformat.nil:
	.asciz	"(nil)"
	.size	vsa_vformat.nil, 6

	.type	.L.str,@object                  # @.str
	.section	.rodata.str1.1,"aMS",@progbits,1
.L.str:
	.asciz	"0123456789ABCDEF"
	.size	.L.str, 17

	.type	.L.str.1,@object                # @.str.1
.L.str.1:
	.asciz	"0123456789abcdef"
	.size	.L.str.1, 17

	.type	.L.str.2,@object                # @.str.2
.L.str.2:
	.asciz	"(null)"
	.size	.L.str.2, 7

	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
