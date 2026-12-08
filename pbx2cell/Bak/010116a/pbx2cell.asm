; Date: 15-Jan-2001 Rev. A
;--------- Project 'PBX to N5110 interface' -------
; Status: 
; F=9.216MHz 
; 1 command=.434027778 mks
#define CLOCK 9216000
#define _SPBRG_Value	.14	; for 9600 baud rate @ 9.216 MHz OSC (low speed mode)

#define NONE	0
#define ODD	1
#define PARITY_MODE ODD
#define SW_SERIAL	1	; RX/TX implemented in software

#define DEBUG	0

#include <p16F877.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _HS_OSC & _WRT_ENABLE_ON & _LVP_OFF & _DEBUG_OFF & _CPD_OFF
		TITLE	"Project"
		LIST P=16F877

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"

CR		EQU	0dh
LF		EQU	0Ah

		ORG	0000h

		clrf    PCLATH            ; ensure page bits are cleared
		GOTO	Start		; 0000
;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit
#if !DEBUG
		CALL	RedLEDon
		CALL	ClearRAM
#endif
		CLRF	RAMportC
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
		CLRF	PacketNumberR
		CLRF	PacketNumberW
Start1:
;;	goto aaa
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
#if 0
		MOVLW	LOW MainMessage
		MOVWF	MessageAddrL
		MOVLW	HIGH MainMessage
		MOVWF	MessageAddrH
		CALL	DisplayMessage
#endif
#if !DEBUG
		CALL	SW_GetCharW
		CALL	Selection
#else
	CALL	InitConnection
#endif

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
_GetPhoneResponse	EQU	'4'
_TestMode		EQU	'T'

Selection:
		MOVWF	Select
;		MOVF	Select,w
		SUBLW	_InitConnection
		BTFSC	STATUS,Z
		GOTO	InitConnection

		MOVF	Select,w
		SUBLW	_GetPhoneResponse
		BTFSC	STATUS,Z
		GOTO	GetPhoneResponse

		MOVF	Select,w
		SUBLW	_TestRAM
		BTFSC	STATUS,Z
		GOTO	TestRAM_0

		MOVF	Select,w
		SUBLW	_TestMode
		BTFSC	STATUS,Z
		GOTO	TestMode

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
InitConnectionMessage:
		RETLW	CR
		RETLW	LF
		RETLW	'I'
		RETLW	'n'
		RETLW	'i'
		RETLW	't'
		RETLW	'i'
		RETLW	'a'
		RETLW	'l'
		RETLW	'i'
		RETLW	'z'
		RETLW	'i'
		RETLW	'n'
		RETLW	'g'
		RETLW	'.'
		RETLW	'.'
		RETLW	'.'
		RETLW	CR
		RETLW	LF

		RETLW	0

;--------------------------------------------------------------------
NoLoopbackErrorMessage:
		RETLW	CR
		RETLW	LF
		RETLW	'N'
		RETLW	'o'
		RETLW	' '
		RETLW	'L'
		RETLW	'o'
		RETLW	'o'
		RETLW	'p'
		RETLW	'b'
		RETLW	'a'
		RETLW	'c'
		RETLW	'k'
		RETLW	' '
		RETLW	CR
		RETLW	LF

		RETLW	0

;--------------------------------------------------------------------
LoopbackDataErrorMessage:
		RETLW	CR
		RETLW	LF
		RETLW	'L'
		RETLW	'o'
		RETLW	'o'
		RETLW	'p'
		RETLW	'b'
		RETLW	'a'
		RETLW	'c'
		RETLW	'k'
		RETLW	' '
		RETLW	'D'
		RETLW	'a'
		RETLW	't'
		RETLW	'a'
		RETLW	' '
		RETLW	'E'
		RETLW	'r'
		RETLW	'r'
		RETLW	'o'
		RETLW	'r'
		RETLW	' '
		RETLW	CR
		RETLW	LF

		RETLW	0

