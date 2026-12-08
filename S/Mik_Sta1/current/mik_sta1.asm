; Date: 2004-1218
;------- Project 'Mikohn data static display (LED 7-segment)' -------
; Status: initial

;#define CLOCK D'9216000'
#define CLOCK D'8000000'

#define SPECIAL_SEGMENT_H	1
#define PIC16F628	1

#define PARITY422	0
#define T_RX422_INVERTED	0

; settings only for PC terminal
#define PARITY	0

#define	TEST_MODE	0

			TITLE	"PROJECT"
			LIST P=16F648A
#include <p16f648a.inc>        ; processor specific variable definitions
	__CONFIG _CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	Init
#if 0
; DEBUG - delete later!!!
aaa:
			BCF	ScreenArea+6,6
		CALL	CopyScreenAreaToPackedArea
			CALL	UpdateScreen
			BSF	ScreenArea+6,6
		CALL	CopyScreenAreaToPackedArea
			CALL	UpdateScreen
		GOTO	aaa
#endif
			CALL	PowerUpTest

			CALL	ClearDataArea
			CALL	CopyDataAreaToScreen
; display initial value ('0')
			CALL	RemoveLeadingZeroes
		CALL	CopyScreenAreaToPackedArea
			CALL	UpdateScreen

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
#if TEST_MODE
			CALL	CopyDataAreaToScreen
			CALL	RemoveLeadingZeroes
		CALL	CopyScreenAreaToPackedArea
			CALL	UpdateScreen
			CALL	IncDataAreaBCD
			CALL	Delay100ms
			CALL	Delay100ms
#else
; normal operations
_MaxErrors		EQU	0x01FF
			MOVLW	HIGH	_MaxErrors
			MOVWF	ErrorsCounterH
			MOVLW	LOW	_MaxErrors
			MOVWF	ErrorsCounterL
MainCycle01:
			CALL	GetMikohnData
			BTFSC	Flag,_DataError
			GOTO	MainCycle02
			CALL	VerifyMikohnData
			BTFSC	Flag,_DataError
			GOTO	MainCycle02
; display data on the screen
			CALL	CopyDataAreaToScreen
			CALL	RemoveLeadingZeroes
		CALL	CopyScreenAreaToPackedArea
			CALL	UpdateScreen
			GOTO	MainCycle
MainCycle02:
; count only RS422 timeout errors
			BTFSS	Flag,_TimeoutRS422
			GOTO	MainCycle

			DECF	ErrorsCounterL,f
			MOVLW	0xFF
			SUBWF	ErrorsCounterL,w
			BTFSS	STATUS,Z
			GOTO	MainCycle01
			DECF	ErrorsCounterH,f
			MOVLW	0xFF
			SUBWF	ErrorsCounterH,w
			BTFSS	STATUS,Z
			GOTO	MainCycle01
; too many RX422 errors
;			MOVLW	_SoftwareExceptionError
;			GOTO	CriticalError
; display 'no data' message
			CALL	NoDataMessage
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
; reset screen to '0'
			CALL	ClearDataArea
			CALL	CopyDataAreaToScreen
; display initial value ('0')
			CALL	RemoveLeadingZeroes
		CALL	CopyScreenAreaToPackedArea
			CALL	UpdateScreen
			GOTO	MainCycle
#endif
			GOTO	MainCycle

;--------------------------------------------------------------------
GetMikohnData:
			BCF	Flag,_DataError
			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			SUBLW	_Sig00
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			SUBLW	_Sig01
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			SUBLW	_Sig02
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			SUBLW	_Sig03
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			SUBLW	_Sig04
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			SUBLW	_Sig05
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			SUBLW	_Sig06
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			SUBLW	_Sig07
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			SUBLW	_Sig08
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			SUBLW	_Sig09
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			SUBLW	_Sig0A
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			SUBLW	0x00			; 
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataErr

			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			SUBLW	0x00			; 
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataErr

			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			MOVWF	DataArea+00
			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			MOVWF	DataArea+01
			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			MOVWF	DataArea+02
			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			MOVWF	DataArea+03

			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			CALL	T_GetChar422
			BTFSC	Flag,_TimeoutRS422
			GOTO	GetMikohnDataTimeoutErr
			RETURN
