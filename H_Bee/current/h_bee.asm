; Date: 2011-0301                                                                   \
;--------- Project 'H_Bee - Bee heater' ---------
;--------------------------------------------------------------------
; Status:

#define CLOCK	D'4000000' ; internal oscillator
#define	PIC16F819	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
; external 8MHz resonator
;	__CONFIG _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLR_OFF & _LVP_OFF & _CCP1_RB3
; internal osc
	__CONFIG _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _INTRC_IO & _MCLR_OFF & _LVP_OFF & _CCP1_RB3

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
				CLRF	STATUS
				CALL	PowerOnInit
;				BSF	INTCON,GIE
				CLRF	LED_Flags
#if 1
; TEST

	MOVLW	0x0
	CALL	GetLED_Digit
	MOVWF	LED_Digit0
	MOVLW	0x1
	CALL	GetLED_Digit
	MOVWF	LED_Digit1
	MOVLW	0x2
	CALL	GetLED_Digit
	MOVWF	LED_Digit2
loop:
	clrwdt
	CALL	LED_Refresh
	GOTO	loop

#endif


				CALL	LED_RefreshInit
				CALL	MainProcessInit

;--------------------------------------------------------------------
MainLoop:
			CLRWDT
			CALL	MainProcess
			CALL	LED_Refresh
			GOTO	MainLoop

;--------------------------------------------------------------------
ProcessHeater:
				MOVLW	_NumberOfHeaterProcessStates
				SUBWF	HEATER_ProcessState,w			; W:=State-nn
				BTFSC	STATUS,C
				GOTO	HEATER_BranchError		; C=0 if (-)
				MOVF	HEATER_ProcessState,w
				MOVWF	ProcessHeaterOffset
				MOVLW	LOW HEATER_Branch_Table	;
				ADDWF	ProcessHeaterOffset,f		;
				MOVLW	HIGH HEATER_Branch_Table
				BTFSC	STATUS,C
				ADDLW	1
				MOVWF	PCLATH
				MOVF	ProcessHeaterOffset,w		
				MOVWF	PCL			; load computed offset in PCL
HEATER_Branch_Table:
_HEATER_InitState		EQU	($-HEATER_Branch_Table)
				GOTO	HEATER_InitState		; 0
_HEATER_ConnectAN0		EQU	($-HEATER_Branch_Table)
				GOTO	HEATER_ConnectAN0
_HEATER_StartAN0		EQU	($-HEATER_Branch_Table)
				GOTO	HEATER_StartAN0
_HEATER_GetAN0			EQU	($-HEATER_Branch_Table)
				GOTO	HEATER_GetAN0
_BATTERY_CalculateData		EQU	($-HEATER_Branch_Table)
				GOTO	HEATER_CalculateData
HEATER_BranchTable_End		EQU	$
_NumberOfHeaterProcessStates	EQU	(HEATER_BranchTable_End-HEATER_Branch_Table)
HEATER_BranchError:		
; System error
				MOVLW	_HEATER_BranchError	; error code
				GOTO	CriticalErrorReboot
;--------------------------------------------------------------------
ProcessBatteryInit:
				MOVLW	_HEATER_InitState
				MOVWF	HEATER_ProcessState

; initialize variables
				MOVLW	0x00	; D'256'
				MOVWF	ADC_SampleCounter

				CALL	ClearDataSum

				CALL	PWM_LevelInit
				RETURN
;--------------------------------------------------------------------
ClearDataSum:

				CLRF	SumT_ADC_G
				CLRF	SumT_ADC_H
				CLRF	SumT_ADC_L

				RETURN
;--------------------------------------------------------------------
HEATER_InitState:
; hardware PWM init and set to OFF
; set PWM period
				MOVLW	0x9F
				BSF	STATUS,RP0
				MOVWF	PR2 & 0x7F
				BCF	STATUS,RP0
; reset PWM pulse length
				MOVLW	0x00
				CALL	SetPWM_Pulse
; initialize
				CLRF	CCP1CON
; set PWM bit to output
				BSF	STATUS,RP0
				BCF	PORTB,_PWM	; TRISB
				BCF	STATUS,RP0
; initialize TMR2
				CLRF	TMR2
				MOVLW	(1<<TMR2ON)	;|(1<<T2CKPS0)	;|(1<<T2CKPS0)
				MOVWF	T2CON
; set PWM mode
				MOVLW	(1<<CCP1M3)|(1<<CCP1M2)
				MOVWF	CCP1CON
; change state
				MOVLW	_HEATER_ConnectAN0
				MOVWF	HEATER_ProcessState
; initialize subprocess
				CALL	ProcessBatteryMainInit
				RETURN
;--------------------------------------------------------------------
SetPWM_Pulse:
				MOVWF	CCPR1L
				RETURN
;--------------------------------------------------------------------
BATTERY_ConnectAN0:
; AN0 (CHS2=0,CHS1=0,CHS0=0), Fosc/32(ADCS2_of_ADCON1=0,ADCS1=1,ADCS0=0)
				MOVLW	(1<<ADCS1)|(1<<ADON)
				MOVWF	ADCON0
; ensure that AN0 is configured for input
				BSF	STATUS,RP0
				BSF	PORTA,_AN0	; TRISA
				BCF	STATUS,RP0
; set Right-justified ADC result
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG1)
				BSF	STATUS,RP0
				MOVWF	ADCON1 & 0x7F
				BCF	STATUS,RP0
; change state
				MOVLW	_BATTERY_StartAN0
				MOVWF	BATTERY_ProcessState
				RETURN
;--------------------------------------------------------------------
BATTERY_StartAN0:
				CALL	ADC_Start
; change state
				MOVLW	_BATTERY_GetAN0
				MOVWF	BATTERY_ProcessState
				RETURN
;--------------------------------------------------------------------
BATTERY_GetAN0:
			BTFSS	ADCON0,NOT_DONE
			GOTO	BATTERY_GetAN0_02
