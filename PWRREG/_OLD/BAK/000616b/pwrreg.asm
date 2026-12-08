; Date: 24-July-1999 Rev. A
;------------------- Project '220VAC Power Regulator (50Hz only)' -------
; F=4.00MHz
; Status: seems OK

#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC

;		TITLE	""
		LIST P=16F84

		INCLUDE	"PicReg.equ"
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

TRUE	equ	1
FALSE	equ	0

		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
		GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit
		MOVLW	.0
		CALL	SetPowerLevel
; Place power-on frequency calibration here
		CALL	SetInterruptValues
		CALL	EnableInterrupts

MainCycle:
		GOTO	MainCycle

;--------------------------------------------------------------------
CalibratedDelay:
; in 40-mks intervals
		CALL	GetTimingValue
		MOVWF	CalibratedDelayValue
CalibratedDelay01:
		CALL	Delay36mks
		DECFSZ	CalibratedDelayValue,f	;2
		GOTO	CalibratedDelay01	;2
		NOP
CalibratedDelayRet:		
		RETURN				; 2+2

;--------------------------------------------------------------------
Delay36mks:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1	; 16

		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1	; 16
		RETURN		; 2+2 (incluging CALL)

;--------------------------------------------------------------------
GetTimingValue:
		MOVWF	Offset
		SUBLW	.100
		MOVWF	Offset
		
		MOVLW	LOW TimingTable		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH TimingTable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
TimingTable:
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

		RETLW	.1

;--------------------------------------------------------------------
Calibration:
_HighState	EQU	.1
_LowState	EQU	.2

; Measure period
		CLRF	Freq_CountH
		CLRF	Freq_CountL
Calib00:
		BTFSC	Port_A,_AC
		GOTO	Calib00
Calib01:
		BTFSS	Port_A,_AC
		GOTO	Calib01
;
		CLRF	TMR0
		BCF	Flag,_AlmostOverflow
		MOVLW	_HighState
		MOVWF	State

CalibCycle:
		MOVF	TMR0,w
		ANDLW	80h
		BTFSC	STATUS,Z
		GOTO	CalibCycle01a
; if bit 7 is one
		BSF	Flag,_AlmostOverflow
CalibCycle01a:

		MOVF	TMR0,w
		ANDLW	80h
		BTFSS	STATUS,Z
		GOTO	CalibCycle01b
; if bit 7 is zero and _AlmostOverflow flag is set
		BTFSS	Flag,_AlmostOverflow
		GOTO	CalibCycle01b
		INCF	Freq_CountH,f
		BCF	Flag,_AlmostOverflow	; clear flag
CalibCycle01b:
; check if high state
		MOVF	State,w
		SUBLW	_HighState
		BTFSS	STATUS,Z
		GOTO	CalibCycle01c
; high state
		BTFSC	Port_A,_AC
		GOTO	CalibCycle01
;
		MOVLW	_LowState
		MOVWF	State
CalibCycle01:
; check if low state
CalibCycle01c:
		MOVF	State,w
		SUBLW	_LowState
		BTFSS	STATUS,Z
		GOTO	CalibCycle03
; low state
		BTFSS	Port_A,_AC
		GOTO	CalibCycleRet

CalibCycle03:
		GOTO	CalibCycle
CalibCycleRet:
		MOVF	TMR0,w
		MOVWF	Freq_CountL

		RETURN

;--------------------------------------------------------------------
IntHandle:
;	RETFIE
; Disable Interrupts
		BCF	INTCON,GIE	; Disable all interrupts

; Keep WREG and STATUS register
		MOVWF	KeepW
		MOVF	STATUS,w
		MOVWF	KeepSTATUS

;		BTFSC	INTCON,RTI_Flag	;	1 if timer overflow
;		CALL	HandleIntTimerOverflow

		BTFSS	INTCON,INT_Flag	;	1 if interrupt on RB0
		GOTO	Int1
; Clear interrupt flag
		BCF	INTCON,INT_Flag	;	for RB0
