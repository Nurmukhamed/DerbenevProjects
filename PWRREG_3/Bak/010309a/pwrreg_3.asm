; Date: 09-Mar-2001 Rev. B
;------------------- Project '3 Phase 220VAC Power Regulator (50Hz only)' -------
; F=4.00MHz
; Software implementation (no interrupts)
; Status: 

#define 	PIC16F84	1
#define DEBUG	0


		TITLE	"PROJECT"
		LIST P=16F84
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC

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
		RETLW	.255	; 100%
TimingTableEnd:

;--------------------------------------------------------------------
GetTimingValue:
		SUBLW	.100
		MOVWF	Offset
		
		MOVLW	TimingTableEnd-TimingTable-1
		SUBWF	Offset,w		; check for range
		BTFSC	STATUS,C

		GOTO	GetTimingValueError		;C=0 if (-)

		MOVLW	LOW TimingTable		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH TimingTable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w
#if (TimingTableSeg>>8)!=(TimingTableEnd>>8)
	Error "Segment Error"
#endif
TimingTableSeg:
		MOVWF	PCL			; load computed offset in PCL

;--------------------------------------------------------------------
GetTimingValueError:
		GOTO	$

;--------------------------------------------------------------------
GetLedDigit:
#if 0
; Range check
		MOVWF	LED_Digit

		MOVLW	LED_Table1_end-LED_Table1-1
		SUBWF	LED_Digit,w		; check for range
		BTFSC	STATUS,C

		GOTO	LEDerror		;C=0 if (-)
		MOVF	LED_Digit,w
LEDok1:
#endif
		MOVWF	Offset
;		GOTO	LED1
;
;LEDerror:	MOVLW	LED_Table1_end-LED_Table1-1 ; last value from table
;		GOTO	LEDok1

LED1:
		MOVLW	LOW LED_Table1		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH LED_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH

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
		CALL	PowerOnInit

; Set initial power level
#if 0
	movlw	0x00
	MOVWF	PowerLevel
	CALL	SetScreen
	CALL	UpdateScreen
aaa: 	clrwdt
	goto aaa
#endif
		MOVLW	D'05'
		MOVWF	PowerLevel

		CALL	GetTimingValue
		MOVWF	PowerLevelCounter

		CALL	SetScreen
		CALL	UpdateScreen

		MOVLW	0x00		; (1<<_ButtonPressed)^0xFF
		MOVWF	IncButtonStage
		MOVWF	DecButtonStage

		MOVLW	0x00	;((1<<_ZeroState0)|(1<<_ZeroState1)(1<<_ZeroState2))^0xFF
		MOVWF	Flag
		CLRF	Counter0
		CLRF	Counter1
		CLRF	Counter2
#if 0
aaa:
		CLRWDT
		CALL	Delay
		CALL	CheckButtons	;
		CALL	UpdateScreen	; 30
		GOTO	aaa
#endif

;--------------------------------------------------------------------
MainCycle:
Main01_Phase0:
#if 1
;# First CheckPoint
		CLRWDT
		BTFSC	Flag,_ZeroState0
		GOTO	ZeroVoltageState0
NonZeroVoltageState0:
; Non-Zero voltage state
; check for voltave transition (from High to Low)
		BTFSS	Flag,_ZeroVoltage0	;
		GOTO	Ph01_Proc		; if non-zero voltage
; zero voltage detected
		BSF	Flag,_ZeroState0	; transition to ZeroState
; POWER OFF
		BCF	RAMportA,_Phase0
		MOVF	RAMportA,w
		MOVWF	PORTA
; Set Timing counter for Phase0
		MOVF	PowerLevelCounter,w
		MOVWF	Counter0
		BCF	Flag,_ZeroVoltage0	;
		GOTO	M01_Ret
; if non-zero voltage then check elapsed time
Ph01_Proc:
		MOVF	Counter0,f	; check for zero
		BTFSS	STATUS,Z
		GOTO	Ph01_Proc01
; if Countdown completed
; POWER ON (enable output signal)
		BSF	RAMportA,_Phase0
		MOVF	RAMportA,w
		MOVWF	PORTA
		NOP
		GOTO	M01_Ret
; PWM Counter 0 is not zero
Ph01_Proc01:
		DECF	Counter0,f
		GOTO	M01_Ret
