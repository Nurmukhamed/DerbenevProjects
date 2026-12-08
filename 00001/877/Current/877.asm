; Date: 08-Oct-1999 Rev. A
;------------------- Project 'IR GRABBER AND SENDER' -------
; Status: COMPLETED (Successfully)
; F=4MHz 
; 1 command=1 mks or 2.0 mks
#define _SPBRG_Value	.25	; for 2404 baud rate @ 4MHz OSC (low speed mode)

#include <p16F877.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _XT_OSC & _WRT_ENABLE_ON & _LVP_OFF & _DEBUG_OFF & _CPD_OFF
		TITLE	"Project 'IR GRABBER AND SENDER'"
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

_SendDataToPC		EQU	'1'
_ShowStatus		EQU	'2'
_ResetPointer		EQU	'3'
_ClearRAM		EQU	'4'
_TestRAM		EQU	'5'
_SendIR			EQU	'6'
_ExitFromTerminal	EQU	'7'

Selection:
		MOVWF	Select
		SUBLW	_SendDataToPC
		BTFSC	STATUS,Z
		GOTO	SendDataToPC

		MOVF	Select,w
		SUBLW	_ShowStatus
		BTFSC	STATUS,Z
		GOTO	ShowStatus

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
		SUBLW	_SendIR
		BTFSC	STATUS,Z
		GOTO	SendIR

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
		RETLW	'('
		RETLW	'v'
		RETLW	'.'
		RETLW	'9'
		RETLW	'9'
		RETLW	'0'
		RETLW	'9'
		RETLW	'1'
		RETLW	'8'
		RETLW	')'
		RETLW	'-'
		RETLW	'-'
		RETLW	'-'
		RETLW	'-'
		RETLW	CR
		RETLW	LF
;
		RETLW	'1'
		RETLW	' '
		RETLW	'-'
		RETLW	' '
		RETLW	'S'
		RETLW	'e'
		RETLW	'n'
		RETLW	'd'
		RETLW	' '
		RETLW	'D'
		RETLW	'a'
		RETLW	't'
		RETLW	'a'
		RETLW	' '
		RETLW	't'
		RETLW	'o'
		RETLW	' '
		RETLW	'P'
		RETLW	'C'
		RETLW	CR
		RETLW	LF
;
		RETLW	'2'
		RETLW	' '
		RETLW	'-'
		RETLW	' '
		RETLW	'S'
		RETLW	'h'
		RETLW	'o'
		RETLW	'w'
		RETLW	' '
		RETLW	'S'
		RETLW	't'
		RETLW	'a'
		RETLW	't'
		RETLW	'u'
		RETLW	's'
		RETLW	CR
		RETLW	LF
;
		RETLW	'3'
		RETLW	' '
		RETLW	'-'
		RETLW	' '
		RETLW	'R'
		RETLW	'e'
		RETLW	's'
		RETLW	'e'
		RETLW	't'
		RETLW	' '
		RETLW	'P'
		RETLW	'o'
		RETLW	'i'
		RETLW	'n'
		RETLW	't'
		RETLW	'e'
		RETLW	'r'
		RETLW	CR
		RETLW	LF
;
		RETLW	'4'
		RETLW	' '
		RETLW	'-'
		RETLW	' '
		RETLW	'C'
		RETLW	'l'
		RETLW	'e'
		RETLW	'a'
		RETLW	'r'
		RETLW	' '
		RETLW	'R'
		RETLW	'A'
		RETLW	'M'
		RETLW	' '
		RETLW	'('
		RETLW	'D'
		RETLW	'e'
		RETLW	's'
		RETLW	't'
		RETLW	'r'
		RETLW	'u'
		RETLW	'c'
		RETLW	't'
		RETLW	'i'
		RETLW	'v'
		RETLW	'e'
		RETLW	')'
		RETLW	CR
		RETLW	LF
