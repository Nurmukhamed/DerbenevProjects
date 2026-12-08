; ------------------------
; LED PANEL Project
; ------------------------
; Date: Jan 13, 2003 Rev.A
; Modified:

#include moto.h

#define END .end
#define DB .byte
#define DW .word

KAZAKH 			EQU	1

; operating mode:
; 1 - MIKOHN score panel, 0 - STANDARD panel
MIKOHN			EQU	3

; number of 'units' (1 unit=7*16 pixels)
_ScreenUnits		EQU	7
; supported values 1,2,3 (tested)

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

;--------------------------------------------------------------------

; Constants
CR			EQU	0Dh
LF			EQU	0AH

_ScreenSizeX		EQU	(_ScreenUnits*16)
_ScreenSizeY		EQU	7
_ScreenSizeX_Bytes	EQU	(_ScreenSizeX/8)
_CharSizeX		EQU	5
_CharSizeY		EQU	7

_CharTableSize		EQU	8
_CharInterval		EQU	1
_PanelSizeInChars	EQU	(_ScreenSizeX/(_CharSizeX+_CharInterval))
; 8 (for ScreenUnits=3)

; 

_VideoRAM		EQU	09000h
_VideoRAM_Size		EQU	_ScreenSizeY*(_ScreenSizeX_Bytes+1)

;_VirtualScreenSizeX	EQU	(256*5)
_VirtualScrSizeX_Bytes	EQU	256	;(_ScreenSizeX+7)/8
_VirtualScreenSizeY	EQU	8
_VirtualScreenRAM	EQU	0A000h


; Error codes:
_EE_NoAckError		EQU	01h
_EE_PollingError	EQU	02h

EEPROM_Buffer		EQU	0E000h
_EEPROM_Size		EQU	1024
; Addressed in EEPROM
_NV_Signature		EQU	0000h	; word
_NV_OperatingMode	EQU	0002h	; byte

;--------------------------------------------------------------------
; Hardware Ports (Register Latches):
; write only
#if _ScreenUnits>0
Reg00:			EQU	00h
Reg01:			EQU	01h
#endif

#if _ScreenUnits>1
Reg02:			EQU	02h
Reg03:			EQU	03h
#endif

#if _ScreenUnits>2
Reg04:			EQU	04h
Reg05:			EQU	05h
#endif

#if _ScreenUnits>3
Reg06:			EQU	06h
Reg07:			EQU	07h
#endif

#if _ScreenUnits>4
Reg08:			EQU	08h
Reg09:			EQU	09h
#endif

#if _ScreenUnits>5
Reg0A:			EQU	0Ah
Reg0B:			EQU	0Bh
#endif

#if _ScreenUnits>6
Reg0C:			EQU	0Ch
Reg0D:			EQU	0Dh
#endif

ModeReg:		EQU	1Fh
; bits assignments:
_SCL_OUT		EQU	0
_NotSDA_OUT		EQU	1
_DiagnosticsLED		EQU	2
_PCLK			EQU	3
_TX			EQU	6

LED_ControlReg		EQU	0Fh
; pins 0..3 - select row
_DisableSelect		EQU	4

; Read only
StatusReg		EQU	00h
_RX			EQU	0	; RX Serial data
_SDA_IN			EQU	1
_PDAT			EQU	2

;--------------------------------------------------------------------
; Constants:
_Stack	EQU	0FFFFh

;--------------------------------------------------------------------
; Memory locations:
RamModeReg		EQU	_RAM+00h
RefreshRowCounter	EQU	_RAM+01h
RefreshAddress		EQU	_RAM+02h	; word

; used by GR_PutCharXY
GR_X_CharPosition	EQU	_RAM+04h	; graphics mode char position
GR_Y_CharPosition	EQU	_RAM+05h
VRAM_Pointer		EQU	_RAM+06h	; word
BitMaskH		EQU	_RAM+08h
BitMaskL		EQU	_RAM+09h
CharCode		EQU	_RAM+0Ah
BitNumber		EQU	_RAM+0Bh
TempCode		EQU	_RAM+0Ch
TempHL			EQU	_RAM+0Dh	; word

TempCounter		EQU	_RAM+13h
RX_Temp			EQU	_RAM+14h

; Used by ProcessChar
TempChar		EQU	_RAM+15h
NumberOfCharsEntered	EQU	_RAM+16h
_CharBufferLength	EQU	20	;24
CharBufferLength	EQU	_RAM+2Fh
LanguageMode		EQU	_RAM+30h
_English		EQU	00h
_Russian		EQU	0FFh

RxStateLineTemp		EQU	_RAM+31h
LED_FlashCounter	EQU	_RAM+32h	; word
_LED_FlashValue		EQU	0040h
; Buffer for left-aligned characters

UserString01		EQU	_RAM+4Dh	; for 24 symbols
UserString02		EQU	_RAM+65h	; for 24 symbols
UserSelectedMode	EQU	_RAM+7Dh
_AlternateMode		EQU	01h
_RunningMode		EQU	02h
_TestMode		EQU	03h

LengthOfString01	EQU	_RAM+7Eh
LengthOfString02	EQU	_RAM+7Fh
StringToDisplay		EQU	_RAM+80h

; used by ModeProcess
TimeCounter		EQU	_RAM+81h	; 3 bytes
_Timeout1sec		EQU	1945	; for switching screens

; power-on value
;_TimeoutToSwitch	EQU	0C800h
;_TimeoutToSwitchG	EQU	01

_TimeoutToShift		EQU	0040h	;0080h
;_TimeoutToShiftG	EQU	00

; used by VR_PutCharXY
VR_X_CharPosition	EQU	_RAM+84h	; word - graphics mode char position
VR_Y_CharPosition	EQU	_RAM+86h
LengthOfRunningString	EQU	_RAM+87h
RunningString		EQU	_RAM+100h	; for 256 chars
_RunningStringLength	EQU	250
CharBufferL		EQU	_RAM+200h	; for 24 symbols - 256 for the case
CharBuffer		EQU	_RAM+300h	; for 24 symbols - 256 for the case
; relative position inside Virtual Screen
ShiftPosition		EQU	_RAM+88h	; word
VirtScreenPointer	EQU	_RAM+8Ah	; word
VRAM_TempPointer	EQU	_RAM+8Ch	; word
VirtScreenTempPointer	EQU	_RAM+8Eh	; word
TempX_Counter		EQU	_RAM+90h
MaxShiftPosition	EQU	_RAM+91h	; word
SwitchTimeoutValue	EQU	_RAM+93h	; 3 bytes
;SwitchTimeoutValueG	EQU	_RAM+95h	; 
ShiftTimeoutValue	EQU	_RAM+96h	; 3 bytes
;ShiftTimeoutValueG	EQU	_RAM+98h	; including this
IndicationTime		EQU	_RAM+9Ah
SpeedValue		EQU	_RAM+9Bh
KeepStack		EQU	_RAM+9Ch	; word
JumpVector		EQU	_RAM+9Eh	; word
SerialOkFlag		EQU	_RAM+0A0h	; byte
RamLED_ControlReg	EQU	_RAM+0A1h

