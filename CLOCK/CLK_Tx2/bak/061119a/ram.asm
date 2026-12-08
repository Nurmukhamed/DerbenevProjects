#if PIC18F252
; 00..FF        
BASERAM                         EQU     0x00
#endif

;--------------------------------------------------------------------
RAM_ChecksumH                   EQU     BASERAM+0x00
RAM_ChecksumL                   EQU     BASERAM+0x01

;--------------------------------------------------------------------
EE_AddressH                     EQU     BASERAM+0x02
EE_AddressL                     EQU     BASERAM+0x03
EE_Command                      EQU     BASERAM+0x04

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

