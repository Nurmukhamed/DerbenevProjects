; Date: 04-Feb-2002 Rev. A
;
;------------------- Project 'LED48d' ---------------
; 48-channel LED controller (custom design)

; Status: not tested
;
; F=4 MHz
; 1 command=1 mks or 2 mks

TRUE	equ	1
FALSE	equ	0

#define DEBUG		FALSE	; removes delay
#define TEST		FALSE	; test registers (moving '1')

		TITLE	"Project"

		LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ON & _WDT_ON & _PWRTE_ON & _XT_OSC

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"


		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0002
		NOP			; 0002
		NOP			; 0003
		GOTO	Interrupt	; 0004
;--------------------------------------------------------------------
Interrupt:
		CLRF	INTCON
		RETFIE

;--------------------------------------------------------------------
Start:
 		CALL	PowerOnInit

;--------------------------------------------------------------------
; Main Cycle
Begin:
		CALL	Init

Begin0:
		CLRWDT
#if TEST
; set initial values
		MOVLW	0x01
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		MOVWF	WrkR2
		MOVWF	WrkR3
		MOVWF	WrkR4
		MOVWF	WrkR5
		CALL	Proc1

		MOVLW	.47
		MOVWF	Cycle
Rotate:
		BCF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RLF	WrkR2,f
		RLF	WrkR3,f
		RLF	WrkR4,f
		RLF	WrkR5,f
		CALL	Proc1
		DECFSZ	Cycle,f
		GOTO	Rotate

#else
; page 00
; set initial values
		MOVLW	0xFE
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR1
		MOVLW	0x00
		MOVWF	WrkR2
		MOVWF	WrkR3
		MOVWF	WrkR4
		MOVWF	WrkR5
		CALL	Proc1
; 01
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc1
; 02
		MOVLW	0xF9
		MOVWF	WrkR0
		CALL	Proc1
; 03
		MOVLW	0xF3
		MOVWF	WrkR0
		CALL	Proc1
; 04
		MOVLW	0xE7
		MOVWF	WrkR0
		CALL	Proc1
; 05
		MOVLW	0xCF
		MOVWF	WrkR0
		CALL	Proc1
; 06
		MOVLW	0x9F
		MOVWF	WrkR0
		CALL	Proc1
; 07
		MOVLW	0x3F
		MOVWF	WrkR0
		CALL	Proc1
; 08
		MOVLW	0x7F
		MOVWF	WrkR0
		MOVLW	0xFE
		MOVWF	WrkR2
		CALL	Proc1
; 09
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0xFC
		MOVWF	WrkR1
		CALL	Proc1
; 10
		MOVLW	0xF9
		MOVWF	WrkR1
		CALL	Proc1
; 11
		MOVLW	0xF3
		MOVWF	WrkR1
		CALL	Proc1
; 12
		MOVLW	0xE7
		MOVWF	WrkR1
		CALL	Proc1
; 13
		MOVLW	0xCF
		MOVWF	WrkR1
		CALL	Proc1
; 14
		MOVLW	0x9F
		MOVWF	WrkR1
		CALL	Proc1
; 15
		MOVLW	0x3F
		MOVWF	WrkR1
		CALL	Proc1
; 16
		MOVLW	0xFE
		MOVWF	WrkR0
		CALL	Proc1
; 17
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc1
; 18
		MOVLW	0xF9
		MOVWF	WrkR0
		CALL	Proc1
; 19
		MOVLW	0xF3
		MOVWF	WrkR0
		CALL	Proc1
; 20
		MOVLW	0xE7
		MOVWF	WrkR0
		CALL	Proc1
; 21
		MOVLW	0xCF
		MOVWF	WrkR0
		CALL	Proc1
; 22
		MOVLW	0x9F
		MOVWF	WrkR0
		CALL	Proc1
; 23
		MOVLW	0x3F
		MOVWF	WrkR0
		CALL	Proc1
; 24
		MOVLW	0x7F
		MOVWF	WrkR0
		MOVLW	0x3E
		MOVWF	WrkR1
		CALL	Proc1
; 25
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0x3C
		MOVWF	WrkR1
		CALL	Proc1
; 26
		MOVLW	0x39
		MOVWF	WrkR1
		CALL	Proc1
; 26
		MOVLW	0x39
		MOVWF	WrkR1
		CALL	Proc1
; 27
		MOVLW	0x33
		MOVWF	WrkR1
		CALL	Proc1
; 28
		MOVLW	0x27
		MOVWF	WrkR1
		CALL	Proc1
; 29
		MOVLW	0x0F
		MOVWF	WrkR1
		CALL	Proc1
