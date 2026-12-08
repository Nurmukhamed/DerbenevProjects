; Date: 2003-0726
;------- Project 'T\VoltMtr1' -------
; Status: functional

;#define CLOCK	D'4000000'	; RC OSC
#define	PIC16F870	1
#define DEBUG	0


			TITLE	"PROJECT"

			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _RC_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

#include	"ram.asm"
#include	"pins.asm"
#include	"const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit

			CALL	SelectNone
			MOVLW	_MinusSign
			CALL	GetLED_Digit
			CALL	FillScreen
			CALL	PowerupDelay

		CALL	SetTimeout
		CALL	ClearElapsedTime
;--------------------------------------------------------------------
MainCycle:
		CLRF	ADC_MaxH
		CLRF	ADC_MaxL
MainCycle01:
		CLRWDT
		CALL	GetADC_A0
#if 1
; compare
		MOVF	ADC_DataS+1,w
		SUBWF	ADC_MaxH,w
		BTFSS	STATUS,Z
		GOTO	CpNz
		MOVF	ADC_DataS+0,w
		SUBWF	ADC_MaxL,w
CpNz:
		BTFSC	STATUS,C
		GOTO	Skip		; ADC_MaxL >= ADC_DataS
; 
#endif
		MOVF	ADC_DataS+0,w
		MOVWF	ADC_MaxL
		MOVF	ADC_DataS+1,w
		MOVWF	ADC_MaxH
		CALL	ClearElapsedTime
Skip:
		BCF	Flag,_Overflow
		CALL	OverflowCheck
		BTFSS	STATUS,Z
		BSF	Flag,_Overflow

		BTFSC	Flag,_Overflow
		CALL	Overvoltage
		BTFSC	Flag,_Overflow
		GOTO	Skip1

		MOVF	ADC_MaxL,w
		MOVWF	ADC_DataS+0
		MOVF	ADC_MaxH,w
		MOVWF	ADC_DataS+1
		CALL	CalculateVoltage
		CALL	DisplayVoltage
Skip1:
;		CALL	DisplayHexResult
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	MainCycle01

		GOTO	MainCycle
;--------------------------------------------------------------------
Overvoltage:
; display overflow condition
 			CALL	GetSym_P_R
			MOVWF	Digit2
			MOVLW	0x0E
			CALL	GetLED_Digit
			MOVWF	Digit1
 			CALL	GetSym_P
			MOVWF	Digit0
			RETURN
;--------------------------------------------------------------------
; in: ADC_DataS+0 (low), ADC_DataS+1 (high)
; zero flag is set if result is OK
OverflowCheck:
; Compare higher bytes
			MOVLW	HIGH	_MaxADC_Data
			SUBWF	ADC_DataS+1,w
			BTFSS	STATUS,Z
			GOTO	OverflowCheckNZ
; Compare lower bytes
			MOVLW	LOW	_MaxADC_Data
			SUBWF	ADC_DataS+0,w
OverflowCheckNZ:
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	OverflowCheckOK
; param >=max
			BCF	STATUS,Z
			RETLW	0x01
OverflowCheckOK:
			BSF	STATUS,Z
			RETLW	0x00
			
;--------------------------------------------------------------------
_Timeout		EQU	D'1050'		;
_TimeoutG		EQU	D'0'
SetTimeout:
			MOVLW	_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearElapsedTime:
			CLRF	ElapsedTimeG
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCFSZ	ElapsedTimeH,f
			GOTO	IncElapsedTimeRet
			INCF	ElapsedTimeG,f
			RETURN
IE0:
			GOTO	IncElapsedTimeRet
IncElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
; Fixed timing: 25 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	TimeoutG,w		;
			SUBWF	ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,C
			GOTO	TE_ExitG		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSS	STATUS,Z
			GOTO	TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
			NOP
; Compare higher bytes
; 18 cycles (incl. CALL)
;TimeoutCheck:
			MOVF	TimeoutH,w		;
			SUBWF	ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,C
			GOTO	TE_Exit01		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSC	STATUS,Z
			GOTO	CompareL
			GOTO	Timeout01		; ElapsedTimeH>SpecifiedTimeH
Timeout01:
			GOTO	$+1
			GOTO	Timeout
TE_TimeoutG:
			GOTO	$+1
