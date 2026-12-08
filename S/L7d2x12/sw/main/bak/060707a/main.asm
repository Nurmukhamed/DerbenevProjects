; Date: 2006-0708
;------- Project 'S\L7d2x12 Main part' -------
; Status: initial

#define CLOCK   D'4000000'
#define PIC16F628A      1
#define DEBUG   0


                        TITLE   "PROJECT"
                        LIST P=16F628A
#include <p16f628a.inc>        ; processor specific variable definitions
       __CONFIG _CP_OFF & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_ON & _LVP_OFF
; also works
;        __CONFIG _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _INTOSC_OSC_NOCLKOUT & _MCLRE_ON & _LVP_OFF

                        INCLUDE "ram.asm"
                        INCLUDE "pins.asm"
                        INCLUDE "const.asm"

                        ORG     0000h

                        GOTO    Start           ; 0000
                        NOP                     ; 0001
                        NOP                     ; 0002
                        NOP                     ; 0003
                        GOTO    IntHandle       ; 0004

;--------------------------------------------------------------------
#include        "ram.asm"
;--------------------------------------------------------------------
Start:
                        CALL    PowerOnInit
                        CALL    PowerOnDelay

                        CALL    InitSerial

                        CALL    ReadDeviceStatusFromEE

                        CALL    InitBrightness
;    GOTO    Test
                        CALL    DecodeCommandInit
;--------------------------------------------------------------------
                        BSF     INTCON,GIE
MainCycle:
                        CLRWDT
                        CALL    RX_TX
                        CALL    CheckRX_QeueStatusEmpty
                        BTFSC   STATUS,Z
                        GOTO    MainCycle01
                        CALL    GetByteFromRX_Queue
                        CALL    DecodeCommand
;                        MOVF    CommandCode,w
;                        CALL    PutByteToTX_Queue
;                        MOVLW   0x55
;                        CALL    PutByteToTX_Queue
;MainCycle01a:
;                        CLRWDT
;                        CALL    RX_TX
;                        CALL    CheckTX_QueueStatusEmpty
;                        BTFSS   STATUS,Z
;                        GOTO    MainCycle01a
MainCycle01:
                        GOTO    MainCycle
;--------------------------------------------------------------------
Test:
; increment HIGH
                CLRF    CurrentData
Test001:
                        SWAPF   CurrentData,w
                        MOVWF   temp
                        INCF    temp,w
                        ANDLW   0x0F
                        MOVWF   temp
                        SWAPF   temp,f
                        MOVLW   0x0F
                        ANDWF   CurrentData,w
                        IORWF   temp,w
                        MOVWF   CurrentData
                GOTO    Test001
                        MOVLW   0x01
                        CALL    PutByteToTX_Queue
                        MOVLW   0x02
                        CALL    PutByteToTX_Queue
                        MOVLW   0x03
                        CALL    PutByteToTX_Queue
                        MOVLW   0x04
                        CALL    PutByteToTX_Queue
                        MOVLW   0x05
                        CALL    PutByteToTX_Queue
                        MOVLW   0x06
                        CALL    PutByteToTX_Queue
                        MOVLW   0x07
                        CALL    PutByteToTX_Queue

                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        GOTO    $
;--------------------------------------------------------------------
; Key codes
_Power                  EQU     0x81
_Mute                   EQU     0x82
_VolumeUp               EQU     0x83
_ChannelUp              EQU     0x84
_VolumeDown             EQU     0x85
_ChannelDown            EQU     0x86
_ChannelPlus10          EQU     0x87
_Recall                 EQU     0x88
_P_Mode                 EQU     0x8A
_ModeDown               EQU     0x8B
_ModeUp                 EQU     0x8C
_Std                    EQU     0x8D
_Sleep                  EQU     0x8E
_TV_Video               EQU     0x8F

;--------------------------------------------------------------------
DecodeCommandInit:
                        CALL    InitState
                        RETURN

;--------------------------------------------------------------------
#include        "eei_map.asm"
#include        "eeprom.asm"

;--------------------------------------------------------------------
DecodeCommand:
                        MOVWF   CurrentData
; Fixed Timing: 14 cycles (Not incl. CALL)
                        MOVLW   _NumberOfStates
                        SUBWF   State,w                 ; W:=State-nn
                        BTFSC   STATUS,C
                        GOTO    BranchError             ; C=0 if (-)
                        MOVF    State,w
                        MOVWF   Offset

                        MOVLW   LOW Branch_Table1       ;
                        ADDWF   Offset,f                ; Offset is [00..10h]
                        MOVLW   HIGH Branch_Table1
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    Offset,w                
                        MOVWF   PCL                     ; load computed offset in PCL
Branch_Table1:
_Init                   EQU     ($-Branch_Table1)       ; 0x00
                        GOTO    InitState               ; 0
_WaitForIR_Code         EQU     ($-Branch_Table1)       ; 0x01
                        GOTO    WaitForIR_Code
_CorrectionCmdFirst     EQU     ($-Branch_Table1)       ;
                        GOTO    CorrectionCmdFirst
_CorrectionCmdH_First   EQU     ($-Branch_Table1)       ;
                        GOTO    CorrectionCmdH_First
_CorrectionCmdH         EQU     ($-Branch_Table1)       ;
                        GOTO    CorrectionCmdH
_CorrectionCmdL_First   EQU     ($-Branch_Table1)       ;
                        GOTO    CorrectionCmdL_First
_CorrectionCmdL         EQU     ($-Branch_Table1)       ;
                        GOTO    CorrectionCmdL
_CorrectionCmdL_Send    EQU     ($-Branch_Table1)       ;
                        GOTO    CorrectionCmdL_Send
_SetDeviceID            EQU     ($-Branch_Table1)       ;
                        GOTO    SetDeviceID
;_TestCmd01              EQU     ($-Branch_Table1)       ;
;                        GOTO    TestCmd01
;_TestCmd02              EQU     ($-Branch_Table1)       ;
;                        GOTO    TestCmd02
BranchTable1_End        EQU     $
_NumberOfStates         EQU     BranchTable1_End-Branch_Table1
BranchError:            
; System error
                        MOVLW   _BranchError    ; error code
                        GOTO    CriticalError

;--------------------------------------------------------------------
SetState:
                        MOVWF   State
                        RETURN

;--------------------------------------------------------------------
InitState:
; prepare initial data
                        MOVLW   0x00
                        MOVWF   DataToSend

                        MOVLW   _WaitForIR_Code
                        GOTO    SetState

;--------------------------------------------------------------------
WaitForIR_Code:
                        MOVF    CurrentData,w
                        SUBLW   _Mute
                        BTFSS   STATUS,Z
                        GOTO    WaitForIR_Code01
; change state
                        CLRF    CurrentData             ; $$$
                        MOVLW   _CorrectionCmdFirst
                        CALL    SetState
                        GOTO    DecodeCommand
WaitForIR_Code01:
                        MOVF    CurrentData,w
                        SUBLW   _Power
                        BTFSS   STATUS,Z
                        GOTO    WaitForIR_Code02
                        CALL    TogglePower
                        GOTO    WaitForIR_CodeRet
WaitForIR_Code02:
                        MOVF    CurrentData,w
                        SUBLW   _ModeUp
                        BTFSS   STATUS,Z
                        GOTO    WaitForIR_Code03
                        CALL    IncreaseBrightness
; send brightness if ON
                        CALL    CheckPoweron
                        BTFSS   STATUS,Z
                        GOTO    WaitForIR_Code03        ; skip
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x20
                        CALL    PutByteToTX_Queue
                        MOVLW   0xFF                    ; target - 0xFF=ANY +
                        CALL    PutByteToTX_Queue
                        MOVF    BrightnessLevel,w
                        CALL    PutByteToTX_Queue
                        GOTO    WaitForIR_CodeRet
WaitForIR_Code03:
                        MOVF    CurrentData,w
                        SUBLW   _ModeDown
                        BTFSS   STATUS,Z
                        GOTO    WaitForIR_Code04
                        CALL    DecreaseBrightness
