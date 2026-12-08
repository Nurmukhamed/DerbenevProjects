; Date: 2003-0723
;------- Project 'T\ProReg\Gen' -------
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
; begin with inactive state
			GOTO	MainCycle01

;--------------------------------------------------------------------
; 100ms this cycle (819.2 commands @ 32768Hz OSC)
MainCycle:
			CLRWDT
; Delay753
			MOVLW	D'75'
			MOVWF	DelayCounter
MainCycle000:
; check StartEnable signal
			BTFSS	GPIO,_StartEnable
			GOTO	MainCycle01
			BTFSS	GPIO,_StartEnable
			GOTO	MainCycle01
			BTFSS	GPIO,_StartEnable
			GOTO	MainCycle01
			NOP
			DECFSZ	DelayCounter,f
			GOTO	MainCycle000	; *10
			NOP
			NOP
			
; check StartEnable signal
			BTFSS	GPIO,_StartEnable
			GOTO	MainCycle01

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

; check StartEnable signal
			BTFSS	GPIO,_StartEnable
			GOTO	MainCycle01
; active state
; < Timing: 20
			DECF	LED_TimingCounterL,f
			INCF	LED_TimingCounterL,w
			BTFSS	STATUS,Z
			GOTO	MainCycle00La
			DECF	LED_TimingCounterH,f
			INCF	LED_TimingCounterH,w
			BTFSS	STATUS,Z
			GOTO	MainCycle00Lb
; change out status
			MOVLW	(1<<_RedLED)
			XORWF	RAM_GPIO,f
; reload counter accordingly
			MOVLW	HIGH	_LED_OnTime
			BTFSS	RAM_GPIO,_RedLED
			MOVLW	HIGH	_LED_OffTime
			MOVWF	LED_TimingCounterH

			MOVLW	LOW	_LED_OnTime
			BTFSS	RAM_GPIO,_RedLED
			MOVLW	LOW	_LED_OffTime
			MOVWF	LED_TimingCounterL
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
			NOP
; check StartEnable signal
			BTFSS	GPIO,_StartEnable
			GOTO	MainCycle01
MainCycle00Lc:
; >
; < Timing: 20
			DECF	TimingCounterL,f
			INCF	TimingCounterL,w
			BTFSS	STATUS,Z
			GOTO	MainCycle00a
			DECF	TimingCounterH,f
			INCF	TimingCounterH,w
			BTFSS	STATUS,Z
			GOTO	MainCycle00b
; change out status
			MOVLW	(1<<_Out)
			XORWF	RAM_GPIO,f
; reload counter accordingly
			MOVLW	HIGH	_OutOnTime
			BTFSS	RAM_GPIO,_Out
			MOVLW	HIGH	_OutOffTime
			MOVWF	TimingCounterH

			MOVLW	LOW	_OutOnTime
			BTFSS	RAM_GPIO,_Out
			MOVLW	LOW	_OutOffTime
			MOVWF	TimingCounterL
			GOTO	MainCycle00c
MainCycle00a:
			GOTO	$+1
			GOTO	$+1
MainCycle00b:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
MainCycle00c:
; >
; check StartEnable signal
			BTFSS	GPIO,_StartEnable
			GOTO	MainCycle01

			CALL	UpdateGPIO
			GOTO	MainCycle	; MainCycle02
; inactive state
MainCycle01:
			CLRWDT
 			BCF	RAM_GPIO,_RedLED
			BCF	RAM_GPIO,_Out
			CALL	UpdateGPIO
; check StartEnable signal
			BTFSS	GPIO,_StartEnable
			GOTO	MainCycle01
; init variables
			MOVLW	HIGH	_LED_OnTime
			MOVWF	LED_TimingCounterH
			MOVLW	LOW	_LED_OnTime
			MOVWF	LED_TimingCounterL
			BSF	RAM_GPIO,_Out

			MOVLW	HIGH	_OutOnTime
			MOVWF	TimingCounterH
			MOVLW	LOW	_OutOnTime
			MOVWF	TimingCounterL
			BSF	RAM_GPIO,_RedLED
			CALL	UpdateGPIO	; 6
;MainCycle02:
			GOTO	MainCycle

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
