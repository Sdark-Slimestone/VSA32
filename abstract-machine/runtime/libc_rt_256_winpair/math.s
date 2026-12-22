	.text
	.file	"math.c"
	.globl	fabs                            # -- Begin function fabs
	.p2align	2
	.type	fabs,@function
fabs:                                   # @fabs
# %bb.0:
	win 1
	.globl fabs$win
fabs$win:
	lui r8, 524288 | addi r14, r30, 0 | sw r25, 0(r24)
	addi r8, r8, -1
	and r8, r26, r8
	sw r8, 4(r24)
	jalr r0, r31, 0 | win -1
.Lfunc_end0:
	.size	fabs, .Lfunc_end0-fabs
                                        # -- End function
	.globl	fabsf                           # -- Begin function fabsf
	.p2align	2
	.type	fabsf,@function
fabsf:                                  # @fabsf
# %bb.0:
	win 1
	.globl fabsf$win
fabsf$win:
	lui r8, 524288 | addi r14, r30, 0
	addi r8, r8, -1
	and r24, r24, r8
	jalr r0, r31, 0 | win -1
.Lfunc_end1:
	.size	fabsf, .Lfunc_end1-fabsf
                                        # -- End function
	.globl	copysign                        # -- Begin function copysign
	.p2align	2
	.type	copysign,@function
copysign:                               # @copysign
# %bb.0:
	win 1
	.globl copysign$win
copysign$win:
	lui r8, 524288 | addi r14, r30, 0 | sw r25, 0(r24)
	addi r9, r8, -1 | addi r8, r8, 0
	and r9, r26, r9 | and r8, r28, r8
	or r8, r8, r9
	sw r8, 4(r24)
	jalr r0, r31, 0 | win -1
.Lfunc_end2:
	.size	copysign, .Lfunc_end2-copysign
                                        # -- End function
	.globl	copysignf                       # -- Begin function copysignf
	.p2align	2
	.type	copysignf,@function
copysignf:                              # @copysignf
# %bb.0:
	win 1
	.globl copysignf$win
copysignf$win:
	lui r8, 524288 | addi r14, r30, 0
	addi r9, r8, -1 | addi r8, r8, 0
	and r9, r24, r9 | and r8, r25, r8
	or r24, r8, r9
	jalr r0, r31, 0 | win -1
.Lfunc_end3:
	.size	copysignf, .Lfunc_end3-copysignf
                                        # -- End function
	.globl	floor                           # -- Begin function floor
	.p2align	2
	.type	floor,@function
floor:                                  # @floor
# %bb.0:
	win 1
	.globl floor$win
floor$win:
	addi r8, r0, 20 | addi r9, r0, 2047 | addi r14, r30, -16
	srl r8, r26, r8
	and r8, r8, r9 | addi r9, r0, 1074
	bltu r9, r8, .LBB4_8
# %bb.1:
	addi r9, r0, 1022
	bltu r9, r8, .LBB4_4
# %bb.2:
	lui r8, 524288 | addi r9, r0, 0
	addi r8, r8, -1
	and r8, r26, r8
	or r8, r25, r8
	beq r8, r9, .LBB4_8
# %bb.3:
	lui r8, 786176 | addi r25, r0, 0 | pcmp.i p1, r26, 0, lt
	addi r8, r8, 0
	psel r26, r25, r8, !p1 | jal r0, .LBB4_8
.LBB4_4:
	addi r9, r0, 1075 | addi r16, r0, 0 | addi r17, r26, 0 | addi r18, r25, 0
	addi r10, r16, 0 | sub r11, r9, r8 | addi r9, r0, 4 | addi r8, r30, -8
	or r20, r8, r9 | addi r9, r0, 1 | addi r19, r24, 0
	jal r15, __ashldi3 | win 1
	lw r9, -8(r30) | lw r8, 0(r20) | addi r11, r0, -1 | addi r25, r18, 0
	sub r10, r9, r16 | addi r26, r17, 0 | add r11, r9, r11 | addi r24, r19, 0
	sltiu r10, r10, 1 | and r11, r11, r25
	sub r10, r8, r10
	and r10, r10, r26
	or r10, r11, r10
	beq r10, r16, .LBB4_8
# %bb.5:
	addi r10, r0, 0
	sub r11, r9, r10
	sltu r11, r0, r11
	add r11, r8, r11
	sub r12, r10, r11 | sub r10, r10, r9
	and r11, r10, r25 | and r10, r12, r26 | addi r12, r0, -1
	blt r12, r26, .LBB4_7
	jal r0, .LBB4_6
.LBB4_7:
	addi r25, r11, 0 | addi r26, r10, 0
.LBB4_8:
	sw r25, 0(r24) | sw r26, 4(r24)
	jalr r0, r31, 0 | win -1
.LBB4_6:
	add r25, r11, r9 | add r8, r10, r8
	sltu r9, r25, r11
	add r26, r8, r9
	jal r0, .LBB4_8
.Lfunc_end4:
	.size	floor, .Lfunc_end4-floor
                                        # -- End function
	.globl	ceil                            # -- Begin function ceil
	.p2align	2
	.type	ceil,@function
ceil:                                   # @ceil
# %bb.0:
	win 1
	.globl ceil$win
ceil$win:
	addi r8, r0, 20 | addi r9, r0, 2047 | addi r14, r30, -16
	srl r8, r26, r8
	and r8, r8, r9 | addi r9, r0, 1074
	bltu r9, r8, .LBB5_6
# %bb.1:
	addi r9, r0, 1022
	bltu r9, r8, .LBB5_4
# %bb.2:
	lui r8, 524288 | addi r9, r0, 0
	addi r8, r8, -1
	and r8, r26, r8
	or r8, r25, r8
	beq r8, r9, .LBB5_6
# %bb.3:
	lui r8, 524288 | lui r9, 261888 | pcmp.i p1, r26, 0, lt | addi r25, r0, 0
	addi r8, r8, 0 | addi r9, r9, 0
	psel r26, r9, r8, !p1 | jal r0, .LBB5_6
.LBB5_4:
	addi r9, r0, 1075 | addi r16, r0, 0 | addi r17, r26, 0 | addi r18, r25, 0
	addi r10, r16, 0 | sub r11, r9, r8 | addi r8, r30, -8 | addi r9, r0, 4
	or r20, r8, r9 | addi r9, r0, 1 | addi r19, r24, 0
	jal r15, __ashldi3 | win 1
	lw r8, -8(r30) | lw r9, 0(r20) | addi r11, r0, -1 | addi r25, r18, 0
	sub r10, r8, r16 | addi r26, r17, 0 | add r11, r8, r11 | addi r24, r19, 0
	sltiu r10, r10, 1 | and r11, r11, r25
	sub r10, r9, r10
	and r10, r10, r26
	or r10, r11, r10
	beq r10, r16, .LBB5_6
# %bb.5:
	addi r10, r0, 0 | pcmp.i p2, r26, 0, lt | pcmp.i p1, r26, 0, lt
	sub r12, r8, r10 | sub r11, r10, r8 | psel r8, r10, r8, p2
	sltu r12, r0, r12 | and r11, r11, r25
	add r12, r9, r12 | psel r9, r10, r9, p1 | add r25, r11, r8
	sub r12, r10, r12 | sltu r8, r25, r11
	and r12, r12, r26
	add r9, r12, r9
	add r26, r9, r8
.LBB5_6:
	sw r25, 0(r24) | sw r26, 4(r24)
	jalr r0, r31, 0 | win -1
.Lfunc_end5:
	.size	ceil, .Lfunc_end5-ceil
                                        # -- End function
	.globl	trunc                           # -- Begin function trunc
	.p2align	2
	.type	trunc,@function
trunc:                                  # @trunc
# %bb.0:
	win 1
	.globl trunc$win
trunc$win:
	addi r8, r0, 20 | addi r9, r0, 2047 | addi r14, r30, -16
	srl r8, r26, r8
	and r8, r8, r9 | addi r9, r0, 1074
	bltu r9, r8, .LBB6_4
# %bb.1:
	addi r9, r0, 1022
	bltu r9, r8, .LBB6_3
# %bb.2:
	lui r8, 524288 | addi r25, r0, 0
	addi r8, r8, 0
	and r26, r26, r8
	jal r0, .LBB6_4
.LBB6_3:
	addi r9, r0, 1075 | addi r16, r26, 0 | addi r17, r25, 0 | addi r18, r24, 0
	sub r11, r9, r8 | addi r9, r0, 4 | addi r8, r30, -8
	or r19, r8, r9 | addi r9, r0, -1
	addi r10, r9, 0
	jal r15, __ashldi3 | win 1
	addi r25, r17, 0 | addi r26, r16, 0 | lw r8, 0(r19) | lw r9, -8(r30)
	addi r24, r18, 0 | and r26, r8, r26 | and r25, r9, r25
.LBB6_4:
	sw r25, 0(r24) | sw r26, 4(r24)
	jalr r0, r31, 0 | win -1
.Lfunc_end6:
	.size	trunc, .Lfunc_end6-trunc
                                        # -- End function
	.globl	round                           # -- Begin function round
	.p2align	2
	.type	round,@function
round:                                  # @round
# %bb.0:
	win 1
	.globl round$win
round$win:
	lui r8, 261632 | lui r10, 262656 | addi r9, r0, 0 | addi r14, r30, -16
	addi r8, r8, 0 | addi r10, r10, 0
	add r10, r8, r10
	and r16, r26, r10 | lui r10, 524288
	addi r10, r10, -1
	and r17, r26, r10 | addi r10, r0, 20
	srl r18, r17, r10 | or r10, r25, r17
	beq r10, r9, .LBB7_7
# %bb.1:
	addi r9, r0, 1074
	bltu r9, r18, .LBB7_7
# %bb.2:
	addi r9, r0, 1022
	bltu r9, r18, .LBB7_6
# %bb.3:
	sltu r9, r17, r8 | addi r10, r0, 1 | pcmp.r p1, r17, r8, eq
	xori r9, r9, 1
	psel r9, r10, r9, p1
	and r9, r9, r10 | addi r10, r0, 0
	bne r9, r10, .LBB7_5
# %bb.4:
	lui r8, 524288 | addi r25, r0, 0
	addi r8, r8, 0
	and r26, r26, r8
	jal r0, .LBB7_7
.LBB7_5:
	lui r9, 256 | add r8, r8, r16 | addi r25, r0, 0
	addi r9, r9, 0
	add r26, r8, r9
	jal r0, .LBB7_7
.LBB7_6:
	addi r8, r0, 1075 | addi r9, r0, -1 | addi r20, r0, 4 | addi r22, r25, 0
	addi r10, r9, 0 | sub r11, r8, r18 | addi r8, r30, -8 | addi r19, r24, 0
	or r21, r8, r20
	jal r15, __ashldi3 | win 1
	addi r8, r0, 1074 | addi r9, r0, 1 | addi r10, r0, 0 | lw r21, 0(r21)
	lw r23, -8(r30) | sub r11, r8, r18 | addi r8, r30, -16
	or r18, r8, r20
	jal r15, __ashldi3 | win 1
	lw r9, -16(r30) | lw r8, 0(r18) | addi r24, r19, 0
	add r10, r9, r22 | add r8, r8, r17
	sltu r9, r10, r9 | and r25, r10, r23
	add r8, r8, r9
	and r8, r8, r21
	or r26, r8, r16
.LBB7_7:
	sw r25, 0(r24) | sw r26, 4(r24)
	jalr r0, r31, 0 | win -1
.Lfunc_end7:
	.size	round, .Lfunc_end7-round
                                        # -- End function
	.globl	floorf                          # -- Begin function floorf
	.p2align	2
	.type	floorf,@function
floorf:                                 # @floorf
# %bb.0:
	win 1
	.globl floorf$win
floorf$win:
	addi r10, r0, 4 | addi r8, r30, -8 | addi r9, r24, 0 | addi r14, r30, -16
	or r16, r8, r10
	jal r15, __extendsfdf2 | win 1
	lw r9, 0(r16) | addi r10, r0, 20 | addi r11, r0, 2047 | lw r8, -8(r30)
	srl r10, r9, r10
	and r10, r10, r11 | addi r11, r0, 1074
	bltu r11, r10, .LBB8_8
# %bb.1:
	addi r11, r0, 1022
	bltu r11, r10, .LBB8_4
# %bb.2:
	lui r10, 524288 | addi r11, r0, 0
	addi r10, r10, -1
	and r10, r9, r10
	or r10, r8, r10
	beq r10, r11, .LBB8_8
# %bb.3:
	lui r8, 786176 | pcmp.i p1, r9, 0, lt
	addi r10, r8, 0 | addi r8, r0, 0
	psel r9, r8, r10, !p1 | jal r0, .LBB8_8
.LBB8_4:
	addi r11, r0, 1075 | addi r12, r0, 4 | addi r16, r0, 0 | addi r17, r8, 0
	sub r11, r11, r10 | addi r10, r30, -16 | addi r18, r9, 0
	or r19, r10, r12 | addi r12, r0, 1 | addi r8, r10, 0 | addi r10, r16, 0
	addi r9, r12, 0
	jal r15, __ashldi3 | win 1
	addi r8, r17, 0 | addi r9, r18, 0 | lw r10, 0(r19) | lw r11, -16(r30)
	sub r12, r11, r16 | addi r13, r0, -1
	sltiu r12, r12, 1 | add r13, r11, r13
	sub r12, r10, r12 | and r13, r13, r8
	and r12, r12, r9
	or r12, r13, r12
	beq r12, r16, .LBB8_8
# %bb.5:
	addi r12, r0, 0
	sub r13, r11, r12
	sltu r13, r0, r13
	add r13, r10, r13
	sub r16, r12, r13 | sub r12, r12, r11
	and r13, r12, r8 | addi r8, r0, -1 | and r12, r16, r9
	blt r8, r9, .LBB8_7
	jal r0, .LBB8_6
.LBB8_7:
	addi r8, r13, 0 | addi r9, r12, 0
.LBB8_8:
	jal r15, __truncdfsf2 | win 1
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.LBB8_6:
	add r8, r13, r11 | add r10, r12, r10
	sltu r9, r8, r13
	add r9, r10, r9
	jal r0, .LBB8_8
.Lfunc_end8:
	.size	floorf, .Lfunc_end8-floorf
                                        # -- End function
	.globl	ceilf                           # -- Begin function ceilf
	.p2align	2
	.type	ceilf,@function
ceilf:                                  # @ceilf
# %bb.0:
	win 1
	.globl ceilf$win
ceilf$win:
	addi r10, r0, 4 | addi r8, r30, -8 | addi r9, r24, 0 | addi r14, r30, -16
	or r16, r8, r10
	jal r15, __extendsfdf2 | win 1
	lw r9, 0(r16) | addi r10, r0, 20 | addi r11, r0, 2047 | lw r8, -8(r30)
	srl r10, r9, r10
	and r10, r10, r11 | addi r11, r0, 1074
	bltu r11, r10, .LBB9_6
# %bb.1:
	addi r11, r0, 1022
	bltu r11, r10, .LBB9_4
# %bb.2:
	lui r10, 524288 | addi r11, r0, 0
	addi r10, r10, -1
	and r10, r9, r10
	or r10, r8, r10
	beq r10, r11, .LBB9_6
# %bb.3:
	lui r8, 524288 | lui r10, 261888 | pcmp.i p1, r9, 0, lt
	addi r8, r8, 0 | addi r10, r10, 0
	psel r9, r10, r8, !p1 | addi r8, r0, 0
	jal r0, .LBB9_6
.LBB9_4:
	addi r11, r0, 1075 | addi r12, r0, 4 | addi r16, r0, 0 | addi r17, r8, 0
	sub r11, r11, r10 | addi r10, r30, -16 | addi r18, r9, 0
	or r19, r10, r12 | addi r12, r0, 1 | addi r8, r10, 0 | addi r10, r16, 0
	addi r9, r12, 0
	jal r15, __ashldi3 | win 1
	addi r8, r17, 0 | addi r9, r18, 0 | lw r11, 0(r19) | lw r10, -16(r30)
	sub r12, r10, r16 | addi r13, r0, -1
	sltiu r12, r12, 1 | add r13, r10, r13
	sub r12, r11, r12 | and r13, r13, r8
	and r12, r12, r9
	or r12, r13, r12
	beq r12, r16, .LBB9_6
# %bb.5:
	addi r12, r0, 0 | pcmp.i p2, r9, 0, lt | pcmp.i p1, r9, 0, lt
	sub r16, r10, r12 | sub r13, r12, r10
	sltu r16, r0, r16 | and r13, r13, r8 | psel r8, r12, r10, p2
	add r16, r11, r16 | psel r11, r12, r11, p1 | add r8, r13, r8
	sub r16, r12, r16
	and r16, r16, r9 | sltu r9, r8, r13
	add r10, r16, r11
	add r9, r10, r9
.LBB9_6:
	jal r15, __truncdfsf2 | win 1
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end9:
	.size	ceilf, .Lfunc_end9-ceilf
                                        # -- End function
	.globl	truncf                          # -- Begin function truncf
	.p2align	2
	.type	truncf,@function
truncf:                                 # @truncf
# %bb.0:
	win 1
	.globl truncf$win
truncf$win:
	addi r10, r0, 4 | addi r8, r30, -8 | addi r9, r24, 0 | addi r14, r30, -16
	or r16, r8, r10
	jal r15, __extendsfdf2 | win 1
	lw r9, 0(r16) | addi r10, r0, 20 | addi r11, r0, 2047 | lw r8, -8(r30)
	srl r10, r9, r10
	and r10, r10, r11 | addi r11, r0, 1074
	bltu r11, r10, .LBB10_4
# %bb.1:
	addi r11, r0, 1022
	bltu r11, r10, .LBB10_3
# %bb.2:
	lui r8, 524288
	addi r8, r8, 0
	and r9, r9, r8 | addi r8, r0, 0
	jal r0, .LBB10_4
.LBB10_3:
	addi r12, r0, 4 | addi r11, r0, 1075 | addi r16, r8, 0 | addi r17, r9, 0
	sub r11, r11, r10 | addi r10, r30, -16
	or r18, r10, r12 | addi r12, r0, -1 | addi r8, r10, 0
	addi r9, r12, 0 | addi r10, r12, 0
	jal r15, __ashldi3 | win 1
	addi r8, r16, 0 | addi r9, r17, 0 | lw r10, 0(r18) | lw r11, -16(r30)
	and r9, r10, r9 | and r8, r11, r8
.LBB10_4:
	jal r15, __truncdfsf2 | win 1
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end10:
	.size	truncf, .Lfunc_end10-truncf
                                        # -- End function
	.globl	roundf                          # -- Begin function roundf
	.p2align	2
	.type	roundf,@function
roundf:                                 # @roundf
# %bb.0:
	win 1
	.globl roundf$win
roundf$win:
	addi r10, r0, 4 | lui r8, 261632 | addi r9, r24, 0 | addi r20, r0, 0
	addi r18, r8, 0 | addi r8, r30, -8 | addi r14, r30, -32
	or r16, r8, r10
	jal r15, __extendsfdf2 | win 1
	lui r10, 262656 | lw r9, 0(r16) | lw r8, -8(r30)
	addi r10, r10, 0
	add r10, r18, r10
	and r16, r9, r10 | lui r10, 524288
	addi r10, r10, -1
	and r17, r9, r10 | addi r10, r0, 20
	srl r19, r17, r10 | or r10, r8, r17
	beq r10, r20, .LBB11_7
# %bb.1:
	addi r10, r0, 1074
	bltu r10, r19, .LBB11_7
# %bb.2:
	addi r10, r0, 1022
	bltu r10, r19, .LBB11_6
# %bb.3:
	sltu r8, r17, r18 | addi r10, r0, 1 | pcmp.r p1, r17, r18, eq
	xori r8, r8, 1
	psel r8, r10, r8, p1
	and r8, r8, r10 | addi r10, r0, 0
	bne r8, r10, .LBB11_5
# %bb.4:
	lui r8, 524288
	addi r8, r8, 0
	and r9, r9, r8 | addi r8, r0, 0
	jal r0, .LBB11_7
.LBB11_5:
	lui r9, 256 | add r8, r18, r16
	addi r9, r9, 0
	add r9, r8, r9 | addi r8, r0, 0
	jal r0, .LBB11_7
.LBB11_6:
	addi r9, r0, 1075 | addi r10, r0, -1 | addi r18, r0, 4 | addi r21, r8, 0
	sub r11, r9, r19 | addi r9, r30, -16
	addi r8, r9, 0 | or r20, r9, r18 | addi r9, r10, 0
	jal r15, __ashldi3 | win 1
	addi r8, r0, 1074 | addi r9, r0, 1 | addi r10, r0, 0 | lw r20, 0(r20)
	lw r22, -16(r30) | sub r11, r8, r19 | addi r8, r30, -24
	or r18, r8, r18
	jal r15, __ashldi3 | win 1
	lw r9, -24(r30) | lw r8, 0(r18)
	add r10, r9, r21 | add r8, r8, r17
	sltu r9, r10, r9
	add r8, r8, r9
	and r9, r8, r20 | and r8, r10, r22
	or r9, r9, r16
.LBB11_7:
	jal r15, __truncdfsf2 | win 1
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end11:
	.size	roundf, .Lfunc_end11-roundf
                                        # -- End function
	.globl	fmin                            # -- Begin function fmin
	.p2align	2
	.type	fmin,@function
fmin:                                   # @fmin
# %bb.0:
	win 1
	.globl fmin$win
fmin$win:
	addi r19, r26, 0 | addi r20, r25, 0 | addi r14, r30, 0 | addi r16, r28, 0
	addi r9, r19, 0 | addi r8, r20, 0 | addi r17, r27, 0 | addi r18, r24, 0
	addi r10, r20, 0 | addi r11, r19, 0
	jal r15, __unorddf2 | win 1
	addi r9, r0, 0
	bne r8, r9, .LBB12_7
# %bb.1:
	addi r9, r16, 0 | addi r8, r17, 0 | addi r10, r17, 0 | addi r11, r16, 0
	jal r15, __unorddf2 | win 1
	addi r9, r0, 0
	bne r8, r9, .LBB12_2
# %bb.3:
	addi r21, r0, 0 | addi r8, r20, 0 | addi r9, r19, 0
	addi r10, r21, 0 | addi r11, r21, 0
	jal r15, __nedf2 | win 1
	bne r8, r21, .LBB12_6
# %bb.4:
	addi r21, r0, 0 | addi r8, r17, 0 | addi r9, r16, 0
	addi r10, r21, 0 | addi r11, r21, 0
	jal r15, __nedf2 | win 1
	bne r8, r21, .LBB12_6
# %bb.5:
	pcmp.i p1, r19, 0, lt | pcmp.i p2, r19, 0, lt
	psel r17, r20, r17, p1 | psel r16, r19, r16, p2 | jal r0, .LBB12_7
.LBB12_2:
	addi r17, r20, 0 | addi r16, r19, 0
	jal r0, .LBB12_7
.LBB12_6:
	addi r8, r20, 0 | addi r9, r19, 0 | addi r10, r17, 0 | addi r11, r16, 0
	jal r15, __ltdf2 | win 1
	pcmp.i p1, r8, 0, lt | pcmp.i p2, r8, 0, lt
	psel r16, r19, r16, p1 | psel r17, r20, r17, p2
.LBB12_7:
	sw r17, 0(r18) | sw r16, 4(r18)
	jalr r0, r31, 0 | win -1
.Lfunc_end12:
	.size	fmin, .Lfunc_end12-fmin
                                        # -- End function
	.globl	fmax                            # -- Begin function fmax
	.p2align	2
	.type	fmax,@function
fmax:                                   # @fmax
# %bb.0:
	win 1
	.globl fmax$win
fmax$win:
	addi r19, r26, 0 | addi r20, r25, 0 | addi r14, r30, 0 | addi r16, r28, 0
	addi r9, r19, 0 | addi r8, r20, 0 | addi r17, r27, 0 | addi r18, r24, 0
	addi r10, r20, 0 | addi r11, r19, 0
	jal r15, __unorddf2 | win 1
	addi r9, r0, 0
	bne r8, r9, .LBB13_7
# %bb.1:
	addi r9, r16, 0 | addi r8, r17, 0 | addi r10, r17, 0 | addi r11, r16, 0
	jal r15, __unorddf2 | win 1
	addi r9, r0, 0
	bne r8, r9, .LBB13_2
# %bb.3:
	addi r21, r0, 0 | addi r8, r20, 0 | addi r9, r19, 0
	addi r10, r21, 0 | addi r11, r21, 0
	jal r15, __nedf2 | win 1
	bne r8, r21, .LBB13_6
# %bb.4:
	addi r21, r0, 0 | addi r8, r17, 0 | addi r9, r16, 0
	addi r10, r21, 0 | addi r11, r21, 0
	jal r15, __nedf2 | win 1
	bne r8, r21, .LBB13_6
# %bb.5:
	pcmp.i p1, r19, 0, lt | pcmp.i p2, r19, 0, lt
	psel r17, r17, r20, p1 | psel r16, r16, r19, p2 | jal r0, .LBB13_7
.LBB13_2:
	addi r17, r20, 0 | addi r16, r19, 0
	jal r0, .LBB13_7
.LBB13_6:
	addi r8, r20, 0 | addi r9, r19, 0 | addi r10, r17, 0 | addi r11, r16, 0
	jal r15, __gtdf2 | win 1
	pcmp.i p1, r8, 1, lt | pcmp.i p2, r8, 1, lt
	psel r16, r19, r16, !p1 | psel r17, r20, r17, !p2
.LBB13_7:
	sw r17, 0(r18) | sw r16, 4(r18)
	jalr r0, r31, 0 | win -1
.Lfunc_end13:
	.size	fmax, .Lfunc_end13-fmax
                                        # -- End function
	.globl	fminf                           # -- Begin function fminf
	.p2align	2
	.type	fminf,@function
fminf:                                  # @fminf
# %bb.0:
	win 1
	.globl fminf$win
fminf$win:
	addi r18, r24, 0 | addi r19, r25, 0 | addi r8, r30, -16 | addi r16, r0, 4
	addi r9, r18, 0 | or r17, r8, r16 | addi r14, r30, -16
	jal r15, __extendsfdf2 | win 1
	addi r9, r19, 0 | addi r8, r30, -8 | lw r21, 0(r17) | lw r22, -16(r30)
	or r16, r8, r16
	jal r15, __extendsfdf2 | win 1
	addi r9, r18, 0 | addi r8, r18, 0 | lw r16, 0(r16) | lw r17, -8(r30)
	jal r15, __unordsf2 | win 1
	addi r9, r0, 0
	bne r8, r9, .LBB14_7
# %bb.1:
	addi r9, r19, 0 | addi r8, r19, 0
	jal r15, __unordsf2 | win 1
	addi r9, r0, 0
	bne r8, r9, .LBB14_2
# %bb.3:
	addi r20, r0, 0 | addi r8, r18, 0
	addi r9, r20, 0
	jal r15, __nesf2 | win 1
	bne r8, r20, .LBB14_6
# %bb.4:
	addi r20, r0, 0 | addi r8, r19, 0
	addi r9, r20, 0
	jal r15, __nesf2 | win 1
	bne r8, r20, .LBB14_6
# %bb.5:
	pcmp.i p1, r18, 0, lt | pcmp.i p2, r18, 0, lt
	psel r17, r22, r17, p1 | psel r16, r21, r16, p2 | jal r0, .LBB14_7
.LBB14_2:
	addi r17, r22, 0 | addi r16, r21, 0
	jal r0, .LBB14_7
.LBB14_6:
	addi r8, r18, 0 | addi r9, r19, 0
	jal r15, __ltsf2 | win 1
	pcmp.i p1, r8, 0, lt | pcmp.i p2, r8, 0, lt
	psel r16, r21, r16, p1 | psel r17, r22, r17, p2
.LBB14_7:
	addi r8, r17, 0 | addi r9, r16, 0
	jal r15, __truncdfsf2 | win 1
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end14:
	.size	fminf, .Lfunc_end14-fminf
                                        # -- End function
	.globl	fmaxf                           # -- Begin function fmaxf
	.p2align	2
	.type	fmaxf,@function
fmaxf:                                  # @fmaxf
# %bb.0:
	win 1
	.globl fmaxf$win
fmaxf$win:
	addi r18, r24, 0 | addi r19, r25, 0 | addi r8, r30, -16 | addi r16, r0, 4
	addi r9, r18, 0 | or r17, r8, r16 | addi r14, r30, -16
	jal r15, __extendsfdf2 | win 1
	addi r9, r19, 0 | addi r8, r30, -8 | lw r21, 0(r17) | lw r22, -16(r30)
	or r16, r8, r16
	jal r15, __extendsfdf2 | win 1
	addi r9, r18, 0 | addi r8, r18, 0 | lw r16, 0(r16) | lw r17, -8(r30)
	jal r15, __unordsf2 | win 1
	addi r9, r0, 0
	bne r8, r9, .LBB15_7
# %bb.1:
	addi r9, r19, 0 | addi r8, r19, 0
	jal r15, __unordsf2 | win 1
	addi r9, r0, 0
	bne r8, r9, .LBB15_2
# %bb.3:
	addi r20, r0, 0 | addi r8, r18, 0
	addi r9, r20, 0
	jal r15, __nesf2 | win 1
	bne r8, r20, .LBB15_6
# %bb.4:
	addi r20, r0, 0 | addi r8, r19, 0
	addi r9, r20, 0
	jal r15, __nesf2 | win 1
	bne r8, r20, .LBB15_6
# %bb.5:
	pcmp.i p1, r18, 0, lt | pcmp.i p2, r18, 0, lt
	psel r17, r17, r22, p1 | psel r16, r16, r21, p2 | jal r0, .LBB15_7
.LBB15_2:
	addi r17, r22, 0 | addi r16, r21, 0
	jal r0, .LBB15_7
.LBB15_6:
	addi r8, r18, 0 | addi r9, r19, 0
	jal r15, __gtsf2 | win 1
	pcmp.i p1, r8, 1, lt | pcmp.i p2, r8, 1, lt
	psel r16, r21, r16, !p1 | psel r17, r22, r17, !p2
.LBB15_7:
	addi r8, r17, 0 | addi r9, r16, 0
	jal r15, __truncdfsf2 | win 1
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end15:
	.size	fmaxf, .Lfunc_end15-fmaxf
                                        # -- End function
	.globl	sqrt                            # -- Begin function sqrt
	.p2align	2
	.type	sqrt,@function
sqrt:                                   # @sqrt
# %bb.0:
	win 1
	.globl sqrt$win
sqrt$win:
	addi r8, r0, 20 | addi r9, r0, 2047 | addi r14, r30, -176 | sw r1, -4(r30)
	srl r8, r26, r8 | sw r2, -8(r30) | addi r16, r24, 0
	and r23, r8, r9
	bne r23, r9, .LBB16_5
# %bb.1:
	lui r8, 256 | addi r9, r0, 0
	addi r8, r8, -1
	and r8, r26, r8
	or r8, r25, r8
	beq r8, r9, .LBB16_3
# %bb.2:
	addi r9, r0, 4 | addi r8, r30, -176 | addi r10, r26, 0 | addi r11, r25, 0
	or r17, r8, r9 | addi r9, r25, 0 | addi r12, r26, 0
	jal r15, __adddf3 | win 1
	lw r26, 0(r17) | lw r25, -176(r30)
	jal r0, .LBB16_8
.LBB16_5:
	lui r8, 524288 | addi r9, r0, 0
	addi r8, r8, -1
	and r8, r26, r8
	or r8, r25, r8
	beq r8, r9, .LBB16_8
# %bb.6:
	addi r8, r0, -1
	blt r8, r26, .LBB16_7
	jal r0, .LBB16_4
