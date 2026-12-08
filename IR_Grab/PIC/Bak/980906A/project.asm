;Date: 06-Sep-1998 23:00 Rev. A
;------------------- Project 'Vote Terminal with LCD and keyboard ' --------------------
; F=8MHz
; LED=SC1602A-AH (Russian characters support) 2 lines*16 symbols
; Screen addresses:	.00 - .39 - first line (visible only 16 symbols from left to right)
;			.40 - .79 - second (lower) line
; Notes:
; serial communications (transfers to/from PC) work fine.

	TITLE	"Project 'Vote Terminal'"
	LIST P=16F84

	INCLUDE	"PicReg.equ"
	INCLUDE	"Ram.asm"
	INCLUDE	"Pins.asm"
	INCLUDE "Const.asm"

_ResetVector	set	00h
_IntVector	set	04h
TRUE	equ	1
FALSE	equ	0

DEBUG_MODE	set	TRUE
	ORG	_ResetVector

	GOTO	Start

	ORG	_IntVector
	goto    Interrupt


;--------------------- Main program ---------------------------------
Start:
;--------- Debug -------------------
 if (DEBUG_MODE)
Test:
	CALL	PowerOnInit
T1:
	movlw	'U'
	movwf   TxReg

	call    RS232_PutChar1
	CALL	GetSignal
;	CALL	DataTransfer
;	GOTO	T1
;	call    GetChar                 ; wait for a byte reception
;	btfsc   _rcvOver                ; _rcvOver Gets Cleared when a Byte Is Received (in RxReg)
;	goto    $-1                     ; USER can perform other jobs here, can poll _rcvOver bit
	GOTO	T1

GetSignal:
	CLRF	TimeCounter0H
	CLRF	TimeCounter0L
	CLRF	TimeCounter1H
	CLRF	TimeCounter1L
	CLRF	TimeCounter2H
	CLRF	TimeCounter2L
	CLRF	TimeCounter3H
	CLRF	TimeCounter3L
	CLRF	TimeCounter4H
	CLRF	TimeCounter4L
	CLRF	TimeCounter5G
	CLRF	TimeCounter5H
	CLRF	TimeCounter5L
	CLRF	TimeCounter6H
	CLRF	TimeCounter6L
WaitForData:
	BTFSC	Port_B,_InfraRedData
	GOTO	WaitForData
WaitForData0:
	BTFSC	Port_B,_InfraRedData
	GOTO	WaitForData1
	INCF	TimeCounter0L,f
	BTFSC	STATUS,Z
	INCF	TimeCounter0H,f
	GOTO	WaitForData0
WaitForData1:
	BTFSS	Port_B,_InfraRedData
	GOTO	WaitForData00
	INCF	TimeCounter1L,f
	BTFSC	STATUS,Z
	INCF	TimeCounter1H,f
	GOTO	WaitForData1

WaitForData00:
	BTFSC	Port_B,_InfraRedData
	GOTO	WaitForData01
	INCF	TimeCounter2L,f
	BTFSC	STATUS,Z
	INCF	TimeCounter2H,f
	GOTO	WaitForData00
WaitForData01:
	BTFSS	Port_B,_InfraRedData
	GOTO	WaitForData02
	INCF	TimeCounter3L,f
	BTFSC	STATUS,Z
	INCF	TimeCounter3H,f
	GOTO	WaitForData01

WaitForData02:
	BTFSC	Port_B,_InfraRedData
	GOTO	WaitForData03
	INCF	TimeCounter4L,f
	BTFSC	STATUS,Z
	INCF	TimeCounter4H,f
	GOTO	WaitForData02
WaitForData03:
	BTFSS	Port_B,_InfraRedData
	GOTO	WaitForData04
	INCF	TimeCounter5L,f
	BTFSS	STATUS,Z
	GOTO	WaitForData03
	INCF	TimeCounter5H,f
	BTFSS	STATUS,Z
	GOTO	WaitForData03
	INCF	TimeCounter5G,f
	GOTO	WaitForData03
WaitForData04:
	BTFSC	Port_B,_InfraRedData
	GOTO	WaitForData2
	INCF	TimeCounter6L,f
	BTFSC	STATUS,Z
	INCF	TimeCounter6H,f
	GOTO	WaitForData04

WaitForData2:
	MOVF	TimeCounter0H,w
	CALL	RS232_PutChar1
	MOVF	TimeCounter0L,w
	CALL	RS232_PutChar1
	MOVF	TimeCounter1H,w
	CALL	RS232_PutChar1
	MOVF	TimeCounter1L,w
	CALL	RS232_PutChar1

	MOVF	TimeCounter2H,w
	CALL	RS232_PutChar1
	MOVF	TimeCounter2L,w
	CALL	RS232_PutChar1
	MOVF	TimeCounter3H,w
	CALL	RS232_PutChar1
	MOVF	TimeCounter3L,w
	CALL	RS232_PutChar1

	MOVF	TimeCounter4H,w
	CALL	RS232_PutChar1
	MOVF	TimeCounter4L,w
	CALL	RS232_PutChar1
	MOVF	TimeCounter5G,w
	CALL	RS232_PutChar1
	MOVF	TimeCounter5H,w
	CALL	RS232_PutChar1
	MOVF	TimeCounter5L,w
	CALL	RS232_PutChar1

	MOVF	TimeCounter6H,w
	CALL	RS232_PutChar1
	MOVF	TimeCounter6L,w
	CALL	RS232_PutChar1
	MOVLW	0ffh
	CALL	RS232_PutChar1
	MOVLW	0ffh
	CALL	RS232_PutChar1
	MOVLW	0ffh
	CALL	RS232_PutChar1
	RETURN

;-------- End of debug section -------
 endif
	CALL	PowerOnInit
	CALL	SelfTest
	CALL	Beep

	CALL	LCDinit

	CALL	InKey
	SUBLW	_Enter
	BTFSC	STATUS,Z
	CALL	TestMenu

Begin:
	CALL	DisplayOn
	CALL	GreenLEDtoggle

	CALL	DisplayGreetings
;	CALL	Delay1s
;	MOVLW	'O'
;	CALL	PutWinChar2LCD
;	CALL	GreenLEDoff
;	CALL	Delay1s
;	MOVLW	'k'
;	CALL	PutWinChar2LCD
;	CALL	GreenLEDon
;	CALL	Delay1s
	CALL	InitSerialPort
BB1:
	CALL	GetCommand
	CALL	RunCommand
;	CALL	ReadKey
;	MOVWF	KeyCode

;	CALL	Beep
;	CALL	CursorAtHome

;	MOVF	KeyCode,w
;	movwf   TxReg
;	call    RS232_PutChar1

;	CALL	DisplayHexValue

	GOTO	BB1

;-------------- Get Command from PC ------------------
GetCommand:
 if (DEBUG_MODE)
	RETLW 0
 else
		call    GetChar                 ; wait for a byte reception
		btfsc   _rcvOver                ; _rcvOver Gets Cleared when a Byte Is Received (in RxReg)
		goto    $-1                     ; USER can perform other jobs here, can poll _rcvOver bit
		btfsc   _FrameErr
		GOTO	Rcv_Error
;		bcf     STATUS,RP0		; make sure to select Page 0
		movf    RxReg,W                 ;
		GOTO	GetCommandRet
Rcv_Error:
		CALL	FlashRedLED
		GOTO	GetCommand
