; Date: 19-May-2002 Rev. A
; <SM_ALRM Project>
;--------- Project 'Simple alarm using Siemens C35i cell phone' ---------
;
; Status: initial

; Schematics: 

; F=4.00MHz 
; 1 command=1 mks
#define CLOCK D'4000000'

#define DEBUG	0
#define DEBUG1	0


			TITLE	"Project"

			LIST P=16F628
#include <p16F628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF & _LVP_OFF

			INCLUDE	"const.asm"
			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"

			ORG	0x0000
Boot:
			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0000
			ORG	0x0004
			GOTO	IntHandle
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	Init
;--------------------------------------------------------------------
; set initial state
			CALL	SetInitState
; Main Cycle
MainProcess:
; Fixed timing: 25 cycles - not including workload timing
			CLRWDT
			CALL	Branch		;
			GOTO	$+1
			GOTO	$+1
			GOTO	MainProcess

;--------------------------------------------------------------------
; Fixed Timing: 14 cycles (Not incl. CALL)
Branch:
			MOVLW	_NumberOfStates
			SUBWF	State,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	BranchError		; C=0 if (-)
			MOVF	State,w
			MOVWF	Offset

			MOVLW	LOW Branch_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Branch_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Branch_Table1:
_Init			EQU	0x00
			GOTO	InitState		; 0
_DisarmedState		EQU	0x01
			GOTO	DisarmedState		; 2
_PreArmedState		EQU	0x02
			GOTO	PreArmedState		; 2
_ArmedState		EQU	0x03
			GOTO	ArmedState		; 2
_AlarmState		EQU	0x04
			GOTO	AlarmState		; 2
_PanicState		EQU	0x05
			GOTO	PanicState		; 
_ManualOffState		EQU	0x06
			GOTO	ManualOffState		; 
_ErrorState		EQU	0x07
			GOTO	ErrorState		; 
BranchTable1_End	EQU	$
_NumberOfStates		EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
			MOVLW	_BranchError	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
SetInitState:
			MOVLW	_Init
			CALL	SetState
			RETURN

;--------------------------------------------------------------------
SetState:
			MOVWF	State
			RETURN

;--------------------------------------------------------------------
InitState:
; change state
			MOVLW	_PreArmedState
			GOTO	SetState
;--------------------------------------------------------------------
PreArmedState:
			RETURN
;--------------------------------------------------------------------
ArmedState:
			RETURN
;--------------------------------------------------------------------
AlarmState:
			RETURN
;--------------------------------------------------------------------
PanicState:
			RETURN
;--------------------------------------------------------------------
ManualOffState:
			RETURN
;--------------------------------------------------------------------
DisarmedState:
			RETURN
;--------------------------------------------------------------------
ErrorState:
			RETURN

;--------------------------------------------------------------------
Init:
			RETURN
;--------------------------------------------------------------------
CriticalError:
			GOTO	CriticalError

;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON
			CLRF	PORTA
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON

			BSF	STATUS,RP0	; select bank 1

; interrupt on falling edge 
			MOVLW	(1<<NOT_RBPU)|(1<<T0SE)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)	;|(1<<INTEDG)
			MOVWF	OPTION_REG & 0x7F

			MOVLW	_Init_A
			MOVWF	PORTA		; TRISA
			MOVLW	_Init_B
			MOVWF	PORTB		; TRISB
			BCF	STATUS,RP0	; select bank 0

			RETURN
;--------------------------------------------------------------------
#if CLOCK!=D'4000000'
	ERROR
#endif
Delay10mks:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			RETURN
;--------------------------------------------------------------------
Delay100mks:
			CALL	Delay10mks
Delay97mks:
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks

			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			GOTO	Delay10mks
;--------------------------------------------------------------------
Delay1ms:
			MOVLW	D'100'
			MOVWF	DelayTemp1
Delay1ms01:
			CALL	Delay97mks
			DECFSZ	DelayTemp1,f
			GOTO	Delay1ms01

			END

