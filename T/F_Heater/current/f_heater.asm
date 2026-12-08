; Date: 2005-1127A
;------- Project 'F_Heater' -------
; Status: OK

#define CLOCK   D'4000000'
#define PIC16F870       1
#define DEBUG   0


                        TITLE   "PROJECT"

                        LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
        __CONFIG _CP_ALL & _XT_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

#include                "ram.asm"
#include                "pins.asm"
#include                "const.asm"

                        ORG     0000h

                        GOTO    Start           ; 0000
                        NOP                     ; 0001
                        NOP                     ; 0002
                        NOP                     ; 0003
                        GOTO    IntHandle       ; 0004

;--------------------------------------------------------------------
Start:
                        CALL    PowerOnInit

                        CALL    DieselFuelOff
                        CALL    OilFuelOff

                        CALL    StartupDelay

;--------------------------------------------------------------------
; turn LEDs off
                        CALL    SelectNone
; initialize
                        CALL    InitButton0

                        CALL    ReadConfigFromEE
; 
                        CALL    LED_Init
                        CALL    SetScreenToMinus

                        CALL    StartupDelay

#if 0
; in:  ADC_DataH,  ADC_DataL
; out: TempDigit2, TempDigit1, TempDigit0 - temperature LED data
_TTT    EQU     D'500'+D'265'+D'3'+D'3'
        MOVLW   HIGH    _TTT
        MOVWF   ADC_DataH
        MOVLW   LOW     _TTT
        MOVWF   ADC_DataL
        CALL    CalculateTemperature

        MOVLW   0x23
        CALL    CriticalError
#endif
                        CALL    InitButton0
                        CALL    EnableInterrupts
                        CALL    MainProcessInit
                        CALL    GetADC_A0_Init
;--------------------------------------------------------------------
MainCycle:
                        CLRWDT
                        CALL    CheckButton0

                        CALL    MainProcess
; select analog source 0

                        CALL    GetADC_A0
                        BTFSS   Flag,_ADC_Done
                        GOTO    MainCycle02
; check overflow condition
                        BTFSS   Flag,_ADC_Overflow
                        GOTO    MainCycle01
; Display '---'
                        CALL    GetSym_Minus
                        MOVWF   TempDigit0
                        MOVWF   TempDigit1
                        MOVWF   TempDigit2
                        GOTO    MainCycle
MainCycle01:
                        CALL    CalculateResultV
#if 1
                CALL    CalculateTemperature
#endif
; reset ADC process
                        CALL    GetADC_A0_Init
MainCycle02:
                        GOTO    MainCycle
;--------------------------------------------------------------------
; copies TempDigit0,1,2 to LED_Digit0,1,2
DisplayTemperature:
#if 1
; copy result to screen area
                        BCF     INTCON,GIE              ; Disable interrupts
                        MOVF    TempDigit0,W
                        MOVWF   LED_Digit0
                        MOVF    TempDigit1,W
                        MOVWF   LED_Digit1
                        MOVF    TempDigit2,W
                        MOVWF   LED_Digit2
                        BSF     INTCON,GIE              ; Enable interrupts
#else
; Display ADC (hex)
                        MOVF    ResultH,w
                        ANDLW   0x0F
;        MOVLW   0x03
                        CALL    GetLED_Digit
                        MOVWF   TempDigit2
                        SWAPF   ResultL,w
;        MOVLW   0x02
                        ANDLW   0x0F
                        CALL    GetLED_Digit
                        MOVWF   TempDigit1
                        MOVF    ResultL,w
                        ANDLW   0x0F
;        MOVLW   0x01
                        CALL    GetLED_Digit
                        MOVWF   TempDigit0
; copy result to screen area
                        BCF     INTCON,GIE              ; Disable interrupts
                        MOVF    TempDigit0,W
                        MOVWF   LED_Digit0
                        MOVF    TempDigit1,W
                        MOVWF   LED_Digit1
                        MOVF    TempDigit2,W
                        MOVWF   LED_Digit2
                        BSF     INTCON,GIE              ; Enable interrupts
#endif
                        RETURN

;--------------------------------------------------------------------
SetScreenToMinus:
; set screen "---"
                        CALL    GetSym_Minus
                        MOVWF   LED_Digit0
                        MOVWF   LED_Digit1
                        MOVWF   LED_Digit2
                        RETURN
