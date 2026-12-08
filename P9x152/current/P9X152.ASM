; ------------------------
; LED PANEL 9*152 Project
; ------------------------
; Date: Apr 21, 2002 Rev.A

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
_CharTableSize		EQU	_CharSizeY
_CharInterval		EQU	1
_PanelSizeInChars	EQU	_ScreenSizeX/(_CharSizeX+_CharInterval)
;20	;24*5/(5+1)=20; (_ScreenSizeX/(_CharSizeX+_CharInterval))

_VideoRAM		EQU	09000h
; (!) Note: assembler cannot calculate the following expression (commented)
_VideoRAM_Size		EQU	140 ;_ScreenSizeX_Bytes*_ScreenSizeY

; 

;_VirtualScreenSizeX	EQU	(256*5)
_VirtualScrSizeX_Bytes	EQU	256	;(_ScreenSizeX+7)/8
_VirtualScreenSizeY	EQU	9
_VirtualScreenRAM	EQU	0A000h
; Error codes:
_EE_NoAckError		EQU	01h

EEPROM_Buffer		EQU	0E000h
_EEPROM_Size		EQU	1024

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
_NotSDA_OUT		EQU	1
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

#if (_CharSizeX+_CharInterval)==9
; 152/9=17 chars per screen
_CharBufferLength	EQU	17
#endif
#if (_CharSizeX+_CharInterval)==8
; 152/8=19 chars per screen
_CharBufferLength	EQU	19
#endif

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
_Timeout1sec		EQU	2244	; for switching screens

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
RunningStringToDisplay	EQU	_RAM+400h	; for 256 chars+40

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
HexValue		EQU	_RAM+0A0h
Flag			EQU	_RAM+0A1h
_Success		EQU	0

EE_Address		EQU	_RAM+0A2h
EE_AddressL		EQU	EE_Address+0
EE_AddressH		EQU	EE_Address+1
EE_DataL		EQU	_RAM+0A4h
EE_Command		EQU	_RAM+0A5h
ByteCounter		EQU	_RAM+0A6h
ErrorCode		EQU	_RAM+0A7h

;--------------------------------------------------------------------
; Entry point
Start:
		DI			; disable interrupts
		JP	HW_Test		; If success then returns to Begin
Begin:
		JP	RamTest		; returns to Begin1
Begin1:
		DI
		LD	SP,_Stack
		CALL	PowerOnInit
#if 0
; test
aaa:
	CALL	Delay10ms
	CALL	DiagLED_On
	CALL	Delay10ms
	CALL	DiagLED_Off
	JR	aaa

	LD	A,(RamModeReg1)
	CALL	DisplayHexValue
	CALL	RS232_ReceiveByteW
	LD	(ErrorCode),A
;	CALL	DisplayHexValue
	LD	A,(ErrorCode)
	CP	'1'
	JR	Z,Key1
	CP	'2'
	JR	Z,Key2
	CP	'3'
	JR	Z,Key3
	CP	'4'
	JR	Z,Key4
	CP	'5'
	JR	Z,Key5
	CP	'6'
	JR	Z,Key6
	JR	aaa
Key1:
	CALL	EE_SetData
	JR	aaa
Key2:
	CALL	EE_ResetData
	JR	aaa
Key3:
	CALL	EE_SetClock
	JR	aaa
Key4:
	CALL	EE_ResetClock
	JR	aaa
Key5:
        	LD	A,(RamModeReg1)
		SET	_DiagnosticsLED,A	; turn the LED on
		LD	(RamModeReg1),A
		OUT	(ModeReg1),A
	JR	aaa
Key6:
        	LD	A,(RamModeReg1)
		RES	_DiagnosticsLED,A	; turn the LED on
		LD	(RamModeReg1),A
		OUT	(ModeReg1),A
	JR	aaa

	LD	A,0ffh
	CALL	SendEE_Command
	JR	aaa
#endif

#if 0
;	CALL	EE_SetClock
;	CALL	EE_ResetClock
;	CALL	EE_SetData
;	CALL	EE_ResetData
;	JR	aaa

	LD	A,03h
	LD	(EE_AddressH),A
	LD	A,0FEh
	LD	(EE_AddressL),A
	LD	A,0AAh
	LD	(EE_DataL),A
	CALL	WriteByteToEE
	LD	A,(EE_DataL)
	CALL	DisplayHexValue

	LD	A,0FFh
	LD	(EE_AddressL),A
	LD	A,055h
	LD	(EE_DataL),A
	CALL	WriteByteToEE
	LD	A,(EE_DataL)
	CALL	DisplayHexValue
#endif

#if 0
	LD	A,00h
	LD	(EE_AddressL),A
	CALL	ReadByteFromEE
	LD	A,(EE_DataL)
	CALL	DisplayHexValue
	LD	A,01h
	LD	(EE_AddressL),A
	CALL	ReadByteFromEE
	LD	A,(EE_DataL)
	CALL	DisplayHexValue
 JR	$
;	JR	aaa
;	IN	A,(StatusReg)
;	CALL	DisplayHexValue
;	JR	aaa

; call EE_NoAckError
#endif


	 	CALL	ClearScreen

		LD	A,00
		LD	(GR_X_CharPosition),A
		LD	A,00h
		LD	(GR_Y_CharPosition),A

		LD	HL,PowerOnMessage
		CALL	RS232_PrintString

; clear char counter
		CALL	ClearCharBuffer
		CALL	ClearUserBuffers

		LD	A,_AlternateMode
		LD	(UserSelectedMode),A

		LD	HL,WelcomeString
		CALL	PrintString

		CALL	ReadEEPROM_Data
Start2:
		CALL	ShowDelay
		JR	Z,Start2a	; if RS232 active
		CALL	ModeProcess
		CALL	RefreshLine
		CALL	RX_LineState
		JR	Z,Start2a	; if RS232 active
		JP	Start2
Start2a:	CALL	UserDialogue
		JP	Start2


;--------------------------------------------------------------------
HardLED_Test:
		CALL	SetScreen
HardLED_Test2:
		CALL	ShowDelay
		JR	Z,HardLED_TestRet	; if RS232 active
		CALL	RefreshLine
		CALL	HardLED_TestProc
		CALL	RX_LineState
		JR	Z,HardLED_TestRet	; if RS232 active
		JP	Start2
HardLED_TestRet:
		RET
;--------------------------------------------------------------------
HardLED_TestProc:
		LD	HL,TimeCounter
		DEC	(HL)
		LD	A,(HL)
;		AND	0Fh
;		JR	NZ,HardLED_TestProcRet
		BIT	0,(HL)
		JR	Z,HardLED_TestProcRes
; set
		CALL	SetScreen
		JR	HardLED_TestProcRet
HardLED_TestProcRes:
		CALL	ClearScreen
		JR	HardLED_TestProcRet
HardLED_TestProcRet:
		RET

;--------------------------------------------------------------------
; Processess automatic switch to display string #1 or #2 one by one
; Works only for Alternate Mode
ModeProcess:
		PUSH	HL
		PUSH	DE
		PUSH	AF
; check mode
		LD	A,(UserSelectedMode)
		CP	_AlternateMode
		JR	NZ,ModeProcessNxt	; current mode is different

; decrement time
		LD	HL,TimeCounter
		DEC	(HL)
		LD	A,(HL)
		CP	0FFh
		JR	NZ,ModeProcess0a
		INC	HL
		DEC	(HL)
		LD	A,(HL)
		CP	0FFh
		JR	NZ,ModeProcess0a
		INC	HL
		DEC	(HL)
ModeProcess0a:
; check for zero
		LD	HL,TimeCounter
		LD	A,(HL)
		INC	HL
		OR	(HL)
		INC	HL
		OR	(HL)
		JR	NZ,ModeProcessRet
; timeout occured
; Reload time counter
		LD	HL,TimeCounter
		LD	A,(SwitchTimeoutValue)
		LD	(HL),A
		INC	HL
		LD	A,(SwitchTimeoutValue+1)
		LD	(HL),A
		INC	HL
		LD	A,(SwitchTimeoutValue+2)
		LD	(HL),A

; check which string to display
		LD	A,(StringToDisplay)
		CP	00h
		JR	NZ,ModeProcess01
ModeProcess00:
; Display first string
		CALL	TurnDisplayOff
		CALL	HomeCommand

	 	CALL	ClearScreen

		LD	HL,UserString01
		CALL	BufAlignLeft
		LD	HL,CharBufferL
		CALL	PrintString

; prepare next string for the next time
		LD	A,01h
		LD	(StringToDisplay),A
		JR	ModeProcessRet
ModeProcess01:
; check which string to display
		LD	A,(StringToDisplay)
		CP	01h
		JR	NZ,ModeProcess02

; Display second string
		CALL	TurnDisplayOff
		CALL	HomeCommand
	 	CALL	ClearScreen

		LD	HL,UserString02
		CALL	BufAlignLeft
		LD	HL,CharBufferL
		CALL	PrintString

; prepare next string for the next time
		LD	A,00h
		LD	(StringToDisplay),A
		JR	ModeProcessRet
ModeProcess02:
; wrong string number - initialize it
		XOR	A
		LD	(StringToDisplay),A
		JP	ModeProcess00
ModeProcessNxt:
; check mode
		LD	A,(UserSelectedMode)
		CP	_RunningMode
		JR	NZ,ModeProcessRet	; current mode is different
		CALL	RunningModeRealtime
