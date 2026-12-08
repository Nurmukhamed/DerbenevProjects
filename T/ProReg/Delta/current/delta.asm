; Date: 2003-0726
;------- Project 'T\ProReg\Delta' -------
; Status: initial

#define CLOCK	D'9216000'	; actual is D'4194304'
#define	PIC16F628	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F628
#include <p16f628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _XT_OSC & _MCLRE_OFF & _LVP_OFF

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
#INCLUDE		"rs232sw1.asm"

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
#if ! DEBUG
			CALL	PowerupDelay
#endif
			CALL	Init
			CALL	InitButton0
#if DEBUG
_Data1	EQU	0x05
	MOVLW	HIGH	_Data1
	MOVWF	PrevTemperatureH
	MOVLW	LOW	_Data1
	MOVWF	PrevTemperatureL

_Data2	EQU	0x05+2
	MOVLW	HIGH	_Data2
	MOVWF	BCD_TemperatureH
	MOVLW	LOW	_Data2
	MOVWF	BCD_TemperatureL

; convert to binary
			CALL	TempBCD_ToBin
			BTFSS	STATUS,Z
			GOTO	aTempOk
; conversion error
	goto	$
;			GOTO	MainCycle99
aTempOk:
; result in TemperatureH, TemperatureL

; calculate Delta=CurrentTemp-PrevTemp
			MOVF	PrevTemperatureH,w
			SUBWF	TemperatureH,w
			MOVWF	DeltaH
			MOVF	PrevTemperatureL,w
			SUBWF	TemperatureL,w
			MOVWF	DeltaL
			BTFSS	STATUS,C
			DECF	DeltaH,f
; check delta sign
			BTFSS	DeltaH,7
			GOTO	aPositiveDelta
	GOTO	$
aPositiveDelta:
	GOTO	$
; check Delta range
			MOVLW	D'4'
			SUBWF	DeltaSetting,w
			BTFSS	STATUS,C
			GOTO	DeltaSettingError
			MOVLW	D'6'+1
			SUBWF	DeltaSetting,w
			BTFSC	STATUS,C
			GOTO	DeltaSettingError
#endif
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	CheckButtonProcess
; check presence of sync pulse
			BTFSS	PORTA,_TimeSync
			BSF	Flag,_EnableToReadData

; read serial data only once
			BTFSS	PORTA,_TimeSync
			GOTO	MainCycle01
			BTFSS	Flag,_EnableToReadData
			GOTO	MainCycle01
			BCF	Flag,_EnableToReadData

; sync pulse detected
; prepare to get serial data
; check if we have currently serial data present
			MOVLW	D'9'*5
			MOVWF	Counter
Chk01:
			CALL	RS232_Delay
			DECF	Counter,f
			BTFSC	STATUS,Z
			GOTO	NoSerialDataTimeout

			BTFSS	RX_PORT,_RX_BIT
			GOTO	Chk01
			CALL	RS232_Delay
			BTFSS	RX_PORT,_RX_BIT
			GOTO	Chk01
			CALL	RS232_Delay
			BTFSS	RX_PORT,_RX_BIT
			GOTO	Chk01
			CALL	RS232_Delay
			BTFSS	RX_PORT,_RX_BIT
			GOTO	Chk01
			CALL	RS232_Delay
			BTFSS	RX_PORT,_RX_BIT
			GOTO	Chk01
			CALL	RS232_Delay
			BTFSS	RX_PORT,_RX_BIT
			GOTO	Chk01
			CALL	RS232_Delay
			BTFSS	RX_PORT,_RX_BIT
			GOTO	Chk01
			CALL	RS232_Delay
			BTFSS	RX_PORT,_RX_BIT
			GOTO	Chk01
			CALL	RS232_Delay
			BTFSS	RX_PORT,_RX_BIT
			GOTO	Chk01
			CALL	RS232_Delay
			BTFSS	RX_PORT,_RX_BIT
			GOTO	Chk01
; we have 'calm' level
			CALL	GetByteFromTerm
			BTFSC	STATUS,Z
			GOTO	NoSerialDataTimeout
			MOVWF	temp
