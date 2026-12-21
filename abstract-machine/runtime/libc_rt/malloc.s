	.text
	.file	"malloc.c"
	.globl	malloc                          # -- Begin function malloc
	.p2align	2
	.type	malloc,@function
malloc:                                 # @malloc
# %bb.0:
	win 1
	auipc_hi r8, vsa_heap_ready | 	addi r9, r0, 0 | 	addi r14, r30, 0
	addi_lo r8, r8, vsa_heap_ready
	lbu r8, 0(r8)
	bne r8, r9, .LBB0_2
# %bb.1:
	lui r8, 528384 | 	addi r11, r0, 8 | 	lui r10, 8192
	addi r10, r10, 0 | 	addi r9, r8, 0 | 	addi r8, r8, 4
	sw r10, 0(r9) | 	addi r10, r0, 0
	sw r10, 0(r8) | 	sw r10, 4(r8) | 	or r8, r8, r11
	sw r10, 0(r8) | 	auipc_hi r8, vsa_free_list
	addi_lo r8, r8, vsa_free_list
	sw r9, 0(r8) | 	auipc_hi r8, vsa_heap_ready | 	addi r9, r0, 1
	addi_lo r8, r8, vsa_heap_ready
	sb r9, 0(r8)
.LBB0_2:
	lui r9, 8192 | 	addi r8, r0, 31
	addi r10, r9, 0 | 	addi r9, r9, -16 | 	add r8, r24, r8
	or r10, r9, r10 | 	pcmp.r p2, r9, r24, ltu
	and r8, r8, r10 | 	addi r10, r0, 32
	pcmp.i p1, r8, 33, ltu
	psel r8, r8, r10, !p1 | 	addi r10, r0, 0
	psel r8, r10, r8, p2 | 	bltu r9, r24, .LBB0_6
# %bb.3:
	auipc_hi r9, vsa_free_list | 	addi r10, r0, 0
	addi_lo r9, r9, vsa_free_list
	lw r9, 0(r9)
	beq r9, r10, .LBB0_6
.LBB0_4:                                # =>This Inner Loop Header: Depth=1
	lw r10, 0(r9) | 	addi r11, r0, -2
	and r10, r10, r11
	bgeu r10, r8, .LBB0_7
# %bb.5:                                #   in Loop: Header=BB0_4 Depth=1
	lw r9, 8(r9) | 	addi r10, r0, 0
	bne r9, r10, .LBB0_4
.LBB0_6:
	auipc_hi r8, errno | 	addi r9, r0, 12 | 	addi r24, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8)
	win -1
	jalr r0, r15, 0
.LBB0_7:
	lw r11, 12(r9) | 	addi r13, r0, 8 | 	auipc_hi r16, vsa_free_list | 	lw r12, 8(r9)
	add r13, r11, r13 | 	addi_lo r16, r16, vsa_free_list | 	pcmp.i p1, r11, 0, eq
	psel r13, r16, r13, p1
	sw r12, 0(r13) | 	addi r13, r0, 0
	beq r12, r13, .LBB0_9
# %bb.8:
	sw r11, 12(r12)
.LBB0_9:
	addi r11, r0, 0 | 	sub r12, r10, r8
	sw r11, 8(r9) | 	sw r11, 12(r9) | 	addi r11, r0, 32
	bltu r12, r11, .LBB0_16
# %bb.10:
	addi r13, r0, 0 | 	add r10, r9, r10 | 	add r11, r9, r8
	sw r13, 8(r11) | 	lui r13, 536576 | 	sw r8, 4(r11)
	addi r13, r13, -1 | 	sw r12, 0(r11)
	bltu r13, r10, .LBB0_12
# %bb.11:
	sw r12, 4(r10)
.LBB0_12:
	addi r12, r0, 0 | 	auipc_hi r10, vsa_free_list
	sw r12, 12(r11) | 	addi_lo r10, r10, vsa_free_list
	lw r10, 0(r10)
	sw r10, 8(r11) | 	beq r10, r12, .LBB0_14
