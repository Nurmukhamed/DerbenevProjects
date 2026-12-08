; Date: 13-Mar-2002 Rev. A
; <CBU Project>
; Status: initial

; Schematics: n/a

; F=4MHz 
; 1 command=1 mks
#define CLOCK D'4000000'
#define DEBUG	0
 
; for serial communications
; 0 for HIN202
#define T_TX_INVERTED	0
#define T_RX_INVERTED	0

#define	VERSION_STRING0 '1'
#define	VERSION_STRING1 '0'
#define	VERSION_STRING2 '0'
#define	VERSION_STRING3 'i'

#define PARITY	0

			TITLE	"Project"
			LIST P=16F873
#include <p16F873.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _XT_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_OFF & _PWRTE_ON

			INCLUDE	"const.asm"
			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"

			ORG	0x0000

			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0000

			ORG	0x0004
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
#if 0
	MOVLW	_EE_WriteError
	GOTO	CriticalError
	CALL	V60_On
TEST:
	MOVLW	's'
	CALL	T_SendChar
	CALL	GetDTMF_w
	ADDLW	'0'
	CALL	T_SendChar
	GOTO	TEST
#endif

			CALL	CheckTerminalActivity
			BTFSC	STATUS,Z
			CALL	TerminalMenu	; data on PC serial port detected

			CALL	StartupLED_Flash
			CALL	ReadNVRAM
			CALL	RedLEDon
;--------------------------------------------------------------------
; set initial state
			CALL	SetInitState
;--------------------------------------------------------------------
Begin:
			CLRWDT
			CALL	Branch
			GOTO	Begin

;--------------------------------------------------------------------
Test:
			CALL	RedLEDon
Test1:
			CALL	V60_On
		MOVLW	'1'
		CALL	T_SendChar
			CALL	Delay500ms
;			CALL	V60_Off
		MOVLW	'0'
		CALL	T_SendChar
			CALL	Delay500ms
			GOTO	Test1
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
_WaitingForPBXup	EQU	0x01
			GOTO	WaitingForPBXup		; 1
_WaitingForPBXnumber	EQU	0x02
			GOTO	WaitingForPBXnumber	; 2
_WaitingForCallback	EQU	0x03
			GOTO	WaitingForCallback	; 3
_Dialout		EQU	0x04
			GOTO	Dialout			; 4
_WaitingForFinish	EQU	0x05
			GOTO	WaitingForFinish	; 5
BranchTable1_End	EQU	$
_NumberOfStates		EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
			MOVLW	_BranchError	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
; out: Z=1 when data detected
CheckTerminalActivity:
			CALL	SetWaitTerminalTimeout
			CALL	ClearElapsedTime
CheckTerminalActivity01:
			CALL	CheckT_RX_Status
			BTFSS	STATUS,Z
			GOTO	CheckTerminalActivityOn
; no terminal activity
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z		; 1
			GOTO	CheckTerminalActivity01
; if timeout - no data detected
			GOTO	ReturnOne
CheckTerminalActivityOn:
			GOTO	ReturnZero
;--------------------------------------------------------------------
ReturnZero:
			ANDLW	0x00	; set zero flag
			RETURN
			
;--------------------------------------------------------------------
ReturnOne:
			MOVLW	0x01
UpdateZeroFlag:
			IORLW	0x00
			RETURN


;--------------------------------------------------------------------
SetInitState:
			MOVLW	_Init
			GOTO	SetState
;--------------------------------------------------------------------
SetState:
			MOVWF	State
			RETURN

;--------------------------------------------------------------------
InitState:
; flash LED
			BTFSC	Flag,_FlashLED
			GOTO	InitState01
; 
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	InitState02
; if timeout
			CALL	SetLED_On1Timeout
			CALL	ClearElapsedTime
			BSF	Flag,_FlashLED
			CALL	RedLEDon
			GOTO	InitState02
InitState01:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	InitState02

			CALL	SetLED_Off1Timeout
			CALL	ClearElapsedTime
			BCF	Flag,_FlashLED
			CALL	RedLEDoff
			GOTO	InitState02
InitState02:

			CALL	OH_Off
			CALL	LineMonitor
			BTFSC	STATUS,Z
			GOTO	InitStateRet
; high voltage in the Line
; activate 60V for PBX line
			CALL	V60_On
			CALL	ClearElapsedTime
; change state
			MOVLW	_WaitingForPBXup
			CALL	SetState
InitStateRet:
			RETURN

;--------------------------------------------------------------------
WaitingForPBXup:
; flash LED - begin
			BTFSC	Flag,_FlashLED
			GOTO	WaitingForPBXup01
; 
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	WaitingForPBXup02
; if timeout
			CALL	SetLED_OnTimeout
			CALL	ClearElapsedTime
			BSF	Flag,_FlashLED
			CALL	RedLEDon
			GOTO	WaitingForPBXup02
WaitingForPBXup01:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	WaitingForPBXup02

			CALL	SetLED_OffTimeout
			CALL	ClearElapsedTime
			BCF	Flag,_FlashLED
			CALL	RedLEDoff
			GOTO	WaitingForPBXup02
WaitingForPBXup02:
; flash LED - end
			CALL	GetPBX_PortStatus
			BTFSS	STATUS,Z
			GOTO	WaitingForPBXup03
; low voltage
			GOTO	WaitingForPBXupRet
WaitingForPBXup03:
			CALL	RedLEDoff
			MOVLW	_WaitingForPBXnumber
			CALL	SetState
WaitingForPBXupRet:
			RETURN

;--------------------------------------------------------------------
WaitingForPBXnumber:
#if 0
			BTFSC	PORTA,_DTMF_DET_SD
			GOTO	WaitingForPulse03	; tone detected

			CALL	DialToneGen		; 2661 (425Hz)
			BTFSC	STATUS,Z
			GOTO	WaitingForPBXnumber00	; high voltage
			CALL	TimeoutCheck		; 25
			BTFSS	STATUS,Z		; 1
			GOTO	WaitingForPulse02	; 2
; if timeout
			CALL	ClearSoundBit