; 30
		MOVLW	0xFE
		MOVWF	WrkR0
		CALL	Proc1
; 31
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc1
; 32
		MOVLW	0xF9
		MOVWF	WrkR0
		CALL	Proc1
; 33
		MOVLW	0xF3
		MOVWF	WrkR0
		CALL	Proc1
; 34
		MOVLW	0xE7
		MOVWF	WrkR0
		CALL	Proc1
; 35
		MOVLW	0xCF
		MOVWF	WrkR0
		CALL	Proc1
; 36
		MOVLW	0x9F
		MOVWF	WrkR0
		CALL	Proc1
; 37
		MOVLW	0x3F
		MOVWF	WrkR0
		CALL	Proc1
; 38
		MOVLW	0x7F
		MOVWF	WrkR0
		MOVLW	0x0E
		MOVWF	WrkR1
		CALL	Proc1
; 39
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0x0C
		MOVWF	WrkR1
		CALL	Proc1
; 40
		MOVLW	0x09
		MOVWF	WrkR1
		CALL	Proc1
; 41
		MOVLW	0x03
		MOVWF	WrkR1
		CALL	Proc1
; 42
		MOVLW	0x03
		MOVWF	WrkR1
		CALL	Proc1
; page 1a
; 00
		MOVLW	0xFE
		MOVWF	WrkR0
		MOVLW	0x03
		MOVWF	WrkR1
		CALL	Proc1
; 01
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc1
; 02
		MOVLW	0xF9
		MOVWF	WrkR0
		CALL	Proc1
; 03
		MOVLW	0xF3
		MOVWF	WrkR0
		CALL	Proc1
; 04
		MOVLW	0xE7
		MOVWF	WrkR0
		CALL	Proc1
; 05
		MOVLW	0xCF
		MOVWF	WrkR0
		CALL	Proc1
; 06
		MOVLW	0x9F
		MOVWF	WrkR0
		CALL	Proc1
; 07
		MOVLW	0x3F
		MOVWF	WrkR0
		CALL	Proc1
; 08
		MOVLW	0x7F
		MOVWF	WrkR0
		MOVLW	0x02
		MOVWF	WrkR1
		CALL	Proc1
; 09
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		CALL	Proc1
; 10
		MOVLW	0xFE
		MOVWF	WrkR0
		CALL	Proc1
; 11
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc1
; 12
		MOVLW	0xF9
		MOVWF	WrkR0
		CALL	Proc1
; 13
		MOVLW	0xF3
		MOVWF	WrkR0
		CALL	Proc1
; 14
		MOVLW	0xE7
		MOVWF	WrkR0
		CALL	Proc1
; 15
		MOVLW	0xCF
		MOVWF	WrkR0
		CALL	Proc1
; 16
		MOVLW	0x9F
		MOVWF	WrkR0
		CALL	Proc1
; 17
		MOVLW	0x3F
		MOVWF	WrkR0
		CALL	Proc1
; 18
		MOVLW	0x3E
		MOVWF	WrkR0
		CALL	Proc1
; 19
		MOVLW	0x3C
		MOVWF	WrkR0
		CALL	Proc1
; 20
		MOVLW	0x39
		MOVWF	WrkR0
		CALL	Proc1
; 21
		MOVLW	0x33
		MOVWF	WrkR0
		CALL	Proc1
; 22
		MOVLW	0x27
		MOVWF	WrkR0
		CALL	Proc1
; 23
		MOVLW	0x0F
		MOVWF	WrkR0
		CALL	Proc1
; 24
		MOVLW	0x0E
		MOVWF	WrkR0
		CALL	Proc1
; 25
		MOVLW	0x0C
		MOVWF	WrkR0
		CALL	Proc1
; 26
		MOVLW	0x09
		MOVWF	WrkR0
		CALL	Proc1
; 27
		MOVLW	0x03
		MOVWF	WrkR0
		CALL	Proc1
; 28
		MOVLW	0x02
		MOVWF	WrkR0
		CALL	Proc1
; 29
		MOVLW	0x01
		MOVWF	WrkR0
		CALL	Proc1
; 30
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	.80
		CALL	Proc	; *
; 32
		MOVLW	0x01
		MOVWF	WrkR0
		CALL	Proc2
; 34
		MOVLW	0x03
		MOVWF	WrkR0
		CALL	Proc2
; 36
		MOVLW	0x07
		MOVWF	WrkR0
		CALL	Proc2
; 38
		MOVLW	0x0F
		MOVWF	WrkR0
		CALL	Proc2
; 40
		MOVLW	0x1F
		MOVWF	WrkR0
		CALL	Proc2
