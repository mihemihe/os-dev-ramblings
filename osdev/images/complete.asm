[BITS 16] ; we are writing 16-bits code because Real mode (although bigger registers can be used). Q: Does affect align somehow?
; we can use 32 bits registers because "Operand Size Override Prefix" (0x66). This is provided by the assembler
[ORG 0x7C00] ; offset for operations that calculate locations, because first 512 bytes of this code will be written starting there
;;xchg bx, bx ; magic breakpoint, so no need to LB 0x7C00 command in BOCHS. Must be enabled in .bxrc file
[map all ../../../../miheOS/complete.map]
; TODO: Add global _start for linker, and section .text and stuff
; TODO: Implement CLI and STI when required. Q: When are they required, and why?
; TODO: CHANGE ALL PUSHA AND POPA FOR PUSHAD !!!!!!!
; TODO: Use loop in ax_to_TTY rather than 5 decimal positions unrolled... DONE
; TODO: properly find available memory using  E820 Memory Map
;			 /------------------------┐
;			/	TEST BOX     		 /
;           └-----------------------/

; #################### PLAYGROUND CODE HERE  ############################
playground:
jmp bypass_playground


; XXXXXXXXXXXXXXXXXXX   END OF PLAYGROUND XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
bypass_playground:

; Clear carry flag. It is used later by INTs like read from disk to control errors.
cli ; interrupts off to play with the segments, stack and stuff safely
clc ; carry flag cleared

; Reset registers
; set stack under the bootloader code
; read sectors 2,3,4,5 and load them in memory location: 0x0000:0x7E00, just right after the loader
; jump to 0x0000:0x7E00

; Reset registers, althouhg some are reset : Intel: 9-2 Vol. 3A . 

mov eax, 0x00000000 ; 32 its register operation can be done, even in Real Mode ! Alternatively xor eax, eax
mov ds, ax ; data segment reset to 0. Segment registers explained: Intel: Vol. 1 3-13
;mov cs, ax ; code segment reset to 0. Q: Why I cant reset it ? A: Operation not valid anymore, maybe old CPUs supported it. NASM didnt complain
mov ss, ax ; stack segment reset to 0. DS, ES, FS, and GS are for DATA SEGMENTS
mov es, ax ; exra segment reset to 0 (mainly for strings)
mov fs, ax ; another extra segment reset to 0
mov gs, ax ; another extra segment reset to 0


	
; set stack just below of bootsector copy position (growing downwards)
 
mov sp, 0x7c00 ; right before the copy of bootloader code in RAM (growing downwards). ss = 0x000 at this moment because earlier reset

; int activated... we are going to use floppy, print tty, etc...
sti ; interrupts on


mov si,INT_ENABLED
call print_real
call print_real_newLine

; Print the Welcome message
mov si, BOOT_FOUND
call print_real
call print_real_newLine
mov si, WELCOME_MSG ; copy the real location (0x7C00 + offset of position in machine code layout) to Source Index (si, used for memory blocks or string  operations)
call print_real
call print_real_newLine


mov si,RESET_REGISTERS
call print_real
call print_real_newLine
mov si,STACK_SET 
call print_real
call print_real_newLine
mov si,COPY_FLOPPY
call print_real
call print_real_newLine


; Read some sectors and copy them  to memory, after the bootloader
; 512 bytes per sector, 1,440 sectors, 2 heads =  2,880 sectors = 1,474,560
mov dx, 0x0000
mov dl, 0x00 ; Floppy drive A:

mov ah, 0x02 ; read froppy and copy to memory
mov al, 0x04 ; 4 sectors to read 2,048 bytes , 0x0800 bytes
mov ch, 0x00 ; Cylinder number, 10 bits, upper 2 bits in CL
mov cl, 0x02 ; Starting sector (starts count on 1 not 0.. really?)
mov dh, 0x00 ; Head number
mov es, dx
mov bx, 0x7E00 ; destination 0x0000:0x7E00 - After the bootloader, 32KB mark aprox.

int 0x13
clc

;xchg bx, bx ; magic breakpoint
; Query free memory amount to BIOS

int 0x12 ; saves in AX the amount of KB available in memory. AX is a 16 bits register
		;xchg bx, bx ; magic breakpoint
