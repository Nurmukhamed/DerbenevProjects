; Date: 2004-0511
;------- Project '220VAC 50Hz Power regulator' -------
; Status: looks OK

#define CLOCK	D'4000000'
#define	PIC16F630	1
#define DEBUG	0
#define LOOP_TIME	D'80' 	; mks, for PWM table


			TITLE	"PROJECT"
			LIST P=16F630

#include <p16f630.inc>        ; processor specific variable definitions
;	__CONFIG _CP & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF
	__CONFIG _CP & _WDT_ON & _BODEN & _PWRTE_ON & _XT_OSC & _MCLRE_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h
			CLRF	PCLATH
			GOTO	Start		; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004
;--------------------------------------------------------------------
LED_BarReset:
			CALL	LED_BarOff
			GOTO	LED_BarInit
;--------------------------------------------------------------------
#include		"led4to12.asm"

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	DisableOut

			CALL	LED_BarReset
			GOTO	Start01


;--------------------------------------------------------------------
Start01:
; read Device Status from EEPROM
			CALL	GetOnOffStatus
			BTFSS	STATUS,Z
			GOTO	Activate	; ON

			CALL	GreenLEDon
; if button is pressed on powerup then wait for it to be released
WaitForButtonOff:
#if 1
	MOVLW	D'250'
	MOVWF	ButtonCounter
WaitForButtonOffLoop:
			CLRWDT
			CALL	HW_ButtonCheck
			BTFSC	STATUS,Z
		GOTO	WaitForButtonOffLoop
	DECF	ButtonCounter,f
	BTFSS	STATUS,Z	
	GOTO	WaitForButtonOffLoop
WaitForButtonOffExit:
#endif
			CALL	GreenLEDoff
;--------------------------------------------------------------------
#if 1
WaitForButtonOn:
		CALL	LED_BarOff
; wait for button (on) and flash the LED during that time
		BSF	Flag,_LED
		MOVLW	HIGH	_LED_CounterOn
		MOVWF	LED_CounterH
		MOVLW	LOW	_LED_CounterOn
		MOVWF	LED_CounterL
		CALL	GreenLEDon
WaitForButtonOnLoop00c:
	MOVLW	D'250'
	MOVWF	ButtonCounter
WaitForButtonOnLoop:
		CLRWDT
		CALL	HW_ButtonCheck
		BTFSS	STATUS,Z
		GOTO	WaitForButtonOnLoop00c1
	DECF	ButtonCounter,f
	BTFSC	STATUS,Z	
		GOTO	WaitForButtonExit
	GOTO	WaitForButtonOnLoop00
WaitForButtonOnLoop00c1:
	MOVLW	D'50'
	MOVWF	ButtonCounter
WaitForButtonOnLoop00:
		DECF	LED_CounterL,f
		INCF	LED_CounterL,w
		BTFSS	STATUS,Z
		GOTO	WaitForButtonOn01
		DECF	LED_CounterH,f
		INCF	LED_CounterH,w
		BTFSS	STATUS,Z
		GOTO	WaitForButtonOn01
; reload counter and change LED flag
		MOVLW	(1<<_LED)
		XORWF	Flag,f
		BTFSC	Flag,_LED
		CALL	GreenLEDon
		BTFSS	Flag,_LED
		CALL	GreenLEDoff

		MOVLW	HIGH	_LED_CounterOn
		BTFSS	Flag,_LED
		MOVLW	HIGH	_LED_CounterOff
		MOVWF	LED_CounterH
		MOVLW	LOW	_LED_CounterOn
		BTFSS	Flag,_LED
		MOVLW	LOW	_LED_CounterOff
		MOVWF	LED_CounterL
WaitForButtonOn01:
		GOTO	WaitForButtonOnLoop
WaitForButtonExit:
#endif
		CALL	SetStatusToOn
;--------------------------------------------------------------------
Activate:
; get power from EEPROM
	CALL	GetEE_PowerData
;--------------------------------------------------------------------
#if 0
; calculate pulse length of zero detection circuit
			CLRF	ZeroDetPulseLength
; wait for zero voltage pulse
Calc01:
			BTFSC	PORTA,_NotZeroDet
			GOTO	Calc01
; wait for zero voltage pulse
Calc02:
			BTFSC	PORTA,_NotZeroDet
			GOTO	Calc03			; pulse finished
			INCF	ZeroDetPulseLength,f
			BTFSS	STATUS,Z
			GOTO	CalcError
			CLRWDT
			GOTO	Calc02		; *8 cmd this loop
CalcError:
			MOVLW	D'2'
			MOVWF	ZeroDetPulseLength
Calc03:
; result divide by 2
			BCF	STATUS,C
			RRF	ZeroDetPulseLength,f
; set result is 0x00 then set it to 1
			MOVF	ZeroDetPulseLength,f
			MOVLW	0x01
			BTFSC	STATUS,Z
			MOVWF	ZeroDetPulseLength
