	.text
	.file	"assert.c"
	.globl	__assert_fail                   # -- Begin function __assert_fail
	.p2align	2
	.type	__assert_fail,@function
__assert_fail:                          # @__assert_fail
# %bb.0:
	addi r14, r14, -32 | auipc_hi r12, .L.str | pcmp.i p1, r9, 0, eq | addi r13, r0, 0
	addi_lo r12, r12, .L.str | sw r30, 8(r14) | addi r30, r14, 32 | sw r15, 12(r14)
	sw r1, -4(r30) | psel r12, r12, r9, p1 | addi r1, r8, 0
	lbu r9, 0(r12)
	beq r9, r13, .LBB0_3
# %bb.1:                                # %.preheader2
	addi r8, r0, 1
	add r8, r12, r8
.LBB0_2:                                # =>This Inner Loop Header: Depth=1
	lui r12, 65536
	addi r12, r12, 0
	sb r9, 0(r12) | addi r12, r0, 1
	lbu r9, 0(r8) | add r8, r8, r12 | addi r12, r0, 0
	bne r9, r12, .LBB0_2
.LBB0_3:
	lui r8, 65536 | addi r9, r0, 58
	addi r8, r8, 0
	sb r9, 0(r8) | addi r8, r0, 0
	beq r10, r8, .LBB0_14
	jal r0, .LBB0_4
.LBB0_14:
	addi r8, r0, 48 | addi r9, r0, 1
	sb r8, -16(r30)
	jal r0, .LBB0_6
.LBB0_4:                                # %.preheader1
	addi r8, r0, 0
.LBB0_5:                                # =>This Inner Loop Header: Depth=1
	lui r9, 838861 | addi r12, r10, 0 | addi r10, r0, 3 | addi r13, r0, 48
	addi r9, r9, -819 | addi r16, r30, -16
	mulhu r9, r12, r9
	srl r10, r9, r10 | addi r9, r0, 10
	mul r9, r10, r9
	sub r9, r12, r9
	or r13, r9, r13 | addi r9, r0, 1
	add r9, r8, r9 | add r8, r16, r8
	sb r13, 0(r8) | addi r13, r0, 9 | addi r8, r9, 0
	bltu r13, r12, .LBB0_5
.LBB0_6:
	addi r8, r0, -1
	add r8, r9, r8
.LBB0_7:                                # =>This Inner Loop Header: Depth=1
	addi r9, r30, -16 | lui r10, 65536
	add r9, r9, r8 | addi r10, r10, 0
	lbu r9, 0(r9)
	sb r9, 0(r10) | addi r9, r0, -1 | addi r10, r0, 1
	add r9, r8, r9 | add r12, r8, r10
	addi r8, r9, 0
	blt r10, r12, .LBB0_7
# %bb.8:
	lui r8, 65536 | addi r9, r0, 58
	addi r8, r8, 0
	sb r9, 0(r8) | addi r9, r0, 32
	sb r9, 0(r8) | addi r8, r0, 0
	beq r11, r8, .LBB0_13
# %bb.9:
	lbu r8, 0(r11) | addi r9, r0, 0
	beq r8, r9, .LBB0_13
# %bb.10:                               # %.preheader
	addi r9, r0, 1
	add r9, r11, r9
.LBB0_11:                               # =>This Inner Loop Header: Depth=1
	lui r10, 65536
	addi r10, r10, 0
	sb r8, 0(r10) | addi r10, r0, 1
	lbu r8, 0(r9) | add r9, r9, r10 | addi r10, r0, 0
	bne r8, r10, .LBB0_11
# %bb.12:
	lui r8, 65536 | addi r9, r0, 58
	addi r8, r8, 0
	sb r9, 0(r8) | addi r9, r0, 32
	sb r9, 0(r8)
.LBB0_13:
	auipc_hi r8, .L.str.2
	addi_lo r8, r8, .L.str.2
	jal r15, vsa_assert_puts
	auipc_hi r8, .L.str | pcmp.i p1, r1, 0, eq
	addi_lo r8, r8, .L.str
	psel r8, r8, r1, p1 | jal r15, vsa_assert_puts
	auipc_hi r8, .L.str.3
	addi_lo r8, r8, .L.str.3
	jal r15, vsa_assert_puts
	jal r15, abort
.Lfunc_end0:
	.size	__assert_fail, .Lfunc_end0-__assert_fail
                                        # -- End function
	.p2align	2                               # -- Begin function vsa_assert_puts
	.type	vsa_assert_puts,@function
vsa_assert_puts:                        # @vsa_assert_puts
# %bb.0:
	addi r14, r14, -16 | addi r10, r0, 0
	sw r30, 8(r14) | addi r30, r14, 16
	lbu r9, 0(r8)
	beq r9, r10, .LBB1_3
# %bb.1:                                # %.preheader
	addi r10, r0, 1
	add r8, r8, r10
.LBB1_2:                                # =>This Inner Loop Header: Depth=1
	lui r10, 65536
	addi r10, r10, 0
	sb r9, 0(r10) | addi r10, r0, 1
	lbu r9, 0(r8) | add r8, r8, r10 | addi r10, r0, 0
	bne r9, r10, .LBB1_2
.LBB1_3:
	lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
.Lfunc_end1:
	.size	vsa_assert_puts, .Lfunc_end1-vsa_assert_puts
                                        # -- End function
	.type	.L.str,@object                  # @.str
	.section	.rodata.str1.1,"aMS",@progbits,1
.L.str:
	.asciz	"?"
	.size	.L.str, 2

	.type	.L.str.2,@object                # @.str.2
.L.str.2:
	.asciz	"Assertion `"
	.size	.L.str.2, 12

	.type	.L.str.3,@object                # @.str.3
.L.str.3:
	.asciz	"' failed.\n"
	.size	.L.str.3, 11

	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
