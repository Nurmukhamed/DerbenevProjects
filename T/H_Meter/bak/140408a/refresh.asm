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
_MaxRefreshValue	EQU	0x2	; 0,1,2,..8 (up to 8)
LED_RefreshInit:
; initialize counter
			CLRF	RefreshCounter
;			CALL	CalculateRefreshValue
			MOVLW	_MaxRefreshValue
			MOVWF	RefreshValue
			CALL	SelectNone
			BSF	LED_Flags,_FlashFlag
			GOTO	SetLED_FlashCounter

#if 0
;--------------------------------------------------------------------
#if _BrightnessLevelMax>7
ERROR	"Not supported value"
#endif
; in: BrigthnessLevel
CalculateRefreshValue:
; range check for BrightnessLevel
			MOVF	BrightnessLevel,w
			SUBLW	_BrightnessLevelMax
			MOVLW	_BrightnessLevelMax	; set to max if >max
			BTFSS	STATUS,C
			MOVWF	BrightnessLevel

			MOVF	BrightnessLevel,w
			ADDLW	LOW  BrightnessLevelTable
			MOVWF	RefreshOffset
			MOVLW	HIGH BrightnessLevelTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	RefreshOffset,w		
			MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
BrightnessLevelTable:
			RETLW	0x00
			RETLW	0x08	; 1
			RETLW	0x07	; 2
			RETLW	0x06	; 3
			RETLW	0x05	; 4
			RETLW	0x04	; 5
			RETLW	0x03	; 6
			RETLW	0x02	; 7
BrightnessLevelTableEnd:
			
			RETURN
#endif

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
;	MOVLW	(1<<_Pump)
;	XORWF	RAMportA,f
;	MOVF	RAMportA,w
			CALL	IncLED_FlashCounter

			INCF	RefreshCounter,w
			SUBWF	RefreshValue,w
			BTFSS	STATUS,C
			MOVF	RefreshValue,w
			SUBWF	RefreshValue,w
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
			GOTO	Refresh0	; 0
			GOTO	Refresh1	; 1
			GOTO	Refresh2	; 2
			GOTO	SelectNone	; 3
			GOTO	SelectNone	; 4
			GOTO	SelectNone	; 5
			GOTO	SelectNone	; 6
			GOTO	SelectNone	; 7
			GOTO	SelectNone	; 8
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
#if LED_COMMON_ANODE
			BCF	RAMportC,_NotSelect0
#else
			BSF	RAMportC,_NotSelect0
#endif
			MOVF	RAMportC,w
			MOVWF	PORTC

;			MOVF	BrightnessLevel,f
;			BTFSC	STATUS,Z
;			CALL	DelayedOff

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
			MOVF	Digit1,w
;			MOVWF	PORTB
			CALL	UpdateLatch
#if LED_COMMON_ANODE
			BCF	RAMportC,_NotSelect1
#else
			BSF	RAMportC,_NotSelect1
#endif
			MOVF	RAMportC,w
			MOVWF	PORTC

;			MOVF	BrightnessLevel,f
;			BTFSC	STATUS,Z
;			CALL	DelayedOff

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
#if LED_COMMON_ANODE
			BCF	RAMportC,_NotSelect2
#else
			BSF	RAMportC,_NotSelect2
#endif
			MOVF	RAMportC,w
			MOVWF	PORTC

;			MOVF	BrightnessLevel,f
;			BTFSC	STATUS,Z
;			CALL	DelayedOff

			RETURN

;--------------------------------------------------------------------
SelectNone:
#if LED_COMMON_ANODE
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)
			IORWF	RAMportC,f
#else
			MOVLW	((1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2))^0xFF
			ANDWF	RAMportC,f
#endif
			MOVF	RAMportC,w
			MOVWF	PORTC
			RETURN

