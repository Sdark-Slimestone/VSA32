	.text
	.file	"string.c"
	.globl	memcpy                          # -- Begin function memcpy
	.p2align	2
	.type	memcpy,@function
memcpy:                                 # @memcpy
# %bb.0:
	win 1
	.globl memcpy$win
memcpy$win:
	addi r8, r0, 4 | addi r14, r30, 0
	bltu r26, r8, .LBB0_3
# %bb.1:
	addi r8, r24, 0
.LBB0_2:                                # =>This Inner Loop Header: Depth=1
	lw r9, 0(r25)
	sw r9, 0(r8) | addi r9, r0, 4
	add r8, r8, r9 | add r25, r25, r9 | addi r9, r0, -4
	add r26, r26, r9 | addi r9, r0, 3
	bltu r9, r26, .LBB0_2
	jal r0, .LBB0_4
.LBB0_3:
	addi r8, r24, 0
.LBB0_4:
	addi r9, r0, 0
	beq r26, r9, .LBB0_10
# %bb.5:
	addi r10, r0, 6
	blt r26, r10, .LBB0_9
# %bb.6:
	setrot 0, 0, 0, 0, 0, 0
	addi r19, r8, 0 | addi r18, r25, 0 | addi r21, r26, 0
	addi r9, r0, 8 | addi r10, r0, 1 | setrot 0, 8, 0, 0, 0, 0
.LBB0_7:                                # =>This Inner Loop Header: Depth=1
	lbu r17, 0(r18) | addi r16, r18, 1 | addi r18, r19, 1
	addi r22, r21, -1 | addi r20, r18, 0
	sb r17, 0(r19) | addi r19, r16, 0
	rot 3 | bne r21, r10, .LBB0_7
# %bb.8:
	setrot 0, 0, 0, 0, 0, 0
	jal r0, .LBB0_10
.LBB0_9:                                # =>This Inner Loop Header: Depth=1
	addi r9, r0, -1 | lbu r11, 0(r25)
	add r26, r26, r9 | addi r9, r0, 1
	add r10, r25, r9 | add r9, r8, r9
	sb r11, 0(r8) | addi r11, r0, 0 | addi r25, r10, 0
	addi r8, r9, 0
	bne r26, r11, .LBB0_9
.LBB0_10:
	jalr r0, r31, 0 | win -1
.Lfunc_end0:
	.size	memcpy, .Lfunc_end0-memcpy
                                        # -- End function
	.globl	memmove                         # -- Begin function memmove
	.p2align	2
	.type	memmove,@function
memmove:                                # @memmove
# %bb.0:
	win 1
	.globl memmove$win
memmove$win:
	addi r14, r30, 0
	beq r24, r25, .LBB1_14
# %bb.1:
	addi r8, r0, 0
	beq r26, r8, .LBB1_14
# %bb.2:
	bgeu r24, r25, .LBB1_9
# %bb.3:
	addi r8, r0, 4
	bltu r26, r8, .LBB1_4
# %bb.7:
	addi r8, r24, 0
.LBB1_8:                                # =>This Inner Loop Header: Depth=1
	lw r9, 0(r25)
	sw r9, 0(r8) | addi r9, r0, 4
	add r8, r8, r9 | add r25, r25, r9 | addi r9, r0, -4
	add r26, r26, r9 | addi r9, r0, 3
	bltu r9, r26, .LBB1_8
# %bb.5:
	addi r9, r0, 0
	beq r26, r9, .LBB1_14
	jal r0, .LBB1_6
.LBB1_9:
	addi r10, r0, 4 | add r8, r24, r26 | add r9, r25, r26
	bltu r26, r10, .LBB1_12
.LBB1_10:                               # =>This Inner Loop Header: Depth=1
	add r8, r24, r26 | add r9, r25, r26
	lw r9, -4(r9)
	sw r9, -4(r8) | addi r8, r0, -4
	add r26, r26, r8 | addi r8, r0, 3
	bltu r8, r26, .LBB1_10
# %bb.11:
	addi r10, r0, 0 | add r9, r25, r26 | add r8, r24, r26
	beq r26, r10, .LBB1_14
.LBB1_12:
	addi r10, r0, -1
	add r9, r9, r10 | add r8, r8, r10
.LBB1_13:                               # =>This Inner Loop Header: Depth=1
	addi r10, r0, -1 | lbu r11, 0(r9)
	add r26, r26, r10 | sb r11, 0(r8) | add r9, r9, r10
	add r8, r8, r10 | addi r10, r0, 0
	bne r26, r10, .LBB1_13
	jal r0, .LBB1_14
.LBB1_4:
	addi r8, r24, 0
.LBB1_6:                                # =>This Inner Loop Header: Depth=1
	addi r9, r0, -1 | lbu r11, 0(r25)
	sb r11, 0(r8) | add r26, r26, r9 | addi r9, r0, 1
	add r10, r25, r9 | add r9, r8, r9 | addi r11, r0, 0
	addi r25, r10, 0 | addi r8, r9, 0
	beq r26, r11, .LBB1_14
	jal r0, .LBB1_6
.LBB1_14:
	jalr r0, r31, 0 | win -1
.Lfunc_end1:
	.size	memmove, .Lfunc_end1-memmove
                                        # -- End function
	.globl	memset                          # -- Begin function memset
	.p2align	2
	.type	memset,@function
memset:                                 # @memset
# %bb.0:
	win 1
	.globl memset$win
memset$win:
	addi r8, r0, 3 | addi r9, r0, 0 | addi r14, r30, 0
	and r8, r24, r8
	beq r26, r9, .LBB2_16
# %bb.1:
	addi r9, r0, 0
	beq r8, r9, .LBB2_5
# %bb.2:                                # %.preheader2
	addi r8, r0, 1
	add r9, r24, r8 | addi r8, r24, 0
.LBB2_3:                                # =>This Inner Loop Header: Depth=1
	addi r10, r8, 0 | addi r11, r26, 0 | addi r12, r0, 1
	add r8, r10, r12 | sb r25, 0(r10) | addi r10, r0, -1
	add r26, r11, r10 | addi r10, r0, 3
	and r10, r9, r10 | add r9, r9, r12
	beq r11, r12, .LBB2_6
# %bb.4:                                #   in Loop: Header=BB2_3 Depth=1
	addi r11, r0, 0
	bne r10, r11, .LBB2_3
	jal r0, .LBB2_6
.LBB2_5:
	addi r8, r24, 0
.LBB2_6:
	addi r9, r0, 4
	bltu r26, r9, .LBB2_9
.LBB2_7:
	addi r9, r0, 255 | lui r10, 4112
	and r9, r25, r9 | addi r10, r10, 257
	mul r9, r9, r10
.LBB2_8:                                # =>This Inner Loop Header: Depth=1
	addi r10, r0, 4 | sw r9, 0(r8)
	add r8, r8, r10 | addi r10, r0, -4
	add r26, r26, r10 | addi r10, r0, 3
	bltu r10, r26, .LBB2_8
.LBB2_9:
	addi r9, r0, 0
	beq r26, r9, .LBB2_15
# %bb.10:
	addi r10, r0, 11
	blt r26, r10, .LBB2_14
# %bb.11:
	setrot 0, 0, 0, 0, 0, 0
	addi r16, r8, 0 | addi r18, r26, 0 | addi r9, r0, 8
	addi r10, r0, 1 | setrot 0, 8, 0, 0, 0, 0
.LBB2_12:                               # =>This Inner Loop Header: Depth=1
	sb r25, 0(r16) | addi r16, r16, 1 | addi r19, r18, -1
	addi r17, r16, 0
	rot 3 | bne r18, r10, .LBB2_12
# %bb.13:
	setrot 0, 0, 0, 0, 0, 0
	jal r0, .LBB2_15
.LBB2_14:                               # =>This Inner Loop Header: Depth=1
	addi r9, r0, -1 | addi r10, r0, 0
	add r26, r26, r9 | addi r9, r0, 1
	add r9, r8, r9 | sb r25, 0(r8)
	addi r8, r9, 0
	bne r26, r10, .LBB2_14
.LBB2_15:
	jalr r0, r31, 0 | win -1
.LBB2_16:
	addi r9, r0, 4 | addi r8, r24, 0
	bltu r26, r9, .LBB2_9
	jal r0, .LBB2_7
.Lfunc_end2:
	.size	memset, .Lfunc_end2-memset
                                        # -- End function
	.globl	memcmp                          # -- Begin function memcmp
	.p2align	2
	.type	memcmp,@function
memcmp:                                 # @memcmp
# %bb.0:
	win 1
	.globl memcmp$win
memcmp$win:
	addi r8, r0, 4 | addi r14, r30, 0
	bltu r26, r8, .LBB3_8
	jal r0, .LBB3_1
.LBB3_6:                                #   in Loop: Header=BB3_1 Depth=1
	addi r8, r0, 4
	add r24, r24, r8 | add r25, r25, r8 | addi r8, r0, -4
	add r26, r26, r8 | addi r8, r0, 3
	bltu r8, r26, .LBB3_1
	jal r0, .LBB3_8
.LBB3_1:                                # =>This Inner Loop Header: Depth=1
	lw r8, 0(r24) | lw r9, 0(r25)
	beq r8, r9, .LBB3_6
# %bb.2:                                #   in Loop: Header=BB3_1 Depth=1
	addi r11, r0, 255
	and r10, r8, r11 | and r11, r9, r11
	bne r10, r11, .LBB3_11
# %bb.3:                                #   in Loop: Header=BB3_1 Depth=1
	addi r10, r0, 8 | addi r12, r0, 255
	srl r11, r9, r10 | srl r10, r8, r10
	and r10, r10, r12 | and r11, r11, r12
	bne r10, r11, .LBB3_11
# %bb.4:                                #   in Loop: Header=BB3_1 Depth=1
	addi r10, r0, 16 | addi r12, r0, 255
	srl r11, r9, r10 | srl r10, r8, r10
	and r10, r10, r12 | and r11, r11, r12
	bne r10, r11, .LBB3_11
# %bb.5:                                #   in Loop: Header=BB3_1 Depth=1
	addi r10, r0, 24
	srl r11, r9, r10 | srl r10, r8, r10
	bne r10, r11, .LBB3_11
	jal r0, .LBB3_6
.LBB3_11:
	sub r8, r10, r11
.LBB3_12:
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.LBB3_9:                                #   in Loop: Header=BB3_8 Depth=1
	lbu r8, 0(r24) | lbu r9, 0(r25)
	beq r8, r9, .LBB3_7
	jal r0, .LBB3_10
.LBB3_7:                                #   in Loop: Header=BB3_8 Depth=1
	addi r8, r0, -1
	add r26, r26, r8 | addi r8, r0, 1
	add r24, r24, r8 | add r25, r25, r8
.LBB3_8:                                # =>This Inner Loop Header: Depth=1
	addi r8, r0, 0
	beq r26, r8, .LBB3_12
	jal r0, .LBB3_9
.LBB3_10:
	sub r8, r8, r9
	jal r0, .LBB3_12
.Lfunc_end3:
	.size	memcmp, .Lfunc_end3-memcmp
                                        # -- End function
	.globl	memchr                          # -- Begin function memchr
	.p2align	2
	.type	memchr,@function
memchr:                                 # @memchr
# %bb.0:
	win 1
	.globl memchr$win
memchr$win:
	addi r10, r0, 255 | lui r9, 526344 | addi r14, r30, 0
	and r10, r25, r10 | addi r8, r9, 128 | addi r9, r9, 129
	add r9, r8, r9
	mul r9, r10, r9 | addi r10, r0, 4
	bltu r26, r10, .LBB4_1
	jal r0, .LBB4_3
.LBB4_1:
	addi r8, r0, 0
	beq r26, r8, .LBB4_12
.LBB4_9:                                # =>This Inner Loop Header: Depth=1
	addi r8, r0, 255 | lbu r9, 0(r24)
	and r8, r25, r8
	beq r9, r8, .LBB4_10
# %bb.11:                               #   in Loop: Header=BB4_9 Depth=1
	addi r8, r0, -1
	add r26, r26, r8 | addi r8, r0, 1
	add r24, r24, r8 | addi r8, r0, 0
	bne r26, r8, .LBB4_9
	jal r0, .LBB4_12
