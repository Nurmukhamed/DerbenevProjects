; Date: 18-Dec-2001 Rev.A
;------- Project 'ROHM BR9020, 9040, 9080 programmer' -------
; Status: initial

#define CLOCK	D'3276800'

#define VERSION_STRING1	'1'
#define VERSION_STRING2	'.'
#define VERSION_STRING3	'0'
#define VERSION_STRING4	'0'

; for serial communications

#define T_TX_INVERTED	1
#define T_RX_INVERTED	1

#define PARITY	0

#define VERIFY	1

			TITLE	"PROJECT"
			LIST P=16F877
#include <p16F877.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _WRT_ENABLE_ON & _LVP_OFF & _DEBUG_OFF & _CPD_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0x0000

			CLRF	PCLATH
			GOTO	Start		; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
	
			CALL	PowerOnInit

;--------------------------------------------------------------------
MainCycle:
			CALL	Init
			CALL	ShowStartMessage
MainCycle0:
			CALL	ShowMenu

			CALL	YellowLEDon
			CALL	Selection
			SUBLW	_ESC
			BTFSC	STATUS,Z
			GOTO	MainCycle
			
			CALL	YellowLEDoff
			GOTO	MainCycle0


;--------------------------------------------------------------------
; BR9010 command set:
_EE_READ		EQU	B'10101000'
_EE_WRITE		EQU	B'10100100'	;
_EE_EWEN		EQU	B'10100011'	; Erase/Write Enabled
_EE_EWDS		EQU	B'10100000'	; Erase/Write Disable
;--------------------------------------------------------------------

; BR9040 EEPROM Read
; 256x16=4096bit=512bytes
; out: Data Sent to terminal

EE_ReadAllData:
			CLRF	EE_AddressH
			CLRF	EE_AddressL

			CALL	EE_DisableWC

			CALL	EE_ResetClock
EE_ReadAllData01:
			CALL	ReadWordFromEE
; send data to terminal
			MOVF	EE_DataH,w
			CALL	T_SendChar
			MOVF	EE_DataL,w
			CALL	T_SendChar
; check for address
; compare higher bytes
			MOVF	EE_MaxAddressH,w
			SUBWF	EE_AddressH,w
			BTFSS	STATUS,Z
			GOTO	EE_ReadAllData02
; compare lower bytes
			MOVF	EE_MaxAddressL,w
			SUBWF	EE_AddressL,w
			BTFSS	STATUS,Z
			GOTO	EE_ReadAllData02
; maximum address has been reached
			GOTO	EE_ReadAllDataRet
; increment address
EE_ReadAllData02:
			INCF	EE_AddressL,f
			BTFSC	STATUS,Z
			INCF	EE_AddressH,f
			GOTO	EE_ReadAllData01	; continue to process next address
EE_ReadAllDataRet:
;	CALL	EE_DeselectChip
			RETURN

;--------------------------------------------------------------------
; BR9040 EEPROM Erase All Data
; 256x16=4098bit=512bytes
EE_EraseAllData:
			CLRF	EE_AddressH
			CLRF	EE_AddressL

			CALL	EE_DisableWC
			CALL	EE_ResetClock

; Enable Write
			CALL	EE_EnableWrite
;
EE_EraseAllData01:
			MOVLW	0xFF
			MOVWF	EE_DataH
			MOVWF	EE_DataL
; call T_SendChar
; call T_SendChar
			CALL	WriteWordToEE
			BTFSC	STATUS,Z
			GOTO	EE_EraseAllData_Err

; check for address
; compare higher bytes
			MOVF	EE_MaxAddressH,w
			SUBWF	EE_AddressH,w
			BTFSS	STATUS,Z
			GOTO	EE_EraseAllData02
; compare lower bytes
			MOVF	EE_MaxAddressL,w
			SUBWF	EE_AddressL,w
			BTFSS	STATUS,Z
			GOTO	EE_EraseAllData02
; maximum address has been reached
			GOTO	EE_EraseAllDataRet
; increment address
EE_EraseAllData02:
			INCF	EE_AddressL,f
			BTFSC	STATUS,Z
			INCF	EE_AddressH,f
			GOTO	EE_EraseAllData01	; continue to process next address
EE_EraseAllDataRet:
	CALL	EE_DeselectChip
			RETURN
EE_EraseAllData_Err:
			CALL	ShowWriteErrorMessage
			RETURN

;--------------------------------------------------------------------
; Write data to BR90xx(10,20,40)
; in: Address: EE_AddressH(not used), EE_AddressL
; in: Data: EE_DataH, EE_DataL
; out: Zero flag is set if timeout (write error)
WriteWordToEE:
			CALL	EE_EnableWC

			CALL	EE_SelectChip

; check device type
			MOVLW	_BR9080
			SUBWF	DeviceType,w
			BTFSS	STATUS,Z
			GOTO	WriteWordToEE_01
; BR9080
			MOVLW	_EE_WRITE
			CALL	SendEE_Command80
; send 8-bit (8 bits are valid) of address
			MOVF	EE_AddressL,w
			CALL	SendEE_Address

; send bit 8 of address (9080 only)
			BTFSS	EE_AddressH,0
			CALL	EE_ResetData
			BTFSC	EE_AddressH,0
			CALL	EE_SetData
			CALL	EE_SetClock
			CALL	EE_ResetClock
			GOTO	WriteWordToEE_99
; other types (9010, 9020, 9040)
WriteWordToEE_01:
			MOVLW	_EE_WRITE
			CALL	SendEE_Command
; send 8-bit (8 bits are valid) of address
			MOVF	EE_AddressL,w
			CALL	SendEE_Address

			GOTO	WriteWordToEE_99
WriteWordToEE_99:
; send data L
			MOVF	EE_DataL,w
			CALL	SendEE_Data
; send data H
			MOVF	EE_DataH,w
			CALL	SendEE_Data

; if BR9010 then wait for WRITE to complete (15ms)
			MOVLW	_BR9010
			SUBWF	DeviceType,w
			BTFSS	STATUS,Z
			GOTO	WriteWordToEE_50

			CALL	Delay10ms
			CALL	Delay10ms
			GOTO	WriteWordToEE01b
; wait for WRITE to be complete for BR9020,9040,9080
WriteWordToEE_50:

; Wait for write to complete
			CALL	SetWriteTimeout
			CALL	ClearElapsedTime
WriteWordToEE01a:
#if 1
			BTFSC	PORTD,_EE_RDY	; 
#else
			CALL	GetEE_State
			BTFSS	STATUS,Z
#endif
			GOTO	WriteWordToEE01b
; write in process
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	WriteWordToEE01a
; In ElapsedTime>Timeout then we're here
; Write error
			GOTO	WriteWordToEE_Err
; write completed
WriteWordToEE01b:
			CALL	EE_DisableWC

			CALL	EE_DeselectChip
; result is OK
			MOVLW	0x01	; reset zero flag
			IORLW	0x00
			RETURN
WriteWordToEE_Err:
			ANDLW	0x00
			RETURN

;--------------------------------------------------------------------
EE_EnableWrite:
; Enable Write for BR90xx
#if 0
;			BCF	RAMportD,_EE_NOT_CS
;			MOVF	RAMportD,w
;			MOVWF	PORTD
#else
			CALL	EE_SelectChip
#endif
			MOVLW	_EE_EWEN
			CALL	SendEE_Command
; required to complete cycle (no valid data to read)
;;			CALL	GetEE_Data16
		MOVLW	0x00
		CALL	SendEE_Command
#if 0
;			BSF	RAMportD,_EE_NOT_CS
;			MOVF	RAMportD,w
;			MOVWF	PORTD
#else
			CALL	EE_DeselectChip
#endif
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressH (not used), EE_AddressL
; out: EE_DataH, EE_DataL
ReadWordFromEE:
; check for BR9010..9040
			MOVLW	_BR9010
			SUBWF	DeviceType,w
			BTFSC	STATUS,Z
			GOTO	ReadWordFromEE01
			MOVLW	_BR9020
			SUBWF	DeviceType,w
			BTFSC	STATUS,Z
			GOTO	ReadWordFromEE01
			MOVLW	_BR9040
			SUBWF	DeviceType,w
			BTFSC	STATUS,Z
			GOTO	ReadWordFromEE01
			MOVLW	_BR9080
			SUBWF	DeviceType,w
			BTFSC	STATUS,Z
			GOTO	ReadWordFromEE02
			GOTO	DeviceTypeError
; for BR9010..9040
ReadWordFromEE01:
			CALL	EE_SelectChip
			MOVLW	_EE_READ
			CALL	SendEE_Command
; send 8-bit (8 bits are valid) of address
			MOVF	EE_AddressL,w
			CALL	SendEE_Address

			CALL	GetEE_Data16
			CALL	EE_DeselectChip
			RETURN
; for BR9080
ReadWordFromEE02:
			CALL	EE_SelectChip
			MOVLW	_EE_READ
			CALL	SendEE_Command80
; send 8-bit (8 bits are valid) of address
			MOVF	EE_AddressL,w
			CALL	SendEE_Address

; send bit 8 of address (9080 only)
			BTFSS	EE_AddressH,0
			CALL	EE_ResetData
			BTFSC	EE_AddressH,0
			CALL	EE_SetData
			CALL	EE_SetClock
			CALL	EE_ResetClock

			CALL	GetEE_Data16
			CALL	EE_DeselectChip
			RETURN