GetMikohnDataTimeoutErr:
GetMikohnDataSigErr:
GetMikohnDataErr:
			CLRF	DataArea+00
			CLRF	DataArea+01
			CLRF	DataArea+02
			CLRF	DataArea+03
			BSF	Flag,_DataError
			RETURN
;--------------------------------------------------------------------
VerifyMikohnData:
			BCF	Flag,_DataError
; 0
			SWAPF	DataArea+00,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr
			MOVF	DataArea+00,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr
; 1
			SWAPF	DataArea+01,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr
			MOVF	DataArea+01,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr
; 2
			SWAPF	DataArea+02,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr
			MOVF	DataArea+02,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr
; 3
			SWAPF	DataArea+03,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr
			MOVF	DataArea+03,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr

; ok
			RETURN
VerifyMikohnDataErr:
			BSF	Flag,_DataError
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK
VerifyDigit:
;			MOVWF	temp
			SUBLW	0x09
			BTFSS	STATUS,C
			GOTO	VerifyDigitErr
			ANDLW	0x00
			RETURN
VerifyDigitErr:
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
_WaitTime422		EQU	0xFFFF
;--------------------------------------------------------------------
; get character from RS422 serial port
; out: Flag,_TimeoutRS422 is set if error
; _RS422IN pin on PORTA
T_GetChar422:
; software implemented communication routines
			MOVLW	HIGH	_WaitTime422
			MOVWF	TimeoutCounterH
			MOVLW	LOW	_WaitTime422
			MOVWF	TimeoutCounterL
; Wait for start pulse
; check RX line
T_SW_GetCharW_422:
#if T_RX422_INVERTED
			BTFSC	PORTA,_RS422IN
#else
			BTFSS	PORTA,_RS422IN
#endif
			GOTO	T_GetChar_422	; got start pulse

; check for timeout
			MOVF	TimeoutCounterH,w
			IORWF	TimeoutCounterL,w
			BTFSS	STATUS,Z
			GOTO	T_SW_GetCharW_01
; timeout
			BSF	Flag,_TimeoutRS422
			MOVLW	0x00
			RETURN
T_SW_GetCharW_01:
			DECF	TimeoutCounterL,f
			MOVLW	0xFF
			SUBWF	TimeoutCounterL,w
			BTFSS	STATUS,Z
			GOTO	T_SW_GetCharW_02
			DECF	TimeoutCounterH,f
T_SW_GetCharW_02:
			CLRWDT
			GOTO	T_SW_GetCharW_422
T_GetChar_422:
; clear timeout flag
			BCF	Flag,_TimeoutRS422
#if PARITY422
			BSF	Flag,_Parity
#endif
			CLRF	RX_TempChar
			CALL	RS422_Delay
; check RX line
#if T_RX422_INVERTED
			BTFSS	PORTA,_RS422IN
#else
			BTFSC	PORTA,_RS422IN
#endif
			GOTO	T_RX422_Error
			CALL	RS422_Delay2R
; Get 8 bits
; 0
#if T_RX422_INVERTED
			BTFSS	PORTA,_RS422IN
#else
			BTFSC	PORTA,_RS422IN
#endif
			BSF	RX_TempChar,0
			CALL	RS422_Delay2R
; 1
#if T_RX422_INVERTED
			BTFSS	PORTA,_RS422IN
#else
			BTFSC	PORTA,_RS422IN
#endif
			BSF	RX_TempChar,1
			CALL	RS422_Delay2R
; 2
#if T_RX422_INVERTED
			BTFSS	PORTA,_RS422IN
#else
			BTFSC	PORTA,_RS422IN
#endif
			BSF	RX_TempChar,2
			CALL	RS422_Delay2R
; 3
#if T_RX422_INVERTED
			BTFSS	PORTA,_RS422IN
#else
			BTFSC	PORTA,_RS422IN
#endif
			BSF	RX_TempChar,3
			CALL	RS422_Delay2R
; 4
#if T_RX422_INVERTED
			BTFSS	PORTA,_RS422IN
#else
			BTFSC	PORTA,_RS422IN
#endif
			BSF	RX_TempChar,4
			CALL	RS422_Delay2R
; 5
#if T_RX422_INVERTED
			BTFSS	PORTA,_RS422IN
#else
			BTFSC	PORTA,_RS422IN
#endif
			BSF	RX_TempChar,5
			CALL	RS422_Delay2R
; 6
#if T_RX422_INVERTED
			BTFSS	PORTA,_RS422IN
