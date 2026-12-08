; Date: 
;------- Project '' -------
; Status: 

#define CLOCK	D'4000000'
#define	PIC12F629	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=12F629
#include <p12f629.inc>        ; processor specific variable definitions
	__CONFIG  _CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _INTRC_OSC_NOCLKOUT & _MCLRE_OFF

#include		"ram.asm"
#include		"pins.asm"
#include		 "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit

                        CALL    ActLEDoff
;--------------------------------------------------------------------
MainCycle:
#if 0
			CLRWDT
                        CALL    InputCheck
                        BZ      MainCycle1
                        CALL    ActLEDoff
			GOTO	MainCycle
MainCycle1:     
                        CALL    ActLEDon
			GOTO	MainCycle
#endif
;--------------------------------------------------------------------
WaitHighLevel:
                        CLRWDT
                        CALL    InputCheck
                        BNZ     WaitLowLevel
                        GOTO    WaitHighLevel
;--------------------------------------------------------------------
WaitLowLevel:
                        CLRWDT
                        CALL    InputCheck
                        BZ      GenPulse
                        GOTO    WaitLowLevel
;--------------------------------------------------------------------
GenPulse:
                        CALL    EnableOut
                        CALL    Delay200ms
                        CALL    DisableOut
                        CALL    Delay50ms
                        CALL    EnableOut
                        CALL    Delay200ms
                        CALL    DisableOut

                        GOTO    WaitHighLevel

;--------------------------------------------------------------------
Delay200ms:
                        CALL    ClearElapsedTime
                        CALL    Set200msTimeout
Delay200ms01:
                        CLRWDT
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BNZ     Delay200ms01
                        RETURN
;--------------------------------------------------------------------
Delay50ms:
                        CALL    ClearElapsedTime
                        CALL    Set50msTimeout
Delay50ms01:
                        CLRWDT
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BNZ     Delay50ms01
                        RETURN

;--------------------------------------------------------------------
EnableOut:
                        CALL    ActLEDon
                        BCF     RAM_GPIO,_OUTPUT
                        MOVF    RAM_GPIO,w
                        MOVWF   GPIO
                        RETURN

;--------------------------------------------------------------------
DisableOut:
                        CALL    ActLEDoff
                        BSF     RAM_GPIO,_OUTPUT
                        MOVF    RAM_GPIO,w
                        MOVWF   GPIO
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if LOW (relay on)
InputCheck:
                        BSF     STATUS,Z
                        BTFSS   GPIO,_INPUT
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
ActLEDon:
                        BSF     RAM_GPIO,_ActLED
                        MOVF    RAM_GPIO,w
                        MOVWF   GPIO
                        RETURN

;--------------------------------------------------------------------
ActLEDoff:
                        BCF     RAM_GPIO,_ActLED
                        MOVF    RAM_GPIO,w
                        MOVWF   GPIO
                        RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
PowerOnInit:
#if PIC12F629
			MOVLW	0x00
			MOVWF	RAM_GPIO
			MOVWF	GPIO

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0

			MOVLW	_Init_GPIO
			MOVWF	GPIO	;TRISIO		; Set data direction for GPIO
			BCF	STATUS,RP0
; set interrupt values
;			BCF	INTCON,GIE
			CLRWDT
                        CLRF    INTCON
;			BSF	STATUS,RP0
;			MOVLW	(1<<NOT_GPPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<T0SE)
;			MOVWF	OPTION_REG & 0x7F	; OPTION_REG
;			BCF	STATUS,RP0
			RETURN
#endif
;--------------------------------------------------------------------
#include		 "timeout.asm"

			END
