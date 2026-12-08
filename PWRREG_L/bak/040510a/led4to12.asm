;--------------------------------------------------------------------
; 12-LED driver using only 3 digital I/O pins
; concept from Microchip AN234
;
; Dynamic indication
;--------------------------------------------------------------------
; Updated: 2003-0619

#define	_NumberOfLEDs	D'10'	; 10 is maximum allowed here

#define	LED_PORT	PORTC
#define	LED_SEL0	_LED_SEL0
#define	LED_SEL1	_LED_SEL1
#define	LED_SEL2	_LED_SEL2
#define	LED_SEL3	_LED_SEL3
#define RAM_LED_PORT	RAMportC

;--------------------------------------------------------------------
; Routines:

; LED_BarRefresh

; Used memory locations:
#if 0
LED_StateH	EQU	BASERAM+0x01
LED_StateL	EQU	BASERAM+0x02
LED_Counter	EQU	BASERAM+0x03

Sample:
; set which LEDs to light
		MOVLW	B'00000011'
		MOVWF	LED_StateH
		MOVLW	B'00101101'
		MOVWF	LED_StateL
SampleLoop:
	  	CALL	LED_Refresh
		GOTO	SampleLoop
#endif

;--------------------------------------------------------------------
LED_BarInit:
		CLRF	LED_Counter
		CLRF	LED_StateH
		CLRF	LED_StateL
		RETURN

;--------------------------------------------------------------------
; in: LED_StateL - 1 means that corresponding LED is ON
LED_BarRefresh:
; increment byte. if byte>max then clear
		INCF	LED_Counter,f
		MOVF	LED_Counter,w
		SUBLW	_NumberOfLEDs-1
		BTFSS	STATUS,C
		CLRF	LED_Counter

		MOVF	LED_Counter,w
		MOVWF	Offset

		MOVLW	LOW LED_RefreshTable	;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH LED_RefreshTable
		BTFSC	STATUS,C
		ADDLW	0x01
		MOVWF	PCLATH

		MOVF	Offset,w
		MOVWF	PCL

;--------------------------------------------------------------------
LED_RefreshTable:
		GOTO	LED_Refresh01
		GOTO	LED_Refresh02
		GOTO	LED_Refresh03
		GOTO	LED_Refresh04
		GOTO	LED_Refresh05
		GOTO	LED_Refresh06
		GOTO	LED_Refresh07
		GOTO	LED_Refresh08
		GOTO	LED_Refresh09
		GOTO	LED_Refresh10
;--------------------------------------------------------------------
LED_RefreshRet:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
;--------------------------------------------------------------------
LED_RefreshDelay:
		GOTO	$+1
		NOP
		RETURN

;--------------------------------------------------------------------
LED_BarOff:
		MOVLW	(1<<LED_SEL0)|(1<<LED_SEL1)|(1<<LED_SEL2)|(1<<LED_SEL3)
;		GOTO	SetTRIS
;--------------------------------------------------------------------
; in: W: TRIS - bitmask to set bits
SetTRIS:
		BSF	STATUS,RP0	; Page 1
		IORWF	LED_PORT,f
		BCF	STATUS,RP0	; Page 0
		RETURN

;--------------------------------------------------------------------
; in: W: TRIS - bitmask to clear bits (AND operation)
ResetTRIS:
		BSF	STATUS,RP0	; Page 1
		ANDWF	LED_PORT,f
		BCF	STATUS,RP0	; Page 0
		RETURN

;--------------------------------------------------------------------
LED_Refresh01:
; LED_Off
		MOVLW	(1<<LED_SEL0)|(1<<LED_SEL1)|(1<<LED_SEL2)|(1<<LED_SEL3)
		BSF	STATUS,RP0	; Page 1
		IORWF	LED_PORT,f
		BCF	STATUS,RP0	; Page 0
; check LED1
		BTFSS	LED_StateH,1
		GOTO	LED_RefreshRet
; 
		BCF	RAM_LED_PORT,LED_SEL0
		BSF	RAM_LED_PORT,LED_SEL1
		MOVF	RAM_LED_PORT,w
		MOVWF	LED_PORT
		MOVLW	((1<<LED_SEL0)|(1<<LED_SEL1))^0xFF
		GOTO	ResetTRIS

;--------------------------------------------------------------------
LED_Refresh02:
; LED_Off
		MOVLW	(1<<LED_SEL0)|(1<<LED_SEL1)|(1<<LED_SEL2)|(1<<LED_SEL3)
		BSF	STATUS,RP0	; Page 1
		IORWF	LED_PORT,f
		BCF	STATUS,RP0	; Page 0
; check LED2
		BTFSS	LED_StateH,0
		GOTO	LED_RefreshRet
; 
		BCF	RAM_LED_PORT,LED_SEL1
		BSF	RAM_LED_PORT,LED_SEL2
		MOVF	RAM_LED_PORT,w
		MOVWF	LED_PORT
		MOVLW	((1<<LED_SEL1)|(1<<LED_SEL2))^0xFF
		GOTO	ResetTRIS

;--------------------------------------------------------------------
LED_Refresh03:
; LED_Off
		MOVLW	(1<<LED_SEL0)|(1<<LED_SEL1)|(1<<LED_SEL2)|(1<<LED_SEL3)
		BSF	STATUS,RP0	; Page 1
		IORWF	LED_PORT,f
		BCF	STATUS,RP0	; Page 0
; check LED3
		BTFSS	LED_StateL,7
		GOTO	LED_RefreshRet
; 
		BSF	RAM_LED_PORT,LED_SEL0
		BCF	RAM_LED_PORT,LED_SEL1
		MOVF	RAM_LED_PORT,w
		MOVWF	LED_PORT
		MOVLW	((1<<LED_SEL0)|(1<<LED_SEL1))^0xFF
		GOTO	ResetTRIS