;--------------------------------------------------------------------
TestRAM_Message:
		RETLW	CR
		RETLW	LF
		RETLW	'T'
		RETLW	'e'
		RETLW	's'
		RETLW	't'
		RETLW	'i'
		RETLW	'n'
		RETLW	'g'
		RETLW	' '
		RETLW	'R'
		RETLW	'A'
		RETLW	'M'
		RETLW	'.'
		RETLW	'.'
		RETLW	'.'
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

		CALL	SW_GetChar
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
; display message
#if 0
		MOVLW	LOW InitConnectionMessage
		MOVWF	MessageAddrL
		MOVLW	HIGH InitConnectionMessage
		MOVWF	MessageAddrH
		CALL	DisplayMessage
#endif
;;aaa:
		CALL	SendCommand01
;;		INCF	PacketNumberW,f
;;	goto aaa

		CALL	GetPhoneResponse
		RETURN
;--------------------------------------------------------------------
SendCommand01:
; Send command sequence
; 00 F8 05 E9 00 02 1D 00 1D pn cs
; initialize checksum
		CLRF	ChecksumW

		MOVLW	0x00
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0xF8
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x05
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0xE9
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x00
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x02
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x1D
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x00
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x1D
		XORWF	ChecksumW,f
		CALL	P_SendSerial
; send current packet number
		MOVF	PacketNumberW,w
		XORWF	ChecksumW,f
		CALL	P_SendSerial
; send checksum
		MOVF	ChecksumW,w
		CALL	P_SendSerial
		RETURN

;--------------------------------------------------------------------
; send serial data to the phone and check loopback
P_SendSerial:
; remember data
		MOVWF	CompareValue
		CALL	SendChar
#if 0
; check loopback
		CALL	CheckRX_Status
		BTFSC	STATUS,Z
		GOTO	NoLoopbackError		; data should be ready by this point
; get loopback data and check its integrity
		CALL	GetChar_
		SUBWF	CompareValue,w
		BTFSS	STATUS,Z
		GOTO	LoopbackDataError
; restore data
#endif
		MOVF	CompareValue,w
;		CALL	DelayNN
		RETURN

;--------------------------------------------------------------------
DelayNN:
		MOVLW	.100
		MOVWF	temp
DelayNN01:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		DECFSZ	temp,f
		GOTO	DelayNN01
		RETURN
;--------------------------------------------------------------------
NoLoopbackError:
; display error message
		MOVLW	LOW NoLoopbackErrorMessage
		MOVWF	MessageAddrL
		MOVLW	HIGH NoLoopbackErrorMessage
		MOVWF	MessageAddrH
		CALL	DisplayMessage
		RETURN

;--------------------------------------------------------------------
LoopbackDataError:
; display error message
		MOVLW	LOW LoopbackDataErrorMessage
		MOVWF	MessageAddrL
		MOVLW	HIGH LoopbackDataErrorMessage
		MOVWF	MessageAddrH
		CALL	DisplayMessage
		RETURN

;--------------------------------------------------------------------
TestMode:
		CALL	GetChar
		CALL	SW_SendChar
		GOTO	TestMode

;--------------------------------------------------------------------
_Timeout	EQU	0xFFFF
_TimeoutG	EQU	0x03
GetPhoneResponse:
; Clear RAM address
		CLRF	AddressH
		CLRF	AddressL
GetPhoneResponse00:
; Set timeout value
		MOVLW	_TimeoutG
		MOVWF	TimeoutG
		MOVLW	HIGH	_Timeout
		MOVWF	TimeoutH
		MOVLW	LOW	_Timeout
		MOVWF	TimeoutL
GetPhoneResponse01:
		CALL	CheckRX_Status
		BTFSC	STATUS,Z
		GOTO	GetPhoneResponse02	; still no data from the phone
		GOTO	GetPhoneResponse03
GetPhoneResponse02:
; Check timeout
		DECF	TimeoutL,f
		MOVLW	0xFF
		SUBWF	TimeoutL,w
		BTFSS	STATUS,Z
		GOTO	GetPhoneResponse01	; continue waiting
		DECF	TimeoutH,f
		MOVLW	0xFF
		SUBWF	TimeoutH,w
		BTFSS	STATUS,Z
		GOTO	GetPhoneResponse01	; continue waiting
		DECF	TimeoutG,f
		MOVLW	0xFF
		SUBWF	TimeoutG,w
		BTFSS	STATUS,Z
		GOTO	GetPhoneResponse01	; continue waiting
; timeout expired
GetPhoneResponseFin:
		MOVLW	'T'
		CALL	SW_SendChar
		CALL	ShowRX_PhoneData
		RETURN

