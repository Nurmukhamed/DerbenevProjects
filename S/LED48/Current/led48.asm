; Date: 27-June-2000 Rev. A
;
;------------------- Project 'LED48' ---------------
; 48-channel LED controller (custom design)

; Status: seems ok, one error is corrected
;
; F=4 MHz
; 1 command=1 mks or 2 mks

TRUE	equ	1
FALSE	equ	0

#define DEBUG		FALSE 	; TRUE	; removes delay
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
; page 01
; set initial values
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVWF	WrkR1
		MOVWF	WrkR2
		MOVWF	WrkR3
		MOVLW	0x00
		MOVWF	WrkR4
		MOVWF	WrkR5
		MOVLW	.50
		CALL	Proc
; 51
		BSF	WrkR5,5
		CALL	Proc2
; 53
		BCF	WrkR5,5
		BSF	WrkR5,6
		CALL	Proc2

; 55
		BCF	WrkR5,6
		BSF	WrkR5,7
		CALL	Proc2

; 57
		BCF	WrkR5,7
		BSF	WrkR5,5
		CALL	Proc2
; 59
		BCF	WrkR5,5
		BSF	WrkR5,6
		CALL	Proc2
; page 02
; 01
		BCF	WrkR5,6
		BSF	WrkR5,7
		CALL	Proc2
; 03
		BCF	WrkR5,7
		BSF	WrkR5,5
		CALL	Proc2

; 05
		BCF	WrkR5,5
		BSF	WrkR5,6
		CALL	Proc2
; 07
		BCF	WrkR5,6
		BSF	WrkR5,7
		CALL	Proc2

; 09
		MOVLW	0xFF
		MOVWF	WrkR4
		MOVLW	0x7F
		MOVWF	WrkR5
		CALL	Proc2

; 11
		MOVLW	0x00
		MOVWF	WrkR4
		MOVWF	WrkR5
		CALL	Proc2

; 13
		MOVLW	0xFF
		MOVWF	WrkR4
		MOVLW	0x7F
		MOVWF	WrkR5
		CALL	Proc2

; 15
		MOVLW	0x00
		MOVWF	WrkR4
		MOVWF	WrkR5
		CALL	Proc2

; 17
		MOVLW	0xFF
		MOVWF	WrkR4
		MOVLW	0x7F
		MOVWF	WrkR5
		CALL	Proc2

; 19
		MOVLW	0x00
		MOVWF	WrkR4
		MOVWF	WrkR5
		CALL	Proc2

; 21
		MOVLW	0xFF
		MOVWF	WrkR4
		MOVLW	0x7F
		MOVWF	WrkR5
		CALL	Proc2

; 23
		MOVLW	0x00
		MOVWF	WrkR4
		MOVWF	WrkR5
		MOVLW	.20
		CALL	Proc

; 43
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

		MOVLW	.59-.44
		MOVWF	Cycle
Fill0_44:
		CALL	RL_Regs0_3
		DECFSZ	Cycle,f
		GOTO	Fill0_44

; 59
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

; 60
		MOVLW	.71-.60
		MOVWF	Cycle
Fill0_60:
		CALL	RL_Regs0_2
		DECFSZ	Cycle,f
		GOTO	Fill0_60

; page 03
; 11
		MOVLW	B'11111111'
		MOVWF	WrkR2
		MOVLW	B'00111100'
		MOVWF	WrkR3
		CALL	Proc1

; 12
		MOVLW	B'00110011'
		MOVWF	WrkR3
		CALL	Proc1

; 13
		MOVLW	B'00001111'
		MOVWF	WrkR3
		CALL	Proc1

; 14
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

		MOVLW	.26-.15
		MOVWF	Cycle
Fill1_15:
		CALL	RL_Regs0_2
		DECFSZ	Cycle,f
		GOTO	Fill1_15

; 26
		MOVLW	B'11111111'
		MOVWF	WrkR2
		MOVLW	B'00001100'
		MOVWF	WrkR3
		CALL	Proc1

; 27
		MOVLW	B'00000011'
		MOVWF	WrkR3	;!
		CALL	Proc1

