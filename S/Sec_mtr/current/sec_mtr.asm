; Date: 03-Aug-2003
;------- Project 'SEC_MTR' -------
; Status: somewhat functional

#define CLOCK	D'4000000'
#define	PIC16F628	1
#define DEBUG	0


		TITLE	"PROJECT"
		LIST P=16F628A
#include <p16f628A.inc>        ; processor specific variable definitions
	__CONFIG _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF & _LVP_OFF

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
		MOVLW	_InitState
		CALL	SetState
#if 0
aa0:
	CLRWDT
	CALL	Branch
	GOTO	aa0

	MOVLW	_ShowSecondsH
	MOVWF	Mode
	CALL	ResetTime
aaa:
	CLRWDT
	CALL	SetScreenM
	goto	aaa

	CALL	IncTime

	MOVF	BCD_Seconds,w
	ANDLW	0x0F
	CALL	LED_DisplayDigit
	MOVWF	Digit0

	SWAPF	BCD_Seconds,w
	ANDLW	0x0F
	CALL	LED_DisplayDigit
	MOVWF	Digit1

	MOVF	BCD_Minutes,w
	ANDLW	0x0F
	CALL	LED_DisplayDigit
	MOVWF	Digit2

	SWAPF	BCD_Minutes,w
	ANDLW	0x0F
	CALL	LED_DisplayDigit
	MOVWF	Digit3

		CALL	HW_ButtonCheck
		MOVWF	temp
		BTFSS	temp,_ModeButton
		BSF	Digit0,7
		BTFSC	temp,_ModeButton
		BCF	Digit0,7

		BTFSS	temp,_StartButton
		BSF	Digit2,7
		BTFSC	temp,_StartButton
		BCF	Digit2,7
			CALL	RefreshScreen
	goto	aaa
#endif
				CLRF	CycleCounter
#if CLOCK!=D'4000000'
	ERROR	"Different clock speed"
#endif
#if 1
		MOVLW	_RunningState
		MOVWF	State
;	MOVLW	0x00
;aa0:
;	CLRWDT
;	CALL	IncBCD
;	goto	aa0
#endif
;--------------------------------------------------------------------
; this cycle should be 1000mks=0.001sec in RunningState
MainCycle:
				CLRWDT
				CALL	Branch		; 217 in RunningState
				CALL	RefreshScreen	; 56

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
				GOTO	MainCycle

;--------------------------------------------------------------------
; 533
Delay533:
				MOVLW	D'52'
				MOVWF	DelayVal01
DelayNN_01:
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				NOP
				DECFSZ	DelayVal01,f
				GOTO	DelayNN_01
				NOP

				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				NOP

				RETURN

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
_StoppedState			EQU	0x03
				GOTO	StoppedState		; 3
_ResetState			EQU	0x04
				GOTO	ResetState		; 4
BranchTable1_End		EQU	$
_NumberOfStates			EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
				MOVLW	_BranchError	; error code
				GOTO	CriticalError
;--------------------------------------------------------------------
SetState:
				MOVWF	State
				RETURN

;--------------------------------------------------------------------
InitState:
; reset time
				CALL	ResetTime
				MOVLW	_ShowSecondsH
				MOVWF	Mode
; reset button flags
				BCF	ButtonFlags,_StartButtonPressed
				BCF	ButtonFlags,_ModeButtonPressed

				CLRF	FuncValueH
				CLRF	FuncValueL
				BCF	Flag,_FuncResult

; change state
				MOVLW	_WaitStartState
				CALL	SetState
				RETURN

;--------------------------------------------------------------------
WaitStartState:
				CALL	SetScreenM		; 127

				CALL	HW_ButtonCheck
				MOVWF	temp
				BTFSS	temp,_StartButton
				GOTO	WaitStartState01
;
				BSF	ButtonFlags,_StartButtonPressed
				MOVLW	_RunningState
				CALL	SetState
				GOTO	WaitStartStateRet
WaitStartState01:
				GOTO	WaitStartStateRet
WaitStartStateRet:
				RETURN

