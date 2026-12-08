; for 3xAA-sized Ni-MH elements

; Set module version
#define NiMH_VERSION_STRING01	'2'
#define NiMH_VERSION_STRING02	'0'
#define NiMH_VERSION_STRING03	'0'
#define NiMH_VERSION_STRING04	'4'
#define NiMH_VERSION_STRING05	'-'
#define NiMH_VERSION_STRING06	'0'
#define NiMH_VERSION_STRING07	'5'
#define NiMH_VERSION_STRING08	'0'
#define NiMH_VERSION_STRING09	'3'
#define NiMH_VERSION_STRING10	'a'

_NiMhBatteryCapacity		EQU	D'1000'	; mAh

; delta temperature is checked during that time (1 unit is about 1 minute)
_DeltaTemperatureCheckInterval	EQU	D'5'

_DeltaTemperature		EQU	D'2'	; Degrees C
; interval for checking delta voltage (number of loops)
; one loop is about 1 second
_BatteryLoopCounter	EQU	D'60'

_BatteryVoltageChargeModeAbsMax	EQU	0x0495	; =1.65*3
_BatteryTemperatureMaxAllowed	EQU	D'45'

;--------------------------------------------------------------------
; Maximum time allowed for charge mode 2 (Conditioning charge)
_ChargeMode2_Timeout	EQU	D'3600'	; about 1 hour

;--------------------------------------------------------------------
; Maximum time allowed for charge mode (Maintenance charge)
_ChargeModeM_Timeout	EQU	D'60'	; about 1 min

;--------------------------------------------------------------------
; Idle time to wait
_ChargeModeWaitIdleTimeout	EQU	D'60'*D'10'	; about 15 min

; if less then consider it as power loss
_MinimumInputVoltage		EQU	0x05	; in BCD format

_MinimumValidInputVoltage	EQU	0x07	; in BCD format
_MaximumValidInputVoltage	EQU	0x16	; in BCD format

;--------------------------------------------------------------------
; Maximum time allowed for ReplaceBattery mode
_ReplaceBatteryTimeout	EQU	D'3600'*D'10'	; for about 10 hours
;--------------------------------------------------------------------
; Maximum time allowed for charge mode 1 (main charge)
_ChargeMode1_Timeout	EQU	D'3600'*D'6'

_BatteryVoltageOverdischarge	EQU	0x0288	; 2.88=0.96*3
_BatteryVoltageOvercharge	EQU	0x0450	; 4.50=1.50*3

_ChargeCurrentMode1max		EQU	_NiMhBatteryCapacity*7/D'10'/D'10' ; 0.7C *10mA
_ChargeCurrentMode1		EQU	_NiMhBatteryCapacity*4/D'10'/D'10' ; 0.4C *10mA

; limited current if ME battery is not fully charged (to prevent power supply overload)
_ChargeCurrentMode1L		EQU	_NiMhBatteryCapacity*2/D'10'/D'10' ; 0.2C *10mA

_ChargeCurrentModeMmax		EQU	_NiMhBatteryCapacity*2/D'10'/D'10' ; 0.2C *10mA
_ChargeCurrentModeM		EQU	_NiMhBatteryCapacity*2/D'10'/D'100' ; 0.02C *10mA

_BatteryVoltageChargeMode2Fin	EQU	0x0300	; 3.00=1.00*3
_ChargeCurrentMode2		EQU	_NiMhBatteryCapacity*8/D'10'/D'100' ; 0.08C *10mA

_BatteryVoltageChargeRestart	EQU	0x0360	; 3.60=1.20*3

_ChargeCurrentIdle		EQU	0x0002+1
_BatteryTemperatureNormal	EQU	D'33'
_BatteryVoltageChargeMode2Max	EQU	0x0465	; 4.65=1.55*3

; system is not operational below this level
_BatteryVoltageLowCritical	EQU	0x0300	; 1.00*3

;--------------------------------------------------------------------
_MaxPWM_Level			EQU	0x7F

;--------------------------------------------------------------------
DeltaVoltageProcessInit:
			MOVLW	_CountPrev
			MOVWF	DeltaProcessState
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if Delta is negative (charging finished)
; should be called once in about 1 minute
DeltaVoltageProcess:
			MOVF	DeltaProcessState,w
			SUBLW	_CountPrev
			BNZ	DeltaProcess01