; change state
			CALL	RedLEDoff
			CALL	SetDoBusySignalTimeout
			CALL	ClearElapsedTime
			CALL	NothingDialedInit
			CALL	SetNothingDialedState
			GOTO	WaitingForPulseRet
WaitingForPBXnumber02:
			CALL	IncElapsedTime		; 9
			GOTO	WaitingForPulseRet	; 2+25(main)
WaitingForPBXnumber03:
			CALL	ClearSoundBit

			MOVLW	_GotTone
			CALL	SetState

			CALL	ClearElapsedTime
			GOTO	WaitingForPulse00a
WaitingForPBXnumberRet:
#endif
			RETURN

;--------------------------------------------------------------------
WaitingForCallback:
			RETURN

;--------------------------------------------------------------------
Dialout:
			RETURN

;--------------------------------------------------------------------
WaitingForFinish:
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if Low Voltage in the Line port
LineMonitor:
			BTFSS	PORTB,_LLS
			GOTO	ReturnOne
			GOTO	ReturnZero

;--------------------------------------------------------------------
; out: zero flag is set if Low Voltage
GetPBX_PortStatus:
			BTFSC	PORTC,_PLS
			GOTO	ReturnOne
			GOTO	ReturnZero

;--------------------------------------------------------------------
StartupLED_Flash:
			CALL	RedLEDon
			CALL	Delay500ms
			CALL	RedLEDoff
			CALL	Delay500ms
			CALL	RedLEDon
			CALL	Delay500ms
			CALL	RedLEDoff
			CALL	Delay500ms
			RETURN

;--------------------------------------------------------------------
; in: W=digit code (0x1..0xA)
DTMF_Gen:
			MOVWF	DTMF_Code
			CALL	GetDTMF_Mask
			MOVWF	BitMask
			MOVF	DTMF_Code,w
			CALL	GetScanMask
			MOVWF	ScanMask
; reprogram PORTC to out according to the mask
;			MOVF	BitMask,w
;			ANDLW	_Init_C1
			MOVLW	0xFF
			XORWF	ScanMask,w
			ANDLW	_Init_C1
			ANDWF	BitMask,w
			MOVWF	PORTC
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0


			MOVLW	0xFF
			XORWF	ScanMask,w
			ANDWF	PORTC,w
			ANDWF	BitMask,w
			MOVWF	PORTC

	CALL	Delay50ms
#if 0
#if CLOCK!=D'4000000'
	ERROR	"Unsupported Clock Frequency"
#endif
_DTMF_DelayConst	EQU	D'2000'		; for 40ms=2000*20mks
			MOVLW	HIGH	_DTMF_DelayConst
			MOVWF	DelayCounterH
			MOVLW	LOW	_DTMF_DelayConst
			MOVWF	DelayCounterL
DTMF_Gen01:
; transfer level from input (C) to output (R) just like for usual keyscan
			MOVF	PORTC,w
			ANDWF	ScanMask,w
			BTFSC	STATUS,Z
			GOTO	Level0
; Level1
			MOVLW	0xFF
			XORWF	BitMask,w
			IORWF	PORTC,f
			GOTO	CCC1
Level0:
			MOVF	BitMask,w
			ANDWF	PORTC,f
			GOTO	CCC1
CCC1:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			DECF	DelayCounterL,f
			MOVLW	0xFF
			SUBWF	DelayCounterL,w
			BTFSS	STATUS,Z
			GOTO	DTMF_Gen02
			DECF	DelayCounterH,f
			MOVLW	0xFF
			SUBWF	DelayCounterH,w
			BTFSS	STATUS,Z
			GOTO	DTMF_Gen01
			GOTO	DTMF_Gen03
DTMF_Gen02:
			NOP
			GOTO	$+1
			GOTO	DTMF_Gen01
DTMF_Gen03:
#endif
; reprogram PORTC to original state
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_C1
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

;		CALL	Delay50ms

			RETURN

;--------------------------------------------------------------------
GetDTMF_Mask:
			MOVWF	temp
			MOVF	temp,f
			BTFSC	STATUS,Z
			GOTO	BranchError
			MOVLW	D'12'+1	;number of digits in DTMF
			SUBWF	temp,w			;W:=temp-nn
			BTFSC	STATUS,C
			GOTO	BranchError		;C=0 if (-)
			MOVF	temp,w
			MOVWF	Offset

	 		MOVLW	LOW DTMF_MaskTable1	;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH DTMF_MaskTable1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
DTMF_MaskTable1:
			RETLW	0x00		; not used
			RETLW	(1<<_R1)^0xFF
			RETLW	(1<<_R1)^0xFF
			RETLW	(1<<_R1)^0xFF
			RETLW	(1<<_R2)^0xFF
			RETLW	(1<<_R2)^0xFF
			RETLW	(1<<_R2)^0xFF
			RETLW	(1<<_R3)^0xFF
			RETLW	(1<<_R3)^0xFF
			RETLW	(1<<_R3)^0xFF
			RETLW	(1<<_R4)^0xFF
			RETLW	(1<<_R4)^0xFF
			RETLW	(1<<_R4)^0xFF

;--------------------------------------------------------------------
GetScanMask:
			MOVWF	temp
			MOVF	temp,f
			BTFSC	STATUS,Z
			GOTO	BranchError
			MOVLW	D'12'+1	;number of digits in DTMF
			SUBWF	temp,w			;W:=temp-nn
			BTFSC	STATUS,C
			GOTO	BranchError		;C=0 if (-)
			MOVF	temp,w
			MOVWF	Offset

	 		MOVLW	LOW DTMF_ScanTable1	;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH DTMF_ScanTable1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
DTMF_ScanTable1:
			RETLW	0x00		; not used
			RETLW	(1<<_C1)
			RETLW	(1<<_C2)
			RETLW	(1<<_C3)
			RETLW	(1<<_C1)
			RETLW	(1<<_C2)
			RETLW	(1<<_C3)
			RETLW	(1<<_C1)
			RETLW	(1<<_C2)
			RETLW	(1<<_C3)
			RETLW	(1<<_C2)
			RETLW	(1<<_C1)
			RETLW	(1<<_C3)