#endif

;	GOTO	RegulatingMode
	GOTO	StartingMode

;--------------------------------------------------------------------
; If button pressed then smoothly set power from 0 to nominal (PowerLevel)
; if button pressed second time then go to StoppingMode
; if long press then go to RegulatingMode
; assume button is pressed when entering this mode
StartingMode:
		BCF	Flag,_StartOrStop
; begin with nn
			MOVLW	_MinimumPowerLevel
;		BTFSC	Flag,_StartOrStop
;		MOVF	PowerLevel,w
			MOVWF	PowerLevelS

StartingModeBegin:
			CALL	LED_BarReset
		CALL	UpdateLED_Bar

			CLRF	SetPowerCounter
StartingModeNoInit:
			CLRF	LED_PowerCounter

		MOVLW	HIGH	_StartingModeTimeout
		MOVWF	TimeoutCounterH
		MOVLW	LOW	_StartingModeTimeout
		MOVWF	TimeoutCounterL

; allow smooth powerup
		BSF	Flag,_SetPower

			BSF	Flag,_PressFlag
StartingMode00:
		CLRWDT

		BTFSC	Flag,_SetPower
		GOTO	StartingMode00ar
		DECFSZ	ExitCounter,f
		GOTO	StartingMode00a
; 
		BTFSC	Flag,_StartOrStop
		GOTO	StoppingModeExit
		GOTO	MainMode
StartingMode00ar:
		CLRF	ExitCounter
StartingMode00a:
	BCF	Flag,_ActiveInterval
		BCF	Flag,_FirstEntryDone
; keyb processing
; timing: 
		BCF	Flag,_ButtonPressed
		BTFSS	PORTA,_NotButton
		BSF	Flag,_ButtonPressed

; initialize ExitCounter to disable exit on button press
		BTFSC	Flag,_ButtonPressed
		CLRF	ExitCounter

		BTFSC	Flag,_PressFlag
		GOTO	ButtonProcPressed
;	
		BTFSS	Flag,_ButtonPressed
		GOTO	StartingCycleB02
; immediate exit
		BTFSC	Flag,_StartOrStop
		GOTO	StartingMode
		GOTO	StoppingMode
ButtonProcRet00:
;		NOP
ButtonProcRet01:
;		NOP
ButtonProcRet02:
;		GOTO	$+1
;		GOTO	$+1
		GOTO	ButtonProcRet
ButtonProcPressed:
		BTFSS	Flag,_ButtonPressed
		BCF	Flag,_PressFlag
StartingCycleB02:
		BTFSS	Flag,_ButtonPressed
		GOTO	ButtonProcRet00
; $$$
ButtonProcRet:
; wait for zero voltage pulse to start
StartingMode01:
			BTFSC	PORTA,_NotZeroDet
			GOTO	StartingMode01

; smoothly set power if needed
		BTFSS	Flag,_SetPower
		GOTO	StartingModeS01
#if 1
	INCF	SetPowerCounter,f
	MOVLW	_PowerCounterDelay	; delay
	SUBWF	SetPowerCounter,w
	BTFSC	STATUS,C
	CLRF	SetPowerCounter		; PowerCounter>=NN
	MOVF	SetPowerCounter,f
	BTFSS	STATUS,Z
	GOTO	StartingModeS01
#endif
		BTFSC	Flag,_StartOrStop
		GOTO	SM_DecPowerLevel
; IncPowerLevel
	INCF	PowerLevelS,f
		INCF	PowerLevel,w
		SUBWF	PowerLevelS,w
		BTFSC	STATUS,C
		DECF	PowerLevelS,f	; PowerLevelS>=PowerLevel+1
		BTFSC	STATUS,C
		BCF	Flag,_SetPower	; disable startup mode
		GOTO	StartingModeS01
SM_DecPowerLevel:
; DecPowerLevel
	DECF	PowerLevelS,f
		MOVLW	_MinimumPowerLevel
		SUBWF	PowerLevelS,w
		BTFSS	STATUS,C
		INCF	PowerLevelS,f	; PowerLevelS<_MinimumPowerLevel
		BTFSS	STATUS,C
		BCF	Flag,_SetPower	; disable shutdown mode
;		GOTO	StartingModeS01
StartingModeS01:
			MOVF	PowerLevelS,w
			CALL	GetTimingValue
			MOVWF	CalibratedDelayValue
#if 1
; wait for zero voltage pulse to finish
StartingMode02:
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingMode02
#endif

