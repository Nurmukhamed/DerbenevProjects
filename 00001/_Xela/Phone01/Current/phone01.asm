; Date: 05-Apr-2001 Rev. A
;
;-------- Project 'Phone01 - Hang-up detector' --------
; Telephone: 
; Status: tested OK on 16F84
; F=32768 Hz
; 1 command=.122 ms

TRUE	equ	1
FALSE	equ	0

; PIC 12C508A (fully functional version) or 16F84 (test version)

#define CLOCK	D'32768'
#define 	PIC16F84	1

			TITLE	"Project"

#if PIC16F84
			LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
			__CONFIG   _CP_ON & _WDT_ON & _PWRTE_ON & _LP_OSC
#else
			LIST P=12C509A
#include <p12c509a.inc>        ; processor specific variable definitions
			__CONFIG   _MCLRE_OFF & _CP_OFF & _WDT_ON & _LP_OSC
#endif

			INCLUDE	"Ram.asm"
			INCLUDE	"Pins.asm"
			INCLUDE "Const.asm"


			ORG	0000h

			GOTO	PowerUp		; 0000
#if PIC16F84

			ORG	0005h
#endif
PowerUp:
#if !PIC16F84
			MOVLW	(1<<NOT_GPPU)|(1<<NOT_GPWU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			OPTION
			MOVLW	_TRIS1
			TRIS	GPIO
#else
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA		; Set data direction for Port_A
			MOVLW	_Init_B1
			MOVWF	PORTB		; Set data direction for Port_B
; set prescaler to WDT, set 1:128 prescaler rate
; 
			MOVLW	(1<<NOT_RBPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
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
			CLRF	GPIO
#endif

;--------------------------------------------------------------------
; initial delay
; this is to avoid intermittent hangs due to live voltage fluctuations caused by the telephone
			MOVLW	0xFF
			MOVWF	ElapsedTimeL
Delay01:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			DECFSZ	ElapsedTimeL,f
			GOTO	Delay01

;--------------------------------------------------------------------
; MainCycle

WaitingForReceiverUp:
			CLRWDT
; Connect the phone to the line
#if PIC16F84
			BSF	RAMportB,_OH_Out
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BSF	RAM_GPIO,_OH_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif

WaitingForReceiverUp01:
#if PIC16F84
			BTFSS	PORTB,_NOT_OH_In
#else
			BTFSS	GPIO,_NOT_OH_In
#endif
			GOTO	WaitingForReceiverUp02
			CLRWDT
			GOTO	WaitingForReceiverUp01
WaitingForReceiverUp02:
;  Receiver is UP (low line voltage)

WaitingForPulse00:
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL

			CALL	SetFlashTimeout

WaitingForPulse:
			CLRWDT
; check line state
#if PIC16F84
			BTFSS	PORTB,_NOT_OH_In
#else
			BTFSS	GPIO,_NOT_OH_In
#endif
			GOTO	WaitingForPulse

GotUpperLevel:
; Pulse (high voltage) detected
			CALL	IncElapsedTime	; 7

			CALL	TimeoutCheck	; 13
			IORLW	0
			BTFSS	STATUS,Z
			GOTO	GotUpperLevel01
; In ElapsedTime>Timeout then we're here
; Disconnect the phone for 2 seconds

; Disconnect the phone from the line
#if PIC16F84
			BCF	RAMportB,_OH_Out
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BCF	RAM_GPIO,_OH_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL

			CALL	SetOffTimeout
DisconnectedState01:
			GOTO	$+1		; delay to ensure cycle=30 commands
			GOTO	$+1
			NOP
			CLRWDT
			CALL	IncElapsedTime	; 7
			CALL	TimeoutCheck	; 13
			IORLW	0
			BTFSS	STATUS,Z
			GOTO	DisconnectedState01
; In ElapsedTime>Timeout then we're here

			GOTO	WaitingForReceiverUp
GotUpperLevel01:
; check line state
#if PIC16F84
			BTFSS	PORTB,_NOT_OH_In
#else
			BTFSS	GPIO,_NOT_OH_In
#endif
			GOTO	WaitingForPulse00
			CLRWDT
			NOP
			GOTO	GotUpperLevel
			
;--------------------------------------------------------------------
SetFlashTimeout:
			MOVLW	HIGH	_DetectionInterval
			MOVWF	TimeoutH
			MOVLW	LOW	_DetectionInterval
			MOVWF	TimeoutL
			RETLW	0x00

;--------------------------------------------------------------------
SetOffTimeout:
			MOVLW	HIGH	_OffInterval
			MOVWF	TimeoutH
			MOVLW	LOW	_OffInterval
			MOVWF	TimeoutL
			RETLW	0x00

;--------------------------------------------------------------------
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCF	ElapsedTimeH,f
IE0:
			RETLW	0x00

;--------------------------------------------------------------------
; Timing: 13 commands (including CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare higher bytes
			MOVF	TimeoutH,W		;
			SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz1
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
Cmpr_notz:
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
Timeout:
			RETLW	0x00
TE_Exit:
			RETLW	0x01			; Timeout hasn't been reached
Cmpr_notz1:
			NOP
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
; Timeout
			RETLW	0x00

;--------------------------------------------------------------------
#if !PIC16F84
		ORG	0x3FF	; for 12C509A
;		ORG	0x1FF	; for 12C508A
; Place calibration value here
	movlw	0x88
; this address contains calibration value
; it should never be overwritten
#endif
		END

