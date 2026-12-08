; Date: 11-Sep-1999 Rev. A
;------------------- Project 'PIC 16F877 test' -------
;
; F=4MHz
; 1 command=1 mks or 2.0 mks

#include <16F877.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _XT_OSC & _WRT_ENABLE_ON & _LVP_OFF & _DEBUG_OFF & _CPD_OFF
		TITLE	"Project 'Panasonic PBX protocol analyzer'"
		LIST P=16F877

;		INCLUDE	"PicReg.equ"
;		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
;		INCLUDE "Const.asm"

TRUE	equ	1
FALSE	equ	0
#define DEBUG	FALSE

		ORG	0000h

		clrf    PCLATH            ; ensure page bits are cleared
		GOTO	Start		; 0000
Start:
		CALL	PowerOnInit

Start1:
	BSF	PORTA,0
	BCF	PORTA,0
	MOVLW	0fh
	MOVWF	PORTA
	MOVLW	05h
	MOVWF	PORTA
		INCF	PORTB,f
		
		GOTO	Start1

;---------------------------------------------------------
PowerOnInit:
		BSF	STATUS,5	; select bank 1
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
		BCF	STATUS,5	; select bank 0
		RETURN


	END