;--------------------------------------------------------------------
#include        "mainproc.asm"
;--------------------------------------------------------------------
#include        "bin2bcd.asm"
#include        "led7seg.asm"
#include        "refresh.asm"
#include        "eeprom.asm"
#include        "timing.asm"
#include        "bcd_msc.asm"
;--------------------------------------------------------------------
;#include        "mul16x16.asm"
;--------------------------------------------------------------------
#include        "butt_one.asm"
;--------------------------------------------------------------------
; in:  ResultH,  ResultL
; out: TempDigit2, TempDigit1, TempDigit0 - temperature LED data
CalculateTemperature:
; assume that the power voltage of temperature sensor is 5V
; check ADC range validity
_ADC_BatteryTempMin             EQU     D'381'-1        ; D'381'-1
                                MOVLW   HIGH    _ADC_BatteryTempMin
                                SUBWF   ResultH,w
                                BTFSS   STATUS,Z
                                GOTO    BATTERY_CalculateDataC01
                                MOVLW   LOW     _ADC_BatteryTempMin
                                SUBWF   ResultL,w
BATTERY_CalculateDataC01:
                                BTFSS   STATUS,C
                                GOTO    BATTERY_CalculateDataC_Err
;  ADC (BatteryTemperature) > _ADC_BatteryTempMin
_ADC_BatteryTempMax             EQU     D'1023' ; D'770'  ; for 0 degrees C
                                MOVLW   HIGH    _ADC_BatteryTempMax
                                SUBWF   ResultH,w
                                BTFSS   STATUS,Z
                                GOTO    BATTERY_CalculateDataC01A
                                MOVLW   LOW     _ADC_BatteryTempMax
                                SUBWF   ResultL,w
BATTERY_CalculateDataC01A:
                                BTFSC   STATUS,C
                                GOTO    BATTERY_CalculateDataC_Err
;  ADC (BatteryTemperature) <= _ADC_BatteryTempMax

; ADC-=_ADC_BatteryTempMin
                                MOVLW   HIGH    _ADC_BatteryTempMin
                                SUBWF   ResultH,f
                                MOVLW   LOW     _ADC_BatteryTempMin
                                SUBWF   ResultL,f
                                BTFSS   STATUS,C
                                DECF    ResultH,f
; continue
                                GOTO    BATTERY_CalculateDataC03
BATTERY_CalculateDataC_Err:
; ADC (BatteryTemperature) <= _ADC_BatteryTempMin
; set ADC to 0x0000
                                MOVLW   0x00
                                MOVWF   ResultH
                                MOVWF   ResultL
;                               BRA     BATTERY_CalculateDataC03
BATTERY_CalculateDataC03:

; get result from table
                        MOVLW   HIGH    ADC_BattTempDataTable
                        ADDWF   ResultH,w
                        MOVWF   PCLATH
                        MOVLW   LOW     ADC_BattTempDataTable
                        ADDWF   ResultL,w
                        MOVWF   temp
                        BTFSC   STATUS,C
                        INCF    PCLATH,f
                        MOVF    temp,w
                        CALL    WtoPCL
                        MOVWF   BatteryTemperatureI
; convert temperature to display values
; check if tempereture is positive (>0)
        MOVLW   D'55'
        SUBWF   BatteryTemperatureI,w
        MOVWF   OilTemperature   ; for calculations
        BZ      TemperatureZero
        BC      TemperaturePositive
; temperature is negative
        CLRF   OilTemperature   ; for calculations
        ADDLW   0xFF
        XORLW   0xFF
; now we have positive value
        MOVWF   BinL
        CLRF    BinH
        MOVLW   D'10'
        SUBWF   BinL,w
        BC      TemperatureNegMore09
; temperature is " -1".." -9'
        CALL    BIN2BCD
; check result validity
                        SWAPF   bcd3,w
                        ANDLW   0x0F
                        BTFSS   STATUS,Z
                        GOTO    OutOfRangeError01
                        MOVF    bcd2,w
                        BTFSS   STATUS,Z
                        GOTO    OutOfRangeError02
                        MOVF    bcd1,w
                        BTFSS   STATUS,Z
                        GOTO    OutOfRangeError03
