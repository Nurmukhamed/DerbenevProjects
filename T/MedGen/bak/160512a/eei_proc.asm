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
;ResetUpTime:
;				CALL	InitWithDefaults
;				RETURN

;--------------------------------------------------------------------
_MaxUpTimeDefault	EQU	D'100'	; default Limit value
InitWithDefaults:
; init MaxUpTime
                        MOVLW   HIGH    _EEi_MaxUpTime
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_MaxUpTime
                        MOVWF   iEE_AddressL

			MOVLW	HIGH	_MaxUpTimeDefault
                        CALL    IntEE_Write
			CALL	IncIntEE_Address
			MOVLW	LOW	_MaxUpTimeDefault
                        CALL    IntEE_Write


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
			CALL	IntEE_Write		; freq H
			CALL	IncIntEE_Address
			MOVLW	0x00
			CALL	IntEE_Write		; freq L
			CALL	IncIntEE_Address

			DECFSZ	TempCounter,f
			BRA	InitWithDefaultsL01
;
			MOVLW	HIGH	_EEi_CurrentKeyNumber
			MOVWF	iEE_AddressH
			MOVLW	LOW	_EEi_CurrentKeyNumber
			MOVWF	iEE_AddressL
			MOVLW	0x00			; default value=0x00
			CALL	IntEE_Write		;

			RETURN

;--------------------------------------------------------------------
UT_InitWithDefaults:
			MOVLW	HIGH	_EEi_UT_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW	_EEi_UT_DataPointer
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write
;
			MOVLW	HIGH	_EEi_UT_DataAreaBegin
			MOVWF	iEE_AddressH
			MOVLW	LOW	_EEi_UT_DataAreaBegin
			MOVWF	iEE_AddressL

			MOVLW	_NumberOfUT_Profiles
			MOVWF	TempCounter
UT_InitWithDefaultsL01:

			MOVLW	0x00
			CALL	IntEE_Write		; WRT counter
			CALL	IncIntEE_Address
			MOVLW	0x00
			CALL	IntEE_Write		; xx
			CALL	IncIntEE_Address
			MOVLW	0x00
			CALL	IntEE_Write		; HH(h)
			CALL	IncIntEE_Address
			MOVLW	0x00
			CALL	IntEE_Write		; HH(L)
			CALL	IncIntEE_Address
			MOVLW	0x00
			CALL	IntEE_Write		; MM
			CALL	IncIntEE_Address
			MOVLW	0x00
			CALL	IntEE_Write		; SS
			CALL	IncIntEE_Address

			DECFSZ	TempCounter,f
			BRA	UT_InitWithDefaultsL01
			RETURN

#if 1
;--------------------------------------------------------------------
; Compare UpTimeHoursH, UpTimeHoursL and MaxUpTime in EEPROM
; in: UpTimeHoursH, UpTimeHoursL
; out: zero flag is set is UpTime is less than MaxUpTime
CheckUpTime:

                        MOVLW   HIGH    _EEi_MaxUpTime
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_MaxUpTime
                        MOVWF   iEE_AddressL
                        CALL    IntEE_Read
			MOVWF	EE_temp
; compare higher bytes
			MOVF	UpTimeHoursH,w
			SUBWF	EE_temp,w
			BNZ	CheckUpTimeNxt
; lower bytes
                        CALL    IncIntEE_Address
                        CALL    IntEE_Read
			MOVWF	EE_temp
			MOVF	UpTimeHoursL,w
			SUBWF	EE_temp,w
CheckUpTimeNxt:
			BCF	STATUS,Z
			BTFSC	STATUS,C
			BSF	STATUS,Z
			RETLW	0x00
#endif

#if 1
;--------------------------------------------------------------------
UT_IncWriteCounter:
; calculate absolute Address
			MOVLW	HIGH _EEi_UT_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_UT_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			CALL	VerifyEE_UT_Pointer
			MOVWF	temp
			ADDWF	WREG,W		; *2
			ADDWF	WREG,W		; *2
			ADDWF	temp,w
			ADDWF	temp,w		; total=*6
; now we have absolute address
			ADDLW	LOW	_EEi_UT_DataAreaBegin
			MOVWF	Addr_temp

			MOVLW	HIGH	_EEi_UT_DataAreaBegin
			MOVWF	iEE_AddressH
; 
; inc write counter			
			MOVF	Addr_temp,w
			ADDLW	_EEi_WriteCounterRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	W_temp

			INCF	W_temp,f
			BNZ	UT_IncWriteCounterSkip

; update counter (to old location)
			MOVF	Addr_temp,w
			ADDLW	_EEi_WriteCounterRel
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write

