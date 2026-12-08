; Date: 
;------- Project '' -------
; Status: 

#define CLOCK	D'7372800'
#define	PIC16F628A	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F628A
#include <p16f628a.inc>        ; processor specific variable definitions
	__CONFIG _CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit

	  	CALL	InitSerialTX
		CALL	InitSerialRX
;--------------------------------------------------------------------
MainCycle:

MainCycle01:
			CLRWDT
			CALL	GetSerialData
			BTFSC	STATUS,Z
			GOTO	MainCycle01

			CALL	GreenLEDon
			CALL	SendIR_Data
			CALL	GreenLEDoff

;			CALL	TestSerial
			GOTO	MainCycle

;--------------------------------------------------------------------
; expect: "Cxx<CR>"
; out: W: Code (xx)
; out: zero flag is set if error
GetSerialData:

; get first symbol
GetSerialData01:
			CLRWDT
			CALL	CheckRX_Status
		 	MOVWF	temp
			SUBLW	0xFF			; data not received
			BTFSC	STATUS,Z
			GOTO	GetSerialData01
			CALL	ReceiveByte
 	CALL	T_SendChar
			MOVWF	temp
			SUBLW	'C'
			BTFSS	STATUS,Z
			GOTO	GetSerialData01a
; get IR Code
			CLRF	IR_Code
; get first char of code (hex)
GetSerialData02:
			CLRWDT
			CALL	CheckRX_Status
		 	MOVWF	temp
			SUBLW	0xFF			; data not received
			BTFSC	STATUS,Z
			GOTO	GetSerialData02
			CALL	ReceiveByte
	CALL	T_SendChar

			CALL	ConvertCharToHex
			BTFSC	STATUS,Z
			GOTO	GetSerialDataRetErr

			SWAPF	IR_Code,f
			IORWF	IR_Code,f
; get second char of code (hex)
GetSerialData03:
			CLRWDT
			CALL	CheckRX_Status
		 	MOVWF	temp
			SUBLW	0xFF			; data not received
			BTFSC	STATUS,Z
			GOTO	GetSerialData03
			CALL	ReceiveByte
	CALL	T_SendChar

			CALL	ConvertCharToHex
			BTFSC	STATUS,Z
			GOTO	GetSerialDataRetErr

			SWAPF	IR_Code,f
			IORWF	IR_Code,f
; expect <CR>
GetSerialData04:
			CLRWDT
			CALL	CheckRX_Status
		 	MOVWF	temp
			SUBLW	0xFF			; data not received
			BTFSC	STATUS,Z
			GOTO	GetSerialData04
			CALL	ReceiveByte
	CALL	T_SendChar

			MOVWF	temp
			SUBLW	CR
			BTFSS	STATUS,Z
			GOTO	GetSerialDataRetErr
; got code successfully
	MOVLW	LF
	CALL	T_SendChar
			MOVF	IR_Code,w
			CALL	DisplayHexValue
	MOVLW	CR
	CALL	T_SendChar
	MOVLW	LF
	CALL	T_SendChar

GetSerialDataRetOk:
			BCF	STATUS,Z
			RETLW	0xFF
GetSerialDataRetErr:
			BSF	STATUS,Z
			RETLW	0x00
GetSerialData01a:
			MOVF	temp,w
			SUBLW	'R'
			BTFSS	STATUS,Z
			GOTO	GetSerialDataRetErr
; expect <CR>
GetSerialData01a1:
			CLRWDT
			CALL	CheckRX_Status
		 	MOVWF	temp
			SUBLW	0xFF			; data not received
			BTFSC	STATUS,Z
			GOTO	GetSerialData01a1
			CALL	ReceiveByte
	CALL	T_SendChar

			MOVWF	temp
			SUBLW	CR
			BTFSS	STATUS,Z
			GOTO	GetSerialDataRetErr
; get port data
			MOVLW	'0'
			BTFSC	PORTA,_Data
			MOVLW	'1'
		MOVWF	IR_Code
; got data successfully
	MOVLW	LF
	CALL	T_SendChar
			MOVF	IR_Code,w
			CALL	T_SendChar
	MOVLW	CR
	CALL	T_SendChar
	MOVLW	LF
	CALL	T_SendChar

			GOTO	GetSerialDataRetErr

;--------------------------------------------------------------------
T_GetChar:
T_GetChar01:
			CLRWDT
			CALL	CheckRX_Status
		 	MOVWF	temp
			SUBLW	0xFF			; data not received
			BTFSC	STATUS,Z
			GOTO	T_GetChar01
			CALL	ReceiveByte
			RETURN

;--------------------------------------------------------------------
#INCLUDE		"char2hex.asm"

;--------------------------------------------------------------------
; in: IR_Code
SendIR_Data:
			CALL	SendIR_DataPack
			CALL	SendIR_DataPack
			CALL	SendIR_DataPack

;			CALL	SendIR_DataPack
;			CALL	SendIR_DataPack
;			CALL	SendIR_DataPack

			RETURN

;--------------------------------------------------------------------
SendIR_DataPack:
			MOVLW	_IR_Code01
			MOVWF	IR_Code01
			MOVLW	_IR_Code02
			MOVWF	IR_Code02
