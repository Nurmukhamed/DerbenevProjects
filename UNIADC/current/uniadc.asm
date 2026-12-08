; Date: 2003-0831
;------- Project 'Sample PIC16F819' -------
; Status: OK

#define CLOCK	D'4000000' ; INTRC
#define	PIC16F819	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _INTRC_IO & _MCLR_OFF & _LVP_OFF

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

			CALL	Init
#if DEBUG
		MOVLW	0x00
		CALL	GetLED_Digit
		MOVWF	Digit0
		MOVLW	0x01
		CALL	GetLED_Digit
		MOVWF	Digit1
		MOVLW	0x02
		CALL	GetLED_Digit
		MOVWF	Digit2
		MOVLW	0x03
		CALL	GetLED_Digit
		MOVWF	Digit3

#endif
			CALL	CollectADC_DataInit
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	CollectADC_Data
			CALL	RefreshScreen
			GOTO	MainCycle

;--------------------------------------------------------------------
Init:
		CALL	GetSym_Minus
		MOVWF	Digit3
		MOVWF	Digit2
		MOVWF	Digit1
		MOVWF	Digit0

			CALL	LED_RefreshInit
			CALL	CollectADC_DataInit
			RETURN
;--------------------------------------------------------------------
CollectADC_DataInit:
			CALL	SetADC_InitState
			RETURN
;--------------------------------------------------------------------
CollectADC_Data:
;--------------------------------------------------------------------
; Fixed Timing: 14 cycles (Not incl. CALL)
ADC_Branch:
			MOVLW	_NumberOfADC_States
			SUBWF	ADC_ProcessState,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	ADC_BranchError		; C=0 if (-)
			MOVF	ADC_ProcessState,w
			MOVWF	Offset

			MOVLW	LOW ADC_BranchTable		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH ADC_BranchTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
ADC_BranchTable:
_ADC_InitState		EQU	($-ADC_BranchTable)
			GOTO	ADC_InitState		; 0
_ADC_StartState		EQU	($-ADC_BranchTable)
			GOTO	ADC_StartState
_ADC_GetState		EQU	($-ADC_BranchTable)
			GOTO	ADC_GetState
_ADC_CalculateResults	EQU	($-ADC_BranchTable)
			GOTO	ADC_CalculateResults
_ADC_WaitNextState	EQU	($-ADC_BranchTable)
			GOTO	ADC_WaitNextState
ADC_BranchTable_End	EQU	$
_NumberOfADC_States	EQU	ADC_BranchTable_End-ADC_BranchTable
ADC_BranchError:		
; System error
			MOVLW	_ADC_BranchError	; error code
			GOTO	CriticalError
;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
			MOVLW	0x0E
			CALL	GetLED_Digit
			MOVWF	Digit3
			CALL	GetSym_r
			MOVWF	Digit2
			SWAPF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1
			MOVF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0
; loop here
CriticalError01:
			CLRWDT
			CALL	RefreshScreen
			GOTO	CriticalError01

;--------------------------------------------------------------------
SetADC_InitState:
			MOVLW	_ADC_InitState
			CALL	SetADC_ProcessState
			CALL	ClearADC_Sum
			RETURN
;--------------------------------------------------------------------
SetADC_ProcessState:
			MOVWF	ADC_ProcessState
			RETURN

;--------------------------------------------------------------------
ADC_InitState:
		CALL	ClearADC_Sum
			CALL	ADC_Init
			MOVLW	_ADC_StartState
			CALL	SetADC_ProcessState
			RETURN
;--------------------------------------------------------------------
ADC_StartState:
			CALL	ADC_Start
			MOVLW	_ADC_GetState
			CALL	SetADC_ProcessState
			RETURN
;--------------------------------------------------------------------
ADC_GetState:
			BTFSS	ADCON0,NOT_DONE
			GOTO	ADC_GetState02
;
			GOTO	ADC_GetStateRet
ADC_GetState02:
; get result
			MOVF	ADRESH,w
			MOVWF	ADC_TempDataH
		BSF	STATUS,RP0
			MOVF	ADRESL & 0x7F,w
		BCF	STATUS,RP0
			MOVWF	ADC_TempDataL
