; decimal to hex , hex to decimal, for printing
[org 0x7C00]

functions:
	jmp begin_code ; Inmediatly jump to code. otherwise executes code below

print:
	pusha	
start:
	mov al, [bx]
	cmp al, 0
	je exit_print_loop
	
	mov ah, 0x0E
	int 0x10
	
	add bx, 1
	jmp start	
exit_print_loop:
	popa
	ret
	
	
print_nl:
	pusha
	
	mov ah, 0x0E
	mov al, 0x0A 
	int 0x10
	mov al, 0x0D
	int 0x10
	
	popa
	ret
	

print_hex:

	pusha
	mov cx, 0 ; start counter

hex_loop:
	cmp cx, 4;
	je end_hex_loop

	mov ax, dx
	and ax, 0x000F ; now it is 0x000E
	add al, 0x30 ; now it is 0x0032 which is 2 in ascii - TEST IF using AX does the same
	cmp al, 0x39
	jle hex_loop_convert ; straight if it is a number
	add al, 7 ; or we offset 7 characters as per ASCII table, 0x07 is same
	
hex_loop_convert:

	mov bx, HEX_OUT + 5; base + length
	sub bx, cx
	mov [bx], al
	ror dx, 4
	
	add cx, 1
	jmp hex_loop
	
	
end_hex_loop:

mov bx, HEX_OUT ; print looks in bx
call print
popa
ret


	
begin_code:

		mov bx, HELLO
		call print
		call print_nl
		call print
		call print_nl
		call print
		call print_nl
		call print
		call print
		call print_nl
		call print
		call print_nl
		call print
		call print_nl

		mov dx, 0x123F
		call print_hex

		mov ah, 0x0E


; that's it! we can hang now
jmp $

; DATA

HELLO:
	db 'ABCD', 0
	db 0 ; db just writes whatever it is in the final file
HEX_OUT:
	db '0x0000',0 ; memory buffer for hex

; padding and magic number
times 510-($-$$) db 0
dw 0xaa55