; 
        MOVF    bcd3,w
        ANDLW   0x0F
                        CALL    GetLED_Digit
                        MOVWF   TempDigit0
                        CALL    GetSym_Minus
                        MOVWF   TempDigit1
                        CALL    GetSym_Space
                        MOVWF   TempDigit2
                GOTO     TemperatureNxt
TemperatureNegMore09:
; "-10".."-55"
        CALL    BIN2BCD
; check result validity
                        MOVF    bcd2,w
                        BTFSS   STATUS,Z
                        GOTO    OutOfRangeError02
                        MOVF    bcd1,w
                        BTFSS   STATUS,Z
                        GOTO    OutOfRangeError03
        MOVF    bcd3,w
        ANDLW   0x0F
                        CALL    GetLED_Digit
                        MOVWF   TempDigit0
        SWAPF    bcd3,w
        ANDLW   0x0F
                        CALL    GetLED_Digit
                        MOVWF   TempDigit1

                        CALL    GetSym_Minus
                        MOVWF   TempDigit2

                GOTO     TemperatureNxt
TemperatureZero:
; temperature is "  0"
                        MOVLW   0x00
                        CALL    GetLED_Digit
                        MOVWF   TempDigit0
                        CALL    GetSym_Space
                        MOVWF   TempDigit1
                        MOVWF   TempDigit2
                GOTO     TemperatureNxt
TemperaturePositive:
        MOVWF   BinL

        MOVLW   D'10'
        SUBWF   BinL,w
        BC      TemperaturePosMore09
; temperature is " 1".." 9'
                        CALL    GetSym_Degree
                        MOVWF   TempDigit0
                        MOVF    BinL,w
                        CALL    GetLED_Digit
                        MOVWF   TempDigit1
                        CALL    GetSym_Space
                        MOVWF   TempDigit2
                GOTO     TemperatureNxt
TemperaturePosMore09:
        MOVLW   D'100'
        SUBWF   BinL,w
        BC      TemperaturePosMore99

        CLRF    BinH
        CALL    BIN2BCD
; 10..99
; check result validity
                        MOVF    bcd1,w
                        BTFSS   STATUS,Z
                        GOTO    OutOfRangeError02
                        MOVF    bcd2,w
                        BTFSS   STATUS,Z
                        GOTO    OutOfRangeError03
; result is valid
                        CALL    GetSym_Degree
                        MOVWF   TempDigit0
                        SWAPF   bcd3,w
                        ANDLW   0x0F
                        CALL    GetLED_Digit
                        MOVWF   TempDigit2
                        MOVF    bcd3,w
                        ANDLW   0x0F
                        CALL    GetLED_Digit
                        MOVWF   TempDigit1
                        
                GOTO     TemperatureNxt
TemperaturePosMore99:
        CLRF    BinH
        CALL    BIN2BCD
        
; check result validity
                        MOVF    bcd1,w
                        BTFSS   STATUS,Z
                        GOTO    OutOfRangeError02
                        SWAPF   bcd2,w
                        ANDLW   0x0F
                        BTFSS   STATUS,Z
                        GOTO    OutOfRangeError03
; result is valid
TemperatureConv:
; convert to LED values
                        MOVF    bcd2,w
                        ANDLW   0x0F
                        CALL    GetLED_Digit
                        MOVWF   TempDigit2
                        SWAPF   bcd3,w
                        ANDLW   0x0F
                        CALL    GetLED_Digit
                        MOVWF   TempDigit1
                        MOVF    bcd3,w
                        ANDLW   0x0F
                        CALL    GetLED_Digit
                        MOVWF   TempDigit0
;                CALL    RemoveLeadingZeroes
                GOTO     TemperatureNxt

TemperatureNxt:

; check result validity
;                       MOVF    bcd1,w
;                       BTFSS   STATUS,Z
;                       GOTO    OutOfRangeError02
;                       SWAPF   bcd2,w
;                       ANDLW   0x0F
;                       BTFSS   STATUS,Z
;                       GOTO    OutOfRangeError03


                        RETURN

WtoPCL:                 MOVWF   PCL
                        RETURN          ;

;--------------------------------------------------------------------
GetADC_A0_Init:
; select RA0/AN0 input
#if CLOCK>=D'5000000'
        ERROR   "Clock Frequency is too high for ADC"
#endif
                        MOVLW   (1<<ADON)|(1<<ADCS1)    ; OSC/8
                        MOVWF   ADCON0
