; Date: 2003-0825
;------- Project 'LED48_04' -------
; Status: 

#define CLOCK	D'4000000'
#define	PIC16F819	1
#define DEBUG	0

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
Begin0:
			CLRWDT
; set initial values
; page 1 of 5
; 01
		MOVLW	0xFE
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR1
		MOVWF	WrkR2
		MOVWF	WrkR3
		MOVWF	WrkR4
		MOVWF	WrkR5
		CALL	Proc01
; 02
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc01
; 03
		MOVLW	0xF8
		MOVWF	WrkR0
		CALL	Proc01
; 04
		MOVLW	0xF0
		MOVWF	WrkR0
		CALL	Proc01
; 05
		MOVLW	0xE0
		MOVWF	WrkR0
		CALL	Proc01
; 06
		MOVLW	0xC0
		MOVWF	WrkR0
		CALL	Proc01
; 07
		MOVLW	0x80
		MOVWF	WrkR0
		CALL	Proc01
; 08
		MOVLW	0x00
		MOVWF	WrkR0
		CALL	Proc01
; 09
		MOVLW	0xFE
		MOVWF	WrkR1
		CALL	Proc01
; 10
		MOVLW	0xF8
		MOVWF	WrkR1
		CALL	Proc01
; 11
		MOVLW	0x80
		MOVWF	WrkR1
		CALL	Proc30
; 12
		MOVLW	0x00
		MOVWF	WrkR1
		CALL	Proc01
; 13
		MOVLW	0xFE
		MOVWF	WrkR2
		CALL	Proc01
; 14
		MOVLW	0xFC
		MOVWF	WrkR2
		CALL	Proc01
; 15
		MOVLW	0xF8
		MOVWF	WrkR2
		CALL	Proc01
; 16
		MOVLW	0xF0
		MOVWF	WrkR2
		CALL	Proc01
; 17
		MOVLW	0xE0
		MOVWF	WrkR2
		CALL	Proc01
; 18
		MOVLW	0xC0
		MOVWF	WrkR2
		CALL	Proc01
; 19
		MOVLW	0x80
		MOVWF	WrkR2
		CALL	Proc01
; 20
		MOVLW	0x00
		MOVWF	WrkR2
		CALL	Proc01
; 21
		MOVLW	0xFE
		MOVWF	WrkR3
		CALL	Proc01
; 22
		MOVLW	0xFC
		MOVWF	WrkR3
		CALL	Proc01
; 23
		MOVLW	0xF8
		MOVWF	WrkR3
		CALL	Proc01
; 24
		MOVLW	0xF0
		MOVWF	WrkR3
		CALL	Proc01
; 25
		MOVLW	0xE0
		MOVWF	WrkR3
		CALL	Proc01
; 26
		MOVLW	0xC0
		MOVWF	WrkR3
		CALL	Proc01
; 27
		MOVLW	0x80
		MOVWF	WrkR3
		CALL	Proc01
; 28
		MOVLW	0x00
		MOVWF	WrkR3
		CALL	Proc01
; 29
		MOVLW	0xFE
		MOVWF	WrkR4
		CALL	Proc01
; 30
		MOVLW	0xFC
		MOVWF	WrkR4
		CALL	Proc01
; 31
		MOVLW	0xF8
		MOVWF	WrkR4
		CALL	Proc01
; 32
		MOVLW	0xF0
		MOVWF	WrkR4
		CALL	Proc01
; 33
		MOVLW	0xE0
		MOVWF	WrkR4
		CALL	Proc01
; 34
		MOVLW	0xC0
		MOVWF	WrkR4
		CALL	Proc01
; 35
		MOVLW	0x80
		MOVWF	WrkR4
		CALL	Proc01
; 36
		MOVLW	0x00
		MOVWF	WrkR4
		CALL	Proc01
; 37
		MOVLW	0xFE
		MOVWF	WrkR5
		CALL	Proc01
; 38
		MOVLW	0xFC
		MOVWF	WrkR5
		CALL	Proc01
; 39
		MOVLW	0xF8
		MOVWF	WrkR5
		CALL	Proc01
; 40
		MOVLW	0xF0
		MOVWF	WrkR5
		CALL	Proc50
; 41
		MOVLW	0xF8
		MOVWF	WrkR5
		CALL	Proc01
