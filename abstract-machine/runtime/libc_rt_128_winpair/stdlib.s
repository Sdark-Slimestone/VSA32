	.text
	.file	"stdlib.c"
	.globl	abs                             # -- Begin function abs
	.p2align	2
	.type	abs,@function
abs:                                    # @abs
# %bb.0:
	win 1
	.globl abs$win
abs$win:
	addi r8, r0, 31 | addi r14, r30, 0
	sra r8, r24, r8
	xor r9, r24, r8
	sub r24, r9, r8
	jalr r0, r31, 0 | win -1
.Lfunc_end0:
	.size	abs, .Lfunc_end0-abs
                                        # -- End function
	.globl	labs                            # -- Begin function labs
	.p2align	2
	.type	labs,@function
labs:                                   # @labs
# %bb.0:
	win 1
	.globl labs$win
labs$win:
	addi r8, r0, 31 | addi r14, r30, 0
	sra r8, r24, r8
	xor r9, r24, r8
	sub r24, r9, r8
	jalr r0, r31, 0 | win -1
.Lfunc_end1:
	.size	labs, .Lfunc_end1-labs
                                        # -- End function
	.globl	llabs                           # -- Begin function llabs
	.p2align	2
	.type	llabs,@function
llabs:                                  # @llabs
# %bb.0:
	win 1
	.globl llabs$win
llabs$win:
	addi r8, r0, 0 | pcmp.i p1, r26, 0, lt | addi r14, r30, 0
	sub r9, r25, r8 | pcmp.i p2, r26, 0, lt
	sltu r9, r0, r9
	add r9, r26, r9
	sub r9, r8, r9 | sub r8, r8, r25
	psel r9, r9, r26, p1
	psel r8, r8, r25, p2 | sw r9, 4(r24)
	sw r8, 0(r24)
	jalr r0, r31, 0 | win -1
.Lfunc_end2:
	.size	llabs, .Lfunc_end2-llabs
                                        # -- End function
	.globl	strtol                          # -- Begin function strtol
	.p2align	2
	.type	strtol,@function
strtol:                                 # @strtol
# %bb.0:
	win 1
	.globl strtol$win
strtol$win:
	addi r8, r0, -37 | addi r9, r0, 0 | addi r14, r30, -16
	add r8, r26, r8
	beq r26, r9, .LBB3_4
# %bb.1:
	addi r9, r0, -36
	bltu r9, r8, .LBB3_4
# %bb.2:
	auipc_hi r8, errno | addi r9, r0, 22
	addi_lo r8, r8, errno
	sw r9, 0(r8) | addi r8, r0, 0
	beq r25, r8, .LBB3_12
# %bb.3:
	sw r24, 0(r25) | addi r8, r0, 0
	jal r0, .LBB3_12
.LBB3_4:
	addi r18, r0, -16 | addi r19, r14, 0 | lui r8, 524288
	addi r10, r25, 0 | add r14, r19, r18 | addi r18, r30, -8
	sw r18, -12(r19) | addi r18, r30, -4 | addi r9, r24, 0
	sw r18, -16(r19) | addi r18, r0, 4 | addi r16, r8, 0
	addi r8, r30, -16 | addi r17, r0, 0 | addi r12, r16, 0
	or r18, r8, r18 | addi r13, r17, 0 | addi r11, r26, 0
	jal r15, vsa_parse_uint | win 1
	lw r10, -8(r30) | lw r9, -16(r30) | addi r14, r19, 0
	lw r8, 0(r18)
	beq r10, r17, .LBB3_6
# %bb.5:
	auipc_hi r8, errno | addi r9, r0, 34
	addi_lo r8, r8, errno
	sw r9, 0(r8) | lw r8, -4(r30) | lui r9, 524288
	addi r10, r9, 0 | addi r9, r9, -1 | pcmp.i p1, r8, 0, eq
	psel r8, r9, r10, p1 | jal r0, .LBB3_12
.LBB3_6:
	lw r10, -4(r30) | addi r11, r0, 0
	beq r10, r11, .LBB3_9
# %bb.7:
	xor r10, r9, r16 | addi r11, r0, 0
	or r10, r10, r8 | lui r8, 524288
	addi r8, r8, 0
	beq r10, r11, .LBB3_12
# %bb.8:
	addi r8, r0, 0
	sub r8, r8, r9
	jal r0, .LBB3_12
.LBB3_9:
	addi r10, r0, 0 | addi r12, r0, -1
	sub r11, r16, r10 | add r12, r16, r12
	sltiu r11, r11, 1 | sltu r12, r12, r9
	sub r11, r10, r11 | xori r12, r12, 1
	sltu r13, r11, r8 | pcmp.r p1, r8, r11, eq | addi r11, r0, 1
	xori r13, r13, 1
	psel r8, r12, r13, p1
	and r8, r8, r11
	bne r8, r10, .LBB3_11
# %bb.10:
	auipc_hi r9, errno | lui r8, 524288 | addi r10, r0, 34
	addi_lo r9, r9, errno | addi r8, r8, -1
	sw r10, 0(r9)
	jal r0, .LBB3_12
.LBB3_11:
	addi r8, r9, 0
.LBB3_12:
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end3:
	.size	strtol, .Lfunc_end3-strtol
                                        # -- End function
	.p2align	2                               # -- Begin function vsa_parse_uint
	.type	vsa_parse_uint,@function
vsa_parse_uint:                         # @vsa_parse_uint
# %bb.0:
	win 1
vsa_parse_uint$win:
	addi r14, r30, -32 | sw r1, -4(r30) | addi r18, r29, 0
	sw r2, -8(r30) | sw r3, -12(r30) | addi r19, r28, 0
	sw r4, -16(r30) | sw r5, -20(r30) | addi r20, r27, 0
	sw r6, -24(r30) | addi r17, r26, 0 | addi r16, r24, 0
	lw r22, 4(r30) | lw r23, 0(r30) | addi r8, r25, 0
.LBB4_1:                                # =>This Inner Loop Header: Depth=1
	addi r11, r0, 1 | lbu r9, 0(r8) | addi r10, r0, -14
	add r10, r9, r10 | add r8, r8, r11 | addi r11, r0, 32
	beq r9, r11, .LBB4_1
# %bb.2:                                #   in Loop: Header=BB4_1 Depth=1
	addi r11, r0, -6
	bltu r11, r10, .LBB4_1
# %bb.3:
	addi r10, r0, -1 | addi r11, r0, 43
	add r10, r8, r10
	beq r9, r11, .LBB4_5
