;--------------------------------------------------------------------
;LED_RefreshSample:
;			CALL	LED_Refresh
;			GOTO	LED_RefreshSample

;--------------------------------------------------------------------
; Used memory:
; RefreshCounter
LED_RefreshInit:
	                        CLRF    RefreshCounter
				RETURN

;--------------------------------------------------------------------
LED_Refresh:
;				CALL	IncLED_FlashCounter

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
                                GOTO    Refresh3
                                GOTO    Refresh4
RefreshTableEnd		        EQU     $
_NumberOfRefreshStates	        EQU     (RefreshTableEnd-RefreshTable)/_NEXT_CMD
LocalBranchError:               
; System error
                                MOVLW   _LED_RefreshBranchError       ; error code
                                GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
Refresh0:
				CLRF	TRISB	; for OUT

			BCF	LATC,_PC_MS_EN	; turn off LED screen

			MOVF	LED_Digit0,w
			MOVWF	LATB

			BSF	LATC,_PC_LE	; enable latch
			BCF	LATC,_PC_LE	;
; select desired segment
			BCF	LATC,_PC_SA0
			BCF	LATC,_PC_SA1
			BSF	LATC,_PC_SA2

			BSF	LATC,_PC_MS_EN	; turn on LED digit

			RETURN
;--------------------------------------------------------------------
Refresh1:
				CLRF	TRISB	; for OUT

			BCF	LATC,_PC_MS_EN	; turn off LED screen

			MOVF	LED_Digit1,w
			MOVWF	LATB

			BSF	LATC,_PC_LE	; enable latch
			BCF	LATC,_PC_LE	;
; select desired segment
			BSF	LATC,_PC_SA0
			BSF	LATC,_PC_SA1
			BCF	LATC,_PC_SA2

			BSF	LATC,_PC_MS_EN	; turn on LED digit

			RETURN
;--------------------------------------------------------------------
Refresh2:
				CLRF	TRISB	; for OUT

			BCF	LATC,_PC_MS_EN	; turn off LED screen

			MOVF	LED_Digit2,w
			MOVWF	LATB

			BSF	LATC,_PC_LE	; enable latch
			BCF	LATC,_PC_LE	;
; select desired segment
			BCF	LATC,_PC_SA0
			BSF	LATC,_PC_SA1
			BCF	LATC,_PC_SA2

			BSF	LATC,_PC_MS_EN	; turn on LED digit

			RETURN

;--------------------------------------------------------------------
Refresh3:
				CLRF	TRISB	; for OUT

			BCF	LATC,_PC_MS_EN	; turn off LED screen

			MOVF	LED_Digit3,w
			MOVWF	LATB

			BSF	LATC,_PC_LE	; enable latch
			BCF	LATC,_PC_LE	;
; select desired segment
			BSF	LATC,_PC_SA0
			BCF	LATC,_PC_SA1
			BCF	LATC,_PC_SA2

			BSF	LATC,_PC_MS_EN	; turn on LED digit

			RETURN

;--------------------------------------------------------------------
Refresh4:
				CLRF	TRISB	; for OUT

			BCF	LATC,_PC_MS_EN	; turn off LED screen

			MOVF	LED_Digit4,w
			MOVWF	LATB

			BSF	LATC,_PC_LE	; enable latch
			BCF	LATC,_PC_LE	;
; select desired segment
			BCF	LATC,_PC_SA0
			BCF	LATC,_PC_SA1
			BCF	LATC,_PC_SA2

			BSF	LATC,_PC_MS_EN	; turn on LED digit

			RETURN
