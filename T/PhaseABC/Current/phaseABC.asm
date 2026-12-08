; Date: 15-Sep-2001 Rev. A
;--------- 3-Phase pulse generator ---------
; 
; Status: seems OK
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
	__CONFIG   _CP_ON & _WDT_ON & _PWRTE_ON & _XT_OSC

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
			BTFSC	Flag,_Inverted
			XORLW	(1<<_A0)|(1<<_A1)|(1<<_B0)|(1<<_B1)|(1<<_C0)|(1<<_C1)
			MOVWF	RAMportB

			CALL	UpdatePortB	; 5+3
;
			CALL	Delay31
			GOTO	$+1
; #1
			MOVLW	(1<<_RedLED)|(1<<_INT)
			ANDWF	RAMportB,w
			IORLW	(1<<_A0)|(1<<_C1)
			BTFSC	Flag,_Inverted
			XORLW	(1<<_A0)|(1<<_A1)|(1<<_B0)|(1<<_B1)|(1<<_C0)|(1<<_C1)
			MOVWF	RAMportB
			CALL	UpdatePortB	; 5+3
;
			CALL	Delay31
			GOTO	$+1
; #2
			MOVLW	(1<<_RedLED)|(1<<_INT)
			ANDWF	RAMportB,w
			IORLW	(1<<_B0)|(1<<_C1)
			BTFSC	Flag,_Inverted
			XORLW	(1<<_A0)|(1<<_A1)|(1<<_B0)|(1<<_B1)|(1<<_C0)|(1<<_C1)
			MOVWF	RAMportB
			CALL	UpdatePortB	; 5+3
;
			CALL	Delay31
			GOTO	$+1
; #3
			MOVLW	(1<<_RedLED)|(1<<_INT)
			ANDWF	RAMportB,w
			IORLW	(1<<_A1)|(1<<_B0)
			BTFSC	Flag,_Inverted
			XORLW	(1<<_A0)|(1<<_A1)|(1<<_B0)|(1<<_B1)|(1<<_C0)|(1<<_C1)
			MOVWF	RAMportB
			CALL	UpdatePortB	; 5+3
;
			CALL	Delay31
			GOTO	$+1
; #4
			MOVLW	(1<<_RedLED)|(1<<_INT)
			ANDWF	RAMportB,w
			IORLW	(1<<_A1)|(1<<_C0)
			BTFSC	Flag,_Inverted
			XORLW	(1<<_A0)|(1<<_A1)|(1<<_B0)|(1<<_B1)|(1<<_C0)|(1<<_C1)
			MOVWF	RAMportB
			CALL	UpdatePortB	; 5+3
;
			CALL	Delay31
			GOTO	$+1
; #5
			MOVLW	(1<<_RedLED)|(1<<_INT)
			ANDWF	RAMportB,w
			IORLW	(1<<_B1)|(1<<_C0)
			BTFSC	Flag,_Inverted
			XORLW	(1<<_A0)|(1<<_A1)|(1<<_B0)|(1<<_B1)|(1<<_C0)|(1<<_C1)
			MOVWF	RAMportB
			CALL	UpdatePortB	; 5+3
;
			CALL	Delay31
			GOTO	MainProcess

;--------------------------------------------------------------------
Delay31:
			DECFSZ	LED_CounterL,f
			GOTO	Delay31a
			NOP
; change LED status
			MOVLW	_LED_FlashConst
			MOVWF	LED_CounterL

			MOVLW	(1<<_RedLED)
			XORWF	RAMportB,f
			CALL	UpdatePortB	; 8
Delay31b:
#if 1
			BTFSS	PORTB,_INT
			BCF	Flag,_Inverted
			BTFSC	PORTB,_INT
			BSF	Flag,_Inverted
#else
			GOTO	$+1
			GOTO	$+1
#endif
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			NOP
			GOTO	Delay31Ret
Delay31a:
			BTFSS	PORTA,_NotBlock
			GOTO	Block_ALL
Delay31c:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	Delay31b
Block_ALL:
			CLRWDT
; turn everything off
			BTFSS	PORTB,_INT
			BCF	Flag,_Inverted
			BTFSC	PORTB,_INT
			BSF	Flag,_Inverted

			MOVLW	(1<<_RedLED)
			BTFSC	Flag,_Inverted
			XORLW	(1<<_A0)|(1<<_A1)|(1<<_B0)|(1<<_B1)|(1<<_C0)|(1<<_C1)
			MOVWF	RAMportB
			MOVWF	PORTB
			GOTO	Delay31a
Delay31Ret:
			RETURN

;--------------------------------------------------------------------
Init:
			CLRF	RAMportA
			CALL	UpdatePortA

; turn everything off
			BTFSS	PORTB,_INT
			BCF	Flag,_Inverted
			BTFSC	PORTB,_INT
			BSF	Flag,_Inverted

			MOVLW	0x00
			BTFSC	Flag,_Inverted
			XORLW	(1<<_A0)|(1<<_A1)|(1<<_B0)|(1<<_B1)|(1<<_C0)|(1<<_C1)
			MOVWF	RAMportB
			MOVWF	PORTB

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