GetPhoneResponse03:
; get phone data and check its integrity
		CALL	SW_GetChar_
	MOVLW	0x97
		CALL	WriteRAM_Data
; increment RAM address
		INCFSZ	AddressL,f
		GOTO	GetPhoneResponse04
; RAM overflow (too long phone response)
		GOTO	GetPhoneResponseFin
GetPhoneResponse04:
		GOTO	GetPhoneResponse00	; continue to receive the next
		RETURN

;--------------------------------------------------------------------
; for testing purposes
; tested OK
ShowRX_PhoneData:
; Clear RAM address
		CLRF	AddressH
		CLRF	AddressL
ShowRX_PhoneData00:
		CALL	ReadRAM_Data
		CALL	SW_SendChar
; increment RAM address
		INCFSZ	AddressL,f
		GOTO	ShowRX_PhoneData04
; RAM overflow (too long phone response)
		RETURN
ShowRX_PhoneData04:
		GOTO	ShowRX_PhoneData00	; continue to receive the next
		RETURN
;--------------------------------------------------------------------
TestRAM_0:
		MOVLW	LOW TestRAM_Message
		MOVWF	MessageAddrL
		MOVLW	HIGH TestRAM_Message
		MOVWF	MessageAddrH
		CALL	DisplayMessage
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
ClearRAM:
		CALL	ClearAddress
ClearDataCycle:
		CLRW
		CALL	WriteRAM_Data

		CALL	IncAddress

		MOVF	AddressH,w
		SUBLW	07Fh
		BTFSS	STATUS,Z
		GOTO	ClearData1
		MOVF	AddressL,w
		SUBLW	0xFF
		BTFSS	STATUS,Z
		GOTO	ClearData1
; end address reached (32 KBytes)
		GOTO	ClearDataRet
ClearData1:
		GOTO	ClearDataCycle
ClearDataRet:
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
		CLRF	RAM_TXSTA
#if PARITY_MODE==NONE
		BCF	RAM_TXSTA,TX9	; set 8 bit operations
#else
		BSF	RAM_TXSTA,TX9	; set 9 bit operations
#endif
		BCF	RAM_TXSTA,SYNC	; set USART async mode
		BCF	RAM_TXSTA,BRGH	; low speed mode
#if SW_SERIAL
; disable transmission
		BCF	RAM_TXSTA,TXEN
#else
		BSF	RAM_TXSTA,TXEN
#endif

		MOVLW	_SPBRG_Value
		BSF	STATUS,RP0	; select bank #1
		MOVWF	SPBRG
		BCF	STATUS,RP0	; select bank #0
		MOVF	RAM_TXSTA,w
		BSF	STATUS,RP0	; select bank #1
		MOVWF	TXSTA
		BCF	STATUS,RP0	; select bank #0

; SPEN - Configures RC7/RX/DT and RC6/TX/CK pins as serial port pins
#if PARITY_MODE==NONE
#if SW_SERIAL
		MOVLW	0x00	; disable serial
#else
		MOVLW	(1<<SPEN)|(1<<CREN)	; enable serial (8-bit operations)
#endif
#else	; PARITY_MODE
#if SW_SERIAL
		MOVLW	0x00	; disable serial
#else
		MOVLW	(1<<SPEN)|(1<<RX9)|(1<<CREN)	; enable serial (9-bit operations)
#endif	; SW_SERIAL
#endif	; PARITY_MODE
; CREN - enable continuous serial receive
		MOVWF	RCSTA
		RETURN
		
;--------------------------------------------------------------------
; Serial data format:
;  01234567
; 0xxxxxxxxp1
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
		CALL	RS232_Delay
; check RX line
		BTFSC	PORTA,_SW_RX
		GOTO	RX_Error
; Get 8 bits
		CALL	RS232_Delay2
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
#if 1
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
		BTFSc	STATUS,Z
#else
; calculate parity bit
		MOVF	RX_TempChar,w
		CLRF	temp
		BTFSC	RX_TempChar,0
		INCF	temp,f
		BTFSC	RX_TempChar,1
		INCF	temp,f
		BTFSC	RX_TempChar,2
		INCF	temp,f
		BTFSC	RX_TempChar,3
		INCF	temp,f      
		BTFSC	RX_TempChar,4
		INCF	temp,f
		BTFSC	RX_TempChar,5
		INCF	temp,f
		BTFSC	RX_TempChar,6
		INCF	temp,f
		BTFSC	RX_TempChar,7
		INCF	temp,f
		BTFSC	temp,0	; check parity
