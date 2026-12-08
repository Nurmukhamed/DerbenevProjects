; Date: 2004-1101
;------- Project 'FantAsia AIR conditioner controller' -------
; Status: in progress

#define CLOCK	D'4000000' ;
#define	PIC16F819	1
#define DEBUG	0
#define	LED_DEBUG 0	; turns on red LED (for IR testing only)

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
#if 0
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
aa0:
	CLRWDT
		CALL	VerifyOffCommand
		CALL	VerifyOnCommand
	CALL	VerifyIR_CmdValidity
	BTFSS	STATUS,Z
	GOTO	aa0
	CALL		WriteOnCommandToEE
	GOTO	aa0
#endif
			CALL	StartupLED_Flash

			CALL	ADC_Init
			CALL	SetInitState	; for Branch
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	Branch
			GOTO	MainCycle
#if 0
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
			CALL	GreenLED_Off
			CALL	RedLED_Off

			MOVLW	D'100'
			MOVWF	State	; counter
CriticalError01:
			CALL	RedLED_On
			CALL	Delay100ms
			CALL	RedLED_Off
			CALL	Delay100ms
			GOTO	CriticalError
			DECFSZ	State,w
			GOTO	CriticalError01
; reboot
	GOTO	Start
;			RETURN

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
; Disable Interrupts
			BCF	INTCON,GIE	; Disable all interrupts
; Keep WREG and STATUS register
			MOVWF	KeepW
			MOVF	STATUS,w
			MOVWF	KeepSTATUS
; keep PCLATH
			MOVF	PCLATH,w
			MOVWF	KeepPCLATH
			MOVF	FSR,w
			MOVWF	IntKeepFSR
; keep LED status
			MOVF	RAMportB,w
			MOVWF	KeepLED_Status
			MOVWF	IntRAMportB
; turn off LEDs
		BCF	IntRAMportB,_GreenLED_Multi
		BCF	IntRAMportB,_RedLED_Multi
		MOVF	IntRAMportB,w
		MOVWF	PORTB

			CALL	ReadIR_DataPacket
			MOVWF	IntTemp
; check result (W=0x01 if OK)
			MOVLW	0x01
			SUBWF	IntTemp,w
			BCF	Flag,_IntResult
			BTFSC	STATUS,Z
			BSF	Flag,_IntResult

		BCF	IntRAMportB,_GreenLED_Multi
		BCF	IntRAMportB,_RedLED_Multi
		MOVF	IntRAMportB,w
		MOVWF	PORTB
			CALL	IntDelay10ms
			CALL	IntDelay10ms
; display status (Red or Green LED) if OK or ERROR during IR detection
			BTFSC	Flag,_IntResult
			GOTO	IntHandle01
		BSF	IntRAMportB,_RedLED_Multi
		BCF	IntRAMportB,_GreenLED_Multi
		MOVF	IntRAMportB,w
		MOVWF	PORTB
		GOTO	IntHandle03
IntHandle01:
			BTFSS	Flag,_IntResult
			GOTO	IntHandle02
		BCF	IntRAMportB,_RedLED_Multi
		BSF	IntRAMportB,_GreenLED_Multi
		MOVF	IntRAMportB,w
		MOVWF	PORTB
		GOTO	IntHandle03
IntHandle02:
IntHandle03:
			CALL	IntDelay10ms
			CALL	IntDelay10ms
			CALL	IntDelay10ms
			CALL	IntDelay10ms
			CALL	IntDelay10ms
; turn off LEDs for 10ms
		BCF	IntRAMportB,_RedLED_Multi
		BCF	IntRAMportB,_GreenLED_Multi
		MOVF	IntRAMportB,w
		MOVWF	PORTB
			CALL	IntDelay10ms
			CALL	IntDelay10ms
; restore LED status
			MOVF	KeepLED_Status,w
			MOVWF	RAMportB
			MOVWF	PORTB
; set interrupt complete flag
			BSF 	Flag,_IntComplete
; clear all interrupt flags
			CLRF	INTCON
; restore registers
			MOVF	IntKeepFSR,w
			MOVWF	FSR