;
		RETLW	'5'
		RETLW	' '
		RETLW	'-'
		RETLW	' '
		RETLW	'T'
		RETLW	'e'
		RETLW	's'
		RETLW	't'
		RETLW	' '
		RETLW	'R'
		RETLW	'A'
		RETLW	'M'
		RETLW	' '
		RETLW	'('
		RETLW	'n'
		RETLW	'o'
		RETLW	'n'
		RETLW	'-'
		RETLW	'd'
		RETLW	'e'
		RETLW	's'
		RETLW	't'
		RETLW	'r'
		RETLW	'u'
		RETLW	'c'
		RETLW	't'
		RETLW	'i'
		RETLW	'v'
		RETLW	'e'
		RETLW	')'
		RETLW	CR
		RETLW	LF
;
		RETLW	'6'
		RETLW	' '
		RETLW	'-'
		RETLW	' '
		RETLW	'S'
		RETLW	'e'
		RETLW	'n'
		RETLW	'd'
		RETLW	' '
		RETLW	'I'
		RETLW	'R'
		RETLW	' '
		RETLW	'd'
		RETLW	'a'
		RETLW	't'
		RETLW	'a'
		RETLW	CR
		RETLW	LF
;
		RETLW	'7'
		RETLW	' '
		RETLW	'-'
		RETLW	' '
		RETLW	'E'
		RETLW	'x'
		RETLW	'i'
		RETLW	't'
		RETLW	' '
		RETLW	'f'
		RETLW	'r'
		RETLW	'o'
		RETLW	'm'
		RETLW	' '
		RETLW	't'
		RETLW	'e'
		RETLW	'r'
		RETLW	'm'
		RETLW	'i'
		RETLW	'n'
		RETLW	'a'
		RETLW	'l'
		RETLW	CR
		RETLW	LF

		RETLW	0

;--------------------------------------------------------------------
StatusMessage:
		RETLW	CR
		RETLW	LF
		RETLW	'S'
		RETLW	't'
		RETLW	'a'
		RETLW	't'
		RETLW	'u'
		RETLW	's'
		RETLW	':'
		RETLW	CR
		RETLW	LF
		RETLW	'P'
		RETLW	'o'
		RETLW	'i'
		RETLW	'n'
		RETLW	't'
		RETLW	'e'
		RETLW	'r'
		RETLW	':'
		RETLW	' '

		RETLW	0

;--------------------------------------------------------------------
SendDataToPC_Message:
		RETLW	'S'
		RETLW	'e'
		RETLW	'n'
		RETLW	'd'
		RETLW	' '
		RETLW	'r'
		RETLW	'a'
		RETLW	'w'
		RETLW	' '
		RETLW	'd'
		RETLW	'a'
		RETLW	't'
		RETLW	'a'
		RETLW	'.'
		RETLW	' '
		RETLW	'P'
		RETLW	'r'
		RETLW	'e'
		RETLW	's'
		RETLW	's'
		RETLW	' '
		RETLW	'E'
		RETLW	'S'
		RETLW	'C'
		RETLW	' '
		RETLW	't'
		RETLW	'o'
		RETLW	' '
		RETLW	'c'
		RETLW	'a'
		RETLW	'n'
		RETLW	'c'
		RETLW	'e'
		RETLW	'l'
		RETLW	' '
		RETLW	'o'
		RETLW	'r'
		RETLW	CR
		RETLW	LF
		RETLW	'a'
		RETLW	'n'
		RETLW	'y'
		RETLW	' '
		RETLW	'o'
		RETLW	't'
		RETLW	'h'
		RETLW	'e'
		RETLW	'r'
		RETLW	' '
		RETLW	'k'
		RETLW	'e'
		RETLW	'y'
		RETLW	' '
		RETLW	't'
		RETLW	'o'
		RETLW	' '
		RETLW	'c'
		RETLW	'o'
		RETLW	'n'
		RETLW	't'
		RETLW	'i'
		RETLW	'n'
		RETLW	'u'
		RETLW	'e'
		RETLW	'.'
		RETLW	'.'
		RETLW	'.'
		RETLW	CR
		RETLW	LF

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
SendIR_Message:
		RETLW	CR
		RETLW	LF
		RETLW	'S'
		RETLW	'e'
		RETLW	'n'
		RETLW	'd'
		RETLW	' '
		RETLW	'I'
		RETLW	'R'
		RETLW	' '
		RETLW	'd'
		RETLW	'a'
		RETLW	't'
		RETLW	'a'
		RETLW	CR
		RETLW	LF

		RETLW	0

