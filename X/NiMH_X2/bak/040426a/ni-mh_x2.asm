; modified: 2004-0423 (originally from SMGUARD project)
; destination: PIC16

_NiMhBatteryCapacity	EQU	D'1300'		; mAh

; delta temperature is checked during that time (loops)
_TemperatureInterval		EQU	D'90'

; interval for checking delta voltage (number of loops)
_MaxBatteryTimeoutCounter	EQU	D'60'

_BatteryVoltageChargeModeAbsMax	EQU	0x0450	;0x0330
_BatteryTemperatureMaxAllowed	EQU	D'60'
_BatteryVoltageCheckIntervalMax	EQU	D'60'

;--------------------------------------------------------------------
Return0xFF:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
ReturnZero:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; Maximum time allowed for ReplaceBattery mode
_ReplaceBatteryTimeout	EQU	D'3600'*D'10'	; for about 10 hours
;--------------------------------------------------------------------
SetBatteryChargeTimerRpl:
			MOVLW	HIGH	_ReplaceBatteryTimeout
			MOVWF	BatteryChargeTimerH
			MOVLW	LOW	_ReplaceBatteryTimeout
			MOVWF	BatteryChargeTimerL
			RETURN
;--------------------------------------------------------------------
; Maximum time allowed for charge mode 1 (main charge)
_ChargeMode1_Timeout	EQU	D'3600'*D'10'
;--------------------------------------------------------------------
SetBatteryChargeTimerMode1:
			MOVLW	HIGH	_ChargeMode1_Timeout
			MOVWF	BatteryChargeTimerH
			MOVLW	LOW	_ChargeMode1_Timeout
			MOVWF	BatteryChargeTimerL
			RETURN
;--------------------------------------------------------------------
; Idle time to wait
_ChargeModeWaitIdleTimeout	EQU	D'60'*D'15'	; about 15 min
;--------------------------------------------------------------------
SetBatteryChargeTimerWaitIdle:
			MOVLW	HIGH	_ChargeModeWaitIdleTimeout
			MOVWF	BatteryChargeTimerH
			MOVLW	LOW	_ChargeModeWaitIdleTimeout
			MOVWF	BatteryChargeTimerL
			RETURN
;--------------------------------------------------------------------
; Maximum time allowed for charge mode (Maintenance charge)
_ChargeModeM_Timeout	EQU	D'60'	; about 1 min
;--------------------------------------------------------------------
SetBatteryChargeTimerModeM:
			MOVLW	HIGH	_ChargeModeM_Timeout
			MOVWF	BatteryChargeTimerH
			MOVLW	LOW	_ChargeModeM_Timeout
			MOVWF	BatteryChargeTimerL
			RETURN
;--------------------------------------------------------------------
; Maximum time allowed for charge mode 2 (Conditioning charge)
_ChargeMode2_Timeout	EQU	D'3600'	; about 1 hour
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
		CALL	T_SendChar
		MOVF	BatteryMainProcessStatePrev,w
		CALL	DisplayHexValue
		MOVLW	'>'
		CALL	T_SendChar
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
		CALL	DeltaProcessInit
				MOVLW	_BatteryMainInitState
				MOVWF	BatteryMainProcessState
				RETURN
#if 0
;--------------------------------------------------------------------
; in: BatteryVoltageI, BatteryVoltageD
; out: BatteryCapacity
CalculateBatteryCapacity:
				MOVF	BatteryVoltageI,w
				SUBLW	D'3'-1
				BTFSC	STATUS,C
				GOTO	CalculateBatteryCapacity00	;	<3
				MOVF	BatteryVoltageI,w
				SUBLW	D'4'-1
				BTFSC	STATUS,C
				GOTO	CalculateBatteryCapacityNN	;	<4
				MOVLW	D'99'
				GOTO	CalculateBatteryCapacityFin
CalculateBatteryCapacity00:
ResetBatteryCapacity:		; external entry
				MOVLW	0x00
				GOTO	CalculateBatteryCapacityFin
CalculateBatteryCapacityNN:
				MOVF	BatteryVoltageD,w
				MOVWF	BCD_L
				CLRF	BCD_H
				CALL	BCD2BIN
				MOVF	BinL,w
;				GOTO	CalculateBatteryCapacityFin
CalculateBatteryCapacityFin:
				MOVWF	BatteryCapacity
				RETURN
