; Date: 2003-0510
;------- Project 'T00001' -------
; Status: looks ok

;#define CLOCK	D'4000000'
; RC oscillator
#define	PIC16F870	1
#define DEBUG	0


			TITLE	"PROJECT"

			LIST P=16F870
#include <p16F870.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _RC_OSC & _WDT_ON & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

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

		BCF	Flag,_Button0_Flag
		BCF	Flag,_Button1_Flag
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	UpdateData	; LED
			CALL	CheckButtons
			CALL	UpdateOut	; out codes to port bits
			CALL	VerifyData
			GOTO	MainCycle

;--------------------------------------------------------------------
UpdateOut:
			MOVLW	(1<<_PB2)|(1<<_PB3)|(1<<_PB4)|(1<<_PB5)^0xFF
			ANDWF	RAMportB,f
; Data0
			MOVF	Data0,w
			MOVWF	temp
			RLF	temp,f
			RLF	temp,f
			MOVLW	(1<<_PB2)|(1<<_PB3)
			ANDWF	temp,w
			IORWF	RAMportB,f
; Data1
			MOVF	Data1,w
			MOVWF	temp
			RLF	temp,f
			RLF	temp,f
			RLF	temp,f
			RLF	temp,f
			MOVLW	(1<<_PB4)|(1<<_PB5)
			ANDWF	temp,w
		XORLW	(1<<_PB2)|(1<<_PB3)|(1<<_PB4)|(1<<_PB5)
			IORWF	RAMportB,f
			CALL	UpdatePortB
			RETURN

;--------------------------------------------------------------------
CheckButtons:
; check button0
			CALL	CheckButton0
	BTFSC	Flag,_Button0_Flag
	GOTO	CheckButtons01

; check if button pressed
	BTFSS	Button0_Flags,_ButtonCurrentlyPressed
	GOTO	CheckButtons01a
	BSF	Flag,_Button0_Flag
; update digit 0
	INCF	Data0,f
	MOVLW	0x03
	ANDWF	Data0,f
CheckButtons01a:
	GOTO	CheckButtons01_Ret
CheckButtons01:
; check if button pressed
	BTFSS	Button0_Flags,_ButtonCurrentlyPressed
	BCF	Flag,_Button0_Flag
;	GOTO	CheckButtons01_Ret
CheckButtons01_Ret:
; check button1
			CALL	CheckButton1
	BTFSC	Flag,_Button1_Flag
	GOTO	CheckButtons02

; check if button pressed
	BTFSS	Button1_Flags,_ButtonCurrentlyPressed
	GOTO	CheckButtons02a
	BSF	Flag,_Button1_Flag
; update digit 1
	INCF	Data1,f
	MOVLW	0x03
	ANDWF	Data1,f
CheckButtons02a:
	GOTO	CheckButtons02_Ret
CheckButtons02:
; check if button pressed
	BTFSS	Button1_Flags,_ButtonCurrentlyPressed
	BCF	Flag,_Button1_Flag
;	GOTO	CheckButtons02_Ret
CheckButtons02_Ret:
			RETURN

;--------------------------------------------------------------------
; set initial data
Init:
			MOVLW	0x00
			MOVWF	Data0
			MOVWF	Data1

			MOVLW	_Wait
			MOVWF	Button0_Stage
			MOVWF	Button1_Stage
			RETURN

;--------------------------------------------------------------------
; compare Data0 and Data1
; RedLED is on if different
VerifyData:
			MOVF	Data0,w
			XORWF	Data1,w
			ANDLW	0x03
			BCF	Flag,_Success
			BTFSS	STATUS,Z
			BSF	Flag,_Success
			BTFSS	Flag,_Success
			CALL	RedLEDoff
			BTFSC	Flag,_Success
			CALL	RedLEDon
			RETURN

;--------------------------------------------------------------------
; Constants:
_JitterSuppressCount	SET	0x0008	; prevent false detection
_LongPressCount		SET	0x0C00

; States:
_Wait			EQU	0x00
_JitterSuppress_P	EQU	0x01
_Pressed		EQU	0x02
_JitterSuppress_R	EQU	0x03
_Released		EQU	0x04

;--------------------------------------------------------------------
CheckButton0:
			MOVLW	Button0_Stage
			CALL	Preprocess
			MOVLW	1<<_Button0
			MOVWF	ButtonMask

			CALL	CheckButton

			MOVLW	Button0_Stage
			GOTO	Postprocess

;--------------------------------------------------------------------
CheckButton1:
			MOVLW	Button1_Stage
			CALL	Preprocess
			MOVLW	1<<_Button1
			MOVWF	ButtonMask

			CALL	CheckButton

			MOVLW	Button1_Stage
			GOTO	Postprocess

;--------------------------------------------------------------------
ClearButton0_Counter:
			CLRF	Button0_CounterH
			CLRF	Button0_CounterL
			RETURN