; check result range
			MOVLW	HIGH	D'1023'+1
			SUBWF	ADC_TempDataH,w
			BTFSC	STATUS,C
			GOTO	ADC_ResultOutOfRange
; result is OK
#if 0
; we have valid result
; ADC_Sum+=ADC_TempData
		MOVF	ADC_TempDataL,w
		ADDWF	ADC_SumL,f
		MOVF	ADC_TempDataH,w
		BTFSC	STATUS,Z
		INCFSZ	ADC_TempDataH,w
		ADDWF	ADC_SumH,f
		BTFSC	STATUS,C
		INCF	ADC_SumG,f
; store result
		MOVF	ADC_SumG,w
		MOVWF	ADC_ResultH
		MOVF	ADC_SumH,w
		MOVWF	ADC_ResultL
#else
		MOVF	ADC_TempDataH,w
		MOVWF	ADC_ResultH
		MOVF	ADC_TempDataL,w
		MOVWF	ADC_ResultL

#endif
; 
			DECF	ADC_SampleCounter,f
			BTFSS	STATUS,Z		;
			GOTO	ADC_GetStateRet

			MOVLW	_ADC_CalculateResults
			CALL	SetADC_ProcessState
ADC_GetStateRet:
			RETURN
;--------------------------------------------------------------------
ADC_ResultOutOfRange:
			MOVLW	_ADC_DataOutOfRange
			GOTO	CriticalError
;--------------------------------------------------------------------
ADC_CalculateResults:
#if 1
; BCD
		MOVF	ADC_ResultH,w
		MOVWF	BinH
		MOVF	ADC_ResultL,w
		MOVWF	BinL
		CALL	BIN2BCD
; prepare screen
; 3
		SWAPF	bcd2,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	Digit3
; 2
		MOVF	bcd2,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	Digit2
; 1
		SWAPF	bcd3,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	Digit1
; 0
		MOVF	bcd3,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	Digit0
		
#else
; prepare screen
; 3
		SWAPF	ADC_ResultH,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	Digit3
; 2
		MOVF	ADC_ResultH,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	Digit2
; 1
		SWAPF	ADC_ResultL,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	Digit1
; 0
		MOVF	ADC_ResultL,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	Digit0
#endif		
;
			CALL	SetADC_IntervalTimeout
			CALL	ClearElapsedTime
			MOVLW	_ADC_WaitNextState
			CALL	SetADC_ProcessState
			RETURN
;--------------------------------------------------------------------
ADC_WaitNextState:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	ADC_WaitNextStateRet
			MOVLW	_ADC_InitState
			CALL	SetADC_ProcessState
ADC_WaitNextStateRet:
			RETURN

;--------------------------------------------------------------------
ClearADC_Sum:
			CLRF	ADC_SumG
			CLRF	ADC_SumH
			CLRF	ADC_SumL

			CLRF	ADC_SampleCounter

			RETURN
;--------------------------------------------------------------------
ADC_Init:
; init ADC operations

				BSF	STATUS,RP0
; right-justified result
; AN4=D, AN3=VR+, AN2=VR-, AN1=D, AN0=A
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)
				MOVWF	ADCON1	& 0x7F
				BCF	STATUS,RP0

; Frc oscillator
				BSF	ADCON0,ADCS1
				BSF	ADCON0,ADCS0
; select AN0 source
				BCF	ADCON0,CHS2
				BCF	ADCON0,CHS1
				BCF	ADCON0,CHS0

				BSF	ADCON0,ADON
	
				RETURN
;--------------------------------------------------------------------
ADC_Start:
; start ADC operations
			BSF	ADCON0,GO
			RETURN

;--------------------------------------------------------------------
_ADC_IntervalTimeout	EQU	D'1000'		;
_ADC_IntervalTimeoutG	EQU	D'0'
SetADC_IntervalTimeout:
			MOVLW	_ADC_IntervalTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_ADC_IntervalTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_ADC_IntervalTimeout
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
; out: zero flag is set if timeout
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
; Binary to BCD converter

; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (from High to Low
; used RAM locations: bin1, bin2, bcd1, bcd2, bcd3, temp

BIN2BCD:
			movlw .16 
			movwf temp
			clrf bcd1
			clrf bcd2
			clrf bcd3
			GOTO	BIN2BCD_Start

adjdec:
			movlw 0x33
			addwf bcd1,f
			addwf bcd2,f
			addwf bcd3,f

			movlw 0x03
			btfss bcd1,3
			subwf bcd1,f
			btfss bcd2,3
			subwf bcd2,f
			btfss bcd3,3
			subwf bcd3,f

			movlw 0x30
			btfss bcd1,7
			subwf bcd1,f
			btfss bcd2,7
			subwf bcd2,f
			btfss bcd3,7
			subwf bcd3,f

BIN2BCD_Start:
			rlf BinL,f
			rlf BinH,f
			rlf bcd3,f
			rlf bcd2,f
			rlf bcd1,f
			decfsz temp,f
			goto adjdec

; we have BCD result in bcd1,bcd2,bcd3
			RETURN

;--------------------------------------------------------------------
RefreshScreen:
			GOTO	LED_Refresh
;--------------------------------------------------------------------
LED_RefreshInit:
_MaxRefreshValue	EQU	0x3	; 0,1,2,3
; initialize counter
			CLRF	RefreshCounter
;--------------------------------------------------------------------
LED_Refresh:
			INCF	RefreshCounter,w
			SUBLW	_MaxRefreshValue
			BTFSS	STATUS,C
			MOVLW	_MaxRefreshValue
			SUBLW	_MaxRefreshValue
			MOVWF	RefreshCounter

			ADDLW	LOW RefreshTable
			MOVWF	Offset
			MOVLW	HIGH RefreshTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
RefreshTable:
; deselect all
			GOTO	Refresh0
			GOTO	Refresh1
			GOTO	Refresh2
			GOTO	Refresh3
RefreshTableEnd:
;--------------------------------------------------------------------
Refresh0:
			CALL	DeselectAll
;
			MOVF	Digit0,w
			MOVWF	LED_PORT
; select 0
			BCF	RAMportA,_NotSelect0
			GOTO	UpdatePortA
;--------------------------------------------------------------------
Refresh1:
			CALL	DeselectAll
;
			MOVF	Digit1,w
			MOVWF	LED_PORT
; select 1
			BCF	RAMportA,_NotSelect1
			GOTO	UpdatePortA
;--------------------------------------------------------------------
Refresh2:
			CALL	DeselectAll
;
			MOVF	Digit2,w
			MOVWF	LED_PORT
; select 2
			BCF	RAMportA,_NotSelect2
			GOTO	UpdatePortA
;--------------------------------------------------------------------
Refresh3:
			CALL	DeselectAll
;
			MOVF	Digit3,w
			MOVWF	LED_PORT
; select 3
			BCF	RAMportA,_NotSelect3
			GOTO	UpdatePortA
;--------------------------------------------------------------------
DeselectAll:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportA,f
UpdatePortA:
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN

;--------------------------------------------------------------------
; in: W: char code
; out: W: 7-segment code (for common Anode)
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
;			XORLW	0xFF		; for common Cathode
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
			RETLW	B'01100011'^0xFF		; 'o' (upper)	12
			RETLW	B'00111000'^0xFF		; 'L'
			RETLW	B'00111110'^0xFF		; 'U'	 Out of Range
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_O_Sign			EQU	12h			; 'o'
_L_Sign			EQU	13h			; 'L'
_U_Sign			EQU	14h			; 'U'

GetSym_n:		RETLW	B'01010100'^0xFF		; n
GetSym_c:		RETLW	B'01011000'^0xFF		; c
GetSym_P:		RETLW	B'01110011'^0xFF		; 'P'
GetSym_r:		RETLW	B'01010000'^0xFF		; 'r'

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; Set oscillator frequency
			BCF	OSCCON,IRCF0
			BSF	OSCCON,IRCF1
			BSF	OSCCON,IRCF2

			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

			CLRF	PORTA		;
			CLRF	PORTB		;
			CLRF	RAMportA
			CLRF	RAMportB
			RETURN

			END
