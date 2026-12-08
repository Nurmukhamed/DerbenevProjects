; Date: 
;------- Project '' -------
; Status: 

#define	PIC16F84	1
#define DEBUG	0


		TITLE	"PROJECT"
		LIST P=16F84
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _HS_OSC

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

;--------------------------------------------------------------------
MainCycle:
		CLRWDT
		GOTO	MainCycle

;--------------------------------------------------------------------
IntHandle:
		CLRF	INTCON
		RETFIE

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	PORTA	; TRISA		; Set data direction for PORTA
		MOVLW	_Init_B1
		MOVWF	PORTB	; TRISB		; Set data direction for PORTB
		BCF	STATUS,RP0

		CLRF	PORTA		;
		CLRF	PORTB		;
		CLRF	RAMportA
		CLRF	RAMportB
		RETURN

		END
