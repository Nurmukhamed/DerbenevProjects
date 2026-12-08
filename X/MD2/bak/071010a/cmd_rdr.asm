;--------------------------------------------------------------------
; cmd_rdr.asm
; command string reader

; Used routines:
; serial_1.asm:
;  PutByteToTX1_Queue
; serial_2.asm:
;  PutByteToTX2_Queue
; mdm_proc.asm
;  PutByteToMTX_Queue

; Const:
; _IncorrectOutputDeviceError (error code)

; Used memory:
; CommandStringBuffer - text buffer
; <CR> - finishes entry, result is zero-terminated string
; CMD_RDR_ByteCounter
;--------------------------------------------------------------------
CMD_ReaderInit:
                CLRF    CMD_RDR_ByteCounter
                LFSR    FSR1,CommandStringBuffer
                CLRF    INDF1
                RETURN

;--------------------------------------------------------------------
SetCMD_OutputDeviceToModem:
                MOVLW   _MODEM_OUTPUT
                BRA     SetCMD_OutputDevice
;--------------------------------------------------------------------
SetCMD_OutputDeviceToNull:
                MOVLW   _NULL
                BRA     SetCMD_OutputDevice

;--------------------------------------------------------------------
SetCMD_OutputDeviceToSerial1:
                MOVLW   _SERIAL1_OUTPUT
                BRA     SetCMD_OutputDevice

SetCMD_OutputDeviceToSerial2:
                MOVLW   _SERIAL2_OUTPUT
                BRA     SetCMD_OutputDevice

;--------------------------------------------------------------------
; in: W: {_SERIAL1_OUTPUT, _SERIAL1_OUTPUT, _MODEM_OUTPUT}
SetCMD_OutputDevice:
                MOVWF   CMD_OutputDevice
                RETURN

;--------------------------------------------------------------------
; in: CMD_OutputDevice: {_NULL, _SERIAL1_OUTPUT, _SERIAL2_OUTPUT, _MODEM_OUTPUT}
; in: W: current char
; used: FSR1
; out: zero flag is set if <CR>
; out: CMD_Flags,_CMD_Transparent set if TRANSPARENT_COM1 or TRANSPARENT_COM2 commands
CMD_ReaderProc:
                MOVWF   CMD_TempChar
; reset flag
                BCF     CMD_Flags,_CMD_Transparent
; keep FSR1
        MOVF    FSR1H,w
        MOVWF   CMD_RDR_KeepFSR1H
        MOVF    FSR1L,w
        MOVWF   CMD_RDR_KeepFSR1L
; check for <CR>
                MOVLW   CR
                SUBWF   CMD_TempChar,w
                BTFSC   STATUS,Z
                BRA     CMD_ReaderProcCR
; check for <BS>
                MOVLW   BS
                SUBWF   CMD_TempChar,w
                BTFSC   STATUS,Z
                BRA     CMD_ReaderProcBS
; check for <ESC>
                MOVLW   ESC
                SUBWF   CMD_TempChar,w
                BTFSC   STATUS,Z
                BRA     CMD_ReaderProcESC

; check buffer free space
#if (HIGH _CommandStringBufferLength)>0x00
        ERROR "Value is too high"
#endif

; check if char is one of the allowed symbols
                MOVF    CMD_TempChar,w
                CALL    CheckCharValidity
                BNZ     CMD_ReaderProcRet       ; ignore unsupported char

                MOVLW   LOW     _CommandStringBufferLength
                SUBWF   CMD_RDR_ByteCounter,w
                BC      CMD_ReaderProcOverflow
; free space available, place current char to buffer
                LFSR    FSR1,CommandStringBuffer
                MOVF    CMD_RDR_ByteCounter,w
                ADDWF   FSR1L,f
                MOVLW   0x00
                ADDWFC  FSR1H,f

                MOVF    CMD_TempChar,w
                MOVWF   INDF1
                INCF    CMD_RDR_ByteCounter,f
; display character
                CALL    CMD_ReaderSendChar

                BRA     CMD_ReaderProcRet
CMD_ReaderProcCR:
                MOVLW   LOW     _CommandStringBufferLength
                SUBWF   CMD_RDR_ByteCounter,w
                BC      CMD_ReaderProcOverflowCR
