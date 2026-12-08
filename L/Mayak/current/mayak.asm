; Date: 2003-0516 Rev. A
; <PWM power regulator>
; Status: somewhat functional

; Schematics: N/A

#define PIC12F675	0


#define CLOCK	D'4000000'
#define DEBUG	0

;			TITLE	""

#if PIC12F675
		LIST P=12F675
#include <p12f675.inc>        ; processor specific variable definitions
; bandgap values should be read from the actual PIC
;	__CONFIG (0x01<<D'12')|0x1FF & _CP_OFF & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF
	__CONFIG  _CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _XT_OSC & _MCLRE_OFF
;	__CONFIG  _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _INTRC_OSC_CLKOUT & _MCLRE_OFF
#else
		LIST P=12F629
#include <p12f629.inc>        ; processor specific variable definitions
	__CONFIG  _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF

#endif
			INCLUDE	"Ram.asm"
			INCLUDE	"Pins.asm"
			INCLUDE "Const.asm"
;--------------------------------------------------------------------

			ORG	0000h
			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	GreenLEDoff
			CALL	PowerupDelay
;	MOVLW	D'50'
;	MOVWF	PowerLevel
;		CALL	GetEE_PowerData

;		CALL	MeasureFrequency

Start00:
			CALL	GreenLEDon
;WaitForButtonOff:
;		CLRWDT
;		CALL	HW_ButtonCheck
;		BTFSC	STATUS,Z
;		GOTO	WaitForButtonOff
;			CALL	GreenLEDoff
#if 0
; wait for button (on) and flash the LED during that time
		BSF	Flag,_LED
		MOVLW	HIGH	_LED_CounterOn
		MOVWF	LED_CounterH
		MOVLW	LOW	_LED_CounterOn
		MOVWF	LED_CounterL
		CALL	GreenLEDon
WaitForButtonOn:
		CLRWDT
		CALL	HW_ButtonCheck
		BTFSC	STATUS,Z
		GOTO	WaitForButtonExit

		DECF	LED_CounterL,f
		MOVLW	0xFF
		SUBWF	LED_CounterL,w
		BTFSS	STATUS,Z
		GOTO	WaitForButtonOn01
		DECF	LED_CounterH,f
		MOVLW	0xFF
		SUBWF	LED_CounterH,w
		BTFSS	STATUS,Z
		GOTO	WaitForButtonOn01
; reload counter and change LED flag
		MOVLW	(1<<_LED)
		XORWF	Flag,f
		BTFSC	Flag,_LED
		CALL	GreenLEDon
		BTFSS	Flag,_LED
		CALL	GreenLEDoff

		MOVLW	HIGH	_LED_CounterOn
		BTFSS	Flag,_LED
		MOVLW	HIGH	_LED_CounterOff
		MOVWF	LED_CounterH
		MOVLW	LOW	_LED_CounterOn
		BTFSS	Flag,_LED
		MOVLW	LOW	_LED_CounterOff
		MOVWF	LED_CounterL
WaitForButtonOn01:
		GOTO	WaitForButtonOn
WaitForButtonExit:
#endif
; get power from EEPROM
; $$$
	MOVLW	D'100'
	MOVWF	PowerLevel

		BSF	Flag,_SetPower

;	GOTO	RegulatingMode
	GOTO	MainMode

#if 1
;--------------------------------------------------------------------
; If button pressed then smoothly set power from 0 to nominal (PowerLevel)
; if button pressed second time then switch off (immediately)
; if long press then go to RegulatingMode
MainMode:
	nop
;;			BCF	Flag,_SetPower
			CLRF	SetPowerCounter
MainModeNoInit:
			CLRF	LED_PowerCounter
			CLRF	PowerLevelS
#if 0
		MOVLW	_ButtonEnable
		MOVWF	ButtonEnableCounter
#endif
		MOVLW	HIGH	_ButtonConfigTimeout
		MOVWF	TimeoutCounterH
		MOVLW	LOW	_ButtonConfigTimeout
		MOVWF	TimeoutCounterL

	GOTO	$+1
;;			BCF	Flag,_ButtonPressed
;;			BCF	Flag,_PressFlag
MainMode00:
		CLRWDT
		BCF	Flag,_FirstEntryDone
; keyb processing
; timing: 
; keyb processing
; timing:
	GOTO	$+1
;;		BTFSC	Flag,_PressFlag
;;		GOTO	ButtonProcPressed
;	
	nop
;;		BTFSS	Flag,_ButtonPressed
		GOTO	MainCycleB02