; Zero voltage state
ZeroVoltageState0:
		BTFSC	Flag,_ZeroVoltage0	; waiting for non-zero voltage
		GOTO	Ph01z01			; zero voltage
; non-zero voltage
		BCF	Flag,_ZeroState0	; transition to NonZeroState
Ph01z01:
; initialize Timing Counter
		MOVF	PowerLevelCounter,w
		MOVWF	Counter0
		BCF	Flag,_ZeroVoltage0
		NOP
		GOTO	M01_Ret
; Handle next phase

;# Second CheckPoint (13 cycles)
M01_Ret:
; Second Phase Handling
		BTFSC	Flag,_ZeroState1
		GOTO	ZeroVoltageState1
NonZeroVoltageState1:
; Non-Zero voltage state
; check for voltave transition (from High to Low)
		BTFSS	Flag,_ZeroVoltage1	;
		GOTO	Ph02_Proc		; if non-zero voltage
; zero voltage detected
		BSF	Flag,_ZeroState1	; transition to ZeroState
; POWER OFF
		BCF	RAMportA,_Phase1
		MOVF	RAMportA,w
		MOVWF	PORTA
; Set Timing counter for Phase1
		MOVF	PowerLevelCounter,w
		MOVWF	Counter1
		BCF	Flag,_ZeroVoltage1	;
		GOTO	M02_Ret
; if non-zero voltage then check elapsed time
Ph02_Proc:
		MOVF	Counter1,f	; check for zero
		BTFSS	STATUS,Z
		GOTO	Ph01_Proc02
; if Countdown completed
; POWER ON (enable output signal)
		BSF	RAMportA,_Phase1
		MOVF	RAMportA,w
		MOVWF	PORTA
		NOP
		GOTO	M02_Ret
; PWM Counter 1 is not zero
Ph01_Proc02:
		DECF	Counter1,f
		GOTO	M02_Ret
; Zero voltage state
ZeroVoltageState1:
		BTFSC	Flag,_ZeroVoltage1	; waiting for non-zero voltage
		GOTO	Ph01z02			; zero voltage
; non-zero voltage
		BCF	Flag,_ZeroState1	; transition to NonZeroState
Ph01z02:
; initialize Timing Counter
		MOVF	PowerLevelCounter,w
		MOVWF	Counter1
		BCF	Flag,_ZeroVoltage1
		NOP
		GOTO	M02_Ret
; Handle next phase
M02_Ret:

; Third Phase Handling
		BTFSC	Flag,_ZeroState2
		GOTO	ZeroVoltageState2
NonZeroVoltageState2:
; Non-Zero voltage state
; check for voltave transition (from High to Low)
		BTFSS	Flag,_ZeroVoltage2	;
		GOTO	Ph03_Proc		; if non-zero voltage
; zero voltage detected
		BSF	Flag,_ZeroState2	; transition to ZeroState
; POWER OFF
		BCF	RAMportA,_Phase2
		MOVF	RAMportA,w
		MOVWF	PORTA
; Set Timing counter for Phase2
		MOVF	PowerLevelCounter,w
		MOVWF	Counter2
		BCF	Flag,_ZeroVoltage2	;
		GOTO	M03_Ret
; if non-zero voltage then check elapsed time
Ph03_Proc:
		MOVF	Counter2,f	; check for zero
		BTFSS	STATUS,Z
		GOTO	Ph01_Proc03
; if Countdown completed
; POWER ON (enable output signal)
		BSF	RAMportA,_Phase2
		MOVF	RAMportA,w
		MOVWF	PORTA
		NOP
		GOTO	M03_Ret
; PWM Counter 2 is not zero
Ph01_Proc03:
		DECF	Counter2,f
		GOTO	M03_Ret
; Zero voltage state
ZeroVoltageState2:
		BTFSC	Flag,_ZeroVoltage2	; waiting for non-zero voltage
		GOTO	Ph01z03			; zero voltage
; non-zero voltage
		BCF	Flag,_ZeroState2	; transition to NonZeroState
Ph01z03:
; initialize Timing Counter
		MOVF	PowerLevelCounter,w
		MOVWF	Counter2
		BCF	Flag,_ZeroVoltage2
		NOP
		GOTO	M03_Ret
