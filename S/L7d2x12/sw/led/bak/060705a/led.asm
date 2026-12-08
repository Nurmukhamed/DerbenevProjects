; Date: 2006-0701
;------- Project 'S\L7d2x12 LED module' -------
; Status: initial

#define CLOCK   D'4000000'

#define PIC16F628A      1
#define DEBUG   0
#define TEST_MODE       0

#if CLOCK!=D'4000000'
        ERROR   "Unsupported clock value"
#endif

                        TITLE   "PROJECT"
                        LIST P=16F628A
#include <p16f628a.inc>        ; processor specific variable definitions
;       __CONFIG _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _LP_OSC & _MCLRE_ON & _LVP_OFF
        __CONFIG _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _INTOSC_OSC_CLKOUT & _MCLRE_ON & _LVP_OFF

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
Start:
                        CALL    PowerOnInit

                        CALL    VerifyIntEE_Checksum
                        BTFSS   STATUS,Z
                        CALL    SetDefaults

                        CALL    ReadDataFromEE

                        CALL    InitSerial

                        CALL    FlashModeCheckInit
                        CALL    ClearDisplay

                        CALL    ReadDataFromEE

;                        MOVLW   D'1'
;                        MOVWF    BrightnessLevel

                        BCF     LED_Flags,_EnableFlashH
                        BCF     LED_Flags,_EnableFlashL
                        BCF     LED_Flags,_ConfigMode
                        
#if TEST_MODE
                        GOTO    TestMode
#endif
                        CALL    RX_DataCheckInit
; enable interrupts
                        BSF     INTCON,GIE

;        MOVLW   0x55
;        CALL    PutByteToRX_Queue
;        MOVLW   0xAA
;        CALL    PutByteToRX_Queue
;        MOVLW   0x01
;        CALL    PutByteToRX_Queue
;        MOVLW   0xFF
;        CALL    PutByteToRX_Queue
;        MOVLW   0x23
;        CALL    PutByteToRX_Queue

                        GOTO    MainCycle
;--------------------------------------------------------------------
MainCycle:
                        CLRWDT
; brighthess delay
                        CALL    BrightnessDelayActive
                        CALL    RX_DataCheck
                        CALL    RX_TX

                        CLRWDT
                        CALL    BrightnessDelayPassive
                        CALL    RX_DataCheck
                        CALL    RX_TX

                        GOTO    MainCycle

;--------------------------------------------------------------------
_MaxBrightnessLevel     EQU     D'15'
_MinBrightnessLevel     EQU     D'1'
; in: BrightnessLevel: 1.._MaxBrightnessLevel
BrightnessDelayActive:
; range check
                        MOVLW   _MaxBrightnessLevel+1
                        SUBWF    BrightnessLevel,w
                        BTFSS   STATUS,C
                        GOTO    BrightnessDelayA00
; out of range - correct
                        MOVLW   _MaxBrightnessLevel
                        MOVWF   BrightnessLevel
                        GOTO    BrightnessDelayA00f
BrightnessDelayA00:
                        MOVLW   _MinBrightnessLevel
                        SUBWF    BrightnessLevel,w
                        BTFSC   STATUS,C
                        GOTO    BrightnessDelayA00f
; out of range - correct
                        MOVLW   _MinBrightnessLevel
                        MOVWF   BrightnessLevel
BrightnessDelayA00f:
; do delay depending on brightness
                        MOVF    BrightnessLevel,w
                        MOVWF   DelayValueH
; ON
                        CALL    FlashModeCheck
;                        BTFSS   LED_Flags,_FlashActive
                        CALL    SetDisplayF
;                        BTFSC   LED_Flags,_FlashActive
;                        CALL    ClearDisplay
BrightnessDelayA01:
                        MOVLW   D'50'
                        MOVWF   DelayValueL
BrightnessDelayA02:
                        CLRWDT
                        DECFSZ  DelayValueL,f
                        GOTO    BrightnessDelayA02
                        
                        DECFSZ  DelayValueH,f
                        GOTO    BrightnessDelayA01
                        RETURN

