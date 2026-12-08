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
ResetCasTime:
				CALL	InitWithDefaults
				RETURN

;--------------------------------------------------------------------
InitWithDefaults:
			MOVLW	HIGH	_EEi_EE_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW	_EEi_EE_DataPointer
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write

			MOVLW	HIGH	_EEi_EE_T_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW	_EEi_EE_T_DataPointer
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write

			MOVLW	HIGH	_EEi_EE_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW	_EEi_EE_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			CALL	VerifyEE_Pointer
			ADDWF	WREG,W		; *2
			ADDWF	WREG,W		; *2
; now we have absolute address
			ADDLW	_EEi_DataAreaBegin
			MOVWF	Addr_temp
			
; write
			CLRF	iEE_AddressH
			MOVF	Addr_temp,w
			ADDLW	_EEi_E_TimerH_Rel
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_E_TimerL_Rel
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_E_ProcessNumberRel
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_WriteCounterRel
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write
; ---
			MOVLW	HIGH	_EEi_EE_T_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW	_EEi_EE_T_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			CALL	VerifyEE_T_Pointer
			ADDWF	WREG,W		; *2
; now we have absolute address
			ADDLW	_EEi_T_DataAreaBegin
			MOVWF	Addr_temp
			
; write
			CLRF	iEE_AddressH
			MOVF	Addr_temp,w
			ADDLW	_EEi_T_TimingCounterRel
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_T_WriteCounterRel
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write

			RETURN

;--------------------------------------------------------------------
; Compare CAS_TIME and MAX_CAS_TIME
; out: zero flag is set is CAS_TIME is less than MAX_CAS_TIME
CheckCasTime:

			CALL	ReadCasTime	; out: H_temp, L_temp

                        MOVLW   HIGH    _EEi_MAX_CAS_TIME
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_MAX_CAS_TIME
                        MOVWF   iEE_AddressL
                        CALL    IntEE_Read
			MOVWF	EE_temp
; compare higher bytes
			MOVF	H_temp,w
			SUBWF	EE_temp,w
			BNZ	CheckCasTimeNxt
; lower bytes
                        CALL    IncIntEE_Address
                        CALL    IntEE_Read
			MOVWF	EE_temp
			MOVF	L_temp,w
			SUBWF	EE_temp,w
CheckCasTimeNxt:
			BCF	STATUS,Z
			BTFSC	STATUS,C
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
; out: H_temp, L_temp
ReadCasTime:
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
			RETURN

;--------------------------------------------------------------------
; out: WREG
ReadEE_ProcessNumber:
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
; Read data
			MOVF	Addr_temp,w
			ADDLW	_EEi_E_ProcessNumberRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			RETURN
;--------------------------------------------------------------------
; in: WREG
WriteEE_ProcessNumber:
			MOVWF	L_temp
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
; Read data
			MOVF	Addr_temp,w
			ADDLW	_EEi_E_ProcessNumberRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	EE_temp
			SUBWF	L_temp,w
			BZ	WriteProcessNumberFin	; do not write if the same value
; write data
			MOVF	Addr_temp,w
			ADDLW	_EEi_E_ProcessNumberRel
			MOVWF	iEE_AddressL
			MOVF	L_temp,w
			CALL	IntEE_Write

			CALL	IncWriteCounter

			BRA	WriteProcessNumberRet
WriteProcessNumberFin:
WriteProcessNumberRet:
			MOVF	L_temp,w
			RETURN

;--------------------------------------------------------------------
; out: WREG
ReadE_Timing:
; calculate absolute Address
			MOVLW	HIGH _EEi_EE_T_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_EE_T_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			CALL	VerifyEE_T_Pointer
			ADDWF	WREG,W		; *2
; now we have absolute address
			ADDLW	_EEi_T_DataAreaBegin
			MOVWF	Addr_temp
; Read EE data
			MOVF	Addr_temp,w
			ADDLW	_EEi_T_TimingCounterRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			RETURN

;--------------------------------------------------------------------
ClearE_Timing:
; calculate absolute Address
			MOVLW	HIGH _EEi_EE_T_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_EE_T_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			CALL	VerifyEE_T_Pointer
			ADDWF	WREG,W		; *2
; now we have absolute address
			ADDLW	_EEi_T_DataAreaBegin
			MOVWF	Addr_temp
; Read EE data
			MOVF	Addr_temp,w
			ADDLW	_EEi_T_TimingCounterRel
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write

			CALL	IncT_WriteCounter
			RETURN

;--------------------------------------------------------------------
IncE_Timing:
; calculate absolute Address
			MOVLW	HIGH _EEi_EE_T_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_EE_T_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			CALL	VerifyEE_T_Pointer
			ADDWF	WREG,W		; *2