#endif
;--------------------------------------------------------------------
BatteryMainInitState:
				CALL	PWM_LevelInit
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState

				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
			CALL	SetBatteryLED_None

atteryMainInitStateRet:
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
;				CALL	CalculateBatteryCapacity
				GOTO	BatteryMainChkSrcVoltageStateRet

BatteryMainChkSrcVoltageState00a:
				CALL	CheckInputVoltageRange
				BTFSS	STATUS,Z
				GOTO	BatteryMainChkSrcVoltageState00b
; source voltage is out of specified range
InvalidPowerEntryPoint:
;				CALL	ClearSourcePowerPresenseFlag
				CALL	PWM_LevelInit
				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
			CALL	SetBatteryLED_None
;				CALL	CalculateBatteryCapacity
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
; out: zero flag is set if not valid range (7..15.99V)
CheckInputVoltageRange:
; Check for undervoltage
				MOVLW	0x07	;
				SUBWF	SourceVoltageI,w
				BTFSC	STATUS,C
				GOTO	CheckInputVoltageRange01
; Overvoltage (SourceVoltageI < 7V)
				GOTO	CheckInputVoltageRangeErr
CheckInputVoltageRange01:
; Check for overvoltage
				MOVLW	0x16	;
				SUBWF	SourceVoltageI,w
				BTFSS	STATUS,C
				GOTO	CheckInputVoltageRange02
; Overvoltage (SourceVoltageI >= 16V)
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
				MOVLW	0x05
				SUBWF	SourceVoltageI,w
				BTFSC	STATUS,C
				GOTO	CheckInputVoltageValidityRetOk
; SourceVoltageI < 5V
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
;				CALL	CalculateBatteryCapacity
_ChargeCurrentIdle		EQU	0x0002+1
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
				MOVLW	_BATTERY_LED_ChargeError
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_Red

ChargeErrorEntryPoint:
				CALL	PWM_LevelInit
				CALL	BatteryChargeErrorStateInit
				MOVLW	_BatteryChargeErrorState
				MOVWF	BatteryMainProcessState
				GOTO	CheckBatteryVoltageIdleStateR
CheckBatteryVoltageIdleState01e:
; zero ChargeCurrent confirmed OK
; check battery voltage low
_BatteryVoltageOverdischarge	EQU	0x0192
				MOVLW	HIGH	_BatteryVoltageOverdischarge
				SUBWF	BatteryVoltageI,w
				BTFSS	STATUS,Z
				GOTO	CheckBatteryVoltageIdleState02
				MOVLW	LOW	_BatteryVoltageOverdischarge
				SUBWF	BatteryVoltageD,w
CheckBatteryVoltageIdleState02:
				BTFSS	STATUS,C
				GOTO	CheckBatteryVoltageIdleState02e
; Battery voltage > 2.9V
; check battery voltage high
_BatteryVoltageOvercharge	EQU	0x0300
				MOVLW	HIGH	_BatteryVoltageOvercharge
				SUBWF	BatteryVoltageI,w
				BTFSS	STATUS,Z
				GOTO	CheckBatteryVoltageIdleState03
				MOVLW	LOW	_BatteryVoltageOvercharge
				SUBWF	BatteryVoltageD,w
CheckBatteryVoltageIdleState03:
				BTFSS	STATUS,C
				GOTO	CheckBatteryVoltageIdleState03e
; Battery voltage > nn
; Overcharged
				MOVLW	_BATTERY_LED_Overcharged
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_Red

				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	CheckBatteryVoltageIdleStateR
; Battery voltage < 2.9V
CheckBatteryVoltageIdleState02e:
; Overdischarged
				MOVLW	_BatteryChargeMode2_State
				MOVWF	BatteryMainProcessState
				MOVLW	_BATTERY_LED_Overdischarged
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_Red

;				CALL	ResetBatteryCapacity
				CALL	SetBatteryChargeTimerMode2
				GOTO	CheckBatteryVoltageIdleStateR
; Battery voltage < 4.2V
CheckBatteryVoltageIdleState03e:
; external routine
; battery voltage OK, prepare to charge mode 1
				CALL	SetBatteryChargeTimerMode1
		CALL	InitBatteryVoltageCheckInterval
