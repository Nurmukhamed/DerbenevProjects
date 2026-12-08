; Date: 12-Jan-2002 Rev.A
;
;------------------- Project 'Cable TV Decoder' ------------------
; Resonator frequency is 10000KHz, 1 command=0.4mks
; Status: seems OK

#define CLOCK 10000
;#define WRONG_PACKET	0
#define RIGHT_PACKET	0
#define NEGATIVE_INVERTED	0

#define PIC16F84	0
#define PIC16F628	0
#define PIC16C622	1
#define DEBUG	0
#define SERIAL 	0

		TITLE	"Project"

#if PIC16F84
		LIST P=16F84
#include <p16f84.inc>  ; processor specific variable definitions
	 __CONFIG   _CP_ON & _WDT_OFF & _PWRTE_ON & _HS_OSC
#endif

#if PIC16C622
		LIST P=16C622A
#include <p16c622a.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ALL & _WDT_OFF & _PWRTE_ON & _HS_OSC & _BODEN_OFF
#endif

#if PIC16F628
			LIST P=16F648a
#include <p16F648a.inc>        ; processor specific variable definitions
	__CONFIG _CP_ON & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF
#endif

#define EEPROM	0			; true (1) in original version
#define SEND_DATA	0

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

		ORG	0x0000
;Begin:
		goto   Start

		ORG	0x0004
		goto	IntHandle

Start:
#if PIC16C622 || PIC16F628
; set comparators mode (turn the comparators off)
		MOVLW	((1<<CM0)|(1<<CM1)|(1<<CM2))
		MOVWF	CMCON
#if DEBUG
	clrwdt
	goto	aaa
;	call	L0x225a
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

		movlw  _SW_NI|_DCC_Charge|_AGC_Charge	; 0x04|(1<<_DCC_S1)|(1<<_ARU_K1)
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
		movwf  R0x12
Start1:
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB

		bcf    PORTA,_CodedSignal

		movlw  0x2
		movwf  R0x0D
L0x1D:		clrwdt
		movlw  0x05
		movwf  R0x0F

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
		decfsz R0x0F,f
		goto   L0x24
aaa:
;--------------------------------------------------------------------
; this 125*(8+3)+2=1377
; this is 125*(8+3*0.4)+2*0.4=1150.8mks delay = 2877 clk
; 64mks*18=1152mks
; 
		movlw  0x7D
		movwf  R0x0E
L0x75:		call   Delay2_0mks
		call   Delay2_0mks
		call   Delay2_0mks
		call   Delay2_0mks
		decfsz R0x0E,f		; 1
		goto   L0x75		; 2
		clrwdt
;--------------------------------------------------------------------

		GOTO	$+1
		nop
		movlw  0x90		; Enable RB0/INT Interrupt
		movwf  INTCON
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
;;		GOTO	$+1

;--------------------------------------------------------------------
IntHandle:
; charging AGC capacitor
		movlw	_DCC_NC|_AGC_Charge; (0x24|(1<<_ARU_K1)|(1<<_Select1)) ;0x74	0111 0100
		movwf  PORTB
		GOTO	$+1
		GOTO	$+1
	GOTO	$+1
;		call   GetCodes
		bcf    INTCON,GIE
		rrf    PORTB,W	; 0
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 1
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 2
		rlf    Code00,f
		rrf    PORTB,W	; 3
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 4
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 5
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 6
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 7
		rlf    Code00,f
		rrf    PORTB,W	; 8
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 9
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 10
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 11
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 12
		rlf    Code01,f
		rrf    PORTB,W	; 13
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 14
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 15
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 16
		rlf    Code02,f
		rrf    PORTB,W	; 17
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 18
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 19
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 20
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 21
		rlf    Code02,f
		rrf    PORTB,W	; 22
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 23
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 24
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 25
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 26
		rlf    Code03,f
		rrf    PORTB,W	; 27
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 28
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 29
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 30
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 31
		rlf    Code03,f
		rrf    PORTB,W	; 32
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 33
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 34
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 35
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 36
		rlf    Code04,f
		rrf    PORTB,W	; 37
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 38
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 39
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 40
		rlf    Code05,f
		nop
		rrf    PORTB,W	; 41