; Q: How can I print the value in AX in the TTY????????????????? 30-nov-2018

; Print memory query result
mov si,QUERY_RAM
call print_real
call print_real_newLine

call ax_to_TTY

mov si, MEMORY_FREE
call print_real
call print_real_newLine

mov si,JUMPING
call print_real
call print_real_newLine

jmp 0x7E00 ; We short jump immediatly after the magic number, where the loader stage 2 is copied





; XXXXXXXXXXXXXXXXXXXX ROUTINES INDEX  XXXXXXXXXXXXXXXXXXXXXX
; check_a20enabled:			Validate if the A20 gate is enabled or not.
; print_real:				Print string in TTY based on SI index and \0 termination
; print_real_newLine:		Print new line in TTY
; ax_to_TTY:				Print AX content in TTY in decimal format

; ######## Checking for A20 enabled status #########



; ######## Print function in Real Mode #########

print_real:	
	; si must contain the address pointing to beginning of the string
	;;xchg bx, bx ; magic breakpoint
	pushad ; push all registers 32 bits to the stack
	cld ; Clear direction flag, so lodsb operation will increase the index location
	mov ah, 0x0e;
	print_real_loop:
		call wait_1_second
		lodsb ; Load from string (byte) and copy to AL. String is where Source Index points. Increments index si
		cmp al, 0x00 ; is end of string?? "\0" cmp substracts immediate from al and sets Zero Flag (ZF)
		jz print_real_finish; is ZF set, then exit the routine
		int 0x10 ; otherwise print the character in ah		
		jmp print_real_loop ; and return to load the next character
	print_real_finish:
	popad ; pop all registers back again
	ret ; return to caller
; ######## END - Print function in Real Mode - END #########

; ######## Print new line function in Real Mode #########
print_real_newLine:
	pushad ; push all registers 32 bits to the stack
	mov ah, 0x0E; INT 0x10 input operation. 0x0e = Write character in teletype mode
	mov al, 0x0A ; Return carriage
	int 0x10 ; write character stored in ah
	mov al, 0x0D ; Next line
	int 0x10 ; write character stored in ah
	popad ; pop all registers back again
	ret ; return to caller
	
wait_1_second:
	pushad
;	mov cx, 0x000F ; 0x000F:0x4240 = 1 million microseconds, aka 1 second
;	mov dx, 0x4240
 	mov cx, 0x0000 ; 0x000F:0x4240 = 1 million microseconds, aka 1 second
 	mov dx, 0x2000 ; just 30,000 microseconds, 0,03 seconds
	mov ah, 0x86
	int 0x15
	popad
	ret
	
	
wait_3_second:
	pushad
;	mov cx, 0x000F ; 0x000F:0x4240 = 1 million microseconds, aka 1 second
;	mov dx, 0x4240
 	mov cx, 0x002D ; 0x000F:0x4240 = 1 million microseconds, aka 1 second
 	mov dx, 0xC6C0 ; just 30,000 microseconds, 0,03 seconds
	mov ah, 0x86
	int 0x15
	popad
	ret
	




;Boot sector Data
; thing on this as declaration variables (and initialization in some cases). Alternative to use stack in some cases
; example strings, or "intCounter   db 0" We can write later one byte on that memory position reserved already as part of our data segment

BOOT_FOUND db 'Boot sector found!', 0
WELCOME_MSG db 'Bootloader starting...', 0 ; new line + string + end of string char (waste of space the newline in every string?)
QUERY_RAM db 'Checking RAM available', 0
MEMORY_FREE db ' KB of memory available. (Real Mode)', 0 
INT_ENABLED db 'Interrupt flag ON', 0 
RESET_REGISTERS db 'Registers and segments reset. Carry flag cleared', 0 
STACK_SET db 'Stack set at 0x7C00 (before boot loader and growing downwards).', 0 
COPY_FLOPPY db 'Loading 4 sectors floppy->memory at: 0x7E00', 0 
JUMPING db 'Jumping to 0x7E00', 0 



;TIMES 510-($-$$) db 0 ; redundant if using SECTION directive, but kept for learning purposes
[SECTION signature start=0x7dfe] ; byte 510, 2 bytes to finish 1st sector
dw 0xAA55


