; ------------------------
; LED PANEL 9*152 Project
; ------------------------
; Date: Apr 13, 2002 Rev.A

#include moto.h

#define END .end
#define DB .byte
#define DW .word

		ORG	0000h
		JP	Start
; Reserved 'clean' entries to support programming of additional areas of EPROM
			DB	0FFh,0FFh,0FFh	; 3
			DB	0FFh,0FFh,0FFh	; 6
			DB	0FFh,0FFh,0FFh	; 9
			DB	0FFh,0FFh,0FFh	; C
			DB	0FFh,0FFh,0FFh	; F
			DB	0FFh,0FFh,0FFh	; 12
			DB	0FFh,0FFh,0FFh	; 15
			DB	0FFh,0FFh,0FFh	; 18
			DB	0FFh,0FFh,0FFh	; 1B
			DB	0FFh,0FFh,0FFh	; 1E
			DB	0FFh,0FFh,0FFh	; 21
			DB	0FFh,0FFh,0FFh	; 24
			DB	0FFh,0FFh,0FFh	; 27
			DB	0FFh,0FFh,0FFh	; 2A
			DB	0FFh,0FFh,0FFh	; 2D
			DB	0FFh,0FFh,0FFh	; 30
			DB	0FFh,0FFh,0FFh	; 33
			DB	0FFh,0FFh	; 36
			ORG	0038h
			JP	IntHandle

;--------------------------------------------------------------------
; Hardware addresses:
; 0000h..7FFFh - Program memory
; 8000h..FFFFh - RAM
_RAM			EQU	8000h
_RAM_Size		EQU	0FFFFh-8000h

; Constants
CR			EQU	0Dh
LF			EQU	0AH

_ScreenSizeX		EQU	152
_ScreenSizeY		EQU	9
_ScreenSizeX_Bytes	EQU	(_ScreenSizeX+7)/8
_CharSizeX		EQU	7
_CharSizeY		EQU	9
;_CharTableSize		EQU	9
_CharInterval		EQU	2
_PanelSizeInChars	EQU	(_ScreenSizeX/(_CharSizeX+_CharInterval))
;20	;24*5/(5+1)=20; (_ScreenSizeX/(_CharSizeX+_CharInterval))

_VideoRAM		EQU	0A000h
; (!) Note: assembler cannot calculate the following expression (commented)
_VideoRAM_Size		EQU	171	;((_ScreenSizeX+7)*_ScreenSizeY)

; 

;_VirtualScreenSizeX	EQU	(256*5)
_VirtualScrSizeX_Bytes	EQU	256	;(_ScreenSizeX+7)/8
_VirtualScreenSizeY	EQU	8
_VirtualScreenRAM	EQU	09000h

;--------------------------------------------------------------------
; Hardware Ports (Register Latches):
; write only
Reg00:			EQU	00h
Reg01:			EQU	01h
Reg02:			EQU	02h
Reg03:			EQU	03h
Reg04:			EQU	04h
Reg05:			EQU	05h
Reg06:			EQU	06h
Reg07:			EQU	07h
Reg08:			EQU	08h
Reg09:			EQU	09h
Reg0A:			EQU	0Ah
Reg0B:			EQU	0Bh
Reg0C:			EQU	0Ch
Reg0D:			EQU	0Dh
Reg0E:			EQU	0Eh
Reg0F:			EQU	0Fh
Reg10:			EQU	10h
Reg11:			EQU	11h
Reg12:			EQU	12h

ModeReg:		EQU	13h
; bits assignments:
_NotEnableAllRegs	EQU	7
_TX			EQU	6
_NotEnableSelect	EQU	4
; bits 0..3 - select row (valid values: 00..08)

ModeReg1:		EQU	14h
; bits assignments:
_SCL_OUT		EQU	0
_SDA_OUT		EQU	1
_DiagnosticsLED		EQU	2

; Read only
StatusReg		EQU	00h
_RX			EQU	0	; RX Serial data
_SDA_IN			EQU	1

;--------------------------------------------------------------------
; Constants:
_Stack	EQU	0FFFFh

;--------------------------------------------------------------------
; Memory locations:
RamModeReg		EQU	_RAM+00h
RamModeReg1		EQU	_RAM+01h
RefreshRowCounter	EQU	_RAM+02h
RefreshAddress		EQU	_RAM+03h	; word

; used by GR_PutCharXY
GR_X_CharPosition	EQU	_RAM+05h	; graphics mode char position
GR_Y_CharPosition	EQU	_RAM+06h
VRAM_Pointer		EQU	_RAM+07h	; word
BitMaskH		EQU	_RAM+09h
BitMaskL		EQU	_RAM+0Ah
CharCode		EQU	_RAM+0Bh
BitNumber		EQU	_RAM+0Ch
TempCode		EQU	_RAM+0Dh
TempHL			EQU	_RAM+0Eh	; word

TempCounter		EQU	_RAM+14h
RX_Temp			EQU	_RAM+15h

; Used by ProcessChar
TempChar		EQU	_RAM+16h
NumberOfCharsEntered	EQU	_RAM+17h
_CharBufferLength	EQU	20	;24
CharBufferLength	EQU	_RAM+30h
LanguageMode		EQU	_RAM+31h
_English		EQU	00h
_Russian		EQU	0FFh

