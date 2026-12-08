; Date: 11-Sep-2001 Rev. A
;--------- 3-Phase pulse generator ---------
; 
; Status: initial
; 
; Schematics: n/a

; F=455kHz (0..455kHz)
; Out Frequency: 400Hz (3 phase)
; 1 command=.434027778 mks

#define CLOCK D'455000'

#define DEBUG	0

			TITLE	"Project"
			LIST P=16F84
#include <p16F84.inc>        ; processor specific variable definitions
	__CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC

			INCLUDE	"const.asm"
			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"

			ORG	0x0000

			GOTO	Start		; 0000

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	Init

MainProcess:
; #0
			MOVLW	(1<<_RedLED)|(1<<_INT)
			ANDWF	RAMportB,w
			IORLW	(1<<_A0)|(1<<_B1)
			MOVWF	RAMportB

			CALL	UpdatePortB	; 5+3
;
			CALL	Delay33
			GOTO	$+1
; #1
			MOVLW	(1<<_RedLED)|(1<<_INT)
			ANDWF	RAMportB,w
			IORLW	(1<<_A0)|(1<<_C1)
			MOVWF	RAMportB
			CALL	UpdatePortB	; 5+3
;
			CALL	Delay33
			GOTO	$+1
			NOP
; #2
			MOVLW	(1<<_RedLED)|(1<<_INT)
			ANDWF	RAMportB,w
			IORLW	(1<<_B0)|(1<<_C1)
			MOVWF	RAMportB
			CALL	UpdatePortB	; 5+3
;
			CALL	Delay33
			GOTO	$+1
; #3
			MOVLW	(1<<_RedLED)|(1<<_INT)
			ANDWF	RAMportB,w
			IORLW	(1<<_A1)|(1<<_B0)
			MOVWF	RAMportB
			CALL	UpdatePortB	; 5+3
;
			CALL	Delay33
			GOTO	$+1
			NOP
; #4
			MOVLW	(1<<_RedLED)|(1<<_INT)
			ANDWF	RAMportB,w
			IORLW	(1<<_A1)|(1<<_C0)
			MOVWF	RAMportB
			CALL	UpdatePortB	; 5+3
;
			CALL	Delay33
			GOTO	$+1
; #5
			MOVLW	(1<<_RedLED)|(1<<_INT)
			ANDWF	RAMportB,w
			IORLW	(1<<_B1)|(1<<_C0)
			MOVWF	RAMportB
			CALL	UpdatePortB	; 5+3
;
			CALL	Delay33
			GOTO	MainProcess

;--------------------------------------------------------------------
Delay33:
			DECFSZ	LED_CounterL,f
			GOTO	Delay35a
			NOP
; change LED status
			MOVLW	_LED_FlashConst
			MOVWF	LED_CounterL

			MOVLW	(1<<_RedLED)
			XORWF	RAMportB,f
			CALL	UpdatePortB	; 8
Delay35b:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	Delay35Ret
Delay35a:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	Delay35b
Delay35Ret:
			RETURN

;--------------------------------------------------------------------
Init:
			CLRF	RAMportA
			CLRF	RAMportB
			CALL	UpdatePortA
			CALL	UpdatePortB

			MOVLW	_LED_FlashConst
			MOVWF	LED_CounterL
			RETURN

;----------- Update PORTA based on memory mirror cell ---------------
; Timing: 8
UpdatePortA:
			MOVWF	temp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTB based on memory mirror cell ---------------
UpdatePortB:
			MOVWF	temp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A
			MOVWF	PORTA		; TRISA
			MOVLW	_Init_B
			MOVWF	PORTB		; TRISB
			BCF	STATUS,RP0	; select bank 0

			RETURN

			END

