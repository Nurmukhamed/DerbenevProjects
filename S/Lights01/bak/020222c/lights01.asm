; Date: 22-Feb-2002 Rev. A
; <LIGHTS01 Project>
; Status: 

; Schematics:

; F=8MHz 
; 1 command=.5 mks
#define CLOCK D'8000000'
#define DEBUG	0

			TITLE	"Project"
			LIST P=16F628
#include <p16F628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF

			INCLUDE	"const.asm"
			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"

			ORG	0x0000

			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0000

;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit
#if 0
			MOVLW	HIGH	_DelayCounterInit
			MOVWF	L_DelayCounterH
			MOVLW	LOW	_DelayCounterInit
			MOVWF	L_DelayCounterL
aaa:
	call IncSpeed
 goto aaa
#endif
;;		CALL	StartupCheck
;;		CALL	StartupLED_Flash
#if DEBUG
	CALL	Effect01_Init
aaa:
	CALL	Effect01_Do
	GOTO	aaa
#endif

		MOVLW	_Init
		CALL	SetState
Begin:
		CLRWDT
		CALL	Branch
		GOTO	Begin

;--------------------------------------------------------------------
StartupCheck:
; check if 2 buttons are pressed at the same time during startup
; if so then enable EEPROM write operations
			CALL	HW_ButtonCheck
			ANDLW	(1<<_ModeButton)|(1<<_SpeedButton)
			SUBLW	(1<<_ModeButton)|(1<<_SpeedButton)
			BCF	Flag1,_EnableEEPROM_Write
			BTFSC	STATUS,Z
			BSF	Flag1,_EnableEEPROM_Write
			RETURN

;--------------------------------------------------------------------
StartupLED_Flash:
			CALL	RedLEDon
			CALL	DelayNN

			BTFSC	Flag1,_EnableEEPROM_Write
			CALL	RedLEDoff
			BTFSS	Flag1,_EnableEEPROM_Write
			CALL	RedLEDon
			CALL	DelayNN

			CALL	RedLEDon
			CALL	DelayNN

			BTFSC	Flag1,_EnableEEPROM_Write
			CALL	RedLEDoff
			BTFSS	Flag1,_EnableEEPROM_Write
			CALL	RedLEDon
			CALL	DelayNN

			RETURN

DelayNN:
			CALL	ReloadStartupFlashCounter
DelayNN_01:
			CALL	DecDelayCounter
			BTFSS	STATUS,Z
			GOTO	DelayNN_01
			RETURN

;--------------------------------------------------------------------
Effect01_State:
			CALL	CheckModeButton
			CALL	CheckSpeedButton
			CALL	LED_Flash
			CALL	Effect01_Do
			CALL	ProcessSpeedButton
; process Mode button
			BTFSS	ModeButtonFlags,_ButtonCurrentlyPressed
			GOTO	Effect01a	; not pressed
; check flag
			BTFSC	Flag1,_ModeButtonPressed
			GOTO	Effect01_StateRet
; change state
			BSF	Flag1,_ModeButtonPressed
			MOVLW	_Effect02
			CALL	SetState
			GOTO	Effect01_StateRet
Effect01a:
; reset flag
			BCF	Flag1,_ModeButtonPressed
			GOTO	Effect01_StateRet
Effect01_StateRet:
			RETURN

;--------------------------------------------------------------------
Effect02_State:
			CALL	CheckModeButton
			CALL	CheckSpeedButton
			CALL	LED_Flash
			CALL	Effect02_Do
			CALL	ProcessSpeedButton
; process Mode button
			BTFSS	ModeButtonFlags,_ButtonCurrentlyPressed
			GOTO	Effect02a	; not pressed
; check flag
			BTFSC	Flag1,_ModeButtonPressed
			GOTO	Effect02_StateRet
; change state
			BSF	Flag1,_ModeButtonPressed
			MOVLW	_Effect01
			CALL	SetState
			GOTO	Effect02_StateRet
Effect02a:
; reset flag
			BCF	Flag1,_ModeButtonPressed
			GOTO	Effect02_StateRet
Effect02_StateRet:
			RETURN

;--------------------------------------------------------------------
Effect03_State:
			RETURN

