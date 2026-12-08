; Date: 10-Sep-1999 Rev. A
;------------------- Project 'Telephone EAR' -------
; F=445 KHz
; 1 command=1 mks or 2.0 mks
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_ON & _PWRTE_ON & _XT_OSC
		TITLE	"Project 'Telephone EAR'"
		LIST P=16F84

		INCLUDE	"PicReg.equ"
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

TRUE	equ	1
FALSE	equ	0
#define DEBUG	FALSE

		ORG	0000h


		GOTO	Start		; 0000
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
		GOTO	Interrupt	; 0004

Interrupt:
		CLRF	INTCON
		RETFIE
;--------------------------------------------------------------------
Start:
#if DEBUG
#endif
		CALL	PowerOnInit
		CALL	PowerOnDelay
Start0:
;		CALL	AmberLEDon
;--------------------------------------------------------------------
; Main Cycle
Begin:
		CALL	Mic1_Off
		CALL	AmberLEDoff
		CLRWDT
;		CALL	LineCheck
		CALL	ButtonCheck
		ANDLW	1
		BTFSC	STATUS,Z
		GOTO	LowLineVoltage
; High Line Voltage
		CALL	GreenLEDoff
		CALL	TA_Off
		GOTO	Begin1
LowLineVoltage:
		CALL	GreenLEDon
		CALL	TA_On
Begin1:
		MOVLW	20h
		XORWF	RAMportB
		CALL	UpdatePortB
		GOTO	Begin

;--------------------------------------------------------------------
Mic1_On:
		BSF	RAMportB,_Mic1_On
		GOTO	UpdatePortB

;--------------------------------------------------------------------
Mic1_Off:
		BCF	RAMportB,_Mic1_On
		GOTO	UpdatePortB

;--------------------------------------------------------------------
TA_On:
		BSF	RAMportB,_TA
		GOTO	UpdatePortB

;--------------------------------------------------------------------
TA_Off:
		BCF	RAMportB,_TA
		GOTO	UpdatePortB

;--------------------------------------------------------------------
LineCheck:
		CLRW
		BTFSC	Port_A,_ULN
		ADDLW	1		; High voltage
		RETURN

;--------------------------------------------------------------------
ButtonCheck:
		CLRW
		BTFSC	Port_B,6
		ADDLW	1		; not pressed
		RETURN

;--------------------------------------------------------------------
AmberLEDon:
#if DEBUG
		RETURN
#endif
		BCF	RAMportA,_AmberLED
		GOTO	UpdatePortA

;--------------------------------------------------------------------
AmberLEDoff:
#if DEBUG
		RETURN
#endif
		BSF	RAMportA,_AmberLED
		GOTO	UpdatePortA

;--------------------------------------------------------------------
GreenLEDon:
#if DEBUG
		RETURN
#endif
		BSF	RAMportB,_GreenLED
		GOTO	UpdatePortB

;--------------------------------------------------------------------
GreenLEDoff:
#if DEBUG
		RETURN
#endif
		BCF	RAMportB,_GreenLED
		GOTO	UpdatePortB

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
		MOVWF	temp
		MOVF	RAMportA,w
		MOVWF	Port_A
		MOVF	temp,w
		RETURN

;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
		MOVWF	temp
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVF	temp,w
		RETURN

;--------------------------------------------------------------------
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
; set prescaler to WDT, set 1:128 prescaler rate
; 
;		MOVLW	B'10001111'
;		MOVLW	OPTIONREG
		BCF	STATUS,RP0
		MOVLW	0
		MOVWF	Port_A		; turn off everything
		MOVLW	B'00000000'
		MOVWF	Port_B		;
		RETURN

;--------------------------------------------------------------------
PowerOnDelay:
		MOVLW	.1
		MOVWF	DelayVal1
PowerOnDelay1:
		MOVLW	0ffh
		MOVWF	DelayVal0
PowerOnDelay2:
		CLRWDT
		DECFSZ	DelayVal0,f
		GOTO	PowerOnDelay2

		DECFSZ	DelayVal1,f
		GOTO	PowerOnDelay1
		RETURN

		END