StartingModeC:
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin

		MOVF	RAMportA,w
		BTFSC	Flag,_ActiveInterval
		IORLW	(1<<_Out)
		MOVWF	PORTA

			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin

			BTFSC	Flag,_FirstEntryDone
			GOTO	Skip01
			BSF	Flag,_FirstEntryDone
			DECF	TimeoutCounterL,f
			INCF	TimeoutCounterL,w
			BTFSS	STATUS,Z
			GOTO	SkipRet01
			DECF	TimeoutCounterH,f
			INCF	TimeoutCounterH,w
			BTFSS	STATUS,Z
			GOTO	SkipRet
; timeout occured
		CALL	GreenLEDoff
		GOTO	RegulatingMode
Skip01:
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
			NOP
SkipRet01:
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
SkipRet:
; reload TimeoutCounter if button released
			MOVLW	HIGH	_StartingModeTimeout
			BTFSS	Flag,_ButtonPressed
			MOVWF	TimeoutCounterH
			MOVLW	LOW	_StartingModeTimeout
			BTFSS	Flag,_ButtonPressed
			MOVWF	TimeoutCounterL

			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
; disable out
		MOVF	RAMportA,w
		MOVWF	PORTA

			DECF	CalibratedDelayValue,f
			BTFSS	STATUS,Z
			GOTO	StartingMode04
; enable out
	BSF	Flag,_ActiveInterval
		CALL	LED_BarRefresh
			GOTO	StartingModeC
StartingMode04:
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
		CALL	LED_BarRefresh
			GOTO	StartingModeC	; 40 commands this cycle

StartingModeFin:
; disable out
			MOVF	RAMportA,w
			MOVWF	PORTA
	CALL	GreenLEDon
;			CALL	UpdateGreenLED	; 20
			GOTO	StartingMode00	; loop

#if 1
;--------------------------------------------------------------------
; If button pressed then smoothly set power from nominal (PowerLevel) to zero
; if button pressed second time then switch off (immediately)
StoppingMode:
; turn off power
		BSF	Flag,_StartOrStop
		GOTO	StartingModeBegin
;--------------------------------------------------------------------
StoppingModeExit:
			CALL	DisableOut
			CALL	GreenLEDoff
			CALL	LED_BarReset
			CALL	SetStatusToOff
			GOTO	WaitForButtonOff
#endif

;--------------------------------------------------------------------
; Control power and flash the LED accordingly (PWM max 1 sec)
; Exit to MainMode on (inactive) timeout
RegulatingMode:
			CALL	LED_BarReset
	MOVLW	(1<<_Out)^0xFF
	ANDWF	RAMportA,f
			CLRF	LED_PowerCounter

			MOVLW	_ButtonEnable
			MOVWF	ButtonEnableCounter

			MOVLW	HIGH	_ButtonInactiveTimeout
			MOVWF	TimeoutCounterH
			MOVLW	LOW	_ButtonInactiveTimeout
			MOVWF	TimeoutCounterL

			BCF	Flag,_ButtonPressed
			BCF	Flag,_PressFlag
RegulatingMode00:
			CLRWDT
			BCF	Flag,_FirstEntryDone

; wait for zero voltage pulse to start
RegulatingMode01:
			BTFSC	PORTA,_NotZeroDet
			GOTO	RegulatingMode01
; keyb processing
; timing: 
; keyb processing
; timing: 17+7
		BTFSC	Flag,_PressFlag
		GOTO	RM_ButtonProcPressed
;
		BTFSS	Flag,_ButtonPressed
		GOTO	RegulatingModeB02
; change direction
	MOVLW	(1<<_Direction)
	XORWF	Flag,f
	BSF	Flag,_PressFlag
	GOTO	RM_ButtonProcRet01
RM_ButtonProcRet00:
	NOP
RM_ButtonProcRet01:
	NOP
	GOTO	$+1
	GOTO	$+1
	GOTO	RM_ButtonProcRet
RM_ButtonProcPressed:
	BTFSS	Flag,_ButtonPressed
	BCF	Flag,_PressFlag
RegulatingModeB02:
	BTFSS	Flag,_ButtonPressed
	GOTO	RM_ButtonProcRet00
;MainCycleA01:
#if 1
	DECF	ButtonEnableCounter,f
	INCF	ButtonEnableCounter,w
	BTFSS	STATUS,Z
	GOTO	RM_ButtonProcRet01		;
	MOVLW	_ButtonEnable
	MOVWF	ButtonEnableCounter
#endif
	BTFSS	Flag,_Direction
	GOTO	RM_IncPwr
; Dec PWR
	DECF	PowerLevel,f
		MOVLW	_MinimumPowerLevel-1
	SUBWF	PowerLevel,w
		MOVLW	_MinimumPowerLevel
	BTFSC	STATUS,Z
		MOVWF	PowerLevel
	GOTO	RM_ButtonProcRet
RM_IncPwr:
	INCF	PowerLevel,f
	MOVLW	D'99'+1
	SUBWF	PowerLevel,w
	BTFSC	STATUS,Z
	DECF	PowerLevel,f