; PCLATH
			MOVF	KeepPCLATH,w
			MOVWF	PCLATH

			MOVF	KeepSTATUS,w
			MOVWF	STATUS
			SWAPF	KeepW,f		; restore WREG
			SWAPF	KeepW,w
			RETFIE

;--------------------------------------------------------------------
ReadIR_DataPacket:
			GOTO	GetRawIR_DataNoInit
;--------------------------------------------------------------------
EnableINT0:
; clear IR data buffer
; for 6 bytes
			CLRF	CodeBuffer+0x00
			CLRF	CodeBuffer+0x01
			CLRF	CodeBuffer+0x02
			CLRF	CodeBuffer+0x03
			CLRF	CodeBuffer+0x04
			CLRF	CodeBuffer+0x05

; initialize IR Detection routine
			CALL	GetRawIR_DataInit
; set FALLING EDGE level
			BSF	STATUS,RP0
			BCF	OPTION_REG & 0x7F,INTEDG
			BCF	STATUS,RP0
; clear result flag
			BCF	INTCON,INTE
			BCF	INTCON,INTF
; clear interrupt complete flag
			BCF 	Flag,_IntComplete
; enable INT0 interrupt
			BSF	INTCON,INTE
			BSF	INTCON,GIE
			RETURN
;--------------------------------------------------------------------
#include	"eeprom.asm"
;--------------------------------------------------------------------
#include	"ir_const.asm"
#include	"fant_ird.asm"
#include	"fant_irg.asm"
;--------------------------------------------------------------------
#include	"butt_one.asm"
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

			MOVLW	(1<<NOT_RBPU)	; |(1<<PSA)|(1<<PS0)|(1<<PS1)|(1<<PS2)
			MOVWF	OPTION_REG & 0x7F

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
; Fixed Timing: 14 cycles (Not incl. CALL)
Branch:
			MOVLW	_NumberOfStates
			SUBWF	State,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	BranchError		; C=0 if (-)
			MOVF	State,w
			MOVWF	Offset

			MOVLW	LOW Branch_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Branch_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Branch_Table1:
_Init			EQU	($-Branch_Table1)	; 0x00
			GOTO	InitState		; 0
_CheckOutStatus		EQU	($-Branch_Table1)	; 
			GOTO	CheckOutStatus		;
_WaitAfterPowerOn	EQU	($-Branch_Table1)	; 
			GOTO	WaitAfterPowerOn	; 
_OperationalMode	EQU	($-Branch_Table1)	;
			GOTO	OperationalMode		;
_ActivateOut		EQU	($-Branch_Table1)	;
			GOTO	ActivateOut		;
_DeactivateOut		EQU	($-Branch_Table1)	;
			GOTO	DeactivateOut		;
_ConfigMode01		EQU	($-Branch_Table1)	;
			GOTO	ConfigMode01
_ConfigMode02		EQU	($-Branch_Table1)	;
			GOTO	ConfigMode02
_AlarmMode		EQU	($-Branch_Table1)	;
			GOTO	AlarmMode
BranchTable1_End	EQU	$
_NumberOfStates		EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
			MOVLW	_BranchError	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
SetInitState:
			MOVLW	_Init
;			GOTO	SetState
;--------------------------------------------------------------------
SetState:
			MOVWF	State
			RETURN
;--------------------------------------------------------------------
InitState:
		CALL	RedLED_Off
		CALL	GreenLED_Off
			MOVLW	_CheckOutStatus
			CALL	SetState
;		CALL	EnableINT0
			RETURN
;--------------------------------------------------------------------
CheckOutStatus:
#if 1
		CALL	GetOnOffStatus
		BTFSS	STATUS,Z
		GOTO	CheckOutStatusR01
; currently OFF, turn off output
			MOVLW	_DeactivateOut
			CALL	SetState
			GOTO	CheckOutStatusRet
CheckOutStatusR01:
; currently ON, turn on output
; turn on relay
			CALL	EnableOut
			CALL	WaitAfterPowerOnInit
; change state
			MOVLW	_WaitAfterPowerOn
			CALL	SetState
			GOTO	CheckOutStatusRet
#endif
#if 0
; check interrupt result
		BTFSS	Flag,_IntComplete
		GOTO	CheckOutStatus01
