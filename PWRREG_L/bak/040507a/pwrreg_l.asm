; Date: 2004-0506
;------- Project '220VAC 50Hz Power regulator' -------
; Status: 

#define CLOCK	D'4000000'
#define	PIC16F630	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F630

#include <p16f630.inc>        ; processor specific variable definitions
;	__CONFIG _CP & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF
	__CONFIG _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h
			CLRF	PCLATH
			GOTO	Start		; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
#include		"led4to12.asm"

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	DisableOut
#if 1
; TEST
	CALL	LED_Init
aaa:
	CLRWDT
	CALL	LED_Refresh
	GOTO	aaa
#endif
			CALL	LED_Off
			GOTO	Start01

;--------------------------------------------------------------------
Start01:
			CALL	GreenLEDon
#if !DEBUG
; if button is pressed on powerup then wait for it to be released
WaitForButtonOff:
			CLRWDT
			CALL	HW_ButtonCheck
			BTFSC	STATUS,Z
			GOTO	WaitForButtonOff
;--------------------------------------------------------------------
#if 1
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
		INCF	LED_CounterL,w
		BTFSS	STATUS,Z
		GOTO	WaitForButtonOn01
		DECF	LED_CounterH,f
		INCF	LED_CounterH,w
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
#endif
; get power from EEPROM

	MOVLW	D'50'
	MOVWF	PowerLevel
;--------------------------------------------------------------------
#if 1
; calculate pulse length of zero detection circuit
			CLRF	ZeroDetPulseLength
; wait for zero voltage pulse
Calc01:
			BTFSC	PORTA,_NotZeroDet
			GOTO	Calc01
; wait for zero voltage pulse
Calc02:
			BTFSC	PORTA,_NotZeroDet
			GOTO	Calc03			; pulse finished
			INCF	ZeroDetPulseLength,f
			BTFSS	STATUS,Z
			GOTO	CalcError
			CLRWDT
			GOTO	Calc02		; *8 cmd this loop
CalcError:
			MOVLW	D'2'
			MOVWF	ZeroDetPulseLength
Calc03:
; result divide by 2
			BCF	STATUS,C
			RRF	ZeroDetPulseLength,f
; set result is 0x00 then set it to 1
			MOVF	ZeroDetPulseLength,f
			MOVLW	0x01
			BTFSC	STATUS,Z
			MOVWF	ZeroDetPulseLength
#endif

;	GOTO	RegulatingMode
	GOTO	StartingMode
#if 1
;--------------------------------------------------------------------
; If button pressed then smoothly set power from 0 to nominal (PowerLevel)
; if button pressed second time then go to StoppingMode
; if long press then go to RegulatingMode
StartingMode:
			BCF	Flag,_SetPower
			CLRF	SetPowerCounter
StartingModeNoInit:
			CLRF	LED_PowerCounter
; begin with 1%
			MOVLW	D'1'
			MOVWF	PowerLevelS
#if 0
		MOVLW	_ButtonEnable
		MOVWF	ButtonEnableCounter
#endif
		MOVLW	HIGH	_ButtonConfigTimeout
		MOVWF	TimeoutCounterH
		MOVLW	LOW	_ButtonConfigTimeout
		MOVWF	TimeoutCounterL

			BCF	Flag,_ButtonPressed
			BCF	Flag,_PressFlag
StartingMode00:
		CLRWDT
		BCF	Flag,_FirstEntryDone
; keyb processing
; timing: 
; keyb processing
; timing:
		BTFSC	Flag,_PressFlag
		GOTO	ButtonProcPressed
;	
		BTFSS	Flag,_ButtonPressed
		GOTO	StartingCycleB02
; immediate exit
		BTFSC	Flag,_SetPower
		GOTO	StoppingMode	; Start01
; allow smooth powerup
		BSF	Flag,_SetPower
		BSF	Flag,_PressFlag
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
		BTFSS	Flag,_ButtonPressed
		BCF	Flag,_PressFlag
StartingCycleB02:
		BTFSS	Flag,_ButtonPressed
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
		BCF	Flag,_ButtonPressed

; wait for zero voltage pulse
StartingMode01:
			BTFSC	PORTA,_NotZeroDet
			GOTO	StartingMode01
; second check (really needed?)
;			BTFSC	PORTA,_NotZeroDet
;			GOTO	StartingMode01

; smoothly set power if needed
		BTFSS	Flag,_SetPower
		GOTO	StartingModeS01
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
StartingModeS01:
			MOVF	PowerLevelS,w
			CALL	GetTimingValue
			MOVWF	CalibratedDelayValue
; wait for zero voltage pulse to finish
StartingMode02:
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingMode02
; second check (really needed?)
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingMode02
StartingModeC:
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin

			BTFSS	PORTA,_NotButton
			BSF	Flag,_ButtonPressed

			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin

#if 0
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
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
		GOTO	RegulatingMode
;			GOTO	SkipRet
Skip01:
			NOP
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
			NOP
SkipRet01:		NOP
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
SkipRet:
#endif
; reload TimeoutCounter if button released
			MOVLW	HIGH	_ButtonConfigTimeout
			BTFSS	Flag,_ButtonPressed
			MOVWF	TimeoutCounterH
			MOVLW	LOW	_ButtonConfigTimeout
			BTFSS	Flag,_ButtonPressed
			MOVWF	TimeoutCounterL

			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin

			DECF	CalibratedDelayValue,f
			BTFSS	STATUS,Z
			GOTO	StartingMode04
; enable out
			MOVF	RAMportA,w
			IORLW	(1<<_Out)
			MOVWF	PORTA
; do nothing
			GOTO	StartingModeC
StartingMode04:
			BTFSS	PORTA,_NotZeroDet
			GOTO	StartingModeFin
			GOTO	StartingModeC	; 40 commands this cycle

StartingModeFin:
; disable out
			MOVF	RAMportA,w
			ANDLW	(1<<_Out)^0xFF
			MOVWF	PORTA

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

			MOVF	RAMportA,w
			IORLW	(1<<_GreenLED)
			BTFSS	Flag,_LED
			XORLW	(1<<_GreenLED)
			MOVWF	RAMportA
			MOVWF	PORTA

			GOTO	StartingMode00
#endif

#if 1
;--------------------------------------------------------------------
; If button pressed then smoothly set power from nominal (PowerLevel) to zero
; if button pressed second time then switch off (immediately)
; if long press then go to RegulatingMode
StoppingMode:
; turn off power
			CALL	DisableOut
			CALL	GreenLEDoff
			GOTO	WaitForButtonOff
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
			BTFSC	PORTA,_NotZeroDet
			GOTO	RegulatingMode01
; second check (really needed?)
			BTFSC	PORTA,_NotZeroDet
			GOTO	RegulatingMode01

			MOVF	PowerLevel,w
			CALL	GetTimingValue
			MOVWF	CalibratedDelayValue
; wait for zero voltage pulse to finish
RegulatingMode02:
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingMode02
; second check (really needed?)
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingMode02
RegulatingModeC:
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin

			BTFSS	PORTA,_NotButton
			BSF	Flag,_ButtonPressed

			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin

#if 0
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
			BTFSS	PORTA,_NotZeroDet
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
		MOVF	RAMportA,w
		ANDLW	(1<<_Out)^0xFF
		MOVWF	PORTA

			CALL	GreenLEDon
	MOVF	PowerLevel,w
	MOVWF	PowerLevelS
;	CALL	SetEE_PowerData
		CALL	GreenLEDoff
			GOTO	MainMode
;			GOTO	RM_SkipRet
RM_Skip01:
			NOP
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
			NOP