.LBB4_2:                                #   in Loop: Header=BB4_3 Depth=1
	addi r10, r0, 4
	add r24, r24, r10 | addi r10, r0, -4
	add r26, r26, r10 | addi r10, r0, 3
	bltu r10, r26, .LBB4_3
	jal r0, .LBB4_1
.LBB4_3:                                # =>This Inner Loop Header: Depth=1
	lw r10, 0(r24) | addi r11, r0, -1 | lui r13, 518120
	xor r10, r10, r9 | addi r13, r13, -385
	xor r11, r10, r11 | add r12, r8, r10
	add r12, r12, r13 | and r11, r11, r8
	and r11, r11, r12 | addi r12, r0, 0
	beq r11, r12, .LBB4_2
# %bb.4:                                #   in Loop: Header=BB4_3 Depth=1
	addi r11, r0, 255
	and r12, r10, r11 | addi r11, r0, 0
	beq r12, r11, .LBB4_8
# %bb.5:                                #   in Loop: Header=BB4_3 Depth=1
	lui r11, 16 | addi r13, r0, 0
	addi r11, r11, -256
	and r12, r10, r11 | addi r11, r0, 1
	beq r12, r13, .LBB4_8
# %bb.6:                                #   in Loop: Header=BB4_3 Depth=1
	lui r11, 4080 | addi r13, r0, 0
	addi r11, r11, 0
	and r12, r10, r11 | addi r11, r0, 2
	beq r12, r13, .LBB4_8
# %bb.7:                                #   in Loop: Header=BB4_3 Depth=1
	lui r12, 4096 | addi r11, r0, 3
	addi r12, r12, -1
	bltu r12, r10, .LBB4_2
.LBB4_8:
	add r8, r24, r11
	jal r0, .LBB4_12
.LBB4_10:
	addi r8, r24, 0
.LBB4_12:
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end4:
	.size	memchr, .Lfunc_end4-memchr
                                        # -- End function
	.globl	strlen                          # -- Begin function strlen
	.p2align	2
	.type	strlen,@function
strlen:                                 # @strlen
# %bb.0:
	win 1
	.globl strlen$win
strlen$win:
	addi r8, r0, 3 | addi r10, r0, 0 | addi r14, r30, 0
	and r9, r24, r8 | addi r8, r24, 0
	beq r9, r10, .LBB5_6
# %bb.1:
	lbu r8, 0(r24) | addi r9, r0, 0
	beq r8, r9, .LBB5_2
# %bb.3:                                # %.preheader1
	addi r8, r0, 1 | addi r9, r24, 0
	add r8, r24, r8
.LBB5_5:                                # =>This Inner Loop Header: Depth=1
	addi r10, r0, 1 | addi r11, r0, 3
	add r10, r9, r10
	and r10, r10, r11 | addi r11, r0, 0
	bne r10, r11, .LBB5_4
	jal r0, .LBB5_6
.LBB5_4:                                #   in Loop: Header=BB5_5 Depth=1
	addi r11, r0, 1 | lbu r10, 0(r8)
	add r8, r8, r11 | add r9, r9, r11 | addi r11, r0, 0
	beq r10, r11, .LBB5_10
	jal r0, .LBB5_5
.LBB5_6:
	lui r9, 526344
	addi r10, r9, 128 | addi r9, r0, -1
	add r11, r8, r9
.LBB5_7:                                # =>This Inner Loop Header: Depth=1
	addi r12, r0, -1 | lui r13, 518120 | addi r9, r11, 0
	lw r11, 0(r8) | addi r13, r13, -385
	xor r12, r11, r12 | add r11, r10, r11
	add r11, r11, r13 | and r12, r12, r10 | addi r13, r0, 0
	and r12, r12, r11 | addi r11, r0, 4
	add r8, r8, r11 | add r11, r9, r11
	beq r12, r13, .LBB5_7
# %bb.8:                                # %.preheader
	addi r10, r0, -4
.LBB5_9:                                # =>This Inner Loop Header: Depth=1
	add r11, r8, r10 | addi r12, r0, 1
	lbu r11, 0(r11) | add r9, r9, r12 | add r10, r10, r12
	addi r12, r0, 0
	bne r11, r12, .LBB5_9
	jal r0, .LBB5_10
.LBB5_2:
	addi r9, r24, 0
.LBB5_10:
	sub r24, r9, r24
	jalr r0, r31, 0 | win -1
.Lfunc_end5:
	.size	strlen, .Lfunc_end5-strlen
                                        # -- End function
	.globl	strcpy                          # -- Begin function strcpy
	.p2align	2
	.type	strcpy,@function
strcpy:                                 # @strcpy
# %bb.0:
	win 1
	.globl strcpy$win
strcpy$win:
	addi r14, r30, 0 | addi r10, r0, 0
.LBB6_1:                                # =>This Inner Loop Header: Depth=1
	add r8, r24, r10 | addi r9, r0, 3
	and r8, r8, r9 | addi r9, r0, 0
	bne r8, r9, .LBB6_5
	jal r0, .LBB6_2
.LBB6_5:                                #   in Loop: Header=BB6_1 Depth=1
	add r9, r24, r10 | add r8, r25, r10
	lbu r8, 0(r8)
	sb r8, 0(r9) | addi r9, r0, 1
	add r10, r10, r9 | addi r9, r0, 0
	beq r8, r9, .LBB6_8
	jal r0, .LBB6_1
.LBB6_2:                                # %.preheader1
	lui r8, 526344 | add r9, r25, r10 | add r10, r24, r10
	addi r8, r8, 128
.LBB6_3:                                # =>This Loop Header: Depth=1
                                        #     Child Loop BB6_6 Depth 2
	lw r12, 0(r9) | addi r11, r0, -1 | lui r16, 518120
	xor r11, r12, r11 | add r13, r8, r12 | addi r16, r16, -385
	add r13, r13, r16 | and r11, r11, r8
	and r11, r11, r13 | addi r13, r0, 0
	beq r11, r13, .LBB6_4
.LBB6_6:                                #   Parent Loop BB6_3 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r12, r10, 0 | addi r10, r9, 0 | addi r13, r0, 1
	lbu r16, 0(r10) | add r9, r10, r13 | add r10, r12, r13
	sb r16, 0(r12) | addi r12, r0, 0
	bne r16, r12, .LBB6_6
# %bb.7:                                #   in Loop: Header=BB6_3 Depth=1
	addi r12, r0, 0
	beq r11, r12, .LBB6_3
	jal r0, .LBB6_8
.LBB6_4:                                #   in Loop: Header=BB6_3 Depth=1
	sw r12, 0(r10) | addi r12, r0, 4
	add r10, r10, r12 | add r9, r9, r12 | addi r12, r0, 0
	beq r11, r12, .LBB6_3
.LBB6_8:
	jalr r0, r31, 0 | win -1
.Lfunc_end6:
	.size	strcpy, .Lfunc_end6-strcpy
                                        # -- End function
	.globl	strncpy                         # -- Begin function strncpy
	.p2align	2
	.type	strncpy,@function
strncpy:                                # @strncpy
# %bb.0:
	win 1
	.globl strncpy$win
strncpy$win:
	addi r8, r0, 4 | addi r14, r30, 0
	bltu r26, r8, .LBB7_5
# %bb.1:                                # %.preheader2
	lui r8, 526344
	addi r9, r8, 128 | addi r8, r24, 0
.LBB7_2:                                # =>This Inner Loop Header: Depth=1
	lw r10, 0(r25) | addi r11, r0, -1 | lui r13, 518120
	xor r11, r10, r11 | add r12, r9, r10 | addi r13, r13, -385
	add r12, r12, r13 | and r11, r11, r9
	and r11, r11, r12 | addi r12, r0, 0
	bne r11, r12, .LBB7_6
# %bb.3:                                #   in Loop: Header=BB7_2 Depth=1
	sw r10, 0(r8) | addi r10, r0, 4
	add r8, r8, r10 | add r25, r25, r10 | addi r10, r0, -4
	add r26, r26, r10 | addi r10, r0, 3
	bltu r10, r26, .LBB7_2
# %bb.4:
	addi r9, r0, 0
	beq r26, r9, .LBB7_13
	jal r0, .LBB7_6
.LBB7_5:
	addi r9, r0, 0 | addi r8, r24, 0
	beq r26, r9, .LBB7_13
.LBB7_6:                                # =>This Inner Loop Header: Depth=1
	lbu r9, 0(r25) | addi r10, r0, 0
	bne r9, r10, .LBB7_7
	jal r0, .LBB7_8
.LBB7_7:                                #   in Loop: Header=BB7_6 Depth=1
	addi r10, r0, 1 | sb r9, 0(r8) | addi r9, r0, 0
	add r25, r25, r10 | add r10, r8, r10 | addi r8, r0, -1
	add r26, r26, r8 | addi r8, r10, 0
	beq r26, r9, .LBB7_13
	jal r0, .LBB7_6
.LBB7_8:                                # %.preheader
	addi r9, r0, 0 | addi r11, r0, 13
	sub r10, r26, r9
	blt r10, r11, .LBB7_12
# %bb.9:
	setrot 0, 0, 0, 0, 0, 0
	addi r16, r9, 0 | addi r18, r10, 0 | addi r10, r0, 8
	addi r11, r0, 1 | setrot 0, 8, 0, 0, 0, 0
.LBB7_10:                               # =>This Inner Loop Header: Depth=1
	addi r17, r16, 1 | add r16, r8, r16 | addi r19, r18, -1
	sb r0, 0(r16)
	rot 3 | bne r18, r11, .LBB7_10
# %bb.11:
	setrot 0, 0, 0, 0, 0, 0
	jal r0, .LBB7_13
.LBB7_12:                               # =>This Inner Loop Header: Depth=1
	add r10, r8, r9 | addi r11, r0, 0
	sb r11, 0(r10) | addi r10, r0, 1
	add r9, r9, r10
	bne r26, r9, .LBB7_12
.LBB7_13:
	jalr r0, r31, 0 | win -1
.Lfunc_end7:
	.size	strncpy, .Lfunc_end7-strncpy
                                        # -- End function
	.globl	strcat                          # -- Begin function strcat
	.p2align	2
	.type	strcat,@function
strcat:                                 # @strcat
# %bb.0:
	win 1
	.globl strcat$win
strcat$win:
	addi r8, r0, 3 | addi r10, r0, 0 | addi r14, r30, 0
	and r9, r24, r8 | addi r8, r24, 0
	beq r9, r10, .LBB8_6
# %bb.1:
	lbu r8, 0(r24) | addi r9, r0, 0
	beq r8, r9, .LBB8_2
# %bb.3:                                # %.preheader1
	addi r8, r0, 1 | addi r9, r24, 0
	add r8, r24, r8
.LBB8_5:                                # =>This Inner Loop Header: Depth=1
	addi r10, r0, 1 | addi r11, r0, 3
	add r10, r9, r10
	and r10, r10, r11 | addi r11, r0, 0
	bne r10, r11, .LBB8_4
	jal r0, .LBB8_6
.LBB8_4:                                #   in Loop: Header=BB8_5 Depth=1
	addi r11, r0, 1 | lbu r10, 0(r8)
	add r8, r8, r11 | add r9, r9, r11 | addi r11, r0, 0
	beq r10, r11, .LBB8_10
	jal r0, .LBB8_5
.LBB8_6:
	lui r9, 526344
	addi r10, r9, 128 | addi r9, r0, -1
	add r11, r8, r9
.LBB8_7:                                # =>This Inner Loop Header: Depth=1
	addi r12, r0, -1 | lui r13, 518120 | addi r9, r11, 0
	lw r11, 0(r8) | addi r13, r13, -385
	xor r12, r11, r12 | add r11, r10, r11
	add r11, r11, r13 | and r12, r12, r10 | addi r13, r0, 0
	and r12, r12, r11 | addi r11, r0, 4
	add r8, r8, r11 | add r11, r9, r11
	beq r12, r13, .LBB8_7
# %bb.8:                                # %.preheader
	addi r10, r0, -4