EE_Address		EQU	_RAM+0A2h
EE_AddressL		EQU	EE_Address+0
EE_AddressH		EQU	EE_Address+1
EE_DataL		EQU	_RAM+0A4h
EE_Command		EQU	_RAM+0A5h
ByteCounter		EQU	_RAM+0A6h
ErrorCode		EQU	_RAM+0A7h
PollCounter		EQU	_RAM+0A8h
HexValue		EQU	_RAM+0A9h
Flag			EQU	_RAM+0AAh
_Success		EQU	0
DataToDisplayBCD	EQU	_RAM+0ABh	; 4 bytes
_DataToDisplayLength	EQU	4
DataToDisplayStr	EQU	_RAM+0AFh
_DataToDisplayStrLength	EQU	8+1		; 8 digits + zero-termination
DisplayTimeout		EQU	_RAM+0B8h	; word
P_DataBuf		EQU	_RAM+0BAh
_P_DataBufLength	EQU	4
PowerupCounter		EQU	_RAM+0BEh	; word

;--------------------------------------------------------------------
; Entry point
Start:
	DI
	LD	SP,_Stack
	JP	StandardModeOperation

		CALL	PowerOnInit
;		CALL	StartupDelay
;	XOR	A
;	CALL	RS232_SendByte

		CALL	TurnDisplayOff

		CALL	DiagLED_On
; check terminal activity at power-on

		LD	HL,50000		; about
		LD	(DisplayTimeout),HL
T_Start01:
		CALL	RX_LineState
		JR	Z,T_Start01a	; if RS232 active

		LD	HL,(DisplayTimeout)
		DEC	HL
		LD	(DisplayTimeout),HL
		LD	A,H
		OR	L
		JR	NZ,T_Start01
		JR	T_Start02
; terminal active
T_Start01a:
; Show configuration mode
		CALL	ConfigureMenu
; no terminal activity, continue
T_Start02:
		CALL	DiagLED_Off

#if 0
;--------------------------------------------------------------------
; Check in which mode to operate
		LD	HL,_NV_OperatingMode
		CALL	ReadNV_Loc
		OR	A
		JP	Z,StandardModeOperation
		JP	MikohnModeOperation
#else
		JP	StandardModeOperation
#endif
;--------------------------------------------------------------------
MikohnModeOperation:
#if MIKOHN=1
; Displays 7 decimal digits (BCD format)
; Gets data from serial interface (2400N81)
;
; R: '#'
; W: CR
; R: 0n nn nn nn CR
; W: '#'

; clear char counter
		CALL	ClearCharBuffer
		CALL	ClearUserBuffers

		LD	A,_TestMode
		LD	(UserSelectedMode),A

MStart2b:
	 	CALL	ClearScreen
		LD	A,00h
		LD	(GR_X_CharPosition),A
		LD	A,00h
		LD	(GR_Y_CharPosition),A

		LD	HL,WaitSerialMessage
		CALL	PrintString
MStart2b1:
		LD	HL,50000		; about 20 sec
		LD	(DisplayTimeout),HL
MStart2:
		CALL	ShowDelay
		JR	Z,MStart2a	; if RS232 active
		CALL	RefreshLine
		CALL	RX_LineState
		JR	Z,MStart2a	; if RS232 active
;
		LD	HL,(DisplayTimeout)
		DEC	HL
		LD	(DisplayTimeout),HL
		LD	A,H
		OR	L
		JR	Z,MStart2b
		JP	MStart2
MStart2a:
		CALL	GetRS232_Data
		JP	MStart2b1

;--------------------------------------------------------------------
GetRS232_Data:
; get current char
		CALL	RS232_ReceiveByteW

		LD	A,00h
		LD	(GR_X_CharPosition),A
		LD	A,00h
		LD	(GR_Y_CharPosition),A
		CALL	ClearCharBuffer
; clear data buffer

		CALL	TurnDisplayOff
		CALL	DiagLED_On
		LD	A,_Enter
		CALL	RS232_SendByte
		LD	HL,DataToDisplayBCD
		LD	A,_DataToDisplayLength
		LD	(TempCode),A
#if 1
GetRS232_Data01:
		CALL	RS232_ReceiveByteW
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		DEC	A
		LD	(TempCode),A
		JR	NZ,GetRS232_Data01
#else
		LD	A,12h
		LD	(HL),A
		INC	HL
		LD	A,34h
		LD	(HL),A
		INC	HL
		LD	A,56h
		LD	(HL),A
		INC	HL
		LD	A,0AFh
		LD	(HL),A
#endif

; verify received data (4 bytes) - 7 digits max in BCD format
		LD	HL,DataToDisplayBCD
		LD	DE,DataToDisplayStr
		LD	A,_DataToDisplayLength
		LD	(TempCode),A
; convert data to chars
GetRS232_Data02:
		LD	A,(HL)
		RRCA
		RRCA
		RRCA
		RRCA
		AND	0Fh
		CALL	DisplayHexValueM_01
		LD	(DE),A
		INC	DE
		LD	A,(HL)
		AND	0Fh
		CALL	DisplayHexValueM_01
		LD	(DE),A
		INC	DE
		INC	HL
		LD	A,(TempCode)
		DEC	A
		LD	(TempCode),A
		JR	NZ,GetRS232_Data02
		XOR	A
		LD	(DE),A			; zero-terminate result
; replace leading zeroes ('0') with spaces in char string
		LD	HL,DataToDisplayStr
GetRS232_Data03s:
		LD	A,(HL)
		OR	A
		JR	Z,GetRS232_Data03	; finish
		CP	'0'
		JR	NZ,GetRS232_Data03	; first non-zero=stop