# %bb.13:
	sw r11, 12(r10)
.LBB0_14:
	auipc_hi r10, vsa_free_list
	addi_lo r10, r10, vsa_free_list
	sw r11, 0(r10)
.LBB0_15:
	addi r10, r0, 1
	or r8, r8, r10
	sw r8, 0(r9) | 	addi r8, r0, 16
	add r24, r9, r8
	win -1
	jalr r0, r15, 0
.LBB0_16:
	addi r8, r10, 0 | 	jal r0, .LBB0_15
.Lfunc_end0:
	.size	malloc, .Lfunc_end0-malloc
                                        # -- End function
	.globl	free                            # -- Begin function free
	.p2align	2
	.type	free,@function
free:                                   # @free
# %bb.0:
	win 1
	addi r8, r0, 0 | 	addi r14, r30, 0
	beq r24, r8, .LBB1_18
# %bb.1:
	lw r9, -16(r24) | 	addi r10, r0, 1 | 	addi r8, r0, -16 | 	addi r11, r0, 0
	and r10, r9, r10 | 	add r8, r24, r8
	beq r10, r11, .LBB1_18
# %bb.2:
	addi r10, r0, -2 | 	lui r11, 536576
	and r9, r9, r10 | 	addi r11, r11, -1
	add r10, r8, r9 | 	sw r9, 0(r8)
	bltu r11, r10, .LBB1_8
# %bb.3:
	lw r11, 0(r10) | 	addi r12, r0, 1 | 	addi r13, r0, 0
	and r12, r11, r12
	bne r12, r13, .LBB1_8
# %bb.4:
	addi r13, r0, 8 | 	auipc_hi r16, vsa_free_list | 	lw r12, 8(r10) | 	add r9, r11, r9
	lw r11, 12(r10) | 	addi_lo r16, r16, vsa_free_list
	add r13, r11, r13 | 	pcmp.i p1, r11, 0, eq
	psel r13, r16, r13, p1
	sw r12, 0(r13) | 	addi r13, r0, 0
	beq r12, r13, .LBB1_6
# %bb.5:
	sw r11, 12(r12)
.LBB1_6:
	addi r11, r0, 0
	sw r11, 8(r10) | 	sw r11, 12(r10) | 	lui r11, 536576 | 	add r10, r8, r9
	addi r11, r11, -1 | 	sw r9, 0(r8)
	bltu r11, r10, .LBB1_8
# %bb.7:
	sw r9, 4(r10)
.LBB1_8:
	lw r11, -12(r24) | 	addi r10, r0, 0
	beq r11, r10, .LBB1_19
# %bb.9:
	lui r12, 528384 | 	sub r10, r8, r11
	addi r12, r12, 0
	bltu r10, r12, .LBB1_19
# %bb.10:
	lbu r12, 0(r10) | 	addi r13, r0, 1
	and r12, r12, r13 | 	addi r13, r0, 0
	bne r12, r13, .LBB1_19
# %bb.11:
	addi r16, r0, 8 | 	auipc_hi r17, vsa_free_list | 	addi r12, r0, -2 | 	lw r13, 8(r10)
	addi_lo r17, r17, vsa_free_list | 	and r12, r9, r12
	add r9, r12, r11 | 	lw r11, 12(r10)
	add r16, r11, r16 | 	pcmp.i p1, r11, 0, eq
	psel r16, r17, r16, p1
	sw r13, 0(r16) | 	addi r16, r0, 0
	beq r13, r16, .LBB1_13
# %bb.12:
	sw r11, 12(r13)
.LBB1_13:
	addi r11, r0, 0 | 	add r8, r8, r12 | 	sw r9, 0(r10)
	sw r11, 8(r10) | 	sw r11, 12(r10) | 	lui r11, 536576
	addi r11, r11, -1
	bltu r11, r8, .LBB1_15
# %bb.14:
	sw r9, 4(r8)
