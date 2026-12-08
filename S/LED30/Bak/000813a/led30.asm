; Date: 11-Aug-2000 Rev. A
;
;------------------- Project 'LED30' ---------------
; 30-channel LED controller (custom design)

; Status: 
;
; F=4 MHz
; 1 command=1 mks or 2 mks

TRUE	equ	1
FALSE	equ	0

#define DEBUG		TRUE 	; TRUE	; removes delay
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
		CALL	Proc1

		MOVLW	.29
		MOVWF	Cycle
Rotate:
		BCF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RLF	WrkR2,f
		RLF	WrkR3,f
		CALL	Proc1
		DECFSZ	Cycle,f
		GOTO	Rotate

#else
; page 01
; set initial values
		MOVLW	0xFC
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR1
		MOVWF	WrkR2
		MOVLW	0x00
		MOVWF	WrkR3
		CALL	Proc1

		MOVLW	.13-.02
		MOVWF	Cycle
Fill01_02:
		CALL	RL_Regs0_2Z
		DECFSZ	Cycle,f
		GOTO	Fill01_02
; 13
		CALL	Proc2
; 15
		MOVLW	0x03
		MOVWF	WrkR0

		MOVLW	.26-.16
		MOVWF	Cycle
Fill01_15:
		CALL	RL_Regs0_2N
		DECFSZ	Cycle,f
		GOTO	Fill01_15
; 26
		MOVLW	0xFC
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR2

		MOVLW	.38-.27
		MOVWF	Cycle
Fill01_26:
		CALL	RL_Regs0_2Z
		DECFSZ	Cycle,f
		GOTO	Fill01_26
; 38
		CALL	Proc2
; 40
		MOVLW	0x41
		MOVWF	WrkR0
		MOVLW	0x10
		MOVWF	WrkR1
		MOVLW	0x04
		MOVWF	WrkR2
		CALL	Proc1

; page 02
; 01
		MOVLW	0xC3
		MOVWF	WrkR0
		MOVLW	0x30
		MOVWF	WrkR1
		MOVLW	0x0C
		MOVWF	WrkR2
		CALL	Proc1

; 02
		MOVLW	0xC7
		MOVWF	WrkR0
		MOVLW	0x71
		MOVWF	WrkR1
		MOVLW	0x1C
		MOVWF	WrkR2
		CALL	Proc1

; 03
		MOVLW	0xCF
		MOVWF	WrkR0
		MOVLW	0xF3
		MOVWF	WrkR1
		MOVLW	0x3C
		MOVWF	WrkR2
		CALL	Proc1

; 04
		MOVLW	0xDF
		MOVWF	WrkR0
		MOVLW	0xF7
		MOVWF	WrkR1
		MOVLW	0x7D
		MOVWF	WrkR2
		CALL	Proc1

; 05
		MOVLW	0xBE
		MOVWF	WrkR0
		MOVLW	0xEF
		MOVWF	WrkR1
		MOVLW	0xFB
		MOVWF	WrkR2
		CALL	Proc1

; 06
		MOVLW	0x3C
		MOVWF	WrkR0
		MOVLW	0x3F
		MOVWF	WrkR1
		MOVLW	0xF3
		MOVWF	WrkR2
		CALL	Proc1

; 07
		MOVLW	0x38
		MOVWF	WrkR0
		MOVLW	0x8E
		MOVWF	WrkR1
		MOVLW	0xE3
		MOVWF	WrkR2
		CALL	Proc1

; 08
		MOVLW	0x30
		MOVWF	WrkR0
		MOVLW	0x0C
		MOVWF	WrkR1
		MOVLW	0xC3
		MOVWF	WrkR2
		CALL	Proc1

; 09
		MOVLW	0x20
		MOVWF	WrkR0
		MOVLW	0x08
		MOVWF	WrkR1
		MOVLW	0x82
		MOVWF	WrkR2
		CALL	Proc1

