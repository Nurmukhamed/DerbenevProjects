;--------------------------------------------------------------------
; PIC internal EEPROM data map (256 bytes)

_EEi_ChecksumValue		EQU	0x5AA5

_EEi_ChecksumH			EQU	0x00
_EEi_ChecksumL			EQU	0x01

_EEi_DeviceID			EQU	0x10
_EEi_ServiceCenterNumber 	EQU	0x20
_EEi_ReportNumber		EQU	0x30
_EEi_ActivateOutput1		EQU	0x40
_EEi_DeactivateOutput1		EQU	0x50
_EEi_NotifyOnActivationByButton	EQU	0x60	; b
_EEi_NotifyOnActivationBySMS	EQU	0x61	; b
_EEi_SMS_StringToArm		EQU	0x70
_EEi_SMS_StringToDisarm		EQU	0x80
_EEi_SMS_StringToClear		EQU	0x90
_EEi_SMS_StringToGetStatus	EQU	0xA0

;--------------------------------------------------------------------
EE_Init:
; select data EEPROM memory
				BCF	EECON1,EEPGD
; Access FLASH Program or Data EEPROM memory
				BCF	EECON1,CFGS
; Inhibit write
				BCF	EECON1,WREN
				RETURN
;--------------------------------------------------------------------
; in: EE_Address, EE_Data
; for PIC16F873, looks like works on 16f870 as well
EE_Write:
			MOVFF	EE_Address,WREG
			MOVWF	EEADR
			MOVFF	EE_Data,WREG
			MOVWF	EEDATA
; write procedure
			BCF	EECON1,EEPGD	; select DATA memory
			BCF	EECON1,CFGS	; Access program FLASH or Data EEPROM memory
			BSF	EECON1,WREN	; enable write

			BCF	INTCON,GIE	; disable int
			MOVLW	0x55
			MOVWF	EECON2
			MOVLW	0xAA
			MOVWF	EECON2
			BSF	EECON1,WR
			BSF	INTCON,GIE	; enable int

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
			RETURN

;--------------------------------------------------------------------
; in: EE_Address,EE_Data
; out: EE_Data, w
EE_Read:
			MOVFF	EE_Address,WREG
			MOVWF	EEADR
			BCF	EECON1,EEPGD	; point to DATA memory
			BCF	EECON1,CFGS	; Access program FLASH or Data EEPROM memory
			BSF	EECON1,RD
			MOVFF	EEDATA,WREG
			MOVFF	WREG,EE_Data
			RETURN
;--------------------------------------------------------------------
