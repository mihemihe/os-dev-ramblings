@echo off
nasm -f bin D:\miheOS\images\playground.asm -o D:\miheOS\images\playground.bin
>playground-dis.asm (
ndisasm D:\miheOS\images\playground.bin
)

xcopy D:\miheOS\images\playground.bin C:\Users\eduardo.martin\Downloads\dd-0.6beta3\floppy.bin /Y


C:\Users\eduardo.martin\Downloads\dd-0.6beta3\dd if=C:\Users\eduardo.martin\Downloads\dd-0.6beta3\floppy.bin of=C:\Users\eduardo.martin\Downloads\dd-0.6beta3\floppya.img
xcopy C:\Users\eduardo.martin\Downloads\dd-0.6beta3\floppya.img "C:\Program Files (x86)\Bochs-2.6.9\myboot\" /Y
REM call "C:\Program Files (x86)\Bochs-2.6.9\myboot\debug.bat"
REM start "" "C:\Program Files\qemu\qemu-system-x86_64.exe" d:\miheOS\images\rust.bin


REM dd if=image-0.0.4.bin of=floppya.img
REM copy the file bin to the dd folder
REM execute the command dd
REM paste in myboot folder of bochs
REM execute the debug
REM BIOS INT BEAUTIFUL LAYOUT http://vitaly_filatov.tripod.com/ng/asm/asm_001.html
REM https://github.com/klange/toaruos