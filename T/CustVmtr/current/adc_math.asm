;--------------------------------------------------------------------
; Used RAM here:

#if 0
ADC_DataS		EQU	BASERAM+0x00	; word (2 bytes)
ResultS			EQU	BASERAM+0x02	; word (2 bytes)
ADC_DataL		EQU	BASERAM+0x04	; long (4 bytes)
TempArg0		EQU	BASERAM+0x06	; word (2 bytes)
TempArg1		EQU	BASERAM+0x08	; word (2 bytes)
TempResult0		EQU	BASERAM+0x0C	; word (2 bytes)
TempByte0		EQU	BASERAM+0x10	;
TempByte1		EQU	BASERAM+0x11	;
TempByte2		EQU	BASERAM+0x12	;
TempByte3		EQU	BASERAM+0x13	;
TempByte4		EQU	BASERAM+0x14	;
ResultL			EQU	BASERAM+0x15	; long (4 bytes)
TempResult1		EQU	BASERAM+0x19	; word
ResultD			EQU	BASERAM+0x1D
#endif
;--------------------------------------------------------------------
; in: MaxVoltageH, MaxVoltageL
; in: ADC_DataS+0(LSB), ADC_DataS+1(MSB)
; out: ResultS.ResultD - nn.dd (decimal)
; out: ResultS+0(LSB),ResultS+1(MSB) - voltage (integer)
CalculateVoltage:
L0x02A1:
; 522 = 0x020A
		MOVF	MaxVoltageL,w
		movwf  TempArg0+0
		MOVF	MaxVoltageH,w
		movwf  TempArg0+1
		movf   ADC_DataS+1,W
		movwf  TempArg1+1
		movf   ADC_DataS+0,W
		movwf  TempArg1+0
		call   L0x028C		; multiply by _MaxVal
		movf   TempResult0+0,W
		movwf  TempArg1+0
		movf   TempResult0+1,W
		movwf  TempArg1+1
		movlw  0x00		; 0x03FF+1=1024 - for 10-bit ADC
		movwf  TempArg0+0
		movlw  0x04		; 
		movwf  TempArg0+1
		call   L0x0317		; divide by 1024
		movf   TempResult0+0,W
		movwf  ResultS+0
		movf   TempResult0+1,W
		movwf  ResultS+1
; got integer result

		goto   L0x0315
;--------------------------------------------------------------------
L0x0305:
; got results here
#if 0
		movf   ResultL+0,W
		movwf  ResultL+0
		movf   ResultL+1,W
		movwf  ResultL+1
		movf   ResultL+2,W
		movwf  ResultL+2
		movf   ResultL+3,W
		movwf  ResultL+3
		movf   ResultS+0,W
		movwf  ResultS+0
		movf   ResultS+1,W
		movwf  ResultS+1
		movf   ResultD+0,W
		movwf  ResultD+0
		movf   ResultD+1,W
		movwf  ResultD+1
#endif
        RETURN
L0x0315:
; finished here
		goto   L0x0305
;--------------------------------------------------------------------
L0x028C:
		clrf   TempResult0+0
		clrf   TempResult0+1
L0x028E:
		bcf    STATUS,C
		rrf    TempArg0+1,f
		rrf    TempArg0+0,f
		btfss  STATUS,C
		goto   L0x0299
		movf   TempArg1+0,W
		addwf  TempResult0+0,f
		movf   TempArg1+1,W
		btfsc  STATUS,C
		incf   TempArg1+1,W
		addwf  TempResult0+1,f
L0x0299:
		bcf    STATUS,C
		rlf    TempArg1+0,f
		rlf    TempArg1+1,f
		movf   TempArg0+0,W
		iorwf  TempArg0+1,W
		btfss  STATUS,Z
		goto   L0x028E
		retlw  0x00