;
			GOTO	BATTERY_GetAN0_Ret
BATTERY_GetAN0_02:
; get result
			MOVF	ADRESH,w
			MOVWF	V_SourceADC_H
			BSF	STATUS,RP0
			MOVF	ADRESL & 0x7F,w
			BCF	STATUS,RP0
			MOVWF	V_SourceADC_L
; check result range
			MOVLW	HIGH	D'1023'+1
			SUBWF	V_SourceADC_H,w
			BTFSC	STATUS,C
			GOTO	ADC_ResultOutOfRange
; result is OK
; add current voltage values to the sum
; source voltage
			MOVF	V_SourceADC_L,w
			ADDWF	SumV_SourceADC_L,f

			MOVF	V_SourceADC_H,w
			BTFSC	STATUS,C
			INCFSZ	V_SourceADC_H,w
			ADDWF	SumV_SourceADC_H,f

			BTFSC	STATUS,C
			INCF	SumV_SourceADC_G,f
; change state
			MOVLW	_BATTERY_ConnectAN1
			MOVWF	BATTERY_ProcessState
;			GOTO	BATTERY_GetAN0_Ret
BATTERY_GetAN0_Ret:
				RETURN
;--------------------------------------------------------------------
ADC_ResultOutOfRange:
			MOVLW	_ADC_ResultOutOfRange
			GOTO	CriticalErrorReboot
;--------------------------------------------------------------------
BATTERY_ConnectAN1:
; AN1 (CHS2=0,CHS1=0,CHS0=1), Fosc/32(ADCS2_of_ADCON1=0,ADCS1=1,ADCS0=0)
				MOVLW	(1<<ADCS1)|(1<<ADON)|(1<<CHS0)
				MOVWF	ADCON0
; ensure that AN1 is configured for input
				BSF	STATUS,RP0
				BSF	PORTA,_AN1	; TRISA
				BCF	STATUS,RP0
; set Right-justified ADC result
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG1)
				BSF	STATUS,RP0
				MOVWF	ADCON1 & 0x7F
				BCF	STATUS,RP0
; change state
				MOVLW	_BATTERY_StartAN1
				MOVWF	BATTERY_ProcessState
				RETURN
;--------------------------------------------------------------------
BATTERY_StartAN1:
				CALL	ADC_Start
; change state
				MOVLW	_BATTERY_GetAN1
				MOVWF	BATTERY_ProcessState
				RETURN
;--------------------------------------------------------------------
BATTERY_GetAN1:
			BTFSS	ADCON0,NOT_DONE
			GOTO	BATTERY_GetAN1_02
;
			GOTO	BATTERY_GetAN1_Ret
BATTERY_GetAN1_02:
; get result
			MOVF	ADRESH,w
			MOVWF	V_Batt_In_ADC_H
			BSF	STATUS,RP0
			MOVF	ADRESL & 0x7F,w
			BCF	STATUS,RP0
			MOVWF	V_Batt_In_ADC_L
; check result range
			MOVLW	HIGH	D'1023'+1
			SUBWF	V_Batt_In_ADC_H,w
			BTFSC	STATUS,C
			GOTO	ADC_ResultOutOfRange
; result is OK
; add current voltage values to the sum
; source voltage
			MOVF	V_Batt_In_ADC_L,w
			ADDWF	SumV_Batt_In_ADC_L,f

			MOVF	V_Batt_In_ADC_H,w
			BTFSC	STATUS,C
			INCFSZ	V_Batt_In_ADC_H,w
			ADDWF	SumV_Batt_In_ADC_H,f

			BTFSC	STATUS,C
			INCF	SumV_Batt_In_ADC_G,f
; change state
			MOVLW	_BATTERY_ConnectAN2
			MOVWF	BATTERY_ProcessState
;			GOTO	BATTERY_GetAN1_Ret
BATTERY_GetAN1_Ret:
				RETURN
;--------------------------------------------------------------------
BATTERY_ConnectAN2:
; AN2 (CHS2=0,CHS1=1,CHS0=0), Fosc/32(ADCS2_of_ADCON1=0,ADCS1=1,ADCS0=0)
				MOVLW	(1<<ADCS1)|(1<<ADON)|(1<<CHS1)
				MOVWF	ADCON0
; ensure that AN2 is configured for input
				BSF	STATUS,RP0
				BSF	PORTA,_AN2	; TRISA
				BCF	STATUS,RP0
; set Right-justified ADC result
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG1)
				BSF	STATUS,RP0
				MOVWF	ADCON1 & 0x7F
				BCF	STATUS,RP0
; change state
				MOVLW	_BATTERY_StartAN2
				MOVWF	BATTERY_ProcessState
				RETURN
;--------------------------------------------------------------------
BATTERY_StartAN2:
				CALL	ADC_Start
; change state
				MOVLW	_BATTERY_GetAN2
				MOVWF	BATTERY_ProcessState
				RETURN
;--------------------------------------------------------------------
BATTERY_GetAN2:
			BTFSS	ADCON0,NOT_DONE
			GOTO	BATTERY_GetAN2_02
;
			GOTO	BATTERY_GetAN2_Ret
BATTERY_GetAN2_02:
; get result
			MOVF	ADRESH,w
			MOVWF	V_Batt_ADC_H
			BSF	STATUS,RP0
			MOVF	ADRESL & 0x7F,w
			BCF	STATUS,RP0
			MOVWF	V_Batt_ADC_L
; check result range
			MOVLW	HIGH	D'1023'+1
			SUBWF	V_Batt_ADC_H,w
			BTFSC	STATUS,C
			GOTO	ADC_ResultOutOfRange
; result is OK
; add current voltage values to the sum
; source voltage
			MOVF	V_Batt_ADC_L,w
			ADDWF	SumV_Batt_ADC_L,f

			MOVF	V_Batt_ADC_H,w
			BTFSC	STATUS,C
			INCFSZ	V_Batt_ADC_H,w
			ADDWF	SumV_Batt_ADC_H,f

			BTFSC	STATUS,C
			INCF	SumV_Batt_ADC_G,f
