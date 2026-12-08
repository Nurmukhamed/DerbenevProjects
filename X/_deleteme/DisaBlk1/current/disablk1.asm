; Date: 2004-0729
;------- Project 'DISABLK1' -------
; Status: initial

#define CLOCK	D'32768'
#define	PIC12F629	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=12F629
#include <p12f629.inc>        ; processor specific variable definitions
	__CONFIG  _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _LP_OSC & _MCLRE_OFF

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

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			GOTO	WaitForLineFreeInit
;			GOTO	MainCycle
;--------------------------------------------------------------------
WaitForLineFreeInit:
;			CALL	LED_InitWaitFree
			CALL	EN_Off
			CALL	OH_Off
WaitForLineFree:
			CLRWDT
			CALL	CheckLineState
			BTFSS	STATUS,Z
			GOTO	WaitRingPulseInit
;			CALL	FlashActLED
			GOTO	WaitForLineFree

;--------------------------------------------------------------------
WaitRingPulseInit:
;			CALL	LED_InitWaitRing
WaitRingPulse:
			CLRWDT
;			CALL	FlashActLED
			CALL	CheckLineState
			BTFSS	STATUS,Z
			GOTO	WaitRingPulse	; HV
			GOTO	RingDetect	; LV

;--------------------------------------------------------------------
RingDetect:
RingDetectLoop:
; reset flag
			BCF	Flag,_RingDetected
RingDetectLow00:
			CLRF	RingLowCounter
; count LOW voltage pulse duration
RingDetectLow01:
			CLRWDT
			NOP
			BTFSC	GPIO,_LineState1
			GOTO	RingDetectLow99
; inc. counter
			INCF	RingLowCounter,f
; range check
			MOVLW	D'30'		; D'120'
			SUBWF	RingLowCounter,w
			BTFSS	STATUS,C
			GOTO	RingDetectLow01	; *10 cmd this loop
; too long LOW level - Off-hook state
; if Ring detected, then block
			BTFSS	Flag,_RingDetected
			GOTO	WaitForLineFreeInit
; turn LED off
;			BCF	RAM_GPIO,_ActLED
			CALL	OH_On
			CALL	EN_Off
			CALL	Delay800ms
			CALL	EN_On
			CALL	OH_Off
			GOTO	WaitForLineFreeInit
; HIGH voltage detected
RingDetectLow99:
			GOTO	RingDetectLowFin
RingDetectLowFin:
; count HIGH voltage pulse duration
			CLRF	RingHighCounter
RingDetectHigh01:
			CLRWDT
			NOP
			BTFSS	GPIO,_LineState1
			GOTO	RingDetectHigh99
; inc. counter
			INCF	RingHighCounter,f
; range check
			MOVLW	D'120'
			SUBWF	RingHighCounter,w
			BTFSS	STATUS,C
			GOTO	RingDetectHigh01	; *10 cmd this loop
; too long High level - still On-hook, ring in process till timeout
			GOTO	WaitRingTimeoutInit
; LOW voltage detected
RingDetectHigh99:
; Ring pulse period counted, check period length
; to differentiate pulse dialing and ring events
			MOVF	RingLowCounter,w
			ADDWF	RingHighCounter,w
			MOVWF	temp
; There is a little assembler fast trick to check 
; if a variable X is in the A-B range or out of it, 
; A is the lower limit of the range and B is the upper limit 
; 20ms period (1.2 ms one program loop)
; -40%
_Min		SET	(D'200'/d'12')*D'60'/D'100'
; +40%
_Max		SET	(D'200'/d'12')*D'140'/D'100'

	movf	temp,W ; bring X to the W register
	sublw	_Min ; A and B are known litterals
	btfss	STATUS,C ; Carry set is W is below A
	sublw	_Min-_Max ; A-B is computed at compile time

		BTFSS	STATUS,C
		BSF	Flag,_RingDetected
;Done! the carry bit (STATUS,C) is clear if A < X < B, 
; it is set if X <= A or X >= B.
; $$$
			GOTO	RingDetectLow00	; continue counting
;			GOTO	RingDetectFin
RingDetectFin:
			GOTO	RingDetectLoop
;			RETURN
;--------------------------------------------------------------------
WaitRingTimeoutInit:
;			CALL	LED_InitWaitRingTimeout