# %bb.4:
	addi r11, r0, 45
	beq r9, r11, .LBB4_5
	jal r0, .LBB4_17
.LBB4_5:
	addi r10, r0, 45
	sub r9, r9, r10
	sltiu r1, r9, 1
.LBB4_6:
	addi r9, r0, 16
	beq r20, r9, .LBB4_12
# %bb.7:
	addi r9, r0, 0
	bne r20, r9, .LBB4_18
# %bb.8:
	lbu r9, 0(r8) | addi r10, r0, 48 | addi r20, r0, 10
	bne r9, r10, .LBB4_30
# %bb.9:
	lbu r9, 1(r8) | addi r10, r0, 32 | addi r20, r0, 8
	or r9, r9, r10 | addi r10, r0, 120
	beq r9, r10, .LBB4_10
	jal r0, .LBB4_30
.LBB4_10:
	addi r12, r0, 10 | addi r20, r0, 16 | addi r11, r0, -48
	lbu r10, 2(r8) | addi r9, r0, 2
	add r11, r10, r11 | add r9, r8, r9
	bltu r11, r12, .LBB4_11
	jal r0, .LBB4_22
.LBB4_11:
	addi r8, r9, 0
	jal r0, .LBB4_30
.LBB4_12:
	lbu r9, 0(r8) | addi r10, r0, 48 | addi r20, r0, 16
	bne r9, r10, .LBB4_30
# %bb.13:
	lbu r9, 1(r8) | addi r10, r0, 32 | addi r20, r0, 16
	or r9, r9, r10 | addi r10, r0, 120
	beq r9, r10, .LBB4_14
	jal r0, .LBB4_30
.LBB4_14:
	lbu r10, 2(r8) | addi r11, r0, -48 | addi r9, r0, 2
	add r11, r10, r11 | addi r12, r0, 10 | add r9, r8, r9
	bltu r11, r12, .LBB4_29
# %bb.15:
	addi r11, r0, -97 | addi r12, r0, 26
	add r11, r10, r11
	bltu r11, r12, .LBB4_16
	jal r0, .LBB4_26
.LBB4_16:
	addi r11, r0, -87
	add r11, r10, r11
	jal r0, .LBB4_29
.LBB4_17:                               # %._crit_edge
	addi r1, r0, 0 | addi r8, r10, 0
	jal r0, .LBB4_6
.LBB4_18:
	addi r9, r0, -37 | addi r10, r0, -36
	add r9, r20, r9
	bltu r10, r9, .LBB4_30
# %bb.19:
	addi r9, r0, 0
	sw r9, 0(r23)
	sw r9, 0(r22)
	beq r17, r9, .LBB4_21
# %bb.20:
	sw r25, 0(r17) | addi r9, r0, 0
.LBB4_21:
	addi r8, r9, 0
	jal r0, .LBB4_44
.LBB4_22:
	addi r11, r0, -97 | addi r13, r0, 26
	add r12, r10, r11 | addi r11, r0, -87
	bltu r12, r13, .LBB4_25
# %bb.23:
	addi r11, r0, -65 | addi r13, r0, 55 | addi r20, r0, 8
	add r12, r10, r11 | addi r11, r0, -55
	bltu r10, r13, .LBB4_30
# %bb.24:
	addi r13, r0, 25
	bltu r13, r12, .LBB4_30
.LBB4_25:
	add r10, r11, r10 | addi r11, r0, 16
	pcmp.i p1, r10, 16, ltu
	pcmp.i p2, r10, 16, ltu
	psel r8, r9, r8, p1 | addi r9, r0, 8
	psel r20, r11, r9, p2 | jal r0, .LBB4_30
.LBB4_26:
	addi r11, r0, -65 | addi r12, r0, 55 | addi r20, r0, 16
	add r11, r10, r11
	bltu r10, r12, .LBB4_30
# %bb.27:
	addi r12, r0, 26
	bltu r11, r12, .LBB4_28
	jal r0, .LBB4_30
.LBB4_28:
	addi r11, r0, -55
	add r11, r10, r11
.LBB4_29:
	pcmp.i p1, r11, 16, ltu | addi r20, r0, 16
	psel r8, r9, r8, p1
.LBB4_30:
	addi r9, r0, 1
	add r10, r8, r9 | addi r8, r0, 0
	addi r2, r8, 0 | addi r3, r8, 0
.LBB4_31:                               # =>This Inner Loop Header: Depth=1
	addi r4, r10, 0 | addi r10, r0, -48
	lbu r9, -1(r4)
	add r5, r9, r10 | addi r10, r0, 10
	bltu r5, r10, .LBB4_35
# %bb.32:                               #   in Loop: Header=BB4_31 Depth=1
	addi r10, r0, -97 | addi r11, r0, 25
	add r10, r9, r10
	bltu r11, r10, .LBB4_34
# %bb.33:                               #   in Loop: Header=BB4_31 Depth=1
	addi r10, r0, -87
	add r5, r9, r10
	jal r0, .LBB4_35
.LBB4_34:                               #   in Loop: Header=BB4_31 Depth=1
	addi r10, r0, -65 | addi r11, r0, -55
	add r10, r9, r10 | add r9, r9, r11 | addi r11, r0, -1
	pcmp.i p1, r10, 26, ltu
	psel r5, r9, r11, p1
.LBB4_35:                               #   in Loop: Header=BB4_31 Depth=1
	addi r9, r0, 0
	blt r5, r9, .LBB4_41
# %bb.36:                               #   in Loop: Header=BB4_31 Depth=1
	bge r5, r20, .LBB4_41
# %bb.37:                               #   in Loop: Header=BB4_31 Depth=1
	addi r10, r0, 0 | addi r9, r0, 1
	bne r8, r10, .LBB4_40
# %bb.38:                               #   in Loop: Header=BB4_31 Depth=1
	sltu r8, r19, r5 | addi r11, r0, 4 | sub r9, r19, r5
	sub r10, r18, r8 | addi r8, r30, -32 | addi r21, r0, 0
	or r6, r8, r11 | addi r11, r20, 0 | addi r12, r21, 0
	jal r15, __udivdi3 | win 1
	lw r8, 0(r6) | lw r9, -32(r30)
	sltu r10, r8, r3 | sltu r9, r9, r2 | pcmp.r p1, r3, r8, eq
	psel r8, r9, r10, p1 | addi r9, r0, 1
	and r8, r8, r9
	bne r8, r21, .LBB4_40
