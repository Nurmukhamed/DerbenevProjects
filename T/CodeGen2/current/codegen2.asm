; Date: 27-Jan-2002 Rev.A
;
;------------------- Project 'Cable TV Code generator' ------------------
; Status: OK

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
#endif
#if DEBUG
;	CALL	CreateCode

#if 1
Neg:
	MOVLW	0xB5
	MOVWF	Code00
	MOVLW	0x8F
	MOVWF	Code01
	MOVLW	0x99
	MOVWF	Code02
	MOVLW	0x70
	MOVWF	Code03
	MOVLW	0x66
	MOVWF	Code04
	MOVLW	0xE8
	MOVWF	Code05
#endif
	CALL	L0x225a
	clrwdt
#endif

		bsf    STATUS,RP0
		movlw  	(1<<NOT_RBPU)|(1<<T0CS)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)		; 0xDF
		movwf  TMR0		; OPTION
		movlw  _Init_A
		movwf  PORTA	; TRISA
		movlw  _Init_B
		movwf  PORTB	; TRISB
		bcf    STATUS,RP0

		CLRF	PORTA
;--------------------------------------------------------------------
Main:
		INCF	RR0x12,f
		MOVLW	0x0F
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
		GOTO	CodeGen04
		GOTO	CodeGen05
		GOTO	CodeGen06
		GOTO	CodeGen07

		GOTO	CodeGen08
		GOTO	CodeGen09
		GOTO	CodeGen10
		GOTO	CodeGen11
		GOTO	CodeGen12
		GOTO	CodeGen13
		GOTO	CodeGen04
		GOTO	CodeGen06
Table1:
#if DEBUG
		RETURN
#endif

#if 1
; positive/negative change
		DECF	Counter,f
		MOVF	Counter,w
		SUBLW	0xFF
		BTFSS	STATUS,Z
		GOTO	Sk01
		MOVLW	0x7F
		MOVWF	Counter
		MOVLW	(1<<_Positive)
		XORWF	IntFlag,f
Sk01:

;;	BTFSS	IntFlag,_Positive
;;	CALL	Neg
		MOVLW	0xFF
		MOVWF	TMR0

; enable TMR0 overflow interrupts
		MOVLW	(1<<GIE)|(1<<T0IE)
		IORWF	INTCON,f
Loop:
		BTFSS	IntFlag,_IntOccured
		GOTO	Loop

		BCF	IntFlag,_IntOccured
Loop1:
		BTFSC	PORTA,_StrobeIn
		GOTO	Loop1
#endif

		GOTO	Main

;--------------------------------------------------------------------
Neg:
	MOVLW	0xB5
	MOVWF	Code00
	MOVLW	0x8F
	MOVWF	Code01
	MOVLW	0x99
	MOVWF	Code02
	MOVLW	0x70
	MOVWF	Code03
	MOVLW	0x66
	MOVWF	Code04
	MOVLW	0xE8
	MOVWF	Code05
	RETURN
;--------------------------------------------------------------------
CreateCode:
		MOVLW	0xA6
		MOVWF	CurrentCode
		SWAPF	CurrentCode,w
		XORWF	CurrentCode,w
		

		RETURN

;--------------------------------------------------------------------
; Disable Interrupts
IntHandle:
		BCF	INTCON,GIE	; Disable all interrupts

; Keep WREG and STATUS register
		MOVWF	KeepW
		MOVF	STATUS,w
		MOVWF	KeepSTATUS

		BTFSS	INTCON,T0IF	;	1 if interrupt on RB0
		GOTO	Int1
; Clear interrupt flag
		BCF	INTCON,T0IF	;	for TMR0

; additional delay 8mks
		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 

		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 
		GOTO	$+1	; 
; 
	NOP


		CALL	CodeGen
Int1:
		BSF	IntFlag,_IntOccured

		MOVF	KeepSTATUS,w
		MOVWF	STATUS
		SWAPF	KeepW,f		; restore WREG
		SWAPF	KeepW,w

		RETFIE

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

