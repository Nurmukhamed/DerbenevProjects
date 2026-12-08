; Date: 2005-0116a
;--------------------------------------------------------------------
;------------------- Project 'NiMH_X6 Charger' ----------------------
; Status: looks ok, needs testing

#define CLOCK	D'4000000' ; internal oscillator
#define	PIC16F819	0
; otherwise PIC16F88 is used
#define DEBUG	0
#define TEST	0	; disables charge termination checking

#define	ENABLE_LOGS	1	; allow logs to terminal

#define VERSION_STRING_00	'2'
#define VERSION_STRING_01	'0'
#define VERSION_STRING_02	'0'
#define VERSION_STRING_03	'5'
#define VERSION_STRING_04	'-'
#define VERSION_STRING_05	'0'
#define VERSION_STRING_06	'1'
#define VERSION_STRING_07	'1'
#define VERSION_STRING_08	'6'
#define VERSION_STRING_09	'a'

			TITLE	"PROJECT"
#if PIC16F819
			LIST P=16F819
#include "p16f819.inc"        ; processor specific variable definitions
; external 8MHz resonator
;	__CONFIG _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLR_OFF & _LVP_OFF & _CCP1_RB3
; internal osc
	__CONFIG _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _INTRC_IO & _MCLR_OFF & _LVP_OFF & _CCP1_RB3
#else
			LIST P=16F88
#include "p16f88.inc"        ; processor specific variable definitions
		__CONFIG	_CONFIG1,_CP_ALL & _INTRC_IO & _WDT_OFF & _MCLR_OFF & _CPD_OFF  & _BODEN_ON & _PWRTE_ON & _DEBUG_OFF & _LVP_OFF & _CCP1_RB3
		__CONFIG	_CONFIG2, _IESO_OFF & _FCMEN_OFF
#endif

; external 8MHz resonator
;	__CONFIG _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLR_OFF & _LVP_OFF & _CCP1_RB3
; internal osc
;	__CONFIG _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _INTRC_IO & _MCLR_OFF & _LVP_OFF & _CCP1_RB3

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
T_SendCharM:
#if ENABLE_LOGS
			GOTO	T_SendChar
#else
			RETURN
#endif
;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	InitSerial
			CALL	StartupLED_Flash
			CALL	DisplayVersion

			CALL	ProcessBATTERY_LED_Init
			CALL	ProcessBatteryInit

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	DummyProcess
			CALL	ProcessBattery
			CALL	ProcessBatteryLED
			GOTO	MainCycle
;--------------------------------------------------------------------
DummyProcess:
#if ENABLE_LOGS
			MOVLW	D'69'
#else
			MOVLW	D'73'
#endif
			MOVWF	temp
DummyProcess01:
			DECFSZ	temp,f
			GOTO	DummyProcess01
			CLRWDT
			RETURN
;--------------------------------------------------------------------
DisplayVersion:
			CALL	T_DisplayCRLF
			MOVLW	'N'
			CALL	T_SendCharM
			MOVLW	'i'
			CALL	T_SendCharM
			MOVLW	'-'
			CALL	T_SendCharM
			MOVLW	'M'
			CALL	T_SendCharM
			MOVLW	'H'
			CALL	T_SendCharM
			MOVLW	' '
			CALL	T_SendCharM
			MOVLW	'v'
			CALL	T_SendCharM
			MOVLW	VERSION_STRING_00
			CALL	T_SendCharM
			MOVLW	VERSION_STRING_01
			CALL	T_SendCharM
			MOVLW	VERSION_STRING_02
			CALL	T_SendCharM
			MOVLW	VERSION_STRING_03
			CALL	T_SendCharM
			MOVLW	VERSION_STRING_04
			CALL	T_SendCharM
			MOVLW	VERSION_STRING_05
			CALL	T_SendCharM
			MOVLW	VERSION_STRING_06
			CALL	T_SendCharM
			MOVLW	VERSION_STRING_07
			CALL	T_SendCharM
			MOVLW	VERSION_STRING_08
			CALL	T_SendCharM
			MOVLW	VERSION_STRING_09
			CALL	T_SendCharM
			GOTO	T_DisplayCRLF
;--------------------------------------------------------------------
; Fixed Timing:
; USER process
ProcessBattery:
				MOVLW	_NumberOfBatteryProcessStates
				SUBWF	BATTERY_ProcessState,w			; W:=State-nn
				BTFSC	STATUS,C
				GOTO	BATTERY_BranchError		; C=0 if (-)
				MOVF	BATTERY_ProcessState,w
				MOVWF	ProcessBatteryOffset
				MOVLW	LOW BATTERY_Branch_Table	;
				ADDWF	ProcessBatteryOffset,f		;
				MOVLW	HIGH BATTERY_Branch_Table
				BTFSC	STATUS,C
				ADDLW	1
				MOVWF	PCLATH
				MOVF	ProcessBatteryOffset,w		
				MOVWF	PCL			; load computed offset in PCL
