;--------------------------------------------------------------------
;LED_RefreshSample:
;			CALL	LED_Refresh
;			GOTO	LED_RefreshSample

#define	_LED_FlashValueHigh	D'2000'	; word
#define	_LED_FlashValueLow	D'1000'	; word

;--------------------------------------------------------------------
; Used memory:
; RefreshCounter

;--------------------------------------------------------------------
_MaxRefreshValue	EQU	0x2	; 0,1,2
LED_RefreshInit:
; initialize counter
			CLRF	RefreshCounter
			CALL	SelectNone
			BSF	LED_Flags,_FlashFlag
			GOTO	SetLED_FlashCounter

;--------------------------------------------------------------------
IncLED_FlashCounter:
			DECF	LED_FlashCounterL,f
			INCF	LED_FlashCounterL,w
			BTFSS	STATUS,Z
			GOTO	IncLED_FlashCounterRet
			DECF	LED_FlashCounterH,f
			INCF	LED_FlashCounterH,w
			BTFSS	STATUS,Z
			GOTO	IncLED_FlashCounterRet
SetLED_FlashCounter:
			MOVLW	HIGH	_LED_FlashValueHigh
			BTFSS	LED_Flags,_FlashFlag
			MOVLW	HIGH	_LED_FlashValueLow
			MOVWF	LED_FlashCounterH

			MOVLW	LOW	_LED_FlashValueHigh
			BTFSS	LED_Flags,_FlashFlag
			MOVLW	LOW	_LED_FlashValueLow
			MOVWF	LED_FlashCounterL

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
			CALL	IncLED_FlashCounter

			INCF	RefreshCounter,f
			MOVF	RefreshCounter,w
			SUBLW	_MaxRefreshValue
			BTFSS	STATUS,C
			CLRF	RefreshCounter

			MOVF	RefreshCounter,w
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
			GOTO	Refresh0	; 0
			GOTO	Refresh1	; 1
			GOTO	Refresh2	; 2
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
			MOVF	LED_Digit0,w

			CALL	UpdateLatch

			BSF	RAMportB,_LED_SEL0
			BCF	RAMportB,_LED_SEL1
			BCF	RAMportB,_LED_SEL2
			MOVF	RAMportB,w
			MOVWF	PORTB

			RETURN
;--------------------------------------------------------------------
DelayedOff:
			GOTO	$+1
			GOTO	$+1
			GOTO	SelectNone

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
			MOVF	LED_Digit1,w
			CALL	UpdateLatch

			BCF	RAMportB,_LED_SEL0
			BSF	RAMportB,_LED_SEL1
			BCF	RAMportB,_LED_SEL2
			MOVF	RAMportB,w
			MOVWF	PORTB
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
			MOVF	LED_Digit2,w
			CALL	UpdateLatch

			BCF	RAMportB,_LED_SEL0
			BCF	RAMportB,_LED_SEL1
			BSF	RAMportB,_LED_SEL2
			MOVF	RAMportB,w
			MOVWF	PORTB

			RETURN

;--------------------------------------------------------------------
SelectNone:
			BCF	RAMportB,_LED_SEL0
			BCF	RAMportB,_LED_SEL1
			BCF	RAMportB,_LED_SEL2
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN

