;-------------------------------------------------------------------
;- LED Panel Controller
;- Date: 12-July-1999 Rev A.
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
ScreenSizeX		EQU	48	; 0..47		; other values not supported
ScreenSizeY		EQU	16	; 0..15

; Virtual screen (bitmap placed in RAM) characteristics
VirtualScreenSizeX	EQU	256*8		; in pixels
VirtualScreenSizeY	EQU	ScreenSizeY	; in pixels

;RamSize		EQU	256 ; 32768	; Data area to be copied
VideoRAMbeginAddr	EQU	00000
VideoRAMsize		EQU	(ScreenSizeX/8+1)*ScreenSizeY	;(in bytes)
VirtualScreenBeginAddr	EQU	VideoRamBeginAddr+VideoRamSize
;(in bytes)
VirtualScreenSize	EQU	(VirtualScreenSizeX/8+1)*VirtualScreenSizeY
MessageRamAddr		EQU	7000h	; for 'running string'

Timeout1G		EQU	0
Timeout1H		EQU	0
Timeout1L		EQU	30

CR			EQU	0Dh
LF			EQU	0Ah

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
CurrentCharPositionH	EQU	71h
CurrentCharPositionL	EQU	72h
CharWidth		EQU	73h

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

; JMP TestAllLEDS

		MOV	A,#_Init
		CALL	SetState
;###################################################################
Main:
		CALL 	Branch
		JMP	Main
;###################################################################

TestAllLEDs:
	MOV	DPTR,#RgA0
	MOV	A,#0ffh
	MOVX	@DPTR,A

	MOV	DPTR,#RgA1
	MOVX	@DPTR,A

	MOV	DPTR,#RgA2
	MOVX	@DPTR,A

	MOV	DPTR,#RgA3
	MOVX	@DPTR,A

	MOV	DPTR,#RgA4
	MOVX	@DPTR,A


	MOV	DPTR,#RgA5
	MOVX	@DPTR,A

TestAllLEDs1:

		MOV	DPTR,#SelectReg
		MOV	A,#00h
		MOVX	@DPTR,A
		MOV	A,#01h
		MOVX	@DPTR,A
		MOV	A,#02h
		MOVX	@DPTR,A
		MOV	A,#03h
		MOVX	@DPTR,A
		MOV	A,#04h
		MOVX	@DPTR,A
		MOV	A,#05h
		MOVX	@DPTR,A
		MOV	A,#06h
		MOVX	@DPTR,A
		MOV	A,#07h
		MOVX	@DPTR,A
		MOV	A,#08h
		MOVX	@DPTR,A
		MOV	A,#09h
		MOVX	@DPTR,A
		MOV	A,#0Ah
		MOVX	@DPTR,A
		MOV	A,#0Bh
		MOVX	@DPTR,A
		MOV	A,#0Ch
		MOVX	@DPTR,A
		MOV	A,#0Dh
		MOVX	@DPTR,A
		MOV	A,#0Eh
		MOVX	@DPTR,A
		MOV	A,#0Fh
		MOVX	@DPTR,A

		JMP	TestAllLEDs1

; $$$$$$$$$$$ TEST $$$$$$$$$$$$
Test:
	MOV	DPTR,#RgA0
	MOV	A,#55h
	MOVX	@DPTR,A

	MOV	DPTR,#SelectReg
	MOV	A,#00h
	MOVX	@DPTR,A

	MOV	DPTR,#RgB0
	MOV	A,#0AAh
	MOVX	@DPTR,A

	MOV	DPTR,#SelectReg
	MOV	A,#11h
	MOVX	@DPTR,A

 jmp Test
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
_TurnOffCode	EQU	21h	; for SelectReg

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
		ADD	A,#ScreenSizeY	;+1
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

;----
		MOV	DPH,KeepDPH
		MOV	DPL,KeepDPL

		MOV	A,DPL		; select next VideoRAM address
		ADD	A,#ScreenSizeY	;+1
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A

		MOV	KeepDPH,DPH
		MOV	KeepDPL,DPL
		MOVX	A,@DPTR
		MOV	DPTR,#RgA4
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

;		MOV	KeepDPH,DPH
;		MOV	KeepDPL,DPL
		MOVX	A,@DPTR
		MOV	DPTR,#RgA5
		MOVX	@DPTR,A
;----
; sel row 0
		MOV	DPTR,#SelectReg		; turn on row 0
		MOV	A,#00h
		ADD	A,UpdateScreenCounter
		MOVX	@DPTR,A

		INC	UpdateScreenCounter
		MOV	A,UpdateScreenCounter
		CLR	C
		SUBB	A,#ScreenSizeY	;+1
; extra row to avoid blinking of the last row
		JC	DoUpdateScreen3
	MOV	UpdateScreenCounter,#0
		JMP	DoUpdateScreenRet
DoUpdateScreen3:

; prepare registers for second row
		MOV	DPTR,#VideoRAMbeginAddr
		MOV	A,DPL		; select next VideoRAM address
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
		ADD	A,#ScreenSizeY	;+1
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
;----
		MOV	DPH,KeepDPH
		MOV	DPL,KeepDPL

		MOV	A,DPL		; select next VideoRAM address
		ADD	A,#ScreenSizeY	;+1
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A

		MOV	KeepDPH,DPH
		MOV	KeepDPL,DPL
		MOVX	A,@DPTR
		MOV	DPTR,#RgB4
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
		MOV	DPTR,#RgB5
		MOVX	@DPTR,A
;----
		MOV	DPH,KeepDPH
		MOV	DPL,KeepDPL
		INC	DPTR
		MOV	KeepDPH,DPH
		MOV	KeepDPL,DPL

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
		SUBB	A,#ScreenSizeY		;+1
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

		INC	DPTR		; clear the next byte - end of string
		MOV	A,#0
		MOVX	@DPTR,A
		CALL	DEC_DPTR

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
		INC	BorderOnCounter
		MOV	A,BorderOnCounter
		ANL	A,#10H
		SUBB	A,#10h
		JNZ	SfxSkip
		CALL	Border1_On  ; only upper and lower lines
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
		ORL	A,#80H
		MOVX	@DPTR,A
		DJNZ	R2,Border_OnL2

		MOV	A,0FFh
		MOVX	@DPTR,A
		INC	DPTR