RxStateLineTemp		EQU	_RAM+32h
LED_FlashCounter	EQU	_RAM+33h	; word
_LED_FlashValue		EQU	0040h
; Buffer for left-aligned characters

UserString01		EQU	_RAM+4Eh	; for 24 symbols
UserString02		EQU	_RAM+66h	; for 24 symbols
UserSelectedMode	EQU	_RAM+7Eh
_AlternateMode		EQU	01h
_RunningMode		EQU	02h
_TestMode		EQU	03h

LengthOfString01	EQU	_RAM+7Fh
LengthOfString02	EQU	_RAM+80h
StringToDisplay		EQU	_RAM+81h

; used by ModeProcess
TimeCounter		EQU	_RAM+82h	; 3 bytes
_Timeout1sec		EQU	1945	; for switching screens

; power-on value
;_TimeoutToSwitch	EQU	0C800h
;_TimeoutToSwitchG	EQU	01

_TimeoutToShift		EQU	0040h	;0080h
;_TimeoutToShiftG	EQU	00

; used by VR_PutCharXY
VR_X_CharPosition	EQU	_RAM+85h	; word - graphics mode char position
VR_Y_CharPosition	EQU	_RAM+87h
LengthOfRunningString	EQU	_RAM+88h
RunningString		EQU	_RAM+100h	; for 256 chars
_RunningStringLength	EQU	250
CharBufferL		EQU	_RAM+200h	; for 24 symbols - 256 for the case
CharBuffer		EQU	_RAM+300h	; for 24 symbols - 256 for the case
; relative position inside Virtual Screen
ShiftPosition		EQU	_RAM+89h	; word
VirtScreenPointer	EQU	_RAM+8Bh	; word
VRAM_TempPointer	EQU	_RAM+8Dh	; word
VirtScreenTempPointer	EQU	_RAM+8Fh	; word
TempX_Counter		EQU	_RAM+91h
MaxShiftPosition	EQU	_RAM+92h	; word
SwitchTimeoutValue	EQU	_RAM+94h	; 3 bytes
;SwitchTimeoutValueG	EQU	_RAM+96h	; 
ShiftTimeoutValue	EQU	_RAM+97h	; 3 bytes
;ShiftTimeoutValueG	EQU	_RAM+99h	; including this
IndicationTime		EQU	_RAM+9Bh
SpeedValue		EQU	_RAM+9Ch
KeepStack		EQU	_RAM+9Dh	; word
JumpVector		EQU	_RAM+9Fh	; word

xxx		EQU	_RAM+0A5h
;--------------------------------------------------------------------
; Entry point
Start:
		DI			; disable interrupts
		JP	HW_Test		; If success then returns to Begin
Begin:
		JP	RamTest		; returns to Begin1
Begin1:
#if 0
;		LD	A,(RefreshRowCounter)
;		INC	A
;		LD	(RefreshRowCounter),a
;		SUB	3
;		JR	NC,aaa
;		XOR	A
;		LD	(RefreshRowCounter),a
;aaa:
;		LD	A,(RefreshRowCounter)
;		LD	(RefreshRowCounter),a
		AND	0Fh
;		LD	D,A
	LD	A,08
		OUT	(ModeReg),A
;		LD	a,(RefreshRowCounter)
;		CP	3
;		JR	NZ,aaa
;		LD	A,0ffh
;		LD	(RefreshRowCounter),a
;aaa:

		JP Begin1
aa:
#endif
		DI
		LD	SP,_Stack
		CALL	PowerOnInit
	 	CALL	ClearScreen

		LD	A,00
		LD	(GR_X_CharPosition),A
		LD	A,00h
		LD	(GR_Y_CharPosition),A

		LD	HL,PowerOnMessage
		CALL	RS232_PrintString

; clear char counter
;		CALL	ClearCharBuffer
;		CALL	ClearUserBuffers

;		LD	A,_AlternateMode
;		LD	(UserSelectedMode),A

;		LD	HL,WelcomeString
;		CALL	PrintString

;		LD	A,_TestMode
;		LD	(UserSelectedMode),A
;
; TESTING
	LD	A,'A'
	CALL	GR_PutCharXY
	LD	A,'B'
	CALL	GR_PutCharXY
	LD	A,'C'
	CALL	GR_PutCharXY
	LD	A,'D'
	CALL	GR_PutCharXY
	LD	A,'E'
	CALL	GR_PutCharXY
	LD	A,'F'
	CALL	GR_PutCharXY
	LD	A,'G'
	CALL	GR_PutCharXY
	LD	A,'1'
	CALL	GR_PutCharXY
	LD	A,'2'
	CALL	GR_PutCharXY
	LD	A,'3'
	CALL	GR_PutCharXY
	LD	A,'4'
	CALL	GR_PutCharXY
	LD	A,'5'
	CALL	GR_PutCharXY
	LD	A,'6'
	CALL	GR_PutCharXY
	LD	A,'7'
	CALL	GR_PutCharXY
	LD	A,'8'
	CALL	GR_PutCharXY
	LD	A,'9'
	CALL	GR_PutCharXY
	LD	A,'0'
	CALL	GR_PutCharXY