GetCommandRet:
;		CALL	CheckCommandValidity
		MOVLW	'A'		; LCD initialize
		SUBWF	RxReg,w
		BTFSC	STATUS,Z
		GOTO	LCD_Init_Command
		MOVLW	'B'		; LCD clear screen
		SUBWF	RxReg,w
		BTFSC	STATUS,Z
		GOTO	LCD_Clear_Screen
		MOVLW	'C'		; LCD cursor home
		SUBWF	RxReg,w
		BTFSC	STATUS,Z
		GOTO	LCD_Cursor_Home
		MOVLW	'D'		; LCD cursor right
		SUBWF	RxReg,w
		BTFSC	STATUS,Z
		GOTO	LCD_Cursor_Right
		MOVLW	'E'		; LCD cursor left
		SUBWF	RxReg,w
		BTFSC	STATUS,Z
		GOTO	LCD_Cursor_Left
		MOVLW	'F'		; LCD shift right
		SUBWF	RxReg,w
		BTFSC	STATUS,Z
		GOTO	LCD_Shift_Right
		MOVLW	'G'		; LCD shift left
		SUBWF	RxReg,w
		BTFSC	STATUS,Z
		GOTO	LCD_Shift_Left
		MOVLW	'H'		; LCD set cursor position
		SUBWF	RxReg,w
		BTFSC	STATUS,Z
		GOTO	LCD_Set_Cursor_Position
		MOVLW	'L'		; LCD PutChar (MS Windows Eng/Rus Encoding)
		SUBWF	RxReg,w
		BTFSC	STATUS,Z
		GOTO	LCD_PutChar
		MOVLW	'M'		; LCD put string
		SUBWF	RxReg,w
		BTFSC	STATUS,Z
		GOTO	LCD_PutString
		MOVLW	'N'		; LED On
		SUBWF	RxReg,w
		BTFSC	STATUS,Z
		GOTO	LED_On
		MOVLW	'O'		; LED Off
		SUBWF	RxReg,w
		BTFSC	STATUS,Z
		GOTO	LED_Off
		MOVLW	'P'		; LED Toggle
		SUBWF	RxReg,w
		BTFSC	STATUS,Z
		GOTO	LED_Toggle
		MOVLW	'R'		; Beep command
		SUBWF	RxReg,w
		BTFSC	STATUS,Z
		GOTO	BeepCommand
;-------------- invalid command - zero code --------------
		RETLW	0
 endif

LCD_Init_Command:
		RETLW	_LCD_Init_Command
LCD_Clear_Screen:
		RETLW	_LCD_Clear_Screen
LCD_Cursor_Home:
		RETLW	_LCD_Cursor_Home
LCD_Cursor_Right:
		RETLW	_LCD_Cursor_Right
LCD_Cursor_Left:
		RETLW	_LCD_Cursor_Left
LCD_Shift_Right:
		RETLW	_LCD_Shift_Right
LCD_Shift_Left:
		RETLW	_LCD_Shift_Left
LCD_Set_Cursor_Position:
		RETLW	_LCD_Set_Cursor_Position
LCD_PutChar:
		RETLW	_LCD_PutChar
LED_On:
		RETLW	_LED_On
LED_Off:
		RETLW	_LED_Off
LED_Toggle:
		RETLW	_LED_Toggle
BeepCommand:
		RETLW	_BeepCommand
LCD_PutString:
		RETLW	_LCD_PutString

;---------------- Run specufied command -------------------
RunCommand:
		MOVWF	tmp1
		SUBLW	EndOfCommandTable-CommandTable
		BTFSS	STATUS,C
		GOTO	InvalidCommand
		MOVLW	LOW CommandTable	;
		ADDWF	tmp1,f			; Offset is
		MOVLW	HIGH CommandTable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	tmp1,w		
		MOVWF	PCL				; load computed offset in PCL
InvalidCommand:
		RETURN

;-------------------- All commands are listed here -------------
;- Do not change numbers sequence because it's used in table addressing
_LCD_Init_Command:		EQU	.1
_LCD_Clear_Screen:		EQU	.2
_LCD_Cursor_Home:		EQU	.3
_LCD_Cursor_Right:		EQU	.4
_LCD_Cursor_Left:		EQU	.5
_LCD_Shift_Right:		EQU	.6
_LCD_Shift_Left:		EQU	.7
_LCD_Set_Cursor_Position	EQU	.8
_LCD_PutChar			EQU	.9
_LED_On				EQU	.10
_LED_Off			EQU	.11
_LED_Toggle			EQU	.12
_BeepCommand			EQU	.13
_LCD_PutString			EQU	.14

CommandTable:						;      0C0h is base address
		GOTO	Start				; command 00 - error
		GOTO	Do_LCD_Init			; command 01
		GOTO	Do_LCD_Clear_Screen		; command 02
		GOTO	Do_LCD_Cursor_Home		; command 03
		GOTO	Do_LCD_Cursor_Right		; command 04
		GOTO	Do_LCD_Cursor_Left		; command 05
		GOTO	Do_LCD_Shift_Right		; command 06
		GOTO	Do_LCD_Shift_Left		; command 07
		GOTO	Do_LCD_Set_Cursor_Position	; command 08
		GOTO	Do_LCD_PutChar			; command 09
		GOTO	Do_LED_On			; command 10
		GOTO	Do_LED_Off			; command 11
		GOTO	Do_LED_Toggle			; command 12
		GOTO	Do_BeepCommand			; command 13
		GOTO	Do_LCD_PutString		; command 14
EndOfCommandTable:	EQU	$

Do_LCD_Init:
		GOTO	LCDinit
Do_LCD_Clear_Screen:
		GOTO	ClearDisplay
Do_LCD_Cursor_Home:
		GOTO	CursorAtHome
Do_LCD_Cursor_Right:
		GOTO	CursorRight
Do_LCD_Cursor_Left:
		GOTO	CursorLeft
Do_LCD_Shift_Right:
		GOTO	DisplayShiftRight
Do_LCD_Shift_Left:
		GOTO	DisplayShiftLeft
Do_LCD_Set_Cursor_Position:
		RETURN
Do_LCD_PutChar:
		call    GetChar                 ; wait for a byte reception
		btfsc   _rcvOver                ; _rcvOver Gets Cleared when a Byte Is Received (in RxReg)
		goto    $-1                     ; USER can perform other jobs here, can poll _rcvOver bit
		btfsc   _FrameErr
		GOTO	Rcv_Error1
		movf    RxReg,W                 ;

		CALL	PutWinChar2LCD
		movwf   TxReg
		call    RS232_PutChar1
		RETURN
Rcv_Error1:
		CALL	FlashRedLED
		RETURN

Do_LED_On:
		CALL	GreenLEDon
		RETURN
Do_LED_Off:
		CALL	GreenLEDoff
		RETURN
Do_LED_Toggle:
		CALL	GreenLEDtoggle
		RETURN
Do_BeepCommand:
		CALL	Beep
		RETURN
Do_LCD_PutString:
		call    GetChar                 ; wait for a byte reception
		btfsc   _rcvOver                ; _rcvOver Gets Cleared when a Byte Is Received (in RxReg)
		goto    $-1                     ; USER can perform other jobs here, can poll _rcvOver bit
		btfsc   _FrameErr
		GOTO	Rcv_Error2
		movf    RxReg,W                 ;
		SUBLW	0
		BTFSC	STATUS,Z
		GOTO	PutStringRet
		movf    RxReg,W                 ;
		CALL	PutWinChar2LCD
		GOTO	Do_LCD_PutString
Rcv_Error2:
PutStringRet:
		RETURN		
;---------------------------------------------------------------
FlashRedLED:
;	CALL	RedLEDon
;	CALL	Delay100ms
;	CALL	RedLEDoff
	RETURN

