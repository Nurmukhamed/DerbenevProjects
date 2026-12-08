; Date: 2003-0329
; <TERMMT01 Project>

; Status: initial

#define DEBUG 0

#define CLOCK D'4000000'

			TITLE	"Project"

			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _HS_OSC & _WDT_ON & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

			INCLUDE	"const.asm"
			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"

			ORG	0x0000
Boot:
			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0000

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	Init
			CALL	SelectNone
;			CALL	PowerupDelay
			MOVLW	_MinusSign
			CALL	GetLED_Digit
			CALL	FillScreen
; Main Cycle
MainProcess:
			CLRWDT
			CALL	GetADC_Data
;			CALL	CalculateResult
			CALL	BIN2BCD
			CALL	RemoveLeadingZeroes
			CALL	Delay
			GOTO	MainProcess

;--------------------------------------------------------------------
_DelayConst		EQU	0x2000
Delay:
			MOVLW	HIGH	_DelayConst
			MOVWF	DelayValH
			MOVLW	LOW	_DelayConst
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
			RETURN

;--------------------------------------------------------------------
; in: ADC_DataH, ADC_DataL
CalculateResult:
			SWAPF	ADC_DataH,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit3
			MOVF	ADC_DataH,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit2

			SWAPF	ADC_DataL,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1
			MOVF	ADC_DataL,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0
			RETURN

;--------------------------------------------------------------------
GetADC_Data:
			CLRF	ADC_DataH_temp
			CLRF	ADC_DataL_temp
			MOVLW	D'16'
			MOVWF	SampleCounter
GetADC_Data01:
			CALL	GetADC_A0
			MOVF	ADC_DataL,w
			ADDWF	ADC_DataL_temp,f
			BTFSC	STATUS,C
			INCF	ADC_DataH_temp,f
			MOVF	ADC_DataH,w
			ADDWF	ADC_DataH_temp,f

			DECFSZ	SampleCounter,f
			GOTO	GetADC_Data01
#if _NumberOfSamples==D'16'
; result is /16
			SWAPF	ADC_DataL_temp,w
			ANDLW	0x0F
			MOVWF	ADC_DataL
			SWAPF	ADC_DataH_temp,w
			ANDLW	0xF0
			IORWF	ADC_DataL,f
;
			SWAPF	ADC_DataH_temp,w
			ANDLW	0x0F
			MOVWF	ADC_DataH_temp
#else
	ERROR	"Unsupported value"
#endif
			RETURN

;--------------------------------------------------------------------
_ADC_Timeout		EQU	0xFFFF
; out: ADC_DataH, ADC_DataL
GetADC_A0:
			BCF	PIR1,ADIF
			MOVLW	(1<<ADON)
			MOVWF	ADCON0
			MOVLW	(1<<ADON)|(1<<GO)
			MOVWF	ADCON0
;
			MOVLW	HIGH	_ADC_Timeout
			MOVWF	ADC_CounterH
			MOVLW	LOW	_ADC_Timeout
			MOVWF	ADC_CounterL
GetADC_A0_01:
			BTFSS	ADCON0,NOT_DONE
			GOTO	GetADC_A0_02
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
			MOVWF	ADC_DataH
			BSF	STATUS,RP0
			MOVF	ADRESL,w
			BCF	STATUS,RP0
			MOVWF	ADC_DataL
			RETURN

;--------------------------------------------------------------------
ReturnZero:
			ANDLW	0x00	; set zero flag
			RETURN
			
;--------------------------------------------------------------------
ReturnOne:
			MOVLW	0x01
UpdateZeroFlag:
			IORLW	0x00
			RETURN

;--------------------------------------------------------------------
BIN2BCD_Error:
			MOVLW	_Bin2BCD_OverflowError
			GOTO	CriticalError
;--------------------------------------------------------------------
ADC_TimeoutError:
			MOVLW	_ADC_Error
			GOTO	CriticalError

;--------------------------------------------------------------------
; Binary to BCD converter
; in: ADC_DataH, ADC_DataL
; out: Digit3, Digit2, Digit1, Digit0

; Out: ones - bcd3 (low nibble)
;  tens - bcd3 (high nibble)
;  hundreds - bcd2 (low nibble)
;  thousands - bcd2 (high nibble)
;  tens thousand - bcd1 (low nibble)
; used RAM locations: bin1, bin2, bcd1, bcd2, bcd3, temp
; Thanks due to the author (not known)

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
			rlf ADC_DataL,f
			rlf ADC_DataH,f
			rlf bcd3,f
			rlf bcd2,f
			rlf bcd1,f
			decfsz temp,f
			goto adjdec

