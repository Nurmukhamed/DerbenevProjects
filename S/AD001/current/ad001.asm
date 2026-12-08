; Date: 2013-0729
; Status: initial
; Project: AD (LED illumination)

#define CLOCK	D'4000000'
#define	PIC16F630	1
#define DEBUG	0
#define LOOP_TIME	D'80' 	; mks, for PWM table


			TITLE	"PROJECT"
			LIST P=16F630

#include <p16f630.inc>        ; processor specific variable definitions
;	__CONFIG _CP & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF
	__CONFIG _CP & _WDT_ON & _BODEN & _PWRTE_ON & _INTRC_OSC_NOCLKOUT & _MCLRE_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h
			CLRF	PCLATH
			GOTO	Start		; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
#include	"delays.asm"

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
;			GOTO	CriticalError

; turn on all LEDs
			MOVLW	0x1F
			CALL	UpdatePortC

			CALL	StatusLED_On
			CALL	Delay1s
			CALL	StatusLED_Off
;--------------------------------------------------------------------
MainLoop:
			MOVLW	0x01
			CALL	UpdatePortC
			CALL	Delay1s

			MOVLW	0x02
			CALL	UpdatePortC
			CALL	Delay1s

			MOVLW	0x04
			CALL	UpdatePortC
			CALL	Delay1s

			MOVLW	0x08
			CALL	UpdatePortC
			CALL	Delay1s

			MOVLW	0x10
			CALL	UpdatePortC
			CALL	Delay1s

			GOTO	MainLoop
;--------------------------------------------------------------------
UpdatePortC:
			MOVWF	RAMportC
			MOVWF	PORTC
			RETURN

;--------------------------------------------------------------------
Delay1min:
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s

			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s

			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s

			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s

			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s

			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
; timing: 7 (incl. CALL)
StatusLED_On:
			BSF	RAMportC,_PC_StatusLED
			MOVF	RAMportC,w
			MOVWF	PORTC
			RETURN
;--------------------------------------------------------------------
; timing: 7 (incl. CALL)
StatusLED_Off:
			BCF	RAMportC,_PC_StatusLED
			MOVF	RAMportC,w
			MOVWF	PORTC
			RETURN

;--------------------------------------------------------------------
CriticalError:

CriticalError00:
		MOVLW	0x00
		MOVWF	DelayValueH
			CALL	StatusLED_On
CriticalError01:
			CLRWDT
			DECFSZ	DelayValueH,f
			GOTO	CriticalError01

			CALL	StatusLED_Off
CriticalError02:
			CLRWDT
			DECFSZ	DelayValueH,f
			GOTO	CriticalError02
			GOTO	CriticalError00
#if 0
;--------------------------------------------------------------------
Delay:
			CLRF	DelayValueL
Delay01:
			CLRWDT
			DECFSZ	DelayValueL,f
			GOTO	Delay01
			RETURN
#endif
;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F630
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

			CLRF	INTCON

; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON

			CLRF	PIR1
; frequency calibration
;			MOVLW	0xFF	; Maximum frequency
			MOVLW	0x80	; center frequency

			BSF	STATUS,RP0
	        	MOVWF	OSCCAL & 0x7F

			MOVLW	(1<<NOT_GPPU)|(1<<INTEDG)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			MOVWF	OPTION_REG & 0x7F
			BCF	STATUS,RP0

#endif
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTB
			BCF	STATUS,RP0

			RETURN

;--------------------------------------------------------------------
			END