Int1:
; 
		CALL	PowerOff

		MOVF	PowerLevel,w
		CALL	CalibratedDelay

		MOVF	PowerLevel,f
		BTFSS	STATUS,Z
		CALL	PowerOn

		CALL	FlashRedLED

		CALL	CheckButtons
		CALL	UpdateScreen

		BTFSS	INTCON,RBI_Flag	;	1 if interrupt on RB7
		GOTO	IntRet
		BCF	INTCON,RBI_Flag	;	for RB0

IntRet:
		MOVF	KeepSTATUS,w
		MOVWF	STATUS
		SWAPF	KeepW,f		; restore WREG
		SWAPF	KeepW,w
		RETFIE

;------------------- Disable Interrupts -----------------------
DisableInterrupts:
		CLRF	INTCON
		MOVF	INTCON,f		; check for zero
		BTFSS	STATUS,Z
		GOTO	DisableInterrupts
		RETURN

;--------------------------------------------------------------------
SetInterruptValues:
		BCF	INTCON,GIE	;Disable interrupts
		CLRWDT
		BSF	STATUS,RP0	; Bank 1
; OPTION reg:
; bit 7 - PORTB Pull-up Enable bit (1 - pull-ups are disabled)
; bit 5 T0CS: TMR0 Clock Source Select bit
;  1 = Transition on RA4/T0CKI pin
;  0 = Internal Instruction cycle clock (CLKOUT)
; bits 0,1,2 - Set prescaler 1:2 for TMR0

		MOVLW	B'10000000'
;		IORWF	PrescalerValue,w
		MOVWF	OPTIONREG
		BCF	STATUS,RP0	; Bank 0
		BCF	INTCON,RTI_Flag	; Clear timer interrupt flag
		RETURN

;--------------------------------------------------------------------
EnableInterrupts:
; Set GIE - Global interrupt Enable bit
; Set T0IE - TMR0 overflow Interrupt Enable bit
		MOVLW	B'11010000'
		MOVWF	INTCON
		RETURN

;----------- Set device to enable interrupts to be done automatically -----------
PrepareForInterrupts:
		CALL	DisableInterrupts	; for the case
; Prepare to go
		BCF	INTCON,INT_Flag	; Clear int flag
		BCF	INTCON,RTI_Flag	; Clear timer interrupt flag
		CALL	EnableInterrupts
		CLRF	TMR0
		RETURN

;--------------------------------------------------------------------
CheckButtons:
		CALL	GetKeys
		MOVWF	temp
		ANDLW	0C0h		;'+'
		BTFSC	STATUS,Z
		GOTO	CheckButtonsRet
		
		MOVF	temp,w
		ANDLW	80h		;'+'
		BTFSS	STATUS,Z
		GOTO	PlusNotPressed
;'Plus' pressed
		CALL	IncPowerLevel
		GOTO	CheckButtonsRet
PlusNotPressed:
		MOVF	temp,w
		ANDLW	40h		;'-'
		BTFSS	STATUS,Z
		GOTO	MinusNotPressed
;'Minus' pressed
		CALL	DecPowerLevel
		GOTO	CheckButtonsRet
MinusNotPressed:
CheckButtonsRet:
		RETURN

;--------------------------------------------------------------------
SetPowerLevel:
		MOVWF	PowerLevel
		CALL	SetScreen
		RETURN

;--------------------------------------------------------------------
_ButtonConst	SET	.10
;--------------------------------------------------------------------
IncPowerLevel:
		INCF	PlusButtonCounterL,f
		MOVF	PlusButtonCounterL,w
		SUBLW	_ButtonConst
		BTFSC	STATUS,C
		GOTO	IncPowerLevelRet

		CLRF	PlusButtonCounterL

		INCF	PowerLevel,w
		SUBLW	.100		; 100%-1
		BTFSS	STATUS,C
		GOTO	IncPowerLevelRet
		INCF	PowerLevel,f
		MOVF	PowerLevel,w
		CALL	SetScreen
IncPowerLevelRet:
		RETURN

