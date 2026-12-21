	.text
	.file	"softfloat_rt.c"
	.globl	__ashldi3                       # -- Begin function __ashldi3
	.p2align	2
	.type	__ashldi3,@function
__ashldi3:                              # @__ashldi3
# %bb.0:
	win 1
	addi r8, r0, 1 | 	addi r14, r30, 0
	blt r27, r8, .Lsf_BB0_1
# %bb.2:
	addi r8, r0, 0 | 	addi r10, r0, 63
	addi r9, r8, 0 | 	bltu r10, r27, .Lsf_BB0_6
# %bb.3:
	addi r8, r0, 32
	bltu r27, r8, .Lsf_BB0_5
# %bb.4:
	addi r8, r0, -32
	add r8, r27, r8
	sll r9, r25, r8 | 	addi r8, r0, 0 | 	jal r0, .Lsf_BB0_6
.Lsf_BB0_1:
	addi r8, r25, 0 | 	addi r9, r26, 0 | 	jal r0, .Lsf_BB0_6
.Lsf_BB0_5:
	addi r9, r0, -1 | 	addi r10, r0, 31 | 	addi r8, r0, 1
	xor r9, r27, r9 | 	srl r8, r25, r8
	and r9, r9, r10
	srl r8, r8, r9 | 	and r9, r27, r10
	sll r9, r26, r9
	or r9, r9, r8 | 	sll r8, r25, r27
.Lsf_BB0_6:
	sw r8, 0(r24) | 	sw r9, 4(r24)
	win -1
	jalr r0, r15, 0
.Lsf_func_end0:
	.size	__ashldi3, .Lsf_func_end0-__ashldi3
                                        # -- End function
	.globl	__lshrdi3                       # -- Begin function __lshrdi3
	.p2align	2
	.type	__lshrdi3,@function
__lshrdi3:                              # @__lshrdi3
# %bb.0:
	win 1
	addi r8, r0, 1 | 	addi r14, r30, 0
	blt r27, r8, .Lsf_BB1_1
# %bb.2:
	addi r8, r0, 0 | 	addi r10, r0, 63
	addi r9, r8, 0 | 	bltu r10, r27, .Lsf_BB1_6
# %bb.3:
	addi r8, r0, 32
	bltu r27, r8, .Lsf_BB1_5
# %bb.4:
	addi r8, r0, -32 | 	addi r9, r0, 0
	add r8, r27, r8
	srl r8, r26, r8 | 	jal r0, .Lsf_BB1_6
.Lsf_BB1_1:
	addi r8, r25, 0 | 	addi r9, r26, 0 | 	jal r0, .Lsf_BB1_6
.Lsf_BB1_5:
	addi r9, r0, -1 | 	addi r10, r0, 31 | 	addi r8, r0, 1
	xor r9, r27, r9 | 	sll r8, r26, r8
	and r9, r9, r10
	sll r8, r8, r9 | 	and r9, r27, r10
	srl r9, r25, r9
	or r8, r8, r9 | 	srl r9, r26, r27
.Lsf_BB1_6:
	sw r8, 0(r24) | 	sw r9, 4(r24)
	win -1
	jalr r0, r15, 0
.Lsf_func_end1:
	.size	__lshrdi3, .Lsf_func_end1-__lshrdi3
                                        # -- End function
	.globl	__ashrdi3                       # -- Begin function __ashrdi3
	.p2align	2
	.type	__ashrdi3,@function
__ashrdi3:                              # @__ashrdi3
# %bb.0:
	win 1
	addi r8, r0, 1 | 	addi r14, r30, 0
	blt r27, r8, .Lsf_BB2_6
# %bb.1:
	addi r8, r0, 64
	bltu r27, r8, .Lsf_BB2_3
# %bb.2:
	addi r8, r0, 31
	sra r25, r26, r8
	addi r26, r25, 0 | 	jal r0, .Lsf_BB2_6
.Lsf_BB2_3:
	addi r8, r0, 32
	bltu r27, r8, .Lsf_BB2_5
# %bb.4:
	addi r8, r0, -32
	add r8, r27, r8
	sra r25, r26, r8 | 	addi r8, r0, 31
	sra r26, r26, r8 | 	jal r0, .Lsf_BB2_6
.Lsf_BB2_5:
	addi r9, r0, -1 | 	addi r10, r0, 31 | 	addi r8, r0, 1
	xor r9, r27, r9 | 	sll r8, r26, r8 | 	sra r26, r26, r27
	and r9, r9, r10
	sll r8, r8, r9 | 	and r9, r27, r10
	srl r9, r25, r9
	or r25, r8, r9
.Lsf_BB2_6:
	sw r25, 0(r24) | 	sw r26, 4(r24)
	win -1
	jalr r0, r15, 0
.Lsf_func_end2:
	.size	__ashrdi3, .Lsf_func_end2-__ashrdi3
                                        # -- End function
	.globl	__muldi3                        # -- Begin function __muldi3
	.p2align	2
	.type	__muldi3,@function
__muldi3:                               # @__muldi3
# %bb.0:
	win 1
	mulhu r8, r25, r27 | 	addi r14, r30, 0
	mul r9, r25, r28
	add r8, r8, r9 | 	mul r9, r26, r27
	add r8, r8, r9 | 	mul r9, r25, r27
	sw r9, 0(r24) | 	sw r8, 4(r24)
	win -1
	jalr r0, r15, 0
.Lsf_func_end3:
	.size	__muldi3, .Lsf_func_end3-__muldi3
                                        # -- End function
	.globl	__udivmoddi4                    # -- Begin function __udivmoddi4
	.p2align	2
	.type	__udivmoddi4,@function
__udivmoddi4:                           # @__udivmoddi4
# %bb.0:
	win 1
	or r8, r27, r28 | 	addi r9, r0, 0 | 	addi r14, r30, 0
	bne r8, r9, .Lsf_BB4_2
	jal r0, .Lsf_BB4_1
.Lsf_BB4_2:
	sltu r8, r25, r27 | 	sltu r9, r26, r28 | 	pcmp.r p1, r28, r26, eq
	xori r8, r8, 1 | 	xori r9, r9, 1
	psel r8, r8, r9, p1 | 	addi r9, r0, 1
	and r8, r8, r9 | 	addi r9, r0, 0
	bne r8, r9, .Lsf_BB4_4
# %bb.3:
	addi r10, r0, 0
	addi r8, r10, 0 | 	beq r29, r10, .Lsf_BB4_31
	jal r0, .Lsf_BB4_30
.Lsf_BB4_1:
	addi r9, r0, 0 | 	addi r10, r0, -1
	addi r8, r10, 0 | 	beq r29, r9, .Lsf_BB4_31
	jal r0, .Lsf_BB4_30
.Lsf_BB4_4:
	addi r8, r0, 0
	beq r28, r8, .Lsf_BB4_8
# %bb.5:
	addi r8, r0, 0
	blt r28, r8, .Lsf_BB4_12
# %bb.6:                                # %.preheader4
	addi r8, r0, 0 | 	addi r9, r28, 0
.Lsf_BB4_7:                                # =>This Inner Loop Header: Depth=1
	addi r10, r0, 1
	sll r9, r9, r10 | 	add r8, r8, r10 | 	addi r10, r0, -1
	blt r10, r9, .Lsf_BB4_7
	jal r0, .Lsf_BB4_12
.Lsf_BB4_8:
	addi r9, r0, 0 | 	addi r8, r0, 64
	beq r27, r9, .Lsf_BB4_12
# %bb.9:
	addi r9, r0, 0 | 	addi r8, r0, 32
	blt r27, r9, .Lsf_BB4_12
# %bb.10:                               # %.preheader3
	addi r8, r0, 32 | 	addi r9, r27, 0
.Lsf_BB4_11:                               # =>This Inner Loop Header: Depth=1
	addi r10, r0, 1
	sll r9, r9, r10 | 	add r8, r8, r10 | 	addi r10, r0, -1
	blt r10, r9, .Lsf_BB4_11
.Lsf_BB4_12:
	addi r9, r0, 0
	beq r26, r9, .Lsf_BB4_16
# %bb.13:
	addi r9, r0, 0
	blt r26, r9, .Lsf_BB4_20
# %bb.14:                               # %.preheader1
	addi r9, r0, 0 | 	addi r10, r26, 0
.Lsf_BB4_15:                               # =>This Inner Loop Header: Depth=1
	addi r11, r0, 1
	sll r10, r10, r11 | 	add r9, r9, r11 | 	addi r11, r0, -1
	blt r11, r10, .Lsf_BB4_15
	jal r0, .Lsf_BB4_20
.Lsf_BB4_16:
	addi r10, r0, 0 | 	addi r9, r0, 64
	beq r25, r10, .Lsf_BB4_20
# %bb.17:
	addi r10, r0, 0 | 	addi r9, r0, 32
	blt r25, r10, .Lsf_BB4_20
# %bb.18:                               # %.preheader
	addi r9, r0, 32 | 	addi r10, r25, 0
.Lsf_BB4_19:                               # =>This Inner Loop Header: Depth=1
	addi r11, r0, 1
	sll r10, r10, r11 | 	add r9, r9, r11 | 	addi r11, r0, -1
	blt r11, r10, .Lsf_BB4_19
.Lsf_BB4_20:
	sub r13, r8, r9 | 	addi r10, r0, 1
	blt r13, r10, .Lsf_BB4_27
# %bb.21:
	addi r11, r0, 0 | 	addi r10, r0, 63
	addi r12, r11, 0 | 	bltu r10, r13, .Lsf_BB4_25
# %bb.22:
	addi r10, r0, 32
	bltu r13, r10, .Lsf_BB4_24
# %bb.23:
	addi r10, r0, -32 | 	addi r11, r0, 0
	add r10, r13, r10
	sll r12, r27, r10 | 	jal r0, .Lsf_BB4_25
.Lsf_BB4_27:
	addi r10, r0, 0 | 	addi r11, r27, 0 | 	addi r12, r28, 0
	blt r13, r10, .Lsf_BB4_28
	jal r0, .Lsf_BB4_25
.Lsf_BB4_28:
	addi r8, r10, 0
.Lsf_BB4_29:
	addi r9, r0, 0
	beq r29, r9, .Lsf_BB4_31
.Lsf_BB4_30:
	sw r25, 0(r29) | 	sw r26, 4(r29)
.Lsf_BB4_31:
	sw r10, 0(r24) | 	sw r8, 4(r24)
	win -1
	jalr r0, r15, 0
.Lsf_BB4_24:
	addi r11, r0, -1 | 	addi r12, r0, 31 | 	addi r10, r0, 1
	xor r11, r13, r11 | 	srl r10, r27, r10
	and r11, r11, r12
	srl r10, r10, r11 | 	and r11, r13, r12
	sll r11, r28, r11
	or r12, r11, r10 | 	sll r11, r27, r13
.Lsf_BB4_25:
	addi r10, r0, -1
	xor r8, r8, r10 | 	addi r10, r0, 0
	add r9, r8, r9 | 	addi r8, r10, 0
.Lsf_BB4_26:                               # =>This Inner Loop Header: Depth=1
	addi r13, r0, 31 | 	sltu r18, r26, r12 | 	pcmp.r p1, r26, r12, eq | 	addi r17, r0, 1
	srl r16, r10, r13 | 	xori r18, r18, 1 | 	sll r13, r12, r13 | 	add r9, r9, r17
	sll r8, r8, r17 | 	sll r10, r10, r17
	or r8, r8, r16 | 	sltu r16, r25, r11
	xori r16, r16, 1
	psel r16, r16, r18, p1 | 	addi r18, r0, 0
	pcmp.r p1, r16, r18, ne | 	or r10, r10, r16
	psel r19, r12, r18, p1 | 	pcmp.r p1, r16, r18, ne | 	srl r12, r12, r17
	psel r20, r11, r18, p1 | 	sub r19, r26, r19 | 	srl r11, r11, r17
	sltu r21, r25, r20 | 	sub r25, r25, r20 | 	or r11, r11, r13 | 	sub r13, r9, r18
	sltiu r13, r13, 1 | 	sub r26, r19, r21
	bne r13, r17, .Lsf_BB4_26
	jal r0, .Lsf_BB4_29
.Lsf_func_end4:
	.size	__udivmoddi4, .Lsf_func_end4-__udivmoddi4
                                        # -- End function
	.p2align	2                               # -- Begin function sf_c_clz64
	.type	sf_c_clz64,@function
sf_c_clz64:                                # @sf_c_clz64
# %bb.0:
	win 1
	addi r9, r0, 0 | 	addi r14, r30, 0 | 	addi r8, r24, 0
	beq r25, r9, .Lsf_BB5_4
# %bb.1:
	addi r24, r0, 0
	blt r25, r24, .Lsf_BB5_8
# %bb.2:                                # %.preheader1
	addi r24, r0, 0
.Lsf_BB5_3:                                # =>This Inner Loop Header: Depth=1
	addi r8, r0, 1
	sll r25, r25, r8 | 	add r24, r24, r8 | 	addi r8, r0, -1
	blt r8, r25, .Lsf_BB5_3
	jal r0, .Lsf_BB5_8
.Lsf_BB5_4:
	addi r9, r0, 0 | 	addi r24, r0, 64
	beq r8, r9, .Lsf_BB5_8
# %bb.5:
	addi r9, r0, 0 | 	addi r24, r0, 32
	blt r8, r9, .Lsf_BB5_8
# %bb.6:                                # %.preheader
	addi r24, r0, 32
.Lsf_BB5_7:                                # =>This Inner Loop Header: Depth=1
	addi r9, r0, 1
	sll r8, r8, r9 | 	add r24, r24, r9 | 	addi r9, r0, -1
	blt r9, r8, .Lsf_BB5_7
.Lsf_BB5_8:
	win -1
	jalr r0, r15, 0
.Lsf_func_end5:
	.size	sf_c_clz64, .Lsf_func_end5-sf_c_clz64
                                        # -- End function
	.globl	__udivdi3                       # -- Begin function __udivdi3
	.p2align	2
	.type	__udivdi3,@function
__udivdi3:                              # @__udivdi3
# %bb.0:
	win 1
	addi r9, r0, 4 | 	addi r8, r30, -16 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	or r2, r8, r9 | 	addi r9, r25, 0 | 	addi r1, r24, 0 | 	addi r14, r30, -16
	addi r13, r0, 0 | 	addi r12, r28, 0 | 	addi r11, r27, 0 | 	addi r10, r26, 0
	jal r15, __udivmoddi4
	lw r8, 0(r2) | 	lw r9, -16(r30)
	sw r9, 0(r1) | 	sw r8, 4(r1)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end6:
	.size	__udivdi3, .Lsf_func_end6-__udivdi3
                                        # -- End function
	.globl	__umoddi3                       # -- Begin function __umoddi3
	.p2align	2
	.type	__umoddi3,@function
__umoddi3:                              # @__umoddi3
# %bb.0:
	win 1
	addi r8, r0, 4 | 	addi r13, r30, -16 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	or r2, r13, r8 | 	addi r8, r0, 0 | 	addi r9, r25, 0 | 	addi r1, r24, 0
	sw r8, 0(r2) | 	addi r14, r30, -32 | 	addi r12, r28, 0 | 	addi r11, r27, 0
	sw r8, -16(r30) | 	addi r8, r30, -24 | 	addi r10, r26, 0 | 	jal r15, __udivmoddi4
	lw r8, 0(r2) | 	lw r9, -16(r30)
	sw r8, 4(r1) | 	sw r9, 0(r1)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end7:
	.size	__umoddi3, .Lsf_func_end7-__umoddi3
                                        # -- End function
	.globl	__divdi3                        # -- Begin function __divdi3
	.p2align	2
	.type	__divdi3,@function
__divdi3:                               # @__divdi3
# %bb.0:
	win 1
	addi r13, r0, 4 | 	sw r1, -4(r30) | 	sw r2, -8(r30) | 	addi r2, r0, 0
	sub r8, r2, r25 | 	pcmp.r p1, r26, r2, lt | 	sw r3, -12(r30) | 	sw r4, -16(r30) | 	xor r3, r28, r26
	psel r9, r8, r25, p1 | 	sub r8, r25, r2 | 	pcmp.r p1, r26, r2, lt | 	addi r1, r24, 0 | 	addi r14, r30, -32
	sltu r8, r0, r8
	add r8, r26, r8
	sub r8, r2, r8
	psel r10, r8, r26, p1 | 	sub r8, r2, r27 | 	pcmp.r p1, r28, r2, lt
	psel r11, r8, r27, p1 | 	sub r8, r27, r2 | 	pcmp.r p1, r28, r2, lt
	sltu r8, r0, r8
	add r8, r28, r8
	sub r8, r2, r8
	psel r12, r8, r28, p1 | 	addi r8, r30, -24
	or r4, r8, r13 | 	addi r13, r2, 0 | 	jal r15, __udivmoddi4
	lw r9, -24(r30) | 	lw r8, 0(r4) | 	pcmp.r p1, r3, r2, lt
	sub r10, r9, r2 | 	sub r11, r2, r9
	sltu r10, r0, r10
	add r10, r8, r10
	sub r10, r2, r10
	psel r8, r10, r8, p1 | 	pcmp.r p1, r3, r2, lt
	psel r9, r11, r9, p1 | 	sw r8, 4(r1)
	sw r9, 0(r1)
	lw r4, -16(r30) | 	lw r3, -12(r30)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end8:
	.size	__divdi3, .Lsf_func_end8-__divdi3
                                        # -- End function
	.globl	__moddi3                        # -- Begin function __moddi3
	.p2align	2
	.type	__moddi3,@function