;--------------------------------------------------------------------
L0x0317:
		clrf   TempResult1+0
		clrf   TempResult0+0
		clrf   TempResult0+1
		movf   TempArg0+0,W
		iorwf  TempArg0+1,W
		btfsc  STATUS,Z
		retlw  0x00
		movlw  0x1F	; D'31'
		iorwf  TempResult1+0,f
		bcf    STATUS,C
L0x0321:
	 	incf   TempResult1+0,f
		rlf    TempArg0+0,f
		rlf    TempArg0+1,f
		btfss  STATUS,C
		goto   L0x0321
L0x0326:
		rrf    TempArg0+1,f
		rrf    TempArg0+0,f
		movf   TempArg0+1,W
		subwf  TempArg1+1,W
		btfss  STATUS,Z
		goto   L0x032E
		movf   TempArg0+0,W
		subwf  TempArg1+0,W
L0x032E:
		btfss  STATUS,C
		goto   L0x0336
		movf   TempArg0+0,W
		subwf  TempArg1+0,f
		movf   TempArg0+1,W
		btfss  STATUS,C
		incf   TempArg0+1,W
		subwf  TempArg1+1,f
L0x0336:
		rlf    TempResult0+0,f
		rlf    TempResult0+1,f
		decfsz TempResult1+0,f
		btfsc  TempResult1+0,0x5
		goto   L0x0326
		btfss  TempResult1+0,0x7
		goto   L0x0342
		comf   TempResult0+0,f
		incf   TempResult0+0,f
		btfsc  STATUS,Z
		decf   TempResult0+1,f
		comf   TempResult0+1,f
L0x0342:
		movf   TempResult0+0,W
		movwf  TempArg0+0
		movf   TempResult0+1,W
		movwf  TempArg0+1
		btfss  TempResult1+0,0x6
		retlw  0x00
		comf   TempArg1+0,f
		incf   TempArg1+0,f
		btfsc  STATUS,Z
		decf   TempArg1+1,f
		comf   TempArg1+1,f
		retlw  0x00
L0x034E:
		clrf   FSR
		clrf   TempByte4
		clrf   TempByte0
		clrf   TempByte1
		clrf   TempByte2
		clrf   TempByte3
		movf   TempResult0+0,W
		iorwf  TempResult0+1,W
		iorwf  TempResult1+0,W
		iorwf  TempResult1+1,W
		btfsc  STATUS,Z
		retlw  0x00
		movlw  0xC0
		andwf  TempByte4,f
		goto   L0x0363
L0x035D:
		bcf    STATUS,C
		rlf    TempResult0+0,f
		rlf    TempResult0+1,f
		rlf    TempResult1+0,f
		rlf    TempResult1+1,f
		incf   TempByte4,f
L0x0363:
		btfss  TempResult1+1,0x7
		goto   L0x035D
		incf   TempByte4,f
L0x0366:
		bcf    STATUS,C
		rlf    TempByte0,f
		rlf    TempByte1,f
		rlf    TempByte2,f
		rlf    TempByte3,f
		movf   TempResult1+1,W
		subwf  TempArg0+1,W
		btfss  STATUS,Z
		goto   L0x0379
		movf   TempResult1+0,W
		subwf  TempArg0+0,W
		btfss  STATUS,Z
		goto   L0x0379
		movf   TempResult0+1,W
		subwf  TempArg1+1,W
		btfss  STATUS,Z
		goto   L0x0379
		movf   TempResult0+0,W
		subwf  TempArg1+0,W
L0x0379:
		btfss  STATUS,C
		goto   L0x038A
		bsf    TempByte0,0x0
		movf   TempResult0+0,W
		subwf  TempArg1+0,f
		movf   TempResult0+1,W
		btfss  STATUS,C
		incfsz TempResult0+1,W
		subwf  TempArg1+1,f
		movf   TempResult1+0,W
		btfss  STATUS,C
		incfsz TempResult1+0,W
		subwf  TempArg0+0,f
		movf   TempResult1+1,W
		btfss  STATUS,C
		incfsz TempResult1+1,W
		subwf  TempArg0+1,f