;--------------------------------------------------------------------
RunningState:
				CALL	SetScreenM		; 127

				CALL	HW_ButtonCheck		; 7
				MOVWF	temp
#if 1
; Timing: 34 (Running state)
; check for long press (Reset condition)
				BTFSS	temp,_StartButton
				GOTO	RS_01
				CALL	IncFuncValue		; 27
				GOTO	RS_02
RS_01:
; reset func value
				CLRF	FuncValueH
				CLRF	FuncValueL
				BCF	Flag,_FuncResult
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				NOP
				GOTO	RS_02
RS_02:
; check result flag
				BTFSS	Flag,_FuncResult
				GOTO	RS_Exit
; long press detected
; change state
				CALL	ResetTime
				MOVLW	_ResetState
				CALL	SetState

				CLRF	FuncValueH
				CLRF	FuncValueL
				BCF	Flag,_FuncResult

				BCF	ButtonFlags,_StartButtonPressed
				BCF	ButtonFlags,_ModeButtonPressed
				GOTO	RunningStateRet
RS_Exit:
#endif
;< 11
				BTFSS	temp,_StartButton
				BCF	ButtonFlags,_StartButtonPressed
				BTFSS	temp,_ModeButton
				BCF	ButtonFlags,_ModeButtonPressed
; check if StartButton was released and then pressed again
				BTFSC	ButtonFlags,_StartButtonPressed
				GOTO	RunningState_01
				BTFSS	temp,_StartButton
				GOTO	RunningState_01a
; change state
				MOVLW	_StoppedState
				CALL	SetState
				BSF	ButtonFlags,_StartButtonPressed
				GOTO	RunningState_02
RunningState_01:
				GOTO	$+1
				GOTO	RunningState_02
RunningState_01a:
				GOTO	RunningState_02
RunningState_02:
;>

;< 16
; check if ModeButton was released and then pressed again
				BTFSC	ButtonFlags,_ModeButtonPressed
				GOTO	RunningState_03
				BTFSS	temp,_ModeButton
				GOTO	RunningState_03a
; change display mode state
				CALL	SetNextMode	; 9
				BSF	ButtonFlags,_ModeButtonPressed
				GOTO	RunningState_04
RunningState_03:
				CALL	Delay11
				GOTO	RunningState_04
RunningState_03a:
				CALL	Delay09
				GOTO	RunningState_04
RunningState_04:
;>
RunningStateRet:
				RETURN

;--------------------------------------------------------------------
Delay11:			GOTO	$+1
Delay09:			NOP
				GOTO	$+1
Delay06:			GOTO	$+1
Delay04:			RETURN

;--------------------------------------------------------------------
; Timing: 9 (including CALL)
SetNextMode:
				INCF	Mode,f
				MOVLW	_MaxModes
				SUBWF	Mode,w
				BTFSC	STATUS,C
				CLRF	Mode
				RETURN

;--------------------------------------------------------------------
; Timing: 127 (incl.CALL)
SetScreenM:
				MOVLW	_ShowSecondsH
				SUBWF	Mode,w
				BTFSC	STATUS,Z
				GOTO	SetScreenM_S3
				MOVLW	_ShowSeconds
				SUBWF	Mode,w
				BTFSC	STATUS,Z
				GOTO	SetScreenM_S2
				MOVLW	_ShowMinutes
				SUBWF	Mode,w
				BTFSC	STATUS,Z
				GOTO	SetScreenM_S1
				GOTO	StateRangeError

				BTFSC	ButtonFlags,_StartButtonPressed
				GOTO	SetScreenM_01
SetScreenM_01:
				GOTO	SetScreenM_Ret
SetScreenM_S1:
				CALL	SetScreenMinutes	; 108
				GOTO	SetScreenM_Ret
SetScreenM_S2:
				GOTO	$+1
				GOTO	$+1
				CALL	SetScreenSeconds	; 108
				GOTO	SetScreenM_Ret
SetScreenM_S3:
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				CALL	SetScreenSecondsH	; 108
				GOTO	SetScreenM_Ret
