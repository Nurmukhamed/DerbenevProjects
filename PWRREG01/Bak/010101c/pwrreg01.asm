; Date: 01-Jan-2001 Rev. A
;------------------- Project '220VAC Power Regulator (50Hz only)' -------
; F=4.00MHz
; Status:

#define NO_LED	0
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC

;		TITLE	""
		LIST P=16F84

		INCLUDE	"PicReg.equ"
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
		GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit
		MOVLW	0x00
		CALL	SetPowerLevel

; Place power-on frequency calibration here - not implemented

;;		CALL	SetInterruptValues
;;		CALL	EnableInterrupts

		BCF	Flag,_ZeroState
MainCycle:
		CLRWDT

		BTFSC	Flag,_ZeroState
		GOTO	MC00

		BTFSS	PORTB,_AC
		BSF	Flag,_ZeroVoltage	; set flag if zero voltage detected

		BTFSS	Flag,_ZeroVoltage	;
		GOTO	Int1
; Clear zero voltage flag
		BCF	Flag,_ZeroVoltage
		BSF	Flag,_ZeroState
;
		CALL	PowerOff
MC00:
		CLRWDT
		BTFSS	PORTB,_AC	; waining for non-zero voltage
		GOTO	MC_Ret

		BCF	Flag,_ZeroState	; reset flag

		MOVF	PowerLevel,f
		BTFSC	STATUS,Z
		GOTO	MC01

		MOVF	PowerLevel,w
		CALL	CalibratedDelay

;;	BTFSC	Flag,_AbnormalFinish
;;	GOTO	HandleAbnormal

		MOVF	PowerLevel,f
		BTFSS	STATUS,Z
		CALL	PowerOn

;HandleAbnormal:
MC01:
		CALL	FlashRedLED

		CALL	CheckButtons
		CALL	UpdateScreen

Int1:

MC_Ret:
		GOTO	MainCycle

;--------------------------------------------------------------------
CalibratedDelay:
		BCF	Flag,_AbnormalFinish
; in 40-mks intervals
		CALL	GetTimingValue
		MOVWF	CalibratedDelayValue
CalibratedDelay01:
		CALL	Delay36mks
		DECFSZ	CalibratedDelayValue,f	;2
		GOTO	CalibratedDelay01	;2
;		NOP
CalibratedDelayRet:		
		RETURN				; 2+2

;--------------------------------------------------------------------
Delay36mks:
	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher

	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher
;		GOTO	$+1
	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher
;		GOTO	$+1
	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher
;		GOTO	$+1
	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher
;		GOTO	$+1
	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher
;		GOTO	$+1
	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher
;		GOTO	$+1
	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher
;		GOTO	$+1	; 16

	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher
;		GOTO	$+1
	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher
;		GOTO	$+1
	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher
;		GOTO	$+1
	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher
;		GOTO	$+1
	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher
;		GOTO	$+1
	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher
;		GOTO	$+1
	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher
;		GOTO	$+1
	BTFSS	PORTB,_AC		; 0 if zero voltage
	GOTO	Delay36mksFinishRet	; if freq. is higher
;		GOTO	$+1	; 16
		RETURN		; 2+2 (incluging CALL)
Delay36mksFinishRet:
;	CLRF	CalibratedDelayValue
;	INCF	CalibratedDelayValue,f
	BSF	Flag,_AbnormalFinish
	BSF	Flag,_ZeroVoltage
	RETURN

;--------------------------------------------------------------------
GetTimingValue:
		MOVWF	Offset
		SUBLW	.100
		MOVWF	Offset
		
		MOVF	Offset,w		; check for range
		SUBLW	TimingTableEnd-TimingTable-1
		BTFSS	STATUS,C
		GOTO	GetTimingVAlueError		;C=0 if (-)

		MOVLW	LOW TimingTable		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH TimingTable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
GetTimingVAlueError:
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
IntHandle:
		CLRF	INTCON
#if 0
; Disable Interrupts
		BCF	INTCON,GIE	; Disable all interrupts

; Keep WREG and STATUS register
		MOVWF	KeepW
		MOVF	STATUS,w
		MOVWF	KeepSTATUS

		BTFSS	INTCON,INT_Flag	;	1 if interrupt on RB0
		GOTO	Int1
; Clear interrupt flag
		BCF	INTCON,INT_Flag	;	for RB0
; 
		CALL	PowerOff

		MOVF	PowerLevel,w
		CALL	CalibratedDelay

	BTFSC	Flag,_AbnormalFinish
	GOTO	HandleAbnormal

		MOVF	PowerLevel,f
		BTFSS	STATUS,Z
		CALL	PowerOn

HandleAbnormal:
		CALL	FlashRedLED

		CALL	CheckButtons
		CALL	UpdateScreen

Int1:

IntRet:
		MOVF	KeepSTATUS,w
		MOVWF	STATUS
		SWAPF	KeepW,f		; restore WREG
		SWAPF	KeepW,w