# %bb.39:                               #   in Loop: Header=BB4_31 Depth=1
	mul r9, r3, r20
	mulhu r8, r2, r20
	add r8, r8, r9
	mul r9, r2, r20
	add r2, r9, r5
	sltu r9, r2, r9
	add r3, r8, r9 | addi r9, r0, 0
.LBB4_40:                               #   in Loop: Header=BB4_31 Depth=1
	addi r8, r0, 1 | addi r25, r4, 0
	add r10, r4, r8 | addi r8, r9, 0
	jal r0, .LBB4_31
.LBB4_41:
	addi r9, r0, 0
	beq r17, r9, .LBB4_43
# %bb.42:
	sw r25, 0(r17)
.LBB4_43:
	sw r1, 0(r23) | addi r10, r0, 0 | pcmp.i p1, r8, 0, eq
	pcmp.i p2, r8, 0, eq | sw r8, 0(r22)
	psel r9, r2, r10, p1
	psel r8, r3, r10, p2
.LBB4_44:
	sw r9, 0(r16) | sw r8, 4(r16)
	lw r6, -24(r30) | lw r5, -20(r30)
	lw r4, -16(r30) | lw r3, -12(r30)
	lw r2, -8(r30) | lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.Lfunc_end4:
	.size	vsa_parse_uint, .Lfunc_end4-vsa_parse_uint
                                        # -- End function
	.globl	strtoul                         # -- Begin function strtoul
	.p2align	2
	.type	strtoul,@function
strtoul:                                # @strtoul
# %bb.0:
	win 1
	.globl strtoul$win
strtoul$win:
	addi r8, r0, -37 | addi r9, r0, 0 | addi r14, r30, -16
	add r8, r26, r8
	beq r26, r9, .LBB5_4
# %bb.1:
	addi r9, r0, -36
	bltu r9, r8, .LBB5_4
# %bb.2:
	auipc_hi r8, errno | addi r9, r0, 22
	addi_lo r8, r8, errno
	sw r9, 0(r8) | addi r8, r0, 0
	beq r25, r8, .LBB5_7
# %bb.3:
	sw r24, 0(r25) | addi r8, r0, 0
	jal r0, .LBB5_7
.LBB5_4:
	addi r17, r0, -16 | addi r8, r30, -16 | addi r18, r14, 0
	addi r9, r24, 0 | addi r16, r0, 0 | add r14, r18, r17
	addi r17, r30, -8 | addi r12, r0, -1 | addi r10, r25, 0
	sw r17, -12(r18) | addi r17, r30, -4 | addi r11, r26, 0
	sw r17, -16(r18) | addi r17, r0, 4 | addi r13, r16, 0
	or r17, r8, r17
	jal r15, vsa_parse_uint | win 1
	lw r8, 0(r17) | lw r9, -8(r30) | addi r14, r18, 0
	lw r8, -16(r30)
	beq r9, r16, .LBB5_6
# %bb.5:
	auipc_hi r8, errno | addi r9, r0, 34
	addi_lo r8, r8, errno
	sw r9, 0(r8) | addi r8, r0, -1
	jal r0, .LBB5_7
.LBB5_6:
	lw r9, -4(r30) | addi r10, r0, 0
	sub r10, r10, r8 | pcmp.i p1, r9, 0, eq
	psel r8, r8, r10, p1
.LBB5_7:
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end5:
	.size	strtoul, .Lfunc_end5-strtoul
                                        # -- End function
	.globl	strtoll                         # -- Begin function strtoll
	.p2align	2
	.type	strtoll,@function
strtoll:                                # @strtoll
# %bb.0:
	win 1
	.globl strtoll$win
strtoll$win:
	addi r8, r0, -37 | addi r9, r0, 0 | addi r14, r30, -16
	add r8, r27, r8 | addi r16, r24, 0
	beq r27, r9, .LBB6_5
# %bb.1:
	addi r9, r0, -36
	bltu r9, r8, .LBB6_5
# %bb.2:
	auipc_hi r8, errno | addi r9, r0, 22
	addi_lo r8, r8, errno
	sw r9, 0(r8) | addi r8, r0, 0
	beq r26, r8, .LBB6_3
# %bb.4:
	addi r8, r0, 0 | sw r25, 0(r26)
	addi r9, r8, 0
	jal r0, .LBB6_11
.LBB6_5:
	lui r8, 524288 | addi r17, r0, -1 | addi r19, r0, 0
	addi r20, r0, -16 | addi r21, r14, 0 | addi r10, r26, 0
	addi r18, r8, -1 | addi r8, r0, 1 | addi r9, r25, 0
	add r12, r17, r8 | add r14, r21, r20 | addi r20, r30, -8
	sub r8, r12, r19 | sw r20, -12(r21) | addi r20, r30, -4
	sltiu r8, r8, 1 | sw r20, -16(r21) | addi r20, r0, 4
	add r13, r8, r18 | addi r8, r30, -16 | addi r11, r27, 0
	or r20, r8, r20
	jal r15, vsa_parse_uint | win 1
	lw r10, -8(r30) | addi r14, r21, 0
	lw r9, 0(r20) | lw r8, -16(r30)
	beq r10, r19, .LBB6_7
# %bb.6:
	auipc_hi r8, errno | addi r10, r0, 0 | addi r9, r0, 34
	addi_lo r8, r8, errno
	sw r9, 0(r8) | addi r8, r0, 1
	add r8, r17, r8 | lw r9, -4(r30)
	sub r10, r8, r10 | pcmp.i p1, r9, 0, eq
	sltiu r10, r10, 1 | pcmp.i p2, r9, 0, eq
	add r10, r18, r10 | psel r8, r17, r8, p1
	psel r9, r18, r10, p2 | jal r0, .LBB6_11
.LBB6_7:
	lw r10, -4(r30) | addi r11, r0, 0
	beq r10, r11, .LBB6_9
# %bb.8:
	addi r10, r0, 0
	sub r11, r10, r8 | sub r8, r8, r10
	sltu r8, r0, r8
	add r8, r9, r8
	sub r9, r10, r8 | addi r8, r11, 0
	jal r0, .LBB6_11
.LBB6_3:
	addi r9, r8, 0
	jal r0, .LBB6_11
.LBB6_9:
	addi r10, r0, -1
	blt r10, r9, .LBB6_11
# %bb.10:
	auipc_hi r8, errno | addi r9, r0, 34
	addi_lo r8, r8, errno
	sw r9, 0(r8) | addi r8, r17, 0 | addi r9, r18, 0
