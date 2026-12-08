;-------------------------------------------------------------------
;- LED Panel Controller
;- Date: 07-July-1999 Rev A.
;- Designed by: Evgeny &DE

$MOD51

;-------------------------------------------------------------------
;- screen area (multiplexed)
;
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 0
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 1
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 2
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 3
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 4
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 5
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 6
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 7
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 8
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 9
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 10
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 11
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 12
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 13
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 14
; 76543210 76543210 76543210 76543210 76543210 76543210  DC output 15
; RgA0/B0  RgA1/B1  RgA2/B2  RgA3/B3  RgA4/B4  RgA5/B5
;
; * this is right upper side 
; SelectReg: bits 0..3 - to DC; 
;  bit 4 - select either register banks A or B to activate display
; Registers available for writing all the time

;-------------------------------------------------------------------
;- Constants

; LED panel real size
ScreenSizeX		EQU	48	; 0..29		; other values not supported
ScreenSizeY		EQU	10	; 0..09

; Virtual screen (bitmap placed in RAM) characteristics
VirtualScreenSizeX	EQU	256*8		; in pixels
VirtualScreenSizeY	EQU	ScreenSizeY	; in pixels

RamSize			EQU	256 ; 32768	; Data area to be copied
VideoRAMbeginAddr	EQU	00000
VideoRAMsize		EQU	(ScreenSizeX/8+1)*ScreenSizeY	;(in bytes)
VirtualScreenBeginAddr	EQU	VideoRamBeginAddr+VideoRamSize
;(in bytes)
VirtualScreenSize	EQU	(VirtualScreenSizeX/8+1)*VirtualScreenSizeY
MessageRamAddr		EQU	7000h	; for 'running string'

Timeout1G		EQU	0
Timeout1H		EQU	0
Timeout1L		EQU	50

CR		EQU	0Dh
LF		EQU	0Ah

;-------------------------------------------------------------------
;- Memory locations
TempA			EQU	00h
KeepDPH			EQU	60h
KeepDPL			EQU	61h
KeepMsgDPH		EQU	62h
KeepMsgDPL		EQU	63h
KeepVideoDPH		EQU	64h
KeepVideoDPL		EQU	65h

; Point from where the contents of virtual screen is displayed
RealScreenPositionL	EQU	66h
RealScreenPositionH	EQU	67h
TimeoutG		EQU	68h
TimeoutH		EQU	69h
TimeoutL		EQU	6Ah
ElapsedTimeG		EQU	6Bh
ElapsedTimeH		EQU	6Ch
ElapsedTimeL		EQU	6Dh

ProgramState		EQU	6Eh

BorderOnCounter		EQU	6Fh
UpdateScreenCounter	EQU	70h

Stack			EQU	40h

;-------------------------------------------------------------------
; Hardware decoded external registers
SelectRowReg	EQU	100000000000B	; output only

LowAddrPort	EQU	0110000000000000b	; output only
HighAddrPort	EQU	0010000000000000b	; output only
DataPort	EQU	0100000000000000b	; input only

;select row register
SelectReg	EQU	1000000000001100b	; out only
;LED Data registers bank 0 (from left to right)
RgA0		EQU	1000000000000000b	; out only
RgA1		EQU	1000000000000001b	; out only
RgA2		EQU	1000000000000010b	; out only
RgA3		EQU	1000000000000011b	; out only
RgA4		EQU	1000000000000100b	; out only
RgA5		EQU	1000000000000101b	; out only
RgB0		EQU	1000000000000110b	; out only
RgB1		EQU	1000000000000111b	; out only
RgB2		EQU	1000000000001000b	; out only
RgB3		EQU	1000000000001001b	; out only
RgB4		EQU	1000000000001010b	; out only
RgB5		EQU	1000000000001011b	; out only

;-------------------------------------------------------------------

		ORG	0000h
		JMP	Start
		ORG	0003h
		RETI
	        ORG	000Bh
		RETI
	        ORG	0013h
		RETI
	        ORG	001bh
		RETI
		ORG	0023h
		RETI
;-------------------------------------------------------------------
Start:
	MOV	SP,#Stack
	CALL	RAM_Test

; JMP TEST

		MOV	A,#_Init
		CALL	SetState
;###################################################################
Main:
		CALL 	Branch
		JMP	Main
;###################################################################

; $$$$$$$$$$$ TEST $$$$$$$$$$$$
	MOV	DPTR,#RgA0
	MOV	A,#0ffh
	MOVX	@DPTR,A

	MOV	DPTR,#RgA1
	MOV	A,#055h
	MOVX	@DPTR,A

	MOV	DPTR,#RgA2
	MOV	A,#0fh
	MOVX	@DPTR,A

	MOV	DPTR,#RgA3
	MOV	A,#0ffh
	MOVX	@DPTR,A

	MOV	DPTR,#SelectReg
aaa:
	INC	A
	ANL	A,#0fh
	MOVX	@DPTR,A
	JMP	aaa


;-------------------------------------------------------------------
DoUpdateScreenInit:
		MOV	UpdateScreenCounter,#0
		RET

DoUpdateScreen:
;-------------------------------------------------------------------
_TurnOffCode	EQU	20h	; for SelectReg

;- real-time version
		MOV	DPTR,#SelectReg		; turn off everything
		MOV	A,#_TurnOffCode
		MOVX	@DPTR,A

DoUpdateScreen1:
		MOV	A,UpdateScreenCounter
				; 0..(MaxSizeY-1)
DoUpdateScreen2:
		MOV	DPTR,#VideoRAMbeginAddr

		MOV	A,DPL		; select next VideoRAM address
		ADD	A,UpdateScreenCounter
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A

		MOV	KeepDPH,DPH
		MOV	KeepDPL,DPL
		MOVX	A,@DPTR
		MOV	DPTR,#RgA0
		MOVX	@DPTR,A
;----
		MOV	DPH,KeepDPH
		MOV	DPL,KeepDPL

		MOV	A,DPL		; select next VideoRAM address
		ADD	A,#ScreenSizeY
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A

		MOV	KeepDPH,DPH
		MOV	KeepDPL,DPL
		MOVX	A,@DPTR
		MOV	DPTR,#RgA1
		MOVX	@DPTR,A
;----
		MOV	DPH,KeepDPH
		MOV	DPL,KeepDPL

		MOV	A,DPL		; select next VideoRAM address
		ADD	A,#ScreenSizeY
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A

		MOV	KeepDPH,DPH
		MOV	KeepDPL,DPL
		MOVX	A,@DPTR
		MOV	DPTR,#RgA2
		MOVX	@DPTR,A
;----
		MOV	DPH,KeepDPH
		MOV	DPL,KeepDPL

		MOV	A,DPL		; select next VideoRAM address
		ADD	A,#ScreenSizeY
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A

		MOV	KeepDPH,DPH
		MOV	KeepDPL,DPL
		MOVX	A,@DPTR
		MOV	DPTR,#RgA3
		MOVX	@DPTR,A

; sel row 0
		MOV	DPTR,#SelectReg		; turn on row 0
		MOV	A,#00h
		ADD	A,UpdateScreenCounter
		MOVX	@DPTR,A

		INC	UpdateScreenCounter
		MOV	A,UpdateScreenCounter
		CLR	C
		SUBB	A,#ScreenSizeY+1
; extra row to avoid blinking of the last row
		JC	DoUpdateScreen3
	MOV	UpdateScreenCounter,#0
		JMP	DoUpdateScreenRet
DoUpdateScreen3:

; prepare registers for second row
		MOV	DPTR,#VideoRAMbeginAddr
		MOV	A,DPL		; select next VideoRAM address
;		ADD	A,#1
		ADD	A,UpdateScreenCounter	;R2
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A
;---------
		MOV	KeepDPH,DPH
		MOV	KeepDPL,DPL
		MOVX	A,@DPTR
		MOV	DPTR,#RgB0
		MOVX	@DPTR,A
;----
		MOV	DPH,KeepDPH
		MOV	DPL,KeepDPL

		MOV	A,DPL		; select next VideoRAM address
		ADD	A,#ScreenSizeY
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A

		MOV	KeepDPH,DPH
		MOV	KeepDPL,DPL
		MOVX	A,@DPTR
		MOV	DPTR,#RgB1
		MOVX	@DPTR,A
;----
		MOV	DPH,KeepDPH
		MOV	DPL,KeepDPL

		MOV	A,DPL		; select next VideoRAM address
		ADD	A,#ScreenSizeY
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A

		MOV	KeepDPH,DPH
		MOV	KeepDPL,DPL
		MOVX	A,@DPTR
		MOV	DPTR,#RgB2
		MOVX	@DPTR,A
;----
		MOV	DPH,KeepDPH
		MOV	DPL,KeepDPL

		MOV	A,DPL		; select next VideoRAM address
		ADD	A,#ScreenSizeY
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A

		MOV	KeepDPH,DPH
		MOV	KeepDPL,DPL
		MOVX	A,@DPTR
		MOV	DPTR,#RgB3
		MOVX	@DPTR,A

		MOV	DPTR,#SelectReg		; turn off everything
		MOV	A,#_TurnOffCode
		MOVX	@DPTR,A

; sel row 1
		MOV	DPTR,#SelectReg		; turn on row 1
		MOV	A,#10h
		ADD	A,UpdateScreenCounter
		MOVX	@DPTR,A

; finished 2 rows
		INC	UpdateScreenCounter

		MOV	A,UpdateScreenCounter
		CLR	C
		SUBB	A,#ScreenSizeY+1	
; extra row to avoid blinking of the last row
		JC	DoUpdateScreen3a
	MOV	UpdateScreenCounter,#0
		JMP	DoUpdateScreenRet
DoUpdateScreen3a:
		JMP	DoUpdateScreen2

DoUpdateScreenRet:
		RET

;-------------------------------------------------------------------
CopyString:
		MOV	R1,#0			; address
CopyString1:
		MOV	A,#0
		MOVC	A,@A+DPTR
		MOV	B,A			; source letter
		SUBB	A,#00
		JZ	CopyString2
		
		MOV	KeepMsgDPH,DPH
		MOV	KeepMsgDPL,DPL
		MOV	DPTR,#MessageRamAddr
		MOV	A,R1
		ADD	A,DPL
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A
; now we have RAM address for current letter				
		MOV	A,B
		MOVX	@DPTR,A

		MOV	DPH,KeepMsgDPH
		MOV	DPL,KeepMsgDPL
		INC	DPTR
		INC	R1

		JMP	CopyString1	; continue
CopyString2:
		RET

;-------------------------------------------------------------------
ReverseString:
; find the end of the string
		MOV	R1,#0		; chars counter
		MOV	R2,#0		; address counter
ReverseString1:
		MOV	A,#0
		MOVC	A,@A+DPTR
		SUBB	A,#00
		JZ	ReverseString3	; end of string
		INC	DPTR
		INC	R1		; chars counter
		JMP	ReverseString1
ReverseString2:
		MOV	A,#0
		MOVC	A,@A+DPTR
		MOV	B,A			; source letter
		
		MOV	KeepMsgDPH,DPH
		MOV	KeepMsgDPL,DPL
		MOV	DPTR,#MessageRamAddr
		MOV	A,R2
		ADD	A,DPL
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A
; now we have RAM address for current letter				
		MOV	A,B
		MOVX	@DPTR,A

		MOV	DPH,KeepMsgDPH
		MOV	DPL,KeepMsgDPL

ReverseString3:
		CALL	DEC_DPTR

		INC	R2
		DEC	R1

		MOV	A,R1
		CLR	C
		SUBB	A,#0
		JNZ	ReverseString2	; continue
		RET

;-------------------------------------------------------------------
DEC_DPTR:
; DEC DPTR
		MOV	A,DPL
		CLR	C
		SUBB	A,#1
		MOV	DPL,A
		JNC	$+4
		DEC	DPH
		RET

;-------------------------------------------------------------------
ButtonCheck:
		MOV	A,#0FFH
		MOV	P1,A
		MOV	A,P1
		ANL	A,#80h
		JZ	ButtonPressed
ButtonPressed:
		RET

;-------------------------------------------------------------------
SFX:
;		INC	BorderOnCounter
;		MOV	A,BorderOnCounter
;		ANL	A,#10H
;		SUBB	A,#10h
;		JNZ	SfxSkip
;		CALL	Border1_On
SfxSkip:
		RET
;-------------------------------------------------------------------
Border_On:
; left side
		MOV	DPTR,#VideoRAMbeginAddr
Border_OnL1:	
		MOV	A,0FFh
		MOVX	@DPTR,A

		MOV	R2,#ScreenSizeY-1		; counter
