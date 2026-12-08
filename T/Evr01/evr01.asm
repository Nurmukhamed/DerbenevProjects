
		TITLE	"PROJECT"

		LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ON & _WDT_OFF & _PWRTE_ON & _RC_OSC

		ORG 0x0000

	clrf   STATUS
	movlw  0xFF
	movwf  PORTA
	bsf    STATUS,RP0	; select bank 1
	movlw  0x9F
	movwf  0x1		; OPTION
	movlw  0xED
	movwf  PORTA	; TRISA
	movlw  0x8F
	movwf  PORTB	; TRISB
	bcf    STATUS,RP0
	movlw  0x10
	movwf  INTCON
	sleep
	nop
	bcf    PORTA,0x1
	movf   PORTB,W
	movlw  0x8
	movwf  INTCON
	sleep
	bsf    PORTA,0x1
	clrf   0xD
	goto   L0x17
L0x17:
	goto   0x18
L0x18:
	rlf    0x6,W
	rlf    0xD,f
	rlf    PORTB,W
	rlf    0xD,f
	rlf    PORTB,W
	rlf    0xD,f
	rlf    PORTB,W
	rlf    0xD,f
	rlf    PORTB,W
	rlf    0xD,f
	rlf    PORTB,W
	rlf    0xE,f
	rlf    PORTB,W
	rlf    0xE,f
	rlf    PORTB,W
	rlf    0xE,f
	rlf    PORTB,W
	rlf    0xE,f
	rlf    PORTB,W
	rlf    0xE,f
	rlf    PORTB,W
	rlf    0xE,f
	rlf    PORTB,W
	rlf    0xE,f
	rlf    PORTB,W
	rlf    0xE,f
	movf   0xD,W
	btfsc  STATUS,Z
	goto   L0x38
	xorlw  0x1A
	btfss  STATUS,Z
	goto   L0x41
L0x38:
	comf   0xE,W
	btfss  STATUS,Z
	goto   L0x41
	bcf    PORTA,0x4
	movlw  0x13
	movwf  0xC
L0x3E:
	decfsz 0xC,f
	goto   0x3E
	bsf    PORTA,0x4
L0x41:
	clrf   INTCON
	sleep

	END

