; Date: 19-Dec-2000 Rev. A
;
;------------------- Project '3 Lights flasher' ---------------
;
; F=4 MHz
; 1 command=1 mks or 2 mks

TRUE	equ	1
FALSE	equ	0

#define DEBUG		0 ;FALSE 	; TRUE	; removes delay

		TITLE	"Project"

		LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ON & _WDT_ON & _PWRTE_ON & _XT_OSC

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"


		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0002
		NOP			; 0002
		NOP			; 0003
		GOTO	Interrupt	; 0004
;--------------------------------------------------------------------
Interrupt:
		CLRF	INTCON
		RETFIE

;--------------------------------------------------------------------
Start:
 		CALL	PowerOnInit

;--------------------------------------------------------------------
; Main Cycle
Begin:
		CALL	Init

Begin0:
		CLRWDT
; 00
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	D'5'
		CALL	Proc
; 01
		MOVLW	0x01
		MOVWF	WrkR0
		MOVLW	D'5'
		CALL	Proc

; 02
		MOVLW	0x03
		MOVWF	WrkR0
		MOVLW	D'5'
		CALL	Proc

; 03
		MOVLW	0x07
		MOVWF	WrkR0
		MOVLW	D'20'
		CALL	Proc

		GOTO	Begin0

;--------------------------------------------------------------------
Proc1:
		MOVLW	.1
Proc:
		MOVWF	DelayValue
		CALL	UpdateOutput
		CALL	Delay
		RETURN

;--------------------------------------------------------------------
UpdateOutput:
#if DEBUG
		RETURN
#endif
; wait for zero voltage on the line
UpdateOutputZ:
		CLRWDT
		BTFSC	PORTB,_Voltage
		GOTO	UpdateOutputZ

; set data for reg0
		MOVF	WrkR0,w
;		MOVWF	RAMportA
		MOVWF	PORTA
		RETURN
		
;--------------------------------------------------------------------
Init:
; Initialize variables
		RETURN

;--------------------------------------------------------------------
PowerOnInit:
; Set Page 0
;		BCF	STATUS,RP0	; this seems to be unnecessary

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	PORTA		; Set data direction for PORTA
		MOVLW	_Init_B
		MOVWF	PORTB		; Set data direction for PORTB
		BCF	STATUS,RP0

; set prescaler to WDT, set 1:128 prescaler rate
; 
		CLRWDT
		CLRF	TMR0
		MOVLW	B'1000000'|(1<<PSA)+(1<<PS0)+(1<<PS1)+(1<<PS2)
		MOVLW	OPTION_REG
		CLRF	PORTA		; 
		CLRF	PORTB		; turn off everything
		RETURN

;--------------------------------------------------------------------
Delay:
#if !DEBUG
; Delay nn*100ms
		MOVF	DelayValue,w
		MOVWF	DelayVal
DelayS1:
; Delay100ms
		MOVLW	.100
		MOVWF	DelayInt
DelayS2:
		MOVLW	.100
		MOVWF	Delay1
Delay100ms01:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		CLRWDT
		DECFSZ	Delay1,f
		GOTO	Delay100ms01	; 10mks for one cycle

		DECFSZ	DelayInt,f
		GOTO	DelayS2

		DECFSZ	DelayVal,f
		GOTO	DelayS1
#else
		CLRWDT
#endif
		RETURN

;--------------------------------------------------------------------
		END