ModeProcessRet:
		POP	AF
		POP	DE
		POP	HL
		RET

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
; Places bitmap of required (in A) character in VirtualScreenRAM
; In: 
; (VR_X_CharPosition):byte within 0.._VirtualScreenSizeX, 
; (VR_Y_CharPosition):byte within 0.._VirtualScreenSizeY
; A: char code
VR_PutCharXY:
		PUSH	HL
		PUSH	DE
		PUSH	BC
; Calculate beginning VRAM address
; Addr=(VR_X_CharPosition)/8+(VR_Y_CharPosition)*_VirtualScrSizeX_Bytes

; remember char code
		LD	(CharCode),A

; check for range
;		LD	A,(VR_X_CharPosition+0)
;		SUB	(_VirtualScrSizeX+1)
;		JP	NC,VR_PutCharXY_OutOfRange

;		LD	A,(VR_Y_CharPosition)
;		SUB	(_VirtualScreenSizeY+1)
;		JP	NC,VR_PutCharXY_OutOfRange

; div 8
#if 1
		LD	A,(VR_X_CharPosition+0)	; LOW
		RRCA
		RRCA
		RRCA
		AND	1Fh
		LD	E,A

		LD	A,(VR_X_CharPosition+1)	; HIGH
		RRCA
		RRCA
		RRCA
		LD	H,A
		AND	1Fh
		LD	D,A

		LD	A,H
		AND	0E0h
		OR	E
		LD	E,A
#else
	LD	D,00h
	LD	E,00h
#endif

#if 0
		LD	HL,_VideoRAM
#else
		LD	HL,_VirtualScreenRAM
#endif
		ADD	HL,DE
		LD	(VRAM_Pointer),HL	;*


; +(VR_Y_CharPosition)*_VirtualScrSizeX_Bytes
; assume _ScreenSizeX_Bytes=256 

;		LD	A,(VR_Y_CharPosition)
;		LD	E,00h
;		LD	D,A

;		LD	HL,(VRAM_Pointer)	;*
;		ADD	HL,DE
;		LD	(VRAM_Pointer),HL	;*
; finished VRAM address calculations

; calculate bit masks
		LD	A,(VR_X_CharPosition+0)
		CALL	GetBitMask
		LD	A,H
		LD	(BitMaskH),A
		LD	A,L
		LD	(BitMaskL),A


		LD	A,(CharCode)
#if _CharTableSize==9
; assume that _CharTableSize = 9
		LD	L,A
		LD	H,00h
		LD	D,H
		LD	E,L

		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2

		ADD	HL,DE
#else
	ERROR
#endif
		LD	DE,CharTable
		ADD	HL,DE
; now we have char address
		LD	D,H
		LD	E,L

		LD	HL,(VRAM_Pointer)
;	LD	HL,_VideoRAM
#if 0
		LD	BC,_ScreenSizeX_Bytes
#else
		LD	BC,_VirtualScrSizeX_Bytes
#endif
		LD	A,_CharSizeY
		LD	(TempCounter),A

; Placing character (its bitmap) to VirtualScreenRAM
VrPutCharXY_01:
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
		JR	NZ,VrPutCharXY_01

; Go to the next position X
;		LD	A,(VR_X_CharPosition)
;		ADD	A,_CharSizeX+_CharInterval
;		SUB	(_VirtualScreenSizeX+1)
;		JR	NC,VR_PutCharXY_OutOfRange1
		
; update X position
		PUSH	HL
		PUSH	DE
		LD	HL,(VR_X_CharPosition)
		LD	DE,_CharSizeX+_CharInterval
		ADD	HL,DE
		LD	(VR_X_CharPosition),HL
		POP	DE
		POP	HL
		JR	VR_PutCharXY_Ret
VR_PutCharXY_OutOfRange1:
; reset position
		XOR	A
		LD	(VR_X_CharPosition+0),A
		LD	(VR_X_CharPosition+1),A
		JR	VR_PutCharXY_Ret

VR_PutCharXY_OutOfRange:
; do nothing
		JR	VR_PutCharXY_Ret
VR_PutCharXY_Ret:
		POP	BC
		POP	DE
		POP	HL
		RET

;--------------------------------------------------------------------
; Update RealScreen based on X position (ShiftPosition) inside VirtualScreen
UpdateRealScreen:
		PUSH	HL
		PUSH	DE
		PUSH	BC

; Calculate beginning VRAM address based on ShiftPosition
; Addr=(ShiftPosition)/8

; check for range
;$$$
; div 8
#if 1
		LD	HL,(ShiftPosition)
		LD	A,L	; LOW
		RRCA
		RRCA
		RRCA
		AND	1Fh
		LD	E,A

		LD	A,H	; HIGH
		RRCA
		RRCA
		RRCA
		LD	H,A
		AND	1Fh
		LD	D,A

		LD	A,H
		AND	0E0h
		OR	E
		LD	E,a
#else
	LD	D,00h
	LD	E,00h
#endif

		LD	HL,_VirtualScreenRAM
		ADD	HL,DE
		LD	(VirtScreenTempPointer),HL

; set RealScreen Address
		LD	HL,_VideoRAM
		LD	(VRAM_TempPointer),HL	;*
;		LD	(VRAM_Pointer),HL

; finished VRAM address calculations

		LD	A,_ScreenSizeX_Bytes
		LD	(TempX_Counter),A

; calculate table jump address
		LD	HL,CopyV2R_Table
		LD	A,(ShiftPosition+0)	; LOW
		AND	07h
		LD	E,A
		LD	D,00
; HL=HL+(table record size=3)
		ADD	HL,DE
		ADD	HL,DE
		ADD	HL,DE
		LD	(JumpVector),HL

; to avoid blinking or random active LED line
		CALL	TurnDisplayOff

UpdateRealScreen00:
		LD	HL,(VRAM_TempPointer)
		LD	(VRAM_Pointer),HL
		LD	HL,(VirtScreenTempPointer)
		LD	(VirtScreenPointer),HL

		LD	A,_CharSizeY
		LD	(TempCounter),A

UpdateRealScreen01:
		LD	DE,(VirtScreenPointer)
		LD	HL,(VRAM_Pointer)
		CALL	CopyV2R

; update VRAM pointers
;		LD	HL,(VRAM_Pointer)
		LD	BC,_ScreenSizeX_Bytes
		ADD	HL,BC	; select next address in VideoRAM
		LD	(VRAM_Pointer),HL

#if 0
		LD	HL,(VirtScreenPointer)
		LD	BC,256	; SizeX
		ADD	HL,BC	; select next address in VirtualScreen
		LD	(VirtScreenPointer),HL
#else
; assume that _SizeX = 256
		LD	A,(VirtScreenPointer+1)
		INC	A
		LD	(VirtScreenPointer+1),A
#endif

		LD	A,(TempCounter)
		DEC	A
		LD	(TempCounter),A
		JR	NZ,UpdateRealScreen01
; continue to update next character position
		LD	HL,(VRAM_TempPointer)
		INC	HL
		LD	(VRAM_TempPointer),HL

		LD	HL,(VirtScreenTempPointer)
		INC	HL
		LD	(VirtScreenTempPointer),HL

		LD	A,(TempX_Counter)
		DEC	A
		LD	(TempX_Counter),A
		JR	NZ,UpdateRealScreen00
		
;		JR	UpdateRealScreenRet
UpdateRealScreenRet:
		POP	BC
		POP	DE
		POP	HL
		RET

;--------------------------------------------------------------------
CopyV2R:
		LD	(TempHL),HL	; keep HL
		LD	HL,(JumpVector)
		PUSH	HL
		LD	HL,(TempHL)	; restore HL
		RET	; (HL)

CopyV2R_Table:
		JP	CopyV2R0
		JP	CopyV2R1
		JP	CopyV2R2
		JP	CopyV2R3
		JP	CopyV2R4
		JP	CopyV2R5
		JP	CopyV2R6
		JP	CopyV2R7
		NOP
;--------------------------------------------------------------------
#if 1
CopyV2R0:
		LD	A,(DE)
		LD	(HL),A
		RET
CopyV2R1:
		INC	DE
		LD	A,(DE)
		RRCA
		AND	80h
		LD	B,A
		DEC	DE
		LD	A,(DE)
		RRCA
		AND	07Fh
		OR	B
		LD	(HL),A
		RET
CopyV2R2:
		INC	DE
		LD	A,(DE)
		RRCA
		RRCA
		AND	0C0h
		LD	B,A
		DEC	DE
		LD	A,(DE)
		RRCA
		RRCA
		AND	03Fh
		OR	B
		LD	(HL),A
		RET
CopyV2R3:
		INC	DE
		LD	A,(DE)
		RRCA
		RRCA
		RRCA
		AND	0E0h
		LD	B,A
		DEC	DE
		LD	A,(DE)
		RRCA
		RRCA
		RRCA
		AND	01Fh
		OR	B
		LD	(HL),A
		RET
CopyV2R4:
		INC	DE
		LD	A,(DE)
		RRCA
		RRCA
		RRCA
		RRCA
		AND	0F0h
		LD	B,A
		DEC	DE
		LD	A,(DE)
		RRCA
		RRCA
		RRCA
		RRCA
		AND	00Fh
		OR	B
		LD	(HL),A
		RET
CopyV2R5:
		INC	DE
		LD	A,(DE)
		RLCA
		RLCA
		RLCA
		AND	0F8h
		LD	B,A
		DEC	DE
		LD	A,(DE)
		RLCA
		RLCA
		RLCA
		AND	007h
		OR	B
		LD	(HL),A
		RET
