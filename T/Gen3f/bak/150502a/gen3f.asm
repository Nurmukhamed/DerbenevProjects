; Date: 2003-0716
;------- Project 'T\Gen3f' -------
; Status: OK

#define CLOCK	D'4000000'
; 0 for PIC16F676
#define PIC16F630	0
#define DEBUG	0

#if CLOCK!=D'4000000'
	Error	"Unsupported Clock speed"
#endif

			TITLE	"PROJECT"
			LIST P=16F630

#if PIC16F630
#include <p16f630.inc>        ; processor specific variable definitions
#else
#include <p16f676.inc>        ; processor specific variable definitions
#endif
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
			
;--------------------------------------------------------------------
#define	_HalfInterval_411	D'1217'
#define	_HalfInterval_491	D'1018'
#define	_HalfInterval_732	D'683'

;--------------------------------------------------------------------
MainCycleF1:
			CLRWDT

;--------------------------------------------------------------------
; delay 1217mks =1170 +47mks remaining
		MOVLW	D'11'
		MOVWF	DelayValue
F1_Delay:
		CLRWDT
		CALL	Delay96mks
		DECFSZ	DelayValue,f
		GOTO	F1_Delay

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

;--------------------------------------------------------------------



			BSF	RAMportC,_PC1_WorkingLED
			BTFSS	Flag,_EnableGen
			BCF	RAMportC,_PC1_WorkingLED
;
			MOVLW	(1<<_PC0_FreqOut)
			XORWF	RAMportC,f

			BTFSS	Flag,_EnableGen
			BCF	RAMportC,_PC0_FreqOut

			MOVF	RAMportC,w
			MOVWF	PORTC
;
;--------------------------------------------------------------------
#if !DEBUG
			CALL	HW_ButtonCheck	; 7
			MOVWF	Buttons
#endif
;--------------------------------------------------------------------
			BTFSS	Buttons,_PA2_StartStopButton
			GOTO	MainCycleF1_02A
			NOP
			DECFSZ	StartStopButtonCounter,f
			GOTO	MainCycleF1_01A0
			NOP
; reload StartStopButtonCounter
			MOVLW	_ButtonCounter
			MOVWF	StartStopButtonCounter
			BTFSC	Flag,_FirstEntry
			GOTO	MainCycleF1_01A
			BSF	Flag,_FirstEntry
; toggle START/STOP
			MOVLW	(1<<_EnableGen)
			XORWF	Flag,f
			GOTO	MainCycleF1_00C
;--------------------------------------------------------------------
MainCycleF1_02A:
			BCF	Flag,_FirstEntry
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	MainCycleF1_00C
MainCycleF1_01A0:
			GOTO	$+1
			GOTO	$+1
			NOP
MainCycleF1_01A:
			GOTO	$+1
			GOTO	$+1
MainCycleF1_00C:

; check second button
			BTFSS	Buttons,_PA1_SelectButton
			GOTO	MainCycleF1_02
			NOP
			DECFSZ	SelectButtonCounter,f
			GOTO	MainCycleF1_01
			NOP
; reload StartStopButtonCounter
			MOVLW	_ButtonCounter
			MOVWF	SelectButtonCounter
			BTFSC	Flag,_FirstEntry1
			GOTO	MainCycleF1_00
			BSF	Flag,_FirstEntry1
; toggle START/STOP
			BCF	RAMportC,_PC2_F1_LED
			BSF	RAMportC,_PC3_F2_LED
			BCF	RAMportC,_PC4_F3_LED
			GOTO	MainCycleF2		; next
MainCycleF1_02:
			BCF	Flag,_FirstEntry1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	MainCycleF1_00
MainCycleF1_01:
			GOTO	$+1
			GOTO	MainCycleF1_00
MainCycleF1_00:
			GOTO	MainCycleF1
;--------------------------------------------------------------------
MainCycleF2:
			CLRWDT

;--------------------------------------------------------------------
; delay 1018mks =971 +47mks remaining
		MOVLW	D'9'
		MOVWF	DelayValue
F2_Delay:
		CLRWDT
		CALL	Delay96mks
		DECFSZ	DelayValue,f
		GOTO	F2_Delay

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
		NOP


		NOP
;--------------------------------------------------------------------

			BSF	RAMportC,_PC1_WorkingLED
			BTFSS	Flag,_EnableGen
			BCF	RAMportC,_PC1_WorkingLED
;
			MOVLW	(1<<_PC0_FreqOut)
			XORWF	RAMportC,f

			BTFSS	Flag,_EnableGen
			BCF	RAMportC,_PC0_FreqOut

			MOVF	RAMportC,w
			MOVWF	PORTC
;
;--------------------------------------------------------------------
#if !DEBUG
			CALL	HW_ButtonCheck	; 7
			MOVWF	Buttons
