; Date: 2003-0614
;------- Project 'T\Gen400' -------
; Status: initial

#define CLOCK	D'7372800'
#define PIC16F630	1
;#define DEBUG	0

#if CLOCK!=D'7372800'
	Error	"Unsupported Clock speed"
#endif

			TITLE	"PROJECT"
			LIST P=16F630

#include <p16f630.inc>        ; processor specific variable definitions
;	__CONFIG _CP & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF
	__CONFIG _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF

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
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
; 2304 / 1536 clocks for half of the period
			BTFSC	PORTA,_Disable
			GOTO	Disabled
; process button here
; Button check routine (10 commands)
; < begin
			BTFSS	PORTA,_FreqSelectButton
			GOTO	ChkButton01
; not pressed
			BCF	Flag,_Pressed
			GOTO	ChkButtonRet02
ChkButton01:
; pressed
; check flag
			BTFSC	Flag,_Pressed
			GOTO	ChkButtonRet01	; ignore long press
; first press detected
			BSF	Flag,_Pressed
; change frequency
			MOVLW	(1<<_Freq400)
			XORWF	Flag,f
			GOTO	ChkButtonRet
ChkButtonRet02:
			NOP
ChkButtonRet01:
			GOTO	$+1
			GOTO	$+1
ChkButtonRet:
; > end
; delay 1536-34=1502mks
; < begin
			MOVLW	D'149'
			MOVWF	LoopCounter
MainCycle01:
			BTFSC	PORTA,_Disable
			GOTO	Disabled
			BTFSC	PORTA,_Disable
			GOTO	Disabled
			BTFSC	PORTA,_Disable
			GOTO	Disabled
			NOP
			DECFSZ	LoopCounter,f
			GOTO	MainCycle01		; *10
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
; > end
			BTFSS	Flag,_Freq400
			GOTO	MainCycle03
			NOP
; if freq=400Hz then do 2304-1536=768 commands
; delay 768mks
; < begin
			MOVLW	D'76'
			MOVWF	LoopCounter
MainCycle02:
			BTFSC	PORTA,_Disable
			GOTO	Disabled
			BTFSC	PORTA,_Disable
			GOTO	Disabled
			BTFSC	PORTA,_Disable
			GOTO	Disabled
			NOP
			DECFSZ	LoopCounter,f
			GOTO	MainCycle02		; *10
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
; > end
MainCycle03:
; update LED (on if 400Hz)
			BCF	RAMportA,_LED
			BTFSC	Flag,_Freq400
			BSF	RAMportA,_LED
			MOVF	RAMportA,w
			MOVWF	PORTA
; change output signals
			MOVLW	(1<<_NotOut0)|(1<<_NotOut1)
			IORWF	RAMportC,w
			MOVWF	KeepState
; _Selection=0: Out0=0, Out1=1; _Selection=1: Out0=1, Out1=0
			MOVLW	(1<<_Selection)
			XORWF	Flag,f

			BCF	RAMportC,_NotOut0
			BTFSC	Flag,_Selection
			BSF	RAMportC,_NotOut0
			BSF	RAMportC,_NotOut1
			BTFSC	Flag,_Selection
			BCF	RAMportC,_NotOut1
; disable both outputs
			MOVF	KeepState,w
			MOVWF	PORTC
; update outputs (change polarity)
			MOVF	RAMportC,w
			MOVWF	PORTC
			GOTO	MainCycle
;--------------------------------------------------------------------
Disabled:
			CLRWDT
; disable outputs
			BSF	RAMportC,_NotOut0
			BSF	RAMportC,_NotOut1
			CALL	UpdatePortC

			BTFSC	PORTA,_Disable
			GOTO	Disabled
			GOTO	MainCycle

;--------------------------------------------------------------------
Init:
			BCF	Flag,_Pressed
			BCF	Flag,_FirstPress
			BSF	Flag,_Freq400
			CLRF	ButtonCounter
			RETFIE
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
UpdatePortC:
			MOVWF	RAMportCtemp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	RAMportCtemp,w
			RETURN
			
;--------------------------------------------------------------------
PowerOnInit:
			CLRF	RAMportC
; disable outputs
			BSF	RAMportC,_NotOut0
			BSF	RAMportC,_NotOut1
			CALL	UpdatePortC
#if PIC16F630
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

			CLRF	INTCON

; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON

			CLRF	PIR1
; calibration
;			MOVLW	0xFF	; Maximum frequency
			MOVLW	0x80	; center frequency

			BSF	STATUS,RP0
	        	MOVWF	OSCCAL	& 0x07F

			MOVLW	(1<<NOT_GPPU)|(1<<INTEDG)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			MOVWF	OPTION_REG & 0x7F
			BCF	STATUS,RP0

#endif
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTB
			BCF	STATUS,RP0

			RETURN

;--------------------------------------------------------------------
			END