RM_ButtonProcRet:
	CALL	UpdateLED_Bar
	BCF	Flag,_ButtonPressed

	BCF	Flag,_ActiveInterval
			MOVF	PowerLevel,w
			CALL	GetTimingValue
			MOVWF	CalibratedDelayValue

; wait for zero voltage pulse to finish
RegulatingMode02:
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingMode02
RegulatingModeC:
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
; activate output if needed
		MOVF	RAMportA,w
		BTFSC	Flag,_ActiveInterval
		IORLW	(1<<_Out)
		MOVWF	PORTA

		BTFSS	PORTA,_NotButton
		BSF	Flag,_ButtonPressed

			BTFSC	Flag,_FirstEntryDone
			GOTO	RM_Skip01
			BSF	Flag,_FirstEntryDone
			DECF	TimeoutCounterL,f
			INCF	TimeoutCounterL,w
			BTFSS	STATUS,Z
			GOTO	RM_SkipRet01
			DECF	TimeoutCounterH,f
			INCF	TimeoutCounterH,w
			BTFSS	STATUS,Z
			GOTO	RM_SkipRet
; timeout occured
; disable out
		MOVF	RAMportA,w
;		ANDLW	(1<<_Out)^0xFF
		MOVWF	PORTA

			CALL	GreenLEDon
	MOVF	PowerLevel,w
	MOVWF	PowerLevelS
	CALL	SetEE_PowerData
		CALL	GreenLEDoff
			GOTO	MainMode
;			GOTO	RM_SkipRet
RM_Skip01:
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
RM_SkipRet01:		NOP

			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
RM_SkipRet:
; reload TimeoutCounter if button pressed
			MOVLW	HIGH	_ButtonInactiveTimeout
			BTFSC	Flag,_ButtonPressed
			MOVWF	TimeoutCounterH
			MOVLW	LOW	_ButtonInactiveTimeout
			BTFSC	Flag,_ButtonPressed
			MOVWF	TimeoutCounterL

			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
; disable out
		MOVF	RAMportA,w
		MOVWF	PORTA
;			BTFSS	PORTA,_NotZeroDet
;			GOTO	RegulatingModeFin

			DECF	CalibratedDelayValue,f
			BTFSS	STATUS,Z
			GOTO	RegulatingMode04
; enable out
		BSF	Flag,_ActiveInterval
		CALL	LED_BarRefresh
			GOTO	RegulatingModeC
RegulatingMode04:
		CALL	LED_BarRefresh
			GOTO	RegulatingModeC	; 40 commands this cycle

RegulatingModeFin:
; disable out
			MOVF	RAMportA,w
			MOVWF	PORTA
			CALL	UpdateGreenLED	; 20
			GOTO	RegulatingMode00

;--------------------------------------------------------------------
; Control power and flash the LED accordingly (PWM max 1 sec)
; Exit to StoppingMode on button press
MainMode:
		CALL	LED_BarReset
		CALL	UpdateLED_Bar

	MOVLW	(1<<_Out)^0xFF
	ANDWF	RAMportA,f
			CLRF	LED_PowerCounter

			MOVLW	_ButtonEnable
			MOVWF	ButtonEnableCounter

			BCF	Flag,_ButtonPressed
MainMode00:
	BCF	Flag,_ActiveInterval
			CLRWDT
		BCF	Flag,_FirstEntryDone

; wait for zero voltage pulse to start
MainMode01:
			BTFSC	PORTA,_NotZeroDet
			GOTO	MainMode01

			MOVF	PowerLevel,w
			CALL	GetTimingValue
			MOVWF	CalibratedDelayValue

; wait for zero voltage pulse to finish
MainMode02:
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainMode02
MainModeC:
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
; activate output if needed
		MOVF	RAMportA,w
		BTFSC	Flag,_ActiveInterval
		IORLW	(1<<_Out)
		MOVWF	PORTA

		BTFSS	PORTA,_NotButton
		BSF	Flag,_ButtonPressed

#if 0
; 20
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin

			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
#else
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			MOVLW	D'3'
			MOVWF	LoopCounter
MM_Loop01:
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			DECFSZ	LoopCounter,f
			GOTO	MM_Loop01	; *5
#endif

			BTFSC	Flag,_ButtonPressed
			GOTO	StoppingMode
; disable out
		MOVF	RAMportA,w
		MOVWF	PORTA

			DECF	CalibratedDelayValue,f
			BTFSS	STATUS,Z
			GOTO	MainMode04
; enable out
		BSF	Flag,_ActiveInterval
		CALL	LED_BarRefresh
			GOTO	MainModeC
MainMode04:
		CALL	LED_BarRefresh
			GOTO	MainModeC	; 40 commands this cycle

MainModeFin:
; disable out
			MOVF	RAMportA,w
			MOVWF	PORTA
	CALL	GreenLEDoff
;		CALL	UpdateGreenLED	; 20
			GOTO	MainMode00