; check results
		CALL	VerifyOnCommand
		BTFSS	STATUS,Z
		GOTO	CheckOutStatus01a
		MOVLW	_ActivateOut
		CALL	SetState
		GOTO	CheckOutStatusRet
CheckOutStatus01a:
		CALL	VerifyOffCommand
		BTFSS	STATUS,Z
		GOTO	CheckOutStatus01b
		MOVLW	_DeactivateOut
		CALL	SetState
		GOTO	CheckOutStatusRet
CheckOutStatus01b:
; current interrupt finished, enable next one
		CALL	EnableINT0
		GOTO	CheckOutStatus01f
CheckOutStatus01:
; check if Interrupt disabled and _IntComplete flag clear then re-enable IR interrupt
		BTFSC	INTCON,INTE
		GOTO	CheckOutStatus01f
		BTFSC	Flag,_IntComplete
		GOTO	CheckOutStatus01f
		CALL	EnableINT0
CheckOutStatus01f:
#endif
#if 0
; read Device Status from EEPROM
			CALL	GetOnOffStatus
			BTFSS	STATUS,Z
			GOTO	CheckOutStatusOn	; ON
; OFF
; go to OperationalMode
			CALL	OperationalModeInit
			MOVLW	_OperationalMode
			CALL	SetState
			GOTO	CheckOutStatusRet
CheckOutStatusOn:
			CALL	EnableOut
		CALL	GreenLED_On
			CALL	WaitAfterPowerOn
#endif
; $$$
; go to OperationalMode
			CALL	OperationalModeInit
			MOVLW	_OperationalMode
			CALL	SetState
CheckOutStatusRet:
			RETURN
;--------------------------------------------------------------------
WaitAfterPowerOnInit:
; initialize variables
			BCF	Flag,_LED_Flash
			MOVLW	D'10'		; D'60' for 1 minute
			MOVWF	PowerupCounter
			RETURN
;--------------------------------------------------------------------
WaitAfterPowerOn:
			CALL	RedLED_Off
			CALL	Delay1s
			MOVLW	(1<<_LED_Flash)
			XORWF	Flag,f
			BTFSC	Flag,_LED_Flash
			CALL	GreenLED_On
			BTFSS	Flag,_LED_Flash
			CALL	GreenLED_Off
			DECF	PowerupCounter,f
			BTFSS	STATUS,Z
			GOTO	WaitAfterPowerOnRet
; change state
			MOVLW	_ActivateOut
			CALL	SetState
;			GOTO	WaitAfterPowerOnRet
WaitAfterPowerOnRet:
			RETURN
;--------------------------------------------------------------------
OperationalModeInit:
			CALL	InitButton
			BCF	Flag,_ButtonFlag
		CALL	EnableINT0
			RETURN
;--------------------------------------------------------------------
OperationalMode:
; check button
		CALL	CheckButton
; wait for button 0 to be pressed
			BTFSS	Button0_Flags,_ButtonCurrentlyPressed
			GOTO	OperationalModeB02
		CALL	GreenLED_On
		CALL	RedLED_Off

		BCF	Flag,_ButtonFlag
; light Yellow if long press
		BTFSS	Button0_Flags,_ButtonTimeout
		GOTO	OperationalModeB02
; disable toggling ON/OFF on long press
	BSF	Flag,_ButtonFlag

		CALL	RedLED_On
		CALL	GreenLED_On
; change state
			MOVLW	_ConfigMode01
			CALL	SetState
			GOTO	OperationalModeRet
OperationalModeB02:
; wait for button to be released
			BTFSS	Button0_Flags,_ButtonReleased
			GOTO	OperationalModeB01fin
	BTFSC	Flag,_ButtonFlag
	GOTO	OperationalModeB03
	BSF	Flag,_ButtonFlag
; toggle ON/OFF status on button release
#if 1
		CALL	GetOnOffStatus
		BTFSS	STATUS,Z
		GOTO	OperationalModeT01
; currently OFF, set to on
		MOVLW	_ActivateOut
		CALL	SetState
		GOTO	OperationalModeRet
OperationalModeT01:
; currently ON, set to off
		MOVLW	_DeactivateOut
		CALL	SetState
		GOTO	OperationalModeRet
#else
		MOVLW	(1<<_EnableOut)
		XORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	PORTB
