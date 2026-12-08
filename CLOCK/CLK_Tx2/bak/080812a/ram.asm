#if PIC18F252
; 00..FF        
BASERAM                         EQU     0x00
#endif

;--------------------------------------------------------------------
RAM_ChecksumH                   EQU     BASERAM+0x00
RAM_ChecksumL                   EQU     BASERAM+0x01

;--------------------------------------------------------------------
EE_Address                      EQU     BASERAM+0x02
EE_Data                         EQU     BASERAM+0x03
;EE_Command                      EQU     BASERAM+0x04

;--------------------------------------------------------------------
ElapsedTimeG                    EQU     BASERAM+0x05
ElapsedTimeH                    EQU     BASERAM+0x06
ElapsedTimeL                    EQU     BASERAM+0x07

TimeoutG                        EQU     BASERAM+0x08
TimeoutH                        EQU     BASERAM+0x09
TimeoutL                        EQU     BASERAM+0x0A

;--------------------------------------------------------------------
LED_Digit0                      EQU     BASERAM+0x0B
LED_Digit1                      EQU     BASERAM+0x0C
LED_Digit2                      EQU     BASERAM+0x0D
LED_Digit3                      EQU     BASERAM+0x0E

temp                            EQU     BASERAM+0x0F

;--------------------------------------------------------------------
PCF_Address                     EQU     BASERAM+0x10
PCF_Data                        EQU     BASERAM+0x11
PCF_Command                     EQU     BASERAM+0x12
ByteCounter                     EQU     BASERAM+0x13

SecondsRT                       EQU     BASERAM+0x14
Seconds                         EQU     BASERAM+0x15
Minutes                         EQU     BASERAM+0x16
Hours                           EQU     BASERAM+0x17
Days                            EQU     BASERAM+0x18
Months                          EQU     BASERAM+0x19
Years                           EQU     BASERAM+0x1A

OldSeconds                      EQU     BASERAM+0x1B
OldMinutes                      EQU     BASERAM+0x1C

Flag                            EQU     BASERAM+0x1D
_SecondsChanged                 EQU     0x0
_MinutesChanged                 EQU     0x1
_Success                        EQU     0x2
_Positive                       EQU     0x3
_Flash                          EQU     0x4
_FirstEntryC                    EQU     0x5
_FirstEntryS                    EQU     0x6
_Direction                      EQU     0x7

PCF_Retries                     EQU     BASERAM+0x1E
PCF_KeepWreg                    EQU     BASERAM+0x1F
PCF_Years                       EQU     BASERAM+0x20

WDT_Counter                     EQU     BASERAM+0x21

;--------------------------------------------------------------------
LED_Digit                       EQU     BASERAM+0x22
Offset                          EQU     BASERAM+0x23

;--------------------------------------------------------------------
SensorPresenseFlag              EQU     BASERAM+0x24
DS1820_Command                  EQU     BASERAM+0x25
DS1820_BitCounter               EQU     BASERAM+0x26
DelayValueH                     EQU     BASERAM+0x27
DelayValueL                     EQU     BASERAM+0x28

;--------------------------------------------------------------------
DSMAG                           EQU     BASERAM+0x29
DSSIGN                          EQU     BASERAM+0x2A

EnvKeepFSR1H                    EQU     BASERAM+0x2B
EnvKeepFSR1L                    EQU     BASERAM+0x2C
DS1820_ReadData                 EQU     BASERAM+0x2D

DelayValueG                     EQU     BASERAM+0x2E

EnvTemperatureI                 EQU     BASERAM+0x2F
EnvTemperatureD                 EQU     BASERAM+0x30

;--------------------------------------------------------------------
MainProcessState                EQU     BASERAM+0x31
ProcessMainOffsetH              EQU     BASERAM+0x32
ProcessMainOffsetL              EQU     BASERAM+0x33

PWM_DataH                       EQU     BASERAM+0x34
PWM_DataL                       EQU     BASERAM+0x35

ErrorCode                       EQU     BASERAM+0x36

;--------------------------------------------------------------------
ButtonStage                     EQU     BASERAM+0x37    ;
ButtonFlags                     EQU     ButtonStage     ;
_ButtonPressed                  EQU     4
_ButtonCurrentlyPressed         EQU     5
_ButtonReleased                 EQU     6
_ButtonTimeout                  EQU     7
ButtonCounterH                  EQU     BASERAM+0x38    ;
ButtonCounterL                  EQU     BASERAM+0x39    ;

ButtonMask                      EQU     BASERAM+0x3A

; define your button(s)
Button0_Stage                   EQU     BASERAM+0x3B
Button0_Flags                   EQU     Button0_Stage
Button0_CounterH                EQU     BASERAM+0x3C
Button0_CounterL                EQU     BASERAM+0x3D

Button1_Stage                   EQU     BASERAM+0x3E
Button1_Flags                   EQU     Button1_Stage
Button1_CounterH                EQU     BASERAM+0x3F
Button1_CounterL                EQU     BASERAM+0x40

; EQU
SelectButtonFlags               EQU     Button0_Flags
CorrectionButtonFlags           EQU     Button1_Flags

;--------------------------------------------------------------------
FlashCounterH                   EQU     BASERAM+0x41
FlashCounterL                   EQU     BASERAM+0x42

;--------------------------------------------------------------------
SecondsPrev                     EQU     BASERAM+0x43
BinSecondsPrev                  EQU     BASERAM+0x44
BinSeconds                      EQU     BASERAM+0x45

bcd_temp1                       EQU     BASERAM+0x46
bcd_temp2                       EQU     BASERAM+0x47
bcd_temp3                       EQU     BASERAM+0x48

BinH                            EQU     BASERAM+0x49
BinL                            EQU     BASERAM+0x4A

BCD_H                           EQU     BASERAM+0x4B
BCD_L                           EQU     BASERAM+0x4C

;--------------------------------------------------------------------
BrightnessLevelH                EQU     BASERAM+0x4D
BrightnessLevelL                EQU     BASERAM+0x4E

;--------------------------------------------------------------------
BrightnessTable                 EQU     BASERAM+0x50    ; 24 bytes needed
DimmingStartHour                EQU     BASERAM+0x70
DimmingEndHour                  EQU     BASERAM+0x71

DelayVal01                      EQU     BASERAM+0x72
DelayVal02                      EQU     BASERAM+0x73

;--------------------------------------------------------------------
CurrentBrightnessLevel		EQU	BASERAM+0x74

;--------------------------------------------------------------------
Button0_LongPressCountH		EQU     BASERAM+0x75
Button0_LongPressCountL		EQU     BASERAM+0x76
Button1_LongPressCountH		EQU     BASERAM+0x77
Button1_LongPressCountL		EQU     BASERAM+0x78
Button_LongPressCountH		EQU     BASERAM+0x79
Button_LongPressCountL		EQU     BASERAM+0x7A