GetADC_A0_Init01:
                        BCF     Flag,_ADC_Start
                        BCF     Flag,_ADC_Init
                        BCF     Flag,_ADC_Done
                        MOVLW   HIGH    _ADC_Timeout
                        MOVWF   ADC_CounterH
                        MOVLW   LOW     _ADC_Timeout
                        MOVWF   ADC_CounterL
                        RETURN


#if 0
;--------------------------------------------------------------------
; Replaces '0' by ' ' from left to right before digit with decimal point
; Mod: TempDigit0, TempDigit1, TempDigit2
RemoveLeadingZeroes:
; prepare '0' char
                        MOVLW   0x00
                        CALL    GetLED_Digit
                        MOVWF   ZeroChar

; check if '0' and replace to ' ' if so
                        MOVF    ZeroChar,w
                        SUBWF   TempDigit2,w
                        CALL    GetSym_Space
                        BTFSS   STATUS,Z
                        GOTO    RemoveLeadingZeroesRet
                        MOVWF   TempDigit2

                        MOVF    ZeroChar,w
                        SUBWF   TempDigit1,w
                        CALL    GetSym_Space
                        BTFSS   STATUS,Z
                        GOTO    RemoveLeadingZeroesRet
                        MOVWF   TempDigit1
;                       GOTO    RemoveLeadingZeroesRet
RemoveLeadingZeroes02:
                        GOTO    RemoveLeadingZeroesRet
RemoveLeadingZeroesRet:
                        RETURN

#endif
;--------------------------------------------------------------------
_ADC_Timeout            EQU     0xFFFF
_ADC_MaxValue           EQU     0x03FF
; out: ADC_ResultH, ADC_ResultL
; in/out: Flag,_ADC_Start
; out: Flag,_ADC_Done
; out: Flag,_ADC_Overflow
GetADC_A0:
                        BCF     Flag,_ADC_Overflow

                        BTFSS   Flag,_ADC_Start
                        GOTO    GetADC_A0_Inactive
; ADC is active
                        BTFSC   Flag,_ADC_Done
                        GOTO    GetADC_A0_Ret           ; already finished

                        BTFSC   Flag,_ADC_Init
                        GOTO    GetADC_A0_01
; init
                        BSF     Flag,_ADC_Init
                        CLRF    ADC_SumG
                        CLRF    ADC_SumH
                        CLRF    ADC_SumL

                        MOVLW   0x00    ;D'1' or D'16' or D'256'(0x00)
                        MOVWF   ADC_SamplesCounter
                        BCF     PIR1,ADIF
                BSF     STATUS,RP0
                BCF     PIE1 & 0x7F,ADIE
                BCF     STATUS,RP0
                        BCF     Flag,_ADC_Done
                        BSF     ADCON0,GO
                        GOTO    GetADC_A0_Ret
GetADC_A0_01:
                        BTFSS   ADCON0,NOT_DONE
                        GOTO    GetADC_A0_02

                        DECF    ADC_CounterL,f
                        INCF    ADC_CounterL,w
                        BTFSC   STATUS,Z
                        DECF    ADC_CounterL,f
                        MOVF    ADC_CounterL,w
                        IORWF   ADC_CounterH,w
                        BTFSC   STATUS,Z
                        GOTO    ADC_TimeoutError
                        GOTO    GetADC_A0_Ret
GetADC_A0_Inactive:
                        BSF     Flag,_ADC_Start
                        BCF     Flag,_ADC_Init
                        BCF     Flag,_ADC_Done
                        MOVLW   HIGH    _ADC_Timeout
                        MOVWF   ADC_CounterH
                        MOVLW   LOW     _ADC_Timeout
                        MOVWF   ADC_CounterL
                        CLRF    ADC_ResultH
                        CLRF    ADC_ResultL
                        GOTO    GetADC_A0_Ret
GetADC_A0_02:
; get result
                BCF     INTCON,GIE
                        MOVF    ADRESH,w
                        MOVWF   ADC_DataH
                        BSF     STATUS,RP0
                        MOVF    ADRESL & 0x7F,w
                        BCF     STATUS,RP0
                        MOVWF   ADC_DataL
                BSF     INTCON,GIE
