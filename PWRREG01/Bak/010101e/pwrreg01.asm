; Date: 01-Jan-2001 Rev. A
;------------------- Project '220VAC Power Regulator (50Hz only)' -------
; F=4.00MHz
; Software implementation (no interrupts)
; Status:

#define NO_LED	0

#define 	PIC16F84	1


		TITLE	"PROJECT"
#if PIC16F84
		LIST P=16F84
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_ON & _PWRTE_ON & _XT_OSC
#else
		LIST P=16C54B
#include <p16c5x.inc>        ; processor specific variable definitions
	__CONFIG   _CP_OFF & _WDT_ON & _XT_OSC
#endif
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

		ORG	0000h

		GOTO	Start		; 0000
#if PIC16F84
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
		GOTO	IntHandle	; 0004
#endif
;--------------------------------------------------------------------
GetTimingValue:
#if PIC16F84
		SUBLW	.100
		MOVWF	Offset
#else
		MOVWF	Offset
		MOVLW	D'100'
		MOVWF	temp
		MOVF	Offset,w
		SUBWF	temp,w
		MOVWF	Offset
#endif
		
#if PIC16F84
		MOVF	Offset,w		; check for range
		SUBLW	TimingTableEnd-TimingTable-1
		BTFSS	STATUS,C
#else
		MOVLW	TimingTableEnd-TimingTable-1
		SUBWF	Offset,w		; check for range
		BTFSC	STATUS,C
#endif
		GOTO	GetTimingValueError		;C=0 if (-)

		MOVLW	LOW TimingTable		;
		ADDWF	Offset,f		; Offset is [00..10h]
#if PIC16F84
		MOVLW	HIGH TimingTable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
#endif		
		MOVF	Offset,w
#if (TimingTableSeg>>8)!=(TimingTableEnd>>8)
	Error "Segment Error"
#endif
TimingTableSeg:
		MOVWF	PCL			; load computed offset in PCL

;--------------------------------------------------------------------
GetTimingValueError:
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
GetLedDigit:
		MOVWF	LED_Digit
#if PIC16F84
		MOVF	LED_Digit,w		; check for range
		SUBLW	LED_Table1_end-LED_Table1-1
		BTFSS	STATUS,C
#else
		MOVLW	LED_Table1_end-LED_Table1-1
		SUBWF	LED_Digit,w		; check for range
		BTFSC	STATUS,C
#endif
		GOTO	LEDerror		;C=0 if (-)
		MOVF	LED_Digit,w
LEDok1:
		MOVWF	Offset
		GOTO	LED1

LEDerror:	MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
		GOTO	LEDok1

LED1:
		MOVLW	LOW LED_Table1		;
		ADDWF	Offset,f		; Offset is [00..10h]
#if PIC16F84
		MOVLW	HIGH LED_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
#endif
		MOVF	Offset,w
#if (LedTable1Seg>>8)!=(LED_Table1_end>>8)
	Error "Segment Error"
#endif
LedTable1Seg:
		MOVWF	PCL			; load computed offset in PCL

;--------------------------------------------------------------------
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
Start:
		GOTO	PowerOnInit
Start01:
; Set initial power level
		MOVLW	0x00
		MOVWF	PowerLevel
		CALL	SetScreen

		MOVLW	((1<<_ButtonCurrentlyPressed)|(1<<_ButtonPressed)|(1<<_ButtonTimeout))^0xFF
		MOVWF	IncButtonStage
		MOVWF	DecButtonStage

		BCF	IncButtonFlags,_ButtonCurrentlyPressed
		BCF	Flag,_ZeroState
;--------------------------------------------------------------------
MainCycle:
		CLRWDT

		BTFSC	Flag,_ZeroState
		GOTO	MC00
; Non-Zero voltage state
		BTFSS	PORTB,_AC
		BSF	Flag,_ZeroVoltage	; set flag if zero voltage detected

		BTFSS	Flag,_ZeroVoltage	;
		GOTO	Int1
