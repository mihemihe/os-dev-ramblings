[BITS 16] ; we are writing 16-bits code because Real mode (although bigger registers can be used). Q: Does affect align somehow?
; we can use 32 bits registers because "Operand Size Override Prefix" (0x66). This is provided by the assembler
[ORG 0x7C00] ; offset for operations that calculate locations, because first 512 bytes of this code will be written starting there
;xchg bx, bx ; magic breakpoint, so no need to LB 0x7C00 command in BOCHS. Must be enabled in .bxrc file
[map all ./complete.map]
; TODO: Add global _start for linker, and section .text and stuff
; TODO: Implement CLI and STI when required. Q: When are they required, and why?
; TODO: CHANGE ALL PUSHA AND POPA FOR PUSHAD !!!!!!!
; TODO: Use loop in ax_to_TTY rather than 5 decimal positions unrolled... DONE
; TODO: properly find available memory using  E820 Memory Map
; TODO: Hyper-V triple-faults when trying to call the kernel
; TODO: QEMU halts when trying to get avilable low memory using BIOS INT 0x12
; TODO: split first sector and the rest in 2 bin files, so the dissasembly can figure out 16 and 32 bits code separately
;			 /------------------------┐
;			/	TEST BOX     		 /
;           └-----------------------/

; #################### PLAYGROUND CODE HERE  ############################
playground:
jmp bypass_playground


; XXXXXXXXXXXXXXXXXXX   END OF PLAYGROUND XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
bypass_playground:


; Clear carry flag. It is used later by INTs like read from disk to control errors.
; Q: Why using cli: Intel Manual 6.8.3 - Masking Exceptions and Interrupts When Switching Stacks
cli ; interrupts flag off to play with the segments, stack and stuff safely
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
sti ; interrupt flag on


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
mov al, 0x28 ; 60 sectors to read 30,720 bytes, 0x7800 bytes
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
		;call wait_1_second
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
	;mov dx, 0x0200 ; temp value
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

BOOT_FOUND db 'RRBoot sector found!', 0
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
xor eax, eax
jnc gate20_isenabled

mov si,temp_gate
call print_real
call print_real_newLine
;jmp $

gate20_isenabled:
mov si,temp_gate2
call print_real
call print_real_newLine
;jmp $


; Flush the content of the screen in Real mode before switching to Protected Mode
;call wait_3_second

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;call wait_3_second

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
temp_gate db "DISABLED", 0
temp_gate2 db "ENABLED", 0





[BITS 32]

b32:

mov ax, DATA_SEG ; 0x10 segment ID
mov ds, ax
mov es, ax
mov fs, ax
mov gs, ax
mov ss, ax
mov ebp, 0x7c00
mov esp, ebp

; TODO: Move this to a function, because I might need it a lot in the future

;xchg bx,bx
;rdrand eax //I need to recompile bochs for this ...

xor ecx,ecx				; for (ecx = 0; esi = 0x10000; esi > ecx; ecx++) {clobber [eax], increase eax pointer.}
mov esi, 0x10000 
mov eax, 0x10000
canary_loop:		
	mov byte [eax], 0xFF		
	inc eax		
inc ecx
cmp ecx, esi
jb canary_loop







;jmp $ -- HYPER-V reaches here without issues


call find_ELF
call reset_heap
call parse_ELF_header
call parse_ELF_LOAD_segments ; TODO: Investigate what I am doing with EBP here ..   . Fixed, I was pop ebp before discarding the trash
call load_kernel_memory

;jmp $ -- HYPER-V reaches here without issues

;xchg bx,bx
;xchg bx,bx

xor eax, eax
in eax, 0x20					; 0xFFFFFFFF
xor eax, eax					
in eax, 0x21					; 0xFFFFFFFF
xor eax, eax
in eax, 0xA0					; 0xFFFFFFFF
xor eax, eax
in eax, 0xA1					; 0xFFFFFFFF






mov eax, [ELF_ENTRY_DWORD]
;call [ELF_ENTRY_DWORD] ; this works only if the linear address begins at 0x0, mehh i prefered with call to return  if kernel fails
;xchg bx,bx
call [ELF_ENTRY_DWORD]

; Actual code ends here. Below are functions, padding, and boot sector magic number
jmp $ ; loooooooooooooooooping
; ################ END OF EXECUTION ###########################################################################################
; ################ END OF EXECUTION ###########################################################################################
; ################ END OF EXECUTION ###########################################################################################
; ################ END OF EXECUTION ###########################################################################################
; ################ END OF EXECUTION ###########################################################################################