Border_OnL2:
		INC	DPTR
		MOVX	A,@DPTR
		ORL	A,#01H
		MOVX	@DPTR,A
		DJNZ	R2,Border_OnL2

		MOV	A,0FFh
		MOVX	@DPTR,A
		INC	DPTR
; middle side
		MOV	R3,#2		; VRAM width in bytes -2
Border_OnM1:	
		MOV	A,0FFh
		MOVX	@DPTR,A

		MOV	R2,#ScreenSizeY-1		; counter
Border_OnM2:
		INC	DPTR
;		MOVX	A,@DPTR
;		ORL	A,#01H
;		MOVX	@DPTR,A
		DJNZ	R2,Border_OnM2

		MOV	A,0FFh
		MOVX	@DPTR,A
		INC	DPTR
		DJNZ	R3,Border_OnM1
; right side
Border_OnR1:	
		MOV	A,0FFh
		MOVX	@DPTR,A

		MOV	R2,#ScreenSizeY-1		; counter
Border_OnR2:
		INC	DPTR
		MOVX	A,@DPTR
		ORL	A,#20H
		MOVX	@DPTR,A
		DJNZ	R2,Border_OnR2

		MOV	A,0FFh
		MOVX	@DPTR,A

		RET

;-------------------------------------------------------------------
; Only upper and lower lines
Border1_On:
; left side
		MOV	DPTR,#VideoRAMbeginAddr
Border1_OnL1:	
		MOV	A,0FFh
		MOVX	@DPTR,A

		MOV	R2,#ScreenSizeY-1		; counter
Border1_OnL2:
		INC	DPTR
;		MOVX	A,@DPTR
;		ORL	A,#01H
;		MOVX	@DPTR,A
		DJNZ	R2,Border1_OnL2

		MOV	A,0FFh
		MOVX	@DPTR,A
		INC	DPTR
; middle side
		MOV	R3,#2		; VRAM width in bytes -2
Border1_OnM1:	
		MOV	A,0FFh
		MOVX	@DPTR,A

		MOV	R2,#ScreenSizeY-1		; counter
Border1_OnM2:
		INC	DPTR
;		MOVX	A,@DPTR
;		ORL	A,#01H
;		MOVX	@DPTR,A
		DJNZ	R2,Border1_OnM2

		MOV	A,0FFh
		MOVX	@DPTR,A
		INC	DPTR
		DJNZ	R3,Border1_OnM1
; right side
Border1_OnR1:	
		MOV	A,0FFh
		MOVX	@DPTR,A

		MOV	R2,#ScreenSizeY-1		; counter
Border1_OnR2:
		INC	DPTR
;		MOVX	A,@DPTR
;		ORL	A,#20H
;		MOVX	@DPTR,A
		DJNZ	R2,Border1_OnR2

		MOV	A,0FFh
		MOVX	@DPTR,A

		RET

;-------------------------------------------------------------------
SetMessageBitmap:
		CALL	ReverseString
;	CALL	CopyString
		MOV	DPTR,#MessageRamAddr
		MOV	R3,#0			; chars count
		MOVX	A,@DPTR
		MOV	TempA,A			; code of char
		SUBB	A,#00
		JNZ	SetMessageBitmap00
		JMP	SetMessageBitmap3	; finished
SetMessageBitmap00:
		MOV	KeepMsgDPH,DPH
		MOV	KeepMsgDPL,DPL

SetMessageBitmap0:
		MOV	DPTR,#VirtualScreenBeginAddr
; multiply this value to VirtualScreenSizeY
		MOV	B,R3			; chars count
		MOV	A,#VirtualScreenSizeY
		MUL	AB
		ADD	A,DPL
		MOV	DPL,A
		MOV	A,B
		ADDC	A,DPH
		MOV	DPH,A

		INC	DPTR		; go to the second line
		MOV	KeepVideoDPH,DPH
		MOV	KeepVideoDPL,DPL

		MOV	DPTR,#CharTable
; multuply by 8
		MOV	A,TempA		; code of char
		RL	A
		RL	A
		RL	A
		ANL	A,#07h
		MOV	B,A

		MOV	A,TempA		; code of char
		RL	A
		RL	A
		RL	A
		ANL	A,#0F8h
		ADD	A,DPL
		MOV	DPL,A

		MOV	A,B
		ADDC	A,DPH
		MOV	DPH,A

; now we have bitmap address of required character in char table (8x8)
; MOV	DPTR,#CharTable
		MOV	KeepDPH,DPH	; character table address
		MOV	KeepDPL,DPL

		MOV	R2,#0	

SetMessageBitmap1:
		MOV	DPH,KeepVideoDPH
		MOV	DPL,KeepVideoDPL

		CALL	DEC_DPTR

		MOV	A,#0			; clear first line
		MOVX	@DPTR,A
		MOV	A,#VirtualScreenSizeY-1
		ADD	A,DPL
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A
		MOV	A,#0			; clear last line
		MOVX	@DPTR,A
		INC	DPTR

SetMessageBitmap1a:
		MOV	DPH,KeepDPH		; character table address
		MOV	DPL,KeepDPL

		MOV	A,#0
		MOVC	A,@A+DPTR	; get character bitmap
		MOV	R1,A

		MOV	DPH,KeepVideoDPH
		MOV	DPL,KeepVideoDPL

		MOV	A,DPL
		ADD	A,R2
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A

		MOV	A,R1
		MOVX	@DPTR,A

		MOV	DPH,KeepDPH
		MOV	DPL,KeepDPL
		INC	DPTR			; inc char bitmap address

		INC	R2
		MOV	A,R2
		CLR	C
		SUBB	A,#8			; byte counter
		JNC	SetMessageBitmap2
		MOV	KeepDPH,DPH	; character table address
		MOV	KeepDPL,DPL
		JMP	SetMessageBitmap1	; continue w/current char

SetMessageBitmap2:
; continue 
		MOV	DPH,KeepMsgDPH
		MOV	DPL,KeepMsgDPL
		INC	DPTR
		MOV	KeepMsgDPH,DPH
		MOV	KeepMsgDPL,DPL

		MOVX	A,@DPTR
		MOV	TempA,A			; code of char
		SUBB	A,#00		
		JZ	SetMessageBitmap3	; finished
		INC	R3			; CharsCount
		JMP	SetMessageBitmap0

SetMessageBitmap3:

		RET

;-------------------------------------------------------------------
SetRealScreenPosition:
		MOV	RealScreenPositionL,DPL
		MOV	RealScreenPositionH,DPH
		RET

;-------------------------------------------------------------------
GetRealScreenPosition:
		MOV	DPL,RealScreenPositionL
		MOV	DPH,RealScreenPositionH
		RET

;-------------------------------------------------------------------
;- in: RealScreenPosition
SetScreen:
; calculate real byte address based on RealScreenPosition

		CALL	GetRealScreenPosition
		MOV	A,DPL
		ANL	A,#07h
		MOV	R3,A		; bits counter
; divide position by 8
		CLR	C		; /2
		MOV	A,DPH
		RRC	A
		MOV	DPH,A
		MOV	A,DPL
		RRC	A
		MOV	DPL,A

		CLR	C		;/4
		MOV	A,DPH
		RRC	A
		MOV	DPH,A
		MOV	A,DPL
		RRC	A
		MOV	DPL,A

		CLR	C		;/8
		MOV	A,DPH
		RRC	A
		MOV	DPH,A
		MOV	A,DPL
		RRC	A
		MOV	DPL,A

		MOV	A,DPH		; keep DPTR
		MOV	R2,A
		MOV	A,DPL
		MOV	R5,A

; multiply this value to VirtualScreenSizeY=10 =2*2*2+2
;		MOV	B,DPL
;		MOV	A,#VirtualScreenSizeY
;		MUL	AB
;		MOV	DPL,A
;		MOV	DPH,B

		CLR	C		; *2
		MOV	A,DPL
		RLC	A
		MOV	DPL,A
		MOV	A,DPH
		RLC	A
		MOV	DPH,A

		CLR	C		; *2
		MOV	A,DPL
		RLC	A
		MOV	DPL,A
		MOV	A,DPH
		RLC	A
		MOV	DPH,A

		CLR	C		; *2
		MOV	A,DPL
		RLC	A
		MOV	DPL,A
		MOV	A,DPH
		RLC	A
		MOV	DPH,A
; +x+x
		MOV	A,DPH
		MOV	B,A
		MOV	A,DPL

		MOV	A,R5	; kept DPL value
		ADD	A,DPL
		MOV	DPL,A
		MOV	A,R2
		ADDC	A,B
		MOV	DPH,A

		MOV	A,DPH
		MOV	B,A
		MOV	A,DPL

		MOV	A,R5
		ADD	A,DPL
		MOV	DPL,A
		MOV	A,R2
		ADDC	A,B
		MOV	DPH,A

; insert range check here (to be completed)

		MOV	A,DPL
		ADD	A,#LOW VirtualScreenBeginAddr
		MOV	DPL,A
		MOV	A,#HIGH VirtualScreenBeginAddr
		ADDC	A,DPH
		MOV	DPH,A
; now we have the beginning address of RealScreen location inside Virtual Screen
;  in DPTR
		MOV	R2,#0
		MOV	R5,#0

SetScreen1:
		MOV	KeepDPH,DPH
		MOV	KeepDPL,DPL

		MOVX	A,@DPTR
		MOV	B,A

		MOV	A,DPL		; select next VideoRAM address
		ADD	A,#VirtualScreenSizeY
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A
		MOVX	A,@DPTR
		MOV	R4,A

		MOV	A,R3
		CLR	C
		SUBB	A,#0
		JNZ	SetScreen0a
		MOV	R1,B
		JMP	SetScreen1a
SetScreen0a:
		MOV	A,R3
		CLR	C
		SUBB	A,#1
		JNZ	SetScreen0b

		MOV	A,R4
		RRC	A
		MOV	A,B
		RRC	A
		MOV	R1,A
		JMP	SetScreen1a
SetScreen0b:
		MOV	A,R3
		CLR	C
		SUBB	A,#2
		JNZ	SetScreen0c

		MOV	A,R4
		RRC	A
		MOV	R4,A
		MOV	A,B
		RRC	A
		MOV	B,A
;
		MOV	A,R4
		RRC	A
		MOV	A,B
		RRC	A

		MOV	R1,A
		JMP	SetScreen1a
SetScreen0c:
		MOV	A,R3
		CLR	C
		SUBB	A,#3
		JNZ	SetScreen0d

		MOV	A,R4
		RRC	A
		MOV	R4,A
		MOV	A,B
		RRC	A
		MOV	B,A
;
		MOV	A,R4
		RRC	A
		MOV	R4,A
		MOV	A,B
		RRC	A
		MOV	B,A
;
		MOV	A,R4
		RRC	A
		MOV	A,B
		RRC	A

		MOV	R1,A
		JMP	SetScreen1a
SetScreen0d:
		MOV	A,R3
		CLR	C
		SUBB	A,#4
		JNZ	SetScreen0e

		MOV	A,B
		SWAP	A
		ANL	A,#00Fh
		MOV	B,A
		MOV	A,R4
		SWAP	A
		ANL	A,#0F0h
		ORL	A,B
		MOV	R1,A
		JMP	SetScreen1a
SetScreen0e:
		MOV	A,R3
		CLR	C
		SUBB	A,#5
		JNZ	SetScreen0f

		MOV	A,B
		RLC	A
		MOV	B,A
		MOV	A,R4
		RLC	A
		MOV	R4,A
;
		MOV	A,B
		RLC	A
		MOV	B,A
		MOV	A,R4
		RLC	A
		MOV	R4,A
;
		MOV	A,B
		RLC	A
		MOV	B,A
		MOV	A,R4
		RLC	A

		MOV	R1,A
		JMP	SetScreen1a
SetScreen0f:
		MOV	A,R3
		CLR	C
		SUBB	A,#6
		JNZ	SetScreen0g

		MOV	A,B
		RLC	A
		MOV	B,A
		MOV	A,R4
		RLC	A
		MOV	R4,A
;
		MOV	A,B
		RLC	A
		MOV	B,A
		MOV	A,R4
		RLC	A

		MOV	R1,A
		JMP	SetScreen1a
SetScreen0g:
		MOV	A,R3
		CLR	C
		SUBB	A,#7
		JNZ	SetScreen0h

		MOV	A,B
		RLC	A
		MOV	A,R4
		RLC	A
		MOV	R1,A
		JMP	SetScreen1a
SetScreen0h:
SetScreen1a:
; result byte is in R1

		MOV	DPTR,#VideoRAMbeginAddr
		MOV	A,DPL
		ADD	A,R2
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A

		MOV	A,R1
		MOVX	@DPTR,A

		MOV	DPH,KeepDPH
		MOV	DPL,KeepDPL
		INC	DPTR

		INC	R2		; low byte of counter
		MOV	A,#0
		ORL	A,R2
		JNZ	SetScreen2aa
		INC	R5		; high byte of counter