; change state
			MOVLW	_BATTERY_ConnectAN4	;_BATTERY_ConnectAN4 / _BATTERY_ConnectAN2_NC
			MOVWF	BATTERY_ProcessState
;			GOTO	BATTERY_GetAN2_Ret
BATTERY_GetAN2_Ret:
				RETURN
#if 0
;--------------------------------------------------------------------
BATTERY_ConnectAN2_NC:
; keep current PWM level
				MOVF	CCPR1L,w
				MOVWF	KeepPWM_Level
; Disable PWM temporarily
				CALL	PWM_Stop	; clear CCPR1L
; AN2 (CHS2=0,CHS1=1,CHS0=0), Fosc/32(ADCS2_of_ADCON1=0,ADCS1=1,ADCS0=0)
				MOVLW	(1<<ADCS1)|(1<<ADON)|(1<<CHS1)
				MOVWF	ADCON0
; ensure that AN2 is configured for input
				BSF	STATUS,RP0
				BSF	PORTA,_AN2	; TRISA
				BCF	STATUS,RP0
; set Right-justified ADC result
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG1)
				BSF	STATUS,RP0
				MOVWF	ADCON1 & 0x7F
				BCF	STATUS,RP0
; 
				MOVLW	D'5'
				MOVWF	WaitCounter
; change state
				MOVLW	_BATTERY_StartAN2_NC
				MOVWF	BATTERY_ProcessState
				RETURN
;--------------------------------------------------------------------
BATTERY_StartAN2_NC:
; wait some delay to allow voltage to stabilize
				DECFSZ	WaitCounter,f
				GOTO	BATTERY_StartAN2_NC_Ret
				CALL	ADC_Start
; change state
				MOVLW	_BATTERY_GetAN2_NC
				MOVWF	BATTERY_ProcessState
BATTERY_StartAN2_NC_Ret:
				RETURN
;--------------------------------------------------------------------
BATTERY_GetAN2_NC:
			BTFSS	ADCON0,NOT_DONE
			GOTO	BATTERY_GetAN2_NC_02
;
			GOTO	BATTERY_GetAN2_NC_Ret
BATTERY_GetAN2_NC_02:
; get result
			MOVF	ADRESH,w
			MOVWF	V_Batt_NC_ADC_H
			BSF	STATUS,RP0
			MOVF	ADRESL & 0x7F,w
			BCF	STATUS,RP0
			MOVWF	V_Batt_NC_ADC_L
; check result range
			MOVLW	HIGH	D'1023'+1
			SUBWF	V_Batt_NC_ADC_H,w
			BTFSC	STATUS,C
			GOTO	ADC_ResultOutOfRange
; result is OK
; restore PWM value
				MOVF	KeepPWM_Level,w
				MOVWF	CCPR1L
; change state
			MOVLW	_BATTERY_ConnectAN4
			MOVWF	BATTERY_ProcessState
;			GOTO	BATTERY_GetAN2_NC_Ret
BATTERY_GetAN2_NC_Ret:
				RETURN
#endif
;--------------------------------------------------------------------
BATTERY_ConnectAN4:
; AN4 (CHS2=1,CHS1=0,CHS0=0), Fosc/32(ADCS2_of_ADCON1=0,ADCS1=1,ADCS0=0)
				MOVLW	(1<<ADCS1)|(1<<ADON)|(1<<CHS2)
				MOVWF	ADCON0
; ensure that AN4 is configured for input
				BSF	STATUS,RP0
				BSF	PORTA,_AN4	; TRISA
				BCF	STATUS,RP0
; set Right-justified ADC result
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG1)
				BSF	STATUS,RP0
				MOVWF	ADCON1 & 0x7F
				BCF	STATUS,RP0
; change state
				MOVLW	_BATTERY_StartAN4
				MOVWF	BATTERY_ProcessState
				RETURN
;--------------------------------------------------------------------
BATTERY_StartAN4:
				CALL	ADC_Start
; change state
				MOVLW	_BATTERY_GetAN4
				MOVWF	BATTERY_ProcessState
				RETURN
;--------------------------------------------------------------------
BATTERY_GetAN4:
			BTFSS	ADCON0,NOT_DONE
			GOTO	BATTERY_GetAN4_02
;
			GOTO	BATTERY_GetAN4_Ret
BATTERY_GetAN4_02:
; get result
			MOVF	ADRESH,w
			MOVWF	T_Batt_ADC_H
			BSF	STATUS,RP0
			MOVF	ADRESL & 0x7F,w
			BCF	STATUS,RP0
			MOVWF	T_Batt_ADC_L
; check result range
			MOVLW	HIGH	D'1023'+1
			SUBWF	T_Batt_ADC_H,w
			BTFSC	STATUS,C
			GOTO	ADC_ResultOutOfRange
; result is OK
; add current voltage values to the sum
; battery temperature
			MOVF	T_Batt_ADC_L,w
			ADDWF	SumT_Batt_ADC_L,f

			MOVF	T_Batt_ADC_H,w
			BTFSC	STATUS,C
			INCFSZ	T_Batt_ADC_H,w
			ADDWF	SumT_Batt_ADC_H,f

			BTFSC	STATUS,C
			INCF	SumT_Batt_ADC_G,f
; change state
			MOVLW	_BATTERY_CalculateData
			MOVWF	BATTERY_ProcessState
;			GOTO	BATTERY_GetAN4_Ret
BATTERY_GetAN4_Ret:
				RETURN
;--------------------------------------------------------------------
#if DEBUG
_BatteryLED_Unit100ms	EQU	0x00001
#else
_BatteryLED_Unit100ms	EQU	0x0100
#endif
; align to the nearest xnn00 address
;			ORG	(($>>8)+1)*D'256'
BATTERY_LED_ON_Table:
; 0 = _BATTERY_LED_Off
			RETLW	0x01
			RETLW	0x00
			RETLW	0x00
