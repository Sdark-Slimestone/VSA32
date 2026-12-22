	.text
	.file	"stdio_float_stub.c"
	.globl	vsa_emit_float                  # -- Begin function vsa_emit_float
	.p2align	2
	.type	vsa_emit_float,@function
vsa_emit_float:                         # @vsa_emit_float
# %bb.0:
	addi r14, r14, -16
	sw r30, 8(r14) | addi r30, r14, 16
	lw r30, 8(r14) | addi r14, r14, 16
	jalr r0, r15, 0
.Lfunc_end0:
	.size	vsa_emit_float, .Lfunc_end0-vsa_emit_float
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