CopyV2R6:
		INC	DE
		LD	A,(DE)
		RLCA
		RLCA
		AND	0FCh
		LD	B,A
		DEC	DE
		LD	A,(DE)
		RLCA
		RLCA
		AND	003h
		OR	B
		LD	(HL),A
		RET
CopyV2R7:
		INC	DE
		LD	A,(DE)
		RLCA
		AND	0FEh
		LD	B,A
		DEC	DE
		LD	A,(DE)
		RLCA
		AND	001h
		OR	B
		LD	(HL),A
		RET
#endif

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
#if (_CharSizeX+_CharInterval)==9
	ERROR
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

		IN	A,(StatusReg)
		BIT	_RX,A
		JR	Z,RefreshLineRet	; if RS232 active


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

RefreshLineRet:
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
		SET	_NotEnableSelect,A
		SET	_NotEnableAllRegs,A	; turn off display
		LD	(RamModeReg),A

		LD	A,(1<<_DiagnosticsLED)
		LD	(RamModeReg1),A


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
		LD	A,15
		LD	(IndicationTime),A
		CALL	UpdateTimeVar

; Set default shift speed
		LD	A,06
		LD	(SpeedValue),A
		CALL	UpdateSpeedVar
; set operation mode

		LD	A,_TestMode
		LD	(UserSelectedMode),A

		RET

;--------------------------------------------------------------------
; some useful codes:
_Backspace		EQU	08h
_Enter			EQU	0Dh
_ESC			EQU	1Bh
_TAB			EQU	09h
_BELL			EQU	07h

;--------------------------------------------------------------------
ClearCharBuffer:
		PUSH	HL
		PUSH	DE
		PUSH	BC
		LD	HL,CharBuffer
		LD	DE,(CharBuffer+1)
		LD	BC,_CharBufferLength
		LD	(HL),00h
		LDIR

; clear chars counter
		XOR	A
		LD	(NumberOfCharsEntered),A

		POP	BC
		POP	DE
		POP	HL
		RET

;--------------------------------------------------------------------
ClearUserBuffers:
		PUSH	HL
		PUSH	DE
		PUSH	BC

; clear user string area #1
		LD	HL,UserString01
		LD	DE,(UserString01+1)
		LD	BC,_CharBufferLength
		LD	(HL),00h
		LDIR

; clear user string area #2
		LD	HL,UserString02
		LD	DE,(UserString02+1)
		LD	BC,_CharBufferLength
		LD	(HL),00h
		LDIR

; clear running string area
		LD	HL,RunningString
		LD	DE,(RunningString+1)
		LD	BC,_RunningStringLength
		LD	(HL),00h
		LDIR

; clear running string area 1
		LD	HL,RunningStringToDisplay
		LD	DE,(RunningStringToDisplay+1)
		LD	BC,_RunningStringLength
		LD	(HL),00h
		LDIR

; clear chars counters
		XOR	A
		LD	(LengthOfString01),A
		LD	(LengthOfString02),A
		LD	(LengthOfRunningString),A

		POP	BC
		POP	DE
		POP	HL
		RET

#if 1
;--------------------------------------------------------------------
ProcessChar:
		PUSH	HL
		PUSH	DE
		PUSH	BC
		LD	C,A
		LD	A,(NumberOfCharsEntered)
		LD	E,A
		LD	D,0

; Check for validity
		LD	A,C
		CP	' '
		JR	C,ProcessChar01
;		LD	A,C
		CP	'~'
		JP	NC,ProcessChar02
; check if language is Russian then convert English letters to Russian
		LD	A,(LanguageMode)
		CP	_English
		JR	Z,ProcessChar00
; convert
		LD	A,C
		CALL	Convert_EN2RU
		LD	C,A
ProcessChar00:
; valid English letters
; placing char to buffer
; check if space is available
		LD	A,E
		INC	A
		PUSH	BC
		LD	B,A
		LD	A,(CharBufferLength)
		INC	A
		LD	C,A
		LD	A,B
		SUB	C	; _CharBufferLength+1
		POP	BC
		JP	NC,ProcessChar03	; overflow

		LD	A,C
		LD	HL,CharBuffer
		ADD	HL,DE
		LD	(HL),A

		INC	E

		CALL	RS232_SendByte
		JP	ProcessCharRet
; check for special keys
ProcessChar01:
		LD	A,C
		CP	_ESC
		JR	NZ,ProcessChar01A
; ESC - clear all entered string
		JP	ProcessCharRet
ProcessChar01A:
;		LD	A,C
		CP	_Enter
		JR	NZ,ProcessChar01B
; ENTER - finish entering code and return to display mode
; place zero to indicate the end of data
		LD	HL,CharBuffer
		ADD	HL,DE
		LD	(HL),00h

	 	CALL	ClearScreen

; check current mode
;		PUSH	BC
;		LD	B,A	; keep accumulator
		LD	A,(UserSelectedMode)
		CP	_RunningMode
;		LD	A,B	; restore accumulator
;		POP	BC
		JP	Z,ProcessCharRet	; do nothing if RunningMode

		LD	A,00
		LD	(GR_X_CharPosition),A
		LD	A,00h
		LD	(GR_Y_CharPosition),A

		LD	HL,CharBuffer
		CALL	BufAlignLeft
		LD	HL,CharBufferL
		CALL	PrintString
		JR	ProcessCharRet

ProcessChar01B:
;		LD	A,C
		CP	_TAB
		JR	NZ,ProcessChar01C
; Switch Russian<>English
		LD	A,(LanguageMode)
		SUB	_English
		JR	Z,ProcessChar01B_EN
; switch to English
		LD	A,_English
		LD	(LanguageMode),A
; single bell
		LD	A,_BELL
		CALL	RS232_SendByte
		JR	ProcessCharRet
; switch to Russian
ProcessChar01B_EN:		
		LD	A,_Russian
		LD	(LanguageMode),A
; double bell
		LD	A,_BELL
		CALL	RS232_SendByte
		CALL	RS232_SendByte
		JR	ProcessCharRet
ProcessChar01C:
;		LD	A,C
		CP	_Backspace
		JR	NZ,ProcessChar01D
;
		LD	A,E	; NumberOfCharsEntered
		OR	A
		JR	Z,ProcessChar01C1	; empty buffer
		DEC	E
		LD	A,_Backspace
		CALL	RS232_SendByte
		LD	A,' '
		CALL	RS232_SendByte
		LD	A,_Backspace
		CALL	RS232_SendByte
		JR	ProcessCharRet
ProcessChar01C1:
		JR	ProcessCharRet
ProcessChar01D:
;		LD	A,C
		JR	ProcessCharRet
ProcessChar02:
;		LD	A,C
		JR	ProcessCharRet
ProcessChar03:
; do nothing
		LD	A,'E'
		CALL	RS232_SendByte
		LD	A,'R'
		CALL	RS232_SendByte
		LD	A,'R'
		CALL	RS232_SendByte

		LD	A,_Backspace
		CALL	RS232_SendByte
		CALL	RS232_SendByte
		CALL	RS232_SendByte

		LD	A,' '
		CALL	RS232_SendByte
		CALL	RS232_SendByte
		CALL	RS232_SendByte

		LD	A,_Backspace
		CALL	RS232_SendByte
		CALL	RS232_SendByte
		CALL	RS232_SendByte

		JR	ProcessCharRet
ProcessCharRet:
		LD	A,E
		LD	(NumberOfCharsEntered),A
		LD	A,C	; restore accumulator

		POP	BC
		POP	DE
		POP	HL
		RET
#endif

;--------------------------------------------------------------------
; Align characters to the left side of the panel (add some spaces if possible)
BufAlignLeft:
		PUSH	HL
		PUSH	DE
		PUSH	BC

		LD	DE,CharBufferL
		LD	BC,_CharBufferLength
		LDIR
		LD	HL,CharBufferL

		LD	C,_PanelSizeInChars
BufAlignLeft01:
		LD	A,(HL)
		OR	A
		JR	Z,BufAlignLeft03
; continue to the next symbol in buffer
		INC	HL
		DEC	C
		JR	Z,BufAlignLeftRet	; nothing to do - buffer is full
		JR	BufAlignLeft01
; fill remaining buffer with spaces
BufAlignLeft03:
		LD	(HL),' '
		INC	HL
		DEC	C
		JR	NZ,BufAlignLeft03	; fill remaining with spaces
		LD	(HL),00h		; fill the last byte (EOL)
		JR	BufAlignLeftRet
BufAlignLeftRet:
		POP	BC
		POP	DE
		POP	HL
		RET

#if 1
;--------------------------------------------------------------------
DOS2WIN:
		PUSH	HL
		PUSH	DE
		LD	E,A
; check range 080h.. 0FFh
		SUB	080h
		JR	C,DOS2WIN_01	; out of range

		LD	HL,DOS2WIN_Table
		LD	A,E
		SUB	080h
		LD	E,A
		LD	D,0
		ADD	HL,DE
		LD	A,(HL)		; get value from table
		JR	DOS2WIN_Ret

DOS2WIN_01:
		LD	A,E
		JR	DOS2WIN_Ret

DOS2WIN_Ret:
		POP	DE
		POP	HL
		RET
;--------------------------------------------------------------------
DOS2WIN_Table:
#include dos2win.asm
#endif

;--------------------------------------------------------------------
Convert_EN2RU:
		PUSH	HL
		PUSH	DE
		LD	E,A
; check range ' '.. 7Fh
		SUB	' '
		JR	C,Convert_EN2RU_01	; out of range
		LD	A,E
		SUB	7Fh
		JR	NC,Convert_EN2RU_01	; out of range

		LD	HL,Key2Ru_Table		;Table_EN2RU
		LD	A,E
		SUB	' '
		LD	E,A
		LD	D,0
		ADD	HL,DE
		LD	A,(HL)		; get value from table
		JR	Convert_EN2RU_Ret