RM_SkipRet01:
			NOP
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
			BTFSS	PORTA,_NotZeroDet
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

			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin

			DECF	CalibratedDelayValue,f
			BTFSS	STATUS,Z
			GOTO	RegulatingMode04
; enable out
			MOVF	RAMportA,w
			IORLW	(1<<_Out)
			MOVWF	PORTA
; do nothing
			GOTO	RegulatingModeC
RegulatingMode04:
			BTFSS	PORTA,_NotZeroDet
			GOTO	RegulatingModeFin
			GOTO	RegulatingModeC	; 40 commands this cycle

RegulatingModeFin:
; disable out
			MOVF	RAMportA,w
			ANDLW	(1<<_Out)^0xFF
			MOVWF	PORTA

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

			MOVF	RAMportA,w
			IORLW	(1<<_GreenLED)
			BTFSS	Flag,_LED
			XORLW	(1<<_GreenLED)
			MOVWF	RAMportA
			MOVWF	PORTA

			GOTO	RegulatingMode00
#if 1
;--------------------------------------------------------------------
; Control power and flash the LED accordingly (PWM max 1 sec)
; Exit to StoppingMode on button press
MainMode:
			CLRF	LED_PowerCounter

			BCF	Flag,_ButtonPressed
			BCF	Flag,_PressFlag
MainMode00:
			CLRWDT
			BCF	Flag,_FirstEntryDone
; check if button pressed then
		BTFSS	Flag,_ButtonPressed
		GOTO	MainMode00x
	CALL	GreenLEDoff
	GOTO	StoppingMode
MainMode00x:

; wait for zero voltage pulse
MainMode01:
			BTFSC	PORTA,_NotZeroDet
			GOTO	MainMode01
; second check (really needed?)
			BTFSC	PORTA,_NotZeroDet
			GOTO	MainMode01

			MOVF	PowerLevel,w
			CALL	GetTimingValue
			MOVWF	CalibratedDelayValue
; wait for zero voltage pulse to finish
MainMode02:
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainMode02
; second check (really needed?)
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainMode02
MainModeC:
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin

			BTFSS	PORTA,_NotButton
			BSF	Flag,_ButtonPressed

			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin

			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin

			DECF	CalibratedDelayValue,f
			BTFSS	STATUS,Z
			GOTO	MainMode04
; enable out
			MOVF	RAMportA,w
			IORLW	(1<<_Out)
			MOVWF	PORTA
; do nothing
			GOTO	MainModeC
MainMode04:
			BTFSS	PORTA,_NotZeroDet
			GOTO	MainModeFin
			GOTO	MainModeC	; 40 commands this cycle

MainModeFin:
; disable out
			MOVF	RAMportA,w
			ANDLW	(1<<_Out)^0xFF
			MOVWF	PORTA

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

			MOVF	RAMportA,w
			IORLW	(1<<_GreenLED)
			BTFSS	Flag,_LED
			XORLW	(1<<_GreenLED)
			MOVWF	RAMportA
			MOVWF	PORTA

			GOTO	MainMode00

#endif

;--------------------------------------------------------------------
MainCycle:
; set which LEDs to light
			MOVLW	B'00000011'
			MOVWF	LED_StateH
			MOVLW	B'00101101'
			MOVWF	LED_StateL
MainCycle01:
			CLRWDT
		  	CALL	LED_Refresh
			GOTO	MainCycle01
;			GOTO	MainCycle

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
; timing: 7 (incl. CALL)
GreenLEDon:
			BSF	RAMportA,_GreenLED
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN
;--------------------------------------------------------------------
; timing: 7 (incl. CALL)
GreenLEDoff:
			BCF	RAMportA,_GreenLED
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN
;--------------------------------------------------------------------
DisableOut:
			BCF	RAMportA,_Out
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if button is pressed
HW_ButtonCheck:
			MOVLW	(1<<_NotButton)
			ANDWF	PORTA,w
			RETURN