; 42
		MOVLW	0xFC
		MOVWF	WrkR5
		CALL	Proc01
; 43
		MOVLW	0xFE
		MOVWF	WrkR5
		CALL	Proc01
; page 2 of 5
; 01
		MOVLW	0xFF
		MOVWF	WrkR5
		CALL	Proc01
; 02
		MOVLW	0x80
		MOVWF	WrkR4
		CALL	Proc01
; 03
		MOVLW	0xC0
		MOVWF	WrkR4
		CALL	Proc01
; 04
		MOVLW	0xE0
		MOVWF	WrkR4
		CALL	Proc01
; 05
		MOVLW	0xF0
		MOVWF	WrkR4
		CALL	Proc01
; 06
		MOVLW	0xF8
		MOVWF	WrkR4
		CALL	Proc01
; 07
		MOVLW	0xFC
		MOVWF	WrkR4
		CALL	Proc01
; 08
		MOVLW	0xFE
		MOVWF	WrkR4
		CALL	Proc01
; 09
		MOVLW	0xFF
		MOVWF	WrkR4
		CALL	Proc01
; 10
		MOVLW	0x80
		MOVWF	WrkR3
		CALL	Proc01
; 11
		MOVLW	0xC0
		MOVWF	WrkR3
		CALL	Proc01
; 12
		MOVLW	0xE0
		MOVWF	WrkR3
		CALL	Proc01
; 13
		MOVLW	0xF0
		MOVWF	WrkR3
		CALL	Proc01
; 14
		MOVLW	0xF8
		MOVWF	WrkR3
		CALL	Proc01
; 15
		MOVLW	0xFC
		MOVWF	WrkR3
		CALL	Proc01
; 16
		MOVLW	0xFE
		MOVWF	WrkR3
		CALL	Proc01
; 17
		MOVLW	0xFF
		MOVWF	WrkR3
		CALL	Proc01
; 18
		MOVLW	0x80
		MOVWF	WrkR2
		CALL	Proc01
; 19
		MOVLW	0xC0
		MOVWF	WrkR2
		CALL	Proc01
; 20
		MOVLW	0xE0
		MOVWF	WrkR2
		CALL	Proc01
; 21
		MOVLW	0xF0
		MOVWF	WrkR2
		CALL	Proc01
; 22
		MOVLW	0xF8
		MOVWF	WrkR2
		CALL	Proc01
; 23
		MOVLW	0xFC
		MOVWF	WrkR2
		CALL	Proc01
; 24
		MOVLW	0xFE
		MOVWF	WrkR2
		CALL	Proc01
; 25
		MOVLW	0xFF
		MOVWF	WrkR2
		CALL	Proc01
; 26
		MOVLW	0x80
		MOVWF	WrkR1
		CALL	Proc01
; 27
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR1
		CALL	Proc20
; 28
		MOVLW	0xFE
		MOVWF	WrkR0
		CALL	Proc01
; 29
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc01
; 30
		MOVLW	0xF8
		MOVWF	WrkR0
		CALL	Proc01
; 31
		MOVLW	0xF0
		MOVWF	WrkR0
		CALL	Proc01
; 32
		MOVLW	0xE0
		MOVWF	WrkR0
		CALL	Proc01
; 33
		MOVLW	0xC0
		MOVWF	WrkR0
		CALL	Proc01
; 34
		MOVLW	0x80
		MOVWF	WrkR0
		CALL	Proc01
; 35
		MOVLW	0x00
		MOVWF	WrkR0
		CALL	Proc01
; 36
		MOVLW	0xFE
		MOVWF	WrkR1
		CALL	Proc01
; 37
		MOVLW	0xFC
		MOVWF	WrkR1
		CALL	Proc02
; 38
		MOVLW	0xF8
		MOVWF	WrkR1
		CALL	Proc02
; 39
		MOVLW	0xF0
		MOVWF	WrkR1
		CALL	Proc02
; 40
		MOVLW	0xE0
		MOVWF	WrkR1
		CALL	Proc02
; 41
		MOVLW	0xC0
		MOVWF	WrkR1
		CALL	Proc02
; 42
		MOVLW	0x80
		MOVWF	WrkR1
		CALL	Proc02
; 43
		CALL	Proc30