SetScreen2aa:
	MOV	A,R5
	CLR	C
	SUBB	A,#HIGH VideoRAMsize
	JC	SetScreen2
      	JNZ	SetScreen2ab

		MOV	A,R2
		CLR	C
		SUBB	A,#LOW VideoRAMsize
		JC	SetScreen2ab
		JMP	SetScreen2
SetScreen2ab:
		JMP	SetScreen1
SetScreen2:
	
		RET

;-------------------------------------------------------------------
SetTimeout1:
		MOV	TimeoutG,#Timeout1G
		MOV	TimeoutH,#Timeout1H
		MOV	TimeoutL,#Timeout1L
		RET

;-------------------------------------------------------------------
ClearElapsedTime:
		MOV	ElapsedTimeL,#0
		MOV	ElapsedTimeH,#0
		MOV	ElapsedTimeG,#0
		RET		

;-------------------------------------------------------------------
IncElapsedTime:
		MOV	A,ElapsedTimeL
		ADD	A,#1
		MOV	ElapsedTimeL,A
		JNZ	IncElapsedTimeRet
		MOV	A,ElapsedTimeH
		ADD	A,#1
		MOV	ElapsedTimeH,A
		JNZ	IncElapsedTimeRet
		MOV	A,ElapsedTimeG
		ADD	A,#1
		MOV	ElapsedTimeG,A
;		JNZ	IncElapsedTimeRet
IncElapsedTimeRet:
		RET		

;-------------------------------------------------------------------
;--------------------- Timeout Check --------------------------
TimeoutCheck:
;Compare ElapsedTime And specified Time
;Compare highest bytes
		MOV	A,TimeoutG		;
		CLR	C
		SUBB	A,ElapsedTimeG		;W:=ElapsedTimeG-nn
		JNZ	Cmpr_notz
;Compare higher bytes
		MOV	A,TimeoutH		;
		CLR	C
		SUBB	A,ElapsedTimeH		;W:=ElapsedTimeH-nn
		JNZ	Cmpr_notz
;Compare lower bytes
		MOV	A,TimeoutL		;
		CLR	C
		SUBB	A,ElapsedTimeL		;W:=ElapsedTimeL-nn
Cmpr_notz:
						;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
		JNC	TE_Exit
;If ElapsedTime>Timeout Value then we're here
Timeout:
					; Timeout has been reached
		ANL	A,#0
		RET
TE_Exit:
		MOV	A,#1			; Timeout hasn't been reached
		ORL	A,#0
		RET

;-------------------------------------------------------------------
Setstate:
		MOV	ProgramState,A
		RET

;-------------------------------------------------------------------
Branch:
	MOV	DPTR,#BranchTable
	MOV	A,ProgramState
	CLR	C
	SUBB	A,#NumberOfStates	;+1
	JNC	BranchError
	MOV	A,DPL
	ADD	A,ProgramState
	ADD	A,ProgramState
	ADD	A,ProgramState
	MOV	DPL,A
	JNC	Br000	;$+4
	INC	DPH
Br000:
	MOV	A,#0
	JMP	@A+DPTR		; Jump to table vector
	RET
	
BranchError:
	JMP	CriticalError


BranchTable:
_Init			EQU	0
			JMP	Init
_UpdateScreen		EQU	1
			JMP	UpdateScreen
_GoRight		EQU	2
			JMP	GoRight
NumberOfStates		EQU	3

Init:
		MOV	DPTR,#Message1
		CALL	SetMessageBitmap
		MOV	DPTR,#Message1Length-ScreenSizeX
		CALL	SetRealScreenPosition
	        CALL	SetScreen

		CALL	ClearElapsedTime
		CALL	SetTimeout1
		MOV	A,#_UpdateScreen
		CALL	SetState
		RET
UpdateScreen:
OnButtonPressed:
		CALL	DoUpdateScreen	
		CALL	ButtonCheck
		JZ	OnButtonPressed

		CALL	IncElapsedTime
		CALL	TimeoutCheck
		JNZ	UpdateScreen1
		CALL	ClearElapsedTime
		CALL	GetRealScreenPosition

; 	INC	DPTR			; uncomment this line and comment the next one to change direction
		CALL	DEC_DPTR

;Check if the string is displayed completely

		MOV	A,DPH
		CLR	C
		SUBB	A,#HIGH ScreenSizeX
		JNZ	UpdScr_NE
		MOV	A,DPL
		CLR	C
		SUBB	A,#LOW ScreenSizeX
		JNZ	UpdScr_NE
		JMP	UpdScr_EQ
UpdScr_NE:
		JNC	UpdScr2
UpdScr_EQ:


		MOV	DPTR,#Message1Length-ScreenSizeX
UpdScr2:
		CALL	SetRealScreenPosition
	        CALL	SetScreen
		CALL	SFX
UpdateScreen1:
		RET
GoRight:
	
		RET

;-------------------------------------------------------------------
CriticalError:
		MOV	A,#00
		MOV	P1,A
		CALL	ErrDly
		MOV	A,#0FFh
		MOV	P1,A
		CALL	ErrDly
		JMP	CriticalError

;-------------------------------------------------------------------
ErrDly:
		MOV	R0,#80h
ErrDly1:
		MOV	R1,#00h
ErrDly2:
		DJNZ	R1,ErrDly2
		DJNZ	R0,ErrDly1
		RET	
;-------------------------------------------------------------------
RAM_Test:
	CALL	TestLEDon

	MOV	DPTR,#0000000000000000b	; 
	MOV	R1,#01
RAM_TestW1:
	MOV	A,R1
	MOVX	@DPTR,A
	MOV	R0,A
	MOVX	A,@DPTR
	CLR	C
 	SUBB	A,R0
	JNZ	RAM_TestError
	INC	DPTR
	INC	R1
	MOV	A,DPH
	ANL	A,#80h
	JZ	RAM_TestW1
	CALL	TestLEDoff
; checking RAM
	MOV	DPTR,#0000000000000000b	; 
	MOV	R1,#01
RAM_TestR1:
	MOV	A,R1
;	MOVX	@DPTR,A
;	MOV	R0,A
	MOVX	A,@DPTR
	CLR	C
 	SUBB	A,R1
	JNZ	RAM_TestError
	INC	DPTR
	INC	R1
	MOV	A,DPH
	ANL	A,#80h
	JZ	RAM_TestR1
	CALL	TestLEDon
	RET

RAM_TestError:
	JMP	CriticalError
;	RET

;-------------------------------------------------------------------
TestLEDon:
	MOV	P1,#00h
	RET

;-------------------------------------------------------------------
TestLEDoff:
	MOV	P1,#01h
	RET