#endif
;--------------------------------------------------------------------
			BTFSS	Buttons,_PA2_StartStopButton
			GOTO	MainCycleF2_02A
			NOP
			DECFSZ	StartStopButtonCounter,f
			GOTO	MainCycleF2_01A0
			NOP
; reload StartStopButtonCounter
			MOVLW	_ButtonCounter
			MOVWF	StartStopButtonCounter
			BTFSC	Flag,_FirstEntry
			GOTO	MainCycleF2_01A
			BSF	Flag,_FirstEntry
; toggle START/STOP
			MOVLW	(1<<_EnableGen)
			XORWF	Flag,f
			GOTO	MainCycleF2_00C
;--------------------------------------------------------------------
MainCycleF2_02A:
			BCF	Flag,_FirstEntry
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	MainCycleF2_00C
MainCycleF2_01A0:
			GOTO	$+1
			GOTO	$+1
			NOP
MainCycleF2_01A:
			GOTO	$+1
			GOTO	$+1
MainCycleF2_00C:

; check second button
			BTFSS	Buttons,_PA1_SelectButton
			GOTO	MainCycleF2_02
			NOP
			DECFSZ	SelectButtonCounter,f
			GOTO	MainCycleF2_01
			NOP
; reload StartStopButtonCounter
			MOVLW	_ButtonCounter
			MOVWF	SelectButtonCounter
			BTFSC	Flag,_FirstEntry1
			GOTO	MainCycleF2_01
			BSF	Flag,_FirstEntry1
; toggle Freq
			BCF	RAMportC,_PC2_F1_LED
			BCF	RAMportC,_PC3_F2_LED
			BSF	RAMportC,_PC4_F3_LED
			GOTO	MainCycleF3			; next
MainCycleF2_02:
			BCF	Flag,_FirstEntry1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	MainCycleF2_00
MainCycleF2_01:
			GOTO	$+1
			GOTO	MainCycleF2_00
MainCycleF2_00:
			GOTO	MainCycleF2


;--------------------------------------------------------------------
MainCycleF3:
			CLRWDT

;--------------------------------------------------------------------
; delay 683mks =636 +47mks remaining
		MOVLW	D'6'
		MOVWF	DelayValue
F3_Delay:
		CLRWDT
		CALL	Delay96mks
		DECFSZ	DelayValue,f
		GOTO	F3_Delay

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

		NOP
;--------------------------------------------------------------------



			BSF	RAMportC,_PC1_WorkingLED
			BTFSS	Flag,_EnableGen
			BCF	RAMportC,_PC1_WorkingLED
;
			MOVLW	(1<<_PC0_FreqOut)
			XORWF	RAMportC,f

			BTFSS	Flag,_EnableGen
			BCF	RAMportC,_PC0_FreqOut

			MOVF	RAMportC,w
			MOVWF	PORTC
;
;--------------------------------------------------------------------
#if !DEBUG
			CALL	HW_ButtonCheck	; 7
			MOVWF	Buttons
#endif
;--------------------------------------------------------------------
			BTFSS	Buttons,_PA2_StartStopButton
			GOTO	MainCycleF3_02A
			NOP
			DECFSZ	StartStopButtonCounter,f
			GOTO	MainCycleF3_01A0
			NOP
; reload StartStopButtonCounter
			MOVLW	_ButtonCounter
			MOVWF	StartStopButtonCounter
			BTFSC	Flag,_FirstEntry
			GOTO	MainCycleF3_01A
			BSF	Flag,_FirstEntry
; toggle START/STOP
			MOVLW	(1<<_EnableGen)
			XORWF	Flag,f
			GOTO	MainCycleF3_00C
;--------------------------------------------------------------------
MainCycleF3_02A:
			BCF	Flag,_FirstEntry
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	MainCycleF3_00C
MainCycleF3_01A0:
			GOTO	$+1
			GOTO	$+1
			NOP
MainCycleF3_01A:
			GOTO	$+1
			GOTO	$+1
MainCycleF3_00C:

; check second button
			BTFSS	Buttons,_PA1_SelectButton
			GOTO	MainCycleF3_02
			NOP
			DECFSZ	SelectButtonCounter,f
			GOTO	MainCycleF3_01
			NOP
; reload StartStopButtonCounter
			MOVLW	_ButtonCounter
			MOVWF	SelectButtonCounter
			BTFSC	Flag,_FirstEntry1
			GOTO	MainCycleF3_00
			BSF	Flag,_FirstEntry1
; toggle Freq
			BSF	RAMportC,_PC2_F1_LED
			BCF	RAMportC,_PC3_F2_LED
			BCF	RAMportC,_PC4_F3_LED
			GOTO	MainCycleF1		; next