Start2:
;		CALL	ShowDelay
;		JR	Z,Start2a	; if RS232 active
;		CALL	ModeProcess
		CALL	RefreshLine
;		CALL	RX_LineState
;		JR	Z,Start2a	; if RS232 active
		JP	Start2
;Start2a:	CALL	UserDialogue
;		JP	Start2


;--------------------------------------------------------------------
; Places bitmap of required (in A) character in VideoRAM
; In: 
; (GR_X_CharPosition):byte within 0.._ScreenSizeX, 
; (GR_Y_CharPosition):byte within 0.._ScreenSizeY
; A: char code
GR_PutCharXY:
		PUSH	HL
		PUSH	DE
		PUSH	BC
; Calculate beginning VRAM address
; Addr=(GR_X_CharPosition)/8+(GR_Y_CharPosition)*_ScreenSizeX_Bytes

; remember char code
		LD	(CharCode),A

; check for range
		LD	A,(GR_X_CharPosition)
		SUB	(_ScreenSizeX+1)
		JP	NC,GR_PutCharXY_OutOfRange

		LD	A,(GR_Y_CharPosition)
		SUB	(_ScreenSizeY+1)
		JP	NC,GR_PutCharXY_OutOfRange

		LD	A,(GR_X_CharPosition)
		RRCA
		RRCA
		RRCA
		AND	1Fh
		LD	E,A
		LD	D,00h
		LD	HL,_VideoRAM
		ADD	HL,DE
		LD	(VRAM_Pointer),HL


; +(GR_Y_CharPosition)*_ScreenSizeX_Bytes
#if 0
; delete_me
; assume _ScreenSizeX_Bytes=15 = 16-1

		LD	A,(GR_Y_CharPosition)
		LD	E,A
		LD	D,00h
		LD	H,D
		LD	L,E
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		OR	A	; clear carry flag
		SBC	HL,DE
		LD	D,H
		LD	E,L
#endif
; assume _ScreenSizeX_bytes=19=2*3*3+1
		LD	A,(GR_Y_CharPosition)
		LD	E,A
		LD	D,00h
		LD	H,D
		LD	L,E
		LD	B,D
		LD	C,E
		ADD	HL,HL	;*2
		ADD	HL,DE	; HL=x*3
		LD	D,H
		LD	E,L
		ADD	HL,DE
		ADD	HL,DE
		ADD	HL,DE	; HL=x*9
		LD	D,H
		LD	E,L
		ADD	HL,DE	; HL=x*18
		ADD	HL,BC
		LD	D,H	; place the result to DE
		LD	E,L

		LD	HL,(VRAM_Pointer)
		ADD	HL,DE
		LD	(VRAM_Pointer),HL
; finished VRAM address calculations

; calculate bit masks
		LD	A,(GR_X_CharPosition)
		CALL	GetBitMask
		LD	A,H
		LD	(BitMaskH),A
		LD	A,L
		LD	(BitMaskL),A


		LD	A,(CharCode)
		LD	L,A
		LD	H,00h
		LD	D,H
		LD	E,L
; assume that _CharTableSise = 9
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,DE

		LD	DE,CharTable
		ADD	HL,DE
; now we have char address
		LD	D,H
		LD	E,L

		LD	HL,(VRAM_Pointer)
;;		LD	HL,_VideoRAM
		LD	BC,_ScreenSizeX_Bytes
		LD	A,_CharSizeY
		LD	(TempCounter),A

; Placing character (its bitmap) to VideoRAM
PutCharXY_01:
; clear char area in VideoRAM
		LD	A,(BitMaskL)
		AND	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(BitMaskH)
		AND	(HL)
		LD	(HL),A
		DEC	HL
		
; place char
		LD	A,(DE)	; get current bitmap byte of char
		CALL	ShiftCh

		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,(TempCounter)
		DEC	A
		LD	(TempCounter),A
		JR	NZ,PutCharXY_01

; Go to the next position X
		LD	A,(GR_X_CharPosition)
		ADD	A,_CharSizeX+_CharInterval
		SUB	(_ScreenSizeX+1)
		JR	NC,GR_PutCharXY_OutOfRange1
		
; update X position
		LD	A,(GR_X_CharPosition)
		ADD	A,_CharSizeX+_CharInterval
		LD	(GR_X_CharPosition),A
		JR	GR_PutCharXY_Ret
GR_PutCharXY_OutOfRange1:
; reset position
		XOR	A
		LD	(GR_X_CharPosition),A
		JR	GR_PutCharXY_Ret

GR_PutCharXY_OutOfRange:
; do nothing
		JR	GR_PutCharXY_Ret
GR_PutCharXY_Ret:
		POP	BC
		POP	DE
		POP	HL
		RET

;--------------------------------------------------------------------
; Gets Bitmask
; In: A: xxxx xNNN	- bit number
; Out: HL-bitmask
GetBitMask:
		LD	HL,GetBitMaskTable
		AND	07h
		LD	(BitNumber),A
		LD	E,A
		LD	D,0
; HL=HL+(table record size=3)
		ADD	HL,DE
		ADD	HL,DE
		ADD	HL,DE
		ADD	HL,DE
		JP	(HL)