; 10
		MOVLW	0x00
		MOVWF	WrkR0
		MOVWF	WrkR1
		MOVWF	WrkR2
		MOVLW	.30
		CALL	Proc

; 11
		MOVLW	0x01
		MOVWF	WrkR3

		MOVLW	.17-.12
		MOVWF	Cycle
Fill02_11:
		CALL	RL_Reg3Z
		DECFSZ	Cycle,f
		GOTO	Fill02_11
; 17
		MOVLW	0x01
		MOVWF	WrkR3

		MOVLW	.23-.18
		MOVWF	Cycle
Fill02_17:
		CALL	RL_Reg3Z
		DECFSZ	Cycle,f
		GOTO	Fill02_17
; 23
		MOVLW	0x01
		MOVWF	WrkR3

		MOVLW	.29-.24
		MOVWF	Cycle
Fill02_23:
		CALL	RL_Reg3N
		DECFSZ	Cycle,f
		GOTO	Fill02_23
; 30
		CALL	Proc2
; 32
		MOVLW	0x3E
		MOVWF	WrkR3

		MOVLW	.38-.33
		MOVWF	Cycle
Fill02_33:
		CALL	RL_Reg3Z
		DECFSZ	Cycle,f
		GOTO	Fill02_33
; 37
		MOVLW	.29
		CALL	Proc
; 38
		MOVLW	0x99
		MOVWF	WrkR0
		MOVWF	WrkR1
		MOVWF	WrkR2
		MOVLW	0x00
		MOVWF	WrkR3
		CALL	Proc1

; 39
		CALL	RL02N
; 40
		CALL	RL02

; page 03
; 01
		CALL	RL02
; 02
		CALL	RL02N
; 03
		CALL	RL02N
; 04
		CALL	RL02
; 05
		CALL	RL02
; 06
		CALL	RL02N
; 07
		CALL	RL02N
; 08
		CALL	RL02
; 09
		CALL	RL02
; 10
		CALL	RL02N
; 11
		CALL	RL02N
; 12
		CALL	RL02
; 13
		CALL	RL02
; 14
		CALL	RL02
; 15
		MOVLW	0xBB
		MOVWF	WrkR0
		MOVWF	WrkR1
		MOVWF	WrkR2
		MOVLW	0x00
		MOVWF	WrkR3
		CALL	Proc1
; 16
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVWF	WrkR1
		MOVWF	WrkR2

		MOVLW	.3
		CALL	Proc
; 19
		CALL	RL_Regs0_2Z
; 20
		CALL	RL_Regs0_2Z
; 21
		MOVLW	.31-.21
		MOVWF	Cycle
Fill03_22:
		CALL	RL_Regs0_2N
		DECFSZ	Cycle,f
		GOTO	Fill03_22
; 31
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc1
; 32
		MOVLW	0xF0
		MOVWF	WrkR0
		CALL	Proc1
; 33
		MOVLW	0xC3
		MOVWF	WrkR0
		CALL	Proc1
; 34
		MOVLW	0x0F
		MOVWF	WrkR0
		CALL	Proc1
; 35
		MOVLW	0x3F
		MOVWF	WrkR0
		MOVLW	0xFC
		MOVWF	WrkR1
		CALL	Proc1
; 36
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0xF0
		MOVWF	WrkR1
		CALL	Proc1
; 37
		MOVLW	0xC3
		MOVWF	WrkR1
		CALL	Proc1
; 38
		MOVLW	0x0F
		MOVWF	WrkR1
		CALL	Proc1
; 39
		MOVLW	0x3F
		MOVWF	WrkR1
		MOVLW	0x0C
		MOVWF	WrkR2
		CALL	Proc1

; 40
		MOVLW	0xFF
		MOVWF	WrkR1
		MOVLW	0x00
		MOVWF	WrkR2
		CALL	Proc1
; page 04
; 01
		CALL	RL_Regs0_1Z
