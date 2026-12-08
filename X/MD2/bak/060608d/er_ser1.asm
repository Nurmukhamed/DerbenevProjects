;--------------------------------------------------------------------
; external SRAM data buffer support
; SERIAL1 routines

; Routines:
; ER_Serial1_Init

; Serial1 RX
;#define	_ER_SERIAL1_RX_BufferBegin	EQU	0x00000
;#define	_ER_SERIAL1_RX_BufferEnd	EQU	(D'32'*D'1024'-1)
;#define	_ER_SERIAL1_RX_BufferLength	EQU	(_ER_SERIAL1_RX_BufferEnd-_ER_SERIAL1_RX_BufferBegin+1)

; Serial1 TX
;#define	_ER_SERIAL1_TX_BufferBegin	EQU	(D'64'*D'1024')
;#define	_ER_SERIAL1_TX_BufferEnd	EQU	(D'74'*D'1024'-1)
;#define	_ER_SERIAL1_TX_BufferLength	EQU	(_ER_SERIAL1_TX_BufferEnd-_ER_SERIAL1_TX_BufferBegin+1)



;#define _ER_BufferBegin         0x000000
;#define _ER_BufferEnd           0x1F ;0x01FFFF
;_ER_BufferLength		EQU	(_ER_BufferEnd-_ER_BufferBegin+1)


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
			MOVLW	(_ER_SERIAL1_RX_BufferBegin>>D'16')&0xFF
                        MOVFF	WREG,ER_Serial1_RX_DataPointerG
			MOVLW	(_ER_SERIAL1_RX_BufferBegin>>D'8')&0xFF
                        MOVFF	WREG,ER_Serial1_RX_DataPointerH
			MOVLW	_ER_SERIAL1_RX_BufferBegin&0xFF
                        MOVFF	WREG,ER_Serial1_RX_DataPointerL

			MOVLW	0x00
                        MOVFF	WREG,ER_Serial1_RX_DataCounterG
                        MOVFF	WREG,ER_Serial1_RX_DataCounterH
                        MOVFF	WREG,ER_Serial1_RX_DataCounterL


			MOVLW	(_ER_SERIAL1_TX_BufferBegin>>D'16')&0xFF
                        MOVFF	WREG,ER_Serial1_TX_DataPointerG
			MOVLW	(_ER_SERIAL1_TX_BufferBegin>>D'8')&0xFF
                        MOVFF	WREG,ER_Serial1_TX_DataPointerH
			MOVLW	_ER_SERIAL1_TX_BufferBegin&0xFF
                        MOVFF	WREG,ER_Serial1_TX_DataPointerL

			MOVLW	0x00
                        MOVFF	WREG,ER_Serial1_TX_DataCounterG
                        MOVFF	WREG,ER_Serial1_TX_DataCounterH
                        MOVFF	WREG,ER_Serial1_TX_DataCounterL
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
ER_iRX1_QueueStatusEmpty:
                        MOVFF   ER_Serial1_RX_DataCounterG,WREG
			MOVF	WREG,f
			BNZ	ER_iRX1_CheckStatusEmptyRet
                        MOVFF   ER_Serial1_RX_DataCounterH,WREG
			MOVF	WREG,w
			BNZ	ER_iCheckStatusEmptyRet
                        MOVFF   ER_Serial1_RX_DataCounterL,WREG
			MOVF	WREG,w
ER_iRX1_CheckStatusEmptyRet:
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
ER_RX1_QueueStatusEmpty:
	        BTFSC   Flag,_InterruptsEnabled
	        BCF     INTCON,GIE
                        MOVFF   ER_Serial1_RX_DataCounterG,WREG
			MOVF	WREG,f
			BNZ	ER_RX1_CheckStatusEmptyRet
                        MOVFF   ER_Serial1_RX_DataCounterH,WREG
			MOVF	WREG,w
			BNZ	ER_CheckStatusEmptyRet
                        MOVFF   ER_Serial1_RX_DataCounterL,WREG
			MOVF	WREG,w
ER_RX1_CheckStatusEmptyRet:
	        BTFSC   Flag,_InterruptsEnabled
	        BSF     INTCON,GIE

                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
ER_TX1_QueueStatusEmpty:
                        MOVFF   ER_Serial1_TX_DataCounterG,WREG
			MOVF	WREG,f
			BNZ	ER_TX1_CheckStatusEmptyRet
                        MOVFF   ER_Serial1_TX_DataCounterH,WREG
			MOVF	WREG,w
			BNZ	ER_CheckStatusEmptyRet
                        MOVFF   ER_Serial1_TX_DataCounterL,WREG
			MOVF	WREG,w
ER_TX1_CheckStatusEmptyRet:
                        RETURN

#if 0
;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
ER_CheckStatusEmpty:
                        MOVFF   ER_DataCounterG,WREG
			MOVF	WREG,f
			BNZ	ER_CheckStatusEmptyRet
                        MOVFF   ER_DataCounterH,WREG
			MOVF	WREG,w
			BNZ	ER_CheckStatusEmptyRet
                        MOVFF   ER_DataCounterL,WREG
			MOVF	WREG,w
ER_CheckStatusEmptyRet:
                        RETURN
#endif

#if 0
;--------------------------------------------------------------------
; out: zero flag is set if queue is full
ER_CheckStatusFull:
			MOVFF	ER_DataCounterG,temp
                        MOVLW   (_ER_BufferLength>>D'16')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_CheckStatusFullRetNZ
			MOVFF	ER_DataCounterH,temp
                        MOVLW   (_ER_BufferLength>>D'8')&0xFF
                        SUBWF   temp,w
                        BNZ     ER_CheckStatusFullRetNZ
			MOVFF	ER_DataCounterL,temp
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
; in: W: data
; out: zero flag is set if error (queue overflow)
ER_iPutByteToRX1_Queue:
; keep WREG
                        MOVFF   WREG,ER_Serial1_KeepWREG
; check integrity
                        RCALL   ER_ChkRX1_DataPointersIntegrity
; check if RX queue is full (Counter>=Length)
			MOVFF	ER_Serial1_RX_DataCounterG,temp
                        MOVLW   (_ER_SERIAL1_RX_BufferLength>>D'16')&0xFF
                        SUBWF   temp,w
                        BNZ     PutByteToRX1_Queue01
			MOVFF	ER_Serial1_RX_DataCounterH,temp
                        MOVLW   (_ER_SERIAL1_RX_BufferLength>>D'8')&0xFF
                        SUBWF   temp,w
                        BNZ     PutByteToRX1_Queue01
			MOVFF	ER_Serial1_RX_DataCounterL,temp
                        MOVLW   _ER_SERIAL1_RX_BufferLength&0xFF
                        SUBWF   temp,w
                        BNZ     PutByteToRX1_Queue01
; counter == length, queue is full
                        BRA     PutByteToRX1_QueueFullErr
PutByteToRX1_Queue01:
                        BC      PutByteToRX1_QueueFullErr                ; queue is full
PutByteToRX1_Queue01s:
; we have free space in buffer
; calculate address of "last free" location
                        MOVFF   ER_Serial1_RX_DataPointerG,SRAM_AddressG
                        MOVFF   ER_Serial1_RX_DataPointerH,SRAM_AddressH
                        MOVFF   ER_Serial1_RX_DataPointerL,SRAM_AddressL
; SRAM_Address+=DataCounter
                        MOVFF   ER_Serial1_RX_DataCounterL,temp
			MOVFF	SRAM_AddressL,WREG
                        ADDWF   temp,w
			MOVFF	WREG,SRAM_AddressL

                        MOVFF   ER_Serial1_RX_DataCounterH,temp
			MOVFF	SRAM_AddressH,WREG
			ADDWFC	temp,w
			MOVFF	WREG,SRAM_AddressH

                        MOVFF   ER_Serial1_RX_DataCounterG,temp
			MOVFF	SRAM_AddressG,WREG
			ADDWFC	temp,w
			MOVFF	WREG,SRAM_AddressG
;
; check if location exceeds right border then count from the beginning
                        MOVFF   SRAM_AddressG,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferLength>>D'16')&0xFF
                        BNZ     PutByteToER_Queue01a
                        MOVFF   SRAM_AddressH,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferLength>>D'8')&0xFF
                        BNZ     PutByteToER_Queue01a
                        MOVFF   SRAM_AddressL,WREG
                        SUBLW   _ER_SERIAL1_RX_BufferLength&0xFF
PutByteToRX1_Queue01a:
                        BC      PutByteToRX1_Queue02     ; no correction needed
; select desired position from the beginning
#if 1
			MOVFF	SRAM_AddressL,temp
                        MOVLW   _ER_SERIAL1_RX_BufferLength&0xFF
                        SUBWF   temp,w
			MOVFF	WREG,SRAM_AddressL

			MOVFF	SRAM_AddressH,temp
                        MOVLW   (_ER_SERIAL1_RX_BufferLength>>D'8')&0xFF
                        SUBWFB  temp,w
			MOVFF	WREG,SRAM_AddressH

			MOVFF	SRAM_AddressG,temp
                        MOVLW   (_ER_SERIAL1_RX_BufferLength>>D'16')&0xFF
                        SUBWFB  temp,w
			MOVFF	WREG,SRAM_AddressG
#else
        ERROR   "Need corrections!"
#endif
PutByteToRX1_Queue02:
; place data to SRAM
                        MOVFF    ER_Serial1_KeepWREG,WREG
;        CALL    ShowParamsWr
;        MOVFF   ER_KeepWREG,WREG
                        CALL    SRAM_Write
; increment counter
			MOVFF	ER_Serial1_RX_DataCounterL,WREG
			INCF	WREG,w
			MOVFF	WREG,ER_Serial1_RX_DataCounterL
			BNZ	PutByteToRX1_Queue02a

			MOVFF	ER_Serial1_DataCounterH,WREG
			INCF	WREG,w
			MOVFF	WREG,ER_Serial1_RX_DataCounterH
			BNZ	PutByteToRX1_Queue02a

			MOVFF	ER_Serial1_RX_DataCounterG,WREG
			INCF	WREG,w
			MOVFF	WREG,ER_Serial1_RX_DataCounterG
PutByteToRX1_Queue02a:
#if 0
; range check - looks like it is not needed
#endif
                        BCF     STATUS,Z        ; ok
                        BRA     PutByteToRX1_QueueRestW
PutByteToRX1_QueueFullErr:
; Replace last character in buffer by '*' to indicate an overflow condition
#if 1
; calculate address of last character location
                        MOVFF   ER_Serial1_RX_DataPointerG,SRAM_AddressG
                        MOVFF   ER_Serial1_RX_DataPointerH,SRAM_AddressH
                        MOVFF   ER_Serial1_RX_DataPointerL,SRAM_AddressL

; SRAM_Address+=DataCounter
                        MOVFF   ER_Serial1_RX_DataCounterL,temp
			MOVFF	SRAM_AddressL,WREG
                        ADDWF   temp,w
			MOVFF	WREG,SRAM_AddressL

                        MOVFF   ER_Serial1_RX_DataCounterH,temp
			MOVFF	SRAM_AddressH,WREG
			ADDWFC	temp,w
			MOVFF	WREG,SRAM_AddressH

                        MOVFF   ER_Serial1_RX_DataCounterG,temp
			MOVFF	SRAM_AddressG,WREG
			ADDWFC	temp,w
			MOVFF	WREG,SRAM_AddressG

; SRAM_Address--
			MOVFF	SRAM_AddressL,WREG
			DECF	WREG,w
			MOVFF	WREG,SRAM_AddressL
			INCF	WREG,w
			BNZ	PB_RX1_L001

			MOVFF	SRAM_AddressH,WREG
			DECF	WREG,w
			MOVFF	WREG,SRAM_AddressH
			INCF	WREG,w
			BNZ	PB_RX1_L001

			MOVFF	SRAM_AddressG,WREG
			DECF	WREG,w
			MOVFF	WREG,SRAM_AddressG
PB_RX1_L001:
;
; check if location exceeds right border then count from the beginning
                        MOVFF   SRAM_AddressG,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferLength>>D'16')&0xFF
                        BNZ     PB_RX1_L001a
                        MOVFF   SRAM_AddressH,WREG
                        SUBLW   (_ER_SERIAL1_RX_BufferLength>>D'8')&0xFF
                        BNZ     PB_RX1_L001a
                        MOVFF   SRAM_AddressL,WREG
                        SUBLW   _ER_SERIAL1_RX_BufferLength&0xFF
PB_RX1_L001a:
                        BC      PB_RX1_L002     ; no correction needed
