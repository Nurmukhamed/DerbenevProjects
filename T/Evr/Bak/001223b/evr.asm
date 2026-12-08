; Date: 23-Dec-2000 Rev.A
;
;------------------- Project 'Cable TV Decoder' ------------------
; Resonator frequency is 10000KHz, 1 command=0.4mks

#include <p16f84.inc>  ; processor specific variable definitions
#include "ram.asm"

	 __CONFIG   _CP_ON & _WDT_ON & _PWRTE_ON & _HS_OSC
		LIST P=16F84
#define EEPROM	0			; true (1) in original version
#define DEBUG	0

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

		ORG	0x0000
;Begin:
		goto   Start

		ORG	0x0004
		goto	IntHandle

Start:		bsf    STATUS,RP0
		movlw  0xDF
		movwf  TMR0

		movlw  _Init_A
		movwf  PORTA	; TRISA
		movlw  _Init_B
		movwf  PORTB	; TRISB
		bcf    STATUS,RP0

		movlw  0x34
		movwf  PORTB
		bsf    PORTA,_EnableOSC
		call   Delay1s
		call   Delay1s
#if EEPROM
		clrf   EEADR
		bsf    STATUS,RP0
		bsf    EEDATA,0		; EECON1,RD
		bcf    STATUS,RP0
		movf   EEDATA,W
#else
		CLRW
#endif
		movwf  0x12
L0x18:		movlw  0x34
		movwf  PORTB
#if DEBUG
		bcf    PORTA,_NotUsed0
#else
;		NOP
#endif
		movlw  0x2
		movwf  0xD
L0x1D:		clrwdt
		movlw  0x05
		movwf  0xF

; wait for high level on RB0
L0x20:		btfss  PORTB,_InputSignal
		goto   L0x20

; then wait for low level on RB0
L0x22:		btfsc  PORTB,_InputSignal
		goto   L0x22

; this (low) level should last for AT LEAST 24 mks (next 60 commands)
L0x24:		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
		btfsc  PORTB,_InputSignal
		goto   L0x1D
; we have low level on RB0 at this point

; delay 2 mks
		nop
		nop
		nop
		nop
		movf   PORTB,W

; check for high-level (pulse) during next 9*0.4=3.6mks
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		andlw  (1<<_InputSignal)	;0x1
		btfsc  STATUS,Z
		goto   L0x1D		; found high-level pulse
		decfsz 0xF,f
		goto   L0x24

;--------------------------------------------------------------------
; this is 125*(8+3*0.4)+2*0.4=1150.8mks delay
		movlw  0x7D
		movwf  0xE
L0x75:		call   Delay2_0mks
		call   Delay2_0mks
		call   Delay2_0mks
		call   Delay2_0mks
		decfsz 0xE,f		; 1
		goto   L0x75		; 2
		clrwdt
;--------------------------------------------------------------------

		nop
		nop
		nop
		movlw  0x90		; Enable RB0/INT Interrupt
		movwf  INTCON
		nop
		nop
		nop
		nop
		nop
		nop
		nop
		nop

IntHandle:	movlw  	(0x34|(1<<_Select1))	;0x74	0111 0100
		movwf  PORTB
		GOTO	$+1
		GOTO	$+1
		bcf    INTCON,GIE
		call   GetCodes
		call   L0x225
		movlw  0x34
		movwf  PORTB
		btfss  0xC,4
		goto   L0x18
		decfsz 0xD,f
		goto   L0xA0
		movlw  0xA2	; (162*3+5)*0.4mks=196.4mks
		call   Delay
		GOTO	$+1
		bsf    0xC,0
		movlw  0x05
		movwf  0xD
		goto   L0xAD
L0xA0:		movlw  0xAB		; (171*3+5)*0.4=207.2mks
		call   Delay
		GOTO	$+1
		btfss  PORTB,_InputSignal
		goto   L0x18
		movlw  0xCB
		movwf  0xF
L0xA8:		movlw  0x9A		; (154*3+5)*0.4=186.8mks
		call   Delay
		decfsz 0xF,f
		goto   L0xA8
		goto   L0x1D
L0xAD:		call   L0x121
		GOTO	$+1
		nop
		movlw  0x34
		movwf  PORTB
		call   L0x1A1
		movlw  (0x34|(1<<_Select0)|(1<<_Select1))		;0x7C 0111 1100
		movwf  PORTB
#if DEBUG
		bcf    PORTA,_NotUsed2
		btfss  0xC,1
		bsf    PORTA,_NotUsed2
		nop
#else
		GOTO	$+1
		GOTO	$+1
