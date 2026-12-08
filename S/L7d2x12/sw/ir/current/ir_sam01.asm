; Date: 2003-0412 Rev. A
; <IR REMOTE CONTROL Decoder>
; CK-5314M & UK-103P
; Status: looks ok

; Schematics: N/A

; PIC12F629 or PIC12F675
#define PIC12F675       0

#define T_TX_INVERTED   0

#define CLOCK   D'4000000'
#define BAUDRATE D'1200'

#define DEBUG   0

#define IR_SINGLE       1
; 1: if a single keycode detected it is sent immediately, no wait for timeout
; 0: keycode is sent only after timeout (no IR signal)

;                       TITLE   ""

#if PIC12F675
                LIST P=12F675
#include <p12f675.inc>        ; processor specific variable definitions
; here is bandgap values (bits 12,13) - they should be read from the actual PIC
;       __CONFIG (0x01<<D'12')|0x1FF & _CP_OFF & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF
        __CONFIG  _CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_OFF
#else
                LIST P=12F629
#include <p12f629.inc>        ; processor specific variable definitions
; here is bandgap values (bits 12,13) - they should be read from the actual PIC
;       __CONFIG (0x01<<D'12')|0x1FF & _CP_OFF & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF
        __CONFIG  _CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _XT_OSC & _MCLRE_OFF
;        __CONFIG  _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _INTRC_OSC_NOCLKOUT & _MCLRE_OFF

#endif
                        INCLUDE "Ram.asm"
                        INCLUDE "Pins.asm"
                        INCLUDE "Const.asm"

;--------------------------------------------------------------------

                        ORG     0000h
                        CLRF    PCLATH          ; ensure page bits are cleared
                        GOTO    Start           ; 0001
                        NOP                     ; 0002
                        NOP                     ; 0003
                        GOTO    IntHandle       ; 0004

;--------------------------------------------------------------------
Start:
                        CALL    PowerOnInit
                        CALL    StartupDelay

                        CALL    PowerOnInit
#if 1
; fash LED on startup
                        CALL    RedLEDon
                        CALL    Delay200ms
                        CALL    Delay200ms
;                        CALL    AmberLEDon
                        CALL    Delay200ms
                        CALL    Delay200ms
                        CALL    RedLEDoff
                        CALL    Delay200ms
                        CALL    Delay200ms
;                        CALL    AmberLEDoff
                        CALL    Delay200ms
                        CALL    Delay200ms

                        CALL    RedLEDon
;                        CALL    AmberLEDon
                        CALL    Delay200ms
                        CALL    Delay200ms
                        CALL    Delay200ms
                        CALL    Delay200ms
                        CALL    RedLEDoff
;                        CALL    AmberLEDoff
#endif
                        CALL    DisableInterrupts
;--------------------------------------------------------------------
MainLoop:
                        CALL    GetIR_DataW
                        CALL    RedLEDon
                        CALL    SendChar
                       CALL    RedLEDoff
                        GOTO    MainLoop

;--------------------------------------------------------------------
GetIR_DataW:
                        CLRF    RX_CharsCount
                        CALL    GetIR_Data
                        BTFSC   STATUS,Z
                        GOTO    GetIR_DataW
; valid key
                        RETURN

;--------------------------------------------------------------------
Delay200ms:
                        MOVLW   D'20'
                        MOVWF   Offset
                        GOTO    StartupDelay01
;--------------------------------------------------------------------
; startup delay 500ms
StartupDelay:
                        MOVLW   D'50'
                        MOVWF   Offset
StartupDelay01:
                        CALL    Delay10ms
                        DECFSZ  Offset,f
                        GOTO    StartupDelay01
                        RETURN

;--------------------------------------------------------------------
IntHandle:
; Keep WREG and STATUS register
                        MOVWF   KeepW
                        SWAPF   STATUS,w
                        MOVWF   KeepSTATUS
; Disable Interrupts
                        CLRF    INTCON
; restore registers
                        SWAPF   KeepSTATUS,f
                        SWAPF   KeepSTATUS,w
                        MOVWF   STATUS
                        SWAPF   KeepW,f         ; restore WREG
                        SWAPF   KeepW,w
                        RETFIE

;--------------------------------------------------------------------
GetIR_DataRet:
; process final data
                        MOVLW   0x1                     ; expected characters in RX buffer
                        SUBWF   RX_CharsCount,w
                        BTFSS   STATUS,Z
                        GOTO    GetIR_DataRet01
                        MOVF    IR_KeyCode,w
                        GOTO    GetIR_DataRetFin
GetIR_DataRet01:
                        ANDLW   0x00    ; no data detected
GetIR_DataRetFin:
                        RETURN

;--------------------------------------------------------------------
VarInit:
; initialize variables
                        MOVLW   _WaitForStartL
                        MOVWF   State

#if _IR_DataBufferLength==4
                        CLRF    IR_DataBuffer+0
                        CLRF    IR_DataBuffer+1
                        CLRF    IR_DataBuffer+2
                        CLRF    IR_DataBuffer+3
#else
                        ERROR   "Need corrections"
#endif

                        RETURN

;--------------------------------------------------------------------
; Designed for IR Remote from SAMSUNG TV CK-5314M
; IR data contain 32 bits of data
; Out: W=valid key code (Z=0)
;      W=0 (Z=1) if no valid IR code detected
GetIR_Data:
                        CALL    VarInit
                        CALL    SetWaitIR_Timeout
                        CALL    ClearElapsedTime