;--------------- Hardware Self-test procedure -------------------
SelfTest:
		CALL	RedLEDoff
		CALL	GreenLEDon
		CALL	Delay100ms
		CALL	RedLEDon
		CALL	GreenLEDoff
		CALL	Delay100ms
		CALL	RedLEDon
		CALL	GreenLEDon
		CALL	Delay100ms
		CALL	RedLEDoff
		CALL	GreenLEDoff

		CALL	LCDinit
		CALL	DisplayOn
		CALL	DisplaySelfTestMessage
		CALL	Delay1s
		CALL	ClearDisplay
		RETURN

;------------------ Test menu --------------------------------
TestMenu:
		CALL	GreenLEDon
		CALL	DisplayOn
		CALL	DisplayTestMenuMessage
		BSF	Flag,_RedLEDmode	; set Red LED mode to show LCD busy state

TM0:
		MOVLW	_LEDflashCountValue
		MOVWF	LEDflashCount
TM1:
		MOVLW	.40
		CALL	SetDDRAMaddr	; set the cursor to the lower line

		CALL	InKey
		CALL	DisplayHexValue
		CALL	Delay100ms
		DECFSZ	LEDflashCount,f
		GOTO	TM1
		CALL	GreenLEDtoggle
		GOTO	TM0

;		RETURN

;------------------ Display Hexadecimal Value (Byte) -------------------
DisplayHexValue:
		MOVWF	KeyCode
		SWAPF	KeyCode,w
		ANDLW	0Fh
		SUBLW	.10-1
		BTFSC	STATUS,C
		GOTO	Number
;Letter (A..F)
		XORLW	0FFh
		ADDLW	'A'
		CALL	PutWinChar2LCD
		GOTO	LowerBits
Number:
		ADDLW	0F6h	; =-10
		XORLW	0FFh
		ADDLW	'0'
		CALL	PutWinChar2LCD
LowerBits:
		MOVF	KeyCode,w
		ANDLW	0Fh
		SUBLW	.10-1
		BTFSC	STATUS,C
		GOTO	NumberL
;Letter (A..F)
		XORLW	0FFh
		ADDLW	'A'
		CALL	PutWinChar2LCD
		GOTO	LowerBitsL
NumberL:
		ADDLW	0F6h	; =-10
		XORLW	0FFh
		ADDLW	'0'
		CALL	PutWinChar2LCD
LowerBitsL:
		RETURN


;----------------- Initialization on power-on -------------------
PowerOnInit:
;Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

;Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B0
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	DDRAMaddr
		CLRF	RAMportA
		CLRF	RAMportB
		CALL	UpdatePortA
		CALL	UpdatePortB
		BCF	Flag,_RedLEDmode	; set if red LED is used for LCD busy check
		BSF	Flag,_EchoToPC
		RETURN

;--------------------------------------------------------------------		
RedLEDon:
		BSF	RAMportB,_RedLEDon	; light red LED on
;		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------------
RedLEDoff:
		BCF	RAMportB,_RedLEDon	; light red LED off
;		CALL	UpdatePortB
		RETURN

;--------------------------------------------------------------------		
GreenLEDon:
		BSF	RAMportB,_GreenLEDon	; green LED on
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------------
GreenLEDoff:
		BCF	RAMportB,_GreenLEDon	; green LED off
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------------
GreenLEDtoggle:
		BTFSS	RAMportB,_GreenLEDon
		GOTO	GreenLEDset
		CALL	GreenLEDoff
		GOTO	GLT1
GreenLEDset:
		CALL	GreenLEDon
GLT1:
		RETURN

;--------- Check if LCD is busy ----------------
; out: PortBstatus
; modifies: WREG
LCDbusyCheck:
		MOVF	RAMportA,w
		MOVWF	KeepPortAstatus

		CALL	ResetRS
		CALL	SetRW
;Reprogram portB for reading
		BSF	STATUS,RP0
		MOVLW	_Init_B1
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CALL	SetE
		MOVF	Port_B,w	; Get bits 7..4
		CALL	ResetE
		MOVF	RAMportTemp,w
		ANDLW	B'11110000'
		MOVWF	PortBstatus
		SWAPF	PortBstatus,f
		CALL	SetE
		MOVF	Port_B,w	; Get bits 3..0
		CALL	ResetE
		ANDLW	B'11110000'
		IORWF	PortBstatus,F
		SWAPF	PortBstatus,f
;Reprogram portB for writing
		BSF	STATUS,RP0
		MOVLW	_Init_B0
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CALL	UpdatePortB
		CALL	ResetRS
		CALL	ResetRW
		MOVF	KeepPortAstatus,w
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN

;------------------ LCD Initialization ----------------------------
LCDinit:
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms

		CALL	ResetRS
		CALL	ResetRW

		MOVLW	B'00000011'
		CALL	PutData2LCD

		CALL	Delay5ms

		MOVLW	B'00000011'
		CALL	PutData2LCD


		CALL	Delay100ms

		MOVLW	B'00000011'
		CALL	PutData2LCD
		CALL	Delay5ms

		MOVLW	B'00000010'	; Function Set (Interface is 4-bit long)
		CALL	PutData2LCD
		CALL	Delay5ms

		MOVLW	B'00000010'
		CALL	PutData2LCD
		CALL	Delay5ms

;			B'0000NF**'
		MOVLW	B'00001000'
		CALL	PutData2LCD
		CALL	Delay5ms

		MOVLW	B'00000000'	; Display off
		CALL	PutData2LCD
		CALL	Delay5ms

		MOVLW	B'00001000'
		CALL	PutData2LCD
		CALL	Delay5ms

		MOVLW	B'00000000'	; Display on
		CALL	PutData2LCD
		CALL	Delay5ms

		MOVLW	B'000000001'
		CALL	PutData2LCD
		CALL	Delay5ms

		MOVLW	B'00000000'	; Entry mode set
		CALL	PutData2LCD
		CALL	Delay5ms

;			B'000001mS'	; where m=[1-increment, 0-decrement], S=1-display with shift	
		MOVLW	B'00000110'	; 
		CALL	PutData2LCD
		CALL	Delay5ms

		RETURN

;-------- LCD write procedure (set Enable [E]) signal to high level and then back to low level -----
LCDstrobe:
		CALL	SetE
		CALL	ResetE	; Data is valid at this time
		RETURN

;------- Set Enable Signal ---------------
SetE:
		BSF	RAMportA,_E
		GOTO	UpdatePortA

;------- Reset Enable Signal ---------------
ResetE:
		BCF	RAMportA,_E
		GOTO	UpdatePortA

;------- Set Register Select signal (0-instructions, 1-data) ---------------
SetRS:
		BSF	RAMportA,_RS
		GOTO	UpdatePortA

;------- Set Register Select signal (0-instructions, 1-data) ---------------
ResetRS:
		BCF	RAMportA,_RS
		GOTO	UpdatePortA

;------- Set Read/Write signal (0-write, 1-read) ---------------
SetRW:
		BSF	RAMportA,_RW
		GOTO	UpdatePortA

;------- Reset Read/Write signal (0-write, 1-read) ---------------
ResetRW:
		BCF	RAMportA,_RW
		GOTO	UpdatePortA

;---------- Put Byte to LCD --------------------
; input data: WREG
PutByte2LCD:
		MOVWF	LCDbyte

		BTFSC	Flag,_RedLEDmode
		CALL	RedLEDon
Wait1:
		CALL	LCDbusyCheck
		BTFSC	PortBstatus,_BF
		GOTO	Wait1

		BTFSC	Flag,_RedLEDmode
		CALL	RedLEDoff

		SWAPF	LCDbyte,w
		ANDLW	B'00001111'
		CALL	PutData2LCD

		BTFSC	Flag,_RedLEDmode
		CALL	RedLEDon