Convert_EN2RU_01:
		LD	A,E
		JR	Convert_EN2RU_Ret

Convert_EN2RU_Ret:
		POP	DE
		POP	HL
		RET
;--------------------------------------------------------------------
Key2Ru_Table:
; 20..7Fh
#include d_key2ru.asm

;--------------------------------------------------------------------
UserMenu:
		DB	CR,LF
		DB	"Displaying Mode: OFF"

		DB	CR,LF
		DB	"------------------------"
		DB	CR,LF

		DB	"-Выберите режим работы:-",CR,LF
		DB	"1: Чередование 2-х строк",CR,LF
		DB	"2: Бегущая строка       "
		DB	CR,LF

		DB	"------------------------"
		DB	CR,LF

;		DB	"*---5----0----5----0---*"
;		DB	"------------------------"
;		DB	CR,LF

;		DB	"- Введите сообщение:   -"
;		DB	"------------------------"
;		DB	CR,LF

		DB	0

;--------------------------------------------------------------------
AlternateModeMenu1:
#if (_CharSizeX+_CharInterval)==8
; 152/8=19 chars per screen
		DB	"-------------------"
		DB	CR,LF

		DB	"- Строка №1:      -",CR,LF
		DB	"*---5----0----5----"
#endif
#if (_CharSizeX+_CharInterval)==9
; 152/9=17 chars per screen
		DB	"-----------------"
		DB	CR,LF

		DB	"- Строка №1:    -",CR,LF
		DB	"*---5----0----5--"
#endif
		DB	CR,LF
		DB	0

;--------------------------------------------------------------------
AlternateModeMenu2:
#if (_CharSizeX+_CharInterval)==8
; 152/8=19 chars per screen
		DB	"-------------------"
		DB	CR,LF

		DB	"- Строка №2:      -",CR,LF
		DB	"*---5----0----5----"
#endif
#if (_CharSizeX+_CharInterval)==9
; 152/9=17 chars per screen
		DB	"-----------------"
		DB	CR,LF

		DB	"- Строка №2:    -",CR,LF
		DB	"*---5----0----5--"
#endif
		DB	CR,LF
		DB	0

;--------------------------------------------------------------------
RunningModeMenu:
		DB	CR,LF

		DB	"- Введите бегущую строку: -",CR,LF
#if (_CharSizeX+_CharInterval)==8
; 152/8=19 chars per screen
		DB	"*---5----0----5----",CR,LF
#endif
#if (_CharSizeX+_CharInterval)==9
; 152/9=17 chars per screen
		DB	"*---5----0----5--",CR,LF
#endif
		DB	0

;--------------------------------------------------------------------
SetIndicTimeMenu:
		DB	CR,LF

		DB	"Set indication time"
		DB	" (in seconds) [1..99]:",CR,LF
		DB	0

;--------------------------------------------------------------------
SetSpeedMenu:
		DB	CR,LF

		DB	"Set run speed [1..10]:",CR,LF
		DB	0

;--------------------------------------------------------------------
DisplayModeMessage:
		DB	CR,LF
		DB	"Displaying Mode: ON",0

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
		LD	BC,0005h	;	0Ah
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
		SET	_NotEnableSelect,A	; turn off display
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
; Set graphics position to zero
HomeCommand:
		PUSH	AF
; check mode
		LD	A,(UserSelectedMode)
		CP	_RunningMode
		JR	NZ,HomeCommand01
; this is virtual screen
		LD	A,00
		LD	(VR_X_CharPosition+0),A
		LD	(VR_X_CharPosition+1),A
		LD	A,00h
		LD	(VR_Y_CharPosition),A
		JR	HomeCommandRet
HomeCommand01:
; check mode
		LD	A,(UserSelectedMode)
		CP	_AlternateMode
		JR	NZ,HomeCommand02
; this is real screen
HomeCommand01a:
		LD	A,00
		LD	(GR_X_CharPosition),A
		LD	A,00h
		LD	(GR_Y_CharPosition),A
		JR	HomeCommandRet
HomeCommand02:
		LD	A,(UserSelectedMode)
		CP	_TestMode
		JR	NZ,HomeCommandRet
		JR	HomeCommand01a
HomeCommandRet:
		POP	AF
		RET

;--------------------------------------------------------------------
; In: HL = Message Data (null-terminated)
PrintString:
		PUSH	BC
#if 1
; for normal string order
		JR	PrintString02
PrintString01:
		INC	HL
PrintString02:
		LD	A,(HL)
		OR	A
		JR	Z,PrintStringRet
; convert char to the code suitable for bitmap table lookup
		CALL	DOS2WIN
; check where to place result data depending on the mode
		PUSH	BC
		LD	B,A	; keep accumulator
		LD	A,(UserSelectedMode)
		CP	_AlternateMode
		LD	A,B	; restore accumulator
		POP	BC
		JR	NZ,PrintString04x
		CALL	GR_PutCharXY	; use Real Screen
		JR	PrintString01
PrintString04x:
		PUSH	BC
		LD	B,A	; keep accumulator
		LD	A,(UserSelectedMode)
		CP	_TestMode
		LD	A,B	; restore accumulator
		POP	BC
		JR	NZ,PrintString04
		CALL	GR_PutCharXY	; use Real Screen
		JR	PrintString01
PrintString04:
		PUSH	BC
		LD	B,A	; keep accumulator
		LD	A,(UserSelectedMode)
		CP	_RunningMode
		LD	A,B	; restore accumulator
		POP	BC
		JR	NZ,PrintStringRet		; do nothing if wrong mode
		CALL	VR_PutCharXY	; use Virtual Screen
		JR	PrintString01
#endif
#if 0
; for normal string order
PrintString00:
		LD	A,(HL)
		OR	A
		JR	Z,PrintStringRet
		CALL	GR_PutCharXY
		INC	HL
		JR	PrintString00
		CALL	DiagLED_On
#endif
PrintStringRet:
		POP	BC
		RET

WelcomeString:
#if (_CharSizeX+_CharInterval)==8
; 152/8=19 chars per screen
;		DB	"ПРОВЕРКА-012345679#",0
;		DB	"TEST-0123456789ABC#",0
		DB	"-------------------",0
#endif
#if (_CharSizeX+_CharInterval)==9
; 152/9=17 chars per screen
;		DB	"ПРОВЕРКА-0123456#",0
;		DB	"TEST-0123456789A#",0
		DB	"-----------------",0
#endif
#if (_CharSizeX+_CharInterval)>9
	ERROR
#endif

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
UserDialogue:
		CALL	TurnDisplayOff
		CALL	DiagLED_On
		LD	HL,UserMenu
		CALL	RS232_PrintString
UserDialogue01:
		CALL	RS232_ReceiveByteW
		CP	_ESC
		JR	Z,UserDialogue		; ESC was pressed
		CP	_Enter
		JR	Z,UserDialogue02	; ENTER was pressed
		CP	'1'
		JP	Z,AlternateMode		;
		CP	'2'
		JP	Z,RunningMode	;
		CP	't'
		JP	Z,TestingMode	;
		CP	'T'
		JP	Z,TestingMode	;
		CP	'w'
		JP	Z,ConfigWritingMode	;
		CP	'W'
		JP	Z,ConfigWritingMode	;

		CP	's'
		JP	Z,SetSpeedMode	;
		CP	'S'
		JP	Z,SetSpeedMode	;
		CP	'd'
		JP	Z,SetTimeMode	;
		CP	'D'
		JP	Z,SetTimeMode	;

		JR	UserDialogue01
UserDialogue02:
		LD	HL,DisplayModeMessage
		CALL	RS232_PrintString
		JR	UserDialogueRet

UserDialogueRet:
		CALL	DiagLED_Off
		RET

;--------------------------------------------------------------------
_MaxTime	EQU	99
SetTimeMode:
		CALL	TurnDisplayOff
		CALL	DiagLED_On
		LD	HL,SetIndicTimeMenu
		CALL	RS232_PrintString
SetTimeMode01:
		CALL	GetTimeVar
		OR	A
		JR	Z,SetTimeMode02	; ok - we got speed
		CP	_ESC
		JR	Z,UserDialogue		; ESC was pressed
		CP	_Enter
		JR	Z,UserDialogue02	; ENTER was pressed
		JR	SetTimeModeRet
SetTimeMode02:
		CALL	UpdateTimeVar
		CALL	SetTimeCounterTo1	; to activate changes immediately upon exit from here
		JR	SetTimeModeRet
SetTimeModeRet:
		JP	UserDialogue02	; go to the main routine

;--------------------------------------------------------------------
GetTimeVar:
; initialize variable
		XOR	A
		LD	(IndicationTime),A
GetTime01:
GetTimeErr01:
		CALL	RS232_ReceiveByteW
		LD	B,A
		CP	_Enter
		JR	Z,GetTimeFin		;
		CP	_ESC
		JR	Z,GetTimeErr02
		LD	A,B
		CP	'0'
		JR	C,GetTimeErr01		; out of range
		LD	A,B
		CP	'9'+1
		JR	NC,GetTimeErr01		; out of range

		LD	A,(IndicationTime)
; *10 = *(2*2+1)*2
		LD	C,A
		ADD	A,A
		ADD	A,A
		ADD	A,C
		ADD	A,A
		LD	C,A

		LD	A,B
		SUB	'0'
		ADD	A,C
		LD	C,A
		CP	_MaxTime+1
		JR	NC,GetTimeErr02
		LD	(IndicationTime),A

		LD	A,B
		CALL	RS232_SendByte
		JR	GetTime01		; continue to process next digit
