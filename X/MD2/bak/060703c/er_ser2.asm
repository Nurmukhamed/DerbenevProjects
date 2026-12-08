;--------------------------------------------------------------------
; external SRAM data buffer support
; SERIAL2 routines

; Routines:
; ER_Serial2_Init

;--------------------------------------------------------------------
; External RAM Buffered routines
; Date: 2006-0608

; used memory:
;

;--------------------------------------------------------------------
; Routines:
;ER_Init - 
;ER_CheckStatusFull - checks if SRAM buffer is full
;ER_CheckStatusEmpty - checks if SRAM buffer is empty
;ER_PutByte
;ER_GetByte

;--------------------------------------------------------------------
ER_Serial2_Init:
                        MOVLW   (_ER_SERIAL2_RX_BufferBegin>>D'16')&0xFF
                        MOVFF   WREG,ER_Serial2_RX_DataPointerG
                        MOVLW   (_ER_SERIAL2_RX_BufferBegin>>D'8')&0xFF
                        MOVFF   WREG,ER_Serial2_RX_DataPointerH
                        MOVLW   _ER_SERIAL2_RX_BufferBegin&0xFF
                        MOVFF   WREG,ER_Serial2_RX_DataPointerL

                        MOVLW   0x00
                        MOVFF   WREG,ER_Serial2_RX_DataCounterG
                        MOVFF   WREG,ER_Serial2_RX_DataCounterH
                        MOVFF   WREG,ER_Serial2_RX_DataCounterL


                        MOVLW   (_ER_SERIAL2_TX_BufferBegin>>D'16')&0xFF
                        MOVFF   WREG,ER_Serial2_TX_DataPointerG
                        MOVLW   (_ER_SERIAL2_TX_BufferBegin>>D'8')&0xFF
                        MOVFF   WREG,ER_Serial2_TX_DataPointerH
                        MOVLW   _ER_SERIAL2_TX_BufferBegin&0xFF
                        MOVFF   WREG,ER_Serial2_TX_DataPointerL

                        MOVLW   0x00
                        MOVFF   WREG,ER_Serial2_TX_DataCounterG
                        MOVFF   WREG,ER_Serial2_TX_DataCounterH
                        MOVFF   WREG,ER_Serial2_TX_DataCounterL
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
ER_iRX2_QueueStatusEmpty:
                        MOVFF   ER_Serial2_RX_DataCounterG,WREG
                        MOVF    WREG,w
                        BNZ     ER_iRX2_CheckStatusEmptyRet
                        MOVFF   ER_Serial2_RX_DataCounterH,WREG
                        MOVF    WREG,w
                        BNZ     ER_iRX2_CheckStatusEmptyRet
                        MOVFF   ER_Serial2_RX_DataCounterL,WREG
                        MOVF    WREG,w
ER_iRX2_CheckStatusEmptyRet:
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
ER_RX2_QueueStatusEmpty:
;                BTFSC   Flag,_InterruptsEnabled
;                BCF     INTCON,GIE
                        MOVFF   ER_Serial2_RX_DataCounterG,WREG
                        MOVF    WREG,w
                        BNZ     ER_RX2_CheckStatusEmptyRet
                        MOVFF   ER_Serial2_RX_DataCounterH,WREG
                        MOVF    WREG,w
                        BNZ     ER_RX2_CheckStatusEmptyRet
                        MOVFF   ER_Serial2_RX_DataCounterL,WREG
                        MOVF    WREG,w
ER_RX2_CheckStatusEmptyRet:
;                BTFSC   Flag,_InterruptsEnabled
;                BSF     INTCON,GIE

                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
ER_TX2_QueueStatusEmpty:
                        MOVFF   ER_Serial2_TX_DataCounterG,WREG
                        MOVF    WREG,w
                        BNZ     ER_TX2_CheckStatusEmptyRet
                        MOVFF   ER_Serial2_TX_DataCounterH,WREG
                        MOVF    WREG,w
                        BNZ     ER_TX2_CheckStatusEmptyRet
                        MOVFF   ER_Serial2_TX_DataCounterL,WREG
                        MOVF    WREG,w
ER_TX2_CheckStatusEmptyRet:
                        RETURN

;--------------------------------------------------------------------
; out: Zero flag is set if error
ER_ChkTX2_DataPointersIntegrity:
;                BCF     INTCON,GIE
; DataPointer should be within specified range from beginning to end address
                        MOVFF   ER_Serial2_TX_DataPointerG,temp
                        MOVLW   (_ER_SERIAL2_TX_BufferBegin>>D'16')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_ChkTX2_DataPointer01

                        MOVFF   ER_Serial2_TX_DataPointerH,temp
                        MOVLW   (_ER_SERIAL2_TX_BufferBegin>>D'8')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_ChkTX2_DataPointer01

                        MOVFF   ER_Serial2_TX_DataPointerL,temp
                        MOVLW   _ER_SERIAL2_TX_BufferBegin&0xFF
                        SUBWF   temp,w
