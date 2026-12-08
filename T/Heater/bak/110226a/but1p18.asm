;--------------------------------------------------------------------
; Button checking routines
; Optimized for constant execution time
; Updated: 2009-0618 (modified for PIC18 family)

;--------------------------------------------------------------------

#define _NotStartButton		0x5
#define _NotPlusButton		0x4
#define _NotMinusButton		0x3
#define _NotTempButton		0x2
#define _NotUsedButton		0x1

; Constants:
_JitterSuppressCount    	SET     0x0008  ; prevent false detection
_LongPressCount         	SET     D'1500'
_LongPressCount1 	       	SET     D'20000'

;--------------------------------------------------------------------
#if 0
ButtonCheckSample:
                        CALL    InitButton0
                CALL    GreenLEDoff
                CALL    RedLEDoff
; wait for button 0 to be pressed
ButtonCheckLoop01:
                        CALL    CheckButton0
                        BTFSS   Button0Flags,_ButtonPressed
                        GOTO    ButtonCheckLoop01
                CALL    GreenLEDon
; wait for button 0 to be released
ButtonCheckLoop02:
                        CALL    CheckButton0
                        BTFSC   Button0Flags,_ButtonReleased
                        GOTO    ButtonCheckLoop03       
; light Red if long press
                        BTFSC   Button0Flags,_ButtonTimeout
                CALL    RedLEDon
                        GOTO    ButtonCheckLoop02
ButtonCheckLoop03:
; continue
#endif

;--------------------------------------------------------------------
; Timing: 8
InitStartButton:
                        MOVLW   _Wait
                        MOVWF   StartButtonState
                        CLRF    StartButtonCounterH
                        CLRF    StartButtonCounterL
			CALL	StartButtonSetTimeout0
                        RETURN

;--------------------------------------------------------------------
StartButtonSetTimeout0:
			MOVLW	HIGH	_LongPressCount
			MOVWF	StartButtonLongPressCountH
			MOVLW	LOW	_LongPressCount
			MOVWF	StartButtonLongPressCountL
                        RETURN

;--------------------------------------------------------------------
; Timing: 115
CheckStartButton:
                        LFSR    FSR1,StartButtonState
                        CALL    Preprocess
                        MOVLW   1<<_NotStartButton
                        MOVWF   ButtonMask

			MOVF	StartButtonLongPressCountH,w
			MOVWF	Button_LongPressCountH
			MOVF	StartButtonLongPressCountL,w
			MOVWF	Button_LongPressCountL

                        CALL    CheckButton

                        LFSR    FSR1,StartButtonState
                        GOTO    Postprocess

;--------------------------------------------------------------------
; Timing: 6
ClearStartButtonCounter:
                        CLRF    StartButtonCounterH
                        CLRF    StartButtonCounterL
                        RETURN

;--------------------------------------------------------------------
; Timing: 8
InitPlusButton:
                        MOVLW   _Wait
                        MOVWF   PlusButtonState
                        CLRF    PlusButtonCounterH
                        CLRF    PlusButtonCounterL
			CALL	PlusButtonSetTimeout0
                        RETURN

;--------------------------------------------------------------------
PlusButtonSetTimeout0:
			MOVLW	HIGH	_LongPressCount
			MOVWF	PlusButtonLongPressCountH
			MOVLW	LOW	_LongPressCount
			MOVWF	PlusButtonLongPressCountL
                        RETURN

;--------------------------------------------------------------------
; Timing: 115
CheckPlusButton:
                        LFSR    FSR1,PlusButtonState
                        CALL    Preprocess
                        MOVLW   1<<_NotPlusButton
                        MOVWF   ButtonMask

			MOVF	PlusButtonLongPressCountH,w
			MOVWF	Button_LongPressCountH
			MOVF	PlusButtonLongPressCountL,w
			MOVWF	Button_LongPressCountL

                        CALL    CheckButton

                        LFSR    FSR1,PlusButtonState
                        GOTO    Postprocess

