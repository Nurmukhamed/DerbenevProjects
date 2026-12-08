; Date: 2007-0812
;------- Project 'CLK_Tx2' -------
; Status: in progress
#define CLOCK   D'4000000'
#define PIC18F252      1

#if PIC18F252
#define _NEXT_CMD       4       ; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL   2       ; length of BRA instruction for PIC18
#else
;#define _NEXT_CMD      1       ; length of GOTO instruction for PIC16
#endif

#define DEBUG_NO_DS1820 0


                        TITLE   "PROJECT"
                        LIST P=18F252

#include <p18f252.inc>        ; processor specific variable definitions
                CONFIG  OSC=XT
                CONFIG  PWRT=ON
                CONFIG  WDT=ON
                CONFIG  LVP=OFF
                CONFIG  CP0=ON
                CONFIG  CP1=ON
                CONFIG  CP2=ON
                CONFIG  CP3=ON
                CONFIG  CPB=ON
                CONFIG  WRT0=OFF
                CONFIG  WRT1=OFF
                CONFIG  WRT2=OFF
                CONFIG  WRT3=OFF
                CONFIG  WRTB=OFF
                CONFIG  WRTC=OFF
                CONFIG  WRTD=OFF
                CONFIG  BORV=27         ; 42

;--------------------------------------------------------------------

                        ORG     0000h

                        GOTO    Start

#INCLUDE                "ram.asm"
#INCLUDE                "pins.asm"
#INCLUDE                "const.asm"

;--------------------------------------------------------------------
; High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

                        ORG     0x0008

                        GOTO    IntHandleHigh

;--------------------------------------------------------------------
; Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

                        ORG     0x0018
                        GOTO    IntHandleLow
;--------------------------------------------------------------------
Start:
                                CALL    PowerOnInit

				CALL	EE_Init

                                CALL    ClearScreen
                                CALL    UpdateScreen

                                CALL    PowerupDelay


				CALL	VerifyEE_Data

                                CALL    PCF_Init

                                CALL    SetMainInitState

                                GOTO    MainLoop

;--------------------------------------------------------------------
MainLoop:
                                CLRWDT
                                CALL    MainProcess
                                GOTO    MainLoop

;--------------------------------------------------------------------
MainProcess:
                        MOVF    MainProcessState,w

                                MOVLW   _NumberOfMainProcessStates
                                SUBWF   MainProcessState,w                     ; W:=State-nn
                                BTFSC   STATUS,C
                                GOTO    MainBranchError                ; C=0 if (-)
                                MOVF    MainProcessState,w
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
                                MOVLW   LOW MainBranchTable            ;
                                ADDWF   ProcessMainOffsetL,f             ;
                                MOVLW   HIGH MainBranchTable
                                ADDWFC  ProcessMainOffsetH,w
                                MOVWF   PCLATH
                                MOVF    ProcessMainOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
MainBranchTable:
_MainInitState                  EQU     ($-MainBranchTable)/_NEXT_CMD  ; 00
                                GOTO    MainInitState
_CheckTimeValidityState         EQU     ($-MainBranchTable)/_NEXT_CMD  ; 01
                                GOTO    CheckTimeValidityState
_WaitTimeCorrectionState        EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    WaitTimeCorrectionState
_MainShowTimeState              EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainShowTimeState
_MainShowMMSS_State             EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainShowMMSS_State
_HoursCorrectionState           EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    HoursCorrectionState
_MinutesCorrectionState         EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MinutesCorrectionState
_BrightnessCorrectionState      EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    BrightnessCorrectionState
_MeasureTemperatureA            EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MeasureTemperatureA
_MeasureTemperatureAw           EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MeasureTemperatureAw
_DisplayTemperatureA            EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    DisplayTemperatureA
_MeasureTemperatureB            EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MeasureTemperatureB
_MeasureTemperatureBw           EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MeasureTemperatureBw
_DisplayTemperatureB            EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    DisplayTemperatureB
MainBranchTable_End             EQU     $
_NumberOfMainProcessStates      EQU     (MainBranchTable_End-MainBranchTable)/_NEXT_CMD
MainBranchError:               
; System error
                                MOVLW   _MainBranchError       ; error code
                                GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
SetMainProcessState:
                                MOVWF   MainProcessState
                                RETURN
;--------------------------------------------------------------------
SetMainInitState:
                                CALL    InitFlashCounter

                                MOVLW   _MainInitState
                                CALL    SetMainProcessState
                                RETURN

;--------------------------------------------------------------------
MainInitState:
                                CALL    InitSelectButton
                                CALL    InitCorrectionButton
                                BSF     Flag,_FirstEntryC
                                BSF     Flag,_FirstEntryS

                                MOVLW   _CheckTimeValidityState
                                CALL    SetMainProcessState
                                RETURN

;--------------------------------------------------------------------
CheckTimeValidityState:
                                CALL    ReadCurrentTime
                                CALL    CheckTimeValidity
                                BZ      CheckTimeValidityState01
; time is invalid, set screen to "--.--"
                                CALL    SetScreenToNA
                                MOVLW   _WaitTimeCorrectionState
                                CALL    SetMainProcessState
                                BRA     CheckTimeValidityStateRet
CheckTimeValidityState01:
                                CALL    CalculateIntervalT_Init
                                MOVLW   _MainShowTimeState
                                CALL    SetMainProcessState
CheckTimeValidityStateRet:
                                RETURN
;--------------------------------------------------------------------
WaitTimeCorrectionState:
                                CALL    UpdateDecimalPoint

                                CALL    CheckSelectButton
                                BTFSS   SelectButtonFlags,_ButtonPressed
                                BRA     MainShowTimeState01
; button pressed, move to HoursCorrection state
; clear time
                                MOVLW   0x00
                                CALL    SetPCF_Hours
                                MOVLW   0x00
                                CALL    SetPCF_Minutes
                                MOVLW   0x00
                                CALL    SetPCF_Seconds
; set maximum brightness
                                CALL    SetBrightnessLevelHigh
; change state
                                MOVLW   _HoursCorrectionState
                                CALL    SetMainProcessState
                                RETURN