#endif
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
		BTFSS	temp,0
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
		MOVLW	(1<<_Parity)	; just test bit
		ANDWF	Flag,w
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
		BCF	RAMportC,_SW_TX
		MOVF	RAMportC,w
		MOVWF	PORTC
		GOTO	RS232_Delay2
TX_OUT01:		
		BSF	RAMportC,_SW_TX
		MOVF	RAMportC,w
		MOVWF	PORTC
		GOTO	RS232_Delay2
RS232_Delay2:
		CALL	RS232_Delay
; delay half pariod of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==9216000
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_Delay:
#if !DEBUG
; half period == 120 commands (including CALL) ; 110 here
		MOVLW	.10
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
#endif
		RETURN

;--------------------------------------------------------------------
; send char to serial port
SendChar:
#if SW_SERIAL
; software implemented serial communications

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
		BTFSS	temp,0
		BSF	Flag,_Parity	; set parity bit
#else
#if PARITY_MODE==NONE
#endif ; PARITY_MODE
#endif ; PARITY_MODE

; Send 'Start' bit
		ANDLW	0x00
		CALL	TX_Out_

		MOVLW	0x01
		ANDWF	TempChar,w
		CALL	TX_Out_
		MOVLW	0x02
		ANDWF	TempChar,w
		CALL	TX_Out_
		MOVLW	0x04
		ANDWF	TempChar,w
		CALL	TX_Out_
		MOVLW	0x08
		ANDWF	TempChar,w
		CALL	TX_Out_
		MOVLW	0x10
		ANDWF	TempChar,w
		CALL	TX_Out_
		MOVLW	0x20
		ANDWF	TempChar,w
		CALL	TX_Out_
		MOVLW	0x40
		ANDWF	TempChar,w
		CALL	TX_Out_
		MOVLW	0x80
		ANDWF	TempChar,w
		CALL	TX_Out_

#if PARITY_MODE==ODD
; send PARITY bit
		MOVLW	(1<<_Parity)	; just test bit
		ANDWF	Flag,w
		CALL	TX_Out_
#else
#endif

; Send 'Stop' bit
		CLRW
		ADDLW	0x01
		CALL	TX_Out_
; set TX back to 1
		MOVF	TempChar,w
		RETURN
#else	; SW_SERIAL
; hardware implemented serial communications
		MOVWF	TxData
; calculate parity bit
#if PARITY_MODE==ODD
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
		BCF	RAM_TXSTA,TX9D	; set parity bit
		BTFSS	temp,0
		BSF	RAM_TXSTA,TX9D

		MOVF	RAM_TXSTA,w
		BSF	STATUS,RP0	; select page 01
		MOVWF	TXSTA
		BCF	STATUS,RP0	; select page 00
#else
#if PARITY_MODE==NONE
#endif
#endif
		MOVF	TxData,w
		MOVWF	TXREG
; check if transmission completed

		BSF	STATUS,RP0	; select page 01
SendChar1:
		BTFSS	TXSTA,TRMT
		GOTO	SendChar1
		BCF	STATUS,RP0	; select page 00
		RETURN
#endif

;--------------------------------------------------------------------
TX_Out_:
		BTFSS	STATUS,Z
		GOTO	TX_OUT01_
		NOP
		BCF	RAMportC,_TX
		MOVF	RAMportC,w
		MOVWF	PORTC
		GOTO	RS232_Delay2
TX_OUT01_:		
		BSF	RAMportC,_TX
		MOVF	RAMportC,w
		MOVWF	PORTC
		CALL	RS232_Delay
		GOTO	RS232_Delay
;--------------------------------------------------------------------
; get character from serial port
; RX pin on PORTC
GetChar:
#if SW_SERIAL
; software implemented communication routines
; Wait for start pulse
; check RX line
SW_GetCharW_:
		BTFSC	PORTC,_RX
		GOTO	SW_GetCharW_
SW_GetChar_:
		CLRF	RX_TempChar
		CALL	RS232_Delay
