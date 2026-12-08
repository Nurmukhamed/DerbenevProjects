; PIC16F684

;--------------------------------------------------------------------
; constants
;_ADC_TimeoutError	EQU	0x01	;

;--------------------------------------------------------------------
; RAM used:
;ADC_DataH		EQU	BASERAM+0x00
;ADC_DataL		EQU	BASERAM+0x01
;ADC_CounterH		EQU	BASERAM+0x03
;ADC_CounterL		EQU	BASERAM+0x04

;--------------------------------------------------------------------
ADC_Init:
; set A/D RC oscillator, channel 0 (AN0)
			MOVLW	(1<<ADCS0)|(1<<ADCS1)
			BSF	STATUS,RP0
			MOVWF	ADCON1 & 0x7F
			BCF	STATUS,RP0

#if 0
; used VREF on RA1
			MOVLW	(1<<ADFM)|(1<<ADON)|(1<<VCFG)
#else
; 
			MOVLW	(1<<ADFM)|(1<<ADON)
#endif
			MOVWF	ADCON0
ADC_Restart:
			MOVLW	_ADC_Start
			MOVWF	ADC_State
; clear result
	            	MOVLW   0x00
	            	MOVWF   ADC_ResultH
	            	MOVWF   ADC_ResultL
	            	MOVWF   ADC_ResultG
;
_ADC_Interval		EQU	D'16'
			MOVLW	HIGH	_ADC_Interval
			MOVWF	ADC_IntervalCounterH
			MOVLW	LOW	_ADC_Interval
			MOVWF	ADC_IntervalCounterL

			RETURN

;--------------------------------------------------------------------
ADC_Process:
			MOVLW	_NumberOfADC_States
			SUBWF	ADC_State,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	ADC_BranchError		; C=0 if (-)
			MOVF	ADC_State,w
			MOVWF	Offset

			MOVLW	LOW ADC_Branch_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH ADC_Branch_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
ADC_Branch_Table1:
_ADC_Init		EQU	($-ADC_Branch_Table1)	; 0x00
			GOTO	ADC_Init		; 0
_ADC_Start		EQU	($-ADC_Branch_Table1)	; 0x01
			GOTO	ADC_Start		; 1
_ADC_Wait		EQU	($-ADC_Branch_Table1)	; 0x02
			GOTO	ADC_Wait		; 2
_ADC_Done		EQU	($-ADC_Branch_Table1)	;
			GOTO	ADC_Done
ADC_BranchTable1_End	EQU	$
_NumberOfADC_States	EQU	ADC_BranchTable1_End-ADC_Branch_Table1
ADC_BranchError:		
; System error
			MOVLW	_ADC_BranchError	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
_ADC_Timeout		EQU	0xFFFF
ADC_Start:
			BCF	PIR1,ADIF
			BSF	ADCON0,GO
;
			MOVLW	HIGH	_ADC_Timeout
			MOVWF	ADC_CounterH
			MOVLW	LOW	_ADC_Timeout
			MOVWF	ADC_CounterL

			MOVLW	_ADC_Wait
			MOVWF	ADC_State
			RETURN

;--------------------------------------------------------------------
ADC_Wait:
			BTFSS	ADCON0,NOT_DONE
			GOTO	ADC_WaitFin
;	can do something here while waiting
			DECF	ADC_CounterL,f
			MOVLW	0xFF
			SUBWF	ADC_CounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_CounterH,f
			MOVF	ADC_CounterL,w
			IORWF	ADC_CounterH,w
			BTFSC	STATUS,Z
			GOTO	ADC_TimeoutError
			GOTO	ADC_WaitRet
ADC_WaitFin:
; get result
			MOVF	ADRESH,w
			MOVWF	ADC_DataH
			BSF	STATUS,RP0
			MOVF	ADRESL,w
			BCF	STATUS,RP0
			MOVWF	ADC_DataL
;+
			MOVF	ADC_DataL,w
			ADDWF	ADC_ResultL,f
			BTFSC	STATUS,C
			INCF	ADC_ResultH,f

			MOVF	ADC_DataH,w
			ADDWF	ADC_ResultH,f
			BTFSC	STATUS,C
			INCF	ADC_ResultG,f
; result is ADC_ResultL,  ADC_ResultH,  ADC_ResultG

			MOVLW	_ADC_Done
			MOVWF	ADC_State
ADC_WaitRet:
			RETURN

ADC_TimeoutError:
;  
	            MOVLW   _ADC_TimeoutError
	    	    GOTO	CriticalError

;--------------------------------------------------------------------
ADC_Done:
			DECF	ADC_IntervalCounterL,f
			MOVLW	0xFF
			SUBWF	ADC_IntervalCounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_IntervalCounterH,f
			MOVF	ADC_IntervalCounterL,w
			IORWF	ADC_IntervalCounterH,w
			BTFSS	STATUS,Z
			GOTO	ADC_DoneFin
; interval completed - start new measuring interval
; result is ADC_FinH, ADC_FinL
#if _ADC_Interval==D'16'
; /8
			BCF	STATUS,C
			RRF	ADC_ResultG,f
			RRF	ADC_ResultH,f
			RRF	ADC_ResultL,f

			BCF	STATUS,C
			RRF	ADC_ResultG,f
			RRF	ADC_ResultH,f
			RRF	ADC_ResultL,f

			BCF	STATUS,C
			RRF	ADC_ResultG,f
			RRF	ADC_ResultH,f
			RRF	ADC_ResultL,f

			BCF	STATUS,C
			RRF	ADC_ResultG,f
			RRF	ADC_ResultH,f
			RRF	ADC_ResultL,f
; another /4
			BCF	STATUS,C
			RRF	ADC_ResultG,f
			RRF	ADC_ResultH,f
			RRF	ADC_ResultL,f

			BCF	STATUS,C
			RRF	ADC_ResultG,f
			RRF	ADC_ResultH,f
			RRF	ADC_ResultL,f

#if 0
; tested OK
			MOVF	ADC_DataL,w
			MOVWF	LED_DataBuffer+0x00
			MOVF	ADC_DataH,w
			MOVWF	LED_DataBuffer+0x01

#else
			MOVF	ADC_ResultL,w
			MOVWF	LED_DataBuffer+0x00
			MOVF	ADC_ResultH,w
			MOVWF	LED_DataBuffer+0x01

#endif
			MOVF	ADC_ResultL,w
			CALL	PrepareBar
			CALL	UpdateBar
#else
 ERROR "Not supported value"
#endif

			
; got result
			GOTO	ADC_Restart
ADC_DoneFin:
; do nothing
			MOVLW	_ADC_Start
			MOVWF	ADC_State
			RETURN