; _CountPrev State
; remember result and change state
	MOVFF	BatteryVoltageBinH,V_Batt_NC_CurrentH
	MOVFF	BatteryVoltageBinL,V_Batt_NC_CurrentL
	MOVFF	BatteryVoltageBinH,V_Batt_NC_PrevH
	MOVFF	BatteryVoltageBinL,V_Batt_NC_PrevL

			MOVLW	_CountCurrent
			MOVWF	DeltaProcessState
; clear delta
		CLRF	V_Batt_NC_DeltaH
		CLRF	V_Batt_NC_DeltaL

#if 0
		MOVLW	'c'
		CALL	T_SendCharM

	MOVFF	V_Batt_NC_CurrentH,WREG
	CALL	DisplayHexValue
	MOVFF	V_Batt_NC_CurrentL,WREG
	CALL	DisplayHexValue
		CALL	QT_DisplayCRLF
endif
			BRA	DeltaProcessRet
DeltaProcess01:
			MOVF	DeltaProcessState,w
			SUBLW	_CountCurrent
			BNZ	DeltaProcess02
; _CountCurrent State

; copy current to prev
		MOVFF	V_Batt_NC_CurrentH,V_Batt_NC_PrevH
		MOVFF	V_Batt_NC_CurrentL,V_Batt_NC_PrevL

; get current data
	MOVFF	BatteryVoltageBinH,V_Batt_NC_CurrentH
	MOVFF	BatteryVoltageBinL,V_Batt_NC_CurrentL

; calculate delta
; V_Batt_NC_Delta=V_Batt_NC_Current-V_Batt_NC_Prev
; SUB: Result=A-B
	MOVLB	(V_Batt_NC_PrevH>>8)
		MOVF	V_Batt_NC_PrevH,w,BANKED	; Process the High Byte
	 	SUBWF	V_Batt_NC_CurrentH,w,BANKED	;
	MOVLB	0x00
		MOVWF	V_Batt_NC_DeltaH		; Store the Result

	MOVLB	(V_Batt_NC_PrevL>>8)
		MOVF	V_Batt_NC_PrevL,w		; Process the Low Byte
		SUBWF	V_Batt_NC_CurrentL,w		;
	MOVLB	0x00
		MOVWF	V_Batt_NC_DeltaL
		BTFSS	STATUS,C	;
		DECF	V_Batt_NC_DeltaH,f	; Decrement the High Byte

#if 1
			BTFSS	TraceToTerminalFlag,_TraceBatteryParametersFlag
			BRA	DeltaProcess01_Skip
; print Delta
		CALL	QT_DisplayCRLF
		MOVLW	'D'
		CALL	QT_SendChar
		MOVLW	'e'
		CALL	QT_SendChar
		MOVLW	'l'
		CALL	QT_SendChar
		MOVLW	't'
		CALL	QT_SendChar
		MOVLW	'a'
		CALL	QT_SendChar
		MOVLW	':'
		CALL	QT_SendChar
		MOVLW	' '
		CALL	QT_SendChar


		MOVFF	V_Batt_NC_DeltaH,WREG
		CALL	DisplayHexValue
		MOVFF	V_Batt_NC_DeltaL,WREG
		CALL	DisplayHexValue
		CALL	QT_DisplayCRLF
DeltaProcess01_Skip:
#endif
			BRA	DeltaProcessRet
DeltaProcess02:
			MOVLW	_DeltaProcessStateError
			GOTO	CriticalError
DeltaProcessRet:
; check Delta sign
		MOVFF	V_Batt_NC_DeltaH,WREG
		BSF	STATUS,Z
		BTFSS	WREG,7
		BCF	STATUS,Z

; return corresponding result code in W
			BTFSS	STATUS,Z
			RETLW	0xFF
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
				BRA	BatteryChargeMode1B_State	; 4
_BatteryChargeMode1C_State	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryChargeMode1C_State	; 5
_BatteryChargeMode2_State	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryChargeMode2_State
_BatteryChargeModeM_State	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryChargeModeM_State
_BatteryChargedState		EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryChargedState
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
				GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