SetScreenM_Ret:
				RETURN

;--------------------------------------------------------------------
StateRangeError:
				MOVLW	_StateRangeError
				GOTO	CriticalError
;--------------------------------------------------------------------
StoppedState:
;				CALL	IncTime			; 178
				CALL	SetScreenM		; 127

				CALL	HW_ButtonCheck
				MOVWF	temp
				BTFSS	temp,_StartButton
				BCF	ButtonFlags,_StartButtonPressed
				BTFSS	temp,_ModeButton
				BCF	ButtonFlags,_ModeButtonPressed
; check if button was released and then pressed again
				BTFSC	ButtonFlags,_StartButtonPressed
				GOTO	StoppedState_01
				BTFSS	temp,_StartButton
				GOTO	StoppedState_01a
; change state
				MOVLW	_RunningState
				CALL	SetState
				BSF	ButtonFlags,_StartButtonPressed
				GOTO	StoppedStateRet
StoppedState_01:
				GOTO	$+1
				GOTO	StoppedState02
StoppedState_01a:
				GOTO	StoppedState02
StoppedState02:
; check if ModeButton was released and then pressed again
				BTFSC	ButtonFlags,_ModeButtonPressed
				GOTO	StoppedState_03
				BTFSS	temp,_ModeButton
				GOTO	StoppedState_03a
; change display mode state
				CALL	SetNextMode
				BSF	ButtonFlags,_ModeButtonPressed
				GOTO	StoppedState_04
StoppedState_03:
				GOTO	$+1
				GOTO	StoppedState_04
StoppedState_03a:
				GOTO	StoppedState_04
StoppedState_04:

StoppedStateRet:
				RETURN

;--------------------------------------------------------------------
ResetState:
				CALL	SetScreenM		; 127

				CALL	HW_ButtonCheck
				MOVWF	temp
; check if both buttons released
				MOVF	temp,f
				BTFSS	STATUS,Z
				GOTO	ResetState01
; change state
				MOVLW	_WaitStartState
				CALL	SetState
				BCF	ButtonFlags,_StartButtonPressed
				BCF	ButtonFlags,_ModeButtonPressed
				GOTO	ResetStateRet
ResetState01:
ResetStateRet:
				RETURN

;--------------------------------------------------------------------
; Timing: 108 (incl. CALL)
SetScreenSecondsH:
				MOVF	BCD_SecondsH,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit0

				SWAPF	BCD_SecondsH,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit1

				MOVF	BCD_Seconds,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit2

				SWAPF	BCD_Seconds,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit3
				RETURN

;--------------------------------------------------------------------
; Timing: 108 (incl. CALL)
SetScreenSeconds:
				MOVF	BCD_Seconds,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit0

				SWAPF	BCD_Seconds,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit1

				MOVF	BCD_Minutes,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit2

				SWAPF	BCD_Minutes,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit3
				RETURN

;--------------------------------------------------------------------
; Timing: 108 (incl. CALL)
SetScreenMinutes:
				MOVF	BCD_Minutes,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit0

				SWAPF	BCD_Minutes,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit1

				MOVF	BCD_Hours,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit2

				SWAPF	BCD_Hours,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit3
				RETURN

;--------------------------------------------------------------------
; integrate sensor result
; timing: 30 (incl. CALL)
;FuncCheck:
;			BTFSC	Flag,_SensorStatus
;			GOTO	IncFuncValue
;			GOTO	DecFuncValue
;FuncCheck01:
;
;			RETLW	0x00
;--------------------------------------------------------------------
IncFuncValue:
			NOP
			INCF	FuncValueL,f
			BTFSC	STATUS,Z
			INCF	FuncValueH,f
; compare with maximum value
			MOVLW	HIGH _MaxFuncValue
			SUBWF	FuncValueH,w		;
			BTFSS	STATUS,C
			GOTO	IncTE_Exit01		; C=0 if (-)
			BTFSC	STATUS,Z
			GOTO	IncCompareL
			GOTO	IncTimeout01		;