; check if it's the last one
		INC	HL
		XOR	A
		OR	(HL)
		DEC	HL
		JR	Z,GetRS232_Data03
; it's not the last one, replace it
		LD	A,' '
		LD	(HL),A
		INC	HL
		JR	GetRS232_Data03s

GetRS232_Data03:
; Replace '0' to 'O'
		LD	HL,DataToDisplayStr
		LD	B,_DataToDisplayStrLength
GetRS232_Data04:
		LD	A,(HL)
		OR	A
		JR	Z,GetRS232_Data06
		CP	'0'
		JR	NZ,GetRS232_Data05
		LD	(HL),'O'
GetRS232_Data05:
		INC	HL
		DEC	B
		JR	NZ,GetRS232_Data04
GetRS232_Data06:
; Display result (data)
		LD	HL,DataToDisplayStr
		CALL	PrintString
		CALL	DiagLED_Off
		RET
;--------------------------------------------------------------------
DisplayHexValueM_01:
		CP	9+1
		JR	NC,DisplayHexValueM_01a
		ADD	A,'0'
		RET
DisplayHexValueM_01a:
		CP	0Fh+1
		JR	NC,DisplayHexValueM_01b
		ADD	A,'A'-0Ah
		RET
DisplayHexValueM_01b:
		LD	A,'x'	; this should never happen
		RET

#endif
;--------------------------------------------------------------------
StandardModeOperation:

; STANDARD mode - Entry point
		DI			; disable interrupts
		JP	HW_Test		; If success then returns to Begin
Begin:
		JP	RamTest
Begin1:
		LD	SP,_Stack
		CALL	PowerOnInit

		LD	HL,PowerOnMessage
		CALL	RS232_PrintString

; show
; clear char counter
		CALL	ClearCharBuffer
		CALL	ClearUserBuffers

		LD	A,_TestMode
		LD	(UserSelectedMode),A

SStart2b:
	 	CALL	ClearScreen
		LD	A,00h
		LD	(GR_X_CharPosition),A
		LD	A,00h
		LD	(GR_Y_CharPosition),A

		LD	HL,WelcomeString
		CALL	PrintString

		LD	HL,12000		; about 5 sec
		LD	(DisplayTimeout),HL
SStart2:
		CALL	ShowDelay
		JR	Z,Start2a	; if RS232 active
		CALL	RefreshLine
		CALL	RX_LineState
		JR	Z,Start2a	; if RS232 active
;
		LD	HL,(DisplayTimeout)
		DEC	HL
		LD	(DisplayTimeout),HL
		LD	A,H
		OR	L
;		JR	NZ,SStart2
	JR	SStart2			; indefinite loop

	 	CALL	ClearScreen

;	LD	A,'0'
;	CALL	GR_PutCharXY
;	LD	A,'1'
;	CALL	GR_PutCharXY


		LD	A,00h
		LD	(GR_X_CharPosition),A
		LD	A,00h
		LD	(GR_Y_CharPosition),A

; clear char counter
		CALL	ClearCharBuffer
		CALL	ClearUserBuffers


		LD	A,_TestMode
		LD	(UserSelectedMode),A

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
		LD	A,0FFh
		CP	(HL)
		JR	NZ,ModeProcess0a
		INC	HL
		DEC	(HL)
		CP	(HL)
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
		OR	A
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

#if 0
;--------------------------------------------------------------------
UpdateDiagLED:
		PUSH	HL
		LD	HL,(LED_FlashCounter)
		DEC	HL
		LD	A,H
		OR	L
		LD	(LED_FlashCounter),HL
		JR	Z,UpdateDiagLED00

		LD	A,01h
		OR	A
		JR	UpdateDiagLED_Ret
UpdateDiagLED00:
		CALL	GetLED_Status
		JR	NZ,UpdateDiagLED01
;
		CALL	DiagLED_On
		JR	UpdateDiagLED03
UpdateDiagLED01:
		CALL	DiagLED_Off
UpdateDiagLED03:
		LD	HL,_LED_FlashValue
		LD	(LED_FlashCounter),HL
		XOR	A
UpdateDiagLED_Ret:
		POP	HL
		RET
#endif

;--------------------------------------------------------------------
; In: HL = Message Data (null-terminated)
PrintString:
		PUSH	BC
#if 0
; for reversed string order
; check first symbol
		LD	A,(HL)
		OR	A
		JR	Z,PrintStringRet	; if zero length
		LD	C,0		; byte counter
; Reverse message data
PrintString01:
		LD	A,(HL)
		INC	C
		OR	A
		JR	Z,PrintString02
; check the next symbol
		INC	HL
		JR	PrintString01
PrintString02:
		DEC	HL
		DEC	C
		JR	Z,PrintStringRet	; finish
PrintString03:
		LD	A,(HL)
; convert char to the code suitable for bitmap table lookup
		CALL	DOS2Koi7n2
; check where to place result data depending on the mode
		PUSH	BC
		LD	B,A	; keep accumulator
		LD	A,(UserSelectedMode)
		CP	_AlternateMode
		LD	A,B	; restore accumulator
		POP	BC
		JR	NZ,PrintString04x
		CALL	GR_PutCharXY	; use Real Screen
		JR	PrintString02
PrintString04x:
		PUSH	BC
		LD	B,A	; keep accumulator
		LD	A,(UserSelectedMode)
		CP	_TestMode
		LD	A,B	; restore accumulator
		POP	BC
		JR	NZ,PrintString04
		CALL	GR_PutCharXY	; use Real Screen
		JR	PrintString02
PrintString04:
		PUSH	BC
		LD	B,A	; keep accumulator
		LD	A,(UserSelectedMode)
		CP	_RunningMode
		LD	A,B	; restore accumulator
		POP	BC
		JR	NZ,PrintStringRet		; do nothing if wrong mode
		CALL	VR_PutCharXY	; use Virtual Screen
		JR	PrintString02
#else
; for normal string order
; check symbol
PrintString03n:
		LD	A,(HL)
		OR	A
		JR	Z,PrintStringRet	; if zero length

; convert char to the code suitable for bitmap table lookup
		CALL	DOS2Koi7n2
