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

			CLRF	EncoderStateL
			CLRF	EncoderStateR

                        RETURN

;--------------------------------------------------------------------
CheckEncoder:
			CALL	HW_EncoderCheck
#if 0
; check if state changed
			MOVF	EncoderCurrentState,w
			SUBWF	EncoderPrevState,w
			BZ	CheckEncoderFin
#endif
			CALL	EncoderCheckL
			CALL	EncoderCheckR
; $$$
			MOVF	EncoderCurrentState,w
			MOVWF	EncoderPrevState
CheckEncoderFin:
			RETURN

;--------------------------------------------------------------------
; Check Encoder clockwise rotation
; out: EncoderRotationFlags,_MovedR
EncoderCheckR:
; State "0"
EncoderCheckR00:
			MOVLW	0x00
			SUBWF	EncoderStateL,w
			BNZ	EncoderCheckR01

			MOVF	EncoderCurrentState,w
			ANDLW	(1<<_ENCODER_A)|(1<<_ENCODER_B)
			SUBLW	0x00
			BNZ	EncoderCheckR01

			MOVLW	0x01
			MOVWF	EncoderStateR
			BRA	EncoderCheckR_Ret
; State "1"
EncoderCheckR01:
			MOVLW	0x01
			SUBWF	EncoderStateR,w
			BNZ	EncoderCheckR02

			MOVF	EncoderCurrentState,w
			ANDLW	(1<<_ENCODER_A)|(1<<_ENCODER_B)
			SUBLW	(1<<_ENCODER_A)
			BNZ	EncoderCheckR02a

;	BSF	EncoderRotationFlags,_MovedL

			MOVLW	0x02
			MOVWF	EncoderStateR
			BRA	EncoderCheckR_Ret
EncoderCheckR02a:
			MOVF	EncoderCurrentState,w
			ANDLW	(1<<_ENCODER_A)|(1<<_ENCODER_B)
			SUBLW	(1<<_ENCODER_A)|(1<<_ENCODER_B)
			BNZ	EncoderCheckR_Ret
			MOVLW	0x00
			MOVWF	EncoderStateR
			BRA	EncoderCheckR_Ret
; State "2"
EncoderCheckR02:
			MOVLW	0x02
			SUBWF	EncoderStateR,w
			BNZ	EncoderCheckR03

			MOVF	EncoderCurrentState,w
			ANDLW	(1<<_ENCODER_A)|(1<<_ENCODER_B)
			SUBLW	(1<<_ENCODER_A)|(1<<_ENCODER_B)
			BNZ	EncoderCheckR03a
; activate status
			BSF	EncoderRotationFlags,_MovedR

			MOVLW	0x00
			MOVWF	EncoderStateR
			BRA	EncoderCheckR_Ret
EncoderCheckR03a:
			MOVF	EncoderCurrentState,w
			ANDLW	(1<<_ENCODER_A)|(1<<_ENCODER_B)
			SUBLW	0x00
			BNZ	EncoderCheckR_Ret
			MOVLW	0x01
			MOVWF	EncoderStateR
			BRA	EncoderCheckR_Ret
EncoderCheckR03:
			MOVLW	0x00
			MOVWF	EncoderStateR
			BRA	EncoderCheckR_Ret
EncoderCheckR04:
			MOVLW	0x00
			MOVWF	EncoderStateR
; 
			BRA	EncoderCheckR_Ret
EncoderCheckR_Ret:
			RETURN

;--------------------------------------------------------------------
; Check Encoder counterclockwise rotation
; out: EncoderRotationFlags,_MovedL
EncoderCheckL:
; State "0"
EncoderCheckL00:
			MOVLW	0x00
			SUBWF	EncoderStateL,w
			BNZ	EncoderCheckL01
; State "0"
			MOVF	EncoderCurrentState,w
			ANDLW	(1<<_ENCODER_A)|(1<<_ENCODER_B)
			SUBLW	(1<<_ENCODER_A)
			BNZ	EncoderCheckL01

			MOVLW	0x01
			MOVWF	EncoderStateL
			BRA	EncoderCheckL_Ret
; State "1"
EncoderCheckL01:
			MOVLW	0x01
			SUBWF	EncoderStateL,w
			BNZ	EncoderCheckL02

			MOVF	EncoderCurrentState,w
			ANDLW	(1<<_ENCODER_A)|(1<<_ENCODER_B)
			SUBLW	00
			BNZ	EncoderCheckL02a

;	BSF	EncoderRotationFlags,_MovedL

			MOVLW	0x02
			MOVWF	EncoderStateL
			BRA	EncoderCheckL_Ret
EncoderCheckL02a:
			MOVF	EncoderCurrentState,w
			ANDLW	(1<<_ENCODER_A)|(1<<_ENCODER_B)
			SUBLW	(1<<_ENCODER_A)|(1<<_ENCODER_B)
			BNZ	EncoderCheckL_Ret
			MOVLW	0x00
			MOVWF	EncoderStateL
			BRA	EncoderCheckL_Ret
; State "2"
EncoderCheckL02:
			MOVLW	0x02
			SUBWF	EncoderStateL,w
			BNZ	EncoderCheckL03

			MOVF	EncoderCurrentState,w
			ANDLW	(1<<_ENCODER_A)|(1<<_ENCODER_B)
			SUBLW	(1<<_ENCODER_A)|(1<<_ENCODER_B)
			BNZ	EncoderCheckL03a
; activate status
			BSF	EncoderRotationFlags,_MovedL

			MOVLW	0x00
			MOVWF	EncoderStateL
			BRA	EncoderCheckL_Ret
EncoderCheckL03a:
			MOVF	EncoderCurrentState,w
			ANDLW	(1<<_ENCODER_A)|(1<<_ENCODER_B)
			SUBLW	(1<<_ENCODER_A)
			BNZ	EncoderCheckL_Ret
			MOVLW	0x01
			MOVWF	EncoderStateL
			BRA	EncoderCheckL_Ret
EncoderCheckL03:
			MOVLW	0x00
			MOVWF	EncoderStateL
			BRA	EncoderCheckL_Ret
EncoderCheckL04:
			MOVLW	0x00
			MOVWF	EncoderStateL
; 
			BRA	EncoderCheckL_Ret
EncoderCheckL_Ret:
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
                                                                                 