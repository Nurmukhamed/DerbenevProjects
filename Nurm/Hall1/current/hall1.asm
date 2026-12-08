; Date: 
;------- Project '' -------
; Status: 

#define CLOCK	D'16000000'
#define	PIC16F870	1
#define DEBUG	0


			TITLE	"PROJECT"

			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _HS_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_OFF & _PWRTE_ON

#include		"ram.asm"
#include		"pins.asm"
#include		"const.asm"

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
#if 0
	CALL	StartPulseDetected
	CALL	StartPulseNotDetected
			GOTO	MainCycle

	
			CALL	RedLED_On
			CALL	GreenLED_On

			CALL	RedLED_Off
			CALL	GreenLED_Off
			GOTO	MainCycle
#endif

			CALL	DetectFirstPulseInit
			GOTO	DetectFirstPulse

;--------------------------------------------------------------------
DetectFirstPulseInit:
			BCF	Flags,_StartPulseDetected
			MOVLW	0x00
			MOVWF	PulseSelected
			MOVWF	PulseNumber

			CLRF	SkipCheckCounter
			RETURN

;--------------------------------------------------------------------
; count Low interval, then High interval
DetectFirstPulse:
			CALL	GreenLED_Off
DetectFirstPulse01:
			CALL	RedLED_On
; wait for Low interval
DetectFirstPulseL01:
			CLRWDT
			BTFSS	PORTA,_PA_Sensor
			GOTO	DetectFirstPulseL01
			BTFSS	PORTA,_PA_Sensor	; detect false pulse
			GOTO	DetectFirstPulseL01
; count Low interval
DetectFirstPulseL00:
; selection 14/27 pulses
			MOVLW	D'13'			; for 14 pulses
			BTFSC	PORTA,_PA_14_27
			MOVLW	D'26'			; for 27 pulses
			MOVWF	MaxNumberOfPulses

			CALL	RedLED_On
			CALL	ClearLowCounter
DetectFirstPulseL02:
			CLRWDT
			CALL	IncLowCounter
			BTFSC	STATUS,Z
			GOTO	CriticalError	; overflow

			BTFSS	PORTA,_PA_Sensor
			GOTO	DetectFirstPulseL02
			BTFSS	PORTA,_PA_Sensor	; detect false pulse
			GOTO	DetectFirstPulseL02
			
; Count High interval
			CALL	RedLED_Off
			CALL	ClearHighCounter
			CALL	StartPulseNotDetected
#if 1
; test
			BTFSC	Flags,_StartPulseDetected
			CALL	PulseTestHigh
#endif
DetectFirstPulseL03:
			CLRWDT
			CALL	IncHighCounter
			BTFSC	STATUS,Z
			GOTO	CriticalError	; overflow

			BTFSC	PORTA,_PA_Sensor
			GOTO	DetectFirstPulseL03
			BTFSC	PORTA,_PA_Sensor	; detect false pulse
			GOTO	DetectFirstPulseL03
; detected High and Low pulses
			CALL	GreenLED_On
; $$$
			MOVF	SkipCheckCounter,f
			BTFSS	STATUS,Z
			GOTO	AAA001A			; skip selected number of pulses after START condition

			CALL	CheckStartCondition			
			BTFSS	STATUS,Z
			GOTO	AAA001
			CALL	StartPulseDetected
			BSF	Flags,_StartPulseDetected

			MOVF	MaxNumberOfPulses,w
;			MOVLW	D'26'				; for D'27' maximum?
			MOVWF	SkipCheckCounter

			GOTO	AAA002
AAA001:
			CALL	StartPulseNotDetected
			BCF	Flags,_StartPulseDetected
AAA001A:
			MOVF	SkipCheckCounter,f	; if 0x00 do not modify
			BTFSS	STATUS,Z
			DECF	SkipCheckCounter,f	; 

AAA002:
; test
;			BTFSC	Flags,_StartPulseDetected
			CALL	PulseTestLow

			GOTO	DetectFirstPulseL00	; continue to detect pulses


;--------------------------------------------------------------------
PulseTestLow:
			BCF	RAMportB,1
			GOTO	UpdatePortB
;--------------------------------------------------------------------
PulseTestHigh:
			BSF	RAMportB,1
			GOTO	UpdatePortB
;--------------------------------------------------------------------
StartPulseDetected:
			BSF	RAMportB,0
			GOTO	UpdatePortB