; copy current voltage to previous
		MOVF	BatteryVoltageI,w
		MOVWF	BatteryVoltageI_Prev
		MOVF	BatteryVoltageD,w
		MOVWF	BatteryVoltageD_Prev
		CALL	PreloadBatteryTimeoutCounter
; copy current temperature to previous
		MOVF	BatteryTemperatureI,w
		MOVWF	BatteryTemperatureI_Prev
		CALL	PreloadTemperatureIntervalCntr
				MOVLW	_BatteryChargeMode1A_State
				MOVWF	BatteryMainProcessState
				CALL	PWM_LevelInit
; update LED
				MOVLW	_BATTERY_LED_ChargingHigh
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_Yellow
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
;				CALL	CalculateBatteryCapacity

				CALL	CheckBatteryTemperature	
				BTFSC	STATUS,Z
				GOTO	BatteryChargeMode1A_StateRet	; if overheat
; check battery temperature increase
		CALL	CheckBatteryTemperatureDelta
#if !TEST
		BTFSC	STATUS,Z
		GOTO	BatteryChargeMode1C_Charged	; if delta >=2 degrees C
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
				GOTO	InvalidPowerEntryPoint
BatteryChargeMode1A_State01s:
;=========
_ChargeCurrentMode1max		EQU	_NiMhBatteryCapacity*7/D'10'/D'10' ; 0.7C *10mA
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
				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_None
				GOTO	ChargeErrorEntryPoint
;				GOTO	BatteryChargeMode1A_StateRet
; charge current is less than absolute maximum
BatteryChargeMode1A_State01be:
; verify charging current
_ChargeCurrentMode1		EQU	_NiMhBatteryCapacity*4/D'10'/D'10' ; 0.4C *10mA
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
; check allowed time
		CALL	DecBatteryChargeTimer
		BTFSC	STATUS,Z
		GOTO	BatteryChargeMode1A_Timeout
				GOTO	BatteryChargeMode1A_StateRetC
; charge current is less than expected
BatteryChargeMode1A_State01e:
; restrict PWM voltage if too high
				CALL	IncRestrictPWM_Voltage
; check allowed time
		CALL	DecBatteryChargeTimer
		BTFSC	STATUS,Z
		GOTO	BatteryChargeMode1A_Timeout
				GOTO	BatteryChargeMode1A_StateRetC
BatteryChargeMode1A_Timeout:
		MOVLW	_BatteryChargeError01
		CALL	CriticalError
				CALL	SetReplaceBatteryState
				GOTO	BatteryChargeMode1A_StateRet
BatteryChargeMode1A_StateRetC:
			DECF	BatteryTimeoutCounter,f
			BTFSS	STATUS,Z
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
			CALL	DeltaProcess
				MOVLW	_BatteryChargeMode1C_State
				MOVWF	BatteryMainProcessState
				RETURN
;--------------------------------------------------------------------
InitBatteryVoltageCheckInterval:
				MOVLW	_BatteryVoltageCheckIntervalMax
				MOVWF	BatteryVoltageCheckInterval
				RETURN
;--------------------------------------------------------------------
BatteryChargeMode1C_State:
#if 0
		MOVLW	'*'
		CALL	QT_SendChar
		MOVF	BatteryVoltageCheckInterval,w
		CALL	DisplayHexValue
		CALL	QT_DisplayCRLF
#endif

		CALL	CheckBatteryTemperatureDelta
#if !TEST
		BTFSC	STATUS,Z
		GOTO	BatteryChargeMode1C_Charged	; if delta >=2 degrees C
#endif

#if 1
; check temperature delta
		DECF	TemperatureIntervalCounter,f
		BTFSS	STATUS,Z
		GOTO	BatteryChargeMode1C_State20x

;		MOVLW	'#'
;		CALL	T_SendChar
;		MOVF	BatteryTemperatureI_Prev,w
;		SUBWF	BatteryTemperatureI,w
;		CALL	DisplayHexValue
;		CALL	T_DisplayCRLF

		CALL	PreloadTemperatureIntervalCntr
; copy current temperature to previous
		MOVF	BatteryTemperatureI,w
		MOVWF	BatteryTemperatureI_Prev	; *
BatteryChargeMode1C_State20x:
#endif