;--------------------------------------------------------------------
#include                "ser_hw02.asm"
#include                "eeprom.asm"
#include                "eei_map.asm"

;--------------------------------------------------------------------
FlashModeCheckInit:
                        CALL    PreloadFlashCounter
                        BCF     LED_Flags,_FlashActive
                        RETURN

;--------------------------------------------------------------------
; out: LED_Flags,_FlashActive
FlashModeCheck:
                        DECF    FlashCounter,f
                        BTFSS   STATUS,Z
                        GOTO    FlashModeCheckNone
FlashModeCheckOk:
; reload counter
                        CALL    PreloadFlashCounter
                        MOVLW   (1<<_FlashActive)
                        XORWF   LED_Flags,f
                        GOTO    FlashModeCheckRet
FlashModeCheckNone:
                        GOTO    FlashModeCheckRet
FlashModeCheckRet:
                        RETURN
;--------------------------------------------------------------------
PreloadFlashCounter:
                        MOVLW   D'30'
                        BTFSS   LED_Flags,_ConfigMode
                        MOVLW   D'100'
                        MOVWF   FlashCounter
                        RETURN

;--------------------------------------------------------------------
; OFF interval
BrightnessDelayPassive:
; range check
                        MOVLW   _MaxBrightnessLevel+1
                        SUBWF    BrightnessLevel,w
                        BTFSS   STATUS,C
                        GOTO    BrightnessDelayP00
; out of range - correct
                        MOVLW   _MaxBrightnessLevel
                        MOVWF   BrightnessLevel
                        GOTO    BrightnessDelayP00f
BrightnessDelayP00:
                        MOVLW   D'1'
                        SUBWF    BrightnessLevel,w
                        BTFSC   STATUS,C
                        GOTO    BrightnessDelayP00f
; out of range - correct
                        MOVLW   0x01
                        MOVWF   BrightnessLevel
BrightnessDelayP00f:
; do delay depending on brightness
                        MOVF    BrightnessLevel,w
                        SUBLW   _MaxBrightnessLevel+1
                        MOVWF   DelayValueH
; OFF
                        CALL    ClearDisplay

BrightnessDelayP01:
                        MOVLW   D'50'
                        MOVWF   DelayValueL
BrightnessDelayP02:
                        CLRWDT
                        DECFSZ  DelayValueL,f
                        GOTO    BrightnessDelayP02
                        
                        DECFSZ  DelayValueH,f
                        GOTO    BrightnessDelayP01
                        RETURN
;--------------------------------------------------------------------
TestMode:
#if 0
                        CLRF    TestValueH
TestMode00r:
                        CLRWDT
                        MOVF    TestValueH,w
                        CALL    WriteSeg
                        CALL    LatchLow
                        INCF    TestValueH,f
                        GOTO    TestMode00r
#endif

                        MOVLW   0x00
                        MOVWF   DataToDisplay
TestMode00:
                        MOVLW   0x02
                        MOVWF   TestValueH
                        MOVLW   0xFF
                        MOVWF   TestValueL
TestMode01:
                        CLRWDT
; brighthess delay
                        CALL    BrightnessDelayActive

                        CLRWDT
                        CALL    BrightnessDelayPassive

                        DECF    TestValueL,f
                        BTFSS   STATUS,Z
                        GOTO    TestMode02
                        DECF    TestValueH,f
                        BTFSS   STATUS,Z
                        GOTO    TestMode02
; timeout
; prepare next test value
                        INCF    DataToDisplay,f
                        MOVLW   0x0F
                        ANDWF   DataToDisplay,f
                        INCF    DataToDisplay,w
                        ANDLW   0x0F
                        MOVWF   temp
                        SWAPF   temp,w
                        IORWF   DataToDisplay,f
                        
                        GOTO    TestMode00
TestMode02:
                        GOTO    TestMode01

;--------------------------------------------------------------------
Test1:
                        MOVLW   0x00
                        MOVWF   TestData