;--------------------------------------------------------------------
MainShowTimeState:
                                CALL    CheckSelectButton
                                BTFSS   SelectButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainShowTimeState01a

                                BTFSS   Flag,_FirstEntryS
                                BRA     MainShowTimeState01

; button pressed, move to HoursCorrection state
                                BSF     Flag,_FirstEntryC
                                BCF     Flag,_FirstEntryS
                                BCF     Flag,_Direction

; set maximum brightness
                                CALL    UpdateBrightness	;SetBrightnessLevelHigh
                                CALL    SelectButtonSetTimeout1
; change state
                                MOVLW   _HoursCorrectionState
                                CALL    SetMainProcessState
                                BRA     MainShowTimeStateRet
MainShowTimeState01a:
                                BSF     Flag,_FirstEntryS
                                BRA     MainShowTimeState01
MainShowTimeState01:
; begin of correction button processing
                                CALL    CheckCorrectionButton
                                BTFSS   CorrectionButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainShowTimeState02a

                                BTFSS   Flag,_FirstEntryC
                                BRA     MainShowTimeState02

; button pressed, move to MainShowMMSS_State
                                BCF     Flag,_FirstEntryC
                                BSF     Flag,_FirstEntryS
;                                BCF     Flag,_Direction
; set maximum brightness
;                                CALL    SetBrightnessLevelHigh
; change state
                                MOVLW   _MainShowMMSS_State
                                CALL    SetMainProcessState
                                BRA     MainShowTimeStateRet
MainShowTimeState02a:
                                BSF     Flag,_FirstEntryC
                                BRA     MainShowTimeState02
MainShowTimeState02:
; end of correction button processing
                                CALL    ReadCurrentTime
                                CALL    DisplayHHMM

                                CALL    UpdateDecimalPoint
                                CALL    UpdateScreen

;        CALL    SetBrightnessLevelLow
                                CALL    UpdateBrightness
                                CALL    CalculateIntervalT
                                BNZ     MainShowTimeState03
                                CALL    CalculateIntervalT_Init
; change state to display TEMPERATURE 1
                                MOVLW   _MeasureTemperatureA
                                CALL    SetMainProcessState
                                BRA     MainShowTimeStateRet
MainShowTimeState03:
MainShowTimeStateRet:
                                RETURN

;--------------------------------------------------------------------
MainShowMMSS_State:
; begin of correction button processing
                                CALL    CheckCorrectionButton
                                BTFSS   CorrectionButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainShowMMSS_State02a

                                BTFSS   Flag,_FirstEntryC
                                BRA     MainShowMMSS_State02

; button pressed, move to MainShowMMSS_State
                                BCF     Flag,_FirstEntryC
                                BSF     Flag,_FirstEntryS
                                BCF     Flag,_Direction
; set brightness
                                CALL    UpdateBrightness
                                CALL    CalculateIntervalT_Init
; change state
                                MOVLW   _MainShowTimeState
                                CALL    SetMainProcessState
                                BRA     MainShowMMSS_StateRet
MainShowMMSS_State02a:
                                BSF     Flag,_FirstEntryC
                                BRA     MainShowMMSS_State02
MainShowMMSS_State02:
; end of correction button processing
; begin of SELECT button processing
                                CALL    CheckSelectButton
                                BTFSS   SelectButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainShowMMSS_State03a

                                BTFSS   Flag,_FirstEntryS
                                BRA     MainShowMMSS_State03

; button pressed, reset seconds
                                MOVLW   0x00
                                CALL    SetPCF_Seconds
                                BRA     MainShowMMSS_State03
MainShowMMSS_State03a:
                                BSF     Flag,_FirstEntryS
                                BRA     MainShowMMSS_State03
MainShowMMSS_State03:
; end of correction button processing
                                CALL    ReadCurrentTime
                                CALL    DisplayMMSS

                                CALL    UpdateDecimalPoint
                                CALL    UpdateScreen

;        CALL    SetBrightnessLevelLow
                                CALL    UpdateBrightness
MainShowMMSS_StateRet:
                                RETURN

;--------------------------------------------------------------------
MeasureTemperatureA:
; check sensor #0 presense
                                CALL    CheckDS1820_0
                                BNZ     MeasureTemperatureA_NA  ; sensor 0 not present

                                CALL    ReadDS1820_0_FirstCmd

;                                CALL    DisplayTemperature0
;                                BNZ     MeasureTemperatureA_NA

;                                CALL    ClearScreen
;                                CALL    UpdateScreen

                                CALL    CalculateIntervalTc_Init

                                MOVLW   _MeasureTemperatureAw
                                CALL    SetMainProcessState
                                BRA     MeasureTemperatureA_Ret
MeasureTemperatureA_NA:
; change state
                                CALL    InitFlashCounter
                                MOVLW   _MainInitState
                                CALL    SetMainProcessState

;                                MOVLW   _MainShowTimeState
;                                CALL    SetMainProcessState
                                BRA     MeasureTemperatureA_Ret
MeasureTemperatureA_Ret:
                                RETURN

;--------------------------------------------------------------------
; wait about 1sec here
MeasureTemperatureAw:
                                CALL    ReadCurrentTime
                                CALL    DisplayHHMM
                                CALL    UpdateDecimalPoint

                                CALL    CalculateIntervalTc
                                BNZ     MeasureTemperatureAwRet

                                CALL    MeasureTemperatureT0
                                CALL    UpdateScreen

                                CALL    CalculateIntervalTc_Init
                                MOVLW   _DisplayTemperatureA
                                CALL    SetMainProcessState
                                BRA     MeasureTemperatureAwRet
MeasureTemperatureAwRet:
                                RETURN

;--------------------------------------------------------------------
DisplayTemperatureA:
                                CALL    ReadCurrentTime

                                CALL    CalculateIntervalT1
                                BNZ     DisplayTemperatureA_01

                                CALL    CalculateIntervalT_Init
; change state
                                MOVLW   _MeasureTemperatureB     ;_MainShowTimeState
                                CALL    SetMainProcessState
                                BRA     DisplayTemperatureA_Ret
