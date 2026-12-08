; Date: 31-May-2002 Rev. A
; <LIGHTS03 Project>
; Status: 

; Schematics: n/a

; F=8MHz 
; 1 command=.5 mks
#define CLOCK D'8000000'
#define DEBUG	0

			TITLE	"Project"
			LIST P=16F628
#include <p16F628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF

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

;--------------------------------------------------------------------
; Main Cycle
Begin:

Begin0:
			CLRWDT
; set initial values
; 01
			MOVLW	0x06
			MOVWF	WrkR0
			CALL	Proc2

; 02
			MOVLW	0x05
			MOVWF	WrkR0
			CALL	Proc2
; 03
			MOVLW	0x03
			MOVWF	WrkR0
			CALL	Proc2
; 04
			MOVLW	0x05
			MOVWF	WrkR0
			CALL	Proc2
; 05
			MOVLW	0x06
			MOVWF	WrkR0
			CALL	Proc2
; 06
			MOVLW	0x5
			MOVWF	WrkR0
			CALL	Proc2
; 07
			MOVLW	0x03
			MOVWF	WrkR0
			CALL	Proc2
; 08
			MOVLW	0x05
			MOVWF	WrkR0
			CALL	Proc2
; 09
			MOVLW	0x06
			MOVWF	WrkR0
			CALL	Proc2
; 10
			MOVLW	0x00
			MOVWF	WrkR0
			CALL	Proc2
; 11
			MOVLW	0x01
			MOVWF	WrkR0
			CALL	Proc2
; 12
			MOVLW	0x03
			MOVWF	WrkR0
			CALL	Proc2
; 13
			MOVLW	0x07
			MOVWF	WrkR0
			CALL	Proc2
; 14
			MOVLW	0x00
			MOVWF	WrkR0
			CALL	Proc2
; 15
			MOVLW	0x07
			MOVWF	WrkR0
			CALL	Proc2
; 16
			MOVLW	0x00
			MOVWF	WrkR0
			CALL	Proc2
; 17
			MOVLW	0x01
			MOVWF	WrkR0
			CALL	Proc2
; 18
			MOVLW	0x03
			MOVWF	WrkR0
			CALL	Proc2
; 19
			MOVLW	0x07
			MOVWF	WrkR0
			CALL	Proc2
; 20
			MOVLW	0x00
			MOVWF	WrkR0
			CALL	Proc2
; 21
			MOVLW	0x07
			MOVWF	WrkR0
			CALL	Proc2
; 22
			MOVLW	0x06
			MOVWF	WrkR0
			CALL	Proc2
; 23
			MOVLW	0x05
			MOVWF	WrkR0
			CALL	Proc2
; 24
			MOVLW	0x03
			MOVWF	WrkR0
			CALL	Proc2
; 25
			MOVLW	0x07
			MOVWF	WrkR0
			CALL	Proc2
; 26
			MOVLW	0x01
			MOVWF	WrkR0
			CALL	Proc2
; 27
			MOVLW	0x02
			MOVWF	WrkR0
			CALL	Proc2
; 28
			MOVLW	0x04
			MOVWF	WrkR0
			CALL	Proc2

			GOTO	Begin0

;--------------------------------------------------------------------
Proc:
		MOVWF	DelayValue
		CALL	UpdateLEDs
		CALL	Delay
		RETURN

;--------------------------------------------------------------------
Proc2:
		MOVLW	.2
		GOTO	Proc

;--------------------------------------------------------------------
Delay:
#if !DEBUG
; Delay nn*100ms
		MOVF	DelayValue,w
		MOVWF	DelayVal
DelayS1:
; Delay100ms
		MOVLW	.100
		MOVWF	DelayInt
DelayS2:
		MOVLW	.100
		MOVWF	Delay1
Delay100ms01:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1

		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		CLRWDT
		DECFSZ	Delay1,f
		GOTO	Delay100ms01	; 10mks for one cycle@8MHz

		DECFSZ	DelayInt,f
		GOTO	DelayS2

		DECFSZ	DelayVal,f
		GOTO	DelayS1
#else
		CLRWDT
#endif
		RETURN

;--------------------------------------------------------------------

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
			CALL	UpdateLEDs
			RETURN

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
			MOVF	WrkR0,w
			BTFSC	PORTA,_Inversion
			XORLW	0xFF
			MOVWF	RAMportB
			GOTO	UpdatePortB

;--------------------------------------------------------------------


			END

