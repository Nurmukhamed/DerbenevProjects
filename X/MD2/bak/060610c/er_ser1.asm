;--------------------------------------------------------------------
; external SRAM data buffer support
; SERIAL1 routines

; Routines:
; ER_Serial1_Init

;--------------------------------------------------------------------
; External RAM Buffered routines
; Date: 2006-0608

; Serial1 RX
;#define _ER_SERIAL1_RX_BufferBegin      0x00000
;#define _ER_SERIAL1_RX_BufferEnd        (D'32'*D'1024'-1)
;#define _ER_SERIAL1_RX_BufferLength     (_ER_SERIAL1_RX_BufferEnd-_ER_SERIAL1_RX_BufferBegin+1)

; Serial1 TX
;#define _ER_SERIAL1_TX_BufferBegin      (D'64'*D'1024')
;#define _ER_SERIAL1_TX_BufferEnd        (D'74'*D'1024'-1)
;#define _ER_SERIAL1_TX_BufferLength     (_ER_SERIAL1_TX_BufferEnd-_ER_SERIAL1_TX_BufferBegin+1)



;#define _ER_BufferBegin         0x000000
;#define _ER_BufferEnd           0x1F ;0x01FFFF
;_ER_BufferLength               EQU     (_ER_BufferEnd-_ER_BufferBegin+1)


; used memory:
;ER_Serial1_RX_DataPointerG      EQU     0xC24
;ER_Serial1_RX_DataPointerH      EQU     0xC25
;ER_Serial1_RX_DataPointerL      EQU     0xC26
;ER_Serial1_RX_DataCounterG      EQU     0xC27
;ER_Serial1_RX_DataCounterH      EQU     0xC28
;ER_Serial1_RX_DataCounterL      EQU     0xC29
;ER_Serial1_KeepWREG             EQU     0xC2A
;ER_Serial1_TX_DataPointerG      EQU     0xC2B
;ER_Serial1_TX_DataPointerH      EQU     0xC2C
;ER_Serial1_TX_DataPointerL      EQU     0xC2D
;ER_Serial1_TX_DataCounterG      EQU     0xC2E
;ER_Serial1_TX_DataCounterH      EQU     0xC2F
;ER_Serial1_TX_DataCounterL      EQU     0xC30

;SRAM_AddressG
;SRAM_AddressH
;SRAM_AddressL

;--------------------------------------------------------------------
; Routines:
;ER_Init - 
;ER_CheckStatusFull - checks if SRAM buffer is full
;ER_CheckStatusEmpty - checks if SRAM buffer is empty
;ER_PutByte
;ER_GetByte

;--------------------------------------------------------------------
ER_Serial1_Init:
                        MOVLW   (_ER_SERIAL1_RX_BufferBegin>>D'16')&0xFF
                        MOVFF   WREG,ER_Serial1_RX_DataPointerG
                        MOVLW   (_ER_SERIAL1_RX_BufferBegin>>D'8')&0xFF
                        MOVFF   WREG,ER_Serial1_RX_DataPointerH
                        MOVLW   _ER_SERIAL1_RX_BufferBegin&0xFF
                        MOVFF   WREG,ER_Serial1_RX_DataPointerL

                        MOVLW   0x00
                        MOVFF   WREG,ER_Serial1_RX_DataCounterG
                        MOVFF   WREG,ER_Serial1_RX_DataCounterH
                        MOVFF   WREG,ER_Serial1_RX_DataCounterL


                        MOVLW   (_ER_SERIAL1_TX_BufferBegin>>D'16')&0xFF
                        MOVFF   WREG,ER_Serial1_TX_DataPointerG
                        MOVLW   (_ER_SERIAL1_TX_BufferBegin>>D'8')&0xFF
                        MOVFF   WREG,ER_Serial1_TX_DataPointerH
                        MOVLW   _ER_SERIAL1_TX_BufferBegin&0xFF
                        MOVFF   WREG,ER_Serial1_TX_DataPointerL

                        MOVLW   0x00
                        MOVFF   WREG,ER_Serial1_TX_DataCounterG
                        MOVFF   WREG,ER_Serial1_TX_DataCounterH
                        MOVFF   WREG,ER_Serial1_TX_DataCounterL
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
ER_iRX1_QueueStatusEmpty:
                        MOVFF   ER_Serial1_RX_DataCounterG,WREG
                        MOVF    WREG,w
                        BNZ     ER_iRX1_CheckStatusEmptyRet
                        MOVFF   ER_Serial1_RX_DataCounterH,WREG
                        MOVF    WREG,w
                        BNZ     ER_iRX1_CheckStatusEmptyRet
                        MOVFF   ER_Serial1_RX_DataCounterL,WREG
                        MOVF    WREG,w
ER_iRX1_CheckStatusEmptyRet:
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
ER_RX1_QueueStatusEmpty:
;                BTFSC   Flag,_InterruptsEnabled
                BCF     INTCON,GIE
                        MOVFF   ER_Serial1_RX_DataCounterG,WREG
                        MOVF    WREG,w
                        BNZ     ER_RX1_CheckStatusEmptyRet
                        MOVFF   ER_Serial1_RX_DataCounterH,WREG
                        MOVF    WREG,w
                        BNZ     ER_RX1_CheckStatusEmptyRet
                        MOVFF   ER_Serial1_RX_DataCounterL,WREG
                        MOVF    WREG,w
ER_RX1_CheckStatusEmptyRet:
;                BTFSC   Flag,_InterruptsEnabled
                BSF     INTCON,GIE

                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