; Handle next phase
M03_Ret:
; 13*3 cycles by this point
; delay
		BTFSS	PORTB,_AC0
		BSF	Flag,_ZeroVoltage0	; set flag if zero voltage detected
		BTFSS	PORTB,_AC1
		BSF	Flag,_ZeroVoltage1	; set flag if zero voltage detected
		BTFSS	PORTB,_AC2
		BSF	Flag,_ZeroVoltage2	; set flag if zero voltage detected

		BTFSS	PORTB,_AC0
		BSF	Flag,_ZeroVoltage0	; set flag if zero voltage detected
		BTFSS	PORTB,_AC1
		BSF	Flag,_ZeroVoltage1	; set flag if zero voltage detected
		BTFSS	PORTB,_AC2
		BSF	Flag,_ZeroVoltage2	; set flag if zero voltage detected

		BTFSS	PORTB,_AC0
		BSF	Flag,_ZeroVoltage0	; set flag if zero voltage detected
		BTFSS	PORTB,_AC1
		BSF	Flag,_ZeroVoltage1	; set flag if zero voltage detected
		BTFSS	PORTB,_AC2
		BSF	Flag,_ZeroVoltage2	; set flag if zero voltage detected

		BTFSS	PORTB,_AC0
		BSF	Flag,_ZeroVoltage0	; set flag if zero voltage detected
		BTFSS	PORTB,_AC1
		BSF	Flag,_ZeroVoltage1	; set flag if zero voltage detected
		BTFSS	PORTB,_AC2
		BSF	Flag,_ZeroVoltage2	; set flag if zero voltage detected

		BTFSS	PORTB,_AC0
		BSF	Flag,_ZeroVoltage0	; set flag if zero voltage detected
		BTFSS	PORTB,_AC1
		BSF	Flag,_ZeroVoltage1	; set flag if zero voltage detected
		BTFSS	PORTB,_AC2
		BSF	Flag,_ZeroVoltage2	; set flag if zero voltage detected
#endif
#if 1
; check buttons
		MOVF	PORTB,w
		ANDLW	((1<<_MinusButton)|(1<<_PlusButton))	;'+' or '-'
		SUBLW	((1<<_MinusButton)|(1<<_PlusButton))	;'+' or '-'
		BTFSS	STATUS,Z
		GOTO	CheckButtons0
; no buttons pressed
		GOTO	MainCycle
CheckButtons0:
#endif
		CLRWDT
		CALL	CheckButtons	;
		MOVF	PowerLevel,w
		CALL	GetTimingValue
		MOVWF	PowerLevelCounter

		CALL	UpdateScreen
;		CALL	Delay
 		GOTO	MainCycle

;--------------------------------------------------------------------
Delay:
#if !DEBUG

		MOVLW	0xFF
		MOVWF	temp
Delay01:
		CLRWDT
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		DECFSZ	temp,f
		GOTO	Delay01
#endif
		RETURN

;--------------------------------------------------------------------
IntHandle:
		CLRF	INTCON
		RETFIE

;--------------------------------------------------------------------
SetScreen:
		MOVLW	.100
		SUBWF	PowerLevel,w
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
		CALL	Bin2BCD
	MOVWF	BCD_Result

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
		RETURN

;--------------------------------------------------------------------
; Timing: 30 (incl.CALL)
UpdateScreen:
; reprogram PORTB to output
		BSF	STATUS,RP0
		MOVLW	_Init_B
		MOVWF	PORTB	; TRISB		;Set data direction for PORTB
		BCF	STATUS,RP0
; UpdateL:
		MOVF	LEDdataL,w
;;		MOVWF	RAMportB
		MOVWF	PORTB
; SelectSegL
		BSF	RAMportA,_SelectSegL
		MOVF	RAMportA,w
		MOVWF	PORTA
; DeselectSegL
		BCF	RAMportA,_SelectSegL
		MOVF	RAMportA,w
		MOVWF	PORTA
; UpdateH:
		MOVF	LEDdataH,w
;;		MOVWF	RAMportB
		MOVWF	PORTB
; SelectSegH
		BSF	RAMportA,_SelectSegH
		MOVF	RAMportA,w
		MOVWF	PORTA
; DeselectSegH
		BCF	RAMportA,_SelectSegH
		MOVF	RAMportA,w
		MOVWF	PORTA

; reprogram PORTB to input
		BSF	STATUS,RP0
		MOVLW	_Init_B1
		MOVWF	PORTB	; TRISB		;Set data direction for PORTB
		BCF	STATUS,RP0
		RETURN