; ###### SECTOR 2 #######
; ###### SECTOR 2 #######
; ###### SECTOR 2 #######
; ###### SECTOR 2 #######
; ###### SECTOR 2 #######
; ###### SECTOR 2 #######
; ###### SECTOR 2 #######
[SECTION kernel start=0x7e00] ; byte 512, beginning next sector

;xchg bx, bx ; magic breakpoint


mov si,JUMPING_SUCCEED
call print_real
call print_real_newLine
;xchg bx, bx ; magic breakpoint
mov si,STRING_KERNEL
call print_real
call print_real_newLine
;xchg bx, bx ; magic breakpoint




; Check if Gate A20 is enabled 

call check_a20enabled ; BOCHS comes with A20 enabled by default, so this is low priority at this moment
; #TODO: if CF=1. a20 is disabled and we must call a routine to enable it. 

; Flush the content of the screen in Real mode before switching to Protected Mode
call wait_3_second
call wait_3_second

call flush_screen_real

; Switching to 32 bits Protected Mode !!!!
cli ; please no interruptons, sir
;xchg bx, bx ; magic breakpoint
mov edx,0 ; Bringing to edx the values of the GDT calculations for analysis during debugging, remove later
mov edx, gdt_start ; 0x7ee4 . This is what appears in bochs aftear lgdt, basically location minus (-) size
mov edx,0
mov edx, gdt_end ; 0x7efc
mov edx,0
mov edx, CODE_SEG ;0x8
mov edx,0
mov edx, DATA_SEG ;0x10
mov edx,0
mov edx, gdt_descriptor ; 0x7efc
mov edx,0
mov edx, gdt_data ; 0x7ef4
mov edx,0
mov edx, gdt_code ; 0x7eec

; CR0 control register: System control flags, Operating mode, and states of the processor. Intel manual: 2-14 Vol. 3A
; SIZE:			32 bits (bits 6-15 and 19-28 are reserved)
; PG(bit31):	Paging
; CD(bit30):	Cache Disabled
; NW(bit29):	Not Write-through
; AM(bit18):	Alignment mask
; WP(bit16):	Write protect
; NE(bit05):	Numeric Error
; ET(bit04):	Extension type
; TS(bit03):	Task switched
; EM(bit02):	Emulation
; MP(bit01):	Monitor coprocessor
; PE(bit00):	Protection Enable

;CR0 when BOCHS boots: 0x60000010 - Binary representation: 1(31) 1(30) 0 0000 0000 0000 0000 0000 0001(4) 0000
; SIZE:			32 bits (bits 6-15 and 19-28 are reserved)
; PG(bit31):	Paging
; CD(bit30):	Cache Disabled
; NW(bit29):	Not Write-through
; AM(bit18):	Alignment mask
; WP(bit16):	Write protect
; NE(bit05):	Numeric Error
; ET(bit04):	Extension type
; TS(bit03):	Task switched
; EM(bit02):	Emulation
; MP(bit01):	Monitor coprocessor
; PE(bit00):	Protection Enable


; switching CR0 bit 0 (PE) from 0 to 1 . Protected mode!! We enable segment-level protection, not paging...
; ... for paging both, PE and PG flags must be set.  
;xchg bx, bx ; magic breakpoint
lgdt[gdt_descriptor] ; 0x7c1f
;xchg bx, bx ; magic breakpoint
mov eax, cr0
or eax, 0x1
mov cr0, eax
jmp CODE_SEG:b32





; Function to write info from a register to TTY