__moddi3:                               # @__moddi3
# %bb.0:
	win 1
	addi r8, r0, 4 | 	addi r13, r30, -24 | 	sw r1, -4(r30) | 	addi r1, r26, 0
	sw r2, -8(r30) | 	sw r3, -12(r30) | 	or r3, r13, r8 | 	addi r2, r24, 0
	sw r4, -16(r30) | 	addi r4, r0, 0 | 	addi r14, r30, -32
	sub r8, r4, r25 | 	sw r4, 0(r3) | 	pcmp.r p1, r1, r4, lt
	sw r4, -24(r30) | 	psel r9, r8, r25, p1 | 	sub r8, r25, r4 | 	pcmp.r p1, r1, r4, lt
	sltu r8, r0, r8
	add r8, r1, r8
	sub r8, r4, r8
	psel r10, r8, r1, p1 | 	sub r8, r4, r27 | 	pcmp.r p1, r28, r4, lt
	psel r11, r8, r27, p1 | 	sub r8, r27, r4 | 	pcmp.r p1, r28, r4, lt
	sltu r8, r0, r8
	add r8, r28, r8
	sub r8, r4, r8
	psel r12, r8, r28, p1 | 	addi r8, r30, -32 | 	jal r15, __udivmoddi4
	lw r9, -24(r30) | 	lw r8, 0(r3) | 	pcmp.r p1, r1, r4, lt
	sub r10, r9, r4 | 	sub r11, r4, r9
	sltu r10, r0, r10
	add r10, r8, r10
	sub r10, r4, r10
	psel r8, r10, r8, p1 | 	pcmp.r p1, r1, r4, lt
	psel r9, r11, r9, p1 | 	sw r8, 4(r2)
	sw r9, 0(r2)
	lw r4, -16(r30) | 	lw r3, -12(r30)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end9:
	.size	__moddi3, .Lsf_func_end9-__moddi3
                                        # -- End function
	.globl	__eqsf2                         # -- Begin function __eqsf2
	.p2align	2
	.type	__eqsf2,@function
__eqsf2:                                # @__eqsf2
# %bb.0:
	win 1
	addi r8, r24, 0 | 	sw r1, -4(r30) | 	addi r1, r0, 0 | 	auipc_hi r12, sf_FMT32
	addi r9, r1, 0 | 	addi r14, r30, -16 | 	addi_lo r12, r12, sf_FMT32 | 	addi r13, r30, -8
	addi r10, r25, 0 | 	addi r11, r1, 0 | 	jal r15, sf_fp_cmp_bits
	lw r9, -8(r30)
	or r8, r9, r8
	sub r8, r8, r1 | 	lw r1, -4(r30)
	sltu r24, r0, r8
	win -1
	jalr r0, r15, 0
.Lsf_func_end10:
	.size	__eqsf2, .Lsf_func_end10-__eqsf2
                                        # -- End function
	.globl	__nesf2                         # -- Begin function __nesf2
	.p2align	2
	.type	__nesf2,@function
__nesf2:                                # @__nesf2
# %bb.0:
	win 1
	addi r8, r24, 0 | 	sw r1, -4(r30) | 	addi r1, r0, 0 | 	auipc_hi r12, sf_FMT32
	addi r9, r1, 0 | 	addi r14, r30, -16 | 	addi_lo r12, r12, sf_FMT32 | 	addi r13, r30, -8
	addi r10, r25, 0 | 	addi r11, r1, 0 | 	jal r15, sf_fp_cmp_bits
	lw r9, -8(r30)
	or r8, r9, r8
	sub r8, r8, r1 | 	lw r1, -4(r30)
	sltu r24, r0, r8
	win -1
	jalr r0, r15, 0
.Lsf_func_end11:
	.size	__nesf2, .Lsf_func_end11-__nesf2
                                        # -- End function
	.globl	__ltsf2                         # -- Begin function __ltsf2
	.p2align	2
	.type	__ltsf2,@function
__ltsf2:                                # @__ltsf2
# %bb.0:
	win 1
	addi r10, r25, 0 | 	sw r1, -4(r30) | 	addi r1, r0, 0 | 	auipc_hi r12, sf_FMT32
	addi r9, r1, 0 | 	addi r8, r24, 0 | 	addi r14, r30, -16 | 	addi_lo r12, r12, sf_FMT32
	addi r13, r30, -8 | 	addi r11, r1, 0 | 	jal r15, sf_fp_cmp_bits
	lw r9, -8(r30) | 	addi r10, r0, 1
	pcmp.r p1, r9, r1, eq | 	lw r1, -4(r30)
	psel r24, r8, r10, p1
	win -1
	jalr r0, r15, 0
.Lsf_func_end12:
	.size	__ltsf2, .Lsf_func_end12-__ltsf2
                                        # -- End function
	.globl	__lesf2                         # -- Begin function __lesf2
	.p2align	2
	.type	__lesf2,@function
__lesf2:                                # @__lesf2
# %bb.0:
	win 1
	addi r10, r25, 0 | 	sw r1, -4(r30) | 	addi r1, r0, 0 | 	auipc_hi r12, sf_FMT32
	addi r9, r1, 0 | 	addi r8, r24, 0 | 	addi r14, r30, -16 | 	addi_lo r12, r12, sf_FMT32
	addi r13, r30, -8 | 	addi r11, r1, 0 | 	jal r15, sf_fp_cmp_bits
	lw r9, -8(r30) | 	addi r10, r0, 1
	pcmp.r p1, r9, r1, eq | 	lw r1, -4(r30)
	psel r24, r8, r10, p1
	win -1
	jalr r0, r15, 0
.Lsf_func_end13:
	.size	__lesf2, .Lsf_func_end13-__lesf2
                                        # -- End function
	.globl	__gtsf2                         # -- Begin function __gtsf2
	.p2align	2
	.type	__gtsf2,@function
__gtsf2:                                # @__gtsf2
# %bb.0:
	win 1
	addi r10, r25, 0 | 	sw r1, -4(r30) | 	addi r1, r0, 0 | 	auipc_hi r12, sf_FMT32
	addi r9, r1, 0 | 	addi r8, r24, 0 | 	addi r14, r30, -16 | 	addi_lo r12, r12, sf_FMT32
	addi r13, r30, -8 | 	addi r11, r1, 0 | 	jal r15, sf_fp_cmp_bits
	lw r9, -8(r30) | 	addi r10, r0, -1
	pcmp.r p1, r9, r1, eq | 	lw r1, -4(r30)
	psel r24, r8, r10, p1
	win -1
	jalr r0, r15, 0
.Lsf_func_end14:
	.size	__gtsf2, .Lsf_func_end14-__gtsf2
                                        # -- End function
	.globl	__gesf2                         # -- Begin function __gesf2
	.p2align	2
	.type	__gesf2,@function
__gesf2:                                # @__gesf2
# %bb.0:
	win 1
	addi r10, r25, 0 | 	sw r1, -4(r30) | 	addi r1, r0, 0 | 	auipc_hi r12, sf_FMT32
	addi r9, r1, 0 | 	addi r8, r24, 0 | 	addi r14, r30, -16 | 	addi_lo r12, r12, sf_FMT32
	addi r13, r30, -8 | 	addi r11, r1, 0 | 	jal r15, sf_fp_cmp_bits
	lw r9, -8(r30) | 	addi r10, r0, -1
	pcmp.r p1, r9, r1, eq | 	lw r1, -4(r30)
	psel r24, r8, r10, p1
	win -1
	jalr r0, r15, 0
.Lsf_func_end15:
	.size	__gesf2, .Lsf_func_end15-__gesf2
                                        # -- End function
	.globl	__unordsf2                      # -- Begin function __unordsf2
	.p2align	2
	.type	__unordsf2,@function
__unordsf2:                             # @__unordsf2
# %bb.0:
	win 1
	auipc_hi r12, sf_FMT32 | 	addi r9, r0, 0 | 	addi r14, r30, -16 | 	addi r13, r30, -4
	addi_lo r12, r12, sf_FMT32 | 	addi r10, r25, 0 | 	addi r8, r24, 0 | 	addi r11, r9, 0
	jal r15, sf_fp_cmp_bits
	lw r24, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end16:
	.size	__unordsf2, .Lsf_func_end16-__unordsf2
                                        # -- End function
	.globl	__eqdf2                         # -- Begin function __eqdf2
	.p2align	2
	.type	__eqdf2,@function
__eqdf2:                                # @__eqdf2
# %bb.0:
	win 1
	addi r9, r25, 0 | 	addi r8, r24, 0 | 	auipc_hi r12, sf_FMT64 | 	addi r14, r30, -16
	addi_lo r12, r12, sf_FMT64 | 	addi r13, r30, -4 | 	addi r11, r27, 0 | 	addi r10, r26, 0
	jal r15, sf_fp_cmp_bits
	lw r9, -4(r30)
	or r8, r9, r8 | 	addi r9, r0, 0
	sub r8, r8, r9
	sltu r24, r0, r8
	win -1
	jalr r0, r15, 0
.Lsf_func_end17:
	.size	__eqdf2, .Lsf_func_end17-__eqdf2
                                        # -- End function
	.globl	__nedf2                         # -- Begin function __nedf2
	.p2align	2
	.type	__nedf2,@function
__nedf2:                                # @__nedf2
# %bb.0:
	win 1
	addi r9, r25, 0 | 	addi r8, r24, 0 | 	auipc_hi r12, sf_FMT64 | 	addi r14, r30, -16
	addi_lo r12, r12, sf_FMT64 | 	addi r13, r30, -4 | 	addi r11, r27, 0 | 	addi r10, r26, 0
	jal r15, sf_fp_cmp_bits
	lw r9, -4(r30)
	or r8, r9, r8 | 	addi r9, r0, 0
	sub r8, r8, r9
	sltu r24, r0, r8
	win -1
	jalr r0, r15, 0
.Lsf_func_end18:
	.size	__nedf2, .Lsf_func_end18-__nedf2
                                        # -- End function
	.globl	__ltdf2                         # -- Begin function __ltdf2
	.p2align	2
	.type	__ltdf2,@function
__ltdf2:                                # @__ltdf2
# %bb.0:
	win 1
	addi r11, r27, 0 | 	addi r9, r25, 0 | 	addi r10, r26, 0 | 	auipc_hi r12, sf_FMT64
	addi r8, r24, 0 | 	addi r14, r30, -16 | 	addi_lo r12, r12, sf_FMT64 | 	addi r13, r30, -4
	jal r15, sf_fp_cmp_bits
	lw r9, -4(r30) | 	addi r11, r0, 0 | 	addi r10, r0, 1
	pcmp.r p1, r9, r11, eq
	psel r24, r8, r10, p1
	win -1
	jalr r0, r15, 0
.Lsf_func_end19:
	.size	__ltdf2, .Lsf_func_end19-__ltdf2
                                        # -- End function
	.globl	__ledf2                         # -- Begin function __ledf2
	.p2align	2
	.type	__ledf2,@function
__ledf2:                                # @__ledf2
# %bb.0:
	win 1
	addi r11, r27, 0 | 	addi r9, r25, 0 | 	addi r10, r26, 0 | 	auipc_hi r12, sf_FMT64
	addi r8, r24, 0 | 	addi r14, r30, -16 | 	addi_lo r12, r12, sf_FMT64 | 	addi r13, r30, -4
	jal r15, sf_fp_cmp_bits
	lw r9, -4(r30) | 	addi r11, r0, 0 | 	addi r10, r0, 1
	pcmp.r p1, r9, r11, eq
	psel r24, r8, r10, p1
	win -1
	jalr r0, r15, 0
.Lsf_func_end20:
	.size	__ledf2, .Lsf_func_end20-__ledf2
                                        # -- End function
	.globl	__gtdf2                         # -- Begin function __gtdf2
	.p2align	2
	.type	__gtdf2,@function
__gtdf2:                                # @__gtdf2
# %bb.0:
	win 1
	addi r11, r27, 0 | 	addi r9, r25, 0 | 	addi r10, r26, 0 | 	auipc_hi r12, sf_FMT64
	addi r8, r24, 0 | 	addi r14, r30, -16 | 	addi_lo r12, r12, sf_FMT64 | 	addi r13, r30, -4
	jal r15, sf_fp_cmp_bits
	lw r9, -4(r30) | 	addi r11, r0, 0 | 	addi r10, r0, -1
	pcmp.r p1, r9, r11, eq
	psel r24, r8, r10, p1
	win -1
	jalr r0, r15, 0
.Lsf_func_end21:
	.size	__gtdf2, .Lsf_func_end21-__gtdf2
                                        # -- End function
	.globl	__gedf2                         # -- Begin function __gedf2
	.p2align	2
	.type	__gedf2,@function
__gedf2:                                # @__gedf2
# %bb.0:
	win 1
	addi r11, r27, 0 | 	addi r9, r25, 0 | 	addi r10, r26, 0 | 	auipc_hi r12, sf_FMT64
	addi r8, r24, 0 | 	addi r14, r30, -16 | 	addi_lo r12, r12, sf_FMT64 | 	addi r13, r30, -4
	jal r15, sf_fp_cmp_bits
	lw r9, -4(r30) | 	addi r11, r0, 0 | 	addi r10, r0, -1
	pcmp.r p1, r9, r11, eq
	psel r24, r8, r10, p1
	win -1
	jalr r0, r15, 0
.Lsf_func_end22:
	.size	__gedf2, .Lsf_func_end22-__gedf2
                                        # -- End function
	.globl	__unorddf2                      # -- Begin function __unorddf2
	.p2align	2
	.type	__unorddf2,@function
__unorddf2:                             # @__unorddf2
# %bb.0:
	win 1
	auipc_hi r12, sf_FMT64 | 	addi r14, r30, -16 | 	addi r13, r30, -4 | 	addi r11, r27, 0
	addi_lo r12, r12, sf_FMT64 | 	addi r10, r26, 0 | 	addi r9, r25, 0 | 	addi r8, r24, 0
	jal r15, sf_fp_cmp_bits
	lw r24, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end23:
	.size	__unorddf2, .Lsf_func_end23-__unorddf2
                                        # -- End function
	.globl	__addsf3                        # -- Begin function __addsf3
	.p2align	2
	.type	__addsf3,@function
