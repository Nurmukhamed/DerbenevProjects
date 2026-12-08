; GI5507
; Date: 1999-Dec-08 Rev.A
; Modified: 2001-0308b
; Matches 1:1 in binary to the original after compiling

; CPU registers
; SPL	equ	0FFh
; SPH	equ	0FEh
; IMR	equ	0FBh	; interrupt mask register
; IRQ	equ	0FAh
; IPR	equ	0F9h	; interrupt priority register
; P01M	equ	0F8h	; Port 0-1 Mode Register
; P3M	equ	0F7h	; Port 3 Mode Register
; P2M	equ	0F6h	; Port 2 Mode Register
; PRE0	equ	0F5h	; T0 Prescaler
; T0	equ	0F4h	; Time/Counter0
; PRE1	equ	0F3h	; T1 Prescaler
; T1	equ	0F2h	; T1
; TMR	equ	0F1h	; Timer Mode
; P3	equ	003h	; Port 3

	ORG	0000h

	DW	L157E	; IRQ0	; IR Detector
	DW	L1279	; IRQ1	; P33 (pin 30) encoded data
	DW	L111C	; IRQ2	; P31 (pin 39) points to RET
	DW	L111C	; IRQ3  ; P30 (pin 5) points to RET
	DW	L159F	; IRQ4	; T0
	DW	L1290	; IRQ5	; T1

; START OF THE PROGRAM
L000C:
		DI 
		CLR  00h
		LD		P01M,#0D7h
		LD   P2M,#35h
		LD   P3M,#01h
T0018:
		LD   SPL,#0F0h
		LD   SPH,#0FFh
		LD   IPR,#09h
		CLR  IMR	; disable interrupts
		EI
		DI
		OR   IMR,#20h ; enable IRQ5
		SRP  #00h ; select registers 00..0F
		LD   r14,#80h
		LD   r15,#00h
		LD   r8,#10h
		LDE  @rr14,r8 ; (8000)=10
		LD   r5,#10h
L0034:
		CLR  @r5 	; 
		INC  r5 
		JR  PL,L0034  ; L0034  repeated from 10h till 80h in r05

		SRP  #20h ; select registers 20..2F
		CLR  P3 	; P3
		OR   39h,#01h
		LD   r5,#0DDh ; '-','-' for LED ?
		CALL L173B 
		OR   33h,#08h
		LD   56h,#14h
		LD   57h,#0D6h
		LD   1Ch,#19h
		LD   1Dh,#9Bh
		LD   IRQ,#20h ; set IRQ5
		CALL L1F79 ; sets R58=#29 if R66.1=0, otherwise R58=#31
		OR   58h,#80h
		LD   r0,#40h
		LD   r1,#0Fh
		LDE  r2,@rr0 ; get (400F)
		LD  65h,r2
		CLR  66h
		LD   r1,#57h
		LDE  r2,@rr0 ; get (4057)
		TM   r2,#80h
		JR  Z,r0073 ;+
		OR   66h,#10h
r0073:
		LD  r0,02h
		TM   r0,#20h
		JR  Z,L007D
		OR   66h,#02h    ;+
L007D:
		AND  r0,#05h
		CP  r0,#00h
		JR  NZ,L0088 ;+
		OR   66h,#08h
L0088:
		CP  r0,#01h
		JR  NZ,L0090 
		OR   66h,#01h ;+
L0090:
		CP  r0,#04h
		JR  NZ,L0098 ;+
		OR   66h,#04h 
L0098:
		CP  r0,#05h
		JR  NZ,L00AE ;+
		LD   02h,#0FFh	; P2 ?
		LD   P01M,#9Eh
		LD   P2M,#00h
		LD   P3M,#00h
		LD   TMR,#00h
		NOP
		STOP ; halt the CPU until reset
L00AE:
		LD   P2M,#10h
		TM   65h,#02h
		JR  NZ,L00BE ;+
		CALL L1B29 
		LD   3Bh,#03h
		JR  L00CA 

L00BE:
		CALL L1F2A 
		LD   3Dh,#99h
		CALL L1F06 
		CALL L1FB4 
L00CA:
		LD   16h,#0E1h
		LD   r0,#81h
		LD  5Ch,r0
		LD  5Dh,r0 
		LD  5Eh,r0 
		EI 
		CALL L0769 
r00D9:
		LD   60h,#5Bh
;-------- MAIN LOOP --------
r00DC:
		CP  60h,#60h
		JR  NC,r00D9 
		TM   @60h,#80h
		JR  NZ,r00F5
		LD  r11,@60h ;
		LD  r10,60h
		SUB  r10,#56h
		RL  r11
		CALL L10FC 	; lookup in: r0A, r0B
		CALL @rr12 	; 
r00F5:
		INC  60h
		CALL L15E5
		JR   r00DC

T00FC:
		CALL L15E5
		LD   5Eh,#81h
		CLR  r8
		CLR  r9
		TM   35h,#80h
		JR   Z,L010E
		OR   r8,#01h
L010E:
		AND  35h,#7Fh
T0111:
		LD   r12,#40h
		LD   r13,#5Ch
		LDE  r4,@rr12	; get (405C)
		SWAP r4
		LD  r5,r4
		SRA  r5
		SRA  r5
		XOR  r5,r4
		AND  r5,#03h
		ADD r5,#47h
		LD   r4,@r5
		XOR  r4,4Bh
		TM   r4,#04h
		JR  Z,L0137  ; L0137 
		OR   r9,#01h
		OR   35h,#80h
L0137:
		XOR  r8,r9 
		JR  NZ,L014A 
		TM   35h,#40h
		JR  Z,L0143 
		OR   r8,#01h
L0143:
		XOR  r8,r9 
		JR  Z,L014A 
		XOR  35h,#40h
L014A:
		LD   r8,#20h
		LD   r7,#07h
		LD   r9,#45h
r0150:
		LD   r10,@r9
		LD  @r8,r10 ; (2045..204C?)=(45..4C)
		INC  r8 
		INC  r9 
		DJNZ  r7,r0150 
		AND  r1,#1Fh
		RL  r1
		LD   r10,#04h
		LD  r11,r1
		CALL L10FC  ; lookup
		JP  @rr12
	
; INDEXED ADDRESSING
L0166:
;3  56 36 FA 
		AND  36h,#0FAh
;0169  3  56 39 3F 
		AND  39h,#3Fh
;016C  3  56 1B 8B 
		AND  1Bh,#8Bh
;016F  3  46 1B 80 
		OR   1Bh,#80h
;0172  3  D6 05 5A 
		CALL L055A 
;0175  3  76 5F 80 
		TM   5Fh,#80h
;0178  2  6B 3C    
		JR  Z,L01B6 
;017A  3  76 33 10 
		TM   33h,#10h
;017D  2  6B 08    
		JR  Z,L0187 
;017F  3  D6 02 83 
		CALL L0283 
;0182  2  5C DC    
		LD   r5,#0DCh
;0184  3  8D 17 3B 
		JP  L173B 

L0187:
;2  A0 E2    
		INCW rr2
;0189  2  EB 04    
		JR  NZ,L018F 
;018B  3  46 1B 40 
		OR   1Bh,#40h
;018E  1  AF      
		RET 

L018F:
;2  A0 E2    
		INCW rr2
;0191  2  EB 04    
		JR  NZ,L0197 
;0193  3  46 1B 20 
		OR   1Bh,#20h
;0196  1  AF       
		RET 

L0197:
;2  A0 E2    
		INCW rr2
;0199  2  EB 04    
		JR  NZ,L019F 
;019B  3  46 1B 04 
		OR   01Bh,#04h
;019E  1  AF       
		RET 

L019F:;  2  80 E2    
		DECW rr2
;01A1  2  80 E2    
		DECW rr2
;01A3  2  80 E2    
		DECW rr2
;01A5  3  D6 05 A5 
		CALL L05A5 
;01A8  2  EB 4E    
		JR  NZ,L01F8 
;01AA  1  AF       
		RET 

; INDEXED ADDRESSING
L01AB:
;3  D6 05 75 
		CALL L0575 
;01AE  2  EB 48    
		JR  NZ,L01F8 
;01B0  3  56 1B 7F 
		AND  01Bh,#7Fh
;01B3  3  76 5F 80 
		TM   05Fh,#80h
L01B6:
;3  6D 02 F1 
		JP  Z,L02F1 
;01B9  3  76 33 10 
		TM   33h,#10h
;01BC  3  ED 02 83 
		JP  NZ,L0283 
;01BF  3  D6 05 A5 
		CALL L05A5 
;01C2  3  76 1B 40 
		TM   1Bh,#40h
;01C5  2  6B 12    
		JR  Z,L01D9
;01C7  3  56 E2 F0 
		AND  r2,#0F0h
;01CA  2  EB 2C    
		JR  NZ,L01F8 
;01CC  3  56 E4 0F 
		AND  r4,#0Fh
;01CF  2  EB 27    
		JR  NZ,L01F8
;01D1  2  42 55    
		OR   r5,r5
;01D3  2  EB 23    
		JR  NZ,L01F8
;01D5  3  46 1B 10 
		OR   1Bh,#10h
;01D8  1  AF       
		RET 

L01D9:
;3  76 1B 04 
		TM   1Bh,#04h
;01DC  2  EB 1D    
		JR  NZ,L01FB 
;01DE  3  76 E4 F0 
		TM   r4,#0F0h
;01E1  2  EB 15    
		JR  NZ,L01F8
;01E3  2  42 45    
		OR   r4,r5
;01E5  2  F0 E5    
		SWAP r5
;01E7  2  42 45    
		OR   r4,r5 
;01E9  3  76 E4 0F 
		TM   0E4,#0Fh
;01EC  2  6B 0E    
		JR  Z,r01FC
;01EE  3  76 1B 20 
		TM   01Bh,#20h
;01F1  2  EB 05    
		JR  NZ,L01F8 
;01F3  2  5C 08    
		LD   r5,#08h
;01F5  3  D6 1B 15 
		CALL L1B15
L01F8:
;3  46 36 04 
		OR   036h,#04h
L01FB:
;1  AF       
		RET 

r01FC:
;3  76 1B 60 
		TM   1Bh,#60h
;01FF	2  EB FA    
		JR  NZ,L01FB 	;- ret

; init r0A(18), 0C,0D(4007), 0E,0F(4021)
;  0201  3  D6 05 C4 
		CALL L05C4 
r0204:
;2  82 BC    
		LDE  r11,@rr12
;  0206  2  92 BE    
		LDE  @rr14,r11 ; (4021..4039)=(4007..401F)
;  0208  1  DE       
		INC  r13 
;  0209  1  FE       
		INC  r15
;  020A  2  AA F8    
		DJNZ  r10,r0204 
;  020C  1  AF       
		RET 

; table entry
L020D:
;  3  D6 05 
		CALL	L0575	; ???
;L020F:	; seems illegal entry
;75 
;0210  2  EB E6    
;		TM	r6,@0E6h	; ***	codes 75 EB E6
		JR  NZ,L01F8
;0212  3  76 5F 80 
		TM   5Fh,#80h
L0215:
;0215  2  6B 9F    
		JR  Z,L01B6 
;0217  3  46 36 01 
		OR   36h,#01h
;021A  3  76 33 10 
		TM   33h,#10h
;021D  2  6B 0B    
		JR  Z,L022A
;021F  2  42 22    
		OR   r2,r2
;0221  2  6B D5    
		JR  Z,L01F8
;0223  3  A6 E2 FF 
		CP  r2,#0FFh
;0226  2  6B D0    
		JR  Z,L01F8
;0228  2  8B 59    
		JR  L0283

L022A:
;3  D6 1B 4B 
		CALL L1B4B
;022D  2  EB 05    
		JR  NZ,L0234
;022F  2  42 22    
		OR   r2,r2
;0231  2  EB C5    
		JR  NZ,L01F8
;0233  1  AF       
		RET

L0234:
;2  42 22    
		OR   r2,r2
;0236  2  EB 2D    
		JR  NZ,r0265
;0238  3  A6 E3 FF 
		CP  r3,#0FFh
;023B  2  6B 07    
		JR  Z,L0244
;023D  3  76 1B 10 
		TM   1Bh,#10h
;0240  2  EB B6    
		JR  NZ,L01F8 
;0242  2  8B B7    
		JR  L01FB ; = RET

L0244:
;3  76 1B 04 
		TM   01Bh,#04h
;0247  2  6B 09    
		JR  Z,L0252 
;0249  3  76 65 01 
		TM   65h,#01h
;024C  2  EB 0D    
		JR  NZ,L025B 
;024E  3  46 36 04 
		OR   36h,#04h
;0251  1  AF       
		RET 

L0252:
;3  76 1B 10 
		TM   1Bh,#10h
;0255  2  6B 04    
		JR  Z,L025B 
;0257  3  46 39 40 
		OR   39h,#40h
;025A  1  AF       
		RET 

L025B:
;3  46 39 80 
		OR   39h,#80h
;025E  2  DC 27    
		LD   r13,#27h
;0260  2  AC 12    
		LD   r10,#12h
;0262  3  8D 05 EB 
		JP  L05EB 

r0265:
;1  2E       
		INC  r2
;0266  2  EB 90    
		JR  NZ,L01F8 
;0268  2  6C 40    
		LD   r6,#40h
;026A  2  7C 0B    
		LD   r7,#0Bh
;026C  2  82 26    
		LDE  r2,@rr6 ; get (400B)
;026E  2  7C 57    
		LD   r7,#57h
;0270  2  82 86    
		LDE  r8,@rr6 ; get (4057)
;0272  3  76 E8 08 
		TM   r8,#08h
;0275  2  EB 0C    
		JR  NZ,L0283 
;0277  2  7C 0C    
		LD   r7,#0Ch
;0279  2  82 86    
		LDE  r8,@rr6 ; get (400C)
;027B  3  56 E3 E3 
		AND  r3,#0E3h
;027E  3  56 E8 1C 
		AND  r8,#1Ch
;0281  2  42 38    
		OR   r3,r8
L0283:
;2  6C 40    
		LD   r6,#40h
;0285  2  78 E1    
		LD  r7,r1
;0287  3  06 E7 1A 
		ADD r7,#1Ah
;028A  2  92 26    
		LDE  @rr6,r2 ; (40nk)
;028C  1  7E       
		INC  r7
;028D  2  92 36    
		LDE  @rr6,r3 ; (40nl)
;028F  1  AF       
		RET

; INDEXED ADDRESSING
L0290:
;3  D6 05 5A 
		CALL L055A 
L0293:
;3  ED 01 F8 
		JP  NZ,L01F8 
;0296  3  76 5F 80 
		TM   5Fh,#80h
;0299  3  6D 02 15 
		JP  Z,L0215
;029C  3  A6 E8 01 
		CP  r8,#01h
;029F  3  1D 01 F8 
		JP  LT,L01F8 
;02A2  3  46 36 01 
		OR   036h,#01h

;02A5  3  76 33 10 
		TM   33h,#10h
;02A8  2  6B D9    
		JR  Z,L0283 
;02AA  2  00 E8    
		DEC r8
;02AC  2  EB E5    
		JR  NZ,L0293 
;02AE  2  8B D3    
		JR  L0283 
; table addressing
L02B0:
;  3  76 36 04 
		TM   36h,#04h
;02B3  2  EB 3C    
		JR  NZ,L02F1 
;02B5  3  76 1B 80 
		TM   1Bh,#80h
;02B8  2  EB 37    
		JR  NZ,L02F1 
;02BA  3  A6 3F 02 
		CP  3Fh,#02h
;02BD  2  FB 0A    
		JR  NC,L02C9 
;02BF  3  D6 1B 4B 
		CALL L1B4B 
;02C2  2  6B 2D    
		JR  Z,L02F1 
;02C4  3  76 33 10 
		TM   33h,#10h
;02C7  2  EB 28    
		JR  NZ,L02F1 
L02C9:
;3  D6 05 5A 
		CALL L055A 
;02CC  2  EB 23    
		JR  NZ,L02F1 
;02CE  2  8C 40    
		LD   r8,#40h
;02D0  2  9C 27    
		LD   r9,#27h
; Calculate XOR checksum at nine odd addresses (from 4027)
;02D2  3  D6 05 B7 
		CALL L05B7 
;02D5  2  A2 26    
		CP  r2,r6
;02D7  2  EB 09    
		JR  NZ,L02E2 
;02D9  2  9C 28    
		LD   r9,#28h
; Calculate XOR checksum at nine even addresses (from 4028)
;02DB  3  D6 05 B7 
		CALL L05B7 
;02DE  2  A2 36    
		CP  r3,r6 ; 
;02E0  2  6B 1C    
		JR  Z,L02FE ; checksum is OK

L02E2:
;3  76 1B E0 
		TM   1Bh,#0E0h
;02E5  2  EB 0A    
		JR  NZ,L02F1 
;02E7  3  76 36 01 
		TM   36h,#01h
;02EA  2  EB 05    
		JR  NZ,L02F1 
;02EC  2  5C 04    
		LD   r5,#04h
;02EE  3  D6 1B 15 
		CALL L1B15 
L02F1:
;3  56 36 FE 
		AND  36h,#0FEh
;02F4  3  46 36 04 
		OR   36h,#04h
;02F7  3  56 39 3F 
		AND  39h,#3Fh
;02FA  3  56 1B 9B 
		AND  1Bh,#9Bh
;02FD  1  AF       
		RET 

L02FE:
;3  76 33 10 
		TM   33h,#10h
;0301  2  EB 4E    
		JR  NZ,L0351 
;0303  3  76 39 40 
		TM   39h,#40h
;0306  2  6B 05    
		JR  Z,L030D 
;0308  3  D6 06 B5 
		CALL L06B5 
;030B  2  8B E4    
		JR  L02F1 

L030D:
;  3  76 1B 10 
		TM   1Bh,#10h
;0310  2  EB DF    
		JR  NZ,L02F1 
;0312  3  76 39 80 
		TM   39h,#80h
;;0315  2  6B 05    
		JR  Z,L031C 
;0317  3  D6 08 E1 
		CALL L08E1
;031A  2  8B D5    
		JR  L02F1

L031C:
;3  D6 1B 4B 
		CALL L1B4B
;031F  2  EB 2D    
		JR  NZ,L034E
;0321  2  AC 0E    
		LD   r10,#0Eh
;0323  2  CC 40    
		LD   r12,#40h
;0325  2  DC 11    
		LD   r13,#11h
;0327  2  EC 40    
		LD   r14,#40h
;0329  2  FC 2B    
		LD   r15,#2Bh

; compare array @rr0C with @rr0D with increment
; in: r0A - number of attempts
;032B  3  D6 05 D8 
		CALL L05D8 
;032E  2  EB C1    
		JR  NZ,L02F1 	; arrays are not equal
;0330  3  D6 05 C4 
		CALL L05C4 
;0333  2  FC 27    
		LD   r15,#27h
;0335  2  AC 04    
		LD   r10,#04h
;0337  3  D6 05 CF 
		CALL L05CF 
;033A  3  D6 1B 7E 
		CALL L1B7E 
;033D  3  D6 05 E7 
		CALL L05E7 
;0340  3  D6 03 FD 
		CALL L03FD 
;0343  3  56 39 F7 
		AND  39h,#0F7h
;0346  3  46 36 80 
		OR   36h,#80h
;0349  3  46 1B 08 
		OR   1Bh,#08h
L034C:
;2  8B A3    
		JR  L02F1 

L034E:
;3  46 39 08 
		OR   39h,#08h
L0351:
;3  D6 04 07 
		CALL L0407 
; init r0A(18), 0C,0D(4007), 0E,0F(4021)
;0354  3  D6 05 C4 
		CALL L05C4 
; compare @rr0C with @rr0D with increment
; in: r0A - number of attempts
;0357  3  D6 05 D8 
		CALL L05D8 
;035A  2  6B 2C    
		JR  Z,L0388 
; arrays are not equal
;035C  3  46 36 80 
		OR   36h,#80h
;035F  3  46 1B 08 
		OR   1Bh,#08h
;0362  2  6C 40    
		LD   r6,#40h
;0364  2  7C 2B    
		LD   r7,#2Bh
;0366  2  82 26    
		LDE  r2,@rr6 ; get (402B)
;0368  1  7E       
		INC  r7
;0369  2  82 36    
		LDE  r3,@rr6  ; get (402C)		; P3?
;036B  2  7C 11    
		LD   r7,#11h
;036D  3  D6 05 A9 
		CALL L05A9 
;0370  2  6B 08    
		JR  Z,L037A 
;0372  3  D6 1E 7F 
		CALL L1E7F 
;0375  2  FC 2B    
		LD   r15,#2Bh
;0377  3  D6 05 CF 
		CALL L05CF
; init r0A(18), 0C,0D(4007), 0E,0F(4021)
L037A:
;3  D6 05 C4 
		CALL L05C4 
;037D  3  D6 05 CF 
		CALL L05CF 
;0380  3  76 30 20 
		TM   30h,#20h
;0383  2  6B 03    
		JR  Z,L0388 
;0385  3  D6 1F 06 
		CALL L1F06 
L0388:
;3  76 33 10 
		TM   33h,#10h
;038B  2  6B BF    
		JR  Z,L034C 
;038D  3  D6 05 E7 
		CALL L05E7 
;0390  3  D6 04 00 
		CALL L0400 
;0393  3  D6 1E 7F 
		CALL L1E7F 
;0396  2  FC 2B    
		LD   r15,#2Bh
;0398  3  D6 05 CF 
		CALL L05CF 
;039B  3  D6 1B 7E 
		CALL L1B7E 
;039E  3  56 33 E7 
		AND  33h,#0E7h
;03A1  3  E6 61 02 
		LD   61h,#02h
;03A4  3  D6 04 1D 
		CALL L041D 
;03A7  3  D6 1A DF 
		CALL L1ADF 
;03AA  3  46 39 10 
		OR   39h,#10h
L03AD:
;3  8D 02 F1 
		JP  L02F1 

; table addressing
L03B0:
;  3  D6 05 82 
		CALL L0582 
;03B3  2  6C 40    
		LD   r6,#40h
;03B5  2  7C 57    
		LD   r7,#57h
;03B7  2  82 56    
		LDE  r5,@rr6 
;03B9  3  76 E5 08 
		TM   r5,#08h
;03BC  2  EB 03    
		JR  NZ,L03C1 
;03BE  3  56 E3 E3 
		AND  r3,#0E3h
L03C1:
;2  7C 0C    
		LD   r7,#0Ch
;03C3  2  82 56    
		LDE  r5,@rr6
;03C5  2  52 23    
		AND  r2,r3
;03C7  2  60 E3    
		COM  r3
;03C9  2  52 53    
		AND  r5,r3
;03CB  2  42 25    
		OR   r2,r5 
;03CD  2  92 26    
		LDE  @rr6,r2 ;
L03CF:
;2  8B DC    
		JR  L03AD 

; table addressing
L03D1:
;  3  D6 05 82 
		CALL L0582 
;03D4  3  A6 E2 FF 
		CP  r2,#0FFh 
;03D7  2  EB 0E    
		JR  NZ,L03E7
;03D9  2  A2 23    
		CP  r2,r3
;03DB  2  EB 0A    
		JR  NZ,L03E7 
;03DD  3  76 30 20 
		TM   30h,#20h
;03E0  2  6B 05    
		JR  Z,L03E7 
;03E2  3  D6 1F 06 
		CALL L1F06 
;03E5  2  8B 14    
		JR  L03FB 

L03E7:
;2  6C 40    
		LD   r6,#40h
;03E9  2  7C 0B    
		LD   r7,#0Bh
;03EB  2  82 56    
		LDE  r5,@rr6 
;03ED  2  A2 52    
		CP  r5,r2
;03EF  2  EB 0A    
		JR  NZ,L03FB 
;03F1  2  A2 23    
		CP  r2,r3 
;03F3  2  6B 0E    
		JR  Z,L0403
;03F5  2  6C 40    
		LD   r6,#40h
;03F7  2  7C 0B    
		LD   r7,#0Bh
;03F9  2  92 36    
		LDE  @rr6,r3 ;
L03FB:
;2  8B D2    
		JR  L03CF 

L03FD:
;2  1C BF    
		LD   r1,#0BFh
;03FF  3  0D JP
		DB	0Dh

; entry point ???
L0400:
;0400 1C FF
		DB	1Ch
		DB	0FFh
;0402  3  0D JP
		DB	0Dh
L0403:
;1C 14 
		LD r1,#14h
;0405  2  8B 0A    
		JR  L0411 
L0407:
;2  1C 3C    
		LD   r1,#3Ch
;0409  3  76 36 01 
		TM   36h,#01h
;040C  2  6B 03    
		JR  Z,L0411 
;040E  3  46 E1 03 
		OR   r1,#03h
L0411:
;2  60 E1    
		COM  r1
;0413  2  6C 40    
		LD   r6,#40h
;0415  2  7C 01    
		LD   r7,#01h
;0417  2  82 06    
		LDE  r0,@rr6
;0419  2  52 01    
		AND  r0,r1
;041B  2  92 06    
		LDE  @rr6,r0 ;
L041D:
;2  2C 4F    
		LD   r2,#4Fh
;041F  2  3C 69    
		LD   r3,#69h
;0421  2  4C 40    
		LD   r4,#40h
;0423  2  5C AF    
		LD   r5,#0AFh
;0425  2  92 24    
		LDE  @rr4,r2 ;
;0427  1  5E       
		INC  r5
;0428  2  92 34    
		LDE  @rr4,r3 ;
L042A:
;2  8B CF    
		JR  L03FB 

; table entry
L042C:
;3  D6 05 82 
		CALL L0582 
;042F  2  42 33    
		OR   r3,r3 
;0431  2  EB C8    
		JR  NZ,L03FB 
;0433  2  6C 40    
		LD   r6,#40h
;0435  2  7C 07    
		LD   r7,#07h
;0437  2  82 56    
		LDE  r5,@rr6 
;0439  2  A2 52    
		CP  r5,r2
;043B  2  EB BE    
		JR  NZ,L03FB
;043D  2  5C 02    
		LD   r5,#02h
;043F  2  8B 1F    
		JR  L0460 

; table entry
L0441:
;2  42 23    
		OR   r2,r3
;0443  2  EB E5    
		JR  NZ,L042A
;0445  3  76 36 04 
		TM   36h,#04h
;0448  2  EB E0    
		JR  NZ,L042A 
;044A  3  76 33 10 
		TM   33h,#10h
;044D  2  EB DB    
		JR  NZ,L042A 
;044F  3  76 1B 40 
		TM   1Bh,#40h
;0452  2  EB D6    
		JR  NZ,L042A 
;0454  3  D6 05 5A 
		CALL L055A
;0457  2  EB D1    
		JR  NZ,L042A 
;0459  3  A6 E8 1A 
		CP  r8,#1Ah
;045C  2  EB CC    
		JR  NZ,L042A 
;045E  2  5C 01    
		LD   r5,#01h
L0460:
;3  D6 1B 15 
		CALL L1B15 
;0463  2  8B C5    
		JR  L042A 

; table addressing
L0465:
;  2  9C C0    
		LD   r9,#0C0h
;0467  3  0D 9C 80 
		DB	0Dh
L0468:
		DB	9Ch,80h
;046A  3  0D 
		DB	0Dh
L046B:
; 9C 40 
		DB	9Ch,40h
;046D  3  0D 
		DB	0Dh
L046E:
;9C 00 
		DB	9Ch,00h
;0470  2  6C 40    
		LD   r6,#40h
;0472  2  7C 0F    
		LD   r7,#0Fh
;0474  2  82 86    
		LDE  r8,@rr6
;0476  2  B2 89    
		XOR  r8,r9
;0478  3  76 E8 C0 
		TM   r8,#0C0h
;047B  2  6B 01    
		JR  Z,L047E 
;047D  1  AF       
		RET 

L047E:
;3  D6 05 82 
		CALL L0582 
;0481  3  A6 E2 F0 
		CP  r2,#0F0h
;0484  2  6B 10    
		JR  Z,L0496 
;0486  2  42 22    
		OR   r2,r2 
;0488  2  EB 76    
		JR  NZ,L0500 
;048A  2  6C 40    
		LD   r6,#40h
;048C  2  7C 57    
		LD   r7,#57h
;048E  2  92 36    
		LDE  @rr6,r3 ;
;0490  3  76 E3 04 
		TM   r3,#04h
;0493  3  6D 05 57 
		JP  Z,L0557 
L0496:
;3  D6 1B 4B 
		CALL L1B4B 
;0499  3  6D 05 57 
		JP  Z,L0557 
;049C  3  76 39 10 
		TM   39h,#10h
;049F  2  EB 0F    
		JR  NZ,L04B0 
;04A1  3  D6 1B 42 
		CALL L1B42 
;04A4  3  76 E5 40 
		TM   r5,#40h 
;04A7  3  6D 05 57 
		JP  Z,L0557 
;04AA  3  76 39 08 
		TM   39h,#08h 
;04AD  3  6D 05 57 
		JP  Z,L0557 
L04B0:
;2  42 22    
		OR   r2,r2 
;04B2  2  6B 26    
		JR  Z,L04DA 
;04B4  2  4C 40    
		LD   r4,#40h
;04B6  2  5C 58    
		LD   r5,#58h
;04B8  2  6C 57    
		LD   r6,#57h
L04BA:
;2  82 74    
		LDE  r7,@rr4
;04BC  1  5E       
		INC  r5 
;04BD  2  42 77    
		OR   r7,r7
;04BF  2  6B 02    
		JR  Z,L04C3
;04C1  2  00 E3    
		DEC r3
L04C3:
;2  6A F5    
		DJNZ  r6,L04BA 
;04C5  2  4C 40    
		LD   r4,#40h
;04C7  2  5C F6    
		LD   r5,#0F6h
;04C9  2  6C 09    
		LD   r6,#09h
L04CB:
;2  82 74    
		LDE  r7,@rr4 
;04CD  1  5E       
		INC  r5 
;04CE  2  42 77    
		OR   r7,r7 
;04D0  2  6B 02    
		JR  Z,L04D4 
;04D2  2  00 E3    
		DEC r3
L04D4:
;2  6A F5    
		DJNZ  r6,L04CB 
;04D6  2  42 33    
		OR   r3,r3 
;04D8  2  EB 7D    
		JR  NZ,L0557 
L04DA:
;3  D6 04 00 
		CALL L0400 
;04DD  3  76 3A 01 
		TM   03Ah,#01h
;04E0  2  6B 03    
		JR  Z,L04E5 
;04E2  3  D6 1F 2A 
		CALL L1F2A 
L04E5:
;  3  D6 1E 56 
		CALL L1E56 
;04E8  3  46 33 08 
		OR   33h,#08h
;04EB  2  BC 30    
		LD   r11,#30h
;04ED  3  D6 23 D0 
		CALL L23D0 
;04F0  2  6C 40    
		LD   r6,#40h
;04F2  2  7C 5B    
		LD   r7,#5Bh
;04F4  2  82 06    
		LDE  r0,@rr6 
;04F6  2  42 00    
		OR   r0,r0 
;04F8  2  6B 5D    
		JR  Z,L0557 
;04FA  2  7C 0B    
		LD   r7,#0Bh
;04FC  2  92 06    
		LDE  @rr6,r0 ;
;04FE  2  8B 57    
		JR  L0557 

L0500:
;3  A6 E2 80 
		CP  r2,#80h
;0503  2  7B 13    
		JR  C,L0518 
;0505  3  A6 E2 89 
		CP  r2,#89h
;0508  2  FB 0E    
		JR  NC,L0518
;050A  3  56 E2 7F 
		AND  r2,#7Fh
;050D  2  6C 40    
		LD   r6,#40h
;050F  2  7C F6    
		LD   r7,#0F6h
;0511  2  02 72    
		ADD  r7,r2
;0513  2  92 36    
		LDE  @rr6,r3 ;
;0515  3  8D 02 F1 
		JP  L02F1

L0518:
;2  6C 40    
		LD   r6,#40h
;051A  2  7C 57    
		LD   r7,#57h
;051C  3  A6 E2 58 
		CP  r2,#58h
;051F  2  FB 36    
		JR  NC,L0557 
;0521  2  82 56    
		LDE  r5,@rr6
;0523  3  76 E5 01 
		TM   r5,#01h
;0526  2  6B 2F    
		JR  Z,L0557 
;0528  2  02 72    
		ADD  r7,r2
;052A  2  82 96    
		LDE  r9,@rr6 
;052C  2  92 36    
		LDE  @rr6,r3 ;
;052E  2  48 E2    
		LD  r4,r2
;0530  3  26 E4 05 
		SUB  r4,#05h
;0533  2  18 3D    
		LD  r1,03Dh
;0535  3  D6 19 FE 
		CALL L19FE 
;0538  2  A2 14    
		CP  r1,r4 
;053A  2  EB 1B    
		JR  NZ,L0557 
;053C  2  A2 93    
		CP  r9,r3 
;053E  2  6B 17    
		JR  Z,L0557 
;0540  3  D6 1B 42 
		CALL L1B42 
;0543  3  76 E5 40 
		TM   r5,#40h
;0546  2  EB 0F    
		JR  NZ,L0557 
;0548  2  EC 40    
		LD   r14,#40h
;054A  2  FC 57    
		LD   r15,#57h
;054C  2  82 DE    
		LDE  r13,@rr14 
;054E  3  76 ED 20 
		TM   r13,#20h
;0551  3  6D 02 F1 
		JP  Z,L02F1 
;0554  3  D6 1F 06 
		CALL L1F06 
L0557:
;3  8D 02 F1 
		JP  L02F1 

L055A:
;2  88 E1    
		LD  r8,r1
;055C  3  06 E1 07 
		ADD r1,#07h
;055F  2  E0 E8    
		RR   r8
;0561  2  78 3F    
		LD  r7,03Fh
;0563  2  89 3F    
		LD  03Fh,r8
;0565  2  22 87    
		SUB  r8,r7 
;0567  2  20 34    
		INC  034h
;0569  3  56 34 1F 
		AND  34h,#1Fh
;056C  3  56 E0 1F 
		AND  r0,#1Fh
;056F  3  A4 34 E0 
		CP  r0,34h
;0572  2  09 34    
		LD  34h,r0
;0574  1  AF       
		RET

L0575:
;3  76 36 04 
		TM   36h,#04h
;0578  2  EB 07    
		JR  NZ,L0581 
;057A  3  D6 05 5A 
		CALL L055A 
;057D  2  EB 02    
		JR  NZ,L0581 
;057F  2  00 E8    
		DEC r8
L0581:
;1  AF       
		RET 

L0582:
;3  D6 05 5A 
		CALL L055A 
;0585  2  EB 04    
		JR  NZ,L058B 
;0587  2  42 88    
		OR   r8,r8 
;0589  2  6B 0A    
		JR  Z,L0595 
L058B:
;2  29 59    
		LD  59h,r2 
;058D  2  39 5A    
		LD  5Ah,r3 
;058F  2  50 E7    
		POP  r7
;0591  2  50 E7    
		POP  r7
;0593  2  8B C2    
		JR  L0557 

L0595:
;3  A4 E2 59 
		CP  59h,r2
;0598  2  EB F1    
		JR  NZ,L058B
;059A  3  A4 E3 5A 
		CP  5Ah,r3
;059D  2  EB EC    
		JR  NZ,L058B 
;059F  3  76 33 10 
		TM   33h,#10h
;05A2  2  EB E7    
		JR  NZ,L058B
;05A4  1  AF       
		RET

L05A5:
;2  6C 40    
		LD   r6,#40h
;05A7  2  78 E1    
		LD  r7,r1
L05A9:
;2  82 46    
		LDE  r4,@rr6 ;  get (40nk)
;05AB  2  B2 42    
		XOR  r4,r2 
;05AD  1  7E       
		INC  r7 
;05AE  2  82 56    
		LDE  r5,@rr6  ; get (40nl)
;05B0  2  B2 53    
		XOR  r5,r3 
;05B2  2  08 E4    
		LD  r0,r4
;05B4  2  42 05    
		OR   r0,r5 
;05B6  1  AF       
		RET 

; Calculate XOR checksum
; calculated only nine bytes at EVEN addresses
; in: r8, r9 - src address
; out: r6 - XOR checksum

L05B7:
;2  B0 E6    
		CLR  r6
;  05B9  2  7C 09    
		LD   r7,#09h
r05BB:
;2  82 48    
		LDE  r4,@rr8
;  05BD  1  9E       
		INC  r9
;  05BE  1  9E       
		INC  r9
;  05BF  2  B2 64    
		XOR  r6,r4
;  05C1  2  7A F8    
		DJNZ  r7,r05BB
;  05C3  1  AF       
		RET

; init r0A(18), 0C,0D(4007), 0E,0F(4021)
L05C4:
;2  AC 18    
		LD   r10,#18h
;  05C6  2  CC 40    
		LD   r12,#40h
;  05C8  2  DC 07    
		LD   r13,#07h
;  05CA  2  E8 EC    
		LD  r14,r12	 ; =40 ?
;  05CC  2  FC 21    
		LD   r15,#21h
;  05CE  1  AF       
		RET

L05CF:
;2  82 BE    
		LDE  r11,@rr14
;05D1  2  92 BC    
		LDE  @rr12,r11 ;
;05D3  1  DE       
		INC  r13
;05D4  1  FE       
		INC  r15
;05D5  2  AA F8    
		DJNZ  r10,L05CF
;05D7  1  AF       
		RET

; compare array @rr0C with @rr0D
; in: r0A - number of attempts
; out: r0A!=0 if not equal
;      r0A=0 if equal, zero flag is set
L05D8:
;2  82 BC    
		LDE  r11,@rr12
;  05DA  2  82 9E    
		LDE  r9,@rr14
;  05DC  2  A2 9B    
		CP  r9,r11 
;  05DE  2  EB 04    
		JR  NZ,L05E4 
;  05E0  1  DE       
		INC  r13
;  05E1  1  FE       
		INC  r15
;  05E2  2  AA F4    
		DJNZ  r10,L05D8 
L05E4:
;2  42 AA    
		OR   r10,r10		; zero check
;  05E6  1  AF       
		RET

L05E7:
;2  AC C4    
		LD   r10,#0C4h
;05E9  2  DC 3B    
		LD   r13,#3Bh
L05EB:
;2  CC 40    
		LD   r12,#40h
;05ED  2  EC 00    
		LD   r14,#00h
L05EF:
;2  92 EC    
		LDE  @rr12,r14 ;