; if counter ==0x00 then switch (copy) to the next EEPROM position
; read current values
; calculate absolute Address
			MOVLW	HIGH _EEi_UT_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_UT_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			CALL	VerifyEE_UT_Pointer
			MOVWF	temp
			ADDWF	WREG,W		; *2
			ADDWF	WREG,W		; *2
			ADDWF	temp,w
			ADDWF	temp,w		; total=*6
; now we have absolute address
			ADDLW	LOW	_EEi_UT_DataAreaBegin
			MOVWF	Addr_temp

			MOVLW	HIGH	_EEi_UT_DataAreaBegin
			MOVWF	iEE_AddressH
; Read UpTime
			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeHoursH_Rel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	UpTimeHoursH_Temp

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeHoursL_Rel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	UpTimeHoursL_Temp

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeMinutesRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	UpTimeMinutesTemp

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeSecondsRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	UpTimeSecondsTemp
; read WriteCounter
			MOVF	Addr_temp,w
			ADDLW	_EEi_WriteCounterRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	UT_WriteCounterTemp

; --- write values to the new EEPROM locations --- 

; calculate absolute Address
			MOVLW	HIGH _EEi_UT_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_UT_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read

			MOVWF	Addr_temp
			INCF	Addr_temp,f
			MOVLW	_UT_DataAreaLengthInBlocks
			SUBWF	Addr_temp,w		; roll over to 0x00
			BTFSC	STATUS,C
			CLRF	Addr_temp
			
			MOVF	Addr_temp,w	; pointer to the next location
			CALL	VerifyEE_UT_Pointer
			MOVWF	temp
			ADDWF	WREG,W		; *2
			ADDWF	WREG,W		; *2
			ADDWF	temp,w
			ADDWF	temp,w		; total=*6
; now we have absolute address of the new locations
			ADDLW	LOW	_EEi_UT_DataAreaBegin
			MOVWF	Addr_temp

			MOVLW	HIGH	_EEi_UT_DataAreaBegin
			MOVWF	iEE_AddressH
;
			MOVF	Addr_temp,w
			ADDLW	_EEi_WriteCounterRel
			MOVWF	iEE_AddressL
			MOVF	UT_WriteCounterTemp,w
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeHoursH_Rel
			MOVWF	iEE_AddressL
			MOVF	UpTimeHoursH_Temp,w
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeHoursL_Rel
			MOVWF	iEE_AddressL
			MOVF	UpTimeHoursL_Temp,w
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeMinutesRel
			MOVWF	iEE_AddressL
			MOVF	UpTimeMinutesTemp,w
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeSecondsRel
			MOVWF	iEE_AddressL
			MOVF	UpTimeSecondsTemp,w
			CALL	IntEE_Write

; update data pointer
			MOVLW	HIGH _EEi_UT_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_UT_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read

			MOVWF	Addr_temp
			INCF	Addr_temp,f
			MOVLW	_UT_DataAreaLengthInBlocks
			SUBWF	Addr_temp,w		; roll over to 0x00
			BTFSC	STATUS,C
			CLRF	Addr_temp

			MOVF	Addr_temp,w
			CALL	IntEE_Write
			BRA	UT_IncWriteCounterRet
UT_IncWriteCounterSkip:
; 
			MOVF	Addr_temp,w
			ADDLW	_EEi_WriteCounterRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	UT_WriteCounterTemp

			INCF	UT_WriteCounterTemp,w

			CALL	IntEE_Write
UT_IncWriteCounterRet:
			RETURN

;--------------------------------------------------------------------
; out: UpTimeHoursH,UpTimeHoursL,UpTimeMinutes,UpTimeSeconds
ReadUpTime:
; calculate absolute Address
			MOVLW	HIGH _EEi_UT_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_UT_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			CALL	VerifyEE_UT_Pointer
			MOVWF	temp
			ADDWF	WREG,W		; *2
			ADDWF	WREG,W		; *2
			ADDWF	temp,w
			ADDWF	temp,w
; now we have absolute address
			ADDLW	LOW	_EEi_UT_DataAreaBegin
			MOVWF	Addr_temp
;
			MOVLW	HIGH	_EEi_UT_DataAreaBegin
			MOVWF	iEE_AddressH
; Read data
			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeHoursH_Rel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	UpTimeHoursH

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeHoursL_Rel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	UpTimeHoursL

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeMinutesRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	UpTimeMinutes

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeSecondsRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	UpTimeSeconds


			RETURN

;--------------------------------------------------------------------
; in: UpTimeHoursH,UpTimeHoursL,UpTimeMinutes,UpTimeSeconds
WriteUpTime:
; calculate absolute Address
			MOVLW	HIGH _EEi_UT_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_UT_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			CALL	VerifyEE_UT_Pointer
			MOVWF	temp
			ADDWF	WREG,W		; *2
			ADDWF	WREG,W		; *2
			ADDWF	temp,w
			ADDWF	temp,w
