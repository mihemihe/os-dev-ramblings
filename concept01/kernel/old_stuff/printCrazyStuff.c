//#include <stdint.h>
void print_screen(char *);


int VGA_position = 0;
char * string_test = "ABCD\0";
volatile char *VGA = (volatile char*)0xB8000;

void _start()
{
	asm(
		"xchg bx, bx;");
	
	print_screen(string_test);
	
	int b = 0;

	do
	{
		VGA = (volatile char*)0xB8000;
		for (int i = 0; i < 4000; i++)
		{
			*VGA = i + b;
			VGA++;
			for (int p = 0; p < 2500; p++)
			{
				p++;
				p--;
			}
		}
		b++;
	} while (1 == 1);


}


void print_screen(char * str)
{
	char character;
	int index = 0;
	do
	{
		character = str[index];
		*VGA = character;
		VGA++;
		*VGA = 0x50;
		VGA++;
		index++;
	} while (character != '\0');

}