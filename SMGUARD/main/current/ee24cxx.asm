;--------------------------------------------------------------------
; External EEPROM configuration parameters

_EEe_ChecksumValue		EQU	0x5AA5

_EEe_ChecksumH			EQU	0x00
_EEe_ChecksumL			EQU	0x01

_EEe_DeviceID			EQU	0x10	; string
_EEe_ServiceCenterNumber 	EQU	0x20	; string
;_EEe_ReportNumber		EQU	0x30	; string
_EEe_ActivateOutput1		EQU	0x40	; string
_EEe_DeactivateOutput1		EQU	0x50	; string

_EEe_SMS_StringToArm		EQU	0x60
_EEe_SMS_StringToDisarm		EQU	0x70
_EEe_SMS_StringToClear		EQU	0x80
_EEe_SMS_StringToGetStatus	EQU	0x90
_EEe_SMS_StringArmed		EQU	0xA0
_EEe_SMS_StringDisarmed		EQU	0xB0

_EEe_ActivationDelay		EQU	0xC0	; byte

_EEe_NotifyOnActivationByButton	EQU	0xD0	; b
_EEe_NotifyOnActivationBySMS	EQU	0xD1	; b
_EEe_NumberOfCallsOnAlarm	EQU	0xD2	; byte
_EEe_TraceME_CommandsFlag	EQU	0xD3	; b
_EEe_TraceDebugMessagesFlag	EQU	0xD4	; b
_EEe_TraceME_Responses		EQU	0xD5	; b
_EEe_TraceME_ProcessChange	EQU	0xD6	; b
_EEe_TraceBatteryProcessChange	EQU	0xD7	; b
_EEe_TraceBatteryParameters	EQU	0xD8	; b
_EEe_NotifyOnLowBattery		EQU	0xD9	; b
_EEe_NotifyOnLowME_Battery	EQU	0xDA	; b
_EEe_NotifyOnLowTemperature	EQU	0xDB	; b
_EEe_NotifyOnHighTemperature	EQU	0xDC	; b
_EEe_NotifyOnPowerLoss		EQU	0xDD	; b
_EEe_NotifyOnPowerRestore	EQU	0xDE	; b

_EEe_BatteryLevelLow		EQU	0xDF	; byte
_EEe_BatteryLevelMinOk		EQU	0xE0	; byte
_EEe_ME_BatteryLevelLow		EQU	0xE1	; byte
_EEe_ME_BatteryLevelMinOk	EQU	0xE2	; byte
_EEe_TemperatureThresholdHigh	EQU	0xE3	; byte
_EEe_TemperatureThresholdLow	EQU	0xE4	; byte
_EEe_TemperatureDelta		EQU	0xE5	; byte
_EEe_PowerLossCountdown		EQU	0xE6	; byte
_EEe_PowerRestoreCountdown	EQU	0xE7	; byte

_EEe_UseOut0			EQU	0xE8	; b
_EEe_UseSensor0			EQU	0xE9	; b
_EEe_UseSensor1			EQU	0xEA	; b
_EEe_UseSensor2			EQU	0xEB	; b
_EEe_DoNotSendSMS		EQU	0xEC	; b
_EEe_Sensor0_ActiveLevel	EQU	0xED	; b
_EEe_Sensor1_ActiveLevel	EQU	0xEE	; b
_EEe_Sensor2_ActiveLevel	EQU	0xEF	; b

_EEe_Sensor0_AlarmDelay		EQU	0xF0	; byte

_EEe_AllowButtonDisarm		EQU	0xF1	; b

_EEe_ReportNumberToCall		EQU	0x100	; string

_EEe_Sensor0_Message		EQU	0x0110	; string
_EEe_Sensor1_Message		EQU	0x0120	; string
_EEe_Sensor2_Message		EQU	0x0130	; string

_EEe_ActivateOutput0		EQU	0x0140	; string
_EEe_DeactivateOutput0		EQU	0x0150	; string

_EEe_ActivateOutput2		EQU	0x0160	; string
_EEe_DeactivateOutput2		EQU	0x0170	; string

