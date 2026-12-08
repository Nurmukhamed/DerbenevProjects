;--------------------------------------------------------------------
; configure ADC for polling
; Vdd reference, Frc clock
; GP0 input
ADC_Init:
	BANKSEL	TRISIO
	BSF	TRISIO,0	; set GP0 to input
	BANKSEL	ANSEL
	MOVLW	B'01110001'	; ADC Frc clock, 
	MOVWF	ANSEL		; and GP0 as analog

	BANKSEL	ADCON0
;	MOVLW	B'10000001'	; right justify, Vdd reference
	MOVLW	B'00000001'	; left justify, Vdd reference
	MOVWF	ADCON0

	BANKSEL GPIO		; select bank 0

	CALL	ADC_SampleTime	; Acqusition delay
ADC_Get:
	BSF	ADCON0,GO
ADC_Wait:
	CLRWDT
	BTFSC	ADCON0,GO
	GOTO	ADC_Wait	; $-1

;	BANKSEL	ADRESH
	MOVF	ADRESH,W
	BANKSEL	GPIO		; select bank 0
	MOVWF	ADC_ResultH
	BANKSEL	ADRESL
	MOVF	ADRESL,W
	BANKSEL	GPIO		; select bank 0
	MOVWF	ADC_ResultL
;
	CLRF	STATUS	; select bank 0

	CALL	ADC_SampleTime	; Acqusition delay

#if 0
	RRF	ADC_ResultH,f
	RRF	ADC_ResultL,f
	RRF	ADC_ResultH,f
	RRF	ADC_ResultL,f
; we have ResultL
	CLRF	ADC_ResultH
#endif
	RETURN

;--------------------------------------------------------------------
ADC_SampleTime:
	MOVLW	0x00
	MOVWF	TempCounter
ADC_SampleTimeLoop:
	CLRWDT
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	DECFSZ	TempCounter,f
	GOTO	ADC_SampleTimeLoop
	RETURN
