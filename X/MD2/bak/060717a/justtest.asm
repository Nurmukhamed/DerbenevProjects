#if 1
JustTest

        CALL    ER_Init

        CALL    InitSerial1
        MOVLW   0x00
        MOVFF   WREG,ER_Serial1_TX_DataPointerG
        MOVFF   WREG,ER_Serial1_TX_DataPointerH
        MOVFF   WREG,ER_Serial1_TX_DataPointerL

; verify DataCounter
                        MOVFF   ER_Serial1_RX_DataCounterG,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferLength>>D'16')&0xFF
                        BNZ     AiER_ChkRX1_DataCounterValidity
                        MOVFF   ER_Serial1_RX_DataCounterH,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferLength>>D'8')&0xFF
                        BNZ     AiER_ChkRX1_DataCounterValidity
                        MOVFF   ER_Serial1_RX_DataCounterL,WREG
                        SUBLW   _ER_SERIAL1_RX_BufferLength&0xFF
                        BZ      AiER_ChkRX1_DataCounterValOk
AiER_ChkRX1_DataCounterValidity:
                        BNC     AiER_ChkRX1_DataCntrValidityErr
AiER_ChkRX1_DataCounterValOk:
; verified OK
                        BCF     STATUS,Z

                HALT
AiER_ChkRX1_DataCntrValidityErr:
                HALT
#endif