; 1 = _BATTERY_LED_Ready
			RETLW	LOW	(D'01'*_BatteryLED_Unit100ms)
			RETLW	HIGH	(D'01'*_BatteryLED_Unit100ms)
			RETLW	0x00
; 2 = _BATTERY_LED_Overcharged
			RETLW	LOW	(D'04'*_BatteryLED_Unit100ms)
			RETLW	HIGH	(D'04'*_BatteryLED_Unit100ms)
			RETLW	0x00
; 3 = _BATTERY_LED_Overdischarged
			RETLW	LOW	(D'01'*_BatteryLED_Unit100ms)
			RETLW	HIGH	(D'01'*_BatteryLED_Unit100ms)
			RETLW	0x00
; 4 = _BATTERY_LED_ChargingHigh
			RETLW	LOW	(D'29'*_BatteryLED_Unit100ms)
			RETLW	HIGH	(D'29'*_BatteryLED_Unit100ms)
			RETLW	0x00
; 5 = _BATTERY_LED_ChargingLow
			RETLW	LOW	(D'1'*_BatteryLED_Unit100ms)
			RETLW	HIGH	(D'1'*_BatteryLED_Unit100ms)
			RETLW	0x00
; 6 = ATTERY_LED_ChargeError
			RETLW	LOW	(D'1'*_BatteryLED_Unit100ms)
			RETLW	HIGH	(D'1'*_BatteryLED_Unit100ms)
			RETLW	0x00
; 7 = _BATTERY_LED_BadSourceVoltage
			RETLW	LOW	(D'1'*_BatteryLED_Unit100ms)
			RETLW	HIGH	(D'1'*_BatteryLED_Unit100ms)
			RETLW	0x00

;--------------------------------------------------------------------
BATTERY_LED_OFF_Table:
; 0
			RETLW	0xFF
			RETLW	0xFF
			RETLW	0xFF
; 1
			RETLW	LOW	(D'29'*_BatteryLED_Unit100ms)
			RETLW	HIGH	(D'29'*_BatteryLED_Unit100ms)
			RETLW	0x00
; 2
			RETLW	LOW	(D'01'*_BatteryLED_Unit100ms)
			RETLW	HIGH	(D'01'*_BatteryLED_Unit100ms)
			RETLW	0x00
; 3
			RETLW	LOW	(D'04'*_BatteryLED_Unit100ms)
			RETLW	HIGH	(D'04'*_BatteryLED_Unit100ms)
			RETLW	0x00
; 4
			RETLW	LOW	(D'01'*_BatteryLED_Unit100ms)
			RETLW	HIGH	(D'01'*_BatteryLED_Unit100ms)
			RETLW	0x00
; 5
			RETLW	LOW	(D'29'*_BatteryLED_Unit100ms)
			RETLW	HIGH	(D'29'*_BatteryLED_Unit100ms)
			RETLW	0x00
; 6
			RETLW	LOW	(D'03'*_BatteryLED_Unit100ms)
			RETLW	HIGH	(D'03'*_BatteryLED_Unit100ms)
			RETLW	0x00
; 7
			RETLW	LOW	(D'1'*_BatteryLED_Unit100ms)
			RETLW	HIGH	(D'1'*_BatteryLED_Unit100ms)
			RETLW	0x00

;--------------------------------------------------------------------
BATTERY_CalculateData:
			DECF	ADC_SampleCounter,f
			BTFSS	STATUS,Z
			GOTO	BATTERY_CalculateDataNext
; measures completed
; calculate source voltage
			MOVF	SumV_SourceADC_G,w
			MOVWF	ADC_DataH
			MOVF	SumV_SourceADC_H,w
			MOVWF	ADC_DataL
			CALL	SourceVoltage16_Math
			MOVF	ADC_DataH,w
			MOVWF	SourceVoltageI
			MOVF	ADC_DataL,w
			MOVWF	SourceVoltageD
; calculate battery input voltage
			MOVF	SumV_Batt_In_ADC_G,w
			MOVWF	ADC_DataH
			MOVF	SumV_Batt_In_ADC_H,w
			MOVWF	ADC_DataL
			CALL	SourceVoltage05_Math
			MOVF	ADC_DataH,w
			MOVWF	BatteryInVoltageI
			MOVF	ADC_DataL,w
			MOVWF	BatteryInVoltageD
; calculate battery voltage
			MOVF	SumV_Batt_ADC_G,w
			MOVWF	ADC_DataH
			MOVF	SumV_Batt_ADC_H,w
			MOVWF	ADC_DataL
			CALL	SourceVoltage05_Math
			MOVF	ADC_DataH,w
			MOVWF	BatteryVoltageI
			MOVF	ADC_DataL,w
			MOVWF	BatteryVoltageD
#if 0
; calculate battery voltage (no power connecterd)
			MOVF	V_Batt_NC_ADC_H,w
			MOVWF	ADC_DataH
			MOVF	V_Batt_NC_ADC_L,w
			MOVWF	ADC_DataL
			CALL	SourceVoltage05_Math
			MOVF	ADC_DataH,w
			MOVWF	BatteryVoltageI_NC
			MOVF	ADC_DataL,w
			MOVWF	BatteryVoltageD_NC
#endif
; Calculate Battery Temperature
; keep result in ADC_DataH, ADC_DataL
			MOVF	SumT_Batt_ADC_G,w
			MOVWF	ADC_DataH
			MOVF	SumT_Batt_ADC_H,w
			MOVWF	ADC_DataL
; assume that the power voltage of temperature sensor is 5V
; check ADC range validity
_ADC_BatteryTempMin		EQU	D'560'-1	; for 60 degrees C ;D'381'-1
				MOVLW	HIGH	_ADC_BatteryTempMin
				SUBWF	ADC_DataH,w
				BTFSS	STATUS,Z
				GOTO	BATTERY_CalculateDataC01
				MOVLW	LOW	_ADC_BatteryTempMin
				SUBWF	ADC_DataL,w