BATTERY_Branch_Table:
_BATTERY_InitState		EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_InitState		; 0
_BATTERY_ConnectAN0		EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_ConnectAN0
_BATTERY_StartAN0		EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_StartAN0
_BATTERY_GetAN0			EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_GetAN0
_BATTERY_ConnectAN1		EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_ConnectAN1
_BATTERY_StartAN1		EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_StartAN1
_BATTERY_GetAN1			EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_GetAN1
_BATTERY_ConnectAN2		EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_ConnectAN2
_BATTERY_StartAN2		EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_StartAN2
_BATTERY_GetAN2			EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_GetAN2
#if 0
_BATTERY_ConnectAN2_NC		EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_ConnectAN2_NC
_BATTERY_StartAN2_NC		EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_StartAN2_NC
_BATTERY_GetAN2_NC		EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_GetAN2_NC
#endif
_BATTERY_ConnectAN4		EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_ConnectAN4
_BATTERY_StartAN4		EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_StartAN4
_BATTERY_GetAN4			EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_GetAN4
_BATTERY_CalculateData		EQU	($-BATTERY_Branch_Table)
				GOTO	BATTERY_CalculateData
;_BATTERY_MainProcess		EQU	($-BATTERY_Branch_Table)
;				GOTO	BATTERY_MainProcess
BATTERY_BranchTable_End		EQU	$
_NumberOfBatteryProcessStates	EQU	(BATTERY_BranchTable_End-BATTERY_Branch_Table)
BATTERY_BranchError:		
; System error
				MOVLW	_BATTERY_BranchError	; error code
				GOTO	CriticalErrorReboot
;--------------------------------------------------------------------
ProcessBatteryInit:
				MOVLW	_BATTERY_InitState
				MOVWF	BATTERY_ProcessState

; initialize battery temperature value on powerup
				MOVLW	0x00
				MOVWF	BatteryTemperatureI
; Enable current detect sensors (connect GND)
				BCF	RAMportB,_GND_Conn
				CALL	UpdatePortB
; initialize variables
				MOVLW	0x00	; D'256'
				MOVWF	ADC_SampleCounter

				CALL	ClearDataSum

				CALL	PWM_LevelInit
				RETURN
;--------------------------------------------------------------------
ClearDataSum:
				CLRF	SumV_SourceADC_G
				CLRF	SumV_SourceADC_H
				CLRF	SumV_SourceADC_L

				CLRF	SumV_Batt_In_ADC_G
				CLRF	SumV_Batt_In_ADC_H
				CLRF	SumV_Batt_In_ADC_L

				CLRF	SumV_Batt_ADC_G
				CLRF	SumV_Batt_ADC_H
				CLRF	SumV_Batt_ADC_L

				CLRF	SumT_Batt_ADC_G
				CLRF	SumT_Batt_ADC_H
				CLRF	SumT_Batt_ADC_L

				RETURN
;--------------------------------------------------------------------
BATTERY_InitState:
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
				MOVLW	_BATTERY_ConnectAN0
				MOVWF	BATTERY_ProcessState
; initialize subprocess
				CALL	ProcessBatteryMainInit
				RETURN
;--------------------------------------------------------------------
SetPWM_Pulse:
				MOVWF	CCPR1L
				RETURN
;--------------------------------------------------------------------
BATTERY_ConnectAN0:
; ensure that AN0 is configured for input
				BSF	STATUS,RP0
				BSF	PORTA,_AN0	; TRISA
				BCF	STATUS,RP0
#if PIC16F819
; set Right-justified ADC result
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG1)
				BSF	STATUS,RP0
				MOVWF	ADCON1	;	; & 0x7F
				BCF	STATUS,RP0
#else
; PIC16F88
; Set Vref
				MOVLW	(1<<ADFM)|(1<<VCFG1)
				BSF	STATUS,RP0
				MOVWF	ADCON1	;	; & 0x7F
				BCF	STATUS,RP0
#endif
; AN0 (CHS2=0,CHS1=0,CHS0=0), Fosc/32(ADCS2_of_ADCON1=0,ADCS1=1,ADCS0=0)
				MOVLW	(1<<ADCS1)|(1<<ADCS0)
				MOVWF	ADCON0
				BSF	ADCON0,ADON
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
				BCF	ADCON0,ADON
; ensure that AN1 is configured for input
				BSF	STATUS,RP0
				BSF	PORTA,_AN1	; TRISA
				BCF	STATUS,RP0
#if PIC16F819
; set Right-justified ADC result
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG1)
				BSF	STATUS,RP0
				MOVWF	ADCON1	;	; & 0x7F
				BCF	STATUS,RP0
#else
; PIC16F88
; Set Vref
				MOVLW	(1<<ADFM)|(1<<VCFG1)
				BSF	STATUS,RP0
				MOVWF	ADCON1	;	; & 0x7F
				BCF	STATUS,RP0
#endif

; AN1 (CHS2=0,CHS1=0,CHS0=1), Fosc/32(ADCS2_of_ADCON1=0,ADCS1=1,ADCS0=0)
				MOVLW	(1<<ADCS1)|(1<<ADCS0)|(1<<CHS0)
				MOVWF	ADCON0
				BSF	ADCON0,ADON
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
		MOVWF	ADC_H_Test
			BSF	STATUS,RP0
			MOVF	ADRESL & 0x7F,w
			BCF	STATUS,RP0
		MOVWF	ADC_L_Test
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
; ensure that AN2 is configured for input
				BSF	STATUS,RP0
				BSF	PORTA,_AN2	; TRISA
				BCF	STATUS,RP0
#if PIC16F819
; set Right-justified ADC result
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG1)
				BSF	STATUS,RP0
				MOVWF	ADCON1	;	; & 0x7F
				BCF	STATUS,RP0
