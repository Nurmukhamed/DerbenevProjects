;--------------------------------------------------------------------
; Rotary Encoder checking routines
; Updated: 2009-0618 (modified for PIC18 family)

;--------------------------------------------------------------------

#define _NotEncoderSignalA	_PB_ENCODER_A
#define _NotEncoderSignalB	_PB_ENCODER_B

; do not modify bit bumbers (because used rrcf instructions later)
_ENCODER_A		EQU	0x0
_ENCODER_B		EQU	0x1

;--------------------------------------------------------------------
#if 0
EncoderCheckSample:
                        CALL    InitEncoder
                CALL    GreenLEDoff
                CALL    RedLEDoff
EncoderCheckLoop01:
                        CALL    CheckEncoder
                        BTFSS   EncoderRotationFlags,_MovedR
                        GOTO    EncoderCheckLoop01
                CALL    GreenLEDon
EncoderCheckLoop02:
                        CALL    CheckEncoder
                        BTFSS   EncoderRotationFlags,_MovedL
                        GOTO    EncoderCheckLoop02
; continue
#endif

;--------------------------------------------------------------------
; Timing: 8
InitEncoder:
			CALL	HW_EncoderCheck
			MOVF	EncoderCurrentState,w
			MOVWF	EncoderPrevState
                        BCF   	EncoderRotationFlags,_MovedR
                        BCF   	EncoderRotationFlags,_MovedL
                        RETURN

;--------------------------------------------------------------------
CheckEncoder:
			CALL	HW_EncoderCheck
; check if state changed
			MOVF	EncoderCurrentState,w
			SUBWF	EncoderPrevState,w
			BZ	CheckEncoderFin
; $$$
			MOVF	EncoderCurrentState,w
			MOVWF	EncoderPrevState
CheckEncoderFin:
			RETURN

;--------------------------------------------------------------------
HW_EncoderCheck:
; read current state
			BCF	EncoderCurrentState,_ENCODER_A
			BTFSC	PORTB,_PB_ENCODER_A
			BSF	EncoderCurrentState,_ENCODER_A
			BCF	EncoderCurrentState,_ENCODER_B
			BTFSC	PORTB,_PB_ENCODER_B
			BSF	EncoderCurrentState,_ENCODER_B
; 
                        RETURN