; send brightness if ON
                        CALL    CheckPoweron
                        BTFSS   STATUS,Z
                        GOTO    WaitForIR_Code04        ; skip
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x20
                        CALL    PutByteToTX_Queue
                        MOVLW   0xFF                    ; target - 0xFF=ANY +
                        CALL    PutByteToTX_Queue
                        MOVF    BrightnessLevel,w
                        CALL    PutByteToTX_Queue
                        GOTO    WaitForIR_CodeRet
WaitForIR_Code04:
                        CALL    CheckWriteDeviceID_CMD
                        BTFSS   STATUS,Z
                        GOTO    WaitForIR_Code05
; skip if device turned OFF
                        CALL    CheckPoweron
                        BTFSS   STATUS,Z
                        GOTO    WaitForIR_Code05
; set initial Device ID
                        MOVLW   0x01
                        MOVWF   DeviceID

                        CALL    SendDeviceID_Cmd    ; send initial command
                        MOVLW   _SetDeviceID
                        CALL    SetState
                        GOTO    WaitForIR_CodeRet
; go to setting device ID
WaitForIR_Code05:
WaitForIR_CodeRet:
                        RETURN

;--------------------------------------------------------------------
SetDeviceID:
                        MOVF    CurrentData,w
                        SUBLW   _VolumeUp
                        BTFSS   STATUS,Z
                        GOTO    SetDeviceID_02
; increment DeviceID
                        INCF    DeviceID,f
; send corrected DeviceID
                        CALL    SendDeviceID_Cmd
                        GOTO    SetDeviceID_Ret
SetDeviceID_02:
                        MOVF    CurrentData,w
                        SUBLW   _VolumeDown
                        BTFSS   STATUS,Z
                        GOTO    SetDeviceID_03
; decrement DeviceID
                        DECF    DeviceID,f
                        BTFSC   STATUS,Z
                        INCF    DeviceID,f
; send corrected DeviceID
                        CALL    SendDeviceID_Cmd
                        GOTO    SetDeviceID_Ret
SetDeviceID_03:
                        MOVF    CurrentData,w
                        SUBLW   _Mute
                        BTFSS   STATUS,Z
                        GOTO    SetDeviceID_04
; exit from this mode
; 0x55 0xAA 0x3F target - disable flash
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x3F
                        CALL    PutByteToTX_Queue
                        MOVLW   0xFF                    ; target - 0xFF=ANY
                        CALL    PutByteToTX_Queue
                        
                        MOVLW   _WaitForIR_Code
                        CALL    SetState
                        GOTO    SetDeviceID_Ret
SetDeviceID_04:

SetDeviceID_Ret:
                        RETURN

;--------------------------------------------------------------------
SendDeviceID_Cmd:
; send DeviceID
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x80
                        CALL    PutByteToTX_Queue
                        MOVLW   0xFF                    ; target - 0xFF=ANY +
                        CALL    PutByteToTX_Queue
                        MOVF    DeviceID,w
                        CALL    PutByteToTX_Queue
                        RETURN

;--------------------------------------------------------------------
CheckWriteDeviceID_CMD_Init:
                        CLRF    DetectionStatus
                        RETURN

;--------------------------------------------------------------------
CheckWriteDeviceID_CMD:
                        MOVLW   0x00
                        SUBWF   DetectionStatus,w
                        BTFSS   STATUS,Z
                        GOTO    CheckWriteDeviceID_CMD_01
; 0
                        MOVLW   _P_Mode
                        SUBWF   CurrentData,w
                        BTFSS   STATUS,Z
                        GOTO    CheckWriteDeviceID_CMD_RetFail
; continue to next
                        INCF    DetectionStatus,f
                        GOTO    CheckWriteDeviceID_CMD_RetNone
CheckWriteDeviceID_CMD_01:
                        MOVLW   0x01
                        SUBWF   DetectionStatus,w
                        BTFSS   STATUS,Z
                        GOTO    CheckWriteDeviceID_CMD_02
; 1
                        MOVLW   _Std
                        SUBWF   CurrentData,w
                        BTFSS   STATUS,Z
                        GOTO    CheckWriteDeviceID_CMD_RetFail