;--------------------------------------------------------------------
; in: W=data
; all 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendEE_Data:
			MOVWF	EE_Command
			MOVLW	0x08
			MOVWF	ByteCounter
			GOTO	SendEE_Cmd01

;--------------------------------------------------------------------
; in: W=command
; all 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendEE_Command:
			MOVWF	EE_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendEE_Cmd01:
#if 1
			BTFSS	EE_Command,7
			CALL	EE_ResetData
			BTFSC	EE_Command,7
			CALL	EE_SetData
#else
		BCF	RAMportD,_EE_DI
		BTFSC	EE_Command,7
		BSF	RAMportD,_EE_DI

		MOVF	RAMportD,w
		MOVWF	PORTD
#endif
			RLF	EE_Command,f
#if 1
			CALL	EE_SetClock
			CALL	EE_ResetClock
#else
		BCF	RAMportD,_EE_NOT_SK
		MOVF	RAMportD,w
		MOVWF	PORTD
		BSF	RAMportD,_EE_NOT_SK
		MOVF	RAMportD,w
		MOVWF	PORTD
#endif
			DECFSZ	ByteCounter,f
			GOTO	SendEE_Cmd01
			RETURN

;--------------------------------------------------------------------
; in: W=command
; all 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendEE_Command80:
			MOVWF	EE_Command
			MOVLW	0x07

			MOVWF	ByteCounter
SendEE_Cmd01a:
#if 1
			BTFSS	EE_Command,7
			CALL	EE_ResetData
			BTFSC	EE_Command,7
			CALL	EE_SetData
#else
		BCF	RAMportD,_EE_DI
		BTFSC	EE_Command,7
		BSF	RAMportD,_EE_DI

		MOVF	RAMportD,w
		MOVWF	PORTD
#endif

			RLF	EE_Command,f
#if 1
			CALL	EE_SetClock
			CALL	EE_ResetClock
#else
		BCF	RAMportD,_EE_NOT_SK
		MOVF	RAMportD,w
		MOVWF	PORTD
		BSF	RAMportD,_EE_NOT_SK
		MOVF	RAMportD,w
		MOVWF	PORTD
#endif
			DECFSZ	ByteCounter,f
			GOTO	SendEE_Cmd01a
			RETURN

;--------------------------------------------------------------------
SendEE_Address:
			MOVWF	EE_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendEE_Addr01:
#if 1
			BTFSS	EE_Command,0
			CALL	EE_ResetData
			BTFSC	EE_Command,0
			CALL	EE_SetData
#else
		BCF	RAMportD,_EE_DI
		BTFSC	EE_Command,0
		BSF	RAMportD,_EE_DI

		MOVF	RAMportD,w
		MOVWF	PORTD
#endif
			RRF	EE_Command,f
#if 1
			CALL	EE_SetClock
			CALL	EE_ResetClock
#else
		BCF	RAMportD,_EE_NOT_SK
		MOVF	RAMportD,w
		MOVWF	PORTD
		BSF	RAMportD,_EE_NOT_SK
		MOVF	RAMportD,w
		MOVWF	PORTD
#endif
			DECFSZ	ByteCounter,f
			GOTO	SendEE_Addr01
			RETURN

;--------------------------------------------------------------------
; out: EE_DataH, EE_DataL
GetEE_Data16:
; get bits 0..7
			CLRF	EE_DataL
			MOVLW	0x08
			MOVWF	ByteCounter
GetEE_Data16a:
			BCF	STATUS,C
			RLF	EE_DataL,f

#if 0
			BCF	RAMportD,_EE_NOT_SK
			MOVF	RAMportD,w
			MOVWF	PORTD
;			CALL	EE_SetClock

			BTFSC	PORTD,_EE_DO	; 
			BSF	EE_DataL,0

;			CALL	EE_ResetClock
			BSF	RAMportD,_EE_NOT_SK
			MOVF	RAMportD,w
			MOVWF	PORTD
#else
			CALL	EE_SetClock
			CALL	EE_ResetClock

			BTFSC	PORTD,_EE_DO	; 
			BSF	EE_DataL,0
#endif
			DECFSZ	ByteCounter,f
			GOTO	GetEE_Data16a

; get bits 8..15
			CLRF	EE_DataH
			MOVLW	0x08
			MOVWF	ByteCounter
GetEE_Data16b:
			BCF	STATUS,C
			RLF	EE_DataH,f

;			BCF	RAMportD,_EE_NOT_SK
;			MOVF	RAMportD,w
;			MOVWF	PORTD
			CALL	EE_SetClock

			BTFSC	PORTD,_EE_DO	; 
			BSF	EE_DataH,0

;			BSF	RAMportD,_EE_NOT_SK
;			MOVF	RAMportD,w
;			MOVWF	PORTD
			CALL	EE_ResetClock

			DECFSZ	ByteCounter,f
			GOTO	GetEE_Data16b
			RETURN

;--------------------------------------------------------------------
; Maximum allowed time to write to EEPROM
_WriteTimeout		EQU	0x7FFF

;--------------------------------------------------------------------
; Get BR9040 state
; out:
; W=0x01  - device is READY
; W=0x00  - device is BUSY
GetEE_State:
			MOVLW	0x00
			BTFSC	PORTD,_EE_RDY	; 
			ADDLW	0x01
			IORLW	0x00		; update zero flag
			RETURN

;====================================================================
; Pin voltage procedures for ROHM BR9040 EEPROM
;--------------------------------------------------------------------
EE_SelectChip:
			BCF	RAMportD,_EE_NOT_CS
			GOTO	UpdatePortD
;--------------------------------------------------------------------
EE_DeselectChip:
			BSF	RAMportD,_EE_NOT_CS
			GOTO	UpdatePortD
;--------------------------------------------------------------------
EE_SetData:
			BSF	RAMportD,_EE_DI
			GOTO	UpdatePortD
;--------------------------------------------------------------------
EE_ResetData:
			BCF	RAMportD,_EE_DI
			GOTO	UpdatePortD
;--------------------------------------------------------------------
EE_SetClock:
			BCF	RAMportD,_EE_NOT_SK
			GOTO	UpdatePortD

;--------------------------------------------------------------------
EE_ResetClock:
			BSF	RAMportD,_EE_NOT_SK
			GOTO	UpdatePortD
;--------------------------------------------------------------------
EE_EnableWC:
			BCF	RAMportD,_EE_NOT_WC
			GOTO	UpdatePortD
;--------------------------------------------------------------------
EE_DisableWC:
			BSF	RAMportD,_EE_NOT_WC
			GOTO	UpdatePortD
;--------------------------------------------------------------------

;--------------------------------------------------------------------
DeviceTypeError:
			MOVLW	_DeviceTypeError
			GOTO	CriticalError

;--------------------------------------------------------------------
ShowCR_LF:
			MOVLW	_CR
			CALL	T_SendChar
			MOVLW	_LF
			CALL	T_SendChar
			RETURN

;--------------------------------------------------------------------
Test01:
			CALL	T_GetChar
			CALL	T_SendChar
			RETURN

;--------------------------------------------------------------------
Selection:
			CALL	GreenLEDoff
			CALL	T_GetChar
;			MOVWF	RX_TempChar

			MOVF	RX_TempChar,w
			SUBLW	'1'
			BTFSC	STATUS,Z
			GOTO	SelectDeviceType

			MOVF	RX_TempChar,w
			SUBLW	'2'
			BTFSC	STATUS,Z
			GOTO	SelectStorageIC

			MOVF	RX_TempChar,w
			SUBLW	'3'
			BTFSC	STATUS,Z
			GOTO	CopyDeviceDataToTerminal

			MOVF	RX_TempChar,w
			SUBLW	'4'
			BTFSC	STATUS,Z
			GOTO	ReadDeviceData

			MOVF	RX_TempChar,w
			SUBLW	'5'
			BTFSC	STATUS,Z
			GOTO	CopyStorageIC_ToBR90xx

			MOVF	RX_TempChar,w
			SUBLW	'6'
			BTFSC	STATUS,Z
			GOTO	CopyStorageIC_ToTerminal

			MOVF	RX_TempChar,w
			SUBLW	'7'
			BTFSC	STATUS,Z
			GOTO	EraseBR90xx

			MOVF	RX_TempChar,w
			SUBLW	'8'
			BTFSC	STATUS,Z
			GOTO	Erase25256

			MOVF	RX_TempChar,w
			SUBLW	'0'
			BTFSC	STATUS,Z
			GOTO	Test

			MOVF	RX_TempChar,w
			RETURN

;--------------------------------------------------------------------
Test:
			CALL	Power3V_On

			CLRF	EE_AddressH
			CLRF	EE_AddressL

			CALL	EE_DisableWC
			CALL	EE_ResetClock

			CALL	EE_EnableWrite

			MOVLW	0x23
			MOVWF	EE_DataH
			MOVLW	0xBC
			MOVWF	EE_DataL
			CALL	WriteWordToEE

			CALL	Power3V_Off
			RETURN
;--------------------------------------------------------------------
CopyStorageIC_ToBR90xx:
			CALL	GetAreaNumber
			BTFSC	STATUS,Z
			GOTO	CopyStorageIC_ToBR90xxRet

			CALL	Power3V_On
			CALL	GreenLEDon

			CALL	CopyERtoEE

			CALL	GreenLEDoff
			CALL	Power3V_On
