;--------------------------------------------------------------------
; external SRAM data buffer support

; used routines from sram.asm:
; SRAM_Init
; SRAM_Read
; SRAM_Write

#define _ER_BufferBegin         0x000000
#define _ER_BufferEnd           0x1FF ;0x01FFFF
_ER_BufferLength		EQU	(_ER_BufferEnd-_ER_BufferBegin+1)

;#define _ER_Size        0x020000

; used memory:
;ER_DataPointerG                EQU     BASERAM+0x01
;ER_DataPointerH                EQU     BASERAM+0x02
;ER_DataPointerL                EQU     BASERAM+0x03
;ER_DataCounterG                EQU     BASERAM+0x04
;ER_DataCounterH                EQU     BASERAM+0x05
;ER_DataCounterL                EQU     BASERAM+0x06
;ER_KeepWREG                    EQU     BASERAM+0x07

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
ER_Init:
                        CLRF    ER_DataPointerG
                        CLRF    ER_DataPointerH
                        CLRF    ER_DataPointerL

                        CLRF    ER_DataCounterG
                        CLRF    ER_DataCounterH
                        CLRF    ER_DataCounterL
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
ER_CheckStatusEmpty:
                        MOVF    ER_DataCounterG,w
                        IORWF   ER_DataCounterH,w
                        IORWF   ER_DataCounterL,w
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is full
ER_CheckStatusFull:
                        MOVLW   (_ER_BufferLength>>D'16')&0xFF
                        SUBWF   ER_DataCounterG,w
                        BNZ     ER_CheckStatusFullRetNZ
                        MOVLW   (_ER_BufferLength>>D'8')&0xFF
                        SUBWF   ER_DataCounterH,w
                        BNZ     ER_CheckStatusFullRetNZ
                        MOVLW   _ER_BufferLength&0xFF
                        SUBWF   ER_DataCounterL,w
                        BNZ     ER_CheckStatusFullRetNZ
;ER_CheckStatusFullRetZ:
; queue is full
                        BSF     STATUS,Z
                        RETLW   0x00
ER_CheckStatusFullRetNZ:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
ER_PutByte:
; keep WREG
                        MOVFF   WREG,ER_KeepWREG
; check integrity
                        RCALL   ChkER_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
                        MOVLW   (_ER_BufferLength>>D'16')&0xFF
                        SUBWF   ER_DataCounterG,w
                        BNZ     PutByteToER_Queue01
                        MOVLW   (_ER_BufferLength>>D'8')&0xFF
                        SUBWF   ER_DataCounterH,w
                        BNZ     PutByteToER_Queue01
                        MOVLW   _ER_BufferLength&0xFF
                        SUBWF   ER_DataCounterL,w
                        BNZ     PutByteToER_Queue01
; counter == length, queue is full
#if 0
                        CALL    ER_GetByte
                        MOVFF   ER_KeepWREG,ER_KeepWREG1
                        MOVLW   '*'
                        MOVFF   WREG,ER_KeepWREG
                        CALL    PutByteToER_Queue01s
                        MOVFF   ER_KeepWREG1,WREG
#endif
                        BRA     PutByteToER_QueueFullErr
PutByteToER_Queue01:
                        BC      PutByteToER_QueueFullErr                ; queue is full
PutByteToER_Queue01s:
; we have free space in buffer
; calculate address of "last free" location
                        MOVF    ER_DataPointerG,w
                        MOVWF   SRAM_AddressG
                        MOVF    ER_DataPointerH,w
                        MOVWF   SRAM_AddressH
                        MOVF    ER_DataPointerL,w
                        MOVWF   SRAM_AddressL

; SRAM_Address+=DataCounter
                        MOVF    ER_DataCounterL,w
                        ADDWF   SRAM_AddressL,f

                        MOVF    ER_DataCounterH,w
                        BTFSC   STATUS,C
                        INCFSZ  ER_DataCounterH,w
                        ADDWF   SRAM_AddressH,f

                        MOVF    ER_DataCounterG,w
                        BTFSC   STATUS,C
                        INCFSZ  ER_DataCounterG,w
                        ADDWF   SRAM_AddressG,f