#endif
		GOTO	$+1
		movlw  0x34
		movwf  PORTB
		bcf    PORTA,_EnableOSC
		btfsc  PORTB,_InputSignal
		bsf    PORTA,_EnableOSC
		call   Delay2_0mks
		call   Delay1_6mks
		movlw  0x34
		movwf  PORTB
		movlw  0x9	; (9*3+5)*0.4mks=12.8mks
		call   Delay
		GOTO	$+1
#if DEBUG
		bsf    PORTA,_NotUsed0
#else
		NOP
#endif
		btfsc  0xC,0
		goto   L0xD0
		movlw  0x18	; (24*3+5)*0.4=30.8mks
		call   Delay
		GOTO	$+1
L0xD0:		call   L0x159
		movlw  0x1
		xorwf  0xC,f
		goto   L0xAD

L0xD4:		movlw  0x34
		movwf  PORTB
		call   L0x1A1
		movlw  (0x30|(1<<_Select0)|(1<<_Select1))  ;0x78
		movwf  PORTB
#if DEBUG
		bsf    PORTA,_NotUsed1
#else
		NOP
#endif
		call   Delay1_6mks
#if DEBUG
		bcf    PORTA,_NotUsed1
#else
		NOP
#endif
		movlw  0x34
		movwf  PORTB
		bcf    PORTA,_EnableOSC
		btfsc  PORTB,_InputSignal
		bsf    PORTA,_EnableOSC
		call   Delay2_0mks
		call   Delay1_6mks
		movlw  	(0x34|(1<<_Select1))	;0x74	0111 0100
		movwf  PORTB
		call   GetCodes
		movlw  (0x34|(1<<_Select0)|(1<<_Select1))	;0x7C 0111 1100
		movwf  PORTB
		GOTO	$+1
		movlw  (0x30|(1<<_Select0)|(1<<_Select1))  ;0x78
		movwf  PORTB
		call   Delay2_4mks
		movlw  0x34
		movwf  PORTB
		bcf    PORTA,_EnableOSC
		btfsc  PORTB,_InputSignal
		bsf    PORTA,_EnableOSC
		call   Delay2_0mks
		call   Delay1_6mks
		movlw  0x34
		movwf  PORTB
		call   L0x225
		movlw  0x8
		btfss  0xC,4
		xorwf  PORTA,f
		call   Delay2_4mks
		movlw  0x34
		movwf  PORTB
		call   L0x1A1
		movlw  (0x30|(1<<_Select0)|(1<<_Select1))  ;0x78
		movwf  PORTB
		call   Delay2_4mks
		movlw  0x34
		movwf  PORTB
		bcf    PORTA,_EnableOSC
		btfsc  PORTB,_InputSignal
		bsf    PORTA,_EnableOSC
		call   Delay2_0mks
		call   Delay1_6mks
		movlw  0x34
		movwf  PORTB
		decf   0xD,f
		btfsc  STATUS,Z
		goto   L0x18
		movlw  0x05
		btfsc  0xC,4
		movwf  0xD
		movlw  0x34
		btfsc  0xC,1
		movlw  0x3C
		movwf  PORTB
		movlw  0x1E	; (30*3+5)*0.4=38mks
		call   Delay
		movlw  0x34
		movwf  PORTB
		call   Delay2_4mks
		call   Delay2_4mks
		call   Delay2_0mks
		call   L0x145
		call   Delay2_4mks
		call   Delay2_0mks
		call   Delay2_0mks
		call   L0x145
		return

L0x121:		movlw  0x1
		movwf  0x11
		movlw  0x1C
		movwf  0x10
L0x125:		clrwdt
		GOTO	$+1
		movlw  0x2E
		movwf  PORTB
		nop
		call   L0x19E
		movlw  0x4E
		movwf  PORTB
		call   Delay2_4mks
		movlw  0x2E
		movwf  PORTB
		bcf    PORTA,_EnableOSC
		btfss  PORTB,_InputSignal
		bsf    PORTA,_EnableOSC
		call   Delay2_4mks
		nop
		movlw  0x26
		btfss  0xC,1
		movlw  0x2E
		movwf  PORTB
		movlw  0x24	; (36*3+5)*0.4=45.2mks
		call   Delay
		decf   0x10,f
		comf   0x10,W
		btfsc  STATUS,Z
		decf   0x11,f
		movf   0x10,W
		iorwf  0x11,W
		btfss  STATUS,Z
		goto   L0x125
		return