DisplayTemperatureA_01:
;                                MOVLW   _TrapError01            ; $$$ DELETEME
;                                GOTO    CriticalErrorHalt
DisplayTemperatureA_Ret:
                                RETURN

;--------------------------------------------------------------------
MeasureTemperatureB:
; check sensor #B presense
                                CALL    CheckDS1820_1
                                BNZ     MeasureTemperatureB_NA  ; sensor 0 not present

                                CALL    ReadDS1820_1_FirstCmd

;                                CALL    DisplayTemperature1
;                                BNZ     MeasureTemperatureB_NA

;                                CALL    ClearScreen
;                                CALL    UpdateScreen

                                CALL    CalculateIntervalTc_Init

                                MOVLW   _MeasureTemperatureBw
                                CALL    SetMainProcessState
                                BRA     MeasureTemperatureB_Ret
MeasureTemperatureB_NA:
; change state
                                CALL    InitFlashCounter
                                MOVLW   _MainInitState
                                CALL    SetMainProcessState
;                                MOVLW   _MainShowTimeState
;                                CALL    SetMainProcessState
                                BRA     MeasureTemperatureA_Ret
MeasureTemperatureB_Ret:

                                RETURN

;--------------------------------------------------------------------
; wait about 1sec here
MeasureTemperatureBw:
                                CALL    ReadCurrentTime
                                CALL    DisplayHHMM
                                CALL    UpdateDecimalPoint

                                CALL    CalculateIntervalTc
                                BNZ     MeasureTemperatureBwRet

                                CALL    MeasureTemperatureT1
                                CALL    UpdateScreen

                                CALL    CalculateIntervalTc_Init
                                MOVLW   _DisplayTemperatureB
                                CALL    SetMainProcessState
                                BRA     MeasureTemperatureBwRet
MeasureTemperatureBwRet:
                                RETURN

;--------------------------------------------------------------------
DisplayTemperatureB:
                                CALL    ReadCurrentTime

                                CALL    CalculateIntervalT1
                                BNZ     DisplayTemperatureB_01

                                CALL    CalculateIntervalT_Init
; change state
                                MOVLW   _MainShowTimeState
                                CALL    SetMainProcessState
                                BRA     DisplayTemperatureB_Ret
DisplayTemperatureB_01:
;                                MOVLW   _TrapError01            ; $$$ DELETEME
;                                GOTO    CriticalErrorHalt
DisplayTemperatureB_Ret:
                                RETURN

;--------------------------------------------------------------------
HoursCorrectionState:
                                CALL    UpdateFlashCounter
                                CALL    FlashHHdMM

                                CALL    CheckCorrectionButton
                                CALL    CheckSelectButton

; long press check
                                BTFSS   SelectButtonFlags,_ButtonTimeout
                                BRA     HoursCorrectionState01r
; change state
                                CALL    ClearSelectButtonCounter
                                BCF     SelectButtonFlags,_ButtonTimeout

				CALL	BrightnessCorrectionStateInit
				MOVLW	_BrightnessCorrectionState
                                CALL    SetMainProcessState
                                BRA     HoursCorrectionStateRet
HoursCorrectionState01r:

                                BTFSS   CorrectionButtonFlags,_ButtonCurrentlyPressed
                                BRA     HoursCorrectionState01a

                                BTFSS   Flag,_FirstEntryC
                                BRA     HoursCorrectionState01b
; change direction on each press
                                BTG     Flag,_Direction
                                BCF     Flag,_FirstEntryC
HoursCorrectionState01b:
                                BTFSS   CorrectionButtonFlags,_ButtonTimeout
                                BRA     HoursCorrectionState01
; update Hours
                                CALL    ClearCorrectionButtonCounter
                                BCF     CorrectionButtonFlags,_ButtonTimeout
; update Hours on RTC chip
                                CALL    ModifyHours
                                MOVF    Hours,w
                                CALL    SetPCF_Hours

                                BRA     HoursCorrectionState01
HoursCorrectionState01a:
                                BSF     Flag,_FirstEntryC
                                BRA     HoursCorrectionState01
HoursCorrectionState01:
#if 1
                                BTFSS   SelectButtonFlags,_ButtonCurrentlyPressed
                                BRA     HoursCorrectionState02a


                                BTFSS   Flag,_FirstEntryS
                                BRA     HoursCorrectionState02f
                                BCF     Flag,_FirstEntryS
; button pressed, move to MinutesCorrection state
                                BSF     Flag,_FirstEntryC
                                BCF     Flag,_Direction

                                MOVLW   _MinutesCorrectionState
                                CALL    SetMainProcessState
                                BRA     HoursCorrectionStateRet
HoursCorrectionState02a:
                                BSF     Flag,_FirstEntryS
HoursCorrectionState02f:
                                BRA     HoursCorrectionStateRet
#endif
HoursCorrectionStateRet:
                                RETURN

;--------------------------------------------------------------------
MinutesCorrectionState:
                                CALL    UpdateFlashCounter
                                CALL    FlashMMdHH

                                CALL    CheckCorrectionButton
                                CALL    CheckSelectButton

                                BTFSS   CorrectionButtonFlags,_ButtonCurrentlyPressed
                                BRA     MinutesCorrectionState01a

                                BTFSS   Flag,_FirstEntryC
                                BRA     MinutesCorrectionState01b
; change direction on each press
                                BTG     Flag,_Direction
                                BCF     Flag,_FirstEntryC
MinutesCorrectionState01b:
                                BTFSS   CorrectionButtonFlags,_ButtonTimeout
                                BRA     MinutesCorrectionState01
; update Minutes
                                CALL    ClearCorrectionButtonCounter
                                BCF     CorrectionButtonFlags,_ButtonTimeout
; update Minutes on RTC chip
                                CALL    ModifyMinutes
                                MOVF    Minutes,w
                                CALL    SetPCF_Minutes
; clear seconds $$$

                                BRA     MinutesCorrectionState01
MinutesCorrectionState01a:
                                BSF     Flag,_FirstEntryC
                                BRA     MinutesCorrectionState01