; WARNING: These comments might be outdated, review. We want decimal representation not HEX
; We have 2 options here, either we reserve some space using EQU in the boot sector DATA section with a 0 appended, and then normal print until 0
; or we actually write a routine to print a register or even the content of memory directly. First is easier, second is more useful. Going for second
; alternativelly, we can write somewhere in memory the string, append a 0, and call normal string. Anyway, using just registers will be lighting
; fast, no memory operations.
; IDEA: save every nimble from AX to CX, and then print character using sub-routine. AX is just 16 bits, so.... THIS WORKS ONLY FOR HEX
; EXAMPLE: 0x027F = 639 in decimal. = 36 33 39(HEX) and 54 51 57 (ASCII) | USing INT 0x10 , AL (8bits) contains the byte in ASCII to print
; TODO: For fucks sake !! Roll this in two loops.
ax_to_TTY:
;xchg bx, bx ; magic breakpoint
	pusha				; all registers to stack to avoid overwriting
	; xor and mov here are deprecated. Preserved to remember the thought process before refactoring
	;xor ecx, ecx		; clear ECX. Not really needed but for learning purposes. XOR zeroes all bits. (clear representation while debugging)
	;mov cx, ax			; we save AX to CX to preserve the original value. AX will be changed and used by INT 0x10

	; 5 divisions start here, rolled in a loop
	
	mov	cl, 0x5			; loop counter = 5 for .loop	. loop will be fine with cl not cx or ecx because the dec uses c
	.loop:	; Dividing by 10 and saving the remainder in the stack
		xor edx, edx ; we completely clear the 32 bits to store the division remainder (modulo) result
		mov bx, 0x0A ; 10 in decimal to divide
		div bx ; AX divided by BX, AX result - DX remainder (modulo)
		add dx, 0x30 ; we add 0x30 to get the ASCII representation of the number 
		push dx ; we save it for later printing in order. whole 16 bits, but we need only the first 8 (actually 5 because max 10)
		dec cl	; loop conunter -1 | Zero flag will be set to 0 if the decrease result is 0
		jnz .loop

	mov	cl, 5			; loop counter = 5 for .loop2 

	.loop_print:	; print modulo poping the values from the stack
		pop ax
		mov ah, 0x0e; INT 0x10 input operation. 0x0e = Write character in teletype mode	
		int 0x10 ; write character stored in ah
		;xchg bx, bx ; magic breakpoint
		dec cl	; loop conunter -1 | Zero flag will be set to 0 if the decrease result is 0
		jnz .loop_print
		
	popa
	ret
; ######## END - Print AX value to TTY in Decimal format - END #########
	
; DEV NOTES FUNCTION ABOVE
; right now I am priting the entire bye, 256 is extended ascii
; we have to go for the divide and modulo, but how to do it in asm .. .. . 
; We need 40 bits to represent in ASCII 8bits or  35 bits to represent in ASCII 7 bits (5 decimal characters max of a 16ibts register)
; Flow:
; value is in AX, we move it to BX to save it and operate with it
; Take the number and divide by 10, tkae the reminder as last character, save it somewhere in ASCII format (8 bits better)
; make the step above 5 times
; print the number 
; draw the fucking owl
;
;
;
;





check_a20enabled: ; returns CF=0 if enabled and CF=1 if disabled
	;xchg bx, bx ; magic breakpoint
	push ds
    push es
    mov ax,0x0000
    mov bx,0xFFFF
    mov ds,ax
    mov es,bx
    mov ax,[ds:0x0000]           ;ax = word at 0x0000:0x0000 (or 0x00000000)
    cmp [es:0x0010],ax           ;Is it the same as the word at 0xFFFF:0x0010 (or 0x00100000)? a - b = 0 , ZF=1
    jne .enabled                ; no same value so jump to enabled: A20 must be enabled
    inc word [es:0x0010]         ;Change the word at 0xFFFF:0x0010 (or 0x00100000)
    wbinvd                       ;Flush caches (normally not necessary, but done just in case)
    cmp [ds:0x0000],ax           ;Did the word at 0x0000:0x0000 (or 0x00000000) change?
    je .disabled                 ; yes, A20 must be disabled. !!!!!! should be JNE right? !!!!! TODO
	;xchg bx, bx ; magic breakpoint
	;xchg bx, bx ; magic breakpoint
	
    dec word [es:0x0010]         ;Restores the word at 0xFFFF:0x0010. We dont want to break the first byte of the IVT
.enabled:
	xor bx,bx
    pop es
    pop ds
    clc                          ;carry = return status
    ret

