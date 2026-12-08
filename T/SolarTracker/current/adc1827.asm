; PIC16F1827

;--------------------------------------------------------------------
; constants
;_NumberOfSamples	EQU	D'16'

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

; clear result
			MOVLB	0x00
			CLRF	ADC_ResultH0
			CLRF	ADC_ResultL0
			CLRF	ADC_ResultH1
			CLRF	ADC_ResultL1

			MOVLB	0x00	; select bank 0
			BCF	Flags,_ADC_ResultUpdated
			GOTO	ADC_Restart

;--------------------------------------------------------------------
ADC_Restart:
			MOVLW	_ADC_ConnectAN0
			MOVWF	ADC_State

			MOVLW	0x00	; D'256'
			MOVWF	ADC_SumCounter

			CLRF	ADC_SumG0
			CLRF	ADC_SumH0
			CLRF	ADC_SumL0
			CLRF	ADC_SumG1
			CLRF	ADC_SumH1
			CLRF	ADC_SumL1

			RETURN

;--------------------------------------------------------------------
ADC_Process:
			MOVLW	_NumberOfADC_States
			SUBWF	ADC_State,w			; W:=State-nn
			BTFSC	STATUS,C
			BRA	ADC_BranchError		; C=0 if (-)
			MOVF	ADC_State,w
;			MOVWF	ADC_Offset
			BRW
ADC_Branch_Table1:
_ADC_Init		EQU	($-ADC_Branch_Table1)
			GOTO	ADC_Init
_ADC_ConnectAN0		EQU	($-ADC_Branch_Table1)
			GOTO	ADC_ConnectAN0
_ADC_StartAN0		EQU	($-ADC_Branch_Table1)
			GOTO	ADC_StartAN0
_ADC_WaitAN0		EQU	($-ADC_Branch_Table1)
			GOTO	ADC_WaitAN0
_ADC_ConnectAN1		EQU	($-ADC_Branch_Table1)
			GOTO	ADC_ConnectAN1
_ADC_StartAN1		EQU	($-ADC_Branch_Table1)
			GOTO	ADC_StartAN1
_ADC_WaitAN1		EQU	($-ADC_Branch_Table1)
			GOTO	ADC_WaitAN1
_ADC_Done		EQU	($-ADC_Branch_Table1)
			GOTO	ADC_Done
_ADC_Halt		EQU	($-ADC_Branch_Table1)
			GOTO	ADC_Halt
ADC_BranchTable1_End	EQU	$
_NumberOfADC_States	EQU	ADC_BranchTable1_End-ADC_Branch_Table1
ADC_BranchError:		
; System error
			MOVLW	_ADC_BranchError	; error code
			GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
ADC_Halt:
			MOVLW	_ADC_ConnectAN0
			MOVWF	ADC_State

			RETURN

;--------------------------------------------------------------------
ADC_ConnectAN0:
; select AN0 and turn ADC on
			BANKSEL	ADCON0
			MOVLW	(1<<ADON)
			MOVWF	ADCON0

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

			MOVLW	_ADC_StartAN0
			MOVWF	ADC_State
			RETURN

;--------------------------------------------------------------------
_ADC_Timeout		EQU	0xFFFF
ADC_StartAN0:
			BANKSEL	PIR1
			BCF	PIR1,ADIF

			BANKSEL	ADCON0
			BSF	ADCON0,GO
			MOVLB	0x00
;
			MOVLW	_ADC_WaitAN0
			MOVWF	ADC_State
			RETURN

;--------------------------------------------------------------------
ADC_WaitAN0:
			BANKSEL	ADCON0
			BTFSS	ADCON0,GO	;NOT_DONE
			GOTO	ADC_WaitAN0_Fin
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
			GOTO	ADC_WaitAN0_Ret
ADC_WaitAN0_Fin:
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

			MOVF	ADC_DataL,w
			ADDWF	ADC_SumL0,f
			MOVF	ADC_DataH,w
			ADDWFC	ADC_SumH0,f
			MOVLW	0x00
			ADDWFC	ADC_SumG0,f

			MOVLW	_ADC_ConnectAN1
			MOVWF	ADC_State
ADC_WaitAN0_Ret:
			RETURN

;--------------------------------------------------------------------
ADC_ConnectAN1:
; select AN1 and turn ADC on
			BANKSEL	ADCON0
			MOVLW	(1<<ADON)|(1<<CHS0)
			MOVWF	ADCON0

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

			MOVLW	_ADC_StartAN1
			MOVWF	ADC_State
			RETURN

;--------------------------------------------------------------------
ADC_StartAN1:
			BANKSEL	PIR1
			BCF	PIR1,ADIF

			BANKSEL	ADCON0
			BSF	ADCON0,GO

			MOVLB	0x00
;
			MOVLW	_ADC_WaitAN1
			MOVWF	ADC_State
			RETURN

;--------------------------------------------------------------------
ADC_WaitAN1:
			BANKSEL	ADCON0
			BTFSS	ADCON0,GO	;NOT_DONE
			GOTO	ADC_WaitAN1_Fin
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
			GOTO	ADC_WaitAN1_Ret
ADC_WaitAN1_Fin:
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

			MOVF	ADC_DataL,w
			ADDWF	ADC_SumL1,f
			MOVF	ADC_DataH,w
			ADDWFC	ADC_SumH1,f
			MOVLW	0x00
			ADDWFC	ADC_SumG1,f

			MOVLW	_ADC_Done
			MOVWF	ADC_State
ADC_WaitAN1_Ret:
			RETURN

ADC_TimeoutError:
;  
	            MOVLW   _ADC_TimeoutError
	    	    GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
ADC_Done:
; check counter
			DECF	ADC_SumCounter,f
			BTFSS	STATUS,Z
			BRA	ADC_DoneNxt
; save results
			MOVF	ADC_SumG0,w
			MOVWF	ADC_ResultH0
			MOVF	ADC_SumH0,w
			MOVWF	ADC_ResultL0
; ADC_SumL0 is ignored if 256 measures

			MOVF	ADC_SumG1,w
			MOVWF	ADC_ResultH1
			MOVF	ADC_SumH1,w
			MOVWF	ADC_ResultL1
; ADC_SumL0 is ignored if 256 measures

			BSF	Flags,_ADC_ResultUpdated
			GOTO	ADC_Restart
ADC_DoneNxt:
			MOVLW	_ADC_ConnectAN0
			MOVWF	ADC_State
			RETURN
			