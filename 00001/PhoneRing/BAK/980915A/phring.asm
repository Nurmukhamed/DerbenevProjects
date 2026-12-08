;--------------------------------------------------------
;Date: 14-Nov-1998 18:00 Rev. A
;----- Project 'Shared telephone line ring converter device' -----
; Freq=32768Hz


	TITLE	"Project 'Shared telephone line ring converter device'"
	LIST P=16F84

	INCLUDE	"PicReg.equ"
 	INCLUDE	"Ram.asm"
	INCLUDE	"Pins.asm"
	INCLUDE "Const.asm"

_ResetVector	set	00h
_IntVector	set	04h
TRUE	equ	1
FALSE	equ	0

DEBUG_MODE	set	FALSE
	ORG	_ResetVector

	GOTO	Start

	ORG	_IntVector
	goto    Interrupt


;--------------------- Main program ---------------------------------
Start:
		CALL	PowerOnInit
MainCycle:
		MOVLW	B'00000011'	; out: dd
		MOVWF	Port_A		

NoVoltage:
		MOVF	Port_B,w
		ANDLW	B'11100000'
		BTFSC	STATUS,Z
		GOTO	NoVoltage

; connect input line to output to check pick-up

		MOVLW	B'00000011'	; out: dd
		MOVWF	Port_A		
		MOVLW	B'00001010'	; out: +-
		MOVWF	Port_A
		NOP
		BTFSC	Port_B,_LineState
		GOTO	Skip0			; If >20V
		BTFSS	Port_B,_LineState1
		GOTO	Skip0			; If zero voltage
; Receiver is picked up, wait for hang-up
Check0:
		MOVLW	.100
		MOVWF	TimeCounter
		BCF	Flag,_DialingDetected
Check1:
		BTFSS	Port_B,_LineState
		BSF	Flag,_DialingDetected
		DECFSZ	TimeCounter,f
		GOTO	Check1

		BTFSC	Flag,_DialingDetected
		GOTO	Check0
		
Skip0:				
		MOVLW	B'00000011'	; out: dd
		MOVWF	Port_A		

; Check if Ring
RingCheck:
		BTFSS	Port_B,_RingPresent
		GOTO	Skip1
;-------- Ring Detected -------------------------
RingDetected:
		MOVLW	B'00000011'	; out: dd
		MOVWF	Port_A		

		MOVLW	B'00001010'	; out: +-
		BTFSS	Flag,_RingBit
		MOVLW	B'00000101'	; out: -+

		MOVWF	Port_A
		CALL	Delay1ms

		CALL	Delay1ms
		CALL	Delay1ms
		CALL	Delay1ms
		CALL	Delay1ms
		CALL	Delay1ms

		CALL	Delay1ms
		CALL	Delay1ms
		CALL	Delay1ms
		CALL	Delay1ms
		CALL	Delay1ms

		CALL	Delay1ms
		CALL	Delay1ms
;		CALL	Delay1ms

		BSF	Port_B,_RedLEDon
		CALL	Delay1ms
		BCF	Port_B,_RedLEDon

; inverse ring bit
		BTFSS	Flag,_RingBit
		GOTO	R0
		BCF	Flag,_RingBit
		GOTO	R1
R0:		BSF	Flag,_RingBit
R1:
		BTFSS	Port_B,_LineState
		GOTO	Check0       ; Receiver is picked up, wait for hang-up

		GOTO	RingCheck

Skip1:
		CALL	Delay10ms
		CALL	Delay10ms

		GOTO	MainCycle


;------------------------------------------------------------------
Delay10ms:
	CALL	Delay1ms
	CALL	Delay1ms
	CALL	Delay1ms
	CALL	Delay1ms
	CALL	Delay1ms
	CALL	Delay1ms
	CALL	Delay1ms
	CALL	Delay1ms
	CALL	Delay1ms
	CALL	Delay1ms
	RETURN

;------------------------------------------------------------------
Delay1ms:
	NOP		; .125ms
	NOP

	NOP
	NOP

	NOP
	NOP

	RETURN


;------------------------------------------------------------------
PowerOnInit:
;Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

;Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	Port_A
		CLRF	Port_B
		CLRF	RAMportA
		CLRF	RAMportB
		RETURN

;------------------------------------------------------------------
Interrupt:
		RETFIE

		END

