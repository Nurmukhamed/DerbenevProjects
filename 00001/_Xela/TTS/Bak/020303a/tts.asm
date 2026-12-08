; Date: 03-Mar-2002 Rev. A
;------ Project 'TEST TELEPHONE STATION' ------
; Status:
; F=9.216MHz
#define CLOCK D'9216000'


#include <p16F877.inc>        ; processor specific variable definitions

	 __CONFIG   _CP_OFF & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _XT_OSC & _WRT_ENABLE_ON & _LVP_OFF & _DEBUG_OFF & _CPD_OFF

			LIST P=16F877

			INCLUDE	"Ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			clrf    PCLATH            ; ensure page bits are cleared
			GOTO	Start		; 0000
;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	RingRelayOff

			CALL	SetScreenOff
WaitForAnyButton:
			CALL	CheckButtons
			ANDLW	(1<<_SelectButton)|(1<<_PlusButton)|(1<<_MinusButton)
			BTFSC	STATUS,Z
			GOTO	WaitForAnyButton

#if 0
	CALL	GetDTMF_w
;	MOVF	CurrentDigit,w
	CALL	SetScreenHex
	CALL	UpdateScreen
#endif
			MOVLW	_Init
			CALL	SetState
;--------------------------------------------------------------------
Main:
			CLRWDT
			CALL	Branch
			GOTO	Main

;--------------------------------------------------------------------
; Fixed Timing: 14 cycles (Not incl. CALL)
Branch:
			MOVLW	_NumberOfStates
			SUBWF	State,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	BranchError		; C=0 if (-)
			MOVF	State,w
			MOVWF	Offset

			MOVLW	LOW Branch_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Branch_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Branch_Table1:
_Init			EQU	0x00
			GOTO	InitState		; 0
_IdleState		EQU	0x01
			GOTO	IdleState		; 1
_OH_State		EQU	0x02
			GOTO	OH_State		; 2
_DoRingState		EQU	0x03
			GOTO	DoRingState		; 3
BranchTable1_End	EQU	$
_NumberOfStates		EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
			MOVLW	_BranchError	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
SetInitState:
			MOVLW	_Init
;--------------------------------------------------------------------
SetState:
			MOVWF	State
			RETURN

;--------------------------------------------------------------------
InitState:
			MOVLW	_IdleState
			CALL	SetState
			RETURN
;--------------------------------------------------------------------
IdleState:
			CALL	GetLineState
			BTFSS	STATUS,Z
			GOTO	IdleState01
; low voltage - change state
			MOVLW	_OH_State
			CALL	SetState
			CALL	SetScreen_OH
			GOTO	IdleStateRet
IdleState01:
			CALL	HW_ButtonCheck
			ANDLW	(1<<_SelectButton)
			BTFSC	STATUS,Z
			GOTO	IdleState02
			CALL	SetScreen_RR
			CALL	DoRing
			CALL	SetScreen_RD
IdleState02:
IdleStateRet:
			RETURN

;--------------------------------------------------------------------
OH_State:
			CALL	GetLineState
			BTFSC	STATUS,Z
			GOTO	OH_State01
; high voltage - change state
			MOVLW	_IdleState
			CALL	SetState
			CALL	SetScreen_RD
			GOTO	OH_StateRet
OH_State01:
			CALL	CheckDTMF_Presense
			BTFSS	STATUS,Z
			GOTO	OH_State02
; 
			CALL	GetDTMF
			CALL	SetScreenHex
			CALL	UpdateScreen
			GOTO	OH_StateRet
OH_State02:
OH_StateRet:
			RETURN

;--------------------------------------------------------------------
; Checks line voltage (status)
; Z flag is set if low line voltage (when PBX connects to the line)
; Timing: 10 commands (including CALL)
GetLineState:
			MOVWF	KeepW		; keep accumulator
			SWAPF	KeepW,f		;

			ANDLW	0x00		; set zero flag
			BTFSC	PORTA,_LS	; 
			ADDLW	0x01		; reset zero flag
			SWAPF	KeepW,w		; restore accumulator
			RETURN

;--------------------------------------------------------------------
DoRingState:
			RETURN

;--------------------------------------------------------------------
DoRing:
			CALL	RingRelayOn
DoRing01:
		MOVLW	0x01
		XORWF	RingState,f
		BTFSS	RingState,0
		GOTO	DoRingUp
	CALL	RedLEDoff
;
; disconnected state
		BSF	RAMportB,_A
		BSF	RAMportB,_B
		BCF	RAMportB,_C
		BCF	RAMportB,_D
		CALL	UpdatePortB