;05F1  1  DE       
		INC  r13
;05F2  2  AA FB    
		DJNZ  r10,L05EF
;05F4  1  AF       
		RET

; table addressing
L05F5:
;05F5  3  76 65 04 
		TM   65h,#04h
;05F8  2  6B 3D    
		JR  Z,L0637		; RET
;05FA  3  D6 05 82 
		CALL L0582 
;05FD  3  A6 E2 FF 
		CP  r2,#0FFh
;0600  2  EB 35    
		JR  NZ,L0637 	; RET
;0602  3  D6 06 38 
		CALL L0638
;0605  3  76 65 01 
		TM   65h,#01h
;0608  2  6B 05    
		JR  Z,L060F
;060A  3  D6 0A E7 
		CALL L0AE7
;060D  2  8B 25    
		JR  L0634
L060F:
;2  70 E2    
		PUSH r2
;0611  2  70 E3    
		PUSH r3
;0613  3  D6 0B 06 
		CALL L0B06
;0616  2  50 E3    
		POP  r3
;0618  2  50 E2    
		POP  0E2
;061A  2  6B 1B    
		JR  Z,L0637 	; RET
;061C  2  00 EB    
		DEC r11
;061E  2  92 3A    
		LDE  @rr10,r3 ;
;0620  2  00 EB    
		DEC r11
;0622  2  92 2A    
		LDE  @rr10,r2 ;
;0624  3  26 EB C9 
		SUB  r11,#0C9h
;0627  3  A6 EB 28 
		CP  r11,#28h
;062A  2  7B 02    
		JR  C,L062E
;062C  2  B0 EB    
		CLR  r11
L062E:
;2  C8 EB    
		LD  r12,r11
;630  2  BC CA    
		LD   r11,#0CAh
;0632  2  92 CA    
		LDE  @rr10,r12 ;
L0634:
;3  D6 0B 72 
		CALL L0B72
L0637:
;1  AF       
		RET

L0638:
;3  46 E3 C0 
		OR   r3,#0C0h
;063B  2  70 E3    
		PUSH r3
;063D  2  4C 40    
		LD   r4,#40h
;063F  2  5C F5    
		LD   r5,#0F5h
;0641  2  82 14    
		LDE  r1,@rr4
;0643  3  D6 19 FE 
		CALL L19FE
;0646  2  38 E1    
		LD  r3,r1		;
;0648  2  50 E2    
		POP  r2
;064A  3  66 3A 21 
		TCM  3Ah,#21h
;064D  2  EB 03    
		JR  NZ,L0652 
;064F  3  46 E3 80 
		OR   r3,#80h
L0652:
;  1  AF       
		RET

; table addressing
L0653:
;l3  D6 15 E5 
		CALL L15E5 
;0656  3  66 FE C0 
		TCM  SPH,#0C0h
;0659  2  EB 08    
		JR  NZ,L0663 
;065B  3  56 33 7F 
		AND  33h,#7Fh
;065E  3  56 39 FB 
		AND  39h,#0FBh
;0661  2  8B 28    
		JR  L068B 

L0663:
;3  76 FE C0 
		TM   SPH,#0C0h
;0666  2  EB 0D    
		JR  NZ,L0675 
;0668  3  76 33 80 
		TM   33h,#80h
;066B  2  EB 1E    
		JR  NZ,L068B 
;066D  3  46 39 04 
		OR   39h,#04h
;0670  3  E6 54 18 
		LD   54h,#18h
;0673  2  8B 10    
		JR  L0685 

L0675:
;3  76 39 04 
		TM   39h,#04h
;0678  2  EB 11    
		JR  NZ,L068B 
;067A  3  E6 54 1A 
		LD   54h,#1Ah
;067D  3  76 FE 80 
		TM   SPH,#80h
;0680  2  6B 03    
		JR  Z,L0685 
;0682  3  E6 54 19 
		LD   54h,#19h
L0685:
;  3  46 33 80 
		OR   33h,#80h
;0688  3  D6 20 AE 
		CALL L20AE
L068B:
;2  2C 14    
		LD   r2,#14h
;068D  2  3C 07    
		LD   r3,#07h
L068F:
;3  A7 E2 00 
		CP  @r2,#00h
;0692  2  6B 1A    
		JR  Z,L06AE 
;0694  2  01 E2    
		DEC @r2
;0696  2  EB 16    
		JR  NZ,L06AE 
;0698  2  70 E2    
		PUSH r2
;069A  2  70 E3    
		PUSH r3
;069C  2  AC 01    
		LD   r10,#01h
;069E  2  B8 E2    
		LD  r11,r2
;06A0  3  26 EB 14 
		SUB  r11,#14h
;06A3  2  90 EB    
		RL  r11
;06A5  3  D6 10 FC 
		CALL L10FC  ; lookup
;06A8     D4 EC    
		CALL @rr12
;06AA     50 E3    
		POP  r3
;06AC     50 E2    
		POP r2
L06AE:
;2E       
		INC r2
;06AF  2  3A DE    
		DJNZ  r3,L068F 
;06B1  3  E6 5D 81 
		LD   5Dh,#81h
;06B4  1  AF       
		RET

L06B5:
;2  6C 40    
		LD   r6,#40h
;06B7  2  9C 04    
		LD   r9,#04h
;06B9  2  AC 04    
		LD   r10,#04h
;06BB  2  1C 09    
		LD   r1,#09h
;06BD  2  7C 29    
		LD   r7,#29h
;06BF  3  D6 08 B7 
		CALL L08B7
;06C2  2  EB 5D    
		JR  NZ,L0721		; RET
;06C4  2  7C 2A    
		LD   r7,#2Ah
;06C6  2  82 96    
		LDE  r9,@rr6
;06C8  3  56 E9 1F 
		AND  r9,#1Fh
;06CB  3  26 E9 04 
		SUB  r9,#04h
;06CE  2  5B 51    
		JR  MI,L0721		; RET
;06D0  2  6B 13    
		JR  Z,L06E5 
;06D2  3  A6 E9 10 
		CP  r9,#10h
;06D5  2  BB 4A    
		JR  UGT,L0721		; RET
;06D7  2  60 E9    
		COM  r9
;06D9  1  9E       
		INC  r9
;06DA  2  AC 10    
		LD   r10,#10h
;06DC  2  1C 07    
		LD   r1,#07h
;06DE  2  7C 27    
		LD   r7,#27h
;06E0  3  D6 08 B7 
		CALL L08B7
;06E3  2  EB 3C    
		JR  NZ,L0721		; RET
L06E5:
;2  7C 2A    
		LD   r7,#2Ah
;06E7  2  82 06    
		LDE  r0,@rr6
;06E9  3  56 E0 E0 
		AND  r0,#0E0h
;06EC  3  A6 E0 40 
		CP  r0,#40h
;06EF  2  6B 08    
		JR  Z,L06F9 
;06F1  3  A6 E0 A0 
		CP  r0,#0A0h
;06F4  2  6B 03    
		JR  Z,L06F9 
;06F6  2  7B 2A    
		JR  C,L0722 
;06F8  1  AF       
		RET 

L06F9:
;2  CC 40    
		LD   r12,#40h
;06FB  2  DC CB    
		LD   r13,#0CBh
;06FD  2  8C 14    
		LD   r8,#14h
L06FF:
;2  7C 29    
		LD   r7,#29h
;0701  2  82 96    
		LDE  r9,@rr6
;0703  3  56 E9 0F 
		AND  r9,#0Fh
;0706  2  EB 02    
		JR  NZ,L070A 
;0708  2  9C 10    
		LD   r9,#10h
L070A:
;2  82 2C    
		LDE  r2,@rr12 
;070C  1  DE       
		INC  r13
;070D  2  82 3C    
		LDE  r3,@rr12		; P3 ???
;070F  1  DE       
		INC  r13
;0710  2  48 E2    
		LD  r4,r2
;0712  2  42 43    
		OR   r4,r3		; ???
;0714  2  6B 09    
		JR  Z,L071F
;0716  2  1C 2B    
		LD   r1,#2Bh
;0718  2  AC 10    
		LD   r10,#10h
;071A  3  D6 08 BC 
		CALL L08BC
;071D  2  6B 03    
		JR  Z,L0722
L071F:
;2  8A DE    
		DJNZ  r8,L06FF 
L0721:
;1  AF       
		RET

L0722:
;2  7C 2A    
		LD   r7,#2Ah
;0724  2  82 B6    
		LDE  r11,@rr6
;0726  3  56 EB E0 
		AND  r11,#0E0h
;0729  2  F0 EB    
		SWAP r11
;072B  2  AC 0D    
		LD   r10,#0Dh
;072D  3  D6 10 FC 
		CALL L10FC  ; lookup
;0730  2  30 EC    
		JP  @rr12

; table addressing
L0732:
;  3  D6 0A D5
		CALL L0AD5 
;0735  2  6B EA    
		JR  Z,L0721			; RET
L0737:
;  3  76 65 01 
		TM   65h,#01h
;073A  2  EB 1D    
		JR  NZ,L0759 
L073C:
;2  7C C7    
		LD   r7,#0C7h
;073E  2  82 26    
		LDE  r2,@rr6
;0740  1  7E       
		INC  r7
;0741  2  82 36    
		LDE  r3,@rr6		; r3 ???
;0743  2  1C 03    
		LD   r1,#03h
L0745:
;2  C0 E2    
		RRC  r2
;0747  2  C0 E3    
		RRC  r3
;0749  2  1A FA    
		DJNZ  r1,L0745 
;074B  3  56 E3 7F 
		AND  r3,#7Fh
;074E  2  7C 37    
		LD   r7,#37h
;0750  2  82 26    
		LDE  r2,@rr6
;0752  3  56 E2 7F 
		AND  r2,#7Fh
;0755  2  A2 32    
		CP  r3,r2		; r3 ???
;0757  2  7B C8    
		JR  C,L0721		; RET
L0759:
;2  7C F4    
		LD   r7,#0F4h
;075B  2  82 36    
		LDE  r3,@rr6	; r3 ??
;075D  3  76 E3 40 
		TM   r3,#40h
;0760  2  6B BF    
		JR  Z,L0721		; RET
;0762  2  2C 28    
		LD   r2,#28h
;0764  3  E6 F5 19 
		LD   PRE0,#19h
;0767  2  8B 0C    
		JR  r0775 

L0769:
;2  6C 40    
		LD   r6,#40h
;076B  3  E6 F5 09 
		LD   PRE0,#09h

;076E  2  8B 03    
		JR  r0773 

; table addressing
L0770:
;  3  E6 F5 19 
		LD   PRE0,#19h
r0773:
;2  2C 00    
		LD   r2,#00h
r0775:
;1  8F       
		DI 
;0776  3  56 FB EE 
		AND  IMR,#0EEh ; disable IRQ0 and IRQ4
;0779  1  9F       
		EI 
;077A  3  56 FA EE 
		AND  IRQ,#0EEh ; reset IRQ4, IRQ0
;077D  1  FF       
		NOP 
;077E  1  FF       
		NOP 
;077F  3  E6 F4 01 
		LD   T0,#01h
;0782  3  46 F1 03 
		OR   TMR,#03h
;0785  3  E6 F7 41 
		LD   P3M,#41h
;0788  2  7C 39    
		LD   r7,#39h   ; (4039)=00 or 28
;078A  2  92 26    
		LDE  @rr6,r2 ;
;078C  2  2C 00    
		LD   r2,#00h
;078E  2  7C 22    
		LD   r7,#22h   ;
;0790  2  92 26    
		LDE  @rr6,r2 ; (4022)=00
;0792  1  7E       
		INC  r7
;0793  2  92 26    
		LDE  @rr6,r2 ; (4023)=00
;0795  2  2C A5    
		LD   r2,#0A5h
;0797  1  7E       
		INC  r7
;0798  2  92 26    
		LDE  @rr6,r2 ; (4024)=A5
;079A  2  2C 5A    
		LD   r2,#5Ah
;079C  1  7E       
		INC  r7
;079D  2  92 26    
		LDE  @rr6,r2 ; (4025)=5A
;079F  2  2C 02    
		LD   r2,#2
;07A1  1  7E       
		INC  r7
;07A2  2  92 26    
		LDE  @rr6,r2 ; (4026)=02
;07A4  2  7C 3A    
		LD   r7,#3Ah
;07A6  2  2C 22    
		LD   r2,#22h
;07A8  2  92 26    
		LDE  @rr6,r2 ; (403A)=22
;07AA  3  E6 5F 01 
		LD   5Fh,#01h
;07AD  3  E6 5B 81 
		LD   05Bh,#81h
;07B0  3  E6 15 0A 
		LD   15h,#0Ah
;07B3  2  B0 17    
		CLR  17h
;07B5  1  AF       
		RET 

; table addressing
L07B6:
;  2  7C 2E    
		LD   r7,#2Eh
;07B8  2  82 26    
		LDE  r2,@rr6
;07BA  3  76 E2 80 
		TM   r2,#80h
;07BD  2  6B 16    
		JR  Z,L07D5
;07BF  2  7C F4    
		LD   r7,#0F4h
;07C1  2  82 36    
		LDE  r3,@rr6		; r3 ???
;07C3  3  76 E3 04 
		TM   r3,#04h
;07C6  2  EB 19    
		JR  NZ,L07E1
;07C8  3  46 E3 04 
		OR   r3,#04h
;07CB  2  92 36    
		LDE  @rr6,r3 ;
;07CD  3  D6 07 D5 
		CALL L07D5
;07D0  2  5C 80    
		LD   r5,#80h
;07D2  3  8D 1B 15 
		JP  L1B15

L07D5:
;3  D6 0B 72 
		CALL L0B72 
;07D8  2  7C C7    
		LD   r7,#0C7h
;07DA  2  82 36    
		LDE  r3,@rr6		; ???
;07DC  3  46 E3 80 
		OR   r3,#80h
;07DF  2  92 36    
		LDE  @rr6,r3 ;
L07E1:
;1  AF       
		RET

; INDEXED TABLE ADDRESSING
T07E2:
;3  56 FA EF 
		AND  IRQ,#0EFh ; reset IRQ4
;07E5  2  B0 F0    
		CLR  0F0h ; SIO
;07E7  3  E6 5F 02 
		LD   5Fh,#02h ; set next address from table
;07EA  1  AF       
		RET

; INDEXED TABLE ADDRESSING
T07EB:
;3  76 FA 10 
		TM   IRQ,#10h ; check for IRQ4
;07EE  2  EB 01    
		JR  NZ,r07F1
;07F0  1  AF       
		RET

r07F1:
;3  E6 15 0A 
		LD   15h,#0Ah
;07F4  2  6C 40    
		LD   r6,#40h
;07F6  2  7C 3A    
		LD   r7,#3Ah
;07F8  2  82 16    
		LDE  r1,@rr6
;07FA  3  A6 E1 3A 
		CP  r1,#3Ah
;07FD  2  EB 31    
		JR  NZ,L0830
;07FF  2  1C 06    
		LD   r1,#06h
;0801  2  92 16    
		LDE  @rr6,r1 ;
;0803  3  E6 5F 03 
		LD   5Fh,#03h ; set next address from table
;0806  1  AF       
		RET

; INDEXED TABLE ADDRESSING
T0807:
;3  76 FA 10 
		TM   IRQ,#10h ; check for IRQ4
;080A  2  EB 01    
		JR  NZ,r080D 
;080C  1  AF       
		RET

r080D:
;3  E6 15 0A 
		LD   15h,#0Ah
;0810  2  6C 40    
		LD   r6,#40h
;0812  2  7C 3A    
		LD   r7,#3Ah
;0814  2  82 16    
		LDE  r1,@rr6
;0816  3  A6 E1 0B 
		CP  r1,#0Bh
;0819  2  EB 15    
		JR  NZ,L0830
;081B  2  7C 39    
		LD   r7,#39h
;081D  2  82 26    
		LDE  r2,@rr6
;081F  2  3C CB    
		LD   r3,#0CBh
;0821  3  A6 E2 28 
		CP  r2,#28H
;0824  2  6B 02    
		JR  Z,L0828 
;0826  2  3C 00    
		LD   r3,#00h
L0828:
;2  7C 3A    
		LD   r7,#3Ah
;082A  2  92 36    
		LDE  @rr6,r3 ;
;082C  3  E6 5F 04 
		LD   5Fh,#04h ; set next address from table
;082F  1  AF       
		RET

L0830:
;3  56 FA EF 
		AND  IRQ,#0EFh ; reset IRQ4
;0833  2  0C 40    
		LD   r0,#40h
;0835  2  82 20    
		LDE  r2,@rr0
;0837  1  1E       
		INC  r1
;0838  2  92 16    
		LDE  @rr6,r1 ;
;083A  2  29 F0    
		LD  0F0h,r2			; ???
;083C  2  7C 22    
		LD   r7,#22h
;083E  2  82 16    
		LDE  r1,@rr6
;0840  2  B2 12    
		XOR  r1,r2
;0842  2  92 16    
		LDE  @rr6,r1 ;
;0844  1  AF       
		RET

; INDEXED TABLE ADDRESSING
T0845:
;3  76 FA 10 
		TM   IRQ,#10h ; check for IRQ4
;0848  2  EB 01    
		JR  NZ,r084B 
;084A  1  AF       
		RET

r084B:
;3  56 FA EF 
		AND  IRQ,#0EFh ; reset IRQ4
;084E  3  E6 15 0A 
		LD   15h,#0Ah
;0851  2  6C 40    
		LD   r6,#40h
;0853  2  7C 2D    
		LD   r7,#2Dh
;0855  2  82 36    
		LDE  r3,@rr6
;0857  2  7C 3A    
		LD   r7,#3Ah
;0859  2  82 16    
		LDE  r1,@rr6
;085B  2  0C 40    
		LD   r0,#40h
;085D  2  82 40    
		LDE  r4,@rr0
;085F  1  1E       
		INC  r1
;0860  2  92 16    
		LDE  @rr6,r1 ;
;0862  2  7C 2D    
		LD   r7,#2Dh
;0864  2  82 16    
		LDE  r1,@rr6
;0866  2  B2 41    
		XOR  r4,r1
;0868  2  49 F0    
		LD  0F0h,r4		; ???
;086A  2  7C 22    
		LD   r7,#22h
;086C  2  82 16    
		LDE  r1,@rr6
;086E  2  B2 14    
		XOR  r1,r4
;0870  2  92 16    
		LDE  @rr6,r1 ;
;0872  2  7C 39    
		LD   r7,#39h
;0874  2  82 16    
		LDE  r1,@rr6
;0876  2  00 E1    
		DEC r1
;0878  2  6B 03    
		JR  Z,r087D 
;087A  2  92 16    
		LDE  @rr6,r1 ;
;087C  1  AF       
		RET

r087D:
;2  1C 05    
		LD   r1,#05h
;087F  2  92 16    
		LDE  @rr6,r1 ;
;0881  3  E6 5F 05 
		LD   5Fh,#05h ; set next address from table
;0884  1  AF       
		RET

; INDEXED TABLE ADDRESSING
T0885:
;3  76 FA 10 
		TM   IRQ,#10h ; check IRQ4
;0888  2  EB 01    
		JR  NZ,r088B 
;088A  1  AF       
		RET

r088B:
;3  56 FA EF 
		AND  IRQ,#0EFh ; reset IRQ4
;088E  3  E6 15 0A 
		LD   15h,#0Ah
;0891  2  6C 40    
		LD   r6,#40h
;0893  2  7C 39    
		LD   r7,#39h
;0895  2  82 16    
		LDE  r1,@rr6
;0897  2  00 E1    
		DEC r1
;0899  2  6B 10    
		JR  Z,L08AB
;089B  2  92 16    
		LDE  @rr6,r1 ;
;089D  2  2C 00    
		LD   r2,#00h
;089F  3  A6 E1 04 
		CP  r1,#04h
;08A2  2  EB 04    
		JR  NZ,L08A8 
;08A4  2  7C 22    
		LD   r7,#22h
;08A6  2  82 26    
		LDE  r2,@rr6
L08A8:
;2  29 F0    
		LD  0F0h,r2
;08AA  1  AF       
		RET

L08AB:
;2  B0 15    
		CLR  15h
;08AD  3  E6 5F 81 
		LD   05Fh,#81h
;08B0  3  E6 F7 01 
		LD   P3M,#01h
;08B3  3  E6 5B 01 
		LD   05Bh,#01h ; set next table ???
;08B6  1  AF       
		RET

L08B7:
;2  82 26    
		LDE  r2,@rr6 
;08B9  1  7E       
		INC  r7
;08BA  2  82 36    
		LDE  r3,@rr6
L08BC:
;3  D6 05 A5 
		CALL L05A5
;08BF  2  2C 00    
		LD   r2,#00h
;08C1  2  3C 00    
		LD   r3,#00h
L08C3:
;1  DF       
		SCF 
;08C4  3  76 E9 80 
		TM   r9,#80h
;08C7  2  6B 07    
		JR  Z,L08D0
;08C9  2  10 E3    
		RLC  r3
;08CB  2  10 E2    
		RLC  r2
;08CD  1  9E       
		INC  r9
;08CE  2  8B 06    
		JR  L08D6 

L08D0:
;2  C0 E2    
		RRC  r2
;08D2  2  C0 E3    
		RRC  r3
;08D4  2  00 E9    
		DEC r9
L08D6:
;2  6B 02    
		JR  Z,L08DA 
;08D8  2  AA E9    
		DJNZ  r10,L08C3 
L08DA:
;2  52 42    
		AND  r4,r2
;08DC  2  52 53    
		AND  r5,r3
;08DE  2  42 45    
		OR   r4,r5
;08E0  1  AF       
		RET

L08E1:
;3  D6 04 1D 
		CALL L041D
;08E4  2  9C 04    
		LD   r9,#04h
;08E6  2  7C 27    
		LD   r7,#27h
L08E8:
;2  6C 40    
		LD   r6,#40h
;08EA  2  82 26    
		LDE  r2,@rr6
;08EC  1  7E       
		INC  r7
;08ED  2  82 36    
		LDE  r3,@rr6
;08EF  1  7E       
		INC  r7
;08F0  2  48 E2    
		LD  r4,r2
;08F2  2  42 43    
		OR   r4,r3
;08F4  2  EB 5A    
		JR  NZ,L0950 
;08F6  1  7E       
		INC  r7
;08F7  2  82 56    
		LDE  r5,@rr6
;08F9  1  7E       
		INC  r7
;08FA  3  76 65 01 
		TM   65h,#01h 
;08FD  2  6B 1F    
		JR  Z,L091E 
;08FF  3  A6 E5 FC 
		CP  r5,#0FCh
;0902  2  EB 1A    
		JR  NZ,L091E 
;0904  2  70 E9    
		PUSH r9
;0906  2  8C 40    
		LD   r8,#40h
;0908  2  9C C7    
		LD   r9,#0C7h
;090A  2  82 28    
		LDE  r2,@rr8
;090C  3  56 E2 FE 
		AND  r2,#0FEh
;090F  2  92 28    
		LDE  @rr8,r2 ;
;0911  2  B0 E2    
		CLR  r2
;0913  1  9E       
		INC  r9
;0914  2  92 28    
		LDE  @rr8,r2 ;
;0916  1  9E       
		INC  r9
;0917  2  92 28    
		LDE  @rr8,r2 ;
;0919  2  50 E9    
		POP  r9
;091B  3  8D 09 BE 
		JP  L09BE

L091E:
;3  76 65 01 
		TM   65h,#01h
;0921  2  EB 1D    
		JR  NZ,L0940
;0923  3  A6 E5 FF 
		CP  r5,#0FFh
;0926  2  EB 18    
		JR  NZ,L0940 
;0928  3  D6 0A D5 
		CALL L0AD5
;092B  3  ED 09 BE 
		JP  NZ,L09BE 
;092E  2  4C 40    
		LD   r4,#40h
;0930  2  5C C7    
		LD   r5,#0C7h
;0932  2  82 24    
		LDE  r2,@rr4
;0934  3  56 E2 FC 
		AND  r2,#0FCh
;0937  2  92 24    
		LDE  @rr4,r2 ;
;0939  1  5E       
		INC  r5
;093A  2  2C 00    
		LD   r2,#00h
;093C  2  92 24    
		LDE  @rr4,r2 ;
;093E  2  8B 7E    
		JR  L09BE 

L0940:
;3  A6 E5 FE 
		CP  r5,#0FEh
;0943  2  EB 79    
		JR  NZ,L09BE 
;0945  2  1C 80    
		LD   r1,#80h
;0947  2  70 E7    
		PUSH r7
;0949  3  D6 04 11 
		CALL L0411
;094C  2  50 E7    
		POP  r7
;094E  2  8B 6E    
		JR  L09BE 

L0950:
;3  D6 0B 36 
		CALL L0B36
;0953  2  6B 67    
		JR  Z,L09BC 	; ???
;0955  3  D6 0B 72 
		CALL L0B72
;0958  2  00 EB    
		DEC r11
;095A  2  B0 E0    
		CLR  r0
;095C  2  92 0A    
		LDE  @rr10,r0 ;
;095E  2  00 EB    
		DEC r11
;0960  2  92 0A    
		LDE  @rr10,r0 ;
;0962  2  82 26    
		LDE  r2,@rr6
;0964  3  56 E2 03 
		AND  r2,#03h
;0967  1  7E       
		INC  r7
;0968  2  82 36    
		LDE  r3,@rr6
;096A  1  7E       
		INC  r7
;096B  3  76 65 01 
		TM   65h,#01h
;096E  2  EB 26    
		JR  NZ,L0996
;0970  2  4C 40    
		LD   r4,#40h
;0972  2  5C C7    
		LD   r5,#0C7h
;0974  2  82 04    
		LDE  r0,@rr4
;0976  3  56 E0 03 
		AND  r0,#03h
;0979  1  5E       
		INC  r5
;097A  2  82 14    
		LDE  r1,@rr4
;097C  2  22 13    
		SUB  r1,r3
;097E  2  32 02    
		SBC  r0,r2
;0980  2  FB 04    
		JR  NC,L0986 
;0982  2  0C 00    
		LD   r0,#00h
;0984  2  1C 00    
		LD   r1,#00h
L0986:
;2  92 14    
		LDE  @rr4,r1 ;
;0988  2  00 E5    
		DEC r5
;098A  2  82 14    
		LDE  r1,@rr4
;098C  3  56 E1 FC 
		AND  r1,#0FCh
;098F  3  56 E0 03 
		AND  r0,#03h
;0992  2  42 01    
		OR   r0,r1
;0994  2  92 04    
		LDE  @rr4,r0 ;
L0996:
;3  76 30 20 
		TM   30h,#20h
;0999  2  6B 07    
		JR  Z,L09A2 
;099B  2  70 E7    
		PUSH r7
;099D  3  D6 1F 06 
		CALL L1F06
;09A0  2  50 E7    
		POP  r7
L09A2:
;3  D6 0A D5 
		CALL L0AD5
;09A5  2  EB 17    
		JR  NZ,L09BE 
;09A7  2  4C 40    
		LD   r4,#40h
;09A9  2  5C C7    
		LD   r5,#0C7h
;09AB  2  82 24    
		LDE  r2,@rr4
;09AD  3  56 E2 7F 
		AND  r2,#7Fh
;09B0  2  92 24    
		LDE  @rr4,r2 ;
;09B2  2  5C F4    
		LD   r5,#0F4h
;09B4  2  82 24    
		LDE  r2,@rr4
;09B6  3  56 E2 FB 
		AND  r2,#0FBh
;09B9  2  92 24    
		LDE  @rr4,r2
;09BB  3  0D 
		DB	0Dh
	; ??????	JP	CC,nnnn
L09BC:
;7E 7E  
		INC   r7
		INC   r7

L09BE:
;2  00 E9    
		DEC r9
;09C0  3  ED 08 E8 
		JP  NZ,L08E8
;09C3  1  AF       
		RET

L09C4:
;3  D6 0A C7 
		CALL L0AC7
;09C7  3  76 65 01 
		TM   65h,#01h
;09CA  2  6B 17    
		JR  Z,L09E3 
;09CC  3  A6 E3 01 
		CP  r3,#01h
;09CF  2  FB 0C    
		JR  NC,L09DD
;09D1  3  A6 E4 03 
		CP  r4,#03h
;09D4  2  BB 07    
		JR  UGT,L09DD 
;09D6  2  7B 1D    
		JR  C,L09F5 
;09D8  3  A6 E5 E7 
		CP  r5,#0E7h
;09DB  2  3B 18    
		JR  ULE,L09F5 
L09DD:
;2  4C 03    
		LD   r4,#03h
;09DF  2  5C E7    
		LD   r5,#0E7h
;09E1  2  8B 12    
		JR  L09F5 

L09E3:
;3  D6 0B 06 
		CALL L0B06
;09E6  2  EB 0D    
		JR  NZ,L09F5 
;09E8  3  76 33 01 
		TM   33h,#01h
;09EB  2  6B 08    
		JR  Z,L09F5 
;09ED  3  56 30 7F 
		AND  30h,#7Fh
;09F0  2  BC 34    
		LD   r11,#34h
;09F2  3  8D 23 D0 
		JP  L23D0

L09F5:
;3  56 30 7F 
		AND  30h,#7Fh
;09F8  3  76 02 80 
		TM   02h,#80h	; P2 ??
;09FB  2  EB 03    
		JR  NZ,L0A00 
;09FD  3  46 30 80 
		OR   30h,#80h
L0A00:
;3  A6 E4 03 
		CP  r4,#03h
;0A03  2  EB 07    
		JR  NZ,L0A0C 
;0A05  3  A6 E5 E8 
		CP  r5,#0E8h
;0A08  2  7B 02    
		JR  C,L0A0C 
;0A0A  2  5C E7    
		LD   r5,#0E7h
L0A0C:
;2  B0 E0    
		CLR  r0
;0A0E  2  B0 E1    
		CLR  r1
;0A10  2  6C 0B    
		LD   r6,#0Bh
;0A12  2  7C 4F    
		LD   r7,#4Fh
;0A14  2  8C 0A    
		LD   r8,#0Ah
L0A16:
;2  82 26    
		LDE  r2,@rr6
;0A18  2  A0 E6    
		INCW rr6
;0A1A  2  82 36    
		LDE  r3,@rr6
;0A1C  2  A0 E6    
		INCW rr6
;0A1E  2  E0 E4    
		RR   r4
;0A20  2  C0 E5    
		RRC  r5
;0A22  2  FB 08    
		JR  NC,L0A2C
;0A24  2  02 13    
		ADD  r1,r3
;0A26  2  40 E1    
		DA  r1
;0A28  2  12 02    
		ADC  r0,r2
;0A2A  2  40 E0    
		DA  r0
L0A2C:
;2  8A E8    
		DJNZ  r8,L0A16 
;0A2E  2  6C 4C    
		LD   r6,#4Ch
;0A30  2  38 E0    
		LD  r3,r0
;0A32  3  76 E3 F0 
		TM   r3,#0F0h
;0A35  2  EB 03    
		JR  NZ,L0A3A 
;0A37  3  46 E3 C0 
		OR   r3,#0C0h
L0A3A:
;3  D6 0A 3F 
		CALL L0A3F
;0A3D  2  38 E1    
		LD  r3,r1
L0A3F:
;2  70 E3    
		PUSH r3
;0A41  3  D6 0A 48 
		CALL L0A48
;0A44  2  50 E3    
		POP  r3
;0A46  2  F0 E3    
		SWAP r3
L0A48:
;3  56 E3 0F 
		AND  r3,#0Fh
;0A4B  2  AC 00    
		LD   r10,#00h
;0A4D  2  B8 E3    
		LD  r11,r3
;0A4F  3  D6 10 FC 
		CALL L10FC  ; lookup
;0A52  2  F3 6C    
		LD  @r6,r12
;0A54  1  6E       
		INC  r6
;0A55  1  AF       
		RET

L0A56:
;2  6C 40    
		LD   r6,#40h
;0A58  2  7C 10    
		LD   r7,#10h
;0A5A  2  82 36    
		LDE  r3,@rr6
;0A5C  3  56 E3 7F 
		AND  r3,#7Fh
;0A5F  2  90 E3    
		RL  r3
;0A61  2  90 E3    
		RL  r3
;0A63  2  58 E3    
		LD  r5,r3
;0A65  3  56 E3 01 
		AND  r3,#01h
;0A68  3  56 E5 FC 
		AND  r5,#0FCh
;0A6B  2  7C 0D    
		LD   r7,#0Dh
;0A6D  2  82 46    
		LDE  r4,@rr6
;0A6F  3  56 E4 30 
		AND  r4,#30h
;0A72  2  F0 E4    
		SWAP r4
;0A74  2  42 45    
		OR   r4,r5
;0A76  1  7E       
		INC  r7
;0A77  2  82 56    
		LDE  r5,@rr6
;0A79  1  AF       
		RET

L0A7A:
;3  D6 0A 56 
		CALL L0A56
;0A7D  2  7C C7    
		LD   r7,#0C7h
;0A7F  2  82 06    
		LDE  r0,@rr6
;0A81  3  56 E0 01 
		AND  r0,#01h
;0A84  1  7E       
		INC  r7
;0A85  2  82 16    
		LDE  r1,@rr6
;0A87  1  7E       
		INC  r7
;0A88  2  82 26    
		LDE  r2,@rr6
;0A8A  2  22 52    
		SUB  r5,r2
;0A8C  2  32 41    
		SBC  r4,r1
;0A8E  2  32 30    
		SBC  r3,r0
;0A90  2  FB 06    
		JR  NC,L0A98		; RET
L0A92:
;2  3C 00    
		LD   r3,#00h
;0A94  2  4C 00    
		LD   r4,#00h
;0A96  2  5C 00    
		LD   r5,#00h
L0A98:
;1  AF       
		RET

L0A99:
;3  D6 0B 06 
		CALL L0B06
;0A9C  2  6B F4    
		JR  Z,L0A92
L0A9E:
;2  6C 40    
		LD   r6,#40h
;0AA0  2  7C C7    
		LD   r7,#0C7h
;0AA2  2  82 46    
		LDE  r4,@rr6
;0AA4  3  76 E4 80 
		TM   r4,#80h
;0AA7  2  EB 19    
		JR  NZ,L0AC2
;0AA9  2  7C 0D    
		LD   r7,#0Dh
;0AAB  2  82 46    
		LDE  r4,@rr6
;0AAD  3  56 E4 30 
		AND  r4,#30h
;0AB0  2  F0 E4    
		SWAP r4
;0AB2  1  7E       
		INC  r7
;0AB3  2  82 56    
		LDE  r5,@rr6
;0AB5  2  7C C7    
		LD   r7,#0C7h
;0AB7  2  82 26    
		LDE  r2,@rr6
;0AB9  1  7E       
		INC  r7
;0ABA  2  82 36    
		LDE  r3,@rr6
;0ABC  2  22 53    
		SUB  r5,r3
;0ABE  2  32 42    
		SBC  r4,r2
;0AC0  2  FB 04    
		JR  NC,L0AC6		; RET
L0AC2:
;2  4C 00    
		LD   r4,#00h
;0AC4  2  5C 00    
		LD   r5,#00h
L0AC6:
;1  AF       
		RET

L0AC7:
;3  76 65 01 
		TM   65h,#01h
;0ACA  2  EB AE    
		JR  NZ,L0A7A 
;0ACC  2  8B D0    
		JR  L0A9E 
L0ACE:
;3  76 65 01 
		TM   65h,#01h
;0AD1  2  EB A7    
		JR  NZ,L0A7A 
;0AD3  2  8B C4    
		JR  L0A99 

L0AD5:
;2  AC 40    
		LD   r10,#40h
;0AD7  2  BC CB    
		LD   r11,#0CBh
;0AD9  2  8C 28    
		LD   r8,#28h
;0ADB  2  0C 00    
		LD   r0,#00h
L0ADD:
;2  82 1A    
		LDE  r1,@rr10
;0ADF  1  BE       
		INC  r11
;0AE0  2  42 01    
		OR   r0,r1
;0AE2  2  8A F9    
		DJNZ  r8,L0ADD 
;0AE4  2  42 00    
		OR   r0,r0
;0AE6  1  AF       
		RET

L0AE7:
;2  AC 40    
		LD   r10,#40h
;0AE9  2  BC CA    
		LD   r11,#0CAh
;0AEB  2  82 EA    
		LDE  r14,@rr10
;0AED  2  C8 EA    
		LD  r12,r10
;0AEF  2  D8 EE    
		LD  r13,r14
;0AF1  3  06 ED CB 
		ADD r13,#0CBh
;0AF4  2  92 2C    
		LDE  @rr12,r2 ;
;0AF6  1  DE       
		INC  r13
;0AF7  2  92 3C    
		LDE  @rr12,r3 ;
;0AF9  3  06 EE 02 
		ADD r14,#02h
;0AFC  3  A6 EE 28 
		CP  r14,#28h
;0AFF  2  7B 02    
		JR  C,L0B03
;0B01  2  B0 EE    
		CLR  r14
L0B03:
;  2  92 EA    
		LDE  @rr10,r14 ;
;0B05  1  AF       
		RET

L0B06:
;2  2C 00    
		LD   r2,#00h
;0B08  2  3C 00    
		LD   r3,#00h
;0B0A  3  D6 0B 36 
		CALL L0B36
;0B0D  2  EB 24    
		JR  NZ,L0B33 
;0B0F  2  AC 40    
		LD   r10,#40h
;0B11  2  BC CA    
		LD   r11,#0CAh
;0B13  2  82 BA    
		LDE  r11,@rr10
;0B15  3  06 EB CB 
		ADD r11,#0CBh
;0B18  2  C8 EB    
		LD  r12,r11
L0B1A:
;2  82 2A    
		LDE  r2,@rr10
;0B1C  1  BE       
		INC  r11
;0B1D  1  BE       
		INC  r11
;0B1E  3  66 E2 C0 
		TCM  r2,#0C0h
;0B21  2  6B 10    
		JR  Z,L0B33 
;0B23  3  A6 EB F3 
		CP  r11,#0F3h
;0B26  2  7B 02    
		JR  C,L0B2A 
;0B28  2  BC CB    
		LD   r11,#0CBh
L0B2A:
;2  A2 BC    
		CP  r11,r12
;0B2C  2  6B 02    
		JR  Z,L0B30
;0B2E  2  8B EA    
		JR  L0B1A
L0B30:
;2  B2 CC    
		XOR  r12,r12
