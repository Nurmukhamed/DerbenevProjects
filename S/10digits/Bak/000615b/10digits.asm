; Date: 15-Jul-2000 11:00 Rev. A
;------------------- Project 'ELECTRONIC 3-digit DISPLAY' --------------------
; Static Indication
; 32768Hz Resonator

#include <p16F84.inc>        ; processor specific variable definitions
#define COMMON_ANODE 1
#define TestBoard	1

	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _LP_OSC

;		TITLE	""
		LIST P=16F84

;;		INCLUDE	"PicReg.equ"
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
		GOTO	IntHandle	; 0004

#define DEBUG	0	; 0==FALSE

;--------------------------------------------------------------------
SetFlashCounter:
		MOVLW	0xFF
		MOVWF	FlashOnCounterH
		MOVWF	FlashOnCounterL
		RETURN

;--------------------------------------------------------------------
IntHandle:
; Disable Interrupts
		BCF	INTCON,GIE	; Disable all interrupts

; Keep WREG and STATUS register
		MOVWF	KeepW
		SWAPF	STATUS,w
		MOVWF	KeepSTATUS

		BTFSC	INTCON,T0IF	;	1 if timer overflow
		CALL	HandleIntTimerOverflow

	CALL	CheckButtons
	BTFSS	Flag,_PlusButtonPressed
	CALL	IncSelectedNumber

;	CALL	CheckButtons
	BTFSS	Flag,_MinusButtonPressed
	CALL	DecSelectedNumber

	BTFSS	Flag,_SetButtonPressed
	CALL	IncSelectedDigit

	BTFSS	Flag,_SetButtonPressed
	CALL	UpdateSelectedDigit

		SWAPF	KeepSTATUS,w
		MOVWF	STATUS
		SWAPF	KeepW,f		; restore WREG
		SWAPF	KeepW,w
		RETFIE

HandleIntTimerOverflow:
		CALL	FlashSelectedDigit
; Clear timer interrupt flag
		BCF	INTCON,T0IF
		RETURN
		
;------------------- Disable Interrupts -----------------------
DisableInterrupts:
		MOVWF	int_temp1
DisableInterrupts1:
		CLRF	INTCON
;		MOVF	INTCON,f		; check for zero
;		BTFSS	STATUS,Z
;		GOTO	DisableInterrupts1
		MOVF	int_temp1,w
		RETURN

SetInterruptValues:
		BCF	INTCON,GIE	;Disable interrupts
		CLRWDT
		BSF	STATUS,RP0	; Bank 1
; OPTION reg:
; bit 7 - PORTB Pull-up Enable bit (1 - pull-ups are disabled)
; bit 6 - INTEDG - Interrrupt Edge Select Bit
;  1 = Interrupt on rising edge of RB0/INT
;  0 = Interrupt on falling edge of RB0/INT
; bit 5 T0CS: TMR0 Clock Source Select bit
;  1 = Transition on RA4/T0CKI pin
;  0 = Internal Instruction cycle clock (CLKOUT)
; bits 0,1,2 - Set prescaler for TMR0

; CLK/256/2
		MOVLW	B'11000000'+0x00	;
		MOVWF	OPTION_REG
		BCF	STATUS,RP0	; Bank 0
		BCF	INTCON,T0IF	; Clear timer interrupt flag
		RETURN

EnableInterrupts:
; Set GIE - Global interrupt Enable bit
; Set T0IE - TMR0 overflow Interrupt Enable bit
		MOVWF	int_temp1
		MOVLW	B'10100000'
		MOVWF	INTCON
		MOVF	int_temp1,w
		RETURN
Start:
		CALL	PowerOnInit
		CALL	WaitState
Begin:
		CALL	MainLoop
		GOTO	Begin

;--------------------------------------------------------------------
FlashSelectedDigit:
;--------------------------------------------------------------------
		BTFSC	Flag,_DisableFlash
		GOTO	FlashSelectedDigitRet

		INCF	FlashCounter,f
		BTFSS	FlashCounter,2
		GOTO	FlashSelected01

		CALL	SelectNone