Wait2:
		CALL	LCDbusyCheck
		BTFSC	PortBstatus,_BF
		GOTO	Wait2

		BTFSC	Flag,_RedLEDmode
		CALL	RedLEDoff

		MOVF	LCDbyte,w
		ANDLW	B'00001111'
		CALL	PutData2LCD
		MOVF	LCDbyte,w	; restore WREG
		RETURN		

;----------- Put A Command to LCD --------------------
PutCommand2LCD:
		CALL	ResetRW
		CALL	ResetRS
		CALL	PutByte2LCD
		RETURN

;----------- Put A Character to LCD (LCD Encoding) -------------------
PutChar2LCD:
		CALL	ResetRW
		CALL	SetRS
		CALL	PutByte2LCD
		CALL	ResetRS
		RETURN

;----------- Put A Character to LCD (Windows Encoding) -------------------
PutWinChar2LCD:
		CALL	ResetRW
		CALL	SetRS
		CALL	Win2LCD
		CALL	PutByte2LCD
		CALL	ResetRS
		RETURN

;---------- PutData to LCD (low level) --------------------
; input data: LEDdataW (changed while processing)
PutData2LCD:
		MOVWF	LCDdataW
		SWAPF	LCDdataW,w
		ANDLW	B'11110000'
		MOVWF	LCDdataW

		MOVF	RAMportB,w
		ANDLW	B'00001111'
		IORWF	LCDdataW,w
		MOVWF	RAMportB
		CALL	UpdatePortB
		CALL	LCDstrobe
		RETURN		

;----------- Display On/Off Control -------------------------
DisplayOn:
;			B'00001DCB'	D=0-Display off, D=1-display on
; C=0-Cursor off, C=1-Cursor On; B=0-blink off, B=1-blink on
		MOVLW	B'00001111'	;
		CALL	PutByte2LCD
		RETURN

;-------- Clear display and return the cursor to home position (address 0)--------
ClearDisplay:
		MOVWF	temp
		MOVLW	B'00000001'	;
		CALL	PutByte2LCD
		MOVF	temp,w
		RETURN

;-------- Returns the cursor to home position (address 0)--------
; Also returns the display being shifted to the original position.
CursorAtHome:
		MOVWF	temp
		MOVLW	B'00000010'	;
		CALL	PutByte2LCD
		MOVF	temp,w
		RETURN

;-------- Moves the cursor right ----------
CursorRight:
		MOVWF	temp
		MOVLW	B'00010100'	;
		CALL	PutByte2LCD
		MOVF	temp,w
		RETURN

;-------- Moves the cursor left ----------
CursorLeft:
		MOVWF	temp
		MOVLW	B'00010000'	;
		CALL	PutByte2LCD
		MOVF	temp,w
		RETURN

;-------- Display shift right ----------
DisplayShiftRight:
		MOVWF	temp
		MOVLW	B'00011100'	;
		CALL	PutByte2LCD
		MOVF	temp,w
		RETURN

;-------- Display shift left ----------
DisplayShiftLeft:
		MOVWF	temp
		MOVLW	B'00011000'	;
		CALL	PutByte2LCD
		MOVF	temp,w
		RETURN

;---- Set DDRAM Address for LCD Display and moves the cursor to corresponding position ----
SetDDRAMaddr:
; in: DDRAM address in WREG [00.. .79]
		MOVWF	temp
		ANDLW	B'01111111'
		IORLW	B'10000000'
		CALL	PutByte2LCD
		MOVF	temp,w
		RETURN


;------------ Delay 5ms ----------------
Delay5ms:
; return
		MOVWF	temp2		; keep WREG
		MOVLW	.200		; ! Clock frequency specific constant
		MOVWF	temp1
Dly5ms:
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
		DECFSZ	temp1,f
		GOTO	Dly5ms
		MOVF	temp2,w		; restore WREG
		RETURN

;------------ Delay 100ms ----------------
Delay100ms:
; return
		MOVWF	temp3		; keep WREG
		MOVLW	.20		; ! Clock frequency specific constant
		MOVWF	temp4
Dly100ms:
		CALL	Delay5ms
		DECFSZ	temp4,f
		GOTO	Dly100ms
		MOVF	temp3,w		; restore WREG
		RETURN

;------------ Delay 1s ----------------
Delay1s:
; return
		MOVWF	temp5		; keep WREG
		MOVLW	.10		; ! Clock frequency specific constant
		MOVWF	temp6
Dly1s:
		CALL	Delay100ms
		DECFSZ	temp6,f
		GOTO	Dly1s
		MOVF	temp5,w		; restore WREG
		RETURN

;------------ Delay 5s ----------------
Delay5s:
		CALL	Delay1s
		CALL	Delay1s
		CALL	Delay1s
		CALL	Delay1s
		CALL	Delay1s
		RETURN

;-------------- Update port A using memory mirror copy ------------
UpdatePortA:
		MOVWF	RAMportTemp
		MOVF	RAMportA,w
		MOVWF	Port_A
		MOVF	RAMportTemp,w
		RETURN

;-------------- Update port B using memory mirror copy ------------
UpdatePortB:
		MOVWF	RAMportTemp
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVF	RAMportTemp,w
		RETURN

;--------- XLAT	Win to LCD character code converting -------------
Win2LCD:
; 0C0..0FFh - Russian Symbol Set in Windows
		MOVWF	InputCode
		SUBLW	0C0h			;W:=0C0h-nn
		BTFSC	STATUS,C
		GOTO	NoLookup
		MOVLW	0C0h			; C=0 if (-)
		SUBWF	InputCode,f
		CALL	TableLookup
		RETURN	
NoLookup:
		MOVF	InputCode,w
		RETURN
TableLookup:
		MOVLW	LOW Win2LCDtable	;
		ADDWF	InputCode,f		; Offset is
		MOVLW	HIGH Win2LCDtable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	InputCode,w		
		MOVWF	PCL			; load computed offset in PCL
Win2LCDtable:					;      0C0h is base address
		RETLW	041H			;0	00	'À'
		RETLW	0A0H			;0	01	'Á'
		RETLW	042H			;0	02	'Â'
		RETLW	0A1H			;0	03	'Ã'
		RETLW	0E0H			;0	04	'Ä'
		RETLW	045H			;0	05	'Å'
		RETLW	0A3H			;0	06	'Æ'
		RETLW	0A4H			;0	07	'Ç'
		RETLW	0A5H			;0	08	'È'
		RETLW	0A6H			;0	09	'É'
		RETLW	04BH			;0	0A	'Ê'
		RETLW	0A7H			;0	0B	'Ë'
		RETLW	04DH			;0	0C	'Ì'
		RETLW	048H			;0	0D	'Í'
		RETLW	04FH			;0	0E	'Î'
		RETLW	0A8H			;0	0F	'Ï'
		RETLW	050H			;0	10	'Ð'
		RETLW	043H			;0	11	'Ñ'
		RETLW	054H			;0	12	'Ò'
		RETLW	0A9H			;0	13	'Ó'
		RETLW	0AAH			;0	14	'Ô'
		RETLW	058H			;0	15	'Õ'
		RETLW	0E1H			;0	16	'Ö'
		RETLW	0ABH			;0	17	'×'
		RETLW	0ACH			;0	18	'Ø'
		RETLW	0E2H			;0	19	'Ù'
		RETLW	0ADH			;0	1A	'Ú'
		RETLW	0AEH			;0	1B	'Û'
		RETLW	06AH			;0	1C	'Ü'
		RETLW	0AFH			;0	1D	'Ý'
		RETLW	0B0H			;0	1E	'Þ'
		RETLW	0B1H			;0	1F	'ß'
		RETLW	061H			;0	20	'à'
		RETLW	0B2H			;0	21	'á'
		RETLW	0B3H			;0	22	'â'
		RETLW	0B4H			;0	23	'ã'
		RETLW	0E3H			;0	24	'ä'
		RETLW	065H			;0	25	'å'
		RETLW	0B6H			;0	26	'æ'
		RETLW	0B7H			;0	27	'ç'
		RETLW	0B8H			;0	28	'è'
		RETLW	0B9H			;0	29	'é'
		RETLW	0BAH			;0	2A	'ê'
		RETLW	0BBH			;0	2B	'ë'
		RETLW	0BCH			;0	2Ñ	'ì'
		RETLW	0BDH			;0	2D	'í'
		RETLW	06FH			;0	2E	'î'
		RETLW	0BEH			;0	2F	'ï'
		RETLW	070H			;0	30	'ð'
		RETLW	063H			;0	31	'ñ'
		RETLW	0BFH			;0	32	'ò'
		RETLW	079H			;0	33	'ó'
		RETLW	0E4H			;0	34	'ô'
		RETLW	0D4H			;0	35	'õ'
		RETLW	0E5H			;0	36	'ö'
		RETLW	0C0H			;0	37	'÷'
		RETLW	0C1H			;0	38	'ø'
		RETLW	0E6H			;0	39	'ù'
		RETLW	0C2H			;0	3A	'ú'
		RETLW	0C3H			;0	3B	'û'
		RETLW	0C4H			;0	3C	'ü'
		RETLW	0C5H			;0	3D	'ý'
		RETLW	0C6H			;0	3E	'þ'
		RETLW	0C7H			;0	3F	'ÿ'