Test1_Loop:
                        CALL    RX_DataCheck
                        MOVF    TestData,w
                        CALL    WriteSeg
                        CALL    LatchHigh
                        CALL    LatchLow
                        INCF    TestData,f
                        GOTO    Test1_Loop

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
; in: DataToDisplay
; ON
SetDisplay:
; high
                        SWAPF   DataToDisplay,w
                        ANDLW   0x0F
                        CALL    GetLED_Digit
                        CALL    WriteSeg
                        CALL    LatchHigh
                        CLRWDT
; low
                        MOVF    DataToDisplay,w
                        ANDLW   0x0F
                        CALL    GetLED_Digit
                        CALL    WriteSeg
                        CALL    LatchLow
                        RETURN

;--------------------------------------------------------------------
; in: DataToDisplay
; ON/Off depending on LED_Flags:_EnableFlashH,_EnableFlashL, _FlashActive
SetDisplayF:
; high
                        SWAPF   DataToDisplay,w
                        ANDLW   0x0F
                        BTFSS   LED_Flags,_EnableFlashH
                        GOTO    SetDisplayF01H
                        BTFSS   LED_Flags,_FlashActive
                        GOTO    SetDisplayF01H
                        MOVLW   _SpaceSign
SetDisplayF01H:
                        CALL    GetLED_Digit
                        CALL    WriteSeg
                        CALL    LatchHigh
                        CLRWDT
; low
                        MOVF    DataToDisplay,w
                        ANDLW   0x0F
                        BTFSS   LED_Flags,_EnableFlashL
                        GOTO    SetDisplayF01L
                        BTFSS   LED_Flags,_FlashActive
                        GOTO    SetDisplayF01L
                        MOVLW   _SpaceSign
SetDisplayF01L:
                        CALL    GetLED_Digit
                        CALL    WriteSeg
                        CALL    LatchLow
                        RETURN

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
RX_DataCheckInit:
                        CALL    SetInitState
                        RETURN

;--------------------------------------------------------------------
; in: W=current data from RX
RX_DataCheck:
                        CALL    CheckRX_QeueStatusEmpty
                        BTFSC   STATUS,Z
                        RETURN
                        CALL    GetByteFromRX_Queue
                        MOVWF   CurrentData
                        CALL    PutByteToTX_Queue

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
_WaitForPrefix01        EQU     ($-Branch_Table1)       ; 0x01
                        GOTO    WaitForPrefix01         ; 1
_WaitForPrefix02        EQU     ($-Branch_Table1)
                        GOTO    WaitForPrefix02
_WaitForCommand         EQU     ($-Branch_Table1)
                        GOTO    WaitForCommand
_CMD_0x01_WaitTarget    EQU     ($-Branch_Table1)
                        GOTO    CMD_0x01_WaitTarget
_CMD_0x30_WaitTarget    EQU     ($-Branch_Table1)
                        GOTO    CMD_0x30_WaitTarget
_CMD_0x31_WaitTarget    EQU     ($-Branch_Table1)
                        GOTO    CMD_0x31_WaitTarget
_CMD_0x80_WaitTarget    EQU     ($-Branch_Table1)
                        GOTO    CMD_0x80_WaitTarget
_CMD_0x80_WaitNewTarget EQU     ($-Branch_Table1)
                        GOTO    CMD_0x80_WaitNewTarget
_CMD_0x01_WaitData      EQU     ($-Branch_Table1)
                        GOTO    CMD_0x01_WaitData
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
SetInitState:
                        GOTO    InitState
;--------------------------------------------------------------------
InitState:
                        MOVLW   _WaitForPrefix01
                        CALL    SetState
                        RETURN

;--------------------------------------------------------------------
WaitForPrefix01:
                        MOVLW   0x55
                        SUBWF   CurrentData,w
                        BTFSS   STATUS,Z
                        GOTO    WaitForPrefix01_Ret
; 0x55 detected - change state
                        MOVLW   _WaitForPrefix02
                        CALL    SetState
                        GOTO    WaitForPrefix01_Ret
WaitForPrefix01_Ret:
                        RETURN