MinutesCorrectionState01:
#if 1
                                BTFSS   SelectButtonFlags,_ButtonCurrentlyPressed
                                BRA     MinutesCorrectionState02a

                                BTFSS   Flag,_FirstEntryS
                                BRA     MinutesCorrectionState02f
                                BCF     Flag,_FirstEntryS
; button pressed, move to MainShowTime state
                                BSF     Flag,_FirstEntryC
                                BCF     Flag,_Direction

                                CALL    CalculateIntervalT_Init
                                MOVLW   _MainShowTimeState
                                CALL    SetMainProcessState
                                BRA     MinutesCorrectionStateRet
MinutesCorrectionState02a:
                                BSF     Flag,_FirstEntryS
MinutesCorrectionState02f:
                                BRA     MinutesCorrectionStateRet
#endif
MinutesCorrectionStateRet:
                                RETURN

;--------------------------------------------------------------------
BrightnessCorrectionStateInit:
				CLRF	Hours
				CALL	ReadBrightnessValue
				MOVWF	Minutes
				MOVWF	CurrentBrightnessLevel
				CALL	UpdateBrightness
				RETURN

;--------------------------------------------------------------------
BrightnessCorrectionState:
                                CALL    UpdateFlashCounter
                                CALL    FlashHHMM

                                CALL    CheckCorrectionButton
                                CALL    CheckSelectButton

; long press check
                                BTFSC   SelectButtonFlags,_ButtonTimeout
                                BRA     BrightnessCorrectionState01q
BrightnessCorrectionState01r:
                                BTFSS   CorrectionButtonFlags,_ButtonCurrentlyPressed
                                BRA     BrightnessCorrectionState01a

                                BTFSS   Flag,_FirstEntryC
                                BRA     BrightnessCorrectionState01b
; change direction on each press
                                BTG     Flag,_Direction
                                BCF     Flag,_FirstEntryC
BrightnessCorrectionState01b:
                                BTFSS   CorrectionButtonFlags,_ButtonTimeout
                                BRA     BrightnessCorrectionState01
; update Hours
                                CALL    ClearCorrectionButtonCounter
                                BCF     CorrectionButtonFlags,_ButtonTimeout
;
                                CALL    ModifyBrightness		; change value
                                MOVF    CurrentBrightnessLevel,w
				MOVWF	Minutes
				CALL	SetBrightnessLevel_nn
				CALL	WriteBrightnessToEE

                                BRA     BrightnessCorrectionState01
BrightnessCorrectionState01a:
                                BSF     Flag,_FirstEntryC
                                BRA     BrightnessCorrectionState01
BrightnessCorrectionState01:
#if 1
                                BTFSS   SelectButtonFlags,_ButtonCurrentlyPressed
                                BRA     BrightnessCorrectionState02a


                                BTFSS   Flag,_FirstEntryS
                                BRA     BrightnessCorrectionState02f
                                BCF     Flag,_FirstEntryS
; button pressed, modify HH
				CALL	ModifyHoursInc
				CALL	ReadBrightnessValue
				MOVWF	Minutes
				CALL	UpdateBrightness
                                BRA     BrightnessCorrectionStateRet
BrightnessCorrectionState01q:
                                BSF     Flag,_FirstEntryC
                                BCF     Flag,_Direction

                                CALL    CalculateIntervalT_Init
                                MOVLW   _MainShowTimeState
                                CALL    SetMainProcessState
                                BRA     BrightnessCorrectionStateRet
BrightnessCorrectionState02a:
                                BSF     Flag,_FirstEntryS
BrightnessCorrectionState02f:
                                BRA     BrightnessCorrectionStateRet
#endif
BrightnessCorrectionStateRet:
				RETURN

;--------------------------------------------------------------------
; in: Hours, CurrentBrightnessLevel
WriteBrightnessToEE:
                                MOVFF   Hours,BCD_L
                                CLRF    BCD_H
                                CALL    BCD2BIN
				MOVF	BinH,f
				BNZ	WriteBrightnessToEE_Err		; Out of range
                                MOVF    BinL,w
				ADDLW	_EE_BrightnessTable
				MOVWF	EE_Address
				MOVF	CurrentBrightnessLevel,w
				CALL	EE_Write
WriteBrightnessToEE_Err:
				RETURN

;--------------------------------------------------------------------
CalculateIntervalT_Init:
                                CALL    ReadCurrentTime
                                MOVF    Seconds,w
                                MOVWF   SecondsPrev
                                RETURN

;--------------------------------------------------------------------
; calculate Seconds-SecondsPrev, if delta > nn, result is Z
CalculateIntervalT:
                                MOVF    Seconds,w
                                MOVWF   BCD_L
                                CLRF    BCD_H
                                CALL    BCD2BIN
                                MOVF    BinH,w
                                BNZ     CalculateIntervalOvf
                                MOVF    BinL,w
                                MOVWF   BinSeconds

                                MOVF    SecondsPrev,w
                                MOVWF   BCD_L
                                CLRF    BCD_H
                                CALL    BCD2BIN
                                MOVF    BinH,w
                                BNZ     CalculateIntervalOvf
                                MOVF    BinL,w
                                MOVWF   BinSecondsPrev
; calculate delta
                                MOVF    BinSecondsPrev,w
                                SUBWF   BinSeconds,w
                                BC      CalculateIntervalT01
; next value is less than previous, add D'60'
                                MOVLW   D'60'
                                ADDWF   BinSeconds,f
CalculateIntervalT01:
                                MOVF    BinSecondsPrev,w
                                SUBWF   BinSeconds,w
                                MOVWF   temp                    ; result=DELTA
; check DELTA
                                MOVLW   _ShowTimeInterval
                                SUBWF   temp,w
                                BNC     CalculateIntervalT_Err
CalculateIntervalT_Ok:
                                BSF     STATUS,Z
                                RETLW   0x00
CalculateIntervalT_Err:
                                BCF     STATUS,Z
                                RETLW   0xFF
CalculateIntervalOvf:
                                MOVLW   _BCD_OverflowError
                                GOTO    CriticalErrorHalt
        