; continue to next
                        INCF    DetectionStatus,f
                        GOTO    CheckWriteDeviceID_CMD_RetNone
CheckWriteDeviceID_CMD_02:
                        MOVLW   0x02
                        SUBWF   DetectionStatus,w
                        BTFSS   STATUS,Z
                        GOTO    CheckWriteDeviceID_CMD_03
; 1
                        MOVLW   _Sleep
                        SUBWF   CurrentData,w
                        BTFSS   STATUS,Z
                        GOTO    CheckWriteDeviceID_CMD_RetFail
; continue to next
                        INCF    DetectionStatus,f
                        GOTO    CheckWriteDeviceID_CMD_RetNone
CheckWriteDeviceID_CMD_03:
                        MOVLW   0x03
                        SUBWF   DetectionStatus,w
                        BTFSS   STATUS,Z
                        GOTO    CheckWriteDeviceID_CMD_04
; 1
                        MOVLW   _Recall
                        SUBWF   CurrentData,w
                        BTFSS   STATUS,Z
                        GOTO    CheckWriteDeviceID_CMD_RetFail
; continue to next
                        GOTO    CheckWriteDeviceID_CMD_RetOk
;                        INCF    DetectionStatus,f
;                        GOTO    CheckWriteDeviceID_CMD_RetNone
CheckWriteDeviceID_CMD_RetOk:
                        BSF     STATUS,Z
                        RETLW   0x00
CheckWriteDeviceID_CMD_04:
CheckWriteDeviceID_CMD_RetFail:
                        CALL    CheckWriteDeviceID_CMD_Init
CheckWriteDeviceID_CMD_RetNone:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
_MaxBrightnessLevel     EQU     D'15'
_MinBrightnessLevel     EQU     D'1'
; in: BrightnessLevel: 1.._MaxBrightnessLevel

;--------------------------------------------------------------------
InitBrightness:
                        MOVLW   _MinBrightnessLevel
                        MOVWF   BrightnessLevel
                        RETURN

;--------------------------------------------------------------------
IncreaseBrightness:
                        INCF    BrightnessLevel,f
                        MOVLW   _MaxBrightnessLevel
                        SUBWF   BrightnessLevel,w
                        MOVLW   _MaxBrightnessLevel
                        BTFSC   STATUS,C
                        MOVWF   BrightnessLevel
                        RETURN
;--------------------------------------------------------------------
DecreaseBrightness:
                        DECF    BrightnessLevel,f
                        INCF    BrightnessLevel,w
                        SUBLW   _MinBrightnessLevel
                        MOVLW   _MinBrightnessLevel
                        BTFSC   STATUS,C
                        MOVWF   BrightnessLevel
                        RETURN

;--------------------------------------------------------------------
TestCmd01:
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x01
                        CALL    PutByteToTX_Queue
                        MOVLW   0xFF                    ; target - 0xFF=ANY
                        CALL    PutByteToTX_Queue
                        MOVLW   0x00
                        CALL    PutByteToTX_Queue
; change state
                        MOVLW   _WaitForIR_Code
                        CALL    SetState
                        RETURN

;--------------------------------------------------------------------
TestCmd02:
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x01
                        CALL    PutByteToTX_Queue
                        MOVLW   0xFF                    ; target - 0xFF=ANY
                        CALL    PutByteToTX_Queue
                        MOVLW   0x23
                        CALL    PutByteToTX_Queue
; change state
                        MOVLW   _WaitForIR_Code
                        CALL    SetState
                        RETURN

;--------------------------------------------------------------------
; in: DeviceID=target
; in: DataToSend=data to send to the target
SendDataToTarget:
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x01
                        CALL    PutByteToTX_Queue
                        MOVF    DeviceID,w              ; target
                        CALL    PutByteToTX_Queue
                        MOVF    DataToSend,w
                        CALL    PutByteToTX_Queue
                        RETURN
;--------------------------------------------------------------------
DisableFlashAllCmd:
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x3F
                        CALL    PutByteToTX_Queue
                        MOVF    DeviceID,w              ; target
                        CALL    PutByteToTX_Queue
                        RETURN