;0B32  1  AF       
		RET
L0B33:
;2  42 AA    
		OR   r10,r10
;0B35  1  AF       
		RET

L0B36:
;2  AC 40    
		LD   r10,#40h
;0B38  2  BC CB    
		LD   r11,#0CBh
;0B3A  2  8C 14    
		LD   r8,#14h
L0B3C:
;2  82 0A    
		LDE  r0,@rr10
;0B3E  1  BE       
		INC  r11
;0B3F  2  82 1A    
		LDE  r1,@rr10
;0B41  1  BE       
		INC  r11
;0B42  2  A2 02    
		CP  r0,r2
;0B44  2  EB 04    
		JR  NZ,L0B4A
;0B46  2  A2 13    
		CP  r1,r3
;0B48  2  6B 02    
		JR  Z,L0B4C
L0B4A:
;2  8A F0    
		DJNZ  r8,L0B3C 
L0B4C:
;2  42 88    
		OR   r8,r8
;0B4E  1  AF       
		RET
; ???
;0B4F  2  00 10    DEC R10 
		DB	00h,10h
;0B51  2  00 20    DEC R20 
		DB	00h,20h
;0B53  2  00 40    DEC R40 
		DB	00h,40h
;0B55  2  00 80    DEC R80 
		DB	00h,80h
;0B57  2  01 60    DEC @R60 
		DB	01h,60h
;0B59  2  03 20    ADD  r02,@r00 
		DB	03h,20h
;0B5B  3  06 40 12 ADD 40,#12 
		DB	06h,40h,12h
;0B5E  2  80 25    DECW rr25 
		DB	80h,25h
;0B60  2  60 51    COM  R51 
		DB	60h,51h
;0B62  2  20 B0    INC  RB0 
		DB	20h,0B0h
;0B64  2  19 46    LD  R46,r01 
		DB	19h,46h
;0B66  3  36 10 56 SBC  R10,#56 
		DB	36h,10h,56h
;0B69  2  30 7F    JP  @rr7F 
		DB	30h,7Fh

;0B6B  3  76 30 20 
		TM   30h,#20h
;0B6E  3  ED 1F 06 
		JP  NZ,L1F06
;0B71  1  AF       
		RET

L0B72:
;2  70 E7    
		PUSH r7
;0B74  2  7C F4    
		LD   r7,#0F4h
;0B76  2  82 06    
		LDE  r0,@rr6
;0B78  3  46 E0 40 
		OR   r0,#40h
;0B7B  2  92 06    
		LDE  @rr6,r0 ;
;0B7D  2  50 E7    
		POP  r7
L0B7F:
;1  AF       
		RET

L0B80:
;3  76 03 01 
		TM   P3,#01h		; P3
;0B83  2  EB FA    
		JR  NZ,L0B7F
;0B85  3  76 5F 80 
		TM   5Fh,#80h
;0B88  2  6B F5    
		JR  Z,L0B7F		; RET
;0B8A  2  6C 40    
		LD   r6,#40h
;0B8C  2  7C F4    
		LD   r7,#0F4h
;0B8E  2  82 06    
		LDE  r0,@rr6
;0B90  3  56 E0 BF 
		AND  r0,#0BFh
;0B93  2  92 06    
		LDE  @rr6,r0 ;
;0B95  1  AF       
		RET

; INDEXED ADDRESSING
L0B96:
;3  E6 14 0F 
		LD   14h,#0Fh
;0B99  3  B6 33 01 
		XOR  33h,#01h
;0B9C  3  56 33 DF 
		AND  033h,#0DFh
;0B9F  2  0C 40    
		LD   r0,#40h
;0BA1  2  1C 0F    
		LD   r1,#0Fh
;0BA3  2  82 20    
		LDE  r2,@rr0
;0BA5  2  29 65    
		LD  65h,r2
;0BA7  2  0C 40    
		LD   r0,#40h
;0BA9  2  1C 57    
		LD   r1,#57h
;0BAB  2  82 20    
		LDE  r2,@rr0
;0BAD  3  76 E2 10 
		TM   r2,#10h
;0BB0  2  6B 05    
		JR  Z,L0BB7
;0BB2  3  46 02 08 
		OR   02h,#08h
;0BB5  2  8B 03    
		JR  L0BBA 
L0BB7:
;3  56 02 F7 
		AND  02h,#0F7h
L0BBA:
;  3  56 33 BF 
		AND  33h,#0BFh
;0BBD  2  88 43    
		LD  r8,43h
;0BBF  3  56 E8 40 
		AND  r8,#40h
;0BC2  3  44 E8 33 
		OR   33h,r8
;0BC5  3  76 1B 08 
		TM   1Bh,#08h
;0BC8  2  EB 03    
		JR  NZ,L0BCD
;0BCA  3  56 36 7F 
		AND  36h,#7Fh
L0BCD:
;3  56 1B F7 
		AND  01Bh,#0F7h
;0BD0  3  76 35 20 
		TM   35h,#20h
;0BD3  2  EB 04    
		JR  NZ,L0BD9
;0BD5  2  B0 12    
		CLR  12h
;0BD7  2  B0 13    
		CLR  13h
L0BD9:
;3  76 33 10 
		TM   33h,#10h
;0BDC  2  6B 06    
		JR  Z,L0BE4
;0BDE  3  56 3A DF 
		AND  3Ah,#0DFh
;0BE1  3  8D 0D B9 
		JP  L0DB9

L0BE4:
;3  D6 1B 42 
		CALL L1B42
;0BE7  3  76 E5 40 
		TM   r5,#40h
;0BEA  3  ED 0D 58 
		JP  NZ,L0D58
;0BED  2  42 55    
		OR   r5,r5
;0BEF  3  ED 0D DB 
		JP  NZ,L0DDB
;0BF2  3  76 3A 01 
		TM   3Ah,#01h
;0BF5  3  6D 0D DB 
		JP  Z,L0DDB
;0BF8  3  D6 0D F7 
		CALL L0DF7
;0BFB  3  ED 0D DB 
		JP  NZ,L0DDB
;0BFE  3  66 35 07 
		TCM  35h,#07h
;0C01  2  6B 1C    
		JR  Z,L0C1F
;0C03  3  56 36 F7 
		AND  36h,#0F7h
;0C06  3  56 3A DF 
		AND  3Ah,#0DFh
;0C09  3  56 33 BF 
		AND  33h,#0BFh
;0C0C  3  76 30 20 
		TM   30h,#20h
;0C0F  2  6B 08    
		JR  Z,L0C19
;0C11  3  76 3A 40 
		TM   3Ah,#40h
;0C14  2  EB 06    
		JR  NZ,L0C1C
;0C16  3  46 36 08 
		OR   36h,#08h
L0C19:
;3  56 3A BF 
		AND  3Ah,#0BFh
L0C1C:
;3  8D 0D B9 
		JP  L0DB9
L0C1F:
;3  D6 0E 96 
		CALL L0E96
;0C22  3  76 35 08 
		TM   35h,#08h
;0C25  2  6B 03    
		JR  Z,L0C2A
;0C27  3  D6 0E B1 
		CALL L0EB1
L0C2A:
;3  76 30 20 
		TM   30h,#20h
;0C2D  2  EB 06    
		JR  NZ,L0C35
;0C2F  3  76 43 80 
		TM   43h,#80h
;0C32  3  ED 0D D5 
		JP  NZ,L0DD5
L0C35:
;3  76 35 10 
		TM   35h,#10h
;0C38  3  ED 0D 8A 
		JP  NZ,L0D8A
;0C3B  3  66 35 28 
		TCM  35h,#28h
;0C3E  3  ED 0D D5 
		JP  NZ,L0DD5
;0C41  3  44 42 42 
		OR   42h,42h
;0C44  2  EB 11    
		JR  NZ,L0C57 
;0C46  3  76 12 03 
		TM   12h,#03h
;0C49  2  EB 0C    
		JR  NZ,L0C57
;0C4B  3  76 30 20 
		TM   30h,#20h
;0C4E  3  ED 0D 58 
		JP  NZ,L0D58
;0C51  3  56 3A BF 
		AND  3Ah,#0BFh
;0C54  3  8D 0D 58 
		JP  L0D58

L0C57:  
;3  E4 42 1F 
		LD   1Fh,42h
;0C5A  3  56 1B FC 
		AND  1Bh,#0FCh
;0C5D  2  08 12    
		LD  r0,12h
;0C5F  3  56 E0 03 
		AND  r0,#03h
;0C62  3  44 E0 1B 
		OR   1Bh,r0
;0C65  3  56 36 F7 
		AND  36h,#0F7h
;0C68  3  46 3A 40 
		OR   3Ah,#40h
;0C6B  3  D6 0A CE 
		CALL L0ACE
;0C6E  3  46 30 08 
		OR   30h,#08h
;0C71  3  76 65 01 
		TM   65h,#01h
;0C74  2  6B 08    
		JR  Z,L0C7E
;0C76  2  28 E3    
		LD  r2,r3
;0C78  2  42 24    
		OR   r2,r4
;0C7A  2  42 25    
		OR   r2,r5
;0C7C  2  8B 04    
		JR  L0C82

L0C7E:
;2  28 E4    
		LD  r2,r4
;0C80  2  42 25    
		OR   r2,r5
L0C82:
;3  ED 0C 8B 
		JP  NZ,L0C8B
;0C85  3  76 12 20 
		TM   12h,#20h
;0C88  3  ED 0D 58 
		JP  NZ,L0D58
L0C8B:
;2  28 12    
		LD  r2,12h
;0C8D  3  56 E2 03 
		AND  r2,#03
;0C90  3  76 65 01 
		TM   65h,#01h
;0C93  2  6B 0B    
		JR  Z,L0CA0
;0C95  2  68 42    
		LD  r6,42h
;0C97  2  22 56    
		SUB  r5,r6
;0C99  2  32 42    
		SBC  r4,r2
;0C9B  3  36 E3 00 
		SBC  r3,#00h
;0C9E  2  8B 06    
		JR  L0CA6

L0CA0:
;2  38 42    
		LD  r3,42h
;0CA2  2  22 53    
		SUB  r5,r3
;0CA4  2  32 42    
		SBC  r4,r2
L0CA6:
;3  7D 0D 53 
		JP  C,L0D53
;0CA9  3  56 30 F7 
		AND  30h,#0F7h
;0CAC  3  76 36 10 
		TM   36h,#10h
;0CAF  3  6D 0D 53 
		JP  Z,L0D53
;0CB2  3  76 12 80 
		TM   12h,#80h
;0CB5  3  ED 0D 53 
		JP  NZ,L0D53
;0CB8  3  76 65 01 
		TM   65h,#01h
;0CBB  2  6B 09    
		JR  Z,L0CC6
;0CBD  2  38 40    
		LD  r3,40h
;0CBF  2  28 41    
		LD  r2,41h
;0CC1  3  D6 0A E7 
		CALL L0AE7
;0CC4  2  8B 1F    
		JR  L0CE5

L0CC6:
;3  D6 0B 06 
		CALL L0B06
;0CC9  2  38 40    
		LD  r3,40h
;0CCB  2  28 41    
		LD  r2,41h
;0CCD  2  00 EB    
		DEC r11
;0CCF  2  92 3A    
		LDE  @rr10,r3 ;
;0CD1  2  00 EB    
		DEC r11
;0CD3  2  92 2A    
			LDE  @rr10,r2 ;
;0CD5  3  26 EB C9 
		SUB  r11,#0C9h
;0CD8  3  A6 EB 28 
		CP  r11,#28h
;0CDB  2  7B 02    
		JR  C,L0CDF
;0CDD  2  B0 EB    
		CLR  r11
L0CDF:
;2  C8 EB    
		LD  r12,r11
;0CE1  2  BC CA    
		LD   r11,#0CAh
;0CE3  2  92 CA    
		LDE  @rr10,r12 ;
L0CE5:
;3  76 65 01 
		TM   65h,#01h
;0CE8  2  6B 32    
		JR  Z,L0D1C
;0CEA  2  4C 40    
		LD   r4,#40h
;0CEC  2  5C C7    
		LD   r5,#0C7h
;0CEE  2  82 04    
		LDE  r0,@rr4
;0CF0  3  56 E0 01 
		AND  r0,#01h
;0CF3  1  5E       
		INC  r5
;0CF4  2  82 14    
		LDE  r1,@rr4
;0CF6  1  5E       
		INC  r5
;0CF7  2  82 24    
		LDE  r2,@rr4
;0CF9  2  68 12    
		LD  r6,12h
;0CFB  3  56 E6 03 
		AND  r6,#03h
;0CFE  3  04 42 E2 
		ADD  r2,42h
;0D01  2  12 16    
		ADC  r1,r6
;0D03  3  16 E0 00 
		ADC  r0,#00h
;0D06  2  92 24    
		LDE  @rr4,r2 ;
;0D08  2  00 E5    
		DEC r5
;0D0A  2  92 14    
		LDE  @rr4,r1 ;
;0D0C  2  00 E5    
		DEC r5
;0D0E  2  82 14    
		LDE  r1,@rr4
;0D10  3  56 E1 FE 
		AND  r1,#0FEh
;0D13  3  56 E0 01 
		AND  r0,#01h
;0D16  2  42 01    
		OR   r0,r1
;0D18  2  92 04    
		LDE  @rr4,r0 ;
;0D1A  2  8B 26    
		JR  L0D42

L0D1C:
;2  4C 40    
		LD   r4,#40h
;0D1E  2  5C C7    
		LD   r5,#0C7h
;0D20  2  82 04    
		LDE  r0,@rr4
;0D22  3  56 E0 03 
		AND  r0,#03h
;0D25  1  5E       
		INC  r5
;0D26  2  82 14    
		LDE  r1,@rr4
;0D28  2  28 12    
		LD  r2,12h
;0D2A  3  56 E2 03 
		AND  r2,#03h
;0D2D  3  04 42 E1 
		ADD  r1,42h
;0D30  2  12 02    
		ADC  r0,r2
;0D32  2  92 14    
		LDE  @rr4,r1 ;
;0D34  2  00 E5    
		DEC r5
;0D36  2  82 14    
		LDE  r1,@rr4
;0D38  3  56 E1 FC 
		AND  r1,#0FCh
;0D3B  3  56 E0 03 
		AND  r0,#03h
;0D3E  2  42 01    
		OR   r0,r1
;0D40  2  92 04    
		LDE  @rr4,r0
L0D42:
;2  6C 40    
		LD   r6,#40h
;0D44  3  D6 0B 72 
		CALL L0B72
;0D47  3  56 3A BF 
		AND  3Ah,#0BFh
;0D4A  3  56 30 3F 
		AND  30h,#3Fh
;0D4D  3  56 36 EF 
		AND  36h,#0EFh
;0D50  3  8D 0D E1 
		JP  L0DE1

L0D53:
;3  76 12 80 
		TM   12h,#80h
;0D56  2  EB 4D    
		JR  NZ,L0DA5
L0D58:
;3  76 35 20 
		TM   35h,#20h
;0D5B  2  6B 11    
		JR  Z,L0D6E
;0D5D  2  18 13    
		LD  r1,13h
;0D5F  2  42 11    
		OR   r1,r1
;0D61  2  6B 0B    
		JR  Z,L0D6E
;0D63  3  76 30 04 
		TM   30h,#04h
;0D66  2  EB 06    
		JR  NZ,L0D6E 
;0D68  3  46 30 20 
		OR   30h,#20h
;0D6B  3  8D 1F 1E 
		JP  L1F1E 

L0D6E:
;3  76 12 80 
		TM   12h,#80h
;0D71  2  6B 08    
		JR  Z,L0D7B 
;0D73  3  D6 1B 42 
		CALL L1B42
;0D76  3  76 E5 40 
		TM   r5,#40h
;0D79  2  EB 2A    
		JR  NZ,L0DA5
L0D7B:
;3  44 42 42 
		OR   42h,42h
;0D7E  3  ED 0D DB 
		JP  NZ,L0DDB
;0D81  3  76 12 03 
		TM   12h,#03h
;0D84  3  ED 0D DB 
		JP  NZ,L0DDB
;0D87  3  8D 0D D5 
		JP  L0DD5
L0D8A:
;3  46 36 08 
		OR   36h,#08h
;0D8D  3  76 30 20 
		TM   30h,#20h
;0D90  2  6B 0A    
		JR  Z,L0D9C
;0D92  3  76 3A 40 
		TM   3Ah,#40h
;0D95  2  6B 0E    
		JR  Z,L0DA5
;0D97  3  56 36 F7 
		AND  36h,#0F7h
;0D9A  2  8B 09    
		JR  L0DA5

L0D9C:
;3  D6 0D E5 
		CALL L0DE5
;0D9F  3  56 36 EF 
		AND  36h,#0EFh
;0DA2  3  56 36 F7 
		AND  36h,#0F7h
L0DA5:
;3  46 3A 20 
		OR   3Ah,#20h
;0DA8  3  76 3A 10 
		TM   3Ah,#10h
;0DAB  2  6B 0C    
		JR  Z,L0DB9
;0DAD  3  76 3A 80 
		TM   3Ah,#80h
;0DB0  2  6B 07    
		JR  Z,L0DB9
;0DB2  3  56 3A 7F 
		AND  3Ah,#7Fh
;0DB5  3  E6 14 01 
		LD   14h,#01h
;0DB8  1  AF       
		RET

L0DB9:
;3  56 02 FE 
		AND  02h,#0FEh
;0DBC  3  76 3A 08 
		TM   3Ah,#08h
;0DBF  2  EB 07    
		JR  NZ,L0DC8
;0DC1  3  E6 14 07 
		LD   14h,#07h
;0DC4  3  46 3A 08 
		OR   3Ah,#08h
;0DC7  1  AF       
		RET

L0DC8:
;3  56 58 7F 
		AND  58h,#7Fh
;0DCB  3  76 58 40 
		TM   58h,#40h
;0DCE  2  EB 11    
		JR  NZ,L0DE1
;0DD0  3  56 02 FD 
		AND  02h,#0FDh
;0DD3  2  8B 0C    
		JR  L0DE1

L0DD5:
;3  46 36 08 
		OR   36h,#08h
;0DD8  3  D6 0E 30 
		CALL L0E30
L0DDB:
;3  56 3A DF 
		AND  3Ah,#0DFh
;0DDE  3  D6 19 F7 
		CALL L19F7
L0DE1:
;3  56 35 C0 
		AND  35h,#0C0h
;0DE4  1  AF       
		RET

L0DE5:
;3  76 3A 40 
		TM   3Ah,#40h
;0DE8  2  6B 0C    
		JR  Z,L0DF6
;0DEA  3  56 36 EF 
		AND  36h,#0EFh
;0DED  3  56 3A BF 
		AND  3Ah,#0BFh
;0DF0  3  56 30 3F 
		AND  30h,#3Fh
;0DF3  3  E6 61 02 
		LD   61h,#02h
L0DF6:
;1  AF       
		RET

L0DF7:
;3  66 33 02 
		TCM  33h,#02h
;0DFA  2  6B 33    
		JR  Z,L0E2F
;0DFC  3  76 3E 80 
		TM   3Eh,#80h
;0DFF  2  EB 2E    
		JR  NZ,L0E2F		; RET
;0E01  3  D6 1E 75 
		CALL L1E75
;0E04  2  EB 0B    
		JR  NZ,L0E11
;0E06  2  8C 48    
		LD   r8,#48h
;0E08  3  D6 1F DA 
		CALL L1FDA
;0E0B  2  72 04    
		TM   r0,r4
;0E0D  2  EB 0F    
		JR  NZ,L0E1E
;0E0F  2  8B 1F    
		JR  L0E30

L0E11:
;3  76 35 01 
		TM   35h,#01h
;0E14  2  EB 03    
		JR  NZ,L0E19
;0E16  3  D6 0E 30 
		CALL L0E30
L0E19:
;3  76 36 02 
		TM   36h,#02h
;0E1C  2  6B 12    
		JR  Z,L0E30
L0E1E:
;3  76 36 40 
		TM   36h,#40h
;0E21  2  EB 0C    
		JR  NZ,L0E2F
;0E23  3  D6 24 39 
		CALL L2439
;0E26  3  56 3E 1F 
		AND  3Eh,#1Fh
;0E29  3  D6 1E 99 
		CALL L1E99
;0E2C  3  46 36 40 
		OR   36h,#40h
L0E2F:
;1  AF       
		RET

L0E30:
;3  56 36 BD 
		AND  36h,#0BDh
;0E33  3  A6 61 08 
		CP  61h,#08h
;0E36  2  EB 03    
		JR  NZ,L0E3B
;0E38  3  E6 61 02 
		LD   61h,#02
L0E3B:
;2  B0 E0    
		CLR  r0
;0E3D  2  42 00    
		OR   r0,r0
;0E3F  1  AF       
		RET

; table addressing
L0E40:
;  3  46 35 01 
		OR   35h,#01h
;0E43  2  29 40    
		LD  40h,r2
;0E45  2  39 43    
		LD  43h,r3
;0E47  2  88 E3    
		LD  r8,r3
;0E49  3  56 E8 0F 
		AND  r8,#0Fh
;0E4C  3  56 36 FD 
		AND  36h,#0FDh
;0E4F  3  D6 1E 75 
		CALL L1E75
;0E52  2  6B 15    
		JR  Z,L0E69		; RET
;0E54  2  2C FF    
		LD   r2,#0FFh
;0E56  2  3C FF    
		LD   r3,#0FFh
;0E58  2  1C 11    
		LD   r1,#11h
;0E5A  3  D6 05 A5 
		CALL L05A5
;0E5D  2  6B 0B    
		JR  Z,L0E6A
;0E5F  3  56 E9 0F 
		AND  r9,#0Fh
;0E62  2  A2 89    
		CP  r8,r9
;0E64  2  7B 04    
		JR  C,L0E6A
;0E66  3  46 36 02 
		OR   36h,#02h
L0E69:
;1  AF       
		RET

L0E6A:
;3  56 36 BD 
		AND  36h,#0BDh
;0E6D  1  AF       
		RET

; table addressing
L0E6E:
;3  46 35 02 
		OR   35h,#02h
;0E71  2  1C 15    
		LD   r1,#15h
;0E73  2  8B 05    
		JR  L0E7A

; table addressing
L0E75:
;  3  46 35 04 
		OR   35h,#04h
;0E78  2  1C 13    
		LD   r1,#13h
L0E7A:
;3  D6 05 A5 
		CALL L05A5
;0E7D  3  D6 0E B7 
		CALL L0EB7
;0E80  2  6B 03    
		JR  Z,L0E85		; RET
;0E82  3  46 35 10 
		OR   35h,#10h
L0E85:
;1  AF       
		RET

; table addressing
L0E86:
;3  46 35 08 
		OR   35h,#08h
;0E89  2  39 41    
		LD  41h,r3
;0E8B  2  29 42    
		LD  42h,r2
;0E8D  1  AF       
		RET

; table addressing
L0E8E:
;3  46 35 20 
		OR   35h,#20h
;0E91  2  29 12    
		LD  12h,r2
;0E93  2  39 13    
		LD  13h,r3
;0E95  1  AF       
		RET

L0E96:
;2  AC 04    
		LD   r10,#04h
;0E98  2  1C 17    
		LD   r1,#17h
;0E9A  2  38 40    
		LD  r3,40h
L0E9C:
;3  76 35 08 
		TM   35h,#08h
;0E9F  2  6B 0B    
		JR  Z,L0EAC		; RET
;0EA1  2  28 41    
		LD  r2,41h
L0EA3:
;3  D6 05 A5 
		CALL L05A5
;0EA6  2  6B 05    
		JR  Z,L0EAD
;0EA8  1  1E       
		INC  r1
;0EA9  1  1E       
		INC  r1
;0EAA  2  AA F7    
		DJNZ  r10,L0EA3
L0EAC:
;1  AF       
		RET

L0EAD:
;3  46 35 10 
		OR   35h,#10h
;0EB0  1  AF       
		RET

L0EB1:
;2  AC 14    
		LD   r10,#14h
;0EB3  2  1C CB    
		LD   r1,#0CBh
;0EB5  2  8B E5    
		JR  L0E9C
L0EB7:
;2  B2 42    
		XOR  r4,r2
;0EB9  2  52 42    
		AND  r4,r2
;0EBB  2  EB 04    
		JR  NZ,L0EC1
;0EBD  2  B2 53    
		XOR  r5,r3
;0EBF  2  52 53    
		AND  r5,r3
L0EC1:
;1  AF       
		RET

; TABLE ????
; >#00
L0EC2:
;02 10    
		DW  0210h
;0EC4    1F 
		DB	1Fh
L0EC5:
;	2A
		DB	2Ah
;0EC6    01 11    
		DW  0111h
;0EC8    20 4A    
		DW  204Ah
;0ECA    00 18    
		DW  0018h
;0ECB   1E    
		DB  1Eh
;0ECD  3  C6 09 0E ------- 
		DB	0C6h,09h,0Eh
;0ED0  3  1D BA C0 JP  LT,BAC0 
		DB	1Dh,0BAh,0C0h
;0ED3  1  0F       ------- 
		DB	0Fh
; >#01
L0ED4:
;2  00 10    DEC R10 
		DB	00h,10h
;0ED6  1  1F       ------- 
		DB	1Fh
;0ED7  3  24 01 19 SUB  R19,R01 
		DB	24h,01h,19h
;0EDA  2  20 60    INC  R60 
		DB	20h,60h
;0EDC  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#02
L0EDE:
;  2  00 10    DEC R10 
		DB	00h,10h
;0EE0  1  1F       ------- 
		DB	1Fh
;0EE1  2  2A 02    DJNZ  r02,rel02  ; 0EE5 ; ???
		DB	2Ah,02h
;0EE3  3  15 1F 5D ADC  @R5D,R1F 
		DB	15h,1Fh,5Dh
;0EE6  3  05 1A 1F ADD  @R1F,R1A 
		DB	05h,1Ah,1Fh
;0EE9  2  FC 06    LD   r0F,#06 
		DB	0FCh,06h
;0EEB  2  1B 1F    JR  LT,1F  ; 0F0C 
		DB	1Bh,1Fh
;0EED  2  FC 02    LD   r0F,#02 
		DB	0FCh,02h
;0EEF  2  1C 1F    LD   r01,#1F 
		DB	1Ch,1Fh
;0EF1  2  61 02    COM  @R02 
		DB	61h,02h
;0EF3  3  1D 1F 85 JP  LT,1F85 
		DB	1Dh,1Fh,85h
;0EF6  2  02 13    ADD  r01,r03 
		DB	02h,13h
;0EF8  1  1F       ------- 
		DB	1Fh
;0EF9  3  B4 03 14 XOR  R14,R03 
		DB	0B4h,03h,14h
;0EFC  1  1F       ------- 
		DB	1Fh
;0EFD  2  92 04    LDE  @rr04,r00 ;
		DB	92h,04h
;0EFF  1  0E       INC  r00 
		DB	0Eh
;0F00  1  1E       INC  r01 
		DB	1Eh
;0F01  2  E0 01    RR   R01 
		DB	0E0h,01h
;0F03  2  11 20    RLC  @R20 
		DB	11h,20h
;0F05  2  4A 12    DJNZ  r04,rel12  ; 0F19 ; ???
		DB	4Ah,12h
;0F07  2  18 24    LD  r01,R24 
		DB	18h,24h
;0F09  1  1F       ------- 
		DB	1Fh
;0F0A  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#03
L0F0C:
;  2  02 13    ADD  r01,r03 
		DB	02h,13h
;0F0E  1  1F       ------- 
		DB	1Fh
;0F0F  3  9D 02 0F JP  GE,020F 
		DB	9Dh,02h,0Fh
;0F12  2  1C F7    LD   r01,#F7 
		DW	L1CF7
; >#04
L0F14:
;  2  02 0E    ADD  r00,r0E 
		DB	02h,0Eh
;0F16  1  1E       INC  r01 
		DB	1Eh
;0F17  3  ED 02 0F JP  NZ,020F 
		DB	0EDh,02h,0Fh
;0F1A  2  1C F1    LD   r01,#F1 
		DB	1Ch,0F1h
; >#05
L0F1C:
;  3  05 1A 20 ADD  @R20,R1A 
		DB	05h,1Ah,20h
;0F1F  3  05 02 0F ADD  @R0F,R02 
		DB	05h,02h,0Fh
;0F22  2  1C F7    LD   r01,#F7 
		DW	L1CF7
; >#06
L0F24:
;  3  06 1B 20 ADD 1B,#20 
		DB	06h,1Bh,20h
;0F27  3  05 02 0F ADD  @R0F,R02 
		DB	05h,02h,0Fh
;0F2A  2  1C F7    LD   r01,#F7 
		DW	L1CF7
; >#07
L0F2C:
;  2  02 14    ADD  r01,r04 
		DB	02h,14h
;0F2E  1  1E       INC  r01 
		DB	1Eh
;0F2F  3  15 00 10 ADC  @R10,R00 
		DB	15h,00h,10h
;0F32  1  1F       ------- 
		DB	1Fh
;0F33  2  2A 05    DJNZ  r02,rel05  ; 0F3A ; ???
		DB	2Ah,05h
;0F35  2  1A 1F    DJNZ  r01,rel1F  ; 0F56 ; ???
		DB	1Ah,1Fh
;0F37  2  FC 06    LD   r0F,#06 
		DB	0FCh,06h
;0F39  2  1B 1F    JR  LT,1F  ; 0F5A 
		DB	1Bh,1Fh
;0F3B  2  FC 02    LD   r0F,#02 
		DB	0FCh,02h
;0F3D  2  13 1F    ADC  r01,@r0F 
		DB	13h,1Fh
;0F3F  3  B4 08 0E XOR  R0E,R08 
		DB	0B4h,08h,0Eh
;0F42  3  1D EE 01 JP  LT,EE01 
		DB	1Dh,0EEh,01h
;0F45  2  11 20    RLC  @R20 
		DB	11h,20h
;0F47  2  4A C0    DJNZ  r04,relC0  ; 0F09 ; ???
		DB	4Ah,0C0h
;0F49  1  0F       ------- 
		DB	0Fh
; >#09
L0F4A:
;  2  0A 14    DJNZ  r00,rel14  ; 0F60 ; ???
		DB	0Ah,14h
;0F4C  1  1E       INC  r01 
		DB	1Eh
;0F4D  2  29 09    LD  R09,r02 
		DB	29h,09h
;0F4F  1  0E       INC  r00 
		DB	0Eh
;0F50  3  1D D7 00 JP  LT,D700 
		DB	1Dh,0D7h,00h
;0F53  1  0F       ------- 
		DB	0Fh
;0F54  2  1C F4    LD   r01,#F4 
		DB	1Ch,0F4h
; >#0A
L0F56:
;  2  00 10    DEC R10 
		DB	00h,10h
;0F58  1  1E       INC  r01 
		DB	1Eh
;0F59  3  56 14 18 AND  R14,#18 
		DB	56h,14h,18h
;0F5C  2  23 05    SUB  r00,@r05 
		DB	23h,05h
;0F5E  2  0B 14    JR  14  ; 0F74 
		DB	0Bh,14h
;0F60  1  1E       INC  r01 
		DB	1Eh
;0F61  3  66 0C 0E TCM  R0C,#0E 
		DB	66h,0Ch,0Eh
;0F64  3  1D D9 0B JP  LT,D90B 
		DB	1Dh,0D9h,0Bh
;0F67  1  0F       ------- 
		DB	0Fh
;0F68  1  1E       INC  r01 
		DB	1Eh
;0F69  3  66 00 10 TCM  R00,#10 
		DB	66h
; >#0B
L0F6A:
		DB	00h,10h
;0F6C  1  1E       INC  r01 
		DB	1Eh
;0F6D  3  56 0D 1A AND  R0D,#1A 
		DB	56h,0Dh,1Ah
;0F70  1  1F       ------- 
		DB	1Fh
;0F71  2  FC 0E    LD   r0F,#0E 
		DB	0FCh,0Eh
;0F73  2  1B 1F    JR  LT,1F  ; 0F94 ; ???
		DB	1Bh,1Fh
;0F75  2  FC 0B    LD   r0F,#0B 
		DB	0FCh,0Bh
;0F77  2  13 1F    ADC  r01,@r0F 
		DB	13h,1Fh
;0F79  3  AD 0F 0E JP  GT,0F0E 
		DB	0ADh,0Fh,0Eh
;0F7C  1  1E       INC  r01 
		DB	1Eh
;0F7D  2  E0 11    RR   R11 
		DB	0E0h,11h
;0F7F  3  14 1F 92 ADC  R92,R1F 
		DB	14h,1Fh,92h
;0F82  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#0C
L0F84:
;  2  00 10    DEC R10 
		DB	00h,10h
;0F86  1  1E       INC  r01 
		DB	1Eh
;0F87  3  56 10 14 AND  R10,#14 
		DB	56h,10h,14h
;0F8A  1  1E       INC  r01 
		DB	1Eh
;0F8B  3  35 0C 0E SBC  @R0E,R0C 
		DB	35h,0Ch,0Eh
;0F8E  3  1D EB 0A JP  LT,EB0A 
		DB	1Dh,0EB,0Ah
;0F91  1  0F       ------- 
		DB	0Fh
;0F92  1  1E       INC  r01 
		DB	1Eh
;0F93  1  2E       INC  r02 
		DB	2Eh
; >#0D
L0F94:
;  3  0D 1A 20 JP  1A20 
		DB	0Dh,1Ah,20h
;0F97  3  05 0B 0F ADD  @R0F,R0B 
		DB	05h,0Bh,0Fh
;0F9A  2  1C F7    LD   r01,#F7 
		DW	L1CF7
; >#0E
L0F9C:
;  1  0E       INC  r00 
		DB	0Eh
;0F9D  2  1B 20    JR  LT,20  ; 0FBF ; ???
		DB	1Bh,20H
;0F9F  3  05 0B 0F ADD  @R0F,R0B 
		DB	05h,0Bh,0Fh
;0FA2  2  1C F7    LD   r01,#F7 
		DW	L1CF7
; >#0F
L0FA4:
;  2  0B 0E    JR  0E  ; 0FB4 
		DB	0Bh,0Eh
;0FA6  1  1E       INC  r01 
		DB	1Eh
;0FA7  3  ED 0B 0F JP  NZ,0B0F 
		DB	0EDh,0Bh,0Fh
;0FAA  2  1C F1    LD   r01,#F1 
		DB	1Ch,0F1h
; >#10
L0FAC:
;  2  00 10    DEC R10 
		DB	00h,10h
;0FAE  1  1E       INC  r01 
		DB	1Eh
;0FAF  3  56 0A 14 AND  R0A,#14 
		DB	56h,0Ah,14h
;0FB2  1  1E       INC  r01 
		DB	1Eh
;0FB3  2  4B 10    JR  OV,10  ; 0FC5 ; ???
		DB	4Bh,10h
;0FB5  1  0E       INC  r00 
		DB	0Eh
;0FB6  3  1D EB 0A JP  LT,EB0A 
		DB	1Dh,0EBh,0Ah
;0FB9  1  0F       ------- 
		DB	0Fh
;0FBA  1  1E       INC  r01 
		DB	1Eh
;0FBB  1  2E       INC  r02 
		DB	2Eh
; >#11
L0FBC:
;2  0B 13    JR  13  ; 0FD1 
		DB	0Bh,13h
;0FBE  1  1F       ------- 
		DB	1Fh
;0FBF  2  99 0B    LD  R0B,r09 
		DB	99h,0Bh
;0FC1  1  0F       ------- 
		DB	0Fh
;0FC2  2  1C F7    LD   r01,#F7 
		DW	L1CF7
; >#12
L0FC4:
;  2  02 0E    ADD  r00,r0E 
		DB	02h,0Eh
;0FC6  3  24 30 02 SUB  R02,R30 
		DB	24h,30h,02h
;0FC9  2  19 0B    LD  R0B,r01 
		DB	19h,0bh
;0FCB  2  63 02    TCM  r00@r02 
		DB	63h,02h
;0FCD  2  10 
		DB	10h
;0FCE  24 4A	; L244A
		DB	24h,04Ah
;0FD0  22
		DB	22h
;0FD1  2  13 24    ADC  r02,@r04 
		DB	13h,24h
;0FD3  3  56 24 12 AND  R24,#12 
		DB	56h,24h,12h
;0FD6  3  24 5E 23 SUB  R23,R5E 
		DB	24h,5Eh,23h
;0FD9  3  14 24 56 ADC  R56,R24 
		DB	14h,24h,56h
;0FDC  2  02 15    ADD  r01,r05 
		DB	02h,15h
;0FDE  3  24 2A 13 SUB  R13,R2A 
		DB	24h,2Ah,13h
;0FE1  2  1C 24    LD   r01,#24 
		DB	1Ch,24h
;0FE3  3  14 02 0F ADC  R0F,R02 
		DB	14h,02h,0Fh
;0FE6  3  24 30 00 SUB  R00,R30 
		DB	24h,30h
; >#12
L0FE8:
		DB	00h
;0FE9  2  10 1E    RLC  R1E 
		DB	10h,1Eh
;0FEB  3  56 15 1C AND  R15,#1C 
		DB	56h,15h,1Ch
;0FEE  2  23 11    SUB  r01,@r01 
		DB	23h,11h
;0FF0  2  21 1D    INC  @R1D 
		DB	21h,1Dh
;0FF2  2  20 D4    INC  RD4 
		DB	20h,0D4h
;0FF4  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#13
L0FF6:
;  2  00 10    DEC R10 
		DB	00h,10h
;0FF8  3  24 DD 15 SUB  R15,RDD 
		DB	24h,0DDh,15h
;0FFB  2  1C 23    LD   r01,#23 
		DB	1Ch,23h
;0FFD  2  11 17    RLC  @R17 
		DB	11h,17h
;0FFF  3  14 23 7A ADC  R7A,R23 
		DB	14h,23h,7Ah
;1002  3  16 0E 23 ADC  R0E,#23 
		DB	16h,0Eh,23h
;1005  2  50 C0    POP  RC0 
		DB	50h,0C0h
;1007  1  0F       ------- 
		DB	0Fh
; >#13
L1008:
;  3  16 10 24 ADC  R10,#24 
		DB	16h,10h,24h
;100B  3  DD 15 1C JP  PL,151C 
		DB	0DDh,15h,1Ch
;100E  2  23 11    SUB  r01,@r01 
		DB	23h,11h