; check where to place result data depending on the mode
		PUSH	BC
		LD	B,A	; keep accumulator
		LD	A,(UserSelectedMode)
		CP	_AlternateMode
		LD	A,B	; restore accumulator
		POP	BC
		JR	NZ,PrintString04xn
		CALL	GR_PutCharXY	; use Real Screen
		JR	PrintString02n
PrintString04xn:
		PUSH	BC
		LD	B,A	; keep accumulator
		LD	A,(UserSelectedMode)
		CP	_TestMode
		LD	A,B	; restore accumulator
		POP	BC
		JR	NZ,PrintString04n
		CALL	GR_PutCharXY	; use Real Screen
		JR	PrintString02n
PrintString04n:
		PUSH	BC
		LD	B,A	; keep accumulator
		LD	A,(UserSelectedMode)
		CP	_RunningMode
		LD	A,B	; restore accumulator
		POP	BC
		JR	NZ,PrintStringRet		; do nothing if wrong mode
		CALL	VR_PutCharXY	; use Virtual Screen
		JR	PrintString02n
PrintString02n:
		INC	HL
		JR	PrintString03n
#endif
PrintStringRet:
		POP	BC
		RET

;--------------------------------------------------------------------
ConfigureMenu:
		LD	HL,ConfigurationMenuMessage
		CALL	RS232_PrintString
ConfigureMenu01:
		CALL	RS232_ReceiveByteW
		LD	B,A
		CP	'0'
		JR	Z,ConfigureMenu02	; 
		CP	'1'
		JR	Z,ConfigureMenu03	; 
		CP	_ESC
		JP	Z,ConfigureMenuRet		; ESC was pressed
		CP	_Enter
		JP	Z,ConfigureMenuRet	; ENTER was pressed
		JR	ConfigureMenuRet
; set Standard panel operating mode
ConfigureMenu02:
		LD	HL,_NV_OperatingMode
		LD	A,H
		LD	(EE_AddressH),A
		LD	A,L
		LD	(EE_AddressL),A
		LD	A,00h		; standard panel
		LD	(EE_DataL),A
		CALL	WriteByteToEE
		JR	ConfigureMenuRet
; set MIKOHN operatiung mode
ConfigureMenu03:
		LD	HL,_NV_OperatingMode
		LD	A,H
		LD	(EE_AddressH),A
		LD	A,L
		LD	(EE_AddressL),A
		LD	A,0FFh		; MIKOHN mode
		LD	(EE_DataL),A
		CALL	WriteByteToEE
		JR	ConfigureMenuRet
ConfigureMenuRet:
		RET

;--------------------------------------------------------------------
WelcomeString:
;		DB	"ПРОВЕРКА-0123456789#",0
#if _ScreenUnits=1
		DB	"T-#",0
#endif
#if _ScreenUnits=2
		DB	"TEST-#",0
#endif
#if _ScreenUnits=3
		DB	"TEST-01#",0
#endif
#if _ScreenUnits=4
		DB	"TEST-0123#",0
#endif
#if _ScreenUnits=5
		DB	"TEST-0123456#",0
#endif
#if _ScreenUnits=6
		DB	"TEST-0123456789#",0
#endif
#if _ScreenUnits=7
		DB	"TEST-0123456789AB#",0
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
		CALL	RS232_ReceiveByteWE
		JR	Z,UserDialogueRet	; timeout (nothing on serial port)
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
_SpeedConst	EQU	13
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
		LD	(LengthOfRunningString),A
		LD	HL,CharBuffer
		LD	DE,RunningString
		LD	B,00h
		LD	A,_RunningStringLength
		LD	C,A
		LDIR

#if (_CharSizeX+_CharInterval)==6
; ==5+1
		LD	A,(LengthOfRunningString)

		CP	_PanelSizeInChars+1
		JR	C,RM01a
		LD	A,(LengthOfRunningString)
		SUB	_PanelSizeInChars

		LD	L,A
		LD	H,0
		LD	D,H
		LD	E,L
		ADD	HL,HL	;
		ADD	HL,HL	;
		ADD	HL,DE
		ADD	HL,DE	; =*(2*2+2)=*6

		LD	(MaxShiftPosition),HL

		LD	HL,0000h
		LD	(ShiftPosition),HL

		CALL	SetVirtualScreen
		CALL	UpdateRealScreen

		JR	RM02
RM01a:
#if 1
; string length is less than screen size
		LD	HL,01
		LD	(MaxShiftPosition),HL

;		CALL	SetVirtualScreen
; set initial RealScreen Position Inside Virtual Screen
		LD	HL,00
		LD	(ShiftPosition),HL
		CALL	UpdateRealScreen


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
RunningModeRet:
		JP	UserDialogue02	; go to the main routine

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
		CP	_PanelSizeInChars+1
		JR	C,RunningModeRealtimeRet

#if 1
		LD	DE,(MaxShiftPosition)
#else
		LD	DE,0000h
#endif
		LD	HL,(ShiftPosition)
#if 1
		INC	HL
#else
		DEC	HL
#endif

; compare HL with DE
		LD	A,H
		SUB	D
		JR	NZ,RunningModeRealtime1
		LD	A,L
		SUB	E
		JR	NZ,RunningModeRealtime1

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

		LD	HL,RunningString
		CALL	PrintString
		RET

;--------------------------------------------------------------------
TurnDisplayOff:
		PUSH	AF
        	LD	A,(RamLED_ControlReg)
		SET	_DisableSelect,A	; turn off display
		LD	(RamLED_ControlReg),A
		OUT	(LED_ControlReg),A
		POP	AF
		RET

;--------------------------------------------------------------------
GetLED_Status:
        	LD	A,(RamModeReg)
		BIT	_DiagnosticsLED,A
		RET

;--------------------------------------------------------------------
DiagLED_On:
		PUSH	AF
        	LD	A,(RamModeReg)
		SET	_DiagnosticsLED,A	; turn the LED on
		LD	(RamModeReg),A
		OUT	(ModeReg),A
		POP	AF
		RET

;--------------------------------------------------------------------
DiagLED_Off:
		PUSH	AF
        	LD	A,(RamModeReg)
		RES	_DiagnosticsLED,A	; turn the LED off
		LD	(RamModeReg),A
		OUT	(ModeReg),A
		POP	AF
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

; clear chars counters
		XOR	A
		LD	(LengthOfString01),A
		LD	(LengthOfString02),A
		LD	(LengthOfRunningString),A

		POP	BC
		POP	DE
		POP	HL
		RET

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