.LBB16_7:
	addi r1, r0, 4 | addi r8, r30, -16 | lui r9, 278272 | addi r10, r26, 0
	or r18, r8, r1 | addi r19, r26, 0 | addi r20, r25, 0 | addi r17, r0, 0
	addi r11, r17, 0 | addi r12, r9, 0 | addi r9, r25, 0
	jal r15, __muldf3 | win 1
	lw r8, 0(r18) | lw r9, -16(r30) | pcmp.i p1, r23, 0, eq | pcmp.i p2, r23, 0, eq | addi r10, r0, 31
	psel r18, r9, r20, p1 | psel r19, r8, r19, p2 | addi r8, r0, 1
	srl r9, r18, r8 | sll r10, r19, r10
	or r9, r9, r10 | srl r10, r19, r8
	sub r11, r9, r17
	sltu r11, r0, r11
	add r10, r10, r11 | addi r11, r0, -1
	add r9, r9, r11
	add r20, r9, r8 | lui r9, 256
	sub r8, r20, r17 | addi r9, r9, -1 | addi r11, r20, 0
	sltiu r8, r8, 1
	add r8, r10, r8 | addi r10, r19, 0
	add r8, r8, r9 | lui r9, 130688
	addi r9, r9, 0
	add r21, r8, r9 | addi r8, r30, -24 | addi r9, r18, 0
	or r22, r8, r1 | addi r12, r21, 0
	jal r15, __divdf3 | win 1
	lw r9, -24(r30) | addi r8, r30, -32 | addi r11, r20, 0 | lw r10, 0(r22)
	or r22, r8, r1 | addi r12, r21, 0
	jal r15, __adddf3 | win 1
	lw r9, -32(r30) | addi r8, r30, -40 | lui r11, 261632 | lw r10, 0(r22)
	or r21, r8, r1 | addi r20, r11, 0 | addi r11, r17, 0
	addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lw r22, -40(r30) | addi r8, r30, -48 | addi r9, r18, 0 | lw r21, 0(r21)
	or r2, r8, r1 | addi r10, r19, 0 | addi r11, r22, 0 | addi r12, r21, 0
	jal r15, __divdf3 | win 1
	addi r8, r30, -56 | addi r9, r22, 0 | lw r12, 0(r2) | lw r11, -48(r30)
	or r2, r8, r1 | addi r10, r21, 0
	jal r15, __adddf3 | win 1
	lw r9, -56(r30) | addi r8, r30, -64 | lw r10, 0(r2) | addi r11, r17, 0
	or r21, r8, r1 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lw r22, -64(r30) | addi r8, r30, -72 | addi r9, r18, 0 | lw r21, 0(r21)
	or r2, r8, r1 | addi r10, r19, 0 | addi r11, r22, 0 | addi r12, r21, 0
	jal r15, __divdf3 | win 1
	addi r8, r30, -80 | addi r9, r22, 0 | lw r12, 0(r2) | lw r11, -72(r30)
	or r2, r8, r1 | addi r10, r21, 0
	jal r15, __adddf3 | win 1
	lw r9, -80(r30) | addi r8, r30, -88 | lw r10, 0(r2) | addi r11, r17, 0
	or r21, r8, r1 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lw r22, -88(r30) | addi r8, r30, -96 | addi r9, r18, 0 | lw r21, 0(r21)
	or r2, r8, r1 | addi r10, r19, 0 | addi r11, r22, 0 | addi r12, r21, 0
	jal r15, __divdf3 | win 1
	addi r8, r30, -104 | addi r9, r22, 0 | lw r12, 0(r2) | lw r11, -96(r30)
	or r2, r8, r1 | addi r10, r21, 0
	jal r15, __adddf3 | win 1
	lw r9, -104(r30) | addi r8, r30, -112 | lw r10, 0(r2) | addi r11, r17, 0
	or r21, r8, r1 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lw r22, -112(r30) | addi r8, r30, -120 | addi r9, r18, 0 | lw r21, 0(r21)
	or r2, r8, r1 | addi r10, r19, 0 | addi r11, r22, 0 | addi r12, r21, 0
	jal r15, __divdf3 | win 1
	addi r8, r30, -128 | addi r9, r22, 0 | lw r12, 0(r2) | lw r11, -120(r30)
	or r2, r8, r1 | addi r10, r21, 0
	jal r15, __adddf3 | win 1
	lw r9, -128(r30) | addi r8, r30, -136 | lw r10, 0(r2) | addi r11, r17, 0
	or r21, r8, r1 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lw r22, -136(r30) | addi r8, r30, -144 | addi r9, r18, 0 | lw r21, 0(r21)
	or r2, r8, r1 | addi r10, r19, 0 | addi r11, r22, 0 | addi r12, r21, 0
	jal r15, __divdf3 | win 1
	addi r8, r30, -152 | addi r9, r22, 0 | lw r12, 0(r2) | lw r11, -144(r30)
	or r18, r8, r1 | addi r10, r21, 0
	jal r15, __adddf3 | win 1
	lw r9, -152(r30) | addi r8, r30, -160 | lw r10, 0(r18) | addi r11, r17, 0
	or r18, r8, r1 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lw r19, -160(r30) | addi r8, r30, -168 | lui r9, 253696 | lw r18, 0(r18)
	or r20, r8, r1 | addi r12, r9, 0 | addi r9, r19, 0 | addi r10, r18, 0
	addi r11, r17, 0
	jal r15, __muldf3 | win 1
	lw r8, 0(r20) | lw r9, -168(r30) | pcmp.i p3, r23, 0, eq | pcmp.i p4, r23, 0, eq
	psel r26, r8, r18, p3 | psel r25, r9, r19, p4
.LBB16_8:
	sw r25, 0(r16) | sw r26, 4(r16)
	lw r2, -8(r30) | lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.LBB16_3:
	addi r8, r0, -1
	blt r8, r26, .LBB16_8
.LBB16_4:
	auipc_hi r8, errno | addi r9, r0, 33 | addi r25, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 524160
	addi r26, r8, 0
	jal r0, .LBB16_8
.Lfunc_end16:
	.size	sqrt, .Lfunc_end16-sqrt
                                        # -- End function
	.globl	sqrtf                           # -- Begin function sqrtf
	.p2align	2
	.type	sqrtf,@function
sqrtf:                                  # @sqrtf
# %bb.0:
	win 1
	.globl sqrtf$win
sqrtf$win:
	addi r10, r0, 4 | addi r8, r30, -16 | sw r1, -4(r30) | addi r9, r24, 0
	or r16, r8, r10 | addi r14, r30, -192
	jal r15, __extendsfdf2 | win 1
	lw r18, 0(r16) | addi r8, r0, 20 | addi r9, r0, 2047 | lw r17, -16(r30)
	srl r8, r18, r8
	and r22, r8, r9
	bne r22, r9, .LBB17_5
# %bb.1:
	lui r8, 256 | addi r9, r0, 0
	addi r8, r8, -1
	and r8, r18, r8
	or r8, r17, r8
	beq r8, r9, .LBB17_3
# %bb.2:
	addi r9, r0, 4 | addi r8, r30, -184 | addi r10, r18, 0 | addi r11, r17, 0
	or r16, r8, r9 | addi r9, r17, 0 | addi r12, r18, 0
	jal r15, __adddf3 | win 1
	lw r18, 0(r16) | lw r17, -184(r30)
	jal r0, .LBB17_8
.LBB17_5:
	lui r8, 524288 | addi r9, r0, 0
	addi r8, r8, -1
	and r8, r18, r8
	or r8, r17, r8
	beq r8, r9, .LBB17_8
# %bb.6:
	addi r8, r0, -1
	blt r8, r18, .LBB17_7
	jal r0, .LBB17_4
.LBB17_7:
	addi r23, r0, 4 | addi r8, r30, -24 | lui r9, 278272 | addi r10, r18, 0
	or r19, r8, r23 | addi r16, r0, 0 | addi r12, r9, 0 | addi r9, r17, 0
	addi r11, r16, 0
	jal r15, __muldf3 | win 1
	lw r8, 0(r19) | lw r9, -24(r30) | pcmp.i p1, r22, 0, eq | pcmp.i p2, r22, 0, eq | addi r10, r0, 31
	psel r17, r9, r17, p1 | psel r18, r8, r18, p2 | addi r8, r0, 1
	srl r9, r17, r8 | sll r10, r18, r10
	or r9, r9, r10 | srl r10, r18, r8
	sub r11, r9, r16
	sltu r11, r0, r11
	add r10, r10, r11 | addi r11, r0, -1
	add r9, r9, r11
	add r19, r9, r8 | lui r9, 256
	sub r8, r19, r16 | addi r9, r9, -1 | addi r11, r19, 0
	sltiu r8, r8, 1
	add r8, r10, r8 | addi r10, r18, 0
	add r8, r8, r9 | lui r9, 130688
	addi r9, r9, 0
	add r20, r8, r9 | addi r8, r30, -32 | addi r9, r17, 0
	or r21, r8, r23 | addi r12, r20, 0
	jal r15, __divdf3 | win 1
	lw r9, -32(r30) | addi r8, r30, -40 | addi r11, r19, 0 | lw r10, 0(r21)
	or r21, r8, r23 | addi r12, r20, 0
	jal r15, __adddf3 | win 1
	lw r9, -40(r30) | addi r8, r30, -48 | lui r11, 261632 | lw r10, 0(r21)
	or r20, r8, r23 | addi r19, r11, 0 | addi r11, r16, 0
	addi r12, r19, 0
	jal r15, __muldf3 | win 1
	lw r21, -48(r30) | addi r8, r30, -56 | addi r9, r17, 0 | lw r20, 0(r20)
	or r1, r8, r23 | addi r10, r18, 0 | addi r11, r21, 0 | addi r12, r20, 0
	jal r15, __divdf3 | win 1
	addi r8, r30, -64 | addi r9, r21, 0 | lw r12, 0(r1) | lw r11, -56(r30)
	or r1, r8, r23 | addi r10, r20, 0
	jal r15, __adddf3 | win 1
	lw r9, -64(r30) | addi r8, r30, -72 | lw r10, 0(r1) | addi r11, r16, 0
	or r20, r8, r23 | addi r12, r19, 0
	jal r15, __muldf3 | win 1
	lw r21, -72(r30) | addi r8, r30, -80 | addi r9, r17, 0 | lw r20, 0(r20)
	or r1, r8, r23 | addi r10, r18, 0 | addi r11, r21, 0 | addi r12, r20, 0
	jal r15, __divdf3 | win 1
	addi r8, r30, -88 | addi r9, r21, 0 | lw r12, 0(r1) | lw r11, -80(r30)
	or r1, r8, r23 | addi r10, r20, 0
	jal r15, __adddf3 | win 1
	lw r9, -88(r30) | addi r8, r30, -96 | lw r10, 0(r1) | addi r11, r16, 0
	or r20, r8, r23 | addi r12, r19, 0
	jal r15, __muldf3 | win 1
	lw r21, -96(r30) | addi r8, r30, -104 | addi r9, r17, 0 | lw r20, 0(r20)
	or r1, r8, r23 | addi r10, r18, 0 | addi r11, r21, 0 | addi r12, r20, 0
	jal r15, __divdf3 | win 1
	addi r8, r30, -112 | addi r9, r21, 0 | lw r12, 0(r1) | lw r11, -104(r30)
	or r1, r8, r23 | addi r10, r20, 0
	jal r15, __adddf3 | win 1
	lw r9, -112(r30) | addi r8, r30, -120 | lw r10, 0(r1) | addi r11, r16, 0
	or r20, r8, r23 | addi r12, r19, 0
	jal r15, __muldf3 | win 1
	lw r21, -120(r30) | addi r8, r30, -128 | addi r9, r17, 0 | lw r20, 0(r20)
	or r1, r8, r23 | addi r10, r18, 0 | addi r11, r21, 0 | addi r12, r20, 0
	jal r15, __divdf3 | win 1
	addi r8, r30, -136 | addi r9, r21, 0 | lw r12, 0(r1) | lw r11, -128(r30)
	or r1, r8, r23 | addi r10, r20, 0
	jal r15, __adddf3 | win 1
	lw r9, -136(r30) | addi r8, r30, -144 | lw r10, 0(r1) | addi r11, r16, 0
	or r20, r8, r23 | addi r12, r19, 0
	jal r15, __muldf3 | win 1
	lw r21, -144(r30) | addi r8, r30, -152 | addi r9, r17, 0 | lw r20, 0(r20)
	or r1, r8, r23 | addi r10, r18, 0 | addi r11, r21, 0 | addi r12, r20, 0
	jal r15, __divdf3 | win 1
	addi r8, r30, -160 | addi r9, r21, 0 | lw r12, 0(r1) | lw r11, -152(r30)
	or r17, r8, r23 | addi r10, r20, 0
	jal r15, __adddf3 | win 1
	lw r9, -160(r30) | addi r8, r30, -168 | lw r10, 0(r17) | addi r11, r16, 0
	or r17, r8, r23 | addi r12, r19, 0
	jal r15, __muldf3 | win 1
	lw r19, -168(r30) | addi r8, r30, -176 | lui r9, 253696 | lw r17, 0(r17)
	or r18, r8, r23 | addi r12, r9, 0 | addi r9, r19, 0 | addi r10, r17, 0
	addi r11, r16, 0
	jal r15, __muldf3 | win 1
	lw r8, 0(r18) | lw r9, -176(r30) | pcmp.i p3, r22, 0, eq | pcmp.i p4, r22, 0, eq
	psel r18, r8, r17, p3 | psel r17, r9, r19, p4
.LBB17_8:
	addi r8, r17, 0 | addi r9, r18, 0
	jal r15, __truncdfsf2 | win 1
	addi r24, r8, 0 | lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.LBB17_3:
	addi r8, r0, -1
	blt r8, r18, .LBB17_8
.LBB17_4:
	auipc_hi r8, errno | addi r9, r0, 33 | addi r17, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 524160
	addi r18, r8, 0
	jal r0, .LBB17_8
.Lfunc_end17:
	.size	sqrtf, .Lfunc_end17-sqrtf
                                        # -- End function
	.globl	exp                             # -- Begin function exp
	.p2align	2
	.type	exp,@function
exp:                                    # @exp
# %bb.0:
	win 1
	.globl exp$win
exp$win:
	addi r21, r26, 0 | addi r20, r25, 0 | addi r14, r30, -288 | sw r1, -4(r30)
	addi r9, r21, 0 | addi r8, r20, 0 | sw r2, -8(r30) | addi r16, r24, 0
	addi r10, r20, 0 | addi r11, r21, 0
	jal r15, __unorddf2 | win 1
	addi r9, r0, 0
	bne r8, r9, .LBB18_11
# %bb.1:
	lui r8, 1044388 | addi r9, r21, 0
	addi r10, r8, -1553 | lui r8, 264291
	addi r11, r8, -446 | addi r8, r20, 0
	jal r15, __gtdf2 | win 1
	addi r9, r0, 1
	blt r8, r9, .LBB18_3
# %bb.2:
	auipc_hi r8, errno | addi r9, r0, 34 | addi r20, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 524032
	addi r21, r8, 0
	jal r0, .LBB18_11
.LBB18_3:
	lui r8, 873171 | addi r9, r21, 0
	addi r10, r8, 81 | lui r8, 788597
	addi r11, r8, -1776 | addi r8, r20, 0
	jal r15, __ltdf2 | win 1
	addi r9, r0, -1
	blt r9, r8, .LBB18_5
# %bb.4:
	auipc_hi r8, errno | addi r9, r0, 34 | addi r20, r0, 0
	addi_lo r8, r8, errno | addi r21, r20, 0
	sw r9, 0(r8)
	jal r0, .LBB18_11
.LBB18_5:
	lui r9, 414392 | addi r8, r30, -16 | addi r1, r0, 4 | addi r18, r0, 0
	or r17, r8, r1 | addi r11, r9, 766 | lui r9, 262001 | addi r10, r21, 0
	addi r12, r9, 1351 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lw r17, 0(r17) | lw r22, -16(r30) | addi r11, r18, 0 | addi r10, r18, 0
	addi r9, r17, 0 | addi r8, r22, 0
	jal r15, __gedf2 | win 1
	lui r9, 261632 | addi r11, r18, 0 | pcmp.i p1, r8, 0, lt | addi r8, r30, -24 | addi r10, r17, 0
	or r23, r8, r1 | addi r19, r9, 0 | lui r9, 785920
	addi r9, r9, 0
	psel r12, r9, r19, p1 | addi r9, r22, 0
	jal r15, __adddf3 | win 1
	lw r8, -24(r30) | lw r9, 0(r23)
	jal r15, __fixdfsi | win 1
	addi r17, r8, 0 | addi r8, r30, -32
	addi r9, r17, 0 | or r22, r8, r1
	jal r15, __floatsidf | win 1
	lui r9, 1043968 | lw r23, -32(r30) | addi r8, r30, -48 | lw r22, 0(r22)
	addi r11, r9, 0 | lui r9, 786019 | or r2, r8, r1 | addi r10, r22, 0
	addi r12, r9, -446 | addi r9, r23, 0
	jal r15, __muldf3 | win 1
	addi r9, r20, 0 | lw r11, -48(r30) | addi r8, r30, -56 | lw r12, 0(r2)
	or r2, r8, r1 | addi r10, r21, 0
	jal r15, __adddf3 | win 1
	lui r9, 219028 | lw r21, -56(r30) | addi r8, r30, -40 | lw r20, 0(r2)
	addi r11, r9, -906 | lui r9, 777892 | or r2, r8, r1 | addi r10, r22, 0
	addi r12, r9, -1553 | addi r9, r23, 0
	jal r15, __muldf3 | win 1
	addi r9, r21, 0 | lw r11, -40(r30) | addi r8, r30, -64 | lw r12, 0(r2)
	or r22, r8, r1 | addi r10, r20, 0
	jal r15, __adddf3 | win 1
	lui r9, 982926 | lw r21, -64(r30) | addi r8, r30, -72 | lw r20, 0(r22)
	addi r11, r9, -1896 | or r22, r8, r1 | lui r9, 254495 | addi r10, r20, 0
	addi r12, r9, -296 | addi r9, r21, 0
	jal r15, __muldf3 | win 1
	lui r11, 425812 | addi r8, r30, -80 | lui r12, 255406 | lw r9, -72(r30)
	addi r11, r11, 1252 | addi r12, r12, 1605 | lw r10, 0(r22) | or r22, r8, r1
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -88 | addi r12, r20, 0 | lw r9, -80(r30)
	lw r10, 0(r22) | or r22, r8, r1
	jal r15, __muldf3 | win 1
	lui r11, 751498 | addi r8, r30, -96 | lui r12, 256296 | lw r9, -88(r30)
	addi r11, r11, -164 | addi r12, r12, -433 | lw r10, 0(r22) | or r22, r8, r1
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -104 | addi r12, r20, 0 | lw r9, -96(r30)
	lw r10, 0(r22) | or r22, r8, r1
	jal r15, __muldf3 | win 1
	lui r11, 677228 | addi r8, r30, -112 | lui r12, 257138 | lw r9, -104(r30)
	addi r11, r11, 1844 | addi r12, r12, -541 | lw r10, 0(r22) | or r22, r8, r1
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -120 | addi r12, r20, 0 | lw r9, -112(r30)
	lw r10, 0(r22) | or r22, r8, r1
	jal r15, __muldf3 | win 1
	lui r11, 106522 | addi r8, r30, -128 | lw r9, -120(r30) | lw r10, 0(r22)
	addi r22, r11, 26 | lui r11, 257952 | or r23, r8, r1
	addi r12, r11, 416 | addi r11, r22, 0
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -136 | addi r12, r20, 0 | lw r9, -128(r30)
	lw r10, 0(r23) | or r23, r8, r1
	jal r15, __muldf3 | win 1
	lui r11, 258720 | addi r8, r30, -144 | lw r9, -136(r30) | lw r10, 0(r23)
	addi r12, r11, 416 | addi r11, r22, 0 | or r23, r8, r1
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -152 | addi r12, r20, 0 | lw r9, -144(r30)
	or r22, r8, r1 | lw r10, 0(r23)
	jal r15, __muldf3 | win 1
	lui r11, 93207 | addi r8, r30, -160 | lui r12, 259436 | lw r9, -152(r30)
	addi r11, r11, -1001 | addi r12, r12, 364 | lw r10, 0(r22) | or r22, r8, r1
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -168 | addi r12, r20, 0 | lw r9, -160(r30)
	lw r10, 0(r22) | or r22, r8, r1
	jal r15, __muldf3 | win 1
	lui r11, 69905 | addi r8, r30, -176 | lui r12, 260113 | lw r9, -168(r30)
	addi r11, r11, 273 | lw r10, 0(r22) | or r22, r8, r1 | addi r12, r12, 273
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -184 | lw r9, -176(r30) | lw r10, 0(r22)
	or r22, r8, r1 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 349525 | addi r8, r30, -192 | lw r9, -184(r30) | lw r10, 0(r22)
	addi r22, r11, 1365 | lui r11, 260693 | or r23, r8, r1
	addi r12, r11, 1365 | addi r11, r22, 0
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -200 | lw r9, -192(r30) | lw r10, 0(r23)
	or r23, r8, r1 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 261205 | addi r8, r30, -208 | lw r9, -200(r30) | lw r10, 0(r23)
	or r23, r8, r1 | addi r12, r11, 1365 | addi r11, r22, 0
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -216 | lw r9, -208(r30) | lw r10, 0(r23)
	or r22, r8, r1 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	addi r11, r18, 0 | addi r8, r30, -224 | lw r9, -216(r30) | lw r10, 0(r22)
	or r22, r8, r1 | addi r12, r19, 0
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -232 | lw r9, -224(r30) | lw r10, 0(r22)
	or r19, r8, r1 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 261888 | addi r8, r30, -240 | lw r9, -232(r30) | lw r10, 0(r19)
	addi r19, r11, 0 | addi r11, r18, 0 | or r22, r8, r1
	addi r12, r19, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -248 | addi r11, r21, 0 | lw r9, -240(r30) | lw r10, 0(r22)
	or r22, r8, r1 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	addi r8, r30, -256 | addi r11, r18, 0 | lw r9, -248(r30) | lw r10, 0(r22)
	or r20, r8, r1 | addi r12, r19, 0
	jal r15, __adddf3 | win 1
	addi r8, r0, 1022 | addi r11, r0, 2045 | lw r9, -256(r30) | lw r10, 0(r20)
	add r8, r17, r8
	bltu r11, r8, .LBB18_7
# %bb.6:
	addi r8, r0, 20 | lui r11, 261888
	sll r8, r17, r8 | addi r11, r11, 0
	add r12, r8, r11 | addi r11, r0, 4 | addi r8, r30, -288
	or r17, r8, r11 | addi r11, r0, 0
	jal r15, __muldf3 | win 1
	lw r21, 0(r17) | lw r20, -288(r30)
	jal r0, .LBB18_11
.LBB18_7:
	addi r8, r0, 1024
	blt r17, r8, .LBB18_9
# %bb.8:
	addi r11, r0, 4 | addi r8, r30, -280
	or r17, r8, r11 | lui r11, 524032
	addi r12, r11, 0 | addi r11, r0, 0
	jal r15, __muldf3 | win 1
	lw r21, 0(r17) | lw r20, -280(r30)
	jal r0, .LBB18_11
.LBB18_9:
	addi r20, r0, 0 | addi r8, r0, -1074
	addi r21, r20, 0
	bltu r17, r8, .LBB18_11
# %bb.10:
	addi r8, r30, -264 | lui r11, 256 | addi r18, r0, 0 | addi r19, r0, 4
	or r20, r8, r19 | addi r12, r11, 0 | addi r11, r18, 0
	jal r15, __muldf3 | win 1
	addi r8, r0, 20 | lui r11, 523520 | lw r10, 0(r20) | lw r9, -264(r30)
	sll r8, r17, r8 | addi r11, r11, 0
	add r12, r8, r11 | addi r8, r30, -272 | addi r11, r18, 0
	or r17, r8, r19
	jal r15, __muldf3 | win 1
	lw r21, 0(r17) | lw r20, -272(r30)
.LBB18_11:
	sw r20, 0(r16) | sw r21, 4(r16)
	lw r2, -8(r30) | lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.Lfunc_end18:
	.size	exp, .Lfunc_end18-exp
                                        # -- End function
	.globl	expf                            # -- Begin function expf
	.p2align	2
	.type	expf,@function
expf:                                   # @expf
# %bb.0:
	win 1
	.globl expf$win
expf$win:
	addi r16, r24, 0 | addi r9, r0, 4 | addi r8, r30, -16 | sw r1, -4(r30)
	or r17, r8, r9 | addi r9, r16, 0 | addi r14, r30, -304
	jal r15, __extendsfdf2 | win 1
	addi r9, r16, 0 | addi r8, r16, 0 | lw r20, 0(r17) | lw r19, -16(r30)
	jal r15, __unordsf2 | win 1
	addi r9, r0, 0
	bne r8, r9, .LBB19_11
# %bb.1:
	lui r8, 1044388 | addi r9, r20, 0
	addi r10, r8, -1553 | lui r8, 264291
	addi r11, r8, -446 | addi r8, r19, 0
	jal r15, __gtdf2 | win 1
	addi r9, r0, 1
	blt r8, r9, .LBB19_3
# %bb.2:
	auipc_hi r8, errno | addi r9, r0, 34 | addi r19, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 524032
	addi r20, r8, 0
	jal r0, .LBB19_11
.LBB19_3:
	lui r8, 873171 | addi r9, r20, 0
	addi r10, r8, 81 | lui r8, 788597
	addi r11, r8, -1776 | addi r8, r19, 0
	jal r15, __ltdf2 | win 1
	addi r9, r0, -1
	blt r9, r8, .LBB19_5
# %bb.4:
	auipc_hi r8, errno | addi r9, r0, 34 | addi r19, r0, 0
	addi_lo r8, r8, errno | addi r20, r19, 0
	sw r9, 0(r8)
	jal r0, .LBB19_11
.LBB19_5:
	lui r9, 414392 | addi r8, r30, -24 | addi r23, r0, 4 | addi r17, r0, 0
	or r16, r8, r23 | addi r11, r9, 766 | lui r9, 262001 | addi r10, r20, 0
	addi r12, r9, 1351 | addi r9, r19, 0
	jal r15, __muldf3 | win 1
	lw r16, 0(r16) | lw r21, -24(r30) | addi r11, r17, 0 | addi r10, r17, 0
	addi r9, r16, 0 | addi r8, r21, 0
	jal r15, __gedf2 | win 1
	lui r9, 261632 | addi r11, r17, 0 | pcmp.i p1, r8, 0, lt | addi r8, r30, -32 | addi r10, r16, 0
	or r22, r8, r23 | addi r18, r9, 0 | lui r9, 785920
	addi r9, r9, 0
	psel r12, r9, r18, p1 | addi r9, r21, 0
	jal r15, __adddf3 | win 1
	lw r8, -32(r30) | lw r9, 0(r22)
	jal r15, __fixdfsi | win 1
	addi r16, r8, 0 | addi r8, r30, -40
	addi r9, r16, 0 | or r21, r8, r23
	jal r15, __floatsidf | win 1
	lui r9, 1043968 | lw r22, -40(r30) | addi r8, r30, -56 | lw r21, 0(r21)
	addi r11, r9, 0 | lui r9, 786019 | or r1, r8, r23 | addi r10, r21, 0
	addi r12, r9, -446 | addi r9, r22, 0
	jal r15, __muldf3 | win 1
	addi r9, r19, 0 | lw r11, -56(r30) | addi r8, r30, -64 | lw r12, 0(r1)
	or r1, r8, r23 | addi r10, r20, 0
	jal r15, __adddf3 | win 1
	lui r9, 219028 | lw r20, -64(r30) | addi r8, r30, -48 | lw r19, 0(r1)
	addi r11, r9, -906 | lui r9, 777892 | or r1, r8, r23 | addi r10, r21, 0
	addi r12, r9, -1553 | addi r9, r22, 0
	jal r15, __muldf3 | win 1
	addi r9, r20, 0 | lw r11, -48(r30) | addi r8, r30, -72 | lw r12, 0(r1)
	or r21, r8, r23 | addi r10, r19, 0
	jal r15, __adddf3 | win 1
	lui r9, 982926 | lw r20, -72(r30) | addi r8, r30, -80 | lw r19, 0(r21)
	addi r11, r9, -1896 | or r21, r8, r23 | lui r9, 254495 | addi r10, r19, 0
	addi r12, r9, -296 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 425812 | addi r8, r30, -88 | lui r12, 255406 | lw r9, -80(r30)
	addi r11, r11, 1252 | addi r12, r12, 1605 | lw r10, 0(r21) | or r21, r8, r23
	jal r15, __adddf3 | win 1
	addi r11, r20, 0 | addi r8, r30, -96 | addi r12, r19, 0 | lw r9, -88(r30)
	lw r10, 0(r21) | or r21, r8, r23
	jal r15, __muldf3 | win 1
	lui r11, 751498 | addi r8, r30, -104 | lui r12, 256296 | lw r9, -96(r30)
	addi r11, r11, -164 | addi r12, r12, -433 | lw r10, 0(r21) | or r21, r8, r23
	jal r15, __adddf3 | win 1
	addi r11, r20, 0 | addi r8, r30, -112 | addi r12, r19, 0 | lw r9, -104(r30)
	lw r10, 0(r21) | or r21, r8, r23
	jal r15, __muldf3 | win 1
	lui r11, 677228 | addi r8, r30, -120 | lui r12, 257138 | lw r9, -112(r30)
	addi r11, r11, 1844 | addi r12, r12, -541 | lw r10, 0(r21) | or r21, r8, r23
	jal r15, __adddf3 | win 1
	addi r11, r20, 0 | addi r8, r30, -128 | addi r12, r19, 0 | lw r9, -120(r30)
	lw r10, 0(r21) | or r21, r8, r23
	jal r15, __muldf3 | win 1
	lui r11, 106522 | addi r8, r30, -136 | lw r9, -128(r30) | lw r10, 0(r21)
	addi r21, r11, 26 | lui r11, 257952 | or r22, r8, r23
	addi r12, r11, 416 | addi r11, r21, 0
	jal r15, __adddf3 | win 1
	addi r11, r20, 0 | addi r8, r30, -144 | addi r12, r19, 0 | lw r9, -136(r30)
	lw r10, 0(r22) | or r22, r8, r23
	jal r15, __muldf3 | win 1
	lui r11, 258720 | addi r8, r30, -152 | lw r9, -144(r30) | lw r10, 0(r22)
	addi r12, r11, 416 | addi r11, r21, 0 | or r22, r8, r23
	jal r15, __adddf3 | win 1
	addi r11, r20, 0 | addi r8, r30, -160 | addi r12, r19, 0 | lw r9, -152(r30)
	or r21, r8, r23 | lw r10, 0(r22)
	jal r15, __muldf3 | win 1
	lui r11, 93207 | addi r8, r30, -168 | lui r12, 259436 | lw r9, -160(r30)
	addi r11, r11, -1001 | addi r12, r12, 364 | lw r10, 0(r21) | or r21, r8, r23
	jal r15, __adddf3 | win 1
	addi r11, r20, 0 | addi r8, r30, -176 | addi r12, r19, 0 | lw r9, -168(r30)
	lw r10, 0(r21) | or r21, r8, r23
	jal r15, __muldf3 | win 1
	lui r11, 69905 | addi r8, r30, -184 | lui r12, 260113 | lw r9, -176(r30)
	addi r11, r11, 273 | lw r10, 0(r21) | or r21, r8, r23 | addi r12, r12, 273
	jal r15, __adddf3 | win 1
	addi r11, r20, 0 | addi r8, r30, -192 | lw r9, -184(r30) | lw r10, 0(r21)
	or r21, r8, r23 | addi r12, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 349525 | addi r8, r30, -200 | lw r9, -192(r30) | lw r10, 0(r21)
	addi r21, r11, 1365 | lui r11, 260693 | or r22, r8, r23
	addi r12, r11, 1365 | addi r11, r21, 0
	jal r15, __adddf3 | win 1
	addi r11, r20, 0 | addi r8, r30, -208 | lw r9, -200(r30) | lw r10, 0(r22)
	or r22, r8, r23 | addi r12, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 261205 | addi r8, r30, -216 | lw r9, -208(r30) | lw r10, 0(r22)
	or r22, r8, r23 | addi r12, r11, 1365 | addi r11, r21, 0
	jal r15, __adddf3 | win 1
	addi r11, r20, 0 | addi r8, r30, -224 | lw r9, -216(r30) | lw r10, 0(r22)
	or r21, r8, r23 | addi r12, r19, 0
	jal r15, __muldf3 | win 1
	addi r11, r17, 0 | addi r8, r30, -232 | lw r9, -224(r30) | lw r10, 0(r21)
	or r21, r8, r23 | addi r12, r18, 0
	jal r15, __adddf3 | win 1
	addi r11, r20, 0 | addi r8, r30, -240 | lw r9, -232(r30) | lw r10, 0(r21)
	or r18, r8, r23 | addi r12, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 261888 | addi r8, r30, -248 | lw r9, -240(r30) | lw r10, 0(r18)
	addi r18, r11, 0 | addi r11, r17, 0 | or r21, r8, r23
	addi r12, r18, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -256 | addi r11, r20, 0 | lw r9, -248(r30) | lw r10, 0(r21)
	or r21, r8, r23 | addi r12, r19, 0
	jal r15, __muldf3 | win 1
	addi r8, r30, -264 | addi r11, r17, 0 | lw r9, -256(r30) | lw r10, 0(r21)
	or r19, r8, r23 | addi r12, r18, 0
	jal r15, __adddf3 | win 1
	addi r8, r0, 1022 | addi r11, r0, 2045 | lw r9, -264(r30) | lw r10, 0(r19)
	add r8, r16, r8
	bltu r11, r8, .LBB19_7