;1010  3  17 14 23 ADC  @R14,#23 
		DB	17h,14h,23h
;1013  2  7A 16    DJNZ  r07,rel16  ; 102B ; ???
		DB	7Ah,16h
;1015  1  0E       INC  r00 
		DB	0Eh
;1016  2  23 61    SUB  r06,@r01 
		DB	23h,61h
;1018  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#14
L101A:
;  2  00 10    DEC R10 
		DB	00h,10h
;101C  3  24 DD 15 SUB  R15,RDD 
		DB	24h,0DDh,15h
;101F  2  1C 23    LD   r01,#23 
		DB	1Ch,23h
;1021  2  11 17    RLC  @R17 
		DB	11h,17h
;1023  2  13 23    ADC  r02,@r03 
		DB	13h,23h
;1025  2  B9 18    LD  R18,r0B 
		DB	0B9h,18h
;1027  3  14 
		DB	14h
;1028 23 ED ; L23ED 
		DB	23h,0EDh
;102A  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#15
L102C:
;  2  00 10    DEC R10 
		DB	00h,10h
;102E  3  24 DD 15 SUB  R15,RDD 
		DB	24h,0DDh,15h
;1031  2  1C 23    LD   r01,#23 
		DB	1Ch,23h
;1033  2  11 15    RLC  @R15 
		DB	11h,15h
;1035  3  14 23 29 ADC  R29,R23 
		DB	14h,23h,29h
;1038  2  18 13    LD  r01,R13 
		DB	18h,13h
;103A  2  23 F5    SUB  r0F,@r05 
		DB	23h,0F5h
;103C  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#16
L103E:
;  2  00 10    DEC R10 
		DB	00h,10h
;1040  1  1E       INC  r01 
		DB	1Eh
;1041  3  56 21 1D AND  R21,#1D 
		DB	56h,21h,1Dh
;1044  2  20 D4    INC  RD4 
		DB	20h,0D4h
;1046  2  1A 14    DJNZ  r01,rel14  ; 105C  ;???
		DB	1Ah,14h
;1048  2  21 15    INC  @R15 
		DB	21h,15h
;104A  2  19 13    LD  R13,r01 
		DB	19h,13h
;104C  2  21 01    INC  @R01 
		DB	21h,01h
;104E  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#17
L1050:
;  2  00 10    DEC R10 
		DB	00h,10h
;1052  1  1E       INC  r01 
		DB	1Eh
;1053  3  56 21 1D AND  R21,#1D 
		DB	56h,21h,1Dh
;1056  2  20 D4    INC  RD4 
		DB	20h,0D4h
;1058  2  1C 14    LD   r01,#14 
		DB	1Ch,14h
;105A  2  21 90    INC  @R90 
		DB	21h,90h
;105C  2  1B 0E    JR  LT,0E  ; 106C 
		DB	1Bh,0Eh
;105E  2  21 6B    INC  @R6B 
		DB	21h,6Bh
;1060  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#18
L1062:
;  2  00 10    DEC R10 
		DB	00h,10h
;1064  1  1E       INC  r01 
		DB	1Eh
;1065  3  56 21 1D AND  R21,#1D 
		DB	56h,21h,1Dh
;1068  2  20 D4    INC  RD4 
		DB	20h,0D4h
;106A  2  1C 14    LD   r01,#14 
		DB	1Ch,14h
;106C  2  21 90    INC  @R90 
		DB	21h,90h
;106E  2  1B 0E    JR  LT,0E  ; 107E ; ???
		DB	1Bh,0Eh
;1070  2  21 7B    INC  @R7B 
		DB	21h,7Bh
;1072  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#19
L1074:
;  2  00 10    DEC R10 
		DB	00h,10h
;1076  1  1E       INC  r01 
		DB	1Eh
;1077  3  56 21 1D AND  R21,#1D 
		DB	56h,21h,1Dh
;107A  2  20 D4    INC  RD4 
		DB	20h,0D4h
;107C  2  1C 13    LD   r01,#13 
		DB	1Ch,13h
;107E  2  21 CE    INC  @RCE 
		DB	21h,0CEh
;1080  3  1D 14 21 JP  LT,1421 
		DB	1Dh,14h,21h
;1083  1  FE       INC  r0F 
		DB	0FEh
;1084  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#1A
L1086:
;  2  00 10    DEC R10 
		DB	00h,10h
;1088  1  1E       INC  r01 
		DB	1Eh
;1089  3  56 21 1D AND  R21,#1D 
		DB	56h,21h,1Dh
;108C  2  20 D4    INC  RD4 
		DB	20h,0D4h
;108E  1  1F       ------- 
		DB	1Fh
;108F  3  14 22 3F ADC  R3F,R22 
		DB	14h,22h,3Fh
;1092  1  1E       INC  r01 
		DB	1Eh
;1093  1  0E       INC  r00 
		DB	0Eh
;1094  2  22 15    SUB  r01,r05 
		DB	22h,15h
;1096  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#1A
L1098:
;  2  00 10    DEC R10 
		DB	00h,10h
;109A  1  1E       INC  r01 
		DB	1Eh
;109B  3  56 21 1D AND  R21,#1D 
		DB	56h,21h,1Dh
;109E  2  20 D4    INC  RD4 
		DB	20h,0D4h
;10A0  1  1F       ------- 
		DB	1Fh
;10A1  3  14 22 3F ADC  R3F,R22 
		DB	14h,22h,3Fh
;10A4  1  1E       INC  r01 
		DB	1Eh
;10A5  1  0E       INC  r00 
		DB	0Eh
;10A6  2  22 25    SUB  r02,r05 
		DB	22h,25h
;10A8  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#1B
L10AA:
;  1  1F       ------- 
		DB	1Fh
;10AB  2  19 22    LD  R22,r01 
		DB	19h,22h
;10AD  2  AA 00    DJNZ  r0A,rel00  ; 10AF ; ???
		DB	0AAh,00h
;10AF  2  10 1E    RLC  R1E 
		DB	10h,1Eh
;10B1  3  56 21 1D AND  R21,#1D 
		DB	56h,21h,1Dh
;10B4  2  22 D3    SUB  r0D,P3 
		DB	22h,0D3h
;10B6  2  21 14    INC  @R14 
		DB	21h,14h
;10B8  2  22 B8    SUB  r0B,r08 
		DB	22h,0B8h
;10BA  2  20 0E    INC  R0E 
		DB	20h,0Eh
;10BC  2  22 9A    SUB  r09,r0A 
		DB	22h,9Ah
;10BE  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#1C
L10C0:
;  2  00 10    DEC R10 
		DB	00h,10h
;10C2  1  1E       INC  r01 
		DB	1Eh
;10C3  3  56 21 1D AND  R21,#1D 
		DB	56h,21h,1Dh
;10C6  2  22 D3    SUB  r0D,r03 
		DB	22h,0D3h
;10C8  2  21 14    INC  @R14 
		DB	21h,14h
;10CA  2  22 B8    SUB  r0B,r08 
		DB	22h,0B8h
;10CC  2  20 0E    INC  R0E 
		DB	20h,0Eh
;10CE  2  22 A4    SUB  r0A,r04 
		DB	22h,0A4h
;10D0  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#1D
L10D2:
;  2  21 1D    INC  @R1D 
		DB	21h,1Dh
;10D4  2  20 D4    INC  RD4 
		DB	20h,0D4h
;10D6  2  00 10    DEC R10 
		DB	00h,10h
;10D8  1  1E       INC  r01 
		DB	1Eh
;10D9  3  56 21 13 AND  R21,#13 
		DB	56h,21h,13h
;10DC  2  20 DE    INC  RDE 
		DB	20h,0DEh
;10DE  2  19 14    LD  R14,r01 
		DB	19h,14h
;10E0  2  20 F3    INC  RF3 
		DB	20h,0F3h
;10E2  2  C0 0F    RRC  R0F 
		DB	0C0h,0Fh
; >#1E
L10E4:
;  2  22 13    SUB  r01,r03 
		DB	22h,13h
		
;10E6  3  24 56 
		DW	L2456
; 02 SUB  R02,R56 
;10E9  1  0F       ------- 
		DW	020Fh
;10EA  3  24 30 
		DW	L2430
; >#1F
L10EC:;     23 14
		DW	L2314
;10EE     24 56
		DW	L2456
;10F0  2  02 0F    ADD  r00,r0F 
		DW	020Fh
;10F2  3  24 30 
		DW	L2430
; >#20
L10F4:
;24 SUB  R24,R30 
;10F5  2  12
		DW	L2412 
;24    ADC  r02,r04 
;10F7  1  5E       INC  r05 
		DW	L245E
;10F8  2  02 0F    ADD  r00,r0F 
		DW	020Fh	; incorrect entry point
;10FA  3  24 30 
		DW	L2430

;		ORG	10FCh
; Lookup procedure
; in: r0A=area number
;     r0B=position number from selected region
; out: r0C, r0D - data from selected position
L10FC:
;	2  70 EB    
		PUSH r11
;  10FE  2  CC 11    
		LD   r12,#11h ; HIGH L111D
;  1100  2  DC 1D    
		LD   r13,#1Dh ; LOW L111D
;  1102  3  90 EA    
		RL   r10
;  1104  2  02 DA    
		ADD  r13,r10
;  1106  3  16 EC 00 
		ADC  r12,#00h
;  1109  2  C2 AC    
		LDC  r10,@rr12 ; ok
;  110B  2  A0 EC    
		INCW rr12
;  110D  2  C2 BC    
		LDC  r11,@rr12 ; ok
;  110F  2  50 EC    
		POP  r12
;  1111  2  02 BC    
		ADD  r11,r12
;  1113  3  16 EA 00 
		ADC  r10,#00h
;  1116  2  C2 CA    
		LDC  r12,@rr10  ; ok
;  1118  2  A0 EA    
		INCW rr10
;  111A  2  C2 DA    
		LDC  r13,@rr10 ; ok
;-----------------IRQ 2,3--------------------------
L111C:
;1  AF       
		RET

; ROM DATA AREA !!!
L111D:
;2  11 39   ; #00 
		DW	L1139	; - set of digits
; 111F  2  11 F3    ; #01 
		DW	L11F3
; 1121  2  12 59    ; #02 
		DW	L1259
; 1123  2  12 0F    ; #03 
		DW	L120F
; 1125  2  11 99    ; #04 
		DW	L1199
; 1127  2  11 D7    ; #05 
		DW	L11D7
; 1129  2  11 E1    ; #06 RLC  @RE1 
		DW	L11E1
; 112B  2  11 E3    ; #07 RLC  @RE3 
		DW	L11E3
; 112D  2  11 E5    ; #08 RLC  @RE5 
		DW	L11E5
; 112F  2  11 E7    ; #09 L11E7\
		DW	L11E7
; 1131  2  00 00    ; #0A ????
		DW	0000h
; 1133  2  11 59    ; #0B L1159
		DW	L1159
; 1135  2  11 49    ; #0C L1149 - set of hex digits for LED
		DW	L1149
; 1137  2  12 03    ; #0D L1203
		DW	L1203

; INDEXED ADDRESSING TABLE #00
L1139:
;	3F    ; '0'
		DB	3Fh
; 113A  30    ; '1'
		DB	30h
; 113B  5B    ; '2'
		DB	5Bh
; 113C  79    ; '3'
		DB	79h
; 113D  74    ; '4'
		DB	74h
; 113E  6D    ; '5'
		DB	6Dh
; 113F  6F    ; '6'
		DB	6Fh
; 1140  38    ; '7'
		DB	38h
; 1141  7F    ; '8'
		DB	7Fh
; 1142  7D    ; '9'
		DB	7Dh
; 1143  0F    ; 'C'
		DB	0Fh
; 1144  5C    ; 'o' (upper)
		DB	5Ch
; 1145  00    ; ' '
		DB	00h
; 1146  40    ; '-'
		DB	40h
; 1147  7E    ; 'A'
		DB	7Eh
; 1148  5E    ; 'P'
		DB	5Eh

; INDEXED ADDRESSING TABLE #0C
L1149:
;	3F  ; '0'
		DB	3Fh
; 114A  30  ; '1'
		DB	30h
; 114B  5B  ; '2'
		DB	5Bh
; 114C  79  ; '3'
		DB	79h
; 114D  74  ; '4'
		DB	74h
; 114E  6D  ; '5'
		DB	6Dh
; 114F  6F  ; '6'
		DB	6Fh
; 1150  38  ; '7'
		DB	38h
; 1151  7F  ; '8'
		DB	7Fh
; 1152  7D  ; '9'
		DB	7Dh
; 1153  7E  ; 'A'
		DB	7Eh
; 1154  67  ; 'b'
		DB	67h
; 1155  0F  ; 'C'
		DB	0Fh
; 1156  73  ; 'd'
		DB	73h
; 1157  4F  ; 'E' 
		DB	4Fh
; 1158  4E  ; 'F'
		DB	4Eh

; INDEXED ADDRESSING
L1159:
;	00  ; ' '
		DB	00h
; 115A  6D  ; '5'
		DB	6Dh
; 115B  23  ; 'u'
		DB	23h
; 115C  62  ; 'n'
		DB	62h
; 115D  1E  ; far similar to big 'R'
		DB	1Eh
; 115E  3C  ;
		DB	3Ch
; 115F  63    LD   r3,#63 
		DB	63h
;1160  2  62
		DB	62h
; 08    TCM  r00,r08 
		DB	08h
;1162  1  0E       INC  r00 
		DB	0Eh
;1163  2  23 
		DB	23h
;1164 4F  ; 'E'
		DB	4Fh
;1165  3  27 33 
		DB	27h,33h
;1167 4F  ; 'E'
		DB	4Fh
;1168  2  73 08    TM   r00,@r08 
		DB	73h,08h
;116A  1  0E       INC  r00 
		DB	0Eh
;116B  3  66 23 00 TCM  R23,#00 
		DB	66h,23h,00h
;116E  4E  ; 'F'
		DB	4Eh
;116F  42  ; 'r'
		DB	42h
;1170  02  ; lower part of 'l'
		DB	02h
;1171  00  ; ' '
		DB	00h
;1172  6D  ; '5'
		DB	6Dh
;1173  2  7B 47    JR  C,47  ; 11BC ; ???
		DB	7Bh,47h
;1175  2  00 7E    DEC R7E 
		DB	00h,7Eh
;1177  07  ; 'L'
		DB	07h
;1178  07  ; 'L'
		DB	07h
;1179  00  ; ' '
		DB	00h
;117A  1  7E       INC  r07 
		DB	7Eh
;117B  2  62 62    TCM  r06,r02 
		DB	62h,62h
;117D  2  00 5E    DEC R5E 
		DB	00h,5Eh
;117F  2  62 62    TCM  r06,r02 
		DB	62h,62h
;1181  1  4F       WDH 
		DB	4Fh
;1182  2  40 00    DA  R00 
		DB	40h,00h
;1184  2  00 0F    DEC R0F 
		DB	00h,0Fh
;1186  3  66 00 00 TCM  R00,#00 
		DB	66h,00h,00h
;1189  2  00 00    DEC R00 
		DB	00h,00h
;118B  3  76 06 4E TM   R06,#4E 
		DB	76h,06h,4Eh
;118E  3  37 07 07 SBC  @R07,#07 
		DB	37h,07h,07h
;1191  1  0F       ------- 
		DB	0Fh
;1192  2  42 73    OR   r07,r03 
		DB	42h,73h
;1194  3  47 5E 4F OR  @R5E,#4F 
		DB	47h,5Eh,4Fh
;1197  2  00 00    DEC R00 
		DB	00h,00h

; INDEXED ADDRESSING TABLE #04
L1199:
;	01 66
		DW	L0166
;119B  01 AB
		DW	L01AB
;119D  2  02 0D    ; 
		DW	L020D
;119F  2  02 90    ; L0290
		DW	L0290
;11A1  2  02 90    
		DW	L0290
;11A3  2  02 90     
		DW	L0290
;11A5  2  02 90    
		DW	L0290
;11A7  2  02 90     
		DW	L0290
;11A9  2  02 90     
		DW	L0290
;11AB  2  02 90     
		DW	L0290
;11AD  2  02 90     
		DW	L0290
;11AF  2  02 90     
		DW	L0290
;11B1  2  11 1C    RLC  @R1C 
		DW	L111C	; Points to RET
;11B3  2  11 1C    RLC  @R1C 
		DW	L111C	; Points to RET
;11B5  2  11 1C    RLC  @R1C 
		DW	L111C	; Points to RET
;11B7  3  05 F5
		DW	L05F5 
;11 ADD  @R11,PRE0 
;11BA  2  1C 
		DW	L111C	; Points to RET
;11BB 04    LD   r01,#04 
;11BC  2  6B
		DW	L046B	; seems wrong entry
;11BD 04    JR  Z,04  ; 11C2 
;11BE  2  68 
		DW	L0468
;04    LD  r06,R04 
;11C0  1  6E       INC  r06 
		DW	L046E
;11C1  1  0E       INC  r00 
;11C2  1  8E       INC  r08 
		DW	L0E8E
;11C3  3  04 65 
		DW	L0465
;0E ADD  R0E,R65 
;11C6  3  86 
		DW	L0E86
;03 B0 ------- 
		DW	L03B0
;11C9  2  03 D1    ADD  r0D,@r01 
		DW	L03D1
;11CB  2  11 1C    RLC  @R1C 
		DW	L111C	; Points to RET
;11CD  3  04 2C 
		DW	L042C
;04 ADD  R04,R2C 
;11D0  2  41
		DW	L0441
;0E    DA  @R0E 
;11D2  2  40 
		DW	L0E40
;0E    DA  R0E 
;11D4  1  6E       INC  r06 
		DW	L0E6E
;11D5  1  0E       INC  r00 
;11D6  3  75 
		DW	L0E75

; INDEXED ADDRESSING TABLE #05
L11D7:
;02 B0  
		DW	L02B0
; 11D9  20 6E  ; DW L206E
		DW	L206E
; 11DB  20 73  ; 
		DW	L2073
; 11DD  20 81    
		DW	L2081
; 11DF  20 99    
		DW	L2099

; INDEXED ADDRESSING #06
L11E1:
;2  20 C9
		DW	L20C9
; INDEXED ADDRESSING #07
L11E3:
;2  1C F7
		DW	L1CF7
; INDEXED ADDRESSING #08
L11E5:
;3  06 53 
		DW	L0653
; INDEXED ADDRESSING #09
L11E7:
;	00 FC
		DW	T00FC
; 11E9  07 E2  ; 
		DW T07E2 ; seems ok
; 11EB  07 EB  ; 
		DW T07EB ; seems ok
; 11ED  08 07  ; 
 		DW T0807 ; seems ok
; 11EF  08 45  ; 
		DW T0845 ; seems ok
; 11F1  08 85  ; 
		DW T0885 ;

; INDEXED ADDRESSING TABLE #01
L11F3:
;2  0B 96   ; 
		DW	L0B96
;11F5  2  08 AB    ; 
		DW	L08AB
;11F7  2  1A DF    ; 
		DW	L1ADF
;11F9  2  20 6E    ; 
		DW	L206E
;11FB  2  20 3E    ; 
		DW	L203E
;11FD  3  24 36    ; 
		DW	L2436
;11FF     1E SUB  R1E,R36 
;1200   F2 
		DB	1Eh,0F2h
;00    ------- 
;1202    0C 
		DB	00h,0Ch

; INDEXED ADDRESSING
L1203: 
;07
; 1204 32 
		DW	L0732
; 1205 07
; 1206 37
		DW	L0737
; 1207 07
; 1208 37
		DW	L0737
; 1209 07
; 120A 70
		DW	L0770
; 120B 11
; 120C 1C
		DW	L111C	; IRQ2 handler
; 120D 07
; 120E B6
		DW	L07B6 

; INDEXED ADDRESSING
L120F:
;	0E C2 XOR  R0E,#C2 
		DW	0EC2h
;1211  1  0E       INC  r00 
;1212  3  D4 
		DW	0ED4h
;0E DE CALL @rr0E 
		DW	0EDEh
;1215  1  0F       ------- 
;1216  2  0C 
		DW	0F0Ch
;0F    LD   r00,#0F 
;1218  3  14 
		DW	0F14h
;0F 1C ADC  R1C,R0F 
		DW	0F1Ch
;121B  1  0F       ------- 
;121C  3  24 
		DW	0F24h
;0F 2C SUB  R2C,R0F 
		DW	0F2Ch
;121F  1  0F       ------- 
;1220  2  2C 
		DW	0F2Ch
;0F    LD   r02,#0F 
;1222  2  4A 
		DW	0F4Ah
;0F    DJNZ  r04,rel0F  ; 1233 ; ???
;1224  3  56 
		DW	0F56h
;	0F 6A AND  R0F,#6A 
		DW	0F6Ah
;1227  1  0F       ------- 
;1228  3  84 
		DW	0F84h
;0F 94 ------- 
		DW	0F94h
;122B  1  0F       ------- 
;122C  2  9C 
		DW	0F9Ch
;0F    LD   r09,#0F 
;122E  3  A4 
		DW	0FA4h
;0F AC CP  RAC,R0F 
		DW	0FACh
;1231  1  0F       ------- 
;1232  2  BC 
		DW	0FBCh
;0F    LD   r0B,#0F 
;1234  3  C4 
		DW	0FC4h
;0F E0 ------- 
		DW	0FE0h
;1237  1  0F       ------- 
;1238  2  E8 
		DW	0FE8h
;0F    LD  r0E,R0F 
;123A  3  F6 
		DW	0FF6h
;10 08 ------- 
		DW	1008h
;123D  2  10 1A    RLC  R1A 
		DW	101Ah
;123F  2  10 2C    RLC  R2C 
		DW	102Ch
;1241  2  10 3E    RLC  R3E 
		DW	103Eh
;1243  2  10 50    RLC  R50 
		DW	1050h
;1245  2  10 62    RLC  R62 
		DW	1062h
;1247  2  10 74    RLC  R74 
		DW	1074h
;1249  2  10 86    RLC  R86 
		DW	1086h
;124B  2  10 98    RLC  R98 
		DW	1098h
;124D  2  10 AA    RLC  RAA 
		DW	10AAh
;124F  2  10 C0    RLC  RC0 
		DW	10C0h
;1251  2  10 D2    RLC  RD2 
		DW	10D2h
;1253  2  10 E4    RLC  RE4 
		DW	10E4h
;1255  2  10 EC    RLC  REC 
		DW	10ECh
;1257  2  10 F4    RLC  RF4 
		DW	10F4h

;	ORG	1259h
; INDEXED ADDRESSING
L1259:
;  1  FF       NOP 
		DB	0FFh
;125A  2  03 11    ADD  r01,@r01 
		DB	03h,11h
;125C  2  09 1B    LD  R1B,r00 
		DB	09h,1Bh
;125E  3  06 14 10 ADD 14,#10 
		DB	06h,14h,10h
;1261  2  18 01    LD  r01,R01 
		DB	18h,01h
;1263  3  16 07 1D ADC  R07,#1D 
		DB	16h,07h,1Dh
;1266  3  04 13 15 ADD  R15,R13 
		DB	04h,13h,15h
;1269  2  19 02    LD  R02,r01 
		DB	19h,02h
;126B  3  17 08 1A ADC  @R08,#1A 
		DB	17h,08h,1Ah
;126E  3  05 12 00 ADD  @R00,R12 
		DB	05h,12h,00h
;1271  2  90 9B    RL  R9B 
		DB	90h,9Bh
;1273  2  9A FF    DJNZ  r09,relFF  ; 1274  ???
		DB	9Ah,0FFh
;1275  2  1C FF    LD   r01,#FF 
		DB	1Ch,0FFh
;1277  1  FF       NOP 
		DB	0FFh
;1278  1  FF       NOP 
		DB	0FFh

;		ORG	1279h
;-----------------IRQ 1--------------------------
; Encoded data processing

L1279:
;3  56 F1 03 
		AND  TMR,#03h
;127C  3  56 FB FD 
		AND  IMR,#0FDh ; disable IRQ1
;127F  3  E6 F3 12 
		LD   PRE1,#12h
;1282  3  76 66 02 
		TM   66h,#02h
;1285  3  ED 24 FF 
		JP  NZ,L24FF
;1288  3  E6 F2 41 
		LD   T1,#41h
;128B  3  46 F1 0C 
		OR   TMR,#0Ch
;128E  2  8B 1B    
		JR  L12AB

;-----------------IRQ 5--------------------------
; T1 Timer interrupt handler
L1290:
;3  56 F1 03 
		AND  TMR,#03h
;1293  2  31 00    
		SRP  #00h ; select registers 00..0F
;1295  1  FF       
		NOP
;1296  1  FF       
		NOP
;1297  2  30 56    
		JP  @56h

; IRQ 1 handler
L1299:
;3  D6 15 42 
		CALL L1542
;129C  3  E6 F2 D0 
		LD   T1,#0D0h
;129F  3  46 F1 0C 
		OR   TMR,#0Ch
;12A2  3  46 36 04 
		OR   36h,#04h
;12A5  3  E6 55 14 
		LD   55h,#14h
;12A8  3  8D 13 D3 
		JP  L13D3

; IRQ 1 handler (continued)
L12AB:
;	3  D6 15 42 
		CALL L1542
;12AE  2  9C 09    
		LD   r9,#09h
;12B0  3  E6 F3 12 
		LD   PRE1,#12h
;12B3  3  E6 F2 48 
		LD   T1,#48h
;12B6  3  56 FA DB 
		AND  IRQ,#0DBh ; reset IRQ5, IRQ2
;12B9  3  46 F1 2C 
		OR   TMR,#2Ch
L12BC:
;3  76 FA 04 
		TM   IRQ,#04h ; check for IRQ2
;12BF  2  EB 0B    
		JR  NZ,L12CC 
;12C1  2  9A F9    
		DJNZ  r9,L12BC 
;12C3  3  56 F1 03 
		AND  TMR,#03h
;12C6  3  E6 F2 40 
		LD   T1,#40h
;12C9  3  46 F1 0C 
		OR   TMR,#0Ch
L12CC:
;3  66 3A 30 
		TCM  3Ah,#30h
;12CF  2  EB 05    
		JR  NZ,L12D6
;12D1  3  46 02 04 
		OR   02h,#04h
;12D4  2  8B 03   
		JR  L12D9 

L12D6:
;  3  56 02 FB 
		AND  02h,#0FBh
L12D9:
;3  D6 15 42 
		CALL L1542
;12DC  3  56 FA DB 
		AND  IRQ,#0DBh ; reset IRQ5, IRQ2
;12DF  3  76 39 01 
		TM   39h,#01h
;12E2  2  6B 19    
		JR  Z,L12FD
;12E4  3  66 3A 30 
		TCM	3Ah,#30h
;12E7  2  EB 14    
		JR  NZ,L12FD
;12E9  3  56 39 FE 
		AND  39h,#0FEh
;12EC  3  E6 F2 2B 
		LD   T1,#2Bh
;12EF  3  46 F1 0C 
		OR   TMR,#0Ch
;12F2  3  46 35 C0 
		OR   35h,#0C0h
;12F5  3  46 33 40 
		OR   33h,#40h
;12F8  2  B0 32    
		CLR  32h
;12FA  3  8D 13 DC 
		JP  L13DC

L12FD:
;3  E6 F3 07 
		LD   PRE1,#07h
;1300  3  E6 F2 34 
		LD   T1,#34h
;1303  3  46 F1 AC 
		OR   TMR,#0ACh
;1306  2  9C 08    
		LD   r9,#08h
L1308:
;  76 FA 04 
		TM   IRQ,#04h ; check for IRQ2
;130B  2  EB 0E    
		JR  NZ,L131B 
;130D  2  9A F9    
		DJNZ  r9,L1308
;130F  3  56 F1 03 
		AND  TMR,#03h
;1312  3  E6 F2 AA 
		LD   T1,#0AAh
;1315  3  46 F1 0C 
		OR   TMR,#0Ch
;1318  3  8D 13 D3 
		JP  L13D3

L131B:
;3  46 E8 08 
		OR   r8,#08h
;131E  2  92 8E    
		LDE  @rr14,r8 ;
;1320  3  E4 51 45 
		LD   45h,51h
;1323  2  AC 46    
		LD   r10,#46h
;1325  2  48 FB    
		LD  r4,IMR
;1327  3  E6 FB 20 
		LD   IMR,#20h ; enable IRQ5
;132A  2  98 02    
		LD  r9,02h 
;132C  3  E6 56 13 
		LD   56h,#13h
;132F  3  E6 57 39 
		LD   57h,#39h
;1332  2  CC 80    
		LD   r12,#80h
;1334  2  DC 03    
		LD   r13,#03h
;1336  1  9F       
		EI
L1337:
;  2  8B FE    
		JR  L1337 ; Waiting for IRQ5
;1339  2  C3 AC    
		LDCI @r10,@rr12 ; ok
;133B  2  00 ED    
		DEC r13
;133D  1  EF       
		CCF
;133E  2  C3 AC    
		LDCI @r10,@rr12 ; ok
;1340  3  46 02 01 
		OR   02h,#01h
;1343  2  00 ED    
		DEC r13
;1345  2  C3 AC    
		LDCI @r10,@rr12 ; ok
;1347  2  00 ED    
		DEC r13
;1349  1  FF       
		NOP
;134A  2  C3 AC    
		LDCI @r10,@rr12 ; ok
;134C  2  00 ED    
		DEC r13
;134E  2  99 02    
		LD  02h,r9
;1350  2  C3 AC    
		LDCI @r10,@rr12 ; ok
;1352  2  00 ED    
		DEC r13
;1354  3  56 F1 03 
		AND  TMR,#03h
;1357  2  C3 AC    
		LDCI @r10,@rr12 ; ok
;1359  3  06 FF 03 
		ADD SPL,#03h
;135C  2  49 FB    
		LD  IMR,r4 ; enable/disable IRQs
;135E  3  E6 F2 5D 
		LD   T1,#5Dh
;1361  3  46 F1 0C 
		OR   TMR,#0Ch
;1364  2  CC 40    
		LD   r12,#40h
;1366  2  DC 5A    
		LD   r13,#5Ah
;1368  2  82 BC    
		LDE  r11,@rr12
;136A  3  B6 EB A0 
		XOR  r11,#0A0h
;136D  2  48 46    
		LD  r4,46h
;136F  2  B2 4B    
		XOR  r4,r11
;1371  3  76 E4 E0 
		TM   r4,#0E0h
;1374  2  EB 5B    
		JR  NZ,L13D1
;1376  2  48 4B    
		LD  r4,4Bh
;1378  2  F0 E4    
		SWAP r4
;137A  2  10 E4    
		RLC  r4
;137C  2  10 32    
		RLC  32h
;137E  2  48 49    
		LD  r4,49h
;1380  2  60 E4    
		COM  r4
;1382  3  A4 47 E4 
		CP  r4,47h
;1385  2  EB 4C    
		JR  NZ,L13D3 
;1387  2  48 4A    
		LD  r4,4Ah
;1389  2  60 E4    
		COM  r4
;138B  3  A4 48 E4 
		CP  r4,48h
;138E  2  EB 43    
		JR  NZ,L13D3
;1390  2  48 46    
		LD  r4,46h
;1392  2  F0 E4    
		SWAP r4
;1394  3  B4 46 E4 
		XOR  r4,46h
;1397  3  B4 4B E4 
		XOR  r4,4Bh
;139A  3  56 E4 F0 
		AND  r4,#0F0h
;139D  2  EB 05    
		JR  NZ,L13A4
;139F  3  56 5E 7F 
		AND  5Eh,#7Fh
;13A2  2  8B 28    
		JR  L13CC

L13A4:
;2  DC 5C    
		LD   r13,#5Ch
;13A6  2  82 9C    
		LDE  r9,@rr12
;13A8  2  B2 49    
		XOR  r4,r9
;13AA  3  56 E4 F0 
		AND  r4,#0F0h
;13AD  2  F0 E4    
		SWAP r4
;13AF  2  AC 15    
		LD   r10,#15h
;13B1  2  BC 5A    
		LD   r11,#5Ah
;13B3  2  02 B4    
		ADD  r11,r4
;13B5  3  16 EA 00 
		ADC  r10,#00h
;13B8  2  82 4A    
		LDE  r4,@rr10
;13BA  3  76 E4 FC 
		TM   r4,#0FCh
;13BD  2  EB 14    
		JR  NZ,L13D3
;13BF  2  49 10    
		LD  10h,r4
;13C1  3  46 33 04 
		OR   33h,#04h

L13C4:
;3  76 10 03 
		TM   10h,#03h
;13C7  2  EB 13    
		JR  NZ,L13DC
;13C9  3  B6 35 C0 
		XOR  35h,#0C0h
L13CC:
;  3  56 33 FB 
		AND  33h,#0FBh
;13CF  2  8B 0B    
		JR  L13DC

L13D1:;  2  B0 32    
		CLR  32h
L13D3:
;  3  76 33 04 
		TM   33h,#04h
;13D6  2  6B 04    
		JR  Z,L13DC
;13D8  2  00 10    
		DEC 10h
;13DA  2  8B E8    
		JR  L13C4
; IRQ 1 handler
L13DC:
;  3  D6 15 42 
		CALL L1542
;13DF  3  46 03 40 
		OR   P3,#40h	; P3
;13E2  3  56 FA DB 
		AND  IRQ,#0DBh ; reset IRQ5, IRQ2
;13E5  3  E6 F3 07 
		LD   PRE1,#07h
;13E8  3  E6 F2 32 
		LD   T1,#32h
;13EB  2  5C 2C    
		LD   r5,#2Ch
;13ED  3  66 3A 30 
		TCM  3Ah,#30h
;13F0  2  EB 0A    
		JR  NZ,L13FC
;13F2  3  46 E5 80 
		OR   r5,#80h
;13F5  2  82 4E    
		LDE  r4,@rr14
;13F7  3  46 E8 40 
		OR   r8,#40h
;13FA  2  92 8E    
		LDE  @rr14,r8 ;

L13FC:
;  3  44 E5 F1 
		OR   TMR,r5
;13FF  2  9C 08    
		LD   r9,#08h
L1401:
;  3  76 FA 04 
		TM   IRQ,#04h ; check for IRQ2
;1404  2  EB 0B    
		JR  NZ,L1411
;1406  2  9A F9    
		DJNZ  r9,L1401 
;1408  3  56 F1 83 
		AND  TMR,#83h
;140B  3  E6 F2 08 
		LD   T1,#08h
;140E  3  46 F1 0C 
		OR   TMR,#0Ch
L1411:
;3  56 FA FB 
		AND  IRQ,#0FBh ; reset IRQ2
;1414  2  82 4E    
		LDE  r4,@rr14
;1416  3  56 E8 57 
		AND  r8,#57h
;1419  3  76 33 40 
		TM   33h,#40h
;141C  2  6B 08    
		JR  Z,L1426
;141E  3  76 35 40 
		TM   35h,#40h
;1421  2  6B 03    
		JR  Z,L1426
;1423  3  46 E8 20 
		OR   r8,#20h
L1426:
;  2  92 8E    
		LDE  @rr14,r8 ;
L1428:
;  3  76 FA 20 
		TM   IRQ,#20h ; check for IRQ5
;142B  2  6B FB    
		JR  Z,L1428 
;142D  2  98 02    
		LD  r9,02h
;142F  3  56 F1 03 
		AND  TMR,#03h
;1432  3  56 FA DF 
		AND  IRQ,#0DFh ; reset IRQ5
;1435  2  48 FA    
		LD  r4,IRQ
;1437  3  E6 F3 E2 
		LD   PRE1,#0E2h
;143A  3  E4 58 11 
		LD   11h,58h
;143D  3  D6 15 63 
		CALL L1563
;1440  2  A9 F2    
		LD  T1,r10
;1442  3  46 F1 0C 
		OR   TMR,#0Ch 
;1445  3  76 E4 04 
		TM   r4,#04h
;1448  2  6B 0E    
		JR  Z,L1458
;144A  3  76 3A 10 
		TM   3Ah,#10h
;144D  2  6B 15    
		JR  Z,L1464
;144F  2  00 55    
		DEC 55h
;1451  2  EB 14    
		JR  NZ,L1467 
;1453  3  56 3A EF 
		AND  3Ah,#0EFh
;1456  2  8B 0C    
		JR  L1464

L1458:
;  3  76 3A 10 
		TM   3Ah,#10h
;145B  2  EB 07    
		JR  NZ,L1464
;145D  2  00 55    
		DEC 55h
;145F  2  EB 06    
		JR  NZ,L1467
;1461  3  46 3A 10 
		OR   3Ah,#10h
L1464:
;3  E6 55 14 
		LD   55h,#14h
L1467:
;  3  76 E8 60 
		TM   r8,#60h
;146A  2  6B 03    
		JR  Z,L146F
;146C  3  56 02 DF 
		AND  02h,#0DFh
L146F:
;3  D6 1B 34 
		CALL L1B34
;1472  2  58 3A    
		LD  r5,3Ah
;1474  3  56 E5 03 
		AND  r5,#03h
;1477  3  56 E7 10 
		AND  r7,#10h
;147A  2  D0 E7    
		SRA  r7
;147C  2  D0 E7    
		SRA  r7
;147E  2  42 57    
		OR   r5,r7
;1480  2  82 4E    
		LDE  r4,@rr14
;1482  3  56 E8 F8 
		AND  r8,#0F8h
;1485  2  42 85    
		OR   r8,r5
;1487  2  92 8E    
		LDE  @rr14,r8 ;
;1489  3  76 03 10 
		TM   P3,#10h	; P3
;148C  2  EB 0C    
		JR  NZ,L149A 
;148E  3  E6 F6 D0 
		LD   P2M,#0D0h
;1491  1  FF       
		NOP
;1492  1  FF       
		NOP
;1493  1  FF       
		NOP
;1494  3  E4 02 FE 
		LD   SPH,02h
;1497  3  E6 F6 10 
		LD   P2M,#10h
L149A:
;  3  D6 15 42 
		CALL L1542
;149D  2  AC 83    
		LD   r10,#83h
;149F  3  D6 15 49 
		CALL L1549
;14A2  3  D6 15 3D 
		CALL L153D
;14A5  3  D6 15 63 
		CALL L1563
;14A8  3  D6 15 3D 
		CALL L153D
;14AB  2  AC 6D    
		LD   r10,#6Dh
;14AD  3  D6 15 49 
		CALL L1549