; middle side
		MOV	R3,#4		; VRAM width in bytes -2
Border_OnM1:	
		MOV	A,0FFh
		MOVX	@DPTR,A

		MOV	R2,#ScreenSizeY-1		; counter
Border_OnM2:
		INC	DPTR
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
		ORL	A,#01H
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
;		INC	DPTR
;		DJNZ	R2,Border1_OnL2
	MOV	A,DPL
	ADD	A,R2
	MOV	DPL,A
	MOV	A,#0
	ADDC	A,DPH
	MOV	DPH,A

		MOV	A,0FFh
		MOVX	@DPTR,A
		INC	DPTR
; middle side
		MOV	R3,#4		; VRAM width in bytes -2
Border1_OnM1:	
		MOV	A,0FFh
		MOVX	@DPTR,A

		MOV	R2,#ScreenSizeY-1		; counter
Border1_OnM2:
;		INC	DPTR
;		DJNZ	R2,Border1_OnM2
	MOV	A,DPL
	ADD	A,R2
	MOV	DPL,A
	MOV	A,#0
	ADDC	A,DPH
	MOV	DPH,A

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
		DJNZ	R2,Border1_OnR2

		MOV	A,0FFh
		MOVX	@DPTR,A

		RET

;-------------------------------------------------------------------
SetCurrentCharPosition:
		MOV	CurrentCharPositionH,DPH
		MOV	CurrentCharPositionL,DPL
		RET
;-------------------------------------------------------------------
GetCurrentCharPosition:
		MOV	DPH,CurrentCharPositionH
		MOV	DPL,CurrentCharPositionL
		RET

;-------------------------------------------------------------------
SetMessageBitmap:
		MOV	DPTR,#0
		CALL	SetCurrentCharPosition

	MOV	DPTR,#Message1
;		CALL	ReverseString
	
	CALL	CopyString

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

; Go to VRAM address calculated as (CurrentCharPosition/8)*VirtualScreenSizeY

SetMessageBitmap0:
		CALL	GetCurrentCharPosition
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
;Multiply by VurtualScreenSizeY=16
		CLR	C		;*2
		MOV	A,DPL
		RLC	A
		MOV	DPL,A
		MOV	A,DPH
		RLC	A
		MOV	DPH,A
		CLR	C		;*4
		MOV	A,DPL
		RLC	A
		MOV	DPL,A
		MOV	A,DPH
		RLC	A
		MOV	DPH,A
		CLR	C		;*8
		MOV	A,DPL
		RLC	A
		MOV	DPL,A
		MOV	A,DPH
		RLC	A
		MOV	DPH,A
		CLR	C		;*16
		MOV	A,DPL
		RLC	A
		MOV	DPL,A
		MOV	A,DPH
		RLC	A
		MOV	DPH,A


; Now we have relative address in VRAM
; MOV	dptr,#32
		MOV	A,DPL
		ADD	A,#LOW	VirtualScreenBeginAddr
		MOV	DPL,A
		MOV	A,DPH
		ADDC	A,#HIGH	VirtualScreenBeginAddr
		MOV	DPH,A
; Now we have absolute address in VirtualScreen
		MOV	KeepVideoDPH,DPH
		MOV	KeepVideoDPL,DPL

; This is OK
		MOV	DPTR,#CharTable16x16	;+32+1
; char code multiply by (32+1)
		MOV	A,TempA		; code of char
		RR	A
		RR	A
		RR	A
		ANL	A,#01Fh
		MOV	B,A

		MOV	A,TempA		; code of char
		RR	A
		RR	A
		RR	A
		ANL	A,#0E0h
		ADD	A,DPL
		MOV	DPL,A

		MOV	A,B
		ADDC	A,DPH
		MOV	DPH,A

		CLR	C
		MOV	A,TempA		; add code of char
		ADD	A,DPL
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A
; now we have bitmap address of required character in char table (16x16)
		MOV	KeepDPH,DPH	; character table address
		MOV	KeepDPL,DPL
; Ok - checked

		MOV	A,DPL
		ADD	A,#ScreenSizeY*2+1
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A
		MOVX	A,@DPTR
 mov	A,#16
		MOV	CharWidth,A

; go to next CurrentCharPosition
		CALL	GetCurrentCharPosition
		MOV	A,DPL
		ADD	A,CharWidth
		MOV	DPL,A
		MOV	A,#0
		ADDC	A,DPH
		MOV	DPH,A
		CALL	SetCurrentCharPosition

		MOV	R2,#0	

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
		SUBB	A,#ScreenSizeY*2		; byte counter
		JNC	SetMessageBitmap2
		MOV	KeepDPH,DPH	; character table address
		MOV	KeepDPL,DPL
		JMP	SetMessageBitmap1a	; continue w/current char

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
SetScreen:	; ok for testing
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

; multiply this value to 16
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

		CLR	C		; *2
		MOV	A,DPL
		RLC	A
		MOV	DPL,A
		MOV	A,DPH
		RLC	A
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
		RLC	A
		MOV	A,B
		RLC	A
		MOV	R1,A
		JMP	SetScreen1a
SetScreen0b:
		MOV	A,R3
		CLR	C
		SUBB	A,#2
		JNZ	SetScreen0c

		MOV	A,R4
		RLC	A
		MOV	R4,A
		MOV	A,B
		RLC	A
		MOV	B,A
;
		MOV	A,R4
		RLC	A
		MOV	A,B
		RLC	A

		MOV	R1,A
		JMP	SetScreen1a
SetScreen0c:
		MOV	A,R3
		CLR	C
		SUBB	A,#3
		JNZ	SetScreen0d

		MOV	A,R4
		RLC	A
		MOV	R4,A
		MOV	A,B
		RLC	A
		MOV	B,A
;
		MOV	A,R4
		RLC	A
		MOV	R4,A
		MOV	A,B
		RLC	A
		MOV	B,A
;
		MOV	A,R4
		RLC	A
		MOV	A,B
		RLC	A

		MOV	R1,A
		JMP	SetScreen1a
SetScreen0d:
		MOV	A,R3
		CLR	C
		SUBB	A,#4
		JNZ	SetScreen0e

		MOV	A,B
		SWAP	A
		ANL	A,#0F0h
		MOV	B,A
		MOV	A,R4
		SWAP	A
		ANL	A,#00Fh
		ORL	A,B
		MOV	R1,A
		JMP	SetScreen1a
