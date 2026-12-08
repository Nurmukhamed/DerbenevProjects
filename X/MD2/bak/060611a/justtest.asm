#if 1
        CALL    ER_Init

        CALL    InitSerial1
        MOVLW   0x00
        CALL    ER_iPutByteToRX1_Queue
        CALL    ER_GetByteFromRX1_Queue

loop:
        MOVLW   0x00
        CALL    ER_iPutByteToRX1_Queue
        CALL    ER_iPutByteToRX1_Queue
        CALL    ER_iPutByteToRX1_Queue
        CALL    ER_iPutByteToRX1_Queue

        CALL    ER_GetByteFromRX1_Queue
        CALL    ER_GetByteFromRX1_Queue
        CALL    ER_GetByteFromRX1_Queue
        CALL    ER_GetByteFromRX1_Queue

        CALL    ER_iPutByteToRX1_Queue
        CALL    ER_GetByteFromRX1_Queue
        BRA     loop


        MOVLW   0x06
        CALL    ER_iPutByteToRX1_Queue
        MOVLW   0x07
        CALL    ER_iPutByteToRX1_Queue
        MOVLW   0x08
        CALL    ER_iPutByteToRX1_Queue

        CALL    ER_GetByteFromRX1_Queue
        CALL    ER_GetByteFromRX1_Queue
        CALL    ER_GetByteFromRX1_Queue
        CALL    ER_GetByteFromRX1_Queue

        HALT
        MOVLW   0x09
        CALL    ER_iPutByteToRX1_Queue
        MOVLW   0x0A
        CALL    ER_iPutByteToRX1_Queue

        CALL    ER_GetByteFromRX1_Queue
        CALL    ER_GetByteFromRX1_Queue
        CALL    ER_GetByteFromRX1_Queue
        CALL    ER_GetByteFromRX1_Queue
        CALL    ER_GetByteFromRX1_Queue

        MOVLW   0x0B
        CALL    ER_iPutByteToRX1_Queue
        MOVLW   0x0C
        CALL    ER_iPutByteToRX1_Queue
        MOVLW   0x0D
        CALL    ER_iPutByteToRX1_Queue
        MOVLW   0x0E
        CALL    ER_iPutByteToRX1_Queue
        MOVLW   0x0F
        CALL    ER_iPutByteToRX1_Queue
        MOVLW   0x10
        CALL    ER_iPutByteToRX1_Queue

        CALL    ER_GetByteFromRX1_Queue
        HALT
        MOVLW   0x02
        CALL    ER_iPutByteToRX1_Queue
        MOVLW   0x03
        CALL    ER_iPutByteToRX1_Queue
        MOVLW   0x04
        CALL    ER_iPutByteToRX1_Queue

        CALL    ER_GetByteFromRX1_Queue
        CALL    ER_GetByteFromRX1_Queue
        CALL    ER_GetByteFromRX1_Queue
        CALL    ER_GetByteFromRX1_Queue
        CALL    ER_GetByteFromRX1_Queue
        HALT

        MOVLW   0x00
        MOVFF   WREG,ER_DataPointerG
        MOVLW   0x00
        MOVFF   WREG,ER_DataPointerH
        MOVLW   0x0B
        MOVFF   WREG,ER_DataPointerL

        MOVLW   0x00
        MOVFF   WREG,ER_DataCounterG
        MOVLW   0x00
        MOVFF   WREG,ER_DataCounterH
        MOVLW   0x20
        MOVFF   WREG,ER_DataCounterL


; Replace last character in buffer by '*' to indicate an overflow condition
; calculate address of last character location
                        MOVFF   ER_DataPointerG,SRAM_AddressG
                        MOVFF   ER_DataPointerH,SRAM_AddressH
                        MOVFF   ER_DataPointerL,SRAM_AddressL

; SRAM_Address+=DataCounter
                        MOVFF   ER_DataCounterL,temp
                        MOVFF   SRAM_AddressL,WREG
                        ADDWF   temp,w
                        MOVFF   WREG,SRAM_AddressL

                        MOVFF   ER_DataCounterH,temp
                        MOVFF   SRAM_AddressH,WREG
                        ADDWFC  temp,w
                        MOVFF   WREG,SRAM_AddressH

                        MOVFF   ER_DataCounterG,temp
                        MOVFF   SRAM_AddressG,WREG
                        ADDWFC  temp,w
                        MOVFF   WREG,SRAM_AddressG

