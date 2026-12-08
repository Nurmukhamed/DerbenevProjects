; modified: 2004-0423 (originally from SMGUARD project)
; modified: 2004-1210
; destination: PIC16

_NiMhBatteryCapacity	EQU	D'1800'		; mAh

; delta temperature is checked during that time (1 unit is about 1 minute)
_DeltaTemperatureCheckInterval	EQU	D'5'

_DeltaTemperature		EQU	D'3'	; Degrees C
; interval for checking delta voltage (number of loops)
; one loop is about 1 second
_BatteryLoopCounter	EQU	D'60'

_BatteryVoltageChargeModeAbsMax	EQU	0x0330	; 3.30=1.65*2
_BatteryTemperatureMaxAllowed	EQU	D'45'

;--------------------------------------------------------------------
; Maximum time allowed for charge mode 2 (Conditioning charge)
_ChargeMode2_Timeout	EQU	D'3600'	; about 1 hour

;--------------------------------------------------------------------
; Maximum time allowed for charge mode (Maintenance charge)
_ChargeModeM_Timeout	EQU	D'60'	; about 1 min

;--------------------------------------------------------------------
; Idle time to wait
_ChargeModeWaitIdleTimeout	EQU	D'60'*D'10'	; about 10 min

; if less then consider it as power loss
_MinimumInputVoltage		EQU	0x05	; in BCD format

_MinimumValidInputVoltage	EQU	0x07	; in BCD format
_MaximumValidInputVoltage	EQU	0x16	; in BCD format

;--------------------------------------------------------------------
; Maximum time allowed for ReplaceBattery mode
_ReplaceBatteryTimeout	EQU	D'3600'*D'10'	; for about 10 hours

;--------------------------------------------------------------------
; Maximum time allowed for charge mode 1 (main charge)
_ChargeMode1_Timeout	EQU	D'3600'*D'10'

_BatteryVoltageOverdischarge	EQU	0x0192	; =0.96*2
_BatteryVoltageOvercharge	EQU	0x0300	; =1.50*2

_ChargeCurrentMode1max		EQU	_NiMhBatteryCapacity*7/D'10'/D'10' ; 0.7C *10mA
_ChargeCurrentMode1		EQU	_NiMhBatteryCapacity*4/D'10'/D'10' ; 0.4C *10mA
_ChargeCurrentModeMmax		EQU	_NiMhBatteryCapacity*2/D'10'/D'10' ; 0.2C *10mA
_ChargeCurrentModeM		EQU	_NiMhBatteryCapacity*2/D'10'/D'100' ; 0.02C *10mA

_BatteryVoltageChargeMode2Fin	EQU	0x0200	; 2.00=1.00*2
_ChargeCurrentMode2		EQU	_NiMhBatteryCapacity*8/D'10'/D'100' ; 0.08C *10mA

_BatteryVoltageChargeRestart	EQU	0x0240	; 2.40=1.20*2

_ChargeCurrentIdle		EQU	0x0002+1
_BatteryTemperatureNormal	EQU	D'33'
_BatteryVoltageChargeMode2Max	EQU	0x0310	; 3.10=1.55*2

;--------------------------------------------------------------------
_MaxPWM_Level			EQU	0x7F

;--------------------------------------------------------------------
Return0xFF:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
ReturnZero:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
SetBatteryChargeTimerRpl:
			MOVLW	HIGH	_ReplaceBatteryTimeout
			MOVWF	BatteryChargeTimerH
			MOVLW	LOW	_ReplaceBatteryTimeout
			MOVWF	BatteryChargeTimerL
			RETURN
;--------------------------------------------------------------------
SetBatteryChargeTimerMode1:
			MOVLW	HIGH	_ChargeMode1_Timeout
			MOVWF	BatteryChargeTimerH
			MOVLW	LOW	_ChargeMode1_Timeout
			MOVWF	BatteryChargeTimerL
			RETURN
;--------------------------------------------------------------------
SetBatteryChargeTimerWaitIdle:
			MOVLW	HIGH	_ChargeModeWaitIdleTimeout
			MOVWF	BatteryChargeTimerH
			MOVLW	LOW	_ChargeModeWaitIdleTimeout
			MOVWF	BatteryChargeTimerL
			RETURN
;--------------------------------------------------------------------
SetBatteryChargeTimerModeM:
			MOVLW	HIGH	_ChargeModeM_Timeout
			MOVWF	BatteryChargeTimerH
			MOVLW	LOW	_ChargeModeM_Timeout
			MOVWF	BatteryChargeTimerL
			RETURN
;--------------------------------------------------------------------
SetBatteryChargeTimerMode2:
			MOVLW	HIGH	_ChargeMode2_Timeout
			MOVWF	BatteryChargeTimerH
			MOVLW	LOW	_ChargeMode2_Timeout
			MOVWF	BatteryChargeTimerL
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if countdown finished
DecBatteryChargeTimer:
; check for 0xFFFF
			INCF	BatteryChargeTimerH,w
			BTFSS	STATUS,Z
			GOTO	DecBatteryChargeTimer01
			INCF	BatteryChargeTimerL,w
			BTFSS	STATUS,Z
			GOTO	DecBatteryChargeTimer01
