	.text
	.file	"time.c"
	.globl	time                            # -- Begin function time
	.p2align	2
	.type	time,@function
time:                                   # @time
# %bb.0:
	addi r14, r14, -16 | lui r9, 8204 | lui r10, 274878
	sw r30, 8(r14) | addi r9, r9, -8 | addi r10, r10, -381 | addi r30, r14, 16
	lw r9, 0(r9)
	mulhu r9, r9, r10 | addi r10, r0, 18
	srl r9, r9, r10 | addi r10, r0, 0
	beq r8, r10, .LBB0_2
# %bb.1:
	sw r9, 0(r8)
.LBB0_2:
	addi r8, r9, 0 | lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
.Lfunc_end0:
	.size	time, .Lfunc_end0-time
                                        # -- End function
	.globl	clock                           # -- Begin function clock
	.p2align	2
	.type	clock,@function
clock:                                  # @clock
# %bb.0:
	addi r14, r14, -16 | lui r8, 8204
	sw r30, 8(r14) | addi r8, r8, -8 | addi r30, r14, 16
	lw r8, 0(r8) | lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
.Lfunc_end1:
	.size	clock, .Lfunc_end1-clock
                                        # -- End function
	.globl	difftime                        # -- Begin function difftime
	.p2align	2
	.type	difftime,@function
difftime:                               # @difftime
# %bb.0:
	addi r14, r14, -32 | sub r9, r9, r10 | addi r10, r0, 4
	sw r30, 8(r14) | addi r30, r14, 32 | sw r15, 12(r14)
	sw r1, -4(r30) | sw r2, -8(r30) | addi r1, r8, 0 | addi r8, r30, -16
	or r2, r8, r10
	jal r15, __floatsidf
	lw r8, 0(r2) | lw r9, -16(r30)
	sw r8, 4(r1) | sw r9, 0(r1)
	lw r15, 12(r14) | lw r2, -8(r30)
	lw r1, -4(r30) | lw r30, 8(r14) | addi r14, r14, 32
	jalr r0, r15, 0
.Lfunc_end2:
	.size	difftime, .Lfunc_end2-difftime
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
