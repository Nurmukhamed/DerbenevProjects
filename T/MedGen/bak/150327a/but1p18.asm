;--------------------------------------------------------------------
; Button checking routines
; Optimized for constant execution time
; Updated: 2009-0618 (modified for PIC18 family)
; Modified: 2012-0606 (for PIC18F46K22)

;--------------------------------------------------------------------

#define _NotEncoderButton	_PB_ENCODER_BTN
#define	_StartStopButton	0
#if _StartStopButton==_NotEncoderButton
#ERROR "Please modify bits"
#endif

; Constants:
_JitterSuppressCount    	SET     0x0008  ; prevent false detection
_LongPressCount         	SET     D'25000'
;_LongPressCount1 	       	SET     D'20000'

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
InitEncoderButton:
                        MOVLW   _Wait
                        MOVFF   WREG,EncoderButtonState
			CALL	EncoderButtonSetTimeout0
;ClearEncoderButtonCounter:
			MOVLW	0x00
                        MOVFF   WREG,EncoderButtonCounterH
                        MOVFF   WREG,EncoderButtonCounterL
                        RETURN

;--------------------------------------------------------------------
EncoderButtonSetTimeout0:
			MOVLW	HIGH	_LongPressCount
			MOVFF	WREG,EncoderButtonLongPressCountH
			MOVLW	LOW	_LongPressCount
			MOVFF	WREG,EncoderButtonLongPressCountL
                        RETURN

;--------------------------------------------------------------------
; Timing: 115
CheckEncoderButton:
                        LFSR    FSR1,EncoderButtonState
                        CALL    Preprocess
                        MOVLW   1<<_NotEncoderButton
                        MOVFF   WREG,ButtonMask

;			MOVF	EncoderButtonLongPressCountH,w
;			MOVWF	Button_LongPressCountH
;			MOVF	EncoderButtonLongPressCountL,w
;			MOVWF	Button_LongPressCountL

                        CALL    CheckButton

                        LFSR    FSR1,EncoderButtonState
                        GOTO    Postprocess

;--------------------------------------------------------------------
; Timing: 6
ClearEncoderButtonCounter:
			MOVLW	0x00
                        MOVFF   WREG,EncoderButtonCounterH
                        MOVFF   WREG,EncoderButtonCounterL
                        RETURN
;--------------------------------------------------------------------
; Timing: 8
InitStartStopButton:
                        MOVLW   _Wait
                        MOVFF   WREG,StartStopButtonState
			MOVLW	0x00
                        MOVFF   WREG,StartStopButtonCounterH
                        MOVFF   WREG,StartStopButtonCounterL
			CALL	StartStopButtonSetTimeout0
                        RETURN

;--------------------------------------------------------------------
StartStopButtonSetTimeout0:
			MOVLW	HIGH	_LongPressCount
			MOVFF	WREG,StartStopButtonLongPressCountH
			MOVLW	LOW	_LongPressCount
			MOVFF	WREG,StartStopButtonLongPressCountL
                        RETURN

;--------------------------------------------------------------------
; Timing: 115
CheckStartStopButton:
                        LFSR    FSR1,StartStopButtonState
                        CALL    Preprocess
                        MOVLW   1<<_StartStopButton
                        MOVFF   WREG,ButtonMask

;			MOVF	StartStopButtonLongPressCountH,w
;			MOVWF	Button_LongPressCountH
;			MOVF	StartStopButtonLongPressCountL,w
;			MOVWF	Button_LongPressCountL

                        CALL    CheckButton

                        LFSR    FSR1,StartStopButtonState
                        GOTO    Postprocess

;--------------------------------------------------------------------
; Timing: 6
ClearStartStopButtonCounter:
			MOVLW	0x00
                        MOVFF   WREG,StartStopButtonCounterH
                        MOVFF   WREG,StartStopButtonCounterL
                        RETURN

;--------------------------------------------------------------------
; copy RAM locations of the specified button to work area
; Timing: x
Preprocess:
                        NOP
                        MOVFF   POSTINC1,WREG
                        MOVWF   ButtonState
                        NOP
                        MOVFF   POSTINC1,WREG
                        MOVWF   ButtonCounterH
                        NOP
                        MOVFF   INDF1,WREG
                        MOVWF   ButtonCounterL
                        RETURN

;--------------------------------------------------------------------
; copy work area to RAM locations of the specified button
; Timing: x
Postprocess:
                        NOP
                        MOVFF   ButtonState,POSTINC1
                        NOP
                        MOVFF   ButtonCounterH,POSTINC1
                        NOP
                        MOVFF   ButtonCounterL,INDF1
                        RETURN

;--------------------------------------------------------------------
CheckButton:
                        CALL    GetState
                        MOVWF   temp
                        MOVLW   _NumberOfButtonProcessStates
                        SUBWF   temp,w                  ; W:=ButtonState-nn
                        BC      ButtonProcBranchError            ; C=0 if (-)
                        MOVF    temp,w
                        MOVWF   Offset
#if 1
                                MOVFF   Offset,ButtonProcessOffsetL
				MOVLW	0x00
                                MOVFF   WREG,ButtonProcessOffsetH