; verify start char ('#')
			MOVLW	'#'
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	WrongStartChar
; DEBUG
;		BCF	RAMportA,_NoDataLED
;		CALL	UpdatePortA
;		GOTO	MainCycle01
GotStartChar:
; get temperature
			CALL	GetByteFromTerm
			BTFSC	STATUS,Z
			GOTO	NoSerialDataTimeout
			MOVWF	BCD_TemperatureH

			CALL	GetByteFromTerm
			BTFSC	STATUS,Z
			GOTO	NoSerialDataTimeout
			MOVWF	BCD_TemperatureL
; verify checksum
			CALL	GetByteFromTerm
			BTFSC	STATUS,Z
			GOTO	NoSerialDataTimeout
			MOVWF	temp

			MOVLW	0x55
			XORWF	BCD_TemperatureH,w
			XORWF	BCD_TemperatureL,w
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	ChecksumNotVerified
; checksum is OK
			BCF	RAMportA,_NoDataLED
			CALL	UpdatePortA
; verify temperature validity
			MOVLW	0xFF
			SUBWF	BCD_TemperatureH,w
			BTFSC	STATUS,Z
			GOTO	MainCycleDataError
; initialize values
			BCF	RAMportA,_OutDO2
			BCF	RAMportA,_OutDO3
			BCF	RAMportA,_OutDO5
; convert to binary
			CALL	TempBCD_ToBin
			BTFSS	STATUS,Z
			GOTO	TempOk
; conversion error
			GOTO	MainCycle99
TempOk:
; result in TemperatureH, TemperatureL

; calculate Delta=CurrentTemp-PrevTemp
			MOVF	PrevTemperatureH,w
			SUBWF	TemperatureH,w
			MOVWF	DeltaH
			MOVF	PrevTemperatureL,w
			SUBWF	TemperatureL,w
			MOVWF	DeltaL
			BTFSS	STATUS,C
			DECF	DeltaH,f
; check delta sign
			BTFSS	DeltaH,7
			GOTO	PositiveDelta
; negative delta
			MOVLW	0xFF
			XORWF	DeltaH,f
			XORWF	DeltaL,f
; +1
			INCF	DeltaL,f
			BTFSC	STATUS,Z
			INCF	DeltaH,f
;--------------------------------------------------------------------
; check for DO-5
_ConstDO_5		EQU	0x02-1
			MOVLW	HIGH	_ConstDO_5
			SUBWF	DeltaH,w
			BTFSS	STATUS,Z
			GOTO	CompareNZ_01
			MOVLW	LOW	_ConstDO_5
			SUBWF	DeltaL,w
CompareNZ_01:
			BTFSS	STATUS,C
			GOTO	CompareNZ_01a
; Delta>const
			BSF	RAMportA,_OutDO5
CompareNZ_01a:
;--------------------------------------------------------------------
; check for DO-3
_ConstDO_3		EQU	0x04-1
			MOVLW	HIGH	_ConstDO_3
			SUBWF	DeltaH,w
			BTFSS	STATUS,Z
			GOTO	CompareNZ_02
			MOVLW	LOW	_ConstDO_3
			SUBWF	DeltaL,w
CompareNZ_02:
			BTFSS	STATUS,C
			GOTO	CompareNZ_02a
; Delta>const
			BSF	RAMportA,_OutDO3
CompareNZ_02a:
			GOTO	MainCycle99
PositiveDelta:
;--------------------------------------------------------------------
; check for DO-2
			MOVLW	0x00
			SUBWF	DeltaH,w
			BTFSS	STATUS,Z
			GOTO	CompareNZ_03
			DECF	DeltaSetting,w	; D'4/5/6'-1
			SUBWF	DeltaL,w
CompareNZ_03:
			BTFSS	STATUS,C
			GOTO	CompareNZ_03a
; Delta>const
			BSF	RAMportA,_OutDO2
CompareNZ_03a:
			GOTO	MainCycle99

;--------------------------------------------------------------------
MainCycle99:
			CALL	UpdatePortA
; copy current temperature to Prev
			MOVF	TemperatureH,w
			MOVWF	PrevTemperatureH
			MOVF	TemperatureL,w
			MOVWF	PrevTemperatureL

			GOTO	MainCycle01
