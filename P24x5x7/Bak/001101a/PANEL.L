asm800 version 2.4
Tue Oct 31 23:33:47 2000        panel
LOC      OBJ              LINE# --- SOURCE ---
                              1 ; ------------------------
                              2 ; LED PANEL 24x5*7 Project
                              3 ; ------------------------
                              4 ; Date: Oct 23,2000 Rev.A
                              5 
00000000                      6 	ORG	0000h
                              7 
                              8 ; Hardware addresses:
                              9 ; 0000h..7FFFh - Program memory
                             10 ; 8000h..FFFFh - RAM
                             11 
                             12 ; Ports:
                             13 
                             14 ; Constants:
     0000000000000000ffff    15 _Stack	EQU	0FFFFh
                             16 
00000000 c3Wwww              17 	JP	Start
                             18 
00000003                     19 Start:
00000003 31ffff              20 	LD	SP,_Stack
00000006 00                  21 	NOP
00000007 f3                  22 	DI
00000008 76                  23 	HALT
                             24 
                             25 ;--------------------------------------------------------------------
00000009                     26 CharTable:
00000009 00                  27 	DB	00h
0000000a 01                  28 	DB	01h
0000000b 02                  29 	DB	02h
0000000c 03                  30 	DB	03h
0000000d 04                  31 	DB	04h
0000000e 05                  32 	DB	05h
0000000f 06                  33 	DB	06h
00000010 06                  34 	DB	06h
00000011 06                  35 	DB	06h
00000012 06                  36 	DB	06h
00000013 06                  37 	DB	06h
00000014 06                  38 	DB	06h
00000015 06                  39 	DB	06h
00000016 06                  40 	DB	06h
00000017 06                  41 	DB	06h
                             42 
                             43 
                             44 	END
