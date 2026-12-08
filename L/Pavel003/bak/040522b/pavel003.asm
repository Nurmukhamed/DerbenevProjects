; Date: 2004-0522A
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
				CALL	DisableOut
				CALL	Init
; set initial state
				MOVLW	_InitState
				MOVWF	State
#if 0
	CALL	InitState
		CALL	CheckMinusButton
	GOTO	$
; TEST
		MOVLW	0x01
		MOVWF	TimeMinutes
		MOVLW	0x30
		MOVWF	TimeSeconds
	CALL	SetTimeScreen
aaa:
	GOTO	$+1
	GOTO	$+1
	GOTO	$+1
	GOTO	$+1
	CALL	LED_Refresh
	GOTO	aaa
#endif

; read initial time from EEPROM
; $$$
		MOVLW	0x00
		MOVWF	SettingTimeMinutes
		MOVWF	SettingTimeSeconds

			CLRF	CycleCounter
;--------------------------------------------------------------------
; this cycle should be 1000mks=0.001sec in RunningState
MainCycle:
				CLRWDT
				CALL	Branch		; 217 in RunningState
			CLRWDT
				CALL	LED_Refresh	; 43 ??
#if 1
;<< Timing: 191
				INCF	CycleCounter,f
				MOVLW	D'100'		; resolution is 0.1sec =0.001*100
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
				CALL	DecTime			; 48
				GOTO	MainCycle02
MainCycle00:
				NOP
				GOTO	$+1
				GOTO	$+1
MainCycle01:
				CALL	NoDecTime		; 48
				GOTO	MainCycle02
MainCycle02:
;>>

			CALL	DelayMain	;533
#endif
				GOTO	MainCycle

IncSetting:
				RETURN

;--------------------------------------------------------------------
; 
DelayMain:
		MOVLW	D'52'
		MOVWF	DelayValueH
DelayMain01:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueH,f
			GOTO	DelayMain01	; *10
			RETURN
;--------------------------------------------------------------------
; Timing: 178 (Including CALL)
IncSettingTime:
; increment Seconds
				MOVF	SettingTimeSeconds,w
				CALL	IncBCD			; 36
				MOVWF	SettingTimeSeconds
				MOVLW	0x60	; 
				SUBWF	SettingTimeSeconds,w
				BTFSS	STATUS,Z
				GOTO	IncTime_02
; increment Minutes
				CLRF	SettingTimeSeconds

				MOVF	SettingTimeMinutes,w
				CALL	IncBCD			; 36
				MOVWF	SettingTimeMinutes
				MOVLW	0x60	; 
				SUBWF	SettingTimeMinutes,w
				BTFSS	STATUS,Z
				GOTO	IncTime_03
; increment Hours
				CLRF	SettingTimeMinutes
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
; Timing: 48 (incl. CALL)
DecSettingTime:
				MOVF	SettingTimeSeconds,w
				BTFSC	STATUS,Z
				GOTO	DecSettingTime00
; 
				CALL	DecBCD	; 31
				MOVWF	SettingTimeSeconds
				GOTO	DecSettingTimeRet02
; Decrement minutes
DecSettingTime00:
				MOVF	SettingTimeMinutes,w
				BTFSC	STATUS,Z
				GOTO	DecSettingTime01
; Set Seconds to 0x59
				MOVLW	0x59
				MOVWF	SettingTimeSeconds

				MOVF	SettingTimeMinutes,w
				CALL	DecBCD	; 31
				MOVWF	SettingTimeMinutes
				GOTO	DecSettingTimeRet
; Do nothing if 00:00
DecSettingTime01:
; dummy routine
				MOVLW	0x01
				CALL	DecBCD	; 31
				GOTO	DecSettingTimeRet01
DecSettingTimeRet:
				RETURN
DecSettingTimeRet02:
				GOTO	$+1
				GOTO	$+1
				NOP
DecSettingTimeRet01:
				GOTO	DecSettingTimeRet

;--------------------------------------------------------------------
; Timing: 48 (incl. CALL)
NoDecTime:
		MOVLW	D'10'
		MOVWF	DelayValueH
NoDecTime01:
		NOP
		DECFSZ	DelayValueH,f
		GOTO	NoDecTime01	; *4
		NOP
			GOTO	$+1
				RETURN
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
				CALL	DisableOut

		CALL	CopySetting

	CALL	SetTimeScreen
; change state
		MOVLW	_WaitStartState
		MOVWF	State
				RETURN
;--------------------------------------------------------------------
WaitStartState:
				CALL	CheckPlusButton
		BTFSS	ButtonPlus_Flags,_ButtonCurrentlyPressed
		GOTO	WaitStartState01s
			CALL	IncSettingTime
			CALL	SetSettingTimeScreen
		GOTO	WaitStartState01
WaitStartState01s:
WaitStartState01:

				CALL	CheckMinusButton
		BTFSS	ButtonMinus_Flags,_ButtonCurrentlyPressed
		GOTO	WaitStartState02s
			CALL	DecSettingTime
			CALL	SetSettingTimeScreen
		GOTO	WaitStartState02