; counting finished
			GOTO	ReturnZero
;			BSF	STATUS,Z
;			RETURN
DecBatteryChargeTimer01:
			DECF	BatteryChargeTimerL,f
			INCF	BatteryChargeTimerL,w
			BTFSC	STATUS,Z
			DECF	BatteryChargeTimerH,f
DecBatteryChargeTimerRet:
			GOTO	Return0xFF
;			BCF	STATUS,Z
;			RETLW	0xFF
			
;--------------------------------------------------------------------
; Fixed Timing:
; Battery Main process (subprocess)
ProcessBatteryMain:
#if 1
; check process state change
			MOVF	BatteryMainProcessStatePrev,w
			SUBWF	BatteryMainProcessState,w
			BTFSC	STATUS,Z
			GOTO	ProcessBatterySame
; process state changed
; trace this event
		CALL	T_DisplayCRLF
		MOVLW	'B'
		CALL	T_SendCharM
		MOVF	BatteryMainProcessStatePrev,w
		CALL	DisplayHexValue
		MOVLW	'>'
		CALL	T_SendCharM
		MOVF	BatteryMainProcessState,w
		CALL	DisplayHexValue
		CALL	T_DisplayCRLF

		MOVF	BatteryMainProcessState,w
		MOVWF	BatteryMainProcessStatePrev
ProcessBatterySame:
#endif
				MOVLW	_NumberOfBatteryMainProcStates
				SUBWF	BatteryMainProcessState,w			; W:=State-nn
				BTFSC	STATUS,C
				GOTO	BATTERY_MainBranchError		; C=0 if (-)
				MOVF	BatteryMainProcessState,w
				MOVWF	OffsetL

				MOVLW	LOW BATTERY_MainBranch_Table	;
				ADDWF	OffsetL,f		;
				MOVLW	HIGH BATTERY_MainBranch_Table
				BTFSC	STATUS,C
				ADDLW	1
				MOVWF	PCLATH
				MOVF	OffsetL,w		
				MOVWF	PCL			; load computed offset in PCL
BATTERY_MainBranch_Table:
_BatteryMainInitState		EQU	($-BATTERY_MainBranch_Table)
				GOTO	BatteryMainInitState		; 0
_BatteryMainChkSrcVoltageState	EQU	($-BATTERY_MainBranch_Table)
				GOTO	BatteryMainChkSrcVoltageState	; 1
_CheckBatteryVoltageIdleState	EQU	($-BATTERY_MainBranch_Table)
				GOTO	CheckBatteryVoltageIdleState	; 2
_BatteryChargeMode1A_State	EQU	($-BATTERY_MainBranch_Table)
				GOTO	BatteryChargeMode1A_State	; 3
_BatteryChargeMode1B_State	EQU	($-BATTERY_MainBranch_Table)
				GOTO	BatteryChargeMode1B_State	; 4
_BatteryChargeMode1C_State	EQU	($-BATTERY_MainBranch_Table)
				GOTO	BatteryChargeMode1C_State	; 5
_BatteryChargeMode2_State	EQU	($-BATTERY_MainBranch_Table)
				GOTO	BatteryChargeMode2_State	; 6
_BatteryChargeModeM_State	EQU	($-BATTERY_MainBranch_Table)
				GOTO	BatteryChargeModeM_State	; 7
_BatteryChargedState		EQU	($-BATTERY_MainBranch_Table)
				GOTO	BatteryChargedState		; 8
_BatteryChargeErrorState	EQU	($-BATTERY_MainBranch_Table)
				GOTO	BatteryChargeErrorState		; 9
_BatteryOverheatState		EQU	($-BATTERY_MainBranch_Table)
				GOTO	BatteryOverheatState
_ReplaceBatteryState		EQU	($-BATTERY_MainBranch_Table)
				GOTO	ReplaceBatteryState
BATTERY_MainBranchTable_End		EQU	$
_NumberOfBatteryMainProcStates	EQU	(BATTERY_MainBranchTable_End-BATTERY_MainBranch_Table)
BATTERY_MainBranchError:		
; System error
				MOVLW	_BATTERY_MainBranchError	; error code
				GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
ProcessBatteryMainInit:
; external routine
				MOVLW	_BatteryMainInitState
				MOVWF	BatteryMainProcessState
				RETURN
;--------------------------------------------------------------------
BatteryMainInitState:
				CALL	PWM_LevelInit
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState

				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
			CALL	SetBatteryLED_None

				RETURN

;--------------------------------------------------------------------
BatteryMainChkSrcVoltageState:
				CALL	CheckInputVoltageValidity
				BTFSS	STATUS,Z
				GOTO	BatteryMainChkSrcVoltageState00a