; free space available, terminate buffer
                LFSR    FSR1,CommandStringBuffer
                MOVF    CMD_RDR_ByteCounter,w
                ADDWF   FSR1L,f
                MOVLW   0x00
                ADDWFC  FSR1H,f
; zero-terminate buffer
                CLRF    INDF1
CMD_ReaderProcCR01:
; display entered string
;        CALL    CMD_SendCRLF
;        CALL    CMD_ReaderShowBuffer
;        CALL    CMD_SendCRLF

; Insert processing code here
; command parser
                CALL    CMD_POUT
; prepare for a new command
                CALL    CMD_ReaderInit
                BRA     CMD_ReaderProcRetCR
CMD_ReaderProcOverflowCR:
; zero-terminate buffer (last position)
                LFSR    FSR1,CommandStringBufferEnd
                CLRF    INDF1
                BRA     CMD_ReaderProcCR01
CMD_ReaderProcBS:
                MOVF    CMD_RDR_ByteCounter,w
                BZ      CMD_ReaderProcBS1
                DECF    CMD_RDR_ByteCounter,f
; delete char on "terminal"
                MOVLW   BS
                CALL    CMD_ReaderSendChar
                MOVLW   ' '
                CALL    CMD_ReaderSendChar
                MOVLW   BS
                CALL    CMD_ReaderSendChar
CMD_ReaderProcBS1:
                BRA     CMD_ReaderProcRet
CMD_ReaderProcESC:
                CALL    CMD_SendCRLF
; prepare for a new command
                CALL    CMD_ReaderInit
                BRA     CMD_ReaderProcRetCR
CMD_ReaderProcOverflow:
; do nothing
CMD_ReaderProcRet:
; restore FSR1
        MOVF    CMD_RDR_KeepFSR1H,w
        MOVWF   FSR1H
        MOVF    CMD_RDR_KeepFSR1L,w
        MOVWF   FSR1L
; restore WREG
                MOVF    CMD_TempChar,w
                BCF     STATUS,Z
                RETURN
CMD_ReaderProcRetCR:
; restore FSR1
        MOVF    CMD_RDR_KeepFSR1H,w
        MOVWF   FSR1H
        MOVF    CMD_RDR_KeepFSR1L,w
        MOVWF   FSR1L
; restore WREG
                MOVF    CMD_TempChar,w
                BSF     STATUS,Z
                RETURN

;--------------------------------------------------------------------
CMD_SendCRLF:
                MOVLW   CR
                CALL    CMD_ReaderSendChar
                MOVLW   LF
                CALL    CMD_ReaderSendChar
                RETURN

;--------------------------------------------------------------------
; ('0'..'9', 'A'..'Z', '..'z, '_', ' ', '=', '?')
CheckCharValidity:
                MOVWF   TempChar
#if 0
                MOVLW   ' '
                SUBWF   TempChar,w
                BZ      CheckCharValidityOk

                MOVLW   '_'
                SUBWF   TempChar,w
                BZ      CheckCharValidityOk

                MOVLW   '='
                SUBWF   TempChar,w
                BZ      CheckCharValidityOk

                MOVLW   '?'
                SUBWF   TempChar,w
                BZ      CheckCharValidityOk

                MOVLW   '0'
                SUBWF   TempChar,w
                BNC     CheckCharValidity00
                MOVF    TempChar,w
                SUBLW   '9'
                BNC     CheckCharValidity00
                BRA     CheckCharValidityOk     ; '0'..'9'

CheckCharValidity00:
                MOVLW   'A'
                SUBWF   TempChar,w
                BNC     CheckCharValidity01
                MOVF    TempChar,w
                SUBLW   'Z'
                BNC     CheckCharValidity01
                BRA     CheckCharValidityOk     ; 'A'..'Z'

CheckCharValidity01:
                MOVLW   'a'
                SUBWF   TempChar,w
                BNC     CheckCharValidity02
                MOVF    TempChar,w
                SUBLW   'z'
                BNC     CheckCharValidity02
                BRA     CheckCharValidityOk     ; 'a'..'z'

CheckCharValidity02:
#else
                MOVLW   0x20    ; ' '
                SUBWF   TempChar,w
                BNC     CheckCharValidityErr
                MOVF    TempChar,w
                SUBLW   0x7F
                BNC     CheckCharValidityErr
                BRA     CheckCharValidityOk     ; ' '..[0x7F]
