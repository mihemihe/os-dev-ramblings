#include <stdint.h>


#define JUST_NUMBER 5555
#define JUST_NUMBER2 6666
#define JUST_NUMBER3 7777
#define JUST_NUMBER4 8888
#define JUST_NUMBER5 9999

int morebss;



int greater(int first, int second);

void _start()
{
	morebss = 10;
	int pp;
	int a = 5;
	int b = 17;
	int c;
	char str[] = "123456789123456789";
	char str2[4] = "abcd";
	char * str3;
	str3 = "999999999999999999999999999999999999999999999999999999999";
	a = JUST_NUMBER;
	
	
	c = a + b;
	c--;
	a = JUST_NUMBER2;
	a--;
	str3--;
	str2[3] = 'a';
	str[2] = 'B';
	
	int d;
	d = greater(4, 5);
	d = greater(a, b);
	
	if(str2[3] > 5)
	{
		return;
	}
	
	if(str[3] > 5)
	{
		pp = 234;
		return;
	}
	
	morebss = 55;
	
	if (morebss<23)
	{
		return;
	}
	asm(		
		"mov edx, 0x0;"
	    "mov dl, 5;"
        "mov ah,20");
		
	int deef;
	deef = JUST_NUMBER5;
	deef--;
	if(deef > 55)
	{
		deef++;
		return;
	}
	
		
	return;
}

int greater(int first, int second)
{
	if(first > second)
	{
		return first;
	}
	else
	{
		return second;
	}		
}