; Clear zero voltage flag
		BCF	Flag,_ZeroVoltage
		BSF	Flag,_ZeroState
; POWER OFF
		BCF	RAMportA,_PowerOn
		MOVF	RAMportA,w
		MOVWF	PORTA

; Zero voltage state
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

	BTFSC	Flag,_AbnormalFinish
	GOTO	HandleAbnormal

		MOVF	PowerLevel,f
		BTFSS	STATUS,Z
; POWER ON
		BSF	RAMportA,_PowerOn
		MOVF	RAMportA,w
		MOVWF	PORTA

HandleAbnormal:
MC01:
		CALL	FlashRedLED

#if PIC16F84
		CALL	CheckButtons
#else
		GOTO	CheckButtons
MC01r:
#endif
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
#if PIC16F84
		CALL	Delay36mks
#else
		GOTO	Delay36mks
CalibratedDelay01r:
#endif
		DECFSZ	CalibratedDelayValue,f	;2
		GOTO	CalibratedDelay01	;2
;		NOP
CalibratedDelayRet:		
#if PIC16F84
		RETURN
#else
		RETLW	0x00
#endif

;--------------------------------------------------------------------
#if PIC16F84
IntHandle:
		CLRF	INTCON
		RETFIE
#endif

;--------------------------------------------------------------------
; Flash the red LED according to PowerLevel 
; the more power the higher flash frequency

FlashRedLED:
		MOVF	PowerLevel,f
		BTFSS	STATUS,Z
		GOTO	FlashRedLED1
; if PowerLevel=0
; RedLEDoff
		BSF	RAMportA,_RedLED
		MOVF	RAMportA,w
		MOVWF	PORTA

		GOTO	FlashRedLED_Ret
FlashRedLED1:
		DECFSZ	FlashRedLED_Counter,f
		GOTO	FlashRedLED_Ret

		MOVLW	D'100'+1
		MOVWF	FlashRedLED_Counter
		MOVF	PowerLevel,w
		SUBWF	FlashRedLED_Counter,f
		
		MOVLW	1<<_RedLED
		XORWF	RAMportA,f
		MOVF	RAMportA,w
		MOVWF	PORTA
FlashRedLED_Ret:
#if PIC16F84
		RETURN
#else
		RETLW	0x00
#endif

;--------------------------------------------------------------------
SetScreen:
#if PIC16F84
		MOVF	PowerLevel,w
		SUBLW	.100
#else
		MOVLW	.100
		SUBWF	PowerLevel,w
#endif
		BTFSS	STATUS,Z
		GOTO	SetScreen1
; if 100% power then display 'FF'

		MOVLW	0x0F
		CALL	GetLedDigit
		XORLW	0FFh
		MOVWF	LED_Digit

		MOVF	LED_Digit,w
		MOVWF	LEDdataH
		MOVWF	LEDdataL
		GOTO	SetScreenRet
SetScreen1:
		MOVF	PowerLevel,w
#if PIC16F84
		CALL	Bin2BCD
#else
		GOTO	Bin2BCD
SetScreen1r:
#endif
		SWAPF	BCD_Result,w
		ANDLW	0x0F
		CALL	GetLedDigit
		XORLW	0FFh
		MOVWF	LED_Digit

		MOVF	LED_Digit,w
		MOVWF	LEDdataH

		MOVF	BCD_Result,w
		ANDLW	0fh
		CALL	GetLedDigit

		XORLW	0FFh
		MOVWF	LED_Digit

		MOVF	LED_Digit,w
		MOVWF	LEDdataL

SetScreenRet:		
#if PIC16F84
		RETURN
#else
		RETLW	0x00
#endif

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
#if PIC16F84
		RETURN
#else
		RETLW	0x00
#endif

;--------------------------------------------------------------------
CheckButtons:
#if PIC16F84
		CALL	GetKeys
#else
		GOTO	GetKeys