;--------------------------------------------------------------------
SendIR_Message1:
		RETLW	CR
		RETLW	LF
		RETLW	'<'
		RETLW	's'
		RETLW	'p'
		RETLW	'a'
		RETLW	'c'
		RETLW	'e'
		RETLW	'>'
		RETLW	' '
		RETLW	'-'
		RETLW	'n'
		RETLW	'e'
		RETLW	'x'
		RETLW	't'
		RETLW	' '
		RETLW	'E'
		RETLW	'S'
		RETLW	'C'
		RETLW	' '
		RETLW	'-'
		RETLW	' '
		RETLW	'e'
		RETLW	'x'
		RETLW	'i'
		RETLW	't'
		RETLW	CR
		RETLW	LF

		RETLW	0

;--------------------------------------------------------------------
ExitMessage:
		RETLW	CR
		RETLW	LF
		RETLW	'R'
		RETLW	'e'
		RETLW	'a'
		RETLW	'd'
		RETLW	'y'
		RETLW	' '
		RETLW	't'
		RETLW	'o'
		RETLW	' '
		RETLW	'p'
		RETLW	'r'
		RETLW	'o'
		RETLW	'c'
		RETLW	'e'
		RETLW	's'
		RETLW	's'
		RETLW	CR
		RETLW	LF

		RETLW	0

;--------------------------------------------------------------------
SendDataToPC:
		MOVLW	LOW SendDataToPC_Message
		MOVWF	MessageAddrL
		MOVLW	HIGH SendDataToPC_Message
		MOVWF	MessageAddrH
		CALL	DisplayMessage
		CALL	GetChar
		SUBLW	ESC
		BTFSC	STATUS,Z
		GOTO	SendDataToPC_Ret
; Send Data
		CALL	ClearAddress
SendDataCycle:
		CALL	ReadRAM_Data
		CALL	SendChar

		MOVF	AddressH,w
		SUBLW	07Fh
		BTFSS	STATUS,Z
		GOTO	SendDataToPC1
		MOVF	AddressL,w
		SUBLW	0FFh
		BTFSS	STATUS,Z
		GOTO	SendDataToPC1
; end address reached (32KBytes)
		GOTO	SendDataToPC_Ret
SendDataToPC1:
		CALL	IncAddress
		GOTO	SendDataCycle
SendDataToPC_Ret:
; press a key to go to main menu
		CALL	GetChar
		RETURN

;--------------------------------------------------------------------
ShowStatus:
		MOVLW	LOW StatusMessage
		MOVWF	MessageAddrL
		MOVLW	HIGH StatusMessage
		MOVWF	MessageAddrH
		CALL	DisplayMessage
; Display Hex value of Pointer
		CALL	GetCurrentAddress
		MOVF	IR_AddressH,w
		CALL	DisplayHexValue
		MOVF	IR_AddressL,w
		CALL	DisplayHexValue

		RETURN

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
SendIR:
; Display Send IR data
		MOVLW	LOW SendIR_Message
		MOVWF	MessageAddrL
		MOVLW	HIGH SendIR_Message
		MOVWF	MessageAddrH
		CALL	DisplayMessage
		GOTO	SendNextIR
SendIR0:
;;		CALL	SetInitialSendAddress
#if IR_SEND_DEBUG
		CALL	SendCurrentIR_Data
		CALL	Delay
		CALL	Delay
		GOTO	SendIR0
#endif

