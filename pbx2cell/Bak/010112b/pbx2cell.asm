; Date: 11-Jan-2001 Rev. A
;--------- Project 'PBX to N5110 interface' -------
; Status: 
; F=9.216MHz 
; 1 command=.434027778 mks
#define CLOCK 9216000
#define _SPBRG_Value	.14	; for 9600 baud rate @ 9.216 MHz OSC (low speed mode)

#define NONE	0
#define ODD	1
#define PARITY_MODE ODD

#include <p16F877.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _HS_OSC & _WRT_ENABLE_ON & _LVP_OFF & _DEBUG_OFF & _CPD_OFF
		TITLE	"Project"
		LIST P=16F877

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
;		INCLUDE "Const.asm"

CR		EQU	0dh
LF		EQU	0Ah
ESC		EQU	1Bh

TRUE	equ	1
FALSE	equ	0

#define DEBUG		FALSE
#define LED_DEBUG	TRUE
#define IR_SEND_DEBUG	FALSE

		ORG	0000h

		clrf    PCLATH            ; ensure page bits are cleared
		GOTO	Start		; 0000
;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit
		CALL	RedLEDoff
S0:
	MOVLW	'U'
	CALL	SW_SendChar
	MOVLW	'0'
	CALL	SW_SendChar
	MOVLW	'1'
	CALL	SW_SendChar
	MOVLW	'2'
	CALL	SW_SendChar
	GOTO	S0
#if DEBUG
;	MOVLW	0feh
;	MOVWF	IR_LengthCounterL
;	MOVLW	7fh
;	MOVWF	IR_LengthCounterH
;	CALL	CounterCheck
;	CALL	IR_Grab
 goto aaa
#endif
		CALL	InitSerial

		CALL	StartupCheck
Start1:
		CALL	IR_Grab
		GOTO	Start1

;--------------------------------------------------------------------
StartupCheck:
; check button on reset; if pressed then go to terminal menu
		CALL	ButtonCheck
		ANDLW	1
		BTFSC	STATUS,Z
		GOTO	NotPressed
; pressed
		CALL	RedLEDon
		CALL	MainMenu
		CALL	RedLEDoff
NotPressed:
		RETURN

;--------------------------------------------------------------------
IR_Grab:
		CALL	GetCurrentAddress
		BCF	PORTA,_AddrStrobe		

; waiting for the first IR pulse
WaitFirstPulse:
WaitFirstPulse1:
#if !DEBUG
		BTFSC	PORTA,_IR_Data
		GOTO	WaitFirstPulse1
#else
		NOP
		NOP
#endif
		GOTO	CountLowLevel

; This is level 1
;----------------- HIGH LEVEL ---------------
CountHighLevel0a:
		GOTO	$+1
		GOTO	CountHighLevel0
CountHighLevel:
#if LED_DEBUG
		BCF	PORTC,_RedLED
#else
		NOP
#endif
; initialize counter
		MOVLW	.2	; initial value
		MOVWF	IR_LengthCounterL
		CLRF	IR_LengthCounterH
CountHighLevel0:
; 30 mks is one internal cycle
; increment counter
		INCFSZ	IR_LengthCounterL,f
		GOTO	CountHighLevel1
		INCF	IR_LengthCounterH,f
CountHighLevel1:
		BTFSC	IR_AddressH,7		; check if pointer is out of memory
		GOTO	MemoryIsFull
; check for maximum allowable value (RAM size-2)
_HighCountValue	EQU	7FFEh

		CALL	CounterCheck	; 14 CLK
		IORLW	0
		BTFSS	STATUS,Z	; overflow if Z
		GOTO	CountHighLevel2
; Too long high-level pulse, it means the end

; write 'OVERFLOW' code to ext. RAM
_OverflowCode	EQU	0ffffh
; update address
		MOVF	IR_AddressH,w
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe		
		BCF	PORTA,_AddrStrobe		
		MOVF	IR_AddressL,w
		MOVWF	PORTB
; write OverflowCode L to ext RAM
		MOVLW	LOW _OverflowCode
		ANDLW	0fh
		MOVWF	PORTA
		MOVLW	(LOW _OverflowCode) >>4
		MOVWF	PORTD
		BCF	PORTC,_WE	; write pulse
		BSF	PORTC,_WE
; Increment IR_Address
		INCFSZ	IR_AddressL,f
		GOTO	Overflow1
		INCF	IR_AddressH,f
Overflow1:
; update address
		MOVF	IR_AddressH,w
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe		
		BCF	PORTA,_AddrStrobe		
		MOVF	IR_AddressL,w
		MOVWF	PORTB
