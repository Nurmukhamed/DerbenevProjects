; Date: 27-Aug-2000 Rev. A
;
;--------- Project 'UKDTL' -------
; Based on TELESYSTEMS UKDTL schematics
; Telephone: 
; F=32KHz
; 1 command=.125 ms

TRUE	equ	1
FALSE	equ	0

; PIC 12C508A (fully functional version) or 16F84 (test version)

#define 	PIC16F84	TRUE
#define 	DEBUG		FALSE


			TITLE	"Project"

#if PIC16F84
			LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
			__CONFIG   _CP_OFF & _WDT_ON & _PWRTE_ON & _LP_OSC
#else
			LIST P=12C508A
#include <p12c508a.inc>        ; processor specific variable definitions
			__CONFIG   _MCLRE_OFF & _CP_OFF & _WDT_ON & _LP_OSC
#endif

			INCLUDE	"Ram.asm"
			INCLUDE	"Pins.asm"
			INCLUDE "Const.asm"


			ORG	0000h

			GOTO	Start		; 0000

			ORG	0005h

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
; Set initial State
			MOVLW	_Init
			MOVWF	State
;--------------------------------------------------------------------
; Main Cycle
Begin:
			CLRWDT
#if DEBUG
			CALL	Test
#else
			CALL	Branch
#endif
			GOTO	Begin

;--------------------------------------------------------------------
Branch:
; check validity (range) of State
			MOVLW	_NumberOfStates
			SUBWF	State,w
			BTFSC	STATUS,C
			GOTO	BranchError
			MOVF	State,w
			ADDWF	PCL,f
BranchError:		
			GOTO	Init
;--------------------------------------------------------------------
BranchTableBegin:
			GOTO	Init
_Init			EQU	$-BranchTableBegin
			GOTO	WaitingForReceiverUp
_WaitingForReceiverUp	EQU	$-BranchTableBegin
			GOTO	WaitingForPulse
_WaitingForPulse	EQU	$-BranchTableBegin
			GOTO	WaitingForPulse
_GotUpperLevel		EQU	$-BranchTableBegin
			GOTO	GotUpperLevel
_GotLowerLevel		EQU	$-BranchTableBegin
			GOTO	GotLowerLevel
_DigitOutOfRange	EQU	$-BranchTableBegin
			GOTO	DigitOutOfRange
_TooManyDigitsError	EQU	$-BranchTableBegin
			GOTO	TooManyDigitsError
_NumberIsDialed		EQU	$-BranchTableBegin
			GOTO	NumberIsDialed
_Confirmation		EQU	$-BranchTableBegin
			GOTO	Confirmation
_NumberOfStates		EQU	$-BranchTableBegin

;--------------------------------------------------------------------
Init:
; change state
			MOVLW	_WaitingForReceiverUp
			MOVWF	State
			RETLW	0x00
;--------------------------------------------------------------------
WaitingForReceiverUp:
			BTFSC	PORTB,_NOT_OH_In
			GOTO	WaitingForReceiverUpRet
; Receiver is UP
; change state
			MOVLW	_WaitingForPulse
			MOVWF	State
WaitingForReceiverUpRet:
			RETLW	0x00
;--------------------------------------------------------------------
WaitingForPulse:
			RETLW	0x00
;--------------------------------------------------------------------
GotUpperLevel:
			RETLW	0x00
;--------------------------------------------------------------------
GotLowerLevel:
			RETLW	0x00
;--------------------------------------------------------------------
DigitOutOfRange:
			RETLW	0x00
;--------------------------------------------------------------------
TooManyDigitsError:
			RETLW	0x00
;--------------------------------------------------------------------
NumberIsDialed:
			RETLW	0x00
;--------------------------------------------------------------------
Confirmation:
			RETLW	0x00

;--------------------------------------------------------------------
#if DEBUG
Test:
#if PIC16F84
		BCF	RAMportB,_OH_Out
		BTFSC	PORTB,_NOT_OH_In
		BSF	RAMportB,_OH_Out
		MOVF	RAMportB,w
		MOVWF	PORTB
#else
		BCF	RAM_GPIO,_OH_Out
		BTFSC	GPIO,_NOT_OH_In
		BSF	RAM_GPIO,_OH_Out
		MOVF	RAM_GPIO,w
		MOVWF	GPIO
#endif
		RETLW	0x00
#endif

;--------------------------------------------------------------------
PowerOnInit:
#if !PIC16F84
		MOVLW	(1<<NOT_GPWU) ; |(1<<NOT_GPPU)|(1<<T0CS)|(1<<T0SE)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
		OPTION
		MOVLW	_TRIS1
		TRIS	GPIO
#else
; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	PORTA		;Set data direction for Port_A
		MOVLW	_Init_B1
		MOVWF	PORTB		;Set data direction for Port_B
; set prescaler to TMR0, set 1:2 prescaler rate
; 
		MOVLW	0x00
		MOVWF	OPTION_REG
		BCF	STATUS,RP0
		CLRF	RAMportB

		MOVLW	0x00		; disable all interrupts
		MOVWF	INTCON
#endif
; initialize variables
#if PIC16F84
		CLRF	RAMportB
		CLRF	PORTB
		CLRF	PORTA
#else
		CLRF	RAM_GPIO
#endif
		RETLW	0x00

;--------------------------------------------------------------------
Delay6mks:
		GOTO	$+1		; 2
		RETLW	0x00		; 2 + 2 (CALL)

;--------------------------------------------------------------------
#if !PIC16F84
		ORG	0x1FF	; 
; this address contains calibration value
; it should never be overwritten
#endif
		END

