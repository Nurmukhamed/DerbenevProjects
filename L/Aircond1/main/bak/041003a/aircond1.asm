; Date: 2004-1003
;------- Project 'FantAsia AIR conditioner controller' -------
; Status: in progress

#define CLOCK	D'4000000' ;
#define	PIC16F819	1
#define DEBUG	0
#define	LED_DEBUG 1	; turns on red LED (for testing only)

#define _CodeLengthInBits	D'48'	;	for "fant_ir.asm"

			TITLE	"PROJECT"
			LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLR_OFF & _LVP_OFF
;	__CONFIG _CP_ALL & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLR_OFF & _LVP_OFF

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
			CALL	DisableOut
			CALL	ClearAlarm
			CALL	InitSerial

			CALL	ADC_Init
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
#if 0
;			CALL	Test
	BTFSC	PORTA,_NotButton
	GOTO	MainCycle01B
; pressed
; prepare data
	MOVLW	0xF7
	MOVWF	CodeBuffer+0x00
	MOVLW	0x08
	MOVWF	CodeBuffer+0x01
	MOVLW	0xF1
	MOVWF	CodeBuffer+0x02
	MOVLW	0x0E
	MOVWF	CodeBuffer+0x03
	MOVLW	0x54
	MOVWF	CodeBuffer+0x04
	MOVLW	0xAB
	MOVWF	CodeBuffer+0x05
		CALL	GreenLED_On
	CALL	SendIR_DataPack
		CALL	GreenLED_Off
MainCycle01C:
	CLRWDT
	BTFSS	PORTA,_NotButton
	GOTO	MainCycle01C	; if pressed
MainCycle01B:
#endif
#if 1
		CALL	GetPeakVoltages
		CALL	GetLineCurrent
; loop here
; $$$


	MOVLW	0x55
	MOVWF	CodeBuffer+0x00
	MOVF	ADC_PeakVoltageH,w
	MOVWF	CodeBuffer+0x01
	MOVF	ADC_PeakVoltageL,w
	MOVWF	CodeBuffer+0x02
	MOVF	ADC_PeakVoltageUpperH,w
	MOVWF	CodeBuffer+0x03
	MOVF	ADC_PeakVoltageUpperL,w
	MOVWF	CodeBuffer+0x04
	MOVF	ADC_PeakCurrentL,w
	MOVWF	CodeBuffer+0x05
		CALL	GreenLED_On
	CALL	SendIR_DataPack
		CALL	GreenLED_Off
	CALL	Delay1s
#endif
			GOTO	MainCycle
#if 1
; IR test
			CLRWDT
			CALL	SaveIR_DataToBufferInit
			CALL	GetRawIR_Data
		MOVWF	ReturnCode

		MOVF	ReturnCode,w
		SUBLW	0x01
		BTFSS	STATUS,Z
		GOTO	MainCycle01
#if 0
; write to EEPROM (for testing)
		CLRF	EE_Address
		MOVF	CodeBuffer+0x00,w
		MOVWF	EE_Data
		CALL	EE_Write
			INCF	EE_Address,f
		MOVF	CodeBuffer+0x01,w
		MOVWF	EE_Data
		CALL	EE_Write
			INCF	EE_Address,f
		MOVF	CodeBuffer+0x02,w
		MOVWF	EE_Data
		CALL	EE_Write
			INCF	EE_Address,f
		MOVF	CodeBuffer+0x03,w
		MOVWF	EE_Data
		CALL	EE_Write
			INCF	EE_Address,f
		MOVF	CodeBuffer+0x04,w
		MOVWF	EE_Data
		CALL	EE_Write
			INCF	EE_Address,f
		MOVF	CodeBuffer+0x05,w
		MOVWF	EE_Data
		CALL	EE_Write

	CALL	GreenLED_On
	CALL	RedLED_On
; halt
HaltLoop:
		CLRWDT
		GOTO	HaltLoop
#endif

; Check if we have 'on' signal (0xF7,0x08,0xF1,0x0E,0x54,0xAB)
		MOVLW	0xF7
		SUBWF	CodeBuffer+0x00,w
		BTFSS	STATUS,Z
		GOTO	MainCycle01_NA	; not verified
		MOVLW	0x08
		SUBWF	CodeBuffer+0x01,w
		BTFSS	STATUS,Z
		GOTO	MainCycle01_NA	; not verified
		MOVLW	0xF1
		SUBWF	CodeBuffer+0x02,w
		BTFSS	STATUS,Z
		GOTO	MainCycle01_NA	; not verified
		MOVLW	0x0E
		SUBWF	CodeBuffer+0x03,w
		BTFSS	STATUS,Z
		GOTO	MainCycle01_NA	; not verified
		MOVLW	0x54
		SUBWF	CodeBuffer+0x04,w
		BTFSS	STATUS,Z
		GOTO	MainCycle01_NA	; not verified
		MOVLW	0xAB
		SUBWF	CodeBuffer+0x05,w
		BTFSS	STATUS,Z
		GOTO	MainCycle01_NA	; not verified
