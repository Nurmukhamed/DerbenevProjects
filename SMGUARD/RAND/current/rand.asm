; Date: 2004-0812
;------- Project 'Nokia ACI protocol data grabber' -------
; Status: 

#define CLOCK	D'7372800'
#define	PIC16F88	1
#define DEBUG	0


			TITLE	"PROJECT"

			LIST P=16F88
#include <p16f88.inc>        ; processor specific variable definitions
		__CONFIG	_CONFIG1,_CP_OFF & _HS_OSC & _WDT_OFF & _MCLR_OFF & _CPD_OFF  & _BODEN_OFF & _PWRTE_ON & _DEBUG_OFF & _LVP_OFF
		__CONFIG	_CONFIG2, _IESO_OFF & _FCMEN_OFF

#include		"ram.asm"
#include		"pins.asm"
#include		"const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
IntHandle:
			CLRWDT
			RETFIE

;--------------------------------------------------------------------
Start:
			CALL	RandInit
	CALL	InitCounter
Loop:
			CALL	RandomGen
	CALL	IncCounter
	CALL	RandomCheck
			GOTO	Loop
;			CALL	PowerOnInit

;--------------------------------------------------------------------
RandomCheck:
		INCF	RandomG,w
		BTFSS	STATUS,Z
		RETURN
		INCF	RandomH,w
		BTFSS	STATUS,Z
		RETURN
		INCF	RandomL,w
		BTFSS	STATUS,Z
		RETURN
; HALT
		GOTO	$
;--------------------------------------------------------------------
InitCounter:
			CLRF	CounterG
			CLRF	CounterH
			CLRF	CounterL
			RETURN
IncCounter:
			INCF	CounterL,f
			BTFSS	STATUS,Z
			GOTO	IncCounterRet
			INCF	CounterH,f
			BTFSS	STATUS,Z
			GOTO	IncCounterRet
			INCF	CounterG,f
; HALT
		GOTO	$
IncCounterRet:
			RETURN
;--------------------------------------------------------------------
; initialize counter to 0xFFFFFF
RandInit:
			MOVLW	0xFF
			MOVWF	RandomG
			MOVWF	RandomH
			MOVWF	RandomL
			RETURN
;--------------------------------------------------------------------
RandomGen:
			RRF	RandomL,w
			XORWF	RandomL,w
			ANDLW	0x01
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRF	RandomG,f
			RRF	RandomH,f
			RRF	RandomL,f
; calculate result
		CLRF	RandomOutH
		SWAPF	RandomG,w
		ANDLW	0xF0
		IORWF	RandomOutH,f
		SWAPF	RandomH,w
		ANDLW	0x0F
		IORWF	RandomOutH,f
;
		CLRF	RandomOutL
		SWAPF	RandomH,w
		ANDLW	0xF0
		IORWF	RandomOutL,f
		SWAPF	RandomL,w
		ANDLW	0x0F
		IORWF	RandomOutL,f

;		MOVLW	0x26
;		XORWF	RandomOutH,f
;		MOVLW	0x62
;		XORWF	RandomOutL,f

		MOVF	RandomL,w
		ADDWF	RandomH,w
		XORWF	RandomOutH,f
		XORWF	RandomOutL,f
			RETURN
;--------------------------------------------------------------------
			END