;--------------------------------------------------------------------
; Timing: 6
ClearPlusButtonCounter:
                        CLRF    PlusButtonCounterH
                        CLRF    PlusButtonCounterL
                        RETURN

;--------------------------------------------------------------------
; Timing: 8
InitMinusButton:
                        MOVLW   _Wait
                        MOVWF   MinusButtonState
                        CLRF    MinusButtonCounterH
                        CLRF    MinusButtonCounterL
			CALL	MinusButtonSetTimeout0
                        RETURN

;--------------------------------------------------------------------
MinusButtonSetTimeout0:
			MOVLW	HIGH	_LongPressCount
			MOVWF	MinusButtonLongPressCountH
			MOVLW	LOW	_LongPressCount
			MOVWF	MinusButtonLongPressCountL
                        RETURN

;--------------------------------------------------------------------
; Timing: 115
CheckMinusButton:
                        LFSR    FSR1,MinusButtonState
                        CALL    Preprocess
                        MOVLW   1<<_NotMinusButton
                        MOVWF   ButtonMask

			MOVF	MinusButtonLongPressCountH,w
			MOVWF	Button_LongPressCountH
			MOVF	MinusButtonLongPressCountL,w
			MOVWF	Button_LongPressCountL

                        CALL    CheckButton

                        LFSR    FSR1,MinusButtonState
                        GOTO    Postprocess

;--------------------------------------------------------------------
; Timing: 6
ClearMinusButtonCounter:
                        CLRF    MinusButtonCounterH
                        CLRF    MinusButtonCounterL
                        RETURN

;--------------------------------------------------------------------
; Timing: 8
InitTempButton:
                        MOVLW   _Wait
                        MOVWF   TempButtonState
                        CLRF    TempButtonCounterH
                        CLRF    TempButtonCounterL
			CALL	TempButtonSetTimeout0
                        RETURN

;--------------------------------------------------------------------
TempButtonSetTimeout0:
			MOVLW	HIGH	_LongPressCount
			MOVWF	TempButtonLongPressCountH
			MOVLW	LOW	_LongPressCount
			MOVWF	TempButtonLongPressCountL
                        RETURN

;--------------------------------------------------------------------
; Timing: 115
CheckTempButton:
                        LFSR    FSR1,TempButtonState
                        CALL    Preprocess
                        MOVLW   1<<_NotTempButton
                        MOVWF   ButtonMask

			MOVF	TempButtonLongPressCountH,w
			MOVWF	Button_LongPressCountH
			MOVF	TempButtonLongPressCountL,w
			MOVWF	Button_LongPressCountL

                        CALL    CheckButton

                        LFSR    FSR1,TempButtonState
                        GOTO    Postprocess

;--------------------------------------------------------------------
; Timing: 6
ClearTempButtonCounter:
                        CLRF    TempButtonCounterH
                        CLRF    TempButtonCounterL
                        RETURN

;--------------------------------------------------------------------
; copy RAM locations of the specified button to work area
; Timing: 13
Preprocess:
                        NOP
                        MOVF    POSTINC1,w
                        MOVWF   ButtonState
                        NOP
                        MOVF    POSTINC1,w
                        MOVWF   ButtonCounterH
                        NOP
                        MOVF    INDF1,w
                        MOVWF   ButtonCounterL
                        RETURN

;--------------------------------------------------------------------
; copy work area to RAM locations of the specified button
; Timing: 13
Postprocess:
                        NOP
                        MOVF    ButtonState,w
                        MOVWF   POSTINC1
                        NOP
                        MOVF    ButtonCounterH,w
                        MOVWF   POSTINC1
                        NOP
                        MOVF    ButtonCounterL,w
                        MOVWF   INDF1
                        RETURN

;--------------------------------------------------------------------
CheckButton:
                        CALL    GetState
                        MOVWF   temp
                        MOVLW   _NumberOfButtonProcessStates
                        SUBWF   temp,w                  ; W:=ButtonState-nn
                        BTFSC   STATUS,C
                        GOTO    ButtonProcBranchError            ; C=0 if (-)
                        MOVF    temp,w
                        MOVWF   Offset
