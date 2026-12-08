; Date: 2014-0120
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

;--------------------------------------------------------------------
MainCycle:
			CLRWDT

			CALL	ADC_Get
#if 1

			MOVF	ADC_ResultL,w
			SUBWF	ADC_ResultL_Prev,w
			BTFSS	STATUS,Z
			GOTO	MainCycle01	; continue
			MOVF	ADC_ResultH,w
			SUBWF	ADC_ResultH_Prev,w
			BTFSC	STATUS,Z
			GOTO	MainCycleSkip	; skip if the same ADC data
MainCycle01:
; update PWM only on change	
			CALL	CalculatePWM_Level

			CALL	UpdatePWM

			MOVF	ADC_ResultH,w
			MOVWF	ADC_ResultH_Prev
			MOVF	ADC_ResultL,w
			MOVWF	ADC_ResultL_Prev
MainCycleSkip:
#endif

			CALL	StatusLED_On
			CALL	StatusLED_Off
			
			GOTO	MainCycle

;--------------------------------------------------------------------
#if 0
Compare:
; Compare higher bytes
			MOVF	TimeoutH,W		;
			SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
Cmpr_notz:
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
; If ElapsedTime>Timeout Value then we're here
;Timeout:
			RETLW	0x00
TE_Exit:
			RETLW	0x01			; Timeout hasn't been reached
#endif

;--------------------------------------------------------------------
; in: ACD_ResultH, ADC_ResultL
; out: PWM_Level
CalculatePWM_Level:
_LowBorder	EQU	D'270'
_HighBorder	EQU	D'315'

			MOVF	ADC_ResultH,w
			MOVWF	ResultH
			MOVF	ADC_ResultL,w
			MOVWF	ResultL
; check low border
; Compare higher bytes
			MOVLW	HIGH	_LowBorder
			SUBWF	ResultH,w		;
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz01
; Compare lower bytes
			MOVLW	LOW	_LowBorder		;
			SUBWF	ResultL,w		;
Cmpr_notz01:
			BTFSS	STATUS,C		;C=0 of (-) ADC_DataL<_LowBorder
			GOTO	TE_Exit01
; If ADC_Result>_LowBorder Value then we're here
; check high border
; Compare higher bytes
			MOVF	ResultH,W		;
			SUBLW	HIGH _HighBorder		;W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz02
; Compare lower bytes
			MOVF	ResultL,W		;
			SUBLW	LOW _HighBorder		;W:=ElapsedTimeL-nn
Cmpr_notz02:
			BTFSS	STATUS,C		;C=0 of (-) _HighBorder ElapsedTimeL<ADC_Result
			GOTO	TE_Exit02
; Result<=_HighBorder
			GOTO	CalculatePWM_LevelNxt
TE_Exit02:
; ADC_Result>_HighBorder
			MOVLW	HIGH	_HighBorder
			MOVWF	ResultH
			MOVLW	Low	_HighBorder
			MOVWF	ResultL
			GOTO	CalculatePWM_LevelNxt
TE_Exit01:
; ADC_Result<_LowBorder
			MOVLW	HIGH	_LowBorder
			MOVWF	ResultH
			MOVLW	LOW	_LowBorder
			MOVWF	ResultL
			GOTO	CalculatePWM_LevelNxt
CalculatePWM_LevelNxt:
			MOVLW	High	_LowBorder
			SUBWF	ResultH,f
			MOVLW	LOW	_LowBorder
			SUBWF	ResultL,f
			BTFSS	STATUS,C
			DECF	ResultH,f
; 
; check range
			MOVF	ResultH,f
			BTFSS	STATUS,Z
			GOTO	CriticalErrorTest

			MOVF	ResultL,w
			CALL	GetPWM_ValueFromTable
			MOVWF	PWM_Level
			RETURN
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
CriticalErrorTest:
			CALL	StatusLED_On
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	StatusLED_Off
			CALL	Delay10ms
			CALL	Delay10ms
			GOTO	CriticalError

;--------------------------------------------------------------------
CriticalError:
			CALL	StatusLED_On
			CALL	Delay100ms
			CALL	StatusLED_Off
			CALL	Delay100ms
			GOTO	CriticalError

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

#if $>0x600 
	ERROR "Wrong table location"
#endif

;--------------------------------------------------------------------
; for PIC16 family

;--------------------------------------------------------------------
; Fixed Timing: 14 cycles (Not incl. CALL)
GetPWM_ValueFromTable:
			MOVWF	Temp
			MOVLW	(Table1_End-Table1)	;_NumberOfStates
			SUBWF	Temp,w			; W:=State-n
			BTFSC	STATUS,C
			GOTO	BranchError		; C=0 if (-)
			MOVF	Temp,w
			MOVWF	Offset

			MOVLW	LOW Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL

BranchError:
			GOTO	CriticalError

;_NumberOfStates      EQU     (Table1_End-Table1)

	ORG	0x600
;--------------------------------------------------------------------
Table1:
; ADC data to PWM conversion table
;		PWM	; ADC
	RETLW	D'217'	; 270
	RETLW	D'213'	; 271
	RETLW	D'209'	; 272
	RETLW	D'205'	; 273
	RETLW	D'201'	; 274
	RETLW	D'197'	; 275
	RETLW	D'193'	; 276
	RETLW	D'189'	; 277
	RETLW	D'185'	; 278
	RETLW	D'181'	; 279
	RETLW	D'177'	; 280
	RETLW	D'173'	; 281
	RETLW	D'169'	; 282
	RETLW	D'165'	; 283
	RETLW	D'161'	; 284
	RETLW	D'157'	; 285
	RETLW	D'153'	; 286
	RETLW	D'149'	; 287
	RETLW	D'145'	; 288
	RETLW	D'141'	; 289
	RETLW	D'137'	; 290
	RETLW	D'133'	; 291
	RETLW	D'129'	; 292
	RETLW	D'125'	; 293
	RETLW	D'121'	; 294
	RETLW	D'117'	; 295
	RETLW	D'113'	; 296
	RETLW	D'109'	; 297
	RETLW	D'105'	; 298
	RETLW	D'101'	; 299
	RETLW	D'97'	; 300
	RETLW	D'93'	; 301
	RETLW	D'89'	; 302
	RETLW	D'85'	; 303
	RETLW	D'81'	; 304
	RETLW	D'77'	; 305
	RETLW	D'73'	; 306
	RETLW	D'69'	; 307
	RETLW	D'65'	; 308
	RETLW	D'61'	; 309
	RETLW	D'57'	; 310
	RETLW	D'53'	; 311
	RETLW	D'49'	; 312
	RETLW	D'45'	; 313
	RETLW	D'41'	; 314
	RETLW	D'37'	; 315
Table1_End      EQU     $
;--------------------------------------------------------------------
#include	"delays.asm"

			END