;--------------------------------------------------------------------
; update the LED (PWM with period 1 sec) according to PowerLevel
; timing: 16+4
UpdateGreenLED:
			INCF	LED_PowerCounter,f
			MOVLW	D'100'
			SUBWF	LED_PowerCounter,w
			BTFSC	STATUS,C
			CLRF	LED_PowerCounter
			MOVF	PowerLevel,w
			SUBWF	LED_PowerCounter,w
			BCF	Flag,_LED
			BTFSS	STATUS,C
			BSF	Flag,_LED

			MOVF	RAMportA,w
			IORLW	(1<<_GreenLED)
			BTFSS	Flag,_LED
			XORLW	(1<<_GreenLED)
			MOVWF	RAMportA
			MOVWF	PORTA
			RETURN
;--------------------------------------------------------------------
; Timing: 46
; in: PowerLevel
; out: LED_StateH, LED_StateL
UpdateLED_Bar:
		CLRF	LED_StateH
		CLRF	LED_StateL
		MOVLW	D'7'
		SUBWF	PowerLevel,w
		BTFSC	STATUS,C
		BSF	LED_StateH,1
		MOVLW	D'17'
		SUBWF	PowerLevel,w
		BTFSC	STATUS,C
		BSF	LED_StateH,0
		MOVLW	D'27'
		SUBWF	PowerLevel,w
		BTFSC	STATUS,C
		BSF	LED_StateL,7
		MOVLW	D'37'
		SUBWF	PowerLevel,w
		BTFSC	STATUS,C
		BSF	LED_StateL,6
		MOVLW	D'47'
		SUBWF	PowerLevel,w
		BTFSC	STATUS,C
		BSF	LED_StateL,5
		MOVLW	D'57'
		SUBWF	PowerLevel,w
		BTFSC	STATUS,C
		BSF	LED_StateL,4
		MOVLW	D'67'
		SUBWF	PowerLevel,w
		BTFSC	STATUS,C
		BSF	LED_StateL,3
		MOVLW	D'77'
		SUBWF	PowerLevel,w
		BTFSC	STATUS,C
		BSF	LED_StateL,2
		MOVLW	D'87'
		SUBWF	PowerLevel,w
		BTFSC	STATUS,C
		BSF	LED_StateL,1
		MOVLW	D'97'
		SUBWF	PowerLevel,w
		BTFSC	STATUS,C
		BSF	LED_StateL,0
		RETURN
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
; timing: 7 (incl. CALL)
GreenLEDon:
			BSF	RAMportA,_GreenLED
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN
;--------------------------------------------------------------------
; timing: 7 (incl. CALL)
GreenLEDoff:
			BCF	RAMportA,_GreenLED
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN
;--------------------------------------------------------------------
DisableOut:
			BCF	RAMportA,_Out
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if button is pressed
HW_ButtonCheck:
			MOVLW	(1<<_NotButton)
			ANDWF	PORTA,w
			RETURN

;--------------------------------------------------------------------
; in: w=PowerLevel (00..D'100')
GetTimingValue:
		SUBLW	D'100'
		MOVWF	Offset
		
		MOVF	Offset,w		; check for range
		SUBLW	TimingTableEnd-TimingTable-1
		BTFSS	STATUS,C
		GOTO	GetTimingValueError		;C=0 if (-)

		MOVLW	LOW TimingTable		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH TimingTable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH

		MOVF	Offset,w
;#if (TimingTable>>8)!=(TimingTableEnd>>8)
;	Error "Segment Error"
;#endif
		MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
