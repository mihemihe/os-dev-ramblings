ENTRY(_genesis)

SECTIONS
{


    KERNEL_VMA = 0x00301000;

    . = KERNEL_VMA;

    .text : ALIGN(4K)
    {
        *(.genesis)       /* from start.asm. Must be first. */
        *(.text)
        *(.rodata*)
    }

   
    .data : ALIGN(4K)
    {
        *(.data)
    }

    
    .bss : ALIGN(4K)
    {
        _BSS_START = ABSOLUTE(.);
        *(.bss)
        *(COMMON)
    }
    _BSS_SIZE = ABSOLUTE(.) - _BSS_START;
}