SendNextIR:
; Display Send next IR data
		MOVLW	LOW SendIR_Message1
		MOVWF	MessageAddrL
		MOVLW	HIGH SendIR_Message1
		MOVWF	MessageAddrH
		CALL	DisplayMessage

		CALL	GetChar
		MOVWF	temp
		MOVF	temp,w
		SUBLW	'1'
		BTFSS	STATUS,Z
		GOTO	$+3		; skip next instr
		CALL	SendManualIR_Data001
		GOTO	SendNextIR

		MOVF	temp,w
		SUBLW	'2'
		BTFSS	STATUS,Z
		GOTO	$+3		; skip next instr
		CALL	SendManualIR_Data002
		GOTO	SendNextIR

		MOVF	temp,w
		SUBLW	'3'
		BTFSS	STATUS,Z
		GOTO	$+3		; skip next instr
		CALL	SendManualIR_Data003
		GOTO	SendNextIR

		MOVF	temp,w
		SUBLW	'4'
		BTFSS	STATUS,Z
		GOTO	$+3		; skip next instr
		CALL	SendManualIR_Data004
		GOTO	SendNextIR

		MOVF	temp,w
		SUBLW	'5'
		BTFSS	STATUS,Z
		GOTO	$+3		; skip next instr
		CALL	SendManualIR_Data005
		GOTO	SendNextIR

		GOTO	SendNextIR
SendIR_Ret:
		RETURN

;--------------------------------------------------------------------
SendCurrentIR_Data:
		CALL	GetCurrentSendAddress
SendCurrentIR_Data1:
; turn off the IR LED
		BCF	PORTC,_IR_Out
; Get current IR data
; IR_LengthCounterL
; update address
		MOVF	SendIR_AddressH,w
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe		
		BCF	PORTA,_AddrStrobe		
		MOVF	SendIR_AddressL,w
		MOVWF	PORTB
; Read IR_LengthCounterL from ext RAM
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
		MOVWF	IR_LengthCounterL
		MOVF	PORTA,w
		ANDLW	0fh
		IORWF	IR_LengthCounterL,f

; Increment IR_Address
		INCFSZ	SendIR_AddressL,f
		GOTO	$+2			; skip next command
		INCF	SendIR_AddressH,f
; update address
		MOVF	SendIR_AddressH,w
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe		
		BCF	PORTA,_AddrStrobe		
		MOVF	SendIR_AddressL,w
		MOVWF	PORTB
; read RAM data
		SWAPF	PORTD,w
		ANDLW	0f0h
		MOVWF	IR_LengthCounterH
		MOVF	PORTA,w
		ANDLW	0fh
		IORWF	IR_LengthCounterH,f
; Increment IR_Address
		INCFSZ	SendIR_AddressL,f
		GOTO	$+2			; skip next command
		INCF	SendIR_AddressH,f
; redirect ports back to output
		BSF	STATUS,RP0	; select bank #1
		MOVLW	_Init_A
		MOVWF	TRISA
		MOVLW	_Init_D
		MOVWF	TRISD
		BCF	STATUS,RP0	; select bank #0

		CALL	UpdateExtSendIR_Address
SendIR_Cycle:
; Check if hit empty area
		MOVF	IR_LengthCounterL,w
		IORWF	IR_LengthCounterH,w
		BTFSS	STATUS,Z
		GOTO	NotEOF
; Reset to the beginning
		CALL	SetInitialSendAddress
		GOTO	SendCurrentIR_Ret1
NotEOF:
; check if EOL
		MOVF	IR_LengthCounterL,w
		SUBLW	0FFh
		BTFSS	STATUS,Z
		GOTO	NotEOL
		MOVF	IR_LengthCounterH,w
		SUBLW	0FFh
		BTFSS	STATUS,Z
		GOTO	NotEOL
; EOF
; finish current series
		GOTO	SendCurrentIR_Ret
NotEOL:
; check bit 7 as a sign of high (inactive) level of pulse
		BCF	Flag,_IR_LED_on
		BTFSS	IR_LengthCounterH,7
		BSF	Flag,_IR_LED_on
; reset this bit to use this value as a counter
		BCF	IR_LengthCounterH,7

; compensate time of address retrieval
;;		BTFSS	Flag,_IR_LED_on
;;		GOTO	SkipAdd
; Add 2*2 to IR_LengthCounter
;;		MOVLW	D'4'
;;		ADDWF	IR_LengthCounterL,f
;;		BTFSC	STATUS,C
;;		INCF	IR_LengthCounterH,f	; if carry
;;SkipAdd:

SendIR_CycleA:
; check if IR LED needs to be turned on
		BTFSC	Flag,_IR_LED_on
		BSF	PORTC,_IR_Out