;--------------------------------------------------------------------
DOS2Koi7n2:
		PUSH	HL
		PUSH	DE
		LD	E,A
; check range 080h.. 0FFh
		SUB	080h
		JR	C,DOS2Koi7n2_01	; out of range

		LD	HL,DOS2Koi7n2_Table
		LD	A,E
		SUB	080h
		LD	E,A
		LD	D,0
		ADD	HL,DE
		LD	A,(HL)		; get value from table
		JR	DOS2Koi7n2_Ret

DOS2Koi7n2_01:
		LD	A,E
		JR	DOS2Koi7n2_Ret

DOS2Koi7n2_Ret:
		POP	DE
		POP	HL
		RET
;--------------------------------------------------------------------
DOS2Koi7n2_Table:
#include dos2k7n2.asm
;--------------------------------------------------------------------
Convert_EN2RU:
		PUSH	HL
		PUSH	DE
		LD	E,A
; check range ' '.. 7Fh
		SUB	' '
		JR	C,Convert_EN2RU_01	; out of range
		LD	A,E
		SUB	7Fh+1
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
		DB	"--------------------"
		DB	CR,LF

		DB	"- Строка №1:       -",CR,LF
		DB	"*---5----0----5----0"
		DB	CR,LF
		DB	0

;--------------------------------------------------------------------
AlternateModeMenu2:
		DB	"--------------------"
		DB	CR,LF

		DB	"- Строка №2:       -",CR,LF
		DB	"*---5----0----5----0"
		DB	CR,LF
		DB	0

;--------------------------------------------------------------------
RunningModeMenu:
		DB	CR,LF

		DB	"- Введите бегущую строку: -",CR,LF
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
WaitSerialMessage:
		DB	'.',0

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

;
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
_WaitTimeout	EQU	0FFFFh
_WaitTimeoutG	EQU	8
; ret: Zero flag is set if timeout (got nothing during specified time)
RS232_ReceiveByteWE:
; check RX line
		PUSH	HL
		PUSH	DE
		LD	D,_WaitTimeoutG
		LD	HL,_WaitTimeout
RS232_ReceiveByteWE1:
		IN	A,(StatusReg)
		BIT	_RX,A
		JR	NZ,RS232_ReceiveByteWE2
; check flag
		LD	A,(SerialOkFlag)
		OR	A
		JR	Z,RS232_ReceiveByteWE_Ret
		JR	RS232_ReceiveByteWE3
RS232_ReceiveByteWE2:
		LD	A,01
		LD	(SerialOkFlag),A
		DEC	HL
		LD	A,H
		OR	L
		JR	NZ,RS232_ReceiveByteWE1
		DEC	D
		JR	NZ,RS232_ReceiveByteWE1
RS232_ReceiveByteWE_Ret:
		POP	DE
		POP	HL
		XOR	A
		LD	(SerialOkFlag),A
		RET
RS232_ReceiveByteWE3:
		POP	DE
		POP	HL
		JR	RS232_ReceiveByte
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

		LD	A,01	;
		OR	A	; reset zero flag
		LD	A,C
		JR	RX_Ret
RX_Error:
		LD	A,01	;
		OR	A	; reset zero flag
		LD	A,00
RX_Ret:
		POP	BC
		RET

;--------------------------------------------------------------------
; Get data from PDAT line
; Hardware: Mikohn1 project
GetDigitalData:
		PUSH	HL
		PUSH	DE
		PUSH	BC
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JP	NZ,GetDigitalDataErr

		LD	A,(RamModeReg)
		SET	_PCLK,A
		LD	B,A
		RES	_PCLK,A
		LD	C,A
; set PCLK
		LD	A,B
		OUT	(ModeReg),A
; set waiting timeout
		LD	HL,100		; ???
; wait for start condition
; Read PDAT
GetDigitalData01:
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	NZ,GetDigitalData02
; still no start pulse
		DEC	HL
		LD	A,H
		OR	L
		JR	NZ,GetDigitalData01
; timeout occured
		JP	GetDigitalDataErr
GetDigitalData02:
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
		NOP
; set data buffer
		LD	HL,P_DataBuf
		LD	D,_P_DataBufLength
GetDigitalDataC:
		LD	(HL),0		; initialize data
; #0
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	0,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
; #1
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	1,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
; #2
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	2,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
; #3
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	3,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
; #4
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	4,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
; #5
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	5,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
; #6
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	6,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
; #7
; set PCLK
		LD	A,C
		OUT	(ModeReg),A
; wait minimum set-data interval
		NOP
; read data
		IN	A,(StatusReg)
		BIT	_PDAT,A
		JR	Z,GetDigitalDataA01
		SET	7,(HL)
; reset PCLK
		LD	A,C
		OUT	(ModeReg),A
		NOP
		
GetDigitalDataA01:
		INC	HL
		DEC	D
		JP	NZ,GetDigitalDataC	; get next byte
GetDigitalDataErr:
; error condition
		XOR	A
GetDigitalDataRet:
		POP	BC
		POP	DE
		POP	HL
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

#if 0
;--------------------------------------------------------------------
ClearVirtualScreen:
		PUSH	HL
		PUSH	DE
		PUSH	BC
		LD	HL,_VirtualScreenRAM
		LD	DE,_VirtualScreenRAM+1
		LD	BC,_VirtualScrSizeX_Bytes*_VirtualScreenSizeY
		LD	(HL),00h
		LDIR
		POP	BC
		POP	DE
		POP	HL
		RET
#endif

;--------------------------------------------------------------------
; Refreshes next line (copies data from VideoRAM to LED panel)
RefreshLine:
		PUSH	HL
		PUSH	DE
		PUSH	BC

; update screen contents (current line)

; speed optimized (version 2)
		LD	HL,(RefreshAddress)

		LD	A,(RefreshRowCounter)
		AND	07h
		LD	D,A
		LD	A,(RamLED_ControlReg)
		AND	11110000b
		OR	D
		RES	_DisableSelect,A
		LD	D,A
; turn off the display
		LD	A,(RamLED_ControlReg)
		SET	_DisableSelect,A
		OUT	(LED_ControlReg),A
; required to avoid illuminating LEDs in the next row
		NOP
		NOP
		NOP

#if _ScreenUnits>0
		LD	C,Reg00
		OUTI
		INC	C
		OUTI