#if IR_SINGLE
        BCF     Flag,_ValidIR_Code
#endif

#if 0
; LED initially off
                BCF     RAM_GPIO,_AmberLED
                MOVF    RAM_GPIO,w
                MOVWF   GPIO
#endif

; waiting for the first IR pulse
WaitFirstPulse:
                        CLRWDT

                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSC   STATUS,Z
                        GOTO    GetIR_DataRet   ; if timeout

                        BTFSC   GPIO,_IR_Data
                        GOTO    WaitFirstPulse

                        BSF     Flag,_LowLevel
                        GOTO    CountLowLevel

; This is level 1
;----------------- HIGH LEVEL ---------------
CountHighLevel0a:
                        CLRWDT
#if 0
                BSF     RAM_GPIO,_AmberLED
                MOVF    RAM_GPIO,w
                MOVWF   GPIO
#else
                        NOP
                        GOTO    $+1
#endif
                        GOTO    CountHighLevel0
CountHighLevel:
; $$$
; initialize counter
                        MOVLW   .1      ; initial value
                        MOVWF   IR_LengthCounterL
                        CLRF    IR_LengthCounterH
CountHighLevel0:
; one internal cycle is 30
; increment counter
                        INCFSZ  IR_LengthCounterL,f
                        GOTO    CountHighLevel1
                        INCF    IR_LengthCounterH,f
CountHighLevel1:
; check data for maximum allowable value
                        CALL    CounterCheck    ; 14 CLK
                        IORLW   0
                        BTFSS   STATUS,Z        ; overflow if Z
                        GOTO    CountHighLevel2
; Too long high-level pulse, it means the end of IR packet
                        GOTO    GetIR_Data

CountHighLevel2:
; check if pulse is finished
                        BTFSC   GPIO,_IR_Data
                        GOTO    CountHighLevel0a
; got low level - high-level pulse is finished
; insert data process routine here
                        CALL    ProcessIR_Data
#if IR_SINGLE
        BTFSS   Flag,_ValidIR_Code
        GOTO    CountLowLevel0s
; return code immediately
        MOVF    IR_KeyCode,w
        GOTO    GetIR_DataRetFin
CountLowLevel0s:
#endif
                        BSF     Flag,_LowLevel
                        GOTO    CountLowLevel

CountLowLevel0a:
                        CLRWDT
#if 0
                BCF     RAM_GPIO,_AmberLED
                MOVF    RAM_GPIO,w
                MOVWF   GPIO
#else
                        NOP
                        GOTO    $+1
#endif
                        GOTO    CountLowLevel0

;----------------- LOWER LEVEL ---------------
CountLowLevel:
; $$$
; initialize counter
                        MOVLW   .1      ; initial value
                        MOVWF   IR_LengthCounterL
                        CLRF    IR_LengthCounterH
CountLowLevel0:
                        INCFSZ  IR_LengthCounterL,f
                        GOTO    CountLowLevel1
                        INCF    IR_LengthCounterH,f
CountLowLevel1:
; check for maximum allowable value
                        CALL    CounterCheck    ; 14 CLK
                        IORLW   0
                        BTFSS   STATUS,Z        ; overflow if Z
                        GOTO    CountLowLevel2
; Too long low-level pulse, wait until it ends
WaitEndOfLowPulse:
                        CLRWDT
                        BTFSS   GPIO,_IR_Data
                        GOTO    WaitEndOfLowPulse

; overflow condition
; try from the beginning
                        GOTO    GetIR_Data
CountLowLevel2:
; check if low level is finished
                        BTFSS   GPIO,_IR_Data
                        GOTO    CountLowLevel0a
; got high level - low-level pulse is finished
; install process of data here
                        CALL    ProcessIR_Data
#if IR_SINGLE
        BTFSS   Flag,_ValidIR_Code
        GOTO    CountHighLevel0s
; return code immediately
        MOVF    IR_KeyCode,w
        GOTO    GetIR_DataRetFin
CountHighLevel0s:
#endif

                        BCF     Flag,_LowLevel
                        GOTO    CountHighLevel

;--------------------------------------------------------------------
ProcessIR_Data:
                        MOVLW   _NumberOfStates
                        SUBWF   State,w                 ; W:=State-nn
                        BTFSC   STATUS,C
                        GOTO    BranchError             ; C=0 if (-)
                        MOVF    State,w
                        MOVWF   Offset

                        MOVLW   LOW Branch_Table1               ;
                        ADDWF   Offset,f                ; Offset is [00..10h]
                        MOVLW   HIGH Branch_Table1
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    Offset,w                
                        MOVWF   PCL                     ; load computed offset in PCL
Branch_Table1:
_WaitForStartL          EQU     0x00
                        GOTO    WaitForStartL_State             ; 1
_WaitForStartH_SAMSUNG  EQU     0x01
                        GOTO    WaitForStartH_SAMSUNG_State             ; 2
_WaitForStartH_UK103P   EQU     0x02
                        GOTO    WaitForStartH_UK103P_State              ; 3
_GetCurrentBitSAMSUNG   EQU     0x03
                        GOTO    GetCurrentBitSAMSUNG_State              ; 4
_GetCurrentBitUK103P    EQU     0x04
                        GOTO    GetCurrentBitUK103P_State               ; 5
