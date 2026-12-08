#if 1
; set default EEi_PASSWORD_FROM_SEB to "123"
                        MOVLW   HIGH    _EEi_PASSWORD_FROM_SEB
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_PASSWORD_FROM_SEB
                        MOVWF   iEE_AddressL
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        MOVLW   '3'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc

                        CALL    ExpectPasswordInit
		MOVLW	'1'
                        CALL    ExpectPassword
		MOVLW	'2'
                        CALL    ExpectPassword
		MOVLW	'3'
                        CALL    ExpectPassword
		MOVLW	CR
                        CALL    ExpectPassword

		CALL	VerifyPasswordFromSEB
	HALT

        LFSR    FSR1,CommandStringBuffer
        MOVLW   'U'
        MOVWF   POSTINC1
        MOVLW   D'1'
        MOVWF   CMD_RDR_ByteCounter
        MOVLW   CR
        MOVWF   CMD_TempChar
        CALL    CMD_ReaderProcCR
        HALT

JustTest:
        CALL    ExpectConnectInit
        MOVLW   CR
        CALL    ExpectConnect
        MOVLW   LF
        CALL    ExpectConnect
        MOVLW   'O'
        CALL    ExpectConnect
        MOVLW   'K'
        CALL    ExpectConnect
        MOVLW   CR
        CALL    ExpectConnect
        MOVLW   'C'
        CALL    ExpectConnect
        MOVLW   'O'
        CALL    ExpectConnect
        MOVLW   'N'
        CALL    ExpectConnect
        MOVLW   'N'
        CALL    ExpectConnect
        MOVLW   'E'
        CALL    ExpectConnect
        MOVLW   'C'
        CALL    ExpectConnect
        MOVLW   'T'
        CALL    ExpectConnect
        MOVLW   ' '
        CALL    ExpectConnect
        MOVLW   '3'
        CALL    ExpectConnect
        MOVLW   '3'
        CALL    ExpectConnect
        MOVLW   '6'
        CALL    ExpectConnect
        MOVLW   '0'
        CALL    ExpectConnect
        MOVLW   '0'
        CALL    ExpectConnect
        MOVLW   CR
        CALL    ExpectConnect
        MOVLW   LF
        CALL    ExpectConnect
        MOVLW   CR
        CALL    ExpectConnect
        MOVLW   LF
        CALL    ExpectConnect
        MOVLW   'P'
        CALL    ExpectConnect
        MOVLW   'R'
        CALL    ExpectConnect
        MOVLW   'O'
        CALL    ExpectConnect
        MOVLW   'T'
        CALL    ExpectConnect
        MOVLW   'O'
        CALL    ExpectConnect
        MOVLW   'C'
        CALL    ExpectConnect
        MOVLW   'O'
        CALL    ExpectConnect
        MOVLW   'L'
        CALL    ExpectConnect
        MOVLW   ':'
        CALL    ExpectConnect
        MOVLW   'V'
        CALL    ExpectConnect
        MOVLW   '4'
        CALL    ExpectConnect
        MOVLW   '2'
        CALL    ExpectConnect
        MOVLW   'b'
        CALL    ExpectConnect
        MOVLW   'i'
        CALL    ExpectConnect
        MOVLW   's'
        CALL    ExpectConnect
        MOVLW   CR
        CALL    ExpectConnect
        MOVLW   LF
        CALL    ExpectConnect

        HALT

        CALL    SetDefaultsSoft

        CALL    SendDialoutStringToModem

        CALL    CMD_ReaderInit
        CALL    SetCMD_OutputDeviceToModem

        MOVLW   '1'
        CALL    CMD_ReaderProc
        MOVLW   '0'
        CALL    CMD_ReaderProc
        MOVLW   BS
        CALL    CMD_ReaderProc
        MOVLW   CR
        CALL    CMD_ReaderProc
        HALT

        MOVLW   0x00
        CALL    CheckCharValidity
        MOVLW   'A'
        CALL    CheckCharValidity
        MOVLW   'A'-1
        CALL    CheckCharValidity
        MOVLW   'Z'-1
        CALL    CheckCharValidity
        MOVLW   'Z'
        CALL    CheckCharValidity
        MOVLW   'Z'+1
        CALL    CheckCharValidity
        HALT
