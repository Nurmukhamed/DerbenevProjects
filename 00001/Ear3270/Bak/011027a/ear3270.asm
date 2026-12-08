; Date: 24-Oct-2001 Rev. A
; <EAR3270 Project>
;--------- Project 'EAR 3270' ---------
; Status: initial

; Schematics: 2001-1015

#define CLOCK	455KHz
; 1 command=

; PIC16F84 (test version) of PIC16C622A
#define PIC16F84	1

#if PIC16F84
			LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
			__CONFIG   _CP_ON & _WDT_ON & _PWRTE_ON & _XT_OSC
#else
#endif

			INCLUDE	"Ram.asm"
			INCLUDE	"Pins.asm"
			INCLUDE "Const.asm"

			ORG	0000h
			GOTO	PowerUp		; 0000
PowerUp:
; initialize ports and variables
#if PIC16F84
			CLRF	RAMportB
			CLRF	PORTB
			CLRF	PORTA
#else
#endif
; Set Bank 1 (80h -ffh)
#if PIC16F84
			BSF	STATUS,RP0
			MOVLW	_Init_A1
			MOVWF	PORTA		; Set data direction for Port_A
			MOVLW	_Init_B
			MOVWF	PORTB		; Set data direction for Port_B
; set prescaler to WDT, set 1:128 prescaler rate
; 
			MOVLW	(1<<NOT_RBPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			MOVWF	OPTION_REG
			BCF	STATUS,RP0
			CLRF	RAMportB
#else
#endif

			MOVLW	0x00		; disable all interrupts
			MOVWF	INTCON
; initialize variables

; startup delay
			MOVLW	0xFF
			MOVWF	temp
StartupDelay:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	temp,f
			GOTO	StartupDelay

;--------------------------------------------------------------------
MainLoop:
			CLRWDT
			SLEEP
			GOTO	MainLoop

;--------------------------------------------------------------------
			END