IncTimeout01:
			GOTO	$+1
			GOTO	IncTimeout
IncTE_Exit01:
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	IncTE_Exit
IncCompareL:
; Compare lower bytes
			MOVLW	LOW _MaxFuncValue
			SUBWF	FuncValueL,w		;
			BTFSS	STATUS,C		; C=0 of (-)
			GOTO	IncTE_Exit
			NOP
IncTimeout:
; set function to maximum value
			MOVLW	HIGH _MaxFuncValue
			MOVWF	FuncValueH
			MOVLW	LOW _MaxFuncValue
			MOVWF	FuncValueL

			BSF	Flag,_FuncResult
			GOTO	FuncCheck01
IncTE_Exit:
			GOTO	$+1
			GOTO	$+1
			NOP	;			BCF	Flag,_FuncResult
			GOTO	FuncCheck01
;--------------------------------------------------------------------
DecFuncValue:
			DECF	FuncValueL,f
			MOVLW	0xFF
			SUBWF	FuncValueL,w
			BTFSS	STATUS,Z
			GOTO	DecFuncValue01
			DECF	FuncValueH,f
			MOVLW	0xFF
			SUBWF	FuncValueH,w
			BTFSS	STATUS,Z
			GOTO	DecFuncValue02
; underflow - set function to zero
			CLRF	FuncValueH
			CLRF	FuncValueL
; reset result code
			BCF	Flag,_FuncResult
			GOTO	FuncCheck03
DecFuncValue01:
			NOP
			GOTO	$+1
			GOTO	$+1
DecFuncValue02:
			GOTO	FuncCheck03
FuncCheck03:
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	FuncCheck01
FuncCheck01:

			RETLW	0x00

;--------------------------------------------------------------------
ResetTime:
				MOVLW	0x00
				MOVWF	BCD_SecondsH
				MOVWF	BCD_Seconds
				MOVWF	BCD_Minutes
				MOVWF	BCD_Hours
				RETURN
;--------------------------------------------------------------------
; Timing: 178 (Including CALL)
NoIncTime:
				MOVLW	D'17'
				MOVWF	DelayVal02
NoIncTime01:
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				NOP
				DECFSZ	DelayVal02,f
				GOTO	NoIncTime01
				NOP
				GOTO	$+1
				RETURN

;--------------------------------------------------------------------
; Timing: 178 (Including CALL)
IncTime:
; increment SecondsH
				MOVF	BCD_SecondsH,w
				CALL	IncBCD			; 36
				MOVWF	BCD_SecondsH
				MOVLW	0x00	; 
				SUBWF	BCD_SecondsH,w
				BTFSS	STATUS,Z
				GOTO	IncTime_01
; increment Seconds
				CLRF	BCD_SecondsH		;

				MOVF	BCD_Seconds,w
				CALL	IncBCD			; 36
				MOVWF	BCD_Seconds
				MOVLW	0x60	; 
				SUBWF	BCD_Seconds,w
				BTFSS	STATUS,Z
				GOTO	IncTime_02
; increment Minutes
				CLRF	BCD_Seconds

				MOVF	BCD_Minutes,w
				CALL	IncBCD			; 36
				MOVWF	BCD_Minutes
				MOVLW	0x60	; 
				SUBWF	BCD_Minutes,w
				BTFSS	STATUS,Z
				GOTO	IncTime_03
; increment Hours
				CLRF	BCD_Minutes

				MOVF	BCD_Hours,w
				CALL	IncBCD			; 36
				MOVWF	BCD_Hours
				MOVLW	0x25	; 
				SUBWF	BCD_Hours,w
				BTFSS	STATUS,Z
				GOTO	IncTime_04

				CLRF	BCD_Hours
				GOTO	IncTime_Ret
IncTime_01:
				MOVLW	0x00
				CALL	IncBCD			; 36
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
IncTime_02:
				MOVLW	0x00
				CALL	IncBCD			; 36
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
IncTime_03:
				MOVLW	0x00
				CALL	IncBCD			; 36
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
IncTime_04:
				GOTO	$+1