copy_memory:
; PROTOTYPE - RIGHT TO LEFT: void copy_memory (int source, int destination, int count_bytes)
;push 0x00000010 ; count bytes
;push 0x00001000 ; destination
;push 0x00000000 ; source
;xchg bx, bx
	push ebp
	mov ebp, esp					; setup the stack, prologue	
	push esi
	push edi
	push ecx
	xor esi, esi					; zeroing segments...
	xor edi, edi					; ...we use for indexes in memory
	mov esi, dword [ebp + 8]		; source to source index
	mov edi, dword [ebp + 12]		; destination to destination index
	mov ecx,  dword [ebp + 16]		; count_bytes to counter for rep
	rep movsb						; rep count_bytes times 
	pop ecx
	pop edi
	pop esi
	pop ebp
	ret

; Rethink this function. There should be smaller functions with simple tasks, such print character, to avoid spaguetti	
print32: ;TODO: Include vertical scroll
; EBX -> ADDREESS TO THE STRING, OFFSET 0
; EDX -> WE WILL USE AS POINTER TO MEMORY
; LINE_WIDTH -> Size in bytes of the line in memory
; low = Character
; high = Color
	pushad
.loop:
	mov al, [ebx]
	mov ah, VGA_TEXT_PALETTE
	cmp al, 0xb4
	je .finish
	movzx ecx, byte [VGA_X]
	cmp ecx, LINE_WIDTH
	jb .no_new_line
	mov byte [VGA_X], 0x0 ; return carriage
	mov ecx, 0x0
	inc byte [VGA_Y]
	cmp byte [VGA_Y], 25
	jne .no_new_line
	dec byte [VGA_Y]
.no_new_line:
	push eax
	xor edx,edx
	movzx edx, byte [VGA_Y]
	mov eax, LINE_WIDTH
	mul edx
	mov edx, eax
	pop eax
	add edx, ecx	
	add edx, VIDEO_MEMORY	
	mov [edx], ax
	inc ebx
	inc byte [VGA_X]
	inc byte [VGA_X]
	jmp .loop
	
.finish:	
	popad
	ret
; Print a character	





reset_heap:
;HEAP_LOCATION equ 0x3000 ; 12,2 kb mark aprox
;BASE_HEAP dd 0x00000000
;TOP_HEAP dd  0x00000000

mov [BASE_HEAP_PTR], dword HEAP_LOCATION_PTR
mov [TOP_HEAP_PTR], dword HEAP_LOCATION_PTR






;mov byte [0x0001], 0x45 
;mov byte [0x0002], 0x4c 
;mov byte [0x0003], 0x46

; TODO: Include the first character of the ELF magic signature, so no need for masking, it is 32 bits already.
;7F 45 4C 46
find_ELF:
	pushad
	xor ecx,ecx
	xor edx, edx
.loop:	
	xor eax, eax								; eax = 0x00000000
	movzx eax, byte [ecx]						; Bring the byte from memory [ecx] position, to al (because zero extended)
	mov [CHARACTER_WITH_TERMINATOR], al			; save the byte in our reserved memory
	mov dl, al									; move it to the first nibble of edx
	mov ebx, CHARACTER_WITH_TERMINATOR			; put the memory address of our reserved storage on ebx (ebx = index of print32 function)
	;call print32								; print the character until null terminator \0
	xor eax, eax								; clean eax, we are interested on the first 3 bytes 0x00XXXXXX
	mov eax, edx								; move our character conveyor to eax
	and eax, 00000000011111111111111111111111b	; and with mask"\0FFF", in case there was something in 0xXX______ fom the conveyor before moved to eax
	cmp eax, 00000000010001010100110001000110b	; is it "\0ELF" ????	 WARNING: cmp = substract and check if it is equal zero.
	jne .not_found								; cmp was not "\0ELF", then jump to .not_found
	;test edx, edx								; is because maybe edx was coincidentaly ? catch this case too (cmp edge case) I DONT THINK THIS IS NEEDED ANYMORE
	;jz .not_found								; yeah.. edx was 0, so jump...
	;xchg bx, bx ; magic breakpoint				; oterwise stop !!
	sub ecx, 3
	mov [ELF_POSITION], ecx
	popad
	ret

	
.not_found:	
	
	shl edx, 8									; move our conveyor a byte left 0xAABBCCDD ---> 0xBBCCDD00 to make room for next character
	inc ecx
	jmp .loop	