;14B0  2  20 51    
		INC  51h
;14B2  3  D6 15 3D 
		CALL L153D
;14B5  3  56 FA D9 
		AND  IRQ,#0D9h ; reset IRQ5, IRQ2, IRQ1
;14B8  3  E6 F3 07 
		LD   PRE1,#07h
;14BB  3  E6 F2 B0 
		LD   T1,#0B0h
;14BE  3  46 F1 AC 
		OR   TMR,#0ACh
;14C1  2  82 4E    
		LDE  r4,@rr14
;14C3  3  76 E8 20 
		TM   r8,#20h
;14C6  2  6B 05    
		JR  Z,L14CD 
;14C8  3  56 E8 9F 
		AND  r8,#9Fh
;14CB  2  92 8E    
		LDE  @rr14,r8 ;
L14CD:
;  2  9C 0A    
		LD   r9,#0Ah
L14CF:
;  3  76 FA 04 
		TM   IRQ,#04h ; check for IRQ2
;14D2  2  EB 22    
		JR  NZ,L14F6 
;14D4  2  9A F9    
		DJNZ  r9,L14CF 
L14D6:
;  2  EC 80    
		LD   r14,#80h
;14D8  2  FC 00    
		LD   r15,#00h
;14DA  2  82 4E    
		LDE  r4,@rr14
;14DC  3  56 E8 9F 
		AND  r8,#9Fh
;14DF  2  92 8E    
		LDE  @rr14,r8 ;
;14E1  3  46 FB 02 
		OR   IMR,#02h ; enable IRQ1
;14E4  3  56 F1 03 
		AND  TMR,#03h
;14E7  3  E6 F3 12 
		LD   PRE1,#12h
;14EA  3  E6 F2 3C 
		LD   T1,#3Ch
;14ED  3  46 F1 0C 
		OR   TMR,#0Ch
;14F0  3  46 02 20 
		OR   02h,#20h
;14F3  3  8D 12 99 
		JP  L1299

L14F6:
;3  76 3A 10 
		TM   3Ah,#10h
;14F9  2  6B DB    
		JR  Z,L14D6 
;14FB  2  98 32    
		LD  r9,32h
;14FD  3  56 E9 07 
		AND  r9,#07h
;1500  3  A6 E9 03 
		CP  r9,#03h
;1503  2  6B 05    
		JR  Z,L150A
;1505  3  A6 E9 04 
		CP  r9,#04h
;1508  2  EB CC    
		JR  NZ,L14D6
L150A:
;3  56 FB FD 
		AND  IMR,#0FDh ; disable IRQ1
;150D  2  82 4E    
		LDE  r4,@rr14
;150F  3  46 E8 80 
		OR   r8,#80h
;1512  3  56 E8 9F 
		AND  r8,#9Fh
;1515  2  92 8E    
		LDE  @rr14,r8 ;
;1517  2  AC 78    
		LD   r10,#78h
L1519:
;3  76 FA 20 
		TM   IRQ,#20h ; check for IRQ5
;151C  2  6B FB    
		JR  Z,L1519 
;151E  3  76 03 02 
		TM   P3,#02h	; P3
;1521  2  6B 02    
		JR  Z,L1525 
;1523  2  AC 6A    
		LD   r10,#6Ah

L1525:
;3  56 FA DF 
		AND  IRQ,#0DFh ; reset IRQ5
;1528  3  D6 15 42 
		CALL L1542
;152B  3  E6 F3 12 
		LD   PRE1,#12h
;152E  2  A9 F2    
		LD  T1,r10
;1530  3  46 F1 0C 
		OR   TMR,#0Ch
;1533  2  82 4E    
		LDE  r4,@rr14
;1535  3  56 E8 7F 
		AND  r8,#7Fh
;1538  2  92 8E    
		LDE  @rr14,r8 ;
;153A  3  8D 12 CC 
		JP  L12CC

L153D:
;2  A9 F2    
		LD  T1,r10
;153F  3  46 F1 0C 
		OR   TMR,#0Ch
L1542:
;2  50 56    
		POP  56h
;1544  2  50 57    
		POP  57h
;1546  2  31 20    
		SRP  #20h ; select registers 20..2F
;1548  1  BF       
		IRET

L1549:
;3  56 03 DF 
		AND  P3,#0DFh		; P3
;154C  2  48 11    
		LD  r4,11h
;154E  3  76 11 C0 
		TM   11h,#0C0h
;1551  2  6B 02    
		JR  Z,L1555
;1553  2  4C 01    
		LD   r4,#01h
L1555:
;2  22 A4    
		SUB  r10,r4
;1557  2  22 A4    
		SUB  r10,r4
;1559  1  AF       
		RET

; ???
;155A  1  FF       NOP 
		DB	0FFh
;155B  2  00 01    DEC R01 
		DB	00h,01h
;155D  1  FF       NOP 
		DB	0FFh
;155E  2  02 FF    ADD  r0F,r0F 
		DB	02h,0FFh
;1560  1  FF       NOP 
		DB	0FFh
;1561  1  FF       NOP 
		DB	0FFh
;1562  2  03 
		DB	03h

L1563:
;82 AE    
		LDE r10,@rr14
;1565  3  46 E8 10 
		OR   r8,#10h
;1568  2  92 8E    
		LDE  @rr14,r8 ;
;156A  3  56 E8 EF 
		AND  r8,#0EFh
;156D  2  92 8E    
		LDE  @rr14,r8 ;
;156F  3  46 03 20 
		OR   P3,#20h		; P3
;1572  2  A8 11    
		LD  r10,11h
;1574  3  76 11 C0 
		TM   11h,#0C0h
;1577  2  6B 02    
		JR  Z,L157B 
;1579  2  AC 01    
		LD   r10,#01h
L157B:
;2  90 EA    
		RL  r10
;157D  1  AF       
		RET

;-----------------IRQ 0--------------------------
; Infrared port interrupt handle

L157E:
;3  56 FB EE 
		AND  IMR,#0EEh ; disable IRQ0 and IRQ4
;1581  1  9F       
		EI
;1582  2  00 52    
		DEC 52h
;1584  2  6B 45    
		JR  Z,L15CB
;1586  3  A6 52 0E 
		CP  52h,#0Eh
;1589  2  EB 0F    
		JR  NZ,L159A
;158B  3  56 F1 FC 
		AND  TMR,#0FCh
;158E  3  56 FA EF 
		AND  IRQ,#0EFh ; reset IRQ4
;1591  3  E6 F5 10 
		LD   PRE0,#10h
;1594  3  E6 F4 9D 
		LD   T0,#9Dh
;1597  3  46 F1 03 
		OR   TMR,#03h
L159A:
;1  8F       
		DI
;159B  3  46 FB 11 
		OR   IMR,#11h ; enable IRQ0 and IRQ4
;159E  1  BF       
		IRET

;-----------------IRQ 4--------------------------
L159F:
;3  56 FB EE 
		AND  IMR,#0EEh ; disable IRQ0 and IRQ4
;15A2  1  9F       
		EI
;15A3  2  00 50    
		DEC 50h
;15A5  2  6B 1C    
		JR  Z,L15C3
;15A7  3  A6 50 08 
		CP  50h,#08h
;15AA  2  7B 0D    
		JR  C,L15B9 
;15AC  3  56 F1 FC 
		AND  TMR,#0FCh
;15AF  3  E6 F5 2D 
		LD   PRE0,#2Dh
;15B2  3  E6 F4 82 
		LD   T0,#82h
;15B5  3  46 F1 03 
		OR   TMR,#03h
;15B8  1  DF       
		SCF
L15B9:
;3  76 03 04 
		TM   P3,#04h		; P3
;15BC  2  EB 01    
		JR  NZ,L15BF
;15BE  1  EF       
		CCF
L15BF:
;2  10 54    
		RLC  54h
;15C1  2  8B D7    
		JR  L159A
L15C3:
;3  56 5B 7F 
		AND  5Bh,#7Fh
;15C6  3  76 03 04 
		TM   P3,#04h		; P3
;15C9  2  EB 03    
		JR  NZ,L15CE 
L15CB:
;3  E6 5B 05 
		LD   5Bh,#05h
L15CE:
;3  56 F1 FC 
		AND  TMR,#0FCh
;15D1  3  56 FA EF 
		AND  IRQ,#0EFh ; reset IRQ4
;15D4  2  B0 F4    
		CLR  T0
;15D6  2  B0 F5    
		CLR  PRE0
;15D8  3  46 F1 03 
		OR   TMR,#03h
;15DB  1  BF       
		IRET

L15DC:
;3  76 02 10 
		TM   02h,#10h
;15DF  2  EB 03    
		JR  NZ,L15E4		; RET
;15E1  3  56 30 FD 
		AND  30h,#0FDh
L15E4:
;1  AF       
		RET

L15E5:
;3  76 30 02 
		TM   30h,#02h
;15E8  2  EB F2    
		JR  NZ,L15DC
;15EA  3  76 02 10 
		TM   02h,#10h
;15ED  2  6B F5    
		JR  Z,L15E4
;15EF  3  46 30 02 
		OR   30h,#02h
;15F2  3  76 30 40 
		TM   30h,#40h
;15F5  2  EB 07    
		JR  NZ,L15FE
;15F7  3  56 02 7F 
		AND  02h,#7Fh
;15FA  2  8C 4E    
		LD   r8,#4Eh		; ***
;15FC  2  8B 0C    
		JR  L160A

L15FE:
;2  8C 4C    
		LD   r8,#4Ch ;
;1600  3  76 02 80 
		TM   02h,#80h
;1603  2  6B 02    
		JR  Z,L1607
;1605  1  8E       
		INC  r8
;1606  1  8E       
		INC  r8
L1607:
;3  B6 02 80 
		XOR  02h,#80h
L160A:
;2  6C 80    
		LD   r6,#80h
;160C  2  7C 01    
		LD   r7,#01h
;160E  2  93 86    
		LDEI @rr6,@r8 ; (8001)=
;1610  2  93 86    
		LDEI @rr6,@r8 ; (8001)=
;1612  3  76 30 80 
		TM   30h,#80h
;1615  2  6B 05    
		JR  Z,L161C 
;1617  3  46 02 40 
		OR   02h,#40h
;161A  2  8B 03    
		JR  L161F

L161C:
;3  56 02 BF 
		AND  02h,#0BFh
L161F:
;3  D6 1B 87 
		CALL L1B87
;1622  3  D6 0B 80 
		CALL L0B80
;1625  2  20 64    
		INC  64h
;1627  3  76 64 07 
		TM   64h,#07h
;162A  2  EB 03    
		JR  NZ,L162F
;162C  3  E6 5D 01 
		LD   5Dh,#01h
L162F:
;3  76 33 18 
		TM   33h,#18h
;1632  3  ED 17 6E 
		JP  NZ,L176E		; RET
;1635  3  76 3A 01 
		TM   3Ah,#01h
;1638  2  EB 29    
		JR  NZ,L1663
;163A  3  76 30 10 
		TM   30h,#10h
;163D  2  6B 09    
		JR  Z,L1648
;163F  3  76 3E 10 
		TM   3Eh,#10h
;1642  2  6B 1F    
		JR  Z,L1663
;1644  2  5C 00    
		LD   r5,#00h
;1646  2  8B 18    
		JR  L1660

L1648:
;2  5C CC    
		LD   r5,#0CCh
;164A  3  76 30 04 
		TM   30h,#04h
;164D  2  EB 11    
		JR  NZ,L1660 
;164F  3  56 30 7F 
		AND  30h,#7Fh
;1652  2  0C 40    
		LD   r0,#40h
;1654  2  1C 57    
		LD   r1,#57h
;1656  2  82 20    
		LDE  r2,@rr0
;1658  3  76 E2 40 
		TM   r2,#40h
;165B  2  6B 03    
		JR  Z,L1660
;165D  3  46 30 80 
		OR   30h,#80h
L1660:
;3  8D 17 3B 
		JP  L173B

L1663:
;3  76 36 80 
		TM   36h,#80h
;1666  2  EB E0    
		JR  NZ,L1648
;1668  3  D6 1B 42 
		CALL L1B42
;166B  2  6B 17    
		JR  Z,L1684
;166D  3  56 30 3B 
		AND  30h,#3Bh
;1670  3  76 33 20 
		TM   33h,#20h
;1673  3  ED 17 39 
		JP  NZ,L1739
;1676  2  0C FF    
		LD   r0,#0FFh
L1678:
;1  0E       
		INC  r0
;1679  2  C0 E5    
		RRC  r5
;167B  2  FB FB    
		JR  NC,L1678
;167D  3  46 E0 B0 
		OR   r0,#0B0h
;1680  2  58 E0    
		LD  r5,r0
;1682  2  8B DC    
		JR  L1660

L1684:
;3  76 36 20 
		TM   36h,#20h
;1687  2  6B 0A    
		JR  Z,L1693
;1689  2  58 3D    
		LD  r5,3Dh
;168B  3  46 E5 C0 
		OR   r5,#0C0h
;168E  3  56 30 3F 
		AND  30h,#3Fh
;1691  2  8B CD    
		JR  L1660

L1693:
;3  76 36 40 
		TM   36h,#40h
;1696  2  6B 10    
		JR  Z,L16A8
;1698  3  76 3E 80 
		TM   3Eh,#80h
;169B  2  EB 0B    
		JR  NZ,L16A8
;169D  3  76 3E 40 
		TM   3Eh,#40h
;16A0  3  6D 17 32 
		JP  Z,L1732
;16A3  2  5C FD    
		LD   r5,#0FDh
;16A5  3  8D 17 3B 
		JP  L173B

L16A8:
;  3  76 36 08 
		TM   36h,#08h
;16AB  3  6D 16 CD 
		JP  Z,L16CD
;16AE  3  A6 61 13 
		CP  61h,#13h
;16B1  3  6D 1A 13 
		JP  Z,L1A13
;16B4  3  A6 61 23 
		CP  61h,#23h
;16B7  3  6D 24 65 
		JP  Z,L2465
;16BA  3  A6 61 22 
		CP  61h,#22h
;16BD  3  6D 24 6C 
		JP  Z,L246C
;16C0  3  A6 61 24 
		CP  61h,#24h
;16C3  3  6D 09 C4 
		JP  Z,L09C4
;16C6  3  56 30 3F 
		AND  30h,#3Fh
;16C9  2  5C CC    
		LD   r5,#0CCh
;16CB  2  8B 67    
		JR  L1734 

L16CD:
;3  A6 61 13 
		CP  61h,#13h
;16D0  3  6D 1A 13 
		JP  Z,L1A13
;16D3  3  A6 61 23 
		CP  61h,#23h
;16D6  3  6D 24 65 
		JP  Z,L2465
;16D9  3  A6 61 22 
		CP  61h,#22h
;16DC  3  6D 24 6C 
		JP  Z,L246C
;16DF  3  A6 61 24 
		CP  61h,#24h
;16E2  3  6D 09 C4 
		JP  Z,L09C4
;16E5  3  76 3A 40 
		TM   3Ah,#40h
;16E8  2  6B 43    
		JR  Z,L172D
;16EA  3  76 33 01 
		TM   33h,#01h
;16ED  2  6B 05    
		JR  Z,L16F4
;16EF  3  56 30 3F 
		AND  30h,#3Fh
;16F2  2  8B 45    
		JR  L1739

L16F4:
;3  46 30 40 
		OR   30h,#40h
;16F7  3  76 65 01 
		TM   65h,#01h
;16FA  2  EB 0C    
		JR  NZ,L1708
;16FC  3  D6 0B 06 
		CALL L0B06
;16FF  2  EB 07    
		JR  NZ,L1708
;1701  2  BC 34    
		LD   r11,#34h
;1703  3  56 36 EF 
		AND  36h,#0EFh
;1706  2  8B 0A    
		JR  L1712 

L1708:
;  3  76 30 08 
		TM   30h,#08h
;170B  2  6B 08    
		JR  Z,L1715
;170D  2  BC 38    
		LD   r11,#38h
;170F  3  56 36 EF 
		AND  36h,#0EFh
L1712:
;3  8D 23 D0 
		JP  L23D0

L1715:
;2  5C CC    
		LD   r5,#0CCh
;1717  3  76 36 10 
		TM   36h,#10h
;171A  2  EB 1F    
		JR  NZ,L173B
;171C  2  BC 3C    
		LD   r11,#3Ch
;171E  3  76 12 40 
		TM   12h,#40h
;1721  2  EB EF    
		JR  NZ,L1712
;1723  2  48 1B    
		LD  r4,1Bh
;1725  3  56 E4 03 
		AND  r4,#03h
;1728  2  58 1F    
		LD  r5,1Fh
;172A  3  8D 09 F5 
		JP  L09F5

L172D:
;  3  56 30 3F 
		AND  30h,#3Fh
;1730  2  8B 07    
		JR  L1739

L1732:
;  2  5C FC    
		LD   r5,#0FCh
L1734:
;3  76 33 01 
		TM   33h,#01h
;1737  2  EB 02    
		JR  NZ,L173B
L1739:
;2  58 3C    
		LD  r5,3Ch

L173B:
;  3  76 30 04 
		TM   30h,#04h
; 173E  2  6B 0B    
		JR  Z,L174B
; 1740  3  46 30 40 
		OR   30h,#40h
; 1743  3  E6 4D 47 
		LD   4Dh,#47h
; 1746  3  E6 4C 40 
		LD   4Ch,#40h
; 1749  2  8B 0B    
		JR  L1756


; Get LED values (' ',' ') from table
; in: r05 = hhhh llll - first and second LED digit code from table #00
L174B:
;2  70 E5    
		PUSH r5
;  174D  2  6C 4C    
		LD   r6,#4Ch ; where to put LED code (beginning area)
;  174F  2  5C CC    
		LD   r5,#0CCh ; ' ',' '
;  1751  3  D6 17 58 
		CALL L1758 ; get LED codes for r05 and put them @r06
;  1754  2  50 E5    
		POP  r5
L1756:
;2  6C 4E    
		LD   r6,#4Eh
; 
; Get LED codes and place it from memory @r06
; in: r05: hhhh llll
; out: @r06, @(r06+1)
L1758:
;  2  70 E5    
		PUSH r5
;  175A  3  D6 17 61 
		CALL L1761
;  175D  2  50 E5    
		POP  r5
;  175F  2  F0 E5    
		SWAP r5
L1761:
;3  56 E5 0F 
		AND  r5,#0Fh
;  1764  2  AC 00    
		LD   r10,#00h  ; set LED table #00
;  1766  2  B8 E5    
		LD  r11,r5
;  1768  3  D6 10 FC 
		CALL L10FC  ; LED lookup
;  176B  2  F3 6C    
		LD  @r6,r12
;  176D  1  6E       
		INC  r6    ; set pointer to next position for LED code
L176E:
;1  AF       
		RET

L176F:
;  2  70 E9    
		PUSH r9
;1771  2  4C 40    
		LD   r4,#40h
;1773  2  5C F5    
		LD   r5,#0F5h
;1775  2  92 14    
		LDE  @rr4,r1 ; (40F5)=
;1777  3  D6 19 FE 
		CALL L19FE
;177A  3  76 33 10 
		TM   33h,#10h
;177D  2  EB 1C    
		JR  NZ,L179B
;177F  2  4C 40    
		LD   r4,#40h
;1781  2  5C 57    
		LD   r5,#57h
;1783  2  82 74    
		LDE  r7,@rr4 ; get (4057)
;1785  3  76 E7 02 
		TM   r7,#02h
;1788  2  6B 11    
		JR  Z,L179B
;178A  3  A6 E1 53 
		CP  r1,#53h
;178D  2  FB 0C    
		JR  NC,L179B
;178F  2  5C 5C    
		LD   r5,#5Ch
;1791  2  02 51    
		ADD  r5,r1
;1793  2  82 74    
		LDE  r7,@rr4 ; get (405C+nn)
;1795  2  42 77    
		OR   r7,r7
;1797  2  6B 02    
		JR  Z,L179B 
;1799  2  18 E7    
		LD  r1,r7
L179B:
;  3  76 65 08 
		TM   65h,#08h
;179E  2  EB 0D    
		JR  NZ,L17AD
;17A0  3  76 E1 80 
		TM   r1,#80h
;17A3  2  EB 05    
		JR  NZ,L17AA
;17A5  3  56 3A FD 
		AND  03Ah,#0FDh
;17A8  2  8B 03    
		JR  L17AD

L17AA:
;  3  46 3A 02 
		OR   3Ah,#02h
L17AD:
;  3  76 66 04 
		TM   66h,#04h
;17B0  3  ED 1A 45 
		JP  NZ,L1A45
;17B3  3  56 EF FD 
		AND  r15,#0FDh
;17B6  3  46 03 10 
		OR   P3,#10h	; P3
;17B9  3  E6 F6 10 
		LD   P2M,#10h
;17BC  3  56 02 3F 
		AND  02h,#3Fh
;17BF  2  2C 19    
		LD   r2,#19h
;17C1  2  3C 34    
		LD   r3,#34h
;17C3  3  76 66 01 
		TM   66h,#01h
;17C6  2  6B 04    
		JR  Z,L17CC
;17C8  2  2C 19    
		LD   r2,#19h
;17CA  2  3C 64    
		LD   r3,#64h
L17CC:
;  3  76 66 01 
		TM   66h,#01h
;17CF  3  6D 18 38 
		JP  Z,L1838
;17D2  2  48 E1    
		LD  r4,r1
;17D4  2  08 E1    
		LD  r0,r1
;17D6  3  56 E0 7F 
		AND  r0,#7Fh
;17D9  3  A6 E0 5F 
		CP  r0,#5Fh
;17DC  3  7D 18 38 
		JP  C,L1838
;17DF  3  56 E1 7F 
		AND  r1,#7Fh
;17E2  3  26 E1 5F 
		SUB  r1,#5Fh
;17E5  2  2C 40    
		LD   r2,#40h
;17E7  2  3C F6    
		LD   r3,#0F6h
L17E9:
;  2  82 02    
		LDE  r0,@rr2
;17EB  3  56 E0 3F 
		AND  r0,#3Fh
;17EE  3  A6 E0 00 
		CP  r0,#0
;17F1  2  6B 11    
		JR  Z,L1804
;17F3  2  A2 10    
		CP  r1,r0
;17F5  2  7B 1E    
		JR  C,L1815
;17F7  2  22 10    
		SUB  r1,r0
;17F9  3  06 E3 03 
		ADD r3,#03h
;17FC  3  16 E2 00 
		ADC  r2,#00h
;17FF  3  A6 E3 FF 
		CP  r3,#0FFh
;1802  2  EB E5    
		JR  NZ,L17E9
L1804:
;  2  2C 19    
		LD   r2,#19h
;1806  2  3C 64    
		LD   r3,#64h
;1808  2  18 E4    
		LD  r1,r4
;180A  3  8D 18 38 
		JP  L1838

; NO ENTRY ???
;180D  3  24 D1 12 SUB  R12,RD1 
		DB	24h,0D1h,12h
;1810  2  11 08    RLC  @R08 
		DB	11h,08h
;1812  2  39 00    LD  R00,r03 
		DB	39h,00h
;1814  2  00 
		DB	00h

L1815:
; 46 EF 02
		OR	r15,#02h
;1818 82 02
		LDE  r0,@rr2
;181A	56    
		AND	r0,#0C0h
;xx		ADD  r5,r6
;181B  2  E0 C0    
;xx		RR   0C0h
;181D  2  4C 	; ???
		DB	4Ch
T181E:
;   78 A6    LD  r07,RA6
		DB	78h,0A6h
;181F  3  E0 00    RR  R00 
		DB	0E0h,00h
;1822  2  6B 10    JR  Z,10  ; L1834 
		DB	6Bh,10h
;1824  2  4C 8C    LD   r04,#8C 
		DB	4Ch,8Ch
;1826  3  A6 E0 40 CP  RE0,#40 
		DB	0A6h,0E0h,40h
;1829  2  6B 09    JR  Z,09  ; L1834 
		DB	6Bh,09h
;182B  2  4C A0    LD   r04,#A0 
		DB	4Ch,0A0h
;182D  3  A6 E0 80 CP  RE0,#80 
		DB	0A6h,0E0h,80h
;1830  2  6B 02    JR  Z,02  ; L1834 
		DB	6Bh,02h
;1832  2  4C 00    LD   r04,#00 
		DB	4Ch,00h
;		ORG	1834H
L1834:
;  2  B0 E0    
		CLR  r0
;1836  2  8B 52    
		JR  L188A

L1838:
;  2  82 02    
		LDE  r0,@rr2
;183A  2  A2 10    
		CP  r1,r0
;183C  2  FB 08    
		JR  NC,L1846
;183E  3  06 E3 03 
		ADD r3,#03h
;1841  3  16 E2 00 
		ADC  r2,#00h
;1844  2  8B F2    
		JR  L1838

L1846:
;  2  6C 10    
		LD   r6,#10h
;1848  2  A0 E2    
		INCW rr2
;184A  2  82 42    
		LDE  r4,@rr2
;184C  2  90 E4    
		RL  r4
;184E  2  90 E4    
		RL  r4
;1850  3  56 E4 03 
		AND  r4,#03h
;1853  2  6B 04    
		JR  Z,L1859
L1855:
;  2  90 E6    
		RL  r6
;1857  2  4A FC    
		DJNZ  r4,L1855
L1859:
;  2  22 10    
		SUB  r1,r0
;185B  2  B0 E0    
		CLR  r0
;185D  3  76 66 01 
		TM   66h,#01h
;1860  2  EB 16    
		JR  NZ,L1878
;1862  2  4C 05    
		LD   r4,#05h
L1864:
;  1  CF       
		RCF
;1865  2  10 E1    
		RLC  r1
;1867  2  10 E0    
		RLC  r0
;1869  2  4A F9    
		DJNZ  r4,L1864
;186B  2  58 E1    
		LD  r5,r1
;186D  2  48 E0    
		LD  r4,r0
;186F  1  CF       
		RCF
;1870  2  10 E5    
		RLC  r5
;1872  2  10 E4    
		RLC  r4
;1874  2  02 15    
		ADD  r1,r5
;1876  2  12 04    
		ADC  r0,r4
L1878:
;  2  A0 E2    
		INCW rr2
;187A  2  82 72    
		LDE  r7,@rr2
;187C  3  76 66 01 
		TM   66h,#01h
;187F  2  6B 5A    
		JR  Z,L18DB
;1881  2  4C 8C    
		LD   r4,#8Ch
;1883  3  76 E7 01 
		TM   r7,#01h
;1886  2  6B 02    
		JR  Z,L188A
;1888  2  4C A0    
		LD   r4,#0A0h
L188A:
;  2  88 E0    
		LD  r8,r0
;188C  2  98 E1    
		LD  r9,r1
;188E  2  B0 E0    
		CLR  r0
;1890  2  B0 E1    
		CLR  r1
;1892  2  5C 08    
		LD   r5,#08h
L1894:
;  2  C0 E4    
		RRC  r4
;1896  2  FB 04    
		JR  NC,L189C
;1898  2  02 19    
		ADD  r1,r9
;189A  2  12 08    
		ADC  r0,r8
L189C:
;  1  CF       
		RCF
;189D  2  10 E9    
		RLC  r9
;189F  2  10 E8    
		RLC  r8
;18A1  2  5A F1    
		DJNZ  r5,L1894
;18A3  3  76 EF 02 
		TM   r15,#02h
;18A6  2  6B 30    
		JR  Z,L18D8
;18A8  2  A0 E2    
		INCW rr2
;18AA  2  82 42    
		LDE  r4,@rr2
;18AC  2  A0 E2    
		INCW rr2
;18AE  2  82 52    
		LDE  r5,@rr2
;18B0  2  02 15    
		ADD  r1,r5
;18B2  2  12 04    
		ADC  r0,r4
;18B4  2  8C 18    
		LD   r8,#18h
;18B6  2  9C 0D    
		LD   r9,#0Dh
;18B8  2  6C 80    
		LD   r6,#80h
L18BA:
;  2  82 48    
		LDE  r4,@rr8
;18BC  2  A0 E8    
		INCW rr8
;18BE  2  A2 04    
		CP  r0,r4
;18C0  2  BB 0E    
		JR  UGT,L18D0
;18C2  2  EB 06    
		JR  NZ,L18CA
;18C4  2  82 58    
		LDE  r5,@rr8
;18C6  2  A2 15    
		CP  r1,r5
;18C8  2  FB 06    
		JR  NC,L18D0
L18CA:
;  2  A0 E8    
		INCW rr8
;18CC  2  E0 E6    
		RR   r6
;18CE  2  8B EA    
		JR  L18BA

L18D0:
;  3  06 E1 0A 
		ADD r1,#0Ah
;18D3  3  16 E0 03 
		ADC  r0,#03h
;18D6  2  8B 0E    
		JR  L18E6

L18D8:
;  3  46 E7 01 
		OR   r7,#01h
L18DB:
;  2  02 17    
		ADD  r1,r7
;18DD  2  80 E2    
		DECW rr2
;18DF  2  82 42    
		LDE  r4,@rr2
;18E1  3  56 E4 3F 
		AND  r4,#3Fh
;18E4  2  12 04    
		ADC  r0,r4
L18E6:
;  2  10 E1    
		RLC  r1
;18E8  2  10 E0    
		RLC  r0
;18EA  3  76 66 01 
		TM   66h,#01h
;18ED  2  EB 04    
		JR  NZ,L18F3
;18EF  2  10 E1    
		RLC  r1
;18F1  2  10 E0    
		RLC  r0
L18F3:
;  2  2C 26    
		LD   r2,#26h
;18F5  2  3C 04    
		LD   r3,#04h
;18F7  3  D6 19 13 
		CALL L1913 		; tuning ???
;18FA  2  2C 20    
		LD   r2,#20h
;18FC  3  76 66 01 
		TM   66h,#01h
;18FF  2  6B 04    
		JR  Z,L1905
;1901  2  3C 0F    
		LD   r3,#0Fh
;1903  2  8B 02    
		JR  L1907
L1905:
;  2  3C 0E    
		LD   r3,#0Eh
L1907:
;  3  D6 19 13 
		CALL L1913 		; tuning ???
;190A  3  56 03 EF 
		AND  P3,#0EFh	; P3
;190D  3  E6 F6 10 
		LD   P2M,#10h
;1910  2  50 E9    
		POP  r9
;1912  1  AF       
		RET

;------------- tuning ??? ------------
L1913:
;3  56 02 BF 
		AND  02h,#0BFh
;1916  1  2E       
		INC  r2
;1917  2  11 E2    
		RLC  @r2
;1919  2  00 E2    
		DEC r2
;191B  2  11 E2    
		RLC  @r2
;191D  2  FB 03    
		JR  NC,L1922 
;191F  3  46 02 40 
		OR   02h,#40h ; set DAT signal
L1922:
;  1  FF       
		NOP
;1923  1  FF       
		NOP
;1924  1  FF       
		NOP
;1925  3  46 02 80 
		OR   02h,#80h ; set CLK signal
;1928  1  FF       
		NOP
;1929  1  FF       
		NOP
;192A  1  FF       
		NOP
;192B  3  56 02 7F 
		AND  02h,#7Fh ; reset CLK
;192E  1  FF       
		NOP
;192F  1  FF       
		NOP
;1930  1  FF       
		NOP
;1931  2  3A E0    
		DJNZ  r3,L1913 
;1933  1  AF       
		RET

;1934  3  E4 E4 10 LD   R10,RE4 
		DB	0E4h,0E4h,10h
;1937  1  DF       SCF 
		DB	0DFh
;1938  2  08 90    LD  r00,R90 
		DB	08h,90h
;193A  3  DD 0A 30 JP  PL,0A30 
		DB	0DDh,0Ah,30h
;193D  2  D3 E0    LDCI @r0E,@rr00 
		DB	0D3h,0E0h
;193F  2  50 B0    POP  RB0 
		DB	50H,0B0h
;1941  2  D9 D0    LD  RD0,r0D 
		DB	0D9h,0D0h
;1943  3  97 50 70 ------- 
		DB	97h,50h,70h
;1946  2  90 4B    RL  R4B 
		DB	90h,4Bh
;1948  2  30 8E    JP  @rr8E 
		DB	30h,8Eh
;194A  2  0A 70    DJNZ  r00,rel70  ; 19BC 
		DB	0Ah,70h
;194C  3  87 4D D0 ------- 
		DB	87h,4Dh,0D0h
;194F  3  85 07 B0 ------- 
		DB	85h,07h,0B0h
;1952  2  82 06    LDE  r00,@rr06 
		DB	82h,06h
;1954  2  50 0E    POP  R0E 
		DB	50h,0Eh
;1956  2  E0 50    RR   R50 
		DB	0E0h,50h
;1958  3  07 4D D0 ADD @4D,#D0 
		DB	07h,4Dh,0D0h
;195B  3  05 07 B0 ADD  @RB0,R07 
		DB	05h,07h,0B0h
;195E  2  02 06    ADD  r00,r06 
		DB	02h,06h
;1960  2  50 00    POP  R00 
		DB	50h,00h
;1962  2  00 00    DEC R00 
		DB	00h,00h
;1964  1  DF       SCF 
		DB	0DFh
;1965  2  E8 7A    LD  r0E,R7A 
		DB	0E8h,7Ah
;1967  2  D8 96    LD  r0D,R96 
		DB	0D8h,96h
;1969  1  5E       INC  r05 
		DB	5Eh
;196A  3  D7 52 C2 LD r2,x,R1 
		DB	0D7h,52h,0C2h
;196D  3  D6 52 0E CALL 520E 
		DB	0D6h,52h,0Eh
;1970  3  D5 51 64 ------- 
		DB	0D5h,51h,64h
;1973  3  D4 09 76 CALL @rr09 
		DB	0D4h,09h,76h
;1976  2  D3 07    LDCI @r00,@rr07 
		DB	0D3h,07h
;1978  2  3C CE    LD   r03,#CE 
		DB	3Ch,0CEh
;197A  2  08 72    LD  r00,R72 
		DB	08h,72h
;197C  3  CD 06 7E JP  NOV,067E 
		DB	0CDh,06h,7Eh
;197F  3  C7 51 5B LD r1,x,R2 
		DB	0C7h,51h,5Bh
;1982  3  C4 09 13 ------- 
		DB	0C4h,09h,13h
;1985  2  C3 07    LDCI @rr00,@r07 
		DB	0C3h,07h
;1987  2  AA C2    DJNZ  r0A,relC2  ; 194B 
		DB	0AAh,0C2h
;1989  3  06 EC BC ADD EC,#BC 
		DB	06h,0ECh,0BCh
;198C  3  95 BB B6 ------- 
		DB	95h,0BBh,0B6h
;198F  2  4C FB    LD   r04,#FB 
		DB	4Ch,0FBh
;1991  3  B5 4B BA XOR  @RBA,R4B 
		DB	0B5h,4Bh,0BAh
;1994  3  AD 50 BA JP  GT,50BA 
		DB	0ADh,50h,0BAh
;1997  2  AA 06    DJNZ  r0A,rel06  ; 199F 
		DB	0AAh,06h
;1999  1  CE       INC  r0C 
		DB	0CEh
;199A  3  95 9A BB ------- 
		DB	95h,9Ah,0BBh
;199D  2  8B 95    JR  95  ; 1934 
		DB	8Bh,95h
;199F  2  1A 81    DJNZ  r01,rel81  ; L1922 
		DB	1Ah,81h
;19A1  2  4B 42    JR  OV,42  ; L19E5 
		DB	4Bh,42h
;19A3  2  51 4B    POP  @R4B 
		DB	51h,4Bh
;19A5  2  42 4B    OR   r04,r0B 
		DB	42h,4Bh
;19A7  2  51 5B    POP  @R5B 
		DB	51h,5Bh
;19A9  2  48 09    LD  r04,R09 
		DB	48h,09h
;19AB  2  13 47    ADC  r04,@r07 
		DB	13h,47h
;19AD  3  07 AA 46 ADD @AA,#46 
		DB	07h,0AAh,46h
;19B0  3  06 EC 15 ADD EC,#15 
		DB	06h,0ECh,15h
;19B3  3  E7 DB 14 LD   @RDB,#14 
		DB	0E7h,0DBh,14h
;19B6  3  95 1A 13 ------- 
		DB	95h,1Ah,13h
;19B9  3  06 7E 12 ADD 7E,#12 
		DB	06h,7Eh,12h
;19BC  3  96 5E 11 ------- 
		DB	96h,5Eh,11h
;19BF  2  52 C2    AND  r0C,r02 
		DB	52h,0C2h
;19C1  2  10 52    RLC  R52 
		DB	10h,52h
;19C3  1  0E       INC  r00 
		DB	0Eh
;19C4  1  0F       ------- 
		DB	0Fh
;19C5  2  51 64    POP  @R64 
		DB	51h,64h
;19C7  1  0E       INC  r00 
		DB	0Eh
;19C8  2  09 76    LD  R76,r00 
		DB	09h,76h
;19CA  3  0D 07 3C JP  073C 
		DB	0Dh,07h,3Ch
;19CD  3  05 50 BA ADD  @RBA,R50 
		DB	05h,50h,0BAh
;19D0  2  02 06    ADD  r00,r06 
		DB	02h,06h
;19D2  1  CE       INC  r0C 
		DB	0CEh
;19D3  2  01 06    DEC @R06 
		DB	01h,06h
;19D5  2  92 00    LDE  @rr00,r00 ;???
		DB	92h,00h
;19D7  2  00 00    DEC R00 
		DB	00h,00h

; ORG	19D9h
L19D9:
;  3  E6 5E 81 
		LD   5Eh,#81h
;19DC  3  56 36 94 
		AND  36h,#94h
;19DF  3  46 36 04 
		OR   36h,#04h
;19E2  3  56 3E 1F 
		AND  3Eh,#1Fh
L19E5:
;  3  E6 14 06 
		LD   14h,#06h
;19E8  3  56 3A C7 
		AND  3Ah,#0C7h
;19EB  3  56 35 C0 
		AND  35h,#0C0h
;19EE  3  56 33 BF 
		AND  33h,#0BFh
;19F1  3  46 3A 80 
		OR   3Ah,#80h
;19F4  3  56 39 EF 
		AND  39h,#0EFh
L19F7:
;  3  46 02 03 
		OR   02h,#03h
;19FA  3  46 58 80 
		OR   58h,#80h
;19FD  1  AF       
		RET