#if 1
; add to sum
                        MOVF    ADC_DataL,w
                        ADDWF   ADC_SumL,f

                        MOVF    ADC_DataH,w
                        BTFSC   STATUS,C
                        INCFSZ  ADC_DataH,w
                        ADDWF   ADC_SumH,f

                        MOVLW   0x01
                        BTFSC   STATUS,C
                        ADDWF   ADC_SumG,f

                        DECF    ADC_SamplesCounter,f
                        BTFSC   STATUS,Z
                        GOTO    GetADC_A0_Fin

                        BSF     ADCON0,GO
#endif
                        GOTO    GetADC_A0_Ret
GetADC_A0_Fin:
                        BSF     Flag,_ADC_Done
; got Result
#if 0
; (div 1)
                        MOVF    ADC_SumL,w
                        MOVWF   ADC_ResultL
                        MOVF    ADC_SumH,w
                        MOVWF   ADC_ResultH
#endif
#if 0
; (div 16)
                        CLRF    ADC_ResultL
                        CLRF    ADC_ResultH
                        SWAPF   ADC_SumL,w
                        ANDLW   0x0F
                        IORWF   ADC_ResultL,f
                        SWAPF   ADC_SumH,w
                        ANDLW   0xF0
                        IORWF   ADC_ResultL,f
                        SWAPF   ADC_SumH,w
                        ANDLW   0x0F
                        IORWF   ADC_ResultH,f
                        SWAPF   ADC_SumG,w
                        ANDLW   0xF0
                        IORWF   ADC_ResultH,f
#endif
#if 1
; (div 256)
                        MOVF    ADC_SumH,w
                        MOVWF   ADC_ResultL
                        MOVF    ADC_SumG,w
                        MOVWF   ADC_ResultH
#endif
; check result
; Compare higher bytes
                        MOVLW   HIGH    _ADC_MaxValue
                        SUBWF   ADC_ResultH,w
                        BTFSS   STATUS,Z
                        GOTO    GetADC_A0_NZ
; Compare lower bytes
                        MOVLW   LOW     _ADC_MaxValue
                        SUBWF   ADC_ResultL,w
GetADC_A0_NZ:
                        BTFSS   STATUS,C
                        GOTO    GetADC_A0_Exit                  ; Result<max
; ADC overflow (max value)
                        BSF     Flag,_ADC_Overflow
                        GOTO    GetADC_A0_Ret
; ADC result is less than maximum
GetADC_A0_Exit:
                        BCF     Flag,_ADC_Overflow
                        GOTO    GetADC_A0_Ret
GetADC_A0_Ret:
                        RETURN
ADC_TimeoutError:
                        MOVLW   _ADC_TimeoutError
                        GOTO    CriticalError

;--------------------------------------------------------------------
; in: ADC_ResultH, ADC_ResultL
; out: ResultH, ResultL
CalculateResultV:
                        MOVF    ADC_ResultH,w
                        MOVWF   ResultH
                        MOVF    ADC_ResultL,w
                        MOVWF   ResultL

                        RETURN

;--------------------------------------------------------------------
OutOfRangeError01:
                        MOVLW   _OutOfRangeError01
                        GOTO    CriticalError
;--------------------------------------------------------------------
OutOfRangeError02:
                        MOVLW   _OutOfRangeError02
                        GOTO    CriticalError
;--------------------------------------------------------------------
OutOfRangeError03:
                        MOVLW   _OutOfRangeError03
                        GOTO    CriticalError

;--------------------------------------------------------------------
; in: EnterDigit2, EnterDigit1, EnterDigit0
ReloadLED_Digits:
                        MOVF    EnterDigit0,w
                CALL    GetLED_Digit
                MOVWF   LED_Digit0
                        MOVF    EnterDigit1,w
                CALL    GetLED_Digit
                MOVWF   LED_Digit1
                        MOVF    EnterDigit2,w
                CALL    GetLED_Digit
                MOVWF   LED_Digit2
                        RETURN

;--------------------------------------------------------------------
UpdateLED_FlagsInit:
                        MOVLW   HIGH    _LED_FlashConst
                        MOVWF   LED_FlashCounterH
                        MOVLW   LOW     _LED_FlashConst
                        MOVWF   LED_FlashCounterL
                        RETURN