; check RX line
		BTFSC	PORTC,_RX
		GOTO	RX_Error_
		CALL	RS232_Delay2

; Get 8 bits
; 0
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,0
		CALL	RS232_Delay2
; 1
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,1
		CALL	RS232_Delay2
; 2
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,2
		CALL	RS232_Delay2
; 3
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,3
		CALL	RS232_Delay2
; 4
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,4
		CALL	RS232_Delay2
; 5
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,5
		CALL	RS232_Delay2
; 6
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,6
		CALL	RS232_Delay2
; 7
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,7
		CALL	RS232_Delay2

#if PARITY_MODE==ODD
		BSF	Flag,_Parity
		BTFSC	PORTC,_RX
		BCF	Flag,_Parity
		CALL	RS232_Delay2
#if 1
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
		GOTO	RX_Error_
#else
; calculate parity bit
		MOVF	RX_TempChar,w
		CLRF	temp
		BTFSC	RX_TempChar,0
		INCF	temp,f
		BTFSC	RX_TempChar,1
		INCF	temp,f
		BTFSC	RX_TempChar,2
		INCF	temp,f
		BTFSC	RX_TempChar,3
		INCF	temp,f      
		BTFSC	RX_TempChar,4
		INCF	temp,f
		BTFSC	RX_TempChar,5
		INCF	temp,f
		BTFSC	RX_TempChar,6
		INCF	temp,f
		BTFSC	RX_TempChar,7
		INCF	temp,f
		BTFSS	temp,0	; check parity
		GOTO	RX_Error_
#endif
#endif	; PARITY_MODE

; Check Stop bit - should be always 1
		BTFSS	PORTC,_RX
		GOTO	RX_Error_
RX_Error_:
		MOVF	RX_TempChar,w
#else	; SW_SERIAL
; Hardware implemented communication routines
; check 'RX complete' flag
WaitForChar:
		BTFSS	PIR1,RCIF
		GOTO	WaitForChar
GetChar_:
		MOVF	RCSTA,w

		MOVF	RCREG,w		; read RX register
#endif
		RETURN
;--------------------------------------------------------------------
CheckRX_Status:
; Zero flag is SET when data is NOT ready
#if SW_SERIAL
; software implementation
		MOVWF	temp
		SWAPF	temp,f
		MOVLW	(1<<RCIF)
		ANDWF	PIR1,w
		SWAPF	temp,w		; no flags affected
		RETURN
#else
; software implementation
; checks presense of START pulse in this case
		MOVWF	temp
		SWAPF	temp,f
		CLRW
		BTFSC	PORTC,_RX
		MOVLW	0x01
		IORLW	0x00		; check for zero
		SWAPF	temp,w		; no flags affected
		RETURN
#endif
;--------------------------------------------------------------------
ReadRAM_Data:
; Set address
		MOVF	AddressH,w
		MOVWF	PORTB
		BSF	RAMportA,_AddrStrobe
		MOVF	RAMportA,w
		MOVWF	PORTA
		BCF	RAMportA,_AddrStrobe
		MOVF	RAMportA,w
		MOVWF	PORTA
		MOVF	AddressL,w
		MOVWF	PORTB

; redirect ports RA0..RA3 and RD0..RD3 for input
		BSF	STATUS,RP0	; select bank #1
		MOVLW	_Init_A2
		MOVWF	TRISA
		MOVLW	_Init_D2
		MOVWF	TRISD
		BCF	STATUS,RP0	; select bank #0

		BSF	RAMportC,_WE	; disable write
		MOVF	RAMportC,w
		MOVWF	PORTC
		NOP
		BSF	RAMportC,_CE	; enable chip
		BCF	RAMportC,_OE	; output enable
		MOVF	RAMportC,w
		MOVWF	PORTC
		GOTO	$+1
		GOTO	$+1
; read RAM data
		SWAPF	PORTD,w
		ANDLW	0xF0
		MOVWF	RAM_Data
		MOVF	PORTA,w
		ANDLW	0x0F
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
		BCF	RAMportC,_WE	; write pulse
		MOVF	RAMportC,w
		MOVWF	PORTC
		GOTO	$+1
		BSF	RAMportC,_WE
		MOVF	RAMportC,w
		MOVWF	PORTC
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