#else
; PIC16F88
; Set Vref
				MOVLW	(1<<ADFM)|(1<<VCFG1)
				BSF	STATUS,RP0
				MOVWF	ADCON1	;	; & 0x7F
				BCF	STATUS,RP0
#endif
; AN2 (CHS2=0,CHS1=1,CHS0=0), Fosc/32(ADCS2_of_ADCON1=0,ADCS1=1,ADCS0=0)
				MOVLW	(1<<ADCS1)|(1<<ADCS0)|(1<<CHS1)
				MOVWF	ADCON0
				BSF	ADCON0,ADON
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
; ensure that AN2 is configured for input
				BSF	STATUS,RP0
				BSF	PORTA,_AN2	; TRISA
				BCF	STATUS,RP0
; set Right-justified ADC result
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG1)
				BSF	STATUS,RP0
				MOVWF	ADCON1 ; & 0x7F
				BCF	STATUS,RP0
; AN2 (CHS2=0,CHS1=1,CHS0=0), Fosc/32(ADCS2_of_ADCON1=0,ADCS1=1,ADCS0=0)
				MOVLW	(1<<ADCS1)|(1<<ADCS0)|(1<<CHS1)
				MOVWF	ADCON0
				BSF	ADCON0,ADON

; keep current PWM level
				MOVF	CCPR1L,w
				MOVWF	KeepPWM_Level
; Disable PWM temporarily
				CALL	PWM_Stop	; clear CCPR1L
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
				MOVLW	(1<<ADCS1)|(1<<ADCS0)|(1<<ADON)|(1<<CHS2)
				MOVWF	ADCON0
; ensure that AN4 is configured for input
				BSF	STATUS,RP0
				BSF	PORTA,_AN4	; TRISA
				BCF	STATUS,RP0
#if PIC16F819
; set Right-justified ADC result
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG1)
				BSF	STATUS,RP0
				MOVWF	ADCON1	;	; & 0x7F
				BCF	STATUS,RP0
#else
; PIC16F88
; Set Vref
				MOVLW	(1<<ADFM)|(1<<VCFG1)
				BSF	STATUS,RP0
				MOVWF	ADCON1	;	; & 0x7F
				BCF	STATUS,RP0
#endif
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
;		MOVF	ADC_H_Test,w
			CALL	T_DisplayHexValue
			MOVF	SumV_Batt_In_ADC_H,w
;		MOVF	ADC_L_Test,w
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
T_PrintSpace:
			MOVLW	' '
			GOTO	T_SendCharM
;--------------------------------------------------------------------
T_PrintDash:
			MOVLW	'-'
			GOTO	T_SendCharM
;--------------------------------------------------------------------
DeltaVoltageProcessInit:
			BSF	STATUS,RP0
			MOVLW	_CountPrev
			MOVWF	DeltaProcessState & 0x7F
			BCF	STATUS,RP0
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if Delta is negative (charging finished)
; should be called once in about 1 minute
DeltaVoltageProcess:
			BSF	STATUS,RP0
			MOVF	DeltaProcessState,w
			SUBLW	_CountPrev
			BTFSS	STATUS,Z
			GOTO	DeltaProcess01
; _CountPrev State
; remember result and change state
	MOVLW	SumV_Batt_ADC_G
	MOVWF	FSR
			MOVF	INDF,w
			MOVWF	V_Batt_NC_CurrentH & 0x7F
	MOVLW	SumV_Batt_ADC_H
	MOVWF	FSR
			MOVF	INDF,w
;			MOVWF	V_Batt_NC_PrevL & 0x7F
			MOVWF	V_Batt_NC_CurrentL & 0x7F

			MOVLW	_CountCurrent
			MOVWF	DeltaProcessState & 0x7F
; clear delta
		CLRF	V_Batt_NC_DeltaH & 0x7F
		CLRF	V_Batt_NC_DeltaL & 0x7F

#if 0
		BCF	STATUS,RP0	; page 0
		MOVLW	'c'
		CALL	T_SendCharM

	MOVLW	V_Batt_NC_CurrentH
	MOVWF	FSR
	MOVF	INDF,w
	CALL	T_DisplayHexValue
	MOVLW	V_Batt_NC_CurrentL
	MOVWF	FSR
	MOVF	INDF,w
	CALL	T_DisplayHexValue
		CALL	T_DisplayCRLF
		BCF	STATUS,RP0
#endif
			GOTO	DeltaProcessRet
DeltaProcess01:
			MOVF	DeltaProcessState,w
			SUBLW	_CountCurrent
			BTFSS	STATUS,Z
			GOTO	DeltaProcess02
; _CountCurrent State

; copy current to prev
		MOVF	V_Batt_NC_CurrentH,w
		MOVWF	V_Batt_NC_PrevH & 0x7F
		MOVF	V_Batt_NC_CurrentL,w
		MOVWF	V_Batt_NC_PrevL & 0x7F

; get current data
	MOVLW	SumV_Batt_ADC_G
	MOVWF	FSR
			MOVF	INDF,w
			MOVWF	V_Batt_NC_CurrentH & 0x7F
	MOVLW	SumV_Batt_ADC_H
	MOVWF	FSR
			MOVF	INDF,w
			MOVWF	V_Batt_NC_CurrentL & 0x7F
; calculate delta
; V_Batt_NC_Delta=V_Batt_NC_Current-V_Batt_NC_Prev
; SUB: Result=A-B
		MOVF	V_Batt_NC_PrevH,w		; Process the High Byte
	 	SUBWF	V_Batt_NC_CurrentH,w		;
		MOVWF	V_Batt_NC_DeltaH		; Store the Result
		MOVF	V_Batt_NC_PrevL,w		; Process the Low Byte
		SUBWF	V_Batt_NC_CurrentL,w		;
		MOVWF	V_Batt_NC_DeltaL
		BTFSS	STATUS,C	;
		DECF	V_Batt_NC_DeltaH,f	; Decrement the High Byte

#if 1
;			MOVLW	_CountCurrent
;			MOVWF	DeltaProcessState & 0x7F
; page 0
			BCF	STATUS,RP0
; print Delta
		CALL	T_DisplayCRLF
		MOVLW	'D'
		CALL	T_SendCharM
		MOVLW	'e'
		CALL	T_SendCharM
		MOVLW	'l'
		CALL	T_SendCharM
		MOVLW	't'
		CALL	T_SendCharM
		MOVLW	'a'
		CALL	T_SendCharM
		MOVLW	':'
		CALL	T_SendCharM
		MOVLW	' '
		CALL	T_SendCharM

;	MOVLW	V_Batt_NC_CurrentH
;	MOVWF	FSR
;	MOVF	INDF,w
;	CALL	T_DisplayHexValue
;	MOVLW	V_Batt_NC_CurrentL
;	MOVWF	FSR
;	MOVF	INDF,w
;	CALL	T_DisplayHexValue

;		MOVLW	'p'
;		CALL	T_SendCharM
;	MOVLW	V_Batt_NC_PrevH
;	MOVWF	FSR
;	MOVF	INDF,w
;	CALL	T_DisplayHexValue
;	MOVLW	V_Batt_NC_PrevL
;	MOVWF	FSR
;	MOVF	INDF,w
;	CALL	T_DisplayHexValue
;		MOVLW	'd'
;		CALL	T_SendCharM

		MOVLW	V_Batt_NC_DeltaH
		MOVWF	FSR
		MOVF	INDF,w
		CALL	T_DisplayHexValue
		MOVLW	V_Batt_NC_DeltaL
		MOVWF	FSR
		MOVF	INDF,w
		CALL	T_DisplayHexValue
		CALL	T_DisplayCRLF
#endif
			GOTO	DeltaProcessRet
DeltaProcess02:
			BCF	STATUS,RP0
			MOVLW	_DeltaProcessStateError
			GOTO	CriticalErrorReboot
DeltaProcessRet:
			BCF	STATUS,RP0
; check Delta sign
		MOVLW	V_Batt_NC_DeltaH
		MOVWF	FSR
		BSF	STATUS,Z
		BTFSS	INDF,7
		BCF	STATUS,Z

; return corresponding result code in W
			BTFSS	STATUS,Z
			RETLW	0xFF
			RETLW	0x00

;--------------------------------------------------------------------
#include	"ni-mh_x6.asm"
;--------------------------------------------------------------------
ADC_Start:
; start ADC operations
			BSF	ADCON0,GO
			RETURN
;--------------------------------------------------------------------
; in/out: ADC_DataH, ADC_DataL
SourceVoltage05_Math:
; ADC*D'1200'/D'1023'
	MOVF	ADC_DataL,w
	MOVWF	TempResult0+0
	MOVF	ADC_DataH,w
	MOVWF	TempResult0+1
		CLRF	TempResult1+0
		CLRF	TempResult1+1
_Data05		EQU	D'1200'
		MOVLW	LOW	_Data05
		MOVWF	TempArg1+0
		MOVLW	HIGH	_Data05
		MOVWF	TempArg1+1
		CLRF	TempArg0+0
		CLRF	TempArg0+1
		CALL	Mul32x32
; verify result range
		MOVF	TempArg0+1,f
		BTFSS	STATUS,Z
		GOTO	_MathError

_Data1023	EQU	D'1023'
		MOVLW	LOW	_Data1023
		MOVWF  TempResult0+0
		MOVLW	HIGH	_Data1023
		MOVWF  TempResult0+1
		MOVLW  0x00
		MOVWF  TempResult1+0
		MOVLW  0x00
		MOVWF  TempResult1+1
		CALL   Divide
#if 0
; verify result range
		MOVF	TempArg0+0,f
		BTFSS	STATUS,Z
		GOTO	BattT_MathError
		MOVF	TempArg0+1,f
		BTFSS	STATUS,Z
		GOTO	BattT_MathError
#endif
; 
; got binary result
		MOVF	TempArg1+0,w
		MOVWF	BinL
		MOVF	TempArg1+1,w
		MOVWF	BinH
; convert to BCD
; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (MSB to LSB)
		CALL	Bin2BCD
		MOVF	bcd2,w
		MOVWF	ADC_DataH
		MOVF	bcd3,w
		MOVWF	ADC_DataL
			RETURN
;--------------------------------------------------------------------
; in/out: ADC_DataH, ADC_DataL
SourceVoltage16_Math:
; ADC*D'1600'/D'1023'
	MOVF	ADC_DataL,w
	MOVWF	TempResult0+0
	MOVF	ADC_DataH,w
	MOVWF	TempResult0+1
		CLRF	TempResult1+0
		CLRF	TempResult1+1