CopyStorageIC_ToBR90xxRet:
			RETURN

;--------------------------------------------------------------------
CopyStorageIC_ToTerminal:
; display storage IC number
			CALL	ShowStorageIC_NumberMessage
			MOVLW	'0'
			ADDWF	StorageIC,w
			CALL	T_SendChar
			CALL	ShowCR_LF

			CALL	ShowPressKeyMessage
			CALL	T_GetChar
			SUBLW	_ESC
			BTFSC	STATUS,Z
			GOTO	CopyStorageIC_ToTerminalRet
; 
			CALL	Power3V_On
			CALL	GreenLEDon
			CALL	ER_ReadAllData
			CALL	GreenLEDoff
			CALL	Power3V_Off

			CALL	T_GetChar
CopyStorageIC_ToTerminalRet:
			RETURN

;--------------------------------------------------------------------
CopyDeviceDataToTerminal:
; if no device selected 
			MOVLW	_NotSelected
			SUBWF	DeviceType,w
			BTFSC	STATUS,Z
			GOTO	ShowDeviceNotSelectedMessage

; if no device selected 
			MOVLW	_NotSelected
			SUBWF	DeviceType,w
			BTFSC	STATUS,Z
			GOTO	ShowDeviceNotSelectedMessage
			
			CALL	ShowPressKeyMessage
			CALL	T_GetChar
			SUBLW	_ESC
			BTFSC	STATUS,Z
			GOTO	CopyDeviceDataToTerminalRet
; 
			CALL	Power3V_On
			CALL	GreenLEDon

			CALL	EE_ReadAllData

			CALL	GreenLEDoff
			CALL	Power3V_Off

			CALL	T_GetChar
CopyDeviceDataToTerminalRet:
			RETURN

;--------------------------------------------------------------------
ShowStorageIC_NumberMessage:
			MOVLW	HIGH	StorageIC_NumberMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	StorageIC_NumberMessage
			MOVWF	DataSetAddrL
			MOVLW	_StorageIC_NumberMessageLength
			MOVWF	DataSetLength

			CALL	SendDataSerial
			RETURN

;--------------------------------------------------------------------
ShowDeviceNotSelectedMessage:
			MOVLW	HIGH	DeviceNotSelectedMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	DeviceNotSelectedMessage
			MOVWF	DataSetAddrL
			MOVLW	_DeviceNotSelectedMessageLength
			MOVWF	DataSetLength

			CALL	SendDataSerial
			RETURN

;--------------------------------------------------------------------
ShowPressKeyMessage:
			MOVLW	HIGH	PressKeyMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	PressKeyMessage
			MOVWF	DataSetAddrL
			MOVLW	_PressKeyMessageLength
			MOVWF	DataSetLength

			CALL	SendDataSerial
			RETURN

;--------------------------------------------------------------------
ShowStartMessage:
			MOVLW	HIGH	StartMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	StartMessage
			MOVWF	DataSetAddrL
			MOVLW	_StartMessageLength
			MOVWF	DataSetLength

			CALL	SendDataSerial
			RETURN

;--------------------------------------------------------------------
DisplayDeviceType:
			MOVLW	HIGH	DeviceTypeMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	DeviceTypeMessage
			MOVWF	DataSetAddrL
			MOVLW	_DeviceTypeMessageLength
			MOVWF	DataSetLength

			CALL	SendDataSerial
; check for BR9010
			MOVLW	_BR9010
			SUBWF	DeviceType,w
			BTFSS	STATUS,Z
			GOTO	DisplayDeviceType01

			MOVLW	HIGH	Device00_Message
			MOVWF	DataSetAddrH
			MOVLW	LOW	Device00_Message
			MOVWF	DataSetAddrL
			MOVLW	_Device00_MessageLength
			MOVWF	DataSetLength

			GOTO 	DisplayDeviceType99
DisplayDeviceType01:
; check for BR9020
			MOVLW	_BR9020
			SUBWF	DeviceType,w
			BTFSS	STATUS,Z
			GOTO	DisplayDeviceType02

			MOVLW	HIGH	Device01_Message
			MOVWF	DataSetAddrH
			MOVLW	LOW	Device01_Message
			MOVWF	DataSetAddrL
			MOVLW	_Device01_MessageLength
			MOVWF	DataSetLength

			GOTO 	DisplayDeviceType99
DisplayDeviceType02:
; check for BR9040
			MOVLW	_BR9040
			SUBWF	DeviceType,w
			BTFSS	STATUS,Z
			GOTO	DisplayDeviceType03

			MOVLW	HIGH	Device02_Message
			MOVWF	DataSetAddrH
			MOVLW	LOW	Device02_Message
			MOVWF	DataSetAddrL
			MOVLW	_Device02_MessageLength
			MOVWF	DataSetLength

			GOTO 	DisplayDeviceType99
DisplayDeviceType03:
; check for BR9080
			MOVLW	_BR9080
			SUBWF	DeviceType,w
			BTFSS	STATUS,Z
			GOTO	DisplayDeviceType04

			MOVLW	HIGH	Device03_Message
			MOVWF	DataSetAddrH
			MOVLW	LOW	Device03_Message
			MOVWF	DataSetAddrL
			MOVLW	_Device03_MessageLength
			MOVWF	DataSetLength

			GOTO 	DisplayDeviceType99
DisplayDeviceType04:
			CALL	ShowDeviceNotSelectedMessage

			GOTO	DisplayDeviceTypeRet
DisplayDeviceType99:
			CALL	SendDataSerial
			CALL	ShowCR_LF
DisplayDeviceTypeRet:
			RETURN

;--------------------------------------------------------------------
SelectDeviceType:
			CALL	ShowSelectDeviceMenu
			CALL	T_GetChar
			MOVWF	TempChar
; 
			MOVLW	_Sel_BR9010
			SUBWF	TempChar,w
			MOVLW	_BR9010
			BTFSC	STATUS,Z
			GOTO	SelectDeviceTypeOk
; 
			MOVLW	_Sel_BR9020
			SUBWF	TempChar,w
			MOVLW	_BR9020
			BTFSC	STATUS,Z
			GOTO	SelectDeviceTypeOk
; 
			MOVLW	_Sel_BR9040
			SUBWF	TempChar,w
			MOVLW	_BR9040
			BTFSC	STATUS,Z
			GOTO	SelectDeviceTypeOk
; 
			MOVLW	_Sel_BR9080
			SUBWF	TempChar,w
			MOVLW	_BR9080
			BTFSC	STATUS,Z
			GOTO	SelectDeviceTypeOk
			GOTO	SelectDeviceTypeRet
SelectDeviceTypeOk:
			MOVWF	DeviceType
			CALL	SetEE_MaxAddress
			GOTO	DisplayDeviceType
SelectDeviceTypeRet:
			RETURN

;--------------------------------------------------------------------
SelectStorageIC:
			MOVLW	HIGH	SelectStorageIC_Message
			MOVWF	DataSetAddrH
			MOVLW	LOW	SelectStorageIC_Message
			MOVWF	DataSetAddrL
			MOVLW	_SelectStorageIC_MessageLength
			MOVWF	DataSetLength

			CALL	SendDataSerial
			CALL	T_GetChar
			MOVWF	TempChar
; 
			MOVLW	'0'
			SUBWF	TempChar,w
			MOVLW	0x00
			BTFSC	STATUS,Z
			GOTO	SelectStorageIC_Ok
; 
			MOVLW	'1'
			SUBWF	TempChar,w
			MOVLW	0x01
			BTFSC	STATUS,Z
			GOTO	SelectStorageIC_Ok
; 
			MOVLW	'2'
			SUBWF	TempChar,w
			MOVLW	0x02
			BTFSC	STATUS,Z
			GOTO	SelectStorageIC_Ok
			GOTO	SelectStorageIC_Ret
SelectStorageIC_Ok:
			MOVWF	StorageIC
			MOVF	TempChar,w
			CALL	T_SendChar
			CALL	ShowCR_LF
SelectStorageIC_Ret:
			RETURN

;--------------------------------------------------------------------
ReadDeviceData:
; if no device selected 
			MOVLW	_NotSelected
			SUBWF	DeviceType,w
			BTFSC	STATUS,Z
			GOTO	ShowDeviceNotSelectedMessage

			CALL	GetAreaNumber
			BTFSC	STATUS,Z
			GOTO	ReadDeviceDataRet

			CALL	Power3V_On
			CALL	GreenLEDon

			CALL	CopyEEtoER

			CALL	GreenLEDoff
			CALL	Power3V_Off

ReadDeviceDataRet:
			RETURN
;--------------------------------------------------------------------
Erase25256:
; display storage IC number
			CALL	ShowStorageIC_NumberMessage
			MOVLW	'0'
			ADDWF	StorageIC,w
			CALL	T_SendChar
			CALL	ShowCR_LF

			CALL	ShowPressKeyMessage
			CALL	T_GetChar
			SUBLW	_ESC
			BTFSC	STATUS,Z
			GOTO	Erase25256_Ret

			CALL	Power3V_On
			CALL	GreenLEDon

			CALL	ER_EraseAllData

			CALL	GreenLEDoff
			CALL	Power3V_Off
Erase25256_Ret:
			RETURN