;--------------------------------------------------------------------
WaitForPrefix02:
                        MOVLW   0xAA
                        SUBWF   CurrentData,w
                        BTFSS   STATUS,Z
                        GOTO    WaitForPrefix02_Ret
; 0xAA detected - change state
                        MOVLW   _WaitForCommand
                        CALL    SetState
                        GOTO    WaitForPrefix02_Ret
WaitForPrefix02_Ret:
                        RETURN

;--------------------------------------------------------------------
; Command list:
_CMD_0x01               EQU     0x01
_CMD_0x30               EQU     0x30
_CMD_0x31               EQU     0x31
_CMD_0x80               EQU     0x80

;--------------------------------------------------------------------
WaitForCommand:
                        MOVLW   _CMD_0x01
                        SUBWF   CurrentData,w
                        BTFSS   STATUS,Z
                        GOTO    WaitForCommand01
; 
                        MOVLW   _CMD_0x01_WaitTarget
                        CALL    SetState
                        GOTO    WaitForCommandRet
WaitForCommand01:
                        MOVLW   _CMD_0x30
                        SUBWF   CurrentData,w
                        BTFSS   STATUS,Z
                        GOTO    WaitForCommand02
; 
                        MOVLW  _CMD_0x30_WaitTarget
                        CALL    SetState
                        GOTO    WaitForCommandRet
WaitForCommand02:
                        MOVLW   _CMD_0x31
                        SUBWF   CurrentData,w
                        BTFSS   STATUS,Z
                        GOTO    WaitForCommand03
; 
                        MOVLW   _CMD_0x31_WaitTarget
                        CALL    SetState
                        GOTO    WaitForCommandRet
WaitForCommand03:
                        MOVLW   _CMD_0x80
                        SUBWF   CurrentData,w
                        BTFSS   STATUS,Z
                        GOTO    WaitForCommand04
; 
                        MOVLW   _CMD_0x80_WaitTarget
                        CALL    SetState
                        GOTO    WaitForCommandRet
WaitForCommand04:
                        GOTO    WaitForCommandRet
                        
; 0x55 detected - change state
                        MOVLW   _WaitForPrefix01
                        CALL    SetState
                        GOTO    WaitForCommandRet
WaitForCommandRet:
                        RETURN

;--------------------------------------------------------------------
CMD_0x01_WaitTarget:
                        MOVF    CurrentData,w
                        MOVWF   RD_DeviceID
; change state
                        MOVLW   _CMD_0x01_WaitData
                        CALL    SetState
                        GOTO    CMD_0x01_WaitTargetRet
CMD_0x01_WaitTargetRet:
                        RETURN

;--------------------------------------------------------------------
CMD_0x01_WaitData:
                        MOVF    CurrentData,w
                        MOVWF   RD_DataToDisplay
; Check Device ID
                        CALL    VerifyTarget
                        BTFSS   STATUS,Z
                        GOTO    CMD_0x01_WaitData01
; compare successful, write data to display and to EEPROm
                        MOVF    RD_DataToDisplay,w
                        MOVWF   DataToDisplay
                        CALL    WriteDataToDisplayToEE
                        CALL    SetDisplay
                        GOTO    CMD_0x01_WaitData01
CMD_0x01_WaitData01:
; change state
                        MOVLW   _WaitForPrefix01
                        CALL    SetState
                        GOTO    CMD_0x01_WaitDataRet
CMD_0x01_WaitDataRet:
                        RETURN

;--------------------------------------------------------------------
CMD_0x30_WaitTarget:
                        MOVF    CurrentData,w
                        MOVWF   RD_DeviceID
; Check Device ID
                        CALL    VerifyTarget
                        BTFSS   STATUS,Z
                        GOTO    CMD_0x30_WaitTargetRet
; compare successful
                        BSF     LED_Flags,_EnableFlashL
; change state
                        MOVLW   _WaitForPrefix01
                        CALL    SetState
                        GOTO    CMD_0x30_WaitTargetRet
CMD_0x30_WaitTargetRet:
                        RETURN