;--------------------------------------------------------------------
; in: LED_FlagsMask, FlashCounter
UpdateLED_Flags:
                        DECF    LED_FlashCounterL,f
                        INCF    LED_FlashCounterL,w
                        BTFSS   STATUS,Z
                        GOTO    UpdateLED_FlagsRet
                        DECF    LED_FlashCounterH,f
                        INCF    LED_FlashCounterH,w
                        BTFSS   STATUS,Z
                        GOTO    UpdateLED_FlagsRet
; flash selected digit
                        MOVF    LED_FlagsMask,w
                        XORWF   LED_Flags,f
; re-initialize FlashCounter
                        CALL    UpdateLED_FlagsInit
UpdateLED_FlagsRet:
                        RETURN
;--------------------------------------------------------------------
; increment binary (0x09 overflows to 0x00)
; in: W - valid input range: 0x00..0x09
IncDigit:
                        MOVWF   temp
                        MOVLW   0x09+1
                        SUBWF   temp,w
                        BTFSC   STATUS,C
                        GOTO    DigitOutOfRangeError
                        INCF    temp,f
                        MOVLW   0x0A
                        SUBWF   temp,w
                        BTFSC   STATUS,Z
                        MOVWF   temp    ; 0x00 in this case
                        MOVF    temp,w
                        RETURN
                        
;--------------------------------------------------------------------
DigitOutOfRangeError:
                        MOVLW   _DigitOutOfRangeError
                        GOTO    CriticalError

;--------------------------------------------------------------------
; Reads configuration data from internal EEPROM
ReadConfigFromEE:
; verify chacksum
                        MOVLW   _iEE_ChecksumH
                        MOVWF   EE_Address
                        CALL    EE_Read
                        SUBLW   HIGH    _EE_Checksum
                        BTFSS   STATUS,Z
                        GOTO    ReadConfigFromEE_ChkErr
; checksum is OK, read parameters
ReadConfigFromEE_01:
; Read DefaultTemperature
                        MOVLW   _iEE_Temperature
                        MOVWF   EE_Address
                        CALL    EE_Read
                        MOVWF   UserTemperature
                        GOTO    ReadConfigFromEE_Ret

; Checksum Error - set default values
ReadConfigFromEE_ChkErr:
; Write Default Temperature
                        MOVLW   _iEE_Temperature
                        MOVWF   EE_Address
                        MOVLW   _DefaultTemperature
                        MOVWF   EE_Data
                        CALL    EE_Write
; write checksum
                        MOVLW   _iEE_ChecksumH
                        MOVWF   EE_Address
                        MOVLW   HIGH    _EE_Checksum
                        MOVWF   EE_Data
                        CALL    EE_Write
                        INCF    EE_Address,f
                        MOVLW   _iEE_ChecksumL
                        MOVWF   EE_Address
                        MOVLW   LOW     _EE_Checksum
                        MOVWF   EE_Data
                        CALL    EE_Write
                        GOTO    ReadConfigFromEE_01
ReadConfigFromEE_Ret:
                        RETURN

;--------------------------------------------------------------------
LED_Init:
; enable LEDs
                        MOVLW   ((1<<_DisableSeg0)|(1<<_DisableSeg1)|(1<<_DisableSeg2))^0xFF
                        ANDWF   LED_Flags,f
                        RETURN
;--------------------------------------------------------------------
EnableInterrupts:
                                BSF     STATUS,RP0
                        BCF     OPTION_REG & 0x7F,T0CS
                        BCF     OPTION_REG & 0x7F,PS2
                        BCF     OPTION_REG & 0x7F,PS1
                        BCF     OPTION_REG & 0x7F,PS0
                        BCF     OPTION_REG & 0x7F,PSA
                                BCF     STATUS,RP0

                        CLRF    TMR0
                        NOP
                        BCF     INTCON,T0IF
                        BSF     INTCON,T0IE
                        BSF     INTCON,GIE
                        RETURN
;--------------------------------------------------------------------
IntHandle:
; keep registers
                        MOVWF   IntKeepW
                        SWAPF   STATUS,W
                        CLRF    STATUS          ;bank 0, regardless of current bank, Clears IRP,RP1,RP0
                        MOVWF   IntKeepStatus
                        MOVF    PCLATH,w
                        MOVWF   IntKeepPCLATH
                        MOVF    FSR,w
                        MOVWF   IntKeepFSR
; ISR itself

                        BTFSS   INTCON,T0IF
                        GOTO    IntHandle01