; 42
		MOVLW	0x3F
		MOVWF	WrkR0
		CALL	Proc1
; page 2a
; 00
		MOVLW	0x3F
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		CALL	Proc1
; 01
		MOVLW	0x7F
		MOVWF	WrkR0
		CALL	Proc2
; 03
		MOVLW	0xFF
		MOVWF	WrkR0
		CALL	Proc2
; 05
		MOVLW	0x01
		MOVWF	WrkR1
		CALL	Proc2
; 07
		MOVLW	0x03
		MOVWF	WrkR1
		CALL	Proc2
; 09
		MOVLW	0x07
		MOVWF	WrkR1
		CALL	Proc2
; 11
		MOVLW	0x0F
		MOVWF	WrkR1
		CALL	Proc2
; 13
		MOVLW	0x1F
		MOVWF	WrkR1
		CALL	Proc2
; 15
		MOVLW	0x3F
		MOVWF	WrkR1
		CALL	Proc2
; 17
		MOVLW	0x7F
		MOVWF	WrkR1
		CALL	Proc2
; 19
		MOVLW	0xFF
		MOVWF	WrkR1
		MOVLW	.50		; *
		CALL	Proc
; 21
		MOVLW	0x7F
		MOVWF	WrkR0
		CALL	Proc1
; 22
		MOVLW	0xFE
		MOVWF	WrkR1
		CALL	Proc1
; 23
		MOVLW	0x3F
		MOVWF	WrkR0
		MOVLW	0xFC
		MOVWF	WrkR1
		CALL	Proc1
; 24
		MOVLW	0x1F
		MOVWF	WrkR0
		MOVLW	0xF8
		MOVWF	WrkR1
		CALL	Proc1
; 25
		MOVLW	0x0F
		MOVWF	WrkR0
		MOVLW	0xF0
		MOVWF	WrkR1
		CALL	Proc1
; 26
		MOVLW	0x07
		MOVWF	WrkR0
		MOVLW	0xE0
		MOVWF	WrkR1
		CALL	Proc1
; 27
		MOVLW	0x03
		MOVWF	WrkR0
		MOVLW	0xC0
		MOVWF	WrkR1
		CALL	Proc1
; 28
		MOVLW	0x01
		MOVWF	WrkR0
		MOVLW	0x80
		MOVWF	WrkR1
		CALL	Proc1
; 29
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		CALL	Proc2
; 31
		MOVLW	0x80
		MOVWF	WrkR0
		MOVLW	0x01
		MOVWF	WrkR1
		CALL	Proc1
; 32
		MOVLW	0xC0
		MOVWF	WrkR0
		MOVLW	0x03
		MOVWF	WrkR1
		CALL	Proc1
; 33
		MOVLW	0xE0
		MOVWF	WrkR0
		MOVLW	0x07
		MOVWF	WrkR1
		CALL	Proc1
; 34
		MOVLW	0xF0
		MOVWF	WrkR0
		MOVLW	0x0F
		MOVWF	WrkR1
		CALL	Proc1
; 35
		MOVLW	0xF8
		MOVWF	WrkR0
		MOVLW	0x1F
		MOVWF	WrkR1
		CALL	Proc1
; 36
		MOVLW	0xFC
		MOVWF	WrkR0
		MOVLW	0x3F
		MOVWF	WrkR1
		CALL	Proc1
; 37
		MOVLW	0xFE
		MOVWF	WrkR0
		MOVLW	0x7F
		MOVWF	WrkR1
		CALL	Proc1
; 38
		MOVLW	0x7F
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR1
		CALL	Proc1
; 39
		MOVLW	0xFE
		MOVWF	WrkR1
		CALL	Proc1
; 40
		MOVLW	0x3F
		MOVWF	WrkR0
		MOVLW	0xFC
		MOVWF	WrkR1
		CALL	Proc1
; 41
		MOVLW	0x1F
		MOVWF	WrkR0
		MOVLW	0xF8
		MOVWF	WrkR1
		CALL	Proc1
; 42
		MOVLW	0x0F
		MOVWF	WrkR0
		MOVLW	0xF0
		MOVWF	WrkR1
		CALL	Proc1
; page 02b
; 00
		MOVLW	0x07
		MOVWF	WrkR0
		MOVLW	0xE0
		MOVWF	WrkR1
		CALL	Proc1
; 01
		MOVLW	0x03
		MOVWF	WrkR0
		MOVLW	0xC0
		MOVWF	WrkR1
		CALL	Proc1
; 02
		MOVLW	0x01
		MOVWF	WrkR0
		MOVLW	0x80
		MOVWF	WrkR1
		CALL	Proc1