GetBitMaskTable:
#if (_CharSizeX+_CharInterval)==7
; 7 bit mask table
; 00
		LD	HL,1111 1111 1000 0000b
		RET
; 01
		LD	HL,1111 1111 0000 0001b
		RET
; 02
		LD	HL,1111 1110 0000 0011b
		RET
; 03
		LD	HL,1111 1100 0000 0111b
		RET
; 04
		LD	HL,1111 1000 0000 1111b
		RET
; 05
		LD	HL,1111 0000 0001 1111b
		RET
; 06
		LD	HL,1110 0000 0011 1111b
		RET
; 07
		LD	HL,1100 0000 0111 1111b
		RET
#endif
#if (_CharSizeX+_CharInterval)==8
; 8 bit mask table
; 00
		LD	HL,1111 1111 0000 0000b
		RET
; 01
		LD	HL,1111 1110 0000 0001b
		RET
; 02
		LD	HL,1111 1100 0000 0011b
		RET
; 03
		LD	HL,1111 1000 0000 0111b
		RET
; 04
		LD	HL,1111 0000 0000 1111b
		RET
; 05
		LD	HL,1110 0000 0001 1111b
		RET
; 06
		LD	HL,1100 0000 0011 1111b
		RET
; 07
		LD	HL,1000 0000 0111 1111b
		RET
#endif
#if (_CharSizeX+_CharInterval)==9
; 7 bit mask table
; 00
		LD	HL,1111 1110 0000 0000b
		RET
; 01
		LD	HL,1111 1100 0000 0001b
		RET
; 02
		LD	HL,1111 1000 0000 0011b
		RET
; 03
		LD	HL,1111 0000 0000 0111b
		RET
; 04
		LD	HL,1110 0000 0000 1111b
		RET
; 05
		LD	HL,1100 0000 0001 1111b
		RET
; 06
		LD	HL,1000 0000 0011 1111b
		RET
; 07
		LD	HL,0000 0000 0111 1111b
		RET
#endif

;--------------------------------------------------------------------
; 
ShiftCh:
		LD	(TempCode),A
		LD	(TempHL),HL
		LD	HL,ShiftChTable
		LD	A,(BitNumber)
		AND	07h
		PUSH	DE
		LD	E,A
		LD	D,00
; HL=HL+(table record size=3)
		ADD	HL,DE
		ADD	HL,DE
		ADD	HL,DE
		POP	DE
		PUSH	HL
		LD	HL,(TempHL)
		RET	; (HL)
ShiftChTable:
		JP	ShiftCh0
		JP	ShiftCh1
		JP	ShiftCh2
		JP	ShiftCh3
		JP	ShiftCh4
		JP	ShiftCh5
		JP	ShiftCh6
		JP	ShiftCh7
ShiftCh0:
		LD	A,(TempCode)
		OR	(HL)
		LD	(HL),A
		RET
ShiftCh1:
		LD	A,(TempCode)
		ADD	A,A
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RLCA
		AND	01h
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh2:
		LD	A,(TempCode)
		ADD	A,A
		ADD	A,A
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RLCA
		RLCA
		AND	03h
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh3:
		LD	A,(TempCode)
		ADD	A,A
		ADD	A,A
		ADD	A,A
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RLCA
		RLCA
		RLCA
		AND	07h
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh4:
		LD	A,(TempCode)
		ADD	A,A
		ADD	A,A
		ADD	A,A
		ADD	A,A
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RLCA
		RLCA
		RLCA
		RLCA
		AND	0Fh
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh5:
		LD	A,(TempCode)
		RRCA
		RRCA
		RRCA
		AND	0E0h
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RRCA
		RRCA
		RRCA
		AND	01Fh
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh6:
		LD	A,(TempCode)
		RRCA
		RRCA
		AND	0C0h
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RRCA
		RRCA
		AND	03Fh
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh7:
		LD	A,(TempCode)
		RRCA
		AND	080h
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RRCA
		AND	07Fh
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET

;--------------------------------------------------------------------
; Refreshes next line (copies data from VideoRAM to LED panel)
RefreshLine:
		PUSH	HL
		PUSH	DE
		PUSH	BC

; update screen contents (current line)

		LD	A,(RefreshRowCounter)
		INC	A
		LD	(RefreshRowCounter),A
		CP	9	;_ScreenSizeY
		JR	NZ,RefreshLine01		; continue to the next row
;< all rows are processed, reset to the first row >
		XOR	A
		LD	(RefreshRowCounter),A
		LD	HL,_VideoRAM
		LD	(RefreshAddress),HL
RefreshLine01:
; Calculate new ModeReg Value
		LD	A,(RefreshRowCounter)
		AND	0Fh
		LD	D,A
		LD	A,(RamModeReg)
		AND	11110000b
		OR	D
;		RES	_NotEnableAllRegs,A
		RES	_NotEnableSelect,A
	LD	(RamModeReg),A



#if 1
; speed optimized
		LD	HL,0000h
		ADD	HL,SP
		LD	(KeepStack),HL
		LD	HL,(RefreshAddress)

		LD	HL,(RefreshAddress)
		LD	SP,HL
		POP	BC
		POP	DE
		POP	HL

; turn off the display
		LD	A,(RamModeReg)
		OR	(1<<_NotEnableSelect)|(1<<_NotEnableAllRegs)