ER_ChkTX2_DataPointer01:
                        BNC     ER_ChkTX2_DataPtrValidityErrP

                        MOVFF   ER_Serial2_TX_DataPointerG,WREG
                        SUBLW   (_ER_SERIAL2_TX_BufferEnd>>D'16')&0xFF
                        BNZ     ER_ChkTX2_DataPointer02
                        MOVFF   ER_Serial2_TX_DataPointerH,WREG
                        SUBLW   (_ER_SERIAL2_TX_BufferEnd>>D'8')&0xFF
                        BNZ     ER_ChkTX2_DataPointer02
                        MOVFF   ER_Serial2_TX_DataPointerL,WREG
                        SUBLW   _ER_SERIAL2_TX_BufferEnd&0xFF
ER_ChkTX2_DataPointer02:
                        BNC     ER_ChkTX2_DataPtrValidityErrP


; verify DataCounter
                        MOVFF   ER_Serial2_TX_DataCounterG,WREG
                        SUBLW   (_ER_SERIAL2_TX_BufferLength>>D'16')&0xFF
                        BNZ     ER_ChkTX2_DataCounterValidity
                        MOVFF   ER_Serial2_TX_DataCounterH,WREG
                        SUBLW   (_ER_SERIAL2_TX_BufferLength>>D'8')&0xFF
                        BNZ     ER_ChkTX2_DataCounterValidity
                        MOVFF   ER_Serial2_TX_DataCounterL,WREG
                        SUBLW   _ER_SERIAL2_TX_BufferLength&0xFF
ER_ChkTX2_DataCounterValidity:
                        BNC     ER_ChkTX2_DataPtrValidityErrC
; verified OK
;                BSF     INTCON,GIE
                        BCF     STATUS,Z
                        RETLW   0xFF
ER_ChkTX2_DataPtrValidityErrP:
; Unexpected condition
                MOVLW   _ER_TX2_PtrIntegrityError
                GOTO    CriticalErrorHalt
ER_ChkTX2_DataPtrValidityErrC:
; Unexpected condition
                MOVLW   _ER_TX2_CntrIntegrityError
                GOTO    CriticalErrorHalt
;                        BSF     STATUS,Z
;                        RETLW   0x00

;--------------------------------------------------------------------
; out: Zero flag is set if error
iER_ChkRX2_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
                        MOVFF   ER_Serial2_RX_DataPointerG,ER_iTemp
                        MOVLW   (_ER_SERIAL2_RX_BufferBegin>>D'16')&0xFF
                        SUBWF   ER_iTemp,w
                        BNZ     iER_ChkRX2_DataPointer01

                        MOVFF   ER_Serial2_RX_DataPointerH,ER_iTemp
                        MOVLW   (_ER_SERIAL2_RX_BufferBegin>>D'8')&0xFF
                        SUBWF   ER_iTemp,w
                        BNZ     iER_ChkRX2_DataPointer01

                        MOVFF   ER_Serial2_RX_DataPointerL,ER_iTemp
                        MOVLW   _ER_SERIAL2_RX_BufferBegin&0xFF
                        SUBWF   ER_iTemp,w
iER_ChkRX2_DataPointer01:
                        BNC     iER_ChkRX2_DataPtrValidityErr

                        MOVFF   ER_Serial2_RX_DataPointerG,WREG
                        SUBLW   (_ER_SERIAL2_RX_BufferEnd>>D'16')&0xFF
                        BNZ     iER_ChkRX2_DataPointer02
                        MOVFF   ER_Serial2_RX_DataPointerH,WREG
                        SUBLW   (_ER_SERIAL2_RX_BufferEnd>>D'8')&0xFF
                        BNZ     iER_ChkRX2_DataPointer02
                        MOVFF   ER_Serial2_RX_DataPointerL,WREG
                        SUBLW   _ER_SERIAL2_RX_BufferEnd&0xFF
iER_ChkRX2_DataPointer02:
                        BNC     iER_ChkRX2_DataPtrValidityErr

; verify DataCounter
                        MOVFF   ER_Serial2_RX_DataCounterG,WREG
                        SUBLW   (_ER_SERIAL2_RX_BufferLength>>D'16')&0xFF
                        BNZ     iER_ChkRX2_DataCounterValidity
                        MOVFF   ER_Serial2_RX_DataCounterH,WREG
                        SUBLW   (_ER_SERIAL2_RX_BufferLength>>D'8')&0xFF
                        BNZ     iER_ChkRX2_DataCounterValidity
                        MOVFF   ER_Serial2_RX_DataCounterL,WREG
                        SUBLW   _ER_SERIAL2_RX_BufferLength&0xFF
iER_ChkRX2_DataCounterValidity:
                        BNC     iER_ChkRX2_DataCntrValidityErr
; verified OK
                        BCF     STATUS,Z
                        RETLW   0xFF
iER_ChkRX2_DataPtrValidityErr:
; Unexpected condition
                MOVLW   _ER_RX2_PtrIntegrityError
                GOTO    CriticalErrorHalt