; 02
		CALL	RL_Regs0_1Z
; 03
		CALL	RL_Regs0_1N
; 04
		CALL	RL_Regs0_1N
; 05
		CALL	RL_Regs0_1N
; 06
		CALL	RL_Regs0_1N
; 07
		CALL	RL_Regs0_1N
; 08
		CALL	RL_Regs0_1N
; 09
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc1
; 10
		MOVLW	0xF0
		MOVWF	WrkR0
		CALL	Proc1

; 11
		MOVLW	0xC3
		MOVWF	WrkR0
		CALL	Proc1
; 12
		MOVLW	0x0F
		MOVWF	WrkR0
		CALL	Proc1

; 13
		MOVLW	0x3F
		MOVWF	WrkR0
		MOVLW	0xFC
		MOVWF	WrkR1
		CALL	Proc1

; 14
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		CALL	Proc1

; 15
		CALL	RL_Reg0Z

; 16
		CALL	RL_Reg0Z

; 17
		CALL	RL_Reg0N

; 18
		CALL	RL_Reg0N

; 19
		MOVLW	0x0C
		MOVWF	WrkR0
		CALL	Proc1
; 20
		MOVLW	0x03
		MOVWF	WrkR0
		CALL	Proc1
; 21
		MOVLW	0x00
		MOVWF	WrkR0

		MOVLW	.30
		CALL	Proc
; 22
		CALL	RL_Reg3N
; 23
		CALL	RL_Reg3N
; 24
		CALL	RL_Reg3N
; 25
		CALL	RL_Reg3N
; 26
		CALL	RL_Reg3N
; 27
		CALL	RL_Reg3N
; 28
		CALL	Proc1
; 29
		CALL	Proc1
; 30
		MOVLW	0x1F
		MOVWF	WrkR3
		CALL	Proc1
; 31
		MOVLW	0x2F
		MOVWF	WrkR3
		CALL	Proc1
; 32
		MOVLW	0x37
		MOVWF	WrkR3
		CALL	Proc1
; 33
		MOVLW	0x3B
		MOVWF	WrkR3
		CALL	Proc1
; 34
		MOVLW	0x3D
		MOVWF	WrkR3
		CALL	Proc1
; 35
		MOVLW	0x3E
		MOVWF	WrkR3
		CALL	Proc1
; 36
		MOVLW	0x1E
		MOVWF	WrkR3
		CALL	Proc1
; 37
		MOVLW	0x2E
		MOVWF	WrkR3
		CALL	Proc1

; 38
		MOVLW	0x36
		MOVWF	WrkR3
		CALL	Proc1

; 39
		MOVLW	0x3A
		MOVWF	WrkR3
		CALL	Proc1

; 40
		MOVLW	0x3C
		MOVWF	WrkR3
		CALL	Proc1

; page 05
; 01
		MOVLW	0x1C
		MOVWF	WrkR3
		CALL	Proc1

; 02
		MOVLW	0x2C
		MOVWF	WrkR3
		CALL	Proc1
; 03
		MOVLW	0x34
		MOVWF	WrkR3
		CALL	Proc1

; 04
		MOVLW	0x38
		MOVWF	WrkR3
		CALL	Proc1

; 05
		MOVLW	0x18
		MOVWF	WrkR3
		CALL	Proc1

; 06
		MOVLW	0x28
		MOVWF	WrkR3
		CALL	Proc1

; 07
		MOVLW	0x30
		MOVWF	WrkR3
		CALL	Proc1

; 08
		MOVLW	0x10
		MOVWF	WrkR3
		CALL	Proc1

; 09
		MOVLW	0x20
		MOVWF	WrkR3
		CALL	Proc1

; 10
		MOVLW	0x00
		MOVWF	WrkR3

		MOVLW	.3
		CALL	Proc

; 13
		MOVLW	0x3F
		MOVWF	WrkR3
		CALL	Proc1