;--------------------------------------------------------------------
ProcessSpeedButton:
; process Speed button
			BTFSS	SpeedButtonFlags,_ButtonCurrentlyPressed
			GOTO	Effect01b_n	; not pressed
; check flag
			BTFSC	Flag1,_SpeedButtonPressed
			GOTO	ProcessSpeedButton01	; Effect01b
; change direction
			BSF	Flag1,_SpeedButtonPressed
			MOVLW	(1<<_SpeedUpdateDirection)
			XORWF	Flag1,f
			GOTO	Effect01b
Effect01b_n:
; reset flag
			BCF	Flag1,_SpeedButtonPressed
			GOTO	Effect01b
Effect01b:
			GOTO	ProcessSpeedButtonRet
ProcessSpeedButton01:
; check slowdown counter
			DECFSZ	SlowdownCounter,f
			GOTO	ProcessSpeedButtonRet
; reload slowdown counter
			MOVLW	_Slowdown
			MOVWF	SlowdownCounter

; check direction (speed +/-)
			BTFSS	Flag1,_SpeedUpdateDirection
			GOTO	DecrementSpeed
IncSpeed:
; Increment speed
			MOVLW	LOW	_DelayCounterInc
			SUBWF	L_DelayCounterL,f
			BTFSS	STATUS,C
			DECF	L_DelayCounterH,f
			MOVLW	0xFF
			SUBWF	L_DelayCounterH,w
			BTFSC	STATUS,Z
			GOTO	Underflow
			MOVLW	HIGH	_DelayCounterInc
			SUBWF	L_DelayCounterH,f
			BTFSS	STATUS,C
			GOTO	Underflow
; compare L_DelayCounter with _DelayCounterMin
; Compare higher bytes
			MOVLW	HIGH _DelayCounterMin	;
			SUBWF	L_DelayCounterH,w		;
			BTFSS	STATUS,Z
			GOTO	CMPR02_NZ
; Compare lower bytes
			MOVLW	LOW _DelayCounterMin	;
			SUBWF	L_DelayCounterL,w		;
CMPR02_NZ:
			BTFSC	STATUS,C		;
			GOTO	CMPR02_Exit
; If L_DelayCounter<=_DelayCounterMin then we're here
; set L_DelayCounter to min. allowable value
			GOTO	Underflow
CMPR02_Exit:
			GOTO	ProcessSpeedButtonRet
Underflow:	
			MOVLW	LOW	_DelayCounterMin
			MOVWF	L_DelayCounterL
			MOVLW	HIGH	_DelayCounterMin
			MOVWF	L_DelayCounterH
			GOTO	ProcessSpeedButtonRet
DecrementSpeed:
			MOVF	L_DelayCounterL,w
			ADDLW	LOW	_DelayCounterInc
			MOVWF	L_DelayCounterL
			BTFSC	STATUS,C
			INCF	L_DelayCounterH,f
			MOVF	L_DelayCounterH,w
			ADDLW	HIGH	_DelayCounterInc
			MOVWF	L_DelayCounterH
; compare L_DelayCounter with _DelayCounterMax
; Compare higher bytes
			MOVLW	HIGH _DelayCounterMax	;
			SUBWF	L_DelayCounterH,w		;
			BTFSS	STATUS,Z
			GOTO	CMPR01_NZ
; Compare lower bytes
			MOVLW	LOW _DelayCounterMax	;
			SUBWF	L_DelayCounterL,w		;
CMPR01_NZ:
			BTFSS	STATUS,C		;
			GOTO	CMPR01_Exit
; If L_DelayCounter>_DelayCounterMax then we're here
; set L_DelayCounter to max. allowable value
			MOVLW	HIGH	_DelayCounterMax
			MOVWF	L_DelayCounterH
			MOVLW	LOW	_DelayCounterMax
			MOVWF	L_DelayCounterL
			GOTO	ProcessSpeedButtonRet
CMPR01_Exit:
			GOTO	ProcessSpeedButtonRet
ProcessSpeedButtonRet:
			RETURN

;--------------------------------------------------------------------
Effect01_Init:
			MOVLW	(1<<_Out3)|(1<<_Out2)|(1<<_Out1)
			MOVWF	OutRAM
			CALL	ReloadDelayCounter
			CALL	ReloadLED_Counter
			RETURN