#else
			BTFSC	PORTA,_RS422IN
#endif
			BSF	RX_TempChar,6
			CALL	RS422_Delay2R
; 7
#if T_RX422_INVERTED
			BTFSS	PORTA,_RS422IN
#else
			BTFSC	PORTA,_RS422IN
#endif
			BSF	RX_TempChar,7
			CALL	RS422_Delay2R

#if PARITY422
#if T_RX_INVERTED
			BTFSS	PORTA,_RS422IN
#else
			BTFSC	PORTA,_RS422IN
#endif
			BCF	Flag,_Parity
			CALL	RS422_Delay2R
#endif
; Check Stop bit - should be always 1
#if T_RX422_INVERTED
			BTFSC	PORTA,_RS422IN
#else
			BTFSS	PORTA,_RS422IN
#endif
			GOTO	T_RX422_Error

#if PARITY422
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
			GOTO	T_RX422_Error_
; do nothing
#endif
			MOVF	RX_TempChar,w
			GOTO	T_RX422_Ret
T_RX422_Error:
			MOVLW	0x00
T_RX422_Ret:
			RETURN

;--------------------------------------------------------------------
RS422_Delay:
#if CLOCK==D'9216000'
; 114 commands here (incl. CALL)
; half period == 120 commands
			MOVLW	.10
			MOVWF	temp
RS422_Delay01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS422_Delay01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
#else
#if CLOCK==D'8000000'
; 98 commands here (incl. CALL)
; half period == 104 commands
			MOVLW	.10-1
			MOVWF	temp
RS422_Delay01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS422_Delay01	;
			NOP		;

			GOTO	$+1
;			GOTO	$+1

;			GOTO	$+1
;			GOTO	$+1
#else
	Error "Different Clock Speed"
#endif
#endif
			RETURN

;--------------------------------------------------------------------
RS422_Delay2R:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
;--------------------------------------------------------------------
RS422_Delay2:
; delay full period of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==D'9216000'
; OK
; period == 240 commands ; 230 here (including CALL)
			MOVLW	.22
			MOVWF	temp
RS422_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS422_Delay2_01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
#else
#if CLOCK==D'8000000'
; OK
; period == 208 commands ; 198 here (including CALL)
			MOVLW	.22-3
			MOVWF	temp
RS422_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS422_Delay2_01	;
			NOP		;

			GOTO	$+1
#else
	ERROR	"Unsupported clock speed"
#endif
#endif
			RETURN

;--------------------------------------------------------------------
; Replace zero symbol by space symbol
; in: ScreenArea[_ScreenAreaLength]
; used registers: FSR
; used RAM: TempChar, temp
RemoveLeadingZeroes:
			MOVLW	ScreenArea+_ScreenAreaLength-1	; last (leftmost) position
			MOVWF	FSR
			MOVLW	0x00
			CALL	LED_DisplayDigit
			MOVWF	TempChar
			MOVLW	_SpaceSign
			CALL	LED_DisplayDigit
			MOVWF	temp
RemoveLeadingZeroes01:
			MOVF	TempChar,w
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroes02
; replace '0' by ' '
			MOVF	temp,w
			MOVWF	INDF
			DECF	FSR,f
			MOVLW	ScreenArea
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroes01
RemoveLeadingZeroes02:
			RETURN

;--------------------------------------------------------------------
PowerUpTest:
			CALL	ClearScreen
			CALL	Delay1s
			CLRF	ByteCounter
PowerUpTest01:
			CALL	ClearScreen
#if 1

			MOVLW	ScreenArea+0x00
			ADDWF	ByteCounter,w
			MOVWF	FSR
			
; set '-' to current position
			MOVLW	_MinusSign
			CALL	LED_DisplayDigit
			MOVWF	INDF

		CALL	CopyScreenAreaToPackedArea
			CALL	UpdateScreen
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			INCF	ByteCounter,f
			MOVLW	_ScreenAreaLength
			SUBWF	ByteCounter,w
			BTFSS	STATUS,Z
			GOTO	PowerUpTest01
#endif
			CLRF	ByteCounter
