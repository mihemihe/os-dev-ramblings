	.file	"test01.c"
	.intel_syntax noprefix
/  GNU C17 (GCC) version 8.2.0 (i686-elf)
/ 	compiled by GNU C version 8.2.0, GMP version 6.1.2, MPFR version 4.0.1, MPC version 1.1.0, isl version isl-0.18-GMP

/  GGC heuristics: --param ggc-min-expand=100 --param ggc-min-heapsize=131072
/  options passed:  -fpreprocessed test01.i -masm=intel -mtune=generic
/  -march=pentiumpro -fverbose-asm
/  options enabled:  -faggressive-loop-optimizations
/  -fasynchronous-unwind-tables -fauto-inc-dec -fchkp-check-incomplete-type
/  -fchkp-check-read -fchkp-check-write -fchkp-instrument-calls
/  -fchkp-narrow-bounds -fchkp-optimize -fchkp-store-bounds
/  -fchkp-use-static-bounds -fchkp-use-static-const-bounds
/  -fchkp-use-wrappers -fcommon -fdelete-null-pointer-checks
/  -fdwarf2-cfi-asm -fearly-inlining -feliminate-unused-debug-types
/  -ffp-int-builtin-inexact -ffunction-cse -fgcse-lm -fgnu-runtime
/  -fgnu-unique -fident -finline-atomics -fira-hoist-pressure
/  -fira-share-save-slots -fira-share-spill-slots -fivopts
/  -fkeep-static-consts -fleading-underscore -flifetime-dse
/  -flto-odr-type-merging -fmath-errno -fmerge-debug-strings
/  -fpcc-struct-return -fpeephole -fplt -fprefetch-loop-arrays
/  -fsched-critical-path-heuristic -fsched-dep-count-heuristic
/  -fsched-group-heuristic -fsched-interblock -fsched-last-insn-heuristic
/  -fsched-rank-heuristic -fsched-spec -fsched-spec-insn-heuristic
/  -fsched-stalled-insns-dep -fschedule-fusion -fsemantic-interposition
/  -fshow-column -fshrink-wrap-separate -fsigned-zeros
/  -fsplit-ivs-in-unroller -fssa-backprop -fstdarg-opt
/  -fstrict-volatile-bitfields -fsync-libcalls -ftrapping-math
/  -ftree-cselim -ftree-forwprop -ftree-loop-if-convert -ftree-loop-im
/  -ftree-loop-ivcanon -ftree-loop-optimize -ftree-parallelize-loops=
/  -ftree-phiprop -ftree-reassoc -ftree-scev-cprop -funit-at-a-time
/  -funwind-tables -fverbose-asm -fzero-initialized-in-bss -m32 -m80387
/  -m96bit-long-double -malign-stringops -mavx256-split-unaligned-load
/  -mavx256-split-unaligned-store -mfancy-math-387 -mfp-ret-in-387
/  -mieee-fp -mlong-double-80 -mno-red-zone -mno-sse4 -mpush-args -msahf
/  -mstv -mvzeroupper

	.text
	.globl	main
	.type	main, @function
main:
.LFB0:
	.cfi_startproc
	push	ebp	/ 
	.cfi_def_cfa_offset 8
	.cfi_offset 5, -8
	mov	ebp, esp	/ ,
	.cfi_def_cfa_register 5
	sub	esp, 32	/ ,
/  test01.c:5: 	bool e = true;
	mov	BYTE PTR [ebp-1], 1	/  e,
/  test01.c:6: 	int a = 56;
	mov	DWORD PTR [ebp-8], 56	/  a,
/  test01.c:7: 	int b = 4;
	mov	DWORD PTR [ebp-12], 4	/  b,
/  test01.c:10: 	c = a + b;
	mov	edx, DWORD PTR [ebp-8]	/  tmp93, a
	mov	eax, DWORD PTR [ebp-12]	/  tmp94, b
	add	eax, edx	/  tmp92, tmp93
	mov	DWORD PTR [ebp-16], eax	/  c, tmp92
/  test01.c:12: 	if (e) 
	cmp	BYTE PTR [ebp-1], 0	/  e,
	je	.L2	/ ,
/  test01.c:14: 	int tr = 76;
	mov	DWORD PTR [ebp-20], 76	/  tr,
.L2:
/  test01.c:17: 		
	mov	eax, DWORD PTR [ebp-16]	/  _6, c
/  test01.c:19: 
	leave	
	.cfi_restore 5
	.cfi_def_cfa 4, 4
	ret	
	.cfi_endproc
.LFE0:
	.size	main, .-main
	.ident	"GCC: (GNU) 8.2.0"