CodeGen04:
	MOVLW	0xAA
	MOVWF	Code00
	MOVLW	0x00
	MOVWF	Code01
	MOVLW	0x00
	MOVWF	Code02
	MOVLW	0xFF
	MOVWF	Code03
	MOVLW	0xFF
	MOVWF	Code04
	MOVLW	0x00
	MOVWF	Code05
	GOTO	Table1
CodeGen05:
	MOVLW	0xAB
	MOVWF	Code00
	MOVLW	0x00
	MOVWF	Code01
	MOVLW	0x00
	MOVWF	Code02
	MOVLW	0xFF
	MOVWF	Code03
	MOVLW	0xFF
	MOVWF	Code04
	MOVLW	0x10
	MOVWF	Code05
	GOTO	Table1
CodeGen06:
	MOVLW	0xBF
	MOVWF	Code00
	MOVLW	0x48
	MOVWF	Code01
	MOVLW	0x04
	MOVWF	Code02
	MOVLW	0xB7
	MOVWF	Code03
	MOVLW	0xFB
	MOVWF	Code04
	MOVLW	0x40
	MOVWF	Code05
	GOTO	Table1
CodeGen07:
	MOVLW	0xBC
	MOVWF	Code00
	MOVLW	0x00
	MOVWF	Code01
	MOVLW	0x40
	MOVWF	Code02
	MOVLW	0xFF
	MOVWF	Code03
	MOVLW	0xBF
	MOVWF	Code04
	MOVLW	0x70
	MOVWF	Code05
	GOTO	Table1
CodeGen08:
	MOVLW	0xBD
	MOVWF	Code00
	MOVLW	0xFF
	MOVWF	Code01
	MOVLW	0xFF
	MOVWF	Code02
	MOVLW	0x00
	MOVWF	Code03
	MOVLW	0x00
	MOVWF	Code04
	MOVLW	0x64
	MOVWF	Code05
	GOTO	Table1
CodeGen09:
	MOVLW	0x7F
	MOVWF	Code00
	MOVLW	0x00
	MOVWF	Code01
	MOVLW	0x05
	MOVWF	Code02
	MOVLW	0xFF
	MOVWF	Code03
	MOVLW	0xFA
	MOVWF	Code04
	MOVLW	0x84
	MOVWF	Code05
	GOTO	Table1

CodeGen10:
	MOVLW	0xBE
	MOVWF	Code00
	MOVLW	0xFF
	MOVWF	Code01
	MOVLW	0xFF
	MOVWF	Code02
	MOVLW	0x00
	MOVWF	Code03
	MOVLW	0x00
	MOVWF	Code04
	MOVLW	0x54
	MOVWF	Code05
	GOTO	Table1

CodeGen11:
	MOVLW	0xB5
	MOVWF	Code00
	MOVLW	0x82
	MOVWF	Code01
	MOVLW	0x11
	MOVWF	Code02
	MOVLW	0x7D
	MOVWF	Code03
	MOVLW	0xEE
	MOVWF	Code04
	MOVLW	0xE0
	MOVWF	Code05
	GOTO	Table1
CodeGen12:
	MOVLW	0xB5
	MOVWF	Code00
	MOVLW	0x23
	MOVWF	Code01
	MOVLW	0xE9
	MOVWF	Code02
	MOVLW	0xDC
	MOVWF	Code03
	MOVLW	0x16
	MOVWF	Code04
	MOVLW	0xE0
	MOVWF	Code05
	GOTO	Table1
CodeGen13:
	MOVLW	0xB5
	MOVWF	Code00
	MOVLW	0x0E
	MOVWF	Code01
	MOVLW	0x1F
	MOVWF	Code02
	MOVLW	0xF1
	MOVWF	Code03
	MOVLW	0xE0
	MOVWF	Code04
	MOVLW	0xE4
	MOVWF	Code05
	GOTO	Table1

;--------------------------------------------------------------------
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