;--------------------------------------------------------------------
; calculate Seconds-SecondsPrev, if delta > nn, result is Z
CalculateIntervalT1:
                                MOVF    Seconds,w
                                MOVWF   BCD_L
                                CLRF    BCD_H
                                CALL    BCD2BIN
                                MOVF    BinH,w
                                BNZ     CalculateIntervalT1_Ovf
                                MOVF    BinL,w
                                MOVWF   BinSeconds

                                MOVF    SecondsPrev,w
                                MOVWF   BCD_L
                                CLRF    BCD_H
                                CALL    BCD2BIN
                                MOVF    BinH,w
                                BNZ     CalculateIntervalT1_Ovf
                                MOVF    BinL,w
                                MOVWF   BinSecondsPrev
; calculate delta
                                MOVF    BinSecondsPrev,w
                                SUBWF   BinSeconds,w
                                BC      CalculateIntervalT1_01
; next value is less than previous, add D'60'
                                MOVLW   D'60'
                                ADDWF   BinSeconds,f
CalculateIntervalT1_01:
                                MOVF    BinSecondsPrev,w
                                SUBWF   BinSeconds,w
                                MOVWF   temp                    ; result=DELTA
; check DELTA
                                MOVLW   _ShowT1_Interval
                                SUBWF   temp,w
                                BNC     CalculateIntervalT1_Err
CalculateIntervalT1_Ok:
                                BSF     STATUS,Z
                                RETLW   0x00
CalculateIntervalT1_Err:
                                BCF     STATUS,Z
                                RETLW   0xFF
CalculateIntervalT1_Ovf:
                                MOVLW   _BCD_OverflowError
                                GOTO    CriticalErrorHalt
        
;--------------------------------------------------------------------
CalculateIntervalTc_Init:
                                GOTO    CalculateIntervalT_Init

;--------------------------------------------------------------------
_TemperatureConversionInterval  EQU     1
; calculate Seconds-SecondsPrev, if delta > nn, result is Z
CalculateIntervalTc:
                                MOVF    Seconds,w
                                MOVWF   BCD_L
                                CLRF    BCD_H
                                CALL    BCD2BIN
                                MOVF    BinH,w
                                BNZ     CalculateIntervalTc_Ovf
                                MOVF    BinL,w
                                MOVWF   BinSeconds

                                MOVF    SecondsPrev,w
                                MOVWF   BCD_L
                                CLRF    BCD_H
                                CALL    BCD2BIN
                                MOVF    BinH,w
                                BNZ     CalculateIntervalTc_Ovf
                                MOVF    BinL,w
                                MOVWF   BinSecondsPrev
; calculate delta
                                MOVF    BinSecondsPrev,w
                                SUBWF   BinSeconds,w
                                BC      CalculateIntervalTc_01
; next value is less than previous, add D'60'
                                MOVLW   D'60'
                                ADDWF   BinSeconds,f
CalculateIntervalTc_01:
                                MOVF    BinSecondsPrev,w
                                SUBWF   BinSeconds,w
                                MOVWF   temp                    ; result=DELTA
; check DELTA
                                MOVLW   _TemperatureConversionInterval
                                SUBWF   temp,w
                                BNC     CalculateIntervalTc_Err
CalculateIntervalTc_Ok:
                                BSF     STATUS,Z
                                RETLW   0x00
CalculateIntervalTc_Err:
                                BCF     STATUS,Z
                                RETLW   0xFF
CalculateIntervalTc_Ovf:
                                MOVLW   _BCD_OverflowError
                                GOTO    CriticalErrorHalt
;--------------------------------------------------------------------
; in: CurrentBrightnessLevel
; in: Flag,_Direction
ModifyBrightness:
                                BTFSS   Flag,_Direction
                                BRA     ModifyBrightnessDec
;ModifyBrightnessInc:
                                MOVF    CurrentBrightnessLevel,w
                                ADDLW	0x01
                                MOVWF   CurrentBrightnessLevel
                                MOVLW   0x08    ; 0x07+1
                                SUBWF   CurrentBrightnessLevel,w
                                MOVLW   0x00
                                BTFSC   STATUS,Z
                                MOVWF   CurrentBrightnessLevel          ; set value to "00" on increment from "0x07"
                                BRA     ModifyBrightnessRet
ModifyBrightnessDec:
                                MOVF    CurrentBrightnessLevel,w
                                DECF	WREG,w
                                MOVWF   CurrentBrightnessLevel
                                MOVLW   0xFF
                                SUBWF   CurrentBrightnessLevel,w
                                MOVLW   0x07            		; set value to "07" on decrement from "00"
                                BTFSC   STATUS,Z
                                MOVWF   CurrentBrightnessLevel
                                BRA     ModifyBrightnessRet
ModifyBrightnessRet:
                                RETURN

;--------------------------------------------------------------------
; in: Hours (BCD)
; in: Flag,_Direction
ModifyHours:
                                BTFSS   Flag,_Direction
                                BRA     ModifyHoursDec
ModifyHoursInc:
                                MOVF    Hours,w
                                CALL    IncBCD
                                MOVWF   Hours
                                MOVLW   0x24    ; D'23'+1
                                SUBWF   Hours,w
                                MOVLW   0x00
                                BTFSC   STATUS,Z
                                MOVWF   Hours           ; set Hours to "00" on increment from "23"
                                BRA     ModifyHoursRet
ModifyHoursDec:
                                MOVF    Hours,w
                                CALL    DecBCD
                                MOVWF   Hours
                                MOVLW   0x99
                                SUBWF   Hours,w
                                MOVLW   0x23            ; set Hours to "23" on decrement from "00"
                                BTFSC   STATUS,Z
                                MOVWF   Hours
                                BRA     ModifyHoursRet
ModifyHoursRet:
                                RETURN

;--------------------------------------------------------------------
; in: Hours (BCD)
; in: Flag,_Direction
ModifyMinutes:
                                BTFSS   Flag,_Direction
                                BRA     ModifyMinutesDec
