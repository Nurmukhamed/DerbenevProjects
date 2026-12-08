#ERROR :NOT WORKING!
;--------------------------------------------------------------------
; Divide [16]/[8]
; Result: C=1 if divided by zero or divider>source
; 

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
		CLRF	ResultH
		CLRF	ResultL
		CLRF	RemainderL

		MOVF	SourceH,w
		BNZ	Div16by8_1

		MOVF	DividerL,w
		SUBWF	SourceL,w
		BC	Div16by8_1
Div16by8_Ret:
		RETURN		; if divider>source
Div16by8_1:
		MOVLW	0x00
		MOVF	DividerL,w
		BSF	STATUS,C
		BZ	Div16by8_Ret
		MOVLW	D'8'
		MOVWF	LoopCounter
		BCF	STATUS,C
Div16by8_Loop1:
		INCF	LoopCounter,f
		RLCF	DividerL,f
		BNC	Div16by8_Loop1

		RRCF	DividerL,f

		DECF	LoopCounter,f
		MOVF	LoopCounter,w
		ADDLW	-D'8'
		MOVWF	TempValue1
Div16by8_Loop2:
		MOVF	SourceH,W
		BN	Div16by8_2

		BCF	STATUS,C
		RLCF	SourceL,f
		RLCF	SourceH,f

		DECF	LoopCounter,f
		BRA	Div16by8_Loop2
Div16by8_2:
		CLRF	ResultH
		CLRF	ResultL

		INCF	ResultL,f
		BTFSC	STATUS,Z
		INCF	ResultH,f

		MOVF	DividerL,w
		SUBWF	SourceH,w

		BNC	Div16by8_3

		DECF	ResultL,f
		INCF	ResultL,w
		BTFSC	STATUS,Z
		DECF	ResultH,f

		MOVF	SourceH,w
Div16by8_3:
		MOVWF	RemainderL

		MOVF	LoopCounter,f
		BZ	Div16by8_Fin
Div16by8_Loop:
		BCF	STATUS,C
		RLCF	ResultL,f
		RLCF	ResultH,f

		BCF	STATUS,C
		RLCF	RemainderL,f

		BC	Div16by8_4

		MOVF	DividerL,w
		SUBWF	RemainderL,w
		BNC	Div16by8_5

		MOVF	DividerL,w
		MOVWF	RemainderL
		BRA	Div16by8_6
Div16by8_4:
		MOVF	RemainderL,w
		SUBWF	DividerL,w
Div16by8_5:
		MOVWF	RemainderL

		INCF	ResultL,f
		BTFSC	STATUS,Z
		INCF	ResultH,f
Div16by8_6:
		DECFSZ	LoopCounter,f
		BRA	Div16by8_Loop
Div16by8_Fin:
		MOVF	TempValue1,w
		BZ	Div16by8_Ret
		MOVWF	temp

		MOVWF	DividerL
		MOVF	SourceH,w
		BCF	STATUS,C
Div16by8_Loop3:
		RRCF	WREG,f
		DECFSZ	temp,f
		BRA	Div16by8_Loop3
		MOVWF	RemainderL
		RETURN
