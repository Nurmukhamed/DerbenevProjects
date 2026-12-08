; Date: 2003-0622
;------- Project 'TIMER001' -------
; Status: initial

#define CLOCK	D'7372800'
#define	PIC16F819	1
#define DEBUG	0


				TITLE	"PROJECT"
				LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _MCLR_OFF & _PWRTE_ON & _WDT_ON & _HS_OSC & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON
;	__CONFIG _CP_ALL & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _LP_OSC & _MCLRE_ON & _LVP_OFF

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
#if 0
		MOVLW	0x07
		MOVWF	RT_CounterH
		MOVLW	0xFF
		MOVWF	RT_CounterL
aaa:
		CLRWDT
		CALL	IncRT
		goto	aaa
#endif

				CALL	SetInitState
;--------------------------------------------------------------------
#if CLOCK!=D'7372800'
	ERROR	"Unsupported clock speed"
#else
; 1 program loop should be 4096 cycles (1/256th of a second)
; in Countdown mode
#endif
MainCycle:
				CLRWDT
				CALL	Branch
				GOTO	MainCycle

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
_InitState			EQU	0x00
				GOTO	InitState		; 0
_WaitStartState			EQU	0x01
				GOTO	WaitStartState		; 1
_CountdownState			EQU	0x02
				GOTO	CountdownState		; 2
_AutoStopState			EQU	0x03
				GOTO	AutoStopState		; 3
_ManualStopState		EQU	0x04
				GOTO	ManualStopState		; 4
BranchTable1_End		EQU	$
_NumberOfStates			EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
				MOVLW	_BranchError	; error code
				GOTO	CriticalError

;--------------------------------------------------------------------
SetInitState:
				MOVLW	_InitState
;--------------------------------------------------------------------
SetState:
				MOVWF	State
				RETURN
;--------------------------------------------------------------------
InitState:
				MOVLW	_DefaultMinutesValue
				MOVWF	MinutesValue
;
				CALL	InitButtons
				BCF	Flag,_SetupButtonEntry
; change state
				MOVLW	_WaitStartState
				CALL	SetState
				RETURN
;--------------------------------------------------------------------
WaitStartState:
			CALL	CheckSetupButton
; Process Setup Button
			BTFSS	Button2_Flags,_ButtonCurrentlyPressed
			BCF	Flag,_SetupButtonEntry

			BTFSS	Button2_Flags,_ButtonCurrentlyPressed
			GOTO	SB_01
			BTFSC	Flag,_SetupButtonEntry
			GOTO	SB_02
; single press detected here
; change direction
			MOVLW	(1<<_DirectionUp)
			XORWF	Flag,f
			CALL	IncMinutesValue
			BSF	Flag,_SetupButtonEntry
SB_02:
			BTFSS	Button2_Flags,_ButtonTimeout
			GOTO	SB_01
; long press detected
			BCF	Button2_Flags,_ButtonTimeout
			CALL	ClearSetupButtonCounter
; inc/dec accordingly
			BTFSS	Flag,_DirectionUp
			CALL	IncMinutesValue
			BTFSC	Flag,_DirectionUp
			CALL	DecMinutesValue
SB_01:
			CALL	CheckStartButton
; Process Start Button
			BTFSS	Button0_Flags,_ButtonCurrentlyPressed
			GOTO	SB_03
; clear elapsed time
			CALL	ResetTime
; set initial time
			MOVF	MinutesValue,w
			MOVWF	TimerMinutes
			BCF	Flag,_MinutesUpdated
; change state
			MOVLW	_CountdownState
			CALL	SetState
SB_03:
				MOVF	MinutesValue,w
				CALL	SetScreenHex

				CALL	LED_Refresh	; 50

				RETURN
;--------------------------------------------------------------------
CountdownState:
				CLRWDT

				CALL	CheckStopButton
; Process Stop Button
				BTFSS	Button1_Flags,_ButtonCurrentlyPressed
				GOTO	CountdownState03
; clear elapsed time
				CALL	ResetTime
				CALL	InitButtons
; change state
				MOVLW	_ManualStopState
				CALL	SetState
				GOTO	CountdownStateRet
CountdownState03:
				CALL	IncRT		; 105
; update time if needed
; < begin Timing: 38
				BTFSS	Flag,_MinutesUpdated
				GOTO	CountdownState01
; 
				BCF	Flag,_MinutesUpdated
				MOVF	TimerMinutes,w
				CALL	DecBCD			; 31
				MOVWF	TimerMinutes
				GOTO	CountdownState02
CountdownState01:
				CALL	DelayN33
				GOTO	CountdownState02
