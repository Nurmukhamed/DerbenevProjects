; Date: 20-Jan-2002 Rev.A
;
;------------------- Project 'Cable TV Code generator' ------------------
; Status: looks OK

; 
#define CLOCK D'20000'

#define PIC16F628	1
#define DEBUG	0

		TITLE	"Project"

#if PIC16F628
			LIST P=16F628
#include <p16F628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF
#endif

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

		ORG	0x0000
;Begin:
		goto   Start

		ORG	0x0004
		goto	IntHandle

Start:
#if PIC16F628
; set comparators mode (turn the comparators off)
		MOVLW	((1<<CM0)|(1<<CM1)|(1<<CM2))
		MOVWF	CMCON
#if DEBUG
	clrwdt
;	goto aaa
	CALL	L0x225a
	goto	$
#endif

		bsf    STATUS,RP0
		movlw  0xDF
		movwf  TMR0		; OPTION
#endif
		movlw  _Init_A
		movwf  PORTA	; TRISA
		movlw  _Init_B
		movwf  PORTB	; TRISB
		bcf    STATUS,RP0

		CLRF	PORTA

		movwf  R0x12
		GOTO	Start1
Start1:
		BCF	PORTA,_Strobe
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB

		movlw  0x2
		movwf  R0x0D
L0x1D:		NOP	; clrwdt
		movlw  0x05
		movwf  R0x0F

		BCF	Flag,_Even
; wait for high level on RB0
WaitHigh:
		btfss  PORTA,_InputSignal
		goto   WaitHigh

; then wait for low level on RB0
WaitLow:
		btfsc  PORTA,_InputSignal
		goto   WaitLow

; this (low) level should last for AT LEAST 24 mks (next 120 commands)
L0x24:
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D			; 10
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D			; 20
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D			; 30
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D			; 40
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D			; 50
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D			; 60
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D			; 70
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D			; 80
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D			; 90
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D			; 100
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D			; 110
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D
		btfsc  PORTA,_InputSignal
		goto   L0x1D			; 120

; we have low level on RB0 at this point

; delay 2 mks
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1

		movf   PORTA,W

; check for high-level (pulse) during next 18*0.2=3.6mks
		iorwf  PORTA,W
		iorwf  PORTA,W
		iorwf  PORTA,W
		iorwf  PORTA,W
		iorwf  PORTA,W
		iorwf  PORTA,W
		iorwf  PORTA,W
		iorwf  PORTA,W

		iorwf  PORTA,W
		iorwf  PORTA,W
		iorwf  PORTA,W
		iorwf  PORTA,W
		iorwf  PORTA,W
		iorwf  PORTA,W
		iorwf  PORTA,W
		iorwf  PORTA,W
		iorwf  PORTA,W
		andlw  (1<<_InputSignal)	;0x1
		btfsc  STATUS,Z
		goto   L0x1D
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		decfsz R0x0F,f		; found high-level pulse
		goto   L0x24
;--------------------------------------------------------------------
; delay 160 mks =5*32
; 80 clk =32mks
	MOVLW	D'24'	; 1
	CALL	DelayR	; 78 clk
	NOP
; 80 clk =32mks
	MOVLW	D'24'	; 1
	CALL	DelayR	; 78 clk
	NOP
; 80 clk =32mks
	MOVLW	D'24'	; 1
	CALL	DelayR	; 78 clk
	NOP
; 80 clk =32mks
	MOVLW	D'24'	; 1
	CALL	DelayR	; 78 clk
	NOP
; 80 clk =32mks
	MOVLW	D'24'	; 1
	CALL	DelayR	; 78 clk
	NOP
;--------------------------------------------------------------------
; delay 160 mks =5*32
; 80 clk =32mks
	MOVLW	D'24'	; 1
	CALL	DelayR	; 78 clk
	NOP
; 80 clk =32mks
	MOVLW	D'24'	; 1
	CALL	DelayR	; 78 clk
	NOP
; 80 clk =32mks
	MOVLW	D'24'	; 1
	CALL	DelayR	; 78 clk
	NOP
; 80 clk =32mks
	MOVLW	D'24'	; 1
	CALL	DelayR	; 78 clk
	NOP
; 80 clk =32mks
	MOVLW	D'24'	; 1
	CALL	DelayR	; 78 clk
	NOP
;--------------------------------------------------------------------
; Look for sync pulse
; 80 clk
		NOP
		GOTO	$+1
		GOTO	$+1
		BCF	Flag0,_HalfLine
		btfss	PORTA,_InputSignal	; sc
		BSF	Flag0,_HalfLine

		BTFSS	Flag0,_HalfLine
		BCF	PORTA,_Line
		BTFSC	Flag0,_HalfLine
		BSF	PORTA,_Line
		NOP
		
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1

		MOVLW	D'18'
		CALL	Delay	; 60
		
; 80 clk <end>

; 80 clk =32mks
	MOVLW	D'24'	; 1
	CALL	DelayR	; 78 clk
	NOP