GetTimeFin:
		LD	A,(IndicationTime)
		CP	_MaxTime+1
		JR	NC,GetTimeErr02
		OR	A			; check if zero
		JR	Z,GetTimeErr02
; Return OK
		XOR	A
		RET
GetTimeErr02:
; Return Error
		LD	A,_ESC
		OR	A
		RET

;--------------------------------------------------------------------
; in: (IndicationTime): byte [1.._MaxTime]
; out: (SwitchTimeoutValue),(SwitchTimeoutValue+1),(SwitchTimeoutValue+2)
UpdateTimeVar:
		PUSH	HL
		PUSH	DE
		PUSH	BC
		LD	DE,_Timeout1sec		; appx for 1 second
		LD	HL,0
		LD	A,(IndicationTime)
		LD	C,00h
		LD	B,A
UpdateTimeVar01:
		LD	A,L
		ADD	A,E
		LD	L,A
		LD	A,H
		ADC	A,D
		LD	H,A

		LD	A,C
		ADC	A,00h
		LD	C,A
		DEC	B
		JR	NZ,UpdateTimeVar01
; result in C,H,L
		LD	A,L
		LD	(SwitchTimeoutValue),A
		LD	A,H
		LD	(SwitchTimeoutValue+1),A
		LD	A,C
		LD	(SwitchTimeoutValue+2),A
		POP	BC
		POP	DE
		POP	HL
		RET

;--------------------------------------------------------------------
_MaxSpeed	EQU	10
SetSpeedMode:
		CALL	TurnDisplayOff
		CALL	DiagLED_On
		LD	HL,SetSpeedMenu
		CALL	RS232_PrintString
SetSpeedMode01:
		CALL	GetSpeedVar
		OR	A
		JR	Z,SetSpeedMode02	; ok - we got speed
		CP	_ESC
		JP	Z,UserDialogue		; ESC was pressed
		CP	_Enter
		JP	Z,UserDialogue02	; ENTER was pressed
		JR	SetSpeedModeRet
SetSpeedMode02:
		CALL	UpdateSpeedVar
		JR	SetSpeedModeRet
SetSpeedModeRet:
		JP	UserDialogue02	; go to the main routine

;--------------------------------------------------------------------
GetSpeedVar:
; initialize var
		XOR	A
		LD	(SpeedValue),A
GetSpeed01:
GetSpeedErr01:
		CALL	RS232_ReceiveByteW
		LD	B,A
		CP	_Enter
		JR	Z,GetSpeedFin		;
		CP	_ESC
		JR	Z,GetSpeedErr02

		LD	A,B
		CP	'0'
		JR	C,GetSpeedErr01		; out of range
		LD	A,B
		CP	'9'+1
		JR	NC,GetSpeedErr01		; out of range

		LD	A,(SpeedValue)
; *10 = *(2*2+1)*2
		LD	C,A
		ADD	A,A
		ADD	A,A
		ADD	A,C
		ADD	A,A
		LD	C,A

		LD	A,B
		SUB	'0'
		ADD	A,C
		LD	C,A
		CP	_MaxSpeed+1
		JR	NC,GetSpeedErr02
		LD	(SpeedValue),A

		LD	A,B
		CALL	RS232_SendByte
		JR	GetSpeed01		; continue to process next digit
GetSpeedFin:
		LD	A,(SpeedValue)
		CP	_MaxSpeed+1
		JR	NC,GetSpeedErr02
		OR	A			; check if zero
		JR	Z,GetSpeedErr02
; Return OK
		XOR	A
		RET
GetSpeedErr02:
; Return Error
		LD	A,_ESC
		OR	A
		RET

;--------------------------------------------------------------------
; in: (SpeedValue): byte [1.._MaxSpeed]
UpdateSpeedVar:
		LD	(TempHL),HL	; keep HL
		LD	HL,UpdateSpeedVarTable
		LD	A,(SpeedValue)	;
		OR	A
		JR	Z,UpdateSpeedVarErr
		CP	_MaxSpeed+1
		JR	NC,UpdateSpeedVarErr
		DEC	A		
		PUSH	DE
		LD	E,A
		LD	D,00
; HL=HL+(table record size=3)
		ADD	HL,DE
		ADD	HL,DE
		ADD	HL,DE
		POP	DE
		PUSH	HL
UpdateSpeedVarErr:
		LD	HL,(TempHL)	; restore HL
		RET	; (HL)
UpdateSpeedVarTable:
		JP	UpdateSpeedVar00
		JP	UpdateSpeedVar01
		JP	UpdateSpeedVar02
		JP	UpdateSpeedVar03
		JP	UpdateSpeedVar04
		JP	UpdateSpeedVar05
		JP	UpdateSpeedVar06
		JP	UpdateSpeedVar07
		JP	UpdateSpeedVar08
		JP	UpdateSpeedVar09

;--------------------------------------------------------------------
_SpeedConst	EQU	7
_SpeedValue09	EQU	_SpeedConst*1	;
_SpeedValue08	EQU	_SpeedConst*2	;
_SpeedValue07	EQU	_SpeedConst*3	;
_SpeedValue06	EQU	_SpeedConst*4	;
_SpeedValue05	EQU	_SpeedConst*5	;
_SpeedValue04	EQU	_SpeedConst*6	;
_SpeedValue03	EQU	_SpeedConst*7	;
_SpeedValue02	EQU	_SpeedConst*8	;
_SpeedValue01	EQU	_SpeedConst*9	;
_SpeedValue00	EQU	_SpeedConst*10	;

;--------------------------------------------------------------------
UpdateSpeedVar00:
		LD	A,(_SpeedValue00)& 0FFh
		LD	(ShiftTimeoutValue),A
		LD	A,(_SpeedValue00>>8)& 0FFh
		LD	(ShiftTimeoutValue+1),A
		LD	A,00h
		LD	(ShiftTimeoutValue+2),A
		RET

;--------------------------------------------------------------------
UpdateSpeedVar01:
		LD	A,(_SpeedValue01)& 0FFh
		LD	(ShiftTimeoutValue),A
		LD	A,(_SpeedValue01>>8)& 0FFh
		LD	(ShiftTimeoutValue+1),A
		LD	A,00h
		LD	(ShiftTimeoutValue+2),A
		RET

;--------------------------------------------------------------------
UpdateSpeedVar02:
		LD	A,(_SpeedValue02)& 0FFh
		LD	(ShiftTimeoutValue),A
		LD	A,(_SpeedValue02>>8)& 0FFh
		LD	(ShiftTimeoutValue+1),A
		LD	A,00h
		LD	(ShiftTimeoutValue+2),A
		RET

;--------------------------------------------------------------------
UpdateSpeedVar03:
		LD	A,(_SpeedValue03)& 0FFh
		LD	(ShiftTimeoutValue),A
		LD	A,(_SpeedValue03>>8)& 0FFh
		LD	(ShiftTimeoutValue+1),A
		LD	A,00h
		LD	(ShiftTimeoutValue+2),A
		RET

;--------------------------------------------------------------------
UpdateSpeedVar04:
		LD	A,(_SpeedValue04)& 0FFh
		LD	(ShiftTimeoutValue),A
		LD	A,(_SpeedValue04>>8)& 0FFh
		LD	(ShiftTimeoutValue+1),A
		LD	A,00h
		LD	(ShiftTimeoutValue+2),A
		RET

;--------------------------------------------------------------------
UpdateSpeedVar05:
		LD	A,(_SpeedValue05)& 0FFh
		LD	(ShiftTimeoutValue),A
		LD	A,(_SpeedValue05>>8)& 0FFh
		LD	(ShiftTimeoutValue+1),A
		LD	A,00h
		LD	(ShiftTimeoutValue+2),A
		RET

;--------------------------------------------------------------------
UpdateSpeedVar06:
		LD	A,(_SpeedValue06)& 0FFh
		LD	(ShiftTimeoutValue),A
		LD	A,(_SpeedValue06>>8)& 0FFh
		LD	(ShiftTimeoutValue+1),A
		LD	A,00h
		LD	(ShiftTimeoutValue+2),A
		RET

;--------------------------------------------------------------------
UpdateSpeedVar07:
		LD	A,(_SpeedValue07)& 0FFh
		LD	(ShiftTimeoutValue),A
		LD	A,(_SpeedValue07>>8)& 0FFh
		LD	(ShiftTimeoutValue+1),A
		LD	A,00h
		LD	(ShiftTimeoutValue+2),A
		RET

;--------------------------------------------------------------------
UpdateSpeedVar08:
		LD	A,(_SpeedValue08)& 0FFh
		LD	(ShiftTimeoutValue),A
		LD	A,(_SpeedValue08>>8)& 0FFh
		LD	(ShiftTimeoutValue+1),A
		LD	A,00h
		LD	(ShiftTimeoutValue+2),A
		RET

;--------------------------------------------------------------------
UpdateSpeedVar09:
		LD	A,(_SpeedValue09)& 0FFh
		LD	(ShiftTimeoutValue),A
		LD	A,(_SpeedValue09>>8)& 0FFh
		LD	(ShiftTimeoutValue+1),A
		LD	A,00h
		LD	(ShiftTimeoutValue+2),A
		RET

;--------------------------------------------------------------------
; Get first user string
;
AlternateMode:
; set mode variable
		LD	A,_AlternateMode
		LD	(UserSelectedMode),A

		LD	HL,AlternateModeMenu1
		CALL	RS232_PrintString

