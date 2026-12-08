;--------------------------------------------------------------------
; configure ADC for polling
; Vdd reference, Frc clock
; GP0 input
ADC_Init:
	BANKSEL	TRISIO
	BSF	TRISIO,0	; set GP0 to input
	BANKSEL	ANSEL
	MOVLW	B'01110001'	; ADC Frc clock, 
	IORWF	ANSEL,f		; and GP0 as analog
	BANKSEL	ADCON0
	MOVLW	B'10000001'	; right justify,
	MOVWF	ADCON0
	CALL	ADC_SampleTime	; Acqusition delay
	BSF	ADCON0,GO
ADC_Wait:
	BTFSC	ADCON0,GO
	GOTO	ADC_Wait	; $-1
	BANKSEL	ADRESH
	MOVF	ADRESH,W
	MOVWF	ADC_ResultH
	MOVF	ADRESL,W
	MOVWF	ADC_ResultL
;
	CLRF	STATUS	; select bank 0
	RETURN

;--------------------------------------------------------------------
ADC_SampleTime:
	MOVLW	0x00
	MOVWF	TempCounter
ADC_SampleTimeLoop:
	CLRWDT
	NOP
	NOP
	DECFSZ	TempCounter,f
	GOTO	ADC_SampleTimeLoop
	RETURN