.LBB6_11:
	sw r9, 4(r16) | sw r8, 0(r16)
	jalr r0, r31, 0 | win -1
.Lfunc_end6:
	.size	strtoll, .Lfunc_end6-strtoll
                                        # -- End function
	.globl	strtoull                        # -- Begin function strtoull
	.p2align	2
	.type	strtoull,@function
strtoull:                               # @strtoull
# %bb.0:
	win 1
	.globl strtoull$win
strtoull$win:
	addi r8, r0, -37 | addi r9, r0, 0 | addi r14, r30, -16
	add r8, r27, r8 | addi r16, r24, 0
	beq r27, r9, .LBB7_4
# %bb.1:
	addi r9, r0, -36
	bltu r9, r8, .LBB7_4
# %bb.2:
	auipc_hi r8, errno | addi r9, r0, 22
	addi_lo r8, r8, errno
	sw r9, 0(r8) | addi r8, r0, 0
	beq r26, r8, .LBB7_6
# %bb.3:
	addi r8, r0, 0 | sw r25, 0(r26)
	addi r9, r8, 0
	jal r0, .LBB7_8
.LBB7_4:
	addi r17, r0, -16 | addi r18, r14, 0 | addi r8, r30, -16
	addi r10, r26, 0 | addi r11, r27, 0 | addi r12, r0, -1
	addi r9, r25, 0 | add r14, r18, r17 | addi r17, r30, -8
	sw r17, -12(r18) | addi r17, r30, -4 | addi r13, r12, 0
	sw r17, -16(r18) | addi r17, r0, 4
	or r17, r8, r17
	jal r15, vsa_parse_uint | win 1
	lw r10, -8(r30) | addi r11, r0, 0 | addi r14, r18, 0
	lw r9, 0(r17) | lw r8, -16(r30)
	beq r10, r11, .LBB7_7
# %bb.5:
	auipc_hi r8, errno | addi r9, r0, 34
	addi_lo r8, r8, errno
	sw r9, 0(r8) | addi r8, r0, -1
.LBB7_6:
	addi r9, r8, 0
	jal r0, .LBB7_8
.LBB7_7:
	addi r11, r0, 0 | lw r10, -4(r30)
	sub r12, r8, r11 | pcmp.i p1, r10, 0, eq
	sltu r12, r0, r12 | pcmp.i p2, r10, 0, eq
	add r12, r9, r12
	sub r12, r11, r12 | sub r11, r11, r8
	psel r8, r8, r11, p1
	psel r9, r9, r12, p2
.LBB7_8:
	sw r9, 4(r16) | sw r8, 0(r16)
	jalr r0, r31, 0 | win -1
.Lfunc_end7:
	.size	strtoull, .Lfunc_end7-strtoull
                                        # -- End function
	.globl	atoi                            # -- Begin function atoi
	.p2align	2
	.type	atoi,@function
atoi:                                   # @atoi
# %bb.0:
	win 1
	.globl atoi$win
atoi$win:
	addi r14, r30, 0
.LBB8_1:                                # =>This Inner Loop Header: Depth=1
	addi r10, r0, 1 | lbu r8, 0(r24) | addi r9, r0, -14
	add r9, r8, r9 | add r24, r24, r10 | addi r10, r0, 32
	beq r8, r10, .LBB8_1
# %bb.2:                                #   in Loop: Header=BB8_1 Depth=1
	addi r10, r0, -6
	bltu r10, r9, .LBB8_1
# %bb.3:
	addi r9, r0, -1
	add r10, r24, r9 | addi r9, r0, 43
	beq r8, r9, .LBB8_6
# %bb.4:
	addi r9, r0, 45
	beq r8, r9, .LBB8_6
	jal r0, .LBB8_5
.LBB8_6:
	addi r9, r0, 45
	sub r8, r8, r9
	sltu r9, r0, r8 | lbu r8, 0(r24)
.LBB8_7:
	addi r10, r0, -48 | addi r11, r0, 255 | addi r12, r0, 9
	add r10, r8, r10
	and r11, r10, r11 | addi r10, r0, 0
	bltu r12, r11, .LBB8_10
# %bb.8:                                # %.preheader
	addi r10, r0, 1
	add r11, r24, r10 | addi r10, r0, 0
.LBB8_9:                                # =>This Inner Loop Header: Depth=1
	addi r13, r0, 10 | addi r12, r0, 255 | addi r16, r0, -48
	mul r10, r10, r13 | and r8, r8, r12
	add r8, r10, r8
	add r10, r8, r16 | lbu r8, 0(r11)
	add r16, r8, r16
	and r12, r16, r12 | addi r16, r0, 1
	add r11, r11, r16
	bltu r12, r13, .LBB8_9
.LBB8_10:
	addi r11, r0, 1 | addi r8, r0, 0
	and r9, r9, r11 | sub r8, r8, r10
	pcmp.i p1, r9, 0, ne
	psel r24, r10, r8, p1
	jalr r0, r31, 0 | win -1
.LBB8_5:                                # %._crit_edge
	addi r9, r0, 1 | addi r24, r10, 0
	jal r0, .LBB8_7
.Lfunc_end8:
	.size	atoi, .Lfunc_end8-atoi
                                        # -- End function
	.globl	atol                            # -- Begin function atol
	.p2align	2
	.type	atol,@function
atol:                                   # @atol
# %bb.0:
	win 1
	.globl atol$win
atol$win:
	addi r14, r30, 0
.LBB9_1:                                # =>This Inner Loop Header: Depth=1
	addi r10, r0, 1 | lbu r8, 0(r24) | addi r9, r0, -14
	add r9, r8, r9 | add r24, r24, r10 | addi r10, r0, 32
	beq r8, r10, .LBB9_1
# %bb.2:                                #   in Loop: Header=BB9_1 Depth=1
	addi r10, r0, -6
	bltu r10, r9, .LBB9_1
# %bb.3:
	addi r9, r0, -1
	add r10, r24, r9 | addi r9, r0, 43
	beq r8, r9, .LBB9_6
# %bb.4:
	addi r9, r0, 45
	beq r8, r9, .LBB9_6
	jal r0, .LBB9_5
.LBB9_6:
	addi r9, r0, 45
	sub r8, r8, r9
	sltu r9, r0, r8 | lbu r8, 0(r24)
.LBB9_7:
	addi r10, r0, -48 | addi r11, r0, 255 | addi r12, r0, 9
	add r10, r8, r10
	and r11, r10, r11 | addi r10, r0, 0
	bltu r12, r11, .LBB9_10