#endif
CheckCharValidityOk:
                MOVF    TempChar,w
                BSF     STATUS,Z
                RETURN
CheckCharValidityErr:
                MOVF    TempChar,w
                BCF     STATUS,Z
                RETURN

;--------------------------------------------------------------------
; in: WREG=char to send
; in: CMD_OutputDevice - where to
CMD_SendChar:
CMD_ReaderSendChar:
        MOVWF   CMD_TempChar1
                MOVLW   _NULL
                SUBWF   CMD_OutputDevice,w
                BZ      CMD_ReaderSendCharNull
                MOVLW   _SERIAL1_OUTPUT
                SUBWF   CMD_OutputDevice,w
                BZ      CMD_ReaderSendCharSerial1
                MOVLW   _SERIAL2_OUTPUT
                SUBWF   CMD_OutputDevice,w
                BZ      CMD_ReaderSendCharSerial2
                MOVLW   _MODEM_OUTPUT
                SUBWF   CMD_OutputDevice,w
                BZ      CMD_ReaderSendCharModem
; unsupported output device
                MOVLW   _IncorrectOutputDeviceError
                GOTO    CriticalErrorHalt
CMD_ReaderSendCharNull:
                BRA     CMD_ReaderSendCharRet
CMD_ReaderSendCharSerial1:
        MOVF    CMD_TempChar1,w
                GOTO    PutByteToTX1_Queue
CMD_ReaderSendCharSerial2:
        MOVF    CMD_TempChar1,w
                GOTO    PutByteToTX2_Queue
CMD_ReaderSendCharModem:
        MOVF    CMD_TempChar1,w
                GOTO    PutByteToMTX_Queue
CMD_ReaderSendCharRet:
        MOVF    CMD_TempChar1,w
                RETURN

;--------------------------------------------------------------------
; in: CMD_OutputDevice
; sends out TX queue
CMD_FlushOut:
; keep WREG
                MOVWF   CMD_TempChar1

                MOVLW   _NULL
                SUBWF   CMD_OutputDevice,w
                BZ      CMD_FlushOutNull
                MOVLW   _SERIAL1_OUTPUT
                SUBWF   CMD_OutputDevice,w
                BZ      CMD_FlushOutSerial1
                MOVLW   _SERIAL2_OUTPUT
                SUBWF   CMD_OutputDevice,w
                BZ      CMD_FlushOutSerial2
                MOVLW   _MODEM_OUTPUT
                SUBWF   CMD_OutputDevice,w
                BZ      CMD_FlushOutModem
; unsupported output device
                MOVLW   _IncorrectOutputDeviceError
                GOTO    CriticalErrorHalt
CMD_FlushOutNull:
                BRA     CMD_FlushOutRet
CMD_FlushOutSerial1:
                CALL    RX_TX1
                CALL    TX1_QueueStatusEmpty
                BNZ     CMD_FlushOutSerial1            ; still data to be sent
                BRA     CMD_FlushOutRet
CMD_FlushOutSerial2:
                CALL    RX_TX2
                CALL    TX2_QueueStatusEmpty
                BNZ     CMD_FlushOutSerial2            ; still data to be sent
                BRA     CMD_FlushOutRet
CMD_FlushOutModem:
                CALL    MRX_TX
                CALL    MTX_QueueStatusEmpty
                BNZ     CMD_FlushOutModem            ; still data to be sent
                BRA     CMD_FlushOutRet
CMD_FlushOutRet:
; restore WREG
                MOVF    CMD_TempChar1,w
                RETURN

;--------------------------------------------------------------------
; in: TBLPTRH, TBLPTRL: Message address in program memory (zero-terminated string)
; mod: ByteCounter
CMD_DisplayMessage:
;                        MOVLW   0xFF
;                        MOVWF   ByteCounter
CMD_DisplayMessage01:
                        TBLRD   *+
                        MOVF    TABLAT,w
                        BZ      CMD_DisplayMessageRet
                        CLRWDT
                        CALL    CMD_SendChar
                CALL    CMD_FlushOut
;                        DECF    ByteCounter,f
;                        BZ      CMD_DisplayMessageRetErr
                        BRA     CMD_DisplayMessage01
CMD_DisplayMessageRet:
                        RETURN