L19FE:
;  2  08 E1    
		LD  r0,r1
;1A00  3  56 E1 0F 
		AND  r1,#0Fh
;1A03  3  56 E0 F0 
		AND  r0,#0F0h
;1A06  2  28 E0    
		LD  r2,r0
;1A08  2  F0 E0    
		SWAP r0
;1A0A  2  90 E0    
		RL  r0
;1A0C  2  E0 E2    
		RR   r2
;1A0E  2  02 02    
		ADD  r0,r2
;1A10  2  02 10    
		ADD  r1,r0
;1A12  1  AF       
		RET

L1A13:
;  2  9C B1    
		LD   r9,#0B1h
;1A15  3  0D 
		DB	0Dh
;		JP  9C02h 	; ?????????
L1A16:;9C 02 
		LD	r9,#02h
;1A18  3  46 30 80 
		OR   30h,#80h
;1A1B  2  8C 40    
		LD   r8,#40h
;1A1D  2  82 68    
		LDE  r6,@rr8
;1A1F  3  56 E6 0F 
		AND  r6,#0Fh
;1A22  2  58 E6    
		LD  r5,r6
;1A24  3  A6 E6 0A 
		CP  r6,#0Ah
;1A27  2  7B 07    
		JR  C,L1A30
;1A29  2  5C 10    
		LD   r5,#10h
;1A2B  3  26 E6 0A 
		SUB  r6,#0Ah
;1A2E  2  42 56    
		OR   r5,r6
L1A30:
;  3  76 E5 F0 
		TM   r5,#0F0h
;1A33  2  EB 03    
		JR  NZ,L1A38
;1A35  3  46 E5 C0 
		OR   r5,#0C0h
L1A38:
;  2  6C 4C    
		LD   r6,#4Ch
;1A3A  3  D6 17 58 
		CALL L1758 ; get LED codes for r05 and put them @r06
;1A3D  1  9E       
		INC  r9
;1A3E  2  82 58    
		LDE  r5,@rr8 ; get display code
;1A40  2  6C 4E    
		LD   r6,#4Eh
;1A42  3  8D 17 58 
		JP  L1758 ; get LED codes for r05 and put them @r06

L1A45:
;  3  56 E1 7F 
		AND  r1,#7Fh
;1A48  3  D6 1B 34 
		CALL L1B34
;1A4B  3  56 E7 0C 
		AND  r7,#0Ch
;1A4E  2  2C 1A    
		LD   r2,#1Ah
;1A50  2  3C DF    
		LD   r3,#0DFh
L1A52:
;  3  26 E3 05 
		SUB  r3,#05h
;1A55  3  36 E2 00 
		SBC  r2,#00h
;1A58  2  C2 02    
		LDC  r0,@rr2	;***
;1A5A  2  A2 10    
		CP  r1,r0
;1A5C  2  7B F4    
		JR  C,L1A52
;1A5E  2  E0 E7    
		RR   r7
;1A60  2  E0 E7    
		RR   r7
;1A62  2  02 37    
		ADD  r3,r7
;1A64  3  16 E2 00 
		ADC  r2,#00h
;1A67  2  A0 E2    
		INCW rr2
;1A69  2  C2 52    
		LDC  r5,@rr2	;***
;1A6B  2  22 10    
		SUB  r1,r0
;1A6D  2  B0 E0    
		CLR  r0
;1A6F  1  CF       
		RCF
;1A70  2  10 E1    
		RLC  r1
;1A72  2  38 E1    
		LD  r3,r1
;1A74  2  10 E1    
		RLC  r1
;1A76  2  10 E0    
		RLC  r0
;1A78  2  02 13    
		ADD  r1,r3
;1A7A  3  16 E0 00 
		ADC  r0,#00h
;1A7D  3  06 E1 EE 
		ADD r1,#0EEh
;1A80  3  16 E0 02 
		ADC  r0,#02h
;1A83  2  AC 07    
		LD   r10,#07h
;1A85  2  BC 28    
		LD   r11,#28h
;1A87  3  76 E7 02 
		TM   r7,#02h
;1A8A  2  6B 0F    
		JR  Z,L1A9B
;1A8C  3  06 E1 00 
		ADD r1,#00h
;1A8F  3  16 E0 01 
		ADC  r0,#01h
;1A92  2  AC 09    
		LD   r10,#09h
;1A94  2  BC 8B    
		LD   r11,#8Bh
;1A96  2  02 13    
		ADD  r1,r3
;1A98  3  16 E0 00 
		ADC  r0,#00h
L1A9B:
;  2  02 15    
		ADD  r1,r5
;1A9D  3  16 E0 00 
		ADC  r0,#00h
;1AA0  2  6C 80    
		LD   r6,#80h
;1AA2  2  7C 04    
		LD   r7,#04h
;1AA4  2  92 16    
		LDE  @rr6,r1 ;
;1AA6  1  7E       
		INC  r7
;1AA7  2  92 06    
		LDE  @rr6,r0 ;
;1AA9  1  7E       
		INC  r7
;1AAA  2  92 B6    
		LDE  @rr6,r11 ;
;1AAC  1  7E       
		INC  r7
;1AAD  2  92 A6    
		LDE  @rr6,r10 ;
;1AAF  2  50 E9    
		POP  r9
;1AB1  1  AF       
		RET

; ???
;1AB2  2  00 00    DEC R00 
		DB	00h,00h
;1AB4  2  18 18    LD  r01,R18 
		DB	18h,18h
;1AB6  2  18 01    LD  r01,R01 
		DB	18h,01h
;1AB8  2  00 18    DEC R18 
		DB	00h,18h
;1ABA  2  18 18    LD  r01,R18 
		DB	18h,18h
;1ABC  2  02 06    ADD  r00,r06 
		DB	02h,06h
;1ABE  3  06 00 00 ADD 00,#00 
		DB	06h,00h,00h
;1AC1  3  05 1C 1E ADD  @R1E,R1C 
		DB	05h,1Ch,1Eh
;1AC4  2  20 20    INC  R20 
		DB	20h,20h
;1AC6  3  07 7E 7E ADD @7E,#7E 
		DB	07h,7Eh,7Eh
;1AC9  2  A0 A0    INCW RA0 
		DB	0A0h,0A0h
;1ACB  1  0E       INC  r00 
		DB	0Eh
;1ACC  2  48 48    LD  r04,R48 
		DB	48h,48h
;1ACE  2  58 58    LD  r05,R58 
		DB	58h,58h
;1AD0  3  17 A8 A8 ADC  @RA8,#A8 
		DB	17h,0A8h,0A8h
;1AD3  2  D8 D8    LD  r0D,RD8 
		DB	0D8h,0D8h
;1AD5  3  5D 44 54 JP  MI,4454 
		DB 5Dh,44h,54h
;1AD8  3  54 54 5F AND  R5F,R54 
		DB	54h,54h,5Fh
;1ADB  2  2A 2A    DJNZ  r02,rel2A  ; L1B07 
		DB	2Ah,2Ah
;1ADD  2  30 30    JP  @rr30 
		DB	30h,30h

L1ADF:
;  3  E6 16 FF 
		LD   16h,#0FFh
; calculate checksum (400A..4005)
;1AE2  3  D6 1B 67 
		CALL L1B67
;1AE5  2  EB 0C    
		JR  NZ,L1AF3
;1AE7  2  42 66    
		OR   r6,r6
;1AE9  2  6B 08    
		JR  Z,L1AF3
;1AEB  3  D6 1B 4B 
		CALL L1B4B
;1AEE  2  EB 08    
		JR  NZ,L1AF8
;1AF0  2  5C 40    
		LD   r5,#40h
;1AF2  3  0D JP 5C20 ; ???
		DB	0Dh
L1AF3:
;	5C 20     
		LD  r5,#20h
;1AF5  3  D6 1B 15 
		CALL L1B15
L1AF8:
;  3  D6 1B 34 
		CALL L1B34
;1AFB  3  76 E7 02 
		TM   r7,#02h
;1AFE  2  6B 41    
		JR  Z,r1B41		; RET
;1B00  2  4C 40    
		LD   r4,#40h
;1B02  2  5C AF    
		LD   r5,#0AFh
;1B04  2  82 24    
		LDE  r2,@rr4
;1B06  1  5E       
		INC  r5
L1B07:
;  2  82 34    
		LDE  r3,@rr4		;
;1B09  2  80 E2    
		DECW rr2
;1B0B  2  92 34    
		LDE  @rr4,r3 ;
;1B0D  2  5C AF    
		LD   r5,#0AFh
;1B0F  2  92 24    
		LDE  @rr4,r2 ;
;1B11  2  EB 2E    
		JR  NZ,r1B41		; RET
;1B13  2  5C 10    
		LD   r5,#10h
L1B15:
;  2  2C 40    
		LD   r2,#40h
;1B17  2  3C 01    
		LD   r3,#01h
;1B19  2  82 62    
		LDE  r6,@rr2
;1B1B  2  42 65    
		OR   r6,r5
;1B1D  2  92 62    
		LDE  @rr2,r6 ;
;1B1F  3  76 33 10 
		TM   33h,#10h
;1B22  2  EB 1D    
		JR  NZ,r1B41		; RET
;1B24  3  76 E6 40 
		TM   r6,#40h
;1B27  2  EB 18    
		JR  NZ,r1B41		; RET

; 
L1B29:
;  2  6C 40    
		LD   r6,#40h
;  1B2B  2  7C 0B    
		LD   r7,#0Bh
;  1B2D  2  82 56    
		LDE  r5,@rr6 ; (400B)
;  1B2F  2  59 3D    
		LD  3Dh,r5
;  1B31  3  8D 1F 06 
		JP  L1F06

L1B34:
;  2  B0 E7    
		CLR  r7
;  1B36  3  76 33 10 
		TM   33h,#10h
;  1B39  2  EB 06    
		JR  NZ,r1B41		; RET
;  1B3B  2  4C 40    
		LD   r4,#40h
;  1B3D  2  5C 0C    
		LD   r5,#0Ch
;  1B3F  2  82 74    
		LDE  r7,@rr4 ; get (400C)
r1B41:
;  1  AF       
		RET

; get (4001)
L1B42:
;  2  6C 40    
		LD   r6,#40h
;  1B44  2  7C 01    
		LD   r7,#01h
;  1B46  2  82 56    
		LDE  r5,@rr6 ; get (4001)
;  1B48  2  42 55    
		OR   r5,r5
;  1B4A  1  AF       
		RET

L1B4B:
;  2  4C 40    
		LD   r4,#40h
;  1B4D  2  5C 09    
		LD   r5,#09h
;  1B4F  2  82 84    
		LDE  r8,@rr4 ; get (4009)
;  1B51  3  56 E8 F0 
		AND  r8,#0F0h
;  1B54  2  EB 10    
		JR  NZ,r1B66		; RET
;  1B56  2  00 E5    
		DEC r5
;  1B58  2  82 84    
		LDE  r8,@rr4 ; get (4008)
;  1B5A  3  A6 E8 FE 
		CP  r8,#0FEh
;  1B5D  2  EB 07    
		JR  NZ,r1B66
;  1B5F  2  00 E5    
		DEC r5
;  1B61  2  82 84    
		LDE  r8,@rr4 ; get (4007)
;  1B63  3  A6 E8 FF 
		CP  r8,#0FFh
r1B66:
;  1  AF       
		RET

; calculate checksum (400A..4005)
; out: r08 - xor checksum
;      r06 - or checksum
L1B67:
;  2  7C 05    
		LD   r7,#05h
;  1B69  2  4C 40    
		LD   r4,#40h
;  1B6B  2  5C 0A    
		LD   r5,#0Ah
;  1B6D  2  B0 E6    
		CLR  r6
;  1B6F  2  B0 E8    
		CLR  r8
r1B71:
;  2  82 94    
		LDE  r9,@rr4 ; get (400A..4005)
;  1B73  2  42 69    
		OR   r6,r9
;  1B75  2  B2 89    
		XOR  r8,r9 ;
;  1B77  2  80 E4    
		DECW rr4
;  1B79  2  7A F6    
		DJNZ  r7,r1B71 
;  1B7B  2  42 88    
		OR   r8,r8
;  1B7D  1  AF       
		RET

; calculate checksum (400A..4005)
L1B7E:
;3  D6 1B 67 
		CALL L1B67
;1B81  2  B2 89    
		XOR  r8,r9
;1B83  1  5E       
		INC  r5
;1B84  2  92 84    
		LDE  @rr4,r8 ;
;1B86  1  AF       
		RET

L1B87:
;  2  88 1C    
		LD  r8,1Ch
;1B89  2  98 1D    
		LD  r9,1Dh
;1B8B  2  80 E8    
		DECW rr8
;1B8D  2  6B 05    
		JR  Z,L1B94
;1B8F  2  89 1C    
		LD  1Ch,r8
;1B91  2  99 1D    
		LD  1Dh,r9
;1B93  1  AF       
		RET

L1B94:
;  3  76 5F 80 
		TM   5Fh,#80h
;1B97  2  6B 12    
		JR  Z,L1BAB
;1B99  3  56 03 7F 
		AND  P3,#7Fh	; P3
;1B9C  1  FF       
		NOP
;1B9D  1  FF       
		NOP
;1B9E  1  FF       
		NOP
;1B9F  1  FF       
		NOP
;1BA0  1  FF       
		NOP
;1BA1  1  FF       
		NOP
;1BA2  1  FF       
		NOP
;1BA3  1  FF       
		NOP
;1BA4  1  FF       
		NOP
;1BA5  1  FF       
		NOP
;1BA6  1  FF       
		NOP
;1BA7  1  FF       
		NOP
;1BA8  3  46 03 80 
		OR   P3,#80h	; P3
L1BAB:
;  3  44 31 31 
		OR   31h,31h
;1BAE  2  6B 07    
		JR  Z,L1BB7
;1BB0  2  00 31    
		DEC 31h
;1BB2  2  EB 03    
		JR  NZ,L1BB7
;1BB4  3  D6 24 DD 
		CALL L24DD
L1BB7:
;  2  8C 19    
		LD   r8,#19h
;1BB9  2  9C 9B    
		LD   r9,#9Bh
;1BBB  2  4C 40    
		LD   r4,#40h
;1BBD  2  5C B2    
		LD   r5,#0B2h
;1BBF  2  82 64    
		LDE  r6,@rr4
;1BC1  3  06 E6 01 
		ADD r6,#01h
;1BC4  2  40 E6    
		DA  r6
;1BC6  3  A6 E6 60 
		CP  r6,#60h
;1BC9  2  7B 06    
		JR  C,L1BD1
;1BCB  2  B0 E6    
		CLR  r6
;1BCD  2  8C 19    
		LD   r8,#19h
;1BCF  2  9C AE    
		LD   r9,#0AEh
L1BD1:
;  2  92 64    
		LDE  @rr4,r6 ;
;1BD3  2  7B 29    
		JR  C,L1BFE
;1BD5  2  00 E5    
		DEC r5
;1BD7  2  82 64    
		LDE  r6,@rr4
;1BD9  1  6E       
		INC  r6
;1BDA  2  78 E6    
		LD  r7,r6
;1BDC  3  56 E7 0F 
		AND  r7,#0Fh
;1BDF  3  A6 E7 0D 
		CP  r7,#0Dh
;1BE2  2  EB 08    
		JR  NZ,L1BEC
;1BE4  3  56 E6 F0 
		AND  r6,#0F0h
;1BE7  3  06 E6 01 
		ADD r6,#01h
;1BEA  2  8B 10    
		JR  L1BFC

L1BEC:
;  3  A6 E7 0C 
		CP  r7,#0Ch
;1BEF  2  EB 0B    
		JR  NZ,L1BFC
;1BF1  3  06 E6 10 
		ADD r6,#10h
;1BF4  3  66 E6 E0 
		TCM  r6,#0E0h
;1BF7  2  EB 03    
		JR  NZ,L1BFC
;1BF9  3  56 E6 1F 
		AND  r6,#1Fh
L1BFC:
;  2  92 64    
		LDE  @rr4,r6 ;
L1BFE:
;  2  89 1C    
		LD  1Ch,r8
;1C00  2  99 1D    
		LD  1Dh,r9
;1C02  3  D6 1B 42 
		CALL L1B42
;1C05  2  6B 01    
		JR  Z,L1C08
L1C07:
;  1  AF       
		RET

L1C08:
;  3  D6 1B 34 
		CALL L1B34
;1C0B  3  76 E7 80 
		TM   r7,#80h
;1C0E  2  EB F7    
		JR  NZ,L1C07		; RET
;1C10  3  D6 1C 5B 
		CALL L1C5B
;1C13  3  76 30 04 
		TM   30h,#04h
;1C16  2  6B 3B    
		JR  Z,L1C53	; RET
;1C18  2  6C 40    
		LD   r6,#40h
;1C1A  2  7C B1    
		LD   r7,#0B1h
;1C1C  2  82 46    
		LDE  r4,@rr6
;1C1E  2  38 E4    
		LD  r3,r4
;1C20  3  56 E4 0F 
		AND  r4,#0Fh
;1C23  1  7E       
		INC  r7
;1C24  2  82 56    
		LDE  r5,@rr6
;1C26  2  8C 40    
		LD   r8,#40h
;1C28  2  9C B5    
		LD   r9,#0B5h
;1C2A  2  AC 04    
		LD   r10,#04h
L1C2C:
;  2  82 08    
		LDE  r0,@rr8
;1C2E  2  28 E0    
		LD  r2,r0
;1C30  3  56 E0 0F 
		AND  r0,#0Fh
;1C33  1  9E       
		INC  r9
;1C34  2  82 18    
		LDE  r1,@rr8
;1C36  3  76 E0 0F 
		TM   r0,#0Fh
;1C39  2  6B 1A    
		JR  Z,L1C55
;1C3B  2  A2 04    
		CP  r0,r4
;1C3D  2  EB 16    
		JR  NZ,L1C55
;1C3F  2  A2 15    
		CP  r1,r5
;1C41  2  EB 12    
		JR  NZ,L1C55
;1C43  2  00 E9    
		DEC r9
;1C45  3  A4 38 E9 
		CP  r9,38h
;1C48  2  EB 0A    
		JR  NZ,L1C54
;1C4A  3  56 30 BB 
		AND  30h,#0BBh
;1C4D  3  76 3A 01 
		TM   3Ah,#01h
;1C50  3  ED 1F 2A 
		JP  NZ,L1F2A
L1C53:
;  1  AF       
		RET

L1C54:
;  1  9E       
		INC  r9
L1C55:
;  3  06 E9 04 
		ADD r9,#04h	; ***
;1C58  2  AA D2    
		DJNZ  r10,L1C2C
;1C5A  1  AF       
		RET

L1C5B:
;  2  6C 40    
		LD   r6,#40h
;1C5D  2  7C B1    
		LD   r7,#0B1h
;1C5F  2  82 46    
		LDE  r4,@rr6
;1C61  2  38 E4    
		LD  r3,r4
;1C63  3  56 E4 1F 
		AND  r4,#1Fh
;1C66  1  7E       
		INC  r7
;1C67  2  82 56    
		LDE  r5,@rr6
;1C69  2  8C 40    
		LD   r8,#40h
;1C6B  2  9C B3    
		LD   r9,#0B3h
;1C6D  2  AC 04    
		LD   r10,#04h
L1C6F:
;  2  82 08    
		LDE  r0,@rr8
;1C71  2  28 E0    
		LD  r2,r0
;1C73  3  56 E0 1F 
		AND  r0,#1Fh
;1C76  1  9E       
		INC  r9
;1C77  2  82 18    
		LDE  r1,@rr8
;1C79  3  76 E0 0F 
		TM   r0,#0Fh
;1C7C  2  6B 24    
		JR  Z,L1CA2
;1C7E  2  A2 04    
		CP  r0,r4
;1C80  2  EB 20    
		JR  NZ,L1CA2
;1C82  2  A2 15    
		CP  r1,r5
;1C84  2  EB 1C    
		JR  NZ,L1CA2
;1C86  3  56 E2 E0 
		AND  r2,#0E0h		; ***
;1C89  3  56 E3 E0 
		AND  r3,#0E0h
;1C8C  3  A6 E2 E0 
		CP  r2,#0E0h
;1C8F  2  6B 04    
		JR  Z,L1C95
;1C91  2  A2 23    
		CP  r2,r3
;1C93  2  EB 0D    
		JR  NZ,L1CA2
L1C95:
;  2  70 E9    
		PUSH r9
;1C97  3  06 E9 03 
		ADD r9,#03h
;1C9A  2  82 58    
		LDE  r5,@rr8
;1C9C  2  50 E9    
		POP  r9
;1C9E  2  42 55    
		OR   r5,r5
;1CA0  2  EB 06    
		JR  NZ,L1CA8
L1CA2:
;  3  06 E9 04 
		ADD r9,#04h
;1CA5  2  AA C8    
		DJNZ  r10,L1C6F
L1CA7:
;  1  AF       
		RET

L1CA8:
;  1  9E       
		INC  r9
;1CA9  2  99 38    
		LD  38h,r9
;1CAB  3  A6 61 00 
		CP	61h,#00h
;1CAE  2  6B 0C    
		JR  Z,L1CBC
;1CB0  3  76 3A 01 
		TM   3Ah,#01h
;1CB3  2  EB 0E    
		JR  NZ,L1CC3
;1CB5  2  70 E9    
		PUSH r9
;1CB7  3  D6 1E 56 
		CALL L1E56
;1CBA  2  50 E9    
		POP  r9
L1CBC:
;  2  70 E9    
		PUSH r9
;1CBE  3  D6 1F 2A 
		CALL L1F2A
;1CC1  2  50 E9    
		POP  r9
L1CC3:
;  3  56 36 BF 
		AND  36h,#0BFh
;1CC6  3  46 33 02 
		OR   33h,#02h
;1CC9  3  D6 1F 79 
		CALL L1F79
;1CCC  3  46 30 44 
		OR   30h,#44h
;1CCF  2  8C 40    
		LD   r8,#40h
;1CD1  2  82 58    
		LDE  r5,@rr8
;1CD3  3  06 E9 02 
		ADD r9,#02h
;1CD6  2  82 58    
		LDE  r5,@rr8
;1CD8  2  59 3D    
		LD  3Dh,r5
;1CDA  3  D6 1E F2 
		CALL L1EF2
;1CDD  2  8C 40    
		LD   r8,#40h
;1CDF  2  98 38    
		LD  r9,38h
;1CE1  2  82 58    
		LDE  r5,@rr8 
;1CE3  3  76 E5 80 
		TM   r5,#80h
;1CE6  2  6B BF    
		JR  Z,L1CA7		; RET
;1CE8  3  46 36 10 
		OR   36h,#10h
;1CEB  3  56 E5 7F 
		AND  r5,#7Fh
;1CEE  2  92 58    
		LDE  @rr8,r5 ;
;1CF0  1  AF       
		RET

; ???
;1CF1  3  D6 1E F2 
		CALL L1EF2
;1CF4  3  56 30 EF 
		AND  30h,#0EFh
L1CF7:
;  2  B0 18    
		CLR  18h
;1CF9  2  B0 1A    
		CLR  1Ah
;1CFB  3  76 30 10 
		TM   30h,#10h
;1CFE  2  6B 03    
		JR  Z,L1D03 
;1D00  3  E6 31 02 
		LD   31h,#02h
L1D03:
;  3  A6 63 19 
		CP  63h,#19h
;1D06  2  6B 69    
		JR  Z,L1D71
;1D08  3  A6 63 11 
		CP  63h,#11h
;1D0B  2  6B 64    
		JR  Z,L1D71
;1D0D  3  A6 63 90 
		CP  63h,#90h
;1D10  2  6B 5F    
		JR  Z,L1D71
;1D12  3  A6 63 10 
		CP  63h,#10h
;1D15  2  6B 1B    
		JR  Z,L1D32
;1D17  3  D6 1B 42 
		CALL L1B42
;1D1A  2  EB 08    
		JR  NZ,L1D24
;1D1C  3  76 30 04 
		TM   30h,#04h
;1D1F  2  6B 06    
		JR  Z,L1D27
;1D21  3  A6 63 18 
		CP  63h,#18h
L1D24:
;  3  ED 1D A9 
		JP  NZ,L1DA9
L1D27:
;  3  76 36 40 
		TM   36h,#40h
;1D2A  2  6B 06    
		JR  Z,L1D32
;1D2C  3  E6 61 08 
		LD   61h,#08h
;1D2F  3  56 36 DF 
		AND  36h,#0DFh
L1D32:
;  3  D6 1B 34 
		CALL L1B34
;1D35  3  76 E7 20 
		TM   r7,#20h
;1D38  2  6B 37    
		JR  Z,L1D71
;1D3A  3  76 63 80 
		TM   63h,#80h
;1D3D  2  EB 32    
		JR  NZ,L1D71
;1D3F  3  76 30 10 
		TM   30h,#10h
;1D42  2  EB 2D    
		JR  NZ,L1D71
;1D44  3  A6 61 08 
		CP  61h,#08h
;1D47  2  EB 0A    
		JR  NZ,L1D53
;1D49  3  A6 63 14 
		CP  63h,#14h
;1D4C  2  6B 23    
		JR  Z,L1D71
;1D4E  3  A6 62 0E 
		CP  62h,#0Eh
;1D51  2  6B 1E    
		JR  Z,L1D71
L1D53:
;  3  A6 61 02 
		CP  61h,#02h
;1D56  2  EB 05    
		JR  NZ,L1D5D
;1D58  3  A6 63 18 
		CP  63h,#18h
;1D5B  2  6B 14    
		JR  Z,L1D71
L1D5D:
;  3  A6 61 12 
		CP  61h,#12h
;1D60  2  EB 05    
		JR  NZ,L1D67
;1D62  3  A6 63 19 
		CP  63h,#19h
;1D65  2  6B 0A    
		JR  Z,L1D71
L1D67:
;  3  A6 61 00 
		CP  61h,#00h
;1D6A  2  EB 3D    
		JR  NZ,L1DA9
;1D6C  3  A6 63 10 
		CP  63h,#10h
;1D6F  2  6B 38    
		JR  Z,L1DA9
L1D71:
;  2  AC 03    
		LD   r10,#03h
;1D73  2  B8 61    
		LD  r11,61h
;1D75  2  90 EB    
		RL  r11
;1D77  3  D6 10 FC 
		CALL L10FC ; lookup
;1D7A  2  A0 EC    
		INCW rr12
L1D7C:
;  2  C2 0C    
		LDC  r0,@rr12	; ***
;1D7E  3  A6 E0 0F 
		CP  r0,#0Fh
;1D81  2  6B 0F    
		JR  Z,L1D92
;1D83  3  76 E0 40 
		TM   r0,#40h
;1D86  2  EB 25    
		JR  NZ,L1DAD
;1D88  3  76 E0 80 
		TM   r0,#80h
;1D8B  2  6B 20    
		JR  Z,L1DAD
;1D8D  3  A4 63 E0 
		CP  r0,63h
;1D90  2  EB 20    
		JR  NZ,L1DB2
L1D92:
;  2  80 EC    
		DECW rr12
;1D94  2  C2 0C    
		LDC  r0,@rr12	; ***
;1D96  3  A6 E0 C0 
		CP  r0,#0C0h
;1D99  2  6B 0E    
		JR  Z,L1DA9
;1D9B  2  09 61    
		LD  61h,r0
;1D9D  2  A0 EC    
		INCW rr12
;1D9F  2  A0 EC    
		INCW rr12
;1DA1  2  0C 22    
		LD   r0,#22h
;1DA3  2  C3 0C    
		LDCI @r0,@rr12	; ***
;1DA5  2  C3 0C    
		LDCI @r0,@rr12	; ***
;1DA7     D4 E2    
		CALL @rr2
L1DA9:
;	 E6 5C 81 
		LD   5Ch,#81h
;1DAC  1  AF       
		RET

L1DAD:
;  3  A4 62 E0 
		CP  r0,62h
;1DB0  2  6B E0    
		JR  Z,L1D92 
L1DB2:
;3  06 ED 04 
		ADD r13,#04h
;1DB5  3  16 EC 00 
		ADC  r12,#00h
;1DB8  2  8B C2    
		JR  L1D7C
;1DBA  3  D6 1E 75 
		CALL L1E75
;1DBD  2  6B 0C    
		JR  Z,L1DCB
;1DBF  3  D6 1B 34 
		CALL L1B34
;1DC2  3  76 E7 80 
		TM   r7,#80h
;1DC5  2  6B 04    
		JR  Z,L1DCB
;1DC7  3  E6 61 00 
		LD   61h,#00h
;1DCA  1  AF       
		RET

L1DCB:
;  3  46 30 10 
		OR   30h,#10h
;1DCE  3  D6 1E 99 
		CALL L1E99
;1DD1  3  46 33 08 
		OR   33h,#08h
;1DD4  3  56 3E 1F 
		AND  3Eh,#1Fh
;1DD7  2  8B 15    
		JR  L1DEE
;1DD9  3  D6 1E 75 
		CALL L1E75
;1DDC  2  6B 04    
		JR  Z,L1DE2
;1DDE  3  E6 61 0A 
		LD   61h,#0Ah 
;1DE1  1  AF       
		RET

L1DE2:
;  3  D6 1E 99 
		CALL L1E99
;1DE5  3  56 3E 1F 
		AND  3Eh,#1Fh
;1DE8  3  E6 37 CC 
		LD   37h,#0CCh
;1DEB  3  D6 1E 8A 
		CALL L1E8A
L1DEE:
;  3  46 3E 40 
		OR   3Eh,#40h
;1DF1  2  6C 40    
		LD   r6,#40h
;1DF3  2  7C 02    
		LD   r7,#02h
;1DF5  2  82 86    
		LDE  r8,@rr6
;1DF7  1  7E       
		INC  r7
;1DF8  2  82 96    
		LDE  r9,@rr6
;1DFA  2  F0 E9    
		SWAP r9
;1DFC  2  58 E9    
		LD  r5,r9
;1DFE  3  56 E9 F0 
		AND  r9,#0F0h
;1E01  3  44 63 E9 
		OR   r9,63h
;1E04  2  F0 E8    
		SWAP r8
;1E06  3  56 E8 F0 
		AND  r8,#0F0h
;1E09  3  56 E5 0F 
		AND  r5,#0Fh
;1E0C  2  42 85    
		OR   r8,r5
;1E0E  2  92 96    
		LDE  @rr6,r9 ;
;1E10  2  00 E7    
		DEC r7
;1E12  2  92 86    
		LDE  @rr6,r8 ;
;1E14  1  AF       
		RET

; ???
;1E15  3  56 36 BF 
		AND  36h,#0BFh
;1E18  3  76 3E 40 
		TM   3Eh,#40h
;1E1B  2  EB 03    
		JR  NZ,L1E20
;1E1D  3  46 3E 80 
		OR   3Eh,#80h
L1E20:
;  3  D6 1E A6 
		CALL L1EA6
;1E23  2  EB 03    
		JR  NZ,L1E28		; RET
;1E25  3  46 33 02 
		OR   33h,#02h
L1E28:
;  1  AF       
		RET

; NO ENTRY ???
;1E29  3  D6 1E A6 
		CALL L1EA6
;1E2C  2  EB 2B    
		JR  NZ,L1E59
L1E2E:
;  3  E6 61 0A 
		LD   61h,#0Ah
;1E31  2  5C FA    
		LD   r5,#0FAh
;1E33  2  8B 13    
		JR  L1E48
;1E35  3  D6 1E 7F 
		CALL L1E7F
;1E38  2  DC 04    
		LD   r13,#04h
;1E3A  3  D6 05 CF 
		CALL L05CF
;1E3D  3  D6 1E 99 
		CALL L1E99
;1E40  3  E6 37 CC 
		LD   37h,#0CCh
;1E43  3  56 3E 1F 
		AND  3Eh,#1Fh
;1E46  2  5C EA    
		LD   r5,#0EAh
L1E48:
;  3  8D 17 3B 
		JP  L173B

;1E4B  3  D6 1E B2 
		CALL L1EB2
;1E4E  2  EB DE    
		JR  NZ,L1E2E
;1E50  3  D6 1E 7F 
		CALL L1E7F
;1E53  3  D6 05 CF 
		CALL L05CF
L1E56:
;  3  D6 1B 29 
		CALL L1B29
L1E59:
;  3  E6 61 00 
		LD   61h,#00h
;1E5C  3  56 33 F7 
		AND  33h,#0F7h
;1E5F  3  56 30 AF 
		AND  30h,#0AFh
;1E62  3  56 30 7F 
		AND  30h,#7Fh
;1E65  1  AF       
		RET

; NO ENTRY ???
;1E66  3  D6 1E 75 
		CALL L1E75
;1E69  2  6B 04    
		JR  Z,L1E6F
;1E6B  3  E6 61 0A 
		LD   61h,#0Ah
;1E6E  1  AF       
		RET

L1E6F:
;  3  56 33 F7 
		AND  33h,#0F7h
;1E72  3  8D 1C F7 
		JP  L1CF7

L1E75:
;  2  6C 40    
		LD   r6,#40h
;1E77  2  7C 0D    
		LD   r7,#0Dh
;1E79  2  82 96    
		LDE  r9,@rr6
;1E7B  3  76 E9 0F 
		TM   r9,#0Fh
;1E7E  1  AF       
		RET

L1E7F:
;  2  AC 02    
		LD   r10,#02h
;1E81  2  CC 40    
		LD   r12,#40h
;1E83  2  DC 55    
		LD   r13,#55h
;1E85  2  EC 40    
		LD   r14,#40h
;1E87  2  FC 02    
		LD   r15,#02h
;1E89  1  AF       
		RET

L1E8A:
;  2  F0 37    
		SWAP 37h
;1E8C  3  56 37 F0 
		AND  37h,#0F0h
;1E8F  3  44 63 37 
		OR   37h,63h
;1E92  2  58 37    
		LD  r5,37h
;1E94  2  8B B2    
		JR  L1E48

L1E96:
;  2  4C 00    
		LD   r4,#00h
;1E98  3  0D 		; ???? JP 4CFF  ???
		DB	0Dh

L1E99:
;    4C FF    
		LD   r4,#0FFh
; 1E9B  2  2C 40    
		LD   r2,#40h
; 1E9D  2  3C 02    
		LD   r3,#02h
; 1E9F  2  92 42    
		LDE  @rr2,r4 ;
; 1EA1  1  3E       
		INC  r3
; 1EA2  2  92 42    
		LDE  @rr2,r4 ;
; 1EA4  1  3E       
		INC  r3
; 1EA5  1  AF       
		RET

L1EA6:
;  3  D6 1E 7F 
		CALL L1E7F
;1EA9  3  D6 1E 75 
		CALL L1E75
;1EAC  2  6B 09    
		JR  Z,L1EB7
;;1EAE  2  DC 11    
		LD   r13,#11h
;1EB0  2  8B 05    
		JR  L1EB7

L1EB2:
;  3  D6 1E 7F 
		CALL L1E7F
;1EB5  2  DC 04    
		LD   r13,#04h
L1EB7:
;  2  82 4C    
		LDE  r4,@rr12
;1EB9  2  82 5E    
		LDE  r5,@rr14
;1EBB  2  A2 45    
		CP  r4,r5
;1EBD  2  EB 06    
		JR  NZ,L1EC5		; RET
;1EBF  1  DE       
		INC  r13
;1EC0  1  FE       
		INC  r15
;1EC1  2  AA F4    
		DJNZ  r10,L1EB7
;1EC3  2  B2 44    
		XOR  r4,r4
L1EC5:
;  1  AF       
		RET

; ???
;1EC6  3  D6 1B 34 
		CALL L1B34
;1EC9  3  76 E7 80 
		TM   r7,#80h
;1ECC  2  EB 11    
		JR  NZ,L1EDF		; RET
;1ECE  3  D6 1E 96 
		CALL L1E96
;1ED1  3  D6 1E A6 
		CALL L1EA6
;1ED4  2  EB 09    
		JR  NZ,L1EDF		; RET
;1ED6  3  E6 61 14 
		LD   61h,#14h
;1ED9  3  46 30 10 
		OR   30h,#10h
;1EDC  3  46 33 08 
		OR   33h,#08h
L1EDF:
;  1  AF       
		RET

; ???
;1EE0  3  56 3E EF 
		AND  3Eh,#0EFh
;1EE3  3  46 36 20 
		OR   36h,#20h
;1EE6  3  E4 63 3D 
		LD   3Dh,63h
;1EE9  3  E6 1A 25 
		LD   1Ah,#25h
;1EEC  1  AF       
		RET

; ???
;1EED  2  F0 3D    
		SWAP 3Dh
;1EEF  3  44 63 3D 
		OR   3Dh,63h
L1EF2:
;  3  D6 20 3E 
		CALL L203E
;1EF5  3  56 36 DF 
		AND  36h,#0DFh
;1EF8  3  44 3D 3D 
		OR   3Dh,3Dh
;1EFB  2  EB 03    
		JR  NZ,L1F00
;1EFD  3  E4 3B 3D 
		LD   3Dh,3Bh
L1F00:
;  3  E4 3C 3B 
		LD   3Bh,3Ch
;1F03  3  56 36 EF 
		AND  36h,#0EFh
L1F06:
;3  56 30 5F 
		AND  30h,#5Fh
;1F09  3  A6 61 1F 
		CP  61h,#1Fh
;1F0C  2  6B 08    
		JR  Z,L1F16
;1F0E  3  A6 61 20 
		CP  61h,#20h
;1F11  2  6B 03    
		JR  Z,L1F16
;1F13  3  56 30 BF 
		AND  30h,#0BFh
L1F16:
;  3  56 3A BF 
		AND  3Ah,#0BFh
;1F19  3  E4 3D 3C 
		LD   3Ch,3Dh
;1F1C  2  18 3D    
		LD  r1,3Dh
L1F1E:
;3  D6 17 6F 
		CALL L176F
;1F21  3  8D 19 D9 
		JP  L19D9

; ???
;1F24  3  56 33 EF 
		AND  33h,#0EFh
;1F27  3  46 36 04 
		OR   36h,#04h
; enrty point
L1F2A:
;  3  56 30 AB 
		AND  30h,#0ABh
;1F2D  2  B0 31    
		CLR  31h
;1F2F  3  56 33 F5 
		AND  33h,#0F5h
;1F32  3  56 36 EF 
		AND  36h,#0EFh
;1F35  3  B6 3A 01 
		XOR  3Ah,#01h