;--------------------------------------------------------------------
_LED_Off1Timeout	EQU	D'10000'		;
_LED_Off1TimeoutG	EQU	D'0'
SetLED_Off1Timeout:
			MOVLW	_LED_Off1TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_Off1Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_Off1Timeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_LED_On1Timeout		EQU	D'10000'		;
_LED_On1TimeoutG	EQU	D'0'
SetLED_On1Timeout:
			MOVLW	_LED_On1TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_On1Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_On1Timeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_LED_OffTimeout		EQU	D'32000'		;
_LED_OffTimeoutG	EQU	D'0'
SetLED_OffTimeout:
			MOVLW	_LED_OffTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_OffTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_OffTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_LED_OnTimeout		EQU	D'800'		;
_LED_OnTimeoutG		EQU	D'0'
SetLED_OnTimeout:
			MOVLW	_LED_OnTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_OnTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_OnTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_WaitTerminalTimeout	EQU	0x8000		;
SetWaitTerminalTimeout:
			MOVLW	0x00
			MOVWF	TimeoutG
			MOVLW	HIGH	_WaitTerminalTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WaitTerminalTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_DTMF_DropoutTimeout	EQU	D'1291'
SetDTMF_DropoutTimeout:
			MOVLW	0x00
			MOVWF	TimeoutG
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
; if term key pressed then return with zero flag set
GetDTMF_wt:
			CLRF	CurrentDigit
			CALL	CheckT_RX_Status
			BTFSS	STATUS,Z
			GOTO	ReturnZero
			BTFSS	PORTA,_DTMF_DET_Est
			GOTO	GetDTMF_wt		; nothing detected - wait
			GOTO	GetDTMF_wk

; out: W=gigit ('0'=0x0A,'1'=0x01,.. '9'=0x09)
; wait until any key pressed
GetDTMF_w:
			BTFSS	PORTA,_DTMF_DET_Est
			GOTO	GetDTMF_w		; nothing detected - wait
; current digit detected - remember it
; tone detected
GetDTMF_wk:
			BCF	RAMportA,_DTMF_DET_Ack
			CALL	UpdatePortA

			MOVLW	0x04
			MOVWF	TempCount	; counter for 4 bits
			CLRF	CurrentDigit
			GOTO	GetDTMF_w00a
GetDTMF_w00:
			BCF	STATUS,C
			RRF	CurrentDigit,f
GetDTMF_w00a:
			BSF	RAMportA,_DTMF_DET_Ack
			CALL	UpdatePortA
			BTFSC	PORTA,_DTMF_DET_SD
			BSF	CurrentDigit,7
			BCF	RAMportA,_DTMF_DET_Ack
			CALL	UpdatePortA
			DECFSZ	TempCount,f
			GOTO	GetDTMF_w00
			SWAPF	CurrentDigit,f
; now we've got DTMF digit in CurrentDigit
; wait till current digit finished
; Loss of _StD should not be less than 40ms for proper interdigits interval
			CALL	SetDTMF_DropoutTimeout
	call RedLEDon
GetDTMF_w01a:
			CALL	ClearElapsedTime
GetDTMF_w01:
			BTFSC	PORTA,_DTMF_DET_Est
			GOTO	GetDTMF_w01a

			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	GetDTMF_w01
; timeout
GetDTMF_w02:
; got required interval
	call RedLEDoff
			MOVF	CurrentDigit,w
; prepare for the next digit
; return current
			BCF	STATUS,Z
			RETURN
		
;--------------------------------------------------------------------
CheckT_RX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x01
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			MOVLW	0x00
			IORLW	0x00		; check for zero
			SWAPF	temp,w		; no flags affected
			RETURN

;--------------------------------------------------------------------
; Controller to PC terminal communications
; get character from serial port
; _TRX pin on PORTB
T_GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
T_SW_GetCharW_:
			CLRWDT
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			GOTO	T_SW_GetCharW_
T_GetChar_:
#if PARITY
			BSF	Flag,_Parity
#endif
			CLRF	RX_TempChar
			CALL	RS232_DelayH
; check RX line
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			GOTO	T_RX_Error_
			CALL	RS232_Delay2R
; Get 8 bits
; 0
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,0
			CALL	RS232_Delay2R
; 1
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,1
			CALL	RS232_Delay2R
; 2
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,2
			CALL	RS232_Delay2R
; 3
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,3
			CALL	RS232_Delay2R
; 4
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,4
			CALL	RS232_Delay2R
; 5
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,5
			CALL	RS232_Delay2R
; 6
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,6
			CALL	RS232_Delay2R
; 7
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,7
			CALL	RS232_Delay2R

#if PARITY
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BCF	Flag,_Parity
			CALL	RS232_Delay2R
#endif
; Check Stop bit - should be always 1
#if T_RX_INVERTED
			BTFSC	PORTB,_TRX
#else
			BTFSS	PORTB,_TRX
#endif
			GOTO	T_RX_Error_

#if PARITY
; calculate parity bit
			MOVF	RX_TempChar,w
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f

; check parity validity
			MOVF	temp,w
			XORWF	Flag,w
			ANDLW	0x01
			BTFSS	STATUS,Z
			GOTO	T_RX_Error_
; do nothing
#endif
T_RX_Error_:
			MOVF	RX_TempChar,w
			RETURN

;--------------------------------------------------------------------
; Controller to PC terminal communications
; _TTX pin on PORTB
;--------------------------------------------------------------------
; send char to serial port
T_SendChar:
; software implemented serial communications

			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

#if PARITY
; Calculate parity bit (if needed)
			BCF	Flag,_Parity
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f
			BTFSS	temp,0
			BSF	Flag,_Parity	; set parity bit
#endif
; Send 'Start' bit
			ANDLW	0x00
			CALL	T_TX_Out_

			MOVLW	0x01
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			CALL	T_TX_Out_

#if PARITY
; send PARITY bit
			MOVLW	(1<<_Parity)	; just test bit
			ANDWF	Flag,w
			CALL	T_TX_Out_
