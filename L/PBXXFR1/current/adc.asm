;--------------------------------------------------------------------
GetADC_DataTest:
                        CALL    ReadADC_DataInit
                        GOTO    ReadADC_Data

;--------------------------------------------------------------------
; used for testing
ReadADC_DataInit:
; initialize ADC
                        MOVLW   (1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)
                        MOVWF   ADCON1
; select ADC clock Fosc/32, channel 0, turn on ADC
                        MOVLW   (1<<ADCS1)|(1<<ADON)
                        MOVWF   ADCON0
; some delay about 12Tadc (about 115mks in our case) needed when switching channels
                        NOP
                        NOP
; 
                        CALL    ME_SetTerminalTimeout
                        CALL    ME_ClearElapsedTime
; start ADC conversion
                        BSF     ADCON0,GO
                        RETURN
;--------------------------------------------------------------------
; used for testing
; out: ADC_ResultH, ADC_ResultL
; out: zero flag is set if OK
ReadADC_Data:
ReadADC_Data00:
; check ADC operations
                        BTFSC   ADCON0,NOT_DONE
                        BRA     ReadADC_Data01
; ADC conversion finished
                        MOVF    ADRESL,w
                        MOVWF   ADC_ResultL
                        MOVF    ADRESH,w
                        MOVWF   ADC_ResultH
; calculate line voltage
;                       CALL    SourceVoltage200_Math
; verify line voltage
; $$$
                        BRA     ReadADC_DataRetOK
ReadADC_Data01:
                        CALL    ME_IncElapsedTime
                        CALL    ME_TimeoutCheck
                        BTFSC   STATUS,Z
                        BRA     ReadADC_DataError

                        BRA     ReadADC_Data00
ReadADC_DataError:
; no ADC result during expected time
; HARWDWARE ERROR
; clear results
                        CLRF    ADC_ResultH
                        CLRF    ADC_ResultL
                        BCF     STATUS,Z
                        RETLW   0xFF
ReadADC_DataRetOK:
                        BSF     STATUS,Z
                        RETLW   0x00