;--------------------------------------------------------------------
EraseBR90xx:
; if no device selected 
			MOVLW	_NotSelected
			SUBWF	DeviceType,w
			BTFSC	STATUS,Z
			GOTO	ShowDeviceNotSelectedMessage

			CALL	Power3V_On
			CALL	GreenLEDon

			CALL	EE_EraseAllData

			CALL	GreenLEDoff
			CALL	Power3V_Off
			RETURN

;--------------------------------------------------------------------
Power3V_On:
			BSF	RAMportD,_Power3V
			CALL	UpdatePortD
			MOVLW	D'100'
			MOVWF	DelayTemp2
			GOTO	Delay100ms01


;--------------------------------------------------------------------
Power3V_Off:
			BCF	RAMportD,_Power3V
			GOTO	UpdatePortD

;--------------------------------------------------------------------
; Get Area number from terminal
; out: zero flag is set 
GetAreaNumber:
			CALL	ShowMenuItem01
			CLRF	AreaNumber
GetAreaNumber01:
			CALL	T_GetChar
			CALL	T_SendChar
			CALL	ConvertCharToDigit
			BTFSC	STATUS,Z
			GOTO	GetAreaNumberErr

			MOVWF	temp
			SUBLW	_CR
			BTFSC	STATUS,Z
			GOTO	GetAreaNumber02
			
; AreaNumber*=D'10'
			MOVF	AreaNumber,w
			ADDWF	AreaNumber,w
			ADDWF	AreaNumber,w
			ADDWF	AreaNumber,w
			ADDWF	AreaNumber,w
			MOVWF	AreaNumber
			ADDWF	AreaNumber,f

			MOVF	temp,w
			ADDWF	AreaNumber,f
; check for range
			MOVLW	D'32'	; Size of AT25256/ Size of BR9080
			SUBWF	AreaNumber,w
			BTFSC	STATUS,C
			GOTO	GetAreaNumberErr
			GOTO	GetAreaNumber01
GetAreaNumber02:
; Enter key was pressed
			MOVF	AreaNumber,w
			BCF	STATUS,Z
			RETURN
GetAreaNumberErr:
			ANDLW	0x00		; set zero flag
			RETURN

;--------------------------------------------------------------------
; in: w='0'..'9' (valid range), and _CR
; out:	w=0x00.. 0x09, _CR
; 	w=0x00 (sero flag is set if out of range error)
; OK
ConvertCharToDigit:
			MOVWF	temp
; check for _CR
			SUBLW	_CR
			BTFSC	STATUS,Z
			GOTO	ConvertCharToDigitCR

			MOVF	temp,w
			SUBLW	'0'-1
			BTFSC	STATUS,C
			GOTO	ConvertCharToDigitErr

			MOVF	temp,w
			SUBLW	'9'
			BTFSS	STATUS,C
			GOTO	ConvertCharToDigitErr

			MOVLW	'0'
			SUBWF	temp,w
ConvertCharToDigitRet:
			BCF	STATUS,Z	; reset zero flag
			RETURN
ConvertCharToDigitErr:
			ANDLW	0x00	; set zero flag
			RETURN
ConvertCharToDigitCR:
			MOVF	temp,w
			GOTO	ConvertCharToDigitRet

;--------------------------------------------------------------------
Init:
; initialize variables and ports
			BCF	RAMportD,_EE_DI
			BCF	RAMportD,_Power3V
			BSF	RAMportD,_EE_NOT_WC
			BCF	RAMportD,_EE_DI
			BSF	RAMportD,_EE_NOT_CS
			BSF	RAMportD,_EE_NOT_SK
			CALL	UpdatePortD

			BSF	RAMportB,_CS0
			BCF	RAMportB,_SCK0
			BCF	RAMportB,_SI0
			BSF	RAMportB,_CS1
			BCF	RAMportB,_SCK1
			BCF	RAMportB,_SI1
			CALL	UpdatePortB

			BSF	RAMportC,_CS2
			BCF	RAMportC,_SCK2
			BCF	RAMportC,_SI2
			CALL	UpdatePortC

			BCF	RAMportA,_GreenLED

; init serial
#if T_TX_INVERTED
			BCF	RAMportA,_TX
#else
			BSF	RAMportA,_TX
#endif
			CALL	UpdatePortA

			RETURN

;--------------------------------------------------------------------
YellowLEDon:
			BSF	RAMportA,_YellowLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
YellowLEDoff:
			BCF	RAMportA,_YellowLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
RedLEDon:
			BSF	RAMportA,_RedLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
RedLEDoff:
			BCF	RAMportA,_RedLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
GreenLEDon:
			BSF	RAMportA,_GreenLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
GreenLEDoff:
			BCF	RAMportA,_GreenLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
;----------- Update PORTA based on memory mirror cell ---------------
UpdatePortA:
			MOVWF	temp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTB based on memory mirror cell ---------------
UpdatePortB:
			MOVWF	temp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTB based on memory mirror cell ---------------
UpdatePortC:
			MOVWF	temp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTB based on memory mirror cell ---------------
UpdatePortD:
			MOVWF	temp
			MOVF	RAMportD,w
			MOVWF	PORTD
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTB based on memory mirror cell ---------------
UpdatePortE:
			MOVWF	temp
			MOVF	RAMportE,w
			MOVWF	PORTE
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
; Controller to PC terminal communications
; _TX pin on PORTA
;--------------------------------------------------------------------
; send char to serial port
T_SendChar:
; software implemented serial communications

			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

#if PARITY
; Calculate parity bit (if needed)
			BCF	Flag,_Parity
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f
			BTFSS	temp,0
			BSF	Flag,_Parity	; set parity bit
#endif
; Send 'Start' bit
			ANDLW	0x00
			CALL	T_TX_Out_

			MOVLW	0x01
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			CALL	T_TX_Out_

#if PARITY
; send PARITY bit
			MOVLW	(1<<_Parity)	; just test bit
			ANDWF	Flag,w
			CALL	T_TX_Out_
#endif
; Send 'Stop' bit
			MOVLW	0x01
			BCF	STATUS,Z
			CALL	T_TX_Out_
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
T_TX_Out_:
#if T_TX_INVERTED
			BTFSC	STATUS,Z		; *
#else
			BTFSS	STATUS,Z		; *
#endif
			GOTO	TX_OUT01_
			NOP
			BCF	RAMportA,_TX
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	RS232_Delay2
TX_OUT01_:		
			BSF	RAMportA,_TX
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	RS232_Delay2
;--------------------------------------------------------------------
InitSerial:
			RETURN
		
;--------------------------------------------------------------------
#if CLOCK==D'3276800'
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_Delay:	; 43-6=37 commands here (incl. CALL)
;#if !DEBUG
; half period == 43 commands
#if 1
			MOVLW	.3
			MOVWF	temp
RS232_Delay01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2R:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
RS232_Delay2:
; 1 command=
#if CLOCK==D'3276800'
; OK
#else
	Error "Different Clock Speed"
#endif
; period == 85 commands ; 75 here (including CALL)
#if 1
			MOVLW	.6
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
#endif
			RETURN

;--------------------------------------------------------------------
; Controller to PC terminal communications
; get character from serial port
; _TRX pin on PORTA
T_GetChar:
			CLRF	RX_TempChar
T_GetChar1:
#if T_RX_INVERTED
			BTFSS	PORTA,_RX
#else
			BTFSC	PORTA,_RX
#endif
			GOTO	T_GetChar1
;--------------------------------------------------------------------
; get character from serial port
; RX pin on PORTA
; software implemented communication routines
; Wait for start pulse
; check RX line
;GetChar_:
			CALL	RS232_Delay
; check RX line
; should be START pulse
#if T_RX_INVERTED
			BTFSS	PORTA,_RX
#else
			BTFSC	PORTA,_RX
#endif
			GOTO	RX_Error_
			CALL	RS232_Delay2R
; Get 8 bits
; 0
#if T_RX_INVERTED
			BTFSS	PORTA,_RX
#else
			BTFSC	PORTA,_RX
#endif
			BSF	RX_TempChar,0
			CALL	RS232_Delay2R
; 1
#if T_RX_INVERTED
			BTFSS	PORTA,_RX
#else
			BTFSC	PORTA,_RX
#endif
			BSF	RX_TempChar,1
			CALL	RS232_Delay2R
; 2
#if T_RX_INVERTED
			BTFSS	PORTA,_RX
#else
			BTFSC	PORTA,_RX
#endif
			BSF	RX_TempChar,2
			CALL	RS232_Delay2R
; 3
#if T_RX_INVERTED
			BTFSS	PORTA,_RX
#else
			BTFSC	PORTA,_RX
#endif
			BSF	RX_TempChar,3
			CALL	RS232_Delay2R
; 4
#if T_RX_INVERTED
			BTFSS	PORTA,_RX
#else
			BTFSC	PORTA,_RX
#endif
			BSF	RX_TempChar,4
			CALL	RS232_Delay2R
; 5
#if T_RX_INVERTED
			BTFSS	PORTA,_RX
#else
			BTFSC	PORTA,_RX
#endif
			BSF	RX_TempChar,5
			CALL	RS232_Delay2R
; 6
#if T_RX_INVERTED
			BTFSS	PORTA,_RX
#else
			BTFSC	PORTA,_RX
#endif
			BSF	RX_TempChar,6
			CALL	RS232_Delay2R
; 7
#if T_RX_INVERTED
			BTFSS	PORTA,_RX
#else
			BTFSC	PORTA,_RX
#endif
			BSF	RX_TempChar,7
			CALL	RS232_Delay2R