; immediate exit
		BTFSC	Flag,_SetPower
		GOTO	Start00
; allow smooth powerup
		BSF	Flag,_SetPower
	nop
;;		BSF	Flag,_PressFlag
		GOTO	ButtonProcRet02
ButtonProcRet00:
		NOP
ButtonProcRet01:
		NOP
ButtonProcRet02:
		GOTO	$+1
		GOTO	$+1
		GOTO	ButtonProcRet
ButtonProcPressed:
;;		BTFSS	Flag,_ButtonPressed
		BCF	Flag,_PressFlag
MainCycleB02:
;;		BTFSS	Flag,_ButtonPressed
		GOTO	ButtonProcRet00
; check for long press
#if 0
		DECF	ButtonEnableCounter,f
		MOVLW	0xFF
		SUBWF	ButtonEnableCounter,w
		BTFSS	STATUS,Z
		GOTO	ButtonProcRet01		;
		MOVLW	_ButtonEnable
		MOVWF	ButtonEnableCounter
#endif
; $$$
ButtonProcRet:
	NOP
;;		BCF	Flag,_ButtonPressed

; wait for zero voltage pulse
MainMode01:
			BTFSC	GPIO,_AC_In
			GOTO	MainMode01
; second check (really needed?)
			BTFSC	GPIO,_AC_In
			GOTO	MainMode01

; smoothly set power if needed
		BTFSS	Flag,_SetPower
		GOTO	MainModeS01
#if 1
	INCF	SetPowerCounter,f
	MOVLW	D'4'	; delay
	SUBWF	SetPowerCounter,w
	BTFSC	STATUS,C
	CLRF	SetPowerCounter		; PowerCounter>=NN
	MOVF	SetPowerCounter,f
	BTFSC	STATUS,Z
#endif
	INCF	PowerLevelS,f
		INCF	PowerLevel,w
		SUBWF	PowerLevelS,w
		BTFSC	STATUS,C
		DECF	PowerLevelS,f	; PowerLevelS>=PowerLevel+1
MainModeS01:
			MOVF	PowerLevelS,w
			CALL	GetTimingValue
			MOVWF	CalibratedDelayValue
; wait for zero voltage pulse to finish
MainMode02:
			BTFSS	GPIO,_AC_In
			GOTO	MainMode02
; second check (really needed?)
			BTFSS	GPIO,_AC_In
			GOTO	MainMode02
MainModeC:
			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin
			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin

	goto	$+1
;;			BTFSS	GPIO,_Button
;;			BSF	Flag,_ButtonPressed

			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin

#if 0
			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin
			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin
			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin
			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin
			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin
			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin
			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin
#else
			BTFSC	Flag,_FirstEntryDone
			GOTO	Skip01
			BSF	Flag,_FirstEntryDone
			DECF	TimeoutCounterL,f
			MOVLW	0xFF
			SUBWF	TimeoutCounterL,w
			BTFSS	STATUS,Z
			GOTO	SkipRet01
			DECF	TimeoutCounterH,f
			MOVLW	0xFF
			SUBWF	TimeoutCounterH,w
			BTFSS	STATUS,Z
			GOTO	SkipRet
; timeout occured
			CALL	GreenLEDoff
		GOTO	OnMode
;			GOTO	SkipRet
Skip01:
			NOP
			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin
			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin
			NOP
SkipRet01:		NOP
			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin
			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin
SkipRet:
#endif
; reload TimeoutCounter if button released
			MOVLW	HIGH	_ButtonConfigTimeout
			BTFSS	Flag,_ButtonPressed
			MOVWF	TimeoutCounterH
			MOVLW	LOW	_ButtonConfigTimeout
			BTFSS	Flag,_ButtonPressed
			MOVWF	TimeoutCounterL

			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin
			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin

			DECF	CalibratedDelayValue,f
			BTFSS	STATUS,Z
			GOTO	MainMode04
; enable out
			MOVF	RAM_GPIO,w
			IORLW	(1<<_Out)
			MOVWF	GPIO
; do nothing
			GOTO	MainModeC
MainMode04:
			BTFSS	GPIO,_AC_In
			GOTO	MainModeFin
			GOTO	MainModeC	; 40 commands this cycle

MainModeFin:
; disable out
			MOVF	RAM_GPIO,w
			ANDLW	(1<<_Out)^0xFF
			MOVWF	GPIO

