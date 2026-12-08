;--------------------------------------------------------------------
; Button checking routines
; Optimized for constant execution time
; Updated: 2003-0621

;--------------------------------------------------------------------
#define BUTTON0_PORT     PORTA
#define _Button0        _BUTTON_IN
#define BUTTON1_PORT     PORTB
#define _Button1        _INT_BUTTON
;#define        _Button2        _SetupButton

; Constants:
_JitterSuppressCount    SET     0x0008  ; prevent false detection
_LongPressCount         SET     D'2000'

;--------------------------------------------------------------------
#if 0
; MEMORY USED
; begin - do not modify the following order
ButtonStage                     EQU     BASERAM+0x00    ;
ButtonFlags                     EQU     ButtonStage     ;
_ButtonPressed                  EQU     4
_ButtonCurrentlyPressed         EQU     5
_ButtonReleased                 EQU     6
_ButtonTimeout                  EQU     7
ButtonCounterH                  EQU     BASERAM+0x01    ;
ButtonCounterL                  EQU     BASERAM+0x02    ;

ButtonMask                      EQU     BASERAM+0x03

; define your button(s)
Button0_Stage                   EQU     BASERAM+0x04
Button0_Flags                   EQU     Button0_Stage
Button0_CounterH                EQU     BASERAM+0x05
Button0_CounterL                EQU     BASERAM+0x06

Button1_Stage                   EQU     BASERAM+0x04
Button1_Flags                   EQU     Button0_Stage
Button1_CounterH                EQU     BASERAM+0x05
Button1_CounterL                EQU     BASERAM+0x06

Button2_Stage                   EQU     BASERAM+0x04
Button2_Flags                   EQU     Button0_Stage
Button_CounterH                 EQU     BASERAM+0x05
Button0_CounterL                EQU     BASERAM+0x06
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
InitButton0:
                        MOVLW   _Wait
                        MOVWF   Button0_Stage
                        CLRF    Button0_CounterH
                        CLRF    Button0_CounterL
                        RETURN

;--------------------------------------------------------------------
; Timing: 115
CheckButton0:
                        MOVLW   Button0_Stage
                        CALL    Preprocess
                        MOVLW   1<<_Button0
                        MOVWF   ButtonMask

                        CALL    CheckButton

                        MOVLW   Button0_Stage
                        GOTO    Postprocess

;--------------------------------------------------------------------
; Timing: 6
ClearButton0_Counter:
                        CLRF    Button0_CounterH
                        CLRF    Button0_CounterL
                        RETURN


;--------------------------------------------------------------------
; copy RAM locations of the specified  button to work area
; Timing: 13
Preprocess:
                        MOVWF   FSR     ; got start address
                        MOVF    INDF,w
                        MOVWF   ButtonStage
                        INCF    FSR,f
                        MOVF    INDF,w
                        MOVWF   ButtonCounterH
                        INCF    FSR,f
                        MOVF    INDF,w
                        MOVWF   ButtonCounterL
                        RETURN

;--------------------------------------------------------------------
; copy work area to RAM locations of the specified button
; Timing: 13
Postprocess:
                        MOVWF   FSR     ; got destination address
                        MOVF    ButtonStage,w
                        MOVWF   INDF
                        INCF    FSR,f
                        MOVF    ButtonCounterH,w
                        MOVWF   INDF
                        INCF    FSR,f
                        MOVF    ButtonCounterL,w
                        MOVWF   INDF
                        RETURN

;--------------------------------------------------------------------
CheckButton:
; Button states:
_Wait                   EQU     0x00
_JitterSuppress_P       EQU     0x01
_Pressed                EQU     0x02
_JitterSuppress_R       EQU     0x03
_Released               EQU     0x04

                        CALL    GetStage
                        MOVWF   temp
                        MOVLW   _NumberOfStatesB
                        SUBWF   temp,w                  ; W:=ButtonState-nn
                        BTFSC   STATUS,C
                        GOTO    BranchErrorB            ; C=0 if (-)
                        MOVF    temp,w
                        MOVWF   Offset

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
_NumberOfStatesB        EQU     BranchTableB_End-Branch_TableB
BranchErrorB:
; System error
                        MOVLW   _BranchErrorB   ; error code
                        GOTO    CriticalError

