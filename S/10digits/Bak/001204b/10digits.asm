; Date: 04-Dec-2000 Rev. B
;------------------- Project 'ELECTRONIC 10-digit DISPLAY' --------------------
; Static Indication
; 32768Hz Resonator
; Status: seems OK (tested on 3-digit board)
;

#include <p16F84.inc>		; processor specific variable definitions

#define COMMON_ANODE 1		; not implemented
#define TestBoard	1	; 3 digits for test board, 10 - for actual
; 
#define MinusButtonSupport	0
#define AutoRefresh	1

	 __CONFIG   _CP_ON & _WDT_OFF & _PWRTE_ON & _LP_OSC

;		TITLE	""
		LIST P=16F84

;		INCLUDE	"PicReg.equ"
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
		CALL	InitState
Begin:
		CALL	MainLoop
		GOTO	Begin

;--------------------------------------------------------------------
; set flashing time (0x00FF is 16 second appx.)
SetFlashCounter:
		MOVLW	0x00
		MOVWF	FlashOnCounterH
		MOVLW	0xFF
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
		BTFSC	Flag,_PlusButtonPressed
		GOTO	IntHandle_S02
; PLUS button pressed
; check if it was not pressed before
		BTFSC	Flag,_PlusButtonFlag
		GOTO	IntHandle_S01		; do nothing if button is still pressed
; it was not pressed before
		CALL	IncSelectedNumber
		BSF	Flag,_PlusButtonFlag
		GOTO	IntHandle_S03
IntHandle_S02:
		BTFSC	Flag,_PlusButtonPressed
		BCF	Flag,_PlusButtonFlag
IntHandle_S01:
IntHandle_S03:

#if MinusButtonSupport
		BTFSS	Flag,_MinusButtonPressed
		CALL	DecSelectedNumber
#endif
		BTFSC	Flag,_SetButtonPressed
		GOTO	IntHandle_T02
; Set button pressed
; check if it was not pressed before
		BTFSC	Flag,_SetButtonFlag
		GOTO	IntHandle_T01		; do nothing if button is still pressed
; it was not pressed before
		CALL	IncSelectedDigit
		CALL	UpdateSelectedDigit
		BSF	Flag,_SetButtonFlag
		GOTO	IntHandle_T03
IntHandle_T02:
		BTFSC	Flag,_SetButtonPressed
		BCF	Flag,_SetButtonFlag
IntHandle_T01:
IntHandle_T03:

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
		
#if 0
;------------------- Disable Interrupts -----------------------
DisableInterrupts:
		MOVWF	int_temp
DisableInterrupts1:
		CLRF	INTCON
		MOVF	INTCON,f		; check for zero
		BTFSS	STATUS,Z
		GOTO	DisableInterrupts1
		MOVF	int_temp,w
		RETURN
#endif

;--------------------------------------------------------------------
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
		MOVWF	int_temp
		MOVLW	B'10000000'+(1<<T0IE)	;10100000
		MOVWF	INTCON
		MOVF	int_temp,w
		RETURN

;--------------------------------------------------------------------
FlashSelectedDigit:
		BTFSS	Flag,_DisableFlash
		GOTO	FlashSelectedDigit00
#if AutoRefresh
		CALL	RefreshDigit
#endif
		GOTO	FlashSelectedDigitRet
FlashSelectedDigit00:
; decrement flash counter
		MOVLW	.1
		SUBWF	FlashOnCounterL,w
		BTFSC	STATUS,C
		GOTO	FlashSelectedDigit0
; 
		MOVLW	0xFF
		MOVWF	FlashOnCounterL

		MOVLW	.1
		SUBWF	FlashOnCounterH,w
		BTFSC	STATUS,C
		GOTO	FlashSelectedDigit0a
; counter is zero - disable flashing
#if 1
; write to EEPROM
		MOVLW	DigitsArea+0	; beginning
		MOVWF	FSR

		CLRF	temp1
WR_Cycle1:
		MOVF	temp1,w		; Addr
		MOVWF	EEADR

		MOVF	INDF,w
		MOVWF	EEDATA
		CALL	EEPROMwrite
		INCF	temp1,f

		INCF	FSR,f
		MOVF	FSR,w
		SUBLW	DigitsArea+_NumberOfChannels
		BTFSS	STATUS,Z
		GOTO	WR_Cycle1
