; Date: 2004-0801
;------- Project 'Gen50K' -------
; Status: OK

#define CLOCK	D'8000000'
#define	PIC12F629	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=12F675
#include <p12f675.inc>        ; processor specific variable definitions

;	__CONFIG  _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _EXTRC_OSC_CLKOUT & _MCLRE_OFF
	__CONFIG  _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF

#include		"ram.asm"
#include		"pins.asm"
#include		 "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	PowerupDelay
;--------------------------------------------------------------------
;MainCycle:
Restart:
; check polarity (input)
		BTFSS	GPIO,_Inversion
		GOTO	GenPos
		GOTO	GenNeg

;--------------------------------------------------------------------
GenPos:
			BCF	RAM_GPIO,_Out0
			BCF	RAM_GPIO,_Out1
			MOVF	RAM_GPIO,w
		BSF	RAM_GPIO,_Out0
			MOVWF	GPIO		; 1
			MOVF	RAM_GPIO,w
			MOVWF	GPIO		; 2
	BTFSC	GPIO,_NotEN
	GOTO	DisabledPos
	BTFSC	GPIO,_NotEN
	GOTO	DisabledPos
	BTFSC	GPIO,_NotEN
	GOTO	DisabledPos
	BTFSC	GPIO,_NotEN
	GOTO	DisabledPos

	BTFSC	GPIO,_NotEN
	GOTO	DisabledPos
	BTFSC	GPIO,_NotEN
	GOTO	DisabledPos

	BTFSC	GPIO,_NotEN
	GOTO	DisabledPos
		BCF	RAM_GPIO,_Out0
			MOVF	RAM_GPIO,w
		BSF	RAM_GPIO,_Out1
			MOVWF	GPIO		; 3
			MOVF	RAM_GPIO,w
			MOVWF	GPIO		; 4
	BTFSC	GPIO,_NotEN
	GOTO	DisabledPos
	BTFSC	GPIO,_NotEN
	GOTO	DisabledPos
	BTFSC	GPIO,_NotEN
	GOTO	DisabledPos
	BTFSC	GPIO,_NotEN
	GOTO	DisabledPos
	BTFSC	GPIO,_NotEN
	GOTO	DisabledPos

			CLRWDT
			GOTO	GenPos
;--------------------------------------------------------------------
DisabledPos:
			BCF	RAM_GPIO,_Out0
			BCF	RAM_GPIO,_Out1
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			CLRWDT
			BTFSS	GPIO,_NotEN
			GOTO	Restart		; if enabled (LOW)
			GOTO	DisabledPos

;--------------------------------------------------------------------
GenNeg:
			BSF	RAM_GPIO,_Out0
			BSF	RAM_GPIO,_Out1
			MOVF	RAM_GPIO,w
		BCF	RAM_GPIO,_Out0
			MOVWF	GPIO		; 1
			MOVF	RAM_GPIO,w
			MOVWF	GPIO		; 2
	BTFSC	GPIO,_NotEN
	GOTO	DisabledNeg
	BTFSC	GPIO,_NotEN
	GOTO	DisabledNeg
	BTFSC	GPIO,_NotEN
	GOTO	DisabledNeg
	BTFSC	GPIO,_NotEN
	GOTO	DisabledNeg

	BTFSC	GPIO,_NotEN
	GOTO	DisabledNeg
	BTFSC	GPIO,_NotEN
	GOTO	DisabledNeg

	BTFSC	GPIO,_NotEN
	GOTO	DisabledNeg
		BSF	RAM_GPIO,_Out0
			MOVF	RAM_GPIO,w
		BCF	RAM_GPIO,_Out1
			MOVWF	GPIO		; 3
			MOVF	RAM_GPIO,w
			MOVWF	GPIO		; 4
	BTFSC	GPIO,_NotEN
	GOTO	DisabledNeg
	BTFSC	GPIO,_NotEN
	GOTO	DisabledNeg
	BTFSC	GPIO,_NotEN
	GOTO	DisabledNeg
	BTFSC	GPIO,_NotEN
	GOTO	DisabledNeg
	BTFSC	GPIO,_NotEN
	GOTO	DisabledNeg

			CLRWDT
			GOTO	GenNeg
;--------------------------------------------------------------------
DisabledNeg:
			BSF	RAM_GPIO,_Out0
			BSF	RAM_GPIO,_Out1
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			CLRWDT
			BTFSS	GPIO,_NotEN
			GOTO	Restart		; if enabled (LOW)
			GOTO	DisabledNeg

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
PowerupDelay:
			MOVLW	0xFF
			MOVWF	DelayVal01
PowerupDelay01:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal01,f
			GOTO	PowerupDelay01
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
#if PIC12F629
			MOVLW	0x00
			MOVWF	RAM_GPIO
			MOVWF	GPIO

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0

			MOVLW	_Init_GPIO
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
#endif

			END
