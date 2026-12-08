; Date: 2004-0122
;------- Project 'LED48_07' -------
; 14 channels (used) of 48 total
; Status: not tested

#define CLOCK	D'4000000'
#define	PIC16F819	1
#define DEBUG	0
#define TEST	0

			TITLE	"PROJECT"
			LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _MCLR_OFF & _PWRTE_ON & _WDT_ON & _XT_OSC & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit

;--------------------------------------------------------------------
MainCycle:
			CALL	Init
#if TEST
			CLRF	RAMportB
Loop01:
			CLRWDT
			MOVF	RAMportB,w
			MOVWF	PORTB
			INCF	RAMportB,f
			GOTO	Loop01
			
#endif
			
Begin0:
			CLRWDT
; page 1 of 6
; set initial values
; 01
			MOVLW	0xFE
			MOVWF	WrkR0
			MOVLW	0xFF
			MOVWF	WrkR1
			MOVWF	WrkR2
			MOVWF	WrkR3
			MOVWF	WrkR4
			MOVWF	WrkR5
			CALL	Proc02
; 02
			MOVLW	0xFC
			MOVWF	WrkR0
			CALL	Proc02
; 03
			MOVLW	0xF8
			MOVWF	WrkR0
			CALL	Proc02
; 04
			MOVLW	0xF0
			MOVWF	WrkR0
			CALL	Proc02
; 05
			MOVLW	0xE0
			MOVWF	WrkR0
			CALL	Proc02
; 06
			MOVLW	0xC0
			MOVWF	WrkR0
			CALL	Proc02
; 07
			MOVLW	0x80
			MOVWF	WrkR0
			CALL	Proc02
; 08
			MOVLW	0x00
			MOVWF	WrkR0
			CALL	Proc02
; 09
			MOVLW	0xFE
			MOVWF	WrkR0
			CALL	Proc02
; 10
			MOVLW	0xFC
			MOVWF	WrkR0
			CALL	Proc02
; 11
			MOVLW	0xF8
			MOVWF	WrkR0
			CALL	Proc02
; 12
			MOVLW	0xF0
			MOVWF	WrkR0
			CALL	Proc02
; 13
			MOVLW	0xE0
			MOVWF	WrkR0
			CALL	Proc02
; 14
			MOVLW	0xC0
			MOVWF	WrkR0
			CALL	Proc02
; 15
			CALL	Proc40
; 16
			MOVLW	0x80
			MOVWF	WrkR0
			CALL	Proc01
; 17
			MOVLW	0xC0
			MOVWF	WrkR0
			CALL	Proc01
; 18
			MOVLW	0xE0
			MOVWF	WrkR0
			MOVLW	0x01
			MOVWF	WrkR1
			CALL	Proc01
; 19
			MOVLW	0xF0
			MOVWF	WrkR0
			MOVLW	0x03
			MOVWF	WrkR1
			CALL	Proc01
; 20
			MOVLW	0xF8
			MOVWF	WrkR0
			MOVLW	0x07
			MOVWF	WrkR1
			CALL	Proc01
; 21
			MOVLW	0xFC
			MOVWF	WrkR0
			MOVLW	0x0F
			MOVWF	WrkR1
			CALL	Proc01
; 22
			MOVLW	0xFE
			MOVWF	WrkR0
			MOVLW	0x1F
			MOVWF	WrkR1
			CALL	Proc01
; 23..37
			CALL	Subr01
; 38..43..09(page2)
			CALL	Subr01
; 10..24
			CALL	Subr01
; 25..39
			CALL	Subr01
; 40..43..11(page3)
			CALL	Subr01
; 12
			MOVLW	0x7F
			MOVWF	WrkR0
			MOVLW	0x3F
			MOVWF	WrkR1
			CALL	Proc01
; 13
			MOVLW	0x3F
			MOVWF	WrkR0
			CALL	Proc01
; 14
			MOVLW	0x1F
			MOVWF	WrkR0
			MOVLW	0x3E
			MOVWF	WrkR1
			CALL	Proc01
; 15
			MOVLW	0x0F
			MOVWF	WrkR0
			MOVLW	0x3C
			MOVWF	WrkR1
			CALL	Proc01
; 16
			MOVLW	0x07
			MOVWF	WrkR0
			MOVLW	0x38
			MOVWF	WrkR1
			CALL	Proc01
; 17
			MOVLW	0x03
			MOVWF	WrkR0
			MOVLW	0x30
			MOVWF	WrkR1
			CALL	Proc01
; 18
			MOVLW	0x01
			MOVWF	WrkR0
			MOVLW	0x20
			MOVWF	WrkR1
			CALL	Proc01
