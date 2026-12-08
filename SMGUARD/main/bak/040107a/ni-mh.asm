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
; Maximum time allowed for charge mode 1
_ChargeMode1_Timeout	EQU	D'3600'*D'6'
;--------------------------------------------------------------------
SetBatteryChargeTimerMode1:
			MOVLW	HIGH	_ChargeMode1_Timeout
			MOVWF	BatteryChargeTimerH
			MOVLW	LOW	_ChargeMode1_Timeout
			MOVWF	BatteryChargeTimerL
			RETURN
;--------------------------------------------------------------------
; Maximum time allowed for charge mode T
_ChargeModeT_Timeout	EQU	D'3600'*D'3'
;--------------------------------------------------------------------
SetBatteryChargeTimerModeT:
			MOVLW	HIGH	_ChargeModeT_Timeout
			MOVWF	BatteryChargeTimerH
			MOVLW	LOW	_ChargeModeT_Timeout
			MOVWF	BatteryChargeTimerL
			RETURN
;--------------------------------------------------------------------
; Maximum time allowed for charge mode 2
_ChargeMode2_Timeout	EQU	D'3600'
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
			BNZ	DecBatteryChargeTimer01
			INCF	BatteryChargeTimerL,w
			BNZ	DecBatteryChargeTimer01
; counting finished
			BSF	STATUS,Z
			RETURN
DecBatteryChargeTimer01:
			DECF	BatteryChargeTimerL,f
			INCF	BatteryChargeTimerL,w
			BTFSC	STATUS,Z
			DECF	BatteryChargeTimerH,f
DecBatteryChargeTimerRet:
			BCF	STATUS,Z
			RETLW	0xFF
			
;--------------------------------------------------------------------
; Fixed Timing:
; Battery Main process (subprocess)
ProcessBatteryMain:
#if 1
; check process state change
			MOVF	BatteryMainProcessStatePrev,w
			SUBWF	BatteryMainProcessState,w
			BZ	ProcessBatterySame
; process state changed
		BTFSS	TraceToTerminalFlag,_TraceBatteryProcessChangeFlag
		BRA	ProcessBatterySame
; trace this event
		CALL	QT_DisplayCRLF
		MOVLW	'B'
		CALL	QT_SendChar
		MOVF	BatteryMainProcessStatePrev,w
		CALL	DisplayHexValue
		MOVLW	'>'
		CALL	QT_SendChar
		MOVF	BatteryMainProcessState,w
		CALL	DisplayHexValue
		CALL	QT_DisplayCRLF

		MOVFF	BatteryMainProcessState,BatteryMainProcessStatePrev
ProcessBatterySame:
#endif
				MOVLW	_NumberOfBatteryMainProcStates
				SUBWF	BatteryMainProcessState,w			; W:=State-nn
				BC	BATTERY_MainBranchError		; C=0 if (-)
				MOVF	BatteryMainProcessState,w
#if _NEXT_CMD_REL==2
				ADDWF	BatteryMainProcessState,w
#else
		ERROR
