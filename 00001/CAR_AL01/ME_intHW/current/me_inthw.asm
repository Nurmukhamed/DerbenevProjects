; Date: 2003-0625
;------- Project 'Hardware serial communication routines test' -------
; Status: initial

#define CLOCK	D'7372800'
#define	PIC16F628	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F628
#include <p16f628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF

#INCLUDE	"ram.asm"
#INCLUDE	"pins.asm"
#INCLUDE "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	TestSerial
			GOTO	MainCycle

;--------------------------------------------------------------------
TestSerial:
	  	CALL	InitSerialTX
		CALL	InitSerialRX
#if 1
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
; Set Bank 0 (00h-7fh)
				BCF	STATUS,RP1
;				BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
				BSF	STATUS,RP0
				MOVLW	_Init_A
				MOVWF	PORTA	; TRISA		; Set data direction for PORTA
				MOVLW	_Init_B
				MOVWF	PORTB	; TRISB		; Set data direction for PORTB
				BCF	STATUS,RP0

;				CLRF	PORTA		;
;				CLRF	PORTB		;
;				CLRF	RAMportA
;				CLRF	RAMportB
				RETURN

				END