; select desired position from the beginning
#if 1
			MOVFF	SRAM_AddressL,temp
                        MOVLW   _ER_SERIAL1_RX_BufferLength&0xFF
                        SUBWF   temp,w
			MOVFF	WREG,SRAM_AddressL

			MOVFF	SRAM_AddressH,temp
                        MOVLW   (_ER_SERIAL1_RX_BufferLength>>D'8')&0xFF
                        SUBWFB  temp,w
			MOVFF	SRAM_AddressH,WREG

			MOVFF	SRAM_AddressG,temp
                        MOVLW   (_ER_SERIAL1_RX_BufferLength>>D'16')&0xFF
                        SUBWFB  temp,w
			MOVFF	SRAM_AddressG,WREG
#else
        ERROR   "Need corrections!"
#endif
PB_RX1_L002:
			MOVLW	'*'
                        CALL    SRAM_Write
	        CALL    ShowParamsRd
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
; out: Zero flag is set if error
ER_ChkRX1_DataPointersIntegrity:
; DataPointer should be within specified range

                        MOVFF   ER_DataPointerG,WREG
                        SUBLW   (_ER_BufferLength>>D'16')&0xFF
                        BNZ     ChkER_DataPointerValidity
                        MOVFF   ER_DataPointerH,WREG
                        SUBLW   (_ER_BufferLength>>D'8')&0xFF
                        BNZ     ChkER_DataPointerValidity
                        MOVFF   ER_DataPointerL,WREG
                        SUBLW   _ER_BufferLength&0xFF
ChkER_DataPointerValidity:
                        BNC     ChkER_DataPointerValidityErr
; verify DataCounter
                        MOVFF   ER_DataCounterG,WREG
                        SUBLW   (_ER_BufferLength>>D'16')&0xFF
                        BNZ     ChkER_DataCounterValidity
                        MOVFF   ER_DataCounterH,WREG
                        SUBLW   (_ER_BufferLength>>D'8')&0xFF
                        BNZ     ChkER_DataCounterValidity
                        MOVFF   ER_DataCounterL,WREG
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
; in: W: data
; out: zero flag is set if error (queue overflow)
ER_PutByte:
; keep WREG
                        MOVFF   WREG,ER_KeepWREG
; check integrity
                        RCALL   ChkER_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
			MOVFF	ER_DataCounterG,temp
                        MOVLW   (_ER_BufferLength>>D'16')&0xFF
                        SUBWF   temp,w
                        BNZ     PutByteToER_Queue01
			MOVFF	ER_DataCounterH,temp
                        MOVLW   (_ER_BufferLength>>D'8')&0xFF
                        SUBWF   temp,w
                        BNZ     PutByteToER_Queue01
			MOVFF	ER_DataCounterL,temp
                        MOVLW   _ER_BufferLength&0xFF
                        SUBWF   temp,w
                        BNZ     PutByteToER_Queue01
; counter == length, queue is full
                        BRA     PutByteToER_QueueFullErr
PutByteToER_Queue01:
                        BC      PutByteToER_QueueFullErr                ; queue is full
PutByteToER_Queue01s:
; we have free space in buffer
; calculate address of "last free" location
                        MOVFF   ER_DataPointerG,SRAM_AddressG
                        MOVFF   ER_DataPointerH,SRAM_AddressH
                        MOVFF   ER_DataPointerL,SRAM_AddressL
; SRAM_Address+=DataCounter
                        MOVFF   ER_DataCounterL,temp
			MOVFF	SRAM_AddressL,WREG
                        ADDWF   temp,w
			MOVFF	WREG,SRAM_AddressL

                        MOVFF   ER_DataCounterH,temp
			MOVFF	SRAM_AddressH,WREG
			ADDWFC	temp,w
			MOVFF	WREG,SRAM_AddressH

                        MOVFF   ER_DataCounterG,temp
			MOVFF	SRAM_AddressG,WREG
			ADDWFC	temp,w
			MOVFF	WREG,SRAM_AddressG
;
; check if location exceeds right border then count from the beginning
                        MOVFF   SRAM_AddressG,WREG
                        SUBLW   (_ER_BufferLength>>D'16')&0xFF
                        BNZ     PutByteToER_Queue01a
                        MOVFF   SRAM_AddressH,WREG
                        SUBLW   (_ER_BufferLength>>D'8')&0xFF
                        BNZ     PutByteToER_Queue01a
                        MOVFF   SRAM_AddressL,WREG
                        SUBLW   _ER_BufferLength&0xFF
