	.text
	.file	"math.c"
	.globl	fabs                            # -- Begin function fabs
	.p2align	2
	.type	fabs,@function
fabs:                                   # @fabs
# %bb.0:
	win 1
	lui r8, 524288 | 	addi r14, r30, 0 | 	sw r25, 0(r24)
	addi r8, r8, -1
	and r8, r26, r8
	sw r8, 4(r24)
	win -1
	jalr r0, r15, 0
.Lfunc_end0:
	.size	fabs, .Lfunc_end0-fabs
                                        # -- End function
	.globl	fabsf                           # -- Begin function fabsf
	.p2align	2
	.type	fabsf,@function
fabsf:                                  # @fabsf
# %bb.0:
	win 1
	lui r8, 524288 | 	addi r14, r30, 0
	addi r8, r8, -1
	and r24, r24, r8
	win -1
	jalr r0, r15, 0
.Lfunc_end1:
	.size	fabsf, .Lfunc_end1-fabsf
                                        # -- End function
	.globl	copysign                        # -- Begin function copysign
	.p2align	2
	.type	copysign,@function
copysign:                               # @copysign
# %bb.0:
	win 1
	lui r8, 524288 | 	addi r14, r30, 0 | 	sw r25, 0(r24)
	addi r9, r8, -1 | 	addi r8, r8, 0
	and r9, r26, r9 | 	and r8, r28, r8
	or r8, r8, r9
	sw r8, 4(r24)
	win -1
	jalr r0, r15, 0
.Lfunc_end2:
	.size	copysign, .Lfunc_end2-copysign
                                        # -- End function
	.globl	copysignf                       # -- Begin function copysignf
	.p2align	2
	.type	copysignf,@function
copysignf:                              # @copysignf
# %bb.0:
	win 1
	lui r8, 524288 | 	addi r14, r30, 0
	addi r9, r8, -1 | 	addi r8, r8, 0
	and r9, r24, r9 | 	and r8, r25, r8
	or r24, r8, r9
	win -1
	jalr r0, r15, 0
.Lfunc_end3:
	.size	copysignf, .Lfunc_end3-copysignf
                                        # -- End function
	.globl	floor                           # -- Begin function floor
	.p2align	2
	.type	floor,@function
floor:                                  # @floor
# %bb.0:
	win 1
	addi r8, r0, 20 | 	addi r9, r0, 2047 | 	addi r14, r30, -32 | 	sw r1, -4(r30)
	srl r8, r26, r8 | 	sw r2, -8(r30) | 	sw r3, -12(r30)
	and r8, r8, r9 | 	addi r9, r0, 1074 | 	sw r4, -16(r30) | 	sw r5, -20(r30)
	bltu r9, r8, .LBB4_8
# %bb.1:
	addi r9, r0, 1022
	bltu r9, r8, .LBB4_4
# %bb.2:
	lui r8, 524288 | 	addi r9, r0, 0
	addi r8, r8, -1
	and r8, r26, r8
	or r8, r25, r8
	beq r8, r9, .LBB4_8
# %bb.3:
	lui r8, 786176 | 	addi r25, r0, 0 | 	pcmp.i p1, r26, 0, lt
	addi r8, r8, 0
	psel r26, r25, r8, !p1 | 	jal r0, .LBB4_8
.LBB4_4:
	addi r9, r0, 1075 | 	addi r1, r0, 0 | 	addi r2, r26, 0 | 	addi r3, r25, 0
	addi r10, r1, 0 | 	sub r11, r9, r8 | 	addi r9, r0, 4 | 	addi r8, r30, -32
	or r5, r8, r9 | 	addi r9, r0, 1 | 	addi r4, r24, 0 | 	jal r15, __ashldi3
	lw r9, -32(r30) | 	lw r8, 0(r5) | 	addi r11, r0, -1 | 	addi r25, r3, 0
	sub r10, r9, r1 | 	addi r26, r2, 0 | 	add r11, r9, r11 | 	addi r24, r4, 0
	sltiu r10, r10, 1 | 	and r11, r11, r25
	sub r10, r8, r10
	and r10, r10, r26
	or r10, r11, r10
	beq r10, r1, .LBB4_8
# %bb.5:
	addi r10, r0, 0
	sub r11, r9, r10
	sltu r11, r0, r11
	add r11, r8, r11
	sub r12, r10, r11 | 	sub r10, r10, r9
	and r11, r10, r25 | 	and r10, r12, r26 | 	addi r12, r0, -1
	blt r12, r26, .LBB4_7
	jal r0, .LBB4_6
.LBB4_7:
	addi r25, r11, 0 | 	addi r26, r10, 0
.LBB4_8:
	sw r25, 0(r24) | 	sw r26, 4(r24)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.LBB4_6:
	add r25, r11, r9 | 	add r8, r10, r8
	sltu r9, r25, r11
	add r26, r8, r9 | 	jal r0, .LBB4_8
.Lfunc_end4:
	.size	floor, .Lfunc_end4-floor
                                        # -- End function
	.globl	ceil                            # -- Begin function ceil
	.p2align	2
	.type	ceil,@function
ceil:                                   # @ceil
# %bb.0:
	win 1
	addi r8, r0, 20 | 	addi r9, r0, 2047 | 	addi r14, r30, -32 | 	sw r1, -4(r30)
	srl r8, r26, r8 | 	sw r2, -8(r30) | 	sw r3, -12(r30)
	and r8, r8, r9 | 	addi r9, r0, 1074 | 	sw r4, -16(r30) | 	sw r5, -20(r30)
	bltu r9, r8, .LBB5_6
# %bb.1:
	addi r9, r0, 1022
	bltu r9, r8, .LBB5_4
# %bb.2:
	lui r8, 524288 | 	addi r9, r0, 0
	addi r8, r8, -1
	and r8, r26, r8
	or r8, r25, r8
	beq r8, r9, .LBB5_6
# %bb.3:
	lui r8, 524288 | 	lui r9, 261888 | 	pcmp.i p1, r26, 0, lt | 	addi r25, r0, 0
	addi r8, r8, 0 | 	addi r9, r9, 0
	psel r26, r9, r8, !p1 | 	jal r0, .LBB5_6
.LBB5_4:
	addi r9, r0, 1075 | 	addi r1, r0, 0 | 	addi r2, r26, 0 | 	addi r3, r25, 0
	addi r10, r1, 0 | 	sub r11, r9, r8 | 	addi r8, r30, -32 | 	addi r9, r0, 4
	or r5, r8, r9 | 	addi r9, r0, 1 | 	addi r4, r24, 0 | 	jal r15, __ashldi3
	lw r8, -32(r30) | 	lw r9, 0(r5) | 	addi r11, r0, -1 | 	addi r25, r3, 0
	sub r10, r8, r1 | 	addi r26, r2, 0 | 	add r11, r8, r11 | 	addi r24, r4, 0
	sltiu r10, r10, 1 | 	and r11, r11, r25
	sub r10, r9, r10
	and r10, r10, r26
	or r10, r11, r10
	beq r10, r1, .LBB5_6
# %bb.5:
	addi r10, r0, 0 | 	pcmp.i p2, r26, 0, lt | 	pcmp.i p1, r26, 0, lt
	sub r12, r8, r10 | 	sub r11, r10, r8 | 	psel r8, r10, r8, p2
	sltu r12, r0, r12 | 	and r11, r11, r25
	add r12, r9, r12 | 	psel r9, r10, r9, p1 | 	add r25, r11, r8
	sub r12, r10, r12 | 	sltu r8, r25, r11
	and r12, r12, r26
	add r9, r12, r9
	add r26, r9, r8
.LBB5_6:
	sw r25, 0(r24) | 	sw r26, 4(r24)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end5:
	.size	ceil, .Lfunc_end5-ceil
                                        # -- End function
	.globl	trunc                           # -- Begin function trunc
	.p2align	2
	.type	trunc,@function
trunc:                                  # @trunc
# %bb.0:
	win 1
	addi r8, r0, 20 | 	addi r9, r0, 2047 | 	addi r14, r30, -32 | 	sw r1, -4(r30)
	srl r8, r26, r8 | 	sw r2, -8(r30) | 	sw r3, -12(r30)
	and r8, r8, r9 | 	addi r9, r0, 1074 | 	sw r4, -16(r30)
	bltu r9, r8, .LBB6_4
# %bb.1:
	addi r9, r0, 1022
	bltu r9, r8, .LBB6_3
# %bb.2:
	lui r8, 524288 | 	addi r25, r0, 0
	addi r8, r8, 0
	and r26, r26, r8 | 	jal r0, .LBB6_4
.LBB6_3:
	addi r9, r0, 1075 | 	addi r1, r26, 0 | 	addi r2, r25, 0 | 	addi r3, r24, 0
	sub r11, r9, r8 | 	addi r9, r0, 4 | 	addi r8, r30, -24
	or r4, r8, r9 | 	addi r9, r0, -1
	addi r10, r9, 0 | 	jal r15, __ashldi3
	addi r25, r2, 0 | 	addi r26, r1, 0 | 	lw r8, 0(r4) | 	lw r9, -24(r30)
	addi r24, r3, 0 | 	and r26, r8, r26 | 	and r25, r9, r25
.LBB6_4:
	sw r25, 0(r24) | 	sw r26, 4(r24)
	lw r4, -16(r30) | 	lw r3, -12(r30)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end6:
	.size	trunc, .Lfunc_end6-trunc
                                        # -- End function
	.globl	round                           # -- Begin function round
	.p2align	2
	.type	round,@function
round:                                  # @round
# %bb.0:
	win 1
	lui r8, 261632 | 	lui r10, 262656 | 	addi r9, r0, 0 | 	addi r14, r30, -64
	addi r8, r8, 0 | 	addi r10, r10, 0 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	add r10, r8, r10 | 	sw r3, -12(r30) | 	sw r4, -16(r30)
	sw r5, -20(r30) | 	sw r6, -24(r30) | 	and r1, r26, r10 | 	lui r10, 524288
	addi r10, r10, -1 | 	sw r7, -28(r30)
	and r2, r26, r10 | 	addi r10, r0, 20
	srl r3, r2, r10 | 	or r10, r25, r2
	beq r10, r9, .LBB7_7
# %bb.1:
	addi r9, r0, 1074
	bltu r9, r3, .LBB7_7
# %bb.2:
	addi r9, r0, 1022
	bltu r9, r3, .LBB7_6
# %bb.3:
	sltu r9, r2, r8 | 	addi r10, r0, 1 | 	pcmp.r p1, r2, r8, eq
	xori r9, r9, 1
	psel r9, r10, r9, p1
	and r9, r9, r10 | 	addi r10, r0, 0
	bne r9, r10, .LBB7_5
# %bb.4:
	lui r8, 524288 | 	addi r25, r0, 0
	addi r8, r8, 0
	and r26, r26, r8 | 	jal r0, .LBB7_7
.LBB7_5:
	lui r9, 256 | 	add r8, r8, r1 | 	addi r25, r0, 0
	addi r9, r9, 0
	add r26, r8, r9 | 	jal r0, .LBB7_7
.LBB7_6:
	addi r8, r0, 1075 | 	addi r9, r0, -1 | 	addi r5, r0, 4 | 	addi r7, r25, 0
	addi r10, r9, 0 | 	sub r11, r8, r3 | 	addi r8, r30, -40 | 	addi r4, r24, 0
	or r6, r8, r5 | 	jal r15, __ashldi3
	lw r8, -40(r30) | 	addi r9, r0, 1 | 	addi r10, r0, 0 | 	lw r6, 0(r6)
	sw r8, -52(r30) | 	addi r8, r0, 1074
	sub r11, r8, r3 | 	addi r8, r30, -48
	or r3, r8, r5 | 	jal r15, __ashldi3
	lw r9, -48(r30) | 	lw r8, 0(r3) | 	addi r24, r4, 0
	add r10, r9, r7 | 	add r8, r8, r2
	sltu r9, r10, r9
	add r8, r8, r9 | 	lw r9, -52(r30)
	and r8, r8, r6 | 	and r25, r10, r9
	or r26, r8, r1
.LBB7_7:
	sw r25, 0(r24) | 	sw r26, 4(r24)
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end7:
	.size	round, .Lfunc_end7-round
                                        # -- End function
	.globl	floorf                          # -- Begin function floorf
	.p2align	2
	.type	floorf,@function
floorf:                                 # @floorf
# %bb.0:
	win 1
	addi r10, r0, 4 | 	addi r8, r30, -24 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	sw r3, -12(r30) | 	sw r4, -16(r30) | 	addi r9, r24, 0 | 	or r1, r8, r10
	addi r14, r30, -32 | 	jal r15, __extendsfdf2
	lw r9, 0(r1) | 	addi r10, r0, 20 | 	addi r11, r0, 2047 | 	lw r8, -24(r30)
	srl r10, r9, r10
	and r10, r10, r11 | 	addi r11, r0, 1074
	bltu r11, r10, .LBB8_8
# %bb.1:
	addi r11, r0, 1022
	bltu r11, r10, .LBB8_4
# %bb.2:
	lui r10, 524288 | 	addi r11, r0, 0
	addi r10, r10, -1
	and r10, r9, r10
	or r10, r8, r10
	beq r10, r11, .LBB8_8
# %bb.3:
	lui r8, 786176 | 	pcmp.i p1, r9, 0, lt
	addi r10, r8, 0 | 	addi r8, r0, 0
	psel r9, r8, r10, !p1 | 	jal r0, .LBB8_8
.LBB8_4:
	addi r11, r0, 1075 | 	addi r12, r0, 4 | 	addi r1, r0, 0 | 	addi r2, r8, 0
	sub r11, r11, r10 | 	addi r10, r30, -32 | 	addi r3, r9, 0
	or r4, r10, r12 | 	addi r12, r0, 1 | 	addi r8, r10, 0 | 	addi r10, r1, 0
	addi r9, r12, 0 | 	jal r15, __ashldi3
	addi r8, r2, 0 | 	addi r9, r3, 0 | 	lw r10, 0(r4) | 	lw r11, -32(r30)
	sub r12, r11, r1 | 	addi r13, r0, -1
	sltiu r12, r12, 1 | 	add r13, r11, r13
	sub r12, r10, r12 | 	and r13, r13, r8
	and r12, r12, r9
	or r12, r13, r12
	beq r12, r1, .LBB8_8
# %bb.5:
	addi r12, r0, 0
	sub r13, r11, r12
	sltu r13, r0, r13
	add r13, r10, r13
	sub r16, r12, r13 | 	sub r12, r12, r11
	and r13, r12, r8 | 	addi r8, r0, -1 | 	and r12, r16, r9
	blt r8, r9, .LBB8_7
	jal r0, .LBB8_6
.LBB8_7:
	addi r8, r13, 0 | 	addi r9, r12, 0
.LBB8_8:
	jal r15, __truncdfsf2
	addi r24, r8, 0 | 	lw r4, -16(r30) | 	lw r3, -12(r30)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.LBB8_6:
	add r8, r13, r11 | 	add r10, r12, r10
	sltu r9, r8, r13
	add r9, r10, r9 | 	jal r0, .LBB8_8
.Lfunc_end8:
	.size	floorf, .Lfunc_end8-floorf
                                        # -- End function
	.globl	ceilf                           # -- Begin function ceilf
	.p2align	2
	.type	ceilf,@function
ceilf:                                  # @ceilf
# %bb.0:
	win 1
	addi r10, r0, 4 | 	addi r8, r30, -24 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	sw r3, -12(r30) | 	sw r4, -16(r30) | 	addi r9, r24, 0 | 	or r1, r8, r10
	addi r14, r30, -32 | 	jal r15, __extendsfdf2
	lw r9, 0(r1) | 	addi r10, r0, 20 | 	addi r11, r0, 2047 | 	lw r8, -24(r30)
	srl r10, r9, r10
	and r10, r10, r11 | 	addi r11, r0, 1074
	bltu r11, r10, .LBB9_6
# %bb.1:
	addi r11, r0, 1022
	bltu r11, r10, .LBB9_4
# %bb.2:
	lui r10, 524288 | 	addi r11, r0, 0
	addi r10, r10, -1
	and r10, r9, r10
	or r10, r8, r10
	beq r10, r11, .LBB9_6
# %bb.3:
	lui r8, 524288 | 	lui r10, 261888 | 	pcmp.i p1, r9, 0, lt
	addi r8, r8, 0 | 	addi r10, r10, 0
	psel r9, r10, r8, !p1 | 	addi r8, r0, 0 | 	jal r0, .LBB9_6
.LBB9_4:
	addi r11, r0, 1075 | 	addi r12, r0, 4 | 	addi r1, r0, 0 | 	addi r2, r8, 0
	sub r11, r11, r10 | 	addi r10, r30, -32 | 	addi r3, r9, 0
	or r4, r10, r12 | 	addi r12, r0, 1 | 	addi r8, r10, 0 | 	addi r10, r1, 0
	addi r9, r12, 0 | 	jal r15, __ashldi3
	addi r8, r2, 0 | 	addi r9, r3, 0 | 	lw r11, 0(r4) | 	lw r10, -32(r30)
	sub r12, r10, r1 | 	addi r13, r0, -1
	sltiu r12, r12, 1 | 	add r13, r10, r13
	sub r12, r11, r12 | 	and r13, r13, r8
	and r12, r12, r9
	or r12, r13, r12
	beq r12, r1, .LBB9_6
# %bb.5:
	addi r12, r0, 0 | 	pcmp.i p2, r9, 0, lt | 	pcmp.i p1, r9, 0, lt
	sub r16, r10, r12 | 	sub r13, r12, r10
	sltu r16, r0, r16 | 	and r13, r13, r8 | 	psel r8, r12, r10, p2
	add r16, r11, r16 | 	psel r11, r12, r11, p1 | 	add r8, r13, r8
	sub r16, r12, r16
	and r16, r16, r9 | 	sltu r9, r8, r13
	add r10, r16, r11
	add r9, r10, r9
.LBB9_6:
	jal r15, __truncdfsf2
	addi r24, r8, 0 | 	lw r4, -16(r30) | 	lw r3, -12(r30)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end9:
	.size	ceilf, .Lfunc_end9-ceilf
                                        # -- End function
	.globl	truncf                          # -- Begin function truncf
	.p2align	2
	.type	truncf,@function
truncf:                                 # @truncf
# %bb.0:
	win 1
	addi r14, r30, -32 | 	sw r1, -4(r30) | 	sw r2, -8(r30) | 	addi r9, r24, 0
	sw r3, -12(r30) | 	addi r10, r0, 4 | 	addi r8, r30, -24
	or r1, r8, r10 | 	jal r15, __extendsfdf2
	lw r9, 0(r1) | 	lw r8, -24(r30) | 	addi r10, r0, 20 | 	addi r11, r0, 2047
	srl r10, r9, r10
	and r10, r10, r11 | 	addi r11, r0, 1074
	bltu r11, r10, .LBB10_4
# %bb.1:
	addi r11, r0, 1022
	bltu r11, r10, .LBB10_3
# %bb.2:
	lui r8, 524288
	addi r8, r8, 0
	and r9, r9, r8 | 	addi r8, r0, 0 | 	jal r0, .LBB10_4
.LBB10_3:
	addi r12, r0, 4 | 	addi r11, r0, 1075 | 	addi r1, r8, 0 | 	addi r2, r9, 0
	sub r11, r11, r10 | 	addi r10, r30, -32
	or r3, r10, r12 | 	addi r12, r0, -1 | 	addi r8, r10, 0
	addi r9, r12, 0 | 	addi r10, r12, 0 | 	jal r15, __ashldi3
	addi r8, r1, 0 | 	addi r9, r2, 0 | 	lw r10, 0(r3) | 	lw r11, -32(r30)
	and r9, r10, r9 | 	and r8, r11, r8
.LBB10_4:
	jal r15, __truncdfsf2
	addi r24, r8, 0 | 	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end10:
	.size	truncf, .Lfunc_end10-truncf
                                        # -- End function
	.globl	roundf                          # -- Begin function roundf
	.p2align	2
	.type	roundf,@function
roundf:                                 # @roundf
# %bb.0:
	win 1
	addi r10, r0, 4 | 	lui r8, 261632 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	sw r3, -12(r30) | 	addi r3, r8, 0 | 	addi r8, r30, -40 | 	sw r4, -16(r30)
	sw r5, -20(r30) | 	sw r6, -24(r30) | 	addi r9, r24, 0 | 	or r1, r8, r10
	sw r7, -28(r30) | 	addi r5, r0, 0 | 	addi r14, r30, -64 | 	jal r15, __extendsfdf2
	lui r10, 262656 | 	lw r9, 0(r1) | 	lw r8, -40(r30)
	addi r10, r10, 0
	add r10, r3, r10
	and r1, r9, r10 | 	lui r10, 524288
	addi r10, r10, -1
	and r2, r9, r10 | 	addi r10, r0, 20
	srl r4, r2, r10 | 	or r10, r8, r2
	beq r10, r5, .LBB11_7
# %bb.1:
	addi r10, r0, 1074
	bltu r10, r4, .LBB11_7
# %bb.2:
	addi r10, r0, 1022
	bltu r10, r4, .LBB11_6
# %bb.3:
	sltu r8, r2, r3 | 	addi r10, r0, 1 | 	pcmp.r p1, r2, r3, eq
	xori r8, r8, 1
	psel r8, r10, r8, p1
	and r8, r8, r10 | 	addi r10, r0, 0
	bne r8, r10, .LBB11_5
# %bb.4:
	lui r8, 524288
	addi r8, r8, 0
	and r9, r9, r8 | 	addi r8, r0, 0 | 	jal r0, .LBB11_7
.LBB11_5:
	lui r9, 256 | 	add r8, r3, r1
	addi r9, r9, 0
	add r9, r8, r9 | 	addi r8, r0, 0 | 	jal r0, .LBB11_7
.LBB11_6:
	addi r9, r0, 1075 | 	addi r10, r0, -1 | 	addi r3, r0, 4 | 	addi r6, r8, 0
	sub r11, r9, r4 | 	addi r9, r30, -48
	addi r8, r9, 0 | 	or r5, r9, r3 | 	addi r9, r10, 0 | 	jal r15, __ashldi3
	addi r8, r0, 1074 | 	addi r9, r0, 1 | 	addi r10, r0, 0 | 	lw r5, 0(r5)
	lw r7, -48(r30) | 	sub r11, r8, r4 | 	addi r8, r30, -56
	or r3, r8, r3 | 	jal r15, __ashldi3
	lw r9, -56(r30) | 	lw r8, 0(r3)
	add r10, r9, r6 | 	add r8, r8, r2
	sltu r9, r10, r9
	add r8, r8, r9
	and r9, r8, r5 | 	and r8, r10, r7
	or r9, r9, r1
.LBB11_7:
	jal r15, __truncdfsf2
	addi r24, r8, 0 | 	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end11:
	.size	roundf, .Lfunc_end11-roundf
                                        # -- End function
	.globl	fmin                            # -- Begin function fmin
	.p2align	2
	.type	fmin,@function
fmin:                                   # @fmin
# %bb.0:
	win 1
	addi r14, r30, -32 | 	sw r1, -4(r30) | 	sw r2, -8(r30) | 	addi r1, r28, 0
	sw r3, -12(r30) | 	sw r4, -16(r30) | 	addi r4, r26, 0 | 	addi r2, r27, 0
	addi r9, r4, 0 | 	sw r5, -20(r30) | 	addi r5, r25, 0 | 	sw r6, -24(r30)
	addi r8, r5, 0 | 	addi r3, r24, 0 | 	addi r10, r5, 0 | 	addi r11, r4, 0
	jal r15, __unorddf2
	addi r9, r0, 0
	bne r8, r9, .LBB12_7
# %bb.1:
	addi r9, r1, 0 | 	addi r8, r2, 0 | 	addi r10, r2, 0 | 	addi r11, r1, 0
	jal r15, __unorddf2
	addi r9, r0, 0
	bne r8, r9, .LBB12_2
# %bb.3:
	addi r6, r0, 0 | 	addi r8, r5, 0 | 	addi r9, r4, 0
	addi r10, r6, 0 | 	addi r11, r6, 0 | 	jal r15, __nedf2
	bne r8, r6, .LBB12_6
# %bb.4:
	addi r6, r0, 0 | 	addi r8, r2, 0 | 	addi r9, r1, 0
	addi r10, r6, 0 | 	addi r11, r6, 0 | 	jal r15, __nedf2
	bne r8, r6, .LBB12_6
# %bb.5:
	pcmp.i p1, r4, 0, lt | 	pcmp.i p2, r4, 0, lt
	psel r2, r5, r2, p1 | 	psel r1, r4, r1, p2 | 	jal r0, .LBB12_7
.LBB12_2:
	addi r2, r5, 0 | 	addi r1, r4, 0 | 	jal r0, .LBB12_7
.LBB12_6:
	addi r8, r5, 0 | 	addi r9, r4, 0 | 	addi r10, r2, 0 | 	addi r11, r1, 0
	jal r15, __ltdf2
	pcmp.i p1, r8, 0, lt | 	pcmp.i p2, r8, 0, lt
	psel r1, r4, r1, p1 | 	psel r2, r5, r2, p2
.LBB12_7:
	sw r2, 0(r3) | 	sw r1, 4(r3)
	lw r6, -24(r30) | 	lw r5, -20(r30)
	lw r4, -16(r30) | 	lw r3, -12(r30)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end12:
	.size	fmin, .Lfunc_end12-fmin
                                        # -- End function
	.globl	fmax                            # -- Begin function fmax
	.p2align	2
	.type	fmax,@function
fmax:                                   # @fmax
# %bb.0:
	win 1
	addi r14, r30, -32 | 	sw r1, -4(r30) | 	sw r2, -8(r30) | 	addi r1, r28, 0
	sw r3, -12(r30) | 	sw r4, -16(r30) | 	addi r4, r26, 0 | 	addi r2, r27, 0
	addi r9, r4, 0 | 	sw r5, -20(r30) | 	addi r5, r25, 0 | 	sw r6, -24(r30)
	addi r8, r5, 0 | 	addi r3, r24, 0 | 	addi r10, r5, 0 | 	addi r11, r4, 0
	jal r15, __unorddf2
	addi r9, r0, 0
	bne r8, r9, .LBB13_7
# %bb.1:
	addi r9, r1, 0 | 	addi r8, r2, 0 | 	addi r10, r2, 0 | 	addi r11, r1, 0
	jal r15, __unorddf2
	addi r9, r0, 0
	bne r8, r9, .LBB13_2
# %bb.3:
	addi r6, r0, 0 | 	addi r8, r5, 0 | 	addi r9, r4, 0
	addi r10, r6, 0 | 	addi r11, r6, 0 | 	jal r15, __nedf2
	bne r8, r6, .LBB13_6
# %bb.4:
	addi r6, r0, 0 | 	addi r8, r2, 0 | 	addi r9, r1, 0
	addi r10, r6, 0 | 	addi r11, r6, 0 | 	jal r15, __nedf2
	bne r8, r6, .LBB13_6
# %bb.5:
	pcmp.i p1, r4, 0, lt | 	pcmp.i p2, r4, 0, lt
	psel r2, r2, r5, p1 | 	psel r1, r1, r4, p2 | 	jal r0, .LBB13_7
.LBB13_2:
	addi r2, r5, 0 | 	addi r1, r4, 0 | 	jal r0, .LBB13_7
.LBB13_6:
	addi r8, r5, 0 | 	addi r9, r4, 0 | 	addi r10, r2, 0 | 	addi r11, r1, 0
	jal r15, __gtdf2
	pcmp.i p1, r8, 1, lt | 	pcmp.i p2, r8, 1, lt
	psel r1, r4, r1, !p1 | 	psel r2, r5, r2, !p2
.LBB13_7:
	sw r2, 0(r3) | 	sw r1, 4(r3)
	lw r6, -24(r30) | 	lw r5, -20(r30)
	lw r4, -16(r30) | 	lw r3, -12(r30)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end13:
	.size	fmax, .Lfunc_end13-fmax
                                        # -- End function
	.globl	fminf                           # -- Begin function fminf
	.p2align	2
	.type	fminf,@function
fminf:                                  # @fminf
# %bb.0:
	win 1
	addi r8, r30, -48 | 	sw r1, -4(r30) | 	addi r1, r0, 4 | 	sw r2, -8(r30)
	sw r3, -12(r30) | 	addi r3, r24, 0 | 	sw r4, -16(r30) | 	addi r4, r25, 0
	addi r9, r3, 0 | 	sw r5, -20(r30) | 	sw r6, -24(r30) | 	or r2, r8, r1
	sw r7, -28(r30) | 	addi r14, r30, -48 | 	jal r15, __extendsfdf2
	addi r9, r4, 0 | 	addi r8, r30, -40 | 	lw r6, 0(r2) | 	lw r7, -48(r30)
	or r1, r8, r1 | 	jal r15, __extendsfdf2
	addi r9, r3, 0 | 	addi r8, r3, 0 | 	lw r1, 0(r1) | 	lw r2, -40(r30)
	jal r15, __unordsf2
	addi r9, r0, 0
	bne r8, r9, .LBB14_7
# %bb.1:
	addi r9, r4, 0 | 	addi r8, r4, 0 | 	jal r15, __unordsf2
	addi r9, r0, 0
	bne r8, r9, .LBB14_2
# %bb.3:
	addi r5, r0, 0 | 	addi r8, r3, 0
	addi r9, r5, 0 | 	jal r15, __nesf2
	bne r8, r5, .LBB14_6
# %bb.4:
	addi r5, r0, 0 | 	addi r8, r4, 0
	addi r9, r5, 0 | 	jal r15, __nesf2
	bne r8, r5, .LBB14_6
# %bb.5:
	pcmp.i p1, r3, 0, lt | 	pcmp.i p2, r3, 0, lt
	psel r2, r7, r2, p1 | 	psel r1, r6, r1, p2 | 	jal r0, .LBB14_7
.LBB14_2:
	addi r2, r7, 0 | 	addi r1, r6, 0 | 	jal r0, .LBB14_7
.LBB14_6:
	addi r8, r3, 0 | 	addi r9, r4, 0 | 	jal r15, __ltsf2
	pcmp.i p1, r8, 0, lt | 	pcmp.i p2, r8, 0, lt
	psel r1, r6, r1, p1 | 	psel r2, r7, r2, p2
.LBB14_7:
	addi r8, r2, 0 | 	addi r9, r1, 0 | 	jal r15, __truncdfsf2
	addi r24, r8, 0 | 	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end14:
	.size	fminf, .Lfunc_end14-fminf
                                        # -- End function
	.globl	fmaxf                           # -- Begin function fmaxf
	.p2align	2
	.type	fmaxf,@function
fmaxf:                                  # @fmaxf
# %bb.0:
	win 1
	addi r8, r30, -48 | 	sw r1, -4(r30) | 	addi r1, r0, 4 | 	sw r2, -8(r30)
	sw r3, -12(r30) | 	addi r3, r24, 0 | 	sw r4, -16(r30) | 	addi r4, r25, 0
	addi r9, r3, 0 | 	sw r5, -20(r30) | 	sw r6, -24(r30) | 	or r2, r8, r1
	sw r7, -28(r30) | 	addi r14, r30, -48 | 	jal r15, __extendsfdf2
	addi r9, r4, 0 | 	addi r8, r30, -40 | 	lw r6, 0(r2) | 	lw r7, -48(r30)
	or r1, r8, r1 | 	jal r15, __extendsfdf2
	addi r9, r3, 0 | 	addi r8, r3, 0 | 	lw r1, 0(r1) | 	lw r2, -40(r30)
	jal r15, __unordsf2
	addi r9, r0, 0
	bne r8, r9, .LBB15_7
# %bb.1:
	addi r9, r4, 0 | 	addi r8, r4, 0 | 	jal r15, __unordsf2
	addi r9, r0, 0
	bne r8, r9, .LBB15_2
# %bb.3:
	addi r5, r0, 0 | 	addi r8, r3, 0
	addi r9, r5, 0 | 	jal r15, __nesf2
	bne r8, r5, .LBB15_6
# %bb.4:
	addi r5, r0, 0 | 	addi r8, r4, 0
	addi r9, r5, 0 | 	jal r15, __nesf2
	bne r8, r5, .LBB15_6
# %bb.5:
	pcmp.i p1, r3, 0, lt | 	pcmp.i p2, r3, 0, lt
	psel r2, r2, r7, p1 | 	psel r1, r1, r6, p2 | 	jal r0, .LBB15_7
.LBB15_2:
	addi r2, r7, 0 | 	addi r1, r6, 0 | 	jal r0, .LBB15_7
.LBB15_6:
	addi r8, r3, 0 | 	addi r9, r4, 0 | 	jal r15, __gtsf2
	pcmp.i p1, r8, 1, lt | 	pcmp.i p2, r8, 1, lt
	psel r1, r6, r1, !p1 | 	psel r2, r7, r2, !p2
.LBB15_7:
	addi r8, r2, 0 | 	addi r9, r1, 0 | 	jal r15, __truncdfsf2
	addi r24, r8, 0 | 	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end15:
	.size	fmaxf, .Lfunc_end15-fmaxf
                                        # -- End function
	.globl	sqrt                            # -- Begin function sqrt
	.p2align	2
	.type	sqrt,@function
sqrt:                                   # @sqrt
# %bb.0:
	win 1
	addi r8, r0, 20 | 	addi r9, r0, 2047 | 	addi r14, r30, -224 | 	sw r1, -4(r30)
	srl r8, r26, r8 | 	sw r2, -8(r30) | 	sw r3, -12(r30) | 	addi r3, r24, 0
	and r2, r8, r9 | 	sw r4, -16(r30) | 	sw r5, -20(r30)
	sw r6, -24(r30) | 	sw r7, -28(r30) | 	bne r2, r9, .LBB16_5