.LBB8_9:                                # =>This Inner Loop Header: Depth=1
	add r11, r8, r10 | addi r12, r0, 1
	lbu r11, 0(r11) | add r9, r9, r12 | add r10, r10, r12
	addi r12, r0, 0
	bne r11, r12, .LBB8_9
	jal r0, .LBB8_10
.LBB8_2:
	addi r9, r24, 0
.LBB8_10:
	sub r8, r9, r24
.LBB8_11:                               # =>This Inner Loop Header: Depth=1
	addi r9, r0, 1 | add r11, r24, r8
	add r10, r25, r9 | lbu r12, 0(r25) | add r8, r8, r9
	addi r9, r0, 0 | sb r12, 0(r11) | addi r25, r10, 0
	bne r12, r9, .LBB8_11
# %bb.12:
	jalr r0, r31, 0 | win -1
.Lfunc_end8:
	.size	strcat, .Lfunc_end8-strcat
                                        # -- End function
	.globl	strncat                         # -- Begin function strncat
	.p2align	2
	.type	strncat,@function
strncat:                                # @strncat
# %bb.0:
	win 1
	.globl strncat$win
strncat$win:
	addi r8, r0, 3 | addi r10, r0, 0 | addi r14, r30, 0
	and r8, r24, r8 | addi r9, r24, 0
	beq r8, r10, .LBB9_6
# %bb.1:
	lbu r8, 0(r24) | addi r9, r0, 0
	beq r8, r9, .LBB9_2
# %bb.3:                                # %.preheader2
	addi r8, r0, 1
	add r9, r24, r8 | addi r8, r24, 0
.LBB9_5:                                # =>This Inner Loop Header: Depth=1
	addi r10, r0, 1 | addi r11, r0, 3
	add r10, r8, r10
	and r10, r10, r11 | addi r11, r0, 0
	bne r10, r11, .LBB9_4
	jal r0, .LBB9_6
.LBB9_4:                                #   in Loop: Header=BB9_5 Depth=1
	addi r11, r0, 1 | lbu r10, 0(r9)
	add r9, r9, r11 | add r8, r8, r11 | addi r11, r0, 0
	beq r10, r11, .LBB9_10
	jal r0, .LBB9_5
.LBB9_6:
	lui r8, 526344
	addi r10, r8, 128 | addi r8, r0, -1
	add r11, r9, r8
.LBB9_7:                                # =>This Inner Loop Header: Depth=1
	addi r12, r0, -1 | lui r13, 518120 | addi r8, r11, 0
	lw r11, 0(r9) | addi r13, r13, -385
	xor r12, r11, r12 | add r11, r10, r11
	add r11, r11, r13 | and r12, r12, r10 | addi r13, r0, 0
	and r12, r12, r11 | addi r11, r0, 4
	add r9, r9, r11 | add r11, r8, r11
	beq r12, r13, .LBB9_7
# %bb.8:                                # %.preheader1
	addi r10, r0, -4
.LBB9_9:                                # =>This Inner Loop Header: Depth=1
	add r11, r9, r10 | addi r12, r0, 1
	lbu r11, 0(r11) | add r8, r8, r12 | add r10, r10, r12
	addi r12, r0, 0
	bne r11, r12, .LBB9_9
	jal r0, .LBB9_10
.LBB9_2:
	addi r8, r24, 0
.LBB9_10:
	addi r9, r0, 0
	beq r26, r9, .LBB9_11
.LBB9_12:                               # =>This Inner Loop Header: Depth=1
	lbu r10, 0(r25) | addi r9, r0, 0
	beq r10, r9, .LBB9_13
# %bb.14:                               #   in Loop: Header=BB9_12 Depth=1
	addi r9, r0, 1 | sb r10, 0(r8) | addi r10, r0, 0
	add r25, r25, r9 | add r9, r8, r9 | addi r8, r0, -1
	add r26, r26, r8 | addi r8, r9, 0
	bne r26, r10, .LBB9_12
	jal r0, .LBB9_15
.LBB9_11:
	addi r9, r8, 0
	jal r0, .LBB9_15
.LBB9_13:
	addi r9, r8, 0
.LBB9_15:
	addi r8, r0, 0
	sb r8, 0(r9)
	jalr r0, r31, 0 | win -1
.Lfunc_end9:
	.size	strncat, .Lfunc_end9-strncat
                                        # -- End function
	.globl	strcmp                          # -- Begin function strcmp
	.p2align	2
	.type	strcmp,@function
strcmp:                                 # @strcmp
# %bb.0:
	win 1
	.globl strcmp$win
strcmp$win:
	addi r8, r0, 3 | addi r9, r0, 0 | addi r14, r30, 0
	and r8, r24, r8
	beq r8, r9, .LBB10_6
# %bb.1:                                # %.preheader
	addi r8, r0, 1
	add r9, r24, r8
.LBB10_2:                               # =>This Inner Loop Header: Depth=1
	lbu r10, 0(r24) | lbu r8, 0(r25)
	beq r10, r8, .LBB10_4
	jal r0, .LBB10_3
.LBB10_4:                               #   in Loop: Header=BB10_2 Depth=1
	addi r8, r0, 0
	beq r10, r8, .LBB10_19
# %bb.5:                                #   in Loop: Header=BB10_2 Depth=1
	addi r8, r0, 1 | addi r10, r0, 3
	and r10, r9, r10 | add r24, r24, r8 | add r25, r25, r8
	add r9, r9, r8 | addi r8, r0, 0
	bne r10, r8, .LBB10_2
.LBB10_6:
	lui r8, 526344
	addi r9, r8, 128
.LBB10_7:                               # =>This Inner Loop Header: Depth=1
	lw r10, 0(r24) | lw r11, 0(r25)
	beq r10, r11, .LBB10_18
	jal r0, .LBB10_8
.LBB10_18:                              #   in Loop: Header=BB10_7 Depth=1
	lui r11, 518120 | add r8, r9, r10
	addi r11, r11, -385
	add r8, r8, r11 | addi r11, r0, -1
	xor r10, r10, r11
	and r10, r10, r9
	and r10, r10, r8 | addi r8, r0, 0
	beq r10, r8, .LBB10_17
	jal r0, .LBB10_19
.LBB10_8:                               #   in Loop: Header=BB10_7 Depth=1
	addi r8, r0, 255
	and r12, r10, r8 | and r8, r11, r8
	beq r12, r8, .LBB10_10
	jal r0, .LBB10_9
.LBB10_10:                              #   in Loop: Header=BB10_7 Depth=1
	addi r8, r0, 0
	beq r12, r8, .LBB10_19
# %bb.11:                               #   in Loop: Header=BB10_7 Depth=1
	addi r8, r0, 8 | addi r13, r0, 255
	srl r12, r10, r8 | srl r8, r11, r8
	and r12, r12, r13 | and r8, r8, r13
	bne r12, r8, .LBB10_9
# %bb.12:                               #   in Loop: Header=BB10_7 Depth=1
	addi r8, r0, 0
	beq r12, r8, .LBB10_19
# %bb.13:                               #   in Loop: Header=BB10_7 Depth=1
	addi r8, r0, 16 | addi r13, r0, 255
	srl r12, r10, r8 | srl r8, r11, r8
	and r12, r12, r13 | and r8, r8, r13
	bne r12, r8, .LBB10_9
# %bb.14:                               #   in Loop: Header=BB10_7 Depth=1
	addi r8, r0, 0
	beq r12, r8, .LBB10_19
# %bb.15:                               #   in Loop: Header=BB10_7 Depth=1
	addi r8, r0, 24
	srl r12, r10, r8 | srl r8, r11, r8
	bne r12, r8, .LBB10_9
# %bb.16:                               #   in Loop: Header=BB10_7 Depth=1
	lui r11, 4096 | addi r8, r0, 0
	addi r11, r11, 0
	bltu r10, r11, .LBB10_19
.LBB10_17:                              #   in Loop: Header=BB10_7 Depth=1
	addi r8, r0, 4
	add r24, r24, r8 | add r25, r25, r8
	jal r0, .LBB10_7
.LBB10_9:
	sub r8, r12, r8
	jal r0, .LBB10_19
.LBB10_3:
	sub r8, r10, r8
.LBB10_19:
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end10:
	.size	strcmp, .Lfunc_end10-strcmp
                                        # -- End function
	.globl	strncmp                         # -- Begin function strncmp
	.p2align	2
	.type	strncmp,@function
strncmp:                                # @strncmp
# %bb.0:
	win 1
	.globl strncmp$win
strncmp$win:
	addi r8, r0, 4 | addi r14, r30, 0
	bltu r26, r8, .LBB11_13
# %bb.1:                                # %.preheader1
	lui r8, 526344
	addi r9, r8, 128
.LBB11_2:                               # =>This Inner Loop Header: Depth=1
	lw r10, 0(r24) | lw r11, 0(r25)
	beq r10, r11, .LBB11_19
	jal r0, .LBB11_3
.LBB11_19:                              #   in Loop: Header=BB11_2 Depth=1
	lui r11, 518120 | add r8, r9, r10
	addi r11, r11, -385
	add r8, r8, r11 | addi r11, r0, -1
	xor r10, r10, r11
	and r10, r10, r9
	and r10, r10, r8 | addi r8, r0, 0
	beq r10, r8, .LBB11_12
	jal r0, .LBB11_18
.LBB11_3:                               #   in Loop: Header=BB11_2 Depth=1
	addi r8, r0, 255
	and r12, r10, r8 | and r8, r11, r8
	beq r12, r8, .LBB11_5
	jal r0, .LBB11_4
.LBB11_5:                               #   in Loop: Header=BB11_2 Depth=1
	addi r8, r0, 0
	beq r12, r8, .LBB11_18
# %bb.6:                                #   in Loop: Header=BB11_2 Depth=1
	addi r8, r0, 8 | addi r13, r0, 255
	srl r12, r10, r8 | srl r8, r11, r8
	and r12, r12, r13 | and r8, r8, r13
	bne r12, r8, .LBB11_4
# %bb.7:                                #   in Loop: Header=BB11_2 Depth=1
	addi r8, r0, 0
	beq r12, r8, .LBB11_18
# %bb.8:                                #   in Loop: Header=BB11_2 Depth=1
	addi r8, r0, 16 | addi r13, r0, 255
	srl r12, r10, r8 | srl r8, r11, r8
	and r12, r12, r13 | and r8, r8, r13
	bne r12, r8, .LBB11_4
# %bb.9:                                #   in Loop: Header=BB11_2 Depth=1
	addi r8, r0, 0
	beq r12, r8, .LBB11_18
# %bb.10:                               #   in Loop: Header=BB11_2 Depth=1
	addi r8, r0, 24
	srl r12, r10, r8 | srl r8, r11, r8
	bne r12, r8, .LBB11_4
# %bb.11:                               #   in Loop: Header=BB11_2 Depth=1
	lui r11, 4096 | addi r8, r0, 0
	addi r11, r11, 0
	bltu r10, r11, .LBB11_18
.LBB11_12:                              #   in Loop: Header=BB11_2 Depth=1
	addi r8, r0, 4
	add r24, r24, r8 | add r25, r25, r8 | addi r8, r0, -4
	add r26, r26, r8 | addi r8, r0, 3
	bltu r8, r26, .LBB11_2
.LBB11_13:
	addi r8, r0, 0
	beq r26, r8, .LBB11_18
.LBB11_14:                              # =>This Inner Loop Header: Depth=1
	lbu r8, 0(r24) | lbu r9, 0(r25) | addi r10, r0, 0
	beq r8, r10, .LBB11_17
# %bb.15:                               #   in Loop: Header=BB11_14 Depth=1
	bne r8, r9, .LBB11_17
# %bb.16:                               #   in Loop: Header=BB11_14 Depth=1
	addi r8, r0, 1
	add r24, r24, r8 | add r25, r25, r8 | addi r8, r0, -1
	add r26, r26, r8 | addi r8, r0, 0
	beq r26, r8, .LBB11_18
	jal r0, .LBB11_14
.LBB11_4:
	sub r8, r12, r8
	jal r0, .LBB11_18
.LBB11_17:
	sub r8, r8, r9
.LBB11_18:
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end11:
	.size	strncmp, .Lfunc_end11-strncmp
                                        # -- End function
	.globl	strchr                          # -- Begin function strchr
	.p2align	2
	.type	strchr,@function
