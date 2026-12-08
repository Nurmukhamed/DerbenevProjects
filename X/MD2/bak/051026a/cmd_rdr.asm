;--------------------------------------------------------------------
; cmd_rdr.asm
; command string reader

; const:
; _IncorrectOutputDeviceError (error code)
; memory used:
; CommandStringBuffer - text buffer
; <CR> - finishes entry, result is zero-terminated string
; CMD_RDR_ByteCounter
;--------------------------------------------------------------------
CMD_ReaderInit:
		CLRF	CMD_RDR_ByteCounter
		RETURN

;--------------------------------------------------------------------
; in: W: {_SERIAL1_OUTPUT, _SERIAL1_OUTPUT, _MODEM_OUTPUT}
SetCMD_OutputDevice:
		MOVWF	CMD_OutputDevice
		RETURN

;--------------------------------------------------------------------
; in: CMD_OutputDevice: {_NULL, _SERIAL1_OUTPUT, _SERIAL1_OUTPUT, _MODEM_OUTPUT}
; in: W: current char
; mod: FSR1
CMD_ReaderProc:
		MOVWF	CMD_TempChar
; check buffer free space
#if HIGH _CommandStringBufferLength>0x00
	ERROR "Velue is too high"
#endif
		MOVLW	LOW	_CommandStringBufferLength
		SUBWF	CMD_RDR_ByteCounter,w
		BNC	CMD_ReaderProcOverflow
; free space available, place current char to buffer
		LFSR	FSR1,CommandStringBuffer
		MOVF	CMD_RDR_ByteCounter,w
		ADDWF	FSR1L,f
		MOVLW	0x00
		ADDWFC	FSR1H,f
		MOVF	CMD_TempChar,w
		MOVWF	INDF1
		INCF	CMD_RDR_ByteCounter,f

		BRA	CMD_ReaderProcRet
CMD_ReaderProcOverflow:
; do nothing
CMD_ReaderProcRet:
		MOVF	CMD_TempChar,w
		RETURN

;--------------------------------------------------------------------
CMD_ReaderSendChar:
; $$$
		RETURN

;--------------------------------------------------------------------
CheckOutputDeviceValue:
		MOVLW	_NULL
		SUBWF	CMD_OutputDevice,w
		BZ	CheckOutputDeviceValueOk
		MOVLW	_SERIAL1_OUTPUT
		SUBWF	CMD_OutputDevice,w
		BZ	CheckOutputDeviceValueOk
		MOVLW	_SERIAL2_OUTPUT
		SUBWF	CMD_OutputDevice,w
		BZ	CheckOutputDeviceValueOk
		MOVLW	_MODEM_OUTPUT
		SUBWF	CMD_OutputDevice,w
		BZ	CheckOutputDeviceValueOk
CheckOutputDeviceValueErr:
		MOVLW	_IncorrectOutputDeviceError
		GOTO	CriticalErrorHalt
CheckOutputDeviceValueOk:
		RETURN
