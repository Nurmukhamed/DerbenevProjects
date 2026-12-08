; ------------------------
; LED PANEL 24x5*7 Project
; ------------------------
; Date: Nov 11, 2000 Rev.A

#include moto.h

#define END .end
#define DB .byte

			ORG	0000h
			JP	Start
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

_ScreenSizeX		EQU	(24*5)
_ScreenSizeY		EQU	8
_ScreenSizeX_Bytes	EQU	(_ScreenSizeX+7)/8
_CharSizeX		EQU	5
_CharSizeY		EQU	7
_CharTableSise		EQU	8
_CharInterval		EQU	1

_VideoRAM		EQU	9000h
; (!) Note: assembler cannot calculate the following expression (commented)
_VideoRAM_Size		EQU	1116	;((_ScreenSizeX+7)*_ScreenSizeY)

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

ModeReg:		EQU	0Fh
; bits assignments:
_NotEnableAllRegs	EQU	7
_TX			EQU	6
_DiagnosticsLED		EQU	5
_EnableSelect		EQU	3

; Read only
StatusReg		EQU	00h
_RX			EQU	0	; RX Serial data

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

; Used by UpdateX
ShiftCounter		EQU	_RAM+0Fh	; word
_ShiftCounterValue	EQU	100h

TXT_X_CharPosition	EQU	_RAM+11h	; text mode char position
;TXT_Y_CharPosition	EQU	_RAM+12h	; not used in single-line displays

TempCounter		EQU	_RAM+13h
RX_Temp			EQU	_RAM+14h

; Used by ProcessChar
TempChar		EQU	_RAM+15h
NumberOfCharsEntered	EQU	_RAM+16h
CharBuffer		EQU	_RAM+17h	; for 24 symbols - 256 for the case
_CharBufferLength	EQU	24
LanguageMode		EQU	_RAM+30h
_English		EQU	00h
_Russian		EQU	0FFh

;--------------------------------------------------------------------
; Entry point

		JP	Start
; 
	LD	A,_ScreenSizeX_Bytes

Start:
		DI
		LD	SP,_Stack
		JP	RamTest
Start1:
		CALL	PowerOnInit
	 	CALL	ClearScreen

aa:
;	CALL	UserDialogue
;	CALL	RS232_ReceiveByteW
;	CALL	RS232_SendByte
;	JR	aa

;	LD	A,'U'
;	CALL	RS232_SendByte
;	LD	A,'U'
;	CALL	RS232_SendByte
;	LD	A,'U'
;	CALL	RS232_SendByte
;	LD	A,'U'
;	CALL	RS232_SendByte
;	LD	A,'U'
;	CALL	RS232_SendByte
;	LD	A,'U'
;	CALL	RS232_SendByte
;	LD	A,9Ah
;	CALL	RS232_SendByte
;	LD	A,9Ah
;	CALL	Koi7n2
;	LD	A,'U'
;	CALL	RS232_SendByte
;	JP	aa
; test
		LD	A,00
		LD	(GR_X_CharPosition),A
		LD	A,00h
		LD	(GR_Y_CharPosition),A

;		LD	A,'3'
;		CALL	GR_PutCharXY

aaa:		LD	A,'*'
		CALL	RS232_SendByte
		JP	aaa

		LD	HL,PowerOnMessage
		CALL	RS232_PrintString

		LD	HL,WelcomeString
		CALL	PrintString

;	CALL	CharToBitmap
; clear char counter
		CALL	ProcessCharInit
		CALL	ClearCharBuffer
Start2:
		CALL	ShowDelay
		CALL	RefreshLine
;		CALL	UpdateX
		CALL	RX_LineState
		CALL	Z,UserDialogue
		JP	Start2
;--------------------------------------------------------------------
; In: HL = Message Data (null-terminated)
PrintString:
		PUSH	BC
;#if 0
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
_ProcessChar00a:

		CALL	GR_PutCharXY

		JR	PrintString02
;#endif
; for normal string order
#if 0
PrintString00:
		LD	A,(HL)
		OR	A
		JR	Z,PrintStringRet
		CALL	GR_PutCharXY
		INC	HL
		JR	PrintString00
#endif
PrintStringRet:
		POP	BC
		RET

WelcomeString:
		DB	"AEROFLOT 0123456789 ",0
		
;--------------------------------------------------------------------
IntHandle:
		PUSH	AF
		PUSH	BC
		PUSH	DE
		PUSH	HL
; data ack

		CALL	RS232_ReceiveByte
		EI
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
		LD	HL,UserMenu
		CALL	RS232_PrintString
		LD	HL,CharBuffer
		CALL	RS232_PrintString
UserDialogue01:
		CALL	RX_LineState
		JR	NZ,UserDialogue01

		CALL	RS232_ReceiveByte
		CALL	ProcessChar
		LD	B,A
		SUB	_ESC
		JR	Z,UserDialogue		; ESC was pressed
		LD	A,B
		SUB	_Enter
		JR	Z,UserDialogue02	; ENTER was pressed
		JR	UserDialogue01