;--------------------------------------------------------------------
; Timing: ?? (incl. CALL)
; out: Z=1 if any of the buttons pressed
CheckButtons:
; get buttons state
		MOVF	PORTB,w
		MOVWF	KeyCode

		MOVWF	temp
		ANDLW	((1<<_MinusButton)|(1<<_PlusButton))	;'+' or '-'
		BTFSS	STATUS,Z
		GOTO	CheckButtons01
; return - no buttons pressed
; clear zero flag
		MOVLW	0x01
		ANDLW	0x00
		GOTO	CheckButtonsRet
CheckButtons01:		
		MOVF	temp,w
		ANDLW	(1<<_MinusButton)	;'-'
		BTFSS	STATUS,Z
		GOTO	MinusNotPressed
;'Minus' pressed
		CALL	DecPowerLevel
		CALL	SetScreen
		GOTO	CheckButtonsRet
MinusNotPressed:
		BCF	DecButtonFlags,_ButtonPressed
		MOVF	temp,w
		ANDLW	(1<<_PlusButton)	;'+'
		BTFSS	STATUS,Z
		GOTO	PlusNotPressed
;'Plus' pressed
		CALL	IncPowerLevel
		CALL	SetScreen
		GOTO	CheckButtonsRet
PlusNotPressed:
		BCF	IncButtonFlags,_ButtonPressed
		MOVLW	0x01
		IORLW	0x00	; reset zero flag
		RETURN
CheckButtonsRet:
		ANDLW	0x00	; set zero flag
		RETURN

;--------------------------------------------------------------------
_ButtonConst	SET	.220	;.22
_JitterConst	SET	.3
;--------------------------------------------------------------------
IncPowerLevelRet2:
		NOP
IncPowerLevelRet1:
		GOTO	$+1
		GOTO	$+1
		GOTO	IncPowerLevelRet
IncPowerLevel:
; BEGIN checkpoint
; check first press
		BTFSC	IncButtonFlags,_ButtonPressed
		GOTO	IncPowerLevel01
; jitter suppress
		INCF	PlusButtonCounterL,f

		MOVLW	_JitterConst
		SUBWF	PlusButtonCounterL,w
		BTFSS	STATUS,C
		GOTO	IncPowerLevelRet2
; first press of '+' button detected
		BSF	IncButtonFlags,_ButtonPressed
		GOTO	IncPowerLevel02
IncPowerLevel01:
		INCF	PlusButtonCounterL,f

		MOVLW	_ButtonConst
		SUBWF	PlusButtonCounterL,w
		BTFSS	STATUS,C
		GOTO	IncPowerLevelRet1
IncPowerLevel02:
		CLRF	PlusButtonCounterL
; Increment Power Level if possible
IncPowerLevel03:
		MOVLW	D'100'
		SUBWF	PowerLevel,w
		BTFSC	STATUS,C
		GOTO	IncPowerLevelRet
		INCF	PowerLevel,f
IncPowerLevelRet:
		MOVF	PowerLevel,w
; END CheckPoint (16 cycles)
		RETURN

;--------------------------------------------------------------------
DecPowerLevelRet2:
		NOP
DecPowerLevelRet1:
		GOTO	$+1
		GOTO	$+1
		GOTO	DecPowerLevelRet
DecPowerLevel:
; check first press
		BTFSC	DecButtonFlags,_ButtonPressed
		GOTO	DecPowerLevel01
; jitter suppress
		INCF	MinusButtonCounterL,f

		MOVLW	_JitterConst
		SUBWF	MinusButtonCounterL,w
		BTFSS	STATUS,C
		GOTO	DecPowerLevelRet2
; first press of '-' button detected
		BSF	DecButtonFlags,_ButtonPressed
		GOTO	DecPowerLevel02
DecPowerLevel01:
		INCF	MinusButtonCounterL,f

		MOVLW	_ButtonConst
		SUBWF	MinusButtonCounterL,w
		BTFSS	STATUS,C
		GOTO	DecPowerLevelRet1
DecPowerLevel02:
		CLRF	MinusButtonCounterL
; Decrement Power Level if possible
DecPowerLevel03:
		DECF	PowerLevel,w
		MOVWF	temp
		BTFSC	temp,7
		GOTO	DecPowerLevelRet
		DECF	PowerLevel,f
DecPowerLevelRet:
		MOVF	PowerLevel,w
