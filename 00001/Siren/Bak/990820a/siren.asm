; Date: 20-Aug-1999 Rev. A
;------------------- Project 'Sound Siren' -------
; F=3.58MHz
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC
		TITLE	"Project 'Siren'"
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
		CALL	DisableInterrupts
		RETFIE
;--------------------------------------------------------------------
Start:
#if DEBUG
#endif
		CALL	PowerOnInit
;--------------------------------------------------------------------
; Main Cycle
Begin:
		CALL	PoliceSiren
;		CALL	Delay

		GOTO	Begin

;--------------------------------------------------------------------
Delay:
		MOVLW	0ffh
		MOVWF	temp
Dly:
		CALL	Dl1
		DECFSZ	temp,f
		GOTO	Dly
Dl1:
		NOP
		NOP
		NOP
		NOP
		RETURN

;--------------------------------------------------------------------
_HighPeriodValue	EQU	.40
_LowPeriodValue		EQU	.8

PoliceSiren:
		MOVLW	_HighPeriodValue
		MOVWF	Period
		MOVLW	HIGH _Length2
		MOVWF	LengthH
		MOVLW	LOW _Length2
		MOVWF	LengthL
; low to high tone
PoliceSiren1:
		CALL	GenerateSingleTone
		DECF	Period,w
		SUBLW	_LowPeriodValue
		BTFSC	STATUS,C
		GOTO	PoliceSiren2
		DECF	Period,f
		GOTO	PoliceSiren1
PoliceSiren2:
; high to low tone
PoliceSirenB1:
		CALL	GenerateSingleTone
		INCF	Period,w
		SUBLW	_HighPeriodValue
		BTFSS	STATUS,C
		GOTO	PoliceSirenB2
		INCF	Period,f
		GOTO	PoliceSirenB1
PoliceSirenB2:

		RETURN

;--------------------------------------------------------------------
GenerateTone:


		RETURN


;--------------------------------------------------------------------
; in: Freq, Length
GenerateSingleTone:
#if DEBUG
		RETURN
#endif
		MOVF	LengthH,w
		MOVWF	LengthTempH
		MOVF	LengthL,w
		MOVWF	LengthTempL
GenerateSingleToneCycle:
		BCF	RAMportA,_Bit0
		BCF	RAMportA,_Bit0
		CALL	UpdatePortA

		MOVF	Period,w
		MOVWF	PeriodTemp
GenerateSingleToneCycle1:
		DECFSZ	LengthTempL,f
		GOTO	Next0
		MOVF	LengthTempH,f
		BTFSC	STATUS,Z
		GOTO	Finished
		DECFSZ	LengthTempH,f
		GOTO	Next1
		GOTO	Finished
Next0:
		NOP
		NOP
Next1:

		DECFSZ	PeriodTemp,f
		GOTO	GenerateSingleToneCycle1

		BSF	RAMportA,_Bit0
		BSF	RAMportA,_Bit0
		CALL	UpdatePortA

		MOVF	Period,w
		MOVWF	PeriodTemp
GenerateSingleToneCycle2:
		DECFSZ	LengthTempL,f
		GOTO	NextB0
		MOVF	LengthTempH,f
		BTFSC	STATUS,Z
		GOTO	Finished
		DECFSZ	LengthTempH,f
		GOTO	NextB1
		GOTO	Finished
NextB0:
		NOP
		NOP
NextB1:
		DECFSZ	PeriodTemp,f
		GOTO	GenerateSingleToneCycle2

		GOTO	GenerateSingleToneCycle
Finished:		
		RETURN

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
		BCF	STATUS,RP0
		CLRF	Port_A		; turn off everything
		CLRF	Port_B		;
		RETURN

;------------------- Disable Interrupts -----------------------
DisableInterrupts:
		CLRF	INTCON
		MOVF	INTCON,f		; check for zero
		BTFSS	STATUS,Z
		GOTO	DisableInterrupts
		RETURN

		END