;-------------------------------------------------------------------
CharTable:
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	01111110b
		DB	10000001b
		DB	10100101b
		DB	10000001b
		DB	10111101b
		DB	10011001b
		DB	10000001b
		DB	01111110b

		DB	01111110b
		DB	11111111b
		DB	11011011b
		DB	11111111b
		DB	11000011b
		DB	11100111b
		DB	11111111b
		DB	01111110b

		DB	01101100b
		DB	11111110b
		DB	11111110b
		DB	11111110b
		DB	01111100b
		DB	00111000b
		DB	00010000b
		DB	00000000b

		DB	00010000b
		DB	00111000b
		DB	01111100b
		DB	11111110b
		DB	01111100b
		DB	00111000b
		DB	00010000b
		DB	00000000b

		DB	00111000b
		DB	01111100b
		DB	00111000b
		DB	11111110b
		DB	11111110b
		DB	11010110b
		DB	00010000b
		DB	00111000b

		DB	00010000b
		DB	00010000b
		DB	00111000b
		DB	01111100b
		DB	11111110b
		DB	01111100b
		DB	00010000b
		DB	00111000b

		DB	00000000b
		DB	00000000b
		DB	00011000b
		DB	00111100b
		DB	00111100b
		DB	00011000b
		DB	00000000b
		DB	00000000b

		DB	11111111b
		DB	11111111b
		DB	11100111b
		DB	11000011b
		DB	11000011b
		DB	11100111b
		DB	11111111b
		DB	11111111b

		DB	00000000b
		DB	00111100b
		DB	01100110b
		DB	01000010b
		DB	01000010b
		DB	01100110b
		DB	00111100b
		DB	00000000b

		DB	11111111b
		DB	11000011b
		DB	10011001b
		DB	10111101b
		DB	10111101b
		DB	10011001b
		DB	11000011b
		DB	11111111b

		DB	00001111b
		DB	00000111b
		DB	00001111b
		DB	01111101b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	01111000b

		DB	00111100b
		DB	01100110b
		DB	01100110b
		DB	01100110b
		DB	00111100b
		DB	00011000b
		DB	01111110b
		DB	00011000b

		DB	00111111b
		DB	00110011b
		DB	00111111b
		DB	00110000b
		DB	00110000b
		DB	01110000b
		DB	11110000b
		DB	11100000b

		DB	01111111b
		DB	01100011b
		DB	01111111b
		DB	01100011b
		DB	01100011b
		DB	01100111b
		DB	11100110b
		DB	11000000b

		DB	00011000b
		DB	11011011b
		DB	00111100b
		DB	11100111b
		DB	11100111b
		DB	00111100b
		DB	11011011b
		DB	00011000b

		DB	10000000b
		DB	11100000b
		DB	11111000b
		DB	11111110b
		DB	11111000b
		DB	11100000b
		DB	10000000b
		DB	00000000b

		DB	00000010b
		DB	00001110b
		DB	00111110b
		DB	11111110b
		DB	00111110b
		DB	00001110b
		DB	00000010b
		DB	00000000b

		DB	00011000b
		DB	00111100b
		DB	01111110b
		DB	00011000b
		DB	00011000b
		DB	01111110b
		DB	00111100b
		DB	00011000b

		DB	01100110b
		DB	01100110b
		DB	01100110b
		DB	01100110b
		DB	01100110b
		DB	00000000b
		DB	01100110b
		DB	00000000b

		DB	01111111b
		DB	11011011b
		DB	11011011b
		DB	01111011b
		DB	00011011b
		DB	00011011b
		DB	00011011b
		DB	00000000b

		DB	00111110b
		DB	01100011b
		DB	00111000b
		DB	01101100b
		DB	01101100b
		DB	00111000b
		DB	11001100b
		DB	01111000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	01111110b
		DB	01111110b
		DB	01111110b
		DB	00000000b

		DB	00011000b
		DB	00111100b
		DB	01111110b
		DB	00011000b
		DB	01111110b
		DB	00111100b
		DB	00011000b
		DB	11111111b

		DB	00011000b
		DB	00111100b
		DB	01111110b
		DB	00011000b
		DB	00011000b
		DB	00011000b
		DB	00011001b
		DB	00000000b

		DB	00011000b
		DB	00011000b
		DB	00011000b
		DB	00011000b
		DB	01111110b
		DB	00111100b
		DB	00011000b
		DB	00000000b

		DB	00000000b
		DB	00011000b
		DB	00001100b
		DB	11111110b
		DB	00001100b
		DB	00011000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00110000b
		DB	01100000b
		DB	11111110b
		DB	01100000b
		DB	00110000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11000000b
		DB	11000000b
		DB	11000000b
		DB	11111110b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00100100b
		DB	01100110b
		DB	11111111b
		DB	01100110b
		DB	00100100b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00011000b
		DB	00111100b
		DB	01111110b
		DB	11111111b
		DB	11111111b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	11111111b
		DB	11111111b
		DB	01111110b
		DB	00111100b
		DB	00011000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00110000b
		DB	01111000b
		DB	01111000b
		DB	00110000b
		DB	00110000b
		DB	00000000b
		DB	00110000b
		DB	00000000b

		DB	01101100b
		DB	01101100b
		DB	01101100b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	01101100b
		DB	01101100b
		DB	11111110b
		DB	01101100b
		DB	11111110b
		DB	01101100b
		DB	01101100b
		DB	00000000b

		DB	00110000b
		DB	01111100b
		DB	11000000b
		DB	01111000b
		DB	00001100b
		DB	11111000b
		DB	00110000b
		DB	00000000b

		DB	00000000b
		DB	11000110b
		DB	11001100b
		DB	00011000b
		DB	00110000b
		DB	01100110b
		DB	11000110b
		DB	00000000b

		DB	00111000b
		DB	01101100b
		DB	00111000b
		DB	01110110b
		DB	11011100b
		DB	11001100b
		DB	01110110b
		DB	00000000b

		DB	01100000b
		DB	01100000b
		DB	11000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00011000b
		DB	00110000b
		DB	01100000b
		DB	01100000b
		DB	01100000b
		DB	00110000b
		DB	00011000b
		DB	00000000b

		DB	01100000b
		DB	00110000b
		DB	00011000b
		DB	00011000b
		DB	00011000b
		DB	00110000b
		DB	01100000b
		DB	00000000b

		DB	00000000b
		DB	01100110b
		DB	00111100b
		DB	11111111b
		DB	00111100b
		DB	01100110b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00110000b
		DB	00110000b
		DB	11111100b
		DB	00110000b
		DB	00110000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00110000b
		DB	00110000b
		DB	01100000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11111100b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00110000b
		DB	00110000b
		DB	00000000b

		DB	00000110b
		DB	00001100b
		DB	00011000b
		DB	00110000b
		DB	01100000b
		DB	11000000b
		DB	10000000b
		DB	00000000b

		DB	01111100b
		DB	11000110b
		DB	11001110b
		DB	11011110b
		DB	11110110b
		DB	11100110b
		DB	01111100b
		DB	00000000b

		DB	00110000b
		DB	01110000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	11111100b
		DB	00000000b

		DB	01111000b
		DB	11001100b
		DB	00001100b
		DB	00111000b
		DB	01100000b
		DB	11001100b
		DB	11111100b
		DB	00000000b

		DB	01111000b
		DB	11001100b
		DB	00001100b
		DB	00111000b
		DB	00001100b
		DB	11001100b
		DB	01111000b
		DB	00000000b

		DB	00011100b
		DB	00111100b
		DB	01101100b
		DB	11001100b
		DB	11111110b
		DB	00001100b
		DB	00011110b
		DB	00000000b

		DB	11111100b
		DB	11000000b
		DB	11111000b
		DB	00001100b
		DB	00001100b
		DB	11001100b
		DB	01111000b
		DB	00000000b

		DB	00111000b
		DB	01100000b
		DB	11000000b
		DB	11111000b
		DB	11001100b
		DB	11001100b
		DB	01111000b
		DB	00000000b

		DB	11111100b
		DB	11001100b
		DB	00001100b
		DB	00011000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	00000000b

		DB	01111000b
		DB	11001100b
		DB	11001100b
		DB	01111000b
		DB	11001100b
		DB	11001100b
		DB	01111000b
		DB	00000000b

		DB	01111000b
		DB	11001100b
		DB	11001100b
		DB	01111100b
		DB	00001100b
		DB	00011000b
		DB	01110000b
		DB	00000000b

		DB	00000000b
		DB	00110000b
		DB	00110000b
		DB	00000000b
		DB	00000000b
		DB	00110000b
		DB	00110000b
		DB	00000000b

		DB	00000000b
		DB	00110000b
		DB	00110000b
		DB	00000000b
		DB	00000000b
		DB	00110000b
		DB	00110000b
		DB	01100000b

		DB	00011000b
		DB	00110000b
		DB	01100000b
		DB	11000000b
		DB	01100000b
		DB	00110000b
		DB	00011000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11111100b
		DB	00000000b
		DB	00000000b
		DB	11111100b
		DB	00000000b
		DB	00000000b

		DB	01100000b
		DB	00110000b
		DB	00011000b
		DB	00001100b
		DB	00011000b
		DB	00110000b
		DB	01100000b
		DB	00000000b

		DB	01111000b
		DB	11001100b
		DB	00001100b
		DB	00011000b
		DB	00110000b
		DB	00000000b
		DB	00110000b
		DB	00000000b

		DB	01111100b
		DB	11000110b
		DB	11011110b
		DB	11011110b
		DB	11011110b
		DB	11000000b
		DB	01111000b
		DB	00000000b

		DB	00110000b
		DB	01111000b
		DB	11001100b
		DB	11001100b
		DB	11111100b
		DB	11001100b
		DB	11001100b
		DB	00000000b

		DB	11111100b
		DB	01100110b
		DB	01100110b
		DB	01111100b
		DB	01100110b
		DB	01100110b
		DB	11111100b
		DB	00000000b

		DB	00111100b
		DB	01100110b
		DB	11000000b
		DB	11000000b
		DB	11000000b
		DB	01100110b
		DB	00111100b
		DB	00000000b

		DB	11111000b
		DB	01101100b
		DB	01100110b
		DB	01100110b
		DB	01100110b
		DB	01101100b
		DB	11111000b
		DB	00000000b

		DB	11111110b
		DB	01100010b
		DB	01101000b
		DB	01111000b
		DB	01101000b
		DB	01100010b
		DB	11111110b
		DB	00000000b

		DB	11111110b
		DB	01100010b
		DB	01101000b
		DB	01111000b
		DB	01101000b
		DB	01100000b
		DB	11110000b
		DB	00000000b

		DB	00111100b
		DB	01100110b
		DB	11000000b
		DB	11000000b
		DB	11001110b
		DB	01100110b
		DB	00111110b
		DB	00000000b

		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11111100b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	00000000b

		DB	01111000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	01111000b
		DB	00000000b

		DB	00011110b
		DB	00001100b
		DB	00001100b
		DB	00001100b
		DB	11001100b
		DB	11001100b
		DB	01111000b
		DB	00000000b

		DB	11100110b
		DB	01100110b
		DB	01101100b
		DB	01111000b
		DB	01101100b
		DB	01100110b
		DB	11100110b
		DB	00000000b

		DB	11110000b
		DB	01100000b
		DB	01100000b
		DB	01100000b
		DB	01100010b
		DB	01100110b
		DB	11111110b
		DB	00000000b

		DB	11000110b
		DB	11101110b
		DB	11111110b
		DB	11111110b
		DB	11010110b
		DB	11000110b
		DB	11000110b
		DB	00000000b

		DB	11000110b
		DB	11100110b
		DB	11110110b
		DB	11011110b
		DB	11001110b
		DB	11000110b
		DB	11000110b
		DB	00000000b

		DB	00111000b
		DB	01101100b
		DB	11000110b
		DB	11000110b
		DB	11000110b
		DB	01101100b
		DB	00111000b
		DB	00000000b

		DB	11111100b
		DB	01100110b
		DB	01100110b
		DB	01111100b
		DB	01100000b
		DB	01100000b
		DB	11110000b
		DB	00000000b

		DB	01111000b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11011100b
		DB	01111000b
		DB	00011100b
		DB	00000000b

		DB	11111100b
		DB	01100110b
		DB	01100110b
		DB	01111100b
		DB	01101100b
		DB	01100110b
		DB	11100110b
		DB	00000000b

		DB	01111000b
		DB	11001100b
		DB	01100000b
		DB	00110000b
		DB	00011000b
		DB	11001100b
		DB	01111000b
		DB	00000000b

		DB	11111100b
		DB	10110100b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	01111000b
		DB	00000000b

		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11111100b
		DB	00000000b

		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	01111000b
		DB	00110000b
		DB	00000000b

		DB	11000110b
		DB	11000110b
		DB	11000110b
		DB	11010110b
		DB	11111110b
		DB	11101110b
		DB	11000110b
		DB	00000000b

		DB	11000110b
		DB	11000110b
		DB	01101100b
		DB	00111000b
		DB	00111000b
		DB	01101100b
		DB	11000110b
		DB	00000000b

		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	01111000b
		DB	00110000b
		DB	00110000b
		DB	01111000b
		DB	00000000b

		DB	11111110b
		DB	11000110b
		DB	10001100b
		DB	00011000b
		DB	00110010b
		DB	01100110b
		DB	11111110b
		DB	00000000b

		DB	01111000b
		DB	01100000b
		DB	01100000b
		DB	01100000b
		DB	01100000b
		DB	01100000b
		DB	01111000b
		DB	00000000b

		DB	11000000b
		DB	01100000b
		DB	00110000b
		DB	00011000b
		DB	00001100b
		DB	00000110b
		DB	00000010b
		DB	00000000b

		DB	01111000b
		DB	00011000b
		DB	00011000b
		DB	00011000b
		DB	00011000b
		DB	00011000b
		DB	01111000b
		DB	00000000b

		DB	00010000b
		DB	00111000b
		DB	01101100b
		DB	11000110b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11111111b

		DB	00110000b
		DB	00110000b
		DB	00011000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	01111000b
		DB	00001100b
		DB	01111100b
		DB	11001100b
		DB	01110110b
		DB	00000000b

		DB	11100000b
		DB	01100000b
		DB	01100000b
		DB	01111100b
		DB	01100110b
		DB	01100110b
		DB	11011100b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	01111000b
		DB	11001100b
		DB	11000000b
		DB	11001100b
		DB	01111000b
		DB	00000000b

		DB	00011100b
		DB	00001100b
		DB	00001100b
		DB	01111100b
		DB	11001100b
		DB	11001100b
		DB	01110110b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	01111000b
		DB	11001100b
		DB	11111100b
		DB	11000000b
		DB	01111000b
		DB	00000000b

		DB	00111000b
		DB	01101100b
		DB	01100000b
		DB	11110000b
		DB	01100000b
		DB	01100000b
		DB	11110000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	01110110b
		DB	11001100b
		DB	11001100b
		DB	01111100b
		DB	00001100b
		DB	11111000b

		DB	11100000b
		DB	01100000b
		DB	01101100b
		DB	01110110b
		DB	01100110b
		DB	01100110b
		DB	11100110b
		DB	00000000b

		DB	00110000b
		DB	00000000b
		DB	01110000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	01111000b
		DB	00000000b

		DB	00001100b
		DB	00000000b
		DB	00001100b
		DB	00001100b
		DB	00001100b
		DB	11001100b
		DB	11001100b
		DB	01111000b

		DB	11100000b
		DB	01100000b
		DB	01100110b
		DB	01101100b
		DB	01111000b
		DB	01101100b
		DB	11100110b
		DB	00000000b

		DB	01110000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	01111000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11001100b
		DB	11111110b
		DB	11111110b
		DB	11010110b
		DB	11000110b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11111000b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	01111000b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	01111000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11011100b
		DB	01100110b
		DB	01100110b
		DB	01111100b
		DB	01100000b
		DB	11110000b

		DB	00000000b
		DB	00000000b
		DB	01110110b
		DB	11001100b
		DB	11001100b
		DB	01111100b
		DB	00001100b
		DB	00011110b

		DB	00000000b
		DB	00000000b
		DB	11011100b
		DB	01110110b
		DB	01100110b
		DB	01100000b
		DB	11110000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	01111100b
		DB	11000000b
		DB	01111000b
		DB	00001100b
		DB	11111000b
		DB	00000000b

		DB	00010000b
		DB	00110000b
		DB	01111100b
		DB	00110000b
		DB	00110000b
		DB	00110100b
		DB	00011000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	01110110b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	01111000b
		DB	00110000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11000110b
		DB	11010110b
		DB	11111110b
		DB	11111110b
		DB	01101100b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11000110b
		DB	01101100b
		DB	00111000b
		DB	01101100b
		DB	11000110b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	01111100b
		DB	00001100b
		DB	11111000b

		DB	00000000b
		DB	00000000b
		DB	11111100b
		DB	10011000b
		DB	00110000b
		DB	01100100b
		DB	11111100b
		DB	00000000b

		DB	00011100b
		DB	00110000b
		DB	00110000b
		DB	11100000b
		DB	00110000b
		DB	00110000b
		DB	00011100b
		DB	00000000b

		DB	00011000b
		DB	00011000b
		DB	00011000b
		DB	00000000b
		DB	00011000b
		DB	00011000b
		DB	00011000b
		DB	00000000b

		DB	11100000b
		DB	00110000b
		DB	00110000b
		DB	00011100b
		DB	00110000b
		DB	00110000b
		DB	11100000b
		DB	00000000b

		DB	01110110b
		DB	11011100b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00010000b
		DB	00111000b
		DB	01101100b
		DB	11000110b
		DB	11000110b
		DB	11111110b
		DB	00000000b

		DB	00001110b
		DB	00011110b
		DB	00110110b
		DB	01100110b
		DB	11111110b
		DB	11000110b
		DB	11000110b
		DB	00000000b

		DB	11111100b
		DB	11000000b
		DB	11000000b
		DB	11111100b
		DB	11000110b
		DB	11000110b
		DB	11111100b
		DB	00000000b

		DB	11111000b
		DB	11001100b
		DB	11001100b
		DB	11111100b
		DB	11000110b
		DB	11000110b
		DB	11111100b
		DB	00000000b

		DB	11111100b
		DB	11000000b
		DB	11000000b
		DB	11000000b
		DB	11000000b
		DB	11000000b
		DB	11000000b
		DB	00000000b

		DB	01111110b
		DB	01100110b
		DB	01100110b
		DB	01100110b
		DB	01100110b
		DB	01100110b
		DB	11111111b
		DB	11000011b

		DB	11111100b
		DB	11000000b
		DB	11000000b
		DB	11111000b
		DB	11000000b
		DB	11000000b
		DB	11111110b
		DB	00000000b

		DB	11011011b
		DB	11011011b
		DB	01111110b
		DB	00011000b
		DB	01111110b
		DB	11011011b
		DB	11011011b
		DB	00000000b

		DB	00111100b
		DB	01100110b
		DB	00000110b
		DB	00111100b
		DB	00000110b
		DB	11000110b
		DB	01111100b
		DB	00000000b

		DB	11000110b
		DB	11000110b
		DB	11001110b
		DB	11011110b
		DB	11110110b
		DB	11100110b
		DB	11000110b
		DB	00000000b

		DB	11010110b
		DB	11000110b
		DB	11001110b
		DB	11011110b
		DB	11110110b
		DB	11100110b
		DB	11000110b
		DB	00000000b

		DB	11000110b
		DB	11001100b
		DB	11011000b
		DB	11111000b
		DB	11001100b
		DB	11000110b
		DB	11000110b
		DB	00000000b

		DB	00000110b
		DB	00001110b
		DB	00011110b
		DB	00110110b
		DB	01100110b
		DB	11000110b
		DB	11000110b
		DB	00000000b

		DB	11000110b
		DB	11101110b
		DB	11111110b
		DB	11010110b
		DB	11000110b
		DB	11000110b
		DB	11000110b
		DB	00000000b

		DB	11000110b
		DB	11000110b
		DB	11000110b
		DB	11111110b
		DB	11000110b
		DB	11000110b
		DB	11000110b
		DB	00000000b

		DB	01111100b
		DB	11000110b
		DB	11000110b
		DB	11000110b
		DB	11000110b
		DB	11000110b
		DB	01111100b
		DB	00000000b

		DB	11111110b
		DB	11000110b
		DB	11000110b
		DB	11000110b
		DB	11000110b
		DB	11000110b
		DB	11000110b
		DB	00000000b

		DB	11111100b
		DB	11000110b
		DB	11000110b
		DB	11111100b
		DB	11000000b
		DB	11000000b
		DB	11000000b
		DB	00000000b

		DB	01111100b
		DB	11000110b
		DB	11000000b
		DB	11000000b
		DB	11000000b
		DB	11000110b
		DB	01111100b
		DB	00000000b

		DB	11111100b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	00000000b

		DB	11000110b
		DB	11000110b
		DB	11000110b
		DB	01111110b
		DB	00000110b
		DB	11000110b
		DB	01111100b
		DB	00000000b

		DB	00011000b
		DB	01111110b
		DB	11011011b
		DB	11011011b
		DB	11011011b
		DB	01111110b
		DB	00011000b
		DB	00000000b

		DB	11000011b
		DB	01100110b
		DB	00111100b
		DB	00011000b
		DB	00111100b
		DB	01100110b
		DB	11000011b
		DB	00000000b

		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11111110b
		DB	00000110b

		DB	11000110b
		DB	11000110b
		DB	11000110b
		DB	01111110b
		DB	00000110b
		DB	00000110b
		DB	00000110b
		DB	00000000b

		DB	11010110b
		DB	11010110b
		DB	11010110b
		DB	11010110b
		DB	11010110b
		DB	11010110b
		DB	11111110b
		DB	00000000b

		DB	11010110b
		DB	11010110b
		DB	11010110b
		DB	11010110b
		DB	11010110b
		DB	11010110b
		DB	11111111b
		DB	00000011b

		DB	11110000b
		DB	00110000b
		DB	00110000b
		DB	00111110b
		DB	00110011b
		DB	00110011b
		DB	00111110b
		DB	00000000b

		DB	11000010b
		DB	11000010b
		DB	11000010b
		DB	11110010b
		DB	11011010b
		DB	11011010b
		DB	11110010b
		DB	00000000b

		DB	11000000b
		DB	11000000b
		DB	11000000b
		DB	11111100b
		DB	11000110b
		DB	11000110b
		DB	11111100b
		DB	00000000b

		DB	01111100b
		DB	11000110b
		DB	00000110b
		DB	00011110b
		DB	00000110b
		DB	11000110b
		DB	01111100b
		DB	00000000b

		DB	11001110b
		DB	11011011b
		DB	11011011b
		DB	11111011b
		DB	11011011b
		DB	11011011b
		DB	11001110b
		DB	00000000b

		DB	01111110b
		DB	11000110b
		DB	11000110b
		DB	01111110b
		DB	00110110b
		DB	01100110b
		DB	11000110b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	01111000b
		DB	00001100b
		DB	01111100b
		DB	11001100b
		DB	01111110b
		DB	00000000b

		DB	00000100b
		DB	01111000b
		DB	11000000b
		DB	11111000b
		DB	11001100b
		DB	11001100b
		DB	01111000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11111000b
		DB	11001100b
		DB	11111000b
		DB	11000110b
		DB	11111100b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11111100b
		DB	11000000b
		DB	11000000b
		DB	11000000b
		DB	11000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	01111110b
		DB	01100110b
		DB	01100110b
		DB	01100110b
		DB	11111111b
		DB	11000011b

		DB	00000000b
		DB	00000000b
		DB	01111000b
		DB	11001100b
		DB	11111100b
		DB	11000000b
		DB	01111100b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11011011b
		DB	01111110b
		DB	00011000b
		DB	01111110b
		DB	11011011b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	01111000b
		DB	11001100b
		DB	00011000b
		DB	11001100b
		DB	01111000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11001100b
		DB	11001100b
		DB	11011100b
		DB	11101100b
		DB	11001100b
		DB	00000000b

		DB	00110000b
		DB	00000000b
		DB	11001100b
		DB	11001100b
		DB	11011100b
		DB	11101100b
		DB	11001100b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11001100b
		DB	11011000b
		DB	11110000b
		DB	11001100b
		DB	11001100b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00001110b
		DB	00011110b
		DB	00110110b
		DB	01100110b
		DB	11000110b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11000110b
		DB	11101110b
		DB	11010110b
		DB	11000110b
		DB	11000110b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11001100b
		DB	11001100b
		DB	11111100b
		DB	11001100b
		DB	11001100b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	01111000b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	01111000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11111100b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	00000000b

		DB	00100010b
		DB	10001000b
		DB	00100010b
		DB	10001000b
		DB	00100010b
		DB	10001000b
		DB	00100010b
		DB	10001000b

		DB	01010101b
		DB	10101010b
		DB	01010101b
		DB	10101010b
		DB	01010101b
		DB	10101010b
		DB	01010101b
		DB	10101010b

		DB	11011011b
		DB	01110111b
		DB	11011011b
		DB	11101110b
		DB	11011011b
		DB	01110111b
		DB	11011011b
		DB	11101110b

		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	11110000b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	00010000b
		DB	00010000b
		DB	11110000b
		DB	00010000b
		DB	11110000b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	11110100b
		DB	00010100b
		DB	00010100b
		DB	00010100b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11111100b
		DB	00010100b
		DB	00010100b
		DB	00010100b

		DB	00000000b
		DB	00000000b
		DB	11110000b
		DB	00010000b
		DB	11110000b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	00010100b
		DB	00010100b
		DB	11110100b
		DB	00000100b
		DB	11110100b
		DB	00010100b
		DB	00010100b
		DB	00010100b

		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	00010100b

		DB	00000000b
		DB	00000000b
		DB	11111100b
		DB	00000100b
		DB	11110100b
		DB	00010100b
		DB	00010100b
		DB	00010100b

		DB	00010100b
		DB	00010100b
		DB	11110100b
		DB	00000100b
		DB	11111100b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	11111100b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00010000b
		DB	00010000b
		DB	11110000b
		DB	00010000b
		DB	11110000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11110000b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00011111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	11111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11111111b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00011111b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	11111111b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	00010000b
		DB	00010000b
		DB	00011111b
		DB	00010000b
		DB	00011111b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	00010111b
		DB	00010100b
		DB	00010100b
		DB	00010100b

		DB	00010100b
		DB	00010100b
		DB	00010111b
		DB	00010000b
		DB	00011111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00011111b
		DB	00010000b
		DB	00010111b
		DB	00010100b
		DB	00010100b
		DB	00010100b

		DB	00010100b
		DB	00010100b
		DB	11110111b
		DB	00000000b
		DB	11111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11111111b
		DB	00000000b
		DB	11110111b
		DB	00010100b
		DB	00010100b
		DB	00010100b

		DB	00010100b
		DB	00010100b
		DB	00010111b
		DB	00010000b
		DB	00010111b
		DB	00010100b
		DB	00010100b
		DB	00010100b

		DB	00000000b
		DB	00000000b
		DB	11111111b
		DB	00000000b
		DB	11111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00010100b
		DB	00010100b
		DB	11110111b
		DB	00000000b
		DB	11110111b
		DB	00010100b
		DB	00010100b
		DB	00010100b

		DB	00010000b
		DB	00010000b
		DB	11111111b
		DB	00000000b
		DB	11111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	11111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11111111b
		DB	00000000b
		DB	11111111b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11111111b
		DB	00010100b
		DB	00010100b
		DB	00010100b

		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	00011111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00010000b
		DB	00010000b
		DB	00011111b
		DB	00010000b
		DB	00011111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00011111b
		DB	00010000b
		DB	00011111b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00011111b
		DB	00010100b
		DB	00010100b
		DB	00010100b

		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	00010100b
		DB	11111111b
		DB	00010100b
		DB	00010100b
		DB	00010100b

		DB	00010000b
		DB	00010000b
		DB	11111111b
		DB	00010000b
		DB	11111111b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	11110000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00011111b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	11111111b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	11111111b

		DB	11110000b
		DB	11110000b
		DB	11110000b
		DB	11110000b
		DB	11110000b
		DB	11110000b
		DB	11110000b
		DB	11110000b

		DB	00001111b
		DB	00001111b
		DB	00001111b
		DB	00001111b
		DB	00001111b
		DB	00001111b
		DB	00001111b
		DB	00001111b

		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11111000b
		DB	11001100b
		DB	11001100b
		DB	11111000b
		DB	11000000b
		DB	11000000b

		DB	00000000b
		DB	00000000b
		DB	01111000b
		DB	11001100b
		DB	11000000b
		DB	11001100b
		DB	01111000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11111100b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11001100b
		DB	11001100b
		DB	01111100b
		DB	00001100b
		DB	11001100b
		DB	01111000b

		DB	00000000b
		DB	00011000b
		DB	01111110b
		DB	11011011b
		DB	11011011b
		DB	01111110b
		DB	00011000b
		DB	00011000b

		DB	00000000b
		DB	00000000b
		DB	11000110b
		DB	01101100b
		DB	00111000b
		DB	01101100b
		DB	11000110b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11001100b
		DB	11111110b
		DB	00000110b

		DB	00000000b
		DB	00000000b
		DB	11001100b
		DB	11001100b
		DB	01111100b
		DB	00001100b
		DB	00001100b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11010110b
		DB	11010110b
		DB	11010110b
		DB	11010110b
		DB	11111110b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11010110b
		DB	11010110b
		DB	11010110b
		DB	11010110b
		DB	11111111b
		DB	00000011b

		DB	00000000b
		DB	00000000b
		DB	11110000b
		DB	00110000b
		DB	00111110b
		DB	00110011b
		DB	00111110b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11000010b
		DB	11000010b
		DB	11110010b
		DB	11011010b
		DB	11110010b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11000000b
		DB	11000000b
		DB	11111000b
		DB	11001100b
		DB	11111000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	01111100b
		DB	11000110b
		DB	00011110b
		DB	11000110b
		DB	01111100b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11001110b
		DB	11011011b
		DB	11111011b
		DB	11011011b
		DB	11001110b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	01111100b
		DB	11001100b
		DB	01111100b
		DB	01101100b
		DB	11001100b
		DB	00000000b

		DB	01010000b
		DB	11111100b
		DB	11000000b
		DB	11110000b
		DB	11000000b
		DB	11000000b
		DB	11111110b
		DB	00000000b

		DB	00101000b
		DB	00000000b
		DB	01111000b
		DB	11011000b
		DB	11111100b
		DB	11000000b
		DB	01111100b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000011b
		DB	00000110b
		DB	00001100b
		DB	00011000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11000000b
		DB	01100000b
		DB	00110000b
		DB	00011000b

		DB	00011000b
		DB	00110000b
		DB	01100000b
		DB	11000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00011000b
		DB	00001100b
		DB	00000110b
		DB	00000011b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00001100b
		DB	00000110b
		DB	11111111b
		DB	00000110b
		DB	00001100b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00110000b
		DB	01100000b
		DB	11111111b
		DB	01100000b
		DB	00110000b
		DB	00000000b
		DB	00000000b

		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	11111100b
		DB	01111000b
		DB	00110000b
		DB	00000000b

		DB	00000000b
		DB	00110000b
		DB	01111000b
		DB	11111100b
		DB	00110000b
		DB	00110000b
		DB	00110000b
		DB	00110000b

		DB	00110000b
		DB	00110000b
		DB	00000000b
		DB	11111100b
		DB	00000000b
		DB	00110000b
		DB	00110000b
		DB	00000000b

		DB	00110000b
		DB	00110000b
		DB	11111100b
		DB	00110000b
		DB	00110000b
		DB	00000000b
		DB	11111100b
		DB	00000000b

		DB	10001011b
		DB	11001011b
		DB	11101000b
		DB	10111000b
		DB	10011000b
		DB	10001000b
		DB	10001000b
		DB	00000000b

		DB	00000000b
		DB	11000011b
		DB	00111100b
		DB	01100110b
		DB	01100110b
		DB	00111100b
		DB	11000011b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00111100b
		DB	00111100b
		DB	00111100b
		DB	00111100b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11111111b