# %bb.8:                                # %.preheader
	addi r10, r0, 1
	add r11, r24, r10 | addi r10, r0, 0
.LBB9_9:                                # =>This Inner Loop Header: Depth=1
	addi r13, r0, 10 | addi r12, r0, 255 | addi r16, r0, -48
	mul r10, r10, r13 | and r8, r8, r12
	add r8, r8, r10
	add r10, r8, r16 | lbu r8, 0(r11)
	add r16, r8, r16
	and r12, r16, r12 | addi r16, r0, 1
	add r11, r11, r16
	bltu r12, r13, .LBB9_9
.LBB9_10:
	addi r11, r0, 1 | addi r8, r0, 0
	and r9, r9, r11 | sub r8, r8, r10
	pcmp.i p1, r9, 0, ne
	psel r24, r10, r8, p1
	jalr r0, r31, 0 | win -1
.LBB9_5:                                # %._crit_edge
	addi r9, r0, 1 | addi r24, r10, 0
	jal r0, .LBB9_7
.Lfunc_end9:
	.size	atol, .Lfunc_end9-atol
                                        # -- End function
	.globl	atoll                           # -- Begin function atoll
	.p2align	2
	.type	atoll,@function
atoll:                                  # @atoll
# %bb.0:
	win 1
	.globl atoll$win
atoll$win:
	addi r14, r30, 0
.LBB10_1:                               # =>This Inner Loop Header: Depth=1
	addi r10, r0, 1 | lbu r8, 0(r25) | addi r9, r0, -14
	add r9, r8, r9 | add r25, r25, r10 | addi r10, r0, 32
	beq r8, r10, .LBB10_1
# %bb.2:                                #   in Loop: Header=BB10_1 Depth=1
	addi r10, r0, -6
	bltu r10, r9, .LBB10_1
# %bb.3:
	addi r9, r0, -1
	add r10, r25, r9 | addi r9, r0, 43
	beq r8, r9, .LBB10_6
# %bb.4:
	addi r9, r0, 45
	beq r8, r9, .LBB10_6
	jal r0, .LBB10_5
.LBB10_6:
	addi r9, r0, 45
	sub r8, r8, r9
	sltu r9, r0, r8 | lbu r8, 0(r25)
.LBB10_7:
	addi r10, r0, -48 | addi r11, r0, 255 | addi r12, r0, 9
	add r10, r8, r10
	and r11, r10, r11 | addi r10, r0, 0
	bltu r12, r11, .LBB10_10
# %bb.8:                                # %.preheader
	addi r10, r0, 1
	add r11, r25, r10 | addi r10, r0, 0
.LBB10_9:                               # =>This Inner Loop Header: Depth=1
	addi r13, r0, 10 | addi r12, r0, 255 | addi r16, r0, -48
	mul r10, r10, r13 | and r8, r8, r12
	add r8, r8, r10
	add r10, r8, r16 | lbu r8, 0(r11)
	add r16, r8, r16
	and r12, r16, r12 | addi r16, r0, 1
	add r11, r11, r16
	bltu r12, r13, .LBB10_9
.LBB10_10:
	addi r11, r0, 1 | addi r8, r0, 0
	and r9, r9, r11 | sub r8, r8, r10
	pcmp.i p1, r9, 0, ne | addi r9, r0, 31
	psel r8, r10, r8, p1
	sra r9, r8, r9 | sw r8, 0(r24)
	sw r9, 4(r24)
	jalr r0, r31, 0 | win -1
.LBB10_5:                               # %._crit_edge
	addi r9, r0, 1 | addi r25, r10, 0
	jal r0, .LBB10_7
.Lfunc_end10:
	.size	atoll, .Lfunc_end10-atoll
                                        # -- End function
	.globl	srand                           # -- Begin function srand
	.p2align	2
	.type	srand,@function
srand:                                  # @srand
# %bb.0:
	win 1
	.globl srand$win
srand$win:
	auipc_hi r8, vsa_rng_state | addi r9, r0, 0 | addi r14, r30, 0
	addi_lo r8, r8, vsa_rng_state
	sw r24, 0(r8) | addi r8, r8, 4
	sw r9, 0(r8)
	jalr r0, r31, 0 | win -1
.Lfunc_end11:
	.size	srand, .Lfunc_end11-srand
                                        # -- End function
	.globl	srandom                         # -- Begin function srandom
	.p2align	2
	.type	srandom,@function
srandom:                                # @srandom
# %bb.0:
	win 1
	.globl srandom$win
srandom$win:
	auipc_hi r8, vsa_rng_state | addi r9, r0, 0 | addi r14, r30, 0
	addi_lo r8, r8, vsa_rng_state
	sw r24, 0(r8) | addi r8, r8, 4
	sw r9, 0(r8)
	jalr r0, r31, 0 | win -1
.Lfunc_end12:
	.size	srandom, .Lfunc_end12-srandom
                                        # -- End function
	.globl	rand                            # -- Begin function rand
	.p2align	2
	.type	rand,@function
rand:                                   # @rand
# %bb.0:
	win 1
	.globl rand$win
rand$win:
	lui r13, 1013368 | lui r12, 348896 | lui r17, 82008
	addi r13, r13, 335 | addi r12, r12, -546 | lui r18, 279752
	add r12, r13, r12 | addi r17, r17, -1154 | auipc_hi r8, vsa_rng_state
	sltu r16, r12, r13 | addi r18, r18, -1874 | addi_lo r8, r8, vsa_rng_state
	or r16, r16, r17 | lw r11, 0(r8) | addi r9, r8, 4
	add r16, r16, r18 | lw r10, 0(r9) | addi r14, r30, 0
	mul r16, r11, r16
	mulhu r18, r11, r12
	mul r11, r11, r12 | add r16, r18, r16
	mul r10, r10, r12 | add r12, r11, r13
	sltu r11, r12, r11 | add r10, r16, r10
	add r10, r10, r11 | sw r12, 0(r8) | addi r8, r0, 1
	add r10, r10, r17
	srl r24, r10, r8 | sw r10, 0(r9)
	jalr r0, r31, 0 | win -1
.Lfunc_end13:
	.size	rand, .Lfunc_end13-rand
                                        # -- End function
	.globl	random                          # -- Begin function random
	.p2align	2
	.type	random,@function
random:                                 # @random
# %bb.0:
	win 1
	.globl random$win