iER_ChkRX2_DataCntrValidityErr:
; Unexpected condition
                MOVLW   _ER_RX2_CntrIntegrityError
                GOTO    CriticalErrorHalt
;                        BSF     STATUS,Z
;                        RETLW   0x00

;--------------------------------------------------------------------
; out: Zero flag is set if error
ER_ChkRX2_DataPointersIntegrity:
                BCF     INTCON,GIE
; DataPointer should be within specified range from beginning to end address
                        MOVFF   ER_Serial2_RX_DataPointerG,temp
                        MOVLW   (_ER_SERIAL2_RX_BufferBegin>>D'16')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_ChkRX2_DataPointer01

                        MOVFF   ER_Serial2_RX_DataPointerH,temp
                        MOVLW   (_ER_SERIAL2_RX_BufferBegin>>D'8')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_ChkRX2_DataPointer01

                        MOVFF   ER_Serial2_RX_DataPointerL,temp
                        MOVLW   _ER_SERIAL2_RX_BufferBegin&0xFF
                        SUBWF   temp,w
ER_ChkRX2_DataPointer01:
                        BNC     ER_ChkRX2_DataPtrValidityErr

                        MOVFF   ER_Serial2_RX_DataPointerG,WREG
                        SUBLW   (_ER_SERIAL2_RX_BufferEnd>>D'16')&0xFF
                        BNZ     ER_ChkRX2_DataPointer02
                        MOVFF   ER_Serial2_RX_DataPointerH,WREG
                        SUBLW   (_ER_SERIAL2_RX_BufferEnd>>D'8')&0xFF
                        BNZ     ER_ChkRX2_DataPointer02
                        MOVFF   ER_Serial2_RX_DataPointerL,WREG
                        SUBLW   _ER_SERIAL2_RX_BufferEnd&0xFF
ER_ChkRX2_DataPointer02:
                        BNC     ER_ChkRX2_DataPtrValidityErr


; verify DataCounter
                        MOVFF   ER_Serial2_RX_DataCounterG,WREG
                        SUBLW   (_ER_SERIAL2_RX_BufferLength>>D'16')&0xFF
                        BNZ     ER_ChkRX2_DataCounterValidity
                        MOVFF   ER_Serial2_RX_DataCounterH,WREG
                        SUBLW   (_ER_SERIAL2_RX_BufferLength>>D'8')&0xFF
                        BNZ     ER_ChkRX2_DataCounterValidity
                        MOVFF   ER_Serial2_RX_DataCounterL,WREG
                        SUBLW   _ER_SERIAL2_RX_BufferLength&0xFF
ER_ChkRX2_DataCounterValidity:
                        BNC     ER_ChkRX2_DataCntrValidityErr
; verified OK
                BSF     INTCON,GIE
                        BCF     STATUS,Z
                        RETLW   0xFF
ER_ChkRX2_DataPtrValidityErr:
; Unexpected condition
                MOVLW   _ER_RX2_PtrIntegrityError
                GOTO    CriticalErrorHalt
ER_ChkRX2_DataCntrValidityErr:
; Unexpected condition
                MOVLW   _ER_RX2_CntrIntegrityError
                GOTO    CriticalErrorHalt
;                        BSF     STATUS,Z
;                        RETLW   0x00

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
iER_PutByteToRX2_Queue:
; keep WREG
                        MOVFF   WREG,ER_iKeepWREG
; check integrity
                        RCALL   iER_ChkRX2_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
                        MOVFF   ER_Serial2_RX_DataCounterG,ER_iTemp
                        MOVLW   (_ER_SERIAL2_RX_BufferLength>>D'16')&0xFF
                        SUBWF   ER_iTemp,w
                        BNZ     iER_PutByteToRX2_Queue01
                        MOVFF   ER_Serial2_RX_DataCounterH,ER_iTemp
                        MOVLW   (_ER_SERIAL2_RX_BufferLength>>D'8')&0xFF
                        SUBWF   ER_iTemp,w
                        BNZ     iER_PutByteToRX2_Queue01
                        MOVFF   ER_Serial2_RX_DataCounterL,ER_iTemp
                        MOVLW   _ER_SERIAL2_RX_BufferLength&0xFF
                        SUBWF   ER_iTemp,w
                        BNZ     iER_PutByteToRX2_Queue01
; counter == length, queue is full
                        BRA     iER_PutByteToRX2_QueueFullErr
iER_PutByteToRX2_Queue01:
                        BC      iER_PutByteToRX2_QueueFullErr                ; queue is full
; we have free space in buffer
; calculate address of "last free" location
                        MOVFF   ER_Serial2_RX_DataPointerG,iSRAM_AddressG
                        MOVFF   ER_Serial2_RX_DataPointerH,iSRAM_AddressH
                        MOVFF   ER_Serial2_RX_DataPointerL,iSRAM_AddressL
