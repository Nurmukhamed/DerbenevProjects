#include <p16f84.inc>

; Resonator frequency is 10000KHz, 1 command=0.4mks
		ORG	0x0000
;Begin:
		goto   L0x5
;		addlw  0xff
;		addlw  0xff
;		addlw  0xff
		ORG	0x0004
		goto   L0x89
L0x5:		bsf    STATUS,RP0
		movlw  0xDF
		movwf  TMR0
		movlw  0xE0
		movwf  PORTA
		movlw  0x81
		movwf  PORTB
		bcf    STATUS,RP0
		movlw  0x34
		movwf  PORTB
		bsf    PORTA,4
		call   Delay1s
		call   Delay1s
		clrf   EEADR
		bsf    STATUS,RP0
		bsf    EEDATA,0
		bcf    STATUS,RP0
		movf   EEDATA,W
		movwf  0x12
L0x18:		movlw  0x34
		movwf  PORTB
		bcf    PORTA,0
		movlw  0x2
		movwf  0xD
L0x1D:		clrwdt
		movlw  0x05
		movwf  0xF
L0x20:		btfss  PORTB,0
		goto   L0x20
L0x22:		btfsc  PORTB,0
		goto   L0x22
L0x24:		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		btfsc  PORTB,0
		goto   L0x1D
		nop
		nop
		nop
		nop
		movf   PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		andlw  0x1
		btfsc  STATUS,Z
		goto   L0x1D
		decfsz 0xF,f
		goto   L0x24
		movlw  0x7D
		movwf  0xE
L0x75:		call   Delay2_0mks
		call   Delay2_0mks
		call   Delay2_0mks
		call   Delay2_0mks
		decfsz 0xE,f
		goto   L0x75
		clrwdt
		nop
		nop
		nop
		movlw  0x90
		movwf  0xB
		nop
		nop
		nop
		nop
		nop
		nop
		nop
		nop
L0x89:		movlw  0x74
		movwf  PORTB
		nop
		nop
		nop
		nop
		bcf    0xB,7
		call   L0x1A4
		call   L0x225
		movlw  0x34
		movwf  PORTB
		btfss  0xC,4
		goto   L0x18
		decfsz 0xD,f
		goto   L0xA0
		movlw  0xA2	; (162*3+5)*0.4mks=196.4mks
		call   Delay
		nop
		nop
		bsf    0xC,0
		movlw  PORTA
		movwf  0xD
		goto   L0xAD
L0xA0:		movlw  0xAB		; (171*3+5)*0.4=207.2mks
		call   Delay
		nop
		nop
		btfss  PORTB,0
		goto   L0x18
		movlw  0xCB
		movwf  0xF
L0xA8:		movlw  0x9A		; (154*3+5)*0.4=186.8mks
		call   Delay
		decfsz 0xF,f
		goto   L0xA8
		goto   L0x1D
L0xAD:		call   L0x121
		nop
		nop
		nop
		movlw  0x34
		movwf  PORTB
		call   L0x1A1
		movlw  0x7C
		movwf  PORTB
		bcf    PORTA,2
		btfss  0xC,1
		bsf    PORTA,2
		nop
		nop
		nop
		movlw  0x34
		movwf  PORTB
		bcf    PORTA,4
		btfsc  PORTB,0
		bsf    PORTA,4
		call   Delay2_0mks
		call   Delay1_6mks
		movlw  0x34
		movwf  PORTB
		movlw  0x9	; (9*3+5)*0.4mks=12.8mks
		call   Delay
		nop
		nop
		bsf    PORTA,0
		btfsc  0xC,0
		goto   L0xD0
		movlw  0x18	; (24*3+5)*0.4=30.8mks
		call   Delay
		nop
		nop
L0xD0:		call   L0x159
		movlw  0x1
		xorwf  0xC,f
		goto   L0xAD

L0xD4:		movlw  0x34
		movwf  PORTB
		call   L0x1A1
		movlw  0x78
		movwf  PORTB
		bsf    PORTA,1
		call   Delay1_6mks
		bcf    PORTA,1
		movlw  0x34
		movwf  PORTB
		bcf    PORTA,4
		btfsc  PORTB,0
		bsf    PORTA,4
		call   Delay2_0mks
		call   Delay1_6mks
		movlw  0x74
		movwf  PORTB
		call   L0x1A4
		movlw  0x7C
		movwf  PORTB
		nop
		nop
		movlw  0x78
		movwf  PORTB
		call   Delay2_4mks
		movlw  0x34
		movwf  PORTB
		bcf    PORTA,4
		btfsc  PORTB,0
		bsf    PORTA,4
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
		movlw  0x78
		movwf  PORTB
		call   Delay2_4mks
		movlw  0x34
		movwf  PORTB
		bcf    PORTA,4
		btfsc  PORTB,0
		bsf    PORTA,4
		call   Delay2_0mks
		call   Delay1_6mks
		movlw  0x34
		movwf  PORTB
		decf   0xD,f
		btfsc  STATUS,Z
		goto   L0x18
		movlw  PORTA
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
		nop
		nop
		movlw  0x2E
		movwf  PORTB
		nop
		call   L0x19E
		movlw  0x4E
		movwf  PORTB
		call   Delay2_4mks
		movlw  0x2E
		movwf  PORTB
		bcf    PORTA,4
		btfss  PORTB,0
		bsf    PORTA,4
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
		movlw  0x78
		movwf  PORTB
		call   Delay2_4mks
		movlw  0x34
		movwf  PORTB
		bcf    PORTA,4
		btfsc  PORTB,0
		bsf    PORTA,4
		call   Delay2_0mks
		call   Delay1_6mks
		movlw  0x34
		movwf  PORTB
		movlw  0x21	; (33*3+5)*0.4=41.6mks
		call   Delay
		nop
		nop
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
		nop
		nop
		movlw  PORTA
		movwf  0xF