#if RIGHT_PACKET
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
#else
		rlf    Code05,f
		rrf    PORTB,W	; 42
		rlf    Code05,f
		nop
		rrf    PORTB,W	; 43
		rlf    Code05,f
		nop
		rrf    PORTB,W	; 44
		rlf    Code05,f
		nop
		rrf    PORTB,W	; 45
		rlf    Code05,f
#endif

#if SEND_DATA
	CALL	T_SendCodes
#endif
		call   L0x225	; 119 cycles
		movlw  	_DCC_NC|_AGC_Charge	;0x24|(1<<_ARU_K1)
		movwf  PORTB
		btfss	Flag0,_PacketIsOk
		goto   Start1
		decfsz R0x0D,f
		goto   L0xA0
		movlw  0xA2	; (162*3+6)*0.4mks=196.8mks
		call   Delay
		GOTO	$+1
		bsf    Flag0,_HalfLine		;
		movlw  	_MaxBadPackets
		movwf  R0x0D
		goto   L0xAD

L0xA0:		movlw  0xAB		; (171*3+6)*0.4=207.6mks
		call   Delay
		GOTO	$+1
		btfss  PORTB,_InputSignal
		goto   Start1
		movlw  0xCB		; D'203'
		movwf  R0x0F
L0xA8:		movlw  0x9A		; (154*3+6)*0.4=187.2mks
		call   Delay
		decfsz R0x0F,f
		goto   L0xA8
		goto   L0x1D		; Begin2

;--------------------------------------------------------------------
L0xAD:		call   CLK_GEN
		GOTO	$+1
		nop
		movlw  	_DCC_NC|_AGC_Charge	;0x24|(1<<_ARU_K1)
		movwf  PORTB	; 1
		call   L0x1A1	; _DCC_NC|_AGC_Charge|_SW_DC_Corr
		movlw  	_DCC_NC|_AGC_Charge|_SW_DC_Corr	;(0x24|(1<<_ARU_K1)|(1<<_Select0)|(1<<_Select1))		;0x7C 0111 1100
		movwf  PORTB	; 2

	BTFSS  Flag0,_Negative
	bsf    PORTA,_PositiveSignal
	BTFSC  Flag0,_Negative
	bcf    PORTA,_PositiveSignal

		GOTO	$+1

		movlw  	_DCC_NC|_AGC_Charge	;0x24|(1<<_ARU_K1)
		movwf  PORTB	; 3
		bcf    PORTA,_EnableOSC
		btfsc  PORTB,_InputSignal
		bsf    PORTA,_EnableOSC

		call   Delay2_0mks
		call   Delay1_6mks
#if 1
		GOTO	$+1
#else
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB
#endif
		movlw  0x9	; (9*3+6)*0.4mks=13.2mks
		call   Delay
		GOTO	$+1

		bsf    PORTA,_CodedSignal

		btfsc  Flag0,_HalfLine
		goto   L0xD0
		NOP
; additional delay 32mks
		movlw  0x18	; (24*3+6)*0.4=31.2mks
		call   Delay
		NOP
L0xD0:		call   L0x159
		movlw  (1<<_HalfLine)	;
		xorwf  Flag0,f
		goto   L0xAD

;--------------------------------------------------------------------
CLK_GEN:	
#if SERIAL
		movlw  _DCC_NC|_AGC_Correction
		movwf  PORTB
; 436*10=4360
	MOVLW	'U'		; 1
	CALL	T_SendChar	; 435
	MOVF	Code00,w
	CALL	T_SendChar
	MOVF	Code01,w
	CALL	T_SendChar
	MOVF	Code02,w
	CALL	T_SendChar
	MOVF	Code03,w
	CALL	T_SendChar
	MOVF	Code04,w
	CALL	T_SendChar
	MOVF	Code05,w
	CALL	T_SendChar
	MOVF	Flag0,w
	CALL	T_SendChar
	MOVLW	0x00
	CALL	T_SendChar
	MOVLW	0x00
	CALL	T_SendChar
