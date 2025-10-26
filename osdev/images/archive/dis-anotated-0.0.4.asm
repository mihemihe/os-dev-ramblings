00000000  EB4C              jmp short 0x4e
00000002  60                pusha
00000003  8A07              mov al,[bx]
00000005  3C00              cmp al,0x0
00000007  7409              jz 0x12
00000009  B40E              mov ah,0xe
0000000B  CD10              int 0x10
0000000D  83C301            add bx,byte +0x1
00000010  EBF1              jmp short 0x3
00000012  61                popa
00000013  C3                ret
00000014  60                pusha
00000015  B40E              mov ah,0xe
00000017  B00A              mov al,0xa
00000019  CD10              int 0x10
0000001B  B00D              mov al,0xd
0000001D  CD10              int 0x10
0000001F  61                popa
00000020  C3                ret

00000021  60                pusha
00000022  B90000            mov cx,0x0

00000025  83F904            cmp cx,byte +0x4
00000028  741C              jz 0x46

0000002A  89D0              mov ax,dx
0000002C  83E00F            and ax,byte +0xf ; first character is 0x000E
0000002F  0430              add al,0x30 ; 0x000E + 0x30 = 0x3E (> symbol in ASCII table)
00000031  3C39              cmp al,0x39 ; is 0x3E NOT greater (smaller) than 0x39? , false ... dont jump and add 7
00000033  7E02              jng 0x37
00000035  0407              add al,0x7 ; al -> 0x3E becomes 0x45, which is = E in ASCII table

00000037  BB8D00            mov bx,0x8d ; 88 + 5 , 88 is where HEX_OUT is
0000003A  29CB              sub bx,cx ; MAL !! es 01234 CX is 0 , 1 , 2 , 3 , 4on each loop, so bx is 0x8d, 0x8c, 0x8b, 0x8a ....
0000003C  8807              mov [bx],al ; HOW MANY BITS?? moves 0x45 (E in ASCII) to first slot (0x89) 0x0045 - bx0000 0000 0100 0101
0000003E  C1CA04            ror dx,byte 0x4 ; rotate right DX, 16 bits, 4 hex characters 0x0045 - bx 0101 0000 0000 0100
00000041  83C101            add cx,byte +0x1 ; counter++
00000044  EBDF              jmp short 0x25

00000046  BB8800            mov bx,0x88
00000049  E8B6FF            call 0x2
0000004C  61                popa
0000004D  C3                ret

0000004E  BB8200            mov bx,0x82  ; location of HELLO
00000051  E8AEFF            call 0x2
00000054  E8BDFF            call 0x14
00000057  E8A8FF            call 0x2
0000005A  E8B7FF            call 0x14
0000005D  E8A2FF            call 0x2
00000060  E8B1FF            call 0x14
00000063  E89CFF            call 0x2
00000066  E899FF            call 0x2
00000069  E8A8FF            call 0x14
0000006C  E893FF            call 0x2
0000006F  E8A2FF            call 0x14
00000072  E88DFF            call 0x2
00000075  E89CFF            call 0x14
00000078  BAFE12            mov dx,0x12fe
0000007B  E8A3FF            call 0x21
0000007E  B40E              mov ah,0xe
00000080  EBFE              jmp short 0x80