PutByteToER_Queue01a:
                        BC      PutByteToER_Queue02     ; no correction needed
; select desired position from the beginning
#if 1
			MOVFF	SRAM_AddressL,temp
                        MOVLW   _ER_BufferLength&0xFF
                        SUBWF   temp,w
			MOVFF	WREG,SRAM_AddressL

			MOVFF	SRAM_AddressH,temp
                        MOVLW   (_ER_BufferLength>>D'8')&0xFF
                        SUBWFB  temp,w
			MOVFF	WREG,SRAM_AddressH

			MOVFF	SRAM_AddressG,temp
                        MOVLW   (_ER_BufferLength>>D'16')&0xFF
                        SUBWFB  temp,w
			MOVFF	WREG,SRAM_AddressG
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
			MOVFF	ER_DataCounterL,WREG
			INCF	WREG,w
			MOVFF	WREG,ER_DataCounterL
			BNZ	PutByteToER_Queue02a

			MOVFF	ER_DataCounterH,WREG
			INCF	WREG,w
			MOVFF	WREG,ER_DataCounterH
			BNZ	PutByteToER_Queue02a

			MOVFF	ER_DataCounterG,WREG
			INCF	WREG,w
			MOVFF	WREG,ER_DataCounterG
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
                        MOVFF   ER_DataPointerG,SRAM_AddressG
                        MOVFF   ER_DataPointerH,SRAM_AddressH
                        MOVFF   ER_DataPointerL,SRAM_AddressL

; SRAM_Address+=DataCounter
                        MOVFF   ER_DataCounterL,temp
			MOVFF	SRAM_AddressL,WREG
                        ADDWF   temp,w
			MOVFF	WREG,SRAM_AddressL

                        MOVFF   ER_DataCounterH,temp
			MOVFF	SRAM_AddressH,WREG
			ADDWFC	temp,w
			MOVFF	WREG,SRAM_AddressH

                        MOVFF   ER_DataCounterG,temp
			MOVFF	SRAM_AddressG,WREG
			ADDWFC	temp,w
			MOVFF	WREG,SRAM_AddressG

; SRAM_Address--
			MOVFF	SRAM_AddressL,WREG
			DECF	WREG,w
			MOVFF	WREG,SRAM_AddressL
			INCF	WREG,w
			BNZ	PB_L001

			MOVFF	SRAM_AddressH,WREG
			DECF	WREG,w
			MOVFF	WREG,SRAM_AddressH
			INCF	WREG,w
			BNZ	PB_L001

			MOVFF	SRAM_AddressG,WREG
			DECF	WREG,w
			MOVFF	WREG,SRAM_AddressG
PB_L001:
;
; check if location exceeds right border then count from the beginning
                        MOVFF   SRAM_AddressG,WREG
                        SUBLW   (_ER_BufferLength>>D'16')&0xFF
                        BNZ     PB_L001a
                        MOVFF   SRAM_AddressH,WREG
                        SUBLW   (_ER_BufferLength>>D'8')&0xFF
                        BNZ     PB_L001a
                        MOVFF   SRAM_AddressL,WREG
                        SUBLW   _ER_BufferLength&0xFF
PB_L001a:
                        BC      PB_L002     ; no correction needed
; select desired position from the beginning
#if 1
			MOVFF	SRAM_AddressL,temp
                        MOVLW   _ER_BufferLength&0xFF
                        SUBWF   temp,w
			MOVFF	WREG,SRAM_AddressL

			MOVFF	SRAM_AddressH,temp
                        MOVLW   (_ER_BufferLength>>D'8')&0xFF
                        SUBWFB  temp,w
			MOVFF	SRAM_AddressH,WREG

			MOVFF	SRAM_AddressG,temp
                        MOVLW   (_ER_BufferLength>>D'16')&0xFF
                        SUBWFB  temp,w
			MOVFF	SRAM_AddressG,WREG
#else
        ERROR   "Need corrections!"