#if 0

                        MOVLW   LOW Branch_TableB               ;
                        ADDWF   Offset,f                ; Offset is [00..10h]
                        MOVLW   HIGH Branch_TableB
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    Offset,w                
                        MOVWF   PCL                     ; load computed offset in PCL
Branch_TableB:
_Wait                   EQU     0x00
                        GOTO    WaitState               ; 0
_JitterSuppress_P       EQU     0x01
                        GOTO    JitterSuppress_P        ; 1
_Pressed                EQU     0x02
                        GOTO    Pressed                 ; 2
_JitterSuppress_R       EQU     0x03
                        GOTO    JitterSuppress_R        ; 3
_Released               EQU     0x04
                        GOTO    Released                ; 4
BranchTableB_End        EQU     $
_NumberOfButtonProcessStates    EQU     BranchTableB_End-Branch_TableB
#endif

#if 1
                                MOVF    Offset,w
                                MOVWF   ProcessMainOffsetL
                                CLRF    ProcessMainOffsetH
#if _NEXT_CMD==4
; multiply by 4
                                BCF     STATUS,C
                                RLCF    ProcessMainOffsetL,f
                                RLCF    ProcessMainOffsetH,f
                                RLCF    ProcessMainOffsetL,f
                                RLCF    ProcessMainOffsetH,f
#else
                ERROR
#endif
                                MOVLW   LOW ButtonProcBranchTable            ;
                                ADDWF   ProcessMainOffsetL,f             ;
                                MOVLW   HIGH ButtonProcBranchTable
                                ADDWFC  ProcessMainOffsetH,w
                                MOVWF   PCLATH
                                MOVF    ProcessMainOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
ButtonProcBranchTable:
_Wait                           EQU     ($-ButtonProcBranchTable)/_NEXT_CMD  ; 00
                                GOTO    WaitState
_JitterSuppress_P               EQU     ($-ButtonProcBranchTable)/_NEXT_CMD  ; 00
                                GOTO    JitterSuppress_P
_Pressed                        EQU     ($-ButtonProcBranchTable)/_NEXT_CMD  ; 00
                                GOTO    Pressed
_JitterSuppress_R               EQU     ($-ButtonProcBranchTable)/_NEXT_CMD  ; 00
                                GOTO    JitterSuppress_R
_Released                       EQU     ($-ButtonProcBranchTable)/_NEXT_CMD  ; 00
                                GOTO    Released
ButtonProcBranchTableEnd        EQU     $
_NumberOfButtonProcessStates    EQU     (ButtonProcBranchTableEnd-ButtonProcBranchTable)/_NEXT_CMD
#endif
ButtonProcBranchError:               
; System error
                        MOVLW   _ButtonProcBranchError   ; error code
                        GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
; Timing: 6
GetState:
                        MOVF    ButtonState,w
                        ANDLW   0x0F
                        RETURN
;--------------------------------------------------------------------
; Timing: 10
SetState:
                        BCF     ButtonState,0
                        BCF     ButtonState,1
                        BCF     ButtonState,2
                        BCF     ButtonState,3
                        ANDLW   0x0F
                        IORWF   ButtonState,f
                        RETURN
;--------------------------------------------------------------------
; Timing: 37+21
WaitState:
                        CALL    DelayN21
; initialize status flags
                        BCF     ButtonFlags,_ButtonPressed
                        BCF     ButtonFlags,_ButtonCurrentlyPressed
                        BCF     ButtonFlags,_ButtonReleased
                        BCF     ButtonFlags,_ButtonTimeout

                        CALL    HW_ButtonCheck                  ; 8
                        ANDWF   ButtonMask,w
                        BTFSC   STATUS,Z
                        GOTO    WaitRet01               ; not pressed
; pressed
                        CALL    ClearButtonCount                ; 6
                        MOVLW   _JitterSuppress_P
                        CALL    SetState                        ; 10
                        GOTO    WaitRet
WaitRet01:
                        CALL    DelayN17
WaitRet:
                        RETURN

;--------------------------------------------------------------------
; Timing: 57+1
JitterSuppress_P:
                        NOP
                        CALL    HW_ButtonCheck                  ; 8
                        ANDWF   ButtonMask,w
                        BTFSC   STATUS,Z
                        GOTO    JitterSuppress_P01              ; not pressed
; pressed
                        CALL    IncButtonCount                  ; 7
                        CALL    JitterSuppressCheck             ; 14
                        BTFSS   STATUS,Z
                        GOTO    JitterSuppress_P_Ret01          ; Count did not reach its limit
; 
                        CALL    ClearButtonCount                ; 6
; change state
                        MOVLW   _Pressed
                        CALL    SetState                        ; 10
                        GOTO    JitterSuppress_P_Ret

JitterSuppress_P01:
                        BTFSS   ButtonFlags,_ButtonReleased
                        GOTO    JitterSuppress_P01a
; return to 'Released' state
                        NOP
                        MOVLW   _Released
                        CALL    SetState                        ; 10
                        CALL    DelayN26
                        GOTO    JitterSuppress_P_Ret
JitterSuppress_P01a:
; return to wait state
                        MOVLW   _Wait
                        CALL    SetState                        ; 10
                        CALL    DelayN26
                        GOTO    JitterSuppress_P_Ret
JitterSuppress_P_Ret01:
                        CALL    DelayN17
                        GOTO    JitterSuppress_P_Ret            ; *
JitterSuppress_P_Ret:
                        RETURN

;--------------------------------------------------------------------
; Check if ButtonCount>_JitterSuppressCount
; out: zero flag is set if true
; Timing: 14
JitterSuppressCheck:
; Compare higher bytes
                        MOVLW   HIGH _JitterSuppressCount       ;
                        SUBWF   ButtonCounterH,w                ;
                MOVLW   LOW _JitterSuppressCount        ;
                        BTFSS   STATUS,Z
                        GOTO    Jitter_notz
; Compare lower bytes
                        SUBWF   ButtonCounterL,w                ;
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
; Check if ButtonCount>_LongPressCount
; out: zero flag is set if true
; Timing: 14
LongPressCheck:
; Compare higher bytes
                        MOVLW   HIGH _LongPressCount    ;
                        SUBWF   ButtonCounterH,w        ;
                MOVLW   LOW _LongPressCount     ;
                        BTFSS   STATUS,Z
                        GOTO    Check_notz
; Compare lower bytes
                SUBWF   ButtonCounterL,w        ;
Check_notz:
                        BTFSS   STATUS,C                ;
                        GOTO    Check_Exit
; If ButtonCount>_LongPressCount then we're here
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00
Check_Exit:
                        BCF     STATUS,Z
                        RETLW   0x01

;--------------------------------------------------------------------
; Timing: 52+6
Pressed:
                        CALL    DelayN06
; update status flags
                        BSF     ButtonFlags,_ButtonPressed
                        BSF     ButtonFlags,_ButtonCurrentlyPressed
                        BCF     ButtonFlags,_ButtonReleased

                        CALL    HW_ButtonCheck          ; 8
                        ANDWF   ButtonMask,w
                        BTFSC   STATUS,Z
                        GOTO    Pressed01               ; not pressed
; pressed
                        CALL    IncButtonCount          ; 7
                        CALL    LongPressCheck          ; 14
                        BTFSS   STATUS,Z
                        GOTO    PressedRet01            ; Count did not reach its limit

                        BSF     ButtonFlags,_ButtonTimeout
                        CALL    ClearButtonCount                ; 6
                        GOTO    PressedRet02    ;*
Pressed01:
; change state
                        MOVLW   _JitterSuppress_R
                        CALL    SetState                        ; 10
                        CALL    ClearButtonCount                ; 6
                        GOTO    PressedRet03
PressedRet01:
                        CALL    DelayN08
                        GOTO    PressedRet
PressedRet02:
                        GOTO    PressedRet      ;*
PressedRet03:
                        CALL    DelayN14
                        GOTO    PressedRet      ;
PressedRet:
                        RETURN

;--------------------------------------------------------------------
; Timing: 58+0
JitterSuppress_R:
                        CALL    HW_ButtonCheck                  ; 8
                        ANDWF   ButtonMask,w
                        BTFSC   STATUS,Z
                        GOTO    JitterSuppress_R01              ; not pressed
; pressed
; change state
                        MOVLW   _Pressed
                        CALL    SetState                        ; 10
                        CALL    ClearButtonCount                ; 6
                        GOTO    JitterSuppress_R_Ret01
JitterSuppress_R01:
                        CALL    IncButtonCount                  ; 7
                        CALL    JitterSuppressCheck             ; 14
                        BTFSS   STATUS,Z
                        GOTO    JitterSuppress_R_Ret02          ; Count did not reach its limit
; change state
                        MOVLW   _Released
                        CALL    SetState                        ; 10
                        CALL    ClearButtonCount                ; 6
                        GOTO    JitterSuppress_R_Ret
JitterSuppress_R_Ret02:
                        CALL    DelayN16b
                        GOTO    JitterSuppress_R_Ret
JitterSuppress_R_Ret01:
                        CALL    DelayN22
                        GOTO    JitterSuppress_R_Ret
JitterSuppress_R_Ret:
                        RETURN

;--------------------------------------------------------------------
; Timing: 37+21
Released:
                        CALL    DelayN21
; update status flags
                        BCF     ButtonFlags,_ButtonCurrentlyPressed
                        BSF     ButtonFlags,_ButtonReleased
                        BCF     ButtonFlags,_ButtonTimeout

                        CALL    HW_ButtonCheck                  ; 8
                        ANDWF   ButtonMask,w
                        BTFSC   STATUS,Z
                        GOTO    ReleasedRet01           ; not pressed
; pressed
; change state
                        MOVLW   _JitterSuppress_P
                        CALL    SetState                        ; 10
                        CALL    ClearButtonCount                ; 6
                        GOTO    ReleasedRet
ReleasedRet01:
                        CALL    DelayN16b
                        GOTO    ReleasedRet
ReleasedRet:
                        RETURN

;--------------------------------------------------------------------
; Timing: 6
ClearButtonCount:
                        CLRF    ButtonCounterL
                        CLRF    ButtonCounterH
                        RETURN

;--------------------------------------------------------------------
; Timing: 7
IncButtonCount:
                        INCFSZ  ButtonCounterL,f
                        GOTO    IncButtonCountRet
                        INCF    ButtonCounterH,f
IncButtonCountRet:
                        RETURN

;--------------------------------------------------------------------
; Timing: 8
HW_ButtonCheck:
; out: corresponding bit is set if button pressed
; read REG_DD7
			MOVF	PORTB,W
			
                        XORLW   0xFF
                        NOP     ;                       MOVWF   ButtonState
                        RETURN

;--------------------------------------------------------------------
DelayN53:                                       ; other use
                        GOTO    $+_NEXT_CMD_REL
DelayN51:                                       ; other use
                        NOP
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
DelayN46:                                       ; other use
                        NOP
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
DelayN39:
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
DelayN33:                                       ; other use
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        NOP
DelayN26:
                        NOP
                        GOTO    $+_NEXT_CMD_REL
                        NOP
DelayN22:
                        NOP
DelayN21:
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
DelayN17:
                        NOP
DelayN16b:
                        GOTO    $+_NEXT_CMD_REL
DelayN14:
                        GOTO    $+_NEXT_CMD_REL
;DelayN12:
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
DelayN08:
                        GOTO    $+_NEXT_CMD_REL
DelayN06:
                        NOP
DelayN05:                                       ; other use
                        NOP
                        RETURN