.LBB1_15:
	addi r9, r0, 0 | 	auipc_hi r8, vsa_free_list
	sw r9, 12(r10) | 	addi_lo r8, r8, vsa_free_list
	lw r8, 0(r8)
	sw r8, 8(r10) | 	beq r8, r9, .LBB1_17
# %bb.16:
	sw r10, 12(r8)
.LBB1_17:
	auipc_hi r8, vsa_free_list
	addi_lo r8, r8, vsa_free_list
	sw r10, 0(r8)
.LBB1_18:
	win -1
	jalr r0, r15, 0
.LBB1_19:
	addi r10, r8, 0 | 	jal r0, .LBB1_15
.Lfunc_end1:
	.size	free, .Lfunc_end1-free
                                        # -- End function
	.globl	realloc                         # -- Begin function realloc
	.p2align	2
	.type	realloc,@function
realloc:                                # @realloc
# %bb.0:
	win 1
	addi r8, r0, 0 | 	addi r14, r30, -16 | 	sw r1, -4(r30) | 	sw r2, -8(r30)
	sw r3, -12(r30) | 	sw r4, -16(r30) | 	bne r24, r8, .LBB2_1
	jal r0, .LBB2_4
.LBB2_1:
	addi r8, r0, 0
	bne r25, r8, .LBB2_2
	jal r0, .LBB2_5
.LBB2_2:
	lui r8, 8192
	addi r9, r8, -16 | 	addi r8, r8, -15
	bltu r25, r8, .LBB2_6
# %bb.3:
	auipc_hi r8, errno | 	addi r9, r0, 12 | 	addi r24, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	jal r0, .LBB2_18
.LBB2_4:
	addi r8, r25, 0 | 	jal r15, malloc
	addi r24, r8, 0 | 	jal r0, .LBB2_18
.LBB2_5:
	addi r8, r24, 0 | 	jal r15, free
	addi r24, r0, 0 | 	jal r0, .LBB2_18
.LBB2_6:
	addi r12, r0, -2 | 	addi r11, r0, -16 | 	lw r10, -16(r24)
	and r10, r10, r12 | 	lui r12, 8192 | 	add r8, r24, r11
	addi r12, r12, 0 | 	add r2, r10, r11 | 	addi r11, r0, 31
	add r11, r25, r11 | 	or r9, r9, r12
	and r9, r11, r9 | 	addi r11, r0, 32
	pcmp.i p1, r9, 33, ltu
	psel r9, r9, r11, !p1 | 	bltu r2, r25, .LBB2_7
	jal r0, .LBB2_19
.LBB2_7:
	lui r12, 536576 | 	add r11, r8, r10
	addi r12, r12, -1
	bltu r12, r11, .LBB2_10
# %bb.8:
	lw r12, 0(r11) | 	addi r13, r0, 1 | 	addi r16, r0, 0
	and r13, r12, r13
	bne r13, r16, .LBB2_10
# %bb.9:
	add r10, r12, r10
	bltu r10, r9, .LBB2_10
	jal r0, .LBB2_25
.LBB2_10:
	addi r8, r25, 0 | 	addi r4, r24, 0 | 	addi r3, r25, 0 | 	jal r15, malloc
	addi r24, r0, 0 | 	addi r1, r8, 0
	beq r1, r24, .LBB2_18
# %bb.11:
	addi r9, r0, 0 | 	addi r8, r4, 0
	beq r2, r9, .LBB2_17
# %bb.12:
	pcmp.r p1, r2, r3, ltu | 	addi r13, r0, 8 | 	addi r10, r8, 0 | 	addi r11, r1, 0
	psel r9, r2, r3, p1
	blt r9, r13, .LBB2_16
# %bb.13:
	srwr 8, r0
	srwr 10, r0
	addi r12, r0, 8 | 	addi r18, r10, 0 | 	addi r19, r11, 0 | 	addi r21, r9, 0
	addi r13, r0, 1 | 	srwr 9, r12
.LBB2_14:                               # =>This Inner Loop Header: Depth=1
	addi r16, r18, 1 | 	lbu r17, 0(r18) | 	addi r18, r19, 1 | 	addi r22, r21, -1
	sb r17, 0(r19) | 	addi r19, r16, 0 | 	addi r20, r18, 0 | 	rot 3 | 	bne r21, r13, .LBB2_14