; verified
; toggle Relay (for testing)
		CALL	EnableOut
		GOTO	MainCycle00
MainCycle01_NA:
; Check if we have 'off' signal (0xF7,0x08,0xE1,0x1E,0x54,0xAB)
		MOVLW	0xF7
		SUBWF	CodeBuffer+0x00,w
		BTFSS	STATUS,Z
		GOTO	MainCycle01_NA	; not verified
		MOVLW	0x08
		SUBWF	CodeBuffer+0x01,w
		BTFSS	STATUS,Z
		GOTO	MainCycle01_NA	; not verified
		MOVLW	0xE1
		SUBWF	CodeBuffer+0x02,w
		BTFSS	STATUS,Z
		GOTO	MainCycle01_NA	; not verified
		MOVLW	0x1E
		SUBWF	CodeBuffer+0x03,w
		BTFSS	STATUS,Z
		GOTO	MainCycle01_NA	; not verified
		MOVLW	0x54
		SUBWF	CodeBuffer+0x04,w
		BTFSS	STATUS,Z
		GOTO	MainCycle01_NA	; not verified
		MOVLW	0xAB
		SUBWF	CodeBuffer+0x05,w
		BTFSS	STATUS,Z
		GOTO	MainCycle01_NA	; not verified
; verified
; toggle Relay (for testing)
		CALL	DisableOut
		GOTO	MainCycle00
MainCycle00:
; toggle alarm signal (for testing)
			MOVLW	(1<<_NotAlarmOut)
			XORWF	RAMportB,f
			CALL	UpdatePortB
MainCycle01:
; error
;		MOVLW	'E'
;		CALL	T_SendChar
MainCycle02:
			GOTO	MainCycle

#endif

;--------------------------------------------------------------------
; out: ADC_PeakCurrentH, ADC_PeakCurrentL
GetLineCurrent:
	CALL	SelectAN0
	GOTO	$+1
; init
; get first sample
	CALL	GetADC_Data
	MOVF	ADC_ResultH,w
	MOVWF	ADC_ResultH_Prev
	MOVF	ADC_ResultL,w
	MOVWF	ADC_ResultL_Prev
	CALL	CalculateADC_Delta
; wait for minimum level
WaitMinC01:
	CLRWDT
	CALL	GetADC_Data
	CALL	CalculateADC_Delta
; copy current result to previous
	MOVF	ADC_ResultH,w
	MOVWF	ADC_ResultH_Prev
	MOVF	ADC_ResultL,w
	MOVWF	ADC_ResultL_Prev
; check delta sign
	BTFSS	ADC_DeltaH,7
	GOTO	WaitMinC_Fin	; positive delta, wait for max.
; 
;	MOVF	ADC_ResultH,w
;	MOVWF	ADC_PeakCurrentH
;	MOVF	ADC_ResultL,w
;	MOVWF	ADC_PeakCurrentL
	GOTO	WaitMinC01
WaitMinC_Fin:
		MOVF	ADC_ResultH,w
		MOVWF	ADC_PeakCurrentH
		MOVF	ADC_ResultL,w
		MOVWF	ADC_PeakCurrentL

; get first sample
	CALL	GetADC_Data
	MOVF	ADC_ResultH,w
	MOVWF	ADC_ResultH_Prev
	MOVF	ADC_ResultL,w
	MOVWF	ADC_ResultL_Prev
	CALL	CalculateADC_Delta
; keep the result (ADC_PeakVoltageH, ADC_PeakVoltageL)
; $$$
; wait for maximum level
WaitMaxC01:
	CLRWDT
	CALL	GetADC_Data
	CALL	CalculateADC_Delta
; copy current result to previous
	MOVF	ADC_ResultH,w
	MOVWF	ADC_ResultH_Prev
	MOVF	ADC_ResultL,w
	MOVWF	ADC_ResultL_Prev
; check delta sign
	BTFSC	ADC_DeltaH,7
	GOTO	WaitMaxC_Fin	; negative delta, wait for min.
; 
	MOVF	ADC_ResultH,w
	MOVWF	ADC_PeakCurrentH
	MOVF	ADC_ResultL,w
	MOVWF	ADC_PeakCurrentL
	GOTO	WaitMaxC01