;		SET	_NotEnableAllRegs,A
		OUT	(ModeReg),A

		LD	A,C
		OUT	(Reg00),A
		LD	A,B
		OUT	(Reg01),A
		LD	A,E
		OUT	(Reg02),A
		LD	A,D
		OUT	(Reg03),A
		LD	A,L
		OUT	(Reg04),A
		LD	A,H
		OUT	(Reg05),A
		POP	BC
		POP	DE
		POP	HL
		LD	A,C
		OUT	(Reg06),A
		LD	A,B
		OUT	(Reg07),A
		LD	A,E
		OUT	(Reg08),A
		LD	A,D
		OUT	(Reg09),A
		LD	A,L
		OUT	(Reg0A),A
		LD	A,H
		OUT	(Reg0B),A
		POP	BC
		POP	DE
		POP	HL
		LD	A,C
		OUT	(Reg0C),A
		LD	A,B
		OUT	(Reg0D),A
		LD	A,E
		OUT	(Reg0E),A
		LD	A,D
		OUT	(Reg0F),A
		LD	A,L
		OUT	(Reg10),A
		LD	A,H
		OUT	(Reg11),A
		POP	BC
		LD	A,C
		OUT	(Reg12),A

; turn on the display (the current line becomes active)
		LD	A,(RamModeReg)
		AND	((1<<_NotEnableSelect)|(1<<_NotEnableAllRegs))^0FFh
;		RES	_NotEnableAllRegs,A
		OUT	(ModeReg),A

		LD	HL,(RefreshAddress)
		LD	DE,_ScreenSizeX_Bytes	;19	; 
		ADD	HL,DE
		LD	(RefreshAddress),HL
; restore stack
		LD	HL,(KeepStack)
		LD	SP,HL
#else
		LD	HL,(RefreshAddress)

; turn off the display
		LD	A,(RamModeReg)
		SET	_NotEnableSelect,A
		SET	_NotEnableAllRegs,A
		OUT	(ModeReg),A
		LD	A,(HL)

		OUT	(Reg00),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg01),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg02),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg03),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg04),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg05),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg06),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg07),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg08),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg09),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg0A),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg0B),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg0C),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg0D),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg0E),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg0F),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg10),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg11),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg12),A
		INC	HL

; turn on the display (the current line becomes active)
		LD	A,(RamModeReg)
		RES	_NotEnableAllRegs,A
		RES	_NotEnableAllRegs,A
		OUT	(ModeReg),A
		LD	(RefreshAddress),HL
#endif

		POP	BC
		POP	DE
		POP	HL
		RET

;--------------------------------------------------------------------
PowerOnInit:
; set variables to their initial values
		XOR	A
		LD	(RefreshRowCounter),A

		XOR	A
		SET	_TX,A
;		SET	_NotEnableSelect,A
		SET	_NotEnableAllRegs,A	; turn off display
		LD	(RamModeReg),A
 RET
		XOR	A
		LD	(RamModeReg1),A

#if 0
		LD	HL,_LED_FlashValue
		LD	(LED_FlashCounter),HL

; set default mode to English
		LD	A,_English
		LD	(LanguageMode),A

; initialize hardware registers
		LD	A,(RamModeReg)
		OUT	(ModeReg),A
		LD	HL,_VideoRAM
		LD	(RefreshAddress),HL

; Clear VideoRAM
		LD	HL,_VideoRAM
		LD	BC,_VideoRAM_Size
		LD	D,00h
PowerOnInit01:
		LD	(HL),D
		INC	HL
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,PowerOnInit01
; load time counters
; Set default switching time
;		LD	A,15
;		LD	(IndicationTime),A
;		CALL	UpdateTimeVar
#endif
#if 0
		LD	HL,SwitchTimeoutValue
		LD	A,_TimeoutToSwitch&0FFh
		LD	(HL),A
		INC	HL
		LD	A,(_TimeoutToSwitch>>8)&0FFh
		LD	(HL),A
		INC	HL
		LD	A,_TimeoutToSwitchG
		LD	(HL),A
#endif

; Set default shift speed
;		LD	A,08
;		LD	(SpeedValue),A
;		CALL	UpdateSpeedVar
#if 0
		LD	HL,ShiftTimeoutValue
		LD	A,_TimeoutToShift)&0FFh
		LD	(HL),A
		INC	HL
		LD	A,(_TimeoutToShift>>8)&0FFh
		LD	(HL),A
		INC	HL
		LD	A,0	;_TimeoutToShiftG
		LD	(HL),A
#endif
		RET

;--------------------------------------------------------------------
; Serial data format:
;  01234567
; 0xxxxxxxx1
; 0-Start bit (log 0=+12V)
; 1-Stop bit (log 1=-12V)
;--------------------------------------------------------------------
RS232_SendByte:
		PUSH	BC
		LD	C,A	; keep data
; assume that TX is 1 initially

; Send 'Start' bit
		XOR	A
		CALL	TX_Out

		BIT	0,C
		CALL	TX_Out
		BIT	1,C
		CALL	TX_Out
		BIT	2,C
		CALL	TX_Out
		BIT	3,C
		CALL	TX_Out
		BIT	4,C
		CALL	TX_Out
		BIT	5,C
		CALL	TX_Out
		BIT	6,C
		CALL	TX_Out
		BIT	7,C
		CALL	TX_Out

