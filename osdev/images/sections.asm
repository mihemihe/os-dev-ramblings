[BITS 16] 
[ORG 0x7C00] 

[map all ../../../../miheOS/sections.map]
nop

mov ax, MESSAGE
mov si, MESSAGE
nop

mov si, ax

nop

call testing

nop

testing:

nop

jmp 0x1000:0x0010

nop

jmp $ ; loooooooooooooooooping

MESSAGE db 0xFF

 
[SECTION signature start=0x7DFE] 
dw 0xAA55
[SECTION stage2 vstart=0x1000] 
nop
nop

mov ax, MESSAGE
mov si, MESSAGE
mov si, ax

nop

mov ax, MESSAGE2
mov si, MESSAGE2
mov si, ax


MESSAGE2 db 0x99