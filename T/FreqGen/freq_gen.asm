; Date: 16-Feb-2000 Rev. A
;------------------- Project 'Clock software divider' --------------------
; Generates 400Hz or 600Hz complementary outputs depending on switch
; Added enable signal check
; 9216 KHz resonator
; Status:

#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_ON & _WDT_OFF & _PWRTE_ON & _HS_OSC

#define DEBUG 1
;		TITLE	""
		LIST P=16F84

		INCLUDE	"PicReg.equ"
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
		GOTO	Start		; 0004

Start:
		CALL	PowerOnInit
Begin:
;--------------------------------------------------------------------
Gen400Hz:
; check button (select 400 or 600Hz output)
		BTFSC	PORTA,_ModeButton	; 1
		GOTO	Gen600Hz		; 1 if skipped
; generate 400Hz output frequency
		CALL	Delay2866	; 2880 -(nn=10)=2870
		BTFSS	PORTA,_EnableButton
		CALL	DisabledState
		BTFSS	PORTB,_EnableButton1
		CALL	DisabledState

		MOVF	RAMportA,w		; 1
		BCF	RAMportA,_Out400	; 1
		BSF	RAMportA,_Out400C	; 1
	NOP
;		BCF	RAMportA,_ModeLED	; 1   turn the LED off
		MOVF	RAMportA,w		; 1
		MOVWF	PORTA			; 1

#if 0
		GOTO	$+1			; 2
		GOTO	$+1			; 2
#else
		INCF	FlashCounter,f
		BTFSS	FlashCounter,5
		BCF	RAMportA,_ModeLED	; 1   turn the LED off
		BTFSC	FlashCounter,5
		BSF	RAMportA,_ModeLED	; 1   turn the LED on
		
#endif
		
		CALL	Delay2866	; 2880 -nn
		BTFSS	PORTA,_EnableButton
		CALL	DisabledState
		BTFSS	PORTB,_EnableButton1
		CALL	DisabledState

		MOVF	RAMportA,w		; 1
		BSF	RAMportA,_Out400	; 1
		BCF	RAMportA,_Out400C	; 1
;	NOP
;		BCF	RAMportA,_ModeLED	; 1   turn the LED off
		MOVF	RAMportA,w		; 1
		MOVWF	PORTA			; 1

		GOTO	Gen400Hz		; 2

;--------------------------------------------------------------------
Gen600Hz:
; check button (select 400 or 600Hz output)
		BTFSS	PORTA,_ModeButton	; 1
		GOTO	Gen400Hz		; 1 if skipped
; generate 600Hz output frequency
		CALL	Delay1906	; 1920 -(nn=10)=1910
		BTFSS	PORTA,_EnableButton
		CALL	DisabledState
		BTFSS	PORTB,_EnableButton1
		CALL	DisabledState

		MOVF	RAMportA,w		; 1
		BCF	RAMportA,_Out600	; 1
		BSF	RAMportA,_Out600C	; 1
	NOP
;		BSF	RAMportA,_ModeLED	; 1   turn the LED on
		MOVF	RAMportA,w		; 1
		MOVWF	PORTA			; 1

#if 0
		GOTO	$+1			; 2
		GOTO	$+1			; 2
#else
		INCF	FlashCounter,f
		BTFSS	FlashCounter,4
		BCF	RAMportA,_ModeLED	; 1   turn the LED off
		BTFSC	FlashCounter,4
		BSF	RAMportA,_ModeLED	; 1   turn the LED on
		
#endif
		
		CALL	Delay1906	; 1920 -nn
		BTFSS	PORTA,_EnableButton
		CALL	DisabledState
		BTFSS	PORTB,_EnableButton1
		CALL	DisabledState

		MOVF	RAMportA,w		; 1
		BSF	RAMportA,_Out600	; 1
		BCF	RAMportA,_Out600C	; 1
;		BSF	RAMportA,_ModeLED	; 1   turn the LED on
		MOVF	RAMportA,w		; 1
		MOVWF	PORTA			; 1

		GOTO	Gen600Hz		; 2

;--------------------------------------------------------------------
; for 400Hz half of the period
Delay2866:
		MOVLW	.238			; 1	; 238*12=2856 
		MOVWF	DelayCounter		; 1
Dly2866:
		GOTO	$+1			; 2
		GOTO	$+1			; 2
		GOTO	$+1			; 2
		GOTO	$+1			; 2
#if !DEBUG
		CLRWDT				; 1
#else
		NOP
#endif
		DECFSZ	DelayCounter,f		; 1
		GOTO	Dly2866			; 2 - 12 total
		NOP

		GOTO	$+1			; 2
		GOTO	$+1			; 2
;		GOTO	$+1			; 2
;		GOTO	$+1			; 2
		RETURN

;--------------------------------------------------------------------
; for 600Hz half of the period
Delay1906:
		MOVLW	.190			; 1	; 190*10=1900
		MOVWF	DelayCounter		; 1
Dly1906:
		GOTO	$+1			; 2
		GOTO	$+1			; 2
		GOTO	$+1			; 2
#if !DEBUG
		CLRWDT				; 1
#else
		NOP
#endif
		DECFSZ	DelayCounter,f		; 1
		GOTO	Dly1906			; 2 - 10 total
		NOP

;		GOTO	$+1			; 2
;		GOTO	$+1			; 2
		RETURN

;--------------------------------------------------------------------
DisabledState:
#if _Out400 != _Out600
		BSF	RAMportA,_Out400	; 1
		BSF	RAMportA,_Out400C	; 1
#endif
		BSF	RAMportA,_Out600	; 1
		BSF	RAMportA,_Out600C	; 1
		BSF	RAMportA,_ModeLED	; 1   turn the LED on
		MOVF	RAMportA,w		; 1
		MOVWF	PORTA			; 1
DisabledState1:
		BTFSS	PORTA,_EnableButton
		GOTO	DisabledState1
		BTFSS	PORTB,_EnableButton1
		GOTO	DisabledState1
		RETURN				; 2

;----------------- Initialization on power-on -------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	RAMportA
		CLRF	Port_A		; turn off everything
		CLRF	Port_B		;
		RETURN

		END