; prepare work variables
		LD	A,(LengthOfString01)
		LD	(NumberOfCharsEntered),A
		LD	HL,UserString01
		LD	DE,CharBuffer
		LD	B,00h
		LD	A,_CharBufferLength
		LD	C,A
		LDIR

		LD	A,_CharBufferLength
		LD	(CharBufferLength),A

; finished preparing work variables

		LD	HL,CharBuffer
		CALL	RS232_PrintString
AlternateMode01:
		CALL	RS232_ReceiveByteW
		CALL	ProcessChar
;		LD	B,A
		CP	_ESC
		JR	Z,AlternateModeRet		; ESC was pressed
;		LD	A,B
		CP	_Enter
		JR	Z,AlternateMode02	; ENTER was pressed
		JR	AlternateMode01
AlternateMode02:

; update variables
		LD	A,(NumberOfCharsEntered)
		LD	(LengthOfString01),A
		LD	HL,CharBuffer
		LD	DE,UserString01
		LD	B,00h
		LD	A,_CharBufferLength
		LD	C,A
		LDIR
; finished updating variables

		LD	A,CR
		CALL	RS232_SendByte
		LD	A,LF
		CALL	RS232_SendByte
		JR	AlternateModeB	;
AlternateModeRet:
		JP	UserDialogue02	; go to the main routine

;--------------------------------------------------------------------
; Get second user string
;
AlternateModeB:
		LD	HL,AlternateModeMenu2
		CALL	RS232_PrintString

; prepare work variables
		LD	A,(LengthOfString02)
		LD	(NumberOfCharsEntered),A
		LD	HL,UserString02
		LD	DE,CharBuffer
		LD	B,00h
		LD	A,_CharBufferLength
		LD	C,A
		LDIR

		LD	A,_CharBufferLength
		LD	(CharBufferLength),A
; finished preparing work variables


		LD	HL,CharBuffer
		CALL	RS232_PrintString
AlternateMode01b:
		CALL	RS232_ReceiveByteW
		CALL	ProcessChar
		CP	_ESC
		JR	Z,AlternateMode02Ret		; ESC was pressed
		CP	_Enter
		JR	Z,AlternateMode02b	; ENTER was pressed
		JR	AlternateMode01b
AlternateMode02b:
; update variables
		LD	A,(NumberOfCharsEntered)
		LD	(LengthOfString02),A
		LD	HL,CharBuffer
		LD	DE,UserString02
		LD	B,00h
		LD	A,_CharBufferLength
		LD	C,A
		LDIR
; finished updating variables

		CALL	SetTimeCounterTo1
; set string number
		LD	A,00h
		LD	(StringToDisplay),A

AlternateMode02Ret:
		JP	UserDialogue02	; go to the main routine

;--------------------------------------------------------------------
SetTimeCounterTo1:
; Set time counter to minimal value
		PUSH	HL
		LD	HL,TimeCounter
		LD	(HL),01
		INC	HL
		LD	(HL),00
		INC	HL
		LD	(HL),00
		POP	HL
		RET

;--------------------------------------------------------------------
TestingMode:
; Test screen (all pixels set to ON)
		CALL	SetScreen

		LD	A,_TestMode
		LD	(UserSelectedMode),A
TestingModeRet:
		JP	UserDialogue02	; go to the main routine

;--------------------------------------------------------------------
ConfigWritingMode:
		LD	HL,EEPROM_WriteWarnMsg
		CALL	RS232_PrintString
		CALL	RS232_ReceiveByteW
		CP	'Y'
		JR	Z,ConfigWritingModeYes
		CP	'y'
		JR	Z,ConfigWritingModeYes
		JR	ConfigWritingModeRet
ConfigWritingModeYes:
		CALL	CopyCurrentConfigToEEPROM
ConfigWritingModeRet:
		JP	UserDialogue02	; go to the main routine

;--------------------------------------------------------------------
RunningMode:
; set mode variable
		LD	A,_RunningMode
		LD	(UserSelectedMode),A

		LD	HL,RunningModeMenu
		CALL	RS232_PrintString

; prepare work variables
		LD	A,(LengthOfRunningString)
		LD	(NumberOfCharsEntered),A
		LD	HL,RunningString
		LD	DE,CharBuffer
		LD	B,00h
		LD	A,_RunningStringLength
		LD	C,A
		LDIR

		LD	A,_RunningStringLength
		LD	(CharBufferLength),A
; finished preparing work variables

		LD	HL,CharBuffer
		CALL	RS232_PrintString
RunningMode01:
		CALL	RS232_ReceiveByteW
		CALL	ProcessChar
		CP	_ESC
		JP	Z,RunningModeRet		; ESC was pressed
		CP	_Enter
		JR	Z,RunningMode02	; ENTER was pressed
		JR	RunningMode01
RunningMode02:
; update variables
		LD	A,(NumberOfCharsEntered)
; check for zero (no chars entered)
		OR	A
		JP	Z,RunningModeRet

		LD	(LengthOfRunningString),A
	CALL	PrepareRunningScreen
RunningModeRet:
		JP	UserDialogue02	; go to the main routine

		RET

;--------------------------------------------------------------------
PrepareRunningScreen:
		LD	A,(LengthOfRunningString)
		LD	HL,CharBuffer
		LD	DE,RunningString
		LD	B,00h
		LD	C,A
		LDIR
		LD	A,00h
		LD	(DE),A
	
#if (_CharSizeX+_CharInterval)==8
; ==7+1
		LD	A,(LengthOfRunningString)

		CP	_PanelSizeInChars+1
		JR	C,RM01a
; string length is more than screen size
		CALL	PrepareRunningStringToDisplay
		LD	A,(LengthOfRunningString)
;		SUB	_PanelSizeInChars
		ADD	A,_PanelSizeInChars

		LD	L,A
		LD	A,00h
		ADC	A,00h
		LD	H,A
		
		LD	D,H
		LD	E,L
		ADD	HL,HL	; 
		ADD	HL,HL	; 
		ADD	HL,HL	; *8

; set shift ranges
		LD	(MaxShiftPosition),HL

		LD	HL,0000h
		LD	(ShiftPosition),HL

		CALL	SetVirtualScreen
		CALL	UpdateRealScreen
#endif

#if (_CharSizeX+_CharInterval)>8
	ERROR
#endif
		JR	RM02
; string length is less than screen size
RM01a:
#if 1
		LD	HL,CharBuffer
		LD	DE,RunningStringToDisplay
		LD	B,00h
		LD	A,(LengthOfRunningString)
		LD	C,A
		LDIR
		LD	A,00h
		LD	(DE),A


;		LD	HL,0001h
;		LD	(MaxShiftPosition),HL

;		CALL	SetVirtualScreen
; set initial RealScreen Position Inside Virtual Screen
;		LD	HL,00
;		LD	(ShiftPosition),HL
;		CALL	UpdateRealScreen

		LD	A,_TestMode
		LD	(UserSelectedMode),A

		CALL	HomeCommand
	 	CALL	ClearScreen

		LD	HL,RunningString
		CALL	BufAlignLeft
		LD	HL,CharBufferL
		CALL	PrintString
#endif
		JR	RM02
	
RM02:		
; finished updating variables
;
; set initial values
		LD	HL,TimeCounter
		LD	A,(ShiftTimeoutValue)
		LD	(HL),A
		INC	HL
		LD	A,(ShiftTimeoutValue+1)
		LD	(HL),A
		INC	HL
		LD	A,(ShiftTimeoutValue+2)
		LD	(HL),A

		LD	A,CR
		CALL	RS232_SendByte
		LD	A,LF
		CALL	RS232_SendByte
		RET

;--------------------------------------------------------------------
; Copies RunningString to RunningStringToDisplay with spaces on both
; the head and the tail
PrepareRunningStringToDisplay:
		LD	HL,RunningStringToDisplay
		LD	DE,RunningStringToDisplay+1
		LD	BC,_PanelSizeInChars-1
		LD	(HL),' '
		LDIR

		LD	HL,RunningString
		LD	B,00h
		LD	A,(LengthOfRunningString)
		LD	C,A
		LDIR

		LD	H,D
		LD	L,E
		INC	DE
		LD	BC,_PanelSizeInChars
		LD	(HL),' '
		LDIR
		LD	(HL),00h	; terminate

;		LD	HL,RunningStringToDisplay
;		CALL	RS232_PrintString
		RET

;--------------------------------------------------------------------
RunningModeRealtime:
; decrement time
		LD	HL,TimeCounter
		DEC	(HL)
		LD	A,(HL)
		CP	0FFh
		JR	NZ,RunningModeRealtime0
		INC	HL
		DEC	(HL)
		LD	A,(HL)
		CP	0FFh
		JR	NZ,RunningModeRealtime0
		INC	HL
		DEC	(HL)
RunningModeRealtime0:
; check for zero
		LD	HL,TimeCounter
		LD	A,(HL)
		INC	HL
		OR	(HL)
		INC	HL
		OR	(HL)
		JR	NZ,RunningModeRealtimeRet
; timeout occured
; Reload time counter
		LD	HL,TimeCounter
		LD	A,(ShiftTimeoutValue)
		LD	(HL),A
		INC	HL
		LD	A,(ShiftTimeoutValue+1)
		LD	(HL),A
		INC	HL
		LD	A,(ShiftTimeoutValue+2)
		LD	(HL),A
; go to the next position and update screen