#if _NEXT_CMD==4
; multiply by 4
				MOVFF	ButtonProcessOffsetL,WREG
				ADDWF	WREG,W
				MOVFF	WREG,ButtonProcessOffsetL
				MOVFF	ButtonProcessOffsetH,WREG
				ADDWFC	WREG,W
				MOVFF	WREG,ButtonProcessOffsetH

				MOVFF	ButtonProcessOffsetL,WREG
				ADDWF	WREG,W
				MOVFF	WREG,ButtonProcessOffsetL
				MOVFF	ButtonProcessOffsetH,WREG
				ADDWFC	WREG,W
				MOVFF	WREG,ButtonProcessOffsetH
#else
                ERROR
#endif
				MOVFF	ButtonProcessOffsetL,WREG
				ADDLW	LOW ButtonProcBranchTable
				MOVFF	WREG,ButtonProcessOffsetL

				MOVFF	ButtonProcessOffsetH,WREG
				BANKSEL	STATUS
				BTFSC	STATUS,C
				INCF	WREG,W
				BANKSEL	0x00
				ADDLW	HIGH ButtonProcBranchTable
				MOVFF	WREG,ButtonProcessOffsetH

                                MOVFF   ButtonProcessOffsetH,PCLATH
                                MOVFF   ButtonProcessOffsetL,WREG
				BANKSEL	PCL
				MOVWF	PCL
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
			BANKSEL	0x00
                        MOVLW   _ButtonProcBranchError   ; error code
                        GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
; Timing: x
GetState:
                        MOVFF   ButtonState,WREG
                        ANDLW   0x0F
                        RETURN
;--------------------------------------------------------------------
; Timing: x
SetState:
			ANDLW	B'00001111'
			MOVWF	temp
			MOVFF	ButtonState,WREG
			ANDLW	B'11110000'
			IORWF	temp,w
			MOVFF	WREG,ButtonState
                        RETURN
;--------------------------------------------------------------------
; Timing: x
WaitState:
			BANKSEL	0x00
                        CALL    DelayN21
; initialize status flags
			MOVFF	ButtonFlags,WREG
; clear flags
			ANDLW	((1<<_ButtonPressed)|(1<<_ButtonCurrentlyPressed)|(1<<_ButtonReleased)|(1<<_ButtonTimeout))^0xFF
			MOVFF	WREG,ButtonFlags

                        CALL    HW_ButtonCheck                  ; 8
                        ANDWF   ButtonMask,w
                        BZ      WaitRet01               ; not pressed
; pressed
                        CALL    ClearButtonCount                ; 6
                        MOVLW   _JitterSuppress_P
                        CALL    SetState                        ; 10
                        BRA     WaitRet
WaitRet01:
                        CALL    DelayN17
WaitRet:
                        RETURN

;--------------------------------------------------------------------
; Timing: x
JitterSuppress_P:
                        NOP
                        CALL    HW_ButtonCheck                  ; 8
                        ANDWF   ButtonMask,w
                        BZ      JitterSuppress_P01              ; not pressed
; pressed
                        CALL    IncButtonCount                  ; 7
                        CALL    JitterSuppressCheck             ; 14
                        BNZ     JitterSuppress_P_Ret01          ; Count did not reach its limit
; 
                        CALL    ClearButtonCount                ; 6
; change state
                        MOVLW   _Pressed
                        CALL    SetState                        ; 10
                        BRA     JitterSuppress_P_Ret

JitterSuppress_P01:
                        BTFSS   ButtonFlags,_ButtonReleased
                        BRA     JitterSuppress_P01a
; return to 'Released' state
                        NOP
                        MOVLW   _Released
                        CALL    SetState                        ; 10
                        CALL    DelayN26
                        BRA     JitterSuppress_P_Ret
JitterSuppress_P01a:
; return to wait state
                        MOVLW   _Wait
                        CALL    SetState                        ; 10
                        CALL    DelayN26
                        BRA     JitterSuppress_P_Ret
JitterSuppress_P_Ret01:
                        CALL    DelayN17
                        BRA     JitterSuppress_P_Ret            ; *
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
                        BNZ     Jitter_notz
; Compare lower bytes
                        SUBWF   ButtonCounterL,w                ;
Jitter_notz:
                        BNC     Jitter_Exit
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
                        BNZ     Check_notz
; Compare lower bytes
                SUBWF   ButtonCounterL,w        ;
Check_notz:
                        BNC     Check_Exit
; If ButtonCount>_LongPressCount then we're here
                        NOP
			BANKSEL	STATUS
                        BSF     STATUS,Z
			BANKSEL	0x00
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
; Timing: x
HW_ButtonCheck:
; out: corresponding bit is set if button pressed
			BANKSEL	PORTB
			MOVF	PORTB,w
			BANKSEL	0x00
			ANDLW	(1<<_PB_ENCODER_BTN)
                        XORLW   0xFF

		BCF	WREG,_StartStopButton
		BTFSS	PORTC,_PC_StartStopButton
		BSF	WREG,_StartStopButton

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