#if 1
; check "zero or negative slope voltage"
				MOVF	BatteryVoltageI,w
				SUBWF	BatteryVoltageI_Prev,w
				BTFSS	STATUS,Z
				GOTO	BatteryChargeMode1C_State10
				MOVF	BatteryVoltageD,w
				SUBWF	BatteryVoltageD_Prev,w
BatteryChargeMode1C_State10:
				BTFSC	STATUS,C
				GOTO	BatteryChargeMode1C_State10a
; Current Battery voltage > Previous
				CALL	InitBatteryVoltageCheckInterval
;	MOVLW	_BatteryVoltageCheckIntervalMax
;	ADDWF	BatteryVoltageCheckInterval,w
;	MOVWF	BatteryVoltageCheckInterval
;	SUBLW	_BatteryVoltageCheckIntervalMax
;	BTFSS	STATUS,C
;	CALL	InitBatteryVoltageCheckInterval
			
				GOTO	BatteryChargeMode1C_State00b
; Current Battery voltage <= Previous
BatteryChargeMode1C_State10a:
		DECF	BatteryVoltageCheckInterval,f
#if !TEST
		BTFSC	STATUS,Z
		GOTO	BatteryChargeMode1C_Charged
#endif
#endif
; copy current voltage to previous
BatteryChargeMode1C_State00b:
		MOVF	BatteryVoltageI,w
		MOVWF	BatteryVoltageI_Prev
		MOVF	BatteryVoltageD,w
		MOVWF	BatteryVoltageD_Prev
				GOTO	BatteryChargeMode1C_State00a
BatteryChargeMode1C_Charged:
				CALL	PWM_LevelInit

				CALL	SetBatteryChargeTimerWaitIdle

				MOVLW	_BatteryChargedState
				MOVWF	BatteryMainProcessState
;
				MOVLW	_BATTERY_LED_Ready
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_Green
				GOTO	BatteryChargeMode1C_StateRet
BatteryChargeMode1C_State00a:
		CALL	PreloadBatteryTimeoutCounter
		CALL	PWM_LevelUpdate
				MOVLW	_BatteryChargeMode1A_State
				MOVWF	BatteryMainProcessState
BatteryChargeMode1C_StateRet:
				RETURN
;--------------------------------------------------------------------
; out: zero flag is set if Delta >=2
CheckBatteryTemperatureDelta:
		MOVF	BatteryTemperatureI_Prev,w
		SUBWF	BatteryTemperatureI,w
	MOVWF	temp
		BTFSC	temp,7
		GOTO	CheckBatteryTemperatureDeltaRet1
		SUBLW	0x02-1		; Delta in degrees
		BTFSC	STATUS,C
		GOTO	CheckBatteryTemperatureDeltaRet1
; Battery Temperature Delta >= 2 Degrees Celsius
			BSF	STATUS,Z
			RETLW	0x00
CheckBatteryTemperatureDeltaRet1:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
PreloadBatteryTimeoutCounter:
			MOVLW	_MaxBatteryTimeoutCounter
			MOVWF	BatteryTimeoutCounter
			RETURN
;--------------------------------------------------------------------
PreloadTemperatureIntervalCntr:
			MOVLW	_TemperatureInterval+1
			MOVWF	TemperatureIntervalCounter
			RETURN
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
;				CALL	CalculateBatteryCapacity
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
_BatteryTemperatureNormal	EQU	D'33'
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
_BatteryVoltageChargeMode2Max	EQU	0x0310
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

;				CALL	CalculateBatteryCapacity

				CALL	CheckBatteryTemperature
				BTFSC	STATUS,Z
				GOTO	BatteryChargeModeM_StateRet	; if overheat
; check battery temperature increase
		CALL	CheckBatteryTemperatureDelta
#if !TEST
		BTFSC	STATUS,Z
		GOTO	BatteryChargeMode1C_Charged	; if delta >=2 degrees C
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
;=========
_ChargeCurrentModeMmax		EQU	_NiMhBatteryCapacity*2/D'10'/D'10' ; 0.2C *10mA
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
				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_None
				GOTO	ChargeErrorEntryPoint
;				GOTO	BatteryChargeModeM_StateRet
; charge current is less than absolute maximum
BatteryChargeModeM_State01be:
; verify charging current
_ChargeCurrentModeM		EQU	_NiMhBatteryCapacity*2/D'10'/D'100' ; 0.02C *10mA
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
				GOTO	BatteryChargeModeM_StateRetC