; we have BCD result in bcd1, bcd2, bcd3

			MOVF	bcd1,f
			BTFSS	STATUS,Z
			GOTO	BIN2BCD_Error
; prepare result screen
			MOVF	bcd3,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0

			SWAPF	bcd3,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1

			MOVF	bcd2,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit2

			SWAPF	bcd2,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit3
			RETURN

;--------------------------------------------------------------------
RemoveLeadingZeroes:
			MOVLW	0x0
			CALL	GetLED_Digit
			MOVWF	TempChar
			MOVLW	_SpaceSign
			CALL	GetLED_Digit
			MOVWF	TempChar1

			MOVF	TempChar,w
			SUBWF	Digit3,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZero03
			MOVF	TempChar1,w
			MOVWF	Digit3
			MOVF	TempChar,w
			SUBWF	Digit2,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZero03
			MOVF	TempChar1,w
			MOVWF	Digit2
			MOVF	TempChar,w
			SUBWF	Digit1,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZero03
			MOVF	TempChar1,w
			MOVWF	Digit1
RemoveLeadingZero03:
			RETURN

;--------------------------------------------------------------------
CriticalError:
			CALL	DisableOut0
			CALL	DisableOut1
; 
			MOVWF	ErrorCode
			MOVLW	0x0E
			CALL	GetLED_Digit
			MOVWF	Digit3
			CALL	GetSym_r
			MOVWF	Digit2
; display error code (hex)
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
RefreshScreen:
			CLRWDT
			INCF	RefreshCounter,f
			MOVLW	D'4'	; number of digits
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
Select_Table1:
			GOTO	Refresh0
			GOTO	Refresh1
			GOTO	Refresh2
			GOTO	Refresh3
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
Refresh3:
			CALL	SelectNone
			GOTO	$+1
			MOVF	Digit3,w
			MOVWF	PORTC
			CALL	Select3
			RETURN

;--------------------------------------------------------------------
SelectNone:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			GOTO	UpdatePortB
Select0:
			MOVLW	(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect0
			GOTO	UpdatePortB
Select1:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect1
			GOTO	UpdatePortB
Select2:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect2
			GOTO	UpdatePortB
Select3:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect3
			GOTO	UpdatePortB

;--------------------------------------------------------------------
FillScreen:
			MOVWF	Digit3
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
			RETLW	B'01100011'^0xFF		; 'o' (upper)	12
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

;--------------------------------------------------------------------
;----------- Update PORTA based on memory mirror cell ---------------
; Timing: 8
UpdatePortA:
			MOVWF	temp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTB based on memory mirror cell ---------------
UpdatePortB:
			MOVWF	temp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTC based on memory mirror cell ---------------
UpdatePortC:
			MOVWF	temp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA
;			MOVLW	(1<<PCFG2)|(1<<PCFG1)	; digital operations
; 
;;			MOVLW	(1<<ADFM)|(1<<PCFG0)|(1<<PCFG2)|(1<<PCFG3)	; (1<<ADFM)|(1<<PCFG2)
			MOVLW	(1<<ADFM)|(1<<PCFG2)
			MOVWF	ADCON1
; Set Bank 0 (80h -ffh)
;;			BCF	STATUS,RP0
;;			BSF	STATUS,RP0	; select bank 1

			MOVLW	_Init_A
			MOVWF	PORTA		; TRISA
			MOVLW	_Init_B1
			MOVWF	PORTB		; TRISB
			MOVLW	_Init_C
			MOVWF	PORTC		; TRISC
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
EnableOut0:
			BSF	RAMportB,_Out0
			GOTO	UpdatePortB
;--------------------------------------------------------------------
EnableOut1:
			BSF	RAMportB,_Out1
			GOTO	UpdatePortB

;--------------------------------------------------------------------
DisableOut0:
			BCF	RAMportB,_Out0
			GOTO	UpdatePortB
;--------------------------------------------------------------------
DisableOut1:
			BCF	RAMportB,_Out1
			GOTO	UpdatePortB
;--------------------------------------------------------------------

Init:
			MOVLW	0x00
			MOVWF	RAMportA
			MOVWF	PORTA

			MOVLW	(1<<ADON)
			MOVWF	ADCON0

			MOVLW	0x00^0xFF
			MOVWF	RAMportC
			MOVWF	PORTC
; initialize variables and ports
			CALL	UpdatePortA
			CALL	UpdatePortB
			CALL	UpdatePortC

			RETURN
;--------------------------------------------------------------------

			END