; END CheckPoint (16 cycles)
		RETURN

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	PORTA	; TRISA		; Set data direction for PORTA
		MOVLW	_Init_B1
		MOVWF	PORTB	; TRISB		; Set data direction for PORTB
		BCF	STATUS,RP0

		CLRF	PORTA		; turn off everything
		CLRF	PORTB		;
		CLRF	RAMportA
		CLRF	RAMportB
		RETURN

;--------------------------------------------------------------------
;----------------- Bin to BCD Conversion ------------------
Bin2BCD:
#if 1
#if 0
		MOVWF	BCD_temp
; Range check
		MOVLW	Bin2BCD_TableEnd-Bin2BCD_Table-1
		SUBWF	BCD_temp,w		; check for range
		BTFSC	STATUS,C

		GOTO	Bin2BCD_Error		;C=0 if (-)
		MOVF	BCD_temp,w
Bin2BCD_Ok1:
#endif
		MOVWF	Offset
;		GOTO	Bin2BCD_Lookup
;
;Bin2BCD_Error:	MOVLW	Bin2BCD_TableEnd-Bin2BCD_Table-1	; last value from table
;		GOTO	Bin2BCD_Ok1
;
;Bin2BCD_Lookup:
		MOVLW	LOW Bin2BCD_Table	;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH Bin2BCD_Table
		BTFSC	STATUS,C
		ADDLW	0x01
		MOVWF	PCLATH

		MOVF	Offset,w
;#if (Bin2BCD_Table>>8)!=(Bin2BCD_TableEnd>>8)
;	Error "Segment Error"
;#endif
		MOVWF	PCL			; load computed offset in PCL
#endif

;--------------------------------------------------------------------
Bin2BCD_Table:
		RETLW	0x00
		RETLW	0x01
		RETLW	0x02
		RETLW	0x03
		RETLW	0x04
		RETLW	0x05
		RETLW	0x06
		RETLW	0x07
		RETLW	0x08
		RETLW	0x09
		RETLW	0x10
		RETLW	0x11
		RETLW	0x12
		RETLW	0x13
		RETLW	0x14
		RETLW	0x15
		RETLW	0x16
		RETLW	0x17
		RETLW	0x18
		RETLW	0x19
		RETLW	0x20
		RETLW	0x21
		RETLW	0x22
		RETLW	0x23
		RETLW	0x24
		RETLW	0x25
		RETLW	0x26
		RETLW	0x27
		RETLW	0x28
		RETLW	0x29
		RETLW	0x30
		RETLW	0x31
		RETLW	0x32
		RETLW	0x33
		RETLW	0x34
		RETLW	0x35
		RETLW	0x36
		RETLW	0x37
		RETLW	0x38
		RETLW	0x39
		RETLW	0x40
		RETLW	0x41
		RETLW	0x42
		RETLW	0x43
		RETLW	0x44
		RETLW	0x45
		RETLW	0x46
		RETLW	0x47
		RETLW	0x48
		RETLW	0x49
		RETLW	0x50
		RETLW	0x51
		RETLW	0x52
		RETLW	0x53
		RETLW	0x54
		RETLW	0x55
		RETLW	0x56
		RETLW	0x57
		RETLW	0x58
		RETLW	0x59
		RETLW	0x60
		RETLW	0x61
		RETLW	0x62
		RETLW	0x63
		RETLW	0x64
		RETLW	0x65
		RETLW	0x66
		RETLW	0x67
		RETLW	0x68
		RETLW	0x69
		RETLW	0x70
		RETLW	0x71
		RETLW	0x72
		RETLW	0x73
		RETLW	0x74
		RETLW	0x75
		RETLW	0x76
		RETLW	0x77
		RETLW	0x78
		RETLW	0x79
		RETLW	0x80
		RETLW	0x81
		RETLW	0x82
		RETLW	0x83
		RETLW	0x84
		RETLW	0x85
		RETLW	0x86
		RETLW	0x87
		RETLW	0x88
		RETLW	0x89
		RETLW	0x90
		RETLW	0x91
		RETLW	0x92
		RETLW	0x93
		RETLW	0x94
		RETLW	0x95
		RETLW	0x96
		RETLW	0x97
		RETLW	0x98
		RETLW	0x99
Bin2BCD_TableEnd:
;--------------------------------------------------------------------
		END