; SRAM_Address--
                        MOVFF   SRAM_AddressL,WREG
                        DECF    WREG,w
                        MOVFF   WREG,SRAM_AddressL
                        INCF    WREG,w
                        BNZ     aPB_L001

                        MOVFF   SRAM_AddressH,WREG
                        DECF    WREG,w
                        MOVFF   WREG,SRAM_AddressH
                        INCF    WREG,w
                        BNZ     aPB_L001

                        MOVFF   SRAM_AddressG,WREG
                        DECF    WREG,w
                        MOVFF   WREG,SRAM_AddressG
aPB_L001:
;
; check if location exceeds right border then count from the beginning
                        MOVFF   SRAM_AddressG,WREG
                        SUBLW   (_ER_BufferLength>>D'16')&0xFF
                        BNZ     aPB_L001a
                        MOVFF   SRAM_AddressH,WREG
                        SUBLW   (_ER_BufferLength>>D'8')&0xFF
                        BNZ     aPB_L001a
                        MOVFF   SRAM_AddressL,WREG
                        SUBLW   _ER_BufferLength&0xFF
aPB_L001a:
                        BC      aPB_L002     ; no correction needed
; select desired position from the beginning
                        MOVFF   SRAM_AddressL,WREG
                        MOVLW   _ER_BufferLength&0xFF
                        SUBWF   temp,w
                        MOVFF   WREG,SRAM_AddressL

                        MOVFF   SRAM_AddressH,WREG
                        MOVLW   (_ER_BufferLength>>D'8')&0xFF
                        SUBWFB  temp,w
                        MOVFF   SRAM_AddressH,WREG

                        MOVFF   SRAM_AddressG,WREG
                        MOVLW   (_ER_BufferLength>>D'16')&0xFF
                        SUBWFB  temp,w
                        MOVFF   SRAM_AddressG,WREG
aPB_L002:

                halt


                        MOVLW   0x01
                        CALL    ER_PutByte
                        CALL    ER_GetByte

                        CALL    ER_PutByte
                        CALL    ER_GetByte
                        CALL    ER_PutByte
                        CALL    ER_GetByte
                        CALL    ER_PutByte
                        CALL    ER_GetByte
                        CALL    ER_PutByte
                        CALL    ER_GetByte
                        CALL    ER_PutByte
                        CALL    ER_GetByte
                        CALL    ER_PutByte
                        CALL    ER_GetByte
                        CALL    ER_PutByte
                        CALL    ER_GetByte
                        CALL    ER_PutByte
                        CALL    ER_GetByte


                        CALL    ER_PutByte
                        CALL    ER_PutByte
                        CALL    ER_PutByte
                        CALL    ER_PutByte

                        CALL    ER_PutByte
                        CALL    ER_PutByte
                        CALL    ER_PutByte
                        CALL    ER_PutByte
                        CALL    ER_PutByte

                        CALL    ER_GetByte
                        CALL    ER_GetByte
                        CALL    ER_GetByte
                        CALL    ER_GetByte
                        CALL    ER_GetByte

                        CALL    ER_GetByte
                        CALL    ER_GetByte
                        CALL    ER_GetByte
                        CALL    ER_GetByte
                        CALL    ER_GetByte

                        CALL    ER_GetByte
                        CALL    ER_GetByte
                        CALL    ER_GetByte
                        CALL    ER_GetByte
                        CALL    ER_GetByte
                        CALL    ER_GetByte
                        CALL    ER_GetByte
                        CALL    ER_GetByte


        CALL    ExpectTildaInit
        MOVLW   ' '
        CALL    ExpectTilda
        MOVLW   '~'
        CALL    ExpectTilda
        CALL    ExpectTildaInit
        MOVLW   ' '
        CALL    ExpectTilda
        MOVLW   '~'
        CALL    ExpectTilda
        MOVLW   '~'
        CALL    ExpectTilda
        MOVLW   '~'
        CALL    ExpectTilda
        MOVLW   '~'
        CALL    ExpectTilda
        MOVLW   '~'
        CALL    ExpectTilda
        MOVLW   '~'
        CALL    ExpectTilda
        MOVLW   '~'
        CALL    ExpectTilda
        MOVLW   '~'
        CALL    ExpectTilda
        MOVLW   '~'
        CALL    ExpectTilda
        MOVLW   '~'
        CALL    ExpectTilda
        MOVLW   '~'
        CALL    ExpectTilda
        HALT

                        CALL    XmodemProcessInit
        MOVLW   0x01    ; SOH
        CALL    XmodemProcess
        MOVLW   0x01    ; PN
        CALL    XmodemProcess
        MOVLW   0xFE    ; 0xFF-PN
        CALL    XmodemProcess