; write _OverflowCode H to ext RAM
		MOVLW	HIGH _OverflowCode
		ANDLW	0fh
		MOVWF	PORTA
		MOVLW	(HIGH _OverflowCode) >>4
		ANDLW	0fh
		MOVWF	PORTD
		BCF	PORTC,_WE	; write pulse
		BSF	PORTC,_WE
; Increment IR_Address
		INCFSZ	IR_AddressL,f
		GOTO	Overflow2
		INCF	IR_AddressH,f
Overflow2:
		CALL	UpdateExtIR_Address
		GOTO	WaitFirstPulse

CountHighLevel2:
; check if pulse is finished
#if !DEBUG
		BTFSC	PORTA,_IR_Data
		GOTO	CountHighLevel0a
#else
		NOP
		NOP
#endif
; got low level - high-level pulse is finished
; write to ext RAM
; IR_LengthCounterL

; update address
		MOVF	IR_AddressH,w
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe		
		BCF	PORTA,_AddrStrobe		
		MOVF	IR_AddressL,w
		MOVWF	PORTB
; write IR_LengthCounterL to ext RAM
		MOVF	IR_LengthCounterL,w
		ANDLW	0fh
		MOVWF	PORTA
		SWAPF	IR_LengthCounterL,w
		ANDLW	0fh
		MOVWF	PORTD
		BCF	PORTC,_WE	; write pulse
		BSF	PORTC,_WE
; Increment IR_Address
		INCFSZ	IR_AddressL,f
		GOTO	CountHighLevel2a
		INCF	IR_AddressH,f
CountHighLevel2a:
; update address
		MOVF	IR_AddressH,w
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe		
		BCF	PORTA,_AddrStrobe		
		MOVF	IR_AddressL,w
		MOVWF	PORTB
; set bit 7 as a flag of level 1
		BSF	IR_LengthCounterH,7
; write IR_LengthCounterH to ext RAM
		MOVF	IR_LengthCounterH,w
		ANDLW	0fh
		MOVWF	PORTA
		SWAPF	IR_LengthCounterH,w
		ANDLW	0fh
		MOVWF	PORTD
		BCF	PORTC,_WE	; write pulse
		BSF	PORTC,_WE
; Increment IR_Address
		INCFSZ	IR_AddressL,f
		GOTO	CountHighLevel2c
		INCF	IR_AddressH,f
CountHighLevel2c:

		CALL	UpdateExtIR_Address
		CALL	Delay23mks
		GOTO	CountLowLevel

CountLowLevel0a:
		GOTO	$+1
		GOTO	CountLowLevel0

;----------------- LOWER LEVEL ---------------
CountLowLevel:
#if LED_DEBUG
		BSF	PORTC,_RedLED
#else
		NOP
#endif
; initialize counter
		MOVLW	.2	; initial value
		MOVWF	IR_LengthCounterL
		CLRF	IR_LengthCounterH
CountLowLevel0:
; increment counter
		INCFSZ	IR_LengthCounterL,f
		GOTO	CountLowLevel1
		INCF	IR_LengthCounterH,f
CountLowLevel1:
		BTFSC	IR_AddressH,7		; check if pointer is out of memory
		GOTO	MemoryIsFull
; check for maximum allowable value (7ffeh)
		CALL	CounterCheck	; 14 CLK
		IORLW	0
		BTFSS	STATUS,Z	; overflow if Z
		GOTO	CountLowLevel2
; Too long low-level pulse, wait until it ends
#if !DEBUG
WaitEndOfLowPulse:
		BTFSS	PORTA,_IR_Data
		GOTO	WaitEndOfLowPulse
#else
		NOP
		NOP
#endif

; write 'OVERFLOW' code to ext. RAM
_OverflowLowCode	EQU	07fffh
; update address
		MOVF	IR_AddressH,w
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe		
		BCF	PORTA,_AddrStrobe		
		MOVF	IR_AddressL,w
		MOVWF	PORTB
; write OverflowCode L to ext RAM
		MOVLW	LOW _OverflowLowCode
		ANDLW	0fh
		MOVWF	PORTA
		MOVLW	(LOW _OverflowLowCode) >>4
		MOVWF	PORTD
		BCF	PORTC,_WE	; write pulse
		BSF	PORTC,_WE
; Increment IR_Address
		INCFSZ	IR_AddressL,f
		GOTO	OverflowL1
		INCF	IR_AddressH,f
OverflowL1:
; update address
		MOVF	IR_AddressH,w
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe		
		BCF	PORTA,_AddrStrobe		
		MOVF	IR_AddressL,w
		MOVWF	PORTB
