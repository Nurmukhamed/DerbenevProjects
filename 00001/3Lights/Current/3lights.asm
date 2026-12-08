; Date: 28-Dec-2000 Rev. A
;
;------------------- Project '3 Lights flasher' ---------------
;
; F=4 MHz
; 1 command=1 mks or 2 mks

TRUE	equ	1
FALSE	equ	0

#define DEBUG		0 ;FALSE 	; TRUE	; removes delay
#define PIC16F84	0
#define RELAY_TEST	0

		TITLE	"Project"

#if PIC16F84
		LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ON & _WDT_ON & _PWRTE_ON & _XT_OSC
#else
		LIST P=16C54B
#include <p16c5x.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ON & _WDT_ON & _XT_OSC
#endif

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"


		ORG	0000h

		GOTO	Start		; 0000
#if PIC16F84
		NOP			; 0002
		NOP			; 0002
		NOP			; 0003
		GOTO	Interrupt	; 0004
;--------------------------------------------------------------------
Interrupt:
		CLRF	INTCON
		RETFIE
#endif

;--------------------------------------------------------------------
Start:
 		CALL	PowerOnInit

;--------------------------------------------------------------------
; Main Cycle
Begin:
		CALL	Init

Begin0:
		CLRWDT
#if RELAY_TEST
		MOVLW	0x00
		MOVWF	PORTA

		MOVLW	.5
		CALL	Delay10n

		MOVLW	0x01
		MOVWF	PORTA

		MOVLW	.5
		CALL	Delay10n
		GOTO	Begin0
#endif

; 00
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	D'2'
		CALL	Proc
; 01
		MOVLW	0x01
		MOVWF	WrkR0
		MOVLW	D'2'
		CALL	Proc

; 02
		MOVLW	0x03
		MOVWF	WrkR0
		MOVLW	D'2'
		CALL	Proc

; 03
		MOVLW	0x07
		MOVWF	WrkR0
		MOVLW	D'20'
		CALL	Proc

		GOTO	Begin0

;--------------------------------------------------------------------
Proc1:
		MOVLW	.1
Proc:
		MOVWF	DelayValue
		CALL	UpdateOutput
		CALL	Delay
#if PIC16F84
		RETURN
#else
		RETLW	0x00
#endif

;--------------------------------------------------------------------
UpdateOutput:
#if DEBUG
		RETURN
#endif
; wait for zero voltage on the line
UpdateOutputZ:
		CLRWDT
		BTFSC	PORTB,_Voltage
		GOTO	UpdateOutputZ
; Wait for 3 ms - for selected relays to hit zero voltage crossing - T(on)=6..8ms
; Delay 3 ms
		MOVLW	.3
		MOVWF	DelayInt
Delay3ms01:
		MOVLW	.100
		MOVWF	Delay1
Delay3ms02:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		CLRWDT
		DECFSZ	Delay1,f
		GOTO	Delay3ms02	; 10mks for one cycle

		DECFSZ	DelayInt,f
		GOTO	Delay3ms01
; end of delay 3ms

; set data for reg0
		MOVF	WrkR0,w
;		MOVWF	RAMportA
		MOVWF	PORTA
#if PIC16F84
		RETURN
#else
		RETLW	0x00
#endif
		
;--------------------------------------------------------------------
Init:
; Initialize variables
#if PIC16F84
		RETURN
#else
		RETLW	0x00
#endif

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F84
; Set Page 0
;		BCF	STATUS,RP0	; this seems to be unnecessary
#else
; Set Program Page 0 (00h-1ffh)
		BCF	STATUS,PA1	; this seems to be unnecessary
		BCF	STATUS,PA0
#endif

#if PIC16F84
; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	PORTA		; Set data direction for PORTA
		MOVLW	_Init_B
		MOVWF	PORTB		; Set data direction for PORTB
		BCF	STATUS,RP0
#else
		MOVLW	_Init_A
		TRIS	PORTA		; Set data direction for PORTA
		MOVLW	_Init_B
		TRIS	PORTB		; Set data direction for PORTB
#endif

; set prescaler to WDT, set 1:128 prescaler rate
; 
		CLRWDT
		CLRF	TMR0
#if PIC16F84
		MOVLW	B'1000000'|(1<<PSA)+(1<<PS0)+(1<<PS1)+(1<<PS2)
		MOVLW	OPTION_REG
#else
#endif
		CLRF	PORTA		; 
		CLRF	PORTB		; turn off everything
#if PIC16F84
		RETURN
#else
		RETLW	0x00
#endif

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
		CLRWDT
		DECFSZ	Delay1,f
		GOTO	Delay100ms01	; 10mks for one cycle

		DECFSZ	DelayInt,f
		GOTO	DelayS2

		DECFSZ	DelayVal,f
		GOTO	DelayS1
#else
		CLRWDT
#endif
#if PIC16F84
		RETURN
#else
		RETLW	0x00
#endif

;--------------------------------------------------------------------
Delay10n:
#if !DEBUG
; Delay nn*10ms
;;		MOVF	DelayValue,w
		MOVWF	DelayVal
DelayS1_:
; Delay10ms
		MOVLW	.10
		MOVWF	DelayInt
DelayS2_:
		MOVLW	.100
		MOVWF	Delay1
Delay100ms01_:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		CLRWDT
		DECFSZ	Delay1,f
		GOTO	Delay100ms01_	; 10mks for one cycle

		DECFSZ	DelayInt,f
		GOTO	DelayS2_

		DECFSZ	DelayVal,f
		GOTO	DelayS1_
#else
		CLRWDT
#endif
#if PIC16F84
		RETURN
#else
		RETLW	0x00
#endif

;--------------------------------------------------------------------
		END

