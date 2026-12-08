;--------------------------------------------------------------------
; Divide [16]/[8]
; Result: C=1 if divided by zero or divider>source

#if 0
; used variables:
SourceH		EQU	BASERAM+0x00
SourceL		EQU	BASERAM+0x01
DividerL	EQU	BASERAM+0x02
ResultH		EQU	BASERAM+0x03
ResultL		EQU	BASERAM+0x04
RemainderL	EQU	BASERAM+0x05
LoopCounter	EQU	BASERAM+0x06
TempValue1	EQU	BASERAM+0x07
#endif

Div16by8:
		MOVLW	0x00
		ADDWF	SourceH,w
		BNZ	Div16by8_1
		ADDWF	SourceL,w
		SUBWF	DividerL,w
		BNC	Div16by8_1
Div16by8_Ret:
		RETURN			; if divider>source
Div16by8_1:
		MOVLW	0x00
		ADDWF	DividerL,w
		BCF	STATUS,C
		BZ	Div16by8_Ret
		MOVLW	D'8'
		MOVWF	LoopCounter
		BCF	STATUS,C
Div16by8_Loop1:
		RLCF	WREG,w
		INCF	LoopCounter,f
		BNC	Div16by8_Loop1

		RRCF	WREG,w
		MOVWF	DividerL
		DECF	LoopCounter,f
		MOVF	LoopCounter,w
		ADDLW	D'-8'
		MOVWF	TempValue1
Div16by8_Loop2:
		CLRF	WREG
		ADDWF	DividerH,W
		BN	Div16by8_2e
		BCF	STATUS,C
		RRCF	SourceL,f
		RRCF	SourceH,f
		DECF	LoopCounter,f
		BRA	Div16by8_Loop2
Div16by8_2e:
		CLRF	ResultH
		CLRF	ResultL

		MOVWF	temp
		MOVF	DividerL,w
		SUBWF	temp,w
		MOVWF	temp

		INCF	ResultL,f
		BTFSC	STATUS,Z
		INCF	ResultH,f

		BNC	Div16by8_3

		DECF	ResultL,f
		INCF	ResultL,w
		BTFSC	STATUS,Z
		DECF	ResultH,f

		MOVF	temp,w
		ADDWF	DividerL,w
Divide16by8_3:
		MOVWF	RemainderL

		MOVF	LoopCounter,f
		BZ	Divide16by8_Fin
Divide16by8_Loop:
		BCF	STATUS,C
		RLCF	ResultL,f
		RLCF	ResultH,f

		BCF	STATUS,C
		RLCF	RemainderL,f
		MOVF	ResultH,w
		BC	Divide16by8_4

		MOVF	DividerL,w
		SUBWF	ResultH,w
		BNC	Divide16by8_5

		ADDWF	ResultH,f
		BRA	Divide16by8_6
Divide16by8_4:
		MOVF	DividerL,w
		SUBWF	ResultH,w
Divide16by8_5:
		MOVWF	ResultH

		INCF	ResultL,f
		BTFSC	STATUS,Z
		INCF	ResultH,f
Divide16by8_6:
		DECFSZ	LoopCounter,f
		BRA	Divide16by8_Loop
Divide16by8_Fin:
		MOVF	TempValue1,w
		BZ	Divide16by8_Ret

		MOVLW	0x00
		ADDWF	SourceH,w
Divide16by8_Loop3:
		RRCF	WREG,f
		DECFSZ	TempValue1,f
		BRA	Divide16by8_Loop3
		MOVWF	RemainderL
		RETURN
