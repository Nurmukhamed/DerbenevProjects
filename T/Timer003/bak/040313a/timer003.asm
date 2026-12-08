; Date: 2004-0312
;------- Project 'T\TIMER003' -------
; Status: looks OK

#define CLOCK	D'4000000'	; INTRC
#define	PIC12F629	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=12F629
#include <p12f629.inc>        ; processor specific variable definitions
	__CONFIG  _CPD_OFF & _CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _INTRC_OSC_NOCLKOUT & _MCLRE_OFF

#include		"ram.asm"
#include		"pins.asm"
#include		 "const.asm"

			ORG	0000h
ResetVector:
			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit

			CALL	StartupLED_Flash
			CALL	InitModeButton
			CALL	FlashModeLED_ReadyProcessInit
			CALL	SetInitState
;--------------------------------------------------------------------

MainCycle:
			CLRWDT
;			CALL	TestProcess
			CALL	UserProcess
			GOTO	MainCycle

;--------------------------------------------------------------------
UserProcess:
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
_Init			EQU	($-Branch_Table1)
			GOTO	InitState
_UserWaitState		EQU	($-Branch_Table1)
			GOTO	UserWaitState
_CountdownState		EQU	($-Branch_Table1)
			GOTO	CountdownState
_CountdownFinishedState	EQU	($-Branch_Table1)
			GOTO	CountdownFinishedState
BranchTable1_End	EQU	$
_NumberOfStates		EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
			MOVLW	_BranchError	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
SetInitState:
			MOVLW	_Init
;--------------------------------------------------------------------
SetState:
			MOVWF	State
			RETURN
;--------------------------------------------------------------------
InitState:
		CALL	DisableOut
; Read Time Setting from EEPROM
		MOVLW	_EE_Address
		MOVWF	EE_Address
		CALL	EE_Read
;		MOVF	EE_Data,w
		MOVWF	TimeSetting
		CALL	CheckTimeSetting

			CALL	InitModeButton
			BCF	Flag,_ButtonEntry

			CALL	SetFinCounter
			BCF	Flag,_NeedToUpdateEEPROM
; prepare for ~|_ on P2
; disable peripheral interrupt
		BCF	INTCON,INTE
; reset interrupt flag
		BCF	INTCON,INTF
; enable peripheral interrupt
		BSF	INTCON,INTE
; change state
			MOVLW	_UserWaitState
			CALL	SetState
			RETURN
;--------------------------------------------------------------------
UserWaitState:
		CALL	FlashModeLED_ReadyProcess

; check start pulse (HIGH-TO-LOW transition)
		BTFSS	INTCON,INTF
		GOTO	WaitState00a
; interrupt occured
		MOVLW	_CountdownState
		CALL	SetState
		GOTO	WaitStateRet
WaitState00a:
		BTFSS	Flag,_NeedToUpdateEEPROM
		GOTO	WaitState00		; no need to write to EEPROM
		CALL	CheckFinCounter
		BTFSS	STATUS,Z
		GOTO	WaitState00
; timeout occuted (no button pressed within specified time)
; write to EEPROM
		MOVLW	_EE_Address
		MOVWF	EE_Address
		MOVF	TimeSetting,w
		MOVWF	EE_Data
		CALL	EE_Write

		CALL	ModeLED_On
		CALL	Delay200ms
		CALL	Delay200ms
		CALL	Delay200ms
		CALL	ModeLED_Off
; reset flag
	BCF	Flag,_NeedToUpdateEEPROM
	GOTO	WaitStateRet
WaitState00:
			CALL	CheckModeButton
			BTFSS	Button0_Flags,_ButtonCurrentlyPressed
			GOTO	WaitState01
; pressed
; check flag
			BTFSC	Flag,_ButtonEntry
			GOTO	WaitStateRet
; first entry
			CALL	IncTimeSetting
; set flag
			BSF	Flag,_NeedToUpdateEEPROM
; initialize timeout
			CALL	SetFinCounter
			CALL	FlashModeLED_ReadyProcessInit
; set flag
			BSF	Flag,_ButtonEntry
			GOTO	WaitStateRet
; not pressed
WaitState01:
; clear flag
			BCF	Flag,_ButtonEntry
			GOTO	WaitStateRet
WaitStateRet:
			RETURN
;--------------------------------------------------------------------
; time countdows and LED flash
CountdownState:
; delay 0.5 sec
#if CLOCK!=D'4000000'
	ERROR	"Unsupported clock speed"
#endif
; Set timing interval in minutes
			MOVLW	0x01
			ADDWF	TimeSetting,w
			MOVWF	MinutesCountdown
; Activate output
		CALL	EnableOut
CountdownStateLoop01:
			MOVLW	D'60'
			MOVWF	SecondsCountdown