ProcessBatteryMainInit:
				MOVLW	_BatteryMainInitState
				MOVWF	BatteryMainProcessState
				RETURN
;--------------------------------------------------------------------
; in: BatteryVoltageI, BatteryVoltageD
; out: BatteryCapacity
; capcity (approx.) = 1.00V - 0%, 1.25V or more - 99%
CalculateBatteryCapacity:
				MOVF	BatteryVoltageI,w
				BZ	CalculateBatteryCapacity00	;	=0
				MOVF	BatteryVoltageI,w
				SUBLW	D'2'-1
				BC	CalculateBatteryCapacityNN	;	<2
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
; if >25
				MOVLW	D'25'-1
				SUBWF	BinL,w
				BC	CalculateBatteryCapacityNN1	; <25
				MOVLW	D'99'
				BRA	CalculateBatteryCapacityFin
CalculateBatteryCapacityNN1:
				MOVF	BinL,w
				ADDWF	BinL,w
				ADDWF	BinL,w
				ADDWF	BinL,w
;				BRA	CalculateBatteryCapacityFin
CalculateBatteryCapacityFin:
				MOVFF	WREG,BatteryCapacity
				RETURN
;--------------------------------------------------------------------
BatteryMainInitState:
				RCALL	PWM_LevelInit
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState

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
				MOVLW	HIGH	_BatteryVoltageLowCritical
				SUBWF	BatteryVoltageI,w
				BNZ	BatteryMainChkSrcVoltageState0a
				MOVLW	LOW	_BatteryVoltageLowCritical
				SUBWF	BatteryVoltageD,w
BatteryMainChkSrcVoltageState0a:
				BC	BatteryMainChkSrcVoltageState0b
; Battery voltage <= _BatteryVoltageLowCritical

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
;				BRA	BatteryMainChkSrcVoltageStateRet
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
;				BRA	BatteryMainEmptyState01_Ret
BatteryMainEmptyState01_Ret:
				RETURN

;--------------------------------------------------------------------
; out: zero flag is set if not valid range
; (_MinimumValidInputVoltage.._MaximumValidInputVoltage)
CheckInputVoltageRange:
; Check for undervoltage
				MOVLW	_MinimumValidInputVoltage	;
				SUBWF	SourceVoltageI,w
				BC	CheckInputVoltageRange01
; Overvoltage (SourceVoltageI < _MinimumValidInputVoltage)
				BRA	CheckInputVoltageRangeErr
CheckInputVoltageRange01:
; Check for overvoltage
				MOVLW	_MaximumValidInputVoltage	;
				SUBWF	SourceVoltageI,w
				BNC	CheckInputVoltageRange02
; Overvoltage (SourceVoltageI >= _MaximumValidInputVoltage)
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
				MOVLW	_MinimumInputVoltage
				SUBWF	SourceVoltageI,w
				BC	CheckInputVoltageValidityRetOk
; SourceVoltageI < _MinimumInputVoltage
				RCALL	PWM_LevelInit
				BSF	STATUS,Z
				RETLW	0x00
CheckInputVoltageValidityRetOk:
				BCF	STATUS,Z
				RETLW	0xFF
				
;--------------------------------------------------------------------
CheckBatteryVoltageIdleState:
				CALL	CalculateBatteryCapacity

				MOVLW	HIGH	_ChargeCurrentIdle
				SUBWF	ChargeCurrentH,w
				BNZ	CheckBatteryVoltageIdleState01
				MOVLW	LOW	_ChargeCurrentIdle
				SUBWF	ChargeCurrentL,w
CheckBatteryVoltageIdleState01:
				BNC	CheckBatteryVoltageIdleState01e
; Charge current actually present however it should be none
; HARDWARE ERROR
				BRA	ChargeErrorEntryPoint
ChargeErrorEntryPoint:
				RCALL	PWM_LevelInit
				RCALL	SetBatteryChargeErrorTimeout

				MOVLW	_BATTERY_LED_ChargeError
				MOVWF	BATTERY_LED_State

				MOVLW	_BatteryChargeErrorState
				MOVWF	BatteryMainProcessState
				BRA	CheckBatteryVoltageIdleStateR