TE_ExitG:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
TE_Exit01:
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	TE_Exit
CompareL:
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
Timeout:
			NOP
			ANDLW	0x00
			RETURN			; Timeout has been reached
TE_Exit:
			MOVLW	0x01
			IORLW	0x00		; Timeout hasn't been reached
			RETURN

;--------------------------------------------------------------------
; in: ResultS.ResultD - nn.dd (decimal)
; ResultS+0(LSB),ResultS+1(MSB) - voltage (integer)
; ResultD+0(LSB),ResultD+1(MSB)=0 - hundredth (integer)
DisplayVoltage:
;--------------------------------------------------------------------
; displays ResultS.ResultD (in decimal)
DisplayVoltage:
            MOVF    ResultS+1,f
            BTFSS   STATUS,Z
            GOTO    DisplayVoltageOutOfRange

            MOVF    ResultS+0,w
            SUBLW   _MaxVoltage
            BTFSS   STATUS,C
            GOTO    DisplayVoltageOutOfRange
            SUBLW   _MaxVoltage

            CALL    Bin2BCD
	MOVWF	temp
	SWAPF	temp,w
	ANDLW	0x0F
	BTFSC	STATUS,Z
	MOVLW	_SpaceSign	; replace first '0' by ' ' if needed
	CALL	GetLED_Digit
	MOVWF	Digit2
	MOVF	temp,w
	ANDLW	0x0F
	CALL	GetLED_Digit
	MOVWF	Digit1
	BCF	Digit1,_SegH	; active low

            MOVF    ResultD+1,f
            BTFSS   STATUS,Z
            GOTO    DisplayVoltageOutOfRange

            MOVF    ResultD+0,w
            SUBLW   D'99'
            BTFSS   STATUS,C
            GOTO    DisplayVoltageOutOfRange
            SUBLW   D'99'
            CALL    Bin2BCD

	MOVWF	temp
	SWAPF	temp,w
	ANDLW	0x0F
	CALL	GetLED_Digit
	MOVWF	Digit0
            RETURN
DisplayVoltageOutOfRange:
		GOTO	Overvoltage
;		MOVLW	_ParamOutOfRange
;		GOTO	CriticalError
;--------------------------------------------------------------------
#include		"bin2bcd.asm"

;--------------------------------------------------------------------
;CalculateVoltage:
#include		"adc_math.asm"

;--------------------------------------------------------------------
; in: ADC_DataS+0(LSB), ADC_DataS+1(MSB)
DisplayHexResult:
			MOVF	ADC_DataS+1,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit2

			SWAPF	ADC_DataS+0,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1
			MOVF	ADC_DataS+0,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
PowerupDelay:
			CALL	Delay
			CALL	Delay
			RETURN

;--------------------------------------------------------------------
_DelayConst1		EQU	0x1800
Delay:
			MOVLW	HIGH	_DelayConst1
			MOVWF	DelayValH
			MOVLW	LOW	_DelayConst1
			MOVWF	DelayValL
Delay_01:
			CALL	RefreshScreen

			DECF	DelayValL,f
			MOVLW	0xFF
			SUBWF	DelayValL,w
			BTFSS	STATUS,Z
			GOTO	Delay_01
			DECF	DelayValH,f
			MOVLW	0xFF
			SUBWF	DelayValH,w
			BTFSS	STATUS,Z
			GOTO	Delay_01
DelayRet:
			RETURN

;--------------------------------------------------------------------
MeasureVoltage:
#if 0
_TestADC    EQU D'100'
            MOVLW   HIGH    _TestADC
            MOVWF   ADC_DataS+1
            MOVLW   LOW    _TestADC
            MOVWF   ADC_DataS+0
            RETURN
#endif
;--------------------------------------------------------------------
_NumberOfSamples		EQU	D'16'
; out: ADC_DataS+0(LSB), ADC_DataS+1(MSB)
GetADC_Data:
			CLRF	ADC_DataH_temp
			CLRF	ADC_DataL_temp
			MOVLW	_NumberOfSamples
			MOVWF	SampleCounter
GetADC_Data01:
			CALL	GetADC_A0
			MOVF	ADC_DataS+0,w
			ADDWF	ADC_DataL_temp,f
			BTFSC	STATUS,C
			INCF	ADC_DataH_temp,f
			MOVF	ADC_DataS+1,w
			ADDWF	ADC_DataH_temp,f

			DECFSZ	SampleCounter,f
			GOTO	GetADC_Data01
#if _NumberOfSamples==D'16'
; result is /16
			SWAPF	ADC_DataL_temp,w
			ANDLW	0x0F
			MOVWF	ADC_DataS+0
			SWAPF	ADC_DataH_temp,w
			ANDLW	0xF0
			IORWF	ADC_DataS+0,f
;
			SWAPF	ADC_DataH_temp,w
			ANDLW	0x0F
			MOVWF	ADC_DataS+1
#else
	ERROR	"Unsupported value"
#endif
			RETURN

;--------------------------------------------------------------------
_ADC_Timeout		EQU	0xFFFF
; out: ADC_DataS+0(LSB), ADC_DataS+1(MSB)
GetADC_A0:
			BCF	PIR1,ADIF
;			MOVLW	(1<<ADON)		; OSC/2 - does not work correctly
;			MOVLW	(1<<ADON)|(1<<ADCS1)|(1<<ADCS0)	; RC - works ok
;			MOVLW	(1<<ADON)|(1<<ADCS1)	; OSC/32 - ok
			MOVLW	(1<<ADON)|(1<<ADCS0)	; OSC/8 - ok
			MOVWF	ADCON0
			GOTO	$+1
			BSF	ADCON0,GO
;
			MOVLW	HIGH	_ADC_Timeout
			MOVWF	ADC_CounterH
			MOVLW	LOW	_ADC_Timeout
			MOVWF	ADC_CounterL
GetADC_A0_01:
			BTFSS	ADCON0,NOT_DONE
			GOTO	GetADC_A0_02
;	can do something here while waiting
	CALL	RefreshScreen
			DECF	ADC_CounterL,f
			MOVLW	0xFF
			SUBWF	ADC_CounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_CounterL,f
			MOVF	ADC_CounterL,w
			IORWF	ADC_CounterH,w
			BTFSC	STATUS,Z
			GOTO	ADC_TimeoutError
			GOTO	GetADC_A0_01
GetADC_A0_02:
; get result
			MOVF	ADRESH,w
			MOVWF	ADC_DataS+1
			BSF	STATUS,RP0
			MOVF	ADRESL & 0x7F,w
			BCF	STATUS,RP0
			MOVWF	ADC_DataS+0
			RETURN

ADC_TimeoutError:
; clear result
;	MOVLW   0x00
;	MOVWF   ADC_DataS+0
;	MOVWF   ADC_DataS+0
			MOVLW   _ADC_TimeoutError
			GOTO	CriticalError

;--------------------------------------------------------------------
RefreshScreen:
;
	MOVLW	(1<<_ChargePump)
	XORWF	RAMportB,f

			CLRWDT
			INCF	RefreshCounter,f
			MOVLW	D'3'	; number of screen digits
			SUBWF	RefreshCounter,w
			BTFSC	STATUS,Z
			CLRF	RefreshCounter

			MOVF	RefreshCounter,w
			MOVWF	Offset
			SUBLW	D'4'
			BTFSS	STATUS,C
			GOTO	SelectNone
			MOVLW	LOW Select_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Select_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
Select_Table1:
			GOTO	Refresh0
			GOTO	Refresh1
			GOTO	Refresh2
;--------------------------------------------------------------------
Refresh0:
			CALL	SelectNone
			GOTO	$+1
			MOVF	Digit0,w
			MOVWF	PORTC
			CALL	Select0
			RETURN
Refresh1:
			CALL	SelectNone
			GOTO	$+1
			MOVF	Digit1,w
			MOVWF	PORTC
			CALL	Select1
			RETURN
Refresh2:
			CALL	SelectNone
			GOTO	$+1
			MOVF	Digit2,w
			MOVWF	PORTC
			CALL	Select2
			RETURN

;--------------------------------------------------------------------
SelectNone:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)
			IORWF	RAMportB,f
			GOTO	UpdatePortB
;--------------------------------------------------------------------
Select0:
			MOVLW	(1<<_NotSelect0)^0xFF
			ANDWF	RAMportB,f
			GOTO	UpdatePortB
