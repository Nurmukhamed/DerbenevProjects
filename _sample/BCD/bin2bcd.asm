;--------------------------------------------------------------------
; Binary to BCD converter
; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (MSB to LSB)
; used RAM locations: bin1, bin2, bcd1, bcd2, bcd3, temp
Bin2BCD:
			movlw .16 
			movwf temp
			clrf bcd1
			clrf bcd2
			clrf bcd3
			BRA	BIN2BCD_Start
adjdec:
			movlw 0x33
			addwf bcd1,f
			addwf bcd2,f
			addwf bcd3,f

			movlw 0x03
			btfss bcd1,3
			subwf bcd1,f
			btfss bcd2,3
			subwf bcd2,f
			btfss bcd3,3
			subwf bcd3,f

			movlw 0x30
			btfss bcd1,7
			subwf bcd1,f
			btfss bcd2,7
			subwf bcd2,f
			btfss bcd3,7
			subwf bcd3,f

BIN2BCD_Start:
			rlcf BinL,f
			rlcf BinH,f
			rlcf bcd3,f
			rlcf bcd2,f
			rlcf bcd1,f
			decfsz temp,f
			BRA	adjdec

; we have BCD result in bcd1,bcd2,bcd3 (MSB to LSB)
			RETURN