; 28
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

		MOVLW	.40-.29
		MOVWF	Cycle
Fill1_29:
		CALL	RL_Regs0_2
		DECFSZ	Cycle,f
		GOTO	Fill1_29

; 40
		MOVLW	B'11111111'
		MOVWF	WrkR2
		MOVLW	B'00000000'
		MOVWF	WrkR3
		CALL	Proc1

; 41
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

		MOVLW	.49-.42
		MOVWF	Cycle
Fill1_42:
		CALL	RL_Regs0_1
		DECFSZ	Cycle,f
		GOTO	Fill1_42
; 49
		MOVLW	B'11111111'
		MOVWF	WrkR1
		MOVLW	B'11111100'
		MOVWF	WrkR2
		CALL	Proc1

; 50
		MOVLW	B'11110011'
		MOVWF	WrkR2
		CALL	Proc1

; 51
		MOVLW	B'11001111'
		MOVWF	WrkR2
		CALL	Proc1

; 52
		MOVLW	B'00111111'
		MOVWF	WrkR2
		CALL	Proc1

; 53
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

		MOVLW	.61-.54
		MOVWF	Cycle
Fill1_54:
		CALL	RL_Regs0_1
		DECFSZ	Cycle,f
		GOTO	Fill1_54

; page 04
; 01
		MOVLW	B'11111111'
		MOVWF	WrkR1
		MOVLW	B'00111100'
		MOVWF	WrkR2
		CALL	Proc1

; 02
		MOVLW	B'00110011'
		MOVWF	WrkR2
		CALL	Proc1

; 03
		MOVLW	B'00001111'
		MOVWF	WrkR2
		CALL	Proc1

; 04
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

		MOVLW	.12-.05
		MOVWF	Cycle
Fill4_05:
		CALL	RL_Regs0_1
		DECFSZ	Cycle,f
		GOTO	Fill4_05

; 12
		MOVLW	B'11111111'
		MOVWF	WrkR1
		MOVLW	B'00001100'
		MOVWF	WrkR2
		CALL	Proc1

; 13
		MOVLW	B'11111100'
		MOVWF	WrkR0
		MOVLW	B'00000011'
		MOVWF	WrkR2
		CALL	Proc1

		MOVLW	.21-.14
		MOVWF	Cycle
Fill4_14:
		CALL	RL_Regs0_1
		DECFSZ	Cycle,f
		GOTO	Fill4_14

; 21
		MOVLW	B'11111111'
		MOVWF	WrkR1
		MOVLW	B'00000000'
		MOVWF	WrkR2
		CALL	Proc1

; 22
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

		MOVLW	.29-.23
		MOVWF	Cycle
Fill4_23:
		CALL	RL_Regs0_1
		DECFSZ	Cycle,f
		GOTO	Fill4_23

; 29
		MOVLW	B'11111100'
		MOVWF	WrkR0
		MOVLW	B'00111111'
		MOVWF	WrkR1
		CALL	Proc1

		MOVLW	.33-.30
		MOVWF	Cycle
Fill4_30:
		CALL	RL_Reg0
		DECFSZ	Cycle,f
		GOTO	Fill4_30

; 33
		MOVLW	B'11111111'
		MOVWF	WrkR0
		MOVLW	B'00111100'
		MOVWF	WrkR1
		CALL	Proc1

; 34
		MOVLW	B'00110011'
		MOVWF	WrkR1
		CALL	Proc1

; 35
		MOVLW	B'11111100'
		MOVWF	WrkR0
		MOVLW	B'00001111'
		MOVWF	WrkR1
		CALL	Proc1

; 36
		CALL	RL_Reg0
; 37
		CALL	RL_Reg0
; 38
		CALL	RL_Reg0

; 39
		MOVLW	B'11111111'
		MOVWF	WrkR0
		MOVLW	B'00001100'
		MOVWF	WrkR1
		CALL	Proc1

; 40
		MOVLW	B'11111111'
		MOVWF	WrkR0
		MOVLW	B'00000011'
		MOVWF	WrkR1
		CALL	Proc1
