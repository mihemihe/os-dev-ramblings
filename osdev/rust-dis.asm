00000000  31C0              xor ax,ax
00000002  8ED8              mov ds,ax
00000004  8EC0              mov es,ax
00000006  8ED0              mov ss,ax
00000008  8EE0              mov fs,ax
0000000A  8EE8              mov gs,ax
0000000C  FC                cld
0000000D  BC0002            mov sp,0x200
00000010  8D363C7C          lea si,[0x7c3c]
00000014  E80B00            call 0x22
00000017  E492              in al,0x92
00000019  0C02              or al,0x2
0000001B  E692              out 0x92,al
0000001D  FA                cli
0000001E  1E                push ds
0000001F  06                push es
00000020  EB1A              jmp short 0x3c
00000022  E80A00            call 0x2f
00000025  B40E              mov ah,0xe
00000027  B013              mov al,0x13
00000029  CD10              int 0x10
0000002B  B010              mov al,0x10
0000002D  CD10              int 0x10
0000002F  FC                cld
00000030  AC                lodsb
00000031  08C0              or al,al
00000033  7406              jz 0x3b
00000035  B40E              mov ah,0xe
00000037  CD10              int 0x10
00000039  EBF5              jmp short 0x30
0000003B  C3                ret
0000003C  41                inc cx
0000003D  42                inc dx
0000003E  43                inc bx
0000003F  004142            add [bx+di+0x42],al
00000042  43                inc bx
00000043  44                inc sp
00000044  45                inc bp
00000045  46                inc si
00000046  47                inc di
00000047  48                dec ax
00000048  49                dec cx
00000049  4A                dec dx
0000004A  4B                dec bx
0000004B  00                db 0x00
