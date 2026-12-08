; Date: 2004-1027
;------- Project 'LED_3x2' -------
; Status: initial

#define CLOCK	D'4000000'
#define	PIC16F870	1
#define DEBUG	0


			TITLE	"PROJECT"

			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _XT_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

#include		"ram.asm"
#include		"pins.asm"
#include		"const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit

;--------------------------------------------------------------------
#if 1
; TEST
			MOVLW	0x00
			CALL	GetLED_Digit
			MOVWF	LED_Digit0
			MOVLW	0x01
			CALL	GetLED_Digit
			MOVWF	LED_Digit1
			MOVLW	0x02
			CALL	GetLED_Digit
			MOVWF	LED_Digit2
			MOVLW	0x03
			CALL	GetLED_Digit
			MOVWF	LED_Digit3
			MOVLW	0x04
			CALL	GetLED_Digit
			MOVWF	LED_Digit4
			MOVLW	0x05
			CALL	GetLED_Digit
			MOVWF	LED_Digit5
Loop:
			CLRWDT
			CALL	LED_Refresh
			GOTO	Loop
#endif

MainCycle:
			CLRWDT
			GOTO	MainCycle

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
#include	"led7seg.asm"
#include	"refresh.asm"
#include	"eeprom.asm"
;--------------------------------------------------------------------
#include	"butt_one.asm"
;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
			MOVLW	0x0E		; 'E'
			CALL	GetLED_Digit
			MOVWF	LED_Digit5
			CALL	GetSym_Space	; ' '
			MOVWF	LED_Digit4
; display error code
			SWAPF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_Digit3
			MOVF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_Digit2
; 
			CALL	GetSym_Space	; '  '
			MOVWF	LED_Digit1
			MOVWF	LED_Digit0
CriticalErrorLoop:
			CLRWDT
			CALL	LED_Refresh
			GOTO	CriticalErrorLoop
;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1 & 0x7F

; initialize ports
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

			MOVLW	0x00
			MOVWF	RAMportA
			MOVWF	PORTA

			MOVLW	0x00
			MOVWF	RAMportB
			MOVWF	PORTB

			MOVLW	0x00
			MOVWF	RAMportC
			MOVWF	PORTC
; initialize variables

			RETURN

;--------------------------------------------------------------------
			END
