; Date: 2009-10
;--------------------------------------------------------------------
; in: BCD_H, BCD_L (not in first page)
; out: BinH, BinL
; Note: Source argument is NOT checked
; used: bcd1, bcd2, bcd3
BCD2BIN:
; initialize result
		CLRF	BinH
		CLRF	BinL
; process HIGH byte
		MOVFF	BCD_H,WREG
		SWAPF	WREG,w
		ANDLW	0x0F
		CALL	ADD_Bin
		MOVFF	BCD_H,WREG
		ANDLW	0x0F
		CALL	ADD_Bin
; process LOW byte
		MOVFF	BCD_L,WREG
		SWAPF	WREG,w
		ANDLW	0x0F
		CALL	ADD_Bin
		MOVFF	BCD_L,WREG
		ANDLW	0x0F
		CALL	ADD_Bin
		RETURN
;--------------------------------------------------------------------
ADD_Bin:
		MOVWF	bcd1
; multiply binary by 10=2*(2*2+1)
		MOVF	BinH,w
		MOVWF	bcd2
		MOVF	BinL,w
		MOVWF	bcd3
; *2
		BCF	STATUS,C
		RLCF	BinL,f
		RLCF	BinH,f
; *2
		BCF	STATUS,C
		RLCF	BinL,f
		RLCF	BinH,f
; +nn
		BCF	STATUS,C
		MOVF	bcd2,w	; high
		ADDWF	BinH,f
		MOVF	bcd3,w	; low
		ADDWF	BinL,f
		BTFSC	STATUS,C
		INCF	BinH,f
; *2
		BCF	STATUS,C
		RLCF	BinL,f
		RLCF	BinH,f
; add current digit
		MOVF	bcd1,w
		ADDWF	BinL,f
		BTFSC	STATUS,C
		INCF	BinH,f
		RETURN
