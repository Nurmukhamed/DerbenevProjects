; PIC16F819

;--------------------------------------------------------------------
; constants
_NumberOfSamples	EQU	D'16'	; 0x00=D'256'
;_ADC_TimeoutError	EQU	0x01	; $$$
;_ADC_OutOfRangeError	EQU	0x02	; $$$

;--------------------------------------------------------------------
; RAM used:
#if 0
ADC_DataH_temp		EQU	BASERAM+0x00
ADC_DataL_temp		EQU	BASERAM+0x01
SampleCounter		EQU	BASERAM+0x02
ADC_CounterH		EQU	BASERAM+0x03
ADC_CounterL		EQU	BASERAM+0x04
ADC_ResultH		EQU	BASERAM+0x05
ADC_ResultL		EQU	BASERAM+0x06
#endif

;--------------------------------------------------------------------
ADC_Init:
#if PIC16F819
; Set PORTA to proper operations
			BSF	STATUS,RP0
;			MOVLW	(1<<ADFM)|(1<<PCFG2)|(1<<PCFG1)
; PCFG3:0 =0011 AN0,AN1,AN2,VR+,AN4, right justified result
			MOVLW	(1<<ADFM)|(1<<PCFG1)|(1<<PCFG0)
			MOVWF	ADCON1	& 0x7F
			BCF	STATUS,RP0
#else
	ERROR	"Unsupported PIC"
#endif
			RETURN

;--------------------------------------------------------------------
; out: ADC_ResultH, ADC_ResultL
GetADC_Data:
			CLRF	ADC_DataH_temp
			CLRF	ADC_DataL_temp
			CLRF	ADC_DataG_temp
			MOVLW	_NumberOfSamples
			MOVWF	SampleCounter
GetADC_Data01:
			CALL	GetADC_A0
			MOVF	ADC_ResultL,w
			ADDWF	ADC_DataL_temp,f
			BTFSC	STATUS,C
			INCF	ADC_DataH_temp,f
			MOVF	ADC_ResultH,w
			ADDWF	ADC_DataH_temp,f
			BTFSC	STATUS,C
			INCF	ADC_DataG_temp,f

			DECFSZ	SampleCounter,f
			GOTO	GetADC_Data01
#if _NumberOfSamples==0x01
;
			MOVF	ADC_DataH_temp,w
			MOVWF	ADC_ResultH
			MOVF	ADC_DataL_temp,w
			MOVWF	ADC_ResultL
#else
#if _NumberOfSamples==0x00	;D'256'
; result is /256
			MOVF	ADC_DataG_temp,w
			MOVWF	ADC_ResultH
			MOVF	ADC_DataH_temp,w
			MOVWF	ADC_ResultL
#else
#if _NumberOfSamples==D'16'
; result is /16
			SWAPF	ADC_DataL_temp,w
			ANDLW	0x0F
			MOVWF	ADC_ResultL
			SWAPF	ADC_DataH_temp,w
			ANDLW	0xF0
			IORWF	ADC_ResultL,f
;
			SWAPF	ADC_DataH_temp,w
			ANDLW	0x0F
			MOVWF	ADC_ResultH
#else
	ERROR	"Unsupported value"
#endif
#endif
#endif
			RETURN

;--------------------------------------------------------------------
SelectAN0:
; CHS2:CHS0=000
			MOVLW	((1<<CHS2)|(1<<CHS1)|(1<<CHS0))^0xFF
			ANDWF	ADCON0,f
			RETURN
;--------------------------------------------------------------------
SelectAN1:
; CHS2:CHS0=001
			BCF	ADCON0,CHS2
			BCF	ADCON0,CHS1
			BSF	ADCON0,CHS0
			RETURN
;--------------------------------------------------------------------
SelectAN2:
; CHS2:CHS0=010
			BCF	ADCON0,CHS2
			BSF	ADCON0,CHS1
			BCF	ADCON0,CHS0
			RETURN
;--------------------------------------------------------------------
_ADC_Timeout		EQU	0xFFFF
; out: ADC_ResultH, ADC_ResultL
GetADC_A0:
			BCF	PIR1,ADIF
;			BSF	ADCON0,ADCS1	; OSC/32 - ok
;			BCF	ADCON0,ADCS0
#if CLOCK<=D'5000000'
			BSF	ADCON0,ADCS1	; OSC/8 - ok
			BCF	ADCON0,ADCS0
#else
	ERROR	"Clock frequency is too high"
#endif
			BSF	ADCON0,ADON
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
			MOVWF	ADC_ResultH
; range check
		MOVLW	HIGH	D'1024'
		SUBWF	ADC_ResultH,w
		BTFSC	STATUS,C
		GOTO	ADC_OutOfRangeError
			BSF	STATUS,RP0
			MOVF	ADRESL &0x7F,w
			BCF	STATUS,RP0
			MOVWF	ADC_ResultL
			RETURN
ADC_OutOfRangeError:
	            MOVLW   _ADC_OutOfRangeError
; $$$ place error processing code here
ADC_TimeoutError:
; clear result
	            MOVLW   0x00
	            MOVWF   ADC_ResultH
	            MOVWF   ADC_ResultL
; $$$ 
	            MOVLW   _ADC_TimeoutError
; place error processing code here
	            RETURN