WaitStartState02s:
		CALL	DisableOut
WaitStartState02:

; STOP button has proirity over Left or Right
				CALL	CheckStopButton
		BTFSS	ButtonStop_Flags,_ButtonCurrentlyPressed
		GOTO	WaitStartState03S
; turn both outputs off
			CALL	DisableOut
			GOTO	WaitStartState03
WaitStartState03S:
				CALL	CheckLeftButton
		BTFSS	ButtonLeft_Flags,_ButtonCurrentlyPressed
		GOTO	WaitStartState03L	; not pressed
; prepare to start
		CALL	StartLeft
; change state
			MOVLW	_RunningState
			MOVWF	State
			GOTO	WaitStartStateRet
WaitStartState03L:
; 
				CALL	CheckRightButton
		BTFSS	ButtonRight_Flags,_ButtonCurrentlyPressed
		GOTO	WaitStartState03R	; not pressed
; prepare to start
		CALL	StartRight
; change state
			MOVLW	_RunningState
			MOVWF	State
			GOTO	WaitStartStateRet
WaitStartState03R:
WaitStartState03:
WaitStartStateRet:
				RETURN
;--------------------------------------------------------------------
StartLeft:
		CALL	EnableLeftOut
			CALL	CopySetting
				RETURN
;--------------------------------------------------------------------
StartRight:
		CALL	EnableRightOut
			CALL	CopySetting
				RETURN
;--------------------------------------------------------------------
RunningState:
				CALL	CheckPlusButton
				CALL	CheckMinusButton
				CALL	CheckLeftButton
				CALL	CheckRightButton
			CALL	SetTimeScreen
; check if time is empty
			MOVF	TimeMinutes,w
			IORWF	TimeSeconds,w
			BTFSC	STATUS,Z
			GOTO	RunningStateStop
				CALL	CheckStopButton
		BTFSS	ButtonStop_Flags,_ButtonCurrentlyPressed
		GOTO	RunningState01
			CALL	DisableOut
			MOVLW	_ManualStoppedState
			MOVWF	State
			GOTO	RunningStateRet
RunningStateStop:
		CALL	DisableOut
		MOVLW	_AutoStoppedState
		MOVWF	State
			GOTO	RunningStateRet
RunningState01:
RunningStateRet:
				RETURN
;--------------------------------------------------------------------
AutoStoppedState:
				CALL	CheckPlusButton
				CALL	CheckMinusButton
				CALL	CheckLeftButton
				CALL	CheckRightButton
#if 0
; wait for STOP button to press
				CALL	CheckStopButton
		BTFSC	ButtonStop_Flags,_ButtonCurrentlyPressed
		GOTO	AutoStoppedState01
			MOVLW	_ManualStoppedState
			MOVWF	State
			GOTO	AutoStoppedStateRet
AutoStoppedState01:
			GOTO	AutoStoppedStateRet
AutoStoppedStateRet:
#endif
; change state
			MOVLW	_InitState
			MOVWF	State
				RETURN
;--------------------------------------------------------------------
ManualStoppedState:
				CALL	CheckPlusButton
				CALL	CheckMinusButton
				CALL	CheckLeftButton
				CALL	CheckRightButton
; wait for STOP button to release
				CALL	CheckStopButton
		BTFSC	ButtonStop_Flags,_ButtonCurrentlyPressed
		GOTO	ManualStoppedState01
			MOVLW	_InitState
			MOVWF	State
ManualStoppedState01:

				RETURN
;--------------------------------------------------------------------
SetState:
				MOVWF	State
				RETURN

;--------------------------------------------------------------------
CopySetting:
; copy SettingTime to Time
	MOVF	SettingTimeMinutes,w
	MOVWF	TimeMinutes
	MOVF	SettingTimeSeconds,w
	MOVWF	TimeSeconds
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
; sets Digit0, Digit1, Digit2, Digit3 depending on TimeMinutes, TimeSeconds
SetTimeScreen:
			SWAPF	TimeMinutes,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit3

			MOVF	TimeMinutes,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit2

			SWAPF	TimeSeconds,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1

			MOVF	TimeSeconds,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0

			RETURN
;--------------------------------------------------------------------
; sets Digit0, Digit1, Digit2, Digit3 depending on SettingTimeMinutes, SettingTimeSeconds
SetSettingTimeScreen:
			SWAPF	SettingTimeMinutes,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit3

			MOVF	SettingTimeMinutes,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit2

			SWAPF	SettingTimeSeconds,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1

			MOVF	SettingTimeSeconds,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0

			RETURN
;--------------------------------------------------------------------
EnableLeftOut:
			BSF	RAMportA,_OutLeft
			GOTO	UpdatePortA
;--------------------------------------------------------------------
EnableRightOut:
			BSF	RAMportA,_OutRight
			GOTO	UpdatePortA
;--------------------------------------------------------------------
; clear Left and Right outputs
DisableOut:
			BCF	RAMportA,_OutLeft
			BCF	RAMportA,_OutRight
			GOTO	UpdatePortA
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
UpdatePortA:
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN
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