; Send 'Stop' bit
		LD	A,01h
		OR	A
		CALL	TX_Out

; set TX back to 1
		LD	A,(RamModeReg)
		SET	_TX,A
		LD	(RamModeReg),A

		LD	A,C	; restore data
		POP	BC
		RET

;--------------------------------------------------------------------
TX_Out:
		JR	Z,TX_Out_01
		LD	A,(RamModeReg)
		SET	_TX,A
		OUT	(ModeReg),A
		JR	TX_OutRet
TX_Out_01:
		LD	A,(RamModeReg)
		RES	_TX,A
		OUT	(ModeReg),A
		JR	TX_OutRet
TX_OutRet:
		JP	RS232_Delay2

;--------------------------------------------------------------------
; Z flag is set if active (low level)
RX_LineState:
		LD	(RX_Temp),A	; keep accumulator value
; check RX line
		IN	A,(StatusReg)
		BIT	_RX,A
		LD	A,(RX_Temp)	; restore accumulator value
#if 0
RX_LineState:
		LD	(RX_Temp),A	; keep accumulator value

; detect High-to-Low port transition
		LD	A,(RxStateLineTemp) ; get previous port state
		BIT	_RX,A
		JR	Z,RX_LineStateRetNZ
; check RX line
		IN	A,(StatusReg)
		BIT	_RX,A
		LD	(RxStateLineTemp),A	; remember current port state
		JR	Z,RX_LineStateRetZ	; 
RX_LineStateRetNZ:
		LD	A,01h
		OR	A
		JR	RX_LineStateRet
RX_LineStateRetZ:
		XOR	A
		JR	RX_LineStateRet
; Start pulse detected
RX_LineStateRet:
		IN	A,(StatusReg)
		LD	(RxStateLineTemp),A	; remember current port state

		LD	A,(RX_Temp)	; restore accumulator value
#endif
		RET

;--------------------------------------------------------------------
RS232_ReceiveByteW:
; Wait for start pulse
; check RX line
		IN	A,(StatusReg)
		BIT	_RX,A
		JR	NZ,RS232_ReceiveByteW

RS232_ReceiveByte:
		PUSH	BC
		LD	C,00h
		CALL	RS232_Delay
; check RX line
		IN	A,(StatusReg)
		BIT	_RX,A
		JP	NZ,RX_Error
		CALL	RS232_Delay2

; Get 8 bits
; 0
		IN	A,(StatusReg)
		BIT	_RX,A
		JR	Z,RX_Bit0
		SET	0,C
RX_Bit0:
;		CALL	RS232_Delay
		CALL	RS232_Delay2
; 1
		IN	A,(StatusReg)
		BIT	_RX,A
		JR	Z,RX_Bit1
		SET	1,C
RX_Bit1:
;		CALL	RS232_Delay
		CALL	RS232_Delay2
; 2
		IN	A,(StatusReg)
		BIT	_RX,A
		JR	Z,RX_Bit2
		SET	2,C
RX_Bit2:
;		CALL	RS232_Delay
		CALL	RS232_Delay2
; 3
		IN	A,(StatusReg)
		BIT	_RX,A
		JR	Z,RX_Bit3
		SET	3,C
RX_Bit3:
;		CALL	RS232_Delay
		CALL	RS232_Delay2
; 4
		IN	A,(StatusReg)
		BIT	_RX,A
		JR	Z,RX_Bit4
		SET	4,C
RX_Bit4:
;		CALL	RS232_Delay
		CALL	RS232_Delay2
; 5
		IN	A,(StatusReg)
		BIT	_RX,A
		JR	Z,RX_Bit5
		SET	5,C
RX_Bit5:
;		CALL	RS232_Delay
		CALL	RS232_Delay2
; 6
		IN	A,(StatusReg)
		BIT	_RX,A
		JR	Z,RX_Bit6
		SET	6,C
RX_Bit6:
;		CALL	RS232_Delay
		CALL	RS232_Delay2
; 7
		IN	A,(StatusReg)
		BIT	_RX,A
		JR	Z,RX_Bit7
		SET	7,C
RX_Bit7:
;		CALL	RS232_Delay
		CALL	RS232_Delay2
; Check Stop bit - should be always 1
		IN	A,(StatusReg)
		BIT	_RX,A
		JR	Z,RX_Error

		LD	A,C
RX_Error:
		POP	BC
		RET

;--------------------------------------------------------------------
RS232_Delay2:
		CALL	RS232_Delay
RS232_Delay:
		PUSH	BC
		LD	BC,19h	; 18h..1Ah for 2400 @ 4MHz clock
RS232_Delay01:
		NOP
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,RS232_Delay01
		POP	BC
		RET

;--------------------------------------------------------------------
ShowDelay:
		PUSH	BC
		LD	BC,0Ah
ShowDelay1:
		CALL	RX_LineState
		JR	Z,ShowDelay_Ret
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,ShowDelay1
		LD	A,01h
		OR	A
ShowDelay_Ret:
		POP	BC
		RET

;--------------------------------------------------------------------
HW_Test:
		XOR	A
		SET	_TX,A
		SET	_NotEnableAllRegs,A	; turn off display