; SRAM_Address+=DataCounter
                        MOVFF   ER_Serial2_RX_DataCounterL,ER_iTemp
                        MOVFF   iSRAM_AddressL,WREG
                        ADDWF   ER_iTemp,w
                        MOVFF   WREG,iSRAM_AddressL

                        MOVFF   ER_Serial2_RX_DataCounterH,ER_iTemp
                        MOVFF   iSRAM_AddressH,WREG
                        ADDWFC  ER_iTemp,w
                        MOVFF   WREG,iSRAM_AddressH

                        MOVFF   ER_Serial2_RX_DataCounterG,ER_iTemp
                        MOVFF   iSRAM_AddressG,WREG
                        ADDWFC  ER_iTemp,w
                        MOVFF   WREG,iSRAM_AddressG
;
; check if location exceeds right border then count from the beginning
                        MOVFF   iSRAM_AddressG,WREG
                        SUBLW   (_ER_SERIAL2_RX_BufferEnd>>D'16')&0xFF
                        BNZ     iER_PutByteToRX2_Queue01a
                        MOVFF   iSRAM_AddressH,WREG
                        SUBLW   (_ER_SERIAL2_RX_BufferEnd>>D'8')&0xFF
                        BNZ     iER_PutByteToRX2_Queue01a
                        MOVFF   iSRAM_AddressL,WREG
                        SUBLW   _ER_SERIAL2_RX_BufferEnd&0xFF
iER_PutByteToRX2_Queue01a:
                        BC     iER_PutByteToRX2_Queue02     ; no correction needed
; select desired position from the beginning
#if 1
                        MOVFF   iSRAM_AddressL,ER_iTemp
                        MOVLW   _ER_SERIAL2_RX_BufferLength&0xFF
                        SUBWF   ER_iTemp,w
                        MOVFF   WREG,iSRAM_AddressL

                        MOVFF   iSRAM_AddressH,ER_iTemp
                        MOVLW   (_ER_SERIAL2_RX_BufferLength>>D'8')&0xFF
                        SUBWFB  ER_iTemp,w
                        MOVFF   WREG,iSRAM_AddressH

                        MOVFF   iSRAM_AddressG,ER_iTemp
                        MOVLW   (_ER_SERIAL2_RX_BufferLength>>D'16')&0xFF
                        SUBWFB  ER_iTemp,w
                        MOVFF   WREG,iSRAM_AddressG
#else
        ERROR   "Need corrections!"
#endif
iER_PutByteToRX2_Queue02:
                        MOVFF   ER_iKeepWREG,WREG
                        CALL    iSRAM_Write
; increment counter
                        MOVFF   ER_Serial2_RX_DataCounterL,WREG
                        INCF    WREG,w
                        MOVFF   WREG,ER_Serial2_RX_DataCounterL
                        BNZ     iER_PutByteToRX2_Queue02a

                        MOVFF   ER_Serial2_RX_DataCounterH,WREG
                        INCF    WREG,w
                        MOVFF   WREG,ER_Serial2_RX_DataCounterH
                        BNZ     iER_PutByteToRX2_Queue02a

                        MOVFF   ER_Serial2_RX_DataCounterG,WREG
                        INCF    WREG,w
                        MOVFF   WREG,ER_Serial2_RX_DataCounterG
iER_PutByteToRX2_Queue02a:
#if 0
; range check - looks like it is not needed
#endif
                        BCF     STATUS,Z        ; ok
                        BRA     iER_PutByteToRX2_QueueRestW
iER_PutByteToRX2_QueueFullErr:
#if 1
; remove this later
                MOVLW   _ER_RX2_QueueOverflowError
                CALL    CriticalErrorHalt
#endif
; Replace last character in buffer by '*' to indicate an overflow condition
#if 1
; calculate address of last character location
                        MOVFF   ER_Serial2_RX_DataPointerG,iSRAM_AddressG
                        MOVFF   ER_Serial2_RX_DataPointerH,iSRAM_AddressH
                        MOVFF   ER_Serial2_RX_DataPointerL,iSRAM_AddressL

; SRAM_Address+=DataCounter
                        MOVFF   ER_Serial2_RX_DataCounterL,temp
                        MOVFF   iSRAM_AddressL,WREG
                        ADDWF   temp,w
                        MOVFF   WREG,iSRAM_AddressL

                        MOVFF   ER_Serial2_RX_DataCounterH,temp
                        MOVFF   iSRAM_AddressH,WREG
                        ADDWFC  temp,w
                        MOVFF   WREG,iSRAM_AddressH

                        MOVFF   ER_Serial2_RX_DataCounterG,temp
                        MOVFF   iSRAM_AddressG,WREG
                        ADDWFC  temp,w
                        MOVFF   WREG,iSRAM_AddressG

; SRAM_Address--
                        MOVFF   iSRAM_AddressL,WREG
                        DECF    WREG,w
                        MOVFF   WREG,iSRAM_AddressL
                        INCF    WREG,w
                        BNZ     iPB_RX2_L001

                        MOVFF   iSRAM_AddressH,WREG
                        DECF    WREG,w
                        MOVFF   WREG,iSRAM_AddressH
                        INCF    WREG,w
                        BNZ     iPB_RX2_L001

                        MOVFF   iSRAM_AddressG,WREG
                        DECF    WREG,w
                        MOVFF   WREG,iSRAM_AddressG
