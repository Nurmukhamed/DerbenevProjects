; Date: 03-Apr-2002 Rev. A
;
;------------------- Project 'LED48e' ---------------
; 48-channel LED controller (custom design)
; ASEM-AI

; Status: not tested
;
; F=8 MHz
; 1 command=1 mks or 2 mks

#define DEBUG		0	; removes delay
#define TEST		0	; test registers (moving '1')

		TITLE	"Project"

			LIST P=16F628
#include <p16F628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF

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
; set initial values
; page 1 of 3
; 01
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0x07
		MOVWF	WrkR1
		MOVLW	0xFC
		MOVWF	WrkR2
		MOVLW	0x01
		MOVWF	WrkR3
		MOVLW	0x00
		MOVWF	WrkR4
		MOVWF	WrkR5
		CALL	Proc3
; 02
		MOVLW	0x03
		MOVWF	WrkR1
		MOVLW	0xFE
		MOVWF	WrkR2
		CALL	Proc3
; 03
		MOVLW	0x01
		MOVWF	WrkR1
		CALL	Proc3
; 04
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	0xFF
		MOVWF	WrkR2
		CALL	Proc3
; 05
		MOVLW	0x7F
		MOVWF	WrkR0
		CALL	Proc3
; 06
		MOVLW	0x3F
		MOVWF	WrkR0
		MOVLW	0x80
		MOVWF	WrkR1
		CALL	Proc3
; 07
		MOVLW	0x1F
		MOVWF	WrkR0
		CALL	Proc3
; 08
		MOVLW	0x0F
		MOVWF	WrkR0
		MOVLW	0xC0
		MOVWF	WrkR1
		CALL	Proc3
; 09
		MOVLW	0x07
		MOVWF	WrkR0
		CALL	Proc3
; 10
		MOVLW	0x03
		MOVWF	WrkR0
		MOVLW	0xE0
		MOVWF	WrkR1
		CALL	Proc3
; 11
		MOVLW	0x01
		MOVWF	WrkR0
		CALL	Proc3
; 12
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	0xF0
		MOVWF	WrkR1
		MOVLW	D'30'	; 3sec
		CALL	Proc
; 13
		MOVLW	0xF8
		MOVWF	WrkR1
		CALL	Proc1
; 14
		MOVLW	0xFC
		MOVWF	WrkR1
		CALL	Proc1
; 15
		MOVLW	0xFE
		MOVWF	WrkR1
		CALL	Proc1
; 16
		MOVLW	0xFF
		MOVWF	WrkR1
		CALL	Proc1
; 17
		MOVLW	0x80
		MOVWF	WrkR0
		CALL	Proc1
; 18
		MOVLW	0xC0
		MOVWF	WrkR0
		CALL	Proc1
; 19
		MOVLW	0xE0
		MOVWF	WrkR0
		CALL	Proc1
; 20
		MOVLW	0xF0
		MOVWF	WrkR0
		CALL	Proc1
; 21
		MOVLW	0xF8
		MOVWF	WrkR0
		CALL	Proc1
; 22
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc1
; 23
		MOVLW	0xFE
		MOVWF	WrkR0
		CALL	Proc1
; 24
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0xF7
		MOVWF	WrkR1
		CALL	Proc1
; 25
		MOVLW	0xF3
		MOVWF	WrkR1
		CALL	Proc1
; 26
		MOVLW	0xF1
		MOVWF	WrkR1
		CALL	Proc1
; 27
		MOVLW	0xF0
		MOVWF	WrkR1
		CALL	Proc1
; 28
		MOVLW	0x7F
		MOVWF	WrkR0
		CALL	Proc1
; 29
		MOVLW	0x3F
		MOVWF	WrkR0
		CALL	Proc1
; 30
		MOVLW	0x1F
		MOVWF	WrkR0
		CALL	Proc1
; 31
		MOVLW	0x0F
		MOVWF	WrkR0
		CALL	Proc1
; 32
		MOVLW	0x07
		MOVWF	WrkR0
		CALL	Proc1