random$win:
	lui r13, 1013368 | lui r12, 348896 | lui r17, 82008
	addi r13, r13, 335 | addi r12, r12, -546 | lui r18, 279752
	add r12, r13, r12 | addi r17, r17, -1154 | auipc_hi r8, vsa_rng_state
	sltu r16, r12, r13 | addi r18, r18, -1874 | addi_lo r8, r8, vsa_rng_state
	or r16, r16, r17 | lw r11, 0(r8) | addi r9, r8, 4
	add r16, r16, r18 | lw r10, 0(r9) | addi r14, r30, 0
	mul r16, r11, r16
	mulhu r18, r11, r12
	mul r11, r11, r12 | add r16, r18, r16
	mul r10, r10, r12 | add r12, r11, r13
	sltu r11, r12, r11 | add r10, r16, r10
	add r10, r10, r11 | sw r12, 0(r8) | addi r8, r0, 1
	add r10, r10, r17
	srl r24, r10, r8 | sw r10, 0(r9)
	jalr r0, r31, 0 | win -1
.Lfunc_end14:
	.size	random, .Lfunc_end14-random
                                        # -- End function
	.globl	qsort                           # -- Begin function qsort
	.p2align	2
	.type	qsort,@function
qsort:                                  # @qsort
# %bb.0:
	win 1
	.globl qsort$win
qsort$win:
	addi r8, r0, 2 | addi r18, r25, 0 | addi r14, r30, 0
	addi r16, r27, 0 | addi r17, r26, 0 | addi r19, r24, 0
	bltu r18, r8, .LBB15_36
# %bb.1:
	addi r8, r0, 0
	beq r17, r8, .LBB15_36
# %bb.2:
	addi r8, r0, 1
	srl r22, r18, r8
.LBB15_3:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB15_5 Depth 2
                                        #       Child Loop BB15_10 Depth 3
                                        #       Child Loop BB15_12 Depth 3
	addi r8, r0, -1 | addi r9, r0, 1
	add r22, r22, r8
	sll r8, r22, r9
	or r20, r8, r9
	bgeu r20, r18, .LBB15_15
# %bb.4:                                # %.preheader4
                                        #   in Loop: Header=BB15_3 Depth=1
	addi r21, r22, 0
.LBB15_5:                               #   Parent Loop BB15_3 Depth=1
                                        # =>  This Loop Header: Depth=2
                                        #       Child Loop BB15_10 Depth 3
                                        #       Child Loop BB15_12 Depth 3
	addi r9, r0, 2
	add r23, r8, r9
	bgeu r23, r18, .LBB15_14
# %bb.6:                                #   in Loop: Header=BB15_5 Depth=2
	mul r8, r20, r17
	add r8, r19, r8
	mul r9, r23, r17
	add r9, r19, r9
	jalr r15, r16, 0
	pcmp.i p1, r8, 0, lt
	psel r23, r23, r20, p1
.LBB15_7:                               #   in Loop: Header=BB15_5 Depth=2
	mul r8, r21, r17
	add r20, r19, r8
	mul r8, r23, r17
	add r21, r19, r8 | addi r8, r20, 0
	addi r9, r21, 0
	jalr r15, r16, 0
	addi r9, r0, -1
	blt r9, r8, .LBB15_15
# %bb.8:                                # %.preheader3
                                        #   in Loop: Header=BB15_5 Depth=2
	addi r8, r17, 0 | addi r10, r0, 9
	blt r8, r10, .LBB15_12
# %bb.9:                                #   in Loop: Header=BB15_5 Depth=2
	setrot 0, 0, 0, 0, 0, 0
	addi r11, r16, 0 | addi r12, r17, 0 | addi r13, r18, 0
	addi r24, r19, 0 | addi r25, r22, 0 | addi r26, r23, 0
	addi r22, r20, 0 | addi r21, r21, 0 | addi r20, r8, 0
	addi r9, r0, 8 | addi r10, r0, 1 | setrot 0, 8, 0, 0, 0, 0
.LBB15_10:                              #   Parent Loop BB15_3 Depth=1
                                        #     Parent Loop BB15_5 Depth=2
                                        # =>    This Inner Loop Header: Depth=3
	lbu r17, 0(r21) | lbu r16, 0(r22) | addi r18, r22, 1
	addi r19, r21, 1 | sb r17, 0(r22) | addi r23, r18, 0
	sb r16, 0(r21) | addi r22, r19, 0 | addi r21, r20, -1
	rot 3 | bne r20, r10, .LBB15_10
# %bb.11:                               #   in Loop: Header=BB15_5 Depth=2
	setrot 0, 0, 0, 0, 0, 0
	addi r16, r11, 0 | addi r17, r12, 0 | addi r18, r13, 0
	addi r19, r24, 0 | addi r22, r25, 0 | addi r23, r26, 0
	jal r0, .LBB15_13
.LBB15_12:                              #   Parent Loop BB15_3 Depth=1
                                        #     Parent Loop BB15_5 Depth=2
                                        # =>    This Inner Loop Header: Depth=3
	addi r9, r0, -1 | lbu r10, 0(r21) | addi r11, r0, 1
	add r8, r8, r9 | lbu r9, 0(r20) | add r12, r20, r11
	sb r10, 0(r20) | add r10, r21, r11 | addi r20, r12, 0
	sb r9, 0(r21) | addi r9, r0, 0 | addi r21, r10, 0
	bne r8, r9, .LBB15_12
.LBB15_13:                              #   in Loop: Header=BB15_5 Depth=2
	addi r9, r0, 1 | addi r21, r23, 0
	sll r8, r23, r9
	or r20, r8, r9
	bltu r20, r18, .LBB15_5
	jal r0, .LBB15_15
.LBB15_14:                              #   in Loop: Header=BB15_5 Depth=2
	addi r23, r20, 0
	jal r0, .LBB15_7
.LBB15_15:                              #   in Loop: Header=BB15_3 Depth=1
	addi r8, r0, 0
	beq r22, r8, .LBB15_16
	jal r0, .LBB15_3
.LBB15_16:
	addi r8, r0, 2
	bltu r18, r8, .LBB15_36
# %bb.17:                               # %.preheader2
	addi r8, r0, -1
	add r8, r18, r8
	mul r22, r17, r8
.LBB15_18:                              # =>This Loop Header: Depth=1
                                        #     Child Loop BB15_20 Depth 2
                                        #     Child Loop BB15_22 Depth 2
                                        #     Child Loop BB15_25 Depth 2
                                        #       Child Loop BB15_30 Depth 3
                                        #       Child Loop BB15_32 Depth 3
	addi r8, r0, -1 | addi r11, r0, 16 | addi r9, r19, 0
	add r18, r18, r8 | addi r8, r17, 0
	blt r8, r11, .LBB15_22