; write _OverflowCode H to ext RAM
		MOVLW	HIGH _OverflowLowCode
		ANDLW	0fh
		MOVWF	PORTA
		MOVLW	(HIGH _OverflowLowCode) >>4
		ANDLW	0fh
		MOVWF	PORTD
		BCF	PORTC,_WE	; write pulse
		BSF	PORTC,_WE
; Increment IR_Address
		INCFSZ	IR_AddressL,f
		GOTO	OverflowL2
		INCF	IR_AddressH,f
OverflowL2:
		CALL	UpdateExtIR_Address
		GOTO	WaitFirstPulse
CountLowLevel2:
; check if low level is finished
#if !DEBUG
		BTFSS	PORTA,_IR_Data
		GOTO	CountLowLevel0a
#else
		NOP
		NOP
#endif
; got high level - low-level pulse is finished
; write to ext RAM
; update address
		MOVF	IR_AddressH,w
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe		
		BCF	PORTA,_AddrStrobe		
		MOVF	IR_AddressL,w
		MOVWF	PORTB
; write IR_LengthCounterL to ext RAM
		MOVF	IR_LengthCounterL,w
		ANDLW	0fh
		MOVWF	PORTA
		SWAPF	IR_LengthCounterL,w
		ANDLW	0fh
		MOVWF	PORTD
		BCF	PORTC,_WE	; write pulse
		BSF	PORTC,_WE
; Increment IR_Address
		INCFSZ	IR_AddressL,f
		GOTO	CountLowLevel2a
		INCF	IR_AddressH,f
CountLowLevel2a:
; update address
		MOVF	IR_AddressH,w
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe		
		BCF	PORTA,_AddrStrobe		
		MOVF	IR_AddressL,w
		MOVWF	PORTB
; write IR_LengthCounterH to ext RAM
		MOVF	IR_LengthCounterH,w
		ANDLW	0fh
		MOVWF	PORTA
		SWAPF	IR_LengthCounterH,w
		ANDLW	0fh
		MOVWF	PORTD
		BCF	PORTC,_WE	; write pulse
		BSF	PORTC,_WE
; Increment IR_Address
		INCFSZ	IR_AddressL,f
		GOTO	CountLowLevel2b
		INCF	IR_AddressH,f
CountLowLevel2b:

		CALL	UpdateExtIR_Address
		CALL	Delay23mks
		GOTO	CountHighLevel

;--------------------------------------------------------------------
UpdateExtIR_Address:
; Update IR_Address Counter in the external RAM
_PointerAddress	EQU	0002h	; pointer address in ext. RAM
; update address
		MOVLW	HIGH _PointerAddress
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe		
		BCF	PORTA,_AddrStrobe		
		MOVLW	LOW _PointerAddress
		MOVWF	PORTB
; write Pointer (L) to ext RAM
		MOVF	IR_AddressL,w
		ANDLW	0fh
		MOVWF	PORTA
		SWAPF	IR_AddressL,w
		ANDLW	0fh
		MOVWF	PORTD
		BCF	PORTC,_WE	; write pulse
		BSF	PORTC,_WE
; update address
		MOVLW	HIGH (_PointerAddress+1)
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe		
		BCF	PORTA,_AddrStrobe		
		MOVLW	LOW (_PointerAddress+1)
		MOVWF	PORTB
; write Pointer (L) to ext RAM
		MOVF	IR_AddressH,w
		ANDLW	0fh
		MOVWF	PORTA
		SWAPF	IR_AddressH,w
		ANDLW	0fh
		MOVWF	PORTD
		BCF	PORTC,_WE	; write pulse
		BSF	PORTC,_WE

		RETURN

;--------------------------------------------------------------------
Delay23mks:
		NOP		; 1
		GOTO	$+1	; 2
		GOTO	$+1	; 2
		GOTO	$+1	; 2
		GOTO	$+1	; 2
		GOTO	$+1	; 2
		GOTO	$+1	; 2
		GOTO	$+1	; 2
		GOTO	$+1	; 2
		GOTO	$+1	; 2
		RETURN		; 2+2 (call included)

;--------------------------------------------------------------------
GetCurrentAddress:
; Get current address from ext. memory
		MOVLW	HIGH _PointerAddress
		MOVWF	AddressH
		MOVLW	LOW _PointerAddress
		MOVWF	AddressL
		CALL	UpdateAddress
		CALL	ReadRAM_Data
		MOVWF	IR_AddressL
		CALL	IncAddress
		CALL	ReadRAM_Data
		MOVWF	IR_AddressH
		RETURN