; 41
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1
; 42
		CALL	RL_Reg0

; 43
		CALL	RL_Reg0
; 44
		CALL	RL_Reg0

; 45
		MOVLW	B'11111111'
		MOVWF	WrkR0
		MOVLW	B'00000000'
		MOVWF	WrkR1
		CALL	Proc1

; 46
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

; 47
		CALL	RL_Reg0
; 48
		CALL	RL_Reg0
; 49
		CALL	RL_Reg0

; 50
		MOVLW	B'00111100'
		MOVWF	WrkR0
		CALL	Proc1

; 51
		MOVLW	B'00110011'
		MOVWF	WrkR0
		CALL	Proc1

; 52
		MOVLW	B'00001111'
		MOVWF	WrkR0
		CALL	Proc1

; 53
		MOVLW	B'00001100'
		MOVWF	WrkR0
		CALL	Proc1

; 54
		MOVLW	B'00000011'
		MOVWF	WrkR0
		CALL	Proc1

; 55
		MOVLW	B'00000000'
		MOVWF	WrkR0
		MOVLW	.6+.44
		CALL	Proc
; page 05
; 45
		MOVLW	B'00100000'
		MOVWF	WrkR5
		CALL	Proc2

; 47
		MOVLW	B'01000000'
		MOVWF	WrkR5
		CALL	Proc2

; 49
		MOVLW	B'10000000'
		MOVWF	WrkR5
		CALL	Proc2

; 51
		MOVLW	B'00100000'
		MOVWF	WrkR5
		CALL	Proc2

; 53
		MOVLW	B'01000000'
		MOVWF	WrkR5
		CALL	Proc2

; 55
		MOVLW	B'10000000'
		MOVWF	WrkR5
		CALL	Proc2

; 57
		MOVLW	B'00100000'
		MOVWF	WrkR5
		CALL	Proc2

; 59
		MOVLW	B'01000000'
		MOVWF	WrkR5
		CALL	Proc2

; page 06
; 01
		MOVLW	B'10000000'
		MOVWF	WrkR5
		CALL	Proc2

; 03
		MOVLW	B'00100000'
		MOVWF	WrkR5
		CALL	Proc2

; 05
		MOVLW	B'01100000'
		MOVWF	WrkR5
		CALL	Proc2

; 07
		MOVLW	B'11100000'
		MOVWF	WrkR5
		CALL	Proc2

; 09
		MOVLW	B'00000001'
		MOVWF	WrkR4
		CALL	Proc2

; 11
		MOVLW	B'00000011'
		MOVWF	WrkR4
		CALL	Proc2

; 13
		MOVLW	B'00000111'
		MOVWF	WrkR4
		CALL	Proc2

; 15
		MOVLW	B'00001111'
		MOVWF	WrkR4
		CALL	Proc2

; 17
		MOVLW	B'00011111'
		MOVWF	WrkR4
		CALL	Proc2

; 19
		MOVLW	B'00111111'
		MOVWF	WrkR4
		CALL	Proc2

; 21
		MOVLW	B'01111111'
		MOVWF	WrkR4
		CALL	Proc2

; 23
		MOVLW	B'11111111'
		MOVWF	WrkR4
		CALL	Proc2

; 25
		MOVLW	B'11100001'
		MOVWF	WrkR5
		CALL	Proc2

; 27
		MOVLW	B'11100011'
		MOVWF	WrkR5
		CALL	Proc2

; 29
		MOVLW	B'11100111'
		MOVWF	WrkR5
		CALL	Proc2

; 31
		MOVLW	B'11101111'
		MOVWF	WrkR5
		CALL	Proc2

; 33
		MOVLW	B'11111111'
		MOVWF	WrkR5
		MOVLW	.64-.33
		CALL	Proc

; page 07
; 04
		MOVLW	B'00000001'
		MOVWF	WrkR0
		CALL	Proc1
; 05
		MOVLW	.35-.05
		MOVWF	Cycle
Fill7_05:
		CALL	RL_Regs0_3F1
		DECFSZ	Cycle,f
		GOTO	Fill7_05