; -+
		BSF	RAMportB,_A
		BCF	RAMportB,_B
		BSF	RAMportB,_C
		BCF	RAMportB,_D
		CALL	UpdatePortB
		CALL	DelayR

		GOTO	DoRingRet
DoRingUp:
	CALL	RedLEDon
; disconnected state
		BSF	RAMportB,_A
		BSF	RAMportB,_B
		BCF	RAMportB,_C
		BCF	RAMportB,_D
		CALL	UpdatePortB
; +-
		BCF	RAMportB,_A
		BSF	RAMportB,_B
		BCF	RAMportB,_C
		BSF	RAMportB,_D
		CALL	UpdatePortB
		CALL	DelayR

DoRingRet:
		CALL	CheckButtons
		MOVWF	temp
		ANDLW	(1<<_SelectButton)
		BTFSS	STATUS,Z
		GOTO	DoRing01

; disconnected state
		BSF	RAMportB,_A
		BSF	RAMportB,_B
		BCF	RAMportB,_C
		BCF	RAMportB,_D
		CALL	UpdatePortB

		CALL	RingRelayOff
	CALL	RedLEDoff

		RETURN


;--------------------------------------------------------------------
DelayR:
; 20ms
			MOVLW	0x01
			MOVWF	DelayTemp2
			MOVLW	D'20'
			GOTO	DelayNNms

Delay100ms01:
#if CLOCK==D'9216000'
; =1000mks=2304 commands
; 2(call)+4+17+23*99+2(return)
			movlw	D'100'
DelayNNms:
			movwf	DelayTemp3
Delay100ms02:
			MOVLW	D'99'
			MOVWF	DelayTemp1
			GOTO	Delay100mks02
Delay100mks01:
			GOTO	$+1
			GOTO	$+1
Delay100mks02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayTemp1,f
			GOTO	Delay100mks01	; 23 commands this cycle

			decfsz	DelayTemp3,f
			goto	Delay100ms02
#else
		ERROR "Unsupported clock speed"
#endif
			DECFSZ	DelayTemp2,f
			GOTO	Delay100ms01

			RETURN

;--------------------------------------------------------------------
CheckSelectButton:
		MOVLW	SelectButtonStage
		CALL	Preprocess
		MOVLW	1<<_SelectButton
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	SelectButtonStage
		GOTO	Postprocess

;--------------------------------------------------------------------
CheckPlusButton:
		MOVLW	PlusButtonStage
		CALL	Preprocess
		MOVLW	1<<_PlusButton
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	PlusButtonStage
		GOTO	Postprocess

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
		MOVLW	_ButtonProcError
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
ClearSelectButtonCounter:
			CLRF	SelectButtonCounterH
			CLRF	SelectButtonCounterL
			RETURN

;--------------------------------------------------------------------
ClearPlusButtonCounter:
			CLRF	PlusButtonCounterH
			CLRF	PlusButtonCounterL
			RETURN

;--------------------------------------------------------------------
ClearMinusButtonCounter:
			CLRF	MinusButtonCounterH
			CLRF	MinusButtonCounterL
			RETURN

;--------------------------------------------------------------------
HW_ButtonCheck:
			MOVF	PORTE,w
			XORLW	(1<<_SelectButton)|(1<<_PlusButton)|(1<<_MinusButton)
			ANDLW	(1<<_SelectButton)|(1<<_PlusButton)|(1<<_MinusButton)
			MOVWF	ButtonState
; 1 if a button is pressed
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if DTMF present
CheckDTMF_Presense:
			ANDLW	0x00
			BTFSS	PORTB,_StD
			ADDLW	0x01		;
			RETURN

;--------------------------------------------------------------------
; out: W=gigit ('0'=0x0A,'1'=0x01,.. '9'=0x09)
; wait until any key pressed
GetDTMF_w:
			BTFSS	PORTB,_StD
			GOTO	GetDTMF_w		; nothing detected - wait
; current digit detected - remember it
GetDTMF:
; tone detected
			BCF	RAMportA,_DTMF_ACK
			CALL	UpdatePortA

			MOVLW	0x04
			MOVWF	TempCount	; counter for 4 bits
			CLRF	CurrentDigit
			GOTO	GetDTMF_w00a
GetDTMF_w00:
			BCF	STATUS,C
			RRF	CurrentDigit,f
GetDTMF_w00a:
			BSF	RAMportA,_DTMF_ACK
			CALL	UpdatePortA
			BTFSC	PORTA,_DTMF_SD
			BSF	CurrentDigit,7
			BCF	RAMportA,_DTMF_ACK
			CALL	UpdatePortA
			DECFSZ	TempCount,f
			GOTO	GetDTMF_w00

			SWAPF	CurrentDigit,f