; 2718 clk <begin> - 160
	MOVLW	D'146'	;
	CALL	DelayR	; 444+1	;607 clk - 160 =447
	GOTO	$+1

	MOVLW	D'40'	;
	CALL	DelayR	; 126+1 607 clk-480=127

	MOVLW	D'250'	; 
	CALL	DelayR	; 757 clk
	MOVLW	D'243'	;
	CALL	DelayR	; 736 clk
	NOP
; 2718 clk <end>- 160

; 2718 clk <begin> - 160
	MOVLW	D'146'	;
	CALL	DelayR	; 444+1	;607 clk - 160 =447
	GOTO	$+1

	MOVLW	D'40'	;
	CALL	DelayR	; 126+1 607 clk-480=127

	MOVLW	D'250'	; 
	CALL	DelayR	; 757 clk
	MOVLW	D'243'	;
	CALL	DelayR	; 736 clk
	NOP
; 2718 clk <end>- 160

; 327 clk <begin>
	GOTO	$+1
	GOTO	$+1

	INCF	RR0x12,f
	MOVLW	0x03
	ANDWF	RR0x12,w
	MOVWF	Offset

		MOVLW	LOW Table		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH Table
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
Table:
	GOTO	CodeGen00	; 16
	GOTO	CodeGen01
	GOTO	CodeGen02
	GOTO	CodeGen03
Table1:
#if DEBUG
	RETURN
#endif
;--------------------------------------------------------------------
		BTFSS  Flag0,_HalfLine
		goto   Skip32
		NOP
; additional delay 32mks
		movlw  D'50'	; (50*3+6)*0.2=31.2mks
		call   Delay
		GOTO	$+1
		NOP
	goto	Proc1
Skip32:
; additional delay 32mks
		movlw  D'50'	; (50*3+6)*0.2=31.2mks
		call   Delay
		GOTO	$+1
		NOP
; additional delay 32mks
		movlw  D'50'	; (50*3+6)*0.2=31.2mks
		call   Delay
		GOTO	$+1
		NOP

	MOVLW	D'43'
	CALL	DelayR	; 136 clk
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
	GOTO	$+1
#if 1
	NOP
#endif
;
	MOVLW	D'43'	; 
	CALL	DelayR	; 135+1 clk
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
	GOTO	$+1
	GOTO	$+1
;	GOTO	$+1
;	GOTO	$+1
	NOP
	CALL	CodeGen		; 137	OK
	NOP
; 327 clk <end>
; 629 clk <begin>
	GOTO	$+1
	GOTO	$+1

	MOVLW	D'205'	;
	CALL	DelayR	; 622 clk

	GOTO	$+1
	NOP	
; 629 clk <end>


	CALL	Delay8ms
	
		GOTO	Start1
;--------------------------------------------------------------------
Proc1:
	MOVLW	D'43'
	CALL	DelayR	; 136 clk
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
	GOTO	$+1
#if 1
	NOP
#endif
;
	MOVLW	D'43'	; 
	CALL	DelayR	; 135+1 clk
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
	GOTO	$+1
;;	GOTO	$+1
;;	GOTO	$+1
;;	GOTO	$+1
	NOP
	CALL	CodeGen		; 137
	NOP
; 327 clk <end>
; 629 clk <begin>
	GOTO	$+1
	GOTO	$+1

	MOVLW	D'205'	;
	CALL	DelayR	; 622 clk

	GOTO	$+1
	NOP	
; 629 clk <end>


	CALL	Delay8ms
	
		GOTO	Start1

;--------------------------------------------------------------------
IntHandle:
		GOTO	$

;--------------------------------------------------------------------
DelayR:		movwf  RR0x11	; 1
DlyR:		decfsz RR0x11,f	; 1*n
		goto   DlyR	; 2*n
		nop
		nop		; 1
		return		; 2

;--------------------------------------------------------------------
; Delay (3*n+6)*0.4mks (including CALL)
Delay:		movwf  R0x0E	; 1
Dly:		decfsz R0x0E,f	; 1*n
		goto   Dly	; 2*n
Delay2_4mks:	nop
Delay2_0mks:	nop		; 1
Delay1_6mks:	return		; 2

Delay1s:	movlw  0x64	; D'100'
		movwf  R0x11
L0x288:		NOP	;clrwdt
		movlw  0x64	; D'100'	; this is for 10 ms
		movwf  R0x10
; This cycle is 99.6mks
L0x28B:		movlw  0x50	; 1	; (80*3+6)*0.4=98.4mks
		call   Delay
		decfsz R0x10,f	; 1
		goto   L0x28B	; 2

		decfsz R0x11,f
		goto   L0x288
		return
Delay8ms:
		MOVLW	0x01
		movwf  R0x11

		movlw  D'183'	; D'100'	; this is for 10 ms
		movwf  R0x10
		CALL	L0x288

		MOVLW	0x01
		movwf  R0x11

		movlw  D'183'	; D'100'	; this is for 10 ms
		movwf  R0x10
		GOTO	L0x288

;--------------------------------------------------------------------
;
CodeGen:
#if 1
		BSF	PORTA,_Strobe
#else
		BTFSS	Flag0,_HalfLine
		BSF	PORTA,_Strobe
		BTFSC	Flag0,_HalfLine
		BSF	PORTA,_Test1