;--------------------------------------------------------------------
CMD_0x31_WaitTarget:
                        MOVF    CurrentData,w
                        MOVWF   RD_DeviceID
; Check Device ID
                        CALL    VerifyTarget
                        BTFSS   STATUS,Z
                        GOTO    CMD_0x31_WaitTargetRet
; compare successful
                        BSF     LED_Flags,_EnableFlashH
; change state
                        MOVLW   _WaitForPrefix01
                        CALL    SetState
                        GOTO    CMD_0x31_WaitTargetRet
CMD_0x31_WaitTargetRet:
                        RETURN

;--------------------------------------------------------------------
CMD_0x80_WaitTarget:
                        MOVF    CurrentData,w
                        MOVWF   RD_DeviceID
; should be 0xFF
                        MOVLW   0xFF
                        SUBWF   RD_DeviceID,w

                        MOVLW   _CMD_0x80_WaitNewTarget
                        BTFSS   STATUS,Z
                        MOVLW   _WaitForPrefix01
; change state
                        CALL    SetState
                        GOTO    CMD_0x80_WaitTargetRet
CMD_0x80_WaitTargetRet:
                        RETURN

;--------------------------------------------------------------------
CMD_0x80_WaitNewTarget:
                        MOVF    CurrentData,w
                        MOVWF   RD_DeviceID
; should be 0xFF
                        MOVLW   0xFF
                        SUBWF   RD_DeviceID,w
; change state
                        MOVLW   _CMD_0x80_WaitNewTarget
                        BTFSS   STATUS,Z
                        MOVLW   _WaitForPrefix01
                        CALL    SetState
                        GOTO    CMD_0x80_WaitNewTargetRet
CMD_0x80_WaitNewTargetRet:
                        RETURN

;--------------------------------------------------------------------
WriteDataToDisplayToEE:
                        MOVLW   _EEi_DeviceBrightness
                        MOVWF   EE_Address
                        MOVLW   _MinBrightnessLevel
                        CALL    IntEE_Write

                        RETURN

;--------------------------------------------------------------------
; in: RD_DeviceID
WriteNewDeviceID_ToEE:
                        MOVLW   _EEi_DeviceID
                        MOVWF   EE_Address
                        MOVF    RD_DeviceID,w
                        CALL    IntEE_Write

                        RETURN

#if 0
;--------------------------------------------------------------------
                        CALL    RX_TX
                        CALL    CheckRX_QeueStatusEmpty
                        BTFSC   STATUS,Z
                        GOTO    RX_DataCheckRet
                        CALL    GetByteFromRX_Queue
; Process command/data here
                        MOVWF   TempChar
                        MOVF    TempChar,w
                        SUBLW   _ModeUp
                        BTFSS   STATUS,Z
                        GOTO    RX_DataCheck02
; 
                        BSF     LED_Flags,_EnableFlashH
                        BSF     LED_Flags,_EnableFlashL
                        GOTO    RX_DataCheckRet
RX_DataCheck02:
                        MOVF    TempChar,w
                        SUBLW   _ModeDown
                        BTFSS   STATUS,Z
                        GOTO    RX_DataCheck03
; 
                        BCF     LED_Flags,_EnableFlashH
                        BCF     LED_Flags,_EnableFlashL
                        GOTO    RX_DataCheckRet
RX_DataCheck03:
                        MOVF    TempChar,w
                        SUBLW   _VolumeUp
                        BTFSS   STATUS,Z
                        GOTO    RX_DataCheck04
; 
                        CALL    IncreaseBrightness
                        GOTO    RX_DataCheckRet
RX_DataCheck04:
                        MOVF    TempChar,w
                        SUBLW   _VolumeDown
                        BTFSS   STATUS,Z
                        GOTO    RX_DataCheck05
; 
                        CALL    DecreaseBrightness
                        GOTO    RX_DataCheckRet
RX_DataCheck05:
                        MOVF    TempChar,w
                        SUBLW   _P_Mode
                        BTFSS   STATUS,Z
                        GOTO    RX_DataCheck06
; 
                        MOVLW   (1<<_ConfigMode)
                        XORWF   LED_Flags,f
                        GOTO    RX_DataCheckRet