strchr:                                 # @strchr
# %bb.0:
	win 1
	.globl strchr$win
strchr$win:
	addi r8, r0, 3 | addi r9, r0, 0 | addi r14, r30, 0
	and r8, r24, r8
	beq r8, r9, .LBB12_6
# %bb.1:
	addi r8, r0, 1
	add r9, r24, r8
.LBB12_2:                               # =>This Inner Loop Header: Depth=1
	addi r8, r0, 255 | lbu r10, 0(r24)
	and r8, r25, r8
	beq r10, r8, .LBB12_3
# %bb.4:                                #   in Loop: Header=BB12_2 Depth=1
	addi r8, r0, 0
	beq r10, r8, .LBB12_11
# %bb.5:                                #   in Loop: Header=BB12_2 Depth=1
	addi r8, r0, 1 | addi r10, r0, 3
	and r10, r9, r10 | add r24, r24, r8 | add r9, r9, r8
	addi r8, r0, 0
	bne r10, r8, .LBB12_2
.LBB12_6:
	lui r8, 526344 | addi r10, r0, 255
	addi r9, r8, 128 | addi r8, r8, 129 | and r10, r25, r10
	add r8, r9, r8
	mul r11, r10, r8
.LBB12_7:                               # =>This Inner Loop Header: Depth=1
	lw r12, 0(r24) | addi r13, r0, -1 | lui r16, 518120
	xor r8, r12, r11 | addi r16, r16, -385
	xor r13, r8, r13 | add r8, r9, r8
	add r8, r8, r16 | and r13, r13, r9
	and r8, r13, r8 | addi r13, r0, 0
	bne r8, r13, .LBB12_9
# %bb.8:                                #   in Loop: Header=BB12_7 Depth=1
	lui r13, 518120 | add r8, r9, r12
	addi r13, r13, -385
	add r8, r8, r13 | addi r13, r0, -1
	xor r13, r12, r13
	and r13, r13, r9
	and r8, r13, r8 | addi r13, r0, 0
	beq r8, r13, .LBB12_19
.LBB12_9:                               #   in Loop: Header=BB12_7 Depth=1
	addi r8, r0, 255
	and r13, r12, r8 | addi r8, r0, 0
	bne r13, r10, .LBB12_12
	jal r0, .LBB12_10
.LBB12_12:                              #   in Loop: Header=BB12_7 Depth=1
	addi r8, r0, 0
	beq r13, r8, .LBB12_11
# %bb.13:                               #   in Loop: Header=BB12_7 Depth=1
	addi r8, r0, 8 | addi r13, r0, 255
	srl r8, r12, r8
	and r13, r8, r13 | addi r8, r0, 1
	beq r13, r10, .LBB12_10
# %bb.14:                               #   in Loop: Header=BB12_7 Depth=1
	addi r8, r0, 0
	beq r13, r8, .LBB12_11
# %bb.15:                               #   in Loop: Header=BB12_7 Depth=1
	addi r8, r0, 16 | addi r13, r0, 255
	srl r8, r12, r8
	and r13, r8, r13 | addi r8, r0, 2
	beq r13, r10, .LBB12_10
# %bb.16:                               #   in Loop: Header=BB12_7 Depth=1
	addi r8, r0, 0
	beq r13, r8, .LBB12_11
# %bb.17:                               #   in Loop: Header=BB12_7 Depth=1
	addi r8, r0, 24
	srl r13, r12, r8 | addi r8, r0, 3
	beq r13, r10, .LBB12_10
# %bb.18:                               #   in Loop: Header=BB12_7 Depth=1
	lui r13, 4096 | addi r8, r0, 0
	addi r13, r13, 0
	bltu r12, r13, .LBB12_11
.LBB12_19:                              #   in Loop: Header=BB12_7 Depth=1
	addi r8, r0, 4
	add r24, r24, r8
	jal r0, .LBB12_7
.LBB12_3:
	addi r8, r24, 0
	jal r0, .LBB12_11
.LBB12_10:
	add r8, r24, r8
.LBB12_11:
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end12:
	.size	strchr, .Lfunc_end12-strchr
                                        # -- End function
	.globl	strrchr                         # -- Begin function strrchr
	.p2align	2
	.type	strrchr,@function
strrchr:                                # @strrchr
# %bb.0:
	win 1
	.globl strrchr$win
strrchr$win:
	addi r8, r24, 0 | addi r24, r0, 0 | addi r10, r0, 3
	sub r9, r24, r8 | addi r14, r30, 0
	and r9, r9, r10 | addi r10, r8, 0
	add r9, r8, r9
.LBB13_1:                               # =>This Inner Loop Header: Depth=1
	addi r11, r0, 3 | addi r12, r0, 0
	and r11, r8, r11
	beq r11, r12, .LBB13_4
# %bb.2:                                #   in Loop: Header=BB13_1 Depth=1
	addi r11, r0, 255 | lbu r12, 0(r10)
	and r11, r25, r11
	pcmp.r p1, r12, r11, eq | addi r11, r0, 1
	psel r24, r10, r24, p1 | add r10, r10, r11 | add r8, r8, r11 | addi r11, r0, 0
	beq r12, r11, .LBB13_3
	jal r0, .LBB13_1
.LBB13_3:
	jalr r0, r31, 0 | win -1
.LBB13_4:
	lui r11, 526344 | addi r10, r0, 255
	addi r8, r11, 128 | addi r11, r11, 129 | and r10, r25, r10
	add r11, r8, r11
	mul r11, r10, r11
.LBB13_5:                               # =>This Inner Loop Header: Depth=1
	lw r12, 0(r9) | addi r13, r0, -1 | lui r17, 518120
	xor r13, r12, r13 | add r16, r8, r12 | addi r17, r17, -385
	add r16, r16, r17 | and r13, r13, r8
	and r13, r13, r16 | addi r16, r0, 0
	bne r13, r16, .LBB13_7
# %bb.6:                                #   in Loop: Header=BB13_5 Depth=1
	xor r13, r12, r11 | addi r16, r0, -1 | lui r17, 518120
	xor r16, r13, r16 | add r13, r8, r13 | addi r17, r17, -385
	add r13, r13, r17 | and r16, r16, r8
	and r13, r16, r13 | addi r16, r0, 0
	beq r13, r16, .LBB13_11
.LBB13_7:                               #   in Loop: Header=BB13_5 Depth=1
	addi r13, r0, 255 | addi r16, r0, 0
	and r13, r12, r13
	pcmp.r p1, r13, r10, eq
	psel r24, r9, r24, p1 | beq r13, r16, .LBB13_3
# %bb.8:                                #   in Loop: Header=BB13_5 Depth=1
	addi r13, r0, 8 | addi r16, r0, 255
	srl r13, r12, r13
	and r13, r13, r16 | addi r16, r0, 1
	add r16, r9, r16 | pcmp.r p1, r13, r10, eq
	psel r24, r16, r24, p1 | addi r16, r0, 0
	beq r13, r16, .LBB13_3
# %bb.9:                                #   in Loop: Header=BB13_5 Depth=1
	addi r13, r0, 16 | addi r16, r0, 255
	srl r13, r12, r13
	and r13, r13, r16 | addi r16, r0, 2
	add r16, r9, r16 | pcmp.r p1, r13, r10, eq
	psel r24, r16, r24, p1 | addi r16, r0, 0
	beq r13, r16, .LBB13_3
# %bb.10:                               #   in Loop: Header=BB13_5 Depth=1
	addi r13, r0, 24 | addi r16, r0, 3
	srl r13, r12, r13 | add r16, r9, r16
	pcmp.r p1, r13, r10, eq | lui r13, 4096
	addi r13, r13, 0 | psel r24, r16, r24, p1
	bltu r12, r13, .LBB13_3
.LBB13_11:                              #   in Loop: Header=BB13_5 Depth=1
	addi r12, r0, 4
	add r9, r9, r12
	jal r0, .LBB13_5
.Lfunc_end13:
	.size	strrchr, .Lfunc_end13-strrchr
                                        # -- End function
	.globl	strstr                          # -- Begin function strstr
	.p2align	2
	.type	strstr,@function
strstr:                                 # @strstr
# %bb.0:
	win 1
	.globl strstr$win
strstr$win:
	lbu r9, 0(r25) | addi r8, r0, 0 | addi r14, r30, 0
	beq r9, r8, .LBB14_27
# %bb.1:
	lui r8, 526344 | addi r12, r0, 0
	addi r10, r8, 128 | addi r8, r0, 3
	and r11, r25, r8 | addi r8, r25, 0
	beq r11, r12, .LBB14_5
# %bb.2:                                # %.preheader14
	addi r8, r0, 1 | addi r11, r25, 0
	add r8, r25, r8
.LBB14_3:                               # =>This Inner Loop Header: Depth=1
	addi r12, r0, 1 | addi r13, r0, 3
	add r12, r11, r12
	and r12, r12, r13 | addi r13, r0, 0
	bne r12, r13, .LBB14_4
	jal r0, .LBB14_5
.LBB14_4:                               #   in Loop: Header=BB14_3 Depth=1
	addi r13, r0, 1 | lbu r12, 0(r8)
	add r8, r8, r13 | add r11, r11, r13 | addi r13, r0, 0
	beq r12, r13, .LBB14_9
	jal r0, .LBB14_3
.LBB14_5:
	addi r11, r0, -1
	add r12, r8, r11
.LBB14_6:                               # =>This Inner Loop Header: Depth=1
	addi r13, r0, -1 | lui r16, 518120 | addi r11, r12, 0
	lw r12, 0(r8) | addi r16, r16, -385
	xor r13, r12, r13 | add r12, r10, r12
	add r12, r12, r16 | and r13, r13, r10 | addi r16, r0, 0
	and r13, r13, r12 | addi r12, r0, 4
	add r8, r8, r12 | add r12, r11, r12
	beq r13, r16, .LBB14_6
# %bb.7:                                # %.preheader13
	addi r12, r0, -4
.LBB14_8:                               # =>This Inner Loop Header: Depth=1
	add r13, r8, r12 | addi r16, r0, 1
	lbu r13, 0(r13) | add r11, r11, r16 | add r12, r12, r16
	addi r16, r0, 0
	bne r13, r16, .LBB14_8
.LBB14_9:
	sub r8, r11, r25 | addi r11, r0, 1
	beq r8, r11, .LBB14_10
	jal r0, .LBB14_28
.LBB14_10:
	addi r8, r0, 3 | addi r11, r0, 0
	and r8, r24, r8
	beq r8, r11, .LBB14_15
# %bb.11:                               # %.preheader
	addi r8, r0, 1
	add r11, r24, r8
.LBB14_12:                              # =>This Inner Loop Header: Depth=1
	lbu r12, 0(r24)
	beq r12, r9, .LBB14_27
# %bb.13:                               #   in Loop: Header=BB14_12 Depth=1
	addi r8, r0, 0
	beq r12, r8, .LBB14_57
# %bb.14:                               #   in Loop: Header=BB14_12 Depth=1
	addi r8, r0, 1 | addi r12, r0, 3
	and r12, r11, r12 | add r24, r24, r8 | add r11, r11, r8
	addi r8, r0, 0
	bne r12, r8, .LBB14_12
.LBB14_15:
	lui r8, 526344
	addi r8, r8, 129
	add r8, r10, r8
	mul r11, r9, r8
.LBB14_16:                              # =>This Inner Loop Header: Depth=1
	lw r12, 0(r24) | addi r13, r0, -1 | lui r16, 518120
	xor r8, r12, r11 | addi r16, r16, -385
	xor r13, r8, r13 | add r8, r10, r8
	add r8, r8, r16 | and r13, r13, r10
	and r8, r13, r8 | addi r13, r0, 0
	bne r8, r13, .LBB14_18
# %bb.17:                               #   in Loop: Header=BB14_16 Depth=1
	lui r13, 518120 | add r8, r10, r12
	addi r13, r13, -385
	add r8, r8, r13 | addi r13, r0, -1
	xor r13, r12, r13
	and r13, r13, r10
	and r8, r13, r8 | addi r13, r0, 0
	beq r8, r13, .LBB14_26
