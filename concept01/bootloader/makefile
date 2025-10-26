#-------------------------------------------------------------------------------
# FILE:			makefile
# AUTHOR:		Eduardo Martin (mihe)
# DESCRIPTION:	MAkefile for the bootloader
# DETAILS:		
#				
#				
#				
#				
# LICENSE:		No license yet
#		.______     ______     ______   .___________. __        ______        ___       _______   _______ .______      
#		|   _  \   /  __  \   /  __  \  |           ||  |      /  __  \      /   \     |       \ |   ____||   _  \     
#		|  |_)  | |  |  |  | |  |  |  | `---|  |----`|  |     |  |  |  |    /  ^  \    |  .--.  ||  |__   |  |_)  |    
#		|   _  <  |  |  |  | |  |  |  |     |  |     |  |     |  |  |  |   /  /_\  \   |  |  |  ||   __|  |      /     
#		|  |_)  | |  `--'  | |  `--'  |     |  |     |  `----.|  `--'  |  /  _____  \  |  '--'  ||  |____ |  |\  \----.
#		|______/   \______/   \______/      |__|     |_______| \______/  /__/     \__\ |_______/ |_______|| _| `._____|
#                                                                                                               
#------------------------------------------------------------------------------
	# move the build folder to the root makefile if everything works.
.DEFAULT_GOAL := all

#------------------------------------------------------------------------------
#							DIRECTORIES, FILES AND INCLUDES
#------------------------------------------------------------------------------
PROJECT_FOLDER			:= ..
include 				$(PROJECT_FOLDER)/global_config/config.mk
TARGET_BOOT_FOLDER		:= $(BUILD_ROOT_FOLDER)/bootloader
AS_FLAGS				:= -f bin


.PHONY : all

all: clean mkdir stage1.bin

clean:
	@echo
	@echo "$(BLUE)[bootloader]		Cleaning old files and folders $(TARGET_BOOT_FOLDER) $(NORMAL)"	
	rm -r -f $(TARGET_BOOT_FOLDER)
	
	
mkdir:
	@echo
	@echo "$(BLUE)[bootloader]		Creating folder $(TARGET_BOOT_FOLDER)$(NORMAL)" 
	mkdir -p $(TARGET_BOOT_FOLDER)


	
stage1.bin:
	@echo
	@echo "$(BLUE)[bootloader]		Assembling file stage1.bin$(NORMAL)"
	$(AS) $(ASFLAGS) stage1.asm -o $(TARGET_BOOT_FOLDER)/stage1.bin