;--------------------------------------------------------------------
MemoryIsFull:
		CALL	RedLEDon
		CALL	Delay
		CALL	RedLEDoff
		CALL	Delay
		GOTO	MemoryIsFull
;--------------------------------------------------------------------
Delay:
		MOVLW	30h
		MOVWF	DelayTemp1
Delay1:
		MOVLW	0FFh
		MOVWF	DelayTemp2
Delay2:
		DECFSZ	DelayTemp2,f
		GOTO	Delay2
		DECFSZ	DelayTemp1,f
		GOTO	Delay1
		RETURN

;--------------------------------------------------------------------
; 14 clocks (including call)
CounterCheck:
; Compare higher bytes
		MOVLW	HIGH _HighCountValue
		SUBWF	IR_LengthCounterH,w		;
		BTFSS	STATUS,Z
		GOTO	Cmpr_notz1
; Compare lower bytes
		NOP
		MOVLW	LOW _HighCountValue
		SUBWF	IR_LengthCounterL,w		;
Cmpr_notz:
		BTFSS	STATUS,C		;
		GOTO	TE_Exit
		NOP
; Counter is more or equal than max. value
		RETLW	0			;
TE_Exit:
		RETLW	1			;
Cmpr_notz1:
		GOTO	Cmpr_notz

;--------------------------------------------------------------------
MainMenu:
		BCF	Flag,_Exit

; show main menu on a terminal

		MOVLW	LOW MainMessage
		MOVWF	MessageAddrL
		MOVLW	HIGH MainMessage
		MOVWF	MessageAddrH
		CALL	DisplayMessage

		CALL	GetChar
		CALL	Selection

		BTFSS	Flag,_Exit
		GOTO	MainMenu

		RETURN

;--------------------------------------------------------------------
DisplayMessage:
		CLRF	CharCounter
DisplayMessage1:
		MOVF	CharCounter,w
		CALL	GetMessageChar
		IORLW	0
		BTFSC	STATUS,Z
		GOTO	DisplayMessageRet
		CALL	SendChar
		INCF	CharCounter,f
		GOTO	DisplayMessage1
DisplayMessageRet:
		RETURN

;--------------------------------------------------------------------
; modes are:

_ResetPointer		EQU	'1'
_ClearRAM		EQU	'2'
_TestRAM		EQU	'3'
_ExitFromTerminal	EQU	'4'

Selection:
		MOVF	Select,w
		SUBLW	_ResetPointer
		BTFSC	STATUS,Z
		GOTO	ResetPointer

		MOVF	Select,w
		SUBLW	_ClearRAM
		BTFSC	STATUS,Z
		GOTO	ClearRAM

		MOVF	Select,w
		SUBLW	_TestRAM
		BTFSC	STATUS,Z
		GOTO	TestRAM

		MOVF	Select,w
		SUBLW	_ExitFromTerminal
		BTFSC	STATUS,Z
		GOTO	ExitFromTerminal

		RETURN

;--------------------------------------------------------------------
; get current character from table in program memory
; in: W=offset
GetMessageChar:
		MOVWF	Offset
		MOVF	MessageAddrL,w
		ADDWF	Offset,f	
		MOVF	MessageAddrH,w
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL

;--------------------------------------------------------------------
MainMessage:
		RETLW	CR
		RETLW	LF

		RETLW	'-'
		RETLW	'-'
		RETLW	'-'
		RETLW	'-'
		RETLW	' '
		RETLW	'M'
		RETLW	'a'
		RETLW	'i'
		RETLW	'n'
		RETLW	' '
		RETLW	'M'
		RETLW	'e'
		RETLW	'n'
		RETLW	'u'
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	'-'
		RETLW	'-'
		RETLW	'-'
		RETLW	'-'
		RETLW	CR
		RETLW	LF
;
		RETLW	0

;--------------------------------------------------------------------
SureMessage:
		RETLW	CR
		RETLW	LF
		RETLW	'A'
		RETLW	'r'
		RETLW	'e'
		RETLW	' '
		RETLW	'y'
		RETLW	'o'
		RETLW	'u'
		RETLW	' '
		RETLW	'S'
		RETLW	'U'
		RETLW	'R'
		RETLW	'E'
		RETLW	' '
		RETLW	'('
		RETLW	'Y'
		RETLW	'/'
		RETLW	'N'
		RETLW	')'
		RETLW	'?'
		RETLW	CR
		RETLW	LF

		RETLW	0

