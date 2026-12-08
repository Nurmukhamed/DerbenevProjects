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
; rotation detected, find direction
; if newA=notOldB, then +, else -
			RRCF	EncoderPrevState,w
			XORWF	EncoderCurrentState,w
			BTFSC	WREG,0
			BRA	CheckEncoderR
;CheckEncoderL:
                        BSF   	EncoderRotationFlags,_MovedL
			BRA	CheckEncoderFin1			
CheckEncoderR:
                        BSF   	EncoderRotationFlags,_MovedR
			BRA	CheckEncoderFin1			
CheckEncoderFin1:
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


;--------------------------------------------------------------------
; Timing: 
CheckEncoderSignalA_Init:

                        LFSR    FSR1,EncoderSignalStateA
                        CALL    EncoderPreprocess
                        MOVLW   1<<_ENCODER_A
                        MOVWF   EncoderMask

			MOVLW	_LowLevel
			CALL	SetEncoderSignalState

                        CALL    CheckEncoderSignal

                        LFSR    FSR1,EncoderSignalStateA
                        CALL    EncoderPostprocess
			RETURN

;--------------------------------------------------------------------
; Timing: 115
CheckEncoderSignalA:
                        LFSR    FSR1,EncoderSignalStateA
                        CALL    EncoderPreprocess
                        MOVLW   1<<_NotEncoderSignalA
                        MOVWF   EncoderMask

                        CALL    CheckEncoderSignal

                        LFSR    FSR1,EncoderSignalStateA
                        GOTO    EncoderPostprocess
v
;--------------------------------------------------------------------
; copy RAM locations of the specified button to work area
; Timing:
EncoderPreprocess:
                        MOVF    POSTINC1,w
                        MOVWF   EncoderSignalState
                        RETURN

;--------------------------------------------------------------------
; copy work area to RAM locations of the specified button
; Timing:
EncoderPostprocess:
                        MOVF    EncoderSignalState,w
                        MOVWF   POSTINC1
                        RETURN

;--------------------------------------------------------------------
CheckEncoderSignal:
                        CALL    GetEncoderSignalState
                        MOVWF   temp
                        MOVLW   _NumberOfEncoderProcessStates
                        SUBWF   temp,w                  ; W:=ButtonState-nn
                        BTFSC   STATUS,C
                        GOTO    EncoderProcBranchError            ; C=0 if (-)
                        MOVF    temp,w
                        MOVWF   Offset
#if 1

                        MOVLW   LOW Branch_TableEnc               ;
                        ADDWF   Offset,f                ; Offset is [00..10h]
                        MOVLW   HIGH Branch_TableEnc
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    Offset,w                
                        MOVWF   PCL                     ; load computed offset in PCL
BranchTableEnc:
_LowLevel			EQU     ($-BranchTableEnc)/_NEXT_CMD  ; 00
                        	GOTO    LowLevelState               	; 
_JitterSuppressLowToHigh       	EQU     ($-BranchTableEnc)/_NEXT_CMD  ; 00
                        	GOTO    JitterSuppressLowToHigh		; 
_HighLevel	               	EQU     ($-BranchTableEnc)/_NEXT_CMD  ; 00
                        	GOTO    HighLevel			; 
_JitterSuppressHighToLow        EQU     ($-BranchTableEnc)/_NEXT_CMD  ; 00
                        	GOTO    JitterSuppressHighToLow        ;
BranchTableB_End        	EQU     $
_NumberOfEncoderProcessStates   EQU    BranchTableEEnd-BranchTableEnc
#endif

;--------------------------------------------------------------------
; Timing: 6
GetEncoderSignalState:
                        MOVF    EncoderSignalState,w
                        ANDLW   0x0F
                        RETURN
;--------------------------------------------------------------------
; Timing: 10
SetEncoderSignalState:
                        BCF     EncoderSignalState,0
                        BCF     EncoderSignalState,1
                        BCF     EncoderSignalState,2
                        BCF     EncoderSignalState,3
                        ANDLW   0x0F
                        IORWF   EncoderSignalState,f
                        RETURN