# %bb.6:
	addi r8, r0, 20 | lui r11, 261888
	sll r8, r16, r8 | addi r11, r11, 0
	add r12, r8, r11 | addi r11, r0, 4 | addi r8, r30, -296
	or r16, r8, r11 | addi r11, r0, 0
	jal r15, __muldf3 | win 1
	lw r20, 0(r16) | lw r19, -296(r30)
	jal r0, .LBB19_11
.LBB19_7:
	addi r8, r0, 1024
	blt r16, r8, .LBB19_9
# %bb.8:
	addi r11, r0, 4 | addi r8, r30, -288
	or r16, r8, r11 | lui r11, 524032
	addi r12, r11, 0 | addi r11, r0, 0
	jal r15, __muldf3 | win 1
	lw r20, 0(r16) | lw r19, -288(r30)
	jal r0, .LBB19_11
.LBB19_9:
	addi r19, r0, 0 | addi r8, r0, -1074
	addi r20, r19, 0
	bltu r16, r8, .LBB19_11
# %bb.10:
	addi r8, r30, -272 | lui r11, 256 | addi r17, r0, 0 | addi r18, r0, 4
	or r19, r8, r18 | addi r12, r11, 0 | addi r11, r17, 0
	jal r15, __muldf3 | win 1
	addi r8, r0, 20 | lui r11, 523520 | lw r10, 0(r19) | lw r9, -272(r30)
	sll r8, r16, r8 | addi r11, r11, 0
	add r12, r8, r11 | addi r8, r30, -280 | addi r11, r17, 0
	or r16, r8, r18
	jal r15, __muldf3 | win 1
	lw r20, 0(r16) | lw r19, -280(r30)
.LBB19_11:
	addi r8, r19, 0 | addi r9, r20, 0
	jal r15, __truncdfsf2 | win 1
	addi r24, r8, 0 | lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.Lfunc_end19:
	.size	expf, .Lfunc_end19-expf
                                        # -- End function
	.globl	log                             # -- Begin function log
	.p2align	2
	.type	log,@function
log:                                    # @log
# %bb.0:
	win 1
	.globl log$win
log$win:
	addi r8, r0, 20 | addi r9, r0, 2047 | addi r14, r30, -304 | sw r1, -4(r30)
	srl r8, r26, r8 | sw r2, -8(r30) | sw r3, -12(r30) | addi r16, r24, 0
	and r1, r8, r9
	bne r1, r9, .LBB20_5
# %bb.1:
	lui r8, 256 | addi r9, r0, 0
	addi r8, r8, -1
	and r8, r26, r8
	or r8, r25, r8
	beq r8, r9, .LBB20_3
# %bb.2:
	addi r9, r0, 4 | addi r8, r30, -304 | addi r10, r26, 0 | addi r11, r25, 0
	or r17, r8, r9 | addi r9, r25, 0 | addi r12, r26, 0
	jal r15, __adddf3 | win 1
	lw r26, 0(r17) | lw r25, -304(r30)
	jal r0, .LBB20_9
.LBB20_5:
	addi r8, r0, -1
	blt r8, r26, .LBB20_6
	jal r0, .LBB20_4
.LBB20_6:
	or r8, r25, r26 | addi r9, r0, 0
	bne r8, r9, .LBB20_8
	jal r0, .LBB20_7
.LBB20_8:
	lui r9, 275712 | addi r17, r0, 0 | addi r22, r0, 4 | addi r8, r30, -24
	addi r11, r17, 0 | addi r20, r25, 0 | or r18, r8, r22 | addi r10, r26, 0
	addi r19, r26, 0 | addi r12, r9, 0 | addi r9, r25, 0
	jal r15, __muldf3 | win 1
	lw r9, -24(r30) | pcmp.i p1, r1, 0, eq | addi r11, r0, 2047 | lw r8, 0(r18) | pcmp.i p2, r1, 0, eq | addi r10, r0, 20
	psel r9, r9, r20, p1 | psel r8, r8, r19, p2
	srl r10, r8, r10
	and r2, r10, r11 | sub r11, r9, r17 | lui r10, 256
	sltu r11, r0, r11 | addi r10, r10, -1
	and r8, r8, r10
	add r8, r8, r11 | addi r11, r0, -1
	add r9, r9, r11 | addi r11, r0, 1
	add r18, r9, r11
	sub r9, r18, r17
	sltiu r9, r9, 1
	add r8, r8, r9 | lui r9, 261632
	add r8, r8, r10 | addi r19, r9, 0
	add r20, r8, r19 | lui r8, 419828
	addi r9, r20, 0 | addi r10, r8, -1075 | lui r8, 261994
	addi r11, r8, 158 | addi r8, r18, 0
	jal r15, __gtdf2 | win 1
	addi r21, r8, 0 | addi r8, r30, -32 | addi r9, r18, 0 | addi r11, r17, 0
	or r3, r8, r22 | addi r12, r19, 0 | addi r10, r20, 0 | slt r23, r17, r21
	jal r15, __muldf3 | win 1
	lw r8, 0(r3) | lw r9, -32(r30) | pcmp.i p4, r21, 1, lt | addi r11, r0, -1077 | pcmp.i p5, r1, 0, eq
	psel r9, r9, r18, !p4 | pcmp.i p3, r21, 1, lt
	psel r10, r8, r20, !p3 | addi r8, r0, -1023
	psel r8, r11, r8, p5 | lui r11, 786176
	addi r12, r11, 0 | addi r11, r17, 0 | add r1, r8, r2 | addi r8, r30, -40
	or r18, r8, r22
	jal r15, __adddf3 | win 1
	lw r19, -40(r30) | lui r9, 262144 | addi r8, r30, -48 | addi r11, r17, 0
	or r20, r8, r22 | lw r18, 0(r18) | addi r12, r9, 0 | addi r9, r19, 0
	addi r10, r18, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -56 | addi r9, r19, 0 | lw r11, -48(r30) | lw r12, 0(r20)
	or r20, r8, r22 | addi r10, r18, 0
	jal r15, __divdf3 | win 1
	lw r19, -56(r30) | lw r18, 0(r20) | addi r8, r30, -64
	addi r9, r19, 0 | addi r11, r19, 0 | addi r12, r18, 0 | or r20, r8, r22
	addi r10, r18, 0
	jal r15, __muldf3 | win 1
	lui r9, 364722 | lw r21, -64(r30) | lw r20, 0(r20) | addi r8, r30, -72
	addi r11, r9, 356 | lui r9, 260708 | or r2, r8, r22 | addi r10, r20, 0
	addi r12, r9, 712 | addi r9, r21, 0
	jal r15, __muldf3 | win 1
	lui r11, 99864 | lui r12, 260742 | lw r9, -72(r30) | addi r8, r30, -80
	addi r11, r11, 1560 | addi r12, r12, 390 | lw r10, 0(r2) | or r2, r8, r22
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r12, r20, 0 | lw r9, -80(r30) | addi r8, r30, -88
	lw r10, 0(r2) | or r2, r8, r22
	jal r15, __muldf3 | win 1
	lui r11, 772635 | lui r12, 260783 | lw r9, -88(r30) | addi r8, r30, -96
	addi r11, r11, -216 | addi r12, r12, 646 | lw r10, 0(r2) | or r2, r8, r22
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r12, r20, 0 | lw r9, -96(r30) | addi r8, r30, -104
	lw r10, 0(r2) | or r2, r8, r22
	jal r15, __muldf3 | win 1
	lui r11, 123362 | lui r12, 260834 | lw r9, -104(r30) | addi r8, r30, -112
	addi r11, r11, -482 | addi r12, r12, -482 | lw r10, 0(r2) | or r2, r8, r22
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r12, r20, 0 | lw r9, -112(r30) | addi r8, r30, -120
	lw r10, 0(r2) | or r2, r8, r22
	jal r15, __muldf3 | win 1
	lui r11, 69905 | lui r12, 260881 | lw r9, -120(r30) | addi r8, r30, -128
	addi r11, r11, 273 | addi r12, r12, 273 | lw r10, 0(r2) | or r2, r8, r22
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r12, r20, 0 | lw r9, -128(r30) | addi r8, r30, -136
	lw r10, 0(r2) | or r2, r8, r22
	jal r15, __muldf3 | win 1
	lui r11, 80660 | lui r12, 260923 | lw r9, -136(r30) | addi r8, r30, -144
	addi r11, r11, -1260 | addi r12, r12, 315 | lw r10, 0(r2) | or r2, r8, r22
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | lw r9, -144(r30) | addi r12, r20, 0 | addi r8, r30, -152
	lw r10, 0(r2) | or r2, r8, r22
	jal r15, __muldf3 | win 1
	lui r11, 476625 | lw r9, -152(r30) | lui r12, 260980 | addi r8, r30, -160
	addi r11, r11, 1862 | addi r12, r12, 1489 | lw r10, 0(r2) | or r2, r8, r22
	jal r15, __adddf3 | win 1
	lw r9, -160(r30) | addi r11, r21, 0 | addi r12, r20, 0 | addi r8, r30, -168
	lw r10, 0(r2) | or r2, r8, r22
	jal r15, __muldf3 | win 1
	lw r9, -168(r30) | lui r11, 116508 | lui r12, 261063 | addi r8, r30, -176
	addi r11, r11, 1820 | addi r12, r12, 455 | lw r10, 0(r2) | or r2, r8, r22
	jal r15, __adddf3 | win 1
	lw r9, -176(r30) | addi r11, r21, 0 | addi r8, r30, -184 | addi r12, r20, 0
	lw r10, 0(r2) | or r2, r8, r22
	jal r15, __muldf3 | win 1
	lw r9, -184(r30) | lui r11, 599186 | addi r8, r30, -192 | lui r12, 261157
	addi r11, r11, 1170 | addi r12, r12, -1756 | lw r10, 0(r2) | or r2, r8, r22
	jal r15, __adddf3 | win 1
	lw r9, -192(r30) | addi r8, r30, -200 | addi r11, r21, 0 | addi r12, r20, 0
	lw r10, 0(r2) | or r2, r8, r22
	jal r15, __muldf3 | win 1
	lw r9, -200(r30) | addi r8, r30, -208 | lui r11, 629146 | lui r12, 261274
	addi r11, r11, -1638 | addi r12, r12, -1639 | lw r10, 0(r2) | or r2, r8, r22
	jal r15, __adddf3 | win 1
	lw r9, -208(r30) | addi r8, r30, -216 | addi r11, r21, 0 | addi r12, r20, 0
	lw r10, 0(r2) | or r2, r8, r22
	jal r15, __muldf3 | win 1
	lw r9, -216(r30) | addi r8, r30, -224 | lui r11, 349525 | lui r12, 261461
	addi r11, r11, 1365 | lw r10, 0(r2) | or r2, r8, r22 | addi r12, r12, 1365
	jal r15, __adddf3 | win 1
	lw r9, -224(r30) | addi r8, r30, -232 | addi r11, r21, 0 | add r21, r1, r23
	lw r10, 0(r2) | or r2, r8, r22 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lw r9, -232(r30) | addi r8, r30, -240 | lui r11, 261888 | lw r10, 0(r2)
	or r20, r8, r22 | addi r12, r11, 0 | addi r11, r17, 0
	jal r15, __adddf3 | win 1
	addi r9, r19, 0 | addi r8, r30, -248 | lw r17, 0(r20) | lw r20, -240(r30)
	or r23, r8, r22 | addi r10, r18, 0 | addi r11, r19, 0 | addi r12, r18, 0
	jal r15, __adddf3 | win 1
	lw r9, -248(r30) | addi r8, r30, -256 | lw r10, 0(r23) | addi r11, r20, 0
	or r18, r8, r22 | addi r12, r17, 0
	jal r15, __muldf3 | win 1
	addi r9, r21, 0 | addi r8, r30, -264 | lw r17, 0(r18) | lw r18, -256(r30)
	or r19, r8, r22
	jal r15, __floatsidf | win 1
	lui r9, 1043968 | lw r20, -264(r30) | addi r8, r30, -272 | lw r19, 0(r19)
	or r21, r8, r22 | addi r11, r9, 0 | lui r9, 261731 | addi r10, r19, 0
	addi r12, r9, -446 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	addi r8, r30, -280 | lw r9, -272(r30) | lw r10, 0(r21) | addi r11, r18, 0
	or r21, r8, r22 | addi r12, r17, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -288 | lui r9, 219028 | lw r17, 0(r21) | lw r18, -280(r30)
	or r21, r8, r22 | addi r11, r9, -906 | lui r9, 253604 | addi r10, r19, 0
	addi r12, r9, -1553 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	addi r8, r30, -296 | lw r10, 0(r21) | lw r9, -288(r30) | addi r11, r18, 0
	or r19, r8, r22 | addi r12, r17, 0
	jal r15, __adddf3 | win 1
	lw r26, 0(r19) | lw r25, -296(r30)
.LBB20_9:
	sw r25, 0(r16) | sw r26, 4(r16)
	lw r3, -12(r30) | lw r2, -8(r30)
	lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.LBB20_3:
	addi r8, r0, -1
	blt r8, r26, .LBB20_9
.LBB20_4:
	auipc_hi r8, errno | addi r9, r0, 33 | addi r25, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 524160
	addi r26, r8, 0
	jal r0, .LBB20_9
.LBB20_7:
	auipc_hi r8, errno | addi r9, r0, 34 | addi r25, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 1048320
	addi r26, r8, 0
	jal r0, .LBB20_9
.Lfunc_end20:
	.size	log, .Lfunc_end20-log
                                        # -- End function
	.globl	logf                            # -- Begin function logf
	.p2align	2
	.type	logf,@function
logf:                                   # @logf
# %bb.0:
	win 1
	.globl logf$win
logf$win:
	addi r10, r0, 4 | addi r8, r30, -16 | sw r1, -4(r30) | sw r2, -8(r30)
	or r16, r8, r10 | addi r9, r24, 0 | addi r14, r30, -304
	jal r15, __extendsfdf2 | win 1
	lw r18, 0(r16) | addi r8, r0, 20 | addi r9, r0, 2047 | lw r17, -16(r30)
	srl r8, r18, r8
	and r23, r8, r9
	bne r23, r9, .LBB21_5
# %bb.1:
	lui r8, 256 | addi r9, r0, 0
	addi r8, r8, -1
	and r8, r18, r8
	or r8, r17, r8
	beq r8, r9, .LBB21_3
# %bb.2:
	addi r9, r0, 4 | addi r8, r30, -304 | addi r10, r18, 0 | addi r11, r17, 0
	or r16, r8, r9 | addi r9, r17, 0 | addi r12, r18, 0
	jal r15, __adddf3 | win 1
	lw r18, 0(r16) | lw r17, -304(r30)
	jal r0, .LBB21_9
.LBB21_5:
	addi r8, r0, -1
	blt r8, r18, .LBB21_6
	jal r0, .LBB21_4
.LBB21_6:
	or r8, r17, r18 | addi r9, r0, 0
	bne r8, r9, .LBB21_8
	jal r0, .LBB21_7
.LBB21_8:
	lui r9, 275712 | addi r16, r0, 0 | addi r21, r0, 4 | addi r8, r30, -24
	addi r11, r16, 0 | or r19, r8, r21 | addi r10, r18, 0 | addi r12, r9, 0
	addi r9, r17, 0
	jal r15, __muldf3 | win 1
	lw r9, -24(r30) | pcmp.i p1, r23, 0, eq | addi r11, r0, 2047 | lw r8, 0(r19) | pcmp.i p2, r23, 0, eq | addi r10, r0, 20
	psel r9, r9, r17, p1 | psel r8, r8, r18, p2
	srl r10, r8, r10
	and r1, r10, r11 | sub r11, r9, r16 | lui r10, 256
	sltu r11, r0, r11 | addi r10, r10, -1
	and r8, r8, r10
	add r8, r8, r11 | addi r11, r0, -1
	add r9, r9, r11 | addi r11, r0, 1
	add r17, r9, r11
	sub r9, r17, r16
	sltiu r9, r9, 1
	add r8, r8, r9 | lui r9, 261632
	add r8, r8, r10 | addi r18, r9, 0
	add r19, r8, r18 | lui r8, 419828
	addi r9, r19, 0 | addi r10, r8, -1075 | lui r8, 261994
	addi r11, r8, 158 | addi r8, r17, 0
	jal r15, __gtdf2 | win 1
	addi r20, r8, 0 | addi r8, r30, -32 | addi r9, r17, 0 | addi r11, r16, 0
	or r2, r8, r21 | addi r12, r18, 0 | addi r10, r19, 0 | slt r22, r16, r20
	jal r15, __muldf3 | win 1
	lw r8, 0(r2) | lw r9, -32(r30) | pcmp.i p4, r20, 1, lt | addi r11, r0, -1077 | pcmp.i p5, r23, 0, eq
	psel r9, r9, r17, !p4 | pcmp.i p3, r20, 1, lt
	psel r10, r8, r19, !p3 | addi r8, r0, -1023
	psel r8, r11, r8, p5 | lui r11, 786176
	addi r12, r11, 0 | addi r11, r16, 0 | add r23, r8, r1 | addi r8, r30, -40
	or r17, r8, r21
	jal r15, __adddf3 | win 1
	lw r18, -40(r30) | lui r9, 262144 | addi r8, r30, -48 | addi r11, r16, 0
	or r19, r8, r21 | lw r17, 0(r17) | addi r12, r9, 0 | addi r9, r18, 0
	addi r10, r17, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -56 | addi r9, r18, 0 | lw r11, -48(r30) | lw r12, 0(r19)
	or r19, r8, r21 | addi r10, r17, 0
	jal r15, __divdf3 | win 1
	lw r18, -56(r30) | lw r17, 0(r19) | addi r8, r30, -64
	addi r9, r18, 0 | addi r11, r18, 0 | addi r12, r17, 0 | or r19, r8, r21
	addi r10, r17, 0
	jal r15, __muldf3 | win 1
	lui r9, 364722 | lw r20, -64(r30) | lw r19, 0(r19) | addi r8, r30, -72
	addi r11, r9, 356 | lui r9, 260708 | or r1, r8, r21 | addi r10, r19, 0
	addi r12, r9, 712 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 99864 | lui r12, 260742 | lw r9, -72(r30) | addi r8, r30, -80
	addi r11, r11, 1560 | addi r12, r12, 390 | lw r10, 0(r1) | or r1, r8, r21
	jal r15, __adddf3 | win 1
	addi r11, r20, 0 | addi r12, r19, 0 | lw r9, -80(r30) | addi r8, r30, -88
	lw r10, 0(r1) | or r1, r8, r21
	jal r15, __muldf3 | win 1
	lui r11, 772635 | lui r12, 260783 | lw r9, -88(r30) | addi r8, r30, -96
	addi r11, r11, -216 | addi r12, r12, 646 | lw r10, 0(r1) | or r1, r8, r21
	jal r15, __adddf3 | win 1
	addi r11, r20, 0 | addi r12, r19, 0 | lw r9, -96(r30) | addi r8, r30, -104
	lw r10, 0(r1) | or r1, r8, r21
	jal r15, __muldf3 | win 1
	lui r11, 123362 | lui r12, 260834 | lw r9, -104(r30) | addi r8, r30, -112
	addi r11, r11, -482 | addi r12, r12, -482 | lw r10, 0(r1) | or r1, r8, r21
	jal r15, __adddf3 | win 1
	addi r11, r20, 0 | addi r12, r19, 0 | lw r9, -112(r30) | addi r8, r30, -120
	lw r10, 0(r1) | or r1, r8, r21
	jal r15, __muldf3 | win 1
	lui r11, 69905 | lui r12, 260881 | lw r9, -120(r30) | addi r8, r30, -128
	addi r11, r11, 273 | addi r12, r12, 273 | lw r10, 0(r1) | or r1, r8, r21
	jal r15, __adddf3 | win 1
	addi r11, r20, 0 | addi r12, r19, 0 | lw r9, -128(r30) | addi r8, r30, -136
	lw r10, 0(r1) | or r1, r8, r21
	jal r15, __muldf3 | win 1
	lui r11, 80660 | lui r12, 260923 | lw r9, -136(r30) | addi r8, r30, -144
	addi r11, r11, -1260 | addi r12, r12, 315 | lw r10, 0(r1) | or r1, r8, r21
	jal r15, __adddf3 | win 1
	addi r11, r20, 0 | lw r9, -144(r30) | addi r12, r19, 0 | addi r8, r30, -152
	lw r10, 0(r1) | or r1, r8, r21
	jal r15, __muldf3 | win 1
	lui r11, 476625 | lw r9, -152(r30) | lui r12, 260980 | addi r8, r30, -160
	addi r11, r11, 1862 | addi r12, r12, 1489 | lw r10, 0(r1) | or r1, r8, r21
	jal r15, __adddf3 | win 1
	lw r9, -160(r30) | addi r11, r20, 0 | addi r12, r19, 0 | addi r8, r30, -168
	lw r10, 0(r1) | or r1, r8, r21
	jal r15, __muldf3 | win 1
	lw r9, -168(r30) | lui r11, 116508 | lui r12, 261063 | addi r8, r30, -176
	addi r11, r11, 1820 | addi r12, r12, 455 | lw r10, 0(r1) | or r1, r8, r21
	jal r15, __adddf3 | win 1
	lw r9, -176(r30) | addi r11, r20, 0 | addi r8, r30, -184 | addi r12, r19, 0
	lw r10, 0(r1) | or r1, r8, r21
	jal r15, __muldf3 | win 1
	lw r9, -184(r30) | lui r11, 599186 | addi r8, r30, -192 | lui r12, 261157
	addi r11, r11, 1170 | addi r12, r12, -1756 | lw r10, 0(r1) | or r1, r8, r21
	jal r15, __adddf3 | win 1
	lw r9, -192(r30) | addi r8, r30, -200 | addi r11, r20, 0 | addi r12, r19, 0
	lw r10, 0(r1) | or r1, r8, r21
	jal r15, __muldf3 | win 1
	lw r9, -200(r30) | addi r8, r30, -208 | lui r11, 629146 | lui r12, 261274
	addi r11, r11, -1638 | addi r12, r12, -1639 | lw r10, 0(r1) | or r1, r8, r21
	jal r15, __adddf3 | win 1
	lw r9, -208(r30) | addi r8, r30, -216 | addi r11, r20, 0 | addi r12, r19, 0
	lw r10, 0(r1) | or r1, r8, r21
	jal r15, __muldf3 | win 1
	lw r9, -216(r30) | addi r8, r30, -224 | lui r11, 349525 | lui r12, 261461
	addi r11, r11, 1365 | lw r10, 0(r1) | or r1, r8, r21 | addi r12, r12, 1365
	jal r15, __adddf3 | win 1
	lw r9, -224(r30) | addi r8, r30, -232 | addi r11, r20, 0 | add r20, r23, r22
	lw r10, 0(r1) | or r1, r8, r21 | addi r12, r19, 0
	jal r15, __muldf3 | win 1
	lw r9, -232(r30) | addi r8, r30, -240 | lui r11, 261888 | lw r10, 0(r1)
	or r19, r8, r21 | addi r12, r11, 0 | addi r11, r16, 0
	jal r15, __adddf3 | win 1
	addi r9, r18, 0 | addi r8, r30, -248 | lw r16, 0(r19) | lw r19, -240(r30)
	or r22, r8, r21 | addi r10, r17, 0 | addi r11, r18, 0 | addi r12, r17, 0
	jal r15, __adddf3 | win 1
	lw r9, -248(r30) | addi r8, r30, -256 | lw r10, 0(r22) | addi r11, r19, 0
	or r17, r8, r21 | addi r12, r16, 0
	jal r15, __muldf3 | win 1
	addi r9, r20, 0 | addi r8, r30, -264 | lw r16, 0(r17) | lw r17, -256(r30)
	or r18, r8, r21
	jal r15, __floatsidf | win 1
	lui r9, 1043968 | lw r19, -264(r30) | addi r8, r30, -272 | lw r18, 0(r18)
	or r20, r8, r21 | addi r11, r9, 0 | lui r9, 261731 | addi r10, r18, 0
	addi r12, r9, -446 | addi r9, r19, 0
	jal r15, __muldf3 | win 1
	addi r8, r30, -280 | lw r9, -272(r30) | lw r10, 0(r20) | addi r11, r17, 0
	or r20, r8, r21 | addi r12, r16, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -288 | lui r9, 219028 | lw r16, 0(r20) | lw r17, -280(r30)
	or r20, r8, r21 | addi r11, r9, -906 | lui r9, 253604 | addi r10, r18, 0
	addi r12, r9, -1553 | addi r9, r19, 0
	jal r15, __muldf3 | win 1
	addi r8, r30, -296 | lw r10, 0(r20) | lw r9, -288(r30) | addi r11, r17, 0
	or r18, r8, r21 | addi r12, r16, 0
	jal r15, __adddf3 | win 1
	lw r18, 0(r18) | lw r17, -296(r30)
.LBB21_9:
	addi r8, r17, 0 | addi r9, r18, 0
	jal r15, __truncdfsf2 | win 1
	addi r24, r8, 0 | lw r2, -8(r30) | lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.LBB21_3:
	addi r8, r0, -1
	blt r8, r18, .LBB21_9
.LBB21_4:
	auipc_hi r8, errno | addi r9, r0, 33 | addi r17, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 524160
	addi r18, r8, 0
	jal r0, .LBB21_9
.LBB21_7:
	auipc_hi r8, errno | addi r9, r0, 34 | addi r17, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 1048320
	addi r18, r8, 0
	jal r0, .LBB21_9
.Lfunc_end21:
	.size	logf, .Lfunc_end21-logf
                                        # -- End function
	.globl	pow                             # -- Begin function pow
	.p2align	2
	.type	pow,@function
pow:                                    # @pow
# %bb.0:
	win 1
	.globl pow$win
pow$win:
	lui r8, 261888 | addi r19, r25, 0 | addi r21, r0, 0 | addi r20, r26, 0
	addi r22, r8, 0 | addi r8, r19, 0 | addi r14, r30, -1232 | sw r1, -4(r30)
	sw r2, -8(r30) | sw r3, -12(r30) | addi r17, r28, 0 | addi r18, r27, 0
	sw r4, -16(r30) | sw r5, -20(r30) | addi r16, r24, 0 | addi r9, r20, 0
	sw r6, -24(r30) | sw r7, -28(r30) | addi r10, r21, 0 | addi r11, r22, 0
	jal r15, __eqdf2 | win 1
	beq r8, r21, .LBB22_78
# %bb.1:
	addi r23, r0, 0 | addi r8, r18, 0 | addi r9, r17, 0
	addi r10, r23, 0 | addi r11, r23, 0
	jal r15, __eqdf2 | win 1
	beq r8, r23, .LBB22_78
# %bb.2:
	lui r8, 524160 | addi r21, r0, 0 | addi r9, r20, 0 | addi r10, r18, 0
	addi r22, r8, 0 | addi r8, r19, 0 | addi r11, r17, 0
	jal r15, __unorddf2 | win 1
	bne r8, r21, .LBB22_78
# %bb.3:
	lui r8, 261888 | addi r21, r0, 0 | addi r9, r17, 0
	addi r11, r8, 0 | addi r8, r18, 0 | addi r10, r21, 0
	jal r15, __eqdf2 | win 1
	beq r8, r21, .LBB22_4
	jal r0, .LBB22_5
.LBB22_4:
	addi r21, r19, 0 | addi r22, r20, 0
	jal r0, .LBB22_78
.LBB22_5:
	addi r9, r17, 0 | addi r8, r18, 0 | addi r22, r0, 0
	addi r10, r22, 0 | addi r11, r22, 0 | addi r6, r22, 0
	jal r15, __ltdf2 | win 1
	lui r9, 524288 | pcmp.i p1, r8, 0, lt | lui r8, 82826
	addi r9, r9, 0 | addi r10, r8, 256 | lui r8, 278004
	xor r9, r17, r9 | addi r11, r8, -1637 | addi r8, r18, 0
	psel r21, r9, r17, p1
	addi r9, r21, 0
	jal r15, __ltdf2 | win 1
	addi r9, r0, -1
	blt r9, r8, .LBB22_16
# %bb.6:
	addi r8, r0, 20 | addi r9, r0, 2047 | addi r11, r0, 1074
	srl r8, r21, r8
	and r10, r8, r9 | addi r8, r18, 0 | addi r9, r21, 0
	bltu r11, r10, .LBB22_14
# %bb.7:
	addi r8, r0, 1022
	bltu r8, r10, .LBB22_10
# %bb.8:
	lui r8, 524288 | addi r11, r0, 0 | addi r9, r21, 0
	addi r8, r8, -1
	and r8, r17, r8
	or r10, r18, r8 | addi r8, r18, 0
	beq r10, r11, .LBB22_14
# %bb.9:
	lui r8, 786176 | pcmp.i p1, r21, 0, lt
	addi r9, r8, 0 | addi r8, r0, 0
	psel r9, r8, r9, !p1 | jal r0, .LBB22_14
.LBB22_10:
	addi r8, r0, 1075 | addi r9, r0, 4 | addi r22, r0, 0
	sub r11, r8, r10 | addi r8, r30, -40 | addi r10, r22, 0
	or r23, r8, r9 | addi r9, r0, 1
	jal r15, __ashldi3 | win 1
	lw r11, -40(r30) | lw r10, 0(r23) | addi r9, r0, -1
	sub r8, r11, r22 | add r9, r11, r9
	sltiu r8, r8, 1 | and r9, r9, r18
	sub r8, r10, r8
	and r8, r8, r21
	or r12, r9, r8 | addi r8, r18, 0 | addi r9, r21, 0
	beq r12, r22, .LBB22_14
# %bb.11:
	addi r8, r0, 0
	sub r9, r11, r8
	sltu r9, r0, r9
	add r9, r10, r9
	sub r9, r8, r9 | sub r8, r8, r11
	and r12, r8, r18 | addi r8, r0, -1 | and r9, r9, r21
	blt r8, r21, .LBB22_13
	jal r0, .LBB22_12
.LBB22_13:
	addi r8, r12, 0