; 19
			MOVLW	0x00
			MOVWF	WrkR0
			MOVLW	0x00
			MOVWF	WrkR1
			CALL	Proc01
; 20
			CALL	Proc40
; 21
			MOVLW	0x01
			MOVWF	WrkR0
			MOVLW	0x20
			MOVWF	WrkR1
			CALL	Proc03
; 22
			MOVLW	0x03
			MOVWF	WrkR0
			MOVLW	0x30
			MOVWF	WrkR1
			CALL	Proc03
; 23
			MOVLW	0x07
			MOVWF	WrkR0
			MOVLW	0x38
			MOVWF	WrkR1
			CALL	Proc03
; 24
			MOVLW	0x0F
			MOVWF	WrkR0
			MOVLW	0x3C
			MOVWF	WrkR1
			CALL	Proc03
; 25
			MOVLW	0x1F
			MOVWF	WrkR0
			MOVLW	0x3E
			MOVWF	WrkR1
			CALL	Proc03
; 26
			MOVLW	0x3F
			MOVWF	WrkR0
			MOVLW	0x3F
			MOVWF	WrkR1
			CALL	Proc03
; 27
			MOVLW	0xFF
			MOVWF	WrkR0
			MOVLW	0x3F
			MOVWF	WrkR1
			CALL	Proc30
; 28
			MOVLW	0x1F
			MOVWF	WrkR1
			CALL	Proc01
; 29
			MOVLW	0x2F
			MOVWF	WrkR1
			CALL	Proc01
; 30
			MOVLW	0x37
			MOVWF	WrkR1
			CALL	Proc01
; 31
			MOVLW	0x3B
			MOVWF	WrkR1
			CALL	Proc01
; 32
			MOVLW	0x3D
			MOVWF	WrkR1
			CALL	Proc01
; 33
			MOVLW	0x3E
			MOVWF	WrkR1
			CALL	Proc01
; 34
			MOVLW	0x7F
			MOVWF	WrkR0
			MOVLW	0x3F
			MOVWF	WrkR1
			CALL	Proc01
; 35
			MOVLW	0xBF
			MOVWF	WrkR0
			CALL	Proc01
; 36
			MOVLW	0xDF
			MOVWF	WrkR0
			CALL	Proc01
; 37
			MOVLW	0xEF
			MOVWF	WrkR0
			CALL	Proc01
; 38
			MOVLW	0xF7
			MOVWF	WrkR0
			CALL	Proc01
; 39
			MOVLW	0xFB
			MOVWF	WrkR0
			CALL	Proc01
; 40
			MOVLW	0xFD
			MOVWF	WrkR0
			CALL	Proc01
; 41
			MOVLW	0xFE
			MOVWF	WrkR0
			MOVLW	0x1F
			MOVWF	WrkR1
			CALL	Proc01
; 42
			MOVLW	0x2F
			MOVWF	WrkR1
			CALL	Proc01
; 43
			MOVLW	0x37
			MOVWF	WrkR1
			CALL	Proc01
; page 4 of 6
; 01
			MOVLW	0xFE
			MOVWF	WrkR0
			MOVLW	0x3B
			MOVWF	WrkR1
			CALL	Proc01
; 02
			MOVLW	0x3D
			MOVWF	WrkR1
			CALL	Proc01
; 03
			MOVLW	0x3E
			MOVWF	WrkR1
			CALL	Proc01
; 04
			MOVLW	0x3F
			MOVWF	WrkR1
			CALL	Proc01
; 05
			MOVLW	0xBE
			MOVWF	WrkR0
			CALL	Proc01
; 06
			MOVLW	0xDE
			MOVWF	WrkR0
			CALL	Proc01
; 07
			MOVLW	0xEE
			MOVWF	WrkR0
			CALL	Proc01
; 08
			MOVLW	0xF6
			MOVWF	WrkR0
			CALL	Proc01
; 09
			MOVLW	0xFA
			MOVWF	WrkR0
			CALL	Proc01
; 10
			MOVLW	0xFC
			MOVWF	WrkR0
			MOVLW	0x1F
			MOVWF	WrkR1
			CALL	Proc01
; 11
			MOVLW	0x2F
			MOVWF	WrkR1
			CALL	Proc01
; 12
			MOVLW	0x37
			MOVWF	WrkR1
			CALL	Proc01
; 13
			MOVLW	0x3B
			MOVWF	WrkR1
			CALL	Proc01
; 14
			MOVLW	0x3D
			MOVWF	WrkR1
			CALL	Proc01
; 15
			MOVLW	0x3E
			MOVWF	WrkR1
			CALL	Proc01