;$$$$$
#else
		MOVLW	0x00		; Addr
		MOVWF	EEADR

		MOVLW	0x4
		MOVWF	EEDATA
		CALL	EEPROMwrite

		MOVLW	0x01		; Addr
		MOVWF	EEADR

		MOVLW	0x5
		MOVWF	EEDATA
		CALL	EEPROMwrite
#endif
		BSF	Flag,_DisableFlash
		GOTO	FlashSelectedDigitOn
FlashSelectedDigit0a:
		DECF	FlashOnCounterH,f
		GOTO	FlashSelectedDigit0b
FlashSelectedDigit0:
		DECF	FlashOnCounterL,f
FlashSelectedDigit0b:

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
		GOTO	FlashSelectedDigitRet

FlashSelectedDigitOn:
; display selected digit
FlashSelected01:
		CALL	DisplaySelectedDigit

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
InitState:
; get data from EEPROM
		CALL	SelectNone

		MOVLW	DigitsArea
		MOVWF	FSR

		CLRF	SelectedDigit
InitCycle1:
		MOVF	SelectedDigit,w		; Addr
		MOVWF	EEADR
		CALL	EEPROMread
;		MOVLW	.02
		MOVWF	INDF
		INCF	SelectedDigit,f
		INCF	FSR,f
		MOVF	FSR,w
		SUBLW	DigitsArea+_NumberOfChannels
		BTFSS	STATUS,Z
		GOTO	InitCycle1

		MOVLW	_NumberOfChannels-1
		MOVWF	SelectedDigit
InitCycle2:
		CALL	DisplaySelectedDigit
		DECFSZ	SelectedDigit,f
		GOTO	InitCycle2
		CALL	DisplaySelectedDigit

; update DisplayDigits
		CLRF	SelectedDigit
UpdCycle1:
		CALL	UpdateSelectedDigit
		INCF	SelectedDigit,f
		MOVF	SelectedDigit,w
		SUBLW	_NumberOfChannels-1
		BTFSC	STATUS,C
		GOTO	UpdCycle1

; initialize variables
		CLRF	SetButtonCounterL
		CLRF	PlusButtonCounterL

#if MinusButtonSupport
		CLRF	MinusButtonCounterL
#endif
		CLRF	SelectedDigit

		CLRF	Digit0
		CLRF	Digit1
		CLRF	Digit2
#if !TestBoard
		CLRF	Digit3
		CLRF	Digit4
		CLRF	Digit5
		CLRF	Digit6
		CLRF	Digit7
		CLRF	Digit8
		CLRF	Digit9
#endif
		BSF	Flag,_DisableFlash

#if AutoRefresh
		CLRF	Digit2Refresh
#endif
		CALL	SetInterruptValues
		CALL	EnableInterrupts
		RETURN

;--------------------------------------------------------------------
MainLoop:
; nothing to do - everything is based on timer interrupts
; update all digits
		RETURN

;--------------------------------------------------------------------
UpdateSelectedDigit:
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
		RETURN

;--------------------------------------------------------------------
DisplaySelectedDigit:
; display selected digit
		CALL	SelectNone

		MOVLW	DisplayDigitsArea
		ADDWF	SelectedDigit,w
		MOVWF	FSR
		MOVF	INDF,w
		MOVWF	_LED_Data

		MOVF	SelectedDigit,w
		ANDLW	(1<<_EnableOutputL)^0xFF
		MOVWF	PORTA

		CALL	SelectNone
		RETURN

#if AutoRefresh
;--------------------------------------------------------------------
RefreshDigit:
		INCF	Digit2Refresh,f
		MOVLW	_NumberOfChannels
		SUBWF	Digit2Refresh,w
		BTFSS	STATUS,C
		GOTO	RefreshDigit1
		CLRF	Digit2Refresh

RefreshDigit1:
; refresh the digit specified in Digit2Refresh
		CALL	SelectNone

		MOVLW	DisplayDigitsArea
		ADDWF	Digit2Refresh,w
		MOVWF	FSR
		MOVF	INDF,w
		MOVWF	_LED_Data

		MOVF	Digit2Refresh,w
		ANDLW	(1<<_EnableOutputL)^0xFF
		MOVWF	PORTA

		CALL	SelectNone
		RETURN
#endif

;--------------------------------------------------------------------
_ButtonConst	EQU	.15