CountdownState02:
; > end
				MOVF	TimerMinutes,w
				CALL	SetScreenHex

; update decimal point
				BSF	Digit0,_NotSegH
				MOVF	RT_CounterH,w
				SUBLW	0x04
				BTFSS	STATUS,C
				BCF	Digit0,_NotSegH	; 0,1,2,3
; check if time is up
				MOVF	TimerMinutes,w
				BTFSS	STATUS,Z
				GOTO	CountdownState05
; change state
				CALL	InitButtons
				MOVLW	_AutoStopState
				CALL	SetState
CountdownState05:

				CALL	LED_Refresh	; 50
CountdownStateRet:
		 		RETURN
;--------------------------------------------------------------------
; increment time (RT_CounterL, RT_CounterH, BCD_Seconds, BCD_Minutes)
; out: Flag,_MinutesUpdated; Flag,_SecondsUpdated (only set if needed)
; Timing: 105
IncRT:
; 256*8*512=1048576 for 1 sec
				INCF	RT_CounterL,f
				MOVLW	0x00		; 256
				SUBWF	RT_CounterL,w
				BTFSC	STATUS,Z
				INCF	RT_CounterH,f
				MOVF	RT_CounterH,w
				SUBLW	0x08		; 8
				BTFSC	STATUS,Z
				CLRF	RT_CounterH
; check counters
				MOVF	RT_CounterL,w
				IORWF	RT_CounterH,w
				BTFSS	STATUS,Z		; n14
				GOTO	IncRT_00
; inc elapsed time
				BSF	Flag,_SecondsUpdated
				MOVF	BCD_Seconds,w
				CALL	IncBCD		; 36
				MOVWF	BCD_Seconds
				SUBLW	0x60
				BTFSS	STATUS,Z
				GOTO	IncRT_01
				CLRF	BCD_Seconds
; inc minutes
				BSF	Flag,_MinutesUpdated
				MOVF	BCD_Minutes,w
				CALL	IncBCD		; 36
				MOVWF	BCD_Minutes
				SUBLW	0x60
				BTFSS	STATUS,Z
				GOTO	IncRT_03
				CLRF	BCD_Minutes
				GOTO	IncRT_04
IncRT_01:
				GOTO	$+1
				CALL	DelayN39
				GOTO	$+1
IncRT_03:
				GOTO	IncRT_04
; no update time
IncRT_00:
				NOP
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				CALL	DelayN39
				CALL	DelayN39
				GOTO	IncRT_04
IncRT_04:
				RETURN
;--------------------------------------------------------------------
AutoStopState:
				CALL	CheckStartButton
; Process Start Button
				BTFSS	Button0_Flags,_ButtonCurrentlyPressed
				GOTO	AutoStopState01
AutoStopState00:
; clear elapsed time
				CALL	ResetTime
				CALL	InitButtons
; change state
				MOVLW	_WaitStartState
				CALL	SetState
				GOTO	AutoStopStateRet
AutoStopState01:
;--------------------------------------------------------------------
				CALL	CheckStopButton
; Process Stop Button
				BTFSC	Button1_Flags,_ButtonCurrentlyPressed
				GOTO	AutoStopState00
;--------------------------------------------------------------------
				CALL	CheckSetupButton
; Process Setup Button
				BTFSC	Button2_Flags,_ButtonCurrentlyPressed
				GOTO	AutoStopState00

				CALL	LED_Refresh	; 50
AutoStopStateRet:
				RETURN
;--------------------------------------------------------------------
ManualStopState:
				CALL	CheckStopButton
; Process Stop Button
				BTFSS	Button1_Flags,_ButtonReleased
				GOTO	ManualStopState01
; clear elapsed time
				CALL	ResetTime

				CALL	InitButtons
; change state
				MOVLW	_WaitStartState
				CALL	SetState
				GOTO	ManualStopStateRet
ManualStopState01:

				CALL	LED_Refresh	; 50
ManualStopStateRet:
				RETURN

;--------------------------------------------------------------------
IncMinutesValue:
				MOVF	MinutesValue,w
				CALL	IncBCD
				MOVWF	MinutesValue
				RETURN
;--------------------------------------------------------------------
DecMinutesValue:
				MOVF	MinutesValue,w
				CALL	DecBCD
				MOVWF	MinutesValue
				RETURN

;--------------------------------------------------------------------
#include			"bcd_msc.asm"

;--------------------------------------------------------------------
#include			"butt_one.asm"

;--------------------------------------------------------------------
InitButtons:
				CALL	InitStartButton
				CALL	InitStopButton
				CALL	InitSetupButton
				RETURN