;ModifyMinutesInc:
                                MOVF    Minutes,w
                                CALL    IncBCD
                                MOVWF   Minutes
                                MOVLW   0x60    ; D'59'+1
                                SUBWF   Minutes,w
                                MOVLW   0x00
                                BTFSC   STATUS,Z
                                MOVWF   Minutes         ; set Minutes to "00" on increment from "59"
                                BRA     ModifyMinutesRet
ModifyMinutesDec:
                                MOVF    Minutes,w
                                CALL    DecBCD
                                MOVWF   Minutes
                                MOVLW   0x99
                                SUBWF   Minutes,w
                                MOVLW   0x59            ; set Minutes to "59" on decrement from "00"
                                BTFSC   STATUS,Z
                                MOVWF   Minutes
                                BRA     ModifyMinutesRet
ModifyMinutesRet:
                                RETURN

;--------------------------------------------------------------------
InitFlashCounter:
                                BCF     Flag,_Flash
InitFlashCounterC:
                                MOVLW   0x02
                                MOVWF   FlashCounterH
                                MOVLW   0xFF
                                MOVWF   FlashCounterL
                                RETURN

;--------------------------------------------------------------------
; in/out: Flag,_Flash
UpdateFlashCounter:
                                DECF    FlashCounterL,f
                                INCF    FlashCounterL,w
                                BNZ     UpdateFlashCounterRet
                                DECF    FlashCounterH,f
                                INCF    FlashCounterH,w
                                BNZ     UpdateFlashCounterRet

                                CALL    InitFlashCounterC

                                BTG     Flag,_Flash
UpdateFlashCounterRet:
                                RETURN

;--------------------------------------------------------------------
; in: Hours, Minutes, Seconds
; out: zero flag is clear if time invalid (invalid range)
CheckTimeValidity:
                                MOVLW   0x23+1    ; BCD
                                SUBWF   Hours,w
                                BC      CheckTimeValidityStateErr       ; hours >=0x23+1
                                MOVLW   0x59+1    ; BCD
                                SUBWF   Minutes,w
                                BC      CheckTimeValidityStateErr       ; minutes >=0x59+1
                                MOVLW   0x59+1    ; BCD
                                SUBWF   Seconds,w
                                BC      CheckTimeValidityStateErr       ; seconds >=0x59+1
; additional checks for invalid digits ( >0x9 )
                                SWAPF   Hours,w
                                ANDLW   0x0F
                                SUBLW   0x9
                                BNC     CheckTimeValidityStateErr
                                MOVF    Hours,w
                                ANDLW   0x0F
                                SUBLW   0x9
                                BNC     CheckTimeValidityStateErr
                                SWAPF   Minutes,w
                                ANDLW   0x0F
                                SUBLW   0x9
                                BNC     CheckTimeValidityStateErr
                                MOVF    Minutes,w
                                ANDLW   0x0F
                                SUBLW   0x9
                                BNC     CheckTimeValidityStateErr
                                SWAPF   Seconds,w
                                ANDLW   0x0F
                                SUBLW   0x9
                                BNC     CheckTimeValidityStateErr
                                MOVF    Seconds,w
                                ANDLW   0x0F
                                SUBLW   0x9
                                BNC     CheckTimeValidityStateErr
CheckTimeValidityStateOk:
                                BSF     STATUS,Z
                                RETLW   0x00
CheckTimeValidityStateErr:
                                BCF     STATUS,Z
                                RETLW   0xFF

;--------------------------------------------------------------------
; Flash Hours and Minutes (ALL)
; in: Flag,_Flash
FlashHHMM:
                                BTFSC   Flag,_Flash
                                BRA     FlashHHMM_Z

                                SWAPF   Hours,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit3
                                MOVF    Hours,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit2

                                SWAPF   Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVF    Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit0

                                BRA     FlashHHMM_01
FlashHHMM_Z:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
                                MOVWF   LED_Digit0
;                                BRA     FlashHHMM_01
FlashHHMM_01:
;
; update screen
                                CALL    UpdateScreen
                                RETURN

;--------------------------------------------------------------------
; Flash Hours, Display Minutes
; in: Flag,_Flash
FlashHHdMM:
                                BTFSC   Flag,_Flash
                                BRA     FlashHHdMM_Z

                                SWAPF   Hours,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit3
                                MOVF    Hours,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit2
                                BRA     FlashHHdMM_01
FlashHHdMM_Z:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
;                                BRA     FlashHHdMM_01
FlashHHdMM_01:
;
                                SWAPF   Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVF    Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit0
; update screen
                                CALL    UpdateScreen
                                RETURN

;--------------------------------------------------------------------
; Flash Minutes, Display Hours
; in: Flag,_Flash
FlashMMdHH:
                                BTFSC   Flag,_Flash
                                BRA     FlashMMdHH_Z

                                SWAPF   Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVF    Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit0
                                BRA     FlashMMdHH_01
FlashMMdHH_Z:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit1
                                MOVWF   LED_Digit0
;                                BRA     FlashMMdHH_01
FlashMMdHH_01:
;
                                SWAPF   Hours,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit3
                                MOVF    Hours,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit2
; update screen
                                CALL    UpdateScreen
                                RETURN

;--------------------------------------------------------------------
; in: Minutes, Seconds (BCD)
DisplayMMSS:
                                SWAPF   Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit3
                                MOVF    Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit2
;
                                SWAPF   Seconds,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVF    Seconds,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit0
; update screen
                                CALL    UpdateScreen
                                RETURN

;--------------------------------------------------------------------
; in: Hours, Minutes (BCD)
DisplayHHMM:
DisplayTime:
                                SWAPF   Hours,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit3
                                MOVF    Hours,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit2
;
                                SWAPF   Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVF    Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit0
; update screen
                                CALL    UpdateScreen
                                RETURN
;--------------------------------------------------------------------
; Update Decimal point according to PCF_INT
UpdateDecimalPoint:
                                BCF     LED_Digit2,7    ; segment H
                                BTFSC   PORTB,_PCF_INT
                                BSF     LED_Digit2,7    ; segment H
                                CALL    UpdateScreen
                                RETURN

;--------------------------------------------------------------------
; Set screen to "    "
ClearScreen:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
                                MOVWF   LED_Digit0
                                CALL    UpdateScreen
                                RETURN

