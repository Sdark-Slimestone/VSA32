	.text
	.file	"errno.c"
	.type	errno,@object                   # @errno
	.section	.sbss,"aw",@nobits
	.globl	errno
	.p2align	2, 0x0
errno:
	.long	0                               # 0x0
	.size	errno, 4

	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
