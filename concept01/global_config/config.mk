#-------------------------------------------------------------------------------
# FILE:			config.mk
# AUTHOR:		Eduardo Martin (mihe)
# DESCRIPTION:	
# DETAILS:		
#				
#				Using 'expansion assignment' := in most of the cases
#				
#				
# LICENSE:		No license yet
#------------------------------------------------------------------------------

#------------------------------------------------------------------------------
#							DIRECTORIES
#------------------------------------------------------------------------------

BUILD_ROOT_FOLDER		:= $(PROJECT_FOLDER)/build
BOOT_FLD				:= $(PROJECT_FOLDER)/bootloader
KERNEL_FLD				:= $(PROJECT_FOLDER)/kernel
BUILD_KERNEL_FLD		:= $(PROJECT_FOLDER)/build/kernel
ARTIFACTS_FLD			:= $(BUILD_ROOT_FOLDER)/_artifacts

#------------------------------------------------------------------------------
#							TOOLKIT
#------------------------------------------------------------------------------

# Target for compiling using the cross-compiler
TARGET					:= i686-elf

# Which compiler? <REVIEW THE FLAGS>
CC						:= $(TARGET)-gcc


# Which pre-processor? <REVIEW THIS AND THE FLAGS>

CPP						:= $(TARGET)-cpp


# Which assembler

AS						:= nasm

#which likner

LD						:= $(TARGET)-ld

#which readelf

RE						:= $(TARGET)-readelf

#which objdump

OD						:= $(TARGET)-objdump







BLUE		:= \033[1;34m
YELLOW		:= \033[1;33m
NORMAL		:= \033[0m