;--------------------------------------------------------------------
DecPowerLevel:
		INCF	MinusButtonCounterL,f
		MOVF	MinusButtonCounterL,w
		SUBLW	_ButtonConst
		BTFSC	STATUS,C
		GOTO	IncPowerLevelRet

		CLRF	MinusButtonCounterL

		DECF	PowerLevel,w
		MOVWF	temp
		BTFSC	temp,7
		GOTO	DecPowerLevelRet
		DECF	PowerLevel,f
		MOVF	PowerLevel,w
		CALL	SetScreen
DecPowerLevelRet:
		RETURN

;--------------------------------------------------------------------
SetScreen:

		MOVF	PowerLevel,w
		SUBLW	.100
		BTFSS	STATUS,Z
		GOTO	SetScreen1
; if 100% power then display 'FF'
		MOVLW	0Fh
		CALL	GetLedDigit
		MOVWF	LEDdataH
		MOVWF	LEDdataL
		GOTO	SetScreenRet
SetScreen1:
		MOVF	PowerLevel,w
		CALL	Bin2BCD
		SWAPF	BCD_Result,w
		ANDLW	0fh
		CALL	GetLedDigit
		MOVWF	LEDdataH

		MOVF	BCD_Result,w
		ANDLW	0fh
		CALL	GetLedDigit
		MOVWF	LEDdataL

SetScreenRet:		
		RETURN

;--------------------------------------------------------------------
UpdateScreen:
		CALL	DeselectSegH
		CALL	DeselectSegL
		BTFSS	Flag,_SelectDigit
		GOTO	UpdateH
;UpdateL:
		BCF	Flag,_SelectDigit
		MOVF	LEDdataL,w
		ANDLW	0FEh
		MOVWF	RAMportB
		CALL	UpdatePortB
		BCF	RAMportA,_SegA
		BTFSC	LEDdataL,0
		BSF	RAMportA,_SegA
		CALL	UpdatePortA
		CALL	SelectSegL
		GOTO	UpdateScreenRet
UpdateH:
		BSF	Flag,_SelectDigit
		MOVF	LEDdataH,w
		ANDLW	0FEh
		MOVWF	RAMportB
		CALL	UpdatePortB
		BCF	RAMportA,_SegA
		BTFSC	LEDdataH,0
		BSF	RAMportA,_SegA
		CALL	UpdatePortA
		CALL	SelectSegH
UpdateScreenRet:		
		RETURN

;----------------- Bin to BCD Conversion ------------------
Bin2BCD:
		clrf	BCD_temp	;
		call	Display_100
		return
Display_100
		incf	BCD_temp,f
		addlw	.156		; == -100
		BTFSC	STATUS,C
		GOTO	Display_100	
		decf	BCD_temp,f
		addlw	.100
; error if WREG is not zero (overflow condition)

		clrf	BCD_temp
Display_10
		incf	BCD_temp,f
		addlw	.246		; == -10
		BTFSC	STATUS,C
		GOTO	Display_10
		decf	BCD_temp,f
		addlw	.10
		call	OutHighNibble		
		MOVWF	BCD_temp
		call	OutLowNibble		
		MOVF	BCD_Result,w
		return
OutHighNibble:	
		MOVWF	temp
		MOVF	BCD_temp,w
		MOVWF	BCD_Result
		ADDLW	0	; clear carry
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		MOVF	temp,w
		RETURN
OutLowNibble:	
		MOVWF	temp
		MOVF	BCD_temp,w
		IORWF	BCD_Result,f
		MOVF	temp,w
		RETURN

;--------------------------------------------------------------------
GetLedDigit:
		MOVWF	LED_Digit
		MOVF	LED_Digit,w		; check for range
		SUBLW	LED_Table1_end-LED_Table1-1
		BTFSS	STATUS,C
		GOTO	LEDerror		;C=0 if (-)
		MOVF	LED_Digit,w
LEDok1:
		MOVWF	Offset
		CALL	LED1
		XORLW	0FFh
		MOVWF	LED_Digit
;		MOVWF	RAMportB
;		CALL	UpdatePortB
		RETURN	