;--------------------------------------------------------------------
ClearButton1_Counter:
			CLRF	Button1_CounterH
			CLRF	Button1_CounterL
			RETURN

;--------------------------------------------------------------------
; copy RAM locations of the specified  button to work area
Preprocess:
		MOVWF	FSR	; got start address
		MOVF	INDF,w
		MOVWF	ButtonStage
		INCF	FSR,f
		MOVF	INDF,w
		MOVWF	ButtonCounterH
		INCF	FSR,f
		MOVF	INDF,w
		MOVWF	ButtonCounterL
		RETURN

;--------------------------------------------------------------------
; copy work area to RAM locations of the specified button
Postprocess:
		MOVWF	FSR	; got destination address
		MOVF	ButtonStage,w
		MOVWF	INDF
		INCF	FSR,f
		MOVF	ButtonCounterH,w
		MOVWF	INDF
		INCF	FSR,f
		MOVF	ButtonCounterL,w
		MOVWF	INDF
		RETURN

;--------------------------------------------------------------------
CheckButton:
		CALL	GetStage
		SUBLW	_Wait
		BTFSC	STATUS,Z
		GOTO	Wait

		CALL	GetStage
		SUBLW	_JitterSuppress_P
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_P

		CALL	GetStage
		SUBLW	_Pressed
		BTFSC	STATUS,Z
		GOTO	Pressed

		CALL	GetStage
		SUBLW	_JitterSuppress_R
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_R

		CALL	GetStage
		SUBLW	_Released
		BTFSC	STATUS,Z
		GOTO	Released

; this should not normally happen
#if 1
		MOVLW	_ButtonProcError
		GOTO	CriticalError
#else
		MOVLW	_Wait
		CALL	SetStage
		GOTO	Wait
#endif
;--------------------------------------------------------------------
GetStage:
		MOVF	ButtonStage,w
		ANDLW	0x0F
		RETURN
;--------------------------------------------------------------------
SetStage:
		BCF	ButtonStage,0
		BCF	ButtonStage,1
		BCF	ButtonStage,2
		BCF	ButtonStage,3
		ANDLW	0x0F
		IORWF	ButtonStage,f
		RETURN
;--------------------------------------------------------------------
Wait:
; initialize status flags
		BCF	ButtonFlags,_ButtonPressed
		BCF	ButtonFlags,_ButtonCurrentlyPressed
		BCF	ButtonFlags,_ButtonReleased
		BCF	ButtonFlags,_ButtonTimeout

		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	WaitRet		; not pressed
; pressed
		CALL	ClearButtonCount
		MOVLW	_JitterSuppress_P
		CALL	SetStage
WaitRet:
		RETURN

;--------------------------------------------------------------------
JitterSuppress_P:
		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_P01		; not pressed
; pressed
		CALL	IncButtonCount
		CALL	JitterSuppressCheck
		BTFSS	STATUS,Z
		GOTO	JitterSuppress_P_Ret		; Count did not reach its limit
; 
		CALL	ClearButtonCount
; change state
		MOVLW	_Pressed
		CALL	SetStage
		GOTO	JitterSuppress_P_Ret

JitterSuppress_P01:
		BTFSS	ButtonFlags,_ButtonReleased
		GOTO	JitterSuppress_P01a
; return to 'Released' state
		MOVLW	_Released
		CALL	SetStage
		GOTO	JitterSuppress_P_Ret
JitterSuppress_P01a:
; return to wait state
		MOVLW	_Wait
		CALL	SetStage

JitterSuppress_P_Ret:
		RETURN

;--------------------------------------------------------------------
; Check if ButtonCount>_JitterSuppressCount
JitterSuppressCheck:
; Compare higher bytes
		MOVLW	HIGH _JitterSuppressCount	;
		SUBWF	ButtonCounterH,w		;
		BTFSS	STATUS,Z
		GOTO	Jitter_notz
; Compare lower bytes
		MOVLW	LOW _JitterSuppressCount	;
		SUBWF	ButtonCounterL,w		;
Jitter_notz:
		BTFSS	STATUS,C		;
		GOTO	Jitter_Exit
; If ButtonCount>_JitterSuppressCount then we're here
		ANDLW	0
		RETURN			; Timeout has been reached
Jitter_Exit:
		MOVLW	1
		IORLW	0			; Timeout hasn't been reached
		RETURN

;--------------------------------------------------------------------
; Check if ButtonCount>_LongPressCount
LongPressCheck:
; Compare higher bytes
		MOVLW	HIGH _LongPressCount	;
		SUBWF	ButtonCounterH,w	;
		BTFSS	STATUS,Z
		GOTO	Check_notz
; Compare lower bytes
		MOVLW	LOW _LongPressCount	;
		SUBWF	ButtonCounterL,w	;
Check_notz:
		BTFSS	STATUS,C		;
		GOTO	Check_Exit
; If ButtonCount>_LongPressCount then we're here
		ANDLW	0
		RETURN			; Timeout has been reached