SendIR_Cycle1:
; if counter is zero then finished
		MOVF	IR_LengthCounterL,w
		IORWF	IR_LengthCounterH,w
		BTFSC	STATUS,Z
		GOTO	SendCurrentIR_Data1	; finished
; counter is not zero, decrement it
		MOVLW	D'1'
		SUBWF	IR_LengthCounterL,f
		BTFSC	STATUS,C
		GOTO	$+2
		DECF	IR_LengthCounterH,f	; decrement high byte

		GOTO	$+1
		NOP
		GOTO	SendIR_Cycle2a
SendIR_Cycle2:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		NOP
		GOTO	SendIR_Cycle2a
SendIR_Cycle2a:
; turn off the IR LED
		BCF	PORTC,_IR_Out
; Delay 15mks
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		NOP
		GOTO	SendIR_CycleA
SendCurrentIR_Ret:		
		CALL	UpdateExtSendIR_Address
SendCurrentIR_Ret1:
		RETURN

;--------------------------------------------------------------------
IR_Data_A_001	EQU	0042h
IR_Data_A_002	EQU	802Ch
IR_Data_A_003	EQU	00A4h
IR_Data_A_004	EQU	8595h
IR_Data_A_005	EQU	003Bh
IR_Data_A_006	EQU	802Fh
IR_Data_A_007	EQU	00A4h

IR_Data_B_001	EQU	000fh

IR_Data_C_001	EQU	0042h
IR_Data_C_002	EQU	802Fh
IR_Data_C_003	EQU	00DFh
IR_Data_C_004	EQU	8033h
IR_Data_C_005	EQU	003Ah
IR_Data_C_006	EQU	8563h
IR_Data_C_007	EQU	003Ah
IR_Data_C_008	EQU	8032h
IR_Data_C_009	EQU	00DFh
IR_Data_C_010	EQU	8033h
IR_Data_C_011	EQU	003Ah
IR_Data_C_012	EQU	9031h
IR_Data_C_013	EQU	003Bh
IR_Data_C_014	EQU	8032h
IR_Data_C_015	EQU	003Ah
IR_Data_C_016	EQU	8032h
IR_Data_C_017	EQU	00E0h
IR_Data_C_018	EQU	8562h
IR_Data_C_019	EQU	003Ah
IR_Data_C_020	EQU	8033h
IR_Data_C_021	EQU	003Ah
IR_Data_C_022	EQU	8032h
IR_Data_C_023	EQU	00DFh

IR_Data_D_001	EQU	009Fh
IR_Data_D_002	EQU	8090h
IR_Data_D_003	EQU	0018h
IR_Data_D_004	EQU	800Ch
IR_Data_D_005	EQU	0017h
IR_Data_D_006	EQU	8032h
IR_Data_D_007	EQU	0019h
IR_Data_D_008	EQU	8030h
IR_Data_D_009	EQU	0017h
IR_Data_D_010	EQU	8033h
IR_Data_D_011	EQU	0016h
IR_Data_D_012	EQU	800Dh
IR_Data_D_013	EQU	0017h
IR_Data_D_014	EQU	800Dh
IR_Data_D_015	EQU	0017h
IR_Data_D_016	EQU	800Dh
IR_Data_D_017	EQU	0016h
IR_Data_D_018	EQU	800Dh
IR_Data_D_019	EQU	0017h
IR_Data_D_020	EQU	800Dh
IR_Data_D_021	EQU	0016h
IR_Data_D_022	EQU	8033h
IR_Data_D_023	EQU	0017h
IR_Data_D_024	EQU	8033h
IR_Data_D_025	EQU	0016h
IR_Data_D_026	EQU	8033h
IR_Data_D_027	EQU	0016h
IR_Data_D_028	EQU	800Eh
IR_Data_D_029	EQU	0016h
IR_Data_D_030	EQU	800Eh
IR_Data_D_031	EQU	0015h
IR_Data_D_032	EQU	800Eh
IR_Data_D_033	EQU	0016h
IR_Data_D_034	EQU	800Eh
IR_Data_D_035	EQU	0016h
IR_Data_D_036	EQU	800Dh
IR_Data_D_037	EQU	0016h
IR_Data_D_038	EQU	800Eh
IR_Data_D_039	EQU	0016h
IR_Data_D_040	EQU	8033h
IR_Data_D_041	EQU	0017h
IR_Data_D_042	EQU	800Dh
IR_Data_D_043	EQU	0016h
IR_Data_D_044	EQU	8034h
IR_Data_D_045	EQU	0016h
IR_Data_D_046	EQU	800Dh
IR_Data_D_047	EQU	0016h
IR_Data_D_048	EQU	800Eh
IR_Data_D_049	EQU	0015h
IR_Data_D_050	EQU	800Eh
IR_Data_D_051	EQU	0016h
IR_Data_D_052	EQU	8034h
IR_Data_D_053	EQU	0016h
IR_Data_D_054	EQU	8033h
IR_Data_D_055	EQU	0016h
IR_Data_D_056	EQU	800Eh
IR_Data_D_057	EQU	0016h
IR_Data_D_058	EQU	8033h
IR_Data_D_059	EQU	0016h
IR_Data_D_060	EQU	800Eh
IR_Data_D_061	EQU	0016h
IR_Data_D_062	EQU	8033h
IR_Data_D_063	EQU	0016h
IR_Data_D_064	EQU	800Eh	;??
IR_Data_D_065	EQU	0016h	;??
IR_Data_D_066	EQU	800Eh	;??
IR_Data_D_067	EQU	0016h	;??