.LBB22_14:
	addi r22, r0, 0 | addi r10, r18, 0 | addi r11, r21, 0
	jal r15, __nedf2 | win 1
	bne r8, r22, .LBB22_15
# %bb.19:
	addi r9, r17, 0 | addi r23, r0, 0 | addi r8, r18, 0
	addi r10, r23, 0 | addi r11, r23, 0
	jal r15, __ltdf2 | win 1
	addi r9, r0, 4 | addi r10, r21, 0 | addi r22, r8, 0 | addi r8, r30, -48
	or r1, r8, r9 | addi r9, r18, 0
	jal r15, __fixdfdi | win 1
	lw r9, -48(r30) | lw r8, 0(r1) | pcmp.i p2, r22, 0, lt | pcmp.i p1, r22, 0, lt | lui r13, 2 | addi r22, r0, 1
	sub r10, r9, r23 | sub r11, r23, r9 | addi r13, r13, 0
	sltu r10, r0, r10
	add r10, r8, r10
	sub r10, r23, r10
	psel r2, r10, r8, p1 | psel r10, r11, r9, p2 | lui r11, 1
	addi r11, r11, 0 | and r6, r10, r22
	add r11, r10, r11
	sltu r10, r11, r10 | sltu r11, r13, r11
	add r10, r2, r10
	sub r12, r10, r23 | pcmp.i p3, r10, 0, eq
	sltu r12, r0, r12
	psel r10, r11, r12, p3
	and r10, r10, r22
	bne r10, r23, .LBB22_16
# %bb.20:
	or r10, r9, r8 | addi r17, r0, 0 | lui r11, 261888 | sw r6, -1228(r30)
	addi r18, r11, 0
	beq r10, r17, .LBB22_23
# %bb.21:
	addi r17, r0, 0 | pcmp.i p1, r8, 0, lt | pcmp.i p2, r8, 0, lt
	sub r10, r17, r9 | pcmp.i p3, r20, 0, lt
	psel r22, r10, r9, p1 | sub r9, r9, r17
	sltu r9, r0, r9
	add r9, r8, r9
	sub r9, r17, r9
	psel r23, r9, r8, p2 | lui r8, 524288
	addi r8, r8, 0
	xor r8, r20, r8
	psel r21, r8, r20, p3 | lui r8, 261888
	addi r18, r8, 0
.LBB22_22:                              # =>This Inner Loop Header: Depth=1
	addi r3, r0, 1 | addi r4, r0, 0 | lui r10, 261888 | addi r6, r0, 4
	and r8, r22, r3 | addi r5, r10, 0 | addi r10, r18, 0 | srl r1, r23, r3
	sub r9, r4, r8 | pcmp.i p1, r8, 0, eq | addi r8, r30, -1216
	or r7, r8, r6 | psel r12, r5, r21, p1 | and r11, r9, r19 | addi r9, r17, 0
	jal r15, __muldf3 | win 1
	srl r8, r22, r3 | addi r9, r0, 31 | lw r18, 0(r7) | lw r17, -1216(r30)
	sll r9, r23, r9 | addi r10, r21, 0
	or r7, r8, r9 | xor r8, r22, r3 | addi r9, r19, 0
	or r8, r8, r23
	pcmp.i p2, r8, 0, eq | pcmp.i p3, r8, 0, eq | addi r8, r30, -1208
	psel r11, r4, r19, p2 | psel r12, r5, r21, p3 | or r5, r8, r6
	jal r15, __muldf3 | win 1
	sub r9, r23, r4 | sltu r8, r3, r22 | pcmp.i p4, r23, 0, eq | lw r21, 0(r5) | lw r19, -1208(r30)
	sltu r9, r0, r9 | addi r22, r7, 0 | addi r23, r1, 0
	psel r8, r8, r9, p4
	and r8, r8, r3
	bne r8, r4, .LBB22_22
.LBB22_23:
	addi r9, r0, 4 | addi r8, r30, -1224 | addi r11, r17, 0 | addi r12, r18, 0
	or r19, r8, r9 | lui r9, 261888
	addi r10, r9, 0 | addi r9, r0, 0
	jal r15, __divdf3 | win 1
	lw r8, 0(r19) | lw r9, -1224(r30) | pcmp.i p1, r2, 0, lt | pcmp.i p2, r2, 0, lt
	psel r21, r9, r17, p1 | psel r8, r8, r18, p2 | lui r9, 524288 | lw r10, -1228(r30)
	addi r9, r9, 0 | pcmp.i p3, r10, 0, ne | pcmp.i p4, r20, 0, lt
	xor r9, r8, r9 | andp p5, p4, p3
	psel r22, r9, r8, p5 | jal r0, .LBB22_78
.LBB22_15:
	addi r6, r22, 0
.LBB22_16:
	lui r8, 524288 | addi r21, r0, 0
	addi r8, r8, -1 | addi r10, r21, 0
	and r9, r17, r8 | lui r8, 524032
	addi r11, r8, 0 | addi r8, r18, 0
	jal r15, __nedf2 | win 1
	bne r8, r21, .LBB22_24
# %bb.17:
	addi r9, r20, 0 | addi r8, r19, 0 | addi r21, r0, 0
	addi r10, r21, 0 | addi r11, r21, 0
	jal r15, __ltdf2 | win 1
	lui r9, 524288 | pcmp.i p1, r8, 0, lt | lui r8, 261888 | addi r10, r21, 0
	addi r9, r9, 0 | addi r22, r8, 0 | addi r8, r19, 0
	xor r9, r20, r9 | addi r11, r22, 0
	psel r20, r9, r20, p1
	addi r9, r20, 0
	jal r15, __eqdf2 | win 1
	beq r8, r21, .LBB22_78
# %bb.18:
	lui r8, 261888 | addi r9, r20, 0 | addi r21, r0, 0
	addi r11, r8, 0 | addi r8, r19, 0 | addi r10, r21, 0
	jal r15, __gtdf2 | win 1
	addi r9, r17, 0 | slt r19, r21, r8 | addi r8, r18, 0 | addi r10, r21, 0
	addi r11, r21, 0
	jal r15, __gtdf2 | win 1
	addi r9, r0, 1
	slt r8, r8, r9 | lui r9, 524032
	xor r8, r8, r19 | addi r9, r9, 0
	pcmp.i p1, r8, 0, ne
	psel r22, r9, r21, p1 | jal r0, .LBB22_78
.LBB22_24:
	lui r8, 524288 | addi r21, r0, 0
	addi r8, r8, -1 | addi r10, r21, 0
	and r9, r20, r8 | lui r8, 524032
	addi r11, r8, 0 | addi r8, r19, 0
	jal r15, __nedf2 | win 1
	bne r8, r21, .LBB22_30
# %bb.25:
	addi r21, r0, 0 | addi r9, r20, 0 | addi r8, r19, 0
	addi r10, r21, 0 | addi r11, r21, 0
	jal r15, __ltdf2 | win 1
	sub r9, r6, r21 | slt r8, r8, r21
	sltu r9, r0, r9
	and r8, r8, r9 | addi r9, r0, 1
	and r8, r22, r8
	bne r8, r9, .LBB22_28
# %bb.26:
	lui r8, 1048320 | addi r21, r0, 0 | addi r9, r17, 0
	addi r22, r8, 0 | addi r8, r18, 0 | addi r10, r21, 0 | addi r11, r21, 0
	jal r15, __gtdf2 | win 1
	blt r21, r8, .LBB22_78
# %bb.27:
	lui r8, 524288 | addi r21, r0, 0
	addi r22, r8, 0
	jal r0, .LBB22_78
.LBB22_30:
	addi r9, r20, 0 | addi r10, r0, 0 | addi r8, r19, 0
	addi r11, r10, 0
	jal r15, __ltdf2 | win 1
	addi r9, r0, -1
	blt r9, r8, .LBB22_54
# %bb.31:
	addi r8, r0, 0
	bne r22, r8, .LBB22_33
	jal r0, .LBB22_32
.LBB22_33:
	lui r8, 524288 | addi r9, r0, 2047
	addi r8, r8, 0
	xor r10, r20, r8 | addi r8, r0, 20
	srl r8, r20, r8
	and r4, r8, r9
	bne r4, r9, .LBB22_38
# %bb.34:
	lui r8, 256 | addi r9, r0, 0
	addi r8, r8, -1
	and r8, r10, r8
	or r8, r19, r8
	beq r8, r9, .LBB22_36
# %bb.35:
	addi r9, r0, 4 | addi r8, r30, -912 | addi r11, r19, 0 | addi r12, r20, 0
	or r21, r8, r9 | addi r9, r19, 0
	jal r15, __subdf3 | win 1
	lw r10, 0(r21) | lw r19, -912(r30)
	jal r0, .LBB22_42
.LBB22_28:
	lui r8, 524032 | addi r21, r0, 0 | addi r9, r17, 0
	addi r22, r8, 0 | addi r8, r18, 0 | addi r10, r21, 0 | addi r11, r21, 0
	jal r15, __gtdf2 | win 1
	blt r21, r8, .LBB22_78
.LBB22_29:
	addi r21, r0, 0
	addi r22, r21, 0
	jal r0, .LBB22_78
.LBB22_54:
	addi r21, r0, 0 | addi r8, r19, 0 | addi r9, r20, 0
	addi r10, r21, 0 | addi r11, r21, 0
	jal r15, __nedf2 | win 1
	bne r8, r21, .LBB22_58
# %bb.55:
	addi r9, r17, 0 | addi r10, r0, 0 | addi r8, r18, 0
	addi r11, r10, 0
	jal r15, __ltdf2 | win 1
	addi r9, r0, -1
	blt r9, r8, .LBB22_57
# %bb.56:
	auipc_hi r8, errno | addi r9, r0, 34 | pcmp.i p1, r6, 0, ne | pcmp.i p2, r20, 0, lt | addi r21, r0, 0
	addi_lo r8, r8, errno | andp p3, p2, p1
	sw r9, 0(r8) | lui r8, 524032 | lui r9, 1048320
	addi r8, r8, 0 | addi r9, r9, 0
	psel r22, r9, r8, p3 | jal r0, .LBB22_78
.LBB22_32:
	auipc_hi r8, errno | addi r9, r0, 33 | addi r21, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 524160
	addi r22, r8, 0
	jal r0, .LBB22_78
.LBB22_12:
	add r8, r12, r11 | add r9, r9, r10
	sltu r11, r8, r12
	add r9, r9, r11
	jal r0, .LBB22_14
.LBB22_58:
	addi r8, r0, 20 | addi r9, r0, 2047
	srl r8, r20, r8
	and r3, r8, r9
	bne r3, r9, .LBB22_63
# %bb.59:
	lui r8, 256 | addi r9, r0, 0
	addi r8, r8, -1
	and r8, r20, r8
	or r8, r19, r8
	beq r8, r9, .LBB22_61
# %bb.60:
	addi r9, r0, 4 | addi r8, r30, -336 | addi r10, r20, 0 | addi r11, r19, 0
	or r21, r8, r9 | addi r9, r19, 0 | addi r12, r20, 0
	jal r15, __adddf3 | win 1
	lw r20, 0(r21) | lw r19, -336(r30)
	jal r0, .LBB22_67
.LBB22_57:
	addi r21, r0, 0 | addi r9, r0, 31
	sub r8, r6, r21
	sltu r8, r0, r8
	sll r8, r8, r9
	and r22, r20, r8
	jal r0, .LBB22_78
.LBB22_38:
	addi r8, r0, -1
	blt r8, r10, .LBB22_39
	jal r0, .LBB22_37
.LBB22_39:
	or r8, r19, r10 | addi r9, r0, 0
	bne r8, r9, .LBB22_41
	jal r0, .LBB22_40
.LBB22_41:
	lui r9, 800000 | addi r21, r0, 0 | addi r8, r30, -632 | addi r2, r0, 4
	addi r11, r21, 0 | or r22, r8, r2 | addi r23, r10, 0 | addi r10, r20, 0
	addi r12, r9, 0 | addi r9, r19, 0
	jal r15, __muldf3 | win 1
	pcmp.i p1, r4, 0, eq | lw r9, -632(r30) | addi r11, r0, 2047 | pcmp.i p2, r4, 0, eq | lw r8, 0(r22) | addi r10, r0, 20
	psel r9, r9, r19, p1 | psel r8, r8, r23, p2
	srl r10, r8, r10
	and r1, r10, r11 | sub r11, r9, r21 | lui r10, 256
	sltu r11, r0, r11 | addi r10, r10, -1
	and r8, r8, r10
	add r8, r8, r11 | addi r11, r0, -1
	add r9, r9, r11 | addi r11, r0, 1
	add r19, r9, r11
	sub r9, r19, r21
	sltiu r9, r9, 1
	add r8, r8, r9 | lui r9, 261632
	add r8, r8, r10 | addi r20, r9, 0
	add r22, r8, r20 | lui r8, 419828
	addi r9, r22, 0 | addi r10, r8, -1075 | lui r8, 261994
	addi r11, r8, 158 | addi r8, r19, 0
	jal r15, __gtdf2 | win 1
	addi r11, r21, 0 | addi r9, r19, 0 | addi r23, r8, 0 | addi r8, r30, -640
	or r5, r8, r2 | addi r12, r20, 0 | addi r10, r22, 0 | slt r3, r21, r23
	jal r15, __muldf3 | win 1
	lw r8, 0(r5) | pcmp.i p5, r4, 0, eq | addi r11, r0, -1077 | pcmp.i p4, r23, 1, lt | lw r9, -640(r30)
	psel r9, r9, r19, !p4 | pcmp.i p3, r23, 1, lt
	psel r10, r8, r22, !p3 | addi r8, r0, -1023
	psel r8, r11, r8, p5 | lui r11, 786176
	addi r12, r11, 0 | addi r11, r21, 0 | add r4, r8, r1 | addi r8, r30, -648
	or r19, r8, r2
	jal r15, __adddf3 | win 1
	lui r9, 262144 | lw r20, -648(r30) | addi r8, r30, -656 | addi r11, r21, 0
	or r22, r8, r2 | addi r12, r9, 0 | addi r9, r20, 0 | lw r19, 0(r19)
	addi r10, r19, 0
	jal r15, __adddf3 | win 1
	addi r9, r20, 0 | addi r8, r30, -664 | lw r11, -656(r30) | lw r12, 0(r22)
	or r22, r8, r2 | addi r10, r19, 0
	jal r15, __divdf3 | win 1
	lw r20, -664(r30) | lw r19, 0(r22) | addi r8, r30, -672
	addi r9, r20, 0 | addi r11, r20, 0 | addi r12, r19, 0 | or r22, r8, r2
	addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r9, 364722 | lw r23, -672(r30) | lw r22, 0(r22) | addi r8, r30, -680
	addi r11, r9, 356 | lui r9, 260708 | addi r10, r22, 0 | or r1, r8, r2
	addi r12, r9, 712 | addi r9, r23, 0
	jal r15, __muldf3 | win 1
	lui r11, 99864 | lui r12, 260742 | lw r9, -680(r30) | addi r8, r30, -688
	addi r11, r11, 1560 | addi r12, r12, 390 | lw r10, 0(r1) | or r1, r8, r2
	jal r15, __adddf3 | win 1
	addi r11, r23, 0 | addi r12, r22, 0 | lw r9, -688(r30) | addi r8, r30, -696
	lw r10, 0(r1) | or r1, r8, r2
	jal r15, __muldf3 | win 1
	lui r11, 772635 | lui r12, 260783 | lw r9, -696(r30) | addi r8, r30, -704
	addi r11, r11, -216 | addi r12, r12, 646 | lw r10, 0(r1) | or r1, r8, r2
	jal r15, __adddf3 | win 1
	addi r11, r23, 0 | addi r12, r22, 0 | lw r9, -704(r30) | addi r8, r30, -712
	lw r10, 0(r1) | or r1, r8, r2
	jal r15, __muldf3 | win 1
	lui r11, 123362 | lui r12, 260834 | lw r9, -712(r30) | addi r8, r30, -720
	addi r11, r11, -482 | addi r12, r12, -482 | lw r10, 0(r1) | or r1, r8, r2
	jal r15, __adddf3 | win 1
	addi r11, r23, 0 | addi r12, r22, 0 | lw r9, -720(r30) | addi r8, r30, -728
	lw r10, 0(r1) | or r1, r8, r2
	jal r15, __muldf3 | win 1
	lui r11, 69905 | lui r12, 260881 | lw r9, -728(r30) | addi r8, r30, -736
	addi r11, r11, 273 | addi r12, r12, 273 | lw r10, 0(r1) | or r1, r8, r2
	jal r15, __adddf3 | win 1
	addi r11, r23, 0 | addi r12, r22, 0 | lw r9, -736(r30) | addi r8, r30, -744
	lw r10, 0(r1) | or r1, r8, r2
	jal r15, __muldf3 | win 1
	lui r11, 80660 | lui r12, 260923 | lw r9, -744(r30) | addi r8, r30, -752
	addi r11, r11, -1260 | addi r12, r12, 315 | lw r10, 0(r1) | or r1, r8, r2
	jal r15, __adddf3 | win 1
	addi r11, r23, 0 | addi r12, r22, 0 | lw r9, -752(r30) | addi r8, r30, -760
	lw r10, 0(r1) | or r1, r8, r2
	jal r15, __muldf3 | win 1
	lui r11, 476625 | lui r12, 260980 | lw r9, -760(r30) | addi r8, r30, -768
	addi r11, r11, 1862 | addi r12, r12, 1489 | lw r10, 0(r1) | or r1, r8, r2
	jal r15, __adddf3 | win 1
	addi r11, r23, 0 | lw r9, -768(r30) | addi r12, r22, 0 | addi r8, r30, -776
	lw r10, 0(r1) | or r1, r8, r2
	jal r15, __muldf3 | win 1
	lui r11, 116508 | lw r9, -776(r30) | lui r12, 261063 | addi r8, r30, -784
	addi r11, r11, 1820 | addi r12, r12, 455 | lw r10, 0(r1) | or r1, r8, r2
	jal r15, __adddf3 | win 1
	lw r9, -784(r30) | addi r11, r23, 0 | addi r8, r30, -792 | addi r12, r22, 0
	lw r10, 0(r1) | or r1, r8, r2
	jal r15, __muldf3 | win 1
	lw r9, -792(r30) | lui r11, 599186 | addi r8, r30, -800 | lui r12, 261157
	addi r11, r11, 1170 | addi r12, r12, -1756 | lw r10, 0(r1) | or r1, r8, r2
	jal r15, __adddf3 | win 1
	lw r9, -800(r30) | addi r8, r30, -808 | addi r11, r23, 0 | addi r12, r22, 0
	lw r10, 0(r1) | or r1, r8, r2
	jal r15, __muldf3 | win 1
	lw r9, -808(r30) | addi r8, r30, -816 | lui r11, 629146 | lui r12, 261274
	addi r11, r11, -1638 | addi r12, r12, -1639 | lw r10, 0(r1) | or r1, r8, r2
	jal r15, __adddf3 | win 1
	lw r9, -816(r30) | addi r8, r30, -824 | addi r11, r23, 0 | addi r12, r22, 0
	lw r10, 0(r1) | or r1, r8, r2
	jal r15, __muldf3 | win 1
	lw r9, -824(r30) | addi r8, r30, -832 | lui r11, 349525 | lui r12, 261461
	addi r11, r11, 1365 | lw r10, 0(r1) | or r1, r8, r2 | addi r12, r12, 1365
	jal r15, __adddf3 | win 1
	lw r9, -832(r30) | addi r8, r30, -840 | addi r11, r23, 0 | add r23, r4, r3
	lw r10, 0(r1) | or r1, r8, r2 | addi r12, r22, 0
	jal r15, __muldf3 | win 1
	lw r9, -840(r30) | addi r8, r30, -848 | lui r11, 261888 | lw r10, 0(r1)
	or r22, r8, r2 | addi r12, r11, 0 | addi r11, r21, 0
	jal r15, __adddf3 | win 1
	addi r9, r20, 0 | addi r8, r30, -856 | lw r21, 0(r22) | lw r22, -848(r30)
	addi r10, r19, 0 | or r1, r8, r2 | addi r12, r19, 0 | addi r11, r20, 0
	jal r15, __adddf3 | win 1
	lw r9, -856(r30) | addi r8, r30, -864 | lw r10, 0(r1) | addi r12, r21, 0
	addi r11, r22, 0 | or r19, r8, r2
	jal r15, __muldf3 | win 1
	addi r9, r23, 0 | addi r8, r30, -872 | lw r20, -864(r30) | lw r19, 0(r19)
	or r21, r8, r2
	jal r15, __floatsidf | win 1
	lui r9, 1043968 | lw r22, -872(r30) | addi r8, r30, -880 | lw r21, 0(r21)
	addi r10, r21, 0 | or r23, r8, r2 | addi r11, r9, 0 | lui r9, 261731
	addi r12, r9, -446 | addi r9, r22, 0
	jal r15, __muldf3 | win 1
	lw r9, -880(r30) | addi r8, r30, -888 | lw r10, 0(r23) | addi r12, r19, 0
	or r23, r8, r2 | addi r11, r20, 0
	jal r15, __adddf3 | win 1
	lui r9, 219028 | addi r8, r30, -896 | addi r10, r21, 0 | lw r20, -888(r30)
	addi r11, r9, -906 | lui r9, 253604 | lw r19, 0(r23) | or r23, r8, r2
	addi r12, r9, -1553 | addi r9, r22, 0
	jal r15, __muldf3 | win 1
	addi r8, r30, -904 | lw r10, 0(r23) | addi r12, r19, 0 | addi r11, r20, 0
	or r21, r8, r2 | lw r9, -896(r30)
	jal r15, __adddf3 | win 1
	lw r19, -904(r30) | lw r10, 0(r21)
.LBB22_42:
	addi r9, r0, 4 | addi r8, r30, -920 | addi r11, r18, 0 | addi r12, r17, 0
	or r20, r8, r9 | addi r9, r19, 0
	jal r15, __muldf3 | win 1
	lw r20, 0(r20) | lw r21, -920(r30)
	addi r9, r20, 0 | addi r8, r21, 0 | addi r10, r21, 0 | addi r11, r20, 0
	jal r15, __unorddf2 | win 1
	addi r9, r0, 0
	bne r8, r9, .LBB22_53
# %bb.43:
	lui r8, 1044388 | addi r9, r20, 0
	addi r10, r8, -1553 | lui r8, 264291
	addi r11, r8, -446 | addi r8, r21, 0
	jal r15, __gtdf2 | win 1
	addi r9, r0, 1
	blt r8, r9, .LBB22_45
# %bb.44:
	auipc_hi r8, errno | addi r9, r0, 34 | addi r21, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 524032
	addi r20, r8, 0
	jal r0, .LBB22_53
.LBB22_45:
	lui r8, 873171 | addi r9, r20, 0
	addi r10, r8, 81 | lui r8, 788597
	addi r11, r8, -1776 | addi r8, r21, 0
	jal r15, __ltdf2 | win 1
	addi r9, r0, -1
	blt r9, r8, .LBB22_47
# %bb.46:
	auipc_hi r8, errno | addi r9, r0, 34 | addi r21, r0, 0
	addi_lo r8, r8, errno | addi r20, r21, 0
	sw r9, 0(r8)
	jal r0, .LBB22_53
.LBB22_63:
	addi r8, r0, -1
	blt r8, r20, .LBB22_64
	jal r0, .LBB22_62
.LBB22_64:
	or r8, r19, r20 | addi r9, r0, 0
	bne r8, r9, .LBB22_66
	jal r0, .LBB22_65
.LBB22_66:
	lui r9, 275712 | addi r21, r0, 0 | addi r1, r0, 4 | addi r8, r30, -56
	addi r11, r21, 0 | or r22, r8, r1 | addi r10, r20, 0 | addi r12, r9, 0
	addi r9, r19, 0
	jal r15, __muldf3 | win 1
	lw r9, -56(r30) | pcmp.i p1, r3, 0, eq | addi r11, r0, 2047 | lw r8, 0(r22) | pcmp.i p2, r3, 0, eq | addi r10, r0, 20
	psel r9, r9, r19, p1 | psel r8, r8, r20, p2
	srl r10, r8, r10
	and r4, r10, r11 | sub r11, r9, r21 | lui r10, 256
	sltu r11, r0, r11 | addi r10, r10, -1
	and r8, r8, r10
	add r8, r8, r11 | addi r11, r0, -1
	add r9, r9, r11 | addi r11, r0, 1
	add r19, r9, r11
	sub r9, r19, r21
	sltiu r9, r9, 1
	add r8, r8, r9 | lui r9, 261632
	add r8, r8, r10 | addi r20, r9, 0
	add r22, r8, r20 | lui r8, 419828
	addi r9, r22, 0 | addi r10, r8, -1075 | lui r8, 261994
	addi r11, r8, 158 | addi r8, r19, 0
	jal r15, __gtdf2 | win 1
	addi r23, r8, 0 | addi r8, r30, -64 | addi r9, r19, 0 | addi r11, r21, 0
	or r5, r8, r1 | addi r12, r20, 0 | addi r10, r22, 0 | slt r2, r21, r23
	jal r15, __muldf3 | win 1
	lw r8, 0(r5) | lw r9, -64(r30) | pcmp.i p4, r23, 1, lt | addi r11, r0, -1077 | pcmp.i p5, r3, 0, eq
	psel r9, r9, r19, !p4 | pcmp.i p3, r23, 1, lt
	psel r10, r8, r22, !p3 | addi r8, r0, -1023
	psel r8, r11, r8, p5 | lui r11, 786176
	addi r12, r11, 0 | addi r11, r21, 0 | add r3, r8, r4 | addi r8, r30, -72
	or r19, r8, r1
	jal r15, __adddf3 | win 1
	lw r20, -72(r30) | lui r9, 262144 | addi r8, r30, -80 | addi r11, r21, 0
	or r22, r8, r1 | lw r19, 0(r19) | addi r12, r9, 0 | addi r9, r20, 0
	addi r10, r19, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -88 | addi r9, r20, 0 | lw r11, -80(r30) | lw r12, 0(r22)
	or r22, r8, r1 | addi r10, r19, 0
	jal r15, __divdf3 | win 1
	lw r20, -88(r30) | lw r19, 0(r22) | addi r8, r30, -96
	addi r9, r20, 0 | addi r11, r20, 0 | addi r12, r19, 0 | or r22, r8, r1
	addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r9, 364722 | lw r23, -96(r30) | lw r22, 0(r22) | addi r8, r30, -104
	addi r11, r9, 356 | lui r9, 260708 | or r4, r8, r1 | addi r10, r22, 0
	addi r12, r9, 712 | addi r9, r23, 0
	jal r15, __muldf3 | win 1
	lui r11, 99864 | lui r12, 260742 | lw r9, -104(r30) | addi r8, r30, -112
	addi r11, r11, 1560 | addi r12, r12, 390 | lw r10, 0(r4) | or r4, r8, r1
	jal r15, __adddf3 | win 1
	addi r11, r23, 0 | addi r12, r22, 0 | lw r9, -112(r30) | addi r8, r30, -120
	lw r10, 0(r4) | or r4, r8, r1
	jal r15, __muldf3 | win 1
	lui r11, 772635 | lui r12, 260783 | lw r9, -120(r30) | addi r8, r30, -128
	addi r11, r11, -216 | addi r12, r12, 646 | lw r10, 0(r4) | or r4, r8, r1
	jal r15, __adddf3 | win 1
	addi r11, r23, 0 | addi r12, r22, 0 | lw r9, -128(r30) | addi r8, r30, -136
	lw r10, 0(r4) | or r4, r8, r1
	jal r15, __muldf3 | win 1
	lui r11, 123362 | lui r12, 260834 | lw r9, -136(r30) | addi r8, r30, -144
	addi r11, r11, -482 | addi r12, r12, -482 | lw r10, 0(r4) | or r4, r8, r1
	jal r15, __adddf3 | win 1
	addi r11, r23, 0 | addi r12, r22, 0 | lw r9, -144(r30) | addi r8, r30, -152
	lw r10, 0(r4) | or r4, r8, r1
	jal r15, __muldf3 | win 1
	lui r11, 69905 | lui r12, 260881 | lw r9, -152(r30) | addi r8, r30, -160
	addi r11, r11, 273 | addi r12, r12, 273 | lw r10, 0(r4) | or r4, r8, r1
	jal r15, __adddf3 | win 1
	addi r11, r23, 0 | addi r12, r22, 0 | lw r9, -160(r30) | addi r8, r30, -168
	lw r10, 0(r4) | or r4, r8, r1
	jal r15, __muldf3 | win 1
	lui r11, 80660 | lui r12, 260923 | lw r9, -168(r30) | addi r8, r30, -176
	addi r11, r11, -1260 | addi r12, r12, 315 | lw r10, 0(r4) | or r4, r8, r1
	jal r15, __adddf3 | win 1
	addi r11, r23, 0 | lw r9, -176(r30) | addi r12, r22, 0 | addi r8, r30, -184
	lw r10, 0(r4) | or r4, r8, r1
	jal r15, __muldf3 | win 1
	lui r11, 476625 | lw r9, -184(r30) | lui r12, 260980 | addi r8, r30, -192
	addi r11, r11, 1862 | addi r12, r12, 1489 | lw r10, 0(r4) | or r4, r8, r1
	jal r15, __adddf3 | win 1
	lw r9, -192(r30) | addi r11, r23, 0 | addi r12, r22, 0 | addi r8, r30, -200
	lw r10, 0(r4) | or r4, r8, r1
	jal r15, __muldf3 | win 1
	lw r9, -200(r30) | lui r11, 116508 | lui r12, 261063 | addi r8, r30, -208
	addi r11, r11, 1820 | addi r12, r12, 455 | lw r10, 0(r4) | or r4, r8, r1
	jal r15, __adddf3 | win 1
	lw r9, -208(r30) | addi r11, r23, 0 | addi r8, r30, -216 | addi r12, r22, 0
	lw r10, 0(r4) | or r4, r8, r1
	jal r15, __muldf3 | win 1
	lw r9, -216(r30) | lui r11, 599186 | addi r8, r30, -224 | lui r12, 261157
	addi r11, r11, 1170 | addi r12, r12, -1756 | lw r10, 0(r4) | or r4, r8, r1
	jal r15, __adddf3 | win 1
	lw r9, -224(r30) | addi r8, r30, -232 | addi r11, r23, 0 | addi r12, r22, 0
	lw r10, 0(r4) | or r4, r8, r1
	jal r15, __muldf3 | win 1
	lw r9, -232(r30) | addi r8, r30, -240 | lui r11, 629146 | lui r12, 261274
	addi r11, r11, -1638 | addi r12, r12, -1639 | lw r10, 0(r4) | or r4, r8, r1
	jal r15, __adddf3 | win 1
	lw r9, -240(r30) | addi r8, r30, -248 | addi r11, r23, 0 | addi r12, r22, 0
	lw r10, 0(r4) | or r4, r8, r1
	jal r15, __muldf3 | win 1
	lw r9, -248(r30) | addi r8, r30, -256 | lui r11, 349525 | lui r12, 261461
	addi r11, r11, 1365 | lw r10, 0(r4) | or r4, r8, r1 | addi r12, r12, 1365
	jal r15, __adddf3 | win 1
	lw r9, -256(r30) | addi r8, r30, -264 | addi r11, r23, 0 | add r23, r3, r2
	lw r10, 0(r4) | or r4, r8, r1 | addi r12, r22, 0
	jal r15, __muldf3 | win 1
	lw r9, -264(r30) | addi r8, r30, -272 | lui r11, 261888 | lw r10, 0(r4)
	or r22, r8, r1 | addi r12, r11, 0 | addi r11, r21, 0
	jal r15, __adddf3 | win 1
	addi r9, r20, 0 | addi r8, r30, -280 | lw r21, 0(r22) | lw r22, -272(r30)
	or r2, r8, r1 | addi r10, r19, 0 | addi r11, r20, 0 | addi r12, r19, 0
	jal r15, __adddf3 | win 1
	lw r9, -280(r30) | addi r8, r30, -288 | lw r10, 0(r2) | addi r11, r22, 0
	or r19, r8, r1 | addi r12, r21, 0
	jal r15, __muldf3 | win 1
	addi r9, r23, 0 | addi r8, r30, -296 | lw r19, 0(r19) | lw r20, -288(r30)
	or r21, r8, r1
	jal r15, __floatsidf | win 1
	lui r9, 1043968 | lw r22, -296(r30) | addi r8, r30, -304 | lw r21, 0(r21)
	or r23, r8, r1 | addi r11, r9, 0 | lui r9, 261731 | addi r10, r21, 0
	addi r12, r9, -446 | addi r9, r22, 0
	jal r15, __muldf3 | win 1
	addi r8, r30, -312 | lw r9, -304(r30) | lw r10, 0(r23) | addi r11, r20, 0
	or r23, r8, r1 | addi r12, r19, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -320 | lui r9, 219028 | lw r19, 0(r23) | lw r20, -312(r30)
	or r23, r8, r1 | addi r11, r9, -906 | lui r9, 253604 | addi r10, r21, 0
	addi r12, r9, -1553 | addi r9, r22, 0
	jal r15, __muldf3 | win 1
	addi r8, r30, -328 | lw r10, 0(r23) | lw r9, -320(r30) | addi r11, r20, 0
	or r21, r8, r1 | addi r12, r19, 0
	jal r15, __adddf3 | win 1
	lw r20, 0(r21) | lw r19, -328(r30)