PowerUpTest02:
; show '0'..'9' in all screen digits
			MOVF	ByteCounter,w
		MOVWF	DataArea+0
		SWAPF	DataArea+0,f
		IORWF	DataArea+0,f
		MOVWF	DataArea+1
		SWAPF	DataArea+1,f
		IORWF	DataArea+1,f
		MOVWF	DataArea+2
		SWAPF	DataArea+2,f
		IORWF	DataArea+2,f
		MOVWF	DataArea+3
		SWAPF	DataArea+3,f
		IORWF	DataArea+3,f
		CALL	CopyDataAreaToScreen
	CALL	CopyScreenAreaToPackedArea
		CALL	UpdateScreen
;			CALL	LED_DisplayDigit
;			CALL	FillScreen
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			INCF	ByteCounter,f
			MOVLW	D'10'
			SUBWF	ByteCounter,w
			BTFSS	STATUS,Z
			GOTO	PowerUpTest02

; clear screen
			CALL	ClearScreen
			CALL	Delay1s
			RETURN

;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
			CALL	ClearScreen
; Display 'Error' string
			MOVLW	ScreenArea+_ScreenAreaLength-1	; last (leftmost) position
			MOVWF	FSR
			MOVLW	0x0E
			CALL	LED_DisplayDigit
			MOVWF	INDF
			DECF	FSR,f

			CALL	GetSym_r
			MOVWF	INDF
			DECF	FSR,f
			MOVWF	INDF
			DECF	FSR,f
			
			CALL	GetSym_o
			MOVWF	INDF
			DECF	FSR,f
			
			CALL	GetSym_r
			MOVWF	INDF
			DECF	FSR,f
; display error code
			SWAPF	ErrorCode,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			DECF	FSR,f
			MOVF	ErrorCode,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF

			CALL	UpdateScreen
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			GOTO	Start
;			RETURN

;--------------------------------------------------------------------
; Displays 'no dAtA' on the screen
NoDataMessage:
			CALL	ClearScreen
; Display 'no data' string
			MOVLW	ScreenArea+_ScreenAreaLength-1	; last (leftmost) position
			MOVWF	FSR
			CALL	GetSym_n
			MOVWF	INDF
			DECF	FSR,f

			CALL	GetSym_o
			MOVWF	INDF
			DECF	FSR,f

			CALL	GetSym_Space
			MOVWF	INDF
			DECF	FSR,f

			MOVLW	0x0D
			CALL	LED_DisplayDigit
			MOVWF	INDF
			DECF	FSR,f
			
			MOVLW	0x0A
			CALL	LED_DisplayDigit
			MOVWF	INDF
			DECF	FSR,f
			
			CALL	GetSym_t
			MOVWF	INDF
			DECF	FSR,f

			MOVLW	0x0A
			CALL	LED_DisplayDigit
			MOVWF	INDF

			CALL	UpdateScreen
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
#if CLOCK==D'9216000'
; 23040 ~=192*120
Delay10ms:
			MOVLW	D'192'
			MOVWF	DelayVal01
Delay10ms01:
			MOVLW	D'11'
			MOVWF	DelayVal02
Delay10ms02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	DelayVal02,f
			GOTO	Delay10ms02
			NOP
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal01,f
			GOTO	Delay10ms01
#else
#if CLOCK==D'8000000'
; 20000 ~=167*120
Delay10ms:
			MOVLW	D'167'
			MOVWF	DelayVal01
Delay10ms01:
			MOVLW	D'11'
			MOVWF	DelayVal02
Delay10ms02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	DelayVal02,f
			GOTO	Delay10ms02
			NOP
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal01,f
			GOTO	Delay10ms01
#else
	ERROR "Unsupported clock speed"
#endif
#endif
			RETURN
;--------------------------------------------------------------------
Delay100ms:
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			RETURN

;--------------------------------------------------------------------
Delay1s:
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTA based on memory mirror cell ---------------
; Timing: 8
UpdatePortA:
			MOVWF	temp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTB based on memory mirror cell ---------------
UpdatePortB:
			MOVWF	temp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
#if PIC16F628
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
#endif
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

			CLRF	PORTA		;
			CLRF	PORTB		;
			RETURN

;--------------------------------------------------------------------
Init:
			CLRF	RAMportA
			CLRF	RAMportB
			RETURN

