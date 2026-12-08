; FantAsia Air conditioner Remote controller IR generator

#if CLOCK !=D'4000000'
	ERROR	"Unsupported clock"
#endif

#define _IR_GEN_PORT		PORTB
#define _IR_GEN_RAM_PORT	RAMportB
#define _IR_GEN_BIT		_IR_Gen

;--------------------------------------------------------------------
; Send START pulse and 6 bytes of data
; in: CodeBuffer+0x00,..CodeBuffer+0x05

SendIR_DataPack:
; Send starting pulse
			MOVLW	D'237'
			CALL	IR_PulseGen

			MOVLW	D'251'
			CALL	IR_PauseGen
			MOVLW	D'25'
			CALL	IR_PauseGen
; send data bits
			MOVF	CodeBuffer+0x00,w
			CALL	IR_SendByte
			MOVF	CodeBuffer+0x01,w
			CALL	IR_SendByte
			MOVF	CodeBuffer+0x02,w
			CALL	IR_SendByte
			MOVF	CodeBuffer+0x03,w
			CALL	IR_SendByte
			MOVF	CodeBuffer+0x04,w
			CALL	IR_SendByte
			MOVF	CodeBuffer+0x05,w
			CALL	IR_SendByte
			RETURN

;--------------------------------------------------------------------
; in: W: data
IR_SendByte:
; keep
			MOVWF	IR_ByteToSend

; 7
			CALL	SendDataBit
			CALL	SendSpaceBit
			BTFSC	IR_ByteToSend,7
			CALL	SendSpaceBit2x
; 6
			CALL	SendDataBit
			CALL	SendSpaceBit
			BTFSC	IR_ByteToSend,6
			CALL	SendSpaceBit2x
; 5
			CALL	SendDataBit
			CALL	SendSpaceBit
			BTFSC	IR_ByteToSend,5
			CALL	SendSpaceBit2x
; 4
			CALL	SendDataBit
			CALL	SendSpaceBit
			BTFSC	IR_ByteToSend,4
			CALL	SendSpaceBit2x
; 3
			CALL	SendDataBit
			CALL	SendSpaceBit
			BTFSC	IR_ByteToSend,3
			CALL	SendSpaceBit2x
; 2
			CALL	SendDataBit
			CALL	SendSpaceBit
			BTFSC	IR_ByteToSend,2
			CALL	SendSpaceBit2x
; 1
			CALL	SendDataBit
			CALL	SendSpaceBit
			BTFSC	IR_ByteToSend,1
			CALL	SendSpaceBit2x
; 0
			CALL	SendDataBit
			CALL	SendSpaceBit
			BTFSC	IR_ByteToSend,0
			CALL	SendSpaceBit2x

			RETURN

;--------------------------------------------------------------------
SendDataBit:
			MOVLW	D'37'
			GOTO	IR_PulseGen
;--------------------------------------------------------------------
SendSpaceBit:
			MOVLW	D'37'
			GOTO	IR_PauseGen
;--------------------------------------------------------------------
SendSpaceBit2x:
			MOVLW	D'74'
			GOTO	IR_PauseGen

;--------------------------------------------------------------------
; 38 kHz frequency (T=26mks: 13mks ON, 13mks OFF)
; in: W=number of periods
IR_PulseGen:
			MOVWF	FreqCounter
IR_PulseGen01:
; Generate pulse
			BSF	_IR_GEN_RAM_PORT,_IR_GEN_BIT
			MOVF	_IR_GEN_RAM_PORT,w
			MOVWF	_IR_GEN_PORT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			BCF	_IR_GEN_RAM_PORT,_IR_GEN_BIT
			MOVF	_IR_GEN_RAM_PORT,w
			MOVWF	_IR_GEN_PORT
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	FreqCounter,f
			GOTO	IR_PulseGen01
			RETURN

;--------------------------------------------------------------------
; 38 kHz frequency (T=26mks: 13mks ON, 13mks OFF)
; in: W=number of periods (for waiting)
IR_PauseGen:
			MOVWF	FreqCounter
IR_PauseGen01:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	FreqCounter,f
			GOTO	IR_PauseGen01
			RETURN