; clear	selected digit
#if COMMON_ANODE
		MOVLW	0x00
#else
		MOVLW	0FFh
#endif
		MOVWF	_LED_Data

	MOVF	SelectedDigit,w
	ANDLW	(1<<_EnableOutputL)^0xFF
	MOVWF	PORTA

		CALL	SelectNone
		BCF	Flag,_DigitIsOnAfterFlash
		GOTO	FlashSelectedDigitRet

FlashSelectedDigitOn:
; display selected digit
FlashSelected01:
		CALL	SelectNone

; display selected digit
		MOVLW	DisplayDigitsArea
		ADDWF	SelectedDigit,w
		MOVWF	FSR
		MOVF	INDF,w
		MOVWF	_LED_Data

	MOVF	SelectedDigit,w
	ANDLW	(1<<_EnableOutputL)^0xFF
	MOVWF	PORTA

		CALL	SelectNone
		BSF	Flag,_DigitIsOnAfterFlash
		
FlashSelectedDigitRet:
		RETURN
;--------------------------------------------------------------------
FlashOldSelectedDigitOn:
; display selected digit
		CALL	SelectNone

; display selected digit
		MOVLW	DisplayDigitsArea
		ADDWF	OldSelectedDigit,w
		MOVWF	FSR
		MOVF	INDF,w
		MOVWF	_LED_Data

	MOVF	OldSelectedDigit,w
	ANDLW	(1<<_EnableOutputL)^0xFF
	MOVWF	PORTA

		CALL	SelectNone
		RETURN

;--------------------------------------------------------------------
WaitState:
; wait until any key is pressed
; this is to avoid displaying incorrect data after power failures
		CALL	SelectNone

		MOVLW	_MinusSign		; '-'
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit0

		MOVLW	_MinusSign		; '-'
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit1

		MOVLW	_MinusSign		; '-'
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit2

WaitState1:
		CALL	SelectNone

;--------------------------------------------------------------------
		MOVF	DisplayDigit2,w
;	movlw 5bh
		MOVWF	_LED_Data
		CALL	Select2
		CALL	SelectNone

		MOVF	DisplayDigit1,w
;	movlw 0ffh
		MOVWF	_LED_Data
		CALL	Select1
		CALL	SelectNone

		MOVF	DisplayDigit1,w
;	movlw 0ffh
		MOVWF	_LED_Data
		CALL	Select0
		CALL	SelectNone

	CALL	CheckButtons
	BTFSS	Flag,_PlusButtonPressed
	GOTO	ExitWaitState
	BTFSS	Flag,_MinusButtonPressed
	GOTO	ExitWaitState
	BTFSS	Flag,_SetButtonPressed
	GOTO	ExitWaitState

;		GOTO	WaitState
ExitWaitState:
	CALL	SetInterruptValues
	CALL	EnableInterrupts
		RETURN

;--------------------------------------------------------------------
MainLoop:
#if 0
	CALL	CheckButtons
	BTFSS	Flag,_PlusButtonPressed
	CALL	IncDigit0
	BTFSS	Flag,_PlusButtonPressed
	CALL	UpdateDigit0

	BTFSS	Flag,_MinusButtonPressed
	CALL	IncDigit1
	BTFSS	Flag,_MinusButtonPressed
	CALL	UpdateDigit1

	BTFSS	Flag,_SetButtonPressed
	CALL	IncDigit2
	BTFSS	Flag,_SetButtonPressed
	CALL	UpdateDigit2
#endif
	RETURN

;--------------------------------------------------------------------
UpdateSelectedDigit:
;		CALL	SelectNone

		MOVLW	DigitsArea
		ADDWF	SelectedDigit,w
		MOVWF	FSR

		MOVF	INDF,w
		CALL	Bin2BCD
		CALL	LED_DisplayDigit
		MOVWF	_LED_Data
		MOVWF	temp

		MOVLW	DisplayDigitsArea
		ADDWF	SelectedDigit,w
		MOVWF	FSR
		MOVF	temp,w
		MOVWF	INDF