;1F38  3  76 3A 01 
		TM   3Ah,#01h
;1F3B  2  6B 14    
		JR  Z,L1F51
;1F3D  3  56 02 FE 
		AND  02h,#0FEh
;1F40  3  46 33 20 
		OR   33h,#20h
;1F43  3  E6 61 02 
		LD   61h,#02h
;1F46  3  56 58 BF 
		AND  58h,#0BFh
;1F49  3  D6 1F 79 
		CALL L1F79
;1F4C  3  46 58 80 
		OR   58h,#80h
;1F4F  2  8B 09    
		JR  L1F5A

L1F51:
;  3  46 02 01 
		OR   02h,#01h
;1F54  3  E6 61 00 
		LD   61h,#00h
;1F57  3  E4 3C 3B 
		LD   3Bh,3Ch
L1F5A:
;  3  8D 1B 29 
		JP  L1B29
;1F5D  3  B6 58 40 
		XOR  58h,#40h
;1F60  1  AF       
		RET

; ???
;1F61  3  56 58 BF 
		AND  58h,#0BFh
;1F64  2  08 58    
		LD  r0,58h
;1F66  3  56 E0 3F 
		AND  r0,#3Fh
;1F69  2  1C 36    
		LD   r1,#36h
;1F6B  3  76 66 02 
		TM   66h,#02h
;1F6E  2  6B 02    
		JR  Z,L1F72
;1F70  2  1C 3E    
		LD   r1,#3Eh
L1F72:
;  2  A2 01    
		CP  r0,r1
;1F74  2  6B 1B    
		JR  Z,L1F91		; RET
;1F76  2  20 58    
		INC  58h
;1F78  1  AF       
		RET

L1F79:
;  3  E6 58 29 
		LD   58h,#29h
;1F7C  3  76 66 02 
		TM   66h,#02
;1F7F  2  6B 03    
		JR  Z,L1F84
;1F81  3  E6 58 31 
		LD   58h,#31h
L1F84:
;  1  AF       
		RET

;1F85  2  08 58    
		LD  r0,58h
;1F87  3  56 E0 3F 
		AND  r0,#3Fh
;1F8A  3  A6 E0 01 
		CP  r0,#01h
;1F8D  2  6B 02    
		JR  Z,L1F91
;1F8F  2  00 58    
		DEC 58h
L1F91:
;  1  AF       
		RET

;1F92  3  56 3E EF 
		AND  3Eh,#0EFh
;1F95  3  E6 18 2D 
		LD   18h,#2Dh
;1F98  1  AF       
		RET
;1F99  2  8C 48    
		LD   r8,#48h
;1F9B  2  8B 02    
		JR  L1F9F
;1F9D  2  8C 3B    
		LD   r8,#3Bh
L1F9F:
;  3  46 36 80 
		OR   36h,#80h
;1FA2  3  46 1B 08 
		OR   1Bh,#08h
;1FA5  3  D6 1F DA 
		CALL L1FDA
;1FA8  2  B2 04    
		XOR  r0,r4
;1FAA  2  92 06    
		LDE  @rr6,r0 ;
;1FAC  1  AF       
		RET

; ???
;1FAD  3  56 3E EF 
		AND  3Eh,#0EFh
;1FB0  2  8C 48    
		LD   r8,#48h
;1FB2  2  8B 02    
		JR  L1FB6

L1FB4:
;  2  8C 3B    
		LD   r8,#3Bh
L1FB6:
;  2  38 3C    
		LD  r3,3Ch
L1FB8:
;  3  06 E3 01 
		ADD r3,#01h
;1FBB  2  40 E3    
		DA  r3
;1FBD  2  EB 01    
		JR  NZ,L1FC0
;1FBF  1  3E       
		INC  r3
L1FC0:
;  3  D6 1F DC 
		CALL L1FDC
;1FC3  2  72 04    
		TM   r0,r4
;1FC5  2  6B 0A    
		JR  Z,L1FD1
;1FC7  3  A4 3C E3 
		CP  r3,3Ch
;1FCA  2  6B 2F    
		JR  Z,L1FFB		; RET
;1FCC  2  39 3D    
		LD  3Dh,r3
;1FCE  3  8D 20 3B 
		JP  L203B

L1FD1:
;  3  A4 3C E3 
		CP  r3,03Ch
;1FD4  2  EB E2    
		JR  NZ,L1FB8
;1FD6  3  46 3E 10 
		OR   3Eh,#10h
;1FD9  1  AF       
		RET

L1FDA:
;  2  38 3C    
		LD  r3,3Ch
L1FDC:
;  2  18 E3    
		LD  r1,r3
;1FDE  3  D6 19 FE 
		CALL L19FE
;1FE1  2  78 E1    
		LD  r7,r1
;1FE3  3  56 E7 F8 
		AND  r7,#0F8h
;1FE6  2  F0 E7    
		SWAP r7
;1FE8  2  90 E7    
		RL  r7
;1FEA  2  02 78    
		ADD  r7,r8
;1FEC  3  56 E1 07 
		AND  r1,#07h
;1FEF  1  1E       
		INC  r1
;1FF0  2  B0 E4    
		CLR  r4
;1FF2  1  DF       
		SCF
L1FF3:
;  2  10 E4    
		RLC  r4
;1FF5  2  1A FC    
		DJNZ  r1,L1FF3 
;1FF7  2  6C 40    
		LD   r6,#40h
;1FF9  2  82 06    
		LDE  r0,@rr6
L1FFB:
;  1  AF       
		RET

; ???
;1FFC  3  56 3E EF 
		AND  3Eh,#0EFh
;1FFF  3  E6 37 FF 
		LD   37h,#0FFh
;2002  3  E6 38 F7 
		LD   38h,#0F7h
;2005  3  E6 18 05 
		LD   18h,#05h
;2008  3  76 63 80 
		TM   63h,#80h
;200B  2  6B 03    
		JR  Z,L2010
;200D  3  E6 18 02 
		LD   18h,#02h
L2010:
;  3  44 38 38 
		OR   38h,38h
;2013  2  6B 09    
		JR  Z,L201E
;2015  2  20 37    
		INC  37h
;2017  2  EB 30    
		JR  NZ,L2049
;2019  3  E6 37 FB 
		LD   37h,#0FBh
;201C  2  20 38    
		INC  38h
L201E:
;  3  E4 3C 3D 
		LD   3Dh,3Ch
;2021  3  A6 62 1A 
		CP  62h,#1Ah
;2024  2  EB 0B    
		JR  NZ,L2031
;2026  3  06 3D 01 
		ADD 3Dh,#01h
;2029  2  40 3D    
		DA  3Dh
;202B  2  EB 0E    
		JR  NZ,L203B
;202D  2  20 3D    
		INC  3Dh
;202F  2  8B 0A    
		JR  L203B

; decrement channel number ???
; number is in 3D
L2031:
;  3  26 3D 01 
		SUB  3Dh,#01h
;2034  2  40 3D    
		DA  3Dh
;2036  2  EB 03    
		JR  NZ,L203B 
;2038  3  E6 3D 99 
		LD   3Dh,#99h
L203B:
;  3  8D 1F 00 
		JP  L1F00

L203E:
;  3  E6 61 02 
		LD   61h,#02h
;2041  3  76 3A 01 
		TM   3Ah,#01h
;2044  2  EB 03    
		JR  NZ,L2049
;2046  3  E6 61 0B 
		LD   61h,#0Bh
L2049:
;  1  AF       
		RET

;
T204A:
;  3  56 30 BF 
		AND  30h,#0BFh
;204D  3  46 33 18 
		OR   33h,#18h
;2050  3  46 3A 01 
		OR   3Ah,#01h
;2053  3  E6 3D 03 
		LD   3Dh,#03h
;2056  3  E6 4F 41 
		LD   4Fh,#41h
;2059  3  E6 4E 5B 
		LD   4Eh,#5Bh
;205C  3  8D 1F 06 
		JP  L1F06

;205F  1  AF       
		RET
;2060  2  0C 40    
		LD   r0,#40h
;2062  2  1C 5A    
		LD   r1,#5Ah
;2064  2  B0 E2    
		CLR  r2
;2066  2  92 20    
		LDE  @rr0,r2 ;
;2068  2  1C 57    
		LD   r1,#57h
;206A  3  56 66 EF 
		AND  66h,#0EFh
;206D  1  AF       
		RET

L206E:
;  3  E6 5B 82 
		LD   5Bh,#82h
;2071  2  8B 1A    
		JR  L208D

L2073:
;  3  B6 54 40 
		XOR  54h,#40h
;2076  3  76 54 E0 
		TM   54h,#0E0h
;2079  2  EB 4E    
		JR  NZ,L20C9
;207B  3  E4 54 53 
		LD   53h,54h
;207E  3  E6 5B 03 
		LD   5Bh,#03h
L2081:
;  3  76 FA 10 
		TM   IRQ,#10h ; check for IRQ4
;2084  2  EB 01    
		JR  NZ,L2087 
;2086  1  AF       
		RET

L2087:
;  3  E6 17 03 
		LD   17h,#03h
;208A  3  E6 5B 84 
		LD   5Bh,#84h
L208D:
;  3  E6 50 09 
		LD   50h,#09h
;2090  3  E6 52 0F 
		LD   52h,#0Fh
;2093  1  8F       
		DI
;2094  3  46 FB 01 
		OR   IMR,#01h ; enable IRQ0
;2097  1  9F       
		EI
;2098  1  AF       
		RET

; ???
L2099:
;  2  B0 17    
		CLR  17h
;209B  3  76 FA 10 
		TM   IRQ,#10h ; check for IRQ4
;209E  2  EB 01    
		JR  NZ,L20A1
;20A0  1  AF       
		RET

L20A1:
;  3  B6 54 40 
		XOR  54h,#40h
;20A4  3  76 54 E0 
		TM   54h,#0E0h
;20A7  2  EB C5    
		JR  NZ,L206E
;20A9  3  A4 54 53 
		CP  53h,54h
;20AC  2  EB C0    
		JR  NZ,L206E
L20AE:
;  2  B8 54    
		LD  r11,54h
;20B0  2  AC 02    
		LD   r10,#02h
;20B2  3  D6 10 FC 
		CALL L10FC ; lookup
;20B5  2  C9 63    
		LD  63h,r12
;20B7  2  C9 62    
		LD  62h,r12
;20B9  3  56 62 7F 
		AND  62h,#7Fh
;20BC  3  76 EC 10 
		TM   r12,#10h
;20BF  2  EB 03    
		JR  NZ,L20C4
;20C1  3  E6 62 0E 
		LD   62h,#0Eh
L20C4:
;  3  E6 5C 01 
		LD   5Ch,#01h
;20C7  2  8B A5    
		JR  L206E

; INDEXED ADDRESSING incl.
L20C9:
;  3  E6 5B 05 
		LD   5Bh,#05h
;20CC  2  B0 17    
		CLR  17h
;20CE  3  76 FA 10 
		TM   IRQ,#10h ; check for IRQ4
;20D1  2  EB 9B    
		JR  NZ,L206E
;20D3  1  AF       
		RET

L20D4:
;  3  56 30 7F 
		AND  30h,#7Fh
;20D7  3  46 30 40 
		OR   30h,#40h
;20DA  2  B0 44    
		CLR  44h
;20DC  2  8B 05    
		JR  L20E3

;20DE  2  20 44    
		INC  44h
;20E0  3  56 44 03 
		AND  44h,#03h
L20E3:
;  2  BC 28    
		LD   r11,#28h
;20E5  3  D6 21 E1 
		CALL L21E1
;20E8  2  58 44    
		LD  r5,44h
;20EA  1  5E       
		INC  r5
;20EB  3  8D 17 56 
		JP  L1756

L20EE:
;  2  6C 40    
		LD   r6,#40h
;20F0  2  7C 02    
		LD   r7,#02
;20F2  1  AF       
		RET

;20F3  2  9C B3    
		LD   r9,#0B3h
;20F5  3  D6 22 E3 
		CALL L22E3
;20F8  3  D6 20 EE 
		CALL L20EE
;20FB  2  82 B8    
		LDE  r11,@rr8
;20FD  2  92 B6    
		LDE  @rr6,r11 ;
;20FF  2  8B 0A    
		JR  L210B

;2101  3  D6 20 EE 
		CALL L20EE
;2104  2  82 B6    
		LDE  r11,@rr6
;2106  3  06 EB 20 
		ADD r11,#20h
;2109  2  92 B6    
		LDE  @rr6,r11 ;
L210B:
;  2  F0 EB    
		SWAP r11
;210D  2  90 EB    
		RL  r11
;210F  3  56 EB 1C 
		AND  r11,#1Ch
;2112  3  8D 21 E1 
		JP  L21E1

;2115  2  9C B3    
		LD   r9,#0B3h
;2117  3  D6 22 E3 
		CALL L22E3
;211A  3  D6 20 EE 
		CALL L20EE
;211D  2  82 B8    
		LDE  r11,@rr8
;211F  3  56 EB 1F 
		AND  r11,#1Fh
;2122  2  82 A6    
		LDE  r10,@rr6
;2124  3  56 EA E0 
		AND  r10,#0E0h
;2127  2  42 BA    
		OR   r11,r10
;2129  2  92 B8    
		LDE  @rr8,r11 ;
L212B:
;  3  46 30 80 
		OR   30h,#80h
;212E  2  9C B3    
		LD   r9,#0B3h
;2130  3  D6 22 E3 
		CALL L22E3
L2133:
;3  D6 20 EE 
		CALL L20EE
;2136  2  82 48    
		LDE  r4,@rr8
;2138  3  56 E4 0F 
		AND  r4,#0Fh
;213B  2  58 E4    
		LD  r5,r4
;213D  3  A6 E4 0A 
		CP  r4,#0Ah
;2140  2  7B 07    
		JR  C,L2149
;2142  2  5C 10    
		LD   r5,#10h
;2144  3  26 E4 0A 
		SUB  r4,#0Ah
;2147  2  42 54    
		OR   r5,r4
L2149:
;  2  92 56    
		LDE  @rr6,r5 ;
;214B  1  7E       
		INC  r7
;214C  1  9E       
		INC  r9
;214D  2  82 48    
		LDE  r4,@rr8 
;214F  2  92 46    
		LDE  @rr6,r4 ;
;2151  2  00 E7    
		DEC r7
;2153  2  82 56    
		LDE  r5,@rr6
;2155  3  76 E5 F0 
		TM   r5,#0F0h
;2158  2  EB 03    
		JR  NZ,L215D
;215A  3  46 E5 C0 
		OR   r5,#0C0h
L215D:
;  2  6C 4C    
		LD   r6,#4Ch
;215F  3  D6 17 58 
		CALL L1758 ; get LED codes for r05 and put them @r06
;2162  2  6C 40    
		LD   r6,#40h
;2164  2  7C 03    
		LD   r7,#03h
;2166  2  82 56    
		LDE  r5,@rr6
;2168  3  8D 17 56 
		JP  L1756

;216B  3  E6 37 CC 
		LD   37h,#0CCh
;216E  3  E6 38 CC 
		LD   38h,#0CCh
;2171  3  D6 20 EE 
		CALL L20EE
;2174  2  B0 E4    
		CLR  r4
;2176  2  92 46    
		LDE  @rr6,r4 ;
;2178  1  7E       
		INC  r7
;2179  2  92 46    
		LDE  @rr6,r4 ;
;217B  3  D6 24 9F 
		CALL L249F
L217E:
;  3  D6 20 EE 
		CALL L20EE
;2181  2  82 46    
		LDE  r4,@rr6 
;2183  1  7E       
		INC  r7 
;2184  2  82 56    
		LDE  r5,@rr6
;2186  3  D6 24 C8 
		CALL L24C8
;2189  2  92 56    
		LDE  @rr6,r5 ;
;218B  2  00 E7    
		DEC r7
;218D  2  92 46    
		LDE  @rr6,r4 ;
;218F  1  AF       
		RET

;2190  3  D6 20 EE 
		CALL L20EE
;2193  2  82 16    
		LDE  r1,@rr6
;2195  2  42 11    
		OR   r1,r1
;2197  2  6B 0F    
		JR  Z,L21A8
;2199  3  A6 E1 13 
		CP  r1,#13h
;219C  2  FB 2A    
		JR  NC,L21C8
;219E  1  7E       
		INC  r7
;219F  2  82 46    
		LDE  r4,@rr6
;21A1  3  A6 E4 60 
		CP  r4,#60h
;21A4  2  FB 22    
		JR  NC,L21C8
;21A6  2  00 E7    
		DEC r7
L21A8:
;  3  D6 19 FE 
		CALL L19FE
;21AB  2  9C B3    
		LD   r9,#0B3h
;21AD  3  D6 22 E3 
		CALL L22E3
;21B0  2  82 58    
		LDE  r5,@rr8
;21B2  3  56 E5 F0 
		AND  r5,#0F0h
;21B5  2  42 15    
		OR   r1,r5
;21B7  2  92 16    
		LDE  @rr6,r1 ;
;21B9  2  92 18    
		LDE  @rr8,r1 ;
;21BB  1  7E       
		INC  r7
;21BC  1  9E       
		INC  r9
;21BD  2  82 46    
		LDE  r4,@rr6
;21BF  2  92 48    
		LDE  @rr8,r4 ;
;21C1  2  48 E1    
		LD  r4,r1
;21C3  3  56 30 7F 
		AND  30h,#7Fh
;21C6  2  8B 10    
		JR  L21D8

L21C8:
;  3  E6 61 1A 
		LD   61h,#1Ah
;21CB  3  8D 21 2B 
		JP  L212B
;21CE  3  D6 20 EE 
		CALL L20EE
;21D1  2  82 46    
		LDE  r4,@rr6
;21D3  3  B6 E4 10 
		XOR  r4,#10h
;21D6  2  92 46    
		LDE  @rr6,r4 ;
L21D8:
;  2  BC 20    
		LD   r11,#20h
;21DA  3  76 E4 10 
		TM   r4,#10h
;21DD  2  6B 02    
		JR  Z,L21E1
;21DF  2  BC 24    
		LD   r11,#24h
L21E1:
;  2  AC 0B    
		LD   r10,#0Bh ;
;21E3  3  D6 10 FC 
		CALL L10FC ; lookup
;21E6  2  6C 4C    
		LD   r6,#4Ch
;21E8  2  F3 6D    
		LD  @r6,r13
;21EA  1  6E       
		INC  r6
;21EB  2  F3 6C    
		LD  @r6,r12
;21ED  1  6E       
		INC  r6
;21EE  2  A0 EA    
		INCW rr10
;21F0  1  6E       
		INC  r6
;21F1  2  82 5A    
		LDE  r5,@rr10
;21F3  2  F3 65    
		LD  @r6,r5
;21F5  2  A0 EA    
		INCW rr10
;21F7  2  00 E6    
		DEC r6
;21F9  2  82 5A    
		LDE  r5,@rr10
;21FB  2  F3 65    
		LD  @r6,r5
;21FD  1  AF       
		RET

; ???
;21FE  3  D6 20 EE 
		CALL L20EE
;2201  2  82 B6    
		LDE  r11,@rr6
;2203  2  7C B3    
		LD   r7,#0B3h
;2205  3  D6 22 F4 
		CALL L22F4
;2208  2  92 B6    
		LDE  @rr6,r11 ;
L220A:
;3  46 30 80 
		OR   30h,#80h
;220D  2  9C B5    
		LD   r9,#0B5h
;220F  3  D6 22 E3 
		CALL L22E3
;2212  3  8D 21 33 
		JP  L2133

;2215  3  E6 37 CC 
		LD   37h,#0CCh
;2218  3  E6 38 CC 
		LD   38h,#0CCh
;221B  3  D6 20 EE 
		CALL L20EE
;221E  2  B0 E4    
		CLR  r4
;2220  2  92 46    
		LDE  @rr6,r4 ;
;2222  1  7E       
		INC  r7
;2223  2  92 46    
		LDE  @rr6,r4 	;	***
;2225  3  D6 24 9F 
		CALL L249F
;2228  3  D6 20 EE 
		CALL L20EE
;222B  2  82 46    
		LDE  r4,@rr6
;222D  1  7E       
		INC  r7
;222E  2  82 56    
		LDE  r5,@rr6
;2230  3  D6 24 C8 
		CALL L24C8
;2233  2  92 56    
		LDE  @rr6,r5 ;
;2235  2  00 E7    
		DEC r7
;2237  2  92 46    
		LDE  @rr6,r4 ;
;2239  1  AF       
		RET

L223A:
;  3  E6 61 1D 
		LD   61h,#1Dh
;223D  2  8B CB    
		JR  L220A
;223F  3  D6 20 EE 
		CALL L20EE
;2242  2  82 16    
		LDE  r1,@rr6
;2244  2  42 11    
		OR   r1,r1
;2246  2  6B 0F    
		JR  Z,L2257
;2248  3  A6 E1 13 
		CP  r1,#13h
;224B  2  FB ED    
		JR  NC,L223A
;224D  1  7E       
		INC  r7
;224E  2  82 46    
		LDE  r4,@rr6
;2250  3  A6 E4 60 
		CP  r4,#60h
;2253  2  FB E5    
		JR  NC,L223A
;2255  2  00 E7    
		DEC r7
L2257:
;3  D6 19 FE 
		CALL L19FE
;225A  2  9C B5    
		LD   r9,#0B5h
;225C  3  D6 22 E3 
		CALL L22E3
;225F  2  82 58    
		LDE  r5,@rr8
;2261  3  56 E5 F0 
		AND  r5,#0F0h
;2264  2  42 15    
		OR   r1,r5
;2266  2  92 18    
		LDE  @rr8,r1 ;
;2268  1  7E       
		INC  r7
;2269  1  9E       
		INC  r9
;226A  2  82 46    
		LDE  r4,@rr6
;226C  2  92 48    
		LDE  @rr8,r4 ;
;226E  3  56 30 7F 
		AND  30h,#7Fh
L2271:
;  2  BC 2C    
		LD   r11,#2Ch
;2273  2  7C B5    
		LD   r7,#0B5h
;2275  3  D6 22 F4 
		CALL L22F4
;2278  2  82 56    
		LDE  r5,@rr6
;227A  3  76 E5 80 
		TM   r5,#80h
;227D  2  6B 02    
		JR  Z,L2281
;227F  2  BC 3C    
		LD   r11,#3Ch
L2281:
;  3  D6 21 E1 
		CALL L21E1
;2284  2  7C B7    
		LD   r7,#0B7h
;2286  3  D6 22 F4 
		CALL L22F4
;2289  2  82 56    
		LDE  r5,@rr6
;228B  2  7C 03    
		LD   r7,#03h
;228D  2  92 56    
		LDE  @rr6,r5 ;
;228F  3  D6 17 56 
		CALL L1756
;2292  3  E6 38 CC 
		LD   38h,#0CCh
;2295  2  7C B5    
		LD   r7,#0B5h
;2297  3  8D 22 F4 
		JP  L22F4

; ???
;229A  3  D6 20 EE 
		CALL L20EE
;229D  2  B0 E4    
		CLR  r4
;229F  2  92 46    
		LDE  @rr6,r4 ;
;22A1  1  7E       
		INC  r7
;22A2  2  92 46    
		LDE  @rr6,r4 ;
;22A4  3  D6 22 D6 
		CALL L22D6
;22A7  3  8D 21 7E 
		JP  L217E

;22AA  2  7C B5    
		LD   r7,#0B5h
;22AC  3  D6 22 F4 
		CALL L22F4
;22AF  2  82 56    
		LDE  r5,@rr6
;22B1  3  B6 E5 80 
		XOR  r5,#80h
;22B4  2  92 56    
		LDE  @rr6,r5 ;
;22B6  2  8B B9    
		JR  L2271
;22B8  2  6C 40    
		LD   r6,#40h
;22BA  2  7C 03    
		LD   r7,#03h
;22BC  2  82 56    
		LDE  r5,@rr6
;22BE  2  7C B7    
		LD   r7,#0B7h
;22C0  3  D6 22 F4 
		CALL L22F4
;22C3  2  92 56    
		LDE  @rr6,r5 ;
;22C5  2  00 E7    
		DEC r7
;22C7  2  00 E7    
		DEC r7
;22C9  2  82 56    
		LDE  r5,@rr6
;22CB  3  56 E5 DF 
		AND  r5,#0DFh
;22CE  2  92 56    
		LDE  @rr6,r5 ;
;22D0  3  8D 20 E3 
		JP  L20E3

;22D3  3  8D 20 D4 
		JP  L20D4

L22D6:
;  2  F0 38    
		SWAP 38h
;22D8  3  56 38 F0 
		AND  38h,#0F0h
;22DB  3  44 63 38 
		OR   38h,63h
;22DE  2  58 38    
		LD  r5,38h
;22E0  3  8D 17 56 
		JP  L1756

L22E3:
;  2  8C 40    
		LD   r8,#40h
;22E5  2  90 44    
		RL  44h
;22E7  2  90 44    
		RL  44h
;22E9  3  04 44 E9 
		ADD  r9,44h
;22EC  2  E0 44    
		RR   44h
;22EE  2  E0 44    
		RR   44h
;22F0  3  04 44 E9 
		ADD  r9,44h
;22F3  1  AF       
		RET

L22F4:
;  2  6C 40    
		LD   r6,#40h
;22F6  2  90 44    
		RL  44h
;22F8  2  90 44    
		RL  44h
;22FA  3  04 44 E7 
		ADD  r7,44h
;22FD  2  E0 44    
		RR   44h
;22FF  2  E0 44    
		RR   44h
;2301  3  04 44 E7 
		ADD  r7,44h
;2304  1  AF       
		RET

;2305  3  D6 1B 34 
		CALL L1B34
;2308  3  76 E7 80 
		TM   r7,#80h
;230B  2  6B 03    
		JR  Z,L2310		; RET
;230D  3  E6 61 0A 
		LD   61h,#0Ah
L2310:
;  1  AF       
		RET

;2311  3  56 30 FE 
		AND  30h,#0FEh
L2314:
;3  46 30 40 
		OR   30h,#40h
;2317  2  8C 40    
		LD   r8,#40h
;2319  2  9C B1    
		LD   r9,#0B1h
;231B  2  6C 40    
		LD   r6,#40h
;231D  2  7C 02    
		LD   r7,#02h
;231F  2  82 48    
		LDE  r4,@rr8
;2321  2  92 46    
		LDE  @rr6,r4 ;
;2323  1  7E       
		INC  r7
;2324  1  9E       
		INC  r9
;2325  2  82 48    
		LDE  r4,@rr8
;2327  2  92 46    
		LDE  @rr6,r4 ;
L2329:
;  3  D6 1A 16 
		CALL L1A16
;232C  2  8C 40    
		LD   r8,#40h
;232E  2  9C 02    
		LD   r9,#02h
;2330  2  82 48    
		LDE  r4,@rr8
;2332  3  56 E4 0F 
		AND  r4,#0Fh
;2335  2  58 E4    
		LD  r5,r4
;2337  3  A6 E4 0A 
		CP  r4,#0Ah
;233A  2  7B 07    
		JR  C,L2343
;233C  2  5C 10    
		LD   r5,#10h
;233E  3  26 E4 0A 
		SUB  r4,#0Ah
;2341  2  42 54    
		OR   r5,r4
L2343:
;  2  6C 40    
		LD   r6,#40h
;2345  2  7C 04    
		LD   r7,#04h
;2347  2  92 56    
		LDE  @rr6,r5 ;
;2349  1  7E       
		INC  r7
;234A  1  9E       
		INC  r9
;234B  2  82 48    
		LDE  r4,@rr8
;234D  2  92 46    
		LDE  @rr6,r4 ;
;234F  1  AF       
		RET

;2350  3  E6 37 CC 
		LD   37h,#0CCh
;2353  3  E6 38 CC 
		LD   38h,#0CCh
;2356  2  6C 40    
		LD   r6,#40h
;2358  2  7C 04    
		LD   r7,#04h
;235A  2  B0 E4    
		CLR  r4
;235C  2  92 46    
		LDE  @rr6,r4 ;
;235E  1  7E       
		INC  r7
;235F  2  92 46    
		LDE  @rr6,r4 ;
;2361  3  46 30 01 
		OR   30h,#01h
;2364  3  D6 24 9F 
		CALL L249F
;2367  2  6C 40    
		LD   r6,#40h
;2369  2  7C 04    
		LD   r7,#04h
;236B  2  82 46    
		LDE  r4,@rr6
;236D  1  7E       
		INC  r7
;236E  2  82 56    
		LDE  r5,@rr6
;2370  3  D6 24 C8 
		CALL L24C8
;2373  2  92 56    
		LDE  @rr6,r5 ;
;2375  2  00 E7    
		DEC r7
;2377  2  92 46    
		LDE  @rr6,r4 ;
;2379  1  AF       
		RET

L237A:
;  2  6C 40    
		LD   r6,#40h
;237C  2  7C 05    
		LD   r7,#05h
;237E  2  82 46    
		LDE  r4,@rr6
;2380  3  A6 E4 60 
		CP  r4,#60h
;2383  2  FB 2E    
		JR  NC,L23B3
;2385  2  00 E7    
		DEC r7
;2387  2  82 46    
		LDE  r4,@rr6
;2389  2  42 44    
		OR   r4,r4
;238B  2  6B 26    
		JR  Z,L23B3
;238D  3  A6 E4 13 
		CP  r4,#13h
;2390  2  FB 21    
		JR  NC,L23B3
;2392  2  18 E4    
		LD  r1,r4
;2394  3  D6 19 FE 
		CALL L19FE
;2397  2  8C 40    
		LD   r8,#40h
;2399  2  9C 02    
		LD   r9,#02h
;239B  2  82 58    
		LDE  r5,@rr8
;239D  3  56 E5 F0 
		AND  r5,#0F0h
;23A0  2  42 15    
		OR   r1,r5
;23A2  2  92 18    
		LDE  @rr8,r1 ;
;23A4  2  9C 03    
		LD   r9,#03h
;23A6  2  7C 05    
		LD   r7,#05h
;23A8  2  82 46    
		LDE  r4,@rr6
;23AA  2  92 48    
		LDE  @rr8,r4 ;
;23AC  2  48 E1    
		LD  r4,r1
;23AE  3  56 30 7F 
		AND  30h,#7Fh
;23B1  2  8B 14    
		JR  L23C7
L23B3:
;  3  E6 61 15 
		LD   61h,#15h
;23B6  3  8D 23 29 
		JP  L2329

; ???
;23B9  3  46 30 01 
		OR   30h,#01h
;23BC  2  6C 40    
		LD   r6,#40h
;23BE  2  7C 02    
		LD   r7,#02h
;23C0  2  82 46    
		LDE  r4,@rr6
;23C2  3  B6 E4 10 
		XOR  r4,#10h
;23C5  2  92 46    
		LDE  @rr6,r4 ;
L23C7:
;  2  BC 20    
		LD   r11,#20h
;23C9  3  76 E4 10 
		TM   r4,#10h
;23CC  2  6B 02    
		JR  Z,L23D0
;23CE  2  BC 24    
		LD   r11,#24h
L23D0:
;  2  AC 0B    
		LD   r10,#0Bh
;23D2  3  D6 10 FC 
		CALL L10FC ; lookup
;23D5  2  6C 4C    
		LD   r6,#4Ch
;23D7  2  F3 6D    
		LD  @r6,r13
;23D9  1  6E       
		INC  r6
;23DA  2  F3 6C    
		LD  @r6,r12
;23DC  1  6E       
		INC  r6
;23DD  2  A0 EA    
		INCW rr10
;23DF  1  6E       
		INC  r6
;23E0  2  82 5A    
		LDE  r5,@rr10
;23E2  2  F3 65    
		LD  @r6,r5
;23E4  2  A0 EA    
		INCW rr10
;23E6  2  00 E6    
		DEC	r6
;23E8  2  82 5A    
		LDE  r5,@rr10
;23EA  2  F3 65    
		LD  @r6,r5
;23EC  1  AF       
		RET

; ???
;23ED  2  6C 40    
		LD   r6,#40h
;23EF  2  7C 02    
		LD   r7,#02h
;23F1  2  82 B6    
		LDE  r11,@rr6
;23F3  2  8B 16    
		JR  L240B
;23F5  3  46 30 01 
		OR   30h,#01h
;23F8  2  6C 40    
		LD   r6,#40h
;23FA  2  7C 02    
		LD   r7,#02h
;23FC  2  82 B6    
		LDE  r11,@rr6
;23FE  3  06 EB 20 
		ADD r11,#20h
;2401  3  66 EB E0 
		TCM  r11,#0E0h
;2404  2  EB 03    
		JR  NZ,L2409
;2406  3  56 EB 1F 
		AND  r11,#1Fh
L2409:
;  2  92 B6    
		LDE  @rr6,r11 ;
L240B:
;  2  F0 EB    
		SWAP r11
;240D  2  90 EB    
		RL  r11
;240F  3  56 EB 1C 
		AND  r11,#1Ch
L2412:
;2  8B BC    
		JR  L23D0 
;2414  3  D6 1B 34 
		CALL L1B34
;2417  3  76 E7 80 
		TM   r7,#80h
;241A  2  EB 0A    
		JR  NZ,L2426
;241C  3  46 30 C0 
		OR   30h,#0C0h
;241F  3  E6 44 FF 
		LD   44h,#0FFh
;2422  3  E6 19 46 
		LD   19h,#46h
;2425  1  AF       
		RET

L2426:
;  3  E6 61 02 
		LD   61h,#02h
;2429  1  AF       
		RET
;242A  2  B0 19    
		CLR  19h
;242C  3  D6 1F 79 
		CALL L1F79
;242F  1  AF       
		RET
 
; INDEXED ADDRESSING
L2430:
;3  D6 24 39 
		CALL L2439
;2433  3  8D 1C F7 
		JP  L1CF7

L2436:
;  3  E6 61 02 
		LD   61h,#02h
L2439:
;  3  56 33 F7 
		AND  33h,#0F7h
;243C  3  56 30 7F 
		AND  30h,#7Fh
;243F  3  76 30 04 
		TM   30h,#04h
;2442  2  EB 03    
		JR  NZ,L2447
;2444  3  56 30 BF 
		AND  30h,#0BFh
L2447:
;  2  B0 19    
		CLR  19h
;2449  1  AF       
		RET

; INDEXED ADDRESSING
;244A  2  B0 19    
		CLR  19h
;244C  3  56 33 FD 
		AND  33h,#0FDh
;244F  3  56 30 3B 
		AND  30h,#3Bh
;2452  3  56 36 F7 
		AND  36h,#0F7h
;2455  1  AF       
		RET
L2456:
;2  20 44    
		INC  44h
;2458  3  46 36 80 
		OR   36h,#80h
;245B  3  46 1B 08 
		OR   1Bh,#08h
L245E:
;  3  E6 19 64 
		LD   19h,#64h
;2461  3  46 30 40 
		OR   30h,#40h
;2464  1  AF       
		RET

L2465:
;  2  5C CB    
		LD   r5,#0CBh
;2467  3  A6 44 14 
		CP  44h,#14h
;246A  2  8B 05    
		JR  L2471

L246C:
;  2  5C 17    
		LD   r5,#17h
;246E  3  A6 44 04 
		CP  44h,#04h
L2471:
;  2  FB C3    
		JR  NC,L2436
;2473  3  56 30 7F 
		AND  30h,#7Fh
;2476  2  4C 40    
		LD   r4,#40h
;2478  3  04 44 E5 
		ADD  r5,44h
;247B  3  04 44 E5 
		ADD  r5,44h
;247E  2  82 34    
		LDE  r3,@rr4	;
;2480  2  6C 4C    
		LD   r6,#4Ch
;2482  3  D6 24 88 
		CALL L2488
;2485  1  5E       
		INC  r5
;2486  2  82 34    
		LDE  r3,@rr4	;
L2488:
;  2  70 E3    
		PUSH r3
;248A  3  D6 24 91 
		CALL L2491
;248D  2  50 E3    
		POP  r3
;248F  2  F0 E3    
		SWAP r3
L2491:
;  3  56 E3 0F 
		AND  r3,#0Fh
;2494  2  AC 0C    
		LD   r10,#0Ch ; select area of hex. digits
;2496  2  B8 E3    
		LD  r11,r3
;2498  3  D6 10 FC 
		CALL L10FC ; lookup
;249B  2  F3 6C    
		LD  @r6,r12
;249D  1  6E       
		INC  r6
;249E  1  AF       
		RET

L249F:
;  2  F0 38    
		SWAP 38h
;24A1  2  58 38    
		LD  r5,38h
;24A3  3  56 38 F0 
		AND  38h,#0F0h
;24A6  3  44 63 38 
		OR   38h,63h
;24A9  2  F0 37    
		SWAP 37h
;24AB  3  56 37 F0 
		AND  37h,#0F0h
;24AE  3  56 E5 0F 
		AND  r5,#0Fh
;24B1  3  44 E5 37 
		OR   37h,r5
;24B4  2  58 37    
		LD  r5,37h
;24B6  3  76 E5 F0 
		TM   r5,#0F0h
;24B9  2  EB 03    
		JR  NZ,L24BE
;24BB  3  46 E5 C0 
		OR   r5,#0C0h
L24BE:
;  2  6C 4C    
		LD   r6,#4Ch
;24C0  3  D6 17 58 
		CALL L1758 ; get LED codes for r05 and put them @r06
;24C3  2  58 38    
		LD  r5,38h
