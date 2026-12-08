; Date: 2003-0716
;------- Project 'T\Gen400' -------
; Status: OK

#define CLOCK	D'7372800'
#define PIC16F630	1
#define DEBUG	0

#if CLOCK!=D'7372800'
	Error	"Unsupported Clock speed"
#endif

			TITLE	"PROJECT"
			LIST P=16F630

#include <p16f630.inc>        ; processor specific variable definitions
;	__CONFIG _CP & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF
	__CONFIG _CP & _WDT_OFF & _BODEN & _PWRTE_ON & _HS_OSC & _MCLRE_OFF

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
			CALL	PowerupDelay
			CALL	Init
			
#if 0
; test
	MOVLW	(1<<_MinusButton)
	MOVWF	Buttons
aaa:
	CLRWDT
	CALL	ProcessButtons
	GOTO	aaa
#endif
;--------------------------------------------------------------------
WaitForEnable:
			CLRWDT
			BTFSS	PORTC,_PowerupEnable
			GOTO	WaitForEnable

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
; 2304 / 1536 clocks for half of the period
			BTFSS	PORTA,_Enable
			GOTO	Disabled
;--------------------------------------------------------------------
; process period counter here
; Timing: 48
; < begin
; check state
			BTFSC	Flag,_State
			GOTO	PauseState
			NOP
;ActiveState:
			CALL	IncPeriodCounter	; 7
			CALL	OverflowCheck		; 15
			BTFSC	STATUS,Z
			GOTO	ContinueA00
; counter overflow
			BCF	Flag,_EnableGen
; change state to Pause
			BSF	Flag,_State
;
			BCF	RAMportA,_RedLED
		
			CALL	ClearPeriodCounter	; 6
			GOTO	ContinueP01
; set 
ContinueA00:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
ContinueA01:
			MOVLW	HIGH	_ActiveInterval400
			BTFSS	Flag,_Freq400
			MOVLW	HIGH	_ActiveInterval600
			MOVWF	PeriodCounterMaxH
			MOVLW	LOW	_ActiveInterval400
			BTFSS	Flag,_Freq400
			MOVLW	LOW	_ActiveInterval600
			MOVWF	PeriodCounterMaxL
			GOTO	StateRet
;--------------------------------------------------------------------
PauseState:
			CALL	IncPeriodCounter	; 7
			CALL	OverflowCheck
			BTFSC	STATUS,Z
			GOTO	ContinueP00
; counter overflow
			BSF	Flag,_EnableGen
; change state to Active
			BCF	Flag,_State
;
			BSF	RAMportA,_RedLED
			CALL	ClearPeriodCounter	; 6
			GOTO	ContinueA01
; set 
ContinueP00:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
ContinueP01:
			MOVF	PauseIntervalH,w
			MOVWF	PeriodCounterMaxH
			MOVF	PauseIntervalL,w
			MOVWF	PeriodCounterMaxL
			GOTO	$+1
			GOTO	$+1
			GOTO	StateRet
StateRet:
; > end
;--------------------------------------------------------------------
			CALL	ProcessButtons	; 83
;--------------------------------------------------------------------
; process _FreqSelectButton here
; Button check routine
; Timing: 15
; < begin
			BTFSS	PORTA,_FreqSelectButton
			GOTO	ChkFreqButton01
; not pressed
			BCF	Flag,_Pressed
			GOTO	ChkFreqButtonRet02
ChkFreqButton01:
			DECFSZ	FreqButtonCounter,f
			GOTO	ChkFreqButtonRet01
			NOP
; reload FreqButtonCounter
			MOVLW	_ButtonCounter
			MOVWF	FreqButtonCounter

; pressed
; check flag
			BTFSC	Flag,_Pressed
			GOTO	ChkFreqButtonRet00	; ignore long press
; first press detected
			BSF	Flag,_Pressed
; change frequency
			MOVLW	(1<<_Freq400)
			XORWF	Flag,f
			GOTO	ChkFreqButtonRet
ChkFreqButtonRet02:
			NOP
ChkFreqButtonRet01:
			NOP
			GOTO	$+1
			GOTO	$+1
ChkFreqButtonRet00:
			GOTO	$+1
			GOTO	$+1
ChkFreqButtonRet:
; > end
;--------------------------------------------------------------------
; delay 1536-2-48-83-15-3-21-5-2=1357mks
; < begin
			MOVLW	D'135'
			MOVWF	LoopCounter
MainCycle01:
			BTFSS	PORTA,_Enable
			GOTO	Disabled
			BTFSS	PORTA,_Enable
			GOTO	Disabled
			BTFSS	PORTA,_Enable
			GOTO	Disabled
			NOP
			DECFSZ	LoopCounter,f
			GOTO	MainCycle01		; *10
			NOP
			GOTO	$+1
			GOTO	$+1
			NOP
;			GOTO	$+1
;			GOTO	$+1
; > end
			BTFSS	Flag,_Freq400
			GOTO	MainCycle03
			NOP
; 
; if freq=400Hz then do 2304-1536=768 commands
; delay 768mks
; < begin
			MOVLW	D'76'
			MOVWF	LoopCounter