MainCycleF3_02:
			BCF	Flag,_FirstEntry1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	MainCycleF3_00
MainCycleF3_01:
			GOTO	$+1
			GOTO	MainCycleF3_00
MainCycleF3_00:
			GOTO	MainCycleF3
;--------------------------------------------------------------------

#if 0
;--------------------------------------------------------------------
; Timing: 2+8+26+28+19=83
ProcessButtons:
; Process _StartStopButton and _SelectButton here
#if !DEBUG
			CALL	HW_ButtonCheck	; 7
			MOVWF	Buttons
#endif
			BTFSS	Buttons,_PA2_StartStopButton
			GOTO	ChkPlusButtonRet02
			NOP
			DECFSZ	StartStopButtonCounter,f
			GOTO	ChkPlusButtonRet01
			NOP
; reload StartStopButtonCounter
			MOVLW	_ButtonCounter
			MOVWF	StartStopButtonCounter
; toggle START/STOP
; $$$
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
ChkPlusButtonRet:
;--------------------------------------------------------------------
; check SELECT
			BTFSS	Buttons,_PA1_SelectButton
			GOTO	ChkMinusButtonRet02
			NOP

			DECFSZ	SelectButtonCounter,f
			GOTO	ChkMinusButtonRet01
			NOP
; reload MinusButtonCounter
			MOVLW	_ButtonCounter
			MOVWF	SelectButtonCounter
; $$$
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
ChkMinusButtonRet:
;--------------------------------------------------------------------
; update PauseInterval according to current frequency
			MOVLW	0x01
			SUBWF	Frequency,w
			BTFSS	STATUS,Z
			GOTO	UpdatePause01
;
			MOVLW	HIGH	_HalfInterval_411
			MOVWF	PeriodCounterMaxH
			MOVLW	LOW	_HalfInterval_411
			MOVWF	PeriodCounterMaxL
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	UpdatePauseIntervalRet
UpdatePause01:
			MOVLW	0x02
			SUBWF	Frequency,w
			BTFSS	STATUS,Z
			GOTO	UpdatePause02
			MOVLW	HIGH	_HalfInterval_491
			MOVWF	PeriodCounterMaxH
			MOVLW	LOW	_HalfInterval_491
			MOVWF	PeriodCounterMaxL
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	UpdatePauseIntervalRet

UpdatePause02:
			MOVLW	0x00
			SUBWF	Frequency,w
			BTFSS	STATUS,Z
;			GOTO	UpdatePause03
			NOP
			MOVLW	HIGH	_HalfInterval_732
			MOVWF	PeriodCounterMaxH
			MOVLW	LOW	_HalfInterval_732
			MOVWF	PeriodCounterMaxL
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	UpdatePauseIntervalRet

UpdatePause03:
; ERROR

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
#endif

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
			BSF	RAMportC,_PC2_F1_LED
			BCF	RAMportC,_PC3_F2_LED
			BCF	RAMportC,_PC4_F3_LED

			BCF	Flag,_FirstEntry
			BCF	Flag,_FirstEntry1
			CLRF	Frequency

			MOVLW	_ButtonCounter
			MOVWF	StartStopButtonCounter
			MOVWF	SelectButtonCounter

; default values
			BCF	Flag,_EnableGen
;			CALL	ClearPeriodCounter
;
			MOVLW	HIGH	_HalfInterval_411
			MOVWF	PeriodCounterMaxH
			MOVLW	LOW	_HalfInterval_411
			MOVWF	PeriodCounterMaxL

			RETURN

;--------------------------------------------------------------------
; Timing: 7
HW_ButtonCheck:
			MOVLW	0xFF
			XORWF	PORTA,w
			ANDLW	(1<<_PA2_StartStopButton)|(1<<_PA1_SelectButton)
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
Delay96mks:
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
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
			CLRF	RAMportA
			CLRF	RAMportC
; disable outputs
;			CALL	UpdatePortA
			BSF	RAMportC,_PC0_FreqOut
			BCF	RAMportC,_PC1_WorkingLED
			BCF	RAMportC,_PC2_F1_LED
			BCF	RAMportC,_PC3_F2_LED
			BCF	RAMportC,_PC4_F3_LED
			CALL	UpdatePortC
#if PIC16F630
#else
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			CLRF	ANSEL
			BCF	STATUS,RP0
			CLRF	ADCON0
#endif
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

			CLRF	INTCON

; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON

			CLRF	PIR1
; calibration
			MOVLW	0xFF	; Maximum frequency
			MOVLW	0x80	; center frequency

			BSF	STATUS,RP0
	        	MOVWF	OSCCAL	& 0x07F

			MOVLW	(1<<NOT_GPPU)|(1<<INTEDG)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			MOVWF	OPTION_REG & 0x7F
			BCF	STATUS,RP0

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