;24C5  3  8D 17 56 
		JP  L1756 ; get LED codes for r05 and put them @r06 (sets #4e there)

L24C8:
;  2  F0 E5    
		SWAP r5
;24CA  2  38 E5    
		LD  r3,r5
;24CC  3  56 E5 F0 
		AND  r5,#0F0h
;24CF  3  44 63 E5 
		OR   r5,63h
;24D2  2  F0 E4    
		SWAP r4
;24D4  3  56 E4 F0 
		AND  r4,#0F0h
;24D7  3  56 E3 0F 
		AND  r3,#0Fh
;24DA  2  42 43    
		OR   r4,r3
;24DC  1  AF       
		RET

L24DD:
;  3  76 30 01 
		TM   30h,#01h
;24E0  3  6D 1E 56 
		JP  Z,L1E56
;24E3  3  A6 61 16 
		CP  61h,#16h
;24E6  2  EB 03    
		JR  NZ,L24EB
;24E8  3  D6 23 7A 
		CALL L237A
L24EB:
;  3  D6 1E 7F 
		CALL L1E7F
;24EE  2  DC B1    
		LD   r13,#0B1h
;24F0  3  D6 05 CF 
		CALL L05CF
;24F3  3  E6 1C 19 
		LD   1Ch,#19h
;24F6  3  E6 1D 9B 
		LD   1Dh,#9Bh
;24F9  3  56 30 FE 
		AND  30h,#0FEh
;24FC  3  8D 1E 56 
		JP  L1E56

; CALLED FROM IRQ1 handler
L24FF:
;  3  76 66 10 
		TM   66h,#10h
;2502  3  ED 27 F8 
		JP  NZ,L27F8
;2505  3  E6 F2 39 
		LD   T1,#39h
;2508  3  46 F1 0C 
		OR   TMR,#0Ch
;250B  2  8B 12    
		JR  L251F

L250D:
;  3  D6 27 BC 
		CALL L27BC ; POP R56,R57 & IRET
;2510  3  E6 F2 D0 
		LD   T1,#0D0h
;2513  3  46 F1 0C 
		OR   TMR,#0Ch
;2516  3  46 36 04 
		OR   36h,#04h
;2519  3  E6 55 14 
		LD   55h,#14h
;251C  3  8D 26 4D 
		JP  L264D

L251F:
;  3  D6 27 BC 
		CALL L27BC ; POP R56,R57 & IRET
;2522  2  9C 09    
		LD   r9,#09h 
;2524  3  E6 F3 12 
		LD   PRE1,#12h
;2527  3  E6 F2 56 
		LD   T1,#56h
;252A  3  56 FA DB 
		AND  IRQ,#0DBh ; reset IRQ5, IRQ2
;252D  3  46 F1 2C 
		OR   TMR,#2Ch
L2530:
;  3  76 FA 04 
		TM   IRQ,#04h ; check for IRQ2
;2533  2  EB 0B    
		JR  NZ,L2540 
;2535  2  9A F9    
		DJNZ  r9,L2530
;2537  3  56 F1 03 
		AND  TMR,#03h
;253A  3  E6 F2 6B 
		LD   T1,#6Bh
;253D  3  46 F1 0C 
		OR   TMR,#0Ch
L2540:
;  3  66 3A 30 
		TCM  3Ah,#30h
;2543  2  EB 05    
		JR  NZ,L254A
;2545  3  46 02 04 
		OR   02h,#04h
;2548  2  8B 03    
		JR  L254D

L254A:
;  3  56 02 FB 
		AND  02h,#0FBh
L254D:
;  3  D6 27 BC 
		CALL L27BC ; POP R56,R57 & IRET
;2550  3  56 FA DB 
		AND  IRQ,#0DBh ; reset IRQ5, IRQ2
;2553  3  76 39 01 
		TM   39h,#01h
;2556  2  6B 19    
		JR  Z,L2571
;2558  3  66 3A 30 
		TCM  3Ah,#30h
;255B  2  EB 14    
		JR  NZ,L2571
;255D  3  56 39 FE 
		AND  39h,#0FEh
;2560  3  E6 F2 2B 
		LD   T1,#2Bh
;2563  3  46 F1 0C 
		OR   TMR,#0Ch
;2566  3  46 35 C0 
		OR   35h,#0C0h
;2569  3  46 33 40 
		OR   33h,#40h
;256C  2  B0 32    
		CLR  32h
;256E  3  8D 26 56 
		JP  L2656

L2571:
;  3  E6 F3 07 
		LD   PRE1,#07h
;2574  3  E6 F2 34 
		LD   T1,#34h
;2577  3  46 F1 AC 
		OR   TMR,#0ACh
;257A  2  9C 08    
		LD   r9,#08h
L257C:
;  3  76 FA 04 
		TM   IRQ,#04h ; check for IRQ2
;257F  2  EB 0E    
		JR  NZ,L258F 
;2581  2  9A F9    
		DJNZ  r9,L257C 
;2583  3  56 F1 03 
		AND  TMR,#03h
;2586  3  E6 F2 AA 
		LD   T1,#0AAh
;2589  3  46 F1 0C 
		OR   TMR,#0Ch
;258C  3  8D 26 4D 
		JP  L264D

L258F:
;  3  46 E8 08 
		OR   r8,#08h
;2592  2  92 8E    
		LDE  @rr14,r8 ;
;2594  3  E4 51 45 
		LD   45h,51h
;2597  2  AC 46    
		LD   r10,#46h
;2599  2  48 FB    
		LD  r4,IMR
;259B  3  E6 FB 20 
		LD   IMR,#20h ; enable IRQ5
;259E  2  98 02    
		LD  r9,02h		; P2	???
;25A0  3  E6 56 25 
		LD   56h,#25h
;25A3  3  E6 57 AD 
		LD   57h,#0ADh
;25A6  2  CC 80    
		LD   r12,#80h
;25A8  2  DC 03    
		LD   r13,#03h
;25AA  1  9F       
		EI
L25AB:
;  2  8B FE    
		JR  L25AB ; Waiting for INT
;25AD  2  C3 AC    
		LDCI @r10,@rr12		; ***
;25AF  2  00 ED    
		DEC r13
;25B1  1  EF       
		CCF
;25B2  2  C3 AC    
		LDCI @r10,@rr12		; ***
;25B4  3  46 02 01 
		OR   02h,#01h
;25B7  2  00 ED    
		DEC r13
;25B9  2  C3 AC    
		LDCI @r10,@rr12
;25BB  2  00 ED    
		DEC r13
;25BD  1  FF       
		NOP
;25BE  2  C3 AC    
		LDCI @r10,@rr12
;25C0  2  00 ED    
		DEC r13
;25C2  2  99 02    
		LD  02h,r9
;25C4  2  C3 AC    
		LDCI @r10,@rr12
;25C6  2  00 ED    
		DEC r13
;25C8  3  56 F1 03 
		AND  TMR,#03h
;25CB  2  C3 AC    
		LDCI @r10,@rr12
;25CD  3  06 FF 03 
		ADD SPL,#03h
;25D0  2  49 FB    
		LD  IMR,r4 ; enable/disable IRQs
;25D2  3  E6 F3 13 
		LD   PRE1,#13h
;25D5  3  E6 F2 55 
		LD   T1,#55h
;25D8  3  46 F1 0C 
		OR   TMR,#0Ch
;25DB  2  CC 40    
		LD   r12,#40h
;25DD  2  DC 5A    
		LD   r13,#5Ah
;25DF  2  82 BC    
		LDE  r11,@rr12
;25E1  3  B6 EB A0 
		XOR  r11,#0A0h
;25E4  2  48 46    
		LD  r4,46h
;25E6  2  B2 4B    
		XOR  r4,r11
;25E8  3  76 E4 E0 
		TM   r4,#0E0h
;25EB  2  EB 5E    
		JR  NZ,L264B
;25ED  2  48 4B    
		LD  r4,4Bh
;25EF  2  F0 E4    
		SWAP r4
;25F1  2  10 E4    
		RLC  r4
;25F3  2  10 32    
		RLC  32h
;25F5  2  48 49    
		LD  r4,49h
;25F7  2  60 E4    
		COM  r4
;25F9  3  A4 47 E4 
		CP  r4,47h
;25FC  2  EB 4F    
		JR  NZ,L264D 
;25FE  2  48 4A    
		LD  r4,4Ah
;2600  2  60 E4    
		COM  r4
;2602  3  A4 48 E4 
		CP  r4,48h
;2605  2  EB 46    
		JR  NZ,L264D
;2607  3  46 39 00 
		OR   39h,#00h
;260A  2  48 46    
		LD  r4,46h
;260C  2  F0 E4    
		SWAP r4
;260E  3  B4 46 E4 
		XOR  r4,46h
;2611  3  B4 4B E4 
		XOR  r4,4Bh
;2614  3  56 E4 F0 
		AND  r4,#0F0h
;2617  2  EB 05    
		JR  NZ,L261E
;2619  3  56 5E 7F 
		AND  5Eh,#7Fh
;261C  2  8B 28    
		JR  L2646

L261E:
;  2  DC 5C    
		LD   r13,#5Ch
;2620  2  82 9C    
		LDE  r9,@rr12
;2622  2  B2 49    
		XOR  r4,r9
;2624  3  56 E4 F0 
		AND  r4,#0F0h
;2627  2  F0 E4    
		SWAP r4
;2629  2  AC 27    
		LD   r10,#27h  ; HIGH	L27D4
;262B  2  BC D4    
		LD   r11,#0D4h	; LOW	L27D4
;262D  2  02 B4    
		ADD  r11,r4
;262F  3  16 EA 00 
		ADC  r10,#00h
;2632  2  82 4A    
		LDE  r4,@rr10
;2634  3  76 E4 FC 
		TM   r4,#0FCh
;2637  2  EB 14    
		JR  NZ,L264D
;2639  2  49 10    
		LD  10h,r4
;263B  3  46 33 04 
		OR   33h,#04h
L263E:
;  3  76 10 03 
		TM   10h,#03h
;2641  2  EB 13    
		JR  NZ,L2656
;2643  3  B6 35 C0 
		XOR  35h,#0C0h
L2646:
;  3  56 33 FB 
		AND  33h,#0FBh
;2649  2  8B 0B    
		JR  L2656

L264B:
;  2  B0 32    
		CLR  32h
L264D:
;  3  76 33 04 
		TM   33h,#04h
;2650  2  6B 04    
		JR  Z,L2656
;2652  2  00 10    
		DEC 10h
;2654  2  8B E8    
		JR  L263E

L2656:
;  3  D6 27 BC 
		CALL L27BC ; POP R56,R57 & IRET
;2659  3  46 03 40 
		OR   P3,#40h	; P3
;265C  3  56 FA DB 
		AND  IRQ,#0DBh ; reset IRQ5, IRQ2
;265F  3  E6 F3 07 
		LD   PRE1,#07h
;2662  3  E6 F2 32 
		LD   T1,#32h
;2665  2  5C 2C    
		LD   r5,#2Ch
;2667  3  66 3A 30 
		TCM  3Ah,#30h
;266A  2  EB 0A    
		JR  NZ,L2676
;266C  3  46 E5 80 
		OR   r5,#80h
;266F  2  82 4E    
		LDE  r4,@rr14
;2671  3  46 E8 40 
		OR   r8,#40h
;2674  2  92 8E    
		LDE  @rr14,r8 ;
L2676:
;  3  44 E5 F1 
		OR   TMR,r5
;2679  2  9C 08    
		LD   r9,#08h
L267B:
;  3  76 FA 04 
		TM   IRQ,#04h ; check for IRQ2
;267E  2  EB 0B    
		JR  NZ,L268B 
;2680  2  9A F9    
		DJNZ  r9,L267B 
;2682  3  56 F1 83 
		AND  TMR,#83h
;2685  3  E6 F2 08 
		LD   T1,#08h
;2688  3  46 F1 0C 
		OR   TMR,#0Ch
L268B:
;  3  56 FA FB 
		AND  IRQ,#0FBh ; reset IRQ2
;268E  2  82 4E    
		LDE  r4,@rr14
;2690  3  56 E8 57 
		AND  r8,#57h
;2693  3  76 33 40 
		TM   33h,#40h
;2696  2  6B 08    
		JR  Z,L26A0
;2698  3  76 35 40 
		TM   35h,#40h
;269B  2  6B 03    
		JR  Z,L26A0
;269D  3  46 E8 20 
		OR   r8,#20h
L26A0:
;  2  92 8E    
		LDE  @rr14,r8 ;
L26A2:
;  3  76 FA 20 
		TM   IRQ,#20h ; check for IRQ5
;26A5  2  6B FB    
		JR  Z,L26A2 
;26A7  2  98 02    
		LD  r9,02h
;26A9  3  56 F1 03 
		AND  TMR,#03h
;26AC  3  56 FA DF 
		AND  IRQ,#0DFh ; reset IRQ5
;26AF  2  48 FA    
		LD  r4,IRQ
;26B1  3  E6 F3 E2 
		LD   PRE1,#0E2h
;26B4  3  E4 58 11 
		LD   11h,58h
;26B7  3  D6 27 DD 
		CALL L27DD
;26BA  2  A9 F2    
		LD  T1,r10
;26BC  3  46 F1 0C 
		OR   TMR,#0Ch
;26BF  3  76 E4 04 
		TM   r4,#04h
;26C2  2  6B 0E    
		JR  Z,L26D2
;26C4  3  76 3A 10 
		TM   3Ah,#10h
;26C7  2  6B 15    
		JR  Z,L26DE
;26C9  2  00 55    
		DEC 55h
;26CB  2  EB 14    
		JR  NZ,L26E1
;26CD  3  56 3A EF 
		AND  3Ah,#0EFh
;26D0  2  8B 0C    
		JR  L26DE

L26D2:
;  3  76 3A 10 
		TM   03Ah,#10h
;26D5  2  EB 07    
		JR  NZ,L26DE
;26D7  2  00 55    
		DEC 55h
;26D9  2  EB 06    
		JR  NZ,L26E1
;26DB  3  46 3A 10 
		OR   3Ah,#10h
L26DE:
;  3  E6 55 14 
		LD   55h,#14h
L26E1:
;  3  76 E8 60 
		TM   r8,#60h
;26E4  2  6B 03    
		JR  Z,L26E9
;26E6  3  56 02 DF 
		AND  02h,#0DFh
L26E9:
;  3  D6 1B 34 
		CALL L1B34
;l26EC  2  58 3A    
		LD  r5,3Ah
;26EE  3  56 E5 03 
		AND  r5,#03h
;26F1  3  56 E7 10 
		AND  r7,#10h
;26F4  2  D0 E7    
		SRA  r7
;26F6  2  D0 E7    
		SRA  r7
;26F8  2  42 57    
		OR   r5,r7
;26FA  2  82 4E    
		LDE  r4,@rr14
;26FC  3  56 E8 F8 
		AND  r8,#0F8h
;26FF  2  42 85    
		OR   r8,r5
;2701  2  92 8E    
		LDE  @rr14,r8 ;
;2703  3  76 03 10 
		TM   P3,#10h	; P3
;2706  2  EB 0C    
		JR  NZ,L2714
;2708  3  E6 F6 D0 
		LD   P2M,#0D0h
;270B  1  FF       
		NOP
;270C  1  FF       
		NOP
;270D  1  FF       
		NOP
;270E  3  E4 02 FE 
		LD   SPH,02h
;2711  3  E6 F6 10 
		LD   P2M,#10h
L2714:
;  3  D6 27 BC 
		CALL L27BC ; POP R56,R57 & IRET
;2717  2  AC 9E    
		LD   r10,#9Eh
;2719  3  D6 27 C3 
		CALL L27C3
;271C  3  D6 27 B7 
		CALL L27B7
;271F  3  D6 27 DD 
		CALL L27DD
;2722  3  D6 27 B7 
		CALL L27B7
;2725  2  AC 83    
		LD   r10,#83h
;2727  3  D6 27 C3 
		CALL L27C3
;272A  2  20 51    
		INC  51h
;272C  3  D6 27 B7 
		CALL L27B7
;272F  3  56 FA D9 
		AND  IRQ,#0D9h ; reset IRQ5, IRQ2, IRQ1
;2732  3  E6 F3 07 
		LD   PRE1,#07h
;2735  3  E6 F2 B0 
		LD   T1,#0B0h
;2738  3  46 F1 AC 
		OR   TMR,#0ACh
;273B  2  82 4E    
		LDE  r4,@rr14
;273D  3  76 E8 20 
		TM   r8,#20h
;2740  2  6B 05    
		JR  Z,L2747
;2742  3  56 E8 9F 
		AND  r8,#9Fh
;2745  2  92 8E    
		LDE  @rr14,r8 ;
L2747:
;  2  9C 0A    
		LD   r9,#0Ah
L2749:
;  3  76 FA 04 
		TM   IRQ,#04h ; check for IRQ2
;274C  2  EB 22    
		JR  NZ,L2770
;274E  2  9A F9    
		DJNZ  r9,L2749 
L2750:
;  2  EC 80    
		LD   r14,#80h
;2752  2  FC 00    
		LD   r15,#00h
;2754  2  82 4E    
		LDE  r4,@rr14
;2756  3  56 E8 9F 
		AND  r8,#9Fh
;2759  2  92 8E    
		LDE  @rr14,r8 ;
;275B  3  46 FB 02 
		OR   IMR,#02h ; enable IRQ1
;275E  3  56 F1 03 
		AND  TMR,#03h
;2761  3  E6 F3 12 
		LD   PRE1,#12h
;2764  3  E6 F2 69 
		LD   T1,#69h
;2767  3  46 F1 0C 
		OR   TMR,#0Ch
;276A  3  46 02 20 
		OR   02h,#20h
;276D  3  8D 25 0D 
		JP  L250D

L2770:
;  3  76 3A 10 
		TM   3Ah,#10h
;2773  2  6B DB    
		JR  Z,L2750
;2775  2  98 32    
		LD  r9,32h
;2777  3  56 E9 07 
		AND  r9,#07h
;277A  3  A6 E9 03 
		CP  r9,#03h
;277D  2  6B 05    
		JR  Z,L2784
;277F  3  A6 E9 04 
		CP  r9,#04h
;2782  2  EB CC    
		JR  NZ,L2750
L2784:
;  3  56 FB FD 
		AND  IMR,#0FDh ; disable IRQ1
;2787  2  82 4E    
		LDE  r4,@rr14
;2789  3  46 E8 80 
		OR   r8,#80h
;278C  3  56 E8 9F 
		AND  r8,#9Fh
;278F  2  92 8E    
		LDE  @rr14,r8 ;
;2791  2  AC 78    
		LD   r10,#78h
L2793:
;  3  76 FA 20 
		TM   IRQ,#20h ; check for IRQ5
;2796  2  6B FB    
		JR  Z,L2793 
;2798  3  76 03 02 
		TM   P3,#02h	; P3
;279B  2  6B 02    
		JR  Z,L279F
;279D  2  AC 6A    
		LD   r10,#6Ah
L279F:
;  3  56 FA DF 
		AND  IRQ,#0DFh ; reset IRQ5
;27A2  3  D6 27 BC 
		CALL L27BC ; POP R56,R57 & IRET
;27A5  3  E6 F3 12 
		LD   PRE1,#12h
;27A8  2  A9 F2    
		LD  T1,r10
;27AA  3  46 F1 0C 
		OR   TMR,#0Ch
;27AD  2  82 4E    
		LDE  r4,@rr14
;27AF  3  56 E8 7F 
		AND  r8,#7Fh
;27B2  2  92 8E    
		LDE  @rr14,r8 ;
;27B4  3  8D 25 40 
		JP  L2540

L27B7:
;  2  A9 F2    
		LD  T1,r10
;27B9  3  46 F1 0C 
		OR   TMR,#0Ch
L27BC:
;  2  50 56    
		POP  56h
;27BE  2  50 57    
		POP  57h
;27C0  2  31 20    
		SRP  #20h ; select registers 20..2F
;27C2  1  BF       
		IRET

L27C3:
;  3  56 03 DF 
		AND  P3,#0DFh	; P3
;27C6  2  48 11    
		LD  r4,11h
;27C8  3  76 11 C0 
		TM   11h,#0C0h
;27CB  2  6B 02    
		JR  Z,L27CF
;27CD  2  4C 01    
		LD   r4,#01h
L27CF:
;  2  22 A4    
		SUB  r10,r4
;27D1  2  22 A4    
		SUB  r10,r4
;27D3  1  AF       
		RET

; some data
L27D4:
;  1  FF       
		DB	0FFh	;		NOP
;27D5  2  00 01    
		DB	00h		;		DEC 01h
		DB	01h
;27D7  1  FF       
		DB	0FFh	;		NOP
;27D8  2  02 FF
		DB	02h		;		ADD  r15,r15
		DB	0FFh
;27DA  1  FF
		DB	0FFh	;		NOP
;27DB  1  FF
		DB	0FFh	;		NOP
;27DC  2  03
		DB	03h	; ???		ADD	r1,IR2
L27DD:
;	82 AE     
		LDE   r10,@rr14
;27DF  3  46 E8 10 
		OR   r8,#10h
;27E2  2  92 8E    
		LDE  @rr14,r8 ;
;27E4  3  56 E8 EF 
		AND  r8,#0EFh
;27E7  2  92 8E    
		LDE  @rr14,r8 ;
;27E9  3  46 03 20 
		OR   P3,#20h	; P3
;27EC  2  A8 11    
		LD  r10,11h
;27EE  3  76 11 C0 
		TM   11h,#0C0h
;27F1  2  6B 02    
		JR  Z,L27F5
;27F3  2  AC 01    
		LD   r10,#01h
L27F5:
;  2  90 EA    
		RL  r10
;27F7  1  AF       
		RET

L27F8:
;  3  E6 F2 95 
		LD   T1,#95h
;27FB  3  46 F1 0C 
		OR   TMR,#0Ch
;27FE  3  D6 27 BC 
		CALL L27BC ; POP R56,R57 & IRET
;2801  2  9C 09    
		LD   r9,#09h
;2803  3  E6 F3 12 
		LD   PRE1,#12h
;2806  3  E6 F2 56 
		LD   T1,#56h
;2809  3  56 FA DB 
		AND  IRQ,#0DBh ; reset IRQ5, IRQ2
;280C  3  46 F1 2C 
		OR   TMR,#2Ch
L280F:
;  3  76 FA 04 
		TM   IRQ,#04h ; check for IRQ2
;2812  2  EB 0B    
		JR  NZ,L281F 
;2814  2  9A F9    
		DJNZ  r9,L280F 
;2816  3  56 F1 03 
		AND  TMR,#03h
;2819  3  E6 F2 6B 
		LD   T1,#6Bh
;281C  3  46 F1 0C 
		OR   TMR,#0Ch
L281F:
;  3  66 3A 30 
		TCM  3Ah,#30h
;2822  2  EB 05    
		JR  NZ,L2829
;2824  3  46 02 04 
		OR   02h,#04h
;2827  2  8B 03    
		JR  L282C

L2829:
;  3  56 02 FB 
		AND  02h,#0FBh
L282C:
;  3  D6 27 BC 
		CALL L27BC ; POP R56,R57 & IRET
;282F  3  56 FA DB 
		AND  IRQ,#0DBh ; reset IRQ5, IRQ2
;2832  3  76 39 01 
		TM   39h,#01h
;2835  2  6B 19    
		JR  Z,L2850
;2837  3  66 3A 30 
		TCM  3Ah,#30h
;283A  2  EB 14    
		JR  NZ,L2850
;283C  3  56 39 FE 
		AND  39h,#0FEh
;283F  3  E6 F2 2B 
		LD   T1,#2Bh
;2842  3  46 F1 0C 
		OR   TMR,#0Ch
;2845  3  46 35 C0 
		OR   35h,#0C0h
;2848  3  46 33 40 
		OR   33h,#40h
;284B  2  B0 32    
		CLR  32h
;284D  3  8D 29 35 
		JP  L2935

L2850:
;  3  E6 F3 07 
		LD   PRE1,#07h
;2853  3  E6 F2 34 
		LD   T1,#34h
;2856  3  46 F1 AC 
		OR   TMR,#0ACh
;2859  2  9C 08    
		LD   r9,#08h
L285B:
;  3  76 FA 04 
		TM   IRQ,#04h ; check for IRQ2
;285E  2  EB 0E    
		JR  NZ,L286E 
;2860  2  9A F9    
		DJNZ  r9,L285B 
;2862  3  56 F1 03 
		AND  TMR,#03h
;2865  3  E6 F2 AA 
		LD   T1,#0AAh
;2868  3  46 F1 0C 
		OR   TMR,#0Ch
;286B  3  8D 29 2C 
		JP  L292C

L286E:
;  3  46 E8 08 
		OR   r8,#08h
;2871  2  92 8E    
		LDE  @rr14,r8 ;
;2873  3  E4 51 45 
		LD   45h,51h
;2876  2  AC 46    
		LD   r10,#46h
;2878  2  48 FB    
		LD  r4,IMR
;287A  3  E6 FB 20 
		LD   IMR,#20h ; enable IRQ5
;287D  2  98 02    
		LD  r9,02h
;287F  3  E6 56 28 
		LD   56h,#28h
;2882  3  E6 57 8C 
		LD   57h,#8Ch
;2885  2  CC 80    
		LD   r12,#80h
;2887  2  DC 03    
		LD   r13,#03h
;2889  1  9F       
		EI
; GET CODES ???
L288A:
;  2  8B FE    
		JR  L288A ; wait for INT ???
;288C  2  C3 AC    
		LDCI @r10,@rr12
;288E  2  00 ED    
		DEC r13
;2890  1  EF       
		CCF
;2891  2  C3 AC    
		LDCI @r10,@rr12
;2893  3  46 02 01 
		OR   02h,#01h
;2896  2  00 ED    
		DEC r13
;2898  2  C3 AC    
		LDCI @r10,@rr12
;289A  2  00 ED    
		DEC r13
;289C  1  FF       
		NOP
;289D  2  C3 AC    
		LDCI @r10,@rr12
;289F  2  00 ED    
		DEC r13
;28A1  2  99 02    
		LD  02h,r9
;28A3  2  C3 AC    
		LDCI @r10,@rr12
;28A5  2  00 ED    
		DEC r13
;28A7  3  56 F1 03 
		AND  TMR,#03h
;28AA  2  C3 AC    
		LDCI @r10,@rr12
;28AC  3  06 FF 03 
		ADD SPL,#03h
;28AF  2  49 FB    
		LD  IMR,r4 ; enable/disable IRQs
;28B1  3  E6 F3 07 
		LD   PRE1,#07h
;28B4  3  E6 F2 5D 
		LD   T1,#5Dh
;28B7  3  46 F1 0C 
		OR   TMR,#0Ch
;28BA  2  CC 40    
		LD   r12,#40h
;28BC  2  DC 5A    
		LD   r13,#5Ah
;28BE  2  82 BC    
		LDE  r11,@rr12 ; get (405A)
;28C0  3  B6 EB A0 
		XOR  r11,#0A0h
;28C3  2  48 46    
		LD  r4,46h
;28C5  2  B2 4B    
		XOR  r4,r11
;28C7  3  76 E4 E0 
		TM   r4,#0E0h
;28CA  2  EB 5E    
		JR  NZ,L292A
;28CC  2  48 4B    
		LD  r4,4Bh
;28CE  2  F0 E4    
		SWAP r4
;28D0  2  10 E4    
		RLC  r4
;28D2  2  10 32    
		RLC  32h
;28D4  2  48 49    
		LD  r4,49h
;28D6  2  60 E4    
		COM  r4
;28D8  3  A4 47 E4 
		CP  r4,47h
;28DB  2  EB 4F    
		JR  NZ,L292C
;28DD  2  48 4A    
		LD  r4,4Ah
;28DF  2  60 E4    
		COM  r4
;28E1  3  A4 48 E4 
		CP  r4,48h
;28E4  2  EB 46    
		JR  NZ,L292C
;28E6  3  46 39 00 
		OR   39h,#00h
;28E9  2  48 46    
		LD  r4,46h
;28EB  2  F0 E4    
		SWAP r4
;28ED  3  B4 46 E4 
		XOR  r4,46h
;28F0  3  B4 4B E4 
		XOR  r4,04Bh
;28F3  3  56 E4 F0 
		AND  r4,#0F0h
;28F6  2  EB 05    
		JR  NZ,r28FD
;28F8  3  56 5E 7F 
		AND  5Eh,#7Fh
;28FB  2  8B 28    
		JR  L2925 

r28FD:
;  2  DC 5C    
		LD   r13,#5Ch
;28FF  2  82 9C    
		LDE  r9,@rr12
;2901  2  B2 49    
		XOR  r4,r9
;2903  3  56 E4 F0 
		AND  r4,#0F0h
;2906  2  F0 E4    
		SWAP r4
;2908  2  AC 27    
		LD   r10,#27h
;290A  2  BC D4    
		LD   r11,#0D4h
;290C  2  02 B4    
		ADD  r11,r4
;290E  3  16 EA 00 
		ADC  r10,#00
;2911  2  82 4A    
		LDE  r4,@rr10 ; get ()
;2913  3  76 E4 FC 
		TM   r4,#0FCh
;2916  2  EB 14    
		JR  NZ,L292C
;2918  2  49 10    
		LD  10h,r4
;291A  3  46 33 04 
		OR   33h,#04h
L291D:
;  3  76 10 03 
		TM   10h,#03h
;2920  2  EB 13    
		JR  NZ,L2935
;2922  3  B6 35 C0 
		XOR  35h,#0C0h
L2925:
;  3  56 33 FB 
		AND  33h,#0FBh
;2928  2  8B 0B    
		JR  L2935

L292A:
;  2  B0 32    
		CLR  32h
L292C:
;  3  76 33 04 
		TM   33h,#04h
;292F  2  6B 04    
		JR  Z,L2935
;2931  2  00 10    
		DEC 10h
;2933  2  8B E8    
		JR  L291D

L2935:
;  3  D6 27 BC 
		CALL L27BC ; POP R56,R57 & IRET
;2938  3  46 03 40 
		OR   P3,#40h	; P3
;293B  3  56 FA DB 
		AND  IRQ,#0DBh ; reset IRQ5, IRQ2
;293E  3  E6 F3 07 
		LD   PRE1,#07h
;2941  3  E6 F2 32 
		LD   T1,#32h
;2944  2  5C 2C    
		LD   r5,#2Ch
;2946  3  66 3A 30 
		TCM  3Ah,#30h
;2949  2  EB 0A    
		JR  NZ,L2955 
;294B  3  46 E5 80 
		OR   r5,#80h
;294E  2  82 4E    
		LDE  r4,@rr14
;2950  3  46 E8 40 
		OR   r8,#40h
;2953  2  92 8E    
		LDE  @rr14,r8 ;
L2955:
;  3  44 E5 F1 
		OR   TMR,r5
;2958  2  9C 08    
		LD   r9,#08h
L295A:
;  3  76 FA 04 
		TM   IRQ,#04h ; check for IRQ2
;295D  2  EB 0B    
		JR  NZ,L296A
;295F  2  9A F9    
		DJNZ  r9,L295A 
;2961  3  56 F1 83 
		AND  TMR,#83h
;2964  3  E6 F2 08 
		LD   T1,#08h
;2967  3  46 F1 0C 
		OR   TMR,#0Ch
L296A:
;  3  56 FA FB 
		AND  IRQ,#0FBh ; reset IRQ2
;296D  2  82 4E    
		LDE  r4,@rr14
;296F  3  56 E8 57 
		AND  r8,#57h
;2972  3  76 33 40 
		TM   33h,#40h
;2975  2  6B 08    
		JR  Z,L297F
;2977  3  76 35 40 
		TM   35h,#40h
;297A  2  6B 03    
		JR  Z,L297F
;297C  3  46 E8 20 
		OR   r8,#20h
L297F:
;  2  92 8E    
		LDE  @rr14,r8 ;
L2981:
;  3  76 FA 20 
		TM   IRQ,#20h ; check for IRQ5
;2984  2  6B FB    
		JR  Z,L2981 
;2986  2  98 02    
		LD  r9,02h
;2988  3  56 F1 03 
		AND  TMR,#03h
;298B  3  56 FA DF 
		AND  IRQ,#0DFh ; reset IRQ5
;298E  2  48 FA    
		LD  r4,IRQ
;2990  3  E6 F3 E2 
		LD   PRE1,#0E2h
;2993  3  E4 58 11 
		LD   11h,58h
;2996  3  D6 27 DD 
		CALL L27DD
;2999  2  A9 F2    
		LD  T1,r10
;299B  3  46 F1 0C 
		OR   TMR,#0Ch
;299E  3  76 E4 04 
		TM   r4,#04h
;29A1  2  6B 0E    
		JR  Z,L29B1
;29A3  3  76 3A 10 
		TM   3Ah,#10h
;29A6  2  6B 15    
		JR  Z,L29BD
;29A8  2  00 55    
		DEC 55h
;29AA  2  EB 14    
		JR  NZ,L29C0
;29AC  3  56 3A EF 
		AND  3Ah,#0EFh
;29AF  2  8B 0C    
		JR  L29BD

L29B1:
;  3  76 3A 10 
		TM   3Ah,#10h
;29B4  2  EB 07    
		JR  NZ,L29BD
;29B6  2  00 55    
		DEC 55h
;29B8  2  EB 06    
		JR  NZ,L29C0
;29BA  3  46 3A 10 
		OR   3Ah,#10h
L29BD:
;  3  E6 55 14 
		LD   55h,#14h
L29C0:
;  3  76 E8 60 
		TM   r8,#60h
;29C3  2  6B 03    
		JR  Z,L29C8
;29C5  3  56 02 DF 
		AND  02h,#0DFh
L29C8:
;  3  D6 1B 34 
		CALL L1B34
;29CB  2  58 3A    
		LD  r5,3Ah
;29CD  3  56 E5 03 
		AND  r5,#03h
;29D0  3  56 E7 10 
		AND  r7,#10h
;29D3  2  D0 E7    
		SRA  r7
;29D5  2  D0 E7    
		SRA  r7
;29D7  2  42 57    
		OR   r5,r7
;29D9  2  82 4E    
		LDE  r4,@rr14
;29DB  3  56 E8 F8 
		AND  r8,#0F8h
;29DE  2  42 85    
		OR   r8,r5
;29E0  2  92 8E    
		LDE  @rr14,r8 ;
;29E2  3  76 03 10 
		TM   P3,#10h		; P3
;29E5  2  EB 0C    
		JR  NZ,L29F3 
;29E7  3  E6 F6 D0 
		LD   P2M,#0D0h
;29EA  1  FF       
		NOP
;29EB  1  FF       
		NOP
;29EC  1  FF       
		NOP
;29ED  3  E4 02 FE 
		LD   SPH,02h
;29F0  3  E6 F6 10 
		LD   P2M,#10h
L29F3:
;  3  D6 27 BC 
		CALL L27BC ; POP R56,R57 & IRET
;29F6  2  AC 9E    
		LD   r10,#9Eh
;29F8  3  D6 27 C3 
		CALL L27C3
;29FB  3  D6 27 B7 
		CALL L27B7
;29FE  3  D6 27 DD 
		CALL L27DD
;2A01  3  D6 27 B7 
		CALL L27B7
;2A04  2  AC 7F    
		LD   r10,#7Fh
;2A06  3  D6 27 C3 
		CALL L27C3
;2A09  2  20 51    
		INC  51h
;2A0B  3  D6 27 B7 
		CALL L27B7
;2A0E  3  56 FA D9 
		AND  IRQ,#0D9h ; reset IRQ5, IRQ2, IRQ1
;2A11  3  E6 F3 07 
		LD   PRE1,#07h
;2A14  3  E6 F2 B0 
		LD   T1,#0B0h
;2A17  3  46 F1 AC 
		OR   TMR,#0ACh

;2A1A  2  4C 0A    
		LD   r4,#0Ah
L2A1C:
;  2  4A FE    
		DJNZ  r4,L2A1C		; - delay loop

;2A1E  3  76 E8 20 
		TM   r8,#20h
;2A21  2  6B 05    
		JR  Z,L2A28
;2A23  3  56 E8 9F 
		AND  r8,#9Fh
;2A26  2  92 8E    
		LDE  @rr14,r8 ;
L2A28:
;  2  9C 0A    
		LD   r9,#0Ah
L2A2A:
;  3  76 FA 04 
		TM   IRQ,#04h ; check for IRQ2
;2A2D  2  EB 22    
		JR  NZ,L2A51 
;2A2F  2  9A F9    
		DJNZ  r9,L2A2A 
L2A31:
;  2  EC 80    
		LD   r14,#80h
;2A33  2  FC 00    
		LD   r15,#00h
;2A35  2  82 4E    
		LDE  r4,@rr14
;2A37  3  56 E8 9F 
		AND  r8,#9Fh
;2A3A  2  92 8E    
		LDE  @rr14,r8 ;
;2A3C  3  46 FB 02 
		OR   IMR,#02h ; enable IRQ1
;2A3F  3  56 F1 03 
		AND  TMR,#03h
;2A42  3  E6 F3 12 
		LD   PRE1,#12h
;2A45  3  E6 F2 69 
		LD   T1,#69h
;2A48  3  46 F1 0C 
		OR   TMR,#0Ch
;2A4B  3  46 02 20 
		OR   02h,#20h
;2A4E  3  8D 25 0D 
		JP  L250D

L2A51:
;3  76 3A 10 
		TM   3Ah,#10h
;2A54  2  6B DB    
		JR  Z,L2A31
;2A56  2  98 32    
		LD  r9,32h
;2A58  3  56 E9 07 
		AND  r9,#07h
;2A5B  3  A6 E9 03 
		CP  r9,#03h
;2A5E  2  6B 05    
		JR  Z,L2A65
;2A60  3  A6 E9 04 
		CP  r9,#04h
;2A63  2  EB CC    
		JR  NZ,L2A31
L2A65:
;  3  56 FB FD 
		AND  IMR,#0FDh ; disable IRQ1
;2A68  2  82 4E    
		LDE  r4,@rr14
;2A6A  3  46 E8 80 
		OR   r8,#80h
;2A6D  3  56 E8 9F 
		AND  r8,#9Fh
;2A70  2  92 8E    
		LDE  @rr14,r8 ;
;2A72  2  AC 78    
		LD   r10,#78h
L2A74:
;  3  76 FA 20 
		TM   IRQ,#20h ; check for IRQ5
;2A77  2  6B FB    
		JR  Z,L2A74 
;2A79  3  76 03 02 
		TM   P3,#02h	; P3
;2A7C  2  6B 02    
		JR  Z,L2A80 
;2A7E  2  AC 6A    
		LD   r10,#6Ah
L2A80:
;  3  56 FA DF 
		AND  IRQ,#0DFh ; reset IRQ5
;2A83  3  D6 27 BC 
		CALL L27BC ; POP R56,R57 & IRET
;2A86  3  E6 F3 12 
		LD   PRE1,#12h
;2A89  2  A9 F2    
		LD  T1,r10
;2A8B  3  46 F1 0C 
		OR   TMR,#0Ch
;2A8E  2  82 4E    
		LDE  r4,@rr14
;2A90  3  56 E8 7F 
		AND  r8,#7Fh
;2A93  2  92 8E    
		LDE  @rr14,r8 ;
;2A95  3  8D 28 1F 
		JP  L281F

;	Remaining space is clean (0xFF)

