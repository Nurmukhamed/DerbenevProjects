#if PIC16F870
; 20..7F - register file
BASERAM                         EQU     0x20
#endif

RAMportA                        EQU     BASERAM+0x00
RAMportB                        EQU     BASERAM+0x01
RAMportC                        EQU     BASERAM+0x02

;--------------------------------------------------------------------
LED_Digit                       EQU     BASERAM+0x03
Offset                          EQU     BASERAM+0x04
RefreshCounter                  EQU     BASERAM+0x05

LED_Digit0                      EQU     BASERAM+0x06
LED_Digit1                      EQU     BASERAM+0x07
LED_Digit2                      EQU     BASERAM+0x08

;--------------------------------------------------------------------
OilTemperature                  EQU     BASERAM+0x09

;--------------------------------------------------------------------
UserTemperature                 EQU     BASERAM+0x0A
;--------------------------------------------------------------------
; Buzzer
temp1                           EQU     BASERAM+0x0B
temp2                           EQU     BASERAM+0x0C
temp3                           EQU     BASERAM+0x0D
temp4                           EQU     BASERAM+0x0E
length                          EQU     BASERAM+0x0F

;--------------------------------------------------------------------
; begin - do not modify the following order
ButtonStage                     EQU     BASERAM+0x10    ;
ButtonFlags                     EQU     ButtonStage     ;
_ButtonPressed                  EQU     4
_ButtonCurrentlyPressed         EQU     5
_ButtonReleased                 EQU     6
_ButtonTimeout                  EQU     7
ButtonCounterH                  EQU     BASERAM+0x11    ;
ButtonCounterL                  EQU     BASERAM+0x12    ;

ButtonMask                      EQU     BASERAM+0x13

; define your button(s)
Button0_Stage                   EQU     BASERAM+0x14
Button0_Flags                   EQU     Button0_Stage
Button0_CounterH                EQU     BASERAM+0x15
Button0_CounterL                EQU     BASERAM+0x16
Button0_Flags                   EQU     Button0_Flags

;Button1_Stage                   EQU     BASERAM+0x13
;Button1_Flags                   EQU     Button1_Stage
;Button1_CounterH                EQU     BASERAM+0x14
;Button1_CounterL                EQU     BASERAM+0x15
;SetButtonFlags                  EQU     Button1_Flags

temp                            EQU     BASERAM+0x17
;--------------------------------------------------------------------
ErrorCode                       EQU     BASERAM+0x18

LED_Flags                       EQU     BASERAM+0x19
_DisableSeg0                    EQU     0x0
_DisableSeg1                    EQU     0x1
_DisableSeg2                    EQU     0x2

;--------------------------------------------------------------------
IntKeepPCLATH                   EQU     BASERAM+0x1A
IntKeepStatus                   EQU     BASERAM+0x1B
IntKeepW                        EQU     BASERAM+0x1C
IntKeepFSR                      EQU     BASERAM+0x1D

;--------------------------------------------------------------------
bcd1                            EQU     BASERAM+0x1E
bcd2                            EQU     BASERAM+0x1F
bcd3                            EQU     BASERAM+0x20

BinH                            EQU     BASERAM+0x21
BinL                            EQU     BASERAM+0x22

;--------------------------------------------------------------------
EnterDigit0                     EQU     BASERAM+0x23
EnterDigit1                     EQU     BASERAM+0x24
EnterDigit2                     EQU     BASERAM+0x25

;--------------------------------------------------------------------
FlashCounter                    EQU     BASERAM+0x26

RefreshOffset                   EQU     BASERAM+0x27
LED_FlagsMask                   EQU     BASERAM+0x28
LED_FlashCounterH               EQU     BASERAM+0x29
LED_FlashCounterL               EQU     BASERAM+0x2A

Flag                            EQU     BASERAM+0x2B
_ADC_Init                       EQU     0x0
_ADC_Start                      EQU     0x1
_ADC_Done                       EQU     0x2
_ADC_Overflow                   EQU     0x3
_SetButtonFirstEntry            EQU     0x4
_CountUp                        EQU     0x5

ADC_SumG                        EQU     BASERAM+0x2C
ADC_SumH                        EQU     BASERAM+0x2D
ADC_SumL                        EQU     BASERAM+0x2E
ADC_SamplesCounter              EQU     BASERAM+0x2F
ADC_CounterL                    EQU     BASERAM+0x30
ADC_CounterH                    EQU     BASERAM+0x31
ADC_DataH                       EQU     BASERAM+0x32
ADC_DataL                       EQU     BASERAM+0x33
ADC_ResultH                     EQU     BASERAM+0x34
ADC_ResultL                     EQU     BASERAM+0x35

;--------------------------------------------------------------------
Multiplicand                    EQU     BASERAM+0x36    ; word
Multiplier                      EQU     BASERAM+0x38    ; word
Product                         EQU     BASERAM+0x3A    ; 4 bytes
Mul_Temp                        EQU     BASERAM+0x3E    ; 4 bytes

flags                           EQU     BASERAM+0x42
;MaxVoltageH                     EQU     BASERAM+0x42
;MaxVoltageL                     EQU     BASERAM+0x42
ResultH                         EQU     BASERAM+0x43
ResultL                         EQU     BASERAM+0x44
BitCount                        EQU     BASERAM+0x45

;--------------------------------------------------------------------
;DecimalPointL                   EQU     BASERAM+0x46
;DecimalPointH                   EQU     BASERAM+0x47

EnterDigit3                     EQU     BASERAM+0x48
EnterDigit4                     EQU     BASERAM+0x49
EnterDigit5                     EQU     BASERAM+0x4A

;MaxCurrentH                     EQU     BASERAM+0x4B
;MaxCurrentL                     EQU     BASERAM+0x4C

TempDigit0                      EQU     BASERAM+0x4D
TempDigit1                      EQU     BASERAM+0x4E
TempDigit2                      EQU     BASERAM+0x4F

DelayValueH                     EQU     BASERAM+0x50

;--------------------------------------------------------------------
ZeroChar:                       EQU     BASERAM+0x51
;--------------------------------------------------------------------
BCD_H                           EQU     BASERAM+0x52
BCD_L                           EQU     BASERAM+0x53

bcd_temp1                       EQU     BASERAM+0x54
bcd_temp2                       EQU     BASERAM+0x55
bcd_temp3                       EQU     BASERAM+0x56

;--------------------------------------------------------------------
EE_Address                      EQU     BASERAM+0x57
EE_Data                         EQU     BASERAM+0x58

;--------------------------------------------------------------------
BatteryTemperatureI             EQU     BASERAM+0x59

ElapsedTimeG                    EQU     BASERAM+0x5A
ElapsedTimeH                    EQU     BASERAM+0x5B
ElapsedTimeL                    EQU     BASERAM+0x5C
TimeoutG                        EQU     BASERAM+0x5D
TimeoutH                        EQU     BASERAM+0x5E
TimeoutL                        EQU     BASERAM+0x5F

;--------------------------------------------------------------------
MainProcessState        EQU     BASERAM+0x5A
MainProcessOffset       EQU     BASERAM+0x5B

;--------------------------------------------------------------------
; Addresses of parameters in internal EEPROM
_iEE_ChecksumH          EQU     0x00
_iEE_ChecksumL          EQU     0x01
_iEE_Temperature        EQU     0x02
;_iEE_VoltageSettingL    EQU     0x03
;_iEE_CurrentSettingH    EQU     0x04
;_iEE_CurrentSettingL    EQU     0x05
;_iEE_DecimalPointH      EQU     0x06
;_iEE_DecimalPointL      EQU     0x07