;--------------------------------------------------------------------
IntHandle:
				CLRF	INTCON
				RETFIE

;--------------------------------------------------------------------
ResetTime:
				CLRF	BCD_Minutes
				CLRF	BCD_Seconds
				CLRF	RT_CounterH
				CLRF	RT_CounterL
				RETURN

;--------------------------------------------------------------------
; in: W: value
; out: Digit1 (High), Digit0 (Low)
SetScreenHex:
				MOVWF	HexValue
				SWAPF	HexValue,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit1
				MOVF	HexValue,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit0
				MOVF	HexValue,w	; restore w
				RETURN

;--------------------------------------------------------------------
CriticalError:
				MOVWF	ErrorCode

				SWAPF	ErrorCode,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit1
				MOVF	ErrorCode,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit0
CriticalError01:
				CLRWDT
				CALL	LED_Refresh
				GOTO	CriticalError01

;--------------------------------------------------------------------
#include	"led7seg.asm"
;--------------------------------------------------------------------
;#include	"refresh.asm"
;--------------------------------------------------------------------
;LED_RefreshSample:
;			CALL	LED_Refresh
;			GOTO	LED_RefreshSample

;--------------------------------------------------------------------
; Used memory:
; RefreshCounter

;--------------------------------------------------------------------
_MaxRefreshValue		EQU	0x1	; 0,1
; initialize counter
				CLRF	RefreshCounter
;--------------------------------------------------------------------
; Timing: 50
LED_Refresh:
				INCF	RefreshCounter,w
				SUBLW	_MaxRefreshValue
				BTFSS	STATUS,C
				MOVLW	_MaxRefreshValue
				SUBLW	_MaxRefreshValue
				MOVWF	RefreshCounter

				ADDLW	LOW RefreshTable
				MOVWF	Offset
				MOVLW	HIGH RefreshTable
				BTFSC	STATUS,C
				ADDLW	1
				MOVWF	PCLATH
				MOVF	Offset,w		
				MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
RefreshTable:
; deselect all
				GOTO	Refresh0
				GOTO	Refresh1
RefreshTableEnd:
;--------------------------------------------------------------------
Refresh0:
; deselect all
				MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)
				IORWF	RAMportA,f
				CALL	UpdatePortA
; update digit
				MOVF	Digit0,w
				MOVWF	RAMportB
				CALL	UpdatePortB
; select
				BCF	RAMportA,_NotSelect0
				CALL	UpdatePortA
				RETURN
;--------------------------------------------------------------------
Refresh1:
; deselect all
				MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)
				IORWF	RAMportA,f
				CALL	UpdatePortA
; update digit
				MOVF	Digit1,w
				MOVWF	RAMportB
				CALL	UpdatePortB
; select
				BCF	RAMportA,_NotSelect1
				CALL	UpdatePortA
				RETURN

;--------------------------------------------------------------------
; Timing: 8
UpdatePortA:
				MOVWF	RAMportAtemp
				MOVF	RAMportA,w
				MOVWF	PORTA
				MOVF	RAMportAtemp,w
				RETURN
;--------------------------------------------------------------------
; Timing: 8
UpdatePortB:
				MOVWF	RAMportBtemp
				MOVF	RAMportB,w
				MOVWF	PORTB
				MOVF	RAMportBtemp,w
				RETURN
;--------------------------------------------------------------------
PowerOnInit:
; init ports
				MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)
				MOVWF	RAMportA
				MOVWF	PORTA
				MOVLW	(1<<_NotSegA)|(1<<_NotSegB)|(1<<_NotSegC)|(1<<_NotSegD)|(1<<_NotSegE)|(1<<_NotSegF)|(1<<_NotSegG)|(1<<_NotSegH)
				MOVWF	RAMportB
				MOVWF	PORTB
; Set Bank 0 (00h-7fh)
				BCF	STATUS,RP1
				BCF	STATUS,RP0
#if PIC16F819
; Set PORTA to digital operations
				BSF	STATUS,RP0
				MOVLW	(1<<ADFM)|(1<<PCFG2)|(1<<PCFG1)
				MOVWF	ADCON1	& 0x7F
				BCF	STATUS,RP0
#endif
; Set Bank 1 (80h -ffh)
				BSF	STATUS,RP0
				MOVLW	_Init_A
				MOVWF	PORTA	; TRISA		; Set data direction for PORTA
				MOVLW	_Init_B
				MOVWF	PORTB	; TRISB		; Set data direction for PORTB
				BCF	STATUS,RP0
				RETURN
;--------------------------------------------------------------------

				END