; 33
		MOVLW	0x03
		MOVWF	WrkR0
		CALL	Proc1
; 34
		MOVLW	0x01
		MOVWF	WrkR0
		CALL	Proc1
; 35
		MOVLW	0x00
		MOVWF	WrkR0
		CALL	Proc1
; 36
		MOVLW	0xF8
		MOVWF	WrkR1
		CALL	Proc1
; 37
		MOVLW	0xFC
		MOVWF	WrkR1
		CALL	Proc1
; 38
		MOVLW	0xFE
		MOVWF	WrkR1
		CALL	Proc1
; 39
		MOVLW	0xFF
		MOVWF	WrkR1
		CALL	Proc1
; 40
		MOVLW	0x80
		MOVWF	WrkR0
		CALL	Proc1
; 41
		MOVLW	0xC0
		MOVWF	WrkR0
		CALL	Proc1
; 42
		MOVLW	0xE0
		MOVWF	WrkR0
		CALL	Proc1
; 43
		MOVLW	0xF0
		MOVWF	WrkR0
		CALL	Proc1
; page 2 of 3
; 01
		MOVLW	0xF8
		MOVWF	WrkR0
		CALL	Proc1
; 02
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc1
; 03
		MOVLW	0xFE
		MOVWF	WrkR0
		CALL	Proc1
; 04
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0xF7
		MOVWF	WrkR1
		CALL	Proc1
; 05
		MOVLW	0xF3
		MOVWF	WrkR1
		CALL	Proc1
; 06
		MOVLW	0xF1
		MOVWF	WrkR1
		CALL	Proc1
; 07
		MOVLW	0xF0
		MOVWF	WrkR1
		CALL	Proc1
; 08
		MOVLW	0x7F
		MOVWF	WrkR0
		CALL	Proc1
; 09
		MOVLW	0x3F
		MOVWF	WrkR0
		CALL	Proc1
; 10
		MOVLW	0x1F
		MOVWF	WrkR0
		CALL	Proc1
; 11
		MOVLW	0x0F
		MOVWF	WrkR0
		CALL	Proc1
; 12
		MOVLW	0x07
		MOVWF	WrkR0
		CALL	Proc1
; 13
		MOVLW	0x03
		MOVWF	WrkR0
		CALL	Proc1
; 14
		MOVLW	0x01
		MOVWF	WrkR0
		CALL	Proc1
; 15
		MOVLW	0x00
		MOVWF	WrkR0
		CALL	Proc1
; 16
		MOVLW	0xF8
		MOVWF	WrkR1
		CALL	Proc1
; 17
		MOVLW	0xFC
		MOVWF	WrkR1
		CALL	Proc1
; 18
		MOVLW	0xFE
		MOVWF	WrkR1
		CALL	Proc1
; 19
		MOVLW	0xFF
		MOVWF	WrkR1
		CALL	Proc1
; 20
		MOVLW	0x80
		MOVWF	WrkR0
		CALL	Proc1
; 21
		MOVLW	0xC0
		MOVWF	WrkR0
		CALL	Proc1
; 22
		MOVLW	0xE0
		MOVWF	WrkR0
		CALL	Proc1
; 23
		MOVLW	0xF0
		MOVWF	WrkR0
		CALL	Proc1
; 24
		MOVLW	0xF8
		MOVWF	WrkR0
		CALL	Proc1
; 25
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc1
; 26
		MOVLW	0xFE
		MOVWF	WrkR0
		CALL	Proc1
; 27
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0xF7
		MOVWF	WrkR1
		CALL	Proc1
; 28
		MOVLW	0xF3
		MOVWF	WrkR1
		CALL	Proc1
; 29
		MOVLW	0xF1
		MOVWF	WrkR1
		CALL	Proc1
; 30
		MOVLW	0xF0
		MOVWF	WrkR1
		CALL	Proc1
; 31
		MOVLW	0x7F
		MOVWF	WrkR0
		CALL	Proc1