; now we've got DTMF digit in CurrentDigit

; wait till current digit finished
; Loss of _StD should not be less than 40ms for proper interdigits interval
	CALL	RedLEDon
			CALL	SetDTMF_DropoutTimeout
GetDTMF_w01a:
			CALL	ClearElapsedTime
GetDTMF_w01:
			BTFSC	PORTB,_StD
			GOTO	GetDTMF_w01a

			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	GetDTMF_w01
; timeout
	CALL	RedLEDoff
; got required interval
			MOVF	CurrentDigit,w
; prepare for the next digit
; return current
			BCF	STATUS,Z
			RETURN
		
;--------------------------------------------------------------------
_DTMF_DropoutTimeout	EQU	D'2975'		; 5950 = about 40ms ???
SetDTMF_DropoutTimeout:
;			MOVLW	0x00
;			MOVWF	TimeoutG
		CLRF	TimeoutG
			MOVLW	HIGH	_DTMF_DropoutTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_DTMF_DropoutTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearElapsedTime:
			CLRF	ElapsedTimeG
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCFSZ	ElapsedTimeH,f
			GOTO	IncElapsedTimeRet
			INCF	ElapsedTimeG,f
			RETURN
IE0:
			GOTO	IncElapsedTimeRet
IncElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
; Fixed timing: 25 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	TimeoutG,w		;
			SUBWF	ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,C
			GOTO	TE_ExitG		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSS	STATUS,Z
			GOTO	TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
			NOP
; Compare higher bytes
; 18 cycles (incl. CALL)
;TimeoutCheck:
			MOVF	TimeoutH,w		;
			SUBWF	ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,C
			GOTO	TE_Exit01		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSC	STATUS,Z
			GOTO	CompareL
			GOTO	Timeout01		; ElapsedTimeH>SpecifiedTimeH
Timeout01:
			GOTO	$+1
			GOTO	Timeout
TE_TimeoutG:
			GOTO	$+1
TE_ExitG:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
TE_Exit01:
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	TE_Exit
CompareL:
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
Timeout:
			NOP
			ANDLW	0x00
			RETURN			; Timeout has been reached
TE_Exit:
			MOVLW	0x01
			IORLW	0x00		; Timeout hasn't been reached
			RETURN

;--------------------------------------------------------------------
SetScreenOff:
			MOVLW	_MinusSign
			CALL	GetLED_Digit
			MOVWF	LED_DataH
			MOVWF	LED_DataL
			GOTO	UpdateScreen

;--------------------------------------------------------------------
RingRelayOff:
			BCF	RAMportB,_RingOn
			GOTO	UpdatePortB

;--------------------------------------------------------------------
RingRelayOn:
			BSF	RAMportB,_RingOn
			GOTO	UpdatePortB

;--------------------------------------------------------------------
SetScreen_RD:
			MOVLW	_r_Sign
			CALL	GetLED_Digit
			MOVWF	LED_DataH
			MOVLW	0x0D		; 'd'
			CALL	GetLED_Digit
			MOVWF	LED_DataL
			GOTO	UpdateScreen

;--------------------------------------------------------------------
SetScreen_RR:
			MOVLW	_r_Sign
			CALL	GetLED_Digit
			MOVWF	LED_DataH
			MOVWF	LED_DataL
			GOTO	UpdateScreen

;--------------------------------------------------------------------
SetScreen_OH:
			MOVLW	0x00
			CALL	GetLED_Digit
			MOVWF	LED_DataH
			MOVLW	_H_Sign		; 'H'
			CALL	GetLED_Digit
			MOVWF	LED_DataL
			GOTO	UpdateScreen

;--------------------------------------------------------------------
SetScreenHex:
			MOVWF	LED_temp

			SWAPF	LED_temp,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_DataH

			MOVF	LED_temp,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_DataL
			RETURN

;--------------------------------------------------------------------
DisplayOff:
			CLRF	PORTC
			CLRF	PORTD
			RETURN

;--------------------------------------------------------------------
UpdateScreen:
			MOVF	LED_DataL,w
			MOVWF	RAMportC
			CALL	UpdatePortC
			MOVF	LED_DataH,w
			MOVWF	RAMportD
			CALL	UpdatePortD
			RETURN

;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
			CALL	RingRelayOff