#if 0
; Check Stop bit - should be always 1
#if T_RX_INVERTED
			BTFSC	PORTA,_RX
#else
			BTFSS	PORTA,_RX
#endif
			GOTO	RX_Error_
; do nothing
#endif
			MOVF	RX_TempChar,w
			RETURN
RX_Error_:
			RETLW	0x00

;--------------------------------------------------------------------
CheckRX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x01
#if T_RX_INVERTED
			BTFSS	PORTA,_RX
#else
			BTFSC	PORTA,_RX
#endif
			MOVLW	0x00
			IORLW	0x00		; check for zero
			SWAPF	temp,w		; no flags affected
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			MOVLW	_Init_D
			MOVWF	PORTD	; TRISD		; Set data direction for PORTD
			MOVLW	_Init_E
			MOVWF	PORTE	; TRISD		; Set data direction for PORTE
			BCF	STATUS,RP0

; set default device type
			MOVLW	_NotSelected
			MOVWF	DeviceType
			CLRF	StorageIC

			RETURN
;--------------------------------------------------------------------
ShowMenu:
			MOVLW	HIGH	MenuMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	MenuMessage
			MOVWF	DataSetAddrL
			MOVLW	_MenuMessageLength
			MOVWF	DataSetLength

			CALL	SendDataSerial
			RETURN

;--------------------------------------------------------------------
ShowSelectDeviceMenu:
			MOVLW	HIGH	SelectDeviceMenuMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	SelectDeviceMenuMessage
			MOVWF	DataSetAddrL
			MOVLW	_SelectDeviceMessageLength
			MOVWF	DataSetLength

			CALL	SendDataSerial
			RETURN

;--------------------------------------------------------------------
ShowMenuItem01:
			MOVLW	HIGH	ItemMessage01
			MOVWF	DataSetAddrH
			MOVLW	LOW	ItemMessage01
			MOVWF	DataSetAddrL
			MOVLW	_ItemMessage01_Length
			MOVWF	DataSetLength

			CALL	SendDataSerial
			RETURN

;--------------------------------------------------------------------
ShowWriteErrorMessage:
			MOVLW	HIGH	WrireErrorMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	WrireErrorMessage
			MOVWF	DataSetAddrL
			MOVLW	_WrireErrorMessageLength
			MOVWF	DataSetLength

			CALL	SendDataSerial
			RETURN

;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
SendDataSerial:
			CLRF	ByteCounter	; pointer
SendDataSerial01:
; get data byte from program memory
			MOVF	ByteCounter,w
			CALL	GetDataByte
			CALL	T_SendChar

			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	SendDataSerial01
			RETURN

;--------------------------------------------------------------------
; get current character from table in program memory
; in: W=offset
GetDataByte:
			MOVWF	Offset
			MOVF	DataSetAddrL,w
			ADDWF	Offset,f	
			MOVF	DataSetAddrH,w
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL

;--------------------------------------------------------------------
DelayLED:
; 250ms
			MOVLW	D'250'
			MOVWF	DelayTemp2
			GOTO	Delay100ms01
;--------------------------------------------------------------------
Delay20ms:
			MOVLW	D'20'
			MOVWF	DelayTemp2
			GOTO	Delay100ms01
;--------------------------------------------------------------------
;Delay100ms:
;			MOVLW	D'1'
;			MOVWF	DelayTemp2
;			GOTO	Delay100ms01
;--------------------------------------------------------------------
;DelayRest1:
;			MOVLW	D'200'
;			MOVWF	DelayTemp2
;			GOTO	Delay100ms01
;DelayRest:
; 255ms
;			MOVLW	D'255'
;			MOVWF	DelayTemp2
Delay100ms01:
			GOTO	$+1
			GOTO	$+1
; Delay1ms
#if CLOCK==D'3276800'
; =1000mks=6480 commands
; 2(call)+4+17+65*99+2(return)+20
			MOVLW	D'100'
			MOVWF	DelayTemp1
			GOTO	Delay100mks02
Delay100mks01:
			GOTO	$+1
			GOTO	$+1
Delay100mks02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayTemp1,f
			GOTO	Delay100mks01	; 23 commands this cycle
#else
		ERROR	"Different clock speed"
#endif
			DECFSZ	DelayTemp2,f
			GOTO	Delay100ms01
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
			RETURN
;--------------------------------------------------------------------
Delay10ms:
		CALL	Delay1ms
		CALL	Delay1ms
		CALL	Delay1ms
		CALL	Delay1ms
		CALL	Delay1ms
		CALL	Delay1ms
		CALL	Delay1ms
		CALL	Delay1ms
		CALL	Delay1ms
		CALL	Delay1ms
		RETURN
Delay1ms:
#if CLOCK==D'3276800'
; 1.22 mks per command
; =1000mks=819 commands = 80*10+19
; 
			MOVLW	D'80'
			MOVWF	DelayTemp1
			GOTO	Delay10mks02
Delay10mks01:
			GOTO	$+1
			GOTO	$+1
Delay10mks02:
			GOTO	$+1
			NOP
			DECFSZ	DelayTemp1,f
			GOTO	Delay10mks01	; 10 commands this cycle
#else
		ERROR	"Different clock speed"
#endif
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			RETURN

;--------------------------------------------------------------------
; AT25256 command set:
_WREN		EQU	B'00000110'
_RDSR		EQU	B'00000101'	; Read Status Register
_WRDI		EQU	B'00000100'	; Reset Write Enable Latch
_READ		EQU	B'00000011'
_WRITE		EQU	B'00000010'

;--------------------------------------------------------------------
; Copy data from BR90xx to AT25256 (8K=512x16=1024 bytes only)
;
CopyEEtoER:
;			CALL	CheckDevicesNumbers

;			CLRF	ER_AddressH
; set initial address based on AreaNumber
; * 1024
			MOVF	AreaNumber,w
			ADDWF	AreaNumber,w
			MOVWF	ER_AddressH
			ADDWF	ER_AddressH,f

			CLRF	ER_AddressL

			CALL	ER_ResetClock
; init for BR9040
			CLRF	EE_AddressH
			CLRF	EE_AddressL
			CALL	EE_DisableWC

			CALL	EE_ResetClock
CopyEEtoER01:
			CALL	ReadWordFromEE
;xxxx
;# send data to terminal
;;		MOVF	EE_DataH,w
;;	CALL	T_SendChar
;;		MOVF	EE_DataL,w
;;	CALL	T_SendChar

; end of read BR9040
; writing H byte of BR9040

			MOVF	EE_DataH,w
			CALL	WriteByteToER
; increment address of 25256
			INCF	ER_AddressL,f
			BTFSC	STATUS,Z
			INCF	ER_AddressH,f

; writing L byte of BR9040
			MOVF	EE_DataL,w
			CALL	WriteByteToER
; WRITE verification BEGIN
#if VERIFY
; decrement address of 25256
			DECF	ER_AddressL,f
			MOVLW	0xFF
			SUBWF	ER_AddressL,w
			BTFSC	STATUS,Z
			DECF	ER_AddressH,f

; read 25256
			CALL	ReadByteFromER

			SUBWF	EE_DataH,w
			BTFSS	STATUS,Z
			GOTO	CopyEEtoER_Err	; H byte is not equal with 25256 contents

; increment address of 25256
			INCF	ER_AddressL,f
			BTFSC	STATUS,Z
			INCF	ER_AddressH,f

; read 25256
			CALL	ReadByteFromER

			SUBWF	EE_DataL,w
			BTFSS	STATUS,Z
			GOTO	CopyEEtoER_Err	; L byte is not equal with 25256 contents
			GOTO	CopyEEtoER_Ok	
CopyEEtoER_Err:
			CALL	ShowWriteErrorMessage
			GOTO	CopyEEtoER_Ret
CopyEEtoER_Ok:
#endif
; WRITE verification END
; increment address of 25256
			INCF	ER_AddressL,f
			BTFSC	STATUS,Z
			INCF	ER_AddressH,f

; check for address
; compare higher bytes
			MOVF	EE_MaxAddressH,w
			SUBWF	EE_AddressH,w
			BTFSS	STATUS,Z
			GOTO	CopyEEtoER02	; continue
; compare lower bytes
			MOVF	EE_MaxAddressL,w
			SUBWF	EE_AddressL,w
			BTFSS	STATUS,Z
			GOTO	CopyEEtoER02	; continue
; maximum address has been reached
			GOTO	CopyEEtoER_Ret
; increment addresses
CopyEEtoER02:
			INCF	EE_AddressL,f
			BTFSC	STATUS,Z
			INCF	EE_AddressH,f

			GOTO	CopyEEtoER01	; continue to process next address
CopyEEtoER_Ret:
;	CALL	ER_DeselectChip
;	CALL	EE_DeselectChip

			RETURN

;--------------------------------------------------------------------
; Copy 25256(first 1024 bytes) to BR9080
; 512x16=8192bit=512bytes
CopyERtoEE:
; init for 25256
;			CLRF	ER_AddressH
; set initial address based on AreaNumber
; * 1024
			MOVF	AreaNumber,w
			ADDWF	AreaNumber,w
			MOVWF	ER_AddressH
			ADDWF	ER_AddressH,f

			CLRF	ER_AddressL

			CALL	ER_ResetClock
