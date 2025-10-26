void _start()
{
	asm(		
		"mov edx, 0x0;"
	    "mov dl, 5;"
        "mov ah,20;"
		"xchg bx,bx");
	while (1==1)
	{
		int a = 5;
	}
	return;
}