BATTERY_CalculateDataC01:
				BTFSS	STATUS,C
				GOTO	BATTERY_CalculateDataC_Err
;  ADC (BatteryTemperature) > _ADC_BatteryTempMin
_ADC_BatteryTempMax		EQU	D'770'	; for 0 degrees C
				MOVLW	HIGH	_ADC_BatteryTempMax
				SUBWF	ADC_DataH,w
				BTFSS	STATUS,Z
				GOTO	BATTERY_CalculateDataC01A
				MOVLW	LOW	_ADC_BatteryTempMax
				SUBWF	ADC_DataL,w
BATTERY_CalculateDataC01A:
				BTFSC	STATUS,C
				GOTO	BATTERY_CalculateDataC_Err
;  ADC (BatteryTemperature) <= _ADC_BatteryTempMax

; ADC-=_ADC_BatteryTempMin
				MOVLW	HIGH	_ADC_BatteryTempMin
				SUBWF	ADC_DataH,f
				MOVLW	LOW	_ADC_BatteryTempMin
				SUBWF	ADC_DataL,f
				BTFSS	STATUS,C
				DECF	ADC_DataH,f
; continue
				GOTO	BATTERY_CalculateDataC03
BATTERY_CalculateDataC_Err:
; ADC (BatteryTemperature) <= _ADC_BatteryTempMin
; set ADC to 0x0000
				MOVLW	0x00
				MOVWF	ADC_DataH
				MOVWF	ADC_DataL
;				BRA	BATTERY_CalculateDataC03
BATTERY_CalculateDataC03:

; get result from table
			MOVLW	HIGH	ADC_BattTempBCD_DataTable
			ADDWF	ADC_DataH,w
			MOVWF	PCLATH
			MOVLW	LOW	ADC_BattTempBCD_DataTable
			ADDWF	ADC_DataL,w
			MOVWF	temp
			BTFSC	STATUS,C
			INCF	PCLATH,f
			MOVF	temp,w
			CALL	WtoPCL
			MOVWF	BatteryTemperatureI

; convert BatteryInVoltageI, BatteryInVoltageD to binary (BatteryInVoltageBinH, BatteryInVoltageBinL)
		MOVF	BatteryInVoltageI,w
		MOVWF	BCD_H
		MOVF	BatteryInVoltageD,w
		MOVWF	BCD_L
		CALL	BCD2BIN
		MOVF	BinH,w
		MOVWF	BatteryInVoltageBinH
		MOVF	BinL,w
		MOVWF	BatteryInVoltageBinL
; convert BatteryVoltageI, BatteryVoltageD to binary (BatteryVoltageBinH, BatteryVoltageBinL)
		MOVF	BatteryVoltageI,w
		MOVWF	BCD_H
		MOVF	BatteryVoltageD,w
		MOVWF	BCD_L
		CALL	BCD2BIN
		MOVF	BinH,w
		MOVWF	BatteryVoltageBinH
		MOVF	BinL,w
		MOVWF	BatteryVoltageBinL
; Calculate charge current = (BatteryInVoltageBin-BatteryVoltageBin)/(0.5) (*10mA)
; A=B-C			
		MOVF	BatteryVoltageBinH,w		;  Process the High Byte First
		SUBWF	BatteryInVoltageBinH,w		;
		MOVWF	ChargeCurrentH		;  Store the Result
		MOVF	BatteryVoltageBinL,w	;  Process the Low Byte
		SUBWF	BatteryInVoltageBinL,w	;
		MOVWF	ChargeCurrentL
		BTFSS	STATUS,C		;  If "subwf"
		DECF	ChargeCurrentH,f	; 
; *2
			BCF	STATUS,C
			RLF	ChargeCurrentL,f
			RLF	ChargeCurrentH,f
; if charge current<0 then set it to zero
			BTFSS	ChargeCurrentH,7
			GOTO	ValidChargeCurrentResult
			CLRF	ChargeCurrentL
			CLRF	ChargeCurrentH
ValidChargeCurrentResult:

#if 1
; print results for testing
; display source voltage
			MOVF	V_SourceADC_H,w
			CALL	T_DisplayHexValue
			MOVF	V_SourceADC_L,w
			CALL	T_DisplayHexValue
			CALL	T_PrintDash
			MOVF	SourceVoltageI,w
			CALL	T_DisplayHexValue
			MOVF	SourceVoltageD,w
			CALL	T_DisplayHexValue

			CALL	T_PrintSpace
; display current PWM value
			MOVF	CCPR1L,w
			CALL	T_DisplayHexValue

			CALL	T_PrintSpace
; display battery input voltage (before the resistor)
			MOVF	SumV_Batt_In_ADC_G,w
			CALL	T_DisplayHexValue
			MOVF	SumV_Batt_In_ADC_H,w
			CALL	T_DisplayHexValue
			CALL	T_PrintDash
			MOVF	BatteryInVoltageI,w
			CALL	T_DisplayHexValue
			MOVF	BatteryInVoltageD,w
			CALL	T_DisplayHexValue

			CALL	T_PrintSpace
; display battery voltage
			MOVF	SumV_Batt_ADC_G,w
			CALL	T_DisplayHexValue
			MOVF	SumV_Batt_ADC_H,w
			CALL	T_DisplayHexValue
			CALL	T_PrintDash
			MOVF	BatteryVoltageI,w
			CALL	T_DisplayHexValue
			MOVF	BatteryVoltageD,w
			CALL	T_DisplayHexValue

; display charge current
			CALL	T_PrintSpace
			MOVLW	'c'
			CALL	T_SendCharM
			MOVF	ChargeCurrentH,w
			CALL	T_DisplayHexValue
			MOVF	ChargeCurrentL,w
			CALL	T_DisplayHexValue