.LBB22_67:
	addi r9, r0, 4 | addi r8, r30, -344 | addi r10, r20, 0 | addi r11, r18, 0
	or r21, r8, r9 | addi r9, r19, 0 | addi r12, r17, 0
	jal r15, __muldf3 | win 1
	lw r22, 0(r21) | lw r21, -344(r30)
	addi r9, r22, 0 | addi r8, r21, 0 | addi r10, r21, 0 | addi r11, r22, 0
	jal r15, __unorddf2 | win 1
	addi r9, r0, 0
	bne r8, r9, .LBB22_78
# %bb.68:
	lui r8, 1044388 | addi r9, r22, 0
	addi r10, r8, -1553 | lui r8, 264291
	addi r11, r8, -446 | addi r8, r21, 0
	jal r15, __gtdf2 | win 1
	addi r9, r0, 1
	blt r8, r9, .LBB22_70
# %bb.69:
	auipc_hi r8, errno | addi r9, r0, 34 | addi r21, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 524032
	addi r22, r8, 0
	jal r0, .LBB22_78
.LBB22_70:
	lui r8, 873171 | addi r9, r22, 0
	addi r10, r8, 81 | lui r8, 788597
	addi r11, r8, -1776 | addi r8, r21, 0
	jal r15, __ltdf2 | win 1
	addi r9, r0, -1
	blt r9, r8, .LBB22_72
# %bb.71:
	auipc_hi r8, errno | addi r9, r0, 34
	addi_lo r8, r8, errno
	sw r9, 0(r8)
	jal r0, .LBB22_29
.LBB22_47:
	lui r9, 414392 | addi r8, r30, -928 | addi r2, r0, 4 | addi r18, r0, 0
	or r17, r8, r2 | addi r11, r9, 766 | lui r9, 262001 | addi r10, r20, 0
	addi r12, r9, 1351 | addi r9, r21, 0
	jal r15, __muldf3 | win 1
	lw r17, 0(r17) | lw r22, -928(r30) | addi r11, r18, 0 | addi r10, r18, 0
	addi r9, r17, 0 | addi r8, r22, 0
	jal r15, __gedf2 | win 1
	lui r9, 261632 | addi r11, r18, 0 | pcmp.i p1, r8, 0, lt | addi r8, r30, -936 | addi r10, r17, 0
	or r23, r8, r2 | addi r19, r9, 0 | lui r9, 785920
	addi r9, r9, 0
	psel r12, r9, r19, p1 | addi r9, r22, 0
	jal r15, __adddf3 | win 1
	lw r8, -936(r30) | lw r9, 0(r23)
	jal r15, __fixdfsi | win 1
	addi r17, r8, 0 | addi r8, r30, -944
	addi r9, r17, 0 | or r22, r8, r2
	jal r15, __floatsidf | win 1
	lui r9, 1043968 | lw r23, -944(r30) | addi r8, r30, -960 | lw r22, 0(r22)
	addi r11, r9, 0 | lui r9, 786019 | or r1, r8, r2 | addi r10, r22, 0
	addi r12, r9, -446 | addi r9, r23, 0
	jal r15, __muldf3 | win 1
	addi r9, r21, 0 | lw r11, -960(r30) | addi r8, r30, -968 | lw r12, 0(r1)
	or r1, r8, r2 | addi r10, r20, 0
	jal r15, __adddf3 | win 1
	lui r9, 219028 | lw r21, -968(r30) | addi r8, r30, -952 | lw r20, 0(r1)
	addi r11, r9, -906 | lui r9, 777892 | or r1, r8, r2 | addi r10, r22, 0
	addi r12, r9, -1553 | addi r9, r23, 0
	jal r15, __muldf3 | win 1
	addi r9, r21, 0 | lw r11, -952(r30) | addi r8, r30, -976 | lw r12, 0(r1)
	or r22, r8, r2 | addi r10, r20, 0
	jal r15, __adddf3 | win 1
	lui r9, 982926 | lw r21, -976(r30) | addi r8, r30, -984 | lw r20, 0(r22)
	addi r11, r9, -1896 | or r22, r8, r2 | lui r9, 254495 | addi r10, r20, 0
	addi r12, r9, -296 | addi r9, r21, 0
	jal r15, __muldf3 | win 1
	lui r11, 425812 | addi r8, r30, -992 | lui r12, 255406 | lw r9, -984(r30)
	addi r11, r11, 1252 | addi r12, r12, 1605 | lw r10, 0(r22) | or r22, r8, r2
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -1000 | addi r12, r20, 0 | lw r9, -992(r30)
	lw r10, 0(r22) | or r22, r8, r2
	jal r15, __muldf3 | win 1
	lui r11, 751498 | addi r8, r30, -1008 | lui r12, 256296 | lw r9, -1000(r30)
	addi r11, r11, -164 | addi r12, r12, -433 | lw r10, 0(r22) | or r22, r8, r2
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -1016 | addi r12, r20, 0 | lw r9, -1008(r30)
	lw r10, 0(r22) | or r22, r8, r2
	jal r15, __muldf3 | win 1
	lui r11, 677228 | addi r8, r30, -1024 | lui r12, 257138 | lw r9, -1016(r30)
	addi r11, r11, 1844 | addi r12, r12, -541 | lw r10, 0(r22) | or r22, r8, r2
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -1032 | addi r12, r20, 0 | lw r9, -1024(r30)
	lw r10, 0(r22) | or r22, r8, r2
	jal r15, __muldf3 | win 1
	lui r11, 106522 | addi r8, r30, -1040 | lw r9, -1032(r30) | lw r10, 0(r22)
	addi r22, r11, 26 | lui r11, 257952 | or r23, r8, r2
	addi r12, r11, 416 | addi r11, r22, 0
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -1048 | addi r12, r20, 0 | lw r9, -1040(r30)
	lw r10, 0(r23) | or r23, r8, r2
	jal r15, __muldf3 | win 1
	lui r11, 258720 | addi r8, r30, -1056 | lw r9, -1048(r30) | lw r10, 0(r23)
	addi r12, r11, 416 | addi r11, r22, 0 | or r23, r8, r2
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -1064 | addi r12, r20, 0 | lw r9, -1056(r30)
	or r22, r8, r2 | lw r10, 0(r23)
	jal r15, __muldf3 | win 1
	lui r11, 93207 | addi r8, r30, -1072 | lui r12, 259436 | lw r9, -1064(r30)
	addi r11, r11, -1001 | addi r12, r12, 364 | lw r10, 0(r22) | or r22, r8, r2
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -1080 | addi r12, r20, 0 | lw r9, -1072(r30)
	lw r10, 0(r22) | or r22, r8, r2
	jal r15, __muldf3 | win 1
	lui r11, 69905 | addi r8, r30, -1088 | lui r12, 260113 | lw r9, -1080(r30)
	addi r11, r11, 273 | lw r10, 0(r22) | or r22, r8, r2 | addi r12, r12, 273
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -1096 | lw r9, -1088(r30) | lw r10, 0(r22)
	or r22, r8, r2 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 349525 | addi r8, r30, -1104 | lw r9, -1096(r30) | lw r10, 0(r22)
	addi r22, r11, 1365 | lui r11, 260693 | or r23, r8, r2
	addi r12, r11, 1365 | addi r11, r22, 0
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -1112 | lw r9, -1104(r30) | lw r10, 0(r23)
	or r23, r8, r2 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 261205 | addi r8, r30, -1120 | lw r9, -1112(r30) | lw r10, 0(r23)
	or r23, r8, r2 | addi r12, r11, 1365 | addi r11, r22, 0
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -1128 | lw r9, -1120(r30) | lw r10, 0(r23)
	or r22, r8, r2 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	addi r11, r18, 0 | addi r8, r30, -1136 | lw r9, -1128(r30) | lw r10, 0(r22)
	or r22, r8, r2 | addi r12, r19, 0
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -1144 | lw r9, -1136(r30) | lw r10, 0(r22)
	or r19, r8, r2 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 261888 | addi r8, r30, -1152 | lw r9, -1144(r30) | lw r10, 0(r19)
	addi r19, r11, 0 | addi r11, r18, 0 | or r22, r8, r2
	addi r12, r19, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -1160 | addi r11, r21, 0 | lw r9, -1152(r30) | lw r10, 0(r22)
	or r22, r8, r2 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	addi r8, r30, -1168 | addi r11, r18, 0 | lw r9, -1160(r30) | lw r10, 0(r22)
	or r20, r8, r2 | addi r12, r19, 0
	jal r15, __adddf3 | win 1
	addi r8, r0, 1022 | addi r11, r0, 2045 | lw r9, -1168(r30) | lw r10, 0(r20)
	add r8, r17, r8
	bltu r11, r8, .LBB22_49
# %bb.48:
	addi r8, r0, 20 | lui r11, 261888
	sll r8, r17, r8 | addi r11, r11, 0
	add r12, r8, r11 | addi r11, r0, 4 | addi r8, r30, -1200
	or r17, r8, r11 | addi r11, r0, 0
	jal r15, __muldf3 | win 1
	lw r20, 0(r17) | lw r21, -1200(r30)
	jal r0, .LBB22_53
.LBB22_36:
	addi r8, r0, -1
	blt r8, r10, .LBB22_42
.LBB22_37:
	auipc_hi r8, errno | addi r9, r0, 33 | addi r19, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 524160
	addi r10, r8, 0
	jal r0, .LBB22_42
.LBB22_72:
	lui r9, 414392 | addi r8, r30, -352 | addi r1, r0, 4 | addi r18, r0, 0
	or r17, r8, r1 | addi r11, r9, 766 | lui r9, 262001 | addi r10, r22, 0
	addi r12, r9, 1351 | addi r9, r21, 0
	jal r15, __muldf3 | win 1
	lw r17, 0(r17) | lw r20, -352(r30) | addi r11, r18, 0 | addi r10, r18, 0
	addi r9, r17, 0 | addi r8, r20, 0
	jal r15, __gedf2 | win 1
	lui r9, 261632 | addi r11, r18, 0 | pcmp.i p1, r8, 0, lt | addi r8, r30, -360 | addi r10, r17, 0
	or r23, r8, r1 | addi r19, r9, 0 | lui r9, 785920
	addi r9, r9, 0
	psel r12, r9, r19, p1 | addi r9, r20, 0
	jal r15, __adddf3 | win 1
	lw r8, -360(r30) | lw r9, 0(r23)
	jal r15, __fixdfsi | win 1
	addi r17, r8, 0 | addi r8, r30, -368
	addi r9, r17, 0 | or r20, r8, r1
	jal r15, __floatsidf | win 1
	lui r9, 1043968 | lw r23, -368(r30) | addi r8, r30, -384 | lw r20, 0(r20)
	addi r11, r9, 0 | lui r9, 786019 | or r2, r8, r1 | addi r10, r20, 0
	addi r12, r9, -446 | addi r9, r23, 0
	jal r15, __muldf3 | win 1
	addi r9, r21, 0 | lw r11, -384(r30) | addi r8, r30, -392 | lw r12, 0(r2)
	or r2, r8, r1 | addi r10, r22, 0
	jal r15, __adddf3 | win 1
	lui r9, 219028 | lw r22, -392(r30) | addi r8, r30, -376 | lw r21, 0(r2)
	addi r11, r9, -906 | lui r9, 777892 | or r2, r8, r1 | addi r10, r20, 0
	addi r12, r9, -1553 | addi r9, r23, 0
	jal r15, __muldf3 | win 1
	addi r9, r22, 0 | lw r11, -376(r30) | addi r8, r30, -400 | lw r12, 0(r2)
	or r20, r8, r1 | addi r10, r21, 0
	jal r15, __adddf3 | win 1
	lui r9, 982926 | lw r21, -400(r30) | addi r8, r30, -408 | lw r20, 0(r20)
	addi r11, r9, -1896 | or r22, r8, r1 | lui r9, 254495 | addi r10, r20, 0
	addi r12, r9, -296 | addi r9, r21, 0
	jal r15, __muldf3 | win 1
	lui r11, 425812 | addi r8, r30, -416 | lui r12, 255406 | lw r9, -408(r30)
	addi r11, r11, 1252 | addi r12, r12, 1605 | lw r10, 0(r22) | or r22, r8, r1
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -424 | addi r12, r20, 0 | lw r9, -416(r30)
	lw r10, 0(r22) | or r22, r8, r1
	jal r15, __muldf3 | win 1
	lui r11, 751498 | addi r8, r30, -432 | lui r12, 256296 | lw r9, -424(r30)
	addi r11, r11, -164 | addi r12, r12, -433 | lw r10, 0(r22) | or r22, r8, r1
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -440 | addi r12, r20, 0 | lw r9, -432(r30)
	lw r10, 0(r22) | or r22, r8, r1
	jal r15, __muldf3 | win 1
	lui r11, 677228 | addi r8, r30, -448 | lui r12, 257138 | lw r9, -440(r30)
	addi r11, r11, 1844 | addi r12, r12, -541 | lw r10, 0(r22) | or r22, r8, r1
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -456 | addi r12, r20, 0 | lw r9, -448(r30)
	lw r10, 0(r22) | or r22, r8, r1
	jal r15, __muldf3 | win 1
	lui r11, 106522 | addi r8, r30, -464 | lw r9, -456(r30) | lw r10, 0(r22)
	addi r22, r11, 26 | lui r11, 257952 | or r23, r8, r1
	addi r12, r11, 416 | addi r11, r22, 0
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -472 | addi r12, r20, 0 | lw r9, -464(r30)
	lw r10, 0(r23) | or r23, r8, r1
	jal r15, __muldf3 | win 1
	lui r11, 258720 | addi r8, r30, -480 | lw r9, -472(r30) | lw r10, 0(r23)
	addi r12, r11, 416 | addi r11, r22, 0 | or r23, r8, r1
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -488 | addi r12, r20, 0 | lw r9, -480(r30)
	or r22, r8, r1 | lw r10, 0(r23)
	jal r15, __muldf3 | win 1
	lui r11, 93207 | addi r8, r30, -496 | lui r12, 259436 | lw r9, -488(r30)
	addi r11, r11, -1001 | addi r12, r12, 364 | lw r10, 0(r22) | or r22, r8, r1
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -504 | addi r12, r20, 0 | lw r9, -496(r30)
	lw r10, 0(r22) | or r22, r8, r1
	jal r15, __muldf3 | win 1
	lui r11, 69905 | addi r8, r30, -512 | lui r12, 260113 | lw r9, -504(r30)
	addi r11, r11, 273 | lw r10, 0(r22) | or r22, r8, r1 | addi r12, r12, 273
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -520 | lw r9, -512(r30) | lw r10, 0(r22)
	or r22, r8, r1 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 349525 | addi r8, r30, -528 | lw r9, -520(r30) | lw r10, 0(r22)
	addi r22, r11, 1365 | lui r11, 260693 | or r23, r8, r1
	addi r12, r11, 1365 | addi r11, r22, 0
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -536 | lw r9, -528(r30) | lw r10, 0(r23)
	or r23, r8, r1 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 261205 | addi r8, r30, -544 | lw r9, -536(r30) | lw r10, 0(r23)
	or r23, r8, r1 | addi r12, r11, 1365 | addi r11, r22, 0
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -552 | lw r9, -544(r30) | lw r10, 0(r23)
	or r22, r8, r1 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	addi r11, r18, 0 | addi r8, r30, -560 | lw r9, -552(r30) | lw r10, 0(r22)
	or r22, r8, r1 | addi r12, r19, 0
	jal r15, __adddf3 | win 1
	addi r11, r21, 0 | addi r8, r30, -568 | lw r9, -560(r30) | lw r10, 0(r22)
	or r19, r8, r1 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 261888 | addi r8, r30, -576 | lw r9, -568(r30) | lw r10, 0(r19)
	addi r19, r11, 0 | addi r11, r18, 0 | or r22, r8, r1
	addi r12, r19, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -584 | addi r11, r21, 0 | lw r9, -576(r30) | lw r10, 0(r22)
	or r22, r8, r1 | addi r12, r20, 0
	jal r15, __muldf3 | win 1
	addi r8, r30, -592 | addi r11, r18, 0 | lw r9, -584(r30) | lw r10, 0(r22)
	or r20, r8, r1 | addi r12, r19, 0
	jal r15, __adddf3 | win 1
	addi r8, r0, 1022 | addi r11, r0, 2045 | lw r9, -592(r30) | lw r10, 0(r20)
	add r8, r17, r8
	bltu r11, r8, .LBB22_74
# %bb.73:
	addi r8, r0, 20 | lui r11, 261888
	sll r8, r17, r8 | addi r11, r11, 0
	add r12, r8, r11 | addi r11, r0, 4 | addi r8, r30, -624
	or r17, r8, r11 | addi r11, r0, 0
	jal r15, __muldf3 | win 1
	lw r22, 0(r17) | lw r21, -624(r30)
	jal r0, .LBB22_78
.LBB22_61:
	addi r8, r0, -1
	blt r8, r20, .LBB22_67
.LBB22_62:
	auipc_hi r8, errno | addi r9, r0, 33 | addi r19, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 524160
	addi r20, r8, 0
	jal r0, .LBB22_67
.LBB22_49:
	addi r8, r0, 1024
	blt r17, r8, .LBB22_51
# %bb.50:
	addi r11, r0, 4 | addi r8, r30, -1192
	or r17, r8, r11 | lui r11, 524032
	addi r12, r11, 0 | addi r11, r0, 0
	jal r15, __muldf3 | win 1
	lw r20, 0(r17) | lw r21, -1192(r30)
	jal r0, .LBB22_53
.LBB22_40:
	auipc_hi r8, errno | addi r9, r0, 34 | addi r19, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 1048320
	addi r10, r8, 0
	jal r0, .LBB22_42
.LBB22_74:
	addi r8, r0, 1024
	blt r17, r8, .LBB22_76
# %bb.75:
	addi r11, r0, 4 | addi r8, r30, -616
	or r17, r8, r11 | lui r11, 524032
	addi r12, r11, 0 | addi r11, r0, 0
	jal r15, __muldf3 | win 1
	lw r22, 0(r17) | lw r21, -616(r30)
	jal r0, .LBB22_78
.LBB22_65:
	auipc_hi r8, errno | addi r9, r0, 34 | addi r19, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 1048320
	addi r20, r8, 0
	jal r0, .LBB22_67
.LBB22_51:
	addi r21, r0, 0 | addi r8, r0, -1074
	addi r20, r21, 0
	bltu r17, r8, .LBB22_53
# %bb.52:
	addi r8, r30, -1176 | lui r11, 256 | addi r18, r0, 0 | addi r19, r0, 4
	or r20, r8, r19 | addi r12, r11, 0 | addi r11, r18, 0
	jal r15, __muldf3 | win 1
	addi r8, r0, 20 | lui r11, 523520 | lw r10, 0(r20) | lw r9, -1176(r30)
	sll r8, r17, r8 | addi r11, r11, 0
	add r12, r8, r11 | addi r8, r30, -1184 | addi r11, r18, 0
	or r17, r8, r19
	jal r15, __muldf3 | win 1
	lw r20, 0(r17) | lw r21, -1184(r30)
.LBB22_53:
	lui r8, 524288 | pcmp.i p1, r6, 0, eq
	addi r8, r8, 0
	xor r8, r20, r8
	psel r22, r20, r8, p1 | jal r0, .LBB22_78
.LBB22_76:
	addi r21, r0, 0 | addi r8, r0, -1074
	addi r22, r21, 0
	bltu r17, r8, .LBB22_78
# %bb.77:
	addi r8, r30, -600 | lui r11, 256 | addi r18, r0, 0 | addi r19, r0, 4
	or r20, r8, r19 | addi r12, r11, 0 | addi r11, r18, 0
	jal r15, __muldf3 | win 1
	addi r8, r0, 20 | lui r11, 523520 | lw r10, 0(r20) | lw r9, -600(r30)
	sll r8, r17, r8 | addi r11, r11, 0
	add r12, r8, r11 | addi r8, r30, -608 | addi r11, r18, 0
	or r17, r8, r19
	jal r15, __muldf3 | win 1
	lw r22, 0(r17) | lw r21, -608(r30)
.LBB22_78:
	sw r21, 0(r16) | sw r22, 4(r16)
	lw r7, -28(r30) | lw r6, -24(r30)
	lw r5, -20(r30) | lw r4, -16(r30)
	lw r3, -12(r30) | lw r2, -8(r30)
	lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.Lfunc_end22:
	.size	pow, .Lfunc_end22-pow
                                        # -- End function
	.globl	powf                            # -- Begin function powf
	.p2align	2
	.type	powf,@function
powf:                                   # @powf
# %bb.0:
	win 1
	.globl powf$win
powf$win:
	addi r8, r30, -24 | addi r16, r25, 0 | addi r9, r24, 0 | addi r19, r0, 4
	or r17, r8, r19 | addi r14, r30, -32
	jal r15, __extendsfdf2 | win 1
	addi r8, r30, -16 | lw r18, -24(r30) | addi r9, r16, 0 | lw r17, 0(r17)
	or r20, r8, r19
	jal r15, __extendsfdf2 | win 1
	addi r8, r30, -8 | addi r9, r18, 0 | lw r12, 0(r20) | lw r11, -16(r30)
	or r16, r8, r19 | addi r10, r17, 0
	jal r15, pow | win 1
	lw r8, -8(r30) | lw r9, 0(r16)
	jal r15, __truncdfsf2 | win 1
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end23:
	.size	powf, .Lfunc_end23-powf
                                        # -- End function
	.globl	sin                             # -- Begin function sin
	.p2align	2
	.type	sin,@function
sin:                                    # @sin
# %bb.0:
	win 1
	.globl sin$win
sin$win:
	addi r21, r26, 0 | addi r8, r0, -1 | lui r9, 524032 | addi r14, r30, -384
	xor r8, r21, r8 | addi r9, r9, 0 | sw r1, -4(r30) | sw r2, -8(r30)
	and r8, r8, r9 | addi r9, r0, 0 | sw r3, -12(r30) | sw r4, -16(r30)
	sw r5, -20(r30) | sw r6, -24(r30) | addi r22, r25, 0
	bne r8, r9, .LBB24_2
# %bb.1:
	auipc_hi r8, errno | addi r9, r0, 33 | addi r22, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 524160
	addi r21, r8, 0
	jal r0, .LBB24_12
.LBB24_2:
	lui r8, 524288 | addi r9, r0, 0
	addi r8, r8, -1
	and r8, r21, r8
	or r8, r22, r8
	beq r8, r9, .LBB24_12
# %bb.3:
	addi r9, r21, 0 | addi r8, r22, 0 | addi r16, r0, 0 | addi r4, r24, 0
	addi r10, r16, 0 | addi r11, r16, 0
	jal r15, __ltdf2 | win 1
	lui r9, 524288 | pcmp.i p1, r8, 0, lt | lui r8, 266984 | addi r10, r16, 0
	addi r9, r9, 0 | addi r11, r8, 1152 | addi r8, r22, 0
	xor r9, r21, r9
	psel r9, r9, r21, p1 | jalwp r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB24_5
# %bb.4:
	addi r9, r0, 4 | addi r8, r30, -32 | addi r10, r21, 0
	or r16, r8, r9 | lui r9, 345155
	addi r11, r9, -744 | lui r9, 262546
	addi r12, r9, 507 | addi r9, r22, 0
	jal r15, fmod | win 1
	lw r21, 0(r16) | lw r22, -32(r30)
.LBB24_5:
	lui r9, 449693 | addi r8, r30, -40 | addi r5, r0, 4 | addi r10, r21, 0
	or r16, r8, r5 | addi r11, r9, -1917 | lui r9, 261702
	addi r12, r9, -208 | addi r9, r22, 0
	jal r15, __muldf3 | win 1
	lw r19, -40(r30) | lw r17, 0(r16) | addi r16, r0, 0
	addi r9, r17, 0 | addi r8, r19, 0 | addi r11, r16, 0 | addi r10, r16, 0
	jal r15, __gedf2 | win 1
	lui r9, 261632 | addi r11, r16, 0 | lui r10, 785920 | pcmp.i p1, r8, 0, lt | addi r8, r30, -48
	addi r9, r9, 0 | or r20, r8, r5 | addi r18, r10, 0 | addi r10, r17, 0
	psel r12, r18, r9, p1 | addi r9, r19, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -56 | lw r9, -48(r30) | lw r10, 0(r20)
	or r17, r8, r5
	jal r15, __fixdfdi | win 1
	addi r8, r30, -64 | lw r10, 0(r17) | lw r17, -56(r30)
	addi r9, r17, 0 | or r19, r8, r5
	jal r15, __floatdidf | win 1
	lui r9, 345088 | lw r20, -64(r30) | addi r8, r30, -88 | lw r19, 0(r19)
	addi r11, r9, 0 | lui r9, 786322 | or r23, r8, r5 | addi r10, r19, 0
	addi r12, r9, 507 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	addi r9, r22, 0 | lw r11, -88(r30) | addi r8, r30, -96 | lw r12, 0(r23)
	or r23, r8, r5 | addi r10, r21, 0
	jal r15, __adddf3 | win 1
	lui r9, 108070 | lw r22, -96(r30) | addi r8, r30, -80 | lw r21, 0(r23)
	addi r11, r9, 817 | lui r9, 777483 | or r23, r8, r5 | addi r10, r19, 0
	addi r12, r9, 1121 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	addi r9, r22, 0 | lw r11, -80(r30) | addi r8, r30, -104 | lw r12, 0(r23)
	or r23, r8, r5 | addi r10, r21, 0
	jal r15, __adddf3 | win 1
	lui r9, 188471 | lw r22, -104(r30) | addi r8, r30, -72 | lw r21, 0(r23)
	addi r11, r9, 115 | lui r9, 768562 | or r23, r8, r5 | addi r10, r19, 0
	addi r12, r9, -1654 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	addi r9, r22, 0 | lw r11, -72(r30) | addi r8, r30, -112 | lw r12, 0(r23)
	or r19, r8, r5 | addi r10, r21, 0
	jal r15, __adddf3 | win 1
	lw r22, -112(r30) | addi r8, r30, -120 | lw r21, 0(r19)
	addi r9, r22, 0 | addi r11, r22, 0 | addi r12, r21, 0 | or r19, r8, r5
	addi r10, r21, 0
	jal r15, __muldf3 | win 1
	lui r9, 459531 | addi r8, r30, -128 | lw r20, -120(r30) | lw r19, 0(r19)
	addi r11, r9, -694 | lui r9, 249493 | or r23, r8, r5 | addi r10, r19, 0
	addi r12, r9, 711 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 947004 | addi r8, r30, -136 | lw r9, -128(r30) | lw r10, 0(r23)
	addi r1, r11, -2017 | lui r11, 775854 | or r23, r8, r5
	addi r12, r11, 2035 | addi r11, r1, 0
	jal r15, __adddf3 | win 1
	lw r11, -136(r30) | addi r8, r30, -144 | lw r12, 0(r23) | addi r9, r20, 0
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 80519 | lui r12, 253537 | addi r8, r30, -152 | lw r9, -144(r30)
	addi r11, r11, -759 | addi r12, r12, 582 | lw r10, 0(r23) | or r23, r8, r5
	jal r15, __adddf3 | win 1
	lw r11, -152(r30) | addi r8, r30, -160 | lw r12, 0(r23) | addi r9, r20, 0
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 425812 | lui r12, 779694 | addi r8, r30, -168 | lw r9, -160(r30)
	addi r11, r11, 1252 | addi r12, r12, 1605 | lw r10, 0(r23) | or r23, r8, r5
	jal r15, __adddf3 | win 1
	lw r11, -168(r30) | addi r8, r30, -176 | lw r12, 0(r23) | addi r9, r20, 0
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 677228 | lui r12, 257138 | addi r8, r30, -184 | lw r9, -176(r30)
	addi r11, r11, 1844 | addi r12, r12, -541 | lw r10, 0(r23) | or r23, r8, r5
	jal r15, __adddf3 | win 1
	lw r11, -184(r30) | addi r8, r30, -192 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 106522 | addi r8, r30, -200 | lw r9, -192(r30) | lw r10, 0(r23)
	addi r2, r11, 26 | lui r11, 783008 | or r23, r8, r5
	addi r12, r11, 416 | addi r11, r2, 0
	jal r15, __adddf3 | win 1
	lw r11, -200(r30) | addi r8, r30, -208 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 69905 | addi r8, r30, -216 | lui r12, 260113 | lw r9, -208(r30)
	addi r11, r11, 273 | addi r12, r12, 273 | lw r10, 0(r23) | or r23, r8, r5
	jal r15, __adddf3 | win 1
	lw r11, -216(r30) | addi r8, r30, -224 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 349525 | addi r8, r30, -232 | lw r9, -224(r30) | lw r10, 0(r23)
	addi r3, r11, 1365 | lui r11, 785493 | or r23, r8, r5
	addi r12, r11, 1365 | addi r11, r3, 0
	jal r15, __adddf3 | win 1
	lw r11, -232(r30) | addi r8, r30, -240 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 261888 | lw r9, -240(r30) | addi r8, r30, -248 | lw r10, 0(r23)
	addi r23, r11, 0 | addi r11, r16, 0 | or r6, r8, r5
	addi r12, r23, 0
	jal r15, __adddf3 | win 1
	lw r11, -248(r30) | addi r9, r22, 0 | addi r8, r30, -256 | lw r12, 0(r6)
	addi r10, r21, 0 | or r6, r8, r5
	jal r15, __muldf3 | win 1
	addi r11, r1, 0 | lui r9, 250542 | addi r8, r30, -264 | addi r10, r19, 0
	addi r12, r9, 2035 | addi r9, r20, 0 | lw r22, -256(r30) | lw r21, 0(r6)
	or r6, r8, r5
	jal r15, __muldf3 | win 1
	lui r11, 691208 | lui r12, 776852 | addi r8, r30, -272 | lw r10, 0(r6)
	addi r11, r11, -867 | addi r12, r12, -1676 | or r1, r8, r5 | lw r9, -264(r30)
	jal r15, __adddf3 | win 1
	lw r11, -272(r30) | addi r8, r30, -280 | addi r10, r19, 0 | lw r12, 0(r1)
	or r1, r8, r5 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 982926 | addi r8, r30, -288 | lui r12, 254495 | lw r10, 0(r1)
	addi r11, r11, -1896 | or r1, r8, r5 | addi r12, r12, -296 | lw r9, -280(r30)
	jal r15, __adddf3 | win 1
	addi r8, r30, -296 | lw r11, -288(r30) | addi r10, r19, 0 | lw r12, 0(r1)
	or r1, r8, r5 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 751498 | addi r8, r30, -304 | lw r10, 0(r1) | lui r12, 780584
	addi r11, r11, -164 | or r1, r8, r5 | addi r12, r12, -433 | lw r9, -296(r30)
	jal r15, __adddf3 | win 1
	addi r8, r30, -312 | addi r10, r19, 0 | lw r11, -304(r30) | addi r9, r20, 0
	lw r12, 0(r1) | or r1, r8, r5
	jal r15, __muldf3 | win 1
	addi r8, r30, -320 | lui r11, 257952 | lw r10, 0(r1) | lw r9, -312(r30)
	or r1, r8, r5 | addi r12, r11, 416 | addi r11, r2, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -328 | addi r10, r19, 0 | lw r11, -320(r30) | addi r9, r20, 0
	lw r12, 0(r1) | or r1, r8, r5
	jal r15, __muldf3 | win 1
	addi r8, r30, -336 | lw r10, 0(r1) | lui r11, 93207 | lui r12, 783724
	or r1, r8, r5 | addi r11, r11, -1001 | lw r9, -328(r30) | addi r12, r12, 364
	jal r15, __adddf3 | win 1
	addi r8, r30, -344 | addi r10, r19, 0 | addi r9, r20, 0 | lw r11, -336(r30)
	lw r12, 0(r1) | or r1, r8, r5
	jal r15, __muldf3 | win 1
	addi r8, r30, -352 | lw r10, 0(r1) | lui r11, 260693 | lw r9, -344(r30)
	or r1, r8, r5 | addi r12, r11, 1365 | addi r11, r3, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -360 | addi r10, r19, 0 | addi r9, r20, 0 | lw r11, -352(r30)
	lw r12, 0(r1) | or r1, r8, r5
	jal r15, __muldf3 | win 1
	addi r8, r30, -368 | lw r10, 0(r1) | lw r9, -360(r30) | addi r12, r18, 0
	addi r11, r16, 0 | or r1, r8, r5
	jal r15, __adddf3 | win 1
	addi r8, r30, -376 | addi r10, r19, 0 | addi r9, r20, 0 | lw r11, -368(r30)
	or r18, r8, r5 | lw r12, 0(r1)
	jal r15, __muldf3 | win 1
	lw r10, 0(r18) | addi r8, r30, -384 | lw r9, -376(r30) | addi r12, r23, 0
	or r18, r8, r5 | addi r11, r16, 0
	jal r15, __adddf3 | win 1
	addi r10, r0, 3 | lw r8, -384(r30) | lw r9, 0(r18)
	and r10, r17, r10
	beq r10, r16, .LBB24_6