CheckBatteryVoltageIdleState01e:
; zero ChargeCurrent confirmed OK
; check battery voltage low
				MOVLW	HIGH	_BatteryVoltageOverdischarge
				SUBWF	BatteryVoltageI,w
				BNZ	CheckBatteryVoltageIdleState02
				MOVLW	LOW	_BatteryVoltageOverdischarge
				SUBWF	BatteryVoltageD,w
CheckBatteryVoltageIdleState02:
				BNC	CheckBatteryVoltageIdleState02e
; Battery voltage > _BatteryVoltageOverdischarge
; check battery voltage high
				MOVLW	HIGH	_BatteryVoltageOvercharge
				SUBWF	BatteryVoltageI,w
				BNZ	CheckBatteryVoltageIdleState03
				MOVLW	LOW	_BatteryVoltageOvercharge
				SUBWF	BatteryVoltageD,w
CheckBatteryVoltageIdleState03:
				BNC	CheckBatteryVoltageIdleState03e
; Battery voltage > _BatteryVoltageOvercharge
; Overcharged
				MOVLW	_BATTERY_LED_Overcharged
				MOVWF	BATTERY_LED_State

				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				BRA	CheckBatteryVoltageIdleStateR
; Battery voltage < _BatteryVoltageOverdischarge
CheckBatteryVoltageIdleState02e:
; Overdischarged

				MOVLW	_BATTERY_LED_Overdischarged
				MOVWF	BATTERY_LED_State

				RCALL	ResetBatteryCapacity

				RCALL	SetBatteryChargeTimerMode2
; change state
				MOVLW	_BatteryChargeMode2_State
				MOVWF	BatteryMainProcessState
				BRA	CheckBatteryVoltageIdleStateR
; Battery voltage < _BatteryVoltageOvercharge
CheckBatteryVoltageIdleState03e:
; battery voltage OK, prepare to charge mode 1
				RCALL	SetBatteryChargeTimerMode1

			CALL	DeltaVoltageProcessInit

; set loop counter
			MOVLW	_BatteryLoopCounter
			MOVWF	BatteryLoopCounter

				RCALL	PWM_LevelInit
; update LED
				MOVLW	_BATTERY_LED_ChargingHigh
				MOVWF	BATTERY_LED_State

			CALL	InitBatteryTemperatureDelta
; change state
				MOVLW	_BatteryChargeMode1A_State
				MOVWF	BatteryMainProcessState
;				BRA	CheckBatteryVoltageIdleStateR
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

				MOVLW	_BatteryOverheatState
				MOVWF	BatteryMainProcessState
; display critical message on terminal
				MOVLW	HIGH	BatteryOverheatErrorMessage
				MOVWF	TBLPTRH
				MOVLW	LOW	BatteryOverheatErrorMessage
				MOVWF	TBLPTRL
				CALL	QT_DisplayMessage

				BSF	STATUS,Z
				RETLW	0x00
CheckBatteryTemperatureRet:
				BCF	STATUS,Z
				RETLW	0xFF
;--------------------------------------------------------------------
BatteryChargeMode1A_State:
; check battery voltage max allowed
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
				BZ	ChargeErrorEntryPoint	; if overheat
; check battery temperature increase
		RCALL	CheckBatteryTemperatureDelta
		BTFSC	STATUS,Z
		BRA	BatteryCharged	; if delta >=nn degrees C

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
; if Current<_ChargeCurrentMode1max
				MOVLW	HIGH	_ChargeCurrentMode1max
				SUBWF	ChargeCurrentH,w
				BNZ	BatteryChargeMode1A_State01b
				MOVLW	LOW	_ChargeCurrentMode1max
				SUBWF	ChargeCurrentL,w
BatteryChargeMode1A_State01b:
				BNC	BatteryChargeMode1A_State01be
; Charge current is more then expected
;				MOVLW	_BATTERY_LED_Off
;				MOVWF	BATTERY_LED_State
				GOTO	ChargeErrorEntryPoint
;				BRA	BatteryChargeMode1A_StateRet
; charge current is less than absolute maximum
BatteryChargeMode1A_State01be:
; check if ME battery is not fully charged (100% capacity), 
;  then limit charging current to prevent power supply overload
			MOVFF	ME_BatteryChargeLevel,WREG
			SUBLW	D'100'
			BZ	BatteryChargeMode1A_State01bf	; allow maximum charging current