;--------------------------------------------------------------------
ResetPointer:
; Reset ext. RAM Data pointer to the initial location
		CALL	AreYouSureCheck
		IORLW	0
		BTFSS	STATUS,Z
		CALL	SetInitialAddress
		RETURN

;--------------------------------------------------------------------
AreYouSureCheck:
; show are you sure menu on a terminal

		MOVLW	LOW SureMessage
		MOVWF	MessageAddrL
		MOVLW	HIGH SureMessage
		MOVWF	MessageAddrH
		CALL	DisplayMessage

		CALL	GetChar
		MOVWF	temp
		SUBLW	'Y'
		BTFSC	STATUS,Z
		GOTO	Sure
		MOVF	temp,w
		SUBLW	'y'
		BTFSC	STATUS,Z
		GOTO	Sure
; Not Sure
		RETLW	0	; not sure
Sure:
		RETLW	1	; sure

;--------------------------------------------------------------------
ClearRAM:
		CALL	AreYouSureCheck
		IORLW	0
		BTFSC	STATUS,Z
		GOTO	ClearDataRet
; Clear Data
		CALL	ClearAddress
ClearDataCycle:
		MOVLW	0
		CALL	WriteRAM_Data
		CALL	IncAddress

		MOVF	AddressH,w
		SUBLW	07Fh
		BTFSS	STATUS,Z
		GOTO	ClearData1
		MOVF	AddressL,w
		SUBLW	0FFh
		BTFSS	STATUS,Z
		GOTO	ClearData1
; end address reached (32KBytes)
		GOTO	ClearData2
ClearData1:
		GOTO	ClearDataCycle
ClearData2:
		CALL	SetInitialAddress
		CALL	SetSignature
ClearDataRet:
		RETURN

;--------------------------------------------------------------------
SetInitialAddress:
; Set Initial Data Address to 0006h
_DataAreaAddr	EQU	0006h
		CALL	ClearAddress
		CALL	IncAddress		; skip signature word
		CALL	IncAddress
		MOVLW	LOW _DataAreaAddr
		CALL	WriteRAM_Data
		CALL	IncAddress
		MOVLW	HIGH _DataAreaAddr
		CALL	WriteRAM_Data
		RETURN

;--------------------------------------------------------------------
SetSignature:
		CALL	ClearAddress
		MOVLW	55h
		CALL	WriteRAM_Data
		CALL	IncAddress
		MOVLW	0AAh
		CALL	WriteRAM_Data
		RETURN

;--------------------------------------------------------------------
TestRAM:
		CALL	ClearAddress
TestDataCycle:
		CALL	TestRAM_Data
		CALL	IncAddress

		MOVF	AddressH,w
		SUBLW	07Fh
		BTFSS	STATUS,Z
		GOTO	TestData1
		MOVF	AddressL,w
		SUBLW	0FFh
		BTFSS	STATUS,Z
		GOTO	TestData1
		MOVF	AddressL,w
		SUBLW	0FFh
		BTFSS	STATUS,Z
		GOTO	ClearData1
; end address reached (32KBytes)
		GOTO	TestDataRet
TestData1:
		GOTO	TestDataCycle
TestDataRet:
		RETURN

;--------------------------------------------------------------------
SetInitialSendAddress:
; Set Initial Send Data Address to Data Area Addr
		MOVLW	HIGH _SendPointerAddress
		MOVWF	AddressH
		MOVLW	LOW _SendPointerAddress
		MOVWF	AddressL
		CALL	UpdateAddress
		MOVLW	LOW _DataAreaAddr
		CALL	WriteRAM_Data
		CALL	IncAddress
		MOVLW	HIGH _DataAreaAddr
		CALL	WriteRAM_Data
		RETURN

;--------------------------------------------------------------------
GetCurrentSendAddress:
; Get current address from ext. memory
		MOVLW	HIGH _SendPointerAddress
		MOVWF	AddressH
		MOVLW	LOW _SendPointerAddress
		MOVWF	AddressL
		CALL	UpdateAddress
		CALL	ReadRAM_Data
		MOVWF	SendIR_AddressL
		CALL	IncAddress
		CALL	ReadRAM_Data
		MOVWF	SendIR_AddressH
		RETURN

;--------------------------------------------------------------------
UpdateExtSendIR_Address:
; Update SendIR_Address Counter in the external RAM
_SendPointerAddress	EQU	0004h	; 'send pointer' address in ext. RAM
; update address
		MOVLW	HIGH _SendPointerAddress
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe		
		BCF	PORTA,_AddrStrobe		
		MOVLW	LOW _SendPointerAddress
		MOVWF	PORTB