IncTime_Ret:
				RETURN
;--------------------------------------------------------------------
; increment W as BCD value
; Timing: 36 (including CALL)
IncBCD:
				MOVWF	temp
; check range
; L
				MOVLW	0x0F
				ANDWF	temp,w
				SUBLW	0x09
				BTFSS	STATUS,C
				GOTO	BCD_RangeError
; check H
				SWAPF	temp,w
				ANDLW	0x0F
				SUBLW	0x09
				BTFSS	STATUS,C
				GOTO	BCD_RangeError
; valid range (0..9)
				INCF	temp,f
				MOVLW	0x0F
				ANDWF	temp,w
				SUBLW	0x0A
				BTFSS	STATUS,Z
				GOTO	IncBCD_01
; overflow
				MOVLW	0xF0
				ANDWF	temp,f
				MOVLW	0x10
				ADDWF	temp,f
; check
				SWAPF	temp,w
				ANDLW	0x0F
				SUBLW	0x0A
				BTFSS	STATUS,Z
				GOTO	IncBCD_02
; overflow
				MOVLW	0x0F
				ANDWF	temp,f
				GOTO	IncBCD_03
IncBCD_01:
				NOP
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	IncBCD_Ret
IncBCD_02:
				NOP
				GOTO	$+1
IncBCD_03:
				NOP
IncBCD_Ret:
				MOVF	temp,w
				RETURN
;--------------------------------------------------------------------
BCD_RangeError:
				MOVLW	_BCD_RangeError
				GOTO	CriticalError
;--------------------------------------------------------------------
CriticalError:
				MOVWF	ErrorCode
				MOVLW	0x0E
				CALL	LED_DisplayDigit
				MOVWF	Digit3
				MOVLW	_SpaceSign
				CALL	LED_DisplayDigit
				MOVWF	Digit2
; Display ErrorCode as hex
				SWAPF	ErrorCode,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit1
				MOVF	ErrorCode,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit0
CriticalError1:
				CLRWDT
				CALL	RefreshScreen
				GOTO	CriticalError1

;--------------------------------------------------------------------
IntHandle:
				CLRF	INTCON
				RETFIE

;--------------------------------------------------------------------
; Timing: 56 (including CALL)
RefreshScreen:
			INCF	RefreshCounter,f
			MOVLW	D'4'	; number of digits
			SUBWF	RefreshCounter,w
			BTFSC	STATUS,Z
			CLRF	RefreshCounter

			MOVF	RefreshCounter,w
			MOVWF	Offset
			SUBLW	D'3'
			BTFSS	STATUS,C
			GOTO	SelectNone
			MOVLW	LOW Select_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Select_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Select_Table1:
			GOTO	Refresh0
			GOTO	Refresh1
			GOTO	Refresh2
			GOTO	Refresh3
Refresh0:
			CALL	SelectNone
			MOVF	Digit0,w
			MOVWF	PORTB
			CALL	Select0
			RETURN
Refresh1:
			CALL	SelectNone
			MOVF	Digit1,w
			MOVWF	PORTB
			CALL	Select1
			RETURN
Refresh2:
			CALL	SelectNone
			MOVF	Digit2,w
			MOVWF	PORTB
			CALL	Select2
			RETURN
Refresh3:
			CALL	SelectNone
			MOVF	Digit3,w
			MOVWF	PORTB
			CALL	Select3
			RETURN

SelectNone:
			MOVLW	((1<<_Select0)|(1<<_Select1)|(1<<_Select2)|(1<<_Select3))^0xFF
			ANDWF	RAMportA,f
			CALL	UpdatePortA
			RETURN
Select0:
			MOVLW	((1<<_Select0)|(1<<_Select1)|(1<<_Select2)|(1<<_Select3))^0xFF
			ANDWF	RAMportA,f
			BSF	RAMportA,_Select0
			CALL	UpdatePortA
			RETURN