; limit charging current
; if Current<_ChargeCurrentMode1L
				MOVLW	HIGH	_ChargeCurrentMode1L
				SUBWF	ChargeCurrentH,w
				BNZ	BatteryChargeMode1A_State01
				MOVLW	LOW	_ChargeCurrentMode1L
				SUBWF	ChargeCurrentL,w
				BRA	BatteryChargeMode1A_State01
BatteryChargeMode1A_State01bf:
; verify charging current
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
				BRA	BatteryChargeMode1A_State01x
; charge current is less than expected
BatteryChargeMode1A_State01e:
; restrict PWM voltage if too high
				RCALL	IncRestrictPWM_Voltage
BatteryChargeMode1A_State01x:
; check allowed time
			RCALL	DecBatteryChargeTimer
			BZ	BatteryChargeMode1A_Timeout
				BRA	BatteryChargeMode1A_StateRetC
BatteryChargeMode1A_Timeout:
#if 1
; $$$ remove after testing
			MOVLW	_BatteryChargeTimeout1A
			CALL	CriticalError
#endif
				RCALL	SetReplaceBatteryState
				BRA	BatteryChargeMode1A_StateRetC
BatteryChargeMode1A_StateRetC:
			DECFSZ	BatteryLoopCounter,f
			BRA	BatteryChargeMode1A_StateRet
; switch to battery voltage measuring state
			RCALL	PWM_Stop
				MOVLW	_BatteryChargeMode1B_State
				MOVWF	BatteryMainProcessState
;				BRA	BatteryChargeMode1A_StateRet
BatteryChargeMode1A_StateRet:
				RETURN
;--------------------------------------------------------------------
BatteryChargeMode1B_State:
			CALL	DeltaVoltageProcess
			BNZ	BatteryChargeMode1B_State01
; DeltaVoltage is negative, charging completed
			GOTO	BatteryCharged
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
BatteryChargeMode1C_StateRet:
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
			BRA	UpdateBatteryTemperatureDeltaRet
; reset time interval
			RCALL	InitBatteryTemperatureDelta

UpdateBatteryTemperatureDelta01:
; copy current temperature to previous
			MOVFF	BatteryTemperatureI,BatteryTemperatureI_Prev	; *
UpdateBatteryTemperatureDeltaRet:
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if Delta >=_DeltaTemperature
CheckBatteryTemperatureDelta:
	MOVLB	(BatteryTemperatureI_Prev>>8)
		MOVF	BatteryTemperatureI_Prev,w,BANKED
		SUBWF	BatteryTemperatureI,w,BANKED
	MOVLB	0x00
		BTFSC	WREG,7
		BRA	CheckBatteryTemperatureDeltaRet1
		SUBLW	_DeltaTemperature-1		; Delta in degrees
		BC	CheckBatteryTemperatureDeltaRet1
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

				RCALL	SetBatteryChargeTimerRpl
; change state
				MOVLW	_ReplaceBatteryState
				MOVWF	BatteryMainProcessState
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
CheckBatteryVoltageMaxAllowedM2:
; check battery voltage max allowed
				MOVLW	HIGH	_BatteryVoltageChargeMode2Max
				SUBWF	BatteryVoltageI,w
				BNZ	CheckBatteryVoltageMaxAllowed0
				MOVLW	LOW	_BatteryVoltageChargeMode2Max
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
; out: zero flag is set if more than max. allowed
ChkBattVoltageChargeModeAbsMax:
				MOVLW	HIGH	_BatteryVoltageChargeModeAbsMax
				SUBWF	BatteryVoltageI,w
				BNZ	ChkBattVoltageChargeModeAbsMax0z
				MOVLW	LOW	_BatteryVoltageChargeModeAbsMax
				SUBWF	BatteryVoltageD,w
ChkBattVoltageChargeModeAbsMax0z:
				BNC	ChkBattVoltageChargeModeAbsMax0n
; Battery voltage > maximum allowed
				BSF	STATUS,Z
				RETLW	0x00
ChkBattVoltageChargeModeAbsMax0n:
				BCF	STATUS,Z
				RETLW	0xFF