; 
; 40769+2
	MOVLW	D'59'	; 1
	MOVWF	RR0x10	; 1
DDD01:
	MOVLW	D'227'
	CALL	DelayR	; 687 clk +
	DECFSZ	RR0x10,f
	GOTO	DDD01	; 687+4
	NOP
; 
	MOVLW	D'98'
	CALL	DelayR	; 300 clk

	GOTO	$+1
	GOTO	$+1
	GOTO	$+1
	GOTO	$+1
	NOP

; 4 (call +ret)
#else
; 4+45440+3 (incl. RET)
_Counter	EQU	D'285'-1
		movlw  HIGH _Counter
		movwf  R0x11
		movlw  LOW _Counter
		movwf  R0x10
; 160 clocks * 0.4 = 64 mks
CLK_GEN01:
		clrwdt
		GOTO	$+1
		movlw  _DCC_NC|_AGC_Correction|_SW_I		; 0x2E	; ARU
		movwf  PORTB
		nop
		GOTO	$+1
		MOVLW	_DCC_NC|_AGC_Correction|_SW_DC_Corr ;(0x26|(1<<_Select0)|(1<<_Select1))	;0x6E
		movwf  PORTB
		GOTO	$+1

		movlw  _DCC_Correction|_AGC_Correction|_SW_DC_Corr; 0x4E
		movwf  PORTB
		call   Delay2_4mks
		movlw  _DCC_NC|_AGC_Correction|_SW_I		; 0x2E	; ARU
		movwf  PORTB
		bcf    PORTA,_EnableOSC
		btfss  PORTB,_InputSignal
		bsf    PORTA,_EnableOSC
		call   Delay2_4mks
		nop
		movlw  _DCC_NC|_AGC_Correction ;|_SW_NI ; 0x26
		btfss  Flag0,_Negative
		movlw  _DCC_NC|_AGC_Correction|_SW_I		; 0x2E	; ARU
		movwf  PORTB	; 51.6mks (52) active interval
		movlw  0x24	; (36*3+6)*0.4=45.6mks
		call   Delay
; check counter for zero
		DECF	R0x10,f
		COMF	R0x10,w
		BTFSC	STATUS,Z
		DECF	R0x11,f
		MOVF	R0x10,w
		IORWF	R0x11,w
		BTFSS	STATUS,Z
		GOTO	CLK_GEN01
#endif
		return

;--------------------------------------------------------------------
; 144 clocks
L0x145:
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB
		call   L0x1A1	; _DCC_NC|_AGC_Charge|_SW_DC_Corr
		movlw  _DCC_Charge|_AGC_Charge|_SW_DC_Corr ; (0x20|(1<<_ARU_K1)|(1<<_Select0)|(1<<_Select1))  ;0x78
		movwf  PORTB
		call   Delay2_4mks
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB
		bcf    PORTA,_EnableOSC
		btfsc  PORTB,_InputSignal
		bsf    PORTA,_EnableOSC
		call   Delay2_0mks
		call   Delay1_6mks
#if 0
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB
#else
	GOTO	$+1
#endif
		movlw  0x21	; (33*3+6)*0.4=42.0mks
		call   Delay
		GOTO	$+1
		return

;--------------------------------------------------------------------
L0x159:
; 5 импульсов 3.2mks с периодом 32mks
		movlw  0x05
		movwf  R0x0F
L0x15B:		call   Delay2_4mks
		call   L0x1A1		; _DCC_NC|_AGC_Charge|_SW_DC_Corr
		call   Delay1_6mks
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB
		nop
		movlw  0x11	; (17*3+6)*0.4=22.8mks
		call   Delay
		decfsz R0x0F,f
		goto   L0x15B
		GOTO	$+1
		movlw  0x05
		movwf  R0x0F