WaitMaxC_Fin:
; keep the result (ADC_PeakCurrentH, ADC_PeakCurrentL)
		RETURN
;--------------------------------------------------------------------
; out: ADC_PeakVoltageUpperH, ADC_PeakVoltageUpperL
GetPeakVoltages:
; init
; get peak line voltage (lower half-wave)
	CALL	SelectAN1
	GOTO	$+1
; init
; get first sample
	CALL	GetADC_Data
	MOVF	ADC_ResultH,w
	MOVWF	ADC_ResultH_Prev
	MOVF	ADC_ResultL,w
	MOVWF	ADC_ResultL_Prev
	CALL	CalculateADC_Delta
; wait for minimum level
WaitMinL01:
	CLRWDT
	CALL	GetADC_Data
	CALL	CalculateADC_Delta
; copy current result to previous
	MOVF	ADC_ResultH,w
	MOVWF	ADC_ResultH_Prev
	MOVF	ADC_ResultL,w
	MOVWF	ADC_ResultL_Prev
; check delta sign
	BTFSS	ADC_DeltaH,7
	GOTO	WaitMinL_Fin	; positive delta, wait for max.
; 
;	MOVF	ADC_ResultH,w
;	MOVWF	ADC_PeakVoltageH
;	MOVF	ADC_ResultL,w
;	MOVWF	ADC_PeakVoltageL
	GOTO	WaitMinL01
WaitMinL_Fin:
		MOVF	ADC_ResultH,w
		MOVWF	ADC_PeakVoltageH
		MOVF	ADC_ResultL,w
		MOVWF	ADC_PeakVoltageL

; get first sample
	CALL	GetADC_Data
	MOVF	ADC_ResultH,w
	MOVWF	ADC_ResultH_Prev
	MOVF	ADC_ResultL,w
	MOVWF	ADC_ResultL_Prev
	CALL	CalculateADC_Delta
; keep the result (ADC_PeakVoltageH, ADC_PeakVoltageL)
; $$$
; wait for maximum level
WaitMaxL01:
	CLRWDT
	CALL	GetADC_Data
	CALL	CalculateADC_Delta
; copy current result to previous
	MOVF	ADC_ResultH,w
	MOVWF	ADC_ResultH_Prev
	MOVF	ADC_ResultL,w
	MOVWF	ADC_ResultL_Prev
; check delta sign
	BTFSC	ADC_DeltaH,7
	GOTO	WaitMaxL_Fin	; negative delta, wait for min.
; 
	MOVF	ADC_ResultH,w
	MOVWF	ADC_PeakVoltageH
	MOVF	ADC_ResultL,w
	MOVWF	ADC_PeakVoltageL
	GOTO	WaitMaxL01
WaitMaxL_Fin:
; keep the result (ADC_PeakVoltageH, ADC_PeakVoltageL)
; $$$

; get peak line voltage (upper half-wave)
	CALL	SelectAN2
	GOTO	$+1
; init
; get first sample
	CALL	GetADC_Data
	MOVF	ADC_ResultH,w
	MOVWF	ADC_ResultH_Prev
	MOVF	ADC_ResultL,w
	MOVWF	ADC_ResultL_Prev
	CALL	CalculateADC_Delta
; wait for minimum level
WaitMinU01:
	CLRWDT
	CALL	GetADC_Data
	CALL	CalculateADC_Delta
; copy current result to previous
	MOVF	ADC_ResultH,w
	MOVWF	ADC_ResultH_Prev
	MOVF	ADC_ResultL,w
	MOVWF	ADC_ResultL_Prev
; check delta sign
	BTFSS	ADC_DeltaH,7
	GOTO	WaitMinU_Fin	; positive delta, wait for max.
; 
;	MOVF	ADC_ResultH,w
;	MOVWF	ADC_PeakVoltageUpperH
;	MOVF	ADC_ResultL,w
;	MOVWF	ADC_PeakVoltageUpperL
	GOTO	WaitMinU01
WaitMinU_Fin:
		MOVF	ADC_ResultH,w
		MOVWF	ADC_PeakVoltageUpperH
		MOVF	ADC_ResultL,w
		MOVWF	ADC_PeakVoltageUpperL
; get first sample
	CALL	GetADC_Data
	MOVF	ADC_ResultH,w
	MOVWF	ADC_ResultH_Prev
	MOVF	ADC_ResultL,w
	MOVWF	ADC_ResultL_Prev
	CALL	CalculateADC_Delta
; wait for maximum level
WaitMaxU01:
	CLRWDT
	CALL	GetADC_Data
	CALL	CalculateADC_Delta
