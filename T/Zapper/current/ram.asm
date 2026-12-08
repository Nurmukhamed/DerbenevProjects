#if PIC16F628A
; PIC 16F628A
; 20..7F - register file
BASERAM         EQU     0x20
#endif

RAMportA        	EQU     BASERAM+0x01
RAMportB        	EQU     BASERAM+0x02
RAMportC        	EQU     BASERAM+0x03

;--------------------------------------------------------------------
StartButtonStage	EQU     BASERAM+0x04
StartButtonCounterH	EQU     BASERAM+0x05
StartButtonCounterL	EQU     BASERAM+0x06

StopButtonStage		EQU     BASERAM+0x07
StopButtonCounterH	EQU     BASERAM+0x08
StopButtonCounterL	EQU     BASERAM+0x09

ButtonStage		EQU     BASERAM+0x0A
ButtonFlags		EQU     ButtonStage
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7

ButtonMask		EQU     BASERAM+0x0B
ButtonCounterH		EQU     BASERAM+0x0C
ButtonCounterL		EQU     BASERAM+0x0D
