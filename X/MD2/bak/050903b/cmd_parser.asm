;--------------------------------------------------------------------
; Command parser
CommandParser:
#if 1
; Display string
			LFSR	FSR1,TerminalTextBuffer
CommandParser01:
			MOVF	POSTINC1,w
			BZ		CommandParser01f
			CALL	T_SendChar
			BRA	CommandParser01
CommandParser01f:
#endif
;$$$$$$
		CALL	T_DisplayCRLF

			LFSR	FSR2,TerminalTextBuffer
			MOVF	INDF2,f
			BTFSC	STATUS,Z
			GOTO	CommandParserRet	; empty buffer, nothing to do

			CALL	GetCommandNumber
			MOVWF	temp
			MOVLW	0xFF
			SUBWF	temp,w
			BNZ	TAD_001
; unrecognized command
			MOVLW	HIGH	UnrecognizedCommandMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	UnrecognizedCommandMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
			BRA		CommandParserRet
; valid command detected
TAD_001:
			MOVLW	_HelpNum
			SUBWF	temp,w
			BNZ	TAD_002
; show help
			BRA	TAD_003a
TAD_002:
			MOVLW	_QuestionNum
			SUBWF	temp,w
			BNZ	TAD_003
; show help
TAD_003a:
			MOVLW	HIGH	HelpCommandMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	HelpCommandMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
			BRA		CommandParserRet
TAD_003:
			MOVLW	_VerNum
			SUBWF	temp,w
			BNZ	TAD_004
; show version
			CALL	T_ShowVersion
			BRA		CommandParserRet
TAD_004:
			MOVLW	_TestNum
			SUBWF	temp,w
			BNZ	   TAD_004a
			CALL	IO_LoopbackTest
			BRA		CommandParserRet
TAD_004a:
			MOVLW	_SetNum
			SUBWF	temp,w
			BNZ	TAD_005
; 'set' command
;	update pointer to beginning address of the parameter
		MOVFF	StringAddressH,FSR2H
		MOVFF	StringAddressL,FSR2L
; check if we have valid delimeter (' ')
		MOVF	POSTDEC2,w
		MOVF	POSTINC2,w
		SUBLW	' '
		BNZ	TAD004a
			CALL	GetParameterProperties
			MOVWF	temp
			MOVLW	0xFF
			SUBWF	temp,w
			BZ	TAD004b
; parameter name successfully recognized
; 'set' command
#if 1
;	update pointer to beginning address of the parameter
		MOVFF	StringAddressH,FSR2H
		MOVFF	StringAddressL,FSR2L
; check if we have valid delimeter ('=')
		MOVF	POSTDEC2,w
		MOVF	POSTINC2,w
		SUBLW	'='
		BNZ	TAD004c
; parse parameter value and write to EEPROM if success
;	MOVF	temp,w
;	CALL	S1_DisplayHexValue
		CALL	ParseTermParam
		BZ	TAD004d
#endif
	MOVFF	EE_AddressH,WREG
	CALL	S1_DisplayHexValue
	MOVFF	EE_AddressL,WREG
	CALL	S1_DisplayHexValue
	MOVFF	ParameterType,WREG
	CALL	S1_DisplayHexValue
			CALL	PrintOkMessage
			BRA		CommandParserRet
TAD004d:	; error parsing command parameter name
TAD004c:	; '=' symbol expected
TAD004a:	; space symbol expected
TAD004b:	; unrecognized parameter
			CALL	PrintErrorMessage
			GOTO	CommandParserRet
TAD_005:
			MOVLW	_ShowNum
			SUBWF	temp,w
			BNZ	TAD_006
; 'show' command
;	update pointer to beginning address of the parameter
		MOVFF	StringAddressH,FSR2H
		MOVFF	StringAddressL,FSR2L
; check if we have valid delimeter (' ')
		MOVF	POSTDEC2,w
		MOVF	POSTINC2,w
		SUBLW	' '
		BNZ	TAD005a
			CALL	GetParameterProperties
			MOVWF	temp
			MOVLW	0xFF
			SUBWF	temp,w
			BZ	TAD005b
; parameter name successfully recognized
			MOVF	temp,w
			CALL	PrintParameterProperties

			BRA		CommandParserRet
TAD005a:	; ' ' expected
TAD005b:	; error parsing command parameter name
			CALL	PrintErrorMessage
			BRA		CommandParserRet
TAD_006:
;			MOVLW	_ClearEEPROM
;			SUBWF	temp,w
;			BNZ	TAD_007
;
;			RCALL	EraseExtEEPROM
;			BRA	TerminalActivityDetectedFin
;TAD_007:
;			MOVLW	_NotifyNum
;			SUBWF	temp,w
;			BNZ	TAD_008
; 'Notify' command
;			CALL	ProcessNotifyConfig
;			GOTO	CommandParserRet
;TAD_008:
;	MOVLW	'U'
CommandParserRet:
			RETURN

;--------------------------------------------------------------------
; Device terminal commands
#define SIZEOF_WORD	2
DeviceCommandsTable:
_ShowNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
				DW	_Show
_SetNum			EQU	($-DeviceCommandsTable)/SIZEOF_WORD
				DW	_Set
_VerNum			EQU	($-DeviceCommandsTable)/SIZEOF_WORD
				DW	_Ver
_HelpNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
				DW	_Help
_QuestionNum	EQU	($-DeviceCommandsTable)/SIZEOF_WORD
				DW	_QuestionData
_TestNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
				DW	_Test
; End of table
			DW	0x0000

;--------------------------------------------------------------------
_Show:
			DB	's','h'
			DB	'o','w'
			DB	0x00,0x00
;--------------------------------------------------------------------
_Set:
			DB	's','e'
			DB	't',0x00

;--------------------------------------------------------------------
_Ver:
			DB	'v','e'
			DB	'r',0x00

;--------------------------------------------------------------------
_Help:
			DB	'h','e'
			DB	'l','p'
			DB	0x00,0x00

;--------------------------------------------------------------------
_Test:
			DB	't','e'
			DB	's','t'
			DB	0x00,0x00

;--------------------------------------------------------------------
_QuestionData		DB	'?',0x00

;--------------------------------------------------------------------
; Device configuration parameters
; Table format:
;  String address
;  TypeOfParam (bits 6..4), Length of param (bits 3..0)
;  EEPROM address
; (!) if EEPROM address changed - update it in init (set defaults) and pre-flight check procedures
DeviceConfigParamTable:
		DW	_EEi_SITE_ID	; S
		DW	((TYPE_STRING<<4)|D'15')

; end of parameters
			DW	0x0000
		DW	0x0000
		DW	0x0000