_test2a		EQU	D'1600'
		MOVLW	LOW	_test2a
		MOVWF	TempArg1+0
		MOVLW	HIGH	_test2a
		MOVWF	TempArg1+1
		CLRF	TempArg0+0
		CLRF	TempArg0+1
		CALL	Mul32x32
; verify result range
		MOVF	TempArg0+1,f
		BTFSS	STATUS,Z
		GOTO	_MathError

		MOVLW	LOW	_Data1023
		MOVWF  TempResult0+0
		MOVLW	HIGH	_Data1023
		MOVWF  TempResult0+1
		MOVLW  0x00
		MOVWF  TempResult1+0
		MOVLW  0x00
		MOVWF  TempResult1+1
		CALL   Divide
#if 0
; verify result range
		MOVF	TempArg0+0,f
		BTFSS	STATUS,Z
		GOTO	BattT_MathError
		MOVF	TempArg0+1,f
		BTFSS	STATUS,Z
		GOTO	BattT_MathError
#endif
; 
; got binary result
		MOVF	TempArg1+0,w
		MOVWF	BinL
		MOVF	TempArg1+1,w
		MOVWF	BinH
; convert to BCD
; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (MSB to LSB)
		CALL	Bin2BCD
		MOVF	bcd2,w
		MOVWF	ADC_DataH
		MOVF	bcd3,w
		MOVWF	ADC_DataL
			RETURN
;--------------------------------------------------------------------
; in: (from LOW to HIGH) TempResult0+0, TempResult0+1, TempResult1+0, TempResult1+1
; in: (from LOW to HIGH) TempArg1+0, TempArg1+1, TempArg0+0, TempArg0+1
; result: TempArg1+0,TempArg1+1, TempArg0+0, TempArg0+1
; used: TempByte0, TempByte1, TempByte2, TempByte3
; Multiply
#if 0
TempResult0	SET	SumV_Batt_In_ADC_G	; word
TempArg0	SET	SumV_Batt_In_ADC_L	; word
TempResult1	SET	SumV_Batt_ADC_H		; word
TempArg1	SET	SumV_SourceADC_G	; word
TempByte0	SET	SumV_SourceADC_L
TempByte1	SET	bcd1
TempByte2	SET	bcd2
TempByte3	SET	bcd3
TempByte4	SET	BinL
#endif
Mul32x32:
L0x03C3:
		movf   TempArg1+0,W
		movwf  TempByte0
		movf   TempArg1+1,W
		movwf  TempByte1
		movf   TempArg0+0,W
		movwf  TempByte2
		movf   TempArg0+1,W
		movwf  TempByte3
		clrf   TempArg0+0
		clrf   TempArg0+1
		clrf   TempArg1+0
		clrf   TempArg1+1
L0x03D0:
		bcf    STATUS,C
		rrf    TempByte3,f
		rrf    TempByte2,f
		rrf    TempByte1,f
		rrf    TempByte0,f
		btfss  STATUS,C
		GOTO	L0x03E5
		movf   TempResult0+0,W
		addwf  TempArg1+0,f
		movf   TempResult0+1,W
		btfsc  STATUS,C
		incfsz TempResult0+1,W
		addwf  TempArg1+1,f
		movf   TempResult1+0,W
		btfsc  STATUS,C
		incfsz TempResult1+0,W
		addwf  TempArg0+0,f
		movf   TempResult1+1,W
		btfsc  STATUS,C
		incfsz TempResult1+1,W
		addwf  TempArg0+1,f
L0x03E5:
		movf   TempByte0,W
		iorwf  TempByte1,W
		iorwf  TempByte2,W
		iorwf  TempByte3,W
		btfsc  STATUS,Z
		GOTO	L0x03F1
		bcf    STATUS,C
		rlf    TempResult0+0,f
		rlf    TempResult0+1,f
		rlf    TempResult1+0,f
		rlf    TempResult1+1,f
		GOTO	L0x03D0
L0x03F1:
		retlw  0x00
;--------------------------------------------------------------------
; out: (from LOW to HIGH) TempArg1+0, TempArg1+1, TempArg0+0, TempArg0+1
Divide:
L0x034E:
		clrf   TempByte4
		clrf   TempByte0
		clrf   TempByte1
		clrf   TempByte2
		clrf   TempByte3
		movf   TempResult0+0,W
		iorwf  TempResult0+1,W
		iorwf  TempResult1+0,W
		iorwf  TempResult1+1,W
		btfsc  STATUS,Z
		retlw  0x00
		movlw  0xC0
		andwf  TempByte4,f
		GOTO	L0x0363
L0x035D:
		bcf    STATUS,C
		rlf    TempResult0+0,f
		rlf    TempResult0+1,f
		rlf    TempResult1+0,f
		rlf    TempResult1+1,f
		incf   TempByte4,f
L0x0363:
		btfss  TempResult1+1,0x7
		GOTO	L0x035D
		incf   TempByte4,f
L0x0366:
		bcf    STATUS,C
		rlf    TempByte0,f
		rlf    TempByte1,f
		rlf    TempByte2,f
		rlf    TempByte3,f
		movf   TempResult1+1,W
		subwf  TempArg0+1,W
		btfss  STATUS,Z
		GOTO	L0x0379
		movf   TempResult1+0,W
		subwf  TempArg0+0,W
		btfss  STATUS,Z
		GOTO	L0x0379
		movf   TempResult0+1,W
		subwf  TempArg1+1,W
		btfss  STATUS,Z
		GOTO	L0x0379
		movf   TempResult0+0,W
		subwf  TempArg1+0,W