Select1:
			MOVLW	((1<<_Select0)|(1<<_Select1)|(1<<_Select2)|(1<<_Select3))^0xFF
			ANDWF	RAMportA,f
			BSF	RAMportA,_Select1
			CALL	UpdatePortA
			RETURN
Select2:
			MOVLW	((1<<_Select0)|(1<<_Select1)|(1<<_Select2)|(1<<_Select3))^0xFF
			ANDWF	RAMportA,f
			BSF	RAMportA,_Select2
			CALL	UpdatePortA
			RETURN
Select3:
			MOVLW	((1<<_Select0)|(1<<_Select1)|(1<<_Select2)|(1<<_Select3))^0xFF
			ANDWF	RAMportA,f
			BSF	RAMportA,_Select3
			CALL	UpdatePortA
			RETURN

;--------------------------------------------------------------------
LED_DisplayDigit:
			MOVWF	LED_Digit
			SUBLW	LED_Table1_end-LED_Table1-1
			BTFSS	STATUS,C
			GOTO	LEDerror		;C=0 if (-)
			MOVF	LED_Digit,w
LEDok1:
			MOVWF	Offset
			CALL	LED1
			RETURN	

LEDerror:		MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
			GOTO	LEDok1

LED1:
			MOVLW	LOW LED_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH LED_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
LED_Table1:
#if 0
			RETLW	B'00111111'^0xFF		; 0	00
			RETLW	B'00000110'^0xFF		; 1	01
			RETLW	B'01011011'^0xFF		; 2	02
			RETLW	B'01001111'^0xFF		; 3	03
			RETLW	B'01100110'^0xFF		; 4	04
			RETLW	B'01101101'^0xFF		; 5	05
			RETLW	B'01111101'^0xFF		; 6	06
			RETLW	B'00100111'^0xFF		; 7	07
			RETLW	B'01111111'^0xFF		; 8	08
			RETLW	B'01101111'^0xFF		; 9	09
			RETLW	B'01110111'^0xFF		; A	0A
			RETLW	B'01111100'^0xFF		; b	0B
			RETLW	B'00111001'^0xFF		; C	0C
			RETLW	B'01011110'^0xFF		; d	0D
			RETLW	B'01111001'^0xFF		; e	0E
			RETLW	B'01110001'^0xFF		; f	0F
GetSym_Space:		RETLW	B'00000000'^0xFF		; ' '	10
GetSym_Minus:		RETLW	B'01000000'^0xFF		; '-'	11
			RETLW	B'01100011'^0xFF		; 'o' (upper)	12
			RETLW	B'00111110'^0xFF		; 'U'	13 Out of Range
#else
			RETLW	B'00111111'		; 0	00
			RETLW	B'00000110'		; 1	01
			RETLW	B'01011011'		; 2	02
			RETLW	B'01001111'		; 3	03
			RETLW	B'01100110'		; 4	04
			RETLW	B'01101101'		; 5	05
			RETLW	B'01111101'		; 6	06
			RETLW	B'00100111'		; 7	07
			RETLW	B'01111111'		; 8	08
			RETLW	B'01101111'		; 9	09
			RETLW	B'01110111'		; A	0A
			RETLW	B'01111100'		; b	0B
			RETLW	B'00111001'		; c	0C
			RETLW	B'01011110'		; d	0D
			RETLW	B'01111001'		; e	0E
			RETLW	B'01110001'		; f	0F
			RETLW	B'00000000'		; ' '	10
			RETLW	B'01000000'		; '-'	11
			RETLW	B'01100011'		; 'o' (upper)	12
			RETLW	B'00111110'		; 'U'	13 Out of Range
#endif
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_O_Sign			EQU	12h			; 'o'
_U_Sign			EQU	13h			; 'U'

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
HW_ButtonCheck:
			MOVLW	0xFF
			XORWF	PORTA,w
			ANDLW	(1<<_ModeButton)|(1<<_StartButton)
; 1 if a button is pressed
			RETURN

;--------------------------------------------------------------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F628
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
#endif
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

			CLRF	INTCON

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