; page 3 of 5
; 01
		MOVLW	0x00
		MOVWF	WrkR1
		CALL	Proc01
; 02
		MOVLW	0xFE
		MOVWF	WrkR2
		CALL	Proc01
; 03
		MOVLW	0xFC
		MOVWF	WrkR2
		CALL	Proc01
; 04
		MOVLW	0xF8
		MOVWF	WrkR2
		CALL	Proc01
; 05
		MOVLW	0xF0
		MOVWF	WrkR2
		CALL	Proc01
; 06
		MOVLW	0xE0
		MOVWF	WrkR2
		CALL	Proc01
; 07
		MOVLW	0xC0
		MOVWF	WrkR2
		CALL	Proc01
; 08
		MOVLW	0x80
		MOVWF	WrkR2
		CALL	Proc01
; 09
		MOVLW	0x00
		MOVWF	WrkR2
		CALL	Proc01
; 10
		MOVLW	0xFE
		MOVWF	WrkR3
		CALL	Proc01
; 11
		MOVLW	0xFC
		MOVWF	WrkR3
		CALL	Proc01
; 12
		MOVLW	0xF8
		MOVWF	WrkR3
		CALL	Proc01
; 13
		MOVLW	0xF0
		MOVWF	WrkR3
		CALL	Proc01
; 14
		MOVLW	0xE0
		MOVWF	WrkR3
		CALL	Proc01
; 15
		MOVLW	0xC0
		MOVWF	WrkR3
		CALL	Proc01
; 16
		MOVLW	0x80
		MOVWF	WrkR3
		CALL	Proc01
; 17
		MOVLW	0x00
		MOVWF	WrkR3
		CALL	Proc01
; 18
		MOVLW	0xFE
		MOVWF	WrkR4
		CALL	Proc01
; 19
		MOVLW	0xFC
		MOVWF	WrkR4
		CALL	Proc01
; 20
		MOVLW	0xF8
		MOVWF	WrkR4
		CALL	Proc01
; 21
		MOVLW	0xF0
		MOVWF	WrkR4
		CALL	Proc01
; 22
		MOVLW	0xE0
		MOVWF	WrkR4
		CALL	Proc01
; 23
		MOVLW	0xC0
		MOVWF	WrkR4
		CALL	Proc01
; 24
		MOVLW	0x80
		MOVWF	WrkR4
		CALL	Proc01
; 25
		MOVLW	0x00
		MOVWF	WrkR4
		CALL	Proc01
; 26
		MOVLW	0xFE
		MOVWF	WrkR5
		CALL	Proc01
; 27
		MOVLW	0xFC
		MOVWF	WrkR5
		CALL	Proc01
; 28
		MOVLW	0xF8
		MOVWF	WrkR5
		CALL	Proc01
; 29
		MOVLW	0xF0
		MOVWF	WrkR5
		CALL	Proc50
; 30
		MOVLW	0xF8
		MOVWF	WrkR5
		CALL	Proc01
; 31
		MOVLW	0xFC
		MOVWF	WrkR5
		CALL	Proc01
; 32
		MOVLW	0xFE
		MOVWF	WrkR5
		CALL	Proc01
; 33
		MOVLW	0xFF
		MOVWF	WrkR5
		CALL	Proc01
; 34
		MOVLW	0x80
		MOVWF	WrkR4
		CALL	Proc01
; 35
		MOVLW	0xC0
		MOVWF	WrkR4
		CALL	Proc01
; 36
		MOVLW	0xE0
		MOVWF	WrkR4
		CALL	Proc01
; 37
		MOVLW	0xF0
		MOVWF	WrkR4
		CALL	Proc01
; 38
		MOVLW	0xF8
		MOVWF	WrkR4
		CALL	Proc01
; 39
		MOVLW	0xFC
		MOVWF	WrkR4
		CALL	Proc01
; 40
		MOVLW	0xFE
		MOVWF	WrkR4
		CALL	Proc01
; 41
		MOVLW	0xFF
		MOVWF	WrkR4
		CALL	Proc01
; 42
		MOVLW	0x80
		MOVWF	WrkR3
		CALL	Proc01
; 43
		MOVLW	0xC0
		MOVWF	WrkR3
		CALL	Proc01
; page 4 of 5
; 01
		MOVLW	0xE0
		MOVWF	WrkR3
		CALL	Proc01