; write Pointer (L) to ext RAM
		MOVF	SendIR_AddressL,w
		ANDLW	0fh
		MOVWF	PORTA
		SWAPF	SendIR_AddressL,w
		ANDLW	0fh
		MOVWF	PORTD
		BCF	PORTC,_WE	; write pulse
		BSF	PORTC,_WE
; update address
		MOVLW	HIGH (_SendPointerAddress+1)
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe		
		BCF	PORTA,_AddrStrobe		
		MOVLW	LOW (_SendPointerAddress+1)
		MOVWF	PORTB
; write Pointer (L) to ext RAM
		MOVF	SendIR_AddressH,w
		ANDLW	0fh
		MOVWF	PORTA
		SWAPF	SendIR_AddressH,w
		ANDLW	0fh
		MOVWF	PORTD
		BCF	PORTC,_WE	; write pulse
		BSF	PORTC,_WE

		RETURN

;--------------------------------------------------------------------
ExitFromTerminal:
		BSF	Flag,_Exit
		RETURN
;--------------------------------------------------------------------
InitSerial:
; Configures RC7/RX/DT and RC6/TX/CK pins as serial port pins
		BSF	RCSTA,SPEN
; select bank #1
		BSF	STATUS,RP0
		MOVLW	_SPBRG_Value
		MOVWF	SPBRG
#if PARITY_MODE==NONE
		BCF	TXSTA,TX9	; set 8 bit operations
#else
		BSF	TXSTA,TX9	; set 9 bit operations
#endif
		BCF	TXSTA,SYNC	; set USART async mode
		BCF	TXSTA,BRGH	; low speed mode
; select bank #0
		BCF	STATUS,RP0
#if PARITY_MODE==NONE
		MOVLW	(1<<SPEN)	; enable serial (8-bit operations)
#else
		MOVLW	(1<<SPEN)|(1<<RX9)	; enable serial (9-bit operations)
#endif
		MOVLW	RCSTA
		BSF	RCSTA,CREN	; enable continuous serial receive
;;		BCF	RCSTA,ADDEN	; disable address detection
; select bank #1
		BSF	STATUS,RP0
		BSF	TXSTA,TXEN
; select bank #0
		BCF	STATUS,RP0
		RETURN
		
;--------------------------------------------------------------------
; Serial data format:
;  01234567
; 0xxxxxxxx1
; 0-Start bit (log 0=+12V)
; 1-Stop bit (log 1=-12V)
;--------------------------------------------------------------------
SW_SendChar:
		MOVWF	TempChar	; remember value
; assume that TX is 1 initially

; Send 'Start' bit
		ANDLW	0x00
		CALL	TX_Out

		MOVLW	0x01
		ANDWF	TempChar,w
		CALL	TX_Out
		MOVLW	0x02
		ANDWF	TempChar,w
		CALL	TX_Out
		MOVLW	0x04
		ANDWF	TempChar,w
		CALL	TX_Out
		MOVLW	0x08
		ANDWF	TempChar,w
		CALL	TX_Out
		MOVLW	0x10
		ANDWF	TempChar,w
		CALL	TX_Out
		MOVLW	0x20
		ANDWF	TempChar,w
		CALL	TX_Out
		MOVLW	0x40
		ANDWF	TempChar,w
		CALL	TX_Out
		MOVLW	0x80
		ANDWF	TempChar,w
		CALL	TX_Out

; Send 'Stop' bit
		CLRW
		ADDLW	0x01
		CALL	TX_Out

; set TX back to 1
		RETURN

;--------------------------------------------------------------------
TX_Out:
		BTFSS	STATUS,Z
		GOTO	TX_OUT01
		NOP
		BCF	PORTC,_SW_TX
		GOTO	RS232_Delay2
TX_OUT01:		
		BSF	PORTC,_SW_TX
		GOTO	RS232_Delay2
RS232_Delay2:
		CALL	RS232_Delay
; delay half pariod of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==9216000
#else
	Error "Different Clock"
#endif
RS232_Delay:
; half period == 120 commands (including CALL)
		MOVLW	.11
		MOVWF	temp
RS232_Delay01:
		GOTO	$+1	; 2
		GOTO	$+1	; 2
		GOTO	$+1	; 2
		NOP		; 1
		DECFSZ	temp,f	; 3
		GOTO	RS232_Delay01	;
		NOP		;
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		RETURN

;--------------------------------------------------------------------
; send char to serial port
SendChar:
;		MOVF	TxData,w
		MOVWF	TXREG
