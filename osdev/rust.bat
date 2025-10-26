nasm -f bin D:\miheOS\images\rust.asm -o D:\miheOS\images\rust.bin
start "" "C:\Program Files\qemu\qemu-system-x86_64.exe" d:\miheOS\images\rust.bin


REM dd if=image-0.0.4.bin of=floppya.img
REM copy the file bin to the dd folder
REM execute the command dd
REM paste in myboot folder of bochs
REM execute the debug
REM BIOS INT BEAUTIFUL LAYOUT http://vitaly_filatov.tripod.com/ng/asm/asm_001.html
REM https://github.com/klange/toaruos