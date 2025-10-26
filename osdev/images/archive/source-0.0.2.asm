;mov ah, 0x0A ; Set video mode
;mov al, 0x10
;int 0x10

mov ah, 0x02 ; Change cursor position
mov dh, 0x00
mov dl, 0x00
int 0x10

mov ah, 0x06 ; scroll down (but at 0 clear the screen)
mov al, 0x00
int 0x10

mov ah, 0x02 ; Change cursor position
mov dh, 0x00
mov dl, 0x00
int 0x10




mov ah, 0x0E ; write character in tty (teletype) mode
mov al, 'u'
int 0x10
mov al, 'e'
int 0x10
mov al, 'u'
int 0x10
int 0x10 ; 'l' is still on al, remember?
mov al, 'o'
int 0x10
mov ah, 0x0C ; write pixel
mov al, 0x04
mov cx, 0x80
mov dx, 0x80
int 0x10
mov al, 0x05
mov cx, 0x83
mov dx, 0x83
int 0x10
mov al, 0x04
mov cx, 0x85
mov dx, 0x85
int 0x10
mov al, 0x02
mov cx, 0x60
mov dx, 0x50
int 0x10
mov al, 0x01
mov cx, 0x73
mov dx, 0x33
int 0x10
mov al, 0x00
mov cx, 0x25
mov dx, 0x25
int 0x10

mov ah, 0x06 ; scroll down (but at 0 clear the screen)
mov al, 0x00
int 0x10

mov ah, 0x01 ; Change cursor size. Works!
mov ch, 0x03
mov cl, 0x07
int 0x10

mov ah, 0x02 ; Change cursor position
mov dh, 0x12
mov dl, 0x12
int 0x10

mov ah, 0x0A ; Write character at cursor
mov al, 0x26
mov cx, 0x10
int 0x10

mov ah, 0x09 ; Write character and attribute (color?) at cursor
mov al, 0x27
mov bl, 0x4
int 0x10

mov ah, 0x02 ; Change cursor position
mov dh, 0x00
mov dl, 0x00
int 0x10

mov ah, 0x06 ; scroll down (but at 0 clear the screen)
mov al, 0x00
int 0x10

mov ah, 0x02 ; Change cursor position
mov dh, 0x00
mov dl, 0x00
int 0x10


mov ah, 0x0A ; Write character at cursor
mov al, 0x22
mov cx, 0x10
int 0x10

mov ah, 0x0E ; write character in tty (teletype) mode
mov al, 'i'
int 0x10
mov al, 'g'
int 0x10
mov al, 't'
int 0x10
int 0x10 ; 'l' is still on al, remember?
mov al, 'o'
int 0x10






jmp $ ; jump to current address = infinite loop

; padding and magic number
times 510 - ($-$$) db 0
dw 0xaa55 