; ON
CountdownStateLoop02:
			CALL	ModeLED_On	; 7
		CALL	TimingDelay
		GOTO	$+1
		GOTO	$+1
		NOP
; OFF
			CALL	ModeLED_Off	; 7
		CALL	TimingDelay
		GOTO	$+1

			DECFSZ	SecondsCountdown,f
			GOTO	CountdownStateLoop02

			DECFSZ	MinutesCountdown,f
			GOTO	CountdownStateLoop01
; Deactivate output
		CALL	DisableOut

; init process
			CALL	FlashModeLED_FinishedProcessInit
; change state
			MOVLW	_CountdownFinishedState
			CALL	SetState
			RETURN
;--------------------------------------------------------------------
; 2+2+(201*10+5)*248+262+2 = 499988
TimingDelay:
; Delay
			MOVLW	D'248'
			MOVWF	TimeCountdownH
Dly01:
			MOVLW	D'201'
			MOVWF	TimeCountdownL
Dly02:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	TimeCountdownL,f
			GOTO	Dly02
			NOP

			DECFSZ	TimeCountdownH,f
			GOTO	Dly01
			NOP
; delay 260+2
			MOVLW	D'26'
			MOVWF	TimeCountdownL
Dly02a:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	TimeCountdownL,f
			GOTO	Dly02a
			NOP

			RETURN
;--------------------------------------------------------------------
CountdownFinishedState:
			CALL	FlashModeLED_FinishedProcess
#if 1
; check if high level, then restart
			BTFSC	GPIO,_Input
			GOTO	InitState
#endif
			RETURN