#endif
OperationalModeB03:
; light none if released
		CALL	RedLED_Off
		CALL	GreenLED_Off
OperationalModeB01fin:
;

; check interrupt result
		BTFSS	Flag,_IntComplete
		GOTO	OperationalMode01
; check results
#if 0
		CALL	WriteOnCommandToEE

;	CLRF	INTCON
	CALL	GreenLED_Off
	CALL	RedLED_On
	CALL	Delay1s
#endif
		CALL	VerifyOffCommand
		BTFSS	STATUS,Z
		GOTO	OperationalMode01a
		MOVLW	_DeactivateOut
		CALL	SetState
		GOTO	OperationalModeRet
OperationalMode01a:
		CALL	VerifyOnCommand
		BTFSS	STATUS,Z
		GOTO	OperationalMode01b
		MOVLW	_ActivateOut
		CALL	SetState
		GOTO	OperationalModeRet
OperationalMode01b:
; current interrupt finished, enable next one
		CALL	EnableINT0
		GOTO	OperationalMode01f
OperationalMode01:
#if 0
; check if Interrupt disabled and _IntComplete flag clear then re-enable IR interrupt
		BTFSC	INTCON,INTE
		GOTO	OperationalMode01f
		BTFSC	Flag,_IntComplete
		GOTO	OperationalMode01f
		CALL	EnableINT0
#endif
OperationalMode01f:

OperationalModeRet:
			RETURN
;--------------------------------------------------------------------
ActivateOut:
; Set Yellow LED light
		CALL	GreenLED_On
		CALL	RedLED_On
; turn on output
		CALL	EnableOut
; update status in EEPROM
		CALL	SetStatusToOn
;LoopHere:
		CALL	CheckLineCurrent
; $$$ 
; wait for the device to start
		CALL	Delay1s
		CALL	Delay1s
		CALL	Delay1s
		CALL	Delay1s
		CALL	Delay1s
;
		CALL	SendIR_OnCommand
#if 0
; TEST
; $$$


	MOVLW	0x55
	MOVWF	CodeBuffer+0x00
	MOVF	ADC_PeakCurrentH,w
	MOVWF	CodeBuffer+0x01
	MOVF	ADC_PeakCurrentL,w
	MOVWF	CodeBuffer+0x02
	MOVLW	0x00
;	MOVF	ADC_PeakVoltageUpperH,w
	MOVWF	CodeBuffer+0x03
;	MOVF	ADC_PeakVoltageUpperL,w
	MOVLW	0x00
;	MOVLW	ADC_PeakCurrentH,w
	MOVWF	CodeBuffer+0x04
	MOVLW	0x00
;	MOVF	ADC_PeakCurrentL,w
	MOVWF	CodeBuffer+0x05
		CALL	GreenLED_On
	CALL	SendIR_DataPack
		CALL	GreenLED_Off
	CALL	Delay1s
	GOTO	LoopHere
#endif

; change state
			CALL	OperationalModeInit
			MOVLW	_OperationalMode
			CALL	SetState
			RETURN
;--------------------------------------------------------------------
; in: EE_OnCommand (in EEPROM) - 6 bytes
; mod: CodeBuffer - 6 bytes
SendIR_OnCommand:
; initialize
			MOVLW	EE_OnCommand
			MOVWF	EE_Address

			MOVLW	D'6'
			MOVWF	Counter

			MOVLW	CodeBuffer
			MOVWF	FSR
; read command data from EEPROM to CodeBuffer
SendIR_OnCommand01:
			CALL	EE_Read
;			MOVF	EE_Data,w
			MOVWF	INDF
			INCF	FSR,f
			INCF	EE_Address,f
			DECFSZ	Counter,f
			GOTO	SendIR_OnCommand01
; send command
			CALL	SendIR_DataPack
			RETURN
;--------------------------------------------------------------------
DeactivateOut:
; Set no LED light
		CALL	GreenLED_Off
		CALL	RedLED_Off
; turn off output
		CALL	DisableOut
; update status in EEPROM
		CALL	SetStatusToOff
; change state
			CALL	OperationalModeInit
			MOVLW	_OperationalMode
			CALL	SetState
			RETURN