;--------------------------------------------------------------------
Effect02_Init:
			MOVLW	(1<<_Out2)|(1<<_Out1)|(1<<_Out0)
			MOVWF	OutRAM
			CALL	ReloadDelayCounter
			CALL	ReloadLED_Counter
			RETURN

;--------------------------------------------------------------------
Effect01_Do:
; process required delay
#if !DEBUG
			CALL	DecDelayCounter
			BTFSS	STATUS,Z
			GOTO	Effect01_DoRet	; do nothing
#endif
; cyclic shift data left
			BCF	STATUS,C
			RLF	OutRAM,f
			BTFSC	OutRAM,4
			BSF	OutRAM,0
			BCF	OutRAM,4
; update output port
			CALL	UpdateOut
			CALL	ReloadDelayCounter
Effect01_DoRet:
			RETURN

;--------------------------------------------------------------------
Effect02_Do:
; process required delay
#if !DEBUG
			CALL	DecDelayCounter
			BTFSS	STATUS,Z
			GOTO	Effect02_DoRet	; do nothing
#endif
; cyclic shift data right
			BCF	STATUS,C
			RRF	OutRAM,f
			BTFSC	STATUS,C
			BSF	OutRAM,3
; update output port
			CALL	UpdateOut
			CALL	ReloadDelayCounter
Effect02_DoRet:
			RETURN

;--------------------------------------------------------------------
UpdateOut:
			MOVF	OutRAM,w
			BTFSC	PORTA,_NotInversion	;SS
			XORLW	0xFF
			GOTO	UpdateLEDs

;--------------------------------------------------------------------
ReloadDelayCounter:
			MOVF	L_DelayCounterH,w
			MOVWF	DelayCounterH
			MOVF	L_DelayCounterL,w
			MOVWF	DelayCounterL
			RETURN

;--------------------------------------------------------------------
ReloadStartupFlashCounter:
			MOVLW	HIGH	_StartupFlashCounter
			MOVWF	DelayCounterH
			MOVLW	LOW	_StartupFlashCounter
			MOVWF	DelayCounterL
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if timeout
DecDelayCounter:
; decrement counter
			DECF	DelayCounterL,f
			MOVLW	0xFF
			SUBWF	DelayCounterL,w
			BTFSS	STATUS,Z
			GOTO	DecDelayCounter01
; decrement high byte
			DECF	DelayCounterH,f
DecDelayCounter01:
; check counter for zero
			MOVF	DelayCounterL,w
			IORWF	DelayCounterH,w
			RETURN

;--------------------------------------------------------------------
ErrorState:
			GOTO	CriticalError

;--------------------------------------------------------------------
ReloadLED_Counter:
			MOVLW	HIGH	_LED_FlashCounter
			MOVWF	LED_CounterH
			MOVLW	LOW	_LED_FlashCounter
			MOVWF	LED_CounterL
			RETURN

;--------------------------------------------------------------------
LED_Flash:
 BTFSS Flag1,_SpeedUpdateDirection
 BCF	PORTA,_RedLED
 BTFSC Flag1,_SpeedUpdateDirection
 BSF	PORTA,_RedLED
; decrement counter
			DECF	LED_CounterL,f
			MOVLW	0xFF
			SUBWF	LED_CounterL,w
			BTFSS	STATUS,Z
			GOTO	LED_Flash01
; decrement high byte
			DECF	LED_CounterH,f
LED_Flash01:
; check counter for zero
			MOVF	LED_CounterL,w
			IORWF	LED_CounterH,w
			BTFSS	STATUS,Z
			GOTO	LED_FlashRet
; change LED state
;;			MOVLW	(1<<_RedLED)
;;			XORWF	PORTA,f
			CALL	ReloadLED_Counter
LED_FlashRet:
			RETURN

;--------------------------------------------------------------------
EE_Write:
			BCF	STATUS,RP0
			MOVF	EE_Address,w
			BSF	STATUS,RP0
			MOVWF	EEADR
			BCF	STATUS,RP0
			MOVF	EE_Data,w
			BSF	STATUS,RP0
			MOVWF	EEDATA
			BCF	STATUS,RP0
; write procedure
			BSF	STATUS,RP0
			BSF	EECON1,WREN