; 02
		MOVLW	0xF0
		MOVWF	WrkR3
		CALL	Proc01
; 03
		MOVLW	0xF8
		MOVWF	WrkR3
		CALL	Proc01
; 04
		MOVLW	0xFC
		MOVWF	WrkR3
		CALL	Proc01
; 05
		MOVLW	0xFE
		MOVWF	WrkR3
		CALL	Proc01
; 06
		MOVLW	0xFF
		MOVWF	WrkR3
		CALL	Proc01
; 07
		MOVLW	0x80
		MOVWF	WrkR2
		CALL	Proc01
; 08
		MOVLW	0xC0
		MOVWF	WrkR2
		CALL	Proc01
; 09
		MOVLW	0xE0
		MOVWF	WrkR2
		CALL	Proc01
; 10
		MOVLW	0xF0
		MOVWF	WrkR2
		CALL	Proc01
; 11
		MOVLW	0xF8
		MOVWF	WrkR2
		CALL	Proc01
; 12
		MOVLW	0xFC
		MOVWF	WrkR2
		CALL	Proc01
; 13
		MOVLW	0xFE
		MOVWF	WrkR2
		CALL	Proc01
; 14
		MOVLW	0xFF
		MOVWF	WrkR2
		CALL	Proc01
; 15
		MOVLW	0x80
		MOVWF	WrkR1
		CALL	Proc01
; 16
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVWF	WrkR1
		CALL	Proc20
; 17
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	0x80
		MOVWF	WrkR1
		CALL	Proc02
; 18
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVWF	WrkR1
		CALL	Proc02
; 19
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	0x80
		MOVWF	WrkR1
		CALL	Proc02
; 20
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVWF	WrkR1
		CALL	Proc02
; 21
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	0x80
		MOVWF	WrkR1
		CALL	Proc02
; 22
		CALL	Proc30
; 23
		MOVLW	0x00
		MOVWF	WrkR1
		CALL	Proc01
; 24
		MOVLW	0xFE
		MOVWF	WrkR2
		CALL	Proc01
; 25
		MOVLW	0xFC
		MOVWF	WrkR2
		CALL	Proc01
; 26
		MOVLW	0xF8
		MOVWF	WrkR2
		CALL	Proc01
; 27
		MOVLW	0xF0
		MOVWF	WrkR2
		CALL	Proc01
; 28
		MOVLW	0xE0
		MOVWF	WrkR2
		CALL	Proc01
; 29
		MOVLW	0xC0
		MOVWF	WrkR2
		CALL	Proc01
; 30
		MOVLW	0x80
		MOVWF	WrkR2
		CALL	Proc01
; 31
		MOVLW	0x00
		MOVWF	WrkR2
		CALL	Proc01
; 32
		MOVLW	0xFE
		MOVWF	WrkR3
		CALL	Proc01
; 33
		MOVLW	0xFC
		MOVWF	WrkR3
		CALL	Proc01
; 34
		MOVLW	0xF8
		MOVWF	WrkR3
		CALL	Proc01
; 35
		MOVLW	0xF0
		MOVWF	WrkR3
		CALL	Proc01
; 36
		MOVLW	0xE0
		MOVWF	WrkR3
		CALL	Proc01
; 37
		MOVLW	0xC0
		MOVWF	WrkR3
		CALL	Proc01
; 38
		MOVLW	0x80
		MOVWF	WrkR3
		CALL	Proc01
; 39
		MOVLW	0x00
		MOVWF	WrkR3
		CALL	Proc01
; 40
		MOVLW	0xFE
		MOVWF	WrkR4
		CALL	Proc01
; 41
		MOVLW	0xFC
		MOVWF	WrkR4
		CALL	Proc01
; 42
		MOVLW	0xF8
		MOVWF	WrkR4
		CALL	Proc01
; 43
		MOVLW	0xF0
		MOVWF	WrkR4
		CALL	Proc01
; page 5 of 5
; 01
		MOVLW	0xE0
		MOVWF	WrkR4
		CALL	Proc01
; 02
		MOVLW	0xC0
		MOVWF	WrkR4
		CALL	Proc01
; 03
		MOVLW	0x80
		MOVWF	WrkR4
		CALL	Proc01
