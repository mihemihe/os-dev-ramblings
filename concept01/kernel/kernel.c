#include <stdint.h> // at least gives uint_16
#include <stdbool.h>
//float.h, iso646.h, limits.h, stdalign.h, stdarg.h, stdbool.h, stddef.h, stdint.h and stdnoreturn.h (as of C11)
// they are just typedefs

#include "apic.h" 

// --------------- TODO as per 4th January 2019
// * Enable interruptions
// * Write a simple keyboard driver
// * Reorganize code in libraries
// * Change VGA mode
// * Create a simple text font
// * Print text in screen
// * Implement return carriage
// * Implement scroll down
// * Implement text buffer
// * Implement scroll up via text buffer
// * Implement clear screen
void			print_char(unsigned char);
void			calc_next_VGA_position();
void			scroll();
void			intToASCII(unsigned int, unsigned char *);
void			printHexNibbles(unsigned int);
void			printHexNibble(unsigned char);
void			printASCIIbytes(unsigned int);
unsigned int	power(unsigned int, unsigned int);
unsigned int	power_aux(unsigned int, unsigned int);
void			initialize_mem_region(unsigned volatile char *, unsigned int, unsigned char);

void			print_string(char * str);
void irq0_handler(void);
void irq1_handler(void);
void irq12_handler(void);
// ----- STRUCTS AND TYPEDEFS ------

//Interrupt gate structure : (8 bytes each)
//
//0 - 4 Bytes :
//
//	0 - 15[[[Offset first 16 bits...
//	16 - 31		Segment Selector
//
//	5 - 8 bytes:
//
//  0 - 4			Reserved
//  5 - 7			000
//  8 - 12		0D110,right bit 8 (where D 1 = 32 bits, 0 = 16 bits)type interrupt
//  13 - 14		DPL(Descriptor Privilege Level)
//  15			Segment present flag
//  16 - 31		... Offset second 16 bits]]]

struct IDTEntry { // Interrupt gate, Intel manual  6-10 Vol3
	unsigned short first_offset;	// 16 bits
	unsigned short segment_selector;// 16 bits
	unsigned char reserved_and_pad; //  8 bits
	unsigned char D_DPL_Present;    //  8 bits
	unsigned short second_offset;   // 16 bits
};
// ----- GLOBAL variables and BSS 
unsigned int VGA_position = 0xB8000;
unsigned int VGA_position_offset = 0; // initializing here move it to BSS
unsigned int VGA_X = 0;
unsigned int VGA_Y = 0;
unsigned char VGA_font_color = 0x07;
char tty_buffer[160 * 50]; // 50 lines buffer, 2 full TTY screens
int cons_buffer_offset = 0;
unsigned int first_line = 0;
volatile unsigned char *VGA_ptr;
unsigned char print_buffer[10];
struct IDTEntry IDT[256] __attribute__((aligned(8)));;
bool APIC_DETECTED = false;
char APIC_DETECTED_STR[] = "APIC detected on system...\0";
char key_pressed = 0x00;
							//	  0    1    2    3    4    5    6    7    8    9    A    B    C    D    E    F
