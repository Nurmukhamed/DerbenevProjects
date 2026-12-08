; ------------------------
; LED PANEL Project
; ------------------------
; Date: May 01, 2003 Rev.A
; 

#include moto.h

#define END .end
#define DB .byte
#define DW .word

; EEPROM 24LCxx (08/16)
EEPROM_TYPE		EQU	08

KAZAKH 			EQU	1

; number of 'units' (1 unit=7*16 pixels)
_ScreenUnits		EQU	7
; supported values 1..7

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
_CharBufferLength	EQU	_PanelSizeInChars		;18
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
LengthOfRunningString	EQU	_RAM+87h	; word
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
SerialOkFlag		EQU	_RAM+0A1h	; byte
RamLED_ControlReg	EQU	_RAM+0A2h

EE_Address		EQU	_RAM+0A3h
EE_AddressL		EQU	EE_Address+0
EE_AddressH		EQU	EE_Address+1
EE_DataL		EQU	_RAM+0A5h
EE_Command		EQU	_RAM+0A6h
ByteCounter		EQU	_RAM+0A7h
ErrorCode		EQU	_RAM+0A8h
PollCounter		EQU	_RAM+0A9h
HexValue		EQU	_RAM+0AAh
Flag			EQU	_RAM+0ABh
_Success		EQU	0
_AlignLeft		EQU	1
DataToDisplayBCD	EQU	_RAM+0ACh	; 4 bytes
_DataToDisplayLength	EQU	4
DataToDisplayStr	EQU	_RAM+0B0h
_DataToDisplayStrLength	EQU	8+1		; 8 digits + zero-termination
DisplayTimeout		EQU	_RAM+0B9h	; word
;P_DataBuf		EQU	_RAM+0BBh
;_P_DataBufLength	EQU	4
;PowerupCounter		EQU	_RAM+0BFh	; word
AlignmentFlag		EQU	_RAM+0C0h
ScreenToUse		EQU	_RAM+0C1h	; byte
_RealScreen		EQU	00h
_VirtualScreen		EQU	0FFh

RunningString		EQU	_RAM+100h	; for 512 chars
_RunningStringLength	EQU	250
CharBufferL		EQU	_RAM+300h	; for 24 symbols - 256 for the case
CharBuffer		EQU	_RAM+500h	; for 24 symbols - 256 for the case

;--------------------------------------------------------------------
_VideoRAM		EQU	_RAM+1000h
_VideoRAM_Size		EQU	_ScreenSizeY*(_ScreenSizeX_Bytes+1)