;--------------------------------------------------------------------
LED_Refresh04:
; LED_Off
		MOVLW	(1<<LED_SEL0)|(1<<LED_SEL1)|(1<<LED_SEL2)|(1<<LED_SEL3)
		BSF	STATUS,RP0	; Page 1
		IORWF	LED_PORT,f
		BCF	STATUS,RP0	; Page 0
; check LED4
		BTFSS	LED_StateL,6
		GOTO	LED_RefreshRet
; 
		BSF	RAM_LED_PORT,LED_SEL1
		BCF	RAM_LED_PORT,LED_SEL2
		MOVF	RAM_LED_PORT,w
		MOVWF	LED_PORT
		MOVLW	((1<<LED_SEL1)|(1<<LED_SEL2))^0xFF
		GOTO	ResetTRIS

;--------------------------------------------------------------------
LED_Refresh05:
; LED_Off
		MOVLW	(1<<LED_SEL0)|(1<<LED_SEL1)|(1<<LED_SEL2)|(1<<LED_SEL3)
		BSF	STATUS,RP0	; Page 1
		IORWF	LED_PORT,f
		BCF	STATUS,RP0	; Page 0
; check LED5
		BTFSS	LED_StateL,5
		GOTO	LED_RefreshRet
; 
		BCF	RAM_LED_PORT,LED_SEL0
		BSF	RAM_LED_PORT,LED_SEL2
		MOVF	RAM_LED_PORT,w
		MOVWF	LED_PORT
		MOVLW	((1<<LED_SEL0)|(1<<LED_SEL2))^0xFF
		GOTO	ResetTRIS

;--------------------------------------------------------------------
LED_Refresh06:
; LED_Off
		MOVLW	(1<<LED_SEL0)|(1<<LED_SEL1)|(1<<LED_SEL2)|(1<<LED_SEL3)
		BSF	STATUS,RP0	; Page 1
		IORWF	LED_PORT,f
		BCF	STATUS,RP0	; Page 0
; check LED6
		BTFSS	LED_StateL,4
		GOTO	LED_RefreshRet
; 
		BSF	RAM_LED_PORT,LED_SEL0
		BCF	RAM_LED_PORT,LED_SEL2
		MOVF	RAM_LED_PORT,w
		MOVWF	LED_PORT
		MOVLW	((1<<LED_SEL0)|(1<<LED_SEL2))^0xFF
		GOTO	ResetTRIS
;--------------------------------------------------------------------
LED_Refresh07:
; LED_Off
		MOVLW	(1<<LED_SEL0)|(1<<LED_SEL1)|(1<<LED_SEL2)|(1<<LED_SEL3)
		BSF	STATUS,RP0	; Page 1
		IORWF	LED_PORT,f
		BCF	STATUS,RP0	; Page 0
; check LED7
		BTFSS	LED_StateL,3
		GOTO	LED_RefreshRet
; 
		BSF	RAM_LED_PORT,LED_SEL3
		BCF	RAM_LED_PORT,LED_SEL2
		MOVF	RAM_LED_PORT,w
		MOVWF	LED_PORT
		MOVLW	((1<<LED_SEL2)|(1<<LED_SEL3))^0xFF
		GOTO	ResetTRIS
;--------------------------------------------------------------------
LED_Refresh08:
; LED_Off
		MOVLW	(1<<LED_SEL0)|(1<<LED_SEL1)|(1<<LED_SEL2)|(1<<LED_SEL3)
		BSF	STATUS,RP0	; Page 1
		IORWF	LED_PORT,f
		BCF	STATUS,RP0	; Page 0
; check LED8
		BTFSS	LED_StateL,2
		GOTO	LED_RefreshRet
; 
		BSF	RAM_LED_PORT,LED_SEL2
		BCF	RAM_LED_PORT,LED_SEL3
		MOVF	RAM_LED_PORT,w
		MOVWF	LED_PORT
		MOVLW	((1<<LED_SEL2)|(1<<LED_SEL3))^0xFF
		GOTO	ResetTRIS
;--------------------------------------------------------------------
LED_Refresh09:
; LED_Off
		MOVLW	(1<<LED_SEL0)|(1<<LED_SEL1)|(1<<LED_SEL2)|(1<<LED_SEL3)
		BSF	STATUS,RP0	; Page 1
		IORWF	LED_PORT,f
		BCF	STATUS,RP0	; Page 0
; check LED9
		BTFSS	LED_StateL,1
		GOTO	LED_RefreshRet
; 
		BSF	RAM_LED_PORT,LED_SEL3
		BCF	RAM_LED_PORT,LED_SEL1
		MOVF	RAM_LED_PORT,w
		MOVWF	LED_PORT
		MOVLW	((1<<LED_SEL1)|(1<<LED_SEL3))^0xFF
		GOTO	ResetTRIS
;--------------------------------------------------------------------
LED_Refresh10:
; LED_Off
		MOVLW	(1<<LED_SEL0)|(1<<LED_SEL1)|(1<<LED_SEL2)|(1<<LED_SEL3)
		BSF	STATUS,RP0	; Page 1
		IORWF	LED_PORT,f
		BCF	STATUS,RP0	; Page 0
; check LED10
		BTFSS	LED_StateL,0
		GOTO	LED_RefreshRet
; 
		BSF	RAM_LED_PORT,LED_SEL1
		BCF	RAM_LED_PORT,LED_SEL3
		MOVF	RAM_LED_PORT,w
		MOVWF	LED_PORT
		MOVLW	((1<<LED_SEL1)|(1<<LED_SEL3))^0xFF
		GOTO	ResetTRIS
;--------------------------------------------------------------------