# %bb.1:
	lui r8, 256 | 	addi r9, r0, 0
	addi r8, r8, -1
	and r8, r26, r8
	or r8, r25, r8
	beq r8, r9, .LBB16_3
# %bb.2:
	addi r9, r0, 4 | 	addi r8, r30, -200 | 	addi r10, r26, 0 | 	addi r11, r25, 0
	or r1, r8, r9 | 	addi r9, r25, 0 | 	addi r12, r26, 0 | 	jal r15, __adddf3
	lw r26, 0(r1) | 	lw r25, -200(r30) | 	jal r0, .LBB16_8
.LBB16_5:
	lui r8, 524288 | 	addi r9, r0, 0
	addi r8, r8, -1
	and r8, r26, r8
	or r8, r25, r8
	beq r8, r9, .LBB16_8
# %bb.6:
	addi r8, r0, -1
	blt r8, r26, .LBB16_7
	jal r0, .LBB16_4
.LBB16_7:
	addi r5, r25, 0 | 	addi r4, r26, 0 | 	addi r10, r26, 0 | 	addi r6, r0, 0
	addi r11, r6, 0 | 	lui r9, 278272 | 	sw r3, -220(r30) | 	addi r8, r30, -40
	addi r12, r9, 0 | 	addi r9, r25, 0 | 	addi r1, r0, 4
	or r3, r8, r1 | 	jal r15, __muldf3
	pcmp.i p2, r2, 0, eq | 	pcmp.i p1, r2, 0, eq | 	lw r9, -40(r30) | 	lw r8, 0(r3) | 	addi r3, r6, 0
	psel r4, r8, r4, p2 | 	addi r8, r0, 1 | 	psel r10, r9, r5, p1
	addi r9, r10, 0 | 	srl r12, r10, r8 | 	addi r10, r0, 31
	sll r10, r4, r10 | 	sw r9, -204(r30)
	or r13, r12, r10 | 	addi r10, r4, 0 | 	srl r12, r4, r8
	sub r11, r13, r3
	sltu r11, r0, r11
	add r12, r12, r11 | 	addi r11, r0, -1
	add r11, r13, r11
	add r5, r11, r8 | 	lui r11, 256
	addi r11, r11, -1 | 	sub r8, r5, r3
	sltiu r8, r8, 1
	add r8, r12, r8
	add r8, r8, r11 | 	lui r11, 130688
	addi r11, r11, 0
	add r6, r8, r11 | 	addi r11, r5, 0 | 	addi r8, r30, -48
	addi r12, r6, 0 | 	or r7, r8, r1 | 	jal r15, __divdf3
	addi r12, r6, 0 | 	addi r11, r5, 0 | 	addi r8, r30, -56 | 	lw r9, -48(r30)
	lw r10, 0(r7) | 	or r7, r8, r1 | 	jal r15, __adddf3
	lui r11, 261632 | 	addi r8, r30, -64 | 	lw r9, -56(r30) | 	lw r10, 0(r7)
	sw r2, -224(r30) | 	sw r3, -216(r30) | 	addi r12, r11, 0 | 	addi r11, r3, 0
	addi r2, r12, 0 | 	or r6, r8, r1 | 	jal r15, __muldf3
	addi r10, r4, 0 | 	lw r9, -204(r30) | 	addi r8, r30, -72 | 	lw r7, -64(r30)
	addi r11, r7, 0 | 	or r5, r8, r1 | 	lw r6, 0(r6) | 	sw r4, -208(r30)
	addi r12, r6, 0 | 	jal r15, __divdf3
	addi r10, r6, 0 | 	addi r9, r7, 0 | 	addi r8, r30, -80 | 	lw r11, -72(r30)
	lw r12, 0(r5) | 	or r5, r8, r1 | 	jal r15, __adddf3
	addi r12, r2, 0 | 	addi r11, r3, 0 | 	addi r8, r30, -88 | 	lw r9, -80(r30)
	lw r10, 0(r5) | 	sw r2, -212(r30) | 	or r5, r8, r1 | 	jal r15, __muldf3
	addi r10, r4, 0 | 	lw r3, -204(r30) | 	addi r8, r30, -96 | 	lw r7, -88(r30)
	addi r11, r7, 0 | 	addi r9, r3, 0 | 	lw r6, 0(r5) | 	or r5, r8, r1
	addi r12, r6, 0 | 	jal r15, __divdf3
	addi r10, r6, 0 | 	addi r9, r7, 0 | 	addi r8, r30, -104 | 	lw r11, -96(r30)
	lw r12, 0(r5) | 	or r5, r8, r1 | 	jal r15, __adddf3
	addi r12, r2, 0 | 	addi r2, r3, 0 | 	lw r4, -216(r30) | 	addi r8, r30, -112
	addi r11, r4, 0 | 	lw r9, -104(r30) | 	lw r10, 0(r5) | 	or r5, r8, r1
	jal r15, __muldf3
	lw r10, -208(r30) | 	addi r9, r3, 0 | 	addi r8, r30, -120 | 	lw r7, -112(r30)
	addi r11, r7, 0 | 	lw r6, 0(r5) | 	or r5, r8, r1
	addi r12, r6, 0 | 	jal r15, __divdf3
	addi r10, r6, 0 | 	addi r9, r7, 0 | 	addi r8, r30, -128 | 	lw r11, -120(r30)
	lw r12, 0(r5) | 	or r5, r8, r1 | 	jal r15, __adddf3
	lw r3, -212(r30) | 	addi r11, r4, 0 | 	addi r8, r30, -136 | 	lw r9, -128(r30)
	addi r12, r3, 0 | 	lw r10, 0(r5) | 	or r5, r8, r1 | 	jal r15, __muldf3
	lw r4, -208(r30) | 	addi r9, r2, 0 | 	addi r8, r30, -144 | 	lw r7, -136(r30)
	addi r11, r7, 0 | 	addi r10, r4, 0 | 	lw r6, 0(r5) | 	or r5, r8, r1
	addi r12, r6, 0 | 	jal r15, __divdf3
	addi r10, r6, 0 | 	addi r9, r7, 0 | 	addi r8, r30, -152 | 	lw r11, -144(r30)
	lw r12, 0(r5) | 	or r5, r8, r1 | 	jal r15, __adddf3
	addi r12, r3, 0 | 	lw r2, -216(r30) | 	addi r8, r30, -160 | 	lw r9, -152(r30)
	addi r11, r2, 0 | 	lw r10, 0(r5) | 	or r5, r8, r1 | 	jal r15, __muldf3
	addi r10, r4, 0 | 	lw r9, -204(r30) | 	addi r8, r30, -168 | 	lw r7, -160(r30)
	addi r11, r7, 0 | 	lw r6, 0(r5) | 	or r5, r8, r1
	addi r12, r6, 0 | 	jal r15, __divdf3
	addi r10, r6, 0 | 	addi r9, r7, 0 | 	addi r8, r30, -176 | 	lw r11, -168(r30)
	or r3, r8, r1 | 	lw r12, 0(r5) | 	jal r15, __adddf3
	lw r12, -212(r30) | 	addi r11, r2, 0 | 	addi r8, r30, -184 | 	lw r9, -176(r30)
	lw r10, 0(r3) | 	or r3, r8, r1 | 	jal r15, __muldf3
	addi r11, r2, 0 | 	lui r9, 253696 | 	addi r8, r30, -192 | 	lw r4, -184(r30)
	addi r12, r9, 0 | 	addi r9, r4, 0 | 	or r1, r8, r1 | 	lw r3, 0(r3)
	addi r10, r3, 0 | 	jal r15, __muldf3
	lw r10, -224(r30) | 	lw r9, -192(r30)
	pcmp.i p4, r10, 0, eq | 	pcmp.i p3, r10, 0, eq | 	lw r8, 0(r1)
	psel r25, r9, r4, p4 | 	psel r26, r8, r3, p3 | 	lw r3, -220(r30)
.LBB16_8:
	sw r25, 0(r3) | 	sw r26, 4(r3)
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.LBB16_3:
	addi r8, r0, -1
	blt r8, r26, .LBB16_8
.LBB16_4:
	auipc_hi r8, errno | 	addi r9, r0, 33 | 	addi r25, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524160
	addi r26, r8, 0 | 	jal r0, .LBB16_8
.Lfunc_end16:
	.size	sqrt, .Lfunc_end16-sqrt
                                        # -- End function
	.globl	sqrtf                           # -- Begin function sqrtf
	.p2align	2
	.type	sqrtf,@function
sqrtf:                                  # @sqrtf
# %bb.0:
	win 1
	addi r10, r0, 4 | 	addi r8, r30, -40 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	sw r3, -12(r30) | 	sw r4, -16(r30) | 	or r1, r8, r10 | 	addi r9, r24, 0
	sw r5, -20(r30) | 	sw r6, -24(r30) | 	addi r14, r30, -240
	sw r7, -28(r30) | 	jal r15, __extendsfdf2
	lw r3, 0(r1) | 	addi r8, r0, 20 | 	addi r9, r0, 2047 | 	lw r2, -40(r30)
	srl r8, r3, r8
	and r6, r8, r9
	bne r6, r9, .LBB17_5
# %bb.1:
	lui r8, 256 | 	addi r9, r0, 0
	addi r8, r8, -1
	and r8, r3, r8
	or r8, r2, r8
	beq r8, r9, .LBB17_3
# %bb.2:
	addi r9, r0, 4 | 	addi r8, r30, -208 | 	addi r10, r3, 0 | 	addi r11, r2, 0
	or r1, r8, r9 | 	addi r9, r2, 0 | 	addi r12, r3, 0 | 	jal r15, __adddf3
	lw r3, 0(r1) | 	lw r2, -208(r30) | 	jal r0, .LBB17_8
.LBB17_5:
	lui r8, 524288 | 	addi r9, r0, 0
	addi r8, r8, -1
	and r8, r3, r8
	or r8, r2, r8
	beq r8, r9, .LBB17_8
# %bb.6:
	addi r8, r0, -1
	blt r8, r3, .LBB17_7
	jal r0, .LBB17_4
.LBB17_7:
	addi r10, r3, 0 | 	addi r5, r0, 0 | 	lui r9, 278272 | 	addi r8, r30, -48
	addi r11, r5, 0 | 	addi r12, r9, 0 | 	addi r9, r2, 0 | 	addi r1, r0, 4
	or r4, r8, r1 | 	jal r15, __muldf3
	addi r10, r0, 31 | 	pcmp.i p2, r6, 0, eq | 	pcmp.i p1, r6, 0, eq | 	lw r9, -48(r30) | 	lw r8, 0(r4)
	sw r6, -224(r30) | 	psel r3, r8, r3, p2 | 	addi r8, r0, 1 | 	psel r7, r9, r2, p1 | 	addi r2, r5, 0
	sw r7, -220(r30) | 	addi r9, r7, 0 | 	sll r10, r3, r10 | 	srl r12, r7, r8
	or r13, r12, r10 | 	addi r10, r3, 0 | 	srl r12, r3, r8
	sub r11, r13, r2
	sltu r11, r0, r11
	add r12, r12, r11 | 	addi r11, r0, -1
	add r11, r13, r11
	add r4, r11, r8 | 	lui r11, 256
	addi r11, r11, -1 | 	sub r8, r4, r2
	sltiu r8, r8, 1
	add r8, r12, r8
	add r8, r8, r11 | 	lui r11, 130688
	addi r11, r11, 0
	add r5, r8, r11 | 	addi r11, r4, 0 | 	addi r8, r30, -56
	addi r12, r5, 0 | 	or r6, r8, r1 | 	jal r15, __divdf3
	addi r12, r5, 0 | 	addi r11, r4, 0 | 	addi r8, r30, -64 | 	lw r9, -56(r30)
	lw r10, 0(r6) | 	or r6, r8, r1 | 	jal r15, __adddf3
	lui r11, 261632 | 	addi r8, r30, -72 | 	lw r9, -64(r30) | 	lw r10, 0(r6)
	sw r2, -228(r30) | 	addi r12, r11, 0 | 	addi r11, r2, 0 | 	or r5, r8, r1
	sw r12, -212(r30) | 	jal r15, __muldf3
	addi r10, r3, 0 | 	addi r9, r7, 0 | 	addi r8, r30, -80 | 	lw r6, -72(r30)
	addi r11, r6, 0 | 	or r4, r8, r1 | 	lw r5, 0(r5) | 	sw r3, -216(r30)
	addi r12, r5, 0 | 	jal r15, __divdf3
	addi r10, r5, 0 | 	addi r9, r6, 0 | 	addi r8, r30, -88 | 	lw r11, -80(r30)
	lw r12, 0(r4) | 	or r4, r8, r1 | 	jal r15, __adddf3
	lw r7, -212(r30) | 	addi r11, r2, 0 | 	addi r8, r30, -96 | 	lw r9, -88(r30)
	addi r12, r7, 0 | 	lw r10, 0(r4) | 	or r4, r8, r1 | 	jal r15, __muldf3
	addi r10, r3, 0 | 	lw r2, -220(r30) | 	addi r8, r30, -104 | 	lw r6, -96(r30)
	addi r11, r6, 0 | 	addi r9, r2, 0 | 	lw r5, 0(r4) | 	or r4, r8, r1
	addi r12, r5, 0 | 	jal r15, __divdf3
	addi r10, r5, 0 | 	addi r9, r6, 0 | 	addi r8, r30, -112 | 	lw r11, -104(r30)
	lw r12, 0(r4) | 	or r4, r8, r1 | 	jal r15, __adddf3
	addi r12, r7, 0 | 	addi r7, r2, 0 | 	lw r3, -228(r30) | 	addi r8, r30, -120
	addi r11, r3, 0 | 	lw r9, -112(r30) | 	lw r10, 0(r4) | 	or r4, r8, r1
	jal r15, __muldf3
	lw r10, -216(r30) | 	addi r9, r2, 0 | 	addi r8, r30, -128 | 	lw r6, -120(r30)
	addi r11, r6, 0 | 	lw r5, 0(r4) | 	or r4, r8, r1
	addi r12, r5, 0 | 	jal r15, __divdf3
	addi r10, r5, 0 | 	addi r9, r6, 0 | 	addi r8, r30, -136 | 	lw r11, -128(r30)
	lw r12, 0(r4) | 	or r4, r8, r1 | 	jal r15, __adddf3
	lw r2, -212(r30) | 	addi r11, r3, 0 | 	addi r8, r30, -144 | 	lw r9, -136(r30)
	addi r12, r2, 0 | 	lw r10, 0(r4) | 	or r4, r8, r1 | 	jal r15, __muldf3
	addi r9, r7, 0 | 	lw r7, -216(r30) | 	addi r8, r30, -152 | 	lw r6, -144(r30)
	addi r11, r6, 0 | 	addi r10, r7, 0 | 	lw r5, 0(r4) | 	or r4, r8, r1
	addi r12, r5, 0 | 	jal r15, __divdf3
	addi r10, r5, 0 | 	addi r9, r6, 0 | 	addi r8, r30, -160 | 	lw r11, -152(r30)
	lw r12, 0(r4) | 	or r4, r8, r1 | 	jal r15, __adddf3
	addi r12, r2, 0 | 	addi r11, r3, 0 | 	addi r8, r30, -168 | 	lw r9, -160(r30)
	lw r10, 0(r4) | 	or r4, r8, r1 | 	jal r15, __muldf3
	addi r10, r7, 0 | 	lw r9, -220(r30) | 	addi r8, r30, -176 | 	lw r6, -168(r30)
	addi r11, r6, 0 | 	lw r5, 0(r4) | 	or r4, r8, r1
	addi r12, r5, 0 | 	jal r15, __divdf3
	addi r10, r5, 0 | 	addi r9, r6, 0 | 	addi r8, r30, -184 | 	lw r11, -176(r30)
	or r2, r8, r1 | 	lw r12, 0(r4) | 	jal r15, __adddf3
	lw r12, -212(r30) | 	addi r11, r3, 0 | 	addi r8, r30, -192 | 	lw r9, -184(r30)
	lw r10, 0(r2) | 	or r2, r8, r1 | 	jal r15, __muldf3
	addi r11, r3, 0 | 	lui r9, 253696 | 	addi r8, r30, -200 | 	lw r4, -192(r30)
	addi r12, r9, 0 | 	addi r9, r4, 0 | 	or r1, r8, r1 | 	lw r2, 0(r2)
	addi r10, r2, 0 | 	jal r15, __muldf3
	lw r10, -224(r30) | 	lw r9, -200(r30)
	pcmp.i p4, r10, 0, eq | 	pcmp.i p3, r10, 0, eq | 	lw r8, 0(r1)
	psel r3, r8, r2, p3 | 	psel r2, r9, r4, p4
.LBB17_8:
	addi r8, r2, 0 | 	addi r9, r3, 0 | 	jal r15, __truncdfsf2
	addi r24, r8, 0 | 	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.LBB17_3:
	addi r8, r0, -1
	blt r8, r3, .LBB17_8
.LBB17_4:
	auipc_hi r8, errno | 	addi r9, r0, 33 | 	addi r2, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524160
	addi r3, r8, 0 | 	jal r0, .LBB17_8
.Lfunc_end17:
	.size	sqrtf, .Lfunc_end17-sqrtf
                                        # -- End function
	.globl	exp                             # -- Begin function exp
	.p2align	2
	.type	exp,@function
exp:                                    # @exp
# %bb.0:
	win 1
	sw r7, -28(r30) | 	addi r7, r24, 0 | 	sw r6, -24(r30) | 	addi r6, r26, 0
	addi r9, r6, 0 | 	addi r11, r6, 0 | 	sw r5, -20(r30) | 	addi r5, r25, 0
	addi r8, r5, 0 | 	addi r10, r5, 0 | 	sw r4, -16(r30) | 	sw r3, -12(r30)
	sw r2, -8(r30) | 	sw r1, -4(r30) | 	addi r14, r30, -336 | 	jal r15, __unorddf2
	addi r9, r0, 0
	bne r8, r9, .LBB18_11
# %bb.1:
	lui r8, 1044388 | 	addi r9, r6, 0
	addi r10, r8, -1553 | 	lui r8, 264291
	addi r11, r8, -446 | 	addi r8, r5, 0 | 	jal r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB18_3
# %bb.2:
	auipc_hi r8, errno | 	addi r9, r0, 34 | 	addi r5, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524032
	addi r6, r8, 0 | 	jal r0, .LBB18_11
.LBB18_3:
	lui r8, 873171 | 	addi r9, r6, 0
	addi r10, r8, 81 | 	lui r8, 788597
	addi r11, r8, -1776 | 	addi r8, r5, 0 | 	jal r15, __ltdf2
	addi r9, r0, -1
	blt r9, r8, .LBB18_5
# %bb.4:
	auipc_hi r8, errno | 	addi r9, r0, 34 | 	addi r5, r0, 0
	addi_lo r8, r8, errno | 	addi r6, r5, 0
	sw r9, 0(r8) | 	jal r0, .LBB18_11
.LBB18_5:
	sw r7, -316(r30) | 	addi r3, r0, 4 | 	addi r8, r30, -40 | 	lui r9, 414392
	or r2, r8, r3 | 	addi r11, r9, 766 | 	lui r9, 262001 | 	addi r10, r6, 0
	addi r12, r9, 1351 | 	addi r9, r5, 0 | 	jal r15, __muldf3 | 	addi r1, r0, 0
	lw r2, 0(r2) | 	lw r7, -40(r30) | 	addi r10, r1, 0 | 	addi r11, r1, 0
	addi r8, r7, 0 | 	addi r9, r2, 0 | 	sw r1, -324(r30) | 	jal r15, __gedf2
	lui r9, 261632 | 	pcmp.i p1, r8, 0, lt | 	addi r8, r30, -48 | 	addi r11, r1, 0
	addi r10, r9, 0 | 	lui r9, 785920 | 	or r4, r8, r3
	sw r10, -320(r30) | 	addi r9, r9, 0
	psel r12, r9, r10, p1 | 	addi r9, r7, 0 | 	addi r10, r2, 0 | 	jal r15, __adddf3
	lw r9, 0(r4) | 	lw r8, -48(r30) | 	jal r15, __fixdfsi
	addi r1, r8, 0 | 	addi r8, r30, -56
	or r4, r8, r3 | 	addi r9, r1, 0 | 	jal r15, __floatsidf
	lw r7, 0(r4) | 	lw r4, -56(r30) | 	addi r8, r30, -72 | 	lui r9, 1043968
	or r2, r8, r3 | 	addi r11, r9, 0 | 	lui r9, 786019 | 	addi r10, r7, 0
	addi r12, r9, -446 | 	addi r9, r4, 0 | 	jal r15, __muldf3
	lw r12, 0(r2) | 	addi r8, r30, -80 | 	lw r11, -72(r30) | 	addi r9, r5, 0
	or r2, r8, r3 | 	addi r10, r6, 0 | 	jal r15, __adddf3
	lw r5, 0(r2) | 	lw r6, -80(r30) | 	addi r8, r30, -64 | 	lui r9, 219028
	or r2, r8, r3 | 	addi r11, r9, -906 | 	lui r9, 777892 | 	addi r10, r7, 0
	addi r12, r9, -1553 | 	addi r9, r4, 0 | 	jal r15, __muldf3
	lw r12, 0(r2) | 	addi r8, r30, -88 | 	lw r11, -64(r30) | 	addi r9, r6, 0
	or r2, r8, r3 | 	addi r10, r5, 0 | 	jal r15, __adddf3
	lw r5, 0(r2) | 	lw r6, -88(r30) | 	addi r8, r30, -96 | 	lui r9, 982926
	or r2, r8, r3 | 	addi r11, r9, -1896 | 	lui r9, 254495 | 	addi r10, r5, 0
	addi r12, r9, -296 | 	addi r9, r6, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -104 | 	lw r9, -96(r30) | 	lui r11, 425812
	or r2, r8, r3 | 	addi r11, r11, 1252 | 	lui r12, 255406
	addi r12, r12, 1605 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -104(r30) | 	addi r8, r30, -112 | 	addi r11, r6, 0
	or r2, r8, r3 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -120 | 	lw r9, -112(r30) | 	lui r11, 751498
	or r2, r8, r3 | 	addi r11, r11, -164 | 	lui r12, 256296
	addi r12, r12, -433 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -120(r30) | 	addi r8, r30, -128 | 	addi r11, r6, 0
	or r2, r8, r3 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -136 | 	lw r9, -128(r30) | 	lui r11, 677228
	or r2, r8, r3 | 	addi r11, r11, 1844 | 	lui r12, 257138
	addi r12, r12, -541 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -136(r30) | 	addi r8, r30, -144 | 	addi r11, r6, 0
	or r2, r8, r3 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -152 | 	lw r9, -144(r30) | 	lui r11, 106522
	or r2, r8, r3 | 	addi r4, r11, 26 | 	lui r11, 257952
	addi r12, r11, 416 | 	addi r11, r4, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -152(r30) | 	addi r8, r30, -160 | 	addi r11, r6, 0
	or r2, r8, r3 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -168 | 	lw r9, -160(r30) | 	lui r11, 258720
	or r2, r8, r3 | 	addi r12, r11, 416 | 	addi r11, r4, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -168(r30) | 	addi r8, r30, -176 | 	addi r11, r6, 0
	or r2, r8, r3 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -184 | 	lw r9, -176(r30) | 	lui r11, 93207
	or r2, r8, r3 | 	addi r11, r11, -1001 | 	lui r12, 259436
	addi r12, r12, 364 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -184(r30) | 	addi r8, r30, -192 | 	addi r11, r6, 0
	or r2, r8, r3 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -200 | 	lw r9, -192(r30) | 	lui r11, 69905
	or r2, r8, r3 | 	addi r11, r11, 273 | 	lui r12, 260113
	addi r12, r12, 273 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -200(r30) | 	addi r8, r30, -208 | 	addi r11, r6, 0
	or r2, r8, r3 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -216 | 	lw r9, -208(r30) | 	lui r11, 349525
	or r2, r8, r3 | 	addi r4, r11, 1365 | 	lui r11, 260693
	addi r12, r11, 1365 | 	addi r11, r4, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -216(r30) | 	addi r8, r30, -224 | 	addi r11, r6, 0
	or r2, r8, r3 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -232 | 	lw r9, -224(r30) | 	lui r11, 261205
	or r2, r8, r3 | 	addi r12, r11, 1365 | 	addi r11, r4, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -232(r30) | 	addi r8, r30, -240 | 	addi r11, r6, 0
	or r2, r8, r3 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -248 | 	lw r9, -240(r30)
	or r2, r8, r3 | 	lw r7, -324(r30) | 	lw r12, -320(r30)
	addi r11, r7, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -248(r30) | 	addi r8, r30, -256 | 	addi r11, r6, 0
	or r2, r8, r3 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -264 | 	lw r9, -256(r30) | 	lui r11, 261888
	or r2, r8, r3 | 	addi r4, r11, 0 | 	addi r11, r7, 0
	addi r12, r4, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -264(r30) | 	addi r8, r30, -272 | 	addi r11, r6, 0
	or r2, r8, r3 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -280 | 	lw r9, -272(r30) | 	addi r11, r7, 0
	or r2, r8, r3 | 	addi r12, r4, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -280(r30) | 	addi r8, r0, 1022 | 	addi r11, r0, 2045
	add r8, r1, r8
	bltu r11, r8, .LBB18_7
# %bb.6:
	addi r8, r0, 20 | 	lui r11, 261888
	sll r8, r1, r8 | 	addi r11, r11, 0
	add r12, r8, r11 | 	addi r11, r0, 4 | 	addi r8, r30, -312
	or r2, r8, r11 | 	addi r11, r0, 0 | 	jal r15, __muldf3
	lw r6, 0(r2) | 	lw r5, -312(r30)
	lw r7, -316(r30) | 	jal r0, .LBB18_11
.LBB18_7:
	addi r8, r0, 1024 | 	lw r7, -316(r30)
	blt r1, r8, .LBB18_9
# %bb.8:
	addi r11, r0, 4 | 	addi r8, r30, -304
	or r2, r8, r11 | 	lui r11, 524032
	addi r12, r11, 0 | 	addi r11, r0, 0 | 	jal r15, __muldf3
	lw r6, 0(r2) | 	lw r5, -304(r30) | 	jal r0, .LBB18_11
.LBB18_9:
	addi r5, r0, 0 | 	addi r8, r0, -1074
	addi r6, r5, 0 | 	bltu r1, r8, .LBB18_11
# %bb.10:
	addi r8, r30, -288 | 	lui r11, 256 | 	addi r3, r0, 0 | 	addi r2, r0, 4
	or r4, r8, r2 | 	addi r12, r11, 0 | 	addi r11, r3, 0 | 	jal r15, __muldf3
	addi r8, r0, 20 | 	lui r11, 523520 | 	lw r10, 0(r4) | 	lw r9, -288(r30)
	sll r8, r1, r8 | 	addi r11, r11, 0
	add r12, r8, r11 | 	addi r8, r30, -296 | 	addi r11, r3, 0
	or r2, r8, r2 | 	jal r15, __muldf3
	lw r6, 0(r2) | 	lw r5, -296(r30)
.LBB18_11:
	sw r5, 0(r7) | 	sw r6, 4(r7)
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end18:
	.size	exp, .Lfunc_end18-exp
                                        # -- End function
	.globl	expf                            # -- Begin function expf
	.p2align	2
	.type	expf,@function
expf:                                   # @expf
# %bb.0:
	win 1
	addi r9, r0, 4 | 	addi r8, r30, -40 | 	sw r1, -4(r30) | 	addi r1, r24, 0
	sw r2, -8(r30) | 	sw r3, -12(r30) | 	or r2, r8, r9 | 	addi r9, r1, 0
	sw r4, -16(r30) | 	sw r5, -20(r30) | 	addi r14, r30, -336
	sw r6, -24(r30) | 	sw r7, -28(r30) | 	jal r15, __extendsfdf2
	addi r9, r1, 0 | 	addi r8, r1, 0 | 	lw r5, 0(r2) | 	lw r4, -40(r30)
	jal r15, __unordsf2
	addi r9, r0, 0
	bne r8, r9, .LBB19_11
# %bb.1:
	lui r8, 1044388 | 	addi r9, r5, 0
	addi r10, r8, -1553 | 	lui r8, 264291
	addi r11, r8, -446 | 	addi r8, r4, 0 | 	jal r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB19_3
# %bb.2:
	auipc_hi r8, errno | 	addi r9, r0, 34 | 	addi r4, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524032
	addi r5, r8, 0 | 	jal r0, .LBB19_11
.LBB19_3:
	lui r8, 873171 | 	addi r9, r5, 0
	addi r10, r8, 81 | 	lui r8, 788597
	addi r11, r8, -1776 | 	addi r8, r4, 0 | 	jal r15, __ltdf2
	addi r9, r0, -1
	blt r9, r8, .LBB19_5
# %bb.4:
	auipc_hi r8, errno | 	addi r9, r0, 34 | 	addi r4, r0, 0
	addi_lo r8, r8, errno | 	addi r5, r4, 0
	sw r9, 0(r8) | 	jal r0, .LBB19_11
.LBB19_5:
	addi r2, r0, 4 | 	addi r8, r30, -48 | 	lui r9, 414392 | 	addi r10, r5, 0
	or r1, r8, r2 | 	addi r11, r9, 766 | 	lui r9, 262001 | 	addi r3, r0, 0
	addi r12, r9, 1351 | 	addi r9, r4, 0 | 	jal r15, __muldf3
	lw r1, 0(r1) | 	lw r6, -48(r30) | 	addi r10, r3, 0 | 	addi r11, r3, 0
	addi r8, r6, 0 | 	addi r9, r1, 0 | 	sw r3, -328(r30) | 	jal r15, __gedf2
	lui r9, 261632 | 	pcmp.i p1, r8, 0, lt | 	addi r8, r30, -56 | 	addi r11, r3, 0
	addi r10, r9, 0 | 	lui r9, 785920 | 	or r7, r8, r2
	sw r10, -324(r30) | 	addi r9, r9, 0
	psel r12, r9, r10, p1 | 	addi r9, r6, 0 | 	addi r10, r1, 0 | 	jal r15, __adddf3
	lw r9, 0(r7) | 	lw r8, -56(r30) | 	jal r15, __fixdfsi
	addi r1, r8, 0 | 	addi r8, r30, -64
	or r6, r8, r2 | 	addi r9, r1, 0 | 	jal r15, __floatsidf
	lw r6, 0(r6) | 	lw r7, -64(r30) | 	addi r8, r30, -80 | 	lui r9, 1043968
	or r3, r8, r2 | 	addi r11, r9, 0 | 	lui r9, 786019 | 	addi r10, r6, 0
	addi r12, r9, -446 | 	addi r9, r7, 0 | 	jal r15, __muldf3
	lw r12, 0(r3) | 	addi r8, r30, -88 | 	lw r11, -80(r30) | 	addi r9, r4, 0
	or r3, r8, r2 | 	addi r10, r5, 0 | 	jal r15, __adddf3
	lw r4, 0(r3) | 	lw r5, -88(r30) | 	addi r8, r30, -72 | 	lui r9, 219028
	or r3, r8, r2 | 	addi r11, r9, -906 | 	lui r9, 777892 | 	addi r10, r6, 0
	addi r12, r9, -1553 | 	addi r9, r7, 0 | 	jal r15, __muldf3
	lw r12, 0(r3) | 	addi r8, r30, -96 | 	lw r11, -72(r30) | 	addi r9, r5, 0
	or r3, r8, r2 | 	addi r10, r4, 0 | 	jal r15, __adddf3
	lw r4, 0(r3) | 	lw r5, -96(r30) | 	addi r8, r30, -104 | 	lui r9, 982926
	or r3, r8, r2 | 	addi r11, r9, -1896 | 	lui r9, 254495 | 	addi r10, r4, 0
	addi r12, r9, -296 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r3) | 	addi r8, r30, -112 | 	lw r9, -104(r30) | 	lui r11, 425812
	or r3, r8, r2 | 	addi r11, r11, 1252 | 	lui r12, 255406
	addi r12, r12, 1605 | 	jal r15, __adddf3
	lw r10, 0(r3) | 	lw r9, -112(r30) | 	addi r8, r30, -120 | 	addi r11, r5, 0
	or r3, r8, r2 | 	addi r12, r4, 0 | 	jal r15, __muldf3
	lw r10, 0(r3) | 	addi r8, r30, -128 | 	lw r9, -120(r30) | 	lui r11, 751498
	or r3, r8, r2 | 	addi r11, r11, -164 | 	lui r12, 256296
	addi r12, r12, -433 | 	jal r15, __adddf3
	lw r10, 0(r3) | 	lw r9, -128(r30) | 	addi r8, r30, -136 | 	addi r11, r5, 0
	or r3, r8, r2 | 	addi r12, r4, 0 | 	jal r15, __muldf3
	lw r10, 0(r3) | 	addi r8, r30, -144 | 	lw r9, -136(r30) | 	lui r11, 677228
	or r3, r8, r2 | 	addi r11, r11, 1844 | 	lui r12, 257138
	addi r12, r12, -541 | 	jal r15, __adddf3
	lw r10, 0(r3) | 	lw r9, -144(r30) | 	addi r8, r30, -152 | 	addi r11, r5, 0
	or r3, r8, r2 | 	addi r12, r4, 0 | 	jal r15, __muldf3
	lw r10, 0(r3) | 	addi r8, r30, -160 | 	lw r9, -152(r30) | 	lui r11, 106522
	or r3, r8, r2 | 	addi r6, r11, 26 | 	lui r11, 257952
	addi r12, r11, 416 | 	addi r11, r6, 0 | 	jal r15, __adddf3
	lw r10, 0(r3) | 	lw r9, -160(r30) | 	addi r8, r30, -168 | 	addi r11, r5, 0
	or r3, r8, r2 | 	addi r12, r4, 0 | 	jal r15, __muldf3
	lw r10, 0(r3) | 	addi r8, r30, -176 | 	lw r9, -168(r30) | 	lui r11, 258720
	or r3, r8, r2 | 	addi r12, r11, 416 | 	addi r11, r6, 0 | 	jal r15, __adddf3
	lw r10, 0(r3) | 	lw r9, -176(r30) | 	addi r8, r30, -184 | 	addi r11, r5, 0
	or r3, r8, r2 | 	addi r12, r4, 0 | 	jal r15, __muldf3
	lw r10, 0(r3) | 	addi r8, r30, -192 | 	lw r9, -184(r30) | 	lui r11, 93207
	or r3, r8, r2 | 	addi r11, r11, -1001 | 	lui r12, 259436
	addi r12, r12, 364 | 	jal r15, __adddf3
	lw r10, 0(r3) | 	lw r9, -192(r30) | 	addi r8, r30, -200 | 	addi r11, r5, 0
	or r3, r8, r2 | 	addi r12, r4, 0 | 	jal r15, __muldf3
	lw r10, 0(r3) | 	addi r8, r30, -208 | 	lw r9, -200(r30) | 	lui r11, 69905
	or r3, r8, r2 | 	addi r11, r11, 273 | 	lui r12, 260113
	addi r12, r12, 273 | 	jal r15, __adddf3
	lw r10, 0(r3) | 	lw r9, -208(r30) | 	addi r8, r30, -216 | 	addi r11, r5, 0
	or r3, r8, r2 | 	addi r12, r4, 0 | 	jal r15, __muldf3
	lw r10, 0(r3) | 	addi r8, r30, -224 | 	lw r9, -216(r30) | 	lui r11, 349525
	or r3, r8, r2 | 	addi r6, r11, 1365 | 	lui r11, 260693
	addi r12, r11, 1365 | 	addi r11, r6, 0 | 	jal r15, __adddf3
	lw r10, 0(r3) | 	lw r9, -224(r30) | 	addi r8, r30, -232 | 	addi r11, r5, 0
	or r3, r8, r2 | 	addi r12, r4, 0 | 	jal r15, __muldf3
	lw r10, 0(r3) | 	addi r8, r30, -240 | 	lw r9, -232(r30) | 	lui r11, 261205
	or r3, r8, r2 | 	addi r12, r11, 1365 | 	addi r11, r6, 0 | 	jal r15, __adddf3
	lw r10, 0(r3) | 	lw r9, -240(r30) | 	addi r8, r30, -248 | 	addi r11, r5, 0
	or r3, r8, r2 | 	addi r12, r4, 0 | 	jal r15, __muldf3
	lw r10, 0(r3) | 	addi r8, r30, -256 | 	lw r9, -248(r30)
	or r3, r8, r2 | 	lw r7, -328(r30) | 	lw r12, -324(r30)
	addi r11, r7, 0 | 	jal r15, __adddf3
	lw r10, 0(r3) | 	lw r9, -256(r30) | 	addi r8, r30, -264 | 	addi r11, r5, 0
	or r3, r8, r2 | 	addi r12, r4, 0 | 	jal r15, __muldf3
	lw r10, 0(r3) | 	addi r8, r30, -272 | 	lw r9, -264(r30) | 	lui r11, 261888
	or r6, r8, r2 | 	addi r3, r11, 0 | 	addi r11, r7, 0
	addi r12, r3, 0 | 	jal r15, __adddf3
	lw r10, 0(r6) | 	lw r9, -272(r30) | 	addi r8, r30, -280 | 	addi r11, r5, 0
	or r6, r8, r2 | 	addi r12, r4, 0 | 	jal r15, __muldf3
	lw r10, 0(r6) | 	addi r8, r30, -288 | 	lw r9, -280(r30) | 	addi r11, r7, 0
	or r2, r8, r2 | 	addi r12, r3, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -288(r30) | 	addi r8, r0, 1022 | 	addi r11, r0, 2045
	add r8, r1, r8
	bltu r11, r8, .LBB19_7