# %bb.15:
	srwr 9, r0
	srwr 10, r0
	srwr 8, r0
	jal r0, .LBB2_17
.LBB2_16:                               # =>This Inner Loop Header: Depth=1
	addi r12, r0, -1 | 	addi r16, r0, 0
	add r9, r9, r12 | 	addi r12, r0, 1
	add r13, r10, r12 | 	lbu r10, 0(r10) | 	add r12, r11, r12
	sb r10, 0(r11) | 	addi r10, r13, 0 | 	addi r11, r12, 0 | 	bne r9, r16, .LBB2_16
.LBB2_17:
	jal r15, free
	addi r24, r1, 0
.LBB2_18:
	lw r4, -16(r30) | 	lw r3, -12(r30)
	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.LBB2_19:
	sub r12, r10, r9 | 	addi r11, r0, 32
	bltu r12, r11, .LBB2_18
# %bb.20:
	addi r13, r0, 0 | 	add r10, r8, r10 | 	add r11, r8, r9
	sw r13, 8(r11) | 	lui r13, 536576 | 	sw r9, 4(r11)
	addi r13, r13, -1 | 	sw r12, 0(r11)
	bltu r13, r10, .LBB2_22
# %bb.21:
	sw r12, 4(r10)
.LBB2_22:
	addi r10, r0, 1
	or r9, r9, r10
	sw r9, 0(r8) | 	addi r9, r0, 0 | 	auipc_hi r8, vsa_free_list
	sw r9, 12(r11) | 	addi_lo r8, r8, vsa_free_list
	lw r8, 0(r8)
	sw r8, 8(r11) | 	beq r8, r9, .LBB2_24
# %bb.23:
	sw r11, 12(r8)
.LBB2_24:
	auipc_hi r8, vsa_free_list
	addi_lo r8, r8, vsa_free_list
	sw r11, 0(r8) | 	jal r0, .LBB2_18
.LBB2_25:
	lw r12, 12(r11) | 	addi r16, r0, 8 | 	auipc_hi r17, vsa_free_list | 	lw r13, 8(r11)
	add r16, r12, r16 | 	addi_lo r17, r17, vsa_free_list | 	pcmp.i p1, r12, 0, eq
	psel r16, r17, r16, p1
	sw r13, 0(r16) | 	addi r16, r0, 0
	beq r13, r16, .LBB2_27
# %bb.26:
	sw r12, 12(r13)
.LBB2_27:
	addi r12, r0, 0
	sw r12, 8(r11) | 	sw r12, 12(r11) | 	sub r12, r10, r9 | 	addi r11, r0, 32
	bltu r12, r11, .LBB2_32
# %bb.28:
	addi r13, r0, 0 | 	add r10, r8, r10 | 	add r11, r8, r9
	sw r13, 8(r11) | 	lui r13, 536576 | 	sw r9, 4(r11)
	addi r13, r13, -1 | 	sw r12, 0(r11)
	bltu r13, r10, .LBB2_30
# %bb.29:
	sw r12, 4(r10)
.LBB2_30:
	addi r10, r0, 1
	or r9, r9, r10
	sw r9, 0(r8) | 	addi r9, r0, 0 | 	auipc_hi r8, vsa_free_list
	sw r9, 12(r11) | 	addi_lo r8, r8, vsa_free_list
	lw r8, 0(r8)
	sw r8, 8(r11) | 	beq r8, r9, .LBB2_24
# %bb.31:
	sw r11, 12(r8) | 	jal r0, .LBB2_24
.LBB2_32:
	addi r11, r0, 1 | 	add r9, r8, r10
	or r11, r10, r11
	sw r11, 0(r8) | 	lui r8, 536576
	addi r8, r8, -1
	bltu r8, r9, .LBB2_18
# %bb.33:
	sw r10, 4(r9) | 	jal r0, .LBB2_18