SetScreen0e:
		MOV	A,R3
		CLR	C
		SUBB	A,#5
		JNZ	SetScreen0f

		MOV	A,B
		RRC	A
		MOV	B,A
		MOV	A,R4
		RRC	A
		MOV	R4,A
;
		MOV	A,B
		RRC	A
		MOV	B,A
		MOV	A,R4
		RRC	A
		MOV	R4,A
;
		MOV	A,B
		RRC	A
		MOV	B,A
		MOV	A,R4
		RRC	A

		MOV	R1,A
		JMP	SetScreen1a
SetScreen0f:
		MOV	A,R3
		CLR	C
		SUBB	A,#6
		JNZ	SetScreen0g

		MOV	A,B
		RRC	A
		MOV	B,A
		MOV	A,R4
		RRC	A
		MOV	R4,A
;
		MOV	A,B
		RRC	A
		MOV	B,A
		MOV	A,R4
		RRC	A

		MOV	R1,A
		JMP	SetScreen1a
SetScreen0g:
		MOV	A,R3
		CLR	C
		SUBB	A,#7
		JNZ	SetScreen0h

		MOV	A,B
		RRC	A
		MOV	A,R4
		RRC	A
		MOV	R1,A
		JMP	SetScreen1a
SetScreen0h:
SetScreen1a:
; result byte is in R1

		MOV	DPTR,#VideoRAMbeginAddr
		MOV	A,DPL
		ADD	A,R2
		MOV	DPL,A
		MOV	A,R5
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
      	JNZ	SetScreen2ab0

		MOV	A,R2
		CLR	C
		SUBB	A,#LOW VideoRAMsize
	      	JNZ	SetScreen2ab0
		JMP	SetScreen2
SetScreen2ab0:
	      	JNC	SetScreen2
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
NumberOfStates		EQU	2

Init:
		MOV	DPTR,#Message1
		CALL	SetMessageBitmap
		MOV	DPTR,#0
		CALL	SetRealScreenPosition

; mov DPTR,#VirtualScreenBeginAddr
; mov A,#55h
; movx @DPTR,A
; inc dptr
; mov A,#0aah
; movx @DPTR,A
; inc dptr
; mov A,#55h
; movx @DPTR,A
; inc dptr
; mov A,#0aah
; movx @DPTR,A
	        CALL	SetScreen

		CALL	ClearElapsedTime
		CALL	SetTimeout1
		MOV	A,#_UpdateScreen
		CALL	SetState
		RET
UpdateScreen:
OnButtonPressed:
		CALL	DoUpdateScreen	
;		CALL	ButtonCheck
;		JZ	OnButtonPressed

		CALL	IncElapsedTime
		CALL	TimeoutCheck
		JNZ	UpdateScreen1
		CALL	ClearElapsedTime
		CALL	GetRealScreenPosition

 	INC	DPTR			; uncomment this line and comment the next one to change direction
;		CALL	DEC_DPTR

;Check if the string is displayed completely

		MOV	A,DPH
		CLR	C
		SUBB	A,#HIGH Message1Length
		JNZ	UpdScr_NE
		MOV	A,DPL
		CLR	C
		SUBB	A,#LOW Message1Length
		JNZ	UpdScr_NE
		JMP	UpdScr_EQ
UpdScr_NE:
		JC	UpdScr2
UpdScr_EQ:
		MOV	DPTR,#0
UpdScr2:
		CALL	SetRealScreenPosition
	        CALL	SetScreen
;		CALL	SFX
UpdateScreen1:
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
; MS-DOS ENCODING

CharTable16x16:
; encoding is from top to bottom and from left to right
; first left column is encoded, then right one
; the 17th byte is letter width in pixels

;----- letter ' ' ----- #00 - not inplemented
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

        DB	9

;----- letter ' ' ----- #01 - not inplemented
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

        DB	9

;----- letter ' ' ----- #02 - not inplemented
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

        DB	9

;----- letter ' ' ----- #03 - not inplemented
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

        DB	9

;----- letter ' ' ----- #04 - not inplemented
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

        DB	9

;----- letter ' ' ----- #05 - not inplemented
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

        DB	9

;----- letter ' ' ----- #06 - not inplemented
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

        DB	9

;----- letter ' ' ----- #07 - not inplemented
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

        DB	9

;----- letter ' ' ----- #08 - not inplemented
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

        DB	9

;----- letter ' ' ----- #09 - not inplemented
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

        DB	9

;----- letter ' ' ----- #0A - not inplemented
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

        DB	9

;----- letter ' ' ----- #0B - not inplemented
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

        DB	9

;----- letter ' ' ----- #0C - not inplemented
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

        DB	9

;----- letter ' ' ----- #0D - not inplemented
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

        DB	9

;----- letter ' ' ----- #0E - not inplemented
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

        DB	9

;----- letter ' ' ----- #0F - not inplemented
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

        DB	9

;----- letter ' ' ----- #10 - not inplemented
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

        DB	9

;----- letter ' ' ----- #11 - not inplemented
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

        DB	9

;----- letter ' ' ----- #12 - not inplemented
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

        DB	9

;----- letter ' ' ----- #13 - not inplemented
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

        DB	9

;----- letter ' ' ----- #14 - not inplemented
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

        DB	9

;----- letter ' ' ----- #15 - not inplemented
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

        DB	9

;----- letter ' ' ----- #16 - not inplemented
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

        DB	9

;----- letter ' ' ----- #17 - not inplemented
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

        DB	9

;----- letter ' ' ----- #18 - not inplemented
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

        DB	9

;----- letter ' ' ----- #19 - not inplemented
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

        DB	9

;----- letter ' ' ----- #1A - not inplemented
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

        DB	9

;----- letter ' ' ----- #1B - not inplemented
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

        DB	9

;----- letter ' ' ----- #1C - not inplemented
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

        DB	9

;----- letter ' ' ----- #1D - not inplemented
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

        DB	9

;----- letter ' ' ----- #1E - not inplemented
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

        DB	9

;----- letter ' ' ----- #1F - not inplemented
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

        DB	9

;----- letter ' ' ----- #20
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

        DB	9

;----- letter '!' ----- #21 - not implemented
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

        DB	9

;----- letter '"' ----- #22
	DB	10100000b
	DB	10100000b
	DB	10100000b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	3

