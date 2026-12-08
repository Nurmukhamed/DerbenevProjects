#if PIC16F628A
; PIC 16F628A
; 20..7F - register file
BASERAM                 EQU     0x20
#endif

;--------------------------------------------------------------------

RAMportA                EQU     BASERAM+0x01
RAMportB                EQU     BASERAM+0x02
RAMportC                EQU     BASERAM+0x03

ActLED_State            EQU     BASERAM+0x04

ActLED_TimeoutG         EQU     BASERAM+0x05
ActLED_TimeoutH         EQU     BASERAM+0x06
ActLED_TimeoutL         EQU     BASERAM+0x07

ActLED_ElapsedTimeG     EQU     BASERAM+0x08
ActLED_ElapsedTimeH     EQU     BASERAM+0x09
ActLED_ElapsedTimeL     EQU     BASERAM+0x0A

ActLED_StatePrev        EQU     BASERAM+0x0B

OffsetH                 EQU     BASERAM+0x0C
OffsetL                 EQU     BASERAM+0x0D