; ecx = counter position memory
; 0x45 0x4c 0x46
; read memory content of ECX position, one byte only
; save read byte on CHARACTER_WITH_TERMINATOR, first byte
; print CHARACTER_WITH_TERMINATOR
; increase ecs
; loop


parse_ELF_header:
	pushad
	mov eax, [ELF_POSITION]
	add eax, 4					; skip magic signature. CLASS position
	movzx ebx, byte [eax]		; 1 byte 
	mov [ELFID_CLASS_BYTE], bl
	
	inc eax						; skip to 				DATA position
	movzx ebx, byte [eax]		; 1 byte 
	mov [ELFID_DATA_BYTE], bl
	
	inc eax						; skip to 				ID_VERSION position
	movzx ebx, byte [eax]		; 1 byte 
	mov [ELFID_VERSION_BYTE], bl

	add eax, 10					; skip the padding, 	TYPE 	
	movzx ebx, word [eax]		; 2 bytes 
	mov [ELF_TYPE_WORD], bx
	
	add eax, 2					; skip to the 			MACHINE 	
	movzx ebx, word [eax]		; 2 bytes 
	mov [ELF_MACHINE_WORD], bx
	
	add eax, 2					; skip to the 			VERSION 	
	mov ebx, dword [eax]		; 4 bytes 
	mov [ELF_VERSION_DWORD], ebx	
	
	add eax, 4					; skip to the			ENTRY 
	mov ebx, dword [eax]		; 4 bytes 				
	mov [ELF_ENTRY_DWORD], ebx	
	
	add eax, 4					; skip to the			PROGRAM HEADER OFFSET 
	mov ebx, dword [eax]		; 4 bytes 			 #### I SURELY DONT NEED TWO OPS IF USING MOV INSTEAD OF MOVZX"	
	mov [ELF_PRGHEAD_DWORD], ebx	
	
	add eax, 4					; skip to the			SECTION HEADER OFFSET 
	mov ebx, dword [eax]		; 4 bytes 				
	mov [ELF_SECHEAD_DWORD], ebx	
	
	add eax, 4					; skip to the 			FLAGS 
	mov ebx, dword [eax]		; 4 bytes 
	mov [ELF_FLAGS_DW], ebx
	
	add eax, 4					; skip to the 			ELF FILE HEADER SIZE 
	movzx ebx, word [eax]		; 2 bytes 
	mov [ELF_THISHEAD_SIZE_W], bx	
	
	add eax, 2					; skip to the 			PROGRAM HEADER ENTRY SIZE 
	movzx ebx, word [eax]		; 2 bytes 
	mov [ELF_PROGHEAD_ENTRY_SIZE_W], bx	

	add eax, 2					; skip to the 			PROGRAM HEADER ENTRIES COUNT
	movzx ebx, word [eax]		; 2 bytes 
	mov [ELF_PROGHEAD_COUNT_W], bx	
	
	add eax, 2					; skip to the 			SECTION HEADER ENTRY SIZE
	movzx ebx, word [eax]		; 2 bytes 
	mov [ELF_SECTHEAD_ENTRY_SIZE_W], bx	
	
	add eax, 2					; skip to the 			SECTION HEDAR ENTRIES COUNT
	movzx ebx, word [eax]		; 2 bytes 
	mov [ELF_SECTHEAD_COUNT_W], bx	

	add eax, 2					; skip to the 			SECTION HEADER STRINGS TABLE INDEX	
	movzx ebx, word [eax]		; 2 bytes 
	mov [ELF_SECTHEADER_TBL_INDEX_W], bx		
	
	;add eax, 2 ; ...... #### COUNTINUE HERE #######	
	popad
	ret


	
	
	