;--------------------------------------------------------------------
CopyScreenAreaToPackedArea:
#if SPECIAL_SEGMENT_H
	CLRF	PackedScreenArea+0x00
	CLRF	PackedScreenArea+0x01
	CLRF	PackedScreenArea+0x02
	CLRF	PackedScreenArea+0x03
	CLRF	PackedScreenArea+0x04
	CLRF	PackedScreenArea+0x05
	CLRF	PackedScreenArea+0x06
			MOVLW	PackedScreenArea+0x00
			MOVWF	FSR

			MOVF	ScreenArea+0x00,w
			ANDLW	0x7F
			MOVWF	INDF
		MOVF	ScreenArea+0x01,w
		ANDLW	0x7F
		MOVWF	temp
			BTFSC	temp,0
			BSF	INDF,7
						INCF	FSR,f
			RRF	temp,f
			MOVLW	0x3F
			ANDWF	temp,w
			MOVWF	INDF

			MOVF	ScreenArea+0x02,w
			ANDLW	0x7F
		MOVWF	temp
		RRF	temp,f
			BTFSC	STATUS,C
			BSF	INDF,6
		RRF	temp,f
			BTFSC	STATUS,C
			BSF	INDF,7

						INCF	FSR,f
			MOVLW	0x1F
			ANDWF	temp,w
			MOVWF	INDF

			MOVF	ScreenArea+0x03,w
			ANDLW	0x7F
		MOVWF	temp
		SWAPF	temp,f
		RLF	temp,f
		MOVLW	0xE0
		ANDWF	temp,w
			IORWF	INDF,f
						INCF	FSR,f

			MOVF	ScreenArea+0x03,w
			ANDLW	0x7F
			MOVWF	temp
			RLF	temp,f
			SWAPF	temp,f
			MOVLW	0x0F
			ANDWF	temp,w
			MOVWF	INDF

			MOVF	ScreenArea+0x04,w
			ANDLW	0x7F
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0xF0
			ANDWF	temp,w
			IORWF	INDF,f
						INCF	FSR,f
			MOVF	ScreenArea+0x04,w
			ANDLW	0x7F
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x07
			ANDWF	temp,w
			MOVWF	INDF

			MOVF	ScreenArea+0x05,w
			ANDLW	0x7F
			MOVWF	temp
			RLF	temp,f
			RLF	temp,f
			RLF	temp,f
			MOVLW	0xF8
			ANDWF	temp,w
			IORWF	INDF,f
						INCF	FSR,f

			MOVF	ScreenArea+0x05,w
			ANDLW	0x7F
			MOVWF	temp
			SWAPF	temp,f
			RRF	temp,f
			MOVLW	0x03
			ANDWF	temp,w
			MOVWF	INDF

			MOVF	ScreenArea+0x06,w
			ANDLW	0x7F
			MOVWF	temp
			RLF	temp,f
			RLF	temp,f
			MOVLW	0xFC
			ANDWF	temp,w
			IORWF	INDF,f
						INCF	FSR,f
; last seg H
			MOVF	ScreenArea+0x06,w
			MOVWF	temp
			BTFSC	temp,6
			BSF	INDF,0
			BTFSS	temp,6
			BCF	INDF,0
#endif
			RETURN
;--------------------------------------------------------------------
CopyDataAreaToScreen:
#if 0	; SPECIAL_SEGMENT_H
	CLRF	ScreenArea+0x00
	CLRF	ScreenArea+0x01
	CLRF	ScreenArea+0x02
	CLRF	ScreenArea+0x03
	CLRF	ScreenArea+0x04
	CLRF	ScreenArea+0x05
	CLRF	ScreenArea+0x06

			MOVLW	ScreenArea+0x00
			MOVWF	FSR