unsigned char keys_map[256] = { 0xFF,0xFF,0x31,0x32,0x33,0x34,0x35,0x36,0x37,0x38,0x39,0x30,0xFF,0xFF,0xFF,0xFF,	//0x00 - 0x0F
								0x71,0x77,0x65,0x72,0x74,0x79,0x75,0x69,0x6F,0x70,0xFF,0xFF,0xFF,0xFF,0x61,0x73,	//0x10 - 0x1F
								0x64,0x66,0x67,0x68,0x6A,0x6B,0x6C,0xFF,0xFF,0x20,0xFF,0xFF,0x7A,0x78,0x63,0x76,	//0x20 - 0x2F
								0x62,0x6E,0x6D,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,	//0x30 - 0x3F
								0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,	//0x40 - 0x4F
								0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,	//0x50 - 0x5F
								0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,	//0x60 - 0x6F
								0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF, 	//0x70 - 0x7F
								0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,	//0x80 - 0x8F
								0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,	//0x90 - 0x9F
								0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,	//0xA0 - 0xAF
								0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,	//0xB0 - 0xBF
								0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,	//0xC0 - 0xCF
								0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,	//0xDB - 0xDF
								0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,	//0xE0 - 0xEF
								0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF };	//0xF0 - 0xFF
							//	  0    1    2    3    4    5    6    7    8    9    A    B    C    D    E    F
	void _start()
{
	//asm(
	//	"xchg bx, bx;");
	//asm(
	//	"xchg bx, bx;");
	//enum State { Working = 1, Failed = 0 };

	// Initialize interrupts
	// First 0-31 IRQ are reserved by Intel
	// PIC1_CMD                    0x20
	// PIC1_DATA                   0x21
	// PIC2_CMD                    0xA0
	// PIC2_DATA                   0xA1

	extern unsigned int irq0();
	extern unsigned int irq1();
	extern unsigned int irq12();

	unsigned int irq0_address = (unsigned int)irq0;
	unsigned int irq1_address = (unsigned int)irq1;
	unsigned int irq12_address = (unsigned int)irq12;
	// test

	// Convert pointer to irq0 (unsigned int *) to plain unsigned int, and then mask
	unsigned short irq0_low = irq0_address & 0x0000FFFF;
	unsigned short irq0_high = (irq0_address >> 16) & 0x0000FFFF;
	unsigned short irq1_low = irq1_address & 0x0000FFFF;
	unsigned short irq1_high = (irq1_address >> 16) & 0x0000FFFF;
	unsigned short irq12_low = irq12_address & 0x0000FFFF;
	unsigned short irq12_high = (irq12_address >> 16) & 0x0000FFFF;

	IDT[32].first_offset = irq0_low;
	IDT[32].second_offset = irq0_high;
	IDT[32].segment_selector = 0x08; //GDT in stage1.asm for reference
	IDT[32].reserved_and_pad = 0x0; // reserved bits and 000 pad
	IDT[32].D_DPL_Present = 0b10001110; // 0x8E , Interrupt type, present, ring 0

	IDT[33].first_offset = irq1_low;
	IDT[33].second_offset = irq1_high;
	IDT[33].segment_selector = 0x08; //GDT in stage1.asm for reference
	IDT[33].reserved_and_pad = 0x0; // reserved bits and 000 pad
	IDT[33].D_DPL_Present = 0b10001110; // 0x8E , Interrupt type, present, ring 0

	IDT[44].first_offset = irq12_low;
	IDT[44].second_offset = irq12_high;
	IDT[44].segment_selector = 0x08; //GDT in stage1.asm for reference
	IDT[44].reserved_and_pad = 0x0; // reserved bits and 000 pad
	IDT[44].D_DPL_Present = 0b10001110; // 0x8E , Interrupt type, present, ring 0

	for (unsigned int index = 34; index < 43; index++)
	{
		IDT[index].first_offset = irq12_low;
		IDT[index].second_offset = irq12_high;
		IDT[index].segment_selector = 0x08; //GDT in stage1.asm for reference
		IDT[index].reserved_and_pad = 0x0; // reserved bits and 000 pad
		IDT[index].D_DPL_Present = 0b10001110; // 0x8E , Interrupt type, present, ring 0

	}


	for (unsigned int index = 45; index < 256; index++)
	{
		IDT[index].first_offset = irq12_low;
		IDT[index].second_offset = irq12_high;
		IDT[index].segment_selector = 0x08; //GDT in stage1.asm for reference
		IDT[index].reserved_and_pad = 0x0; // reserved bits and 000 pad
		IDT[index].D_DPL_Present = 0b10001110; // 0x8E , Interrupt type, present, ring 0

	}



	// IDTR descriptor (Interrupts Descriptor Table Register)
	// 32 bits - Table address
	// 16 bits - Table limit
	// Table address = Pointer to start address of IDT[]
	// Limit = 256 * IDT entry size (care with memory layout of structrs and align)
	// load register instruction will read 48 bits, starting by size, then address
	unsigned int idt_address = (unsigned int)IDT;
	unsigned int low_idt_address = idt_address & 0x0000FFFF;
	unsigned int high_idt_address = (idt_address >> 16) & 0x0000FFFF;

	unsigned int sizeAndLowAddressBits = (sizeof(struct IDTEntry)) * 256;
	sizeAndLowAddressBits += low_idt_address << 16;
	unsigned int idtr_composed[2];
	idtr_composed[0] = sizeAndLowAddressBits;
	idtr_composed[1] = high_idt_address;



	// Remap of the PIC, 

	// TODO: Do the load IDT with inline extended assembly
	//asm(
	//	"xchg bx, bx;");

	extern unsigned int remap_PIC();
	remap_PIC();


	extern unsigned int loadIDT();
	loadIDT(idtr_composed);









	asm(
		"mov eax, 0x0;"
		"cpuid;"
	);

	unsigned int ebx_value;
	unsigned int ecx_value;
	unsigned int edx_value;
	asm("" : "=ebx"(ebx_value));
	asm("" : "=ecx"(ecx_value));
	asm("" : "=edx"(edx_value));


	if (is_APIC_present() == true)
	{
		print_char('Y');
		print_char('E');
		print_char('S');
		print_string(APIC_DETECTED_STR);
	}
	else
	{
		print_char('N');
		print_char('O');

	}


	// Initialize the IDT



	unsigned volatile char * IVT_area = (unsigned volatile char*)0x0;
	unsigned int l = 1024; // IVT area size 0x0 - 0x3FF
	unsigned char clobber_value = 0xFF; // clobber value
	initialize_mem_region(IVT_area, l, clobber_value);

	//back2:
	//	goto back2;
		//asm(
		//	"xchg bx, bx;");
		//asm(
		//	"xchg bx, bx;");
	//unsigned int base = 10;
	//unsigned int pow = 10;
	//unsigned int result = power(base, pow);
	//unsigned int *result_ptr = (unsigned int*)0x20000;
	//*result_ptr = result;


	unsigned char * debug_info;
	debug_info = print_buffer;
	intToASCII(ebx_value, debug_info);

	for (int a = 9; a >= 0; a--) {

		print_char(debug_info[a]);
	}
	print_char(' ');
	intToASCII(ecx_value, debug_info);

	for (int a = 9; a >= 0; a--) {

		print_char(debug_info[a]);
	}
	print_char(' ');
	intToASCII(edx_value, debug_info);

	for (int a = 9; a >= 0; a--) {

		print_char(debug_info[a]);
	}
	print_char(' ');
	//asm(
	//	"xchg bx, bx;");
	printHexNibbles(edx_value);
	print_char(' ');
	//asm(
	//	"xchg bx, bx;");
	printASCIIbytes(edx_value);
	//asm(
	//	"xchg bx, bx;");



	//////////////////for (int i = 0; i < 50; i++)
	//////////////////{
	//////////////////	for (int j = 0; j < 81; i++)
	//////////////////	{
	//////////////////		print_char(i); // it automatically does the cast !!
	//////////////////	}

	//////////////////}

	print_char('5');
	print_char('C');
	print_char('D');
	print_char('E');
	print_char('9');
}