#endif
#if _ScreenUnits>1
		INC	C
		OUTI
		INC	C
		OUTI
#endif
#if _ScreenUnits>2
		INC	C
		OUTI
		INC	C
		OUTI
#endif
#if _ScreenUnits>3
		INC	C
		OUTI
		INC	C
		OUTI
#endif
#if _ScreenUnits>4
		INC	C
		OUTI
		INC	C
		OUTI
#endif
#if _ScreenUnits>5
		INC	C
		OUTI
		INC	C
		OUTI
#endif
#if _ScreenUnits>6
		INC	C
		OUTI
		INC	C
		OUTI
#endif
#if _ScreenUnits>7
	Error	"Not supported"
#endif
;		INC	C
;		OUTI
;		INC	C
;		OUTI
;		INC	C
;		OUTI
;		INC	C
;		OUTI
;		INC	C
;		OUTI
;		INC	C
;		OUTI
;		INC	C
;		OUTI
;		INC	C
;		OUTI
;		INC	C
;		OUTI
 
; turn on the display (the current line becomes active)
		LD	A,D
;	SET	_DisableSelect,A
		OUT	(LED_ControlReg),A
;	RES	_DisableSelect,A
;	OUT	(LED_ControlReg),A

		LD	A,(RefreshRowCounter)
		INC	A
		CP	_ScreenSizeY
		JR	C,RefreshLine01		; continue to the next row
;< all rows are processed, reset to the first row >
		XOR	A
		LD	HL,_VideoRAM
RefreshLine01:
		LD	(RefreshRowCounter),A
		LD	(RefreshAddress),HL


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
		SET	_DisableSelect,A	; turn off display
		LD	(RamModeReg),A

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
		LD	A,05
		LD	(SpeedValue),A
		CALL	UpdateSpeedVar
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

; now we've got maximum value for ShiftPosition
#else
		ERROR
#endif

		RET

;--------------------------------------------------------------------
; VideoRAM and registers:
;
; R00      R01          Rnn
; 0000     0001         000n
; 76543210 76543210 ... 76543210
; 76543210 76543210 ... 76543210
; ...
; 76543210 76543210 ... 76543210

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
		SUB	(_ScreenSizeX+0)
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
#if _ScreenUnits=1
; then _ScreenSizeX_Bytes=2
		LD	A,(GR_Y_CharPosition)
		LD	E,A
		LD	D,00h
		LD	H,D
		LD	L,E
		ADD	HL,HL	;*2
#endif
#if _ScreenUnits=2
; then _ScreenSizeX_Bytes=4
		LD	A,(GR_Y_CharPosition)
		LD	E,A
		LD	D,00h
		LD	H,D
		LD	L,E
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
#endif
#if _ScreenUnits=3
; then _ScreenSizeX_Bytes=6
		LD	A,(GR_Y_CharPosition)
		LD	E,A
		LD	D,00h
		LD	H,D
		LD	L,E
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,DE	;+n
		ADD	HL,DE	;+n
#endif
#if _ScreenUnits=4
; then _ScreenSizeX_Bytes=8
		LD	A,(GR_Y_CharPosition)
		LD	E,A
		LD	D,00h
		LD	H,D
		LD	L,E
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
#endif
#if _ScreenUnits=5
; then _ScreenSizeX_Bytes=10
		LD	A,(GR_Y_CharPosition)
		LD	E,A
		LD	D,00h
		LD	H,D
		LD	L,E
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,DE	;+n
		ADD	HL,DE	;+n
#endif
#if _ScreenUnits=6
; then _ScreenSizeX_Bytes=12
		LD	A,(GR_Y_CharPosition)
		LD	E,A
		LD	D,00h
		LD	H,D
		LD	L,E
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,DE	;+n
		ADD	HL,DE	;+n
		ADD	HL,HL	;*2
#endif
#if _ScreenUnits=7
; then _ScreenSizeX_Bytes=14
		LD	A,(GR_Y_CharPosition)
		LD	E,A
		LD	D,00h
		LD	H,D
		LD	L,E
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,DE	;+n
		ADD	HL,DE	;+n
		ADD	HL,DE	;+n
		ADD	HL,HL	;*2
#endif
		LD	D,H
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
#if _CharTableSize=8
; assume that _CharTableSise = 8
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
#else
	Error	"Not supported"
#endif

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
		LD	A,(BitMaskH)
		AND	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(BitMaskL)
		AND	(HL)
		LD	(HL),A
		DEC	HL
		
; place char
		LD	A,(DE)	; get current bitmap byte of char
; align to the left
	ADD	A,A
	ADD	A,A
	ADD	A,A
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
		SUB	_ScreenSizeX
		JR	NC,GR_PutCharXY_OutOfRange1
		
; update X position
		LD	A,(GR_X_CharPosition)
		ADD	A,_CharSizeX+_CharInterval
		LD	(GR_X_CharPosition),A
		JR	GR_PutCharXY_Ret
GR_PutCharXY_OutOfRange1:
#if 0
; overwrite display on overflow condition
; reset position
		XOR	A
		LD	(GR_X_CharPosition),A
#else
; ignore overflow
		LD	A,_ScreenSizeX
		LD	(GR_X_CharPosition),A
#endif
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
;		SUB	(_VirtualScrSizeX+0)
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
; assume _VirtualScreenSizeX_Bytes=256 
#if _VirtualScrSizeX_Bytes!=256
	Error	"Not supported"
#endif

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
		LD	L,A
		LD	H,00h
; assume that _CharTableSize = 8
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2

		LD	DE,CharTable
		ADD	HL,DE
; now we have char address
		LD	D,H
		LD	E,L

		LD	HL,(VRAM_Pointer)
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
		LD	A,(BitMaskH)
		AND	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(BitMaskL)
		AND	(HL)
		LD	(HL),A
		DEC	HL
		
; place char
		LD	A,(DE)	; get current bitmap byte of char
; align to the left
	ADD	A,A
	ADD	A,A
	ADD	A,A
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
; HL=HL+(table record size=2)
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
		JR	CopyV2R0n
		JR	CopyV2R1n
		JR	CopyV2R2n
		JR	CopyV2R3n
		JR	CopyV2R4n
		JR	CopyV2R5n
		JR	CopyV2R6n
		JR	CopyV2R7n