CriticalError01:
			CALL	RedLEDon
			MOVF	ErrorCode,w
			CALL	SetScreenHex
			CALL	UpdateScreen
			CALL	DelayR			; 20ms
			CALL	RedLEDoff
			CALL	DisplayOff
			CALL	DelayR			; 20ms
			GOTO	CriticalError01

;--------------------------------------------------------------------
RedLEDon:
			BSF	RAMportB,_RedLED
			GOTO	UpdatePortB

;--------------------------------------------------------------------
RedLEDoff:
			BCF	RAMportB,_RedLED
			GOTO	UpdatePortB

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
;------- Update PortC based on memory mirror cell ------------
UpdatePortC:
			MOVWF	RAMportCtemp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	RAMportCtemp,w
			RETURN

;--------------------------------------------------------------------
;------- Update PortD based on memory mirror cell ------------
UpdatePortD:
			MOVWF	RAMportDtemp
			MOVF	RAMportD,w
			MOVWF	PORTD
			MOVF	RAMportDtemp,w
			RETURN

;--------------------------------------------------------------------
; out: ButonState
; if one of the buttons pressed then corresponding bit set.
CheckButtons:
			MOVF	PORTE,w
			XORLW	(1<<_SelectButton)|(1<<_PlusButton)|(1<<_MinusButton)
			ANDLW	(1<<_SelectButton)|(1<<_PlusButton)|(1<<_MinusButton)
			MOVWF	ButtonState
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
			BSF	STATUS,RP0	; select bank 1
; configure AN0..AN7 for digital operation
			MOVLW	(1<<ADFM)|(1<<PCFG1)|(1<<PCFG2)	; B'10000110'
			MOVWF	ADCON1

			MOVLW	_Init_A1
			MOVWF	PORTA		; TRISA
			MOVLW	_Init_B
			MOVWF	PORTB		; TRISB
			MOVLW	_Init_C
			MOVWF	PORTC		; TRISC
			MOVLW	_Init_D
			MOVWF	PORTD		; TRISD
			MOVLW	_Init_E
			MOVWF	PORTE		; TRISE
			BCF	STATUS,RP0	; select bank 0

; initialize variables for buttons checking routines
			MOVLW	(((1<<_ButtonPressed)|(1<<_ButtonCurrentlyPressed)|(1<<_ButtonReleased)|(1<<_ButtonTimeout))^0xFF)&0xF0
			MOVWF	SelectButtonStage
			MOVWF	PlusButtonStage
			MOVWF	MinusButtonStage

			CALL	ClearSelectButtonCounter
			CALL	ClearPlusButtonCounter
			CALL	ClearMinusButtonCounter

			RETURN
;--------------------------------------------------------------------
GetLED_Digit:
			MOVWF	LED_Digit
;			MOVF	LED_Digit,w		; check for range
			SUBLW	LED_Table1_end-LED_Table1-1
			BTFSS	STATUS,C
			GOTO	LEDerror		;C=0 if (-)
			MOVF	LED_Digit,w
LEDok1:
			MOVWF	Offset
			GOTO	LED1

LEDerror:		MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
			GOTO	LEDok1

LED1:
			MOVLW	LOW LED_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH LED_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
LED2:
			MOVWF	PCL			; load computed offset in PCL
LED_Table1:
			RETLW	B'00111111'		; 0	00
			RETLW	B'00000110'		; 1	01
			RETLW	B'01011011'		; 2	02
			RETLW	B'01001111'		; 3	03
			RETLW	B'01100110'		; 4	04
			RETLW	B'01101101'		; 5	05
			RETLW	B'01111101'		; 6	06
			RETLW	B'00100111'		; 7	07
			RETLW	B'01111111'		; 8	08
			RETLW	B'01101111'		; 9	09
			RETLW	B'01110111'		; A	0A
			RETLW	B'01111100'		; b	0B
			RETLW	B'00111001'		; c	0C
			RETLW	B'01011110'		; d	0D
			RETLW	B'01111001'		; e	0E
			RETLW	B'01110001'		; f	0F
			RETLW	B'00000000'		; ' '	10
			RETLW	B'01000000'		; '-'	11
			RETLW	B'01010000'		; 'r'	12
			RETLW	B'01010100'		; 'n'	13
			RETLW	B'01100011'		; 'o' (upper)	14
			RETLW	B'01110110'		; 'H'	15
			RETLW	B'00111110'		; 'U'	16 Out of Range
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_r_Sign			EQU	12h			; 'r'
_o_Sign			EQU	13h			; 'o'
_n_Sign			EQU	14h			; 'n'
_H_Sign			EQU	15h			; 'H'
_U_Sign			EQU	16h			; 'U'

;--------------------------------------------------------------------

			END