iPB_RX2_L001:
;
; check if location exceeds right border then count from the beginning
                        MOVFF   iSRAM_AddressG,WREG
                        SUBLW   (_ER_SERIAL2_RX_BufferEnd>>D'16')&0xFF
                        BNZ     iPB_RX2_L001a
                        MOVFF   iSRAM_AddressH,WREG
                        SUBLW   (_ER_SERIAL2_RX_BufferEnd>>D'8')&0xFF
                        BNZ     iPB_RX2_L001a
                        MOVFF   iSRAM_AddressL,WREG
                        SUBLW   _ER_SERIAL2_RX_BufferEnd&0xFF
iPB_RX2_L001a:
                        BC      iPB_RX2_L002     ; no correction needed
; select desired position from the beginning
#if 1
                        MOVFF   iSRAM_AddressL,ER_iTemp
                        MOVLW   _ER_SERIAL2_RX_BufferLength&0xFF
                        SUBWF   ER_iTemp,w
                        MOVFF   WREG,iSRAM_AddressL

                        MOVFF   iSRAM_AddressH,ER_iTemp
                        MOVLW   (_ER_SERIAL2_RX_BufferLength>>D'8')&0xFF
                        SUBWFB  ER_iTemp,w
                        MOVFF   iSRAM_AddressH,WREG

                        MOVFF   iSRAM_AddressG,ER_iTemp
                        MOVLW   (_ER_SERIAL2_RX_BufferLength>>D'16')&0xFF
                        SUBWFB  ER_iTemp,w
                        MOVFF   iSRAM_AddressG,WREG
#else
        ERROR   "Need corrections!"
#endif
iPB_RX2_L002:
                        MOVLW   '*'
                        CALL    iSRAM_Write
;        MOVFF   iSRAM_AddressG,Data00
;        MOVFF   iSRAM_AddressH,Data01
;        MOVFF   iSRAM_AddressL,Data02
;        MOVFF   WREG,Data03
#endif  ; replace

#if 0
; remove this later
                MOVLW   _ER_RX2_QueueOverflowError
                CALL    CriticalErrorHalt
#endif
; queue overflow error
                        BSF     STATUS,Z
iER_PutByteToRX2_QueueRestW:
                        MOVFF   ER_iKeepWREG,WREG
                        RETURN


;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
ER_PutByteToTX2_Queue:
; keep WREG
                        MOVFF   WREG,ER_KeepWREG
; check integrity
                        RCALL   ER_ChkTX2_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
                        MOVFF   ER_Serial2_TX_DataCounterG,temp
                        MOVLW   (_ER_SERIAL2_TX_BufferLength>>D'16')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_PutByteToTX2_Queue01
                        MOVFF   ER_Serial2_TX_DataCounterH,temp
                        MOVLW   (_ER_SERIAL2_TX_BufferLength>>D'8')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_PutByteToTX2_Queue01
                        MOVFF   ER_Serial2_TX_DataCounterL,temp
                        MOVLW   _ER_SERIAL2_TX_BufferLength&0xFF
                        SUBWF   temp,w
                        BNZ     ER_PutByteToTX2_Queue01
; counter == length, queue is full
                        BRA     ER_PutByteToTX2_QueueFullErr
ER_PutByteToTX2_Queue01:
                        BC      ER_PutByteToTX2_QueueFullErr                ; queue is full
; we have free space in buffer
; calculate address of "last free" location
                        MOVFF   ER_Serial2_TX_DataPointerG,SRAM_AddressG
                        MOVFF   ER_Serial2_TX_DataPointerH,SRAM_AddressH
                        MOVFF   ER_Serial2_TX_DataPointerL,SRAM_AddressL
; SRAM_Address+=DataCounter
                        MOVFF   ER_Serial2_TX_DataCounterL,temp
                        MOVFF   SRAM_AddressL,WREG
                        ADDWF   temp,w
                        MOVFF   WREG,SRAM_AddressL

                        MOVFF   ER_Serial2_TX_DataCounterH,temp
                        MOVFF   SRAM_AddressH,WREG
                        ADDWFC  temp,w
                        MOVFF   WREG,SRAM_AddressH

                        MOVFF   ER_Serial2_TX_DataCounterG,temp
                        MOVFF   SRAM_AddressG,WREG
                        ADDWFC  temp,w
                        MOVFF   WREG,SRAM_AddressG
;
; check if location exceeds right border then count from the beginning
; $$$ current Address - Length
                        MOVFF   SRAM_AddressG,WREG
                        SUBLW   (_ER_SERIAL2_TX_BufferEnd>>D'16')&0xFF
                        BNZ     ER_PutByteToTX2_Queue01a
                        MOVFF   SRAM_AddressH,WREG
                        SUBLW   (_ER_SERIAL2_TX_BufferEnd>>D'8')&0xFF
                        BNZ     ER_PutByteToTX2_Queue01a
                        MOVFF   SRAM_AddressL,WREG
                        SUBLW   _ER_SERIAL2_TX_BufferEnd&0xFF
