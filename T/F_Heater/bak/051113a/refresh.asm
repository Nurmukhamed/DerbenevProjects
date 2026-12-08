#define LED_PORT        PORTC

;--------------------------------------------------------------------
;LED_RefreshSample:
;                       CALL    LED_Refresh
;                       GOTO    LED_RefreshSample

;--------------------------------------------------------------------
; Used memory:
; RefreshCounter

;--------------------------------------------------------------------
_MaxRefreshValue        EQU     0x2     ; 0,1,2
; initialize counter
                        CLRF    RefreshCounter
;--------------------------------------------------------------------
LED_Refresh:
                        INCF    RefreshCounter,w
                        SUBLW   _MaxRefreshValue
                        BTFSS   STATUS,C
                        MOVLW   _MaxRefreshValue
                        SUBLW   _MaxRefreshValue
                        MOVWF   RefreshCounter

                        ADDLW   LOW RefreshTable
                        MOVWF   RefreshOffset
                        MOVLW   HIGH RefreshTable
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    RefreshOffset,w         
                        MOVWF   PCL                     ; load computed offset in PCL
;--------------------------------------------------------------------
RefreshTable:
                        GOTO    Refresh2
                        GOTO    Refresh1
                        GOTO    Refresh0
RefreshTableEnd:
;--------------------------------------------------------------------
SelectNone:
                        BSF     RAMportB,_NOT_SEL_A0
                        BSF     RAMportB,_NOT_SEL_A1
                        BSF     RAMportB,_NOT_SEL_A2
                        MOVF    RAMportB,w
                        MOVWF   PORTB
                        RETURN
;--------------------------------------------------------------------
Select0:
                        BCF     RAMportB,_NOT_SEL_A0
                        BSF     RAMportB,_NOT_SEL_A1
                        BSF     RAMportB,_NOT_SEL_A2
                        MOVF    RAMportB,w
                        MOVWF   PORTB
                        RETURN
;--------------------------------------------------------------------
Select1:
                        BSF     RAMportB,_NOT_SEL_A0
                        BCF     RAMportB,_NOT_SEL_A1
                        BSF     RAMportB,_NOT_SEL_A2
                        MOVF    RAMportB,w
                        MOVWF   PORTB
                        RETURN
;--------------------------------------------------------------------
Select2:
                        BSF     RAMportB,_NOT_SEL_A0
                        BSF     RAMportB,_NOT_SEL_A1
                        BCF     RAMportB,_NOT_SEL_A2
                        MOVF    RAMportB,w
                        MOVWF   PORTB
                        RETURN
;--------------------------------------------------------------------
Refresh0:
                        CALL    SelectNone
                        MOVF    LED_Digit0,w
                BTFSC   LED_Flags,_DisableSeg0
                CALL    GetSym_Space                    ;' '
                        MOVWF   LED_PORT
                        MOVF    RAMportB,w
                        CALL    Select0
                        RETURN
;--------------------------------------------------------------------
Refresh1:
                        CALL    SelectNone
                        MOVF    LED_Digit1,w
                BTFSC   LED_Flags,_DisableSeg1
                CALL    GetSym_Space                    ;' '
                        MOVWF   LED_PORT
                        MOVF    RAMportB,w
                        CALL    Select1
                        RETURN
;--------------------------------------------------------------------
Refresh2:
                        CALL    SelectNone
                        MOVF    LED_Digit2,w
                BTFSC   LED_Flags,_DisableSeg2
                CALL    GetSym_Space                    ;' '
                        MOVWF   LED_PORT
                        MOVF    RAMportB,w
                        CALL    Select2
                        RETURN
