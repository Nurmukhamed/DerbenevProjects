; Date: 
;------- Project 'Sample PIC16F819' -------
; Status: 

#define CLOCK	D'4000000' ;
#define	PIC16F1827	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST	P=16f1827      ; list directive to define processor
#include	<p16f1827.inc> ; processor specific variable definitions

;    __CONFIG _CONFIG1, _FOSC_INTOSC & _WDTE_OFF & _PWRTE_OFF & _MCLRE_ON & _CP_OFF & _CPD_OFF & _BOREN_OFF & _CLKOUTEN_ON & _IESO_OFF & _FCMEN_OFF
;    __CONFIG _CONFIG2, _WRT_OFF & _PLLEN_OFF & _STVREN_OFF & _BORV_19 & _LVP_OFF

    __CONFIG _CONFIG1, _FOSC_INTOSC & _WDTE_OFF & _PWRTE_OFF & _MCLRE_ON & _CP_OFF & _CPD_OFF & _BOREN_OFF & _CLKOUTEN_ON & _IESO_OFF & _FCMEN_OFF
    __CONFIG _CONFIG2, _WRT_OFF & _PLLEN_OFF & _STVREN_OFF & _BORV_19 & _LVP_OFF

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
#if PIC161827
			BANKSEL	PORTA ;
			CLRF	PORTA ;Init PORTA
			BANKSEL	LATA ;Data Latch
			CLRF	LATA ;
			BANKSEL	ANSELA ;
			CLRF	ANSELA ;digital I/O
			BANKSEL	TRISA ;
			MOVLW	B'00111000' ;Set RA<5:3> as inputs
			MOVWF	TRISA ;and set RA<2:0> as outputs
#endif
			CLRF	RAMportA
			CLRF	RAMportB
			RETURN

			END