;--------------------------------------------------------------------
ConfigMode01:
; check button
		CALL	CheckButton
; wait for button 0 to be pressed
			BTFSS	Button0_Flags,_ButtonCurrentlyPressed
			GOTO	ConfigMode01_B02
; check if button was pressed before (from previous state)
		BTFSC	Flag,_ButtonFlag
		GOTO	ConfigMode01_B01fin
; set flag
	BSF	Flag,_ButtonFlag
; loght Green when pressed
		CALL	GreenLED_On
		CALL	RedLED_Off
; light Yellow if long press
			BTFSS	Button0_Flags,_ButtonTimeout
			GOTO	ConfigMode01_B01
; disable toggling ON/OFF on long press
;	BSF	Flag,_ButtonFlag
		CALL	RedLED_On
		CALL	GreenLED_On
; exit from this state
ConfigMode01_q:
; change state
			MOVLW	_OperationalMode
			CALL	SetState
			GOTO	ConfigMode01_Ret
; short press, change state
ConfigMode01_B01:
			GOTO	ConfigMode01_q
ConfigMode01_B02:
; not pressed
		BCF	Flag,_ButtonFlag
			GOTO	ConfigMode01_B01fin
ConfigMode01_B01fin:
;

; check interrupt result
		BTFSS	Flag,_IntComplete
		GOTO	ConfigMode01_01
; check results
		CALL	VerifyIR_CmdValidity
		BTFSS	STATUS,Z
		GOTO	ConfigMode01_01a
; write cmd data to EEPROM
		CALL	WriteOnCommandToEE
	CALL	RedLED_On
	CALL	GreenLED_Off
	CALL	Delay1s
	CALL	RedLED_On
	CALL	GreenLED_On
; current interrupt finished, enable next one
		CALL	EnableINT0
; change state
ConfigMode01_B03:
			MOVLW	_ConfigMode02
			CALL	SetState
			GOTO	ConfigMode01_Ret
ConfigMode01_01a:
	CALL	GreenLED_On
	CALL	RedLED_On
ConfigMode01_01b:
; current interrupt finished, enable next one
		CALL	EnableINT0
		GOTO	ConfigMode01_01f
ConfigMode01_01:
#if 0
; check if Interrupt disabled and _IntComplete flag clear then re-enable IR interrupt
		BTFSC	INTCON,INTE
		GOTO	ConfigMode01_01f
		BTFSC	Flag,_IntComplete
		GOTO	ConfigMode01_01f
		CALL	EnableINT0
#endif
ConfigMode01_01f:

ConfigMode01_Ret:
			RETURN
;--------------------------------------------------------------------
ConfigMode02:
; check button
		CALL	CheckButton
; wait for button 0 to be pressed
			BTFSS	Button0_Flags,_ButtonCurrentlyPressed
			GOTO	ConfigMode02_B02
; check if button was pressed before (from previous state)
		BTFSC	Flag,_ButtonFlag
		GOTO	ConfigMode02_B01fin
; set flag
	BSF	Flag,_ButtonFlag
; loght Green when pressed
		CALL	GreenLED_On
		CALL	RedLED_Off
; light Yellow if long press
			BTFSS	Button0_Flags,_ButtonTimeout
			GOTO	ConfigMode02_B01
; disable toggling ON/OFF on long press
;	BSF	Flag,_ButtonFlag
		CALL	RedLED_On
		CALL	GreenLED_On
; exit from this state
ConfigMode02_q:
; change state
			MOVLW	_OperationalMode
			CALL	SetState
			GOTO	ConfigMode02_Ret
; short press, change state
ConfigMode02_B01:
			GOTO	ConfigMode02_q
ConfigMode02_B02:
; not pressed
		BCF	Flag,_ButtonFlag
			GOTO	ConfigMode02_B01fin
ConfigMode02_B01fin:
;

; check interrupt result
		BTFSS	Flag,_IntComplete
		GOTO	ConfigMode02_01
; check results
		CALL	VerifyIR_CmdValidity
		BTFSS	STATUS,Z
		GOTO	ConfigMode02_01a
; write cmd data to EEPROM
		CALL	WriteOffCommandToEE
	CALL	RedLED_On
	CALL	GreenLED_Off
	CALL	Delay1s
	CALL	RedLED_On
	CALL	GreenLED_On