UpdatePortB:
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
StartPulseNotDetected:
			BCF	RAMportB,0
			GOTO	UpdatePortB

;--------------------------------------------------------------------
; in: LowCounterH, LowCounterL, HighCounterH, HighCounterL
; out: zero flag is set if HighCounter/2 > LowCounter
CheckStartCondition:
#if 0
; LowCounter*(3/2)
			BCF	STATUS,C
			RRF	LowCounterH,w
			MOVWF	TempH
			RRF	LowCounterL,w
			MOVWF	TempL

			MOVF	TempL,w
			ADDWF	LowCounterL,f
			BTFSC	STATUS,C
			INCF	LowCounterH,f
			MOVF	TempH,w
			ADDWF	LowCounterH,f
			
#endif			
			BCF	STATUS,C
			RLF	LowCounterL,f
			RLF	LowCounterH,f

; Compare higher bytes
			MOVF	HighCounterH,W		;
			SUBWF	LowCounterH,w		;
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz
; Compare lower bytes
			MOVF	HighCounterL,W		;
			SUBWF	LowCounterL,w		;
Cmpr_notz:
			BTFSS	STATUS,C		;C=0 of (-) LowCounter<HighCounter
			GOTO	TE_Exit
; If ElapsedTime>Timeout Value then we're here
;Timeout:
			BCF	STATUS,Z
			RETLW	0xFF
TE_Exit:
			BSF	STATUS,Z
			RETLW	0x00


;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
#include	"delays.asm"

;--------------------------------------------------------------------
; out: zero flag is set if overflow
IncLowCounter:
			INCFSZ	LowCounterL,f
			GOTO	IncLowCounter02

			INCFSZ	LowCounterH,f
			GOTO	IncLowCounter02
; overflow
			BSF	STATUS,Z
			RETURN
IncLowCounter02:
; normal condition
			BCF	STATUS,Z
			RETURN
			
;--------------------------------------------------------------------
; out: zero flag is set if overflow
IncHighCounter:
			INCFSZ	HighCounterL,f
			GOTO	IncHighCounter02

			INCFSZ	HighCounterH,f
			GOTO	IncHighCounter02
; overflow
			BSF	STATUS,Z
			RETURN
IncHighCounter02:
; normal condition
			BCF	STATUS,Z
			RETURN
			
;--------------------------------------------------------------------
ClearHighCounter:
			CLRF	HighCounterH
			CLRF	HighCounterL
			RETURN
;--------------------------------------------------------------------
ClearLowCounter:
			CLRF	LowCounterH
			CLRF	LowCounterL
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
;_State01		EQU	($-Branch_Table1)	; 0x01
;			GOTO	State01			; 1
;_State02		EQU	($-Branch_Table1)	; 0x02
;			GOTO	State02			; 2
BranchTable1_End	EQU	$
_NumberOfStates		EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
			MOVLW	_BranchError	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
SetInitState:
			MOVLW	_Init
;--------------------------------------------------------------------
SetState:
			MOVWF	State
			RETURN

;--------------------------------------------------------------------
InitState:
			RETURN

;--------------------------------------------------------------------
CriticalError:
			MOVLW	D'10'
			MOVWF	ErrorCounter
CriticalError01:
			CALL	RedLED_On
			CALL	GreenLED_On
			CALL	Delay100ms
			CALL	RedLED_Off
			CALL	GreenLED_Off
			CALL	Delay100ms

			DECFSZ	ErrorCounter,f
			GOTO	CriticalError01
; reset
			GOTO	Start


;--------------------------------------------------------------------
RedLED_On:
			BSF	RAMportA,_PA_RedLED
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN

;--------------------------------------------------------------------
RedLED_Off:
			BCF	RAMportA,_PA_RedLED
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN

;--------------------------------------------------------------------
GreenLED_On:
			BSF	RAMportA,_PA_GreenLED
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN

;--------------------------------------------------------------------
GreenLED_Off:
			BCF	RAMportA,_PA_GreenLED
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1

; initialize ports
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

			MOVLW	0x00
			MOVWF	RAMportA
			MOVWF	PORTA

			MOVLW	0x00
			MOVWF	RAMportB
			MOVWF	PORTB

			MOVLW	0x00
			MOVWF	RAMportC
			MOVWF	PORTC
; initialize variables

			RETURN

;--------------------------------------------------------------------
			END


