ER_PutByteToTX2_Queue01a:
                        BC      ER_PutByteToTX2_Queue02     ; no correction needed
; select desired position from the beginning
#if 1
                        MOVFF   SRAM_AddressL,temp
                        MOVLW   _ER_SERIAL2_TX_BufferLength&0xFF
                        SUBWF   temp,w
                        MOVFF   WREG,SRAM_AddressL

                        MOVFF   SRAM_AddressH,temp
                        MOVLW   (_ER_SERIAL2_TX_BufferLength>>D'8')&0xFF
                        SUBWFB  temp,w
                        MOVFF   WREG,SRAM_AddressH

                        MOVFF   SRAM_AddressG,temp
                        MOVLW   (_ER_SERIAL2_TX_BufferLength>>D'16')&0xFF
                        SUBWFB  temp,w
                        MOVFF   WREG,SRAM_AddressG
#else
        ERROR   "Need corrections!"
#endif
ER_PutByteToTX2_Queue02:
; place data to SRAM
                        MOVFF   ER_KeepWREG,WREG
        BCF     INTCON,GIE
                        CALL    SRAM_Write
        BSF     INTCON,GIE
; increment counter
                        MOVFF   ER_Serial2_TX_DataCounterL,WREG
                        INCF    WREG,w
                        MOVFF   WREG,ER_Serial2_TX_DataCounterL
                        BNZ     ER_PutByteToTX2_Queue02a

                        MOVFF   ER_Serial2_TX_DataCounterH,WREG
                        INCF    WREG,w
                        MOVFF   WREG,ER_Serial2_TX_DataCounterH
                        BNZ     ER_PutByteToTX2_Queue02a

                        MOVFF   ER_Serial2_TX_DataCounterG,WREG
                        INCF    WREG,w
                        MOVFF   WREG,ER_Serial2_TX_DataCounterG
ER_PutByteToTX2_Queue02a:
#if 0
; range check - looks like it is not needed
#endif
                        BCF     STATUS,Z        ; ok
                        BRA     ER_PutByteToTX2_QueueRestW
ER_PutByteToTX2_QueueFullErr:
; Replace last character in buffer by '*' to indicate an overflow condition
#if 1
; calculate address of last character location
                        MOVFF   ER_Serial2_TX_DataPointerG,SRAM_AddressG
                        MOVFF   ER_Serial2_TX_DataPointerH,SRAM_AddressH
                        MOVFF   ER_Serial2_TX_DataPointerL,SRAM_AddressL

; SRAM_Address+=DataCounter
                        MOVFF   ER_Serial2_TX_DataCounterL,temp
                        MOVFF   SRAM_AddressL,WREG
                        ADDWF   temp,w
                        MOVFF   WREG,SRAM_AddressL

                        MOVFF   ER_Serial2_TX_DataCounterH,temp
                        MOVFF   SRAM_AddressH,WREG
                        ADDWFC  temp,w
                        MOVFF   WREG,SRAM_AddressH

                        MOVFF   ER_Serial2_TX_DataCounterG,temp
                        MOVFF   SRAM_AddressG,WREG
                        ADDWFC  temp,w
                        MOVFF   WREG,SRAM_AddressG

; SRAM_Address--
                        MOVFF   SRAM_AddressL,WREG
                        DECF    WREG,w
                        MOVFF   WREG,SRAM_AddressL
                        INCF    WREG,w
                        BNZ     PB_TX2_L001

                        MOVFF   SRAM_AddressH,WREG
                        DECF    WREG,w
                        MOVFF   WREG,SRAM_AddressH
                        INCF    WREG,w
                        BNZ     PB_TX2_L001

                        MOVFF   SRAM_AddressG,WREG
                        DECF    WREG,w
                        MOVFF   WREG,SRAM_AddressG
PB_TX2_L001:
;
; check if location exceeds right border then count from the beginning
                        MOVFF   SRAM_AddressG,WREG
                        SUBLW   (_ER_SERIAL2_TX_BufferEnd>>D'16')&0xFF
                        BNZ     PB_TX2_L001a
                        MOVFF   SRAM_AddressH,WREG
                        SUBLW   (_ER_SERIAL2_TX_BufferEnd>>D'8')&0xFF
                        BNZ     PB_TX2_L001a
                        MOVFF   SRAM_AddressL,WREG
                        SUBLW   _ER_SERIAL2_TX_BufferEnd&0xFF
PB_TX2_L001a:
                        BC      PB_TX2_L002     ; no correction needed
