; Date: 2004-0424
;------- Project 'Sample PIC16F819' -------
; Status: initial

#define CLOCK	D'8000000' ;
#define	PIC16F819	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLR_OFF & _LVP_OFF & _CCP1_RB3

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
			CALL	PowerOnInit
			CALL	InitSerial
			CALL	ProcessBATTERY_LED_Init
			CALL	ProcessBatteryInit
	CALL	SetBatteryLED_Green
	MOVLW	_BATTERY_LED_Ready
	MOVWF	BATTERY_LED_State
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	ProcessBattery
			CALL	ProcessBatteryLED
			GOTO	MainCycle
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
;				MOVLW	_BATTERY_BranchError	; error code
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
				MOVLW	0x01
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
#if 1
; print results for testing
;			CALL	T_DisplayCR_LF
			MOVF	V_SourceADC_H,w
			CALL	T_DisplayHexValue
			MOVF	V_SourceADC_L,w
			CALL	T_DisplayHexValue
			CALL	T_DisplayCR_LF
#endif
; change state
				MOVLW	_BATTERY_ConnectAN0
				MOVWF	BATTERY_ProcessState
				RETURN
;--------------------------------------------------------------------
BATTERY_StartAN1:
BATTERY_GetAN1:
BATTERY_ConnectAN2:
BATTERY_StartAN2:
BATTERY_GetAN2:
BATTERY_ConnectAN4:
BATTERY_StartAN4:
BATTERY_GetAN4:
BATTERY_CalculateData:
				RETURN
;--------------------------------------------------------------------
ADC_Start:
; start ADC operations
			BSF	ADCON0,GO
			RETURN
;--------------------------------------------------------------------
T_DisplayCR_LF:
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			GOTO	T_SendChar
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
			GOTO	T_SendChar
;--------------------------------------------------------------------
CriticalErrorReboot:
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			CALL	T_SendChar
			MOVLW	'E'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
			MOVLW	'O'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			CALL	T_SendChar
			GOTO	0x0000
;--------------------------------------------------------------------
#if 0
			CALL	RedLED_Off
			CALL	GreenLED_Off
			CALL	Delay1s
MainCycle01:
		MOVLW	'U'
		CALL	T_SendChar
		CALL	T_GetChar
		CALL	T_SendChar
		GOTO	MainCycle01
			CALL	RedLED_On
			CALL	Delay1s
			CALL	GreenLED_On
			CALL	Delay1s
			CALL	RedLED_Off
			CALL	Delay1s
			CALL	GreenLED_Off
			CALL	Delay1s
			GOTO	MainCycle01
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
SetBATTERY_LED_OffTimeout:
; Sets timing value depending on BATTERY_LED_State
; check BATTERY_LED_State range
			MOVLW	_MaxBATTERY_LED_State
			SUBWF	BATTERY_LED_State,w
			BTFSC	STATUS,C
			GOTO	SetBATTERY_LED_OffTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	BATTERY_LED_OFF_Table
			MOVWF	PCLATH
			MOVLW	LOW	BATTERY_LED_OFF_Table
			ADDWF	BATTERY_LED_State,w
; *3
			ADDWF	BATTERY_LED_State,w
			ADDWF	BATTERY_LED_State,w
			MOVWF	temp

			CALL	SetBATTERY_LED_OffTimeout01
			MOVWF	BATTERY_LED_TimeoutL
			MOVLW	0x01
			ADDWF	temp,w
			CALL	SetBATTERY_LED_OffTimeout01
			MOVWF	BATTERY_LED_TimeoutH
			MOVLW	0x02
			ADDWF	temp,w
			CALL	SetBATTERY_LED_OffTimeout01
			MOVWF	BATTERY_LED_TimeoutG
			RETURN
SetBATTERY_LED_OffTimeout01:
			MOVWF	PCL
SetBATTERY_LED_OffTimeout_Err:
;		MOVLW	_BATTERY_LED_StateOutOfRangeErr
;		CALL	CriticalErrorReboot
			RETURN
;--------------------------------------------------------------------
; Sets timing value depending on BATTERY_LED_State
SetBATTERY_LED_OnTimeout:
; check BATTERY_LED_State range
			MOVLW	_MaxBATTERY_LED_State
			SUBWF	BATTERY_LED_State,w
			BTFSC	STATUS,C
			GOTO	SetBATTERY_LED_OnTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	BATTERY_LED_ON_Table
			MOVWF	PCLATH
			MOVLW	LOW	BATTERY_LED_ON_Table
			ADDWF	BATTERY_LED_State,w
; *3
			ADDWF	BATTERY_LED_State,w
			ADDWF	BATTERY_LED_State,w
			MOVWF	temp

			CALL	SetBATTERY_LED_OnTimeout01
			MOVWF	BATTERY_LED_TimeoutL
			MOVLW	0x01
			ADDWF	temp,w
			CALL	SetBATTERY_LED_OnTimeout01
			MOVWF	BATTERY_LED_TimeoutH
			MOVLW	0x02
			ADDWF	temp,w
			CALL	SetBATTERY_LED_OnTimeout01
			MOVWF	BATTERY_LED_TimeoutG
			RETURN
SetBATTERY_LED_OnTimeout01:
			MOVWF	PCL
SetBATTERY_LED_OnTimeout_Err:
;		MOVLW	_BATTERY_LED_StateOutOfRangeErr
;		CALL	CriticalErrorReboot
			RETURN
;--------------------------------------------------------------------
_BatteryLED_Unit100ms	EQU	0x0700
; align to the nearest xnn00 address
			ORG	(($>>8)+1)*D'256'
BATTERY_LED_ON_Table:
; 0
			RETLW	0x01
			RETLW	0x00
			RETLW	0x00
; 1
			RETLW	LOW	(D'01'*_BatteryLED_Unit100ms)
			RETLW	HIGH	(D'01'*_BatteryLED_Unit100ms)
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
;			GOTO	UpdateBATTERY_LED
UpdateBATTERY_LED:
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
;--------------------------------------------------------------------
ToggleBATTERY_LED_T:
			CALL	ClearBATTERY_LED_ElapsedTime
			MOVF	BATTERY_LED_Mask,w
			XORWF	RAMportB,f
			CALL	UpdatePortB

			MOVF	BATTERY_LED_Mask,w
			ANDWF	RAMportB,w
			SUBWF	BATTERY_LED_Mask,w
			BTFSC	STATUS,Z
			GOTO	ToggleBATTERY_LED_T1
			CALL	SetBATTERY_LED_OffTimeout
			RETURN
ToggleBATTERY_LED_T1:
			CALL	SetBATTERY_LED_OnTimeout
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

;--------------------------------------------------------------------
			END
