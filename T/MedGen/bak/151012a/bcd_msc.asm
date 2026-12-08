; BCD routines
; Modified: 2006-1126

;--------------------------------------------------------------------
;Routines:
;IncBCD
;DecBCD


;--------------------------------------------------------------------
IncBCD_Hours:
			CALL	IncBCD
			BTFSC	STATUS,Z
			RETLW	0x00			; if error
			MOVWF	temp
			MOVLW	0x24
			SUBWF	temp,w
			MOVLW	0x00
			BTFSC	STATUS,Z
			MOVWF	temp
			MOVF	temp,w
			BCF	STATUS,Z
			RETURN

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
IncBCD_Minutes:
IncBCD_Seconds:
			CALL	IncBCD
			BTFSC	STATUS,Z
			RETLW	0x00			; if error
			MOVWF	temp
			MOVLW	0x60
			SUBWF	temp,w
			MOVLW	0x00
			BTFSC	STATUS,Z
			MOVWF	temp
			MOVF	temp,w
			BCF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
DecBCD_Minutes:
DecBCD_Seconds:
			CALL	DecBCD
			BTFSC	STATUS,Z
			RETLW	0x00			; if error
			MOVWF	temp,0
			MOVLW	0x99
			SUBWF	temp,w,0
			MOVLW	0x59
			BTFSC	STATUS,Z
			MOVWF	temp,0
			MOVF	temp,w
			BCF	STATUS,Z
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
                                BTFSS   STATUS,C
                                GOTO    BCD_RangeError
; valid range (0..9)

                                MOVF    temp,w,0
                                ANDLW   0x0F
                                BTFSC   STATUS,Z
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
                                BTFSC   STATUS,Z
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
				BCF	STATUS,Z
                                RETURN
;--------------------------------------------------------------------
; increment W as BCD value
; Timing: 36 (including CALL)
IncBCD:
                                MOVWF   temp
; check range
; L
                                MOVLW   0x0F
                                ANDWF   temp,w
                                SUBLW   0x09
                                BTFSS   STATUS,C
                                GOTO    BCD_RangeError
; check H
                                SWAPF   temp,w
                                ANDLW   0x0F
                                SUBLW   0x09
                                BTFSS   STATUS,C
                                GOTO    BCD_RangeError
; valid range (0..9)
                                INCF    temp,f
                                MOVLW   0x0F
                                ANDWF   temp,w
                                SUBLW   0x0A
                                BTFSS   STATUS,Z
                                GOTO    IncBCD_01
; overflow
                                MOVLW   0xF0
                                ANDWF   temp,f
                                MOVLW   0x10
                                ADDWF   temp,f
; check
                                SWAPF   temp,w
                                ANDLW   0x0F
                                SUBLW   0x0A
                                BTFSS   STATUS,Z
                                GOTO    IncBCD_02
; overflow
                                MOVLW   0x0F
                                ANDWF   temp,f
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
                                MOVF    temp,w
				BCF	STATUS,Z
                                RETURN
;--------------------------------------------------------------------
BCD_RangeError:
				MOVLW	0x00
				BSF	STATUS,Z
				RETURN
;                                MOVLW   _BCD_RangeError
;                                GOTO    CriticalErrorHalt