; initialize hardware registers
		OUT	(ModeReg),A

		LD	A,'T'
		LD	HL,NR_HW001
		JP	NR_RS232_SendByte
NR_HW001:
		LD	A,'E'
		LD	HL,NR_HW002
		JP	NR_RS232_SendByte
NR_HW002:
		LD	A,'S'
		LD	HL,NR_HW003
		JP	NR_RS232_SendByte
NR_HW003:
		LD	A,'T'
		LD	HL,NR_HW004
		JP	NR_RS232_SendByte
NR_HW004:
		LD	A,'I'
		LD	HL,NR_HW005
		JP	NR_RS232_SendByte
NR_HW005:
		LD	A,'N'
		LD	HL,NR_HW006
		JP	NR_RS232_SendByte
NR_HW006:
		LD	A,'G'
		LD	HL,NR_HW007
		JP	NR_RS232_SendByte
NR_HW007:
		LD	A,'.'
		LD	HL,NR_HW008
		JP	NR_RS232_SendByte
NR_HW008:
		LD	A,'.'
		LD	HL,NR_HW009
		JP	NR_RS232_SendByte
NR_HW009:
		LD	A,'.'
		LD	HL,NR_HW00A
		JP	NR_RS232_SendByte
NR_HW00A:
		LD	A,CR
		LD	HL,NR_HW00B
		JP	NR_RS232_SendByte
NR_HW00B:
		LD	A,LF
		LD	HL,NR_HW00C
		JP	NR_RS232_SendByte
NR_HW00C:
		JP	Begin

;--------------------------------------------------------------------
RamTest:
; initialize hardware registers
; turn on the diagnostics LED
		XOR	A
		SET	_TX,A
		SET	_NotEnableAllRegs,A	; turn off display
		OUT	(ModeReg),A

		XOR	A
		SET	_DiagnosticsLED,A
		OUT	(ModeReg1),A
; Fill RAM
		LD	HL,_RAM
		LD	BC,_RAM_Size
FillCycle:
		LD	(HL),L
		LD	A,(HL)
		CP	L
		JP	NZ,FillError
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,FillCycle
; fill process finished ok

; turn off the diagnostics LED
		XOR	A
		RES	_DiagnosticsLED,A
		OUT	(ModeReg1),A
		JP	RamTestRet

;--------------------------------------------------------------------
IntHandle:
		PUSH	AF
		PUSH	BC
		PUSH	DE
		PUSH	HL
; main

		POP	HL
		POP	DE
		POP	BC
		POP	AF
		RETI

;--------------------------------------------------------------------
; In: HL = Message Data (null-terminated)
RS232_PrintString:
		LD	A,(HL)
		OR	A
		JR	Z,RS232_PrintStringRet
		PUSH	HL
		CALL	RS232_SendByte
		POP	HL
		INC	HL
		JR	RS232_PrintString
RS232_PrintStringRet:
		RET

;--------------------------------------------------------------------
PowerOnMessage:
		DB	CR,LF
		DB	"--------------------------"
		DB	"--------------------------"
		DB	CR,LF
		DB	"LED PANEL 9x152 pixels, 17"
                DB      " characters. Rev. 020413A "
		DB	CR,LF
		DB	"PC Terminal settings: 2400"
		DB	" N 8 1                    "
		DB	CR,LF
		DB	"--------------------------"
		DB	"--------------------------"
		DB	CR,LF
		DB	00h

;--------------------------------------------------------------------
CharTable:
#include chr7x9i.asm
;#include chars7x9.asm

;--------------------------------------------------------------------
;--------------------------------------------------------------------
; THE FOLLOWING PROCEDURES ARE DESIGNED TO WORK WITHOUT MEMORY
;--------------------------------------------------------------------
_NR_TX_Const	EQU	32h	; for 2400 @ 4MHz clock
;--------------------------------------------------------------------
NR_TX_Out:
		JR	Z,NR_TX_Out_01
		XOR	A
		SET	_TX,A
		OUT	(ModeReg),A
		JR	NR_TX_OutRet
NR_TX_Out_01:
		XOR	A
		RES	_TX,A
		OUT	(ModeReg),A
		JR	NR_TX_OutRet
NR_TX_OutRet:
		JP	NR_RS232_Delay2
;--------------------------------------------------------------------
NR_RS232_Delay2:
		LD	DE,_NR_TX_Const
NR_S01:
		NOP
		DEC	DE
		LD	A,D
		OR	E
		JR	NZ,NR_S01
		JP	(HL)

;--------------------------------------------------------------------
NR_RS232_SendByte:
		LD	SP,HL
		LD	C,A	; keep data
; assume that TX is 1 initially

; Send 'Start' bit
		XOR	A
		LD	HL,NR001
		JP	NR_TX_Out
NR001:

		BIT	0,C
		LD	HL,NR002
		JP	NR_TX_Out
NR002:
		BIT	1,C
		LD	HL,NR003
		JP	NR_TX_Out
NR003:
		BIT	2,C
		LD	HL,NR004
		JP	NR_TX_Out
NR004:
		BIT	3,C
		LD	HL,NR005
		JP	NR_TX_Out