#if 0
; display selected digit
		MOVLW	DisplayDigitsArea
		ADDWF	SelectedDigit,w
		MOVWF	FSR
		MOVF	INDF,w
		MOVWF	_LED_Data

		MOVF	SelectedDigit,w
		ANDLW	(1<<_EnableOutputL)^0xFF
		MOVWF	PORTA

		CALL	SelectNone
#endif
		RETURN

;--------------------------------------------------------------------
_ButtonConst	EQU	.20

IncSelectedDigit:
		INCF	SetButtonCounterL,f
		MOVF	SetButtonCounterL,w
		SUBLW	_ButtonConst
		BTFSC	STATUS,C
		GOTO	IncSelectedDigitRet
		CLRF	SetButtonCounterL

		MOVLW	DigitsArea
		ADDWF	SelectedDigit,w
		MOVWF	FSR

		INCF	INDF,f
		MOVLW	.9+1
		SUBWF	INDF,w
		BTFSS	STATUS,C
		GOTO	IncSelectedDigitRet
		CLRF	INDF
IncSelectedDigitRet:
		RETURN

;--------------------------------------------------------------------
IncSelectedNumber:
		CALL	SetFlashCounter
		BCF	Flag,_DisableFlash

		INCF	PlusButtonCounterL,f
		MOVF	PlusButtonCounterL,w
		SUBLW	_ButtonConst
		BTFSC	STATUS,C
		GOTO	IncSelectedNumberRet1
	MOVF	SelectedDigit,w
	MOVWF	OldSelectedDigit
		CLRF	PlusButtonCounterL
		INCF	SelectedDigit,f
		MOVLW	_NumberOfChannels
		SUBWF	SelectedDigit,w
		BTFSS	STATUS,C
		GOTO	IncSelectedNumberRet
		CLRF	SelectedDigit
IncSelectedNumberRet:
; turn on previously selected digit if it was off during flashing process
		MOVF	OldSelectedDigit,w
		SUBWF	SelectedDigit,w
		BTFSS	STATUS,Z
		CALL	FlashOldSelectedDigitOn
IncSelectedNumberRet1:
		RETURN

;--------------------------------------------------------------------
DecSelectedNumber:
		CALL	SetFlashCounter
		BCF	Flag,_DisableFlash

		INCF	MinusButtonCounterL,f
		MOVF	MinusButtonCounterL,w
		SUBLW	_ButtonConst
		BTFSC	STATUS,C
		GOTO	DecSelectedNumberRet1

	MOVF	SelectedDigit,w
	MOVWF	OldSelectedDigit

		CLRF	MinusButtonCounterL

		MOVLW	.1
		SUBWF	SelectedDigit,w
		BTFSC	STATUS,C
		GOTO	DecSelectedNumber01
; less than zero
		MOVLW	_NumberOfChannels
		MOVWF	SelectedDigit
DecSelectedNumber01:
		DECF	SelectedDigit,f
		MOVLW	_NumberOfChannels
		SUBWF	SelectedDigit,w
		BTFSS	STATUS,C
		GOTO	DecSelectedNumberRet
		CLRF	SelectedDigit
DecSelectedNumberRet:
; turn on previously selected digit if it was off during flashing process
		MOVF	OldSelectedDigit,w
		SUBWF	SelectedDigit,w
		BTFSS	STATUS,Z
		CALL	FlashOldSelectedDigitOn
DecSelectedNumberRet1:
		RETURN

;--------------------------------------------------------------------
CheckButtons:
		CLRF	PORTB

; Reprogram port A for Input
		BSF	STATUS,RP0
		MOVLW	_Init_A2
		MOVWF	TRISA		;Set data direction for PORTA
		BCF	STATUS,RP0

		BCF	Flag,_PlusButtonPressed
