[BITS 16] ; we are writing 16-bits code because Real mode (although bigger registers can be used). Q: Does affect align somehow?
; we can use 32 bits registers because "Operand Size Override Prefix" (0x66). This is provided by the assembler
[ORG 0x7C00] ; offset for operations that calculate locations, because first 512 bytes of this code will be written starting there




;TIMES 510-($-$$) db 0 ; redundant if using SECTION directive, but kept for learning purposes
[SECTION signature start=0x7dfe] ; byte 510, 2 bytes to finish 1st sector
dw 0xAA55


; Actual code ends here. Below are functions, padding, and boot sector magic number
jmp $ ; loooooooooooooooooping