; 03
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		CALL	Proc1
; 04
		MOVLW	0x80
		MOVWF	WrkR0
		MOVLW	0x01
		MOVWF	WrkR1
		CALL	Proc1
; 05
		MOVLW	0xC0
		MOVWF	WrkR0
		MOVLW	0x03
		MOVWF	WrkR1
		CALL	Proc1
; 06
		MOVLW	0xE0
		MOVWF	WrkR0
		MOVLW	0x07
		MOVWF	WrkR1
		CALL	Proc1
; 07
		MOVLW	0xF0
		MOVWF	WrkR0
		MOVLW	0x0F
		MOVWF	WrkR1
		CALL	Proc1
; 08
		MOVLW	0xF8
		MOVWF	WrkR0
		MOVLW	0x1F
		MOVWF	WrkR1
		CALL	Proc1
; 09
		MOVLW	0xFC
		MOVWF	WrkR0
		MOVLW	0x3F
		MOVWF	WrkR1
		CALL	Proc1
; 10
		MOVLW	0xFE
		MOVWF	WrkR0
		MOVLW	0x7F
		MOVWF	WrkR1
		CALL	Proc1
; 11
		MOVLW	0x7F
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR1
		CALL	Proc1
; 12
;		MOVLW	0x7F
;		MOVWF	WrkR0
		MOVLW	0xFE
		MOVWF	WrkR1
		CALL	Proc1
; 13
		MOVLW	0x3F
		MOVWF	WrkR0
		MOVLW	0xFC
		MOVWF	WrkR1
		CALL	Proc1
; 14
		MOVLW	0x1F
		MOVWF	WrkR0
		MOVLW	0xF8
		MOVWF	WrkR1
		CALL	Proc1
; 15
		MOVLW	0x0F
		MOVWF	WrkR0
		MOVLW	0xF0
		MOVWF	WrkR1
		CALL	Proc1
; 16
		MOVLW	0x07
		MOVWF	WrkR0
		MOVLW	0xE0
		MOVWF	WrkR1
		CALL	Proc1
; 17
		MOVLW	0x03
		MOVWF	WrkR0
		MOVLW	0xC0
		MOVWF	WrkR1
		CALL	Proc1
; 18
		MOVLW	0x01
		MOVWF	WrkR0
		MOVLW	0x80
		MOVWF	WrkR1
		CALL	Proc1
; 19
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	D'20'	; *
		CALL	Proc
; 22
		MOVLW	0x11
		MOVWF	WrkR0
		MOVLW	0x11
		MOVWF	WrkR1
		MOVLW	D'5'	; *
		CALL	Proc
; 27
		MOVLW	0x33
		MOVWF	WrkR0
		MOVLW	0x33
		MOVWF	WrkR1
		MOVLW	D'5'	; *
		CALL	Proc
; 32
		MOVLW	0x77
		MOVWF	WrkR0
		MOVLW	0x77
		MOVWF	WrkR1
		MOVLW	D'5'
		CALL	Proc
; 37
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	D'6'	; *
		CALL	Proc
; page 03a
; 00
		MOVLW	0xEE
		MOVWF	WrkR0
		MOVLW	0xEE
		MOVWF	WrkR1
		MOVLW	D'5'	; *
		CALL	Proc
; 05
		MOVLW	0xCC
		MOVWF	WrkR0
		MOVLW	0xCC
		MOVWF	WrkR1
		MOVLW	D'5'	; *
		CALL	Proc
; 10
		MOVLW	0x88
		MOVWF	WrkR0
		MOVLW	0x88
		MOVWF	WrkR1
		MOVLW	D'5'	; *
		CALL	Proc
; 15
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	D'4'	; *
		CALL	Proc
; 19
		MOVLW	0x11
		MOVWF	WrkR0
		MOVLW	0x11
		MOVWF	WrkR1
		MOVLW	D'3'	; *
		CALL	Proc
; 22
		MOVLW	0x33
		MOVWF	WrkR0
		MOVLW	0x33
		MOVWF	WrkR1
		MOVLW	D'3'	; *
		CALL	Proc
; 25
		MOVLW	0x77
		MOVWF	WrkR0
		MOVLW	0x77
		MOVWF	WrkR1
		MOVLW	D'3'	; *
		CALL	Proc
; 28
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	D'3'	; *
		CALL	Proc
; 31
		MOVLW	0xEE
		MOVWF	WrkR0
		MOVLW	0xEE
		MOVWF	WrkR1
		CALL	Proc2
; 33
		MOVLW	0xCC
		MOVWF	WrkR0
		MOVLW	0xCC
		MOVWF	WrkR1
		CALL	Proc2
