; Date: 18-Aug-1999 Rev. A
;------------------- Project 'Bell Sound' -------
; F=8MHz
; 1 command=0.5 mks or 1.0 mks
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC
		TITLE	"Project 'Bell Sound'"
		LIST P=16F84

		INCLUDE	"PicReg.equ"
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

TRUE	equ	1
FALSE	equ	0
#define DEBUG	FALSE

		ORG	0000h


		GOTO	Start		; 0000
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
Interrupt:
		GOTO	Interrupt	; 0004

;--------------------------------------------------------------------
Start:
;--------------------------------------------------------------------
; Main Cycle
Begin:
		CALL	PowerOnInit
		MOVLW	.0		; 0..50
		MOVWF	RealAmplitude
		BCF	Flag,0
		MOVLW	.10	;
		MOVWF	Number
		CLRF	Counter1
		CLRF	Counter1H
Begin0:
		MOVLW	.10	;
		MOVWF	Number
Begin1:
		CALL	PWM
		DECFSZ	Number,f
		GOTO	Begin1

		INCFSZ	Counter1,f
		GOTO	Beg1
		INCF	Counter1H,f
Beg1:
		MOVF	Counter1H,w
		ANDLW	0fh
		MOVWF	RealAmplitude

		GOTO	Begin0

		MOVLW	1
		XORWF	Flag,f
		MOVF	Amplitude,w	;
		BTFSS	Flag,0
		MOVLW	0
		MOVWF	RealAmplitude

; amplitude processing
		INCF	Counter1,f
		BTFSS	Counter1,7
		GOTO	SkipIncAmpl
		CLRF	Counter1
		MOVF	Amplitude,w
		ADDLW	1
		SUBLW	.15		; max amplitude
		BTFSC	STATUS,C
		GOTO	IncAmpl1
		INCF	Amplitude,f
		GOTO	SkipIncAmpl
IncAmpl1:
		MOVLW	2
		XORWF	Flag,f
SkipIncAmpl:
		GOTO	Begin0


_Middle		EQU	.20
PWM:
; Generate PWM pulse
		MOVWF	Offset
		BSF	Port_B,_Sound	; set output
PWM_table:
; delay (Middle-Amplitude)
		MOVF	RealAmplitude,w
		SUBLW	_Middle
		CALL	Delay
		BCF	Port_B,_Sound	; clear output

; delay (Middle+Amplitude)
		MOVF	RealAmplitude,w
		ADDLW	_Middle
		CALL	Delay
		BSF	Port_B,_Sound	; set output
		RETURN

;--------------------------------------------------------------------
Delay:
		MOVWF	temp
Delay1:
		DECFSZ	temp,f
		GOTO	Delay1
		RETURN

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	Port_A		; turn off everything
		CLRF	Port_B		;
		RETURN

		END