;--------------------------------------------------------------------
; Set screen to "----"
SetScreenToNA:
                                CALL    GetSym_Minus
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
UpdateScreen:
                                CALL    DeselectAllRegs
                                MOVF    LED_Digit3,w
                                CALL    SetRegData
                                CALL    SelectReg3
                                CALL    DeselectReg3

                                MOVF    LED_Digit2,w
                                CALL    SetRegData
                                CALL    SelectReg2
                                CALL    DeselectReg2

                                MOVF    LED_Digit1,w
                                CALL    SetRegData
                                CALL    SelectReg1
                                CALL    DeselectReg1

                                MOVF    LED_Digit0,w
                                CALL    SetRegData
                                CALL    SelectReg0
                                CALL    DeselectReg0
                                RETURN

;--------------------------------------------------------------------
MainloopDelay:
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        RETURN

;--------------------------------------------------------------------
DeselectAllRegs:
                                BCF     LATB,_RegSelect0
                                BCF     LATB,_RegSelect1
                                BCF     LATB,_RegSelect2
                                BCF     LATB,_RegSelect3
                                RETURN

;--------------------------------------------------------------------
SelectReg3:
                                BSF     LATB,_RegSelect3
                                RETURN
;--------------------------------------------------------------------
DeselectReg3:
                                BCF     LATB,_RegSelect3
                                RETURN
;--------------------------------------------------------------------
SelectReg2:
                                BSF     LATB,_RegSelect2
                                RETURN
;--------------------------------------------------------------------
DeselectReg2:
                                BCF     LATB,_RegSelect2
                                RETURN
;--------------------------------------------------------------------
SelectReg1:
                                BSF     LATB,_RegSelect1
                                RETURN
;--------------------------------------------------------------------
DeselectReg1:
                                BCF     LATB,_RegSelect1
                                RETURN
;--------------------------------------------------------------------
SelectReg0:
                                BSF     LATB,_RegSelect0
                                RETURN
;--------------------------------------------------------------------
DeselectReg0:
                                BCF     LATB,_RegSelect0
                                RETURN

;--------------------------------------------------------------------
; in: WREG
SetRegData:
                                BTFSS   WREG,2
                                BCF     LATB,_DATA2
                                BTFSC   WREG,2
                                BSF     LATB,_DATA2
#if 1
                                BCF     WREG,_PWM_DIM
#endif
                                MOVWF   PORTC           ; LED DATA port except RC2, which is used for PWM
                                RETURN
;--------------------------------------------------------------------
CriticalErrorHalt:
; $$$ to be done
                                GOTO    CriticalErrorReboot
CriticalErrorReboot:
                                MOVWF   ErrorCode
                                CALL    DisplayErrorCodeHex
;DeadLoop:
                                CLRF    INTCON
                                CALL    Delay1s
                                CALL    Delay1s
                                CALL    Delay1s
                                CALL    Delay1s
                                CALL    Delay1s
                                RESET
;--------------------------------------------------------------------
; in: ErrorCode
DisplayErrorCodeHex:
                                MOVLW   0x0E
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit3
                                CALL    GetSym_r
;                                CALL    GetLED_Digit
                                MOVWF   LED_Digit2
;
                                SWAPF   ErrorCode,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVF    ErrorCode,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit0
; update screen
                                CALL    UpdateScreen
                                RETURN


;--------------------------------------------------------------------
; Set brightness according to time (Hours).
; Update PWM only if brightness changed
UpdateBrightness:
                                MOVFF   Hours,BCD_L
                                CLRF    BCD_H
                                CALL    BCD2BIN
				MOVF	BinH,f
				BNZ	UpdateBrightnessErr	; out of range
                                MOVF    BinL,w
				ADDLW	_EE_BrightnessTable
				MOVWF	EE_Address
				CALL	EE_Read

				CALL	GetBrightnessPWM
                                CALL    SetBrightnessLevel
				BRA	UpdateBrightnessRet
UpdateBrightnessErr:
; $$$
UpdateBrightnessRet:
				RETURN
;--------------------------------------------------------------------
; Read brightness according to time (Hours).
ReadBrightnessValue:
                                MOVFF   Hours,BCD_L
                                CLRF    BCD_H
                                CALL    BCD2BIN
				MOVF	BinH,f
				BNZ	UpdateBrightnessErr	; out of range
                                MOVF    BinL,w
				ADDLW	_EE_BrightnessTable
				MOVWF	EE_Address
				CALL	EE_Read
				RETURN

;--------------------------------------------------------------------
;SelectBrightness:
;                                BCF     LATC,_PWM_DIM
;                                GOTO    SetBrightnessLevel
;                                RETURN

;--------------------------------------------------------------------
SetBrightnessLevelHigh:

                                MOVLW   0x07    ; max
                                CALL    GetBrightnessPWM
                                BRA     SetBrightnessLevel
;--------------------------------------------------------------------
;SetBrightnessLevelLow:
;
;                                MOVLW   0x00    ; min
;                                CALL    GetBrightnessPWM
;                                BRA     SetBrightnessLevel
;--------------------------------------------------------------------
; in: WREG=brightness level=[00..07]
SetBrightnessLevel_nn:
; range check
				MOVWF	temp
				MOVLW	0x07+1	; max. value
				SUBWF	temp,w
				BTFSS	STATUS,C
				BRA	SetBrightnessLevel_nn01
; out of range
				MOVLW	_BrightnessValueOutOfRange
				GOTO	CriticalErrorHalt
SetBrightnessLevel_nn01:
				MOVF	temp,w
                                CALL    GetBrightnessPWM
                                BRA     SetBrightnessLevel
;--------------------------------------------------------------------
; in: PWM_DataH, PWM_DataL
SetBrightnessLevel:
; set PWM operating mode
                                MOVLW   (1<<CCP1M3)|(1<<CCP1M2)
                                MOVWF   CCP1CON

; set TMR2 prescale value to D'16'
                                MOVLW   (1<<T2CKPS1)
                                MOVWF   T2CON
; set PWM Duty cycle
; update lower bits
                                MOVF    PWM_DataL,w
                                MOVWF   CCPR1L
