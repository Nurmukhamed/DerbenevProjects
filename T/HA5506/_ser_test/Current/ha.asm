; Habarov original code (disassebled)
; Date: 24-Mar-2001 Rev. A
;------------------- Project '' -------
; F=7.15909MHz
#define PARITY	0
#define SEND_DATA	0
#define SHOW_CODE_INTERVAL	1

#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_ON & _WDT_OFF & _PWRTE_ON & _HS_OSC
		TITLE	"Project 'ATV'"
		LIST P=16F84

		INCLUDE	"PicReg.equ"
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"


		ORG	0000h

		goto   Begin

		ORG	0004h
		btfss  INTCON,INT_Flag
		goto   L0xA5
		bcf    INTCON,INT_Flag
#if SHOW_CODE_INTERVAL
		bcf    PORTA,_CodeInterval
#else
		NOP
#endif
		btfss  0x20,0x1
		goto   L0x8E
		btfss  0xC,0x2
		goto   L0x83
		decfsz Counter,f
		goto   L0x74
#if SHOW_CODE_INTERVAL
		bsf    PORTA,_CodeInterval
#else
		NOP
#endif
		bsf    Port_B,0x1
		bcf    Port_B,0x1
		nop
		rrf    PORTA,W
		rlf    Code00,f
		rrf    PORTA,W
		rlf    Code00,f
		rrf    PORTA,W
		rlf    Code00,f
		rrf    PORTA,W
		rlf    Code00,f
		rrf    PORTA,W
		rlf    Code00,f
		rrf    PORTA,W
		rlf    Code00,f
		rrf    PORTA,W
		rlf    Code00,f
		rrf    PORTA,W
		rlf    Code00,f
		rrf    PORTA,W
		rlf    Code01,f
		rrf    PORTA,W
		rlf    Code01,f
		rrf    PORTA,W
		rlf    Code01,f
		rrf    PORTA,W
		rlf    Code01,f
		rrf    PORTA,W
		rlf    Code01,f
		rrf    PORTA,W
		rlf    Code01,f
		rrf    PORTA,W
		rlf    Code01,f
		rrf    PORTA,W
		rlf    Code01,f
		rrf    PORTA,W
		rlf    Code02,f
		rrf    PORTA,W
		rlf    Code02,f
		rrf    PORTA,W
		rlf    Code02,f
		rrf    PORTA,W
		rlf    Code02,f
		rrf    PORTA,W
		rlf    Code02,f
		rrf    PORTA,W
		rlf    Code02,f
		rrf    PORTA,W
		rlf    Code02,f
		rrf    PORTA,W
		rlf    Code02,f
		rrf    PORTA,W
		rlf    Code03,f
		rrf    PORTA,W
		rlf    Code03,f
		rrf    PORTA,W
		rlf    Code03,f
		rrf    PORTA,W
		rlf    Code03,f
		rrf    PORTA,W
		rlf    Code03,f
		rrf    PORTA,W
		rlf    Code03,f
		rrf    PORTA,W
		rlf    Code03,f
		rrf    PORTA,W
		rlf    Code03,f
		rrf    PORTA,W
		rlf    Code04,f
		rrf    PORTA,W
		rlf    Code04,f
		rrf    PORTA,W
		rlf    Code04,f
		rrf    PORTA,W
		rlf    Code04,f
		rrf    PORTA,W
		rlf    Code04,f
		rrf    PORTA,W
		rlf    Code04,f
		rrf    PORTA,W
		rlf    Code04,f
		rrf    PORTA,W
		rlf    Code04,f
		rrf    PORTA,W
		rlf    Code05,f
		rrf    PORTA,W
		rlf    Code05,f
		rrf    PORTA,W
		rlf    Code05,f
		rrf    PORTA,W
		rlf    Code05,f
		rrf    PORTA,W
		rlf    Code05,f
		rrf    PORTA,W
		rlf    Code05,f
		rrf    PORTA,W
		rlf    Code05,f
		rrf    PORTA,W
		rlf    Code05,f
		bsf    Flag,_DataRead
		retfie

L0x74:		bsf    Port_B,0x5
		movlw  0xB9
		movwf  TMR0
		bcf    0x20,0x1
		decfsz 0xF,f
		goto   L0x80
		bcf    0xC,0x2
		bcf    PORTA,0x2
		movlw  0xFE
		movwf  0x23
		movlw  0xE4
		movwf  0x22
L0x80:		bsf    PORTA,_Inversion
		bcf    Port_B,0x5
		retfie
L0x83:		bsf    Port_B,0x4
		movf   0xD,W
		iorwf  0xE,W
		andlw  0x4
		btfss  STATUS,Z
		bsf    PORTA,_Inversion
		movlw  0xC0	; D'192'
		movwf  TMR0
		bcf    0x20,0x1
		bcf    PORTB,0x4
		retfie
L0x8E:		movf   0x23,W
		btfss  STATUS,Z
		comf   0xD,f
		decf   0xF,f
		decf   Counter,f
		movlw  0xC0
		movwf  TMR0
		btfss  0xC,0x2
		goto   L0xA2
		btfss  Port_B,0x0
		bcf    Port_B,0x6
		btfsc  0x20,0x0
		goto   L0xA2
		btfss  Port_B,0x0
		goto   L0xA2
		bsf    Port_B,0x6
		movlw  D'20'
		movwf  Counter
		movlw  0x17
		movwf  0xF
L0xA2:		movf   Port_B,W
		movwf  0x20
		retfie
L0xA5		bsf    Port_B,0x3
		movlw  0x98
		movwf  TMR0
		bsf    0x20,0x1
		incfsz 0x22,f
		goto   L0xB8
		incfsz 0x23,f
		goto   L0xBB
		nop
		bsf    0xC,0x2
		bsf    PORTA,0x2