BranchTable1_End        EQU     $
_NumberOfStates         EQU     BranchTable1_End-Branch_Table1
BranchError:            
; System error
                        GOTO    CriticalError

;--------------------------------------------------------------------
WaitForStartL_State:
; try to detect start pulse of SAMSUMG remote control unit
                        BTFSS   Flag,_LowLevel
                        GOTO    WaitForStartL_StateRet
; check for valid range of start pulse
                        MOVLW   HIGH    _StartPulseLengthL0
                        MOVWF   CompareDataH
                        MOVLW   LOW     _StartPulseLengthL0
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSS   STATUS,Z
                        GOTO    WaitForStartL_StateU01          ; wrong length

                        MOVLW   HIGH    _StartPulseLengthL1
                        MOVWF   CompareDataH
                        MOVLW   LOW     _StartPulseLengthL1
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSC   STATUS,Z
                        GOTO    WaitForStartL_StateRetEr        ; wrong length
; tested ok so far
; 013A sample here
                        MOVLW   _WaitForStartH_SAMSUNG
                        MOVWF   State
WaitForStartL_StateRet:
                        RETURN
WaitForStartL_StateRetEr:
                        GOTO    VarInit

WaitForStartL_StateU01:
; try to detect starting pulse of UK 103 remote control unit
; check for valid range of start pulse
                        MOVLW   HIGH    _StartPulseLengthL0a
                        MOVWF   CompareDataH
                        MOVLW   LOW     _StartPulseLengthL0a
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSS   STATUS,Z
                        GOTO    WaitForStartL_StateRetEr        ; wrong length

                        MOVLW   HIGH    _StartPulseLengthL1a
                        MOVWF   CompareDataH
                        MOVLW   LOW     _StartPulseLengthL1a
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSC   STATUS,Z
                        GOTO    WaitForStartL_StateRetEr        ; wrong length
; 
; change state
                        MOVLW   _WaitForStartH_UK103P
                        MOVWF   State

                        GOTO    WaitForStartL_StateRet

;--------------------------------------------------------------------
WaitForStartH_SAMSUNG_State:
                        BTFSC   Flag,_LowLevel
                        GOTO    WaitForStartH_SAMSUNG_StateRet
WaitForStartH_SAMSUNG_State01:
; check for valid range of start pulse
                        MOVLW   HIGH    _StartPulseLengthH0
                        MOVWF   CompareDataH
                        MOVLW   LOW     _StartPulseLengthH0
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSS   STATUS,Z
                        GOTO    WaitForStartH_SAMSUNG_StateRetEr        ; wrong length

                        MOVLW   HIGH    _StartPulseLengthH1
                        MOVWF   CompareDataH
                        MOVLW   LOW     _StartPulseLengthH1
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSC   STATUS,Z
                        GOTO    WaitForStartH_SAMSUNG_StateRetEr        ; wrong length
;
; 011A sample here
                        MOVLW   _GetCurrentBitSAMSUNG
                        MOVWF   State
                        CLRF    IR_BitCounter
                        MOVLW   0x80
                        MOVWF   IR_BitMask
WaitForStartH_SAMSUNG_StateRet:
                        RETURN
WaitForStartH_SAMSUNG_StateRetEr:
                        GOTO    VarInit

;--------------------------------------------------------------------
WaitForStartH_UK103P_State:
                        BTFSC   Flag,_LowLevel
                        GOTO    WaitForStartH_UK103P_StateRet
WaitForStartH_UK103P_State01:
; check for valid range of start pulse
                        MOVLW   HIGH    _DataPulseLengthH0a
                        MOVWF   CompareDataH
                        MOVLW   LOW     _DataPulseLengthH0a
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSS   STATUS,Z
                        GOTO    WaitForStartH_UK103P_StateRetEr ; wrong length

                        MOVLW   HIGH    _DataPulseLengthH1a
                        MOVWF   CompareDataH
                        MOVLW   LOW     _DataPulseLengthH1a
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSC   STATUS,Z
                        GOTO    WaitForStartH_UK103P_StateRetEr ; wrong length
;
                        MOVLW   _GetCurrentBitUK103P
                        MOVWF   State
#if 1
                        MOVLW   0x6
                        MOVWF   IR_BitCounter
                        MOVLW   0x02
                        MOVWF   IR_BitMask
#else
                        CLRF    IR_BitCounter
                        MOVLW   0x80
                        MOVWF   IR_BitMask
#endif

WaitForStartH_UK103P_StateRet:
                        RETURN
WaitForStartH_UK103P_StateRetEr:
                        GOTO    VarInit

;--------------------------------------------------------------------
GetCurrentBitSAMSUNG_State:
                        BTFSS   Flag,_LowLevel
                        GOTO    GetCurrentBitSAMSUNG_StateHigh
; process SAMSUNG codes
; 0034h sample here
; check for valid range of data pulse (low level)
                        MOVLW   HIGH    _DataPulseLengthL0
                        MOVWF   CompareDataH
                        MOVLW   LOW     _DataPulseLengthL0
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSS   STATUS,Z
                        GOTO    GetCurrentBitSAMSUNG_StateRetEr ; wrong length

                        MOVLW   HIGH    _DataPulseLengthL1
                        MOVWF   CompareDataH
                        MOVLW   LOW     _DataPulseLengthL1
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSC   STATUS,Z
                        GOTO    GetCurrentBitSAMSUNG_StateRetEr ; wrong length
