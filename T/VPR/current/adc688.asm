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
;#if PIC16F688
; set A/D RC oscillator, channel 0 (AN0)
			MOVLW	(1<<ADCS0)|(1<<ADCS1)
			BSF	STATUS,RP0
			MOVWF	ADCON1 & 0x7F
			BCF	STATUS,RP0

#if 1
; used VREF on RA1
			MOVLW	(1<<ADFM)|(1<<ADON)|(1<<VCFG)
#else
			MOVLW	(1<<ADFM)|(1<<ADON)
#endif
			MOVWF	ADCON0
;#else
;	ERROR	"Unsupported PIC"
;#endif
ADC_Restart:
			MOVLW	_ADC_Start
			MOVWF	ADC_State
; clear result
	            	MOVLW   0x00
	            	MOVWF   ADC_MaxH
	            	MOVWF   ADC_MaxL
;
_ADC_Interval		EQU	D'350'
			MOVLW	HIGH	_ADC_Interval
			MOVWF	ADC_IntervalCounterH
			MOVLW	LOW	_ADC_Interval
			MOVWF	ADC_IntervalCounterL
; Read MaxVoltage from EEPROM
			MOVLW	EE_MaxVoltageH
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	MaxVoltageH
			MOVLW	EE_MaxVoltageL
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	MaxVoltageL

;			CLRF	VoltageH
;			CLRF	VoltageL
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

			BCF	Flag,_HighVoltageShutoff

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
; special check if higher than maximum
#if 1
			MOVF	ADC_DataH,w
			MOVWF	TempH
			MOVF	ADC_DataL,w
			MOVWF	TempL
; divide by 2
			BCF	STATUS,C
			RRF	TempH,f
			RRF	TempL,f
; check if > max. voltage
			MOVF	TempH,w
			SUBWF	MaxVoltageH,w
			BTFSS	STATUS,Z
			GOTO	ADC_Wait001
			MOVF	TempL,w
			SUBWF	MaxVoltageL,w
ADC_Wait001:
			BTFSC	STATUS,C
			GOTO	ADC_Wait002
; no further processing, need urgent shutoff
			BSF	Flag,_HighVoltageShutoff
;			MOVLW	_ADC_Start
;			MOVWF	ADC_State
; prepare result
			MOVF	TempH,w
			MOVWF	VoltageH
			MOVF	TempL,w
			MOVWF	VoltageL
;			BSF	LED_Flags,_ADC_ResultUpdated
;			GOTO	ADC_WaitFin1
;			GOTO	ADC_WaitRet
ADC_Wait002:
#endif
; find maximun
			MOVF	ADC_MaxH,w
			SUBWF	ADC_DataH,w
			BTFSS	STATUS,Z
			GOTO	ADC_WaitFinNZ
			MOVF	ADC_MaxL,w
			SUBWF	ADC_DataL,w
ADC_WaitFinNZ:
			BTFSS	STATUS,C
			GOTO	ADC_WaitFin1
; keep maximum value
			MOVF	ADC_DataH,w
			MOVWF	ADC_MaxH
			MOVF	ADC_DataL,w
			MOVWF	ADC_MaxL
ADC_WaitFin1:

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
; result is in ADC_MaxH, ADC_MaxL
			BSF	LED_Flags,_ADC_ResultUpdated
			MOVF	ADC_MaxH,w
			MOVWF	VoltageH
			MOVF	ADC_MaxL,w
			MOVWF	VoltageL
; divide by 2 (result is D'0'..D'511'
			BCF	STATUS,C
			RRF	VoltageH,f
			RRF	VoltageL,f
; got result
			GOTO	ADC_Restart
ADC_DoneFin:
; do nothing
			MOVLW	_ADC_Start
			MOVWF	ADC_State
			RETURN
ResultRangeError:
			MOVLW	_BCD_ResultRangeError
			GOTO	CriticalError
