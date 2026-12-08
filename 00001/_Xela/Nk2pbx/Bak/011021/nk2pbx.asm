; Date: 21-Oct-2001 Rev. A
; <NK2PBX Project>
;--------- Project 'N5110 to PBX gateway interface' ---------
; Status: 

; Schematics: 2001-1017

#define CLOCK	32768
; 1 command=.125 ms

; PIC16F84 (test version) of PIC12C508 (final version)
#define PIC16F84	1
#define LED		1

#if PIC16F84
			LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
			__CONFIG   _CP_ON & _WDT_ON & _PWRTE_ON & _LP_OSC
#else
			LIST P=12C508A
#include <p12c508a.inc>        ; processor specific variable definitions
			__CONFIG   _MCLRE_OFF & _CP_OFF & _WDT_ON & _LP_OSC
#endif

			INCLUDE	"Ram.asm"
			INCLUDE	"Pins.asm"
			INCLUDE "Const.asm"

			ORG	0000h
			GOTO	PowerUp		; 0000
#if !PIC16F84
; fill the forst 64 locations with text (which can be be read out during code protection)
			RETLW	'N'
			RETLW	'K'
			RETLW	'2'
			RETLW	'P'
			RETLW	'B'
			RETLW	'X'
			RETLW	' '
			RETLW	'v'
			RETLW	'0'
			RETLW	'1'
			RETLW	'1'
			RETLW	'0'
			RETLW	'2'
			RETLW	'1'
			RETLW	' '

			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '

			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '

			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
			RETLW	' '
#else
			ORG	0005h
#endif
PowerUp:
; initialize ports and variables
#if PIC16F84
			CLRF	RAMportB
			CLRF	PORTB
			CLRF	PORTA
#else
			CLRF	RAM_GPIO
			CLRF	GPIO
#endif
#if !PIC16F84
			MOVLW	(1<<NOT_GPPU)|(1<<NOT_GPWU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			OPTION
			MOVLW	_TRIS
			TRIS	GPIO
#else
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA		; Set data direction for Port_A
			MOVLW	_Init_B
			MOVWF	PORTB		; Set data direction for Port_B
; set prescaler to WDT, set 1:128 prescaler rate
; 
			MOVLW	(1<<NOT_RBPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			MOVWF	OPTION_REG
			BCF	STATUS,RP0
			CLRF	RAMportB

			MOVLW	0x00		; disable all interrupts
			MOVWF	INTCON
#endif
; initialize variables
			MOVLW	HIGH	_FlashInterval
			MOVWF	FlashCounterH
			MOVLW	LOW	_FlashInterval
			MOVWF	FlashCounterL
			GOTO	WaitingForNK

; startup delay (appx 300ms) @ 32768Hz
			MOVLW	0xFF
			MOVWF	temp
StartupDelay:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	temp,f
			GOTO	StartupDelay

;--------------------------------------------------------------------
; wait for cell phone to be activated by incoming ring
WaitingForNK:
			CLRWDT
#if PIC16F84
			BTFSS	PORTB,_NK_NotActive
			GOTO	WaitingForNK_01
#else
			BTFSS	GPIO,_NK_NotActive
			GOTO	WaitingForNK_01
#endif
; decrement FlashCounter and check it for -1 (0xFFFF)
			DECF	FlashCounterL,f
			MOVF	FlashCounterL,w
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	WaitingForNK_02

			DECF	FlashCounterH,f
			MOVF	FlashCounterH,w
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	WaitingForNK_02
; reload FlashCounter
			MOVLW	HIGH	_FlashInterval
			MOVWF	FlashCounterH
			MOVLW	LOW	_FlashInterval
			MOVWF	FlashCounterL
			MOVLW	1<<_LED
#if PIC16F84
			XORWF	RAMportB,f
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			XORWF	RAM_GPIO,f
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif

WaitingForNK_02:
			GOTO	WaitingForNK
WaitingForNK_01:
; generate OH level for PBX to occupy the extension line
#if PIC16F84
			BSF	RAMportB,_LineOH
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BSF	RAM_GPIO,_LineOH
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif

; generate OH pulse for Nokia
#if PIC16F84
			BSF	RAMportB,_NK_OH_Pulse
#if LED
			BSF	RAMportB,_LED
#endif
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BSF	RAM_GPIO,_NK_OH_Pulse
#if LED
			BSF	RAM_GPIO,_LED
#endif
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
#if CLOCK == 32768
; delay 40ms (320 commands * 0.125ms) @ 32768Hz
			MOVLW	D'80'
			MOVWF	temp
Delay40:
			CLRWDT
			DECFSZ	temp,f
			GOTO	Delay40		; * 4
#else
			ERROR	"Update delay for different clock"
#endif

#if PIC16F84
			BCF	RAMportB,_NK_OH_Pulse
#if LED
			BCF	RAMportB,_LED
#endif
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BCF	RAM_GPIO,_NK_OH_Pulse
#if LED
			BCF	RAM_GPIO,_LED
#endif
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif

			GOTO	TalkProcess

;--------------------------------------------------------------------
; wait for cell phone to be deactivated (connection terminated)
TalkProcess:
			CLRWDT
#if PIC16F84
			BTFSC	PORTB,_NK_NotActive
			GOTO	TalkProcess01
#else
			BTFSC	GPIO,_NK_NotActive
			GOTO	TalkProcess01
#endif
; decrement FlashCounter and check it for -1 (0xFFFF)
			DECF	FlashCounterL,f
			MOVF	FlashCounterL,w
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	TalkProcess02

			DECF	FlashCounterH,f
			MOVF	FlashCounterH,w
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	TalkProcess02
; reload FlashCounter
			MOVLW	HIGH	_FlashInterval1
			MOVWF	FlashCounterH
			MOVLW	LOW	_FlashInterval1
			MOVWF	FlashCounterL
			MOVLW	1<<_LED
#if PIC16F84
			XORWF	RAMportB,f
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			XORWF	RAM_GPIO,f
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			GOTO	TalkProcess
TalkProcess02:
			GOTO	TalkProcess
TalkProcess01:
; free PBX extension
#if PIC16F84
			BCF	RAMportB,_LineOH
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BCF	RAM_GPIO,_LineOH
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			GOTO	WaitingForNK

;--------------------------------------------------------------------
			END

