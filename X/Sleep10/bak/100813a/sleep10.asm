; Date: 2010-0811
;------- Project 'Sleep10' -------
; Status: 

#define CLOCK	D'4000000' ; (INTRC is the only option for PIC10F200)
#define	PIC10F200	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=10F200
#include <p10f200.inc>        ; processor specific variable definitions

	__CONFIG  _CP_OFF & _WDT_ON & _MCLRE_OFF

#include		"ram.asm"
;#include		"pins.asm"
;#include		"const.asm"

			ORG	0000h

			GOTO	Start		; 0000

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			INCF	RAM_GPIO,f
			BSF	RAM_GPIO,GP1
			BSF	RAM_GPIO,GP2
			MOVF	RAM_GPIO,w
			MOVWF	GPIO

			BCF	RAM_GPIO,GP2
			BCF	RAM_GPIO,GP1
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			GOTO	MainCycle

;--------------------------------------------------------------------
PowerOnInit:
#if PIC10F200
			MOVLW	0x00
			MOVWF	RAM_GPIO
			MOVWF	GPIO


; enable wakeup on pin change for GP0,GP1,GP3
			MOVLW	(1<<NOT_GPWU)|(1<<NOT_GPPU)
			OPTION
; initialize GP2 as IO
			MOVLW	0x00
			MOVWF	OSCCAL

; disable comparator (PIC10F204/206 only)
;			MOVLW	0x00
;			MOVWF	CMCON0

			MOVLW	0x00	;_Init_GPIO
			TRIS	GPIO	; Set data direction for GPIO

#endif
			RETLW	0x00

			END