//

void print_string(char * str)
{
	//unsigned int length = sizeof(str);
	int iterator = 0;
	while (str[iterator] != '\0') {
		print_char(str[iterator]);
		iterator++;
	}

}


void print_char(unsigned char character)
{

	//for (int slow = 0; slow < 50000; slow++)
	//{
	//	int p = 0;
	//	p++;
	//}
	// CHAR then COLOR
	// Retrieve cursor position and prints character

	unsigned char letter = character;
	VGA_ptr = (unsigned volatile char*)0xB8000;
	VGA_position_offset = 0;
	VGA_position_offset += VGA_X;
	VGA_position_offset += (VGA_Y * 80); // learn add-shift multiplication
	VGA_position_offset *= 2;
	VGA_ptr += VGA_position_offset;
	//asm(
	//	"xchg bx, bx;");
	//asm(
	//	"xchg bx, bx;");
	*VGA_ptr = letter;
	*VGA_ptr++;
	*VGA_ptr = VGA_font_color;

	// add the modifier with firstline here

	tty_buffer[cons_buffer_offset] = letter;
	cons_buffer_offset++;
	tty_buffer[cons_buffer_offset] = VGA_font_color;
	cons_buffer_offset++;

	if (cons_buffer_offset > 8000)
	{

		//back:
		//	goto back;

		do
		{

		} while (true);
	}


	// Calculate the new cursor position
	calc_next_VGA_position();
	// save the character
	// get the global colour
	// save it in global position
	// move forward
}