; tested ok so far
GetCurrentBitSAMSUNG_StateRet:
                        RETURN
GetCurrentBitSAMSUNG_StateRetEr:
                        GOTO    VarInit
GetCurrentBitSAMSUNG_StateHigh:
; check for valid range of data pulse (high level)
; check for 2 possible valid ranges
                        MOVLW   HIGH    _DataPulseLengthH0
                        MOVWF   CompareDataH
                        MOVLW   LOW     _DataPulseLengthH0
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSS   STATUS,Z
                        GOTO    GetCurrentBitSAMSUNG_StateHigh01        ; try the other possiblity

                        MOVLW   HIGH    _DataPulseLengthH1
                        MOVWF   CompareDataH
                        MOVLW   LOW     _DataPulseLengthH1
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSC   STATUS,Z
                        GOTO    GetCurrentBitSAMSUNG_StateRetEr ; wrong length
; length is ok - current bit is 1
; calculate address in buffer
                        RRF     IR_BitCounter,w
                        MOVWF   temp
                        RRF     temp,f
                        RRF     temp,f
                        MOVLW   0x03
                        ANDWF   temp,w
                        ADDLW   IR_DataBuffer
                        MOVWF   FSR
; update current bit
                        MOVF    IR_BitMask,w
                        IORWF   INDF,f
; 
GetCurrentBitSAMSUNG_StateHigh00:
                        BCF     STATUS,C
                        BTFSC   IR_BitMask,0
                        BSF     STATUS,C
                        RRF     IR_BitMask,f

                        INCF    IR_BitCounter,f
                        MOVLW   D'32'                   ; IR packet length in bits
                        SUBWF   IR_BitCounter,w
                        BTFSC   STATUS,Z
                        GOTO    ValidateDataSAMSUNG
                        GOTO    GetCurrentBitSAMSUNG_StateRet
GetCurrentBitSAMSUNG_StateHigh01:
                        MOVLW   HIGH    _DataPulseLengthL0
                        MOVWF   CompareDataH
                        MOVLW   LOW     _DataPulseLengthL0
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSS   STATUS,Z
                        GOTO    GetCurrentBitSAMSUNG_StateRetEr ; wrong length

                        MOVLW   HIGH    _DataPulseLengthL1
                        MOVWF   CompareDataH
                        MOVLW   LOW     _DataPulseLengthL1
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSC   STATUS,Z
                        GOTO    GetCurrentBitSAMSUNG_StateRetEr ; wrong length
; length is ok - current bit is 0
                        GOTO    GetCurrentBitSAMSUNG_StateHigh00

;--------------------------------------------------------------------
GetCurrentBitUK103P_State:
                        BTFSS   Flag,_LowLevel
                        GOTO    GetCurrentBitUK103P_StateHigh
; process UK103P codes
; check for valid range of data pulse (low level)
                        MOVLW   HIGH    _StartPulseLengthL0a
                        MOVWF   CompareDataH
                        MOVLW   LOW     _StartPulseLengthL0a
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSS   STATUS,Z
                        GOTO    GetCurrentBitUK103P_StateRetEr  ; wrong length

                        MOVLW   HIGH    _StartPulseLengthL1a
                        MOVWF   CompareDataH
                        MOVLW   LOW     _StartPulseLengthL1a
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSC   STATUS,Z
                        GOTO    GetCurrentBitUK103P_StateRetEr  ; wrong length
; tested ok so far
GetCurrentBitUK103P_StateRet:
                        RETURN
GetCurrentBitUK103P_StateRetEr:
                        GOTO    VarInit
GetCurrentBitUK103P_StateHigh:
; check for valid range of data pulse (high level)
; check for 2 possible valid ranges
                        MOVLW   HIGH    _DataPulseLengthH0a
                        MOVWF   CompareDataH
                        MOVLW   LOW     _DataPulseLengthH0a
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSS   STATUS,Z
                        GOTO    GetCurrentBitUK103P_StateHigh01 ; try the other possiblity

                        MOVLW   HIGH    _DataPulseLengthH1a
                        MOVWF   CompareDataH
                        MOVLW   LOW     _DataPulseLengthH1a
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSC   STATUS,Z
                        GOTO    GetCurrentBitUK103P_StateRetEr  ; wrong length
; length is ok - current bit is 1
; calculate address in buffer
                        RRF     IR_BitCounter,w
                        MOVWF   temp
                        RRF     temp,f
                        RRF     temp,f
                        MOVLW   0x03
                        ANDWF   temp,w
                        ADDLW   IR_DataBuffer
                        MOVWF   FSR
; update current bit
                        MOVF    IR_BitMask,w
                        IORWF   INDF,f
; 
GetCurrentBitUK103P_StateHigh00:
                        BCF     STATUS,C
                        BTFSC   IR_BitMask,0
                        BSF     STATUS,C
                        RRF     IR_BitMask,f

                        INCF    IR_BitCounter,f
                        MOVLW   0x6+D'10'                       ; IR packet length in bits, addind initial bit position
                        SUBWF   IR_BitCounter,w
                        BTFSC   STATUS,Z
                        GOTO    ValidateDataUK103P
                        GOTO    GetCurrentBitUK103P_StateRet
