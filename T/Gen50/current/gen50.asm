; Date: 2003-1120
;------- Project 'GEN50 - Generator 50kHz and 50Hz signals' -------
; Status: OK

#define CLOCK	D'8000000'
#define	PIC16F630	1
#define DEBUG	0
#define INVERSION_50HZ	1


			TITLE	"PROJECT"
			LIST P=16F630

#include <p16f630.inc>        ; processor specific variable definitions
;	__CONFIG _CP & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF
	__CONFIG _CP & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	PowerupDelay
			GOTO	MainCycle
Block:
#if INVERSION_50HZ
			MOVLW	(1<<_Out50Hz_A)|(1<<_Out50Hz_B)
#else
			MOVLW	0x00
#endif
			MOVWF	PORTC
			CLRWDT
			BTFSC	PORTA,_BlockIn
			GOTO	Block		; if block signal is present
;--------------------------------------------------------------------
_PeriodValue1		EQU	D'70'/2
_PeriodValue2		EQU	D'130'/2

MainCycle:
			CLRWDT
; init variables
			MOVLW	_PeriodValue1
			MOVWF	PeriodCounter
			BCF	Flag,_ActiveInterval
			BCF	Flag,_EnableChange
			BCF	Flag,_ActiveStateNumber

			BCF	RAMportC,_Out50kHz_A
			BCF	RAMportC,_Out50kHz_B
			MOVF	RAMportC,w
			MOVWF	PORTC
			IORLW	(1<<_Out50kHz_B)
			MOVWF	PORTC
; 9
			GOTO	$+1
Loop50k_01:
		BTFSC	PORTA,_BlockIn
		GOTO	Block
	CALL	Delay7
; Period 1 of 5
		BTFSC	PORTA,_BlockIn
		GOTO	Block
		BCF	RAMportC,_Out50kHz_A
		BCF	Flag,_EnableChange
		CLRWDT
			MOVF	RAMportC,w
			MOVWF	PORTC
			IORLW	(1<<_Out50kHz_A)
			MOVWF	PORTC			;*
; 9
		BTFSC	PORTA,_BlockIn
		GOTO	Block
	CALL	Delay7
	DECF	PeriodCounter,f
	BTFSC	STATUS,Z
	BSF	Flag,_EnableChange
	GOTO	$+1
	GOTO	$+1
			MOVF	RAMportC,w
			MOVWF	PORTC
			IORLW	(1<<_Out50kHz_B)
			MOVWF	PORTC
			GOTO	$+1		;	Loop50k_01
; Period 2 of 5
		BTFSC	PORTA,_BlockIn
		GOTO	Block
	CALL	Delay7
		BTFSC	PORTA,_BlockIn
		GOTO	Block
		BCF	RAMportC,_Out50kHz_B
		NOP
		NOP	;	CLRWDT
			MOVF	RAMportC,w
			MOVWF	PORTC
			IORLW	(1<<_Out50kHz_A)
			MOVWF	PORTC
; 9
	CALL	Delay7
		BTFSC	PORTA,_BlockIn
		GOTO	Block
; reload counter if needed
	BTFSC	Flag,_EnableChange
	GOTO	aaa01
	GOTO	$+1
	NOP
	GOTO	aaa02
aaa01:
	MOVLW	_PeriodValue1
	BTFSS	Flag,_ActiveInterval
	ADDLW	_PeriodValue2-_PeriodValue1
	MOVWF	PeriodCounter
aaa02:
			MOVF	RAMportC,w
			MOVWF	PORTC
			IORLW	(1<<_Out50kHz_B)
			MOVWF	PORTC
			GOTO	$+1		;	Loop50k_01
; Period 3 of 5
		BTFSC	PORTA,_BlockIn
		GOTO	Block
	CALL	Delay7
		BTFSC	PORTA,_BlockIn
		GOTO	Block
		GOTO	$+1
		NOP	;	CLRWDT
			MOVF	RAMportC,w
			MOVWF	PORTC
			IORLW	(1<<_Out50kHz_A)
			MOVWF	PORTC
; 9
	CALL	Delay7
		BTFSC	PORTA,_BlockIn
		GOTO	Block
	BTFSC	Flag,_EnableChange
	GOTO	aaa03
	GOTO	$+1
	NOP
	GOTO	aaa04
