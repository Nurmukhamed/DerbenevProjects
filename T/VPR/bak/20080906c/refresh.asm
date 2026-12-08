;--------------------------------------------------------------------
;LED_RefreshSample:
;			CALL	LED_Refresh
;			GOTO	LED_RefreshSample
#define	LED_FlashValue	D'1000'	; word

;--------------------------------------------------------------------
; Used memory:
; RefreshCounter

;--------------------------------------------------------------------
_MaxRefreshValue	EQU	0x2	; 0,1,2
LED_RefreshInit:
; initialize counter
			CLRF	RefreshCounter
			CALL	SelectNone
			RETURN

;--------------------------------------------------------------------
IncLED_FlashCounter:
			INCF	LED_FlashCounterL,f
			BTFSC	STATUS,Z
			INCF	LED_FlashCounterH,f

			MOVF	LED_FlashCounterH,w
			SUBLW	HIGH	LED_FlashValue
			BTFSS	STATUS,Z
			GOTO	IncLED_FlashCounter01
			MOVF	LED_FlashCounterL,w
			SUBLW	LOW	LED_FlashValue
IncLED_FlashCounter01:
			BTFSC	STATUS,C
			GOTO	IncLED_FlashCounterRet
			CLRF	LED_FlashCounterL
			CLRF	LED_FlashCounterH
			MOVLW	(1<<_FlashFlag)
			XORWF	LED_Flags,f
IncLED_FlashCounterRet:
			RETURN

;--------------------------------------------------------------------
CheckLED_FlashCounter:
			BSF	STATUS,Z
			BTFSS	LED_Flags,_FlashFlag
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
LED_Refresh:
;	MOVLW	(1<<_Pump)
;	XORWF	RAMportA,f
;	MOVF	RAMportA,w
			CALL	IncLED_FlashCounter

			INCF	RefreshCounter,w
			SUBLW	_MaxRefreshValue
			BTFSS	STATUS,C
			MOVLW	_MaxRefreshValue
			SUBLW	_MaxRefreshValue
			MOVWF	RefreshCounter

			ADDLW	LOW RefreshTable
			MOVWF	RefreshOffset
			MOVLW	HIGH RefreshTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	RefreshOffset,w		
			MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
RefreshTable:
; deselect all
			GOTO	Refresh0
			GOTO	Refresh1
			GOTO	Refresh2
RefreshTableEnd:
;--------------------------------------------------------------------
Refresh0:
			CALL	SelectNone
;	CALL	HW_CheckButtons01
			BTFSS	LED_Flags,_FlashDigit0
			GOTO	Refresh0a
		CALL	CheckLED_FlashCounter
			CALL	GetSym_Space
			BTFSS	STATUS,Z
Refresh0a:
			MOVF	Digit0,w

;			MOVWF	PORTB
			CALL	UpdateLatch
			BCF	RAMportC,_NotSelect0
			MOVF	RAMportC,w
			MOVWF	PORTC
			RETURN
;--------------------------------------------------------------------
Refresh1:
			CALL	SelectNone
;	CALL	HW_CheckButtons01
			BTFSS	LED_Flags,_FlashDigit1
			GOTO	Refresh1a
		CALL	CheckLED_FlashCounter
			CALL	GetSym_Space
			BTFSS	STATUS,Z
Refresh1a:
			MOVF	Digit1,w
;			MOVWF	PORTB
			CALL	UpdateLatch
			BCF	RAMportC,_NotSelect1
			MOVF	RAMportC,w
			MOVWF	PORTC
			RETURN
;--------------------------------------------------------------------
Refresh2:
			CALL	SelectNone
;	CALL	HW_CheckButtons01
			BTFSS	LED_Flags,_FlashDigit2
			GOTO	Refresh2a
		CALL	CheckLED_FlashCounter
			CALL	GetSym_Space
			BTFSS	STATUS,Z
Refresh2a:
			MOVF	Digit2,w
;			MOVWF	PORTB
			CALL	UpdateLatch
			BCF	RAMportC,_NotSelect2
			MOVF	RAMportC,w
			MOVWF	PORTC
			RETURN

;--------------------------------------------------------------------
SelectNone:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)
			IORWF	RAMportC,f
			MOVF	RAMportC,w
			MOVWF	PORTC
			RETURN
;--------------------------------------------------------------------
#if 0
HW_CheckButtons01:
;	CLRF	ButtonState
;	retlw 0x00
			MOVLW	0xFF
			MOVWF	PORTB
; reprogram port to input
		BSF	STATUS,RP0
		MOVLW	(1<<_Button0)|(1<<_Button1)
		IORWF	PORTA,f
		BCF	STATUS,RP0
; check buttons
			MOVF	BUTTON_PORT,w
			ANDLW	(1<<_Button0)|(1<<_Button1)
			XORLW	(1<<_Button0)|(1<<_Button1)
		MOVWF	ButtonState
; reprogram port to output
		MOVF	RAMportA,w
		MOVWF	PORTA

		BSF	STATUS,RP0
		MOVLW	((1<<_Button0)|(1<<_Button1))^0xFF
		ANDWF	PORTA,f
		BCF	STATUS,RP0
			RETURN
#endif