__addsf3:                               # @__addsf3
# %bb.0:
	win 1
	auipc_hi r13, sf_FMT32 | 	addi r10, r0, 0 | 	addi r14, r30, -16 | 	addi r8, r30, -8
	addi_lo r13, r13, sf_FMT32 | 	addi r11, r25, 0 | 	addi r9, r24, 0 | 	addi r12, r10, 0
	jal r15, sf_fp_add_bits
	lw r24, -8(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end24:
	.size	__addsf3, .Lsf_func_end24-__addsf3
                                        # -- End function
	.p2align	2                               # -- Begin function sf_fp_add_bits
	.type	sf_fp_add_bits,@function
sf_fp_add_bits:                            # @sf_fp_add_bits
# %bb.0:
	win 1
	sw r1, -4(r30) | 	sw r2, -8(r30) | 	addi r2, r29, 0 | 	addi r14, r30, -176
	sw r3, -12(r30) | 	addi r3, r28, 0 | 	sw r4, -16(r30) | 	addi r4, r27, 0
	sw r5, -20(r30) | 	addi r5, r26, 0 | 	sw r6, -24(r30) | 	addi r6, r25, 0
	addi r8, r6, 0 | 	addi r9, r5, 0 | 	sw r7, -28(r30) | 	addi r7, r30, -56
	addi r10, r2, 0 | 	addi r11, r7, 0 | 	addi r1, r24, 0 | 	jal r15, sf_fp_unpack
	addi r8, r4, 0 | 	addi r9, r3, 0 | 	addi r11, r30, -80 | 	addi r10, r2, 0
	jal r15, sf_fp_unpack
	addi r8, r0, 4
	or r8, r7, r8
	lw r9, 0(r8) | 	addi r8, r0, 3
	bne r9, r8, .Lsf_BB25_3
# %bb.1:
	lw r8, 0(r2) | 	addi r9, r0, -1 | 	addi r10, r0, 0
	add r11, r8, r9 | 	addi r9, r0, 4 | 	addi r8, r30, -160
	or r2, r8, r9 | 	addi r9, r0, 1 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -160(r30)
.Lsf_BB25_2:
	or r10, r8, r5 | 	or r8, r9, r6 | 	jal r0, .Lsf_BB25_39
.Lsf_BB25_3:
	addi r8, r0, 4 | 	addi r10, r30, -80
	or r8, r10, r8
	lw r11, 0(r8) | 	addi r8, r0, 3
	bne r11, r8, .Lsf_BB25_5
# %bb.4:
	lw r8, 0(r2) | 	addi r9, r0, -1 | 	addi r10, r0, 0
	add r11, r8, r9 | 	addi r9, r0, 4 | 	addi r8, r30, -152
	or r2, r8, r9 | 	addi r9, r0, 1 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -152(r30)
	or r10, r8, r3 | 	or r8, r9, r4 | 	jal r0, .Lsf_BB25_39
.Lsf_BB25_5:
	addi r8, r0, 2
	beq r9, r8, .Lsf_BB25_12
# %bb.6:
	addi r8, r0, 2
	bne r11, r8, .Lsf_BB25_7
	jal r0, .Lsf_BB25_12
.Lsf_BB25_7:
	or r8, r11, r9 | 	addi r10, r0, 0
	bne r8, r10, .Lsf_BB25_8
	jal r0, .Lsf_BB25_17
.Lsf_BB25_8:
	addi r12, r0, 0
	pcmp.r p1, r9, r12, eq
	psel r8, r4, r6, p1 | 	pcmp.r p1, r9, r12, eq
	psel r10, r3, r5, p1 | 	beq r9, r12, .Lsf_BB25_39
# %bb.9:
	addi r9, r0, 0
	beq r11, r9, .Lsf_BB25_39
# %bb.10:
	lw r16, -48(r30) | 	lw r9, -72(r30) | 	addi r4, r30, -80 | 	addi r5, r30, -56
	blt r16, r9, .Lsf_BB25_11
	jal r0, .Lsf_BB25_18
.Lsf_BB25_11:
	addi r8, r16, 0 | 	addi r16, r9, 0 | 	jal r0, .Lsf_BB25_22
.Lsf_BB25_12:
	addi r12, r0, 2 | 	lw r8, -56(r30) | 	lw r10, -80(r30)
	bne r9, r12, .Lsf_BB25_16
# %bb.13:
	addi r12, r0, 2
	bne r11, r12, .Lsf_BB25_16
# %bb.14:
	beq r8, r10, .Lsf_BB25_16
# %bb.15:
	addi r8, r30, -136 | 	lw r9, 12(r2) | 	lw r2, 0(r2) | 	addi r4, r0, 4
	addi r3, r0, 0 | 	or r5, r8, r4 | 	addi r11, r2, 0
	addi r10, r3, 0 | 	jal r15, __ashldi3
	addi r8, r0, -1 | 	addi r9, r0, 1 | 	lw r5, 0(r5) | 	lw r6, -136(r30)
	add r11, r2, r8 | 	addi r8, r30, -144 | 	addi r10, r3, 0
	or r2, r8, r4 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -144(r30) | 	jal r0, .Lsf_BB25_2
.Lsf_BB25_16:
	addi r11, r0, 2 | 	addi r5, r0, 4 | 	addi r4, r0, 0 | 	lw r3, 0(r2)
	pcmp.r p1, r9, r11, eq
	psel r9, r8, r10, p1 | 	lw r8, 4(r2) | 	addi r10, r4, 0
	add r11, r8, r3 | 	addi r8, r30, -120
	or r6, r8, r5 | 	jal r15, __ashldi3
	addi r8, r30, -128 | 	lw r9, 12(r2) | 	lw r6, 0(r6) | 	addi r10, r4, 0
	or r2, r8, r5 | 	lw r7, -120(r30) | 	addi r11, r3, 0 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -128(r30)
	or r10, r6, r8 | 	or r8, r7, r9 | 	jal r0, .Lsf_BB25_39
.Lsf_BB25_17:
	lw r8, -56(r30) | 	lw r9, -80(r30) | 	addi r12, r0, 4 | 	addi r10, r0, 0
	pcmp.r p1, r8, r9, eq | 	lw r11, 4(r2)
	psel r9, r8, r10, p1 | 	lw r8, 0(r2)
	add r11, r11, r8 | 	addi r8, r30, -112
	or r2, r8, r12 | 	jal r15, __ashldi3
	lw r10, 0(r2) | 	lw r8, -112(r30) | 	jal r0, .Lsf_BB25_39
.Lsf_BB25_18:
	bne r16, r9, .Lsf_BB25_21
# %bb.19:
	lw r8, -40(r30) | 	lw r10, -36(r30) | 	addi r4, r30, -80 | 	addi r5, r30, -56
	lw r11, -64(r30) | 	lw r12, -60(r30)
	sltu r13, r10, r12 | 	sltu r8, r8, r11 | 	pcmp.r p1, r10, r12, eq | 	addi r10, r0, 1
	psel r8, r8, r13, p1
	and r8, r8, r10 | 	addi r10, r0, 0
	bne r8, r10, .Lsf_BB25_20
	jal r0, .Lsf_BB25_21
.Lsf_BB25_20:
	addi r8, r16, 0 | 	jal r0, .Lsf_BB25_22
.Lsf_BB25_21:
	addi r4, r30, -56 | 	addi r5, r30, -80 | 	addi r8, r9, 0
.Lsf_BB25_22:
	lw r9, 20(r4) | 	lw r10, 16(r4) | 	addi r11, r0, 24 | 	addi r12, r0, 8
	srl r11, r10, r11 | 	sll r9, r9, r12 | 	sll r7, r10, r12 | 	sw r16, -164(r30)
	or r6, r9, r11 | 	bne r16, r8, .Lsf_BB25_24
# %bb.23:
	lw r8, 20(r5) | 	lw r9, 16(r5) | 	addi r10, r0, 24 | 	addi r11, r0, 8
	srl r10, r9, r10 | 	sll r8, r8, r11 | 	sll r3, r9, r11
	or r8, r8, r10 | 	jal r0, .Lsf_BB25_25
.Lsf_BB25_24:
	addi r12, r0, 8 | 	lw r9, 16(r5) | 	addi r10, r0, 24 | 	sub r11, r16, r8
	lw r8, 20(r5) | 	srl r10, r9, r10 | 	sll r9, r9, r12
	sll r8, r8, r12 | 	addi r12, r0, 4
	or r10, r8, r10 | 	addi r8, r30, -88
	or r3, r8, r12 | 	jal r15, sf_c_shr_jam
	lw r8, 0(r3) | 	lw r3, -88(r30)
.Lsf_BB25_25:
	lw r4, 0(r4) | 	lw r9, 0(r5)
	bne r4, r9, .Lsf_BB25_28
# %bb.26:
	add r5, r3, r7 | 	add r8, r8, r6
	sltu r9, r5, r3
	add r6, r8, r9 | 	lw r8, 16(r2) | 	addi r9, r0, 8
	add r11, r8, r9 | 	addi r9, r0, 4 | 	addi r8, r30, -96 | 	addi r10, r6, 0
	or r7, r8, r9 | 	addi r9, r5, 0 | 	jal r15, __lshrdi3
	lw r8, 0(r7) | 	lw r9, -96(r30)
	or r8, r9, r8 | 	addi r9, r0, 0
	beq r8, r9, .Lsf_BB25_33
# %bb.27:
	addi r10, r0, 31 | 	addi r8, r0, 1
	sll r10, r6, r10 | 	srl r9, r5, r8 | 	srl r6, r6, r8
	or r9, r9, r10 | 	and r10, r3, r8
	or r5, r9, r10 | 	lw r10, -164(r30)
	add r10, r10, r8 | 	jal r0, .Lsf_BB25_38
.Lsf_BB25_28:
	sltu r9, r7, r3 | 	sub r8, r6, r8 | 	sub r5, r7, r3
	sub r6, r8, r9 | 	addi r8, r0, 0
	or r9, r5, r6
	beq r9, r8, .Lsf_BB25_34
# %bb.29:
	addi r9, r6, 0 | 	addi r8, r5, 0 | 	jal r15, sf_c_clz64
	lw r9, 16(r2)
	add r11, r9, r8 | 	addi r8, r0, -56 | 	addi r9, r0, 1
	add r8, r11, r8
	blt r8, r9, .Lsf_BB25_33
# %bb.30:
	addi r9, r0, 0 | 	addi r12, r0, 63 | 	lw r10, -164(r30)
	addi r13, r9, 0 | 	bltu r12, r8, .Lsf_BB25_37
# %bb.31:
	addi r9, r0, 32
	bltu r8, r9, .Lsf_BB25_36
# %bb.32:
	addi r9, r0, -88
	add r9, r11, r9
	sll r13, r5, r9 | 	addi r9, r0, 0 | 	jal r0, .Lsf_BB25_37
.Lsf_BB25_33:
	lw r10, -164(r30) | 	jal r0, .Lsf_BB25_38
.Lsf_BB25_34:
	addi r10, r8, 0 | 	jal r0, .Lsf_BB25_39
.Lsf_BB25_36:
	addi r11, r0, -1 | 	addi r9, r0, 1
	xor r12, r8, r11 | 	addi r11, r0, 31 | 	srl r9, r5, r9
	and r12, r12, r11 | 	and r11, r8, r11
	srl r9, r9, r12 | 	sll r11, r6, r11
	or r13, r11, r9 | 	sll r9, r5, r8
.Lsf_BB25_37:
	sub r10, r10, r8 | 	addi r5, r9, 0 | 	addi r6, r13, 0
.Lsf_BB25_38:
	addi r9, r0, 4 | 	addi r8, r30, -104 | 	addi r11, r5, 0 | 	addi r12, r6, 0
	or r3, r8, r9 | 	addi r9, r4, 0 | 	addi r13, r2, 0 | 	jal r15, sf_fp_pack
	lw r10, 0(r3) | 	lw r8, -104(r30)
.Lsf_BB25_39:
	sw r10, 4(r1) | 	sw r8, 0(r1)
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end25:
	.size	sf_fp_add_bits, .Lsf_func_end25-sf_fp_add_bits
                                        # -- End function
	.globl	__subsf3                        # -- Begin function __subsf3
	.p2align	2
	.type	__subsf3,@function
__subsf3:                               # @__subsf3
# %bb.0:
	win 1
	lui r8, 524288 | 	auipc_hi r13, sf_FMT32 | 	addi r10, r0, 0 | 	addi r14, r30, -16
	addi r8, r8, 0 | 	addi_lo r13, r13, sf_FMT32 | 	addi r9, r24, 0 | 	addi r12, r10, 0
	xor r11, r25, r8 | 	addi r8, r30, -8 | 	jal r15, sf_fp_add_bits
	lw r24, -8(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end26:
	.size	__subsf3, .Lsf_func_end26-__subsf3
                                        # -- End function
	.globl	__mulsf3                        # -- Begin function __mulsf3
	.p2align	2
	.type	__mulsf3,@function
__mulsf3:                               # @__mulsf3
# %bb.0:
	win 1
	auipc_hi r13, sf_FMT32 | 	addi r10, r0, 0 | 	addi r14, r30, -16 | 	addi r8, r30, -8
	addi_lo r13, r13, sf_FMT32 | 	addi r11, r25, 0 | 	addi r9, r24, 0 | 	addi r12, r10, 0
	jal r15, sf_fp_mul_bits
	lw r24, -8(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end27:
	.size	__mulsf3, .Lsf_func_end27-__mulsf3
                                        # -- End function
	.p2align	2                               # -- Begin function sf_fp_mul_bits
	.type	sf_fp_mul_bits,@function
sf_fp_mul_bits:                            # @sf_fp_mul_bits
# %bb.0:
	win 1
	sw r1, -4(r30) | 	sw r2, -8(r30) | 	addi r2, r29, 0 | 	addi r14, r30, -176
	sw r3, -12(r30) | 	addi r3, r27, 0 | 	sw r4, -16(r30) | 	addi r4, r28, 0
	sw r5, -20(r30) | 	addi r5, r25, 0 | 	sw r6, -24(r30) | 	addi r6, r26, 0
	addi r8, r5, 0 | 	addi r9, r6, 0 | 	sw r7, -28(r30) | 	addi r7, r30, -56
	addi r10, r2, 0 | 	addi r11, r7, 0 | 	addi r1, r24, 0 | 	jal r15, sf_fp_unpack
	addi r8, r3, 0 | 	addi r9, r4, 0 | 	addi r11, r30, -80 | 	addi r10, r2, 0
	jal r15, sf_fp_unpack
	addi r8, r0, 4 | 	addi r9, r0, 3
	or r8, r7, r8
	lw r8, 0(r8)
	bne r8, r9, .Lsf_BB28_2
# %bb.1:
	lw r8, 0(r2) | 	addi r9, r0, -1 | 	addi r10, r0, 0
	add r11, r8, r9 | 	addi r9, r0, 4 | 	addi r8, r30, -152
	or r2, r8, r9 | 	addi r9, r0, 1 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -152(r30)
	or r8, r8, r6 | 	or r9, r9, r5 | 	jal r0, .Lsf_BB28_54
.Lsf_BB28_2:
	addi r9, r0, 4 | 	addi r10, r30, -80
	or r9, r10, r9
	lw r10, 0(r9) | 	addi r9, r0, 3
	bne r10, r9, .Lsf_BB28_4
# %bb.3:
	lw r8, 0(r2) | 	addi r9, r0, -1 | 	addi r10, r0, 0
	add r11, r8, r9 | 	addi r9, r0, 4 | 	addi r8, r30, -144
	or r2, r8, r9 | 	addi r9, r0, 1 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -144(r30)
	or r8, r8, r4 | 	or r9, r9, r3 | 	jal r0, .Lsf_BB28_54
.Lsf_BB28_4:
	lw r11, -80(r30) | 	lw r9, -56(r30)
	xor r9, r11, r9 | 	addi r11, r0, 0
	sub r12, r8, r11 | 	sub r11, r10, r11
	sltiu r12, r12, 1 | 	sltiu r11, r11, 1
	or r11, r12, r11 | 	addi r12, r0, 2
	beq r8, r12, .Lsf_BB28_6
# %bb.5:
	addi r8, r0, 2
	bne r10, r8, .Lsf_BB28_9
	jal r0, .Lsf_BB28_6
.Lsf_BB28_9:
	addi r8, r0, 1 | 	addi r10, r0, 0
	and r8, r11, r8
	beq r8, r10, .Lsf_BB28_11
# %bb.10:
	lw r8, 0(r2) | 	lw r10, 4(r2)
	add r11, r10, r8 | 	addi r10, r0, 4 | 	addi r8, r30, -104
	or r2, r8, r10 | 	addi r10, r0, 0 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -104(r30) | 	jal r0, .Lsf_BB28_54
.Lsf_BB28_6:
	addi r8, r0, 1 | 	addi r10, r0, 0
	and r8, r11, r8
	beq r8, r10, .Lsf_BB28_8
# %bb.7:
	addi r8, r30, -128 | 	lw r9, 12(r2) | 	lw r2, 0(r2) | 	addi r4, r0, 4
	or r5, r8, r4 | 	addi r3, r0, 0 | 	addi r11, r2, 0
	addi r10, r3, 0 | 	jal r15, __ashldi3
	addi r8, r0, -1 | 	addi r9, r0, 1 | 	lw r5, 0(r5) | 	lw r6, -128(r30)
	add r11, r2, r8 | 	addi r8, r30, -136 | 	addi r10, r3, 0
	or r2, r8, r4 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -136(r30)
	or r8, r8, r5 | 	or r9, r9, r6 | 	jal r0, .Lsf_BB28_54
.Lsf_BB28_8:
	lw r8, 4(r2) | 	addi r5, r0, 4 | 	lw r3, 0(r2) | 	addi r4, r0, 0
	add r11, r8, r3 | 	addi r8, r30, -112 | 	addi r10, r4, 0
	or r6, r8, r5 | 	jal r15, __ashldi3
	addi r8, r30, -120 | 	lw r9, 12(r2) | 	lw r6, 0(r6) | 	addi r10, r4, 0
	or r2, r8, r5 | 	lw r7, -112(r30) | 	addi r11, r3, 0 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -120(r30)
	or r8, r6, r8 | 	or r9, r7, r9 | 	jal r0, .Lsf_BB28_54
.Lsf_BB28_11:
	lw r10, -40(r30) | 	lw r11, -60(r30)
	lw r12, -64(r30) | 	lw r8, -36(r30) | 	mulhu r16, r11, r10
	mulhu r13, r12, r10
	mulhu r17, r12, r8
	mulhu r18, r11, r8
	mul r19, r12, r10
	mul r10, r11, r10
	mul r12, r12, r8 | 	add r10, r13, r10
	mul r8, r11, r8 | 	add r5, r10, r12 | 	sltu r11, r10, r13
	sltu r10, r5, r10 | 	add r8, r16, r8
	add r10, r11, r10 | 	sltu r11, r8, r16 | 	add r12, r8, r17
	add r11, r18, r11 | 	sltu r8, r12, r8 | 	add r6, r12, r10
	add r8, r11, r8 | 	sltu r10, r6, r12
	add r12, r8, r10 | 	addi r10, r0, 0
	or r8, r6, r12
	beq r8, r10, .Lsf_BB28_21
# %bb.12:
	addi r8, r0, 0
	beq r12, r8, .Lsf_BB28_16
# %bb.13:
	addi r8, r0, 0
	blt r12, r8, .Lsf_BB28_20
# %bb.14:                               # %.preheader3
	addi r8, r0, 0 | 	addi r10, r12, 0
.Lsf_BB28_15:                              # =>This Inner Loop Header: Depth=1
	addi r11, r0, 1
	sll r10, r10, r11 | 	add r8, r8, r11 | 	addi r11, r0, -1
	blt r11, r10, .Lsf_BB28_15
	jal r0, .Lsf_BB28_20
.Lsf_BB28_21:
	addi r8, r0, 0
	beq r5, r8, .Lsf_BB28_25
# %bb.22:
	addi r8, r0, 0
	blt r5, r8, .Lsf_BB28_29
# %bb.23:                               # %.preheader1
	addi r8, r0, 0 | 	addi r10, r5, 0
.Lsf_BB28_24:                              # =>This Inner Loop Header: Depth=1
	addi r11, r0, 1
	sll r10, r10, r11 | 	add r8, r8, r11 | 	addi r11, r0, -1
	blt r11, r10, .Lsf_BB28_24
	jal r0, .Lsf_BB28_29
.Lsf_BB28_16:
	addi r10, r0, 0 | 	addi r8, r0, 64
	beq r6, r10, .Lsf_BB28_20
# %bb.17:
	addi r10, r0, 0 | 	addi r8, r0, 32
	blt r6, r10, .Lsf_BB28_20
# %bb.18:                               # %.preheader2
	addi r8, r0, 32 | 	addi r10, r6, 0
.Lsf_BB28_19:                              # =>This Inner Loop Header: Depth=1
	addi r11, r0, 1
	sll r10, r10, r11 | 	add r8, r8, r11 | 	addi r11, r0, -1
	blt r11, r10, .Lsf_BB28_19
.Lsf_BB28_20:
	addi r10, r0, 127
	sub r8, r10, r8 | 	jal r0, .Lsf_BB28_30
.Lsf_BB28_25:
	addi r10, r0, 0 | 	addi r8, r0, 64
	beq r19, r10, .Lsf_BB28_29
# %bb.26:
	addi r10, r0, 0 | 	addi r8, r0, 32
	blt r19, r10, .Lsf_BB28_29
# %bb.27:                               # %.preheader
	addi r8, r0, 32 | 	addi r10, r19, 0
.Lsf_BB28_28:                              # =>This Inner Loop Header: Depth=1
	addi r11, r0, 1
	sll r10, r10, r11 | 	add r8, r8, r11 | 	addi r11, r0, -1
	blt r11, r10, .Lsf_BB28_28
.Lsf_BB28_29:
	addi r10, r0, 63
	sub r8, r10, r8
.Lsf_BB28_30:
	lw r11, -72(r30) | 	lw r16, 16(r2)
	lw r13, 8(r2) | 	lw r10, -48(r30)
	add r10, r8, r10
	add r10, r10, r11 | 	addi r11, r0, 1
	sll r11, r16, r11
	add r11, r13, r11 | 	addi r13, r0, 0
	sub r10, r10, r11 | 	addi r11, r0, 2
	add r10, r10, r11 | 	addi r11, r0, 7
	add r16, r16, r11
	sub r11, r8, r16
	blt r13, r11, .Lsf_BB28_37
	jal r0, .Lsf_BB28_31
.Lsf_BB28_37:
	addi r8, r0, 63
	bltu r8, r11, .Lsf_BB28_44
# %bb.38:
	addi r8, r0, 31 | 	sw r10, -156(r30) | 	sw r9, -160(r30)
	sw r19, -164(r30) | 	bltu r8, r11, .Lsf_BB28_40
	jal r0, .Lsf_BB28_39
.Lsf_BB28_40:
	addi r8, r0, -32 | 	addi r16, r0, 32 | 	addi r13, r0, 0
	add r8, r11, r8
	srl r8, r5, r8 | 	bne r11, r16, .Lsf_BB28_42
	jal r0, .Lsf_BB28_41
.Lsf_BB28_42:
	addi r9, r0, 64 | 	addi r16, r0, -1 | 	addi r17, r0, 31 | 	addi r13, r0, 0
	sub r10, r9, r11 | 	addi r9, r0, 1
	xor r16, r10, r16 | 	srl r9, r6, r9
	and r16, r16, r17
	srl r9, r9, r16 | 	and r16, r10, r17 | 	sll r10, r6, r10
	sll r12, r12, r16
	or r9, r12, r9
.Lsf_BB28_43:
	addi r3, r0, -1 | 	or r7, r9, r13 | 	addi r9, r0, 4 | 	or r6, r10, r8
	addi r8, r30, -88 | 	addi r10, r3, 0
	or r4, r8, r9 | 	addi r9, r3, 0 | 	jal r15, __ashldi3
	lw r8, 0(r4) | 	lw r9, -88(r30) | 	addi r12, r7, 0
	xor r11, r8, r3 | 	xor r8, r9, r3 | 	lw r9, -160(r30) | 	lw r10, -156(r30)
	lw r19, -164(r30) | 	jal r0, .Lsf_BB28_52
.Lsf_BB28_31:
	addi r13, r19, 0 | 	addi r12, r5, 0 | 	beq r8, r16, .Lsf_BB28_53
# %bb.32:
	addi r13, r0, 0 | 	addi r16, r0, 63
	sub r8, r13, r11 | 	addi r12, r13, 0
	bltu r16, r8, .Lsf_BB28_53
# %bb.33:
	addi r12, r0, 32
	bltu r8, r12, .Lsf_BB28_35
# %bb.34:
	addi r8, r0, -32 | 	addi r13, r0, 0
	sub r8, r8, r11
	sll r12, r19, r8 | 	jal r0, .Lsf_BB28_53
.Lsf_BB28_44:
	addi r8, r0, -64 | 	addi r16, r0, 0
	add r13, r11, r8 | 	addi r8, r0, -1
	beq r13, r16, .Lsf_BB28_45
# %bb.46:
	addi r17, r0, 63 | 	addi r8, r0, -1 | 	addi r16, r0, 0
	bltu r17, r13, .Lsf_BB28_47
	jal r0, .Lsf_BB28_48
.Lsf_BB28_47:
	addi r6, r16, 0 | 	addi r12, r16, 0 | 	addi r11, r8, 0 | 	jal r0, .Lsf_BB28_52
.Lsf_BB28_39:
	addi r12, r0, -1 | 	addi r13, r0, 31 | 	addi r8, r0, 1
	xor r12, r11, r12 | 	sll r8, r5, r8
	and r12, r12, r13
	sll r8, r8, r12 | 	and r12, r11, r13 | 	srl r13, r5, r11
	srl r12, r19, r12
	or r8, r8, r12
.Lsf_BB28_41:
	addi r9, r0, 32 | 	addi r10, r0, 0
	sub r9, r9, r11
	sll r9, r6, r9 | 	jal r0, .Lsf_BB28_43
.Lsf_BB28_45:
	addi r11, r8, 0 | 	jal r0, .Lsf_BB28_52
.Lsf_BB28_48:
	addi r8, r0, 32
	pcmp.r p1, r13, r8, ltu
	addi r11, r0, -1 ? p1 | 	addi r8, r0, 1 ? p1 | 	addi r16, r0, 31 ? p1
	xor r11, r13, r11 ? p1 | 	sll r8, r12, r8 ? p1 | 	srl r12, r12, r13 ? p1
	and r11, r11, r16 ? p1
	sll r8, r8, r11 ? p1 | 	and r11, r13, r16 ? p1
	srl r11, r6, r11 ? p1
	or r6, r8, r11 ? p1 | 	addi r8, r0, -96 ? !p1
	add r8, r11, r8 ? !p1
	srl r6, r12, r8 ? !p1 | 	addi r12, r0, 0 ? !p1 | 	jal r0, .Lsf_BB28_51
.Lsf_BB28_35:
	addi r12, r0, -1 | 	addi r13, r0, 31 | 	addi r11, r0, 1
	xor r12, r8, r12 | 	srl r11, r19, r11
	and r12, r12, r13
	srl r11, r11, r12 | 	and r12, r8, r13 | 	sll r13, r19, r8
	sll r12, r5, r12
	or r12, r12, r11
# %bb.36:
	jal r0, .Lsf_BB28_53
.Lsf_BB28_51:
	addi r8, r0, -1
	addi r11, r8, 0
.Lsf_BB28_52:
	and r8, r8, r19 | 	and r11, r11, r5
	or r8, r8, r11 | 	addi r11, r0, 0
	sub r8, r8, r11
	sltu r8, r0, r8
	or r13, r6, r8
.Lsf_BB28_53:
	addi r11, r0, 4 | 	addi r8, r30, -96
	or r3, r8, r11 | 	addi r11, r13, 0 | 	addi r13, r2, 0 | 	jal r15, sf_fp_pack
	lw r8, 0(r3) | 	lw r9, -96(r30)
.Lsf_BB28_54:
	sw r8, 4(r1) | 	sw r9, 0(r1)
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end28:
	.size	sf_fp_mul_bits, .Lsf_func_end28-sf_fp_mul_bits
                                        # -- End function
	.globl	__divsf3                        # -- Begin function __divsf3
	.p2align	2
	.type	__divsf3,@function
__divsf3:                               # @__divsf3
# %bb.0:
	win 1
	auipc_hi r13, sf_FMT32 | 	addi r10, r0, 0 | 	addi r14, r30, -16 | 	addi r8, r30, -8
	addi_lo r13, r13, sf_FMT32 | 	addi r11, r25, 0 | 	addi r9, r24, 0 | 	addi r12, r10, 0
	jal r15, sf_fp_div_bits
	lw r24, -8(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end29:
	.size	__divsf3, .Lsf_func_end29-__divsf3
                                        # -- End function
	.p2align	2                               # -- Begin function sf_fp_div_bits
	.type	sf_fp_div_bits,@function
sf_fp_div_bits:                            # @sf_fp_div_bits
# %bb.0:
	win 1
	sw r1, -4(r30) | 	sw r2, -8(r30) | 	addi r2, r29, 0 | 	addi r14, r30, -192
	sw r3, -12(r30) | 	addi r3, r27, 0 | 	sw r4, -16(r30) | 	addi r4, r28, 0
	sw r5, -20(r30) | 	addi r5, r25, 0 | 	sw r6, -24(r30) | 	addi r6, r26, 0
	addi r8, r5, 0 | 	addi r9, r6, 0 | 	sw r7, -28(r30) | 	addi r7, r30, -56
	addi r10, r2, 0 | 	addi r11, r7, 0 | 	addi r1, r24, 0 | 	jal r15, sf_fp_unpack
	addi r8, r3, 0 | 	addi r9, r4, 0 | 	addi r11, r30, -80 | 	addi r10, r2, 0
	jal r15, sf_fp_unpack
	addi r8, r0, 4 | 	addi r9, r0, 3
	or r8, r7, r8
	lw r8, 0(r8)
	bne r8, r9, .Lsf_BB30_2
# %bb.1:
	lw r8, 0(r2) | 	addi r9, r0, -1 | 	addi r10, r0, 0
	add r11, r8, r9 | 	addi r9, r0, 4 | 	addi r8, r30, -184
	or r2, r8, r9 | 	addi r9, r0, 1 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -184(r30)
	or r8, r8, r6 | 	or r9, r9, r5 | 	jal r0, .Lsf_BB30_25
.Lsf_BB30_2:
	addi r9, r0, 4 | 	addi r10, r30, -80
	or r9, r10, r9
	lw r10, 0(r9) | 	addi r9, r0, 3
	bne r10, r9, .Lsf_BB30_4
# %bb.3:
	lw r8, 0(r2) | 	addi r9, r0, -1 | 	addi r10, r0, 0
	add r11, r8, r9 | 	addi r9, r0, 4 | 	addi r8, r30, -176
	or r2, r8, r9 | 	addi r9, r0, 1 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -176(r30)
	or r8, r8, r4 | 	or r9, r9, r3 | 	jal r0, .Lsf_BB30_25
.Lsf_BB30_4:
	lw r11, -80(r30) | 	lw r9, -56(r30)
	xor r9, r11, r9 | 	addi r11, r0, 2
	bne r8, r11, .Lsf_BB30_10
# %bb.5:
	addi r8, r0, 2
	bne r10, r8, .Lsf_BB30_8
# %bb.6:
	addi r8, r30, -160 | 	lw r9, 12(r2) | 	lw r2, 0(r2) | 	addi r4, r0, 4
	addi r3, r0, 0 | 	or r5, r8, r4 | 	addi r11, r2, 0
	addi r10, r3, 0 | 	jal r15, __ashldi3
	addi r8, r0, -1 | 	addi r9, r0, 1 | 	lw r5, 0(r5) | 	lw r6, -160(r30)
	add r11, r2, r8 | 	addi r8, r30, -168 | 	addi r10, r3, 0
	or r2, r8, r4 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -168(r30)
.Lsf_BB30_7:
	or r8, r8, r5 | 	or r9, r9, r6 | 	jal r0, .Lsf_BB30_25
.Lsf_BB30_10:
	addi r11, r0, 0
	beq r10, r11, .Lsf_BB30_13
# %bb.11:
	addi r11, r0, 2
	bne r10, r11, .Lsf_BB30_16
# %bb.12:
	lw r8, 0(r2) | 	lw r10, 4(r2)
	add r11, r10, r8 | 	addi r10, r0, 4 | 	addi r8, r30, -120
	or r2, r8, r10 | 	addi r10, r0, 0 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -120(r30) | 	jal r0, .Lsf_BB30_25
.Lsf_BB30_13:
	addi r10, r0, 0
	bne r8, r10, .Lsf_BB30_15
	jal r0, .Lsf_BB30_14
.Lsf_BB30_15:
	lw r8, 4(r2) | 	lw r3, 0(r2) | 	addi r5, r0, 4 | 	addi r4, r0, 0
	add r11, r8, r3 | 	addi r8, r30, -88 | 	addi r10, r4, 0
	or r6, r8, r5 | 	jal r15, __ashldi3
	addi r8, r30, -96 | 	lw r9, 12(r2) | 	lw r6, 0(r6) | 	addi r10, r4, 0
	or r2, r8, r5 | 	lw r7, -88(r30) | 	addi r11, r3, 0 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -96(r30) | 	jal r0, .Lsf_BB30_9
.Lsf_BB30_8:
	lw r8, 4(r2) | 	lw r3, 0(r2) | 	addi r5, r0, 4 | 	addi r4, r0, 0
	add r11, r8, r3 | 	addi r8, r30, -144 | 	addi r10, r4, 0
	or r6, r8, r5 | 	jal r15, __ashldi3
	addi r8, r30, -152 | 	lw r9, 12(r2) | 	lw r6, 0(r6) | 	addi r10, r4, 0
	or r2, r8, r5 | 	lw r7, -144(r30) | 	addi r11, r3, 0 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -152(r30)
.Lsf_BB30_9:
	or r8, r6, r8 | 	or r9, r7, r9 | 	jal r0, .Lsf_BB30_25
.Lsf_BB30_16:
	addi r10, r0, 0
	bne r8, r10, .Lsf_BB30_18
	jal r0, .Lsf_BB30_17
.Lsf_BB30_18:
	lw r8, -48(r30) | 	lw r10, -72(r30)
	sub r8, r8, r10 | 	lw r11, -36(r30) | 	lw r13, -60(r30)
	lw r16, -64(r30) | 	sltu r12, r11, r13 | 	pcmp.r p1, r11, r13, eq | 	lw r10, 8(r2)
	xori r12, r12, 1 | 	add r10, r8, r10 | 	lw r8, -40(r30)
	sltu r17, r8, r16
	xori r17, r17, 1
	psel r12, r17, r12, p1 | 	addi r17, r0, 1
	and r12, r12, r17 | 	addi r17, r0, 0
	bne r12, r17, .Lsf_BB30_20
# %bb.19:
	addi r12, r0, 31 | 	addi r17, r0, 1
	srl r12, r8, r12 | 	sll r11, r11, r17 | 	sll r8, r8, r17
	or r11, r11, r12 | 	addi r12, r0, -1
	add r10, r10, r12
.Lsf_BB30_20:
	lw r12, 16(r2) | 	addi r18, r0, -7 | 	addi r17, r0, 0
	blt r12, r18, .Lsf_BB30_21
# %bb.22:
	addi r17, r0, 7 | 	addi r18, r0, 1
	add r12, r12, r17 | 	addi r17, r0, 0
	pcmp.r p1, r17, r12, lt
	psel r12, r12, r17, p1
	add r18, r12, r18 | 	addi r12, r17, 0
.Lsf_BB30_23:                              # =>This Inner Loop Header: Depth=1
	addi r19, r0, 31 | 	sltu r22, r11, r13 | 	pcmp.r p1, r11, r13, eq | 	addi r21, r0, 1
	srl r20, r17, r19 | 	xori r22, r22, 1 | 	sll r12, r12, r21 | 	sll r17, r17, r21
	or r12, r12, r20 | 	sltu r20, r8, r16
	xori r20, r20, 1
	psel r20, r20, r22, p1 | 	addi r22, r0, 0
	pcmp.r p1, r20, r22, ne | 	or r17, r17, r20
	psel r23, r13, r22, p1 | 	pcmp.r p1, r20, r22, ne
	psel r24, r16, r22, p1 | 	sub r11, r11, r23
	sltu r25, r8, r24 | 	sub r8, r8, r24
	srl r19, r8, r19 | 	sub r11, r11, r25 | 	sll r8, r8, r21
	sll r11, r11, r21
	or r11, r11, r19 | 	addi r19, r0, -1
	add r18, r18, r19
	bne r18, r22, .Lsf_BB30_23
	jal r0, .Lsf_BB30_24
.Lsf_BB30_14:
	addi r8, r30, -104 | 	lw r9, 12(r2) | 	lw r2, 0(r2) | 	addi r4, r0, 4
	addi r3, r0, 0 | 	or r5, r8, r4 | 	addi r11, r2, 0
	addi r10, r3, 0 | 	jal r15, __ashldi3
	addi r8, r0, -1 | 	addi r9, r0, 1 | 	lw r5, 0(r5) | 	lw r6, -104(r30)
	add r11, r2, r8 | 	addi r8, r30, -112 | 	addi r10, r3, 0
	or r2, r8, r4 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -112(r30) | 	jal r0, .Lsf_BB30_7
.Lsf_BB30_17:
	lw r8, 0(r2) | 	lw r10, 4(r2)
	add r11, r10, r8 | 	addi r10, r0, 4 | 	addi r8, r30, -136
	or r2, r8, r10 | 	addi r10, r0, 0 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -136(r30) | 	jal r0, .Lsf_BB30_25
.Lsf_BB30_21:
	addi r12, r17, 0
.Lsf_BB30_24:
	or r8, r8, r11 | 	addi r11, r0, 0 | 	addi r13, r0, 4
	sub r8, r8, r11
	sltu r8, r0, r8
	or r11, r17, r8 | 	addi r8, r30, -128
	or r3, r8, r13 | 	addi r13, r2, 0 | 	jal r15, sf_fp_pack
	lw r8, 0(r3) | 	lw r9, -128(r30)
.Lsf_BB30_25:
	sw r8, 4(r1) | 	sw r9, 0(r1)
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end30:
	.size	sf_fp_div_bits, .Lsf_func_end30-sf_fp_div_bits
                                        # -- End function
	.globl	__adddf3                        # -- Begin function __adddf3
	.p2align	2
	.type	__adddf3,@function
__adddf3:                               # @__adddf3
# %bb.0:
	win 1
	addi r9, r0, 4 | 	addi r8, r30, -16 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	or r2, r8, r9 | 	addi r9, r25, 0 | 	addi r1, r24, 0 | 	auipc_hi r13, sf_FMT64
	addi r14, r30, -16 | 	addi_lo r13, r13, sf_FMT64 | 	addi r12, r28, 0 | 	addi r11, r27, 0
	addi r10, r26, 0 | 	jal r15, sf_fp_add_bits
	lw r8, 0(r2) | 	lw r9, -16(r30)
	sw r9, 0(r1) | 	sw r8, 4(r1)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end31:
	.size	__adddf3, .Lsf_func_end31-__adddf3
                                        # -- End function
	.globl	__subdf3                        # -- Begin function __subdf3
	.p2align	2
	.type	__subdf3,@function
__subdf3:                               # @__subdf3
# %bb.0:
	win 1
	lui r8, 524288 | 	addi r9, r0, 4 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	addi r8, r8, 0 | 	addi r1, r24, 0 | 	auipc_hi r13, sf_FMT64 | 	addi r14, r30, -16
	xor r12, r28, r8 | 	addi r8, r30, -16 | 	addi_lo r13, r13, sf_FMT64 | 	addi r11, r27, 0
	or r2, r8, r9 | 	addi r9, r25, 0 | 	addi r10, r26, 0 | 	jal r15, sf_fp_add_bits
	lw r8, 0(r2) | 	lw r9, -16(r30)
	sw r9, 0(r1) | 	sw r8, 4(r1)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end32:
	.size	__subdf3, .Lsf_func_end32-__subdf3
                                        # -- End function
	.globl	__muldf3                        # -- Begin function __muldf3
	.p2align	2
	.type	__muldf3,@function
__muldf3:                               # @__muldf3
# %bb.0:
	win 1
	addi r9, r0, 4 | 	addi r8, r30, -16 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	or r2, r8, r9 | 	addi r9, r25, 0 | 	addi r1, r24, 0 | 	auipc_hi r13, sf_FMT64
	addi r14, r30, -16 | 	addi_lo r13, r13, sf_FMT64 | 	addi r12, r28, 0 | 	addi r11, r27, 0
	addi r10, r26, 0 | 	jal r15, sf_fp_mul_bits
	lw r8, 0(r2) | 	lw r9, -16(r30)
	sw r9, 0(r1) | 	sw r8, 4(r1)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end33:
	.size	__muldf3, .Lsf_func_end33-__muldf3
                                        # -- End function
	.globl	__divdf3                        # -- Begin function __divdf3
	.p2align	2
	.type	__divdf3,@function
__divdf3:                               # @__divdf3
# %bb.0:
	win 1
	addi r9, r0, 4 | 	addi r8, r30, -16 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	or r2, r8, r9 | 	addi r9, r25, 0 | 	addi r1, r24, 0 | 	auipc_hi r13, sf_FMT64
	addi r14, r30, -16 | 	addi_lo r13, r13, sf_FMT64 | 	addi r12, r28, 0 | 	addi r11, r27, 0
	addi r10, r26, 0 | 	jal r15, sf_fp_div_bits
	lw r8, 0(r2) | 	lw r9, -16(r30)
	sw r9, 0(r1) | 	sw r8, 4(r1)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end34:
	.size	__divdf3, .Lsf_func_end34-__divdf3
                                        # -- End function
	.globl	fmodf                           # -- Begin function fmodf
	.p2align	2
	.type	fmodf,@function
fmodf:                                  # @fmodf
# %bb.0:
	win 1
	auipc_hi r13, sf_FMT32 | 	addi r10, r0, 0 | 	addi r14, r30, -16 | 	addi r8, r30, -8
	addi_lo r13, r13, sf_FMT32 | 	addi r11, r25, 0 | 	addi r9, r24, 0 | 	addi r12, r10, 0
	jal r15, sf_fp_mod_bits
	lw r24, -8(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end35:
	.size	fmodf, .Lsf_func_end35-fmodf
                                        # -- End function
	.p2align	2                               # -- Begin function sf_fp_mod_bits
	.type	sf_fp_mod_bits,@function
sf_fp_mod_bits:                            # @sf_fp_mod_bits
# %bb.0:
	win 1
	sw r1, -4(r30) | 	sw r2, -8(r30) | 	addi r2, r29, 0 | 	addi r14, r30, -128
	sw r3, -12(r30) | 	addi r3, r27, 0 | 	sw r4, -16(r30) | 	addi r4, r26, 0
	addi r9, r4, 0 | 	sw r5, -20(r30) | 	addi r5, r25, 0 | 	sw r6, -24(r30)
	addi r8, r5, 0 | 	addi r6, r28, 0 | 	sw r7, -28(r30) | 	addi r7, r30, -56
	addi r10, r2, 0 | 	addi r11, r7, 0 | 	addi r1, r24, 0 | 	jal r15, sf_fp_unpack
	addi r8, r3, 0 | 	addi r9, r6, 0 | 	addi r11, r30, -80 | 	addi r10, r2, 0
	jal r15, sf_fp_unpack
	addi r8, r0, 4 | 	addi r9, r0, 3
	or r8, r7, r8
	lw r8, 0(r8)
	bne r8, r9, .Lsf_BB36_2
# %bb.1:
	lw r8, 0(r2) | 	addi r9, r0, -1 | 	addi r10, r0, 0
	add r11, r8, r9 | 	addi r9, r0, 4 | 	addi r8, r30, -128
	or r2, r8, r9 | 	addi r9, r0, 1 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -128(r30)
	or r4, r8, r4 | 	or r5, r9, r5 | 	jal r0, .Lsf_BB36_23
.Lsf_BB36_2:
	addi r9, r0, 4 | 	addi r10, r30, -80
	or r9, r10, r9 | 	addi r10, r0, 3
	lw r9, 0(r9)
	bne r9, r10, .Lsf_BB36_4
# %bb.3:
	lw r8, 0(r2) | 	addi r9, r0, -1 | 	addi r10, r0, 0
	add r11, r8, r9 | 	addi r9, r0, 4 | 	addi r8, r30, -120
	or r2, r8, r9 | 	addi r9, r0, 1 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -120(r30)
	or r4, r8, r6 | 	or r5, r9, r3 | 	jal r0, .Lsf_BB36_23
.Lsf_BB36_4:
	addi r10, r0, 2
	beq r8, r10, .Lsf_BB36_6
# %bb.5:
	addi r10, r0, 0
	bne r9, r10, .Lsf_BB36_7
	jal r0, .Lsf_BB36_6
.Lsf_BB36_7:
	addi r10, r0, 0
	beq r8, r10, .Lsf_BB36_23
# %bb.8:
	addi r8, r0, 2
	beq r9, r8, .Lsf_BB36_23
# %bb.9:
	lw r10, -48(r30) | 	lw r3, -72(r30)
	blt r10, r3, .Lsf_BB36_23
# %bb.10:
	lw r12, -36(r30) | 	lw r11, -40(r30)
	lw r8, -60(r30) | 	lw r9, -64(r30) | 	bne r10, r3, .Lsf_BB36_12
# %bb.11:
	sltu r13, r11, r9 | 	sltu r16, r12, r8 | 	pcmp.r p1, r12, r8, eq
	psel r13, r13, r16, p1 | 	addi r16, r0, 1
	and r13, r13, r16 | 	addi r16, r0, 0
	bne r13, r16, .Lsf_BB36_23
.Lsf_BB36_12:
	sltu r13, r11, r9 | 	sltu r16, r12, r8 | 	pcmp.r p1, r12, r8, eq | 	sub r10, r10, r3
	psel r13, r13, r16, p1 | 	addi r16, r0, 0
	pcmp.r p1, r13, r16, ne
	psel r17, r16, r8, p1 | 	pcmp.r p1, r13, r16, ne
	psel r13, r16, r9, p1 | 	sub r12, r12, r17
	sltu r16, r11, r13 | 	sub r4, r11, r13 | 	addi r11, r0, 1
	sub r5, r12, r16 | 	blt r10, r11, .Lsf_BB36_14
.Lsf_BB36_13:                              # =>This Inner Loop Header: Depth=1
	addi r11, r0, 31 | 	addi r12, r0, 1
	srl r11, r4, r11 | 	sll r13, r5, r12 | 	sll r12, r4, r12
	or r11, r13, r11 | 	sltu r16, r12, r9
	sltu r13, r11, r8 | 	pcmp.r p1, r11, r8, eq
	psel r13, r16, r13, p1 | 	addi r16, r0, 0
	pcmp.r p1, r13, r16, ne
	psel r17, r16, r8, p1 | 	pcmp.r p1, r13, r16, ne
	sub r11, r11, r17 | 	psel r13, r16, r9, p1
	sltu r18, r12, r13 | 	sub r4, r12, r13
	sub r5, r11, r18 | 	addi r11, r0, -1
	add r10, r10, r11
	bne r10, r16, .Lsf_BB36_13
.Lsf_BB36_14:
	or r8, r4, r5 | 	addi r9, r0, 0
	bne r8, r9, .Lsf_BB36_16
	jal r0, .Lsf_BB36_15
.Lsf_BB36_16:
	addi r9, r5, 0 | 	addi r8, r4, 0 | 	jal r15, sf_c_clz64
	lw r9, 16(r2) | 	addi r10, r0, 1
	add r9, r9, r8 | 	addi r8, r0, -64
	add r8, r9, r8
	blt r8, r10, .Lsf_BB36_22
# %bb.17:
	addi r10, r0, 0 | 	addi r12, r0, 63
	addi r11, r10, 0 | 	bltu r12, r8, .Lsf_BB36_21
# %bb.18:
	addi r10, r0, 32
	bltu r8, r10, .Lsf_BB36_20
# %bb.19:
	addi r10, r0, -96
	add r9, r9, r10 | 	addi r10, r0, 0
	sll r11, r4, r9 | 	jal r0, .Lsf_BB36_21
.Lsf_BB36_6:
	addi r8, r30, -104 | 	lw r9, 12(r2) | 	lw r2, 0(r2) | 	addi r4, r0, 4
	or r5, r8, r4 | 	addi r3, r0, 0 | 	addi r11, r2, 0
	addi r10, r3, 0 | 	jal r15, __ashldi3
	addi r8, r0, -1 | 	addi r9, r0, 1 | 	lw r5, 0(r5) | 	lw r6, -104(r30)
	add r11, r2, r8 | 	addi r8, r30, -112 | 	addi r10, r3, 0
	or r2, r8, r4 | 	jal r15, __ashldi3
	lw r8, 0(r2) | 	lw r9, -112(r30)
	or r4, r8, r5 | 	or r5, r9, r6 | 	jal r0, .Lsf_BB36_23
.Lsf_BB36_15:
	lw r8, 0(r2) | 	lw r10, 4(r2)
	lw r9, -56(r30) | 	add r11, r10, r8 | 	addi r10, r0, 4 | 	addi r8, r30, -96
	or r2, r8, r10 | 	addi r10, r0, 0 | 	jal r15, __ashldi3
	lw r4, 0(r2) | 	lw r5, -96(r30) | 	jal r0, .Lsf_BB36_23
.Lsf_BB36_20:
	addi r10, r0, -1 | 	addi r11, r0, 31 | 	addi r9, r0, 1
	xor r10, r8, r10 | 	srl r9, r4, r9
	and r10, r10, r11
	srl r9, r9, r10 | 	and r10, r8, r11
	sll r10, r5, r10
	or r11, r10, r9 | 	sll r10, r4, r8
.Lsf_BB36_21:
	sub r3, r3, r8 | 	addi r4, r10, 0 | 	addi r5, r11, 0
.Lsf_BB36_22:
	addi r8, r0, 24 | 	addi r10, r0, 8 | 	lw r9, -56(r30) | 	addi r13, r2, 0
	srl r8, r4, r8 | 	sll r11, r5, r10
	or r12, r11, r8 | 	addi r8, r30, -88 | 	sll r11, r4, r10 | 	addi r10, r0, 4
	or r4, r8, r10 | 	addi r10, r3, 0 | 	jal r15, sf_fp_pack
	lw r4, 0(r4) | 	lw r5, -88(r30)
.Lsf_BB36_23:
	sw r4, 4(r1) | 	sw r5, 0(r1)
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end36:
	.size	sf_fp_mod_bits, .Lsf_func_end36-sf_fp_mod_bits
                                        # -- End function
	.globl	fmod                            # -- Begin function fmod
	.p2align	2
	.type	fmod,@function
fmod:                                   # @fmod
# %bb.0:
	win 1
	addi r9, r0, 4 | 	addi r8, r30, -16 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	or r2, r8, r9 | 	addi r9, r25, 0 | 	addi r1, r24, 0 | 	auipc_hi r13, sf_FMT64
	addi r14, r30, -16 | 	addi_lo r13, r13, sf_FMT64 | 	addi r12, r28, 0 | 	addi r11, r27, 0
	addi r10, r26, 0 | 	jal r15, sf_fp_mod_bits
	lw r8, 0(r2) | 	lw r9, -16(r30)
	sw r9, 0(r1) | 	sw r8, 4(r1)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end37:
	.size	fmod, .Lsf_func_end37-fmod
                                        # -- End function
	.globl	__extendsfdf2                   # -- Begin function __extendsfdf2
	.p2align	2
	.type	__extendsfdf2,@function
__extendsfdf2:                          # @__extendsfdf2
# %bb.0:
	win 1
	sw r1, -4(r30) | 	sw r2, -8(r30) | 	addi r2, r25, 0 | 	auipc_hi r10, sf_FMT32
	addi r8, r2, 0 | 	sw r3, -12(r30) | 	sw r4, -16(r30) | 	addi r4, r30, -40
	addi r3, r0, 0 | 	addi r14, r30, -48 | 	addi_lo r10, r10, sf_FMT32 | 	addi r1, r24, 0
	addi r9, r3, 0 | 	addi r11, r4, 0 | 	jal r15, sf_fp_unpack
	addi r8, r0, 4
	or r8, r4, r8
	lw r8, 0(r8)
	beq r8, r3, .Lsf_BB38_5
# %bb.1:
	addi r9, r0, 2
	beq r8, r9, .Lsf_BB38_4
# %bb.2:
	addi r9, r0, 3
	bne r8, r9, .Lsf_BB38_6
# %bb.3:
	lw r10, -40(r30) | 	addi r11, r0, 31 | 	addi r9, r0, 3 | 	addi r8, r0, 29
	sll r10, r10, r11 | 	srl r9, r2, r9 | 	sll r8, r2, r8
	or r9, r10, r9 | 	lui r10, 524032
	addi r10, r10, 0
	or r9, r9, r10 | 	lui r10, 128
	addi r10, r10, 0
	or r9, r9, r10 | 	jal r0, .Lsf_BB38_7
.Lsf_BB38_4:
	addi r9, r0, 31 | 	lw r8, -40(r30)
	sll r8, r8, r9 | 	lui r9, 524032
	addi r9, r9, 0
	or r9, r8, r9 | 	addi r8, r0, 0 | 	jal r0, .Lsf_BB38_7
.Lsf_BB38_5:
	lw r8, -40(r30) | 	addi r9, r0, 31
	sll r9, r8, r9 | 	addi r8, r0, 0 | 	jal r0, .Lsf_BB38_7
.Lsf_BB38_6:
	lw r8, -24(r30) | 	addi r9, r0, 5 | 	addi r11, r0, 4 | 	addi r10, r0, 896
	auipc_hi r13, sf_FMT64 | 	sll r12, r8, r9 | 	lw r8, -32(r30) | 	lw r9, -40(r30)
	add r10, r8, r10 | 	addi r8, r30, -48 | 	addi_lo r13, r13, sf_FMT64
	or r2, r8, r11 | 	addi r11, r0, 0 | 	jal r15, sf_fp_pack
	lw r9, 0(r2) | 	lw r8, -48(r30)
.Lsf_BB38_7:
	sw r9, 4(r1) | 	sw r8, 0(r1)
	lw r4, -16(r30) | 	lw r3, -12(r30)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end38:
	.size	__extendsfdf2, .Lsf_func_end38-__extendsfdf2
                                        # -- End function
	.p2align	2                               # -- Begin function sf_fp_unpack
	.type	sf_fp_unpack,@function
sf_fp_unpack:                              # @sf_fp_unpack
# %bb.0:
	win 1
	sw r1, -4(r30) | 	sw r2, -8(r30) | 	addi r14, r30, -96 | 	addi r2, r25, 0
	sw r3, -12(r30) | 	sw r4, -16(r30)
	sw r5, -20(r30) | 	sw r6, -24(r30) | 	addi r6, r0, 0 | 	addi r5, r24, 0
	sw r7, -28(r30)
	lw r4, 0(r26)
	sw r27, -76(r30) | 	beq r4, r6, .Lsf_BB39_1
# %bb.2:
	addi r6, r0, -1 | 	addi r8, r0, 63
	addi r3, r6, 0 | 	bltu r8, r4, .Lsf_BB39_4
# %bb.3:
	addi r9, r0, 4 | 	addi r8, r30, -40 | 	addi r6, r0, -1 | 	addi r1, r26, 0
	or r3, r8, r9 | 	addi r9, r6, 0 | 	addi r10, r6, 0 | 	addi r11, r4, 0
	jal r15, __ashldi3
	lw r8, 0(r3) | 	lw r9, -40(r30) | 	addi r26, r1, 0
	xor r3, r8, r6 | 	xor r6, r9, r6
.Lsf_BB39_4:
	sw r26, -84(r30) | 	addi r8, r0, -1 | 	addi r10, r2, 0 | 	addi r11, r4, 0
	lw r1, 4(r26)
	sll r9, r8, r1
	xor r7, r9, r8 | 	addi r8, r30, -48 | 	addi r9, r5, 0 | 	jal r15, __lshrdi3
	lw r8, -48(r30) | 	addi r9, r5, 0 | 	addi r10, r2, 0 | 	and r6, r6, r5
	and r8, r7, r8 | 	and r2, r3, r10 | 	add r11, r1, r4
	sw r8, -80(r30) | 	addi r8, r30, -56 | 	jal r15, __lshrdi3
	lw r8, -56(r30) | 	addi r9, r0, 1 | 	lw r10, -80(r30)
	and r8, r8, r9 | 	lw r3, -76(r30)
	sw r8, 0(r3) | 	bne r10, r7, .Lsf_BB39_9
# %bb.5:
	addi r8, r0, 0 | 	or r9, r6, r2
	sw r8, 8(r3) | 	beq r9, r8, .Lsf_BB39_7
# %bb.6:
	addi r8, r0, 3 | 	addi r9, r0, -1 | 	addi r10, r0, 0
	sw r8, 4(r3)
	lw r8, -84(r30)
	lw r8, 16(r8)
	add r11, r8, r9 | 	addi r9, r0, 4 | 	addi r8, r30, -72
	or r1, r8, r9 | 	addi r9, r0, 1 | 	jal r15, __ashldi3
	lw r8, 0(r1) | 	lw r9, -72(r30)
	or r9, r9, r6 | 	or r8, r8, r2
	sw r8, 20(r3) | 	sw r9, 16(r3) | 	jal r0, .Lsf_BB39_28
.Lsf_BB39_9:
	addi r8, r0, 0
	bne r10, r8, .Lsf_BB39_27
	jal r0, .Lsf_BB39_10
.Lsf_BB39_27:
	addi r9, r0, 1 | 	sw r10, 8(r3) | 	addi r10, r0, -1
	sw r9, 4(r3)
	lw r8, -84(r30)
	lw r8, 16(r8)
	add r11, r8, r10 | 	addi r10, r0, 4 | 	addi r8, r30, -64
	or r1, r8, r10 | 	addi r10, r0, 0 | 	jal r15, __ashldi3
	lw r8, 0(r1) | 	lw r9, -64(r30)
	or r9, r9, r6 | 	or r8, r8, r2
	sw r8, 20(r3) | 	sw r9, 16(r3)
.Lsf_BB39_28:
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_BB39_1:
	addi r3, r6, 0 | 	jal r0, .Lsf_BB39_4
.Lsf_BB39_10:
	or r8, r6, r2 | 	addi r9, r0, 0
	bne r8, r9, .Lsf_BB39_12
	jal r0, .Lsf_BB39_11
.Lsf_BB39_12:
	addi r8, r0, 1
	sw r8, 4(r3) | 	addi r8, r0, 0
	beq r2, r8, .Lsf_BB39_16
# %bb.13:
	addi r8, r0, 0 | 	lw r11, -84(r30)
	blt r2, r8, .Lsf_BB39_20
# %bb.14:                               # %.preheader1
	addi r8, r0, 0 | 	addi r9, r2, 0
.Lsf_BB39_15:                              # =>This Inner Loop Header: Depth=1
	addi r10, r0, 1
	sll r9, r9, r10 | 	add r8, r8, r10 | 	addi r10, r0, -1
	blt r10, r9, .Lsf_BB39_15
	jal r0, .Lsf_BB39_20
.Lsf_BB39_11:
	addi r8, r0, 0
	sw r8, 4(r3) | 	sw r8, 8(r3) | 	jal r0, .Lsf_BB39_8
.Lsf_BB39_7:
	addi r8, r0, 2
	sw r8, 4(r3) | 	addi r8, r0, 0
.Lsf_BB39_8:
	sw r8, 20(r3) | 	sw r8, 16(r3) | 	jal r0, .Lsf_BB39_28
.Lsf_BB39_16:
	addi r9, r0, 0 | 	addi r8, r0, 64 | 	lw r11, -84(r30)
	beq r6, r9, .Lsf_BB39_20
# %bb.17:
	addi r9, r0, 0 | 	addi r8, r0, 32
	blt r6, r9, .Lsf_BB39_20
# %bb.18:                               # %.preheader
	addi r8, r0, 32 | 	addi r9, r6, 0
.Lsf_BB39_19:                              # =>This Inner Loop Header: Depth=1
	addi r10, r0, 1
	sll r9, r9, r10 | 	add r8, r8, r10 | 	addi r10, r0, -1
	blt r10, r9, .Lsf_BB39_19
.Lsf_BB39_20:
	lw r9, 16(r11) | 	addi r10, r0, 1
	add r8, r9, r8 | 	addi r9, r0, -64
	add r9, r8, r9
	blt r9, r10, .Lsf_BB39_21
# %bb.22:
	addi r10, r0, 0 | 	addi r12, r0, 63
	addi r11, r10, 0 | 	bltu r12, r9, .Lsf_BB39_26
# %bb.23:
	addi r10, r0, 32
	bltu r9, r10, .Lsf_BB39_25
# %bb.24:
	addi r9, r0, -96 | 	addi r10, r0, 0
	add r9, r8, r9
	sll r11, r6, r9 | 	jal r0, .Lsf_BB39_26
.Lsf_BB39_21:
	addi r10, r6, 0 | 	addi r11, r2, 0 | 	jal r0, .Lsf_BB39_26
.Lsf_BB39_25:
	addi r11, r0, -1 | 	addi r12, r0, 31 | 	addi r10, r0, 1
	xor r11, r9, r11 | 	srl r10, r6, r10
	and r11, r11, r12
	srl r10, r10, r11 | 	and r11, r9, r12
	sll r11, r2, r11
	or r11, r11, r10 | 	sll r10, r6, r9
.Lsf_BB39_26:
	addi r9, r0, 65 | 	sw r10, 16(r3) | 	sw r11, 20(r3)
	sub r8, r9, r8
	sw r8, 8(r3) | 	jal r0, .Lsf_BB39_28
.Lsf_func_end39:
	.size	sf_fp_unpack, .Lsf_func_end39-sf_fp_unpack
                                        # -- End function
	.p2align	2                               # -- Begin function sf_fp_pack
	.type	sf_fp_pack,@function
sf_fp_pack:                                # @sf_fp_pack
# %bb.0:
	win 1
	addi r8, r0, 0 | 	addi r14, r30, -112 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	sw r3, -12(r30) | 	sw r4, -16(r30) | 	addi r4, r26, 0 | 	addi r3, r29, 0
	sw r5, -20(r30) | 	sw r6, -24(r30)
	sw r7, -28(r30) | 	sw r25, -96(r30)
	sw r24, -92(r30) | 	blt r8, r4, .Lsf_BB40_7
# %bb.1:
	addi r8, r0, 1
	sub r5, r8, r4 | 	addi r8, r0, 64
	bltu r5, r8, .Lsf_BB40_3
# %bb.2:
	or r8, r27, r28 | 	addi r28, r0, 0
	sub r8, r8, r28 | 	addi r4, r28, 0
	sltu r27, r0, r8 | 	jal r0, .Lsf_BB40_7
.Lsf_BB40_3:
	addi r11, r5, 0 | 	addi r2, r0, -1 | 	addi r1, r28, 0 | 	addi r6, r27, 0
	addi r10, r2, 0 | 	addi r9, r0, 4 | 	addi r8, r30, -40
	or r7, r8, r9 | 	addi r9, r2, 0 | 	jal r15, __ashldi3
	addi r11, r0, 32 | 	addi r28, r1, 0 | 	addi r10, r6, 0 | 	lw r8, 0(r7)
	pcmp.r p1, r5, r11, ltu | 	lw r9, -40(r30) | 	xor r8, r8, r2
	addi r12, r0, -1 ? p1 | 	addi r13, r0, 31 ? p1 | 	addi r11, r0, 1 ? p1 | 	xor r9, r9, r2
	xor r12, r5, r12 ? p1 | 	sll r11, r28, r11 ? p1 | 	and r8, r8, r28 | 	srl r28, r28, r5 ? p1
	and r12, r12, r13 ? p1 | 	and r9, r9, r10
	sll r11, r11, r12 ? p1 | 	and r12, r5, r13 ? p1
	srl r10, r10, r12 ? p1
	or r10, r11, r10 ? p1
	addi r10, r0, -31 ? !p1
	sub r10, r10, r4 ? !p1
	srl r10, r28, r10 ? !p1 | 	addi r28, r0, 0 ? !p1 | 	jal r0, .Lsf_BB40_6
.Lsf_BB40_6:
	or r8, r9, r8 | 	addi r4, r0, 0
	sub r8, r8, r4
	sltu r8, r0, r8
	or r27, r10, r8
.Lsf_BB40_7:
	addi r8, r0, 8 | 	addi r10, r0, 24
	srl r9, r27, r8 | 	sll r10, r28, r10 | 	srl r5, r28, r8 | 	addi r8, r0, 255
	and r8, r27, r8 | 	or r6, r9, r10 | 	addi r9, r0, 128
	bltu r9, r8, .Lsf_BB40_10
# %bb.8:
	addi r9, r0, 256 | 	addi r10, r0, 0
	and r9, r27, r9
	beq r9, r10, .Lsf_BB40_11
# %bb.9:
	addi r9, r0, 128
	bne r8, r9, .Lsf_BB40_11
.Lsf_BB40_10:
	addi r8, r0, 1
	add r6, r6, r8 | 	addi r8, r0, 0
	sub r8, r6, r8
	sltiu r8, r8, 1
	add r5, r5, r8
.Lsf_BB40_11:
	addi r8, r0, 0
	bne r4, r8, .Lsf_BB40_13
	jal r0, .Lsf_BB40_12
.Lsf_BB40_13:
	addi r9, r0, 4 | 	addi r8, r30, -48 | 	lw r11, 16(r3) | 	addi r10, r5, 0
	or r1, r8, r9 | 	addi r9, r6, 0 | 	jal r15, __lshrdi3
	lw r8, 0(r1) | 	lw r9, -48(r30)
	or r8, r9, r8 | 	addi r9, r0, 0
	beq r8, r9, .Lsf_BB40_15
# %bb.14:
	addi r8, r0, 1 | 	addi r10, r0, 31
	srl r9, r6, r8 | 	sll r10, r5, r10 | 	srl r5, r5, r8 | 	add r4, r4, r8
	or r6, r9, r10
.Lsf_BB40_15:
	lw r8, 4(r3) | 	lw r2, 12(r3) | 	addi r9, r0, 4 | 	addi r10, r0, 0
	lw r7, 0(r3)
	add r11, r8, r7 | 	addi r8, r30, -64
	or r1, r8, r9 | 	lw r9, -96(r30) | 	jal r15, __ashldi3
	lw r3, 0(r1) | 	lw r1, -64(r30) | 	blt r4, r2, .Lsf_BB40_17
	jal r0, .Lsf_BB40_16
.Lsf_BB40_17:
	addi r9, r0, 4 | 	addi r8, r30, -80 | 	sw r3, -96(r30) | 	addi r2, r0, 0
	or r3, r8, r9 | 	addi r9, r4, 0 | 	addi r10, r2, 0 | 	addi r11, r7, 0
	jal r15, __ashldi3
	lw r3, 0(r3) | 	lw r4, -80(r30) | 	beq r7, r2, .Lsf_BB40_18
# %bb.19:
	addi r2, r0, -1 | 	addi r9, r0, 63 | 	lw r10, -96(r30)
	addi r8, r2, 0 | 	bltu r9, r7, .Lsf_BB40_21
# %bb.20:
	addi r9, r0, 4 | 	addi r8, r30, -88 | 	addi r2, r0, -1 | 	addi r11, r7, 0
	or r9, r8, r9 | 	addi r10, r2, 0
	sw r9, -100(r30) | 	addi r9, r2, 0 | 	jal r15, __ashldi3
	lw r8, -100(r30) | 	lw r9, -88(r30)
	lw r8, 0(r8) | 	lw r10, -96(r30)
	xor r8, r8, r2 | 	xor r2, r9, r2
.Lsf_BB40_21:
	and r9, r2, r6 | 	and r8, r8, r5
	or r8, r3, r8 | 	or r9, r4, r9
	or r9, r9, r1 | 	or r8, r8, r10
.Lsf_BB40_22:
	lw r10, -92(r30)
	sw r9, 0(r10) | 	sw r8, 4(r10)
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_BB40_16:
	addi r9, r0, 4 | 	addi r8, r30, -72 | 	addi r10, r0, 0 | 	addi r11, r7, 0
	or r4, r8, r9 | 	addi r9, r2, 0 | 	jal r15, __ashldi3
	lw r8, 0(r4) | 	lw r9, -72(r30)
	or r8, r3, r8 | 	or r9, r1, r9 | 	jal r0, .Lsf_BB40_22
.Lsf_BB40_12:
	addi r9, r0, 4 | 	addi r8, r30, -56 | 	addi r10, r5, 0 | 	lw r11, 0(r3)
	or r1, r8, r9 | 	addi r9, r6, 0 | 	jal r15, __lshrdi3
	lw r8, 0(r1) | 	lw r9, -56(r30)
	or r8, r9, r8 | 	addi r9, r0, 0
	pcmp.r p1, r8, r9, ne | 	sub r10, r8, r9
	sltu r4, r0, r10 | 	psel r5, r9, r5, p1 | 	pcmp.r p1, r8, r9, ne
	psel r6, r9, r6, p1 | 	jal r0, .Lsf_BB40_15
.Lsf_BB40_18:
	addi r8, r2, 0 | 	lw r10, -96(r30) | 	jal r0, .Lsf_BB40_21
.Lsf_func_end40:
	.size	sf_fp_pack, .Lsf_func_end40-sf_fp_pack
                                        # -- End function
	.globl	__truncdfsf2                    # -- Begin function __truncdfsf2
	.p2align	2
	.type	__truncdfsf2,@function
__truncdfsf2:                           # @__truncdfsf2
# %bb.0:
	win 1
	sw r1, -4(r30) | 	addi r1, r25, 0 | 	sw r2, -8(r30) | 	addi r2, r24, 0
	addi r8, r2, 0 | 	sw r3, -12(r30) | 	addi r3, r30, -40 | 	addi r9, r1, 0
	auipc_hi r10, sf_FMT64 | 	addi r14, r30, -48 | 	addi r11, r3, 0
	addi_lo r10, r10, sf_FMT64 | 	jal r15, sf_fp_unpack
	addi r8, r0, 4 | 	addi r9, r0, 0
	or r8, r3, r8
	lw r8, 0(r8)
	beq r8, r9, .Lsf_BB41_6
# %bb.1:
	addi r9, r0, 2
	beq r8, r9, .Lsf_BB41_4
# %bb.2:
	addi r9, r0, 3
	bne r8, r9, .Lsf_BB41_7
# %bb.3:
	addi r9, r0, 3 | 	addi r8, r0, 29
	sll r9, r1, r9 | 	srl r8, r2, r8
	or r8, r8, r9 | 	lui r9, 512
	addi r10, r9, 0 | 	addi r9, r9, -1
	or r9, r9, r10 | 	addi r10, r0, 31
	and r8, r8, r9 | 	lw r9, -40(r30)
	sll r9, r9, r10
	or r8, r9, r8 | 	lui r9, 523264 | 	jal r0, .Lsf_BB41_5
.Lsf_BB41_4:
	lw r8, -40(r30) | 	addi r9, r0, 31
	sll r8, r8, r9 | 	lui r9, 522240
.Lsf_BB41_5:
	addi r9, r9, 0
	or r24, r8, r9 | 	jal r0, .Lsf_BB41_8
.Lsf_BB41_6:
	lw r8, -40(r30) | 	addi r9, r0, 31
	sll r24, r8, r9 | 	jal r0, .Lsf_BB41_8
.Lsf_BB41_7:
	addi r9, r0, -896 | 	lw r8, -32(r30) | 	addi r11, r0, 11 | 	addi r12, r0, 21
	add r10, r8, r9 | 	lw r9, -20(r30) | 	lw r8, -24(r30)
	sll r11, r9, r11 | 	srl r13, r8, r12 | 	srl r12, r9, r12 | 	lui r9, 512
	addi r9, r9, -1 | 	or r11, r13, r11 | 	auipc_hi r13, sf_FMT32
	and r8, r8, r9 | 	addi r9, r0, 0 | 	addi_lo r13, r13, sf_FMT32
	sub r8, r8, r9 | 	lw r9, -40(r30)
	sltu r8, r0, r8
	or r11, r11, r8 | 	addi r8, r30, -48 | 	jal r15, sf_fp_pack
	lw r24, -48(r30)
.Lsf_BB41_8:
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end41:
	.size	__truncdfsf2, .Lsf_func_end41-__truncdfsf2
                                        # -- End function
	.globl	__floatsisf                     # -- Begin function __floatsisf
	.p2align	2
	.type	__floatsisf,@function
__floatsisf:                            # @__floatsisf
# %bb.0:
	win 1
	addi r8, r0, 0 | 	addi r14, r30, -16 | 	sw r1, -4(r30)
	beq r24, r8, .Lsf_BB42_2
# %bb.1:
	addi r8, r0, 31 | 	addi r1, r24, 0 | 	auipc_hi r11, sf_FMT32 | 	addi r10, r0, 0
	sra r8, r24, r8 | 	addi_lo r11, r11, sf_FMT32
	xor r9, r24, r8
	sub r9, r9, r8 | 	addi r8, r30, -16 | 	jal r15, sf_fp_from_u64
	lui r9, 524288 | 	lw r8, -16(r30)
	addi r9, r9, 0
	and r9, r1, r9
	or r8, r8, r9
.Lsf_BB42_2:
	addi r24, r8, 0 | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end42:
	.size	__floatsisf, .Lsf_func_end42-__floatsisf
                                        # -- End function
	.globl	__floatunsisf                   # -- Begin function __floatunsisf
	.p2align	2
	.type	__floatunsisf,@function
__floatunsisf:                          # @__floatunsisf
# %bb.0:
	win 1
	auipc_hi r11, sf_FMT32 | 	addi r14, r30, -16 | 	addi r8, r30, -8 | 	addi r10, r0, 0
	addi_lo r11, r11, sf_FMT32 | 	addi r9, r24, 0 | 	jal r15, sf_fp_from_u64
	lw r24, -8(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end43:
	.size	__floatunsisf, .Lsf_func_end43-__floatunsisf
                                        # -- End function
	.p2align	2                               # -- Begin function sf_fp_from_u64
	.type	sf_fp_from_u64,@function
sf_fp_from_u64:                            # @sf_fp_from_u64
# %bb.0:
	win 1
	or r9, r25, r26 | 	addi r8, r0, 0 | 	addi r14, r30, -64 | 	sw r1, -4(r30)
	sw r2, -8(r30) | 	sw r3, -12(r30) | 	addi r1, r24, 0
	sw r4, -16(r30) | 	sw r5, -20(r30)
	sw r6, -24(r30) | 	sw r7, -28(r30) | 	beq r9, r8, .Lsf_BB44_1
# %bb.2:
	addi r8, r0, 0
	beq r26, r8, .Lsf_BB44_6
# %bb.3:
	addi r8, r0, 0
	blt r26, r8, .Lsf_BB44_10
# %bb.4:                                # %.preheader1
	addi r8, r0, 0 | 	addi r9, r26, 0
.Lsf_BB44_5:                               # =>This Inner Loop Header: Depth=1
	addi r10, r0, 1
	sll r9, r9, r10 | 	add r8, r8, r10 | 	addi r10, r0, -1
	blt r10, r9, .Lsf_BB44_5
	jal r0, .Lsf_BB44_10
.Lsf_BB44_1:
	addi r9, r8, 0 | 	jal r0, .Lsf_BB44_27
.Lsf_BB44_6:
	addi r9, r0, 0 | 	addi r8, r0, 64
	beq r25, r9, .Lsf_BB44_10
# %bb.7:
	addi r9, r0, 0 | 	addi r8, r0, 32
	blt r25, r9, .Lsf_BB44_10
# %bb.8:                                # %.preheader
	addi r8, r0, 32 | 	addi r9, r25, 0
.Lsf_BB44_9:                               # =>This Inner Loop Header: Depth=1
	addi r10, r0, 1
	sll r9, r9, r10 | 	add r8, r8, r10 | 	addi r10, r0, -1
	blt r10, r9, .Lsf_BB44_9
.Lsf_BB44_10:
	addi r9, r0, 63 | 	addi r11, r0, 7
	sub r8, r9, r8 | 	lw r9, 8(r27)
	add r10, r9, r8 | 	lw r9, 16(r27)
	add r9, r9, r11
	blt r9, r8, .Lsf_BB44_17
	jal r0, .Lsf_BB44_11
.Lsf_BB44_17:
	sub r11, r8, r9 | 	addi r12, r0, 1
	blt r11, r12, .Lsf_BB44_22
# %bb.18:
	addi r9, r0, 63 | 	addi r8, r0, -1 | 	addi r3, r0, 0
	bltu r9, r11, .Lsf_BB44_19
	jal r0, .Lsf_BB44_20
.Lsf_BB44_19:
	addi r12, r3, 0 | 	addi r9, r8, 0 | 	jal r0, .Lsf_BB44_25
.Lsf_BB44_11:
	sub r8, r9, r8 | 	addi r9, r0, 1 | 	addi r11, r25, 0 | 	addi r12, r26, 0
	blt r8, r9, .Lsf_BB44_26
# %bb.12:
	addi r11, r0, 0 | 	addi r9, r0, 63
	addi r12, r11, 0 | 	bltu r9, r8, .Lsf_BB44_26
# %bb.13:
	addi r9, r0, 32
	bltu r8, r9, .Lsf_BB44_15
# %bb.14:
	addi r9, r0, -32 | 	addi r11, r0, 0
	add r8, r8, r9
	sll r12, r25, r8 | 	jal r0, .Lsf_BB44_26
.Lsf_BB44_22:
	addi r11, r0, 0 | 	addi r12, r0, -1 | 	pcmp.r p1, r8, r9, ne | 	addi r3, r25, 0
	psel r8, r12, r11, p1 | 	addi r12, r26, 0
	addi r9, r8, 0 | 	jal r0, .Lsf_BB44_25
.Lsf_BB44_20:
	addi r8, r0, 32 | 	sw r10, -52(r30) | 	sw r27, -56(r30)
	pcmp.r p1, r11, r8, ltu
	addi r9, r0, -1 ? p1 | 	addi r8, r0, 1 ? p1 | 	addi r10, r0, 31 ? p1 | 	addi r6, r25, 0 ? p1
	xor r9, r11, r9 ? p1 | 	sll r8, r26, r8 ? p1 | 	addi r7, r26, 0 ? p1 | 	srl r4, r26, r11 ? p1
	and r9, r9, r10 ? p1 | 	addi r6, r25, 0 ? !p1 | 	addi r7, r26, 0 ? !p1 | 	addi r4, r0, 0 ? !p1
	sll r8, r8, r9 ? p1 | 	and r9, r11, r10 ? p1
	srl r9, r25, r9 ? p1
	or r3, r8, r9 ? p1 | 	addi r8, r0, -32 ? !p1
	add r8, r11, r8 ? !p1
	srl r3, r26, r8 ? !p1 | 	jal r0, .Lsf_BB44_24
.Lsf_BB44_15:
	addi r11, r0, -1 | 	addi r12, r0, 31 | 	addi r9, r0, 1
	xor r11, r8, r11 | 	srl r9, r25, r9
	and r11, r11, r12
	srl r9, r9, r11 | 	and r11, r8, r12
	sll r11, r26, r11
	or r12, r11, r9 | 	sll r11, r25, r8
# %bb.16:
	jal r0, .Lsf_BB44_26
.Lsf_BB44_24:
	addi r9, r0, 4 | 	addi r8, r30, -40 | 	addi r2, r0, -1
	or r5, r8, r9 | 	addi r10, r2, 0 | 	addi r9, r2, 0 | 	jal r15, __ashldi3
	lw r8, 0(r5) | 	lw r10, -40(r30) | 	addi r25, r6, 0 | 	addi r26, r7, 0
	xor r9, r8, r2 | 	xor r8, r10, r2 | 	lw r27, -56(r30) | 	lw r10, -52(r30)
	addi r12, r4, 0
.Lsf_BB44_25:
	and r8, r8, r25 | 	and r9, r9, r26
	or r8, r8, r9 | 	addi r9, r0, 0
	sub r8, r8, r9
	sltu r8, r0, r8
	or r11, r3, r8
.Lsf_BB44_26:
	addi r9, r0, 4 | 	addi r8, r30, -48 | 	addi r13, r27, 0
	or r2, r8, r9 | 	addi r9, r0, 0 | 	jal r15, sf_fp_pack
	lw r9, 0(r2) | 	lw r8, -48(r30)
.Lsf_BB44_27:
	sw r8, 0(r1) | 	sw r9, 4(r1)
	lw r7, -28(r30) | 	lw r6, -24(r30)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end44:
	.size	sf_fp_from_u64, .Lsf_func_end44-sf_fp_from_u64
                                        # -- End function
	.globl	__floatsidf                     # -- Begin function __floatsidf
	.p2align	2
	.type	__floatsidf,@function
__floatsidf:                            # @__floatsidf
# %bb.0:
	win 1
	addi r8, r0, 0 | 	addi r14, r30, -32 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	sw r3, -12(r30) | 	addi r1, r24, 0 | 	beq r25, r8, .Lsf_BB45_1
# %bb.2:
	addi r8, r0, 31 | 	addi r10, r0, 4 | 	auipc_hi r11, sf_FMT64
	sra r8, r25, r8 | 	addi_lo r11, r11, sf_FMT64
	xor r9, r25, r8
	sub r9, r9, r8 | 	lui r8, 524288
	addi r8, r8, 0
	and r2, r25, r8 | 	addi r8, r30, -24
	or r3, r8, r10 | 	addi r10, r0, 0 | 	jal r15, sf_fp_from_u64
	lw r9, 0(r3) | 	lw r8, -24(r30)
	or r9, r9, r2
.Lsf_BB45_3:
	sw r8, 0(r1) | 	sw r9, 4(r1)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_BB45_1:
	addi r9, r8, 0 | 	jal r0, .Lsf_BB45_3
.Lsf_func_end45:
	.size	__floatsidf, .Lsf_func_end45-__floatsidf
                                        # -- End function
	.globl	__floatunsidf                   # -- Begin function __floatunsidf
	.p2align	2
	.type	__floatunsidf,@function
__floatunsidf:                          # @__floatunsidf
# %bb.0:
	win 1
	addi r9, r0, 4 | 	addi r8, r30, -16 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	or r2, r8, r9 | 	addi r9, r25, 0 | 	addi r1, r24, 0 | 	auipc_hi r11, sf_FMT64
	addi r14, r30, -16 | 	addi_lo r11, r11, sf_FMT64 | 	addi r10, r0, 0 | 	jal r15, sf_fp_from_u64
	lw r8, 0(r2) | 	lw r9, -16(r30)
	sw r9, 0(r1) | 	sw r8, 4(r1)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end46:
	.size	__floatunsidf, .Lsf_func_end46-__floatunsidf
                                        # -- End function
	.globl	__floatdisf                     # -- Begin function __floatdisf
	.p2align	2
	.type	__floatdisf,@function
__floatdisf:                            # @__floatdisf
# %bb.0:
	win 1
	or r9, r24, r25 | 	addi r8, r0, 0 | 	addi r14, r30, -16 | 	sw r1, -4(r30)
	beq r9, r8, .Lsf_BB47_2
# %bb.1:
	addi r8, r0, 0 | 	addi r1, r25, 0 | 	auipc_hi r11, sf_FMT32
	sub r9, r8, r24 | 	pcmp.r p1, r25, r8, lt | 	sub r10, r24, r8 | 	addi_lo r11, r11, sf_FMT32
	psel r9, r9, r24, p1 | 	sltu r10, r0, r10 | 	pcmp.r p1, r25, r8, lt
	add r10, r25, r10
	sub r10, r8, r10 | 	addi r8, r30, -16
	psel r10, r10, r25, p1 | 	jal r15, sf_fp_from_u64
	lui r9, 524288 | 	lw r8, -16(r30)
	addi r9, r9, 0
	and r9, r1, r9
	or r8, r8, r9
.Lsf_BB47_2:
	addi r24, r8, 0 | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end47:
	.size	__floatdisf, .Lsf_func_end47-__floatdisf
                                        # -- End function
	.globl	__floatundisf                   # -- Begin function __floatundisf
	.p2align	2
	.type	__floatundisf,@function
__floatundisf:                          # @__floatundisf
# %bb.0:
	win 1
	auipc_hi r11, sf_FMT32 | 	addi r14, r30, -16 | 	addi r8, r30, -8 | 	addi r10, r25, 0
	addi_lo r11, r11, sf_FMT32 | 	addi r9, r24, 0 | 	jal r15, sf_fp_from_u64
	lw r24, -8(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end48:
	.size	__floatundisf, .Lsf_func_end48-__floatundisf
                                        # -- End function
	.globl	__floatdidf                     # -- Begin function __floatdidf
	.p2align	2
	.type	__floatdidf,@function
__floatdidf:                            # @__floatdidf
# %bb.0:
	win 1
	or r9, r25, r26 | 	addi r8, r0, 0 | 	addi r14, r30, -32 | 	sw r1, -4(r30)
	sw r2, -8(r30) | 	sw r3, -12(r30) | 	addi r1, r24, 0 | 	beq r9, r8, .Lsf_BB49_1
# %bb.2:
	addi r8, r0, 0 | 	addi r11, r0, 4
	sub r10, r25, r8 | 	sub r9, r8, r25 | 	pcmp.r p1, r26, r8, lt
	sltu r10, r0, r10 | 	psel r9, r9, r25, p1 | 	pcmp.r p1, r26, r8, lt
	add r10, r26, r10
	sub r10, r8, r10 | 	lui r8, 524288
	addi r8, r8, 0 | 	psel r10, r10, r26, p1
	and r2, r26, r8 | 	addi r8, r30, -24
	or r3, r8, r11 | 	auipc_hi r11, sf_FMT64
	addi_lo r11, r11, sf_FMT64 | 	jal r15, sf_fp_from_u64
	lw r9, 0(r3) | 	lw r8, -24(r30)
	or r9, r9, r2
.Lsf_BB49_3:
	sw r8, 0(r1) | 	sw r9, 4(r1)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_BB49_1:
	addi r9, r8, 0 | 	jal r0, .Lsf_BB49_3
.Lsf_func_end49:
	.size	__floatdidf, .Lsf_func_end49-__floatdidf
                                        # -- End function
	.globl	__floatundidf                   # -- Begin function __floatundidf
	.p2align	2
	.type	__floatundidf,@function
__floatundidf:                          # @__floatundidf
# %bb.0:
	win 1
	addi r9, r0, 4 | 	addi r8, r30, -16 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	or r2, r8, r9 | 	addi r9, r25, 0 | 	addi r1, r24, 0 | 	auipc_hi r11, sf_FMT64
	addi r14, r30, -16 | 	addi_lo r11, r11, sf_FMT64 | 	addi r10, r26, 0 | 	jal r15, sf_fp_from_u64
	lw r8, 0(r2) | 	lw r9, -16(r30)
	sw r9, 0(r1) | 	sw r8, 4(r1)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end50:
	.size	__floatundidf, .Lsf_func_end50-__floatundidf
                                        # -- End function
	.globl	__fixsfsi                       # -- Begin function __fixsfsi
	.p2align	2
	.type	__fixsfsi,@function
__fixsfsi:                              # @__fixsfsi
# %bb.0:
	win 1
	auipc_hi r11, sf_FMT32 | 	addi r14, r30, -16 | 	addi r8, r30, -8 | 	addi r10, r0, 0
	addi_lo r11, r11, sf_FMT32 | 	addi r12, r0, 1 | 	addi r13, r0, 32 | 	addi r9, r24, 0
	jal r15, sf_fp_to_int
	lw r24, -8(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end51:
	.size	__fixsfsi, .Lsf_func_end51-__fixsfsi
                                        # -- End function
	.p2align	2                               # -- Begin function sf_fp_to_int
	.type	sf_fp_to_int,@function
sf_fp_to_int:                              # @sf_fp_to_int
# %bb.0:
	win 1
	addi r8, r25, 0 | 	sw r1, -4(r30) | 	sw r2, -8(r30) | 	addi r9, r26, 0
	sw r3, -12(r30) | 	sw r4, -16(r30) | 	addi r4, r27, 0 | 	addi r14, r30, -48
	sw r5, -20(r30) | 	addi r5, r30, -48 | 	addi r10, r4, 0 | 	addi r2, r29, 0
	addi r3, r28, 0 | 	addi r1, r24, 0 | 	addi r11, r5, 0 | 	jal r15, sf_fp_unpack
	addi r8, r0, 4 | 	addi r9, r0, 0
	or r8, r5, r8 | 	addi r10, r9, 0
	lw r12, 0(r8)
	beq r12, r9, .Lsf_BB52_25
# %bb.1:
	addi r8, r0, 3
	beq r12, r8, .Lsf_BB52_25
# %bb.2:
	addi r9, r0, 0 | 	lw r8, -48(r30)
	bne r3, r9, .Lsf_BB52_4
# %bb.3:
	addi r11, r0, 0 | 	addi r10, r9, 0
	bne r8, r11, .Lsf_BB52_25
.Lsf_BB52_4:
	addi r9, r0, 0 | 	addi r13, r0, 2 | 	addi r11, r0, 1
	addi r10, r9, 0 | 	beq r12, r13, .Lsf_BB52_20
# %bb.5:
	lw r10, 8(r4) | 	lw r9, 16(r4) | 	addi r11, r0, -1
	add r10, r10, r9 | 	lw r13, -40(r30)
	add r16, r10, r11 | 	addi r10, r0, 0
	sub r12, r13, r16
	blt r12, r10, .Lsf_BB52_14
# %bb.6:
	addi r10, r0, 63 | 	add r17, r12, r9 | 	addi r9, r0, 0 | 	addi r11, r0, 1
	bltu r10, r12, .Lsf_BB52_7
# %bb.8:
	addi r18, r0, 64 | 	addi r10, r9, 0
	blt r18, r17, .Lsf_BB52_20
# %bb.9:
	lw r10, -28(r30) | 	lw r9, -32(r30) | 	addi r11, r0, 0 | 	beq r13, r16, .Lsf_BB52_20
# %bb.10:
	addi r11, r0, 32
	bltu r12, r11, .Lsf_BB52_12
# %bb.11:
	addi r10, r0, -32 | 	addi r11, r0, 0
	add r10, r12, r10
	sll r10, r9, r10 | 	addi r9, r0, 0 | 	jal r0, .Lsf_BB52_20
.Lsf_BB52_14:
	addi r10, r0, -63 | 	addi r9, r0, 0
	bltu r12, r10, .Lsf_BB52_15
	jal r0, .Lsf_BB52_16
.Lsf_BB52_15:
	addi r10, r9, 0 | 	addi r11, r9, 0 | 	jal r0, .Lsf_BB52_20
.Lsf_BB52_16:
	addi r9, r0, 0 | 	addi r13, r0, 32 | 	lw r10, -28(r30)
	sub r11, r9, r12 | 	lw r9, -32(r30)
	pcmp.r p1, r11, r13, ltu
	addi r13, r0, -1 ? p1 | 	addi r16, r0, 31 ? p1 | 	addi r12, r0, 1 ? p1
	xor r13, r11, r13 ? p1 | 	sll r12, r10, r12 ? p1 | 	srl r10, r10, r11 ? p1
	and r13, r13, r16 ? p1
	sll r12, r12, r13 ? p1 | 	and r13, r11, r16 ? p1
	srl r9, r9, r13 ? p1
	or r9, r12, r9 ? p1
	addi r9, r0, -32 ? !p1
	sub r9, r9, r12 ? !p1
	srl r9, r10, r9 ? !p1 | 	addi r10, r0, 0 ? !p1 | 	jal r0, .Lsf_BB52_19
.Lsf_BB52_7:
	addi r10, r9, 0 | 	jal r0, .Lsf_BB52_20
.Lsf_BB52_12:
	addi r13, r0, -1 | 	addi r16, r0, 31 | 	addi r11, r0, 1
	xor r13, r12, r13 | 	srl r11, r9, r11 | 	sll r9, r9, r12
	and r13, r13, r16
	srl r11, r11, r13 | 	and r13, r12, r16
	sll r10, r10, r13
	or r10, r10, r11
# %bb.13:
	addi r11, r0, 0 | 	jal r0, .Lsf_BB52_20
.Lsf_BB52_19:
	addi r11, r0, 0
.Lsf_BB52_20:
	addi r21, r0, 0 | 	lui r16, 524288 | 	addi r23, r0, 32 | 	addi r17, r0, -1
	pcmp.r p1, r3, r21, eq | 	sub r12, r3, r21 | 	addi r19, r16, -1
	sltu r13, r0, r12 | 	addi r12, r16, 0 | 	addi r16, r0, 31
	add r18, r12, r17 | 	or r20, r12, r19 | 	sll r22, r13, r16 | 	add r13, r12, r12
	slt r16, r17, r13 | 	psel r18, r20, r18, p1 | 	pcmp.r p1, r3, r21, eq
	add r16, r16, r19 | 	psel r13, r21, r13, p1 | 	pcmp.r p1, r3, r21, eq
	psel r16, r21, r16, p1 | 	pcmp.r p1, r3, r21, eq
	psel r19, r17, r19, p1 | 	pcmp.r p1, r3, r21, eq
	psel r20, r17, r20, p1 | 	pcmp.r p1, r2, r23, eq
	psel r17, r21, r19, p1 | 	pcmp.r p1, r2, r23, eq
	psel r18, r18, r20, p1 | 	pcmp.r p1, r2, r23, eq
	psel r19, r22, r13, p1 | 	pcmp.r p1, r2, r23, eq
	psel r22, r21, r16, p1 | 	pcmp.r p1, r8, r21, ne
	psel r20, r19, r18, p1 | 	pcmp.r p1, r8, r21, ne
	psel r19, r22, r17, p1 | 	bne r11, r21, .Lsf_BB52_22
# %bb.21:
	sltu r11, r20, r9 | 	sltu r20, r19, r10 | 	pcmp.r p1, r10, r19, eq | 	addi r19, r0, 1
	xori r11, r11, 1 | 	xori r20, r20, 1
	psel r11, r11, r20, p1
	and r11, r11, r19 | 	addi r19, r0, 0
	bne r11, r19, .Lsf_BB52_23
	jal r0, .Lsf_BB52_22
.Lsf_BB52_23:
	addi r11, r0, 0
	beq r8, r11, .Lsf_BB52_25
# %bb.24:
	addi r8, r0, 0
	sub r11, r8, r9 | 	sub r9, r9, r8
	sltu r9, r0, r9
	add r9, r10, r9
	sub r8, r8, r9 | 	lui r9, 524288
	addi r9, r9, -1
	add r9, r12, r9
	sltu r10, r9, r12 | 	addi r12, r0, 32 | 	and r9, r11, r9
	pcmp.r p1, r2, r12, eq | 	and r10, r8, r10
	psel r9, r9, r11, p1 | 	pcmp.r p1, r2, r12, eq
	psel r10, r10, r8, p1
.Lsf_BB52_25:
	sw r10, 4(r1) | 	sw r9, 0(r1)
	lw r5, -20(r30) | 	lw r4, -16(r30)
	lw r3, -12(r30) | 	lw r2, -8(r30)
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_BB52_22:
	addi r9, r0, 32 | 	addi r10, r0, 0
	pcmp.r p1, r2, r9, eq
	psel r11, r10, r16, p1 | 	pcmp.r p1, r2, r9, eq
	psel r9, r12, r13, p1 | 	pcmp.r p1, r8, r10, ne
	psel r9, r9, r18, p1 | 	pcmp.r p1, r8, r10, ne
	psel r10, r11, r17, p1 | 	jal r0, .Lsf_BB52_25
.Lsf_func_end52:
	.size	sf_fp_to_int, .Lsf_func_end52-sf_fp_to_int
                                        # -- End function
	.globl	__fixunssfsi                    # -- Begin function __fixunssfsi
	.p2align	2
	.type	__fixunssfsi,@function
__fixunssfsi:                           # @__fixunssfsi
# %bb.0:
	win 1
	auipc_hi r11, sf_FMT32 | 	addi r10, r0, 0 | 	addi r14, r30, -16 | 	addi r8, r30, -8
	addi_lo r11, r11, sf_FMT32 | 	addi r13, r0, 32 | 	addi r9, r24, 0 | 	addi r12, r10, 0
	jal r15, sf_fp_to_int
	lw r24, -8(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end53:
	.size	__fixunssfsi, .Lsf_func_end53-__fixunssfsi
                                        # -- End function
	.globl	__fixdfsi                       # -- Begin function __fixdfsi
	.p2align	2
	.type	__fixdfsi,@function
__fixdfsi:                              # @__fixdfsi
# %bb.0:
	win 1
	auipc_hi r11, sf_FMT64 | 	addi r14, r30, -16 | 	addi r8, r30, -8 | 	addi r12, r0, 1
	addi_lo r11, r11, sf_FMT64 | 	addi r13, r0, 32 | 	addi r10, r25, 0 | 	addi r9, r24, 0
	jal r15, sf_fp_to_int
	lw r24, -8(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end54:
	.size	__fixdfsi, .Lsf_func_end54-__fixdfsi
                                        # -- End function
	.globl	__fixunsdfsi                    # -- Begin function __fixunsdfsi
	.p2align	2
	.type	__fixunsdfsi,@function
__fixunsdfsi:                           # @__fixunsdfsi
# %bb.0:
	win 1
	auipc_hi r11, sf_FMT64 | 	addi r14, r30, -16 | 	addi r8, r30, -8 | 	addi r12, r0, 0
	addi_lo r11, r11, sf_FMT64 | 	addi r13, r0, 32 | 	addi r10, r25, 0 | 	addi r9, r24, 0
	jal r15, sf_fp_to_int
	lw r24, -8(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end55:
	.size	__fixunsdfsi, .Lsf_func_end55-__fixunsdfsi
                                        # -- End function
	.globl	__fixsfdi                       # -- Begin function __fixsfdi
	.p2align	2
	.type	__fixsfdi,@function
__fixsfdi:                              # @__fixsfdi
# %bb.0:
	win 1
	addi r9, r0, 4 | 	addi r8, r30, -16 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	or r2, r8, r9 | 	addi r9, r25, 0 | 	addi r1, r24, 0 | 	auipc_hi r11, sf_FMT32
	addi r14, r30, -16 | 	addi_lo r11, r11, sf_FMT32 | 	addi r10, r0, 0 | 	addi r12, r0, 1
	addi r13, r0, 64 | 	jal r15, sf_fp_to_int
	lw r8, 0(r2) | 	lw r9, -16(r30)
	sw r9, 0(r1) | 	sw r8, 4(r1)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end56:
	.size	__fixsfdi, .Lsf_func_end56-__fixsfdi
                                        # -- End function
	.globl	__fixunssfdi                    # -- Begin function __fixunssfdi
	.p2align	2
	.type	__fixunssfdi,@function
__fixunssfdi:                           # @__fixunssfdi
# %bb.0:
	win 1
	addi r9, r0, 4 | 	addi r8, r30, -16 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	or r2, r8, r9 | 	addi r9, r25, 0 | 	addi r1, r24, 0 | 	auipc_hi r11, sf_FMT32
	addi r10, r0, 0 | 	addi r14, r30, -16 | 	addi_lo r11, r11, sf_FMT32 | 	addi r13, r0, 64
	addi r12, r10, 0 | 	jal r15, sf_fp_to_int
	lw r8, 0(r2) | 	lw r9, -16(r30)
	sw r9, 0(r1) | 	sw r8, 4(r1)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end57:
	.size	__fixunssfdi, .Lsf_func_end57-__fixunssfdi
                                        # -- End function
	.globl	__fixdfdi                       # -- Begin function __fixdfdi
	.p2align	2
	.type	__fixdfdi,@function
__fixdfdi:                              # @__fixdfdi
# %bb.0:
	win 1
	addi r9, r0, 4 | 	addi r8, r30, -16 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	or r2, r8, r9 | 	addi r9, r25, 0 | 	addi r1, r24, 0 | 	auipc_hi r11, sf_FMT64
	addi r14, r30, -16 | 	addi_lo r11, r11, sf_FMT64 | 	addi r12, r0, 1 | 	addi r13, r0, 64
	addi r10, r26, 0 | 	jal r15, sf_fp_to_int
	lw r8, 0(r2) | 	lw r9, -16(r30)
	sw r9, 0(r1) | 	sw r8, 4(r1)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end58:
	.size	__fixdfdi, .Lsf_func_end58-__fixdfdi
                                        # -- End function
	.globl	__fixunsdfdi                    # -- Begin function __fixunsdfdi
	.p2align	2
	.type	__fixunsdfdi,@function
__fixunsdfdi:                           # @__fixunsdfdi
# %bb.0:
	win 1
	addi r9, r0, 4 | 	addi r8, r30, -16 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	or r2, r8, r9 | 	addi r9, r25, 0 | 	addi r1, r24, 0 | 	auipc_hi r11, sf_FMT64
	addi r14, r30, -16 | 	addi_lo r11, r11, sf_FMT64 | 	addi r12, r0, 0 | 	addi r13, r0, 64
	addi r10, r26, 0 | 	jal r15, sf_fp_to_int
	lw r8, 0(r2) | 	lw r9, -16(r30)
	sw r9, 0(r1) | 	sw r8, 4(r1)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end59:
	.size	__fixunsdfdi, .Lsf_func_end59-__fixunsdfdi
                                        # -- End function
	.p2align	2                               # -- Begin function sf_fp_cmp_bits
	.type	sf_fp_cmp_bits,@function
sf_fp_cmp_bits:                            # @sf_fp_cmp_bits
# %bb.0:
	win 1
	addi r8, r24, 0 | 	addi r9, r25, 0 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	sw r3, -12(r30) | 	sw r4, -16(r30) | 	addi r4, r27, 0 | 	addi r2, r30, -48
	sw r5, -20(r30) | 	addi r5, r26, 0 | 	sw r6, -24(r30) | 	addi r1, r29, 0
	addi r3, r28, 0 | 	addi r11, r2, 0 | 	addi r14, r30, -80
	addi r10, r3, 0 | 	jal r15, sf_fp_unpack
	addi r8, r5, 0 | 	addi r6, r30, -72 | 	addi r9, r4, 0 | 	addi r10, r3, 0
	addi r11, r6, 0 | 	jal r15, sf_fp_unpack
	addi r8, r0, 0
	sw r8, 0(r1) | 	addi r8, r0, 4
	or r9, r2, r8 | 	or r8, r6, r8
	lw r9, 0(r9) | 	lw r10, 0(r8) | 	addi r8, r0, 3
	beq r9, r8, .Lsf_BB60_2
# %bb.1:
	addi r8, r0, 3
	bne r10, r8, .Lsf_BB60_3
	jal r0, .Lsf_BB60_2
.Lsf_BB60_3:
	or r8, r9, r10 | 	addi r24, r0, 0
	beq r8, r24, .Lsf_BB60_13
# %bb.4:
	lw r8, -48(r30) | 	lw r11, -72(r30)
	beq r8, r11, .Lsf_BB60_6
	jal r0, .Lsf_BB60_5
.Lsf_BB60_6:
	beq r9, r10, .Lsf_BB60_9
	jal r0, .Lsf_BB60_7
.Lsf_BB60_9:
	lw r9, -40(r30) | 	lw r10, -64(r30)
	beq r9, r10, .Lsf_BB60_11
	jal r0, .Lsf_BB60_10
.Lsf_BB60_11:
	lw r9, -32(r30) | 	lw r10, -28(r30) | 	addi r17, r0, 0
	lw r11, -56(r30) | 	lw r12, -52(r30)
	sltu r13, r10, r12 | 	sltu r16, r9, r11 | 	pcmp.r p1, r10, r12, eq | 	sltu r9, r11, r9
	psel r13, r16, r13, p1 | 	addi r16, r0, -1
	pcmp.r p1, r13, r17, ne
	psel r13, r16, r17, p1 | 	sltu r16, r12, r10 | 	pcmp.r p1, r10, r12, eq | 	addi r10, r0, 1
	psel r9, r9, r16, p1
	pcmp.r p1, r9, r17, ne
	psel r11, r10, r13, p1
.Lsf_BB60_12:
	addi r9, r0, 0
	sub r10, r9, r11 | 	pcmp.r p1, r8, r9, eq
	psel r24, r11, r10, p1
.Lsf_BB60_13:
	lw r6, -24(r30) | 	lw r5, -20(r30)
	lw r4, -16(r30) | 	lw r3, -12(r30)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_BB60_2:
	addi r8, r0, 1 | 	addi r24, r0, 0
	sw r8, 0(r1) | 	jal r0, .Lsf_BB60_13
.Lsf_BB60_5:
	addi r11, r0, 0 | 	addi r9, r0, -1 | 	addi r10, r0, 1
	pcmp.r p1, r8, r11, eq
	psel r24, r10, r9, p1 | 	jal r0, .Lsf_BB60_13
.Lsf_BB60_7:
	addi r12, r0, 2 | 	addi r11, r0, 1
	beq r9, r12, .Lsf_BB60_12
# %bb.8:
	addi r11, r0, 1 | 	addi r13, r0, 2 | 	addi r12, r0, -1
	pcmp.r p1, r10, r13, eq
	psel r10, r12, r11, p1 | 	addi r11, r0, 0
	pcmp.r p1, r9, r11, eq
	psel r11, r12, r10, p1 | 	jal r0, .Lsf_BB60_12
.Lsf_BB60_10:
	addi r11, r0, -1 | 	addi r12, r0, 1 | 	pcmp.r p1, r10, r9, lt
	psel r11, r12, r11, p1 | 	jal r0, .Lsf_BB60_12
.Lsf_func_end60:
	.size	sf_fp_cmp_bits, .Lsf_func_end60-sf_fp_cmp_bits
                                        # -- End function
	.p2align	2                               # -- Begin function sf_c_shr_jam
	.type	sf_c_shr_jam,@function
sf_c_shr_jam:                              # @sf_c_shr_jam
# %bb.0:
	win 1
	addi r8, r0, 1 | 	addi r14, r30, -32 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	sw r3, -12(r30) | 	sw r4, -16(r30)
	sw r5, -20(r30) | 	sw r6, -24(r30) | 	blt r27, r8, .Lsf_BB61_7
# %bb.1:
	addi r8, r0, 64
	bltu r27, r8, .Lsf_BB61_3
# %bb.2:
	or r8, r25, r26 | 	addi r26, r0, 0
	sub r8, r8, r26
	sltu r25, r0, r8 | 	jal r0, .Lsf_BB61_7
.Lsf_BB61_3:
	addi r1, r0, -1 | 	addi r4, r27, 0 | 	addi r3, r26, 0 | 	addi r11, r27, 0
	addi r10, r1, 0 | 	addi r5, r25, 0 | 	addi r9, r0, 4 | 	addi r8, r30, -32
	or r6, r8, r9 | 	addi r9, r1, 0 | 	addi r2, r24, 0 | 	jal r15, __ashldi3
	addi r10, r4, 0 | 	addi r12, r0, 32 | 	addi r26, r3, 0 | 	addi r11, r5, 0
	pcmp.r p1, r10, r12, ltu | 	lw r8, 0(r6) | 	lw r9, -32(r30)
	addi r13, r0, -1 ? p1 | 	addi r16, r0, 31 ? p1 | 	addi r12, r0, 1 ? p1 | 	xor r9, r9, r1
	xor r13, r10, r13 ? p1 | 	sll r12, r26, r12 ? p1 | 	xor r8, r8, r1 | 	addi r24, r2, 0 ? p1
	and r13, r13, r16 ? p1 | 	and r8, r8, r26 | 	srl r26, r26, r10 ? p1 | 	and r9, r9, r11
	sll r12, r12, r13 ? p1 | 	and r13, r10, r16 ? p1 | 	addi r24, r2, 0 ? !p1
	srl r11, r11, r13 ? p1
	or r11, r12, r11 ? p1
	addi r11, r0, -32 ? !p1
	add r10, r10, r11 ? !p1
	srl r11, r26, r10 ? !p1 | 	addi r26, r0, 0 ? !p1 | 	jal r0, .Lsf_BB61_6
.Lsf_BB61_6:
	or r8, r9, r8 | 	addi r9, r0, 0
	sub r8, r8, r9
	sltu r8, r0, r8
	or r25, r11, r8
.Lsf_BB61_7:
	sw r25, 0(r24) | 	sw r26, 4(r24)
	lw r6, -24(r30) | 	lw r5, -20(r30)
	lw r4, -16(r30) | 	lw r3, -12(r30)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lsf_func_end61:
	.size	sf_c_shr_jam, .Lsf_func_end61-sf_c_shr_jam
                                        # -- End function
	.type	sf_FMT32,@object                   # @sf_FMT32
	.section	.rodata,"a",@progbits
	.p2align	2, 0x0
sf_FMT32:
	.long	23                              # 0x17
	.long	8                               # 0x8
	.long	127                             # 0x7f
	.long	255                             # 0xff
	.long	24                              # 0x18
	.size	sf_FMT32, 20

	.type	sf_FMT64,@object                   # @sf_FMT64
	.p2align	2, 0x0
sf_FMT64:
	.long	52                              # 0x34
	.long	11                              # 0xb
	.long	1023                            # 0x3ff
	.long	2047                            # 0x7ff
	.long	53                              # 0x35
	.size	sf_FMT64, 20

	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
