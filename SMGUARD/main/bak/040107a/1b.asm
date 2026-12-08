;--------------------------------------------------------------------
BatteryChargeMode1A_State:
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
;				CALL	PWM_LevelInit
;				CALL	BatteryChargeErrorStateInit
;				MOVLW	_BatteryChargeErrorState
;				MOVWF	BatteryMainProcessState
;
				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
				GOTO	ChargeErrorEntryPoint
;				BRA	BatteryChargeMode1A_StateRet
; charge current is less than absolute maximum
BatteryChargeMode1A_State01be:
;========
; check battery voltage
_BatteryVoltageChargeMode1Fin	EQU	0x0415
				MOVLW	HIGH	_BatteryVoltageChargeMode1Fin
				SUBWF	BatteryVoltageI,w
				BNZ	BatteryChargeMode1A_State00
				MOVLW	LOW	_BatteryVoltageChargeMode1Fin
				SUBWF	BatteryVoltageD,w
BatteryChargeMode1A_State00:
				BNC	BatteryChargeMode1A_State00a
; Battery voltage > 4.15V
; High current charging finished - handover to constant voltage charging
				RCALL	DecPWM_Level
; 				CALL	PWM_LevelInit	; do not reset - just handover
; switch to small current charge
				MOVLW	_BatteryChargeModeT_State
				MOVWF	BatteryMainProcessState

				RCALL	SetBatteryChargeTimerModeT
; 
				MOVLW	_BATTERY_LED_ChargingLow
				MOVWF	BATTERY_LED_State
				BRA	BatteryChargeMode1A_StateRet
BatteryChargeMode1A_State00a:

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
				BRA	BatteryChargeMode1A_StateRet
; charge current is less than expected
BatteryChargeMode1A_State01e:
				RCALL	IncPWM_Level
; check allowed time
		RCALL	DecBatteryChargeTimer
		BZ	BatteryChargeMode1A_Timeout
#if 0
				BNZ	BatteryChargeMode1A_StateRet
; error
				RCALL	PWM_LevelInit
				RCALL	BatteryChargeErrorStateInit
				MOVLW	_BatteryChargeErrorState
				MOVWF	BatteryMainProcessState
#endif
				BRA	BatteryChargeMode1A_StateRet
BatteryChargeMode1A_Timeout:
				RCALL	SetReplaceBatteryState
				BRA	BatteryChargeMode1A_StateRet
BatteryChargeMode1A_StateRet:
				RETURN