; update the LED (PWM with period 1 sec) according to PowerLevel
; timing: 16
			INCF	LED_PowerCounter,f
			MOVLW	D'100'
			SUBWF	LED_PowerCounter,w
			BTFSC	STATUS,C
			CLRF	LED_PowerCounter
			MOVF	PowerLevel,w
			SUBWF	LED_PowerCounter,w
			BCF	Flag,_LED
			BTFSS	STATUS,C
			BSF	Flag,_LED

			MOVF	RAM_GPIO,w
			IORLW	(1<<_GreenLED)
			BTFSS	Flag,_LED
			XORLW	(1<<_GreenLED)
			MOVWF	RAM_GPIO
			MOVWF	GPIO

			GOTO	MainMode00
#endif
;--------------------------------------------------------------------
OnMode:
			MOVF	RAM_GPIO,w
			IORLW	(1<<_GreenLED)|(1<<_Out)
			MOVWF	GPIO
;			CALL	Delay1sec
;			CALL	Delay1sec
			CALL	Delay1sec

			GOTO	OffMode
			
;--------------------------------------------------------------------
OffMode:
			MOVF	RAM_GPIO,w
			ANDLW	((1<<_GreenLED)|(1<<_Out))^0xFF
			MOVWF	GPIO

			CALL	Delay1sec
			CALL	Delay1sec
			CALL	Delay1sec
			CALL	Delay1sec
			CALL	Delay1sec
			CALL	Delay1sec
			CALL	Delay1sec
			CALL	Delay1sec
			CALL	Delay1sec
			CALL	Delay1sec

	MOVLW	D'100'
	MOVWF	PowerLevel

		BSF	Flag,_SetPower

			GOTO	MainMode			
;--------------------------------------------------------------------
Delay1sec:
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms

			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms

			RETURN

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
			CALL	Delay10ms
			RETURN

;--------------------------------------------------------------------
#if CLOCK==D'4000000'
; 10000 =83*120+36+2+2
Delay10ms:
			MOVLW	D'83'
			MOVWF	DelayVal01
Delay10ms01:
			MOVLW	D'11'
			MOVWF	DelayVal02
Delay10ms02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	DelayVal02,f
			GOTO	Delay10ms02
			NOP
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal01,f
			GOTO	Delay10ms01
; 36
			MOVLW	D'8'
			MOVWF	DelayVal02
Delay10ms03:
			CLRWDT
			DECFSZ	DelayVal02,f
			GOTO	Delay10ms03
			NOP
			GOTO	$+1
			RETURN
#else
	ERROR	"Unsupported clock value
#endif

;--------------------------------------------------------------------
; Control power and flash the LED accordingly (PWM max 1 sec)
; Exit to MainMode on (inactive) timeout
RegulatingMode:
			CLRF	LED_PowerCounter

			MOVLW	_ButtonEnable
			MOVWF	ButtonEnableCounter

			MOVLW	HIGH	_ButtonInactiveTimeout
			MOVWF	TimeoutCounterH
			MOVLW	LOW	_ButtonInactiveTimeout
			MOVWF	TimeoutCounterL

			BCF	Flag,_ButtonPressed
			BCF	Flag,_PressFlag
RegulatingMode00:
			CLRWDT
			BCF	Flag,_FirstEntryDone
; keyb processing
; timing: 
; keyb processing
; timing: 17+7
		BTFSC	Flag,_PressFlag
		GOTO	RM_ButtonProcPressed
;	
		BTFSS	Flag,_ButtonPressed
		GOTO	RegulatingModeB02
; change direction
	MOVLW	(1<<_Direction)
	XORWF	Flag,f
	BSF	Flag,_PressFlag
	GOTO	RM_ButtonProcRet01
RM_ButtonProcRet00:
	NOP
RM_ButtonProcRet01:
	NOP
	GOTO	$+1
	GOTO	$+1
	GOTO	RM_ButtonProcRet
RM_ButtonProcPressed:
	BTFSS	Flag,_ButtonPressed
	BCF	Flag,_PressFlag
RegulatingModeB02:
	BTFSS	Flag,_ButtonPressed
	GOTO	RM_ButtonProcRet00
;MainCycleA01:
#if 1
	DECF	ButtonEnableCounter,f
	MOVLW	0xFF
	SUBWF	ButtonEnableCounter,w
	BTFSS	STATUS,Z
	GOTO	RM_ButtonProcRet01		;
	MOVLW	_ButtonEnable
	MOVWF	ButtonEnableCounter
#endif
	BTFSS	Flag,_Direction
	GOTO	RM_IncPwr
