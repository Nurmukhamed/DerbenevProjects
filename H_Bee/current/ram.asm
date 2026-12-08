#if PIC16F819
; 20..7F - register file
BASERAM         EQU     0x20
#endif

;--------------------------------------------------------------------
RAMportA        		EQU     BASERAM+0x00
RAMportB        		EQU     BASERAM+0x01
temp            		EQU     BASERAM+0x02

HEATER_ProcessState		EQU     BASERAM+0x03
SumT_ADC_G			EQU     BASERAM+0x04
SumT_ADC_H			EQU     BASERAM+0x05
SumT_ADC_L			EQU     BASERAM+0x06

MainProcessState		EQU     BASERAM+0x09
;--------------------------------------------------------------------
DelayValueH             	EQU     BASERAM+0x0A
DelayValueL             	EQU     BASERAM+0x0B

HexValue                	EQU     BASERAM+0x0F

Offset                  	EQU     BASERAM+0x12
DataSetAddrH            	EQU     BASERAM+0x13
DataSetAddrL            	EQU     BASERAM+0x14

;--------------------------------------------------------------------
Byte00                  	EQU     BASERAM+0x17

LED_Flags			EQU     BASERAM+0x18
_FlashFlag			EQU	0x0
_FlashDigit0			EQU	0x1
_FlashDigit1			EQU	0x2
_FlashDigit2			EQU	0x3

LED_FlashCounterH		EQU     BASERAM+0x19
LED_FlashCounterL		EQU     BASERAM+0x1A
RefreshCounter			EQU     BASERAM+0x1B
RefreshOffset			EQU     BASERAM+0x1C
                        	
LED_Digit			EQU     BASERAM+0x1D
LED_Digit0			EQU     BASERAM+0x1E
LED_Digit1			EQU     BASERAM+0x1F
LED_Digit2			EQU     BASERAM+0x20

;--------------------------------------------------------------------
ButtonStage		EQU	BASERAM+0x21
_ButtonPressed		EQU	4
_ButtonCurrentlyPressed	EQU	5
_ButtonReleased		EQU	6
_ButtonTimeout		EQU	7

ButtonFlags		EQU	ButtonStage
ButtonCounterH		EQU	BASERAM+0x22
ButtonCounterL		EQU	BASERAM+0x23
ButtonMask		EQU	BASERAM+0x24

PowerButtonStage	EQU	BASERAM+0x25
PowerButtonFlags	EQU	PowerButtonStage
PowerButtonCounterH	EQU	BASERAM+0x26
PowerButtonCounterL	EQU	BASERAM+0x27

SelectButtonStage	EQU	BASERAM+0x28
SelectButtonFlags	EQU	SelectButtonStage
SelectButtonCounterH	EQU	BASERAM+0x29
SelectButtonCounterL	EQU	BASERAM+0x2A

ButtonState		EQU	BASERAM+0x2B
ButtonTimeoutH		EQU	BASERAM+0x2C
ButtonTimeoutL		EQU	BASERAM+0x2D

ErrorCode		EQU	BASERAM+0x2E

;--------------------------------------------------------------------
ElapsedTimeG		EQU     BASERAM+0x30
ElapsedTimeH		EQU     BASERAM+0x31
ElapsedTimeL		EQU     BASERAM+0x32
TimeoutG		EQU     BASERAM+0x33
TimeoutH		EQU     BASERAM+0x34
TimeoutL		EQU     BASERAM+0x35

#if 0
;--------------------------------------------------------------------
; for PIC16F628A/PIC16F648A
; ISR Handler (accessible in all banks)
W_Temp			EQU	0x70	; in common memory area
STATUS_TEMP		EQU	0x71	; in common memory area
#endif
