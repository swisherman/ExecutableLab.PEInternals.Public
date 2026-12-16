	.text
	.def	@feat.00;
	.scl	3;
	.type	0;
	.endef
	.globl	@feat.00
.set @feat.00, 0
	.intel_syntax noprefix
	.file	"architecture.cpp"
	.def	pointer_bytes;
	.scl	2;
	.type	32;
	.endef
	.globl	pointer_bytes                   # -- Begin function pointer_bytes
	.p2align	4, 0x90
pointer_bytes:                          # @pointer_bytes
# %bb.0:
	mov	eax, 8
	ret
                                        # -- End function
	.def	add_values;
	.scl	2;
	.type	32;
	.endef
	.globl	add_values                      # -- Begin function add_values
	.p2align	4, 0x90
add_values:                             # @add_values
# %bb.0:
                                        # kill: def $edx killed $edx def $rdx
                                        # kill: def $ecx killed $ecx def $rcx
	lea	eax, [rcx + rdx]
	ret
                                        # -- End function
	.def	entry;
	.scl	2;
	.type	32;
	.endef
	.globl	entry                           # -- Begin function entry
	.p2align	4, 0x90
entry:                                  # @entry
.seh_proc entry
# %bb.0:
	sub	rsp, 40
	.seh_stackalloc 40
	.seh_endprologue
	mov	ecx, 20
	mov	edx, 22
	call	add_values
	add	eax, 8
	add	rsp, 40
	ret
	.seh_endproc
                                        # -- End function
	.addrsig