; Dec PWR
	DECF	PowerLevel,f
	MOVLW	0xFF
	SUBWF	PowerLevel,w
	BTFSC	STATUS,Z
	CLRF	PowerLevel
	GOTO	RM_ButtonProcRet
RM_IncPwr:
	INCF	PowerLevel,f
	MOVLW	D'100'+1
	SUBWF	PowerLevel,w
	BTFSC	STATUS,Z
	DECF	PowerLevel,f
RM_ButtonProcRet:
	BCF	Flag,_ButtonPressed

; wait for zero voltage pulse
RegulatingMode01:
			BTFSC	GPIO,_AC_In
			GOTO	RegulatingMode01
; second check (really needed?)
			BTFSC	GPIO,_AC_In
			GOTO	RegulatingMode01

			MOVF	PowerLevel,w
			CALL	GetTimingValue
			MOVWF	CalibratedDelayValue
; wait for zero voltage pulse to finish
RegulatingMode02:
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingMode02
; second check (really needed?)
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingMode02
RegulatingModeC:
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin

			BTFSS	GPIO,_Button
			BSF	Flag,_ButtonPressed

			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin

#if 0
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin
#else
			BTFSC	Flag,_FirstEntryDone
			GOTO	RM_Skip01
			BSF	Flag,_FirstEntryDone
			DECF	TimeoutCounterL,f
			MOVLW	0xFF
			SUBWF	TimeoutCounterL,w
			BTFSS	STATUS,Z
			GOTO	RM_SkipRet01
			DECF	TimeoutCounterH,f
			MOVLW	0xFF
			SUBWF	TimeoutCounterH,w
			BTFSS	STATUS,Z
			GOTO	RM_SkipRet
; timeout occured
; disable out
		MOVF	RAM_GPIO,w
		ANDLW	(1<<_Out)^0xFF
		MOVWF	GPIO

			CALL	GreenLEDon
	MOVF	PowerLevel,w
	MOVWF	PowerLevelS
	CALL	SetEE_PowerData
		CALL	GreenLEDoff
	GOTO	MainModeNoInit
;			GOTO	MainMode
;			GOTO	RM_SkipRet
RM_Skip01:
			NOP
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin
			NOP
RM_SkipRet01:
			NOP
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin
RM_SkipRet:
#endif
; reload TimeoutCounter if button pressed
			MOVLW	HIGH	_ButtonInactiveTimeout
			BTFSC	Flag,_ButtonPressed
			MOVWF	TimeoutCounterH
			MOVLW	LOW	_ButtonInactiveTimeout
			BTFSC	Flag,_ButtonPressed
			MOVWF	TimeoutCounterL

			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin

			DECF	CalibratedDelayValue,f
			BTFSS	STATUS,Z
			GOTO	RegulatingMode04
; enable out
			MOVF	RAM_GPIO,w
			IORLW	(1<<_Out)
			MOVWF	GPIO
; do nothing
			GOTO	RegulatingModeC
RegulatingMode04:
			BTFSS	GPIO,_AC_In
			GOTO	RegulatingModeFin
			GOTO	RegulatingModeC	; 40 commands this cycle

RegulatingModeFin:
; disable out
			MOVF	RAM_GPIO,w
			ANDLW	(1<<_Out)^0xFF
			MOVWF	GPIO

; update the LED (PWM with period 1 sec) according to PowerLevel
; timing: 16
			INCF	LED_PowerCounter,f
			MOVLW	D'100'
			SUBWF	LED_PowerCounter,w
			BTFSC	STATUS,C
			CLRF	LED_PowerCounter
			MOVF	PowerLevel,w
			SUBWF	LED_PowerCounter,w
			BCF	Flag,_LED
			BTFSS	STATUS,C
			BSF	Flag,_LED

			MOVF	RAM_GPIO,w
			IORLW	(1<<_GreenLED)
			BTFSS	Flag,_LED
			XORLW	(1<<_GreenLED)
			MOVWF	RAM_GPIO
			MOVWF	GPIO

			GOTO	RegulatingMode00
;--------------------------------------------------------------------
#if 0
		MOVLW	0x00
		MOVWF	EE_Address
		MOVF	FreqCounterA_H,w
		MOVWF	EE_Data
		CALL	EE_Write
		INCF	EE_Address,f
		MOVF	FreqCounterA_L,w
		MOVWF	EE_Data
		CALL	EE_Write
		INCF	EE_Address,f

		MOVF	FreqCounterB_H,w
		MOVWF	EE_Data
		CALL	EE_Write
		INCF	EE_Address,f
		MOVF	FreqCounterB_L,w
		MOVWF	EE_Data
		CALL	EE_Write
		INCF	EE_Address,f

	CALL	GreenLEDon