; select desired position from the beginning
#if 1
;                MOVLW   _TrapError01
;                CALL    CriticalErrorHalt

                        MOVFF   SRAM_AddressL,temp
                        MOVLW   _ER_SERIAL2_TX_BufferLength&0xFF
                        SUBWF   temp,w
                        MOVFF   WREG,SRAM_AddressL

                        MOVFF   SRAM_AddressH,temp
                        MOVLW   (_ER_SERIAL2_TX_BufferLength>>D'8')&0xFF
                        SUBWFB  temp,w
                        MOVFF   SRAM_AddressH,WREG

                        MOVFF   SRAM_AddressG,temp
                        MOVLW   (_ER_SERIAL2_TX_BufferLength>>D'16')&0xFF
                        SUBWFB  temp,w
                        MOVFF   SRAM_AddressG,WREG
#else
        ERROR   "Need corrections!"
#endif
PB_TX2_L002:
                        MOVLW   '*'
        BCF     INTCON,GIE
                        CALL    SRAM_Write
        BSF     INTCON,GIE
#endif  ; replace

#if 0
; remove this later
                MOVLW   _ER_TX2_QueueOverflowError
                CALL    CriticalErrorHalt
#endif
; queue overflow error
                        BSF     STATUS,Z
ER_PutByteToTX2_QueueRestW:
                        MOVFF   ER_KeepWREG,WREG
                        RETURN

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
ER_GetByteFromTX2_Queue:
; check integrity
                        RCALL   ER_ChkTX2_DataPointersIntegrity
; check if have something in the TX queue
                        CALL    ER_TX2_QueueStatusEmpty
                        BNZ     ER_GetByteFromTX2_Queue01
; error (empty queue)
;GetByteFromTX1_QueueEmptyError:
                        MOVLW   0x00
                        BSF     STATUS,Z
                        BRA     ER_GetByteFromTX2_QueueRet
ER_GetByteFromTX2_Queue01:

; get byte from current pointer and move pointer to the next location
                        MOVFF   ER_Serial2_TX_DataPointerG,SRAM_AddressG
                        MOVFF   ER_Serial2_TX_DataPointerH,SRAM_AddressH
                        MOVFF   ER_Serial2_TX_DataPointerL,SRAM_AddressL

                BCF     INTCON,GIE
                        CALL    SRAM_Read       ; result: SRAM_Data
                BCF     INTCON,GIE
; increment SRAM address
                        MOVFF   SRAM_AddressL,WREG
                        INCF    WREG,w
                        MOVFF   WREG,SRAM_AddressL
                        BNZ     ER_GetByteFromTX2_Queue01b

                        MOVFF   SRAM_AddressH,WREG
                        INCF    WREG,w
                        MOVFF   WREG,SRAM_AddressH
                        BNZ     ER_GetByteFromTX2_Queue01b

                        MOVFF   SRAM_AddressG,WREG
                        INCF    WREG,w
                        MOVFF   WREG,SRAM_AddressG
ER_GetByteFromTX2_Queue01b:

; check if location exceeds right border then count from the beginning
                        MOVFF    SRAM_AddressG,WREG
                        SUBLW   (_ER_SERIAL2_TX_BufferEnd>>D'16')&0xFF
                        BNZ     ER_GetByteFromTX2_Queue01a
                        MOVFF   SRAM_AddressH,WREG
                        SUBLW   (_ER_SERIAL2_TX_BufferEnd>>D'8')&0xFF
                        BNZ     ER_GetByteFromTX2_Queue01a
                        MOVFF   SRAM_AddressL,WREG
                        SUBLW   _ER_SERIAL2_TX_BufferEnd&0xFF
ER_GetByteFromTX2_Queue01a:
                        BC      ER_GetByteFromTX2_Queue02     ; no correction needed
; select desired position from the beginning
#if 1
;                MOVLW   _TrapError02
;                CALL    CriticalErrorHalt

                        MOVFF   SRAM_AddressL,temp
                        MOVLW   _ER_SERIAL2_TX_BufferLength&0xFF
                        SUBWF   temp,w
                        MOVFF   WREG,SRAM_AddressL

                        MOVFF   SRAM_AddressH,temp
                        MOVLW   (_ER_SERIAL2_TX_BufferLength>>D'8')&0xFF
                        SUBWFB  temp,w
                        MOVFF   WREG,SRAM_AddressH

                        MOVFF   SRAM_AddressG,temp
                        MOVLW   (_ER_SERIAL2_TX_BufferLength>>D'16')&0xFF
                        SUBWFB  temp,w
                        MOVFF   WREG,SRAM_AddressG
#else
        ERROR   "Need corrections!"
#endif
ER_GetByteFromTX2_Queue02:
; update pointer
                        MOVFF   SRAM_AddressG,ER_Serial2_TX_DataPointerG
                        MOVFF   SRAM_AddressH,ER_Serial2_TX_DataPointerH
                        MOVFF   SRAM_AddressL,ER_Serial2_TX_DataPointerL
; decrement counter
                        MOVFF   ER_Serial2_TX_DataCounterL,WREG
                        DECF    WREG,w
                        MOVFF   WREG,ER_Serial2_TX_DataCounterL
                        INCF    WREG,w
                        BNZ     ER_GetByteFromTX2_Queue02a

                        MOVFF   ER_Serial2_TX_DataCounterH,WREG
                        DECF    WREG,w
                        MOVFF   WREG,ER_Serial2_TX_DataCounterH
                        INCF    WREG,w
                        BNZ     ER_GetByteFromTX2_Queue02a

                        MOVFF   ER_Serial2_TX_DataCounterG,WREG
                        DECF    WREG,w
                        MOVFF   WREG,ER_Serial2_TX_DataCounterG