Check_Exit:
		MOVLW	1
		IORLW	0			; Timeout hasn't been reached
		RETURN

;--------------------------------------------------------------------
Pressed:
; update status flags
		BSF	ButtonFlags,_ButtonPressed
		BSF	ButtonFlags,_ButtonCurrentlyPressed
		BCF	ButtonFlags,_ButtonReleased

		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	Pressed01		; not pressed
; pressed
		CALL	IncButtonCount
		CALL	LongPressCheck
		BTFSS	STATUS,Z
		GOTO	PressedRet		; Count did not reach its limit

		BSF	ButtonFlags,_ButtonTimeout
		CALL	ClearButtonCount
		GOTO	PressedRet
Pressed01:
; change state
		MOVLW	_JitterSuppress_R
		CALL	SetStage
		CALL	ClearButtonCount
		GOTO	PressedRet
PressedRet:
		RETURN

;--------------------------------------------------------------------
JitterSuppress_R:
		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_R01		; not pressed
; pressed
; change state
		MOVLW	_Pressed
		CALL	SetStage
		CALL	ClearButtonCount
		GOTO	JitterSuppress_R_Ret
JitterSuppress_R01:
		CALL	IncButtonCount
		CALL	JitterSuppressCheck
		BTFSS	STATUS,Z
		GOTO	JitterSuppress_R_Ret	; Count did not reach its limit
; change state
		MOVLW	_Released
		CALL	SetStage
		CALL	ClearButtonCount
;		GOTO	JitterSuppress_R_Ret
JitterSuppress_R_Ret:
		RETURN

;--------------------------------------------------------------------
Released:
; update status flags
		BCF	ButtonFlags,_ButtonCurrentlyPressed
		BSF	ButtonFlags,_ButtonReleased
		BCF	ButtonFlags,_ButtonTimeout

		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	ReleasedRet		; not pressed
; pressed
; change state
		MOVLW	_JitterSuppress_P
		CALL	SetStage
		CALL	ClearButtonCount
ReleasedRet:
		RETURN

;--------------------------------------------------------------------
ClearButtonCount:
		CLRF	ButtonCounterL
		CLRF	ButtonCounterH
		RETURN

;--------------------------------------------------------------------
IncButtonCount:
		INCFSZ	ButtonCounterL,f
		GOTO	IncButtonCountRet
		INCF	ButtonCounterH,f
IncButtonCountRet:
		RETURN

;--------------------------------------------------------------------
RedLEDon:
			BSF	RAMportA,_RedLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
RedLEDoff:
			BCF	RAMportA,_RedLED
			GOTO	UpdatePortA
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
; in: Data0, Data1
; out: LED
UpdateData:
			MOVF	Data1,w
			ANDLW	0x03
			ADDLW	0x01
			CALL	GetLED_Digit
			MOVWF	LED_Data1

			MOVF	Data0,w
			ANDLW	0x03
			ADDLW	0x01
			CALL	GetLED_Digit
			MOVWF	LED_Data0
; update LEDs
			INCF	LED_RefreshCounter,f
			BTFSS	LED_RefreshCounter,0
			GOTO	Update1
; update 0
; select none
			BSF	RAMportB,_NotSelect0
			BSF	RAMportB,_NotSelect1
			CALL	UpdatePortB
; 0
			MOVF	LED_Data0,w
			MOVWF	PORTC
; select 0
			BCF	RAMportB,_NotSelect0
			CALL	UpdatePortB
			GOTO	UpdateNxt
Update1:
; update 1
; select none
			BSF	RAMportB,_NotSelect0
			BSF	RAMportB,_NotSelect1
			CALL	UpdatePortB
; 1
			MOVF	LED_Data1,w
			MOVWF	PORTC
			BCF	RAMportB,_NotSelect1
			CALL	UpdatePortB
; select 1
UpdateNxt:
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
HW_ButtonCheck:
		MOVLW	0xFF
		XORWF	PORTB,w
		ANDLW	(1<<_Button0)|(1<<_Button1)
; 1 if a button is pressed
		RETURN

;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
		MOVLW	_MinusSign
		CALL	GetLED_Digit
		BCF	RAMportB,_NotSelect0
		BCF	RAMportB,_NotSelect1
		CALL	UpdatePortB
		CALL	RedLEDon
#if 0
; Display ErrorCode as hex
			SWAPF	ErrorCode,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1
			MOVF	ErrorCode,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0
#endif
CriticalError1:
			CLRWDT
			GOTO	CriticalError1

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

; initialize
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)
			MOVWF	RAMportB
			MOVWF	PORTB
			CLRF	RAMportA
			MOVWF	PORTA
			MOVLW	(1<<_SegA)|(1<<_SegB)|(1<<_SegC)|(1<<_SegD)|(1<<_SegE)|(1<<_SegF)|(1<<_SegG)|(1<<_SegH)	; 
			MOVWF	RAMportC
			MOVWF	PORTC

			RETURN

;--------------------------------------------------------------------
			END