aaa03:
	MOVLW	(1<<_ActiveInterval)
	XORWF	Flag,f
	GOTO	$+1
aaa04:
			MOVF	RAMportC,w
			MOVWF	PORTC
			IORLW	(1<<_Out50kHz_B)
			MOVWF	PORTC
			GOTO	$+1		;	Loop50k_01
; Period 4 of 5
		BTFSC	PORTA,_BlockIn
		GOTO	Block
	CALL	Delay7
		BTFSC	PORTA,_BlockIn
		GOTO	Block
		GOTO	$+1
		NOP	;	CLRWDT
			MOVF	RAMportC,w
			MOVWF	PORTC
			IORLW	(1<<_Out50kHz_A)
			MOVWF	PORTC
; 9
	CALL	Delay7
		BTFSC	PORTA,_BlockIn
		GOTO	Block
	BTFSC	Flag,_EnableChange
	GOTO	aaa05
	GOTO	$+1
	NOP
	GOTO	aaa06
aaa05:
	MOVLW	1<<_ActiveStateNumber
	BTFSC	Flag,_ActiveInterval
	XORWF	Flag,f
	NOP
aaa06:
			MOVF	RAMportC,w
			MOVWF	PORTC
			IORLW	(1<<_Out50kHz_B)
			MOVWF	PORTC
			GOTO	$+1		;	Loop50k_01
; Period 5 of 5
		BTFSC	PORTA,_BlockIn
		GOTO	Block
	CALL	Delay7
		BTFSC	PORTA,_BlockIn
		GOTO	Block
		GOTO	$+1
		NOP	;	CLRWDT
			MOVF	RAMportC,w
			MOVWF	PORTC
			IORLW	(1<<_Out50kHz_A)
			MOVWF	PORTC
; 9
	CALL	Delay7
		BTFSC	PORTA,_BlockIn
		GOTO	Block

#if INVERSION_50HZ
	BTFSC	Flag,_ActiveInterval
	GOTO	aaa07
	BSF	RAMportC,_Out50Hz_A
	BSF	RAMportC,_Out50Hz_B
	NOP
	GOTO	aaa08
aaa07:
	BTFSS	Flag,_ActiveStateNumber
	BCF	RAMportC,_Out50Hz_B
	BTFSC	Flag,_ActiveStateNumber
	BCF	RAMportC,_Out50Hz_A
aaa08:
#else
	BTFSC	Flag,_ActiveInterval
	GOTO	aaa07
	BCF	RAMportC,_Out50Hz_A
	BCF	RAMportC,_Out50Hz_B
	NOP
	GOTO	aaa08
aaa07:
	BTFSS	Flag,_ActiveStateNumber
	BSF	RAMportC,_Out50Hz_B
	BTFSC	Flag,_ActiveStateNumber
	BSF	RAMportC,_Out50Hz_A
aaa08:
#endif
			MOVF	RAMportC,w
			MOVWF	PORTC
			IORLW	(1<<_Out50kHz_B)
			MOVWF	PORTC
			GOTO	Loop50k_01

;--------------------------------------------------------------------
Delay7:
			GOTO	$+1
			NOP
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
PowerupDelay:
			MOVLW	0xFF
			MOVWF	DelayValue
PowerupDelay01:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValue,f
			GOTO	PowerupDelay01
			RETURN
;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F630
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

			CLRF	INTCON

; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON

			CLRF	PIR1
; calibration
;			MOVLW	0xFF	; Maximum frequency
;			MOVLW	0x80	; center frequency

; Set Blocking state on power-on
#if INVERSION_50HZ
			MOVLW	(1<<_Out50Hz_A)|(1<<_Out50Hz_B)
#else
			MOVLW	0x00
#endif
			MOVWF	PORTC

			BSF	STATUS,RP0
;	        	MOVWF	OSCCAL & 0x7F

			MOVLW	(1<<NOT_GPPU)|(1<<INTEDG)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			MOVWF	OPTION_REG & 0x7F
			BCF	STATUS,RP0

#endif
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTB
			BCF	STATUS,RP0

			RETURN

;--------------------------------------------------------------------
			END
