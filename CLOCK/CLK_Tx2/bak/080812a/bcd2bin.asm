; Date: 2005-1127
; Modified for PIC18 family

;--------------------------------------------------------------------
; in: BCD_H, BCD_L
; out: BinH, BinL
; Note: Source argument is NOT checked
; used: bcd_temp1, bcd_temp2, bcd_temp3
BCD2BIN:
; initialize result
                CLRF    BinH
                CLRF    BinL
; process HIGH byte
                SWAPF   BCD_H,w
                ANDLW   0x0F
                CALL    ADD_Bin
                MOVF    BCD_H,w
                ANDLW   0x0F
                CALL    ADD_Bin
; process LOW byte
                SWAPF   BCD_L,w
                ANDLW   0x0F
                CALL    ADD_Bin
                MOVF    BCD_L,w
                ANDLW   0x0F
                CALL    ADD_Bin
                RETURN
;--------------------------------------------------------------------
ADD_Bin:
                MOVWF   bcd_temp1
; multiply binary by 10=2*(2*2+1)
                MOVF    BinH,w
                MOVWF   bcd_temp2
                MOVF    BinL,w
                MOVWF   bcd_temp3
; *2
                BCF     STATUS,C
                RLCF    BinL,f
                RLCF    BinH,f
; *2
                BCF     STATUS,C
                RLCF    BinL,f
                RLCF    BinH,f
; +nn
                BCF     STATUS,C
                MOVF    bcd_temp2,w     ; high
                ADDWF   BinH,f
                MOVF    bcd_temp3,w     ; low
                ADDWF   BinL,f
                BTFSC   STATUS,C
                INCF    BinH,f
; *2
                BCF     STATUS,C
                RLCF    BinL,f
                RLCF    BinH,f
; add current digit
                MOVF    bcd_temp1,w
                ADDWF   BinL,f
                BTFSC   STATUS,C
                INCF    BinH,f
                RETURN