.LBB14_18:                              #   in Loop: Header=BB14_16 Depth=1
	addi r8, r0, 255
	and r13, r12, r8 | addi r8, r0, 0
	bne r13, r9, .LBB14_19
	jal r0, .LBB14_56
.LBB14_19:                              #   in Loop: Header=BB14_16 Depth=1
	addi r8, r0, 0
	beq r13, r8, .LBB14_57
# %bb.20:                               #   in Loop: Header=BB14_16 Depth=1
	addi r8, r0, 8 | addi r13, r0, 255
	srl r8, r12, r8
	and r13, r8, r13 | addi r8, r0, 1
	beq r13, r9, .LBB14_56
# %bb.21:                               #   in Loop: Header=BB14_16 Depth=1
	addi r8, r0, 0
	beq r13, r8, .LBB14_57
# %bb.22:                               #   in Loop: Header=BB14_16 Depth=1
	addi r8, r0, 16 | addi r13, r0, 255
	srl r8, r12, r8
	and r13, r8, r13 | addi r8, r0, 2
	beq r13, r9, .LBB14_56
# %bb.23:                               #   in Loop: Header=BB14_16 Depth=1
	addi r8, r0, 0
	beq r13, r8, .LBB14_57
# %bb.24:                               #   in Loop: Header=BB14_16 Depth=1
	addi r8, r0, 24
	srl r13, r12, r8 | addi r8, r0, 3
	beq r13, r9, .LBB14_56
# %bb.25:                               #   in Loop: Header=BB14_16 Depth=1
	lui r13, 4096 | addi r8, r0, 0
	addi r13, r13, 0
	bltu r12, r13, .LBB14_57
.LBB14_26:                              #   in Loop: Header=BB14_16 Depth=1
	addi r8, r0, 4
	add r24, r24, r8
	jal r0, .LBB14_16
.LBB14_27:
	addi r8, r24, 0
	jal r0, .LBB14_57
.LBB14_28:
	lui r11, 526344 | addi r12, r0, 1 | addi r13, r0, -1
	addi r11, r11, 129 | add r12, r25, r12 | add r13, r8, r13
	add r11, r10, r11
	mul r11, r9, r11
.LBB14_29:                              # =>This Loop Header: Depth=1
                                        #     Child Loop BB14_31 Depth 2
                                        #     Child Loop BB14_35 Depth 2
                                        #     Child Loop BB14_49 Depth 2
                                        #     Child Loop BB14_52 Depth 2
	addi r8, r0, 3 | addi r16, r0, 0
	and r8, r24, r8
	beq r8, r16, .LBB14_35
# %bb.30:                               # %.preheader9
                                        #   in Loop: Header=BB14_29 Depth=1
	addi r8, r0, 1
	add r16, r24, r8
.LBB14_31:                              #   Parent Loop BB14_29 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lbu r17, 0(r24)
	beq r17, r9, .LBB14_45
# %bb.32:                               #   in Loop: Header=BB14_31 Depth=2
	addi r8, r0, 0
	beq r17, r8, .LBB14_57
# %bb.33:                               #   in Loop: Header=BB14_31 Depth=2
	addi r8, r0, 1 | addi r17, r0, 3
	and r17, r16, r17 | add r24, r24, r8 | add r16, r16, r8
	addi r8, r0, 0
	bne r17, r8, .LBB14_31
	jal r0, .LBB14_35
.LBB14_44:                              #   in Loop: Header=BB14_35 Depth=2
	lui r17, 4096 | addi r8, r0, 0
	addi r17, r17, 0
	bltu r16, r17, .LBB14_57
.LBB14_34:                              #   in Loop: Header=BB14_35 Depth=2
	addi r8, r0, 4
	add r24, r24, r8
.LBB14_35:                              #   Parent Loop BB14_29 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lw r16, 0(r24) | addi r17, r0, -1 | lui r18, 518120
	xor r8, r16, r11 | addi r18, r18, -385
	xor r17, r8, r17 | add r8, r10, r8
	add r8, r8, r18 | and r17, r17, r10
	and r8, r17, r8 | addi r17, r0, 0
	bne r8, r17, .LBB14_37
# %bb.36:                               #   in Loop: Header=BB14_35 Depth=2
	lui r17, 518120 | add r8, r10, r16
	addi r17, r17, -385
	add r8, r8, r17 | addi r17, r0, -1
	xor r17, r16, r17
	and r17, r17, r10
	and r8, r17, r8 | addi r17, r0, 0
	beq r8, r17, .LBB14_34
.LBB14_37:                              #   in Loop: Header=BB14_35 Depth=2
	addi r8, r0, 255
	and r17, r16, r8 | addi r8, r0, 0
	beq r17, r9, .LBB14_46
# %bb.38:                               #   in Loop: Header=BB14_35 Depth=2
	addi r8, r0, 0
	beq r17, r8, .LBB14_57
# %bb.39:                               #   in Loop: Header=BB14_35 Depth=2
	addi r8, r0, 8 | addi r17, r0, 255
	srl r8, r16, r8
	and r17, r8, r17 | addi r8, r0, 1
	beq r17, r9, .LBB14_46
# %bb.40:                               #   in Loop: Header=BB14_35 Depth=2
	addi r8, r0, 0
	beq r17, r8, .LBB14_57
# %bb.41:                               #   in Loop: Header=BB14_35 Depth=2
	addi r8, r0, 16 | addi r17, r0, 255
	srl r8, r16, r8
	and r17, r8, r17 | addi r8, r0, 2
	beq r17, r9, .LBB14_46
# %bb.42:                               #   in Loop: Header=BB14_35 Depth=2
	addi r8, r0, 0
	beq r17, r8, .LBB14_57
# %bb.43:                               #   in Loop: Header=BB14_35 Depth=2
	addi r8, r0, 24
	srl r17, r16, r8 | addi r8, r0, 3
	beq r17, r9, .LBB14_46
	jal r0, .LBB14_44
.LBB14_46:                              #   in Loop: Header=BB14_29 Depth=1
	add r8, r24, r8
.LBB14_47:                              #   in Loop: Header=BB14_29 Depth=1
	addi r16, r0, 1 | addi r19, r0, 4 | addi r17, r13, 0
	add r24, r8, r16 | addi r18, r12, 0
	addi r16, r24, 0
	bltu r13, r19, .LBB14_52
# %bb.48:                               # %.preheader5
                                        #   in Loop: Header=BB14_29 Depth=1
	addi r16, r24, 0 | addi r18, r12, 0 | addi r17, r13, 0
.LBB14_49:                              #   Parent Loop BB14_29 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lw r19, 0(r16) | lw r20, 0(r18)
	bne r19, r20, .LBB14_29
# %bb.50:                               #   in Loop: Header=BB14_49 Depth=2
	lui r21, 518120 | add r20, r10, r19
	addi r21, r21, -385
	add r20, r20, r21 | addi r21, r0, -1
	xor r19, r19, r21
	and r19, r19, r10
	and r19, r19, r20 | addi r20, r0, 0
	bne r19, r20, .LBB14_29
# %bb.51:                               #   in Loop: Header=BB14_49 Depth=2
	addi r19, r0, 4
	add r16, r16, r19 | add r18, r18, r19 | addi r19, r0, -4
	add r17, r17, r19 | addi r19, r0, 3
	bltu r19, r17, .LBB14_49
.LBB14_52:                              #   Parent Loop BB14_29 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r19, r0, 0
	beq r17, r19, .LBB14_57
# %bb.53:                               #   in Loop: Header=BB14_52 Depth=2
	addi r19, r0, -1 | addi r20, r0, 1 | addi r21, r0, 0
	add r17, r17, r19 | lbu r19, 0(r16) | add r16, r16, r20
	add r20, r18, r20 | lbu r18, 0(r18)
	beq r19, r21, .LBB14_29
# %bb.54:                               #   in Loop: Header=BB14_52 Depth=2
	addi r21, r0, 255
	and r21, r18, r21 | addi r18, r20, 0
	beq r19, r21, .LBB14_52
	jal r0, .LBB14_29
.LBB14_45:                              #   in Loop: Header=BB14_29 Depth=1
	addi r8, r24, 0
	jal r0, .LBB14_47
.LBB14_56:
	add r8, r24, r8
.LBB14_57:
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end14:
	.size	strstr, .Lfunc_end14-strstr
                                        # -- End function
	.globl	strspn                          # -- Begin function strspn
	.p2align	2
	.type	strspn,@function
strspn:                                 # @strspn
# %bb.0:
	win 1
	.globl strspn$win
strspn$win:
	addi r8, r24, 0 | addi r14, r30, 0 | addi r10, r0, 1
	addi r9, r25, 0
	jal r15, vsa_scan_set | win 1
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end15:
	.size	strspn, .Lfunc_end15-strspn
                                        # -- End function
	.p2align	2                               # -- Begin function vsa_scan_set
	.type	vsa_scan_set,@function
vsa_scan_set:                           # @vsa_scan_set
# %bb.0:
	win 1
vsa_scan_set$win:
	lbu r8, 0(r25) | addi r9, r0, 0 | addi r14, r30, -32
	beq r8, r9, .LBB16_65
# %bb.1:                                # %.preheader49
	addi r9, r0, 1
	add r10, r25, r9 | addi r9, r0, 0
.LBB16_2:                               # =>This Inner Loop Header: Depth=1
	addi r11, r9, 0 | addi r9, r0, 1 | addi r12, r0, 0
	add r9, r11, r9 | add r11, r10, r11
	lbu r11, 0(r11)
	bne r11, r12, .LBB16_2
# %bb.3:
	addi r10, r0, 0
	bne r9, r10, .LBB16_4
	jal r0, .LBB16_65
.LBB16_4:
	addi r10, r0, 5
	bltu r9, r10, .LBB16_5
	jal r0, .LBB16_71
.LBB16_5:
	lui r9, 526344 | addi r10, r0, 0
	addi r9, r9, 128
	beq r8, r10, .LBB16_8
# %bb.6:                                # %.preheader25
	addi r10, r0, 1 | addi r13, r0, 0 | addi r12, r30, -32
	add r11, r25, r10 | addi r16, r8, 0
.LBB16_7:                               # =>This Inner Loop Header: Depth=1
	addi r10, r0, 255 | addi r17, r0, 0
	and r10, r16, r10 | lui r16, 526344
	addi r16, r16, 129
	add r16, r9, r16
	mul r16, r10, r16 | addi r10, r0, 1
	sw r16, 0(r12) | add r10, r13, r10 | add r13, r11, r13
	lbu r16, 0(r13) | addi r13, r0, 4
	add r12, r12, r13 | addi r13, r10, 0
	beq r16, r17, .LBB16_8
	jal r0, .LBB16_7
.LBB16_8:
	addi r11, r0, 3 | addi r13, r0, 0
	and r12, r24, r11 | addi r11, r24, 0
	beq r12, r13, .LBB16_17
# %bb.9:
	addi r11, r0, 1
	add r12, r25, r11 | addi r11, r24, 0
.LBB16_10:                              # =>This Loop Header: Depth=1
                                        #     Child Loop BB16_11 Depth 2
	addi r18, r0, 0 | lbu r13, 0(r11) | addi r16, r12, 0
	addi r17, r8, 0
	beq r8, r18, .LBB16_13
.LBB16_11:                              #   Parent Loop BB16_10 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r18, r0, 255
	and r19, r13, r18 | and r17, r17, r18
	beq r17, r19, .LBB16_15
# %bb.12:                               #   in Loop: Header=BB16_11 Depth=2
	addi r18, r0, 1 | lbu r17, 0(r16)
	add r16, r16, r18 | addi r18, r0, 0
	beq r17, r18, .LBB16_13
	jal r0, .LBB16_11
.LBB16_13:                              #   in Loop: Header=BB16_10 Depth=1
	addi r16, r0, 0
	bne r26, r16, .LBB16_83
# %bb.14:                               #   in Loop: Header=BB16_10 Depth=1
	addi r16, r0, 255
	and r13, r13, r16 | addi r16, r0, 0
	bne r13, r16, .LBB16_16
	jal r0, .LBB16_83
.LBB16_15:                              #   in Loop: Header=BB16_10 Depth=1
	addi r13, r0, 0
	bne r26, r13, .LBB16_16
	jal r0, .LBB16_83