A:
	CLRWDT
	GOTO	A

; TEST
; in: EE_Address, EE_Data
	CALL	ChangeOnOffStatus
	CALL	GreenLEDon
AAA:
	CLRWDT
	GOTO	AAA
		MOVLW	0x00
		MOVWF	EE_Address
		MOVLW	0xA5
		MOVWF	EE_Data
		CALL	EE_Write
		INCF	EE_Address,f
		MOVLW	0xB6
		MOVWF	EE_Data
		CALL	EE_Write
		GOTO	CriticalError
#endif

MainCycleA:
			CLRWDT
		CALL	HW_ButtonCheck
		BCF	Flag,_ButtonPressed
		BTFSC	STATUS,Z
		BSF	Flag,_ButtonPressed

		BTFSC	Flag,_ButtonPressed
		CALL	GreenLEDon
		BTFSS	Flag,_ButtonPressed
		CALL	GreenLEDoff

		BTFSC	Flag,_ButtonPressed
		CALL	EnableOut
		BTFSS	Flag,_ButtonPressed
		CALL	DisableOut
			GOTO	MainCycleA

#if 0
;--------------------------------------------------------------------
; Flash the green LED according to PowerLevel 
; the more power the higher flash frequency
; Timing: 18
FlashGreenLED:
		MOVF	PowerLevel,f
		BTFSS	STATUS,Z
		GOTO	FlashGreenLED1
; if PowerLevel=0
; off
		BCF	RAM_GPIO,_GreenLED
		MOVF	RAM_GPIO,w
		MOVWF	GPIO
		NOP
FlashGreenLED2:
		NOP
		GOTO	$+1
		GOTO	$+1
		GOTO	FlashGreenLED_Ret
FlashGreenLED1:
		DECFSZ	FlashGreenLED_Counter,f
		GOTO	FlashGreenLED2

		MOVLW	D'100'+1
		MOVWF	FlashGreenLED_Counter
		MOVF	PowerLevel,w
		SUBWF	FlashGreenLED_Counter,f
		
		MOVLW	1<<_GreenLED
		XORWF	RAM_GPIO,f
		MOVF	RAM_GPIO,w
		MOVWF	GPIO
FlashGreenLED_Ret:
		RETURN
#endif

;--------------------------------------------------------------------
MeasureFrequency:
			CLRWDT
			CLRF	FreqCounterA_H
			CLRF	FreqCounterA_L
			CLRF	FreqCounterB_H
			CLRF	FreqCounterB_L
			BCF	Flag,_Finish
;--------------- first half-period -------------------
; wait for zero voltage
MeasureFrequency01:
			BTFSC	GPIO,_AC_In
			GOTO	MeasureFrequency01
; wait for zero voltage pulse to finish
MeasureFrequency02:
			BTFSS	GPIO,_AC_In
			GOTO	MeasureFrequency02
; cycle: 12 commands
MeasureFrequencyC:
			BTFSS	GPIO,_AC_In
			GOTO	MeasureFrequency03
			BTFSS	Flag,_Finish
			GOTO	MeasureFrequency03a
; finished
			GOTO	MeasureFrequencyFin
MeasureFrequency03:
			BSF	Flag,_Finish
			NOP
MeasureFrequency03a:
; increment counter
			INCF	FreqCounterA_L,f
			BTFSC	STATUS,Z
			INCF	FreqCounterA_H,f
			BTFSC	STATUS,Z
			GOTO	FreqCriticalError
			GOTO	MeasureFrequencyC
MeasureFrequencyFin:
;--------------- second half-period -------------------
			BCF	Flag,_Finish
; wait for zero voltage
MeasureFrequency011:
			BTFSC	GPIO,_AC_In
			GOTO	MeasureFrequency011
; wait for zero voltage pulse to finish
MeasureFrequency021:
			BTFSS	GPIO,_AC_In
			GOTO	MeasureFrequency021
; cycle: 12 commands
MeasureFrequencyC1:
			BTFSS	GPIO,_AC_In
			GOTO	MeasureFrequency031
			BTFSS	Flag,_Finish
			GOTO	MeasureFrequency03a1
; finished
			GOTO	MeasureFrequencyFin1
MeasureFrequency031:
			BSF	Flag,_Finish
			NOP
