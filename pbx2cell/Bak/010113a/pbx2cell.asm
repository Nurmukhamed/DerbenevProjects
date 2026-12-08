; Date: 13-Jan-2001 Rev. A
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
		CALL	RedLEDon
		CALL	TestRAM
#if 0
S0:
		CALL	RedLEDoff
		CALL	SW_GetCharW
		CALL	RedLEDon
		CALL	SW_SendChar
		GOTO	S0

	MOVLW	'0'
	CALL	SW_SendChar
	MOVLW	'1'
	CALL	SW_SendChar
	MOVLW	'2'
	CALL	SW_SendChar
	GOTO	S0
#endif
		CALL	InitSerial
Start1:
		CALL	RedLEDon
		CALL	MainMenu
		CALL	RedLEDoff
		GOTO	Start1

;--------------------------------------------------------------------
CriticalError:
		CALL	RedLEDon
		CALL	Delay
		CALL	RedLEDoff
		CALL	Delay
		GOTO	CriticalError
;--------------------------------------------------------------------
Delay:
		MOVLW	60h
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
MainMenu:
		BCF	Flag,_Exit

; show main menu on a terminal

		MOVLW	LOW MainMessage
		MOVWF	MessageAddrL
		MOVLW	HIGH MainMessage
		MOVWF	MessageAddrH
		CALL	DisplayMessage

		CALL	SW_GetCharW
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
		CALL	SW_SendChar
		INCF	CharCounter,f
		GOTO	DisplayMessage1
DisplayMessageRet:
		RETURN

;--------------------------------------------------------------------
; modes are:

_InitConnection		EQU	'1'
_TestRAM		EQU	'2'
_ExitFromTerminal	EQU	'3'

Selection:
		MOVWF	Select
;		MOVF	Select,w
		SUBLW	_InitConnection
		BTFSC	STATUS,Z
		GOTO	InitConnection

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
; Initialize Connection Command
InitConnection:
		RETURN

;--------------------------------------------------------------------
TestRAM:
		CALL	ClearAddress
TestDataCycle:
		MOVF	AddressL,w
		CALL	WriteRAM_Data
		CLRF	PORTA
		CLRF	PORTD
		CALL	ReadRAM_Data
		SUBWF	AddressL,w
		BTFSS	STATUS,Z
		GOTO	CriticalError	; data not the same

		CALL	IncAddress

		MOVF	AddressH,w
		SUBLW	07Fh
		BTFSS	STATUS,Z
		GOTO	TestData1
		MOVF	AddressL,w
		SUBLW	0xFF
		BTFSS	STATUS,Z
		GOTO	TestData1
; end address reached (32 KBytes)
		GOTO	TestDataRet
TestData1:
		GOTO	TestDataCycle
TestDataRet:
		RETURN

;--------------------------------------------------------------------
ClearAddress:
		CLRF	AddressH
		CLRF	AddressL
		RETURN

IncAddress:
		INCFSZ	AddressL,f
		RETURN
		INCF	AddressH,f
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
;		BCF	RCSTA,ADDEN	; disable address detection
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
SW_GetCharW:
; Wait for start pulse
; check RX line
		BTFSC	PORTA,_SW_RX
		GOTO	SW_GetCharW
SW_GetChar:
		CLRF	RX_TempChar
; check RX line
		BTFSC	PORTA,_SW_RX
		GOTO	RX_Error
		CALL	RS232_Delay
; check RX line
		BTFSC	PORTA,_SW_RX
		GOTO	RX_Error
		CALL	RS232_Delay

; Get 8 bits
		CALL	RS232_Delay
; 0
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,0
		CALL	RS232_Delay2
; 1
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,1
		CALL	RS232_Delay2
; 2
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,2
		CALL	RS232_Delay2
; 3
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,3
		CALL	RS232_Delay2
; 4
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,4
		CALL	RS232_Delay2
; 5
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,5
		CALL	RS232_Delay2
; 6
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,6
		CALL	RS232_Delay2
; 7
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,7
		CALL	RS232_Delay2

#if PARITY_MODE==ODD
		BCF	Flag,_Parity
		BTFSC	PORTA,_SW_RX
		BSF	Flag,_Parity
		CALL	RS232_Delay2
; calculate parity bit
		MOVF	RX_TempChar,w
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

; check parity validity
		MOVF	temp,w
		XORWF	Flag,w
		ANDLW	0x01
		BTFSS	STATUS,Z
		GOTO	RX_Error
#endif

; Check Stop bit - should be always 1
		BTFSS	PORTA,_SW_RX
		GOTO	RX_Error
RX_Error:
		MOVF	RX_TempChar,w
		RETURN

;--------------------------------------------------------------------
SW_SendChar:
		MOVWF	TempChar	; remember value
; assume that TX is 1 initially

; Calculate parity bit (if needed)
#if PARITY_MODE==ODD
		BCF	Flag,_Parity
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
		BSF	Flag,_Parity	; set parity bit
#else
#if PARITY_MODE==NONE
#endif
#endif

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

#if PARITY_MODE==ODD
; send PARITY bit
		BTFSS	Flag,_Parity	; just test bit
		NOP
		CALL	TX_Out
#else
#endif

; Send 'Stop' bit
		CLRW
		ADDLW	0x01
		CALL	TX_Out

; set TX back to 1
		MOVF	TempChar,w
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
ReadRAM_Data:
; Set address
		MOVF	AddressH,w
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe
		BCF	PORTA,_AddrStrobe
		MOVF	AddressL,w
		MOVWF	PORTB

; redirect ports RA0..RA3 and RD0..RD3 for input
		BSF	STATUS,RP0	; select bank #1
		MOVLW	_Init_A2
		MOVWF	TRISA
		MOVLW	_Init_D2
		MOVWF	TRISD
		BCF	STATUS,RP0	; select bank #0

		BSF	PORTC,_WE	; disable write
		NOP
		BSF	PORTC,_CE	; enable chip
		BCF	PORTC,_OE	; output enable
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
; Set address
		MOVF	AddressH,w
		MOVWF	PORTB
		BSF	PORTA,_AddrStrobe
		BCF	PORTA,_AddrStrobe
		MOVF	AddressL,w
		MOVWF	PORTB

		MOVF	RAM_Data,w
		ANDLW	0fh
		MOVWF	PORTA
		SWAPF	RAM_Data,w
		ANDLW	0fh
		MOVWF	PORTD
		GOTO	$+1
		BCF	PORTC,_WE	; write pulse
		GOTO	$+1
		BSF	PORTC,_WE
		MOVF	RAM_Data,w
		RETURN

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
		MOVWF	HexValue
		SWAPF	HexValue,w
		ANDLW	0Fh
		SUBLW	.10-1
		BTFSC	STATUS,C
		GOTO	Number
; Letter (A..F)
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
