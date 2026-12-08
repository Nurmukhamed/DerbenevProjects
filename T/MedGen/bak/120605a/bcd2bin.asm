; Date: 2004-1030
;--------------------------------------------------------------------
; in: BCD_H, BCD_L
; out: BinH, BinL
; Note: Source argument is NOT checked
; used: bcd_temp1, bcd_temp2, bcd_temp3
BCD2BIN:
; initialize result
		CLRF	BinH,0
		CLRF	BinL,0
; process HIGH byte
		SWAPF	BCD_H,w,0
		ANDLW	0x0F
		CALL	ADD_Bin
		MOVF	BCD_H,w,0
		ANDLW	0x0F
		CALL	ADD_Bin
; process LOW byte
		SWAPF	BCD_L,w,0
		ANDLW	0x0F
		CALL	ADD_Bin
		MOVF	BCD_L,w,0
		ANDLW	0x0F
		CALL	ADD_Bin
		RETURN
;--------------------------------------------------------------------
ADD_Bin:
		MOVWF	bcd_temp1,0
; multiply binary by 10=2*(2*2+1)
		MOVF	BinH,w
		MOVWF	bcd_temp2,0
		MOVF	BinL,w,0
		MOVWF	bcd_temp3,0
; *2
		BCF	STATUS,C,1
		RLCF	BinL,f,0
		RLCF	BinH,f,0
; *2
		BCF	STATUS,C,1
		RLCF	BinL,f,0
		RLCF	BinH,f,0
; +nn
		BCF	STATUS,C,1
		MOVF	bcd_temp2,w	; high
		ADDWF	BinH,f,0
		MOVF	bcd_temp3,w	; low
		ADDWF	BinL,f,0
		BTFSC	STATUS,C,1
		INCF	BinH,f,0
; *2
		BCF	STATUS,C,1
		RLCF	BinL,f,0
		RLCF	BinH,f,0
; add current digit
		MOVF	bcd_temp1,w
		ADDWF	BinL,f,0
		BTFSC	STATUS,C,1
		INCF	BinH,f,0
		RETURN