; 04
		MOVLW	0x00
		MOVWF	WrkR4
		CALL	Proc01
; 05
		MOVLW	0xFE
		MOVWF	WrkR5
		CALL	Proc01
; 06
		MOVLW	0xFC
		MOVWF	WrkR5
		CALL	Proc01
; 07
		MOVLW	0xF8
		MOVWF	WrkR5
		CALL	Proc01
; 08
		MOVLW	0xF0
		MOVWF	WrkR5
		CALL	Proc50
; 09
		MOVLW	0xF8
		MOVWF	WrkR5
		CALL	Proc01
; 10
		MOVLW	0xFC
		MOVWF	WrkR5
		CALL	Proc01
; 11
		MOVLW	0xFE
		MOVWF	WrkR5
		CALL	Proc01
; 12
		MOVLW	0xFF
		MOVWF	WrkR5
		CALL	Proc01
; 13
		MOVLW	0x80
		MOVWF	WrkR4
		CALL	Proc01
; 14
		MOVLW	0xC0
		MOVWF	WrkR4
		CALL	Proc01
; 15
		MOVLW	0xE0
		MOVWF	WrkR4
		CALL	Proc01
; 16
		MOVLW	0xF0
		MOVWF	WrkR4
		CALL	Proc01
; 17
		MOVLW	0xF8
		MOVWF	WrkR4
		CALL	Proc01
; 18
		MOVLW	0xFC
		MOVWF	WrkR4
		CALL	Proc01
; 19
		MOVLW	0xFE
		MOVWF	WrkR4
		CALL	Proc01
; 20
		MOVLW	0xFF
		MOVWF	WrkR4
		CALL	Proc01
; 21
		MOVLW	0x80
		MOVWF	WrkR3
		CALL	Proc01
; 22
		MOVLW	0xC0
		MOVWF	WrkR3
		CALL	Proc01
; 23
		MOVLW	0xE0
		MOVWF	WrkR3
		CALL	Proc01
; 24
		MOVLW	0xF0
		MOVWF	WrkR3
		CALL	Proc01
; 25
		MOVLW	0xF8
		MOVWF	WrkR3
		CALL	Proc01
; 26
		MOVLW	0xFC
		MOVWF	WrkR3
		CALL	Proc01
; 27
		MOVLW	0xFE
		MOVWF	WrkR3
		CALL	Proc01
; 28
		MOVLW	0xFF
		MOVWF	WrkR3
		CALL	Proc01
; 29
		MOVLW	0x80
		MOVWF	WrkR2
		CALL	Proc01
; 30
		MOVLW	0xC0
		MOVWF	WrkR2
		CALL	Proc01
; 31
		MOVLW	0xE0
		MOVWF	WrkR2
		CALL	Proc01
; 32
		MOVLW	0xF0
		MOVWF	WrkR2
		CALL	Proc01
; 33
		MOVLW	0xF8
		MOVWF	WrkR2
		CALL	Proc01
; 34
		MOVLW	0xFC
		MOVWF	WrkR2
		CALL	Proc01
; 35
		MOVLW	0xFE
		MOVWF	WrkR2
		CALL	Proc01
; 36
		MOVLW	0xFF
		MOVWF	WrkR2
		CALL	Proc01
; 37
		MOVLW	0x80
		MOVWF	WrkR1
		CALL	Proc01
; 38
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVWF	WrkR1
		CALL	Proc20

			GOTO	Begin0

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
Proc04:
		MOVLW	D'4'
		GOTO	Proc
Proc05:
		MOVLW	D'5'
		GOTO	Proc
Proc10:
		MOVLW	D'10'
		GOTO	Proc
Proc20:
		MOVLW	D'20'
		GOTO	Proc
Proc30:
		MOVLW	D'30'
		GOTO	Proc
Proc50:
		MOVLW	D'50'
		GOTO	Proc

;--------------------------------------------------------------------
; delay W*100 ms
Proc:
		MOVWF	DelayValue
		CALL	UpdateOutput
		CALL	Delay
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
	BTFSC	PORTA,_Inversion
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
	BTFSC	PORTA,_Inversion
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
	BTFSC	PORTA,_Inversion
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
	BTFSC	PORTA,_Inversion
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
	BTFSC	PORTA,_Inversion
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
	BTFSC	PORTA,_Inversion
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
