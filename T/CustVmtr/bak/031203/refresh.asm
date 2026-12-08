;--------------------------------------------------------------------
;LED_RefreshSample:
;			CALL	LED_Refresh
;			GOTO	LED_RefreshSample

;--------------------------------------------------------------------
; Used memory:
; RefreshCounter

;--------------------------------------------------------------------
_MaxRefreshValue	EQU	0x2	; 0,1,2
; initialize counter
			CLRF	RefreshCounter
;--------------------------------------------------------------------
LED_Refresh:
			INCF	RefreshCounter,w
			SUBLW	_MaxRefreshValue
			BTFSS	STATUS,C
			MOVLW	_MaxRefreshValue
			SUBLW	_MaxRefreshValue
			MOVWF	RefreshCounter

			ADDLW	LOW RefreshTable
			MOVWF	Offset
			MOVLW	HIGH RefreshTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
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
			MOVF	Digit0,w
			MOVWF	PORTB
			BCF	RAMportA,_NotSelect0
			GOTO	UpdatePortA
;--------------------------------------------------------------------
Refresh1:
			CALL	SelectNone
			MOVF	Digit1,w
			MOVWF	PORTB
			BCF	RAMportA,_NotSelect1
			GOTO	UpdatePortA
			RETURN
;--------------------------------------------------------------------
Refresh2:
			CALL	SelectNone
			MOVF	Digit2,w
			MOVWF	PORTB
			BCF	RAMportA,_NotSelect2
			GOTO	UpdatePortA
			RETURN

;--------------------------------------------------------------------
SelectNone:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportA,f
			GOTO	UpdatePortA
;--------------------------------------------------------------------
			