;
; check if location exceeds right border then count from the beginning
                        MOVF    SRAM_AddressG,w
                        SUBLW   (_ER_BufferLength>>D'16')&0xFF
                        BNZ     PutByteToER_Queue01a
                        MOVF    SRAM_AddressH,w
                        SUBLW   (_ER_BufferLength>>D'8')&0xFF
                        BNZ     PutByteToER_Queue01a
                        MOVF    SRAM_AddressL,w
                        SUBLW   _ER_BufferLength&0xFF
PutByteToER_Queue01a:
                        BC      PutByteToER_Queue02     ; no correction needed
; select desired position from the beginning
#if 1
                        MOVLW   _ER_BufferLength&0xFF
                        SUBWF   SRAM_AddressL,f
                        MOVLW   (_ER_BufferLength>>D'8')&0xFF
                        SUBWFB  SRAM_AddressH,f
                        MOVLW   (_ER_BufferLength>>D'16')&0xFF
                        SUBWFB  SRAM_AddressG,f
#else
        ERROR   "Need corrections!"
#endif
PutByteToER_Queue02:
; place data to SRAM
                        MOVFF    ER_KeepWREG,WREG
        CALL    ShowParamsWr
        MOVFF   ER_KeepWREG,WREG
                        CALL    SRAM_Write
; increment counter
                        INCFSZ  ER_DataCounterL,f
                        BRA     PutByteToER_Queue02a
                        INCFSZ  ER_DataCounterH,f
                        BRA     PutByteToER_Queue02a
                        INCF    ER_DataCounterG,f
PutByteToER_Queue02a:
#if 0
; range check - looks like it is not needed
#endif
                        BCF     STATUS,Z        ; ok
                        BRA     PutByteToER_QueueRestW
PutByteToER_QueueFullErr:
; Replace last character in buffer by '*' to indicate an overflow condition
#if 1
; calculate address of last character location
                        MOVF    ER_DataPointerG,w
                        MOVWF   SRAM_AddressG
                        MOVF    ER_DataPointerH,w
                        MOVWF   SRAM_AddressH
                        MOVF    ER_DataPointerL,w
                        MOVWF   SRAM_AddressL

; SRAM_Address+=DataCounter
                        MOVF    ER_DataCounterL,w
                        ADDWF   SRAM_AddressL,f

                        MOVF    ER_DataCounterH,w
                        BTFSC   STATUS,C
                        INCFSZ  ER_DataCounterH,w
                        ADDWF   SRAM_AddressH,f

                        MOVF    ER_DataCounterG,w
                        BTFSC   STATUS,C
                        INCFSZ  ER_DataCounterG,w
                        ADDWF   SRAM_AddressG,f
; SRAM_Address--
			DECF	SRAM_AddressL,f
			INCFSZ	SRAM_AddressL,w
			BRA	PB_L001
			DECF	SRAM_AddressH,f
			INCFSZ	SRAM_AddressH,w
			BRA	PB_L001
			DECF	SRAM_AddressG,f
PB_L001:
;
; check if location exceeds right border then count from the beginning
                        MOVF    SRAM_AddressG,w
                        SUBLW   (_ER_BufferLength>>D'16')&0xFF
                        BNZ     PB_L001a
                        MOVF    SRAM_AddressH,w
                        SUBLW   (_ER_BufferLength>>D'8')&0xFF
                        BNZ     PB_L001a
                        MOVF    SRAM_AddressL,w
                        SUBLW   _ER_BufferLength&0xFF
PB_L001a:
                        BC      PB_L002     ; no correction needed
; select desired position from the beginning
#if 1
                        MOVLW   _ER_BufferLength&0xFF
                        SUBWF   SRAM_AddressL,f
                        MOVLW   (_ER_BufferLength>>D'8')&0xFF
                        SUBWFB  SRAM_AddressH,f
                        MOVLW   (_ER_BufferLength>>D'16')&0xFF
                        SUBWFB  SRAM_AddressG,f
#else
        ERROR   "Need corrections!"
#endif
PB_L002:
			MOVLW	'*'
                        CALL    SRAM_Write
#endif
#if 0
; remove this later
                MOVLW   _ER_QueueOverflowError
                CALL    CriticalErrorHalt
#endif
; queue overflow error
                        BSF     STATUS,Z
PutByteToER_QueueRestW:
                        MOVFF   ER_KeepWREG,WREG
                        RETURN

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
ER_GetByte:
; check integrity
                        RCALL   ChkER_DataPointersIntegrity
; check if have something in the TX queue
                        CALL    ER_CheckStatusEmpty
                        BNZ     GetByteFromER_Queue01
