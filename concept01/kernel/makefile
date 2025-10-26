#-------------------------------------------------------------------------------
# FILE:			makefile
# AUTHOR:		Eduardo Martin (mihe)
# DESCRIPTION:	Makefile for the Kernel
# DETAILS:		
#				
#				
#				
#				
# LICENSE:		No license yet
#		 __  ___  _______ .______      .__   __.  _______  __      
#		|  |/  / |   ____||   _  \     |  \ |  | |   ____||  |     
#		|  '  /  |  |__   |  |_)  |    |   \|  | |  |__   |  |     
#		|    <   |   __|  |      /     |  . `  | |   __|  |  |     
#		|  .  \  |  |____ |  |\  \----.|  |\   | |  |____ |  `----.
#		|__|\__\ |_______|| _| `._____||__| \__| |_______||_______|
#                                                           
#------------------------------------------------------------------------------

.DEFAULT_GOAL := all

#------------------------------------------------------------------------------
#							DIRECTORIES, FILES AND INCLUDES
#------------------------------------------------------------------------------
PROJECT_FOLDER			:= ..
include 				$(PROJECT_FOLDER)/global_config/config.mk
TARGET_KERNEL_FOLDER		:= $(BUILD_ROOT_FOLDER)/kernel
CCFLAGS						:= -m32 -std=gnu99 -ffreestanding -O0 -Wall -Wextra -masm=intel -g
CCFLAGSOPT					:= -m32 -std=gnu99 -ffreestanding -O2 -Wall -Wextra -masm=intel -g
#CCFLAGS					:= -m32 -std=gnu99 -ffreestanding -O0 -Wall -Wextra -masm=intel -v (VERBOSE STUFF)


.PHONY : all

all: clean mkdir kernel.o kernel-O3.o int.o

clean:
	
	@echo
	@echo "$(BLUE)[kernel]		Cleaning old files and folders in $(TARGET_KERNEL_FOLDER) $(NORMAL)"
	rm -r -f $(TARGET_KERNEL_FOLDER)
	
	
mkdir:
	@echo
	@echo "$(BLUE)[kernel]		Creating folder $(TARGET_KERNEL_FOLDER)$(NORMAL)"
	mkdir -p $(TARGET_KERNEL_FOLDER)
	@echo "$(BLUE)[kernel]		Creating folder $(ARTIFACTS_FLD)/_kernel$(NORMAL)"
	mkdir -p $(ARTIFACTS_FLD)/_kernel
	
kernel.o:
	@echo
	@echo "$(BLUE)[kernel]		CHANGE!!!Assembling file stage1.bin$(NORMAL)"
	$(CC) -c apic.c -o $(TARGET_KERNEL_FOLDER)/apic.o $(CCFLAGS)
	$(CC) -c kernel.c -o $(TARGET_KERNEL_FOLDER)/kernel.o $(CCFLAGS)
	
	
kernel-O3.o:
	@echo
	@echo "$(BLUE)[kernel]		CHANGE!!!!Assembling file stage1.bin (O3 optimizations)$(NORMAL)"
	$(CC) -c kernel.c -o $(TARGET_KERNEL_FOLDER)/kernel-O3.o $(CCFLAGSOPT)
	
int.o:
	@echo
	@echo "$(BLUE)[kernel]	!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!	Preparing int.o from int.s $(NORMAL)"
	$(AS) -f elf32 int.s -o $(TARGET_KERNEL_FOLDER)/int.o
	@echo