; init for BR90xx
			CLRF	EE_AddressH
			CLRF	EE_AddressL

			CALL	EE_DisableWC
			CALL	EE_ResetClock

			CALL	EE_EnableWrite
;
CopyERtoEE01:
; read H byte from 25256
			CALL	ReadByteFromER
			MOVWF	EE_DataH
;;	call T_SendChar
; increment address of 25256
			INCF	ER_AddressL,f
			BTFSC	STATUS,Z
			INCF	ER_AddressH,f
; read L byte from 25256
			CALL	ReadByteFromER
			MOVWF	EE_DataL
;;	call T_SendChar
; increment address of 25256
			INCF	ER_AddressL,f
			BTFSC	STATUS,Z
			INCF	ER_AddressH,f

			CALL	WriteWordToEE
#if VERIFY
			BTFSC	STATUS,Z
			GOTO	CopyERtoEE_Err
#endif
; VERIFY EE data BEGIN
#if VERIFY
			MOVF	EE_DataH,w
			MOVWF	EE_TempH
			MOVF	EE_DataL,w
			MOVWF	EE_TempL
			CALL	ReadWordFromEE
; verify H byte
			MOVF	EE_TempH,w
	call T_SendChar
			SUBWF	EE_DataH,w
			BTFSS	STATUS,Z
			GOTO	CopyERtoEE_Err	; H byte is not equal with BR9040 contents
; verify L byte
			MOVF	EE_TempL,w
	call T_SendChar
			SUBWF	EE_DataL,w
			BTFSS	STATUS,Z
			GOTO	CopyERtoEE_Err	; H byte is not equal with BR9040 contents
			GOTO	CopyERtoEE_Ok	
CopyERtoEE_Err:
			CALL	ShowWriteErrorMessage
			GOTO	CopyERtoEERet
CopyERtoEE_Ok:
#endif
; VERIFY EE data END

; check for address
; compare higher bytes
			MOVF	EE_MaxAddressH,w
			SUBWF	EE_AddressH,w
			BTFSS	STATUS,Z
			GOTO	CopyERtoEE02
; compare lower bytes
			MOVF	EE_MaxAddressL,w
			SUBWF	EE_AddressL,w
			BTFSS	STATUS,Z
			GOTO	CopyERtoEE02
; maximum address has been reached
			GOTO	CopyERtoEERet
; increment address of BR9040
CopyERtoEE02:
			INCF	EE_AddressL,f
			BTFSC	STATUS,Z
			INCF	EE_AddressH,f
			GOTO	CopyERtoEE01	; continue to process next address
CopyERtoEERet:
;	CALL	EE_DeselectChip
			RETURN

;--------------------------------------------------------------------
; AT25256 EEPROM Erase All Data (fill with 0xFF)
ER_EraseAllData:
			CLRF	ER_AddressH
			CLRF	ER_AddressL

			CALL	ER_ResetClock
ER_EraseAllData01:
			MOVLW	0xFF
			CALL	WriteByteToER
			BTFSS	STATUS,Z
			GOTO	ER_EraseAllData00a
; write error
			MOVLW	_EraseError
			GOTO	CriticalError
ER_EraseAllData00a:
; verify data
			CALL	ReadByteFromER
			MOVWF	temp
			SUBLW	0xFF
			BTFSC	STATUS,Z
			GOTO	ER_EraseAllData00b
; verification error
			MOVLW	_EraseError1
			GOTO	CriticalError
; data verified ok
ER_EraseAllData00b:

; check for address
; compare higher bytes
			MOVLW	HIGH	_ER_MaxAddress
			SUBWF	ER_AddressH,w
			BTFSS	STATUS,Z
			GOTO	ER_EraseAllData02
; compare lower bytes
			MOVLW	LOW	_ER_MaxAddress
			SUBWF	ER_AddressL,w
			BTFSS	STATUS,Z
			GOTO	ER_EraseAllData02
; maximum address has been reached
			GOTO	ER_EraseAllDataRet
; increment address
ER_EraseAllData02:
			INCF	ER_AddressL,f
			BTFSC	STATUS,Z
			INCF	ER_AddressH,f
			GOTO	ER_EraseAllData01	; continue to process next address
ER_EraseAllDataRet:
;	CALL	ER_DeselectChip

			RETURN

;--------------------------------------------------------------------
; AT25256 EEPROM Read Status Register
; out: w=Status Register contents
_NOT_RDY	EQU	0x0		; Ready flag (1 if programming cycle in process)
ER_ReadStatusReg:
			CALL	ER_ResetClock
			CALL	ER_SelectChip

			MOVLW	_RDSR
			CALL	SendER_Command
			CALL	GetER_Data8
; ! somehow it does not work properly - needed smaller delay here
			CALL	ER_DeselectChip
			RETURN

;--------------------------------------------------------------------
; AT25256 EEPROM Read
; out: Data Sent to terminal
_ER_MaxAddress	EQU	0x7FFF
ER_ReadAllData:
			CLRF	ER_AddressH
			CLRF	ER_AddressL

			CALL	ER_ResetClock
ER_ReadAllData01:
			CALL	ReadByteFromER
			CALL	T_SendChar
; check for address
; compare higher bytes
			MOVLW	HIGH	_ER_MaxAddress
			SUBWF	ER_AddressH,w
			BTFSS	STATUS,Z
			GOTO	ER_ReadAllData02
; compare lower bytes
			MOVLW	LOW	_ER_MaxAddress
			SUBWF	ER_AddressL,w
			BTFSS	STATUS,Z
			GOTO	ER_ReadAllData02
; maximum address has been reached
			GOTO	ER_ReadAllDataRet
; increment address
ER_ReadAllData02:
			INCF	ER_AddressL,f
			BTFSC	STATUS,Z
			INCF	ER_AddressH,f
			GOTO	ER_ReadAllData01	; continue to process next address
ER_ReadAllDataRet:
;	CALL	ER_DeselectChip
			RETURN

;--------------------------------------------------------------------
; read byte from 25256
; in: ER_AddressH, ER_AddressL
; out: w
ReadByteFromER:
			CALL	ER_SelectChip
			MOVLW	_READ
			CALL	SendER_Command
; send 16-bit (15 are valid) of address
			MOVF	ER_AddressH,w
			CALL	SendER_Command
			MOVF	ER_AddressL,w
			CALL	SendER_Command

			CALL	GetER_Data8
			CALL	ER_DeselectChip
; place the result to accumulator
			MOVF	ER_Data,w
			RETURN

;--------------------------------------------------------------------
; Write byte to 25256
; in: ER_AddressH, ER_AddressL
; in: W=data
; out: Zero flag is set if timeout (write error)
WriteByteToER:
			MOVWF	ER_Data
; enable write
			CALL	ER_ResetClock
			CALL	ER_SelectChip
			MOVLW	_WREN
			CALL	SendER_Command
			CALL	ER_DeselectChip

			CALL	ER_SelectChip
			MOVLW	_WRITE
			CALL	SendER_Command
; send 16-bit (15 are valid) of address
			MOVF	ER_AddressH,w
			CALL	SendER_Command
			MOVF	ER_AddressL,w
			CALL	SendER_Command

; send data to fill
			MOVF	ER_Data,w
			CALL	SendER_Command
			CALL	ER_DeselectChip
; delay 10ms to complete write
		CALL	Delay10ms
; check write complete flag
			CALL	SetWriteTimeout
			CALL	ClearElapsedTime
ER_EraseAllData01a:
			CALL	ER_ReadStatusReg
			ANDLW	1<<_NOT_RDY
			BTFSC	STATUS,Z
			GOTO	ER_EraseAllData01b
; write in process
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	ER_EraseAllData01a
; In ElapsedTime>Timeout then we're here
; Write error
			GOTO	WriteByteToER_Err
; write completed
ER_EraseAllData01b:
; reset zero flag - result os OK
			MOVLW	0x01
			IORLW	0x00			
			RETURN
WriteByteToER_Err:
; set zero flag
			ANDLW	0x00
			RETURN

;--------------------------------------------------------------------
SendER_Command:
			MOVWF	ER_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendER_Cmd01:
			BTFSS	ER_Command,7
			CALL	ER_ResetData
			BTFSC	ER_Command,7
			CALL	ER_SetData
			RLF	ER_Command,f
			CALL	ER_SetClock
			CALL	ER_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendER_Cmd01
			RETURN

;--------------------------------------------------------------------
; out: W=Data
GetER_Data8:
			CLRF	ER_Data
			MOVLW	0x08
			MOVWF	ByteCounter
GetER_Data8a:
			BCF	STATUS,C
			RLF	ER_Data,f

			CALL	ER_SetClock
			CALL	GetER_DataIC
			CALL	ER_ResetClock

			DECFSZ	ByteCounter,f
			GOTO	GetER_Data8a

			MOVF	ER_Data,w
			RETURN
GetER_DataIC:
			MOVLW	0x00
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	GetER_DataIC1
			BTFSC	PORTB,_SO0
			BSF	ER_Data,0
			RETURN
GetER_DataIC1:
			MOVLW	0x01
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	GetER_DataIC2
			BTFSC	PORTB,_SO1
			BSF	ER_Data,0
			RETURN

GetER_DataIC2:
			MOVLW	0x02
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	GetER_DataIC3
			BTFSC	PORTC,_SO2
			BSF	ER_Data,0
			RETURN
GetER_DataIC3:
			GOTO	CriticalError