#if 0
; display battery voltage (no power connected)
			CALL	T_PrintSpace
			MOVLW	'v'
			CALL	T_SendCharM
			MOVF	BatteryVoltageI_NC,w
			CALL	T_DisplayHexValue
			MOVF	BatteryVoltageD_NC,w
			CALL	T_DisplayHexValue
#endif
; display battery temperature
			CALL	T_PrintSpace
			MOVF	SumT_Batt_ADC_G,w
			CALL	T_DisplayHexValue
			MOVF	SumT_Batt_ADC_H,w
			CALL	T_DisplayHexValue

			CALL	T_PrintDash
			MOVF	BatteryTemperatureI,w
; KTY81-220 - for positive figures
			ADDLW	-D'55'
#if 1
; BCD
		MOVWF	BinL
		CLRF	BinH
		CALL	Bin2BCD
		MOVLW	0x0F
		ANDWF	bcd2,w
		BTFSC	STATUS,Z
		GOTO	BS_01
		ADDLW	'0'
		CALL	T_SendCharM
BS_01:
		MOVF	bcd3,w
#endif
			CALL	T_DisplayHexValue

			CALL	T_DisplayCRLF
#endif

; Subprocess (Battery control - specific to battery chemistry)
			CALL	ProcessBatteryMain

; init variables
			MOVLW	0x00	; D'256'
			MOVWF	ADC_SampleCounter

			CALL	ClearDataSum
BATTERY_CalculateDataNext:
; change state
			MOVLW	_BATTERY_ConnectAN0
			MOVWF	BATTERY_ProcessState
;			GOTO	BATTERY_GetAN0_Ret
				RETURN

;--------------------------------------------------------------------
MainProcess:
                                MOVLW   _NumberOfMainProcessStates
                                SUBWF   MainProcessState,w                      ; W:=State-nn
                                BTFSC   STATUS,C
                                GOTO    MainProcError           ; C=0 if (-)
                                MOVF    MainProcessState,w
                                MOVWF   Offset

                                MOVLW   LOW MainProcessTable            ;
                                ADDWF   Offset,f                ; Offset is [00..10h]
                                MOVLW   HIGH MainProcessTable
                                BTFSC   STATUS,C
                                ADDLW   1
                                MOVWF   PCLATH
                                MOVF    Offset,w                
                                MOVWF   PCL                     ; load computed offset in PCL
MainProcessTable:
_MainInitState                  EQU     ($-MainProcessTable)    ; 0x00
                                GOTO    MainInitState           ; 0
_MainPowerupDelayState          EQU     ($-MainProcessTable)    ; 
                                GOTO    MainPowerupDelayState
_MainGetTemperatureState        EQU     ($-MainProcessTable)    ; 
                                GOTO    MainGetTemperatureState
_MainShowTemperatureState       EQU     ($-MainProcessTable)    ; 
                                GOTO    MainShowTemperatureState
MainProcessTableEnd             EQU     $
_NumberOfMainProcessStates      EQU     MainProcessTableEnd-MainProcessTable
MainProcError:          
; System error
                                MOVLW   _MainProcError  ; error code
                                GOTO    CriticalError

;--------------------------------------------------------------------
MainProcessInit:
                                MOVLW   _MainInitState
                                GOTO    SetMainProcessState
;--------------------------------------------------------------------
SetMainProcessState:
                                MOVWF   MainProcessState
                                RETURN

;--------------------------------------------------------------------
MainInitState:
                                CALL    ClearElapsedTime
                                CALL    SetPowerupTimeout
                                CALL    SetScreenToDash
; change state
                                MOVLW   _MainPowerupDelayState
                                CALL    SetMainProcessState
                                RETURN

;--------------------------------------------------------------------
MainPowerupDelayState:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainPowerupDelayStateRet

				CALL	ClearElapsedTime
				CALL	SetWaitTemperatureTimeout

				MOVLW	_MainGetTemperatureState
				CALL	SetMainProcessState
MainPowerupDelayStateRet:
				RETURN
;--------------------------------------------------------------------
MainGetTemperatureState:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainGetTemperatureState01
MainGetTemperatureStateExit:
				CALL	ClearElapsedTime
				CALL	SetShowTemperatureTimeout
				MOVLW	_MainShowTemperatureState
				CALL	SetMainProcessState
				GOTO	MainGetTemperatureStateRet
MainGetTemperatureState01:

				GOTO	MainGetTemperatureStateRet
MainGetTemperatureStateRet:
				RETURN
GetTemperature02fin:
			GOTO	MainGetTemperatureStateExit
GetEnvTemperature02a:
			MOVLW	0x00
			CALL	DisplayHexValue
			GOTO	MainGetTemperatureStateExit
			
;--------------------------------------------------------------------
MainShowTemperatureState:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainGetTemperatureStateRet
;	MOVLW	0x03
;	CALL	GetLED_Digit
;	MOVWF	LED_Digit0

				CALL	ClearElapsedTime
				CALL	SetWaitTemperatureTimeout
				MOVLW	_MainGetTemperatureState
				CALL	SetMainProcessState
MainShowTemperatureStateRet:
				RETURN

;--------------------------------------------------------------------
IntHandle:
		CLRF	INTCON
		RETFIE
#if 0

; keep W
			MOVWF	W_Temp
			SWAPF 	STATUS,W
			BCF 	STATUS,RP0
; keep STATUS reg
			MOVWF 	STATUS_TEMP
; ISR is here
; check if have TMR1 overflow interrupt enabled
			BSF	STATUS,RP0
			BSF	STATUS,Z
                        BTFSC   PIE1,TMR1IE
			BCF	STATUS,Z
			BCF	STATUS,RP0

                        BTFSC   STATUS,Z	;PIE1,TMR1IE==1
                        GOTO    IntHandle01
