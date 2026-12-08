; Date: 2014-0204
;------- Project '' -------
; Status: 

#define CLOCK	D'16000000'
#define	PIC12F629	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=12F629
#include <p12f629.inc>        ; processor specific variable definitions
	__CONFIG  _CP_OFF & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF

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
; positive level
		BSF	RAM_GPIO,_GP1_Out
		MOVF	RAM_GPIO,w
		MOVWF	GPIO
		CLRWDT

		BTFSS	GPIO,_GP0_In
		GOTO	MC01
		NOP
; +2
		NOP
		NOP
MC01:
; 692 cmd
		MOVLW	D'69'
		MOVWF	DelayValue
DL01:
		CLRWDT
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP

		DECFSZ	DelayValue,f
		GOTO	DL01
		NOP

		GOTO	$+1
;--------------------------------------------------------------------
; zero level
		BCF	RAM_GPIO,_GP1_Out
		MOVF	RAM_GPIO,w
		MOVWF	GPIO
		CLRWDT

		BTFSS	GPIO,_GP0_In
		GOTO	MC02
		NOP
; +3
		NOP
		NOP
		NOP
MC02:
; 692 cmd
		MOVLW	D'69'
		MOVWF	DelayValue
DL02:
		CLRWDT
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP

		DECFSZ	DelayValue,f
		GOTO	DL02
		NOP
			GOTO	MainCycle

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
PowerOnInit:
#if PIC12F629
			MOVLW	0x00
			MOVWF	RAM_GPIO
			MOVWF	GPIO

; turn off comparators (use digital I/O)
                        MOVLW   (1<<CM0)|(1<<CM1)|(1<<CM2)
                        MOVWF   CMCON

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0

			MOVLW	_Init_GPIO
			MOVWF	GPIO	;TRISIO		; Set data direction for GPIO
			BCF	STATUS,RP0

			CLRF	INTCON
			RETURN
#endif

			END