MeasureFrequency03a1:
; increment counter
			INCF	FreqCounterB_L,f
			BTFSC	STATUS,Z
			INCF	FreqCounterB_H,f
			BTFSC	STATUS,Z
			GOTO	FreqCriticalError
			GOTO	MeasureFrequencyC1
MeasureFrequencyFin1:
			RETURN

;--------------------------------------------------------------------
GreenLEDon:
			MOVWF	RAM_GPIOtemp
			BSF	RAM_GPIO,_GreenLED
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			MOVF	RAM_GPIOtemp,w
			RETURN
;--------------------------------------------------------------------
GreenLEDoff:
			MOVWF	RAM_GPIOtemp
			BCF	RAM_GPIO,_GreenLED
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			MOVF	RAM_GPIOtemp,w
			RETURN

;--------------------------------------------------------------------
EnableOut:
			MOVWF	RAM_GPIOtemp
			BSF	RAM_GPIO,_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			MOVF	RAM_GPIOtemp,w
			RETURN
;--------------------------------------------------------------------
DisableOut:
			MOVWF	RAM_GPIOtemp
			BCF	RAM_GPIO,_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			MOVF	RAM_GPIOtemp,w
			RETURN

;--------------------------------------------------------------------
EE_RangeError:
			GOTO	CriticalError
;--------------------------------------------------------------------
EE_WriteError:
			GOTO	CriticalError
;--------------------------------------------------------------------
FreqCriticalError:
			GOTO	CriticalError
;--------------------------------------------------------------------
CriticalError:
CriticalError01:
			CLRWDT
			CALL	DisableOut
			CALL	GreenLEDon
			CALL	Delay100ms
			CALL	GreenLEDoff
			CALL	Delay100ms
			CALL	GreenLEDon
			CALL	Delay100ms
			CALL	GreenLEDoff
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			GOTO	CriticalError01

#if CLOCK==D'4000000'
; 1 command=1mks
Delay10mks:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			RETURN
#else
	ERROR	"Unsupported clock value"
#endif
Delay100mks:
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			GOTO	Delay10mks

_Delay100ms		EQU	D'1000'

; appx 100ms
#if 0
Delay100ms:
			MOVLW	HIGH	_Delay100ms
			MOVWF	DelayValH
			MOVLW	LOW	_Delay100ms
			MOVWF	DelayValL
Delay100ms02:
			CALL	Delay100mks
			DECF	DelayValL,f
			MOVLW	0xFF
			SUBWF	DelayValL,w
			BTFSS	STATUS,Z
			GOTO	Delay100ms02
			DECF	DelayValH,f
			MOVLW	0xFF
			SUBWF	DelayValH,w
			BTFSS	STATUS,Z
			GOTO	Delay100ms02
			RETURN
#endif

;--------------------------------------------------------------------
; 1 second delay
PowerupDelay:
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms

			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			GOTO	Delay100ms

;--------------------------------------------------------------------
; out: zero flag is set if button is pressed
HW_ButtonCheck:
			MOVLW	(1<<_Button)
			ANDWF	GPIO,w
			RETURN

;--------------------------------------------------------------------
; Write PowerLevel to EEPROM
SetEE_PowerData:
; verify checksum
			MOVLW	EE_ChecksumH
			MOVWF	EE_Address
			CALL	EE_Read
			MOVLW	HIGH	_EE_Checksum
			SUBWF	EE_Data,w
			BTFSS	STATUS,Z
			CALL	EE_Init
; read values from EEPROM
			MOVLW	EE_Ptr
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	Ptr
; verify range
			MOVLW	_EE_PowerDataLength
			SUBWF	Ptr,w
			BTFSC	STATUS,C
			GOTO	PtrRangeError
; update counter
			MOVLW	EE_PowerDataArea
			ADDWF	Ptr,w
			ADDWF	Ptr,w
			ADDLW	EE_WriteCounter
			MOVWF	EE_Address
			CALL	EE_Read
			INCF	EE_Data,f
			CALL	EE_Write
; verify if we used current location 256 times
			MOVF	EE_Data,w
			BTFSS	STATUS,Z
			GOTO	SetEE_PowerData01
; increment Ptr
			INCF	Ptr,f
			MOVLW	_EE_PowerDataLength
			SUBWF	Ptr,w
			BTFSC	STATUS,C
			CLRF	Ptr		; Ptr>=nn

			MOVLW	EE_Ptr
			MOVWF	EE_Address
			MOVF	Ptr,w
			MOVWF	EE_Data
			CALL	EE_Write
