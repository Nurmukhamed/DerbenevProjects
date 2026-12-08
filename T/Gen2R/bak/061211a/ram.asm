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
;_SecondsChanged                 EQU     0x0
;_MinutesChanged                 EQU     0x1
;_Success                        EQU     0x2
;_Positive                       EQU     0x3
;_Flash                          EQU     0x4
_DataModified                   EQU     0x5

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

;--------------------------------------------------------------------
FlashCounterH                   EQU     BASERAM+0x41
FlashCounterL                   EQU     BASERAM+0x42

Button2_Stage                   EQU     BASERAM+0x43
Button2_Flags                   EQU     Button2_Stage
Button2_CounterH                EQU     BASERAM+0x44
Button2_CounterL                EQU     BASERAM+0x45

Button3_Stage                   EQU     BASERAM+0x46
Button3_Flags                   EQU     Button3_Stage
Button3_CounterH                EQU     BASERAM+0x47
Button3_CounterL                EQU     BASERAM+0x48

Button4_Stage                   EQU     BASERAM+0x49
Button4_Flags                   EQU     Button4_Stage
Button4_CounterH                EQU     BASERAM+0x4A
Button4_CounterL                EQU     BASERAM+0x4B

Button5_Stage                   EQU     BASERAM+0x4C
Button5_Flags                   EQU     Button5_Stage
Button5_CounterH                EQU     BASERAM+0x4D
Button5_CounterL                EQU     BASERAM+0x4E

;--------------------------------------------------------------------
FreqButtonM_Flags               EQU     Button0_Flags
FreqButtonP_Flags               EQU     Button1_Flags
W1_ButtonM_Flags                EQU     Button2_Flags
W1_ButtonP_Flags                EQU     Button3_Flags
W2_ButtonM_Flags                EQU     Button4_Flags
W2_ButtonP_Flags                EQU     Button5_Flags

;--------------------------------------------------------------------
DelayVal01                      EQU     BASERAM+0x4F
DelayVal02                      EQU     BASERAM+0x50

;--------------------------------------------------------------------
Int_KeepSTATUS                  EQU     BASERAM+0x51
Int_KeepWREG                    EQU     BASERAM+0x52
Int_KeepBSR                     EQU     BASERAM+0x53
Int_KeepPCLATU                  EQU     BASERAM+0x54
Int_KeepPCLATH                  EQU     BASERAM+0x55
Int_KeepFSR2H                   EQU     BASERAM+0x56
Int_KeepFSR2L                   EQU     BASERAM+0x57

;--------------------------------------------------------------------
FreqValue                       EQU     BASERAM+0x58
TMR0_ValueH                     EQU     BASERAM+0x59
TMR0_ValueL                     EQU     BASERAM+0x5A

W1_Value                        EQU     BASERAM+0x5B
TMR1_ValueH                     EQU     BASERAM+0x5C
TMR1_ValueL                     EQU     BASERAM+0x5D

W2_Value                        EQU     BASERAM+0x5E
TMR3_ValueH                     EQU     BASERAM+0x5F
TMR3_ValueL                     EQU     BASERAM+0x60

;--------------------------------------------------------------------
EE_Data                         EQU     BASERAM+0x61
iEE_Address                     EQU     BASERAM+0x62

;--------------------------------------------------------------------
EE_CountdownG                   EQU     BASERAM+0x63
EE_CountdownH                   EQU     BASERAM+0x64
EE_CountdownL                   EQU     BASERAM+0x65
