; Date: 25-Aug-2002 Rev.A
;
;------------------- Project 'RPM Meter' -------------------

; TMR1 is used as a counter
; Status: looks OK
;

#define	CLOCK_Freq	(D'4194304'/4)	; OSC/4
#define COMMON_ANODE	1
#define DEBUG		0
#define	NO_LEFT_ZEROES	1

			TITLE	"Project"

			LIST P=16F628
#include <p16F628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF & _LVP_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"


			ORG	0000h


			GOTO	Start		; 0000
			NOP			; 0002
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			MOVLW	_MinusSign
			CALL	FillAll

#if 0
aaa1:
	CLRWDT
	CALL	LED_DisplayAll
	GOTO	aaa1

aaa:
		MOVLW	0x01
;		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit0
		MOVLW	0x02
		MOVWF	DisplayDigit1
		MOVLW	0x04+40h
		MOVWF	DisplayDigit2
		MOVLW	0x08+40h
		MOVWF	DisplayDigit3

; TEST
;	movlw	0xA3
;	CALL	CriticalError
#endif
; set initial state
;--------------------------------------------------------------------
Begin:
; 1048576 commands this cycle

; clear pulse counter
			CLRF	FR_Counter0
			CLRF	FR_Counter1
			CLRF	FR_Counter2

_LoopCounter		EQU	D'12483'-1	; 1048576/nn
			MOVLW	HIGH	_LoopCounter
			MOVWF	LoopCounterH
			MOVLW	LOW	_LoopCounter
			MOVWF	LoopCounterL
; clear timer
			CLRF	TMR1L
			CLRF	TMR1H
; clear interrupt flag for TMR1
		BCF	PIR1,TMR1IF
; enable int for TMR1
		BSF	STATUS,RP0
		BSF	PIE1,TMR1IE
		BCF	STATUS,RP0
; enable TMR1
		MOVLW	(1<<T1OSCEN)|(1<<TMR1CS)|(1<<TMR1ON)
		MOVWF	T1CON

MainLoop:
			CLRWDT
			call LED_DisplayAll	; 66
; check timer overflow
			BTFSS	PIR1,TMR1IF
			GOTO	Begin00
FR_CounterOverflow:
; counter overflow
			MOVLW	_OverflowError
			GOTO	CriticalError
Begin00:
			DECF	LoopCounterL,f
			MOVLW	0xFF
			SUBWF	LoopCounterL,w
			BTFSS	STATUS,Z
			GOTO	Begin03
			DECF	LoopCounterH,f
			MOVLW	0xFF
			SUBWF	LoopCounterH,w
			BTFSS	STATUS,Z
			GOTO	Begin03a
			GOTO	Begin05		; finished
Begin03:
			GOTO	$+1
			GOTO	$+1
			NOP
Begin03a:
			NOP
			GOTO	MainLoop
Begin05:
;			NOP
; correction for time to be 1048576 commands
;			GOTO	$+1
; calculation finished
; disable TMR1
		MOVLW	(1<<T1OSCEN)|(1<<TMR1CS)
		MOVWF	T1CON
; read results
			MOVF	TMR1L,w
			MOVWF	FR_Counter0
			MOVF	TMR1H,w
			MOVWF	FR_Counter1
Begin01n:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
Begin02n:
; prepare screen to display
			CALL	Bin2BCD

	BSF	Flag,_ReplaceZeroWithSpace
			MOVF	LED3,w
#if NO_LEFT_ZEROES
	BTFSS	STATUS,Z
	GOTO	AA1
	BTFSC	Flag,_ReplaceZeroWithSpace
	MOVLW	_SpaceSign
	GOTO	AA1_0
AA1:
	BCF	Flag,_ReplaceZeroWithSpace
AA1_0:
#endif
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit3

			MOVF	LED2,w
#if NO_LEFT_ZEROES
	BTFSS	STATUS,Z
	GOTO	AA2
	BTFSC	Flag,_ReplaceZeroWithSpace
	MOVLW	_SpaceSign
	GOTO	AA2_0
AA2:
	BCF	Flag,_ReplaceZeroWithSpace
AA2_0:
#endif
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit2

			MOVF	LED1,w
#if NO_LEFT_ZEROES
	BTFSS	STATUS,Z
	GOTO	AA3
	BTFSC	Flag,_ReplaceZeroWithSpace
	MOVLW	_SpaceSign
	GOTO	AA3_0
AA3:
	BCF	Flag,_ReplaceZeroWithSpace
AA3_0:
#endif
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit1

			MOVF	LED0,w