WrongStartChar:
#if 0
; try again two more times
			CALL	GetByteFromTerm
			BTFSC	STATUS,Z
			GOTO	NoSerialDataTimeout
			SUBLW	'#'
			BTFSC	STATUS,Z
			GOTO	GotStartChar

			CALL	GetByteFromTerm
			BTFSC	STATUS,Z
			GOTO	NoSerialDataTimeout
			SUBLW	'#'
			BTFSC	STATUS,Z
			GOTO	GotStartChar
#endif
; Start char not detected
			GOTO	MainCycleDataError
NoSerialDataTimeout:
			GOTO	MainCycleDataError
ChecksumNotVerified:
			GOTO	MainCycleDataError
MainCycleDataError:
			BSF	RAMportA,_NoDataLED
			CALL	UpdatePortA
;MainCycleDataError1:
			GOTO	MainCycle01
MainCycle01:
			GOTO	MainCycle

;--------------------------------------------------------------------
; in: BCD_TemperatureH, BCD_TemperatureL
; out: TemperatureH, TemperatureL
; out: zero flag is set if error
TempBCD_ToBin:
			CLRF	TemperatureH
			CLRF	TemperatureL
; H high
			SWAPF	BCD_TemperatureH,w
			ANDLW	0x0F
			MOVWF	KeepW
			CALL	VerifyDigit
			BTFSC	STATUS,Z
			GOTO	TempBCD_ToBinError
			CALL	Multiply10
; Add
			MOVF	KeepW,w
			ADDWF	TemperatureL,f
			BTFSC	STATUS,C
			INCF	TemperatureH,f
; H low
			MOVF	BCD_TemperatureH,w
			ANDLW	0x0F
			MOVWF	KeepW
			CALL	VerifyDigit
			BTFSC	STATUS,Z
			GOTO	TempBCD_ToBinError
			CALL	Multiply10
; Add
			MOVF	KeepW,w
			ADDWF	TemperatureL,f
			BTFSC	STATUS,C
			INCF	TemperatureH,f
; L high
			SWAPF	BCD_TemperatureL,w
			ANDLW	0x0F
			MOVWF	KeepW
			CALL	VerifyDigit
			BTFSC	STATUS,Z
			GOTO	TempBCD_ToBinError
			CALL	Multiply10
; Add
			MOVF	KeepW,w
			ADDWF	TemperatureL,f
			BTFSC	STATUS,C
			INCF	TemperatureH,f
; L low
			MOVF	BCD_TemperatureL,w
			ANDLW	0x0F
			MOVWF	KeepW
			CALL	VerifyDigit
			BTFSC	STATUS,Z
			GOTO	TempBCD_ToBinError
			CALL	Multiply10
; Add
			MOVF	KeepW,w
			ADDWF	TemperatureL,f
			BTFSC	STATUS,C
			INCF	TemperatureH,f

			BCF	STATUS,Z
			RETURN
TempBCD_ToBinError:
			BSF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
; in/out: TemperatureH, TemperatureL
; mod: tempH, tempL
Multiply10:
			MOVF	TemperatureH,w
			MOVWF	tempH
			MOVF	TemperatureL,w
			MOVWF	tempL
; *2
			BCF	STATUS,C
			RLF	TemperatureL,f
			RLF	TemperatureH,f
; *2
			BCF	STATUS,C
			RLF	TemperatureL,f
			RLF	TemperatureH,f
; +1
			MOVF	tempL,w
			ADDWF	TemperatureL,f
			BTFSC	STATUS,C
			INCF	TemperatureH,f
			MOVF	tempH,w
			ADDWF	TemperatureH,f
; *2
			BCF	STATUS,C
			RLF	TemperatureL,f
			RLF	TemperatureH,f

			RETURN
;--------------------------------------------------------------------
; in: W [0x00..0x09]
; out: zero flag is set if error (W is out of range)
VerifyDigit:
			MOVWF	temp
; check for allowable '0'..'9'
			MOVLW	0x09+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	VerifyDigitErr
; restore W
			MOVF	temp,w
; number char verified ok
			BCF	STATUS,Z
			RETURN
