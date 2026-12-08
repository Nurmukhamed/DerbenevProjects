;--------------------------------------------------------------------
; Date: 2005-0221
;------------------------- Project 'X\AutoOn' -----------------------
; Status: in progress

#define PIC12F675	1
#define CLOCK	D'4000000'
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=12F675
#include <p12f675.inc>        ; processor specific variable definitions
	__CONFIG  _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _INTRC_OSC_NOCLKOUT & _MCLRE_OFF

#include		"ram.asm"
#include		"pins.asm"
#include		 "const.asm"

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
MainCycle:
			CLRWDT
; set output to HIGH
			BSF	RAM_GPIO,_OutputPin
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
; wait for ~|_
WaitForHighLevel:
			CLRWDT
			BTFSS	GPIO,_InputPin
			GOTO	WaitForHighLevel	; still LOW
; HIGH detected
WaitForLowLevel:
			CLRWDT
			BTFSC	GPIO,_InputPin
			GOTO	WaitForLowLevel		; still HIGH
; Wait 1000ms
#define		DELAY_CONST_1000ms	0xFFFF
#define		DELAY_CONST_200ms	D'13000'

; initialize Delay Variables
			MOVLW	HIGH	DELAY_CONST_1000ms
			MOVWF	DelayValueH
DelayLoop01:
			MOVLW	LOW	DELAY_CONST_1000ms
			MOVWF	DelayValueL
DelayLoop02:
			CLRWDT
; check if HIGH then reload
			BTFSC	GPIO,_InputPin
			GOTO	WaitForHighLevel

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			DECFSZ	DelayValueL,f
			GOTO	DelayLoop02
			DECFSZ	DelayValueH,f
			GOTO	DelayLoop01
; set output to LOW
			BCF	RAM_GPIO,_OutputPin
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
; wait 200ms
; initialize Delay Variables
			MOVLW	HIGH	DELAY_CONST_200ms
			MOVWF	DelayValueH
DelayLoop200_01:
			MOVLW	LOW	DELAY_CONST_200ms
			MOVWF	DelayValueL
DelayLoop200_02:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	DelayLoop200_02
			DECFSZ	DelayValueH,f
			GOTO	DelayLoop200_01
#if 0
; set output back to HIGH
			BSF	RAM_GPIO,_OutputPin
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			GOTO	MainCycle

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
PowerOnInit:
			MOVLW	0x00
			MOVWF	RAM_GPIO
			MOVWF	GPIO

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0

			MOVLW	_Init_GPIO
			MOVWF	GPIO	;TRISIO		; Set data direction for GPIO
			BCF	STATUS,RP0
; set interrupt values
			BCF	INTCON,GIE
			CLRWDT
			BSF	STATUS,RP0
			MOVLW	(1<<NOT_GPPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<T0SE)
			MOVWF	OPTION_REG & 0x7F	; OPTION_REG
			BCF	STATUS,RP0
			RETURN

;--------------------------------------------------------------------
			END
