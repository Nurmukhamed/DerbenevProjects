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

    __CONFIG _CONFIG1, _FOSC_INTOSC & _WDTE_OFF & _PWRTE_OFF & _MCLRE_OFF & _CP_OFF & _CPD_OFF & _BOREN_OFF & _CLKOUTEN_ON & _IESO_OFF & _FCMEN_OFF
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
IntHandle:
			CLRF	INTCON
			RETFIE

#include	"actled16.asm"
#include	"rs232sw.asm"

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	ProcessActLED_Init
			CALL	InitSerial

			CALL	SetActLED_Ready
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	ProcessActLED
			MOVLW	'A'
			CALL	T_SendChar
;			INCF	LATA,f
;			INCF	LATB,f
			GOTO	MainCycle

;--------------------------------------------------------------------
CriticalErrorReboot:
			RESET

;--------------------------------------------------------------------
PowerOnInit:
			BANKSEL	PORTA ;
			CLRF	PORTA ;Init PORTA
			BANKSEL	LATA  ;Data Latch
			CLRF	LATA ;
			BANKSEL	ANSELA ;
			MOVLW	(1<<_PA0)|(1<<_PA1)
			BANKSEL	TRISA
			MOVLW	_Init_A
			MOVWF	TRISA

			BANKSEL	PORTB
			CLRF	PORTB ;Init PORTB
			BANKSEL	LATB  ;Data Latch
			CLRF	LATB
			BANKSEL	ANSELB ;
			CLRF	ANSELB ;digital I/O
			BANKSEL	TRISB
			MOVLW	_Init_B
			MOVWF	TRISB
; initialize oscillator
; OSC=4MHz: IRCF<3:0>=1101
; SCS<1:0>=1x = internal oscillator block
			BANKSEL	OSCCON
			MOVLW	(1<<SPLLEN)|(1<<IRCF3)|(1<<IRCF2)|(1<<IRCF0)|(1<<SCS1)
			MOVWF	OSCCON

			BANKSEL PORTA

			RETURN

			END
