#define	_LED_FlashValueHigh	D'2000'	; word
#define	_LED_FlashValueLow	D'1000'	; word

;--------------------------------------------------------------------
LED_Off:
				CLRF	LATD	; turn off register
				CLRF	TRISD
				RETURN

;--------------------------------------------------------------------
LED_RefreshInit:
; initialize counter
				MOVLW	_NumberOfRefreshStates-1
				MOVWF	RefreshCounter

				
				CLRF	LED_EnableFlashFlags
				CLRF	LED_FlashFlag
				CALL	SetLED_FlashCounter

				RETURN
;--------------------------------------------------------------------
LED_Refresh:
				CALL	IncLED_FlashCounter

	                        INCF    RefreshCounter,f
				MOVF	RefreshCounter,w
				SUBLW	_NumberOfRefreshStates-1
				BTFSS	STATUS,C
				CLRF	RefreshCounter
				

                                MOVF    RefreshCounter,w
                                SUBLW	_NumberOfRefreshStates-1                     ; W:=State-nn
                                BTFSS   STATUS,C
                                GOTO    LocalBranchError                ; C=0 if (-)
                                MOVF    RefreshCounter,w
                                MOVWF   OffsetL
                                CLRF    OffsetH
#if _NEXT_CMD==4
; multiply by 4
                                BCF     STATUS,C
                                RLCF    OffsetL,f
                                RLCF    OffsetH,f
                                RLCF    OffsetL,f
                                RLCF    OffsetH,f
#else
                ERROR
#endif
                                MOVLW   LOW RefreshTable            ;
                                ADDWF   OffsetL,f             ;
                                MOVLW   HIGH RefreshTable
                                ADDWFC  OffsetH,w
                                MOVWF   PCLATH
                                MOVF    OffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
RefreshTable:
                                GOTO    Refresh0
                                GOTO    Refresh1
                                GOTO    Refresh2
RefreshTableEnd		        EQU     $
_NumberOfRefreshStates		EQU	3;	        EQU     (RefreshTableEnd-RefreshTable)/_NEXT_CMD
LocalBranchError:               
; System error
                                MOVLW   _LED_RefreshBranchError       ; error code
                                GOTO    CriticalErrorHalt
;--------------------------------------------------------------------
Refresh0:
				CLRF	LATD
				CLRF	TRISD	; for OUT

			BCF	LATB,_PB_LED_SEL0
			BCF	LATB,_PB_LED_SEL1

			BTFSS	LED_EnableFlashFlags,0
			GOTO	Refresh0a
		CALL	CheckLED_FlashCounter
			CALL	GetSym_Space
			BTFSS	STATUS,Z
Refresh0a:
; 
			MOVF	LED_Digit0,w
			MOVWF	LATD

			RETURN

;--------------------------------------------------------------------
Refresh1:
				CLRF	LATD
				CLRF	TRISD	; for OUT

			BSF	LATB,_PB_LED_SEL0
			BCF	LATB,_PB_LED_SEL1

			BTFSS	LED_EnableFlashFlags,1
			GOTO	Refresh1a
		CALL	CheckLED_FlashCounter
			CALL	GetSym_Space
			BTFSS	STATUS,Z
Refresh1a:
; 
			MOVF	LED_Digit1,w
			MOVWF	LATD

			RETURN

;--------------------------------------------------------------------
Refresh2:
				CLRF	LATD
				CLRF	TRISD	; for OUT

			BCF	LATB,_PB_LED_SEL0
			BSF	LATB,_PB_LED_SEL1

			BTFSS	LED_EnableFlashFlags,2
			GOTO	Refresh2a
		CALL	CheckLED_FlashCounter
			CALL	GetSym_Space
			BTFSS	STATUS,Z
Refresh2a:
; 
			MOVF	LED_Digit2,w
			MOVWF	LATD

			RETURN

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
			BTFSS	LED_FlashFlag,0
			MOVLW	HIGH	_LED_FlashValueLow
			MOVWF	LED_FlashCounterH

			MOVLW	LOW	_LED_FlashValueHigh
			BTFSS	LED_FlashFlag,0
			MOVLW	LOW	_LED_FlashValueLow
			MOVWF	LED_FlashCounterL

			MOVLW	(1<<0)
			XORWF	LED_FlashFlag,f
IncLED_FlashCounterRet:
			RETURN

;--------------------------------------------------------------------
CheckLED_FlashCounter:
			BSF	STATUS,Z
			BTFSS	LED_FlashFlag,0
			BCF	STATUS,Z
			RETURN