MainCycle02:
			BTFSS	PORTA,_Enable
			GOTO	Disabled
			BTFSS	PORTA,_Enable
			GOTO	Disabled
			BTFSS	PORTA,_Enable
			GOTO	Disabled
			NOP
			DECFSZ	LoopCounter,f
			GOTO	MainCycle02		; *10
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
; > end
MainCycle03:
;--------------------------------------------------------------------
; Timing: 21+5
; < begin
; update LED (on if 400Hz)
			BCF	RAMportA,_GreenLED
			BTFSC	Flag,_Freq400
			BSF	RAMportA,_GreenLED
			MOVF	RAMportA,w
			MOVWF	PORTA
; change output signals
			MOVLW	(1<<_NotOut0)|(1<<_NotOut1)
			IORWF	RAMportC,w
			MOVWF	KeepState
; _Selection=0: Out0=0, Out1=1; _Selection=1: Out0=1, Out1=0
			MOVLW	(1<<_Selection)
			XORWF	Flag,f

			BCF	RAMportC,_NotOut0
			BTFSC	Flag,_Selection
			BSF	RAMportC,_NotOut0
			BSF	RAMportC,_NotOut1
			BTFSC	Flag,_Selection
			BCF	RAMportC,_NotOut1
	MOVLW	(1<<_NotOut0)|(1<<_NotOut1)
	BTFSC	PORTC,_InvertedOutput
	XORWF	RAMportC,f
; disable both outputs
			MOVF	KeepState,w
	BTFSC	PORTC,_InvertedOutput
	XORLW	(1<<_NotOut0)|(1<<_NotOut1)
			MOVWF	PORTC
; update outputs (change polarity)
			MOVF	RAMportC,w
			BTFSC	Flag,_EnableGen
			MOVWF	PORTC
; > end
			GOTO	MainCycle
;--------------------------------------------------------------------
Disabled:
			CLRWDT
; disable outputs
			BSF	RAMportC,_NotOut0
			BSF	RAMportC,_NotOut1
			CALL	UpdatePortC
; turn off red LED
			BCF	RAMportA,_RedLED
			CALL	UpdatePortA
;
			BCF	Flag,_EnableGen

			BTFSS	PORTA,_Enable
			GOTO	Disabled
			GOTO	MainCycle
;--------------------------------------------------------------------
; Timing: 2+8+26+28+19=83
ProcessButtons:
; Process _PlusButtons and _MinusButton here
#if !DEBUG
			CALL	HW_ButtonCheck	; 7
			MOVWF	Buttons
#endif
			BTFSS	Buttons,_PlusButton
			GOTO	ChkPlusButtonRet02
			NOP
			DECFSZ	PlusButtonCounter,f
			GOTO	ChkPlusButtonRet01
			NOP
; reload PlusButtonCounter
			MOVLW	_ButtonCounter
			MOVWF	PlusButtonCounter
; '+'
			INCFSZ	PauseIntervalL_400,f
			GOTO	$+2
			INCF	PauseIntervalH_400,f
; check for maximum allowed
			MOVLW	HIGH	_PauseInterval400_Max
; Compare higher bytes
			SUBWF	PauseIntervalH_400,w
			BTFSS	STATUS,Z
			GOTO	ChkButtonsMaxNZ1
			NOP
; Compare lower bytes
			MOVLW	LOW	_PauseInterval400_Max
			SUBWF	PauseIntervalL_400,w
ChkButtonsMaxNZ:
			BTFSS	STATUS,C
			GOTO	ChkButtonsMaxOK
; param >=max
			MOVLW	HIGH	_PauseInterval400_Max
			MOVWF	PauseIntervalH_400
			MOVLW	LOW	_PauseInterval400_Max
			MOVWF	PauseIntervalL_400

			GOTO	ChkPlusButtonRet
ChkButtonsMaxNZ1:
			GOTO	ChkButtonsMaxNZ
ChkButtonsMaxOK:
			GOTO	$+1
			NOP
			GOTO	ChkPlusButtonRet
ChkPlusButtonRet02:
			GOTO	$+1
			NOP
ChkPlusButtonRet01:
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	ChkButtonsMaxOK
ChkPlusButtonRet:
;--------------------------------------------------------------------
; check '-'
			BTFSS	Buttons,_MinusButton
			GOTO	ChkMinusButtonRet02
			NOP

			DECFSZ	MinusButtonCounter,f
			GOTO	ChkMinusButtonRet01
			NOP
; reload MinusButtonCounter
			MOVLW	_ButtonCounter
			MOVWF	MinusButtonCounter
; '-'
; decrement
			DECF	PauseIntervalL_400,f
			MOVLW	0xFF
			SUBWF	PauseIntervalL_400,w
			BTFSC	STATUS,Z
			DECF	PauseIntervalH_400,f

; check for minimum allowable
			MOVLW	HIGH	_PauseInterval400_Min
; Compare higher bytes
			SUBWF	PauseIntervalH_400,w
			BTFSS	STATUS,Z
			GOTO	ChkButtonsMinNZ1
			NOP
