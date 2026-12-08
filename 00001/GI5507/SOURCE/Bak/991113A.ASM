	ORG	0000h
	DW	L157E	; IRQ0
	DW	L1279	; IRQ1
	DW	L111C	; IRQ2
	DW	L111C	; IRQ3
	DW	L159F	; IRQ4
	DW	L1290	; IRQ5
Start:
c   1  8F       DI 
d   2  B0 00    CLR  R00 
; Register F8 (write only) external addressing configuration
; (configure P04..P07 as for A12..A15
; P10..P17 as AD0..AD7
; P00..P07 as A8..A11
; set INTERNAL stack
f   3  E6 F8 D7 LD   RF8,#D7 
12   3  E6 F6 35 LD   RF6,#35 ; port 2 mode register
; Register F7 - Port 3 Mode register
; P33-input, P34=output
15   3  E6 F7 01 LD   RF7,#01	; port 3 mode register
18   3  E6 FF F0 LD   RFF,#F0	; stack pointer low byte
1b   3  E6 FE FF LD   RFE,#FF 	; stack pointer high byte
1e   3  E6 F9 09 LD   RF9,#09	; interrupt priority register
21   2  B0 FB    CLR  RFB 	; interrupt mask register
23   1  9F       EI 
24   1  8F       DI 
25   3  46 FB 20 OR   RFB,#20 
28   2  31 00    SRP  #00 
2a   2  EC 80    LD   r0E,#80 
2c   2  FC 00    LD   r0F,#00 
2e   2  8C 10    LD   r08,#10 
30   2  92 8E    LDE  r0E,@rr08 
32   2  5C 10    LD   r05,#10 
34   2  B1 E5    CLR  @RE5 
36   1  5E       INC  r05 
37   2  DB FB    JR  PL,relFB  ; 0034 
39   2  31 20    SRP  #20 
3b   2  B0 03    CLR  R03 
3d   3  46 39 01 OR   R39,#01 
40   2  5C DD    LD   r05,#DD 
42   3  D6 17 3B CALL L173B 
45   3  46 33 08 OR   R33,#08 
48   3  E6 56 14 LD   R56,#14 
4b   3  E6 57 D6 LD   R57,#D6 
4e   3  E6 1C 19 LD   R1C,#19 
51   3  E6 1D 9B LD   R1D,#9B 
54   3  E6 FA 20 LD   RFA,#20 
57   3  D6 1F 79 CALL 1F79 
5a   3  46 58 80 OR   R58,#80 
5d   2  0C 40    LD   r00,#40 
5f   2  1C 0F    LD   r01,#0F 
61   2  82 20    LDE  r02,@rr00 
63   2  29 65    LD  R65,r02 
65   2  B0 66    CLR  R66 
67   2  1C 57    LD   r01,#57 
69   2  82 20    LDE  r02,@rr00 
6b   3  76 E2 80 TM   RE2,#80 
6e   2  6B 03    JR  Z,rel03  ; 0073 
70   3  46 66 10 OR   R66,#10 
73   2  08 02    LD  r00,R02 
75   3  76 E0 20 TM   RE0,#20 
78   2  6B 03    JR  Z,rel03  ; 007D 
7a   3  46 66 02 OR   R66,#02 
7d   3  56 E0 05 AND  RE0,#05 
80   3  A6 E0 00 CP  RE0,#00 
83   2  EB 03    JR  NZ,rel03  ; 0088 
85   3  46 66 08 OR   R66,#08 
88   3  A6 E0 01 CP  RE0,#01 
8b   2  EB 03    JR  NZ,rel03  ; 0090 
8d   3  46 66 01 OR   R66,#01 
90   3  A6 E0 04 CP  RE0,#04 
93   2  EB 03    JR  NZ,rel03  ; 0098 
95   3  46 66 04 OR   R66,#04 
98   3  A6 E0 05 CP  RE0,#05 
9b   2  EB 11    JR  NZ,rel11  ; 00AE 
9d   3  E6 02 FF LD   R02,#FF 
a0   3  E6 F8 9E LD   RF8,#9E 
+a3   3  E6 F6 00 LD   RF6,#00 ; port 2 mode register
a6   3  E6 F7 00 LD   RF7,#00 
a9   3  E6 F1 00 LD   RF1,#00 ; timer mode
ac   1  FF       NOP 
ad   1  6F       STOP 
L00ae:   3  E6 F6 10 LD   RF6,#10 ; port 2 mode register
b1   3  76 65 02 TM   R65,#02 
b4   2  EB 08    JR  NZ,rel08  ; 00BE 
b6   3  D6 1B 29 CALL 1B29 
b9   3  E6 3B 03 LD   R3B,#03 
bc   2  8B 0C    JR  ,rel0C  ; 00CA 
L00be:   3  D6 1F 2A CALL L1F2A 
c1   3  E6 3D 99 LD   R3D,#99 
c4   3  D6 1F 06 CALL 1F06 
c7   3  D6 1F B4 CALL 1FB4 
ca   3  E6 16 E1 LD   R16,#E1 
cd   2  0C 81    LD   r00,#81 
cf   2  09 5C    LD  R5C,r00 
d1   2  09 5D    LD  R5D,r00 
d3   2  09 5E    LD  R5E,r00 
d5   1  9F       EI 
d6   3  D6 07 69 CALL 0769 
d9   3  E6 60 5B LD   R60,#5B 
dc   3  A6 60 60 CP  R60,#60 
df   2  FB F8    JR  UGE,relF8  ; 00D9 
e1   3  77 60 80 TM   @R60,#80 
e4   2  EB 0F    JR  NZ,rel0F  ; 00F5 
e6   3  E5 60 EB LD  @REB,R60 
e9   2  A8 60    LD  r0A,R60 
eb   3  26 EA 56 SUB  REA,#56 
ee   2  90 EB    RL  REB 
f0   3  D6 10 FC CALL L10FC 
f3   3  D4 EC 20 CALL Irr1 
f6   2  60 D6    COM  RD6 
f8   3  15 E5 8B ADC  @R8B,RE5 
fb   2  E0 D6    RR   RD6 
fd   3  15 E5 E6 ADC  @RE6,RE5 
100   1  5E       INC  r05 
101   2  81 B0    DECW @rrB0 
103   2  E8 B0    LD  r0E,RB0 
105   2  E9 76    LD  R76,r0E 
107   3  35 80 6B SBC  @R6B,R80 
10a   2  03 46    ADD  r04,@r06 
10c   2  E8 01    LD  r0E,R01 
10e   3  56 35 7F AND  R35,#7F 
111   2  CC 40    LD   r0C,#40 
113   2  DC 5C    LD   r0D,#5C 
115   2  82 4C    LDE  r04,@rr0C 
117   2  F0 E4    SWAP R1 
119   2  58 E4    LD  r05,RE4 
11b   2  D0 E5    SRA  RE5 
11d   2  D0 E5    SRA  RE5 
11f   2  B2 54    XOR  r05,r04 
121   3  56 E5 03 AND  RE5,#03 
124   3  06 E5 47 ADD E5,#47 
127   2  E3 45    LD   r04,@r05 
129   3  B4 4B E4 XOR  RE4,R4B 
12c   3  76 E4 04 TM   RE4,#04 
12f   2  6B 06    JR  Z,rel06  ; 0137 
131   3  46 E9 01 OR   RE9,#01 
134   3  46 35 80 OR   R35,#80 
137   2  B2 89    XOR  r08,r09 
139   2  EB 0F    JR  NZ,rel0F  ; 014A 
13b   3  76 35 40 TM   R35,#40 
13e   2  6B 03    JR  Z,rel03  ; 0143 
140   3  46 E8 01 OR   RE8,#01 
143   2  B2 89    XOR  r08,r09 
145   2  6B 03    JR  Z,rel03  ; 014A 
147   3  B6 35 40 XOR  R35,#40 
14a   2  8C 20    LD   r08,#20 
14c   2  7C 07    LD   r07,#07 
14e   2  9C 45    LD   r09,#45 
150   2  E3 A9    LD   r0A,@r09 
152   2  F3 8A    LD  @r08,r0A 
154   1  8E       INC  r08 
155   1  9E       INC  r09 
156   2  7A F8    DJNZ  r07,relF8 ; 0150
158   3  56 E1 1F AND  RE1,#1F 
15b   2  90 E1    RL  RE1 
15d   2  AC 04    LD   r0A,#04 
15f   2  B8 E1    LD  r0B,RE1 
161   3  D6 10 FC CALL L10FC 
164   2  30 EC    JP  @rrEC 
166   3  56 36 FA AND  R36,#FA 
169   3  56 39 3F AND  R39,#3F 
16c   3  56 1B 8B AND  R1B,#8B 
16f   3  46 1B 80 OR   R1B,#80 
172   3  D6 05 5A CALL 055A 
175   3  76 5F 80 TM   R5F,#80 
178   2  6B 3C    JR  Z,rel3C  ; 01B6 
17a   3  76 33 10 TM   R33,#10 
17d   2  6B 08    JR  Z,rel08  ; 0187 
17f   3  D6 02 83 CALL 0283 
182   2  5C DC    LD   r05,#DC 
184   3  8D 17 3B JP  L173B 
187   2  A0 E2    INCW RR1 
189   2  EB 04    JR  NZ,rel04  ; L018F 
18b   3  46 1B 40 OR   R1B,#40 
18e   1  AF       RET 
L018f:   2  A0 E2    INCW RR1 
191   2  EB 04    JR  NZ,rel04  ; L0197 
193   3  46 1B 20 OR   R1B,#20 
196   1  AF       RET 
L0197:   2  A0 E2    INCW RR1 
199   2  EB 04    JR  NZ,rel04  ; 019F 
19b   3  46 1B 04 OR   R1B,#04 
19e   1  AF       RET 
L019f:   2  80 E2    DECW rrE2 
1a1   2  80 E2    DECW rrE2 
1a3   2  80 E2    DECW rrE2 
1a5   3  D6 05 A5 CALL 05A5 
1a8   2  EB 4E    JR  NZ,rel4E  ; 01F8 
1aa   1  AF       RET 
1ab   3  D6 05 75 CALL 0575 
1ae   2  EB 48    JR  NZ,rel48  ; 01F8 
1b0   3  56 1B 7F AND  R1B,#7F 
1b3   3  76 5F 80 TM   R5F,#80 
1b6   3  6D 02 F1 JP  Z,02F1 
1b9   3  76 33 10 TM   R33,#10 
1bc   3  ED 02 83 JP  NZ,0283 
1bf   3  D6 05 A5 CALL 05A5 
1c2   3  76 1B 40 TM   R1B,#40 
1c5   2  6B 12    JR  Z,rel12  ; 01D9 
1c7   3  56 E2 F0 AND  RE2,#F0 
1ca   2  EB 2C    JR  NZ,rel2C  ; 01F8 
1cc   3  56 E4 0F AND  RE4,#0F 
1cf   2  EB 27    JR  NZ,rel27  ; 01F8 
1d1   2  42 55    OR   r05,r05 
1d3   2  EB 23    JR  NZ,rel23  ; 01F8 
1d5   3  46 1B 10 OR   R1B,#10 
1d8   1  AF       RET 
1d9   3  76 1B 04 TM   R1B,#04 
1dc   2  EB 1D    JR  NZ,rel1D  ; 01FB 
1de   3  76 E4 F0 TM   RE4,#F0 
1e1   2  EB 15    JR  NZ,rel15  ; 01F8 
1e3   2  42 45    OR   r04,r05 
1e5   2  F0 E5    SWAP R1 
1e7   2  42 45    OR   r04,r05 
1e9   3  76 E4 0F TM   RE4,#0F 
1ec   2  6B 0E    JR  Z,rel0E  ; 01FC 
1ee   3  76 1B 20 TM   R1B,#20 
1f1   2  EB 05    JR  NZ,rel05  ; 01F8 
1f3   2  5C 08    LD   r05,#08 
1f5   3  D6 1B 15 CALL 1B15 
L01f8:   3  46 36 04 OR   R36,#04 
1fb   1  AF       RET 
L01fc:   3  76 1B 60 TM   R1B,#60 
1ff   2  EB FA    JR  NZ,relFA  ; 01FB 
201   3  D6 05 C4 CALL 05C4 
204   2  82 BC    LDE  r0B,@rr0C 
206   2  92 BE    LDE  r0E,@rr0B 
208   1  DE       INC  r0D 
209   1  FE       INC  r0F 
20a   2  AA F8    DJNZ  r0A,relF8  ; 0204
20c   1  AF       RET 
20d   3  D6 05 75 CALL 0575 
210   2  EB E6    JR  NZ,relE6  ; 01F8 
212   3  76 5F 80 TM   R5F,#80 
215   2  6B 9F    JR  Z,rel9F  ; 01B6 
217   3  46 36 01 OR   R36,#01 
21a   3  76 33 10 TM   R33,#10 
21d   2  6B 0B    JR  Z,rel0B  ; 022A 
21f   2  42 22    OR   r02,r02 
221   2  6B D5    JR  Z,relD5  ; 01F8 
223   3  A6 E2 FF CP  RE2,#FF 
226   2  6B D0    JR  Z,relD0  ; 01F8 
228   2  8B 59    JR  ,rel59  ; 0283 
22a   3  D6 1B 4B CALL 1B4B 
22d   2  EB 05    JR  NZ,rel05  ; 0234 
22f   2  42 22    OR   r02,r02 
231   2  EB C5    JR  NZ,relC5  ; 01F8 
233   1  AF       RET 
234   2  42 22    OR   r02,r02 
236   2  EB 2D    JR  NZ,rel2D  ; 0265 
238   3  A6 E3 FF CP  RE3,#FF 
23b   2  6B 07    JR  Z,rel07  ; 0244 
23d   3  76 1B 10 TM   R1B,#10 
240   2  EB B6    JR  NZ,relB6  ; 01F8 
242   2  8B B7    JR  ,relB7  ; 01FB 
244   3  76 1B 04 TM   R1B,#04 
247   2  6B 09    JR  Z,rel09  ; 0252 
249   3  76 65 01 TM   R65,#01 
24c   2  EB 0D    JR  NZ,rel0D  ; 025B 
24e   3  46 36 04 OR   R36,#04 
251   1  AF       RET 
252   3  76 1B 10 TM   R1B,#10 
255   2  6B 04    JR  Z,rel04  ; 025B 
257   3  46 39 40 OR   R39,#40 
25a   1  AF       RET 
25b   3  46 39 80 OR   R39,#80 
25e   2  DC 27    LD   r0D,#27 
260   2  AC 12    LD   r0A,#12 
262   3  8D 05 EB JP  05EB 
265   1  2E       INC  r02 
266   2  EB 90    JR  NZ,rel90  ; 01F8 
268   2  6C 40    LD   r06,#40 
26a   2  7C 0B    LD   r07,#0B 
26c   2  82 26    LDE  r02,@rr06 
26e   2  7C 57    LD   r07,#57 
270   2  82 86    LDE  r08,@rr06 
272   3  76 E8 08 TM   RE8,#08 
275   2  EB 0C    JR  NZ,rel0C  ; 0283 
277   2  7C 0C    LD   r07,#0C 
279   2  82 86    LDE  r08,@rr06 
27b   3  56 E3 E3 AND  RE3,#E3 
27e   3  56 E8 1C AND  RE8,#1C 
281   2  42 38    OR   r03,r08 
283   2  6C 40    LD   r06,#40 
285   2  78 E1    LD  r07,RE1 
287   3  06 E7 1A ADD E7,#1A 
28a   2  92 26    LDE  r06,@rr02 
28c   1  7E       INC  r07 
28d   2  92 36    LDE  r06,@rr03 
28f   1  AF       RET 
290   3  D6 05 5A CALL 055A 
293   3  ED 01 F8 JP  NZ,01F8 
296   3  76 5F 80 TM   R5F,#80 
299   3  6D 02 15 JP  cc,0215 
29c   3  A6 E8 01 CP  RE8,#01 
29f   3  1D 01 F8 JP  cc,01F8 
2a2   3  46 36 01 OR   R36,#01 
2a5   3  76 33 10 TM   R33,#10 
2a8   2  6B D9    JR  Z,relD9  ; 0283 
2aa   2  00 E8    DEC RE8 
2ac   2  EB E5    JR  NZ,relE5  ; 0293 
2ae   2  8B D3    JR  ,relD3  ; 0283 
2b0   3  76 36 04 TM   R36,#04 
2b3   2  EB 3C    JR  NZ,rel3C  ; 02F1 
2b5   3  76 1B 80 TM   R1B,#80 
2b8   2  EB 37    JR  NZ,rel37  ; 02F1 
2ba   3  A6 3F 02 CP  R3F,#02 
2bd   2  FB 0A    JR  UGE,rel0A  ; 02C9 
2bf   3  D6 1B 4B CALL 1B4B 
2c2   2  6B 2D    JR  Z,rel2D  ; 02F1 
2c4   3  76 33 10 TM   R33,#10 
2c7   2  EB 28    JR  NZ,rel28  ; 02F1 
2c9   3  D6 05 5A CALL 055A 
2cc   2  EB 23    JR  NZ,rel23  ; 02F1 
2ce   2  8C 40    LD   r08,#40 
2d0   2  9C 27    LD   r09,#27 
2d2   3  D6 05 B7 CALL 05B7 
2d5   2  A2 26    CP  r02,r06 
2d7   2  EB 09    JR  NZ,rel09  ; 02E2 
2d9   2  9C 28    LD   r09,#28 
2db   3  D6 05 B7 CALL 05B7 
2de   2  A2 36    CP  r03,r06 
2e0   2  6B 1C    JR  Z,rel1C  ; 02FE 
2e2   3  76 1B E0 TM   R1B,#E0 
2e5   2  EB 0A    JR  NZ,rel0A  ; 02F1 
2e7   3  76 36 01 TM   R36,#01 
2ea   2  EB 05    JR  NZ,rel05  ; 02F1 
2ec   2  5C 04    LD   r05,#04 
2ee   3  D6 1B 15 CALL 1B15 
2f1   3  56 36 FE AND  R36,#FE 
2f4   3  46 36 04 OR   R36,#04 
2f7   3  56 39 3F AND  R39,#3F 
2fa   3  56 1B 9B AND  R1B,#9B 
2fd   1  AF       RET 
2fe   3  76 33 10 TM   R33,#10 
301   2  EB 4E    JR  NZ,rel4E  ; 0351 
303   3  76 39 40 TM   R39,#40 
306   2  6B 05    JR  Z,rel05  ; 030D 
308   3  D6 06 B5 CALL 06B5 
30b   2  8B E4    JR  ,relE4  ; 02F1 
30d   3  76 1B 10 TM   R1B,#10 
310   2  EB DF    JR  NZ,relDF  ; 02F1 
312   3  76 39 80 TM   R39,#80 
315   2  6B 05    JR  Z,rel05  ; 031C 
317   3  D6 08 E1 CALL 08E1 
31a   2  8B D5    JR  ,relD5  ; 02F1 
31c   3  D6 1B 4B CALL 1B4B 
31f   2  EB 2D    JR  NZ,rel2D  ; 034E 
321   2  AC 0E    LD   r0A,#0E 
323   2  CC 40    LD   r0C,#40 
325   2  DC 11    LD   r0D,#11 
327   2  EC 40    LD   r0E,#40 
329   2  FC 2B    LD   r0F,#2B 
32b   3  D6 05 D8 CALL 05D8 
32e   2  EB C1    JR  NZ,relC1  ; 02F1 
330   3  D6 05 C4 CALL 05C4 
333   2  FC 27    LD   r0F,#27 
335   2  AC 04    LD   r0A,#04 
337   3  D6 05 CF CALL 05CF 
33a   3  D6 1B 7E CALL 1B7E 
33d   3  D6 05 E7 CALL 05E7 
340   3  D6 03 FD CALL 03FD 
343   3  56 39 F7 AND  R39,#F7 
346   3  46 36 80 OR   R36,#80 
349   3  46 1B 08 OR   R1B,#08 
34c   2  8B A3    JR  ,relA3  ; 02F1 
34e   3  46 39 08 OR   R39,#08 
351   3  D6 04 07 CALL 0407 
354   3  D6 05 C4 CALL 05C4 
357   3  D6 05 D8 CALL 05D8 
35a   2  6B 2C    JR  Z,rel2C  ; 0388 
35c   3  46 36 80 OR   R36,#80 
35f   3  46 1B 08 OR   R1B,#08 
362   2  6C 40    LD   r06,#40 
364   2  7C 2B    LD   r07,#2B 
366   2  82 26    LDE  r02,@rr06 
368   1  7E       INC  r07 
369   2  82 36    LDE  r03,@rr06 
36b   2  7C 11    LD   r07,#11 
36d   3  D6 05 A9 CALL 05A9 
370   2  6B 08    JR  Z,rel08  ; 037A 
372   3  D6 1E 7F CALL L1E7F 
375   2  FC 2B    LD   r0F,#2B 
377   3  D6 05 CF CALL 05CF 
L037a:   3  D6 05 C4 CALL 05C4 
37d   3  D6 05 CF CALL 05CF 
380   3  76 30 20 TM   R30,#20 
383   2  6B 03    JR  Z,rel03  ; 0388 
385   3  D6 1F 06 CALL 1F06 
388   3  76 33 10 TM   R33,#10 
38b   2  6B BF    JR  Z,relBF  ; 034C 
38d   3  D6 05 E7 CALL 05E7 
390   3  D6 04 00 CALL 0400 
393   3  D6 1E 7F CALL L1E7F 
396   2  FC 2B    LD   r0F,#2B 
398   3  D6 05 CF CALL 05CF 
39b   3  D6 1B 7E CALL 1B7E 
39e   3  56 33 E7 AND  R33,#E7 
3a1   3  E6 61 02 LD   R61,#02 
3a4   3  D6 04 1D CALL 041D 
3a7   3  D6 1A DF CALL 1ADF 
3aa   3  46 39 10 OR   R39,#10 
3ad   3  8D 02 F1 JP  cc,02F1 
3b0   3  D6 05 82 CALL 0582 
3b3   2  6C 40    LD   r06,#40 
3b5   2  7C 57    LD   r07,#57 
3b7   2  82 56    LDE  r05,@rr06 
3b9   3  76 E5 08 TM   RE5,#08 
3bc   2  EB 03    JR  NZ,rel03  ; 03C1 
3be   3  56 E3 E3 AND  RE3,#E3 
3c1   2  7C 0C    LD   r07,#0C 
3c3   2  82 56    LDE  r05,@rr06 
3c5   2  52 23    AND  r02,r03 
3c7   2  60 E3    COM  RE3 
3c9   2  52 53    AND  r05,r03 
3cb   2  42 25    OR   r02,r05 
3cd   2  92 26    LDE  r06,@rr02 
3cf   2  8B DC    JR  ,relDC  ; 03AD 
3d1   3  D6 05 82 CALL 0582 
3d4   3  A6 E2 FF CP  RE2,#FF 
3d7   2  EB 0E    JR  NZ,rel0E  ; 03E7 
3d9   2  A2 23    CP  r02,r03 
3db   2  EB 0A    JR  NZ,rel0A  ; 03E7 
3dd   3  76 30 20 TM   R30,#20 
3e0   2  6B 05    JR  Z,rel05  ; 03E7 
3e2   3  D6 1F 06 CALL 1F06 
3e5   2  8B 14    JR  ,rel14  ; 03FB 
3e7   2  6C 40    LD   r06,#40 
3e9   2  7C 0B    LD   r07,#0B 
3eb   2  82 56    LDE  r05,@rr06 
3ed   2  A2 52    CP  r05,r02 
3ef   2  EB 0A    JR  NZ,rel0A  ; 03FB 
3f1   2  A2 23    CP  r02,r03 
3f3   2  6B 0E    JR  Z,rel0E  ; 0403 
3f5   2  6C 40    LD   r06,#40 
3f7   2  7C 0B    LD   r07,#0B 
3f9   2  92 36    LDE  r06,@rr03 
3fb   2  8B D2    JR  ,relD2  ; 03CF 
3fd   2  1C BF    LD   r01,#BF 
3ff   3  0D 1C FF JP  cc,1CFF 
402   3  0D 1C 14 JP  cc,1C14 
405   2  8B 0A    JR  ,rel0A  ; 0411 
407   2  1C 3C    LD   r01,#3C 
409   3  76 36 01 TM   R36,#01 
40c   2  6B 03    JR  Z,rel03  ; 0411 
40e   3  46 E1 03 OR   RE1,#03 
411   2  60 E1    COM  RE1 
413   2  6C 40    LD   r06,#40 
415   2  7C 01    LD   r07,#01 
417   2  82 06    LDE  r00,@rr06 
419   2  52 01    AND  r00,r01 
41b   2  92 06    LDE  r06,@rr00 
41d   2  2C 4F    LD   r02,#4F 
41f   2  3C 69    LD   r03,#69 
421   2  4C 40    LD   r04,#40 
423   2  5C AF    LD   r05,#AF 
425   2  92 24    LDE  r04,@rr02 
427   1  5E       INC  r05 
428   2  92 34    LDE  r04,@rr03 
42a   2  8B CF    JR  ,relCF  ; 03FB 
42c   3  D6 05 82 CALL 0582 
42f   2  42 33    OR   r03,r03 
431   2  EB C8    JR  NZ,relC8  ; 03FB 
433   2  6C 40    LD   r06,#40 
435   2  7C 07    LD   r07,#07 
437   2  82 56    LDE  r05,@rr06 
439   2  A2 52    CP  r05,r02 
43b   2  EB BE    JR  NZ,relBE  ; 03FB 
43d   2  5C 02    LD   r05,#02 
43f   2  8B 1F    JR  ,rel1F  ; 0460 
441   2  42 23    OR   r02,r03 
443   2  EB E5    JR  NZ,relE5  ; 042A 
445   3  76 36 04 TM   R36,#04 
448   2  EB E0    JR  NZ,relE0  ; 042A 
44a   3  76 33 10 TM   R33,#10 
44d   2  EB DB    JR  NZ,relDB  ; 042A 
44f   3  76 1B 40 TM   R1B,#40 
452   2  EB D6    JR  NZ,relD6  ; 042A 
454   3  D6 05 5A CALL 055A 
457   2  EB D1    JR  NZ,relD1  ; 042A 
459   3  A6 E8 1A CP  RE8,#1A 
45c   2  EB CC    JR  NZ,relCC  ; 042A 
45e   2  5C 01    LD   r05,#01 
460   3  D6 1B 15 CALL 1B15 
463   2  8B C5    JR  ,relC5  ; 042A 
465   2  9C C0    LD   r09,#C0 
467   3  0D 9C 80 JP  cc,9C80 
46a   3  0D 9C 40 JP  cc,9C40 
46d   3  0D 9C 00 JP  cc,9C00 
470   2  6C 40    LD   r06,#40 
472   2  7C 0F    LD   r07,#0F 
474   2  82 86    LDE  r08,@rr06 
476   2  B2 89    XOR  r08,r09 
478   3  76 E8 C0 TM   RE8,#C0 
47b   2  6B 01    JR  Z,rel01  ; 047E 
47d   1  AF       RET 
47e   3  D6 05 82 CALL 0582 
481   3  A6 E2 F0 CP  RE2,#F0 
484   2  6B 10    JR  Z,rel10  ; 0496 
486   2  42 22    OR   r02,r02 
488   2  EB 76    JR  NZ,rel76  ; 0500 
48a   2  6C 40    LD   r06,#40 
48c   2  7C 57    LD   r07,#57 
48e   2  92 36    LDE  r06,@rr03 
490   3  76 E3 04 TM   RE3,#04 
493   3  6D 05 57 JP  cc,0557 
496   3  D6 1B 4B CALL 1B4B 
499   3  6D 05 57 JP  cc,0557 
49c   3  76 39 10 TM   R39,#10 
49f   2  EB 0F    JR  NZ,rel0F  ; 04B0 
4a1   3  D6 1B 42 CALL 1B42 
4a4   3  76 E5 40 TM   RE5,#40 
4a7   3  6D 05 57 JP  cc,0557 
4aa   3  76 39 08 TM   R39,#08 
4ad   3  6D 05 57 JP  cc,0557 
4b0   2  42 22    OR   r02,r02 
4b2   2  6B 26    JR  Z,rel26  ; 04DA 
4b4   2  4C 40    LD   r04,#40 
4b6   2  5C 58    LD   r05,#58 
4b8   2  6C 57    LD   r06,#57 
4ba   2  82 74    LDE  r07,@rr04 
4bc   1  5E       INC  r05 
4bd   2  42 77    OR   r07,r07 
4bf   2  6B 02    JR  Z,rel02  ; 04C3 
4c1   2  00 E3    DEC RE3 
4c3   2  6A F5    DJNZ  r06,relF5 ; 04ba
4c5   2  4C 40    LD   r04,#40 
4c7   2  5C F6    LD   r05,#F6 
4c9   2  6C 09    LD   r06,#09 
4cb   2  82 74    LDE  r07,@rr04 
4cd   1  5E       INC  r05 
4ce   2  42 77    OR   r07,r07 
4d0   2  6B 02    JR  Z,rel02  ; 04D4 
4d2   2  00 E3    DEC RE3 
4d4   2  6A F5    DJNZ  r06,relF5 ; 04cb
4d6   2  42 33    OR   r03,r03 
4d8   2  EB 7D    JR  NZ,rel7D  ; 0557 
4da   3  D6 04 00 CALL 0400 
4dd   3  76 3A 01 TM   R3A,#01 
4e0   2  6B 03    JR  Z,rel03  ; 04E5 
4e2   3  D6 1F 2A CALL L1F2A 
4e5   3  D6 1E 56 CALL 1E56 
4e8   3  46 33 08 OR   R33,#08 
4eb   2  BC 30    LD   r0B,#30 
4ed   3  D6 23 D0 CALL 23D0 
4f0   2  6C 40    LD   r06,#40 
4f2   2  7C 5B    LD   r07,#5B 
4f4   2  82 06    LDE  r00,@rr06 
4f6   2  42 00    OR   r00,r00 
4f8   2  6B 5D    JR  Z,rel5D  ; 0557 
4fa   2  7C 0B    LD   r07,#0B 
4fc   2  92 06    LDE  r06,@rr00 
4fe   2  8B 57    JR  ,rel57  ; 0557 
500   3  A6 E2 80 CP  RE2,#80 
503   2  7B 13    JR  C,rel13  ; 0518 
505   3  A6 E2 89 CP  RE2,#89 
508   2  FB 0E    JR  UGE,rel0E  ; 0518 
50a   3  56 E2 7F AND  RE2,#7F 
50d   2  6C 40    LD   r06,#40 
50f   2  7C F6    LD   r07,#F6 
511   2  02 72    ADD  r07,r02 
513   2  92 36    LDE  r06,@rr03 
515   3  8D 02 F1 JP  cc,02F1 
518   2  6C 40    LD   r06,#40 
51a   2  7C 57    LD   r07,#57 
51c   3  A6 E2 58 CP  RE2,#58 
51f   2  FB 36    JR  UGE,rel36  ; 0557 
521   2  82 56    LDE  r05,@rr06 
523   3  76 E5 01 TM   RE5,#01 
526   2  6B 2F    JR  Z,rel2F  ; 0557 
528   2  02 72    ADD  r07,r02 
52a   2  82 96    LDE  r09,@rr06 
52c   2  92 36    LDE  r06,@rr03 
52e   2  48 E2    LD  r04,RE2 
530   3  26 E4 05 SUB  RE4,#05 
533   2  18 3D    LD  r01,R3D 
535   3  D6 19 FE CALL 19FE 
538   2  A2 14    CP  r01,r04 
53a   2  EB 1B    JR  NZ,rel1B  ; 0557 
53c   2  A2 93    CP  r09,r03 
53e   2  6B 17    JR  Z,rel17  ; 0557 
540   3  D6 1B 42 CALL 1B42 
543   3  76 E5 40 TM   RE5,#40 
546   2  EB 0F    JR  NZ,rel0F  ; 0557 
548   2  EC 40    LD   r0E,#40 
54a   2  FC 57    LD   r0F,#57 
54c   2  82 DE    LDE  r0D,@rr0E 
54e   3  76 ED 20 TM   RED,#20 
551   3  6D 02 F1 JP  cc,02F1 
554   3  D6 1F 06 CALL 1F06 
557   3  8D 02 F1 JP  cc,02F1 
55a   2  88 E1    LD  r08,RE1 
55c   3  06 E1 07 ADD E1,#07 
55f   2  E0 E8    RR   RE8 
561   2  78 3F    LD  r07,R3F 
563   2  89 3F    LD  R3F,r08 
565   2  22 87    SUB  r08,r07 
567   2  20 34    INC  R34 
569   3  56 34 1F AND  R34,#1F 
56c   3  56 E0 1F AND  RE0,#1F 
56f   3  A4 34 E0 CP  RE0,R34 
572   2  09 34    LD  R34,r00 
574   1  AF       RET 
575   3  76 36 04 TM   R36,#04 
578   2  EB 07    JR  NZ,rel07  ; 0581 
57a   3  D6 05 5A CALL 055A 
57d   2  EB 02    JR  NZ,rel02  ; 0581 
57f   2  00 E8    DEC RE8 
581   1  AF       RET 
582   3  D6 05 5A CALL 055A 
585   2  EB 04    JR  NZ,rel04  ; 058B 
587   2  42 88    OR   r08,r08 
589   2  6B 0A    JR  Z,rel0A  ; 0595 
58b   2  29 59    LD  R59,r02 
58d   2  39 5A    LD  R5A,r03 
58f   2  50 E7    POP  RE7 
591   2  50 E7    POP  RE7 
593   2  8B C2    JR  ,relC2  ; 0557 
595   3  A4 E2 59 CP  R59,RE2 
598   2  EB F1    JR  NZ,relF1  ; 058B 
59a   3  A4 E3 5A CP  R5A,RE3 
59d   2  EB EC    JR  NZ,relEC  ; 058B 
59f   3  76 33 10 TM   R33,#10 
5a2   2  EB E7    JR  NZ,relE7  ; 058B 
5a4   1  AF       RET 
5a5   2  6C 40    LD   r06,#40 
5a7   2  78 E1    LD  r07,RE1 
5a9   2  82 46    LDE  r04,@rr06 
5ab   2  B2 42    XOR  r04,r02 
5ad   1  7E       INC  r07 
5ae   2  82 56    LDE  r05,@rr06 
5b0   2  B2 53    XOR  r05,r03 
5b2   2  08 E4    LD  r00,RE4 
5b4   2  42 05    OR   r00,r05 
5b6   1  AF       RET 
5b7   2  B0 E6    CLR  RE6 
5b9   2  7C 09    LD   r07,#09 
5bb   2  82 48    LDE  r04,@rr08 
5bd   1  9E       INC  r09 
5be   1  9E       INC  r09 
5bf   2  B2 64    XOR  r06,r04 
5c1   2  7A F8    DJNZ  r07,relF8 ; 05bb
5c3   1  AF       RET 
L05c4:   2  AC 18    LD   r0A,#18 
5c6   2  CC 40    LD   r0C,#40 
5c8   2  DC 07    LD   r0D,#07 
5ca   2  E8 EC    LD  r0E,REC 
5cc   2  FC 21    LD   r0F,#21 
5ce   1  AF       RET 
;----------------------------------
L05cf:   2  82 BE    LDE  r0B,@rr0E 
5d1   2  92 BC    LDE  r0C,@rr0B 
5d3   1  DE       INC  r0D 
5d4   1  FE       INC  r0F 
5d5   2  AA F8    DJNZ  r0A,relF8 ; 05cf
5d7   1  AF       RET 
5d8   2  82 BC    LDE  r0B,@rr0C 
5da   2  82 9E    LDE  r09,@rr0E 
5dc   2  A2 9B    CP  r09,r0B 
5de   2  EB 04    JR  NZ,rel04  ; 05E4 
5e0   1  DE       INC  r0D 
5e1   1  FE       INC  r0F 
5e2   2  AA F4    DJNZ  r0A,relF4 ; 05d8
5e4   2  42 AA    OR   r0A,r0A 
5e6   1  AF       RET 
5e7   2  AC C4    LD   r0A,#C4 
5e9   2  DC 3B    LD   r0D,#3B 
5eb   2  CC 40    LD   r0C,#40 
5ed   2  EC 00    LD   r0E,#00 
5ef   2  92 EC    LDE  r0C,@rr0E 
5f1   1  DE       INC  r0D 
5f2   2  AA FB    DJNZ  r0A,relFB ; 05ef
5f4   1  AF       RET 
5f5   3  76 65 04 TM   R65,#04 
5f8   2  6B 3D    JR  Z,rel3D  ; 0637 
5fa   3  D6 05 82 CALL 0582 
5fd   3  A6 E2 FF CP  RE2,#FF 
600   2  EB 35    JR  NZ,rel35  ; 0637 
602   3  D6 06 38 CALL 0638 
605   3  76 65 01 TM   R65,#01 
608   2  6B 05    JR  Z,rel05  ; 060F 
60a   3  D6 0A E7 CALL 0AE7 
60d   2  8B 25    JR  ,rel25  ; 0634 
60f   2  70 E2    PUSH RE2 
611   2  70 E3    PUSH RE3 
613   3  D6 0B 06 CALL 0B06 
616   2  50 E3    POP  RE3 
618   2  50 E2    POP  RE2 
61a   2  6B 1B    JR  Z,rel1B  ; 0637 
61c   2  00 EB    DEC REB 
61e   2  92 3A    LDE  r0A,@rr03 
620   2  00 EB    DEC REB 
622   2  92 2A    LDE  r0A,@rr02 
624   3  26 EB C9 SUB  REB,#C9 
627   3  A6 EB 28 CP  REB,#28 
62a   2  7B 02    JR  C,rel02  ; 062E 
62c   2  B0 EB    CLR  REB 
62e   2  C8 EB    LD  r0C,REB 
630   2  BC CA    LD   r0B,#CA 
632   2  92 CA    LDE  r0A,@rr0C 
634   3  D6 0B 72 CALL 0B72 
637   1  AF       RET 
638   3  46 E3 C0 OR   RE3,#C0 
63b   2  70 E3    PUSH RE3 
63d   2  4C 40    LD   r04,#40 
63f   2  5C F5    LD   r05,#F5 
641   2  82 14    LDE  r01,@rr04 
643   3  D6 19 FE CALL 19FE 
646   2  38 E1    LD  r03,RE1 
648   2  50 E2    POP  RE2 
64a   3  66 3A 21 TCM R1,IM 
64d   2  EB 03    JR  NZ,rel03  ; 0652 
64f   3  46 E3 80 OR   RE3,#80 
652   1  AF       RET 
653   3  D6 15 E5 CALL 15E5 
656   3  66 FE C0 TCM R1,IM 
659   2  EB 08    JR  NZ,rel08  ; 0663 
65b   3  56 33 7F AND  R33,#7F 
65e   3  56 39 FB AND  R39,#FB 
661   2  8B 28    JR  ,rel28  ; 068B 
663   3  76 FE C0 TM   RFE,#C0 
666   2  EB 0D    JR  NZ,rel0D  ; 0675 
668   3  76 33 80 TM   R33,#80 
66b   2  EB 1E    JR  NZ,rel1E  ; 068B 
66d   3  46 39 04 OR   R39,#04 
670   3  E6 54 18 LD   R54,#18 
673   2  8B 10    JR  ,rel10  ; 0685 
675   3  76 39 04 TM   R39,#04 
678   2  EB 11    JR  NZ,rel11  ; 068B 
67a   3  E6 54 1A LD   R54,#1A 
67d   3  76 FE 80 TM   RFE,#80 
680   2  6B 03    JR  Z,rel03  ; 0685 
682   3  E6 54 19 LD   R54,#19 
685   3  46 33 80 OR   R33,#80 
688   3  D6 20 AE CALL 20AE 
68b   2  2C 14    LD   r02,#14 
68d   2  3C 07    LD   r03,#07 
68f   3  A7 E2 00 CP  @RE2,#00 
692   2  6B 1A    JR  Z,rel1A  ; 06AE 
694   2  01 E2    DEC @RE2 
696   2  EB 16    JR  NZ,rel16  ; 06AE 
698   2  70 E2    PUSH RE2 
69a   2  70 E3    PUSH RE3 
69c   2  AC 01    LD   r0A,#01 
69e   2  B8 E2    LD  r0B,RE2 
6a0   3  26 EB 14 SUB  REB,#14 
6a3   2  90 EB    RL  REB 
6a5   3  D6 10 FC CALL L10FC 
6a8   3  D4 EC 50 CALL Irr1 
6ab   2  E3 50    LD   r05,@r00 
6ad   2  E2 2E    ------- 
6af   2  3A DE    DJNZ  r03,relDE 
6b1   3  E6 5D 81 LD   R5D,#81 
6b4   1  AF       RET 
6b5   2  6C 40    LD   r06,#40 
6b7   2  9C 04    LD   r09,#04 
6b9   2  AC 04    LD   r0A,#04 
6bb   2  1C 09    LD   r01,#09 
6bd   2  7C 29    LD   r07,#29 
6bf   3  D6 08 B7 CALL 08B7 
6c2   2  EB 5D    JR  NZ,rel5D  ; 0721 
6c4   2  7C 2A    LD   r07,#2A 
6c6   2  82 96    LDE  r09,@rr06 
6c8   3  56 E9 1F AND  RE9,#1F 
6cb   3  26 E9 04 SUB  RE9,#04 
6ce   2  5B 51    JR  MI,rel51  ; 0721 
6d0   2  6B 13    JR  Z,rel13  ; 06E5 
6d2   3  A6 E9 10 CP  RE9,#10 
6d5   2  BB 4A    JR  UGT,rel4A  ; 0721 
6d7   2  60 E9    COM  RE9 
6d9   1  9E       INC  r09 
6da   2  AC 10    LD   r0A,#10 
6dc   2  1C 07    LD   r01,#07 
6de   2  7C 27    LD   r07,#27 
6e0   3  D6 08 B7 CALL 08B7 
6e3   2  EB 3C    JR  NZ,rel3C  ; 0721 
6e5   2  7C 2A    LD   r07,#2A 
6e7   2  82 06    LDE  r00,@rr06 
6e9   3  56 E0 E0 AND  RE0,#E0 
6ec   3  A6 E0 40 CP  RE0,#40 
6ef   2  6B 08    JR  Z,rel08  ; 06F9 
6f1   3  A6 E0 A0 CP  RE0,#A0 
6f4   2  6B 03    JR  Z,rel03  ; 06F9 
6f6   2  7B 2A    JR  C,rel2A  ; 0722 
6f8   1  AF       RET 
6f9   2  CC 40    LD   r0C,#40 
6fb   2  DC CB    LD   r0D,#CB 
6fd   2  8C 14    LD   r08,#14 
6ff   2  7C 29    LD   r07,#29 
701   2  82 96    LDE  r09,@rr06 
703   3  56 E9 0F AND  RE9,#0F 
706   2  EB 02    JR  NZ,rel02  ; 070A 
708   2  9C 10    LD   r09,#10 
70a   2  82 2C    LDE  r02,@rr0C 
70c   1  DE       INC  r0D 
70d   2  82 3C    LDE  r03,@rr0C 
70f   1  DE       INC  r0D 
710   2  48 E2    LD  r04,RE2 
712   2  42 43    OR   r04,r03 
714   2  6B 09    JR  Z,rel09  ; 071F 
716   2  1C 2B    LD   r01,#2B 
718   2  AC 10    LD   r0A,#10 
71a   3  D6 08 BC CALL 08BC 
71d   2  6B 03    JR  Z,rel03  ; 0722 
71f   2  8A DE    DJNZ  r08,relDE 
721   1  AF       RET 
722   2  7C 2A    LD   r07,#2A 
724   2  82 B6    LDE  r0B,@rr06 
726   3  56 EB E0 AND  REB,#E0 
729   2  F0 EB    SWAP R1 
72b   2  AC 0D    LD   r0A,#0D 
72d   3  D6 10 FC CALL L10FC 
730   2  30 EC    JP  @rrEC 
732   3  D6 0A D5 CALL 0AD5 
735   2  6B EA    JR  Z,relEA  ; 0721 
737   3  76 65 01 TM   R65,#01 
73a   2  EB 1D    JR  NZ,rel1D  ; 0759 
73c   2  7C C7    LD   r07,#C7 
73e   2  82 26    LDE  r02,@rr06 
740   1  7E       INC  r07 
741   2  82 36    LDE  r03,@rr06 
743   2  1C 03    LD   r01,#03 
745   2  C0 E2    RRC  RE2 
747   2  C0 E3    RRC  RE3 
749   2  1A FA    DJNZ  r01,relFA 
74b   3  56 E3 7F AND  RE3,#7F 
74e   2  7C 37    LD   r07,#37 
750   2  82 26    LDE  r02,@rr06 
752   3  56 E2 7F AND  RE2,#7F 
755   2  A2 32    CP  r03,r02 
757   2  7B C8    JR  C,relC8  ; 0721 
759   2  7C F4    LD   r07,#F4 
75b   2  82 36    LDE  r03,@rr06 
75d   3  76 E3 40 TM   RE3,#40 
760   2  6B BF    JR  Z,relBF  ; 0721 
762   2  2C 28    LD   r02,#28 
764   3  E6 F5 19 LD   RF5,#19 ; T0 prescaler
767   2  8B 0C    JR  ,rel0C  ; 0775 
769   2  6C 40    LD   r06,#40 
76b   3  E6 F5 09 LD   RF5,#09 
76e   2  8B 03    JR  ,rel03  ; 0773 
770   3  E6 F5 19 LD   RF5,#19 
773   2  2C 00    LD   r02,#00 
775   1  8F       DI 
776   3  56 FB EE AND  RFB,#EE ; interrupt mask register
779   1  9F       EI 
77a   3  56 FA EE AND  RFA,#EE ; IRQ register
77d   1  FF       NOP 
77e   1  FF       NOP 
77f   3  E6 F4 01 LD   RF4,#01 
782   3  46 F1 03 OR   RF1,#03 ; timer mode
785   3  E6 F7 41 LD   RF7,#41 
788   2  7C 39    LD   r07,#39 
78a   2  92 26    LDE  r06,@rr02 
78c   2  2C 00    LD   r02,#00 
78e   2  7C 22    LD   r07,#22 
790   2  92 26    LDE  r06,@rr02 
792   1  7E       INC  r07 
793   2  92 26    LDE  r06,@rr02 
795   2  2C A5    LD   r02,#A5 
797   1  7E       INC  r07 
798   2  92 26    LDE  r06,@rr02 
79a   2  2C 5A    LD   r02,#5A 
79c   1  7E       INC  r07 
79d   2  92 26    LDE  r06,@rr02 
79f   2  2C 02    LD   r02,#02 
7a1   1  7E       INC  r07 
7a2   2  92 26    LDE  r06,@rr02 
7a4   2  7C 3A    LD   r07,#3A 
7a6   2  2C 22    LD   r02,#22 
7a8   2  92 26    LDE  r06,@rr02 
7aa   3  E6 5F 01 LD   R5F,#01 
7ad   3  E6 5B 81 LD   R5B,#81 
7b0   3  E6 15 0A LD   R15,#0A 
7b3   2  B0 17    CLR  R17 
7b5   1  AF       RET 
7b6   2  7C 2E    LD   r07,#2E 
7b8   2  82 26    LDE  r02,@rr06 
7ba   3  76 E2 80 TM   RE2,#80 
7bd   2  6B 16    JR  Z,rel16  ; 07D5 
7bf   2  7C F4    LD   r07,#F4 
7c1   2  82 36    LDE  r03,@rr06 
7c3   3  76 E3 04 TM   RE3,#04 
7c6   2  EB 19    JR  NZ,rel19  ; 07E1 
7c8   3  46 E3 04 OR   RE3,#04 
7cb   2  92 36    LDE  r06,@rr03 
7cd   3  D6 07 D5 CALL 07D5 
7d0   2  5C 80    LD   r05,#80 
7d2   3  8D 1B 15 JP  cc,1B15 
7d5   3  D6 0B 72 CALL 0B72 
7d8   2  7C C7    LD   r07,#C7 
7da   2  82 36    LDE  r03,@rr06 
7dc   3  46 E3 80 OR   RE3,#80 
7df   2  92 36    LDE  r06,@rr03 
7e1   1  AF       RET 
7e2   3  56 FA EF AND  RFA,#EF ; IRQ register
7e5   2  B0 F0    CLR  RF0 
7e7   3  E6 5F 02 LD   R5F,#02 
7ea   1  AF       RET 
7eb   3  76 FA 10 TM   RFA,#10 ; IRQ register
7ee   2  EB 01    JR  NZ,rel01  ; 07F1 
7f0   1  AF       RET 
7f1   3  E6 15 0A LD   R15,#0A 
7f4   2  6C 40    LD   r06,#40 
7f6   2  7C 3A    LD   r07,#3A 
7f8   2  82 16    LDE  r01,@rr06 
7fa   3  A6 E1 3A CP  RE1,#3A 
7fd   2  EB 31    JR  NZ,rel31  ; 0830 
7ff   2  1C 06    LD   r01,#06 
801   2  92 16    LDE  r06,@rr01 
803   3  E6 5F 03 LD   R5F,#03 
806   1  AF       RET 
807   3  76 FA 10 TM   RFA,#10 ; IRQ register
80a   2  EB 01    JR  NZ,rel01  ; 080D 
80c   1  AF       RET 
80d   3  E6 15 0A LD   R15,#0A 
810   2  6C 40    LD   r06,#40 
812   2  7C 3A    LD   r07,#3A 
814   2  82 16    LDE  r01,@rr06 
816   3  A6 E1 0B CP  RE1,#0B 
819   2  EB 15    JR  NZ,rel15  ; 0830 
81b   2  7C 39    LD   r07,#39 
81d   2  82 26    LDE  r02,@rr06 
81f   2  3C CB    LD   r03,#CB 
821   3  A6 E2 28 CP  RE2,#28 
824   2  6B 02    JR  Z,rel02  ; 0828 
826   2  3C 00    LD   r03,#00 
828   2  7C 3A    LD   r07,#3A 
82a   2  92 36    LDE  r06,@rr03 
82c   3  E6 5F 04 LD   R5F,#04 
82f   1  AF       RET 
830   3  56 FA EF AND  RFA,#EF ; IRQ register
833   2  0C 40    LD   r00,#40 	; port 0
835   2  82 20    LDE  r02,@rr00 
837   1  1E       INC  r01 
838   2  92 16    LDE  r06,@rr01 
83a   2  29 F0    LD  RF0,r02 
83c   2  7C 22    LD   r07,#22 
83e   2  82 16    LDE  r01,@rr06 
840   2  B2 12    XOR  r01,r02 
842   2  92 16    LDE  r06,@rr01 
844   1  AF       RET 
845   3  76 FA 10 TM   RFA,#10 ; IRQ register
848   2  EB 01    JR  NZ,rel01  ; 084B 
84a   1  AF       RET 
84b   3  56 FA EF AND  RFA,#EF ; IRQ register
84e   3  E6 15 0A LD   R15,#0A 
851   2  6C 40    LD   r06,#40 
853   2  7C 2D    LD   r07,#2D 
855   2  82 36    LDE  r03,@rr06 
857   2  7C 3A    LD   r07,#3A 
859   2  82 16    LDE  r01,@rr06 
85b   2  0C 40    LD   r00,#40	; port 0
85d   2  82 40    LDE  r04,@rr00 
85f   1  1E       INC  r01 
860   2  92 16    LDE  r06,@rr01 
862   2  7C 2D    LD   r07,#2D 
864   2  82 16    LDE  r01,@rr06 
866   2  B2 41    XOR  r04,r01 
868   2  49 F0    LD  RF0,r04 
86a   2  7C 22    LD   r07,#22 
86c   2  82 16    LDE  r01,@rr06 
86e   2  B2 14    XOR  r01,r04 
870   2  92 16    LDE  r06,@rr01 
872   2  7C 39    LD   r07,#39 
874   2  82 16    LDE  r01,@rr06 
876   2  00 E1    DEC RE1 
878   2  6B 03    JR  Z,rel03  ; 087D 
87a   2  92 16    LDE  r06,@rr01 
87c   1  AF       RET 
87d   2  1C 05    LD   r01,#05 
87f   2  92 16    LDE  r06,@rr01 
881   3  E6 5F 05 LD   R5F,#05 
884   1  AF       RET 
885   3  76 FA 10 TM   RFA,#10 ; IRQ register
888   2  EB 01    JR  NZ,rel01  ; 088B 
88a   1  AF       RET 
88b   3  56 FA EF AND  RFA,#EF ; IRQ register
88e   3  E6 15 0A LD   R15,#0A 
891   2  6C 40    LD   r06,#40 
893   2  7C 39    LD   r07,#39 
895   2  82 16    LDE  r01,@rr06 
897   2  00 E1    DEC RE1 
899   2  6B 10    JR  Z,rel10  ; 08AB 
89b   2  92 16    LDE  r06,@rr01 
89d   2  2C 00    LD   r02,#00 
89f   3  A6 E1 04 CP  RE1,#04 
8a2   2  EB 04    JR  NZ,rel04  ; 08A8 
8a4   2  7C 22    LD   r07,#22 
8a6   2  82 26    LDE  r02,@rr06 
8a8   2  29 F0    LD  RF0,r02 
8aa   1  AF       RET 
8ab   2  B0 15    CLR  R15 
8ad   3  E6 5F 81 LD   R5F,#81 
8b0   3  E6 F7 01 LD   RF7,#01 
8b3   3  E6 5B 01 LD   R5B,#01 
8b6   1  AF       RET 
8b7   2  82 26    LDE  r02,@rr06 
8b9   1  7E       INC  r07 
8ba   2  82 36    LDE  r03,@rr06 
8bc   3  D6 05 A5 CALL 05A5 
8bf   2  2C 00    LD   r02,#00 
8c1   2  3C 00    LD   r03,#00 
8c3   1  DF       SCF 
8c4   3  76 E9 80 TM   RE9,#80 
8c7   2  6B 07    JR  Z,rel07  ; 08D0 
8c9   2  10 E3    RLC  RE3 
8cb   2  10 E2    RLC  RE2 
8cd   1  9E       INC  r09 
8ce   2  8B 06    JR  ,rel06  ; 08D6 
8d0   2  C0 E2    RRC  RE2 
8d2   2  C0 E3    RRC  RE3 
8d4   2  00 E9    DEC RE9 
8d6   2  6B 02    JR  Z,rel02  ; 08DA 
8d8   2  AA E9    DJNZ  r0A,relE9 
8da   2  52 42    AND  r04,r02 
8dc   2  52 53    AND  r05,r03 
8de   2  42 45    OR   r04,r05 
8e0   1  AF       RET 
8e1   3  D6 04 1D CALL 041D 
8e4   2  9C 04    LD   r09,#04 
8e6   2  7C 27    LD   r07,#27 
8e8   2  6C 40    LD   r06,#40 
8ea   2  82 26    LDE  r02,@rr06 
8ec   1  7E       INC  r07 
8ed   2  82 36    LDE  r03,@rr06 
8ef   1  7E       INC  r07 
8f0   2  48 E2    LD  r04,RE2 
8f2   2  42 43    OR   r04,r03 
8f4   2  EB 5A    JR  NZ,rel5A  ; 0950 
8f6   1  7E       INC  r07 
8f7   2  82 56    LDE  r05,@rr06 
8f9   1  7E       INC  r07 
8fa   3  76 65 01 TM   R65,#01 
8fd   2  6B 1F    JR  Z,rel1F  ; 091E 
8ff   3  A6 E5 FC CP  RE5,#FC 
902   2  EB 1A    JR  NZ,rel1A  ; 091E 
904   2  70 E9    PUSH RE9 
906   2  8C 40    LD   r08,#40 
908   2  9C C7    LD   r09,#C7 
90a   2  82 28    LDE  r02,@rr08 
90c   3  56 E2 FE AND  RE2,#FE 
90f   2  92 28    LDE  r08,@rr02 
911   2  B0 E2    CLR  RE2 
913   1  9E       INC  r09 
914   2  92 28    LDE  r08,@rr02 
916   1  9E       INC  r09 
917   2  92 28    LDE  r08,@rr02 
919   2  50 E9    POP  RE9 
91b   3  8D 09 BE JP  cc,09BE 
91e   3  76 65 01 TM   R65,#01 
921   2  EB 1D    JR  NZ,rel1D  ; 0940 
923   3  A6 E5 FF CP  RE5,#FF 
926   2  EB 18    JR  NZ,rel18  ; 0940 
928   3  D6 0A D5 CALL 0AD5 
92b   3  ED 09 BE JP  cc,09BE 
92e   2  4C 40    LD   r04,#40 
930   2  5C C7    LD   r05,#C7 
932   2  82 24    LDE  r02,@rr04 
934   3  56 E2 FC AND  RE2,#FC 
937   2  92 24    LDE  r04,@rr02 
939   1  5E       INC  r05 
93a   2  2C 00    LD   r02,#00 
93c   2  92 24    LDE  r04,@rr02 
93e   2  8B 7E    JR  ,rel7E  ; 09BE 
940   3  A6 E5 FE CP  RE5,#FE 
943   2  EB 79    JR  NZ,rel79  ; 09BE 
945   2  1C 80    LD   r01,#80 
947   2  70 E7    PUSH RE7 
949   3  D6 04 11 CALL 0411 
94c   2  50 E7    POP  RE7 
94e   2  8B 6E    JR  ,rel6E  ; 09BE 
950   3  D6 0B 36 CALL 0B36 
953   2  6B 67    JR  Z,rel67  ; 09BC 
955   3  D6 0B 72 CALL 0B72 
958   2  00 EB    DEC REB 
95a   2  B0 E0    CLR  RE0 
95c   2  92 0A    LDE  r0A,@rr00 
95e   2  00 EB    DEC REB 
960   2  92 0A    LDE  r0A,@rr00 
962   2  82 26    LDE  r02,@rr06 
964   3  56 E2 03 AND  RE2,#03 
967   1  7E       INC  r07 
968   2  82 36    LDE  r03,@rr06 
96a   1  7E       INC  r07 
96b   3  76 65 01 TM   R65,#01 
96e   2  EB 26    JR  NZ,rel26  ; 0996 
970   2  4C 40    LD   r04,#40 
972   2  5C C7    LD   r05,#C7 
974   2  82 04    LDE  r00,@rr04 ; port 0
976   3  56 E0 03 AND  RE0,#03 
979   1  5E       INC  r05 
97a   2  82 14    LDE  r01,@rr04 
97c   2  22 13    SUB  r01,r03 
97e   2  32 02    SBC  r00,r02 
980   2  FB 04    JR  UGE,rel04  ; 0986 
982   2  0C 00    LD   r00,#00 
984   2  1C 00    LD   r01,#00 
986   2  92 14    LDE  r04,@rr01 
988   2  00 E5    DEC RE5 
98a   2  82 14    LDE  r01,@rr04 
98c   3  56 E1 FC AND  RE1,#FC 
98f   3  56 E0 03 AND  RE0,#03 
992   2  42 01    OR   r00,r01 
994   2  92 04    LDE  r04,@rr00 
996   3  76 30 20 TM   R30,#20 
999   2  6B 07    JR  Z,rel07  ; 09A2 
99b   2  70 E7    PUSH RE7 
99d   3  D6 1F 06 CALL 1F06 
9a0   2  50 E7    POP  RE7 
9a2   3  D6 0A D5 CALL 0AD5 
9a5   2  EB 17    JR  NZ,rel17  ; 09BE 
9a7   2  4C 40    LD   r04,#40 
9a9   2  5C C7    LD   r05,#C7 
9ab   2  82 24    LDE  r02,@rr04 
9ad   3  56 E2 7F AND  RE2,#7F 
9b0   2  92 24    LDE  r04,@rr02 
9b2   2  5C F4    LD   r05,#F4 
9b4   2  82 24    LDE  r02,@rr04 
9b6   3  56 E2 FB AND  RE2,#FB 
9b9   2  92 24    LDE  r04,@rr02 
9bb   3  0D 7E 7E JP  cc,7E7E 
9be   2  00 E9    DEC RE9 
9c0   3  ED 08 E8 JP  cc,08E8 
9c3   1  AF       RET 
9c4   3  D6 0A C7 CALL 0AC7 
9c7   3  76 65 01 TM   R65,#01 
9ca   2  6B 17    JR  Z,rel17  ; 09E3 
9cc   3  A6 E3 01 CP  RE3,#01 
9cf   2  FB 0C    JR  UGE,rel0C  ; 09DD 
9d1   3  A6 E4 03 CP  RE4,#03 
9d4   2  BB 07    JR  UGT,rel07  ; 09DD 
9d6   2  7B 1D    JR  C,rel1D  ; 09F5 
9d8   3  A6 E5 E7 CP  RE5,#E7 
9db   2  3B 18    JR  ULE,rel18  ; 09F5 
9dd   2  4C 03    LD   r04,#03 
9df   2  5C E7    LD   r05,#E7 
9e1   2  8B 12    JR  ,rel12  ; 09F5 
9e3   3  D6 0B 06 CALL 0B06 
9e6   2  EB 0D    JR  NZ,rel0D  ; 09F5 
9e8   3  76 33 01 TM   R33,#01 
9eb   2  6B 08    JR  Z,rel08  ; 09F5 
9ed   3  56 30 7F AND  R30,#7F 
9f0   2  BC 34    LD   r0B,#34 
9f2   3  8D 23 D0 JP  cc,23D0 
9f5   3  56 30 7F AND  R30,#7F 
9f8   3  76 02 80 TM   R02,#80 
9fb   2  EB 03    JR  NZ,rel03  ; 0A00 
9fd   3  46 30 80 OR   R30,#80 
a00   3  A6 E4 03 CP  RE4,#03 
a03   2  EB 07    JR  NZ,rel07  ; 0A0C 
a05   3  A6 E5 E8 CP  RE5,#E8 
a08   2  7B 02    JR  C,rel02  ; 0A0C 
a0a   2  5C E7    LD   r05,#E7 
a0c   2  B0 E0    CLR  RE0 
a0e   2  B0 E1    CLR  RE1 
a10   2  6C 0B    LD   r06,#0B 
a12   2  7C 4F    LD   r07,#4F 
a14   2  8C 0A    LD   r08,#0A 
a16   2  82 26    LDE  r02,@rr06 
a18   2  A0 E6    INCW RR1 
a1a   2  82 36    LDE  r03,@rr06 
a1c   2  A0 E6    INCW RR1 
a1e   2  E0 E4    RR   RE4 
a20   2  C0 E5    RRC  RE5 
a22   2  FB 08    JR  UGE,rel08  ; 0A2C 
a24   2  02 13    ADD  r01,r03 
a26   2  40 E1    DA  RE1 
a28   2  12 02    ADC  r00,r02 
a2a   2  40 E0    DA  RE0 
a2c   2  8A E8    DJNZ  r08,relE8 
a2e   2  6C 4C    LD   r06,#4C 
a30   2  38 E0    LD  r03,RE0 
a32   3  76 E3 F0 TM   RE3,#F0 
a35   2  EB 03    JR  NZ,rel03  ; 0A3A 
a37   3  46 E3 C0 OR   RE3,#C0 
a3a   3  D6 0A 3F CALL 0A3F 
a3d   2  38 E1    LD  r03,RE1 
a3f   2  70 E3    PUSH RE3 
a41   3  D6 0A 48 CALL 0A48 
a44   2  50 E3    POP  RE3 
a46   2  F0 E3    SWAP R1 
a48   3  56 E3 0F AND  RE3,#0F 
a4b   2  AC 00    LD   r0A,#00 
a4d   2  B8 E3    LD  r0B,RE3 
a4f   3  D6 10 FC CALL L10FC 
a52   2  F3 6C    LD  @r06,r0C 
a54   1  6E       INC  r06 
a55   1  AF       RET 
a56   2  6C 40    LD   r06,#40 
a58   2  7C 10    LD   r07,#10 
a5a   2  82 36    LDE  r03,@rr06 
a5c   3  56 E3 7F AND  RE3,#7F 
a5f   2  90 E3    RL  RE3 
a61   2  90 E3    RL  RE3 
a63   2  58 E3    LD  r05,RE3 
a65   3  56 E3 01 AND  RE3,#01 
a68   3  56 E5 FC AND  RE5,#FC 
a6b   2  7C 0D    LD   r07,#0D 
a6d   2  82 46    LDE  r04,@rr06 
a6f   3  56 E4 30 AND  RE4,#30 
a72   2  F0 E4    SWAP R1 
a74   2  42 45    OR   r04,r05 
a76   1  7E       INC  r07 
a77   2  82 56    LDE  r05,@rr06 
a79   1  AF       RET 
a7a   3  D6 0A 56 CALL 0A56 
a7d   2  7C C7    LD   r07,#C7 
a7f   2  82 06    LDE  r00,@rr06 
a81   3  56 E0 01 AND  RE0,#01 
a84   1  7E       INC  r07 
a85   2  82 16    LDE  r01,@rr06 
a87   1  7E       INC  r07 
a88   2  82 26    LDE  r02,@rr06 
a8a   2  22 52    SUB  r05,r02 
a8c   2  32 41    SBC  r04,r01 
a8e   2  32 30    SBC  r03,r00 
a90   2  FB 06    JR  UGE,rel06  ; 0A98 
a92   2  3C 00    LD   r03,#00 
a94   2  4C 00    LD   r04,#00 
a96   2  5C 00    LD   r05,#00 
a98   1  AF       RET 
a99   3  D6 0B 06 CALL 0B06 
a9c   2  6B F4    JR  Z,relF4  ; 0A92 
a9e   2  6C 40    LD   r06,#40 
aa0   2  7C C7    LD   r07,#C7 
aa2   2  82 46    LDE  r04,@rr06 
aa4   3  76 E4 80 TM   RE4,#80 
aa7   2  EB 19    JR  NZ,rel19  ; 0AC2 
aa9   2  7C 0D    LD   r07,#0D 
aab   2  82 46    LDE  r04,@rr06 
aad   3  56 E4 30 AND  RE4,#30 
ab0   2  F0 E4    SWAP R1 
ab2   1  7E       INC  r07 
ab3   2  82 56    LDE  r05,@rr06 
ab5   2  7C C7    LD   r07,#C7 
ab7   2  82 26    LDE  r02,@rr06 
ab9   1  7E       INC  r07 
aba   2  82 36    LDE  r03,@rr06 
abc   2  22 53    SUB  r05,r03 
abe   2  32 42    SBC  r04,r02 
ac0   2  FB 04    JR  UGE,rel04  ; 0AC6 
ac2   2  4C 00    LD   r04,#00 
ac4   2  5C 00    LD   r05,#00 
ac6   1  AF       RET 
ac7   3  76 65 01 TM   R65,#01 
aca   2  EB AE    JR  NZ,relAE  ; 0A7A 
acc   2  8B D0    JR  relD0  ; 0A9E 
ace   3  76 65 01 TM   R65,#01 
ad1   2  EB A7    JR  NZ,relA7  ; 0A7A 
ad3   2  8B C4    JR  relC4  ; 0A99 
ad5   2  AC 40    LD   r0A,#40 
ad7   2  BC CB    LD   r0B,#CB 
ad9   2  8C 28    LD   r08,#28 
adb   2  0C 00    LD   r00,#00 
add   2  82 1A    LDE  r01,@rr0A 
adf   1  BE       INC  r0B 
ae0   2  42 01    OR   r00,r01 
ae2   2  8A F9    DJNZ  r08,relF9 
ae4   2  42 00    OR   r00,r00 
ae6   1  AF       RET 
ae7   2  AC 40    LD   r0A,#40 
ae9   2  BC CA    LD   r0B,#CA 
aeb   2  82 EA    LDE  r0E,@rr0A 
aed   2  C8 EA    LD  r0C,REA 
aef   2  D8 EE    LD  r0D,REE 
af1   3  06 ED CB ADD ED,#CB 
af4   2  92 2C    LDE  r0C,@rr02 
af6   1  DE       INC  r0D 
af7   2  92 3C    LDE  r0C,@rr03 
af9   3  06 EE 02 ADD EE,#02 
afc   3  A6 EE 28 CP  REE,#28 
aff   2  7B 02    JR  C,rel02  ; 0B03 
b01   2  B0 EE    CLR  REE 
b03   2  92 EA    LDE  r0A,@rr0E 
b05   1  AF       RET 
b06   2  2C 00    LD   r02,#00 
b08   2  3C 00    LD   r03,#00 
b0a   3  D6 0B 36 CALL 0B36 
b0d   2  EB 24    JR  NZ,rel24  ; 0B33 
b0f   2  AC 40    LD   r0A,#40 
b11   2  BC CA    LD   r0B,#CA 
b13   2  82 BA    LDE  r0B,@rr0A 
b15   3  06 EB CB ADD EB,#CB 
b18   2  C8 EB    LD  r0C,REB 
b1a   2  82 2A    LDE  r02,@rr0A 
b1c   1  BE       INC  r0B 
b1d   1  BE       INC  r0B 
b1e   3  66 E2 C0 TCM R1,IM 
b21   2  6B 10    JR  Z,rel10  ; 0B33 
b23   3  A6 EB F3 CP  REB,#F3 
b26   2  7B 02    JR  C,rel02  ; 0B2A 
b28   2  BC CB    LD   r0B,#CB 
b2a   2  A2 BC    CP  r0B,r0C 
b2c   2  6B 02    JR  Z,rel02  ; 0B30 
b2e   2  8B EA    JR  ,relEA  ; 0B1A 
b30   2  B2 CC    XOR  r0C,r0C 
b32   1  AF       RET 
b33   2  42 AA    OR   r0A,r0A 
b35   1  AF       RET 
b36   2  AC 40    LD   r0A,#40 
b38   2  BC CB    LD   r0B,#CB 
b3a   2  8C 14    LD   r08,#14 
b3c   2  82 0A    LDE  r00,@rr0A 
b3e   1  BE       INC  r0B 
b3f   2  82 1A    LDE  r01,@rr0A 
b41   1  BE       INC  r0B 
b42   2  A2 02    CP  r00,r02 
b44   2  EB 04    JR  NZ,rel04  ; 0B4A 
b46   2  A2 13    CP  r01,r03 
b48   2  6B 02    JR  Z,rel02  ; 0B4C 
b4a   2  8A F0    DJNZ  r08,relF0 
b4c   2  42 88    OR   r08,r08 
b4e   1  AF       RET 
b4f   2  00 10    DEC R10 
b51   2  00 20    DEC R20 
b53   2  00 40    DEC R40 
b55   2  00 80    DEC R80 
b57   2  01 60    DEC @R60 
b59   2  03 20    ADD  r02,@r00 
b5b   3  06 40 12 ADD 40,#12 
b5e   2  80 25    DECW rr25 
b60   2  60 51    COM  R51 
b62   2  20 B0    INC  RB0 
b64   2  19 46    LD  R46,r01 
b66   3  36 10 56 SBC  R10,#56 
b69   2  30 7F    JP  @rr7F 
b6b   3  76 30 20 TM   R30,#20 
b6e   3  ED 1F 06 JP  cc,1F06 
b71   1  AF       RET 
b72   2  70 E7    PUSH RE7 
b74   2  7C F4    LD   r07,#F4 
b76   2  82 06    LDE  r00,@rr06 
b78   3  46 E0 40 OR   RE0,#40 
b7b   2  92 06    LDE  r06,@rr00 
b7d   2  50 E7    POP  RE7 
b7f   1  AF       RET 
b80   3  76 03 01 TM   R03,#01 
b83   2  EB FA    JR  NZ,relFA  ; 0B7F 
b85   3  76 5F 80 TM   R5F,#80 
b88   2  6B F5    JR  Z,relF5  ; 0B7F 
b8a   2  6C 40    LD   r06,#40 
b8c   2  7C F4    LD   r07,#F4 
b8e   2  82 06    LDE  r00,@rr06 
b90   3  56 E0 BF AND  RE0,#BF 
b93   2  92 06    LDE  r06,@rr00 
b95   1  AF       RET 
b96   3  E6 14 0F LD   R14,#0F 
b99   3  B6 33 01 XOR  R33,#01 
b9c   3  56 33 DF AND  R33,#DF 
b9f   2  0C 40    LD   r00,#40 
ba1   2  1C 0F    LD   r01,#0F 
ba3   2  82 20    LDE  r02,@rr00 
ba5   2  29 65    LD  R65,r02 
ba7   2  0C 40    LD   r00,#40 
ba9   2  1C 57    LD   r01,#57 
bab   2  82 20    LDE  r02,@rr00 
bad   3  76 E2 10 TM   RE2,#10 
bb0   2  6B 05    JR  Z,rel05  ; 0BB7 
bb2   3  46 02 08 OR   R02,#08 
bb5   2  8B 03    JR  ,rel03  ; 0BBA 
bb7   3  56 02 F7 AND  R02,#F7 
bba   3  56 33 BF AND  R33,#BF 
bbd   2  88 43    LD  r08,R43 
bbf   3  56 E8 40 AND  RE8,#40 
bc2   3  44 E8 33 OR   R33,RE8 
bc5   3  76 1B 08 TM   R1B,#08 
bc8   2  EB 03    JR  NZ,rel03  ; 0BCD 
bca   3  56 36 7F AND  R36,#7F 
bcd   3  56 1B F7 AND  R1B,#F7 
bd0   3  76 35 20 TM   R35,#20 
bd3   2  EB 04    JR  NZ,rel04  ; 0BD9 
bd5   2  B0 12    CLR  R12 
bd7   2  B0 13    CLR  R13 
bd9   3  76 33 10 TM   R33,#10 
bdc   2  6B 06    JR  Z,rel06  ; 0BE4 
bde   3  56 3A DF AND  R3A,#DF 
be1   3  8D 0D B9 JP  cc,0DB9 
be4   3  D6 1B 42 CALL 1B42 
be7   3  76 E5 40 TM   RE5,#40 
bea   3  ED 0D 58 JP  cc,0D58 
bed   2  42 55    OR   r05,r05 
bef   3  ED 0D DB JP  cc,0DDB 
bf2   3  76 3A 01 TM   R3A,#01 
bf5   3  6D 0D DB JP  cc,0DDB 
bf8   3  D6 0D F7 CALL 0DF7 
bfb   3  ED 0D DB JP  cc,0DDB 
bfe   3  66 35 07 TCM R1,IM 
c01   2  6B 1C    JR  Z,rel1C  ; 0C1F 
c03   3  56 36 F7 AND  R36,#F7 
c06   3  56 3A DF AND  R3A,#DF 
c09   3  56 33 BF AND  R33,#BF 
c0c   3  76 30 20 TM   R30,#20 
c0f   2  6B 08    JR  Z,rel08  ; 0C19 
c11   3  76 3A 40 TM   R3A,#40 
c14   2  EB 06    JR  NZ,rel06  ; 0C1C 
c16   3  46 36 08 OR   R36,#08 
c19   3  56 3A BF AND  R3A,#BF 
c1c   3  8D 0D B9 JP  cc,0DB9 
c1f   3  D6 0E 96 CALL 0E96 
c22   3  76 35 08 TM   R35,#08 
c25   2  6B 03    JR  Z,rel03  ; 0C2A 
c27   3  D6 0E B1 CALL 0EB1 
c2a   3  76 30 20 TM   R30,#20 
c2d   2  EB 06    JR  NZ,rel06  ; 0C35 
c2f   3  76 43 80 TM   R43,#80 
c32   3  ED 0D D5 JP  cc,0DD5 
c35   3  76 35 10 TM   R35,#10 
c38   3  ED 0D 8A JP  cc,0D8A 
c3b   3  66 35 28 TCM R1,IM 
c3e   3  ED 0D D5 JP  cc,0DD5 
c41   3  44 42 42 OR   R42,R42 
c44   2  EB 11    JR  NZ,rel11  ; 0C57 
c46   3  76 12 03 TM   R12,#03 
c49   2  EB 0C    JR  NZ,rel0C  ; 0C57 
c4b   3  76 30 20 TM   R30,#20 
c4e   3  ED 0D 58 JP  cc,0D58 
c51   3  56 3A BF AND  R3A,#BF 
c54   3  8D 0D 58 JP  cc,0D58 
c57   3  E4 42 1F LD   R1F,R42 
c5a   3  56 1B FC AND  R1B,#FC 
c5d   2  08 12    LD  r00,R12 
c5f   3  56 E0 03 AND  RE0,#03 
c62   3  44 E0 1B OR   R1B,RE0 
c65   3  56 36 F7 AND  R36,#F7 
c68   3  46 3A 40 OR   R3A,#40 
c6b   3  D6 0A CE CALL 0ACE 
c6e   3  46 30 08 OR   R30,#08 
c71   3  76 65 01 TM   R65,#01 
c74   2  6B 08    JR  Z,rel08  ; 0C7E 
c76   2  28 E3    LD  r02,RE3 
c78   2  42 24    OR   r02,r04 
c7a   2  42 25    OR   r02,r05 
c7c   2  8B 04    JR  ,rel04  ; 0C82 
c7e   2  28 E4    LD  r02,RE4 
c80   2  42 25    OR   r02,r05 
c82   3  ED 0C 8B JP  cc,0C8B 
c85   3  76 12 20 TM   R12,#20 
c88   3  ED 0D 58 JP  cc,0D58 
c8b   2  28 12    LD  r02,R12 
c8d   3  56 E2 03 AND  RE2,#03 
c90   3  76 65 01 TM   R65,#01 
c93   2  6B 0B    JR  Z,rel0B  ; 0CA0 
c95   2  68 42    LD  r06,R42 
c97   2  22 56    SUB  r05,r06 
c99   2  32 42    SBC  r04,r02 
c9b   3  36 E3 00 SBC  RE3,#00 
c9e   2  8B 06    JR  ,rel06  ; 0CA6 
ca0   2  38 42    LD  r03,R42 
ca2   2  22 53    SUB  r05,r03 
ca4   2  32 42    SBC  r04,r02 
ca6   3  7D 0D 53 JP  cc,0D53 
ca9   3  56 30 F7 AND  R30,#F7 
cac   3  76 36 10 TM   R36,#10 
caf   3  6D 0D 53 JP  cc,0D53 
cb2   3  76 12 80 TM   R12,#80 
cb5   3  ED 0D 53 JP  cc,0D53 
cb8   3  76 65 01 TM   R65,#01 
cbb   2  6B 09    JR  Z,rel09  ; 0CC6 
cbd   2  38 40    LD  r03,R40 
cbf   2  28 41    LD  r02,R41 
cc1   3  D6 0A E7 CALL 0AE7 
cc4   2  8B 1F    JR  ,rel1F  ; 0CE5 
cc6   3  D6 0B 06 CALL 0B06 
cc9   2  38 40    LD  r03,R40 
ccb   2  28 41    LD  r02,R41 
ccd   2  00 EB    DEC REB 
ccf   2  92 3A    LDE  r0A,@rr03 
cd1   2  00 EB    DEC REB 
cd3   2  92 2A    LDE  r0A,@rr02 
cd5   3  26 EB C9 SUB  REB,#C9 
cd8   3  A6 EB 28 CP  REB,#28 
cdb   2  7B 02    JR  C,rel02  ; 0CDF 
cdd   2  B0 EB    CLR  REB 
cdf   2  C8 EB    LD  r0C,REB 
ce1   2  BC CA    LD   r0B,#CA 
ce3   2  92 CA    LDE  r0A,@rr0C 
ce5   3  76 65 01 TM   R65,#01 
ce8   2  6B 32    JR  Z,rel32  ; 0D1C 
cea   2  4C 40    LD   r04,#40 
cec   2  5C C7    LD   r05,#C7 
cee   2  82 04    LDE  r00,@rr04 
cf0   3  56 E0 01 AND  RE0,#01 
cf3   1  5E       INC  r05 
cf4   2  82 14    LDE  r01,@rr04 
cf6   1  5E       INC  r05 
cf7   2  82 24    LDE  r02,@rr04 
cf9   2  68 12    LD  r06,R12 
cfb   3  56 E6 03 AND  RE6,#03 
cfe   3  04 42 E2 ADD  RE2,R42 
d01   2  12 16    ADC  r01,r06 
d03   3  16 E0 00 ADC  RE0,#00 
d06   2  92 24    LDE  r04,@rr02 
d08   2  00 E5    DEC RE5 
d0a   2  92 14    LDE  r04,@rr01 
d0c   2  00 E5    DEC RE5 
d0e   2  82 14    LDE  r01,@rr04 
d10   3  56 E1 FE AND  RE1,#FE 
d13   3  56 E0 01 AND  RE0,#01 
d16   2  42 01    OR   r00,r01 
d18   2  92 04    LDE  r04,@rr00 
d1a   2  8B 26    JR  ,rel26  ; 0D42 
d1c   2  4C 40    LD   r04,#40 
d1e   2  5C C7    LD   r05,#C7 
d20   2  82 04    LDE  r00,@rr04 
d22   3  56 E0 03 AND  RE0,#03 
d25   1  5E       INC  r05 
d26   2  82 14    LDE  r01,@rr04 
d28   2  28 12    LD  r02,R12 
d2a   3  56 E2 03 AND  RE2,#03 
d2d   3  04 42 E1 ADD  RE1,R42 
d30   2  12 02    ADC  r00,r02 
d32   2  92 14    LDE  r04,@rr01 
d34   2  00 E5    DEC RE5 
d36   2  82 14    LDE  r01,@rr04 
d38   3  56 E1 FC AND  RE1,#FC 
d3b   3  56 E0 03 AND  RE0,#03 
d3e   2  42 01    OR   r00,r01 
d40   2  92 04    LDE  r04,@rr00 
d42   2  6C 40    LD   r06,#40 
d44   3  D6 0B 72 CALL 0B72 
d47   3  56 3A BF AND  R3A,#BF 
d4a   3  56 30 3F AND  R30,#3F 
d4d   3  56 36 EF AND  R36,#EF 
d50   3  8D 0D E1 JP  cc,0DE1 
d53   3  76 12 80 TM   R12,#80 
d56   2  EB 4D    JR  NZ,rel4D  ; 0DA5 
d58   3  76 35 20 TM   R35,#20 
d5b   2  6B 11    JR  Z,rel11  ; 0D6E 
d5d   2  18 13    LD  r01,R13 
d5f   2  42 11    OR   r01,r01 
d61   2  6B 0B    JR  Z,rel0B  ; 0D6E 
d63   3  76 30 04 TM   R30,#04 
d66   2  EB 06    JR  NZ,rel06  ; 0D6E 
d68   3  46 30 20 OR   R30,#20 
d6b   3  8D 1F 1E JP  cc,1F1E 
d6e   3  76 12 80 TM   R12,#80 
d71   2  6B 08    JR  Z,rel08  ; 0D7B 
d73   3  D6 1B 42 CALL 1B42 
d76   3  76 E5 40 TM   RE5,#40 
d79   2  EB 2A    JR  NZ,rel2A  ; 0DA5 
d7b   3  44 42 42 OR   R42,R42 
d7e   3  ED 0D DB JP  cc,0DDB 
d81   3  76 12 03 TM   R12,#03 
d84   3  ED 0D DB JP  cc,0DDB 
d87   3  8D 0D D5 JP  cc,0DD5 
d8a   3  46 36 08 OR   R36,#08 
d8d   3  76 30 20 TM   R30,#20 
d90   2  6B 0A    JR  Z,rel0A  ; 0D9C 
d92   3  76 3A 40 TM   R3A,#40 
d95   2  6B 0E    JR  Z,rel0E  ; 0DA5 
d97   3  56 36 F7 AND  R36,#F7 
d9a   2  8B 09    JR  ,rel09  ; 0DA5 
d9c   3  D6 0D E5 CALL 0DE5 
d9f   3  56 36 EF AND  R36,#EF 
da2   3  56 36 F7 AND  R36,#F7 
da5   3  46 3A 20 OR   R3A,#20 
da8   3  76 3A 10 TM   R3A,#10 
dab   2  6B 0C    JR  Z,rel0C  ; 0DB9 
dad   3  76 3A 80 TM   R3A,#80 
db0   2  6B 07    JR  Z,rel07  ; 0DB9 
db2   3  56 3A 7F AND  R3A,#7F 
db5   3  E6 14 01 LD   R14,#01 
db8   1  AF       RET 
db9   3  56 02 FE AND  R02,#FE 
dbc   3  76 3A 08 TM   R3A,#08 
dbf   2  EB 07    JR  NZ,rel07  ; 0DC8 
dc1   3  E6 14 07 LD   R14,#07 
dc4   3  46 3A 08 OR   R3A,#08 
dc7   1  AF       RET 
dc8   3  56 58 7F AND  R58,#7F 
dcb   3  76 58 40 TM   R58,#40 
dce   2  EB 11    JR  NZ,rel11  ; 0DE1 
dd0   3  56 02 FD AND  R02,#FD 
dd3   2  8B 0C    JR  ,rel0C  ; 0DE1 
dd5   3  46 36 08 OR   R36,#08 
dd8   3  D6 0E 30 CALL 0E30 
ddb   3  56 3A DF AND  R3A,#DF 
dde   3  D6 19 F7 CALL 19F7 
de1   3  56 35 C0 AND  R35,#C0 
de4   1  AF       RET 
de5   3  76 3A 40 TM   R3A,#40 
de8   2  6B 0C    JR  Z,rel0C  ; 0DF6 
dea   3  56 36 EF AND  R36,#EF 
ded   3  56 3A BF AND  R3A,#BF 
df0   3  56 30 3F AND  R30,#3F 
df3   3  E6 61 02 LD   R61,#02 
df6   1  AF       RET 
df7   3  66 33 02 TCM R1,IM 
dfa   2  6B 33    JR  Z,rel33  ; 0E2F 
dfc   3  76 3E 80 TM   R3E,#80 
dff   2  EB 2E    JR  NZ,rel2E  ; 0E2F 
e01   3  D6 1E 75 CALL 1E75 
e04   2  EB 0B    JR  NZ,rel0B  ; 0E11 
e06   2  8C 48    LD   r08,#48 
e08   3  D6 1F DA CALL 1FDA 
e0b   2  72 04    TM   r00,r04 
e0d   2  EB 0F    JR  NZ,rel0F  ; 0E1E 
e0f   2  8B 1F    JR  ,rel1F  ; 0E30 
e11   3  76 35 01 TM   R35,#01 
e14   2  EB 03    JR  NZ,rel03  ; 0E19 
e16   3  D6 0E 30 CALL 0E30 
e19   3  76 36 02 TM   R36,#02 
e1c   2  6B 12    JR  Z,rel12  ; 0E30 
e1e   3  76 36 40 TM   R36,#40 
e21   2  EB 0C    JR  NZ,rel0C  ; 0E2F 
e23   3  D6 24 39 CALL 2439 
e26   3  56 3E 1F AND  R3E,#1F 
e29   3  D6 1E 99 CALL 1E99 
e2c   3  46 36 40 OR   R36,#40 
e2f   1  AF       RET 
e30   3  56 36 BD AND  R36,#BD 
e33   3  A6 61 08 CP  R61,#08 
e36   2  EB 03    JR  NZ,rel03  ; 0E3B 
e38   3  E6 61 02 LD   R61,#02 
e3b   2  B0 E0    CLR  RE0 
e3d   2  42 00    OR   r00,r00 
e3f   1  AF       RET 
e40   3  46 35 01 OR   R35,#01 
e43   2  29 40    LD  R40,r02 
e45   2  39 43    LD  R43,r03 
e47   2  88 E3    LD  r08,RE3 
e49   3  56 E8 0F AND  RE8,#0F 
e4c   3  56 36 FD AND  R36,#FD 
e4f   3  D6 1E 75 CALL 1E75 
e52   2  6B 15    JR  Z,rel15  ; 0E69 
e54   2  2C FF    LD   r02,#FF 
e56   2  3C FF    LD   r03,#FF 
e58   2  1C 11    LD   r01,#11 
e5a   3  D6 05 A5 CALL 05A5 
e5d   2  6B 0B    JR  Z,rel0B  ; 0E6A 
e5f   3  56 E9 0F AND  RE9,#0F 
e62   2  A2 89    CP  r08,r09 
e64   2  7B 04    JR  C,rel04  ; 0E6A 
e66   3  46 36 02 OR   R36,#02 
e69   1  AF       RET 
e6a   3  56 36 BD AND  R36,#BD 
e6d   1  AF       RET 
e6e   3  46 35 02 OR   R35,#02 
e71   2  1C 15    LD   r01,#15 
e73   2  8B 05    JR  ,rel05  ; 0E7A 
e75   3  46 35 04 OR   R35,#04 
e78   2  1C 13    LD   r01,#13 
e7a   3  D6 05 A5 CALL 05A5 
e7d   3  D6 0E B7 CALL 0EB7 
e80   2  6B 03    JR  Z,rel03  ; 0E85 
e82   3  46 35 10 OR   R35,#10 
e85   1  AF       RET 
e86   3  46 35 08 OR   R35,#08 
e89   2  39 41    LD  R41,r03 
e8b   2  29 42    LD  R42,r02 
e8d   1  AF       RET 
e8e   3  46 35 20 OR   R35,#20 
e91   2  29 12    LD  R12,r02 
e93   2  39 13    LD  R13,r03 
e95   1  AF       RET 
e96   2  AC 04    LD   r0A,#04 
e98   2  1C 17    LD   r01,#17 
e9a   2  38 40    LD  r03,R40 
e9c   3  76 35 08 TM   R35,#08 
e9f   2  6B 0B    JR  Z,rel0B  ; 0EAC 
ea1   2  28 41    LD  r02,R41 
ea3   3  D6 05 A5 CALL 05A5 
ea6   2  6B 05    JR  Z,rel05  ; 0EAD 
ea8   1  1E       INC  r01 
ea9   1  1E       INC  r01 
eaa   2  AA F7    DJNZ  r0A,relF7 
eac   1  AF       RET 
ead   3  46 35 10 OR   R35,#10 
eb0   1  AF       RET 
eb1   2  AC 14    LD   r0A,#14 
eb3   2  1C CB    LD   r01,#CB 
eb5   2  8B E5    JR  ,relE5  ; 0E9C 
eb7   2  B2 42    XOR  r04,r02 
eb9   2  52 42    AND  r04,r02 
ebb   2  EB 04    JR  NZ,rel04  ; 0EC1 
ebd   2  B2 53    XOR  r05,r03 
ebf   2  52 53    AND  r05,r03 
ec1   1  AF       RET 
ec2   2  02 10    ADD  r01,r00 
ec4   1  1F       ------- 
ec5   2  2A 01    DJNZ  r02,rel01 
ec7   2  11 20    RLC  @R20 
ec9   2  4A 00    DJNZ  r04,rel00 
ecb   2  18 1E    LD  r01,R1E 
ecd   3  C6 09 0E ------- 
ed0   3  1D BA C0 JP  cc,BAC0 
ed3   1  0F       ------- 
ed4   2  00 10    DEC R10 
ed6   1  1F       ------- 
ed7   3  24 01 19 SUB  R19,R01 
eda   2  20 60    INC  R60 
edc   2  C0 0F    RRC  R0F 
ede   2  00 10    DEC R10 
ee0   1  1F       ------- 
ee1   2  2A 02    DJNZ  r02,rel02 
ee3   3  15 1F 5D ADC  @R5D,R1F 
ee6   3  05 1A 1F ADD  @R1F,R1A 
ee9   2  FC 06    LD   r0F,#06 
eeb   2  1B 1F    JR  LT,rel1F  ; 0F0C 
eed   2  FC 02    LD   r0F,#02 
eef   2  1C 1F    LD   r01,#1F 
ef1   2  61 02    COM  @R02 
ef3   3  1D 1F 85 JP  cc,1F85 
ef6   2  02 13    ADD  r01,r03 
ef8   1  1F       ------- 
ef9   3  B4 03 14 XOR  R14,R03 
efc   1  1F       ------- 
efd   2  92 04    LDE  r04,@rr00 
eff   1  0E       INC  r00 
f00   1  1E       INC  r01 
f01   2  E0 01    RR   R01 
f03   2  11 20    RLC  @R20 
f05   2  4A 12    DJNZ  r04,rel12 
f07   2  18 24    LD  r01,R24 
f09   1  1F       ------- 
f0a   2  C0 0F    RRC  R0F 
f0c   2  02 13    ADD  r01,r03 
f0e   1  1F       ------- 
f0f   3  9D 02 0F JP  cc,020F 
f12   2  1C F7    LD   r01,#F7 
f14   2  02 0E    ADD  r00,r0E 
f16   1  1E       INC  r01 
f17   3  ED 02 0F JP  cc,020F 
f1a   2  1C F1    LD   r01,#F1 
f1c   3  05 1A 20 ADD  @R20,R1A 
f1f   3  05 02 0F ADD  @R0F,R02 
f22   2  1C F7    LD   r01,#F7 
f24   3  06 1B 20 ADD 1B,#20 
f27   3  05 02 0F ADD  @R0F,R02 
f2a   2  1C F7    LD   r01,#F7 
f2c   2  02 14    ADD  r01,r04 
f2e   1  1E       INC  r01 
f2f   3  15 00 10 ADC  @R10,R00 
f32   1  1F       ------- 
f33   2  2A 05    DJNZ  r02,rel05 
f35   2  1A 1F    DJNZ  r01,rel1F 
f37   2  FC 06    LD   r0F,#06 
f39   2  1B 1F    JR  LT,rel1F  ; 0F5A 
f3b   2  FC 02    LD   r0F,#02 
f3d   2  13 1F    ADC  r01,@r0F 
f3f   3  B4 08 0E XOR  R0E,R08 
f42   3  1D EE 01 JP  cc,EE01 
f45   2  11 20    RLC  @R20 
f47   2  4A C0    DJNZ  r04,relC0 
f49   1  0F       ------- 
f4a   2  0A 14    DJNZ  r00,rel14 
f4c   1  1E       INC  r01 
f4d   2  29 09    LD  R09,r02 
f4f   1  0E       INC  r00 
f50   3  1D D7 00 JP  cc,D700 
f53   1  0F       ------- 
f54   2  1C F4    LD   r01,#F4 
f56   2  00 10    DEC R10 
f58   1  1E       INC  r01 
f59   3  56 14 18 AND  R14,#18 
f5c   2  23 05    SUB  r00,@r05 
f5e   2  0B 14    JR  ,rel14  ; 0F74 
f60   1  1E       INC  r01 
f61   3  66 0C 0E TCM R1,IM 
f64   3  1D D9 0B JP  cc,D90B 
f67   1  0F       ------- 
f68   1  1E       INC  r01 
f69   3  66 00 10 TCM R1,IM 
f6c   1  1E       INC  r01 
f6d   3  56 0D 1A AND  R0D,#1A 
f70   1  1F       ------- 
f71   2  FC 0E    LD   r0F,#0E 
f73   2  1B 1F    JR  LT,rel1F  ; 0F94 
f75   2  FC 0B    LD   r0F,#0B 
f77   2  13 1F    ADC  r01,@r0F 
f79   3  AD 0F 0E JP  cc,0F0E 
f7c   1  1E       INC  r01 
f7d   2  E0 11    RR   R11 
f7f   3  14 1F 92 ADC  R92,R1F 
f82   2  C0 0F    RRC  R0F 
f84   2  00 10    DEC R10 
f86   1  1E       INC  r01 
f87   3  56 10 14 AND  R10,#14 
f8a   1  1E       INC  r01 
f8b   3  35 0C 0E SBC  @R0E,R0C 
f8e   3  1D EB 0A JP  cc,EB0A 
f91   1  0F       ------- 
f92   1  1E       INC  r01 
f93   1  2E       INC  r02 
f94   3  0D 1A 20 JP  cc,1A20 
f97   3  05 0B 0F ADD  @R0F,R0B 
f9a   2  1C F7    LD   r01,#F7 
f9c   1  0E       INC  r00 
f9d   2  1B 20    JR  LT,rel20  ; 0FBF 
f9f   3  05 0B 0F ADD  @R0F,R0B 
fa2   2  1C F7    LD   r01,#F7 
fa4   2  0B 0E    JR  ,rel0E  ; 0FB4 
fa6   1  1E       INC  r01 
fa7   3  ED 0B 0F JP  cc,0B0F 
faa   2  1C F1    LD   r01,#F1 
fac   2  00 10    DEC R10 
fae   1  1E       INC  r01 
faf   3  56 0A 14 AND  R0A,#14 
fb2   1  1E       INC  r01 
fb3   2  4B 10    JR  OV,rel10  ; 0FC5 
fb5   1  0E       INC  r00 
fb6   3  1D EB 0A JP  cc,EB0A 
fb9   1  0F       ------- 
fba   1  1E       INC  r01 
fbb   1  2E       INC  r02 
fbc   2  0B 13    JR  ,rel13  ; 0FD1 
fbe   1  1F       ------- 
fbf   2  99 0B    LD  R0B,r09 
fc1   1  0F       ------- 
fc2   2  1C F7    LD   r01,#F7 
fc4   2  02 0E    ADD  r00,r0E 
fc6   3  24 30 02 SUB  R02,R30 
fc9   2  19 0B    LD  R0B,r01 
fcb   2  63 02    TCM r1,Ir2 
fcd   2  10 24    RLC  R24 
fcf   2  4A 22    DJNZ  r04,rel22 
fd1   2  13 24    ADC  r02,@r04 
fd3   3  56 24 12 AND  R24,#12 
fd6   3  24 5E 23 SUB  R23,R5E 
fd9   3  14 24 56 ADC  R56,R24 
fdc   2  02 15    ADD  r01,r05 
fde   3  24 2A 13 SUB  R13,R2A 
fe1   2  1C 24    LD   r01,#24 
fe3   3  14 02 0F ADC  R0F,R02 
fe6   3  24 30 00 SUB  R00,R30 
fe9   2  10 1E    RLC  R1E 
feb   3  56 15 1C AND  R15,#1C 
fee   2  23 11    SUB  r01,@r01 
ff0   2  21 1D    INC  @R1D 
ff2   2  20 D4    INC  RD4 
ff4   2  C0 0F    RRC  R0F 
ff6   2  00 10    DEC R10 
ff8   3  24 DD 15 SUB  R15,RDD 
ffb   2  1C 23    LD   r01,#23 
ffd   2  11 17    RLC  @R17 
fff   3  14 23 7A ADC  R7A,R23 
1002   3  16 0E 23 ADC  R0E,#23 
1005   2  50 C0    POP  RC0 
1007   1  0F       ------- 
1008   3  16 10 24 ADC  R10,#24 
100b   3  DD 15 1C JP  cc,151C 
100e   2  23 11    SUB  r01,@r01 
1010   3  17 14 23 ADC IR1,IM 
1013   2  7A 16    DJNZ  r07,rel16 
1015   1  0E       INC  r00 
1016   2  23 61    SUB  r06,@r01 
1018   2  C0 0F    RRC  R0F 
101a   2  00 10    DEC R10 
101c   3  24 DD 15 SUB  R15,RDD 
101f   2  1C 23    LD   r01,#23 
1021   2  11 17    RLC  @R17 
1023   2  13 23    ADC  r02,@r03 
1025   2  B9 18    LD  R18,r0B 
1027   3  14 23 ED ADC  RED,R23 
102a   2  C0 0F    RRC  R0F 
102c   2  00 10    DEC R10 
102e   3  24 DD 15 SUB  R15,RDD 
1031   2  1C 23    LD   r01,#23 
1033   2  11 15    RLC  @R15 
1035   3  14 23 29 ADC  R29,R23 
1038   2  18 13    LD  r01,R13 
103a   2  23 F5    SUB  r0F,@r05 
103c   2  C0 0F    RRC  R0F 
103e   2  00 10    DEC R10 
1040   1  1E       INC  r01 
1041   3  56 21 1D AND  R21,#1D 
1044   2  20 D4    INC  RD4 
1046   2  1A 14    DJNZ  r01,rel14 
1048   2  21 15    INC  @R15 
104a   2  19 13    LD  R13,r01 
104c   2  21 01    INC  @R01 
104e   2  C0 0F    RRC  R0F 
1050   2  00 10    DEC R10 
1052   1  1E       INC  r01 
1053   3  56 21 1D AND  R21,#1D 
1056   2  20 D4    INC  RD4 
1058   2  1C 14    LD   r01,#14 
105a   2  21 90    INC  @R90 
105c   2  1B 0E    JR  LT,rel0E  ; 106C 
105e   2  21 6B    INC  @R6B 
1060   2  C0 0F    RRC  R0F 
1062   2  00 10    DEC R10 
1064   1  1E       INC  r01 
1065   3  56 21 1D AND  R21,#1D 
1068   2  20 D4    INC  RD4 
106a   2  1C 14    LD   r01,#14 
106c   2  21 90    INC  @R90 
106e   2  1B 0E    JR  LT,rel0E  ; 107E 
1070   2  21 7B    INC  @R7B 
1072   2  C0 0F    RRC  R0F 
1074   2  00 10    DEC R10 
1076   1  1E       INC  r01 
1077   3  56 21 1D AND  R21,#1D 
107a   2  20 D4    INC  RD4 
107c   2  1C 13    LD   r01,#13 
107e   2  21 CE    INC  @RCE 
1080   3  1D 14 21 JP  cc,1421 
1083   1  FE       INC  r0F 
1084   2  C0 0F    RRC  R0F 
1086   2  00 10    DEC R10 
1088   1  1E       INC  r01 
1089   3  56 21 1D AND  R21,#1D 
108c   2  20 D4    INC  RD4 
108e   1  1F       ------- 
108f   3  14 22 3F ADC  R3F,R22 
1092   1  1E       INC  r01 
1093   1  0E       INC  r00 
1094   2  22 15    SUB  r01,r05 
1096   2  C0 0F    RRC  R0F 
1098   2  00 10    DEC R10 
109a   1  1E       INC  r01 
109b   3  56 21 1D AND  R21,#1D 
109e   2  20 D4    INC  RD4 
10a0   1  1F       ------- 
10a1   3  14 22 3F ADC  R3F,R22 
10a4   1  1E       INC  r01 
10a5   1  0E       INC  r00 
10a6   2  22 25    SUB  r02,r05 
10a8   2  C0 0F    RRC  R0F 
10aa   1  1F       ------- 
10ab   2  19 22    LD  R22,r01 
10ad   2  AA 00    DJNZ  r0A,rel00 
10af   2  10 1E    RLC  R1E 
10b1   3  56 21 1D AND  R21,#1D 
10b4   2  22 D3    SUB  r0D,r03 
10b6   2  21 14    INC  @R14 
10b8   2  22 B8    SUB  r0B,r08 
10ba   2  20 0E    INC  R0E 
10bc   2  22 9A    SUB  r09,r0A 
10be   2  C0 0F    RRC  R0F 
10c0   2  00 10    DEC R10 
10c2   1  1E       INC  r01 
10c3   3  56 21 1D AND  R21,#1D 
10c6   2  22 D3    SUB  r0D,r03 
10c8   2  21 14    INC  @R14 
10ca   2  22 B8    SUB  r0B,r08 
10cc   2  20 0E    INC  R0E 
10ce   2  22 A4    SUB  r0A,r04 
10d0   2  C0 0F    RRC  R0F 
10d2   2  21 1D    INC  @R1D 
10d4   2  20 D4    INC  RD4 
10d6   2  00 10    DEC R10 
10d8   1  1E       INC  r01 
10d9   3  56 21 13 AND  R21,#13 
10dc   2  20 DE    INC  RDE 
10de   2  19 14    LD  R14,r01 
10e0   2  20 F3    INC  RF3 
10e2   2  C0 0F    RRC  R0F 
10e4   2  22 13    SUB  r01,r03 
10e6   3  24 56 02 SUB  R02,R56 
10e9   1  0F       ------- 
10ea   3  24 30 23 SUB  R23,R30 
10ed   3  14 24 56 ADC  R56,R24 
10f0   2  02 0F    ADD  r00,r0F 
10f2   3  24 30 24 SUB  R24,R30 
10f5   2  12 24    ADC  r02,r04 
10f7   1  5E       INC  r05 
10f8   2  02 0F    ADD  r00,r0F 
10fa   3  24 30 
;-----------------------------------------------------
L10fc:  2  70 EB   PUSH REB
10fe	  CC 11    LD  r1,#11
1100  	  DC 1D    LD r1,#1D
1102      90 EA    RL	REA
1104   2  02 DA    ADD  r0D,r0A 
1106   3  16 EC 00 ADC  REC,#00 
1109   2  C2 AC    LDC r1,Irr2 
110b   2  A0 EC    INCW RR1 
110d   2  C2 BC    LDC r1,Irr2 
110f   2  50 EC    POP  REC 
1111   2  02 BC    ADD  r0B,r0C 
1113   3  16 EA 00 ADC  REA,#00 
1116   2  C2 CA    LDC r1,Irr2 
1118   2  A0 EA    INCW RR1 
111a   2  C2 DA    LDC r1,Irr2 
L111c:   1  AF       RET 

111d   2  11 39    RLC  @R39 
111f   2  11 F3    RLC  @RF3 
1121   2  12 59    ADC  r05,r09 
1123   2  12 0F    ADC  r00,r0F 
1125   2  11 99    RLC  @R99 
1127   2  11 D7    RLC  @RD7 
1129   2  11 E1    RLC  @RE1 
112b   2  11 E3    RLC  @RE3 
112d   2  11 E5    RLC  @RE5 
112f   2  11 E7    RLC  @RE7 
1131   2  00 00    DEC R00 
1133   2  11 59    RLC  @R59 
1135   2  11 49    RLC  @R49 
1137   2  12 03    ADC  r00,r03 
1139   1  3F       ------- 
113a   2  30 5B    JP  @rr5B 
113c   2  79 74    LD  R74,r07 
113e   3  6D 6F 38 JP  cc,6F38 
1141   1  7F       HALT 
1142   3  7D 0F 5C JP  cc,0F5C 
1145   2  00 40    DEC R40 
1147   1  7E       INC  r07 
1148   1  5E       INC  r05 
1149   1  3F       ------- 
114a   2  30 5B    JP  @rr5B 
114c   2  79 74    LD  R74,r07 
114e   3  6D 6F 38 JP  cc,6F38 
1151   1  7F       HALT 
1152   3  7D 7E 67 JP  cc,7E67 
1155   1  0F       ------- 
1156   2  73 4F    TM   r04,@r0F 
1158   1  4E       INC  r04 
1159   2  00 6D    DEC R6D 
115b   2  23 62    SUB  r06,@r02 
115d   1  1E       INC  r01 
115e   2  3C 63    LD   r03,#63 
1160   2  62 08    TCM R1,R2 
1162   1  0E       INC  r00 
1163   2  23 4F    SUB  r04,@r0F 
1165   3  27 33 4F SUB  @R33,#4F 
1168   2  73 08    TM   r00,@r08 
116a   1  0E       INC  r00 
116b   3  66 23 00 TCM R1,IM 
116e   1  4E       INC  r04 
116f   2  42 02    OR   r00,r02 
1171   2  00 6D    DEC R6D 
1173   2  7B 47    JR  C,rel47  ; 11BC 
1175   2  00 7E    DEC R7E 
1177   3  07 07 00 ADD @07,#00 
117a   1  7E       INC  r07 
117b   2  62 62    TCM R1,R2 
117d   2  00 5E    DEC R5E 
117f   2  62 62    TCM R1,R2 
1181   1  4F       WDH 
1182   2  40 00    DA  R00 
1184   2  00 0F    DEC R0F 
1186   3  66 00 00 TCM R1,IM 
1189   2  00 00    DEC R00 
118b   3  76 06 4E TM   R06,#4E 
118e   3  37 07 07 SBC  @R07,#07 
1191   1  0F       ------- 
1192   2  42 73    OR   r07,r03 
1194   3  47 5E 4F OR  @R5E,#4F 
1197   2  00 00    DEC R00 
1199   2  01 66    DEC @R66 
119b   2  01 AB    DEC @RAB 
119d   2  02 0D    ADD  r00,r0D 
119f   2  02 90    ADD  r09,r00 
11a1   2  02 90    ADD  r09,r00 
11a3   2  02 90    ADD  r09,r00 
11a5   2  02 90    ADD  r09,r00 
11a7   2  02 90    ADD  r09,r00 
11a9   2  02 90    ADD  r09,r00 
11ab   2  02 90    ADD  r09,r00 
11ad   2  02 90    ADD  r09,r00 
11af   2  02 90    ADD  r09,r00 
11b1   2  11 1C    RLC  @R1C 
11b3   2  11 1C    RLC  @R1C 
11b5   2  11 1C    RLC  @R1C 
11b7   3  05 F5 11 ADD  @R11,RF5 
11ba   2  1C 04    LD   r01,#04 
11bc   2  6B 04    JR  Z,rel04  ; 11C2 
11be   2  68 04    LD  r06,R04 
11c0   1  6E       INC  r06 
11c1   1  0E       INC  r00 
11c2   1  8E       INC  r08 
11c3   3  04 65 0E ADD  R0E,R65 
11c6   3  86 03 B0 ------- 
11c9   2  03 D1    ADD  r0D,@r01 
11cb   2  11 1C    RLC  @R1C 
11cd   3  04 2C 04 ADD  R04,R2C 
11d0   2  41 0E    DA  @R0E 
11d2   2  40 0E    DA  R0E 
11d4   1  6E       INC  r06 
11d5   1  0E       INC  r00 
11d6   3  75 02 B0 TM   @RB0,R02 
11d9   2  20 6E    INC  R6E 
11db   2  20 73    INC  R73 
11dd   2  20 81    INC  R81 
11df   2  20 99    INC  R99 
11e1   2  20 C9    INC  RC9 
11e3   2  1C F7    LD   r01,#F7 
11e5   3  06 53 00 ADD 53,#00 
11e8   2  FC 07    LD   r0F,#07 
11ea   2  E2 07    ------- 
11ec   2  EB 08    JR  NZ,rel08  ; 11F6 
11ee   3  07 08 45 ADD @08,#45 
11f1   2  08 85    LD  r00,R85 
11f3   2  0B 96    JR  ,rel96  ; 118B 
11f5   2  08 AB    LD  r00,RAB 
11f7   2  1A DF    DJNZ  r01,relDF 
11f9   2  20 6E    INC  R6E 
11fb   2  20 3E    INC  R3E 
11fd   3  24 36 1E SUB  R1E,R36 
1200   2  F2 00    ------- 
1202   2  0C 07    LD   r00,#07 
1204   2  32 07    SBC  r00,r07 
1206   3  37 07 37 SBC  @R07,#37 
1209   3  07 70 11 ADD @70,#11 
120c   2  1C 07    LD   r01,#07 
120e   3  B6 0E C2 XOR  R0E,#C2 
1211   1  0E       INC  r00 
1212   3  D4 0E DE CALL Irr1 
1215   1  0F       ------- 
1216   2  0C 0F    LD   r00,#0F 
1218   3  14 0F 1C ADC  R1C,R0F 
121b   1  0F       ------- 
121c   3  24 0F 2C SUB  R2C,R0F 
121f   1  0F       ------- 
1220   2  2C 0F    LD   r02,#0F 
1222   2  4A 0F    DJNZ  r04,rel0F 
1224   3  56 0F 6A AND  R0F,#6A 
1227   1  0F       ------- 
1228   3  84 0F 94 ------- 
122b   1  0F       ------- 
122c   2  9C 0F    LD   r09,#0F 
122e   3  A4 0F AC CP  RAC,R0F 
1231   1  0F       ------- 
1232   2  BC 0F    LD   r0B,#0F 
1234   3  C4 0F E0 ------- 
1237   1  0F       ------- 
1238   2  E8 0F    LD  r0E,R0F 
123a   3  F6 10 08 ------- 
123d   2  10 1A    RLC  R1A 
123f   2  10 2C    RLC  R2C 
1241   2  10 3E    RLC  R3E 
1243   2  10 50    RLC  R50 
1245   2  10 62    RLC  R62 
1247   2  10 74    RLC  R74 
1249   2  10 86    RLC  R86 
124b   2  10 98    RLC  R98 
124d   2  10 AA    RLC  RAA 
124f   2  10 C0    RLC  RC0 
1251   2  10 D2    RLC  RD2 
1253   2  10 E4    RLC  RE4 
1255   2  10 EC    RLC  REC 
1257   2  10 F4    RLC  RF4 
1259   1  FF       NOP 
125a   2  03 11    ADD  r01,@r01 
125c   2  09 1B    LD  R1B,r00 
125e   3  06 14 10 ADD 14,#10 
1261   2  18 01    LD  r01,R01 
1263   3  16 07 1D ADC  R07,#1D 
1266   3  04 13 15 ADD  R15,R13 
1269   2  19 02    LD  R02,r01 
126b   3  17 08 1A ADC IR1,IM 
126e   3  05 12 00 ADD  @R00,R12 
1271   2  90 9B    RL  R9B 
1273   2  9A FF    DJNZ  r09,relFF 
1275   2  1C FF    LD   r01,#FF 
1277   1  FF       NOP 
1278   1  FF       NOP 
;-------- IRQ 1 ---------------
L1279:   3  56 F1 03 AND  RF1,#03 ; timer mode
127c   3  56 FB FD AND  RFB,#FD 
127f   3  E6 F3 12 LD   RF3,#12 ; T1 prescaler
1282   3  76 66 02 TM   R66,#02 
1285   3  ED 24 FF JP  cc,24FF 
1288   3  E6 F2 41 LD   RF2,#41 
128b   3  46 F1 0C OR   RF1,#0C ; timer mode
128e   2  8B 1B    JR  rel1B  ; 12AB 
;---------- IRQ 5 --------------
L1290:   3  56 F1 03 AND  RF1,#03 ; timer mode
1293   2  31 00    SRP  #00 
1295   1  FF       NOP 
1296   1  FF       NOP 
1297   2  30 56    JP  @rr56 
1299   3  D6 15 42 CALL 1542 
129c   3  E6 F2 D0 LD   RF2,#D0 
129f   3  46 F1 0C OR   RF1,#0C 
12a2   3  46 36 04 OR   R36,#04 
12a5   3  E6 55 14 LD   R55,#14 
12a8   3  8D 13 D3 JP  cc,13D3 
L12ab:   3  D6 15 42 CALL 1542 
12ae   2  9C 09    LD   r09,#09 
12b0   3  E6 F3 12 LD   RF3,#12 ; T1 prescaler
12b3   3  E6 F2 48 LD   RF2,#48 
12b6   3  56 FA DB AND  RFA,#DB ; IRQ register
12b9   3  46 F1 2C OR   RF1,#2C 
12bc   3  76 FA 04 TM   RFA,#04 ; IRQ register
12bf   2  EB 0B    JR  NZ,rel0B  ; 12CC 
12c1   2  9A F9    DJNZ  r09,relF9 
12c3   3  56 F1 03 AND  RF1,#03 
12c6   3  E6 F2 40 LD   RF2,#40 
12c9   3  46 F1 0C OR   RF1,#0C 
12cc   3  66 3A 30 TCM R1,IM 
12cf   2  EB 05    JR  NZ,rel05  ; 12D6 
12d1   3  46 02 04 OR   R02,#04 
12d4   2  8B 03    JR  rel03  ; 12D9 
12d6   3  56 02 FB AND  R02,#FB 
12d9   3  D6 15 42 CALL 1542 
12dc   3  56 FA DB AND  RFA,#DB ; IRQ register
12df   3  76 39 01 TM   R39,#01 
12e2   2  6B 19    JR  Z,rel19  ; 12FD 
12e4   3  66 3A 30 TCM R1,IM 
12e7   2  EB 14    JR  NZ,rel14  ; 12FD 
12e9   3  56 39 FE AND  R39,#FE 
12ec   3  E6 F2 2B LD   RF2,#2B 
12ef   3  46 F1 0C OR   RF1,#0C 
12f2   3  46 35 C0 OR   R35,#C0 
12f5   3  46 33 40 OR   R33,#40 
12f8   2  B0 32    CLR  R32 
12fa   3  8D 13 DC JP  cc,13DC 
12fd   3  E6 F3 07 LD   RF3,#07 ; T1 prescaler
1300   3  E6 F2 34 LD   RF2,#34 
1303   3  46 F1 AC OR   RF1,#AC 
1306   2  9C 08    LD   r09,#08 
1308   3  76 FA 04 TM   RFA,#04 ; IRQ register
130b   2  EB 0E    JR  NZ,rel0E  ; 131B 
130d   2  9A F9    DJNZ  r09,relF9 
130f   3  56 F1 03 AND  RF1,#03 
1312   3  E6 F2 AA LD   RF2,#AA 
1315   3  46 F1 0C OR   RF1,#0C 
1318   3  8D 13 D3 JP  cc,13D3 
131b   3  46 E8 08 OR   RE8,#08 
131e   2  92 8E    LDE  r0E,@rr08 
1320   3  E4 51 45 LD   R45,R51 
1323   2  AC 46    LD   r0A,#46 
1325   2  48 FB    LD  r04,RFB 
1327   3  E6 FB 20 LD   RFB,#20 
132a   2  98 02    LD  r09,R02 
132c   3  E6 56 13 LD   R56,#13 
132f   3  E6 57 39 LD   R57,#39 
1332   2  CC 80    LD   r0C,#80 
1334   2  DC 03    LD   r0D,#03 
1336   1  9F       EI 
1337   2  8B FE    JR  ,relFE  ; 1337 
1339   2  C3 AC    LDCI Ir1,Irr2 
133b   2  00 ED    DEC RED 
133d   1  EF       CCF 
133e   2  C3 AC    LDCI Ir1,Irr2 
1340   3  46 02 01 OR   R02,#01 
1343   2  00 ED    DEC RED 
1345   2  C3 AC    LDCI Ir1,Irr2 
1347   2  00 ED    DEC RED 
1349   1  FF       NOP 
134a   2  C3 AC    LDCI Ir1,Irr2 
134c   2  00 ED    DEC RED 
134e   2  99 02    LD  R02,r09 
1350   2  C3 AC    LDCI Ir1,Irr2 
1352   2  00 ED    DEC RED 
1354   3  56 F1 03 AND  RF1,#03 
1357   2  C3 AC    LDCI Ir1,Irr2 
1359   3  06 FF 03 ADD FF,#03 
135c   2  49 FB    LD  RFB,r04 
135e   3  E6 F2 5D LD   RF2,#5D 
1361   3  46 F1 0C OR   RF1,#0C 
1364   2  CC 40    LD   r0C,#40 
1366   2  DC 5A    LD   r0D,#5A 
1368   2  82 BC    LDE  r0B,@rr0C 
136a   3  B6 EB A0 XOR  REB,#A0 
136d   2  48 46    LD  r04,R46 
136f   2  B2 4B    XOR  r04,r0B 
1371   3  76 E4 E0 TM   RE4,#E0 
1374   2  EB 5B    JR  NZ,rel5B  ; 13D1 
1376   2  48 4B    LD  r04,R4B 
1378   2  F0 E4    SWAP R1 
137a   2  10 E4    RLC  RE4 
137c   2  10 32    RLC  R32 
137e   2  48 49    LD  r04,R49 
1380   2  60 E4    COM  RE4 
1382   3  A4 47 E4 CP  RE4,R47 
1385   2  EB 4C    JR  NZ,rel4C  ; 13D3 
1387   2  48 4A    LD  r04,R4A 
1389   2  60 E4    COM  RE4 
138b   3  A4 48 E4 CP  RE4,R48 
138e   2  EB 43    JR  NZ,rel43  ; 13D3 
1390   2  48 46    LD  r04,R46 
1392   2  F0 E4    SWAP R1 
1394   3  B4 46 E4 XOR  RE4,R46 
1397   3  B4 4B E4 XOR  RE4,R4B 
139a   3  56 E4 F0 AND  RE4,#F0 
139d   2  EB 05    JR  NZ,rel05  ; 13A4 
139f   3  56 5E 7F AND  R5E,#7F 
13a2   2  8B 28    JR  ,rel28  ; 13CC 
13a4   2  DC 5C    LD   r0D,#5C 
13a6   2  82 9C    LDE  r09,@rr0C 
13a8   2  B2 49    XOR  r04,r09 
13aa   3  56 E4 F0 AND  RE4,#F0 
13ad   2  F0 E4    SWAP R1 
13af   2  AC 15    LD   r0A,#15 
13b1   2  BC 5A    LD   r0B,#5A 
13b3   2  02 B4    ADD  r0B,r04 
13b5   3  16 EA 00 ADC  REA,#00 
13b8   2  82 4A    LDE  r04,@rr0A 
13ba   3  76 E4 FC TM   RE4,#FC 
13bd   2  EB 14    JR  NZ,rel14  ; 13D3 
13bf   2  49 10    LD  R10,r04 
13c1   3  46 33 04 OR   R33,#04 
13c4   3  76 10 03 TM   R10,#03 
13c7   2  EB 13    JR  NZ,rel13  ; 13DC 
13c9   3  B6 35 C0 XOR  R35,#C0 
13cc   3  56 33 FB AND  R33,#FB 
13cf   2  8B 0B    JR  ,rel0B  ; 13DC 
13d1   2  B0 32    CLR  R32 
13d3   3  76 33 04 TM   R33,#04 
13d6   2  6B 04    JR  Z,rel04  ; 13DC 
13d8   2  00 10    DEC R10 
13da   2  8B E8    JR  ,relE8  ; 13C4 
13dc   3  D6 15 42 CALL 1542 
13df   3  46 03 40 OR   R03,#40 
13e2   3  56 FA DB AND  RFA,#DB ; IRQ register
13e5   3  E6 F3 07 LD   RF3,#07 ; T1 prescaler
13e8   3  E6 F2 32 LD   RF2,#32 
13eb   2  5C 2C    LD   r05,#2C 
13ed   3  66 3A 30 TCM R1,IM 
13f0   2  EB 0A    JR  NZ,rel0A  ; 13FC 
13f2   3  46 E5 80 OR   RE5,#80 
13f5   2  82 4E    LDE  r04,@rr0E 
13f7   3  46 E8 40 OR   RE8,#40 
13fa   2  92 8E    LDE  r0E,@rr08 
13fc   3  44 E5 F1 OR   RF1,RE5 
13ff   2  9C 08    LD   r09,#08 
1401   3  76 FA 04 TM   RFA,#04 ; IRQ register
1404   2  EB 0B    JR  NZ,rel0B  ; 1411 
1406   2  9A F9    DJNZ  r09,relF9 
1408   3  56 F1 83 AND  RF1,#83 
140b   3  E6 F2 08 LD   RF2,#08 
140e   3  46 F1 0C OR   RF1,#0C 
1411   3  56 FA FB AND  RFA,#FB ; IRQ register
1414   2  82 4E    LDE  r04,@rr0E 
1416   3  56 E8 57 AND  RE8,#57 
1419   3  76 33 40 TM   R33,#40 
141c   2  6B 08    JR  Z,rel08  ; 1426 
141e   3  76 35 40 TM   R35,#40 
1421   2  6B 03    JR  Z,rel03  ; 1426 
1423   3  46 E8 20 OR   RE8,#20 
1426   2  92 8E    LDE  r0E,@rr08 
1428   3  76 FA 20 TM   RFA,#20 ; IRQ register
142b   2  6B FB    JR  Z,relFB  ; 1428 
142d   2  98 02    LD  r09,R02 
142f   3  56 F1 03 AND  RF1,#03 
1432   3  56 FA DF AND  RFA,#DF ; IRQ register
1435   2  48 FA    LD  r04,RFA ; IRQ register
1437   3  E6 F3 E2 LD   RF3,#E2 ; T1 prescaler
143a   3  E4 58 11 LD   R11,R58 
143d   3  D6 15 63 CALL 1563 
1440   2  A9 F2    LD  RF2,r0A 
1442   3  46 F1 0C OR   RF1,#0C 
1445   3  76 E4 04 TM   RE4,#04 
1448   2  6B 0E    JR  Z,rel0E  ; 1458 
144a   3  76 3A 10 TM   R3A,#10 
144d   2  6B 15    JR  Z,rel15  ; 1464 
144f   2  00 55    DEC R55 
1451   2  EB 14    JR  NZ,rel14  ; 1467 
1453   3  56 3A EF AND  R3A,#EF 
1456   2  8B 0C    JR  ,rel0C  ; 1464 
1458   3  76 3A 10 TM   R3A,#10 
145b   2  EB 07    JR  NZ,rel07  ; 1464 
145d   2  00 55    DEC R55 
145f   2  EB 06    JR  NZ,rel06  ; 1467 
1461   3  46 3A 10 OR   R3A,#10 
1464   3  E6 55 14 LD   R55,#14 
1467   3  76 E8 60 TM   RE8,#60 
146a   2  6B 03    JR  Z,rel03  ; 146F 
146c   3  56 02 DF AND  R02,#DF 
146f   3  D6 1B 34 CALL 1B34 
1472   2  58 3A    LD  r05,R3A 
1474   3  56 E5 03 AND  RE5,#03 
1477   3  56 E7 10 AND  RE7,#10 
147a   2  D0 E7    SRA  RE7 
147c   2  D0 E7    SRA  RE7 
147e   2  42 57    OR   r05,r07 
1480   2  82 4E    LDE  r04,@rr0E 
1482   3  56 E8 F8 AND  RE8,#F8 
1485   2  42 85    OR   r08,r05 
1487   2  92 8E    LDE  r0E,@rr08 
1489   3  76 03 10 TM   R03,#10 
148c   2  EB 0C    JR  NZ,rel0C  ; 149A 
148e   3  E6 F6 D0 LD   RF6,#D0 ; port 2 mode register
1491   1  FF       NOP 
1492   1  FF       NOP 
1493   1  FF       NOP 
1494   3  E4 02 FE LD   RFE,R02 
1497   3  E6 F6 10 LD   RF6,#10 ; port 2 mode register
149a   3  D6 15 42 CALL 1542 
149d   2  AC 83    LD   r0A,#83 
149f   3  D6 15 49 CALL 1549 
14a2   3  D6 15 3D CALL 153D 
14a5   3  D6 15 63 CALL 1563 
14a8   3  D6 15 3D CALL 153D 
14ab   2  AC 6D    LD   r0A,#6D 
14ad   3  D6 15 49 CALL 1549 
14b0   2  20 51    INC  R51 
14b2   3  D6 15 3D CALL 153D 
14b5   3  56 FA D9 AND  RFA,#D9 ; IRQ register
14b8   3  E6 F3 07 LD   RF3,#07 ; T1 prescaler
14bb   3  E6 F2 B0 LD   RF2,#B0 
14be   3  46 F1 AC OR   RF1,#AC 
14c1   2  82 4E    LDE  r04,@rr0E 
14c3   3  76 E8 20 TM   RE8,#20 
14c6   2  6B 05    JR  Z,rel05  ; 14CD 
14c8   3  56 E8 9F AND  RE8,#9F 
14cb   2  92 8E    LDE  r0E,@rr08 
14cd   2  9C 0A    LD   r09,#0A 
14cf   3  76 FA 04 TM   RFA,#04 ; IRQ register
14d2   2  EB 22    JR  NZ,rel22  ; 14F6 
14d4   2  9A F9    DJNZ  r09,relF9 
14d6   2  EC 80    LD   r0E,#80 
14d8   2  FC 00    LD   r0F,#00 
14da   2  82 4E    LDE  r04,@rr0E 
14dc   3  56 E8 9F AND  RE8,#9F 
14df   2  92 8E    LDE  r0E,@rr08 
14e1   3  46 FB 02 OR   RFB,#02 
14e4   3  56 F1 03 AND  RF1,#03 
14e7   3  E6 F3 12 LD   RF3,#12 ; T1 prescaler
14ea   3  E6 F2 3C LD   RF2,#3C 
14ed   3  46 F1 0C OR   RF1,#0C 
14f0   3  46 02 20 OR   R02,#20 
14f3   3  8D 12 99 JP  cc,1299 
14f6   3  76 3A 10 TM   R3A,#10 
14f9   2  6B DB    JR  Z,relDB  ; 14D6 
14fb   2  98 32    LD  r09,R32 
14fd   3  56 E9 07 AND  RE9,#07 
1500   3  A6 E9 03 CP  RE9,#03 
1503   2  6B 05    JR  Z,rel05  ; 150A 
1505   3  A6 E9 04 CP  RE9,#04 
1508   2  EB CC    JR  NZ,relCC  ; 14D6 
150a   3  56 FB FD AND  RFB,#FD 
150d   2  82 4E    LDE  r04,@rr0E 
150f   3  46 E8 80 OR   RE8,#80 
1512   3  56 E8 9F AND  RE8,#9F 
1515   2  92 8E    LDE  r0E,@rr08 
1517   2  AC 78    LD   r0A,#78 
1519   3  76 FA 20 TM   RFA,#20 ; IRQ register
151c   2  6B FB    JR  Z,relFB  ; 1519 
151e   3  76 03 02 TM   R03,#02 
1521   2  6B 02    JR  Z,rel02  ; 1525 
1523   2  AC 6A    LD   r0A,#6A 
1525   3  56 FA DF AND  RFA,#DF ; IRQ register
1528   3  D6 15 42 CALL 1542 
152b   3  E6 F3 12 LD   RF3,#12 ; T1 prescaler
152e   2  A9 F2    LD  RF2,r0A 
1530   3  46 F1 0C OR   RF1,#0C 
1533   2  82 4E    LDE  r04,@rr0E 
1535   3  56 E8 7F AND  RE8,#7F 
1538   2  92 8E    LDE  r0E,@rr08 
153a   3  8D 12 CC JP  cc,12CC 
153d   2  A9 F2    LD  RF2,r0A 
153f   3  46 F1 0C OR   RF1,#0C 
1542   2  50 56    POP  R56 
1544   2  50 57    POP  R57 
1546   2  31 20    SRP  #20 
1548   1  BF       IRET 
1549   3  56 03 DF AND  R03,#DF 
154c   2  48 11    LD  r04,R11 
154e   3  76 11 C0 TM   R11,#C0 
1551   2  6B 02    JR  Z,rel02  ; 1555 
1553   2  4C 01    LD   r04,#01 
1555   2  22 A4    SUB  r0A,r04 
1557   2  22 A4    SUB  r0A,r04 
1559   1  AF       RET 
155a   1  FF       NOP 
155b   2  00 01    DEC R01 
155d   1  FF       NOP 
155e   2  02 FF    ADD  r0F,r0F 
1560   1  FF       NOP 
1561   1  FF       NOP 
1562   2  03 82    ADD  r08,@r02 
1564   1  AE       INC  r0A 
1565   3  46 E8 10 OR   RE8,#10 
1568   2  92 8E    LDE  r0E,@rr08 
156a   3  56 E8 EF AND  RE8,#EF 
156d   2  92 8E    LDE  r0E,@rr08 
156f   3  46 03 20 OR   R03,#20 
1572   2  A8 11    LD  r0A,R11 
1574   3  76 11 C0 TM   R11,#C0 
1577   2  6B 02    JR  Z,rel02  ; 157B 
1579   2  AC 01    LD   r0A,#01 
157b   2  90 EA    RL  REA 
157d   1  AF       RET 
;-------- IRQ 0 -----------
157e   3  56 FB EE AND  RFB,#EE 
1581   1  9F       EI 
1582   2  00 52    DEC R52 
1584   2  6B 45    JR  Z,rel45  ; 15CB 
1586   3  A6 52 0E CP  R52,#0E 
1589   2  EB 0F    JR  NZ,rel0F  ; 159A 
158b   3  56 F1 FC AND  RF1,#FC 
158e   3  56 FA EF AND  RFA,#EF ; IRQ register
1591   3  E6 F5 10 LD   RF5,#10 
1594   3  E6 F4 9D LD   RF4,#9D 
1597   3  46 F1 03 OR   RF1,#03 
L159a:   1  8F       DI 
159b   3  46 FB 11 OR   RFB,#11 
159e   1  BF       IRET 
;---------- IRQ 4 -----------
159f   3  56 FB EE AND  RFB,#EE 
15a2   1  9F       EI 
15a3   2  00 50    DEC R50 
15a5   2  6B 1C    JR  Z,rel1C  ; 15C3 
15a7   3  A6 50 08 CP  R50,#08 
15aa   2  7B 0D    JR  C,rel0D  ; 15B9 
15ac   3  56 F1 FC AND  RF1,#FC 
15af   3  E6 F5 2D LD   RF5,#2D 
15b2   3  E6 F4 82 LD   RF4,#82 
15b5   3  46 F1 03 OR   RF1,#03 
15b8   1  DF       SCF 
15b9   3  76 03 04 TM   R03,#04 
15bc   2  EB 01    JR  NZ,rel01  ; 15BF 
15be   1  EF       CCF 
15bf   2  10 54    RLC  R54 
15c1   2  8B D7    JR  relD7  ; 159A 
15c3   3  56 5B 7F AND  R5B,#7F 
15c6   3  76 03 04 TM   R03,#04 
15c9   2  EB 03    JR  NZ,rel03  ; 15CE 
15cb   3  E6 5B 05 LD   R5B,#05 
15ce   3  56 F1 FC AND  RF1,#FC 
15d1   3  56 FA EF AND  RFA,#EF ; IRQ register
15d4   2  B0 F4    CLR  RF4 
15d6   2  B0 F5    CLR  RF5 
15d8   3  46 F1 03 OR   RF1,#03 
15db   1  BF       IRET 
15dc   3  76 02 10 TM   R02,#10 
15df   2  EB 03    JR  NZ,rel03  ; 15E4 
15e1   3  56 30 FD AND  R30,#FD 
15e4   1  AF       RET 
15e5   3  76 30 02 TM   R30,#02 
15e8   2  EB F2    JR  NZ,relF2  ; 15DC 
15ea   3  76 02 10 TM   R02,#10 
15ed   2  6B F5    JR  Z,relF5  ; 15E4 
15ef   3  46 30 02 OR   R30,#02 
15f2   3  76 30 40 TM   R30,#40 
15f5   2  EB 07    JR  NZ,rel07  ; 15FE 
15f7   3  56 02 7F AND  R02,#7F 
15fa   2  8C 4E    LD   r08,#4E 
15fc   2  8B 0C    JR  ,rel0C  ; 160A 
15fe   2  8C 4C    LD   r08,#4C 
1600   3  76 02 80 TM   R02,#80 
1603   2  6B 02    JR  Z,rel02  ; 1607 
1605   1  8E       INC  r08 
1606   1  8E       INC  r08 
1607   3  B6 02 80 XOR  R02,#80 
160a   2  6C 80    LD   r06,#80 
160c   2  7C 01    LD   r07,#01 
160e   2  93 86    LDEI Ir2,Irr1 
1610   2  93 86    LDEI Ir2,Irr1 
1612   3  76 30 80 TM   R30,#80 
1615   2  6B 05    JR  Z,rel05  ; 161C 
1617   3  46 02 40 OR   R02,#40 
161a   2  8B 03    JR  ,rel03  ; 161F 
161c   3  56 02 BF AND  R02,#BF 
161f   3  D6 1B 87 CALL 1B87 
1622   3  D6 0B 80 CALL 0B80 
1625   2  20 64    INC  R64 
1627   3  76 64 07 TM   R64,#07 
162a   2  EB 03    JR  NZ,rel03  ; 162F 
162c   3  E6 5D 01 LD   R5D,#01 
162f   3  76 33 18 TM   R33,#18 
1632   3  ED 17 6E JP  cc,176E 
1635   3  76 3A 01 TM   R3A,#01 
1638   2  EB 29    JR  NZ,rel29  ; 1663 
163a   3  76 30 10 TM   R30,#10 
163d   2  6B 09    JR  Z,rel09  ; 1648 
163f   3  76 3E 10 TM   R3E,#10 
1642   2  6B 1F    JR  Z,rel1F  ; 1663 
1644   2  5C 00    LD   r05,#00 
1646   2  8B 18    JR  ,rel18  ; 1660 
1648   2  5C CC    LD   r05,#CC 
164a   3  76 30 04 TM   R30,#04 
164d   2  EB 11    JR  NZ,rel11  ; 1660 
164f   3  56 30 7F AND  R30,#7F 
1652   2  0C 40    LD   r00,#40 
1654   2  1C 57    LD   r01,#57 
1656   2  82 20    LDE  r02,@rr00 
1658   3  76 E2 40 TM   RE2,#40 
165b   2  6B 03    JR  Z,rel03  ; 1660 
165d   3  46 30 80 OR   R30,#80 
1660   3  8D 17 3B JP  cc,L173B 
1663   3  76 36 80 TM   R36,#80 
1666   2  EB E0    JR  NZ,relE0  ; 1648 
1668   3  D6 1B 42 CALL 1B42 
166b   2  6B 17    JR  Z,rel17  ; 1684 
166d   3  56 30 3B AND  R30,#3B 
1670   3  76 33 20 TM   R33,#20 
1673   3  ED 17 39 JP  cc,1739 
1676   2  0C FF    LD   r00,#FF 
1678   1  0E       INC  r00 
1679   2  C0 E5    RRC  RE5 
167b   2  FB FB    JR  UGE,relFB  ; 1678 
167d   3  46 E0 B0 OR   RE0,#B0 
1680   2  58 E0    LD  r05,RE0 
1682   2  8B DC    JR  ,relDC  ; 1660 
1684   3  76 36 20 TM   R36,#20 
1687   2  6B 0A    JR  Z,rel0A  ; 1693 
1689   2  58 3D    LD  r05,R3D 
168b   3  46 E5 C0 OR   RE5,#C0 
168e   3  56 30 3F AND  R30,#3F 
1691   2  8B CD    JR  ,relCD  ; 1660 
1693   3  76 36 40 TM   R36,#40 
1696   2  6B 10    JR  Z,rel10  ; 16A8 
1698   3  76 3E 80 TM   R3E,#80 
169b   2  EB 0B    JR  NZ,rel0B  ; 16A8 
169d   3  76 3E 40 TM   R3E,#40 
16a0   3  6D 17 32 JP  cc,1732 
16a3   2  5C FD    LD   r05,#FD 
16a5   3  8D 17 3B JP  cc,L173B 
16a8   3  76 36 08 TM   R36,#08 
16ab   3  6D 16 CD JP  cc,16CD 
16ae   3  A6 61 13 CP  R61,#13 
16b1   3  6D 1A 13 JP  cc,1A13 
16b4   3  A6 61 23 CP  R61,#23 
16b7   3  6D 24 65 JP  cc,2465 
16ba   3  A6 61 22 CP  R61,#22 
16bd   3  6D 24 6C JP  cc,246C 
16c0   3  A6 61 24 CP  R61,#24 
16c3   3  6D 09 C4 JP  cc,09C4 
16c6   3  56 30 3F AND  R30,#3F 
16c9   2  5C CC    LD   r05,#CC 
16cb   2  8B 67    JR  ,rel67  ; 1734 
16cd   3  A6 61 13 CP  R61,#13 
16d0   3  6D 1A 13 JP  cc,1A13 
16d3   3  A6 61 23 CP  R61,#23 
16d6   3  6D 24 65 JP  cc,2465 
16d9   3  A6 61 22 CP  R61,#22 
16dc   3  6D 24 6C JP  cc,246C 
16df   3  A6 61 24 CP  R61,#24 
16e2   3  6D 09 C4 JP  cc,09C4 
16e5   3  76 3A 40 TM   R3A,#40 
16e8   2  6B 43    JR  Z,rel43  ; 172D 
16ea   3  76 33 01 TM   R33,#01 
16ed   2  6B 05    JR  Z,rel05  ; 16F4 
16ef   3  56 30 3F AND  R30,#3F 
16f2   2  8B 45    JR  ,rel45  ; 1739 
16f4   3  46 30 40 OR   R30,#40 
16f7   3  76 65 01 TM   R65,#01 
16fa   2  EB 0C    JR  NZ,rel0C  ; 1708 
16fc   3  D6 0B 06 CALL 0B06 
16ff   2  EB 07    JR  NZ,rel07  ; 1708 
1701   2  BC 34    LD   r0B,#34 
1703   3  56 36 EF AND  R36,#EF 
1706   2  8B 0A    JR  ,rel0A  ; 1712 
1708   3  76 30 08 TM   R30,#08 
170b   2  6B 08    JR  Z,rel08  ; 1715 
170d   2  BC 38    LD   r0B,#38 
170f   3  56 36 EF AND  R36,#EF 
1712   3  8D 23 D0 JP  cc,23D0 
1715   2  5C CC    LD   r05,#CC 
1717   3  76 36 10 TM   R36,#10 
171a   2  EB 1F    JR  NZ,rel1F  ; L173B 
171c   2  BC 3C    LD   r0B,#3C 
171e   3  76 12 40 TM   R12,#40 
1721   2  EB EF    JR  NZ,relEF  ; 1712 
1723   2  48 1B    LD  r04,R1B 
1725   3  56 E4 03 AND  RE4,#03 
1728   2  58 1F    LD  r05,R1F 
172a   3  8D 09 F5 JP  cc,09F5 
172d   3  56 30 3F AND  R30,#3F 
1730   2  8B 07    JR  ,rel07  ; 1739 
1732   2  5C FC    LD   r05,#FC 
1734   3  76 33 01 TM   R33,#01 
1737   2  EB 02    JR  NZ,rel02  ; L173B 
1739   2  58 3C    LD  r05,R3C 
L173b: 3  76 30 04 TM   R30,#04 
173e   2  6B 0B    JR  Z,rel0B  ; 174B 
1740   3  46 30 40 OR   R30,#40 
1743   3  E6 4D 47 LD   R4D,#47 
1746   3  E6 4C 40 LD   R4C,#40 
1749   2  8B 0B    JR  ,rel0B  ; 1756 
174b   2  70 E5    PUSH RE5 
174d   2  6C 4C    LD   r06,#4C 
174f   2  5C CC    LD   r05,#CC 
1751   3  D6 17 58 CALL 1758 
1754   2  50 E5    POP  RE5 
1756   2  6C 4E    LD   r06,#4E 
1758   2  70 E5    PUSH RE5 
175a   3  D6 17 61 CALL 1761 
175d   2  50 E5    POP  RE5 
175f   2  F0 E5    SWAP R1 
1761   3  56 E5 0F AND  RE5,#0F 
1764   2  AC 00    LD   r0A,#00 
1766   2  B8 E5    LD  r0B,RE5 
1768   3  D6 10 FC CALL L10FC 
176b   2  F3 6C    LD  @r06,r0C 
176d   1  6E       INC  r06 
176e   1  AF       RET 
176f   2  70 E9    PUSH RE9 
1771   2  4C 40    LD   r04,#40 
1773   2  5C F5    LD   r05,#F5 
1775   2  92 14    LDE  r04,@rr01 
1777   3  D6 19 FE CALL 19FE 
177a   3  76 33 10 TM   R33,#10 
177d   2  EB 1C    JR  NZ,rel1C  ; 179B 
177f   2  4C 40    LD   r04,#40 
1781   2  5C 57    LD   r05,#57 
1783   2  82 74    LDE  r07,@rr04 
1785   3  76 E7 02 TM   RE7,#02 
1788   2  6B 11    JR  Z,rel11  ; 179B 
178a   3  A6 E1 53 CP  RE1,#53 
178d   2  FB 0C    JR  UGE,rel0C  ; 179B 
178f   2  5C 5C    LD   r05,#5C 
1791   2  02 51    ADD  r05,r01 
1793   2  82 74    LDE  r07,@rr04 
1795   2  42 77    OR   r07,r07 
1797   2  6B 02    JR  Z,rel02  ; 179B 
1799   2  18 E7    LD  r01,RE7 
179b   3  76 65 08 TM   R65,#08 
179e   2  EB 0D    JR  NZ,rel0D  ; 17AD 
17a0   3  76 E1 80 TM   RE1,#80 
17a3   2  EB 05    JR  NZ,rel05  ; 17AA 
17a5   3  56 3A FD AND  R3A,#FD 
17a8   2  8B 03    JR  ,rel03  ; 17AD 
17aa   3  46 3A 02 OR   R3A,#02 
17ad   3  76 66 04 TM   R66,#04 
17b0   3  ED 1A 45 JP  cc,1A45 
17b3   3  56 EF FD AND  REF,#FD 
17b6   3  46 03 10 OR   R03,#10 
17b9   3  E6 F6 10 LD   RF6,#10 ; port 2 mode register
17bc   3  56 02 3F AND  R02,#3F 
17bf   2  2C 19    LD   r02,#19 
17c1   2  3C 34    LD   r03,#34 
17c3   3  76 66 01 TM   R66,#01 
17c6   2  6B 04    JR  Z,rel04  ; 17CC 
17c8   2  2C 19    LD   r02,#19 
17ca   2  3C 64    LD   r03,#64 
17cc   3  76 66 01 TM   R66,#01 
17cf   3  6D 18 38 JP  cc,1838 
17d2   2  48 E1    LD  r04,RE1 
17d4   2  08 E1    LD  r00,RE1 
17d6   3  56 E0 7F AND  RE0,#7F 
17d9   3  A6 E0 5F CP  RE0,#5F 
17dc   3  7D 18 38 JP  cc,1838 
17df   3  56 E1 7F AND  RE1,#7F 
17e2   3  26 E1 5F SUB  RE1,#5F 
17e5   2  2C 40    LD   r02,#40 
17e7   2  3C F6    LD   r03,#F6 
17e9   2  82 02    LDE  r00,@rr02 
17eb   3  56 E0 3F AND  RE0,#3F 
17ee   3  A6 E0 00 CP  RE0,#00 
17f1   2  6B 11    JR  Z,rel11  ; 1804 
17f3   2  A2 10    CP  r01,r00 
17f5   2  7B 1E    JR  C,rel1E  ; 1815 
17f7   2  22 10    SUB  r01,r00 
17f9   3  06 E3 03 ADD E3,#03 
17fc   3  16 E2 00 ADC  RE2,#00 
17ff   3  A6 E3 FF CP  RE3,#FF 
1802   2  EB E5    JR  NZ,relE5  ; 17E9 
1804   2  2C 19    LD   r02,#19 
1806   2  3C 64    LD   r03,#64 
1808   2  18 E4    LD  r01,RE4 
180a   3  8D 18 38 JP  cc,1838 
180d   3  24 D1 12 SUB  R12,RD1 
1810   2  11 08    RLC  @R08 
1812   2  39 00    LD  R00,r03 
1814   2  00 46    DEC R46 
1816   1  EF       CCF 
1817   2  02 82    ADD  r08,r02 
1819   2  02 56    ADD  r05,r06 
181b   2  E0 C0    RR   RC0 
181d   2  4C 78    LD   r04,#78 
181f   3  A6 E0 00 CP  RE0,#00 
1822   2  6B 10    JR  Z,rel10  ; 1834 
1824   2  4C 8C    LD   r04,#8C 
1826   3  A6 E0 40 CP  RE0,#40 
1829   2  6B 09    JR  Z,rel09  ; 1834 
182b   2  4C A0    LD   r04,#A0 
182d   3  A6 E0 80 CP  RE0,#80 
1830   2  6B 02    JR  Z,rel02  ; 1834 
1832   2  4C 00    LD   r04,#00 
1834   2  B0 E0    CLR  RE0 
1836   2  8B 52    JR  ,rel52  ; 188A 
1838   2  82 02    LDE  r00,@rr02 
183a   2  A2 10    CP  r01,r00 
183c   2  FB 08    JR  UGE,rel08  ; 1846 
183e   3  06 E3 03 ADD E3,#03 
1841   3  16 E2 00 ADC  RE2,#00 
1844   2  8B F2    JR  ,relF2  ; 1838 
1846   2  6C 10    LD   r06,#10 
1848   2  A0 E2    INCW RR1 
184a   2  82 42    LDE  r04,@rr02 
184c   2  90 E4    RL  RE4 
184e   2  90 E4    RL  RE4 
1850   3  56 E4 03 AND  RE4,#03 
1853   2  6B 04    JR  Z,rel04  ; 1859 
1855   2  90 E6    RL  RE6 
1857   2  4A FC    DJNZ  r04,relFC 
1859   2  22 10    SUB  r01,r00 
185b   2  B0 E0    CLR  RE0 
185d   3  76 66 01 TM   R66,#01 
1860   2  EB 16    JR  NZ,rel16  ; 1878 
1862   2  4C 05    LD   r04,#05 
1864   1  CF       RCF 
1865   2  10 E1    RLC  RE1 
1867   2  10 E0    RLC  RE0 
1869   2  4A F9    DJNZ  r04,relF9 
186b   2  58 E1    LD  r05,RE1 
186d   2  48 E0    LD  r04,RE0 
186f   1  CF       RCF 
1870   2  10 E5    RLC  RE5 
1872   2  10 E4    RLC  RE4 
1874   2  02 15    ADD  r01,r05 
1876   2  12 04    ADC  r00,r04 
1878   2  A0 E2    INCW RR1 
187a   2  82 72    LDE  r07,@rr02 
187c   3  76 66 01 TM   R66,#01 
187f   2  6B 5A    JR  Z,rel5A  ; 18DB 
1881   2  4C 8C    LD   r04,#8C 
1883   3  76 E7 01 TM   RE7,#01 
1886   2  6B 02    JR  Z,rel02  ; 188A 
1888   2  4C A0    LD   r04,#A0 
188a   2  88 E0    LD  r08,RE0 
188c   2  98 E1    LD  r09,RE1 
188e   2  B0 E0    CLR  RE0 
1890   2  B0 E1    CLR  RE1 
1892   2  5C 08    LD   r05,#08 
1894   2  C0 E4    RRC  RE4 
1896   2  FB 04    JR  UGE,rel04  ; 189C 
1898   2  02 19    ADD  r01,r09 
189a   2  12 08    ADC  r00,r08 
189c   1  CF       RCF 
189d   2  10 E9    RLC  RE9 
189f   2  10 E8    RLC  RE8 
18a1   2  5A F1    DJNZ  r05,relF1 
18a3   3  76 EF 02 TM   REF,#02 
18a6   2  6B 30    JR  Z,rel30  ; 18D8 
18a8   2  A0 E2    INCW RR1 
18aa   2  82 42    LDE  r04,@rr02 
18ac   2  A0 E2    INCW RR1 
18ae   2  82 52    LDE  r05,@rr02 
18b0   2  02 15    ADD  r01,r05 
18b2   2  12 04    ADC  r00,r04 
18b4   2  8C 18    LD   r08,#18 
18b6   2  9C 0D    LD   r09,#0D 
18b8   2  6C 80    LD   r06,#80 
18ba   2  82 48    LDE  r04,@rr08 
18bc   2  A0 E8    INCW RR1 
18be   2  A2 04    CP  r00,r04 
18c0   2  BB 0E    JR  UGT,rel0E  ; 18D0 
18c2   2  EB 06    JR  NZ,rel06  ; 18CA 
18c4   2  82 58    LDE  r05,@rr08 
18c6   2  A2 15    CP  r01,r05 
18c8   2  FB 06    JR  UGE,rel06  ; 18D0 
18ca   2  A0 E8    INCW RR1 
18cc   2  E0 E6    RR   RE6 
18ce   2  8B EA    JR  ,relEA  ; 18BA 
18d0   3  06 E1 0A ADD E1,#0A 
18d3   3  16 E0 03 ADC  RE0,#03 
18d6   2  8B 0E    JR  ,rel0E  ; 18E6 
18d8   3  46 E7 01 OR   RE7,#01 
18db   2  02 17    ADD  r01,r07 
18dd   2  80 E2    DECW rrE2 
18df   2  82 42    LDE  r04,@rr02 
18e1   3  56 E4 3F AND  RE4,#3F 
18e4   2  12 04    ADC  r00,r04 
18e6   2  10 E1    RLC  RE1 
18e8   2  10 E0    RLC  RE0 
18ea   3  76 66 01 TM   R66,#01 
18ed   2  EB 04    JR  NZ,rel04  ; 18F3 
18ef   2  10 E1    RLC  RE1 
18f1   2  10 E0    RLC  RE0 
18f3   2  2C 26    LD   r02,#26 
18f5   2  3C 04    LD   r03,#04 
18f7   3  D6 19 13 CALL 1913 
18fa   2  2C 20    LD   r02,#20 
18fc   3  76 66 01 TM   R66,#01 
18ff   2  6B 04    JR  Z,rel04  ; 1905 
1901   2  3C 0F    LD   r03,#0F 
1903   2  8B 02    JR  ,rel02  ; 1907 
1905   2  3C 0E    LD   r03,#0E 
1907   3  D6 19 13 CALL 1913 
190a   3  56 03 EF AND  R03,#EF 
190d   3  E6 F6 10 LD   RF6,#10 ; port 2 mode register
1910   2  50 E9    POP  RE9 
1912   1  AF       RET 
1913   3  56 02 BF AND  R02,#BF 
1916   1  2E       INC  r02 
1917   2  11 E2    RLC  @RE2 
1919   2  00 E2    DEC RE2 
191b   2  11 E2    RLC  @RE2 
191d   2  FB 03    JR  UGE,rel03  ; 1922 
191f   3  46 02 40 OR   R02,#40 
1922   1  FF       NOP 
1923   1  FF       NOP 
1924   1  FF       NOP 
1925   3  46 02 80 OR   R02,#80 
1928   1  FF       NOP 
1929   1  FF       NOP 
192a   1  FF       NOP 
192b   3  56 02 7F AND  R02,#7F 
192e   1  FF       NOP 
192f   1  FF       NOP 
1930   1  FF       NOP 
1931   2  3A E0    DJNZ  r03,relE0 
1933   1  AF       RET 
1934   3  E4 E4 10 LD   R10,RE4 
1937   1  DF       SCF 
1938   2  08 90    LD  r00,R90 
193a   3  DD 0A 30 JP  cc,0A30 
193d   2  D3 E0    LDCI Irr1,Ir2 
193f   2  50 B0    POP  RB0 
1941   2  D9 D0    LD  RD0,r0D 
1943   3  97 50 70 ------- 
1946   2  90 4B    RL  R4B 
1948   2  30 8E    JP  @rr8E 
194a   2  0A 70    DJNZ  r00,rel70 
194c   3  87 4D D0 ------- 
194f   3  85 07 B0 ------- 
1952   2  82 06    LDE  r00,@rr06 
1954   2  50 0E    POP  R0E 
1956   2  E0 50    RR   R50 
1958   3  07 4D D0 ADD @4D,#D0 
195b   3  05 07 B0 ADD  @RB0,R07 
195e   2  02 06    ADD  r00,r06 
1960   2  50 00    POP  R00 
1962   2  00 00    DEC R00 
1964   1  DF       SCF 
1965   2  E8 7A    LD  r0E,R7A 
1967   2  D8 96    LD  r0D,R96 
1969   1  5E       INC  r05 
196a   3  D7 52 C2 LD r2,x,R1 
196d   3  D6 52 0E CALL 520E 
1970   3  D5 51 64 ------- 
1973   3  D4 09 76 CALL Irr1 
1976   2  D3 07    LDCI Irr1,Ir2 
1978   2  3C CE    LD   r03,#CE 
197a   2  08 72    LD  r00,R72 
197c   3  CD 06 7E JP  cc,067E 
197f   3  C7 51 5B LD r1,x,R2 
1982   3  C4 09 13 ------- 
1985   2  C3 07    LDCI Ir1,Irr2 
1987   2  AA C2    DJNZ  r0A,relC2 
1989   3  06 EC BC ADD EC,#BC 
198c   3  95 BB B6 ------- 
198f   2  4C FB    LD   r04,#FB 
1991   3  B5 4B BA XOR  @RBA,R4B 
1994   3  AD 50 BA JP  cc,50BA 
1997   2  AA 06    DJNZ  r0A,rel06 
1999   1  CE       INC  r0C 
199a   3  95 9A BB ------- 
199d   2  8B 95    JR  ,rel95  ; 1934 
199f   2  1A 81    DJNZ  r01,rel81 
19a1   2  4B 42    JR  OV,rel42  ; 19E5 
19a3   2  51 4B    POP  @R4B 
19a5   2  42 4B    OR   r04,r0B 
19a7   2  51 5B    POP  @R5B 
19a9   2  48 09    LD  r04,R09 
19ab   2  13 47    ADC  r04,@r07 
19ad   3  07 AA 46 ADD @AA,#46 
19b0   3  06 EC 15 ADD EC,#15 
19b3   3  E7 DB 14 LD   @RDB,#14 
19b6   3  95 1A 13 ------- 
19b9   3  06 7E 12 ADD 7E,#12 
19bc   3  96 5E 11 ------- 
19bf   2  52 C2    AND  r0C,r02 
19c1   2  10 52    RLC  R52 
19c3   1  0E       INC  r00 
19c4   1  0F       ------- 
19c5   2  51 64    POP  @R64 
19c7   1  0E       INC  r00 
19c8   2  09 76    LD  R76,r00 
19ca   3  0D 07 3C JP  cc,073C 
19cd   3  05 50 BA ADD  @RBA,R50 
19d0   2  02 06    ADD  r00,r06 
19d2   1  CE       INC  r0C 
19d3   2  01 06    DEC @R06 
19d5   2  92 00    LDE  r00,@rr00 
19d7   2  00 00    DEC R00 
19d9   3  E6 5E 81 LD   R5E,#81 
19dc   3  56 36 94 AND  R36,#94 
19df   3  46 36 04 OR   R36,#04 
19e2   3  56 3E 1F AND  R3E,#1F 
19e5   3  E6 14 06 LD   R14,#06 
19e8   3  56 3A C7 AND  R3A,#C7 
19eb   3  56 35 C0 AND  R35,#C0 
19ee   3  56 33 BF AND  R33,#BF 
19f1   3  46 3A 80 OR   R3A,#80 
19f4   3  56 39 EF AND  R39,#EF 
19f7   3  46 02 03 OR   R02,#03 
19fa   3  46 58 80 OR   R58,#80 
19fd   1  AF       RET 
19fe   2  08 E1    LD  r00,RE1 
1a00   3  56 E1 0F AND  RE1,#0F 
1a03   3  56 E0 F0 AND  RE0,#F0 
1a06   2  28 E0    LD  r02,RE0 
1a08   2  F0 E0    SWAP R1 
1a0a   2  90 E0    RL  RE0 
1a0c   2  E0 E2    RR   RE2 
1a0e   2  02 02    ADD  r00,r02 
1a10   2  02 10    ADD  r01,r00 
1a12   1  AF       RET 
1a13   2  9C B1    LD   r09,#B1 
1a15   3  0D 9C 02 JP  cc,9C02 
1a18   3  46 30 80 OR   R30,#80 
1a1b   2  8C 40    LD   r08,#40 
1a1d   2  82 68    LDE  r06,@rr08 
1a1f   3  56 E6 0F AND  RE6,#0F 
1a22   2  58 E6    LD  r05,RE6 
1a24   3  A6 E6 0A CP  RE6,#0A 
1a27   2  7B 07    JR  C,rel07  ; 1A30 
1a29   2  5C 10    LD   r05,#10 
1a2b   3  26 E6 0A SUB  RE6,#0A 
1a2e   2  42 56    OR   r05,r06 
1a30   3  76 E5 F0 TM   RE5,#F0 
1a33   2  EB 03    JR  NZ,rel03  ; 1A38 
1a35   3  46 E5 C0 OR   RE5,#C0 
1a38   2  6C 4C    LD   r06,#4C 
1a3a   3  D6 17 58 CALL 1758 
1a3d   1  9E       INC  r09 
1a3e   2  82 58    LDE  r05,@rr08 
1a40   2  6C 4E    LD   r06,#4E 
1a42   3  8D 17 58 JP  cc,1758 
1a45   3  56 E1 7F AND  RE1,#7F 
1a48   3  D6 1B 34 CALL 1B34 
1a4b   3  56 E7 0C AND  RE7,#0C 
1a4e   2  2C 1A    LD   r02,#1A 
1a50   2  3C DF    LD   r03,#DF 
1a52   3  26 E3 05 SUB  RE3,#05 
1a55   3  36 E2 00 SBC  RE2,#00 
1a58   2  C2 02    LDC r1,Irr2 
1a5a   2  A2 10    CP  r01,r00 
1a5c   2  7B F4    JR  C,relF4  ; 1A52 
1a5e   2  E0 E7    RR   RE7 
1a60   2  E0 E7    RR   RE7 
1a62   2  02 37    ADD  r03,r07 
1a64   3  16 E2 00 ADC  RE2,#00 
1a67   2  A0 E2    INCW RR1 
1a69   2  C2 52    LDC r1,Irr2 
1a6b   2  22 10    SUB  r01,r00 
1a6d   2  B0 E0    CLR  RE0 
1a6f   1  CF       RCF 
1a70   2  10 E1    RLC  RE1 
1a72   2  38 E1    LD  r03,RE1 
1a74   2  10 E1    RLC  RE1 
1a76   2  10 E0    RLC  RE0 
1a78   2  02 13    ADD  r01,r03 
1a7a   3  16 E0 00 ADC  RE0,#00 
1a7d   3  06 E1 EE ADD E1,#EE 
1a80   3  16 E0 02 ADC  RE0,#02 
1a83   2  AC 07    LD   r0A,#07 
1a85   2  BC 28    LD   r0B,#28 
1a87   3  76 E7 02 TM   RE7,#02 
1a8a   2  6B 0F    JR  Z,rel0F  ; 1A9B 
1a8c   3  06 E1 00 ADD E1,#00 
1a8f   3  16 E0 01 ADC  RE0,#01 
1a92   2  AC 09    LD   r0A,#09 
1a94   2  BC 8B    LD   r0B,#8B 
1a96   2  02 13    ADD  r01,r03 
1a98   3  16 E0 00 ADC  RE0,#00 
1a9b   2  02 15    ADD  r01,r05 
1a9d   3  16 E0 00 ADC  RE0,#00 
1aa0   2  6C 80    LD   r06,#80 
1aa2   2  7C 04    LD   r07,#04 
1aa4   2  92 16    LDE  r06,@rr01 
1aa6   1  7E       INC  r07 
1aa7   2  92 06    LDE  r06,@rr00 
1aa9   1  7E       INC  r07 
1aaa   2  92 B6    LDE  r06,@rr0B 
1aac   1  7E       INC  r07 
1aad   2  92 A6    LDE  r06,@rr0A 
1aaf   2  50 E9    POP  RE9 
1ab1   1  AF       RET 
1ab2   2  00 00    DEC R00 
1ab4   2  18 18    LD  r01,R18 
1ab6   2  18 01    LD  r01,R01 
1ab8   2  00 18    DEC R18 
1aba   2  18 18    LD  r01,R18 
1abc   2  02 06    ADD  r00,r06 
1abe   3  06 00 00 ADD 00,#00 
1ac1   3  05 1C 1E ADD  @R1E,R1C 
1ac4   2  20 20    INC  R20 
1ac6   3  07 7E 7E ADD @7E,#7E 
1ac9   2  A0 A0    INCW RR1 
1acb   1  0E       INC  r00 
1acc   2  48 48    LD  r04,R48 
1ace   2  58 58    LD  r05,R58 
1ad0   3  17 A8 A8 ADC IR1,IM 
1ad3   2  D8 D8    LD  r0D,RD8 
1ad5   3  5D 44 54 JP  cc,4454 
1ad8   3  54 54 5F AND  R5F,R54 
1adb   2  2A 2A    DJNZ  r02,rel2A 
1add   2  30 30    JP  @rr30 
1adf   3  E6 16 FF LD   R16,#FF 
1ae2   3  D6 1B 67 CALL 1B67 
1ae5   2  EB 0C    JR  NZ,rel0C  ; 1AF3 
1ae7   2  42 66    OR   r06,r06 
1ae9   2  6B 08    JR  Z,rel08  ; 1AF3 
1aeb   3  D6 1B 4B CALL 1B4B 
1aee   2  EB 08    JR  NZ,rel08  ; 1AF8 
1af0   2  5C 40    LD   r05,#40 
1af2   3  0D 5C 20 JP  cc,5C20 
1af5   3  D6 1B 15 CALL 1B15 
1af8   3  D6 1B 34 CALL 1B34 
1afb   3  76 E7 02 TM   RE7,#02 
1afe   2  6B 41    JR  Z,rel41  ; 1B41 
1b00   2  4C 40    LD   r04,#40 
1b02   2  5C AF    LD   r05,#AF 
1b04   2  82 24    LDE  r02,@rr04 
1b06   1  5E       INC  r05 
1b07   2  82 34    LDE  r03,@rr04 
1b09   2  80 E2    DECW rrE2 
1b0b   2  92 34    LDE  r04,@rr03 
1b0d   2  5C AF    LD   r05,#AF 
1b0f   2  92 24    LDE  r04,@rr02 
1b11   2  EB 2E    JR  NZ,rel2E  ; 1B41 
1b13   2  5C 10    LD   r05,#10 
1b15   2  2C 40    LD   r02,#40 
1b17   2  3C 01    LD   r03,#01 
1b19   2  82 62    LDE  r06,@rr02 
1b1b   2  42 65    OR   r06,r05 
1b1d   2  92 62    LDE  r02,@rr06 
1b1f   3  76 33 10 TM   R33,#10 
1b22   2  EB 1D    JR  NZ,rel1D  ; 1B41 
1b24   3  76 E6 40 TM   RE6,#40 
1b27   2  EB 18    JR  NZ,rel18  ; 1B41 
1b29   2  6C 40    LD   r06,#40 
1b2b   2  7C 0B    LD   r07,#0B 
1b2d   2  82 56    LDE  r05,@rr06 
1b2f   2  59 3D    LD  R3D,r05 
1b31   3  8D 1F 06 JP  cc,1F06 
1b34   2  B0 E7    CLR  RE7 
1b36   3  76 33 10 TM   R33,#10 
1b39   2  EB 06    JR  NZ,rel06  ; 1B41 
1b3b   2  4C 40    LD   r04,#40 
1b3d   2  5C 0C    LD   r05,#0C 
1b3f   2  82 74    LDE  r07,@rr04 
1b41   1  AF       RET 
1b42   2  6C 40    LD   r06,#40 
1b44   2  7C 01    LD   r07,#01 
1b46   2  82 56    LDE  r05,@rr06 
1b48   2  42 55    OR   r05,r05 
1b4a   1  AF       RET 
1b4b   2  4C 40    LD   r04,#40 
1b4d   2  5C 09    LD   r05,#09 
1b4f   2  82 84    LDE  r08,@rr04 
1b51   3  56 E8 F0 AND  RE8,#F0 
1b54   2  EB 10    JR  NZ,rel10  ; 1B66 
1b56   2  00 E5    DEC RE5 
1b58   2  82 84    LDE  r08,@rr04 
1b5a   3  A6 E8 FE CP  RE8,#FE 
1b5d   2  EB 07    JR  NZ,rel07  ; 1B66 
1b5f   2  00 E5    DEC RE5 
1b61   2  82 84    LDE  r08,@rr04 
1b63   3  A6 E8 FF CP  RE8,#FF 
1b66   1  AF       RET 
1b67   2  7C 05    LD   r07,#05 
1b69   2  4C 40    LD   r04,#40 
1b6b   2  5C 0A    LD   r05,#0A 
1b6d   2  B0 E6    CLR  RE6 
1b6f   2  B0 E8    CLR  RE8 
1b71   2  82 94    LDE  r09,@rr04 
1b73   2  42 69    OR   r06,r09 
1b75   2  B2 89    XOR  r08,r09 
1b77   2  80 E4    DECW rrE4 
1b79   2  7A F6    DJNZ  r07,relF6 
1b7b   2  42 88    OR   r08,r08 
1b7d   1  AF       RET 
1b7e   3  D6 1B 67 CALL 1B67 
1b81   2  B2 89    XOR  r08,r09 
1b83   1  5E       INC  r05 
1b84   2  92 84    LDE  r04,@rr08 
1b86   1  AF       RET 
1b87   2  88 1C    LD  r08,R1C 
1b89   2  98 1D    LD  r09,R1D 
1b8b   2  80 E8    DECW rrE8 
1b8d   2  6B 05    JR  Z,rel05  ; 1B94 
1b8f   2  89 1C    LD  R1C,r08 
1b91   2  99 1D    LD  R1D,r09 
1b93   1  AF       RET 
1b94   3  76 5F 80 TM   R5F,#80 
1b97   2  6B 12    JR  Z,rel12  ; 1BAB 
1b99   3  56 03 7F AND  R03,#7F 
1b9c   1  FF       NOP 
1b9d   1  FF       NOP 
1b9e   1  FF       NOP 
1b9f   1  FF       NOP 
1ba0   1  FF       NOP 
1ba1   1  FF       NOP 
1ba2   1  FF       NOP 
1ba3   1  FF       NOP 
1ba4   1  FF       NOP 
1ba5   1  FF       NOP 
1ba6   1  FF       NOP 
1ba7   1  FF       NOP 
1ba8   3  46 03 80 OR   R03,#80 
1bab   3  44 31 31 OR   R31,R31 
1bae   2  6B 07    JR  Z,rel07  ; 1BB7 
1bb0   2  00 31    DEC R31 
1bb2   2  EB 03    JR  NZ,rel03  ; 1BB7 
1bb4   3  D6 24 DD CALL 24DD 
1bb7   2  8C 19    LD   r08,#19 
1bb9   2  9C 9B    LD   r09,#9B 
1bbb   2  4C 40    LD   r04,#40 
1bbd   2  5C B2    LD   r05,#B2 
1bbf   2  82 64    LDE  r06,@rr04 
1bc1   3  06 E6 01 ADD E6,#01 
1bc4   2  40 E6    DA  RE6 
1bc6   3  A6 E6 60 CP  RE6,#60 
1bc9   2  7B 06    JR  C,rel06  ; 1BD1 
1bcb   2  B0 E6    CLR  RE6 
1bcd   2  8C 19    LD   r08,#19 
1bcf   2  9C AE    LD   r09,#AE 
1bd1   2  92 64    LDE  r04,@rr06 
1bd3   2  7B 29    JR  C,rel29  ; 1BFE 
1bd5   2  00 E5    DEC RE5 
1bd7   2  82 64    LDE  r06,@rr04 
1bd9   1  6E       INC  r06 
1bda   2  78 E6    LD  r07,RE6 
1bdc   3  56 E7 0F AND  RE7,#0F 
1bdf   3  A6 E7 0D CP  RE7,#0D 
1be2   2  EB 08    JR  NZ,rel08  ; 1BEC 
1be4   3  56 E6 F0 AND  RE6,#F0 
1be7   3  06 E6 01 ADD E6,#01 
1bea   2  8B 10    JR  ,rel10  ; 1BFC 
1bec   3  A6 E7 0C CP  RE7,#0C 
1bef   2  EB 0B    JR  NZ,rel0B  ; 1BFC 
1bf1   3  06 E6 10 ADD E6,#10 
1bf4   3  66 E6 E0 TCM R1,IM 
1bf7   2  EB 03    JR  NZ,rel03  ; 1BFC 
1bf9   3  56 E6 1F AND  RE6,#1F 
1bfc   2  92 64    LDE  r04,@rr06 
1bfe   2  89 1C    LD  R1C,r08 
1c00   2  99 1D    LD  R1D,r09 
1c02   3  D6 1B 42 CALL 1B42 
1c05   2  6B 01    JR  Z,rel01  ; 1C08 
1c07   1  AF       RET 
1c08   3  D6 1B 34 CALL 1B34 
1c0b   3  76 E7 80 TM   RE7,#80 
1c0e   2  EB F7    JR  NZ,relF7  ; 1C07 
1c10   3  D6 1C 5B CALL 1C5B 
1c13   3  76 30 04 TM   R30,#04 
1c16   2  6B 3B    JR  Z,rel3B  ; 1C53 
1c18   2  6C 40    LD   r06,#40 
1c1a   2  7C B1    LD   r07,#B1 
1c1c   2  82 46    LDE  r04,@rr06 
1c1e   2  38 E4    LD  r03,RE4 
1c20   3  56 E4 0F AND  RE4,#0F 
1c23   1  7E       INC  r07 
1c24   2  82 56    LDE  r05,@rr06 
1c26   2  8C 40    LD   r08,#40 
1c28   2  9C B5    LD   r09,#B5 
1c2a   2  AC 04    LD   r0A,#04 
1c2c   2  82 08    LDE  r00,@rr08 
1c2e   2  28 E0    LD  r02,RE0 
1c30   3  56 E0 0F AND  RE0,#0F 
1c33   1  9E       INC  r09 
1c34   2  82 18    LDE  r01,@rr08 
1c36   3  76 E0 0F TM   RE0,#0F 
1c39   2  6B 1A    JR  Z,rel1A  ; 1C55 
1c3b   2  A2 04    CP  r00,r04 
1c3d   2  EB 16    JR  NZ,rel16  ; 1C55 
1c3f   2  A2 15    CP  r01,r05 
1c41   2  EB 12    JR  NZ,rel12  ; 1C55 
1c43   2  00 E9    DEC RE9 
1c45   3  A4 38 E9 CP  RE9,R38 
1c48   2  EB 0A    JR  NZ,rel0A  ; 1C54 
1c4a   3  56 30 BB AND  R30,#BB 
1c4d   3  76 3A 01 TM   R3A,#01 
1c50   3  ED 1F 2A JP  cc,L1F2A 
1c53   1  AF       RET 
1c54   1  9E       INC  r09 
1c55   3  06 E9 04 ADD E9,#04 
1c58   2  AA D2    DJNZ  r0A,relD2 
1c5a   1  AF       RET 
1c5b   2  6C 40    LD   r06,#40 
1c5d   2  7C B1    LD   r07,#B1 
1c5f   2  82 46    LDE  r04,@rr06 
1c61   2  38 E4    LD  r03,RE4 
1c63   3  56 E4 1F AND  RE4,#1F 
1c66   1  7E       INC  r07 
1c67   2  82 56    LDE  r05,@rr06 
1c69   2  8C 40    LD   r08,#40 
1c6b   2  9C B3    LD   r09,#B3 
1c6d   2  AC 04    LD   r0A,#04 
1c6f   2  82 08    LDE  r00,@rr08 
1c71   2  28 E0    LD  r02,RE0 
1c73   3  56 E0 1F AND  RE0,#1F 
1c76   1  9E       INC  r09 
1c77   2  82 18    LDE  r01,@rr08 
1c79   3  76 E0 0F TM   RE0,#0F 
1c7c   2  6B 24    JR  Z,rel24  ; 1CA2 
1c7e   2  A2 04    CP  r00,r04 
1c80   2  EB 20    JR  NZ,rel20  ; 1CA2 
1c82   2  A2 15    CP  r01,r05 
1c84   2  EB 1C    JR  NZ,rel1C  ; 1CA2 
1c86   3  56 E2 E0 AND  RE2,#E0 
1c89   3  56 E3 E0 AND  RE3,#E0 
1c8c   3  A6 E2 E0 CP  RE2,#E0 
1c8f   2  6B 04    JR  Z,rel04  ; 1C95 
1c91   2  A2 23    CP  r02,r03 
1c93   2  EB 0D    JR  NZ,rel0D  ; 1CA2 
1c95   2  70 E9    PUSH RE9 
1c97   3  06 E9 03 ADD E9,#03 
1c9a   2  82 58    LDE  r05,@rr08 
1c9c   2  50 E9    POP  RE9 
1c9e   2  42 55    OR   r05,r05 
1ca0   2  EB 06    JR  NZ,rel06  ; 1CA8 
1ca2   3  06 E9 04 ADD E9,#04 
1ca5   2  AA C8    DJNZ  r0A,relC8 
1ca7   1  AF       RET 
1ca8   1  9E       INC  r09 
1ca9   2  99 38    LD  R38,r09 
1cab   3  A6 61 00 CP  R61,#00 
1cae   2  6B 0C    JR  Z,rel0C  ; 1CBC 
1cb0   3  76 3A 01 TM   R3A,#01 
1cb3   2  EB 0E    JR  NZ,rel0E  ; 1CC3 
1cb5   2  70 E9    PUSH RE9 
1cb7   3  D6 1E 56 CALL 1E56 
1cba   2  50 E9    POP  RE9 
1cbc   2  70 E9    PUSH RE9 
1cbe   3  D6 1F 2A CALL L1F2A 
1cc1   2  50 E9    POP  RE9 
1cc3   3  56 36 BF AND  R36,#BF 
1cc6   3  46 33 02 OR   R33,#02 
1cc9   3  D6 1F 79 CALL 1F79 
1ccc   3  46 30 44 OR   R30,#44 
1ccf   2  8C 40    LD   r08,#40 
1cd1   2  82 58    LDE  r05,@rr08 
1cd3   3  06 E9 02 ADD E9,#02 
1cd6   2  82 58    LDE  r05,@rr08 
1cd8   2  59 3D    LD  R3D,r05 
1cda   3  D6 1E F2 CALL 1EF2 
1cdd   2  8C 40    LD   r08,#40 
1cdf   2  98 38    LD  r09,R38 
1ce1   2  82 58    LDE  r05,@rr08 
1ce3   3  76 E5 80 TM   RE5,#80 
1ce6   2  6B BF    JR  Z,relBF  ; 1CA7 
1ce8   3  46 36 10 OR   R36,#10 
1ceb   3  56 E5 7F AND  RE5,#7F 
1cee   2  92 58    LDE  r08,@rr05 
1cf0   1  AF       RET 
1cf1   3  D6 1E F2 CALL 1EF2 
1cf4   3  56 30 EF AND  R30,#EF 
1cf7   2  B0 18    CLR  R18 
1cf9   2  B0 1A    CLR  R1A 
1cfb   3  76 30 10 TM   R30,#10 
1cfe   2  6B 03    JR  Z,rel03  ; 1D03 
1d00   3  E6 31 02 LD   R31,#02 
1d03   3  A6 63 19 CP  R63,#19 
1d06   2  6B 69    JR  Z,rel69  ; 1D71 
1d08   3  A6 63 11 CP  R63,#11 
1d0b   2  6B 64    JR  Z,rel64  ; 1D71 
1d0d   3  A6 63 90 CP  R63,#90 
1d10   2  6B 5F    JR  Z,rel5F  ; 1D71 
1d12   3  A6 63 10 CP  R63,#10 
1d15   2  6B 1B    JR  Z,rel1B  ; 1D32 
1d17   3  D6 1B 42 CALL 1B42 
1d1a   2  EB 08    JR  NZ,rel08  ; 1D24 
1d1c   3  76 30 04 TM   R30,#04 
1d1f   2  6B 06    JR  Z,rel06  ; 1D27 
1d21   3  A6 63 18 CP  R63,#18 
1d24   3  ED 1D A9 JP  cc,1DA9 
1d27   3  76 36 40 TM   R36,#40 
1d2a   2  6B 06    JR  Z,rel06  ; 1D32 
1d2c   3  E6 61 08 LD   R61,#08 
1d2f   3  56 36 DF AND  R36,#DF 
1d32   3  D6 1B 34 CALL 1B34 
1d35   3  76 E7 20 TM   RE7,#20 
1d38   2  6B 37    JR  Z,rel37  ; 1D71 
1d3a   3  76 63 80 TM   R63,#80 
1d3d   2  EB 32    JR  NZ,rel32  ; 1D71 
1d3f   3  76 30 10 TM   R30,#10 
1d42   2  EB 2D    JR  NZ,rel2D  ; 1D71 
1d44   3  A6 61 08 CP  R61,#08 
1d47   2  EB 0A    JR  NZ,rel0A  ; 1D53 
1d49   3  A6 63 14 CP  R63,#14 
1d4c   2  6B 23    JR  Z,rel23  ; 1D71 
1d4e   3  A6 62 0E CP  R62,#0E 
1d51   2  6B 1E    JR  Z,rel1E  ; 1D71 
1d53   3  A6 61 02 CP  R61,#02 
1d56   2  EB 05    JR  NZ,rel05  ; 1D5D 
1d58   3  A6 63 18 CP  R63,#18 
1d5b   2  6B 14    JR  Z,rel14  ; 1D71 
1d5d   3  A6 61 12 CP  R61,#12 
1d60   2  EB 05    JR  NZ,rel05  ; 1D67 
1d62   3  A6 63 19 CP  R63,#19 
1d65   2  6B 0A    JR  Z,rel0A  ; 1D71 
1d67   3  A6 61 00 CP  R61,#00 
1d6a   2  EB 3D    JR  NZ,rel3D  ; 1DA9 
1d6c   3  A6 63 10 CP  R63,#10 
1d6f   2  6B 38    JR  Z,rel38  ; 1DA9 
1d71   2  AC 03    LD   r0A,#03 
1d73   2  B8 61    LD  r0B,R61 
1d75   2  90 EB    RL  REB 
1d77   3  D6 10 FC CALL L10FC 
1d7a   2  A0 EC    INCW RR1 
1d7c   2  C2 0C    LDC r1,Irr2 
1d7e   3  A6 E0 0F CP  RE0,#0F 
1d81   2  6B 0F    JR  Z,rel0F  ; 1D92 
1d83   3  76 E0 40 TM   RE0,#40 
1d86   2  EB 25    JR  NZ,rel25  ; 1DAD 
1d88   3  76 E0 80 TM   RE0,#80 
1d8b   2  6B 20    JR  Z,rel20  ; 1DAD 
1d8d   3  A4 63 E0 CP  RE0,R63 
1d90   2  EB 20    JR  NZ,rel20  ; 1DB2 
1d92   2  80 EC    DECW rrEC 
1d94   2  C2 0C    LDC r1,Irr2 
1d96   3  A6 E0 C0 CP  RE0,#C0 
1d99   2  6B 0E    JR  Z,rel0E  ; 1DA9 
1d9b   2  09 61    LD  R61,r00 
1d9d   2  A0 EC    INCW RR1 
1d9f   2  A0 EC    INCW RR1 
1da1   2  0C 22    LD   r00,#22 
1da3   2  C3 0C    LDCI Ir1,Irr2 
1da5   2  C3 0C    LDCI Ir1,Irr2 
1da7   3  D4 E2 E6 CALL Irr1 
1daa   2  5C 81    LD   r05,#81 
1dac   1  AF       RET 
1dad   3  A4 62 E0 CP  RE0,R62 
1db0   2  6B E0    JR  Z,relE0  ; 1D92 
1db2   3  06 ED 04 ADD ED,#04 
1db5   3  16 EC 00 ADC  REC,#00 
1db8   2  8B C2    JR  ,relC2  ; 1D7C 
1dba   3  D6 1E 75 CALL 1E75 
1dbd   2  6B 0C    JR  Z,rel0C  ; 1DCB 
1dbf   3  D6 1B 34 CALL 1B34 
1dc2   3  76 E7 80 TM   RE7,#80 
1dc5   2  6B 04    JR  Z,rel04  ; 1DCB 
1dc7   3  E6 61 00 LD   R61,#00 
1dca   1  AF       RET 
1dcb   3  46 30 10 OR   R30,#10 
1dce   3  D6 1E 99 CALL 1E99 
1dd1   3  46 33 08 OR   R33,#08 
1dd4   3  56 3E 1F AND  R3E,#1F 
1dd7   2  8B 15    JR  ,rel15  ; 1DEE 
1dd9   3  D6 1E 75 CALL 1E75 
1ddc   2  6B 04    JR  Z,rel04  ; 1DE2 
1dde   3  E6 61 0A LD   R61,#0A 
1de1   1  AF       RET 
1de2   3  D6 1E 99 CALL 1E99 
1de5   3  56 3E 1F AND  R3E,#1F 
1de8   3  E6 37 CC LD   R37,#CC 
1deb   3  D6 1E 8A CALL 1E8A 
1dee   3  46 3E 40 OR   R3E,#40 
1df1   2  6C 40    LD   r06,#40 
1df3   2  7C 02    LD   r07,#02 
1df5   2  82 86    LDE  r08,@rr06 
1df7   1  7E       INC  r07 
1df8   2  82 96    LDE  r09,@rr06 
1dfa   2  F0 E9    SWAP R1 
1dfc   2  58 E9    LD  r05,RE9 
1dfe   3  56 E9 F0 AND  RE9,#F0 
1e01   3  44 63 E9 OR   RE9,R63 
1e04   2  F0 E8    SWAP R1 
1e06   3  56 E8 F0 AND  RE8,#F0 
1e09   3  56 E5 0F AND  RE5,#0F 
1e0c   2  42 85    OR   r08,r05 
1e0e   2  92 96    LDE  r06,@rr09 
1e10   2  00 E7    DEC RE7 
1e12   2  92 86    LDE  r06,@rr08 
1e14   1  AF       RET 
1e15   3  56 36 BF AND  R36,#BF 
1e18   3  76 3E 40 TM   R3E,#40 
1e1b   2  EB 03    JR  NZ,rel03  ; 1E20 
1e1d   3  46 3E 80 OR   R3E,#80 
1e20   3  D6 1E A6 CALL 1EA6 
1e23   2  EB 03    JR  NZ,rel03  ; 1E28 
1e25   3  46 33 02 OR   R33,#02 
1e28   1  AF       RET 
1e29   3  D6 1E A6 CALL 1EA6 
1e2c   2  EB 2B    JR  NZ,rel2B  ; 1E59 
1e2e   3  E6 61 0A LD   R61,#0A 
1e31   2  5C FA    LD   r05,#FA 
1e33   2  8B 13    JR  ,rel13  ; 1E48 
1e35   3  D6 1E 7F CALL L1E7F 
1e38   2  DC 04    LD   r0D,#04 
1e3a   3  D6 05 CF CALL 05CF 
1e3d   3  D6 1E 99 CALL 1E99 
1e40   3  E6 37 CC LD   R37,#CC 
1e43   3  56 3E 1F AND  R3E,#1F 
1e46   2  5C EA    LD   r05,#EA 
1e48   3  8D 17 3B JP  cc,L173B 
1e4b   3  D6 1E B2 CALL 1EB2 
1e4e   2  EB DE    JR  NZ,relDE  ; 1E2E 
1e50   3  D6 1E 7F CALL L1E7F 
1e53   3  D6 05 CF CALL 05CF 
1e56   3  D6 1B 29 CALL 1B29 
1e59   3  E6 61 00 LD   R61,#00 
1e5c   3  56 33 F7 AND  R33,#F7 
1e5f   3  56 30 AF AND  R30,#AF 
1e62   3  56 30 7F AND  R30,#7F 
1e65   1  AF       RET 
1e66   3  D6 1E 75 CALL 1E75 
1e69   2  6B 04    JR  Z,rel04  ; 1E6F 
1e6b   3  E6 61 0A LD   R61,#0A 
1e6e   1  AF       RET 

L1e6f:   3  56 33 F7 AND  R33,#F7 
1e72   3  8D 1C F7 JP  cc,1CF7 
L1e75:   2  6C 40    LD   r06,#40 
1e77   2  7C 0D    LD   r07,#0D 
1e79   2  82 96    LDE  r09,@rr06 
1e7b   3  76 E9 0F TM   RE9,#0F 
1e7e   1  AF       RET 

L1e7f:   2  AC 02    LD   r0A,#02 
1e81   2  CC 40    LD   r0C,#40 
1e83   2  DC 55    LD   r0D,#55 
1e85   2  EC 40    LD   r0E,#40 
1e87   2  FC 02    LD   r0F,#02 
1e89   1  AF       RET 
1e8a   2  F0 37    SWAP R1 
1e8c   3  56 37 F0 AND  R37,#F0 
1e8f   3  44 63 37 OR   R37,R63 
1e92   2  58 37    LD  r05,R37 
1e94   2  8B B2    JR  ,relB2  ; 1E48 
1e96   2  4C 00    LD   r04,#00 
1e98   3  0D 4C FF JP  cc,4CFF 
1e9b   2  2C 40    LD   r02,#40 
1e9d   2  3C 02    LD   r03,#02 
1e9f   2  92 42    LDE  r02,@rr04 
1ea1   1  3E       INC  r03 
1ea2   2  92 42    LDE  r02,@rr04 
1ea4   1  3E       INC  r03 
1ea5   1  AF       RET 
1ea6   3  D6 1E 7F CALL L1E7F 
1ea9   3  D6 1E 75 CALL 1E75 
1eac   2  6B 09    JR  Z,rel09  ; 1EB7 
1eae   2  DC 11    LD   r0D,#11 
1eb0   2  8B 05    JR  ,rel05  ; 1EB7 
1eb2   3  D6 1E 7F CALL L1E7F 
1eb5   2  DC 04    LD   r0D,#04 
1eb7   2  82 4C    LDE  r04,@rr0C 
1eb9   2  82 5E    LDE  r05,@rr0E 
1ebb   2  A2 45    CP  r04,r05 
1ebd   2  EB 06    JR  NZ,rel06  ; 1EC5 
1ebf   1  DE       INC  r0D 
1ec0   1  FE       INC  r0F 
1ec1   2  AA F4    DJNZ  r0A,relF4 
1ec3   2  B2 44    XOR  r04,r04 
1ec5   1  AF       RET 
1ec6   3  D6 1B 34 CALL 1B34 
1ec9   3  76 E7 80 TM   RE7,#80 
1ecc   2  EB 11    JR  NZ,rel11  ; 1EDF 
1ece   3  D6 1E 96 CALL 1E96 
1ed1   3  D6 1E A6 CALL 1EA6 
1ed4   2  EB 09    JR  NZ,rel09  ; 1EDF 
1ed6   3  E6 61 14 LD   R61,#14 
1ed9   3  46 30 10 OR   R30,#10 
1edc   3  46 33 08 OR   R33,#08 
1edf   1  AF       RET 
1ee0   3  56 3E EF AND  R3E,#EF 
1ee3   3  46 36 20 OR   R36,#20 
1ee6   3  E4 63 3D LD   R3D,R63 
1ee9   3  E6 1A 25 LD   R1A,#25 
1eec   1  AF       RET 
1eed   2  F0 3D    SWAP R1 
1eef   3  44 63 3D OR   R3D,R63 
1ef2   3  D6 20 3E CALL 203E 
1ef5   3  56 36 DF AND  R36,#DF 
1ef8   3  44 3D 3D OR   R3D,R3D 
1efb   2  EB 03    JR  NZ,rel03  ; 1F00 
1efd   3  E4 3B 3D LD   R3D,R3B 
1f00   3  E4 3C 3B LD   R3B,R3C 
1f03   3  56 36 EF AND  R36,#EF 
1f06   3  56 30 5F AND  R30,#5F 
1f09   3  A6 61 1F CP  R61,#1F 
1f0c   2  6B 08    JR  Z,rel08  ; 1F16 
1f0e   3  A6 61 20 CP  R61,#20 
1f11   2  6B 03    JR  Z,rel03  ; 1F16 
1f13   3  56 30 BF AND  R30,#BF 
1f16   3  56 3A BF AND  R3A,#BF 
1f19   3  E4 3D 3C LD   R3C,R3D 
1f1c   2  18 3D    LD  r01,R3D 
1f1e   3  D6 17 6F CALL 176F 
1f21   3  8D 19 D9 JP  cc,19D9 
1f24   3  56 33 EF AND  R33,#EF 
1f27   3  46 36 04 OR   R36,#04 
L1f2a:   3  56 30 AB AND  R30,#AB 
1f2d   2  B0 31    CLR  R31 
1f2f   3  56 33 F5 AND  R33,#F5 
1f32   3  56 36 EF AND  R36,#EF 
1f35   3  B6 3A 01 XOR  R3A,#01 
1f38   3  76 3A 01 TM   R3A,#01 
1f3b   2  6B 14    JR  Z,rel14  ; 1F51 
1f3d   3  56 02 FE AND  R02,#FE 
1f40   3  46 33 20 OR   R33,#20 
1f43   3  E6 61 02 LD   R61,#02 
1f46   3  56 58 BF AND  R58,#BF 
1f49   3  D6 1F 79 CALL 1F79 
1f4c   3  46 58 80 OR   R58,#80 
1f4f   2  8B 09    JR  ,rel09  ; 1F5A 
1f51   3  46 02 01 OR   R02,#01 
1f54   3  E6 61 00 LD   R61,#00 
1f57   3  E4 3C 3B LD   R3B,R3C 
1f5a   3  8D 1B 29 JP  cc,1B29 
1f5d   3  B6 58 40 XOR  R58,#40 
1f60   1  AF       RET 
1f61   3  56 58 BF AND  R58,#BF 
1f64   2  08 58    LD  r00,R58 
1f66   3  56 E0 3F AND  RE0,#3F 
1f69   2  1C 36    LD   r01,#36 
1f6b   3  76 66 02 TM   R66,#02 
1f6e   2  6B 02    JR  Z,rel02  ; 1F72 
1f70   2  1C 3E    LD   r01,#3E 
1f72   2  A2 01    CP  r00,r01 
1f74   2  6B 1B    JR  Z,rel1B  ; 1F91 
1f76   2  20 58    INC  R58 
1f78   1  AF       RET 
L1f79:   3  E6 58 29 LD   R58,#29 
1f7c   3  76 66 02 TM   R66,#02 
1f7f   2  6B 03    JR  Z,rel03  ; 1F84 
1f81   3  E6 58 31 LD   R58,#31 
1f84   1  AF       RET 
1f85   2  08 58    LD  r00,R58 
1f87   3  56 E0 3F AND  RE0,#3F 
1f8a   3  A6 E0 01 CP  RE0,#01 
1f8d   2  6B 02    JR  Z,rel02  ; 1F91 
1f8f   2  00 58    DEC R58 
1f91   1  AF       RET 
1f92   3  56 3E EF AND  R3E,#EF 
1f95   3  E6 18 2D LD   R18,#2D 
1f98   1  AF       RET 
1f99   2  8C 48    LD   r08,#48 
1f9b   2  8B 02    JR  ,rel02  ; 1F9F 
1f9d   2  8C 3B    LD   r08,#3B 
1f9f   3  46 36 80 OR   R36,#80 
1fa2   3  46 1B 08 OR   R1B,#08 
1fa5   3  D6 1F DA CALL 1FDA 
1fa8   2  B2 04    XOR  r00,r04 
1faa   2  92 06    LDE  r06,@rr00 
1fac   1  AF       RET 
1fad   3  56 3E EF AND  R3E,#EF 
1fb0   2  8C 48    LD   r08,#48 
1fb2   2  8B 02    JR  ,rel02  ; 1FB6 
1fb4   2  8C 3B    LD   r08,#3B 
1fb6   2  38 3C    LD  r03,R3C 
1fb8   3  06 E3 01 ADD E3,#01 
1fbb   2  40 E3    DA  RE3 
1fbd   2  EB 01    JR  NZ,rel01  ; 1FC0 
1fbf   1  3E       INC  r03 
1fc0   3  D6 1F DC CALL 1FDC 
1fc3   2  72 04    TM   r00,r04 
1fc5   2  6B 0A    JR  Z,rel0A  ; 1FD1 
1fc7   3  A4 3C E3 CP  RE3,R3C 
1fca   2  6B 2F    JR  Z,rel2F  ; 1FFB 
1fcc   2  39 3D    LD  R3D,r03 
1fce   3  8D 20 3B JP  cc,203B 
1fd1   3  A4 3C E3 CP  RE3,R3C 
1fd4   2  EB E2    JR  NZ,relE2  ; 1FB8 
1fd6   3  46 3E 10 OR   R3E,#10 
1fd9   1  AF       RET 
1fda   2  38 3C    LD  r03,R3C 
L1fdc:   2  18 E3    LD  r01,RE3 
1fde   3  D6 19 FE CALL 19FE 
1fe1   2  78 E1    LD  r07,RE1 
1fe3   3  56 E7 F8 AND  RE7,#F8 
1fe6   2  F0 E7    SWAP R1 
1fe8   2  90 E7    RL  RE7 
1fea   2  02 78    ADD  r07,r08 
1fec   3  56 E1 07 AND  RE1,#07 
1fef   1  1E       INC  r01 
1ff0   2  B0 E4    CLR  RE4 
1ff2   1  DF       SCF 
1ff3   2  10 E4    RLC  RE4 
1ff5   2  1A FC    DJNZ  r01,relFC 
1ff7   2  6C 40    LD   r06,#40 
1ff9   2  82 06    LDE  r00,@rr06 
1ffb   1  AF       RET 
1ffc   3  56 3E EF AND  R3E,#EF 
1fff   3  E6 37 FF LD   R37,#FF 
2002   3  E6 38 F7 LD   R38,#F7 
2005   3  E6 18 05 LD   R18,#05 
2008   3  76 63 80 TM   R63,#80 
200b   2  6B 03    JR  Z,rel03  ; 2010 
200d   3  E6 18 02 LD   R18,#02 
2010   3  44 38 38 OR   R38,R38 
2013   2  6B 09    JR  Z,rel09  ; 201E 
2015   2  20 37    INC  R37 
2017   2  EB 30    JR  NZ,rel30  ; 2049 
2019   3  E6 37 FB LD   R37,#FB 
201c   2  20 38    INC  R38 
201e   3  E4 3C 3D LD   R3D,R3C 
2021   3  A6 62 1A CP  R62,#1A 
2024   2  EB 0B    JR  NZ,rel0B  ; 2031 
2026   3  06 3D 01 ADD 3D,#01 
2029   2  40 3D    DA  R3D 
202b   2  EB 0E    JR  NZ,rel0E  ; 203B 
202d   2  20 3D    INC  R3D 
202f   2  8B 0A    JR  ,rel0A  ; 203B 
2031   3  26 3D 01 SUB  R3D,#01 
2034   2  40 3D    DA  R3D 
2036   2  EB 03    JR  NZ,rel03  ; 203B 
2038   3  E6 3D 99 LD   R3D,#99 
203b   3  8D 1F 00 JP  cc,1F00 
203e   3  E6 61 02 LD   R61,#02 
2041   3  76 3A 01 TM   R3A,#01 
2044   2  EB 03    JR  NZ,rel03  ; 2049 
2046   3  E6 61 0B LD   R61,#0B 
2049   1  AF       RET 
204a   3  56 30 BF AND  R30,#BF 
204d   3  46 33 18 OR   R33,#18 
2050   3  46 3A 01 OR   R3A,#01 
2053   3  E6 3D 03 LD   R3D,#03 
2056   3  E6 4F 41 LD   R4F,#41 
2059   3  E6 4E 5B LD   R4E,#5B 
205c   3  8D 1F 06 JP  cc,1F06 
205f   1  AF       RET 
2060   2  0C 40    LD   r00,#40 
2062   2  1C 5A    LD   r01,#5A 
2064   2  B0 E2    CLR  RE2 
2066   2  92 20    LDE  r00,@rr02 
2068   2  1C 57    LD   r01,#57 
206a   3  56 66 EF AND  R66,#EF 
206d   1  AF       RET 
206e   3  E6 5B 82 LD   R5B,#82 
2071   2  8B 1A    JR  ,rel1A  ; 208D 
2073   3  B6 54 40 XOR  R54,#40 
2076   3  76 54 E0 TM   R54,#E0 
2079   2  EB 4E    JR  NZ,rel4E  ; 20C9 
207b   3  E4 54 53 LD   R53,R54 
207e   3  E6 5B 03 LD   R5B,#03 
2081   3  76 FA 10 TM   RFA,#10 ; IRQ register
2084   2  EB 01    JR  NZ,rel01  ; 2087 
2086   1  AF       RET 
2087   3  E6 17 03 LD   R17,#03 
208a   3  E6 5B 84 LD   R5B,#84 
208d   3  E6 50 09 LD   R50,#09 
2090   3  E6 52 0F LD   R52,#0F 
2093   1  8F       DI 
2094   3  46 FB 01 OR   RFB,#01 
2097   1  9F       EI 
2098   1  AF       RET 
2099   2  B0 17    CLR  R17 
209b   3  76 FA 10 TM   RFA,#10 ; IRQ register
209e   2  EB 01    JR  NZ,rel01  ; 20A1 
20a0   1  AF       RET 
20a1   3  B6 54 40 XOR  R54,#40 
20a4   3  76 54 E0 TM   R54,#E0 
20a7   2  EB C5    JR  NZ,relC5  ; 206E 
20a9   3  A4 54 53 CP  R53,R54 
20ac   2  EB C0    JR  NZ,relC0  ; 206E 
20ae   2  B8 54    LD  r0B,R54 
20b0   2  AC 02    LD   r0A,#02 
20b2   3  D6 10 FC CALL L10FC 
20b5   2  C9 63    LD  R63,r0C 
20b7   2  C9 62    LD  R62,r0C 
20b9   3  56 62 7F AND  R62,#7F 
20bc   3  76 EC 10 TM   REC,#10 
20bf   2  EB 03    JR  NZ,rel03  ; 20C4 
20c1   3  E6 62 0E LD   R62,#0E 
20c4   3  E6 5C 01 LD   R5C,#01 
20c7   2  8B A5    JR  ,relA5  ; 206E 
20c9   3  E6 5B 05 LD   R5B,#05 
20cc   2  B0 17    CLR  R17 
20ce   3  76 FA 10 TM   RFA,#10 ; IRQ register
20d1   2  EB 9B    JR  NZ,rel9B  ; 206E 
20d3   1  AF       RET 
20d4   3  56 30 7F AND  R30,#7F 
20d7   3  46 30 40 OR   R30,#40 
20da   2  B0 44    CLR  R44 
20dc   2  8B 05    JR  ,rel05  ; 20E3 
20de   2  20 44    INC  R44 
20e0   3  56 44 03 AND  R44,#03 
20e3   2  BC 28    LD   r0B,#28 
20e5   3  D6 21 E1 CALL 21E1 
20e8   2  58 44    LD  r05,R44 
20ea   1  5E       INC  r05 
20eb   3  8D 17 56 JP  cc,1756 
20ee   2  6C 40    LD   r06,#40 
20f0   2  7C 02    LD   r07,#02 
20f2   1  AF       RET 
20f3   2  9C B3    LD   r09,#B3 
20f5   3  D6 22 E3 CALL 22E3 
20f8   3  D6 20 EE CALL 20EE 
20fb   2  82 B8    LDE  r0B,@rr08 
20fd   2  92 B6    LDE  r06,@rr0B 
20ff   2  8B 0A    JR  ,rel0A  ; 210B 
2101   3  D6 20 EE CALL 20EE 
2104   2  82 B6    LDE  r0B,@rr06 
2106   3  06 EB 20 ADD EB,#20 
2109   2  92 B6    LDE  r06,@rr0B 
210b   2  F0 EB    SWAP R1 
210d   2  90 EB    RL  REB 
210f   3  56 EB 1C AND  REB,#1C 
2112   3  8D 21 E1 JP  cc,21E1 
2115   2  9C B3    LD   r09,#B3 
2117   3  D6 22 E3 CALL 22E3 
211a   3  D6 20 EE CALL 20EE 
211d   2  82 B8    LDE  r0B,@rr08 
211f   3  56 EB 1F AND  REB,#1F 
2122   2  82 A6    LDE  r0A,@rr06 
2124   3  56 EA E0 AND  REA,#E0 
2127   2  42 BA    OR   r0B,r0A 
2129   2  92 B8    LDE  r08,@rr0B 
212b   3  46 30 80 OR   R30,#80 
212e   2  9C B3    LD   r09,#B3 
2130   3  D6 22 E3 CALL 22E3 
2133   3  D6 20 EE CALL 20EE 
2136   2  82 48    LDE  r04,@rr08 
2138   3  56 E4 0F AND  RE4,#0F 
213b   2  58 E4    LD  r05,RE4 
213d   3  A6 E4 0A CP  RE4,#0A 
2140   2  7B 07    JR  C,rel07  ; 2149 
2142   2  5C 10    LD   r05,#10 
2144   3  26 E4 0A SUB  RE4,#0A 
2147   2  42 54    OR   r05,r04 
2149   2  92 56    LDE  r06,@rr05 
214b   1  7E       INC  r07 
214c   1  9E       INC  r09 
214d   2  82 48    LDE  r04,@rr08 
214f   2  92 46    LDE  r06,@rr04 
2151   2  00 E7    DEC RE7 
2153   2  82 56    LDE  r05,@rr06 
2155   3  76 E5 F0 TM   RE5,#F0 
2158   2  EB 03    JR  NZ,rel03  ; 215D 
215a   3  46 E5 C0 OR   RE5,#C0 
215d   2  6C 4C    LD   r06,#4C 
215f   3  D6 17 58 CALL 1758 
2162   2  6C 40    LD   r06,#40 
2164   2  7C 03    LD   r07,#03 
2166   2  82 56    LDE  r05,@rr06 
2168   3  8D 17 56 JP  cc,1756 
216b   3  E6 37 CC LD   R37,#CC 
216e   3  E6 38 CC LD   R38,#CC 
2171   3  D6 20 EE CALL 20EE 
2174   2  B0 E4    CLR  RE4 
2176   2  92 46    LDE  r06,@rr04 
2178   1  7E       INC  r07 
2179   2  92 46    LDE  r06,@rr04 
217b   3  D6 24 9F CALL 249F 
217e   3  D6 20 EE CALL 20EE 
2181   2  82 46    LDE  r04,@rr06 
2183   1  7E       INC  r07 
2184   2  82 56    LDE  r05,@rr06 
2186   3  D6 24 C8 CALL 24C8 
2189   2  92 56    LDE  r06,@rr05 
218b   2  00 E7    DEC RE7 
218d   2  92 46    LDE  r06,@rr04 
218f   1  AF       RET 
2190   3  D6 20 EE CALL 20EE 
2193   2  82 16    LDE  r01,@rr06 
2195   2  42 11    OR   r01,r01 
2197   2  6B 0F    JR  Z,rel0F  ; 21A8 
2199   3  A6 E1 13 CP  RE1,#13 
219c   2  FB 2A    JR  UGE,rel2A  ; 21C8 
219e   1  7E       INC  r07 
219f   2  82 46    LDE  r04,@rr06 
21a1   3  A6 E4 60 CP  RE4,#60 
21a4   2  FB 22    JR  UGE,rel22  ; 21C8 
21a6   2  00 E7    DEC RE7 
21a8   3  D6 19 FE CALL 19FE 
21ab   2  9C B3    LD   r09,#B3 
21ad   3  D6 22 E3 CALL 22E3 
21b0   2  82 58    LDE  r05,@rr08 
21b2   3  56 E5 F0 AND  RE5,#F0 
21b5   2  42 15    OR   r01,r05 
21b7   2  92 16    LDE  r06,@rr01 
21b9   2  92 18    LDE  r08,@rr01 
21bb   1  7E       INC  r07 
21bc   1  9E       INC  r09 
21bd   2  82 46    LDE  r04,@rr06 
21bf   2  92 48    LDE  r08,@rr04 
21c1   2  48 E1    LD  r04,RE1 
21c3   3  56 30 7F AND  R30,#7F 
21c6   2  8B 10    JR  ,rel10  ; 21D8 
21c8   3  E6 61 1A LD   R61,#1A 
21cb   3  8D 21 2B JP  cc,212B 
21ce   3  D6 20 EE CALL 20EE 
21d1   2  82 46    LDE  r04,@rr06 
21d3   3  B6 E4 10 XOR  RE4,#10 
21d6   2  92 46    LDE  r06,@rr04 
21d8   2  BC 20    LD   r0B,#20 
21da   3  76 E4 10 TM   RE4,#10 
21dd   2  6B 02    JR  Z,rel02  ; 21E1 
21df   2  BC 24    LD   r0B,#24 
21e1   2  AC 0B    LD   r0A,#0B 
21e3   3  D6 10 FC CALL L10FC 
21e6   2  6C 4C    LD   r06,#4C 
21e8   2  F3 6D    LD  @r06,r0D 
21ea   1  6E       INC  r06 
21eb   2  F3 6C    LD  @r06,r0C 
21ed   1  6E       INC  r06 
21ee   2  A0 EA    INCW RR1 
21f0   1  6E       INC  r06 
21f1   2  82 5A    LDE  r05,@rr0A 
21f3   2  F3 65    LD  @r06,r05 
21f5   2  A0 EA    INCW RR1 
21f7   2  00 E6    DEC RE6 
21f9   2  82 5A    LDE  r05,@rr0A 
21fb   2  F3 65    LD  @r06,r05 
21fd   1  AF       RET 
21fe   3  D6 20 EE CALL 20EE 
2201   2  82 B6    LDE  r0B,@rr06 
2203   2  7C B3    LD   r07,#B3 
2205   3  D6 22 F4 CALL 22F4 
2208   2  92 B6    LDE  r06,@rr0B 
220a   3  46 30 80 OR   R30,#80 
220d   2  9C B5    LD   r09,#B5 
220f   3  D6 22 E3 CALL 22E3 
2212   3  8D 21 33 JP  cc,2133 
2215   3  E6 37 CC LD   R37,#CC 
2218   3  E6 38 CC LD   R38,#CC 
221b   3  D6 20 EE CALL 20EE 
221e   2  B0 E4    CLR  RE4 
2220   2  92 46    LDE  r06,@rr04 
2222   1  7E       INC  r07 
2223   2  92 46    LDE  r06,@rr04 
2225   3  D6 24 9F CALL 249F 
2228   3  D6 20 EE CALL 20EE 
222b   2  82 46    LDE  r04,@rr06 
222d   1  7E       INC  r07 
222e   2  82 56    LDE  r05,@rr06 
2230   3  D6 24 C8 CALL 24C8 
2233   2  92 56    LDE  r06,@rr05 
2235   2  00 E7    DEC RE7 
2237   2  92 46    LDE  r06,@rr04 
2239   1  AF       RET 
223a   3  E6 61 1D LD   R61,#1D 
223d   2  8B CB    JR  ,relCB  ; 220A 
223f   3  D6 20 EE CALL 20EE 
2242   2  82 16    LDE  r01,@rr06 
2244   2  42 11    OR   r01,r01 
2246   2  6B 0F    JR  Z,rel0F  ; 2257 
2248   3  A6 E1 13 CP  RE1,#13 
224b   2  FB ED    JR  UGE,relED  ; 223A 
224d   1  7E       INC  r07 
224e   2  82 46    LDE  r04,@rr06 
2250   3  A6 E4 60 CP  RE4,#60 
2253   2  FB E5    JR  UGE,relE5  ; 223A 
2255   2  00 E7    DEC RE7 
2257   3  D6 19 FE CALL 19FE 
225a   2  9C B5    LD   r09,#B5 
225c   3  D6 22 E3 CALL 22E3 
225f   2  82 58    LDE  r05,@rr08 
2261   3  56 E5 F0 AND  RE5,#F0 
2264   2  42 15    OR   r01,r05 
2266   2  92 18    LDE  r08,@rr01 
2268   1  7E       INC  r07 
2269   1  9E       INC  r09 
226a   2  82 46    LDE  r04,@rr06 
226c   2  92 48    LDE  r08,@rr04 
226e   3  56 30 7F AND  R30,#7F 
2271   2  BC 2C    LD   r0B,#2C 
2273   2  7C B5    LD   r07,#B5 
2275   3  D6 22 F4 CALL 22F4 
2278   2  82 56    LDE  r05,@rr06 
227a   3  76 E5 80 TM   RE5,#80 
227d   2  6B 02    JR  Z,rel02  ; 2281 
227f   2  BC 3C    LD   r0B,#3C 
2281   3  D6 21 E1 CALL 21E1 
2284   2  7C B7    LD   r07,#B7 
2286   3  D6 22 F4 CALL 22F4 
2289   2  82 56    LDE  r05,@rr06 
228b   2  7C 03    LD   r07,#03 
228d   2  92 56    LDE  r06,@rr05 
228f   3  D6 17 56 CALL 1756 
2292   3  E6 38 CC LD   R38,#CC 
2295   2  7C B5    LD   r07,#B5 
2297   3  8D 22 F4 JP  cc,22F4 
229a   3  D6 20 EE CALL 20EE 
229d   2  B0 E4    CLR  RE4 
229f   2  92 46    LDE  r06,@rr04 
22a1   1  7E       INC  r07 
22a2   2  92 46    LDE  r06,@rr04 
22a4   3  D6 22 D6 CALL 22D6 
22a7   3  8D 21 7E JP  cc,217E 
22aa   2  7C B5    LD   r07,#B5 
22ac   3  D6 22 F4 CALL 22F4 
22af   2  82 56    LDE  r05,@rr06 
22b1   3  B6 E5 80 XOR  RE5,#80 
22b4   2  92 56    LDE  r06,@rr05 
22b6   2  8B B9    JR  ,relB9  ; 2271 
22b8   2  6C 40    LD   r06,#40 
22ba   2  7C 03    LD   r07,#03 
22bc   2  82 56    LDE  r05,@rr06 
22be   2  7C B7    LD   r07,#B7 
22c0   3  D6 22 F4 CALL 22F4 
22c3   2  92 56    LDE  r06,@rr05 
22c5   2  00 E7    DEC RE7 
22c7   2  00 E7    DEC RE7 
22c9   2  82 56    LDE  r05,@rr06 
22cb   3  56 E5 DF AND  RE5,#DF 
22ce   2  92 56    LDE  r06,@rr05 
22d0   3  8D 20 E3 JP  cc,20E3 
22d3   3  8D 20 D4 JP  cc,20D4 
22d6   2  F0 38    SWAP R1 
22d8   3  56 38 F0 AND  R38,#F0 
22db   3  44 63 38 OR   R38,R63 
22de   2  58 38    LD  r05,R38 
22e0   3  8D 17 56 JP  cc,1756 
22e3   2  8C 40    LD   r08,#40 
22e5   2  90 44    RL  R44 
22e7   2  90 44    RL  R44 
22e9   3  04 44 E9 ADD  RE9,R44 
22ec   2  E0 44    RR   R44 
22ee   2  E0 44    RR   R44 
22f0   3  04 44 E9 ADD  RE9,R44 
22f3   1  AF       RET 
22f4   2  6C 40    LD   r06,#40 
22f6   2  90 44    RL  R44 
22f8   2  90 44    RL  R44 
22fa   3  04 44 E7 ADD  RE7,R44 
22fd   2  E0 44    RR   R44 
22ff   2  E0 44    RR   R44 
2301   3  04 44 E7 ADD  RE7,R44 
2304   1  AF       RET 
2305   3  D6 1B 34 CALL 1B34 
2308   3  76 E7 80 TM   RE7,#80 
230b   2  6B 03    JR  Z,rel03  ; 2310 
230d   3  E6 61 0A LD   R61,#0A 
2310   1  AF       RET 
2311   3  56 30 FE AND  R30,#FE 
2314   3  46 30 40 OR   R30,#40 
2317   2  8C 40    LD   r08,#40 
2319   2  9C B1    LD   r09,#B1 
231b   2  6C 40    LD   r06,#40 
231d   2  7C 02    LD   r07,#02 
231f   2  82 48    LDE  r04,@rr08 
2321   2  92 46    LDE  r06,@rr04 
2323   1  7E       INC  r07 
2324   1  9E       INC  r09 
2325   2  82 48    LDE  r04,@rr08 
2327   2  92 46    LDE  r06,@rr04 
2329   3  D6 1A 16 CALL 1A16 
232c   2  8C 40    LD   r08,#40 
232e   2  9C 02    LD   r09,#02 
2330   2  82 48    LDE  r04,@rr08 
2332   3  56 E4 0F AND  RE4,#0F 
2335   2  58 E4    LD  r05,RE4 
2337   3  A6 E4 0A CP  RE4,#0A 
233a   2  7B 07    JR  C,rel07  ; 2343 
233c   2  5C 10    LD   r05,#10 
233e   3  26 E4 0A SUB  RE4,#0A 
2341   2  42 54    OR   r05,r04 
2343   2  6C 40    LD   r06,#40 
2345   2  7C 04    LD   r07,#04 
2347   2  92 56    LDE  r06,@rr05 
2349   1  7E       INC  r07 
234a   1  9E       INC  r09 
234b   2  82 48    LDE  r04,@rr08 
234d   2  92 46    LDE  r06,@rr04 
234f   1  AF       RET 
2350   3  E6 37 CC LD   R37,#CC 
2353   3  E6 38 CC LD   R38,#CC 
2356   2  6C 40    LD   r06,#40 
2358   2  7C 04    LD   r07,#04 
235a   2  B0 E4    CLR  RE4 
235c   2  92 46    LDE  r06,@rr04 
235e   1  7E       INC  r07 
235f   2  92 46    LDE  r06,@rr04 
2361   3  46 30 01 OR   R30,#01 
2364   3  D6 24 9F CALL 249F 
2367   2  6C 40    LD   r06,#40 
2369   2  7C 04    LD   r07,#04 
236b   2  82 46    LDE  r04,@rr06 
236d   1  7E       INC  r07 
236e   2  82 56    LDE  r05,@rr06 
2370   3  D6 24 C8 CALL 24C8 
2373   2  92 56    LDE  r06,@rr05 
2375   2  00 E7    DEC RE7 
2377   2  92 46    LDE  r06,@rr04 
2379   1  AF       RET 
237a   2  6C 40    LD   r06,#40 
237c   2  7C 05    LD   r07,#05 
237e   2  82 46    LDE  r04,@rr06 
2380   3  A6 E4 60 CP  RE4,#60 
2383   2  FB 2E    JR  UGE,rel2E  ; 23B3 
2385   2  00 E7    DEC RE7 
2387   2  82 46    LDE  r04,@rr06 
2389   2  42 44    OR   r04,r04 
238b   2  6B 26    JR  Z,rel26  ; 23B3 
238d   3  A6 E4 13 CP  RE4,#13 
2390   2  FB 21    JR  UGE,rel21  ; 23B3 
2392   2  18 E4    LD  r01,RE4 
2394   3  D6 19 FE CALL 19FE 
2397   2  8C 40    LD   r08,#40 
2399   2  9C 02    LD   r09,#02 
239b   2  82 58    LDE  r05,@rr08 
239d   3  56 E5 F0 AND  RE5,#F0 
23a0   2  42 15    OR   r01,r05 
23a2   2  92 18    LDE  r08,@rr01 
23a4   2  9C 03    LD   r09,#03 
23a6   2  7C 05    LD   r07,#05 
23a8   2  82 46    LDE  r04,@rr06 
23aa   2  92 48    LDE  r08,@rr04 
23ac   2  48 E1    LD  r04,RE1 
23ae   3  56 30 7F AND  R30,#7F 
23b1   2  8B 14    JR  ,rel14  ; 23C7 
23b3   3  E6 61 15 LD   R61,#15 
23b6   3  8D 23 29 JP  cc,2329 
23b9   3  46 30 01 OR   R30,#01 
23bc   2  6C 40    LD   r06,#40 
23be   2  7C 02    LD   r07,#02 
23c0   2  82 46    LDE  r04,@rr06 
23c2   3  B6 E4 10 XOR  RE4,#10 
23c5   2  92 46    LDE  r06,@rr04 
23c7   2  BC 20    LD   r0B,#20 
23c9   3  76 E4 10 TM   RE4,#10 
23cc   2  6B 02    JR  Z,rel02  ; 23D0 
23ce   2  BC 24    LD   r0B,#24 
23d0   2  AC 0B    LD   r0A,#0B 
23d2   3  D6 10 FC CALL L10FC 
23d5   2  6C 4C    LD   r06,#4C 
23d7   2  F3 6D    LD  @r06,r0D 
23d9   1  6E       INC  r06 
23da   2  F3 6C    LD  @r06,r0C 
23dc   1  6E       INC  r06 
23dd   2  A0 EA    INCW RR1 
23df   1  6E       INC  r06 
23e0   2  82 5A    LDE  r05,@rr0A 
23e2   2  F3 65    LD  @r06,r05 
23e4   2  A0 EA    INCW RR1 
23e6   2  00 E6    DEC RE6 
23e8   2  82 5A    LDE  r05,@rr0A 
23ea   2  F3 65    LD  @r06,r05 
23ec   1  AF       RET 
23ed   2  6C 40    LD   r06,#40 
23ef   2  7C 02    LD   r07,#02 
23f1   2  82 B6    LDE  r0B,@rr06 
23f3   2  8B 16    JR  ,rel16  ; 240B 
23f5   3  46 30 01 OR   R30,#01 
23f8   2  6C 40    LD   r06,#40 
23fa   2  7C 02    LD   r07,#02 
23fc   2  82 B6    LDE  r0B,@rr06 
23fe   3  06 EB 20 ADD EB,#20 
2401   3  66 EB E0 TCM R1,IM 
2404   2  EB 03    JR  NZ,rel03  ; 2409 
2406   3  56 EB 1F AND  REB,#1F 
2409   2  92 B6    LDE  r06,@rr0B 
240b   2  F0 EB    SWAP R1 
240d   2  90 EB    RL  REB 
240f   3  56 EB 1C AND  REB,#1C 
2412   2  8B BC    JR  ,relBC  ; 23D0 
2414   3  D6 1B 34 CALL 1B34 
2417   3  76 E7 80 TM   RE7,#80 
241a   2  EB 0A    JR  NZ,rel0A  ; 2426 
241c   3  46 30 C0 OR   R30,#C0 
241f   3  E6 44 FF LD   R44,#FF 
2422   3  E6 19 46 LD   R19,#46 
2425   1  AF       RET 
2426   3  E6 61 02 LD   R61,#02 
2429   1  AF       RET 
242a   2  B0 19    CLR  R19 
242c   3  D6 1F 79 CALL 1F79 
242f   1  AF       RET 
2430   3  D6 24 39 CALL 2439 
2433   3  8D 1C F7 JP  cc,1CF7 
2436   3  E6 61 02 LD   R61,#02 
2439   3  56 33 F7 AND  R33,#F7 
243c   3  56 30 7F AND  R30,#7F 
243f   3  76 30 04 TM   R30,#04 
2442   2  EB 03    JR  NZ,rel03  ; 2447 
2444   3  56 30 BF AND  R30,#BF 
2447   2  B0 19    CLR  R19 
2449   1  AF       RET 
244a   2  B0 19    CLR  R19 
244c   3  56 33 FD AND  R33,#FD 
244f   3  56 30 3B AND  R30,#3B 
2452   3  56 36 F7 AND  R36,#F7 
2455   1  AF       RET 
2456   2  20 44    INC  R44 
2458   3  46 36 80 OR   R36,#80 
245b   3  46 1B 08 OR   R1B,#08 
245e   3  E6 19 64 LD   R19,#64 
2461   3  46 30 40 OR   R30,#40 
2464   1  AF       RET 
2465   2  5C CB    LD   r05,#CB 
2467   3  A6 44 14 CP  R44,#14 
246a   2  8B 05    JR  ,rel05  ; 2471 
246c   2  5C 17    LD   r05,#17 
246e   3  A6 44 04 CP  R44,#04 
2471   2  FB C3    JR  UGE,relC3  ; 2436 
2473   3  56 30 7F AND  R30,#7F 
2476   2  4C 40    LD   r04,#40 
2478   3  04 44 E5 ADD  RE5,R44 
247b   3  04 44 E5 ADD  RE5,R44 
247e   2  82 34    LDE  r03,@rr04 
2480   2  6C 4C    LD   r06,#4C 
2482   3  D6 24 88 CALL 2488 
2485   1  5E       INC  r05 
2486   2  82 34    LDE  r03,@rr04 
2488   2  70 E3    PUSH RE3 
248a   3  D6 24 91 CALL 2491 
248d   2  50 E3    POP  RE3 
248f   2  F0 E3    SWAP R1 
2491   3  56 E3 0F AND  RE3,#0F 
2494   2  AC 0C    LD   r0A,#0C 
2496   2  B8 E3    LD  r0B,RE3 
2498   3  D6 10 FC CALL L10FC 
249b   2  F3 6C    LD  @r06,r0C 
249d   1  6E       INC  r06 
249e   1  AF       RET 
249f   2  F0 38    SWAP R1 
24a1   2  58 38    LD  r05,R38 
24a3   3  56 38 F0 AND  R38,#F0 
24a6   3  44 63 38 OR   R38,R63 
24a9   2  F0 37    SWAP R1 
24ab   3  56 37 F0 AND  R37,#F0 
24ae   3  56 E5 0F AND  RE5,#0F 
24b1   3  44 E5 37 OR   R37,RE5 
24b4   2  58 37    LD  r05,R37 
24b6   3  76 E5 F0 TM   RE5,#F0 
24b9   2  EB 03    JR  NZ,rel03  ; 24BE 
24bb   3  46 E5 C0 OR   RE5,#C0 
24be   2  6C 4C    LD   r06,#4C 
24c0   3  D6 17 58 CALL 1758 
24c3   2  58 38    LD  r05,R38 
24c5   3  8D 17 56 JP  cc,1756 
24c8   2  F0 E5    SWAP R1 
24ca   2  38 E5    LD  r03,RE5 
24cc   3  56 E5 F0 AND  RE5,#F0 
24cf   3  44 63 E5 OR   RE5,R63 
24d2   2  F0 E4    SWAP R1 
24d4   3  56 E4 F0 AND  RE4,#F0 
24d7   3  56 E3 0F AND  RE3,#0F 
24da   2  42 43    OR   r04,r03 
24dc   1  AF       RET 
24dd   3  76 30 01 TM   R30,#01 
24e0   3  6D 1E 56 JP  cc,1E56 
24e3   3  A6 61 16 CP  R61,#16 
24e6   2  EB 03    JR  NZ,rel03  ; 24EB 
24e8   3  D6 23 7A CALL 237A 
24eb   3  D6 1E 7F CALL L1E7F 
24ee   2  DC B1    LD   r0D,#B1 
24f0   3  D6 05 CF CALL 05CF 
24f3   3  E6 1C 19 LD   R1C,#19 
24f6   3  E6 1D 9B LD   R1D,#9B 
24f9   3  56 30 FE AND  R30,#FE 
24fc   3  8D 1E 56 JP  cc,1E56 
24ff   3  76 66 10 TM   R66,#10 
2502   3  ED 27 F8 JP  cc,27F8 
2505   3  E6 F2 39 LD   RF2,#39 
2508   3  46 F1 0C OR   RF1,#0C 
250b   2  8B 12    JR  ,rel12  ; 251F 
250d   3  D6 27 BC CALL 27BC 
2510   3  E6 F2 D0 LD   RF2,#D0 
2513   3  46 F1 0C OR   RF1,#0C 
2516   3  46 36 04 OR   R36,#04 
2519   3  E6 55 14 LD   R55,#14 
251c   3  8D 26 4D JP  cc,264D 
251f   3  D6 27 BC CALL 27BC 
2522   2  9C 09    LD   r09,#09 
2524   3  E6 F3 12 LD   RF3,#12 ; T1 prescaler
2527   3  E6 F2 56 LD   RF2,#56 
252a   3  56 FA DB AND  RFA,#DB IRQ register
252d   3  46 F1 2C OR   RF1,#2C 
2530   3  76 FA 04 TM   RFA,#04 ; IRQ register
2533   2  EB 0B    JR  NZ,rel0B  ; 2540 
2535   2  9A F9    DJNZ  r09,relF9 
2537   3  56 F1 03 AND  RF1,#03 
253a   3  E6 F2 6B LD   RF2,#6B 
253d   3  46 F1 0C OR   RF1,#0C 
2540   3  66 3A 30 TCM R1,IM 
2543   2  EB 05    JR  NZ,rel05  ; 254A 
2545   3  46 02 04 OR   R02,#04 
2548   2  8B 03    JR  ,rel03  ; 254D 
254a   3  56 02 FB AND  R02,#FB 
254d   3  D6 27 BC CALL 27BC 
2550   3  56 FA DB AND  RFA,#DB ; IRQ register
2553   3  76 39 01 TM   R39,#01 
2556   2  6B 19    JR  Z,rel19  ; 2571 
2558   3  66 3A 30 TCM R1,IM 
255b   2  EB 14    JR  NZ,rel14  ; 2571 
255d   3  56 39 FE AND  R39,#FE 
2560   3  E6 F2 2B LD   RF2,#2B 
2563   3  46 F1 0C OR   RF1,#0C 
2566   3  46 35 C0 OR   R35,#C0 
2569   3  46 33 40 OR   R33,#40 
256c   2  B0 32    CLR  R32 
256e   3  8D 26 56 JP  cc,2656 
2571   3  E6 F3 07 LD   RF3,#07 ; T1 prescaler
2574   3  E6 F2 34 LD   RF2,#34 
2577   3  46 F1 AC OR   RF1,#AC 
257a   2  9C 08    LD   r09,#08 
257c   3  76 FA 04 TM   RFA,#04 ; IRQ register
257f   2  EB 0E    JR  NZ,rel0E  ; 258F 
2581   2  9A F9    DJNZ  r09,relF9 
2583   3  56 F1 03 AND  RF1,#03 
2586   3  E6 F2 AA LD   RF2,#AA 
2589   3  46 F1 0C OR   RF1,#0C 
258c   3  8D 26 4D JP  cc,264D 
258f   3  46 E8 08 OR   RE8,#08 
2592   2  92 8E    LDE  r0E,@rr08 
2594   3  E4 51 45 LD   R45,R51 
2597   2  AC 46    LD   r0A,#46 
2599   2  48 FB    LD  r04,RFB 
259b   3  E6 FB 20 LD   RFB,#20 
259e   2  98 02    LD  r09,R02 
25a0   3  E6 56 25 LD   R56,#25 
25a3   3  E6 57 AD LD   R57,#AD 
25a6   2  CC 80    LD   r0C,#80 
25a8   2  DC 03    LD   r0D,#03 
25aa   1  9F       EI 
25ab   2  8B FE    JR  ,relFE  ; 25AB 
25ad   2  C3 AC    LDCI Ir1,Irr2 
25af   2  00 ED    DEC RED 
25b1   1  EF       CCF 
25b2   2  C3 AC    LDCI Ir1,Irr2 
25b4   3  46 02 01 OR   R02,#01 
25b7   2  00 ED    DEC RED 
25b9   2  C3 AC    LDCI Ir1,Irr2 
25bb   2  00 ED    DEC RED 
25bd   1  FF       NOP 
25be   2  C3 AC    LDCI Ir1,Irr2 
25c0   2  00 ED    DEC RED 
25c2   2  99 02    LD  R02,r09 
25c4   2  C3 AC    LDCI Ir1,Irr2 
25c6   2  00 ED    DEC RED 
25c8   3  56 F1 03 AND  RF1,#03 
25cb   2  C3 AC    LDCI Ir1,Irr2 
25cd   3  06 FF 03 ADD FF,#03 
25d0   2  49 FB    LD  RFB,r04 
25d2   3  E6 F3 13 LD   RF3,#13 
25d5   3  E6 F2 55 LD   RF2,#55 
25d8   3  46 F1 0C OR   RF1,#0C 
25db   2  CC 40    LD   r0C,#40 
25dd   2  DC 5A    LD   r0D,#5A 
25df   2  82 BC    LDE  r0B,@rr0C 
25e1   3  B6 EB A0 XOR  REB,#A0 
25e4   2  48 46    LD  r04,R46 
25e6   2  B2 4B    XOR  r04,r0B 
25e8   3  76 E4 E0 TM   RE4,#E0 
25eb   2  EB 5E    JR  NZ,rel5E  ; 264B 
25ed   2  48 4B    LD  r04,R4B 
25ef   2  F0 E4    SWAP R1 
25f1   2  10 E4    RLC  RE4 
25f3   2  10 32    RLC  R32 
25f5   2  48 49    LD  r04,R49 
25f7   2  60 E4    COM  RE4 
25f9   3  A4 47 E4 CP  RE4,R47 
25fc   2  EB 4F    JR  NZ,rel4F  ; 264D 
25fe   2  48 4A    LD  r04,R4A 
2600   2  60 E4    COM  RE4 
2602   3  A4 48 E4 CP  RE4,R48 
2605   2  EB 46    JR  NZ,rel46  ; 264D 
2607   3  46 39 00 OR   R39,#00 
260a   2  48 46    LD  r04,R46 
260c   2  F0 E4    SWAP R1 
260e   3  B4 46 E4 XOR  RE4,R46 
2611   3  B4 4B E4 XOR  RE4,R4B 
2614   3  56 E4 F0 AND  RE4,#F0 
2617   2  EB 05    JR  NZ,rel05  ; 261E 
2619   3  56 5E 7F AND  R5E,#7F 
261c   2  8B 28    JR  ,rel28  ; 2646 
261e   2  DC 5C    LD   r0D,#5C 
2620   2  82 9C    LDE  r09,@rr0C 
2622   2  B2 49    XOR  r04,r09 
2624   3  56 E4 F0 AND  RE4,#F0 
2627   2  F0 E4    SWAP R1 
2629   2  AC 27    LD   r0A,#27 
262b   2  BC D4    LD   r0B,#D4 
262d   2  02 B4    ADD  r0B,r04 
262f   3  16 EA 00 ADC  REA,#00 
2632   2  82 4A    LDE  r04,@rr0A 
2634   3  76 E4 FC TM   RE4,#FC 
2637   2  EB 14    JR  NZ,rel14  ; 264D 
2639   2  49 10    LD  R10,r04 
263b   3  46 33 04 OR   R33,#04 
263e   3  76 10 03 TM   R10,#03 
2641   2  EB 13    JR  NZ,rel13  ; 2656 
2643   3  B6 35 C0 XOR  R35,#C0 
2646   3  56 33 FB AND  R33,#FB 
2649   2  8B 0B    JR  ,rel0B  ; 2656 
264b   2  B0 32    CLR  R32 
264d   3  76 33 04 TM   R33,#04 
2650   2  6B 04    JR  Z,rel04  ; 2656 
2652   2  00 10    DEC R10 
2654   2  8B E8    JR  ,relE8  ; 263E 
2656   3  D6 27 BC CALL 27BC 
2659   3  46 03 40 OR   R03,#40 
265c   3  56 FA DB AND  RFA,#DB ; IRQ register
265f   3  E6 F3 07 LD   RF3,#07 
2662   3  E6 F2 32 LD   RF2,#32 
2665   2  5C 2C    LD   r05,#2C 
2667   3  66 3A 30 TCM R1,IM 
266a   2  EB 0A    JR  NZ,rel0A  ; 2676 
266c   3  46 E5 80 OR   RE5,#80 
266f   2  82 4E    LDE  r04,@rr0E 
2671   3  46 E8 40 OR   RE8,#40 
2674   2  92 8E    LDE  r0E,@rr08 
2676   3  44 E5 F1 OR   RF1,RE5 
2679   2  9C 08    LD   r09,#08 
267b   3  76 FA 04 TM   RFA,#04 ; IRQ register
267e   2  EB 0B    JR  NZ,rel0B  ; 268B 
2680   2  9A F9    DJNZ  r09,relF9 
2682   3  56 F1 83 AND  RF1,#83 
2685   3  E6 F2 08 LD   RF2,#08 
2688   3  46 F1 0C OR   RF1,#0C 
268b   3  56 FA FB AND  RFA,#FB ; IRQ register
268e   2  82 4E    LDE  r04,@rr0E 
2690   3  56 E8 57 AND  RE8,#57 
2693   3  76 33 40 TM   R33,#40 
2696   2  6B 08    JR  Z,rel08  ; 26A0 
2698   3  76 35 40 TM   R35,#40 
269b   2  6B 03    JR  Z,rel03  ; 26A0 
269d   3  46 E8 20 OR   RE8,#20 
26a0   2  92 8E    LDE  r0E,@rr08 
26a2   3  76 FA 20 TM   RFA,#20 ; IRQ register
26a5   2  6B FB    JR  Z,relFB  ; 26A2 
26a7   2  98 02    LD  r09,R02 
26a9   3  56 F1 03 AND  RF1,#03 
26ac   3  56 FA DF AND  RFA,#DF ; IRQ register
26af   2  48 FA    LD  r04,RFA 
26b1   3  E6 F3 E2 LD   RF3,#E2 
26b4   3  E4 58 11 LD   R11,R58 
26b7   3  D6 27 DD CALL 27DD 
26ba   2  A9 F2    LD  RF2,r0A 
26bc   3  46 F1 0C OR   RF1,#0C 
26bf   3  76 E4 04 TM   RE4,#04 
26c2   2  6B 0E    JR  Z,rel0E  ; 26D2 
26c4   3  76 3A 10 TM   R3A,#10 
26c7   2  6B 15    JR  Z,rel15  ; 26DE 
26c9   2  00 55    DEC R55 
26cb   2  EB 14    JR  NZ,rel14  ; 26E1 
26cd   3  56 3A EF AND  R3A,#EF 
26d0   2  8B 0C    JR  ,rel0C  ; 26DE 
26d2   3  76 3A 10 TM   R3A,#10 
26d5   2  EB 07    JR  NZ,rel07  ; 26DE 
26d7   2  00 55    DEC R55 
26d9   2  EB 06    JR  NZ,rel06  ; 26E1 
26db   3  46 3A 10 OR   R3A,#10 
26de   3  E6 55 14 LD   R55,#14 
26e1   3  76 E8 60 TM   RE8,#60 
26e4   2  6B 03    JR  Z,rel03  ; 26E9 
26e6   3  56 02 DF AND  R02,#DF 
26e9   3  D6 1B 34 CALL 1B34 
26ec   2  58 3A    LD  r05,R3A 
26ee   3  56 E5 03 AND  RE5,#03 
26f1   3  56 E7 10 AND  RE7,#10 
26f4   2  D0 E7    SRA  RE7 
26f6   2  D0 E7    SRA  RE7 
26f8   2  42 57    OR   r05,r07 
26fa   2  82 4E    LDE  r04,@rr0E 
26fc   3  56 E8 F8 AND  RE8,#F8 
26ff   2  42 85    OR   r08,r05 
2701   2  92 8E    LDE  r0E,@rr08 
2703   3  76 03 10 TM   R03,#10 
2706   2  EB 0C    JR  NZ,rel0C  ; 2714 
2708   3  E6 F6 D0 LD   RF6,#D0 ; port 2 mode register
270b   1  FF       NOP 
270c   1  FF       NOP 
270d   1  FF       NOP 
270e   3  E4 02 FE LD   RFE,R02 
2711   3  E6 F6 10 LD   RF6,#10 ; port 2 mode register
2714   3  D6 27 BC CALL 27BC 
2717   2  AC 9E    LD   r0A,#9E 
2719   3  D6 27 C3 CALL 27C3 
271c   3  D6 27 B7 CALL 27B7 
271f   3  D6 27 DD CALL 27DD 
2722   3  D6 27 B7 CALL 27B7 
2725   2  AC 83    LD   r0A,#83 
2727   3  D6 27 C3 CALL 27C3 
272a   2  20 51    INC  R51 
272c   3  D6 27 B7 CALL 27B7 
272f   3  56 FA D9 AND  RFA,#D9 ; IRQ register
2732   3  E6 F3 07 LD   RF3,#07 
2735   3  E6 F2 B0 LD   RF2,#B0 
2738   3  46 F1 AC OR   RF1,#AC 
273b   2  82 4E    LDE  r04,@rr0E 
273d   3  76 E8 20 TM   RE8,#20 
2740   2  6B 05    JR  Z,rel05  ; 2747 
2742   3  56 E8 9F AND  RE8,#9F 
2745   2  92 8E    LDE  r0E,@rr08 
2747   2  9C 0A    LD   r09,#0A 
2749   3  76 FA 04 TM   RFA,#04 ; IRQ register
274c   2  EB 22    JR  NZ,rel22  ; 2770 
274e   2  9A F9    DJNZ  r09,relF9 
2750   2  EC 80    LD   r0E,#80 
2752   2  FC 00    LD   r0F,#00 
2754   2  82 4E    LDE  r04,@rr0E 
2756   3  56 E8 9F AND  RE8,#9F 
2759   2  92 8E    LDE  r0E,@rr08 
275b   3  46 FB 02 OR   RFB,#02 
275e   3  56 F1 03 AND  RF1,#03 
2761   3  E6 F3 12 LD   RF3,#12 
2764   3  E6 F2 69 LD   RF2,#69 
2767   3  46 F1 0C OR   RF1,#0C 
276a   3  46 02 20 OR   R02,#20 
276d   3  8D 25 0D JP  cc,250D 
2770   3  76 3A 10 TM   R3A,#10 
2773   2  6B DB    JR  Z,relDB  ; 2750 
2775   2  98 32    LD  r09,R32 
2777   3  56 E9 07 AND  RE9,#07 
277a   3  A6 E9 03 CP  RE9,#03 
277d   2  6B 05    JR  Z,rel05  ; 2784 
277f   3  A6 E9 04 CP  RE9,#04 
2782   2  EB CC    JR  NZ,relCC  ; 2750 
2784   3  56 FB FD AND  RFB,#FD 
2787   2  82 4E    LDE  r04,@rr0E 
2789   3  46 E8 80 OR   RE8,#80 
278c   3  56 E8 9F AND  RE8,#9F 
278f   2  92 8E    LDE  r0E,@rr08 
2791   2  AC 78    LD   r0A,#78 
2793   3  76 FA 20 TM   RFA,#20 ; IRQ register
2796   2  6B FB    JR  Z,relFB  ; 2793 
2798   3  76 03 02 TM   R03,#02 
279b   2  6B 02    JR  Z,rel02  ; 279F 
279d   2  AC 6A    LD   r0A,#6A 
279f   3  56 FA DF AND  RFA,#DF ; IRQ register
27a2   3  D6 27 BC CALL 27BC 
27a5   3  E6 F3 12 LD   RF3,#12 
27a8   2  A9 F2    LD  RF2,r0A 
27aa   3  46 F1 0C OR   RF1,#0C 
27ad   2  82 4E    LDE  r04,@rr0E 
27af   3  56 E8 7F AND  RE8,#7F 
27b2   2  92 8E    LDE  r0E,@rr08 
27b4   3  8D 25 40 JP  cc,2540 
27b7   2  A9 F2    LD  RF2,r0A 
27b9   3  46 F1 0C OR   RF1,#0C 
27bc   2  50 56    POP  R56 
27be   2  50 57    POP  R57 
27c0   2  31 20    SRP  #20 
27c2   1  BF       IRET 
27c3   3  56 03 DF AND  R03,#DF 
27c6   2  48 11    LD  r04,R11 
27c8   3  76 11 C0 TM   R11,#C0 
27cb   2  6B 02    JR  Z,rel02  ; 27CF 
27cd   2  4C 01    LD   r04,#01 
27cf   2  22 A4    SUB  r0A,r04 
27d1   2  22 A4    SUB  r0A,r04 
27d3   1  AF       RET 
27d4   1  FF       NOP 
27d5   2  00 01    DEC R01 
27d7   1  FF       NOP 
27d8   2  02 FF    ADD  r0F,r0F 
27da   1  FF       NOP 
27db   1  FF       NOP 
27dc   2  03 82    ADD  r08,@r02 
27de   1  AE       INC  r0A 
27df   3  46 E8 10 OR   RE8,#10 
27e2   2  92 8E    LDE  r0E,@rr08 
27e4   3  56 E8 EF AND  RE8,#EF 
27e7   2  92 8E    LDE  r0E,@rr08 
27e9   3  46 03 20 OR   R03,#20 
27ec   2  A8 11    LD  r0A,R11 
27ee   3  76 11 C0 TM   R11,#C0 
27f1   2  6B 02    JR  Z,rel02  ; 27F5 
27f3   2  AC 01    LD   r0A,#01 
27f5   2  90 EA    RL  REA 
27f7   1  AF       RET 
27f8   3  E6 F2 95 LD   RF2,#95 
27fb   3  46 F1 0C OR   RF1,#0C 
27fe   3  D6 27 BC CALL 27BC 
2801   2  9C 09    LD   r09,#09 
2803   3  E6 F3 12 LD   RF3,#12 
2806   3  E6 F2 56 LD   RF2,#56 
2809   3  56 FA DB AND  RFA,#DB ; IRQ register
280c   3  46 F1 2C OR   RF1,#2C 
280f   3  76 FA 04 TM   RFA,#04 ; IRQ register
2812   2  EB 0B    JR  NZ,rel0B  ; 281F 
2814   2  9A F9    DJNZ  r09,relF9 
2816   3  56 F1 03 AND  RF1,#03 
2819   3  E6 F2 6B LD   RF2,#6B 
281c   3  46 F1 0C OR   RF1,#0C 
281f   3  66 3A 30 TCM R1,IM 
2822   2  EB 05    JR  NZ,rel05  ; 2829 
2824   3  46 02 04 OR   R02,#04 
2827   2  8B 03    JR  ,rel03  ; 282C 
2829   3  56 02 FB AND  R02,#FB 
282c   3  D6 27 BC CALL 27BC 
282f   3  56 FA DB AND  RFA,#DB ; IRQ register
2832   3  76 39 01 TM   R39,#01 
2835   2  6B 19    JR  Z,rel19  ; 2850 
2837   3  66 3A 30 TCM R1,IM 
283a   2  EB 14    JR  NZ,rel14  ; 2850 
283c   3  56 39 FE AND  R39,#FE 
283f   3  E6 F2 2B LD   RF2,#2B 
2842   3  46 F1 0C OR   RF1,#0C 
2845   3  46 35 C0 OR   R35,#C0 
2848   3  46 33 40 OR   R33,#40 
284b   2  B0 32    CLR  R32 
284d   3  8D 29 35 JP  cc,2935 
2850   3  E6 F3 07 LD   RF3,#07 
2853   3  E6 F2 34 LD   RF2,#34 
2856   3  46 F1 AC OR   RF1,#AC 
2859   2  9C 08    LD   r09,#08 
285b   3  76 FA 04 TM   RFA,#04 ; IRQ register
285e   2  EB 0E    JR  NZ,rel0E  ; 286E 
2860   2  9A F9    DJNZ  r09,relF9 
2862   3  56 F1 03 AND  RF1,#03 
2865   3  E6 F2 AA LD   RF2,#AA 
2868   3  46 F1 0C OR   RF1,#0C 
286b   3  8D 29 2C JP  cc,292C 
286e   3  46 E8 08 OR   RE8,#08 
2871   2  92 8E    LDE  r0E,@rr08 
2873   3  E4 51 45 LD   R45,R51 
2876   2  AC 46    LD   r0A,#46 
2878   2  48 FB    LD  r04,RFB 
287a   3  E6 FB 20 LD   RFB,#20 
287d   2  98 02    LD  r09,R02 
287f   3  E6 56 28 LD   R56,#28 
2882   3  E6 57 8C LD   R57,#8C 
2885   2  CC 80    LD   r0C,#80 
2887   2  DC 03    LD   r0D,#03 
2889   1  9F       EI 
288a   2  8B FE    JR  ,relFE  ; 288A 
288c   2  C3 AC    LDCI Ir1,Irr2 
288e   2  00 ED    DEC RED 
2890   1  EF       CCF 
2891   2  C3 AC    LDCI Ir1,Irr2 
2893   3  46 02 01 OR   R02,#01 
2896   2  00 ED    DEC RED 
2898   2  C3 AC    LDCI Ir1,Irr2 
289a   2  00 ED    DEC RED 
289c   1  FF       NOP 
289d   2  C3 AC    LDCI Ir1,Irr2 
289f   2  00 ED    DEC RED 
28a1   2  99 02    LD  R02,r09 
28a3   2  C3 AC    LDCI Ir1,Irr2 
28a5   2  00 ED    DEC RED 
28a7   3  56 F1 03 AND  RF1,#03 
28aa   2  C3 AC    LDCI Ir1,Irr2 
28ac   3  06 FF 03 ADD FF,#03 
28af   2  49 FB    LD  RFB,r04 
28b1   3  E6 F3 07 LD   RF3,#07 
28b4   3  E6 F2 5D LD   RF2,#5D 
28b7   3  46 F1 0C OR   RF1,#0C 
28ba   2  CC 40    LD   r0C,#40 
28bc   2  DC 5A    LD   r0D,#5A 
28be   2  82 BC    LDE  r0B,@rr0C 
28c0   3  B6 EB A0 XOR  REB,#A0 
28c3   2  48 46    LD  r04,R46 
28c5   2  B2 4B    XOR  r04,r0B 
28c7   3  76 E4 E0 TM   RE4,#E0 
28ca   2  EB 5E    JR  NZ,rel5E  ; 292A 
28cc   2  48 4B    LD  r04,R4B 
28ce   2  F0 E4    SWAP R1 
28d0   2  10 E4    RLC  RE4 
28d2   2  10 32    RLC  R32 
28d4   2  48 49    LD  r04,R49 
28d6   2  60 E4    COM  RE4 
28d8   3  A4 47 E4 CP  RE4,R47 
28db   2  EB 4F    JR  NZ,rel4F  ; 292C 
28dd   2  48 4A    LD  r04,R4A 
28df   2  60 E4    COM  RE4 
28e1   3  A4 48 E4 CP  RE4,R48 
28e4   2  EB 46    JR  NZ,rel46  ; 292C 
28e6   3  46 39 00 OR   R39,#00 
28e9   2  48 46    LD  r04,R46 
28eb   2  F0 E4    SWAP R1 
28ed   3  B4 46 E4 XOR  RE4,R46 
28f0   3  B4 4B E4 XOR  RE4,R4B 
28f3   3  56 E4 F0 AND  RE4,#F0 
28f6   2  EB 05    JR  NZ,rel05  ; 28FD 
28f8   3  56 5E 7F AND  R5E,#7F 
28fb   2  8B 28    JR  ,rel28  ; 2925 
28fd   2  DC 5C    LD   r0D,#5C 
28ff   2  82 9C    LDE  r09,@rr0C 
2901   2  B2 49    XOR  r04,r09 
2903   3  56 E4 F0 AND  RE4,#F0 
2906   2  F0 E4    SWAP R1 
2908   2  AC 27    LD   r0A,#27 
290a   2  BC D4    LD   r0B,#D4 
290c   2  02 B4    ADD  r0B,r04 
290e   3  16 EA 00 ADC  REA,#00 
2911   2  82 4A    LDE  r04,@rr0A 
2913   3  76 E4 FC TM   RE4,#FC 
2916   2  EB 14    JR  NZ,rel14  ; 292C 
2918   2  49 10    LD  R10,r04 
291a   3  46 33 04 OR   R33,#04 
291d   3  76 10 03 TM   R10,#03 
2920   2  EB 13    JR  NZ,rel13  ; 2935 
2922   3  B6 35 C0 XOR  R35,#C0 
2925   3  56 33 FB AND  R33,#FB 
2928   2  8B 0B    JR  ,rel0B  ; 2935 
292a   2  B0 32    CLR  R32 
292c   3  76 33 04 TM   R33,#04 
292f   2  6B 04    JR  Z,rel04  ; 2935 
2931   2  00 10    DEC R10 
2933   2  8B E8    JR  ,relE8  ; 291D 
2935   3  D6 27 BC CALL 27BC 
2938   3  46 03 40 OR   R03,#40 
293b   3  56 FA DB AND  RFA,#DB ; IRQ register
293e   3  E6 F3 07 LD   RF3,#07 
2941   3  E6 F2 32 LD   RF2,#32 
2944   2  5C 2C    LD   r05,#2C 
2946   3  66 3A 30 TCM R1,IM 
2949   2  EB 0A    JR  NZ,rel0A  ; 2955 
294b   3  46 E5 80 OR   RE5,#80 
294e   2  82 4E    LDE  r04,@rr0E 
2950   3  46 E8 40 OR   RE8,#40 
2953   2  92 8E    LDE  r0E,@rr08 
2955   3  44 E5 F1 OR   RF1,RE5 
2958   2  9C 08    LD   r09,#08 
295a   3  76 FA 04 TM   RFA,#04 ; IRQ register
295d   2  EB 0B    JR  NZ,rel0B  ; 296A 
295f   2  9A F9    DJNZ  r09,relF9 
2961   3  56 F1 83 AND  RF1,#83 
2964   3  E6 F2 08 LD   RF2,#08 
2967   3  46 F1 0C OR   RF1,#0C 
296a   3  56 FA FB AND  RFA,#FB ; IRQ register
296d   2  82 4E    LDE  r04,@rr0E 
296f   3  56 E8 57 AND  RE8,#57 
2972   3  76 33 40 TM   R33,#40 
2975   2  6B 08    JR  Z,rel08  ; 297F 
2977   3  76 35 40 TM   R35,#40 
297a   2  6B 03    JR  Z,rel03  ; 297F 
297c   3  46 E8 20 OR   RE8,#20 
297f   2  92 8E    LDE  r0E,@rr08 
2981   3  76 FA 20 TM   RFA,#20 ; IRQ register
2984   2  6B FB    JR  Z,relFB  ; 2981 
2986   2  98 02    LD  r09,R02 
2988   3  56 F1 03 AND  RF1,#03 
298b   3  56 FA DF AND  RFA,#DF ; IRQ register
298e   2  48 FA    LD  r04,RFA 
2990   3  E6 F3 E2 LD   RF3,#E2 
2993   3  E4 58 11 LD   R11,R58 
2996   3  D6 27 DD CALL 27DD 
2999   2  A9 F2    LD  RF2,r0A 
299b   3  46 F1 0C OR   RF1,#0C 
299e   3  76 E4 04 TM   RE4,#04 
29a1   2  6B 0E    JR  Z,rel0E  ; 29B1 
29a3   3  76 3A 10 TM   R3A,#10 
29a6   2  6B 15    JR  Z,rel15  ; 29BD 
29a8   2  00 55    DEC R55 
29aa   2  EB 14    JR  NZ,rel14  ; 29C0 
29ac   3  56 3A EF AND  R3A,#EF 
29af   2  8B 0C    JR  ,rel0C  ; 29BD 
29b1   3  76 3A 10 TM   R3A,#10 
29b4   2  EB 07    JR  NZ,rel07  ; 29BD 
29b6   2  00 55    DEC R55 
29b8   2  EB 06    JR  NZ,rel06  ; 29C0 
29ba   3  46 3A 10 OR   R3A,#10 
29bd   3  E6 55 14 LD   R55,#14 
29c0   3  76 E8 60 TM   RE8,#60 
29c3   2  6B 03    JR  Z,rel03  ; 29C8 
29c5   3  56 02 DF AND  R02,#DF 
29c8   3  D6 1B 34 CALL 1B34 
29cb   2  58 3A    LD  r05,R3A 
29cd   3  56 E5 03 AND  RE5,#03 
29d0   3  56 E7 10 AND  RE7,#10 
29d3   2  D0 E7    SRA  RE7 
29d5   2  D0 E7    SRA  RE7 
29d7   2  42 57    OR   r05,r07 
29d9   2  82 4E    LDE  r04,@rr0E 
29db   3  56 E8 F8 AND  RE8,#F8 
29de   2  42 85    OR   r08,r05 
29e0   2  92 8E    LDE  r0E,@rr08 
29e2   3  76 03 10 TM   R03,#10 
29e5   2  EB 0C    JR  NZ,rel0C  ; 29F3 
29e7   3  E6 F6 D0 LD   RF6,#D0 ; port 2 mode register
29ea   1  FF       NOP 
29eb   1  FF       NOP 
29ec   1  FF       NOP 
29ed   3  E4 02 FE LD   RFE,R02 
29f0   3  E6 F6 10 LD   RF6,#10 ; port 2 mode register
29f3   3  D6 27 BC CALL 27BC 
29f6   2  AC 9E    LD   r0A,#9E 
29f8   3  D6 27 C3 CALL 27C3 
29fb   3  D6 27 B7 CALL 27B7 
29fe   3  D6 27 DD CALL 27DD 
2a01   3  D6 27 B7 CALL 27B7 
2a04   2  AC 7F    LD   r0A,#7F 
2a06   3  D6 27 C3 CALL 27C3 
2a09   2  20 51    INC  R51 
2a0b   3  D6 27 B7 CALL 27B7 
2a0e   3  56 FA D9 AND  RFA,#D9 ; IRQ register
2a11   3  E6 F3 07 LD   RF3,#07 
2a14   3  E6 F2 B0 LD   RF2,#B0 
2a17   3  46 F1 AC OR   RF1,#AC 
2a1a   2  4C 0A    LD   r04,#0A 
2a1c   2  4A FE    DJNZ  r04,relFE 
2a1e   3  76 E8 20 TM   RE8,#20 
2a21   2  6B 05    JR  Z,rel05  ; 2A28 
2a23   3  56 E8 9F AND  RE8,#9F 
2a26   2  92 8E    LDE  r0E,@rr08 
2a28   2  9C 0A    LD   r09,#0A 
2a2a   3  76 FA 04 TM   RFA,#04 ; IRQ register
2a2d   2  EB 22    JR  NZ,rel22  ; 2A51 
2a2f   2  9A F9    DJNZ  r09,relF9 
2a31   2  EC 80    LD   r0E,#80 
2a33   2  FC 00    LD   r0F,#00 
2a35   2  82 4E    LDE  r04,@rr0E 
2a37   3  56 E8 9F AND  RE8,#9F 
2a3a   2  92 8E    LDE  r0E,@rr08 
2a3c   3  46 FB 02 OR   RFB,#02 
2a3f   3  56 F1 03 AND  RF1,#03 
2a42   3  E6 F3 12 LD   RF3,#12 
2a45   3  E6 F2 69 LD   RF2,#69 
2a48   3  46 F1 0C OR   RF1,#0C 
2a4b   3  46 02 20 OR   R02,#20 
2a4e   3  8D 25 0D JP  cc,250D 
2a51   3  76 3A 10 TM   R3A,#10 
2a54   2  6B DB    JR  Z,relDB  ; 2A31 
2a56   2  98 32    LD  r09,R32 
2a58   3  56 E9 07 AND  RE9,#07 
2a5b   3  A6 E9 03 CP  RE9,#03 
2a5e   2  6B 05    JR  Z,rel05  ; 2A65 
2a60   3  A6 E9 04 CP  RE9,#04 
2a63   2  EB CC    JR  NZ,relCC  ; 2A31 
2a65   3  56 FB FD AND  RFB,#FD 
2a68   2  82 4E    LDE  r04,@rr0E 
2a6a   3  46 E8 80 OR   RE8,#80 
2a6d   3  56 E8 9F AND  RE8,#9F 
2a70   2  92 8E    LDE  r0E,@rr08 
2a72   2  AC 78    LD   r0A,#78 
2a74   3  76 FA 20 TM   RFA,#20 ; IRQ register
2a77   2  6B FB    JR  Z,relFB  ; 2A74 
2a79   3  76 03 02 TM   R03,#02 
2a7c   2  6B 02    JR  Z,rel02  ; 2A80 
2a7e   2  AC 6A    LD   r0A,#6A 
2a80   3  56 FA DF AND  RFA,#DF ; IRQ register
2a83   3  D6 27 BC CALL 27BC 
2a86   3  E6 F3 12 LD   RF3,#12 
2a89   2  A9 F2    LD  RF2,r0A 
2a8b   3  46 F1 0C OR   RF1,#0C 
2a8e   2  82 4E    LDE  r04,@rr0E 
2a90   3  56 E8 7F AND  RE8,#7F 
2a93   2  92 8E    LDE  r0E,@rr08 
2a95   3  8D 28 1F JP  cc,281F 
2a98   1  FF       NOP 
2a99   1  FF       NOP 
2a9a   1  FF       NOP 
2a9b   1  FF       NOP 
2a9c   1  FF       NOP 
2a9d   1  FF       NOP 
2a9e   1  FF       NOP 