L0x169:		GOTO	$+1
		nop
		call   L0x1A1		; _DCC_NC|_AGC_Charge|_SW_DC_Corr
		movlw  0x13	; (19*3+6)*0.4=25.2mks
		call   Delay
		GOTO	$+1
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB
		decfsz R0x0F,f
		goto   L0x169
		nop
		movlw  0x4
		movwf  R0x0F
L0x178:		nop
		call   L0x1A1	; _DCC_NC|_AGC_Charge|_SW_DC_Corr
		call   Delay1_6mks
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB
		movlw  0x13	; (19*3+6)*0.4=25.2mks
		call   Delay
		decfsz R0x0F,f
		goto   L0x178
		GOTO	$+1
		call   L0x1A1	; _DCC_NC|_AGC_Charge|_SW_DC_Corr
		movlw  _DCC_NC|_AGC_Charge|_SW_DC_Corr ;(0x24|(1<<_ARU_K1)|(1<<_Select0)|(1<<_Select1)); 0x7C
		movwf  PORTB
		GOTO	$+1
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB	; Checkpoint B1
		movlw  0x11	; (17*3+6)*0.4=22.8mks
		call   Delay
		nop
		btfsc  Flag0,_HalfLine
		goto   L0x193
		NOP
; additional delay 32 mks
		movlw  0x18	; (24*3+6)*0.4=31.2mks
		call   Delay
		NOP
L0x193:
		movlw  0x0F	; 16
		movwf  R0x0F
L0x195:		call   L0x145		; 144 clk
		call   Delay2_4mks
		call   Delay2_4mks
		nop
		decfsz R0x0F,f
		goto   L0x195		; 64 mks this cycle
		nop
;		call   L0xD4
	GOTO	$+1
;L0xD4:
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB
		call   L0x1A1	; _DCC_NC|_AGC_Charge|_SW_DC_Corr
		movlw	_DCC_Charge|_AGC_Charge|_SW_DC_Corr ; 0x20|(1<<_ARU_K1)|(1<<_Select0)|(1<<_Select1))  ;0x78
		movwf  PORTB

		bsf    PORTA,_NotUsed1
		call   Delay1_6mks
		bcf    PORTA,_NotUsed1
;		NOP
		movlw  	_DCC_NC|_AGC_Charge	;0x24|(1<<_ARU_K1)
		movwf  PORTB
		bcf    PORTA,_EnableOSC
		btfsc  PORTB,_InputSignal
		bsf    PORTA,_EnableOSC
;	nop
;	nop
;	nop
		call   Delay2_0mks
		call   Delay1_6mks
		movlw	_DCC_NC|_AGC_Charge|_SW_NI	; (0x24|(1<<_ARU_K1)|(1<<_Select1))	;0x74	0111 0100
		movwf  PORTB
;		call   GetCodes
		GOTO	$+1
		rrf    PORTB,W	; 0
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 1
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 2
		rlf    Code00,f
		rrf    PORTB,W	; 3
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 4
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 5
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 6
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 7
		rlf    Code00,f
		rrf    PORTB,W	; 8
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 9
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 10
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 11
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 12
		rlf    Code01,f
		rrf    PORTB,W	; 13
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 14
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 15
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 16
		rlf    Code02,f
		rrf    PORTB,W	; 17
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 18
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 19
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 20
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 21
		rlf    Code02,f
		rrf    PORTB,W	; 22
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 23
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 24
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 25
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 26
		rlf    Code03,f
		rrf    PORTB,W	; 27
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 28
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 29
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 30
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 31
		rlf    Code03,f
		rrf    PORTB,W	; 32
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 33
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 34
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 35
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 36
		rlf    Code04,f
		rrf    PORTB,W	; 37
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 38
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 39
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 40
		rlf    Code05,f
		nop
		rrf    PORTB,W	; 41