#if 0
		BTFSS	PORTA,_PlusButton
#else
		BTFSC	PORTA,_PlusButton
#endif
		BSF	Flag,_PlusButtonPressed

		BCF	Flag,_MinusButtonPressed
#if 0
		BTFSS	PORTA,_MinusButton
#else
		BTFSC	PORTA,_MinusButton
#endif
		BSF	Flag,_MinusButtonPressed
		
		BCF	Flag,_SetButtonPressed
#if 0
		BTFSS	PORTA,_SetButton
#else
		BTFSC	PORTA,_SetButton
#endif
		BSF	Flag,_SetButtonPressed

; Reprogram port A for Output
		BSF	STATUS,RP0
		MOVLW	_Init_A1
		MOVWF	TRISA		;Set data direction for PORTA
		BCF	STATUS,RP0
;	MOVF	RAMportB,w
;	MOVWF	PORTB
	MOVF	RAMportA,w
	MOVWF	PORTA

		RETURN
		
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

;----------------- Initialization on power-on -------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A1
		MOVWF	TRISA		;Set data direction for PORTA
		MOVLW	_Init_B1
		MOVWF	TRISB		;Set data direction for PORTB
		BCF	STATUS,RP0
		CLRF	PORTA		; turn off everything
		CLRF	PORTB		;

		CLRF	SelectedDigit

		CLRF	Digit0
		CLRF	Digit1
		CLRF	Digit2
#if !TestBoard
Digit3			EQU	46h
Digit4			EQU	47h
Digit5			EQU	48h
Digit6			EQU	49h
Digit7			EQU	4Ah
Digit8			EQU	4Bh
Digit9			EQU	4Ch
#endif

		RETURN

;--------------------------------------------------------------------
SelectNone:
;	MOVLW	1<<_EnableOutputL
;	MOVWF	PORTA
	MOVLW	0xff
	MOVWF	PORTA
	RETURN

#if COMMON_ANODE
		MOVLW	0x00
#else
		MOVLW	0FFh
#endif
		MOVWF	RAMportA
		MOVWF	PORTA
;		CALL	UpdatePortA
		RETURN
Select0:
	MOVLW	0x00
	MOVWF	PORTA
	RETURN
#if COMMON_ANODE
		MOVLW	0x01
#else
		MOVLW	0xFE
#endif
		MOVWF	RAMportA
		MOVWF	PORTA
;		CALL	UpdatePortA
		RETURN
Select1:
	MOVLW	0x01
	MOVWF	PORTA
	RETURN
#if COMMON_ANODE
		MOVLW	0x02
#else
		MOVLW	0FDh
#endif
		MOVWF	RAMportA
		MOVWF	PORTA
;		CALL	UpdatePortA
		RETURN
Select2:
	MOVLW	0x02
	MOVWF	PORTA
	RETURN
#if COMMON_ANODE
		MOVLW	0x04
#else
		MOVLW	0xFB
#endif
		MOVWF	RAMportA
		MOVWF	PORTA
;		CALL	UpdatePortA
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
LED_DisplayDigit:
		MOVWF	LED_Digit
;		MOVF	LED_Digit,w		; check for range
		SUBLW	LED_Table1_end-LED_Table1-1
		BTFSS	STATUS,C
		GOTO	LEDerror		;C=0 if (-)
		MOVF	LED_Digit,w
LEDok1:
		MOVWF	Offset
		CALL	LED1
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
		RETLW	B'01100011'		; 'o' (upper)	12
		RETLW	B'00111110'		; 'U'	13 Out of Range
LED_Table1_end:
_SpaceSign	EQU	10h			; ' '
_MinusSign	EQU	11h			; '-'
_O_Sign		EQU	12h			; 'o'
_U_Sign		EQU	13h			; 'U'


;---------------------------------------------------------

		END