ER_TX1_QueueStatusEmpty:
                        MOVFF   ER_Serial1_TX_DataCounterG,WREG
                        MOVF    WREG,w
                        BNZ     ER_TX1_CheckStatusEmptyRet
                        MOVFF   ER_Serial1_TX_DataCounterH,WREG
                        MOVF    WREG,w
                        BNZ     ER_TX1_CheckStatusEmptyRet
                        MOVFF   ER_Serial1_TX_DataCounterL,WREG
                        MOVF    WREG,w
ER_TX1_CheckStatusEmptyRet:
                        RETURN

#if 0
;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
ER_CheckStatusEmpty:
                        MOVFF   ER_DataCounterG,WREG
                        MOVF    WREG,w
                        BNZ     ER_CheckStatusEmptyRet
                        MOVFF   ER_DataCounterH,WREG
                        MOVF    WREG,w
                        BNZ     ER_CheckStatusEmptyRet
                        MOVFF   ER_DataCounterL,WREG
                        MOVF    WREG,w
ER_CheckStatusEmptyRet:
                        RETURN
#endif

#if 0
;--------------------------------------------------------------------
; out: zero flag is set if queue is full
ER_CheckStatusFull:
                        MOVFF   ER_DataCounterG,temp
                        MOVLW   (_ER_BufferLength>>D'16')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_CheckStatusFullRetNZ
                        MOVFF   ER_DataCounterH,temp
                        MOVLW   (_ER_BufferLength>>D'8')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_CheckStatusFullRetNZ
                        MOVFF   ER_DataCounterL,temp
                        MOVLW   _ER_BufferLength&0xFF
                        SUBWF   temp,w
                        BNZ     ER_CheckStatusFullRetNZ
;ER_CheckStatusFullRetZ:
; queue is full
                        BSF     STATUS,Z
                        RETLW   0x00
ER_CheckStatusFullRetNZ:
                        BCF     STATUS,Z
                        RETLW   0xFF
#endif

;--------------------------------------------------------------------
; out: Zero flag is set if error
ER_ChkTX1_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
                        MOVFF   ER_Serial1_TX_DataPointerG,temp
                        MOVLW   (_ER_SERIAL1_TX_BufferBegin>>D'16')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_ChkTX1_DataPointer01

                        MOVFF   ER_Serial1_TX_DataPointerH,temp
                        MOVLW   (_ER_SERIAL1_TX_BufferBegin>>D'8')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_ChkTX1_DataPointer01

                        MOVFF   ER_Serial1_TX_DataPointerL,temp
                        MOVLW   _ER_SERIAL1_TX_BufferBegin&0xFF
                        SUBWF   temp,w
ER_ChkTX1_DataPointer01:
                        BNC     ER_ChkTX1_DataPtrValidityErrP

                        MOVFF   ER_Serial1_TX_DataPointerG,WREG
                        SUBLW   (_ER_SERIAL1_TX_BufferEnd>>D'16')&0xFF
                        BNZ     ER_ChkTX1_DataPointer02
                        MOVFF   ER_Serial1_TX_DataPointerH,WREG
                        SUBLW   (_ER_SERIAL1_TX_BufferEnd>>D'8')&0xFF
                        BNZ     ER_ChkTX1_DataPointer02
                        MOVFF   ER_Serial1_TX_DataPointerL,WREG
                        SUBLW   _ER_SERIAL1_TX_BufferEnd&0xFF
ER_ChkTX1_DataPointer02:
                        BNC     ER_ChkTX1_DataPtrValidityErrP


; verify DataCounter
                        MOVFF   ER_Serial1_TX_DataCounterG,WREG
                        SUBLW   (_ER_SERIAL1_TX_BufferLength>>D'16')&0xFF
                        BNZ     ER_ChkTX1_DataCounterValidity
                        MOVFF   ER_Serial1_TX_DataCounterH,WREG
                        SUBLW   (_ER_SERIAL1_TX_BufferLength>>D'8')&0xFF
                        BNZ     ER_ChkTX1_DataCounterValidity
                        MOVFF   ER_Serial1_TX_DataCounterL,WREG
                        SUBLW   _ER_SERIAL1_TX_BufferLength&0xFF
ER_ChkTX1_DataCounterValidity:
                        BNC     ER_ChkTX1_DataPtrValidityErrC
; verified OK
                        BCF     STATUS,Z
                        RETLW   0xFF
ER_ChkTX1_DataPtrValidityErrP:
; Unexpected condition
                MOVLW   _ER_TX1_PtrIntegrityError
                GOTO    CriticalErrorHalt
ER_ChkTX1_DataPtrValidityErrC:
; Unexpected condition
                MOVLW   _ER_TX1_CntrIntegrityError
                GOTO    CriticalErrorHalt
;                        BSF     STATUS,Z
;                        RETLW   0x00

;--------------------------------------------------------------------
; out: Zero flag is set if error
iER_ChkRX1_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
                        MOVFF   ER_Serial1_RX_DataPointerG,ER_iTemp
                        MOVLW   (_ER_SERIAL1_RX_BufferBegin>>D'16')&0xFF
                        SUBWF   ER_iTemp,w
                        BNZ     iER_ChkRX1_DataPointer01

                        MOVFF   ER_Serial1_RX_DataPointerH,ER_iTemp
                        MOVLW   (_ER_SERIAL1_RX_BufferBegin>>D'8')&0xFF
                        SUBWF   ER_iTemp,w
                        BNZ     iER_ChkRX1_DataPointer01

                        MOVFF   ER_Serial1_RX_DataPointerL,ER_iTemp
                        MOVLW   _ER_SERIAL1_RX_BufferBegin&0xFF
                        SUBWF   ER_iTemp,w
iER_ChkRX1_DataPointer01:
                        BNC     iER_ChkRX1_DataPtrValidityErr

                        MOVFF   ER_Serial1_RX_DataPointerG,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferEnd>>D'16')&0xFF
                        BNZ     iER_ChkRX1_DataPointer02
                        MOVFF   ER_Serial1_RX_DataPointerH,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferEnd>>D'8')&0xFF
                        BNZ     iER_ChkRX1_DataPointer02
                        MOVFF   ER_Serial1_RX_DataPointerL,WREG
                        SUBLW   _ER_SERIAL1_RX_BufferEnd&0xFF
iER_ChkRX1_DataPointer02:
                        BNC     iER_ChkRX1_DataPtrValidityErr

; verify DataCounter
                        MOVFF   ER_Serial1_RX_DataCounterG,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferLength>>D'16')&0xFF
                        BNZ     iER_ChkRX1_DataCounterValidity
                        MOVFF   ER_Serial1_RX_DataCounterH,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferLength>>D'8')&0xFF
                        BNZ     iER_ChkRX1_DataCounterValidity
                        MOVFF   ER_Serial1_RX_DataCounterL,WREG
                        SUBLW   _ER_SERIAL1_RX_BufferLength&0xFF
iER_ChkRX1_DataCounterValidity:
                        BNC     iER_ChkRX1_DataCntrValidityErr
; verified OK
                        BCF     STATUS,Z
                        RETLW   0xFF
iER_ChkRX1_DataPtrValidityErr:
; Unexpected condition
                MOVLW   _ER_RX1_PtrIntegrityError
                GOTO    CriticalErrorHalt
iER_ChkRX1_DataCntrValidityErr:
; Unexpected condition
                MOVLW   _ER_RX1_CntrIntegrityError
                GOTO    CriticalErrorHalt
;                        BSF     STATUS,Z
;                        RETLW   0x00

;--------------------------------------------------------------------
; out: Zero flag is set if error
ER_ChkRX1_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
                        MOVFF   ER_Serial1_RX_DataPointerG,temp
                        MOVLW   (_ER_SERIAL1_RX_BufferBegin>>D'16')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_ChkRX1_DataPointer01

                        MOVFF   ER_Serial1_RX_DataPointerH,temp
                        MOVLW   (_ER_SERIAL1_RX_BufferBegin>>D'8')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_ChkRX1_DataPointer01

                        MOVFF   ER_Serial1_RX_DataPointerL,temp
                        MOVLW   _ER_SERIAL1_RX_BufferBegin&0xFF
                        SUBWF   temp,w
ER_ChkRX1_DataPointer01:
                        BNC     ER_ChkRX1_DataPtrValidityErr

                        MOVFF   ER_Serial1_RX_DataPointerG,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferEnd>>D'16')&0xFF
                        BNZ     ER_ChkRX1_DataPointer02
                        MOVFF   ER_Serial1_RX_DataPointerH,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferEnd>>D'8')&0xFF
                        BNZ     ER_ChkRX1_DataPointer02
                        MOVFF   ER_Serial1_RX_DataPointerL,WREG
                        SUBLW   _ER_SERIAL1_RX_BufferEnd&0xFF
ER_ChkRX1_DataPointer02:
                        BNC     ER_ChkRX1_DataPtrValidityErr


; verify DataCounter
                        MOVFF   ER_Serial1_RX_DataCounterG,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferLength>>D'16')&0xFF
                        BNZ     ER_ChkRX1_DataCounterValidity
                        MOVFF   ER_Serial1_RX_DataCounterH,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferLength>>D'8')&0xFF
                        BNZ     ER_ChkRX1_DataCounterValidity
                        MOVFF   ER_Serial1_RX_DataCounterL,WREG
                        SUBLW   _ER_SERIAL1_RX_BufferLength&0xFF
ER_ChkRX1_DataCounterValidity:
                        BNC     ER_ChkRX1_DataCntrValidityErr
; verified OK
                        BCF     STATUS,Z
                        RETLW   0xFF
ER_ChkRX1_DataPtrValidityErr:
; Unexpected condition
                MOVLW   _ER_RX1_PtrIntegrityError
                GOTO    CriticalErrorHalt
ER_ChkRX1_DataCntrValidityErr:
; Unexpected condition
                MOVLW   _ER_RX1_CntrIntegrityError
                GOTO    CriticalErrorHalt
;                        BSF     STATUS,Z
;                        RETLW   0x00

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
ER_iPutByteToRX1_Queue:
; keep WREG
                        MOVFF   WREG,ER_iKeepWREG
; check integrity
                        RCALL   iER_ChkRX1_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
                        MOVFF   ER_Serial1_RX_DataCounterG,ER_iTemp
                        MOVLW   (_ER_SERIAL1_RX_BufferLength>>D'16')&0xFF
                        SUBWF   ER_iTemp,w
                        BNZ     iER_PutByteToRX1_Queue01
                        MOVFF   ER_Serial1_RX_DataCounterH,ER_iTemp
                        MOVLW   (_ER_SERIAL1_RX_BufferLength>>D'8')&0xFF
                        SUBWF   ER_iTemp,w
                        BNZ     iER_PutByteToRX1_Queue01
                        MOVFF   ER_Serial1_RX_DataCounterL,ER_iTemp
                        MOVLW   _ER_SERIAL1_RX_BufferLength&0xFF
                        SUBWF   ER_iTemp,w
                        BNZ     iER_PutByteToRX1_Queue01