#endif

		RLF	Code00,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code00,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code00,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code00,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code00,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code00,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code00,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code00,f
		RRF	PORTB,f
		GOTO	$+1
;
		GOTO	$+1
		RLF	Code01,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code01,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code01,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code01,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code01,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code01,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code01,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code01,f
		RRF	PORTB,f
		GOTO	$+1
;
		NOP
		RLF	Code02,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code02,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code02,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code02,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code02,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code02,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code02,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code02,f
		RRF	PORTB,f
		GOTO	$+1
;
		GOTO	$+1
		RLF	Code03,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code03,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code03,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code03,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code03,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code03,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code03,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code03,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
;
		RLF	Code04,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code04,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code04,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code04,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code04,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code04,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code04,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code04,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
;
		RLF	Code05,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code05,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code05,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code05,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code05,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		RLF	Code05,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code05,f
		RRF	PORTB,f
		GOTO	$+1
		GOTO	$+1
		RLF	Code05,f
		RRF	PORTB,f
		GOTO	$+1
		NOP
		CLRF	PORTB
		BCF	PORTA,_Strobe
;	BCF	PORTA,_Test1
;
		RETURN

CodeGen00:
	MOVLW	0xA6
	MOVWF	Code00
	MOVLW	0x00
	MOVWF	Code01
	MOVLW	0x00
	MOVWF	Code02
	MOVLW	0xFF
	MOVWF	Code03
	MOVLW	0xFF
	MOVWF	Code04
	MOVLW	0xC0
	MOVWF	Code05
	GOTO	Table1
CodeGen01:
	MOVLW	0xA7
	MOVWF	Code00
	MOVLW	0x00
	MOVWF	Code01
	MOVLW	0x02
	MOVWF	Code02
	MOVLW	0xFF
	MOVWF	Code03
	MOVLW	0xFD
	MOVWF	Code04
	MOVLW	0xD0
	MOVWF	Code05
	GOTO	Table1
CodeGen02:
	MOVLW	0xA8
	MOVWF	Code00
	MOVLW	0x00
	MOVWF	Code01
	MOVLW	0x00
	MOVWF	Code02
	MOVLW	0xFF
	MOVWF	Code03
	MOVLW	0xFF
	MOVWF	Code04
	MOVLW	0x20
	MOVWF	Code05
	GOTO	Table1
CodeGen03:
	MOVLW	0xA9
	MOVWF	Code00
	MOVLW	0x00
	MOVWF	Code01
	MOVLW	0x00
	MOVWF	Code02
	MOVLW	0xFF
	MOVWF	Code03
	MOVLW	0xFF
	MOVWF	Code04
	MOVLW	0x30
	MOVWF	Code05
	GOTO	Table1

L0x225a:
		bsf    Flag0,_PacketIsOk	;? set OK flag 
		comf   Code03,W
		xorwf  Code01,W
		btfss  STATUS,Z
		bcf    Flag0,_PacketIsOk
		comf   Code04,W
		xorwf  Code02,W
		btfss  STATUS,Z
		bcf    Flag0,_PacketIsOk
		btfss  Flag0,_PacketIsOk	;? check OK flag
		goto   Ret	;Delay21_2mks	; if wrong packet
; if OK flag is set
		swapf  Code00,W
		xorwf  Code00,W
		xorwf  Code05,W
		andlw  0xF0
		btfss  STATUS,Z
		bcf    Flag0,_PacketIsOk
		btfss  Flag0,_PacketIsOk
		goto   L0x272
; if OK
		swapf  R0x12,W
		movwf  R0x14
		rrf    R0x14,f
		rrf    R0x14,f
		xorwf  R0x14,W
		andlw  0x3
		addlw  Code01	; 0x16
		movwf  FSR
		bcf    Flag0,_Negative
		movf   INDF,W
		xorwf  Code05,W
		andlw  0x4
		btfss  STATUS,Z
;	NOP
		bsf    Flag0,_Negative
		movf   Code00,W
		andlw  0x1F
		xorlw  0x11
		movlw  0x02
		btfss  STATUS,Z
		movwf  R0x13
		movf   Code01,W
		xorlw  0x05
		movlw  0x2
		btfss  STATUS,Z
		movwf  R0x13
		decfsz R0x13,f
		goto   Ret		;Delay8_8mks
		movf   R0x12,W
		xorwf  Code02,W
		andlw  0xF0
		btfsc  STATUS,Z
		goto   Ret		;Delay6_0mks

		NOP
		movf   Code02,W
		movwf  R0x12

		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		NOP
Ret:
		return

L0x272:		xorwf  R0x12,W
		xorlw  0x10
		andlw  0xF0
		movlw  (1<<_Negative)
		btfsc  STATUS,Z
;	NOP
		xorwf  Flag0,f
#if 0
		call   Delay2_4mks
		call   Delay2_0mks
		call   Delay2_0mks
		call   Delay2_0mks
Delay8_8mks:	call   Delay2_0mks
Delay6_0mks:	call   Delay2_4mks
		call   Delay2_0mks
#endif
		return			; 2

;--------------------------------------------------------------------
		END