parse_ELF_LOAD_segments:
; ##### TODO ########################
; #### Test this with a big elf
; #### Make copy_memory responsible of preserving ECX, not the caller.
; #### Try "push dword 33" to avoid having to put first to eax then push when calling the function, aslo " push strict dword 33". CARE OPTIMIZATIONS!

	push ebp
	mov ebp, esp

	; ##### THESE TWO MOV BELOW ARE BASIC POINTER OPERATION, use as template or even a macro for pointer asignment
	
	mov eax, dword [TOP_HEAP_PTR]				; Address stored in TOP_HEAP_PTR saved in eax
	mov [PROGRAM_HEADERS_ARRAY_PTR], eax		; Address stored in eax copied to the pointer that indicates the start of the array

	; Primitive malloc here :-)
	; calculate total size of array, and move the heap pointer accordingly.
	; Becareful with sizes !!! Parsing was not aligned to 32bits per field.

	xor edx,edx
	movzx eax, word [ELF_PROGHEAD_ENTRY_SIZE_W] 	; ELF_PROGHEAD_ENTRY_SIZE_W * PROGRAM_HEADERS_ARRAY_LENGHT = size we allocate
	mul dword [PROGRAM_HEADERS_ARRAY_LENGHT]		; PROGRAM_HEADERS_ARRAY_LENGHT is an arbitrary value in our case, 10
	add eax, dword [TOP_HEAP_PTR]
	mov [TOP_HEAP_PTR], eax							; TOP_HEAP_PTR locate after the arraz	
		
	push dword [PROGRAM_HEADERS_ARRAY_PTR]	 		; ebp - 4 = Iterator through destination array
	mov eax, dword [ELF_POSITION]					
	add eax, dword [ELF_PRGHEAD_DWORD]
	push eax										; ebp - 8 = Iterator through source array	
													; REMEMBER TO POP THESE 2 BEFORE RET
	xor ecx, ecx ; counter starts at 0
	.loop:
	
	xor edx,edx										; Find the first byte of the next header...
	movzx eax, word [ELF_PROGHEAD_ENTRY_SIZE_W] 	; .
	mul ecx											; .
	add eax, dword [ELF_POSITION]					; .
	add eax, dword [ELF_PRGHEAD_DWORD]				; ... and store it in eax
	
	mov ebx, dword [eax] 							; Fetch data type from memory, to ebx
	
	push ecx										; save ecx because is the caller's loop counter
	
	cmp ebx, 0x01									; is ebx = 0x01 (LOAD type)
	jne .not_LOAD_type								; if not, jump. if LOAD type, continue...
		movzx eax, byte [LOAD_SECTIONS_PARSED_COUNT]
		inc al
		mov byte [LOAD_SECTIONS_PARSED_COUNT], al
		movzx eax, word [ELF_PROGHEAD_ENTRY_SIZE_W] ; word zero extended to dword, header size in bytes...
		push eax 									; ... to the stack, last parameter (right to left)
		push dword [ebp - 4] 						; destination, second parameter
		push dword [ebp - 8] 						; source, first parameter 
		call copy_memory
		add esp, 12									; to remove the push x 3
		movzx eax, word [ELF_PROGHEAD_ENTRY_SIZE_W] ; it might be already the value but just in case
		add dword [ebp - 4], eax
		add dword [ebp - 8],eax	
	.not_LOAD_type:	
	pop ecx											; recover ecx before increase and compare. loop counter FTW !
	inc ecx
	cmp cx, word [ELF_PROGHEAD_COUNT_W]
	jb .loop

	pop eax											; discard temp stack values we used...
	pop eax											; ... as iterators for source and destination
	pop ebp											; epilogue

	ret

	
	
	
	
load_kernel_memory:
; ##### TODO ########################
; #### Make copy_memory responsible of preserving ECX, not the caller. I am carrying this too often already. FIX !!!
; EXAMPLE:
;Program Headers:
;  Type           Offset   VirtAddr   PhysAddr   FileSiz MemSiz  Flg Align
;  LOAD           0x001000 0x00010000 0x00010000 0x00208 0x00208 R E 0x1000
;  LOAD           0x001208 0x00011208 0x00011208 0x00005 0x00828 RW  0x1000
;xchg bx,bx;
	push ebp
	mov ebp, esp
	
;;;	push dword KERNEL_ADDRESS						; ebp - 4 = Iterator kernel target location
	;;;;;push dword [PROGRAM_HEADERS_ARRAY_PTR]	 		; ebp - 8 = Iterator through source array

	
	
	
	xor ecx, ecx ; counter starts at 0

	.loop:
	push ecx										; save ecx because is the caller's loop counter
		xor edi, edi
		xor edx,edx										; Find the first byte of the next header...
		xor esi, esi
		movzx eax, word [ELF_PROGHEAD_ENTRY_SIZE_W] 	; .
		mul ecx		
		add eax, dword [PROGRAM_HEADERS_ARRAY_PTR]
		mov ecx , eax 
		mov edi, eax
		mov esi, eax
		add ecx, 0x14									;  p_memsz  size in bytes of the segment
		add eax, 0x04 									; magic number, offset of file offset in program header, p_offset
		add edi, 0x08									; 0x08 is the virtual address, we have to load it there, rather p_vaddr
		add esi, 0x10									; p_filesz (important for bss calculation), p_memsz - p_filezs = bss to reserve in memory

		mov esi, dword [esi]							; p_filesz
		mov ebx, dword [eax]							; p_offset in ELF file where the segment begins in the file
		mov ecx, dword [ecx]							; p_memsz (segment file size)
		mov edi, dword [edi]							; p_vaddr = virtual address for this segment in memory
		mov eax, dword [ELF_POSITION]
		; 0x08 is the virtual address, we have to load it there, rather 
		

		sub ecx, esi									; amount to zero for bss (memory size - file size)
		push eax
		mov eax, edi
		add eax, esi
		mov [LAST_MEMORY_POSITION], eax					; when the loop ends, we will use LAST_MEMORY_POSITION to zero bss
		pop eax

		add ebx, eax									; ebx = source for memory copy
		push esi										; number of bytes (p_filesz)
		push edi										; target address
		push ebx										; source address
		call copy_memory
		add esp, 12										; to remove the push x 3

		
	mov esi, ecx									; saving ecx for zeroing bss, it contains the substraction
	pop ecx											; recover ecx before increase and compare. loop counter FTW !
	inc ecx
	movzx eax, word [LOAD_SECTIONS_PARSED_COUNT]
	cmp cx, word [LOAD_SECTIONS_PARSED_COUNT]
	jb .loop
	
	; loop is finished, lasts LOAD segment loaded, time to zero the bss
	; LAST_MEMORY_POSITION is where bss starts in memory
	; esi is the number of bytes to write for bss
	; loop esi times
	; write 0 to [LAST_MEMORY_POSITION] + esi
	; THIS BLOCK OF CODE PROVOKES TRIPLE FAULT IN HYPER-V with a complex kernel and big bss.....<<<<<<<---------
	;TODO: change this for something resembling a while (whatever), to avoid clobbering 1 byte when bytes are 0
	;;jmp shortcut
	;xchg bx, bx ; CHECK the function again, I think the BSS starts aligned different, 11020 not right after data segment in mem
	xor ecx,ecx
	mov eax, dword [LAST_MEMORY_POSITION]
	.bss_loop:		
		mov byte [eax], 0x00		
		inc eax		
	inc ecx
	cmp ecx, esi
	jb .bss_loop
;shortcut:



		
	pop ebp											; epilogue
	ret

; locate the begining of the load array
; iterate array via LOAD_SECTIONS_PARSED_COUNT
; allocate offset
; allocate destination location counter
; 	allocate size

	
	
	
	
	
	; Canary values to check the binary file with hex editor easier
nop
xor eax, eax
nop
xor eax, eax
nop
xor eax, eax
nop
xor eax, eax
nop
xor eax, eax
nop
xor eax, eax
nop
xor eax, eax
nop
xor eax, eax
nop
xor eax, eax
nop
xor eax, eax
nop
xor eax, eax
nop
xor eax, eax
nop
xor eax, eax
nop
xor eax, eax
nop
xor eax, eax


	

;-----------------------------------------------------------------------------------------------------------------
;											ALLOCATED STRINGS 															


LINE01 db '      _______          __  __                 _      ____   _____               '
LINE02 db '     |__   __|        |  \/  |               | |    / __ \ / ____|              '
LINE03 db '        | |_   _ ___  | \  / |_   _  ___ _ __| |_  | |  | | (___                '
LINE04 db '        | | | | / __| | |\/| | | | |/ * \ |__| __| | |  | |\___ \               '
LINE05 db '        | | |_| \__ \ | |  | | |_| |  __/ |  | |_  | |__| |____) |              '
LINE06 db '        |_|\__,_|___/ |_|  |_|\__,_|\___|_|   \__|  \____/|_____/               ' 
LINEXX db '                                                                                ',0
WELCOME db 'Welcome to TusMuert O.S. !!!!!!',  
PE_ENABLED db 'We are in 32-bits Protected Mode, with segment-level protection. No paging', 
VGA_INFO db 'Using text mode on VGA. VGA RAM memory location: 0xB8000', 0 ; hard stop of the block above!!
;------------------------------------------------------------------------------------------------------------------

;----------------------------------------------------------------------------------------------------------------
;											VGA VARIABLES														|	
VGA_X db 0 ; definitively we use mov with zero extended. Buffering bytes is fine for strings but not for arithmetic
VGA_Y db 0 ; 
LINE_WIDTH equ 0xA0 ; 160 bytes per line
VIDEO_MEMORY equ 0xb8000
VGA_TEXT_PALETTE equ 0x0F	;																					|																	
;----------------------------------------------------------------------------------------------------------------