; external entry
PowerLossEntryPoint:
; power loss
;				CALL	ClearSourcePowerPresenseFlag
				CALL	PWM_LevelInit
; Disable current detect sensors (disconnect GND) and battery voltage measure
				BSF	STATUS,RP0
				BSF	PORTB,_GND_Conn	; TRISB
				BCF	STATUS,RP0

				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_None
				GOTO	BatteryMainChkSrcVoltageStateRet

BatteryMainChkSrcVoltageState00a:
				CALL	CheckInputVoltageRange
				BTFSS	STATUS,Z
				GOTO	BatteryMainChkSrcVoltageState00b
; source voltage is out of specified range
InvalidPowerEntryPoint:
;				CALL	ClearSourcePowerPresenseFlag
				CALL	PWM_LevelInit
				MOVLW	_BATTERY_LED_BadSourceVoltage	; _BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
			CALL	SetBatteryLED_Red
				GOTO	BatteryMainChkSrcVoltageStateRet
; Source voltage is OK.
BatteryMainChkSrcVoltageState00b:
;				CALL	SetSourcePowerPresenseFlag
				CALL	PWM_LevelInit
				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_None
				MOVLW	_CheckBatteryVoltageIdleState
				MOVWF	BatteryMainProcessState
;				GOTO	BatteryMainChkSrcVoltageStateRet
BatteryMainChkSrcVoltageStateRet:
				RETURN

;--------------------------------------------------------------------
; out: zero flag is set if not valid range
; (_MinimumValidInputVoltage.._MaximumValidInputVoltage)
CheckInputVoltageRange:
; Check for undervoltage
				MOVLW	_MinimumValidInputVoltage	;
				SUBWF	SourceVoltageI,w
				BTFSC	STATUS,C
				GOTO	CheckInputVoltageRange01
; Overvoltage (SourceVoltageI < _MinimumValidInputVoltage)
				GOTO	CheckInputVoltageRangeErr
CheckInputVoltageRange01:
; Check for overvoltage
				MOVLW	_MaximumValidInputVoltage	;
				SUBWF	SourceVoltageI,w
				BTFSS	STATUS,C
				GOTO	CheckInputVoltageRange02
; Overvoltage (SourceVoltageI >= _MaximumValidInputVoltage)
				CALL	PWM_LevelInit
				GOTO	CheckInputVoltageRangeErr
; Input power is OK
CheckInputVoltageRange02:
			GOTO	Return0xFF
;				BCF	STATUS,Z
;				RETLW	0xFF
CheckInputVoltageRangeErr:
				CALL	PWM_LevelInit
			GOTO	ReturnZero
;				BSF	STATUS,Z
;				RETLW	0x00
;--------------------------------------------------------------------
; out: zero flag is set if power loss
CheckInputVoltageValidity:
				MOVLW	_MinimumInputVoltage
				SUBWF	SourceVoltageI,w
				BTFSC	STATUS,C
				GOTO	CheckInputVoltageValidityRetOk
; SourceVoltageI < _MinimumInputVoltage
				CALL	PWM_LevelInit
			GOTO	ReturnZero
;				BSF	STATUS,Z
;				RETLW	0x00
CheckInputVoltageValidityRetOk:
				GOTO	Return0xFF
;				BCF	STATUS,Z
;				RETLW	0xFF
				
;--------------------------------------------------------------------
CheckBatteryVoltageIdleState:
				MOVLW	HIGH	_ChargeCurrentIdle
				SUBWF	ChargeCurrentH,w
				BTFSS	STATUS,Z
				GOTO	CheckBatteryVoltageIdleState01
				MOVLW	LOW	_ChargeCurrentIdle
				SUBWF	ChargeCurrentL,w
CheckBatteryVoltageIdleState01:
				BTFSS	STATUS,C
				GOTO	CheckBatteryVoltageIdleState01e
; Charge current actually present however it should be none
; HARDWARE ERROR
				GOTO	ChargeErrorEntryPoint
ChargeErrorEntryPoint:
				CALL	PWM_LevelInit
; set timeout
				CALL	SetBatteryChargeErrorTimeout

				MOVLW	_BATTERY_LED_ChargeError
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_Red

				MOVLW	_BatteryChargeErrorState
				MOVWF	BatteryMainProcessState
				GOTO	CheckBatteryVoltageIdleStateR
CheckBatteryVoltageIdleState01e:
; zero ChargeCurrent confirmed OK
; check battery voltage low
				MOVLW	HIGH	_BatteryVoltageOverdischarge
				SUBWF	BatteryVoltageI,w
				BTFSS	STATUS,Z
				GOTO	CheckBatteryVoltageIdleState02
				MOVLW	LOW	_BatteryVoltageOverdischarge
				SUBWF	BatteryVoltageD,w
CheckBatteryVoltageIdleState02:
				BTFSS	STATUS,C
				GOTO	CheckBatteryVoltageIdleState02e
