; Date: 2003-0614
;------- Project 'T\Gen400' -------
; Status: initial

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
	__CONFIG _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF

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
			CALL	Init
#if DEBUG
; test
	MOVLW	(1<<_MinusButton)
	MOVWF	Buttons
aaa:
	CLRWDT
	CALL	ProcessButtons
	GOTO	aaa
#endif

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
; 2304 / 1536 clocks for half of the period
			BTFSC	PORTA,_Disable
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
		CALL	ProcessButtons	; 82?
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
; delay 1536-34=1502mks
; < begin
			MOVLW	D'149'
			MOVWF	LoopCounter
MainCycle01:
			BTFSC	PORTA,_Disable
			GOTO	Disabled
			BTFSC	PORTA,_Disable
			GOTO	Disabled
			BTFSC	PORTA,_Disable
			GOTO	Disabled
			NOP
			DECFSZ	LoopCounter,f
			GOTO	MainCycle01		; *10
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
; > end
			BTFSS	Flag,_Freq400
			GOTO	MainCycle03
			NOP
; if freq=400Hz then do 2304-1536=768 commands
; delay 768mks
; < begin
			MOVLW	D'76'
			MOVWF	LoopCounter
MainCycle02:
			BTFSC	PORTA,_Disable
			GOTO	Disabled
			BTFSC	PORTA,_Disable
			GOTO	Disabled
			BTFSC	PORTA,_Disable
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
; disable both outputs
			MOVF	KeepState,w
			MOVWF	PORTC
; update outputs (change polarity)
			MOVF	RAMportC,w
	BTFSC	Flag,_EnableGen
			MOVWF	PORTC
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

			BTFSC	PORTA,_Disable
			GOTO	Disabled
			GOTO	MainCycle
;--------------------------------------------------------------------
; Timing:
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
			INCFSZ	PauseIntervalL,f
			GOTO	$+2
			INCF	PauseIntervalH,f
; check for maximum allowed
			MOVLW	HIGH	_PauseInterval400_Max
			BTFSS	Flag,_Freq400
			MOVLW	HIGH	_PauseInterval600_Max
; Compare higher bytes
			SUBWF	PauseIntervalH,w
			BTFSS	STATUS,Z
			GOTO	ChkButtonsMaxNZ1
			NOP
; Compare lower bytes
			MOVLW	LOW	_PauseInterval400_Max
			BTFSS	Flag,_Freq400
			MOVLW	LOW	_PauseInterval600_Max
			SUBWF	PauseIntervalL,w
ChkButtonsMaxNZ:
			BTFSS	STATUS,C
			GOTO	ChkButtonsMaxOK
; param >=max
			MOVLW	HIGH	_PauseInterval400_Max
			BTFSS	Flag,_Freq400
			MOVLW	HIGH	_PauseInterval600_Max
			MOVWF	PauseIntervalH
			MOVLW	LOW	_PauseInterval400_Max
			BTFSS	Flag,_Freq400
			MOVLW	LOW	_PauseInterval600_Max
			MOVWF	PauseIntervalL

			GOTO	ChkPlusButtonRet
ChkButtonsMaxNZ1:
			GOTO	$+1
			GOTO	ChkButtonsMaxNZ
ChkButtonsMaxOK:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	ChkPlusButtonRet
ChkPlusButtonRet01:
			GOTO	$+1
ChkPlusButtonRet02:
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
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
			DECF	PauseIntervalL,f
			MOVLW	0xFF
			SUBWF	PauseIntervalL,w
			BTFSC	STATUS,Z
			DECF	PauseIntervalH,f

; check for minimum allowable
			MOVLW	HIGH	_PauseInterval400_Min
			BTFSS	Flag,_Freq400
			MOVLW	HIGH	_PauseInterval600_Min
; Compare higher bytes
			SUBWF	PauseIntervalH,w
			BTFSS	STATUS,Z
			GOTO	ChkButtonsMinNZ1
			NOP
; Compare lower bytes
			MOVLW	LOW	_PauseInterval400_Min
			BTFSS	Flag,_Freq400
			MOVLW	LOW	_PauseInterval600_Min
			SUBWF	PauseIntervalL,w
ChkButtonsMinNZ:
			BTFSC	STATUS,C
			GOTO	ChkButtonsMinOK
; param <min
			MOVLW	HIGH	_PauseInterval400_Min
			BTFSS	Flag,_Freq400
			MOVLW	HIGH	_PauseInterval600_Min
			MOVWF	PauseIntervalH
			MOVLW	LOW	_PauseInterval400_Min
			BTFSS	Flag,_Freq400
			MOVLW	LOW	_PauseInterval600_Min
			MOVWF	PauseIntervalL

			GOTO	ChkMinusButtonRet
ChkButtonsMinNZ1:
			GOTO	$+1
			GOTO	ChkButtonsMinNZ
ChkButtonsMinOK:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	ChkMinusButtonRet
ChkMinusButtonRet01:
			GOTO	$+1
ChkMinusButtonRet02:
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	ChkButtonsMinOK
ChkMinusButtonRet:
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
		MOVWF	PauseIntervalH
		MOVLW	LOW	_PauseInterval400_Min
		MOVWF	PauseIntervalL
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
