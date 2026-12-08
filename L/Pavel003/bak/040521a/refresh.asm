#define		LED_PORT	PORTC
#define		RAM_LED_PORT	RAMportC
;--------------------------------------------------------------------
;LED_RefreshSample:
;			CALL	LED_Refresh
;			GOTO	LED_RefreshSample

;--------------------------------------------------------------------
; Used memory:
; RefreshCounter

;--------------------------------------------------------------------
_MaxRefreshValue	EQU	0x3	; 0,1,2,3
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
			GOTO	Refresh3
RefreshTableEnd:
;--------------------------------------------------------------------
Refresh0:
			CALL	SelectNone
			MOVF	Digit0,w
			MOVWF	LED_PORT
			GOTO	Select0
;--------------------------------------------------------------------
Refresh1:
			CALL	SelectNone
			MOVF	Digit1,w
			MOVWF	LED_PORT
			GOTO	Select1
;--------------------------------------------------------------------
Refresh2:
			CALL	SelectNone
			MOVF	Digit2,w
			MOVWF	LED_PORT
			GOTO	Select2
;--------------------------------------------------------------------
Refresh3:
			CALL	SelectNone
			MOVF	Digit3,w
			MOVWF	LED_PORT
			GOTO	Select3

;--------------------------------------------------------------------
SelectNone:
			CLRF	LED_PORT
; deselect all
			MOVLW	(1<<_NotCat0)|(1<<_NotCat1)|(1<<_NotCat2)|(1<<_NotCat3)
			IORWF	RAM_LED_PORT,f
			GOTO	UpdateLED_Port
;--------------------------------------------------------------------
Select0:
			MOVLW	(1<<_NotCat0)|(1<<_NotCat1)|(1<<_NotCat2)|(1<<_NotCat3)
			IORWF	RAM_LED_PORT,f
			BCF	RAM_LED_PORT,_NotCat0
			GOTO	UpdateLED_Port
;--------------------------------------------------------------------
Select1:
			MOVLW	(1<<_NotCat0)|(1<<_NotCat1)|(1<<_NotCat2)|(1<<_NotCat3)
			IORWF	RAM_LED_PORT,f
			BCF	RAM_LED_PORT,_NotCat1
			GOTO	UpdateLED_Port
;--------------------------------------------------------------------
Select2:
			MOVLW	(1<<_NotCat0)|(1<<_NotCat1)|(1<<_NotCat2)|(1<<_NotCat3)
			IORWF	RAM_LED_PORT,f
			BCF	RAM_LED_PORT,_NotCat2
			GOTO	UpdateLED_Port
;--------------------------------------------------------------------
Select3:
			MOVLW	(1<<_NotCat0)|(1<<_NotCat1)|(1<<_NotCat2)|(1<<_NotCat3)
			IORWF	RAM_LED_PORT,f
			BCF	RAM_LED_PORT,_NotCat3
			GOTO	UpdateLED_Port
;--------------------------------------------------------------------
UpdateLED_Port:
			MOVF	RAM_LED_PORT,w
			MOVWF	LED_PORT
			RETURN