; Battery voltage > _BatteryVoltageOverdischarge
; check battery voltage high
				MOVLW	HIGH	_BatteryVoltageOvercharge
				SUBWF	BatteryVoltageI,w
				BTFSS	STATUS,Z
				GOTO	CheckBatteryVoltageIdleState03
				MOVLW	LOW	_BatteryVoltageOvercharge
				SUBWF	BatteryVoltageD,w
CheckBatteryVoltageIdleState03:
				BTFSS	STATUS,C
				GOTO	CheckBatteryVoltageIdleState03e
; Battery voltage > _BatteryVoltageOvercharge
; Overcharged
				MOVLW	_BATTERY_LED_Overcharged
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_Red

				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	CheckBatteryVoltageIdleStateR
; Battery voltage <  _BatteryVoltageOverdischarge
CheckBatteryVoltageIdleState02e:
; Overdischarged
				MOVLW	_BATTERY_LED_Overdischarged
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_Yellow

				CALL	SetBatteryChargeTimerMode2
				MOVLW	_BatteryChargeMode2_State
				MOVWF	BatteryMainProcessState
				GOTO	CheckBatteryVoltageIdleStateR
; Battery voltage < _BatteryVoltageOvercharge
CheckBatteryVoltageIdleState03e:
; external routine
; battery voltage OK, prepare to charge mode 1
				CALL	SetBatteryChargeTimerMode1

			CALL	DeltaVoltageProcessInit
; set loop counter
		MOVLW	_BatteryLoopCounter
		MOVWF	BatteryLoopCounter
				CALL	PWM_LevelInit
; update LED
				MOVLW	_BATTERY_LED_ChargingHigh
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_Yellow
			CALL	InitBatteryTemperatureDelta
; change state
				MOVLW	_BatteryChargeMode1A_State
				MOVWF	BatteryMainProcessState
;				GOTO	CheckBatteryVoltageIdleStateR
CheckBatteryVoltageIdleStateR:
				RETURN
;--------------------------------------------------------------------
; Returns zero flag set if overheat
CheckBatteryTemperature:
				CALL	CheckBatteryTempMaxAllowed
				BTFSS	STATUS,Z
				GOTO	CheckBatteryTemperatureRet
; battery overheat
				CALL	PWM_LevelInit
				MOVLW	_BATTERY_LED_ChargeError
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_Red

				MOVLW	_BatteryOverheatState	; _BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState

#if 0
				MOVLW	HIGH	BatteryOverheatErrorMessage
				MOVWF	TBLPTRH
				MOVLW	LOW	BatteryOverheatErrorMessage
				MOVWF	TBLPTRL
				CALL	T_DisplayMessage
#endif
			GOTO	ReturnZero
;				BSF	STATUS,Z
;				RETLW	0x00
CheckBatteryTemperatureRet:
			GOTO	Return0xFF
;				BCF	STATUS,Z
;				RETLW	0xFF
;--------------------------------------------------------------------
BatteryChargeMode1A_State:
; check battery voltage max allowed
				MOVLW	HIGH	_BatteryVoltageChargeModeAbsMax
				SUBWF	BatteryVoltageI,w
				BTFSS	STATUS,Z
				GOTO	BatteryChargeMode1A_State00z
				MOVLW	LOW	_BatteryVoltageChargeModeAbsMax
				SUBWF	BatteryVoltageD,w
BatteryChargeMode1A_State00z:
				BTFSS	STATUS,C
				GOTO	BatteryChargeMode1A_State00n
; Battery voltage > maximum allowed
				GOTO	ChargeErrorEntryPoint
BatteryChargeMode1A_State00n:

				CALL	CheckBatteryTemperature	
				BTFSC	STATUS,Z
				GOTO	ChargeErrorEntryPoint
;				GOTO	BatteryChargeMode1A_StateRet	; if overheat
; check battery temperature increase
		CALL	CheckBatteryTemperatureDelta
#if !TEST
		BTFSC	STATUS,Z
		GOTO	BatteryCharged	; if delta >=nn degrees C
#endif
; check source voltage
				CALL	CheckInputVoltageValidity
				BTFSS	STATUS,Z
				GOTO	BatteryChargeMode1A_State00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
BatteryChargeMode1A_State00s:
				CALL	CheckInputVoltageRange
				BTFSS	STATUS,Z
				GOTO	BatteryChargeMode1A_State01s
; source voltage is out of range
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	SetReplaceBatteryState
;				GOTO	InvalidPowerEntryPoint
BatteryChargeMode1A_State01s:
; if Current<_ChargeCurrentMode1max
				MOVLW	HIGH	_ChargeCurrentMode1max
				SUBWF	ChargeCurrentH,w
				BTFSS	STATUS,Z
				GOTO	BatteryChargeMode1A_State01b
				MOVLW	LOW	_ChargeCurrentMode1max
				SUBWF	ChargeCurrentL,w