# %bb.7:
	addi r11, r0, 2 | addi r24, r4, 0
	beq r10, r11, .LBB24_10
# %bb.8:
	addi r11, r0, 1
	bne r10, r11, .LBB24_11
# %bb.9:
	addi r22, r8, 0 | addi r21, r9, 0
	jal r0, .LBB24_12
.LBB24_10:
	lui r8, 524288
	addi r8, r8, 0
	xor r21, r21, r8
	jal r0, .LBB24_12
.LBB24_6:
	addi r24, r4, 0
	jal r0, .LBB24_12
.LBB24_11:
	lui r10, 524288 | addi r22, r8, 0
	addi r10, r10, 0
	xor r21, r9, r10
.LBB24_12:
	sw r22, 0(r24) | sw r21, 4(r24)
	lw r6, -24(r30) | lw r5, -20(r30)
	lw r4, -16(r30) | lw r3, -12(r30)
	lw r2, -8(r30) | lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.Lfunc_end24:
	.size	sin, .Lfunc_end24-sin
                                        # -- End function
	.globl	cos                             # -- Begin function cos
	.p2align	2
	.type	cos,@function
cos:                                    # @cos
# %bb.0:
	win 1
	.globl cos$win
cos$win:
	addi r19, r26, 0 | addi r8, r0, -1 | lui r9, 524032 | addi r14, r30, -384
	xor r8, r19, r8 | addi r9, r9, 0 | sw r1, -4(r30) | sw r2, -8(r30)
	and r8, r8, r9 | addi r9, r0, 0 | sw r3, -12(r30) | sw r4, -16(r30)
	sw r5, -20(r30) | sw r6, -24(r30) | addi r20, r25, 0
	bne r8, r9, .LBB25_2
# %bb.1:
	auipc_hi r8, errno | addi r9, r0, 33 | addi r21, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 524160
	addi r22, r8, 0
	jal r0, .LBB25_11
.LBB25_2:
	lui r8, 524288 | addi r21, r0, 0 | lui r9, 261888
	addi r8, r8, -1 | addi r22, r9, 0
	and r8, r19, r8
	or r8, r20, r8
	beq r8, r21, .LBB25_11
# %bb.3:
	addi r9, r19, 0 | addi r8, r20, 0 | addi r16, r0, 0 | addi r4, r24, 0
	addi r10, r16, 0 | addi r11, r16, 0
	jal r15, __ltdf2 | win 1
	lui r9, 524288 | pcmp.i p1, r8, 0, lt | lui r8, 266984 | addi r10, r16, 0
	addi r9, r9, 0 | addi r11, r8, 1152 | addi r8, r20, 0
	xor r9, r19, r9
	psel r9, r9, r19, p1 | jalwp r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB25_5
# %bb.4:
	addi r9, r0, 4 | addi r8, r30, -32 | addi r10, r19, 0
	or r16, r8, r9 | lui r9, 345155
	addi r11, r9, -744 | lui r9, 262546
	addi r12, r9, 507 | addi r9, r20, 0
	jal r15, fmod | win 1
	lw r19, 0(r16) | lw r20, -32(r30)
.LBB25_5:
	lui r9, 449693 | addi r8, r30, -40 | addi r5, r0, 4 | addi r10, r19, 0
	or r16, r8, r5 | addi r11, r9, -1917 | lui r9, 261702
	addi r12, r9, -208 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lw r21, -40(r30) | lw r17, 0(r16) | addi r16, r0, 0
	addi r9, r17, 0 | addi r8, r21, 0 | addi r11, r16, 0 | addi r10, r16, 0
	jal r15, __gedf2 | win 1
	lui r9, 261632 | addi r11, r16, 0 | lui r10, 785920 | pcmp.i p1, r8, 0, lt | addi r8, r30, -48
	addi r9, r9, 0 | or r22, r8, r5 | addi r18, r10, 0 | addi r10, r17, 0
	psel r12, r18, r9, p1 | addi r9, r21, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -56 | lw r9, -48(r30) | lw r10, 0(r22)
	or r17, r8, r5
	jal r15, __fixdfdi | win 1
	addi r8, r30, -64 | lw r10, 0(r17) | lw r17, -56(r30)
	addi r9, r17, 0 | or r21, r8, r5
	jal r15, __floatdidf | win 1
	lui r9, 345088 | lw r22, -64(r30) | addi r8, r30, -88 | lw r21, 0(r21)
	addi r11, r9, 0 | lui r9, 786322 | or r23, r8, r5 | addi r10, r21, 0
	addi r12, r9, 507 | addi r9, r22, 0
	jal r15, __muldf3 | win 1
	addi r9, r20, 0 | lw r11, -88(r30) | addi r8, r30, -96 | lw r12, 0(r23)
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __adddf3 | win 1
	lui r9, 108070 | lw r20, -96(r30) | addi r8, r30, -80 | addi r10, r21, 0
	addi r11, r9, 817 | lui r9, 777483 | lw r19, 0(r23) | or r23, r8, r5
	addi r12, r9, 1121 | addi r9, r22, 0
	jal r15, __muldf3 | win 1
	addi r9, r20, 0 | lw r11, -80(r30) | addi r8, r30, -104 | lw r12, 0(r23)
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __adddf3 | win 1
	lui r9, 188471 | lw r20, -104(r30) | addi r8, r30, -72 | addi r10, r21, 0
	addi r11, r9, 115 | lui r9, 768562 | lw r19, 0(r23) | or r23, r8, r5
	addi r12, r9, -1654 | addi r9, r22, 0
	jal r15, __muldf3 | win 1
	addi r9, r20, 0 | lw r11, -72(r30) | addi r8, r30, -112 | lw r12, 0(r23)
	or r21, r8, r5 | addi r10, r19, 0
	jal r15, __adddf3 | win 1
	lw r22, -112(r30) | addi r8, r30, -120 | lw r21, 0(r21)
	addi r9, r22, 0 | addi r11, r22, 0 | addi r12, r21, 0 | or r19, r8, r5
	addi r10, r21, 0
	jal r15, __muldf3 | win 1
	lui r9, 459531 | addi r8, r30, -128 | lw r20, -120(r30) | lw r19, 0(r19)
	addi r11, r9, -694 | lui r9, 249493 | or r23, r8, r5 | addi r10, r19, 0
	addi r12, r9, 711 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 947004 | addi r8, r30, -136 | lw r9, -128(r30) | lw r10, 0(r23)
	addi r1, r11, -2017 | lui r11, 775854 | or r23, r8, r5
	addi r12, r11, 2035 | addi r11, r1, 0
	jal r15, __adddf3 | win 1
	lw r11, -136(r30) | addi r8, r30, -144 | lw r12, 0(r23) | addi r9, r20, 0
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 80519 | lui r12, 253537 | addi r8, r30, -152 | lw r9, -144(r30)
	addi r11, r11, -759 | addi r12, r12, 582 | lw r10, 0(r23) | or r23, r8, r5
	jal r15, __adddf3 | win 1
	lw r11, -152(r30) | addi r8, r30, -160 | lw r12, 0(r23) | addi r9, r20, 0
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 425812 | lui r12, 779694 | addi r8, r30, -168 | lw r9, -160(r30)
	addi r11, r11, 1252 | addi r12, r12, 1605 | lw r10, 0(r23) | or r23, r8, r5
	jal r15, __adddf3 | win 1
	lw r11, -168(r30) | addi r8, r30, -176 | lw r12, 0(r23) | addi r9, r20, 0
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 677228 | lui r12, 257138 | addi r8, r30, -184 | lw r9, -176(r30)
	addi r11, r11, 1844 | addi r12, r12, -541 | lw r10, 0(r23) | or r23, r8, r5
	jal r15, __adddf3 | win 1
	lw r11, -184(r30) | addi r8, r30, -192 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 106522 | addi r8, r30, -200 | lw r9, -192(r30) | lw r10, 0(r23)
	addi r2, r11, 26 | lui r11, 783008 | or r23, r8, r5
	addi r12, r11, 416 | addi r11, r2, 0
	jal r15, __adddf3 | win 1
	lw r11, -200(r30) | addi r8, r30, -208 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 69905 | addi r8, r30, -216 | lui r12, 260113 | lw r9, -208(r30)
	addi r11, r11, 273 | addi r12, r12, 273 | lw r10, 0(r23) | or r23, r8, r5
	jal r15, __adddf3 | win 1
	lw r11, -216(r30) | addi r8, r30, -224 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 349525 | addi r8, r30, -232 | lw r9, -224(r30) | lw r10, 0(r23)
	addi r3, r11, 1365 | lui r11, 785493 | or r23, r8, r5
	addi r12, r11, 1365 | addi r11, r3, 0
	jal r15, __adddf3 | win 1
	lw r11, -232(r30) | addi r8, r30, -240 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r5 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 261888 | lw r9, -240(r30) | addi r8, r30, -248 | lw r10, 0(r23)
	addi r23, r11, 0 | addi r11, r16, 0 | or r6, r8, r5
	addi r12, r23, 0
	jal r15, __adddf3 | win 1
	lw r11, -248(r30) | addi r9, r22, 0 | addi r8, r30, -256 | lw r12, 0(r6)
	addi r10, r21, 0 | or r6, r8, r5
	jal r15, __muldf3 | win 1
	addi r11, r1, 0 | lui r9, 250542 | addi r8, r30, -264 | addi r10, r19, 0
	addi r12, r9, 2035 | addi r9, r20, 0 | lw r21, -256(r30) | lw r22, 0(r6)
	or r6, r8, r5
	jal r15, __muldf3 | win 1
	lui r11, 691208 | lui r12, 776852 | addi r8, r30, -272 | lw r10, 0(r6)
	addi r11, r11, -867 | addi r12, r12, -1676 | or r1, r8, r5 | lw r9, -264(r30)
	jal r15, __adddf3 | win 1
	lw r11, -272(r30) | addi r8, r30, -280 | addi r10, r19, 0 | lw r12, 0(r1)
	or r1, r8, r5 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 982926 | addi r8, r30, -288 | lui r12, 254495 | lw r10, 0(r1)
	addi r11, r11, -1896 | or r1, r8, r5 | addi r12, r12, -296 | lw r9, -280(r30)
	jal r15, __adddf3 | win 1
	addi r8, r30, -296 | lw r11, -288(r30) | addi r10, r19, 0 | lw r12, 0(r1)
	or r1, r8, r5 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 751498 | addi r8, r30, -304 | lw r10, 0(r1) | lui r12, 780584
	addi r11, r11, -164 | or r1, r8, r5 | addi r12, r12, -433 | lw r9, -296(r30)
	jal r15, __adddf3 | win 1
	addi r8, r30, -312 | addi r10, r19, 0 | lw r11, -304(r30) | addi r9, r20, 0
	lw r12, 0(r1) | or r1, r8, r5
	jal r15, __muldf3 | win 1
	addi r8, r30, -320 | lui r11, 257952 | lw r10, 0(r1) | lw r9, -312(r30)
	or r1, r8, r5 | addi r12, r11, 416 | addi r11, r2, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -328 | addi r10, r19, 0 | lw r11, -320(r30) | addi r9, r20, 0
	lw r12, 0(r1) | or r1, r8, r5
	jal r15, __muldf3 | win 1
	addi r8, r30, -336 | lw r10, 0(r1) | lui r11, 93207 | lui r12, 783724
	or r1, r8, r5 | addi r11, r11, -1001 | lw r9, -328(r30) | addi r12, r12, 364
	jal r15, __adddf3 | win 1
	addi r8, r30, -344 | addi r10, r19, 0 | addi r9, r20, 0 | lw r11, -336(r30)
	lw r12, 0(r1) | or r1, r8, r5
	jal r15, __muldf3 | win 1
	addi r8, r30, -352 | lw r10, 0(r1) | lui r11, 260693 | lw r9, -344(r30)
	or r1, r8, r5 | addi r12, r11, 1365 | addi r11, r3, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -360 | addi r10, r19, 0 | addi r9, r20, 0 | lw r11, -352(r30)
	lw r12, 0(r1) | or r1, r8, r5
	jal r15, __muldf3 | win 1
	addi r8, r30, -368 | lw r10, 0(r1) | lw r9, -360(r30) | addi r12, r18, 0
	addi r11, r16, 0 | or r1, r8, r5
	jal r15, __adddf3 | win 1
	addi r8, r30, -376 | addi r10, r19, 0 | addi r9, r20, 0 | lw r11, -368(r30)
	or r18, r8, r5 | lw r12, 0(r1)
	jal r15, __muldf3 | win 1
	lw r10, 0(r18) | addi r8, r30, -384 | lw r9, -376(r30) | addi r12, r23, 0
	or r18, r8, r5 | addi r11, r16, 0
	jal r15, __adddf3 | win 1
	addi r10, r0, 3 | lw r8, -384(r30) | lw r9, 0(r18)
	and r10, r17, r10
	beq r10, r16, .LBB25_6
# %bb.7:
	addi r11, r0, 2 | addi r24, r4, 0
	beq r10, r11, .LBB25_10
# %bb.8:
	addi r8, r0, 1
	bne r10, r8, .LBB25_11
# %bb.9:
	lui r8, 524288
	addi r8, r8, 0
	xor r22, r22, r8
	jal r0, .LBB25_11
.LBB25_6:
	addi r21, r8, 0 | addi r22, r9, 0 | addi r24, r4, 0
	jal r0, .LBB25_11
.LBB25_10:
	lui r10, 524288 | addi r21, r8, 0
	addi r10, r10, 0
	xor r22, r9, r10
.LBB25_11:
	sw r21, 0(r24) | sw r22, 4(r24)
	lw r6, -24(r30) | lw r5, -20(r30)
	lw r4, -16(r30) | lw r3, -12(r30)
	lw r2, -8(r30) | lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.Lfunc_end25:
	.size	cos, .Lfunc_end25-cos
                                        # -- End function
	.globl	tan                             # -- Begin function tan
	.p2align	2
	.type	tan,@function
tan:                                    # @tan
# %bb.0:
	win 1
	.globl tan$win
tan$win:
	lui r9, 524032 | addi r8, r0, -1 | addi r19, r26, 0 | addi r16, r24, 0
	addi r9, r9, 0 | xor r8, r19, r8 | addi r20, r25, 0 | sw r7, -28(r30)
	and r8, r8, r9 | addi r9, r0, 0 | sw r6, -24(r30) | sw r5, -20(r30)
	sw r4, -16(r30) | sw r3, -12(r30) | addi r14, r30, -768
	sw r2, -8(r30) | sw r1, -4(r30)
	beq r8, r9, .LBB26_10
	jal r0, .LBB26_1
.LBB26_10:
	auipc_hi r8, errno | addi r9, r0, 33 | addi r17, r0, 0
	addi_lo r8, r8, errno | addi r11, r17, 0
	sw r9, 0(r8) | lui r8, 524160
	addi r18, r8, 0
	addi r12, r18, 0
	jal r0, .LBB26_21
.LBB26_1:
	lui r8, 524288 | addi r11, r0, 0 | lui r9, 261888
	addi r8, r8, -1 | addi r12, r9, 0
	and r8, r19, r8
	or r8, r20, r8
	beq r8, r11, .LBB26_2
# %bb.3:
	addi r9, r19, 0 | addi r8, r20, 0 | addi r17, r0, 0 | addi r18, r20, 0
	addi r10, r17, 0 | addi r11, r17, 0
	jal r15, __ltdf2 | win 1
	lui r9, 524288 | pcmp.i p1, r8, 0, lt | lui r8, 266984 | addi r10, r17, 0 | addi r17, r19, 0
	addi r9, r9, 0 | addi r11, r8, 1152 | addi r8, r20, 0
	xor r9, r19, r9
	psel r9, r9, r19, p1 | jalwp r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB26_5
# %bb.4:
	addi r9, r0, 4 | addi r8, r30, -40 | addi r10, r19, 0
	or r17, r8, r9 | lui r9, 345155
	addi r11, r9, -744 | lui r9, 262546
	addi r12, r9, 507 | addi r9, r20, 0
	jal r15, fmod | win 1
	lw r17, 0(r17) | lw r18, -40(r30)
.LBB26_5:
	lui r9, 449693 | addi r8, r30, -48 | addi r7, r0, 4 | addi r10, r17, 0
	or r21, r8, r7 | addi r11, r9, -1917 | lui r9, 261702
	addi r12, r9, -208 | addi r9, r18, 0
	jal r15, __muldf3 | win 1
	lw r22, 0(r21) | lw r1, -48(r30) | addi r21, r0, 0
	addi r9, r22, 0 | addi r8, r1, 0 | addi r11, r21, 0 | addi r10, r21, 0
	jal r15, __gedf2 | win 1
	lui r9, 261632 | addi r11, r21, 0 | lui r10, 785920 | pcmp.i p1, r8, 0, lt | addi r8, r30, -56
	addi r9, r9, 0 | or r2, r8, r7 | addi r23, r10, 0 | addi r10, r22, 0
	psel r12, r23, r9, p1 | addi r9, r1, 0
	jal r15, __adddf3 | win 1
	lw r9, -56(r30) | addi r8, r30, -64 | lw r10, 0(r2)
	or r22, r8, r7
	jal r15, __fixdfdi | win 1
	lw r9, -64(r30) | addi r8, r30, -72 | lw r10, 0(r22)
	sw r9, -764(r30) | or r1, r8, r7
	jal r15, __floatdidf | win 1
	lui r9, 345088 | lw r2, -72(r30) | addi r8, r30, -96 | lw r1, 0(r1)
	addi r11, r9, 0 | lui r9, 786322 | or r3, r8, r7 | addi r10, r1, 0
	addi r12, r9, 507 | addi r9, r2, 0
	jal r15, __muldf3 | win 1
	addi r9, r18, 0 | lw r11, -96(r30) | addi r8, r30, -104 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r17, 0
	jal r15, __adddf3 | win 1
	lui r9, 108070 | lw r18, -104(r30) | addi r8, r30, -88 | lw r17, 0(r3)
	addi r11, r9, 817 | lui r9, 777483 | or r3, r8, r7 | addi r10, r1, 0
	addi r12, r9, 1121 | addi r9, r2, 0
	jal r15, __muldf3 | win 1
	addi r9, r18, 0 | lw r11, -88(r30) | addi r8, r30, -112 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r17, 0
	jal r15, __adddf3 | win 1
	lui r9, 188471 | lw r18, -112(r30) | addi r8, r30, -80 | lw r17, 0(r3)
	addi r11, r9, 115 | lui r9, 768562 | or r3, r8, r7 | addi r10, r1, 0
	addi r12, r9, -1654 | addi r9, r2, 0
	jal r15, __muldf3 | win 1
	addi r9, r18, 0 | lw r11, -80(r30) | addi r8, r30, -120 | lw r12, 0(r3)
	or r1, r8, r7 | addi r10, r17, 0
	jal r15, __adddf3 | win 1
	lw r18, -120(r30) | addi r8, r30, -128 | lw r17, 0(r1)
	addi r9, r18, 0 | addi r11, r18, 0 | addi r12, r17, 0 | or r1, r8, r7
	addi r10, r17, 0
	jal r15, __muldf3 | win 1
	lui r9, 459531 | addi r8, r30, -136 | lw r2, -128(r30) | lw r1, 0(r1)
	addi r11, r9, -694 | lui r9, 249493 | or r3, r8, r7 | addi r10, r1, 0
	addi r12, r9, 711 | addi r9, r2, 0
	jal r15, __muldf3 | win 1
	lui r11, 947004 | addi r8, r30, -144 | lw r9, -136(r30) | lw r10, 0(r3)
	addi r4, r11, -2017 | lui r11, 775854 | or r3, r8, r7
	addi r12, r11, 2035 | addi r11, r4, 0
	jal r15, __adddf3 | win 1
	lw r11, -144(r30) | addi r8, r30, -152 | lw r12, 0(r3) | addi r9, r2, 0
	or r3, r8, r7 | addi r10, r1, 0
	jal r15, __muldf3 | win 1
	lui r11, 80519 | lui r12, 253537 | addi r8, r30, -160 | lw r9, -152(r30)
	addi r11, r11, -759 | addi r12, r12, 582 | lw r10, 0(r3) | or r3, r8, r7
	jal r15, __adddf3 | win 1
	lw r11, -160(r30) | addi r8, r30, -168 | lw r12, 0(r3) | addi r9, r2, 0
	or r3, r8, r7 | addi r10, r1, 0
	jal r15, __muldf3 | win 1
	lui r11, 425812 | lui r12, 779694 | addi r8, r30, -176 | lw r9, -168(r30)
	addi r11, r11, 1252 | addi r12, r12, 1605 | lw r10, 0(r3) | or r3, r8, r7
	jal r15, __adddf3 | win 1
	lw r11, -176(r30) | addi r8, r30, -184 | lw r12, 0(r3) | addi r9, r2, 0
	or r3, r8, r7 | addi r10, r1, 0
	jal r15, __muldf3 | win 1
	lui r11, 677228 | lui r12, 257138 | addi r8, r30, -192 | lw r9, -184(r30)
	addi r11, r11, 1844 | addi r12, r12, -541 | lw r10, 0(r3) | or r3, r8, r7
	jal r15, __adddf3 | win 1
	lw r11, -192(r30) | addi r8, r30, -200 | addi r9, r2, 0 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r1, 0
	jal r15, __muldf3 | win 1
	lui r11, 106522 | addi r8, r30, -208 | lw r9, -200(r30) | lw r10, 0(r3)
	addi r5, r11, 26 | lui r11, 783008 | or r3, r8, r7
	addi r12, r11, 416 | addi r11, r5, 0
	jal r15, __adddf3 | win 1
	lw r11, -208(r30) | addi r8, r30, -216 | addi r9, r2, 0 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r1, 0
	jal r15, __muldf3 | win 1
	lui r11, 69905 | addi r8, r30, -224 | lui r12, 260113 | lw r9, -216(r30)
	addi r11, r11, 273 | addi r12, r12, 273 | lw r10, 0(r3) | or r3, r8, r7
	jal r15, __adddf3 | win 1
	lw r11, -224(r30) | addi r8, r30, -232 | addi r9, r2, 0 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r1, 0
	jal r15, __muldf3 | win 1
	lui r11, 349525 | addi r8, r30, -240 | lw r9, -232(r30) | lw r10, 0(r3)
	addi r6, r11, 1365 | lui r11, 785493 | or r3, r8, r7
	addi r12, r11, 1365 | addi r11, r6, 0
	jal r15, __adddf3 | win 1
	lw r11, -240(r30) | addi r8, r30, -248 | addi r9, r2, 0 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r1, 0
	jal r15, __muldf3 | win 1
	lui r11, 261888 | lw r9, -248(r30) | addi r8, r30, -256 | lw r10, 0(r3)
	addi r3, r11, 0 | addi r11, r21, 0 | or r22, r8, r7
	addi r12, r3, 0
	jal r15, __adddf3 | win 1
	lw r11, -256(r30) | addi r9, r18, 0 | addi r8, r30, -264 | lw r12, 0(r22)
	addi r10, r17, 0 | or r22, r8, r7
	jal r15, __muldf3 | win 1
	addi r11, r4, 0 | lui r9, 250542 | addi r8, r30, -272 | addi r10, r1, 0
	addi r12, r9, 2035 | addi r9, r2, 0 | lw r17, -264(r30) | lw r18, 0(r22)
	or r22, r8, r7
	jal r15, __muldf3 | win 1
	lui r11, 691208 | lui r12, 776852 | addi r8, r30, -280 | lw r10, 0(r22)
	addi r11, r11, -867 | addi r12, r12, -1676 | or r22, r8, r7 | lw r9, -272(r30)
	jal r15, __adddf3 | win 1
	lw r11, -280(r30) | addi r8, r30, -288 | addi r10, r1, 0 | lw r12, 0(r22)
	or r22, r8, r7 | addi r9, r2, 0
	jal r15, __muldf3 | win 1
	lui r11, 982926 | addi r8, r30, -296 | lui r12, 254495 | lw r10, 0(r22)
	addi r11, r11, -1896 | or r22, r8, r7 | addi r12, r12, -296 | lw r9, -288(r30)
	jal r15, __adddf3 | win 1
	lw r11, -296(r30) | addi r8, r30, -304 | addi r10, r1, 0 | lw r12, 0(r22)
	or r22, r8, r7 | addi r9, r2, 0
	jal r15, __muldf3 | win 1
	lui r11, 751498 | addi r8, r30, -312 | lw r10, 0(r22) | lui r12, 780584
	addi r11, r11, -164 | or r22, r8, r7 | addi r12, r12, -433 | lw r9, -304(r30)
	jal r15, __adddf3 | win 1
	lw r11, -312(r30) | addi r8, r30, -320 | addi r10, r1, 0 | addi r9, r2, 0
	lw r12, 0(r22) | or r22, r8, r7
	jal r15, __muldf3 | win 1
	lui r11, 257952 | addi r8, r30, -328 | lw r10, 0(r22) | lw r9, -320(r30)
	or r22, r8, r7 | addi r12, r11, 416 | addi r11, r5, 0
	jal r15, __adddf3 | win 1
	lw r11, -328(r30) | addi r8, r30, -336 | addi r10, r1, 0 | addi r9, r2, 0
	lw r12, 0(r22) | or r22, r8, r7
	jal r15, __muldf3 | win 1
	lui r11, 93207 | addi r8, r30, -344 | lw r10, 0(r22) | lui r12, 783724
	addi r11, r11, -1001 | or r22, r8, r7 | lw r9, -336(r30) | addi r12, r12, 364
	jal r15, __adddf3 | win 1
	addi r8, r30, -352 | lw r11, -344(r30) | addi r10, r1, 0 | addi r9, r2, 0
	lw r12, 0(r22) | or r22, r8, r7
	jal r15, __muldf3 | win 1
	lui r11, 260693 | addi r8, r30, -360 | lw r10, 0(r22) | lw r9, -352(r30)
	or r22, r8, r7 | addi r12, r11, 1365 | addi r11, r6, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -368 | addi r10, r1, 0 | lw r11, -360(r30) | addi r9, r2, 0
	lw r12, 0(r22) | or r22, r8, r7
	jal r15, __muldf3 | win 1
	addi r8, r30, -376 | addi r11, r21, 0 | lw r10, 0(r22) | lw r9, -368(r30)
	or r22, r8, r7 | addi r12, r23, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -384 | addi r10, r1, 0 | lw r11, -376(r30) | addi r9, r2, 0
	lw r12, 0(r22) | or r22, r8, r7
	jal r15, __muldf3 | win 1
	addi r11, r21, 0 | lw r10, 0(r22) | addi r8, r30, -392 | lw r9, -384(r30)
	or r22, r8, r7 | addi r12, r3, 0
	jal r15, __adddf3 | win 1
	lw r11, -764(r30) | addi r10, r0, 3 | lw r8, -392(r30)
	and r10, r11, r10 | lw r9, 0(r22)
	beq r10, r21, .LBB26_12
# %bb.6:
	addi r11, r0, 2
	beq r10, r11, .LBB26_11
# %bb.7:
	addi r11, r0, 1
	bne r10, r11, .LBB26_9
# %bb.8:
	addi r17, r8, 0 | addi r18, r9, 0
	jal r0, .LBB26_12
.LBB26_2:
	addi r17, r20, 0 | addi r18, r19, 0
	jal r0, .LBB26_21
.LBB26_9:
	lui r10, 524288 | addi r17, r8, 0
	addi r10, r10, 0
	xor r18, r9, r10
	jal r0, .LBB26_12
.LBB26_11:
	lui r8, 524288
	addi r8, r8, 0
	xor r18, r18, r8
.LBB26_12:
	addi r9, r19, 0 | addi r8, r20, 0 | addi r21, r0, 0
	addi r10, r21, 0 | addi r11, r21, 0
	jal r15, __ltdf2 | win 1
	lui r9, 524288 | pcmp.i p1, r8, 0, lt | lui r8, 266984 | addi r10, r21, 0
	addi r9, r9, 0 | addi r11, r8, 1152 | addi r8, r20, 0
	xor r9, r19, r9
	psel r9, r9, r19, p1 | jalwp r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB26_14
# %bb.13:
	addi r9, r0, 4 | addi r8, r30, -400 | addi r10, r19, 0
	or r21, r8, r9 | lui r9, 345155
	addi r11, r9, -744 | lui r9, 262546
	addi r12, r9, 507 | addi r9, r20, 0
	jal r15, fmod | win 1
	lw r19, 0(r21) | lw r20, -400(r30)
