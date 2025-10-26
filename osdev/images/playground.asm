; TODO: WRITE VGA RAM  IN REAL MODE!!!!!!!!!!! INVESTIGATE THE OFFSET OF THE MEMORY AND TRY RANDOM STUFF THERE 
[bits 16]
[org 0x7c00]
	xchg bx, bx ; magic breakpoint
    jmp 0:kernel_start

gdt_start:

gdt_null:
    dd 0x0 ; 0x00000000 double word, 32 bits, 4 bytes < GDT descriptor 2 + 4 bytes, size + offset
    dd 0x0 ; 0x00000000 double word, 32 bits, 4 bytes ; can be used for a pointer to GDT itself 

gdt_code: ;cs should point here, code segment
    dw 0xffff ; 0xFFFF	<- limit low	2 bytes word					0 - 63 (20 bits wide )
    dw 0x0 ; 0x0000		<- base low		2 bytes word
    db 0x0 ; 0x00		<- base middle	1 byte
    db 10011010b ; 0x9A <-  access 		1 byte - 1 fix - ring:0 - exec:true  -direction:down
    db 11001111b ; 0xCF <- granularity	1 byte - high = flags, low = limit high, for 4 bits for  20 bits wide limit
    db 0x0 ; 0x00 		<-  base high	1 byte							63 - 63

gdt_data: ;ds, ss, es , fs and gs should point to data descriptor. why??
    dw 0xffff ; 0xFFFF 2 bytes word
    dw 0x0 ; 0x0000 2 bytes word 
    db 0x0 ; 0x00 1 byte
    db 10010010b ; 0x92
    db 11001111b ; 0xCF
    db 0x0 ; 0x00 1 byte

gdt_end:

gdt_descriptor: ; there it goes the GDT descriptor 2 bytes size (8 null + 8 per entry = 24 = 0x18)
    dw gdt_end - gdt_start ; 0x18 (with calc, and debug) - Total GDT table size !!
    dd gdt_start ; 0x7c07

CODE_SEG equ gdt_code - gdt_start ; offste from start of the GDT to point CODE section ;0x8
DATA_SEG equ gdt_data - gdt_start ; offset from start of the GDT to point DATA section ;0x10

print:
    pusha
	xchg bx, bx ; magic breakpoint
    mov ah, 14
    mov bh, 0
.loop:
    lodsb
    cmp al, 0
    je .done
    int 0x10
    jmp .loop
.done:
    popa
    ret

uzenet16 db 'Real mode.... preparing to switch to Protected mode', 0
uzenet32 db 'Protected mode... preparing to switch to Long mode', 0
cpuid_supported db 'CPU ID is supported', 0

kernel_start:
    mov ax, 0
    mov ss, ax
    mov sp, 0xFFFC ; byte 65,532 

    mov ax, 0
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax

    mov si, uzenet16
    call print

    cli
	xchg bx, bx ; magic breakpoint
	mov edx,0 ; Bringing to edx the values of the GDT calculations for analysis
	mov edx, gdt_start ; 0x7c07
	mov edx,0
	mov edx, gdt_end ; 0x7c1f
	mov edx,0
	mov edx, CODE_SEG ;0x8
	mov edx,0
	mov edx, DATA_SEG ;0x10
	mov edx,0
	mov edx, gdt_descriptor ; 0x7c1f
	mov edx,0
	mov edx, gdt_data ; 0x7c1f
	mov edx,0
	mov edx, gdt_code ; 0x7c0f

	xchg bx, bx ; magic breakpoint
    lgdt[gdt_descriptor] ; 0x7c1f
	xchg bx, bx ; magic breakpoint
    mov eax, cr0
    or eax, 0x1
    mov cr0, eax
    jmp CODE_SEG:b32

[bits 32]

VIDEO_MEMORY equ 0xb8000
WHITE_ON_BLACK equ 0x0f

print32:
    pusha
    mov edx, VIDEO_MEMORY
.loop:
    mov al, [ebx]
    mov ah, WHITE_ON_BLACK
    cmp al, 0
    je .done
    mov [edx], ax
    add ebx, 1
    add edx, 2
    jmp .loop
.done:
    popa
    ret

b32:
	xchg bx, bx ; magic breakpoint
	;setup segments and stack
	mov ax, DATA_SEG
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov ebp, 0x2000
    mov esp, ebp

	call check_A20
	jmp A20_off
	;A20 is not ON, put it on and jump forward.
	
	;Check A20 line	
check_A20:

	xchg bx, bx ; magic breakpoint
	pushad
	mov edi, 0x112345
	mov esi, 0x012345
	mov [esi],esi     ;making sure that both addresses contain diffrent values.
	mov [edi],edi     ;(if A20 line is cleared the two pointers would point to the address 0x012345 that would contain 0x112345 (edi)) 
	cmpsd             ;compare addresses to see if the're equivalent.	
	popad
	jne A20_on
	ret
	
A20_on:	
	
	
	
	; Just print another string:


    mov ebx, uzenet32
    call print32
	

check_cpuid:	; detect CPU before switching to long mode
	xchg bx, bx ; magic breakpoint
	pushfd
	pop eax
	
	mov ecx, eax
	
	xor eax, 1 << 21
	
	push eax
	
	popfd
	
	pushfd
	pop eax
	
	push ecx
	popfd
	
	xor eax, ecx
	jz check_cpuid
	mov ebx, cpuid_supported
	call print32
	
.NoLongMode ; just loop if no Long mode	
	xchg bx, bx ; magic breakpoint
	mov eax, 0x80000000    ; Set the A-register to 0x80000000.
    cpuid                  ; CPU identification.
    cmp eax, 0x80000001    ; Compare the A-register with 0x80000001.
    jb .NoLongMode         ; It is less, there is no long mode.
	
	mov eax, 0x80000001    ; Set the A-register to 0x80000001.
    cpuid                  ; CPU identification.
    test edx, 1 << 29      ; Test if the LM-bit, which is bit 29, is set in the D-register.
    jz .NoLongMode         ; They aren't, there is no long mode.
	
	; passed all test, long mode available!!
	; TODO: continue here !!!! https://wiki.osdev.org/Setting_Up_Long_Mode
	
	
	
	
A20_off:

    jmp $

[SECTION signature start=0x7dfe]
dw 0AA55h

TIMES 9000 db 0x35