BatteryChargeMode1A_State01b:
				BTFSS	STATUS,C
				GOTO	BatteryChargeMode1A_State01be
; Charge current is more then expected
				GOTO	ChargeErrorEntryPoint
;				GOTO	BatteryChargeMode1A_StateRet
; charge current is less than absolute maximum
BatteryChargeMode1A_State01be:
; verify charging current
; if Current<_ChargeCurrentMode1
				MOVLW	HIGH	_ChargeCurrentMode1
				SUBWF	ChargeCurrentH,w
				BTFSS	STATUS,Z
				GOTO	BatteryChargeMode1A_State01
				MOVLW	LOW	_ChargeCurrentMode1
				SUBWF	ChargeCurrentL,w
BatteryChargeMode1A_State01:
				BTFSS	STATUS,C
				GOTO	BatteryChargeMode1A_State01e
; Charge current is more then expected
				CALL	DecPWM_Level
				GOTO	BatteryChargeMode1A_State01x
; charge current is less than expected
BatteryChargeMode1A_State01e:
; restrict PWM voltage if too high
				CALL	IncRestrictPWM_Voltage
BatteryChargeMode1A_State01x:
; check allowed time
			CALL	DecBatteryChargeTimer
			BTFSC	STATUS,Z
			GOTO	BatteryChargeMode1A_Timeout
				GOTO	BatteryChargeMode1A_StateRetC
BatteryChargeMode1A_Timeout:
#if ENABLE_LOGS
			MOVLW	_BatteryChargeTimeout1A
			CALL	CriticalError
#endif
				CALL	SetReplaceBatteryState
				GOTO	BatteryChargeMode1A_StateRet
BatteryChargeMode1A_StateRetC:
			DECFSZ	BatteryLoopCounter,f
			GOTO	BatteryChargeMode1A_StateRet
; switch to battery voltage measuring state
			CALL	PWM_Stop
				MOVLW	_BatteryChargeMode1B_State
				MOVWF	BatteryMainProcessState
;				GOTO	BatteryChargeMode1A_StateRet
BatteryChargeMode1A_StateRet:
				RETURN
;--------------------------------------------------------------------
BatteryChargeMode1B_State:
			CALL	DeltaVoltageProcess
#if !TEST
			BTFSS	STATUS,Z
			GOTO	BatteryChargeMode1B_State01
; DeltaVoltage is negative, charging completed
			GOTO	BatteryCharged
#endif
BatteryChargeMode1B_State01:
				MOVLW	_BatteryChargeMode1C_State
				MOVWF	BatteryMainProcessState
				RETURN

;--------------------------------------------------------------------
BatteryChargeMode1C_State:
				CALL	UpdateBatteryTemperatureDelta
				CALL	PWM_LevelUpdate
; set loop counter
				MOVLW	_BatteryLoopCounter
				MOVWF	BatteryLoopCounter
; change state
				MOVLW	_BatteryChargeMode1A_State
				MOVWF	BatteryMainProcessState
				RETURN

;--------------------------------------------------------------------
InitBatteryTemperatureDelta:
; initialize time interval
			MOVLW	_DeltaTemperatureCheckInterval
			MOVWF	TemperatureIntervalCounter
			GOTO	UpdateBatteryTemperatureDelta01

;--------------------------------------------------------------------
; this procedure should be called once in about 1 minute
UpdateBatteryTemperatureDelta:
; decrement counter (number of minutes)
			DECFSZ	TemperatureIntervalCounter,f
			GOTO	UpdateBatteryTemperatureDeltaRet
; reset time interval
			CALL	InitBatteryTemperatureDelta

UpdateBatteryTemperatureDelta01:
; copy current temperature to previous
			MOVF	BatteryTemperatureI,w
			MOVWF	BatteryTemperatureI_Prev	; *
UpdateBatteryTemperatureDeltaRet:
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if Delta >=_DeltaTemperature
CheckBatteryTemperatureDelta:
		MOVF	BatteryTemperatureI_Prev,w
		SUBWF	BatteryTemperatureI,w
	MOVWF	temp
		BTFSC	temp,7
		GOTO	CheckBatteryTemperatureDeltaRet1
		SUBLW	_DeltaTemperature-1		; Delta in degrees
		BTFSC	STATUS,C
		GOTO	CheckBatteryTemperatureDeltaRet1
; Battery Temperature Delta >= _DeltaTemperature Degrees Celsius
			BSF	STATUS,Z
			RETLW	0x00
CheckBatteryTemperatureDeltaRet1:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; Replace Battery
SetReplaceBatteryState:
				MOVLW	_BATTERY_LED_ChargeError
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_Red

				CALL	SetBatteryChargeTimerRpl
				MOVLW	_ReplaceBatteryState
				MOVWF	BatteryMainProcessState
				RETURN