_VirtualScreenSizeX	EQU	(256*(_CharSizeX+_CharInterval)	; 256 chars * char size (incl. spacing)
_VirtualScrSizeX_Bytes	EQU	256	; for easy calculations = 256 ; (_ScreenSizeX+7)/8 
_VirtualScreenSizeY	EQU	8
_VirtualScreenRAM	EQU	_RAM+2000h


;--------------------------------------------------------------------
; Error codes:
_EE_NoAckError		EQU	01h
_EE_PollingError	EQU	02h
_RangeError01		EQU	03h
_RangeError02		EQU	04h
_RangeError03		EQU	05h

;--------------------------------------------------------------------
EEPROM_Buffer		EQU	_RAM+6000h
#if EEPROM_TYPE=08
_EEPROM_Size		EQU	1024
#endif
#if EEPROM_TYPE=16
_EEPROM_Size		EQU	2048
#endif

; Addresses in EEPROM
_NV_Signature		EQU	0000h	; word
_NV_OperatingMode	EQU	0002h	; byte
; 0xFF - no EEPROM operations
; 0x5A - Automatic Mode (no PC)
_NoEEPROM		EQU	55h
_AutomaticMode		EQU	5Ah

_NV_AlignmentFlag	EQU	0003h	; byte
_NV_Speed		EQU	0004h	; byte
_NV_TextBuffer		EQU	0030h	; zero-terminated text string


;--------------------------------------------------------------------
; Entry point
Start:
		DI			; disable interrupts
		LD	SP,_Stack
		JP	StandardModeOperation

;--------------------------------------------------------------------
StandardModeOperation:
; STANDARD mode - Entry point
		JP	HW_Test		; If success then returns to Begin
Begin:
		JP	RamTest
Begin1:
		LD	SP,_Stack
		CALL	PowerOnInit
		
		CALL	DiagLED_On
		LD	HL,PowerOnMessage
		CALL	RS232_PrintString
		CALL	DiagLED_Off
; show
; clear char counter
		CALL	ClearCharBuffer
		CALL	ClearUserBuffers

		LD	A,_TestMode
		LD	(UserSelectedMode),A

SStart2b:
;	 	CALL	ClearScreen
		LD	HL,WelcomeString
		CALL	GR_PrintString

		LD	HL,4200		; about 2 sec
		LD	(DisplayTimeout),HL
SStart2:
		CALL	ShowDelay
		JR	Z,Start_Cfg	; if RS232 active
		CALL	RefreshLine
		CALL	RX_LineState
		JR	Z,Start_Cfg	; if RS232 active
;
		LD	HL,(DisplayTimeout)
		DEC	HL
		LD	(DisplayTimeout),HL
		LD	A,H
		OR	L
		JR	NZ,SStart2
;	JR	SStart2			; indefinite loop

		JR	SStart2a
Start_Cfg:
; Show configuration mode
		CALL	DiagLED_On
		CALL	TurnDisplayOff
		CALL	ConfigureMenu
		CALL	DiagLED_Off

SStart2a:
		CALL	TurnDisplayOff
		CALL	ReadEEPROM_Data
; check for Automatic mode
		LD	HL,EEPROM_Buffer+_NV_OperatingMode
		LD	A,_NoEEPROM
		CP	(HL)
		JR	Z,StartNoEEprom
;		LD	A,_AutomaticMode
		JR	Start0
StartNoEEprom:
		LD	HL,NoEEPROM_InfoMsg
		CALL	RS232_PrintString
Start0:
; read alignment flag
		LD	HL,EEPROM_Buffer+_NV_AlignmentFlag
		LD	A,(HL)
		LD	(AlignmentFlag),A
		LD	HL,EEPROM_Buffer+_NV_Speed
		LD	A,(HL)
		LD	(SpeedValue),A
		CALL	UpdateSpeedVar
; ld a,'s'
; call	RS232_SendByte
; ld a,(SpeedValue)
; call	DisplayHexValue

; read operating mode
		LD	HL,EEPROM_Buffer+_NV_OperatingMode
; ld a,'v'
; call	RS232_SendByte
; ld a,(HL)
; call	DisplayHexValue
		LD	A,_AutomaticMode
		CP	(HL)
		JR	NZ,ManualMode
; display msg on terminal
		LD	HL,AutomaticModeMsg
		CALL	RS232_PrintString
; read user string and prepare variables

		CALL	EE_RunningModeRead
	LD	HL,CharBuffer
	CALL	RS232_PrintString
		JP	Start2
ManualMode:
; ld a,'x'
; call	RS232_SendByte
; ld a,(HL)
; call	DisplayHexValue
		

; clear char counter
		CALL	ClearCharBuffer
		CALL	ClearUserBuffers


		CALL	GR_HomeCommand
		CALL	ClearScreen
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
		CALL	GR_HomeCommand

;	 	CALL	ClearScreen

		LD	HL,UserString01
		CALL	BufAlign
		LD	HL,CharBufferL
		CALL	GR_PrintString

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
		CALL	GR_HomeCommand
;	 	CALL	ClearScreen

		LD	HL,UserString02
		CALL	BufAlign
		LD	HL,CharBufferL
		CALL	GR_PrintString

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
; for RealScreen
GR_HomeCommand:
		PUSH	AF
		LD	A,00
		LD	(GR_X_CharPosition),A
		LD	A,00h
		LD	(GR_Y_CharPosition),A
		POP	AF
		RET
;--------------------------------------------------------------------
; Set graphics position to zero
; for VirtualScreen
VR_HomeCommand:
		PUSH	AF
; this is virtual screen
		LD	A,00
		LD	(VR_X_CharPosition+0),A
		LD	(VR_X_CharPosition+1),A
		LD	A,00h
		LD	(VR_Y_CharPosition),A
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
VR_PrintString:
		CALL	ClearVirtualScreen
		CALL	VR_HomeCommand
		LD	A,_VirtualScreen
		LD	(ScreenToUse),A
		JR	PrintString
;--------------------------------------------------------------------
GR_PrintString:
		CALL	ClearScreen
		CALL	GR_HomeCommand
		LD	A,_RealScreen
		LD	(ScreenToUse),A
		JR	PrintString
;--------------------------------------------------------------------
; In: HL = Message Data (null-terminated)
; In: (ScreenToUse)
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
		LD	A,(ScreenToUse)
		CP	_RealScreen
		LD	A,B	; restore accumulator
		POP	BC
		JR	NZ,PrintString04x
		CALL	GR_PutCharXY	; use Real Screen
		JR	PrintString02
PrintString04x:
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
		LD	A,(ScreenToUse)
		CP	_RealScreen
		LD	A,B	; restore accumulator
		POP	BC
		JR	NZ,PrintString04xn
		CALL	GR_PutCharXY	; use Real Screen
		JR	PrintString02n
PrintString04xn:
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
; EEPROM parameters configuration
ConfigureMenu00:
		LD	HL,ConfigurationMenuMessage
		CALL	RS232_PrintString

		CALL	RS232_ReceiveByteWE
		JP	Z,ConfigureMenuRet	; Timeout -  nothing on serial port
		LD	B,A
		CP	'1'
		JR	Z,ConfigureMenu01	; 
		CP	'2'
		JR	Z,ConfigureMenu02	; 
		CP	'3'
		JP	Z,ConfigureMenu03	; 
		CP	'T'
		JP	Z,ConfigureMenu04	; 
		CP	't'
		JP	Z,ConfigureMenu04	; 
		CP	_ESC
		JP	Z,ConfigureMenuRet		; ESC was pressed
		CP	_Enter
		JP	Z,ConfigureMenu0C	; ENTER was pressed
ConfigureMenu0C:
		JP	ConfigureMenu00
; Set Run Speed
ConfigureMenu01:
		CALL	TurnDisplayOff
		CALL	DiagLED_On
		LD	HL,CurrentSpeedMsg
		CALL	RS232_PrintString

		LD	HL,_NV_Speed
		LD	A,H
		LD	(EE_AddressH),A
		LD	A,L
		LD	(EE_AddressL),A
		CALL	ReadByteFromEE
		LD	A,(EE_DataL)

		CALL	DisplayHexValue

		LD	HL,SetSpeedMenu
		CALL	RS232_PrintString

		CALL	GetSpeedVar
		OR	A
		JR	Z,EE_SetSpeedMode02	; ok - we got speed
;		CP	_Enter
;		JP	Z,UserDialogue02	; ENTER was pressed
		JR	EE_SetSpeedModeRet
EE_SetSpeedMode02:
		LD	A,(SpeedValue)
		LD	(EE_DataL),A

		LD	HL,_NV_Speed
		LD	A,H
		LD	(EE_AddressH),A
		LD	A,L
		LD	(EE_AddressL),A
; ld a,(EE_AddressH)
; call	DisplayHexValue
; ld a,(EE_AddressL)
; call	DisplayHexValue
; ld a,(EE_DataL)
; call	DisplayHexValue

		CALL	WriteByteToEE_Verify

		LD	A,(EE_DataL)
		CALL	UpdateSpeedVar
		JR	EE_SetSpeedModeRet
EE_SetSpeedModeRet:
		JR	ConfigureMenu0C
ConfigureMenu02:
		LD	HL,ConfigurationMenuMsg02
		CALL	RS232_PrintString
		LD	HL,_NV_AlignmentFlag
		LD	A,H
		LD	(EE_AddressH),A
		LD	A,L
		LD	(EE_AddressL),A

		CALL	RS232_ReceiveByteW
		LD	B,A
		CP	'r'
		JR	Z,ConfigureMenu02R
		CP	'R'
		JR	Z,ConfigureMenu02R
		CP	'l'
		JR	Z,ConfigureMenu02L
		CP	'L'
		JR	Z,ConfigureMenu02L
		JR	ConfigureMenu0C
ConfigureMenu02R:
		LD	A,0FFh
		JR	ConfigureMenu02a
ConfigureMenu02L:
		LD	A,0h
		JR	ConfigureMenu02a
ConfigureMenu02a:
		LD	(EE_DataL),A
		CALL	WriteByteToEE_Verify
		JP	ConfigureMenu0C
; 
ConfigureMenu03:
		LD	HL,ConfigurationMenuMsg03
		CALL	RS232_PrintString

		CALL	EE_RunningModeWrite
		JP	ConfigureMenu0C
ConfigureMenu04:
; Test screen (all pixels set to ON)
		CALL	SetScreen
ConfigureMenu04a:
		CALL	ShowDelay
		JR	Z,ConfigureMenu04b	; if RS232 active
		CALL	RefreshLine
		CALL	RX_LineState
		JR	Z,ConfigureMenu04b	; if RS232 active
		JP	ConfigureMenu04a
ConfigureMenu04b:
		CALL	TurnDisplayOff
		CALL	RS232_ReceiveByteW
		CP	_ESC
		JP	Z,ConfigureMenuRet		; ESC was pressed
; Test screen (pattern #1)
		CALL	SetScreenP1
ConfigureMenu04c:
		CALL	ShowDelay
		JR	Z,ConfigureMenu04d	; if RS232 active
		CALL	RefreshLine
		CALL	RX_LineState
		JR	Z,ConfigureMenu04d	; if RS232 active
		JP	ConfigureMenu04c
ConfigureMenu04d:
		CALL	TurnDisplayOff
		CALL	RS232_ReceiveByteW
		CP	_ESC
		JP	Z,ConfigureMenuRet		; ESC was pressed
; Test screen (pattern #2)
		CALL	SetScreenP2
ConfigureMenu04e:
		CALL	ShowDelay
		JR	Z,ConfigureMenu04e1	; if RS232 active
		CALL	RefreshLine
		CALL	RX_LineState
		JR	Z,ConfigureMenu04e1	; if RS232 active
		JP	ConfigureMenu04e
ConfigureMenu04e1:
		CALL	TurnDisplayOff
		CALL	RS232_ReceiveByteW
		CP	_ESC
		JP	Z,ConfigureMenuRet		; ESC was pressed
; Test screen (pattern #3)
		CALL	SetScreenP3
ConfigureMenu04f:
		CALL	ShowDelay
		JR	Z,ConfigureMenu04g	; if RS232 active
		CALL	RefreshLine
		CALL	RX_LineState
		JR	Z,ConfigureMenu04g	; if RS232 active
		JP	ConfigureMenu04f
ConfigureMenu04g:
		CALL	TurnDisplayOff
		CALL	RS232_ReceiveByteW
		CP	_ESC
		JP	Z,ConfigureMenuRet		; ESC was pressed
; Test screen (pattern #4)
		CALL	SetScreenP4
ConfigureMenu04h:
		CALL	ShowDelay
		JR	Z,ConfigureMenu04i	; if RS232 active
		CALL	RefreshLine
		CALL	RX_LineState
		JR	Z,ConfigureMenu04i	; if RS232 active
		JP	ConfigureMenu04h
ConfigureMenu04i:
		CALL	TurnDisplayOff
		CALL	RS232_ReceiveByteW
		CP	_ESC
		JP	Z,ConfigureMenuRet		; ESC was pressed
		JP	ConfigureMenu04		; cycle
ConfigureMenuRet:
		LD	HL,ConfigurationMenuExitMsg
		CALL	RS232_PrintString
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
#if 1
		JP	RunningMode	;
#endif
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
		CALL	SetSpeedModeSub
		JP	UserDialogue02	; go to the main routine

;--------------------------------------------------------------------
SetSpeedModeSub:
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
		RET

;--------------------------------------------------------------------
; out: SpeedValue (byte)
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
		LD	HL,(LengthOfRunningString)
; $$$
		LD	A,L
		LD	(NumberOfCharsEntered),A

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
		OR	A
		JR	Z,RunningMode01		; nothing entered
		LD	L,A
		LD	H,00h
		LD	(LengthOfRunningString),HL
; copy CharBuffer to RunningString
		LD	HL,CharBuffer
		LD	DE,RunningString
		LD	B,00h
		LD	A,(NumberOfCharsEntered)
		LD	C,A
		LDIR
		XOR	A
		LD	(HL),A
		LD	(DE),A

#if (_CharSizeX+_CharInterval)==6
; ==5+1
		LD	HL,(LengthOfRunningString)
		LD	DE,_PanelSizeInChars+1
		CALL	CompareHL_DE
		JR	C,RM01a
; string is longer than the screen
; head
		LD	HL,RunningString
		LD	DE,RunningString+1
		LD	BC,_PanelSizeInChars
		LD	(HL),' '
		LDIR
; fill head and tail with spaces (length is the screen size)
; move string
		LD	HL,CharBuffer
		LD	DE,RunningString+_PanelSizeInChars
		LD	BC,(LengthOfRunningString)
		LDIR
; tail
		LD	HL,RunningString
		LD	BC,(LengthOfRunningString)
		ADD	HL,BC
		LD	BC,_PanelSizeInChars
		ADD	HL,BC
		LD	D,H
		LD	E,L
		INC	DE
		LD	(HL),' '
		LDIR

		LD	HL,(LengthOfRunningString)
		LD	DE,_PanelSizeInChars
		ADD	HL,DE
		LD	D,H
		LD	E,L
		ADD	HL,HL	;
		ADD	HL,HL	;
		ADD	HL,DE
		ADD	HL,DE	; =*(2*2+2)=*6
#else
	ERROR	"Not supported"
#endif
		LD	(MaxShiftPosition),HL

		LD	HL,0000h
		LD	(ShiftPosition),HL

		LD	HL,RunningString
		CALL	VR_PrintString

		CALL	UpdateRealScreen

		JR	RM02

RM01a:
#if 1
; string length is less than screen size

		LD	HL,01
		LD	(MaxShiftPosition),HL

;		CALL	SetVirtualScreen	; no need to have one
; set initial RealScreen Position Inside Virtual Screen
		LD	HL,00
		LD	(ShiftPosition),HL
;		CALL	UpdateRealScreen


		LD	A,_TestMode
		LD	(UserSelectedMode),A

		LD	HL,RunningString
		CALL	BufAlign

		LD	HL,CharBufferL
		CALL	GR_PrintString
;		LD	HL,RunningString
;		CALL	RS232_PrintString
; ld a,'x'
; call	RS232_SendByte
; ld a,(NumberOfCharsEntered)
; call	DisplayHexValue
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
EE_RunningModeWrite:
; set mode variable
		LD	A,_RunningMode
		LD	(UserSelectedMode),A

		LD	HL,RunningModeMenu
		CALL	RS232_PrintString

; prepare work variables
		LD	HL,0000h
		LD	(LengthOfRunningString),HL
; $$$
		LD	A,L
		LD	(NumberOfCharsEntered),A

		LD	A,_RunningStringLength
		LD	(CharBufferLength),A
; finished preparing work variables

		LD	HL,CharBuffer
		LD	(HL),0			; empty buffer
		CALL	RS232_PrintString
EE_RunningMode01:
		CALL	RS232_ReceiveByteW
		CALL	ProcessChar
		CP	_ESC
		JP	Z,EE_RunningModeRet		; ESC was pressed
		CP	_Enter
		JR	Z,EE_RunningMode02	; ENTER was pressed
		JR	EE_RunningMode01
EE_RunningMode01a:
; set mode to NoEEPROM if not that value
	LD	HL,_NV_OperatingMode
	LD	A,H
	LD	(EE_AddressH),A
	LD	A,L
	LD	(EE_AddressL),A
	CALL	ReadByteFromEE
	LD	A,(EE_DataL)
	CP	_NoEEPROM
	JR	Z,EE_RunningMode01
	LD	A,_NoEEPROM
	LD	(EE_DataL),A
	CALL	WriteByteToEE_Verify
	JP	EE_RunningModeRet
EE_RunningMode02:
; update variables
		LD	A,(NumberOfCharsEntered)
		OR	A
		JR	Z,EE_RunningMode01a		; nothing entered
		LD	L,A
		LD	H,00h
		LD	(LengthOfRunningString),HL
; copy CharBuffer to RunningString
		LD	HL,CharBuffer
		LD	DE,RunningString
		LD	B,00h
		LD	A,(NumberOfCharsEntered)
		LD	C,A
		LDIR
		XOR	A
		LD	(HL),A
		LD	(DE),A
; write entered string to EEPROM
	LD	HL,_NV_TextBuffer
	LD	DE,_NV_TextBuffer+_EEPROM_Size
	LD	BC,CharBuffer
CopyTextToNV:
	LD	A,H
	LD	(EE_AddressH),A
	LD	A,L
	LD	(EE_AddressL),A
	LD	A,(BC)
	LD	(EE_DataL),A
	CALL	WriteByteToEE_Verify
	LD	A,(BC)
	OR	A
	JR	Z,CopyTextToNV_Fin
	INC	HL
	INC	BC
	CALL	CompareHL_DE
	JR	C,CopyTextToNV
; something wrong with the string termination - the string did not fit to EEPROM
	LD	A,_RangeError02
	JP	CriticalError0
CopyTextToNV_Fin:	
; set mode to Automatic
	LD	HL,_NV_OperatingMode
	LD	A,H
	LD	(EE_AddressH),A
	LD	A,L
	LD	(EE_AddressL),A
	LD	A,_AutomaticMode
	LD	(EE_DataL),A
	CALL	WriteByteToEE_Verify
	RET

;--------------------------------------------------------------------
EE_RunningModeRead:
;	LD	HL,CharBuffer
;	LD	(HL),'1'
;	INC	HL
;	LD	(HL),'2'
;	INC	HL
;	LD	(HL),0

; set mode variable
		LD	A,_RunningMode
		LD	(UserSelectedMode),A
	CALL	GR_HomeCommand
	CALL	ClearScreen

; read text string from EEPROM
	LD	HL,_NV_TextBuffer
	LD	DE,_NV_TextBuffer+_EEPROM_Size
	LD	BC,CharBuffer
ReadTextFromNV:
	LD	A,H
	LD	(EE_AddressH),A
	LD	A,L
	LD	(EE_AddressL),A
	CALL	ReadByteFromEE
	LD	A,(EE_DataL)
	LD	(BC),A
	OR	A
	JR	Z,ReadTextFromNV_Fin
	INC	HL
	INC	BC
	CALL	CompareHL_DE
	JR	C,ReadTextFromNV
; something wrong with the string termination while reading from EEPROM
	LD	A,_RangeError03
	JP	CriticalError0
ReadTextFromNV_Fin:	
; Calculate string length
	LD	HL,CharBuffer
	CALL	StrLength
	LD	(LengthOfRunningString),BC
	LD	A,C
	LD	(NumberOfCharsEntered),A

; copy CharBuffer to RunningString
		LD	HL,CharBuffer
		LD	DE,RunningString
		LD	B,00h
		LD	A,(NumberOfCharsEntered)
		LD	C,A
		LDIR
		XOR	A
		LD	(HL),A
		LD	(DE),A

#if (_CharSizeX+_CharInterval)==6
; ==5+1
		LD	HL,(LengthOfRunningString)
		LD	DE,_PanelSizeInChars+1
		CALL	CompareHL_DE
		JR	C,EE_RM01a
; string is longer than the screen
; head
		LD	HL,RunningString
		LD	DE,RunningString+1
		LD	BC,_PanelSizeInChars
		LD	(HL),' '
		LDIR
; fill head and tail with spaces (length is the screen size)
; move string
		LD	HL,CharBuffer
		LD	DE,RunningString+_PanelSizeInChars
		LD	BC,(LengthOfRunningString)
		LDIR
; tail
		LD	HL,RunningString
		LD	BC,(LengthOfRunningString)
		ADD	HL,BC
		LD	BC,_PanelSizeInChars
		ADD	HL,BC
		LD	D,H
		LD	E,L
		INC	DE
		LD	(HL),' '
		LDIR

		LD	HL,(LengthOfRunningString)
		LD	DE,_PanelSizeInChars
		ADD	HL,DE
		LD	D,H
		LD	E,L
		ADD	HL,HL	;
		ADD	HL,HL	;
		ADD	HL,DE
		ADD	HL,DE	; =*(2*2+2)=*6
#else
	ERROR	"Not supported"
#endif
		LD	(MaxShiftPosition),HL

		LD	HL,0000h
		LD	(ShiftPosition),HL

		LD	HL,RunningString
		CALL	VR_PrintString
		CALL	UpdateRealScreen

		JR	EE_RM02

EE_RM01a:
#if 1
; string length is less than screen size

		LD	HL,01
		LD	(MaxShiftPosition),HL

;		CALL	SetVirtualScreen	; no need to have one
; set initial RealScreen Position Inside Virtual Screen
		LD	HL,00
		LD	(ShiftPosition),HL
;		CALL	UpdateRealScreen


		LD	A,_TestMode
		LD	(UserSelectedMode),A

		LD	HL,RunningString
		CALL	BufAlign

		LD	HL,CharBufferL
		CALL	GR_PrintString
;		LD	HL,RunningString
;		CALL	RS232_PrintString
; ld a,'x'
; call	RS232_SendByte
; ld a,(NumberOfCharsEntered)
; call	DisplayHexValue
#endif
		JR	EE_RM02
	
EE_RM02:		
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
EE_RunningModeRet:
		RET

;--------------------------------------------------------------------
CompareHL_DE:
		LD	A,H
		SUB	D
		RET	NZ
		LD	A,L
		SUB	E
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
		LD	HL,(LengthOfRunningString)
		LD	DE,_PanelSizeInChars+1
		CALL	CompareHL_DE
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
		LD	HL,0000h
		LD	(LengthOfRunningString),HL

		POP	BC
		POP	DE
		POP	HL
		RET

;--------------------------------------------------------------------
; in: NumberOfCharsEntered
ProcessChar:
		PUSH	HL
		PUSH	DE
		PUSH	BC
		LD	C,A
		LD	A,(NumberOfCharsEntered)
		LD	E,A
		LD	D,00h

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

;		LD	HL,CharBuffer
;		CALL	BufAlign
;		LD	HL,CharBufferL
;		CALL	PrintString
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
; in: HL - zero terminated string
; out: CharBufferL (zero-terminated)
BufAlign:
		LD	A,(AlignmentFlag)
		BIT	0,A
		JR	NZ,BufAlignRight
;BufAlignLeft:
#if 1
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
#endif
;--------------------------------------------------------------------
BufAlignRight:
#if 1
		PUSH	HL
		PUSH	DE
		PUSH	BC
	PUSH	HL
		LD	HL,CharBufferL
		LD	DE,CharBufferL+1
		LD	BC,_CharBufferLength
		LD	(HL),'-'
		LDIR
	POP	HL

; copy source string to CharBufferL
	CALL	StrLength
	PUSH	BC		; string length
		LD	DE,CharBufferL
;		LD	BC,_CharBufferLength
		LDIR
; ok

; copy string to the right position
		LD	HL,CharBufferL
	POP	BC
		ADD	HL,BC
		LD	DE,CharBufferL+_PanelSizeInChars
	PUSH	BC
		DEC	HL
		DEC	DE
		LDDR
	POP	BC
;	LD	A,H
;	CALL	DisplayHexValue
;	LD	A,L
;	CALL	DisplayHexValue
;	LD	A,D
;	CALL	DisplayHexValue
;	LD	A,E
;	CALL	DisplayHexValue
;	LD	A,B
;	CALL	DisplayHexValue
;	LD	A,C
;	CALL	DisplayHexValue

; _PanelSizeInChars-StrLen
		LD	HL,_PanelSizeInChars
		LD	A,L
		SUB	C
		LD	C,A
		LD	A,H
		SBC	A,B
		LD	B,A
; $$$ insert range check here
		BIT	7,B
		JP	NZ,_RangeError01
		LD	A,B
		OR	C
		JR	Z,BufAlignright02

		LD	HL,CharBufferL
BufAlignright03:
		LD	A,B
		OR	C
		JR	Z,BufAlignright02
		LD	(HL),' '		; fill screen from the left
		INC	HL
		DEC	BC
		JR	BufAlignright03
BufAlignright02:
; zero-terminate
		LD	HL,CharBufferL+_PanelSizeInChars
		LD	(HL),0
BufAlignrightRet:
		POP	BC
		POP	DE
		POP	HL
		RET
#endif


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

		DB	"- Введите текст: -",CR,LF
;		DB	"123456789-12345678",CR,LF
		DB	0

;--------------------------------------------------------------------
SetIndicTimeMenu:
		DB	CR,LF

		DB	"Set indication time"
		DB	" (in seconds) [1..99]:",CR,LF
		DB	0

;--------------------------------------------------------------------
CurrentSpeedMsg:
		DB	CR,LF
		DB	"Current speed: "
		DB	0
;--------------------------------------------------------------------
SetSpeedMenu:
		DB	CR,LF
		DB	"Set run speed [1..10]:",CR,LF
		DB	0

;--------------------------------------------------------------------
DisplayModeMessage:
		DB	CR,LF
;		DB	"Displaying Mode: ON"
		DB	0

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

;--------------------------------------------------------------------
; Fills Display Memory (Chess pattern)
SetScreenP1:
		PUSH	HL
		PUSH	DE
		PUSH	BC

		LD	HL,_VideoRAM
		LD	B,_ScreenSizeY

		LD	D,00h
SetScreenP1_01:
		LD	C,_ScreenSizeX_Bytes
SetScreenP1_02:
		LD	(HL),D
		INC	HL
		DEC	C
		JR	NZ,SetScreenP1_02

		LD	A,0FFh
		XOR	D
		LD	D,A
		DEC	B
		JR	NZ,SetScreenP1_01

		POP	BC
		POP	DE
		POP	HL
		RET

;--------------------------------------------------------------------
; Fills Display Memory (Line pattern)
SetScreenP2:
		PUSH	HL
		PUSH	DE
		PUSH	BC

		LD	HL,_VideoRAM
		LD	B,_ScreenSizeY

		LD	D,0FFh
SetScreenP2_01:
		LD	C,_ScreenSizeX_Bytes
SetScreenP2_02:
		LD	(HL),D
		INC	HL
		DEC	C
		JR	NZ,SetScreenP2_02

		LD	A,0FFh
		XOR	D
		LD	D,A
		DEC	B
		JR	NZ,SetScreenP2_01

		POP	BC
		POP	DE
		POP	HL
		RET

;--------------------------------------------------------------------
; Fills Display Memory (Box pattern)
SetScreenP3:
		PUSH	HL
		PUSH	DE
		PUSH	BC

		LD	HL,_VideoRAM
		LD	B,_ScreenSizeX_Bytes

		LD	D,0FFh
SetScreenP3_01:
		LD	C,_ScreenSizeY
SetScreenP3_02:
		LD	(HL),D
		LD	A,0FFh
		XOR	D
		LD	D,A

		INC	HL
		DEC	C
		JR	NZ,SetScreenP3_02

		DEC	B
		JR	NZ,SetScreenP3_01

		POP	BC
		POP	DE
		POP	HL
		RET

;--------------------------------------------------------------------
; Fills Display Memory (Box pattern)
SetScreenP4:
		PUSH	HL
		PUSH	DE
		PUSH	BC

		LD	HL,_VideoRAM
		LD	B,_ScreenSizeX_Bytes

		LD	D,00h
SetScreenP4_01:
		LD	C,_ScreenSizeY
SetScreenP4_02:
		LD	(HL),D
		LD	(HL),D
		LD	A,0FFh
		XOR	D
		LD	D,A

		INC	HL
		DEC	C
		JR	NZ,SetScreenP4_02

		DEC	B
		JR	NZ,SetScreenP4_01

		POP	BC
		POP	DE
		POP	HL
		RET

#if 1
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
; turn on the display (the current line becomes active)
		LD	A,D
		OUT	(LED_ControlReg),A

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

; Set default shift speed
		LD	A,08
		LD	(SpeedValue),A
		CALL	UpdateSpeedVar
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
		ADD	HL,DE	;+n
		ADD	HL,HL	;*2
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
#if _ScreenUnits>7
	ERROR	"Not supported value"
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
		LD	HL,(VR_X_CharPosition)
		LD	DE,_VirtualScreenSizeX
		CALL	CompareHL_DE
		JP	NC,VR_PutCharXY_OutOfRange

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
; set position to maximum allowable
		LD	HL,_VirtualScreenSizeX-_CharSizeX-_CharInterval	;
		LD	(VR_X_CharPosition),HL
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
		LD	HL,(ShiftPosition)
		LD	DE,_VirtualScreenSizeX-_ScreenSizeX
		CALL	CompareHL_DE
		JP	NC,UpdateRealScreenOutOfRange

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
; HL=HL*3(table record size=3)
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
		JR	UpdateRealScreenRet
UpdateRealScreenOutOfRange:
		CALL	SetScreen			; to show error condition
		JR	UpdateRealScreenRet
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
		JP	CopyV2R0n
		JP	CopyV2R1n
		JP	CopyV2R2n
		JP	CopyV2R3n
		JP	CopyV2R4n
		JP	CopyV2R5n
		JP	CopyV2R6n
		JP	CopyV2R7n
;		NOP
;--------------------------------------------------------------------
#if 1
CopyV2R0n:
		LD	A,(DE)		; 7
		LD	(HL),A		; 7
		JR	$+2
		JR	$+2
		JR	$+2
		JR	$+2
		JR	$+2
		NOP
		NOP
		RET
CopyV2R1n:
		LD	A,(DE)		; 7
		RLCA			; 4
		AND	0FEh		; 7
		LD	B,A		; 4
		INC	DE		; 6
		LD	A,(DE)		; 7
		RLCA			; 4
		AND	01h		; 7
		OR	B		; 4
		LD	(HL),A		; 7
		DEC	DE		; 6 = 63
		JR	$+2
		JR	$+2
		RET
CopyV2R2n:
		LD	A,(DE)		; 7
		RLCA			; 4
		RLCA			; 4
		AND	0FCh		; 7
		LD	B,A		; 4
		INC	DE		; 6
		LD	A,(DE)		; 7
		RLCA			; 4
		RLCA			; 4
		AND	03h		; 7
		OR	B		; 4
		LD	(HL),A		; 7
		DEC	DE		; 6 = 71
		JR	$+2
		NOP
		RET
CopyV2R3n:
		LD	A,(DE)		; 7
		RLCA			; 4
		RLCA			; 4
		RLCA			; 4
		AND	0F8h		; 7
		LD	B,A		; 4
		INC	DE		; 6
		LD	A,(DE)		; 7
		RLCA			; 4
		RLCA			; 4
		RLCA			; 4
		AND	07h		; 7
		OR	B		; 4
		LD	(HL),A		; 7
		DEC	DE		; 6 = 79
		NOP
		NOP
		RET
CopyV2R4n:
		LD	A,(DE)		; 7
		RLCA			; 4
		RLCA			; 4
		RLCA			; 4
		RLCA			; 4
		AND	0F0h		; 7
		LD	B,A		; 4
		INC	DE		; 6
		LD	A,(DE)		; 7
		RLCA			; 4
		RLCA			; 4
		RLCA			; 4
		RLCA			; 4
		AND	0Fh		; 7
		OR	B		; 4
		LD	(HL),A		; 7
		DEC	DE		; 6 = 87
		RET
CopyV2R5n:
		LD	A,(DE)		; 7
		RRCA			; 4
		RRCA			; 4
		RRCA			; 4
		AND	0E0h		; 7
		LD	B,A		; 4
		INC	DE		; 6
		LD	A,(DE)		; 7
		RRCA			; 4
		RRCA			; 4
		RRCA			; 4
		AND	1Fh		; 7
		OR	B		; 4
		LD	(HL),A		; 7
		DEC	DE		; 6 = 79
		NOP
		NOP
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
		DEC	DE		; 71
		JR	$+2
		NOP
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
		DEC	DE		; 63
		JR	$+2
		JR	$+2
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
;		DB	"--------------------------"
		DB	CR,LF
		DB	"P5x7m01 (Ver. 2003-0424)  "
		DB	"                          "
;		DB	"Manufactured by ",22h,"Syndicat",22h
;               DB      " company. Tel:(3272)509810"
;		DB	CR,LF
;		DB	"   support e-mail: syndicat"
;		DB	"@kaznet.kz v2001-0127A   "
		DB	CR,LF
;		DB	"--------------------------"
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
		DB	" 1 - Set run speed       "
		DB	CR,LF
		DB	" 2 - Set alignment (R/L) "
		DB	CR,LF
		DB	" 3 - Automatic Mode      "
		DB	CR,LF
		DB	00h
		
;--------------------------------------------------------------------
ConfigurationMenuMsg02:
		DB	CR,LF
		DB	"L- Left, R - Right"
		DB	CR,LF
		DB	00h

;--------------------------------------------------------------------
ConfigurationMenuMsg03:
		DB	CR,LF
		DB	"Automatic mode"
		DB	CR,LF
		DB	00h

;--------------------------------------------------------------------
NoEEPROM_InfoMsg:
		DB	CR,LF
		DB	"Not using EEPROM"
		DB	CR,LF
		DB	00h

;--------------------------------------------------------------------
EEPROM_WriteErrorMsg:
		DB	CR,LF
		DB	"EEPROM write error!"
		DB	CR,LF
		DB	00h

;--------------------------------------------------------------------
ConfigurationMenuExitMsg:
		DB	CR,LF
		DB	"Exiting..."
		DB	CR,LF
		DB	00h

;--------------------------------------------------------------------
AutomaticModeMsg:
		DB	CR,LF
		DB	"Automatic mode (no PC)"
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
RangeError01:
		LD	A,_RangeError01
		JP	CriticalError0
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
; out: DE=length
StrLen:
			PUSH	HL
			LD	DE,00h
StrLen01:
			LD	A,(HL)
			OR	A
			JR	Z,StrLenRet
			INC	DE
			INC	HL
			JR	StrLen01
StrLenRet:
			POP	HL
			RET

;--------------------------------------------------------------------
; calculate string length
; in: HL-string
; out: BC=length
StrLength:
			PUSH	HL
			LD	BC,0000h
StrLength01:
			LD	A,(HL)
			OR	A
			JR	Z,StrLengthRet
			INC	BC
			INC	HL
			JR	StrLength01
StrLengthRet:
			POP	HL
			RET


;--------------------------------------------------------------------
; 24LC0x command set:
; 24LC08 is used
_EE_WRITE		EQU	10100000b
_EE_READ		EQU	10100001b

; 2048bits/8=256bytes
;_EE_MaxAddress	EQU	0FFh	; length in bytes
_EE_MaxAddress	EQU	0Fh	; actually used only 8 bytes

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
			NOP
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
; in: EE_AddressH, EE_AddressL, EE_DataL
WriteByteToEE_Verify:
; ld a,' '
; call	RS232_SendByte
; ld a,(EE_AddressH)
; call	DisplayHexValue
; ld a,(EE_AddressL)
; call	DisplayHexValue
; ld a,(EE_DataL)
; call	DisplayHexValue
			LD	A,(EE_DataL)
		PUSH	BC
		LD	B,A
			CALL	WriteByteToEE
;		CALL	Delay10ms
			
			CALL	ReadByteFromEE
			LD	A,(EE_DataL)
		CP	B
		POP	BC
			JR	Z,WriteByteToEE_VerifyRet
; write error
			LD	HL,EEPROM_WriteErrorMsg
			CALL	RS232_PrintString
WriteByteToEE_VerifyRet:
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
;		LD	A,(PollCounter)
;		CALL	DisplayHexValue
		

#endif
;			CALL	Delay10ms
;		CALL	EE_Stop
			RET

#if 1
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

; Read char buffer (RunningString)
;
			LD	HL,EEPROM_Buffer+30h
			CALL	StrLen
			LD	A,D
			OR	A
			JP	NZ,Error01
;
Error01:
			LD	(NumberOfCharsEntered),A
			LD	DE,CharBuffer
			CALL	StrCopy
			LD	HL,EEPROM_Buffer+30h
			CALL	StrLen
			LD	(LengthOfRunningString),DE
			LD	DE,RunningString
			CALL	StrCopy

			CALL	UpdateTimeVar
			CALL	UpdateSpeedVar		
; prepare screens
		LD	A,(UserSelectedMode)
		CP	_RunningMode
		JR	NZ,ReadEEPROM_Data01
			JR	ReadEEPROM_DataRet
ReadEEPROM_Data01:
			
ReadEEPROM_DataRet:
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
; clear text buffer
			LD	HL,EEPROM_Buffer+_NV_TextBuffer
			LD	DE,EEPROM_Buffer+_NV_TextBuffer+1
			LD	BC,_EEPROM_Size-_NV_TextBuffer
			LD	(HL),0
			LDIR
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