; update higher bits
                                MOVF    PWM_DataH,w
; CCP1CON - bits CCP1X=5,CCP1Y=4
                                BCF     CCP1CON,CCP1Y
                                BTFSC   WREG,0
                                BSF     CCP1CON,CCP1Y
                                BCF     CCP1CON,CCP1X
                                BTFSC   WREG,1
                                BSF     CCP1CON,CCP1X
; enable TMR2
                                BSF     T2CON,TMR2ON
                                RETURN

;--------------------------------------------------------------------
; in: W=BrightnessLevel=[0x00..0x07]
; out: PWM_DataH, PWM_DataL
GetBrightnessPWM:
                        MOVWF   temp
; check command number range
                        MOVLW   _MaxBrightness
                        SUBWF   temp,w
                        BC      GetBrightnessPWM_RetErr   ; CommandNumber>=

                        MOVLW   HIGH    BrightnessPWM_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     BrightnessPWM_Table
                        MOVWF   TBLPTRL
; *2 (ME_CMD_TableSize)
                        MOVF    temp,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
                        MOVF    temp,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   PWM_DataL
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   PWM_DataH
; Result is OK
                        BCF     STATUS,Z
                        RETLW   0x01
GetBrightnessPWM_RetErr:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
BrightnessPWM_Table:
                                DW      0x00F7          ; min brightness
                                DW      0x00F0
                                DW      0x00E0
                                DW      0x00D0
                                DW      0x00B0
                                DW      0x0080
                                DW      0x0040
                                DW      0x0001          ; max brightness
ModemCMD_TableEnd:
_MaxBrightness          EQU     ($-BrightnessPWM_Table)/2+1    ; max allowed+1

;--------------------------------------------------------------------
PowerOnInit:
                                CLRF    INTCON
                                MOVLB   0x00
; reset control register
                                BCF     RCON,IPEN       ; Disable priority levels on interrupts (16CXXX Compatibility mode)
; initialize PORTA

                                MOVLW    0x00
                                MOVWF    LATA
                                MOVLW   _Init_A
                                MOVWF   TRISA
; properly init RTC
                                MOVLW   (1<<_PCF_SCL)
                                MOVWF    LATA
                                MOVLW   (1<<_PCF_SDA)
                                MOVWF    LATA
; configure PORTA as digital I/O
                                MOVLW   (1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)
                                MOVWF   ADCON1
; initialize PORTB
                                CLRF    LATB
                                MOVLW   _Init_B
                                MOVWF   TRISB
; initialize PORTC
; turn off all digits
                                MOVLW   (1<<_PWM_DIM)
                                MOVWF   LATC

                                MOVLW   _Init_C
                                MOVWF   TRISC
; 
                                RETURN

;--------------------------------------------------------------------
IntHandleHigh:
                                CLRF    INTCON
                                RETFIE
;--------------------------------------------------------------------

IntHandleLow:
                                CLRF    INTCON
                                RETFIE

;--------------------------------------------------------------------
; check EEPROM checksum and contens validity
VerifyEE_Data:
				MOVLW	_EE_Checksum
				MOVWF	EE_Address
				CALL	EE_Read
				SUBLW	HIGH	_EE_ChecksumValue
				BNZ	VerifyEE_Data_SetDefaults
				INCF	EE_Address,f
				CALL	EE_Read
				SUBLW	LOW	_EE_ChecksumValue
				BNZ	VerifyEE_Data_SetDefaults
; checksum verified OK
				BRA	VerifyEE_DataRet
VerifyEE_Data_SetDefaults:
; set default values
				MOVLW	_EE_BrightnessTable
				MOVWF	EE_Address
				MOVLW	0x01	; default for HH=00
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x01	; default for HH=01
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x01	; default for HH=02
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x01	; default for HH=03
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x01	; default for HH=04
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x01	; default for HH=05
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x02	; default for HH=06
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x03	; default for HH=07
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x04	; default for HH=08
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x06	; default for HH=09
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x07	; default for HH=10
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x07	; default for HH=11
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x07	; default for HH=12
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x07	; default for HH=13
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x07	; default for HH=14
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x07	; default for HH=15
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x07	; default for HH=16
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x07	; default for HH=17
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x06	; default for HH=18
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x06	; default for HH=19
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x05	; default for HH=20
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x04	; default for HH=21
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x03	; default for HH=22
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	0x02	; default for HH=23
				CALL	EE_Write
; update checksum
				MOVLW	_EE_Checksum
				MOVWF	EE_Address
				MOVLW	HIGH	_EE_ChecksumValue
				CALL	EE_Write
				INCF	EE_Address,f
				MOVLW	LOW	_EE_ChecksumValue
				CALL	EE_Write
;				BRA	VerifyEE_DataRet
VerifyEE_DataRet:
				RETURN


;--------------------------------------------------------------------
PowerupDelay:
                                MOVLW   0xFF
                                MOVWF   DelayValueH
PowerupDelay01:
                                MOVLW   0xFF
                                MOVWF   DelayValueL
PowerupDelay02:
                                CLRWDT
                                NOP
                                NOP
                                NOP
                                NOP
                                NOP
                                NOP
                                DECFSZ  DelayValueL,f
                                BRA     PowerupDelay02

                                DECFSZ  DelayValueH,f
                                BRA     PowerupDelay01

                                RETURN

;--------------------------------------------------------------------
#include                "pcf8583d.asm"
#include                "led7seg.asm"
#include                "ds1820r1.asm"
#include                "ds1820tp.asm"
#include                "ds1820tm.asm"
#include                "but1p18.asm"
#include                "timeout.asm"
#include                "bcd_msc.asm"
#include                "bcd2bin.asm"
#include                "dly_p18.asm"
#include                "eeprom.asm"

;--------------------------------------------------------------------
#if PIC18F252
;       FILL    (RESET), 0x4000*_NEXT_CMD_REL-$-0x20
#else
        ERROR   "Not supported PIC"
#endif
;

#if $>=0x8000
        ERROR   "Out of program memory"
#endif
;--------------------------------------------------------------------
                        END