.LBB16_16:                              #   in Loop: Header=BB16_10 Depth=1
	addi r13, r0, 1 | addi r16, r0, 0
	add r11, r11, r13 | addi r13, r0, 3
	and r13, r11, r13
	beq r13, r16, .LBB16_17
	jal r0, .LBB16_10
.LBB16_17:
	addi r12, r0, 1
	add r12, r25, r12
.LBB16_18:                              # =>This Loop Header: Depth=1
                                        #     Child Loop BB16_22 Depth 2
                                        #     Child Loop BB16_24 Depth 2
                                        #     Child Loop BB16_26 Depth 2
                                        #     Child Loop BB16_41 Depth 2
                                        #     Child Loop BB16_44 Depth 2
                                        #     Child Loop BB16_59 Depth 2
                                        #     Child Loop BB16_30 Depth 2
                                        #     Child Loop BB16_33 Depth 2
                                        #     Child Loop BB16_38 Depth 2
                                        #     Child Loop BB16_51 Depth 2
                                        #     Child Loop BB16_56 Depth 2
	addi r16, r0, 0 | lw r13, 0(r11)
	beq r26, r16, .LBB16_28
# %bb.19:                               #   in Loop: Header=BB16_18 Depth=1
	addi r16, r0, 0 | addi r17, r12, 0 | addi r18, r8, 0
	beq r10, r16, .LBB16_26
# %bb.20:                               # %.preheader20
                                        #   in Loop: Header=BB16_18 Depth=1
	addi r18, r10, 0 | addi r27, r0, 24 | addi r16, r0, 0
	addi r17, r30, -32
	blt r18, r27, .LBB16_24
# %bb.21:                               #   in Loop: Header=BB16_18 Depth=1
	setrot 0, 0, 0, 0, 0, 0
	addi r20, r17, 0 | addi r23, r18, -1 | addi r18, r16, 0
	addi r25, r0, 8 | addi r27, r0, 1 | setrot 0, 8, 0, 0, 0, 0
	lw r16, 0(r20) | lui r19, 518120 | addi r21, r20, 4 | rot 3
.LBB16_22:                              #   Parent Loop BB16_18 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	xor r19, r23, r13 | addi r18, r18, -385
	add r23, r9, r19 | xori r21, r19, -1 | lui r19, 518120
	and r21, r21, r9 | add r18, r23, r18 | addi r23, r22, -1
	and r18, r21, r18 | addi r21, r20, 4
	or r18, r18, r17 | lw r16, 0(r20)
	rot 3 | bne r22, r27, .LBB16_22
# %bb.23:                               #   in Loop: Header=BB16_18 Depth=1
	xor r19, r23, r13 | addi r18, r18, -385
	xori r21, r19, -1 | add r23, r9, r19
	add r18, r23, r18 | and r21, r21, r9
	and r18, r21, r18
	or r18, r18, r17 | rot 3
	addi r25, r17, 0 | setrot 0, 0, 0, 0, 0, 0
	addi r16, r25, 0
	jal r0, .LBB16_25
.LBB16_24:                              #   Parent Loop BB16_18 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lw r19, 0(r17) | addi r20, r0, -1 | lui r22, 518120
	xor r19, r19, r13 | addi r22, r22, -385 | add r18, r18, r20
	xor r21, r19, r20 | add r19, r9, r19
	add r19, r19, r22 | and r21, r21, r9
	and r19, r21, r19
	or r16, r19, r16 | addi r19, r0, 4
	add r17, r17, r19 | addi r19, r0, 0
	bne r18, r19, .LBB16_24
.LBB16_25:                              #   in Loop: Header=BB16_18 Depth=1
	addi r17, r12, 0 | addi r18, r8, 0
	beq r16, r9, .LBB16_64
.LBB16_26:                              #   Parent Loop BB16_18 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r16, r0, 255
	and r19, r13, r16 | and r16, r18, r16
	bne r16, r19, .LBB16_27
	jal r0, .LBB16_40
.LBB16_27:                              #   in Loop: Header=BB16_26 Depth=2
	addi r16, r0, 1 | lbu r18, 0(r17)
	add r17, r17, r16 | addi r16, r0, 0
	beq r18, r16, .LBB16_82
	jal r0, .LBB16_26
.LBB16_28:                              #   in Loop: Header=BB16_18 Depth=1
	lui r18, 518120 | addi r16, r0, -1 | add r17, r9, r13
	addi r18, r18, -385 | xor r16, r13, r16
	add r17, r17, r18 | and r16, r16, r9
	and r16, r16, r17 | addi r17, r0, 0
	beq r10, r17, .LBB16_31
# %bb.29:                               # %.preheader13
                                        #   in Loop: Header=BB16_18 Depth=1
	addi r17, r30, -32 | addi r18, r10, 0
.LBB16_30:                              #   Parent Loop BB16_18 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lw r19, 0(r17) | addi r20, r0, -1 | lui r22, 518120
	xor r19, r19, r13 | addi r22, r22, -385 | add r18, r18, r20
	xor r21, r19, r20 | add r19, r9, r19
	add r19, r19, r22 | and r21, r21, r9
	and r19, r21, r19
	or r16, r19, r16 | addi r19, r0, 4
	add r17, r17, r19 | addi r19, r0, 0
	bne r18, r19, .LBB16_30
.LBB16_31:                              #   in Loop: Header=BB16_18 Depth=1
	addi r17, r0, 0
	beq r16, r17, .LBB16_64
# %bb.32:                               #   in Loop: Header=BB16_18 Depth=1
	addi r18, r0, 0 | addi r17, r12, 0 | addi r16, r8, 0
	beq r8, r18, .LBB16_46
.LBB16_33:                              #   Parent Loop BB16_18 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r18, r0, 255
	and r19, r13, r18 | and r18, r16, r18 | addi r16, r0, 0
	beq r18, r19, .LBB16_92
# %bb.34:                               #   in Loop: Header=BB16_33 Depth=2
	addi r18, r0, 1 | lbu r16, 0(r17)
	add r17, r17, r18 | addi r18, r0, 0
	beq r16, r18, .LBB16_35
	jal r0, .LBB16_33
.LBB16_35:                              #   in Loop: Header=BB16_18 Depth=1
	addi r16, r0, 255
	and r17, r13, r16 | addi r16, r0, 0
	beq r17, r16, .LBB16_92
# %bb.36:                               #   in Loop: Header=BB16_18 Depth=1
	addi r16, r0, 8
	srl r17, r13, r16 | addi r16, r0, 0
	beq r8, r16, .LBB16_48
# %bb.37:                               # %.preheader8
                                        #   in Loop: Header=BB16_18 Depth=1
	addi r18, r12, 0 | addi r16, r8, 0
.LBB16_38:                              #   Parent Loop BB16_18 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r19, r0, 255
	and r20, r17, r19 | and r19, r16, r19 | addi r16, r0, 1
	beq r19, r20, .LBB16_92
# %bb.39:                               #   in Loop: Header=BB16_38 Depth=2
	addi r19, r0, 1 | lbu r16, 0(r18)
	add r18, r18, r19 | addi r19, r0, 0
	bne r16, r19, .LBB16_38
	jal r0, .LBB16_48
.LBB16_40:                              #   in Loop: Header=BB16_18 Depth=1
	addi r16, r0, 8 | addi r18, r12, 0 | addi r19, r8, 0
	srl r17, r13, r16
.LBB16_41:                              #   Parent Loop BB16_18 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r16, r0, 255
	and r20, r17, r16 | and r16, r19, r16
	beq r16, r20, .LBB16_43
# %bb.42:                               #   in Loop: Header=BB16_41 Depth=2
	addi r20, r0, 0 | addi r16, r0, 1
	lbu r19, 0(r18) | add r18, r18, r16
	beq r19, r20, .LBB16_82
	jal r0, .LBB16_41
.LBB16_43:                              #   in Loop: Header=BB16_18 Depth=1
	addi r16, r0, 16 | addi r18, r12, 0 | addi r19, r8, 0
	srl r17, r13, r16
.LBB16_44:                              #   Parent Loop BB16_18 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r16, r0, 255
	and r20, r17, r16 | and r16, r19, r16
	beq r16, r20, .LBB16_58
# %bb.45:                               #   in Loop: Header=BB16_44 Depth=2
	lbu r19, 0(r18) | addi r20, r0, 0 | addi r16, r0, 1
	add r18, r18, r16 | addi r16, r0, 2
	beq r19, r20, .LBB16_82
	jal r0, .LBB16_44
.LBB16_46:                              #   in Loop: Header=BB16_18 Depth=1
	addi r16, r0, 255
	and r17, r13, r16 | addi r16, r0, 0
	beq r17, r16, .LBB16_92
# %bb.47:                               #   in Loop: Header=BB16_18 Depth=1
	addi r16, r0, 8
	srl r17, r13, r16
.LBB16_48:                              #   in Loop: Header=BB16_18 Depth=1
	addi r16, r0, 255 | addi r18, r0, 0
	and r17, r17, r16 | addi r16, r0, 1
	beq r17, r18, .LBB16_92
# %bb.49:                               #   in Loop: Header=BB16_18 Depth=1
	addi r16, r0, 16
	srl r17, r13, r16 | addi r16, r0, 0
	beq r8, r16, .LBB16_61
# %bb.50:                               # %.preheader6
                                        #   in Loop: Header=BB16_18 Depth=1
	addi r18, r12, 0 | addi r16, r8, 0
.LBB16_51:                              #   Parent Loop BB16_18 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r19, r0, 255
	and r20, r17, r19 | and r19, r16, r19 | addi r16, r0, 2
	beq r19, r20, .LBB16_92
# %bb.52:                               #   in Loop: Header=BB16_51 Depth=2
	addi r19, r0, 1 | lbu r16, 0(r18)
	add r18, r18, r19 | addi r19, r0, 0
	bne r16, r19, .LBB16_51
# %bb.53:                               #   in Loop: Header=BB16_18 Depth=1
	addi r16, r0, 255 | addi r18, r0, 0
	and r17, r17, r16 | addi r16, r0, 2
	beq r17, r18, .LBB16_92
# %bb.54:                               #   in Loop: Header=BB16_18 Depth=1
	addi r16, r0, 24
	srl r13, r13, r16 | addi r16, r0, 0
	beq r8, r16, .LBB16_63
# %bb.55:                               # %.preheader3
                                        #   in Loop: Header=BB16_18 Depth=1
	addi r17, r12, 0 | addi r16, r8, 0
.LBB16_56:                              #   Parent Loop BB16_18 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r18, r0, 255
	and r18, r16, r18 | addi r16, r0, 3
	beq r18, r13, .LBB16_92
# %bb.57:                               #   in Loop: Header=BB16_56 Depth=2
	addi r18, r0, 1 | lbu r16, 0(r17)
	add r17, r17, r18 | addi r18, r0, 0
	bne r16, r18, .LBB16_56
	jal r0, .LBB16_63
.LBB16_58:                              #   in Loop: Header=BB16_18 Depth=1
	addi r16, r0, 24 | addi r17, r12, 0 | addi r18, r8, 0
	srl r13, r13, r16
.LBB16_59:                              #   Parent Loop BB16_18 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r16, r0, 255
	and r16, r18, r16
	beq r16, r13, .LBB16_64
# %bb.60:                               #   in Loop: Header=BB16_59 Depth=2
	lbu r18, 0(r17) | addi r19, r0, 0 | addi r16, r0, 1
	add r17, r17, r16 | addi r16, r0, 3
	bne r18, r19, .LBB16_59
	jal r0, .LBB16_82
.LBB16_61:                              #   in Loop: Header=BB16_18 Depth=1
	addi r16, r0, 255 | addi r18, r0, 0
	and r17, r17, r16 | addi r16, r0, 2
	beq r17, r18, .LBB16_92
# %bb.62:                               #   in Loop: Header=BB16_18 Depth=1
	addi r16, r0, 24
	srl r13, r13, r16
.LBB16_63:                              #   in Loop: Header=BB16_18 Depth=1
	addi r17, r0, 0 | addi r16, r0, 3
	bne r13, r17, .LBB16_64
	jal r0, .LBB16_92