# %bb.19:                               #   in Loop: Header=BB15_18 Depth=1
	setrot 0, 0, 0, 0, 0, 0
	addi r12, r16, 0 | addi r13, r17, 0 | addi r24, r18, 0
	addi r25, r19, 0 | addi r26, r22, 0 | addi r20, r9, 0
	addi r22, r8, 0 | addi r10, r0, 8 | addi r11, r0, 1 | setrot 0, 8, 0, 0, 0, 0
.LBB15_20:                              #   Parent Loop BB15_18 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r23, r22, -1 | addi r19, r20, 1 | add r16, r20, r26
	addi r21, r19, 0 | lbu r18, 0(r16)
	lbu r17, 0(r20) | sb r18, 0(r20)
	sb r17, 0(r16)
	rot 3 | bne r22, r11, .LBB15_20
# %bb.21:                               #   in Loop: Header=BB15_18 Depth=1
	setrot 0, 0, 0, 0, 0, 0
	addi r16, r12, 0 | addi r17, r13, 0 | addi r18, r24, 0
	addi r19, r25, 0 | addi r22, r26, 0
	jal r0, .LBB15_23
.LBB15_22:                              #   Parent Loop BB15_18 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	add r10, r9, r22 | addi r11, r0, -1 | addi r13, r0, 1
	lbu r12, 0(r10) | add r8, r8, r11 | add r13, r9, r13
	lbu r11, 0(r9) | sb r12, 0(r9) | addi r9, r13, 0
	sb r11, 0(r10) | addi r10, r0, 0
	bne r8, r10, .LBB15_22
.LBB15_23:                              #   in Loop: Header=BB15_18 Depth=1
	addi r8, r0, 2
	bltu r18, r8, .LBB15_36
# %bb.24:                               # %.preheader1
                                        #   in Loop: Header=BB15_18 Depth=1
	addi r8, r0, 0 | addi r20, r0, 1
	addi r21, r8, 0
.LBB15_25:                              #   Parent Loop BB15_18 Depth=1
                                        # =>  This Loop Header: Depth=2
                                        #       Child Loop BB15_30 Depth 3
                                        #       Child Loop BB15_32 Depth 3
	addi r9, r0, 2
	add r23, r8, r9
	bgeu r23, r18, .LBB15_34
# %bb.26:                               #   in Loop: Header=BB15_25 Depth=2
	mul r8, r20, r17
	add r8, r19, r8
	mul r9, r23, r17
	add r9, r19, r9
	jalr r15, r16, 0
	pcmp.i p1, r8, 0, lt
	psel r23, r23, r20, p1
.LBB15_27:                              #   in Loop: Header=BB15_25 Depth=2
	mul r8, r21, r17
	add r20, r19, r8
	mul r8, r23, r17
	add r21, r19, r8 | addi r8, r20, 0
	addi r9, r21, 0
	jalr r15, r16, 0
	addi r9, r0, -1
	blt r9, r8, .LBB15_35
# %bb.28:                               # %.preheader
                                        #   in Loop: Header=BB15_25 Depth=2
	addi r8, r17, 0 | addi r10, r0, 9
	blt r8, r10, .LBB15_32
# %bb.29:                               #   in Loop: Header=BB15_25 Depth=2
	setrot 0, 0, 0, 0, 0, 0
	addi r11, r16, 0 | addi r12, r17, 0 | addi r13, r18, 0
	addi r24, r19, 0 | addi r25, r22, 0 | addi r26, r23, 0
	addi r22, r20, 0 | addi r21, r21, 0 | addi r20, r8, 0
	addi r9, r0, 8 | addi r10, r0, 1 | setrot 0, 8, 0, 0, 0, 0
.LBB15_30:                              #   Parent Loop BB15_18 Depth=1
                                        #     Parent Loop BB15_25 Depth=2
                                        # =>    This Inner Loop Header: Depth=3
	lbu r17, 0(r21) | lbu r16, 0(r22) | addi r18, r22, 1
	addi r19, r21, 1 | sb r17, 0(r22) | addi r23, r18, 0
	sb r16, 0(r21) | addi r22, r19, 0 | addi r21, r20, -1
	rot 3 | bne r20, r10, .LBB15_30
# %bb.31:                               #   in Loop: Header=BB15_25 Depth=2
	setrot 0, 0, 0, 0, 0, 0
	addi r16, r11, 0 | addi r17, r12, 0 | addi r18, r13, 0
	addi r19, r24, 0 | addi r22, r25, 0 | addi r23, r26, 0
	jal r0, .LBB15_33
.LBB15_32:                              #   Parent Loop BB15_18 Depth=1
                                        #     Parent Loop BB15_25 Depth=2
                                        # =>    This Inner Loop Header: Depth=3
	addi r9, r0, -1 | lbu r10, 0(r21) | addi r11, r0, 1
	add r8, r8, r9 | lbu r9, 0(r20) | add r12, r20, r11
	sb r10, 0(r20) | add r10, r21, r11 | addi r20, r12, 0
	sb r9, 0(r21) | addi r9, r0, 0 | addi r21, r10, 0
	bne r8, r9, .LBB15_32
.LBB15_33:                              #   in Loop: Header=BB15_25 Depth=2
	addi r9, r0, 1 | addi r21, r23, 0
	sll r8, r23, r9
	or r20, r8, r9
	bltu r20, r18, .LBB15_25
	jal r0, .LBB15_35
.LBB15_34:                              #   in Loop: Header=BB15_25 Depth=2
	addi r23, r20, 0
	jal r0, .LBB15_27
.LBB15_35:                              #   in Loop: Header=BB15_18 Depth=1
	addi r8, r0, 1 | sub r22, r22, r17
	bltu r8, r18, .LBB15_18
.LBB15_36:
	jalr r0, r31, 0 | win -1
.Lfunc_end15:
	.size	qsort, .Lfunc_end15-qsort
                                        # -- End function
	.globl	bsearch                         # -- Begin function bsearch
	.p2align	2
	.type	bsearch,@function
bsearch:                                # @bsearch
# %bb.0:
	win 1
	.globl bsearch$win
bsearch$win:
	addi r14, r30, -16 | sw r1, -4(r30) | addi r16, r28, 0
	addi r17, r27, 0 | addi r18, r26, 0 | addi r19, r25, 0
	addi r20, r24, 0 | addi r22, r0, 0