; data
        MOVLW   0x00
        CALL    XmodemProcess
        MOVLW   0x01
        CALL    XmodemProcess
        MOVLW   0x02
        CALL    XmodemProcess
        MOVLW   0x03
        CALL    XmodemProcess
        MOVLW   0x04
        CALL    XmodemProcess
        MOVLW   0x05
        CALL    XmodemProcess
        MOVLW   0x06
        CALL    XmodemProcess
        MOVLW   0x07
        CALL    XmodemProcess
        MOVLW   0x08
        CALL    XmodemProcess
        MOVLW   0x09
        CALL    XmodemProcess
        MOVLW   0x0A
        CALL    XmodemProcess
        MOVLW   0x0B
        CALL    XmodemProcess
        MOVLW   0x0C
        CALL    XmodemProcess
        MOVLW   0x0D
        CALL    XmodemProcess
        MOVLW   0x0E
        CALL    XmodemProcess
        MOVLW   0x0F
        CALL    XmodemProcess


        MOVLW   0x10
        CALL    XmodemProcess
        MOVLW   0x11
        CALL    XmodemProcess
        MOVLW   0x12
        CALL    XmodemProcess
        MOVLW   0x13
        CALL    XmodemProcess
        MOVLW   0x14
        CALL    XmodemProcess
        MOVLW   0x15
        CALL    XmodemProcess
        MOVLW   0x16
        CALL    XmodemProcess
        MOVLW   0x17
        CALL    XmodemProcess
        MOVLW   0x18
        CALL    XmodemProcess
        MOVLW   0x19
        CALL    XmodemProcess
        MOVLW   0x1A
        CALL    XmodemProcess
        MOVLW   0x1B
        CALL    XmodemProcess
        MOVLW   0x1C
        CALL    XmodemProcess
        MOVLW   0x1D
        CALL    XmodemProcess
        MOVLW   0x1E
        CALL    XmodemProcess
        MOVLW   0x1F
        CALL    XmodemProcess


        MOVLW   0x20
        CALL    XmodemProcess
        MOVLW   0x21
        CALL    XmodemProcess
        MOVLW   0x22
        CALL    XmodemProcess
        MOVLW   0x23
        CALL    XmodemProcess
        MOVLW   0x24
        CALL    XmodemProcess
        MOVLW   0x25
        CALL    XmodemProcess
        MOVLW   0x26
        CALL    XmodemProcess
        MOVLW   0x27
        CALL    XmodemProcess
        MOVLW   0x28
        CALL    XmodemProcess
        MOVLW   0x29
        CALL    XmodemProcess
        MOVLW   0x2A
        CALL    XmodemProcess
        MOVLW   0x2B
        CALL    XmodemProcess
        MOVLW   0x2C
        CALL    XmodemProcess
        MOVLW   0x2D
        CALL    XmodemProcess
        MOVLW   0x2E
        CALL    XmodemProcess
        MOVLW   0x2F
        CALL    XmodemProcess


        MOVLW   0x30
        CALL    XmodemProcess
        MOVLW   0x31
        CALL    XmodemProcess
        MOVLW   0x32
        CALL    XmodemProcess
        MOVLW   0x33
        CALL    XmodemProcess
        MOVLW   0x34
        CALL    XmodemProcess
        MOVLW   0x35
        CALL    XmodemProcess
        MOVLW   0x36
        CALL    XmodemProcess
        MOVLW   0x37
        CALL    XmodemProcess
        MOVLW   0x38
        CALL    XmodemProcess
        MOVLW   0x39
        CALL    XmodemProcess
        MOVLW   0x3A
        CALL    XmodemProcess
        MOVLW   0x3B
        CALL    XmodemProcess
        MOVLW   0x3C
        CALL    XmodemProcess
        MOVLW   0x3D
        CALL    XmodemProcess
        MOVLW   0x3E
        CALL    XmodemProcess
        MOVLW   0x3F
        CALL    XmodemProcess


        MOVLW   0x40
        CALL    XmodemProcess
        MOVLW   0x41
        CALL    XmodemProcess
        MOVLW   0x42
        CALL    XmodemProcess
        MOVLW   0x43
        CALL    XmodemProcess
        MOVLW   0x44
        CALL    XmodemProcess
        MOVLW   0x45
        CALL    XmodemProcess
        MOVLW   0x46
        CALL    XmodemProcess
        MOVLW   0x47
        CALL    XmodemProcess
        MOVLW   0x48
        CALL    XmodemProcess
        MOVLW   0x49
        CALL    XmodemProcess
        MOVLW   0x4A
        CALL    XmodemProcess
        MOVLW   0x4B
        CALL    XmodemProcess
        MOVLW   0x4C
        CALL    XmodemProcess
        MOVLW   0x4D
        CALL    XmodemProcess
        MOVLW   0x4E
        CALL    XmodemProcess
        MOVLW   0x4F
        CALL    XmodemProcess


        MOVLW   0x50
        CALL    XmodemProcess
        MOVLW   0x51
        CALL    XmodemProcess
        MOVLW   0x52
        CALL    XmodemProcess
        MOVLW   0x53
        CALL    XmodemProcess
        MOVLW   0x54
        CALL    XmodemProcess
        MOVLW   0x55
        CALL    XmodemProcess
        MOVLW   0x56
        CALL    XmodemProcess
        MOVLW   0x57
        CALL    XmodemProcess
        MOVLW   0x58
        CALL    XmodemProcess
        MOVLW   0x59
        CALL    XmodemProcess
        MOVLW   0x5A
        CALL    XmodemProcess
        MOVLW   0x5B
        CALL    XmodemProcess
        MOVLW   0x5C
        CALL    XmodemProcess
        MOVLW   0x5D
        CALL    XmodemProcess
        MOVLW   0x5E
        CALL    XmodemProcess
        MOVLW   0x5F
        CALL    XmodemProcess


        MOVLW   0x60
        CALL    XmodemProcess
        MOVLW   0x61
        CALL    XmodemProcess
        MOVLW   0x62
        CALL    XmodemProcess
        MOVLW   0x63
        CALL    XmodemProcess
        MOVLW   0x64
        CALL    XmodemProcess
        MOVLW   0x65
        CALL    XmodemProcess
        MOVLW   0x66
        CALL    XmodemProcess
        MOVLW   0x67
        CALL    XmodemProcess
        MOVLW   0x68
        CALL    XmodemProcess
        MOVLW   0x69
        CALL    XmodemProcess
        MOVLW   0x6A
        CALL    XmodemProcess
        MOVLW   0x6B
        CALL    XmodemProcess
        MOVLW   0x6C
        CALL    XmodemProcess
        MOVLW   0x6D
        CALL    XmodemProcess
        MOVLW   0x6E
        CALL    XmodemProcess
        MOVLW   0x6F
        CALL    XmodemProcess


        MOVLW   0x70
        CALL    XmodemProcess
        MOVLW   0x71
        CALL    XmodemProcess
        MOVLW   0x72
        CALL    XmodemProcess
        MOVLW   0x73
        CALL    XmodemProcess
        MOVLW   0x74
        CALL    XmodemProcess
        MOVLW   0x75
        CALL    XmodemProcess
        MOVLW   0x76
        CALL    XmodemProcess
        MOVLW   0x77
        CALL    XmodemProcess
        MOVLW   0x78
        CALL    XmodemProcess
        MOVLW   0x79
        CALL    XmodemProcess
        MOVLW   0x7A
        CALL    XmodemProcess
        MOVLW   0x7B
        CALL    XmodemProcess
        MOVLW   0x7C
        CALL    XmodemProcess
        MOVLW   0x7D
        CALL    XmodemProcess
        MOVLW   0x7E
        CALL    XmodemProcess
        MOVLW   0x7F
        CALL    XmodemProcess
; CS
        MOVLW   0xC0
        CALL    XmodemProcess

        HALT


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
                MOVLW   '1'
                        CALL    ExpectPassword
                MOVLW   '2'
                        CALL    ExpectPassword
                MOVLW   '3'
                        CALL    ExpectPassword
                MOVLW   CR
                        CALL    ExpectPassword

                CALL    VerifyPasswordFromSEB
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
