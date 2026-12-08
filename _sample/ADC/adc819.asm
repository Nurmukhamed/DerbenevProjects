; PIC16F819

;--------------------------------------------------------------------
; constants
_NumberOfSamples	EQU	D'16'
_ADC_TimeoutError	EQU	0x01	; $$$

;--------------------------------------------------------------------
; RAM used:
ADC_DataH_temp		EQU	BASERAM+0x00
ADC_DataL_temp		EQU	BASERAM+0x01
SampleCounter		EQU	BASERAM+0x02
ADC_CounterH		EQU	BASERAM+0x03
ADC_CounterL		EQU	BASERAM+0x04
ADC_DataS		EQU	BASERAM+0x05 ; word (+0=L, +1=H)

;--------------------------------------------------------------------
ADC_Init:
#if PIC16F819
; Set PORTA to proper operations
			BSF	STATUS,RP0
;			MOVLW	(1<<ADFM)|(1<<PCFG2)|(1<<PCFG1)
			MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG0)
			MOVWF	ADCON1	& 0x7F
			BCF	STATUS,RP0
#else
	ERROR	"Unsupported PIC"
#endif
			RETURN

;--------------------------------------------------------------------
GetADC_Data:
			CLRF	ADC_DataH_temp
			CLRF	ADC_DataL_temp
			MOVLW	_NumberOfSamples
			MOVWF	SampleCounter
GetADC_Data01:
			CALL	GetADC_A0
			MOVF	ADC_DataS+0,w
			ADDWF	ADC_DataL_temp,f
			BTFSC	STATUS,C
			INCF	ADC_DataH_temp,f
			MOVF	ADC_DataS+1,w
			ADDWF	ADC_DataH_temp,f

			DECFSZ	SampleCounter,f
			GOTO	GetADC_Data01
#if _NumberOfSamples==D'16'
; result is /16
			SWAPF	ADC_DataL_temp,w
			ANDLW	0x0F
			MOVWF	ADC_DataS+0
			SWAPF	ADC_DataH_temp,w
			ANDLW	0xF0
			IORWF	ADC_DataS+0,f
;
			SWAPF	ADC_DataH_temp,w
			ANDLW	0x0F
			MOVWF	ADC_DataH_temp
#else
	ERROR	"Unsupported value"
#endif
			RETURN

;--------------------------------------------------------------------
_ADC_Timeout		EQU	0xFFFF
; out: ADC_DataS+0(LSB), ADC_DataS+1(MSB)
GetADC_A0:
			BCF	PIR1,ADIF
;			MOVLW	(1<<ADON)		; OSC/2 - does not work correctly
;			MOVLW	(1<<ADON)|(1<<ADCS1)|(1<<ADCS0)	; RC - works ok
;			MOVLW	(1<<ADON)|(1<<ADCS1)	; OSC/32 - ok
			MOVLW	(1<<ADON)|(1<<ADCS0)	; OSC/8 - ok
			MOVWF	ADCON0
			GOTO	$+1
			BSF	ADCON0,GO
;
			MOVLW	HIGH	_ADC_Timeout
			MOVWF	ADC_CounterH
			MOVLW	LOW	_ADC_Timeout
			MOVWF	ADC_CounterL
GetADC_A0_01:
			BTFSS	ADCON0,NOT_DONE
			GOTO	GetADC_A0_02
;	can do something here while waiting
			DECF	ADC_CounterL,f
			MOVLW	0xFF
			SUBWF	ADC_CounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_CounterL,f
			MOVF	ADC_CounterL,w
			IORWF	ADC_CounterH,w
			BTFSC	STATUS,Z
			GOTO	ADC_TimeoutError
			GOTO	GetADC_A0_01
GetADC_A0_02:
; get result
			MOVF	ADRESH,w
			MOVWF	ADC_DataS+1
			BSF	STATUS,RP0
			MOVF	ADRESL,w
			BCF	STATUS,RP0
			MOVWF	ADC_DataS+0
			RETURN

ADC_TimeoutError:
; clear result
	            MOVLW   0x00
	            MOVWF   ADC_DataS+0
	            MOVWF   ADC_DataS+0
; $$$ 
	            MOVLW   _ADC_TimeoutError
; place error processing code here
	            RETURN