.LBB16_64:                              #   in Loop: Header=BB16_18 Depth=1
	addi r13, r0, 4
	add r11, r11, r13
	jal r0, .LBB16_18
.LBB16_65:
	addi r8, r0, 0
	bne r26, r8, .LBB16_168
# %bb.66:
	addi r8, r0, 3 | addi r10, r0, 0
	and r9, r24, r8 | addi r8, r24, 0
	beq r9, r10, .LBB16_77
# %bb.67:
	lbu r8, 0(r24) | addi r9, r0, 0
	beq r8, r9, .LBB16_91
# %bb.68:                               # %.preheader1
	addi r8, r0, 1 | addi r9, r24, 0
	add r8, r24, r8
.LBB16_69:                              # =>This Inner Loop Header: Depth=1
	addi r10, r0, 1 | addi r11, r0, 3
	add r10, r9, r10
	and r10, r10, r11 | addi r11, r0, 0
	bne r10, r11, .LBB16_70
	jal r0, .LBB16_77
.LBB16_70:                              #   in Loop: Header=BB16_69 Depth=1
	addi r11, r0, 1 | lbu r10, 0(r8)
	add r8, r8, r11 | add r9, r9, r11 | addi r11, r0, 0
	beq r10, r11, .LBB16_81
	jal r0, .LBB16_69
.LBB16_71:
	addi r9, r0, 8 | addi r10, r0, 0
	add r9, r24, r9 | lbu r11, 0(r24)
	beq r8, r10, .LBB16_75
# %bb.72:                               # %.preheader47
	addi r10, r0, 1 | addi r12, r8, 0
	add r10, r25, r10
.LBB16_73:                              # =>This Inner Loop Header: Depth=1
	addi r13, r0, 255
	and r16, r11, r13 | and r12, r12, r13
	beq r12, r16, .LBB16_84
# %bb.74:                               #   in Loop: Header=BB16_73 Depth=1
	addi r13, r0, 1 | lbu r12, 0(r10)
	add r10, r10, r13 | addi r13, r0, 0
	beq r12, r13, .LBB16_75
	jal r0, .LBB16_73
.LBB16_75:
	addi r12, r0, 0 | addi r10, r24, 0
	bne r26, r12, .LBB16_167
# %bb.76:
	addi r10, r0, 255 | addi r12, r0, 0
	and r11, r11, r10 | addi r10, r24, 0
	bne r11, r12, .LBB16_85
	jal r0, .LBB16_167
.LBB16_77:
	lui r9, 526344
	addi r10, r9, 128 | addi r9, r0, -1
	add r11, r8, r9
.LBB16_78:                              # =>This Inner Loop Header: Depth=1
	addi r12, r0, -1 | lui r13, 518120 | addi r9, r11, 0
	lw r11, 0(r8) | addi r13, r13, -385
	xor r12, r11, r12 | add r11, r10, r11
	add r11, r11, r13 | and r12, r12, r10 | addi r13, r0, 0
	and r12, r12, r11 | addi r11, r0, 4
	add r8, r8, r11 | add r11, r9, r11
	beq r12, r13, .LBB16_78
# %bb.79:                               # %.preheader
	addi r10, r0, -4
.LBB16_80:                              # =>This Inner Loop Header: Depth=1
	add r11, r8, r10 | addi r12, r0, 1
	lbu r11, 0(r11) | add r9, r9, r12 | add r10, r10, r12
	addi r12, r0, 0
	bne r11, r12, .LBB16_80
.LBB16_81:
	sub r8, r9, r24
	jal r0, .LBB16_168
.LBB16_82:
	sub r8, r11, r24
	add r8, r16, r8
	jal r0, .LBB16_168
.LBB16_83:
	sub r8, r11, r24
	jal r0, .LBB16_168
.LBB16_84:
	addi r11, r0, 0 | addi r10, r24, 0
	beq r26, r11, .LBB16_167
.LBB16_85:
	addi r10, r0, 1 | addi r12, r0, 0
	add r10, r24, r10 | lbu r11, 1(r24)
	beq r8, r12, .LBB16_89
# %bb.86:                               # %.preheader45
	addi r12, r0, 1 | addi r13, r8, 0
	add r12, r25, r12
.LBB16_87:                              # =>This Inner Loop Header: Depth=1
	addi r16, r0, 255
	and r17, r11, r16 | and r13, r13, r16
	beq r13, r17, .LBB16_93
# %bb.88:                               #   in Loop: Header=BB16_87 Depth=1
	addi r16, r0, 1 | lbu r13, 0(r12)
	add r12, r12, r16 | addi r16, r0, 0
	beq r13, r16, .LBB16_89
	jal r0, .LBB16_87
.LBB16_89:
	addi r12, r0, 0
	bne r26, r12, .LBB16_167
# %bb.90:
	addi r12, r0, 255
	and r11, r11, r12 | addi r12, r0, 0
	beq r11, r12, .LBB16_167
	jal r0, .LBB16_94
.LBB16_91:
	addi r9, r24, 0
	sub r8, r9, r24
	jal r0, .LBB16_168
.LBB16_92:
	sub r8, r11, r24
	add r8, r8, r16
	jal r0, .LBB16_168
.LBB16_93:
	addi r11, r0, 0
	beq r26, r11, .LBB16_167
.LBB16_94:
	addi r10, r0, 2 | addi r12, r0, 0
	add r10, r24, r10 | lbu r11, 2(r24)
	beq r8, r12, .LBB16_98
# %bb.95:                               # %.preheader43
	addi r12, r0, 1 | addi r13, r8, 0
	add r12, r25, r12
.LBB16_96:                              # =>This Inner Loop Header: Depth=1
	addi r16, r0, 255
	and r17, r11, r16 | and r13, r13, r16
	beq r13, r17, .LBB16_100
# %bb.97:                               #   in Loop: Header=BB16_96 Depth=1
	addi r16, r0, 1 | lbu r13, 0(r12)
	add r12, r12, r16 | addi r16, r0, 0
	beq r13, r16, .LBB16_98
	jal r0, .LBB16_96
.LBB16_98:
	addi r12, r0, 0
	bne r26, r12, .LBB16_167
# %bb.99:
	addi r12, r0, 255
	and r11, r11, r12 | addi r12, r0, 0
	beq r11, r12, .LBB16_167
	jal r0, .LBB16_101
.LBB16_100:
	addi r11, r0, 0
	beq r26, r11, .LBB16_167
.LBB16_101:
	addi r10, r0, 3 | addi r12, r0, 0
	add r10, r24, r10 | lbu r11, 3(r24)
	beq r8, r12, .LBB16_105
# %bb.102:                              # %.preheader41
	addi r12, r0, 1 | addi r13, r8, 0
	add r12, r25, r12
.LBB16_103:                             # =>This Inner Loop Header: Depth=1
	addi r16, r0, 255
	and r17, r11, r16 | and r13, r13, r16
	beq r13, r17, .LBB16_107
# %bb.104:                              #   in Loop: Header=BB16_103 Depth=1
	addi r16, r0, 1 | lbu r13, 0(r12)
	add r12, r12, r16 | addi r16, r0, 0
	beq r13, r16, .LBB16_105
	jal r0, .LBB16_103
.LBB16_105:
	addi r12, r0, 0
	bne r26, r12, .LBB16_167
# %bb.106:
	addi r12, r0, 255
	and r11, r11, r12 | addi r12, r0, 0
	beq r11, r12, .LBB16_167
	jal r0, .LBB16_108
.LBB16_107:
	addi r11, r0, 0
	beq r26, r11, .LBB16_167
.LBB16_108:
	addi r10, r0, 4 | addi r12, r0, 0
	add r10, r24, r10 | lbu r11, 4(r24)
	beq r8, r12, .LBB16_112
# %bb.109:                              # %.preheader39
	addi r12, r0, 1 | addi r13, r8, 0
	add r12, r25, r12
.LBB16_110:                             # =>This Inner Loop Header: Depth=1
	addi r16, r0, 255
	and r17, r11, r16 | and r13, r13, r16
	beq r13, r17, .LBB16_114
# %bb.111:                              #   in Loop: Header=BB16_110 Depth=1
	addi r16, r0, 1 | lbu r13, 0(r12)
	add r12, r12, r16 | addi r16, r0, 0
	beq r13, r16, .LBB16_112
	jal r0, .LBB16_110
.LBB16_112:
	addi r12, r0, 0
	bne r26, r12, .LBB16_167
# %bb.113:
	addi r12, r0, 255
	and r11, r11, r12 | addi r12, r0, 0
	beq r11, r12, .LBB16_167
	jal r0, .LBB16_115
.LBB16_114:
	addi r11, r0, 0
	beq r26, r11, .LBB16_167
.LBB16_115:
	addi r10, r0, 5 | addi r12, r0, 0
	add r10, r24, r10 | lbu r11, 5(r24)
	beq r8, r12, .LBB16_119
# %bb.116:                              # %.preheader37
	addi r12, r0, 1 | addi r13, r8, 0
	add r12, r25, r12
.LBB16_117:                             # =>This Inner Loop Header: Depth=1
	addi r16, r0, 255
	and r17, r11, r16 | and r13, r13, r16
	beq r13, r17, .LBB16_121
# %bb.118:                              #   in Loop: Header=BB16_117 Depth=1
	addi r16, r0, 1 | lbu r13, 0(r12)
	add r12, r12, r16 | addi r16, r0, 0
	beq r13, r16, .LBB16_119
	jal r0, .LBB16_117
.LBB16_119:
	addi r12, r0, 0
	bne r26, r12, .LBB16_167
# %bb.120:
	addi r12, r0, 255
	and r11, r11, r12 | addi r12, r0, 0
	beq r11, r12, .LBB16_167
	jal r0, .LBB16_122
.LBB16_121:
	addi r11, r0, 0
	beq r26, r11, .LBB16_167
.LBB16_122:
	addi r10, r0, 6 | addi r12, r0, 0
	add r10, r24, r10 | lbu r11, 6(r24)
	beq r8, r12, .LBB16_126
# %bb.123:                              # %.preheader35
	addi r12, r0, 1 | addi r13, r8, 0
	add r12, r25, r12
.LBB16_124:                             # =>This Inner Loop Header: Depth=1
	addi r16, r0, 255
	and r17, r11, r16 | and r13, r13, r16
	beq r13, r17, .LBB16_128
# %bb.125:                              #   in Loop: Header=BB16_124 Depth=1
	addi r16, r0, 1 | lbu r13, 0(r12)
	add r12, r12, r16 | addi r16, r0, 0
	beq r13, r16, .LBB16_126
	jal r0, .LBB16_124
.LBB16_126:
	addi r12, r0, 0
	bne r26, r12, .LBB16_167
# %bb.127:
	addi r12, r0, 255
	and r11, r11, r12 | addi r12, r0, 0
	beq r11, r12, .LBB16_167
	jal r0, .LBB16_129
.LBB16_128:
	addi r11, r0, 0
	beq r26, r11, .LBB16_167
.LBB16_129:
	addi r10, r0, 7 | addi r12, r0, 0
	add r10, r24, r10 | lbu r11, 7(r24)
	beq r8, r12, .LBB16_133
# %bb.130:                              # %.preheader33
	addi r12, r0, 1 | addi r13, r8, 0
	add r12, r25, r12
.LBB16_131:                             # =>This Inner Loop Header: Depth=1
	addi r16, r0, 255
	and r17, r11, r16 | and r13, r13, r16
	beq r13, r17, .LBB16_166
# %bb.132:                              #   in Loop: Header=BB16_131 Depth=1
	addi r16, r0, 1 | lbu r13, 0(r12)
	add r12, r12, r16 | addi r16, r0, 0
	beq r13, r16, .LBB16_133
	jal r0, .LBB16_131
.LBB16_133:
	addi r12, r0, 0
	bne r26, r12, .LBB16_167
# %bb.134:
	addi r12, r0, 255
	and r11, r11, r12 | addi r12, r0, 0
	beq r11, r12, .LBB16_167
.LBB16_135:
	addi r10, r0, 0
	sw r10, -32(r30) | sw r10, -28(r30)
	sw r10, -24(r30) | sw r10, -20(r30)
	sw r10, -16(r30) | sw r10, -12(r30)
	sw r10, -8(r30) | sw r10, -4(r30)
	beq r8, r10, .LBB16_138