;--------------------------------------------------------------------
BatteryOverheatState:
; do nothing
				CALL	CheckBatteryTempNormal
				BTFSS	STATUS,Z
				GOTO	BatteryOverheatStateRet
; battery temperature is OK now
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	BatteryChargeMode1A_StateRet
BatteryOverheatStateRet:
				RETURN

;--------------------------------------------------------------------
; out: zero flag is set if overheat
CheckBatteryTempMaxAllowed:
				MOVF	BatteryTemperatureI,w
				SUBLW	_BatteryTemperatureMaxAllowed+D'55'	; to use unsigned data
				BTFSC	STATUS,C
				GOTO	CheckBatteryTempMaxAllowed01
; Battery temp > max
				BSF	STATUS,Z
				RETLW	0x00
CheckBatteryTempMaxAllowed01:
				BCF	STATUS,Z
				RETLW	0xFF
;--------------------------------------------------------------------
; out: zero flag is set if normal
CheckBatteryTempNormal:
				MOVF	BatteryTemperatureI,w
				SUBLW	_BatteryTemperatureNormal+D'55'	; to use unsigned data
				BTFSS	STATUS,C
				GOTO	CheckBatteryTempNormal01
; Battery temp <= normal
			GOTO	ReturnZero
;				BSF	STATUS,Z
;				RETLW	0x00
CheckBatteryTempNormal01:
			GOTO	Return0xFF
;				BCF	STATUS,Z
;				RETLW	0xFF

;--------------------------------------------------------------------
; out: zero flag is set if overvoltage
CheckBatteryVoltageMaxAllowedM2:
; check battery voltage max allowed
				MOVLW	HIGH	_BatteryVoltageChargeMode2Max
				SUBWF	BatteryVoltageI,w
				BTFSS	STATUS,Z
				GOTO	CheckBatteryVoltageMaxAllowed0
				MOVLW	LOW	_BatteryVoltageChargeMode2Max
				SUBWF	BatteryVoltageD,w
CheckBatteryVoltageMaxAllowed0:
				BTFSS	STATUS,C
				GOTO	CheckBatteryVoltageMaxAllowed1
; Battery voltage > maximum allowed
				CALL	PWM_LevelInit
			GOTO	ReturnZero
;				BSF	STATUS,Z
;				RETLW	0x00
; Battery voltage <= max
CheckBatteryVoltageMaxAllowed1:
				GOTO	Return0xFF
;				BCF	STATUS,Z
;				RETLW	0xFF
;--------------------------------------------------------------------
; out: zero flag is set if more than max. allowed
ChkBattVoltageChargeModeAbsMax:
				MOVLW	HIGH	_BatteryVoltageChargeModeAbsMax
				SUBWF	BatteryVoltageI,w
				BTFSS	STATUS,Z
				GOTO	ChkBattVoltageChargeModeAbsMax0z
				MOVLW	LOW	_BatteryVoltageChargeModeAbsMax
				SUBWF	BatteryVoltageD,w
ChkBattVoltageChargeModeAbsMax0z:
				BTFSS	STATUS,C
				GOTO	ChkBattVoltageChargeModeAbsMax0n
; Battery voltage > maximum allowed
			GOTO	ReturnZero
;				BSF	STATUS,Z
;				RETLW	0x00
ChkBattVoltageChargeModeAbsMax0n:
			GOTO	Return0xFF
;				BCF	STATUS,Z
;				RETLW	0xFF
;--------------------------------------------------------------------
IncRestrictPWM_Voltage:
; restrict PWM voltage if too high
				MOVLW	HIGH	_BatteryVoltageChargeModeAbsMax
				SUBWF	BatteryVoltageI,w
				BTFSS	STATUS,Z
				GOTO	RestrictPWM_Voltage00w
				MOVLW	LOW	_BatteryVoltageChargeModeAbsMax
				SUBWF	BatteryVoltageD,w
RestrictPWM_Voltage00w:
				BTFSS	STATUS,C
				GOTO	RestrictPWM_Voltage00u
; Input voltage > maximum allowed
				CALL	DecPWM_Level
				GOTO	RestrictPWM_Voltage00v
RestrictPWM_Voltage00u:
				CALL	IncPWM_Level
RestrictPWM_Voltage00v:
				RETURN
;--------------------------------------------------------------------
BatteryChargeModeM_State:
; check battery voltage max allowed
				CALL	ChkBattVoltageChargeModeAbsMax
				BTFSC	STATUS,Z
				GOTO	ChargeErrorEntryPoint


				CALL	CheckBatteryTemperature
				BTFSC	STATUS,Z
				GOTO	ChargeErrorEntryPoint	; if overheat
; check battery temperature increase
		CALL	CheckBatteryTemperatureDelta
#if !TEST
		BTFSC	STATUS,Z
		GOTO	BatteryCharged	; if delta >=2 degrees C
#endif
; check source voltage
				CALL	CheckInputVoltageValidity
				BTFSS	STATUS,Z
				GOTO	BatteryChargeModeM_State00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