GetTimingValueError:
; align to the nearest xnn00 address
;		org	(($>>8)+1)*D'256'
TimingTable:
#if LOOP_TIME==D'40'
; for 40mks loop
		RETLW	D'1'	; 100%

		RETLW	D'16'	; 99%
		RETLW	D'23'	; 98%
		RETLW	D'28'	; 97%
		RETLW	D'32'	; 96%
		RETLW	D'36'	; 95%
		RETLW	D'39'	; 94%
		RETLW	D'43'	; 93%
		RETLW	D'46'	; 92%
		RETLW	D'48'	; 91%
		RETLW	D'51'	; 90%

		RETLW	D'54'
		RETLW	D'56'
		RETLW	D'59'
		RETLW	D'61'
		RETLW	D'63'
		RETLW	D'65'
		RETLW	D'68'
		RETLW	D'70'
		RETLW	D'72'
		RETLW	D'74'

		RETLW	D'76'
		RETLW	D'78'
		RETLW	D'80'
		RETLW	D'81'
		RETLW	D'83'
		RETLW	D'85'
		RETLW	D'87'
		RETLW	D'89'
		RETLW	D'91'
		RETLW	D'92'

		RETLW	D'94'
		RETLW	D'96'
		RETLW	D'97'
		RETLW	D'99'
		RETLW	D'101'
		RETLW	D'102'
		RETLW	D'104'
		RETLW	D'106'
		RETLW	D'107'
		RETLW	D'109'

		RETLW	D'111'
		RETLW	D'112'
		RETLW	D'114'
		RETLW	D'115'
		RETLW	D'117'
		RETLW	D'119'
		RETLW	D'120'
		RETLW	D'122'
		RETLW	D'123'
		RETLW	D'125'
		RETLW	D'127'

		RETLW	D'128'
		RETLW	D'130'
		RETLW	D'131'
		RETLW	D'133'
		RETLW	D'135'
		RETLW	D'136'
		RETLW	D'138'
		RETLW	D'139'
		RETLW	D'141'
		RETLW	D'143'

		RETLW	D'144'
		RETLW	D'146'
		RETLW	D'148'
		RETLW	D'149'
		RETLW	D'151'
		RETLW	D'153'
		RETLW	D'154'
		RETLW	D'156'
		RETLW	D'158'
		RETLW	D'159'

		RETLW	D'161'
		RETLW	D'163'
		RETLW	D'165'
		RETLW	D'167'
		RETLW	D'169'
		RETLW	D'170'
		RETLW	D'172'
		RETLW	D'174'
		RETLW	D'176'
		RETLW	D'178'

		RETLW	D'180'
		RETLW	D'182'
		RETLW	D'185'
		RETLW	D'187'
		RETLW	D'189'
		RETLW	D'191'
		RETLW	D'194'
		RETLW	D'196'
		RETLW	D'199'
		RETLW	D'202'

		RETLW	D'204'
		RETLW	D'207'
		RETLW	D'211'
		RETLW	D'214'
		RETLW	D'218'
		RETLW	D'222'
		RETLW	D'227'
		RETLW	D'234'
		RETLW	D'240'	; D'250'	; 0%
#endif
#if LOOP_TIME==D'80'
; for 80mks loop
		RETLW	D'1'	; 100%

		RETLW	D'8'	; 99%
		RETLW	D'11'	; 98%
		RETLW	D'14'	; 97%
		RETLW	D'16'	; 96%
		RETLW	D'18'	; 95%
		RETLW	D'20'	; 94%
		RETLW	D'21'	; 93%
		RETLW	D'24'	; 92%
		RETLW	D'24'	; 91%
		RETLW	D'26'	; 90%

		RETLW	D'27'
		RETLW	D'28'
		RETLW	D'29'
		RETLW	D'31'
		RETLW	D'32'
		RETLW	D'33'
		RETLW	D'34'
		RETLW	D'35'
		RETLW	D'36'
		RETLW	D'37'
		          
		RETLW	D'38'
		RETLW	D'39'
		RETLW	D'40'
		RETLW	D'41'
		RETLW	D'42'
		RETLW	D'43'
		RETLW	D'43'
		RETLW	D'44'
		RETLW	D'45'
		RETLW	D'46'

		RETLW	D'47'
		RETLW	D'48'
		RETLW	D'49'
		RETLW	D'50'
		RETLW	D'50'
		RETLW	D'51'
		RETLW	D'52'
		RETLW	D'53'
		RETLW	D'54'
		RETLW	D'54'

		RETLW	D'55'
		RETLW	D'56'
		RETLW	D'57'
		RETLW	D'58'
		RETLW	D'59'
		RETLW	D'59'
		RETLW	D'60'
		RETLW	D'61'
		RETLW	D'62'
		RETLW	D'63'
		RETLW	D'63'

		RETLW	D'64'
		RETLW	D'65'
		RETLW	D'66'
		RETLW	D'66'
		RETLW	D'67'
		RETLW	D'68'
		RETLW	D'69'
		RETLW	D'70'
		RETLW	D'71'
		RETLW	D'71'

		RETLW	D'72'
		RETLW	D'73'
		RETLW	D'74'
		RETLW	D'75'
		RETLW	D'75'
		RETLW	D'76'
		RETLW	D'77'
		RETLW	D'78'
		RETLW	D'79'
		RETLW	D'80'

		RETLW	D'81'
		RETLW	D'82'
		RETLW	D'82'
		RETLW	D'83'
		RETLW	D'84'
		RETLW	D'85'
		RETLW	D'86'
		RETLW	D'87'
		RETLW	D'88'
		RETLW	D'89'

		RETLW	D'90'
		RETLW	D'91'
		RETLW	D'92'
		RETLW	D'93'
		RETLW	D'94'
		RETLW	D'96'
		RETLW	D'97'
		RETLW	D'98'
		RETLW	D'99'
		RETLW	D'101'

		RETLW	D'102'
		RETLW	D'104'
		RETLW	D'105'
		RETLW	D'107'
		RETLW	D'109'
		RETLW	D'111'
		RETLW	D'114'
		RETLW	D'117'
		RETLW	D'119'	; D'125'	; 0%
