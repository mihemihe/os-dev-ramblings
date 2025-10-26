00000000  87DB              xchg bx,bx
00000002  EA257C0000        jmp 0x0:0x7c25
00000007  0000              add [bx+si],al
00000009  0000              add [bx+si],al
0000000B  0000              add [bx+si],al
0000000D  0000              add [bx+si],al
0000000F  FF                db 0xff
00000010  FF00              inc word [bx+si]
00000012  0000              add [bx+si],al
00000014  9ACF00FFFF        call 0xffff:0xcf
00000019  0000              add [bx+si],al
0000001B  0092CF00          add [bp+si+0xcf],dl
0000001F  1800              sbb [bx+si],al
00000021  07                pop es
00000022  7C00              jl 0x24
00000024  00                db 0x00