Select1:
			MOVLW	(1<<_NotSelect1)^0xFF
			ANDWF	RAMportB,f
			GOTO	UpdatePortB
Select2:
			MOVLW	(1<<_NotSelect2)^0xFF
			ANDWF	RAMportB,f
			GOTO	UpdatePortB
;--------------------------------------------------------------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortC:
			MOVWF	RAMportCtemp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	RAMportCtemp,w
			RETURN
;--------------------------------------------------------------------
FillScreen:
			MOVWF	Digit2
			MOVWF	Digit1
			MOVWF	Digit0
			RETURN

;--------------------------------------------------------------------
GetLED_Digit:
			MOVWF	LED_Digit
;			MOVF	LED_Digit,w		; check for range
			SUBLW	LED_Table1_end-LED_Table1-1
			BTFSS	STATUS,C
			GOTO	LEDerror		;C=0 if (-)
			MOVF	LED_Digit,w
LEDok1:
			MOVWF	Offset
			CALL	LED1
;			BTFSS	ElapsedTimeL,0
;			IORLW	80h		; Set segment H
;			MOVWF	_LED_Data
			RETURN	

LEDerror:		MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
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
			RETLW	B'00111111'^0xFF		; 0	00
			RETLW	B'00000110'^0xFF		; 1	01
			RETLW	B'01011011'^0xFF		; 2	02
			RETLW	B'01001111'^0xFF		; 3	03
			RETLW	B'01100110'^0xFF		; 4	04
			RETLW	B'01101101'^0xFF		; 5	05
			RETLW	B'01111101'^0xFF		; 6	06
			RETLW	B'00100111'^0xFF		; 7	07
			RETLW	B'01111111'^0xFF		; 8	08
			RETLW	B'01101111'^0xFF		; 9	09
GetSym_A:		RETLW	B'01110111'^0xFF		; A	0A
			RETLW	B'01111100'^0xFF		; b	0B
GetSym_C:		RETLW	B'00111001'^0xFF		; C	0C
GetSym_d:		RETLW	B'01011110'^0xFF		; d	0D
			RETLW	B'01111001'^0xFF		; e	0E
			RETLW	B'01110001'^0xFF		; f	0F
GetSym_Space:		RETLW	B'00000000'^0xFF		; ' '	10
GetSym_Minus:		RETLW	B'01000000'^0xFF		; '-'	11
GetSym_Degree:		RETLW	B'01100011'^0xFF		; 'o' (upper)	12
			RETLW	B'00111110'^0xFF		; 'U'	13 Out of Range
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_O_Sign			EQU	12h			; 'o'
_U_Sign			EQU	13h			; 'U'

GetSym_L:		RETLW	B'00111000'^0xFF		; L
GetSym_n:		RETLW	B'01010100'^0xFF		; n
GetSym_c:		RETLW	B'01011000'^0xFF		; c
GetSym_P:		RETLW	B'01110011'^0xFF		; 'P'
GetSym_H:		RETLW	B'01110110'^0xFF		; 'H'
GetSym_r:		RETLW	B'01010000'^0xFF		; 'r'
GetSym_I:		RETLW	B'00110000'^0xFF		; 'I'
GetSym_Y:		RETLW	B'01101110'^0xFF		; 'Y'
GetSym_P_R:		RETLW	B'00110111'^0xFF		; '¦'

;--------------------------------------------------------------------
; displays error code and stops
CriticalError:
			MOVWF	ErrorCode
			MOVLW	0x0E
			CALL	GetLED_Digit
			MOVWF	Digit2
			SWAPF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1
			MOVF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0
CriticalError01:
			CLRWDT
			CALL	RefreshScreen
			GOTO	CriticalError01
;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
;			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
;			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVLW	(1<<ADFM)|(1<<PCFG0)|(1<<PCFG2)|(1<<PCFG3)
;			MOVLW	(1<<ADFM)|(1<<PCFG2)
			MOVWF	ADCON1 & 0x7F

; initialize ports
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0
; initialize ports

			MOVLW	0x00
			MOVWF	RAMportC
			MOVWF	PORTC

			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)
			MOVWF	RAMportB
			MOVWF	PORTB

			MOVLW	0x00
			MOVWF	RAMportA
			MOVWF	PORTA

; initialize variables

			RETURN

;--------------------------------------------------------------------
			END