; counter == length, queue is full
                        BRA     iER_PutByteToRX1_QueueFullErr
iER_PutByteToRX1_Queue01:
                        BC      iER_PutByteToRX1_QueueFullErr                ; queue is full
; we have free space in buffer
; calculate address of "last free" location
                        MOVFF   ER_Serial1_RX_DataPointerG,iSRAM_AddressG
                        MOVFF   ER_Serial1_RX_DataPointerH,iSRAM_AddressH
                        MOVFF   ER_Serial1_RX_DataPointerL,iSRAM_AddressL
; SRAM_Address+=DataCounter
                        MOVFF   ER_Serial1_RX_DataCounterL,ER_iTemp
                        MOVFF   iSRAM_AddressL,WREG
                        ADDWF   ER_iTemp,w
                        MOVFF   WREG,iSRAM_AddressL

                        MOVFF   ER_Serial1_RX_DataCounterH,ER_iTemp
                        MOVFF   iSRAM_AddressH,WREG
                        ADDWFC  ER_iTemp,w
                        MOVFF   WREG,iSRAM_AddressH

                        MOVFF   ER_Serial1_RX_DataCounterG,ER_iTemp
                        MOVFF   iSRAM_AddressG,WREG
                        ADDWFC  ER_iTemp,w
                        MOVFF   WREG,iSRAM_AddressG
;
; check if location exceeds right border then count from the beginning
                        MOVFF   iSRAM_AddressG,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferEnd>>D'16')&0xFF
                        BNZ     iER_PutByteToRX1_Queue01a
                        MOVFF   iSRAM_AddressH,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferEnd>>D'8')&0xFF
                        BNZ     iER_PutByteToRX1_Queue01a
                        MOVFF   iSRAM_AddressL,WREG
                        SUBLW   _ER_SERIAL1_RX_BufferEnd&0xFF
iER_PutByteToRX1_Queue01a:
                        BC     iER_PutByteToRX1_Queue02     ; no correction needed
; select desired position from the beginning
#if 1
                        MOVFF   iSRAM_AddressL,ER_iTemp
                        MOVLW   _ER_SERIAL1_RX_BufferLength&0xFF
                        SUBWF   ER_iTemp,w
                        MOVFF   WREG,iSRAM_AddressL

                        MOVFF   iSRAM_AddressH,ER_iTemp
                        MOVLW   (_ER_SERIAL1_RX_BufferLength>>D'8')&0xFF
                        SUBWFB  ER_iTemp,w
                        MOVFF   WREG,iSRAM_AddressH

                        MOVFF   iSRAM_AddressG,ER_iTemp
                        MOVLW   (_ER_SERIAL1_RX_BufferLength>>D'16')&0xFF
                        SUBWFB  ER_iTemp,w
                        MOVFF   WREG,iSRAM_AddressG
#else
        ERROR   "Need corrections!"
#endif
iER_PutByteToRX1_Queue02:
; place data to SRAM
;                        MOVFF    ER_iKeepWREG,WREG
;        CALL    ShowParamsRX1i
;        MOVFF   iSRAM_AddressG,Data00
;        MOVFF   iSRAM_AddressH,Data01
;        MOVFF   iSRAM_AddressL,Data02
;        MOVFF   WREG,Data03
                        MOVFF   ER_iKeepWREG,WREG
                        CALL    iSRAM_Write
; increment counter
                        MOVFF   ER_Serial1_RX_DataCounterL,WREG
                        INCF    WREG,w
                        MOVFF   WREG,ER_Serial1_RX_DataCounterL
                        BNZ     iER_PutByteToRX1_Queue02a

                        MOVFF   ER_Serial1_RX_DataCounterH,WREG
                        INCF    WREG,w
                        MOVFF   WREG,ER_Serial1_RX_DataCounterH
                        BNZ     iER_PutByteToRX1_Queue02a

                        MOVFF   ER_Serial1_RX_DataCounterG,WREG
                        INCF    WREG,w
                        MOVFF   WREG,ER_Serial1_RX_DataCounterG
iER_PutByteToRX1_Queue02a:
#if 0
; range check - looks like it is not needed
#endif
                        BCF     STATUS,Z        ; ok
                        BRA     iER_PutByteToRX1_QueueRestW
iER_PutByteToRX1_QueueFullErr:
; Replace last character in buffer by '*' to indicate an overflow condition
#if 1
; calculate address of last character location
                        MOVFF   ER_Serial1_RX_DataPointerG,iSRAM_AddressG
                        MOVFF   ER_Serial1_RX_DataPointerH,iSRAM_AddressH
                        MOVFF   ER_Serial1_RX_DataPointerL,iSRAM_AddressL

; SRAM_Address+=DataCounter
                        MOVFF   ER_Serial1_RX_DataCounterL,temp
                        MOVFF   iSRAM_AddressL,WREG
                        ADDWF   temp,w
                        MOVFF   WREG,iSRAM_AddressL

                        MOVFF   ER_Serial1_RX_DataCounterH,temp
                        MOVFF   iSRAM_AddressH,WREG
                        ADDWFC  temp,w
                        MOVFF   WREG,iSRAM_AddressH

                        MOVFF   ER_Serial1_RX_DataCounterG,temp
                        MOVFF   iSRAM_AddressG,WREG
                        ADDWFC  temp,w
                        MOVFF   WREG,iSRAM_AddressG