# %bb.6:
	addi r8, r0, 20 | 	lui r11, 261888
	sll r8, r1, r8 | 	addi r11, r11, 0
	add r12, r8, r11 | 	addi r11, r0, 4 | 	addi r8, r30, -320
	or r1, r8, r11 | 	addi r11, r0, 0 | 	jal r15, __muldf3
	lw r5, 0(r1) | 	lw r4, -320(r30) | 	jal r0, .LBB19_11
.LBB19_7:
	addi r8, r0, 1024
	blt r1, r8, .LBB19_9
# %bb.8:
	addi r11, r0, 4 | 	addi r8, r30, -312
	or r1, r8, r11 | 	lui r11, 524032
	addi r12, r11, 0 | 	addi r11, r0, 0 | 	jal r15, __muldf3
	lw r5, 0(r1) | 	lw r4, -312(r30) | 	jal r0, .LBB19_11
.LBB19_9:
	addi r4, r0, 0 | 	addi r8, r0, -1074
	addi r5, r4, 0 | 	bltu r1, r8, .LBB19_11
# %bb.10:
	addi r8, r30, -296 | 	lui r11, 256 | 	addi r2, r0, 0 | 	addi r3, r0, 4
	or r4, r8, r3 | 	addi r12, r11, 0 | 	addi r11, r2, 0 | 	jal r15, __muldf3
	addi r8, r0, 20 | 	lui r11, 523520 | 	lw r10, 0(r4) | 	lw r9, -296(r30)
	sll r8, r1, r8 | 	addi r11, r11, 0
	add r12, r8, r11 | 	addi r8, r30, -304 | 	addi r11, r2, 0
	or r1, r8, r3 | 	jal r15, __muldf3
	lw r5, 0(r1) | 	lw r4, -304(r30)
.LBB19_11:
	addi r8, r4, 0 | 	addi r9, r5, 0 | 	jal r15, __truncdfsf2
	addi r24, r8, 0 | 	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end19:
	.size	expf, .Lfunc_end19-expf
                                        # -- End function
	.globl	log                             # -- Begin function log
	.p2align	2
	.type	log,@function
log:                                    # @log
# %bb.0:
	win 1
	addi r8, r0, 20 | 	addi r9, r0, 2047 | 	addi r14, r30, -336 | 	sw r1, -4(r30)
	srl r8, r26, r8 | 	sw r2, -8(r30) | 	sw r3, -12(r30) | 	addi r1, r24, 0
	and r2, r8, r9 | 	sw r4, -16(r30) | 	sw r5, -20(r30)
	sw r6, -24(r30) | 	sw r7, -28(r30) | 	bne r2, r9, .LBB20_5
# %bb.1:
	lui r8, 256 | 	addi r9, r0, 0
	addi r8, r8, -1
	and r8, r26, r8
	or r8, r25, r8
	beq r8, r9, .LBB20_3
# %bb.2:
	addi r9, r0, 4 | 	addi r8, r30, -320 | 	addi r10, r26, 0 | 	addi r11, r25, 0
	or r2, r8, r9 | 	addi r9, r25, 0 | 	addi r12, r26, 0 | 	jal r15, __adddf3
	lw r26, 0(r2) | 	lw r25, -320(r30) | 	jal r0, .LBB20_9
.LBB20_5:
	addi r8, r0, -1
	blt r8, r26, .LBB20_6
	jal r0, .LBB20_4
.LBB20_6:
	or r8, r25, r26 | 	addi r9, r0, 0
	bne r8, r9, .LBB20_8
	jal r0, .LBB20_7
.LBB20_8:
	lui r9, 275712 | 	addi r7, r0, 4 | 	addi r8, r30, -40 | 	addi r4, r0, 0
	or r3, r8, r7 | 	addi r11, r4, 0 | 	addi r5, r25, 0 | 	addi r10, r26, 0
	addi r6, r26, 0 | 	addi r12, r9, 0 | 	addi r9, r25, 0 | 	jal r15, __muldf3
	lw r9, -40(r30) | 	pcmp.i p1, r2, 0, eq | 	lw r8, 0(r3) | 	pcmp.i p2, r2, 0, eq | 	addi r11, r0, 2047 | 	addi r10, r0, 20
	psel r9, r9, r5, p1 | 	psel r8, r8, r6, p2
	srl r10, r8, r10
	and r10, r10, r11 | 	sub r11, r9, r4
	sltu r11, r0, r11 | 	sw r10, -332(r30) | 	lui r10, 256
	addi r10, r10, -1
	and r8, r8, r10
	add r8, r8, r11 | 	addi r11, r0, -1
	add r9, r9, r11 | 	addi r11, r0, 1
	add r3, r9, r11
	sub r9, r3, r4
	sltiu r9, r9, 1
	add r8, r8, r9 | 	lui r9, 261632
	add r8, r8, r10 | 	addi r9, r9, 0
	sw r9, -336(r30) | 	add r5, r8, r9 | 	lui r8, 419828
	addi r9, r5, 0 | 	addi r10, r8, -1075 | 	lui r8, 261994
	addi r11, r8, 158 | 	addi r8, r3, 0 | 	jal r15, __gtdf2
	addi r6, r8, 0 | 	sw r1, -324(r30) | 	addi r11, r4, 0 | 	addi r9, r3, 0
	slt r8, r4, r6 | 	lw r12, -336(r30) | 	addi r10, r5, 0
	sw r8, -328(r30) | 	addi r8, r30, -48
	or r1, r8, r7 | 	jal r15, __muldf3
	lw r8, 0(r1) | 	addi r11, r0, -1077 | 	pcmp.i p5, r2, 0, eq | 	lw r9, -48(r30) | 	pcmp.i p4, r6, 1, lt | 	addi r2, r4, 0
	psel r9, r9, r3, !p4 | 	pcmp.i p3, r6, 1, lt
	psel r10, r8, r5, !p3 | 	addi r8, r0, -1023
	psel r8, r11, r8, p5 | 	lw r11, -332(r30)
	add r8, r8, r11 | 	lui r11, 786176
	sw r8, -332(r30) | 	addi r8, r30, -56 | 	addi r12, r11, 0 | 	addi r11, r2, 0
	or r1, r8, r7 | 	jal r15, __adddf3
	lw r4, -56(r30) | 	lui r9, 262144 | 	addi r8, r30, -64 | 	addi r11, r2, 0
	lw r3, 0(r1) | 	or r1, r8, r7 | 	addi r12, r9, 0 | 	addi r9, r4, 0
	addi r10, r3, 0 | 	jal r15, __adddf3
	addi r8, r30, -72 | 	addi r9, r4, 0 | 	lw r11, -64(r30) | 	lw r12, 0(r1)
	or r1, r8, r7 | 	addi r10, r3, 0 | 	jal r15, __divdf3
	lw r4, -72(r30) | 	lw r3, 0(r1) | 	addi r8, r30, -80
	addi r9, r4, 0 | 	addi r11, r4, 0 | 	addi r12, r3, 0 | 	or r1, r8, r7
	addi r10, r3, 0 | 	jal r15, __muldf3
	lui r9, 364722 | 	lw r6, -80(r30) | 	lw r5, 0(r1) | 	addi r8, r30, -88
	addi r11, r9, 356 | 	lui r9, 260708 | 	or r1, r8, r7 | 	addi r10, r5, 0
	addi r12, r9, 712 | 	addi r9, r6, 0 | 	jal r15, __muldf3
	lui r11, 99864 | 	lui r12, 260742 | 	lw r9, -88(r30) | 	addi r8, r30, -96
	addi r11, r11, 1560 | 	addi r12, r12, 390 | 	lw r10, 0(r1) | 	or r1, r8, r7
	jal r15, __adddf3
	addi r11, r6, 0 | 	addi r12, r5, 0 | 	lw r9, -96(r30) | 	addi r8, r30, -104
	lw r10, 0(r1) | 	or r1, r8, r7 | 	jal r15, __muldf3
	lui r11, 772635 | 	lui r12, 260783 | 	lw r9, -104(r30) | 	addi r8, r30, -112
	addi r11, r11, -216 | 	addi r12, r12, 646 | 	lw r10, 0(r1) | 	or r1, r8, r7
	jal r15, __adddf3
	addi r11, r6, 0 | 	addi r12, r5, 0 | 	lw r9, -112(r30) | 	addi r8, r30, -120
	lw r10, 0(r1) | 	or r1, r8, r7 | 	jal r15, __muldf3
	lui r11, 123362 | 	lui r12, 260834 | 	lw r9, -120(r30) | 	addi r8, r30, -128
	addi r11, r11, -482 | 	addi r12, r12, -482 | 	lw r10, 0(r1) | 	or r1, r8, r7
	jal r15, __adddf3
	addi r11, r6, 0 | 	addi r12, r5, 0 | 	lw r9, -128(r30) | 	addi r8, r30, -136
	lw r10, 0(r1) | 	or r1, r8, r7 | 	jal r15, __muldf3
	lui r11, 69905 | 	lui r12, 260881 | 	lw r9, -136(r30) | 	addi r8, r30, -144
	addi r11, r11, 273 | 	addi r12, r12, 273 | 	lw r10, 0(r1) | 	or r1, r8, r7
	jal r15, __adddf3
	addi r11, r6, 0 | 	lw r9, -144(r30) | 	addi r12, r5, 0 | 	addi r8, r30, -152
	lw r10, 0(r1) | 	or r1, r8, r7 | 	jal r15, __muldf3
	lui r11, 80660 | 	lw r9, -152(r30) | 	lui r12, 260923 | 	addi r8, r30, -160
	addi r11, r11, -1260 | 	addi r12, r12, 315 | 	lw r10, 0(r1) | 	or r1, r8, r7
	jal r15, __adddf3
	lw r9, -160(r30) | 	addi r11, r6, 0 | 	addi r8, r30, -168 | 	addi r12, r5, 0
	lw r10, 0(r1) | 	or r1, r8, r7 | 	jal r15, __muldf3
	lw r9, -168(r30) | 	lui r11, 476625 | 	addi r8, r30, -176 | 	lui r12, 260980
	addi r11, r11, 1862 | 	addi r12, r12, 1489 | 	lw r10, 0(r1) | 	or r1, r8, r7
	jal r15, __adddf3
	lw r9, -176(r30) | 	addi r8, r30, -184 | 	addi r11, r6, 0 | 	addi r12, r5, 0
	lw r10, 0(r1) | 	or r1, r8, r7 | 	jal r15, __muldf3
	lw r9, -184(r30) | 	addi r8, r30, -192 | 	lui r11, 116508 | 	lui r12, 261063
	addi r11, r11, 1820 | 	addi r12, r12, 455 | 	lw r10, 0(r1) | 	or r1, r8, r7
	jal r15, __adddf3
	lw r9, -192(r30) | 	addi r8, r30, -200 | 	addi r11, r6, 0 | 	addi r12, r5, 0
	lw r10, 0(r1) | 	or r1, r8, r7 | 	jal r15, __muldf3
	lw r9, -200(r30) | 	addi r8, r30, -208 | 	lui r11, 599186 | 	lui r12, 261157
	addi r11, r11, 1170 | 	addi r12, r12, -1756 | 	lw r10, 0(r1) | 	or r1, r8, r7
	jal r15, __adddf3
	lw r9, -208(r30) | 	addi r8, r30, -216 | 	addi r11, r6, 0 | 	addi r12, r5, 0
	lw r10, 0(r1) | 	or r1, r8, r7 | 	jal r15, __muldf3
	lw r9, -216(r30) | 	addi r8, r30, -224 | 	lui r11, 629146 | 	lui r12, 261274
	addi r11, r11, -1638 | 	addi r12, r12, -1639 | 	lw r10, 0(r1) | 	or r1, r8, r7
	jal r15, __adddf3
	lw r9, -224(r30) | 	addi r8, r30, -232 | 	addi r11, r6, 0 | 	addi r12, r5, 0
	lw r10, 0(r1) | 	or r1, r8, r7 | 	jal r15, __muldf3
	lw r9, -232(r30) | 	addi r8, r30, -240 | 	lui r11, 349525 | 	lui r12, 261461
	addi r11, r11, 1365 | 	lw r10, 0(r1) | 	or r1, r8, r7 | 	addi r12, r12, 1365
	jal r15, __adddf3
	lw r9, -240(r30) | 	addi r8, r30, -248 | 	addi r11, r6, 0 | 	lw r10, 0(r1)
	or r1, r8, r7 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r9, -248(r30) | 	addi r8, r30, -256 | 	lui r11, 261888 | 	lw r10, 0(r1)
	or r1, r8, r7 | 	addi r12, r11, 0 | 	addi r11, r2, 0 | 	jal r15, __adddf3
	lw r9, -332(r30) | 	lw r8, -328(r30) | 	addi r10, r3, 0 | 	addi r11, r4, 0
	add r6, r9, r8 | 	addi r9, r4, 0 | 	addi r8, r30, -264 | 	lw r5, -256(r30)
	lw r2, 0(r1) | 	or r1, r8, r7 | 	addi r12, r3, 0 | 	jal r15, __adddf3
	lw r9, -264(r30) | 	addi r8, r30, -272 | 	lw r10, 0(r1) | 	addi r11, r5, 0
	or r1, r8, r7 | 	addi r12, r2, 0 | 	jal r15, __muldf3
	addi r9, r6, 0 | 	addi r8, r30, -280 | 	lw r2, 0(r1) | 	lw r3, -272(r30)
	or r1, r8, r7 | 	jal r15, __floatsidf
	lui r9, 1043968 | 	lw r5, -280(r30) | 	addi r8, r30, -288 | 	lw r4, 0(r1)
	or r1, r8, r7 | 	addi r11, r9, 0 | 	lui r9, 261731 | 	addi r10, r4, 0
	addi r12, r9, -446 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	addi r8, r30, -296 | 	lw r9, -288(r30) | 	lw r10, 0(r1) | 	addi r11, r3, 0
	or r1, r8, r7 | 	addi r12, r2, 0 | 	jal r15, __adddf3
	addi r8, r30, -304 | 	lui r9, 219028 | 	lw r2, 0(r1) | 	lw r3, -296(r30)
	or r1, r8, r7 | 	addi r11, r9, -906 | 	lui r9, 253604 | 	addi r10, r4, 0
	addi r12, r9, -1553 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	addi r8, r30, -312 | 	lw r10, 0(r1) | 	lw r9, -304(r30) | 	addi r11, r3, 0
	or r1, r8, r7 | 	addi r12, r2, 0 | 	jal r15, __adddf3
	lw r26, 0(r1) | 	lw r1, -324(r30)
	lw r25, -312(r30)
.LBB20_9:
	sw r25, 0(r1) | 	sw r26, 4(r1)
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.LBB20_3:
	addi r8, r0, -1
	blt r8, r26, .LBB20_9
.LBB20_4:
	auipc_hi r8, errno | 	addi r9, r0, 33 | 	addi r25, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524160
	addi r26, r8, 0 | 	jal r0, .LBB20_9
.LBB20_7:
	auipc_hi r8, errno | 	addi r9, r0, 34 | 	addi r25, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 1048320
	addi r26, r8, 0 | 	jal r0, .LBB20_9
.Lfunc_end20:
	.size	log, .Lfunc_end20-log
                                        # -- End function
	.globl	logf                            # -- Begin function logf
	.p2align	2
	.type	logf,@function
logf:                                   # @logf
# %bb.0:
	win 1
	addi r10, r0, 4 | 	addi r8, r30, -40 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	sw r3, -12(r30) | 	sw r4, -16(r30) | 	or r1, r8, r10 | 	addi r9, r24, 0
	sw r5, -20(r30) | 	sw r6, -24(r30) | 	addi r14, r30, -352
	sw r7, -28(r30) | 	jal r15, __extendsfdf2
	lw r3, 0(r1) | 	addi r8, r0, 20 | 	addi r9, r0, 2047 | 	lw r2, -40(r30)
	srl r8, r3, r8
	and r7, r8, r9
	bne r7, r9, .LBB21_5
# %bb.1:
	lui r8, 256 | 	addi r9, r0, 0
	addi r8, r8, -1
	and r8, r3, r8
	or r8, r2, r8
	beq r8, r9, .LBB21_3
# %bb.2:
	addi r9, r0, 4 | 	addi r8, r30, -328 | 	addi r10, r3, 0 | 	addi r11, r2, 0
	or r1, r8, r9 | 	addi r9, r2, 0 | 	addi r12, r3, 0 | 	jal r15, __adddf3
	lw r3, 0(r1) | 	lw r2, -328(r30) | 	jal r0, .LBB21_9
.LBB21_5:
	addi r8, r0, -1
	blt r8, r3, .LBB21_6
	jal r0, .LBB21_4
.LBB21_6:
	or r8, r2, r3 | 	addi r9, r0, 0
	bne r8, r9, .LBB21_8
	jal r0, .LBB21_7
.LBB21_8:
	lui r9, 275712 | 	addi r6, r0, 4 | 	addi r8, r30, -48 | 	addi r1, r0, 0
	or r4, r8, r6 | 	addi r11, r1, 0 | 	addi r10, r3, 0 | 	addi r12, r9, 0
	addi r9, r2, 0 | 	jal r15, __muldf3
	lw r9, -48(r30) | 	pcmp.i p1, r7, 0, eq | 	lw r8, 0(r4) | 	pcmp.i p2, r7, 0, eq | 	addi r11, r0, 2047 | 	addi r10, r0, 20
	psel r9, r9, r2, p1 | 	psel r8, r8, r3, p2
	srl r10, r8, r10
	and r10, r10, r11 | 	sub r11, r9, r1
	sltu r11, r0, r11 | 	sw r10, -336(r30) | 	lui r10, 256
	addi r10, r10, -1
	and r8, r8, r10
	add r8, r8, r11 | 	addi r11, r0, -1
	add r9, r9, r11 | 	addi r11, r0, 1
	add r2, r9, r11
	sub r9, r2, r1
	sltiu r9, r9, 1
	add r8, r8, r9 | 	lui r9, 261632
	add r8, r8, r10 | 	addi r3, r9, 0
	add r4, r8, r3 | 	lui r8, 419828
	addi r9, r4, 0 | 	addi r10, r8, -1075 | 	lui r8, 261994
	addi r11, r8, 158 | 	addi r8, r2, 0 | 	jal r15, __gtdf2
	addi r5, r8, 0 | 	addi r11, r1, 0 | 	addi r9, r2, 0 | 	addi r12, r3, 0
	slt r8, r11, r5 | 	sw r11, -340(r30) | 	addi r10, r4, 0
	sw r8, -332(r30) | 	addi r8, r30, -56
	or r1, r8, r6 | 	jal r15, __muldf3
	lw r8, 0(r1) | 	addi r11, r0, -1077 | 	pcmp.i p5, r7, 0, eq | 	lw r9, -56(r30) | 	pcmp.i p4, r5, 1, lt
	psel r9, r9, r2, !p4 | 	lw r7, -340(r30) | 	pcmp.i p3, r5, 1, lt
	psel r10, r8, r4, !p3 | 	addi r8, r0, -1023
	psel r8, r11, r8, p5 | 	lw r11, -336(r30)
	add r8, r8, r11 | 	lui r11, 786176
	sw r8, -336(r30) | 	addi r8, r30, -64 | 	addi r12, r11, 0 | 	addi r11, r7, 0
	or r1, r8, r6 | 	jal r15, __adddf3
	lw r3, -64(r30) | 	lui r9, 262144 | 	addi r8, r30, -72 | 	addi r11, r7, 0
	lw r2, 0(r1) | 	or r1, r8, r6 | 	addi r12, r9, 0 | 	addi r9, r3, 0
	addi r10, r2, 0 | 	jal r15, __adddf3
	addi r8, r30, -80 | 	addi r9, r3, 0 | 	lw r11, -72(r30) | 	lw r12, 0(r1)
	or r1, r8, r6 | 	addi r10, r2, 0 | 	jal r15, __divdf3
	lw r3, -80(r30) | 	lw r2, 0(r1) | 	addi r8, r30, -88
	addi r9, r3, 0 | 	addi r11, r3, 0 | 	addi r12, r2, 0 | 	or r1, r8, r6
	addi r10, r2, 0 | 	jal r15, __muldf3
	lui r9, 364722 | 	lw r5, -88(r30) | 	lw r4, 0(r1) | 	addi r8, r30, -96
	addi r11, r9, 356 | 	lui r9, 260708 | 	or r1, r8, r6 | 	addi r10, r4, 0
	addi r12, r9, 712 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 99864 | 	lui r12, 260742 | 	lw r9, -96(r30) | 	addi r8, r30, -104
	addi r11, r11, 1560 | 	addi r12, r12, 390 | 	lw r10, 0(r1) | 	or r1, r8, r6
	jal r15, __adddf3
	addi r11, r5, 0 | 	addi r12, r4, 0 | 	lw r9, -104(r30) | 	addi r8, r30, -112
	lw r10, 0(r1) | 	or r1, r8, r6 | 	jal r15, __muldf3
	lui r11, 772635 | 	lui r12, 260783 | 	lw r9, -112(r30) | 	addi r8, r30, -120
	addi r11, r11, -216 | 	addi r12, r12, 646 | 	lw r10, 0(r1) | 	or r1, r8, r6
	jal r15, __adddf3
	addi r11, r5, 0 | 	addi r12, r4, 0 | 	lw r9, -120(r30) | 	addi r8, r30, -128
	lw r10, 0(r1) | 	or r1, r8, r6 | 	jal r15, __muldf3
	lui r11, 123362 | 	lui r12, 260834 | 	lw r9, -128(r30) | 	addi r8, r30, -136
	addi r11, r11, -482 | 	addi r12, r12, -482 | 	lw r10, 0(r1) | 	or r1, r8, r6
	jal r15, __adddf3
	addi r11, r5, 0 | 	addi r12, r4, 0 | 	lw r9, -136(r30) | 	addi r8, r30, -144
	lw r10, 0(r1) | 	or r1, r8, r6 | 	jal r15, __muldf3
	lui r11, 69905 | 	lui r12, 260881 | 	lw r9, -144(r30) | 	addi r8, r30, -152
	addi r11, r11, 273 | 	addi r12, r12, 273 | 	lw r10, 0(r1) | 	or r1, r8, r6
	jal r15, __adddf3
	addi r11, r5, 0 | 	lw r9, -152(r30) | 	addi r12, r4, 0 | 	addi r8, r30, -160
	lw r10, 0(r1) | 	or r1, r8, r6 | 	jal r15, __muldf3
	lui r11, 80660 | 	lw r9, -160(r30) | 	lui r12, 260923 | 	addi r8, r30, -168
	addi r11, r11, -1260 | 	addi r12, r12, 315 | 	lw r10, 0(r1) | 	or r1, r8, r6
	jal r15, __adddf3
	lw r9, -168(r30) | 	addi r11, r5, 0 | 	addi r8, r30, -176 | 	addi r12, r4, 0
	lw r10, 0(r1) | 	or r1, r8, r6 | 	jal r15, __muldf3
	lw r9, -176(r30) | 	lui r11, 476625 | 	addi r8, r30, -184 | 	lui r12, 260980
	addi r11, r11, 1862 | 	addi r12, r12, 1489 | 	lw r10, 0(r1) | 	or r1, r8, r6
	jal r15, __adddf3
	lw r9, -184(r30) | 	addi r8, r30, -192 | 	addi r11, r5, 0 | 	addi r12, r4, 0
	lw r10, 0(r1) | 	or r1, r8, r6 | 	jal r15, __muldf3
	lw r9, -192(r30) | 	addi r8, r30, -200 | 	lui r11, 116508 | 	lui r12, 261063
	addi r11, r11, 1820 | 	addi r12, r12, 455 | 	lw r10, 0(r1) | 	or r1, r8, r6
	jal r15, __adddf3
	lw r9, -200(r30) | 	addi r8, r30, -208 | 	addi r11, r5, 0 | 	addi r12, r4, 0
	lw r10, 0(r1) | 	or r1, r8, r6 | 	jal r15, __muldf3
	lw r9, -208(r30) | 	addi r8, r30, -216 | 	lui r11, 599186 | 	lui r12, 261157
	addi r11, r11, 1170 | 	addi r12, r12, -1756 | 	lw r10, 0(r1) | 	or r1, r8, r6
	jal r15, __adddf3
	lw r9, -216(r30) | 	addi r8, r30, -224 | 	addi r11, r5, 0 | 	addi r12, r4, 0
	lw r10, 0(r1) | 	or r1, r8, r6 | 	jal r15, __muldf3
	lw r9, -224(r30) | 	addi r8, r30, -232 | 	lui r11, 629146 | 	lui r12, 261274
	addi r11, r11, -1638 | 	addi r12, r12, -1639 | 	lw r10, 0(r1) | 	or r1, r8, r6
	jal r15, __adddf3
	lw r9, -232(r30) | 	addi r8, r30, -240 | 	addi r11, r5, 0 | 	addi r12, r4, 0
	lw r10, 0(r1) | 	or r1, r8, r6 | 	jal r15, __muldf3
	lw r9, -240(r30) | 	addi r8, r30, -248 | 	lui r11, 349525 | 	lui r12, 261461
	addi r11, r11, 1365 | 	lw r10, 0(r1) | 	or r1, r8, r6 | 	addi r12, r12, 1365
	jal r15, __adddf3
	lw r9, -248(r30) | 	addi r8, r30, -256 | 	addi r11, r5, 0 | 	lw r10, 0(r1)
	or r1, r8, r6 | 	addi r12, r4, 0 | 	jal r15, __muldf3
	lw r9, -256(r30) | 	addi r8, r30, -264 | 	lui r11, 261888 | 	lw r10, 0(r1)
	or r1, r8, r6 | 	addi r12, r11, 0 | 	addi r11, r7, 0 | 	jal r15, __adddf3
	lw r9, -336(r30) | 	lw r8, -332(r30) | 	addi r10, r2, 0 | 	addi r11, r3, 0
	add r5, r9, r8 | 	addi r9, r3, 0 | 	addi r8, r30, -272 | 	lw r4, -264(r30)
	lw r1, 0(r1) | 	or r7, r8, r6 | 	addi r12, r2, 0 | 	jal r15, __adddf3
	lw r9, -272(r30) | 	addi r8, r30, -280 | 	lw r10, 0(r7) | 	addi r11, r4, 0
	or r2, r8, r6 | 	addi r12, r1, 0 | 	jal r15, __muldf3
	addi r9, r5, 0 | 	addi r8, r30, -288 | 	lw r1, 0(r2) | 	lw r2, -280(r30)
	or r3, r8, r6 | 	jal r15, __floatsidf
	lui r9, 1043968 | 	lw r4, -288(r30) | 	addi r8, r30, -296 | 	lw r3, 0(r3)
	or r5, r8, r6 | 	addi r11, r9, 0 | 	lui r9, 261731 | 	addi r10, r3, 0
	addi r12, r9, -446 | 	addi r9, r4, 0 | 	jal r15, __muldf3
	addi r8, r30, -304 | 	lw r9, -296(r30) | 	lw r10, 0(r5) | 	addi r11, r2, 0
	or r5, r8, r6 | 	addi r12, r1, 0 | 	jal r15, __adddf3
	addi r8, r30, -312 | 	lui r9, 219028 | 	lw r1, 0(r5) | 	lw r2, -304(r30)
	or r5, r8, r6 | 	addi r11, r9, -906 | 	lui r9, 253604 | 	addi r10, r3, 0
	addi r12, r9, -1553 | 	addi r9, r4, 0 | 	jal r15, __muldf3
	addi r8, r30, -320 | 	lw r10, 0(r5) | 	lw r9, -312(r30) | 	addi r11, r2, 0
	or r3, r8, r6 | 	addi r12, r1, 0 | 	jal r15, __adddf3
	lw r3, 0(r3) | 	lw r2, -320(r30)
.LBB21_9:
	addi r8, r2, 0 | 	addi r9, r3, 0 | 	jal r15, __truncdfsf2
	addi r24, r8, 0 | 	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.LBB21_3:
	addi r8, r0, -1
	blt r8, r3, .LBB21_9
.LBB21_4:
	auipc_hi r8, errno | 	addi r9, r0, 33 | 	addi r2, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524160
	addi r3, r8, 0 | 	jal r0, .LBB21_9
.LBB21_7:
	auipc_hi r8, errno | 	addi r9, r0, 34 | 	addi r2, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 1048320
	addi r3, r8, 0 | 	jal r0, .LBB21_9
.Lfunc_end21:
	.size	logf, .Lfunc_end21-logf
                                        # -- End function
	.globl	pow                             # -- Begin function pow
	.p2align	2
	.type	pow,@function
pow:                                    # @pow
# %bb.0:
	win 1
	lui r8, 261888 | 	addi r14, r30, -1264 | 	sw r1, -4(r30) | 	addi r1, r26, 0
	sw r2, -8(r30) | 	sw r3, -12(r30) | 	addi r2, r28, 0 | 	addi r9, r1, 0
	sw r4, -16(r30) | 	sw r5, -20(r30) | 	addi r5, r27, 0 | 	addi r4, r24, 0
	sw r6, -24(r30) | 	addi r6, r0, 0 | 	sw r7, -28(r30) | 	addi r7, r8, 0
	addi r8, r25, 0 | 	addi r10, r6, 0 | 	addi r11, r7, 0
	addi r3, r8, 0 | 	jal r15, __eqdf2
	beq r8, r6, .LBB22_81
# %bb.1:
	addi r8, r5, 0 | 	sw r1, -1228(r30) | 	addi r1, r0, 0 | 	addi r9, r2, 0
	addi r10, r1, 0 | 	addi r11, r1, 0 | 	jal r15, __eqdf2
	beq r8, r1, .LBB22_81