L0x0379:
		btfss  STATUS,C
		GOTO	L0x038A
		bsf    TempByte0,0x0
		movf   TempResult0+0,W
		subwf  TempArg1+0,f
		movf   TempResult0+1,W
		btfss  STATUS,C
		incfsz TempResult0+1,W
		subwf  TempArg1+1,f
		movf   TempResult1+0,W
		btfss  STATUS,C
		incfsz TempResult1+0,W
		subwf  TempArg0+0,f
		movf   TempResult1+1,W
		btfss  STATUS,C
		incfsz TempResult1+1,W
		subwf  TempArg0+1,f
L0x038A:
		bcf    STATUS,C
		rrf    TempResult1+1,f
		rrf    TempResult1+0,f
		rrf    TempResult0+1,f
		rrf    TempResult0+0,f
		decf   TempByte4,f
		movf   TempByte4,W
		andlw  0x3F
		btfss  STATUS,Z
		GOTO	L0x0366
		btfss  TempByte4,0x6
		GOTO	L0x03A3
		bcf    STATUS,C
		movlw  0xFF
		addwf  TempArg1+0,f
		comf   TempArg1+0,f
		btfss  STATUS,C
		addwf  TempArg1+1,f
		comf   TempArg1+1,f
		btfss  STATUS,C
		addwf  TempArg0+0,f
		comf   TempArg0+0,f
		btfss  STATUS,C
		addwf  TempArg0+1,f
		comf   TempArg0+1,f
L0x03A3:
		movf   TempArg1+0,W
		movwf  TempResult0+0
		movf   TempArg1+1,W
		movwf  TempResult0+1
		movf   TempArg0+0,W
		movwf  TempResult1+0
		movf   TempArg0+1,W
		movwf  TempResult1+1
		movf   TempByte0,W
		movwf  TempArg1+0
		movf   TempByte1,W
		movwf  TempArg1+1
		movf   TempByte2,W
		movwf  TempArg0+0
		movf   TempByte3,W
		movwf  TempArg0+1
		btfss  TempByte4,0x7
		GOTO	L0x03F1
		bcf    STATUS,C
		movlw  0xFF
		addwf  TempArg1+0,f
		comf   TempArg1+0,f
		btfss  STATUS,C
		addwf  TempArg1+1,f
		comf   TempArg1+1,f
		btfss  STATUS,C
		addwf  TempArg0+0,f
		comf   TempArg0+0,f
		btfss  STATUS,C
		addwf  TempArg0+1,f
		comf   TempArg0+1,f
		GOTO	L0x03F1
;--------------------------------------------------------------------
MathError:
			MOVLW	_MathError
			GOTO	CriticalErrorReboot
;--------------------------------------------------------------------
T_DisplayCRLF:
			MOVLW	CR
			CALL	T_SendCharM
			MOVLW	LF
			GOTO	T_SendCharM
;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
T_DisplayHexValue:
DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			CALL	DisplayHex01
; Process lower 4 Bits
			MOVF	HexValue,w
			CALL	DisplayHex01
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	NumberL
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	NumberL1
NumberL:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1:
			GOTO	T_SendCharM
;--------------------------------------------------------------------
; Binary to BCD converter
; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (MSB to LSB)
; used RAM locations: bin1, bin2, bcd1, bcd2, bcd3, temp
Bin2BCD:
			movlw	D'16' 
			movwf temp
			clrf bcd1
			clrf bcd2
			clrf bcd3
			GOTO	BIN2BCD_Start
adjdec:
			movlw 0x33
			addwf bcd1,f
			addwf bcd2,f
			addwf bcd3,f

			movlw 0x03
			btfss bcd1,3
			subwf bcd1,f
			btfss bcd2,3
			subwf bcd2,f
			btfss bcd3,3
			subwf bcd3,f

			movlw 0x30
			btfss bcd1,7
			subwf bcd1,f
			btfss bcd2,7
			subwf bcd2,f
			btfss bcd3,7
			subwf bcd3,f

BIN2BCD_Start:
			rlf BinL,f
			rlf BinH,f
			rlf bcd3,f
			rlf bcd2,f
			rlf bcd1,f
			decfsz temp,f
			GOTO	adjdec

; we have BCD result in bcd1,bcd2,bcd3 (MSB to LSB)
			RETURN
;--------------------------------------------------------------------
; in: BCD_L,BCD_H
; out: BinH, BinL
BCD2BIN:
			CLRF	BinH
			CLRF	BinL
			SWAPF	BCD_H,w
			ANDLW	0x0F
; +
			ADDWF	BinL,f
			BTFSC	STATUS,C
			INCF	BinH,f
; *10
			CALL	Multiply10

			MOVF	BCD_H,w
			ANDLW	0x0F
; +
			ADDWF	BinL,f
			BTFSC	STATUS,C
			INCF	BinH,f
; *10
			CALL	Multiply10

			SWAPF	BCD_L,w
			ANDLW	0x0F
; +
			ADDWF	BinL,f
			BTFSC	STATUS,C
			INCF	BinH,f
; *10
			CALL	Multiply10

			MOVF	BCD_L,w
			ANDLW	0x0F
