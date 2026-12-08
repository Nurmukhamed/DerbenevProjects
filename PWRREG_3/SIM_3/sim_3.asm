; Date: 02-Jan-2001 Rev. A
;------------------- Project '220VAC 3-Phase Zero detector simulator (50Hz only)' -------
; Output pulses (active zero level) is 50 mks each.
; F=4.00MHz
; Status: seems OK

		TITLE	"PROJECT"
		LIST P=16F84
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_ON & _PWRTE_ON & _XT_OSC

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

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

;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit
;--------------------------------------------------------------------
MainCycle:
		CLRWDT
; First pulse (active zero)
		MOVLW	((1<<_Phase1)|(1<<_Phase2))
		MOVWF	PORTA
		CALL	PulseDelay
; inactive state
		MOVLW	((1<<_Phase0)|(1<<_Phase1)|(1<<_Phase2))
		MOVWF	PORTA
		CALL	BigDelay

; Second pulse (active zero)
		MOVLW	((1<<_Phase0)|(1<<_Phase2))
		MOVWF	PORTA
		CALL	PulseDelay

; inactive state
		MOVLW	((1<<_Phase0)|(1<<_Phase1)|(1<<_Phase2))
		MOVWF	PORTA
		CALL	BigDelay

; Third pulse (active zero)
		MOVLW	((1<<_Phase0)|(1<<_Phase1))
		MOVWF	PORTA
		CALL	PulseDelay

; inactive state
		MOVLW	((1<<_Phase0)|(1<<_Phase1)|(1<<_Phase2))
		MOVWF	PORTA
		CALL	BigDelay

		GOTO	MainCycle

;--------------------------------------------------------------------
; Delay 3280 mks
; 53*61=3233+47
BigDelay:
		MOVLW	D'61'		; 1
		MOVWF	DelayValue	; 1
BigDelay01:
		CALL	PulseDelay	; 50 mks total
		DECFSZ	DelayValue,f	; 1
		GOTO	BigDelay01	; 2
		NOP

		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1	; 10
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1	; 10
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1	; 10
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1	; 10
		NOP		; 1

		RETURN		; 2+2
;--------------------------------------------------------------------
; 50 mks delay
PulseDelay:
		CLRWDT
		NOP
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1	; 10
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1	; 10
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1	; 10
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1	; 10

		GOTO	$+1
		GOTO	$+1
		GOTO	$+1	; 6

		RETURN	; 2+2
;--------------------------------------------------------------------
PowerOnInit:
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

		CLRF	PORTA		; turn off everything
		CLRF	PORTB		;
		CLRF	RAMportA
		CLRF	RAMportB
		RETURN

;--------------------------------------------------------------------
		END