RX_DataCheck06:

                        GOTO    RX_DataCheckRet
RX_DataCheckRet:
                        RETURN

#endif

;--------------------------------------------------------------------
; in: MyDeviceID, RD_DeviceID
; out: zero flag is set if verified OK
VerifyTarget:
; check for ANY deviceID
                        INCF    RD_DeviceID,w
                        BTFSC   STATUS,Z
                        GOTO    VerifyTargetRetZ
; compare DeviceID
                        MOVF    MyDeviceID,w
                        SUBWF   RD_DeviceID,w
                        BTFSC   STATUS,Z
                        GOTO    VerifyTargetRetZ
VerifyTargetRetNZ:
                        BCF     STATUS,Z
                        RETLW   0xFF
VerifyTargetRetZ:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
Test:
                        CLRF    DataToDisplay
                        CALL    SelectNone
TestLoop:
                        CLRWDT
; high
                        SWAPF   DataToDisplay,w
                        ANDLW   0x0F
                        CALL    GetLED_Digit
                        CALL    WriteSeg
                        CALL    LatchHigh
; low
                        MOVF    DataToDisplay,w
                        ANDLW   0x0F
                        CALL    GetLED_Digit
                        CALL    WriteSeg
                        CALL    LatchLow
                        GOTO    TestLoop

;--------------------------------------------------------------------
ClearDisplay:
                        
                        MOVLW   _SpaceSign
                        CALL    GetLED_Digit
                        CALL    WriteSeg
                        CALL    LatchHigh
                        CALL    LatchLow
                        CALL    SelectNone
                        RETURN
;--------------------------------------------------------------------
LatchHigh:
                        BCF     RAMportA,_SelectL
                        BSF     RAMportA,_SelectH
                        CALL    UpdatePortA
                        BCF     RAMportA,_SelectH
                        GOTO    UpdatePortA
;--------------------------------------------------------------------
LatchLow:
                        BCF     RAMportA,_SelectH
                        BSF     RAMportA,_SelectL
                        CALL    UpdatePortA
                        BCF     RAMportA,_SelectL
                        GOTO    UpdatePortA
;--------------------------------------------------------------------
SelectHigh:
                        BCF     RAMportA,_SelectL
                        BSF     RAMportA,_SelectH
                        GOTO    UpdatePortA
;--------------------------------------------------------------------
SelectLow:
                        BCF     RAMportA,_SelectH
                        BSF     RAMportA,_SelectL
                        GOTO    UpdatePortA
;--------------------------------------------------------------------
SelectNone:
                        BCF     RAMportA,_SelectL
                        BCF     RAMportA,_SelectH
                        GOTO    UpdatePortA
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
; prepare data for writing to latch
; in: WREG=LED code
WriteSeg:
                        MOVWF   temp
; 0
                        BCF     RAMportA,_RG_Data0
                        BTFSC   temp,0
                        BSF     RAMportA,_RG_Data0
; 1
                        BCF     RAMportA,_RG_Data1
                        BTFSC   temp,1
                        BSF     RAMportA,_RG_Data1
; 2
                        BCF     RAMportA,_RG_Data2
                        BTFSC   temp,2
                        BSF     RAMportA,_RG_Data2
; 3
                        BCF     RAMportB,_RG_Data3
                        BTFSC   temp,3
                        BSF     RAMportB,_RG_Data3
; 4
                        BCF     RAMportB,_RG_Data4
                        BTFSC   temp,4
                        BSF     RAMportB,_RG_Data4
; 5
                        BCF     RAMportB,_RG_Data5
                        BTFSC   temp,5
                        BSF     RAMportB,_RG_Data5
; 6
                        BCF     RAMportB,_RG_Data6
                        BTFSC   temp,6
                        BSF     RAMportB,_RG_Data6
; 7
                        BCF     RAMportB,_RG_Data7
                        BTFSC   temp,7
                        BSF     RAMportB,_RG_Data7

                        CALL    UpdatePortA
                        CALL    UpdatePortB
                        RETURN