;----- letter '#' ----- #23 - not implemented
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

        DB	9

;----- letter '$' ----- #24 - not implemented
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

        DB	9

;----- letter '%' ----- #25 - not implemented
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

        DB	9

;----- letter '&' ----- #26 - not implemented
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

        DB	9

;----- letter \' ----- #27 - not implemented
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

        DB	9

;----- letter '(' ----- #28 - not implemented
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

        DB	9

;----- letter ')' ----- #29 - not implemented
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

        DB	9

;----- letter '*' ----- #2A - not implemented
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

        DB	9

;----- letter '+' ----- #2B - not implemented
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

        DB	9

;----- letter ',' ----- #2C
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
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	01000000b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	2

;----- letter '-' ----- #2D
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	11111110b
        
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
	DB	00000000b
	DB	00000000b

	DB	7

;----- letter '.' ----- #2E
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
	DB	00000000b
	DB	11000000b
	DB	11000000b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	2

;----- letter '/' ----- #2F - not implemented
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

        DB	9

;----- letter '0' ----- #30

	DB	00000000b
	DB	01111000b
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	11001100b
        
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	01111000b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	6

;----- letter '1' -----
	DB	00000000b
	DB	00110000b
	DB	11110000b
	DB	00110000b
	DB	00110000b
	DB	00110000b
	DB	00110000b
	DB	00110000b
        
	DB	00110000b
	DB	00110000b
	DB	00110000b
	DB	00110000b
	DB	00110000b
	DB	00110000b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	4

;----- letter '2' -----
	DB	00000000b
	DB	01111000b
	DB	11001100b
	DB	11001100b
	DB	00001100b
	DB	00001100b
	DB	00011000b
	DB	00011000b
                 
	DB	00110000b
	DB	01100000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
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
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	6

;----- letter '3' -----
	DB	00000000b
	DB	01111000b
	DB	11001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00111000b
	DB	00001000b
        
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	11001100b
	DB	01111000b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	6

;----- letter '4' -----
	DB	00000000b
	DB	00001100b
	DB	00001100b
	DB	00011100b
	DB	00011100b
	DB	00111100b
	DB	00101100b
	DB	01101100b
        
	DB	01001100b
	DB	11001100b
	DB	11111100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	6

;----- letter '5' -----
	DB	00000000b
	DB	11111100b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11111000b
	DB	11001100b
        
	DB	11001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	11001100b
	DB	01111000b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	6

;----- letter '6' -----
	DB	00000000b
	DB	01111000b
	DB	11001100b
	DB	11000100b
	DB	11000000b
	DB	11000000b
	DB	11111000b
	DB	11001100b
        
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	01111000b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	6

;----- letter '7' -----
	DB	00000000b
	DB	11111100b
	DB	00001100b
	DB	00001000b
	DB	00011000b
	DB	00011000b
	DB	00110000b
	DB	00110000b
        
	DB	00110000b
	DB	00110000b
	DB	01100000b
	DB	01100000b
	DB	01100000b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	6

;----- letter '8' -----
	DB	00000000b
	DB	01111000b
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	01111000b
	DB	11001100b
        
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	01111000b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	6

;----- letter '9' -----
	DB	00000000b
	DB	01111000b
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	11001100b
	DB	11001100b
        
	DB	01111100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	11001000b
	DB	01111000b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	6

;----- letter ':' ----- #3A - not implemented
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

        DB	9

;----- letter ';' ----- #3B - not implemented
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

        DB	9

;----- letter '<' ----- #3C - not implemented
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

        DB	9

;----- letter '=' ----- #3D - not implemented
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

        DB	9

;----- letter '>' ----- #3E - not implemented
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

        DB	9

;----- letter '?' ----- #3F - not implemented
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

        DB	9

;----- letter '@' ----- #40 - not implemented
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

        DB	9

;----- letter 'A' ----- #41
	DB	00000110b
	DB	00000110b
	DB	00001111b
	DB	00001111b
	DB	00011001b
	DB	00011001b
	DB	00110000b
	DB	00110000b

	DB	01111111b
	DB	01100000b
	DB	11100000b
	DB	11000000b
	DB	11000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	11000000b
	DB	11000000b

	DB	11100000b
	DB	01100000b
	DB	01110000b
	DB	00110000b
	DB	00110000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

        DB	12

;----- letter 'B' ----- #42
	DB	00000000b
	DB	11111110b
	DB	11000011b
	DB	11000001b
	DB	11000001b
	DB	11000011b
	DB	11111110b
	DB	11000011b

	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000011b
	DB	11111110b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'C' -----
	DB	00000000b
	DB	00011111b
	DB	00110001b
	DB	01100000b
	DB	01100000b
	DB	11000000b
	DB	11000000b
	DB	11000000b

	DB	11000000b
	DB	01100000b
	DB	01100000b
	DB	00110001b
	DB	00011111b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	11000000b
	DB	11000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	10

;----- letter 'D' -----
	DB	00000000b
	DB	11111110b
	DB	11000011b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
        
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000011b
	DB	11111110b
	DB	0000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
                
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'E' -----
	DB	00000000b
	DB	11111111b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11111110b
	DB	11000000b

	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11111111b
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

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	8

;----- letter 'F' -----
	DB	00000000b
	DB	01111111b
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	01111110b
	DB	01100000b
                  
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000000b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'G' -----
	DB	00000000b
	DB	00111111b
	DB	01100001b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11001111b
        
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	01100001b
	DB	00111111b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB      9

;----- letter 'H' -----
	DB	00000000b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11111111b
	DB	11000001b

	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'i' -----
	DB	11000000b
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
        
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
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

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	2

;----- letter 'J' -----
	DB	00000000b
	DB	00000110b
	DB	00000110b
	DB	00000110b
	DB	00000110b
	DB	00000110b
	DB	00000110b
	DB	00000110b
        
	DB	00000110b
	DB	11000110b
	DB	11000110b
	DB	11111110b
	DB	01111100b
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

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	7

;----- letter 'K' -----
	DB	00000000b
	DB	11000011b
	DB	11000110b
	DB	11001100b
	DB	11011000b
	DB	11110000b
	DB	11100000b
	DB	11110000b

	DB	11011000b
	DB	11001100b
	DB	11000110b
	DB	11000011b
	DB	11000001b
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

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'L' -----
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
        
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11111111b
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

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	8