;--------------------------------------------------------------------
EnableFlashH_Cmd:
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x31
                        CALL    PutByteToTX_Queue
                        MOVF    DeviceID,w              ; target
                        CALL    PutByteToTX_Queue
                        RETURN
;--------------------------------------------------------------------
EnableFlashL_Cmd:
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x30
                        CALL    PutByteToTX_Queue
                        MOVF    DeviceID,w              ; target
                        CALL    PutByteToTX_Queue
                        RETURN
#if 0
;--------------------------------------------------------------------
DisableFlashL_Cmd:
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x32
                        CALL    PutByteToTX_Queue
                        MOVF    DeviceID,w              ; target
                        CALL    PutByteToTX_Queue
                        RETURN
;--------------------------------------------------------------------
DisableFlashH_Cmd:
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x33
                        CALL    PutByteToTX_Queue
                        MOVF    DeviceID,w              ; target
                        CALL    PutByteToTX_Queue
                        RETURN
#endif
;--------------------------------------------------------------------
CorrectionCmdFirst:
                        MOVLW   0x01    ; initial DeviceID to select
                        MOVWF   DeviceID

                        CALL    SendDataToTarget
; change state
                        MOVLW   _CorrectionCmdH_First
                        CALL    SetState
                        GOTO    DecodeCommand
;                        GOTO    CorrectionCmdFirstRet
CorrectionCmdFirstRet:
                        RETURN

;--------------------------------------------------------------------
CorrectionCmdH_First:
; enabling flashing selected (HIGH) digit
                        CALL    EnableFlashH_Cmd
; change state
                        MOVLW   _CorrectionCmdH
                        CALL    SetState
                        GOTO    DecodeCommand
CorrectionCmdH_FirstRet:
                        RETURN

;--------------------------------------------------------------------
CorrectionCmdH:
                        MOVF    CurrentData,w
                        SUBLW   _VolumeUp
                        BTFSS   STATUS,Z
                        GOTO    CorrectionCmdH_02
; increment HIGH
                        MOVF    DataToSend,w
                        CALL    IncrementBCD_H
                        MOVWF   DataToSend

                        CALL    SendDataToTarget
                        GOTO    CorrectionCmdH_Ret
CorrectionCmdH_02:
                        MOVF    CurrentData,w
                        SUBLW   _VolumeDown
                        BTFSS   STATUS,Z
                        GOTO    CorrectionCmdH_03
; increment HIGH
                        MOVF    DataToSend,w
                        CALL    DecrementBCD_H
                        MOVWF   DataToSend

                        CALL    SendDataToTarget
                        GOTO    CorrectionCmdH_Ret
; return to main
; change state
                        MOVLW   _WaitForIR_Code
                        CALL    SetState
                        GOTO    DecodeCommand
CorrectionCmdH_03:
                        MOVF    CurrentData,w
                        SUBLW   _ChannelUp
                        BTFSS   STATUS,Z
                        GOTO    CorrectionCmdH_04
; select next (to the right) digit
; disable flash HIGH
                        CALL    DisableFlashAllCmd
                        MOVLW   _CorrectionCmdL_First
                        CALL    SetState
                        GOTO    DecodeCommand
; return to main
; change state
                        MOVLW   _WaitForIR_Code
                        CALL    SetState
                        GOTO    DecodeCommand
CorrectionCmdH_04:
                        MOVF    CurrentData,w
                        SUBLW   _ChannelDown
                        BTFSS   STATUS,Z
                        GOTO    CorrectionCmdH_05
; select next (to the right) digit
; disable flash LOW
                        CALL    DisableFlashAllCmd
; select hext module
                        DECF    DeviceID,f
                        SUBWF   DeviceID,w
                        MOVLW   _NumberOfModules
                        BTFSC   STATUS,C
                        MOVWF   DeviceID

                        CALL    EnableFlashAllCmd

                        MOVLW   _CorrectionCmdL
                        CALL    SetState
                        GOTO    CorrectionCmdH_Ret