_EEe_ListenNumber		EQU	0x0190	; string
_EEe_SMS_StringAlarm		EQU	0x01A0	; not  used
_EEe_SMS_StringToDisable	EQU	0x01B0	; string
_EEe_SMS_StringToEnable		EQU	0x01C0	; string

;--------------------------------------------------------------------
#if CLOCK >D'7372800'
	ERROR	"Not supported clock"
#endif

#define EEPROM_24LC16	1
#define EE_SCL_PORT	PORTC
#define RAM_EE_SCL_PORT	LATC
#define EE_SDA_PORT	PORTC
#define EE_SDA_TRIS	TRISC
#define RAM_EE_SDA_PORT	LATC

;--------------------------------------------------------------------
; 24LC16 command set:
_EE_WRITE		EQU	B'10100000'
_EE_READ		EQU	B'10100001'

#if EEPROM_24LC16
; 16384bits/8=2048bytes
;_EE_MaxAddress	EQU	0xFF	; length in bytes
_EE_MaxAddress	EQU	0x7FF	; 
#endif

;--------------------------------------------------------------------
SetDataDirPICtoEE:
; set data bit for OUT (from the PIC)
			BCF	EE_SDA_TRIS,_EE_SDA
			RETURN

;--------------------------------------------------------------------
SetDataDirEEtoPIC:
; set data bit for IN (from the EE)
			BSF	EE_SDA_TRIS,_EE_SDA
			RETURN

;--------------------------------------------------------------------
; Generate START bit
EE_Start:
			CALL	SetDataDirPICtoEE
			CALL	EE_SetData
			CALL	EE_ResetClock

			CALL	EE_SetClock
			CALL	EE_ResetData		; data line goes low
							; during high clock
			CALL	EE_Delay
			CALL	EE_ResetClock

			RETURN

;--------------------------------------------------------------------
; Generate STOP bit
EE_Stop:
			CALL	SetDataDirPICtoEE
			CALL	EE_ResetData
			CALL	EE_SetClock
			CALL	EE_SetData		; data line goes high
							; during high clock
			CALL	EE_Delay
			CALL	EE_ResetClock

			RETURN
;--------------------------------------------------------------------
; Max. frequency is 400kHz @ 5V, 100kHz @ 2.7V
EE_Delay:
#if CLOCK>D'7372800'
	ERROR	"Unsupported Clock value"
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
#endif
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressL, EE_AddressH
; out: EE_Data
ExtEE_Read:
;ReadByteFromEE:
			CALL	EE_Start	; start bit

		MOVFF	EE_AddressH,WREG
		ADDWF	WREG,w
#if EEPROM_24LC16
			ANDLW	0x07<<1
#else
	ERROR	"Not supported"
#endif
			IORLW	_EE_WRITE	; "DUMMY WRITE"
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send 8-bit (8 bits are valid) of address
			MOVFF	EE_AddressL,WREG
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	EE_Start	; start bit

		MOVFF	EE_AddressH,WREG
		ADDWF	WREG,w
#if EEPROM_24LC16
			ANDLW	0x07<<1
#else
	ERROR	"Not supported"
#endif
		IORLW	_EE_READ	; READ
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	GetEE_Data8
			CALL	CheckEE_Ack	; there's no ACK this time
			CALL	EE_Stop		; stop bit
			MOVFF	EE_Data,WREG
			MOVF	WREG,f		; update zero flag
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressL, EE_AddressH
; in: EE_Data
; out: zero flag is clear if error (data not verified)
;WriteByteToEE:
ExtEE_Write:
		MOVFF	WREG,EE_Data
			CALL	EE_Start	; start bit

		MOVFF	EE_AddressH,WREG
		ADDWF	WREG,w
#if EEPROM_24LC16
		ANDLW	0x07<<1
#else
	ERROR	"Not supported"
#endif
		IORLW	_EE_WRITE	; write
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send 8-bit (8 bits are valid) of address
			MOVFF	EE_AddressL,WREG
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

;			CALL	EE_Start	; start bit

; send data
			MOVFF	EE_Data,WREG
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	EE_Stop		; stop bit
#if 1
; Polling procedure to check if WRITE command is finished
; polling for a low ACK bit
			MOVLW	D'40'*4
			MOVFF	WREG,PollCounter