GetCurrentBitUK103P_StateHigh01:
                        MOVLW   HIGH    _DataPulseLengthL0a
                        MOVWF   CompareDataH
                        MOVLW   LOW     _DataPulseLengthL0a
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSS   STATUS,Z
                        GOTO    GetCurrentBitUK103P_StateRetEr  ; wrong length

                        MOVLW   HIGH    _DataPulseLengthL1a
                        MOVWF   CompareDataH
                        MOVLW   LOW     _DataPulseLengthL1a
                        MOVWF   CompareDataL
                        CALL    CheckIR_Range
                        BTFSC   STATUS,Z
                        GOTO    GetCurrentBitUK103P_StateRetEr  ; wrong length
; length is ok - current bit is 0
                        GOTO    GetCurrentBitUK103P_StateHigh00

;--------------------------------------------------------------------
IR_toDigitSAMSUNG:
; verify first 2 bytes
                        MOVLW   HIGH    _KeyPrefix
                        SUBWF   IR_DataBuffer+0,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigitErr
                        MOVLW   LOW     _KeyPrefix
                        SUBWF   IR_DataBuffer+1,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigitErr
; verify second 2 bytes
                        MOVLW   HIGH    _Key1
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit01
                        MOVLW   LOW     _Key1
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   '1'
IR_toDigit01:
                        MOVLW   HIGH    _Key2
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit02
                        MOVLW   LOW     _Key2
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   '2'
IR_toDigit02:
                        MOVLW   HIGH    _Key3
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit03
                        MOVLW   LOW     _Key3
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   '3'
IR_toDigit03:
                        MOVLW   HIGH    _Key4
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit04
                        MOVLW   LOW     _Key4
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   '4'
IR_toDigit04:
                        MOVLW   HIGH    _Key5
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit05
                        MOVLW   LOW     _Key5
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   '5'
IR_toDigit05:
                        MOVLW   HIGH    _Key6
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit06
                        MOVLW   LOW     _Key6
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   '6'
IR_toDigit06:
                        MOVLW   HIGH    _Key7
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit07
                        MOVLW   LOW     _Key7
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   '7'
IR_toDigit07:
                        MOVLW   HIGH    _Key8
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit08
                        MOVLW   LOW     _Key8
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   '8'
IR_toDigit08:
                        MOVLW   HIGH    _Key9
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit09
                        MOVLW   LOW     _Key9
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   '9'
IR_toDigit09:
                        MOVLW   HIGH    _Key0
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit10
                        MOVLW   LOW     _Key0
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   '0'
IR_toDigit10:
                        MOVLW   HIGH    _PowerKey
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit11
                        MOVLW   LOW     _PowerKey
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   _Power
IR_toDigit11:
                        MOVLW   HIGH    _MuteKey
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit12
                        MOVLW   LOW     _MuteKey
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   _Mute
IR_toDigit12:
                        MOVLW   HIGH    _VolumeUpKey
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit13
                        MOVLW   LOW     _VolumeUpKey
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   _VolumeUp
IR_toDigit13:
                        MOVLW   HIGH    _ChannelUpKey
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit14
                        MOVLW   LOW     _ChannelUpKey
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   _ChannelUp
IR_toDigit14:
                        MOVLW   HIGH    _VolumeDownKey
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit15
                        MOVLW   LOW     _VolumeDownKey
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   _VolumeDown
IR_toDigit15:
                        MOVLW   HIGH    _ChannelDownKey
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit16
                        MOVLW   LOW     _ChannelDownKey
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   _ChannelDown
IR_toDigit16:
                        MOVLW   HIGH    _ChannelPlus10_Key
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit17
                        MOVLW   LOW     _ChannelPlus10_Key
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   _ChannelPlus10
IR_toDigit17:
                        MOVLW   HIGH    _RecallKey
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit18
                        MOVLW   LOW     _RecallKey
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   _Recall
IR_toDigit18:
                        MOVLW   HIGH    _P_ModeKey
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit19
                        MOVLW   LOW     _P_ModeKey
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   _P_Mode
IR_toDigit19:
                        MOVLW   HIGH    _ModeDownKey
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit20
                        MOVLW   LOW     _ModeDownKey
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   _ModeDown
IR_toDigit20:
                        MOVLW   HIGH    _ModeUpKey
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit21
                        MOVLW   LOW     _ModeUpKey
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   _ModeUp
IR_toDigit21:
                        MOVLW   HIGH    _StdKey
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit22
                        MOVLW   LOW     _StdKey
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   _Std
IR_toDigit22:
                        MOVLW   HIGH    _SleepKey
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigit23
                        MOVLW   LOW     _SleepKey
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   _Sleep
IR_toDigit23:
                        MOVLW   HIGH    _TV_VideoKey
                        SUBWF   IR_DataBuffer+2,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigitErr
                        MOVLW   LOW     _TV_VideoKey
                        SUBWF   IR_DataBuffer+3,w
                        BTFSC   STATUS,Z
                        RETLW   _TV_Video
IR_toDigitErr:
                        RETLW   0xFF

;--------------------------------------------------------------------
IR_toDigitUK103P:
                        MOVLW   0x01
                        ANDWF   IR_DataBuffer+0,w
                        SUBLW   0x01
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigitUK103P_Err

                        MOVLW   _UK_PowerKey
                        SUBWF   IR_DataBuffer+1,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigitUK103P_01
                        RETLW   _Power
