	.text
	.file	"time.c"
	.globl	time                            # -- Begin function time
	.p2align	2
	.type	time,@function
time:                                   # @time
# %bb.0:
	win 1
	.globl time$win
time$win:
	lui r8, 8204 | lui r9, 274878 | addi r14, r30, 0
	addi r8, r8, -8 | addi r9, r9, -381
	lw r8, 0(r8)
	mulhu r8, r8, r9 | addi r9, r0, 18
	srl r8, r8, r9 | addi r9, r0, 0
	beq r24, r9, .LBB0_2
# %bb.1:
	sw r8, 0(r24)
.LBB0_2:
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end0:
	.size	time, .Lfunc_end0-time
                                        # -- End function
	.globl	clock                           # -- Begin function clock
	.p2align	2
	.type	clock,@function
clock:                                  # @clock
# %bb.0:
	win 1
	.globl clock$win
clock$win:
	lui r8, 8204 | addi r14, r30, 0
	addi r8, r8, -8
	lw r24, 0(r8)
	jalr r0, r31, 0 | win -1
.Lfunc_end1:
	.size	clock, .Lfunc_end1-clock
                                        # -- End function
	.globl	difftime                        # -- Begin function difftime
	.p2align	2
	.type	difftime,@function
difftime:                               # @difftime
# %bb.0:
	win 1
	.globl difftime$win
difftime$win:
	addi r10, r0, 4 | addi r8, r30, -8 | sub r9, r25, r26 | addi r16, r24, 0
	or r17, r8, r10 | addi r14, r30, -16
	jal r15, __floatsidf | win 1
	lw r8, 0(r17) | lw r9, -8(r30)
	sw r8, 4(r16) | sw r9, 0(r16)
	jalr r0, r31, 0 | win -1
.Lfunc_end2:
	.size	difftime, .Lfunc_end2-difftime
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