BatteryChargeModeM_State00s:
				CALL	CheckInputVoltageRange
				BTFSS	STATUS,Z
				GOTO	BatteryChargeModeM_State01s
; source voltage is out of range
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	InvalidPowerEntryPoint
BatteryChargeModeM_State01s:
; if Current<_ChargeCurrentModeMmax
				MOVLW	HIGH	_ChargeCurrentModeMmax
				SUBWF	ChargeCurrentH,w
				BTFSS	STATUS,Z
				GOTO	BatteryChargeModeM_State01b
				MOVLW	LOW	_ChargeCurrentModeMmax
				SUBWF	ChargeCurrentL,w
BatteryChargeModeM_State01b:
				BTFSS	STATUS,C
				GOTO	BatteryChargeModeM_State01be
; Charge current is more then expected maximum
				GOTO	ChargeErrorEntryPoint
;				GOTO	BatteryChargeModeM_StateRet
; charge current is less than absolute maximum
BatteryChargeModeM_State01be:
; verify charging current
; if Current<_ChargeCurrentModeM
				MOVLW	HIGH	_ChargeCurrentModeM
				SUBWF	ChargeCurrentH,w
				BTFSS	STATUS,Z
				GOTO	BatteryChargeModeM_State01
				MOVLW	LOW	_ChargeCurrentModeM
				SUBWF	ChargeCurrentL,w
BatteryChargeModeM_State01:
				BTFSS	STATUS,C
				GOTO	BatteryChargeModeM_State01e
; Charge current is more then expected
				CALL	DecPWM_Level
				GOTO	BatteryChargeModeM_State01f
; charge current is less than expected
BatteryChargeModeM_State01e:
; restrict PWM voltage if too high
				CALL	IncRestrictPWM_Voltage
BatteryChargeModeM_State01f:
; check allowed time
		CALL	DecBatteryChargeTimer
		BTFSC	STATUS,Z
		GOTO	BatteryChargeModeM_Timeout
				GOTO	BatteryChargeModeM_StateRet
BatteryChargeModeM_Timeout:
			GOTO	BatteryCharged
;				GOTO	BatteryChargeModeM_StateRet
BatteryChargeModeM_StateRet:
				RETURN
;--------------------------------------------------------------------
BatteryChargeMode2_State:

				CALL	CheckBatteryTemperature
				BTFSC	STATUS,Z
				GOTO	ChargeErrorEntryPoint	; if overheat
; check source voltage
				CALL	CheckInputVoltageValidity
				BTFSS	STATUS,Z
				GOTO	BatteryChargeMode2_State00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
; We have source power connected
BatteryChargeMode2_State00s:
				CALL	CheckInputVoltageRange
				BTFSS	STATUS,Z
				GOTO	BatteryChargeMode2_State01s
; source voltage is out of range
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	InvalidPowerEntryPoint
; source voltage is OK
BatteryChargeMode2_State01s:
				CALL	CheckBatteryVoltageMaxAllowedM2
				BTFSC	STATUS,Z
				GOTO	BatteryChargeMode2_Err

; check battery voltage
				MOVLW	HIGH	_BatteryVoltageChargeMode2Fin
				SUBWF	BatteryVoltageI,w
				BTFSS	STATUS,Z
				GOTO	BatteryChargeMode2_State00
				MOVLW	LOW	_BatteryVoltageChargeMode2Fin
				SUBWF	BatteryVoltageD,w
BatteryChargeMode2_State00:
				BTFSS	STATUS,C
				GOTO	BatteryChargeMode2_State00a
; Battery voltage > _BatteryVoltageChargeMode2Fin
; Charging Finished
				CALL	PWM_LevelInit
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	BatteryChargeMode2_StateRet
BatteryChargeMode2_State00a:
; Battery voltage <= _BatteryVoltageChargeMode2Fin
				MOVLW	HIGH	_ChargeCurrentMode2
				SUBWF	ChargeCurrentH,w
				BTFSS	STATUS,Z
				GOTO	BatteryChargeMode2_State01
				MOVLW	LOW	_ChargeCurrentMode2
				SUBWF	ChargeCurrentL,w
BatteryChargeMode2_State01:
				BTFSS	STATUS,C
				GOTO	BatteryChargeMode2_State01e
; Charge current is more then expected
				CALL	DecPWM_Level
				GOTO	BatteryChargeMode2_State01f
BatteryChargeMode2_Repl:
#if ENABLE_LOGS
			MOVLW	_BatteryChargeTimeout2
			CALL	CriticalError
#endif
				CALL	SetReplaceBatteryState
				GOTO	BatteryChargeMode2_StateRet
; charge current is less than expected
BatteryChargeMode2_State01e:
				CALL	IncRestrictPWM_Voltage		;
BatteryChargeMode2_State01f:
; check timer
			CALL	DecBatteryChargeTimer
			BTFSC	STATUS,Z
			GOTO	BatteryChargeMode2_Repl
				GOTO	BatteryChargeMode2_StateRet