;		NOP
;--------------------------------------------------------------------
#if 1
CopyV2R0n:
		LD	A,(DE)
		LD	(HL),A
		RET
CopyV2R1n:
		LD	A,(DE)
		RLCA
		AND	0FEh
		LD	B,A
		INC	DE
		LD	A,(DE)
		RLCA
		AND	01h
		OR	B
		LD	(HL),A
		DEC	DE
		RET
CopyV2R2n:
		LD	A,(DE)
		RLCA
		RLCA
		AND	0FCh
		LD	B,A
		INC	DE
		LD	A,(DE)
		RLCA
		RLCA
		AND	03h
		OR	B
		LD	(HL),A
		DEC	DE
		RET
CopyV2R3n:
		LD	A,(DE)
		RLCA
		RLCA
		RLCA
		AND	0F8h
		LD	B,A
		INC	DE
		LD	A,(DE)
		RLCA
		RLCA
		RLCA
		AND	07h
		OR	B
		LD	(HL),A
		DEC	DE
		RET
CopyV2R4n:
		LD	A,(DE)
		RLCA
		RLCA
		RLCA
		RLCA
		AND	0F0h
		LD	B,A
		INC	DE
		LD	A,(DE)
		RLCA
		RLCA
		RLCA
		RLCA
		AND	0Fh
		OR	B
		LD	(HL),A
		DEC	DE
		RET
CopyV2R5n:
		LD	A,(DE)
		RRCA
		RRCA
		RRCA
		AND	0E0h
		LD	B,A
		INC	DE
		LD	A,(DE)
		RRCA
		RRCA
		RRCA
		AND	1Fh
		OR	B
		LD	(HL),A
		DEC	DE
		RET
CopyV2R6n:
		LD	A,(DE)
		RRCA
		RRCA
		AND	0C0h
		LD	B,A
		INC	DE
		LD	A,(DE)
		RRCA
		RRCA
		AND	3Fh
		OR	B
		LD	(HL),A
		DEC	DE
		RET
CopyV2R7n:
		LD	A,(DE)
		RRCA
		AND	080h
		LD	B,A
		INC	DE
		LD	A,(DE)
		RRCA
		AND	7Fh
		OR	B
		LD	(HL),A
		DEC	DE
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
#if (_CharSizeX+_CharInterval)==5
; 5 bit mask table
; 00
		LD	HL,1111 1111 1110 0000b
		RET
; 01
		LD	HL,1111 1111 1100 0001b
		RET
; 02
		LD	HL,1111 1111 1000 0011b
		RET
; 03
		LD	HL,1111 1111 0000 0111b
		RET
; 04
		LD	HL,1111 1110 0000 1111b
		RET
; 05
		LD	HL,1111 1100 0001 1111b
		RET
; 06
		LD	HL,1111 1000 0011 1111b
		RET
; 07
		LD	HL,1111 0000 0111 1111b
		RET
#endif
#if (_CharSizeX+_CharInterval)==6
; 6 bit mask table (new)
; 00
		LD	HL,0000 0011 1111 1111b
		RET
; 01
		LD	HL,1000 0001 1111 1111b
		RET
; 02
		LD	HL,1100 0000 1111 1111b
		RET
; 03
		LD	HL,1110 0000 0111 1111b
		RET
; 04
		LD	HL,1111 0000 0011 1111b
		RET
; 05
		LD	HL,1111 1000 0001 1111b
		RET
; 06
		LD	HL,1111 1100 0000 1111b
		RET
; 07
		LD	HL,1111 1110 0000 0111b
		RET
#endif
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

#if (_CharSizeX+_CharInterval)==7
; 8 bit mask table
; 00
		LD	HL,0FF00h
		RET
; 01
		LD	HL,0FE01h
		RET
; 02
		LD	HL,0FC03h
		RET
; 03
		LD	HL,0F807h
		RET
; 04
		LD	HL,0F00Fh
		RET
; 05
		LD	HL,0E01Fh
		RET
; 06
		LD	HL,0C03Fh
		RET
; 07
		LD	HL,0807Fh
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
		JP	ShiftCh0n
		JP	ShiftCh1n
		JP	ShiftCh2n
		JP	ShiftCh3n
		JP	ShiftCh4n
		JP	ShiftCh5n
		JP	ShiftCh6n
		JP	ShiftCh7n
ShiftCh0n:
		LD	A,(TempCode)
		OR	(HL)
		LD	(HL),A
		RET
ShiftCh1n:
		LD	A,(TempCode)
		RRCA
		AND	7Fh
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RRCA
		AND	80h
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh2n:
		LD	A,(TempCode)
		RRCA
		RRCA
		AND	3Fh
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RRCA
		RRCA
		AND	0C0h
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh3n:
		LD	A,(TempCode)
		RRCA
		RRCA
		RRCA
		AND	1Fh
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RRCA
		RRCA
		RRCA
		AND	0E0h
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh4n:
		LD	A,(TempCode)
		RRCA
		RRCA
		RRCA
		RRCA
		AND	0Fh
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RRCA
		RRCA
		RRCA
		RRCA
		AND	0F0h
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh5n:
		LD	A,(TempCode)
		RLCA
		RLCA
		RLCA
		AND	07h
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RLCA
		RLCA
		RLCA
		AND	0F8h
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh6n:
		LD	A,(TempCode)
		RLCA
		RLCA
		AND	03h
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RLCA
		RLCA
		AND	0FCh
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh7n:
		LD	A,(TempCode)
		RLCA
		AND	01h
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RLCA
		AND	0FEh
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET

;--------------------------------------------------------------------
PowerOnMessage:
		DB	CR,LF
		DB	"--------------------------"
		DB	"--------------------------"
		DB	CR,LF
		DB	"Version 2003-0102         "
		DB	"                          "
;		DB	"Manufactured by ",22h,"Syndicat",22h
;               DB      " company. Tel:(3272)509810"
;		DB	CR,LF
;		DB	"   support e-mail: syndicat"
;		DB	"@kaznet.kz v2001-0127A   "
		DB	CR,LF
		DB	"--------------------------"
		DB	"--------------------------"
		DB	CR,LF
		DB	00h

;--------------------------------------------------------------------
ConfigurationMenuMessage:
		DB	CR,LF
		DB	"--------------------------"
		DB	CR,LF
		DB	"> Configuration mode     <"
		DB	CR,LF
		DB	"Set operating type        "
		DB	CR,LF
		DB	" 0 - Standard LED panel   "
		DB	CR,LF
		DB	" 1 - MIKOHN Data receiver "
		DB	CR,LF
		DB	00h
		