;			BCF	INTCON,GIE
			MOVLW	0x55
			MOVWF	EECON2
			MOVLW	0xAA
			MOVWF	EECON2
			BSF	EECON1,WR
			BCF	STATUS,RP0	; set bank 0

;			BSF	INTCON,GIE
; wait for WRITE to complete
EE_WriteW:
			BTFSS	PIR1,EEIF
			GOTO	EE_WriteW
; clear flag
			BCF	PIR1,EEIF
			RETURN

;--------------------------------------------------------------------
EE_Read:
			BCF	STATUS,RP0
			MOVF	EE_Address,w
			BSF	STATUS,RP0
			MOVWF	EEADR
			BCF	STATUS,RP0
			BSF	STATUS,RP0
			BSF	EECON1,RD
			NOP
			MOVF	EEDATA,w
			BCF	STATUS,RP0
			RETURN

;--------------------------------------------------------------------
; Constants:
_JitterSuppressCount	SET	0x0018	; prevent false detection
_LongPressCount		SET	0x0C00

; States:
_Wait			EQU	0x00
_JitterSuppress_P	EQU	0x01
_Pressed		EQU	0x02
_JitterSuppress_R	EQU	0x03
_Released		EQU	0x04

;--------------------------------------------------------------------
CheckModeButton:
		MOVLW	ModeButtonStage
		CALL	Preprocess
		MOVLW	1<<_ModeButton
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	ModeButtonStage
		GOTO	Postprocess

;--------------------------------------------------------------------
CheckSpeedButton:
		MOVLW	SpeedButtonStage
		CALL	Preprocess
		MOVLW	1<<_SpeedButton
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	SpeedButtonStage
		GOTO	Postprocess

;--------------------------------------------------------------------
; copy RAM locations of the specified  button to work area
Preprocess:
		MOVWF	FSR	; got start address
		MOVF	INDF,w
		MOVWF	ButtonStage
		INCF	FSR,f
		MOVF	INDF,w
		MOVWF	ButtonCounterH
		INCF	FSR,f
		MOVF	INDF,w
		MOVWF	ButtonCounterL
		RETURN

;--------------------------------------------------------------------
; copy work area to RAM locations of the specified button
Postprocess:
		MOVWF	FSR	; got destination address
		MOVF	ButtonStage,w
		MOVWF	INDF
		INCF	FSR,f
		MOVF	ButtonCounterH,w
		MOVWF	INDF
		INCF	FSR,f
		MOVF	ButtonCounterL,w
		MOVWF	INDF
		RETURN

;--------------------------------------------------------------------
CheckButton:
		CALL	GetStage
		SUBLW	_Wait
		BTFSC	STATUS,Z
		GOTO	Wait

		CALL	GetStage
		SUBLW	_JitterSuppress_P
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_P

		CALL	GetStage
		SUBLW	_Pressed
		BTFSC	STATUS,Z
		GOTO	Pressed

		CALL	GetStage
		SUBLW	_JitterSuppress_R
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_R

		CALL	GetStage
		SUBLW	_Released
		BTFSC	STATUS,Z
		GOTO	Released

; this should not normally happen
#if 1
		MOVLW	0xE3		; 'E3' error code
		GOTO	CriticalError
#else
		MOVLW	_Wait
		CALL	SetStage
		GOTO	Wait
#endif
;--------------------------------------------------------------------
GetStage:
		MOVF	ButtonStage,w
		ANDLW	0x0F
		RETURN
;--------------------------------------------------------------------
SetStage:
		BCF	ButtonStage,0
		BCF	ButtonStage,1
		BCF	ButtonStage,2
		BCF	ButtonStage,3
		ANDLW	0x0F
		IORWF	ButtonStage,f
		RETURN
;--------------------------------------------------------------------
Wait:
; initialize status flags
		BCF	ButtonFlags,_ButtonPressed
		BCF	ButtonFlags,_ButtonCurrentlyPressed
		BCF	ButtonFlags,_ButtonReleased
		BCF	ButtonFlags,_ButtonTimeout

		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	WaitRet		; not pressed
; pressed
		CALL	ClearButtonCount
		MOVLW	_JitterSuppress_P
		CALL	SetStage
WaitRet:
		RETURN

;--------------------------------------------------------------------
JitterSuppress_P:
		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_P01		; not pressed