;--------------------------------------------------------------------
IncRestrictPWM_Voltage:
; restrict PWM voltage if too high
				MOVLW	HIGH	_BatteryVoltageChargeModeAbsMax
				SUBWF	BatteryInVoltageI,w
				BNZ	RestrictPWM_Voltage00w
				MOVLW	LOW	_BatteryVoltageChargeModeAbsMax
				SUBWF	BatteryInVoltageD,w
RestrictPWM_Voltage00w:
				BNC	RestrictPWM_Voltage00u
; Input voltage > maximum allowed
				RCALL	DecPWM_Level
				BRA	RestrictPWM_Voltage00v
RestrictPWM_Voltage00u:
				RCALL	IncPWM_Level
RestrictPWM_Voltage00v:
				RETURN
;--------------------------------------------------------------------
BatteryChargeModeM_State:
; check battery voltage max allowed
				RCALL	ChkBattVoltageChargeModeAbsMax
				BTFSC	STATUS,Z
				GOTO	ChargeErrorEntryPoint

				RCALL	CalculateBatteryCapacity

				RCALL	CheckBatteryTemperature
				BTFSC	STATUS,Z
				BRA	ChargeErrorEntryPoint	; if overheat
; check battery temperature increase
			RCALL	CheckBatteryTemperatureDelta
			BTFSC	STATUS,Z
			BRA	BatteryCharged	; if delta >=_DeltaTemperature degrees C

; check source voltage
				RCALL	CheckInputVoltageValidity
				BNZ	BatteryChargeModeM_State00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
BatteryChargeModeM_State00s:
				RCALL	CheckInputVoltageRange
				BNZ	BatteryChargeModeM_State01s
; source voltage is out of range
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	InvalidPowerEntryPoint
BatteryChargeModeM_State01s:
; if Current<_ChargeCurrentModeMmax
				MOVLW	HIGH	_ChargeCurrentModeMmax
				SUBWF	ChargeCurrentH,w
				BNZ	BatteryChargeModeM_State01b
				MOVLW	LOW	_ChargeCurrentModeMmax
				SUBWF	ChargeCurrentL,w
BatteryChargeModeM_State01b:
				BNC	BatteryChargeModeM_State01be
; Charge current is more then expected maximum
;				MOVLW	_BATTERY_LED_Off
;				MOVWF	BATTERY_LED_State
				GOTO	ChargeErrorEntryPoint
;				BRA	BatteryChargeModeM_StateRet
; charge current is less than absolute maximum
BatteryChargeModeM_State01be:
; verify charging current
; if Current<_ChargeCurrentModeM
				MOVLW	HIGH	_ChargeCurrentModeM
				SUBWF	ChargeCurrentH,w
				BNZ	BatteryChargeModeM_State01
				MOVLW	LOW	_ChargeCurrentModeM
				SUBWF	ChargeCurrentL,w
BatteryChargeModeM_State01:
				BNC	BatteryChargeModeM_State01e
; Charge current is more then expected
				RCALL	DecPWM_Level
				BRA	BatteryChargeModeM_State01f
; charge current is less than expected
BatteryChargeModeM_State01e:
; restrict PWM voltage if too high
				RCALL	IncRestrictPWM_Voltage
BatteryChargeModeM_State01f:
; check allowed time
		RCALL	DecBatteryChargeTimer
		BZ	BatteryChargeModeM_Timeout
				BRA	BatteryChargeModeM_StateRet
BatteryChargeModeM_Timeout:
			GOTO	BatteryCharged
;				BRA	BatteryChargeModeM_StateRet
BatteryChargeModeM_StateRet:
				RETURN
;--------------------------------------------------------------------
BatteryChargeMode2_State:
				RCALL	CalculateBatteryCapacity

				RCALL	CheckBatteryTemperature
				BTFSC	STATUS,Z
				BRA	ChargeErrorEntryPoint	; if overheat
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
				RCALL	CheckBatteryVoltageMaxAllowedM2
				BZ	BatteryChargeMode2_Err

; check battery voltage
				MOVLW	HIGH	_BatteryVoltageChargeMode2Fin
				SUBWF	BatteryVoltageI,w
				BNZ	BatteryChargeMode2_State00
				MOVLW	LOW	_BatteryVoltageChargeMode2Fin
				SUBWF	BatteryVoltageD,w