; copy current result to previous
	MOVF	ADC_ResultH,w
	MOVWF	ADC_ResultH_Prev
	MOVF	ADC_ResultL,w
	MOVWF	ADC_ResultL_Prev
; check delta sign
	BTFSC	ADC_DeltaH,7
	GOTO	WaitMaxU_Fin	; negative delta, wait for min.
; 
	MOVF	ADC_ResultH,w
	MOVWF	ADC_PeakVoltageUpperH
	MOVF	ADC_ResultL,w
	MOVWF	ADC_PeakVoltageUpperL
	GOTO	WaitMaxU01
WaitMaxU_Fin:
; keep the result (ADC_PeakVoltageH, ADC_PeakVoltageL)

			RETURN

;--------------------------------------------------------------------
; Delta=ADC_Result-ADC_ResultPrev
CalculateADC_Delta:
			MOVF	ADC_ResultH_Prev,w
			SUBWF	ADC_ResultH,w
			MOVWF	ADC_DeltaH
			MOVF	ADC_ResultL_Prev,w
			SUBWF	ADC_ResultL,w
			MOVWF	ADC_DeltaL
			BTFSS	STATUS,C
			DECF	ADC_DeltaH,f
			RETURN

;--------------------------------------------------------------------
Test:
			CALL	DisableOut
			CALL	GreenLED_Off
			CALL	RedLED_Off
			CALL	Delay100ms

			MOVLW	D'10'
			MOVWF	LoopCounter
TestLoop01:
			CALL	RedLED_On
			CALL	Delay100ms
			CALL	GreenLED_On
			CALL	Delay100ms
			CALL	RedLED_Off
			CALL	Delay100ms
			CALL	GreenLED_Off
			CALL	Delay100ms
			DECFSZ	LoopCounter,f
			GOTO	TestLoop01

TestLoop02:
;		BSF	RAMportB,_TX
			CALL	EnableOut
;			CALL	GreenLED_On
;			CALL	RedLED_On
			CALL	Delay1s

		BCF	RAMportB,_TX
			CALL	DisableOut
			CALL	GreenLED_Off
			CALL	RedLED_Off
			CALL	Delay5s

			GOTO	TestLoop02

;			RETURN
;--------------------------------------------------------------------
Delay1s:
			MOVLW	D'10'
			MOVWF	DelayVal03
			GOTO	Delay5s_01
;--------------------------------------------------------------------
Delay5s:
			MOVLW	D'50'
			MOVWF	DelayVal03
Delay5s_01:
			CALL	Delay100ms
			DECFSZ	DelayVal03,f
			GOTO	Delay5s_01

			RETURN

;--------------------------------------------------------------------
GreenLED_Off:
			BCF	RAMportB,_GreenLED_Multi
			GOTO	UpdatePortB
;--------------------------------------------------------------------
GreenLED_On:
			BSF	RAMportB,_GreenLED_Multi
			GOTO	UpdatePortB
;--------------------------------------------------------------------
RedLED_Off:
			BCF	RAMportB,_RedLED_Multi
			GOTO	UpdatePortB
;--------------------------------------------------------------------
RedLED_On:
			BSF	RAMportB,_RedLED_Multi
			GOTO	UpdatePortB

;--------------------------------------------------------------------
EnableOut:
			BSF	RAMportB,_EnableOut
			GOTO	UpdatePortB
;--------------------------------------------------------------------
DisableOut:
			BCF	RAMportB,_EnableOut
			GOTO	UpdatePortB

;--------------------------------------------------------------------
InitSerial:
			BCF	RAMportB,_TX
			GOTO	UpdatePortB

;--------------------------------------------------------------------
ClearAlarm:
			BSF	RAMportB,_NotAlarmOut
			GOTO	UpdatePortB
;--------------------------------------------------------------------
SetAlarm:
			BCF	RAMportB,_NotAlarmOut
			GOTO	UpdatePortB
;--------------------------------------------------------------------
UpdatePortB:
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN

;--------------------------------------------------------------------
CriticalError:
; $$$ todo
			RETURN

;--------------------------------------------------------------------
#include	"delay4.asm"

;--------------------------------------------------------------------
Delay100ms:
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms

			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			GOTO	Delay10ms
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
#include	"eeprom.asm"

;--------------------------------------------------------------------
#include	"ir_const.asm"
#include	"fant_ird.asm"
#include	"fant_irg.asm"

;--------------------------------------------------------------------
#include	"adc819.asm"
;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F819
; Set PORTA to proper operations
				BSF	STATUS,RP0
;				MOVLW	(1<<ADFM)|(1<<PCFG2)|(1<<PCFG1)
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