;----- letter 'M' -----
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11100000b
	DB	11100000b
	DB	11110001b
	DB	11110001b
	DB	11011011b

	DB	11011011b
	DB	11001110b
	DB	11001110b
	DB	11000100b
	DB	11000100b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	01100000b
	DB	01100000b
	DB	11100000b
	DB	11100000b
	DB	11100000b
	DB	11100000b
	DB	01100000b

	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	11

;----- letter 'N' -----
	DB	00000000b
	DB	11000001b
	DB	11000001b
	DB	11100001b
	DB	11110001b
	DB	11111001b
	DB	11011001b
	DB	11001101b
                     
	DB	11001111b
	DB	11000111b
	DB	11000011b
	DB	11000001b
	DB	11000001b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'O' -----
	DB	00000000b
	DB	00011110b
	DB	00110011b
	DB	01100001b
	DB	01100001b
	DB	11000000b
	DB	11000000b
	DB	11000000b

	DB	11000000b
	DB	01100001b
	DB	01100001b
	DB	00110011b
	DB	00011110b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b

	DB	11000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	10

;----- letter 'P' -----
	DB	00000000b
	DB	11111110b
	DB	11000011b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000011b
	DB	11111110b

	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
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

	DB	9

;----- letter 'Q' -----
	DB	00000000b
	DB	00111111b
	DB	01100001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
        
	DB	11000001b
	DB	11000111b
	DB	11000111b
	DB	01100011b
	DB	00111111b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b

	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'R' -----
	DB	00000000b
	DB	11111110b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000010b
	DB	11111110b
        
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000001b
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

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'S' -----
	DB	00000000b
	DB	01111110b
	DB	11100111b
	DB	11000011b
	DB	11000000b
	DB	11000000b
	DB	01111000b
	DB	00001110b
        
	DB	00000011b
	DB	00000011b
	DB	11000011b
	DB	11100111b
	DB	01111110b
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

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	8

;----- letter 'T' -----
	DB	00000000b
	DB	11111111b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b

	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	11000000b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	10

;----- letter 'U' -----
	DB	00000000b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
                       
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	01100011b
	DB	00111110b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'V' -----
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11100000b
	DB	01100000b
	DB	01100000b
	DB	01110000b
	DB	00110000b
                  
	DB	00110000b
	DB	00011001b
	DB	00011111b
	DB	00001111b
	DB	00000110b
	DB	00000110b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00110000b
	DB	00110000b
	DB	01110000b
	DB	01100000b
	DB	01100000b
	DB	11100000b
	DB	11000000b

	DB	11000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	12

;----- letter 'W' -----

	DB	00000000b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	01100111b
	DB	01100111b
	DB	00110100b

	DB	00110100b
	DB	00111100b
	DB	00011000b
	DB	00011000b
	DB	00011000b
	DB	00011000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000110b
	DB	10000110b
	DB	10000110b
	DB	10000110b
	DB	11001100b
	DB	11001100b
	DB	01011000b

	DB	01011000b
	DB	01111000b
	DB	00110000b
	DB	00110000b
	DB	00110000b
	DB	00110000b
	DB	00000000b
	DB	00000000b

	DB	15

;----- letter 'X' -----
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	01100001b
	DB	00110011b
	DB	00011110b
	DB	00001100b
	DB	00001100b

	DB	00011110b
	DB	00110011b
	DB	01100001b
	DB	11000000b
	DB	11000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	11000000b
	DB	11000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	10

;----- letter 'Y' -----
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	01100001b
	DB	00110011b
	DB	00011110b
	DB	00001100b
        
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	10000000b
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

	DB	10

;----- letter 'Z' -----
	DB	00000000b
	DB	11111111b
	DB	00000000b
	DB	00000000b
	DB	00000001b
	DB	00000011b
	DB	00000110b
	DB	00001100b
        
	DB	00011000b
	DB	00110000b
	DB	01100000b
	DB	11000000b
	DB	11000000b
	DB	11111111b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	11000000b
	DB	00000000b
	DB	00000000b

	DB	10

;----- letter '[' ----- #5B - not inplemented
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

        DB	9

;----- letter '\' ----- #5C - not inplemented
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

        DB	9

;----- letter ']' ----- #5D - not inplemented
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

        DB	9

;----- letter '^' ----- #5E - not inplemented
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

        DB	9

;----- letter '_' ----- #5F - not inplemented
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

        DB	9

;----- letter '\' ' ----- #60 - not inplemented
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

        DB	9

;----- letter 'a' ----- #61 - not inplemented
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

        DB	9

;----- letter 'b' ----- #62 - not inplemented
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

        DB	9

;----- letter 'c' ----- #63 - not inplemented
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

        DB	9

;----- letter 'd' ----- #64 - not inplemented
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

        DB	9

;----- letter 'e' ----- #65 - not inplemented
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

        DB	9

;----- letter 'f' ----- #66 - not inplemented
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

        DB	9

;----- letter 'g' ----- #67 - not inplemented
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

        DB	9

;----- letter 'h' ----- #68
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11111110b
        
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b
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

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	8

;----- letter 'i' ----- #69 - not implemented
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

	DB	8

;----- letter 'j' ----- #6A - not implemented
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

	DB	8

;----- letter 'k' ----- #6B - not implemented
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

	DB	8

;----- letter 'l' ----- #6C - not implemented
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

	DB	8

;----- letter 'm' ----- #6D - not implemented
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

	DB	8

;----- letter 'n' ----- #6E - not implemented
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

	DB	8

;----- letter 'o' ----- #6F - not implemented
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

	DB	8

;----- letter 'p' ----- #70 - not implemented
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

	DB	8

;----- letter 'q' ----- #71 - not implemented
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

	DB	8

;----- letter 'r' ----- #72 - not implemented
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

	DB	8

;----- letter 's' ----- #73 - not implemented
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

	DB	8

;----- letter 't' ----- #74 - not implemented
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

	DB	8

;----- letter 'u' ----- #75 - not implemented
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

	DB	8

;----- letter 'v' ----- #76 - not implemented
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

	DB	8

;----- letter 'w' ----- #77 - not implemented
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

	DB	8

;----- letter 'x' ----- #78 - not implemented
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

	DB	8