;--------------------------------------------------------------------
; Timing: 
LowLevelState:
                        BSF     EncoderSignalFlags,_LowLevel

                        CALL    HW_EncoderCheck                  ; 
                        ANDWF   EncoderMask,w
                        BTFSC   STATUS,Z
                        BRA     LowLevelState01               
; High level detected
                        CALL    ClearButtonCount                ; 6
                        MOVLW   _JitterSuppressLowToHigh
                        CALL    SetState                        ; 10
                        GOTO    LowLevelStateRet
LowLevelState01:
LowLevelStateRet:
                        RETURN

;--------------------------------------------------------------------
; Timing: 
JitterSuppressLowToHigh:
                        CALL    HW_EncoderCheck                  ; 
                        ANDWF   EncoderMask,w
                        BTFSC   STATUS,Z
                        GOTO    JitterSuppressLHP01             ; Low level
; High Level
                        CALL    IncEncoderCount                  ; 7
                        CALL    EncoderJitterSuppressCheck             ; 14
                        BTFSS   STATUS,Z
                        GOTO    JitterSuppressLH_Ret01          ; Count did not reach its limit
; 
                        CALL    ClearButtonCount                ; 6
; change state
                        MOVLW   _HighLevel
                        CALL    SetState                        ; 10
                        GOTO    JitterSuppressLH_Ret

JitterSuppressLH01:
                        MOVLW   _LowLevel
                        CALL    SetEncoderState                   
                        RETURN

;--------------------------------------------------------------------
; Timing: 
HighLevelState:
                        BCF     EncoderSignalFlags,_LowLevel

                        CALL    HW_EncoderCheck                  ; 
                        ANDWF   EncoderMask,w
                        BTFSS   STATUS,Z
                        BRA     LowLevelState01               
; Low level detected
                        CALL    ClearButtonCount                ; 6
                        MOVLW   _JitterSuppressHighToLow
                        CALL    SetState                        ; 10
                        GOTO    LowLevelStateRet
LowLevelState01:
LowLevelStateRet:
                        RETURN

;--------------------------------------------------------------------
; Timing: 
JitterSuppressHighToLow:
                        CALL    HW_EncoderCheck                  ; 
                        ANDWF   EncoderMask,w
                        BTFSC   STATUS,Z
                        GOTO    JitterSuppressHLP01             ; Low level
; High Level
                        CALL    IncEncoderCount                  ; 7
                        CALL    EncoderJitterSuppressCheck             ; 14
                        BTFSS   STATUS,Z
                        GOTO    JitterSuppressHL_Ret01          ; Count did not reach its limit
; 
                        CALL    ClearButtonCount                ; 6
; change state
                        MOVLW   _LowLevel
                        CALL    SetState                        ; 10
                        GOTO    JitterSuppressHL_Ret

JitterSuppressHL01:
                        MOVLW   _HighLevel
                        CALL    SetEncoderState                   
                        RETURN

;--------------------------------------------------------------------
; Check if EncoderCount>_JitterSuppressCount
; out: zero flag is set if true
; Timing: 14
EncoderJitterSuppressCheck:
; Compare higher bytes
                        MOVLW   HIGH _JitterSuppressCount       ;
                        SUBWF   EncoderCounterH,w                ;
                MOVLW   LOW _JitterSuppressCount        ;
                        BTFSS   STATUS,Z
                        GOTO    Jitter_notz
; Compare lower bytes
                        SUBWF   EncoderCounterL,w                ;
Jitter_notz:
                        BTFSS   STATUS,C                ;
                        GOTO    Jitter_Exit
; If ButtonCount>_JitterSuppressCount then we're here
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00
Jitter_Exit:
                        BCF     STATUS,Z
                        RETLW   0x01

;--------------------------------------------------------------------
; Timing: 6
ClearEncoderCount:
                        CLRF    EncoderCounterL
                        CLRF    EncoderCounterH
                        RETURN

;--------------------------------------------------------------------
; Timing: 7
IncEncoderCount:
                        INCFSZ  EncoderCounterL,f
                        GOTO    IncEncoderCountRet
                        INCF    EncoderCounterH,f
IncEncoderCountRet:
                        RETURN