UserDialogue02:
		LD	HL,DisplayModeMessage
		CALL	RS232_PrintString
		JR	UserDialogueRet

UserDialogueRet:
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
ProcessCharInit:
		XOR	A
		LD	(NumberOfCharsEntered),A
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
		SUB	' '
		JR	C,ProcessChar01
		LD	A,C
		SUB	'~'
		JP	NC,ProcessChar02
; check if language is Russian then convert English letters to Russian
		LD	A,(LanguageMode)
		SUB	_English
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
		SUB	_CharBufferLength+1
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
		SUB	_ESC
		JR	NZ,ProcessChar01A
; ESC - clear all entered string
		JP	ProcessCharRet
ProcessChar01A:
		LD	A,C
		SUB	_Enter
		JR	NZ,ProcessChar01B
; ENTER - finish entering code and return to display mode
; place zero to indicate the end of data
		LD	HL,CharBuffer
		ADD	HL,DE
		LD	(HL),00h

		LD	A,00
		LD	(GR_X_CharPosition),A
		LD	A,00h
		LD	(GR_Y_CharPosition),A

	 	CALL	ClearScreen

		LD	HL,CharBuffer
		CALL	PrintString

ProcessChar01B:
		LD	A,C
		SUB	_TAB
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
		LD	A,C
		SUB	_Backspace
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
		JR	ProcessCharRet
ProcessChar02:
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
		DB	"------------------------"
		DB	CR,LF

		DB	"- Введите сообщение:   -"
		DB	"------------------------"
		DB	CR,LF

		DB	"------------------------"
		DB	"------------------------"
		DB	CR,LF

		DB	"*---5----0----5----0---*"
;		DB	"------------------------"
		DB	CR,LF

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

;----------
#if 0
; Send 'Stop' bit
		LD	A,01h
		OR	A
		CALL	TX_Out
; Send 'Stop' bit
		LD	A,01h
		OR	A
		CALL	TX_Out
; Send 'Stop' bit
		LD	A,01h
		OR	A
		CALL	TX_Out
; Send 'Stop' bit
		LD	A,01h
		OR	A
		CALL	TX_Out
; Send 'Stop' bit
		LD	A,01h
		OR	A
		CALL	TX_Out
#endif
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
; check RX line
		IN	A,(StatusReg)
		BIT	_RX,A
		JP	NZ,RX_Error
		CALL	RS232_Delay
; check RX line
		IN	A,(StatusReg)
		BIT	_RX,A
		JP	NZ,RX_Error
		CALL	RS232_Delay

; Get 8 bits
		CALL	RS232_Delay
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
UpdateX:
		LD	HL,(ShiftCounter)
		DEC	HL
		LD	(ShiftCounter),HL
		LD	A,H
		OR	L
		JR	NZ,UpdateX_Ret
; initialize ShiftCounter
		LD	HL,_ShiftCounterValue
		LD	(ShiftCounter),HL
; Update X
		LD	A,(GR_X_CharPosition)
		INC	A
		SUB	_ScreenSizeX
		JR	NC,UpdateX_01
 
		LD	A,' '
		CALL	GR_PutCharXY

		LD	A,(GR_X_CharPosition)
		INC	A
		LD	(GR_X_CharPosition),A

		LD	A,'2'
		CALL	GR_PutCharXY

		JR	UpdateX_Ret
UpdateX_01:
		LD	A,' '
		CALL	GR_PutCharXY
		XOR	A
		LD	(GR_X_CharPosition),A
UpdateX_Ret:
		RET

;--------------------------------------------------------------------
ShowDelay:
		PUSH	BC
		LD	BC,040h
ShowDelay1:
		CALL	RX_LineState
		JR	Z,ShowDelay_Ret
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,ShowDelay1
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
		LD	DE,_VideoRAM+1
		LD	BC,_VideoRAM_Size
		LD	(HL),00h
		LDIR
		POP	BC
		POP	DE
		POP	HL
		RET

;--------------------------------------------------------------------
; Refreshes next line (copies data from VideoRAM to LED panel)
RefreshLine:
		PUSH	HL
		PUSH	DE
		LD	HL,(RefreshAddress)

; turn off the display
		LD	A,(RamModeReg)
		SET	_NotEnableAllRegs,A
		OUT	(ModeReg),A

; update screen contents (current line)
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

; turn on the display (the current line becomes active)
		LD	A,(RefreshRowCounter)
		AND	07h
		LD	D,A
		LD	A,(RamModeReg)
		AND	11111000b
		OR	D
		RES	_NotEnableAllRegs,A
		SET	_EnableSelect,A
		OUT	(ModeReg),A

		LD	A,(RefreshRowCounter)
		INC	A
		LD	(RefreshRowCounter),A
		SUB	7				; _ScreenSizeY
		JR	C,RefreshLine01		; continue to the next row