;------------- END OF Win2LCD TABLE ------------------

DisplaySelfTestMessage:
		MOVWF	temp11
		MOVLW	LOW SelfTestMessage
		MOVWF	LowMessageAddr
		MOVLW	HIGH SelfTestMessage
		MOVWF	HighMessageAddr
		CALL	DisplayMessage
		MOVF	temp11,w
		RETURN

DisplayGreetings:
		MOVWF	temp11
		MOVLW	LOW GreetingMessage
		MOVWF	LowMessageAddr
		MOVLW	HIGH GreetingMessage
		MOVWF	HighMessageAddr
		CALL	DisplayMessage
		MOVF	temp11,w
		RETURN

DisplayTestMenuMessage:
		MOVWF	temp11
		MOVLW	LOW TestMenuMessage
		MOVWF	LowMessageAddr
		MOVLW	HIGH TestMenuMessage
		MOVWF	HighMessageAddr
		CALL	DisplayMessage
		MOVF	temp11,w
		RETURN

;---------------- Display Message procedure -----------------------------------
; in: HighMessageAddr, LowMessageAddr - message address
;  Message should consist of 'RETLW <char>' commands, followed by 'RETLW 0'
DisplayMessage:
		CLRF	CharCounter		; Clear position
DM1:
		MOVF	CharCounter,w
		MOVWF	Offset1
		CALL	MsgTableLookup
		IORLW	0
		BTFSC	STATUS,Z
		GOTO	RetDM
		BTFSC	Flag,_EchoToPC
		CALL	RS232_PutChar1
		CALL	PutWinChar2LCD
		INCF	CharCounter,f
		GOTO	DM1
RetDM:
		RETURN	
MsgTableLookup:
		MOVF	LowMessageAddr,w	;
		ADDWF	Offset1,f		; Offset is
		MOVF	HighMessageAddr,w	;
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset1,w		
		MOVWF	PCL			; load computed offset in PCL

;------------------------------ Keyboard scan procedure --------------------------
; Returns key code or 0ffh if no key pressed
InKey:
		MOVF	RAMportA,w	; Keep port state for portA
		MOVWF	temp7
		MOVF	RAMportB,w
		MOVWF	temp8

		CALL	ResetE

		CLRF	KeyCode
		MOVLW	0FEH
		MOVWF	KeySelMask
;Reprogram portB for reading data
		BSF	STATUS,RP0
		MOVLW	_Init_B1
		MOVWF	TRISB		;Set data direction for Port_B (input mode)
		BCF	STATUS,RP0
InKey1:
		MOVLW	B'11110000'
		ANDWF	RAMportA,f
		MOVF	KeySelMask,w
		ANDLW	B'00000111'
		IORWF	RAMportA,f
		CALL	UpdatePortA	; Select current row
		MOVF	Port_B,w	; Get bits 7..4
		ANDLW	B'11110000'
		MOVWF	RAMportB
		SWAPF	RAMportB,f
		RRF	RAMportB,f
		BTFSS	STATUS,C
		GOTO	InKeyRet	; pressed
		INCF	KeyCode,f
		RRF	RAMportB,f
		BTFSS	STATUS,C
		GOTO	InKeyRet	; pressed
		INCF	KeyCode,f
		RRF	RAMportB,f
		BTFSS	STATUS,C
		GOTO	InKeyRet	; pressed
		INCF	KeyCode,f
		RRF	RAMportB,f
		BTFSS	STATUS,C
		GOTO	InKeyRet	; pressed
; Not pressed - select next line of keys
		INCF	KeyCode,f
		BSF	STATUS,C	; Set carry flag
		RLF	KeySelMask,f
		BTFSC	KeySelMask,3	; if scan finished
		GOTO	InKey1
; Nothing pressed - 0FFh return code
		MOVLW	0FFh
		MOVWF	KeyCode
InKeyRet:
; Reprogram portB for writing
		BSF	STATUS,RP0
		MOVLW	_Init_B0
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0

		MOVF	temp7,w		; Restore ports
		MOVWF	RAMportA
		MOVF	temp8,w
		MOVWF	RAMportB
		CALL	UpdatePortA
		CALL	UpdatePortB
		MOVF	KeyCode,w
		ADDLW	1
		BTFSC	STATUS,Z	; if nothing pressed
		GOTO	InKeyRet1
		
		MOVLW	LOW KeyCodesTable	;
		ADDWF	KeyCode,f		; Offset is
		MOVLW	HIGH KeyCodesTable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	KeyCode,w		
		CALL	GotoPCL
		MOVWF	KeyCode
InKeyRet1:
		MOVF	KeyCode,w
		RETURN
GotoPCL:	MOVWF	PCL			; load computed offset in PCL

_Enter		EQU	0Dh	; ENTER key
_BackSpace	EQU	08h

KeyCodesTable:
		RETLW	'4'
		RETLW	'3'
		RETLW	'2'
		RETLW	'1'

		RETLW	_Enter
		RETLW	'0'
		RETLW	'9'
		RETLW	_BackSpace

		RETLW	'8'
		RETLW	'7'
		RETLW	'6'
		RETLW	'5'
;------------------------- End of Keyboard scan procedure ----------------------

;------------------------- Read Key procedure ----------------------------------
ReadKey:
		MOVLW	_MinKeyPressedTime
		MOVWF	KeyTimeCount
		BCF	Flag,_KeyPressed
RK0:
		CALL	InKey
		MOVWF	ReadKeyCode
		SUBLW	0FFh
		BTFSC	STATUS,Z
		GOTO	RK00		; Wait unlil a key is pressed
		GOTO	RK10
RK00:
; 0ffh - key is not pressed
		BSF	Flag,_KeyPressed
		GOTO	RK0
RK10:
; check KeyPressed flag
; if clear - keyboard was pressed since previous press - ignore that event
		BTFSS	Flag,_KeyPressed
		GOTO	RK0
RK1:
		CALL	InKey
		SUBWF	ReadKeyCode,w
		BTFSS	STATUS,Z
		GOTO	RK2
; values are equal, verify the minimum time
		DECFSZ	KeyTimeCount,f
		GOTO	RK1
		GOTO	RKret