#endif

TimingTableEnd:

;--------------------------------------------------------------------
; Write PowerLevel to EEPROM
SetEE_PowerData:
; verify checksum
			MOVLW	EE_ChecksumH
			MOVWF	EE_Address
			CALL	EE_Read
			MOVLW	HIGH	_EE_Checksum
			SUBWF	EE_Data,w
			BTFSS	STATUS,Z
			CALL	EE_Init
; read values from EEPROM
			MOVLW	EE_Ptr
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	Ptr
; verify range
			MOVLW	_EE_PowerDataLength
			SUBWF	Ptr,w
			BTFSC	STATUS,C
			GOTO	PtrRangeError
; update counter
			MOVLW	EE_PowerDataArea
			ADDWF	Ptr,w
			ADDWF	Ptr,w
			ADDLW	EE_WriteCounter
			MOVWF	EE_Address
			CALL	EE_Read
			INCF	EE_Data,f
			CALL	EE_Write
; verify if we used current location 256 times
			MOVF	EE_Data,w
			BTFSS	STATUS,Z
			GOTO	SetEE_PowerData01
; increment Ptr
			INCF	Ptr,f
			MOVLW	_EE_PowerDataLength
			SUBWF	Ptr,w
			BTFSC	STATUS,C
			CLRF	Ptr		; Ptr>=nn

			MOVLW	EE_Ptr
			MOVWF	EE_Address
			MOVF	Ptr,w
			MOVWF	EE_Data
			CALL	EE_Write
; reset EE_WriteCounter to zero
			MOVLW	EE_PowerDataArea+EE_WriteCounter
			ADDWF	Ptr,w
			ADDWF	Ptr,w
			MOVWF	EE_Address
			MOVLW	0x00
			MOVWF	EE_Data
			CALL	EE_Write
SetEE_PowerData01:
; write power data
			MOVLW	EE_PowerDataArea+EE_PowerData
			ADDWF	Ptr,w
			ADDWF	Ptr,w
			MOVWF	EE_Address
			MOVF	PowerLevel,w
			MOVWF	EE_Data
			CALL	EE_Write
; read power
;			MOVLW	EE_PowerDataArea+EE_PowerData
;			ADDWF	Ptr,w
;			ADDWF	Ptr,w
;			MOVWF	EE_Address
;			CALL	EE_Read
;			MOVWF	PowerLevel
			RETURN

;--------------------------------------------------------------------
; Read PowerLevel from EEPROM
GetEE_PowerData:
; verify checksum
			MOVLW	EE_ChecksumH
			MOVWF	EE_Address
			CALL	EE_Read
			MOVLW	HIGH	_EE_Checksum
			SUBWF	EE_Data,w
			BTFSS	STATUS,Z
			GOTO	EE_Init

			MOVLW	EE_ChecksumL
			MOVWF	EE_Address
			CALL	EE_Read
			MOVLW	LOW	_EE_Checksum
			SUBWF	EE_Data,w
			BTFSS	STATUS,Z
			GOTO	EE_Init
			GOTO	GetEE_PowerData01
EE_Init:
; initialize pointer and set checksum
; renew checksum
			MOVLW	EE_Ptr
			MOVWF	EE_Address
			CLRF	EE_Data
			CALL	EE_Write

			MOVLW	EE_ChecksumH
			MOVWF	EE_Address
			MOVLW	HIGH	_EE_Checksum
			MOVWF	EE_Data
			CALL	EE_Write

			MOVLW	EE_ChecksumL
			MOVWF	EE_Address
			MOVLW	LOW	_EE_Checksum
			MOVWF	EE_Data
			CALL	EE_Write
; reset EE_Ptr to zero
			MOVLW	EE_PowerDataArea+EE_Ptr
			MOVWF	EE_Address
			CLRF	EE_Data
			CALL	EE_Write

; reset EE_WriteCounter to zero
			MOVLW	EE_PowerDataArea+EE_WriteCounter
			MOVWF	EE_Address
			CLRF	EE_Data
			CALL	EE_Write
; set initial power data to 0x01
			MOVLW	EE_PowerDataArea+EE_PowerData
			MOVWF	EE_Address
			MOVLW	0x01
			MOVWF	EE_Data
			CALL	EE_Write
; continue
GetEE_PowerData01:
; read values from EEPROM
			MOVLW	EE_Ptr
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	Ptr
; verify range
			MOVLW	_EE_PowerDataLength
			SUBWF	Ptr,w
			BTFSC	STATUS,C
			GOTO	PtrRangeError
; read power
			MOVLW	EE_PowerDataArea
			ADDWF	Ptr,w
			ADDWF	Ptr,w
			ADDLW	EE_PowerData
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	PowerLevel
; verify range
			MOVLW	D'100'+1
			SUBWF	PowerLevel,w
			MOVLW	0x00
			BTFSC	STATUS,C
			MOVWF	PowerLevel	; if PowerLevel>=D'101'
			RETURN