; +
			ADDWF	BinL,f
			BTFSC	STATUS,C
			INCF	BinH,f
			RETURN
;--------------------------------------------------------------------
; in: BinH,BinL
; out: BinH,BinL
; mod: temp, temp1
Multiply10:
			MOVF	BinH,w
			MOVWF	temp
			MOVF	BinL,w
			MOVWF	temp1
; *2
			BCF	STATUS,C
			RLF	BinL,f
			RLF	BinH,f
; *2
			BCF	STATUS,C
			RLF	BinL,f
			RLF	BinH,f
; +1
			MOVF	temp1,w
			ADDWF	BinL,f
			BTFSC	STATUS,C
			INCF	BinH,f
			MOVF	temp,w
			ADDWF	BinH,f
; *2
			BCF	STATUS,C
			RLF	BinL,f
			RLF	BinH,f

			RETURN
;--------------------------------------------------------------------
CriticalErrorReboot:
			CALL	CriticalError
			GOTO	0x0000
;--------------------------------------------------------------------
CriticalError:
		MOVWF	ErrorCode
		CALL	T_DisplayCRLF
			MOVLW	'E'
			CALL	T_SendCharM
			MOVLW	'R'
			CALL	T_SendCharM
			MOVLW	'R'
			CALL	T_SendCharM
			MOVLW	'O'
			CALL	T_SendCharM
			MOVLW	'R'
			CALL	T_SendCharM
			MOVLW	':'
			CALL	T_SendCharM
		MOVF	ErrorCode,w
		CALL	T_DisplayHexValue
		GOTO	T_DisplayCRLF
;--------------------------------------------------------------------
#if 1
StartupLED_Flash:
			CALL	RedLED_On
			CALL	Delay100ms
			CALL	GreenLED_On
			CALL	Delay100ms
			CALL	RedLED_Off
			CALL	Delay100ms
			CALL	GreenLED_Off
			RETURN
#endif
;--------------------------------------------------------------------
ProcessBATTERY_LED_Init:
			CALL	SetBatteryLED_None
			MOVLW	_BATTERY_LED_Off
			MOVWF	BATTERY_LED_State
			ADDLW	0xFF
			MOVWF	BATTERY_LED_StatePrev
			CALL	SetBATTERY_LED_OnTimeout
			GOTO	ClearBATTERY_LED_ElapsedTime
;			RETURN
;--------------------------------------------------------------------
WtoPCL:			MOVWF	PCL
;--------------------------------------------------------------------
SetBATTERY_LED_OffTimeout:
; Sets timing value depending on BATTERY_LED_State
; check BATTERY_LED_State range
			MOVLW	_MaxBATTERY_LED_State
			SUBWF	BATTERY_LED_State,w
			BTFSC	STATUS,C
			GOTO	SetBATTERY_LED_OffTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	BATTERY_LED_OFF_Table
			MOVWF	MyPCLATH
; *3
		MOVF	BATTERY_LED_State,w
		ADDWF	BATTERY_LED_State,w
		ADDWF	BATTERY_LED_State,w
		MOVWF	temp1
; calculate jump location
			MOVLW	LOW	BATTERY_LED_OFF_Table
			GOTO	SetBATTERY_LED_OnTimeoutA
SetBATTERY_LED_OffTimeout_Err:
			MOVLW	_BATTERY_LED_StateOutOfRangeErr
			GOTO	CriticalErrorReboot
;--------------------------------------------------------------------
; Sets timing value depending on BATTERY_LED_State
SetBATTERY_LED_OnTimeout:
; check BATTERY_LED_State range
			MOVLW	_MaxBATTERY_LED_State
			SUBWF	BATTERY_LED_State,w
			BTFSC	STATUS,C
			GOTO	SetBATTERY_LED_OnTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	BATTERY_LED_ON_Table
			MOVWF	MyPCLATH
; *3
		MOVF	BATTERY_LED_State,w
		ADDWF	BATTERY_LED_State,w
		ADDWF	BATTERY_LED_State,w
		MOVWF	temp1
; calculate jump location
			MOVLW	LOW	BATTERY_LED_ON_Table
SetBATTERY_LED_OnTimeoutA:
			ADDWF	temp1,w
			MOVWF	temp		; PCL
			BTFSC	STATUS,C
			INCF	MyPCLATH,f

			CALL	SetBATTERY_LED_OnTimeout01
			MOVWF	BATTERY_LED_TimeoutL

			INCF	temp,f
			MOVF	temp,w
			BTFSC	STATUS,Z
			INCF	PCLATH,f
			CALL	SetBATTERY_LED_OnTimeout01
			MOVWF	BATTERY_LED_TimeoutH

			INCF	temp,f
			MOVF	temp,w
			BTFSC	STATUS,Z
			INCF	PCLATH,f
			CALL	SetBATTERY_LED_OnTimeout01
			MOVWF	BATTERY_LED_TimeoutG
			RETURN
SetBATTERY_LED_OffTimeout01:
SetBATTERY_LED_OnTimeout01:
			MOVF	MyPCLATH,w
			MOVWF	PCLATH
			MOVF	temp,w
			MOVWF	PCL
SetBATTERY_LED_OnTimeout_Err:
			MOVLW	_BATTERY_LED_StateOutOfRangeErr
			GOTO	CriticalErrorReboot
			