; 35
		CALL	RL_Regs0_3F1
; 36
		MOVLW	.65-.35
		CALL	Proc
; page 08
; 05
		MOVLW	B'11101111'
		MOVWF	WrkR5
		CALL	Proc1
; 06
		CALL	RR_Reg5f1
; 07
		CALL	RR_Reg5f1
; 08
		CALL	RR_Reg5f1
; 09
		CALL	RR_Reg5f1

; 10
		MOVLW	B'11111111'
		MOVWF	WrkR5
		MOVLW	B'01111111'
		CALL	R4Proc1

; 11
		MOVLW	B'10111111'
		CALL	R4Proc1
; 12
		MOVLW	B'11011111'
		CALL	R4Proc1

; 13
		MOVLW	B'11101111'
		CALL	R4Proc1

; 14
		MOVLW	B'11110111'
		CALL	R4Proc1

; 15
		MOVLW	B'11111011'
		CALL	R4Proc1

; 16
		MOVLW	B'11111101'
		CALL	R4Proc1

; 17
		MOVLW	B'11111110'
		MOVWF	WrkR4
		MOVLW	B'11101111'
		MOVWF	WrkR5
		CALL	Proc1
; 18
		CALL	RR_Reg5f1
; 19
		CALL	RR_Reg5f1
; 20
		CALL	RR_Reg5f1
; 21
		CALL	RR_Reg5f1
; 22
		MOVLW	B'11111111'
		MOVWF	WrkR5
		MOVLW	B'01111110'
		CALL	R4Proc1

; 23
		MOVLW	B'10111110'
		CALL	R4Proc1

; 24
		MOVLW	B'11011110'
		CALL	R4Proc1

; 25
		MOVLW	B'11101110'
		CALL	R4Proc1

; 26
		MOVLW	B'11110110'
		CALL	R4Proc1

; 27
		MOVLW	B'11111010'
		CALL	R4Proc1

; 28
		MOVLW	B'11111100'
		MOVWF	WrkR4
		MOVLW	B'11101111'
		MOVWF	WrkR5
		CALL	Proc1

; 29
		CALL	RR_Reg5f1
; 30
		CALL	RR_Reg5f1
; 31
		CALL	RR_Reg5f1
; 32
		CALL	RR_Reg5f1
; 33
		MOVLW	B'01111100'
		MOVWF	WrkR4
		MOVLW	B'11111111'
		MOVWF	WrkR5
		CALL	Proc1

; 34
		MOVLW	B'10111100'
		CALL	R4Proc1

; 35
		MOVLW	B'11011100'
		CALL	R4Proc1

; 36
		MOVLW	B'11101100'
		CALL	R4Proc1

; 37
		MOVLW	B'11110100'
		CALL	R4Proc1

; 38
		MOVLW	B'11111000'
		MOVWF	WrkR4
		MOVLW	B'11101111'
		MOVWF	WrkR5
		CALL	Proc1

; 39
		CALL	RR_Reg5f1
; 40
		CALL	RR_Reg5f1
; 41
		CALL	RR_Reg5f1
; 42
		CALL	RR_Reg5f1
; 43
		MOVLW	B'11111000'
		MOVWF	WrkR4
		MOVLW	B'11111111'
		MOVWF	WrkR5
		CALL	Proc1

; 44
		MOVLW	B'10111000'
		CALL	R4Proc1

; 45
		MOVLW	B'11011000'
		CALL	R4Proc1

; 46
		MOVLW	B'11101000'
		CALL	R4Proc1

; 47
		MOVLW	B'11110000'
		MOVWF	WrkR4
		MOVLW	B'11101111'
		MOVWF	WrkR5
		CALL	Proc1
; 48
		CALL	RR_Reg5f1
; 49
		CALL	RR_Reg5f1
; 50
		CALL	RR_Reg5f1
; 51
		CALL	RR_Reg5f1
; 52
		MOVLW	B'01110000'
		MOVWF	WrkR4
		MOVLW	B'11111111'
		MOVWF	WrkR5
		CALL	Proc1

; 53
		MOVLW	B'10110000'
		CALL	R4Proc1