; check if have TMR1 overflow interrupt
                        BTFSS   PIR1,TMR1IF
                        GOTO    IntHandle01
; TMR0 overflow
; disable TMR1 and clear event
                BCF     PIR1,TMR1IF
                CALL   DS1820_ProcessHandler
IntHandle01:

; restore STATUS
			SWAPF STATUS_TEMP,W
			MOVWF	STATUS
; restore W
			SWAPF	W_Temp,f
			SWAPF	W_Temp,w
			RETFIE
#endif

;--------------------------------------------------------------------
SetPWM_Pulse:
				MOVWF	CCPR1L
				RETURN

;--------------------------------------------------------------------
HeaterInitState:
; hardware PWM init and set to OFF
; set PWM period
				MOVLW	0x9F
				BSF	STATUS,RP0
				MOVWF	PR2 & 0x7F
				BCF	STATUS,RP0
; reset PWM pulse length
				MOVLW	0x00
				CALL	SetPWM_Pulse
; initialize
				CLRF	CCP1CON
; set PWM bit to output
				BSF	STATUS,RP0
				BCF	PORTB,_PWM	; TRISB
				BCF	STATUS,RP0
; initialize TMR2
				CLRF	TMR2
				MOVLW	(1<<TMR2ON)	;|(1<<T2CKPS0)	;|(1<<T2CKPS0)
				MOVWF	T2CON
; set PWM mode
				MOVLW	(1<<CCP1M3)|(1<<CCP1M2)
				MOVWF	CCP1CON
; change state
;;				MOVLW	_HEATER_ConnectAN0
				MOVWF	HEATER_ProcessState
; initialize subprocess
;;				CALL	ProcessBatteryMainInit
				RETURN

;--------------------------------------------------------------------
#include	"led7seg.asm"
#include	"refresh.asm"
;#include	"delays.asm"
#include	"buttons.asm"
#include	"timeout.asm"

;--------------------------------------------------------------------
DisplayNA:
			RETURN

;--------------------------------------------------------------------
DisplayHexValue:
				MOVWF	HexValue
				CALL	GetSym_H
				MOVWF	LED_Digit2
				SWAPF	HexValue,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit1
				MOVF	HexValue,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit0
				RETURN

;--------------------------------------------------------------------
DisableInterrupts:
			BCF	INTCON,GIE
			BTFSC	INTCON,GIE
			GOTO	DisableInterrupts
			RETURN

#if 0
;--------------------------------------------------------------------
; also adds result text to display on terminal (if needed)
; in: DSSIGN, DSMAG
; in: FSR-string address
; out: [FSR] - zero-terminated string
;  or 'NA' if error
ConvertTemperatureToText:
; verify tempareture data range
			MOVLW	0xFF
			SUBWF	DSSIGN,w
			BTFSS	STATUS,Z
			GOTO	ConvertTemperatureToTextVP
; '-' sign
; verify [0x92..0xFF]
			MOVLW	0x92
			SUBWF	DSMAG,w
			BTFSS	STATUS,C
			GOTO	ConvertTemperatureToTextError
; valid '-' range
			MOVLW	'-'
			MOVWF	INDF
			INCF	FSR,f
; get result from table
			MOVLW	HIGH	DS1820_TableMinus
			MOVWF	DataSetAddrH
			MOVLW	LOW	DS1820_TableMinus
			MOVWF	DataSetAddrL

			GOTO	ConvertTemperatureNxt
ConvertTemperatureToTextVP:
; verify valid '+' range [0x00..0xFA]
			MOVLW	0xFA+1
			SUBWF	DSMAG,w
			BTFSC	STATUS,C
			GOTO	ConvertTemperatureToTextError
; valid '+' range
			MOVLW	'+'
			MOVWF	INDF
			INCF	FSR,f
; get result from table
			MOVLW	HIGH	DS1820_TablePlus
			MOVWF	DataSetAddrH
			MOVLW	LOW	DS1820_TablePlus
			MOVWF	DataSetAddrL
ConvertTemperatureNxt:
; *2 (element size)
			MOVF	DSMAG,w
			ADDWF	DataSetAddrL,f
			BTFSC	STATUS,C
			INCF	DataSetAddrH,f

			MOVF	DSMAG,w
			ADDWF	DataSetAddrL,f
			BTFSC	STATUS,C
			INCF	DataSetAddrH,f

			MOVLW	0x00	; offset
			CALL	GetDataByte
			MOVF	Offset,w
			MOVWF	EnvTemperatureI
			
			MOVLW	0x01	; offset
			CALL	GetDataByte
			MOVF	Offset,w
			MOVWF	EnvTemperatureD

; we have valid result

; show temperature (exclude leading zeroes)
			BCF	Flag,_FirstEntry
			SWAPF	EnvTemperatureI,w
			ANDLW	0x0F
			BTFSS	STATUS,Z
			BSF	Flag,_FirstEntry	; not "0"
			
			BTFSS	Flag,_FirstEntry
			GOTO	ConvertTemperatureToTextVP1	; "0"
			CALL	ConvertHexToChar
			MOVWF	INDF
			INCF	FSR,f
ConvertTemperatureToTextVP1:
			MOVF	EnvTemperatureI,w
			ANDLW	0x0F
			BTFSS	STATUS,Z
			GOTO	ConvertTemperatureToTextVP1a
; "00"
			BTFSS	Flag,_FirstEntry
			GOTO	ConvertTemperatureToTextVP2
ConvertTemperatureToTextVP1a:
			CALL	ConvertHexToChar
			MOVWF	INDF
			INCF	FSR,f
ConvertTemperatureToTextVP2:
			SWAPF	EnvTemperatureD,w
			ANDLW	0x0F
			CALL	ConvertHexToChar
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	'.'
			MOVWF	INDF
			INCF	FSR,f
			MOVF	EnvTemperatureD,w
			ANDLW	0x0F
			CALL	ConvertHexToChar
			MOVWF	INDF
			INCF	FSR,f
			GOTO	ConvertTemperatureToTextTZ