#if NO_LEFT_ZEROES
	BTFSS	STATUS,Z
	GOTO	AA4
	BTFSC	Flag,_ReplaceZeroWithSpace
	MOVLW	_SpaceSign
	GOTO	AA4_0
AA4:
	BCF	Flag,_ReplaceZeroWithSpace
AA4_0:
#endif
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit0

			GOTO	Begin


;--------------------------------------------------------------------
FillAll:
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit0
			MOVWF	DisplayDigit1
			MOVWF	DisplayDigit2
			MOVWF	DisplayDigit3
			RETURN
;--------------------------------------------------------------------
#if 1
Bin2BCD_All:
			MOVWF	temp
			SUBLW	D'99'	; maximum allowable value
			BTFSS	STATUS,C
			GOTO	Bin2BCD_All00
			MOVLW	_BCD_OutOfRange
			GOTO	CriticalError
Bin2BCD_All00:
			MOVF	temp,w
			CALL	Bin2BCD
			MOVWF	CurrentValueDecimal
Bin2BCD_All01:
			MOVF	CurrentValueDecimal,w
			ANDLW	0Fh
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit0
			SWAPF	CurrentValueDecimal,w
			ANDLW	0Fh
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit1

			MOVF	CycleCounter,w
			ANDLW	0Fh
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit3

			RETURN
#endif

;--------------------------------------------------------------------
; in: DisplayDigit0, DisplayDigit1, DisplayDigit2, DisplayDigit3
LED_DisplayAll:
			MOVF	LED_DigitsCounter,w
			SUBLW	0x03
			BTFSS	STATUS,C
			CLRF	LED_DigitsCounter

			MOVF	LED_DigitsCounter,w
			MOVWF	Offset

			MOVLW	LOW LED_DispTable1	;
			ADDWF	Offset,f		;
			MOVLW	HIGH LED_DispTable1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
LED_DispTable1:
			GOTO	LED_Display00
			GOTO	LED_Display01
			GOTO	LED_Display02
			GOTO	LED_Display03

LED_Display00:
			CALL	SelectNone
			MOVF	DisplayDigit0,w
			CALL	UpdateLedData
			CALL	Select0
			GOTO	LED_DisplayAllRet
LED_Display01:
			CALL	SelectNone
			MOVF	DisplayDigit1,w
			CALL	UpdateLedData
			CALL	Select1
			GOTO	LED_DisplayAllRet
LED_Display02:
			CALL	SelectNone
			MOVF	DisplayDigit2,w
			CALL	UpdateLedData
			CALL	Select2
			GOTO	LED_DisplayAllRet
LED_Display03:
			CALL	SelectNone
			MOVF	DisplayDigit3,w
			CALL	UpdateLedData
			CALL	Select3
			GOTO	LED_DisplayAllRet
LED_DisplayAllRet:
			INCF	LED_DigitsCounter,f
			MOVF	LED_DigitsCounter,w
			SUBLW	0x03
			BTFSS	STATUS,C
			CLRF	LED_DigitsCounter
			RETURN

;-------------- Interrupts Handle -------------------
IntHandle:
; Disable Interrupts
		BCF	INTCON,GIE	; Disable all interrupts
		RETFIE

;----------------- Initialization on power-on -------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set OPTION REG (assign prescaler to WDT and 1:256 rate)
;			MOVLW	(1<<NOT_RBPU)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<PSA)
;			MOVWF	OPTION_REG

			MOVLW	_Init_A1
			MOVWF	PORTA	; TRISA		;Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		;Set data direction for PORTB
			BCF	STATUS,RP0
; set TMR1 (external clock source)
	MOVLW	(1<<T1OSCEN)|(1<<TMR1CS)
	MOVWF	T1CON
; initialize variables
			RETURN

;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode

			MOVLW	0x0E
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit3

			MOVLW	_r_Sign
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit2

			SWAPF	ErrorCode,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit1

			MOVF	ErrorCode,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit0

CriticalError01:
			CALL	LED_DisplayAll			
			GOTO	CriticalError01

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN

;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN

;--------------------------------------------------------------------
SelectNone:
			BSF	RAMportA,_NotEnableSelect
			GOTO	UpdatePortA
;--------------------------------------------------------------------
Select0:
			BCF	RAMportA,_Select0
			BCF	RAMportA,_Select1
			BCF	RAMportA,_NotEnableSelect
			GOTO	UpdatePortA
;--------------------------------------------------------------------
Select1:
			BSF	RAMportA,_Select0
			BCF	RAMportA,_Select1
			BCF	RAMportA,_NotEnableSelect
			GOTO	UpdatePortA

;--------------------------------------------------------------------
Select2:
			BCF	RAMportA,_Select0
			BSF	RAMportA,_Select1
			BCF	RAMportA,_NotEnableSelect
			GOTO	UpdatePortA