;--------------------------------------------------------------------
CharTable:
#include chars.asm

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
HW_Test:
		XOR	A
		SET	_TX,A
; initialize hardware registers
		OUT	(ModeReg),A

		XOR	A
		SET	_DisableSelect,A	; turn off display
		OUT	(LED_ControlReg),A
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
		SET	_DiagnosticsLED,A
		SET	_TX,A
		OUT	(ModeReg),A

		XOR	A
		SET	_DisableSelect,A	; turn off display
		OUT	(LED_ControlReg),A
; Fill RAM
		LD	HL,_RAM
		LD	BC,_RAM_Size
FillCycle:
		LD	(HL),L
		LD	A,(HL)
		CP	L
		JR	NZ,FillError
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,FillCycle
; fill process finished ok

; turn off the diagnostics LED
		XOR	A
		RES	_DiagnosticsLED,A
		OUT	(ModeReg),A
		JP	RamTestRet

;--------------------------------------------------------------------
FillError:
		XOR	A
		SET	_TX,A
; initialize hardware registers
		OUT	(ModeReg),A

		XOR	A
		SET	_DisableSelect,A	; turn off display
		OUT	(LED_ControlReg),A

		XOR	A
		SET	_DisableSelect,A	; turn off display
; initialize hardware registers
		OUT	(LED_ControlReg),A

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
StartupDelay:
		LD	A,0FFh
StartupDelay01:
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		DEC	A
		JR	NZ,StartupDelay01

		RET

;--------------------------------------------------------------------
EE_PollingError:
		LD	A,_EE_PollingError
		JP	CriticalError0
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
		SET	_DiagnosticsLED,A
		OUT	(ModeReg),A

		XOR	A
		SET	_DisableSelect,A
		OUT	(LED_ControlReg),A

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
		OUT	(ModeReg),A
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
; in: EE_AddressH, EE_AddressL
; out: EE_DataL
ReadByteFromEE:
			CALL	EE_Start	; start bit

			LD	A,(EE_AddressH)
			AND	07h
			ADD	A,A
			OR	_EE_WRITE	; "DUMMY WRITE"
;			CALL	ProcessPageBits
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			JP	NZ,EE_NoAckError

; send 8-bit (8 bits are valid) of address
			LD	A,(EE_AddressL)
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			JP	NZ,EE_NoAckError

			CALL	EE_Start	; start bit

			LD	A,(EE_AddressH)
			AND	07h
			ADD	A,A
			OR	_EE_READ	; READ
;			CALL	ProcessPageBits
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			JP	NZ,EE_NoAckError

			CALL	GetEE_Data8
			CALL	CheckEE_Ack	; there's no ACK this time
			CALL	EE_Stop		; stop bit
			LD	A,(EE_DataL)
			RET

;--------------------------------------------------------------------
ProcessPageBits:
#if 0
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

			LD	A,(EE_AddressH)
			AND	07h
			ADD	A,A
			OR	_EE_WRITE	; "DUMMY WRITE"
;			CALL	ProcessPageBits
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
#if 1
; Polling procedure to check if WRITE command is finished
; polling for a low ACK bit
			LD	A,40
			LD	(PollCounter),A
Polling:
			CALL	EE_Start	; start bit

			LD	A,(EE_AddressH)
			AND	07h
			ADD	A,A
			OR	_EE_WRITE	; "DUMMY WRITE"
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			JR	Z,PollingOk

			LD	A,(PollCounter)
			DEC	A
			LD	(PollCounter),A
			JR	NZ,Polling
			JP	EE_PollingError
PollingOk:
; Testing shows that PollCounter value is 25h here
;;		LD	A,(PollCounter)
;;		CALL	DisplayHexValue
		

#endif
;			CALL	Delay10ms
			RET

#if 0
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
#endif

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
			LD	A,(RamModeReg)
			RES	_NotSDA_OUT,A
			LD	(RamModeReg),A
			OUT	(ModeReg),A
			JP	EE_Delay
;--------------------------------------------------------------------
EE_ResetData:
			LD	A,(RamModeReg)
			SET	_NotSDA_OUT,A
			LD	(RamModeReg),A
			OUT	(ModeReg),A
			JP	EE_Delay
;--------------------------------------------------------------------
EE_SetClock:
			LD	A,(RamModeReg)
			SET	_SCL_OUT,A
			LD	(RamModeReg),A
			OUT	(ModeReg),A
			JP	EE_Delay

;--------------------------------------------------------------------
EE_ResetClock:
			LD	A,(RamModeReg)
			RES	_SCL_OUT,A
			LD	(RamModeReg),A
			OUT	(ModeReg),A
			JP	EE_Delay

;--------------------------------------------------------------------
; read NVRAM location (HL)
ReadNV_Loc:
			LD	A,H
			LD	(EE_AddressH),A
			LD	A,L
			LD	(EE_AddressL),A
			CALL	ReadByteFromEE
			RET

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
;;			CALL	PrepareRunningScreen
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
TestReadAllEE:
		LD	HL,0

		LD	A,H
		LD	(EE_AddressH),A
		LD	A,L
		LD	(EE_AddressL),A
		LD	A,49h
		LD	(EE_DataL),A
		CALL	WriteByteToEE

		LD	HL,10h
		LD	A,H
		LD	(EE_AddressH),A
		LD	A,L
		LD	(EE_AddressL),A
		LD	A,0BCh
		LD	(EE_DataL),A
		CALL	WriteByteToEE

		LD	HL,2047
		LD	A,H
		LD	(EE_AddressH),A
		LD	A,L
		LD	(EE_AddressL),A
		LD	A,067h
		LD	(EE_DataL),A
		CALL	WriteByteToEE

		LD	HL,0
		LD	DE,2048	; 16384/8
TestReadEE_01:
		LD	A,H
		LD	(EE_AddressH),A
		LD	A,L
		LD	(EE_AddressL),A
		CALL	ReadByteFromEE
		CALL	DisplayHexValue
		LD	A,' '
		CALL	RS232_SendByte
		INC	HL
		DEC	DE
		LD	A,D
		OR	E
		JR	NZ,TestReadEE_01

		END