IR_toDigitUK103P_01:
                        MOVLW   _UK_MuteKey
                        SUBWF   IR_DataBuffer+1,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigitUK103P_02
                        RETLW   _Mute
IR_toDigitUK103P_02:
                        MOVLW   _UK_ChannelUpKey
                        SUBWF   IR_DataBuffer+1,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigitUK103P_03
                        RETLW   _ChannelUp
IR_toDigitUK103P_03:
                        MOVLW   _UK_ChannelDownKey
                        SUBWF   IR_DataBuffer+1,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigitUK103P_04
                        RETLW   _ChannelDown
IR_toDigitUK103P_04:
                        MOVLW   _UK_VolumeUpKey
                        SUBWF   IR_DataBuffer+1,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigitUK103P_05
                        RETLW   _VolumeUp
IR_toDigitUK103P_05:
                        MOVLW   _UK_VolumeDownKey
                        SUBWF   IR_DataBuffer+1,w
                        BTFSS   STATUS,Z
                        GOTO    IR_toDigitUK103P_06
                        RETLW   _VolumeDown
IR_toDigitUK103P_06:

IR_toDigitUK103P_Err:
                        RETLW   0xFF

;--------------------------------------------------------------------
ValidateDataSAMSUNG:
                        CALL    IR_toDigitSAMSUNG
                        MOVWF   IR_KeyCode
                        SUBLW   0xFF
                        BTFSC   STATUS,Z
                        GOTO    ValidateDataErr         ; it's not one of valid buttons
#if IR_SINGLE
        BSF     Flag,_ValidIR_Code
#endif
; 
                        MOVF    RX_CharsCount,w
                        BTFSS   STATUS,Z
                        GOTO    ValidateData01
; First character 
                        INCF    RX_CharsCount,f
                        MOVF    IR_KeyCode,w
                        GOTO    ValidateDataRet
ValidateData01:
; got extra characters - ignore them
ValidateData02:
                        MOVLW   0xFF    ; invalid value
                        MOVWF   RX_CharsCount
                        GOTO    ValidateDataErr

ValidateDataRet:
; $$$
ValidateDataErr:
                        MOVLW   _WaitForStartL
                        MOVWF   State
                        RETURN

;--------------------------------------------------------------------
ValidateDataUK103P:
; wait for IR to stop
                        CALL    SetClearIR_Timeout
                        CALL    ClearElapsedTime
; waiting for clear state
WC1:
                        CLRWDT
                        BTFSS   GPIO,_IR_Data
                        CALL    ClearElapsedTime

                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSC   STATUS,Z
                        GOTO    WC1_R   ; if timeout
                        GOTO    WC1
WC1_R:
                        CALL    IR_toDigitUK103P
                        MOVWF   IR_KeyCode
                        SUBLW   0xFF
                        BTFSC   STATUS,Z
                        GOTO    ValidateDataUK103P_Err          ; it's not one of valid buttons
#if IR_SINGLE
        BSF     Flag,_ValidIR_Code
#endif
; 
                        MOVF    RX_CharsCount,w
                        BTFSS   STATUS,Z
                        GOTO    ValidateDataUK103P_01
; First character 
                        INCF    RX_CharsCount,f
                        MOVF    IR_KeyCode,w
                        GOTO    ValidateDataUK103P_Ret
ValidateDataUK103P_01:
; got extra characters - ignore them
ValidateDataUK103P_02:
                        MOVLW   0xFF    ; invalid value
                        MOVWF   RX_CharsCount
                        GOTO    ValidateDataUK103P_Err

ValidateDataUK103P_Ret:
ValidateDataUK103P_Err:
                        MOVLW   _WaitForStartL
                        MOVWF   State
                        RETURN

;--------------------------------------------------------------------
; 14 clocks (including call)
CounterCheck:
; Compare higher bytes
                        MOVLW   HIGH _HighCountValue
                        SUBWF   IR_LengthCounterH,w             ;
                        BTFSS   STATUS,Z
                        GOTO    Cmpr_notz1
; Compare lower bytes
                        NOP
                        MOVLW   LOW _HighCountValue
                        SUBWF   IR_LengthCounterL,w             ;
Cmpr_notz:
                        BTFSS   STATUS,C                ;
                        GOTO    CC_Exit
                        NOP
; Counter is more or equal than max. value
                        RETLW   0                       ;
CC_Exit:
                        RETLW   1                       ;
Cmpr_notz1:
                        GOTO    Cmpr_notz

;--------------------------------------------------------------------
_WaitIR_Timeout         EQU     D'1000'         ;
_WaitIR_TimeoutG        EQU     D'0'            ; about 3 seconds
SetWaitIR_Timeout:
                        MOVLW   _WaitIR_TimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH    _WaitIR_Timeout
                        MOVWF   TimeoutH
                        MOVLW   LOW     _WaitIR_Timeout
                        MOVWF   TimeoutL
                        RETURN
;--------------------------------------------------------------------
_ClearIR_Timeout        EQU     D'5000'         ;
_ClearIR_TimeoutG       EQU     D'0'            ;
SetClearIR_Timeout:
                        MOVLW   _ClearIR_TimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH    _ClearIR_Timeout
                        MOVWF   TimeoutH
                        MOVLW   LOW     _ClearIR_Timeout
                        MOVWF   TimeoutL
                        RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearElapsedTime:
                        CLRF    ElapsedTimeG
                        CLRF    ElapsedTimeH
                        CLRF    ElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncElapsedTime:
                        INCFSZ  ElapsedTimeL,f
                        GOTO    IE0
                        INCFSZ  ElapsedTimeH,f
                        GOTO    IncElapsedTimeRet
                        INCF    ElapsedTimeG,f
                        RETURN