; now we have absolute address
			ADDLW	_EEi_T_DataAreaBegin
			MOVWF	Addr_temp
; Read EE data
			MOVF	Addr_temp,w
			ADDLW	_EEi_T_TimingCounterRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			INCF	WREG,w
			BZ	IncE_TimingOverflowError
			CALL	IntEE_Write
			CALL	IncT_WriteCounter
			BRA	IncE_TimingRet
IncE_TimingOverflowError:
			MOVLW	_E_TimingOverflowError
			GOTO	CriticalErrorHalt
IncE_TimingRet:
			RETURN

;--------------------------------------------------------------------
IncCasTime:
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
; check condition 0xFFFF - do not increment in this case
			INCF	H_temp,w
			BNZ	IncCasTime01
			INCF	H_temp,w
			BZ	IncCasTimeRet
IncCasTime01:
; inc data
			INCF	L_temp,f
			BTFSC	STATUS,Z
			INCF	H_temp,f
; write back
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

			CALL	IncWriteCounter
IncCasTimeRet:
			RETURN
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
IncT_WriteCounter:
; calculate absolute Address
			MOVLW	HIGH _EEi_EE_T_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_EE_T_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			CALL	VerifyEE_T_Pointer
			ADDWF	WREG,W		; *2
; now we have absolute address
			ADDLW	_EEi_T_DataAreaBegin
			MOVWF	Addr_temp
; 
; inc write counter			
			MOVF	Addr_temp,w
			ADDLW	_EEi_T_WriteCounterRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	W_temp

			INCF	W_temp,f
			BNZ	IncT_WriteCounterSkip

; update counter (to old location)
			MOVF	Addr_temp,w
			ADDLW	_EEi_T_WriteCounterRel
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write

; if counter ==0x00 then switch (copy) to the next EEPROM position
; read current values
; calculate absolute Address
			MOVLW	HIGH _EEi_EE_T_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_EE_T_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			CALL	VerifyEE_T_Pointer
			ADDWF	WREG,W		; *2
; now we have absolute address
			ADDLW	_EEi_T_DataAreaBegin
			MOVWF	Addr_temp
; Read data
			MOVF	Addr_temp,w
			ADDLW	_EEi_T_TimingCounterRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	L_temp
; read WriteCounter
			MOVF	Addr_temp,w
			ADDLW	_EEi_T_WriteCounterRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	W_temp

; --- write values to the new EEPROM locations --- 

; calculate absolute Address
			MOVLW	HIGH _EEi_EE_T_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_EE_T_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read

			MOVWF	Addr_temp
			INCF	Addr_temp,f
			MOVLW	_T_DataAreaLengthInBlocks
			SUBWF	Addr_temp,w		; roll over to 0x00
			BTFSC	STATUS,C
			CLRF	Addr_temp
			
			MOVF	Addr_temp,w	; pointer to the next location
			CALL	VerifyEE_T_Pointer
			ADDWF	WREG,W		; *2
; now we have absolute address of the new locations
			ADDLW	_EEi_T_DataAreaBegin
			MOVWF	Addr_temp

;
			MOVF	Addr_temp,w
			ADDLW	_EEi_T_TimingCounterRel
			MOVWF	iEE_AddressL
			MOVF	L_temp,w
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_T_WriteCounterRel
			MOVWF	iEE_AddressL
			MOVF	W_temp,w
			CALL	IntEE_Write
; update data pointer
			MOVLW	HIGH _EEi_EE_T_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_EE_T_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read

			MOVWF	Addr_temp
			INCF	Addr_temp,f
			MOVLW	_T_DataAreaLengthInBlocks
			SUBWF	Addr_temp,w		; roll over to 0x00
			BTFSC	STATUS,C
			CLRF	Addr_temp

			MOVF	Addr_temp,w
			CALL	IntEE_Write
			BRA	IncT_WriteCounterRet

IncT_WriteCounterSkip:
; update counter
			MOVF	Addr_temp,w
			ADDLW	_EEi_T_WriteCounterRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	W_temp

			INCF	W_temp,w

			CALL	IntEE_Write
IncT_WriteCounterRet:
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
;--------------------------------------------------------------------
; in: WREG
VerifyEE_T_Pointer:
			MOVWF	EE_temp
			MOVLW	_T_DataAreaLengthInBlocks
			SUBWF	EE_temp,w
			BNC	VerifyEE_T_PointerOk
; Error
		CALL	InitWithDefaults
			MOVLW	_EE_T_PointerIsOutOfRangeError
			MOVWF	ErrorCode
			GOTO	CriticalErrorHalt
VerifyEE_T_PointerOk:
			MOVF	EE_temp,w
			RETURN