void calc_next_VGA_position()
{
	unsigned int new_VGA_X = 0;
	unsigned int new_VGA_Y = 0;

	new_VGA_X = VGA_X + 1;
	new_VGA_Y = VGA_Y;

	if (new_VGA_X >= 80) // it should never be greater than 80, equal at most
	{
		//asm(
		//	"xchg bx, bx;");
		new_VGA_X = 0;
		new_VGA_Y = new_VGA_Y + 1;
		if (new_VGA_Y >= 25) // it should never be greater than 25, equal at most
		{
			//asm(
			//	"xchg bx, bx;");
			scroll();
			new_VGA_Y = 24;
		}
	}

	VGA_X = new_VGA_X;
	VGA_Y = new_VGA_Y;
}

void scroll()
{
	first_line++;
	int starting_offset = first_line * 2 * 80;
	int lines_24_long = 24 * 80 * 2;
	char * buffer_read_ptr = tty_buffer;
	volatile unsigned char *VGA_scroll_ptr = (volatile unsigned char*)0xB8000;
	for (int m = 0; m < lines_24_long; m++)
	{
		//asm(
		//	"xchg bx, bx;");

		*VGA_scroll_ptr = buffer_read_ptr[starting_offset + m];
		VGA_scroll_ptr++;

	}

	for (int cursor = 0; cursor < 80; cursor++)
	{
		volatile unsigned char *VGA_clear24_ptr = (volatile unsigned char*)0xB8000;
		int cursor_pos_line24 = lines_24_long + (cursor * 2);
		VGA_clear24_ptr += cursor_pos_line24;
		*VGA_clear24_ptr = 0x20; // space
		VGA_clear24_ptr++;
		*VGA_clear24_ptr = 0x07; //white-black
	}

	// Read 4000 - 160 (24 lines) bytes from buffer, starting in first_line * 2 * 80
	// write in VGA mapped IO from 0,0
	// clean line 25 with 0x07,0x20

}

void scrollUp()
{

}

void printHexNibbles(unsigned int hexValue)
{	// 4996 02D2
	// 1,234,567,890
	// 0100 1001 1001 0110 0000 0010 1101 0010
	// I can make the function in the correct order directly masking with 0xFF00_0000 and shifting left

	char reversed[8];
	unsigned char nibble = 0;
	for (unsigned int a = 0; a <= 7; a++)
	{
		nibble = hexValue & 0xF;
		nibble += 48; //offset in ASCII table where digits begin (0x30 or 48)
		if (nibble > 57)
		{
			nibble += 7;
		}
		// print_char(nibble);
		reversed[a] = nibble;
		hexValue = hexValue >> 4;
	}

	for (int b = 7; b >= 0; b--)
	{
		print_char(reversed[b]);
	}
}

void printASCIIbytes(unsigned int encodedASCII)
{
	// allocate local byte
	// mask the 8 LSB of asciiValue with 0xFF
	// print
	// shift right 8 bits
	// do this 4 times
	unsigned char ASCIIchar;
	for (unsigned int t = 0; t < 4; t++)
	{
		ASCIIchar = encodedASCII & 0xFF;
		print_char(ASCIIchar);
		encodedASCII = encodedASCII >> 8;
	}
}