; 35
		MOVLW	0x88
		MOVWF	WrkR0
		MOVLW	0x88
		MOVWF	WrkR1
		CALL	Proc2
; 37
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		CALL	Proc2
; 39
		MOVLW	0x11
		MOVWF	WrkR0
		MOVLW	0x11
		MOVWF	WrkR1
		CALL	Proc1
; 40
		MOVLW	0x33
		MOVWF	WrkR0
		MOVLW	0x33
		MOVWF	WrkR1
		CALL	Proc1
; 41
		MOVLW	0x77
		MOVWF	WrkR0
		MOVLW	0x77
		MOVWF	WrkR1
		CALL	Proc1
; 42
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	D'50'	; *
		CALL	Proc


#endif
		GOTO	Begin0

#if 0
;--------------------------------------------------------------------
RL_R0:
; cyclic shift left reg 0
		BCF	STATUS,C
		RLF	WrkR0,f
		BTFSC	STATUS,C
		BSF	WrkR0,0
		GOTO	Proc2

;--------------------------------------------------------------------
RL_R0a:
; shift left reg 0 (non-zero fill)
		BSF	STATUS,C
		RLF	WrkR0,f
		GOTO	Proc2

;--------------------------------------------------------------------
RL_R0b:
; shift left reg 0 (zero fill)
		BCF	STATUS,C
		RLF	WrkR0,f
		GOTO	Proc2

#endif

;--------------------------------------------------------------------
Proc40:
		MOVLW	.40
		GOTO	Proc
Proc5:
		MOVLW	.5
		GOTO	Proc

Proc1:
		MOVLW	.1
Proc:
		MOVWF	DelayValue
		CALL	UpdateOutput
		CALL	Delay
		RETURN

Proc2:
		MOVLW	.2
		GOTO	Proc
;--------------------------------------------------------------------
UpdateOutput:
#if DEBUG
		RETURN
#endif
; 
		MOVLW	(1<<_EnableSelect)^0xFF
		MOVWF	PORTA		; deselect registers

; set data for reg0
		MOVF	WrkR0,w
;		BTFSC	PORTA,_Inversion
;		XORLW	0xFF
		MOVWF	PORTB
; enable register0
		MOVLW	0x00
		MOVWF	RAMportA
		MOVWF	PORTA
; select register0
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
		
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

; set data for reg1
		MOVF	WrkR1,w
;		BTFSC	PORTA,_Inversion
;		XORLW	0xFF
		MOVWF	PORTB
; enable register1
		MOVLW	0x01
		MOVWF	RAMportA
		MOVWF	PORTA
; select register1
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

; set data for reg2
		MOVF	WrkR2,w
;		BTFSC	PORTA,_Inversion
;		XORLW	0xFF
		MOVWF	PORTB
; enable register2
		MOVLW	0x02
		MOVWF	RAMportA
		MOVWF	PORTA
; select register2
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

; set data for reg3
		MOVF	WrkR3,w
;		BTFSC	PORTA,_Inversion
;		XORLW	0xFF
		MOVWF	PORTB
; enable register3
		MOVLW	0x03
		MOVWF	RAMportA
		MOVWF	PORTA
; select register3
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

; set data for reg4
		MOVF	WrkR4,w
;		BTFSC	PORTA,_Inversion
;		XORLW	0xFF
		MOVWF	PORTB
; enable register4
		MOVLW	0x04
		MOVWF	RAMportA
		MOVWF	PORTA
; select register4
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

; set data for reg5
		MOVF	WrkR5,w
;		BTFSC	PORTA,_Inversion
;		XORLW	0xFF
		MOVWF	PORTB
; enable register5
		MOVLW	0x05
		MOVWF	RAMportA
		MOVWF	PORTA
; select register5
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

		RETURN
		
;--------------------------------------------------------------------
Init:
; Initialize variables
		RETURN

;--------------------------------------------------------------------
PowerOnInit:
; Set Page 0
;		BCF	STATUS,RP0	; this seems to be unnecessary

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	PORTA		; Set data direction for PORTA
		MOVLW	_Init_B
		MOVWF	PORTB		; Set data direction for PORTB
		BCF	STATUS,RP0

; set prescaler to WDT, set 1:128 prescaler rate
; 
		CLRWDT
		CLRF	TMR0
		MOVLW	B'1000000'|(1<<PSA)+(1<<PS0)+(1<<PS1)+(1<<PS2)
		MOVLW	OPTION_REG
		CLRF	PORTA		; 
		CLRF	PORTB		; turn off everything
		RETURN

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
		RETURN

;--------------------------------------------------------------------
		END

