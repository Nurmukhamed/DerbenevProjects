; Date: 2004-0521A
;------- Project 'Pavel003' -------
; Status: initial

#define CLOCK	D'4000000'
#define	PIC16F870	1
#define DEBUG	0


			TITLE	"PROJECT"

			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _XT_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

#include		"ram.asm"
#include		"pins.asm"
#include		"const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
#include		"butt_one.asm"
#include		"led7seg.asm"
#include		"refresh.asm"
#include		"bcd_msc.asm"
#include		"eeprom.asm"
;--------------------------------------------------------------------
Start:
				CALL	PowerOnInit
				CALL	Init
; set initial state
				MOVLW	_InitState
				MOVWF	State
#if 1
; TEST
		MOVLW	0x01
		MOVWF	TimeMinutes
		MOVLW	0x30
		MOVWF	TimeSeconds
aaa:
		CLRWDT
		CALL	DecTime
		GOTO	aaa
#endif

;--------------------------------------------------------------------
MainCycle:
				CLRWDT
				CALL	Branch		; 217 in RunningState
				CALL	LED_Refresh	; ??
#if 0
;<< Timing: 191
				INCF	CycleCounter,f
				MOVLW	D'10'		; resolution is 0.01sec =0.001*1-
				SUBWF	CycleCounter,w
				BTFSS	STATUS,Z
				GOTO	MainCycle00
				CLRF	CycleCounter
; Check if Running
				MOVLW	_RunningState
				SUBWF	State,w
				BTFSS	STATUS,Z
				GOTO	MainCycle01
				NOP
				CALL	IncTime			; 178
				GOTO	MainCycle02
MainCycle00:
				NOP
				GOTO	$+1
				GOTO	$+1
MainCycle01:
				CALL	NoIncTime		; 178
				GOTO	MainCycle02
MainCycle02:
;>>

			CALL	Delay533
#endif
				GOTO	MainCycle

;--------------------------------------------------------------------
; Timing: 48 (incl. CALL)
DecTime:
				MOVF	TimeSeconds,w
				BTFSC	STATUS,Z
				GOTO	DecTime00
; 
				CALL	DecBCD	; 31
				MOVWF	TimeSeconds
				GOTO	DecTimeRet02
; Decrement minutes
DecTime00:
				MOVF	TimeMinutes,w
				BTFSC	STATUS,Z
				GOTO	DecTime01
; Set Seconds to 0x59
				MOVLW	0x59
				MOVWF	TimeSeconds

				MOVF	TimeMinutes,w
				CALL	DecBCD	; 31
				MOVWF	TimeMinutes
				GOTO	DecTimeRet
; Do nothing if 00:00
DecTime01:
; dummy routine
				MOVLW	0x01
				CALL	DecBCD	; 31
				GOTO	DecTimeRet01
DecTimeRet:
				RETURN
DecTimeRet02:
				GOTO	$+1
				GOTO	$+1
				NOP
DecTimeRet01:
				GOTO	DecTimeRet
;--------------------------------------------------------------------
; Fixed Timing: 17 cycles (including CALL)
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
_InitState			EQU	0x00
				GOTO	InitState		; 0
_WaitStartState			EQU	0x01
				GOTO	WaitStartState		; 1
_RunningState			EQU	0x02
				GOTO	RunningState		; 2
_AutoStoppedState			EQU	0x03
				GOTO	AutoStoppedState	; 3
_ManualStoppedState		EQU	0x04
				GOTO	ManualStoppedState	; 4
BranchTable1_End		EQU	$
_NumberOfStates			EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
				MOVLW	_BranchError	; error code
				GOTO	CriticalError
;--------------------------------------------------------------------
InitState:
; read initial time from EEPROM
; $$$
	MOVLW	0x00
	MOVWF	TimeMinutes
	MOVWF	TimeSeconds
				RETURN
;--------------------------------------------------------------------
WaitStartState:
				RETURN
;--------------------------------------------------------------------
RunningState:
				RETURN
;--------------------------------------------------------------------
AutoStoppedState:
				RETURN
;--------------------------------------------------------------------
ManualStoppedState:
				RETURN
;--------------------------------------------------------------------
SetState:
				MOVWF	State
				RETURN

;--------------------------------------------------------------------
Init:
			CALL	InitPlusButton
			CALL	InitMinusButton
			CALL	InitStopButton
			CALL	InitLeftButton
			CALL	InitRightButton
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
; display error code
CriticalError:
; $$$
			MOVWF	ErrorCode
			GOTO	CriticalError

;--------------------------------------------------------------------
UpdatePortC:
			MOVF	RAMportC,w
			MOVWF	PORTC
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1 & 0x7F

; initialize ports
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

			MOVLW	0x00
			MOVWF	RAMportA
			MOVWF	PORTA

			MOVLW	0x00
			MOVWF	RAMportB
			MOVWF	PORTB

			MOVLW	0x00
			MOVWF	RAMportC
			MOVWF	PORTC
; initialize variables

			RETURN

;--------------------------------------------------------------------
			END