# %bb.136:                              # %.preheader31
	addi r10, r0, 1 | addi r11, r8, 0
	add r10, r25, r10
.LBB16_137:                             # =>This Inner Loop Header: Depth=1
	addi r16, r0, 248 | addi r12, r0, 7 | addi r13, r0, 1
	and r12, r11, r12 | and r11, r11, r16 | addi r16, r0, 3
	srl r11, r11, r16 | addi r16, r30, -32 | sll r12, r13, r12
	add r11, r16, r11
	lbu r16, 0(r11)
	or r12, r16, r12
	sb r12, 0(r11) | addi r12, r0, 0
	lbu r11, 0(r10) | add r10, r10, r13
	bne r11, r12, .LBB16_137
.LBB16_138:
	addi r10, r0, 3 | addi r11, r0, 0
	and r10, r9, r10
	beq r10, r11, .LBB16_147
# %bb.139:                              # %.preheader29
	addi r10, r0, 1
	add r10, r25, r10
.LBB16_140:                             # =>This Loop Header: Depth=1
                                        #     Child Loop BB16_141 Depth 2
	addi r16, r0, 0 | lbu r11, 0(r9) | addi r12, r10, 0
	addi r13, r8, 0
	beq r8, r16, .LBB16_143
.LBB16_141:                             #   Parent Loop BB16_140 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r16, r0, 255
	and r17, r11, r16 | and r13, r13, r16
	beq r13, r17, .LBB16_145
# %bb.142:                              #   in Loop: Header=BB16_141 Depth=2
	addi r16, r0, 1 | lbu r13, 0(r12)
	add r12, r12, r16 | addi r16, r0, 0
	beq r13, r16, .LBB16_143
	jal r0, .LBB16_141
.LBB16_143:                             #   in Loop: Header=BB16_140 Depth=1
	addi r12, r0, 0
	bne r26, r12, .LBB16_81
# %bb.144:                              #   in Loop: Header=BB16_140 Depth=1
	addi r12, r0, 255
	and r11, r11, r12 | addi r12, r0, 0
	bne r11, r12, .LBB16_146
	jal r0, .LBB16_81
.LBB16_145:                             #   in Loop: Header=BB16_140 Depth=1
	addi r11, r0, 0
	bne r26, r11, .LBB16_146
	jal r0, .LBB16_81
.LBB16_146:                             #   in Loop: Header=BB16_140 Depth=1
	addi r11, r0, 1 | addi r12, r0, 0
	add r9, r9, r11 | addi r11, r0, 3
	and r11, r9, r11
	bne r11, r12, .LBB16_140
.LBB16_147:
	lui r8, 526344
	addi r10, r8, 128 | sub r8, r9, r24
.LBB16_148:                             # =>This Inner Loop Header: Depth=1
	lw r11, 0(r9) | addi r12, r0, 3 | addi r13, r0, 31
	srl r12, r11, r12 | addi r16, r0, 1
	and r12, r12, r13 | addi r13, r30, -32
	add r12, r13, r12 | addi r13, r0, 7
	lbu r12, 0(r12) | and r13, r11, r13
	sll r13, r16, r13
	and r13, r13, r12 | addi r12, r0, 0
	beq r26, r12, .LBB16_150
# %bb.149:                              #   in Loop: Header=BB16_148 Depth=1
	addi r12, r0, 0
	beq r13, r12, .LBB16_165
	jal r0, .LBB16_152
.LBB16_150:                             #   in Loop: Header=BB16_148 Depth=1
	addi r12, r0, 255
	and r16, r11, r12 | addi r12, r0, 0
	beq r16, r12, .LBB16_165
# %bb.151:                              #   in Loop: Header=BB16_148 Depth=1
	addi r16, r0, 0
	bne r13, r16, .LBB16_165
.LBB16_152:                             #   in Loop: Header=BB16_148 Depth=1
	addi r16, r0, 31 | addi r12, r0, 8 | addi r13, r0, 11
	srl r12, r11, r12 | srl r13, r11, r13
	and r13, r13, r16 | addi r16, r30, -32
	add r13, r16, r13 | addi r16, r0, 7
	and r12, r12, r16 | addi r16, r0, 1
	sll r12, r16, r12 | lbu r13, 0(r13)
	and r13, r12, r13 | addi r12, r0, 0
	beq r26, r12, .LBB16_154
# %bb.153:                              #   in Loop: Header=BB16_148 Depth=1
	addi r16, r0, 0 | addi r12, r0, 1
	beq r13, r16, .LBB16_165
	jal r0, .LBB16_156
.LBB16_154:                             #   in Loop: Header=BB16_148 Depth=1
	lui r12, 16 | addi r17, r0, 0
	addi r12, r12, -256
	and r16, r11, r12 | addi r12, r0, 1
	beq r16, r17, .LBB16_165
# %bb.155:                              #   in Loop: Header=BB16_148 Depth=1
	addi r16, r0, 0
	bne r13, r16, .LBB16_165
.LBB16_156:                             #   in Loop: Header=BB16_148 Depth=1
	addi r16, r0, 31 | addi r12, r0, 16 | addi r13, r0, 19
	srl r12, r11, r12 | srl r13, r11, r13
	and r13, r13, r16 | addi r16, r30, -32
	add r13, r16, r13 | addi r16, r0, 7
	and r12, r12, r16 | addi r16, r0, 1
	sll r12, r16, r12 | lbu r13, 0(r13)
	and r13, r12, r13 | addi r12, r0, 0
	beq r26, r12, .LBB16_158
# %bb.157:                              #   in Loop: Header=BB16_148 Depth=1
	addi r16, r0, 0 | addi r12, r0, 2
	beq r13, r16, .LBB16_165
	jal r0, .LBB16_160
.LBB16_158:                             #   in Loop: Header=BB16_148 Depth=1
	lui r12, 4080 | addi r17, r0, 0
	addi r12, r12, 0
	and r16, r11, r12 | addi r12, r0, 2
	beq r16, r17, .LBB16_165
# %bb.159:                              #   in Loop: Header=BB16_148 Depth=1
	addi r16, r0, 0
	bne r13, r16, .LBB16_165
.LBB16_160:                             #   in Loop: Header=BB16_148 Depth=1
	addi r12, r0, 24 | addi r16, r30, -32 | addi r13, r0, 27
	srl r12, r11, r12 | srl r13, r11, r13
	add r13, r16, r13 | addi r16, r0, 7
	and r12, r12, r16 | addi r16, r0, 1
	sll r12, r16, r12 | lbu r13, 0(r13)
	and r13, r12, r13 | addi r12, r0, 0
	beq r26, r12, .LBB16_162
# %bb.161:                              #   in Loop: Header=BB16_148 Depth=1
	addi r11, r0, 0 | addi r12, r0, 3
	beq r13, r11, .LBB16_165
	jal r0, .LBB16_164
.LBB16_162:                             #   in Loop: Header=BB16_148 Depth=1
	lui r12, 526328
	addi r12, r12, -129
	add r16, r10, r12 | addi r12, r0, 3
	bgeu r16, r11, .LBB16_165
# %bb.163:                              #   in Loop: Header=BB16_148 Depth=1
	addi r11, r0, 0
	bne r13, r11, .LBB16_165
.LBB16_164:                             #   in Loop: Header=BB16_148 Depth=1
	addi r11, r0, 4
	add r9, r9, r11 | add r8, r8, r11
	jal r0, .LBB16_148
.LBB16_165:
	add r8, r12, r8
	jal r0, .LBB16_168
.LBB16_166:
	addi r11, r0, 0
	beq r26, r11, .LBB16_167
	jal r0, .LBB16_135
.LBB16_167:
	sub r8, r10, r24
.LBB16_168:
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end16:
	.size	vsa_scan_set, .Lfunc_end16-vsa_scan_set
                                        # -- End function
	.globl	strcspn                         # -- Begin function strcspn
	.p2align	2
	.type	strcspn,@function
strcspn:                                # @strcspn
# %bb.0:
	win 1
	.globl strcspn$win
strcspn$win:
	addi r8, r24, 0 | addi r14, r30, 0 | addi r10, r0, 0
	addi r9, r25, 0
	jal r15, vsa_scan_set | win 1
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end17:
	.size	strcspn, .Lfunc_end17-strcspn
                                        # -- End function
	.globl	strtok                          # -- Begin function strtok
	.p2align	2
	.type	strtok,@function
strtok:                                 # @strtok
# %bb.0:
	win 1
	.globl strtok$win
strtok$win:
	auipc_hi r8, strtok.save | pcmp.i p1, r24, 0, eq | addi r14, r30, 0
	addi_lo r8, r8, strtok.save
	lw r8, 0(r8)
	psel r8, r8, r24, p1 | addi r24, r0, 0
	beq r8, r24, .LBB18_17
# %bb.1:
	lbu r10, 0(r8) | addi r13, r0, 0
	addi r24, r13, 0
	beq r10, r13, .LBB18_16
# %bb.2:
	addi r11, r0, 1 | lbu r9, 0(r25)
	add r11, r25, r11
.LBB18_3:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB18_4 Depth 2
	addi r12, r0, 255 | addi r17, r0, 0 | addi r13, r9, 0
	and r16, r9, r12 | addi r12, r11, 0
	beq r16, r17, .LBB18_8
.LBB18_4:                               #   Parent Loop BB18_3 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r16, r0, 255
	and r17, r10, r16 | and r13, r13, r16
	bne r13, r17, .LBB18_5
	jal r0, .LBB18_6
.LBB18_5:                               #   in Loop: Header=BB18_4 Depth=2
	addi r16, r0, 1 | lbu r13, 0(r12)
	add r12, r12, r16 | addi r16, r0, 0
	beq r13, r16, .LBB18_7
	jal r0, .LBB18_4
.LBB18_6:                               #   in Loop: Header=BB18_3 Depth=1
	addi r13, r0, 0 | addi r10, r0, 1
	addi r24, r13, 0 | add r12, r8, r10
	lbu r10, 1(r8) | addi r8, r12, 0
	beq r10, r13, .LBB18_16
	jal r0, .LBB18_3
.LBB18_7:
	lbu r10, 0(r8) | addi r13, r0, 0
	beq r10, r13, .LBB18_14
.LBB18_8:
	addi r11, r0, 1 | addi r12, r8, 0
	add r11, r25, r11
.LBB18_9:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB18_10 Depth 2
	addi r13, r0, 255 | addi r18, r0, 0 | addi r16, r9, 0
	and r17, r9, r13 | addi r13, r11, 0
	beq r17, r18, .LBB18_12
.LBB18_10:                              #   Parent Loop BB18_9 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addi r17, r0, 255
	and r18, r10, r17 | and r16, r16, r17
	bne r16, r18, .LBB18_11
	jal r0, .LBB18_15
.LBB18_11:                              #   in Loop: Header=BB18_10 Depth=2
	addi r17, r0, 1 | lbu r16, 0(r13)
	add r13, r13, r17 | addi r17, r0, 0
	beq r16, r17, .LBB18_12
	jal r0, .LBB18_10
.LBB18_12:                              #   in Loop: Header=BB18_9 Depth=1
	addi r10, r0, 1 | addi r13, r0, 0
	add r16, r12, r10 | lbu r10, 1(r12)
	addi r12, r16, 0
	bne r10, r13, .LBB18_9
.LBB18_14:
	addi r24, r8, 0
	jal r0, .LBB18_16
.LBB18_15:
	addi r9, r0, 0 | addi r24, r8, 0
	sb r9, 0(r12) | addi r9, r0, 1
	add r13, r12, r9
.LBB18_16:
	auipc_hi r8, strtok.save
	addi_lo r8, r8, strtok.save
	sw r13, 0(r8)
.LBB18_17:
	jalr r0, r31, 0 | win -1
.Lfunc_end18:
	.size	strtok, .Lfunc_end18-strtok
                                        # -- End function
	.type	strtok.save,@object             # @strtok.save
	.section	.sbss,"aw",@nobits
	.p2align	2, 0x0
strtok.save:
	.long	0
	.size	strtok.save, 4

	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