; 14
		MOVLW	0x00
		MOVWF	WrkR3
		CALL	Proc1

; 15
		MOVLW	0x3F
		MOVWF	WrkR3
		CALL	Proc1

; 16
		MOVLW	0x00
		MOVWF	WrkR3
		CALL	Proc1

; 17
		MOVLW	0x3F
		MOVWF	WrkR3
		CALL	Proc1

; 18
		MOVLW	0x00
		MOVWF	WrkR3
		CALL	Proc1

; 19
		MOVLW	0x3F
		MOVWF	WrkR3
		CALL	Proc1

; 20
		MOVLW	0x00
		MOVWF	WrkR3

		MOVLW	.3
		CALL	Proc

; 23
		MOVLW	0x88
		MOVWF	WrkR0
		MOVWF	WrkR1
		MOVWF	WrkR2
		CALL	Proc1

; 24
		MOVLW	0xCC
		MOVWF	WrkR0
		MOVWF	WrkR1
		MOVWF	WrkR2
		CALL	Proc1

; 25
		MOVLW	0xEE
		MOVWF	WrkR0
		MOVWF	WrkR1
		MOVWF	WrkR2
		CALL	Proc1

; 26
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVWF	WrkR1
		MOVWF	WrkR2

		MOVLW	.3
		CALL	Proc1

#endif
		GOTO	Begin0

;--------------------------------------------------------------------
RR10_32f1:
		BSF	STATUS,C
		RRF	WrkR1,f
		RRF	WrkR0,f

		BSF	STATUS,C
		RRF	WrkR3,f
		RRF	WrkR2,f
		GOTO	Proc1
;--------------------------------------------------------------------
RLR_Reg0_3f0:
		BCF	STATUS,C
		RRF	WrkR1,f
		RRF	WrkR0,f

		BCF	STATUS,C
		RLF	WrkR2,f
		RLF	WrkR3,f

		GOTO	Proc1
;--------------------------------------------------------------------
RL_Regs0_2F1:
		GOTO	RL02
		
;--------------------------------------------------------------------
RL_Reg0N:
; shift left reg 0 for 2 bits
		CALL	RL00N
RL00N:		BSF	STATUS,C
		RLF	WrkR0,f
		GOTO	Proc1

;--------------------------------------------------------------------
RL_Reg0Z:
; shift left reg 0 for 2 bits
		CALL	RL00Z
RL00Z:		BCF	STATUS,C
		RLF	WrkR0,f
		GOTO	Proc1

;--------------------------------------------------------------------
;#
RL_Regs0_1Z:
; shift left regs 0..1 for 2 bits
		CALL	RL01Z
RL01Z:		BCF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		GOTO	Proc1

;--------------------------------------------------------------------
;#
RL_Regs0_1N:
; shift left regs 0..1 for 2 bits
		CALL	RL01N
RL01N:		BSF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		GOTO	Proc1

;--------------------------------------------------------------------
;#
RL_Regs0_2Z:
; shift left regs 0..2 for 2 bits with zero fill of 2 bits from LSB
		CALL	RL02
RL02:		BCF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RLF	WrkR2,f
		GOTO	Proc1

;--------------------------------------------------------------------
;#
RL_Regs0_2N:
; shift left regs 0..2 for 2 bits with fill '1' of 2 bits from LSB
		CALL	RL02N
RL02N:		BSF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RLF	WrkR2,f
		GOTO	Proc1

;--------------------------------------------------------------------
;#
RL_Reg3Z:
; shift left reg 3 with zero fill from LSB
		BCF	STATUS,C
RL_Reg3Za:	RLF	WrkR3,f
		GOTO	Proc1

;--------------------------------------------------------------------
;#
RL_Reg3N:
; shift left reg 3 with non-zero fill from LSB
		BSF	STATUS,C
		GOTO	RL_Reg3Za

;--------------------------------------------------------------------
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