VerifyDigitErr:
; restore W
			MOVF	temp,w
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
CheckButtonProcess:
			CALL	CheckButton0

			BTFSS	Button0_Flags,_ButtonCurrentlyPressed
			GOTO	CheckButtonProcess01
; button pressed
			BTFSC	Flag,_FirstEntry
			GOTO	CheckButtonProcessRet
			BSF	Flag,_FirstEntry
; enter here only on each press
; set next mode (4,5,6)
; check Delta range
			MOVLW	D'4'
			SUBWF	DeltaSetting,w
			BTFSS	STATUS,C
			GOTO	DeltaSettingError
			MOVLW	D'6'+1
			SUBWF	DeltaSetting,w
			BTFSC	STATUS,C
			GOTO	DeltaSettingError
; set next delta value
			INCF	DeltaSetting,f
			MOVF	DeltaSetting,w
			SUBLW	D'6'+1
			MOVLW	D'4'
			BTFSC	STATUS,Z
			MOVWF	DeltaSetting
; update LEDs accordingly
			MOVLW	((1<<_LED_4)|(1<<_LED_5)|(1<<_LED_6))^0xFF
			ANDWF	RAMportB,f

			MOVLW	D'4'
			SUBWF	DeltaSetting,w
			MOVLW	(1<<_LED_4)
			BTFSC	STATUS,Z
			IORWF	RAMportB,f
;
			MOVLW	D'5'
			SUBWF	DeltaSetting,w
			MOVLW	(1<<_LED_5)
			BTFSC	STATUS,Z
			IORWF	RAMportB,f
;
			MOVLW	D'6'
			SUBWF	DeltaSetting,w
			MOVLW	(1<<_LED_6)
			BTFSC	STATUS,Z
			IORWF	RAMportB,f
;
			CALL	UpdatePortB
			GOTO	CheckButtonProcessRet
; not pressed
CheckButtonProcess01:
			BCF	Flag,_FirstEntry

			GOTO	CheckButtonProcessRet
CheckButtonProcessRet:
			RETURN
;--------------------------------------------------------------------
DeltaSettingError:
			MOVLW	_DeltaSettingError
			GOTO	CriticalError

;--------------------------------------------------------------------
Init:
; set default delta setting to '4'
			MOVLW	_DefaultDelta
			MOVWF	DeltaSetting
			BCF	Flag,_FirstEntry

			CLRF	PrevTemperatureH
			CLRF	PrevTemperatureL
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN

;--------------------------------------------------------------------
CriticalError:
			CLRWDT
			MOVLW	(1<<_LED_4)|(1<<_LED_5)|(1<<_LED_6)
			IORWF	RAMportB,f
			CALL	UpdatePortB
			CALL	LED_FlashDelay
			MOVLW	((1<<_LED_4)|(1<<_LED_5)|(1<<_LED_6))^0xFF
			ANDWF	RAMportB,f
			CALL	UpdatePortB
			CALL	LED_FlashDelay
			GOTO	CriticalError

;--------------------------------------------------------------------
LED_FlashDelay:
			MOVLW	D'5'
			MOVWF	DelayVal01
LED_FlashDelay01:
			CALL	Delay10ms
			DECFSZ	DelayVal01,f
			GOTO	LED_FlashDelay01
			RETURN
;--------------------------------------------------------------------
PowerupDelay:
			MOVLW	D'100'
			MOVWF	DelayVal01
PowerupDelay01:
			CALL	Delay10ms

			DECFSZ	DelayVal01,f
			GOTO	PowerupDelay01
			RETURN

#INCLUDE	"buttons.asm"

;--------------------------------------------------------------------
; about 10ms
Delay10ms:
			MOVLW	D'233'
			MOVWF	DelayVal
Delay10ms01:
			GOTO	$+1
			GOTO	$+1
			NOP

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
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	DelayVal,f
			GOTO	Delay10ms01
			RETURN
;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F628
; turn off comparators
				MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
				MOVWF	CMCON
#endif
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

			CLRF	PORTA		;
			CLRF	PORTB		;
			CLRF	RAMportA
			CLRF	RAMportB
			RETURN

			END