; SRAM_Address--
                        MOVFF   iSRAM_AddressL,WREG
                        DECF    WREG,w
                        MOVFF   WREG,iSRAM_AddressL
                        INCF    WREG,w
                        BNZ     iPB_RX1_L001

                        MOVFF   iSRAM_AddressH,WREG
                        DECF    WREG,w
                        MOVFF   WREG,iSRAM_AddressH
                        INCF    WREG,w
                        BNZ     iPB_RX1_L001

                        MOVFF   iSRAM_AddressG,WREG
                        DECF    WREG,w
                        MOVFF   WREG,iSRAM_AddressG
iPB_RX1_L001:
;
; check if location exceeds right border then count from the beginning
                        MOVFF   iSRAM_AddressG,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferEnd>>D'16')&0xFF
                        BNZ     iPB_RX1_L001a
                        MOVFF   iSRAM_AddressH,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferEnd>>D'8')&0xFF
                        BNZ     iPB_RX1_L001a
                        MOVFF   iSRAM_AddressL,WREG
                        SUBLW   _ER_SERIAL1_RX_BufferEnd&0xFF
iPB_RX1_L001a:
                        BC      iPB_RX1_L002     ; no correction needed
; select desired position from the beginning
#if 1
                        MOVFF   iSRAM_AddressL,ER_iTemp
                        MOVLW   _ER_SERIAL1_RX_BufferLength&0xFF
                        SUBWF   ER_iTemp,w
                        MOVFF   WREG,iSRAM_AddressL

                        MOVFF   iSRAM_AddressH,ER_iTemp
                        MOVLW   (_ER_SERIAL1_RX_BufferLength>>D'8')&0xFF
                        SUBWFB  ER_iTemp,w
                        MOVFF   iSRAM_AddressH,WREG

                        MOVFF   iSRAM_AddressG,ER_iTemp
                        MOVLW   (_ER_SERIAL1_RX_BufferLength>>D'16')&0xFF
                        SUBWFB  ER_iTemp,w
                        MOVFF   iSRAM_AddressG,WREG
#else
        ERROR   "Need corrections!"
#endif
iPB_RX1_L002:
                        MOVLW   '*'
                        CALL    iSRAM_Write
;               CALL    ShowParamsRX1i
;        MOVFF   iSRAM_AddressG,Data00
;        MOVFF   iSRAM_AddressH,Data01
;        MOVFF   iSRAM_AddressL,Data02
;        MOVFF   WREG,Data03

#endif  ; replace

#if 0
; remove this later
                MOVLW   _ER_RX1_QueueOverflowError
                CALL    CriticalErrorHalt
#endif
; queue overflow error
                        BSF     STATUS,Z
iER_PutByteToRX1_QueueRestW:
                        MOVFF   ER_iKeepWREG,WREG
                        RETURN


;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
ER_PutByteToTX1_Queue:
; keep WREG
                        MOVFF   WREG,ER_KeepWREG
; check integrity
                        RCALL   ER_ChkTX1_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
                        MOVFF   ER_Serial1_TX_DataCounterG,temp
                        MOVLW   (_ER_SERIAL1_TX_BufferLength>>D'16')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_PutByteToTX1_Queue01
                        MOVFF   ER_Serial1_TX_DataCounterH,temp
                        MOVLW   (_ER_SERIAL1_TX_BufferLength>>D'8')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_PutByteToTX1_Queue01
                        MOVFF   ER_Serial1_TX_DataCounterL,temp
                        MOVLW   _ER_SERIAL1_TX_BufferLength&0xFF
                        SUBWF   temp,w
                        BNZ     ER_PutByteToTX1_Queue01
; counter == length, queue is full
                        BRA     ER_PutByteToTX1_QueueFullErr
ER_PutByteToTX1_Queue01:
                        BC      ER_PutByteToTX1_QueueFullErr                ; queue is full
; we have free space in buffer
; calculate address of "last free" location
                        MOVFF   ER_Serial1_TX_DataPointerG,SRAM_AddressG
                        MOVFF   ER_Serial1_TX_DataPointerH,SRAM_AddressH
                        MOVFF   ER_Serial1_TX_DataPointerL,SRAM_AddressL
; SRAM_Address+=DataCounter
                        MOVFF   ER_Serial1_TX_DataCounterL,temp
                        MOVFF   SRAM_AddressL,WREG
                        ADDWF   temp,w
                        MOVFF   WREG,SRAM_AddressL

                        MOVFF   ER_Serial1_TX_DataCounterH,temp
                        MOVFF   SRAM_AddressH,WREG
                        ADDWFC  temp,w
                        MOVFF   WREG,SRAM_AddressH

                        MOVFF   ER_Serial1_TX_DataCounterG,temp
                        MOVFF   SRAM_AddressG,WREG
                        ADDWFC  temp,w
                        MOVFF   WREG,SRAM_AddressG
;
; check if location exceeds right border then count from the beginning
; $$$ current Address - Length
                        MOVFF   SRAM_AddressG,WREG
                        SUBLW   (_ER_SERIAL1_TX_BufferEnd>>D'16')&0xFF
                        BNZ     ER_PutByteToTX1_Queue01a
                        MOVFF   SRAM_AddressH,WREG
                        SUBLW   (_ER_SERIAL1_TX_BufferEnd>>D'8')&0xFF
                        BNZ     ER_PutByteToTX1_Queue01a
                        MOVFF   SRAM_AddressL,WREG
                        SUBLW   _ER_SERIAL1_TX_BufferEnd&0xFF