; reset EE_WriteCounter to zero
			MOVLW	EE_PowerDataArea+EE_WriteCounter
			ADDWF	Ptr,w
			ADDWF	Ptr,w
			MOVWF	EE_Address
			MOVLW	0x00
			MOVWF	EE_Data
			CALL	EE_Write
SetEE_PowerData01:
; write power data
			MOVLW	EE_PowerDataArea+EE_PowerData
			ADDWF	Ptr,w
			ADDWF	Ptr,w
			MOVWF	EE_Address
			MOVF	PowerLevel,w
			MOVWF	EE_Data
			CALL	EE_Write
; read power
			MOVLW	EE_PowerDataArea
			ADDWF	Ptr,w
			ADDWF	Ptr,w
			ADDLW	EE_PowerData
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	PowerLevel
			RETURN

;--------------------------------------------------------------------
; Read PowerLevel from EEPROM
GetEE_PowerData:
; verify checksum
			MOVLW	EE_ChecksumH
			MOVWF	EE_Address
			CALL	EE_Read
			MOVLW	HIGH	_EE_Checksum
			SUBWF	EE_Data,w
			BTFSS	STATUS,Z
			CALL	EE_Init
; read values from EEPROM
			MOVLW	EE_Ptr
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	Ptr
; verify range
			MOVLW	_EE_PowerDataLength
			SUBWF	Ptr,w
			BTFSC	STATUS,C
			GOTO	PtrRangeError
; read power
			MOVLW	EE_PowerDataArea
			ADDWF	Ptr,w
			ADDWF	Ptr,w
			ADDLW	EE_PowerData
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	PowerLevel
			RETURN
;--------------------------------------------------------------------
PtrRangeError:
			GOTO	CriticalError

;--------------------------------------------------------------------
EE_Init:
; initialize pointer and set checksum
; renew checksum
			MOVLW	EE_Ptr
			MOVWF	EE_Address
			MOVLW	0x00
			MOVWF	EE_Data
			CALL	EE_Write

			MOVLW	EE_ChecksumH
			MOVWF	EE_Address
			MOVLW	HIGH	_EE_Checksum
			MOVWF	EE_Data
			CALL	EE_Write

			MOVLW	EE_ChecksumL
			MOVWF	EE_Address
			MOVLW	LOW	_EE_Checksum
			MOVWF	EE_Data
			CALL	EE_Write
; reset EE_WriteCounter to zero
			MOVLW	EE_PowerDataArea+EE_WriteCounter
			MOVWF	EE_Address
			MOVLW	0x00
			MOVWF	EE_Data
			CALL	EE_Write
; set initial power data to zero
			MOVLW	EE_PowerDataArea+EE_PowerData
			MOVWF	EE_Address
			MOVLW	0x00
			MOVWF	EE_Data
			CALL	EE_Write

			RETURN

;--------------------------------------------------------------------
; in: EE_Address, EE_Data
; for PIC12F675
EE_Write:
; range check
		MOVLW	0x80		; EEPROM capacity
		SUBWF	EE_Address,w
		BTFSC	STATUS,C
		GOTO	EE_RangeError

; load address and data
			MOVF	EE_Address,w
			BSF	STATUS,RP0
			MOVWF	EEADR
			BCF	STATUS,RP0

			MOVF	EE_Data,w
			BSF	STATUS,RP0
			MOVWF	EEDATA
			BCF	STATUS,RP0
; write procedure
			BSF	STATUS,RP0
			BSF	EECON1,WREN	; enable write
;			BCF	INTCON,GIE	; disable int
			MOVLW	0x55
			MOVWF	EECON2
			MOVLW	0xAA
			MOVWF	EECON2
			BSF	EECON1,WR
;			BSF	INTCON,GIE	; enable int

; wait for WRITE to complete
EE_WriteW:
			CLRWDT
			BTFSC	EECON1,WR	; check if write complete
			GOTO	EE_WriteW
; clear interrupt flag
			BCF	STATUS,RP0
			BCF	PIR1,EEIF
			BSF	STATUS,RP0
			BCF	EECON1,WREN	; disable write
			BCF	STATUS,RP0
; verify written data
			BSF	STATUS,RP0
			MOVF	EEDATA,w
			BSF	EECON1,RD
			XORWF	EEDATA,w
			BTFSS	STATUS,Z
			GOTO	EE_WriteError
			BCF	STATUS,RP0
			RETURN