IE0:
                        GOTO    IncElapsedTimeRet
IncElapsedTimeRet:
                        RETURN

;--------------------------------------------------------------------
; 
CheckIR_Range:
                        MOVF    CompareDataH,w          ;
                        SUBWF   IR_LengthCounterH,w             ; W:=ElapsedTimeH-nn
                        BTFSS   STATUS,C
                        GOTO    TE_Exit01               ; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
                        BTFSS   STATUS,Z
                        GOTO    Timeout         ; ElapsedTimeH>SpecifiedTimeH
; Compare lower bytes
                        MOVF    CompareDataL,W          ;
                        SUBWF   IR_LengthCounterL,w             ;W:=ElapsedTimeL-nn
                        BTFSS   STATUS,C                ;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
                        GOTO    TE_Exit
                        GOTO    Timeout

;--------------------------------------------------------------------
; Fixed timing: 25 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    TimeoutG,w              ;
                        SUBWF   ElapsedTimeG,w          ; W:=ElapsedTimeG-nn
                        BTFSS   STATUS,C
                        GOTO    TE_ExitG                ; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
                        BTFSS   STATUS,Z
                        GOTO    TE_TimeoutG             ; ElapsedTimeH>SpecifiedTimeH
                        NOP
; Compare higher bytes
; 18 cycles (incl. CALL)
;TimeoutCheck:
                        MOVF    TimeoutH,w              ;
                        SUBWF   ElapsedTimeH,w          ; W:=ElapsedTimeH-nn
                        BTFSS   STATUS,C
                        GOTO    TE_Exit01               ; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
                        BTFSC   STATUS,Z
                        GOTO    CompareL
                        GOTO    Timeout01               ; ElapsedTimeH>SpecifiedTimeH
Timeout01:
                        GOTO    $+1
                        GOTO    Timeout
TE_TimeoutG:
                        GOTO    $+1
TE_ExitG:
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        NOP
TE_Exit01:
                        GOTO    $+1
                        GOTO    $+1
                        NOP
                        GOTO    TE_Exit
CompareL:
; Compare lower bytes
                        MOVF    TimeoutL,W              ;
                        SUBWF   ElapsedTimeL,w          ;W:=ElapsedTimeL-nn
                        BTFSS   STATUS,C                ;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
                        GOTO    TE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
Timeout:
                        NOP
                        ANDLW   0x00
                        RETURN                  ; Timeout has been reached
TE_Exit:
                        MOVLW   0x01
                        IORLW   0x00            ; Timeout hasn't been reached
                        RETURN

;--------------------------------------------------------------------
DisableInterrupts:
                        CLRF    INTCON
                        MOVF    INTCON,f
                        BTFSS   STATUS,Z
                        CLRF    INTCON
                        RETURN

;--------------------------------------------------------------------
;------- Update GPIO based on memory mirror cell ------------
UpdateGPIO:
                        MOVWF   RAM_GPIOtemp
                        MOVF    RAM_GPIO,w
                        MOVWF   GPIO
                        MOVF    RAM_GPIOtemp,w
                        RETURN

;--------------------------------------------------------------------
ReturnZero:
                        ANDLW   0x00    ; set zero flag
                        RETURN
                        
;--------------------------------------------------------------------
ReturnOne:
                        BCF             STATUS,Z
                        RETLW   0x01

;--------------------------------------------------------------------
CriticalError:
CriticalError00:
                        CLRWDT
                        CALL    RedLEDon
                        CALL    Delay200ms
                        CALL    RedLEDoff
                        CALL    Delay200ms
                        GOTO    CriticalError00
;                        GOTO    0x0000  ; RESET

;--------------------------------------------------------------------
Delay10ms:
                        CALL    Delay1ms
                        CALL    Delay1ms
                        CALL    Delay1ms
                        CALL    Delay1ms
                        CALL    Delay1ms
                        CALL    Delay1ms
                        CALL    Delay1ms
                        CALL    Delay1ms
                        CALL    Delay1ms
                        GOTO    Delay1ms

;--------------------------------------------------------------------
Delay1ms:
#if CLOCK==D'4000000'
; 1000 cycles
                        MOVLW   D'99'
                        MOVWF   DelayVal01
Delay1ms1:
                        CLRWDT
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        DECFSZ  DelayVal01,f
                        GOTO    Delay1ms1       ; *10
                        NOP

                        GOTO    $+1
                        GOTO    $+1
#else
        ERROR   "Need corrections"
#endif
                        RETURN

;--------------------------------------------------------------------
RS232_Delay2:
; delay full period of required frequency
; Period T=1000000/9600=104.166mks
#if CLOCK==D'4000000'
; OK
#else
        Error "Different Clock Speed"
#endif
#if BAUDRATE==D'9600'
; period == 208 commands ;
                        MOVLW   D'19'-D'11'
                        MOVWF   temp
RS232_Delay2_01:
                        GOTO    $+1     ; 2
                        GOTO    $+1     ; 2
                        GOTO    $+1     ; 2
                        NOP             ; 1
                        DECFSZ  temp,f  ; 3
                        GOTO    RS232_Delay2_01 ;
                        NOP             ;

                        GOTO    $+1

                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        RETURN