LEDerror:	MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
		GOTO	LEDok1

LED1:
		MOVLW	LOW LED_Table1		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH LED_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
LED_Table1:
		RETLW	B'00111111'		; 0	00
		RETLW	B'00000110'		; 1	01
		RETLW	B'01011011'		; 2	02
		RETLW	B'01001111'		; 3	03
		RETLW	B'01100110'		; 4	04
		RETLW	B'01101101'		; 5	05
		RETLW	B'01111101'		; 6	06
		RETLW	B'00100111'		; 7	07
		RETLW	B'01111111'		; 8	08
		RETLW	B'01101111'		; 9	09
		RETLW	B'01110111'		; A	0A
		RETLW	B'01111100'		; b	0B
		RETLW	B'00111001'		; c	0C
		RETLW	B'01011110'		; d	0D
		RETLW	B'01111001'		; e	0E
		RETLW	B'01110001'		; f	0F
		RETLW	B'00000000'		; ' '	10
		RETLW	B'01000000'		; '-'	11
		RETLW	B'01011100'		; 'o'	12
		RETLW	B'00111110'		; 'U'	13 Out of Range
LED_Table1_end:
_SpaceSign	EQU	10h			; ' '
_MinusSign	EQU	11h			; '-'
_O_Sign		EQU	12h			; 'o'
_U_Sign		EQU	13h			; 'U'

;--------------------------------------------------------------------
SelectSegH:
		BSF	RAMportA,_SelectSegH
		GOTO	UpdatePortA

;--------------------------------------------------------------------
DeselectSegH:
		BCF	RAMportA,_SelectSegH
		GOTO	UpdatePortA

;--------------------------------------------------------------------
SelectSegL:
		BSF	RAMportA,_SelectSegL
		GOTO	UpdatePortA

;--------------------------------------------------------------------
DeselectSegL:
		BCF	RAMportA,_SelectSegL
		GOTO	UpdatePortA

;--------------------------------------------------------------------
PowerOn:
		BSF	RAMportA,_PowerOn
		GOTO	UpdatePortA

;--------------------------------------------------------------------
PowerOff:
		BCF	RAMportA,_PowerOn
		GOTO	UpdatePortA

;--------------------------------------------------------------------
RedLEDon:
		BCF	RAMportA,_RedLED
		GOTO	UpdatePortA

;--------------------------------------------------------------------
FlashRedLED:
		DECFSZ	FlashRedLED_Counter,f
		GOTO	FlashRedLED_Ret

		MOVF	PowerLevel,w
		SUBLW	.100
		
		MOVWF	FlashRedLED_Counter

		MOVLW	1<<_RedLED
		XORWF	RAMportA,f
		CALL	UpdatePortA
FlashRedLED_Ret:
		RETURN

;--------------------------------------------------------------------
RedLEDoff:
		BSF	RAMportA,_RedLED
		GOTO	UpdatePortA

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
		MOVWF	RAMportAtemp
		MOVF	RAMportA,w
		MOVWF	Port_A
		MOVF	RAMportAtemp,w
		RETURN

;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
		MOVWF	RAMportBtemp
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVF	RAMportBtemp,w
		RETURN

;--------------------------------------------------------------------
GetKeys:
; turn off LEDs (it is necessary for keys scan)
		MOVF	RAMportA,w
		MOVWF	RAMportBtemp
		BCF	RAMportA,_SelectSegH
		BCF	RAMportA,_SelectSegL
		CALL	UpdatePortA

; reprogram PortB
		BSF	STATUS,RP0
		MOVLW	_Init_B1
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0

		MOVF	Port_B,w
		MOVWF	KeyCode
; reprogram PortB back
		BSF	STATUS,RP0
		MOVLW	_Init_B
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0

; Restore the previous port state
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVF	RAMportBtemp,w
		MOVF	KeyCode,w
		RETURN
;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	Port_A		; turn off everything
		CLRF	Port_B		;
		CLRF	RAMportA
		CLRF	RAMportA

		CLRF	PowerLevel
		RETURN

		END

