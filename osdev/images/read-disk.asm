; READ and Write, floppy disk !
[ORG 0x7c00] ; [SECTION signature start=0x7dfe] will calculate 0x7dfe - 0x7c00, and jumps too
[BITS 16]


xchg bx, bx ; magic breakpoint

cli ; disable interrupts during this process ###### ENABLE LATER ######

; move to 0 again
xor ax, ax
mov ds, ax
mov ss, ax


mov sp, 0x2000 ; setting the Stack Pointer around 8 KB mark

sti
; 512 bytes per sector, 1,440 sectors, 2 heads =  2,880 sectors = 1,474,560
mov dx, 0x0000
mov dl, 0x00 ; Floppy drive A:

mov ah, 0x02 ; read froppy and copy to memory
mov al, 0x05 ; 5 sectors to read 2,560 bytes , 0x0A00 bytes from 0x4000 to 0x4A00
mov ch, 0x00 ; Cylinder number, 10 bits, upper 2 bits in CL
mov cl, 0x02 ; Starting sector (starts count on 1 not 0.. really?)
mov dh, 0x00 ; Head number
mov es, dx
mov bx, 0x4000 ; destination 0x0000:0x4000 - around 16kb mark

int 0x13

xchg bx, bx ; magic breakpoint

mov ah, 0x01 ; get disk status
mov dl, 0x00 ; Floppy drive A:
int 0x13

; opposite operation

xchg bx, bx ; magic breakpoint
mov ah, 0x03 ; copy memory to floppy
mov al, 0x05 ; 5 sectors to read 2,560 bytes , 
mov ch, 0x00 ; Cylinder number, 10 bits, upper 2 bits in CL
mov cl, 0x03 ; Starting sector (starts count on 1 not 0.. really?).
mov dh, 0x00 ; Head number
push dx
mov dx, 0x0000
mov es, dx
pop dx
mov bx, 0x4000 ; destination 0x0000:0x4000 - around 16kb mark
int 0x13


xchg bx, bx ; magic breakpoint
int 0x10



jmp $


[SECTION signature start=0x7dfe] ; byte 510, 2 bytes to finish 1st sector
dw 0AA55h
[SECTION kernel start=0x7e00] ; byte 512, beginning next sector
db 'This data has been written in the floppy disk, starting in the second sector, after'
db ' the first sector (boot sector), and then copied, in Real Mode, through INT 0x13 to memory'
db ' starting on 0x0000:0x4000, yay!!!!!!!!!'
TIMES 512-($-$$) db 0x01
TIMES 512 db 0x02
TIMES 512 db 0x03
TIMES 512 db 0x04
TIMES 512 db 0x05
TIMES 512 db 0x06
TIMES 512 db 0x07
TIMES 512 db 0x08
TIMES 512 db 0x09
TIMES 512 db 0x10
TIMES 512 db 0x11
TIMES 512 db 0x12
TIMES 512 db 0x13
TIMES 512 db 0x14
TIMES 512 * 2865 db 0x15
