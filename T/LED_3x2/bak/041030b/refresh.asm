#define	LED_PORT	PORTC

;--------------------------------------------------------------------
;LED_RefreshSample:
;			CALL	LED_Refresh
;			GOTO	LED_RefreshSample

;--------------------------------------------------------------------
; Used memory:
; RefreshCounter

;--------------------------------------------------------------------
_MaxRefreshValue	EQU	0x5	; 0,1,2, 3,4,5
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
			MOVWF	RefreshOffset
			MOVLW	HIGH RefreshTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	RefreshOffset,w		
			MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
RefreshTable:
			GOTO	Refresh5
			GOTO	Refresh4
			GOTO	Refresh3
			GOTO	Refresh2
			GOTO	Refresh1
			GOTO	Refresh0
RefreshTableEnd:
;--------------------------------------------------------------------
SelectNone:
			BCF	RAMportB,_DC_Enable
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
EnableDC:
			BSF	RAMportB,_DC_Enable
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
Select0:
			MOVLW	((1<<_DC_Sel0)|(1<<_DC_Sel1)|(1<<_DC_Sel2))^0xFF
			ANDWF	RAMportB,f
;			MOVLW	(1<<_DC_Sel0)
;			IORWF	RAMportB,f
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
Select1:
			MOVLW	((1<<_DC_Sel0)|(1<<_DC_Sel1)|(1<<_DC_Sel2))^0xFF
			ANDWF	RAMportB,f
			MOVLW	(1<<_DC_Sel0)
			IORWF	RAMportB,f
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
Select2:
			MOVLW	((1<<_DC_Sel0)|(1<<_DC_Sel1)|(1<<_DC_Sel2))^0xFF
			ANDWF	RAMportB,f
			MOVLW	(1<<_DC_Sel1)
			IORWF	RAMportB,f
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
Select3:
			MOVLW	((1<<_DC_Sel0)|(1<<_DC_Sel1)|(1<<_DC_Sel2))^0xFF
			ANDWF	RAMportB,f
			MOVLW	(1<<_DC_Sel0)|(1<<_DC_Sel1)
			IORWF	RAMportB,f
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
Select4:
			MOVLW	((1<<_DC_Sel0)|(1<<_DC_Sel1)|(1<<_DC_Sel2))^0xFF
			ANDWF	RAMportB,f
			MOVLW	(1<<_DC_Sel2)
			IORWF	RAMportB,f
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
Select5:
			MOVLW	((1<<_DC_Sel0)|(1<<_DC_Sel1)|(1<<_DC_Sel2))^0xFF
			ANDWF	RAMportB,f
			MOVLW	(1<<_DC_Sel0)|(1<<_DC_Sel2)
			IORWF	RAMportB,f
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
Refresh0:
			CALL	SelectNone
			MOVF	LED_Digit0,w
		BTFSC	LED_Flags,_DisableSeg0
		CALL	GetSym_Space			;' '
			MOVWF	LED_PORT
			MOVF	RAMportB,w
			CALL	Select0
			GOTO	EnableDC
;--------------------------------------------------------------------
Refresh1:
			CALL	SelectNone
			MOVF	LED_Digit1,w
		BTFSC	LED_Flags,_DisableSeg1
		CALL	GetSym_Space			;' '
			MOVWF	LED_PORT
			MOVF	RAMportB,w
			CALL	Select1
			GOTO	EnableDC
;--------------------------------------------------------------------
Refresh2:
			CALL	SelectNone
			MOVF	LED_Digit2,w
		BTFSC	LED_Flags,_DisableSeg2
		CALL	GetSym_Space			;' '
			MOVWF	LED_PORT
			MOVF	RAMportB,w
			CALL	Select2
			GOTO	EnableDC
;--------------------------------------------------------------------
Refresh3:
			CALL	SelectNone
			MOVF	LED_Digit3,w
		BTFSC	LED_Flags,_DisableSeg3
		CALL	GetSym_Space			;' '
			MOVWF	LED_PORT
			MOVF	RAMportB,w
			CALL	Select3
			GOTO	EnableDC
;--------------------------------------------------------------------
Refresh4:
			CALL	SelectNone
			MOVF	LED_Digit4,w
		BTFSC	LED_Flags,_DisableSeg4
		CALL	GetSym_Space			;' '
			MOVWF	LED_PORT
			MOVF	RAMportB,w
			CALL	Select4
			GOTO	EnableDC
;--------------------------------------------------------------------
Refresh5:
			CALL	SelectNone
			MOVF	LED_Digit5,w
		BTFSC	LED_Flags,_DisableSeg5
		CALL	GetSym_Space			;' '
			MOVWF	LED_PORT
			MOVF	RAMportB,w
			CALL	Select5
			GOTO	EnableDC
;--------------------------------------------------------------------