#endif
; Send 'Stop' bit
			MOVLW	0x01
			BCF	STATUS,Z
			CALL	T_TX_Out_
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
T_TX_Out_:
#if T_TX_INVERTED
			BTFSC	STATUS,Z		; *
#else
			BTFSS	STATUS,Z		; *
#endif
			GOTO	T_TX_OUT01_
			NOP
			BCF	RAMportB,_TTX
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	RS232_Delay2T
T_TX_OUT01_:		
			BSF	RAMportB,_TTX
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	RS232_Delay2T

;--------------------------------------------------------------------
RS232_Delay2R:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	RS232_Delay2T
;--------------------------------------------------------------------
RS232_Delay2T:
; delay for one period of required frequency
#if CLOCK==D'4000000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 104 commands ; half of it is here
			MOVLW	.8
			MOVWF	temp
RS232_Delay2T_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			CLRWDT		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2T_01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN
;--------------------------------------------------------------------
; 49 clk = 52-3
RS232_DelayH:
; delay half of period of required frequency
#if CLOCK==D'4000000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 104 commands ; half of it is here
			MOVLW	.4
			MOVWF	temp
RS232_DelayH_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			CLRWDT		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_DelayH_01	;
			NOP		;

			GOTO	$+1
			NOP
;#endif
			RETURN

;------------------ Initialization on power-on ----------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON
			CLRF	PORTA

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C1
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

#if T_TX_INVERTED
			MOVLW	0x00	; (1<<_TX1)	;^
#else
			MOVLW	1<<_TTX
#endif
			MOVWF	RAMportB
			MOVWF	PORTB

; initialize variables
			CALL	SetLED_Off1Timeout
			CALL	ClearElapsedTime
			RETURN

;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
			CALL	V60_Off
			CALL	OH_Off
; Dispaly error message on the terminal
			MOVLW	HIGH	ErrorMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	ErrorMessageString
			MOVWF	DataSetAddrL
			MOVLW	_ErrorMessageStringLength
			MOVWF	DataSetLength

			CALL	DisplayMessage
			MOVF	ErrorCode,w
			CALL	DisplayHexValue
CriticalError01:
			CALL	RedLEDon
			CALL	Delay50ms
			CALL	RedLEDoff
			CALL	Delay50ms
			GOTO	CriticalError01
			GOTO	CriticalError

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			CALL	DisplayHex01
; Process lower 4 Bits
			MOVF	HexValue,w
			CALL	DisplayHex01
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	NumberL
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	NumberL1
NumberL:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1:
			GOTO	T_SendChar

;--------------------------------------------------------------------
_Delay40ms		EQU	D'800'	; in 50-mks intervals
Delay40ms:
			MOVLW	HIGH	_Delay40ms
			MOVWF	DelayCounterH
			MOVLW	LOW	_Delay40ms
			MOVWF	DelayCounterL
			GOTO	Delay500ms01

;--------------------------------------------------------------------
_Delay50ms		EQU	D'1000'	; in 50-mks intervals
Delay50ms:
			MOVLW	HIGH	_Delay50ms
			MOVWF	DelayCounterH
			MOVLW	LOW	_Delay50ms
			MOVWF	DelayCounterL
			GOTO	Delay500ms01

;--------------------------------------------------------------------
_Delay500ms		EQU	D'10000'	; in 50-mks intervals
Delay500ms:
			MOVLW	HIGH	_Delay500ms
			MOVWF	DelayCounterH
			MOVLW	LOW	_Delay500ms
			MOVWF	DelayCounterL
Delay500ms01:
			CALL	Delay37mks
			DECF	DelayCounterL,f
			MOVLW	0xFF
			SUBWF	DelayCounterL,w
			BTFSS	STATUS,Z
			GOTO	Delay500ms02
			DECF	DelayCounterH,f
			MOVLW	0xFF
			SUBWF	DelayCounterH,w
			BTFSS	STATUS,Z
			GOTO	Delay500ms03
			GOTO	Delay500msRet
Delay500ms02:
			GOTO	$+1
			GOTO	$+1
			NOP
Delay500ms03:
			GOTO	Delay500ms01
Delay500msRet:
			RETURN

;--------------------------------------------------------------------
; 50 cycles (including CALL)
Delay50mks:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			NOP
Delay37mks:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
V60_On:
			BSF	RAMportB,_V60_On
			GOTO	UpdatePortB
;--------------------------------------------------------------------
V60_Off:
			BCF	RAMportB,_V60_On
			GOTO	UpdatePortB
;--------------------------------------------------------------------
; zero flag is set if low voltage
GetV60_State:
			BTFSC	RAMportB,_V60_On
			GOTO	ReturnOne
			GOTO	ReturnZero

;--------------------------------------------------------------------
OH_On:			BCF	RAMportA,_NotOH_Out
			GOTO	UpdatePortA

;--------------------------------------------------------------------
OH_Off:			BSF	RAMportA,_NotOH_Out
			GOTO	UpdatePortA

;--------------------------------------------------------------------
; zero flag is set if OH=off
GetOH_State:
			BTFSS	RAMportA,_NotOH_Out
			GOTO	ReturnOne
			GOTO	ReturnZero

;--------------------------------------------------------------------
VoiceConnect_On:	BSF	RAMportA,_ConnectLines
			GOTO	UpdatePortA

;--------------------------------------------------------------------
VoiceConnect_Off:	BCF	RAMportA,_ConnectLines
			GOTO	UpdatePortA

;--------------------------------------------------------------------
; zero flag is set if OH=off
GetVoiceConnectState:
			BTFSC	RAMportA,_ConnectLines
			GOTO	ReturnOne
			GOTO	ReturnZero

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
ReadNVRAM:
			MOVLW	EE_Buffer
			MOVWF	FSR
			CLRF	EE_Address
; check for signature
			CALL	EE_Read
			MOVWF	INDF
			SUBLW	0x55
			BTFSS	STATUS,Z
			GOTO	SignatureError
			INCF	FSR,f
			INCF	EE_Address,f
			CALL	EE_Read
			MOVWF	INDF
			SUBLW	0xAA
			BTFSS	STATUS,Z
			GOTO	SignatureError
			INCF	FSR,f
			INCF	EE_Address,f
