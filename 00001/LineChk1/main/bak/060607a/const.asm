;--------------------------------------------------------------------
_RamChecksum			EQU	0x5AA5
_EEPROM_Checksum		EQU	0xA55A

;--------------------------------------------------------------------
_MaxChannelNumber		EQU	0x09	; Defines number of channels

_ChannelProcessingTime		EQU	0x09	; in seconds - should be at least 8 sec for proper busy tone detection

; 30 min * 60 sec / (9 sec * 10 ch) = 20 cycles
_MaxTalkTime_C			EQU	D'20'

;--------------------------------------------------------------------
; Voltages
_MinLineVoltageTalk		EQU	D'5'
_MaxLineVoltageTalk		EQU	D'16'
_MinLineVoltageRing		EQU	D'60'+D'10'
_MaxLineVoltageRing		EQU	D'60'+D'60'

;--------------------------------------------------------------------
; Error Codes
;_ShouldNeverHappenError	EQU	0xFF
_ErrorCode01			EQU	0xE1
_ErrorCode02			EQU	0xE2
_ErrorCode03			EQU	0xE3

_LED_NumberOutOfRangeError	EQU	0x01
_RelayNumberOutOfRangeError	EQU	0x02

_PCF_NoAckError			EQU	0x03
_ADC_TimeoutError		EQU	0x04
_ArgumentIsOutOfRange		EQU	0x05

_EE_WriteVfyError		EQU	0x06
_VoltageOutOfRangeError		EQU	0x07

;--------------------------------------------------------------------
CR				EQU	0x0D
LF				EQU	0x0A
_ESC				EQU	0x1B
BS				EQU	0x08