ER_PutByteToTX1_Queue01a:
                        BC      ER_PutByteToTX1_Queue02     ; no correction needed
; select desired position from the beginning
#if 1
                        MOVFF   SRAM_AddressL,temp
                        MOVLW   _ER_SERIAL1_TX_BufferLength&0xFF
                        SUBWF   temp,w
                        MOVFF   WREG,SRAM_AddressL

                        MOVFF   SRAM_AddressH,temp
                        MOVLW   (_ER_SERIAL1_TX_BufferLength>>D'8')&0xFF
                        SUBWFB  temp,w
                        MOVFF   WREG,SRAM_AddressH

                        MOVFF   SRAM_AddressG,temp
                        MOVLW   (_ER_SERIAL1_TX_BufferLength>>D'16')&0xFF
                        SUBWFB  temp,w
                        MOVFF   WREG,SRAM_AddressG
#else
        ERROR   "Need corrections!"
#endif
ER_PutByteToTX1_Queue02:
; place data to SRAM
;                        MOVFF    ER_KeepWREG,WREG
;        CALL    ShowParamsTX1
                        MOVFF   ER_KeepWREG,WREG
        BCF     INTCON,GIE
                        CALL    SRAM_Write
        BSF     INTCON,GIE
; increment counter
                        MOVFF   ER_Serial1_TX_DataCounterL,WREG
                        INCF    WREG,w
                        MOVFF   WREG,ER_Serial1_TX_DataCounterL
                        BNZ     ER_PutByteToTX1_Queue02a

                        MOVFF   ER_Serial1_TX_DataCounterH,WREG
                        INCF    WREG,w
                        MOVFF   WREG,ER_Serial1_TX_DataCounterH
                        BNZ     ER_PutByteToTX1_Queue02a

                        MOVFF   ER_Serial1_TX_DataCounterG,WREG
                        INCF    WREG,w
                        MOVFF   WREG,ER_Serial1_TX_DataCounterG
ER_PutByteToTX1_Queue02a:
#if 0
; range check - looks like it is not needed
#endif
                        BCF     STATUS,Z        ; ok
                        BRA     ER_PutByteToTX1_QueueRestW
ER_PutByteToTX1_QueueFullErr:
; Replace last character in buffer by '*' to indicate an overflow condition
#if 1
; calculate address of last character location
                        MOVFF   ER_Serial1_TX_DataPointerG,SRAM_AddressG
                        MOVFF   ER_Serial1_TX_DataPointerH,SRAM_AddressH
                        MOVFF   ER_Serial1_TX_DataPointerL,SRAM_AddressL

; SRAM_Address+=DataCounter
                        MOVFF   ER_Serial1_TX_DataCounterL,temp
                        MOVFF   SRAM_AddressL,WREG
                        ADDWF   temp,w
                        MOVFF   WREG,SRAM_AddressL

                        MOVFF   ER_Serial1_TX_DataCounterH,temp
                        MOVFF   SRAM_AddressH,WREG
                        ADDWFC  temp,w
                        MOVFF   WREG,SRAM_AddressH

                        MOVFF   ER_Serial1_TX_DataCounterG,temp
                        MOVFF   SRAM_AddressG,WREG
                        ADDWFC  temp,w
                        MOVFF   WREG,SRAM_AddressG

; SRAM_Address--
                        MOVFF   SRAM_AddressL,WREG
                        DECF    WREG,w
                        MOVFF   WREG,SRAM_AddressL
                        INCF    WREG,w
                        BNZ     PB_TX1_L001

                        MOVFF   SRAM_AddressH,WREG
                        DECF    WREG,w
                        MOVFF   WREG,SRAM_AddressH
                        INCF    WREG,w
                        BNZ     PB_TX1_L001

                        MOVFF   SRAM_AddressG,WREG
                        DECF    WREG,w
                        MOVFF   WREG,SRAM_AddressG
PB_TX1_L001:
;
; check if location exceeds right border then count from the beginning
                        MOVFF   SRAM_AddressG,WREG
                        SUBLW   (_ER_SERIAL1_TX_BufferEnd>>D'16')&0xFF
                        BNZ     PB_TX1_L001a
                        MOVFF   SRAM_AddressH,WREG
                        SUBLW   (_ER_SERIAL1_TX_BufferEnd>>D'8')&0xFF
                        BNZ     PB_TX1_L001a
                        MOVFF   SRAM_AddressL,WREG
                        SUBLW   _ER_SERIAL1_TX_BufferEnd&0xFF
PB_TX1_L001a:
                        BC      PB_TX1_L002     ; no correction needed
; select desired position from the beginning
#if 1
;                MOVLW   _TrapError01
;                CALL    CriticalErrorHalt

                        MOVFF   SRAM_AddressL,temp
                        MOVLW   _ER_SERIAL1_TX_BufferLength&0xFF
                        SUBWF   temp,w
                        MOVFF   WREG,SRAM_AddressL

                        MOVFF   SRAM_AddressH,temp
                        MOVLW   (_ER_SERIAL1_TX_BufferLength>>D'8')&0xFF
                        SUBWFB  temp,w
                        MOVFF   SRAM_AddressH,WREG

                        MOVFF   SRAM_AddressG,temp
                        MOVLW   (_ER_SERIAL1_TX_BufferLength>>D'16')&0xFF
                        SUBWFB  temp,w
                        MOVFF   SRAM_AddressG,WREG