#else
#if BAUDRATE==D'1200'
; Period T=1000000/1200=833.333mks
; period == 1667 commands ;
                        MOVLW   D'81'
                        MOVWF   temp
RS232_Delay2_01:
                        GOTO    $+1     ; 2
                        GOTO    $+1     ; 2
                        GOTO    $+1     ; 2
                        NOP             ; 1
                        DECFSZ  temp,f  ; 3
                        GOTO    RS232_Delay2_01 ;
                        NOP             ;

                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        RETURN
#endif
#endif


;--------------------------------------------------------------------
; send char to serial port
SendChar:
; software implemented serial communications
                        MOVWF   TempChar        ; remember value
; assume that TX is 1 initially

; Send 'Start' bit
                        ANDLW   0x00
                        CALL    TX_Out_

                        MOVLW   0x01
                        ANDWF   TempChar,w
                        CALL    TX_Out_
                        MOVLW   0x02
                        ANDWF   TempChar,w
                        CALL    TX_Out_
                        MOVLW   0x04
                        ANDWF   TempChar,w
                        CALL    TX_Out_
                        MOVLW   0x08
                        ANDWF   TempChar,w
                        CALL    TX_Out_
                        MOVLW   0x10
                        ANDWF   TempChar,w
                        CALL    TX_Out_
                        MOVLW   0x20
                        ANDWF   TempChar,w
                        CALL    TX_Out_
                        MOVLW   0x40
                        ANDWF   TempChar,w
                        CALL    TX_Out_
                        MOVLW   0x80
                        ANDWF   TempChar,w
                        CALL    TX_Out_

; Send 'Stop' bit
                        CLRW
                        ADDLW   0x01
                        CALL    TX_Out_
; set TX back to 1
                        CLRW
                        ADDLW   0x01
                        CALL    TX_Out_

                        MOVF    TempChar,w
                        RETURN

;--------------------------------------------------------------------
TX_Out_:
#if T_TX_INVERTED
                        BTFSC   STATUS,Z                ; *
#else
                        BTFSS   STATUS,Z                ; *
#endif
                        GOTO    TX_OUT01_
                        NOP
                        BCF     RAM_GPIO,_TX1
                        MOVF    RAM_GPIO,w
                        MOVWF   GPIO
                        GOTO    RS232_Delay2
TX_OUT01_:              
                        BSF     RAM_GPIO,_TX1
                        MOVF    RAM_GPIO,w
                        MOVWF   GPIO
                        GOTO    RS232_Delay2

;--------------------------------------------------------------------
RedLEDon:
                        MOVWF   RAM_GPIOtemp
                        BSF     RAM_GPIO,_RedLED
                        MOVF    RAM_GPIO,w
                        MOVWF   GPIO
                        MOVF    RAM_GPIOtemp,w
                        RETURN
;--------------------------------------------------------------------
RedLEDoff:
                        MOVWF   RAM_GPIOtemp
                        BCF     RAM_GPIO,_RedLED
                        MOVF    RAM_GPIO,w
                        MOVWF   GPIO
                        MOVF    RAM_GPIOtemp,w
                        RETURN

#if 0
;--------------------------------------------------------------------
AmberLEDon:
                        MOVWF   RAM_GPIOtemp
                        BSF     RAM_GPIO,_AmberLED
                        MOVF    RAM_GPIO,w
                        MOVWF   GPIO
                        MOVF    RAM_GPIOtemp,w
                        RETURN
;--------------------------------------------------------------------
AmberLEDoff:
                        MOVWF   RAM_GPIOtemp
                        BCF     RAM_GPIO,_AmberLED
                        MOVF    RAM_GPIO,w
                        MOVWF   GPIO
                        MOVF    RAM_GPIOtemp,w
                        RETURN
#endif
;--------------------------------------------------------------------
PowerOnInit:
                        MOVLW   0x00
                        MOVWF   RAM_GPIO
#if T_TX_INVERTED
                        BCF     RAM_GPIO,_TX1
#else
                        BSF     RAM_GPIO,_TX1
#endif
                        MOVF    RAM_GPIO,w
                        MOVWF   GPIO

; turn off comparators (use digital I/O)
                        MOVLW   (1<<CM0)|(1<<CM1)|(1<<CM2)
                        MOVWF   CMCON

; Set Bank 1 (80h -ffh)
                        BSF     STATUS,RP0
#if PIC12F675
; set GPIO to digital operations
                        MOVLW   ((1<<ANS3)|(1<<ANS2)|(1<<ANS1)|(1<<ANS0))^0xFF
                        ANDWF   ANSEL,f
#endif
                        MOVLW   _Init_GPIO
                        MOVWF   GPIO    ;TRISIO         ; Set data direction for GPIO
                        BCF     STATUS,RP0
; set interrupt values
                        BCF     INTCON,GIE
                        CLRWDT
                        BSF     STATUS,RP0
                        MOVLW   (1<<NOT_GPPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<T0SE)
                        MOVWF   OPTION_REG & 0x7F       ; OPTION_REG
                        BCF     STATUS,RP0

; reset flag
                        CLRF    Flag
                        RETURN
;--------------------------------------------------------------------

;--------------------------------------------------------------------
                        ORG             0x3FF
                        RETLW   0xBC    ; place calibration value here
                        END