DATA BELOW
00000082  41                inc cx
00000083  42                inc dx
00000084  43                inc bx
00000085  44                inc sp
00000086  0000              add [bx+si],al
00000088  307830            xor [bx+si+0x30],bh
0000008B  3030              xor [bx+si],dh
0000008D  3000              xor [bx+si],al
0000008F  0000              add [bx+si],al
00000091  0000              add [bx+si],al
00000093  0000              add [bx+si],al
00000095  0000              add [bx+si],al
00000097  0000              add [bx+si],al
00000099  0000              add [bx+si],al
0000009B  0000              add [bx+si],al
0000009D  0000              add [bx+si],al
0000009F  0000              add [bx+si],al
000000A1  0000              add [bx+si],al
000000A3  0000              add [bx+si],al
000000A5  0000              add [bx+si],al
000000A7  0000              add [bx+si],al
000000A9  0000              add [bx+si],al
000000AB  0000              add [bx+si],al
000000AD  0000              add [bx+si],al
000000AF  0000              add [bx+si],al
000000B1  0000              add [bx+si],al
000000B3  0000              add [bx+si],al
000000B5  0000              add [bx+si],al
000000B7  0000              add [bx+si],al
000000B9  0000              add [bx+si],al
000000BB  0000              add [bx+si],al
000000BD  0000              add [bx+si],al
000000BF  0000              add [bx+si],al
000000C1  0000              add [bx+si],al
000000C3  0000              add [bx+si],al
000000C5  0000              add [bx+si],al
000000C7  0000              add [bx+si],al
000000C9  0000              add [bx+si],al
000000CB  0000              add [bx+si],al
000000CD  0000              add [bx+si],al
000000CF  0000              add [bx+si],al
000000D1  0000              add [bx+si],al
000000D3  0000              add [bx+si],al
000000D5  0000              add [bx+si],al
000000D7  0000              add [bx+si],al
000000D9  0000              add [bx+si],al
000000DB  0000              add [bx+si],al
000000DD  0000              add [bx+si],al
000000DF  0000              add [bx+si],al
000000E1  0000              add [bx+si],al
000000E3  0000              add [bx+si],al
000000E5  0000              add [bx+si],al
000000E7  0000              add [bx+si],al
000000E9  0000              add [bx+si],al
000000EB  0000              add [bx+si],al
000000ED  0000              add [bx+si],al
000000EF  0000              add [bx+si],al
000000F1  0000              add [bx+si],al
000000F3  0000              add [bx+si],al
000000F5  0000              add [bx+si],al
000000F7  0000              add [bx+si],al
000000F9  0000              add [bx+si],al
000000FB  0000              add [bx+si],al
000000FD  0000              add [bx+si],al
000000FF  0000              add [bx+si],al
00000101  0000              add [bx+si],al
00000103  0000              add [bx+si],al
00000105  0000              add [bx+si],al
00000107  0000              add [bx+si],al
00000109  0000              add [bx+si],al
0000010B  0000              add [bx+si],al
0000010D  0000              add [bx+si],al
0000010F  0000              add [bx+si],al
00000111  0000              add [bx+si],al
00000113  0000              add [bx+si],al
00000115  0000              add [bx+si],al
00000117  0000              add [bx+si],al
00000119  0000              add [bx+si],al
0000011B  0000              add [bx+si],al
0000011D  0000              add [bx+si],al
0000011F  0000              add [bx+si],al
00000121  0000              add [bx+si],al
00000123  0000              add [bx+si],al
00000125  0000              add [bx+si],al
00000127  0000              add [bx+si],al
00000129  0000              add [bx+si],al
0000012B  0000              add [bx+si],al
0000012D  0000              add [bx+si],al
0000012F  0000              add [bx+si],al
00000131  0000              add [bx+si],al
00000133  0000              add [bx+si],al
00000135  0000              add [bx+si],al
00000137  0000              add [bx+si],al
00000139  0000              add [bx+si],al
0000013B  0000              add [bx+si],al
0000013D  0000              add [bx+si],al
0000013F  0000              add [bx+si],al
00000141  0000              add [bx+si],al
00000143  0000              add [bx+si],al
00000145  0000              add [bx+si],al
00000147  0000              add [bx+si],al
00000149  0000              add [bx+si],al
0000014B  0000              add [bx+si],al
0000014D  0000              add [bx+si],al
0000014F  0000              add [bx+si],al
00000151  0000              add [bx+si],al
00000153  0000              add [bx+si],al
00000155  0000              add [bx+si],al
00000157  0000              add [bx+si],al
00000159  0000              add [bx+si],al
0000015B  0000              add [bx+si],al
0000015D  0000              add [bx+si],al
0000015F  0000              add [bx+si],al
00000161  0000              add [bx+si],al
00000163  0000              add [bx+si],al
00000165  0000              add [bx+si],al
00000167  0000              add [bx+si],al
00000169  0000              add [bx+si],al
0000016B  0000              add [bx+si],al
0000016D  0000              add [bx+si],al
0000016F  0000              add [bx+si],al
00000171  0000              add [bx+si],al
00000173  0000              add [bx+si],al
00000175  0000              add [bx+si],al
00000177  0000              add [bx+si],al
00000179  0000              add [bx+si],al
0000017B  0000              add [bx+si],al
0000017D  0000              add [bx+si],al
0000017F  0000              add [bx+si],al
00000181  0000              add [bx+si],al
00000183  0000              add [bx+si],al
00000185  0000              add [bx+si],al
00000187  0000              add [bx+si],al
00000189  0000              add [bx+si],al
0000018B  0000              add [bx+si],al
0000018D  0000              add [bx+si],al
0000018F  0000              add [bx+si],al
00000191  0000              add [bx+si],al
00000193  0000              add [bx+si],al
00000195  0000              add [bx+si],al
00000197  0000              add [bx+si],al
00000199  0000              add [bx+si],al
0000019B  0000              add [bx+si],al
0000019D  0000              add [bx+si],al
0000019F  0000              add [bx+si],al
000001A1  0000              add [bx+si],al
000001A3  0000              add [bx+si],al
000001A5  0000              add [bx+si],al
000001A7  0000              add [bx+si],al
000001A9  0000              add [bx+si],al
000001AB  0000              add [bx+si],al
000001AD  0000              add [bx+si],al
000001AF  0000              add [bx+si],al
000001B1  0000              add [bx+si],al
000001B3  0000              add [bx+si],al
000001B5  0000              add [bx+si],al
000001B7  0000              add [bx+si],al
000001B9  0000              add [bx+si],al
000001BB  0000              add [bx+si],al
000001BD  0000              add [bx+si],al
000001BF  0000              add [bx+si],al
000001C1  0000              add [bx+si],al
000001C3  0000              add [bx+si],al
000001C5  0000              add [bx+si],al
000001C7  0000              add [bx+si],al
000001C9  0000              add [bx+si],al
000001CB  0000              add [bx+si],al
000001CD  0000              add [bx+si],al
000001CF  0000              add [bx+si],al
000001D1  0000              add [bx+si],al
000001D3  0000              add [bx+si],al
000001D5  0000              add [bx+si],al
000001D7  0000              add [bx+si],al
000001D9  0000              add [bx+si],al
000001DB  0000              add [bx+si],al
000001DD  0000              add [bx+si],al
000001DF  0000              add [bx+si],al
000001E1  0000              add [bx+si],al
000001E3  0000              add [bx+si],al
000001E5  0000              add [bx+si],al
000001E7  0000              add [bx+si],al
000001E9  0000              add [bx+si],al
000001EB  0000              add [bx+si],al
000001ED  0000              add [bx+si],al
000001EF  0000              add [bx+si],al
000001F1  0000              add [bx+si],al
000001F3  0000              add [bx+si],al
000001F5  0000              add [bx+si],al
000001F7  0000              add [bx+si],al
000001F9  0000              add [bx+si],al
000001FB  0000              add [bx+si],al
000001FD  0055AA            add [di-0x56],dl