#if RIGHT_PACKET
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
#else
		rlf    Code05,f
		rrf    PORTB,W	; 42
		rlf    Code05,f
		nop
		rrf    PORTB,W	; 43
		rlf    Code05,f
		nop
		rrf    PORTB,W	; 44
		rlf    Code05,f
		nop
		rrf    PORTB,W	; 45
		rlf    Code05,f
#endif

#if SEND_DATA
	CALL	T_SendCodes
#endif
		movlw  	_DCC_NC|_AGC_Charge|_SW_DC_Corr ;(0x24|(1<<_ARU_K1)|(1<<_Select0)|(1<<_Select1))	;0x7C 0111 1100
		movwf  PORTB
		bcf    PORTA,_NotUsed1
		NOP
		movlw  _DCC_Charge|_AGC_Charge|_SW_DC_Corr	; (0x30|(1<<_Select0)|(1<<_Select1))  ;0x78
		movwf  PORTB
		call   Delay2_4mks
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB
		bcf    PORTA,_EnableOSC
		btfsc  PORTB,_InputSignal
		bsf    PORTA,_EnableOSC
;	nop
;	nop
;	nop
		call   Delay2_0mks
		call   Delay1_6mks
		movlw  _DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB
		call   L0x225	; 119 cycles
#if 0
		movlw  1<<_PacketIsOK		; 0x08
		btfss  Flag0,_PacketIsOk
		xorwf  PORTA,f
#else
	GOTO	$+1
	NOP
#endif
		call   Delay2_4mks
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB
		call   L0x1A1	; _DCC_NC|_AGC_Charge|_SW_DC_Corr
		movlw  _DCC_Charge|_AGC_Charge|_SW_DC_Corr	; (0x20|(1<<_ARU_K1)|(1<<_Select0)|(1<<_Select1))  ;0x78
		movwf  PORTB
		call   Delay2_4mks
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB
		bcf    PORTA,_EnableOSC
		btfsc  PORTB,_InputSignal
		bsf    PORTA,_EnableOSC
;	nop
;	nop
;	nop
		call   Delay2_0mks
		call   Delay1_6mks
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB

		decf   R0x0D,f
		btfsc  STATUS,Z
		goto   Start1
		movlw  _MaxBadPackets
		btfsc  Flag0,_PacketIsOk
		movwf  R0x0D
		movlw		_DCC_NC|_AGC_Charge	;0x24|(1<<_ARU_K1)
		btfsc  Flag0,_Negative
; inversion
		movlw  _DCC_NC|_AGC_Charge|_SW_I; 0x2C|(1<<_ARU_K1)
		movwf  PORTB
		movlw  0x1E	; (30*3+6)*0.4=38.4mks
		call   Delay
		movlw  	_DCC_NC|_AGC_Charge	; 0x24|(1<<_ARU_K1)
		movwf  PORTB
		call   Delay2_4mks
		call   Delay2_4mks
		call   Delay2_0mks
		call   L0x145		; 144 clk
		call   Delay2_4mks
		call   Delay2_0mks
		call   Delay2_0mks
		call   L0x145		; 144 clk
	GOTO	$+1
;		return

;		return

L0x19E:		MOVLW	_DCC_NC|_AGC_Correction|_SW_DC_Corr;(0x26|(1<<_Select0)|(1<<_Select1))	;0x6E
		movwf  PORTB
		return

L0x1A1:		movlw  	_DCC_NC|_AGC_Charge|_SW_DC_Corr	; (0x24|(1<<_ARU_K1)|(1<<_Select0)|(1<<_Select1))	;0x7C 0111 1100
		movwf  PORTB
		return