CMD_DisplayMessageRetErr:
;                        MOVLW   _NoEndOfDataDetected
;                        CALL    CriticalErrorReboot
                        BRA     CMD_DisplayMessageRet

;--------------------------------------------------------------------
CMD_DisplayHexValue:
;----------------- Display Hexadecimal Value (Byte) -----------------
                        MOVWF   HexValue
                        SWAPF   HexValue,w
; process higher 4 bits
                        RCALL   CMD_DisplayHex01T
; Process lower 4 Bits
                        MOVF    HexValue,w
                        RCALL   CMD_DisplayHex01T
                        MOVF    HexValue,w
                        RETURN

;--------------------------------------------------------------------
CMD_DisplayHex01T:
                        ANDLW   0Fh
                        SUBLW   .10-1
                        BTFSC   STATUS,C
                        BRA     CMD_NumberLT
; Letter (A..F)
                        XORLW   0FFh
                        ADDLW   'A'
                        BRA     CMD_NumberL1T
CMD_NumberLT:
                        ADDLW   0F6h    ; =-10
                        XORLW   0FFh
                        ADDLW   '0'
CMD_NumberL1T:
                        BRA     CMD_ReaderSendChar

;--------------------------------------------------------------------
CMD_ReaderShowBuffer:
                LFSR    FSR1,CommandStringBuffer
CMD_ReaderShowBuffer01:
                MOVF    POSTINC1,w
                BZ      CMD_ReaderShowBuffer02
; $$$ insert range check
                CALL    CMD_ReaderSendChar
                BRA     CMD_ReaderShowBuffer01
CMD_ReaderShowBuffer02:
                RETURN

;--------------------------------------------------------------------
CMD_ReaderShowBufferM:
                LFSR    FSR1,CommandStringBuffer
CMD_ReaderShowBufferM01:
                MOVF    POSTINC1,w
                BZ      CMD_ReaderShowBufferM02
; $$$ insert range check
                CALL    PutByteToMTX_Queue
                BRA     CMD_ReaderShowBufferM01
CMD_ReaderShowBufferM02:
                RETURN

;--------------------------------------------------------------------
; in: EE_AddressH, EE_AddressL
; in: ParameterType
; prints parameter value (from EEPROM) on terminal
PrintParameterProperties:
                        MOVFF   ParameterType,temp
;x                      SWAPF   temp,f
;x                      MOVLW   0x07
;x                      ANDWF   temp,f

                        MOVLW   TYPE_BOOLEAN
                        SUBWF   temp,w
                        BZ      PrintTermParamBoolean
                        MOVLW   TYPE_BYTE
                        SUBWF   temp,w
                        BZ      PrintTermParamByte
                        MOVLW   TYPE_WORD
                        SUBWF   temp,w
                        BZ      PrintTermParamWord
                        MOVLW   TYPE_STRING
                        SUBWF   temp,w
                        BZ      PrintTermParamString
                        BRA     PrintTermParamRetErr
; not currently implemented
PrintTermParamBoolean:
                        CALL    IntEE_Read                      ;
                        CALL    CMD_DisplayHexValue
                        BRA     PrintTermParamRet
PrintTermParamByte:
                        CALL    IntEE_Read                      ;
                        CALL    CMD_DisplayHexValue
                        BRA             PrintTermParamRet
; not currently implemented
PrintTermParamWord:
                        BRA     PrintTermParamRet
PrintTermParamString:
; prevent infinite loop when 0x00 (end-of-string) not found
                        MOVLW   0xFF
                        MOVWF   ParameterLength
PrintTermParamString01:
                        CALL    IntEE_Read                      ;
                        BZ      PrintTermParamString02
                        CALL    CMD_SendChar
                        CALL    IncIntEE_Address
                        DECF    ParameterLength,f
                        BTFSS   STATUS,Z
                        BRA     PrintTermParamString01
                        MOVLW   _TooLongParameterError
                        CALL    CriticalError
                        BRA     PrintTermParamRetErr
PrintTermParamString02:
                        BRA     PrintTermParamRet
PrintTermParamRetErr:
PrintTermParamRet:
                        RETURN

;--------------------------------------------------------------------
ShowCounters:
                        CALL    CMD_SendCRLF
#if 0
; show current inputs state
                        MOVLW   HIGH    CurrentInputsDataMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     CurrentInputsDataMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
