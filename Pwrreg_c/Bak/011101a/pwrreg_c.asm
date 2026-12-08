; Date: 31-Oct-2001 Rev. A
; <PWRREG_C Project>
;--------- Project '7-channel controlled power regulator' ---------
; Status: initial

; Schematics: N/A

#define CLOCK	D'8000000'

#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC

;		TITLE	""
		LIST P=16F84

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
		GOTO	IntHandle	; 0004
;--------------------------------------------------------------------
IntHandle:
		CLRF	INTCON
		RETFIE

;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit
Process:
; turn off outputs
		MOVLW	((1<<_OUT0)|(1<<_OUT1)|(1<<_OUT2)|(1<<_OUT3)|(1<<_OUT4)|(1<<_OUT5)|(1<<_OUT6))^0xFF
		ANDWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	PORTB
; wait for zero crossing voltage to begin
WaitForZeroToBegin:
		BTFSC	PORTA,_ZeroDet
		GOTO	WaitForZeroToBegin
ProcessInit:
; initialize pwm counter
		MOVLW	0x01
		MOVWF	PowerLevelCounter

; wait for zero crossing voltage to finish
WaitForZeroToFinish:
		BTFSS	PORTA,_ZeroDet
		GOTO	WaitForZeroToFinish

ProcessDo:
; Process channel 0
		BCF	RAMportB,_OUT0
		MOVF	PowerLevel0,w
		SUBWF	PowerLevelCounter,w
		BTFSC	STATUS,C
		BSF	RAMportB,_OUT0
; Process channel 1
		BCF	RAMportB,_OUT1
		MOVF	PowerLevel1,w
		SUBWF	PowerLevelCounter,w
		BTFSC	STATUS,C
		BSF	RAMportB,_OUT1
; Process channel 2
		BCF	RAMportB,_OUT2
		MOVF	PowerLevel2,w
		SUBWF	PowerLevelCounter,w
		BTFSC	STATUS,C
		BSF	RAMportB,_OUT2
; Process channel 3
		BCF	RAMportB,_OUT3
		MOVF	PowerLevel3,w
		SUBWF	PowerLevelCounter,w
		BTFSC	STATUS,C
		BSF	RAMportB,_OUT3
; Process channel 4
		BCF	RAMportB,_OUT4
		MOVF	PowerLevel4,w
		SUBWF	PowerLevelCounter,w
		BTFSC	STATUS,C
		BSF	RAMportB,_OUT4
; Process channel 5
		BCF	RAMportB,_OUT5
		MOVF	PowerLevel5,w
		SUBWF	PowerLevelCounter,w
		BTFSC	STATUS,C
		BSF	RAMportB,_OUT5
; Process channel 6
		BCF	RAMportB,_OUT6
		MOVF	PowerLevel6,w
		SUBWF	PowerLevelCounter,w
		BTFSC	STATUS,C
		BSF	RAMportB,_OUT6
; Update outputs
		MOVF	RAMportB,w
		MOVWF	PORTB

		CLRWDT
; Increment PWM counter
		INCF	PowerLevelCounter,f
		MOVLW	_MaxPWM_Value
		SUBWF	PowerLevelCounter,w
		MOVLW	_MaxPWM_Value
		BTFSC	STATUS,Z
		MOVWF	PowerLevelCounter
; Check for zero crossing voltage
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit
		BTFSS	PORTA,_ZeroDet
		GOTO	ProcessInit

		GOTO	ProcessDo

;--------------------------------------------------------------------
GetTimingValue:
		MOVWF	Offset
		SUBLW	.100
		MOVWF	Offset
		
		MOVF	Offset,w		; check for range
		SUBLW	TimingTableEnd-TimingTable-1
		BTFSS	STATUS,C
		GOTO	GetTimingVAlueError		;C=0 if (-)

		MOVLW	LOW TimingTable		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH TimingTable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
GetTimingVAlueError:
		RETLW	0x01
; Values in 40ms intervals
TimingTable:
		RETLW	.1
		RETLW	.16
		RETLW	.23
		RETLW	.28
		RETLW	.32
		RETLW	.36
		RETLW	.39
		RETLW	.43
		RETLW	.46
		RETLW	.48
		RETLW	.51

		RETLW	.54
		RETLW	.56
		RETLW	.59
		RETLW	.61
		RETLW	.63
		RETLW	.65
		RETLW	.68
		RETLW	.70
		RETLW	.72
		RETLW	.74

		RETLW	.76
		RETLW	.78
		RETLW	.80
		RETLW	.81
		RETLW	.83
		RETLW	.85
		RETLW	.87
		RETLW	.89
		RETLW	.91
		RETLW	.92

		RETLW	.94
		RETLW	.96
		RETLW	.97
		RETLW	.99
		RETLW	.101
		RETLW	.102
		RETLW	.104
		RETLW	.106
		RETLW	.107
		RETLW	.109

		RETLW	.111
		RETLW	.112
		RETLW	.114
		RETLW	.115
		RETLW	.117
		RETLW	.119
		RETLW	.120
		RETLW	.122
		RETLW	.123
		RETLW	.125
		RETLW	.127

		RETLW	.128
		RETLW	.130
		RETLW	.131
		RETLW	.133
		RETLW	.135
		RETLW	.136
		RETLW	.138
		RETLW	.139
		RETLW	.141
		RETLW	.143

		RETLW	.144
		RETLW	.146
		RETLW	.148
		RETLW	.149
		RETLW	.151
		RETLW	.153
		RETLW	.154
		RETLW	.156
		RETLW	.158
		RETLW	.159

		RETLW	.161
		RETLW	.163
		RETLW	.165
		RETLW	.167
		RETLW	.169
		RETLW	.170
		RETLW	.172
		RETLW	.174
		RETLW	.176
		RETLW	.178

		RETLW	.180
		RETLW	.182
		RETLW	.185
		RETLW	.187
		RETLW	.189
		RETLW	.191
		RETLW	.194
		RETLW	.196
		RETLW	.199
		RETLW	.202

		RETLW	.204
		RETLW	.207
		RETLW	.211
		RETLW	.214
		RETLW	.218
		RETLW	.222
		RETLW	.227
		RETLW	.234
_MaxPWM_Value	EQU	.250
		RETLW	_MaxPWM_Value
TimingTableEnd:

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
		MOVWF	RAMportAtemp
		MOVF	RAMportA,w
		MOVWF	PORTA
		MOVF	RAMportAtemp,w
		RETURN

;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
		MOVWF	RAMportBtemp
		MOVF	RAMportB,w
		MOVWF	PORTB
		MOVF	RAMportBtemp,w
		RETURN

;--------------------------------------------------------------------
PowerOnInit:
		CLRF	PORTA		; turn off everything
		CLRF	PORTB		;

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	PORTA	; TRISA		;Set data direction for Port_A
		MOVLW	_Init_B
		MOVWF	PORTB	; TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	RAMportA
		CLRF	RAMportA

		RETURN

;--------------------------------------------------------------------
		END

