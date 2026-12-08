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
;		CALL	PoliceSiren
		CALL	ThreeToneSiren
		CALL	ThreeToneSirenA
;		CALL	Delay
Begin1:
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
_Length3	EQU	.60000
_PeriodValue1	EQU	.45
_PeriodValue2	EQU	.25
_PeriodValue3	EQU	.15
ThreeToneSiren:
		MOVLW	_PeriodValue1
		MOVWF	Period
		MOVLW	HIGH _Length3
		MOVWF	LengthH
		MOVLW	LOW _Length3
		MOVWF	LengthL
		CALL	GenerateSingleTone

		MOVLW	_PeriodValue2
		MOVWF	Period
		CALL	GenerateSingleTone

		MOVLW	_PeriodValue3
		MOVWF	Period
		CALL	GenerateSingleTone
		RETURN

;--------------------------------------------------------------------
_LengthA3	EQU	.60000
_PeriodValueA1	EQU	.22
_PeriodValueA2	EQU	.13
_PeriodValueA3	EQU	.7
ThreeToneSirenA:
		MOVLW	_PeriodValueA1
		MOVWF	Period
		MOVLW	HIGH _LengthA3
		MOVWF	LengthH
		MOVLW	LOW _LengthA3
		MOVWF	LengthL
		CALL	GenerateSingleToneA

		MOVLW	_PeriodValueA2
		MOVWF	Period
		CALL	GenerateSingleToneA

		MOVLW	_PeriodValueA3
		MOVWF	Period
		CALL	GenerateSingleToneA
		RETURN

;--------------------------------------------------------------------
_HighPeriodValue	EQU	.15
_LowPeriodValue		EQU	.5
_Length2	EQU	.1500

PoliceSiren:
		MOVLW	_HighPeriodValue
		MOVWF	Period
		MOVLW	HIGH _Length2
		MOVWF	LengthH
		MOVLW	LOW _Length2
		MOVWF	LengthL
; low to high tone
PoliceSiren1:
		CALL	GenerateSingleToneA
		DECF	Period,w
		SUBLW	_LowPeriodValue
		BTFSC	STATUS,C
		GOTO	PoliceSiren2
		DECF	Period,f
		GOTO	PoliceSiren1
PoliceSiren2:
; high to low tone
PoliceSirenB1:
		CALL	GenerateSingleToneA
		INCF	Period,w
		SUBLW	_HighPeriodValue
		BTFSS	STATUS,C
		GOTO	PoliceSirenB2
		INCF	Period,f
		GOTO	PoliceSirenB1
PoliceSirenB2:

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
;		BCF	RAMportA,_Bit1
		CALL	UpdatePortA

		MOVF	Period,w
		MOVWF	PeriodTemp
GenerateSingleToneCycle1:
		DECFSZ	LengthTempL,f
		GOTO	GenerateSingleToneCycle1a
		MOVF	LengthTempH,f
		BTFSC	STATUS,Z
		GOTO	GenerateSingleToneFinish
		DECFSZ	LengthTempH,f
		GOTO	GenerateSingleToneCycle1b
		GOTO	GenerateSingleToneFinish
GenerateSingleToneCycle1a:
		NOP
		NOP
GenerateSingleToneCycle1b:
		DECFSZ	PeriodTemp,f
		GOTO	GenerateSingleToneCycle1

		BSF	RAMportA,_Bit0
;		BSF	RAMportA,_Bit1
		CALL	UpdatePortA

		MOVF	Period,w
		MOVWF	PeriodTemp
GenerateSingleToneCycle2:
		DECFSZ	LengthTempL,f
		GOTO	GenerateSingleToneCycle2a
		MOVF	LengthTempH,f
		BTFSC	STATUS,Z
		GOTO	GenerateSingleToneFinish
		DECFSZ	LengthTempH,f
		GOTO	GenerateSingleToneCycle2b
		GOTO	GenerateSingleToneFinish
GenerateSingleToneCycle2a:
		NOP
		NOP
GenerateSingleToneCycle2b:
		DECFSZ	PeriodTemp,f
		GOTO	GenerateSingleToneCycle2

		GOTO	GenerateSingleToneCycle
GenerateSingleToneFinish:		
		RETURN


;--------------------------------------------------------------------
; in: Freq, Length
GenerateSingleToneA:
#if DEBUG
		RETURN
#endif
		MOVF	LengthH,w
		MOVWF	LengthTempH
		MOVF	LengthL,w
		MOVWF	LengthTempL
GenerateSingleToneCycleA:
		BCF	RAMportA,_Bit0
		BSF	RAMportA,_Bit1
		CALL	UpdatePortA

		MOVF	Period,w
		MOVWF	PeriodTemp
GenerateSingleToneCycleA1:
		DECFSZ	LengthTempL,f
		GOTO	GenerateSingleToneCycleA1a
		MOVF	LengthTempH,f
		BTFSC	STATUS,Z
		GOTO	GenerateSingleToneFinishA
		DECFSZ	LengthTempH,f
		GOTO	GenerateSingleToneCycleA1b
		GOTO	GenerateSingleToneFinishA
GenerateSingleToneCycleA1a:
		NOP
		NOP
GenerateSingleToneCycleA1b:
		DECFSZ	PeriodTemp,f
		GOTO	GenerateSingleToneCycleA1

;---------
		BSF	RAMportA,_Bit0
		BSF	RAMportA,_Bit1
		CALL	UpdatePortA

		MOVF	Period,w
		MOVWF	PeriodTemp
GenerateSingleToneCycleA2:
		DECFSZ	LengthTempL,f
		GOTO	GenerateSingleToneCycleA2a
		MOVF	LengthTempH,f
		BTFSC	STATUS,Z
		GOTO	GenerateSingleToneFinishA
		DECFSZ	LengthTempH,f
		GOTO	GenerateSingleToneCycleA2b
		GOTO	GenerateSingleToneFinishA
GenerateSingleToneCycleA2a:
		NOP
		NOP
GenerateSingleToneCycleA2b:
		DECFSZ	PeriodTemp,f
		GOTO	GenerateSingleToneCycleA2

;---------
		BSF	RAMportA,_Bit0
		BCF	RAMportA,_Bit1
		CALL	UpdatePortA

		MOVF	Period,w
		MOVWF	PeriodTemp
GenerateSingleToneCycleA3:
		DECFSZ	LengthTempL,f
		GOTO	GenerateSingleToneCycleA3a
		MOVF	LengthTempH,f
		BTFSC	STATUS,Z
		GOTO	GenerateSingleToneFinishA
		DECFSZ	LengthTempH,f
		GOTO	GenerateSingleToneCycleA3b
		GOTO	GenerateSingleToneFinishA
GenerateSingleToneCycleA3a:
		NOP
		NOP
GenerateSingleToneCycleA3b:
		DECFSZ	PeriodTemp,f
		GOTO	GenerateSingleToneCycleA3
;---------
		BCF	RAMportA,_Bit0
		BCF	RAMportA,_Bit1
		CALL	UpdatePortA

		MOVF	Period,w
		MOVWF	PeriodTemp
GenerateSingleToneCycleA4:
		DECFSZ	LengthTempL,f
		GOTO	GenerateSingleToneCycleA4a
		MOVF	LengthTempH,f
		BTFSC	STATUS,Z
		GOTO	GenerateSingleToneFinishA
		DECFSZ	LengthTempH,f
		GOTO	GenerateSingleToneCycleA4b
		GOTO	GenerateSingleToneFinishA
GenerateSingleToneCycleA4a:
		NOP
		NOP
GenerateSingleToneCycleA4b:
		DECFSZ	PeriodTemp,f
		GOTO	GenerateSingleToneCycleA4


		GOTO	GenerateSingleToneCycleA
GenerateSingleToneFinishA:		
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