; 54
		MOVLW	B'11010000'
		MOVWF	WrkR4
		CALL	Proc1
; 55
		MOVLW	B'11101111'
		MOVWF	WrkR5
		MOVLW	B'11100000'
		CALL	R4Proc1

; 56
		CALL	RR_Reg5f1
; 57
		CALL	RR_Reg5f1
; 58
		CALL	RR_Reg5f1
; 59
		CALL	RR_Reg5f1
; 60
		MOVLW	B'01100000'
		MOVWF	WrkR4
		MOVLW	B'11111111'
		MOVWF	WrkR5
		CALL	Proc1
; page 09
; 01
		MOVLW	B'10100000'
		CALL	R4Proc1
; 02
		MOVLW	B'11101111'
		MOVWF	WrkR5
		MOVLW	B'11000000'
		CALL	R4Proc1
; 03
		CALL	RR_Reg5f1
; 04
		CALL	RR_Reg5f1
; 05
		CALL	RR_Reg5f1
; 06
		CALL	RR_Reg5f1
; 07
		MOVLW	B'01000000'
		MOVWF	WrkR4
		MOVLW	B'11111111'
		MOVWF	WrkR5
		CALL	Proc1

; 08
		MOVLW	B'11101111'
		MOVWF	WrkR5
		MOVLW	B'10000000'
		MOVWF	WrkR4
		CALL	Proc1
; 09
		CALL	RR_Reg5f1
; 10
		CALL	RR_Reg5f1
; 11
		CALL	RR_Reg5f1
; 12
		CALL	RR_Reg5f1
; 13
		MOVLW	B'11101111'
		MOVWF	WrkR5
		MOVLW	B'00000000'
		MOVWF	WrkR4
		CALL	Proc1
; 14
		CALL	RR_Reg5f1
; 15
		CALL	RR_Reg5f1
; 16
		CALL	RR_Reg5f1
; 17
		MOVLW	B'11101110'
		MOVWF	WrkR5
		CALL	Proc1
; 18
		MOVLW	B'11110110'
		MOVWF	WrkR5
		CALL	Proc1
; 19
		MOVLW	B'11111010'
		MOVWF	WrkR5
		CALL	Proc1
; 20
		MOVLW	B'11101100'
		MOVWF	WrkR5
		CALL	Proc1
; 21
		MOVLW	B'11110100'
		MOVWF	WrkR5
		CALL	Proc1
; 22
		MOVLW	B'11101000'
		MOVWF	WrkR5
		CALL	Proc1
; 23
		MOVLW	B'11110000'
		MOVWF	WrkR5
		CALL	Proc1
; 24
		MOVLW	B'11100000'
		MOVWF	WrkR5
		CALL	Proc1
; 25
		MOVLW	B'11000000'
		MOVWF	WrkR5
		MOVLW	.3
		CALL	Proc
; 28
		MOVLW	B'10000000'
		MOVWF	WrkR5
		MOVLW	.3
		CALL	Proc
; 31
		MOVLW	B'00000000'
		MOVWF	WrkR5
		MOVLW	.61-.31
		CALL	Proc
; page 10
; 01
		MOVLW	B'01111111'
		MOVWF	WrkR1
		MOVLW	B'11111110'
		MOVWF	WrkR2
		CALL	Proc1

;02
		MOVLW	.17-.02
		MOVWF	Cycle
Fill10_02:
		CALL	RLR_Reg0_3f0
		DECFSZ	Cycle,f
		GOTO	Fill10_02

;17
		MOVLW	.66-.17
		CALL	Proc

; page 11

;06
		MOVLW	B'01000001'
		MOVWF	WrkR0
		MOVLW	B'00010000'
		MOVWF	WrkR1
		MOVLW	B'00000100'
		MOVWF	WrkR2
		MOVLW	B'01000001'
		MOVWF	WrkR3
		CALL	Proc1

;07
		MOVLW	B'11000011'
		MOVWF	WrkR0
		MOVLW	B'00110000'
		MOVWF	WrkR1
		MOVLW	B'00001100'
		MOVWF	WrkR2
		MOVLW	B'11000011'
		MOVWF	WrkR3
		CALL	Proc1

