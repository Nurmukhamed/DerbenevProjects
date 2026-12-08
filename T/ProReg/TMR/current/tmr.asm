; Date: 2003-0723
;------- Project 'T\ProReg\Tmr' -------
; Status: initial

#define CLOCK	D'32768'
#define	PIC12F629	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=12F629
#include <p12f629.inc>        ; processor specific variable definitions
	__CONFIG  _CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _LP_OSC & _MCLRE_OFF

#include		"ram.asm"
#include		"pins.asm"
#include		 "const.asm"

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
; init variables
			CALL	InitLED_Timing
			CALL	ClearElapsedTime
			CALL	SetOutTimeout
; start from here
			GOTO	MainCycle01a
;--------------------------------------------------------------------
; 100ms this cycle (819.2 commands @ 32768Hz OSC)
MainCycle:
			CLRWDT
; Delay714
			MOVLW	D'71'
			MOVWF	DelayCounter
MainCycle000:
; check StartEnable signal
			BTFSC	GPIO,_Start
			GOTO	MainCycle02
			BTFSC	GPIO,_Start
			GOTO	MainCycle02
			BTFSC	GPIO,_Start
			GOTO	MainCycle02
			NOP
			DECFSZ	DelayCounter,f
			GOTO	MainCycle000	; *10
			NOP
			GOTO	$+1
; check port (timing)
			CALL	SetOutTimeout	; 18
; check start
			BTFSC	GPIO,_Start
			GOTO	MainCycle02	; start detected

			CALL	IncElapsedTime	; 7
			CALL	TimeoutCheck	; 11
			IORLW	0x00
			BTFSS	STATUS,Z
			GOTO	MainCycle01	; timeout not reached
; timeout occured - reset output and clear LED
MainCycle01a:
			CLRWDT
			BCF	RAM_GPIO,_Out
			BCF	RAM_GPIO,_GreenLED
			CALL	UpdateGPIO
; wait for next Start signal
			BTFSC	GPIO,_Start
			GOTO	MainCycle02	; start detected
			GOTO	MainCycle01a
; 
MainCycle01:
; timing correction (9/10 clocks) adjusts to +2 during 10 cycles
			INCF	RT_AdjustCounter,f
			MOVLW	D'10'
			SUBWF	RT_AdjustCounter,w
			BTFSC	STATUS,Z
			CLRF	RT_AdjustCounter

			MOVLW	D'2'	; 2 of 10 are +1
			SUBWF	RT_AdjustCounter,w
			BTFSS	STATUS,C
			GOTO	$+1	;

; active state
; < Timing: 43
			DECF	LED_TimingCounterL,f
			INCF	LED_TimingCounterL,w
			BTFSS	STATUS,Z
			GOTO	MainCycle00La
			DECF	LED_TimingCounterH,f
			INCF	LED_TimingCounterH,w
			BTFSS	STATUS,Z
			GOTO	MainCycle00Lb
; change out status
			MOVLW	(1<<_GreenLED)
			XORWF	RAM_GPIO,f
; reload counter accordingly
			CALL	InitLED_Timing	; 31
			GOTO	MainCycle00Lc
MainCycle00La:
			GOTO	$+1
			GOTO	$+1
MainCycle00Lb:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
MainCycle00Lc:
; >
; check Start signal
			BTFSC	GPIO,_Start
			GOTO	MainCycle02

			CALL	UpdateGPIO
			GOTO	MainCycle	; MainCycle02
; input active, output active, LED is ON
MainCycle02:
			CLRWDT
 			BSF	RAM_GPIO,_GreenLED
			BSF	RAM_GPIO,_Out
			CALL	UpdateGPIO
; check Start signal to be LOW (inactive)
			BTFSC	GPIO,_Start
			GOTO	MainCycle02
; init variables
			CALL	InitLED_Timing	; 31
			CALL	ClearElapsedTime
			CALL	SetOutTimeout
;MainCycle02:
			GOTO	MainCycle

;--------------------------------------------------------------------
PowerupDelay:
			MOVLW	0xFF
			MOVWF	DelayValue
PowerupDelay01:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValue,f
			GOTO	PowerupDelay01
			RETURN

;--------------------------------------------------------------------
; Timing: 31
InitLED_Timing:
			BCF	Flag,_Success
			BTFSC	GPIO,_TimeSetting
			BSF	Flag,_Success
; High
			MOVLW	HIGH	_LED_OnTime05
			BTFSC	Flag,_Success
			MOVLW	HIGH	_LED_OnTime10
			MOVWF	LED_TimeCounterOn

			MOVLW	HIGH	_LED_OffTime05
			BTFSC	Flag,_Success
			MOVLW	HIGH	_LED_OffTime10
			MOVWF	LED_TimeCounterOff

			MOVF	LED_TimeCounterOn,w
			BTFSS	RAM_GPIO,_GreenLED
			MOVF	LED_TimeCounterOff,w
			MOVWF	LED_TimingCounterH
; Low
			MOVLW	LOW	_LED_OnTime05
			BTFSC	Flag,_Success
			MOVLW	LOW	_LED_OnTime10
			MOVWF	LED_TimeCounterOn

			MOVLW	LOW	_LED_OffTime05
			BTFSC	Flag,_Success
			MOVLW	LOW	_LED_OffTime10
			MOVWF	LED_TimeCounterOff

			MOVF	LED_TimeCounterOn,w
			BTFSS	RAM_GPIO,_GreenLED
			MOVF	LED_TimeCounterOff,w
			MOVWF	LED_TimingCounterL
			RETURN

;--------------------------------------------------------------------
; Timing: 6
UpdateGPIO:
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			RETURN
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
; Timing: 18
; set timing in accordance with GPIO,_TimeSetting
SetOutTimeout:
			BCF	Flag,_Success
			BTFSC	GPIO,_TimeSetting
			BSF	Flag,_Success

			BTFSS	Flag,_Success
			CALL	SetTimeout05min
			BTFSC	Flag,_Success
			CALL	SetTimeout10min
			RETURN

;--------------------------------------------------------------------
; Timing: 8
SetTimeout05min:
			MOVLW	HIGH	_Timeout05min
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout05min
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
; Timing: 8
SetTimeout10min:
			MOVLW	HIGH	_Timeout10min
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout10min
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
; Timing: 6
ClearElapsedTime:
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 7
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCF	ElapsedTimeH,f
IE0:
			RETLW	0x00

;--------------------------------------------------------------------
; Timing: 11
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare higher bytes
			MOVF	TimeoutH,W		;
			SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			RETLW	0x01			; Timeout hasn't been reached
			RETLW	0x00
Cmpr_notz:
			NOP
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			RETLW	0x01			; Timeout hasn't been reached
; If ElapsedTime>Timeout Value then we're here
			RETLW	0x00

;--------------------------------------------------------------------
PowerOnInit:
#if PIC12F629
			MOVLW	0x00
			MOVWF	RAM_GPIO
			MOVWF	GPIO

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0

			MOVLW	_Init_GPIO
			MOVWF	GPIO	;TRISIO		; Set data direction for GPIO
			BCF	STATUS,RP0
; set interrupt values
			BCF	INTCON,GIE
			CLRWDT
			BSF	STATUS,RP0
			MOVLW	(1<<NOT_GPPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<T0SE)
			MOVWF	OPTION_REG & 0x7F	; OPTION_REG
			BCF	STATUS,RP0
			RETURN
#endif

			END
