;**********************************************************************************************
;**********************************************************************************************
; 16/8 Bit Unsigned Fixed Point Divide 16/8 -> 16.08
; Input: 16 bit unsigned fixed point dividend in AARG+B0, AARG+B1
; 16 bit unsigned fixed point divisor in BARG+B0, BARG+B1
; Use: CALL FXD1608U
; Output: 16 bit unsigned fixed point quotient in AARG+B0, AARG+B1
; 16 bit unsigned fixed point remainder in REM+B0
; Result: AARG, REM <- AARG / BARG
; Max Timing: 1+291+2 = 294 clks
; Min Timing: 1+227+2 = 230 clks

; Accu:word
; Remainder:word
; Dividend:word
; Divisor:word

FXD1608U:
	CLRF Remainder+0
;UDIV1608L:
; Max Timing: 2+7*12+11+3+7*24+23 = 291 clks
; Min Timing: 2+7*11+10+3+7*17+16 = 227 clks
; PM: 39 DM: 7
	MOVLW 	8
	MOVWF 	LOOPCOUNT
	BCF	STATUS,C	; added
LOOPU1608A 
	RLCF 	Dividend+0,W
	RLCF 	Remainder+0,f
	MOVF 	Divisor+0,W
	SUBWF	Remainder+0,f
	BTFSC 	STATUS,C
	GOTO 	UOK68A
	ADDWF	Remainder+0,f
	BCF 	STATUS,C
UOK68A 
	RLCF 	Dividend+0,f
	DECFSZ 	LOOPCOUNT,f
	GOTO 	LOOPU1608A

	BCF	STATUS,C	; added
	CLRF 	Temp
	MOVLW 	8
	MOVWF 	LOOPCOUNT
LOOPU1608B 
	RLCF 	Dividend+1,W
	RLCF 	Remainder+0,f
	RLCF 	Temp,f
	MOVF 	Divisor+0,W
	SUBWF 	Remainder+0,f
	CLRF 	Remainder+1
	CLRF	WREG
	BTFSS 	STATUS,C
	INCFSZ	Remainder+1,W
	SUBWF	Temp,f
	BTFSC	STATUS,C
	GOTO 	UOK68B

	MOVF	Divisor+0,W
	ADDWF	Remainder+0,f
	CLRF	Remainder+1
	CLRF	WREG
	BTFSC 	STATUS,C
	INCFSZ	Remainder+1,W
	ADDWF 	Temp,f
	BCF 	STATUS,C
UOK68B 
	RLCF 	Dividend+1,f
	DECFSZ	LOOPCOUNT,f
	GOTO	LOOPU1608B

	RETLW	0x00