CheckButtons00r:
#endif
		MOVWF	temp
		ANDLW	0C0h		;'+' or '-'
		BTFSC	STATUS,Z
		GOTO	CheckButtonsRet
		
		MOVF	temp,w
		ANDLW	80h		;'+'
		BTFSS	STATUS,Z
		GOTO	PlusNotPressed
;'Plus' pressed
#if PIC16F84
		CALL	IncPowerLevel
#else
		GOTO	IncPowerLevel
CheckButtons01r:
#endif
		CALL	SetScreen
		GOTO	CheckButtonsRet
PlusNotPressed:
		BCF	IncButtonFlags,_ButtonPressed
		MOVF	temp,w
		ANDLW	40h		;'-'
		BTFSS	STATUS,Z
		GOTO	MinusNotPressed
;'Minus' pressed
#if PIC16F84
		CALL	DecPowerLevel
#else
		GOTO	DecPowerLevel
CheckButtons02r:
#endif
		CALL	SetScreen
		GOTO	CheckButtonsRet
MinusNotPressed:
		BCF	DecButtonFlags,_ButtonPressed
CheckButtonsRet:
#if PIC16F84
		RETURN
#else
		GOTO	MC01r
#endif

;--------------------------------------------------------------------
_ButtonConst	SET	.22
_JitterConst	SET	.3
;--------------------------------------------------------------------
IncPowerLevel:
; check first press
		BTFSC	IncButtonFlags,_ButtonPressed
		GOTO	IncPowerLevel01
; jitter suppress
		INCF	PlusButtonCounterL,f

		MOVLW	_JitterConst
		SUBWF	PlusButtonCounterL,w
		BTFSS	STATUS,C
		GOTO	IncPowerLevelRet
; first press of '+' button detected
		BSF	IncButtonFlags,_ButtonPressed
		CLRF	PlusButtonCounterL
		GOTO	IncPowerLevel03
IncPowerLevel01:
		INCF	PlusButtonCounterL,f

		MOVLW	_ButtonConst
		SUBWF	PlusButtonCounterL,w
		BTFSS	STATUS,C
		GOTO	IncPowerLevelRet

		CLRF	PlusButtonCounterL

; Increment Power Level if possible
IncPowerLevel03:
		MOVLW	D'100'
		SUBWF	PowerLevel,w
		BTFSC	STATUS,C
		GOTO	IncPowerLevelRet
		INCF	PowerLevel,f
		MOVF	PowerLevel,w
IncPowerLevelRet:
#if PIC16F84
		RETURN
#else
		GOTO	CheckButtons01r
#endif


;--------------------------------------------------------------------
DecPowerLevel:
; check first press
		BTFSC	DecButtonFlags,_ButtonPressed
		GOTO	DeccPowerLevel01
; jitter suppress
		INCF	MinusButtonCounterL,f

		MOVLW	_JitterConst
		SUBWF	MinusButtonCounterL,w
		BTFSS	STATUS,C
		GOTO	DecPowerLevelRet
; first press of '-' button detected
		BSF	DecButtonFlags,_ButtonPressed
		CLRF	MinusButtonCounterL
		GOTO	DecPowerLevel03
DeccPowerLevel01:
		INCF	MinusButtonCounterL,f

		MOVLW	_ButtonConst
		SUBWF	MinusButtonCounterL,w
		BTFSS	STATUS,C
		GOTO	DecPowerLevelRet

		CLRF	MinusButtonCounterL
; Decrement Power Level if possible
DecPowerLevel03:
		DECF	PowerLevel,w
		MOVWF	temp
		BTFSC	temp,7
		GOTO	DecPowerLevelRet
		DECF	PowerLevel,f
		MOVF	PowerLevel,w
DecPowerLevelRet:
#if PIC16F84
		RETURN
#else
		GOTO	CheckButtons02r
#endif

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F84
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	PORTA	; TRISA		; Set data direction for PORTA
		MOVLW	_Init_B
		MOVWF	PORTB	; TRISB		; Set data direction for PORTB
		BCF	STATUS,RP0
