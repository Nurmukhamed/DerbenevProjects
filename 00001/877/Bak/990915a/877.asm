; Date: 15-Sep-1999 Rev. A
;------------------- Project 'PIC 16F877 test' -------
;
; F=4MHz
; 1 command=1 mks or 2.0 mks
#define _SPBRG_Value	.25	; for 9615 baud rate @ 4MHz OSC

#include <16F877.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _XT_OSC & _WRT_ENABLE_ON & _LVP_OFF & _DEBUG_OFF & _CPD_OFF
		TITLE	"Project 'Panasonic PBX protocol analyzer'"
		LIST P=16F877

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
;		INCLUDE "Const.asm"

CR		EQU	0dh
LF		EQU	0Ah

TRUE	equ	1
FALSE	equ	0
#define DEBUG	FALSE

		ORG	0000h

		clrf    PCLATH            ; ensure page bits are cleared
		GOTO	Start		; 0000
;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit
		CALL	ClearAddress	; debug only
		CALL	InitSerial

		CALL	ButtonCheck
		ANDLW	1
		BTFSC	STATUS,Z
		GOTO	NotPressed
; pressed
		CALL	MainMenu
Start1:
		CALL	ButtonCheck
		ANDLW	1
		BTFSC	STATUS,Z
		GOTO	NotPressed
; pressed
		CALL	RedLEDon
		GOTO	Start2
NotPressed:
		CALL	RedLEDoff
Start2:
		CALL	IncAddress
		MOVLW	'#'
		CALL	SendChar
		MOVLW	'0'
		CALL	SendChar
		MOVLW	'1'
		CALL	SendChar
		MOVLW	'2'
		CALL	SendChar
		MOVLW	'3'
		CALL	SendChar
		MOVLW	'4'
		CALL	SendChar
		
		GOTO	Start1

;--------------------------------------------------------------------
MainMenu:
; show main menu on a terminal

		MOVLW	LOW MainMessage
		MOVWF	MessageAddrL
		MOVLW	HIGH MainMessage
		MOVWF	MessageAddrH
		CALL	DisplayMessage
Conf1:
		CALL	GetChar
		CALL	SendChar
		GOTO	Conf1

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

		RETLW	'M'
		RETLW	'a'
		RETLW	'i'
		RETLW	'n'
		RETLW	' '
		RETLW	'M'
		RETLW	'e'
		RETLW	'n'
		RETLW	'u'
		RETLW	':'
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
		RETLW	'r'
		RETLW	'r'
		RETLW	CR
		RETLW	LF

		RETLW	0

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
		INCFSZ	AddressH,f
		GOTO	IncAddressRet
; Address overflow
;		MOVLW	0FFh
;		MOVWF	AddressL
;		MOVWF	AddressL
IncAddressRet:
		GOTO	UpdateAddress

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
