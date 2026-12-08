; PIC16F1827

;--------------------------------------------------------------------
; constants
_NumberOfSamples	EQU	D'16'

;--------------------------------------------------------------------
; RAM used:
;SampleCounter		EQU	BASERAM+0x02
;ADC_CounterH		EQU	BASERAM+0x03
;ADC_CounterL		EQU	BASERAM+0x04
;ADC_DataH		EQU	BASERAM+0x00
;ADC_DataL		EQU	BASERAM+0x01

;--------------------------------------------------------------------
ADC_Init:
; initialize voltage reference module
; set to 4.096V
			MOVLW	(1<<FVREN)|(1<<ADFVR1)|(1<<ADFVR0)
			BANKSEL	FVRCON
			MOVWF	FVRCON

; Set PORTA to proper operations
; right justify result, Frc clock source, VREF+ is connected to internal Fixed Voltage Reference (FVR) module.
			MOVLW	(1<<ADFM)|(1<<ADCS2)|(1<<ADCS1)|(1<<ADCS0)|(1<<ADPREF1)|(1<<ADPREF0)
			BANKSEL	ADCON1
			MOVWF	ADCON1

; select AN0 and turn ADC on
			BANKSEL	ADCON0
			MOVLW	(1<<ADON)
			MOVWF	ADCON0

; clear result
			MOVLB	0x00

	            	MOVLW   0x00
	            	MOVWF   ADC_DataH
	            	MOVWF   ADC_DataL

			MOVLB	0x00	; select bank 0
			BCF	Flags,_ADC_ResultUpdated
			GOTO	ADC_Restart

;--------------------------------------------------------------------
ADC_Restart:
			MOVLW	_ADC_Start
			MOVWF	ADC_State
;
_ADC_Interval		EQU	D'350'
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
			BRA	ADC_BranchError		; C=0 if (-)
			MOVF	ADC_State,w
;			MOVWF	Offset
			BRW
ADC_Branch_Table1:
_ADC_Init		EQU	($-ADC_Branch_Table1)	;
			GOTO	ADC_Init		; 0
_ADC_Start		EQU	($-ADC_Branch_Table1)	;
			GOTO	ADC_Start		; 1
_ADC_Wait		EQU	($-ADC_Branch_Table1)	;
			GOTO	ADC_Wait		; 2
_ADC_Done		EQU	($-ADC_Branch_Table1)	;
			GOTO	ADC_Done                ; 3
ADC_BranchTable1_End	EQU	$
_NumberOfADC_States	EQU	ADC_BranchTable1_End-ADC_Branch_Table1
ADC_BranchError:		
; System error
			MOVLW	_ADC_BranchError	; error code
			GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
_ADC_Timeout		EQU	0xFFFF
ADC_Start:
			BANKSEL	PIR1
			BCF	PIR1,ADIF
			BANKSEL	ADCON0
			BSF	ADCON0,GO
			MOVLB	0x00
;
			MOVLW	HIGH	_ADC_Timeout
			MOVWF	ADC_IntervalCounterH
			MOVLW	LOW	_ADC_Timeout
			MOVWF	ADC_IntervalCounterL

			MOVLW	_ADC_Wait
			MOVWF	ADC_State
			RETURN

;--------------------------------------------------------------------
ADC_Wait:
			BANKSEL	ADCON0
			BTFSS	ADCON0,GO	;NOT_DONE
			GOTO	ADC_WaitFin
			MOVLB	0x00
;
			DECF	ADC_IntervalCounterL,f
			MOVLW	0xFF
			SUBWF	ADC_IntervalCounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_IntervalCounterH,f
			MOVF	ADC_IntervalCounterL,w
			IORWF	ADC_IntervalCounterH,w
			BTFSC	STATUS,Z
			GOTO	ADC_TimeoutError
			GOTO	ADC_WaitRet
ADC_WaitFin:
			MOVLB	0x00
; get result
			BANKSEL	ADRESH
			MOVF	ADRESH,w
			MOVLB	0x00
			MOVWF	ADC_DataH
			BANKSEL	ADRESL
			MOVF	ADRESL,w
			MOVLB	0x00
			MOVWF	ADC_DataL

			MOVLW	_ADC_Done
			MOVWF	ADC_State
ADC_WaitRet:
			RETURN

ADC_TimeoutError:
;  
	            MOVLW   _ADC_TimeoutError
	    	    GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
ADC_Done:
			BSF	Flags,_ADC_ResultUpdated
			GOTO	ADC_Restart