CorrectionCmdH_05:
                        MOVF    CurrentData,w
                        SUBLW   _Mute
                        BTFSS   STATUS,Z
                        GOTO    CorrectionCmdH_06
; exit from correction mode
                        CALL    DisableFlashAllCmd
; change state
                        MOVLW   _WaitForIR_Code
                        CALL    SetState
                        GOTO    CorrectionCmdH_Ret
CorrectionCmdH_06:

CorrectionCmdH_Ret:
                        RETURN

;--------------------------------------------------------------------
CorrectionCmdL_First:
; flash LOW digit
                        CALL    EnableFlashL_Cmd
; change state
                        MOVLW   _CorrectionCmdL
                        CALL    SetState
                        GOTO    DecodeCommand
CorrectionCmdL_FirstRet:
                        RETURN

;--------------------------------------------------------------------
CorrectionCmdL:
                        MOVF    CurrentData,w
                        SUBLW   _VolumeUp
                        BTFSS   STATUS,Z
                        GOTO    CorrectionCmdL_02
; increment HIGH
                        MOVF    DataToSend,w
                        CALL    IncrementBCD_L
                        MOVWF   DataToSend

                        MOVLW   _CorrectionCmdL_Send
                        CALL    SetState
                        GOTO    DecodeCommand
;                        GOTO    CorrectionCmdL_Ret
; return to main
; change state
                        MOVLW   _WaitForIR_Code
                        CALL    SetState
                        GOTO    DecodeCommand
;                        GOTO    CorrectionCmdL_Ret
CorrectionCmdL_02:
                        MOVF    CurrentData,w
                        SUBLW   _VolumeDown
                        BTFSS   STATUS,Z
                        GOTO    CorrectionCmdL_03
; increment HIGH
                        MOVF    DataToSend,w
                        CALL    DecrementBCD_L
                        MOVWF   DataToSend

                        MOVLW   _CorrectionCmdL_Send
                        CALL    SetState
                        GOTO    DecodeCommand
; return to main
; change state
                        MOVLW   _WaitForIR_Code
                        CALL    SetState
                        GOTO    DecodeCommand
CorrectionCmdL_03:
                        MOVF    CurrentData,w
                        SUBLW   _ChannelDown
                        BTFSS   STATUS,Z
                        GOTO    CorrectionCmdL_04
; select previous (to the left) digit
; disable flash LOW
                        CALL    DisableFlashAllCmd
                        MOVLW   _CorrectionCmdH_First
                        CALL    SetState
                        GOTO    DecodeCommand
; return to main
; change state
                        MOVLW   _WaitForIR_Code
                        CALL    SetState
                        GOTO    DecodeCommand
CorrectionCmdL_04:
                        MOVF    CurrentData,w
                        SUBLW   _ChannelUp
                        BTFSS   STATUS,Z
                        GOTO    CorrectionCmdL_05
; select next (to the right) digit
; disable flash LOW
                        CALL    DisableFlashAllCmd
; select hext module
                        INCF    DeviceID,f
                        MOVLW   _NumberOfModules+1
                        SUBWF   DeviceID,w
                        MOVLW   0x01
                        BTFSC   STATUS,C
                        MOVWF   DeviceID

                        MOVLW   _CorrectionCmdH_First
                        CALL    SetState
                        GOTO    DecodeCommand
CorrectionCmdL_05:
                        MOVF    CurrentData,w
                        SUBLW   _Mute
                        BTFSS   STATUS,Z
                        GOTO    CorrectionCmdL_06
; exit from correction mode
                        CALL    DisableFlashAllCmd
; change state
                        MOVLW   _WaitForIR_Code
                        CALL    SetState
                        GOTO    CorrectionCmdL_Ret
CorrectionCmdL_06:

CorrectionCmdL_Ret:
                        RETURN

;--------------------------------------------------------------------
CorrectionCmdL_Send:
                        CALL    SendDataToTarget
; change state
                        MOVLW   _CorrectionCmdL
                        CALL    SetState
                        GOTO    DecodeCommand

#if 0
;--------------------------------------------------------------------
DecodeCommand:
; keep WREG
                        MOVWF   CommandCode