BatteryChargeModeM_Timeout:
			GOTO	BatteryChargeMode1C_Charged
;				GOTO	BatteryChargeModeM_StateRet
BatteryChargeModeM_StateRetC:
;				GOTO	BatteryChargeModeM_StateRet
BatteryChargeModeM_StateRet:
				RETURN
;--------------------------------------------------------------------
BatteryChargeMode2_State:
;				CALL	CalculateBatteryCapacity

				CALL	CheckBatteryTemperature
				BTFSC	STATUS,Z
				GOTO	BatteryChargeMode2_StateRet	; if overheat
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
_BatteryVoltageChargeMode2Fin	EQU	0x0200
				MOVLW	HIGH	_BatteryVoltageChargeMode2Fin
				SUBWF	BatteryVoltageI,w
				BTFSS	STATUS,Z
				GOTO	BatteryChargeMode2_State00
				MOVLW	LOW	_BatteryVoltageChargeMode2Fin
				SUBWF	BatteryVoltageD,w
BatteryChargeMode2_State00:
				BTFSS	STATUS,C
				GOTO	BatteryChargeMode2_State00a
; Battery voltage > 3.0V
; Charging Finished
				CALL	PWM_LevelInit
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	BatteryChargeMode2_StateRet
BatteryChargeMode2_State00a:

_ChargeCurrentMode2		EQU	_NiMhBatteryCapacity*8/D'10'/D'100' ; 0.08C *10mA
; if Current<_ChargeCurrentMode2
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
;			MOVLW	_BatteryChargeError02
;			CALL	CriticalError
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
;BatteryOverchargedEntryPoint:
				CALL	PWM_LevelInit
				CALL	BatteryChargeErrorStateInit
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
				GOTO	ReplaceBatteryState00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
ReplaceBatteryState00s:

				CALL	DecBatteryChargeTimer
				BTFSC	STATUS,Z
				GOTO	ReplaceBatteryStateRet
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
ReplaceBatteryStateRet:
				RETURN

;--------------------------------------------------------------------
BatteryChargedState:
;				CALL	CalculateBatteryCapacity

				CALL	CheckBatteryTemperature
				BTFSC	STATUS,Z
				GOTO	BatteryChargedStateRet		; if overheat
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
_BatteryVoltageChargeRestart	EQU	0x0240
				MOVLW	HIGH	_BatteryVoltageChargeRestart
				SUBWF	BatteryVoltageI,w
				BTFSS	STATUS,Z
				GOTO	BatteryChargedState01
				MOVLW	LOW	_BatteryVoltageChargeRestart
				SUBWF	BatteryVoltageD,w
BatteryChargedState01:
				BTFSS	STATUS,C
				GOTO	BatteryChargedState01a
; Battery voltage > 3.6V
				CALL	PWM_LevelInit
			CALL	DecBatteryChargeTimer
			BTFSS	STATUS,Z
			GOTO	BatteryChargedState01b
; go to maintenance charge state in timeout
				CALL	SetBatteryChargeTimerModeM
		MOVLW	_BATTERY_LED_ChargingLow
		MOVWF	BATTERY_LED_State
		CALL	SetBatteryLED_Yellow
				MOVLW	_BatteryChargeModeM_State
				MOVWF	BatteryMainProcessState
				GOTO	BatteryChargedStateRet
BatteryChargedState01b:
				GOTO	BatteryChargedStateRet
; Battery voltage <= 3.6V
BatteryChargedState01a:
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState

;				GOTO	BatteryChargedStateRet
BatteryChargedStateRet:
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
_MaxPWM_Level			EQU	0x7F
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
BatteryChargeErrorStateInit:
; set timeout
				MOVLW	D'60'*D'4'	; about 4 min
				MOVWF	BatteryTimeoutCounter
			MOVLW	 _BATTERY_LED_ChargeError
			MOVWF	BATTERY_LED_State
			CALL	SetBatteryLED_Red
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
				DECF	BatteryTimeoutCounter,f
				BTFSS	STATUS,Z
				GOTO	BatteryChargeErrorStateRet
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
BatteryChargeErrorStateRet:
				RETURN