#endif
PB_L002:
			MOVLW	'*'
                        CALL    SRAM_Write
	        CALL    ShowParamsRd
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
                        MOVFF   ER_DataPointerG,SRAM_AddressG
                        MOVFF   ER_DataPointerH,SRAM_AddressH
                        MOVFF   ER_DataPointerL,SRAM_AddressL

                        CALL    SRAM_Read       ; result: SRAM_Data
        CALL    ShowParamsRd
; increment SRAM address
			MOVFF	SRAM_AddressL,WREG
			INCF	WREG,w
			MOVFF	WREG,SRAM_AddressL
			BNZ	GetByteToER_Queue01b

			MOVFF	SRAM_AddressH,WREG
			INCF	WREG,w
			MOVFF	WREG,SRAM_AddressH
			BNZ	GetByteToER_Queue01b

			MOVFF	SRAM_AddressG,WREG
			INCF	WREG,w
			MOVFF	WREG,SRAM_AddressG
GetByteToER_Queue01b:

; check if location exceeds right border then count from the beginning
                        MOVFF    SRAM_AddressG,WREG
                        SUBLW   (_ER_BufferLength>>D'16')&0xFF
                        BNZ     GetByteToER_Queue01a
                        MOVFF   SRAM_AddressH,WREG
                        SUBLW   (_ER_BufferLength>>D'8')&0xFF
                        BNZ     GetByteToER_Queue01a
                        MOVFF   SRAM_AddressL,WREG
                        SUBLW   _ER_BufferLength&0xFF
GetByteToER_Queue01a:
                        BC      GetByteToER_Queue02     ; no correction needed
; select desired position from the beginning
#if 1
			MOVFF	SRAM_AddressL,temp
                        MOVLW   _ER_BufferLength&0xFF
                        SUBWF   temp,w
			MOVFF	WREG,SRAM_AddressL

			MOVFF	SRAM_AddressH,temp
                        MOVLW   (_ER_BufferLength>>D'8')&0xFF
                        SUBWFB  temp,w
			MOVFF	WREG,SRAM_AddressH

			MOVFF	SRAM_AddressG,temp
                        MOVLW   (_ER_BufferLength>>D'16')&0xFF
                        SUBWFB  temp,w
			MOVFF	WREG,SRAM_AddressG
#else
        ERROR   "Need corrections!"
#endif
GetByteToER_Queue02:
; update pointer
                        MOVFF   SRAM_AddressG,ER_DataPointerG
                        MOVFF   SRAM_AddressH,ER_DataPointerH
                        MOVFF   SRAM_AddressL,ER_DataPointerL
; decrement counter
			MOVFF	ER_DataCounterL,WREG
			DECF	WREG,w
			MOVFF	WREG,ER_DataCounterL
			INCF	WREG,w
			BNZ	GetByteToER_Queue02a

			MOVFF	ER_DataCounterH,WREG
			DECF	WREG,w
			MOVFF	WREG,ER_DataCounterH
			INCF	WREG,w
			BNZ	GetByteToER_Queue02a

			MOVFF	ER_DataCounterG,WREG
			DECF	WREG,w
			MOVFF	WREG,ER_DataCounterG
GetByteToER_Queue02a:
                        MOVFF   SRAM_Data,WREG
                        BCF     STATUS,Z
GetByteFromER_QueueRet:
                        RETURN

;--------------------------------------------------------------------
; out: Zero flag is set if error
ChkER_DataPointersIntegrity:
; DataPointer should be within specified range

                        MOVFF   ER_DataPointerG,WREG
                        SUBLW   (_ER_BufferLength>>D'16')&0xFF
                        BNZ     ChkER_DataPointerValidity
                        MOVFF   ER_DataPointerH,WREG
                        SUBLW   (_ER_BufferLength>>D'8')&0xFF
                        BNZ     ChkER_DataPointerValidity
                        MOVFF   ER_DataPointerL,WREG
                        SUBLW   _ER_BufferLength&0xFF
ChkER_DataPointerValidity:
                        BNC     ChkER_DataPointerValidityErr
; verify DataCounter
                        MOVFF   ER_DataCounterG,WREG
                        SUBLW   (_ER_BufferLength>>D'16')&0xFF
                        BNZ     ChkER_DataCounterValidity
                        MOVFF   ER_DataCounterH,WREG
                        SUBLW   (_ER_BufferLength>>D'8')&0xFF
                        BNZ     ChkER_DataCounterValidity
                        MOVFF   ER_DataCounterL,WREG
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