; if info is less than one screen
		LD	A,(LengthOfRunningString)
		CP	_ScreenSizeX/(_CharSizeX+_CharInterval)+1
		JR	C,RunningModeRealtimeRet

		LD	DE,(MaxShiftPosition)
		LD	HL,(ShiftPosition)
		INC	HL
#if 1
; compare HL with DE
		LD	A,H
		SUB	D
		JR	NZ,RunningModeRealtime1
		LD	A,L
		SUB	E
		JR	NZ,RunningModeRealtime1
#else
		DEC	HL
		LD	A,H
		AND	80h
		JR	Z,RunningModeRealtime1
;		LD	A,H
;		OR	L
;		JR	NZ,RunningModeRealtime1
#endif

#if 1
		LD	HL,0000h
#else
		LD	HL,(MaxShiftPosition)
#endif
		LD	(ShiftPosition),HL
		CALL	UpdateRealScreen
		JR	RunningModeRealtimeRet
RunningModeRealtime1:
		LD	(ShiftPosition),HL
		CALL	UpdateRealScreen
		JR	RunningModeRealtimeRet
RunningModeRealtimeRet:
		RET

;--------------------------------------------------------------------
; Prepares bitmap image of user string to be displayed
SetVirtualScreen:
; set initial position

		CALL	HomeCommand
	 	CALL	ClearScreen
		CALL	ClearVirtualScreen

		LD	HL,RunningStringToDisplay
		CALL	PrintString
		RET

;--------------------------------------------------------------------
TurnDisplayOff:
		PUSH	AF
        	LD	A,(RamModeReg)
		SET	_NotEnableAllRegs,A	; turn off display
		LD	(RamModeReg),A
		OUT	(ModeReg),A
		POP	AF
		RET

;--------------------------------------------------------------------
GetLED_Status:
        	LD	A,(RamModeReg1)
		BIT	_DiagnosticsLED,A
		RET

;--------------------------------------------------------------------
DiagLED_On:
		PUSH	AF
        	LD	A,(RamModeReg1)
		SET	_DiagnosticsLED,A	; turn the LED on
		LD	(RamModeReg1),A
		OUT	(ModeReg1),A
		POP	AF
		RET

;--------------------------------------------------------------------
DiagLED_Off:
		PUSH	AF
        	LD	A,(RamModeReg1)
		RES	_DiagnosticsLED,A	; turn the LED off
		LD	(RamModeReg1),A
		OUT	(ModeReg1),A
		POP	AF
		RET

;--------------------------------------------------------------------
PowerOnMessage:
		DB	CR,LF
		DB	"--------------------------"
		DB	"--------------------------"
		DB	CR,LF
#if (_CharSizeX+_CharInterval)==8
; 152/8=19 chars per screen
		DB	"LED PANEL 9x152 pixels, 19"
#endif
#if (_CharSizeX+_CharInterval)==9
; 152/9=17 chars per screen
		DB	"LED PANEL 9x152 pixels, 17"
#endif
                DB      " characters. Rev. 020421A "
		DB	CR,LF
		DB	"PC Terminal settings: 2400"
		DB	" N 8 1                    "
		DB	CR,LF
		DB	"ULTRA Company, Almaty     ",CR,LF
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
; Clears Display Memory
ClearVirtualScreen:
		PUSH	HL
		PUSH	DE
		PUSH	BC
		LD	HL,_VirtualScreenRAM
		LD	BC,_VirtualScrSizeX_Bytes*_VirtualScreenSizeY
		LD	D,00h
ClearVirtualScreen01:
		LD	(HL),D
		INC	HL
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,ClearVirtualScreen01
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
CriticalError0:
		LD	(ErrorCode),A
		LD	HL,CriticalErrorMessage
		CALL	RS232_PrintString
		LD	A,(ErrorCode)
		CALL	DisplayHexValue
		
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
CriticalErrorMessage:
		DB	CR,LF
		DB	"Critical Error. Code: "
		DB	00h

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
			LD	(HexValue),A
			RRCA
			RRCA
			RRCA
			RRCA
; process higher 4 bits
			CALL	DisplayHex01
; Process lower 4 Bits
			LD	A,(HexValue)
			CALL	DisplayHex01
			LD	A,(HexValue)
			RET

;--------------------------------------------------------------------
DisplayHex01:
			AND	0Fh
			CP	10
			JR	C,NumberL
; Letter (A..F)
			ADD	A,'A'-10
			JR	NumberL1
NumberL:
			ADD	A,'0'
NumberL1:
			JP	RS232_SendByte
;--------------------------------------------------------------------
;--------------------------------------------------------------------
; 24LC0x command set:
; 24LC08 is used
_EE_WRITE		EQU	10100000b
_EE_READ		EQU	10100001b

; 2048bits/8=256bytes
;_EE_MaxAddress	EQU	0FFh	; length in bytes
_EE_MaxAddress	EQU	0Fh	; actually used only 8 bytes

#if 0
;--------------------------------------------------------------------
; Read EEPROM Data to RAM and verify data integrity
; Read 16 bytes of data
ReadEE_AllData:
			MOVLW	EE_Buffer
			MOVWF	FSR

			CLRF	EE_AddressL
EE_ReadAllData01:
			CALL	ReadByteFromEE
; here are the data
			MOVF	EE_DataL,w
			MOVWF	INDF
; verify data (read again and compare)
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	ReadEE_AllDataErr
; data verified ok
			INCF	FSR,f
; check for address
; compare lower bytes
			MOVLW	LOW	_EE_MaxAddress
			SUBWF	EE_AddressL,w
			BTFSS	STATUS,Z
			GOTO	EE_ReadAllData02
; maximum address has been reached
			GOTO	EE_ReadAllDataRet
; increment address
EE_ReadAllData02:
			INCF	EE_AddressL,f
			GOTO	EE_ReadAllData01	; continue to process next address
ReadEE_AllDataErr:
			MOVLW	_EEPROM_ReadError
			GOTO	CriticalError
EE_SignatureError:
			MOVLW	_EE_SignatureError
			GOTO	CriticalError
EE_ReadAllDataRet:
; verify EEPROM signature
			MOVLW	EE_Buffer
			MOVWF	FSR
			MOVLW	HIGH	_EE_Signature
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	EE_SignatureError
			INCF	FSR,f
			MOVLW	LOW	_EE_Signature
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	EE_SignatureError
; signature is OK
			RETURN

#endif
EE_NoAckError:
			LD	A,_EE_NoAckError
			JP	CriticalError0

;--------------------------------------------------------------------
; Generate START bit
EE_Start:
			CALL	EE_SetData
			CALL	EE_ResetClock

			CALL	EE_SetClock
			CALL	EE_ResetData		; data line goes low
							; during high clock
			CALL	EE_Delay
			CALL	EE_ResetClock

			RET

;--------------------------------------------------------------------
; Generate STOP bit
EE_Stop:
			CALL	EE_ResetData
			CALL	EE_SetClock
			CALL	EE_SetData		; data line goes high
							; during high clock
			CALL	EE_Delay
			CALL	EE_ResetClock

			RET
;--------------------------------------------------------------------
EE_Delay:
			RET

;--------------------------------------------------------------------
; in: EE_AddressL
; out: EE_DataL
ReadByteFromEE:
			CALL	EE_Start	; start bit

			LD	A,_EE_WRITE	; "DUMMY WRITE"
			CALL	ProcessPageBits
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			JP	NZ,EE_NoAckError

; send 8-bit (8 bits are valid) of address
			LD	A,(EE_AddressL)
;		AND	7FH
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			JP	NZ,EE_NoAckError

			CALL	EE_Start	; start bit

			LD	A,_EE_READ	; READ
			CALL	ProcessPageBits
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			JP	NZ,EE_NoAckError

			CALL	GetEE_Data8
			CALL	CheckEE_Ack	; there's no ACK this time
			CALL	EE_Stop		; stop bit
			RET

;--------------------------------------------------------------------
ProcessPageBits:
#if 1
; 24LC08
	PUSH	BC
	LD	B,A

	LD	A,(EE_AddressH)
	BIT	0,A
	JR	Z,RbEE01
	LD	A,B
	SET	1,A
	LD	B,A
RbEE01:
	LD	A,(EE_AddressH)
	BIT	1,A
	JR	Z,RbEE02
	LD	A,B
	SET	2,A
	LD	B,A
RbEE02:
	LD	A,B
	POP	BC
#endif
			RET

;--------------------------------------------------------------------
; in: EE_AddressL
; in: EE_DataL
WriteByteToEE:
			CALL	EE_Start	; start bit

			LD	A,_EE_WRITE	; "DUMMY WRITE"
			CALL	ProcessPageBits
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			JP	NZ,EE_NoAckError

; send 8-bit (8 bits are valid) of address
			LD	A,(EE_AddressL)
;		AND	7Fh
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			JP	NZ,EE_NoAckError

			LD	A,(EE_DataL)
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			JP	NZ,EE_NoAckError

			CALL	EE_Stop		; stop bit
			CALL	Delay10ms
			RET

;--------------------------------------------------------------------
; @ 4MHz
_10ms			EQU	1580h

Delay10ms:
			PUSH	AF
			PUSH	DE
			LD	DE,_10ms
Delay10ms1:
			DEC	DE
			LD	A,D
			OR	E
			JR	NZ,Delay10ms1

			POP	DE
			POP	AF
			RET

;--------------------------------------------------------------------
; out: zero flag is set if OK
CheckEE_Ack:
; reset flag
			LD	A,(Flag)
			RES	_Success,A
			LD	(Flag),A
			CALL	EE_SetData

			CALL	EE_SetClock
			IN	A,(StatusReg)
			BIT	_SDA_IN,A
			JR	NZ,CheckEE_Ack01
			LD	A,(Flag)
			SET	_Success,A
			LD	(Flag),A