RK2:
		GOTO	RK0
RKret:
; key is pressed, get the key value and return
		MOVF	ReadKeyCode,w
		RETURN

;===============================================================================
;------------ Beep procedure ---------------
; Input paremeters: Freq, Length(2 bytes)
Beep:
; return
		MOVWF	temp9
		MOVLW	.200
		MOVWF	Freq
		MOVLW	.70
		MOVWF	BeepLengthH
		MOVLW	.255
		MOVWF	BeepLengthL

		MOVF	RAMportB,w
		MOVWF	temp8

BeepCycleInt0:
		MOVF	Freq,w
		MOVWF	TempFreq
BeepCycleInt:
		DECFSZ	BeepLengthL,f
		GOTO	BC1
		DECFSZ	BeepLengthH,f
		GOTO	BC1
		GOTO	BC3
BC1:
		INCFSZ	TempFreq,f
		GOTO	BeepCycleInt
		MOVF	RAMportB,w
		XORLW	B'00000010'
		MOVWF	RAMportB
		MOVWF	Port_B
		GOTO	BeepCycleInt0
BC3:
		MOVF	temp8,w
		MOVWF	RAMportB
		CALL	UpdatePortB
		MOVF	temp9,w
		RETURN

;----------------- Bin to BCD Conversion ------------------
Bin2BCD:
		clrf	BCD_temp	;
		call	Display_100
		return
Display_100
		incf	BCD_temp,f
		addlw	.156		; == -100
		BTFSC	STATUS,C
		GOTO	Display_100	
		decf	BCD_temp,f
		addlw	.100
; error if WREG is not zero (overflow condition)

		clrf	BCD_temp
Display_10
		incf	BCD_temp,f
		addlw	.246		; == -10
		BTFSC	STATUS,C
		GOTO	Display_10
		decf	BCD_temp,f
		addlw	.10
		call	OutHighNibble		
		MOVWF	BCD_temp
		call	OutLowNibble		
		MOVF	BCD_Result,w
		return
OutHighNibble:	
		MOVWF	temp10
		MOVF	BCD_temp,w
		MOVWF	BCD_Result
		ADDLW	0	; clear carry
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		MOVF	temp10,w
		RETURN
OutLowNibble:	
		MOVWF	temp10
		MOVF	BCD_temp,w
		IORWF	BCD_Result,f
		MOVF	temp10,w
		RETURN
		
;---------------- Messages -------------------------------
SelfTestMessage:
;		RETLW	'S'
;		RETLW	'e'
;		RETLW	'l'
;		RETLW	'f'
;		RETLW	' '
;		RETLW	't'
;		RETLW	'e'
;		RETLW	's'
;		RETLW	't'
;		RETLW	' '
		RETLW	'O'
		RETLW	'k'
		RETLW	'.'
		RETLW	0

GreetingMessage:
;		RETLW	'W'
;		RETLW	'a'
;		RETLW	'i'
;		RETLW	't'
;		RETLW	'i'
;		RETLW	'n'
;		RETLW	'g'
;		RETLW	' '
;		RETLW	'f'
;		RETLW	'o'
;		RETLW	'r'
;		RETLW	' '
		RETLW	'C'
		RETLW	'O'
		RETLW	'M'
		RETLW	' '
		RETLW	0

TestMenuMessage:
		RETLW	'T'
		RETLW	'e'
		RETLW	's'
		RETLW	't'
		RETLW	':'
		RETLW	0

;-----------------------------------------------------------------------------
; Serial data format:
;  01234567
; 0xxxxxxxx1
; 0-Start bit (log 0=+12V)
; 1-Stop bit (log 1=-12V)

;----------------------------- Serial port routines --------------------------
;- Derived from AN555 
;	TITLE           "RS232 Communications : Half Duplex : PIC16C8x"
;	SUBTITLE        "Software Implementation : Interrupt Driven"
;  Description :
;               Half Duplex RS-232 Mode Is implemented in Software.
;               Both Reception & Transmission are Interrupt driven
;               Only 1 peripheral (RTCC) used for both transmission & reception
;               RTCC is used for both timing generation (for bit transmission & bit polling)
;               and Start Bit Detection in reception mode.
;               This is explained in more detail in the Interrupt Subroutine.
;               Programmable Baud Rate (speed depnding on Input Clock Freq.), programmable
;               #of bits, Parity enable/disable, odd/even parity is implemented.
;                       Parity & Framing errors are detected on Reception
;
;                               RS-232 Parameters
;
;The RS-232 Parameters are defined as shown below:
;
;               _ClkIn          :       Input Clock Frequency of the processor
;                                       (NOTE : RC Clock Mode Is Not Suggested due to wide variations)
;               _BaudRate       :       Desired Baud Rate. Any valid value can be used.
;                                       The highest Baud Rate achievable depends on Input Clock Freq.
;                                       300 to 4800 Baud was tested using 4 Mhz Input Clock
;                                       300 to 19200 Baud was tested using 10 Mhz Input Clock
;                                       Higher rates can be obtained using higher Input Clock Frequencies.
;                                       Once the _BaudRate & _ClkIn are specified the program
;                                       automatically selectes all the appropiate timings
;               _DataBits       :       Can specify 1 to 8 Bits.
;               _StopBits       :       Limited to 1 Stop Bit. Must set it to 1.
;               _PARITY_ENABLE  :       Parity Enable Flag. Set it to TRUE or FALSE. If PARITY
;                                       is used, then set it to TRUE, else FALSE. See "_ODD_PARITY" flag
;                                       description below
;               _ODD_PARITY     :       Set it to TRUE or FALSE. If TRUE, then ODD PARITY is used, else
;                                       EVEN Parity Scheme is used.
;                                       This Flag is ignored if _PARITY_ENABLE is set to FALSE.
;                
;
;  Usage :
;               An example is given in the main program on how to Receive & Transmit Data
;               In the example, the processor waits until a command is received. The command is interpreted
;               as the A/D Channel Number of PIC16C71. Upon reception of a command, the desired A/D channel
;               is selected and after A/D conversion, the 8 Bit A/D data is transmitted back to the Host.
;
;                       The RS-232 Control/Status Reg's bits are explained below :
;
;       "SerialStatus"          : RS-232 Status/Control Register
;
;       Bit 0   :       _txmtProgress   (1 if transmission in progress, 0 if transmission is complete)
;                                       After a byte is transmitted by calling "PutChar" function, the
;                                       user's code can poll this bit to check if transmission is complete.
;                                       This bit is reset after the STOP bit has been transmitted
;       Bit 1   :       _txmtEnable     Set this bit to 1 on initialization to enable transmission.
;                                       This bit can be used to Abort a transmission while the transmitter
;                                       is in progress (i.e when _txmtProgress = 1)
;       Bit 2   :       _rcvProgress    Indicates that the receiver is in middle of reception.It is reset when
;                                       a byte is received.
;       Bit 3   :       _rcvOver        This bit indicates the completion of Reception of a Byte. The user's
;                                       code can poll this bit after calling "GetChar" function. Once "GetChar"
;                                       function is called, this bit is 1 and is set to 0 after reception of
;                                       a complete byte (parity bit if enabled & stop bit)
;       Bit 4   :       _ParityErr      A 1 indicates Parity Error on Reception (for both even & odd parity) 
;       Bit 5   :       _FrameErr       A 1 indicates Framing Error On Reception
;
;       Bit 6   :       _unused_        Unimplemented Bit
;
;       Bit 7   :       _parityBit      The 9 th bit of transmission or reception (status of PARITY bit
;                                       if parity is enabled)
;
;       To Transmit A Byte Of Data :
;                       1) Make sure _txmtProgress & _rcvOver bits are cleared
;                       2) Load TxReg with data to be transmitted
;                       3) CALL  PutChar function                   
;
;       To Receive A Byte Of Data :
;                       1) Make sure _txmtProgress & _rcvOver bits are cleared
;                       2) CALL GetChar function
;                       3) The received Byte is in TxReg after _rcvOver bit is cleared
;
;
;
;       Program:          RS232.ASM 
;       Revision Date:   
;	                  May 17,1994 Scott Fink    (Rev 2)
;	                        	Corrected 7 bit and parity operation, corrected stop bit generation, corrected
;                       		receive prescaler settings.  Protected against inadvertant WDT reset.
;                         1-16-97      Compatibility with MPASMWIN 1.40