;----- letter 'y' ----- #79 - not implemented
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

	DB	8

;----- letter 'z' ----- #7A - not implemented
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

	DB	8

;----- letter '{' ----- #7B - not implemented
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

	DB	8

;----- letter '|' ----- #7C - not implemented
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

	DB	8

;----- letter '}' ----- #7D - not implemented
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

	DB	8

;----- letter '~' ----- #7E - not implemented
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

	DB	8

;----- letter ' ' ----- #7F - not implemented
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

	DB	8

;----- letter 'Ä' ----- #80
	DB	00000110b
	DB	00000110b
	DB	00001111b
	DB	00001111b
	DB	00011001b
	DB	00011001b
	DB	00110000b
	DB	00110000b

	DB	01111111b
	DB	01100000b
	DB	11100000b
	DB	11000000b
	DB	11000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	11000000b
	DB	11000000b

	DB	11100000b
	DB	01100000b
	DB	01110000b
	DB	00110000b
	DB	00110000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

        DB	12

;----- letter 'Å' ----- #81
	DB	00000000b
	DB	11111111b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11111110b
	DB	11000011b

	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000011b
	DB	11111110b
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

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9
	
;----- letter 'B' ----- #82
	DB	00000000b
	DB	11111110b
	DB	11000011b
	DB	11000001b
	DB	11000001b
	DB	11000011b
	DB	11111110b
	DB	11000011b

	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000011b
	DB	11111110b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'É' ----- #83
	DB	00000000b
	DB	11111111b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
        
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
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

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	8

;----- letter 'Ñ' ----- #84
	DB	00000000b
	DB	00011111b
	DB	00011000b
	DB	00011000b
	DB	00011000b
	DB	00011000b
	DB	00011000b
	DB	00011000b

	DB	00011000b
	DB	00011000b
	DB	00110000b
	DB	01100000b
	DB	11111111b
	DB	11000000b
	DB	11000000b
	DB	00000000b

	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b

	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11100000b
	DB	01100000b
	DB	01100000b
	DB	00000000b

	DB	11

;----- letter 'Ö' ----- #85
	DB	00000000b
	DB	11111111b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11111110b
	DB	11000000b

	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11111111b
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

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	8

;----- letter 'Ü' ----- #86
	DB	00000000b
	DB	01100001b
	DB	00110001b
	DB	00011001b
	DB	00001101b
	DB	00000111b
	DB	00000011b
	DB	00000111b

	DB	00001101b
	DB	00011001b
	DB	00110001b
	DB	01100001b
	DB	11000001b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000110b
	DB	10001100b
	DB	10011000b
	DB	10110000b
	DB	11100000b
	DB	11000000b
	DB	11100000b

	DB	10110000b
	DB	10011000b
	DB	10001100b
	DB	10000110b
	DB	10000011b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	16

;----- letter 'á' ----- #87
	DB	00000000b
	DB	00111111b
	DB	01100001b
	DB	11000000b
	DB	00000000b
	DB	00000001b
	DB	00011111b
	DB	00000001b

	DB	00000000b
	DB	00000000b
	DB	11000000b
	DB	01100001b
	DB	00111111b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	11000000b
	DB	11000000b
	DB	10000000b
	DB	00000000b
	DB	10000000b

	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	10

;----- letter 'à' ----- #88
	DB	00000000b
	DB	11000001b
	DB	11000001b
	DB	11000011b
	DB	11000111b
	DB	11001111b
	DB	11001101b
	DB	11011001b
                      
	DB	11111001b
	DB	11110001b
	DB	11100001b
	DB	11000001b
	DB	11000001b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'ià' ----- #89
	DB	00011100b
	DB	11000001b
	DB	11000001b
	DB	11000011b
	DB	11000111b
	DB	11001111b
	DB	11001101b
	DB	11011001b
                      
	DB	11111001b
	DB	11110001b
	DB	11100001b
	DB	11000001b
	DB	11000001b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'K' ----- #8A
	DB	00000000b
	DB	11000011b
	DB	11000110b
	DB	11001100b
	DB	11011000b
	DB	11110000b
	DB	11100000b
	DB	11110000b

	DB	11011000b
	DB	11001100b
	DB	11000110b
	DB	11000011b
	DB	11000001b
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

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'ã' ----- #8B
	DB	00000000b
	DB	00111111b
	DB	00110001b
	DB	00110001b
	DB	00110001b
	DB	00110001b
	DB	00110001b
	DB	00110001b

	DB	00110001b
	DB	00110001b
	DB	01110001b
	DB	11100001b
	DB	11000001b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'M' ----- #8C
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11100000b
	DB	11100000b
	DB	11110001b
	DB	11110001b
	DB	11011011b

	DB	11011011b
	DB	11001110b
	DB	11001110b
	DB	11000100b
	DB	11000100b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	01100000b
	DB	01100000b
	DB	11100000b
	DB	11100000b
	DB	11100000b
	DB	11100000b
	DB	01100000b

	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	11

;----- letter 'ç' ----- #8D
	DB	00000000b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11111111b
	DB	11000001b

	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'O' ----- #8E
	DB	00000000b
	DB	00011110b
	DB	00110011b
	DB	01100001b
	DB	01100001b
	DB	11000000b
	DB	11000000b
	DB	11000000b

	DB	11000000b
	DB	01100001b
	DB	01100001b
	DB	00110011b
	DB	00011110b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b

	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	10

;----- letter 'è' ----- #8F
	DB	00000000b
	DB	11111111b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b

	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'ê' ----- #90
	DB	00000000b
	DB	11111110b
	DB	11000011b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000011b
	DB	11111110b

	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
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

	DB	9

;----- letter 'C' ----- #91
	DB	00000000b
	DB	00011111b
	DB	00110001b
	DB	01100000b
	DB	01100000b
	DB	11000000b
	DB	11000000b
	DB	11000000b

	DB	11000000b
	DB	01100000b
	DB	01100000b
	DB	00110001b
	DB	00011111b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	11000000b
	DB	11000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	10

;----- letter 'í' ----- #92
	DB	00000000b
	DB	11111111b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b

	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	11000000b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	10