L0x038A:
		bcf    STATUS,C
		rrf    TempResult1+1,f
		rrf    TempResult1+0,f
		rrf    TempResult0+1,f
		rrf    TempResult0+0,f
		decf   TempByte4,f
		movf   TempByte4,W
		andlw  0x3F
		btfss  STATUS,Z
		goto   L0x0366
		btfss  TempByte4,0x6
		goto   L0x03A3
		bcf    STATUS,C
		movlw  0xFF
		addwf  TempArg1+0,f
		comf   TempArg1+0,f
		btfss  STATUS,C
		addwf  TempArg1+1,f
		comf   TempArg1+1,f
		btfss  STATUS,C
		addwf  TempArg0+0,f
		comf   TempArg0+0,f
		btfss  STATUS,C
		addwf  TempArg0+1,f
		comf   TempArg0+1,f
L0x03A3:
		movf   TempArg1+0,W
		movwf  TempResult0+0
		movf   TempArg1+1,W
		movwf  TempResult0+1
		movf   TempArg0+0,W
		movwf  TempResult1+0
		movf   TempArg0+1,W
		movwf  TempResult1+1
		movf   TempByte0,W
		movwf  TempArg1+0
		movf   TempByte1,W
		movwf  TempArg1+1
		movf   TempByte2,W
		movwf  TempArg0+0
		movf   TempByte3,W
		movwf  TempArg0+1
		btfss  TempByte4,0x7
		goto   L0x03F1
		bcf    STATUS,C
		movlw  0xFF
		addwf  TempArg1+0,f
		comf   TempArg1+0,f
		btfss  STATUS,C
		addwf  TempArg1+1,f
		comf   TempArg1+1,f
		btfss  STATUS,C
		addwf  TempArg0+0,f
		comf   TempArg0+0,f
		btfss  STATUS,C
		addwf  TempArg0+1,f
		comf   TempArg0+1,f
		goto   L0x03F1
L0x03C3:
		clrf   FSR
		movf   TempArg1+0,W
		movwf  TempByte0
		movf   TempArg1+1,W
		movwf  TempByte1
		movf   TempArg0+0,W
		movwf  TempByte2
		movf   TempArg0+1,W
		movwf  TempByte3
		clrf   TempArg0+0
		clrf   TempArg0+1
		clrf   TempArg1+0
		clrf   TempArg1+1
L0x03D0:
		bcf    STATUS,C
		rrf    TempByte3,f
		rrf    TempByte2,f
		rrf    TempByte1,f
		rrf    TempByte0,f
		btfss  STATUS,C
		goto   L0x03E5
		movf   TempResult0+0,W
		addwf  TempArg1+0,f
		movf   TempResult0+1,W
		btfsc  STATUS,C
		incfsz TempResult0+1,W
		addwf  TempArg1+1,f
		movf   TempResult1+0,W
		btfsc  STATUS,C
		incfsz TempResult1+0,W
		addwf  TempArg0+0,f
		movf   TempResult1+1,W
		btfsc  STATUS,C
		incfsz TempResult1+1,W
		addwf  TempArg0+1,f
L0x03E5:
		movf   TempByte0,W
		iorwf  TempByte1,W
		iorwf  TempByte2,W
		iorwf  TempByte3,W
		btfsc  STATUS,Z
		goto   L0x03F1
		bcf    STATUS,C
		rlf    TempResult0+0,f
		rlf    TempResult0+1,f
		rlf    TempResult1+0,f
		rlf    TempResult1+1,f
		goto   L0x03D0
L0x03F1:
		movf   FSR,f
		btfsc  STATUS,Z
		retlw  0x00
		movf   TempArg0+1,W
		movwf  INDF
		decf   FSR,f
		movf   TempArg0+0,W
		movwf  INDF
		decf   FSR,f
		movf   TempArg1+1,W
		movwf  INDF
		decf   FSR,f
		movf   TempArg1+0,W
		movwf  INDF
		retlw  0x00
;--------------------------------------------------------------------