#else
        ERROR   "Need corrections!"
#endif
PB_TX1_L002:
                        MOVLW   '*'
        BCF     INTCON,GIE
                        CALL    SRAM_Write
        BSF     INTCON,GIE
;               CALL    ShowParamsTX1
#endif  ; replace

#if 0
; remove this later
                MOVLW   _ER_TX1_QueueOverflowError
                CALL    CriticalErrorHalt
#endif
; queue overflow error
                        BSF     STATUS,Z
ER_PutByteToTX1_QueueRestW:
                        MOVFF   ER_KeepWREG,WREG
                        RETURN

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
ER_GetByteFromTX1_Queue:
; check integrity
                        RCALL   ER_ChkTX1_DataPointersIntegrity
; check if have something in the TX queue
                        CALL    ER_TX1_QueueStatusEmpty
                        BNZ     ER_GetByteFromTX1_Queue01
; error (empty queue)
;GetByteFromTX1_QueueEmptyError:
                        MOVLW   0x00
                        BSF     STATUS,Z
                        BRA     ER_GetByteFromTX1_QueueRet
ER_GetByteFromTX1_Queue01:

; get byte from current pointer and move pointer to the next location
                        MOVFF   ER_Serial1_TX_DataPointerG,SRAM_AddressG
                        MOVFF   ER_Serial1_TX_DataPointerH,SRAM_AddressH
                        MOVFF   ER_Serial1_TX_DataPointerL,SRAM_AddressL

                BCF     INTCON,GIE
                        CALL    SRAM_Read       ; result: SRAM_Data
                BCF     INTCON,GIE
;        CALL    ShowParamsTX1
; increment SRAM address
                        MOVFF   SRAM_AddressL,WREG
                        INCF    WREG,w
                        MOVFF   WREG,SRAM_AddressL
                        BNZ     ER_GetByteFromTX1_Queue01b

                        MOVFF   SRAM_AddressH,WREG
                        INCF    WREG,w
                        MOVFF   WREG,SRAM_AddressH
                        BNZ     ER_GetByteFromTX1_Queue01b

                        MOVFF   SRAM_AddressG,WREG
                        INCF    WREG,w
                        MOVFF   WREG,SRAM_AddressG
ER_GetByteFromTX1_Queue01b:

; check if location exceeds right border then count from the beginning
                        MOVFF    SRAM_AddressG,WREG
                        SUBLW   (_ER_SERIAL1_TX_BufferEnd>>D'16')&0xFF
                        BNZ     ER_GetByteFromTX1_Queue01a
                        MOVFF   SRAM_AddressH,WREG
                        SUBLW   (_ER_SERIAL1_TX_BufferEnd>>D'8')&0xFF
                        BNZ     ER_GetByteFromTX1_Queue01a
                        MOVFF   SRAM_AddressL,WREG
                        SUBLW   _ER_SERIAL1_TX_BufferEnd&0xFF
ER_GetByteFromTX1_Queue01a:
                        BC      ER_GetByteFromTX1_Queue02     ; no correction needed
; select desired position from the beginning
#if 1
;                MOVLW   _TrapError02
;                CALL    CriticalErrorHalt

                        MOVFF   SRAM_AddressL,temp
                        MOVLW   _ER_SERIAL1_TX_BufferLength&0xFF
                        SUBWF   temp,w
                        MOVFF   WREG,SRAM_AddressL

                        MOVFF   SRAM_AddressH,temp
                        MOVLW   (_ER_SERIAL1_TX_BufferLength>>D'8')&0xFF
                        SUBWFB  temp,w
                        MOVFF   WREG,SRAM_AddressH

                        MOVFF   SRAM_AddressG,temp
                        MOVLW   (_ER_SERIAL1_TX_BufferLength>>D'16')&0xFF
                        SUBWFB  temp,w
                        MOVFF   WREG,SRAM_AddressG
#else
;                        MOVLW   _ER_SERIAL1_TX_BufferBegin&0xFF
;                        MOVFF   WREG,SRAM_AddressL
;                        MOVLW   (_ER_SERIAL1_TX_BufferBegin>>D'8')&0xFF
;                        MOVFF   WREG,SRAM_AddressH
;                        MOVLW   (_ER_SERIAL1_TX_BufferBegin>>D'16')&0xFF
;                        MOVFF   WREG,SRAM_AddressG
        ERROR   "Need corrections!"
#endif
ER_GetByteFromTX1_Queue02:
; update pointer
                        MOVFF   SRAM_AddressG,ER_Serial1_TX_DataPointerG
                        MOVFF   SRAM_AddressH,ER_Serial1_TX_DataPointerH
                        MOVFF   SRAM_AddressL,ER_Serial1_TX_DataPointerL
; decrement counter
                        MOVFF   ER_Serial1_TX_DataCounterL,WREG
                        DECF    WREG,w
                        MOVFF   WREG,ER_Serial1_TX_DataCounterL
                        INCF    WREG,w
                        BNZ     ER_GetByteFromTX1_Queue02a

                        MOVFF   ER_Serial1_TX_DataCounterH,WREG
                        DECF    WREG,w
                        MOVFF   WREG,ER_Serial1_TX_DataCounterH
                        INCF    WREG,w
                        BNZ     ER_GetByteFromTX1_Queue02a

                        MOVFF   ER_Serial1_TX_DataCounterG,WREG
                        DECF    WREG,w
                        MOVFF   WREG,ER_Serial1_TX_DataCounterG