.LBB16_1:                               # =>This Inner Loop Header: Depth=1
	addi r21, r0, 0
	bgeu r22, r18, .LBB16_3
# %bb.2:                                #   in Loop: Header=BB16_1 Depth=1
	addi r23, r0, 1 | sub r8, r18, r22
	srl r8, r8, r23
	add r1, r8, r22
	mul r8, r1, r17
	add r21, r19, r8 | addi r8, r20, 0
	addi r9, r21, 0
	jalr r15, r16, 0
	add r9, r1, r23 | pcmp.i p2, r8, 0, lt
	pcmp.i p1, r8, 0, lt
	psel r22, r22, r9, p2 | addi r9, r0, 0
	psel r18, r1, r18, p1 | bne r8, r9, .LBB16_1
.LBB16_3:
	addi r24, r21, 0 | lw r1, -4(r30)
	jalr r0, r31, 0 | win -1
.Lfunc_end16:
	.size	bsearch, .Lfunc_end16-bsearch
                                        # -- End function
	.globl	atexit                          # -- Begin function atexit
	.p2align	2
	.type	atexit,@function
atexit:                                 # @atexit
# %bb.0:
	win 1
	.globl atexit$win
atexit$win:
	auipc_hi r8, vsa_atexit_count | addi r10, r0, 0 | addi r14, r30, 0
	addi_lo r8, r8, vsa_atexit_count
	lw r9, 0(r8) | addi r8, r0, -1
	beq r24, r10, .LBB17_3
# %bb.1:
	addi r10, r0, 31
	blt r10, r9, .LBB17_3
# %bb.2:
	addi r8, r0, 1 | auipc_hi r10, vsa_atexit_count
	add r8, r9, r8 | addi_lo r10, r10, vsa_atexit_count
	sw r8, 0(r10) | addi r8, r0, 2
	sll r8, r9, r8 | auipc_hi r9, vsa_atexit_handlers
	addi_lo r9, r9, vsa_atexit_handlers
	add r8, r8, r9
	sw r24, 0(r8) | addi r8, r0, 0
.LBB17_3:
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end17:
	.size	atexit, .Lfunc_end17-atexit
                                        # -- End function
	.globl	exit                            # -- Begin function exit
	.p2align	2
	.type	exit,@function
exit:                                   # @exit
# %bb.0:
	win 1
	.globl exit$win
exit$win:
	auipc_hi r8, vsa_atexit_count | addi r9, r0, 1 | addi r14, r30, 0
	addi_lo r8, r8, vsa_atexit_count | addi r16, r24, 0
	lw r8, 0(r8)
	blt r8, r9, .LBB18_4
	jal r0, .LBB18_1
.LBB18_4:
	addi r8, r0, 0
	bne r16, r8, .LBB18_6
	jal r0, .LBB18_5
.LBB18_6:
	#APP
	sys 1
	#NO_APP
.LBB18_7:                               # =>This Inner Loop Header: Depth=1
	jal r0, .LBB18_7
.LBB18_2:                               #   in Loop: Header=BB18_1 Depth=1
	jalr r15, r9, 0
	auipc_hi r8, vsa_atexit_count
	addi_lo r8, r8, vsa_atexit_count
	lw r8, 0(r8)
.LBB18_3:                               #   in Loop: Header=BB18_1 Depth=1
	addi r9, r0, 0
	blt r9, r8, .LBB18_1
	jal r0, .LBB18_4
.LBB18_1:                               # =>This Inner Loop Header: Depth=1
	addi r9, r0, -1 | auipc_hi r10, vsa_atexit_handlers
	add r8, r8, r9 | auipc_hi r9, vsa_atexit_count | addi_lo r10, r10, vsa_atexit_handlers
	addi_lo r9, r9, vsa_atexit_count
	sw r8, 0(r9) | addi r9, r0, 2
	sll r9, r8, r9
	add r9, r9, r10 | addi r10, r0, 0
	lw r9, 0(r9)
	beq r9, r10, .LBB18_3
	jal r0, .LBB18_2
.LBB18_5:
	#APP
	sys 0
	#NO_APP
	jal r0, .LBB18_7
.Lfunc_end18:
	.size	exit, .Lfunc_end18-exit
                                        # -- End function
	.globl	_Exit                           # -- Begin function _Exit
	.p2align	2
	.type	_Exit,@function
_Exit:                                  # @_Exit
# %bb.0:
	win 1
	.globl _Exit$win
_Exit$win:
	addi r8, r0, 0 | addi r14, r30, 0
	bne r24, r8, .LBB19_2
	jal r0, .LBB19_1
.LBB19_2:
	#APP
	sys 1
	#NO_APP
.LBB19_3:                               # =>This Inner Loop Header: Depth=1
	jal r0, .LBB19_3
.LBB19_1:
	#APP
	sys 0
	#NO_APP
	jal r0, .LBB19_3
.Lfunc_end19:
	.size	_Exit, .Lfunc_end19-_Exit
                                        # -- End function
	.globl	abort                           # -- Begin function abort
	.p2align	2
	.type	abort,@function
abort:                                  # @abort
# %bb.0:
	win 1
	.globl abort$win
abort$win:
	addi r14, r30, 0
	#APP
	sys 1
	#NO_APP
.LBB20_1:                               # =>This Inner Loop Header: Depth=1
	jal r0, .LBB20_1
.Lfunc_end20:
	.size	abort, .Lfunc_end20-abort
                                        # -- End function
	.globl	getenv                          # -- Begin function getenv
	.p2align	2
	.type	getenv,@function
getenv:                                 # @getenv
# %bb.0:
	win 1
	.globl getenv$win
getenv$win:
	addi r14, r30, 0 | addi r24, r0, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end21:
	.size	getenv, .Lfunc_end21-getenv
                                        # -- End function
	.type	vsa_rng_state,@object           # @vsa_rng_state
	.section	.sdata,"aw",@progbits
	.p2align	3, 0x0
vsa_rng_state:
	.quad	1                               # 0x1
	.size	vsa_rng_state, 8

	.type	vsa_atexit_count,@object        # @vsa_atexit_count
	.section	.sbss,"aw",@nobits
	.p2align	2, 0x0
vsa_atexit_count:
	.long	0                               # 0x0
	.size	vsa_atexit_count, 4

	.type	vsa_atexit_handlers,@object     # @vsa_atexit_handlers
	.p2align	2, 0x0
vsa_atexit_handlers:
	.zero	128
	.size	vsa_atexit_handlers, 128

	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
