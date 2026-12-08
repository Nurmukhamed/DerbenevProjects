#if PIC16F628A
; PIC 16F628A
; 20..7F - register file
BASERAM         EQU     0x20
#endif

;--------------------------------------------------------------------
RAMportA        EQU     BASERAM+0x00
RAMportB        EQU     BASERAM+0x01
temp            EQU     BASERAM+0x02
;TempChar        EQU     BASERAM+0x03

;DelayVal01      EQU     BASERAM+0x04
;DelayVal02      EQU     BASERAM+0x05

MainProcessState		EQU     BASERAM+0x05
;--------------------------------------------------------------------
DS1820_BitCounter       	EQU     BASERAM+0x06
DS1820_Command          	EQU     BASERAM+0x07

DelayValueH             	EQU     BASERAM+0x08
DelayValueL             	EQU     BASERAM+0x09

DSMAG                   	EQU     BASERAM+0x0A
DSSIGN                  	EQU     BASERAM+0x0B

DS1820_ReadData         	EQU     BASERAM+0x0C

HexValue                	EQU     BASERAM+0x0D

EnvTemperatureI         	EQU     BASERAM+0x0E
EnvTemperatureD         	EQU     BASERAM+0x0F

Offset                  	EQU     BASERAM+0x10
DataSetAddrH            	EQU     BASERAM+0x11
DataSetAddrL            	EQU     BASERAM+0x12

SensorPresenseFlag      	EQU     BASERAM+0x13
Flag                    	EQU     BASERAM+0x14
_FirstEntry             	EQU     0x0
_DS1820_TemperatureValid	EQU	0x1
;--------------------------------------------------------------------
Byte00                  	EQU     BASERAM+0x15

LED_Flags			EQU     BASERAM+0x16
_FlashFlag			EQU	0x0
_FlashDigit0			EQU	0x1
_FlashDigit1			EQU	0x2
_FlashDigit2			EQU	0x3

LED_FlashCounterH		EQU     BASERAM+0x17
LED_FlashCounterL		EQU     BASERAM+0x18
RefreshCounter			EQU     BASERAM+0x19
RefreshOffset			EQU     BASERAM+0x1A
                        	
LED_Digit			EQU     BASERAM+0x1E
LED_Digit0			EQU     BASERAM+0x1F
LED_Digit1			EQU     BASERAM+0x20
LED_Digit2			EQU     BASERAM+0x21

;--------------------------------------------------------------------
ButtonStage		EQU	BASERAM+0x22
_ButtonPressed		EQU	4
_ButtonCurrentlyPressed	EQU	5
_ButtonReleased		EQU	6
_ButtonTimeout		EQU	7

ButtonFlags		EQU	ButtonStage
ButtonCounterH		EQU	BASERAM+0x23
ButtonCounterL		EQU	BASERAM+0x24
ButtonMask		EQU	BASERAM+0x25

PowerButtonStage	EQU	BASERAM+0x26
PowerButtonFlags	EQU	PowerButtonStage
PowerButtonCounterH	EQU	BASERAM+0x27
PowerButtonCounterL	EQU	BASERAM+0x28

SelectButtonStage	EQU	BASERAM+0x29
SelectButtonFlags	EQU	SelectButtonStage
SelectButtonCounterH	EQU	BASERAM+0x2A
SelectButtonCounterL	EQU	BASERAM+0x2B

ButtonState		EQU	BASERAM+0x2C
ButtonTimeoutH		EQU	BASERAM+0x2D
ButtonTimeoutL		EQU	BASERAM+0x2E

ErrorCode		EQU	BASERAM+0x2F

AlarmFlags		EQU	BASERAM+0x30
_BusyOnDS1820		EQU	0x0

;--------------------------------------------------------------------
W_Temp			EQU	BASERAM+0x31
STATUS_TEMP		EQU	BASERAM+0x32
DS1820_ProcessState	EQU	BASERAM+0x33
DS1820_DelayValue	EQU	BASERAM+0x34

;--------------------------------------------------------------------
ElapsedTimeG		EQU     BASERAM+0x36
ElapsedTimeH		EQU     BASERAM+0x37
ElapsedTimeL		EQU     BASERAM+0x38
TimeoutG		EQU     BASERAM+0x39
TimeoutH		EQU     BASERAM+0x3A
TimeoutL		EQU     BASERAM+0x3B

TerminalTextBuffer      EQU     BASERAM+0x3B
TerminalTextBufferEnd   EQU     BASERAM+0x3F
_TerminalTextBufferLength       EQU     TerminalTextBufferEnd-TerminalTextBuffer

EnvTemperatureText      EQU     BASERAM+0x40
