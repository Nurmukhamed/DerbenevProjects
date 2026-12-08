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
Start:
			CALL	PowerOnInit
#if ! DEBUG
			CALL	PowerupDelay
#endif
			CALL	Init
			CALL	InitButton0
#if DEBUG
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
;			BTFSS	PORTA,_TimeSync
			GOTO	MainCycle01
; sync pulse detected
; prepare to get serial data
			CALL	GetByteFromTerm
			BTFSC	STATUS,Z
			GOTO	NoSerialDataTimeout
			MOVWF	temp
; verify start char ('#')
			MOVLW	'#'
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	WrongStartChar
GotStartChar:
; get temperature
			CALL	GetByteFromTerm
			BTFSC	STATUS,Z
			GOTO	NoSerialDataTimeout
			MOVWF	TemperatureH

			CALL	GetByteFromTerm
			BTFSC	STATUS,Z
			GOTO	NoSerialDataTimeout
			MOVWF	TemperatureL
; verify checksum
			CALL	GetByteFromTerm
			BTFSC	STATUS,Z
			GOTO	NoSerialDataTimeout
			MOVWF	temp
			MOVLW	0x55
			XORWF	TemperatureH,w
			XORWF	TemperatureL,w
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	ChecksumNotVerified
; checksum is OK
			GOTO	MainCycle01
WrongStartChar:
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
; Start char not detected
			GOTO	MainCycle01
NoSerialDataTimeout:
			GOTO	MainCycle01
ChecksumNotVerified:
			GOTO	MainCycle01
MainCycle01:
			GOTO	MainCycle

;--------------------------------------------------------------------
#INCLUDE		"rs232sw1.asm"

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