;--------------------------------------------------------------------
; Timing: 6
GetStage:
                        MOVF    ButtonStage,w
                        ANDLW   0x0F
                        RETURN
;--------------------------------------------------------------------
; Timing: 10
SetStage:
                        BCF     ButtonStage,0
                        BCF     ButtonStage,1
                        BCF     ButtonStage,2
                        BCF     ButtonStage,3
                        ANDLW   0x0F
                        IORWF   ButtonStage,f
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
                        CALL    SetStage                        ; 10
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
                        CALL    SetStage                        ; 10
                        GOTO    JitterSuppress_P_Ret

JitterSuppress_P01:
                        BTFSS   ButtonFlags,_ButtonReleased
                        GOTO    JitterSuppress_P01a
; return to 'Released' state
                        NOP
                        MOVLW   _Released
                        CALL    SetStage                        ; 10
                        CALL    DelayN26
                        GOTO    JitterSuppress_P_Ret
JitterSuppress_P01a:
; return to wait state
                        MOVLW   _Wait
                        CALL    SetStage                        ; 10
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
                        CALL    SetStage                        ; 10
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
                        CALL    SetStage                        ; 10
                        CALL    ClearButtonCount                ; 6
                        GOTO    JitterSuppress_R_Ret01
JitterSuppress_R01:
                        CALL    IncButtonCount                  ; 7
                        CALL    JitterSuppressCheck             ; 14
                        BTFSS   STATUS,Z
                        GOTO    JitterSuppress_R_Ret02          ; Count did not reach its limit
; change state
                        MOVLW   _Released
                        CALL    SetStage                        ; 10
                        CALL    ClearButtonCount                ; 6
                        GOTO    JitterSuppress_R_Ret
JitterSuppress_R_Ret02:
                        CALL    DelayN16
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
                        CALL    SetStage                        ; 10
                        CALL    ClearButtonCount                ; 6
                        GOTO    ReleasedRet
ReleasedRet01:
                        CALL    DelayN16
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
; Timing: 8+?
HW_ButtonCheck:
; out: corresponding bit is set if button pressed
;                        MOVF    BUTTON0_PORT,w
;                        ANDLW   (1<<_BUTTON_IN)
;                        XORLW   (1<<_BUTTON_IN)
#if _BUTTON_IN==_INT_BUTTON
        ERROR "Not Supported"
#endif
        CLRF    temp
        BTFSC   BUTTON0_PORT,_BUTTON_IN
        BSF     temp,_BUTTON_IN
        BTFSS   BUTTON1_PORT,_INT_BUTTON
        BSF     temp,_BUTTON_IN ; the same response
        MOVF    temp,w
;                        NOP     ;                       MOVWF   ButtonState
                        RETURN

;--------------------------------------------------------------------
DelayN53:                                       ; other use
                        GOTO    $+1
DelayN51:                                       ; other use
                        NOP
                        GOTO    $+1
                        GOTO    $+1
DelayN46:                                       ; other use
                        NOP
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
DelayN39:
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
DelayN33:                                       ; other use
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        NOP
DelayN26:
                        NOP
                        GOTO    $+1
                        NOP
DelayN22:
                        NOP
DelayN21:
                        GOTO    $+1
                        GOTO    $+1
DelayN17:
                        NOP
DelayN16:
                        GOTO    $+1
DelayN14:
                        GOTO    $+1
;DelayN12:
                        GOTO    $+1
                        GOTO    $+1
DelayN08:
                        GOTO    $+1
DelayN06:
                        NOP
DelayN05:                                       ; other use
                        NOP
                        RETURN