;--------------------------------------------------------------------
CriticalError:
			CALL	DisplayHexValue

			CALL	Power3V_Off
			CALL	GreenLEDon
			CALL	RedLEDon
			CALL	YellowLEDon
			GOTO	$

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	Number
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	Number1
Number:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
Number1:
			CALL	T_SendChar
LowerBits:
			MOVF	HexValue,w
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	NumberL
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	NumberL1
NumberL:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1:
			CALL	T_SendChar
LowerBitsL:
			RETURN

;====================================================================
; Pin voltage procedures for AT25256 EEPROM
;--------------------------------------------------------------------
ER_SelectChip_:
			BCF	RAMportB,_CS0
			GOTO	UpdatePortB
ER_SelectChip:
			MOVLW	0x00
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_SelectChip1
			BCF	RAMportB,_CS0
			GOTO	UpdatePortB
ER_SelectChip1:
			MOVLW	0x01
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_SelectChip2
			BCF	RAMportB,_CS1
			GOTO	UpdatePortB
ER_SelectChip2:
			MOVLW	0x02
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_SelectChip3
			BCF	RAMportC,_CS2
			GOTO	UpdatePortC
ER_SelectChip3:
			GOTO	CriticalError
;--------------------------------------------------------------------
ER_DeselectChip_:
			BSF	RAMportB,_CS0
			GOTO	UpdatePortB
ER_DeselectChip:
			MOVLW	0x00
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_DeselectChip1
			BSF	RAMportB,_CS0
			GOTO	UpdatePortB
ER_DeselectChip1:
			MOVLW	0x01
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_DeselectChip2
			BSF	RAMportB,_CS1
			GOTO	UpdatePortB
ER_DeselectChip2:
			MOVLW	0x02
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_DeselectChip3
			BSF	RAMportC,_CS2
			GOTO	UpdatePortC
ER_DeselectChip3:
			GOTO	CriticalError
;--------------------------------------------------------------------
ER_SetData:
			MOVLW	0x00
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_SetData1
			BSF	RAMportB,_SI0
			GOTO	UpdatePortB
ER_SetData1:
			MOVLW	0x01
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_SetData2
			BSF	RAMportB,_SI1
			GOTO	UpdatePortB
ER_SetData2:
			MOVLW	0x02
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_SetData3
			BSF	RAMportC,_SI2
			GOTO	UpdatePortC
ER_SetData3:
			GOTO	CriticalError
;--------------------------------------------------------------------
ER_ResetData:
			MOVLW	0x00
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_ResetData1
			BCF	RAMportB,_SI0
			GOTO	UpdatePortB
ER_ResetData1:
			MOVLW	0x01
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_ResetData2
			BCF	RAMportB,_SI1
			GOTO	UpdatePortB
ER_ResetData2:
			MOVLW	0x02
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_ResetData3
			BCF	RAMportC,_SI2
			GOTO	UpdatePortC
ER_ResetData3:
			GOTO	CriticalError
;--------------------------------------------------------------------
ER_SetClock:
			MOVLW	0x00
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_SetClock1
			BSF	RAMportB,_SCK0
			GOTO	UpdatePortB
ER_SetClock1:
			MOVLW	0x01
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_SetClock2
			BSF	RAMportB,_SCK1
			GOTO	UpdatePortB
ER_SetClock2:
			MOVLW	0x02
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_SetClock3
			BSF	RAMportC,_SCK2
			GOTO	UpdatePortC
ER_SetClock3:
			GOTO	CriticalError
;--------------------------------------------------------------------
ER_ResetClock:
			MOVLW	0x00
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_ResetClock1
			BCF	RAMportB,_SCK0
			GOTO	UpdatePortB
ER_ResetClock1:
			MOVLW	0x01
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_ResetClock2
			BCF	RAMportB,_SCK1
			GOTO	UpdatePortB
ER_ResetClock2:
			MOVLW	0x02
			SUBWF	StorageIC,w
			BTFSS	STATUS,Z
			GOTO	ER_ResetClock3
			BCF	RAMportC,_SCK2
			GOTO	UpdatePortC
ER_ResetClock3:
			GOTO	CriticalError

;--------------------------------------------------------------------
;#endif

;--------------------------------------------------------------------
SetEE_MaxAddress:
; Set maximum address depending on device type
; check for BR9010
			MOVLW	_BR9010
			SUBWF	DeviceType,w
			BTFSS	STATUS,Z
			GOTO	EE_ReadAllDataA01
			MOVLW	HIGH	_9010_MaxAddress
			MOVWF	EE_MaxAddressH
			MOVLW	LOW	_9010_MaxAddress
			MOVWF	EE_MaxAddressL
			GOTO	EE_ReadAllDataA99
EE_ReadAllDataA01:
; check for BR9020
			MOVLW	_BR9020
			SUBWF	DeviceType,w
			BTFSS	STATUS,Z
			GOTO	EE_ReadAllDataA02
			MOVLW	HIGH	_9020_MaxAddress
			MOVWF	EE_MaxAddressH
			MOVLW	LOW	_9020_MaxAddress
			MOVWF	EE_MaxAddressL
			GOTO	EE_ReadAllDataA99
EE_ReadAllDataA02:
; check for BR9040
			MOVLW	_BR9040
			SUBWF	DeviceType,w
			BTFSS	STATUS,Z
			GOTO	EE_ReadAllDataA03
			MOVLW	HIGH	_9040_MaxAddress
			MOVWF	EE_MaxAddressH
			MOVLW	LOW	_9040_MaxAddress
			MOVWF	EE_MaxAddressL
			GOTO	EE_ReadAllDataA99
EE_ReadAllDataA03:
; check for BR9080
			MOVLW	_BR9080
			SUBWF	DeviceType,w
			BTFSS	STATUS,Z
			GOTO	EE_ReadAllDataA04
			MOVLW	HIGH	_9080_MaxAddress
			MOVWF	EE_MaxAddressH
			MOVLW	LOW	_9080_MaxAddress
			MOVWF	EE_MaxAddressL
			GOTO	EE_ReadAllDataA99
EE_ReadAllDataA04:
			GOTO	DeviceTypeError
EE_ReadAllDataA99:
			RETURN

;--------------------------------------------------------------------
ClearElapsedTime:
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
SetWriteTimeout:
			MOVLW	HIGH	_WriteTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WriteTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCF	ElapsedTimeH,f
IE0:
			RETLW	0x00

;--------------------------------------------------------------------
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare higher bytes
			MOVF	TimeoutH,W		;
			SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
Cmpr_notz:
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
; If ElapsedTime>Timeout Value then we're here
Timeout:
			ANDLW	0x00		; set zero flag
			RETLW	0x00
TE_Exit:
			MOVLW	0x01
			IORLW	0x00		; reset zero flag
			RETLW	0x01			; Timeout hasn't been reached

;--------------------------------------------------------------------
PressKeyMessage:
			RETLW	_CR
			RETLW	_LF
			RETLW	'P'
			RETLW	'r'
			RETLW	'e'
			RETLW	's'
			RETLW	's'
			RETLW	' '
			RETLW	'a'
			RETLW	' '
			RETLW	'k'
			RETLW	'e'
			RETLW	'y'
			RETLW	' '
			RETLW	't'
			RETLW	'o'
			RETLW	' '
			RETLW	'c'
			RETLW	'o'
			RETLW	'n'
			RETLW	't'
			RETLW	'i'
			RETLW	'n'
			RETLW	'u'
			RETLW	'e'
			RETLW	' '
_PressKeyMessageLength	EQU	$-PressKeyMessage

;--------------------------------------------------------------------
SelectStorageIC_Message:
			RETLW	_CR
			RETLW	_LF
			RETLW	'S'
			RETLW	'e'
			RETLW	'l'
			RETLW	'e'
			RETLW	'c'
			RETLW	't'
			RETLW	' '
			RETLW	'I'
			RETLW	'C'
			RETLW	' '
			RETLW	'N'
			RETLW	'u'
			RETLW	'm'
			RETLW	'b'
			RETLW	'e'
			RETLW	'r'
			RETLW	':'
			RETLW	' '
_SelectStorageIC_MessageLength	EQU	$-SelectStorageIC_Message

;--------------------------------------------------------------------
StorageIC_NumberMessage:
			RETLW	_CR
			RETLW	_LF
			RETLW	'S'
			RETLW	't'
			RETLW	'o'
			RETLW	'r'
			RETLW	'a'
			RETLW	'g'
			RETLW	'e'
			RETLW	' '
			RETLW	'I'
			RETLW	'C'
			RETLW	':'
			RETLW	' '
			RETLW	'#'
_StorageIC_NumberMessageLength	EQU	$-StorageIC_NumberMessage

;--------------------------------------------------------------------
DeviceTypeMessage:
			RETLW	_CR
			RETLW	_LF
			RETLW	' '
			RETLW	'D'
			RETLW	'e'
			RETLW	'v'
			RETLW	'i'
			RETLW	'c'
			RETLW	'e'
			RETLW	' '
			RETLW	't'
			RETLW	'y'
			RETLW	'p'
			RETLW	'e'
			RETLW	':'
			RETLW	' '
_DeviceTypeMessageLength	EQU	$-DeviceTypeMessage