;--------------------------------------------------------------------
Select3:
			BSF	RAMportA,_Select0
			BSF	RAMportA,_Select1
			BCF	RAMportA,_NotEnableSelect
			GOTO	UpdatePortA

;--------------------------------------------------------------------
UpdateLedData:
#if COMMON_ANODE
		XORLW	0xFF
#else
		XORLW	0x00
#endif
		MOVWF	RAMportB
	BCF	RAMportA,_SegmentG
	BTFSC	RAMportB,6
	BSF	RAMportA,_SegmentG
		MOVF	RAMportB,w
		MOVWF	PORTB
	MOVF	RAMportA,w
	MOVWF	PORTA
		RETURN

;----------------- Bin to BCD Conversion ------------------
; in: FR_Counter0,1,2
; out:
Bin2BCD:
	    bcf        STATUS,C    ; clear the carry bit
	    movlw      D'24'
	    movwf      Count
	    clrf       LED3
	    clrf       LED2
	    clrf       LED1
	    clrf       LED0
loop16
	    rlf		FR_Counter0,f
	    rlf		FR_Counter1,f
	    rlf		FR_Counter2,f
	    rlf        LED0,f
	    rlf        LED1,f
	    rlf        LED2,f
	    rlf        LED3,f
;
	    decfsz     Count,f
	    goto       adjDEC

	    swapf      LED3,w
	    andlw      0Fh
	    movwf      LED7

	    movfw      LED3
	    andlw      0Fh
	    movwf      LED6

	    swapf      LED2,w
	    andlw      0Fh
	    movwf      LED5

	    movfw      LED2
	    andlw      0Fh
	    movwf      LED4

	    swapf      LED1,w
	    andlw      0Fh
	    movwf      LED3

	    movfw      LED1
	    andlw      0Fh
	    movwf      LED2

	    swapf      LED0,w
	    andlw      0Fh
	    movwf      LED1

	    movfw      LED0
	    andlw      0Fh
	    movwf      LED0

	    return
;
adjDEC
	    movlw      LED0
	    movwf      FSR
	    call       adjBCD
;
	    movlw      LED1
	    movwf      FSR
	    call       adjBCD
;
	    movlw      LED2
	    movwf      FSR
	    call       adjBCD
;
	    movlw      LED3
	    movwf      FSR
	    call       adjBCD
;
	    goto       loop16
;
adjBCD
	    movlw      0x03
	    addwf      INDF,W
	    movwf      Count1
	    btfsc      Count1,3  ; test if result > 7
	    movwf      INDF
	    movlw      0x30
	    addwf      INDF,W
	    movwf      Count1
	    btfsc      Count1,7  ; test if result > 7
	    movwf      INDF	 ; save as MSD
;
	    RETURN

;--------------------------------------------------------------------
LED_DisplayDigit:
		MOVWF	LED_Digit
;		MOVF	LED_Digit,w		; check for range
		SUBLW	LED_Table1_end-LED_Table1-1
		BTFSS	STATUS,C
		GOTO	LEDerror		;C=0 if (-)
		MOVF	LED_Digit,w
LEDok1:
		MOVWF	Offset
		CALL	LED_Displ1
		RETURN	

LEDerror:	MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
		GOTO	LEDok1

LED_Displ1:
		MOVLW	LOW LED_Table1		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH LED_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w
		CALL	LED_Displ2
		RETURN
LED_Displ2:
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
			RETLW	B'01100011'		; 'o' (upper)	12
			RETLW	B'01010100'		; 'n' (lower)	13
			RETLW	B'01110011'		; 'P'		14
			RETLW	B'01010000'		; 'r'		15
			RETLW	B'01110110'		; 'H'		16
			RETLW	B'00111110'		; 'U'	17 Out of Range
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_o_Sign			EQU	12h			; 'o'
_n_Sign			EQU	13h			; 'n'
_P_Sign			EQU	14h			; 'U'
_r_Sign			EQU	15h			; 'o'
_H_Sign			EQU	16h			; 'H'
_U_Sign			EQU	17h			; 'U'

#if 0
;--------------------------------------------------------------------
_LED_DisplayTimeout	EQU	D'60000'		;
SetLED_DisplayTimeout:
			MOVLW	D'00'
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_DisplayTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_DisplayTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_WaitChangeTimeout	EQU	0xBF20		; about 15 sec
SetWaitChangeTimeout:
			MOVLW	D'2'
			MOVWF	TimeoutG
			MOVLW	HIGH	_WaitChangeTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WaitChangeTimeout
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
#endif
			END

