;--------------------------------------------------------------------
;LED_RefreshSample:
;			CALL	LED_Refresh
;			GOTO	LED_RefreshSample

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
LED_Refresh:
;	MOVLW	(1<<_Pump)
;	XORWF	RAMportA,f
;	MOVF	RAMportA,w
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