L0x145:		movlw  0x34
		movwf  PORTB
		call   L0x1A1
		movlw  (0x30|(1<<_Select0)|(1<<_Select1))  ;0x78
		movwf  PORTB
		call   Delay2_4mks
		movlw  0x34
		movwf  PORTB
		bcf    PORTA,_EnableOSC
		btfsc  PORTB,_InputSignal
		bsf    PORTA,_EnableOSC
		call   Delay2_0mks
		call   Delay1_6mks
		movlw  0x34
		movwf  PORTB
		movlw  0x21	; (33*3+5)*0.4=41.6mks
		call   Delay
		GOTO	$+1
		return

L0x159:		movlw  0x05
		movwf  0xF
L0x15B:		call   Delay2_4mks
		call   L0x1A1
		call   Delay1_6mks
		movlw  0x34
		movwf  PORTB
		nop
		movlw  0x11	; (17*3+5)*0.4=22.4mks
		call   Delay
		decfsz 0xF,f
		goto   L0x15B
		GOTO	$+1
		movlw  0x05
		movwf  0xF
L0x169:		GOTO	$+1
		nop
		call   L0x1A1
		movlw  0x13	; (19*3+5)*0.4=24.8mks
		call   Delay
		GOTO	$+1
		movlw  0x34
		movwf  PORTB
		decfsz 0xF,f
		goto   L0x169
		nop
		movlw  0x4
		movwf  0xF
L0x178:		nop
		call   L0x1A1
		call   Delay1_6mks
		movlw  0x34
		movwf  PORTB
		movlw  0x13	; (19*3+5)*0.4=24.8mks
		call   Delay
		decfsz 0xF,f
		goto   L0x178
		GOTO	$+1
		call   L0x1A1
		movlw  0x7C
		movwf  PORTB
		GOTO	$+1
		movlw  0x34
		movwf  PORTB
		movlw  0x11	; (17*3+5)*0.4=22.4mks
		call   Delay
		nop
		btfsc  0xC,0
		goto   L0x193
		movlw  0x18	; (24*3+5)*0.4=30.8mks
		call   Delay
		GOTO	$+1
L0x193:		movlw  0x0F	; 16
		movwf  0x0F
L0x195:		call   L0x145
		call   Delay2_4mks
		call   Delay2_4mks
		nop
		decfsz 0xF,f
		goto   L0x195
		nop
		call   L0xD4
		return

L0x19E:		MOVLW	(0x26|(1<<_Select0)|(1<<_Select1))	;0x6E
		movwf  PORTB
		return

L0x1A1:		movlw  (0x34|(1<<_Select0)|(1<<_Select1))	;0x7C 0111 1100
		movwf  PORTB
		return

GetCodes:	rrf    PORTB,W
		rlf    Code00,f
		nop
		rrf    PORTB,W
		rlf    Code00,f
		nop
		rrf    PORTB,W
		rlf    Code00,f
		rrf    PORTB,W
		rlf    Code00,f
		nop
		rrf    PORTB,W
		rlf    Code00,f
		nop
		rrf    PORTB,W
		rlf    Code00,f
		nop
		rrf    PORTB,W
		rlf    Code00,f
		nop
		rrf    PORTB,W
		rlf    Code00,f
		rrf    PORTB,W
		rlf    Code01,f
		nop
		rrf    PORTB,W
		rlf    Code01,f
		nop
		rrf    PORTB,W
		rlf    Code01,f
		nop
		rrf    PORTB,W
		rlf    Code01,f
		nop
		rrf    PORTB,W
		rlf    Code01,f
		rrf    PORTB,W
		rlf    Code01,f
		nop
		rrf    PORTB,W
		rlf    Code01,f
		nop
		rrf    PORTB,W
		rlf    Code01,f
		nop
		rrf    PORTB,W
		rlf    Code02,f
		rrf    PORTB,W
		rlf    Code02,f
		nop
		rrf    PORTB,W
		rlf    Code02,f
		nop
		rrf    PORTB,W
		rlf    Code02,f
		nop
		rrf    PORTB,W
		rlf    Code02,f
		nop
		rrf    PORTB,W
		rlf    Code02,f
		rrf    PORTB,W
		rlf    Code02,f
		nop
		rrf    PORTB,W
		rlf    Code02,f
		nop
		rrf    PORTB,W
		rlf    Code03,f
		nop
		rrf    PORTB,W
		rlf    0x18,f
		nop
		rrf    PORTB,W
		rlf    Code03,f
		rrf    PORTB,W
		rlf    Code03,f
		nop
		rrf    PORTB,W
		rlf    Code03,f
		nop
		rrf    PORTB,W
		rlf    Code03,f
		nop
		rrf    PORTB,W
		rlf    Code03,f
		nop
		rrf    PORTB,W
		rlf    Code03,f
		rrf    PORTB,W
		rlf    Code04,f
		nop
		rrf    PORTB,W
		rlf    Code04,f
		nop
		rrf    PORTB,W
		rlf    Code04,f
		nop
		rrf    PORTB,W
		rlf    Code04,f
		nop
		rrf    PORTB,W
		rlf    Code04,f
		rrf    PORTB,W
		rlf    Code04,f
		nop
		rrf    PORTB,W
		rlf    Code04,f
		nop
		rrf    PORTB,W
		rlf    Code04,f
		nop
		rrf    PORTB,W
		rlf    0x1A,f
		nop
		rrf    PORTB,W
		rlf    0x1A,f
		rrf    PORTB,W
		rlf    0x1A,f
		nop
		rrf    PORTB,W
		rlf    0x1A,f
		nop
		rrf    PORTB,W
		rlf    0x1A,f
		nop
		rrf    PORTB,W
		rlf    0x1A,f
		return

