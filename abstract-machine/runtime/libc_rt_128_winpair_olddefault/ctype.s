	.text
	.file	"ctype.c"
	.globl	isdigit                         # -- Begin function isdigit
	.p2align	2
	.type	isdigit,@function
isdigit:                                # @isdigit
# %bb.0:
	win 1
	.globl isdigit$win
isdigit$win:
	addi r8, r0, -48 | addi r9, r0, 10
	add r8, r24, r8 | addi r14, r30, 0
	sltu r24, r8, r9
	jalr r0, r31, 0 | win -1
.Lfunc_end0:
	.size	isdigit, .Lfunc_end0-isdigit
                                        # -- End function
	.globl	islower                         # -- Begin function islower
	.p2align	2
	.type	islower,@function
islower:                                # @islower
# %bb.0:
	win 1
	.globl islower$win
islower$win:
	addi r8, r0, -97 | addi r9, r0, 26
	add r8, r24, r8 | addi r14, r30, 0
	sltu r24, r8, r9
	jalr r0, r31, 0 | win -1
.Lfunc_end1:
	.size	islower, .Lfunc_end1-islower
                                        # -- End function
	.globl	isupper                         # -- Begin function isupper
	.p2align	2
	.type	isupper,@function
isupper:                                # @isupper
# %bb.0:
	win 1
	.globl isupper$win
isupper$win:
	addi r8, r0, -65 | addi r9, r0, 26
	add r8, r24, r8 | addi r14, r30, 0
	sltu r24, r8, r9
	jalr r0, r31, 0 | win -1
.Lfunc_end2:
	.size	isupper, .Lfunc_end2-isupper
                                        # -- End function
	.globl	isalpha                         # -- Begin function isalpha
	.p2align	2
	.type	isalpha,@function
isalpha:                                # @isalpha
# %bb.0:
	win 1
	.globl isalpha$win
isalpha$win:
	addi r8, r0, -33 | addi r9, r0, -65
	and r8, r24, r8 | addi r14, r30, 0
	add r8, r8, r9 | addi r9, r0, 26
	sltu r24, r8, r9
	jalr r0, r31, 0 | win -1
.Lfunc_end3:
	.size	isalpha, .Lfunc_end3-isalpha
                                        # -- End function
	.globl	isalnum                         # -- Begin function isalnum
	.p2align	2
	.type	isalnum,@function
isalnum:                                # @isalnum
# %bb.0:
	win 1
	.globl isalnum$win
isalnum$win:
	addi r8, r0, -33 | addi r9, r0, -65
	and r8, r24, r8 | addi r10, r0, -48
	add r8, r8, r9 | addi r9, r0, 26
	add r10, r24, r10 | addi r11, r0, 10 | pcmp.r p2, r8, r9, ltu
	pcmp.r p1, r10, r11, ltu | addi r8, r0, 1 | addi r14, r30, 0
	orp p3, p1, p2
	psel r24, r8, r0, p3
	jalr r0, r31, 0 | win -1
.Lfunc_end4:
	.size	isalnum, .Lfunc_end4-isalnum
                                        # -- End function
	.globl	isblank                         # -- Begin function isblank
	.p2align	2
	.type	isblank,@function
isblank:                                # @isblank
# %bb.0:
	win 1
	.globl isblank$win
isblank$win:
	addi r9, r0, 9 | addi r8, r0, 32
	pcmp.r p2, r24, r9, eq | addi r14, r30, 0
	pcmp.r p1, r24, r8, eq | addi r8, r0, 1
	orp p3, p1, p2
	psel r24, r8, r0, p3
	jalr r0, r31, 0 | win -1
.Lfunc_end5:
	.size	isblank, .Lfunc_end5-isblank
                                        # -- End function
	.globl	iscntrl                         # -- Begin function iscntrl
	.p2align	2
	.type	iscntrl,@function
iscntrl:                                # @iscntrl
# %bb.0:
	win 1
	.globl iscntrl$win
iscntrl$win:
	addi r9, r0, 127 | addi r8, r0, 32
	pcmp.r p2, r24, r9, eq | addi r14, r30, 0
	pcmp.r p1, r24, r8, ltu | addi r8, r0, 1
	orp p3, p1, p2
	psel r24, r8, r0, p3
	jalr r0, r31, 0 | win -1
.Lfunc_end6:
	.size	iscntrl, .Lfunc_end6-iscntrl
                                        # -- End function
	.globl	isgraph                         # -- Begin function isgraph
	.p2align	2
	.type	isgraph,@function
isgraph:                                # @isgraph
# %bb.0:
	win 1
	.globl isgraph$win