; calculate parity bit
#if PARITY_MODE==ODD
CheckPhoneParityBit:
		BCF	TXSTA,TX9D
		MOVWF	temp
		SWAPF	temp,w
		XORWF	temp,f

		MOVF	temp,w
		RRF	temp,f
		RRF	temp,f
		XORWF	temp,f

		MOVF	temp,w
		RRF	temp,f
		XORWF	temp,f
		BTFSC	temp,0
		BSF	TXSTA,TX9D	; set parity bit
#else
#if PARITY_MODE==NONE
#endif
#endif
; check if transmission completed

		BSF	STATUS,RP0
SendChar1:
		BTFSS	TXSTA,TRMT
		GOTO	SendChar1
		BCF	STATUS,RP0

		RETURN

;--------------------------------------------------------------------
; get character from serial port
GetChar:
; check 'RX complete' flag
WaitForChar:
		BTFSS	PIR1,RCIF
		GOTO	WaitForChar
		MOVF	RCSTA,w

		MOVF	RCREG,w		; read RX register
		RETURN

;--------------------------------------------------------------------
ClearAddress:
		CLRF	AddressH
		CLRF	AddressL
		GOTO	UpdateAddress

;--------------------------------------------------------------------
UpdateAddress:
		MOVF	AddressH,w
		MOVWF	PORTB
		BCF	PORTA,_AddrStrobe		
		BSF	PORTA,_AddrStrobe		
		BCF	PORTA,_AddrStrobe		
		MOVF	AddressL,w
		MOVWF	PORTB
		RETURN

;--------------------------------------------------------------------
IncAddress:
		INCFSZ	AddressL,f
		GOTO	IncAddressRet
;
		INCF	AddressH,f
		BTFSS	AddressH,7
		GOTO	IncAddressRet
; Address overflow
		MOVLW	07fh
		MOVWF	AddressH
		MOVLW	0ffh
		MOVWF	AddressL
IncAddressRet:
		GOTO	UpdateAddress

;--------------------------------------------------------------------
ReadRAM_Data:
; redirect ports RA0..RA3 and RD0..RD3 for input
		BSF	STATUS,RP0	; select bank #1
		MOVLW	_Init_A2
		MOVWF	TRISA
		MOVLW	_Init_D2
		MOVWF	TRISD
		BCF	STATUS,RP0	; select bank #0

		BSF	PORTC,_CE	; enable chip
		BCF	PORTC,_OE	; output enable
		BSF	PORTC,_WE	; disable write
		GOTO	$+1
; read RAM data
		SWAPF	PORTD,w
		ANDLW	0f0h
		MOVWF	RAM_Data
		MOVF	PORTA,w
		ANDLW	0fh
		IORWF	RAM_Data,f
; redirect ports back to output
		BSF	STATUS,RP0	; select bank #1
		MOVLW	_Init_A
		MOVWF	TRISA
		MOVLW	_Init_D
		MOVWF	TRISD
		BCF	STATUS,RP0	; select bank #0

		MOVF	RAM_Data,w
		RETURN

;--------------------------------------------------------------------
WriteRAM_Data:
		MOVWF	RAM_Data
		ANDLW	0fh
		MOVWF	PORTA
		SWAPF	RAM_Data,w
		ANDLW	0fh
		MOVWF	PORTD
		BCF	PORTC,_WE	; write pulse
		BSF	PORTC,_WE
		RETURN

;--------------------------------------------------------------------
TestRAM_Data:
; redirect ports RA0..RA3 and RD0..RD3 for input
		BSF	STATUS,RP0	; select bank #1
		MOVLW	_Init_A2
		MOVWF	TRISA
		MOVLW	_Init_D2
		MOVWF	TRISD
		BCF	STATUS,RP0	; select bank #0

		BSF	PORTC,_CE	; enable chip
		BCF	PORTC,_OE	; output enable
		BSF	PORTC,_WE	; disable write
; read RAM data
		SWAPF	PORTD,w
		ANDLW	0f0h
		MOVWF	KeepData
		MOVF	PORTA,w
		ANDLW	0fh
		IORWF	KeepData,f

; redirect ports back to output
		BSF	STATUS,RP0	; select bank #1
		MOVLW	_Init_A
		MOVWF	TRISA
		MOVLW	_Init_D
		MOVWF	TRISD
		BCF	STATUS,RP0	; select bank #0

; write test value
	MOVF	AddressL,w
		MOVWF	RAM_Data
		ANDLW	0fh
		MOVWF	PORTA
		SWAPF	RAM_Data,w
		ANDLW	0fh
		MOVWF	PORTD
		BCF	PORTC,_WE	; write pulse
		BSF	PORTC,_WE

