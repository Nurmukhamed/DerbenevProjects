; BCD routines
; Modified: 2006-1126

;--------------------------------------------------------------------
;Routines:
;IncBCD
;DecBCD


;--------------------------------------------------------------------
DecBCD_Hours:
			CALL	DecBCD
			BTFSC	STATUS,Z
			RETLW	0x00			; if error
			MOVWF	temp,0
			MOVLW	0x99
			SUBWF	temp,w,0
			MOVLW	0x23
			BTFSC	STATUS,Z
			MOVWF	temp,0
			MOVF	temp,w,0
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
DecBCD_Minutes:
			CALL	DecBCD
			BTFSC	STATUS,Z,1
			RETLW	0x00			; if error
			MOVWF	temp,0
			MOVLW	0x99
			SUBWF	temp,w,0
			MOVLW	0x59
			BTFSC	STATUS,Z,1
			MOVWF	temp,0
			MOVF	temp,w
			BCF	STATUS,Z,1
			RETURN

;--------------------------------------------------------------------
; Memory used:
;temp                   EQU     BASERAM+0x00
;--------------------------------------------------------------------
; decrement W as BCD value
; Timing: 31 (including CALL)
; out: zero flag is set if ERROR (_BCD_RangeError)
DecBCD:
                                MOVWF   temp,0
; check range
; L
                                MOVLW   0x0F
                                ANDWF   temp,w,0
                                SUBLW   0x09
                                BTFSS   STATUS,C
                                GOTO    BCD_RangeError
; check H
                                SWAPF   temp,w,0
                                ANDLW   0x0F
                                SUBLW   0x09
                                BTFSS   STATUS,C,1
                                GOTO    BCD_RangeError
; valid range (0..9)

                                MOVF    temp,w,0
                                ANDLW   0x0F
                                BTFSC   STATUS,Z,1
                                GOTO    DecBCD_High
                                MOVLW   0x01
                                SUBWF   temp,f,0
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    $+_NEXT_CMD_REL
                                NOP
                                GOTO    DecBCD_Ret
DecBCD_High:
                                MOVF    temp,w,0
                                ANDLW   0xF0
                                BTFSC   STATUS,Z,1
                                GOTO    DecBCD_00to99
                                MOVLW   0x07
                                SUBWF   temp,f,0
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    DecBCD_Ret
DecBCD_00to99:
                                MOVLW   0x99
                                MOVWF   temp,0
                                NOP
                                GOTO    DecBCD_Ret
DecBCD_Ret:
                                MOVF    temp,w,0
				BCF	STATUS,Z,1
                                RETURN
;--------------------------------------------------------------------
; increment W as BCD value
; Timing: 36 (including CALL)
IncBCD:
                                MOVWF   temp,0
; check range
; L
                                MOVLW   0x0F
                                ANDWF   temp,w,0
                                SUBLW   0x09
                                BTFSS   STATUS,C,1
                                GOTO    BCD_RangeError
; check H
                                SWAPF   temp,w,0
                                ANDLW   0x0F
                                SUBLW   0x09
                                BTFSS   STATUS,C,1
                                GOTO    BCD_RangeError
; valid range (0..9)
                                INCF    temp,f,0
                                MOVLW   0x0F
                                ANDWF   temp,w,0
                                SUBLW   0x0A
                                BTFSS   STATUS,Z,1
                                GOTO    IncBCD_01
; overflow
                                MOVLW   0xF0
                                ANDWF   temp,f,0
                                MOVLW   0x10
                                ADDWF   temp,f,0
; check
                                SWAPF   temp,w,0
                                ANDLW   0x0F
                                SUBLW   0x0A
                                BTFSS   STATUS,Z,1
                                GOTO    IncBCD_02
; overflow
                                MOVLW   0x0F
                                ANDWF   temp,f,0
                                GOTO    IncBCD_03
IncBCD_01:
                                NOP
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    IncBCD_Ret
IncBCD_02:
                                NOP
                                GOTO    $+_NEXT_CMD_REL
IncBCD_03:
                                NOP
IncBCD_Ret:
                                MOVF    temp,w,0
				BCF	STATUS,Z
                                RETURN
;--------------------------------------------------------------------
BCD_RangeError:
				MOVLW	0x00
				BSF	STATUS,Z
				RETURN
;                                MOVLW   _BCD_RangeError
;                                GOTO    CriticalErrorHalt

