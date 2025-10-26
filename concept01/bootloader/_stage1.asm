;-------------------------------------------------------------------------------
; FILE:			stage1.asm
; AUTHOR:		Eduardo Martin (mihe)
; DESCRIPTION:	Stage one of the bootloader for a c kernel
; DETAILS:		This stage will be loaded from a FAT12 floppy disk and will:
;				- Reset and prepare the CPU status 
;				- Validate the A20 gate
;				- Read <TBD> sectors containing the stage 2 from floppy to memory
;				- Perform a short jump to the location of the stage 2
; LICENSE:		No license yet
;------------------------------------------------------------------------------

;------------------------------------------------------------------------------
;							DEFINITIONS
;------------------------------------------------------------------------------
stage1.TopStack			equ	0x7C00		; Before bootloader

; Real mode running on 16 bits
[BITS 16]

; bootloader is loaded on 0x0000:0x7C00 by BIOS, so this sets future offsets 
[ORG 0x7C00]

; registers and segments reset for a clean start (avoiding assumptions)
xor ax, ax					; Zeroing accumulator 
mov ds, ax					; Data segment to 0
mov ss, ax					; Stack segment to 0
mov es, ax					; Extra segment to 0
mov fs, ax					; another extra segment to 0
mov gs, ax					; another extra segment to 0

; Stack setup right before the boot sector in memory. Growing downwards.

mov sp, stage1.TopStack











jmp $ ; loooooooooooooooooping



[SECTION signature start=0x7dfe] ; byte 510, 2 bytes to finish 1st sector
dw 0xAA55