# %bb.2:
	lui r8, 524160 | 	addi r6, r0, 0 | 	lw r9, -1228(r30) | 	addi r10, r5, 0
	addi r7, r8, 0 | 	addi r8, r3, 0 | 	addi r11, r2, 0 | 	jal r15, __unorddf2
	bne r8, r6, .LBB22_81
# %bb.3:
	lui r8, 261888 | 	addi r1, r0, 0 | 	addi r9, r2, 0
	addi r11, r8, 0 | 	addi r8, r5, 0 | 	addi r10, r1, 0 | 	jal r15, __eqdf2
	beq r8, r1, .LBB22_4
	jal r0, .LBB22_5
.LBB22_4:
	addi r6, r3, 0 | 	lw r7, -1228(r30) | 	jal r0, .LBB22_81
.LBB22_5:
	addi r9, r2, 0 | 	addi r8, r5, 0 | 	addi r7, r0, 0
	addi r10, r7, 0 | 	addi r11, r7, 0 | 	jal r15, __ltdf2
	lui r9, 524288 | 	pcmp.i p1, r8, 0, lt | 	lui r8, 82826
	addi r9, r9, 0 | 	addi r10, r8, 256 | 	lui r8, 278004
	xor r9, r2, r9 | 	addi r11, r8, -1637 | 	addi r8, r5, 0
	psel r6, r9, r2, p1
	addi r9, r6, 0 | 	jal r15, __ltdf2
	addi r9, r0, -1 | 	addi r12, r5, 0 | 	addi r5, r7, 0
	sw r12, -1232(r30) | 	blt r9, r8, .LBB22_16
# %bb.6:
	addi r8, r0, 20 | 	addi r9, r0, 2047 | 	addi r11, r0, 1074 | 	addi r5, r12, 0
	srl r8, r6, r8
	and r10, r8, r9 | 	addi r8, r12, 0 | 	addi r9, r6, 0
	bltu r11, r10, .LBB22_14
# %bb.7:
	addi r8, r0, 1022
	bltu r8, r10, .LBB22_10
# %bb.8:
	lui r8, 524288 | 	addi r11, r0, 0 | 	addi r9, r6, 0
	addi r8, r8, -1
	and r8, r2, r8
	or r10, r5, r8 | 	addi r8, r5, 0
	beq r10, r11, .LBB22_14
# %bb.9:
	lui r8, 786176 | 	pcmp.i p1, r6, 0, lt
	addi r9, r8, 0 | 	addi r8, r0, 0
	psel r9, r8, r9, !p1 | 	jal r0, .LBB22_14
.LBB22_10:
	addi r8, r0, 1075 | 	addi r9, r0, 4 | 	addi r1, r0, 0
	sub r11, r8, r10 | 	addi r8, r30, -40 | 	addi r10, r1, 0
	or r7, r8, r9 | 	addi r9, r0, 1 | 	jal r15, __ashldi3
	lw r11, -40(r30) | 	lw r10, 0(r7) | 	addi r9, r0, -1
	sub r8, r11, r1 | 	add r9, r11, r9
	sltiu r8, r8, 1 | 	and r9, r9, r5
	sub r8, r10, r8
	and r8, r8, r6
	or r12, r9, r8 | 	addi r8, r5, 0 | 	addi r9, r6, 0
	beq r12, r1, .LBB22_14
# %bb.11:
	addi r8, r0, 0
	sub r9, r11, r8
	sltu r9, r0, r9
	add r9, r10, r9
	sub r9, r8, r9 | 	sub r8, r8, r11
	and r12, r8, r5 | 	addi r8, r0, -1 | 	and r9, r9, r6
	blt r8, r6, .LBB22_13
	jal r0, .LBB22_12
.LBB22_13:
	addi r8, r12, 0
.LBB22_14:
	addi r7, r0, 0 | 	addi r10, r5, 0 | 	addi r11, r6, 0 | 	jal r15, __nedf2
	bne r8, r7, .LBB22_15
# %bb.19:
	addi r9, r2, 0 | 	addi r1, r0, 0 | 	addi r8, r5, 0 | 	sw r2, -1236(r30)
	addi r10, r1, 0 | 	addi r11, r1, 0 | 	jal r15, __ltdf2
	addi r9, r0, 4 | 	addi r10, r6, 0 | 	addi r7, r8, 0 | 	addi r8, r30, -48
	or r2, r8, r9 | 	addi r9, r5, 0 | 	jal r15, __fixdfdi
	lw r9, -48(r30) | 	lw r8, 0(r2) | 	pcmp.i p2, r7, 0, lt | 	pcmp.i p1, r7, 0, lt | 	addi r7, r0, 1 | 	lui r13, 2
	sub r10, r9, r1 | 	sub r11, r1, r9 | 	addi r13, r13, 0
	sltu r10, r0, r10
	add r10, r8, r10
	sub r10, r1, r10
	psel r16, r10, r8, p1 | 	psel r10, r11, r9, p2
	and r11, r10, r7
	sw r11, -1252(r30) | 	lui r11, 1
	addi r11, r11, 0
	add r11, r10, r11
	sltu r10, r11, r10 | 	sltu r11, r13, r11
	add r10, r16, r10
	sub r12, r10, r1 | 	pcmp.i p3, r10, 0, eq
	sltu r12, r0, r12
	psel r10, r11, r12, p3
	and r10, r10, r7
	bne r10, r1, .LBB22_20
# %bb.21:
	or r10, r9, r8 | 	addi r13, r0, 0 | 	lui r11, 261888 | 	sw r16, -1260(r30)
	sw r4, -1256(r30) | 	addi r16, r11, 0 | 	beq r10, r13, .LBB22_24
# %bb.22:
	addi r13, r0, 0 | 	pcmp.i p1, r8, 0, lt | 	pcmp.i p2, r8, 0, lt
	sub r10, r13, r9
	psel r1, r10, r9, p1 | 	sub r9, r9, r13
	sltu r9, r0, r9
	add r9, r8, r9
	sub r9, r13, r9
	psel r7, r9, r8, p2 | 	lui r8, 524288 | 	lw r9, -1228(r30)
	addi r8, r8, 0 | 	pcmp.i p3, r9, 0, lt
	xor r8, r9, r8
	psel r6, r8, r9, p3 | 	lui r8, 261888
	addi r16, r8, 0
.LBB22_23:                              # =>This Inner Loop Header: Depth=1
	addi r5, r0, 1 | 	addi r4, r0, 0 | 	sw r3, -1244(r30) | 	lui r10, 261888
	and r8, r1, r5 | 	addi r2, r10, 0 | 	addi r10, r16, 0
	sub r9, r4, r8 | 	pcmp.i p1, r8, 0, eq | 	addi r8, r30, -1216
	psel r12, r2, r6, p1 | 	and r11, r9, r3 | 	addi r3, r0, 4
	or r9, r8, r3
	sw r9, -1232(r30) | 	addi r9, r13, 0 | 	jal r15, __muldf3
	lw r8, -1232(r30) | 	addi r9, r0, 31 | 	addi r10, r6, 0
	lw r8, 0(r8) | 	sll r9, r7, r9
	sw r8, -1240(r30) | 	lw r8, -1216(r30)
	sw r8, -1248(r30) | 	srl r8, r1, r5
	or r8, r8, r9 | 	lw r9, -1244(r30)
	sw r8, -1232(r30) | 	srl r8, r7, r5
	sw r8, -1236(r30) | 	xor r8, r1, r5
	or r8, r8, r7
	pcmp.i p2, r8, 0, eq | 	pcmp.i p3, r8, 0, eq | 	addi r8, r30, -1208
	psel r11, r4, r9, p2 | 	psel r12, r2, r6, p3 | 	or r2, r8, r3 | 	jal r15, __muldf3
	sub r9, r7, r4 | 	sltu r8, r5, r1 | 	pcmp.i p4, r7, 0, eq | 	lw r16, -1240(r30) | 	lw r13, -1248(r30)
	sltu r9, r0, r9 | 	lw r6, 0(r2) | 	lw r3, -1208(r30)
	psel r8, r8, r9, p4 | 	lw r1, -1232(r30) | 	lw r7, -1236(r30)
	and r8, r8, r5
	bne r8, r4, .LBB22_23
.LBB22_24:
	addi r3, r16, 0 | 	addi r2, r13, 0 | 	addi r12, r16, 0 | 	addi r11, r13, 0
	addi r8, r30, -1224 | 	addi r9, r0, 4
	or r1, r8, r9 | 	lui r9, 261888
	addi r10, r9, 0 | 	addi r9, r0, 0 | 	jal r15, __divdf3
	lw r4, -1256(r30) | 	lw r10, -1260(r30)
	pcmp.i p2, r10, 0, lt | 	pcmp.i p1, r10, 0, lt | 	lw r10, -1252(r30) | 	lw r9, -1224(r30)
	pcmp.i p3, r10, 0, ne | 	lw r10, -1228(r30) | 	psel r6, r9, r2, p1 | 	lui r9, 524288 | 	lw r8, 0(r1)
	pcmp.i p4, r10, 0, lt | 	addi r9, r9, 0 | 	psel r8, r8, r3, p2
	andp p5, p4, p3 | 	xor r9, r8, r9
	psel r7, r9, r8, p5 | 	jal r0, .LBB22_81
.LBB22_20:
	lw r2, -1236(r30) | 	lw r5, -1252(r30)
	lw r12, -1232(r30) | 	jal r0, .LBB22_16
.LBB22_15:
	addi r12, r5, 0 | 	addi r5, r7, 0
.LBB22_16:
	lui r8, 524288 | 	addi r1, r0, 0
	addi r8, r8, -1 | 	addi r10, r1, 0
	and r9, r2, r8 | 	lui r8, 524032
	addi r11, r8, 0 | 	addi r8, r12, 0 | 	jal r15, __nedf2
	bne r8, r1, .LBB22_25
# %bb.17:
	lw r5, -1228(r30) | 	addi r1, r3, 0 | 	addi r6, r0, 0
	addi r9, r5, 0 | 	addi r8, r1, 0 | 	addi r10, r6, 0 | 	addi r11, r6, 0
	jal r15, __ltdf2
	lui r9, 524288 | 	pcmp.i p1, r8, 0, lt | 	lui r8, 261888 | 	addi r10, r6, 0
	addi r9, r9, 0 | 	addi r7, r8, 0 | 	addi r8, r1, 0
	xor r9, r5, r9 | 	addi r11, r7, 0
	psel r5, r9, r5, p1
	addi r9, r5, 0 | 	jal r15, __eqdf2
	lw r1, -1232(r30) | 	beq r8, r6, .LBB22_81
# %bb.18:
	lui r8, 261888 | 	addi r9, r5, 0 | 	addi r6, r0, 0
	addi r11, r8, 0 | 	addi r8, r3, 0 | 	addi r10, r6, 0 | 	jal r15, __gtdf2
	addi r9, r2, 0 | 	addi r3, r8, 0 | 	addi r8, r1, 0 | 	addi r10, r6, 0
	addi r11, r6, 0 | 	jal r15, __gtdf2
	addi r9, r0, 1 | 	pcmp.r p2, r6, r3, lt
	pcmp.r p1, r8, r9, lt | 	addi r8, r0, 1 | 	lui r9, 524032
	xorp p3, p1, p2 | 	addi r9, r9, 0
	psel r8, r8, r0, p3
	pcmp.i p4, r8, 0, ne
	psel r7, r9, r6, p4 | 	jal r0, .LBB22_81
.LBB22_25:
	lui r8, 524288 | 	addi r6, r3, 0 | 	addi r1, r0, 0 | 	sw r5, -1252(r30)
	addi r8, r8, -1 | 	lw r5, -1228(r30) | 	addi r10, r1, 0
	and r9, r5, r8 | 	lui r8, 524032
	addi r11, r8, 0 | 	addi r8, r6, 0 | 	jal r15, __nedf2
	bne r8, r1, .LBB22_31
# %bb.26:
	addi r8, r6, 0 | 	addi r1, r0, 0 | 	addi r9, r5, 0
	addi r10, r1, 0 | 	addi r11, r1, 0 | 	jal r15, __ltdf2
	pcmp.r p1, r8, r1, lt | 	lw r8, -1252(r30) | 	addi r9, r0, 1
	pcmp.r p2, r8, r1, ne | 	addi r8, r0, 1
	andp p3, p1, p2
	psel r8, r8, r0, p3
	and r8, r7, r8
	bne r8, r9, .LBB22_29
# %bb.27:
	lui r8, 1048320 | 	addi r6, r0, 0 | 	addi r9, r2, 0
	addi r7, r8, 0 | 	lw r8, -1232(r30) | 	addi r10, r6, 0 | 	addi r11, r6, 0
	jal r15, __gtdf2
	blt r6, r8, .LBB22_81
# %bb.28:
	lui r8, 524288 | 	addi r6, r0, 0
	addi r7, r8, 0 | 	jal r0, .LBB22_81
.LBB22_31:
	addi r9, r5, 0 | 	addi r10, r0, 0 | 	addi r8, r6, 0
	addi r11, r10, 0 | 	jal r15, __ltdf2
	addi r9, r0, -1
	blt r9, r8, .LBB22_57
# %bb.32:
	addi r8, r0, 0
	bne r7, r8, .LBB22_34
	jal r0, .LBB22_33
.LBB22_34:
	lui r8, 524288 | 	addi r9, r0, 2047
	addi r8, r8, 0
	xor r10, r5, r8 | 	addi r8, r0, 20
	srl r8, r5, r8
	and r6, r8, r9
	bne r6, r9, .LBB22_39
# %bb.35:
	lw r8, -1252(r30) | 	addi r9, r0, 0
	lui r8, 256
	addi r8, r8, -1
	and r8, r10, r8
	or r8, r3, r8
	beq r8, r9, .LBB22_37
# %bb.36:
	addi r9, r0, 4 | 	addi r8, r30, -912 | 	addi r11, r3, 0 | 	addi r12, r5, 0
	or r1, r8, r9 | 	addi r9, r3, 0 | 	jal r15, __subdf3
	lw r10, 0(r1) | 	lw r3, -912(r30)
	lw r11, -1232(r30) | 	jal r0, .LBB22_45
.LBB22_29:
	lui r8, 524032 | 	addi r6, r0, 0 | 	addi r9, r2, 0
	addi r7, r8, 0 | 	lw r8, -1232(r30) | 	addi r10, r6, 0 | 	addi r11, r6, 0
	jal r15, __gtdf2
	blt r6, r8, .LBB22_81
.LBB22_30:
	addi r6, r0, 0
	addi r7, r6, 0 | 	jal r0, .LBB22_81
.LBB22_57:
	addi r1, r0, 0 | 	addi r8, r6, 0 | 	addi r9, r5, 0
	addi r10, r1, 0 | 	addi r11, r1, 0 | 	jal r15, __nedf2
	bne r8, r1, .LBB22_61
# %bb.58:
	addi r9, r2, 0 | 	addi r10, r0, 0 | 	lw r8, -1232(r30)
	addi r11, r10, 0 | 	jal r15, __ltdf2
	addi r9, r0, -1
	blt r9, r8, .LBB22_60
# %bb.59:
	auipc_hi r8, errno | 	lw r10, -1252(r30) | 	addi r9, r0, 34 | 	addi r6, r0, 0
	addi_lo r8, r8, errno | 	pcmp.i p1, r10, 0, ne | 	lw r10, -1228(r30)
	pcmp.i p2, r10, 0, lt | 	sw r9, 0(r8) | 	lui r8, 524032 | 	lui r9, 1048320
	addi r8, r8, 0 | 	addi r9, r9, 0 | 	andp p3, p2, p1
	psel r7, r9, r8, p3 | 	jal r0, .LBB22_81
.LBB22_33:
	auipc_hi r8, errno | 	addi r9, r0, 33 | 	addi r6, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524160
	addi r7, r8, 0 | 	jal r0, .LBB22_81
.LBB22_12:
	add r8, r12, r11 | 	add r9, r9, r10
	sltu r11, r8, r12
	add r9, r9, r11 | 	jal r0, .LBB22_14
.LBB22_61:
	addi r8, r0, 20 | 	addi r9, r0, 2047 | 	addi r10, r5, 0
	srl r8, r5, r8
	and r6, r8, r9
	bne r6, r9, .LBB22_66
# %bb.62:
	lui r8, 256 | 	addi r9, r0, 0 | 	lw r5, -1232(r30)
	addi r8, r8, -1
	and r8, r10, r8
	or r8, r3, r8
	beq r8, r9, .LBB22_64
# %bb.63:
	addi r9, r0, 4 | 	addi r8, r30, -336 | 	addi r11, r3, 0 | 	addi r12, r10, 0
	or r1, r8, r9 | 	addi r9, r3, 0 | 	jal r15, __adddf3
	lw r10, 0(r1) | 	lw r3, -336(r30) | 	jal r0, .LBB22_70
.LBB22_60:
	addi r6, r0, 0 | 	lw r8, -1252(r30) | 	addi r9, r0, 31
	sub r8, r8, r6
	sltu r8, r0, r8
	sll r8, r8, r9 | 	lw r9, -1228(r30)
	and r7, r9, r8 | 	jal r0, .LBB22_81
.LBB22_39:
	addi r8, r0, -1
	blt r8, r10, .LBB22_41
	jal r0, .LBB22_40
.LBB22_41:
	lw r8, -1252(r30) | 	addi r9, r0, 0
	or r8, r3, r10
	bne r8, r9, .LBB22_44
	jal r0, .LBB22_42
.LBB22_44:
	addi r9, r0, 4 | 	addi r8, r30, -632 | 	addi r11, r5, 0 | 	addi r5, r0, 0
	sw r9, -1248(r30) | 	sw r2, -1236(r30) | 	or r1, r8, r9 | 	lui r9, 800000
	addi r2, r10, 0 | 	addi r10, r11, 0 | 	addi r11, r5, 0 | 	addi r12, r9, 0
	addi r9, r3, 0 | 	jal r15, __muldf3
	lw r9, -632(r30) | 	pcmp.i p1, r6, 0, eq | 	lw r8, 0(r1) | 	pcmp.i p2, r6, 0, eq | 	addi r11, r0, 2047 | 	addi r10, r0, 20
	psel r9, r9, r3, p1 | 	psel r8, r8, r2, p2 | 	addi r2, r5, 0 | 	sw r4, -1256(r30)
	srl r10, r8, r10
	and r10, r10, r11 | 	sub r11, r9, r5
	sltu r11, r0, r11 | 	sw r10, -1244(r30) | 	lui r10, 256
	addi r10, r10, -1
	and r8, r8, r10
	add r8, r8, r11 | 	addi r11, r0, -1
	add r9, r9, r11 | 	addi r11, r0, 1
	add r1, r9, r11
	sub r9, r1, r5
	sltiu r9, r9, 1
	add r8, r8, r9 | 	lui r9, 261632
	add r8, r8, r10 | 	addi r4, r9, 0
	add r5, r8, r4 | 	lui r8, 419828
	addi r9, r5, 0 | 	addi r10, r8, -1075 | 	lui r8, 261994
	addi r11, r8, 158 | 	addi r8, r1, 0 | 	jal r15, __gtdf2
	addi r7, r8, 0 | 	addi r11, r2, 0 | 	lw r3, -1248(r30) | 	addi r9, r1, 0
	slt r8, r11, r7 | 	sw r11, -1240(r30) | 	addi r12, r4, 0 | 	addi r10, r5, 0
	sw r8, -1228(r30) | 	addi r8, r30, -640
	or r2, r8, r3 | 	jal r15, __muldf3
	lw r8, 0(r2) | 	addi r11, r0, -1077 | 	pcmp.i p5, r6, 0, eq | 	lw r9, -640(r30) | 	pcmp.i p4, r7, 1, lt
	psel r9, r9, r1, !p4 | 	pcmp.i p3, r7, 1, lt
	psel r10, r8, r5, !p3 | 	addi r8, r0, -1023 | 	lw r5, -1240(r30)
	psel r8, r11, r8, p5 | 	lw r11, -1244(r30)
	add r8, r8, r11 | 	lui r11, 786176
	sw r8, -1244(r30) | 	addi r8, r30, -648 | 	addi r12, r11, 0 | 	addi r11, r5, 0
	or r1, r8, r3 | 	jal r15, __adddf3
	lw r4, -648(r30) | 	lui r9, 262144 | 	addi r8, r30, -656 | 	addi r11, r5, 0
	or r2, r8, r3 | 	addi r12, r9, 0 | 	addi r9, r4, 0 | 	lw r1, 0(r1)
	addi r10, r1, 0 | 	jal r15, __adddf3
	addi r9, r4, 0 | 	lw r11, -656(r30) | 	addi r8, r30, -664 | 	lw r12, 0(r2)
	or r2, r8, r3 | 	addi r10, r1, 0 | 	jal r15, __divdf3
	lw r5, -664(r30) | 	lw r6, 0(r2) | 	addi r8, r30, -672
	addi r9, r5, 0 | 	addi r11, r5, 0 | 	addi r12, r6, 0 | 	or r1, r8, r3
	addi r10, r6, 0 | 	jal r15, __muldf3
	lui r9, 364722 | 	lw r4, -672(r30) | 	lw r7, 0(r1) | 	addi r8, r30, -680
	addi r11, r9, 356 | 	lui r9, 260708 | 	or r1, r8, r3 | 	addi r10, r7, 0
	addi r12, r9, 712 | 	addi r9, r4, 0 | 	jal r15, __muldf3
	lui r11, 99864 | 	lui r12, 260742 | 	lw r9, -680(r30) | 	addi r8, r30, -688
	addi r11, r11, 1560 | 	addi r12, r12, 390 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	addi r11, r4, 0 | 	addi r12, r7, 0 | 	lw r9, -688(r30) | 	addi r8, r30, -696
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lui r11, 772635 | 	lui r12, 260783 | 	lw r9, -696(r30) | 	addi r8, r30, -704
	addi r11, r11, -216 | 	addi r12, r12, 646 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	addi r11, r4, 0 | 	addi r12, r7, 0 | 	lw r9, -704(r30) | 	addi r8, r30, -712
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lui r11, 123362 | 	lui r12, 260834 | 	lw r9, -712(r30) | 	addi r8, r30, -720
	addi r11, r11, -482 | 	addi r12, r12, -482 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	addi r11, r4, 0 | 	addi r12, r7, 0 | 	lw r9, -720(r30) | 	addi r8, r30, -728
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lui r11, 69905 | 	lui r12, 260881 | 	lw r9, -728(r30) | 	addi r8, r30, -736
	addi r11, r11, 273 | 	addi r12, r12, 273 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	addi r11, r4, 0 | 	lw r9, -736(r30) | 	addi r12, r7, 0 | 	addi r8, r30, -744
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lui r11, 80660 | 	lw r9, -744(r30) | 	lui r12, 260923 | 	addi r8, r30, -752
	addi r11, r11, -1260 | 	addi r12, r12, 315 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	addi r11, r4, 0 | 	lw r9, -752(r30) | 	addi r8, r30, -760 | 	addi r12, r7, 0
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lui r11, 476625 | 	lw r9, -760(r30) | 	addi r8, r30, -768 | 	lui r12, 260980
	addi r11, r11, 1862 | 	addi r12, r12, 1489 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	lw r9, -768(r30) | 	addi r11, r4, 0 | 	addi r8, r30, -776 | 	addi r12, r7, 0
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lw r9, -776(r30) | 	lui r11, 116508 | 	addi r8, r30, -784 | 	lui r12, 261063
	addi r11, r11, 1820 | 	addi r12, r12, 455 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	lw r9, -784(r30) | 	addi r8, r30, -792 | 	addi r11, r4, 0 | 	addi r12, r7, 0
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lw r9, -792(r30) | 	addi r8, r30, -800 | 	lui r11, 599186 | 	lui r12, 261157
	addi r11, r11, 1170 | 	addi r12, r12, -1756 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	lw r9, -800(r30) | 	addi r8, r30, -808 | 	addi r11, r4, 0 | 	addi r12, r7, 0
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lw r9, -808(r30) | 	addi r8, r30, -816 | 	lui r11, 629146 | 	lui r12, 261274
	addi r11, r11, -1638 | 	lw r10, 0(r1) | 	or r1, r8, r3 | 	addi r12, r12, -1639
	jal r15, __adddf3
	lw r9, -816(r30) | 	addi r8, r30, -824 | 	addi r11, r4, 0 | 	lw r10, 0(r1)
	or r1, r8, r3 | 	addi r12, r7, 0 | 	jal r15, __muldf3
	lw r9, -824(r30) | 	addi r8, r30, -832 | 	lui r11, 349525 | 	lw r10, 0(r1)
	addi r11, r11, 1365 | 	or r1, r8, r3 | 	lui r12, 261461
	addi r12, r12, 1365 | 	jal r15, __adddf3
	lw r9, -832(r30) | 	addi r8, r30, -840 | 	addi r11, r4, 0 | 	lw r10, 0(r1)
	or r1, r8, r3 | 	addi r12, r7, 0 | 	jal r15, __muldf3
	lw r9, -840(r30) | 	addi r8, r30, -848 | 	lui r11, 261888 | 	lw r10, 0(r1)
	or r1, r8, r3 | 	addi r12, r11, 0 | 	lw r11, -1240(r30) | 	jal r15, __adddf3
	lw r9, -1244(r30) | 	lw r8, -1228(r30) | 	addi r10, r6, 0 | 	addi r11, r5, 0
	add r7, r9, r8 | 	addi r9, r5, 0 | 	addi r8, r30, -856 | 	lw r4, -848(r30)
	or r2, r8, r3 | 	lw r1, 0(r1) | 	addi r12, r6, 0 | 	jal r15, __adddf3
	lw r9, -856(r30) | 	addi r8, r30, -864 | 	lw r10, 0(r2) | 	addi r11, r4, 0
	or r2, r8, r3 | 	addi r12, r1, 0 | 	jal r15, __muldf3
	addi r9, r7, 0 | 	addi r8, r30, -872 | 	lw r4, -864(r30) | 	lw r1, 0(r2)
	or r2, r8, r3 | 	jal r15, __floatsidf
	lui r9, 1043968 | 	lw r7, -872(r30) | 	lw r5, 0(r2) | 	addi r8, r30, -880
	or r2, r8, r3 | 	addi r11, r9, 0 | 	lui r9, 261731 | 	addi r10, r5, 0
	addi r12, r9, -446 | 	addi r9, r7, 0 | 	jal r15, __muldf3
	addi r8, r30, -888 | 	lw r9, -880(r30) | 	lw r10, 0(r2) | 	addi r11, r4, 0
	or r2, r8, r3 | 	addi r12, r1, 0 | 	jal r15, __adddf3
	addi r8, r30, -896 | 	lui r9, 219028 | 	lw r4, -888(r30) | 	addi r10, r5, 0
	addi r11, r9, -906 | 	lui r9, 253604 | 	lw r1, 0(r2) | 	or r2, r8, r3
	addi r12, r9, -1553 | 	addi r9, r7, 0 | 	jal r15, __muldf3
	addi r8, r30, -904 | 	lw r10, 0(r2) | 	addi r11, r4, 0 | 	lw r9, -896(r30)
	or r2, r8, r3 | 	lw r4, -1256(r30) | 	addi r12, r1, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r2, -1236(r30)
	lw r3, -904(r30) | 	lw r11, -1232(r30)
.LBB22_45:
	addi r9, r0, 4 | 	addi r8, r30, -920 | 	addi r12, r2, 0
	or r1, r8, r9 | 	addi r9, r3, 0 | 	jal r15, __muldf3
	lw r5, 0(r1) | 	lw r6, -920(r30)
	addi r9, r5, 0 | 	addi r8, r6, 0 | 	addi r10, r6, 0 | 	addi r11, r5, 0
	jal r15, __unorddf2
	addi r9, r0, 0
	bne r8, r9, .LBB22_56
# %bb.46:
	lui r8, 1044388 | 	addi r9, r5, 0
	addi r10, r8, -1553 | 	lui r8, 264291
	addi r11, r8, -446 | 	addi r8, r6, 0 | 	jal r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB22_48
# %bb.47:
	auipc_hi r8, errno | 	addi r9, r0, 34 | 	addi r6, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524032
	addi r5, r8, 0 | 	jal r0, .LBB22_56
.LBB22_48:
	lui r8, 873171 | 	addi r9, r5, 0
	addi r10, r8, 81 | 	lui r8, 788597
	addi r11, r8, -1776 | 	addi r8, r6, 0 | 	jal r15, __ltdf2
	addi r9, r0, -1
	blt r9, r8, .LBB22_50
# %bb.49:
	auipc_hi r8, errno | 	addi r9, r0, 34 | 	addi r6, r0, 0
	addi_lo r8, r8, errno | 	addi r5, r6, 0
	sw r9, 0(r8) | 	jal r0, .LBB22_56
.LBB22_66:
	addi r8, r0, -1 | 	lw r5, -1232(r30)
	blt r8, r10, .LBB22_67
	jal r0, .LBB22_65
.LBB22_67:
	or r8, r3, r10 | 	addi r9, r0, 0
	bne r8, r9, .LBB22_69
	jal r0, .LBB22_68