;08
		MOVLW	B'11000111'
		MOVWF	WrkR0
		MOVLW	B'01110001'
		MOVWF	WrkR1
		MOVLW	B'00011100'
		MOVWF	WrkR2
		MOVLW	B'11000111'
		MOVWF	WrkR3
		CALL	Proc1

;08
		CALL	RL03f0
;09
		CALL	RL03f0
;10
		CALL	RL03f0
;11
		CALL	RL03f0
;12
		CALL	RL03f1
;13
		CALL	RL03f1
;14
		CALL	RL03f1
;15
		CALL	RL03f0
;16
		CALL	RL03f0
;17
		CALL	RL03f0
;18
		CALL	RL03f1
;19
		CALL	RL03f1
;20
		CALL	RL03f1
;21
		CALL	RL03f0
;22
		CALL	RL03f0
;23
		CALL	RL03f0
;24
		CALL	RL03f1
;25
		CALL	RL03f1
;26
		CALL	RL03f1
;27
		CALL	RL03f0
;28
		CALL	RL03f0
;29
		CALL	RL03f0
;30
		CALL	RL03f1
;31
		CALL	RL03f1
;32
		CALL	RL03f1
;33
		CALL	RL03f0
;34
		CALL	RL03f0
;35
		CALL	RL03f0
;36
		CALL	RL03f1
;37
		CALL	RL03f1
;38
		CALL	RL03f1
;39
		CALL	RL03f0
;40
		CALL	RL03f0
;41
		MOVLW	B'00011000'
		MOVWF	WrkR0
		MOVLW	B'10000110'
		MOVWF	WrkR1
		MOVLW	B'01100001'
		MOVWF	WrkR2
		MOVLW	B'00011000'
		MOVWF	WrkR3
		CALL	Proc1

;42
		MOVLW	B'00010000'
		MOVWF	WrkR0
		MOVLW	B'00000100'
		MOVWF	WrkR1
		MOVLW	B'01000001'
		MOVWF	WrkR2
		MOVLW	B'00010000'
		MOVWF	WrkR3
		CALL	Proc1

;43
		MOVLW	B'00000000'
		MOVWF	WrkR0
		MOVWF	WrkR1
		MOVWF	WrkR2
		MOVWF	WrkR3
		MOVLW	.3
		CALL	Proc
;46
		MOVLW	B'10000000'
		MOVWF	WrkR1
		MOVWF	WrkR3
		CALL	Proc1
;47
		MOVLW	.61-.47
		MOVWF	Cycle
Fill10_47:
		CALL	RR10_32f1
		DECFSZ	Cycle,f
		GOTO	Fill10_47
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
R4Proc1:	
		MOVWF	WrkR4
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
RR_Reg5f1:
		BSF	STATUS,C
		RRF	WrkR5,f
		GOTO	Proc1
;--------------------------------------------------------------------
RL_Regs0_3F1:
		GOTO	RL03
		
;--------------------------------------------------------------------
RL_Reg0:
; shift left reg 0 for 2 bits
		CALL	RL00
RL00:		BSF	STATUS,C
		RLF	WrkR0,f
		GOTO	Proc1

;--------------------------------------------------------------------
RL_Regs0_1:
; shift left regs 0..1 for 2 bits
		CALL	RL01
RL01:		BSF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		GOTO	Proc1

;--------------------------------------------------------------------
RL_Regs0_2:
; shift left regs 0..2 for 2 bits
		CALL	RL02
RL02:		BSF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RLF	WrkR2,f
		GOTO	Proc1

;--------------------------------------------------------------------
RL_Regs0_3:
; shift left regs 0..3 for 2 bits
		CALL	RL03
RL03f1:
RL03:		BSF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RLF	WrkR2,f
		RLF	WrkR3,f
		GOTO	Proc1

;--------------------------------------------------------------------
RL03f0:		BCF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RLF	WrkR2,f
		RLF	WrkR3,f
		GOTO	Proc1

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