.LBB26_14:
	lui r9, 449693 | addi r8, r30, -408 | addi r7, r0, 4 | addi r10, r19, 0
	or r21, r8, r7 | addi r11, r9, -1917 | lui r9, 261702
	addi r12, r9, -208 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lw r22, 0(r21) | lw r1, -408(r30) | addi r21, r0, 0
	addi r9, r22, 0 | addi r8, r1, 0 | addi r11, r21, 0 | addi r10, r21, 0
	jal r15, __gedf2 | win 1
	lui r9, 261632 | addi r11, r21, 0 | lui r10, 785920 | pcmp.i p1, r8, 0, lt | addi r8, r30, -416
	addi r9, r9, 0 | or r2, r8, r7 | addi r23, r10, 0 | addi r10, r22, 0
	psel r12, r23, r9, p1 | addi r9, r1, 0
	jal r15, __adddf3 | win 1
	lw r9, -416(r30) | addi r8, r30, -424 | lw r10, 0(r2)
	or r22, r8, r7
	jal r15, __fixdfdi | win 1
	lw r9, -424(r30) | addi r8, r30, -432 | lw r10, 0(r22)
	sw r9, -764(r30) | or r1, r8, r7
	jal r15, __floatdidf | win 1
	lui r9, 345088 | lw r2, -432(r30) | addi r8, r30, -456 | lw r1, 0(r1)
	addi r11, r9, 0 | lui r9, 786322 | or r3, r8, r7 | addi r10, r1, 0
	addi r12, r9, 507 | addi r9, r2, 0
	jal r15, __muldf3 | win 1
	addi r9, r20, 0 | lw r11, -456(r30) | addi r8, r30, -464 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r19, 0
	jal r15, __adddf3 | win 1
	lui r9, 108070 | lw r20, -464(r30) | addi r8, r30, -448 | addi r10, r1, 0
	addi r11, r9, 817 | lui r9, 777483 | lw r19, 0(r3) | or r3, r8, r7
	addi r12, r9, 1121 | addi r9, r2, 0
	jal r15, __muldf3 | win 1
	addi r9, r20, 0 | lw r11, -448(r30) | addi r8, r30, -472 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r19, 0
	jal r15, __adddf3 | win 1
	lui r9, 188471 | lw r20, -472(r30) | addi r8, r30, -440 | addi r10, r1, 0
	addi r11, r9, 115 | lui r9, 768562 | lw r19, 0(r3) | or r3, r8, r7
	addi r12, r9, -1654 | addi r9, r2, 0
	jal r15, __muldf3 | win 1
	addi r9, r20, 0 | lw r11, -440(r30) | addi r8, r30, -480 | lw r12, 0(r3)
	or r1, r8, r7 | addi r10, r19, 0
	jal r15, __adddf3 | win 1
	lw r2, -480(r30) | addi r8, r30, -488 | lw r1, 0(r1)
	addi r9, r2, 0 | addi r11, r2, 0 | addi r12, r1, 0 | or r19, r8, r7
	addi r10, r1, 0
	jal r15, __muldf3 | win 1
	lui r9, 459531 | addi r8, r30, -496 | lw r20, -488(r30) | lw r19, 0(r19)
	addi r11, r9, -694 | lui r9, 249493 | or r3, r8, r7 | addi r10, r19, 0
	addi r12, r9, 711 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 947004 | addi r8, r30, -504 | lw r9, -496(r30) | lw r10, 0(r3)
	addi r4, r11, -2017 | lui r11, 775854 | or r3, r8, r7
	addi r12, r11, 2035 | addi r11, r4, 0
	jal r15, __adddf3 | win 1
	lw r11, -504(r30) | addi r8, r30, -512 | lw r12, 0(r3) | addi r9, r20, 0
	or r3, r8, r7 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 80519 | lui r12, 253537 | addi r8, r30, -520 | lw r9, -512(r30)
	addi r11, r11, -759 | addi r12, r12, 582 | lw r10, 0(r3) | or r3, r8, r7
	jal r15, __adddf3 | win 1
	lw r11, -520(r30) | addi r8, r30, -528 | lw r12, 0(r3) | addi r9, r20, 0
	or r3, r8, r7 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 425812 | lui r12, 779694 | addi r8, r30, -536 | lw r9, -528(r30)
	addi r11, r11, 1252 | addi r12, r12, 1605 | lw r10, 0(r3) | or r3, r8, r7
	jal r15, __adddf3 | win 1
	lw r11, -536(r30) | addi r8, r30, -544 | lw r12, 0(r3) | addi r9, r20, 0
	or r3, r8, r7 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 677228 | lui r12, 257138 | addi r8, r30, -552 | lw r9, -544(r30)
	addi r11, r11, 1844 | addi r12, r12, -541 | lw r10, 0(r3) | or r3, r8, r7
	jal r15, __adddf3 | win 1
	lw r11, -552(r30) | addi r8, r30, -560 | addi r9, r20, 0 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 106522 | addi r8, r30, -568 | lw r9, -560(r30) | lw r10, 0(r3)
	addi r5, r11, 26 | lui r11, 783008 | or r3, r8, r7
	addi r12, r11, 416 | addi r11, r5, 0
	jal r15, __adddf3 | win 1
	lw r11, -568(r30) | addi r8, r30, -576 | addi r9, r20, 0 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 69905 | addi r8, r30, -584 | lui r12, 260113 | lw r9, -576(r30)
	addi r11, r11, 273 | addi r12, r12, 273 | lw r10, 0(r3) | or r3, r8, r7
	jal r15, __adddf3 | win 1
	lw r11, -584(r30) | addi r8, r30, -592 | addi r9, r20, 0 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 349525 | addi r8, r30, -600 | lw r9, -592(r30) | lw r10, 0(r3)
	addi r6, r11, 1365 | lui r11, 785493 | or r3, r8, r7
	addi r12, r11, 1365 | addi r11, r6, 0
	jal r15, __adddf3 | win 1
	lw r11, -600(r30) | addi r8, r30, -608 | addi r9, r20, 0 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 261888 | lw r9, -608(r30) | addi r8, r30, -616 | lw r10, 0(r3)
	addi r3, r11, 0 | addi r11, r21, 0 | or r22, r8, r7
	addi r12, r3, 0
	jal r15, __adddf3 | win 1
	lw r11, -616(r30) | addi r9, r2, 0 | addi r8, r30, -624 | lw r12, 0(r22)
	addi r10, r1, 0 | or r22, r8, r7
	jal r15, __muldf3 | win 1
	addi r11, r4, 0 | lui r9, 250542 | addi r8, r30, -632 | addi r10, r19, 0
	addi r12, r9, 2035 | addi r9, r20, 0 | lw r1, -624(r30) | lw r2, 0(r22)
	or r22, r8, r7
	jal r15, __muldf3 | win 1
	lui r11, 691208 | lui r12, 776852 | addi r8, r30, -640 | lw r10, 0(r22)
	addi r11, r11, -867 | addi r12, r12, -1676 | or r22, r8, r7 | lw r9, -632(r30)
	jal r15, __adddf3 | win 1
	lw r11, -640(r30) | addi r8, r30, -648 | addi r10, r19, 0 | lw r12, 0(r22)
	or r22, r8, r7 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 982926 | addi r8, r30, -656 | lui r12, 254495 | lw r10, 0(r22)
	addi r11, r11, -1896 | or r22, r8, r7 | addi r12, r12, -296 | lw r9, -648(r30)
	jal r15, __adddf3 | win 1
	lw r11, -656(r30) | addi r8, r30, -664 | addi r10, r19, 0 | lw r12, 0(r22)
	or r22, r8, r7 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 751498 | addi r8, r30, -672 | lw r10, 0(r22) | lui r12, 780584
	addi r11, r11, -164 | or r22, r8, r7 | addi r12, r12, -433 | lw r9, -664(r30)
	jal r15, __adddf3 | win 1
	lw r11, -672(r30) | addi r8, r30, -680 | addi r10, r19, 0 | addi r9, r20, 0
	lw r12, 0(r22) | or r22, r8, r7
	jal r15, __muldf3 | win 1
	lui r11, 257952 | addi r8, r30, -688 | lw r10, 0(r22) | lw r9, -680(r30)
	or r22, r8, r7 | addi r12, r11, 416 | addi r11, r5, 0
	jal r15, __adddf3 | win 1
	lw r11, -688(r30) | addi r8, r30, -696 | addi r10, r19, 0 | addi r9, r20, 0
	lw r12, 0(r22) | or r22, r8, r7
	jal r15, __muldf3 | win 1
	lui r11, 93207 | addi r8, r30, -704 | lw r10, 0(r22) | lui r12, 783724
	addi r11, r11, -1001 | or r22, r8, r7 | lw r9, -696(r30) | addi r12, r12, 364
	jal r15, __adddf3 | win 1
	addi r8, r30, -712 | lw r11, -704(r30) | addi r10, r19, 0 | addi r9, r20, 0
	lw r12, 0(r22) | or r22, r8, r7
	jal r15, __muldf3 | win 1
	lui r11, 260693 | addi r8, r30, -720 | lw r10, 0(r22) | lw r9, -712(r30)
	or r22, r8, r7 | addi r12, r11, 1365 | addi r11, r6, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -728 | addi r10, r19, 0 | lw r11, -720(r30) | addi r9, r20, 0
	lw r12, 0(r22) | or r22, r8, r7
	jal r15, __muldf3 | win 1
	addi r8, r30, -736 | addi r11, r21, 0 | lw r10, 0(r22) | lw r9, -728(r30)
	or r22, r8, r7 | addi r12, r23, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -744 | addi r10, r19, 0 | lw r11, -736(r30) | addi r9, r20, 0
	lw r12, 0(r22) | or r22, r8, r7
	jal r15, __muldf3 | win 1
	addi r11, r21, 0 | lw r10, 0(r22) | addi r8, r30, -752 | lw r9, -744(r30)
	or r19, r8, r7 | addi r12, r3, 0
	jal r15, __adddf3 | win 1
	lw r11, -764(r30) | addi r10, r0, 3 | lw r8, -752(r30)
	and r10, r11, r10 | lw r9, 0(r19)
	beq r10, r21, .LBB26_15
# %bb.16:
	addi r11, r0, 2
	beq r10, r11, .LBB26_19
# %bb.17:
	addi r8, r0, 1
	bne r10, r8, .LBB26_20
# %bb.18:
	lui r8, 524288 | addi r12, r2, 0 | addi r11, r1, 0
	addi r8, r8, 0
	xor r12, r12, r8
	jal r0, .LBB26_21
.LBB26_19:
	lui r10, 524288 | addi r11, r8, 0
	addi r10, r10, 0
	xor r12, r9, r10
	jal r0, .LBB26_21
.LBB26_15:
	addi r11, r8, 0 | addi r12, r9, 0
	jal r0, .LBB26_21
.LBB26_20:
	addi r12, r2, 0 | addi r11, r1, 0
.LBB26_21:
	addi r9, r0, 4 | addi r8, r30, -760 | addi r10, r18, 0
	or r19, r8, r9 | addi r9, r17, 0
	jal r15, __divdf3 | win 1
	lw r8, 0(r19) | lw r9, -760(r30)
	sw r8, 4(r16) | sw r9, 0(r16)
	lw r7, -28(r30) | lw r6, -24(r30)
	lw r5, -20(r30) | lw r4, -16(r30)
	lw r3, -12(r30) | lw r2, -8(r30)
	lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.Lfunc_end26:
	.size	tan, .Lfunc_end26-tan
                                        # -- End function
	.globl	sinf                            # -- Begin function sinf
	.p2align	2
	.type	sinf,@function
sinf:                                   # @sinf
# %bb.0:
	win 1
	.globl sinf$win
sinf$win:
	addi r16, r24, 0 | addi r9, r0, 4 | addi r8, r30, -32 | sw r1, -4(r30)
	sw r2, -8(r30) | sw r3, -12(r30) | or r17, r8, r9 | addi r9, r16, 0
	sw r4, -16(r30) | sw r5, -20(r30) | addi r14, r30, -400
	jal r15, __extendsfdf2 | win 1
	lw r21, 0(r17) | addi r8, r0, -1 | lui r9, 524032 | lw r22, -32(r30)
	xor r8, r21, r8 | addi r9, r9, 0
	and r8, r8, r9 | addi r9, r0, 0
	bne r8, r9, .LBB27_2
# %bb.1:
	auipc_hi r8, errno | addi r9, r0, 33 | addi r22, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r8, 524160
	addi r21, r8, 0
	jal r0, .LBB27_11
.LBB27_2:
	lui r8, 524288 | addi r9, r0, 0
	addi r8, r8, -1
	and r8, r21, r8
	or r8, r22, r8
	beq r8, r9, .LBB27_11
# %bb.3:
	addi r17, r0, 0 | addi r8, r16, 0
	addi r9, r17, 0
	jal r15, __ltsf2 | win 1
	lui r9, 524288 | pcmp.i p1, r8, 0, lt | lui r8, 266984 | addi r10, r17, 0
	addi r9, r9, 0 | addi r11, r8, 1152 | addi r8, r22, 0
	xor r9, r21, r9
	psel r9, r9, r21, p1 | jalwp r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB27_5
# %bb.4:
	addi r9, r0, 4 | addi r8, r30, -40 | addi r10, r21, 0
	or r16, r8, r9 | lui r9, 345155
	addi r11, r9, -744 | lui r9, 262546
	addi r12, r9, 507 | addi r9, r22, 0
	jal r15, fmod | win 1
	lw r21, 0(r16) | lw r22, -40(r30)
.LBB27_5:
	lui r9, 449693 | addi r8, r30, -48 | addi r4, r0, 4 | addi r10, r21, 0
	or r16, r8, r4 | addi r11, r9, -1917 | lui r9, 261702
	addi r12, r9, -208 | addi r9, r22, 0
	jal r15, __muldf3 | win 1
	lw r19, -48(r30) | lw r17, 0(r16) | addi r16, r0, 0
	addi r9, r17, 0 | addi r8, r19, 0 | addi r11, r16, 0 | addi r10, r16, 0
	jal r15, __gedf2 | win 1
	lui r9, 261632 | addi r11, r16, 0 | lui r10, 785920 | pcmp.i p1, r8, 0, lt | addi r8, r30, -56
	addi r9, r9, 0 | or r20, r8, r4 | addi r18, r10, 0 | addi r10, r17, 0
	psel r12, r18, r9, p1 | addi r9, r19, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -64 | lw r9, -56(r30) | lw r10, 0(r20)
	or r17, r8, r4
	jal r15, __fixdfdi | win 1
	addi r8, r30, -72 | lw r10, 0(r17) | lw r17, -64(r30)
	addi r9, r17, 0 | or r19, r8, r4
	jal r15, __floatdidf | win 1
	lui r9, 345088 | lw r20, -72(r30) | addi r8, r30, -96 | lw r19, 0(r19)
	addi r11, r9, 0 | lui r9, 786322 | or r23, r8, r4 | addi r10, r19, 0
	addi r12, r9, 507 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	addi r9, r22, 0 | lw r11, -96(r30) | addi r8, r30, -104 | lw r12, 0(r23)
	or r23, r8, r4 | addi r10, r21, 0
	jal r15, __adddf3 | win 1
	lui r9, 108070 | lw r22, -104(r30) | addi r8, r30, -88 | lw r21, 0(r23)
	addi r11, r9, 817 | lui r9, 777483 | or r23, r8, r4 | addi r10, r19, 0
	addi r12, r9, 1121 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	addi r9, r22, 0 | lw r11, -88(r30) | addi r8, r30, -112 | lw r12, 0(r23)
	or r23, r8, r4 | addi r10, r21, 0
	jal r15, __adddf3 | win 1
	lui r9, 188471 | lw r22, -112(r30) | addi r8, r30, -80 | lw r21, 0(r23)
	addi r11, r9, 115 | lui r9, 768562 | or r23, r8, r4 | addi r10, r19, 0
	addi r12, r9, -1654 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	addi r9, r22, 0 | lw r11, -80(r30) | addi r8, r30, -120 | lw r12, 0(r23)
	or r19, r8, r4 | addi r10, r21, 0
	jal r15, __adddf3 | win 1
	lw r22, -120(r30) | addi r8, r30, -128 | lw r21, 0(r19)
	addi r9, r22, 0 | addi r11, r22, 0 | addi r12, r21, 0 | or r19, r8, r4
	addi r10, r21, 0
	jal r15, __muldf3 | win 1
	lui r9, 459531 | addi r8, r30, -136 | lw r20, -128(r30) | lw r19, 0(r19)
	addi r11, r9, -694 | lui r9, 249493 | or r23, r8, r4 | addi r10, r19, 0
	addi r12, r9, 711 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 947004 | addi r8, r30, -144 | lw r9, -136(r30) | lw r10, 0(r23)
	addi r1, r11, -2017 | lui r11, 775854 | or r23, r8, r4
	addi r12, r11, 2035 | addi r11, r1, 0
	jal r15, __adddf3 | win 1
	lw r11, -144(r30) | addi r8, r30, -152 | lw r12, 0(r23) | addi r9, r20, 0
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 80519 | lui r12, 253537 | addi r8, r30, -160 | lw r9, -152(r30)
	addi r11, r11, -759 | addi r12, r12, 582 | lw r10, 0(r23) | or r23, r8, r4
	jal r15, __adddf3 | win 1
	lw r11, -160(r30) | addi r8, r30, -168 | lw r12, 0(r23) | addi r9, r20, 0
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 425812 | lui r12, 779694 | addi r8, r30, -176 | lw r9, -168(r30)
	addi r11, r11, 1252 | addi r12, r12, 1605 | lw r10, 0(r23) | or r23, r8, r4
	jal r15, __adddf3 | win 1
	lw r11, -176(r30) | addi r8, r30, -184 | lw r12, 0(r23) | addi r9, r20, 0
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 677228 | lui r12, 257138 | addi r8, r30, -192 | lw r9, -184(r30)
	addi r11, r11, 1844 | addi r12, r12, -541 | lw r10, 0(r23) | or r23, r8, r4
	jal r15, __adddf3 | win 1
	lw r11, -192(r30) | addi r8, r30, -200 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 106522 | addi r8, r30, -208 | lw r9, -200(r30) | lw r10, 0(r23)
	addi r2, r11, 26 | lui r11, 783008 | or r23, r8, r4
	addi r12, r11, 416 | addi r11, r2, 0
	jal r15, __adddf3 | win 1
	lw r11, -208(r30) | addi r8, r30, -216 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 69905 | addi r8, r30, -224 | lui r12, 260113 | lw r9, -216(r30)
	addi r11, r11, 273 | addi r12, r12, 273 | lw r10, 0(r23) | or r23, r8, r4
	jal r15, __adddf3 | win 1
	lw r11, -224(r30) | addi r8, r30, -232 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 349525 | addi r8, r30, -240 | lw r9, -232(r30) | lw r10, 0(r23)
	addi r3, r11, 1365 | lui r11, 785493 | or r23, r8, r4
	addi r12, r11, 1365 | addi r11, r3, 0
	jal r15, __adddf3 | win 1
	lw r11, -240(r30) | addi r8, r30, -248 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 261888 | lw r9, -248(r30) | addi r8, r30, -256 | lw r10, 0(r23)
	addi r23, r11, 0 | addi r11, r16, 0 | or r5, r8, r4
	addi r12, r23, 0
	jal r15, __adddf3 | win 1
	lw r11, -256(r30) | addi r9, r22, 0 | addi r8, r30, -264 | lw r12, 0(r5)
	addi r10, r21, 0 | or r5, r8, r4
	jal r15, __muldf3 | win 1
	addi r11, r1, 0 | lui r9, 250542 | addi r8, r30, -272 | addi r10, r19, 0
	addi r12, r9, 2035 | addi r9, r20, 0 | lw r22, -264(r30) | lw r21, 0(r5)
	or r5, r8, r4
	jal r15, __muldf3 | win 1
	lui r11, 691208 | lui r12, 776852 | addi r8, r30, -280 | lw r10, 0(r5)
	addi r11, r11, -867 | addi r12, r12, -1676 | or r1, r8, r4 | lw r9, -272(r30)
	jal r15, __adddf3 | win 1
	lw r11, -280(r30) | addi r8, r30, -288 | addi r10, r19, 0 | lw r12, 0(r1)
	or r1, r8, r4 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 982926 | addi r8, r30, -296 | lui r12, 254495 | lw r10, 0(r1)
	addi r11, r11, -1896 | or r1, r8, r4 | addi r12, r12, -296 | lw r9, -288(r30)
	jal r15, __adddf3 | win 1
	addi r8, r30, -304 | lw r11, -296(r30) | addi r10, r19, 0 | lw r12, 0(r1)
	or r1, r8, r4 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 751498 | addi r8, r30, -312 | lw r10, 0(r1) | lui r12, 780584
	addi r11, r11, -164 | or r1, r8, r4 | addi r12, r12, -433 | lw r9, -304(r30)
	jal r15, __adddf3 | win 1
	addi r8, r30, -320 | addi r10, r19, 0 | lw r11, -312(r30) | addi r9, r20, 0
	lw r12, 0(r1) | or r1, r8, r4
	jal r15, __muldf3 | win 1
	addi r8, r30, -328 | lui r11, 257952 | lw r10, 0(r1) | lw r9, -320(r30)
	or r1, r8, r4 | addi r12, r11, 416 | addi r11, r2, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -336 | addi r10, r19, 0 | lw r11, -328(r30) | addi r9, r20, 0
	lw r12, 0(r1) | or r1, r8, r4
	jal r15, __muldf3 | win 1
	addi r8, r30, -344 | lw r10, 0(r1) | lui r11, 93207 | lui r12, 783724
	or r1, r8, r4 | addi r11, r11, -1001 | lw r9, -336(r30) | addi r12, r12, 364
	jal r15, __adddf3 | win 1
	addi r8, r30, -352 | addi r10, r19, 0 | addi r9, r20, 0 | lw r11, -344(r30)
	lw r12, 0(r1) | or r1, r8, r4
	jal r15, __muldf3 | win 1
	addi r8, r30, -360 | lw r10, 0(r1) | lui r11, 260693 | lw r9, -352(r30)
	or r1, r8, r4 | addi r12, r11, 1365 | addi r11, r3, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -368 | addi r10, r19, 0 | addi r9, r20, 0 | lw r11, -360(r30)
	lw r12, 0(r1) | or r1, r8, r4
	jal r15, __muldf3 | win 1
	addi r8, r30, -376 | lw r10, 0(r1) | lw r9, -368(r30) | addi r12, r18, 0
	addi r11, r16, 0 | or r1, r8, r4
	jal r15, __adddf3 | win 1
	addi r8, r30, -384 | addi r10, r19, 0 | addi r9, r20, 0 | lw r11, -376(r30)
	or r18, r8, r4 | lw r12, 0(r1)
	jal r15, __muldf3 | win 1
	lw r10, 0(r18) | addi r8, r30, -392 | lw r9, -384(r30) | addi r12, r23, 0
	or r18, r8, r4 | addi r11, r16, 0
	jal r15, __adddf3 | win 1
	addi r10, r0, 3 | lw r8, -392(r30) | lw r9, 0(r18)
	and r10, r17, r10
	beq r10, r16, .LBB27_11
# %bb.6:
	addi r11, r0, 2
	beq r10, r11, .LBB27_9
# %bb.7:
	addi r11, r0, 1
	bne r10, r11, .LBB27_10
# %bb.8:
	addi r22, r8, 0 | addi r21, r9, 0
	jal r0, .LBB27_11
.LBB27_9:
	lui r8, 524288
	addi r8, r8, 0
	xor r21, r21, r8
	jal r0, .LBB27_11
.LBB27_10:
	lui r10, 524288 | addi r22, r8, 0
	addi r10, r10, 0
	xor r21, r9, r10
.LBB27_11:
	addi r8, r22, 0 | addi r9, r21, 0
	jal r15, __truncdfsf2 | win 1
	addi r24, r8, 0 | lw r5, -20(r30) | lw r4, -16(r30)
	lw r3, -12(r30) | lw r2, -8(r30)
	lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.Lfunc_end27:
	.size	sinf, .Lfunc_end27-sinf
                                        # -- End function
	.globl	cosf                            # -- Begin function cosf
	.p2align	2
	.type	cosf,@function
cosf:                                   # @cosf
# %bb.0:
	win 1
	.globl cosf$win
cosf$win:
	addi r16, r24, 0 | addi r9, r0, 4 | addi r8, r30, -32 | sw r1, -4(r30)
	sw r2, -8(r30) | sw r3, -12(r30) | or r17, r8, r9 | addi r9, r16, 0
	sw r4, -16(r30) | sw r5, -20(r30) | addi r14, r30, -400
	jal r15, __extendsfdf2 | win 1
	lw r19, 0(r17) | addi r8, r0, -1 | lui r9, 524032 | lw r20, -32(r30)
	xor r8, r19, r8 | addi r9, r9, 0
	and r8, r8, r9 | addi r9, r0, 0
	bne r8, r9, .LBB28_2
# %bb.1:
	auipc_hi r8, errno | addi r9, r0, 33
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lui r9, 524160 | addi r8, r0, 0
	addi r9, r9, 0
	jal r0, .LBB28_11
.LBB28_2:
	lui r8, 524288 | lui r9, 261888
	addi r8, r8, -1 | addi r9, r9, 0
	and r8, r19, r8
	or r10, r20, r8 | addi r8, r0, 0
	beq r10, r8, .LBB28_11
# %bb.3:
	addi r17, r0, 0 | addi r8, r16, 0
	addi r9, r17, 0
	jal r15, __ltsf2 | win 1
	lui r9, 524288 | pcmp.i p1, r8, 0, lt | lui r8, 266984 | addi r10, r17, 0
	addi r9, r9, 0 | addi r11, r8, 1152 | addi r8, r20, 0
	xor r9, r19, r9
	psel r9, r9, r19, p1 | jalwp r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB28_5
# %bb.4:
	addi r9, r0, 4 | addi r8, r30, -40 | addi r10, r19, 0
	or r16, r8, r9 | lui r9, 345155
	addi r11, r9, -744 | lui r9, 262546
	addi r12, r9, 507 | addi r9, r20, 0
	jal r15, fmod | win 1
	lw r19, 0(r16) | lw r20, -40(r30)
.LBB28_5:
	lui r9, 449693 | addi r8, r30, -48 | addi r4, r0, 4 | addi r10, r19, 0
	or r16, r8, r4 | addi r11, r9, -1917 | lui r9, 261702
	addi r12, r9, -208 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lw r21, -48(r30) | lw r17, 0(r16) | addi r16, r0, 0
	addi r9, r17, 0 | addi r8, r21, 0 | addi r11, r16, 0 | addi r10, r16, 0
	jal r15, __gedf2 | win 1
	lui r9, 261632 | addi r11, r16, 0 | lui r10, 785920 | pcmp.i p1, r8, 0, lt | addi r8, r30, -56
	addi r9, r9, 0 | or r22, r8, r4 | addi r18, r10, 0 | addi r10, r17, 0
	psel r12, r18, r9, p1 | addi r9, r21, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -64 | lw r9, -56(r30) | lw r10, 0(r22)
	or r17, r8, r4
	jal r15, __fixdfdi | win 1
	addi r8, r30, -72 | lw r10, 0(r17) | lw r17, -64(r30)
	addi r9, r17, 0 | or r21, r8, r4
	jal r15, __floatdidf | win 1
	lui r9, 345088 | lw r22, -72(r30) | addi r8, r30, -96 | lw r21, 0(r21)
	addi r11, r9, 0 | lui r9, 786322 | or r23, r8, r4 | addi r10, r21, 0
	addi r12, r9, 507 | addi r9, r22, 0
	jal r15, __muldf3 | win 1
	addi r9, r20, 0 | lw r11, -96(r30) | addi r8, r30, -104 | lw r12, 0(r23)
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __adddf3 | win 1
	lui r9, 108070 | lw r20, -104(r30) | addi r8, r30, -88 | addi r10, r21, 0
	addi r11, r9, 817 | lui r9, 777483 | lw r19, 0(r23) | or r23, r8, r4
	addi r12, r9, 1121 | addi r9, r22, 0
	jal r15, __muldf3 | win 1
	addi r9, r20, 0 | lw r11, -88(r30) | addi r8, r30, -112 | lw r12, 0(r23)
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __adddf3 | win 1
	lui r9, 188471 | lw r20, -112(r30) | addi r8, r30, -80 | addi r10, r21, 0
	addi r11, r9, 115 | lui r9, 768562 | lw r19, 0(r23) | or r23, r8, r4
	addi r12, r9, -1654 | addi r9, r22, 0
	jal r15, __muldf3 | win 1
	addi r9, r20, 0 | lw r11, -80(r30) | addi r8, r30, -120 | lw r12, 0(r23)
	or r21, r8, r4 | addi r10, r19, 0
	jal r15, __adddf3 | win 1
	lw r22, -120(r30) | addi r8, r30, -128 | lw r21, 0(r21)
	addi r9, r22, 0 | addi r11, r22, 0 | addi r12, r21, 0 | or r19, r8, r4
	addi r10, r21, 0
	jal r15, __muldf3 | win 1
	lui r9, 459531 | addi r8, r30, -136 | lw r20, -128(r30) | lw r19, 0(r19)
	addi r11, r9, -694 | lui r9, 249493 | or r23, r8, r4 | addi r10, r19, 0
	addi r12, r9, 711 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 947004 | addi r8, r30, -144 | lw r9, -136(r30) | lw r10, 0(r23)
	addi r1, r11, -2017 | lui r11, 775854 | or r23, r8, r4
	addi r12, r11, 2035 | addi r11, r1, 0
	jal r15, __adddf3 | win 1
	lw r11, -144(r30) | addi r8, r30, -152 | lw r12, 0(r23) | addi r9, r20, 0
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 80519 | lui r12, 253537 | addi r8, r30, -160 | lw r9, -152(r30)
	addi r11, r11, -759 | addi r12, r12, 582 | lw r10, 0(r23) | or r23, r8, r4
	jal r15, __adddf3 | win 1
	lw r11, -160(r30) | addi r8, r30, -168 | lw r12, 0(r23) | addi r9, r20, 0
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 425812 | lui r12, 779694 | addi r8, r30, -176 | lw r9, -168(r30)
	addi r11, r11, 1252 | addi r12, r12, 1605 | lw r10, 0(r23) | or r23, r8, r4
	jal r15, __adddf3 | win 1
	lw r11, -176(r30) | addi r8, r30, -184 | lw r12, 0(r23) | addi r9, r20, 0
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 677228 | lui r12, 257138 | addi r8, r30, -192 | lw r9, -184(r30)
	addi r11, r11, 1844 | addi r12, r12, -541 | lw r10, 0(r23) | or r23, r8, r4
	jal r15, __adddf3 | win 1
	lw r11, -192(r30) | addi r8, r30, -200 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 106522 | addi r8, r30, -208 | lw r9, -200(r30) | lw r10, 0(r23)
	addi r2, r11, 26 | lui r11, 783008 | or r23, r8, r4
	addi r12, r11, 416 | addi r11, r2, 0
	jal r15, __adddf3 | win 1
	lw r11, -208(r30) | addi r8, r30, -216 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 69905 | addi r8, r30, -224 | lui r12, 260113 | lw r9, -216(r30)
	addi r11, r11, 273 | addi r12, r12, 273 | lw r10, 0(r23) | or r23, r8, r4
	jal r15, __adddf3 | win 1
	lw r11, -224(r30) | addi r8, r30, -232 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 349525 | addi r8, r30, -240 | lw r9, -232(r30) | lw r10, 0(r23)
	addi r3, r11, 1365 | lui r11, 785493 | or r23, r8, r4
	addi r12, r11, 1365 | addi r11, r3, 0
	jal r15, __adddf3 | win 1
	lw r11, -240(r30) | addi r8, r30, -248 | addi r9, r20, 0 | lw r12, 0(r23)
	or r23, r8, r4 | addi r10, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 261888 | lw r9, -248(r30) | addi r8, r30, -256 | lw r10, 0(r23)
	addi r23, r11, 0 | addi r11, r16, 0 | or r5, r8, r4
	addi r12, r23, 0
	jal r15, __adddf3 | win 1
	lw r11, -256(r30) | addi r9, r22, 0 | addi r8, r30, -264 | lw r12, 0(r5)
	addi r10, r21, 0 | or r5, r8, r4
	jal r15, __muldf3 | win 1
	addi r11, r1, 0 | lui r9, 250542 | addi r8, r30, -272 | addi r10, r19, 0
	addi r12, r9, 2035 | addi r9, r20, 0 | lw r21, -264(r30) | lw r22, 0(r5)
	or r5, r8, r4
	jal r15, __muldf3 | win 1
	lui r11, 691208 | lui r12, 776852 | addi r8, r30, -280 | lw r10, 0(r5)
	addi r11, r11, -867 | addi r12, r12, -1676 | or r1, r8, r4 | lw r9, -272(r30)
	jal r15, __adddf3 | win 1
	lw r11, -280(r30) | addi r8, r30, -288 | addi r10, r19, 0 | lw r12, 0(r1)
	or r1, r8, r4 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 982926 | addi r8, r30, -296 | lui r12, 254495 | lw r10, 0(r1)
	addi r11, r11, -1896 | or r1, r8, r4 | addi r12, r12, -296 | lw r9, -288(r30)
	jal r15, __adddf3 | win 1
	addi r8, r30, -304 | lw r11, -296(r30) | addi r10, r19, 0 | lw r12, 0(r1)
	or r1, r8, r4 | addi r9, r20, 0
	jal r15, __muldf3 | win 1
	lui r11, 751498 | addi r8, r30, -312 | lw r10, 0(r1) | lui r12, 780584
	addi r11, r11, -164 | or r1, r8, r4 | addi r12, r12, -433 | lw r9, -304(r30)
	jal r15, __adddf3 | win 1
	addi r8, r30, -320 | addi r10, r19, 0 | lw r11, -312(r30) | addi r9, r20, 0
	lw r12, 0(r1) | or r1, r8, r4
	jal r15, __muldf3 | win 1
	addi r8, r30, -328 | lui r11, 257952 | lw r10, 0(r1) | lw r9, -320(r30)
	or r1, r8, r4 | addi r12, r11, 416 | addi r11, r2, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -336 | addi r10, r19, 0 | lw r11, -328(r30) | addi r9, r20, 0
	lw r12, 0(r1) | or r1, r8, r4
	jal r15, __muldf3 | win 1
	addi r8, r30, -344 | lw r10, 0(r1) | lui r11, 93207 | lui r12, 783724
	or r1, r8, r4 | addi r11, r11, -1001 | lw r9, -336(r30) | addi r12, r12, 364
	jal r15, __adddf3 | win 1
	addi r8, r30, -352 | addi r10, r19, 0 | addi r9, r20, 0 | lw r11, -344(r30)
	lw r12, 0(r1) | or r1, r8, r4
	jal r15, __muldf3 | win 1
	addi r8, r30, -360 | lw r10, 0(r1) | lui r11, 260693 | lw r9, -352(r30)
	or r1, r8, r4 | addi r12, r11, 1365 | addi r11, r3, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -368 | addi r10, r19, 0 | addi r9, r20, 0 | lw r11, -360(r30)
	lw r12, 0(r1) | or r1, r8, r4
	jal r15, __muldf3 | win 1
	addi r8, r30, -376 | lw r10, 0(r1) | lw r9, -368(r30) | addi r12, r18, 0
	addi r11, r16, 0 | or r1, r8, r4
	jal r15, __adddf3 | win 1
	addi r8, r30, -384 | addi r10, r19, 0 | addi r9, r20, 0 | lw r11, -376(r30)
	or r18, r8, r4 | lw r12, 0(r1)
	jal r15, __muldf3 | win 1
	lw r10, 0(r18) | addi r8, r30, -392 | lw r9, -384(r30) | addi r12, r23, 0
	or r18, r8, r4 | addi r11, r16, 0
	jal r15, __adddf3 | win 1
	addi r10, r0, 3 | lw r8, -392(r30) | lw r9, 0(r18)
	and r10, r17, r10
	beq r10, r16, .LBB28_11
