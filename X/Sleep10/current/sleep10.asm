 ; Date: 2010-0902
;------- Project 'Sleep10' -------
; Status: 

#define CLOCK	D'4000000' ; (INTRC is the only option for PIC10F200)
#define	PIC10F200	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=10F200
#include <p10f200.inc>        ; processor specific variable definitions

	__CONFIG  _CP_OFF & _WDT_OFF & _MCLRE_OFF

#include		"ram.asm"
;#include		"pins.asm"
;#include		"const.asm"

			ORG	0000h

			GOTO	Start		; 0000

;--------------------------------------------------------------------
_ChecksumValue		EQU	0x55AA
Start:
			CALL	PowerOnInit
			CALL	RestoreRegs
			CALL	PowerupDelay

;	BTFSC	STATUS,GPWUF	; =1 if Wake-up from Sleep on pin change
;	GOTO	CriticalError
; verify checksum
			MOVLW	HIGH	_ChecksumValue
			SUBWF	ChecksumValueH,w
			BTFSS	STATUS,Z
			GOTO	ChecksumError
			MOVLW	LOW	_ChecksumValue
			SUBWF	ChecksumValueL,w
			BTFSS	STATUS,Z
			GOTO	ChecksumError
; checksum OK
			GOTO	NextState
ChecksumError:
			MOVLW	HIGH _ChecksumValue
			MOVWF	ChecksumValueH
			MOVLW	LOW _ChecksumValue
			MOVWF	ChecksumValueL

			CALL	Delay40ms

			CLRF	Counter
			CALL	SetZZ
			GOTO	GoToSleep
#if 0	; TEST ONLY
	CALL	Set0Z
	SLEEP
; 
; verify if we wake-up from sleep on pin change
			MOVLW	0xF0
			ANDWF	STATUS,w
			MOVWF	temp
			MOVLW	B'10010000'	; wake-up from sleep on pin change
			SUBWF	temp,W
			BTFSC	STATUS,Z
			GOTO	NextState

			MOVLW	B'00110000'	; power-on reset
			SUBWF	temp,W
			BTFSC	STATUS,Z
			GOTO	POR_Reset
; other type of reset
			BSF	STATUS,NOT_TO
			GOTO	POR_Reset
#endif

;--------------------------------------------------------------------
CriticalError:
			MOVLW	(1<<GP1)|(1<<GP3)
			TRIS	GPIO	; Set data direction for GPIO
CriticalErrorLoop:
			CLRWDT
			BCF	GPIO,GP0
			CALL	Delay40ms

			BSF	GPIO,GP0
			CALL	Delay40ms
			GOTO	CriticalErrorLoop


;--------------------------------------------------------------------
RestoreRegs:
			MOVLW	0x00
			SUBWF	Counter,w
			BTFSS	STATUS,Z
			GOTO	RestoreRegs1
			GOTO	SetZZ
RestoreRegs1:
			MOVLW	0x01
			SUBWF	Counter,w
			BTFSS	STATUS,Z
			GOTO	RestoreRegs2
			GOTO	Set0Z
RestoreRegs2:
			MOVLW	0x02
			SUBWF	Counter,w
			BTFSS	STATUS,Z
			GOTO	RestoreRegs3
			GOTO	Set00
RestoreRegs3:
			CLRF	Counter
			GOTO	SetZZ
#if 0
;--------------------------------------------------------------------
MainLoop:
			CLRWDT
			BSF	RAM_GPIO,GP0
			BSF	RAM_GPIO,GP1
			BSF	RAM_GPIO,GP2
			MOVF	RAM_GPIO,w
			MOVWF	GPIO

			BCF	RAM_GPIO,GP0
			BCF	RAM_GPIO,GP1
			BCF	RAM_GPIO,GP2
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			GOTO	MainLoop
#endif
;--------------------------------------------------------------------
NextState:
#if 0	; test
			MOVF	GPIO,w
			MOVWF	temp
			BTFSS	temp,GP3
			BCF	GPIO,GP0
			BTFSC	temp,GP3
			BSF	GPIO,GP0
			GOTO	GoToSleep
#endif
#if 0
; check input #2 (on GP3):
; 1>0 or 0-0
			MOVF	GPIO,w
			MOVWF	temp
			BTFSC	temp,GP3
			GOTO	NextStateA0
; change 1>0 or 0-0 detected on input #2
			CALL	SetZ0
			GOTO	GoToSleep