;--------------------------------------------------------------------
DeviceNotSelectedMessage:
			RETLW	_CR
			RETLW	_LF
			RETLW	'D'
			RETLW	'e'
			RETLW	'v'
			RETLW	'i'
			RETLW	'c'
			RETLW	'e'
			RETLW	' '
			RETLW	'n'
			RETLW	'o'
			RETLW	't'
			RETLW	' '
			RETLW	's'
			RETLW	'e'
			RETLW	'l'
			RETLW	'e'
			RETLW	'c'
			RETLW	't'
			RETLW	'e'
			RETLW	'd'
			RETLW	' '
			RETLW	_CR
			RETLW	_LF
_DeviceNotSelectedMessageLength	EQU	$-DeviceNotSelectedMessage
;--------------------------------------------------------------------
SelectDeviceMenuMessage:
			RETLW	_CR
			RETLW	_LF
			RETLW	'S'
			RETLW	'e'
			RETLW	'l'
			RETLW	'e'
			RETLW	'c'
			RETLW	't'
			RETLW	' '
			RETLW	'd'
			RETLW	'e'
			RETLW	'v'
			RETLW	'i'
			RETLW	'c'
			RETLW	'e'
			RETLW	':'
			RETLW	' '
			RETLW	_CR
			RETLW	_LF
			RETLW	_CR
			RETLW	_LF
			RETLW	' '
			RETLW	'1'
			RETLW	'-'
Device00_Message:
			RETLW	'B'
			RETLW	'R'
			RETLW	'9'
			RETLW	'0'
			RETLW	'1'
			RETLW	'0'
_Device00_MessageLength	EQU	$-Device00_Message
			RETLW	_CR
			RETLW	_LF

			RETLW	' '
			RETLW	'2'
			RETLW	'-'
Device01_Message:
			RETLW	'B'
			RETLW	'R'
			RETLW	'9'
			RETLW	'0'
			RETLW	'2'
			RETLW	'0'
_Device01_MessageLength	EQU	$-Device01_Message
			RETLW	_CR
			RETLW	_LF

			RETLW	' '
			RETLW	'3'
			RETLW	'-'
Device02_Message:
			RETLW	'B'
			RETLW	'R'
			RETLW	'9'
			RETLW	'0'
			RETLW	'4'
			RETLW	'0'
_Device02_MessageLength	EQU	$-Device02_Message
			RETLW	_CR
			RETLW	_LF

			RETLW	' '
			RETLW	'4'
			RETLW	'-'
Device03_Message:
			RETLW	'B'
			RETLW	'R'
			RETLW	'9'
			RETLW	'0'
			RETLW	'8'
			RETLW	'0'
_Device03_MessageLength	EQU	$-Device03_Message
			RETLW	_CR
			RETLW	_LF

			RETLW	' '
_SelectDeviceMessageLength	EQU	$-SelectDeviceMenuMessage

;--------------------------------------------------------------------
StartMessage:
			RETLW	_CR
			RETLW	_LF
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	'-'
			RETLW	_CR
			RETLW	_LF
			RETLW	'*'
			RETLW	' '
			RETLW	'R'
			RETLW	'O'
			RETLW	'H'
			RETLW	'M'
			RETLW	' '
			RETLW	'B'

			RETLW	'R'
			RETLW	'9'
			RETLW	'0'
			RETLW	'x'
			RETLW	'x'
			RETLW	' '
			RETLW	'P'
			RETLW	'r'
			RETLW	'o'
			RETLW	'g'
			RETLW	'r'
			RETLW	'a'
			RETLW	'm'
			RETLW	'm'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	'v'
			RETLW	VERSION_STRING1
			RETLW	VERSION_STRING2
			RETLW	VERSION_STRING3
			RETLW	VERSION_STRING4
			RETLW	' '
			RETLW	'*'
			RETLW	_CR
			RETLW	_LF
_StartMessageLength	EQU	$-StartMessage
MenuMessage:
			RETLW	_CR
			RETLW	_LF
			RETLW	'1'
			RETLW	'-'
			RETLW	'S'
			RETLW	'e'
			RETLW	'l'
			RETLW	'e'
			RETLW	'c'
			RETLW	't'
			RETLW	' '
			RETLW	'D'
			RETLW	'e'
			RETLW	'v'
			RETLW	'i'
			RETLW	'c'
			RETLW	'e'
			RETLW	' '
			RETLW	't'
			RETLW	'y'
			RETLW	'p'
			RETLW	'e'
			RETLW	' '

			RETLW	_CR
			RETLW	_LF
			RETLW	'2'
			RETLW	'-'
			RETLW	'S'
			RETLW	'e'
			RETLW	'l'
			RETLW	'e'
			RETLW	'c'

			RETLW	't'
			RETLW	' '
			RETLW	'S'
			RETLW	't'
			RETLW	'o'
			RETLW	'r'

			RETLW	'a'
			RETLW	'g'
			RETLW	'e'
			RETLW	' '
			RETLW	'I'
			RETLW	'C'
			RETLW	' '
			RETLW	'N'
			RETLW	'u'
			RETLW	'm'
			RETLW	'b'
			RETLW	'e'
			RETLW	'r'
			RETLW	_CR
			RETLW	_LF
			RETLW	'3'
			RETLW	'-'
			RETLW	'C'
			RETLW	'o'
			RETLW	'p'
			RETLW	'y'
			RETLW	' '
			RETLW	'D'
			RETLW	'e'
			RETLW	'v'
			RETLW	'i'
			RETLW	'c'
			RETLW	'e'
			RETLW	' '

			RETLW	'D'
			RETLW	'a'
			RETLW	't'
			RETLW	'a'
			RETLW	' '

			RETLW	't'
			RETLW	'o'
			RETLW	' '
			RETLW	't'
			RETLW	'e'
			RETLW	'r'
			RETLW	'm'
			RETLW	'i'
			RETLW	'n'
			RETLW	'a'
			RETLW	'l'
			RETLW	' '

			RETLW	_CR
			RETLW	_LF
			RETLW	'4'
			RETLW	'-'
			RETLW	'R'
			RETLW	'e'
			RETLW	'a'
			RETLW	'd'
			RETLW	' '
			RETLW	'D'
			RETLW	'e'
			RETLW	'v'
			RETLW	'i'
			RETLW	'c'
			RETLW	'e'
			RETLW	' '
			RETLW	'd'
			RETLW	'a'
			RETLW	't'
			RETLW	'a'
			RETLW	' '
			RETLW	_CR
			RETLW	_LF

			RETLW	'5'
			RETLW	'-'
			RETLW	'P'
			RETLW	'r'
			RETLW	'o'
			RETLW	'g'
			RETLW	'r'
			RETLW	'a'
			RETLW	'm'
			RETLW	' '
			RETLW	'D'
			RETLW	'e'
			RETLW	'v'
			RETLW	'i'
			RETLW	'c'
			RETLW	'e'
			RETLW	' '
			RETLW	_CR
			RETLW	_LF

			RETLW	'6'
			RETLW	'-'
			RETLW	'R'
			RETLW	'e'
			RETLW	'a'
			RETLW	'd'
			RETLW	' '
			RETLW	'S'
			RETLW	't'
			RETLW	'o'
			RETLW	'r'
			RETLW	'a'
			RETLW	'g'
			RETLW	'e'
			RETLW	' '
			RETLW	'I'
			RETLW	'C'
			RETLW	' '
			RETLW	_CR
			RETLW	_LF

			RETLW	'7'
			RETLW	'-'
			RETLW	'E'
			RETLW	'r'
			RETLW	'a'
			RETLW	's'
			RETLW	'e'
			RETLW	' '
			RETLW	'D'
			RETLW	'e'
			RETLW	'v'
			RETLW	'i'
			RETLW	'c'
			RETLW	'e'
			RETLW	_CR
			RETLW	_LF

			RETLW	'8'
			RETLW	'-'
			RETLW	'E'
			RETLW	'r'
			RETLW	'a'
			RETLW	's'
			RETLW	'e'
			RETLW	' '

			RETLW	'S'
			RETLW	't'
			RETLW	'o'
			RETLW	'r'
			RETLW	'a'
			RETLW	'g'
			RETLW	'e'
			RETLW	' '
			RETLW	'I'
			RETLW	'C'

			RETLW	_CR
			RETLW	_LF
_MenuMessageLength	EQU	$-MenuMessage

;--------------------------------------------------------------------
ItemMessage01:
			RETLW	_CR
			RETLW	_LF
			RETLW	'E'
			RETLW	'n'
			RETLW	't'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	'a'
			RETLW	'r'
			RETLW	'e'
			RETLW	'a'
			RETLW	' '
			RETLW	'n'
			RETLW	'u'
			RETLW	'm'
			RETLW	'b'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	'('
			RETLW	'0'
			RETLW	'0'
			RETLW	'.'
			RETLW	'.'
			RETLW	'3'
			RETLW	'1'
			RETLW	')'
			RETLW	':'
			RETLW	' '
_ItemMessage01_Length	EQU	$-ItemMessage01

;--------------------------------------------------------------------
WrireErrorMessage:
			RETLW	_CR
			RETLW	_LF
			RETLW	'W'
			RETLW	'r'
			RETLW	'i'
			RETLW	't'
			RETLW	'e'
			RETLW	' '
			RETLW	'E'
			RETLW	'r'
			RETLW	'r'
			RETLW	'o'
			RETLW	'r'
			RETLW	_CR
			RETLW	_LF
_WrireErrorMessageLength	EQU	$-WrireErrorMessage
;--------------------------------------------------------------------

			END
