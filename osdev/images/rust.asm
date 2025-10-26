[BITS 16]
[ORG 0x7C00] ;investigate where to put the offset. If we dont save anything in the stack, it is safe to save it there
global _start
; code 16 pending
BITS 16

section .text
	_start:

		xor ax, ax
		mov ds, ax
		mov es, ax
		mov ss, ax
		mov fs, ax
		mov gs, ax

		cld ; is this really necesary at start? ir just best practice: do not assume register/flags values
			; beginning of functions are supposed to reset this already tho
		
		mov sp, 0x200 ;0x7c00 ; this is fine, as long as there is no offset.. 200 is just a bit further

		lea si, [boot_start_str] ; why not just mov? They say lea do not change flags... but mov neither does, right?
		call println
		
	enable_a20: ; enable a20 line, but using fast A20 gate (just 3 instructions)
		in al, 0x92
		or al, 2
		out 0x92, al
		
	enter_protected_mode:
		cli
		push ds ;isn't this just 0 what we push. we initialized in _start
		push es 
		
		

	jmp exit
	
	
	
	println:
		call print 
		mov ah, 0x0e ; switch to teletype mode the int 0x10, to print in screen. it should come like this but just in case
		mov al, 0x13 ; line feed
		int 0x10
		mov al, 0x10 ; return carriage
		int 0x10
		;ret ; is this required?
	
	print:
		cld
		
	print_loop: ; more clear if we use .loop to use local labels inside the routine?
		lodsb ; grab a byte from SI and copy it to al, increments si and di. (mov or lea should have bee called before calling println)
		or al, al ; logical OR between al and itself, if it is a zero the zero flag is set, otherwise is cleared
		jz .done ; there was a zero on al, so get out. End of string (0 is not 0 in ASCII, but NUL. 30 ASCII = char '0')
		mov ah,0x0e ; INT 10 will be called to print character (stored in al) in screen in Real-mode 
		int 0x10
		jmp print_loop
	.done:
		ret ; returns to println to inject the return carriage and ret to callee
		
		
		
		
	
	exit:

	
	
boot_start_str:
	db 'ABC', 0
look:
	db 'ABCDEFGHIJK', 0