; 16
			MOVLW	0x7C
			MOVWF	WrkR0
			MOVLW	0x3F
			MOVWF	WrkR1
			CALL	Proc01
; 17
			MOVLW	0xBC
			MOVWF	WrkR0
			CALL	Proc01
; 18
			MOVLW	0xDC
			MOVWF	WrkR0
			CALL	Proc01
; 19
			MOVLW	0xEC
			MOVWF	WrkR0
			CALL	Proc01
; 20
			MOVLW	0xF4
			MOVWF	WrkR0
			CALL	Proc01
; 21
			MOVLW	0xF8
			MOVWF	WrkR0
			MOVLW	0x1F
			MOVWF	WrkR1
			CALL	Proc01
; 22
			MOVLW	0x2F
			MOVWF	WrkR1
			CALL	Proc01
; 23
			MOVLW	0x37
			MOVWF	WrkR1
			CALL	Proc01
; 24
			MOVLW	0x3B
			MOVWF	WrkR1
			CALL	Proc01
; 25
			MOVLW	0x3D
			MOVWF	WrkR1
			CALL	Proc01
; 26
			MOVLW	0x3E
			MOVWF	WrkR1
			CALL	Proc01
; 27
			MOVLW	0x78
			MOVWF	WrkR0
			MOVLW	0x3F
			MOVWF	WrkR1
			CALL	Proc01
; 28
			MOVLW	0xB8
			MOVWF	WrkR0
			CALL	Proc01
; 29
			MOVLW	0xD8
			MOVWF	WrkR0
			CALL	Proc01
; 30
			MOVLW	0xE8
			MOVWF	WrkR0
			CALL	Proc01
; 31
			MOVLW	0xF0
			MOVWF	WrkR0
			MOVLW	0x1F
			MOVWF	WrkR1
			CALL	Proc01
; 32
			MOVLW	0x2F
			MOVWF	WrkR1
			CALL	Proc01
; 33
			MOVLW	0x37
			MOVWF	WrkR1
			CALL	Proc01
; 34
			MOVLW	0x3B
			MOVWF	WrkR1
			CALL	Proc01
; 35
			MOVLW	0x3D
			MOVWF	WrkR1
			CALL	Proc01
; 36
			MOVLW	0x3E
			MOVWF	WrkR1
			CALL	Proc01
; 37
			MOVLW	0x70
			MOVWF	WrkR0
			MOVLW	0x3F
			MOVWF	WrkR1
			CALL	Proc01
; 38
			MOVLW	0xB0
			MOVWF	WrkR0
			CALL	Proc01
; 39
			MOVLW	0xD0
			MOVWF	WrkR0
			CALL	Proc01
; 40
			MOVLW	0xE0
			MOVWF	WrkR0
			MOVLW	0x1F
			MOVWF	WrkR1
			CALL	Proc01
; 41
			MOVLW	0x2F
			MOVWF	WrkR1
			CALL	Proc01
; 42
			MOVLW	0x37
			MOVWF	WrkR1
			CALL	Proc01
; 43
			MOVLW	0x3B
			MOVWF	WrkR1
			CALL	Proc01
; page 5 of 6
; 01
			MOVLW	0xE0
			MOVWF	WrkR0
			MOVLW	0x3D
			MOVWF	WrkR1
			CALL	Proc01
; 02
			MOVLW	0x3E
			MOVWF	WrkR1
			CALL	Proc01
; 03
			MOVLW	0x60
			MOVWF	WrkR0
			MOVLW	0x3F
			MOVWF	WrkR1
			CALL	Proc01
; 04
			MOVLW	0xA0
			MOVWF	WrkR0
			CALL	Proc01
; 05
			MOVLW	0xC0
			MOVWF	WrkR0
			MOVLW	0x1F
			MOVWF	WrkR1
			CALL	Proc01
; 06
			MOVLW	0x2F
			MOVWF	WrkR1
			CALL	Proc01
; 07
			MOVLW	0x37
			MOVWF	WrkR1
			CALL	Proc01
; 08
			MOVLW	0x3B
			MOVWF	WrkR1
			CALL	Proc01
; 09
			MOVLW	0x3D
			MOVWF	WrkR1
			CALL	Proc01
; 10
			MOVLW	0x3E
			MOVWF	WrkR1
			CALL	Proc01
; 11
			MOVLW	0x40
			MOVWF	WrkR0
			MOVLW	0x3F
			MOVWF	WrkR1
			CALL	Proc01
; 12
			MOVLW	0x80
			MOVWF	WrkR0
			MOVLW	0x1F
			MOVWF	WrkR1
			CALL	Proc01