; 0,1
			MOVF	DataArea+0x03,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			BCF	INDF,7
		SWAPF	DataArea+0x03,w
		ANDLW	0x0F
		CALL	LED_DisplayDigit
		MOVWF	temp
			BTFSC	temp,0
			BSF	INDF,7
						INCF	FSR,f
			RRF	temp,f
			MOVLW	0x3F
			ANDWF	temp,w
			MOVWF	INDF

			MOVF	DataArea+0x02,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
		MOVWF	temp
		RRF	temp,f
			BTFSC	STATUS,C
			BSF	INDF,6
		RRF	temp,f
			BTFSC	STATUS,C
			BSF	INDF,7

						INCF	FSR,f
			MOVLW	0x1F
			ANDWF	temp,w
			MOVWF	INDF

			SWAPF	DataArea+0x02,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
		MOVWF	temp
		SWAPF	temp,f
		RLF	temp,f
		MOVLW	0xE0
		ANDWF	temp,w
			IORWF	INDF,f
						INCF	FSR,f

			SWAPF	DataArea+0x02,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	temp
			RLF	temp,f
			SWAPF	temp,f
			MOVLW	0x0F
			ANDWF	temp,w
			MOVWF	INDF

			MOVF	DataArea+0x01,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0xF0
			ANDWF	temp,w
			IORWF	INDF,f
						INCF	FSR,f
			MOVF	DataArea+0x01,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x07
			ANDWF	temp,w
			MOVWF	INDF

			SWAPF	DataArea+0x01,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	temp
			RLF	temp,f
			RLF	temp,f
			RLF	temp,f
			MOVLW	0xF8
			ANDWF	temp,w
			IORWF	INDF,f
						INCF	FSR,f

			SWAPF	DataArea+0x01,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	temp
			SWAPF	temp,f
			RRF	temp,f
			MOVLW	0x03
			ANDWF	temp,w
			MOVWF	INDF

			MOVF	DataArea+0x00,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	temp
			RLF	temp,f
			RLF	temp,f
			MOVLW	0xFC
			ANDWF	temp,w
			IORWF	INDF,f
						INCF	FSR,f
; last seg H
			MOVF	DataArea+0x00,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	temp
			BTFSC	temp,6
			BSF	INDF,0
			BTFSS	temp,6
			BCF	INDF,0

			RETURN
#else
			MOVLW	ScreenArea+0x00
			MOVWF	FSR

; 0,1
			MOVF	DataArea+0x03,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			INCF	FSR,f
			SWAPF	DataArea+0x03,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			INCF	FSR,f
; 2,3
			MOVF	DataArea+0x02,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			INCF	FSR,f
			SWAPF	DataArea+0x02,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			INCF	FSR,f
; 4,5
			MOVF	DataArea+0x01,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			INCF	FSR,f
			SWAPF	DataArea+0x01,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			INCF	FSR,f
; 6
			MOVF	DataArea+0x00,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			RETURN
#endif
;--------------------------------------------------------------------
ClearDataArea:
; Clear DataArea
			MOVLW	DataArea
			MOVWF	FSR
Init01:
			CLRF	INDF
			INCF	FSR,f
			MOVLW	DataArea+_DataAreaLength
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	Init01
			RETURN

#if TEST_MODE
;--------------------------------------------------------------------
IncDataAreaBCD:
			MOVF	DataArea+03,w
			CALL	IncBCD
			MOVWF	DataArea+03
			SUBLW	0x00
			BTFSS	STATUS,Z
			GOTO	IncDataAreaBCD_Ret

			MOVF	DataArea+02,w
			CALL	IncBCD
			MOVWF	DataArea+02
			SUBLW	0x00
			BTFSS	STATUS,Z
			GOTO	IncDataAreaBCD_Ret

			MOVF	DataArea+01,w
			CALL	IncBCD
			MOVWF	DataArea+01
			SUBLW	0x00
			BTFSS	STATUS,Z
			GOTO	IncDataAreaBCD_Ret

			MOVF	DataArea+00,w
			CALL	IncBCD
			MOVWF	DataArea+00
			SUBLW	0x00
			BTFSS	STATUS,Z
			GOTO	IncDataAreaBCD_Ret
IncDataAreaBCD_Ret:
			RETURN

;--------------------------------------------------------------------
; increment W as BCD value
; Timing: 36 (including CALL)
IncBCD:
				MOVWF	temp
; check range
; L
				MOVLW	0x0F
				ANDWF	temp,w
				SUBLW	0x09
				BTFSS	STATUS,C
				GOTO	BCD_RangeError
; check H
				SWAPF	temp,w
				ANDLW	0x0F
				SUBLW	0x09
				BTFSS	STATUS,C
				GOTO	BCD_RangeError
; valid range (0..9)
				INCF	temp,f
				MOVLW	0x0F
				ANDWF	temp,w
				SUBLW	0x0A
				BTFSS	STATUS,Z
				GOTO	IncBCD_01
; overflow
				MOVLW	0xF0
				ANDWF	temp,f
				MOVLW	0x10
				ADDWF	temp,f
; check
				SWAPF	temp,w
				ANDLW	0x0F
				SUBLW	0x0A
				BTFSS	STATUS,Z
				GOTO	IncBCD_02
; overflow
				MOVLW	0x0F
				ANDWF	temp,f
				GOTO	IncBCD_03