ER_GetByteFromTX1_Queue02a:
                        MOVFF   SRAM_Data,WREG
                        BCF     STATUS,Z
ER_GetByteFromTX1_QueueRet:
                        RETURN

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
ER_GetByteFromRX1_Queue:
; check integrity
                        RCALL   ER_ChkRX1_DataPointersIntegrity
; check if have something in the TX queue
                        CALL    ER_RX1_QueueStatusEmpty
                        BNZ     ER_GetByteFromRX1_Queue01
; error (empty queue)
;GetByteFromRX1_QueueEmptyError:
                        MOVLW   0x00
                        BSF     STATUS,Z
                        BRA     ER_GetByteFromRX1_QueueRet
ER_GetByteFromRX1_Queue01:

; get byte from current pointer and move pointer to the next location
                        MOVFF   ER_Serial1_RX_DataPointerG,SRAM_AddressG
                        MOVFF   ER_Serial1_RX_DataPointerH,SRAM_AddressH
                        MOVFF   ER_Serial1_RX_DataPointerL,SRAM_AddressL

                BCF     INTCON,GIE
                        CALL    SRAM_Read       ; result: SRAM_Data
                BSF     INTCON,GIE
;        CALL    ShowParamsRX1
;        MOVFF   SRAM_AddressG,Data00
;        MOVFF   SRAM_AddressH,Data01
;        MOVFF   SRAM_AddressL,Data02
;        MOVFF   WREG,Data03

; increment SRAM address
                        MOVFF   SRAM_AddressL,WREG
                        INCF    WREG,w
                        MOVFF   WREG,SRAM_AddressL
                        BNZ     ER_GetByteFromRX1_Queue01b

                        MOVFF   SRAM_AddressH,WREG
                        INCF    WREG,w
                        MOVFF   WREG,SRAM_AddressH
                        BNZ     ER_GetByteFromRX1_Queue01b

                        MOVFF   SRAM_AddressG,WREG
                        INCF    WREG,w
                        MOVFF   WREG,SRAM_AddressG
ER_GetByteFromRX1_Queue01b:

; check if location exceeds right border then count from the beginning
                        MOVFF    SRAM_AddressG,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferEnd>>D'16')&0xFF
                        BNZ     ER_GetByteFromRX1_Queue01a
                        MOVFF   SRAM_AddressH,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferEnd>>D'8')&0xFF
                        BNZ     ER_GetByteFromRX1_Queue01a
                        MOVFF   SRAM_AddressL,WREG
                        SUBLW   _ER_SERIAL1_RX_BufferEnd&0xFF
ER_GetByteFromRX1_Queue01a:
                        BC      ER_GetByteFromRX1_Queue02     ; no correction needed
; select desired position from the beginning
#if 1
                        MOVFF   SRAM_AddressL,temp
                        MOVLW   _ER_SERIAL1_RX_BufferLength&0xFF
                        SUBWF   temp,w
                        MOVFF   WREG,SRAM_AddressL

                        MOVFF   SRAM_AddressH,temp
                        MOVLW   (_ER_SERIAL1_RX_BufferLength>>D'8')&0xFF
                        SUBWFB  temp,w
                        MOVFF   WREG,SRAM_AddressH

                        MOVFF   SRAM_AddressG,temp
                        MOVLW   (_ER_SERIAL1_RX_BufferLength>>D'16')&0xFF
                        SUBWFB  temp,w
                        MOVFF   WREG,SRAM_AddressG
#else
;                        MOVLW   _ER_SERIAL1_RX_BufferBegin&0xFF
;                        MOVFF   WREG,SRAM_AddressG
;                        MOVLW   (_ER_SERIAL1_RX_BufferBegin>>D'8')&0xFF
;                        MOVFF   WREG,SRAM_AddressH
;                        MOVLW   (_ER_SERIAL1_RX_BufferBegin>>D'8')&0xFF
;                        MOVFF   WREG,SRAM_AddressL
        ERROR   "Need corrections!"
#endif
ER_GetByteFromRX1_Queue02:
; update pointer
                        MOVFF   SRAM_AddressG,ER_Serial1_RX_DataPointerG
                        MOVFF   SRAM_AddressH,ER_Serial1_RX_DataPointerH
                        MOVFF   SRAM_AddressL,ER_Serial1_RX_DataPointerL
; decrement counter
                        MOVFF   ER_Serial1_RX_DataCounterL,WREG
                        DECF    WREG,w
                        MOVFF   WREG,ER_Serial1_RX_DataCounterL
                        INCF    WREG,w
                        BNZ     ER_GetByteFromRX1_Queue02a

                        MOVFF   ER_Serial1_RX_DataCounterH,WREG
                        DECF    WREG,w
                        MOVFF   WREG,ER_Serial1_RX_DataCounterH
                        INCF    WREG,w
                        BNZ     ER_GetByteFromRX1_Queue02a

                        MOVFF   ER_Serial1_RX_DataCounterG,WREG
                        DECF    WREG,w
                        MOVFF   WREG,ER_Serial1_RX_DataCounterG
ER_GetByteFromRX1_Queue02a:
                        MOVFF   SRAM_Data,WREG
                        BCF     STATUS,Z
ER_GetByteFromRX1_QueueRet:
                        RETURN