#else
		MOVLW	_Init_A
		TRIS	PORTA
		MOVLW	_Init_B
		TRIS	PORTB
#endif
		CLRF	PORTA		; turn off everything
		CLRF	PORTB		;
		CLRF	RAMportA
		CLRF	RAMportA
		GOTO	Start01

;--------------------------------------------------------------------
GetKeys:
; turn off LEDs (it is necessary for keys scan)
		MOVF	RAMportA,w
		MOVWF	RAMportAtemp

		BCF	RAMportA,_SelectSegH
		BCF	RAMportA,_SelectSegL
		MOVF	RAMportA,w
		MOVWF	PORTA

; reprogram PortB for input
#if PIC16F84
		BSF	STATUS,RP0
		MOVLW	_Init_B1
		MOVWF	PORTB	; TRISB		; Set data direction for PORTB
		BCF	STATUS,RP0
#else
		MOVLW	_Init_B1
		TRIS	PORTB
#endif

		MOVF	PORTB,w
		MOVWF	KeyCode
; reprogram PortB back
#if PIC16F84
		BSF	STATUS,RP0
		MOVLW	_Init_B
		MOVWF	PORTB	; TRISB		;Set data direction for PORTB
		BCF	STATUS,RP0
#else
		MOVLW	_Init_B
		TRIS	PORTB
#endif
; Restore the previous port state
		MOVF	RAMportB,w
		MOVWF	PORTB
		MOVF	RAMportAtemp,w
		MOVWF	RAMportA
		MOVF	KeyCode,w
#if PIC16F84
		RETURN
#else
		GOTO	CheckButtons00r
#endif

;--------------------------------------------------------------------
;----------------- Bin to BCD Conversion ------------------
Bin2BCD:
		clrf	BCD_temp	;
Display_100:
		incf	BCD_temp,f
#if PIC16F84
		addlw	.156		; == -100
#else
		MOVWF	temp
		MOVLW	.156		; == -100
		ADDWF	temp,w
#endif
		BTFSC	STATUS,C
		GOTO	Display_100	
		decf	BCD_temp,f
#if PIC16F84
		addlw	.100
#else
		MOVWF	temp
		MOVLW	.100
		ADDWF	temp,w
#endif

; error if WREG is not zero (overflow condition)

		clrf	BCD_temp
Display_10
		incf	BCD_temp,f
#if PIC16F84
		addlw	.246		; == -10
#else
		MOVWF	temp
		MOVLW	.246		; == -10
		ADDWF	temp,w
#endif
		BTFSC	STATUS,C
		GOTO	Display_10
		decf	BCD_temp,f
#if PIC16F84
		addlw	.10
#else
		MOVWF	temp
		MOVLW	.10
		ADDWF	temp,w
#endif
		MOVWF	temp
; OutHighNibble		
		SWAPF	BCD_temp,w
		MOVWF	BCD_Result
		MOVF	temp,w

		MOVWF	BCD_temp

		MOVWF	temp
; OutLowNibble		
		MOVF	BCD_temp,w
		IORWF	BCD_Result,f
		MOVF	temp,w

		MOVF	BCD_Result,w
#if PIC16F84
		RETURN
#else
		GOTO	SetScreen1r
#endif

;--------------------------------------------------------------------
Delay36mks:
		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher

		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher

		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher

		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher

		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher

		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher

		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher

		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher
; 16

		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher

		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher

		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher

		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher

		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher

		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher

		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher

		BTFSS	PORTB,_AC		; 0 if zero voltage
		GOTO	Delay36mksFinishRet	; if freq. is higher
; 16
#if PIC16F84
		RETURN		; 2+2 (incluging CALL)
#else
		GOTO	CalibratedDelay01r
#endif
Delay36mksFinishRet:
		BSF	Flag,_AbnormalFinish
		BSF	Flag,_ZeroVoltage
#if PIC16F84
		RETURN
#else
		GOTO	CalibratedDelay01r
#endif

;--------------------------------------------------------------------
		END