IncBCD_01:
				NOP
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	IncBCD_Ret
IncBCD_02:
				NOP
				GOTO	$+1
IncBCD_03:
				NOP
IncBCD_Ret:
				MOVF	temp,w
				RETURN
;--------------------------------------------------------------------
BCD_RangeError:
				MOVLW	_BCD_RangeError
				GOTO	CriticalError

#endif		; TEST_MODE

;--------------------------------------------------------------------
LED_DisplayDigit:
			MOVWF	LED_Digit
;			MOVF	LED_Digit,w		; check for range
			SUBLW	LED_Table1_end-LED_Table1-1
			BTFSS	STATUS,C
			GOTO	LEDerror		;C=0 if (-)
			MOVF	LED_Digit,w
LEDok1:
			MOVWF	Offset
			CALL	LED1
			RETURN	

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
GetSym_A:		RETLW	B'01110111'		; A	0A
			RETLW	B'01111100'		; b	0B
GetSym_C:		RETLW	B'00111001'		; C	0C
GetSym_d:		RETLW	B'01011110'		; d	0D
			RETLW	B'01111001'		; e	0E
			RETLW	B'01110001'		; f	0F
GetSym_Space:		RETLW	B'00000000'		; ' '	10
GetSym_Minus:		RETLW	B'01000000'		; '-'	11
			RETLW	B'01100011'		; 'o' (upper)	12
			RETLW	B'00111000'		; 'L'
			RETLW	B'00111110'		; 'U'	 Out of Range
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_O_Sign			EQU	12h			; 'o'
_L_Sign			EQU	13h			; 'L'
_U_Sign			EQU	14h			; 'U'

GetSym_n:		RETLW	B'01010100'		; n
GetSym_c:		RETLW	B'01011000'		; c
GetSym_P:		RETLW	B'01110011'		; 'P'
GetSym_r:		RETLW	B'01010000'		; 'r'
GetSym_o:		RETLW	B'01011100'		; 'o'
GetSym_t:		RETLW	B'01111000'		; 't'

;--------------------------------------------------------------------
ClearScreen:
			MOVLW	_SpaceSign
			CALL	LED_DisplayDigit
			CALL	FillScreen
#if SPECIAL_SEGMENT_H
			BCF	ScreenArea+6,0
#endif
			RETURN

;--------------------------------------------------------------------
FillScreen:
			MOVWF	temp		; value to full screen with
			MOVLW	ScreenArea
			MOVWF	FSR
			CLRF	Offset
FillScreen01:
			MOVF	temp,w
			MOVWF	INDF
			INCF	FSR,f
			INCF	Offset,f
			MOVLW	_ScreenAreaLength+1		; 
			SUBWF	Offset,w
			BTFSS	STATUS,Z
			GOTO	FillScreen01
#if SPECIAL_SEGMENT_H
	CALL	CopyScreenAreaToPackedArea
#endif	
			GOTO	UpdateScreen
;			RETURN

;--------------------------------------------------------------------
; Copies LED data from RAM to external LED registers
UpdateScreen:
#if SPECIAL_SEGMENT_H
			MOVLW	PackedScreenArea
#else
			MOVLW	ScreenArea
#endif	
			MOVWF	FSR
			CLRF	Offset
UpdateScreen01:
			MOVF	INDF,w
			MOVWF	PORTB
			MOVF	Offset,w
			CALL	UpdateCurrentReg

			INCF	FSR,f
			INCF	Offset,f
			MOVLW	_ScreenAreaLength		; 
			SUBWF	Offset,w
			BTFSS	STATUS,Z
			GOTO	UpdateScreen01
; specially 
; process specially last segment G
			DECF	FSR,f
			BTFSS	INDF,0
			BCF	RAMportA,_SegmentG7
			BTFSC	INDF,0
			BSF	RAMportA,_SegmentG7
; update PORTA
			MOVF	RAMportA,w
			MOVWF	PORTA

			RETURN

;--------------------------------------------------------------------
UpdateCurrentReg:
			MOVWF	RAMportA
			BCF	RAMportA,_EnableDC
			MOVF	RAMportA,w
			MOVWF	PORTA
			IORLW	(1<<_EnableDC)
			MOVWF	PORTA
			ANDLW	(1<<_EnableDC)^0xFF
			MOVWF	PORTA
			RETURN

;--------------------------------------------------------------------
				END