; pressed
		CALL	ModeButtonCount
		CALL	JitterSuppressCheck
		BTFSS	STATUS,Z
		GOTO	JitterSuppress_P_Ret		; Count did not reach its limit
; 
		CALL	ClearButtonCount
; change state
		MOVLW	_Pressed
		CALL	SetStage
		GOTO	JitterSuppress_P_Ret

JitterSuppress_P01:
		BTFSS	ButtonFlags,_ButtonReleased
		GOTO	JitterSuppress_P01a
; return to 'Released' state
		MOVLW	_Released
		CALL	SetStage
		GOTO	JitterSuppress_P_Ret
JitterSuppress_P01a:
; return to wait state
		MOVLW	_Wait
		CALL	SetStage

JitterSuppress_P_Ret:
		RETURN

;--------------------------------------------------------------------
; Check if ButtonCount>_JitterSuppressCount
JitterSuppressCheck:
; Compare higher bytes
		MOVLW	HIGH _JitterSuppressCount	;
		SUBWF	ButtonCounterH,w		;
		BTFSS	STATUS,Z
		GOTO	Jitter_notz
; Compare lower bytes
		MOVLW	LOW _JitterSuppressCount	;
		SUBWF	ButtonCounterL,w		;
Jitter_notz:
		BTFSS	STATUS,C		;
		GOTO	Jitter_Exit
; If ButtonCount>_JitterSuppressCount then we're here
		ANDLW	0
		RETURN			; Timeout has been reached
Jitter_Exit:
		MOVLW	1
		IORLW	0			; Timeout hasn't been reached
		RETURN

;--------------------------------------------------------------------
; Check if ButtonCount>_LongPressCount
LongPressCheck:
; Compare higher bytes
		MOVLW	HIGH _LongPressCount	;
		SUBWF	ButtonCounterH,w	;
		BTFSS	STATUS,Z
		GOTO	Check_notz
; Compare lower bytes
		MOVLW	LOW _LongPressCount	;
		SUBWF	ButtonCounterL,w	;
Check_notz:
		BTFSS	STATUS,C		;
		GOTO	Check_Exit
; If ButtonCount>_LongPressCount then we're here
		ANDLW	0
		RETURN			; Timeout has been reached
Check_Exit:
		MOVLW	1
		IORLW	0			; Timeout hasn't been reached
		RETURN

;--------------------------------------------------------------------
Pressed:
; update status flags
		BSF	ButtonFlags,_ButtonPressed
		BSF	ButtonFlags,_ButtonCurrentlyPressed
		BCF	ButtonFlags,_ButtonReleased

		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	Pressed01		; not pressed
; pressed
		CALL	ModeButtonCount
		CALL	LongPressCheck
		BTFSS	STATUS,Z
		GOTO	PressedRet		; Count did not reach its limit

		BSF	ButtonFlags,_ButtonTimeout
		CALL	ClearButtonCount
		GOTO	PressedRet
Pressed01:
; change state
		MOVLW	_JitterSuppress_R
		CALL	SetStage
		CALL	ClearButtonCount
		GOTO	PressedRet
PressedRet:
		RETURN

;--------------------------------------------------------------------
JitterSuppress_R:
		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_R01		; not pressed
; pressed
; change state
		MOVLW	_Pressed
		CALL	SetStage
		CALL	ClearButtonCount
		GOTO	JitterSuppress_R_Ret
JitterSuppress_R01:
		CALL	ModeButtonCount
		CALL	JitterSuppressCheck
		BTFSS	STATUS,Z
		GOTO	JitterSuppress_R_Ret	; Count did not reach its limit
; change state
		MOVLW	_Released
		CALL	SetStage
		CALL	ClearButtonCount
;		GOTO	JitterSuppress_R_Ret
JitterSuppress_R_Ret:
		RETURN

;--------------------------------------------------------------------
Released:
; update status flags
		BCF	ButtonFlags,_ButtonCurrentlyPressed
		BSF	ButtonFlags,_ButtonReleased
		BCF	ButtonFlags,_ButtonTimeout

		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	ReleasedRet		; not pressed
; pressed
; change state
		MOVLW	_JitterSuppress_P
		CALL	SetStage
		CALL	ClearButtonCount
ReleasedRet:
		RETURN