; deleteme
        CALL    ExpectConnectInit
        MOVLW   CR
        CALL    ExpectConnect
        MOVLW   CR
        CALL    ExpectConnect
        MOVLW   LF
        CALL    ExpectConnect
        MOVLW   'C'
        CALL    ExpectConnect
        MOVLW   'O'
        CALL    ExpectConnect
        MOVLW   'N'
        CALL    ExpectConnect
        MOVLW   'N'
        CALL    ExpectConnect
        MOVLW   'E'
        CALL    ExpectConnect
        MOVLW   'C'
        CALL    ExpectConnect
        MOVLW   'T'
        CALL    ExpectConnect
        MOVLW   ' '
        CALL    ExpectConnect
        MOVLW   '3'
        CALL    ExpectConnect
        MOVLW   '3'
        CALL    ExpectConnect
        MOVLW   '6'
        CALL    ExpectConnect
        MOVLW   '0'
        CALL    ExpectConnect
        MOVLW   '0'
        CALL    ExpectConnect
        MOVLW   CR
        CALL    ExpectConnect
        MOVLW   LF
        CALL    ExpectConnect

        MOVLW   CR
        CALL    ExpectConnect
        MOVLW   LF
        CALL    ExpectConnect
        MOVLW   'P'
        CALL    ExpectConnect
        MOVLW   'R'
        CALL    ExpectConnect
        MOVLW   'O'
        CALL    ExpectConnect
        MOVLW   'T'
        CALL    ExpectConnect
        MOVLW   'O'
        CALL    ExpectConnect
        MOVLW   'C'
        CALL    ExpectConnect
        MOVLW   'O'
        CALL    ExpectConnect
        MOVLW   'L'
        CALL    ExpectConnect
        MOVLW   ':'
        CALL    ExpectConnect
        MOVLW   'v'
        CALL    ExpectConnect
        MOVLW   '4'
        CALL    ExpectConnect
        MOVLW   '2'
        CALL    ExpectConnect
        MOVLW   '.'
        CALL    ExpectConnect
        MOVLW   'b'
        CALL    ExpectConnect
        MOVLW   'i'
        CALL    ExpectConnect
        MOVLW   's'
        CALL    ExpectConnect
        MOVLW   CR
        CALL    ExpectConnect
        MOVLW   LF
        CALL    ExpectConnect
        MOVLW   CR
        CALL    ExpectConnect
        MOVLW   LF
        CALL    ExpectConnect
        HALT
                CALL    ReadSensorsInit
                                MOVLW   HIGH    PrevSensorStateBuffer
                                MOVWF   FSR0H
                                MOVLW   LOW             PrevSensorStateBuffer
                                MOVWF   FSR0L
                                MOVLW   0x02
                                MOVWF   INDF0

                                MOVLW   HIGH    CurrentSensorStateBuffer
                                MOVWF   FSR1H
                                MOVLW   LOW             CurrentSensorStateBuffer
                                MOVWF   FSR1L
                                MOVLW   0x02
                                MOVWF   INDF1

                CALL    ReadSensors
                HALT
#endif

#if 0
; DEBUG
; Display string
                        LFSR    FSR1,TerminalTextBuffer
                        MOVLW   's'
                        MOVWF   POSTINC1
                        MOVLW   'e'
                        MOVWF   POSTINC1
                        MOVLW   't'
                        MOVWF   POSTINC1
                        MOVLW   ' '
                        MOVWF   POSTINC1
                        MOVLW   'S'
                        MOVWF   POSTINC1
                        MOVLW   'i'
                        MOVWF   POSTINC1
                        MOVLW   't'
                        MOVWF   POSTINC1
                        MOVLW   'e'
                        MOVWF   POSTINC1
                        MOVLW   '_'
                        MOVWF   POSTINC1
                        MOVLW   'i'
                        MOVWF   POSTINC1
                        MOVLW   'd'
                        MOVWF   POSTINC1
                        MOVLW   '='
                        MOVWF   POSTINC1
                        MOVLW   'M'
                        MOVWF   POSTINC1
                        MOVLW   'Y'
                        MOVWF   P OSTINC1
                        MOVLW   0x00
                        MOVWF   POSTINC1
                CALL    CommandParser
                HALT
#endif