;--------------------------------------------------------------------
; in: w=PowerLevel (00..D'100')
GetTimingValue:
		SUBLW	D'100'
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
;#if (TimingTable>>8)!=(TimingTableEnd>>8)
;	Error "Segment Error"
;#endif
		MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
GetTimingValueError:
; align to the nearest xnn00 address
;		org	(($>>8)+1)*D'256'
TimingTable:
		RETLW	D'1'	; 100%

		RETLW	D'16'	; 99%
		RETLW	D'23'	; 98%
		RETLW	D'28'	; 97%
		RETLW	D'32'	; 96%
		RETLW	D'36'	; 95%
		RETLW	D'39'	; 94%
		RETLW	D'43'	; 93%
		RETLW	D'46'	; 92%
		RETLW	D'48'	; 91%
		RETLW	D'51'	; 90%

		RETLW	D'54'
		RETLW	D'56'
		RETLW	D'59'
		RETLW	D'61'
		RETLW	D'63'
		RETLW	D'65'
		RETLW	D'68'
		RETLW	D'70'
		RETLW	D'72'
		RETLW	D'74'

		RETLW	D'76'
		RETLW	D'78'
		RETLW	D'80'
		RETLW	D'81'
		RETLW	D'83'
		RETLW	D'85'
		RETLW	D'87'
		RETLW	D'89'
		RETLW	D'91'
		RETLW	D'92'

		RETLW	D'94'
		RETLW	D'96'
		RETLW	D'97'
		RETLW	D'99'
		RETLW	D'101'
		RETLW	D'102'
		RETLW	D'104'
		RETLW	D'106'
		RETLW	D'107'
		RETLW	D'109'

		RETLW	D'111'
		RETLW	D'112'
		RETLW	D'114'
		RETLW	D'115'
		RETLW	D'117'
		RETLW	D'119'
		RETLW	D'120'
		RETLW	D'122'
		RETLW	D'123'
		RETLW	D'125'
		RETLW	D'127'

		RETLW	D'128'
		RETLW	D'130'
		RETLW	D'131'
		RETLW	D'133'
		RETLW	D'135'
		RETLW	D'136'
		RETLW	D'138'
		RETLW	D'139'
		RETLW	D'141'
		RETLW	D'143'

		RETLW	D'144'
		RETLW	D'146'
		RETLW	D'148'
		RETLW	D'149'
		RETLW	D'151'
		RETLW	D'153'
		RETLW	D'154'
		RETLW	D'156'
		RETLW	D'158'
		RETLW	D'159'

		RETLW	D'161'
		RETLW	D'163'
		RETLW	D'165'
		RETLW	D'167'
		RETLW	D'169'
		RETLW	D'170'
		RETLW	D'172'
		RETLW	D'174'
		RETLW	D'176'
		RETLW	D'178'

		RETLW	D'180'
		RETLW	D'182'
		RETLW	D'185'
		RETLW	D'187'
		RETLW	D'189'
		RETLW	D'191'
		RETLW	D'194'
		RETLW	D'196'
		RETLW	D'199'
		RETLW	D'202'

		RETLW	D'204'
		RETLW	D'207'
		RETLW	D'211'
		RETLW	D'214'
		RETLW	D'218'
		RETLW	D'222'
		RETLW	D'227'
		RETLW	D'234'
		RETLW	D'240'	;.250	; 0%
TimingTableEnd:

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F630
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

			CLRF	INTCON

; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON

			CLRF	PIR1
; frequency calibration
;			MOVLW	0xFF	; Maximum frequency
			MOVLW	0x80	; center frequency

			BSF	STATUS,RP0
	        	MOVWF	OSCCAL & 0x7F

			MOVLW	(1<<NOT_GPPU)|(1<<INTEDG)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			MOVWF	OPTION_REG & 0x7F
			BCF	STATUS,RP0

#endif
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTB
			BCF	STATUS,RP0

			RETURN

;--------------------------------------------------------------------
			END