NextStateA0:
#endif
; check input #1 (on GP1):
; 0>1
			BTFSC	InputState,GP1
			GOTO	NextStateC1
			MOVF	GPIO,w
			MOVWF	temp
			BTFSS	temp,GP1
			GOTO	NextStateC1
; change 0>1 detected on input #0
; change state to next
			MOVLW	0x00
			SUBWF	Counter,w
			BTFSS	STATUS,Z
			GOTO	NextState1
			CALL	Set0Z
			GOTO	GoToSleep
NextState1:
			MOVLW	0x01
			SUBWF	Counter,w
			BTFSS	STATUS,Z
			GOTO	NextState2
			CALL	Set00
			GOTO	GoToSleep
NextState2:
			MOVLW	0x02
			SUBWF	Counter,w
			BTFSS	STATUS,Z
			GOTO	NextState3
			CALL	SetZZ
			GOTO	GoToSleep
NextState3:
; incorrect counter value - clear it
			CALL	SetZZ
			GOTO	GoToSleep
NextStateC1:
			GOTO	GoToSleep
GoToSleep:
			MOVF	GPIO,w		; read port before sleep (need to prevent immediate wakeup)	
			MOVWF	InputState
			SLEEP
;			GOTO	MainLoop

;--------------------------------------------------------------------
POR_Reset:
			CALL	Delay40ms
			CALL	SetZZ
			GOTO	GoToSleep

;--------------------------------------------------------------------
; SUB
SetZZ:
			MOVLW	(1<<GP0)|(1<<GP1)|(1<<GP2)|(1<<GP3)	;_Init_GPIO
			TRIS	GPIO	; Set data direction for GPIO
			MOVLW	0x00
			MOVWF	Counter
			RETLW	0x00
;--------------------------------------------------------------------
; SUB
Set0Z:
			BCF	RAM_GPIO,GP2
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			MOVLW	(1<<GP0)|(1<<GP1)|(1<<GP3)	;_Init_GPIO
			TRIS	GPIO	; Set data direction for GPIO
			MOVLW	0x01
			MOVWF	Counter
			RETLW	0x00

;--------------------------------------------------------------------
; SUB
SetZ0:
			
			BCF	RAM_GPIO,GP0
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			MOVLW	(1<<GP1)|(1<<GP2)|(1<<GP3)	;_Init_GPIO
			TRIS	GPIO	; Set data direction for GPIO
			MOVLW	0x01
			MOVWF	Counter
			RETLW	0x00
;--------------------------------------------------------------------
; SUB
Set00:
			
			BCF	RAM_GPIO,GP0
			BCF	RAM_GPIO,GP2
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			MOVLW	(1<<GP1)|(1<<GP3)	;_Init_GPIO
			TRIS	GPIO	; Set data direction for GPIO
			MOVLW	0x02
			MOVWF	Counter
			RETLW	0x00
			
;--------------------------------------------------------------------
PowerupDelay:
			MOVLW	D'100'
			MOVWF	DelayValue2
PowerupDelay1:
			CLRWDT
			NOP
			NOP
			NOP
			NOP
			NOP
			DECF	DelayValue2,f
			BTFSS	STATUS,Z
			GOTO	PowerupDelay1	; *10 cmd
			RETLW	0x00
;--------------------------------------------------------------------
Delay40ms:
			MOVLW	D'39'
			MOVWF	DelayValue1

Delay40msLoop1:
			MOVLW	D'100'
			MOVWF	DelayValue2

Delay40msLoop2:
			CLRWDT
			NOP
			NOP
			NOP
			NOP
			NOP
			DECF	DelayValue2,f
			BTFSS	STATUS,Z
			GOTO	Delay40msLoop2	; *10 cmd

			DECF	DelayValue1,f
			BTFSS	STATUS,Z
			GOTO	Delay40msLoop1	;

			RETLW	0x00

;--------------------------------------------------------------------
PowerOnInit:
#if PIC10F200
; enable wakeup on pin change for GP0,GP1,GP3
; disable T0CKI (set T0CS=0)
; enable wake-up on pin change (NOT_GPWU=0)
; enable pull-ups
			MOVLW	(1<<NOT_GPPU)
			OPTION
; initialize GP2 as IO
			MOVLW	0x00
			MOVWF	OSCCAL

; disable comparator (PIC10F204/206 only)
;			MOVLW	0x00
;			MOVWF	CMCON0

;			MOVLW	0x00	;_Init_GPIO
;			TRIS	GPIO	; Set data direction for GPIO

#endif
			RETLW	0x00

			END
