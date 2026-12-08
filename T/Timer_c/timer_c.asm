; Date: 20-Jan-2000 21:00 Rev. A
;------------------- Project 'Clock software divider' --------------------
; Generates 400Hz and 600Hz outputs
; Status: finished OK

#define	CLOCK_Freq	(.9216000/4)	; OSC/4
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_ON & _PWRTE_ON & _HS_OSC

;		TITLE	""
		LIST P=16F84

		INCLUDE	"PicReg.equ"
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
		GOTO	Start		; 0004

Start:
		CALL	PowerOnInit
Begin:
		MOVF	RAMportA,w
		ANDLW	((1<<_Out600)|(1<<_Out400))^0xFF	; reset bits
		IORLW	0x00
		MOVWF	RAMportA
		MOVWF	PORTA
		CALL	Delay955

		GOTO	$+1
		GOTO	$+1
		NOP
		CALL	Delay955

		MOVF	RAMportA,w
		ANDLW	0xFF
		IORLW	1<<_Out600
		MOVWF	RAMportA
		MOVWF	PORTA
		CALL	Delay955

		MOVF	RAMportA,w
		ANDLW	0xFF
		IORLW	(1<<_Out600)|(1<<_Out400)
		MOVWF	RAMportA
		MOVWF	PORTA
		CALL	Delay955

		MOVF	RAMportA,w
		ANDLW	(1<<_Out600)^0xFF	; reset bits
		IORLW	1<<_Out400
		MOVWF	RAMportA
		MOVWF	PORTA
		CALL	Delay955

		GOTO	$+1
		GOTO	$+1
		NOP
		CALL	Delay955

		MOVF	RAMportA,w
		ANDLW	(1<<_Out400)^0xFF	; reset bits
		IORLW	1<<_Out600
		MOVWF	RAMportA
		MOVWF	PORTA
		CALL	Delay955

		GOTO	$+1
		GOTO	$+1
		NOP
		CALL	Delay955

		MOVF	RAMportA,w
		ANDLW	((1<<_Out600)|(1<<_Out400))^0xFF
		IORLW	0x00
		MOVWF	RAMportA
		MOVWF	PORTA
		CALL	Delay955

		MOVF	RAMportA,w
		ANDLW	(1<<_Out600)^0xFF
		IORLW	1<<_Out400
		MOVWF	RAMportA
		MOVWF	PORTA
		CALL	Delay955

		MOVF	RAMportA,w
		ANDLW	0xFF
		IORLW	(1<<_Out400)|(1<<_Out600)
		MOVWF	RAMportA
		MOVWF	PORTA
		CALL	Delay955

		GOTO	$+1
;		GOTO	$+1
		NOP
		CALL	Delay955

		GOTO	Begin

;--------------------------------------------------------------------
Delay955:
		MOVLW	.95			; 1
		MOVWF	DelayCounter		; 1
Dly:
		GOTO	$+1			; 2
		GOTO	$+1			; 2
		GOTO	$+1			; 2
		CLRWDT				; 1
		DECFSZ	DelayCounter,f		; 1
		GOTO	Dly			; 2 - 10 total
;		NOP

;		GOTO	$+1			; 2
;		GOTO	$+1			; 2
;		GOTO	$+1			; 2
		RETURN				; 2

;----------------- Initialization on power-on -------------------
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
		CLRF	RAMportA
		CLRF	Port_A		; turn off everything
		CLRF	Port_B		;
		RETURN

		END