#if 1
                        MOVF    CommandCode,w
                        SUBLW   _Power
                        BTFSS   STATUS,Z
                        GOTO    DecodeCommand01
#endif
; toggle power
                        MOVLW   (1<<_DeviceON)
                        XORWF   DeviceStatus,f
                        BTFSC   DeviceStatus,_DeviceON
                        CALL    PowerOn
                        BTFSS   DeviceStatus,_DeviceON
                        CALL    PowerOff
                        GOTO    DecodeCommandRet
DecodeCommand01:
DecodeCommandRet:
                        RETURN
#endif

;--------------------------------------------------------------------
; in/out: W=data
; values: 0x00,0x10,0x20,0x30,0x40,0x50,0x60,0x70,0x80,0x90
IncrementBCD_H:
                        MOVWF   BCD_Temp
                        SWAPF   BCD_Temp,w
                        ANDLW   0x0F
                        CALL    IncBCD
                        ANDLW   0x0F
                        MOVWF   temp
                        MOVLW   0x0F
                        ANDWF   BCD_Temp,f
                        SWAPF   temp,w
                        IORWF   BCD_Temp,w
                        RETURN
;--------------------------------------------------------------------
; in/out: W=data
DecrementBCD_H:
                        MOVWF   BCD_Temp
                        SWAPF   BCD_Temp,w
                        ANDLW   0x0F
                        CALL    DecBCD
                        ANDLW   0x0F
                        MOVWF   temp
                        MOVLW   0x0F
                        ANDWF   BCD_Temp,f
                        SWAPF   temp,w
                        IORWF   BCD_Temp,w
                        RETURN
                        
;--------------------------------------------------------------------
; in/out: W=data
IncrementBCD_L:
                        MOVWF   BCD_Temp
                        ANDLW   0x0F
                        CALL    IncBCD
                        ANDLW   0x0F
                        MOVWF   temp
                        MOVLW   0xF0
                        ANDWF   BCD_Temp,f
                        MOVF    temp,w
                        IORWF   BCD_Temp,w
                        RETURN
;--------------------------------------------------------------------
; in/out: W=data
DecrementBCD_L:
                        MOVWF   BCD_Temp
                        ANDLW   0x0F
                        CALL    DecBCD
                        ANDLW   0x0F
                        MOVWF   temp
                        MOVLW   0xF0
                        ANDWF   BCD_Temp,f
                        MOVF    temp,w
                        IORWF   BCD_Temp,w
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if ON
CheckPoweron:
                        BSF     STATUS,Z
                        BTFSS   DeviceStatus,_DeviceON
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
TogglePower:
; toggle power
                        MOVLW   (1<<_DeviceON)
                        XORWF   DeviceStatus,f
UpdatePower:
                        BTFSC   DeviceStatus,_DeviceON
                        CALL    PowerOn
                        BTFSS   DeviceStatus,_DeviceON
                        CALL    PowerOff
                        GOTO    WriteDeviceStatusToEE

;--------------------------------------------------------------------
WriteDeviceStatusToEE:
                        MOVLW   _EEi_DeviceStatus
                        MOVWF   EE_Address
                        MOVF    DeviceStatus,w
                        CALL    IntEE_Write
                        RETURN
;--------------------------------------------------------------------
ReadDeviceStatusFromEE:
                        MOVLW   _EEi_DeviceStatus
                        MOVWF   EE_Address
                        CALL    IntEE_Read
                        MOVWF   DeviceStatus
                        GOTO    UpdatePower


;--------------------------------------------------------------------
PowerOn:
                        BSF     RAMportB,_PS_ON
                        CALL    UpdatePortB
                        RETURN

;--------------------------------------------------------------------
PowerOff:
                        BCF     RAMportB,_PS_ON
                        CALL    UpdatePortB
                        RETURN

;--------------------------------------------------------------------
UpdatePortA:
                        MOVF    RAMportA,w
                        MOVWF   PORTA
                        RETURN
;--------------------------------------------------------------------
UpdatePortB:
                        MOVF    RAMportB,w
                        MOVWF   PORTB
                        RETURN