Polling:
			CALL	EE_Start	; start bit

			MOVFF	EE_AddressH,WREG
			ADDWF	WREG,w
#if EEPROM_24LC16
			ANDLW	0x07<<1
#else
	ERROR	"Not supported"
#endif
			IORLW	_EE_WRITE	; "DUMMY WRITE"
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSC	STATUS,Z
			GOTO	PollingOk

			MOVFF	PollCounter,WREG
			DECF	WREG,W
			MOVFF	WREG,PollCounter
			BNZ	Polling
			GOTO	EE_PollingError
PollingOk:
; Testing shows that PollCounter value is D'37' here

#endif
			MOVFF	EE_Data,WREG
#if 1
; Verification
			MOVFF	WREG,PollCounter	; remember source data
			CALL	ExtEE_Read
			MOVFF	EE_Data,temp
			MOVFF	PollCounter,WREG
			SUBWF	temp,f
#endif
			MOVFF	EE_Data,WREG
			RETURN

;--------------------------------------------------------------------
EE_PollingError:
			MOVLW	_ExtEE_PollingError
			GOTO	CriticalErrorReboot
;--------------------------------------------------------------------
EE_NoAckError:
			MOVLW	_ExtEE_NoAckError
			GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
; out: zero flag is set if OK
CheckEE_Ack:
			BCF	Flag,_Success
			CALL	SetDataDirEEtoPIC
			CALL	EE_SetData

			CALL	EE_SetClock
			BTFSS	EE_SDA_PORT,_EE_SDA
			BSF	Flag,_Success
			CALL	EE_ResetClock
			CALL	SetDataDirPICtoEE
			BTFSC	Flag,_Success
			GOTO	ReturnZero
CheckEE_AckNone:
			BCF	STATUS,Z	; reset zero flag
			RETLW	0x01
;--------------------------------------------------------------------
ReturnZero:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; in: W=command
; 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendEE_Command:
			MOVWF	EE_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendEE_Cmd01:
			BTFSS	EE_Command,7
			CALL	EE_ResetData
			BTFSC	EE_Command,7
			CALL	EE_SetData
			RLCF	EE_Command,f
			CALL	EE_SetClock
			CALL	EE_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendEE_Cmd01
			RETURN

;--------------------------------------------------------------------
; out: EE_Data
GetEE_Data8:
			CALL	SetDataDirEEtoPIC
			CALL	EE_SetData
; get bits 0..7
			MOVLW	0x08
			MOVWF	ByteCounter
			MOVLW	0x00
			MOVFF	WREG,EE_Data
GetEE_Data8a:
			BCF	STATUS,C
			MOVFF	EE_Data,WREG
			RLCF	WREG,w
			MOVFF	WREG,EE_Data

			CALL	EE_SetClock

			MOVFF	EE_Data,WREG
			BTFSC	EE_SDA_PORT,_EE_SDA	; 
			BSF	WREG,0
			MOVFF	WREG,EE_Data

			CALL	EE_ResetClock

			DECFSZ	ByteCounter,f
			GOTO	GetEE_Data8a
			GOTO	SetDataDirPICtoEE

;--------------------------------------------------------------------
EE_SetData:
			BSF	RAM_EE_SDA_PORT,_EE_SDA
			MOVF	RAM_EE_SDA_PORT,w
			MOVWF	EE_SDA_PORT
			RETURN
;--------------------------------------------------------------------
EE_ResetData:
			BCF	RAM_EE_SDA_PORT,_EE_SDA
			MOVF	RAM_EE_SDA_PORT,w
			MOVWF	EE_SDA_PORT
			RETURN
;--------------------------------------------------------------------
EE_SetClock:
			BSF	RAM_EE_SCL_PORT,_EE_SCL
			MOVF	RAM_EE_SCL_PORT,w
			MOVWF	EE_SCL_PORT
			GOTO	EE_Delay

;--------------------------------------------------------------------
EE_ResetClock:
			BCF	RAM_EE_SCL_PORT,_EE_SCL
			MOVF	RAM_EE_SCL_PORT,w
			MOVWF	EE_SCL_PORT
			GOTO	EE_Delay