;--------------------------------------------------------------------
ClearButtonCount:
		CLRF	ButtonCounterL
		CLRF	ButtonCounterH
		RETURN

;--------------------------------------------------------------------
ModeButtonCount:
		INCFSZ	ButtonCounterL,f
		GOTO	ModeButtonCountRet
		INCF	ButtonCounterH,f
ModeButtonCountRet:
		RETURN

;--------------------------------------------------------------------
HW_ButtonCheck:
; check port state (buttons)
		MOVF	PORTA,w
		MOVWF	temp

		MOVF	temp,w
		XORLW	0xFF
; 1 if a button is pressed
		RETURN

;-------------- Branch - go to specified state ---------------------
Branch:
		MOVLW	_MaxNumberOfStates+1	;number of states
		SUBWF	State,w			;W:=State-nn
		BTFSC	STATUS,C
		GOTO	BranchError		;C=0 if (-)
		MOVF	State,w
		MOVWF	Offset

 		MOVLW	LOW Branch_Table1	;
		ADDWF	Offset,1		; Offset is [00..10h]
		MOVLW	HIGH Branch_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
BranchError:
		MOVLW	0xE1		; 'E1' error code
		GOTO	CriticalError
Branch_Table1:

_Init			EQU	0
			GOTO	Init			;0
_Effect01		EQU	D'1'
			GOTO	Effect01_State
_Effect02		EQU	D'2'
			GOTO	Effect02_State
_Effect03		EQU	D'3'
			GOTO	Effect03_State
_ErrorState		EQU	D'4'
			GOTO	ErrorState
_MaxNumberOfStates	EQU	.5

; Set the state specified in W register
SetState:
			MOVWF	State
			RETURN

;----------------- Initialization on power-on -------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON
			CLRF	PORTA
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		;Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		;Set data direction for PORTB
			BCF	STATUS,RP0

			BCF	PIR1,EEIF
; initialize variables
			MOVLW	0x00
			BTFSS	PORTA,_NotInversion
			MOVLW	0xFF
			CALL	UpdateLEDs

			RETURN

;--------------------------------------------------------------------
Init:
			MOVLW	_Effect01
			CALL	SetState
			CALL	Effect01_Init

; initialize variables for buttons checking routines

			MOVLW	(((1<<_ButtonPressed)|(1<<_ButtonCurrentlyPressed)|(1<<_ButtonReleased)|(1<<_ButtonTimeout))^0xFF)&0xF0
			MOVWF	ModeButtonStage
			MOVWF	SpeedButtonStage

			CALL	ClearModeButtonCounter
			CALL	ClearSpeedButtonCounter

			MOVLW	HIGH	_DelayCounterInit
			MOVWF	L_DelayCounterH
			MOVLW	LOW	_DelayCounterInit
			MOVWF	L_DelayCounterL

			RETURN

;--------------------------------------------------------------------
ClearModeButtonCounter:
			CLRF	ModeButtonCounterH
			CLRF	ModeButtonCounterL
			RETURN

;--------------------------------------------------------------------
ClearSpeedButtonCounter:
			CLRF	SpeedButtonCounterH
			CLRF	SpeedButtonCounterL
			RETURN

;--------------------------------------------------------------------
CriticalError:
			MOVWF	temp
			MOVLW	(1<<_Out0)|(1<<_Out1)|(1<<_Out2)|(1<<_Out3)
			MOVWF	OutRAM
			CALL	ReloadDelayCounter
CriticalError1:
			CLRWDT

			CALL	DecDelayCounter
			BTFSS	STATUS,Z
			GOTO	CriticalError1_Ret	; do nothing

			MOVLW	(1<<_Out0)|(1<<_Out1)|(1<<_Out2)|(1<<_Out3)
			XORWF	OutRAM,f
			MOVF	OutRAM,w
; update output port
			CALL	UpdateOut
			CALL	ReloadDelayCounter
CriticalError1_Ret:

			GOTO	CriticalError1

;--------------------------------------------------------------------
RedLEDon:
			BSF	RAMportA,_RedLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
RedLEDoff:
			BCF	RAMportA,_RedLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN

;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN
;--------------------------------------------------------------------
UpdateLEDs:
			MOVWF	RAMportB
			GOTO	UpdatePortB

;--------------------------------------------------------------------


			END