ReadNVRAM_01:
			CALL	EE_Read
			MOVF	EE_Data,w
			MOVWF	INDF
			INCF	FSR,f
			INCF	EE_Address,f
			MOVLW	_EE_BufferLength
			SUBWF	EE_Address,w
			BTFSS	STATUS,Z
			GOTO	ReadNVRAM_01
			RETURN
SignatureError:
; reinitialize EEPROM with default settings
; prepare buffer
			MOVLW	EE_Buffer
			MOVWF	FSR
; set signature
			MOVLW	0x55
			MOVWF	INDF
			INCF	FSR,f

			MOVLW	0xAA
			MOVWF	INDF
; set "" for dialout number
			MOVLW	EE_Buffer+DialoutBuffer
			MOVWF	FSR
			MOVLW	0x00
			MOVWF	INDF
; set default Subscriber ID to ""
			MOVLW	EE_Buffer+SubscriberID
			MOVWF	FSR
			MOVLW	0x00
			MOVWF	INDF
			CALL	WriteNVRAM
			RETURN

;--------------------------------------------------------------------
WriteNVRAM:
#if 1
; for visual confirmation
			CALL	RedLEDon
			CALL	Delay40ms
#endif
			CALL	RedLEDoff

			MOVLW	EE_Buffer
			MOVWF	FSR
			CLRF	EE_Address
WriteNVRAM_01:
			MOVF	INDF,w
			MOVWF	EE_Data
			CALL	EE_Write
; verify written data
			CALL	EE_Read
			MOVF	EE_Data,w
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	WriteNVRAM_Error

			INCF	FSR,f
			INCF	EE_Address,f
			MOVLW	EE_Buffer+_EE_BufferLength
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	WriteNVRAM_01

			GOTO	WriteNVRAM_Ret
WriteNVRAM_Error:
			MOVLW	_EE_WriteError
			GOTO	CriticalError
WriteNVRAM_Ret:
			RETURN

;--------------------------------------------------------------------
; in: EE_Address, EE_Data
; for PIC16F873
EE_Write:
			BCF	STATUS,RP0
			MOVF	EE_Address,w
			BSF	STATUS,RP1	; bank 2
			MOVWF	EEADR
			BCF	STATUS,RP0
			BCF	STATUS,RP1	; bank 0
			MOVF	EE_Data,w
			BSF	STATUS,RP1	; bank2
			MOVWF	EEDATA
			BSF	STATUS,RP0	; bank 3
; write procedure
			BCF	EECON1,EEPGD	; select data memory
			BSF	EECON1,WREN	; enable write

;			BCF	INTCON,GIE	; disable int
			MOVLW	0x55
			MOVWF	EECON2
			MOVLW	0xAA
			MOVWF	EECON2
			BSF	EECON1,WR
;			BSF	INTCON,GIE	; enable int

; wait for WRITE to complete
EE_WriteW:
			CLRWDT
			BTFSC	EECON1,WR	; check if write complete
			GOTO	EE_WriteW
;			BTFSS	PIR2,EEIF
;			GOTO	EE_WriteW
; clear interrupt flag
			BCF	STATUS,RP1	; set bank 
			BCF	STATUS,RP0	; set bank 0
			BCF	PIR2,EEIF
			BSF	STATUS,RP1	; bank2
			BCF	EECON1,WREN	; disable write
			BCF	STATUS,RP1	; bank0
			RETURN

;--------------------------------------------------------------------
EE_Read:
			MOVF	EE_Address,w
			BSF	STATUS,RP1
			BCF	STATUS,RP0	; bank 2
			MOVWF	EEADR
			BSF	STATUS,RP0	; bank 3
			BCF	EECON1,EEPGD	; point to data memory
			BSF	EECON1,RD
			BCF	STATUS,RP0	; bank 2
			MOVF	EEDATA,w
			BCF	STATUS,RP1	; bank 0
			MOVWF	EE_Data
			RETURN

;--------------------------------------------------------------------
TerminalMenu:
			CALL	RedLEDon
			MOVLW	HIGH	ID_String
			MOVWF	DataSetAddrH
			MOVLW	LOW	ID_String
			MOVWF	DataSetAddrL
			MOVLW	_ID_StringLength
			MOVWF	DataSetLength

			CALL	DisplayMessage
			CALL	RedLEDoff
TerminalMenu01:
			CALL	T_GetChar
			MOVWF	SelectCode

			MOVLW	' '
			SUBWF	SelectCode,w
			BTFSC	STATUS,Z
			GOTO	TerminalMenu01

			MOVLW	'1'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TerminalMenu02
			CALL	ConfigMenu
			GOTO	TerminalMenu
TerminalMenu02:
			MOVLW	'2'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TerminalMenu03
			CALL	TestMenu
			GOTO	TerminalMenu
TerminalMenu03:
			MOVLW	'3'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TerminalMenu
			RETURN

;--------------------------------------------------------------------
ConfigMenu:
			CALL	RedLEDon
			MOVLW	HIGH	CurrentConfigString
			MOVWF	DataSetAddrH
			MOVLW	LOW	CurrentConfigString
			MOVWF	DataSetAddrL
			MOVLW	_CurrentConfigStringLength
			MOVWF	DataSetLength

			CALL	DisplayMessage
			CALL	RedLEDoff
; Display current configuration
			CALL	ReadNVRAM
			MOVLW	EE_Buffer+DialoutBuffer
			CALL	PrintNumberString
			CALL	DisplayCR_LF
			MOVLW	EE_Buffer+SubscriberID
			CALL	PrintNumberString
			CALL	DisplayCR_LF

			CALL	RedLEDon
			MOVLW	HIGH	ConfigMenuString
			MOVWF	DataSetAddrH
			MOVLW	LOW	ConfigMenuString
			MOVWF	DataSetAddrL
			MOVLW	_ConfigMenuStringLength
			MOVWF	DataSetLength

			CALL	DisplayMessage
			CALL	RedLEDoff
			CALL	T_GetChar
			MOVWF	SelectCode

			MOVLW	ESC
			SUBWF	SelectCode,w
			BTFSC	STATUS,Z
			GOTO	ConfigMenuRet

			MOVLW	'1'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	ConfigMenu02