#if 0
GetCodes:
		rrf    PORTB,W	; 0
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 1
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 2
		rlf    Code00,f
		rrf    PORTB,W	; 3
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 4
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 5
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 6
		rlf    Code00,f
		nop
		rrf    PORTB,W	; 7
		rlf    Code00,f
		rrf    PORTB,W	; 8
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 9
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 10
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 11
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 12
		rlf    Code01,f
		rrf    PORTB,W	; 13
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 14
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 15
		rlf    Code01,f
		nop
		rrf    PORTB,W	; 16
		rlf    Code02,f
		rrf    PORTB,W	; 17
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 18
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 19
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 20
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 21
		rlf    Code02,f
		rrf    PORTB,W	; 22
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 23
		rlf    Code02,f
		nop
		rrf    PORTB,W	; 24
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 25
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 26
		rlf    Code03,f
		rrf    PORTB,W	; 27
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 28
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 29
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 30
		rlf    Code03,f
		nop
		rrf    PORTB,W	; 31
		rlf    Code03,f
		rrf    PORTB,W	; 32
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 33
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 34
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 35
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 36
		rlf    Code04,f
		rrf    PORTB,W	; 37
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 38
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 39
		rlf    Code04,f
		nop
		rrf    PORTB,W	; 40
		rlf    Code05,f
		nop
		rrf    PORTB,W	; 41
		rlf    Code05,f
		rrf    PORTB,W	; 42
		rlf    Code05,f
		nop
		rrf    PORTB,W	; 43
		rlf    Code05,f
		nop
		rrf    PORTB,W	; 44
		rlf    Code05,f
		nop
		rrf    PORTB,W	; 45
		rlf    Code05,f

;	nop
;	rrf    PORTB,W	; 46
;	rlf    Code05,f
;	nop
;	rrf    PORTB,W	; 47
;	rlf    Code05,f
		return
#endif
;--------------------------------------------------------------------
; 119 cycles
L0x225:
#if RIGHT_PACKET
	GOTO	$+1
#else
		rlf    Code05,f
		rlf    Code05,f
#endif
		movlw  0x0D		; (13*3+6)*0.4=18.0mks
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
		goto   Delay21_2mks	; if wrong packet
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
#if NEGATIVE_INVERTED
		bsf    Flag0,_Negative
#else
		bcf    Flag0,_Negative
#endif
		movf   INDF,W
		xorwf  Code05,W
		andlw  0x4
		btfss  STATUS,Z
;	NOP
#if NEGATIVE_INVERTED
		bcf    Flag0,_Negative
#else
		bsf    Flag0,_Negative
#endif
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
		goto   Delay8_8mks
		movf   R0x12,W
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
		movwf  R0x12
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

Delay21_2mks:	movlw  0xE	; (14*3+6)*0.4=19.2mks
		call   Delay
		GOTO	$+1
		return		; 2

L0x272:		xorwf  R0x12,W
		xorlw  0x10
		andlw  0xF0
		movlw  (1<<_Negative)
		btfsc  STATUS,Z
;	NOP
		xorwf  Flag0,f
		call   Delay2_4mks
		call   Delay2_0mks
		call   Delay2_0mks
		call   Delay2_0mks
Delay8_8mks:	call   Delay2_0mks
Delay6_0mks:	call   Delay2_4mks
		call   Delay2_0mks
		return			; 2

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
L0x288:		clrwdt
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

;--------------------------------------------------------------------
; Controller to PC terminal communications
; _TTX pin on PORTC
;--------------------------------------------------------------------
; send char to serial port
T_SendChar:
; software implemented serial communications

			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

#if 0	;PARITY
; Calculate parity bit (if needed)
			BCF	Flag,_Parity
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f
			BTFSS	temp,0
			BSF	Flag,_Parity	; set parity bit
#endif
; Send 'Start' bit
			ANDLW	0x00
			CALL	T_TX_Out_

			MOVLW	0x01
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			CALL	T_TX_Out_

#if 0	;PARITY
; send PARITY bit
			MOVLW	(1<<_Parity)	; just test bit
			ANDWF	Flag,w
			CALL	T_TX_Out_
#endif
; Send 'Stop' bit
			MOVLW	0x01
			BCF	STATUS,Z
			CALL	T_TX_Out_
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
T_TX_Out_:
			BTFSS	STATUS,Z
			GOTO	T_TX_OUT01_
			NOP