# %bb.6:
	addi r11, r0, 2
	beq r10, r11, .LBB28_9
# %bb.7:
	addi r8, r0, 1
	bne r10, r8, .LBB28_10
# %bb.8:
	lui r8, 524288 | addi r9, r22, 0
	addi r8, r8, 0
	xor r9, r9, r8 | addi r8, r21, 0
	jal r0, .LBB28_11
.LBB28_9:
	lui r10, 524288
	addi r10, r10, 0
	xor r9, r9, r10
	jal r0, .LBB28_11
.LBB28_10:
	addi r8, r21, 0 | addi r9, r22, 0
.LBB28_11:
	jal r15, __truncdfsf2 | win 1
	addi r24, r8, 0 | lw r5, -20(r30) | lw r4, -16(r30)
	lw r3, -12(r30) | lw r2, -8(r30)
	lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.Lfunc_end28:
	.size	cosf, .Lfunc_end28-cosf
                                        # -- End function
	.globl	tanf                            # -- Begin function tanf
	.p2align	2
	.type	tanf,@function
tanf:                                   # @tanf
# %bb.0:
	win 1
	.globl tanf$win
tanf$win:
	addi r20, r24, 0 | addi r9, r0, 4 | addi r8, r30, -40 | sw r1, -4(r30)
	sw r2, -8(r30) | sw r3, -12(r30) | or r16, r8, r9 | addi r9, r20, 0
	sw r4, -16(r30) | sw r5, -20(r30) | addi r14, r30, -784
	sw r6, -24(r30) | sw r7, -28(r30)
	jal r15, __extendsfdf2 | win 1
	lw r18, 0(r16) | addi r8, r0, -1 | lui r9, 524032 | lw r19, -40(r30)
	xor r8, r18, r8 | addi r9, r9, 0
	and r8, r8, r9 | addi r9, r0, 0
	beq r8, r9, .LBB29_10
	jal r0, .LBB29_1
.LBB29_10:
	auipc_hi r8, errno | addi r9, r0, 33 | addi r16, r0, 0
	addi_lo r8, r8, errno | addi r11, r16, 0
	sw r9, 0(r8) | lui r8, 524160
	addi r17, r8, 0
	addi r12, r17, 0
	jal r0, .LBB29_21
.LBB29_1:
	lui r8, 524288 | addi r11, r0, 0 | lui r9, 261888
	addi r8, r8, -1 | addi r12, r9, 0
	and r8, r18, r8
	or r8, r19, r8
	beq r8, r11, .LBB29_2
# %bb.3:
	addi r16, r0, 0 | addi r8, r20, 0 | addi r17, r19, 0
	addi r9, r16, 0
	jal r15, __ltsf2 | win 1
	lui r9, 524288 | pcmp.i p1, r8, 0, lt | lui r8, 266984 | addi r10, r16, 0 | addi r16, r18, 0
	addi r9, r9, 0 | addi r11, r8, 1152 | addi r8, r19, 0
	xor r9, r18, r9
	psel r9, r9, r18, p1 | jalwp r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB29_5
# %bb.4:
	addi r9, r0, 4 | addi r8, r30, -48 | addi r10, r18, 0
	or r16, r8, r9 | lui r9, 345155
	addi r11, r9, -744 | lui r9, 262546
	addi r12, r9, 507 | addi r9, r19, 0
	jal r15, fmod | win 1
	lw r16, 0(r16) | lw r17, -48(r30)
.LBB29_5:
	lui r9, 449693 | addi r8, r30, -56 | addi r7, r0, 4 | addi r10, r16, 0
	or r21, r8, r7 | addi r11, r9, -1917 | lui r9, 261702
	addi r12, r9, -208 | addi r9, r17, 0
	jal r15, __muldf3 | win 1
	lw r22, 0(r21) | lw r1, -56(r30) | addi r21, r0, 0
	addi r9, r22, 0 | addi r8, r1, 0 | addi r11, r21, 0 | addi r10, r21, 0
	jal r15, __gedf2 | win 1
	lui r9, 261632 | addi r11, r21, 0 | lui r10, 785920 | pcmp.i p1, r8, 0, lt | addi r8, r30, -64
	addi r9, r9, 0 | or r2, r8, r7 | addi r23, r10, 0 | addi r10, r22, 0
	psel r12, r23, r9, p1 | addi r9, r1, 0
	jal r15, __adddf3 | win 1
	lw r9, -64(r30) | addi r8, r30, -72 | lw r10, 0(r2)
	or r22, r8, r7
	jal r15, __fixdfdi | win 1
	lw r9, -72(r30) | addi r8, r30, -80 | lw r10, 0(r22)
	sw r9, -772(r30) | or r1, r8, r7
	jal r15, __floatdidf | win 1
	lui r9, 345088 | lw r2, -80(r30) | addi r8, r30, -104 | lw r1, 0(r1)
	addi r11, r9, 0 | lui r9, 786322 | or r3, r8, r7 | addi r10, r1, 0
	addi r12, r9, 507 | addi r9, r2, 0
	jal r15, __muldf3 | win 1
	addi r9, r17, 0 | lw r11, -104(r30) | addi r8, r30, -112 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r16, 0
	jal r15, __adddf3 | win 1
	lui r9, 108070 | lw r17, -112(r30) | addi r8, r30, -96 | lw r16, 0(r3)
	addi r11, r9, 817 | lui r9, 777483 | or r3, r8, r7 | addi r10, r1, 0
	addi r12, r9, 1121 | addi r9, r2, 0
	jal r15, __muldf3 | win 1
	addi r9, r17, 0 | lw r11, -96(r30) | addi r8, r30, -120 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r16, 0
	jal r15, __adddf3 | win 1
	lui r9, 188471 | lw r17, -120(r30) | addi r8, r30, -88 | lw r16, 0(r3)
	addi r11, r9, 115 | lui r9, 768562 | or r3, r8, r7 | addi r10, r1, 0
	addi r12, r9, -1654 | addi r9, r2, 0
	jal r15, __muldf3 | win 1
	addi r9, r17, 0 | lw r11, -88(r30) | addi r8, r30, -128 | lw r12, 0(r3)
	or r1, r8, r7 | addi r10, r16, 0
	jal r15, __adddf3 | win 1
	lw r17, -128(r30) | addi r8, r30, -136 | lw r16, 0(r1)
	addi r9, r17, 0 | addi r11, r17, 0 | addi r12, r16, 0 | or r1, r8, r7
	addi r10, r16, 0
	jal r15, __muldf3 | win 1
	lui r9, 459531 | addi r8, r30, -144 | lw r2, -136(r30) | lw r1, 0(r1)
	addi r11, r9, -694 | lui r9, 249493 | or r3, r8, r7 | addi r10, r1, 0
	addi r12, r9, 711 | addi r9, r2, 0
	jal r15, __muldf3 | win 1
	lui r11, 947004 | addi r8, r30, -152 | lw r9, -144(r30) | lw r10, 0(r3)
	addi r4, r11, -2017 | lui r11, 775854 | or r3, r8, r7
	addi r12, r11, 2035 | addi r11, r4, 0
	jal r15, __adddf3 | win 1
	lw r11, -152(r30) | addi r8, r30, -160 | lw r12, 0(r3) | addi r9, r2, 0
	or r3, r8, r7 | addi r10, r1, 0
	jal r15, __muldf3 | win 1
	lui r11, 80519 | lui r12, 253537 | addi r8, r30, -168 | lw r9, -160(r30)
	addi r11, r11, -759 | addi r12, r12, 582 | lw r10, 0(r3) | or r3, r8, r7
	jal r15, __adddf3 | win 1
	lw r11, -168(r30) | addi r8, r30, -176 | lw r12, 0(r3) | addi r9, r2, 0
	or r3, r8, r7 | addi r10, r1, 0
	jal r15, __muldf3 | win 1
	lui r11, 425812 | lui r12, 779694 | addi r8, r30, -184 | lw r9, -176(r30)
	addi r11, r11, 1252 | addi r12, r12, 1605 | lw r10, 0(r3) | or r3, r8, r7
	jal r15, __adddf3 | win 1
	lw r11, -184(r30) | addi r8, r30, -192 | lw r12, 0(r3) | addi r9, r2, 0
	or r3, r8, r7 | addi r10, r1, 0
	jal r15, __muldf3 | win 1
	lui r11, 677228 | lui r12, 257138 | addi r8, r30, -200 | lw r9, -192(r30)
	addi r11, r11, 1844 | addi r12, r12, -541 | lw r10, 0(r3) | or r3, r8, r7
	jal r15, __adddf3 | win 1
	lw r11, -200(r30) | addi r8, r30, -208 | addi r9, r2, 0 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r1, 0
	jal r15, __muldf3 | win 1
	lui r11, 106522 | addi r8, r30, -216 | lw r9, -208(r30) | lw r10, 0(r3)
	addi r5, r11, 26 | lui r11, 783008 | or r3, r8, r7
	addi r12, r11, 416 | addi r11, r5, 0
	jal r15, __adddf3 | win 1
	lw r11, -216(r30) | addi r8, r30, -224 | addi r9, r2, 0 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r1, 0
	jal r15, __muldf3 | win 1
	lui r11, 69905 | addi r8, r30, -232 | lui r12, 260113 | lw r9, -224(r30)
	addi r11, r11, 273 | addi r12, r12, 273 | lw r10, 0(r3) | or r3, r8, r7
	jal r15, __adddf3 | win 1
	lw r11, -232(r30) | addi r8, r30, -240 | addi r9, r2, 0 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r1, 0
	jal r15, __muldf3 | win 1
	lui r11, 349525 | addi r8, r30, -248 | lw r9, -240(r30) | lw r10, 0(r3)
	addi r6, r11, 1365 | lui r11, 785493 | or r3, r8, r7
	addi r12, r11, 1365 | addi r11, r6, 0
	jal r15, __adddf3 | win 1
	lw r11, -248(r30) | addi r8, r30, -256 | addi r9, r2, 0 | lw r12, 0(r3)
	or r3, r8, r7 | addi r10, r1, 0
	jal r15, __muldf3 | win 1
	lui r11, 261888 | lw r9, -256(r30) | addi r8, r30, -264 | lw r10, 0(r3)
	addi r3, r11, 0 | addi r11, r21, 0 | or r22, r8, r7
	addi r12, r3, 0
	jal r15, __adddf3 | win 1
	lw r11, -264(r30) | addi r9, r17, 0 | addi r8, r30, -272 | lw r12, 0(r22)
	addi r10, r16, 0 | or r22, r8, r7
	jal r15, __muldf3 | win 1
	addi r11, r4, 0 | lui r9, 250542 | addi r8, r30, -280 | addi r10, r1, 0
	addi r12, r9, 2035 | addi r9, r2, 0 | lw r16, -272(r30) | lw r17, 0(r22)
	or r22, r8, r7
	jal r15, __muldf3 | win 1
	lui r11, 691208 | lui r12, 776852 | addi r8, r30, -288 | lw r10, 0(r22)
	addi r11, r11, -867 | addi r12, r12, -1676 | or r22, r8, r7 | lw r9, -280(r30)
	jal r15, __adddf3 | win 1
	lw r11, -288(r30) | addi r8, r30, -296 | addi r10, r1, 0 | lw r12, 0(r22)
	or r22, r8, r7 | addi r9, r2, 0
	jal r15, __muldf3 | win 1
	lui r11, 982926 | addi r8, r30, -304 | lui r12, 254495 | lw r10, 0(r22)
	addi r11, r11, -1896 | or r22, r8, r7 | addi r12, r12, -296 | lw r9, -296(r30)
	jal r15, __adddf3 | win 1
	lw r11, -304(r30) | addi r8, r30, -312 | addi r10, r1, 0 | lw r12, 0(r22)
	or r22, r8, r7 | addi r9, r2, 0
	jal r15, __muldf3 | win 1
	lui r11, 751498 | addi r8, r30, -320 | lw r10, 0(r22) | lui r12, 780584
	addi r11, r11, -164 | or r22, r8, r7 | addi r12, r12, -433 | lw r9, -312(r30)
	jal r15, __adddf3 | win 1
	lw r11, -320(r30) | addi r8, r30, -328 | addi r10, r1, 0 | addi r9, r2, 0
	lw r12, 0(r22) | or r22, r8, r7
	jal r15, __muldf3 | win 1
	lui r11, 257952 | addi r8, r30, -336 | lw r10, 0(r22) | lw r9, -328(r30)
	or r22, r8, r7 | addi r12, r11, 416 | addi r11, r5, 0
	jal r15, __adddf3 | win 1
	lw r11, -336(r30) | addi r8, r30, -344 | addi r10, r1, 0 | addi r9, r2, 0
	lw r12, 0(r22) | or r22, r8, r7
	jal r15, __muldf3 | win 1
	lui r11, 93207 | addi r8, r30, -352 | lw r10, 0(r22) | lui r12, 783724
	addi r11, r11, -1001 | or r22, r8, r7 | lw r9, -344(r30) | addi r12, r12, 364
	jal r15, __adddf3 | win 1
	addi r8, r30, -360 | lw r11, -352(r30) | addi r10, r1, 0 | addi r9, r2, 0
	lw r12, 0(r22) | or r22, r8, r7
	jal r15, __muldf3 | win 1
	lui r11, 260693 | addi r8, r30, -368 | lw r10, 0(r22) | lw r9, -360(r30)
	or r22, r8, r7 | addi r12, r11, 1365 | addi r11, r6, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -376 | addi r10, r1, 0 | lw r11, -368(r30) | addi r9, r2, 0
	lw r12, 0(r22) | or r22, r8, r7
	jal r15, __muldf3 | win 1
	addi r8, r30, -384 | addi r11, r21, 0 | lw r10, 0(r22) | lw r9, -376(r30)
	or r22, r8, r7 | addi r12, r23, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -392 | addi r10, r1, 0 | lw r11, -384(r30) | addi r9, r2, 0
	lw r12, 0(r22) | or r22, r8, r7
	jal r15, __muldf3 | win 1
	addi r11, r21, 0 | lw r10, 0(r22) | addi r8, r30, -400 | lw r9, -392(r30)
	or r22, r8, r7 | addi r12, r3, 0
	jal r15, __adddf3 | win 1
	lw r11, -772(r30) | addi r10, r0, 3 | lw r8, -400(r30)
	and r10, r11, r10 | lw r9, 0(r22)
	beq r10, r21, .LBB29_12
# %bb.6:
	addi r11, r0, 2
	beq r10, r11, .LBB29_11
# %bb.7:
	addi r11, r0, 1
	bne r10, r11, .LBB29_9
# %bb.8:
	addi r16, r8, 0 | addi r17, r9, 0
	jal r0, .LBB29_12
.LBB29_2:
	addi r16, r19, 0 | addi r17, r18, 0
	jal r0, .LBB29_21
.LBB29_9:
	lui r10, 524288 | addi r16, r8, 0
	addi r10, r10, 0
	xor r17, r9, r10
	jal r0, .LBB29_12
.LBB29_11:
	lui r8, 524288
	addi r8, r8, 0
	xor r17, r17, r8
.LBB29_12:
	addi r21, r0, 0 | addi r8, r20, 0
	addi r9, r21, 0
	jal r15, __ltsf2 | win 1
	lui r9, 524288 | pcmp.i p1, r8, 0, lt | lui r8, 266984 | addi r10, r21, 0
	addi r9, r9, 0 | addi r11, r8, 1152 | addi r8, r19, 0
	xor r9, r18, r9
	psel r9, r9, r18, p1 | jalwp r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB29_14
# %bb.13:
	addi r9, r0, 4 | addi r8, r30, -408 | addi r10, r18, 0
	or r20, r8, r9 | lui r9, 345155
	addi r11, r9, -744 | lui r9, 262546
	addi r12, r9, 507 | addi r9, r19, 0
	jal r15, fmod | win 1
	lw r18, 0(r20) | lw r19, -408(r30)
.LBB29_14:
	lui r9, 449693 | addi r8, r30, -416 | addi r6, r0, 4 | addi r10, r18, 0
	or r20, r8, r6 | addi r11, r9, -1917 | lui r9, 261702
	addi r12, r9, -208 | addi r9, r19, 0
	jal r15, __muldf3 | win 1
	lw r23, -416(r30) | lw r21, 0(r20) | addi r20, r0, 0
	addi r9, r21, 0 | addi r8, r23, 0 | addi r11, r20, 0 | addi r10, r20, 0
	jal r15, __gedf2 | win 1
	lui r9, 261632 | addi r11, r20, 0 | lui r10, 785920 | pcmp.i p1, r8, 0, lt | addi r8, r30, -424
	addi r9, r9, 0 | or r1, r8, r6 | addi r22, r10, 0 | addi r10, r21, 0
	psel r12, r22, r9, p1 | addi r9, r23, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -432 | lw r9, -424(r30) | lw r10, 0(r1)
	or r21, r8, r6
	jal r15, __fixdfdi | win 1
	addi r8, r30, -440 | lw r10, 0(r21) | lw r21, -432(r30)
	addi r9, r21, 0 | or r23, r8, r6
	jal r15, __floatdidf | win 1
	lui r9, 345088 | lw r1, -440(r30) | addi r8, r30, -464 | lw r23, 0(r23)
	addi r11, r9, 0 | lui r9, 786322 | or r2, r8, r6 | addi r10, r23, 0
	addi r12, r9, 507 | addi r9, r1, 0
	jal r15, __muldf3 | win 1
	addi r9, r19, 0 | lw r11, -464(r30) | addi r8, r30, -472 | lw r12, 0(r2)
	or r2, r8, r6 | addi r10, r18, 0
	jal r15, __adddf3 | win 1
	lui r9, 108070 | lw r19, -472(r30) | addi r8, r30, -456 | addi r10, r23, 0
	addi r11, r9, 817 | lui r9, 777483 | lw r18, 0(r2) | or r2, r8, r6
	addi r12, r9, 1121 | addi r9, r1, 0
	jal r15, __muldf3 | win 1
	addi r9, r19, 0 | lw r11, -456(r30) | addi r8, r30, -480 | lw r12, 0(r2)
	or r2, r8, r6 | addi r10, r18, 0
	jal r15, __adddf3 | win 1
	lui r9, 188471 | lw r19, -480(r30) | addi r8, r30, -448 | addi r10, r23, 0
	addi r11, r9, 115 | lui r9, 768562 | lw r18, 0(r2) | or r2, r8, r6
	addi r12, r9, -1654 | addi r9, r1, 0
	jal r15, __muldf3 | win 1
	addi r9, r19, 0 | lw r11, -448(r30) | addi r8, r30, -488 | lw r12, 0(r2)
	or r23, r8, r6 | addi r10, r18, 0
	jal r15, __adddf3 | win 1
	lw r1, -488(r30) | addi r8, r30, -496 | lw r23, 0(r23)
	addi r9, r1, 0 | addi r11, r1, 0 | addi r12, r23, 0 | or r18, r8, r6
	addi r10, r23, 0
	jal r15, __muldf3 | win 1
	lui r9, 459531 | addi r8, r30, -504 | lw r19, -496(r30) | lw r18, 0(r18)
	addi r11, r9, -694 | lui r9, 249493 | or r2, r8, r6 | addi r10, r18, 0
	addi r12, r9, 711 | addi r9, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 947004 | addi r8, r30, -512 | lw r9, -504(r30) | lw r10, 0(r2)
	addi r3, r11, -2017 | lui r11, 775854 | or r2, r8, r6
	addi r12, r11, 2035 | addi r11, r3, 0
	jal r15, __adddf3 | win 1
	lw r11, -512(r30) | addi r8, r30, -520 | lw r12, 0(r2) | addi r9, r19, 0
	or r2, r8, r6 | addi r10, r18, 0
	jal r15, __muldf3 | win 1
	lui r11, 80519 | lui r12, 253537 | addi r8, r30, -528 | lw r9, -520(r30)
	addi r11, r11, -759 | addi r12, r12, 582 | lw r10, 0(r2) | or r2, r8, r6
	jal r15, __adddf3 | win 1
	lw r11, -528(r30) | addi r8, r30, -536 | lw r12, 0(r2) | addi r9, r19, 0
	or r2, r8, r6 | addi r10, r18, 0
	jal r15, __muldf3 | win 1
	lui r11, 425812 | lui r12, 779694 | addi r8, r30, -544 | lw r9, -536(r30)
	addi r11, r11, 1252 | addi r12, r12, 1605 | lw r10, 0(r2) | or r2, r8, r6
	jal r15, __adddf3 | win 1
	lw r11, -544(r30) | addi r8, r30, -552 | lw r12, 0(r2) | addi r9, r19, 0
	or r2, r8, r6 | addi r10, r18, 0
	jal r15, __muldf3 | win 1
	lui r11, 677228 | lui r12, 257138 | addi r8, r30, -560 | lw r9, -552(r30)
	addi r11, r11, 1844 | addi r12, r12, -541 | lw r10, 0(r2) | or r2, r8, r6
	jal r15, __adddf3 | win 1
	lw r11, -560(r30) | addi r8, r30, -568 | addi r9, r19, 0 | lw r12, 0(r2)
	or r2, r8, r6 | addi r10, r18, 0
	jal r15, __muldf3 | win 1
	lui r11, 106522 | addi r8, r30, -576 | lw r9, -568(r30) | lw r10, 0(r2)
	addi r4, r11, 26 | lui r11, 783008 | or r2, r8, r6
	addi r12, r11, 416 | addi r11, r4, 0
	jal r15, __adddf3 | win 1
	lw r11, -576(r30) | addi r8, r30, -584 | addi r9, r19, 0 | lw r12, 0(r2)
	or r2, r8, r6 | addi r10, r18, 0
	jal r15, __muldf3 | win 1
	lui r11, 69905 | addi r8, r30, -592 | lui r12, 260113 | lw r9, -584(r30)
	addi r11, r11, 273 | addi r12, r12, 273 | lw r10, 0(r2) | or r2, r8, r6
	jal r15, __adddf3 | win 1
	lw r11, -592(r30) | addi r8, r30, -600 | addi r9, r19, 0 | lw r12, 0(r2)
	or r2, r8, r6 | addi r10, r18, 0
	jal r15, __muldf3 | win 1
	lui r11, 349525 | addi r8, r30, -608 | lw r9, -600(r30) | lw r10, 0(r2)
	addi r5, r11, 1365 | lui r11, 785493 | or r2, r8, r6
	addi r12, r11, 1365 | addi r11, r5, 0
	jal r15, __adddf3 | win 1
	lw r11, -608(r30) | addi r8, r30, -616 | addi r9, r19, 0 | lw r12, 0(r2)
	or r2, r8, r6 | addi r10, r18, 0
	jal r15, __muldf3 | win 1
	lui r11, 261888 | lw r9, -616(r30) | addi r8, r30, -624 | lw r10, 0(r2)
	addi r2, r11, 0 | addi r11, r20, 0 | or r7, r8, r6
	addi r12, r2, 0
	jal r15, __adddf3 | win 1
	lw r11, -624(r30) | addi r9, r1, 0 | addi r8, r30, -632 | lw r12, 0(r7)
	addi r10, r23, 0 | or r7, r8, r6
	jal r15, __muldf3 | win 1
	addi r11, r3, 0 | lui r9, 250542 | addi r8, r30, -640 | addi r10, r18, 0
	addi r12, r9, 2035 | addi r9, r19, 0 | lw r23, -632(r30) | lw r1, 0(r7)
	or r7, r8, r6
	jal r15, __muldf3 | win 1
	lui r11, 691208 | lui r12, 776852 | addi r8, r30, -648 | lw r10, 0(r7)
	addi r11, r11, -867 | addi r12, r12, -1676 | or r3, r8, r6 | lw r9, -640(r30)
	jal r15, __adddf3 | win 1
	lw r11, -648(r30) | addi r8, r30, -656 | addi r10, r18, 0 | lw r12, 0(r3)
	or r3, r8, r6 | addi r9, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 982926 | addi r8, r30, -664 | lui r12, 254495 | lw r10, 0(r3)
	addi r11, r11, -1896 | or r3, r8, r6 | addi r12, r12, -296 | lw r9, -656(r30)
	jal r15, __adddf3 | win 1
	addi r8, r30, -672 | lw r11, -664(r30) | addi r10, r18, 0 | lw r12, 0(r3)
	or r3, r8, r6 | addi r9, r19, 0
	jal r15, __muldf3 | win 1
	lui r11, 751498 | addi r8, r30, -680 | lw r10, 0(r3) | lui r12, 780584
	addi r11, r11, -164 | or r3, r8, r6 | addi r12, r12, -433 | lw r9, -672(r30)
	jal r15, __adddf3 | win 1
	addi r8, r30, -688 | addi r10, r18, 0 | lw r11, -680(r30) | addi r9, r19, 0
	lw r12, 0(r3) | or r3, r8, r6
	jal r15, __muldf3 | win 1
	addi r8, r30, -696 | lui r11, 257952 | lw r10, 0(r3) | lw r9, -688(r30)
	or r3, r8, r6 | addi r12, r11, 416 | addi r11, r4, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -704 | addi r10, r18, 0 | lw r11, -696(r30) | addi r9, r19, 0
	lw r12, 0(r3) | or r3, r8, r6
	jal r15, __muldf3 | win 1
	addi r8, r30, -712 | lw r10, 0(r3) | lui r11, 93207 | lui r12, 783724
	or r3, r8, r6 | addi r11, r11, -1001 | lw r9, -704(r30) | addi r12, r12, 364
	jal r15, __adddf3 | win 1
	addi r8, r30, -720 | addi r10, r18, 0 | addi r9, r19, 0 | lw r11, -712(r30)
	lw r12, 0(r3) | or r3, r8, r6
	jal r15, __muldf3 | win 1
	addi r8, r30, -728 | lw r10, 0(r3) | lui r11, 260693 | lw r9, -720(r30)
	or r3, r8, r6 | addi r12, r11, 1365 | addi r11, r5, 0
	jal r15, __adddf3 | win 1
	addi r8, r30, -736 | addi r10, r18, 0 | addi r9, r19, 0 | lw r11, -728(r30)
	lw r12, 0(r3) | or r3, r8, r6
	jal r15, __muldf3 | win 1
	addi r8, r30, -744 | lw r10, 0(r3) | lw r9, -736(r30) | addi r12, r22, 0
	addi r11, r20, 0 | or r3, r8, r6
	jal r15, __adddf3 | win 1
	addi r8, r30, -752 | addi r10, r18, 0 | addi r9, r19, 0 | lw r11, -744(r30)
	or r22, r8, r6 | lw r12, 0(r3)
	jal r15, __muldf3 | win 1
	lw r10, 0(r22) | addi r8, r30, -760 | lw r9, -752(r30) | addi r12, r2, 0
	or r18, r8, r6 | addi r11, r20, 0
	jal r15, __adddf3 | win 1
	addi r10, r0, 3 | lw r8, -760(r30) | lw r9, 0(r18)
	and r10, r21, r10
	beq r10, r20, .LBB29_15
# %bb.16:
	addi r11, r0, 2
	beq r10, r11, .LBB29_19
# %bb.17:
	addi r8, r0, 1
	bne r10, r8, .LBB29_20
# %bb.18:
	lui r8, 524288 | addi r12, r1, 0 | addi r11, r23, 0
	addi r8, r8, 0
	xor r12, r12, r8
	jal r0, .LBB29_21
.LBB29_19:
	lui r10, 524288 | addi r11, r8, 0
	addi r10, r10, 0
	xor r12, r9, r10
	jal r0, .LBB29_21
.LBB29_15:
	addi r11, r8, 0 | addi r12, r9, 0
	jal r0, .LBB29_21
.LBB29_20:
	addi r12, r1, 0 | addi r11, r23, 0
.LBB29_21:
	addi r9, r0, 4 | addi r8, r30, -768 | addi r10, r17, 0
	or r18, r8, r9 | addi r9, r16, 0
	jal r15, __divdf3 | win 1
	lw r8, -768(r30) | lw r9, 0(r18)
	jal r15, __truncdfsf2 | win 1
	addi r24, r8, 0 | lw r7, -28(r30) | lw r6, -24(r30)
	lw r5, -20(r30) | lw r4, -16(r30)
	lw r3, -12(r30) | lw r2, -8(r30)
	lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.Lfunc_end29:
	.size	tanf, .Lfunc_end29-tanf
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