; redirect ports RA0..RA3 and RD0..RD3 for input
		BSF	STATUS,RP0	; select bank #1
		MOVLW	_Init_A2
		MOVWF	TRISA
		MOVLW	_Init_D2
		MOVWF	TRISD
		BCF	STATUS,RP0	; select bank #0

		BSF	PORTC,_CE	; enable chip
		BCF	PORTC,_OE	; output enable
		BSF	PORTC,_WE	; disable write
; read RAM data
		SWAPF	PORTD,w
		ANDLW	0f0h
		MOVWF	TestData
		MOVF	PORTA,w
		ANDLW	0fh
		IORWF	TestData,f

; check data
		MOVF	TestData,w
		SUBWF	RAM_Data,w
		BTFSS	STATUS,Z
		GOTO	RAM_TestError
; redirect ports back to output
		BSF	STATUS,RP0	; select bank #1
		MOVLW	_Init_A
		MOVWF	TRISA
		MOVLW	_Init_D
		MOVWF	TRISD
		BCF	STATUS,RP0	; select bank #0
; write original value to back to RAM
		MOVF	KeepData,w
		ANDLW	0fh
		MOVWF	PORTA
		SWAPF	KeepData,w
		ANDLW	0fh
		MOVWF	PORTD
		BCF	PORTC,_WE	; write pulse
		BSF	PORTC,_WE
		RETURN

;--------------------------------------------------------------------
RAM_TestError:
		CALL	RedLEDon
		GOTO	RAM_TestError

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
		MOVWF	HexValue
		SWAPF	HexValue,w
		ANDLW	0Fh
		SUBLW	.10-1
		BTFSC	STATUS,C
		GOTO	Number
;Letter (A..F)
		XORLW	0FFh
		ADDLW	'A'
		GOTO	Number1
Number:
		ADDLW	0F6h	; =-10
		XORLW	0FFh
		ADDLW	'0'
Number1:
		CALL	SendChar
LowerBits:
		MOVF	HexValue,w
		ANDLW	0Fh
		SUBLW	.10-1
		BTFSC	STATUS,C
		GOTO	NumberL
;Letter (A..F)
		XORLW	0FFh
		ADDLW	'A'
		GOTO	NumberL1
NumberL:
		ADDLW	0F6h	; =-10
		XORLW	0FFh
		ADDLW	'0'
NumberL1:
		CALL	SendChar
LowerBitsL:
		RETURN

;--------------------------------------------------------------------
ButtonCheck:
		MOVLW	0
		BTFSS	PORTC,_Button
		ADDLW	.1
; Acc=1 if button pressed (low logic level on the port)
		RETURN

;--------------------------------------------------------------------
RedLEDon:
		BSF	RAMportC,_RedLED
		GOTO	UpdatePortC

;--------------------------------------------------------------------
RedLEDoff:
		BCF	RAMportC,_RedLED
		GOTO	UpdatePortC

;--------------------------------------------------------------------
;----------- Update PORTA based on memory mirror cell ---------------
UpdatePortA:
		MOVWF	temp
		MOVF	RAMportA,w
		MOVWF	PORTA
		MOVF	temp,w
		RETURN

;--------------------------------------------------------------------
;----------- Update PORTB based on memory mirror cell ---------------
UpdatePortB:
		MOVWF	temp
		MOVF	RAMportB,w
		MOVWF	PORTB
		MOVF	temp,w
		RETURN

;--------------------------------------------------------------------
;----------- Update PortC based on memory mirror cell ---------------
UpdatePortC:
		MOVWF	temp
		MOVF	RAMportC,w
		MOVWF	PORTC
		MOVF	temp,w
		RETURN

;--------------------------------------------------------------------
;----------- Update PortC based on memory mirror cell ---------------
UpdatePortD:
		MOVWF	temp
		MOVF	RAMportD,w
		MOVWF	PORTD
		MOVF	temp,w
		RETURN

;--------------------------------------------------------------------
PowerOnInit:
		BSF	STATUS,RP0	; select bank 1
; configure AN0..AN7 for digital operation
		MOVLW	B'10000110'
		MOVWF	ADCON1

		MOVLW	_Init_A
		MOVWF	TRISA
		MOVLW	_Init_B
		MOVWF	TRISB
		MOVLW	_Init_C
		MOVWF	TRISC
		MOVLW	_Init_D
		MOVWF	TRISD
		BCF	STATUS,RP0	; select bank 0

		RETURN


	END
