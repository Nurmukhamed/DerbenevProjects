; Date: 08-Oct-1999 Rev. A
;------ Project 'Telephone line simulator' ------
; Status: initial

; F=9.216MHz


#include <p16F877.inc>        ; processor specific variable definitions

	 __CONFIG   _CP_OFF & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _XT_OSC & _WRT_ENABLE_ON & _LVP_OFF & _DEBUG_OFF & _CPD_OFF

			LIST P=16F877

			INCLUDE	"Ram.asm"
			INCLUDE	"pins.asm"
;			INCLUDE "const.asm"

			ORG	0000h

			clrf    PCLATH            ; ensure page bits are cleared
			GOTO	Start		; 0000
;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
		CLRF	RAMportC
		CLRF	PORTD
	MOVLW	0x00
	CALL	GetLED_Digit
	MOVWF	PORTC
Start1:
;			INCF	RAMportC,f
;			MOVF	RAMportC,w
;			MOVWF	PORTC
			GOTO	Start1
;--------------------------------------------------------------------
PowerOnInit:
			BSF	STATUS,RP0	; select bank 1
; configure AN0..AN7 for digital operation
			MOVLW	(1<<ADFM)|(1<<PCFG1)|(1<<PCFG2)	; B'10000110'
			MOVWF	ADCON1

			MOVLW	_Init_A1
			MOVWF	TRISA
			MOVLW	_Init_B
			MOVWF	TRISB
			MOVLW	_Init_C
			MOVWF	TRISC
			MOVLW	_Init_D
			MOVWF	TRISD
			MOVLW	_Init_E
			MOVWF	TRISE
			BCF	STATUS,RP0	; select bank 0

			RETURN
;--------------------------------------------------------------------
GetLED_Digit:
		MOVWF	LED_Digit
;		MOVF	LED_Digit,w		; check for range
		SUBLW	LED_Table1_end-LED_Table1-1
		BTFSS	STATUS,C
		GOTO	LEDerror		;C=0 if (-)
		MOVF	LED_Digit,w
LEDok1:
		MOVWF	Offset
		GOTO	LED1

LEDerror:	MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
		GOTO	LEDok1

LED1:
		MOVLW	LOW LED_Table1		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH LED_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
LED2:
		MOVWF	PCL			; load computed offset in PCL
LED_Table1:
		RETLW	B'00111111'		; 0	00
		RETLW	B'00000110'		; 1	01
		RETLW	B'01011011'		; 2	02
		RETLW	B'01001111'		; 3	03
		RETLW	B'01100110'		; 4	04
		RETLW	B'01101101'		; 5	05
		RETLW	B'01111101'		; 6	06
		RETLW	B'00100111'		; 7	07
		RETLW	B'01111111'		; 8	08
		RETLW	B'01101111'		; 9	09
		RETLW	B'01110111'		; A	0A
		RETLW	B'01111100'		; b	0B
		RETLW	B'00111001'		; c	0C
		RETLW	B'01011110'		; d	0D
		RETLW	B'01111001'		; e	0E
		RETLW	B'01110001'		; f	0F
		RETLW	B'00000000'		; ' '	10
		RETLW	B'01000000'		; '-'	11
		RETLW	B'01100011'		; 'o' (upper)	12
		RETLW	B'00111110'		; 'U'	13 Out of Range
LED_Table1_end:
_SpaceSign	EQU	10h			; ' '
_MinusSign	EQU	11h			; '-'
_O_Sign		EQU	12h			; 'o'
_U_Sign		EQU	13h			; 'U'


;--------------------------------------------------------------------

			END
