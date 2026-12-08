; Date: 22-Dec-2001 Rev.A
;------- Project 'MC145480 Codec test' -------
; Status: initial

#define CLOCK	D'16384000'

			TITLE	"PROJECT"
			LIST P=16F628
#include <p16F628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0x0000

			CLRF	PCLATH
			GOTO	Start		; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
	
			CALL	PowerOnInit
			GOTO	MainCycle

;--------------------------------------------------------------------
; 7
SetBCLKT:
			BSF	RAMportA,_BCLKT
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN

;--------------------------------------------------------------------
; 7
ResetBCLKT:
			BCF	RAMportA,_BCLKT
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN

;--------------------------------------------------------------------
Delay9:
			GOTO	$+1
Delay7:
			NOP
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
; IDL interface timing implementation
MainCycle:
MainCycle0:
; -1
			BSF	RAMportA,_BCLKT
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	$+1
			GOTO	$+1
			NOP

			BCF	RAMportA,_BCLKT
			MOVF	RAMportA,w
			MOVWF	PORTA

			BSF	RAMportA,_FST
			MOVF	RAMportA,w
			MOVWF	PORTA
; 0
			GOTO	$+1
			BSF	RAMportA,_BCLKT
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	$+1
			GOTO	$+1
			NOP

			BCF	RAMportA,_BCLKT
			MOVF	RAMportA,w
			MOVWF	PORTA

			BCF	RAMportA,_FST
			MOVF	RAMportA,w
			MOVWF	PORTA
; 1
			MOVLW	D'30'-1		; number of clock cycles
			MOVWF	Counter
MainCycle01:
			BSF	RAMportA,_BCLKT
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	$+1
			GOTO	$+1
			NOP

			BCF	RAMportA,_BCLKT
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	$+1
			DECFSZ	Counter,f
			GOTO	MainCycle01
			NOP
; the last cycle
			BSF	RAMportA,_BCLKT
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	$+1
			GOTO	$+1
			NOP
			BCF	RAMportA,_BCLKT
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	$+1
			NOP
			GOTO	MainCycle0


;--------------------------------------------------------------------
; 100 clocks (incl. CALL)
Delay100clk:
			MOVLW	.9
			MOVWF	temp
Dly:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			DECFSZ	temp,f
			GOTO	Dly		; *10 this cycle
			NOP

			GOTO	$+1
			GOTO	$+1

			RETURN

;--------------------------------------------------------------------
_FlashTiming		EQU	0x1000
;--------------------------------------------------------------------
; 18 clocks (incl. CALL)
LED_Flash:
			DECF	LED_CounterL,w
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	LED_Flash02
			DECF	LED_CounterH,w
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	LED_Flash01
; reinitialize counter
			MOVLW	HIGH	_FlashTiming
			MOVWF	LED_CounterH
			MOVLW	LOW	_FlashTiming
			MOVWF	LED_CounterL
			MOVLW	(1<<_RedLED)
			XORWF	PORTB,f
LED_FlashRet:
			RETURN
LED_Flash02:
			GOTO	$+1
			GOTO	$+1
LED_Flash01:
			NOP
			GOTO	$+1
			GOTO	LED_FlashRet
			
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
; set initial port values
			MOVLW	0x00
			MOVWF	PORTA

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

			RETURN

;--------------------------------------------------------------------
			END