L0x169:		nop
		nop
		nop
		call   L0x1A1
		movlw  0x13	; (19*3+5)*0.4=24.8mks
		call   Delay
		nop
		nop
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
		nop
		nop
		call   L0x1A1
		movlw  0x7C
		movwf  PORTB
		nop
		nop
		movlw  0x34
		movwf  PORTB
		movlw  0x11	; (17*3+5)*0.4=22.4mks
		call   Delay
		nop
		btfsc  0xC,0
		goto   L0x193
		movlw  0x18	; (24*3+5)*0.4=30.8mks
		call   Delay
		nop
		nop
L0x193:		movlw  0xF
		movwf  0xF
L0x195:		call   L0x145
		call   Delay2_4mks
		call   Delay2_4mks
		nop
		decfsz 0xF,f
		goto   L0x195
		nop
		call   L0xD4
		return

L0x19E:		movlw  0x6E
		movwf  PORTB
		return

L0x1A1:		movlw  0x7C
		movwf  PORTB
		return

L0x1A4:		rrf    PORTB,W
		rlf    0x15,f
		nop
		rrf    PORTB,W
		rlf    0x15,f
		nop
		rrf    PORTB,W
		rlf    0x15,f
		rrf    PORTB,W
		rlf    0x15,f
		nop
		rrf    PORTB,W
		rlf    0x15,f
		nop
		rrf    PORTB,W
		rlf    0x15,f
		nop
		rrf    PORTB,W
		rlf    0x15,f
		nop
		rrf    PORTB,W
		rlf    0x15,f
		rrf    PORTB,W
		rlf    0x16,f
		nop
		rrf    PORTB,W
		rlf    0x16,f
		nop
		rrf    PORTB,W
		rlf    0x16,f
		nop
		rrf    PORTB,W
		rlf    0x16,f
		nop
		rrf    PORTB,W
		rlf    0x16,f
		rrf    PORTB,W
		rlf    0x16,f
		nop
		rrf    PORTB,W
		rlf    0x16,f
		nop
		rrf    PORTB,W
		rlf    0x16,f
		nop
		rrf    PORTB,W
		rlf    0x17,f
		rrf    PORTB,W
		rlf    0x17,f
		nop
		rrf    PORTB,W
		rlf    0x17,f
		nop
		rrf    PORTB,W
		rlf    0x17,f
		nop
		rrf    PORTB,W
		rlf    0x17,f
		nop
		rrf    PORTB,W
		rlf    0x17,f
		rrf    PORTB,W
		rlf    0x17,f
		nop
		rrf    PORTB,W
		rlf    0x17,f
		nop
		rrf    PORTB,W
		rlf    0x18,f
		nop
		rrf    PORTB,W
		rlf    0x18,f
		nop
		rrf    PORTB,W
		rlf    0x18,f
		rrf    PORTB,W
		rlf    0x18,f
		nop
		rrf    PORTB,W
		rlf    0x18,f
		nop
		rrf    PORTB,W
		rlf    0x18,f
		nop
		rrf    PORTB,W
		rlf    0x18,f
		nop
		rrf    PORTB,W
		rlf    0x18,f
		rrf    PORTB,W
		rlf    0x19,f
		nop
		rrf    PORTB,W
		rlf    0x19,f
		nop
		rrf    PORTB,W
		rlf    0x19,f
		nop
		rrf    PORTB,W
		rlf    0x19,f
		nop
		rrf    PORTB,W
		rlf    0x19,f
		rrf    PORTB,W
		rlf    0x19,f
		nop
		rrf    PORTB,W
		rlf    0x19,f
		nop
		rrf    PORTB,W
		rlf    0x19,f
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
		movlw  0xD		; (13*3+5)*0.4=17.6mks
		call   Delay
		nop
		bsf    STATUS,RP0
		bcf    EEDATA,2
		bcf    STATUS,RP0
		bsf    0xC,4
		comf   0x18,W
		xorwf  0x16,W
		btfss  STATUS,Z
		bcf    0xC,4
		comf   0x19,W
		xorwf  0x17,W
		btfss  STATUS,Z
		bcf    0xC,4
		btfss  0xC,4
		goto   L0x26D
		swapf  0x15,W
		xorwf  0x15,W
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
		addlw  0x16
		movwf  FSR
		bcf    0xC,1
		movf   0x0,W
		xorwf  0x1A,W
		andlw  0x4
		btfss  STATUS,Z
		bsf    0xC,1
		movf   0x15,W
		andlw  0x1F
		xorlw  0x11
		movlw  0x2
		btfss  STATUS,Z
		movwf  0x13
		movf   0x16,W
		xorlw  0x05
		movlw  0x2
		btfss  STATUS,Z
		movwf  0x13
		decfsz 0x13,f
		goto   L0x27C
		movf   0x12,W
		xorwf  0x17,W
		andlw  0xF0
		btfsc  STATUS,Z
		goto   L0x27D
		clrf   EEADR
		movf   0x17,W
		movwf  0x12
		movwf  EEDATA
		bsf    STATUS,RP0
		bsf    EEDATA,2
		movlw  0x55
		movwf  EEADR
		movlw  0xAA
		movwf  EEADR
		bsf    EEDATA,1
		bcf    STATUS,RP0
		return

L0x26D:		movlw  0xE	; (14*3+5)*0.4=18.8mks
		call   Delay
		nop
		nop
		return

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
L0x27C:		call   Delay2_0mks
L0x27D:		call   Delay2_4mks
		call   Delay2_0mks
		return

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