L0xB0:		movf   0xC,W
		iorwf  0xD,W
		andlw  0x4
		btfsc  STATUS,Z
		bcf    PORTA,_Inversion
		bcf    INTCON,RTI_Flag
		bcf    Port_B,0x3
		retfie
L0xB8:		nop
		nop
		goto   L0xB0

L0xBB:		goto   L0xB0

L0xBC:		nop
		nop
		nop
		nop
		nop
		nop
		return
Begin:
		movlw  0x88
		bsf    STATUS,RP0
		movwf  TMR0
		bcf    STATUS,RP0
		movlw  0xE1
		bsf    STATUS,RP0
		movwf  PORTA		; TRISA
		bcf    STATUS,RP0
		movlw  0x81
		bsf    STATUS,RP0
		movwf  0x6
		bcf    STATUS,RP0
		bcf    0xC,0x2
		bcf    0xD,0x2
		bcf    0xE,0x2
		bsf    0x20,0x0
		movlw  0xB0
		movwf  0xB
		movlw  0xC0
		movwf  TMR0
L0xD7:		btfss  Flag,_DataRead
		goto   L0xD7

		bsf    Port_B,0x1
		bcf    Port_B,0x1

		btfsc  Code00,0x7
		bsf    Port_B,0x1
		btfss  Code00,0x7
		bcf    Port_B,0x1
		call   L0xBC	; 10 cycles = 5.587mks

		btfsc  Code00,0x6
		bsf    Port_B,0x1
		btfss  Code00,0x6
		bcf    Port_B,0x1
		call   L0xBC	; 

		btfsc  Code00,0x5
		bsf    Port_B,0x1
		btfss  Code00,0x5
		bcf    Port_B,0x1
		call   L0xBC

		btfsc  Code00,0x4
		bsf    Port_B,0x1
		btfss  Code00,0x4
		bcf    Port_B,0x1
		call   L0xBC

		btfsc  Code00,0x3
		bsf    Port_B,0x1
		btfss  Code00,0x3
		bcf    Port_B,0x1
		call   L0xBC

		btfsc  Code00,0x2
		bsf    Port_B,0x1
		btfss  Code00,0x2
		bcf    Port_B,0x1
		call   L0xBC

		btfsc  Code00,0x1
		bsf    Port_B,0x1
		btfss  Code00,0x1
		bcf    Port_B,0x1
		call   L0xBC

		btfsc  Code00,0x0
		bsf    Port_B,0x1
		btfss  Code00,0x0
		bcf    Port_B,0x1
		call   L0xBC

		bcf    Port_B,0x1
		bsf    Port_B,0x1
		bcf    Port_B,0x1

		swapf  Code05,w
		andlw  0x0F
		xorwf  Code00,f
		swapf  Code00,w
		xorwf  Code00,W
		btfss  STATUS,Z
		goto   L0x11D

		bsf    PORTA,0x4
		comf   Code01,W
		xorwf  Code03,W
		btfss  STATUS,Z
		goto   L0x11D
		comf   Code02,W
		xorwf  Code04,W
		btfss  STATUS,Z
		goto   L0x11D
		movf   Code01,W
		xorwf  Code05,W
		andlw  0x4
		iorlw  0x40
		movwf  0xE
		movwf  PORTB
		goto   L0x11F
L0x11D:		bcf    Port_B,0x1
		bcf    PORTA,0x4
L0x11F:		bcf    Flag,_DataRead

#if SEND_DATA
		CALL	T_SendCodes
#endif
		goto   L0xD7

;0121  3FFF          addlw  0xff
;0122  3FFF          addlw  0xff
;0123  3FFF          addlw  0xff

;--------------------------------------------------------------------
T_SendCodes:
			MOVLW	'U'
			CALL	T_SendChar
	RETURN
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
			RETURN

;--------------------------------------------------------------------
InitSerial:
			RETURN
		
;#if CLOCK==9216000
; OK
;#else
;	Error "Different Clock Speed"
;#endif
RS232_Delay:	; 114 commands here (incl. CALL)
;#if !DEBUG
; half period == 120 commands
			MOVLW	.10-.2
			MOVWF	temp
RS232_Delay01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01	;
			NOP		;

;;			GOTO	$+1
;;			GOTO	$+1

;;			GOTO	$+1
;;			GOTO	$+1

	NOP
;#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2:
; 7.160156
; 1 command=0.55865
; Period=186 commands (@9600)
; delay half pariod of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
;#if CLOCK==9216000
; OK
;#else
;	Error "Different Clock Speed"
;#endif
;#if !DEBUG
; period == 240 commands ; 230 here (including CALL)
			MOVLW	.22-.5
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

;;			GOTO	$+1
;;			GOTO	$+1
;#endif
			RETURN

; Controller to PC terminal communications
; _TTX pin on PORTC
;--------------------------------------------------------------------
; send char to serial port
T_SendChar:
; software implemented serial communications

			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

#if PARITY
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

#if PARITY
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
			BTFSS	STATUS,Z	; SS
			GOTO	T_TX_OUT01_
			NOP
;;			BCF	RAMportA,_TTX
;;			MOVF	RAMportA,w
;;			MOVWF	PORTA
	GOTO	$+1
	BCF	PORTA,_TTX
			GOTO	RS232_Delay2
T_TX_OUT01_:		
;;			BSF	RAMportA,_TTX
;;			MOVF	RAMportA,w
;;			MOVWF	PORTA
	GOTO	$+1
	BSF	PORTA,_TTX
			GOTO	RS232_Delay2


		END