; show data
                        LFSR    FSR1,InputPortsArea
; 32 channels = 4 bytes
                        MOVF    POSTINC1,W
                        CALL    CMD_DisplayHexValue
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVF    POSTINC1,W
                        CALL    CMD_DisplayHexValue
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVF    POSTINC1,W
                        CALL    CMD_DisplayHexValue
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVF    POSTINC1,W
                        CALL    CMD_DisplayHexValue
                        MOVLW   ' '
                        CALL    CMD_SendChar

                        CALL    CMD_SendCRLF
#endif
; send "Counters" message
; show current inputs state
                        MOVLW   HIGH    CountersMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     CountersMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage

                        LFSR    FSR1,SensorCounters
                        MOVLW   D'32'
                        MOVWF   TempCounter
SendSensorCounters01:
; restrict to 16 bytes per line
                        MOVLW   0x0F
                        ANDWF   TempCounter,w
                        BTFSC   STATUS,Z
                        CALL    CMD_SendCRLF

                        MOVF    POSTINC1,w
                        CALL    CMD_DisplayHexValue
                        MOVLW   ' '

                        CALL    CMD_ReaderSendChar
                        DECFSZ  TempCounter,f
                        BRA     SendSensorCounters01
                        CALL    CMD_SendCRLF
                        RETURN
;--------------------------------------------------------------------
SendSensorCounters:
                        CALL    CMD_SendCRLF
#if 0

#else
; alternative format for testing
; check counters for each sensor
                        LFSR    FSR1,SensorCounters
                        MOVLW   0x00
                        MOVWF   TempCounter
			BCF	ModemFlags,_OutFlag
SendSensorCounterLoop01:
                        MOVF    INDF1,w
                        BZ      SendSensorCounterLoop01f        ; go to next counter
                        MOVWF   BitMask         ; counter data
#if 1
; added 2007-0821
			INCF	TempCounter,w
			MOVFF	WREG,SensorNumber
; keep FSR1
			MOVFF	FSR1H,TempKeepFSR1H
			MOVFF	FSR1L,TempKeepFSR1L
			CALL	ReadLastSensorState
; restore FSR1
			MOVFF	TempKeepFSR1L,FSR1L
			MOVFF	TempKeepFSR1H,FSR1H

			BSF	ModemFlags,_OutFlag
			BTFSC	STATUS,Z
			BCF	ModemFlags,_OutFlag
; sensor state=1
			MOVLW	(1<<_OutFlag)
			BTFSC	BitMask,0
			XORWF	ModemFlags,f

			BTG	ModemFlags,_OutFlag
#endif
SendSensorCounterLoop01s:
                        CALL    LogSerialNumber
                        CALL    LogSiteID
                        MOVLW   '@'
                        CALL    CMD_SendChar

                        INCF    TempCounter,w
                        CALL    CMD_DisplaySensorName
                MOVLW   ':'
                CALL    CMD_SendChar
; 
;                        BTFSS   ModemFlags,_OutFlag
                        MOVLW   '0'
                        BTFSC   ModemFlags,_OutFlag
                        MOVLW   '1'
                        CALL    CMD_SendChar

			BTG	ModemFlags,_OutFlag
;
                        CALL    CMD_SendCRLF
                        CALL    CMD_FlushOut
                        DECF    BitMask,f       ; counter data
                        BZ      SendSensorCounterLoop01f

                        BRA     SendSensorCounterLoop01s
SendSensorCounterLoop01f:
                        MOVF    POSTINC1,w      ; dummy read
                        INCF    TempCounter,f
                        MOVLW   D'32'
                        SUBWF   TempCounter,w
                        BZ      SendSensorCounterLoop01x
                        BRA     SendSensorCounterLoop01
SendSensorCounterLoop01x:
#endif
                        RETURN

;--------------------------------------------------------------------
CurrentInputsDataMessage:
                        DB      'C','u'
                        DB      'r','r'
                        DB      'e','n'
                        DB      't',' '
                        DB      'i','n'
                        DB      'p','u'
                        DB      't','s'
                        DB      ' ','d'
                        DB      'a','t'
                        DB      'a',':'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
CountersMessage:
                        DB      'C','o'
                        DB      'u','n'
                        DB      't','e'
                        DB      'r','s'
                        DB      ':',0x00