;----- letter 'ì' ----- #93
	DB	00000000b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b

	DB	01100001b
	DB	00111111b
	DB	00000001b
	DB	01100011b
	DB	00111110b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
                
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'î' ----- #94
	DB	00000000b
	DB	00000001b
	DB	00000001b
	DB	00111111b
	DB	01100001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
                
	DB	11000001b
	DB	01100001b
	DB	00111111b
	DB	00000001b
	DB	00000001b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	11111100b
	DB	10000110b
	DB	10000011b
	DB	10000011b
	DB	10000011b
                
	DB	10000011b
	DB	10000110b
	DB	11111100b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB      16

;----- letter 'ï' ----- #95
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	01100001b
	DB	00110011b
	DB	00011110b
	DB	00001100b
	DB	00001100b

	DB	00011110b
	DB	00110011b
	DB	01100001b
	DB	11000000b
	DB	11000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	11000000b
	DB	11000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	10

;----- letter 'ñ' ----- #96
	DB	00000000b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
                      
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11111111b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	00000000b

	DB	10

;----- letter 'ó' ----- #97
	DB	00000000b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11100001b

	DB	01111111b
	DB	00000001b
	DB	00000001b
	DB	00000001b
	DB	00000001b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'ò' ----- #98
	DB	00000000b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b

	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11111111b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b

	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	11111100b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	14

;----- letter 'ô' ----- #99
	DB	00000000b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b

	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11111111b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b

	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	11111110b
	DB	00000110b
	DB	00000110b
	DB	00000000b

	DB	15

;----- letter 'ö' ----- #9A
	DB	10000000b
	DB	11111000b
	DB	00011000b
	DB	00011000b
	DB	00011000b
	DB	00011000b
	DB	00011111b
	DB	00011000b
        
	DB	00011000b
	DB	00011000b
	DB	00011000b
	DB	00011000b
	DB	00011111b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	11000000b
	DB	01100000b

	DB	00100000b
	DB	00100000b
	DB	00100000b
	DB	01100000b
	DB	11000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	13

;----- letter 'õ' ----- #9B
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11111110b
	DB	11000011b

	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000011b
	DB	11111110b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00110000b
	DB	00110000b
	DB	00110000b
	DB	00110000b
	DB	00110000b
	DB	00110000b
	DB	00110000b

	DB	10110000b
	DB	10110000b
	DB	10110000b
	DB	00110000b
	DB	00110000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	12

;----- letter 'ú' ----- #9C
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11111110b
	DB	11000011b

	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000011b
	DB	11111110b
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

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'ù' ----- #9D
	DB	00000000b
	DB	00111110b
	DB	01100011b
	DB	11000001b
	DB	11000001b
	DB	00000000b
	DB	00001111b
	DB	00000000b
        
	DB	00000000b
	DB	11000001b
	DB	11000001b
	DB	01100011b
	DB	00111110b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b

	DB	11000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	10

;----- letter 'û' ----- #9E
	DB	00000000b
	DB	11000001b
	DB	11000011b
	DB	11000110b
	DB	11000110b
	DB	11001100b
	DB	11111100b
	DB	11001100b
        
	DB	11001100b
	DB	11000110b
	DB	11000110b
	DB	11000011b
	DB	11000001b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	11100000b
	DB	00110000b
	DB	00011000b
	DB	00011000b
	DB	00001100b
	DB	00001100b
	DB	00001100b
                    
	DB	00001100b
	DB	00011000b
	DB	00011000b
	DB	00110000b
	DB	11100000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	14

;----- letter 'ü' ----- #9F
	DB	00000000b
	DB	00011111b
	DB	00110000b
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	00110000b
	DB	00011111b
        
	DB	00110000b
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	11000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b

	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB      10

;----- letter '†' ----- #A0 - not inplemented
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

        DB	9

;----- letter '°' ----- #A1 - not inplemented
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

        DB	9

;----- letter '¢' ----- #A2 - not inplemented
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

        DB	9

;----- letter '£' ----- #A3 - not inplemented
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

        DB	9

;----- letter '§' ----- #A4 - not inplemented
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

        DB	9

;----- letter '•' ----- #A5 - not inplemented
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

        DB	9

;----- letter '¶' ----- #A6 - not inplemented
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

        DB	9

;----- letter 'ß' ----- #A7 - not inplemented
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

        DB	9

;----- letter '®' ----- #A8 - not inplemented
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

        DB	9

;----- letter '©' ----- #A9 - not inplemented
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

        DB	9

;----- letter '™' ----- #AA - not inplemented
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

        DB	9

;----- letter '´' ----- #AB - not inplemented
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

        DB	9

;----- letter '¨' ----- #AC - not inplemented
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

        DB	9

;----- letter '≠' ----- #AD - not inplemented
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

        DB	9

;----- letter 'Æ' ----- #AE - not inplemented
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

        DB	9

;----- letter 'Ø' ----- #AF - not inplemented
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

        DB	9

;----- letter 'Ì kaz' ----- #B0 =176
	DB	00000000b
	DB	00111110b
	DB	01100011b
	DB	11000001b
	DB	00000001b
	DB	00000000b
	DB	00000000b
	DB	11111111b
        
	DB	11000000b
	DB	11000001b
	DB	11000001b
	DB	01100011b
	DB	00111110b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b

	DB	11000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	10

;----- letter 'F kaz' ----- #B1 = 177
	DB	00000000b
	DB	01111111b
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	11111110b
	DB	01100000b
                  
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	01100000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000000b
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
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	9

;----- letter 'K, kaz' ----- #B2 = 178
	DB	00000000b
	DB	11000011b
	DB	11000110b
	DB	11001100b
	DB	11011000b
	DB	11110000b
	DB	11100000b
	DB	11110000b

	DB	11011000b
	DB	11001100b
	DB	11000110b
	DB	11000011b
	DB	11000001b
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

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	00000000b

	DB	9

;----- letter 'N, kaz ' ----- #B3 = 179
	DB	00000000b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11111111b
	DB	11000001b

	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	11000001b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b

	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	10000000b
	DB	11000000b
	DB	01000000b
	DB	01000000b
	DB	00000000b

	DB	10

;----- letter 'o kaz' ----- #B4 = 180
	DB	00000000b
	DB	00011110b
	DB	00110011b
	DB	01100001b
	DB	01100001b
	DB	11000000b
	DB	11000000b
	DB	11111111b

	DB	11000000b
	DB	01100001b
	DB	01100001b
	DB	00110011b
	DB	00011110b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	00000000b
	DB	10000000b
	DB	10000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b

	DB	10000000b
	DB	10000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	10

