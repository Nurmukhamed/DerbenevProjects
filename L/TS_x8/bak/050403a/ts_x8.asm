; Date: 2005-0402
;--------- Project 'L\TS_x8 - 8-channel temperature sensor' ---------
;--------------------------------------------------------------------
; Status: initial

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
		  	CALL	InitSerialHW
		CALL	ActLEDon
		CALL	Delay1s
		CALL	ActLEDoff
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	GetChar
			MOVWF	TempChar
#if 0
LoopRX:	
		CALL	CheckRX_Status
	 	MOVWF	temp
		SUBLW	0xFF
		BTFSC	STATUS,Z
		GOTO	LoopRX		; data not ready
		CALL	ReceiveByte
#endif
		
	CALL	ActLEDon
			MOVF	TempChar,w
			CALL	SendByteW
	CALL	ActLEDoff
			GOTO	MainCycle

;--------------------------------------------------------------------
ActLEDon:
			BSF	RAMportA,_ActLED
			GOTO	UpdatePortA
;--------------------------------------------------------------------
ActLEDoff:
			BCF	RAMportA,_ActLED
			GOTO	UpdatePortA
;--------------------------------------------------------------------
UpdatePortA:
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
#include	"ser16hw.asm"

;--------------------------------------------------------------------
#include	"delays.asm"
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
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

			CLRF	PORTA		;
			CLRF	RAMportA

			MOVLW	(1<<_TERM_TX)|(1<<_TERM_RX)
			MOVWF	RAMportB
			MOVWF	PORTB		;
			RETURN

;--------------------------------------------------------------------
			END