NR005:
		BIT	4,C
		LD	HL,NR006
		JP	NR_TX_Out
NR006:
		BIT	5,C
		LD	HL,NR007
		JP	NR_TX_Out
NR007:
		BIT	6,C
		LD	HL,NR008
		JP	NR_TX_Out
NR008:
		BIT	7,C
		LD	HL,NR009
		JP	NR_TX_Out
NR009:

; Send 'Stop' bit
		LD	A,01h
		OR	A
		LD	HL,NR00A
		JP	NR_TX_Out
NR00A:
		LD	A,C	; restore data
		LD	HL,0000h
		ADD	HL,SP
		JP	(HL)

;--------------------------------------------------------------------
FillError:
		XOR	A
		SET	_TX,A
		SET	_NotEnableAllRegs,A	; turn off display
; initialize hardware registers
		OUT	(ModeReg),A

; Sent 'RAM failed' message
		LD	A,'R'
		LD	HL,NR_HW00L
		JP	NR_RS232_SendByte
NR_HW00L:
		LD	A,'A'
		LD	HL,NR_HW00M
		JP	NR_RS232_SendByte
NR_HW00M:
		LD	A,'M'
		LD	HL,NR_HW00N
		JP	NR_RS232_SendByte
NR_HW00N:
		LD	A,' '
		LD	HL,NR_HW00P
		JP	NR_RS232_SendByte
NR_HW00P:
		LD	A,'f'
		LD	HL,NR_HW00Q
		JP	NR_RS232_SendByte
NR_HW00Q:
		LD	A,'a'
		LD	HL,NR_HW00R
		JP	NR_RS232_SendByte
NR_HW00R:
		LD	A,'i'
		LD	HL,NR_HW00S
		JP	NR_RS232_SendByte
NR_HW00S:
		LD	A,'l'
		LD	HL,NR_HW00T
		JP	NR_RS232_SendByte
NR_HW00T:
		LD	A,'e'
		LD	HL,NR_HW00U
		JP	NR_RS232_SendByte
NR_HW00U:
		LD	A,'d'
		LD	HL,NR_HW00V
		JP	NR_RS232_SendByte
NR_HW00V:
		LD	A,CR
		LD	HL,NR_HW00W
		JP	NR_RS232_SendByte
NR_HW00W:
		LD	A,LF
		LD	HL,NR_HW00X
		JP	NR_RS232_SendByte
NR_HW00X:
		JP	CriticalError	

RamTestRet:
; Send 'RAM OK' message
		LD	A,'R'
		LD	HL,NR_HW00D
		JP	NR_RS232_SendByte
NR_HW00D:
		LD	A,'A'
		LD	HL,NR_HW00E
		JP	NR_RS232_SendByte
NR_HW00E:
		LD	A,'M'
		LD	HL,NR_HW00F
		JP	NR_RS232_SendByte
NR_HW00F:
		LD	A,' '
		LD	HL,NR_HW00G
		JP	NR_RS232_SendByte
NR_HW00G:
		LD	A,'O'
		LD	HL,NR_HW00H
		JP	NR_RS232_SendByte
NR_HW00H:
		LD	A,'K'
		LD	HL,NR_HW00I
		JP	NR_RS232_SendByte
NR_HW00I:
		LD	A,CR
		LD	HL,NR_HW00J
		JP	NR_RS232_SendByte
NR_HW00J:
		LD	A,LF
		LD	HL,NR_HW00K
		JP	NR_RS232_SendByte
NR_HW00K:

		JP	Begin1		; if RAM_Test completed successfully

;--------------------------------------------------------------------
; Clears Display Memory
ClearScreen:
		PUSH	HL
		PUSH	DE
		PUSH	BC
		LD	HL,_VideoRAM
		LD	BC,_VideoRAM_Size
		LD	D,00h
ClearScreen01:
		LD	(HL),D
		INC	HL
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,ClearScreen01
		POP	BC
		POP	DE
		POP	HL
		RET

;--------------------------------------------------------------------
; Fills Display Memory (Turn all pixels ON)
SetScreen:
		PUSH	HL
		PUSH	DE
		PUSH	BC
#if 0
		LD	HL,_VideoRAM
		LD	DE,_VideoRAM+1
		LD	BC,_VideoRAM_Size
		LD	(HL),0FFh
		LDIR
#else
		LD	HL,_VideoRAM
		LD	BC,_VideoRAM_Size
		LD	D,0FFh
SetScreen01:
		LD	(HL),D
		INC	HL
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,SetScreen01
#endif
		POP	BC
		POP	DE
		POP	HL
		RET

;--------------------------------------------------------------------
CriticalError:
		DI
; turn off the display and turn on diagnostics LED
		XOR	A
		SET	_NotEnableAllRegs,A
		OUT	(ModeReg),A

		XOR	A
		SET	_DiagnosticsLED,A
		OUT	(ModeReg1),A

; some delay:
		LD	BC,2000h
CriticalError01:
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,CriticalError01

; turn off the diagnostics LED
		XOR	A
		RES	_DiagnosticsLED,A
		OUT	(ModeReg1),A

; some delay:
		LD	BC,3000h
CriticalError02:
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,CriticalError02

		JP	CriticalError
;--------------------------------------------------------------------

		END