; Send starting pulse
			MOVLW	D'103'
			CALL	IR_PulseGen
			CALL	Delay600mks

; send 20 bits of data
; send first byte
			BTFSC	IR_Code,7
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code,6
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code,5
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code,4
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code,3
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code,2
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code,1
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code,0
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
; send second byte
			BTFSC	IR_Code01,7
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code01,6
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code01,5
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code01,4
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code01,3
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code01,2
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code01,1
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code01,0
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
; send third byte
			BTFSC	IR_Code02,7
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code02,6
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code02,5
			CALL	SendDataBit
			CALL	SendDataBit
			CALL	Delay600mks
			BTFSC	IR_Code02,4
			CALL	SendDataBit
			CALL	SendDataBit
;			CALL	Delay600mks
; pause 15ms
			CALL	Delay15000mks
			RETURN

;--------------------------------------------------------------------
; about 24179 commands
; ???
; 17879
Delay15000mks:
			MOVLW	D'138'		; 89, 120
			MOVWF	DelayVal01
Delay1500mks01:
			MOVLW	D'20'
			MOVWF	DelayVal02
Delay1500mks02:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal02,f
			GOTO	Delay1500mks02		; *10

			DECFSZ	DelayVal01,f
			GOTO	Delay1500mks01		; *10
			NOP
;
			RETURN

;--------------------------------------------------------------------
; about 1106 commands
Delay600mks:
			MOVLW	D'110'-2
			MOVWF	DelayVal01
Delay600mks01:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal01,f
			GOTO	Delay600mks01		; *10
			NOP

			RETURN
;--------------------------------------------------------------------
SendDataBit:
			MOVLW	D'24'	; D'26'
			GOTO	IR_PulseGen
;--------------------------------------------------------------------
; in: W=number of periods
IR_PulseGen:
			MOVWF	FreqCounter
IR_PulseGen01:
; Generate pulse
			BSF	RAMportA,_IR_LED
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			BCF	RAMportA,_IR_LED
			MOVF	RAMportA,w
			MOVWF	PORTA
			CLRWDT
		NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			DECFSZ	FreqCounter,f
			GOTO	IR_PulseGen01
			RETURN

;--------------------------------------------------------------------
; in: W: byte to send
T_SendChar:
; keep char
			MOVWF	TX_KeepChar
			CALL	SendByte
T_SendChar01:
			CLRWDT
			CALL	CheckTX_Status
			BTFSS	STATUS,Z
			GOTO	T_SendChar01
; restore char
			MOVF	TX_KeepChar,w
			RETURN

;--------------------------------------------------------------------
GreenLEDon:
			BSF	RAMportA,_GreenLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
GreenLEDoff:
			BCF	RAMportA,_GreenLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN
;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			CALL	DisplayHex01
; Process lower 4 Bits
			MOVF	HexValue,w
			CALL	DisplayHex01
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	NumberL
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	NumberL1
NumberL:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1:
			GOTO	T_SendChar

;--------------------------------------------------------------------
TestSerial:
	  	CALL	InitSerialTX
		CALL	InitSerialRX
#if 0
; init data area
		MOVLW	RX_Buffer
		MOVWF	FSR
		CLRF	ByteCounter
Loop:
		MOVF	ByteCounter,w
		MOVWF	INDF
		INCF	FSR,f
		INCF	ByteCounter,f
		MOVLW	_RX_BufferLength
		SUBWF	ByteCounter,w
		BTFSS	STATUS,Z
		GOTO	Loop
; init vars
	MOVLW	RX_Buffer+0x07
	MOVWF	RX_DataPointer
	MOVLW	D'15'
	MOVWF	RX_ByteCounter
a0:
	movlw	0x55
		CALL	AddByteToRX_Queue
		BTFSC	STATUS,Z
		GOTO	ErrorA
;		CALL	GetByteFromRX_Queue ; ok
	goto	a0
aa:
		CALL	GetByteFromRX_Queue ; ok
		BTFSC	STATUS,Z
		GOTO	ErrorA

		GOTO	aa
ErrorA:
		GOTO	ErrorA
#endif

		MOVLW	'#'
 		CALL	SendByte
LoopTX0:
		CALL	CheckTX_Status
		BTFSS	STATUS,Z
		GOTO	LoopTX0

		MOVLW	'U'
TestSerial01:
 		CALL	SendByte
LoopTX:
		CALL	CheckTX_Status
		BTFSS	STATUS,Z
		GOTO	LoopTX

LoopRX:
		CALL	CheckRX_Status
	 	MOVWF	temp
		SUBLW	0xFF			; data not received
		BTFSC	STATUS,Z
		GOTO	LoopRX
		CALL	ReceiveByte
		GOTO	TestSerial01
;			RETURN
;--------------------------------------------------------------------
#include	"ser_hw01.asm"
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE


;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F628A
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
#endif
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

			CLRF	INTCON
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

			CLRF	PORTA		;
			CLRF	PORTB		;
			CLRF	RAMportA
			CLRF	RAMportB
			RETURN

			END