.LBB22_69:
	addi r9, r0, 4 | 	addi r8, r30, -56 | 	addi r7, r0, 0 | 	addi r5, r10, 0
	sw r9, -1248(r30) | 	or r1, r8, r9 | 	lui r9, 275712 | 	addi r11, r7, 0
	addi r12, r9, 0 | 	addi r9, r3, 0 | 	jal r15, __muldf3
	lw r9, -56(r30) | 	pcmp.i p1, r6, 0, eq | 	lw r8, 0(r1) | 	pcmp.i p2, r6, 0, eq | 	addi r11, r0, 2047 | 	addi r10, r0, 20
	psel r9, r9, r3, p1 | 	psel r8, r8, r5, p2 | 	addi r3, r7, 0 | 	sw r4, -1256(r30)
	srl r10, r8, r10
	and r10, r10, r11 | 	sub r11, r9, r7
	sltu r11, r0, r11 | 	sw r10, -1244(r30) | 	lui r10, 256
	addi r10, r10, -1
	and r8, r8, r10
	add r8, r8, r11 | 	addi r11, r0, -1
	add r9, r9, r11 | 	addi r11, r0, 1
	add r1, r9, r11
	sub r9, r1, r7
	sltiu r9, r9, 1
	add r8, r8, r9 | 	lui r9, 261632
	add r8, r8, r10 | 	addi r4, r9, 0
	add r5, r8, r4 | 	lui r8, 419828
	addi r9, r5, 0 | 	addi r10, r8, -1075 | 	lui r8, 261994
	addi r11, r8, 158 | 	addi r8, r1, 0 | 	jal r15, __gtdf2
	addi r7, r8, 0 | 	addi r11, r3, 0 | 	lw r3, -1248(r30) | 	sw r2, -1236(r30)
	slt r8, r11, r7 | 	sw r11, -1240(r30) | 	addi r9, r1, 0 | 	addi r12, r4, 0
	sw r8, -1228(r30) | 	addi r8, r30, -64 | 	addi r10, r5, 0
	or r2, r8, r3 | 	jal r15, __muldf3
	lw r8, 0(r2) | 	addi r11, r0, -1077 | 	pcmp.i p5, r6, 0, eq | 	lw r9, -64(r30) | 	pcmp.i p4, r7, 1, lt
	psel r9, r9, r1, !p4 | 	pcmp.i p3, r7, 1, lt
	psel r10, r8, r5, !p3 | 	addi r8, r0, -1023 | 	lw r5, -1240(r30)
	psel r8, r11, r8, p5 | 	lw r11, -1244(r30)
	add r8, r8, r11 | 	lui r11, 786176
	sw r8, -1244(r30) | 	addi r8, r30, -72 | 	addi r12, r11, 0 | 	addi r11, r5, 0
	or r1, r8, r3 | 	jal r15, __adddf3
	lw r4, -72(r30) | 	lui r9, 262144 | 	addi r8, r30, -80 | 	addi r11, r5, 0
	or r2, r8, r3 | 	addi r12, r9, 0 | 	addi r9, r4, 0 | 	lw r1, 0(r1)
	addi r10, r1, 0 | 	jal r15, __adddf3
	addi r8, r30, -88 | 	addi r9, r4, 0 | 	lw r11, -80(r30) | 	lw r12, 0(r2)
	or r2, r8, r3 | 	addi r10, r1, 0 | 	jal r15, __divdf3
	lw r5, -88(r30) | 	lw r6, 0(r2) | 	addi r8, r30, -96
	addi r9, r5, 0 | 	addi r11, r5, 0 | 	addi r12, r6, 0 | 	or r1, r8, r3
	addi r10, r6, 0 | 	jal r15, __muldf3
	lui r9, 364722 | 	lw r4, -96(r30) | 	lw r7, 0(r1) | 	addi r8, r30, -104
	addi r11, r9, 356 | 	lui r9, 260708 | 	or r1, r8, r3 | 	addi r10, r7, 0
	addi r12, r9, 712 | 	addi r9, r4, 0 | 	jal r15, __muldf3
	lui r11, 99864 | 	lui r12, 260742 | 	lw r9, -104(r30) | 	addi r8, r30, -112
	addi r11, r11, 1560 | 	addi r12, r12, 390 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	addi r11, r4, 0 | 	addi r12, r7, 0 | 	lw r9, -112(r30) | 	addi r8, r30, -120
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lui r11, 772635 | 	lui r12, 260783 | 	lw r9, -120(r30) | 	addi r8, r30, -128
	addi r11, r11, -216 | 	addi r12, r12, 646 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	addi r11, r4, 0 | 	addi r12, r7, 0 | 	lw r9, -128(r30) | 	addi r8, r30, -136
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lui r11, 123362 | 	lui r12, 260834 | 	lw r9, -136(r30) | 	addi r8, r30, -144
	addi r11, r11, -482 | 	addi r12, r12, -482 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	addi r11, r4, 0 | 	addi r12, r7, 0 | 	lw r9, -144(r30) | 	addi r8, r30, -152
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lui r11, 69905 | 	lui r12, 260881 | 	lw r9, -152(r30) | 	addi r8, r30, -160
	addi r11, r11, 273 | 	addi r12, r12, 273 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	addi r11, r4, 0 | 	lw r9, -160(r30) | 	addi r12, r7, 0 | 	addi r8, r30, -168
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lui r11, 80660 | 	lw r9, -168(r30) | 	lui r12, 260923 | 	addi r8, r30, -176
	addi r11, r11, -1260 | 	addi r12, r12, 315 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	lw r9, -176(r30) | 	addi r11, r4, 0 | 	addi r8, r30, -184 | 	addi r12, r7, 0
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lw r9, -184(r30) | 	lui r11, 476625 | 	addi r8, r30, -192 | 	lui r12, 260980
	addi r11, r11, 1862 | 	addi r12, r12, 1489 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	lw r9, -192(r30) | 	addi r8, r30, -200 | 	addi r11, r4, 0 | 	addi r12, r7, 0
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lw r9, -200(r30) | 	addi r8, r30, -208 | 	lui r11, 116508 | 	lui r12, 261063
	addi r11, r11, 1820 | 	addi r12, r12, 455 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	lw r9, -208(r30) | 	addi r8, r30, -216 | 	addi r11, r4, 0 | 	addi r12, r7, 0
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lw r9, -216(r30) | 	addi r8, r30, -224 | 	lui r11, 599186 | 	lui r12, 261157
	addi r11, r11, 1170 | 	addi r12, r12, -1756 | 	lw r10, 0(r1) | 	or r1, r8, r3
	jal r15, __adddf3
	lw r9, -224(r30) | 	addi r8, r30, -232 | 	addi r11, r4, 0 | 	addi r12, r7, 0
	lw r10, 0(r1) | 	or r1, r8, r3 | 	jal r15, __muldf3
	lw r9, -232(r30) | 	addi r8, r30, -240 | 	lui r11, 629146 | 	lui r12, 261274
	addi r11, r11, -1638 | 	lw r10, 0(r1) | 	or r1, r8, r3 | 	addi r12, r12, -1639
	jal r15, __adddf3
	lw r9, -240(r30) | 	addi r8, r30, -248 | 	addi r11, r4, 0 | 	lw r10, 0(r1)
	or r1, r8, r3 | 	addi r12, r7, 0 | 	jal r15, __muldf3
	lw r9, -248(r30) | 	addi r8, r30, -256 | 	lui r11, 349525 | 	lw r10, 0(r1)
	or r1, r8, r3 | 	addi r11, r11, 1365 | 	lui r12, 261461
	addi r12, r12, 1365 | 	jal r15, __adddf3
	lw r9, -256(r30) | 	addi r8, r30, -264 | 	lw r10, 0(r1) | 	addi r11, r4, 0
	or r1, r8, r3 | 	addi r12, r7, 0 | 	jal r15, __muldf3
	lw r9, -264(r30) | 	addi r8, r30, -272 | 	lw r10, 0(r1) | 	lui r11, 261888
	or r1, r8, r3 | 	addi r12, r11, 0 | 	lw r11, -1240(r30) | 	jal r15, __adddf3
	lw r9, -1244(r30) | 	lw r8, -1228(r30) | 	addi r10, r6, 0 | 	addi r11, r5, 0
	add r7, r9, r8 | 	addi r9, r5, 0 | 	addi r8, r30, -280 | 	lw r1, 0(r1)
	or r2, r8, r3 | 	lw r4, -272(r30) | 	addi r12, r6, 0 | 	jal r15, __adddf3
	lw r9, -280(r30) | 	addi r8, r30, -288 | 	lw r10, 0(r2) | 	addi r11, r4, 0
	or r2, r8, r3 | 	addi r12, r1, 0 | 	jal r15, __muldf3
	addi r9, r7, 0 | 	addi r8, r30, -296 | 	lw r1, 0(r2) | 	lw r4, -288(r30)
	or r2, r8, r3 | 	jal r15, __floatsidf
	lui r9, 1043968 | 	lw r7, -296(r30) | 	lw r5, 0(r2) | 	addi r8, r30, -304
	or r2, r8, r3 | 	addi r10, r5, 0 | 	addi r11, r9, 0 | 	lui r9, 261731
	addi r12, r9, -446 | 	addi r9, r7, 0 | 	jal r15, __muldf3
	addi r8, r30, -312 | 	lw r9, -304(r30) | 	lw r10, 0(r2) | 	addi r11, r4, 0
	or r2, r8, r3 | 	addi r12, r1, 0 | 	jal r15, __adddf3
	addi r8, r30, -320 | 	lui r9, 219028 | 	addi r10, r5, 0 | 	lw r1, 0(r2)
	or r2, r8, r3 | 	lw r4, -312(r30) | 	addi r11, r9, -906 | 	lui r9, 253604
	addi r12, r9, -1553 | 	addi r9, r7, 0 | 	lw r5, -1232(r30) | 	jal r15, __muldf3
	addi r8, r30, -328 | 	lw r10, 0(r2) | 	lw r9, -320(r30) | 	addi r11, r4, 0
	or r2, r8, r3 | 	lw r4, -1256(r30) | 	addi r12, r1, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r2, -1236(r30)
	lw r3, -328(r30)
.LBB22_70:
	addi r9, r0, 4 | 	addi r8, r30, -344 | 	addi r11, r5, 0 | 	addi r12, r2, 0
	or r1, r8, r9 | 	addi r9, r3, 0 | 	jal r15, __muldf3
	lw r7, 0(r1) | 	lw r6, -344(r30)
	addi r9, r7, 0 | 	addi r8, r6, 0 | 	addi r10, r6, 0 | 	addi r11, r7, 0
	jal r15, __unorddf2
	addi r9, r0, 0
	bne r8, r9, .LBB22_81
# %bb.71:
	lui r8, 1044388 | 	addi r9, r7, 0
	addi r10, r8, -1553 | 	lui r8, 264291
	addi r11, r8, -446 | 	addi r8, r6, 0 | 	jal r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB22_73
# %bb.72:
	auipc_hi r8, errno | 	addi r9, r0, 34 | 	addi r6, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524032
	addi r7, r8, 0 | 	jal r0, .LBB22_81
.LBB22_73:
	lui r8, 873171 | 	addi r9, r7, 0
	addi r10, r8, 81 | 	lui r8, 788597
	addi r11, r8, -1776 | 	addi r8, r6, 0 | 	jal r15, __ltdf2
	addi r9, r0, -1
	blt r9, r8, .LBB22_75
# %bb.74:
	auipc_hi r8, errno | 	addi r9, r0, 34
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	jal r0, .LBB22_30
.LBB22_50:
	sw r4, -1256(r30) | 	addi r4, r0, 4 | 	addi r8, r30, -928 | 	lui r9, 414392
	or r1, r8, r4 | 	addi r11, r9, 766 | 	lui r9, 262001 | 	addi r10, r5, 0
	addi r12, r9, 1351 | 	addi r9, r6, 0 | 	jal r15, __muldf3 | 	addi r3, r0, 0
	lw r1, 0(r1) | 	lw r2, -928(r30) | 	addi r10, r3, 0 | 	addi r11, r3, 0
	addi r8, r2, 0 | 	addi r9, r1, 0 | 	sw r3, -1232(r30) | 	jal r15, __gedf2
	lui r9, 261632 | 	pcmp.i p1, r8, 0, lt | 	addi r8, r30, -936 | 	addi r11, r3, 0
	addi r10, r9, 0 | 	lui r9, 785920 | 	or r7, r8, r4
	sw r10, -1228(r30) | 	addi r9, r9, 0
	psel r12, r9, r10, p1 | 	addi r9, r2, 0 | 	addi r10, r1, 0 | 	jal r15, __adddf3
	lw r9, 0(r7) | 	lw r8, -936(r30) | 	jal r15, __fixdfsi
	addi r3, r8, 0 | 	addi r8, r30, -944
	or r1, r8, r4 | 	addi r9, r3, 0 | 	jal r15, __floatsidf
	lw r1, 0(r1) | 	lw r7, -944(r30) | 	addi r8, r30, -960 | 	lui r9, 1043968
	or r2, r8, r4 | 	addi r11, r9, 0 | 	lui r9, 786019 | 	addi r10, r1, 0
	addi r12, r9, -446 | 	addi r9, r7, 0 | 	jal r15, __muldf3
	lw r12, 0(r2) | 	addi r8, r30, -968 | 	lw r11, -960(r30) | 	addi r9, r6, 0
	or r2, r8, r4 | 	addi r10, r5, 0 | 	jal r15, __adddf3
	lw r5, 0(r2) | 	lw r6, -968(r30) | 	addi r8, r30, -952 | 	lui r9, 219028
	or r2, r8, r4 | 	addi r11, r9, -906 | 	lui r9, 777892 | 	addi r10, r1, 0
	addi r12, r9, -1553 | 	addi r9, r7, 0 | 	addi r7, r3, 0 | 	jal r15, __muldf3
	lw r12, 0(r2) | 	addi r8, r30, -976 | 	lw r11, -952(r30) | 	addi r9, r6, 0
	or r1, r8, r4 | 	addi r10, r5, 0 | 	jal r15, __adddf3
	lw r5, 0(r1) | 	lw r6, -976(r30) | 	addi r8, r30, -984 | 	lui r9, 982926
	or r1, r8, r4 | 	addi r11, r9, -1896 | 	lui r9, 254495 | 	addi r10, r5, 0
	addi r12, r9, -296 | 	addi r9, r6, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -992 | 	lw r9, -984(r30) | 	lui r11, 425812
	or r1, r8, r4 | 	addi r11, r11, 1252 | 	lui r12, 255406
	addi r12, r12, 1605 | 	jal r15, __adddf3
	lw r10, 0(r1) | 	lw r9, -992(r30) | 	addi r8, r30, -1000 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -1008 | 	lw r9, -1000(r30) | 	lui r11, 751498
	or r1, r8, r4 | 	addi r11, r11, -164 | 	lui r12, 256296
	addi r12, r12, -433 | 	jal r15, __adddf3
	lw r10, 0(r1) | 	lw r9, -1008(r30) | 	addi r8, r30, -1016 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -1024 | 	lw r9, -1016(r30) | 	lui r11, 677228
	or r1, r8, r4 | 	addi r11, r11, 1844 | 	lui r12, 257138
	addi r12, r12, -541 | 	jal r15, __adddf3
	lw r10, 0(r1) | 	lw r9, -1024(r30) | 	addi r8, r30, -1032 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -1040 | 	lw r9, -1032(r30) | 	lui r11, 106522
	or r2, r8, r4 | 	addi r1, r11, 26 | 	lui r11, 257952
	addi r12, r11, 416 | 	addi r11, r1, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -1040(r30) | 	addi r8, r30, -1048 | 	addi r11, r6, 0
	or r2, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -1056 | 	lw r9, -1048(r30) | 	lui r11, 258720
	or r2, r8, r4 | 	addi r12, r11, 416 | 	addi r11, r1, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -1056(r30) | 	addi r8, r30, -1064 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -1072 | 	lw r9, -1064(r30) | 	lui r11, 93207
	or r1, r8, r4 | 	addi r11, r11, -1001 | 	lui r12, 259436
	addi r12, r12, 364 | 	jal r15, __adddf3
	lw r10, 0(r1) | 	lw r9, -1072(r30) | 	addi r8, r30, -1080 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -1088 | 	lw r9, -1080(r30) | 	lui r11, 69905
	or r1, r8, r4 | 	addi r11, r11, 273 | 	lui r12, 260113
	addi r12, r12, 273 | 	jal r15, __adddf3
	lw r10, 0(r1) | 	lw r9, -1088(r30) | 	addi r8, r30, -1096 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -1104 | 	lw r9, -1096(r30) | 	lui r11, 349525
	or r2, r8, r4 | 	addi r1, r11, 1365 | 	lui r11, 260693
	addi r12, r11, 1365 | 	addi r11, r1, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -1104(r30) | 	addi r8, r30, -1112 | 	addi r11, r6, 0
	or r2, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -1120 | 	lw r9, -1112(r30) | 	lui r11, 261205
	or r2, r8, r4 | 	addi r12, r11, 1365 | 	addi r11, r1, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -1120(r30) | 	addi r8, r30, -1128 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -1136 | 	lw r9, -1128(r30)
	or r1, r8, r4 | 	lw r3, -1232(r30) | 	lw r12, -1228(r30)
	addi r11, r3, 0 | 	jal r15, __adddf3
	lw r10, 0(r1) | 	lw r9, -1136(r30) | 	addi r8, r30, -1144 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -1152 | 	lw r9, -1144(r30) | 	lui r11, 261888
	or r2, r8, r4 | 	addi r1, r11, 0 | 	addi r11, r3, 0
	addi r12, r1, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -1152(r30) | 	addi r8, r30, -1160 | 	addi r11, r6, 0
	or r2, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -1168 | 	lw r9, -1160(r30) | 	addi r11, r3, 0
	or r2, r8, r4 | 	addi r12, r1, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -1168(r30) | 	addi r8, r0, 1022 | 	addi r11, r0, 2045
	add r8, r7, r8
	bltu r11, r8, .LBB22_52
# %bb.51:
	addi r8, r0, 20 | 	lui r11, 261888
	sll r8, r7, r8 | 	addi r11, r11, 0
	add r12, r8, r11 | 	addi r11, r0, 4 | 	addi r8, r30, -1200
	or r1, r8, r11 | 	addi r11, r0, 0 | 	jal r15, __muldf3
	lw r5, 0(r1) | 	lw r6, -1200(r30)
	lw r4, -1256(r30) | 	jal r0, .LBB22_56
.LBB22_37:
	addi r8, r0, -1 | 	lw r11, -1232(r30)
	blt r8, r10, .LBB22_45
# %bb.38:
	auipc_hi r8, errno | 	addi r9, r0, 33 | 	addi r3, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524160
	addi r10, r8, 0 | 	jal r0, .LBB22_45
.LBB22_40:
	lw r8, -1252(r30) | 	addi r9, r0, 33 | 	addi r3, r0, 0
	auipc_hi r8, errno
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524160 | 	jal r0, .LBB22_43
.LBB22_75:
	sw r4, -1256(r30) | 	addi r4, r0, 4 | 	addi r8, r30, -352 | 	lui r9, 414392
	or r1, r8, r4 | 	addi r11, r9, 766 | 	lui r9, 262001 | 	addi r10, r7, 0
	addi r12, r9, 1351 | 	addi r9, r6, 0 | 	jal r15, __muldf3 | 	addi r3, r0, 0
	lw r1, 0(r1) | 	lw r2, -352(r30) | 	addi r10, r3, 0 | 	addi r11, r3, 0
	addi r8, r2, 0 | 	addi r9, r1, 0 | 	jal r15, __gedf2
	lui r9, 261632 | 	pcmp.i p1, r8, 0, lt | 	addi r8, r30, -360 | 	addi r11, r3, 0
	addi r10, r9, 0 | 	lui r9, 785920 | 	or r5, r8, r4
	sw r10, -1232(r30) | 	addi r9, r9, 0
	psel r12, r9, r10, p1 | 	addi r9, r2, 0 | 	addi r10, r1, 0 | 	jal r15, __adddf3
	lw r9, 0(r5) | 	lw r8, -360(r30) | 	jal r15, __fixdfsi
	addi r9, r8, 0 | 	addi r8, r30, -368
	sw r9, -1228(r30) | 	or r1, r8, r4 | 	jal r15, __floatsidf
	lw r1, 0(r1) | 	lw r5, -368(r30) | 	addi r8, r30, -384 | 	lui r9, 1043968
	or r2, r8, r4 | 	addi r11, r9, 0 | 	lui r9, 786019 | 	addi r10, r1, 0
	addi r12, r9, -446 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lw r12, 0(r2) | 	addi r8, r30, -392 | 	lw r11, -384(r30) | 	addi r9, r6, 0
	or r2, r8, r4 | 	addi r10, r7, 0 | 	jal r15, __adddf3
	lw r6, 0(r2) | 	lw r7, -392(r30) | 	addi r8, r30, -376 | 	lui r9, 219028
	or r2, r8, r4 | 	addi r11, r9, -906 | 	lui r9, 777892 | 	addi r10, r1, 0
	addi r12, r9, -1553 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lw r12, 0(r2) | 	addi r8, r30, -400 | 	lw r11, -376(r30) | 	addi r9, r7, 0
	or r1, r8, r4 | 	addi r10, r6, 0 | 	jal r15, __adddf3
	lw r5, 0(r1) | 	lw r6, -400(r30) | 	addi r8, r30, -408 | 	lui r9, 982926
	or r1, r8, r4 | 	addi r11, r9, -1896 | 	lui r9, 254495 | 	addi r10, r5, 0
	addi r12, r9, -296 | 	addi r9, r6, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -416 | 	lw r9, -408(r30) | 	lui r11, 425812
	or r1, r8, r4 | 	addi r11, r11, 1252 | 	lui r12, 255406
	addi r12, r12, 1605 | 	jal r15, __adddf3
	lw r10, 0(r1) | 	lw r9, -416(r30) | 	addi r8, r30, -424 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -432 | 	lw r9, -424(r30) | 	lui r11, 751498
	or r1, r8, r4 | 	addi r11, r11, -164 | 	lui r12, 256296
	addi r12, r12, -433 | 	jal r15, __adddf3
	lw r10, 0(r1) | 	lw r9, -432(r30) | 	addi r8, r30, -440 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -448 | 	lw r9, -440(r30) | 	lui r11, 677228
	or r1, r8, r4 | 	addi r11, r11, 1844 | 	lui r12, 257138
	addi r12, r12, -541 | 	jal r15, __adddf3
	lw r10, 0(r1) | 	lw r9, -448(r30) | 	addi r8, r30, -456 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -464 | 	lw r9, -456(r30) | 	lui r11, 106522
	or r2, r8, r4 | 	addi r1, r11, 26 | 	lui r11, 257952
	addi r12, r11, 416 | 	addi r11, r1, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -464(r30) | 	addi r8, r30, -472 | 	addi r11, r6, 0
	or r2, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -480 | 	lw r9, -472(r30) | 	lui r11, 258720
	or r2, r8, r4 | 	addi r12, r11, 416 | 	addi r11, r1, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -480(r30) | 	addi r8, r30, -488 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -496 | 	lw r9, -488(r30) | 	lui r11, 93207
	or r1, r8, r4 | 	addi r11, r11, -1001 | 	lui r12, 259436
	addi r12, r12, 364 | 	jal r15, __adddf3
	lw r10, 0(r1) | 	lw r9, -496(r30) | 	addi r8, r30, -504 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -512 | 	lw r9, -504(r30) | 	lui r11, 69905
	or r1, r8, r4 | 	addi r11, r11, 273 | 	lui r12, 260113
	addi r12, r12, 273 | 	jal r15, __adddf3
	lw r10, 0(r1) | 	lw r9, -512(r30) | 	addi r8, r30, -520 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -528 | 	lw r9, -520(r30) | 	lui r11, 349525
	or r2, r8, r4 | 	addi r1, r11, 1365 | 	lui r11, 260693
	addi r12, r11, 1365 | 	addi r11, r1, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -528(r30) | 	addi r8, r30, -536 | 	addi r11, r6, 0
	or r2, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -544 | 	lw r9, -536(r30) | 	lui r11, 261205
	or r2, r8, r4 | 	addi r12, r11, 1365 | 	addi r11, r1, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -544(r30) | 	addi r8, r30, -552 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -560 | 	lw r9, -552(r30) | 	addi r11, r3, 0
	or r1, r8, r4 | 	lw r12, -1232(r30) | 	jal r15, __adddf3
	lw r10, 0(r1) | 	lw r9, -560(r30) | 	addi r8, r30, -568 | 	addi r11, r6, 0
	or r1, r8, r4 | 	addi r12, r5, 0 | 	jal r15, __muldf3
	lw r10, 0(r1) | 	addi r8, r30, -576 | 	lw r9, -568(r30) | 	lui r11, 261888
	or r2, r8, r4 | 	addi r1, r11, 0 | 	addi r11, r3, 0
	addi r12, r1, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -576(r30) | 	addi r8, r30, -584 | 	addi r11, r6, 0
	or r2, r8, r4 | 	addi r12, r5, 0 | 	lw r5, -1228(r30) | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -592 | 	lw r9, -584(r30) | 	addi r11, r3, 0
	or r2, r8, r4 | 	addi r12, r1, 0 | 	jal r15, __adddf3
	lw r10, 0(r2) | 	lw r9, -592(r30) | 	addi r8, r0, 1022 | 	addi r11, r0, 2045
	add r8, r5, r8
	bltu r11, r8, .LBB22_77
# %bb.76:
	addi r8, r0, 20 | 	lui r11, 261888
	sll r8, r5, r8 | 	addi r11, r11, 0
	add r12, r8, r11 | 	addi r11, r0, 4 | 	addi r8, r30, -624
	or r1, r8, r11 | 	addi r11, r0, 0 | 	jal r15, __muldf3
	lw r7, 0(r1) | 	lw r6, -624(r30)
	lw r4, -1256(r30) | 	jal r0, .LBB22_81
.LBB22_64:
	addi r8, r0, -1
	blt r8, r10, .LBB22_70
.LBB22_65:
	auipc_hi r8, errno | 	addi r9, r0, 33 | 	addi r3, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524160
	addi r10, r8, 0 | 	jal r0, .LBB22_70
.LBB22_52:
	addi r8, r0, 1024 | 	lw r4, -1256(r30)
	blt r7, r8, .LBB22_54
# %bb.53:
	addi r11, r0, 4 | 	addi r8, r30, -1192
	or r1, r8, r11 | 	lui r11, 524032
	addi r12, r11, 0 | 	addi r11, r0, 0 | 	jal r15, __muldf3
	lw r5, 0(r1) | 	lw r6, -1192(r30) | 	jal r0, .LBB22_56
.LBB22_42:
	auipc_hi r8, errno | 	addi r9, r0, 34 | 	addi r3, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 1048320
.LBB22_43:
	addi r10, r8, 0 | 	lw r11, -1232(r30) | 	jal r0, .LBB22_45
.LBB22_77:
	addi r8, r0, 1024 | 	lw r4, -1256(r30)
	blt r5, r8, .LBB22_79
# %bb.78:
	addi r11, r0, 4 | 	addi r8, r30, -616
	or r1, r8, r11 | 	lui r11, 524032
	addi r12, r11, 0 | 	addi r11, r0, 0 | 	jal r15, __muldf3
	lw r7, 0(r1) | 	lw r6, -616(r30) | 	jal r0, .LBB22_81
.LBB22_68:
	auipc_hi r8, errno | 	addi r9, r0, 34 | 	addi r3, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 1048320
	addi r10, r8, 0 | 	jal r0, .LBB22_70
.LBB22_54:
	addi r6, r0, 0 | 	addi r8, r0, -1074
	addi r5, r6, 0 | 	bltu r7, r8, .LBB22_56
# %bb.55:
	addi r8, r30, -1176 | 	lui r11, 256 | 	addi r1, r0, 0 | 	addi r2, r0, 4
	or r3, r8, r2 | 	addi r12, r11, 0 | 	addi r11, r1, 0 | 	jal r15, __muldf3
	addi r8, r0, 20 | 	lui r11, 523520 | 	lw r10, 0(r3) | 	lw r9, -1176(r30)
	sll r8, r7, r8 | 	addi r11, r11, 0
	add r12, r8, r11 | 	addi r8, r30, -1184 | 	addi r11, r1, 0
	or r2, r8, r2 | 	jal r15, __muldf3
	lw r5, 0(r2) | 	lw r6, -1184(r30)
.LBB22_56:
	lui r8, 524288 | 	lw r9, -1252(r30)
	addi r8, r8, 0 | 	pcmp.i p1, r9, 0, eq
	xor r8, r5, r8
	psel r7, r5, r8, p1 | 	jal r0, .LBB22_81
.LBB22_79:
	addi r6, r0, 0 | 	addi r8, r0, -1074
	addi r7, r6, 0 | 	bltu r5, r8, .LBB22_81
# %bb.80:
	addi r8, r30, -600 | 	lui r11, 256 | 	addi r1, r0, 0 | 	addi r2, r0, 4
	or r3, r8, r2 | 	addi r12, r11, 0 | 	addi r11, r1, 0 | 	jal r15, __muldf3
	addi r8, r0, 20 | 	lui r11, 523520 | 	lw r10, 0(r3) | 	lw r9, -600(r30)
	sll r8, r5, r8 | 	addi r11, r11, 0
	add r12, r8, r11 | 	addi r8, r30, -608 | 	addi r11, r1, 0
	or r2, r8, r2 | 	jal r15, __muldf3
	lw r7, 0(r2) | 	lw r6, -608(r30)
.LBB22_81:
	sw r6, 0(r4) | 	sw r7, 4(r4)
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end22:
	.size	pow, .Lfunc_end22-pow
                                        # -- End function
	.globl	powf                            # -- Begin function powf
	.p2align	2
	.type	powf,@function
powf:                                   # @powf
# %bb.0:
	win 1
	addi r8, r30, -48 | 	sw r1, -4(r30) | 	sw r2, -8(r30) | 	addi r1, r25, 0
	sw r3, -12(r30) | 	sw r4, -16(r30) | 	addi r9, r24, 0 | 	addi r4, r0, 4
	sw r5, -20(r30) | 	or r2, r8, r4 | 	addi r14, r30, -48 | 	jal r15, __extendsfdf2
	addi r8, r30, -40 | 	lw r3, -48(r30) | 	addi r9, r1, 0 | 	lw r2, 0(r2)
	or r5, r8, r4 | 	jal r15, __extendsfdf2
	addi r8, r30, -32 | 	addi r9, r3, 0 | 	lw r12, 0(r5) | 	lw r11, -40(r30)
	or r1, r8, r4 | 	addi r10, r2, 0 | 	jal r15, pow
	lw r8, -32(r30) | 	lw r9, 0(r1) | 	jal r15, __truncdfsf2
	addi r24, r8, 0 | 	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end23:
	.size	powf, .Lfunc_end23-powf
                                        # -- End function
	.globl	sin                             # -- Begin function sin
	.p2align	2
	.type	sin,@function
sin:                                    # @sin
# %bb.0:
	win 1
	lui r9, 524032 | 	addi r8, r0, -1 | 	sw r7, -28(r30) | 	addi r7, r25, 0
	addi r9, r9, 0 | 	sw r6, -24(r30) | 	addi r6, r26, 0 | 	sw r5, -20(r30)
	xor r8, r6, r8 | 	sw r4, -16(r30) | 	sw r3, -12(r30) | 	addi r14, r30, -432
	and r8, r8, r9 | 	addi r9, r0, 0 | 	sw r2, -8(r30) | 	sw r1, -4(r30)
	bne r8, r9, .LBB24_2
# %bb.1:
	auipc_hi r8, errno | 	addi r9, r0, 33 | 	addi r7, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524160
	addi r6, r8, 0 | 	jal r0, .LBB24_12
.LBB24_2:
	lui r8, 524288 | 	addi r9, r0, 0
	addi r8, r8, -1
	and r8, r6, r8
	or r8, r7, r8
	beq r8, r9, .LBB24_12
# %bb.3:
	addi r9, r6, 0 | 	addi r8, r7, 0 | 	addi r1, r0, 0 | 	sw r24, -396(r30)
	addi r10, r1, 0 | 	addi r11, r1, 0 | 	jal r15, __ltdf2
	lui r9, 524288 | 	pcmp.i p1, r8, 0, lt | 	lui r8, 266984 | 	addi r10, r1, 0
	addi r9, r9, 0 | 	addi r11, r8, 1152 | 	addi r8, r7, 0
	xor r9, r6, r9
	psel r9, r9, r6, p1 | 	jal r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB24_5
# %bb.4:
	addi r9, r0, 4 | 	addi r8, r30, -40 | 	addi r10, r6, 0
	or r1, r8, r9 | 	lui r9, 345155
	addi r11, r9, -744 | 	lui r9, 262546
	addi r12, r9, 507 | 	addi r9, r7, 0 | 	jal r15, fmod
	lw r6, 0(r1) | 	lw r7, -40(r30)