; Enter access number
			CALL	EnterAccessNumber
			GOTO	ConfigMenuCont
ConfigMenu02:
			MOVLW	'2'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	ConfigMenu03
; Enter Subscriber ID
			CALL	EnterSubscriberID
			GOTO	ConfigMenuCont
ConfigMenu03:
			MOVLW	'3'		; Return
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	ConfigMenu04
; the same as ESC
			GOTO	ConfigMenuRet
ConfigMenu04:
ConfigMenuCont:
			GOTO	ConfigMenu
ConfigMenuRet:
			RETURN

;--------------------------------------------------------------------
EnterSubscriberID:
; display prompt
			MOVLW	'>'
			CALL	T_SendChar

			MOVLW	EE_Buffer+SubscriberID+_SubscriberID_Length
			MOVWF	MaxAddr
			MOVLW	EE_Buffer+SubscriberID
			MOVWF	BeginAddr
			GOTO	EnterData
;--------------------------------------------------------------------
EnterAccessNumber:
; display prompt
			MOVLW	'>'
			CALL	T_SendChar
			MOVLW	EE_Buffer+DialoutBuffer+_DialoutBufferLength
			MOVWF	MaxAddr
			MOVLW	EE_Buffer+DialoutBuffer
			MOVWF	BeginAddr
;--------------------------------------------------------------------
EnterData:
			MOVF	BeginAddr,w
			MOVWF	FSR
GetData01:
			CALL	T_GetChar
			MOVWF	CurrentDigit
			MOVLW	CR
			SUBWF	CurrentDigit,w
			BTFSC	STATUS,Z
			GOTO	EnterAccessNumberFin

			MOVF	CurrentDigit,w
			MOVLW	ESC
			SUBWF	CurrentDigit,w
			BTFSC	STATUS,Z
			GOTO	EnterAccessNumberRetN	; no changes

; check for backspace
			MOVF	CurrentDigit,w
			MOVLW	0x08			; backspace
			SUBWF	CurrentDigit,w
			BTFSS	STATUS,Z
			GOTO	GetData02
; check range
	INCF	BeginAddr,w
	SUBWF	FSR,w
	BTFSS	STATUS,C
	GOTO	GetDataCont
	DECF	FSR,f
; delete previous symbol on the terminal
	MOVLW	0x08
	CALL	T_SendChar
	MOVLW	' '
	CALL	T_SendChar
	MOVLW	0x08
	CALL	T_SendChar
	GOTO	GetDataCont
GetData02:
			MOVF	CurrentDigit,w
			CALL	ChkCharN
			BTFSC	STATUS,Z
			GOTO	EnterAccessNumberErr
			MOVWF	INDF
			INCF	FSR,f
			MOVF	MaxAddr,w
			SUBWF	FSR,w
			BTFSC	STATUS,C
			GOTO	EnterAccessNumberErr	; too many digits
; show correct digit (char)
			MOVF	CurrentDigit,w
			CALL	T_SendChar
GetDataCont:
			GOTO	GetData01		; continue
EnterAccessNumberFin:
			CLRF	INDF
			CALL	WriteNVRAM
			GOTO	EnterAccessNumberRet
EnterAccessNumberRetN:
			GOTO	ReadNVRAM	; load original data
EnterAccessNumberErr:
	movlw	'E'
	CALL	T_SendChar
EnterAccessNumberRet:
			GOTO	ReadNVRAM	; load original data

;--------------------------------------------------------------------
; allow only dialable characters in number
; '0'..'9','#','*'
; zero flag is set if error
; return digit
ChkCharN:
			MOVWF	temp
			MOVLW	'*'
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	T_GetCharN_01
			MOVLW	0x0B	;'*'
			MOVWF	temp
			GOTO	T_GetCharN_Ret
T_GetCharN_01:
			MOVLW	'#'
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	T_GetCharN_02
			MOVLW	0x0C	;'#'
			MOVWF	temp
			GOTO	T_GetCharN_Ret
T_GetCharN_02:
			MOVLW	'0'
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	T_GetCharN_Err
			MOVLW	'9'+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	T_GetCharN_Err
; valid range '0'..'9'
			MOVF	temp,w
			GOTO	ConvertDialCharToDigit
T_GetCharN_Err:
			GOTO	ReturnZero
T_GetCharN_Ret:
			MOVF	temp,w		; return char
			RETURN

;--------------------------------------------------------------------
; in: w='0'..'9' (valid range)
; out:	w=0x0A (if in: '0'), 0x01.. 0x09
; 	w=0x00 (zero flag is set if out of range error)
; used RAM: temp
; OK
ConvertDialCharToDigit:
			MOVWF	temp
			SUBLW	'0'-1
			BTFSC	STATUS,C
			GOTO	ConvertDialCharToDigitErr

			MOVF	temp,w
			SUBLW	'9'
			BTFSS	STATUS,C
			GOTO	ConvertDialCharToDigitErr

			MOVLW	'0'
			SUBWF	temp,w
			BTFSC	STATUS,Z
			MOVLW	D'10'
			GOTO	UpdateZeroFlag
ConvertDialCharToDigitErr:
			GOTO	ReturnZero