;--------------------------------------------------------------------
SetBatteryLED_None:
			CLRF	BATTERY_LED_Mask
			RETURN
;--------------------------------------------------------------------
SetBatteryLED_Red:
			CLRF	BATTERY_LED_Mask
			BSF	BATTERY_LED_Mask,_RedLED
			RETURN
;--------------------------------------------------------------------
SetBatteryLED_Green:
			CLRF	BATTERY_LED_Mask
			BSF	BATTERY_LED_Mask,_GreenLED
			RETURN
;--------------------------------------------------------------------
SetBatteryLED_Yellow:
			CLRF	BATTERY_LED_Mask
			BSF	BATTERY_LED_Mask,_RedLED
			BSF	BATTERY_LED_Mask,_GreenLED
			RETURN
;--------------------------------------------------------------------
ProcessBatteryLED:
			MOVF	BATTERY_LED_StatePrev,w
			SUBWF	BATTERY_LED_State,w
			BTFSS	STATUS,Z
			GOTO	UpdateBATTERY_LED_01

			CALL	IncBATTERY_LED_ElapsedTime
			CALL	BATTERY_LED_TimeoutCheck
			BTFSC	STATUS,Z
			GOTO	ToggleBATTERY_LED_T
			RETURN
; force immediate update on status change
UpdateBATTERY_LED_01:
			MOVF	BATTERY_LED_State,w
			MOVWF	BATTERY_LED_StatePrev
; reset LEDs on state change
			MOVLW	((1<<_RedLED)|(1<<_GreenLED))^0xFF
			ANDWF	RAMportB,f
;--------------------------------------------------------------------
ToggleBATTERY_LED_T:
			CALL	ClearBATTERY_LED_ElapsedTime
;			MOVF	BATTERY_LED_Mask,w
;			XORWF	RAMportB,f
;			CALL	UpdatePortB

			MOVF	BATTERY_LED_Mask,w
			ANDWF	RAMportB,w
			BTFSC	STATUS,Z
			GOTO	ToggleBATTERY_LED_T1
			CALL	SetBATTERY_LED_OffTimeout
		MOVLW	0xFF
		XORWF	BATTERY_LED_Mask,w
		ANDWF	RAMportB,f
		CALL	UpdatePortB
			RETURN
ToggleBATTERY_LED_T1:
			CALL	SetBATTERY_LED_OnTimeout
		MOVF	BATTERY_LED_Mask,w
		IORWF	RAMportB,f
		CALL	UpdatePortB
			RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearBATTERY_LED_ElapsedTime:
			CLRF	BATTERY_LED_ElapsedTimeG
			CLRF	BATTERY_LED_ElapsedTimeH
			CLRF	BATTERY_LED_ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncBATTERY_LED_ElapsedTime:
			INCFSZ	BATTERY_LED_ElapsedTimeL,f
			GOTO	BatteryLED_IE0
			INCFSZ	BATTERY_LED_ElapsedTimeH,f
			GOTO	IncBatteryLED_ElapsedTimeRet
			INCF	BATTERY_LED_ElapsedTimeG,f
			RETURN
BatteryLED_IE0:
			GOTO	IncBatteryLED_ElapsedTimeRet
IncBatteryLED_ElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
BATTERY_LED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	BATTERY_LED_TimeoutG,w		;
			SUBWF	BATTERY_LED_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,Z
			GOTO	BatteryLED_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	BATTERY_LED_TimeoutH,w		;
			SUBWF	BATTERY_LED_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	BatteryLED_TE_TimeoutL
; Compare lower bytes
			MOVF	BATTERY_LED_TimeoutL,W		;
			SUBWF	BATTERY_LED_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C
			GOTO	BatteryLED_TE_Exit
;			NOP
; If ElapsedTime>Timeout Value then we're here
BatteryLED_Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
BatteryLED_TE_TimeoutG:
			GOTO	BatteryLED_TE_TimeoutG1
BatteryLED_TE_TimeoutG1:
			NOP
BatteryLED_TE_TimeoutL:
			BTFSS	STATUS,C
			GOTO	BatteryLED_TE_Exit
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
BatteryLED_TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0xFF
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE
#if 1
;--------------------------------------------------------------------
GreenLED_On:
			BSF	RAMportB,_GreenLED
			GOTO	UpdatePortB
;--------------------------------------------------------------------
GreenLED_Off:
			BCF	RAMportB,_GreenLED
			GOTO	UpdatePortB
;--------------------------------------------------------------------
RedLED_On:
			BSF	RAMportB,_RedLED
			GOTO	UpdatePortB
;--------------------------------------------------------------------
RedLED_Off:
			BCF	RAMportB,_RedLED
			GOTO	UpdatePortB
#endif
;--------------------------------------------------------------------
UpdatePortB:
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
#include 	"delays.asm"
#include	"rs232sw.asm"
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
			MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG1)
			MOVWF	ADCON1	;	& 0x7F
			BCF	STATUS,RP0
#else
; PIC16F88
			MOVLW	(1<<_AN4)|(1<<_PA3)|(1<<_AN2)|(1<<_AN1)|(1<<_AN0)
			BSF	STATUS,RP0
			MOVWF	ANSEL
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

;--------------------------------------------------------------------
ADC_BattTempBCD_DataTable:
#include	"batt_tk1.asm"
;--------------------------------------------------------------------
			END
