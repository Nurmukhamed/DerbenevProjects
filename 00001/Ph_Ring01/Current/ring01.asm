; Date: 09-Dec-2000 Rev. A
;------------------- Project 'Telephone Ring' --------------------

#include <p16F84.inc>		; processor specific variable definitions

	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC

;		TITLE	""
		LIST P=16F84

;		INCLUDE	"PicReg.equ"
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
		CALL	Init
;--------------------------------------------------------------------
MainLoop:
		CALL	Sound
		GOTO	MainLoop

;--------------------------------------------------------------------
Sound:
; Phone Sound
_P01		EQU	.55
_L01		EQU	.60
_P02		EQU	.90
_L02		EQU	.50

op8:            movlw           _P01             ;telephone
                movwf           temp3           ;pitch
                movlw           _L01             ;
                movwf           Length          ;lenth timer
siren8
		BCF	RAMportA,_SpkOut0   ;beeper on
		BSF	RAMportA,_SpkOut1   ;beeper on
		MOVF	RAMportA,w
		MOVWF	PORTA
                call            pit             ;variable pitch

		BTFSS	PORTB,_PowerGood
		GOTO	SoundExit

		BSF	RAMportA,_SpkOut0   ;beeper on
		BCF	RAMportA,_SpkOut1   ;beeper on
		MOVF	RAMportA,w
		MOVWF	PORTA
                call            pit             ;variable pitch
                decfsz          Length,f     ;
                goto            siren8          ;

                movlw           _P02             ;
                movwf           temp3           ;pitch preset to 25
                movlw           _L02             ;reset lenth timer
                movwf           Length          ;
siren9
		BCF	RAMportA,_SpkOut0   ;beeper on
		BSF	RAMportA,_SpkOut1   ;beeper on
		MOVF	RAMportA,w
		MOVWF	PORTA
                call            pit             ;variable pitch

		BTFSS	PORTB,_PowerGood
		GOTO	SoundExit

		BSF	RAMportA,_SpkOut0   ;beeper on
		BCF	RAMportA,_SpkOut1   ;beeper on
		MOVF	RAMportA,w
		MOVWF	PORTA
                call            pit             ;variable pitch
                decfsz          Length,f     ;
                goto            siren9          ;

SoundExit:
		BCF	RAMportA,_SpkOut0   ;beeper off
		BCF	RAMportA,_SpkOut1   ;beeper off
		MOVF	RAMportA,w
		MOVWF	PORTA

                goto            op8             ;
;--------------------------------------------------------------------
#if 0
op2:            bsf             Flags,0        ;medium sweep
                movlw           .10              ;
                movwf           temp3           ;pitch preset to 25
siren2          bsf             PORTA,_SpkOut   ;beeper on
                call            pit             ;variable pitch
                bcf             PORTA,_SpkOut   ;beeper off
                call            pit             ;variable pitch
                goto            var2            ;
;--------------------------------------------------------------------
var2            btfsc           Flags,0        ;test if sweep up or down
                goto            re2             ;
                decfsz          temp3,f
                goto            siren2          ;
                bsf             Flags,0        ;
                incf            temp3,f
                goto            siren2          ;
re2             incf            temp3,f
                movlw           D'150'
                subwf           temp3,w         ;
                btfsc           STATUS,C  ;set if pos
                bcf             Flags,0        ;
                goto            siren2          ;
		RETURN
#endif

;--------------------------------------------------------------------
pit             movf            temp3,w         ;
                movwf           temp4           ;
g               clrwdt                          ;kick dog
                decfsz          temp4,f
                goto            g               ;
                retlw           0               ;
;--------------------------------------------------------------------


#if 0
		MOVLW	0xFF
		MOVWF	DelayH
		MOVLW	0xFF
		MOVWF	DelayG

Sound_A:
Sound_B:
		MOVLW	0xF0
		MOVWF	DelayL
Sound_C:
		MOVLW	(1<<_SpkOut)
		XORWF	RAMportA,f
		MOVF	RAMportA,w
		MOVWF	PORTA
		CALL	Delay00
		DECFSZ	DelayL,f
		GOTO	Sound_C

;
		MOVLW	0xD0
		MOVWF	DelayL
Sound_C1:
		MOVLW	(1<<_SpkOut)
		XORWF	RAMportA,f
		MOVF	RAMportA,w
		MOVWF	PORTA
		CALL	Delay01
		DECFSZ	DelayL,f
		GOTO	Sound_C1
; delay
		MOVLW	0xFF
		MOVWF	CountL
Sound_BD:
		GOTO	$+1
		GOTO	$+1
		DECFSZ	CountL,f
		GOTO	Sound_BD
		GOTO	Sound_A
#endif
;--------------------------------------------------------------------
Delay00:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		RETURN

;--------------------------------------------------------------------
Delay01:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		RETURN

;--------------------------------------------------------------------
Init:
		CLRF	RAMportA
		RETURN

;----------------- Initialization on power-on -------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A1
		MOVWF	PORTA	;TRISA		; Set data direction for PORTA
		MOVLW	_Init_B1
		MOVWF	PORTB	;TRISB		; Set data direction for PORTB
		BCF	STATUS,RP0
		CLRF	PORTA		; turn off everything
		CLRF	PORTB		;
		RETURN

		END