ER_GetByteFromTX2_Queue02a:
                        MOVFF   SRAM_Data,WREG
                        BCF     STATUS,Z
ER_GetByteFromTX2_QueueRet:
                        RETURN

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
ER_GetByteFromRX2_Queue:
; check integrity
                        RCALL   ER_ChkRX2_DataPointersIntegrity
; check if have something in the TX queue
                        CALL    ER_RX2_QueueStatusEmpty
                        BNZ     ER_GetByteFromRX2_Queue01
; error (empty queue)
;GetByteFromRX2_QueueEmptyError:
                        MOVLW   0x00
                        BSF     STATUS,Z
                        BRA     ER_GetByteFromRX2_QueueRet
ER_GetByteFromRX2_Queue01:

; get byte from current pointer and move pointer to the next location
                        MOVFF   ER_Serial2_RX_DataPointerG,SRAM_AddressG
                        MOVFF   ER_Serial2_RX_DataPointerH,SRAM_AddressH
                        MOVFF   ER_Serial2_RX_DataPointerL,SRAM_AddressL

                BCF     INTCON,GIE
                        CALL    SRAM_Read       ; result: SRAM_Data
                BSF     INTCON,GIE

; increment SRAM address
                        MOVFF   SRAM_AddressL,WREG
                        INCF    WREG,w
                        MOVFF   WREG,SRAM_AddressL
                        BNZ     ER_GetByteFromRX2_Queue01b

                        MOVFF   SRAM_AddressH,WREG
                        INCF    WREG,w
                        MOVFF   WREG,SRAM_AddressH
                        BNZ     ER_GetByteFromRX2_Queue01b

                        MOVFF   SRAM_AddressG,WREG
                        INCF    WREG,w
                        MOVFF   WREG,SRAM_AddressG
ER_GetByteFromRX2_Queue01b:

; check if location exceeds right border then count from the beginning
                        MOVFF    SRAM_AddressG,WREG
                        SUBLW   (_ER_SERIAL2_RX_BufferEnd>>D'16')&0xFF
                        BNZ     ER_GetByteFromRX2_Queue01a
                        MOVFF   SRAM_AddressH,WREG
                        SUBLW   (_ER_SERIAL2_RX_BufferEnd>>D'8')&0xFF
                        BNZ     ER_GetByteFromRX2_Queue01a
                        MOVFF   SRAM_AddressL,WREG
                        SUBLW   _ER_SERIAL2_RX_BufferEnd&0xFF
ER_GetByteFromRX2_Queue01a:
                        BC      ER_GetByteFromRX2_Queue02     ; no correction needed
; select desired position from the beginning
#if 1
                        MOVFF   SRAM_AddressL,temp
                        MOVLW   _ER_SERIAL2_RX_BufferLength&0xFF
                        SUBWF   temp,w
                        MOVFF   WREG,SRAM_AddressL

                        MOVFF   SRAM_AddressH,temp
                        MOVLW   (_ER_SERIAL2_RX_BufferLength>>D'8')&0xFF
                        SUBWFB  temp,w
                        MOVFF   WREG,SRAM_AddressH

                        MOVFF   SRAM_AddressG,temp
                        MOVLW   (_ER_SERIAL2_RX_BufferLength>>D'16')&0xFF
                        SUBWFB  temp,w
                        MOVFF   WREG,SRAM_AddressG
#else
        ERROR   "Need corrections!"
#endif
ER_GetByteFromRX2_Queue02:
; update pointer
                        MOVFF   SRAM_AddressG,ER_Serial2_RX_DataPointerG
                        MOVFF   SRAM_AddressH,ER_Serial2_RX_DataPointerH
                        MOVFF   SRAM_AddressL,ER_Serial2_RX_DataPointerL
; decrement counter
                        MOVFF   ER_Serial2_RX_DataCounterL,WREG
                        DECF    WREG,w
                        MOVFF   WREG,ER_Serial2_RX_DataCounterL
                        INCF    WREG,w
                        BNZ     ER_GetByteFromRX2_Queue02a

                        MOVFF   ER_Serial2_RX_DataCounterH,WREG
                        DECF    WREG,w
                        MOVFF   WREG,ER_Serial2_RX_DataCounterH
                        INCF    WREG,w
                        BNZ     ER_GetByteFromRX2_Queue02a

                        MOVFF   ER_Serial2_RX_DataCounterG,WREG
                        DECF    WREG,w
                        MOVFF   WREG,ER_Serial2_RX_DataCounterG
ER_GetByteFromRX2_Queue02a:
                        MOVFF   SRAM_Data,WREG
                        BCF     STATUS,Z
ER_GetByteFromRX2_QueueRet:
                        RETURN