#endif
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
_BatteryMainInitState		EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryMainInitState		; 0
_BatteryMainChkSrcVoltageState	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryMainChkSrcVoltageState	; 1
_CheckBatteryVoltageIdleState	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	CheckBatteryVoltageIdleState	; 2
_BatteryChargeMode1A_State	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryChargeMode1A_State	; 3
_BatteryChargeMode1B_State	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryChargeMode1B_State	;
_BatteryChargeMode1C_State	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryChargeMode1C_State	;
_BatteryChargeMode2_State	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryChargeMode2_State
_BatteryChargeModeT_State	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryChargeModeT_State
_BatteryCharged			EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryCharged
_BatteryChargeErrorState	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryChargeErrorState
_BatteryOverheatState		EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryOverheatState
_ReplaceBatteryState		EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	ReplaceBatteryState
_BatteryMainEmptyState		EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryMainEmptyState
BATTERY_MainBranchTable_End		EQU	$
_NumberOfBatteryMainProcStates	EQU	(BATTERY_MainBranchTable_End-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
BATTERY_MainBranchError:		
; System error
				MOVLW	_BATTERY_MainBranchError	; error code
				GOTO	CriticalErrorNQT

;--------------------------------------------------------------------
ProcessBatteryMainInit:
				MOVLW	_BatteryMainInitState
				MOVWF	BatteryMainProcessState
				RETURN
;--------------------------------------------------------------------
; in: BatteryVoltageI, BatteryVoltageD
; out: BatteryCapacity
CalculateBatteryCapacity:
				MOVF	BatteryVoltageI,w
				SUBLW	D'3'-1
				BC	CalculateBatteryCapacity00	;	<3
				MOVF	BatteryVoltageI,w
				SUBLW	D'4'-1
				BC	CalculateBatteryCapacityNN	;	<4
				MOVLW	D'99'
				BRA	CalculateBatteryCapacityFin
CalculateBatteryCapacity00:
ResetBatteryCapacity:		; external entry
				MOVLW	0x00
				BRA	CalculateBatteryCapacityFin
CalculateBatteryCapacityNN:
				MOVF	BatteryVoltageD,w
				MOVWF	BCD_L
				CLRF	BCD_H
				CALL	BCD2BIN
				MOVF	BinL,w
				BRA	CalculateBatteryCapacityFin
CalculateBatteryCapacityFin:
				MOVFF	WREG,BatteryCapacity
				RETURN
;--------------------------------------------------------------------
BatteryMainInitState:
				RCALL	PWM_LevelInit
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				BRA	BatteryMainInitStateRet

				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
BatteryMainInitStateRet:
				RETURN

;--------------------------------------------------------------------
BatteryMainChkSrcVoltageState:
				RCALL	CheckInputVoltageValidity
				BNZ	BatteryMainChkSrcVoltageState00a
; external entry
PowerLossEntryPoint:
; power loss
; check battery low critical
_BatteryVoltageLowCritical	EQU	0x0300
				MOVLW	HIGH	_BatteryVoltageLowCritical
				SUBWF	BatteryVoltageI,w
				BNZ	BatteryMainChkSrcVoltageState0a
				MOVLW	LOW	_BatteryVoltageLowCritical
				SUBWF	BatteryVoltageD,w
BatteryMainChkSrcVoltageState0a:
				BC	BatteryMainChkSrcVoltageState0b
; Battery voltage <= 3.0V

; Disable current detect sensors (disconnect GND) and battery voltage measure
				BSF	LATA,_NotEnableCurrentDet

				RCALL	PWM_LevelInit
				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
				RCALL	CalculateBatteryCapacity
				BRA	BatteryMainChkSrcVoltageStateRet

BatteryMainChkSrcVoltageState0b:

; power loss
				CALL	ClearSourcePowerPresenseFlag
				RCALL	PWM_LevelInit

				RCALL	CalculateBatteryCapacity
; check battery capacity
				MOVFF	BatteryCapacity,WREG
				SUBLW	D'50'
				BC	BatteryMainChkSrcVoltageState00d
; Battery capacity >= 50%
				MOVLW	_BATTERY_LED_OnBatteryOk
				MOVWF	BATTERY_LED_State
				BRA	BatteryMainChkSrcVoltageStateRet
BatteryMainChkSrcVoltageState00d:
; Battery capacity < 50%
				MOVLW	_BATTERY_LED_OnBatteryLow
				MOVWF	BATTERY_LED_State
				BRA	BatteryMainChkSrcVoltageStateRet

BatteryMainChkSrcVoltageState00a:
				RCALL	CheckInputVoltageRange
				BNZ	BatteryMainChkSrcVoltageState00b
; source voltage is out of specified range
InvalidPowerEntryPoint:
				CALL	ClearSourcePowerPresenseFlag
				RCALL	PWM_LevelInit
				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
				RCALL	CalculateBatteryCapacity
				BRA	BatteryMainChkSrcVoltageStateRet
; Source voltage is OK.
BatteryMainChkSrcVoltageState00b:
				CALL	SetSourcePowerPresenseFlag
				RCALL	PWM_LevelInit
				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State

				MOVLW	_CheckBatteryVoltageIdleState
				MOVWF	BatteryMainProcessState
				BRA	BatteryMainChkSrcVoltageStateRet
BatteryMainChkSrcVoltageStateRet:
				RETURN
;--------------------------------------------------------------------
BatteryMainEmptyState:
				RCALL	CheckInputVoltageValidity
				BNZ	BatteryMainEmptyState01
; power loss
; turn off USER_LED, ME_LED, BATTERY_LED
		MOVLW	_USER_LED_Off
		MOVWF	USER_LED_State
		MOVLW	_ME_LED_Off
		MOVWF	ME_LED_State
		MOVLW	_BATTERY_LED_Off
		MOVWF	BATTERY_LED_State
				BRA	BatteryMainEmptyState01_Ret
; power restored
BatteryMainEmptyState01:
; Enable current detect sensors (connect GND)
				BCF	LATA,_NotEnableCurrentDet

				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				BRA	BatteryMainEmptyState01_Ret
BatteryMainEmptyState01_Ret:
				RETURN

;--------------------------------------------------------------------
; out: zero flag is set if not valid range (7..15.99V)
CheckInputVoltageRange:
; Check for undervoltage
				MOVLW	0x07	;
				SUBWF	SourceVoltageI,w
				BC	CheckInputVoltageRange01
; Overvoltage (SourceVoltageI < 7V)
				BRA	CheckInputVoltageRangeErr
CheckInputVoltageRange01:
; Check for overvoltage
				MOVLW	0x16	;
				SUBWF	SourceVoltageI,w
				BNC	CheckInputVoltageRange02
; Overvoltage (SourceVoltageI >= 16V)
				CALL	PWM_LevelInit
				BRA	CheckInputVoltageRangeErr
; Input power is OK
CheckInputVoltageRange02:
				BCF	STATUS,Z
				RETLW	0xFF
CheckInputVoltageRangeErr:
				RCALL	PWM_LevelInit
				BSF	STATUS,Z
				RETLW	0x00
;--------------------------------------------------------------------
; out: zero flag is set if power loss
CheckInputVoltageValidity:
				MOVLW	0x05
				SUBWF	SourceVoltageI,w
				BC	CheckInputVoltageValidityRetOk
; SourceVoltageI < 5V
				RCALL	PWM_LevelInit
				BSF	STATUS,Z
				RETLW	0x00
CheckInputVoltageValidityRetOk:
				BCF	STATUS,Z
				RETLW	0xFF
				
;--------------------------------------------------------------------
CheckBatteryVoltageIdleState:
				CALL	CalculateBatteryCapacity
_ChargeCurrentIdle		EQU	0x0002+1
				MOVLW	HIGH	_ChargeCurrentIdle
				SUBWF	ChargeCurrentH,w
				BNZ	CheckBatteryVoltageIdleState01
				MOVLW	LOW	_ChargeCurrentIdle
				SUBWF	ChargeCurrentL,w
CheckBatteryVoltageIdleState01:
				BNC	CheckBatteryVoltageIdleState01e
; Charge current actually present however it should be none
; HARDWARE ERROR
				MOVLW	_BATTERY_LED_ChargeError
				MOVWF	BATTERY_LED_State
ChargeErrorEntryPoint:
				RCALL	PWM_LevelInit
				RCALL	BatteryChargeErrorStateInit
				MOVLW	_BatteryChargeErrorState
				MOVWF	BatteryMainProcessState
				BRA	CheckBatteryVoltageIdleStateR
CheckBatteryVoltageIdleState01e:
; zero ChargeCurrent confirmed OK
; check battery voltage low
_BatteryVoltageOverdischarge	EQU	0x0290
				MOVLW	HIGH	_BatteryVoltageOverdischarge
				SUBWF	BatteryVoltageI,w
				BNZ	CheckBatteryVoltageIdleState02
				MOVLW	LOW	_BatteryVoltageOverdischarge
				SUBWF	BatteryVoltageD,w
CheckBatteryVoltageIdleState02:
				BNC	CheckBatteryVoltageIdleState02e
; Battery voltage > 2.9V
; check battery voltage high
_BatteryVoltageOvercharge	EQU	0x0450
				MOVLW	HIGH	_BatteryVoltageOvercharge
				SUBWF	BatteryVoltageI,w
				BNZ	CheckBatteryVoltageIdleState03
				MOVLW	LOW	_BatteryVoltageOvercharge
				SUBWF	BatteryVoltageD,w
CheckBatteryVoltageIdleState03:
				BNC	CheckBatteryVoltageIdleState03e
; Battery voltage > 4.2V
; Overcharged
				MOVLW	_BATTERY_LED_Overcharged
				MOVWF	BATTERY_LED_State
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				BRA	CheckBatteryVoltageIdleStateR
; Battery voltage < 2.9V
CheckBatteryVoltageIdleState02e:
; Overdischarged
				MOVLW	_BatteryChargeMode2_State
				MOVWF	BatteryMainProcessState
				MOVLW	_BATTERY_LED_Overdischarged
				MOVWF	BATTERY_LED_State
				RCALL	ResetBatteryCapacity
				RCALL	SetBatteryChargeTimerMode2
				BRA	CheckBatteryVoltageIdleStateR
; Battery voltage < 4.2V
CheckBatteryVoltageIdleState03e:
; battery voltage OK, prepare to charge mode 1
				RCALL	SetBatteryChargeTimerMode1
		RCALL	InitBatteryVoltageCheckInterval
; copy current voltage to previous
		MOVFF	BatteryVoltageI,BatteryVoltageI_Prev
		MOVFF	BatteryVoltageD,BatteryVoltageD_Prev
		RCALL	PreloadCounter1A
; copy current temperature to previous
		MOVFF	BatteryTemperatureI,BatteryTemperatureI_Prev
		RCALL	PreloadCounter1B
				MOVLW	_BatteryChargeMode1A_State
				MOVWF	BatteryMainProcessState
				RCALL	PWM_LevelInit
; update LED
				MOVLW	_BATTERY_LED_ChargingHigh
				MOVWF	BATTERY_LED_State
				BRA	CheckBatteryVoltageIdleStateR
CheckBatteryVoltageIdleStateR:
				RETURN
;--------------------------------------------------------------------
; Returns zero flag set if overheat
CheckBatteryTemperature:
				RCALL	CheckBatteryTempMaxAllowed
				BNZ	CheckBatteryTemperatureRet
; battery overheat
				RCALL	PWM_LevelInit
				MOVLW	_BATTERY_LED_ChargeError
				MOVWF	BATTERY_LED_State
				MOVLW	_BatteryOverheatState	; _BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState

				MOVLW	HIGH	BatteryOverheatErrorMessage
				MOVWF	TBLPTRH
				MOVLW	LOW	BatteryOverheatErrorMessage
				MOVWF	TBLPTRL
				CALL	T_DisplayMessage
				BSF	STATUS,Z
				RETLW	0x00
CheckBatteryTemperatureRet:
				BCF	STATUS,Z
				RETLW	0xFF
;--------------------------------------------------------------------
BatteryChargeMode1A_State:
; check battery voltage max allowed
_BatteryVoltageChargeModeAbsMax	EQU	0x0495
				MOVLW	HIGH	_BatteryVoltageChargeModeAbsMax
				SUBWF	BatteryVoltageI,w
				BNZ	BatteryChargeMode1A_State00z
				MOVLW	LOW	_BatteryVoltageChargeModeAbsMax
				SUBWF	BatteryVoltageD,w
BatteryChargeMode1A_State00z:
				BNC	BatteryChargeMode1A_State00n
; Battery voltage > maximum allowed
				GOTO	ChargeErrorEntryPoint
BatteryChargeMode1A_State00n:
				RCALL	CalculateBatteryCapacity

				RCALL	CheckBatteryTemperature
				BZ	BatteryChargeMode1A_StateRet	; if overheat
; check source voltage
				RCALL	CheckInputVoltageValidity
				BNZ	BatteryChargeMode1A_State00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
BatteryChargeMode1A_State00s:
				RCALL	CheckInputVoltageRange
				BNZ	BatteryChargeMode1A_State01s
; source voltage is out of range
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	InvalidPowerEntryPoint
BatteryChargeMode1A_State01s:
;=========
_ChargeCurrentMode1max		EQU	_LiIonBatteryCapacity*7/D'10'/D'10' ; 0.7C *10mA
; if Current<_ChargeCurrentMode1max
				MOVLW	HIGH	_ChargeCurrentMode1max
				SUBWF	ChargeCurrentH,w
				BNZ	BatteryChargeMode1A_State01b
				MOVLW	LOW	_ChargeCurrentMode1max
				SUBWF	ChargeCurrentL,w
BatteryChargeMode1A_State01b:
				BNC	BatteryChargeMode1A_State01be
; Charge current is more then expected
				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
				GOTO	ChargeErrorEntryPoint
;				BRA	BatteryChargeMode1A_StateRet
; charge current is less than absolute maximum
BatteryChargeMode1A_State01be:
; verify charging current
_ChargeCurrentMode1		EQU	_LiIonBatteryCapacity*4/D'10'/D'10' ; 0.4C *10mA
; if Current<_ChargeCurrentMode1
				MOVLW	HIGH	_ChargeCurrentMode1
				SUBWF	ChargeCurrentH,w
				BNZ	BatteryChargeMode1A_State01
				MOVLW	LOW	_ChargeCurrentMode1
				SUBWF	ChargeCurrentL,w
BatteryChargeMode1A_State01:
				BNC	BatteryChargeMode1A_State01e
; Charge current is more then expected
				RCALL	DecPWM_Level
; check allowed time
		RCALL	DecBatteryChargeTimer
		BZ	BatteryChargeMode1A_Timeout
				BRA	BatteryChargeMode1A_StateRetC
; charge current is less than expected
BatteryChargeMode1A_State01e:
; restrict PWM voltage if too high
_BatteryVoltageChargeModeAbsM1	EQU	0x0495
				MOVLW	HIGH	_BatteryVoltageChargeModeAbsM1
				SUBWF	BatteryInVoltageI,w
				BNZ	BatteryChargeMode1A_State00w
				MOVLW	LOW	_BatteryVoltageChargeModeAbsM1
				SUBWF	BatteryInVoltageD,w
BatteryChargeMode1A_State00w:
				BNC	BatteryChargeMode1A_State00u
; Battery voltage > maximum allowed
				RCALL	DecPWM_Level
				BRA	BatteryChargeMode1A_State00v
BatteryChargeMode1A_State00u:
				RCALL	IncPWM_Level
BatteryChargeMode1A_State00v:
; check allowed time
		RCALL	DecBatteryChargeTimer
		BZ	BatteryChargeMode1A_Timeout
				BRA	BatteryChargeMode1A_StateRetC
BatteryChargeMode1A_Timeout:
				RCALL	SetReplaceBatteryState
				BRA	BatteryChargeMode1A_StateRet
BatteryChargeMode1A_StateRetC:
			DECF	BatteryTimeoutCounter,f
			BNZ	BatteryChargeMode1A_StateRet
; switch to battery voltage measuring state
			RCALL	PWM_Stop
				MOVLW	_BatteryChargeMode1B_State
				MOVWF	BatteryMainProcessState
;				BRA	BatteryChargeMode1A_StateRet
BatteryChargeMode1A_StateRet:
				RETURN
;--------------------------------------------------------------------
BatteryChargeMode1B_State:
				MOVLW	_BatteryChargeMode1C_State
				MOVWF	BatteryMainProcessState
				RETURN
;--------------------------------------------------------------------
_BatteryVoltageCheckIntervalMax	EQU	D'50'
InitBatteryVoltageCheckInterval:
				MOVLW	_BatteryVoltageCheckIntervalMax
				MOVWF	BatteryVoltageCheckInterval
				RETURN
;--------------------------------------------------------------------
BatteryChargeMode1C_State:
#if 1
		MOVLW	'*'
		CALL	QT_SendChar
		MOVF	BatteryVoltageCheckInterval,w
		CALL	DisplayHexValue
		CALL	QT_DisplayCRLF
#endif
#if 1
; check temperature delta
		DECF	TemperatureIntervalCounter,f
		BNZ	BatteryChargeMode1C_State20x
		RCALL	PreloadCounter1B
	MOVLB	(BatteryTemperatureI_Prev>>8)
		MOVF	BatteryTemperatureI_Prev,w
		SUBWF	BatteryTemperatureI,w
	MOVLB	0x00
		BTFSC	WREG,7
		BRA	BatteryChargeMode1C_State20	; if negative
		SUBLW	0x02-1		; Delta in degrees
		BNC	BatteryChargeMode1C_State20
; Battery Temperature Delta >= 2 Degrees Celsius for about 5 min
		BRA	BatteryChargeMode1C_Charged
BatteryChargeMode1C_State20:
		MOVLW	't'
		CALL	QT_SendChar
	MOVLB	(BatteryTemperatureI_Prev>>8)
		MOVF	BatteryTemperatureI_Prev,w
		SUBWF	BatteryTemperatureI,w
	MOVLB	0x00
		CALL	DisplayHexValue
		CALL	QT_DisplayCRLF
; copy current temperature to previous
		MOVFF	BatteryTemperatureI,BatteryTemperatureI_Prev
BatteryChargeMode1C_State20x:
#endif
#if 1
; check "zero or negative slope voltage"
				MOVF	BatteryVoltageI,w
				SUBWF	BatteryVoltageI_Prev,w
				BNZ	BatteryChargeMode1C_State10
				MOVF	BatteryVoltageD,w
				SUBWF	BatteryVoltageD_Prev,w
BatteryChargeMode1C_State10:
				BC	BatteryChargeMode1C_State10a
; Current Battery voltage > Previous
;				RCALL	InitBatteryVoltageCheckInterval
	MOVLW	_BatteryVoltageCheckIntervalMax
	ADDWF	BatteryVoltageCheckInterval,w
	MOVWF	BatteryVoltageCheckInterval
	SUBLW	_BatteryVoltageCheckIntervalMax
	BTFSS	STATUS,C
	RCALL	InitBatteryVoltageCheckInterval
			
				BRA	BatteryChargeMode1C_State00b
; Current Battery voltage <= Previous
BatteryChargeMode1C_State10a:
		DECF	BatteryVoltageCheckInterval,f
		BZ	BatteryChargeMode1C_Charged
#endif
; copy current voltage to previous
BatteryChargeMode1C_State00b:
		MOVFF	BatteryVoltageI,BatteryVoltageI_Prev
		MOVFF	BatteryVoltageD,BatteryVoltageD_Prev
				BRA	BatteryChargeMode1C_State00a
BatteryChargeMode1C_Charged:
				RCALL	PWM_LevelInit
				MOVLW	_BatteryCharged
				MOVWF	BatteryMainProcessState
;
				MOVLW	_BATTERY_LED_Ready
				MOVWF	BATTERY_LED_State
				BRA	BatteryChargeMode1C_StateRet
BatteryChargeMode1C_State00a:
		RCALL	PreloadCounter1A
		RCALL	PWM_LevelUpdate
				MOVLW	_BatteryChargeMode1A_State
				MOVWF	BatteryMainProcessState
BatteryChargeMode1C_StateRet:
				RETURN
;--------------------------------------------------------------------
_MaxCounter1A		EQU	D'30'+1
PreloadCounter1A:
			MOVLW	_MaxCounter1A
			MOVWF	BatteryTimeoutCounter
			RETURN
;--------------------------------------------------------------------
PreloadCounter1B:
			MOVLW	D'10'+1
			MOVWF	TemperatureIntervalCounter
			RETURN
;--------------------------------------------------------------------
; Replace Battery
SetReplaceBatteryState:
				MOVLW	_BATTERY_LED_ChargeError
				MOVWF	BATTERY_LED_State
				RCALL	SetBatteryChargeTimerRpl
				MOVLW	_ReplaceBatteryState
				MOVWF	BATTERY_ProcessState
				RETURN
;--------------------------------------------------------------------
BatteryOverheatState:
				RCALL	CalculateBatteryCapacity
; do nothing
				RCALL	CheckBatteryTempNormal
				BNZ	BatteryOverheatStateRet
; battery temperature is OK now
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				BRA	BatteryChargeMode1A_StateRet
BatteryOverheatStateRet:
				RETURN

;--------------------------------------------------------------------
_BatteryTemperatureMaxAllowed	EQU	D'60'
; out: zero flag is set if overheat
CheckBatteryTempMaxAllowed:
				MOVFF	BatteryTemperatureI,WREG
				SUBLW	_BatteryTemperatureMaxAllowed+D'55'	; to use unsigned data
				BC	CheckBatteryTempMaxAllowed01
; Battery temp > max
				BSF	STATUS,Z
				RETLW	0x00
CheckBatteryTempMaxAllowed01:
				BCF	STATUS,Z
				RETLW	0xFF
;--------------------------------------------------------------------
_BatteryTemperatureNormal	EQU	D'30'
; out: zero flag is set if normal
CheckBatteryTempNormal:
				MOVFF	BatteryTemperatureI,WREG
				SUBLW	_BatteryTemperatureNormal+D'55'	; to use unsigned data
				BNC	CheckBatteryTempNormal01
; Battery temp <= normal
				BSF	STATUS,Z
				RETLW	0x00
CheckBatteryTempNormal01:
				BCF	STATUS,Z
				RETLW	0xFF

;--------------------------------------------------------------------
; out: zero flag is set if overvoltage
CheckBatteryVoltageMaxAllowed:
; check battery voltage max allowed
_BatteryVoltageChargeModeMax	EQU	0x0465
				MOVLW	HIGH	_BatteryVoltageChargeModeMax
				SUBWF	BatteryVoltageI,w
				BNZ	CheckBatteryVoltageMaxAllowed0
				MOVLW	LOW	_BatteryVoltageChargeModeMax
				SUBWF	BatteryVoltageD,w
CheckBatteryVoltageMaxAllowed0:
				BNC	CheckBatteryVoltageMaxAllowed1
; Battery voltage > maximum allowed
				CALL	PWM_LevelInit
				BSF	STATUS,Z
				RETLW	0x00
; Battery voltage <= max
CheckBatteryVoltageMaxAllowed1:
				BCF	STATUS,Z
				RETLW	0xFF
;--------------------------------------------------------------------
BatteryChargeModeT_State:
				RCALL	CalculateBatteryCapacity

				RCALL	CheckBatteryTemperature
				BZ	BatteryChargeModeT_StateRet	; if overheat
; check source voltage
				RCALL	CheckInputVoltageValidity
				BNZ	BatteryChargeModeT_State00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
BatteryChargeModeT_State00s:
				RCALL	CheckInputVoltageRange
				BNZ	BatteryChargeModeT_State01s
; source voltage is out of range
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	InvalidPowerEntryPoint
BatteryChargeModeT_State01s:
				RCALL	CheckBatteryVoltageMaxAllowed
;				BZ	BatteryChargeModeT_Err
				BTFSC	STATUS,Z
				GOTO	BatteryOverchargedEntryPoint
; check battery voltage
_BatteryVoltageChargeModeT_Fin	EQU	0x0415
				MOVLW	HIGH	_BatteryVoltageChargeModeT_Fin
				SUBWF	BatteryVoltageI,w
				BNZ	BatteryChargeModeT_State00
				MOVLW	LOW	_BatteryVoltageChargeModeT_Fin
				SUBWF	BatteryVoltageD,w
BatteryChargeModeT_State00:
				BNC	BatteryChargeModeT_State00a
; Battery voltage > 4.15V
				RCALL	DecPWM_Level
				BRA	BatteryChargeModeT_State02
; Battery voltage <= 4.15V
BatteryChargeModeT_State00a:
				RCALL	IncPWM_Level
BatteryChargeModeT_State00b:
_ChargeCurrentModeT_max		EQU	_LiIonBatteryCapacity*6/D'10'/D'10' ; 0.6C *10mA
; if Current<_ChargeCurrentModeT
				MOVLW	HIGH	_ChargeCurrentModeT_max
				SUBWF	ChargeCurrentH,w
				BNZ	BatteryChargeModeT_State01
				MOVLW	LOW	_ChargeCurrentModeT_max
				SUBWF	ChargeCurrentL,w
BatteryChargeModeT_State01:
				BNC	BatteryChargeModeT_State01e
; Charge current is more then expected maximum
; error
BatteryChargeModeT_Err:
				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
				GOTO	ChargeErrorEntryPoint
; charge current is less than expected maximum
BatteryChargeModeT_State01e:
; check allowed time
		CALL	DecBatteryChargeTimer
		BZ	BatteryChargeModeT_Timeout

				BRA	BatteryChargeModeT_StateRet
BatteryChargeModeT_State02:
; check if current reduced to 0.1C
; if OK then battery charged
; Finished
_ChargeCurrentModeT_FinHigh	EQU	_LiIonBatteryCapacity/D'10'/D'10'	; 0.1C *10mA
; if Current<_ChargeCurrentModeT
				MOVLW	HIGH	_ChargeCurrentModeT_FinHigh
				SUBWF	ChargeCurrentH,w
				BNZ	BatteryChargeModeT_State03
				MOVLW	LOW	_ChargeCurrentModeT_FinHigh
				SUBWF	ChargeCurrentL,w
BatteryChargeModeT_State03:
				BNC	BatteryChargeModeT_State03e
; Charge current is more then specified
; - charging in process
				BRA	BatteryChargeModeT_State00b
; charge current is less than expected
BatteryChargeModeT_State03e:
				RCALL	PWM_LevelInit
				MOVLW	_BatteryCharged
				MOVWF	BatteryMainProcessState
;
				MOVLW	_BATTERY_LED_Ready
				MOVWF	BATTERY_LED_State
				BRA	BatteryChargeModeT_StateRet
BatteryChargeModeT_Timeout:
				RCALL	SetReplaceBatteryState
;				BRA	BatteryChargeModeT_StateRet
BatteryChargeModeT_StateRet:
				RETURN
;--------------------------------------------------------------------
BatteryChargeMode2_State:
				RCALL	CalculateBatteryCapacity

				RCALL	CheckBatteryTemperature
				BZ	BatteryChargeMode2_StateRet	; if overheat
; check source voltage
				RCALL	CheckInputVoltageValidity
				BNZ	BatteryChargeMode2_State00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
; We have source power connected
BatteryChargeMode2_State00s:
				RCALL	CheckInputVoltageRange
				BNZ	BatteryChargeMode2_State01s
; source voltage is out of range
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				BRA	BatteryChargeMode2_StateRet
; source voltage is OK
BatteryChargeMode2_State01s:
				RCALL	CheckBatteryVoltageMaxAllowed
				BZ	BatteryChargeMode2_Err

; check battery voltage
_BatteryVoltageChargeMode2Fin	EQU	0x0300
				MOVLW	HIGH	_BatteryVoltageChargeMode2Fin
				SUBWF	BatteryVoltageI,w
				BNZ	BatteryChargeMode2_State00
				MOVLW	LOW	_BatteryVoltageChargeMode2Fin
				SUBWF	BatteryVoltageD,w
BatteryChargeMode2_State00:
				BNC	BatteryChargeMode2_State00a
; Battery voltage > 3.0V
; Charging Finished
				RCALL	PWM_LevelInit
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				BRA	BatteryChargeMode2_StateRet
BatteryChargeMode2_State00a:

_ChargeCurrentMode2		EQU	D'13'	; *10mA
; if Current<_ChargeCurrentMode1
				MOVLW	HIGH	_ChargeCurrentMode2
				SUBWF	ChargeCurrentH,w
				BNZ	BatteryChargeMode2_State01
				MOVLW	LOW	_ChargeCurrentMode2
				SUBWF	ChargeCurrentL,w
BatteryChargeMode2_State01:
				BNC	BatteryChargeMode2_State01e
; Charge current is more then expected
				RCALL	DecPWM_Level
; check timer
			RCALL	DecBatteryChargeTimer
			BZ	BatteryChargeMode2_Repl
				BRA	BatteryChargeMode2_StateRet
BatteryChargeMode2_Repl:
				RCALL	SetReplaceBatteryState
				BRA	BatteryChargeMode2_StateRet
; charge current is less than expected
BatteryChargeMode2_State01e:
				RCALL	IncPWM_Level
; check timer
			RCALL	DecBatteryChargeTimer
			BZ	BatteryChargeMode2_Repl
#if 0
; useful in checking power supply quality
				BNZ	BatteryChargeMode2_StateRet
; error
				RCALL	PWM_LevelInit
				CALL	BatteryChargeErrorStateInit
				MOVLW	_BatteryChargeErrorState
				MOVWF	BatteryMainProcessState
#endif
;				MOVLW	_BATTERY_LED_Overdischarged
;				MOVWF	BATTERY_LED_State
				BRA	BatteryChargeMode2_StateRet
BatteryChargeMode2_Err:
BatteryOverchargedEntryPoint:
;				RCALL	PWM_LevelInit
				RCALL	BatteryChargeErrorStateInit
				MOVLW	_BatteryChargeErrorState
				MOVWF	BatteryMainProcessState
;
				MOVLW	_BATTERY_LED_Overcharged
				MOVWF	BATTERY_LED_State
;				BRA	BatteryChargeMode2_StateRet
BatteryChargeMode2_StateRet:
				RETURN
;--------------------------------------------------------------------
ReplaceBatteryState:
; check source voltage
				RCALL	CheckInputVoltageValidity
				BNZ	ReplaceBatteryState00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
ReplaceBatteryState00s:

				RCALL	DecBatteryChargeTimer
				BZ	ReplaceBatteryStateRet
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
ReplaceBatteryStateRet:
				RETURN

;--------------------------------------------------------------------
BatteryCharged:
				RCALL	CalculateBatteryCapacity

				RCALL	CheckBatteryTemperature
				BZ	BatteryChargedStateRet		; if overheat
; check source voltage
				RCALL	CheckInputVoltageValidity
				BNZ	BatteryCharged00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
BatteryCharged00s:
; check battery voltage
_BatteryVoltageChargeBegin	EQU	0x0418
				MOVLW	HIGH	_BatteryVoltageChargeBegin
				SUBWF	BatteryVoltageI,w
				BNZ	BatteryChargedState01
				MOVLW	LOW	_BatteryVoltageChargeBegin
				SUBWF	BatteryVoltageD,w
BatteryChargedState01:
				BNC	BatteryChargedState01a
; Battery voltage > 4.18V
				RCALL	PWM_LevelInit
				BRA	BatteryChargedStateRet
; Battery voltage <= 4.18V
BatteryChargedState01a:
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState

				BRA	BatteryChargedStateRet
BatteryChargedStateRet:
				RETURN
;--------------------------------------------------------------------
PWM_LevelInit:
				CLRF	PWM_Level
PWM_LevelUpdate:
				MOVF	PWM_Level,w
				MOVWF	CCPR2L
				RETURN
PWM_Stop:
				CLRF	CCPR2L
				RETURN
;-------------------------------------------------------------------
DecPWM_Level:
				DECF	PWM_Level,f
				MOVF	PWM_Level,w
				SUBLW	0xFF
				MOVLW	0x00
				BTFSC	STATUS,Z
				MOVWF	PWM_Level
				BRA	PWM_LevelUpdate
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
			MOVWF	CCPR2L
				SUBLW	_MaxPWM_Level
				RETLW	0x00

;--------------------------------------------------------------------
BatteryChargeErrorStateInit:
; set timeout
				MOVLW	D'32'
				MOVWF	BatteryTimeoutCounter
				RETURN

;--------------------------------------------------------------------
BatteryChargeErrorState:
; check source voltage
				CALL	CheckInputVoltageValidity
				BNZ	BatteryChargeErrorState00s
; power loss
				GOTO	PowerLossEntryPoint
BatteryChargeErrorState00s:
				DECF	BatteryTimeoutCounter,f
				BNZ	BatteryChargeErrorStateRet
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
BatteryChargeErrorStateRet:
				RETURN