; 
                        CALL    LED_Refresh
                        BCF     INTCON,T0IF
IntHandle01:
                        CLRF    INTCON
                        BSF     INTCON,T0IE
; restore registers
                        MOVF    IntKeepFSR,w
                        MOVWF   FSR
                        MOVF    IntKeepPCLATH,w
                        MOVWF   PCLATH
                        SWAPF   IntKeepStatus,w
                        MOVWF   STATUS
                        SWAPF   IntKeepW,f
                        SWAPF   IntKeepW,w
                        RETFIE

;--------------------------------------------------------------------
CriticalError:
                        MOVWF   ErrorCode
; disable outputs
                        CALL    DieselFuelOff
                        CALL    OilFuelOff

                        MOVLW   0x0E            ; 'E'
                        CALL    GetLED_Digit
                        MOVWF   LED_Digit2
; display error code
                        SWAPF   ErrorCode,w
                        ANDLW   0x0F
                        CALL    GetLED_Digit
                        MOVWF   LED_Digit1
                        MOVF    ErrorCode,w
                        ANDLW   0x0F
                        CALL    GetLED_Digit
                        MOVWF   LED_Digit0
; 
; disable interrupts
                        CLRF    INTCON
CriticalErrorLoop:
                        CLRWDT
                        CALL    LED_Refresh
                        GOTO    CriticalErrorLoop
;--------------------------------------------------------------------
StartupDelay:
                        MOVLW   0xFF
                        MOVWF   DelayValueH
StartupDelay01:
                        CLRWDT
                        NOP
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        DECFSZ  DelayValueH,f
                        GOTO    StartupDelay01
                        RETURN
                        
;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
                        CLRF    INTCON

; Set Bank 0 (00h-7fh)
                        BCF     STATUS,RP1
                        BCF     STATUS,RP0

; Set Bank 1 (80h -ffh)
                        BSF     STATUS,RP0
; set operating mode for PORTA - analog operations
; AN0, AN1, Vref_Plus, Vref_Minus
                        MOVLW   (1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG0)
                        MOVWF   ADCON1 & 0x7F
                        BCF     STATUS,RP0

                        MOVLW   0x00
                        MOVWF   RAMportA
                        MOVWF   PORTA

                        MOVLW   0x00
                        MOVWF   RAMportB
                        MOVWF   PORTB

                        MOVLW   0x00
                        MOVWF   RAMportC
                        MOVWF   PORTC
; initialize ports
                        BSF     STATUS,RP0
                        MOVLW   _Init_A
                        MOVWF   PORTA   ; TRISA         ; Set data direction for PORTA
                        MOVLW   _Init_B
                        MOVWF   PORTB   ; TRISB         ; Set data direction for PORTB
                        MOVLW   _Init_C
                        MOVWF   PORTC   ; TRISC         ; Set data direction for PORTC
                        BCF     STATUS,RP0

; initialize variables

                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if ignition is ON
ReadIgnitionStatus:
                        BSF     STATUS,Z        ; ON
                        BTFSS   PORTA,_IGNITION_IN
                        BCF     STATUS,Z        ; OFF
                        RETURN
;--------------------------------------------------------------------
; out: zero flag is set if Diesel Fuel is OK (the tank is NOT empty)
ReadLevelSensorStatus:
                        BSF     STATUS,Z
                        BTFSS   PORTB,_LEVEL_SENSOR_IN
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
DieselFuelOn:
                        BSF     RAMportB,_VALVE1_OUT
                        GOTO    UpdatePortB
;--------------------------------------------------------------------
DieselFuelOff:
                        BCF     RAMportB,_VALVE1_OUT
                        GOTO    UpdatePortB
;--------------------------------------------------------------------
OilFuelOn:
                        BSF     RAMportB,_VALVE2_OUT
                        GOTO    UpdatePortB
;--------------------------------------------------------------------
OilFuelOff:
                        BCF     RAMportB,_VALVE2_OUT
                        GOTO    UpdatePortB
UpdatePortB:
                        BCF     INTCON,GIE
                        MOVF    RAMportB,w
                        MOVWF   PORTB
                        BSF     INTCON,GIE
                        RETURN

;--------------------------------------------------------------------
ADC_BattTempDataTable:
#include        "batt_tk1.asm"

                        END
