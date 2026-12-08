; Date: 
;------- Project '' -------
; Status: 

#define CLOCK	D'4000000'
#define	PIC12F683	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=12F683
#include <p12f683.inc>        ; processor specific variable definitions
	__CONFIG  _CP_OFF & _WDT_ON & _BOREN_OFF & _PWRTE_ON & _INTOSCIO & _MCLRE_OFF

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
#include		 "adc.asm"
#include		 "pwm.asm"

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	ADC_Init
			CALL	PWM_Init

; TEST
			MOVLW	0x80
			MOVWF	PWM_Level
			CALL	UpdatePWM
;--------------------------------------------------------------------
MainCycle:
			CLRWDT

;			CALL	StatusLED_Off
			CALL	ADC_Get
#if 1

			MOVF	ADC_ResultH,w
			SUBWF	PWM_Level,w
			BTFSC	STATUS,Z
			GOTO	MainCycleSkip
; update PWM only on change
			MOVF	ADC_ResultH,w
			MOVWF	PWM_Level
			CALL	UpdatePWM
MainCycleSkip:
#endif
			CALL	StatusLED_On
			CALL	StatusLED_Off
			
			GOTO	MainCycle

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON

			RETFIE

;--------------------------------------------------------------------
StatusLED_On:
			BSF	RAM_GPIO,_StatusLED
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			RETURN
;--------------------------------------------------------------------
StatusLED_Off:
			BCF	RAM_GPIO,_StatusLED
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			RETURN
;--------------------------------------------------------------------
PowerOnInit:
#if PIC12F683
			BANKSEL	GPIO
			CLRF	GPIO
			MOVLW	B'00000111'	; comparators OFF
			MOVWF	CMCON0
			BANKSEL	ANSEL

	MOVLW	B'01110001'	; ADC Frc clock, 
	MOVWF	ANSEL		; and GP0 as analog
			
			CLRF	STATUS	; select bank 0

			MOVLW	0x00
			MOVWF	RAM_GPIO
			MOVWF	GPIO

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0

			MOVLW	_Init_GPIO
			MOVWF	GPIO	;TRISIO		; Set data direction for GPIO
			BCF	STATUS,RP0
; set interrupt values
			BCF	INTCON,GIE
			CLRWDT
#if 0
			BSF	STATUS,RP0
			MOVLW	(1<<NOT_GPPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<T0SE)
			MOVWF	OPTION_REG & 0x7F	; OPTION_REG
			BCF	STATUS,RP0
#endif
			RETURN
#endif

			END
