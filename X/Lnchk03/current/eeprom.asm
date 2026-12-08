
; EEPROM parameters

; Type (0x00 = boolean (Y/N), 0x01= byte, 0x02=integer (word),
;  0x03=string (zero-terminated))
; Length (max) of data
; Pointer to EEPROM
#define	TYPE_BOOLEAN	0x00
#define TYPE_BYTE	0x01
#define TYPE_WORD	0x02
#define TYPE_STRING	0x03

; 0x00=internal, 0x01=external
#define EE_INT	0x00
#define EE_EXT	0x01

;--------------------------------------------------------------------
; Internal EEPROM configuration parameters

;_EEi_ChecksumValue		EQU	0x5AA5
_EEi_Password			EQU	0x10
_EEi_NumberOfRings		EQU	0x20
_EEi_DeviceID			EQU	0x30	; string
	


; used routines:
; DisableInterrupts, EnableInterrupts
;--------------------------------------------------------------------
; PIC internal EEPROM data map (256 bytes)

;--------------------------------------------------------------------
IntEE_Init:
; select data EEPROM memory
				BCF	EECON1,EEPGD
; Access FLASH Program or Data EEPROM memory
				BCF	EECON1,CFGS
; Inhibit write
				BCF	EECON1,WREN
				RETURN
;--------------------------------------------------------------------
ExtEE_Write:
			BRA	 IntEE_Write
;--------------------------------------------------------------------
; in: iEE_Address, 
; W: data to write
IntEE_Write:
		MOVFF	WREG,EE_Data
			MOVFF	iEE_Address,WREG
			MOVWF	EEADR
			MOVFF	EE_Data,WREG
			MOVWF	EEDATA
; write procedure
			BCF	EECON1,EEPGD	; select DATA memory
			BCF	EECON1,CFGS	; Access program FLASH or Data EEPROM memory
			BSF	EECON1,WREN	; enable write

;			CALL	DisableInterrupts	; disable int
			MOVLW	0x55
			MOVWF	EECON2
			MOVLW	0xAA
			MOVWF	EECON2
			BSF	EECON1,WR
;			CALL	EnableInterrupts	; enable int

; wait for WRITE to complete
EE_WriteW:
			CLRWDT
			BTFSC	EECON1,WR	; check if write complete
			GOTO	EE_WriteW
;			BTFSS	PIR2,EEIF
;			GOTO	EE_WriteW
; clear interrupt flag
			BCF	PIR2,EEIF
			BCF	EECON1,WREN	; disable write
			MOVFF	EE_Data,WREG
			RETURN

;--------------------------------------------------------------------
ExtEE_Read:
			BRA	IntEE_Read
;--------------------------------------------------------------------
; in: iEE_Address,EE_Data
; out: EE_Data, w
IntEE_Read:
			MOVFF	iEE_Address,WREG
			MOVWF	EEADR
			BCF	EECON1,EEPGD	; point to DATA memory
			BCF	EECON1,CFGS	; Access program FLASH or Data EEPROM memory
			BSF	EECON1,RD
			MOVF	EEDATA,w
			MOVFF	WREG,EE_Data
			RETURN
;--------------------------------------------------------------------