;-------------------------------------------------------------------
; Char table rotated left for 90 degrees counter-clockwise
CharTableL:
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	01111110b
		DB	10000001b
		DB	10101001b
		DB	10001101b
		DB	10001101b
		DB	10101001b
		DB	10000001b
		DB	01111110b

		DB	01111110b
		DB	11111111b
		DB	11010111b
		DB	11110011b
		DB	11110011b
		DB	11010111b
		DB	11111111b
		DB	01111110b

		DB	00000000b
		DB	01110000b
		DB	11111000b
		DB	11111100b
		DB	01111110b
		DB	11111100b
		DB	11111000b
		DB	01110000b

		DB	00000000b
		DB	00010000b
		DB	00111000b
		DB	01111100b
		DB	11111110b
		DB	01111100b
		DB	00111000b
		DB	00010000b

		DB	00000000b
		DB	00011100b
		DB	01011100b
		DB	11111001b
		DB	11111111b
		DB	11111001b
		DB	01011100b
		DB	00011100b

		DB	00000000b
		DB	00001000b
		DB	00011100b
		DB	00111101b
		DB	11111111b
		DB	00111101b
		DB	00011100b
		DB	00001000b

		DB	00000000b
		DB	00000000b
		DB	00011000b
		DB	00111100b
		DB	00111100b
		DB	00011000b
		DB	00000000b
		DB	00000000b

		DB	11111111b
		DB	11111111b
		DB	11100111b
		DB	11000011b
		DB	11000011b
		DB	11100111b
		DB	11111111b
		DB	11111111b

		DB	00000000b
		DB	00111100b
		DB	01100110b
		DB	01000010b
		DB	01000010b
		DB	01100110b
		DB	00111100b
		DB	00000000b

		DB	11111111b
		DB	11000011b
		DB	10011001b
		DB	10111101b
		DB	10111101b
		DB	10011001b
		DB	11000011b
		DB	11111111b

		DB	11110000b
		DB	11100000b
		DB	11111110b
		DB	10111111b
		DB	00010001b
		DB	00010001b
		DB	00011111b
		DB	00001110b

		DB	00000000b
		DB	01110010b
		DB	11111010b
		DB	10001111b
		DB	10001111b
		DB	11111010b
		DB	01110010b
		DB	00000000b

		DB	11100000b
		DB	11100000b
		DB	10100000b
		DB	10100000b
		DB	11111110b
		DB	11111111b
		DB	00000111b
		DB	00000011b

		DB	11111100b
		DB	11111110b
		DB	10100110b
		DB	10100000b
		DB	10100000b
		DB	11111110b
		DB	11111111b
		DB	00000011b

		DB	01011010b
		DB	01011010b
		DB	00111100b
		DB	11100111b
		DB	11100111b
		DB	00111100b
		DB	01011010b
		DB	01011010b

		DB	00000000b
		DB	00010000b
		DB	00010000b
		DB	00111000b
		DB	00111000b
		DB	01111100b
		DB	01111100b
		DB	11111110b

		DB	00000000b
		DB	11111110b
		DB	01111100b
		DB	01111100b
		DB	00111000b
		DB	00111000b
		DB	00010000b
		DB	00010000b

		DB	00000000b
		DB	00100100b
		DB	01100110b
		DB	11111111b
		DB	11111111b
		DB	01100110b
		DB	00100100b
		DB	00000000b

		DB	00000000b
		DB	11111010b
		DB	11111010b
		DB	00000000b
		DB	00000000b
		DB	11111010b
		DB	11111010b
		DB	00000000b

		DB	11111110b
		DB	11111110b
		DB	10000000b
		DB	11111110b
		DB	11111110b
		DB	10010000b
		DB	11110000b
		DB	01100000b

		DB	01000000b
		DB	11000000b
		DB	10011010b
		DB	10111111b
		DB	10100101b
		DB	11111101b
		DB	01011011b
		DB	00000010b

		DB	00000000b
		DB	00001110b
		DB	00001110b
		DB	00001110b
		DB	00001110b
		DB	00001110b
		DB	00001110b
		DB	00000000b

		DB	00000001b
		DB	00101001b
		DB	01101101b
		DB	11111111b
		DB	11111111b
		DB	01101101b
		DB	00101001b
		DB	00000001b

		DB	00000010b
		DB	00100000b
		DB	01100000b
		DB	11111110b
		DB	11111110b
		DB	01100000b
		DB	00100000b
		DB	00000000b

		DB	00000000b
		DB	00001000b
		DB	00001100b
		DB	11111110b
		DB	11111110b
		DB	00001100b
		DB	00001000b
		DB	00000000b

		DB	00000000b
		DB	00010000b
		DB	00111000b
		DB	01111100b
		DB	01010100b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	00000000b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	01010100b
		DB	01111100b
		DB	00111000b
		DB	00010000b

		DB	00000000b
		DB	00000100b
		DB	00000100b
		DB	00000100b
		DB	00000100b
		DB	00000100b
		DB	00111100b
		DB	00111100b

		DB	00010000b
		DB	00111000b
		DB	01111100b
		DB	00010000b
		DB	00010000b
		DB	01111100b
		DB	00111000b
		DB	00010000b

		DB	00001100b
		DB	00011100b
		DB	00111100b
		DB	01111100b
		DB	01111100b
		DB	00111100b
		DB	00011100b
		DB	00001100b

		DB	01100000b
		DB	01110000b
		DB	01111000b
		DB	01111100b
		DB	01111100b
		DB	01111000b
		DB	01110000b
		DB	01100000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	01100000b
		DB	11111010b
		DB	11111010b
		DB	01100000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	11100000b
		DB	11100000b
		DB	00000000b
		DB	11100000b
		DB	11100000b
		DB	00000000b

		DB	00000000b
		DB	00101000b
		DB	11111110b
		DB	11111110b
		DB	00101000b
		DB	11111110b
		DB	11111110b
		DB	00101000b

		DB	00000000b
		DB	00000000b
		DB	01001000b
		DB	01011100b
		DB	11010110b
		DB	11010110b
		DB	01110100b
		DB	00100100b

		DB	00000000b
		DB	01000110b
		DB	01100110b
		DB	00110000b
		DB	00011000b
		DB	00001100b
		DB	01100110b
		DB	01100010b

		DB	00000000b
		DB	00010010b
		DB	01011110b
		DB	11101100b
		DB	10111010b
		DB	11110010b
		DB	01011110b
		DB	00001100b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11000000b
		DB	11100000b
		DB	00100000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	10000010b
		DB	11000110b
		DB	01111100b
		DB	00111000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00111000b
		DB	01111100b
		DB	11000110b
		DB	10000010b
		DB	00000000b

		DB	00010000b
		DB	01010100b
		DB	01111100b
		DB	00111000b
		DB	00111000b
		DB	01111100b
		DB	01010100b
		DB	00010000b

		DB	00000000b
		DB	00000000b
		DB	00010000b
		DB	00010000b
		DB	01111100b
		DB	01111100b
		DB	00010000b
		DB	00010000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000110b
		DB	00000111b
		DB	00000001b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000110b
		DB	00000110b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	10000000b
		DB	11000000b
		DB	01100000b
		DB	00110000b
		DB	00011000b
		DB	00001100b
		DB	00000110b

		DB	00000000b
		DB	01111100b
		DB	11111110b
		DB	10110010b
		DB	10011010b
		DB	10001110b
		DB	11111110b
		DB	01111100b

		DB	00000000b
		DB	00000000b
		DB	00000010b
		DB	00000010b
		DB	11111110b
		DB	11111110b
		DB	01000010b
		DB	00000010b

		DB	00000000b
		DB	00000000b
		DB	01100110b
		DB	11110110b
		DB	10010010b
		DB	10011010b
		DB	11001110b
		DB	01000110b

		DB	00000000b
		DB	00000000b
		DB	01101100b
		DB	11111110b
		DB	10010010b
		DB	10010010b
		DB	11000110b
		DB	01000100b

		DB	00000000b
		DB	00001010b
		DB	11111110b
		DB	11111110b
		DB	11001010b
		DB	01101000b
		DB	00111000b
		DB	00011000b

		DB	00000000b
		DB	00000000b
		DB	10011100b
		DB	10111110b
		DB	10100010b
		DB	10100010b
		DB	11100110b
		DB	11100100b

		DB	00000000b
		DB	00000000b
		DB	00001100b
		DB	10011110b
		DB	10010010b
		DB	11010010b
		DB	01111110b
		DB	00111100b

		DB	00000000b
		DB	00000000b
		DB	11100000b
		DB	11110000b
		DB	10011110b
		DB	10001110b
		DB	11000000b
		DB	11000000b

		DB	00000000b
		DB	00000000b
		DB	01101100b
		DB	11111110b
		DB	10010010b
		DB	10010010b
		DB	11111110b
		DB	01101100b

		DB	00000000b
		DB	00000000b
		DB	01111000b
		DB	11111100b
		DB	10010110b
		DB	10010010b
		DB	11110010b
		DB	01100000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	01100110b
		DB	01100110b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	01100110b
		DB	01100111b
		DB	00000001b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	10000010b
		DB	11000110b
		DB	01101100b
		DB	00111000b
		DB	00010000b

		DB	00000000b
		DB	00000000b
		DB	00100100b
		DB	00100100b
		DB	00100100b
		DB	00100100b
		DB	00100100b
		DB	00100100b

		DB	00000000b
		DB	00000000b
		DB	00010000b
		DB	00111000b
		DB	01101100b
		DB	11000110b
		DB	10000010b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	01100000b
		DB	11110000b
		DB	10011010b
		DB	10001010b
		DB	11000000b
		DB	01000000b

		DB	00000000b
		DB	01111000b
		DB	11111000b
		DB	10111010b
		DB	10111010b
		DB	10000010b
		DB	11111110b
		DB	01111100b

		DB	00000000b
		DB	00000000b
		DB	00111110b
		DB	01111110b
		DB	11001000b
		DB	11001000b
		DB	01111110b
		DB	00111110b

		DB	00000000b
		DB	01101100b
		DB	11111110b
		DB	10010010b
		DB	10010010b
		DB	11111110b
		DB	11111110b
		DB	10000010b

		DB	00000000b
		DB	01000100b
		DB	11000110b
		DB	10000010b
		DB	10000010b
		DB	11000110b
		DB	01111100b
		DB	00111000b

		DB	00000000b
		DB	00111000b
		DB	01111100b
		DB	11000110b
		DB	10000010b
		DB	11111110b
		DB	11111110b
		DB	10000010b

		DB	00000000b
		DB	11000110b
		DB	10000010b
		DB	10111010b
		DB	10010010b
		DB	11111110b
		DB	11111110b
		DB	10000010b

		DB	00000000b
		DB	11000000b
		DB	10000000b
		DB	10111000b
		DB	10010010b
		DB	11111110b
		DB	11111110b
		DB	10000010b

		DB	00000000b
		DB	01001110b
		DB	11001110b
		DB	10001010b
		DB	10000010b
		DB	11000110b
		DB	01111100b
		DB	00111000b

		DB	00000000b
		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	00010000b
		DB	00010000b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	10000010b
		DB	11111110b
		DB	11111110b
		DB	10000010b
		DB	00000000b

		DB	00000000b
		DB	10000000b
		DB	11111100b
		DB	11111110b
		DB	10000010b
		DB	00000010b
		DB	00001110b
		DB	00001100b

		DB	00000000b
		DB	11000110b
		DB	11101110b
		DB	00111000b
		DB	00010000b
		DB	11111110b
		DB	11111110b
		DB	10000010b

		DB	00000000b
		DB	00001110b
		DB	00000110b
		DB	00000010b
		DB	10000010b
		DB	11111110b
		DB	11111110b
		DB	10000010b

		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	01110000b
		DB	00111000b
		DB	01110000b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	00011000b
		DB	00110000b
		DB	01100000b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	00111000b
		DB	01111100b
		DB	11000110b
		DB	10000010b
		DB	11000110b
		DB	01111100b
		DB	00111000b

		DB	00000000b
		DB	01100000b
		DB	11110000b
		DB	10010000b
		DB	10010010b
		DB	11111110b
		DB	11111110b
		DB	10000010b

		DB	00000000b
		DB	00000000b
		DB	01111010b
		DB	11111110b
		DB	10001110b
		DB	10000100b
		DB	11111100b
		DB	01111000b

		DB	00000000b
		DB	01100110b
		DB	11111110b
		DB	10011000b
		DB	10010000b
		DB	11111110b
		DB	11111110b
		DB	10000010b

		DB	00000000b
		DB	00000000b
		DB	01000100b
		DB	11001110b
		DB	10011010b
		DB	10110010b
		DB	11100110b
		DB	01000100b

		DB	00000000b
		DB	00000000b
		DB	11000000b
		DB	10000010b
		DB	11111110b
		DB	11111110b
		DB	10000010b
		DB	11000000b

		DB	00000000b
		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	00000010b
		DB	00000010b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	00000000b
		DB	11111000b
		DB	11111100b
		DB	00000110b
		DB	00000110b
		DB	11111100b
		DB	11111000b

		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	00001100b
		DB	00011000b
		DB	00001100b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	11000010b
		DB	11100110b
		DB	00111100b
		DB	00011000b
		DB	00111100b
		DB	11100110b
		DB	11000010b

		DB	00000000b
		DB	00000000b
		DB	11100000b
		DB	11110010b
		DB	00011110b
		DB	00011110b
		DB	11110010b
		DB	11100000b

		DB	00000000b
		DB	11001110b
		DB	11100110b
		DB	10110010b
		DB	10011010b
		DB	10001110b
		DB	11000110b
		DB	11100010b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	10000010b
		DB	10000010b
		DB	11111110b
		DB	11111110b
		DB	00000000b

		DB	00000000b
		DB	00000110b
		DB	00001100b
		DB	00011000b
		DB	00110000b
		DB	01100000b
		DB	11000000b
		DB	10000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	10000010b
		DB	10000010b
		DB	00000000b

		DB	00000000b
		DB	00010000b
		DB	00110000b
		DB	01100000b
		DB	11000000b
		DB	01100000b
		DB	00110000b
		DB	00010000b

		DB	00000001b
		DB	00000001b
		DB	00000001b
		DB	00000001b
		DB	00000001b
		DB	00000001b
		DB	00000001b
		DB	00000001b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00100000b
		DB	11100000b
		DB	11000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000010b
		DB	00011110b
		DB	00111100b
		DB	00101010b
		DB	00101010b
		DB	00101110b
		DB	00000100b

		DB	00000000b
		DB	00001100b
		DB	00011110b
		DB	00010010b
		DB	00010010b
		DB	11111100b
		DB	11111110b
		DB	10000010b

		DB	00000000b
		DB	00000000b
		DB	00010100b
		DB	00110110b
		DB	00100010b
		DB	00100010b
		DB	00111110b
		DB	00011100b

		DB	00000000b
		DB	00000010b
		DB	11111110b
		DB	11111100b
		DB	10010010b
		DB	00010010b
		DB	00011110b
		DB	00001100b

		DB	00000000b
		DB	00000000b
		DB	00011000b
		DB	00111010b
		DB	00101010b
		DB	00101010b
		DB	00111110b
		DB	00011100b

		DB	00000000b
		DB	00000000b
		DB	01000000b
		DB	11000000b
		DB	10010010b
		DB	11111110b
		DB	01111110b
		DB	00010010b

		DB	00000000b
		DB	00100000b
		DB	00111110b
		DB	00011111b
		DB	00100101b
		DB	00100101b
		DB	00111101b
		DB	00011001b

		DB	00000000b
		DB	00011110b
		DB	00111110b
		DB	00100000b
		DB	00010000b
		DB	11111110b
		DB	11111110b
		DB	10000010b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000010b
		DB	10111110b
		DB	10111110b
		DB	00100010b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	10111110b
		DB	10111111b
		DB	00000001b
		DB	00000001b
		DB	00000111b
		DB	00000110b

		DB	00000000b
		DB	00100010b
		DB	00110110b
		DB	00011100b
		DB	00001000b
		DB	11111110b
		DB	11111110b
		DB	10000010b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000010b
		DB	11111110b
		DB	11111110b
		DB	10000010b
		DB	00000000b

		DB	00000000b
		DB	00011110b
		DB	00111110b
		DB	00111000b
		DB	00011100b
		DB	00011000b
		DB	00111110b
		DB	00111110b

		DB	00000000b
		DB	00000000b
		DB	00011110b
		DB	00111110b
		DB	00100000b
		DB	00100000b
		DB	00111110b
		DB	00111110b

		DB	00000000b
		DB	00000000b
		DB	00011100b
		DB	00111110b
		DB	00100010b
		DB	00100010b
		DB	00111110b
		DB	00011100b

		DB	00000000b
		DB	00011000b
		DB	00111100b
		DB	00100100b
		DB	00100101b
		DB	00011111b
		DB	00111111b
		DB	00100001b

		DB	00000000b
		DB	00100001b
		DB	00111111b
		DB	00011111b
		DB	00100101b
		DB	00100100b
		DB	00111100b
		DB	00011000b

		DB	00000000b
		DB	00011000b
		DB	00111000b
		DB	00100000b
		DB	00110010b
		DB	00011110b
		DB	00111110b
		DB	00100010b

		DB	00000000b
		DB	00000000b
		DB	00100100b
		DB	00101110b
		DB	00101010b
		DB	00101010b
		DB	00111010b
		DB	00010010b

		DB	00000000b
		DB	00000000b
		DB	00100100b
		DB	00100010b
		DB	11111110b
		DB	01111100b
		DB	00100000b
		DB	00000000b

		DB	00000000b
		DB	00000010b
		DB	00111110b
		DB	00111100b
		DB	00000010b
		DB	00000010b
		DB	00111110b
		DB	00111100b

		DB	00000000b
		DB	00000000b
		DB	00111000b
		DB	00111100b
		DB	00000110b
		DB	00000110b
		DB	00111100b
		DB	00111000b

		DB	00000000b
		DB	00111100b
		DB	00111110b
		DB	00001110b
		DB	00011100b
		DB	00001110b
		DB	00111110b
		DB	00111100b

		DB	00000000b
		DB	00100010b
		DB	00110110b
		DB	00011100b
		DB	00001000b
		DB	00011100b
		DB	00110110b
		DB	00100010b

		DB	00000000b
		DB	00000000b
		DB	00111110b
		DB	00111111b
		DB	00000101b
		DB	00000101b
		DB	00111101b
		DB	00111001b

		DB	00000000b
		DB	00000000b
		DB	00100110b
		DB	00110010b
		DB	00111010b
		DB	00101110b
		DB	00100110b
		DB	00110010b

		DB	00000000b
		DB	00000000b
		DB	10000010b
		DB	10000010b
		DB	11101110b
		DB	01111100b
		DB	00010000b
		DB	00010000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11101110b
		DB	11101110b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00010000b
		DB	00010000b
		DB	01111100b
		DB	11101110b
		DB	10000010b
		DB	10000010b

		DB	00000000b
		DB	10000000b
		DB	11000000b
		DB	01000000b
		DB	11000000b
		DB	10000000b
		DB	11000000b
		DB	01000000b

		DB	00000000b
		DB	00001110b
		DB	00011110b
		DB	00110010b
		DB	01100010b
		DB	00110010b
		DB	00011110b
		DB	00001110b

		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	11001000b
		DB	01101000b
		DB	00111000b
		DB	00011110b
		DB	00001110b

		DB	00000000b
		DB	00001100b
		DB	10011110b
		DB	10010010b
		DB	10010010b
		DB	10010010b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	00001100b
		DB	01111110b
		DB	11110010b
		DB	10010010b
		DB	10010010b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	00000000b
		DB	10000000b
		DB	10000000b
		DB	10000000b
		DB	10000000b
		DB	11111110b
		DB	11111110b

		DB	00000011b
		DB	11111111b
		DB	11111110b
		DB	10000010b
		DB	10000010b
		DB	11111110b
		DB	11111111b
		DB	00000011b

		DB	00000000b
		DB	00000010b
		DB	10000010b
		DB	10010010b
		DB	10010010b
		DB	10010010b
		DB	11111110b
		DB	11111110b

		DB	11000110b
		DB	11101110b
		DB	00101000b
		DB	11111110b
		DB	11111110b
		DB	00101000b
		DB	11101110b
		DB	11000110b

		DB	00000000b
		DB	01101100b
		DB	11111110b
		DB	10010010b
		DB	10010010b
		DB	11010010b
		DB	01000110b
		DB	00000100b

		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	00110000b
		DB	00011000b
		DB	00001100b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	00110000b
		DB	10011000b
		DB	00001100b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	10000110b
		DB	11001110b
		DB	01111000b
		DB	00110000b
		DB	00010000b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	01100000b
		DB	00110000b
		DB	00011000b
		DB	00001110b
		DB	00000110b

		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	01100000b
		DB	00110000b
		DB	01100000b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	01111100b
		DB	11111110b
		DB	10000010b
		DB	10000010b
		DB	10000010b
		DB	11111110b
		DB	01111100b

		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	10000000b
		DB	10000000b
		DB	10000000b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	01100000b
		DB	11110000b
		DB	10010000b
		DB	10010000b
		DB	10010000b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	01000100b
		DB	11000110b
		DB	10000010b
		DB	10000010b
		DB	10000010b
		DB	11111110b
		DB	01111100b

		DB	00000000b
		DB	00000000b
		DB	10000000b
		DB	10000000b
		DB	11111110b
		DB	11111110b
		DB	10000000b
		DB	10000000b

		DB	00000000b
		DB	11111100b
		DB	11111110b
		DB	00010010b
		DB	00010010b
		DB	00010010b
		DB	11110110b
		DB	11100100b

		DB	00111000b
		DB	01111100b
		DB	01000100b
		DB	11111110b
		DB	11111110b
		DB	01000100b
		DB	01111100b
		DB	00111000b

		DB	10000010b
		DB	11000110b
		DB	01101100b
		DB	00111000b
		DB	00111000b
		DB	01101100b
		DB	11000110b
		DB	10000010b

		DB	00000000b
		DB	00000011b
		DB	11111111b
		DB	11111110b
		DB	00000010b
		DB	00000010b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	11110000b
		DB	11100000b

		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	00000010b
		DB	11111110b
		DB	00000010b
		DB	11111110b
		DB	11111110b

		DB	00000011b
		DB	11111111b
		DB	11111110b
		DB	00000010b
		DB	11111110b
		DB	00000010b
		DB	11111110b
		DB	11111110b

		DB	00001100b
		DB	00011110b
		DB	00010010b
		DB	00010010b
		DB	11111110b
		DB	11111110b
		DB	10000000b
		DB	10000000b

		DB	00000000b
		DB	11111110b
		DB	00000000b
		DB	00001100b
		DB	00011110b
		DB	00010010b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	00001100b
		DB	00011110b
		DB	00010010b
		DB	00010010b
		DB	00010010b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	01111100b
		DB	11111110b
		DB	10010010b
		DB	10010010b
		DB	10000010b
		DB	11000110b
		DB	01000100b

		DB	01111100b
		DB	11111110b
		DB	10000010b
		DB	11111110b
		DB	01111100b
		DB	00010000b
		DB	11111110b
		DB	11111110b

		DB	00000000b
		DB	11111110b
		DB	11111110b
		DB	10010000b
		DB	10011000b
		DB	10011100b
		DB	11110110b
		DB	01100010b

		DB	00000000b
		DB	00000010b
		DB	00011110b
		DB	00111110b
		DB	00101010b
		DB	00101010b
		DB	00101110b
		DB	00000100b

		DB	00000000b
		DB	00000000b
		DB	10001100b
		DB	01011110b
		DB	01010010b
		DB	01010010b
		DB	01111110b
		DB	00111100b

		DB	00000000b
		DB	00000100b
		DB	00010110b
		DB	00111010b
		DB	00101010b
		DB	00101010b
		DB	00111110b
		DB	00111110b

		DB	00000000b
		DB	00000000b
		DB	00100000b
		DB	00100000b
		DB	00100000b
		DB	00100000b
		DB	00111110b
		DB	00111110b

		DB	00000011b
		DB	00111111b
		DB	00111110b
		DB	00100010b
		DB	00100010b
		DB	00111110b
		DB	00111111b
		DB	00000011b

		DB	00000000b
		DB	00000000b
		DB	00011010b
		DB	00111010b
		DB	00101010b
		DB	00101010b
		DB	00111110b
		DB	00011100b

		DB	00100010b
		DB	00110110b
		DB	00010100b
		DB	00111110b
		DB	00111110b
		DB	00010100b
		DB	00110110b
		DB	00100010b

		DB	00000000b
		DB	00000000b
		DB	00010100b
		DB	00111110b
		DB	00101010b
		DB	00100010b
		DB	00110110b
		DB	00010100b

		DB	00000000b
		DB	00000000b
		DB	00111110b
		DB	00111110b
		DB	00001000b
		DB	00000100b
		DB	00111110b
		DB	00111110b

		DB	00000000b
		DB	00000000b
		DB	00111110b
		DB	00111110b
		DB	10001000b
		DB	10000100b
		DB	00111110b
		DB	00111110b

		DB	00000000b
		DB	00000000b
		DB	00100110b
		DB	00110110b
		DB	00011000b
		DB	00001000b
		DB	00111110b
		DB	00111110b

		DB	00000000b
		DB	00111110b
		DB	00111110b
		DB	00110000b
		DB	00011000b
		DB	00001100b
		DB	00000110b
		DB	00000010b

		DB	00000000b
		DB	00111110b
		DB	00111110b
		DB	00010000b
		DB	00001000b
		DB	00010000b
		DB	00111110b
		DB	00111110b

		DB	00000000b
		DB	00000000b
		DB	00111110b
		DB	00111110b
		DB	00001000b
		DB	00001000b
		DB	00111110b
		DB	00111110b

		DB	00000000b
		DB	00000000b
		DB	00011100b
		DB	00111110b
		DB	00100010b
		DB	00100010b
		DB	00111110b
		DB	00011100b

		DB	00000000b
		DB	00000000b
		DB	00111110b
		DB	00111110b
		DB	00100000b
		DB	00100000b
		DB	00111110b
		DB	00111110b

		DB	00000000b
		DB	10101010b
		DB	00000000b
		DB	01010101b
		DB	00000000b
		DB	10101010b
		DB	00000000b
		DB	01010101b

		DB	10101010b
		DB	01010101b
		DB	10101010b
		DB	01010101b
		DB	10101010b
		DB	01010101b
		DB	10101010b
		DB	01010101b

		DB	11101110b
		DB	11111111b
		DB	01010101b
		DB	10111011b
		DB	11101110b
		DB	01010101b
		DB	11111111b
		DB	10111011b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11111111b
		DB	00001000b
		DB	00001000b
		DB	00001000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11111111b
		DB	00101000b
		DB	00101000b
		DB	00101000b

		DB	00000000b
		DB	00000000b
		DB	11111111b
		DB	00000000b
		DB	11111111b
		DB	00001000b
		DB	00001000b
		DB	00001000b

		DB	00000000b
		DB	00000000b
		DB	00001111b
		DB	00001000b
		DB	00001111b
		DB	00001000b
		DB	00001000b
		DB	00001000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00111111b
		DB	00101000b
		DB	00101000b
		DB	00101000b

		DB	00000000b
		DB	00000000b
		DB	11111111b
		DB	00000000b
		DB	11101111b
		DB	00101000b
		DB	00101000b
		DB	00101000b

		DB	00000000b
		DB	00000000b
		DB	11111111b
		DB	00000000b
		DB	11111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00111111b
		DB	00100000b
		DB	00101111b
		DB	00101000b
		DB	00101000b
		DB	00101000b

		DB	00000000b
		DB	00000000b
		DB	11111000b
		DB	00001000b
		DB	11101000b
		DB	00101000b
		DB	00101000b
		DB	00101000b

		DB	00000000b
		DB	00000000b
		DB	11111000b
		DB	00001000b
		DB	11111000b
		DB	00001000b
		DB	00001000b
		DB	00001000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11111000b
		DB	00101000b
		DB	00101000b
		DB	00101000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00001111b
		DB	00001000b
		DB	00001000b
		DB	00001000b

		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	11111000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	11111000b
		DB	00001000b
		DB	00001000b
		DB	00001000b

		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	00001111b
		DB	00001000b
		DB	00001000b
		DB	00001000b

		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	11111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	00001000b

		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	11111111b
		DB	00001000b
		DB	00001000b
		DB	00001000b

		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	11111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00001000b
		DB	00001000b
		DB	11111111b
		DB	00000000b
		DB	11111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00101000b
		DB	00101000b
		DB	11101000b
		DB	00001000b
		DB	11111000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00101000b
		DB	00101000b
		DB	00101111b
		DB	00100000b
		DB	00111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00101000b
		DB	00101000b
		DB	11101000b
		DB	00001000b
		DB	11101000b
		DB	00101000b
		DB	00101000b
		DB	00101000b

		DB	00101000b
		DB	00101000b
		DB	00101111b
		DB	00100000b
		DB	00101111b
		DB	00101000b
		DB	00101000b
		DB	00101000b

		DB	00101000b
		DB	00101000b
		DB	11101111b
		DB	00000000b
		DB	11111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	00101000b

		DB	00101000b
		DB	00101000b
		DB	11101111b
		DB	00000000b
		DB	11101111b
		DB	00101000b
		DB	00101000b
		DB	00101000b

		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	11101000b
		DB	00101000b
		DB	00101000b
		DB	00101000b

		DB	00001000b
		DB	00001000b
		DB	11111000b
		DB	00001000b
		DB	11111000b
		DB	00001000b
		DB	00001000b
		DB	00001000b

		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	00101111b
		DB	00101000b
		DB	00101000b
		DB	00101000b

		DB	00001000b
		DB	00001000b
		DB	00001111b
		DB	00001000b
		DB	00001111b
		DB	00001000b
		DB	00001000b
		DB	00001000b

		DB	00001000b
		DB	00001000b
		DB	11111000b
		DB	00001000b
		DB	11111000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	11111000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	00111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00001000b
		DB	00001000b
		DB	00001111b
		DB	00001000b
		DB	00001111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00001000b
		DB	00001000b
		DB	11111111b
		DB	00001000b
		DB	11111111b
		DB	00001000b
		DB	00001000b
		DB	00001000b

		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	00101000b
		DB	11111111b
		DB	00101000b
		DB	00101000b
		DB	00101000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11111000b
		DB	00001000b
		DB	00001000b
		DB	00001000b

		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	00001000b
		DB	00001111b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	11111111b

		DB	00001111b
		DB	00001111b
		DB	00001111b
		DB	00001111b
		DB	00001111b
		DB	00001111b
		DB	00001111b
		DB	00001111b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	11111111b

		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	11111111b
		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	11110000b
		DB	11110000b
		DB	11110000b
		DB	11110000b
		DB	11110000b
		DB	11110000b
		DB	11110000b
		DB	11110000b

		DB	00000000b
		DB	00000000b
		DB	00011000b
		DB	00111100b
		DB	00100100b
		DB	00100100b
		DB	00111111b
		DB	00111111b

		DB	00000000b
		DB	00000000b
		DB	00010100b
		DB	00110110b
		DB	00100010b
		DB	00100010b
		DB	00111110b
		DB	00011100b

		DB	00000000b
		DB	00000000b
		DB	00100000b
		DB	00100000b
		DB	00111110b
		DB	00111110b
		DB	00100000b
		DB	00100000b

		DB	00000000b
		DB	00000000b
		DB	00111110b
		DB	00111111b
		DB	00001001b
		DB	00001001b
		DB	00111011b
		DB	00110010b

		DB	00011000b
		DB	00111100b
		DB	00100100b
		DB	01111111b
		DB	01111111b
		DB	00100100b
		DB	00111100b
		DB	00011000b

		DB	00000000b
		DB	00100010b
		DB	00110110b
		DB	00011100b
		DB	00001000b
		DB	00011100b
		DB	00110110b
		DB	00100010b

		DB	00000000b
		DB	00000011b
		DB	00111111b
		DB	00111110b
		DB	00000010b
		DB	00000010b
		DB	00111110b
		DB	00111110b

		DB	00000000b
		DB	00000000b
		DB	00111110b
		DB	00111110b
		DB	00001000b
		DB	00001000b
		DB	00111000b
		DB	00110000b

		DB	00000000b
		DB	00111110b
		DB	00111110b
		DB	00000010b
		DB	00111110b
		DB	00000010b
		DB	00111110b
		DB	00111110b

		DB	00000011b
		DB	00111111b
		DB	00111110b
		DB	00000010b
		DB	00111110b
		DB	00000010b
		DB	00111110b
		DB	00111110b

		DB	00000100b
		DB	00001110b
		DB	00001010b
		DB	00001010b
		DB	00111110b
		DB	00111110b
		DB	00100000b
		DB	00100000b

		DB	00000000b
		DB	00111110b
		DB	00000000b
		DB	00000100b
		DB	00001110b
		DB	00001010b
		DB	00111110b
		DB	00111110b

		DB	00000000b
		DB	00000000b
		DB	00000100b
		DB	00001110b
		DB	00001010b
		DB	00001010b
		DB	00111110b
		DB	00111110b

		DB	00000000b
		DB	00011100b
		DB	00111110b
		DB	00101010b
		DB	00101010b
		DB	00100010b
		DB	00110110b
		DB	00010100b

		DB	00011100b
		DB	00111110b
		DB	00100010b
		DB	00111110b
		DB	00011100b
		DB	00001000b
		DB	00111110b
		DB	00111110b

		DB	00000000b
		DB	00000000b
		DB	00111110b
		DB	00111110b
		DB	00101000b
		DB	00101100b
		DB	00111110b
		DB	00010010b

		DB	00000000b
		DB	00000010b
		DB	01000010b
		DB	01000010b
		DB	11010010b
		DB	01010010b
		DB	11111110b
		DB	01111110b

		DB	00000000b
		DB	00000000b
		DB	00001010b
		DB	10111010b
		DB	00111010b
		DB	10101010b
		DB	00111110b
		DB	00011100b

		DB	00001000b
		DB	00001100b
		DB	00000110b
		DB	00000011b
		DB	00000001b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	00000001b
		DB	00000011b
		DB	00000110b
		DB	00001100b
		DB	00001000b

		DB	00000000b
		DB	00000000b
		DB	00000000b
		DB	10000000b
		DB	11000000b
		DB	01100000b
		DB	00110000b
		DB	00010000b

		DB	00010000b
		DB	00110000b
		DB	01100000b
		DB	11000000b
		DB	10000000b
		DB	00000000b
		DB	00000000b
		DB	00000000b

		DB	00010000b
		DB	00111000b
		DB	01111100b
		DB	01010100b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b

		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	00010000b
		DB	01010100b
		DB	01111100b
		DB	00111000b
		DB	00010000b

		DB	00000000b
		DB	00000000b
		DB	00001000b
		DB	00001100b
		DB	11111110b
		DB	11111110b
		DB	00001100b
		DB	00001000b

		DB	00000000b
		DB	00000000b
		DB	00010000b
		DB	00110000b
		DB	01111111b
		DB	01111111b
		DB	00110000b
		DB	00010000b

		DB	00000000b
		DB	00000000b
		DB	00010000b
		DB	00010000b
		DB	11010110b
		DB	11010110b
		DB	00010000b
		DB	00010000b

		DB	00000000b
		DB	00000000b
		DB	00100010b
		DB	00100010b
		DB	11111010b
		DB	11111010b
		DB	00100010b
		DB	00100010b

		DB	11000000b
		DB	11000000b
		DB	00000000b
		DB	11111110b
		DB	00011000b
		DB	00110000b
		DB	01100000b
		DB	11111110b

		DB	01000010b
		DB	01011010b
		DB	00111100b
		DB	00100100b
		DB	00100100b
		DB	00111100b
		DB	01011010b
		DB	01000010b

		DB	00000000b
		DB	00000000b
		DB	00111100b
		DB	00111100b
		DB	00111100b
		DB	00111100b
		DB	00000000b
		DB	00000000b

		DB	00000001b
		DB	00000001b
		DB	00000001b
		DB	00000001b
		DB	00000001b
		DB	00000001b
		DB	00000001b
		DB	00000001b




Message1:
;		DB	1,2,3,4,5,6,7,8,10,11,12,13,14,15,16,17,18,19,20
;		DB	'0123456789',0
		DB	' '
;		DB	'    DO DESIGN Company '
		DB	'      GLOTUR Computers  * Технический центр * '
		DB	'  COMPAQ  IBM  Digital  Acer  LG  Samsung'
		DB	'  Panasonic          '
		DB	'Часы работы: 10:00..18:30 понедельник - пятница '
		DB	'     '
		DB	0
;Message1:

Message2:
Message1Length	EQU	(Message2-Message1-1)*8	; in bits


		END