#endif
		RETFIE

;------------------- Disable Interrupts -----------------------
#if 0
DisableInterrupts:
		CLRF	INTCON
		MOVF	INTCON,f		; check for zero
		BTFSS	STATUS,Z
		GOTO	DisableInterrupts
		RETURN
#endif
;--------------------------------------------------------------------
#if 0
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

		MOVLW	(1<<NOT_RBPU)
		MOVWF	OPTIONREG
		BCF	STATUS,RP0	; Bank 0
		BCF	INTCON,RTI_Flag	; Clear timer interrupt flag
		RETURN
#endif
;--------------------------------------------------------------------
#if 0
EnableInterrupts:
; Set GIE - Global interrupt Enable bit
; Enable RB0/INT Interrupt
		MOVLW	(1<<GIE)|(1<<INTE) ;B'11010000'
		MOVWF	INTCON
		RETURN

;----------- Set device to enable interrupts to be done automatically -----------
PrepareForInterrupts:
		CALL	DisableInterrupts	; for the case
; Prepare to go
		BCF	INTCON,INT_Flag	; Clear int flag
		CALL	EnableInterrupts
		RETURN

#endif
;--------------------------------------------------------------------
CheckButtons:
		CALL	GetKeys
		MOVWF	temp
		ANDLW	0C0h		;'+' or '-'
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
; deselect all two segments
		BCF	RAMportA,_SelectSegH
		BCF	RAMportA,_SelectSegL
		MOVF	RAMportA,w
		MOVWF	PORTA

		BTFSS	Flag,_SelectDigit
		GOTO	UpdateH
; UpdateL:
		BCF	Flag,_SelectDigit
		MOVF	LEDdataL,w
		ANDLW	0FEh
#if NO_LED
		MOVLW	0xFE
#endif
		MOVWF	RAMportB
		MOVWF	PORTB

		BCF	RAMportA,_SegA
		BTFSC	LEDdataL,0
		BSF	RAMportA,_SegA
		MOVF	RAMportA,w
		MOVWF	PORTA
; SelectSegL
		BSF	RAMportA,_SelectSegL
		MOVF	RAMportA,w
		MOVWF	PORTA
		GOTO	UpdateScreenRet
UpdateH:
		BSF	Flag,_SelectDigit
		MOVF	LEDdataH,w
		ANDLW	0FEh
#if NO_LED
		MOVLW	0xFE
#endif
		MOVWF	RAMportB
		MOVWF	PORTB
		BCF	RAMportA,_SegA
		BTFSC	LEDdataH,0
		BSF	RAMportA,_SegA
		MOVF	RAMportA,w
		MOVWF	PORTA
; SelectSegH
		BSF	RAMportA,_SelectSegH
		MOVF	RAMportA,w
		MOVWF	PORTA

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
RedLEDoff:
		BSF	RAMportA,_RedLED
		GOTO	UpdatePortA

;--------------------------------------------------------------------
; Flash the red led according to PowerLevel 
; the more power the higher flash frequency

FlashRedLED:
		MOVF	PowerLevel,f
		BTFSS	STATUS,Z
		GOTO	FlashRedLED1
; if PowerLevel=0
;		CALL	RedLEDoff
		BSF	RAMportA,_RedLED
		MOVF	RAMportA,w
		MOVWF	PORTA

		GOTO	FlashRedLED_Ret
FlashRedLED1:
		DECFSZ	FlashRedLED_Counter,f
		GOTO	FlashRedLED_Ret

		MOVF	PowerLevel,w
		SUBLW	.100+1
		
		MOVWF	FlashRedLED_Counter

		MOVLW	1<<_RedLED
		XORWF	RAMportA,f
		MOVF	RAMportA,w
		MOVWF	PORTA
FlashRedLED_Ret:
		RETURN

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
		MOVWF	RAMportAtemp
;		CALL	DeselectSegH
;		CALL	DeselectSegL
		BCF	RAMportA,_SelectSegH
		BCF	RAMportA,_SelectSegL
		MOVF	RAMportA,w
		MOVWF	PORTA

; reprogram PortB for input
		BSF	STATUS,RP0
		MOVLW	_Init_B1
		MOVWF	PORTB	; TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0

		MOVF	Port_B,w
		MOVWF	KeyCode
; reprogram PortB back
		BSF	STATUS,RP0
		MOVLW	_Init_B
		MOVWF	PORTB	; TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0

; Restore the previous port state
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVF	RAMportAtemp,w
		MOVWF	RAMportA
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
		MOVWF	PORTA	; TRISA		;Set data direction for Port_A
		MOVLW	_Init_B
		MOVWF	PORTB	; TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	Port_A		; turn off everything
		CLRF	Port_B		;
		CLRF	RAMportA
		CLRF	RAMportA

		RETURN

;--------------------------------------------------------------------
		END