BatteryChargeMode2_State00:
				BNC	BatteryChargeMode2_State00a
; Battery voltage > _BatteryVoltageChargeMode2Fin
; Charging Finished
				RCALL	PWM_LevelInit
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				BRA	BatteryChargeMode2_StateRet
BatteryChargeMode2_State00a:
; if Battery voltage <= _BatteryVoltageChargeMode2Fin
				MOVLW	HIGH	_ChargeCurrentMode2
				SUBWF	ChargeCurrentH,w
				BNZ	BatteryChargeMode2_State01
				MOVLW	LOW	_ChargeCurrentMode2
				SUBWF	ChargeCurrentL,w
BatteryChargeMode2_State01:
				BNC	BatteryChargeMode2_State01e
; Charge current is more then expected
				RCALL	DecPWM_Level
				BRA	BatteryChargeMode2_State01f
BatteryChargeMode2_Repl:
#if 1
; $$$ remove after testing
			MOVLW	_BatteryChargeTimeout2
			CALL	CriticalError
#endif
				RCALL	SetReplaceBatteryState
				BRA	BatteryChargeMode2_StateRet
; charge current is less than expected
BatteryChargeMode2_State01e:
				RCALL	IncPWM_Level
BatteryChargeMode2_State01f:
; check timer
			RCALL	DecBatteryChargeTimer
			BZ	BatteryChargeMode2_Repl
				BRA	BatteryChargeMode2_StateRet
BatteryChargeMode2_Err:
				RCALL	PWM_LevelInit
; set timeout
				CALL	SetBatteryChargeErrorTimeout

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
				BNZ	ReplaceBatteryStateRet
; timeout
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
ReplaceBatteryStateRet:
				RETURN

;--------------------------------------------------------------------
BatteryChargedState:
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
				MOVLW	HIGH	_BatteryVoltageChargeRestart
				SUBWF	BatteryVoltageI,w
				BNZ	BatteryChargedState01
				MOVLW	LOW	_BatteryVoltageChargeRestart
				SUBWF	BatteryVoltageD,w
BatteryChargedState01:
				BNC	BatteryChargedState01a
; Battery voltage > _BatteryVoltageChargeRestart
				RCALL	PWM_LevelInit
			RCALL	DecBatteryChargeTimer
			BNZ	BatteryChargedState01b
; go to maintenance charge state in timeout
			CALL	UpdateBatteryTemperatureDelta
				RCALL	SetBatteryChargeTimerModeM

				MOVLW	_BATTERY_LED_ChargingLow
				MOVWF	BATTERY_LED_State
; change state
				MOVLW	_BatteryChargeModeM_State
				MOVWF	BatteryMainProcessState
				BRA	BatteryChargedStateRet
BatteryChargedState01b:
				BRA	BatteryChargedStateRet
; Battery voltage <= _BatteryVoltageChargeRestart
BatteryChargedState01a:
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState

;				BRA	BatteryChargedStateRet
BatteryChargedStateRet:
				RETURN
;--------------------------------------------------------------------
BatteryCharged:
				CALL	PWM_LevelInit
;
				MOVLW	_BATTERY_LED_Ready
				MOVWF	BATTERY_LED_State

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
SetBatteryChargeErrorTimeout:
; set timeout
				MOVLW	D'60'*D'1'	; about 1 min
				MOVWF	BatteryLoopCounter
				RETURN

;--------------------------------------------------------------------
BatteryChargeErrorState:
; check source voltage
				CALL	CheckInputVoltageValidity
				BNZ	BatteryChargeErrorState00s
; power loss
				GOTO	PowerLossEntryPoint
BatteryChargeErrorState00s:
				CALL	CheckInputVoltageRange
				BTFSS	STATUS,Z
				BRA	BatteryChargeErrorState02
; source voltage is out of specified range
				GOTO	InvalidPowerEntryPoint
BatteryChargeErrorState02:
				DECF	BatteryLoopCounter,f
				BNZ	BatteryChargeErrorStateRet
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
BatteryChargeErrorStateRet:
				RETURN
