;--------------------------------------------------------------------
; Binary to BCD converter

; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (from High to Low)
; used RAM locations: bin1, bin2, bcd1, bcd2, bcd3, temp

BIN2BCD:
			movlw d'16'
			movwf temp,0
			clrf bcd1,0
			clrf bcd2,0
			clrf bcd3,0
			GOTO	BIN2BCD_Start

adjdec:
			movlw 0x33
			addwf bcd1,f,0
			addwf bcd2,f,0
			addwf bcd3,f,0

			movlw 0x03
			btfss bcd1,3,0
			subwf bcd1,f,0
			btfss bcd2,3,0
			subwf bcd2,f,0
			btfss bcd3,3,0
			subwf bcd3,f,0

			movlw 0x30
			btfss bcd1,7,0
			subwf bcd1,f,0
			btfss bcd2,7,0
			subwf bcd2,f,0
			btfss bcd3,7,0
			subwf bcd3,f,0

BIN2BCD_Start:
			rlcf BinL,f,0
			rlcf BinH,f,0
			rlcf bcd3,f,0
			rlcf bcd2,f,0
			rlcf bcd1,f,0
			decfsz temp,f,0
			goto adjdec

; we have BCD result in bcd1,bcd2,bcd3
			RETURN
#if 0
			MOVF	bcd1,f,0
			BTFSS	STATUS,Z,1
			GOTO	DisplayTT_03
			MOVF	bcd2,f,0
			BTFSS	STATUS,Z,1
			GOTO	DisplayTT_02
			GOTO	DisplayTT_01
DisplayTT_03:
			MOVF	bcd1,w,0
			CALL	DisplayHexValue
DisplayTT_02:
			MOVF	bcd2,w,0
			CALL	DisplayHexValue
DisplayTT_01:
			MOVF	bcd3,w,0
			GOTO	DisplayHexValue
#endif