;			July-26-1998	Deleted RTS/CTS functionality

;*********************************************************************************************************
;                               Setup RS-232 Parameters
;*********************************************************************************************************

_ClkIn          equ     .8000000         ; Input Clock Frequency is 4 Mhz
_BaudRate       set     .4800            ; Baud Rate (bits per second) is
; .2400 is maximum for .3580000Hz resonator

_DataBits       set     .8               ; 8 bit data, can be 1 to 8
_StopBits       set     .1               ; 1 Stop Bit, 2 Stop Bits is not implemented

#define _PARITY_ENABLE  FALSE           ; NO Parity
#define _ODD_PARITY     FALSE           ; EVEN Parity, if Parity enabled

;*****************************************************************************************
;				RS-232 Header File
;   PIC16C6X/7X/8X
;*****************************************************************************************

_ClkOut		equ	(_ClkIn >> 2)		; Instruction Cycle Freq = CLKIN/4 
;

_CyclesPerBit	set	(_ClkOut/_BaudRate)
_tempCompute	set	(_CyclesPerBit >> 8)
;
;*****************************************************************************************
;		Auto Generation Of Prescaler & Rtcc Values
;   Computed during Assembly Time
;*****************************************************************************************

;  At first set Default values for RtccPrescale & RtccPreLoad
;
RtccPrescale	set	0
RtccPreLoad	set	_CyclesPerBit
UsePrescale	set	FALSE

 if (_tempCompute >= 1)
RtccPrescale	set	0
RtccPreLoad	set	(_CyclesPerBit >> 1)

UsePrescale	set	TRUE
 endif

 if (_tempCompute >= .2)
RtccPrescale	set	1
RtccPreLoad	set	(_CyclesPerBit >> 2)
 endif

 if (_tempCompute >= .4)
RtccPrescale	set	2
RtccPreLoad	set	(_CyclesPerBit >> 3)
 endif

 if (_tempCompute >= .8)
RtccPrescale	set	3
RtccPreLoad	set	(_CyclesPerBit >> 4)
 endif


 if (_tempCompute >= .16)
RtccPrescale	set	4
RtccPreLoad	set	(_CyclesPerBit >> 5)
 endif


 if (_tempCompute >= .32)
RtccPrescale	set	5
RtccPreLoad	set	(_CyclesPerBit >> 6)
 endif

 
 if (_tempCompute >= .64)
RtccPrescale	set	6
RtccPreLoad	set	(_CyclesPerBit >> 7)
 endif


 if   (_tempCompute >= .128)
RtccPrescale	set	7
RtccPreLoad	set	(_CyclesPerBit >> 8)
 endif

;
     if( (RtccPrescale == 0) && (RtccPreLoad < .60))
		messg	"Warning : Baud Rate May Be Too High For This Input Clock"
     endif
;
; Compute RTCC & Presclaer Values For 1.5 Times the Baud Rate for Start Bit Detection
;

_SBitCycles	set	(_ClkOut/_BaudRate) + ((_ClkOut/2)/_BaudRate)
_tempCompute	set	(_SBitCycles >> 8)

_BIT1_INIT	set	08
SBitPrescale	set	0
SBitRtccLoad	set	_SBitCycles


 if (_tempCompute >= 1)
SBitPrescale	set	0
SBitRtccLoad	set	(_SBitCycles >> 1)
_BIT1_INIT	set	0
 endif

 if (_tempCompute >= 2)
SBitPrescale	set	1
SBitRtccLoad	set	(_SBitCycles >> 2)
 endif

 if (_tempCompute >= 4)
SBitPrescale	set	2
SBitRtccLoad	set	(_SBitCycles >> 3)
 endif

 if (_tempCompute >= 8)
SBitPrescale	set	3
SBitRtccLoad	set	(_SBitCycles >> 4)
 endif


 if (_tempCompute >= .16)
SBitPrescale	set	4
SBitRtccLoad	set	(_SBitCycles >> 5)
 endif


 if (_tempCompute >= .32)
SBitPrescale	set	5
SBitRtccLoad	set	(_SBitCycles >> 6)
 endif


 if (_tempCompute >= .64)
SBitPrescale	set	6
SBitRtccLoad	set	(_SBitCycles >> 7)
 endif


 if   (_tempCompute >= .128)
SBitPrescale	set	7
SBitRtccLoad	set	(_SBitCycles >> 8)
 endif

    

;
;*****************************************************************************************
;
#define	_Cycle_Offset1	.24			;account for interrupt latency, call time

LOAD_RTCC	MACRO	Mode, K, Prescale

    if(UsePrescale == 0 && Mode == 0)
	movlw	-K + _Cycle_Offset1
    else
	movlw	-K + (_Cycle_Offset1 >> (Prescale+1))  ; Re Load RTCC init value + INT Latency Offset
    endif
	movwf	TMR0		; Note that Prescaler is cleared when RTCC is written

		ENDM
;*****************************************************************************************

;***************************************************************************************************

_OPTION_SBIT	set	0x38		; Increment on Ext Clock (falling edge), for START Bit Detect

  if UsePrescale
_OPTION_INIT	set	0x00		; Prescaler is used depending on Input Clock & Baud Rate
  else
_OPTION_INIT	set	0x0F
  endif

;*********************************************************************************************************
;                               RS-232 Routines
;;*********************************************************************************************************
;                               Interrupt Service Routine
;
; Only RTCC Inturrupt Is used. RTCC Inturrupt is used as timing for Serial Port Receive & Transmit
; Since RS-232 is implemented only as a Half Duplex System, The RTCC is shared by both Receive &
; Transmit Modules.
;       Transmission :
;                       RTCC is setup for Internal Clock increments and interrupt is generated when
;                       RTCC overflows. Prescaler is assigned, depending on The INPUT CLOCK & the
;                       desired BAUD RATE.
;       Reception :
;                       When put in receive mode, RTCC is setup for external clock mode (FALLING EDGE)
;                       and preloaded with 0xFF. When a Falling Edge is detected on RTCC Pin, RTCC 
;                       rolls over and an Interrupt is generated (thus Start Bit Detect). Once the start
;                       bit is detected, RTCC is changed to INTERNAL CLOCK mode and RTCC is preloaded
;                       with a certain value for regular timing interrupts to Poll RTCC Pin (i.e RX pin). 
;
;*********************************************************************************************************

Interrupt:
	btfss   INTCON,RTI_Flag
	retfie                          ; other interrupt, simply return & enable GIE
;
; Save Status On INT : WREG & STATUS Regs
;
	movwf   SaveWReg
	swapf   STATUS,W               ; affects no STATUS bits : Only way OUT to save STATUS Reg ?????
	movwf   SaveStatus
;
	btfsc   _txmtProgress
	goto    _TxmtNextBit            ; Txmt Next Bit
	btfsc   _rcvProgress
	goto    _RcvNextBit             ; Receive Next Bit
	goto    _SBitDetected           ; Must be start Bit     