.LBB24_5:
	addi r1, r0, 4 | 	addi r8, r30, -48 | 	lui r9, 449693 | 	addi r10, r6, 0
	or r2, r8, r1 | 	addi r5, r0, 0 | 	addi r11, r9, -1917 | 	lui r9, 261702
	addi r12, r9, -208 | 	addi r9, r7, 0 | 	jal r15, __muldf3
	lw r2, 0(r2) | 	addi r10, r5, 0 | 	lw r3, -48(r30) | 	addi r11, r5, 0
	addi r9, r2, 0 | 	sw r5, -408(r30) | 	addi r8, r3, 0 | 	jal r15, __gedf2
	lui r9, 261632 | 	lui r10, 785920 | 	addi r11, r5, 0 | 	pcmp.i p1, r8, 0, lt | 	addi r8, r30, -56
	addi r9, r9, 0 | 	addi r10, r10, 0 | 	or r4, r8, r1
	sw r10, -404(r30) | 	psel r12, r10, r9, p1 | 	addi r9, r3, 0 | 	addi r10, r2, 0 | 	jal r15, __adddf3
	lw r9, -56(r30) | 	addi r8, r30, -64 | 	lw r10, 0(r4)
	or r2, r8, r1 | 	jal r15, __fixdfdi
	lw r9, -64(r30) | 	addi r8, r30, -72 | 	lw r10, 0(r2)
	sw r9, -400(r30) | 	or r2, r8, r1 | 	jal r15, __floatdidf
	lui r9, 345088 | 	lw r3, -72(r30) | 	addi r8, r30, -96 | 	lw r2, 0(r2)
	addi r11, r9, 0 | 	lui r9, 786322 | 	or r4, r8, r1 | 	addi r10, r2, 0
	addi r12, r9, 507 | 	addi r9, r3, 0 | 	jal r15, __muldf3
	addi r9, r7, 0 | 	lw r11, -96(r30) | 	addi r8, r30, -104 | 	lw r12, 0(r4)
	or r4, r8, r1 | 	addi r10, r6, 0 | 	jal r15, __adddf3
	lui r9, 108070 | 	lw r5, -104(r30) | 	addi r8, r30, -88 | 	lw r4, 0(r4)
	addi r11, r9, 817 | 	lui r9, 777483 | 	or r6, r8, r1 | 	addi r10, r2, 0
	addi r12, r9, 1121 | 	addi r9, r3, 0 | 	jal r15, __muldf3
	addi r9, r5, 0 | 	lw r11, -88(r30) | 	addi r8, r30, -112 | 	lw r12, 0(r6)
	or r6, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __adddf3
	lui r9, 188471 | 	lw r5, -112(r30) | 	addi r8, r30, -80 | 	lw r4, 0(r6)
	addi r11, r9, 115 | 	lui r9, 768562 | 	or r6, r8, r1 | 	addi r10, r2, 0
	addi r12, r9, -1654 | 	addi r9, r3, 0 | 	jal r15, __muldf3
	addi r9, r5, 0 | 	lw r11, -80(r30) | 	addi r8, r30, -120 | 	lw r12, 0(r6)
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __adddf3
	lw r7, -120(r30) | 	lw r6, 0(r2) | 	addi r8, r30, -128
	addi r9, r7, 0 | 	addi r11, r7, 0 | 	addi r12, r6, 0 | 	or r2, r8, r1
	addi r10, r6, 0 | 	jal r15, __muldf3
	lui r9, 459531 | 	addi r8, r30, -136 | 	lw r5, -128(r30) | 	lw r4, 0(r2)
	addi r11, r9, -694 | 	lui r9, 249493 | 	or r2, r8, r1 | 	addi r10, r4, 0
	addi r12, r9, 711 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 947004 | 	addi r8, r30, -144 | 	lui r12, 775854 | 	lw r9, -136(r30)
	addi r11, r11, -2017 | 	addi r12, r12, 2035 | 	lw r10, 0(r2) | 	or r2, r8, r1
	sw r11, -416(r30) | 	jal r15, __adddf3
	lw r11, -144(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -152 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 80519 | 	addi r8, r30, -160 | 	lui r12, 253537 | 	lw r9, -152(r30)
	addi r11, r11, -759 | 	addi r12, r12, 582 | 	lw r10, 0(r2) | 	or r2, r8, r1
	jal r15, __adddf3
	lw r11, -160(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -168 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 425812 | 	addi r8, r30, -176 | 	lui r12, 779694 | 	lw r9, -168(r30)
	addi r11, r11, 1252 | 	addi r12, r12, 1605 | 	lw r10, 0(r2) | 	or r2, r8, r1
	jal r15, __adddf3
	lw r11, -176(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -184 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 677228 | 	addi r8, r30, -192 | 	lui r12, 257138 | 	lw r9, -184(r30)
	addi r11, r11, 1844 | 	addi r12, r12, -541 | 	lw r10, 0(r2) | 	or r2, r8, r1
	jal r15, __adddf3
	lw r11, -192(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -200 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 106522 | 	addi r8, r30, -208 | 	lui r12, 783008 | 	lw r9, -200(r30)
	addi r11, r11, 26 | 	or r3, r8, r1 | 	addi r12, r12, 416 | 	lw r10, 0(r2)
	sw r11, -420(r30) | 	jal r15, __adddf3
	lw r11, -208(r30) | 	lw r12, 0(r3) | 	addi r8, r30, -216 | 	addi r9, r5, 0
	or r3, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 69905 | 	addi r8, r30, -224 | 	lui r12, 260113 | 	lw r9, -216(r30)
	addi r11, r11, 273 | 	addi r12, r12, 273 | 	lw r10, 0(r3) | 	or r3, r8, r1
	jal r15, __adddf3
	lw r11, -224(r30) | 	lw r12, 0(r3) | 	addi r8, r30, -232 | 	addi r9, r5, 0
	or r3, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 349525 | 	addi r8, r30, -240 | 	lui r12, 785493 | 	lw r9, -232(r30)
	addi r11, r11, 1365 | 	or r2, r8, r1 | 	addi r12, r12, 1365 | 	lw r10, 0(r3)
	sw r11, -424(r30) | 	jal r15, __adddf3
	lw r11, -240(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -248 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 261888 | 	lw r3, -408(r30) | 	addi r8, r30, -256 | 	lw r9, -248(r30)
	addi r12, r11, 0 | 	addi r11, r3, 0 | 	lw r10, 0(r2) | 	or r2, r8, r1
	sw r12, -412(r30) | 	jal r15, __adddf3
	lw r11, -256(r30) | 	addi r9, r7, 0 | 	lw r12, 0(r2) | 	addi r8, r30, -264
	or r2, r8, r1 | 	addi r10, r6, 0 | 	jal r15, __muldf3
	lw r11, -416(r30) | 	lui r9, 250542 | 	addi r8, r30, -272 | 	addi r10, r4, 0
	addi r12, r9, 2035 | 	addi r9, r5, 0 | 	lw r6, 0(r2) | 	or r2, r8, r1
	lw r7, -264(r30) | 	jal r15, __muldf3
	lui r11, 691208 | 	addi r8, r30, -280 | 	lui r12, 776852 | 	lw r10, 0(r2)
	addi r11, r11, -867 | 	or r2, r8, r1 | 	addi r12, r12, -1676 | 	lw r9, -272(r30)
	jal r15, __adddf3
	lw r11, -280(r30) | 	addi r8, r30, -288 | 	lw r12, 0(r2) | 	addi r10, r4, 0
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 982926 | 	addi r8, r30, -296 | 	lw r10, 0(r2) | 	lui r12, 254495
	addi r11, r11, -1896 | 	or r2, r8, r1 | 	addi r12, r12, -296 | 	lw r9, -288(r30)
	jal r15, __adddf3
	lw r11, -296(r30) | 	addi r8, r30, -304 | 	addi r10, r4, 0 | 	lw r12, 0(r2)
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 751498 | 	addi r8, r30, -312 | 	lw r10, 0(r2) | 	lui r12, 780584
	addi r11, r11, -164 | 	or r2, r8, r1 | 	lw r9, -304(r30) | 	addi r12, r12, -433
	jal r15, __adddf3
	lw r11, -312(r30) | 	addi r8, r30, -320 | 	addi r10, r4, 0 | 	lw r12, 0(r2)
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 257952 | 	addi r8, r30, -328 | 	lw r10, 0(r2) | 	lw r9, -320(r30)
	or r2, r8, r1 | 	addi r12, r11, 416 | 	lw r11, -420(r30) | 	jal r15, __adddf3
	lw r11, -328(r30) | 	addi r8, r30, -336 | 	addi r10, r4, 0 | 	lw r12, 0(r2)
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 93207 | 	addi r8, r30, -344 | 	lw r10, 0(r2) | 	lw r9, -336(r30)
	addi r11, r11, -1001 | 	or r2, r8, r1 | 	lui r12, 783724
	addi r12, r12, 364 | 	jal r15, __adddf3
	lw r11, -344(r30) | 	addi r8, r30, -352 | 	addi r10, r4, 0 | 	addi r9, r5, 0
	lw r12, 0(r2) | 	or r2, r8, r1 | 	jal r15, __muldf3
	addi r8, r30, -360 | 	lui r11, 260693 | 	lw r10, 0(r2) | 	lw r9, -352(r30)
	or r2, r8, r1 | 	addi r12, r11, 1365 | 	lw r11, -424(r30) | 	jal r15, __adddf3
	addi r8, r30, -368 | 	lw r11, -360(r30) | 	addi r10, r4, 0 | 	addi r9, r5, 0
	lw r12, 0(r2) | 	or r2, r8, r1 | 	jal r15, __muldf3
	addi r8, r30, -376 | 	lw r10, 0(r2) | 	addi r11, r3, 0 | 	lw r9, -368(r30)
	or r2, r8, r1 | 	lw r12, -404(r30) | 	jal r15, __adddf3
	addi r8, r30, -384 | 	lw r11, -376(r30) | 	addi r10, r4, 0 | 	addi r9, r5, 0
	lw r12, 0(r2) | 	or r2, r8, r1 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r11, r3, 0 | 	addi r8, r30, -392 | 	lw r9, -384(r30)
	or r1, r8, r1 | 	lw r12, -412(r30) | 	jal r15, __adddf3
	addi r10, r0, 3 | 	lw r11, -400(r30) | 	lw r9, 0(r1)
	and r10, r11, r10 | 	lw r8, -392(r30)
	beq r10, r3, .LBB24_6
# %bb.7:
	addi r11, r0, 2 | 	lw r24, -396(r30)
	beq r10, r11, .LBB24_10
# %bb.8:
	addi r11, r0, 1
	bne r10, r11, .LBB24_11
# %bb.9:
	addi r7, r8, 0 | 	addi r6, r9, 0 | 	jal r0, .LBB24_12
.LBB24_10:
	lui r8, 524288
	addi r8, r8, 0
	xor r6, r6, r8 | 	jal r0, .LBB24_12
.LBB24_6:
	lw r24, -396(r30) | 	jal r0, .LBB24_12
.LBB24_11:
	lui r10, 524288 | 	addi r7, r8, 0
	addi r10, r10, 0
	xor r6, r9, r10
.LBB24_12:
	sw r7, 0(r24) | 	sw r6, 4(r24)
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end24:
	.size	sin, .Lfunc_end24-sin
                                        # -- End function
	.globl	cos                             # -- Begin function cos
	.p2align	2
	.type	cos,@function
cos:                                    # @cos
# %bb.0:
	win 1
	addi r8, r0, -1 | 	lui r9, 524032 | 	addi r14, r30, -432 | 	sw r1, -4(r30)
	addi r9, r9, 0 | 	sw r2, -8(r30) | 	addi r2, r26, 0 | 	sw r3, -12(r30)
	xor r8, r2, r8 | 	sw r4, -16(r30) | 	sw r5, -20(r30) | 	addi r3, r25, 0
	and r8, r8, r9 | 	addi r9, r0, 0 | 	sw r6, -24(r30) | 	sw r7, -28(r30)
	bne r8, r9, .LBB25_2
# %bb.1:
	auipc_hi r8, errno | 	addi r9, r0, 33 | 	addi r6, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524160
	addi r7, r8, 0 | 	jal r0, .LBB25_11
.LBB25_2:
	lui r8, 524288 | 	addi r6, r0, 0 | 	lui r9, 261888
	addi r8, r8, -1 | 	addi r7, r9, 0
	and r8, r2, r8
	or r8, r3, r8
	beq r8, r6, .LBB25_11
# %bb.3:
	addi r9, r2, 0 | 	addi r8, r3, 0 | 	addi r1, r0, 0 | 	sw r24, -396(r30)
	addi r10, r1, 0 | 	addi r11, r1, 0 | 	jal r15, __ltdf2
	lui r9, 524288 | 	pcmp.i p1, r8, 0, lt | 	lui r8, 266984 | 	addi r10, r1, 0
	addi r9, r9, 0 | 	addi r11, r8, 1152 | 	addi r8, r3, 0
	xor r9, r2, r9
	psel r9, r9, r2, p1 | 	jal r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB25_5
# %bb.4:
	addi r9, r0, 4 | 	addi r8, r30, -40 | 	addi r10, r2, 0
	or r1, r8, r9 | 	lui r9, 345155
	addi r11, r9, -744 | 	lui r9, 262546
	addi r12, r9, 507 | 	addi r9, r3, 0 | 	jal r15, fmod
	lw r2, 0(r1) | 	lw r3, -40(r30)
.LBB25_5:
	addi r1, r0, 4 | 	addi r8, r30, -48 | 	lui r9, 449693 | 	addi r10, r2, 0
	or r4, r8, r1 | 	addi r7, r0, 0 | 	addi r11, r9, -1917 | 	lui r9, 261702
	addi r12, r9, -208 | 	addi r9, r3, 0 | 	jal r15, __muldf3
	lw r4, 0(r4) | 	addi r10, r7, 0 | 	lw r5, -48(r30) | 	addi r11, r7, 0
	addi r9, r4, 0 | 	sw r7, -408(r30) | 	addi r8, r5, 0 | 	jal r15, __gedf2
	lui r9, 261632 | 	lui r10, 785920 | 	addi r11, r7, 0 | 	pcmp.i p1, r8, 0, lt | 	addi r8, r30, -56
	addi r9, r9, 0 | 	addi r10, r10, 0 | 	or r6, r8, r1
	sw r10, -404(r30) | 	psel r12, r10, r9, p1 | 	addi r9, r5, 0 | 	addi r10, r4, 0 | 	jal r15, __adddf3
	lw r9, -56(r30) | 	addi r8, r30, -64 | 	lw r10, 0(r6)
	or r4, r8, r1 | 	jal r15, __fixdfdi
	lw r9, -64(r30) | 	addi r8, r30, -72 | 	lw r10, 0(r4)
	sw r9, -400(r30) | 	or r4, r8, r1 | 	jal r15, __floatdidf
	lui r9, 345088 | 	lw r5, -72(r30) | 	addi r8, r30, -96 | 	lw r4, 0(r4)
	addi r11, r9, 0 | 	lui r9, 786322 | 	or r6, r8, r1 | 	addi r10, r4, 0
	addi r12, r9, 507 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	addi r9, r3, 0 | 	lw r11, -96(r30) | 	addi r8, r30, -104 | 	lw r12, 0(r6)
	or r6, r8, r1 | 	addi r10, r2, 0 | 	jal r15, __adddf3
	lui r9, 108070 | 	lw r3, -104(r30) | 	addi r8, r30, -88 | 	lw r2, 0(r6)
	addi r11, r9, 817 | 	lui r9, 777483 | 	or r6, r8, r1 | 	addi r10, r4, 0
	addi r12, r9, 1121 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	addi r9, r3, 0 | 	lw r11, -88(r30) | 	addi r8, r30, -112 | 	lw r12, 0(r6)
	or r6, r8, r1 | 	addi r10, r2, 0 | 	jal r15, __adddf3
	lui r9, 188471 | 	lw r3, -112(r30) | 	addi r8, r30, -80 | 	lw r2, 0(r6)
	addi r11, r9, 115 | 	lui r9, 768562 | 	or r6, r8, r1 | 	addi r10, r4, 0
	addi r12, r9, -1654 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	addi r9, r3, 0 | 	lw r11, -80(r30) | 	addi r8, r30, -120 | 	lw r12, 0(r6)
	or r4, r8, r1 | 	addi r10, r2, 0 | 	jal r15, __adddf3
	lw r7, -120(r30) | 	lw r6, 0(r4) | 	addi r8, r30, -128
	addi r9, r7, 0 | 	addi r11, r7, 0 | 	addi r12, r6, 0 | 	or r2, r8, r1
	addi r10, r6, 0 | 	jal r15, __muldf3
	lui r9, 459531 | 	addi r8, r30, -136 | 	lw r5, -128(r30) | 	lw r4, 0(r2)
	addi r11, r9, -694 | 	lui r9, 249493 | 	or r2, r8, r1 | 	addi r10, r4, 0
	addi r12, r9, 711 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 947004 | 	addi r8, r30, -144 | 	lui r12, 775854 | 	lw r9, -136(r30)
	addi r11, r11, -2017 | 	addi r12, r12, 2035 | 	lw r10, 0(r2) | 	or r2, r8, r1
	sw r11, -416(r30) | 	jal r15, __adddf3
	lw r11, -144(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -152 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 80519 | 	addi r8, r30, -160 | 	lui r12, 253537 | 	lw r9, -152(r30)
	addi r11, r11, -759 | 	addi r12, r12, 582 | 	lw r10, 0(r2) | 	or r2, r8, r1
	jal r15, __adddf3
	lw r11, -160(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -168 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 425812 | 	addi r8, r30, -176 | 	lui r12, 779694 | 	lw r9, -168(r30)
	addi r11, r11, 1252 | 	addi r12, r12, 1605 | 	lw r10, 0(r2) | 	or r2, r8, r1
	jal r15, __adddf3
	lw r11, -176(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -184 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 677228 | 	addi r8, r30, -192 | 	lui r12, 257138 | 	lw r9, -184(r30)
	addi r11, r11, 1844 | 	addi r12, r12, -541 | 	lw r10, 0(r2) | 	or r2, r8, r1
	jal r15, __adddf3
	lw r11, -192(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -200 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 106522 | 	addi r8, r30, -208 | 	lui r12, 783008 | 	lw r9, -200(r30)
	addi r11, r11, 26 | 	or r3, r8, r1 | 	addi r12, r12, 416 | 	lw r10, 0(r2)
	sw r11, -420(r30) | 	jal r15, __adddf3
	lw r11, -208(r30) | 	lw r12, 0(r3) | 	addi r8, r30, -216 | 	addi r9, r5, 0
	or r3, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 69905 | 	addi r8, r30, -224 | 	lui r12, 260113 | 	lw r9, -216(r30)
	addi r11, r11, 273 | 	addi r12, r12, 273 | 	lw r10, 0(r3) | 	or r3, r8, r1
	jal r15, __adddf3
	lw r11, -224(r30) | 	lw r12, 0(r3) | 	addi r8, r30, -232 | 	addi r9, r5, 0
	or r3, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 349525 | 	addi r8, r30, -240 | 	lui r12, 785493 | 	lw r9, -232(r30)
	addi r11, r11, 1365 | 	or r2, r8, r1 | 	addi r12, r12, 1365 | 	lw r10, 0(r3)
	sw r11, -424(r30) | 	jal r15, __adddf3
	lw r11, -240(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -248 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 261888 | 	lw r3, -408(r30) | 	addi r8, r30, -256 | 	lw r9, -248(r30)
	addi r12, r11, 0 | 	addi r11, r3, 0 | 	lw r10, 0(r2) | 	or r2, r8, r1
	sw r12, -412(r30) | 	jal r15, __adddf3
	lw r11, -256(r30) | 	addi r9, r7, 0 | 	lw r12, 0(r2) | 	addi r8, r30, -264
	or r2, r8, r1 | 	addi r10, r6, 0 | 	jal r15, __muldf3
	lw r11, -416(r30) | 	lui r9, 250542 | 	addi r8, r30, -272 | 	addi r10, r4, 0
	addi r12, r9, 2035 | 	addi r9, r5, 0 | 	lw r7, 0(r2) | 	or r2, r8, r1
	lw r6, -264(r30) | 	jal r15, __muldf3
	lui r11, 691208 | 	addi r8, r30, -280 | 	lui r12, 776852 | 	lw r10, 0(r2)
	addi r11, r11, -867 | 	or r2, r8, r1 | 	addi r12, r12, -1676 | 	lw r9, -272(r30)
	jal r15, __adddf3
	lw r11, -280(r30) | 	addi r8, r30, -288 | 	lw r12, 0(r2) | 	addi r10, r4, 0
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 982926 | 	addi r8, r30, -296 | 	lw r10, 0(r2) | 	lui r12, 254495
	addi r11, r11, -1896 | 	or r2, r8, r1 | 	addi r12, r12, -296 | 	lw r9, -288(r30)
	jal r15, __adddf3
	lw r11, -296(r30) | 	addi r8, r30, -304 | 	addi r10, r4, 0 | 	lw r12, 0(r2)
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 751498 | 	addi r8, r30, -312 | 	lw r10, 0(r2) | 	lui r12, 780584
	addi r11, r11, -164 | 	or r2, r8, r1 | 	lw r9, -304(r30) | 	addi r12, r12, -433
	jal r15, __adddf3
	lw r11, -312(r30) | 	addi r8, r30, -320 | 	addi r10, r4, 0 | 	lw r12, 0(r2)
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 257952 | 	addi r8, r30, -328 | 	lw r10, 0(r2) | 	lw r9, -320(r30)
	or r2, r8, r1 | 	addi r12, r11, 416 | 	lw r11, -420(r30) | 	jal r15, __adddf3
	lw r11, -328(r30) | 	addi r8, r30, -336 | 	addi r10, r4, 0 | 	lw r12, 0(r2)
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 93207 | 	addi r8, r30, -344 | 	lw r10, 0(r2) | 	lw r9, -336(r30)
	addi r11, r11, -1001 | 	or r2, r8, r1 | 	lui r12, 783724
	addi r12, r12, 364 | 	jal r15, __adddf3
	lw r11, -344(r30) | 	addi r8, r30, -352 | 	addi r10, r4, 0 | 	addi r9, r5, 0
	lw r12, 0(r2) | 	or r2, r8, r1 | 	jal r15, __muldf3
	addi r8, r30, -360 | 	lui r11, 260693 | 	lw r10, 0(r2) | 	lw r9, -352(r30)
	or r2, r8, r1 | 	addi r12, r11, 1365 | 	lw r11, -424(r30) | 	jal r15, __adddf3
	addi r8, r30, -368 | 	lw r11, -360(r30) | 	addi r10, r4, 0 | 	addi r9, r5, 0
	lw r12, 0(r2) | 	or r2, r8, r1 | 	jal r15, __muldf3
	addi r8, r30, -376 | 	lw r10, 0(r2) | 	addi r11, r3, 0 | 	lw r9, -368(r30)
	or r2, r8, r1 | 	lw r12, -404(r30) | 	jal r15, __adddf3
	addi r8, r30, -384 | 	lw r11, -376(r30) | 	addi r10, r4, 0 | 	addi r9, r5, 0
	lw r12, 0(r2) | 	or r2, r8, r1 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r11, r3, 0 | 	addi r8, r30, -392 | 	lw r9, -384(r30)
	or r1, r8, r1 | 	lw r12, -412(r30) | 	jal r15, __adddf3
	addi r10, r0, 3 | 	lw r11, -400(r30) | 	lw r9, 0(r1)
	and r10, r11, r10 | 	lw r8, -392(r30)
	beq r10, r3, .LBB25_6
# %bb.7:
	addi r11, r0, 2 | 	lw r24, -396(r30)
	beq r10, r11, .LBB25_10
# %bb.8:
	addi r8, r0, 1
	bne r10, r8, .LBB25_11
# %bb.9:
	lui r8, 524288
	addi r8, r8, 0
	xor r7, r7, r8 | 	jal r0, .LBB25_11
.LBB25_6:
	addi r6, r8, 0 | 	addi r7, r9, 0 | 	lw r24, -396(r30) | 	jal r0, .LBB25_11
.LBB25_10:
	lui r10, 524288 | 	addi r6, r8, 0
	addi r10, r10, 0
	xor r7, r9, r10
.LBB25_11:
	sw r6, 0(r24) | 	sw r7, 4(r24)
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end25:
	.size	cos, .Lfunc_end25-cos
                                        # -- End function
	.globl	tan                             # -- Begin function tan
	.p2align	2
	.type	tan,@function
tan:                                    # @tan
# %bb.0:
	win 1
	addi r14, r30, -800 | 	sw r1, -4(r30) | 	sw r2, -8(r30) | 	addi r8, r0, -1
	sw r3, -12(r30) | 	sw r4, -16(r30) | 	addi r4, r26, 0 | 	lui r9, 524032
	sw r5, -20(r30) | 	sw r6, -24(r30) | 	xor r8, r4, r8 | 	addi r9, r9, 0
	sw r7, -28(r30) | 	and r8, r8, r9 | 	addi r9, r0, 0 | 	addi r5, r25, 0
	addi r2, r24, 0 | 	beq r8, r9, .LBB26_11
	jal r0, .LBB26_1
.LBB26_11:
	auipc_hi r8, errno | 	addi r9, r0, 33
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524160 | 	addi r9, r0, 0
	addi r4, r8, 0 | 	addi r7, r9, 0
	addi r3, r4, 0 | 	jal r0, .LBB26_22
.LBB26_1:
	lui r8, 524288 | 	addi r7, r0, 0 | 	lui r9, 261888
	addi r8, r8, -1 | 	addi r3, r9, 0
	and r8, r4, r8
	or r8, r5, r8
	beq r8, r7, .LBB26_2
# %bb.3:
	addi r9, r4, 0 | 	addi r8, r5, 0 | 	addi r1, r0, 0 | 	sw r2, -772(r30)
	addi r10, r1, 0 | 	addi r11, r1, 0 | 	jal r15, __ltdf2 | 	addi r2, r5, 0
	lui r9, 524288 | 	pcmp.i p1, r8, 0, lt | 	lui r8, 266984 | 	addi r10, r1, 0 | 	addi r1, r4, 0
	addi r9, r9, 0 | 	addi r11, r8, 1152 | 	addi r8, r5, 0
	xor r9, r4, r9
	psel r9, r9, r4, p1 | 	jal r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB26_5
# %bb.4:
	addi r9, r0, 4 | 	addi r8, r30, -40 | 	addi r10, r4, 0
	or r1, r8, r9 | 	lui r9, 345155
	addi r11, r9, -744 | 	lui r9, 262546
	addi r12, r9, 507 | 	addi r9, r5, 0 | 	jal r15, fmod
	lw r1, 0(r1) | 	lw r2, -40(r30)
.LBB26_5:
	sw r4, -776(r30) | 	sw r5, -768(r30) | 	addi r6, r0, 4 | 	addi r8, r30, -48
	or r3, r8, r6 | 	lui r9, 449693 | 	addi r10, r1, 0 | 	addi r4, r0, 0
	addi r11, r9, -1917 | 	lui r9, 261702
	addi r12, r9, -208 | 	addi r9, r2, 0 | 	jal r15, __muldf3
	lw r3, 0(r3) | 	lw r7, -48(r30) | 	addi r10, r4, 0 | 	addi r11, r4, 0
	addi r8, r7, 0 | 	addi r9, r3, 0 | 	jal r15, __gedf2
	lui r9, 261632 | 	lui r10, 785920 | 	pcmp.i p1, r8, 0, lt | 	addi r8, r30, -56 | 	addi r11, r4, 0
	addi r9, r9, 0 | 	addi r10, r10, 0 | 	or r5, r8, r6
	sw r10, -780(r30) | 	psel r12, r10, r9, p1 | 	addi r9, r7, 0 | 	addi r10, r3, 0 | 	jal r15, __adddf3
	lw r10, 0(r5) | 	lw r9, -56(r30) | 	addi r8, r30, -64
	or r3, r8, r6 | 	jal r15, __fixdfdi
	lw r10, 0(r3) | 	lw r9, -64(r30) | 	addi r8, r30, -72
	sw r9, -784(r30) | 	or r3, r8, r6 | 	jal r15, __floatdidf
	lw r3, 0(r3) | 	lw r7, -72(r30) | 	addi r8, r30, -96 | 	lui r9, 345088
	or r5, r8, r6 | 	addi r11, r9, 0 | 	lui r9, 786322 | 	addi r10, r3, 0
	addi r12, r9, 507 | 	addi r9, r7, 0 | 	jal r15, __muldf3
	lw r12, 0(r5) | 	addi r8, r30, -104 | 	lw r11, -96(r30) | 	addi r9, r2, 0
	or r5, r8, r6 | 	addi r10, r1, 0 | 	jal r15, __adddf3
	lw r1, 0(r5) | 	lw r2, -104(r30) | 	addi r8, r30, -88 | 	lui r9, 108070
	or r5, r8, r6 | 	addi r11, r9, 817 | 	lui r9, 777483 | 	addi r10, r3, 0
	addi r12, r9, 1121 | 	addi r9, r7, 0 | 	jal r15, __muldf3
	lw r12, 0(r5) | 	addi r8, r30, -112 | 	lw r11, -88(r30) | 	addi r9, r2, 0
	or r5, r8, r6 | 	addi r10, r1, 0 | 	jal r15, __adddf3
	lw r1, 0(r5) | 	lw r2, -112(r30) | 	addi r8, r30, -80 | 	lui r9, 188471
	or r5, r8, r6 | 	addi r11, r9, 115 | 	lui r9, 768562 | 	addi r10, r3, 0
	addi r12, r9, -1654 | 	addi r9, r7, 0 | 	jal r15, __muldf3
	lw r12, 0(r5) | 	addi r8, r30, -120 | 	lw r11, -80(r30) | 	addi r9, r2, 0
	or r3, r8, r6 | 	addi r10, r1, 0 | 	jal r15, __adddf3
	lw r2, 0(r3) | 	lw r3, -120(r30) | 	addi r8, r30, -128
	or r1, r8, r6 | 	addi r9, r3, 0 | 	addi r10, r2, 0 | 	addi r11, r3, 0
	addi r12, r2, 0 | 	jal r15, __muldf3
	lw r7, 0(r1) | 	lw r1, -128(r30) | 	addi r8, r30, -136 | 	lui r9, 459531
	or r5, r8, r6 | 	addi r11, r9, -694 | 	lui r9, 249493 | 	addi r10, r7, 0
	addi r12, r9, 711 | 	addi r9, r1, 0 | 	jal r15, __muldf3
	lw r10, 0(r5) | 	addi r8, r30, -144 | 	lw r9, -136(r30) | 	lui r11, 947004
	or r5, r8, r6 | 	addi r11, r11, -2017 | 	lui r12, 775854
	sw r11, -792(r30) | 	addi r12, r12, 2035 | 	jal r15, __adddf3
	lw r12, 0(r5) | 	lw r11, -144(r30) | 	addi r8, r30, -152 | 	addi r9, r1, 0
	or r5, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r5) | 	addi r8, r30, -160 | 	lw r9, -152(r30) | 	lui r11, 80519
	or r5, r8, r6 | 	addi r11, r11, -759 | 	lui r12, 253537
	addi r12, r12, 582 | 	jal r15, __adddf3
	lw r12, 0(r5) | 	lw r11, -160(r30) | 	addi r8, r30, -168 | 	addi r9, r1, 0
	or r5, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r5) | 	addi r8, r30, -176 | 	lw r9, -168(r30) | 	lui r11, 425812
	or r5, r8, r6 | 	addi r11, r11, 1252 | 	lui r12, 779694
	addi r12, r12, 1605 | 	jal r15, __adddf3
	lw r12, 0(r5) | 	lw r11, -176(r30) | 	addi r8, r30, -184 | 	addi r9, r1, 0
	or r5, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r5) | 	addi r8, r30, -192 | 	lw r9, -184(r30) | 	lui r11, 677228
	or r5, r8, r6 | 	addi r11, r11, 1844 | 	lui r12, 257138
	addi r12, r12, -541 | 	jal r15, __adddf3
	lw r12, 0(r5) | 	lw r11, -192(r30) | 	addi r8, r30, -200 | 	addi r9, r1, 0
	or r5, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r5) | 	addi r8, r30, -208 | 	lw r9, -200(r30) | 	lui r11, 106522
	or r5, r8, r6 | 	addi r11, r11, 26 | 	lui r12, 783008
	sw r11, -796(r30) | 	addi r12, r12, 416 | 	jal r15, __adddf3
	lw r12, 0(r5) | 	lw r11, -208(r30) | 	addi r8, r30, -216 | 	addi r9, r1, 0
	or r5, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r5) | 	addi r8, r30, -224 | 	lw r9, -216(r30) | 	lui r11, 69905
	or r5, r8, r6 | 	addi r11, r11, 273 | 	lui r12, 260113
	addi r12, r12, 273 | 	jal r15, __adddf3
	lw r12, 0(r5) | 	lw r11, -224(r30) | 	addi r8, r30, -232 | 	addi r9, r1, 0
	or r5, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r5) | 	addi r8, r30, -240 | 	lw r9, -232(r30) | 	lui r11, 349525
	or r5, r8, r6 | 	addi r11, r11, 1365 | 	lui r12, 785493
	sw r11, -800(r30) | 	addi r12, r12, 1365 | 	jal r15, __adddf3
	lw r12, 0(r5) | 	lw r11, -240(r30) | 	addi r8, r30, -248 | 	addi r9, r1, 0
	or r5, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r5) | 	addi r8, r30, -256 | 	lw r9, -248(r30) | 	lui r11, 261888
	or r5, r8, r6 | 	addi r12, r11, 0 | 	addi r11, r4, 0
	sw r12, -788(r30) | 	jal r15, __adddf3
	lw r12, 0(r5) | 	lw r11, -256(r30) | 	addi r8, r30, -264 | 	addi r9, r3, 0
	or r5, r8, r6 | 	addi r10, r2, 0 | 	jal r15, __muldf3
	lw r5, 0(r5) | 	lw r8, -264(r30) | 	lui r9, 250542 | 	addi r10, r7, 0
	sw r8, -764(r30) | 	addi r8, r30, -272 | 	addi r12, r9, 2035 | 	addi r9, r1, 0
	or r2, r8, r6 | 	lw r11, -792(r30) | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -280 | 	lw r9, -272(r30) | 	lui r11, 691208
	or r2, r8, r6 | 	addi r11, r11, -867 | 	lui r12, 776852
	addi r12, r12, -1676 | 	jal r15, __adddf3
	lw r12, 0(r2) | 	lw r11, -280(r30) | 	addi r8, r30, -288 | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -296 | 	lw r9, -288(r30) | 	lui r11, 982926
	or r2, r8, r6 | 	addi r11, r11, -1896 | 	lui r12, 254495
	addi r12, r12, -296 | 	jal r15, __adddf3
	lw r12, 0(r2) | 	lw r11, -296(r30) | 	addi r8, r30, -304 | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -312 | 	lw r9, -304(r30) | 	lui r11, 751498
	or r2, r8, r6 | 	addi r11, r11, -164 | 	lui r12, 780584
	addi r12, r12, -433 | 	jal r15, __adddf3
	lw r12, 0(r2) | 	lw r11, -312(r30) | 	addi r8, r30, -320 | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -328 | 	lw r9, -320(r30) | 	lui r11, 257952
	or r2, r8, r6 | 	addi r12, r11, 416 | 	lw r11, -796(r30) | 	jal r15, __adddf3
	lw r12, 0(r2) | 	lw r11, -328(r30) | 	addi r8, r30, -336 | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -344 | 	lw r9, -336(r30) | 	lui r11, 93207
	or r2, r8, r6 | 	addi r11, r11, -1001 | 	lui r12, 783724
	addi r12, r12, 364 | 	jal r15, __adddf3
	lw r12, 0(r2) | 	lw r11, -344(r30) | 	addi r8, r30, -352 | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -360 | 	lw r9, -352(r30) | 	lui r11, 260693
	or r2, r8, r6 | 	addi r12, r11, 1365 | 	lw r11, -800(r30) | 	jal r15, __adddf3
	lw r12, 0(r2) | 	lw r11, -360(r30) | 	addi r8, r30, -368 | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -376 | 	lw r9, -368(r30) | 	addi r11, r4, 0
	or r3, r8, r6 | 	lw r12, -780(r30) | 	jal r15, __adddf3
	lw r12, 0(r3) | 	lw r11, -376(r30) | 	addi r8, r30, -384 | 	addi r9, r1, 0
	or r3, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r3) | 	addi r8, r30, -392 | 	lw r9, -384(r30) | 	addi r11, r4, 0
	or r1, r8, r6 | 	lw r12, -788(r30) | 	jal r15, __adddf3
	lw r9, 0(r1) | 	lw r8, -392(r30) | 	addi r10, r0, 3
	lw r11, -784(r30)
	and r10, r11, r10
	beq r10, r4, .LBB26_6
# %bb.7:
	addi r11, r0, 2 | 	lw r4, -776(r30)
	beq r10, r11, .LBB26_12
# %bb.8:
	addi r11, r0, 1
	bne r10, r11, .LBB26_10
# %bb.9:
	addi r3, r8, 0 | 	addi r5, r9, 0 | 	jal r0, .LBB26_13
.LBB26_2:
	addi r9, r5, 0 | 	jal r0, .LBB26_22
.LBB26_6:
	lw r4, -776(r30) | 	lw r3, -764(r30) | 	jal r0, .LBB26_13
.LBB26_10:
	lui r10, 524288 | 	addi r3, r8, 0
	addi r10, r10, 0
	xor r5, r9, r10 | 	jal r0, .LBB26_13
.LBB26_12:
	lui r8, 524288 | 	lw r3, -764(r30)
	addi r8, r8, 0
	xor r5, r5, r8
.LBB26_13:
	addi r9, r4, 0 | 	lw r2, -768(r30) | 	addi r1, r0, 0
	addi r8, r2, 0 | 	addi r10, r1, 0 | 	addi r11, r1, 0 | 	jal r15, __ltdf2
	lui r9, 524288 | 	pcmp.i p1, r8, 0, lt | 	lui r8, 266984 | 	addi r10, r1, 0
	addi r9, r9, 0 | 	addi r11, r8, 1152 | 	addi r8, r2, 0
	xor r9, r4, r9
	psel r9, r9, r4, p1 | 	jal r15, __gtdf2
	addi r9, r0, 1 | 	sw r3, -764(r30) | 	sw r5, -776(r30)
	blt r8, r9, .LBB26_14
# %bb.15:
	addi r9, r0, 4 | 	addi r8, r30, -400 | 	addi r10, r4, 0
	or r1, r8, r9 | 	lui r9, 345155
	addi r11, r9, -744 | 	lui r9, 262546
	addi r12, r9, 507 | 	addi r9, r2, 0 | 	jal r15, fmod
	lw r4, 0(r1) | 	lw r5, -400(r30)
.LBB26_16:
	addi r6, r0, 4 | 	addi r8, r30, -408 | 	lui r9, 449693 | 	addi r10, r4, 0
	or r1, r8, r6 | 	addi r7, r0, 0 | 	addi r11, r9, -1917 | 	lui r9, 261702
	addi r12, r9, -208 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lw r1, 0(r1) | 	addi r10, r7, 0 | 	lw r2, -408(r30) | 	addi r11, r7, 0
	addi r9, r1, 0 | 	sw r7, -768(r30) | 	addi r8, r2, 0 | 	jal r15, __gedf2
	lui r9, 261632 | 	lui r10, 785920 | 	addi r11, r7, 0 | 	pcmp.i p1, r8, 0, lt | 	addi r8, r30, -416
	addi r9, r9, 0 | 	addi r10, r10, 0 | 	or r3, r8, r6
	sw r10, -784(r30) | 	psel r12, r10, r9, p1 | 	addi r9, r2, 0 | 	addi r10, r1, 0 | 	jal r15, __adddf3
	lw r9, -416(r30) | 	addi r8, r30, -424 | 	lw r10, 0(r3)
	or r1, r8, r6 | 	jal r15, __fixdfdi
	lw r9, -424(r30) | 	addi r8, r30, -432 | 	lw r10, 0(r1)
	sw r9, -780(r30) | 	or r1, r8, r6 | 	jal r15, __floatdidf
	lui r9, 345088 | 	lw r2, -432(r30) | 	addi r8, r30, -456 | 	lw r1, 0(r1)
	addi r11, r9, 0 | 	lui r9, 786322 | 	or r3, r8, r6 | 	addi r10, r1, 0
	addi r12, r9, 507 | 	addi r9, r2, 0 | 	jal r15, __muldf3
	addi r9, r5, 0 | 	addi r8, r30, -464 | 	lw r11, -456(r30) | 	lw r12, 0(r3)
	or r3, r8, r6 | 	addi r10, r4, 0 | 	jal r15, __adddf3
	lui r9, 108070 | 	lw r4, -464(r30) | 	addi r8, r30, -448 | 	lw r3, 0(r3)
	or r5, r8, r6 | 	addi r11, r9, 817 | 	lui r9, 777483 | 	addi r10, r1, 0
	addi r12, r9, 1121 | 	addi r9, r2, 0 | 	jal r15, __muldf3
	addi r9, r4, 0 | 	addi r8, r30, -472 | 	lw r11, -448(r30) | 	lw r12, 0(r5)
	or r5, r8, r6 | 	addi r10, r3, 0 | 	jal r15, __adddf3
	lui r9, 188471 | 	addi r8, r30, -440 | 	lw r4, -472(r30) | 	lw r3, 0(r5)
	or r5, r8, r6 | 	addi r11, r9, 115 | 	lui r9, 768562 | 	addi r10, r1, 0
	addi r12, r9, -1654 | 	addi r9, r2, 0 | 	jal r15, __muldf3
	addi r9, r4, 0 | 	lw r11, -440(r30) | 	addi r8, r30, -480 | 	lw r12, 0(r5)
	or r1, r8, r6 | 	addi r10, r3, 0 | 	jal r15, __adddf3
	lw r5, -480(r30) | 	lw r3, 0(r1) | 	addi r8, r30, -488
	addi r9, r5, 0 | 	addi r11, r5, 0 | 	addi r12, r3, 0 | 	or r1, r8, r6
	addi r10, r3, 0 | 	jal r15, __muldf3
	lui r9, 459531 | 	addi r8, r30, -496 | 	lw r4, 0(r1) | 	lw r1, -488(r30)
	addi r11, r9, -694 | 	lui r9, 249493 | 	or r2, r8, r6 | 	addi r10, r4, 0
	addi r12, r9, 711 | 	addi r9, r1, 0 | 	jal r15, __muldf3
	lui r11, 947004 | 	addi r8, r30, -504 | 	lui r12, 775854 | 	lw r9, -496(r30)
	addi r11, r11, -2017 | 	addi r12, r12, 2035 | 	lw r10, 0(r2) | 	or r2, r8, r6
	sw r11, -792(r30) | 	jal r15, __adddf3
	lw r11, -504(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -512 | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 80519 | 	addi r8, r30, -520 | 	lui r12, 253537 | 	lw r9, -512(r30)
	addi r11, r11, -759 | 	addi r12, r12, 582 | 	lw r10, 0(r2) | 	or r2, r8, r6
	jal r15, __adddf3
	lw r11, -520(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -528 | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 425812 | 	addi r8, r30, -536 | 	lui r12, 779694 | 	lw r9, -528(r30)
	addi r11, r11, 1252 | 	addi r12, r12, 1605 | 	lw r10, 0(r2) | 	or r2, r8, r6
	jal r15, __adddf3
	lw r11, -536(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -544 | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 677228 | 	addi r8, r30, -552 | 	lui r12, 257138 | 	lw r9, -544(r30)
	addi r11, r11, 1844 | 	addi r12, r12, -541 | 	lw r10, 0(r2) | 	or r2, r8, r6
	jal r15, __adddf3
	lw r11, -552(r30) | 	addi r8, r30, -560 | 	lw r12, 0(r2) | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 106522 | 	addi r8, r30, -568 | 	lui r12, 783008 | 	lw r9, -560(r30)
	addi r11, r11, 26 | 	addi r12, r12, 416 | 	lw r10, 0(r2) | 	or r2, r8, r6
	sw r11, -796(r30) | 	jal r15, __adddf3
	lw r11, -568(r30) | 	addi r8, r30, -576 | 	lw r12, 0(r2) | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 69905 | 	addi r8, r30, -584 | 	lui r12, 260113 | 	lw r9, -576(r30)
	addi r11, r11, 273 | 	addi r12, r12, 273 | 	lw r10, 0(r2) | 	or r2, r8, r6
	jal r15, __adddf3
	lw r11, -584(r30) | 	addi r8, r30, -592 | 	lw r12, 0(r2) | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 349525 | 	addi r8, r30, -600 | 	lw r9, -592(r30) | 	lw r10, 0(r2)
	addi r2, r11, 1365 | 	lui r11, 785493 | 	or r7, r8, r6
	addi r12, r11, 1365 | 	addi r11, r2, 0 | 	jal r15, __adddf3
	lw r11, -600(r30) | 	lw r12, 0(r7) | 	addi r8, r30, -608 | 	addi r9, r1, 0
	or r7, r8, r6 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 261888 | 	addi r8, r30, -616 | 	lw r9, -608(r30) | 	lw r10, 0(r7)
	addi r12, r11, 0 | 	lw r11, -768(r30) | 	or r7, r8, r6
	sw r12, -788(r30) | 	jal r15, __adddf3
	lw r11, -616(r30) | 	addi r9, r5, 0 | 	lw r12, 0(r7) | 	addi r8, r30, -624
	addi r10, r3, 0 | 	or r7, r8, r6 | 	jal r15, __muldf3
	lw r11, -792(r30) | 	lui r9, 250542 | 	addi r8, r30, -632 | 	addi r10, r4, 0
	addi r12, r9, 2035 | 	or r5, r8, r6 | 	addi r9, r1, 0 | 	lw r3, 0(r7)
	lw r7, -624(r30) | 	jal r15, __muldf3
	lui r11, 691208 | 	addi r8, r30, -640 | 	lui r12, 776852 | 	lw r10, 0(r5)
	addi r11, r11, -867 | 	or r5, r8, r6 | 	addi r12, r12, -1676 | 	lw r9, -632(r30)
	jal r15, __adddf3
	lw r11, -640(r30) | 	lw r12, 0(r5) | 	addi r8, r30, -648 | 	addi r9, r1, 0
	or r5, r8, r6 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 982926 | 	addi r8, r30, -656 | 	lui r12, 254495 | 	lw r10, 0(r5)
	addi r11, r11, -1896 | 	or r5, r8, r6 | 	lw r9, -648(r30) | 	addi r12, r12, -296
	jal r15, __adddf3
	lw r11, -656(r30) | 	addi r8, r30, -664 | 	lw r12, 0(r5) | 	addi r9, r1, 0
	or r5, r8, r6 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 751498 | 	addi r8, r30, -672 | 	lw r10, 0(r5) | 	lw r9, -664(r30)
	addi r11, r11, -164 | 	or r5, r8, r6 | 	lui r12, 780584
	addi r12, r12, -433 | 	jal r15, __adddf3
	lw r11, -672(r30) | 	addi r8, r30, -680 | 	addi r9, r1, 0 | 	addi r10, r4, 0
	lw r12, 0(r5) | 	or r5, r8, r6 | 	jal r15, __muldf3
	addi r8, r30, -688 | 	lui r11, 257952 | 	lw r10, 0(r5) | 	lw r9, -680(r30)
	or r5, r8, r6 | 	addi r12, r11, 416 | 	lw r11, -796(r30) | 	jal r15, __adddf3
	addi r8, r30, -696 | 	lw r11, -688(r30) | 	addi r9, r1, 0 | 	addi r10, r4, 0
	lw r12, 0(r5) | 	or r5, r8, r6 | 	jal r15, __muldf3
	addi r8, r30, -704 | 	lw r10, 0(r5) | 	lw r9, -696(r30) | 	lui r11, 93207
	or r5, r8, r6 | 	addi r11, r11, -1001 | 	lui r12, 783724
	addi r12, r12, 364 | 	jal r15, __adddf3
	addi r8, r30, -712 | 	addi r9, r1, 0 | 	addi r10, r4, 0 | 	lw r11, -704(r30)
	lw r12, 0(r5) | 	or r5, r8, r6 | 	jal r15, __muldf3
	addi r8, r30, -720 | 	lw r10, 0(r5) | 	lw r9, -712(r30) | 	lui r11, 260693
	or r5, r8, r6 | 	addi r12, r11, 1365 | 	addi r11, r2, 0 | 	jal r15, __adddf3
	addi r8, r30, -728 | 	addi r9, r1, 0 | 	addi r10, r4, 0 | 	lw r12, 0(r5)
	or r2, r8, r6 | 	lw r11, -720(r30) | 	jal r15, __muldf3
	addi r8, r30, -736 | 	lw r10, 0(r2) | 	lw r9, -728(r30)
	or r2, r8, r6 | 	lw r5, -768(r30) | 	lw r12, -784(r30)
	addi r11, r5, 0 | 	jal r15, __adddf3
	addi r8, r30, -744 | 	addi r9, r1, 0 | 	addi r10, r4, 0 | 	lw r12, 0(r2)
	or r2, r8, r6 | 	lw r11, -736(r30) | 	jal r15, __muldf3
	lw r10, 0(r2) | 	lw r9, -744(r30) | 	addi r8, r30, -752 | 	addi r11, r5, 0
	or r1, r8, r6 | 	lw r12, -788(r30) | 	jal r15, __adddf3
	addi r10, r0, 3 | 	lw r9, -780(r30) | 	lw r12, 0(r1)
	and r10, r9, r10 | 	lw r8, -752(r30)
	beq r10, r5, .LBB26_17
# %bb.18:
	addi r11, r0, 2 | 	lw r2, -772(r30) | 	lw r9, -764(r30)
	lw r4, -776(r30) | 	beq r10, r11, .LBB26_21
# %bb.19:
	addi r8, r0, 1
	bne r10, r8, .LBB26_22
# %bb.20:
	lui r8, 524288
	addi r8, r8, 0
	xor r3, r3, r8 | 	jal r0, .LBB26_22
.LBB26_14:
	addi r5, r2, 0 | 	jal r0, .LBB26_16
.LBB26_17:
	addi r7, r8, 0 | 	addi r3, r12, 0 | 	lw r2, -772(r30) | 	lw r9, -764(r30)
	lw r4, -776(r30) | 	jal r0, .LBB26_22
.LBB26_21:
	lui r10, 524288 | 	addi r7, r8, 0
	addi r10, r10, 0
	xor r3, r12, r10
.LBB26_22:
	addi r10, r0, 4 | 	addi r8, r30, -760 | 	addi r11, r7, 0 | 	addi r12, r3, 0
	or r1, r8, r10 | 	addi r10, r4, 0 | 	jal r15, __divdf3
	lw r8, 0(r1) | 	lw r9, -760(r30)
	sw r8, 4(r2) | 	sw r9, 0(r2)
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end26:
	.size	tan, .Lfunc_end26-tan
                                        # -- End function
	.globl	sinf                            # -- Begin function sinf
	.p2align	2
	.type	sinf,@function
sinf:                                   # @sinf
# %bb.0:
	win 1
	addi r9, r0, 4 | 	addi r8, r30, -40 | 	sw r1, -4(r30) | 	addi r1, r24, 0
	sw r2, -8(r30) | 	sw r3, -12(r30) | 	or r2, r8, r9 | 	addi r9, r1, 0
	sw r4, -16(r30) | 	sw r5, -20(r30) | 	addi r14, r30, -432
	sw r6, -24(r30) | 	sw r7, -28(r30) | 	jal r15, __extendsfdf2
	lw r6, 0(r2) | 	addi r8, r0, -1 | 	lui r9, 524032 | 	lw r7, -40(r30)
	xor r8, r6, r8 | 	addi r9, r9, 0
	and r8, r8, r9 | 	addi r9, r0, 0
	bne r8, r9, .LBB27_2
# %bb.1:
	auipc_hi r8, errno | 	addi r9, r0, 33 | 	addi r7, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524160
	addi r6, r8, 0 | 	jal r0, .LBB27_11
.LBB27_2:
	lui r8, 524288 | 	addi r9, r0, 0
	addi r8, r8, -1
	and r8, r6, r8
	or r8, r7, r8
	beq r8, r9, .LBB27_11
# %bb.3:
	addi r2, r0, 0 | 	addi r8, r1, 0
	addi r9, r2, 0 | 	jal r15, __ltsf2
	lui r9, 524288 | 	pcmp.i p1, r8, 0, lt | 	lui r8, 266984 | 	addi r10, r2, 0
	addi r9, r9, 0 | 	addi r11, r8, 1152 | 	addi r8, r7, 0
	xor r9, r6, r9
	psel r9, r9, r6, p1 | 	jal r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB27_5
# %bb.4:
	addi r9, r0, 4 | 	addi r8, r30, -48 | 	addi r10, r6, 0
	or r1, r8, r9 | 	lui r9, 345155
	addi r11, r9, -744 | 	lui r9, 262546
	addi r12, r9, 507 | 	addi r9, r7, 0 | 	jal r15, fmod
	lw r6, 0(r1) | 	lw r7, -48(r30)
.LBB27_5:
	addi r1, r0, 4 | 	addi r8, r30, -56 | 	lui r9, 449693 | 	addi r10, r6, 0
	or r2, r8, r1 | 	addi r5, r0, 0 | 	addi r11, r9, -1917 | 	lui r9, 261702
	addi r12, r9, -208 | 	addi r9, r7, 0 | 	jal r15, __muldf3
	lw r2, 0(r2) | 	addi r10, r5, 0 | 	lw r3, -56(r30) | 	addi r11, r5, 0
	addi r9, r2, 0 | 	sw r5, -412(r30) | 	addi r8, r3, 0 | 	jal r15, __gedf2
	lui r9, 261632 | 	lui r10, 785920 | 	addi r11, r5, 0 | 	pcmp.i p1, r8, 0, lt | 	addi r8, r30, -64
	addi r9, r9, 0 | 	addi r10, r10, 0 | 	or r4, r8, r1
	sw r10, -408(r30) | 	psel r12, r10, r9, p1 | 	addi r9, r3, 0 | 	addi r10, r2, 0 | 	jal r15, __adddf3
	lw r9, -64(r30) | 	addi r8, r30, -72 | 	lw r10, 0(r4)
	or r2, r8, r1 | 	jal r15, __fixdfdi
	lw r9, -72(r30) | 	addi r8, r30, -80 | 	lw r10, 0(r2)
	sw r9, -404(r30) | 	or r2, r8, r1 | 	jal r15, __floatdidf
	lui r9, 345088 | 	lw r3, -80(r30) | 	addi r8, r30, -104 | 	lw r2, 0(r2)
	addi r11, r9, 0 | 	lui r9, 786322 | 	or r4, r8, r1 | 	addi r10, r2, 0
	addi r12, r9, 507 | 	addi r9, r3, 0 | 	jal r15, __muldf3
	addi r9, r7, 0 | 	lw r11, -104(r30) | 	addi r8, r30, -112 | 	lw r12, 0(r4)
	or r4, r8, r1 | 	addi r10, r6, 0 | 	jal r15, __adddf3
	lui r9, 108070 | 	lw r5, -112(r30) | 	addi r8, r30, -96 | 	lw r4, 0(r4)
	addi r11, r9, 817 | 	lui r9, 777483 | 	or r6, r8, r1 | 	addi r10, r2, 0
	addi r12, r9, 1121 | 	addi r9, r3, 0 | 	jal r15, __muldf3
	addi r9, r5, 0 | 	lw r11, -96(r30) | 	addi r8, r30, -120 | 	lw r12, 0(r6)
	or r6, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __adddf3
	lui r9, 188471 | 	lw r5, -120(r30) | 	addi r8, r30, -88 | 	lw r4, 0(r6)
	addi r11, r9, 115 | 	lui r9, 768562 | 	or r6, r8, r1 | 	addi r10, r2, 0
	addi r12, r9, -1654 | 	addi r9, r3, 0 | 	jal r15, __muldf3
	addi r9, r5, 0 | 	lw r11, -88(r30) | 	addi r8, r30, -128 | 	lw r12, 0(r6)
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __adddf3
	lw r7, -128(r30) | 	lw r6, 0(r2) | 	addi r8, r30, -136
	addi r9, r7, 0 | 	addi r11, r7, 0 | 	addi r12, r6, 0 | 	or r2, r8, r1
	addi r10, r6, 0 | 	jal r15, __muldf3
	lui r9, 459531 | 	addi r8, r30, -144 | 	lw r5, -136(r30) | 	lw r4, 0(r2)
	addi r11, r9, -694 | 	lui r9, 249493 | 	or r2, r8, r1 | 	addi r10, r4, 0
	addi r12, r9, 711 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 947004 | 	addi r8, r30, -152 | 	lui r12, 775854 | 	lw r9, -144(r30)
	addi r11, r11, -2017 | 	addi r12, r12, 2035 | 	lw r10, 0(r2) | 	or r2, r8, r1
	sw r11, -420(r30) | 	jal r15, __adddf3
	lw r11, -152(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -160 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 80519 | 	addi r8, r30, -168 | 	lui r12, 253537 | 	lw r9, -160(r30)
	addi r11, r11, -759 | 	addi r12, r12, 582 | 	lw r10, 0(r2) | 	or r2, r8, r1
	jal r15, __adddf3
	lw r11, -168(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -176 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 425812 | 	addi r8, r30, -184 | 	lui r12, 779694 | 	lw r9, -176(r30)
	addi r11, r11, 1252 | 	addi r12, r12, 1605 | 	lw r10, 0(r2) | 	or r2, r8, r1
	jal r15, __adddf3
	lw r11, -184(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -192 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 677228 | 	addi r8, r30, -200 | 	lui r12, 257138 | 	lw r9, -192(r30)
	addi r11, r11, 1844 | 	addi r12, r12, -541 | 	lw r10, 0(r2) | 	or r2, r8, r1
	jal r15, __adddf3
	lw r11, -200(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -208 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 106522 | 	addi r8, r30, -216 | 	lui r12, 783008 | 	lw r9, -208(r30)
	addi r11, r11, 26 | 	or r3, r8, r1 | 	addi r12, r12, 416 | 	lw r10, 0(r2)
	sw r11, -424(r30) | 	jal r15, __adddf3
	lw r11, -216(r30) | 	lw r12, 0(r3) | 	addi r8, r30, -224 | 	addi r9, r5, 0
	or r3, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 69905 | 	addi r8, r30, -232 | 	lui r12, 260113 | 	lw r9, -224(r30)
	addi r11, r11, 273 | 	addi r12, r12, 273 | 	lw r10, 0(r3) | 	or r3, r8, r1
	jal r15, __adddf3
	lw r11, -232(r30) | 	lw r12, 0(r3) | 	addi r8, r30, -240 | 	addi r9, r5, 0
	or r3, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 349525 | 	addi r8, r30, -248 | 	lui r12, 785493 | 	lw r9, -240(r30)
	addi r11, r11, 1365 | 	or r2, r8, r1 | 	addi r12, r12, 1365 | 	lw r10, 0(r3)
	sw r11, -428(r30) | 	jal r15, __adddf3
	lw r11, -248(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -256 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 261888 | 	lw r3, -412(r30) | 	addi r8, r30, -264 | 	lw r9, -256(r30)
	addi r12, r11, 0 | 	addi r11, r3, 0 | 	lw r10, 0(r2) | 	or r2, r8, r1
	sw r12, -416(r30) | 	jal r15, __adddf3
	lw r11, -264(r30) | 	addi r9, r7, 0 | 	lw r12, 0(r2) | 	addi r8, r30, -272
	or r2, r8, r1 | 	addi r10, r6, 0 | 	jal r15, __muldf3
	lw r11, -420(r30) | 	lui r9, 250542 | 	addi r8, r30, -280 | 	addi r10, r4, 0
	addi r12, r9, 2035 | 	addi r9, r5, 0 | 	lw r6, 0(r2) | 	or r2, r8, r1
	lw r7, -272(r30) | 	jal r15, __muldf3
	lui r11, 691208 | 	addi r8, r30, -288 | 	lui r12, 776852 | 	lw r10, 0(r2)
	addi r11, r11, -867 | 	or r2, r8, r1 | 	addi r12, r12, -1676 | 	lw r9, -280(r30)
	jal r15, __adddf3
	lw r11, -288(r30) | 	addi r8, r30, -296 | 	lw r12, 0(r2) | 	addi r10, r4, 0
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 982926 | 	addi r8, r30, -304 | 	lw r10, 0(r2) | 	lui r12, 254495
	addi r11, r11, -1896 | 	or r2, r8, r1 | 	addi r12, r12, -296 | 	lw r9, -296(r30)
	jal r15, __adddf3
	lw r11, -304(r30) | 	addi r8, r30, -312 | 	addi r10, r4, 0 | 	lw r12, 0(r2)
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 751498 | 	addi r8, r30, -320 | 	lw r10, 0(r2) | 	lui r12, 780584
	addi r11, r11, -164 | 	or r2, r8, r1 | 	lw r9, -312(r30) | 	addi r12, r12, -433
	jal r15, __adddf3
	lw r11, -320(r30) | 	addi r8, r30, -328 | 	addi r10, r4, 0 | 	lw r12, 0(r2)
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 257952 | 	addi r8, r30, -336 | 	lw r10, 0(r2) | 	lw r9, -328(r30)
	or r2, r8, r1 | 	addi r12, r11, 416 | 	lw r11, -424(r30) | 	jal r15, __adddf3
	lw r11, -336(r30) | 	addi r8, r30, -344 | 	addi r10, r4, 0 | 	lw r12, 0(r2)
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 93207 | 	addi r8, r30, -352 | 	lw r10, 0(r2) | 	lw r9, -344(r30)
	addi r11, r11, -1001 | 	or r2, r8, r1 | 	lui r12, 783724
	addi r12, r12, 364 | 	jal r15, __adddf3
	lw r11, -352(r30) | 	addi r8, r30, -360 | 	addi r10, r4, 0 | 	addi r9, r5, 0
	lw r12, 0(r2) | 	or r2, r8, r1 | 	jal r15, __muldf3
	addi r8, r30, -368 | 	lui r11, 260693 | 	lw r10, 0(r2) | 	lw r9, -360(r30)
	or r2, r8, r1 | 	addi r12, r11, 1365 | 	lw r11, -428(r30) | 	jal r15, __adddf3
	addi r8, r30, -376 | 	lw r11, -368(r30) | 	addi r10, r4, 0 | 	addi r9, r5, 0
	lw r12, 0(r2) | 	or r2, r8, r1 | 	jal r15, __muldf3
	addi r8, r30, -384 | 	lw r10, 0(r2) | 	addi r11, r3, 0 | 	lw r9, -376(r30)
	or r2, r8, r1 | 	lw r12, -408(r30) | 	jal r15, __adddf3
	addi r8, r30, -392 | 	lw r11, -384(r30) | 	addi r10, r4, 0 | 	addi r9, r5, 0
	lw r12, 0(r2) | 	or r2, r8, r1 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r11, r3, 0 | 	addi r8, r30, -400 | 	lw r9, -392(r30)
	or r1, r8, r1 | 	lw r12, -416(r30) | 	jal r15, __adddf3
	addi r10, r0, 3 | 	lw r11, -404(r30) | 	lw r9, 0(r1)
	and r10, r11, r10 | 	lw r8, -400(r30)
	beq r10, r3, .LBB27_11
# %bb.6:
	addi r11, r0, 2
	beq r10, r11, .LBB27_9
# %bb.7:
	addi r11, r0, 1
	bne r10, r11, .LBB27_10
# %bb.8:
	addi r7, r8, 0 | 	addi r6, r9, 0 | 	jal r0, .LBB27_11
.LBB27_9:
	lui r8, 524288
	addi r8, r8, 0
	xor r6, r6, r8 | 	jal r0, .LBB27_11
.LBB27_10:
	lui r10, 524288 | 	addi r7, r8, 0
	addi r10, r10, 0
	xor r6, r9, r10
.LBB27_11:
	addi r8, r7, 0 | 	addi r9, r6, 0 | 	jal r15, __truncdfsf2
	addi r24, r8, 0 | 	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end27:
	.size	sinf, .Lfunc_end27-sinf
                                        # -- End function
	.globl	cosf                            # -- Begin function cosf
	.p2align	2
	.type	cosf,@function
cosf:                                   # @cosf
# %bb.0:
	win 1
	addi r9, r0, 4 | 	addi r8, r30, -40 | 	sw r1, -4(r30) | 	addi r1, r24, 0
	sw r2, -8(r30) | 	sw r3, -12(r30) | 	or r2, r8, r9 | 	addi r9, r1, 0
	sw r4, -16(r30) | 	sw r5, -20(r30) | 	addi r14, r30, -432
	sw r6, -24(r30) | 	sw r7, -28(r30) | 	jal r15, __extendsfdf2
	lw r2, 0(r2) | 	addi r8, r0, -1 | 	lui r9, 524032 | 	lw r3, -40(r30)
	xor r8, r2, r8 | 	addi r9, r9, 0
	and r8, r8, r9 | 	addi r9, r0, 0
	bne r8, r9, .LBB28_2
# %bb.1:
	auipc_hi r8, errno | 	addi r9, r0, 33
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r9, 524160 | 	addi r8, r0, 0
	addi r9, r9, 0 | 	jal r0, .LBB28_11
.LBB28_2:
	lui r8, 524288 | 	lui r9, 261888
	addi r8, r8, -1 | 	addi r9, r9, 0
	and r8, r2, r8
	or r10, r3, r8 | 	addi r8, r0, 0
	beq r10, r8, .LBB28_11
# %bb.3:
	addi r4, r0, 0 | 	addi r8, r1, 0
	addi r9, r4, 0 | 	jal r15, __ltsf2
	lui r9, 524288 | 	pcmp.i p1, r8, 0, lt | 	lui r8, 266984 | 	addi r10, r4, 0
	addi r9, r9, 0 | 	addi r11, r8, 1152 | 	addi r8, r3, 0
	xor r9, r2, r9
	psel r9, r9, r2, p1 | 	jal r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB28_5
# %bb.4:
	addi r9, r0, 4 | 	addi r8, r30, -48 | 	addi r10, r2, 0
	or r1, r8, r9 | 	lui r9, 345155
	addi r11, r9, -744 | 	lui r9, 262546
	addi r12, r9, 507 | 	addi r9, r3, 0 | 	jal r15, fmod
	lw r2, 0(r1) | 	lw r3, -48(r30)
.LBB28_5:
	addi r1, r0, 4 | 	addi r8, r30, -56 | 	lui r9, 449693 | 	addi r10, r2, 0
	or r4, r8, r1 | 	addi r7, r0, 0 | 	addi r11, r9, -1917 | 	lui r9, 261702
	addi r12, r9, -208 | 	addi r9, r3, 0 | 	jal r15, __muldf3
	lw r4, 0(r4) | 	addi r10, r7, 0 | 	lw r5, -56(r30) | 	addi r11, r7, 0
	addi r9, r4, 0 | 	sw r7, -412(r30) | 	addi r8, r5, 0 | 	jal r15, __gedf2
	lui r9, 261632 | 	lui r10, 785920 | 	addi r11, r7, 0 | 	pcmp.i p1, r8, 0, lt | 	addi r8, r30, -64
	addi r9, r9, 0 | 	addi r10, r10, 0 | 	or r6, r8, r1
	sw r10, -408(r30) | 	psel r12, r10, r9, p1 | 	addi r9, r5, 0 | 	addi r10, r4, 0 | 	jal r15, __adddf3
	lw r9, -64(r30) | 	addi r8, r30, -72 | 	lw r10, 0(r6)
	or r4, r8, r1 | 	jal r15, __fixdfdi
	lw r9, -72(r30) | 	addi r8, r30, -80 | 	lw r10, 0(r4)
	sw r9, -404(r30) | 	or r4, r8, r1 | 	jal r15, __floatdidf
	lui r9, 345088 | 	lw r5, -80(r30) | 	addi r8, r30, -104 | 	lw r4, 0(r4)
	addi r11, r9, 0 | 	lui r9, 786322 | 	or r6, r8, r1 | 	addi r10, r4, 0
	addi r12, r9, 507 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	addi r9, r3, 0 | 	lw r11, -104(r30) | 	addi r8, r30, -112 | 	lw r12, 0(r6)
	or r6, r8, r1 | 	addi r10, r2, 0 | 	jal r15, __adddf3
	lui r9, 108070 | 	lw r3, -112(r30) | 	addi r8, r30, -96 | 	lw r2, 0(r6)
	addi r11, r9, 817 | 	lui r9, 777483 | 	or r6, r8, r1 | 	addi r10, r4, 0
	addi r12, r9, 1121 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	addi r9, r3, 0 | 	lw r11, -96(r30) | 	addi r8, r30, -120 | 	lw r12, 0(r6)
	or r6, r8, r1 | 	addi r10, r2, 0 | 	jal r15, __adddf3
	lui r9, 188471 | 	lw r3, -120(r30) | 	addi r8, r30, -88 | 	lw r2, 0(r6)
	addi r11, r9, 115 | 	lui r9, 768562 | 	or r6, r8, r1 | 	addi r10, r4, 0
	addi r12, r9, -1654 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	addi r9, r3, 0 | 	lw r11, -88(r30) | 	addi r8, r30, -128 | 	lw r12, 0(r6)
	or r4, r8, r1 | 	addi r10, r2, 0 | 	jal r15, __adddf3
	lw r7, -128(r30) | 	lw r6, 0(r4) | 	addi r8, r30, -136
	addi r9, r7, 0 | 	addi r11, r7, 0 | 	addi r12, r6, 0 | 	or r2, r8, r1
	addi r10, r6, 0 | 	jal r15, __muldf3
	lui r9, 459531 | 	addi r8, r30, -144 | 	lw r5, -136(r30) | 	lw r4, 0(r2)
	addi r11, r9, -694 | 	lui r9, 249493 | 	or r2, r8, r1 | 	addi r10, r4, 0
	addi r12, r9, 711 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 947004 | 	addi r8, r30, -152 | 	lui r12, 775854 | 	lw r9, -144(r30)
	addi r11, r11, -2017 | 	addi r12, r12, 2035 | 	lw r10, 0(r2) | 	or r2, r8, r1
	sw r11, -420(r30) | 	jal r15, __adddf3
	lw r11, -152(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -160 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 80519 | 	addi r8, r30, -168 | 	lui r12, 253537 | 	lw r9, -160(r30)
	addi r11, r11, -759 | 	addi r12, r12, 582 | 	lw r10, 0(r2) | 	or r2, r8, r1
	jal r15, __adddf3
	lw r11, -168(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -176 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 425812 | 	addi r8, r30, -184 | 	lui r12, 779694 | 	lw r9, -176(r30)
	addi r11, r11, 1252 | 	addi r12, r12, 1605 | 	lw r10, 0(r2) | 	or r2, r8, r1
	jal r15, __adddf3
	lw r11, -184(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -192 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 677228 | 	addi r8, r30, -200 | 	lui r12, 257138 | 	lw r9, -192(r30)
	addi r11, r11, 1844 | 	addi r12, r12, -541 | 	lw r10, 0(r2) | 	or r2, r8, r1
	jal r15, __adddf3
	lw r11, -200(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -208 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 106522 | 	addi r8, r30, -216 | 	lui r12, 783008 | 	lw r9, -208(r30)
	addi r11, r11, 26 | 	or r3, r8, r1 | 	addi r12, r12, 416 | 	lw r10, 0(r2)
	sw r11, -424(r30) | 	jal r15, __adddf3
	lw r11, -216(r30) | 	lw r12, 0(r3) | 	addi r8, r30, -224 | 	addi r9, r5, 0
	or r3, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 69905 | 	addi r8, r30, -232 | 	lui r12, 260113 | 	lw r9, -224(r30)
	addi r11, r11, 273 | 	addi r12, r12, 273 | 	lw r10, 0(r3) | 	or r3, r8, r1
	jal r15, __adddf3
	lw r11, -232(r30) | 	lw r12, 0(r3) | 	addi r8, r30, -240 | 	addi r9, r5, 0
	or r3, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 349525 | 	addi r8, r30, -248 | 	lui r12, 785493 | 	lw r9, -240(r30)
	addi r11, r11, 1365 | 	or r2, r8, r1 | 	addi r12, r12, 1365 | 	lw r10, 0(r3)
	sw r11, -428(r30) | 	jal r15, __adddf3
	lw r11, -248(r30) | 	lw r12, 0(r2) | 	addi r8, r30, -256 | 	addi r9, r5, 0
	or r2, r8, r1 | 	addi r10, r4, 0 | 	jal r15, __muldf3
	lui r11, 261888 | 	lw r3, -412(r30) | 	addi r8, r30, -264 | 	lw r9, -256(r30)
	addi r12, r11, 0 | 	addi r11, r3, 0 | 	lw r10, 0(r2) | 	or r2, r8, r1
	sw r12, -416(r30) | 	jal r15, __adddf3
	lw r11, -264(r30) | 	addi r9, r7, 0 | 	lw r12, 0(r2) | 	addi r8, r30, -272
	or r2, r8, r1 | 	addi r10, r6, 0 | 	jal r15, __muldf3
	lw r11, -420(r30) | 	lui r9, 250542 | 	addi r8, r30, -280 | 	addi r10, r4, 0
	addi r12, r9, 2035 | 	addi r9, r5, 0 | 	lw r7, 0(r2) | 	or r2, r8, r1
	lw r6, -272(r30) | 	jal r15, __muldf3
	lui r11, 691208 | 	addi r8, r30, -288 | 	lui r12, 776852 | 	lw r10, 0(r2)
	addi r11, r11, -867 | 	or r2, r8, r1 | 	addi r12, r12, -1676 | 	lw r9, -280(r30)
	jal r15, __adddf3
	lw r11, -288(r30) | 	addi r8, r30, -296 | 	lw r12, 0(r2) | 	addi r10, r4, 0
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 982926 | 	addi r8, r30, -304 | 	lw r10, 0(r2) | 	lui r12, 254495
	addi r11, r11, -1896 | 	or r2, r8, r1 | 	addi r12, r12, -296 | 	lw r9, -296(r30)
	jal r15, __adddf3
	lw r11, -304(r30) | 	addi r8, r30, -312 | 	addi r10, r4, 0 | 	lw r12, 0(r2)
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 751498 | 	addi r8, r30, -320 | 	lw r10, 0(r2) | 	lui r12, 780584
	addi r11, r11, -164 | 	or r2, r8, r1 | 	lw r9, -312(r30) | 	addi r12, r12, -433
	jal r15, __adddf3
	lw r11, -320(r30) | 	addi r8, r30, -328 | 	addi r10, r4, 0 | 	lw r12, 0(r2)
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 257952 | 	addi r8, r30, -336 | 	lw r10, 0(r2) | 	lw r9, -328(r30)
	or r2, r8, r1 | 	addi r12, r11, 416 | 	lw r11, -424(r30) | 	jal r15, __adddf3
	lw r11, -336(r30) | 	addi r8, r30, -344 | 	addi r10, r4, 0 | 	lw r12, 0(r2)
	or r2, r8, r1 | 	addi r9, r5, 0 | 	jal r15, __muldf3
	lui r11, 93207 | 	addi r8, r30, -352 | 	lw r10, 0(r2) | 	lw r9, -344(r30)
	addi r11, r11, -1001 | 	or r2, r8, r1 | 	lui r12, 783724
	addi r12, r12, 364 | 	jal r15, __adddf3
	lw r11, -352(r30) | 	addi r8, r30, -360 | 	addi r10, r4, 0 | 	addi r9, r5, 0
	lw r12, 0(r2) | 	or r2, r8, r1 | 	jal r15, __muldf3
	addi r8, r30, -368 | 	lui r11, 260693 | 	lw r10, 0(r2) | 	lw r9, -360(r30)
	or r2, r8, r1 | 	addi r12, r11, 1365 | 	lw r11, -428(r30) | 	jal r15, __adddf3
	addi r8, r30, -376 | 	lw r11, -368(r30) | 	addi r10, r4, 0 | 	addi r9, r5, 0
	lw r12, 0(r2) | 	or r2, r8, r1 | 	jal r15, __muldf3
	addi r8, r30, -384 | 	lw r10, 0(r2) | 	addi r11, r3, 0 | 	lw r9, -376(r30)
	or r2, r8, r1 | 	lw r12, -408(r30) | 	jal r15, __adddf3
	addi r8, r30, -392 | 	lw r11, -384(r30) | 	addi r10, r4, 0 | 	addi r9, r5, 0
	lw r12, 0(r2) | 	or r2, r8, r1 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r11, r3, 0 | 	addi r8, r30, -400 | 	lw r9, -392(r30)
	or r1, r8, r1 | 	lw r12, -416(r30) | 	jal r15, __adddf3
	addi r10, r0, 3 | 	lw r11, -404(r30) | 	lw r9, 0(r1)
	and r10, r11, r10 | 	lw r8, -400(r30)
	beq r10, r3, .LBB28_11
# %bb.6:
	addi r11, r0, 2
	beq r10, r11, .LBB28_9
# %bb.7:
	addi r8, r0, 1
	bne r10, r8, .LBB28_10
# %bb.8:
	lui r8, 524288 | 	addi r9, r7, 0
	addi r8, r8, 0
	xor r9, r9, r8 | 	addi r8, r6, 0 | 	jal r0, .LBB28_11
.LBB28_9:
	lui r10, 524288
	addi r10, r10, 0
	xor r9, r9, r10 | 	jal r0, .LBB28_11
.LBB28_10:
	addi r8, r6, 0 | 	addi r9, r7, 0
.LBB28_11:
	jal r15, __truncdfsf2
	addi r24, r8, 0 | 	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end28:
	.size	cosf, .Lfunc_end28-cosf
                                        # -- End function
	.globl	tanf                            # -- Begin function tanf
	.p2align	2
	.type	tanf,@function
tanf:                                   # @tanf
# %bb.0:
	win 1
	addi r9, r0, 4 | 	addi r8, r30, -40 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	sw r3, -12(r30) | 	sw r4, -16(r30) | 	or r1, r8, r9 | 	addi r14, r30, -816
	sw r5, -20(r30) | 	addi r5, r24, 0 | 	sw r6, -24(r30)
	sw r7, -28(r30) | 	addi r9, r5, 0 | 	jal r15, __extendsfdf2
	lw r3, 0(r1) | 	addi r8, r0, -1 | 	lui r9, 524032 | 	lw r4, -40(r30)
	xor r8, r3, r8 | 	addi r9, r9, 0
	and r8, r8, r9 | 	addi r9, r0, 0
	beq r8, r9, .LBB29_11
	jal r0, .LBB29_1
.LBB29_11:
	auipc_hi r8, errno | 	addi r9, r0, 33
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	lui r8, 524160 | 	addi r9, r0, 0
	addi r3, r8, 0 | 	addi r6, r9, 0
	addi r2, r3, 0 | 	jal r0, .LBB29_21
.LBB29_1:
	lui r8, 524288 | 	addi r6, r0, 0 | 	lui r9, 261888
	addi r8, r8, -1 | 	addi r2, r9, 0
	and r8, r3, r8
	or r8, r4, r8
	beq r8, r6, .LBB29_2
# %bb.3:
	addi r1, r0, 0 | 	addi r8, r5, 0 | 	sw r5, -780(r30) | 	addi r2, r4, 0
	addi r9, r1, 0 | 	jal r15, __ltsf2
	lui r9, 524288 | 	pcmp.i p1, r8, 0, lt | 	lui r8, 266984 | 	addi r10, r1, 0 | 	addi r1, r3, 0
	addi r9, r9, 0 | 	addi r11, r8, 1152 | 	addi r8, r4, 0
	xor r9, r3, r9
	psel r9, r9, r3, p1 | 	jal r15, __gtdf2
	addi r9, r0, 1
	blt r8, r9, .LBB29_5
# %bb.4:
	addi r9, r0, 4 | 	addi r8, r30, -48 | 	addi r10, r3, 0
	or r1, r8, r9 | 	lui r9, 345155
	addi r11, r9, -744 | 	lui r9, 262546
	addi r12, r9, 507 | 	addi r9, r4, 0 | 	jal r15, fmod
	lw r1, 0(r1) | 	lw r2, -48(r30)
.LBB29_5:
	sw r3, -784(r30) | 	sw r4, -776(r30) | 	addi r6, r0, 4 | 	addi r8, r30, -56
	or r5, r8, r6 | 	lui r9, 449693 | 	addi r10, r1, 0 | 	addi r3, r0, 0
	addi r11, r9, -1917 | 	lui r9, 261702
	addi r12, r9, -208 | 	addi r9, r2, 0 | 	jal r15, __muldf3
	lw r5, 0(r5) | 	lw r7, -56(r30) | 	addi r10, r3, 0 | 	addi r11, r3, 0
	addi r8, r7, 0 | 	addi r9, r5, 0 | 	jal r15, __gedf2
	lui r9, 261632 | 	lui r10, 785920 | 	pcmp.i p1, r8, 0, lt | 	addi r8, r30, -64 | 	addi r11, r3, 0
	addi r9, r9, 0 | 	addi r10, r10, 0 | 	or r4, r8, r6
	sw r10, -788(r30) | 	psel r12, r10, r9, p1 | 	addi r9, r7, 0 | 	addi r10, r5, 0 | 	jal r15, __adddf3
	lw r10, 0(r4) | 	lw r9, -64(r30) | 	addi r8, r30, -72
	or r4, r8, r6 | 	jal r15, __fixdfdi
	lw r10, 0(r4) | 	lw r9, -72(r30) | 	addi r8, r30, -80
	sw r9, -792(r30) | 	or r4, r8, r6 | 	jal r15, __floatdidf
	lw r5, 0(r4) | 	lw r7, -80(r30) | 	addi r8, r30, -104 | 	lui r9, 345088
	or r4, r8, r6 | 	addi r11, r9, 0 | 	lui r9, 786322 | 	addi r10, r5, 0
	addi r12, r9, 507 | 	addi r9, r7, 0 | 	jal r15, __muldf3
	lw r12, 0(r4) | 	addi r8, r30, -112 | 	lw r11, -104(r30) | 	addi r9, r2, 0
	or r4, r8, r6 | 	addi r10, r1, 0 | 	jal r15, __adddf3
	lw r1, 0(r4) | 	lw r2, -112(r30) | 	addi r8, r30, -96 | 	lui r9, 108070
	or r4, r8, r6 | 	addi r11, r9, 817 | 	lui r9, 777483 | 	addi r10, r5, 0
	addi r12, r9, 1121 | 	addi r9, r7, 0 | 	jal r15, __muldf3
	lw r12, 0(r4) | 	addi r8, r30, -120 | 	lw r11, -96(r30) | 	addi r9, r2, 0
	or r4, r8, r6 | 	addi r10, r1, 0 | 	jal r15, __adddf3
	lw r1, 0(r4) | 	lw r2, -120(r30) | 	addi r8, r30, -88 | 	lui r9, 188471
	or r4, r8, r6 | 	addi r11, r9, 115 | 	lui r9, 768562 | 	addi r10, r5, 0
	addi r12, r9, -1654 | 	addi r9, r7, 0 | 	jal r15, __muldf3
	lw r12, 0(r4) | 	addi r8, r30, -128 | 	lw r11, -88(r30) | 	addi r9, r2, 0
	or r4, r8, r6 | 	addi r10, r1, 0 | 	jal r15, __adddf3
	lw r2, 0(r4) | 	lw r5, -128(r30) | 	addi r8, r30, -136
	or r1, r8, r6 | 	addi r9, r5, 0 | 	addi r10, r2, 0 | 	addi r11, r5, 0
	addi r12, r2, 0 | 	jal r15, __muldf3
	lw r7, 0(r1) | 	lw r1, -136(r30) | 	addi r8, r30, -144 | 	lui r9, 459531
	or r4, r8, r6 | 	addi r11, r9, -694 | 	lui r9, 249493 | 	addi r10, r7, 0
	addi r12, r9, 711 | 	addi r9, r1, 0 | 	jal r15, __muldf3
	lw r10, 0(r4) | 	addi r8, r30, -152 | 	lw r9, -144(r30) | 	lui r11, 947004
	or r4, r8, r6 | 	addi r11, r11, -2017 | 	lui r12, 775854
	sw r11, -800(r30) | 	addi r12, r12, 2035 | 	jal r15, __adddf3
	lw r12, 0(r4) | 	lw r11, -152(r30) | 	addi r8, r30, -160 | 	addi r9, r1, 0
	or r4, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r4) | 	addi r8, r30, -168 | 	lw r9, -160(r30) | 	lui r11, 80519
	or r4, r8, r6 | 	addi r11, r11, -759 | 	lui r12, 253537
	addi r12, r12, 582 | 	jal r15, __adddf3
	lw r12, 0(r4) | 	lw r11, -168(r30) | 	addi r8, r30, -176 | 	addi r9, r1, 0
	or r4, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r4) | 	addi r8, r30, -184 | 	lw r9, -176(r30) | 	lui r11, 425812
	or r4, r8, r6 | 	addi r11, r11, 1252 | 	lui r12, 779694
	addi r12, r12, 1605 | 	jal r15, __adddf3
	lw r12, 0(r4) | 	lw r11, -184(r30) | 	addi r8, r30, -192 | 	addi r9, r1, 0
	or r4, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r4) | 	addi r8, r30, -200 | 	lw r9, -192(r30) | 	lui r11, 677228
	or r4, r8, r6 | 	addi r11, r11, 1844 | 	lui r12, 257138
	addi r12, r12, -541 | 	jal r15, __adddf3
	lw r12, 0(r4) | 	lw r11, -200(r30) | 	addi r8, r30, -208 | 	addi r9, r1, 0
	or r4, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r4) | 	addi r8, r30, -216 | 	lw r9, -208(r30) | 	lui r11, 106522
	or r4, r8, r6 | 	addi r11, r11, 26 | 	lui r12, 783008
	sw r11, -804(r30) | 	addi r12, r12, 416 | 	jal r15, __adddf3
	lw r12, 0(r4) | 	lw r11, -216(r30) | 	addi r8, r30, -224 | 	addi r9, r1, 0
	or r4, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r4) | 	addi r8, r30, -232 | 	lw r9, -224(r30) | 	lui r11, 69905
	or r4, r8, r6 | 	addi r11, r11, 273 | 	lui r12, 260113
	addi r12, r12, 273 | 	jal r15, __adddf3
	lw r12, 0(r4) | 	lw r11, -232(r30) | 	addi r8, r30, -240 | 	addi r9, r1, 0
	or r4, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r4) | 	addi r8, r30, -248 | 	lw r9, -240(r30) | 	lui r11, 349525
	or r4, r8, r6 | 	addi r11, r11, 1365 | 	lui r12, 785493
	sw r11, -808(r30) | 	addi r12, r12, 1365 | 	jal r15, __adddf3
	lw r12, 0(r4) | 	lw r11, -248(r30) | 	addi r8, r30, -256 | 	addi r9, r1, 0
	or r4, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r4) | 	addi r8, r30, -264 | 	lw r9, -256(r30) | 	lui r11, 261888
	or r4, r8, r6 | 	addi r12, r11, 0 | 	addi r11, r3, 0
	sw r12, -796(r30) | 	jal r15, __adddf3
	lw r12, 0(r4) | 	lw r11, -264(r30) | 	addi r8, r30, -272 | 	addi r9, r5, 0
	or r4, r8, r6 | 	addi r10, r2, 0 | 	jal r15, __muldf3
	lw r5, 0(r4) | 	lw r8, -272(r30) | 	lui r9, 250542 | 	addi r10, r7, 0
	sw r8, -772(r30) | 	addi r8, r30, -280 | 	addi r12, r9, 2035 | 	addi r9, r1, 0
	or r2, r8, r6 | 	lw r11, -800(r30) | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -288 | 	lw r9, -280(r30) | 	lui r11, 691208
	or r2, r8, r6 | 	addi r11, r11, -867 | 	lui r12, 776852
	addi r12, r12, -1676 | 	jal r15, __adddf3
	lw r12, 0(r2) | 	lw r11, -288(r30) | 	addi r8, r30, -296 | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -304 | 	lw r9, -296(r30) | 	lui r11, 982926
	or r2, r8, r6 | 	addi r11, r11, -1896 | 	lui r12, 254495
	addi r12, r12, -296 | 	jal r15, __adddf3
	lw r12, 0(r2) | 	lw r11, -304(r30) | 	addi r8, r30, -312 | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -320 | 	lw r9, -312(r30) | 	lui r11, 751498
	or r2, r8, r6 | 	addi r11, r11, -164 | 	lui r12, 780584
	addi r12, r12, -433 | 	jal r15, __adddf3
	lw r12, 0(r2) | 	lw r11, -320(r30) | 	addi r8, r30, -328 | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -336 | 	lw r9, -328(r30) | 	lui r11, 257952
	or r2, r8, r6 | 	addi r12, r11, 416 | 	lw r11, -804(r30) | 	jal r15, __adddf3
	lw r12, 0(r2) | 	lw r11, -336(r30) | 	addi r8, r30, -344 | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -352 | 	lw r9, -344(r30) | 	lui r11, 93207
	or r2, r8, r6 | 	addi r11, r11, -1001 | 	lui r12, 783724
	addi r12, r12, 364 | 	jal r15, __adddf3
	lw r12, 0(r2) | 	lw r11, -352(r30) | 	addi r8, r30, -360 | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -368 | 	lw r9, -360(r30) | 	lui r11, 260693
	or r2, r8, r6 | 	addi r12, r11, 1365 | 	lw r11, -808(r30) | 	jal r15, __adddf3
	lw r12, 0(r2) | 	lw r11, -368(r30) | 	addi r8, r30, -376 | 	addi r9, r1, 0
	or r2, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r2) | 	addi r8, r30, -384 | 	lw r9, -376(r30) | 	addi r11, r3, 0
	or r4, r8, r6 | 	lw r12, -788(r30) | 	jal r15, __adddf3
	lw r12, 0(r4) | 	lw r11, -384(r30) | 	addi r8, r30, -392 | 	addi r9, r1, 0
	or r4, r8, r6 | 	addi r10, r7, 0 | 	jal r15, __muldf3
	lw r10, 0(r4) | 	addi r8, r30, -400 | 	lw r9, -392(r30) | 	addi r11, r3, 0
	or r1, r8, r6 | 	lw r12, -796(r30) | 	jal r15, __adddf3
	lw r9, 0(r1) | 	lw r8, -400(r30) | 	addi r10, r0, 3
	lw r11, -792(r30)
	and r10, r11, r10
	beq r10, r3, .LBB29_6
# %bb.7:
	addi r11, r0, 2 | 	lw r6, -776(r30) | 	lw r3, -784(r30)
	beq r10, r11, .LBB29_12
# %bb.8:
	addi r11, r0, 1
	bne r10, r11, .LBB29_10
# %bb.9:
	addi r2, r8, 0 | 	addi r5, r9, 0 | 	jal r0, .LBB29_13
.LBB29_2:
	addi r9, r4, 0 | 	jal r0, .LBB29_21
.LBB29_6:
	lw r6, -776(r30) | 	lw r3, -784(r30)
	lw r2, -772(r30) | 	jal r0, .LBB29_13
.LBB29_10:
	lui r10, 524288 | 	addi r2, r8, 0
	addi r10, r10, 0
	xor r5, r9, r10 | 	jal r0, .LBB29_13
.LBB29_12:
	lui r8, 524288 | 	lw r2, -772(r30)
	addi r8, r8, 0
	xor r5, r5, r8
.LBB29_13:
	addi r1, r0, 0 | 	lw r8, -780(r30)
	addi r9, r1, 0 | 	jal r15, __ltsf2
	lui r9, 524288 | 	pcmp.i p1, r8, 0, lt | 	lui r8, 266984 | 	addi r10, r1, 0
	addi r9, r9, 0 | 	addi r11, r8, 1152 | 	addi r8, r6, 0
	xor r9, r3, r9
	psel r9, r9, r3, p1 | 	jal r15, __gtdf2
	addi r9, r0, 1 | 	sw r2, -772(r30) | 	sw r5, -776(r30)
	blt r8, r9, .LBB29_15
# %bb.14:
	addi r9, r0, 4 | 	addi r8, r30, -408 | 	addi r10, r3, 0
	or r1, r8, r9 | 	lui r9, 345155
	addi r11, r9, -744 | 	lui r9, 262546
	addi r12, r9, 507 | 	addi r9, r6, 0 | 	jal r15, fmod
	lw r3, 0(r1) | 	lw r6, -408(r30)
.LBB29_15:
	addi r7, r0, 4 | 	addi r8, r30, -416 | 	lui r9, 449693 | 	addi r10, r3, 0
	or r1, r8, r7 | 	addi r5, r0, 0 | 	addi r11, r9, -1917 | 	lui r9, 261702
	addi r12, r9, -208 | 	addi r9, r6, 0 | 	jal r15, __muldf3
	lw r1, 0(r1) | 	addi r10, r5, 0 | 	lw r2, -416(r30) | 	addi r11, r5, 0
	addi r9, r1, 0 | 	addi r8, r2, 0 | 	jal r15, __gedf2
	lui r9, 261632 | 	lui r10, 785920 | 	addi r11, r5, 0 | 	pcmp.i p1, r8, 0, lt | 	addi r8, r30, -424
	addi r9, r9, 0 | 	addi r10, r10, 0 | 	or r4, r8, r7
	sw r10, -784(r30) | 	psel r12, r10, r9, p1 | 	addi r9, r2, 0 | 	addi r10, r1, 0 | 	jal r15, __adddf3
	lw r9, -424(r30) | 	addi r8, r30, -432 | 	lw r10, 0(r4)
	or r1, r8, r7 | 	jal r15, __fixdfdi
	lw r9, -432(r30) | 	addi r8, r30, -440 | 	lw r10, 0(r1)
	sw r9, -780(r30) | 	or r1, r8, r7 | 	jal r15, __floatdidf
	lui r9, 345088 | 	lw r2, -440(r30) | 	addi r8, r30, -464 | 	lw r1, 0(r1)
	or r4, r8, r7 | 	addi r11, r9, 0 | 	lui r9, 786322 | 	addi r10, r1, 0
	addi r12, r9, 507 | 	addi r9, r2, 0 | 	jal r15, __muldf3
	addi r9, r6, 0 | 	addi r8, r30, -472 | 	lw r11, -464(r30) | 	lw r12, 0(r4)
	or r4, r8, r7 | 	addi r10, r3, 0 | 	jal r15, __adddf3
	lui r9, 108070 | 	addi r8, r30, -456 | 	lw r3, 0(r4) | 	lw r4, -472(r30)
	addi r11, r9, 817 | 	lui r9, 777483 | 	or r6, r8, r7 | 	addi r10, r1, 0
	addi r12, r9, 1121 | 	addi r9, r2, 0 | 	jal r15, __muldf3
	addi r9, r4, 0 | 	lw r11, -456(r30) | 	addi r8, r30, -480 | 	lw r12, 0(r6)
	or r6, r8, r7 | 	addi r10, r3, 0 | 	jal r15, __adddf3
	lui r9, 188471 | 	lw r4, -480(r30) | 	addi r8, r30, -448 | 	lw r3, 0(r6)
	addi r11, r9, 115 | 	lui r9, 768562 | 	or r6, r8, r7 | 	addi r10, r1, 0
	addi r12, r9, -1654 | 	addi r9, r2, 0 | 	jal r15, __muldf3
	addi r9, r4, 0 | 	lw r11, -448(r30) | 	addi r8, r30, -488 | 	lw r12, 0(r6)
	or r1, r8, r7 | 	addi r10, r3, 0 | 	jal r15, __adddf3
	lw r4, -488(r30) | 	lw r2, 0(r1) | 	addi r8, r30, -496
	addi r9, r4, 0 | 	addi r11, r4, 0 | 	addi r12, r2, 0 | 	or r1, r8, r7
	addi r10, r2, 0 | 	jal r15, __muldf3
	lui r9, 459531 | 	addi r8, r30, -504 | 	lw r3, 0(r1) | 	lw r1, -496(r30)
	addi r11, r9, -694 | 	lui r9, 249493 | 	or r6, r8, r7 | 	addi r10, r3, 0
	addi r12, r9, 711 | 	addi r9, r1, 0 | 	jal r15, __muldf3
	lui r11, 947004 | 	addi r8, r30, -512 | 	lui r12, 775854 | 	lw r9, -504(r30)
	addi r11, r11, -2017 | 	addi r12, r12, 2035 | 	lw r10, 0(r6) | 	or r6, r8, r7
	sw r11, -792(r30) | 	jal r15, __adddf3
	lw r11, -512(r30) | 	lw r12, 0(r6) | 	addi r8, r30, -520 | 	addi r9, r1, 0
	or r6, r8, r7 | 	addi r10, r3, 0 | 	jal r15, __muldf3
	lui r11, 80519 | 	addi r8, r30, -528 | 	lui r12, 253537 | 	lw r9, -520(r30)
	addi r11, r11, -759 | 	addi r12, r12, 582 | 	lw r10, 0(r6) | 	or r6, r8, r7
	jal r15, __adddf3
	lw r11, -528(r30) | 	lw r12, 0(r6) | 	addi r8, r30, -536 | 	addi r9, r1, 0
	or r6, r8, r7 | 	addi r10, r3, 0 | 	jal r15, __muldf3
	lui r11, 425812 | 	addi r8, r30, -544 | 	lui r12, 779694 | 	lw r9, -536(r30)
	addi r11, r11, 1252 | 	addi r12, r12, 1605 | 	lw r10, 0(r6) | 	or r6, r8, r7
	jal r15, __adddf3
	lw r11, -544(r30) | 	lw r12, 0(r6) | 	addi r8, r30, -552 | 	addi r9, r1, 0
	or r6, r8, r7 | 	addi r10, r3, 0 | 	jal r15, __muldf3
	lui r11, 677228 | 	addi r8, r30, -560 | 	lui r12, 257138 | 	lw r9, -552(r30)
	addi r11, r11, 1844 | 	addi r12, r12, -541 | 	lw r10, 0(r6) | 	or r6, r8, r7
	jal r15, __adddf3
	lw r11, -560(r30) | 	lw r12, 0(r6) | 	addi r8, r30, -568 | 	addi r9, r1, 0
	or r6, r8, r7 | 	addi r10, r3, 0 | 	jal r15, __muldf3
	lui r11, 106522 | 	addi r8, r30, -576 | 	lui r12, 783008 | 	lw r9, -568(r30)
	addi r11, r11, 26 | 	addi r12, r12, 416 | 	lw r10, 0(r6) | 	or r6, r8, r7
	sw r11, -796(r30) | 	jal r15, __adddf3
	lw r11, -576(r30) | 	lw r12, 0(r6) | 	addi r8, r30, -584 | 	addi r9, r1, 0
	or r6, r8, r7 | 	addi r10, r3, 0 | 	jal r15, __muldf3
	lui r11, 69905 | 	addi r8, r30, -592 | 	lui r12, 260113 | 	lw r9, -584(r30)
	addi r11, r11, 273 | 	addi r12, r12, 273 | 	lw r10, 0(r6) | 	or r6, r8, r7
	jal r15, __adddf3
	lw r11, -592(r30) | 	lw r12, 0(r6) | 	addi r8, r30, -600 | 	addi r9, r1, 0
	or r6, r8, r7 | 	addi r10, r3, 0 | 	jal r15, __muldf3
	lui r11, 349525 | 	addi r8, r30, -608 | 	lui r12, 785493 | 	lw r9, -600(r30)
	addi r11, r11, 1365 | 	addi r12, r12, 1365 | 	lw r10, 0(r6) | 	or r6, r8, r7
	sw r11, -800(r30) | 	jal r15, __adddf3
	lw r11, -608(r30) | 	lw r12, 0(r6) | 	addi r8, r30, -616 | 	addi r9, r1, 0
	or r6, r8, r7 | 	addi r10, r3, 0 | 	jal r15, __muldf3
	lui r11, 261888 | 	addi r8, r30, -624 | 	lw r9, -616(r30) | 	lw r10, 0(r6)
	addi r12, r11, 0 | 	addi r11, r5, 0 | 	or r6, r8, r7
	sw r12, -788(r30) | 	jal r15, __adddf3
	lw r11, -624(r30) | 	addi r9, r4, 0 | 	lw r12, 0(r6) | 	addi r8, r30, -632
	addi r10, r2, 0 | 	or r6, r8, r7 | 	jal r15, __muldf3
	lw r11, -792(r30) | 	lui r9, 250542 | 	addi r8, r30, -640 | 	addi r10, r3, 0
	addi r12, r9, 2035 | 	or r4, r8, r7 | 	addi r9, r1, 0 | 	lw r2, 0(r6)
	lw r6, -632(r30) | 	jal r15, __muldf3
	lui r11, 691208 | 	addi r8, r30, -648 | 	lui r12, 776852 | 	lw r10, 0(r4)
	addi r11, r11, -867 | 	or r4, r8, r7 | 	addi r12, r12, -1676 | 	lw r9, -640(r30)
	jal r15, __adddf3
	lw r11, -648(r30) | 	lw r12, 0(r4) | 	addi r8, r30, -656 | 	addi r9, r1, 0
	or r4, r8, r7 | 	addi r10, r3, 0 | 	jal r15, __muldf3
	lui r11, 982926 | 	addi r8, r30, -664 | 	lui r12, 254495 | 	lw r10, 0(r4)
	addi r11, r11, -1896 | 	or r4, r8, r7 | 	lw r9, -656(r30) | 	addi r12, r12, -296
	jal r15, __adddf3
	lw r11, -664(r30) | 	addi r8, r30, -672 | 	lw r12, 0(r4) | 	addi r9, r1, 0
	or r4, r8, r7 | 	addi r10, r3, 0 | 	jal r15, __muldf3
	lui r11, 751498 | 	addi r8, r30, -680 | 	lw r10, 0(r4) | 	lw r9, -672(r30)
	addi r11, r11, -164 | 	or r4, r8, r7 | 	lui r12, 780584
	addi r12, r12, -433 | 	jal r15, __adddf3
	lw r11, -680(r30) | 	addi r8, r30, -688 | 	addi r9, r1, 0 | 	addi r10, r3, 0
	lw r12, 0(r4) | 	or r4, r8, r7 | 	jal r15, __muldf3
	addi r8, r30, -696 | 	lui r11, 257952 | 	lw r10, 0(r4) | 	lw r9, -688(r30)
	or r4, r8, r7 | 	addi r12, r11, 416 | 	lw r11, -796(r30) | 	jal r15, __adddf3
	addi r8, r30, -704 | 	lw r11, -696(r30) | 	addi r9, r1, 0 | 	addi r10, r3, 0
	lw r12, 0(r4) | 	or r4, r8, r7 | 	jal r15, __muldf3
	addi r8, r30, -712 | 	lw r10, 0(r4) | 	lw r9, -704(r30) | 	lui r11, 93207
	or r4, r8, r7 | 	addi r11, r11, -1001 | 	lui r12, 783724
	addi r12, r12, 364 | 	jal r15, __adddf3
	addi r8, r30, -720 | 	addi r9, r1, 0 | 	addi r10, r3, 0 | 	lw r11, -712(r30)
	lw r12, 0(r4) | 	or r4, r8, r7 | 	jal r15, __muldf3
	addi r8, r30, -728 | 	lw r10, 0(r4) | 	lw r9, -720(r30) | 	lui r11, 260693
	or r4, r8, r7 | 	addi r12, r11, 1365 | 	lw r11, -800(r30) | 	jal r15, __adddf3
	addi r8, r30, -736 | 	addi r9, r1, 0 | 	addi r10, r3, 0 | 	lw r12, 0(r4)
	or r4, r8, r7 | 	lw r11, -728(r30) | 	jal r15, __muldf3
	addi r8, r30, -744 | 	lw r10, 0(r4) | 	lw r9, -736(r30) | 	addi r11, r5, 0
	or r4, r8, r7 | 	lw r12, -784(r30) | 	jal r15, __adddf3
	addi r8, r30, -752 | 	addi r9, r1, 0 | 	addi r10, r3, 0 | 	lw r12, 0(r4)
	or r4, r8, r7 | 	lw r11, -744(r30) | 	jal r15, __muldf3
	lw r10, 0(r4) | 	lw r9, -752(r30) | 	addi r8, r30, -760 | 	addi r11, r5, 0
	or r1, r8, r7 | 	lw r12, -788(r30) | 	jal r15, __adddf3
	addi r10, r0, 3 | 	lw r9, -780(r30) | 	lw r12, 0(r1)
	and r10, r9, r10 | 	lw r8, -760(r30)
	beq r10, r5, .LBB29_16
# %bb.17:
	addi r11, r0, 2 | 	lw r9, -772(r30)
	beq r10, r11, .LBB29_20
# %bb.18:
	addi r8, r0, 1 | 	lw r3, -776(r30)
	bne r10, r8, .LBB29_21
# %bb.19:
	lui r8, 524288
	addi r8, r8, 0
	xor r2, r2, r8 | 	jal r0, .LBB29_21
.LBB29_16:
	addi r6, r8, 0 | 	addi r2, r12, 0 | 	lw r9, -772(r30) | 	lw r3, -776(r30)
	jal r0, .LBB29_21
.LBB29_20:
	lui r10, 524288 | 	addi r6, r8, 0 | 	lw r3, -776(r30)
	addi r10, r10, 0
	xor r2, r12, r10
.LBB29_21:
	addi r10, r0, 4 | 	addi r8, r30, -768 | 	addi r11, r6, 0 | 	addi r12, r2, 0
	or r1, r8, r10 | 	addi r10, r3, 0 | 	jal r15, __divdf3
	lw r8, -768(r30) | 	lw r9, 0(r1) | 	jal r15, __truncdfsf2
	addi r24, r8, 0 | 	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end29:
	.size	tanf, .Lfunc_end29-tanf
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