; current interrupt finished, enable next one
		CALL	EnableINT0
; change state
ConfigMode02_B03:
			CALL	OperationalModeInit
			MOVLW	_OperationalMode
			CALL	SetState
			GOTO	ConfigMode02_Ret
ConfigMode02_01a:
	CALL	GreenLED_On
	CALL	RedLED_On
ConfigMode02_01b:
; current interrupt finished, enable next one
		CALL	EnableINT0
		GOTO	ConfigMode02_01f
ConfigMode02_01:
#if 0
; check if Interrupt disabled and _IntComplete flag clear then re-enable IR interrupt
		BTFSC	INTCON,INTE
		GOTO	ConfigMode01_01f
		BTFSC	Flag,_IntComplete
		GOTO	ConfigMode01_01f
		CALL	EnableINT0
#endif
ConfigMode02_01f:

ConfigMode02_Ret:
			RETURN
;--------------------------------------------------------------------
AlarmMode:
			RETURN
;--------------------------------------------------------------------
; out: ADC_PeakCurrentH, ADC_PeakCurrentL
CheckLineCurrent:
			CALL	GetLineCurrent
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK
VerifyIR_CmdValidity:
			MOVF	CodeBuffer+0x00,w
			BTFSC	STATUS,Z
			GOTO	VerifyIR_CmdValidityNone
; calculate checksum
			MOVF	CodeBuffer+0x00,w
			XORWF	CodeBuffer+0x01,w
			XORWF	CodeBuffer+0x02,w
			XORWF	CodeBuffer+0x03,w
			BTFSS	STATUS,Z
			GOTO	VerifyIR_CmdValidityNone
			BSF	STATUS,Z
			RETLW	0x00
VerifyIR_CmdValidityNone:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; in: CodeBuffer[+0x00..+0x05]
WriteOffCommandToEE:
			MOVLW	EE_OffCommand
			MOVWF	EE_Address
			GOTO	WriteCommandToEE_01
;--------------------------------------------------------------------
; in: CodeBuffer[+0x00..+0x05]
WriteOnCommandToEE:
			MOVLW	EE_OnCommand
			MOVWF	EE_Address
WriteCommandToEE_01:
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

		INCF	EE_Address,f
		MOVLW	0xBC
		MOVWF	EE_Data
		CALL	EE_Write
			RETURN

;--------------------------------------------------------------------
; in: CodeBuffer[+0x00..+0x05]
; out: zero flag is set if "ON" IR command verified
VerifyOnCommand:
			MOVLW	EE_OnCommand
			MOVWF	EE_Address
			CALL	EE_Read
			SUBWF	CodeBuffer+0x00,w
			BTFSS	STATUS,Z
			GOTO	VerifyOnCommand_NA	; not verified

			INCF	EE_Address,f
			CALL	EE_Read
			SUBWF	CodeBuffer+0x01,w
			BTFSS	STATUS,Z
			GOTO	VerifyOnCommand_NA	; not verified

			INCF	EE_Address,f
			CALL	EE_Read
			SUBWF	CodeBuffer+0x02,w
			BTFSS	STATUS,Z
			GOTO	VerifyOnCommand_NA	; not verified

			INCF	EE_Address,f
			CALL	EE_Read
			SUBWF	CodeBuffer+0x03,w
			BTFSS	STATUS,Z
			GOTO	VerifyOnCommand_NA	; not verified

			INCF	EE_Address,f
			CALL	EE_Read
			SUBWF	CodeBuffer+0x04,w
			BTFSS	STATUS,Z
			GOTO	VerifyOnCommand_NA	; not verified

			INCF	EE_Address,f
			CALL	EE_Read
			SUBWF	CodeBuffer+0x05,w
			BTFSS	STATUS,Z
			GOTO	VerifyOnCommand_NA	; not verified