isgraph$win:
	addi r8, r0, -33 | addi r9, r0, 94
	add r8, r24, r8 | addi r14, r30, 0
	sltu r24, r8, r9
	jalr r0, r31, 0 | win -1
.Lfunc_end7:
	.size	isgraph, .Lfunc_end7-isgraph
                                        # -- End function
	.globl	isprint                         # -- Begin function isprint
	.p2align	2
	.type	isprint,@function
isprint:                                # @isprint
# %bb.0:
	win 1
	.globl isprint$win
isprint$win:
	addi r8, r0, -32 | addi r9, r0, 95
	add r8, r24, r8 | addi r14, r30, 0
	sltu r24, r8, r9
	jalr r0, r31, 0 | win -1
.Lfunc_end8:
	.size	isprint, .Lfunc_end8-isprint
                                        # -- End function
	.globl	ispunct                         # -- Begin function ispunct
	.p2align	2
	.type	ispunct,@function
ispunct:                                # @ispunct
# %bb.0:
	win 1
	.globl ispunct$win
ispunct$win:
	addi r8, r0, -127 | addi r10, r0, -94
	add r9, r24, r8 | addi r14, r30, 0
	addi r8, r0, 0 | bltu r9, r10, .LBB9_2
# %bb.1:
	addi r8, r0, 95 | addi r9, r0, -91
	and r8, r24, r8 | addi r10, r0, -58
	add r8, r8, r9 | addi r9, r0, -26
	add r10, r24, r10 | addi r11, r0, -10 | pcmp.r p2, r8, r9, ltu
	pcmp.r p1, r10, r11, ltu | addi r8, r0, 1
	andp p3, p1, p2
	psel r8, r8, r0, p3
.LBB9_2:
	addi r24, r8, 0
	jalr r0, r31, 0 | win -1
.Lfunc_end9:
	.size	ispunct, .Lfunc_end9-ispunct
                                        # -- End function
	.globl	isspace                         # -- Begin function isspace
	.p2align	2
	.type	isspace,@function
isspace:                                # @isspace
# %bb.0:
	win 1
	.globl isspace$win
isspace$win:
	addi r9, r0, -9 | addi r8, r0, 32
	add r9, r24, r9 | addi r10, r0, 5 | pcmp.r p1, r24, r8, eq
	pcmp.r p2, r9, r10, ltu | addi r8, r0, 1 | addi r14, r30, 0
	orp p3, p1, p2
	psel r24, r8, r0, p3
	jalr r0, r31, 0 | win -1
.Lfunc_end10:
	.size	isspace, .Lfunc_end10-isspace
                                        # -- End function
	.globl	isxdigit                        # -- Begin function isxdigit
	.p2align	2
	.type	isxdigit,@function
isxdigit:                               # @isxdigit
# %bb.0:
	win 1
	.globl isxdigit$win
isxdigit$win:
	addi r10, r0, -33 | addi r8, r0, -48
	and r10, r24, r10 | addi r11, r0, -65
	add r8, r24, r8 | addi r9, r0, 10
	add r10, r10, r11 | addi r11, r0, 6 | pcmp.r p1, r8, r9, ltu
	pcmp.r p2, r10, r11, ltu | addi r8, r0, 1 | addi r14, r30, 0
	orp p3, p1, p2
	psel r24, r8, r0, p3
	jalr r0, r31, 0 | win -1
.Lfunc_end11:
	.size	isxdigit, .Lfunc_end11-isxdigit
                                        # -- End function
	.globl	tolower                         # -- Begin function tolower
	.p2align	2
	.type	tolower,@function
tolower:                                # @tolower
# %bb.0:
	win 1
	.globl tolower$win
tolower$win:
	addi r8, r0, -91 | addi r9, r0, 32
	add r8, r24, r8 | add r9, r24, r9
	pcmp.i p1, r8, -26, ltu | addi r14, r30, 0
	psel r24, r24, r9, p1
	jalr r0, r31, 0 | win -1
.Lfunc_end12:
	.size	tolower, .Lfunc_end12-tolower
                                        # -- End function
	.globl	toupper                         # -- Begin function toupper
	.p2align	2
	.type	toupper,@function
toupper:                                # @toupper
# %bb.0:
	win 1
	.globl toupper$win
toupper$win:
	addi r8, r0, -123 | addi r9, r0, -32
	add r8, r24, r8 | add r9, r24, r9
	pcmp.i p1, r8, -26, ltu | addi r14, r30, 0
	psel r24, r24, r9, p1
	jalr r0, r31, 0 | win -1
.Lfunc_end13:
	.size	toupper, .Lfunc_end13-toupper
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
