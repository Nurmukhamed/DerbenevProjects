;--------------------------------------------------------------------
; Internal EEPROM routines
; Date: 
;--------------------------------------------------------------------


;--------------------------------------------------------------------
; do not modify these values
;_EEi_WriteCounterRel		EQU	0x0	; relative position
;_EEi_E_ProcessNumberRel	EQU	0x1	; relative position
;_EEi_E_TimerH_Rel		EQU	0x2	; relative position - Hours done (High)
;_EEi_E_TimerL_Rel		EQU	0x3	; relative position - Hours done (Low)

;_EEi_DataAreaBegin		EQU	0x0020
;_EEi_DataAreaEnd		EQU	0x009F

;_DataAreaLengthInBytes		EQU	_EEi_DataAreaEnd+1-_EEi_DataAreaBegin
;_DataAreaLengthInBlocks	EQU	_DataAreaLengthInBytes/4
;--------------------------------------------------------------------
; E_Timer status EEPROM Area
;; do not modify these values
;_EEi_T_WriteCounterRel		EQU	0x0	; relative position
;_EEi_T_TimingCounterRel		EQU	0x1	; relative position - timing in _E_TimingUnit=15 min intervals
;
;_EEi_T_DataAreaBegin		EQU	0x00A0
;_EEi_T_DataAreaEnd		EQU	0x00DF	;
;
;_T_DataAreaLengthInBytes	EQU	_EEi_T_DataAreaEnd+1-_EEi_T_DataAreaBegin
;_T_DataAreaLengthInBlocks	EQU	_T_DataAreaLengthInBytes/2

;--------------------------------------------------------------------
;ResetCasTime:
;				CALL	InitWithDefaults
;				RETURN

;--------------------------------------------------------------------
InitWithDefaults:
			MOVLW	HIGH	_EEi_DataAreaBegin
			MOVWF	iEE_AddressH
			MOVLW	LOW	_EEi_DataAreaBegin
			MOVWF	iEE_AddressL

			MOVLW	_NumberOfProfiles
			MOVWF	TempCounter
InitWithDefaultsL01:

			MOVLW	0x00
			CALL	IntEE_Write		; mm
			CALL	IncIntEE_Address
			MOVLW	0x00
			CALL	IntEE_Write		; ss
			CALL	IncIntEE_Address
			MOVLW	0x00
			CALL	IntEE_Write		; ampl
			CALL	IncIntEE_Address
			MOVLW	0x00
			CALL	IntEE_Write		; freq
			CALL	IncIntEE_Address

			DECFSZ	TempCounter,f
			BRA	InitWithDefaultsL01
			RETURN

#if 0
;--------------------------------------------------------------------
IncWriteCounter:
; calculate absolute Address
			MOVLW	HIGH _EEi_EE_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_EE_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			CALL	VerifyEE_Pointer
			ADDWF	WREG,W		; *2
			ADDWF	WREG,W		; *2
; now we have absolute address
			ADDLW	_EEi_DataAreaBegin
			MOVWF	Addr_temp
; 
; inc write counter			
			MOVF	Addr_temp,w
			ADDLW	_EEi_WriteCounterRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	W_temp

			INCF	W_temp,f
			BNZ	IncWriteCounterSkip

; update counter (to old location)
			MOVF	Addr_temp,w
			ADDLW	_EEi_WriteCounterRel
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write

; if counter ==0x00 then switch (copy) to the next EEPROM position
; read current values
; calculate absolute Address
			MOVLW	HIGH _EEi_EE_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_EE_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			CALL	VerifyEE_Pointer
			ADDWF	WREG,W		; *2
			ADDWF	WREG,W		; *2
; now we have absolute address
			ADDLW	_EEi_DataAreaBegin
			MOVWF	Addr_temp
; Read High, Low data
			MOVF	Addr_temp,w
			ADDLW	_EEi_E_TimerH_Rel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	H_temp

			MOVF	Addr_temp,w
			ADDLW	_EEi_E_TimerL_Rel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	L_temp
; read WriteCounter
			MOVF	Addr_temp,w
			ADDLW	_EEi_WriteCounterRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	W_temp
; read ProcessNumber
			MOVF	Addr_temp,w
			ADDLW	_EEi_E_ProcessNumberRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	P_temp

; --- write values to the new EEPROM locations --- 

; calculate absolute Address
			MOVLW	HIGH _EEi_EE_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_EE_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read

			MOVWF	Addr_temp
			INCF	Addr_temp,f
			MOVLW	_DataAreaLengthInBlocks
			SUBWF	Addr_temp,w		; roll over to 0x00
			BTFSC	STATUS,C
			CLRF	Addr_temp
			
			MOVF	Addr_temp,w	; pointer to the next location
			CALL	VerifyEE_Pointer
			ADDWF	WREG,W		; *2
			ADDWF	WREG,W		; *2
; now we have absolute address of the new locations
			ADDLW	_EEi_DataAreaBegin
			MOVWF	Addr_temp

;
			MOVF	Addr_temp,w
			ADDLW	_EEi_E_TimerL_Rel
			MOVWF	iEE_AddressL
			MOVF	L_temp,w
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_E_TimerH_Rel
			MOVWF	iEE_AddressL
			MOVF	H_temp,w
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_E_ProcessNumberRel
			MOVWF	iEE_AddressL
			MOVF	L_temp,w
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_WriteCounterRel
			MOVWF	iEE_AddressL
			MOVF	W_temp,w
			CALL	IntEE_Write
; update data pointer
			MOVLW	HIGH _EEi_EE_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_EE_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read

			MOVWF	Addr_temp
			INCF	Addr_temp,f
			MOVLW	_DataAreaLengthInBlocks
			SUBWF	Addr_temp,w		; roll over to 0x00
			BTFSC	STATUS,C
			CLRF	Addr_temp

			MOVF	Addr_temp,w
			CALL	IntEE_Write
			BRA	IncWriteCounterRet
IncWriteCounterSkip:
; 
			MOVF	Addr_temp,w
			ADDLW	_EEi_WriteCounterRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	W_temp

			INCF	W_temp,w

			CALL	IntEE_Write
IncWriteCounterRet:
			RETURN

;--------------------------------------------------------------------
; in: WREG
VerifyEE_Pointer:
			MOVWF	EE_temp
			MOVLW	_DataAreaLengthInBlocks
			SUBWF	EE_temp,w
			BNC	VerifyEE_PointerOk
; Error
#if 0
; $$$ delete later
	MOVLW	0x00
	MOVWF	iEE_AddressH
	MOVLW	0x06
	MOVWF	iEE_AddressL
	MOVF	EE_temp,w
	CALL	IntEE_Write
#endif
		CALL	InitWithDefaults
			MOVLW	_EE_PointerIsOutOfRangeError
			MOVWF	ErrorCode
			GOTO	CriticalErrorHalt
VerifyEE_PointerOk:
			MOVF	EE_temp,w
			RETURN
#endif