IR_Data_E_000	EQU	8617h
IR_Data_E_001	EQU	009Bh
IR_Data_E_002	EQU	8090h
IR_Data_E_003	EQU	0018h
IR_Data_E_004	EQU	8032h
IR_Data_E_005	EQU	0017h
IR_Data_E_006	EQU	8C90h
IR_Data_E_007	EQU	009Bh
IR_Data_E_008	EQU	8091h
IR_Data_E_009	EQU	0018h
IR_Data_E_010	EQU	8031h
IR_Data_E_011	EQU	0018h

;--------------------------------------------------------------------
SendManualIR_Data001:
		MOVLW	HIGH IR_Data_A_001
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_A_001
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_A_002
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_A_002
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_A_003
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_A_003
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_A_004
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_A_004
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_A_005
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_A_005
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_A_006
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_A_006
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_A_007
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_A_007
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data
		RETURN

;--------------------------------------------------------------------
SendManualIR_Data002:
		MOVLW	HIGH IR_Data_B_001
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_B_001
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data
		RETURN

;--------------------------------------------------------------------
SendManualIR_Data003:
		MOVLW	HIGH IR_Data_C_001
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_001
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_002
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_002
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_003
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_003
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_004
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_004
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_005
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_005
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_006
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_006
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_007
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_007
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_008
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_008
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_009
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_009
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_010
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_010
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_011
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_011
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_012
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_012
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_013
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_013
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_014
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_014
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_015
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_015
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_016
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_016
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_017
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_017
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_018
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_018
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_019
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_019
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_020
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_020
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_021
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_021
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_022
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_022
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_C_023
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_C_023
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		RETURN

;--------------------------------------------------------------------
SendManualIR_Data004:
		MOVLW	HIGH IR_Data_D_001
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_001
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_002
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_002
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_003
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_003
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_004
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_004
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_005
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_005
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_006
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_006
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_007
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_007
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_008
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_008
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_009
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_009
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_010
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_010
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_011
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_011
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_012
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_012
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_013
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_013
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_014
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_014
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_015
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_015
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_016
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_016
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_017
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_017
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_018
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_018
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_019
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_019
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_020
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_020
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_021
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_021
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_022
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_022
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_023
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_023
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_024
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_024
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_025
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_025
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_026
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_026
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_027
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_027
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_028
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_028
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_029
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_029
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_030
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_030
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_031
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_031
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_032
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_032
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_033
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_033
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_034
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_034
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_035
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_035
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_036
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_036
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_037
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_037
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_038
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_038
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_039
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_039
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_040
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_040
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_041
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_041
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_042
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_042
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_043
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_043
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_044
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_044
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_045
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_045
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_046
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_046
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_047
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_047
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_048
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_048
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_049
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_049
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_050
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_050
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_051
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_051
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_052
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_052
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_053
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_053
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_054
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_054
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_055
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_055
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_056
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_056
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_057
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_057
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_058
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_058
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_059
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_059
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_060
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_060
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_061
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_061
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_062
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_062
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_063
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_063
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_064
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_064
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_065
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_065
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_066
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_066
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_D_067
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_D_067
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

