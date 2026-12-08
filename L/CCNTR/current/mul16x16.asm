;--------------------------------------------------------------------
; Multiply 16x16=32 (by Myke Predko)
; in: Multiplicand(2 bytes), Multiplier(2 bytes)
; out: Product(4 bytes)
; used memory: Mul_Temp(4 bytes),BitCount
Mul16x16:
		clrf	Product+0	;  "Product" will be the
		clrf	Product+1	;   Result of the Operation
		clrf	Product+2
		clrf	Product+3
		movf	Multiplicand,w	;  "Mul_Temp" is a 
		movwf	Mul_Temp	;   32 Bit Value to 
		movf	Multiplicand+1,w	;   allow the Multiplicand
		movwf	Mul_Temp+1	;   to be shifted a full 
		clrf	Mul_Temp+2	;   16 times without bits 
		clrf	Mul_Temp+3	;   being lost

		movlw	D'16'	;  Operating on 16 Bits
		movwf	BitCount
Mul16x16_Loop:                            ;  Loop Here for Each Bit
		rrf	Multiplier+1,f	;  Shift the Multiplier down
		rrf	Multiplier+0,f	;   by one
		btfss	STATUS,C	;  If the bit is set, add 
		goto	Mul16x16_Skip	;   the Multiplicand to the Product
		movf	Mul_Temp,W	;  Add the First (LS) Byte
		addwf	Product,f
		movf	Mul_Temp+1,w	;  Add the Second Byte
		btfsc	STATUS,C	;   Skip If Carry Set
		incfsz	Mul_Temp+1,w
		addwf	Product+1,f
		movf	Mul_Temp+2,w	;  Add the Third and Fourth Bytes
		btfsc	STATUS,C            
		incfsz	Mul_Temp+2,w
		addwf	Product+2,f
		movf	Mul_Temp+3,w       
		btfsc	STATUS,C             
		incfsz	Mul_Temp+3,w
		addwf	Product+3,f
Mul16x16_Skip:
;  Shift up Multiplicand and
		bcf	STATUS,C	;   Loop Around
		rlf	Mul_Temp+0,f
		rlf	Mul_Temp+1,f
		rlf	Mul_Temp+2,f
		rlf	Mul_Temp+3,f
		decfsz	BitCount,f
		goto 	Mul16x16_Loop
		RETURN