;< all rows are processed, reset to the first row >
		XOR	A
		LD	(RefreshRowCounter),A
		LD	HL,_VideoRAM
RefreshLine01:
		LD	(RefreshAddress),HL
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
		SET	_NotEnableAllRegs,A	; turn off display
		LD	(RamModeReg),A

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
		LD	(HL),B
		INC	HL
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,PowerOnInit01
		RET

;--------------------------------------------------------------------
RamTest:
; turn on the diagnostics LED
		XOR	A
		SET	_DiagnosticsLED,A
		SET	_NotEnableAllRegs,A
		LD	(RamModeReg),A
		OUT	(ModeReg),A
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
		LD	A,(RamModeReg)
		RES	_DiagnosticsLED,A
		OUT	(ModeReg),A
		JP	RamTestRet

FillError:
		JP	CriticalError	
RamTestRet:
		JP	Start1

;--------------------------------------------------------------------
CriticalError:
		DI
; turn off the display and turn on diagnostics LED
		XOR	A
		SET	_DiagnosticsLED,A
		SET	_NotEnableAllRegs,A
		OUT	(ModeReg),A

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
		SET	_NotEnableAllRegs,A
		LD	(RamModeReg),A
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
; R0E      R0D          R01      R00
; 000E     000D         0001         0000
; 76543210 76543210 ... 76543210 76543210
; 76543210 76543210 ... 76543210 76543210
; ...
; 76543210 76543210 ... 76543210 76543210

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
		RRA
		RRA
		RRA
		AND	1Fh
		LD	E,A
		LD	D,00h
		LD	HL,_VideoRAM
		ADD	HL,DE
		LD	(VRAM_Pointer),HL


; +(GR_Y_CharPosition)*_ScreenSizeX_Bytes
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
; assume that _CharTableSise = 8
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2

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
#if 0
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
; RET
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
PowerOnMessage:
		DB	CR,LF
		DB	"------------------------"
		DB	"------------------------"
		DB	CR,LF
		DB	"Display Panel 24x5*7 v20"
		DB	"00-1111                 "

		DB	CR,LF
		DB	00h

;--------------------------------------------------------------------
CharTable:
#include chars.asm

;--------------------------------------------------------------------
; THE FOLLOWING PROCEDURES ARE DESIGNED TO WORK WITHOUT MEMORY
;--------------------------------------------------------------------
_NR_TX_Const	EQU	32h	; for 2400 @ 4MHz clock
NR_RS232_SendByte:
		LD	HL,00
		ADD	HL,SP

; assume that TX is 1 initially
		LD	C,A

; Send 'Start' bit
		XOR	A
		LD	SP,NR001+3
NR001:		JP	NR_TX_Out

		BIT	0,C
		LD	SP,NR002+3
NR002:		JP	NR_TX_Out

		BIT	1,C
		LD	SP,NR003+3
NR003:		JP	NR_TX_Out

		BIT	2,C
		LD	SP,NR004+3
NR004:		JP	NR_TX_Out

		BIT	3,C
		LD	SP,NR005+3
NR005:		JP	NR_TX_Out

		BIT	4,C
		LD	SP,NR006+3
NR006:		JP	NR_TX_Out

		BIT	5,C
		LD	SP,NR007+3
NR007:		JP	NR_TX_Out

		BIT	6,C
		LD	SP,NR008+3
NR008:		JP	NR_TX_Out

		BIT	7,C
		LD	SP,NR009+3
NR009:		JP	NR_TX_Out

; Send 'Stop' bit
		LD	A,01h
		OR	A
		LD	SP,NR00A+3
NR00A:		JP	NR_TX_Out

		LD	SP,HL
		RET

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
		RET

;--------------------------------------------------------------------

		END

; GARBAGE GARBAGE GARBAGE GARBAGE
;--------------------------------------------------------------------
; Places bitmap of required (in A) character in VideoRAM
CharToBitmap:
		LD	HL,_VideoRAM
		LD	DE,CharTable+('2'*8)
		LD	BC,_ScreenSizeX_Bytes
		LD	A,_CharSizeY
		LD	(TempCounter),A

#if 0
CharToBitmap01:
		LD	A,(DE)
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,(TempCounter)
		DEC	A
		LD	(TempCounter),A
		JR	NZ,CharToBitmap01
#endif

;#if 0
		LD	A,0FFh
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,40h
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,20h
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,10h
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,08h
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,04h
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,02h
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,01h
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap
;#endif

		RET


;--------------------------------------------------------------------
; Fill VideoRAM by 55AAh
Fill55AA:
		LD	HL,_VideoRAM
		LD	B,4
Fill55AA_01:
; one row
		LD	A,00h	;55h
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL

; next row
		LD	A,00h	;0AAh
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL

		DEC	B
		LD	A,B
		OR	A
		JR	NZ,Fill55AA_01

		RET

