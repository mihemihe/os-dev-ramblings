#-------------------------------------------------------------------------------
# FILE:			makefile
# AUTHOR:		Eduardo Martin (mihe)
# DESCRIPTION:	Makefile for the entire project
# DETAILS:		
#				
#				
#				
#				
# LICENSE:		No license yet
#
#    .______    __    __   __   __       _______  
#    |   _  \  |  |  |  | |  | |  |     |       \ 
#    |  |_)  | |  |  |  | |  | |  |     |  .--.  |
#    |   _  <  |  |  |  | |  | |  |     |  |  |  |
#    |  |_)  | |  `--'  | |  | |  `----.|  '--'  |
#    |______/   \______/  |__| |_______||_______/ 
#                                                 
#  * Using STAR WARS ASCII FONT FOR CLARITY                                                       
#------------------------------------------------------------------------------

#------------------------------------------------------------------------------
#							DIRECTORIES, FILES AND INCLUDES
#------------------------------------------------------------------------------
PROJECT_FOLDER			:= .
include 				$(PROJECT_FOLDER)/global_config/config.mk
#TARGET_BOOT_FOLDER		:= $(BUILD_ROOT_FOLDER)/kernel
#CCFLAGS					:= -m32 -std=gnu99 -ffreestanding -O0 -Wall -Wextra -masm=intel
#CCFLAGS					:= -m32 -std=gnu99 -ffreestanding -O0 -Wall -Wextra -masm=intel -v (VERBOSE STUFF)  -Ttext=0x00000500


.PHONY : all

default: clean mkdir kernel boot link_concat

all: clean mkdir kernel boot link_concat

clean: 
	reset
	@echo
	@echo "$(BLUE)[build]			Cleaning entire project... Bye, bye $(BUILD_ROOT_FOLDER) folder$(NORMAL)"
	@rm -rf $(BUILD_ROOT_FOLDER)		
	@echo
	
	
mkdir:
	@echo
	@echo "$(BLUE)[build]			Creating folder $(ARTIFACTS_FLD)$(NORMAL)"
	@mkdir -p $(ARTIFACTS_FLD)

kernel:
	@$(MAKE) --quiet --no-print-directory -B --directory=$(KERNEL_FLD) all
	@echo

boot:
	@$(MAKE) --quiet --no-print-directory -B --directory=$(BOOT_FLD) all
	@echo
	
link_concat:	
	@echo "$(BLUE)[linker]		Linking files ...$(NORMAL)"
	$(LD) -o ./build/kernel/kernel.elf ./build/kernel/kernel.o ./build/kernel/int.o ./build/kernel/apic.o -nostdlib -m elf_i386 -L /root/opt/CROSS/lib/gcc/i686-elf/8.2.0/ -lgcc -Ttext=0x00010000 -e _start
	@echo
	@echo "$(BLUE)[linker]		Linking files optimized ...$(NORMAL)"
	$(LD) -o ./build/kernel/kernel-O3.elf ./build/kernel/kernel-O3.o ./build/kernel/int.o ./build/kernel/apic.o -nostdlib -m elf_i386 -L /root/opt/CROSS/lib/gcc/i686-elf/8.2.0/ -lgcc -Ttext=0x00010000 -e _start
	@echo
	@echo "$(BLUE)[cat]			Concatenating bootloader + kernel ELF ...$(NORMAL)"
	@cat ./build/bootloader/stage1.bin ./build/kernel/kernel.elf > ./build/kernel_core.img
	@echo
	@echo "$(BLUE)[cat]			Concatenating bootloader + kernel ELF optimized ...$(NORMAL)"
	@cat ./build/bootloader/stage1.bin ./build/kernel/kernel-O3.elf > ./build/kernel_core-O3.img
	@echo
	@echo "$(BLUE)[dd]			Creating empty disk, 2880 sectors of 512 bytes, 1,44 MB ...$(NORMAL)"
	@dd if=/dev/zero bs=512 count=2880 > ./build/kernel.img 
	@echo
	@echo "$(BLUE)[dd]			Creating empty disk for optimized, 2880 sectors of 512 bytes, 1,44 MB ...$(NORMAL)"
	@dd if=/dev/zero bs=512 count=2880 > ./build/kernel-O3.img 
	@echo
	@echo "$(BLUE)[dd]			Injecting concatenated files on empty floppy...$(NORMAL)"
	@dd conv=notrunc if=./build/kernel_core.img of=./build/kernel.img 
	@echo
	@echo "$(BLUE)[dd]			Injecting concatenated optimized files on empty floppy...$(NORMAL)"
	@dd conv=notrunc if=./build/kernel_core-O3.img of=./build/kernel-O3.img 
	@echo
	@echo "$(BLUE)[readelf]		Dumping ELF metadata on $(ARTIFACTS_FLD)/_kernel/read_all_kernel_elf.txt $(NORMAL)"
	@$(RE) ./build/kernel/kernel.elf -all > $(ARTIFACTS_FLD)/_kernel/read_all_kernel_elf.txt
	@echo
	@echo "$(BLUE)[readelf]		Dumping optimized ELF metadata on $(ARTIFACTS_FLD)/_kernel/read_all_kernel_elf_opt.txt $(NORMAL)"
	@$(RE) ./build/kernel/kernel-O3.elf -all > $(ARTIFACTS_FLD)/_kernel/read_all_kernel_elf_opt.txt
	@echo
	@echo "$(BLUE)[objdump]		Dumping assembly code $(ARTIFACTS_FLD)/_kernel/kernel_asm_dump.txt $(NORMAL)"
	@$(OD) -D -M intel ./build/kernel/kernel.elf --source > $(ARTIFACTS_FLD)/_kernel/kernel_asm_dump.txt
	@echo
	@echo "$(BLUE)[objdump]		Dumping assembly OPTIMIZED code $(ARTIFACTS_FLD)/_kernel/kernel_asm_dump_opt.txt $(NORMAL)"
	@$(OD) -D  -M intel ./build/kernel/kernel-O3.elf --source > $(ARTIFACTS_FLD)/_kernel/kernel_asm_dump_opt.txt
	@echo
	

	