;;		RETURN

;--------------------------------------------------------------------
SendManualIR_Data005:
		MOVLW	HIGH IR_Data_E_000
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_E_000
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_E_001
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_E_001
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_E_002
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_E_002
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_E_003
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_E_003
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_E_004
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_E_004
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_E_005
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_E_005
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_E_006
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_E_006
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_E_007
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_E_007
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_E_008
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_E_008
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_E_009
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_E_009
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_E_010
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_E_010
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		MOVLW	HIGH IR_Data_E_011
		MOVWF	IR_LengthCounterH
		MOVLW	LOW IR_Data_E_011
		MOVWF	IR_LengthCounterL
		CALL	SendManualIR_Data

		RETURN

;--------------------------------------------------------------------
; in: IR_LengthCounterL & H
SendManualIR_Data:
SendManualIR_Data1:
; turn off the IR LED
		BCF	PORTC,_IR_Out
SendManualIR_Cycle:
; Check if hit empty area
		MOVF	IR_LengthCounterL,w
		IORWF	IR_LengthCounterH,w
		BTFSS	STATUS,Z
		GOTO	ManualNotEOF
; Reset to the beginning
		GOTO	SendManualIR_Ret1
ManualNotEOF:
; check if EOL
		MOVF	IR_LengthCounterL,w
		SUBLW	0FFh
		BTFSS	STATUS,Z
		GOTO	ManualNotEOL
		MOVF	IR_LengthCounterH,w
		SUBLW	0FFh
		BTFSS	STATUS,Z
		GOTO	ManualNotEOL
; EOF
; finish current series
		GOTO	SendManualIR_Ret
ManualNotEOL:
; check bit 7 as a sign of high (inactive) level of pulse
		BCF	Flag,_IR_LED_on
		BTFSS	IR_LengthCounterH,7
		BSF	Flag,_IR_LED_on
; reset this bit to use this value as a counter
		BCF	IR_LengthCounterH,7

; compensate time of address retrieval
;$$$
SendManualIR_CycleA:
; check if IR LED needs to be turned on
		BTFSC	Flag,_IR_LED_on
		BSF	PORTC,_IR_Out
SendManualIR_Cycle1:
; if counter is zero then finished
		MOVF	IR_LengthCounterL,w
		IORWF	IR_LengthCounterH,w
		BTFSC	STATUS,Z
		GOTO	SendManualIR_Data1	; finished
; counter is not zero, decrement it
		MOVLW	D'1'
		SUBWF	IR_LengthCounterL,f
		BTFSC	STATUS,C
		GOTO	$+2
		DECF	IR_LengthCounterH,f	; decrement high byte

		GOTO	$+1
		NOP
		GOTO	SendManualIR_Cycle2a
SendManualIR_Cycle2:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		NOP
		GOTO	SendManualIR_Cycle2a
SendManualIR_Cycle2a:
; turn off the IR LED
		BCF	PORTC,_IR_Out
; Delay 15mks
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		NOP
		GOTO	SendManualIR_CycleA
SendManualIR_Ret:		
SendManualIR_Ret1:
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
; Display Exit message
		MOVLW	LOW ExitMessage
		MOVWF	MessageAddrL
		MOVLW	HIGH ExitMessage
		MOVWF	MessageAddrH
		CALL	DisplayMessage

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
		BCF	TXSTA,TX9	; set 8 bit operations
		BCF	TXSTA,SYNC	; set USART async mode
		BCF	TXSTA,BRGH	; low speed mode
; select bank #0
		BCF	STATUS,RP0
		MOVLW	1<<SPEN		; enable serial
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
; send char to serial port
SendChar:
;		MOVF	TxData,w
		MOVWF	TXREG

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