;----------------------------------------------------------------------------------------------------------------
;											HEAP VARIABLES														|
HEAP_LOCATION_PTR equ 0x00003000 ; 12,2 kb mark aprox
BASE_HEAP_PTR dd 0xCCCCCCCC
TOP_HEAP_PTR dd  0xDDDDDDDD
;																												|		
;----------------------------------------------------------------------------------------------------------------

;----------------------------------------------------------------------------------------------------------------
;											ELF PARSING AND LOADING VARIABLES									|
ELF_POSITION dd 0x00000000
CHARACTER_WITH_TERMINATOR db 'A', 0
LOAD_SECTIONS_PARSED_COUNT dw 0x0000
LAST_MEMORY_POSITION dd 0x00000000
;MAGIC_ELF db 0x45, 0x4c, 0x46 CANARY to force to stop


; ELF STRUCTURES 
; NIDENT SIGNATURE(4), CLASS(1), DATA(1), VERSION(1), PADDING(9)
ELFID_CLASS_BYTE 	db 0x00 			; 01										* 32 bits
ELFID_DATA_BYTE 	db 0x00				; 01										* ELFDATA2LSB (Little endian)
ELFID_VERSION_BYTE	db 0x00				; 01										* Same than ELF_VERSION_DWORD: CURRENT
ELF_TYPE_WORD		dw 0x0000			; 02 00			=     0002					* EXECUTABLE FILE
ELF_MACHINE_WORD	dw 0x0000			; 03 00			=     0003					* Intel 80386
ELF_VERSION_DWORD	dd 0x00000000		; 01 00 00 00   = 00000001					* CURRENT
ELF_ENTRY_DWORD		dd 0x00000000		; 00 05 00 00   = 00000500   =  1280		* Virtual Address to transfer control, starting the process
ELF_PRGHEAD_DWORD	dd 0x00000000		; 34 00 00 00   = 00000034   =    52		* Program header offset +0x0034
ELF_SECHEAD_DWORD	dd 0x00000000		; cc 07 00 00   = 000007cc	 =  1996		* Section header offset +0x07cc
ELF_FLAGS_DW  		dd 0x00000000		; 00 00 00 00   = 00000000 					* No flags
ELF_THISHEAD_SIZE_W	dw 0x0000			; 34 00			=     0034	=     52		* ELF file header size: 52 bytes
ELF_PROGHEAD_ENTRY_SIZE_W	dw 0x0000	; 20 00			=     0020	= 	  32		* Program header entry size: 32 bytes each
ELF_PROGHEAD_COUNT_W		dw 0x0000	; 02 00			=     0002	=      2		* Number of program headers: 2										; (ELF_PROGHEAD_ENTRY_SIZE_W * ELF_PROGHEAD_COUNT_W) = Program header size = 64 bytes
ELF_SECTHEAD_ENTRY_SIZE_W	dw 0x0000	; 28 00			=     0028	=     40		* Section header entry size: 40 bytes each
ELF_SECTHEAD_COUNT_W		dw 0x0000	; 09 00			=     0009	=  	   9		* Number of section headers: 9										; (ELF_SECTHEAD_ENTRY_SIZE_W * ELF_SECTHEAD_COUNT_W) = Section header size = 360 bytes
ELF_SECTHEADER_TBL_INDEX_W	dw 0x0000	; 08 00			= 	  0008  =  	   8

PROGRAM_HEADERS_ARRAY_PTR		dd 0xAAAAAAAA ; dummy value for debugging
PROGRAM_HEADERS_ARRAY_LENGHT  	dd 0x0000000A ; 10 items in array, just arbitrary value 

KERNEL_ADDRESS equ 0x00010000


;TIMES 512-($-$$) db 0x01 ; this should be a canary too. If the code above is longer than 512 bytes, we are overlaping, and nasm will complain 
;TIMES 1024-($-$$) db 0x02
;TIMES 1536-($-$$) db 0x03
;TIMES 2048-($-$$) db 0x04
TIMES (512*5)-($-$$) db 0x05
TIMES (512*6)-($-$$) db 0x06
TIMES (512*7)-($-$$) db 0x07
TIMES (512*8)-($-$$) db 0x08
TIMES (512*9)-($-$$) db 0x09
TIMES (512*10)-($-$$) db 0x0A

;TIMES (512*2865) db 0x15 ; filling a full 1,44 MB disk