;--------------------------------------------------------------------
SetFinCounter:
			MOVLW	0xFF
			MOVWF	FinCounterH
			MOVLW	0xFE
			MOVWF	FinCounterL
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if finished (==0xFFFF
CheckFinCounter:
			INCF	FinCounterH,w
			BTFSS	STATUS,Z
			GOTO	CheckFinCounter01
			INCF	FinCounterL,w
			BTFSS	STATUS,Z
			GOTO	CheckFinCounter01
; ==0xFFFF
			BSF 	STATUS,Z
			RETLW	0x00
CheckFinCounter01:
			DECF	FinCounterL,f
			INCF	FinCounterL,w
			BTFSS	STATUS,Z
			GOTO	CheckFinCounterRet
			DECF	FinCounterH,f
CheckFinCounterRet:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
IncTimeSetting:
			INCF	TimeSetting,f
CheckTimeSetting:
			MOVF	TimeSetting,w		; 0,1,2
			SUBLW	0x02
			MOVLW	0x00
			BTFSS	STATUS,C
			MOVWF	TimeSetting
			RETURN
;--------------------------------------------------------------------
TestProcess:
			CALL	CheckModeButton
			BTFSS	Button0_Flags,_ButtonCurrentlyPressed
			CALL	ModeLED_On
			BTFSC	Button0_Flags,_ButtonCurrentlyPressed
			CALL	ModeLED_Off
			RETURN
;--------------------------------------------------------------------
FlashModeLED_ReadyProcessInit:
			CALL	SetModeLED_OnTimeout
			CALL	ClearModeLED_ElapsedTime
			CALL	ModeLED_On
FlashModeLED_ReadyProcessInit1:
; *4
		INCF	TimeSetting,f
			MOVF	TimeSetting,w
			ADDWF	TimeSetting,w
			ADDWF	TimeSetting,w
			ADDWF	TimeSetting,w
		DECF	TimeSetting,f
			MOVWF	ModeLED_Counter
			RETURN
;--------------------------------------------------------------------
FlashModeLED_ReadyProcess:
			CALL	IncModeLED_ElapsedTime
			CALL	ModeLED_TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	FlashModeLED_ReadyProcessRet
	DECF	ModeLED_Counter,f
; check finish condition
	INCF	ModeLED_Counter,w
	BTFSC	STATUS,Z
	GOTO	FlashModeLED_ReadyProcessFin

	BTFSS	ModeLED_Counter,1
	CALL	ModeLED_Off
	BTFSC	ModeLED_Counter,1
	CALL	ModeLED_On

	BTFSS	ModeLED_Counter,1
	CALL	SetModeLED_OffTimeoutShort
	BTFSC	ModeLED_Counter,1
	CALL	SetModeLED_OnTimeout


			CALL	ClearModeLED_ElapsedTime
FlashModeLED_ReadyProcessRet:
			RETURN

FlashModeLED_ReadyProcessFin:
			CALL	FlashModeLED_ReadyProcessInit1
			CALL	ModeLED_Off
			CALL	SetModeLED_OffTimeout
			CALL	ClearModeLED_ElapsedTime
			RETURN
#if 0
;--------------------------------------------------------------------
ToggleModeLED_T:
			CALL	ClearModeLED_ElapsedTime
			MOVLW	(1<<_ModeLED)
			XORWF	RAM_GPIO,f
			MOVF	RAM_GPIO,w
			MOVWF	GPIO

			BTFSS	RAM_GPIO,_ModeLED
			CALL	SetModeLED_OffTimeout
			BTFSC	RAM_GPIO,_ModeLED
			CALL	SetModeLED_OnTimeout
			RETURN
#endif
;--------------------------------------------------------------------
; Sets timing value depending on ModeLED_State
SetModeLED_OffTimeout:
			MOVLW	0x00
			MOVWF	ModeLED_TimeoutL
			MOVLW	0x30
			MOVWF	ModeLED_TimeoutH
			MOVLW	0x00
			MOVWF	ModeLED_TimeoutG
			RETURN
;--------------------------------------------------------------------
; Sets timing value depending on ModeLED_State
SetModeLED_OnTimeout:
			MOVLW	0x40
			MOVWF	ModeLED_TimeoutL
			MOVLW	0x00
			MOVWF	ModeLED_TimeoutH
			MOVLW	0x00
			MOVWF	ModeLED_TimeoutG
			RETURN
;--------------------------------------------------------------------
; Sets timing value depending on ModeLED_State
SetModeLED_OffTimeoutShort:
			MOVLW	0x00
			MOVWF	ModeLED_TimeoutL
			MOVLW	0x04
			MOVWF	ModeLED_TimeoutH
			MOVLW	0x00
			MOVWF	ModeLED_TimeoutG
			RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearModeLED_ElapsedTime:
			CLRF	ModeLED_ElapsedTimeG
			CLRF	ModeLED_ElapsedTimeH
			CLRF	ModeLED_ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncModeLED_ElapsedTime:
			INCFSZ	ModeLED_ElapsedTimeL,f
			GOTO	ModeLED_IE0
			INCFSZ	ModeLED_ElapsedTimeH,f
			GOTO	IncModeLED_ElapsedTimeRet
			INCF	ModeLED_ElapsedTimeG,f
			RETURN
ModeLED_IE0:
			GOTO	IncModeLED_ElapsedTimeRet
IncModeLED_ElapsedTimeRet:
			RETURN

;--------------------------------------------------------------------
; Fixed timing: 18 cycles (incl. CALL)
ModeLED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	ModeLED_TimeoutG,w		;
			SUBWF	ModeLED_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,Z
			GOTO	ModeLED_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	ModeLED_TimeoutH,w		;
			SUBWF	ModeLED_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	ModeLED_TE_TimeoutL
; Compare lower bytes
			MOVF	ModeLED_TimeoutL,W		;
			SUBWF	ModeLED_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C
			GOTO	ModeLED_TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
;ModeLED_Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ModeLED_TE_TimeoutG:
			GOTO	$+1
			GOTO	$+1
ModeLED_TE_TimeoutL:
			NOP
			BTFSS	STATUS,C
			GOTO	ModeLED_TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ModeLED_TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0xFF

;--------------------------------------------------------------------
FlashModeLED_FinishedProcessInit:
			CALL	SetModeLED_Timeout2
			CALL	ClearModeLED_ElapsedTime
			CALL	ModeLED_Off
			RETURN
;--------------------------------------------------------------------
FlashModeLED_FinishedProcess:
			CALL	IncModeLED_ElapsedTime
			CALL	ModeLED_TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	FlashModeLED_FinishedProcessRet
	MOVLW	(1<<_ModeLED)
	XORWF	RAM_GPIO,f
	MOVF	RAM_GPIO,w
	MOVWF	GPIO

	BTFSS	RAM_GPIO,_ModeLED
	CALL	SetModeLED_Timeout2
	BTFSC	RAM_GPIO,_ModeLED
	CALL	SetModeLED_Timeout3
			CALL	ClearModeLED_ElapsedTime
FlashModeLED_FinishedProcessRet:
			RETURN

;--------------------------------------------------------------------
; Sets timing value depending on ModeLED_State
SetModeLED_Timeout2:
			MOVLW	0xA0
			MOVWF	ModeLED_TimeoutL
			MOVLW	0x00
			MOVWF	ModeLED_TimeoutH
			MOVLW	0x00
			MOVWF	ModeLED_TimeoutG
			RETURN
;--------------------------------------------------------------------
; Sets timing value depending on ModeLED_State
SetModeLED_Timeout3:
			MOVLW	0x00
			MOVWF	ModeLED_TimeoutL
			MOVLW	0x40
			MOVWF	ModeLED_TimeoutH
			MOVLW	0x00
			MOVWF	ModeLED_TimeoutG
			RETURN

;--------------------------------------------------------------------
StartupLED_Flash:
			CALL	ModeLED_On
			CALL	Delay200ms
			CALL	ModeLED_Off
			CALL	Delay200ms
			CALL	ModeLED_On
			CALL	Delay200ms
			CALL	ModeLED_Off
			CALL	Delay200ms
			CALL	ModeLED_On
			CALL	Delay200ms
			CALL	ModeLED_Off
			CALL	Delay200ms
			RETURN
;--------------------------------------------------------------------
CriticalError:
			CALL	ModeLED_On
			CALL	Delay200ms
			CALL	ModeLED_Off
			CALL	Delay200ms
			GOTO	ResetVector
;--------------------------------------------------------------------
Delay200ms:
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms

			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms

			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms

			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			RETURN
;--------------------------------------------------------------------
#if CLOCK==D'4000000'
; 10000 =83*120+36+2+2
Delay10ms:
			MOVLW	D'83'
			MOVWF	DelayVal01
Delay10ms01:
			MOVLW	D'11'
			MOVWF	DelayVal02
Delay10ms02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	DelayVal02,f
			GOTO	Delay10ms02
			NOP
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal01,f
			GOTO	Delay10ms01
; 36
			MOVLW	D'8'
			MOVWF	DelayVal02
Delay10ms03:
			CLRWDT
			DECFSZ	DelayVal02,f
			GOTO	Delay10ms03
			NOP
			GOTO	$+1
			RETURN
#else
	ERROR	"Unsupported clock value
#endif
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE
;--------------------------------------------------------------------
#include	"butt_one.asm"

;--------------------------------------------------------------------
; in: EE_Address, EE_Data
; for PIC12F675
EE_Write:
; range check
		MOVLW	0x80		; EEPROM capacity
		SUBWF	EE_Address,w
		BTFSC	STATUS,C
		GOTO	EE_RangeError

; load address and data
			MOVF	EE_Address,w
			BSF	STATUS,RP0
			MOVWF	EEADR
			BCF	STATUS,RP0

			MOVF	EE_Data,w
			BSF	STATUS,RP0
			MOVWF	EEDATA
			BCF	STATUS,RP0
; write procedure
			BSF	STATUS,RP0
			BSF	EECON1,WREN	; enable write
;			BCF	INTCON,GIE	; disable int
			MOVLW	0x55
			MOVWF	EECON2
			MOVLW	0xAA
			MOVWF	EECON2
			BSF	EECON1,WR
;			BSF	INTCON,GIE	; enable int

; wait for WRITE to complete
EE_WriteW:
			CLRWDT
			BTFSC	EECON1,WR	; check if write complete
			GOTO	EE_WriteW
; clear interrupt flag
			BCF	STATUS,RP0
			BCF	PIR1,EEIF
			BSF	STATUS,RP0
			BCF	EECON1,WREN	; disable write
			BCF	STATUS,RP0
; verify written data
			BSF	STATUS,RP0
			MOVF	EEDATA,w
			BSF	EECON1,RD
			XORWF	EEDATA,w
			BTFSS	STATUS,Z
			GOTO	EE_WriteError
			BCF	STATUS,RP0
			RETURN
;--------------------------------------------------------------------
EE_RangeError:
			GOTO	CriticalError
;--------------------------------------------------------------------
EE_WriteError:
			GOTO	CriticalError

;--------------------------------------------------------------------
EE_Read:
			MOVF	EE_Address,w
			BSF	STATUS,RP0	; bank 1
			MOVWF	EEADR
			BSF	EECON1,RD
			MOVF	EEDATA,w
			BCF	STATUS,RP0	; bank 0
			MOVWF	EE_Data
			RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ModeLED_On:
			BSF	RAM_GPIO,_ModeLED
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			RETURN
;--------------------------------------------------------------------
ModeLED_Off:
			BCF	RAM_GPIO,_ModeLED
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			RETURN
;--------------------------------------------------------------------
EnableOut:
			BSF	RAM_GPIO,_Output
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			RETURN

;--------------------------------------------------------------------
DisableOut:
			BCF	RAM_GPIO,_Output
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
#if PIC12F629
			MOVLW	0x00
			MOVWF	RAM_GPIO
			MOVWF	GPIO

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0

			MOVLW	_Init_GPIO
			MOVWF	GPIO	;TRISIO		; Set data direction for GPIO
			BCF	STATUS,RP0
; set interrupt values
			CLRF	INTCON
			CLRWDT
			BSF	STATUS,RP0
			MOVLW	(1<<NOT_GPPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<T0SE)
			MOVWF	OPTION_REG & 0x7F
; 
; place calibration value here
			MOVLW	0xAC
			MOVWF	OSCCAL	& 0x7F

			BCF	STATUS,RP0
			RETURN
#endif
;--------------------------------------------------------------------

			END