;--------------------------------------------------------------------
EE_Read:
			MOVF	EE_Address,w
			BSF	STATUS,RP0	; bank 1
			MOVWF	EEADR
			BSF	EECON1,RD
			MOVF	EEDATA,w
			BCF	STATUS,RP0	; bank 0
			MOVWF	EE_Data
			RETURN

;--------------------------------------------------------------------
; modify EEROM (EE_PowerArea)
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
; in: w=PowerLevel (00..D'100')
GetTimingValue:
		SUBLW	.100
		MOVWF	Offset
		
		MOVF	Offset,w		; check for range
		SUBLW	TimingTableEnd-TimingTable-1
		BTFSS	STATUS,C
		GOTO	GetTimingValueError		;C=0 if (-)

		MOVLW	LOW TimingTable		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH TimingTable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH

		MOVF	Offset,w
#if (TimingTable>>8)!=(TimingTableEnd>>8)
	Error "Segment Error"
#endif
		MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
GetTimingValueError:

; align to the nearest xnn00 address
		org	(($>>8)+1)*D'256'
TimingTable:
		RETLW	.1
		RETLW	.16
		RETLW	.23
		RETLW	.28
		RETLW	.32
		RETLW	.36
		RETLW	.39
		RETLW	.43
		RETLW	.46
		RETLW	.48
		RETLW	.51

		RETLW	.54
		RETLW	.56
		RETLW	.59
		RETLW	.61
		RETLW	.63
		RETLW	.65
		RETLW	.68
		RETLW	.70
		RETLW	.72
		RETLW	.74

		RETLW	.76
		RETLW	.78
		RETLW	.80
		RETLW	.81
		RETLW	.83
		RETLW	.85
		RETLW	.87
		RETLW	.89
		RETLW	.91
		RETLW	.92

		RETLW	.94
		RETLW	.96
		RETLW	.97
		RETLW	.99
		RETLW	.101
		RETLW	.102
		RETLW	.104
		RETLW	.106
		RETLW	.107
		RETLW	.109

		RETLW	.111
		RETLW	.112
		RETLW	.114
		RETLW	.115
		RETLW	.117
		RETLW	.119
		RETLW	.120
		RETLW	.122
		RETLW	.123
		RETLW	.125
		RETLW	.127

		RETLW	.128
		RETLW	.130
		RETLW	.131
		RETLW	.133
		RETLW	.135
		RETLW	.136
		RETLW	.138
		RETLW	.139
		RETLW	.141
		RETLW	.143

		RETLW	.144
		RETLW	.146
		RETLW	.148
		RETLW	.149
		RETLW	.151
		RETLW	.153
		RETLW	.154
		RETLW	.156
		RETLW	.158
		RETLW	.159

		RETLW	.161
		RETLW	.163
		RETLW	.165
		RETLW	.167
		RETLW	.169
		RETLW	.170
		RETLW	.172
		RETLW	.174
		RETLW	.176
		RETLW	.178

		RETLW	.180
		RETLW	.182
		RETLW	.185
		RETLW	.187
		RETLW	.189
		RETLW	.191
		RETLW	.194
		RETLW	.196
		RETLW	.199
		RETLW	.202

		RETLW	.204
		RETLW	.207
		RETLW	.211
		RETLW	.214
		RETLW	.218
		RETLW	.222
		RETLW	.227
		RETLW	.234
		RETLW	.250
TimingTableEnd:

;--------------------------------------------------------------------
PowerOnInit:
			MOVLW	0x00
			MOVWF	RAM_GPIO
			MOVWF	GPIO

; turn off comparators (use digital I/O)
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
#if PIC12F675
; set GPIO to digital operations
			MOVLW	((1<<ANS3)|(1<<ANS2)|(1<<ANS1)|(1<<ANS0))^0xFF
			ANDWF	ANSEL,f
#endif
			MOVLW	_Init_GPIO
			MOVWF	GPIO	;TRISIO		; Set data direction for GPIO
			BCF	STATUS,RP0
; set interrupt values
;			BCF	INTCON,GIE
			CLRF	INTCON
			CLRWDT
			BSF	STATUS,RP0
			MOVLW	(1<<NOT_GPPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<T0SE)
			MOVWF	OPTION_REG & 0x7F	; OPTION_REG
			BCF	STATUS,RP0

			RETURN
;--------------------------------------------------------------------

			END

		MOVLW	D'10'	; NN
		SUBWF	AA,w
		BTFSS	STATUS,C
		GOTO	A01	; AA<NN
; AA>=NN
		NOP	
A01:

