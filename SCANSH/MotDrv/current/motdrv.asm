; Date: 2003-0919
;------- Project 'Stepping Motor Driver' -------
; Status: initial

#define CLOCK	D'7372800'
#define	PIC16F628A	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F628A
#include <p16f628A.inc>        ; processor specific variable definitions
	__CONFIG _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF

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

			MOVLW	0x00
			MOVWF	StepNumber

			BSF	MotorFlags,_HighTorque
			BCF	MotorFlags,_Direction

		MOVLW	D'1'
		MOVWF	TimingValue

;--------------------------------------------------------------------
MainCycle:
			CLRWDT

		CALL	ButtonCheck
		BTFSS	STATUS,Z
		GOTO	MainCycle01
; button pressed - motor on

; check direction pin
		BCF	MotorFlags,_Direction
		BTFSS	PORTA,_MotorDirection
		BSF	MotorFlags,_Direction

		CALL	CurrentStep
		CALL	PhaseDelay
		GOTO	MainCycle
MainCycle01:
		CALL	MotorOff
			GOTO	MainCycle

;--------------------------------------------------------------------
; 10ms for testing
; in: TimingValue
PhaseDelay:
#if CLOCK !=D'7372800'
	ERROR "Needs corrections"
#endif
; 6ms * TimingValue
			MOVF	TimingValue,w
			MOVWF	temp
PhaseDelay00:
			MOVLW	D'55'	;D'30'	;*D'55'
			MOVWF	DelayVal01
PhaseDelay01:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			MOVLW	D'20'
			MOVWF	DelayVal02
PhaseDelay02:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal02,f
			GOTO	PhaseDelay02	; *10
			NOP

			DECFSZ	DelayVal01,f
			GOTO	PhaseDelay01	;

			DECFSZ	temp,f
			GOTO	PhaseDelay00
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
CurrentStep:
			MOVLW	_NumberOfStates
			SUBWF	StepNumber,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	BranchError		; C=0 if (-)
			MOVF	StepNumber,w
			MOVWF	Offset
; change step to the next according to direction
		CALL	NextStep
			MOVLW	LOW Branch_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Branch_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Branch_Table1:
_Step01			EQU	($-Branch_Table1)	;
			GOTO	Step01			; 0
_Step02			EQU	($-Branch_Table1)	;
			GOTO	Step02			; 1
_Step03			EQU	($-Branch_Table1)	;
			GOTO	Step03			; 2
_Step04			EQU	($-Branch_Table1)	;
			GOTO	Step04			; 3
BranchTable1_End	EQU	$
_NumberOfStates		EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
;			MOVLW	_BranchError	; error code
			GOTO	CriticalError
;--------------------------------------------------------------------
CriticalError:
			CALL	MotorOff
CriticalError01:
			CLRWDT
			GOTO	CriticalError01
;--------------------------------------------------------------------
; in: StepNumber
; in: MotorFlags,_Direction
NextStep:
			BTFSS	MotorFlags,_Direction
			GOTO	NextStepDown
; up
	INCF	StepNumber,f
	MOVF	StepNumber,w
	SUBLW	D'3'		; _max
	BTFSS	STATUS,C
	CLRF	StepNumber
			GOTO	NextStepRet
NextStepDown:
	DECF	StepNumber,f
	MOVF	StepNumber,w
	SUBLW	0xFF		;
	MOVLW	D'3'
	BTFSC	STATUS,Z
	MOVWF	StepNumber
			GOTO	NextStepRet
NextStepRet:
			RETURN

;--------------------------------------------------------------------
MotorOff:
			MOVLW	((1<<_PhaseA)|(1<<_PhaseB)|(1<<_PhaseC)|(1<<_PhaseD))^0xFF
			ANDWF	RAMportB,f
			GOTO	UpdatePortB
;--------------------------------------------------------------------
Step01:
			MOVLW	((1<<_PhaseA)|(1<<_PhaseB)|(1<<_PhaseC)|(1<<_PhaseD))^0xFF
			ANDWF	RAMportB,f
			MOVLW	(1<<_PhaseB)
			BTFSC	MotorFlags,_HighTorque
			IORLW	(1<<_PhaseD)
			IORWF	RAMportB,f
			GOTO	UpdatePortB
;--------------------------------------------------------------------
Step02:
			MOVLW	((1<<_PhaseA)|(1<<_PhaseB)|(1<<_PhaseC)|(1<<_PhaseD))^0xFF
			ANDWF	RAMportB,f
			MOVLW	(1<<_PhaseD)
			BTFSC	MotorFlags,_HighTorque
			IORLW	(1<<_PhaseA)
			IORWF	RAMportB,f
			GOTO	UpdatePortB
;--------------------------------------------------------------------
Step03:
			MOVLW	((1<<_PhaseA)|(1<<_PhaseB)|(1<<_PhaseC)|(1<<_PhaseD))^0xFF
			ANDWF	RAMportB,f
			MOVLW	(1<<_PhaseA)
			BTFSC	MotorFlags,_HighTorque
			IORLW	(1<<_PhaseC)
			IORWF	RAMportB,f
			GOTO	UpdatePortB
;--------------------------------------------------------------------
Step04:
			MOVLW	((1<<_PhaseA)|(1<<_PhaseB)|(1<<_PhaseC)|(1<<_PhaseD))^0xFF
			ANDWF	RAMportB,f
			MOVLW	(1<<_PhaseC)
			BTFSC	MotorFlags,_HighTorque
			IORLW	(1<<_PhaseB)
			IORWF	RAMportB,f
			GOTO	UpdatePortB

;--------------------------------------------------------------------
UpdatePortB:
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if button pressed
ButtonCheck:
			BCF	STATUS,Z
			BTFSS	PORTB,_NotButton
			BSF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F628A
; turn off comparators
				MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
				MOVWF	CMCON
#endif
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

			CLRF	PORTA		;
			CLRF	PORTB		;
			CLRF	RAMportA
			CLRF	RAMportB
			RETURN
;--------------------------------------------------------------------

			END