#if 0
			BCF	RAMportA,_TTX
			MOVF	RAMportA,w
			MOVWF	PORTA
#else
			GOTO	$+1
			BCF	PORTA,_TTX
#endif
			GOTO	RS232_Delay2
T_TX_OUT01_:		
#if 0
			BSF	RAMportA,_TTX
			MOVF	RAMportA,w
			MOVWF	PORTA
#else
			GOTO	$+1
			BSF	PORTA,_TTX
#endif
			GOTO	RS232_Delay2

;--------------------------------------------------------------------
RS232_Delay2:
; delay half pariod of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==9216000
; period == 240 commands ; 230 here (including CALL)
			MOVLW	.22
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
#endif

#if CLOCK==10000
; for 57600bps
; period == 65 commands ; 55 is here (including CALL)
			MOVLW	.2
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
#else
	Error "Different Clock Speed"
#endif
			RETURN

;--------------------------------------------------------------------
Test:
		CLRWDT
		MOVLW	0x12
		CALL	T_SendChar
		MOVLW	0x34
		CALL	T_SendChar
		MOVLW	0x56
		CALL	T_SendChar
		MOVLW	0x78
		CALL	T_SendChar
		MOVLW	0x9A
		CALL	T_SendChar
		MOVLW	0xBC
		CALL	T_SendChar
		MOVLW	0xDE
		CALL	T_SendChar
		MOVLW	0xEF
		CALL	T_SendChar
		MOVLW	0xF1
		CALL	T_SendChar
		MOVLW	0x23
		CALL	T_SendChar
		MOVLW	0x45
		CALL	T_SendChar
		GOTO	Test

;--------------------------------------------------------------------
T_SendCodes:
		rlf    Code05,f
		rlf    Code05,f

#if 0
		bcf    Flag,_Error	;? set OK flag 
		comf   Code03,W
		xorwf  Code01,W
		btfss  STATUS,Z
		bsf    Flag,_Error
		comf   Code04,W
		xorwf  Code02,W
		btfss  STATUS,Z
		bsf    Flag,_Error

		btfsc  Flag,_Error		;? check OK flag
		RETURN
#endif
		MOVF	Code00,w
		CALL	T_SendChar
		MOVF	Code01,w
		CALL	T_SendChar
		MOVF	Code02,w
		CALL	T_SendChar
		MOVF	Code03,w
		CALL	T_SendChar
		MOVF	Code04,w
		CALL	T_SendChar
		MOVF	Code05,w
		CALL	T_SendChar
#if 0
		INCF	LineCounter,f
		MOVLW	0x03
		ANDWF	LineCounter,w
		SUBLW	0x02
		BTFSS	STATUS,Z
		RETURN
		CLRF	LineCounter
; send 19th symbol (to better terminal view)
		MOVLW	0x55
		CALL	T_SendChar
#else
		bcf    Flag,_Error	;? set OK flag 
		comf   Code03,W
		xorwf  Code01,W
		btfss  STATUS,Z
		bsf    Flag,_Error
		comf   Code04,W
		xorwf  Code02,W
		btfss  STATUS,Z
		bsf    Flag,_Error
; if OK
		MOVLW	'+'
		btfsc  Flag,_Error		;? check OK flag
		MOVLW	'-'
; if OK flag is set
		CALL	T_SendChar
		MOVLW	0x00
		CALL	T_SendChar
		MOVLW	0x00
		CALL	T_SendChar
		MOVLW	0x00
		CALL	T_SendChar
		MOVLW	0x00
		CALL	T_SendChar
		MOVLW	0x00
		CALL	T_SendChar
		MOVLW	0x00
		CALL	T_SendChar
		MOVLW	0x00
		CALL	T_SendChar
		MOVLW	0x00
		CALL	T_SendChar
		MOVLW	0x00
		CALL	T_SendChar
		MOVLW	0x00
		CALL	T_SendChar
		MOVLW	0x00
		CALL	T_SendChar
		MOVLW	0x00
		CALL	T_SendChar
#endif
		RETURN

		END