ConvertTemperatureToTextError:
			MOVLW	'N'
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	'A'
			MOVWF	INDF
			INCF	FSR,f
ConvertTemperatureToTextTZ:
			MOVLW	0x00
			MOVWF	INDF
			INCF	FSR,f
			GOTO	ConvertTemperatureToTextRet
ConvertTemperatureToTextRet:
ConvertTemperatureToTextSk:
			RETURN

;--------------------------------------------------------------------
; in: w=0x00..0x0F (valid range)
; out:	w='0'..'9','A'..'F'
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertHexToChar:
			MOVWF	temp
			SUBLW	0x0F
			BTFSS	STATUS,C
			GOTO	ConvertHexToCharErr

			MOVF	temp,w
			SUBLW	0x09
			BTFSS	STATUS,C
			GOTO	ConvertHexToChar1
			MOVLW	'0'
ConvertHexToChar0:
			ADDWF	temp,w
ConvertHexToCharRet:
			BCF	STATUS,Z
			RETURN
ConvertHexToChar1:
			MOVLW	'A'-0x0A
			GOTO	ConvertHexToChar0			
ConvertHexToCharErr:
			MOVF	temp,w
			BSF	STATUS,Z
			RETURN
#endif
#if 0
;--------------------------------------------------------------------
; displays massage on the terminal
; in: [FSR] - zero-terminated message
T_DisplayMessageFSR:

T_DisplayMessageFSR_01:
				MOVF	INDF,w
				BTFSC	STATUS,Z
				GOTO	T_DisplayMessageFSR_Ret
				CALL	T_SendChar
				INCF	FSR,f
				GOTO	T_DisplayMessageFSR_01
T_DisplayMessageFSR_Ret:
				RETURN
#endif

;--------------------------------------------------------------------
UpdatePortA:
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
			CLRF	INTCON
; 
; clock adjust
			BSF	STATUS,RP0	; bank 1
			MOVLW	0x00
			MOVWF	OSCTUNE	& 0x7F
#if CLOCK==D'8000000'
			MOVLW	(1<<IRCF2)|(1<<IRCF1)|(1<<IRCF0)	; 8MHz
#else
#if CLOCK==D'4000000'
			MOVLW	(1<<IRCF2)|(1<<IRCF1)	; 4MHz
;			MOVLW	(1<<IRCF2)|(1<<IRCF0)	; 2MHz
#else
	ERROR	"Not supported clock"
#endif
#endif
			MOVWF	OSCCON	& 0x7F
			BCF	STATUS,RP0	; bank 0
#if PIC16F819
; Set PORTA to proper operations
			BSF	STATUS,RP0
;			MOVLW	(1<<ADFM)|(1<<PCFG2)|(1<<PCFG1)
			MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG0)
			MOVWF	ADCON1	& 0x7F
			BCF	STATUS,RP0
#endif
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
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
			RETURN

;--------------------------------------------------------------------
UpdateLatch:
; initial state
                                MOVWF   temp
                                BCF     RAMportB,_LED_SH

                                MOVF    RAMportB,w
                                MOVWF   PORTB

                                BCF     RAMportB,_LED_ST
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; 7
                                BCF     RAMportB,_LED_DS
                                BTFSC   temp,7
                                BSF     RAMportB,_LED_DS
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; latch bit 7
                                BSF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
                                BCF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; 6
                                BCF     RAMportB,_LED_DS
                                BTFSC   temp,6
                                BSF     RAMportB,_LED_DS
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; latch bit 6
                                BSF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
                                BCF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; 5
                                BCF     RAMportB,_LED_DS
                                BTFSC   temp,5
                                BSF     RAMportB,_LED_DS
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; latch bit 5
                                BSF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
                                BCF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; 4
                                BCF     RAMportB,_LED_DS
                                BTFSC   temp,4
                                BSF     RAMportB,_LED_DS
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; latch bit 4                   
                                BSF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
                                BCF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; 3
                                BCF     RAMportB,_LED_DS
                                BTFSC   temp,3
                                BSF     RAMportB,_LED_DS
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; latch bit 3
                                BSF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
                                BCF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; 2
                                BCF     RAMportB,_LED_DS
                                BTFSC   temp,2
                                BSF     RAMportB,_LED_DS
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; latch bit 2
                                BSF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
                                BCF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; 1
                                BCF     RAMportB,_LED_DS
                                BTFSC   temp,1
                                BSF     RAMportB,_LED_DS
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; latch bit 1
                                BSF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
                                BCF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; 0                             
                                BCF     RAMportB,_LED_DS
                                BTFSC   temp,0
                                BSF     RAMportB,_LED_DS
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; latch bit 0                   
                                BSF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
                                BCF     RAMportB,_LED_SH
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; latch final value

                                BSF     RAMportB,_LED_ST
                                MOVF    RAMportB,w
                                MOVWF   PORTB
                                BCF     RAMportB,_LED_ST
                                MOVF    RAMportB,w
                                MOVWF   PORTB

                                RETURN

;--------------------------------------------------------------------
SetScreenToDash:
				CALL	GetSym_Minus
				MOVWF	LED_Digit2
				MOVWF	LED_Digit1
				MOVWF	LED_Digit0
				RETURN

;--------------------------------------------------------------------
CriticalError:
				MOVWF	ErrorCode

				MOVLW	0x0E
				CALL	GetLED_Digit
				MOVWF	LED_Digit2

				SWAPF	ErrorCode,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit1

				MOVF	ErrorCode,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit0

; $$$				CALL	PWM_Off
CriticalErrorLoop:
				CLRWDT
				CALL	LED_Refresh
				GOTO	CriticalErrorLoop

;--------------------------------------------------------------------
ADC_BattTempBCD_DataTable:
#include	"batt_tk1.asm"

;--------------------------------------------------------------------
				END
