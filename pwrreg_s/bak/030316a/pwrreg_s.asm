; Date: 2003-0116 Rev. A
; <PWM power regulator>
; Status: initial

; Schematics: N/A

#define PIC12F675	1


#define CLOCK	D'4000000'
#define DEBUG	0

;			TITLE	""

		LIST P=12F675
#include <p12f675.inc>        ; processor specific variable definitions
; here is bandgap values (bits 12,13) - they should be read from the actual PIC
;	__CONFIG (0x01<<D'12')|0x1FF & _CP_OFF & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF
	__CONFIG  _CP_OFF & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF

			INCLUDE	"Ram.asm"
			INCLUDE	"Pins.asm"
			INCLUDE "Const.asm"
;--------------------------------------------------------------------

			ORG	0000h
			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
MainCycle:
			CLRWDT
		CALL	HW_ButtonCheck
		BCF	Flag,_ButtonPressed
		BTFSC	STATUS,Z
		BSF	Flag,_ButtonPressed

		BTFSC	Flag,_ButtonPressed
		CALL	GreenLEDon
		BTFSS	Flag,_ButtonPressed
		CALL	GreenLEDoff

		BTFSC	Flag,_ButtonPressed
		CALL	EnableOut
		BTFSS	Flag,_ButtonPressed
		CALL	DisableOut
			GOTO	MainCycle

;--------------------------------------------------------------------
GreenLEDon:
			MOVWF	RAM_GPIOtemp
			BSF	RAM_GPIO,_GreenLED
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			MOVF	RAM_GPIOtemp,w
			RETURN
;--------------------------------------------------------------------
GreenLEDoff:
			MOVWF	RAM_GPIOtemp
			BCF	RAM_GPIO,_GreenLED
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			MOVF	RAM_GPIOtemp,w
			RETURN

;--------------------------------------------------------------------
EnableOut:
			MOVWF	RAM_GPIOtemp
			BSF	RAM_GPIO,_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			MOVF	RAM_GPIOtemp,w
			RETURN
;--------------------------------------------------------------------
DisableOut:
			MOVWF	RAM_GPIOtemp
			BCF	RAM_GPIO,_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			MOVF	RAM_GPIOtemp,w
			RETURN

;--------------------------------------------------------------------
EE_RangeError:
			GOTO	CriticalError
;--------------------------------------------------------------------
EE_WriteError:
			GOTO	CriticalError
;--------------------------------------------------------------------
CriticalError:
CriticalError01:
			CLRWDT
			CALL	DisableOut
			CALL	GreenLEDon
			CALL	Delay100ms
			CALL	GreenLEDoff
			CALL	Delay100ms
			CALL	GreenLEDon
			CALL	Delay100ms
			CALL	GreenLEDoff
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			GOTO	CriticalError01

#if CLOCK==D'4000000'
; 1 command=1mks
Delay10mks:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			RETURN
#else
	ERROR	"Unsupported clock value"
#endif
Delay100mks:
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			CALL	Delay10mks
			GOTO	Delay10mks

_Delay100ms		EQU	D'1000'

; appx 100ms
Delay100ms:
			MOVLW	HIGH	_Delay100ms
			MOVWF	DelayValH
			MOVLW	LOW	_Delay100ms
			MOVWF	DelayValL
Delay100ms02:
			CALL	Delay100mks
			DECF	DelayValL,f
			MOVLW	0xFF
			SUBWF	DelayValL,w
			BTFSS	STATUS,Z
			GOTO	Delay100ms02
			DECF	DelayValH,f
			MOVLW	0xFF
			SUBWF	DelayValH,w
			BTFSS	STATUS,Z
			GOTO	Delay100ms02
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if button is pressed
HW_ButtonCheck:
			MOVLW	(1<<_Button)
			ANDWF	GPIO,w
			RETURN

;--------------------------------------------------------------------
; in: EE_Address, EE_Data
; for PIC12F675
EE_Write:
; range check
		MOVLW	0x80		; EEPROM capacity
		SUBWF	EE_Address,w
		BTFSC	STATUS,C
		GOTO	EE_RangeError

; load address and data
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
; clear interrupt flag
			BCF	STATUS,RP0
			BCF	PIR1,EEIF
			BSF	STATUS,RP0
			BCF	EECON1,WREN	; disable write
			BCF	STATUS,RP0
; verify written data
			BSF	STATUS,RP0
			MOVF	EEDATA,w
			BSF	EECON1,RD
			XORWF	EEDATA,w
			BTFSS	STATUS,Z
			GOTO	EE_WriteError
			BCF	STATUS,RP0
			RETURN

;--------------------------------------------------------------------
EE_Read:
			MOVF	EE_Address,w
			BSF	STATUS,RP0	; bank 1
			MOVWF	EEADR
			BSF	EECON1,RD
			MOVF	EEDATA,w
			BCF	STATUS,RP0	; bank 0
			MOVWF	EE_Data
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
			MOVLW	0x00
			MOVWF	RAM_GPIO
			MOVWF	GPIO

; turn off comparators (use digital I/O)
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set GPIO to digital operations
	MOVLW	((1<<ANS3)|(1<<ANS2)|(1<<ANS1)|(1<<ANS0))^0xFF
	ANDWF	ANSEL,f
			MOVLW	_Init_GPIO
;	movlw	0x00
			MOVWF	GPIO	;TRISIO		; Set data direction for GPIO
			BCF	STATUS,RP0
; set interrupt values
			BCF	INTCON,GIE
			CLRWDT
			BSF	STATUS,RP0
			MOVLW	(1<<NOT_GPPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<T0SE)
			MOVWF	OPTION_REG & 0x7F	; OPTION_REG
			BCF	STATUS,RP0

			RETURN
;--------------------------------------------------------------------

			END

		MOVLW	D'10'	; NN
		SUBWF	AA,w
		BTFSS	STATUS,C
		GOTO	A01	; AA<NN
; AA>=NN
		NOP	
A01:

