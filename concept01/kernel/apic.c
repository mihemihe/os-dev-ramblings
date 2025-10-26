#include <stdbool.h>
#include "apic.h"

bool is_APIC_present() {
	asm(
		"mov eax, 0x1;"
		"cpuid;"
	);
	unsigned int edx;
	asm("" : "=edx"(edx));
	bool result;
	result = edx & 0x200; // bit 9 
	return result;
}