.Lfunc_end2:
	.size	realloc, .Lfunc_end2-realloc
                                        # -- End function
	.globl	calloc                          # -- Begin function calloc
	.p2align	2
	.type	calloc,@function
calloc:                                 # @calloc
# %bb.0:
	win 1
	addi r8, r0, 0 | 	addi r14, r30, -16 | 	sw r1, -4(r30)
	beq r25, r8, .LBB3_3
# %bb.1:
	mulhu r8, r25, r24 | 	addi r9, r0, 0
	sub r8, r8, r9 | 	addi r9, r0, 1
	sltu r8, r0, r8
	bne r8, r9, .LBB3_3
# %bb.2:
	auipc_hi r8, errno | 	addi r9, r0, 12 | 	addi r24, r0, 0
	addi_lo r8, r8, errno
	sw r9, 0(r8) | 	jal r0, .LBB3_11
.LBB3_3:
	mul r1, r25, r24
	addi r8, r1, 0 | 	jal r15, malloc
	addi r24, r0, 0
	beq r8, r24, .LBB3_11
# %bb.4:
	addi r9, r0, 0
	beq r1, r9, .LBB3_12
# %bb.5:                                # %.preheader
	addi r9, r0, 0 | 	addi r11, r0, 8
	sub r10, r1, r9
	blt r10, r11, .LBB3_9
# %bb.6:
	srwr 8, r0
	srwr 10, r0
	addi r16, r9, 0 | 	addi r18, r10, 0 | 	addi r10, r0, 8 | 	addi r11, r0, 1
	srwr 9, r10
.LBB3_7:                                # =>This Inner Loop Header: Depth=1
	addi r17, r16, 1 | 	add r16, r8, r16 | 	addi r19, r18, -1
	sb r0, 0(r16) | 	rot 3 | 	bne r18, r11, .LBB3_7
# %bb.8:
	srwr 9, r0
	srwr 10, r0
	srwr 8, r0
	jal r0, .LBB3_10
.LBB3_9:                                # =>This Inner Loop Header: Depth=1
	add r10, r8, r9 | 	addi r11, r0, 0
	sb r11, 0(r10) | 	addi r10, r0, 1
	add r9, r9, r10
	bne r1, r9, .LBB3_9
.LBB3_10:
	addi r24, r8, 0
.LBB3_11:
	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.LBB3_12:
	addi r24, r8, 0 | 	jal r0, .LBB3_11
.Lfunc_end3:
	.size	calloc, .Lfunc_end3-calloc
                                        # -- End function
	.globl	strdup                          # -- Begin function strdup
	.p2align	2
	.type	strdup,@function
strdup:                                 # @strdup
# %bb.0:
	win 1
	addi r14, r30, -16 | 	sw r1, -4(r30) | 	sw r2, -8(r30) | 	addi r1, r24, 0
	addi r2, r0, 0
.LBB4_1:                                # =>This Inner Loop Header: Depth=1
	add r8, r1, r2 | 	addi r9, r0, 1
	lbu r8, 0(r8) | 	add r2, r2, r9 | 	addi r9, r0, 0
	bne r8, r9, .LBB4_1
# %bb.2:
	addi r8, r2, 0 | 	jal r15, malloc
	addi r9, r0, 0
	beq r8, r9, .LBB4_8
# %bb.3:
	addi r9, r0, 1 | 	pcmp.i p1, r2, 2, ltu | 	addi r12, r0, 6 | 	addi r10, r8, 0
	psel r9, r2, r9, !p1
	blt r9, r12, .LBB4_7
# %bb.4:
	srwr 8, r0
	srwr 10, r0
	addi r11, r0, 8 | 	addi r18, r1, 0 | 	addi r17, r10, 0 | 	addi r20, r9, 0
	addi r12, r0, 1 | 	srwr 9, r11
.LBB4_5:                                # =>This Inner Loop Header: Depth=1
	lbu r16, 0(r18) | 	addi r19, r18, 1 | 	addi r18, r17, 1 | 	addi r21, r20, -1
	sb r16, 0(r17) | 	rot 3 | 	bne r20, r12, .LBB4_5