; 32
		MOVLW	0x3F
		MOVWF	WrkR0
		CALL	Proc1
; 33
		MOVLW	0x1F
		MOVWF	WrkR0
		CALL	Proc1
; 34
		MOVLW	0x0F
		MOVWF	WrkR0
		CALL	Proc1
; 35
		MOVLW	0x07
		MOVWF	WrkR0
		CALL	Proc1
; 36
		MOVLW	0x03
		MOVWF	WrkR0
		CALL	Proc1
; 37
		MOVLW	0x01
		MOVWF	WrkR0
		CALL	Proc1
; 38
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	D'50'	; 5 sec
		CALL	Proc
; 39
		MOVLW	0x00
		MOVWF	WrkR3
		CALL	Proc4
; 40
		MOVLW	0x7F
		MOVWF	WrkR2
		CALL	Proc4
; 41
		MOVLW	0x3F
		MOVWF	WrkR2
		CALL	Proc4
; 42
		MOVLW	0x1F
		MOVWF	WrkR2
		CALL	Proc4
; 43
		MOVLW	0x0F
		MOVWF	WrkR2
		CALL	Proc4

; page 3 of 3
; 01
		MOVLW	0x07
		MOVWF	WrkR2
		CALL	Proc4
; 02
		MOVLW	0x03
		MOVWF	WrkR2
		MOVLW	D'30'	; 3 sec
		CALL	Proc
; 03
		MOVLW	0x02
		MOVWF	WrkR3
		MOVLW	D'70'	; 7 sec
		CALL	Proc
; 04
		MOVLW	0x23
		MOVWF	WrkR2
		MOVLW	D'6'
		CALL	Proc	; 0.6
; 05
		MOVLW	0x73
		MOVWF	WrkR2
		MOVLW	D'6'
		CALL	Proc	; 0.6
; 06
		MOVLW	0xFB
		MOVWF	WrkR2
		MOVLW	D'6'
		CALL	Proc	; 0.6
; 07
		MOVLW	0x01
		MOVWF	WrkR0
		MOVLW	0xE0
		MOVWF	WrkR1
		MOVLW	0xFF
		MOVWF	WrkR2
		MOVLW	0x03
		MOVWF	WrkR3
		CALL	Proc3
; 08
		MOVLW	0x03
		MOVWF	WrkR0
		CALL	Proc3
; 09
		MOVLW	0x07
		MOVWF	WrkR0
		MOVLW	0xC0
		MOVWF	WrkR1
		CALL	Proc3
; 10
		MOVLW	0x0F
		MOVWF	WrkR0
		CALL	Proc3
; 11
		MOVLW	0x1F
		MOVWF	WrkR0
		MOVLW	0x80
		MOVWF	WrkR1
		CALL	Proc3
; 12
		MOVLW	0x3F
		MOVWF	WrkR0
		CALL	Proc3
; 13
		MOVLW	0x7F
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		CALL	Proc3
; 14
		MOVLW	0xFF
		MOVWF	WrkR0
		CALL	Proc3
; 15
		MOVLW	0x01
		MOVWF	WrkR1
		MOVLW	0xFE
		MOVWF	WrkR2
		CALL	Proc3
; 16
		MOVLW	0x03
		MOVWF	WrkR1
		CALL	Proc3
; 17
		MOVLW	0x07
		MOVWF	WrkR1
		MOVLW	0xFC
		MOVWF	WrkR2
		CALL	Proc3
; 18
		MOVLW	0x0F
		MOVWF	WrkR1
		MOVLW	D'30'	; 3 sec
		CALL	Proc
; 19
		MOVLW	0x01
		MOVWF	WrkR3
		MOVLW	D'80'	; 8 sec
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
Proc1:
		MOVLW	.1
		GOTO	Proc
Proc3:
		MOVLW	.3
		GOTO	Proc
Proc4:
		MOVLW	.4
		GOTO	Proc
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
Init:
; Initialize variables
		RETURN

;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON
			CLRF	PORTA
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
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
; Delay200ms
		MOVLW	.200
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

