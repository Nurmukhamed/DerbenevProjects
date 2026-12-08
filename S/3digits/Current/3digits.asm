; Date: 22-Feb-2000 22:50 Rev. A
;------------------- Project 'ELECTRONIC 3-digit DISPLAY' --------------------
; Static Indication
; 32768Hz Resonator
#include <p16F84.inc>        ; processor specific variable definitions
#define COMMON_ANODE 1
	 __CONFIG   _CP_ON & _WDT_OFF & _PWRTE_ON & _LP_OSC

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

IntHandle:
		NOP
		RETFIE

Start:
		CALL	PowerOnInit
		CALL	WaitState
Begin:
		CALL	MainLoop
		GOTO	Begin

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

;--------------------------------------------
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
	BTFSS	Flag,_Button0_Pressed
	GOTO	ExitWaitState
	BTFSS	Flag,_Button1_Pressed
	GOTO	ExitWaitState
	BTFSS	Flag,_Button2_Pressed
	GOTO	ExitWaitState

		GOTO	WaitState
ExitWaitState:
		RETURN

;--------------------------------------------------------------------
CheckPower:
	GOTO	CheckPower0
; if no power - while running on battery
DoNothing:
	CLRF	PORTB
	CLRF	PORTA
CheckPower0:
	BTFSS	PORTA,_Power
	GOTO	DoNothing
	RETURN

;--------------------------------------------------------------------
MainLoop:
	CALL	CheckButtons
	BTFSS	Flag,_Button0_Pressed
	CALL	IncDigit0
	BTFSS	Flag,_Button0_Pressed
	CALL	UpdateDigit0

	BTFSS	Flag,_Button1_Pressed
	CALL	IncDigit1
	BTFSS	Flag,_Button1_Pressed
	CALL	UpdateDigit1

	BTFSS	Flag,_Button2_Pressed
	CALL	IncDigit2
	BTFSS	Flag,_Button2_Pressed
	CALL	UpdateDigit2

	RETURN

;--------------------------------------------------------------------
UpdateDigit0:
		CALL	SelectNone

		MOVF	Digit0,w
		CALL	Bin2BCD
		CALL	LED_DisplayDigit
		MOVWF	_LED_Data
		CALL	Select0
		CALL	SelectNone
		RETURN

;--------------------------------------------------------------------
UpdateDigit1:
		CALL	SelectNone

		MOVF	Digit1,w
		CALL	Bin2BCD
		CALL	LED_DisplayDigit
		MOVWF	_LED_Data
		CALL	Select1
		CALL	SelectNone
		RETURN

;--------------------------------------------------------------------
UpdateDigit2:
		CALL	SelectNone

		MOVF	Digit2,w
		CALL	Bin2BCD
		CALL	LED_DisplayDigit
		MOVWF	_LED_Data
		CALL	Select2
		CALL	SelectNone
		RETURN

;--------------------------------------------------------------------
_ButtonConst	EQU	.28

IncDigit0:
		INCF	Button0_CounterL,f
		MOVF	Button0_CounterL,w
		SUBLW	_ButtonConst
		BTFSC	STATUS,C
		GOTO	IncDigit0Ret
		CLRF	Button0_CounterL
		INCF	Digit0,f
		MOVLW	.9+1
		SUBWF	Digit0,w
		BTFSS	STATUS,C
		GOTO	IncDigit0Ret
		CLRF	Digit0
IncDigit0Ret:
		RETURN

;--------------------------------------------------------------------
IncDigit1:
		INCF	Button1_CounterL,f
		MOVF	Button1_CounterL,w
		SUBLW	_ButtonConst
		BTFSC	STATUS,C
		GOTO	IncDigit1Ret
		CLRF	Button1_CounterL
		INCF	Digit1,f
		MOVLW	.9+1
		SUBWF	Digit1,w
		BTFSS	STATUS,C
		GOTO	IncDigit1Ret
		CLRF	Digit1
IncDigit1Ret:
		RETURN

;--------------------------------------------------------------------
IncDigit2:
		INCF	Button2_CounterL,f
		MOVF	Button2_CounterL,w
		SUBLW	_ButtonConst
		BTFSC	STATUS,C
		GOTO	IncDigit2Ret
		CLRF	Button2_CounterL
		INCF	Digit2,f
		MOVLW	.9+1
		SUBWF	Digit2,w
		BTFSS	STATUS,C
		GOTO	IncDigit2Ret
		CLRF	Digit2
IncDigit2Ret:
		RETURN

;--------------------------------------------------------------------
CheckButtons:
		CLRF	PORTB

; Reprogram port A for Input
		BSF	STATUS,RP0
		MOVLW	_Init_A2
		MOVWF	TRISA		;Set data direction for PORTA
		BCF	STATUS,RP0

		BCF	Flag,_Button0_Pressed
#if 0
		BTFSS	PORTA,_Button0
#else
		BTFSC	PORTA,_Button0
#endif
		BSF	Flag,_Button0_Pressed

		BCF	Flag,_Button1_Pressed
#if 0
		BTFSS	PORTA,_Button1
#else
		BTFSC	PORTA,_Button1
#endif
		BSF	Flag,_Button1_Pressed
		
		BCF	Flag,_Button2_Pressed
#if 0
		BTFSS	PORTA,_Button2
#else
		BTFSC	PORTA,_Button2
#endif
		BSF	Flag,_Button2_Pressed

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

		CLRF	Digit0
		CLRF	Digit1
		CLRF	Digit2
		RETURN

;--------------------------------------------------------------------
SelectNone:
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