;--------------------------------------------------------------------
PtrRangeError:
			GOTO	CriticalError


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
SetStatusToOn:
		CALL	GetOnOffStatus
		BTFSC	STATUS,Z	; already set
		CALL	ChangeOnOffStatus
		RETURN
;--------------------------------------------------------------------
SetStatusToOff:
		CALL	GetOnOffStatus
		BTFSS	STATUS,Z	; already clear
		CALL	ChangeOnOffStatus
		RETURN

;--------------------------------------------------------------------
; modify EEPROM (EE_PowerArea)
ChangeOnOffStatus:
			MOVLW	EE_PowerArea
			MOVWF	EE_Address
GetOnOffStatus00:
			MOVLW	0x80
			MOVWF	BitMask
			CALL	EE_Read
ChangeOnOffStatus01:
			MOVF	BitMask,w
			ANDWF	EE_Data,w
			BTFSC	STATUS,Z
			GOTO	ChangeOnOffStatus02
; check next bit
			BCF	STATUS,C
			RRF	BitMask,f
			BTFSS	STATUS,C
			GOTO	ChangeOnOffStatus01
; check next byte
			INCF	EE_Address,f
			MOVLW	EE_PowerArea+_EE_PowerAreaLength
			SUBWF	EE_Address,w
			BTFSS	STATUS,Z
			GOTO	GetOnOffStatus00
			GOTO	ChangeOnOffStatus03
; current bit of EEPROM is zero - set it to one
ChangeOnOffStatus02:
			MOVF	BitMask,w
			IORWF	EE_Data,f
			CALL	EE_Write
			GOTO	ChangeOnOffStatusRet
; all bit of EEPROM area are '1' - set them to zeroes
ChangeOnOffStatus03:
			MOVLW	EE_PowerArea
			MOVWF	EE_Address
			MOVLW	0x00
			MOVWF	EE_Data
ChangeOnOffStatus03f:
			CALL	EE_Write
			INCF	EE_Address,f
			MOVLW	EE_PowerArea+_EE_PowerAreaLength
			SUBWF	EE_Address,w
			BTFSS	STATUS,Z
			GOTO	ChangeOnOffStatus03f
			GOTO	ChangeOnOffStatusRet
ChangeOnOffStatusRet:
			RETURN
;--------------------------------------------------------------------
; Get device state from EEROM (EE_PowerArea)
; out: zero flag is set if OFF
GetOnOffStatus:
			CLRF	Checksum
			MOVLW	EE_PowerArea
			MOVWF	EE_Address
GetOnOffStatus01:
			CALL	EE_Read
;			MOVF	EE_Data,w
			XORWF	Checksum,f
			INCF	EE_Address,f
			MOVLW	EE_PowerArea+_EE_PowerAreaLength
			SUBWF	EE_Address,w
			BTFSS	STATUS,Z
			GOTO	GetOnOffStatus01

; calculate parity
			MOVF	Checksum,w
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			ANDLW	0x01

			RETURN
;--------------------------------------------------------------------
EE_RangeError:
			GOTO	CriticalError
;--------------------------------------------------------------------
EE_WriteError:
			GOTO	CriticalError
;--------------------------------------------------------------------
FreqCriticalError:
			GOTO	CriticalError
;--------------------------------------------------------------------
CriticalError:
			CALL	DisableOut
			CALL	LED_BarInit
			MOVLW	0x03
			MOVWF	LED_StateH
			MOVLW	0xFF
			MOVWF	LED_StateL
CriticalError00:
		MOVLW	0x00
		MOVWF	DelayValueH
			CALL	GreenLEDon
CriticalError01:
			CALL	LED_BarRefresh
			DECFSZ	DelayValueH,f
			GOTO	CriticalError01

			CALL	GreenLEDoff
CriticalError02:
			CALL	LED_BarRefresh
			DECFSZ	DelayValueH,f
			GOTO	CriticalError02
			GOTO	CriticalError00
#if 0
;--------------------------------------------------------------------
Delay:
			CLRF	DelayValueL
Delay01:
			CLRWDT
			DECFSZ	DelayValueL,f
			GOTO	Delay01
			RETURN
#endif
;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F630
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

			CLRF	INTCON

; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON

			CLRF	PIR1
; frequency calibration
;			MOVLW	0xFF	; Maximum frequency
			MOVLW	0x80	; center frequency

			BSF	STATUS,RP0
	        	MOVWF	OSCCAL & 0x7F

			MOVLW	(1<<NOT_GPPU)|(1<<INTEDG)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			MOVWF	OPTION_REG & 0x7F
			BCF	STATUS,RP0

#endif
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTB
			BCF	STATUS,RP0

			RETURN

;--------------------------------------------------------------------
			END