IncSelectedDigit:
; if no flash then there's nothing to increment
		BTFSC	Flag,_DisableFlash
		GOTO	IncSelectedDigitRet

;;		INCF	SetButtonCounterL,f
;;		MOVF	SetButtonCounterL,w
;;		SUBLW	_ButtonConst
;;		BTFSC	STATUS,C
;;		GOTO	IncSelectedDigitRet
;;		CLRF	SetButtonCounterL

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

;;		INCF	PlusButtonCounterL,f
;;		MOVF	PlusButtonCounterL,w
;;		SUBLW	_ButtonConst
;;		BTFSC	STATUS,C
;;		GOTO	IncSelectedNumberRet1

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

#if MinusButtonSupport
;--------------------------------------------------------------------
DecSelectedNumber:
		CALL	SetFlashCounter
		BCF	Flag,_DisableFlash

;;		INCF	MinusButtonCounterL,f
;;		MOVF	MinusButtonCounterL,w
;;		SUBLW	_ButtonConst
;;		BTFSC	STATUS,C
;;		GOTO	DecSelectedNumberRet1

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
#endif

;--------------------------------------------------------------------
CheckButtons:
		CLRF	PORTB

; Reprogram port A for Input
		BSF	STATUS,RP0
		MOVLW	_Init_A2
		MOVWF	PORTA	;TRISA		;Set data direction for PORTA
		BCF	STATUS,RP0

		BCF	Flag,_PlusButtonPressed
#if 0
		BTFSS	PORTA,_PlusButton
#else
		BTFSC	PORTA,_PlusButton
#endif
		BSF	Flag,_PlusButtonPressed

#if MinusButtonSupport
		BCF	Flag,_MinusButtonPressed
#if 0
		BTFSS	PORTA,_MinusButton
#else
		BTFSC	PORTA,_MinusButton
#endif
		BSF	Flag,_MinusButtonPressed
#endif
		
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
		MOVWF	PORTA	;TRISA		;Set data direction for PORTA
		BCF	STATUS,RP0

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
		MOVWF	PORTA	;TRISA		;Set data direction for PORTA
		MOVLW	_Init_B1
		MOVWF	PORTB	;TRISB		;Set data direction for PORTB
		BCF	STATUS,RP0
		CLRF	PORTA		; turn off everything
		CLRF	PORTB		;

		RETURN

;--------------------------------------------------------------------
SelectNone:
;		MOVLW	1<<_EnableOutputL
;		MOVWF	PORTA
		MOVLW	0xff
		MOVWF	PORTA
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
;---------- EEPROM Data Read -----------------
; in:	EEADR=address
EEPROMread:
		BCF	STATUS,RP0
;		MOVLW	0		; Addr
;		MOVWF	EEADR
		BSF	STATUS,RP0	; bank 1
		BSF	EECON1,RD	; EE Read
		BCF	STATUS,RP0	; Bank 0
		MOVF	EEDATA,w	;
		RETURN

;---------- EEPROM Data Write ----------------
; in:	EEADR=address
;	EEDATA=data to be written
EEPROMwrite:
;		MOVLW	0		; Set Addr
;		MOVWF	EEADR
;		MOVLW	20h		; Set Data
;		MOVWF	EEDATA		;

		BSF	STATUS,RP0	; bank 1
;		BCF	INTCON,GIE	; Disable interrupts
		BSF	EECON1,WREN	; enable write
		MOVLW	55h
		MOVWF	EECON2
		MOVLW	0AAh
		MOVWF	EECON2
; initiate write cycle
		BSF	EECON1,WR
WaitWriteComplete:
		BTFSC	EECON1,WR
		GOTO	WaitWriteComplete

;		BSF	INTCON,GIE	; Enable Interrupts
;- Write Verify -
		BCF	STATUS,RP0
		MOVF	EEDATA,w
		BSF	STATUS,RP0	; bank 1
		BSF	EECON1,RD	; Read the value written
		BCF	STATUS,RP0	; bank 0
; compare values in WREG and in EEDATA
		SUBWF	EEDATA,w
		BTFSS	STATUS,Z
		GOTO	WriteError
		RETURN
WriteError:
		GOTO	CriticalError
CriticalError:
		CALL	SelectNone
		GOTO	$
;---------------------------------------------------------



		END