;--------------------------------------------------------------------
#include        "led7seg.asm"

;--------------------------------------------------------------------
; out: zero flag is set if OK
VerifyIntEE_Checksum:
                        CALL    IntEE_Init

                        MOVLW   _EEi_ChecksumH
                        MOVWF   EE_Address

                        CALL    IntEE_Read
                        SUBLW   HIGH    _EEi_ChecksumValue
                        BTFSS   STATUS,Z
                        GOTO    VerifyIntEE_ChecksumErr


                        MOVLW   _EEi_ChecksumL
                        MOVWF   EE_Address

                        CALL    IntEE_Read
                        SUBLW   LOW    _EEi_ChecksumValue
                        BTFSS   STATUS,Z
                        GOTO    VerifyIntEE_ChecksumErr
;VerifyEE_ChecksumOk:
                        BSF     STATUS,Z
                        RETLW   0x00
VerifyIntEE_ChecksumErr:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
SetDefaults:
; set DeviceID to 0x01
                        MOVLW   _EEi_DeviceID
                        MOVWF   EE_Address
                        MOVLW   0x01
                        CALL    IntEE_Write

; set DeviceData to 0x00 (BCD)
                        MOVLW   _EEi_DeviceData
                        MOVWF   EE_Address
                        MOVLW   0x00
                        CALL    IntEE_Write

; set DeviceFlags to 0x00
                        MOVLW   _EEi_DeviceFlags
                        MOVWF   EE_Address
                        MOVLW   0x00
                        CALL    IntEE_Write

; set brightness to _MinBrightnessLevel
                        MOVLW   _EEi_DeviceBrightness
                        MOVWF   EE_Address
                        MOVLW   _MinBrightnessLevel
                        CALL    IntEE_Write

; update checksum
                        MOVLW   _EEi_ChecksumH
                        MOVWF   EE_Address
                        MOVLW   HIGH    _EEi_ChecksumValue
                        CALL    IntEE_Write

                        MOVLW   _EEi_ChecksumL
                        MOVWF   EE_Address
                        MOVLW   LOW     _EEi_ChecksumValue
                        CALL    IntEE_Write

                        RETURN
;--------------------------------------------------------------------
ReadDataFromEE:
; read device ID
                        MOVLW   _EEi_DeviceID
                        MOVWF   EE_Address
                        MOVLW   0x00
                        CALL    IntEE_Read
                        MOVWF   MyDeviceID
; read device data
                        MOVLW   _EEi_DeviceData
                        MOVWF   EE_Address
                        MOVLW   0x00
                        CALL    IntEE_Read
                        MOVWF   DataToDisplay
; read device flags
                        MOVLW   _EEi_DeviceFlags
                        MOVWF   EE_Address
                        MOVLW   0x00
                        CALL    IntEE_Read
;                        MOVWF   LED_Flags
; read brightness
                        MOVLW   _EEi_DeviceBrightness
                        MOVWF   EE_Address
                        MOVLW   0x00
                        CALL    IntEE_Read
                        MOVWF   BrightnessLevel

                        RETURN

;--------------------------------------------------------------------
CriticalError:
                        CALL    SelectNone
; wait for WDT reset
                        CLRF    INTCON
HaltLoop:
                        GOTO    HaltLoop

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
                        BCF     STATUS,RP1
                        BCF     STATUS,RP0
#if PIC16F628A
                        CLRF    PORTA
                        CLRF    PORTB
; turn off comparators
                        MOVLW   (1<<CM0)|(1<<CM1)|(1<<CM2)
                        MOVWF   CMCON
#endif
; Set Bank 1 (80h -ffh)
                        BSF     STATUS,RP0
                        MOVLW   _Init_A
                        MOVWF   PORTA   ; TRISA         ; Set data direction for PORTA
                        MOVLW   _Init_B
                        MOVWF   PORTB   ; TRISB         ; Set data direction for PORTB
                        BCF     STATUS,RP0

                        CLRF    RAMportA
                        CLRF    RAMportB
                        RETURN

                        END
