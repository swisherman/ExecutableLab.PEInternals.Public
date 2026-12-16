	.text
	.def	@feat.00;
	.scl	3;
	.type	0;
	.endef
	.globl	@feat.00
.set @feat.00, 1
	.intel_syntax noprefix
	.file	"architecture.cpp"
	.def	_pointer_bytes;
	.scl	2;
	.type	32;
	.endef
	.globl	_pointer_bytes                  # -- Begin function pointer_bytes
	.p2align	4, 0x90
_pointer_bytes:                         # @pointer_bytes
# %bb.0:
	mov	eax, 4
	ret
                                        # -- End function
	.def	_add_values;
	.scl	2;
	.type	32;
	.endef
	.globl	_add_values                     # -- Begin function add_values
	.p2align	4, 0x90
_add_values:                            # @add_values
# %bb.0:
	mov	eax, dword ptr [esp + 8]
	add	eax, dword ptr [esp + 4]
	ret
                                        # -- End function
	.def	_entry;
	.scl	2;
	.type	32;
	.endef
	.globl	_entry                          # -- Begin function entry
	.p2align	4, 0x90
_entry:                                 # @entry
# %bb.0:
	push	22
	push	20
	call	_add_values
	add	esp, 8
	add	eax, 4
	ret
                                        # -- End function
	.addrsig