# %bb.6:
	srwr 9, r0
	srwr 10, r0
	srwr 8, r0
	jal r0, .LBB4_8
.LBB4_7:                                # =>This Inner Loop Header: Depth=1
	lbu r11, 0(r1)
	sb r11, 0(r10) | 	addi r11, r0, -1
	add r9, r9, r11 | 	addi r11, r0, 1
	add r10, r10, r11 | 	add r1, r1, r11 | 	addi r11, r0, 0
	bne r9, r11, .LBB4_7
.LBB4_8:
	addi r24, r8, 0 | 	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end4:
	.size	strdup, .Lfunc_end4-strdup
                                        # -- End function
	.globl	strndup                         # -- Begin function strndup
	.p2align	2
	.type	strndup,@function
strndup:                                # @strndup
# %bb.0:
	win 1
	addi r14, r30, -16 | 	sw r1, -4(r30) | 	sw r2, -8(r30) | 	addi r2, r0, 0
	addi r1, r24, 0 | 	beq r25, r2, .LBB5_5
# %bb.1:                                # %.preheader1
	addi r2, r0, 0
.LBB5_2:                                # =>This Inner Loop Header: Depth=1
	add r8, r1, r2 | 	addi r9, r0, 0
	lbu r8, 0(r8)
	beq r8, r9, .LBB5_5
# %bb.3:                                #   in Loop: Header=BB5_2 Depth=1
	addi r8, r0, 1
	add r2, r2, r8
	bne r25, r2, .LBB5_2
# %bb.4:
	addi r2, r25, 0
.LBB5_5:
	addi r8, r0, 1
	add r8, r2, r8 | 	jal r15, malloc
	addi r9, r0, 0
	beq r8, r9, .LBB5_13
# %bb.6:
	addi r9, r0, 0
	beq r2, r9, .LBB5_12
# %bb.7:                                # %.preheader
	addi r10, r2, 0 | 	addi r12, r0, 6 | 	addi r9, r8, 0
	blt r10, r12, .LBB5_11
# %bb.8:
	srwr 8, r0
	srwr 10, r0
	addi r11, r0, 8 | 	addi r18, r1, 0 | 	addi r17, r9, 0 | 	addi r20, r10, 0
	addi r12, r0, 1 | 	srwr 9, r11
.LBB5_9:                                # =>This Inner Loop Header: Depth=1
	lbu r16, 0(r18) | 	addi r19, r18, 1 | 	addi r18, r17, 1 | 	addi r21, r20, -1
	sb r16, 0(r17) | 	rot 3 | 	bne r20, r12, .LBB5_9
# %bb.10:
	srwr 9, r0
	srwr 10, r0
	srwr 8, r0
	jal r0, .LBB5_12
.LBB5_11:                               # =>This Inner Loop Header: Depth=1
	lbu r11, 0(r1)
	sb r11, 0(r9) | 	addi r11, r0, -1
	add r10, r10, r11 | 	addi r11, r0, 1
	add r9, r9, r11 | 	add r1, r1, r11 | 	addi r11, r0, 0
	bne r10, r11, .LBB5_11
.LBB5_12:
	add r9, r8, r2 | 	addi r10, r0, 0
	sb r10, 0(r9)
.LBB5_13:
	addi r24, r8, 0 | 	lw r2, -8(r30) | 	lw r1, -4(r30)
	win -1
	jalr r0, r15, 0
.Lfunc_end5:
	.size	strndup, .Lfunc_end5-strndup
                                        # -- End function
	.type	vsa_heap_ready,@object          # @vsa_heap_ready
	.section	.sbss,"aw",@nobits
	.p2align	2, 0x0
vsa_heap_ready:
	.byte	0                               # 0x0
	.size	vsa_heap_ready, 1

	.type	vsa_free_list,@object           # @vsa_free_list
	.p2align	2, 0x0
vsa_free_list:
	.long	0
	.size	vsa_free_list, 4

	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