; now we have absolute address
			ADDLW	LOW	_EEi_UT_DataAreaBegin
			MOVWF	Addr_temp
;
			MOVLW	HIGH	_EEi_UT_DataAreaBegin
			MOVWF	iEE_AddressH
; WRITE
			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeHoursH_Rel
			MOVWF	iEE_AddressL
			MOVF	UpTimeHoursH,w
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeHoursL_Rel
			MOVWF	iEE_AddressL
			MOVF	UpTimeHoursL,w
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeMinutesRel
			MOVWF	iEE_AddressL
			MOVF	UpTimeMinutes,w
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeSecondsRel
			MOVWF	iEE_AddressL
			MOVF	UpTimeSeconds,w
			CALL	IntEE_Write

			CALL	UT_IncWriteCounter

			RETURN
;--------------------------------------------------------------------
; in: 
ResetUpTime:
; calculate absolute Address
			MOVLW	HIGH _EEi_UT_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_UT_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			CALL	VerifyEE_UT_Pointer
			MOVWF	temp
			ADDWF	WREG,W		; *2
			ADDWF	WREG,W		; *2
			ADDWF	temp,w
			ADDWF	temp,w
; now we have absolute address
			ADDLW	LOW	_EEi_UT_DataAreaBegin
			MOVWF	Addr_temp
;
			MOVLW	HIGH	_EEi_UT_DataAreaBegin
			MOVWF	iEE_AddressH
; WRITE
			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeHoursH_Rel
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeHoursL_Rel
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeMinutesRel
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeSecondsRel
			MOVWF	iEE_AddressL
			MOVLW	0x00
			CALL	IntEE_Write

			CALL	UT_IncWriteCounter

			RETURN

#if 0
; NOT CURRENTLY USED
; use IncUpTimeCounter (inc in RAM) and WriteUpTime
;--------------------------------------------------------------------
IncUpTime:
; calculate absolute Address
			MOVLW	HIGH _EEi_UT_DataPointer
			MOVWF	iEE_AddressH
			MOVLW	LOW _EEi_UT_DataPointer
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			CALL	VerifyEE_UT_Pointer
			MOVWF	temp
			ADDWF	WREG,W		; *2
			ADDWF	WREG,W		; *2
			ADDWF	temp,w
			ADDWF	temp,w
; now we have absolute address
			ADDLW	LOW _EEi_UT_DataAreaBegin
			MOVWF	Addr_temp
;
			MOVLW	HIGH	_EEi_UT_DataAreaBegin
			MOVWF	iEE_AddressH
; Read
			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeSecondsRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	UpTimeSecondsTemp


			INCF	WREG,w
			SUBLW	D'60'
			BNZ	IncUpTime01
			CLRF	UpTimeSecondsTemp
; increnent minutes
			MOVF	UpTimeSecondsTemp,w
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeMinutesRel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	UpTimeMinutesTemp


			INCF	WREG,w
			SUBLW	D'60'
			BNZ	IncUpTime02
			CLRF	UpTimeMinutesTemp
; increnent hours L
			MOVF	UpTimeMinutesTemp,w	; 0x00
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeHoursL_Rel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	UpTimeHoursL_Temp


			INCF	WREG,w
			CALL	IntEE_Write
			INCF	UpTimeHoursL_Temp,w
			BNZ	IncUpTime03
; increnent hours H
;			INCF	UpTimeHoursL_Temp,w	; 0x00
			CALL	IntEE_Write

			MOVF	Addr_temp,w
			ADDLW	_EEi_UpTimeHoursH_Rel
			MOVWF	iEE_AddressL
			CALL	IntEE_Read
			MOVWF	UpTimeHoursH_Temp


			INCF	WREG,w
			CALL	IntEE_Write

			BRA	IncUpTimeC
IncUpTime03:
			INCF	UpTimeHoursL_Temp,w
			CALL	IntEE_Write
			BRA	IncUpTimeC
IncUpTime02:
			INCF	UpTimeMinutesTemp,w
			CALL	IntEE_Write
			BRA	IncUpTimeC
IncUpTime01:
			INCF	UpTimeSecondsTemp,w
			CALL	IntEE_Write
			BRA	IncUpTimeC

IncUpTimeC:
			CALL	UT_IncWriteCounter
IncUpTimeRet:
			RETURN
#endif

;--------------------------------------------------------------------
; in: WREG
VerifyEE_UT_Pointer:
			MOVWF	EE_temp
			MOVLW	_UT_DataAreaLengthInBlocks
			SUBWF	EE_temp,w
			BNC	VerifyEE_UT_PointerOk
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
			MOVLW	_EE_UT_PointerIsOutOfRangeError
			MOVWF	ErrorCode
			GOTO	CriticalErrorHalt
VerifyEE_UT_PointerOk:
			MOVF	EE_temp,w
			RETURN
#endif