;----- letter ' ' ----- #B5 = 181 - not inplemented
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

        DB	9

;----- letter ' ' ----- #B6 = 182 - not inplemented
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

        DB	9

;----- letter ' ' ----- #B7 = 183 - not inplemented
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

        DB	9

;----- letter ' ' ----- #B8 = 184 - not inplemented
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

        DB	9

;----- letter ' ' ----- #B9 = 185 - not inplemented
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

        DB	9

;----- letter ' ' ----- #BA = 186 - not inplemented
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

        DB	9

;----- letter ' ' ----- #BB = 187 - not inplemented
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

        DB	9

;----- letter ' ' ----- #BC = 188 - not inplemented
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

        DB	9

;----- letter '-Y- kaz' ----- #BD = 189
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	01100001b
	DB	00110011b
	DB	00011110b
	DB	00001100b
        
	DB	00111111b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	10000000b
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

	DB	10

;----- letter 'Y kaz' ----- #BE = 190
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	01100001b
	DB	00110011b
	DB	00011110b
	DB	00001100b
        
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00001100b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	10000000b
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

	DB	10

;----- letter 'h kaz' ----- #BF	= 191 ???
	DB	00000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11111110b
        
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b
	DB	11000011b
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

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	8

;----- letter ',,' ----- #C0 ??? lower "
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
	DB	00000000b
	DB	00000000b
	DB	10100000b
	DB	10100000b
	DB	10100000b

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
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	3

;----- letter 'iE' ----- #C1 "E ???
	DB	00100100b
	DB	11111111b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11111110b
	DB	11000000b

	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11000000b
	DB	11111111b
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

	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b
	DB	00000000b

	DB	8

;----- letter ' ' ----- #C2 - not inplemented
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

        DB	9

;----- letter ' ' ----- #C3 - not inplemented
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

        DB	9

;----- letter ' ' ----- #C4 - not inplemented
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

        DB	9

;----- letter ' ' ----- #C5 - not inplemented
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

        DB	9

;----- letter ' ' ----- #C6 - not inplemented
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

        DB	9

;----- letter ' ' ----- #C7 - not inplemented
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

        DB	9

;----- letter ' ' ----- #C8 - not inplemented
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

        DB	9

;----- letter ' ' ----- #C9 - not inplemented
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

        DB	9

;----- letter ' ' ----- #CA - not inplemented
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

        DB	9

;----- letter ' ' ----- #CB - not inplemented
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

        DB	9

;----- letter ' ' ----- #CC - not inplemented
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

        DB	9

;----- letter ' ' ----- #CD - not inplemented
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

        DB	9

;----- letter ' ' ----- #CE - not inplemented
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

        DB	9

;----- letter ' ' ----- #CF - not inplemented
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

        DB	9

;----- letter ' ' ----- #D0 - not inplemented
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

        DB	9

;----- letter ' ' ----- #D1 - not inplemented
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

        DB	9

;----- letter ' ' ----- #D2 - not inplemented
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

        DB	9

;----- letter ' ' ----- #D3 - not inplemented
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

        DB	9

;----- letter ' ' ----- #D4 - not inplemented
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

        DB	9

;----- letter ' ' ----- #D5 - not inplemented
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

        DB	9

;----- letter ' ' ----- #D6 - not inplemented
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

        DB	9

;----- letter ' ' ----- #D7 - not inplemented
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

        DB	9

;----- letter ' ' ----- #D8 - not inplemented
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

        DB	9

;----- letter ' ' ----- #D9 - not inplemented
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

        DB	9

;----- letter ' ' ----- #DA - not inplemented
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

        DB	9

;----- letter ' ' ----- #DB - not inplemented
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

        DB	9

;----- letter ' ' ----- #DC - not inplemented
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

        DB	9

;----- letter ' ' ----- #DD - not inplemented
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

        DB	9

;----- letter ' ' ----- #DE - not inplemented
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

        DB	9

;----- letter ' ' ----- #DF - not inplemented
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

        DB	9

;----- letter ' ' ----- #E0 - not inplemented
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

        DB	9

;----- letter ' ' ----- #E1 - not inplemented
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

        DB	9

;----- letter ' ' ----- #E2 - not inplemented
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

        DB	9

;----- letter ' ' ----- #E3 - not inplemented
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

        DB	9

;----- letter ' ' ----- #E4 - not inplemented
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

        DB	9

;----- letter ' ' ----- #E5 - not inplemented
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

        DB	9

;----- letter ' ' ----- #E6 - not inplemented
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

        DB	9

;----- letter ' ' ----- #E7 - not inplemented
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

        DB	9

;----- letter ' ' ----- #E8 - not inplemented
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

        DB	9

;----- letter ' ' ----- #E9 - not inplemented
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

        DB	9

;----- letter ' ' ----- #EA - not inplemented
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

        DB	9

;----- letter ' ' ----- #EB - not inplemented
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

        DB	9

;----- letter ' ' ----- #EC - not inplemented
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

        DB	9

;----- letter ' ' ----- #ED - not inplemented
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

        DB	9

;----- letter ' ' ----- #EE - not inplemented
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

        DB	9

;----- letter ' ' ----- #EF - not inplemented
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

        DB	9

Message1:
; db ' O   ',0
;		DB	1,2,3,4,5,6,7,8,10,11,12,13,14,15,16,17,18,19,20
		DB	'   0123456789:;<+>?ABCDEFGHIJKLMNOPQRSTUVWXYZ'
		DB	'ÄÅÇÉÑÖÜáàâäãåçéèêëíìîïñóòôöõúùûü   '
		DB	179,176,177,178,180,190,189,191,'   ',0
;		DB	' '
;		DB	'    DO DESIGN Company '
;		DB	'      GLOTUR Computers  * í•Â≠®Á•·™®© Ê•≠‚‡ * '
;		DB	'  COMPAQ  IBM  Digital  Acer  LG  Samsung'
;		DB	'  Panasonic          '
;		DB	'ó†·Î ‡†°Æ‚Î: 10:00..18:30 ØÆ≠•§•´Ï≠®™ - ØÔ‚≠®Ê† '
;		DB	'     '
		DB	0
Message2:
Message1Length	EQU	(Message2-Message1-1-4)*16	; in bits


		END