;--------------------------------------------------------------------
IntHandle:
;                       CLRF    INTCON
; Saving PIC16 context

        movwf   WREG_TEMP       ; save WREG
        movf    STATUS,W        ; store STATUS in WREG
        clrf    STATUS          ; change to file register bank0
        movwf   STATUS_TEMP     ; save STATUS value
        movf    PCLATH,W        ; store PCLATH in WREG
        movwf   PCLATH_TEMP     ; save PCLATH value
        MOVF    FSR,W
        MOVWF   IntKeepFSR
        clrf    PCLATH          ; change to program memory page0
;
        clrf    STATUS          ; select bank 0
;        GOTO    CriticalError

        BCF     STATUS,Z
        bsf     STATUS,RP0      ; change to bank1 if RCIF set
        btfsc   PIE1 & 0x7F ,RCIE       ; test RCIE only if RCIF set
        GOTO    RX_IntHandle
IntHandle01C:
        clrf    STATUS          ; select bank 0
;        btfsc   PIR1,TXIF       ; test for TXIF transmit interrupt
;        bsf     STATUS,RP0      ; change to bank1 if TXIF set
;        btfsc   PIE1,TXIE       ; test TXIE only if TXIF set
;        call    PutTXData       ; if TXIF and TXIE set, do transmit

; Restore PIC16 context
        clrf    STATUS          ; select bank 0
        MOVF    IntKeepFSR,w
        MOVWF   FSR
        movf    PCLATH_TEMP,W   ; store saved PCLATH value in WREG
        movwf   PCLATH          ; restore PCLATH
        movf    STATUS_TEMP,W   ; store saved STATUS value in WREG
        movwf   STATUS          ; restore STATUS
        swapf   WREG_TEMP,F     ; prepare WREG to be restored
        swapf   WREG_TEMP,W     ; restore WREG keeping STATUS bits
        retfie                  ; return from interrupt
;                RETFIE
;--------------------------------------------------------------------
GetRX_Data:
                MOVF    RCREG,w
                RETURN

;--------------------------------------------------------------------
#include        "ser_hw02.asm"
#include        "delays.asm"
#include        "bcd_msc.asm"

;--------------------------------------------------------------------
CriticalError:
                        BSF     STATUS,RP0
                        BCF     PORTB,_TX       ; TRISB
                        BCF     STATUS,RP0

                        MOVLW   D'50'
                        MOVWF   LoopCounter
CriticalErrorLoop:
                        CLRWDT
                        BSF     PORTB,_TX
                        CALL    Delay100ms
                        CLRWDT
                        BCF     PORTB,_TX
                        CALL    Delay100ms
                        DECFSZ  LoopCounter,f
                        GOTO    CriticalErrorLoop
HaltLoop:
                        GOTO    HaltLoop        ; Wait WDT RESET
                        
#if 0
;--------------------------------------------------------------------
CriticalError:
                        CALL    SelectNone
; wait for WDT reset
                        CLRF    INTCON
HaltLoop:
                        GOTO    HaltLoop

#endif

;--------------------------------------------------------------------
PowerOnDelay:
                        MOVLW   0xFF
                        MOVWF   temp
PowerOnDelayLoop:
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        CLRWDT
                        DECFSZ  temp,f
                        GOTO    PowerOnDelayLoop
                        RETURN

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F628A
; turn off comparators
                                MOVLW   (1<<CM0)|(1<<CM1)|(1<<CM2)
                                MOVWF   CMCON
#endif
; Set Bank 0 (00h-7fh)
                        BCF     STATUS,RP1
                        BCF     STATUS,RP0
; Set Bank 1 (80h -ffh)
                        BSF     STATUS,RP0
                        MOVLW   _Init_A
                        MOVWF   PORTA   ; TRISA         ; Set data direction for PORTA
                        MOVLW   _Init_B
                        MOVWF   PORTB   ; TRISB         ; Set data direction for PORTB
                        BCF     STATUS,RP0

                        CLRF    PORTA           ;
                        CLRF    PORTB           ;
                        CLRF    RAMportA
                        CLRF    RAMportB
                        RETURN

                        END