BatteryChargeMode2_Err:
				CALL	PWM_LevelInit
; set timeout
				CALL	SetBatteryChargeErrorTimeout

				MOVLW	_BatteryChargeErrorState
				MOVWF	BatteryMainProcessState
;
				MOVLW	_BATTERY_LED_Overcharged
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_Red

;				GOTO	BatteryChargeMode2_StateRet
BatteryChargeMode2_StateRet:
				RETURN
;--------------------------------------------------------------------
ReplaceBatteryState:
; check source voltage
				CALL	CheckInputVoltageValidity
				BTFSS	STATUS,Z
				GOTO	ReplaceBatteryStateRet
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
ReplaceBatteryStateRet:
				RETURN

;--------------------------------------------------------------------
BatteryChargedState:

				CALL	CheckBatteryTemperature
				BTFSC	STATUS,Z
				GOTO	ChargeErrorEntryPoint		; if overheat
;				GOTO	BatteryChargedStateRet
; check source voltage
				CALL	CheckInputVoltageValidity
				BTFSS	STATUS,Z
				GOTO	BatteryCharged00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
BatteryCharged00s:
; check battery voltage
				MOVLW	HIGH	_BatteryVoltageChargeRestart
				SUBWF	BatteryVoltageI,w
				BTFSS	STATUS,Z
				GOTO	BatteryChargedState01
				MOVLW	LOW	_BatteryVoltageChargeRestart
				SUBWF	BatteryVoltageD,w
BatteryChargedState01:
				BTFSS	STATUS,C
				GOTO	BatteryChargedState01a
; Battery voltage > _BatteryVoltageChargeRestart
				CALL	PWM_LevelInit
			CALL	DecBatteryChargeTimer
			BTFSS	STATUS,Z
			GOTO	BatteryChargedState01b
; go to maintenance charge state in timeout
		CALL	UpdateBatteryTemperatureDelta

				CALL	SetBatteryChargeTimerModeM
		MOVLW	_BATTERY_LED_ChargingLow
		MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_Yellow
; change state
				MOVLW	_BatteryChargeModeM_State
				MOVWF	BatteryMainProcessState
				GOTO	BatteryChargedStateRet
BatteryChargedState01b:
				GOTO	BatteryChargedStateRet
; Battery voltage <= _BatteryVoltageChargeRestart
BatteryChargedState01a:
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState

;				GOTO	BatteryChargedStateRet
BatteryChargedStateRet:
				RETURN
;--------------------------------------------------------------------
BatteryCharged:
				CALL	PWM_LevelInit
;
				MOVLW	_BATTERY_LED_Ready
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_Green

				CALL	SetBatteryChargeTimerWaitIdle
; change state
				MOVLW	_BatteryChargedState
				MOVWF	BatteryMainProcessState
				RETURN
;--------------------------------------------------------------------
PWM_LevelInit:
				CLRF	PWM_Level
PWM_LevelUpdate:
				MOVF	PWM_Level,w
				MOVWF	CCPR1L
				RETURN
PWM_Stop:
				CLRF	CCPR1L
				RETURN
;-------------------------------------------------------------------
DecPWM_Level:
				DECF	PWM_Level,f
				MOVF	PWM_Level,w
				SUBLW	0xFF
				MOVLW	0x00
				BTFSC	STATUS,Z
				MOVWF	PWM_Level
				GOTO	PWM_LevelUpdate
;--------------------------------------------------------------------
; out: zero flag is set if maximum reached
IncPWM_Level:
				INCF	PWM_Level,f
				MOVF	PWM_Level,w
				SUBLW	_MaxPWM_Level
				MOVLW	_MaxPWM_Level
				BTFSS	STATUS,C
				MOVWF	PWM_Level
			MOVF	PWM_Level,w
			MOVWF	CCPR1L
				SUBLW	_MaxPWM_Level
				RETLW	0x00

;--------------------------------------------------------------------
SetBatteryChargeErrorTimeout:
; set timeout
				MOVLW	D'60'*D'4'	; about 4 min
				MOVWF	BatteryLoopCounter
				RETURN

;--------------------------------------------------------------------
BatteryChargeErrorState:
; check source voltage
				CALL	CheckInputVoltageValidity
				BTFSS	STATUS,Z
				GOTO	BatteryChargeErrorState00s
; power loss
				GOTO	PowerLossEntryPoint
BatteryChargeErrorState00s:
				CALL	CheckInputVoltageRange
				BTFSS	STATUS,Z
				GOTO	BatteryChargeErrorState02
; source voltage is out of specified range
				GOTO	InvalidPowerEntryPoint
BatteryChargeErrorState02:
				DECF	BatteryLoopCounter,f
				BTFSS	STATUS,Z
				GOTO	BatteryChargeErrorStateRet
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
BatteryChargeErrorStateRet:
				RETURN