.disabled:
	xor cx,cx
    dec word [es:0x0010]         ;Restore the word at 0xFFFF:0x0010 and 0x0000:0x0000 (it's the same word)
    pop es
    pop ds
    stc                          ;carry = return status
	; DO WE NEED A RET HERE????? I guess so. I put it premptively
	ret
	
	
flush_screen_real:
    pusha    
	mov al, 0x00	; Lines to scroll, 0 if it is the whole window
	mov ah, 0x07	; Scroll Window Down for INT 0x10
    mov bh, 0x07    ; character attribute = white on black
    mov cx, 0x0000  ; row = 0, col = 0
	mov cl, 0x00	; column number of upper left corner
	mov ch, 0x00	; Row number of upper left corner    
	mov dl, 0x4F	; Column number of lower right corner 	- Column 79	= 0x4F
	mov dh, 0x18	; Row number of lower right corner		- Row 24 	= 0x18
    int 0x10        ; call BIOS video interrupt
    popa
    ret



	
; referer to Intel manual 3-10 Vol 3A, Segment descriptors and 3.4.5.1 Code- and Data-Segment Descriptor Types
gdt_start:

gdt_null: ; Selector 0x0
    dd 0x0 ; 0x00000000 double word, 32 bits, 4 bytes < GDT descriptor 2 + 4 bytes, size + offset
    dd 0x0 ; 0x00000000 double word, 32 bits, 4 bytes ; can be used for a pointer to GDT itself 

; DESCRIPTOR BELOW:
;	USAGE:			Code
;	SIZE(LIMIT):			0x00000 to 0xFFFFF (4kb scaling) - 4 GB , 20 bits (Depends on granularity for 1b or 4KB increases)
;	FIRST BYTE:		0x00000000 (Base low + Base middle + base high). Should be aligned to 16byte for performance
;	TYPE:			1010 (CODE, EXECUTE/READ)
;	S FLAG:			1 (CODE OR DATA SEGMENT) , NOTE: 0 is for SYSTEM SEGMENT
;	DPL:			00 (RING 0) DESCRIPTION PRIVILEGE LEVEL
;	PRESENT:		1 (PRESENT)
;	AVL:			0 Available for system programmers
;	L:				0 (COMPATIBILITY MODE, NON-64bits) only for code segments
;	D/B: (BIG)		1 (Always 1 for 32bits data or code segments) If 1, defaults 32bits for addresses and operands, for IP and SP
;	GRANULARITY		1 (4kb scaling of limit field)

;Selector 0x8
gdt_code: ;cs should point here, code segment. 
    dw 0xffff		 ; 0xFFFF	<- limit low	2 bytes word					0 - 63 (20 bits wide )
    dw 0x0000		 ; 0x0000		<- base low		2 bytes word
    db 0x0			 ; 0x00		<- base middle	1 byte
    db 10011010b	 ; 0x9A <-  access 		1010(TYPE) 1(S) 00(DPL) P(1)
    db 11001111b	 ; 0xCF <- granularity	1 byte - high = flags, low = limit high, for 4 bits for  20 bits wide limit
    db 0x0			 ; 0x00 		<-  base high	1 byte							63 - 63

; DESCRIPTOR BELOW:
;	USAGE:			Data
;	SIZE(LIMIT):			0x00000 to 0xFFFFF (4kb scaling) - 4 GB , 20 bits (Depends on granularity for 1b or 4KB increases)
;	FIRST BYTE:		0x00000000 (Base low + Base middle + base high). Should be aligned to 16byte for performance
;	TYPE:			0010 (DATA, READ/WRITE)
;	S FLAG:			1 (CODE OR DATA SEGMENT) , NOTE: 0 is for SYSTEM SEGMENT
;	DPL:			00 (RING 0) DESCRIPTION PRIVILEGE LEVEL
;	PRESENT:		1 (PRESENT)
;	AVL:			0 Available for system programmers
;	L:				0 (COMPATIBILITY MODE, NON-64bits) only for code segments
;	D/B: (BIG)		1 (Always 1 for 32bits data or code segments) If 1, defaults 32bits for addresses and operands, for IP and SP
;	GRANULARITY		1 (4kb scaling of limit field)
	
; Selector 0x10
gdt_data: ;ds, ss, es , fs and gs should point to data descriptor. why??. 
    dw 0xffff 		; 0xFFFF 2 bytes word
    dw 0x0000 		; 0x0000 2 bytes word 
    db 0x0 			; 0x00 1 byte
    db 10010010b 	; 0x92
    db 11001111b 	; 0xCF
    db 0x0 			; 0x00 1 byte

gdt_end:


gdt_descriptor: ; there it goes the GDT descriptor 2 bytes size (8 null + 8 per entry = 24 = 0x18)
    dw gdt_end - gdt_start ; 0x18 (with calc, and debug) - Total GDT table size !!
    dd gdt_start ; 0x7ee4

CODE_SEG equ gdt_code - gdt_start ; offste from start of the GDT to point CODE section ;0x8
DATA_SEG equ gdt_data - gdt_start ; offset from start of the GDT to point DATA section ;0x10


JUMPING_SUCCEED db 'Jump succeed!!', 0
STRING_KERNEL db 'This string is in the second stage of loader!!', 0





[BITS 32]

b32:




	mov ax, DATA_SEG
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov ebp, 0x7c00
    mov esp, ebp




mov eax, 0
mov ecx, LINE_WIDTH
mul ecx     ; the product is in EAX
mov ebx, LINE01
call print32

mov eax, 1
mov ecx, LINE_WIDTH
mul ecx     ; the product is in EAX
mov ebx, LINE02
call print32

mov eax, 2
mov ecx, LINE_WIDTH
mul ecx     ; the product is in EAX
mov ebx, LINE03
call print32

mov eax, 3
mov ecx, LINE_WIDTH
mul ecx     ; the product is in EAX
mov ebx, LINE04
call print32

mov eax, 4
mov ecx, LINE_WIDTH
mul ecx     ; the product is in EAX
mov ebx, LINE05
call print32

mov eax, 5
mov ecx, LINE_WIDTH
mul ecx     ; the product is in EAX
mov ebx, LINE06
call print32

mov eax, 6
mov ecx, LINE_WIDTH
mul ecx     ; the product is in EAX
mov ebx, EMPTY_LINE
call print32

mov eax, 7
mov ecx, LINE_WIDTH
mul ecx     ; the product is in EAX
mov ebx, WELCOME
call print32

mov eax, 8
mov ecx, LINE_WIDTH
mul ecx     ; the product is in EAX
mov ebx, PE_ENABLED
call print32

mov eax, 9
mov ecx, LINE_WIDTH
mul ecx     ; the product is in EAX
mov ebx, VGA_INFO
call print32




; Actual code ends here. Below are functions, padding, and boot sector magic number
jmp $ ; loooooooooooooooooping
; ################ END OF EXECUTION ###########################################################################################
; ################ END OF EXECUTION ###########################################################################################
; ################ END OF EXECUTION ###########################################################################################
; ################ END OF EXECUTION ###########################################################################################
; ################ END OF EXECUTION ###########################################################################################
LINE_WIDTH equ 0xA0
VIDEO_MEMORY equ 0xb8000
WHITE_ON_BLACK equ 0x5B

print32:
    pushad
	add eax, VIDEO_MEMORY
    mov edx, eax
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
    popad
    ret
	




LINE01 db '      _______          __  __                 _      ____   _____               ', 0
LINE02 db '     |__   __|        |  \/  |               | |    / __ \ / ____|              ', 0
LINE03 db '        | |_   _ ___  | \  / |_   _  ___ _ __| |_  | |  | | (___                ', 0
LINE04 db '        | | | | / __| | |\/| | | | |/ _ \ |__| __| | |  | |\___ \               ', 0
LINE05 db '        | | |_| \__ \ | |  | | |_| |  __/ |  | |_  | |__| |____) |              ', 0
LINE06 db '        |_|\__,_|___/ |_|  |_|\__,_|\___|_|   \__|  \____/|_____/               ', 0

EMPTY_LINE db '                                                                                ', 0
WELCOME db 'Welcome to TusMuert O.S. !!!!!!', 0 
PE_ENABLED db 'We are in 32-bits Protected Mode, with segment-level protection. No paging', 0
VGA_INFO db 'Using text mode on VGA. VGA RAM memory location: 0xB8000', 0



;TIMES 512-($-$$) db 0x01 ; this should be a canary too. If the code above is longer than 512 bytes, we are overlaping, and nasm will complain I guess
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
;TIMES 512 * 2865 db 0x15 ; filling a full 1,44 MB disk


