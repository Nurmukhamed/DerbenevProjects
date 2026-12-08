;--------------------------------------------------------------------
; 7-segment LED routines:
; GetLED_Digit

;--------------------------------------------------------------------
;Memory used:
;LED_Digit		EQU	BASERAM+0x00

;--------------------------------------------------------------------
SetSegH:
#if LED_COMMON_ANODE
			ANDLW	0xFE
#else
			IORLW	0x01
#endif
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
; switch A<>H
			MOVWF	temp
			ANDLW	0xFE
			BTFSC	temp,7
			IORLW	0x01
			ANDLW	0x7F
			BTFSC	temp,0
			IORLW	0x80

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
#if LED_COMMON_ANODE
#define	LED_MASK	0xFF
#else
#define	LED_MASK	0x00
#endif
GetSym_0:		RETLW	B'00111111'^LED_MASK		; 0	00
			RETLW	B'00000110'^LED_MASK		; 1	01
			RETLW	B'01011011'^LED_MASK		; 2	02
			RETLW	B'01001111'^LED_MASK		; 3	03
			RETLW	B'01100110'^LED_MASK		; 4	04
			RETLW	B'01101101'^LED_MASK		; 5	05
			RETLW	B'01111101'^LED_MASK		; 6	06
			RETLW	B'00100111'^LED_MASK		; 7	07
			RETLW	B'01111111'^LED_MASK		; 8	08
			RETLW	B'01101111'^LED_MASK		; 9	09
GetSym_A:		RETLW	B'01110111'^LED_MASK		; A	0A
GetSym_b:		RETLW	B'01111100'^LED_MASK		; b	0B
GetSym_C:		RETLW	B'00111001'^LED_MASK		; C	0C
GetSym_d:		RETLW	B'01011110'^LED_MASK		; d	0D
			RETLW	B'01111001'^LED_MASK		; e	0E
GetSym_F:		RETLW	B'01110001'^LED_MASK		; f	0F
GetSym_Space:		RETLW	B'00000000'^LED_MASK		; ' '	10
GetSym_Minus:		RETLW	B'01000000'^LED_MASK		; '-'	11
			RETLW	B'01100011'^LED_MASK		; 'o' (upper)	12
GetSym_L:		RETLW	B'00111000'^LED_MASK		; 'L'
			RETLW	B'00111110'^LED_MASK		; 'U'	 Out of Range
LED_Table1_end:
GetSym_n:		RETLW	B'01010100'^LED_MASK		; n
GetSym_c:		RETLW	B'01011000'^LED_MASK		; c
GetSym_P:		RETLW	B'01110011'^LED_MASK		; 'P'
GetSym_u:		RETLW	B'00011100'^LED_MASK		; 'u'
GetSym_H:		RETLW	B'01110110'^LED_MASK		; 'H'
GetSym_I:		RETLW	B'00110000'^LED_MASK		; 'I'
GetSym_t:		RETLW	B'01111000'^LED_MASK		; 't'
GetSym_r:		RETLW	B'01010000'^LED_MASK		; 'r'

_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_O_Sign			EQU	12h			; 'o'
_L_Sign			EQU	13h			; 'L'
_U_Sign			EQU	14h			; 'U'