_RingTimeout		EQU	D'2500'
			MOVLW	HIGH	_RingTimeout
			MOVWF	RingTimeoutCounterH
			MOVLW	LOW	_RingTimeout
			MOVWF	RingTimeoutCounterL
WaitRingTimeout:
			CLRWDT
			BTFSS	GPIO,_LineState1
			GOTO	RingDetectLow00		; LV
; HV
;			CALL	FlashActLED
; check timeout
			INCF	RingTimeoutCounterH,w
			BTFSS	STATUS,Z
			GOTO	WaitRingTimeout01
			INCF	RingTimeoutCounterL,w
			BTFSC	STATUS,Z
			GOTO	WaitRingTimeout99
WaitRingTimeout01:
; dec
			DECF	RingTimeoutCounterL,f
			INCF	RingTimeoutCounterL,w
			BTFSC	STATUS,Z
			DECF	RingTimeoutCounterH,f
			GOTO	WaitRingTimeout
; ring timeout
WaitRingTimeout99:
			GOTO	WaitRingPulseInit

			GOTO	WaitRingTimeout
WaitRingTimeoutNxt:
			GOTO	WaitRingTimeout
;--------------------------------------------------------------------
#if 0
LED_InitWaitFree:
			MOVLW	D'2'
			MOVWF	ActLED_Counter1
			MOVLW	D'254'
			MOVWF	ActLED_Counter2
			CLRF	ActLED_Counter
			RETURN
;--------------------------------------------------------------------
LED_InitWaitRing:
			MOVLW	D'20'
			MOVWF	ActLED_Counter1
			MOVLW	D'254'
			MOVWF	ActLED_Counter2
			CLRF	ActLED_Counter
			RETURN
;--------------------------------------------------------------------
LED_InitWaitRingTimeout:
			MOVLW	D'100'
			MOVWF	ActLED_Counter1
			MOVLW	D'100'
			MOVWF	ActLED_Counter2
			CLRF	ActLED_Counter
			RETURN

;--------------------------------------------------------------------
FlashActLED:
; flash Act LED
			INCF	ActLED_Counter,w
			BTFSS	STATUS,Z
			GOTO	FlashActLED_Nxt
; reload counter
			MOVF	ActLED_Counter1,w
			BTFSC	RAM_GPIO,_ActLED
			MOVF	ActLED_Counter2,w
			MOVWF	ActLED_Counter
; change LED state
			MOVLW	(1<<_ActLED)
			XORWF	RAM_GPIO,f
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			GOTO	FlashActLED_Ret
FlashActLED_Nxt:
			DECF	ActLED_Counter,f
;			GOTO	FlashActLED_Ret
FlashActLED_Ret:
			RETURN
#endif
;--------------------------------------------------------------------
; out: zero flag is set if LOW VOLTAGE (Off-hook or ring pulse or similar)
CheckLineState:
			BCF	STATUS,Z
			BTFSS	GPIO,_LineState1
			BSF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if LOW VOLTAGE (PBX does not use the line)
CheckOutState:
			BCF	STATUS,Z
			BTFSS	GPIO,_LineState1
			BSF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
; 6554 cycles @ 32768 Hz OSC
; here is about 6666 cycles
; actual is about 2 sec
Delay800ms:
			MOVLW	D'33'
			MOVWF	DelayValueH
Delay800ms_01:
			MOVLW	D'125'
			MOVWF	DelayValueL
Delay800ms_02:
			CLRWDT
			DECFSZ	DelayValueL,f
			GOTO	Delay800ms_02	; *4 cmd

			DECFSZ	DelayValueH,f
			GOTO	Delay800ms_01
			RETURN
			
;--------------------------------------------------------------------
EN_On:
			BSF	RAM_GPIO,_EN
			GOTO	BlockOn01
;--------------------------------------------------------------------
EN_Off:
			BCF	RAM_GPIO,_EN
			GOTO	BlockOn01

;--------------------------------------------------------------------
OH_Off:
			BCF	RAM_GPIO,_OH
			GOTO	BlockOn01
;--------------------------------------------------------------------
OH_On:
			BSF	RAM_GPIO,_OH
BlockOn01:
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
; disable interrupts
			CLRF	INTCON

; disable comparator module
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON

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

;--------------------------------------------------------------------
			END