void intToASCII(unsigned int integer, unsigned char * buffer)
{

	// Example: 1,970,169,159 1231384169 1818588270 (uint MAX value = 4,294,967,295 )
	unsigned int golden_number = 10;
	unsigned int divisor;
	unsigned char character = 0;
	for (int max_digits = 10; max_digits > 0; max_digits--)
	{
		divisor = power(golden_number, max_digits);
		character = integer / divisor;
		integer = integer % divisor;
		character += 0x30; // 48 in decimal, offset for numbers in ASCII

		buffer[max_digits - 1] = character;
	}
}

unsigned int power_aux(unsigned int w, unsigned int z)
{
	// Try to make this in one recursive function without power()
	if (z == 0) return 1;
	else
	{
		return power_aux(w, z - 1) * w; // this recursion is bugged, it will...
	}									// ... always elevate one more...
										// try to make 2 powers, odd and even, adding both
}

unsigned int power(unsigned int x, unsigned int y)
{
	// Try to make this in one recursive function without power_aux()
	// 
	unsigned int r = 0;
	r = power_aux(x, y - 1);
	//r = r / x;

	return r;

}

void initialize_mem_region(
	unsigned volatile char * start,
	unsigned int length,
	unsigned char value) {


	for (unsigned int i = 0; i < length; i++)
	{
		*start = value;
		*start++;
	}

}

void irq0_handler(void) {
	//asm(
	//	"xchg bx, bx;");
	//print_char('5');
	//print_char('0');
	asm(
		"mov eax, 0x20;"
		"out 0x20, al;");

}

void irq1_handler(void) {
	//asm(
	//	"xchg bx, bx;");
	unsigned int eax_value;
	asm(
		"push eax;"
		"in al, 0x60;"
		"" : "=eax"(eax_value));
	asm(
		"mov eax, 0x20;"
		"out 0x20, al;"
		"pop eax;");



	unsigned char toPrint = (unsigned char)eax_value;

	// create an array of key mapping

	if (keys_map[toPrint] != 0xFF)
	{
		//printHexNibble(keys_map[toPrint]);
		print_char(keys_map[toPrint]);
		//print_char(toPrintASCII);
	}



	//switch (toPrint)
	//{
	//case 0x12:
	//	toPrintASCII = 'E';
	//	break;
	//case 0x20:
	//	toPrintASCII = 'D';
	//	break;
	//case 0x16:
	//	toPrintASCII = 'U';
	//	break;
	//case 0x1E:
	//	toPrintASCII = 'A';
	//	break;
	//case 0x13:
	//	toPrintASCII = 'R';
	//	break;
	//case 0x18:
	//	toPrintASCII = 'O';
	//	break;
	//case 0x39:
	//	toPrintASCII = ' ';
	//	break;
	//case 0x1C:
	//{
	//	unsigned int toEndOfLine = 79 - VGA_X;
	//	for (unsigned short spaces = 0; spaces < toEndOfLine; spaces++)
	//	{
	//		print_char(' ');
	//	}
	//	break;
	//}


	//default:
	//	toPrintASCII = 0xFF;
	//	break;
	//}


	//unsigned int edx_value;
	//asm("" : "=ebx"(ebx_value));

}

void irq12_handler(void) {
	//asm(
	//	"xchg bx, bx;");
	//print_char('5');
	//print_char('0');
	print_char('R');
	asm(
		"mov eax, 0x20;"
		"out 0x20, al;");

}

void printHexNibble(unsigned char letter)
{
	char reversed[2];
	unsigned char nibble = 0;
	for (unsigned int a = 0; a <= 1; a++)
	{
		nibble = letter & 0xF;
		nibble += 48; //offset in ASCII table where digits begin (0x30 or 48)
		if (nibble > 57)
		{
			nibble += 7;
		}
		// print_char(nibble);
		reversed[a] = nibble;
		letter = letter >> 4;
	}

	for (int b = 1; b >= 0; b--)
	{
		print_char(reversed[b]);
	}

}