; Compare lower bytes
			MOVLW	LOW	_PauseInterval400_Min
			SUBWF	PauseIntervalL_400,w
ChkButtonsMinNZ:
			BTFSC	STATUS,C
			GOTO	ChkButtonsMinOK
; param <min
			MOVLW	HIGH	_PauseInterval400_Min
			MOVWF	PauseIntervalH_400
			MOVLW	LOW	_PauseInterval400_Min
			MOVWF	PauseIntervalL_400

			GOTO	ChkMinusButtonRet
ChkButtonsMinNZ1:
			GOTO	ChkButtonsMinNZ
ChkButtonsMinOK:
			GOTO	$+1
			NOP
			GOTO	ChkMinusButtonRet
ChkMinusButtonRet02:
			NOP
ChkMinusButtonRet01:
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	ChkButtonsMinOK
ChkMinusButtonRet:
;--------------------------------------------------------------------
; update PauseInterval according to current frequency
			BTFSS	Flag,_Freq400
			GOTO	UpdatePause01
;
			MOVF	PauseIntervalH_400,w
			MOVWF	PauseIntervalH
			MOVF	PauseIntervalL_400,w
			MOVWF	PauseIntervalL
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	UpdatePauseIntervalRet
UpdatePause01:
			MOVF	PauseIntervalH_400,w
			MOVWF	PauseIntervalH
			MOVF	PauseIntervalL_400,w
			MOVWF	PauseIntervalL
; /2
			BCF	STATUS,C
			RRF	PauseIntervalH,f
			RRF	PauseIntervalL,f
			BCF	STATUS,C
			MOVF	PauseIntervalL_400,w
			ADDWF	PauseIntervalL,f
			BTFSC	STATUS,C
			INCF	PauseIntervalH,f
			MOVF	PauseIntervalH_400,w
			ADDWF	PauseIntervalH,f
UpdatePauseIntervalRet:
			RETURN

;--------------------------------------------------------------------
; Timing: 6
ClearPeriodCounter:
			CLRF	PeriodCounterL
			CLRF	PeriodCounterH
			RETURN
;--------------------------------------------------------------------
; Timing: 7
IncPeriodCounter:
			INCFSZ	PeriodCounterL,f
			GOTO	IncPeriodCounter01
			INCF	PeriodCounterH,f
IncPeriodCounter01:
			RETURN
;--------------------------------------------------------------------
; in: PeriodCounterH, PeriodCounterL
; in: PeriodCounterMaxH, PeriodCounterMaxL
; zero flag is set if result is OK
; Timing: 15
OverflowCheck:
; Compare higher bytes
			MOVF	PeriodCounterMaxH,w
			SUBWF	PeriodCounterH,w
			BTFSS	STATUS,Z
			GOTO	OverflowCheckNZ1
			NOP
; Compare lower bytes
			MOVF	PeriodCounterMaxL,w
			SUBWF	PeriodCounterL,w
OverflowCheckNZ:
			BTFSS	STATUS,C
			GOTO	OverflowCheckOK
			NOP
; param >=max
			BCF	STATUS,Z
			RETLW	0x01
OverflowCheckNZ1:
			GOTO	OverflowCheckNZ
OverflowCheckOK:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
PowerupDelay:
			MOVLW	0xFF
			MOVWF	DelayValue
PowerupDelay01:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValue,f
			GOTO	PowerupDelay01

;--------------------------------------------------------------------
Init:
			BCF	Flag,_Pressed
			BSF	Flag,_Freq400

			MOVLW	_ButtonCounter
			MOVWF	PlusButtonCounter
			MOVWF	MinusButtonCounter
			MOVWF	FreqButtonCounter

			BCF	Flag,_State
			CALL	ClearPeriodCounter
;
			MOVLW	HIGH	_PauseInterval400_Min
			MOVWF	PauseIntervalH_400
			MOVLW	LOW	_PauseInterval400_Min
			MOVWF	PauseIntervalL_400
			MOVLW	HIGH	_PauseInterval600_Min
			MOVWF	PauseIntervalH_600
			MOVLW	LOW	_PauseInterval600_Min
			MOVWF	PauseIntervalL_600
			RETURN

;--------------------------------------------------------------------
; Timing: 7
HW_ButtonCheck:
			MOVLW	0xFF
			XORWF	PORTC,w
			ANDLW	(1<<_PlusButton)|(1<<_MinusButton)
; 1 if a button is pressed
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortC:
			MOVWF	RAMportCtemp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	RAMportCtemp,w
			RETURN
			
;--------------------------------------------------------------------
PowerOnInit:
			CLRF	RAMportC
; disable outputs
			BSF	RAMportC,_NotOut0
			BSF	RAMportC,_NotOut1
			CALL	UpdatePortC
			BCF	RAMportA,_RedLED
			BCF	RAMportA,_GreenLED
			CALL	UpdatePortA
#if PIC16F630
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

			CLRF	INTCON

; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON

			CLRF	PIR1
; calibration
;			MOVLW	0xFF	; Maximum frequency
			MOVLW	0x80	; center frequency

			BSF	STATUS,RP0
	        	MOVWF	OSCCAL	& 0x07F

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