CheckEE_Ack01:
			CALL	EE_ResetClock
; check flag
			LD	A,(Flag)
			BIT	_Success,A
			JR	Z,CheckEE_AckNone
			JR	ReturnZero
CheckEE_AckNone:
			JR	ReturnOne
;--------------------------------------------------------------------
ReturnZero:
			XOR	A
			RET
;--------------------------------------------------------------------
ReturnOne:
			XOR	A
			INC	A
			RET

;--------------------------------------------------------------------
; in: W=command
; 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendEE_Command:
			LD	(EE_Command),A
			LD	A,08h
			LD	(ByteCounter),A
SendEE_Cmd01:
			LD	A,(EE_Command)
			BIT	7,A
			JR	NZ,SendEE_Cmd02
			CALL	EE_ResetData
			JR	SendEE_Cmd03
SendEE_Cmd02:
			CALL	EE_SetData
SendEE_Cmd03:
			LD	A,(EE_Command)
			ADD	A,A
			LD	(EE_Command),A
			CALL	EE_SetClock
			CALL	EE_ResetClock
			LD	A,(ByteCounter)
			DEC	A
			LD	(ByteCounter),A
			JR	NZ,SendEE_Cmd01
		CALL	EE_SetData
			RET

;--------------------------------------------------------------------
; out: EE_DataL
GetEE_Data8:
			CALL	SetDataDirEEtoCPU
			CALL	EE_SetData
; get bits 0..7
			XOR	A
			LD	(EE_DataL),A
			LD	A,08h
			LD	(ByteCounter),A
GetEE_Data8a:
			LD	A,(EE_DataL)
			ADD	A,A
			LD	(EE_DataL),A

			CALL	EE_SetClock

			IN	A,(StatusReg)
			BIT	_SDA_IN,A
			JR	Z,GetEE_Data8a1
			LD	A,(EE_DataL)
			SET	0,A
			LD	(EE_DataL),A
GetEE_Data8a1:
			CALL	EE_ResetClock
			LD	A,(ByteCounter)
			DEC	A
			LD	(ByteCounter),A
			JR	NZ,GetEE_Data8a
			RET				;JP	SetDataDirPICtoEE

;--------------------------------------------------------------------
SetDataDirEEtoCPU:
;--------------------------------------------------------------------
EE_SetData:
			LD	A,(RamModeReg1)
			RES	_NotSDA_OUT,A
			LD	(RamModeReg1),A
			OUT	(ModeReg1),A
			JP	EE_Delay
;--------------------------------------------------------------------
EE_ResetData:
			LD	A,(RamModeReg1)
			SET	_NotSDA_OUT,A
			LD	(RamModeReg1),A
			OUT	(ModeReg1),A
			JP	EE_Delay
;--------------------------------------------------------------------
EE_SetClock:
			LD	A,(RamModeReg1)
			SET	_SCL_OUT,A
			LD	(RamModeReg1),A
			OUT	(ModeReg1),A
			JP	EE_Delay

;--------------------------------------------------------------------
EE_ResetClock:
			LD	A,(RamModeReg1)
			RES	_SCL_OUT,A
			LD	(RamModeReg1),A
			OUT	(ModeReg1),A
			JP	EE_Delay

;--------------------------------------------------------------------
; Reads configuration from EEPROM
ReadEEPROM_Data:
; check for valid signature of EEPROM
			LD	A,00h
			LD	(EE_AddressH),A
			LD	(EE_AddressL),A
			CALL	ReadByteFromEE
			LD	A,(EE_DataL)
			CP	55h
			JP	NZ,EE_SignatureError
			LD	A,01h
			LD	(EE_AddressL),A
			CALL	ReadByteFromEE
			LD	A,(EE_DataL)
			CP	0AAh
			JP	NZ,EE_SignatureError
; read EEPROM data to RAM
			CALL	CopyEEPROMtoBuffer

; copy data from EEPROM buffer in RAM to working areas
			LD	HL,EEPROM_Buffer+10h
			LD	A,(HL)
			LD	(LanguageMode),A
;	CALL	DisplayHexValue
			INC	HL
			LD	A,(HL)
			LD	(IndicationTime),A
;	CALL	DisplayHexValue
			INC	HL
			LD	A,(HL)
			LD	(SpeedValue),A
;	CALL	DisplayHexValue
			INC	HL
			LD	A,(HL)
			LD	(UserSelectedMode),A
; Read string #1
;
			LD	HL,EEPROM_Buffer+100h
			CALL	StrLen
			LD	(LengthOfString01),A
			LD	DE,UserString01
			CALL	StrCopy
; Read string #2
;
			LD	HL,EEPROM_Buffer+200h
			CALL	StrLen
			LD	(LengthOfString02),A
			LD	DE,UserString02
			CALL	StrCopy
; Read char buffer (RunningString)
;
			LD	HL,EEPROM_Buffer+300h
			CALL	StrLen
			LD	(NumberOfCharsEntered),A
			LD	DE,CharBuffer
			CALL	StrCopy
			LD	HL,EEPROM_Buffer+300h
			CALL	StrLen
			LD	(LengthOfRunningString),A
			LD	DE,RunningString
			CALL	StrCopy

			CALL	UpdateTimeVar
			CALL	UpdateSpeedVar		
; prepare screens
		LD	A,(UserSelectedMode)
		CP	_RunningMode
		JR	NZ,ReadEEPROM_Data01
			CALL	PrepareRunningScreen
			JR	ReadEEPROM_DataRet
			LD	A,_TestMode
			LD	(UserSelectedMode),A
ReadEEPROM_Data01:
			
ReadEEPROM_DataRet:
			RET
;--------------------------------------------------------------------
; copies zero-terminated string from (HL) to (DE)
StrCopy:
			LD	A,(HL)
			LD	(DE),A
			OR	A
			JR	Z,StrCopyRet
			INC	HL
			INC	DE
			JR	StrCopy
StrCopyRet:
			RET
;--------------------------------------------------------------------
; calculate string length
; in: HL-string
; out: a=length
StrLen:
			PUSH	HL
			PUSH	BC
			LD	C,00h
StrLen01:
			LD	A,(HL)
			OR	A
			JR	Z,StrLenRet
			INC	C
			INC	HL
			JR	StrLen01
StrLenRet:
			LD	A,C
			POP	BC
			POP	HL
			RET

;--------------------------------------------------------------------
EE_SignatureError:
; set signature and default data
SetEEPROM_Defaults:
			CALL	PowerOnInit

CopyCurrentConfigToEEPROM:
			LD	HL,EEPROM_Buffer
; set signature
			LD	A,55h
			LD	(HL),A
			INC	HL
			LD	A,0AAh
			LD	(HL),A
; copy variables from work areas to buffer
			LD	HL,EEPROM_Buffer+10h
			LD	A,(LanguageMode)
			LD	(HL),A
			INC	HL
			LD	A,(IndicationTime)
			LD	(HL),A
			INC	HL
			LD	A,(SpeedValue)
			LD	(HL),A
			INC	HL
			LD	A,(UserSelectedMode)
			LD	(HL),A
; copy strings to EEPROM buffer
; Copy string #1
;
			LD	HL,UserString01
			LD	DE,EEPROM_Buffer+100h
			CALL	StrCopy
; Copy string #2
;
			LD	HL,UserString02
			LD	DE,EEPROM_Buffer+200h
			CALL	StrCopy
; Copy char buffer
			LD	HL,RunningString
			LD	DE,EEPROM_Buffer+300h
			CALL	StrCopy

			CALL	WriteBufferToEEPROM

; $$$
			RET
;--------------------------------------------------------------------
CopyEEPROMtoBuffer:
; read EEPROM data to RAM
			LD	HL,0000h
			LD	(EE_Address),HL
			LD	DE,EEPROM_Buffer
			LD	BC,_EEPROM_Size
ReadEEPROM_Data1:
			CALL	ReadByteFromEE
			LD	A,(EE_DataL)
			LD	(DE),A
			INC	DE
			LD	HL,(EE_Address)
			INC	HL
			LD	(EE_Address),HL
			DEC	BC
			LD	A,B
			OR	C
			JR	NZ,ReadEEPROM_Data1

			RET

;--------------------------------------------------------------------
WriteBufferToEEPROM:
; display message
			LD	HL,EE_WritingMsg
			CALL	RS232_PrintString
; read EEPROM data from RAM
			LD	HL,0000h
			LD	(EE_Address),HL
			LD	DE,EEPROM_Buffer
			LD	BC,_EEPROM_Size
WriteBufferToEEPROM1:
			LD	A,(DE)
			LD	(EE_DataL),A
			CALL	WriteByteToEE
			INC	DE
			LD	HL,(EE_Address)
			INC	HL
			LD	(EE_Address),HL
			DEC	BC
			LD	A,B
			OR	C
			JR	NZ,WriteBufferToEEPROM1
; display message
			LD	HL,EE_WritingDoneMsg
			CALL	RS232_PrintString
			RET
;--------------------------------------------------------------------
EEPROM_WriteWarnMsg:
			DB	"Write current config"
			DB	"uration to EEPROM (Y"
			DB	"/N)?"
			DB	0
;--------------------------------------------------------------------
EE_WritingMsg:
			DB	"Writing to EEPROM..."
			DB	0
;--------------------------------------------------------------------
EE_WritingDoneMsg:
			DB	" Done! "
			DB	0

;--------------------------------------------------------------------

			END
