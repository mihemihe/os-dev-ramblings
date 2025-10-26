[BITS 32]
SECTION .data


SECTION .text

	GLOBAL loadIDT
	GLOBAL remap_PIC

	GLOBAL irq0
	GLOBAL irq1
	GLOBAL irq12
	
	GLOBAL irq0_handler	
	EXTERN irq0_handler
	
	GLOBAL irq1_handler
	EXTERN irq1_handler
	
	GLOBAL irq12_handler
	EXTERN irq12_handler
	
irq0: 				; KEYBOARD INTERRUPT

	pusha
	call irq0_handler
	popa
	iret
 	
	
irq1:

	pusha
	call irq1_handler
	popa
	iret
	
irq12:

	pusha
	call irq12_handler
	popa
	iret

loadIDT:
;xchg bx, bx
;xchg bx, bx
;xchg bx, bx

	;push edx
	mov edx, [esp + 4] ; if using push EDX use + 8
	lidt [edx]
	sti
	;pop edx
	ret
	
	
remap_PIC:
;xchg bx, bx
mov eax, 0x11
out 0x20, al

;xchg bx, bx
mov eax, 0x11
out 0xA0, al

;xchg bx, bx
mov eax, 0x20
out 0x21, al

;xchg bx, bx
mov eax, 0x40
out 0xA1, al

;xchg bx, bx
mov eax, 0x04
out 0x21, al

;xchg bx, bx
mov eax, 0x02
out 0xA1, al

;xchg bx, bx
mov eax, 0x01
out 0x21, al

;xchg bx, bx
mov eax, 0x01
out 0xA1, al

;xchg bx, bx
mov eax, 0x00
out 0x21, al

;xchg bx, bx
mov eax, 0x00
out 0xA1, al
ret