; 13
			MOVLW	0x2F
			MOVWF	WrkR1
			CALL	Proc01
; 14
			MOVLW	0x37
			MOVWF	WrkR1
			CALL	Proc01
; 15
			MOVLW	0x3B
			MOVWF	WrkR1
			CALL	Proc01
; 16
			MOVLW	0x3D
			MOVWF	WrkR1
			CALL	Proc01
; 17
			MOVLW	0x3E
			MOVWF	WrkR1
			CALL	Proc01
; 18
			MOVLW	0x00
			MOVWF	WrkR0
			MOVLW	0x1F
			MOVWF	WrkR1
			CALL	Proc01
; 19
			MOVLW	0x2F
			MOVWF	WrkR1
			CALL	Proc01
; 20
			MOVLW	0x37
			MOVWF	WrkR1
			CALL	Proc01
; 21
			MOVLW	0x3B
			MOVWF	WrkR1
			CALL	Proc01
; 22
			MOVLW	0x3D
			MOVWF	WrkR1
			CALL	Proc01
; 23
			MOVLW	0x1E
			MOVWF	WrkR1
			CALL	Proc01
; 24
			MOVLW	0x2E
			MOVWF	WrkR1
			CALL	Proc01
; 25
			MOVLW	0x36
			MOVWF	WrkR1
			CALL	Proc01
; 26
			MOVLW	0x3A
			MOVWF	WrkR1
			CALL	Proc01
; 27
			MOVLW	0x1C
			MOVWF	WrkR1
			CALL	Proc01
; 28
			MOVLW	0x2C
			MOVWF	WrkR1
			CALL	Proc01
; 29
			MOVLW	0x34
			MOVWF	WrkR1
			CALL	Proc01
; 30
			MOVLW	0x18
			MOVWF	WrkR1
			CALL	Proc01
; 31
			MOVLW	0x28
			MOVWF	WrkR1
			CALL	Proc01
; 32
			MOVLW	0x10
			MOVWF	WrkR1
			CALL	Proc01
; 33
			MOVLW	0x20
			MOVWF	WrkR1
			CALL	Proc01
; 34
			MOVLW	0x00
			MOVWF	WrkR1
			CALL	Proc01
; page 6 0f 6
; 01
			MOVLW	0x00
			MOVWF	WrkR0
			MOVLW	0x00
			MOVWF	WrkR1
			CALL	Proc50
; 02
			MOVLW	0x01
			MOVWF	WrkR0
			CALL	Proc02
; 03
			MOVLW	0x03
			MOVWF	WrkR0
			CALL	Proc02
; 04
			MOVLW	0x07
			MOVWF	WrkR0
			CALL	Proc02
; 05
			MOVLW	0x0F
			MOVWF	WrkR0
			CALL	Proc02
; 06
			MOVLW	0x1F
			MOVWF	WrkR0
			CALL	Proc02
; 07
			MOVLW	0x3F
			MOVWF	WrkR0
			CALL	Proc02
; 08
			MOVLW	0x7F
			MOVWF	WrkR0
			CALL	Proc02
; 09
			MOVLW	0xFF
			MOVWF	WrkR0
			CALL	Proc02
; 10
			MOVLW	0x01
			MOVWF	WrkR1
			CALL	Proc02
; 11
			MOVLW	0x03
			MOVWF	WrkR1
			CALL	Proc02
; 12
			MOVLW	0x07
			MOVWF	WrkR1
			CALL	Proc02
; 13
			MOVLW	0x0F
			MOVWF	WrkR1
			CALL	Proc02
; 14
			MOVLW	0x1F
			MOVWF	WrkR1
			CALL	Proc02
; 15
			MOVLW	0x3F
			MOVWF	WrkR1
			CALL	Proc50

; loop
			GOTO	Begin0

;--------------------------------------------------------------------
Subr01:
; 23
			MOVLW	0x7F
			MOVWF	WrkR0
			MOVLW	0x3F
			MOVWF	WrkR1
			CALL	Proc01
; 24
			MOVLW	0x3F
			MOVWF	WrkR0
			CALL	Proc01
; 25
			MOVLW	0x1F
			MOVWF	WrkR0
			MOVLW	0x3E
			MOVWF	WrkR1
			CALL	Proc01
; 26
			MOVLW	0x0F
			MOVWF	WrkR0
			MOVLW	0x3C
			MOVWF	WrkR1
			CALL	Proc01
; 27
			MOVLW	0x07
			MOVWF	WrkR0
			MOVLW	0x38
			MOVWF	WrkR1
			CALL	Proc01