#if 0
; $$$ HARD-CODED for now, modify later for EEPROM
; Check if we have 'on' signal (0xF7,0x08,0xE1,0x1E,0x54,0xAB)
			MOVLW	0xF7
			SUBWF	CodeBuffer+0x00,w
			BTFSS	STATUS,Z
			GOTO	VerifyOnCommand_NA	; not verified
			MOVLW	0x08
			SUBWF	CodeBuffer+0x01,w
			BTFSS	STATUS,Z
			GOTO	VerifyOnCommand_NA	; not verified
			MOVLW	0xE1
			SUBWF	CodeBuffer+0x02,w
			BTFSS	STATUS,Z
			GOTO	VerifyOnCommand_NA	; not verified
			MOVLW	0x1E
			SUBWF	CodeBuffer+0x03,w
			BTFSS	STATUS,Z
			GOTO	VerifyOnCommand_NA	; not verified
			MOVLW	0x54
			SUBWF	CodeBuffer+0x04,w
			BTFSS	STATUS,Z
			GOTO	VerifyOnCommand_NA	; not verified
			MOVLW	0xAB
			SUBWF	CodeBuffer+0x05,w
			BTFSS	STATUS,Z
			GOTO	VerifyOnCommand_NA	; not verified
#endif
; verified
			BSF	STATUS,Z
			RETLW	0x00
VerifyOnCommand_NA:
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
; in: CodeBuffer[+0x00..+0x05]
; out: zero flag is set if "OFF" IR command verified
VerifyOffCommand:
			MOVLW	EE_OffCommand
			MOVWF	EE_Address
			CALL	EE_Read
			SUBWF	CodeBuffer+0x00,w
			BTFSS	STATUS,Z
			GOTO	VerifyOffCommand_NA	; not verified

			INCF	EE_Address,f
			CALL	EE_Read
			SUBWF	CodeBuffer+0x01,w
			BTFSS	STATUS,Z
			GOTO	VerifyOffCommand_NA	; not verified

			INCF	EE_Address,f
			CALL	EE_Read
			SUBWF	CodeBuffer+0x02,w
			BTFSS	STATUS,Z
			GOTO	VerifyOffCommand_NA	; not verified

			INCF	EE_Address,f
			CALL	EE_Read
			SUBWF	CodeBuffer+0x03,w
			BTFSS	STATUS,Z
			GOTO	VerifyOffCommand_NA	; not verified

			INCF	EE_Address,f
			CALL	EE_Read
			SUBWF	CodeBuffer+0x04,w
			BTFSS	STATUS,Z
			GOTO	VerifyOffCommand_NA	; not verified

			INCF	EE_Address,f
			CALL	EE_Read
			SUBWF	CodeBuffer+0x05,w
			BTFSS	STATUS,Z
			GOTO	VerifyOffCommand_NA	; not verified
#if 0
; Check if we have 'off' signal (0xF7,0x08,0xF1,0x0E,0x54,0xAB)
			MOVLW	0xF7
			SUBWF	CodeBuffer+0x00,w
			BTFSS	STATUS,Z
			GOTO	VerifyOffCommand_NA	; not verified
			MOVLW	0x08
			SUBWF	CodeBuffer+0x01,w
			BTFSS	STATUS,Z
			GOTO	VerifyOffCommand_NA	; not verified
			MOVLW	0xF1
			SUBWF	CodeBuffer+0x02,w
			BTFSS	STATUS,Z
			GOTO	VerifyOffCommand_NA	; not verified
			MOVLW	0x0E
			SUBWF	CodeBuffer+0x03,w
			BTFSS	STATUS,Z
			GOTO	VerifyOffCommand_NA	; not verified
			MOVLW	0x54
			SUBWF	CodeBuffer+0x04,w
			BTFSS	STATUS,Z
			GOTO	VerifyOffCommand_NA	; not verified
			MOVLW	0xAB
			SUBWF	CodeBuffer+0x05,w
			BTFSS	STATUS,Z
			GOTO	VerifyOffCommand_NA	; not verified
#endif
; verified
			BSF	STATUS,Z
			RETLW	0x00
VerifyOffCommand_NA:
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
StartupLED_Flash:		
			CALL	RedLED_Off
			CALL	GreenLED_Off
			CALL	Delay1s
			CALL	RedLED_On
			CALL	Delay1s
			CALL	GreenLED_On
			CALL	Delay1s
			CALL	RedLED_Off
			CALL	Delay1s
			CALL	GreenLED_Off
			CALL	Delay1s
			RETURN

;--------------------------------------------------------------------
			END