;--------------------------------------------------------------------
; in:	W=0x01..0x09, 0x0A (for'0'), 0x0B (for '*'), 0x0C (for ('#')
; out:	w='1'..'9','0'
;	w=0x00 (zero flag is set if out of range error)
; used RAM: temp
; Status: OK
ConvertDialDigitToChar:
			MOVWF	temp
; check for * and #
			MOVLW	0x0B
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	ConvertDialDigitToCharOkB
			MOVLW	0x0C
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	ConvertDialDigitToCharOkC
; range check
			SUBLW	0x01-1
			BTFSC	STATUS,C
			GOTO	ConvertDialDigitToCharErr

			MOVF	temp,w
			SUBLW	0x0A
			BTFSS	STATUS,C
			GOTO	ConvertDialDigitToCharErr
; range check completed OK
			MOVLW	0x0A		; replace zero (0xA) with 0x0
			SUBWF	temp,w
			BTFSC	STATUS,Z
			CLRF	temp		;
; convert digits of the number to chars
			MOVLW	'0'
			ADDWF	temp,w
			GOTO	UpdateZeroFlag
ConvertDialDigitToCharOkB:
			MOVLW	'*'
			GOTO	UpdateZeroFlag
ConvertDialDigitToCharOkC:
			MOVLW	'#'
			GOTO	UpdateZeroFlag
ConvertDialDigitToCharErr:
			GOTO	ReturnZero
;--------------------------------------------------------------------
PrintNumberString:
			MOVWF	FSR
PrintString01:
			MOVF	INDF,w
			BTFSC	STATUS,Z
			GOTO	PrintStringRet
			CALL	ConvertDialDigitToChar
			BTFSC	STATUS,Z
			GOTO	PrintStringRet	; symbol is out of range
			CALL	T_SendChar
			INCF	FSR,f
			GOTO	PrintString01
PrintStringRet:
			RETURN

;--------------------------------------------------------------------
TestMenu:
			CALL	RedLEDon
			MOVLW	HIGH	TestMenuString
			MOVWF	DataSetAddrH
			MOVLW	LOW	TestMenuString
			MOVWF	DataSetAddrL
			MOVLW	_TestMenuStringLength
			MOVWF	DataSetLength

			CALL	DisplayMessage
			CALL	RedLEDoff

TestMenu00:
			CALL	T_GetChar
			MOVWF	SelectCode
			MOVLW	'9'+1
			SUBWF	SelectCode,w
			BTFSC	STATUS,C
			BCF	SelectCode,5	; convert to upper char
; display char
			MOVF	SelectCode,w
			CALL	T_SendChar
			MOVLW	CR
			CALL	T_SendChar

			MOVLW	'V'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TestMenu01
; toggle 60V
			CALL	GetV60_State
			BTFSS	STATUS,Z
			GOTO	T60_01
			CALL	V60_On
			CALL	RedLEDon
			GOTO	T60_02
T60_01:
			CALL	V60_Off
			CALL	RedLEDoff
T60_02:
			GOTO	TestMenuContinue
TestMenu01:
			MOVLW	'9'+1
			SUBWF	SelectCode,w
			BTFSC	STATUS,C
			GOTO	TestMenu02
			MOVLW	'0'
			SUBWF	SelectCode,w
			BTFSS	STATUS,C
			GOTO	TestMenu02
; send DTMF
			MOVLW	'0'
			SUBWF	SelectCode,w
			BTFSC	STATUS,Z
			ADDLW	0x0A
			CALL	DTMF_Gen
			GOTO	TestMenuContinue
TestMenu02:
			MOVLW	'H'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TestMenu03
; toggle OH
			CALL	GetOH_State
			BTFSS	STATUS,Z
			GOTO	T60_01a
			CALL	RedLEDon
			CALL	OH_On
			GOTO	T60_02a
T60_01a:
			CALL	RedLEDoff
			CALL	OH_Off
T60_02a:
			GOTO	TestMenuContinue
TestMenu03:
			MOVLW	'C'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TestMenu04
; toggle Voice connection
			CALL	GetVoiceConnectState
			BTFSS	STATUS,Z
			GOTO	T60_01b
			CALL	RedLEDon
			CALL	VoiceConnect_On
			GOTO	T60_02b
T60_01b:
			CALL	RedLEDoff
			CALL	VoiceConnect_Off
T60_02b:
			GOTO	TestMenuContinue
TestMenu04:
			MOVLW	'D'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TestMenu05
;
TestMenu04a:
			CALL	GetDTMF_wt
			BTFSC	STATUS,Z
			GOTO	TestMenuContinue	; term key pressed
			ADDLW	'0'
			CALL	T_SendChar
			GOTO	TestMenu04a
TestMenu05:
			MOVLW	ESC
			SUBWF	SelectCode,w
			BTFSC	STATUS,Z
			GOTO	TestMenuRet
TestMenuContinue:
			GOTO	TestMenu00
TestMenuRet:
			RETURN

;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
; out: Z=1 if data is the same (compare successful)
DisplayMessage:
			CLRF	ByteCounter	; pointer
DisplayMessage01:
; get data byte from program memory
			MOVF	ByteCounter,w
			CALL	GetDataByte
			CALL	T_SendChar

			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	DisplayMessage01
			RETURN

;--------------------------------------------------------------------
DisplayCR_LF:
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			GOTO	T_SendChar

;--------------------------------------------------------------------
; get current character from table in program memory
; in: W=offset
GetDataByte:
			MOVWF	Offset
			MOVF	DataSetAddrL,w
			ADDWF	Offset,f	
			MOVF	DataSetAddrH,w
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w
			MOVWF	PCL

;--------------------------------------------------------------------
ID_String:
			RETLW	CR
			RETLW	LF
			RETLW	LF
			RETLW	'C'
			RETLW	'A'
			RETLW	'L'
			RETLW	'L'
			RETLW	'-'
			RETLW	'B'
			RETLW	'A'
			RETLW	'C'
			RETLW	'K'
			RETLW	' '
			RETLW	'U'

			RETLW	'N'
			RETLW	'I'
			RETLW	'T'
			RETLW	' '
			RETLW	'v'
			RETLW	VERSION_STRING0
			RETLW	'.'
			RETLW	VERSION_STRING1
			RETLW	VERSION_STRING2
			RETLW	VERSION_STRING3
			RETLW	CR
			RETLW	LF
			RETLW	LF
			RETLW	'1'
			RETLW	'-'
			RETLW	'C'
			RETLW	'o'
			RETLW	'n'
			RETLW	'f'
			RETLW	'i'
			RETLW	'g'
			RETLW	'u'
			RETLW	'r'
			RETLW	'a'
			RETLW	't'
			RETLW	'i'
			RETLW	'o'
			RETLW	'n'
			RETLW	' '
			RETLW	'm'
			RETLW	'e'
			RETLW	'n'
			RETLW	'u'
			RETLW	'.'
			RETLW	CR
			RETLW	LF
			RETLW	'2'
			RETLW	'-'
			RETLW	'T'
			RETLW	'e'
			RETLW	's'
			RETLW	't'
			RETLW	' '
			RETLW	'm'
			RETLW	'e'
			RETLW	'n'
			RETLW	'u'
			RETLW	CR
			RETLW	LF
			RETLW	'3'
			RETLW	'-'
			RETLW	'Q'
			RETLW	'u'
			RETLW	'i'
			RETLW	't'
			RETLW	CR
			RETLW	LF

_ID_StringLength	EQU	$-ID_String

;--------------------------------------------------------------------
CurrentConfigString:
			RETLW	CR
			RETLW	LF
			RETLW	'C'
			RETLW	'u'
			RETLW	'r'
			RETLW	'r'
			RETLW	'e'
			RETLW	'n'
			RETLW	't'
			RETLW	' '
			RETLW	'c'
			RETLW	'o'
			RETLW	'n'
			RETLW	'f'
			RETLW	'i'
			RETLW	'g'
			RETLW	'u'
			RETLW	'r'
			RETLW	'a'
			RETLW	't'
			RETLW	'i'
			RETLW	'o'
			RETLW	'n'
			RETLW	':'
			RETLW	CR
			RETLW	LF
_CurrentConfigStringLength	EQU	$-CurrentConfigString

;--------------------------------------------------------------------
ConfigMenuString:
			RETLW	CR
			RETLW	LF
			RETLW	'1'
			RETLW	'-'
			RETLW	'E'
			RETLW	'n'
			RETLW	't'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	'a'
			RETLW	'c'
			RETLW	'c'
			RETLW	'e'
			RETLW	's'
			RETLW	's'
			RETLW	' '
			RETLW	'n'
			RETLW	'u'
			RETLW	'm'
			RETLW	'b'
			RETLW	'e'
			RETLW	'r'
			RETLW	':'
			RETLW	CR
			RETLW	LF
			RETLW	'2'
			RETLW	'-'
			RETLW	'E'
			RETLW	'n'
			RETLW	't'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	's'
			RETLW	'u'
			RETLW	'b'
			RETLW	's'
			RETLW	'c'
			RETLW	'r'
			RETLW	'i'
			RETLW	'b'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	'I'
			RETLW	'D'
			RETLW	CR
			RETLW	LF
			RETLW	'3'
			RETLW	'-'
			RETLW	'R'
			RETLW	'e'
			RETLW	't'
			RETLW	'u'
			RETLW	'r'
			RETLW	'n'
			RETLW	' '
			RETLW	't'
			RETLW	'o'
			RETLW	' '
			RETLW	'p'
			RETLW	'r'
			RETLW	'e'
			RETLW	'v'
			RETLW	'i'
			RETLW	'o'
			RETLW	'u'
			RETLW	's'
			RETLW	' '
			RETLW	'm'
			RETLW	'e'
			RETLW	'n'
			RETLW	'u'
			RETLW	CR
			RETLW	LF
_ConfigMenuStringLength	EQU	$-ConfigMenuString

;--------------------------------------------------------------------
TestMenuString:
			RETLW	CR
			RETLW	LF
			RETLW	'T'
			RETLW	'e'
			RETLW	's'
			RETLW	't'
			RETLW	' '
			RETLW	'm'
			RETLW	'e'
			RETLW	'n'
			RETLW	'u'
			RETLW	':'
			RETLW	' '
			RETLW	CR
			RETLW	LF
			RETLW	LF
			RETLW	'V'
			RETLW	'-'
			RETLW	'6'
			RETLW	'0'
			RETLW	'V'
			RETLW	CR
			RETLW	LF
			RETLW	'H'
			RETLW	'-'
			RETLW	'O'
			RETLW	'H'
			RETLW	CR
			RETLW	LF
			RETLW	'C'
			RETLW	'-'
			RETLW	'V'
			RETLW	'o'
			RETLW	'i'
			RETLW	'c'
			RETLW	'e'
			RETLW	' '
			RETLW	'c'
			RETLW	'o'
			RETLW	'n'
			RETLW	'n'
			RETLW	'.'
			RETLW	CR
			RETLW	LF
			RETLW	'D'
			RETLW	'-'
			RETLW	'D'
			RETLW	'T'
			RETLW	'M'
			RETLW	'F'
			RETLW	' '
			RETLW	'd'
			RETLW	'e'
			RETLW	't'
			RETLW	'.'
			RETLW	't'
			RETLW	'e'
			RETLW	's'
			RETLW	't'
			RETLW	'.'
			RETLW	CR
			RETLW	LF
			RETLW	'0'
			RETLW	'.'
			RETLW	'.'
			RETLW	'9'
			RETLW	','
			RETLW	'A'
			RETLW	','
			RETLW	'B'
			RETLW	'-'
			RETLW	'D'
			RETLW	'T'
			RETLW	'M'
			RETLW	'F'
			RETLW	' '
			RETLW	'g'
			RETLW	'e'
			RETLW	'n'
			RETLW	'.'
			RETLW	CR
			RETLW	LF
_TestMenuStringLength	EQU	$-TestMenuString

;--------------------------------------------------------------------
ErrorMessageString:
			RETLW	CR
			RETLW	LF
			RETLW	LF
			RETLW	'C'
			RETLW	'r'
			RETLW	'i'
			RETLW	't'
			RETLW	'i'
			RETLW	'c'
			RETLW	'a'
			RETLW	'l'
			RETLW	' '
			RETLW	'e'
			RETLW	'r'
			RETLW	'r'
			RETLW	'o'
			RETLW	'r'
			RETLW	'.'
			RETLW	' '
			RETLW	'C'
			RETLW	'o'
			RETLW	'd'
			RETLW	'e'
			RETLW	':'
			RETLW	' '
_ErrorMessageStringLength	EQU	$-ErrorMessageString

			END