; 28
			MOVLW	0x03
			MOVWF	WrkR0
			MOVLW	0x30
			MOVWF	WrkR1
			CALL	Proc01
; 29
			MOVLW	0x01
			MOVWF	WrkR0
			MOVLW	0x20
			MOVWF	WrkR1
			CALL	Proc01
; 30
			MOVLW	0x00
			MOVWF	WrkR0
			MOVLW	0x00
			MOVWF	WrkR1
			CALL	Proc01
; 31
			MOVLW	0x80
			MOVWF	WrkR0
			CALL	Proc01
; 32
			MOVLW	0xC0
			MOVWF	WrkR0
			MOVLW	0x00
			MOVWF	WrkR1
			CALL	Proc01
; 33
			MOVLW	0xE0
			MOVWF	WrkR0
			MOVLW	0x01
			MOVWF	WrkR1
			CALL	Proc01
; 34
			MOVLW	0xF0
			MOVWF	WrkR0
			MOVLW	0x03
			MOVWF	WrkR1
			CALL	Proc01
; 35
			MOVLW	0xF8
			MOVWF	WrkR0
			MOVLW	0x07
			MOVWF	WrkR1
			CALL	Proc01
; 36
			MOVLW	0xFC
			MOVWF	WrkR0
			MOVLW	0x0F
			MOVWF	WrkR1
			CALL	Proc01
; 37
			MOVLW	0xFE
			MOVWF	WrkR0
			MOVLW	0x1F
			MOVWF	WrkR1
			CALL	Proc01
			RETURN

;--------------------------------------------------------------------
Proc01:
		MOVLW	D'1'
		GOTO	Proc
Proc02:
		MOVLW	D'2'
		GOTO	Proc
Proc03:
		MOVLW	D'3'
		GOTO	Proc
Proc05:
		MOVLW	D'5'
		GOTO	Proc
Proc30:
		MOVLW	D'30'
		GOTO	Proc
Proc40:
		MOVLW	D'40'
		GOTO	Proc
Proc50:
		MOVLW	D'60'
		GOTO	Proc

;--------------------------------------------------------------------
; delay W*100 ms
Proc:
		MOVWF	DelayValue
		CALL	UpdateOutput
		CALL	Delay		; *50ms
		CALL	Delay		; *50ms
		RETURN

;--------------------------------------------------------------------
; 50ms
Proc005:
		MOVLW	0x01
		MOVWF	DelayValue
		CALL	UpdateOutput
		CALL	Delay		; *50ms
		RETURN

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
	BTFSS	PORTA,_Inversion
	XORLW	0xFF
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
	BTFSS	PORTA,_Inversion
	XORLW	0xFF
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
	BTFSS	PORTA,_Inversion
	XORLW	0xFF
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
	BTFSS	PORTA,_Inversion
	XORLW	0xFF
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
	BTFSS	PORTA,_Inversion
	XORLW	0xFF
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
	BTFSS	PORTA,_Inversion
	XORLW	0xFF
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
; initialize variables
Init:
		RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
Delay:
#if CLOCK!=D'4000000'
	ERROR	"Unsupported clock value"
#endif
#if !DEBUG
; Delay nn*50ms
			MOVF	DelayValue,w
			MOVWF	DelayVal
DelayS1:
; Delay500ms
			MOVLW	D'100'
			MOVWF	DelayInt
DelayS2:
			MOVLW	D'100'
			MOVWF	Delay1
Delay100ms01:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	Delay1,f
			GOTO	Delay100ms01	; 10cmd for one cycle

			DECFSZ	DelayInt,f
			GOTO	DelayS2

			DECFSZ	DelayVal,f
			GOTO	DelayS1
#else
			CLRWDT
#endif
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
; init ports
;				CLRF	PORTA		;
;				CLRF	PORTB		;
;				CLRF	RAMportA
;				CLRF	RAMportB
; Set Bank 0 (00h-7fh)
				BCF	STATUS,RP1
				BCF	STATUS,RP0
#if PIC16F819
; Set PORTA to digital operations
				BSF	STATUS,RP0
				MOVLW	(1<<ADFM)|(1<<PCFG2)|(1<<PCFG1)
				MOVWF	ADCON1	& 0x7F
				BCF	STATUS,RP0
#endif
; Set Bank 1 (80h -ffh)
				BSF	STATUS,RP0
				MOVLW	_Init_A
				MOVWF	PORTA	; TRISA		; Set data direction for PORTA
				MOVLW	_Init_B
				MOVWF	PORTB	; TRISB		; Set data direction for PORTB
				BCF	STATUS,RP0
				RETURN
;--------------------------------------------------------------------

				END