; error (empty queue)
;GetByteFromER_QueueEmptyError:
                        MOVLW   0x00
                        BSF     STATUS,Z
                        BRA     GetByteFromER_QueueRet
GetByteFromER_Queue01:

; get byte from current pointer and move pointer to the next location
                        MOVF    ER_DataPointerG,w
                        MOVWF   SRAM_AddressG
                        MOVF    ER_DataPointerH,w
                        MOVWF   SRAM_AddressH
                        MOVF    ER_DataPointerL,w
                        MOVWF   SRAM_AddressL

                        CALL    SRAM_Read       ; result: SRAM_Data
        CALL    ShowParamsRd
; increment SRAM address
                        INCFSZ  SRAM_AddressL,f
                        BRA     GetByteToER_Queue01b
                        INCFSZ  SRAM_AddressH,f
                        BRA     GetByteToER_Queue01b
                        INCF    SRAM_AddressG,f
GetByteToER_Queue01b:

; check if location exceeds right border then count from the beginning
                        MOVF    SRAM_AddressG,w
                        SUBLW   (_ER_BufferLength>>D'16')&0xFF
                        BNZ     GetByteToER_Queue01a
                        MOVF    SRAM_AddressH,w
                        SUBLW   (_ER_BufferLength>>D'8')&0xFF
                        BNZ     GetByteToER_Queue01a
                        MOVF    SRAM_AddressL,w
                        SUBLW   _ER_BufferLength&0xFF
GetByteToER_Queue01a:
                        BC      GetByteToER_Queue02     ; no correction needed
; select desired position from the beginning
#if 1
                        MOVLW   _ER_BufferLength&0xFF
                        SUBWF   SRAM_AddressL,f
                        MOVLW   (_ER_BufferLength>>D'8')&0xFF
                        SUBWFB  SRAM_AddressH,f
                        MOVLW   (_ER_BufferLength>>D'16')&0xFF
                        SUBWFB  SRAM_AddressG,f
#else
        ERROR   "Need corrections!"
#endif
GetByteToER_Queue02:
; update pointer
                        MOVFF   SRAM_AddressG,ER_DataPointerG
                        MOVFF   SRAM_AddressH,ER_DataPointerH
                        MOVFF   SRAM_AddressL,ER_DataPointerL
; decrement counter
                        DECF    ER_DataCounterL,f
                        INCFSZ  ER_DataCounterL,w
                        BRA     GetByteToER_Queue02a
                        DECF    ER_DataCounterH,f
                        INCFSZ  ER_DataCounterH,w
                        BRA     GetByteToER_Queue02a
                        DECF    ER_DataCounterG,f
GetByteToER_Queue02a:
; get result
;                        CALL    SRAM_Read
                        MOVFF   SRAM_Data,WREG
                        BCF     STATUS,Z
GetByteFromER_QueueRet:
                        RETURN

;--------------------------------------------------------------------
; out: Zero flag is set if error
ChkER_DataPointersIntegrity:
; DataPointer should be within specified range

                        MOVF    ER_DataPointerG,w
                        SUBLW   (_ER_BufferLength>>D'16')&0xFF
                        BNZ     ChkER_DataPointerValidity
                        MOVF    ER_DataPointerH,w
                        SUBLW   (_ER_BufferLength>>D'8')&0xFF
                        BNZ     ChkER_DataPointerValidity
                        MOVF    ER_DataPointerL,w
                        SUBLW   _ER_BufferLength&0xFF
ChkER_DataPointerValidity:
                        BNC     ChkER_DataPointerValidityErr
; verify DataCounter
                        MOVF    ER_DataCounterG,w
                        SUBLW   (_ER_BufferLength>>D'16')&0xFF
                        BNZ     ChkER_DataCounterValidity
                        MOVF    ER_DataCounterH,w
                        SUBLW   (_ER_BufferLength>>D'8')&0xFF
                        BNZ     ChkER_DataCounterValidity
                        MOVF    ER_DataCounterL,w
                        SUBLW   _ER_BufferLength&0xFF
ChkER_DataCounterValidity:
                        BNC     ChkER_DataPointerValidityErr
; verified OK
                        BCF     STATUS,Z
                        RETLW   0xFF
ChkER_DataPointerValidityErr:
; Unexpected condition
                MOVLW   _ER_PTR_IntegrityError
                GOTO    CriticalErrorHalt
                        BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