L0x225:		rlf    0x1A,f
		rlf    0x1A,f
		movlw  0x0D		; (13*3+5)*0.4=17.6mks
		call   Delay
		nop
#if EEPROM
		bsf    STATUS,RP0
		bcf    EEDATA,2		; EECON1,WREN
		bcf    STATUS,RP0
#else
		GOTO	$+1
		NOP
#endif
		bsf    0xC,4
		comf   Code03,W
		xorwf  Code01,W
		btfss  STATUS,Z
		bcf    0xC,4
		comf   Code04,W
		xorwf  Code02,W
		btfss  STATUS,Z
		bcf    0xC,4
		btfss  0xC,4
		goto   Delay21_2mks
		swapf  Code00,W
		xorwf  Code00,W
		xorwf  0x1A,W
		andlw  0xF0
		btfss  STATUS,Z
		bcf    0xC,4
		btfss  0xC,4
		goto   L0x272
		swapf  0x12,W
		movwf  0x14
		rrf    0x14,f
		rrf    0x14,f
		xorwf  0x14,W
		andlw  0x3
		addlw  Code01	; 0x16
		movwf  FSR
		bcf    0xC,1
		movf   INDF,W
		xorwf  0x1A,W
		andlw  0x4
		btfss  STATUS,Z
		bsf    0xC,1
		movf   Code00,W
		andlw  0x1F
		xorlw  0x11
		movlw  0x2
		btfss  STATUS,Z
		movwf  0x13
		movf   Code01,W
		xorlw  0x05
		movlw  0x2
		btfss  STATUS,Z
		movwf  0x13
		decfsz 0x13,f
		goto   Delay8_8mks
		movf   0x12,W
		xorwf  Code02,W
		andlw  0xF0
		btfsc  STATUS,Z
		goto   Delay6_0mks
#if EEPROM
		clrf   EEADR
#else
		NOP
#endif
		movf   Code02,W
		movwf  0x12
#if EEPROM
		movwf  EEDATA
		bsf    STATUS,RP0
		bsf    EEDATA,WREN		; EECON1,WREN
		movlw  0x55
		movwf  EEADR
		movlw  0xAA
		movwf  EEADR
		bsf    EEDATA,WR		; EECON1,WR
		bcf    STATUS,RP0
#else
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		NOP
#endif
		return

Delay21_2mks:	movlw  0xE	; (14*3+5)*0.4=18.8mks
		call   Delay
		GOTO	$+1
		return		; 2

L0x272:		xorwf  0x12,W
		xorlw  0x10
		andlw  0xF0
		movlw  0x2
		btfsc  STATUS,Z
		xorwf  0xC,f
		call   Delay2_4mks
		call   Delay2_0mks
		call   Delay2_0mks
		call   Delay2_0mks
Delay8_8mks:	call   Delay2_0mks
Delay6_0mks:	call   Delay2_4mks
		call   Delay2_0mks
		return			; 2

;--------------------------------------------------------------------
; Delay (3*n+5)*0.4mks (including CALL)
Delay:		movwf  0xE	; 1
Dly:		decfsz 0xE,f	; 1*n
		goto   Dly	; 2*n
Delay2_4mks:	nop
Delay2_0mks:	nop		; 1
Delay1_6mks:	return		; 2

Delay1s:	movlw  0x64	; D'100'
		movwf  0x11
L0x288:		clrwdt
		movlw  0x64	; D'100'	; this is for 10 ms
		movwf  0x10
; This cycle is 99.6mks
L0x28B:		movlw  0x50	; 1	; (80*3+5)*0.4=98mks
		call   Delay
		decfsz 0x10,f	; 1
		goto   L0x28B	; 2

		decfsz 0x11,f
		goto   L0x288
		return

		END