;
RestoreIntStatus:
	swapf   SaveStatus,W
	movwf   STATUS                 ; restore STATUS Reg
	swapf   SaveWReg, F             ; save WREG
	swapf   SaveWReg,W              ; restore WREG
	bcf     INTCON,RTI_Flag
	retfie
;
;*********************************************************************************************************
;  
;  
;
; Configure TX Pin as output, make sure TX Pin Comes up in high state on Reset
; Configure, RX_Pin (RTCC pin) as Input, which is used to poll data on reception
;
;  Program Memory :     9 locations
;  Cycles         :     10
;*********************************************************************************************************
						
InitSerialPort:
	clrf    SerialStatus
	return
;
;*********************************************************************************************************

;*********************************************************************************************************
;				PutChar Function
;
;	Function to transmit A Byte Of Data
;	Before calling this routine, load the Byte to be transmitted into TxReg
;	Make sure _txmtProgress & _rcvOver bits (in Status Reg) are cleared before
;	calling this routine
;
;  Program Memory :	6 locations (10 locations if PARITY is Used)
;  Cycles	  :	8 (13 if PARITY is Used)
;
;*********************************************************************************************************
RS232_PutChar:
	bsf	_txmtEnable			; enable transmission
	bsf	_txmtProgress

	movlw	_DataBits+1
	movwf	BitCount
	movlw	1
	movwf	ExtraBitCount	

	decf	BitCount,f

	call	_TxmtStartBit
	bsf	INTCON,RTI_En				; Enable RTCC Overflow INT
	retfie					; return with _GIE Bit Set

RS232_PutChar1:
	MOVWF	temp12
	movwf   TxReg
	call    RS232_PutChar
	btfsc   _txmtProgress
	goto    $-1                     ; Loop Until Transmission Over, User Can Perform Other Jobs
	MOVF	temp12,w
	RETURN
;
;*********************************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :   30 locations  (38 locations if PARITY is used)
;  Cycles	  :   15 Worst Case
;
;*********************************************************************************************************

_TxmtNextBit:
	bcf	STATUS,RP0
	LOAD_RTCC  0,RtccPreLoad, RtccPrescale	; Macro to reload RTCC

	movf	BitCount, F			;done with data xmission?
	btfsc	STATUS,Z
	goto	_ParityOrStop			;yes, do parity or stop bit

	decf	BitCount, F
	goto	_NextTxmtBit			;no, send another

_ParityOrStop:
	movf	ExtraBitCount,f			;check if sending stop bit
	btfsc	STATUS,Z
	goto	DoneTxmt
	decf 	ExtraBitCount,f

_StopBit:
	BCF	TX	;bsf	TX				; STOP Bit is High
	goto	RestoreIntStatus
;	goto	DoneTxmt

_NextTxmtBit:
	bsf	STATUS,C
	rrf	TxReg, F
	btfss	STATUS,C
        BSF	TX	;bcf	TX
	btfsc	STATUS,C
	BCF	TX	;bsf	TX

	btfss	_txmtEnable
	bsf	INTCON,RTI_En				; disable further interrupts, Transmission Aborted

	goto	RestoreIntStatus

DoneTxmt
	BCF	TX	;bsf	TX				;STOP Bit is High
	bcf	INTCON,RTI_En				;disable further interrupts
	bcf	_txmtProgress			;indicates end of xmission
	goto	RestoreIntStatus
;
;*********************************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :	9 locations
;  Cycles	  :	10
;
;*********************************************************************************************************
_TxmtStartBit:
	bcf	STATUS,RP0
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
	movlw	(_OPTION_INIT | RtccPrescale)
	movwf	OPTIONREG				; Set Option Reg Located In Page 1
	bcf	STATUS,RP0				; make sure to select Page 0
	BSF	TX	;bcf	TX				; Send Start Bit
	movlw	-RtccPreLoad			; Prepare for Timing Interrupt
	movwf	TMR0
	bcf	INTCON,RTI_Flag
	return

;*****************************************************************************************
;			GetChar Function
;  Receives a Byte Of Data
;		When reception is complete, _rcvOver Bit is cleared
;		The received data is in RxReg
;
;  Program Memory :	15 locations (17 locations if PARITY is used)
;  Cycles	  :	16 (18 if PARITY is USED)
;
;*****************************************************************************************
GetChar:
	bcf	STATUS,RP0
	bsf	_rcvOver		; Enable Reception, this bit gets reset on Byte Rcv Complete

	movlw	_DataBits+1
	movwf	BitCount
	movlw	1
	movwf	ExtraBitCount	

        clrf	RxReg
	bcf	_FrameErr
        bcf	_ParityErr	     ; Init Parity & Framing Errors
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
        movlw	_OPTION_SBIT	     ; Inc On Ext Clk Falling Edge
	movwf	OPTIONREG		     ; Set Option Reg Located In Page 1
	bcf	STATUS,RP0		     ; make sure to select Page 0
	movlw	0xFF
	movwf	TMR0		     ; A Start Bit will roll over RTCC & Gen INT
	bcf	INTCON,RTI_Flag
	bsf	INTCON,RTI_En		     ; Enable RTCC Interrupt
	retfie			     ; Enable Global Interrupt

;*****************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :	14 locations
;  Cycles	  :	12 (worst case)
;
;*****************************************************************************************
_SBitDetected:
	bcf	STATUS,RP0
	btfsc	RX_Pin				; Make sure Start Bit Interrupt is not a Glitch
	goto	_FalseStartBit			; False Start Bit	
	bsf	_rcvProgress
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
	movlw	(_BIT1_INIT | SBitPrescale)	; Switch Back to INT Clock
	movwf	OPTIONREG				; Set Option Reg Located In Page 1
	bcf	STATUS,RP0				; make sure to select Page 0
	LOAD_RTCC  1,(SBitRtccLoad), SBitPrescale
	goto	RestoreIntStatus

_FalseStartBit:
	movlw	0xFF
        movwf	TMR0				; reload RTCC with 0xFF for start bit detection
	goto	RestoreIntStatus

;*****************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :	28 locations ( 43 locations with PARITY enabled)
;  Cycles	  :     24 Worst Case 
;
;*****************************************************************************************
_RcvNextBit:
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
	movlw	(_OPTION_INIT | RtccPrescale)	; Switch Back to INT Clock
	movwf	OPTIONREG				; Set Option Reg Located In Page 1

	bcf	STATUS,RP0
	movf	Port_A,W	; read RX pin immediately into WREG
	movwf	RxTemp
	LOAD_RTCC  0,RtccPreLoad, RtccPrescale	; Macro to reload RTCC
	movf	Port_A,W
	xorwf	RxTemp,W
	andlw	RX_MASK		; mask for only RX PIN (RA4)
	btfsc	STATUS,Z
	goto	_PinSampled	; both samples are same state
_SampleAgain:
	movf	Port_A,W
	movwf	RxTemp		; 2 out of 3 majority sampling done
_PinSampled:
	movf	BitCount,f
	btfsc	STATUS,Z
	goto	_RcvP_Or_S

	decfsz	BitCount, F
	goto	_NextRcvBit

_RcvP_Or_S:
_RcvStopBit:
	btfss	RX
	bsf	_FrameErr		; may be framing Error or Glitch        
	bcf	INTCON,RTI_En			; disable further interrupts
	bcf	_rcvProgress
	bcf	_rcvOver		; Byte Received, Can RCV/TXMT an other Byte

	goto	RestoreIntStatus

_NextRcvBit:
	bcf	STATUS,C
	btfsc	RX			; prepare bit for shift
	bsf	STATUS,C	
	rrf	RxReg, F		; shift in received data	
	goto	RestoreIntStatus

		END

