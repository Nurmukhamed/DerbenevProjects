;Date: 12-Apr-1998
;------------------- Project 'EYE' --------------------
;F=4MHz
	TITLE	"Project 'EYE'"
	LIST P=16F84

	INCLUDE	"PicReg.equ"
	INCLUDE	"Ram.asm"
	INCLUDE	"Pins.asm"
	INCLUDE "Const.asm"

	ORG	0
	GOTO	Start

Start:
	CALL	Init
Begin:
	CALL	IncElapsedTime
	CALL	TimeoutCheck
	BTFSS	STATUS,Z
	GOTO	Begin1
	CALL	ClearElapsedTime
	INCF	LED_Counter,f
Begin1:
	MOVF	LED_Counter,w
	MOVWF	LED_Byte
	CALL	LED_DisplayByte
	GOTO	Begin

;Initialization
Init:
;Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

;Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0

;Clear/set variables
		CLRF	LED_Counter
		CALL	ClearElapsedTime
		CALL	SetLEDTimeout
		RETURN

;
LED_DisplayByte:
		MOVF	LED_Byte,w
		ANDLW	0F0h
		MOVWF	LED_Digit
		RRF	LED_Digit,f
		RRF	LED_Digit,f
		RRF	LED_Digit,f
		RRF	LED_Digit,f
		BCF	Port1,_SelectHighSeg	; Select higher digit
		BSF	Port1,_SelectLowSeg	;
		CALL	LED_DisplayDigitH

		MOVF	LED_Byte,w
		ANDLW	0Fh
		MOVWF	LED_Digit
		BSF	Port1,_SelectHighSeg	; Select lower digit
		BCF	Port1,_SelectLowSeg	;
		CALL	LED_DisplayDigitL

		BSF	Port1,_SelectLowSeg	; Deselect lower digit

		RETURN

LED_DisplayDigitH:
		MOVF	LED_Digit,w		; check for range
		SUBLW	LED_Table1_end-LED_Table1-1
		BTFSS	STATUS,C
		GOTO	LEDerrorH		;C=0 if (-)
		MOVF	LED_Digit,w
LEDok1H:
		MOVWF	Offset
		CALL	LED1
		MOVWF	LED_Digit
		CALL	LED_OutDigitH
		RETURN	

LEDerrorH:	MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
		GOTO	LEDok1H

LED_DisplayDigitL:
		MOVF	LED_Digit,w		; check for range
		SUBLW	LED_Table1_end-LED_Table1-1
		BTFSS	STATUS,C
		GOTO	LEDerrorL		;C=0 if (-)
		MOVF	LED_Digit,w
LEDok1L:
		MOVWF	Offset
		CALL	LED1
		MOVWF	LED_Digit
		CALL	LED_OutDigitL
		RETURN	

LEDerrorL:	MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
		GOTO	LEDok1L
LED1:
		MOVLW	LOW LED_Table1		;
		ADDWF	Offset,1		; Offset is [00..10h]
		MOVLW	HIGH LED_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
LED_Table1:
		RETLW	B'00111111'		;0	00
		RETLW	B'00000110'		;1	01
		RETLW	B'01011011'		;2	02
		RETLW	B'01001111'		;3	03
		RETLW	B'01100110'		;4	04
		RETLW	B'01101101'		;5	05
		RETLW	B'01111101'		;6	06
		RETLW	B'00100111'		;7	07
		RETLW	B'01111111'		;8	08
		RETLW	B'01101111'		;9	09
		RETLW	B'01110111'		;A	0A
		RETLW	B'01111100'		;b	0B
		RETLW	B'00111001'		;c	0C
		RETLW	B'01011110'		;d	0D
		RETLW	B'01111001'		;e	0E
		RETLW	B'01110001'		;f	0F
		RETLW	B'00000000'		;' '	10
		RETLW	B'01000000'		;'-'	11
		RETLW	B'00111110'		;'U'	12 Out of Range
LED_Table1_end:
_SpaceSign	EQU	10h			;' '
;#####################################################	

;Standard Procedure
;LED_OutDigit:
;		MOVF	LED_Digit,w
;		MOVWF	_LED_Data
;		RETURN

;Light one single segment at a time
LED_OutDigit:
		MOVLW	1
		MOVWF	BitMask
LED_Cycle:	
		MOVF	LED_Digit,w
		ANDWF	BitMask,w		
		MOVWF	_LED_Data	;Light LED single segment
		NOP
		NOP
		NOP
		NOP
		RLF	BitMask,f
		BTFSS	STATUS,C
		GOTO	LED_Cycle
		CLRF	_LED_Data
		RETURN		

LED_OutDigitL:
		MOVLW	1
		MOVWF	BitMask
LED_CycleL:	
		MOVF	LED_Digit,w
		ANDWF	BitMask,w		
		BCF	Port1,_SelectLowSeg	;
		MOVWF	_LED_Data	;Light LED single segment
		NOP
		NOP
		NOP
		NOP
		BSF	Port1,_SelectLowSeg	;
		RLF	BitMask,f
		BTFSS	STATUS,C
		GOTO	LED_CycleL
		CLRF	_LED_Data
		RETURN		

LED_OutDigitH:
		MOVLW	1
		MOVWF	BitMask
LED_CycleH:	
		MOVF	LED_Digit,w
		ANDWF	BitMask,w		
		BCF	Port1,_SelectHighSeg	;
		MOVWF	_LED_Data	;Light LED single segment
		NOP
		NOP
		NOP
		NOP
		BSF	Port1,_SelectHighSeg	;
		RLF	BitMask,f
		BTFSS	STATUS,C
		GOTO	LED_CycleH
		CLRF	_LED_Data
		RETURN		

;################# Set timeout ####################
SetLEDTimeout:
		MOVLW	_LEDTimeoutG
		MOVWF	TimeoutG
		MOVLW	_LEDTimeoutH
		MOVWF	TimeoutH
		MOVLW	_LEDTimeoutL
		MOVWF	TimeoutL
		RETURN

;############## Clear Elapsed Time ###########################
ClearElapsedTime:
		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG
		RETURN

;############## Increment Elapsed Time ###########################
IncElapsedTime:
		INCFSZ	ElapsedTimeL,f
		GOTO	IE0
		INCFSZ	ElapsedTimeH,f
		GOTO	IE0
		INCF	ElapsedTimeG,f
IE0:
		RETURN

;############## Timeout Check ###########################
TimeoutCheck:
;Compare ElapsedTime And specified Time
;Compare highest bytes
		MOVF	TimeoutG,W		;
		SUBWF	ElapsedTimeG,w		;W:=ElapsedTimeG-nn
		BTFSS	STATUS,C
		GOTO	TE_Exit			;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
		BTFSS	STATUS,Z
		GOTO	Timeout			;ElapsedTimeH>SpecifiedTimeH
;Compare higher bytes
		MOVF	TimeoutH,W		;
		SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
		BTFSS	STATUS,C
		GOTO	TE_Exit			;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
		BTFSS	STATUS,Z
		GOTO	Timeout			;ElapsedTimeH>SpecifiedTimeH
CompareL:
;Compare lower bytes
		MOVF	TimeoutL,W		;
		SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
		BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
		GOTO	TE_Exit
;If ElapsedTime>Timeout Value then we're here
Timeout:
		RETLW	0			; Timeout has been reached
TE_Exit:
		RETLW	1			; Timeout hasn't been reached
		RETURN

	END
