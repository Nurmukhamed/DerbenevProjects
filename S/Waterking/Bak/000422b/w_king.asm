; Date: 21-Apr-2000 Rev. A
;
;------------------- Project 'WATERKING Water Softener' ---------------
;
; F=4MHz
; 1 command=1 mks or 2.0 mks

TRUE	equ	1
FALSE	equ	0

; PIC 16C54 (fully functional version) or 16F84 (test version)

#define PIC16F84	FALSE

#define DEBUG	FALSE


		TITLE	"Project"

#if PIC16F84
		LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ON & _WDT_ON & _PWRTE_ON & _XT_OSC
#else
		LIST P=16C54B
#include <p16c5x.inc>        ; processor specific variable definitions
	__CONFIG   _CP_OFF & _WDT_ON & _XT_OSC
#endif

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"


		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0002
		NOP			; 0002
		NOP			; 0003
#if PIC16F84
		GOTO	Interrupt	; 0004
;--------------------------------------------------------------------
Interrupt:
		CLRF	INTCON
		RETFIE
#endif

;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit

;--------------------------------------------------------------------
; Main Cycle
Begin:
		CALL	Init
Begin0:
		CLRWDT
		CALL	GenerateOutput
		CALL	TableDelay
		CALL	UpdateLEDs
		GOTO	Begin0

;--------------------------------------------------------------------
TableDelay:
		INCF	TablePointer,f
		MOVLW	(EndOfDataTable-DataTable)/2-1
		SUBWF	TablePointer,w
		BTFSS	STATUS,C
		GOTO	TableDelay1
		CLRF	TablePointer
TableDelay1:

		RETLW	0

;--------------------------------------------------------------------
UpdateLEDs:
		RETLW	0

;--------------------------------------------------------------------
Init:
; Initialize variables
		MOVLW	B'11001100'
		MOVWF	Wrk0
; Reset table pointer
		CLRF	TablePointer
		RETLW	0
;--------------------------------------------------------------------
GenerateOutput:
; Prepare output signals
		RRF	Wrk0,w
		RRF	Wrk0,f
		ANDLW	(1<<_Out1)+(1<<_Out2)
		MOVWF	PORTA
		RETLW	0

;--------------------------------------------------------------------
PowerOnInit:
;#if 0
; Set Program Page 0 (00h-1ffh)
		BCF	STATUS,PA1	; this seems to be unnecessary
		BCF	STATUS,PA0
;#endif

#if !PIC16F84
		MOVLW	_Init_A
		TRIS	PORTA		; Set data direction for PORTA
		MOVLW	_Init_B
		TRIS	PORTB		; Set data direction for PORTB
#else
; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	PORTA		; Set data direction for PORTA
		MOVLW	_Init_B
		MOVWF	PORTB		; Set data direction for PORTB
		BCF	STATUS,RP0
#endif
; set prescaler to WDT, set 1:128 prescaler rate
; 
#if PIC16F84
		MOVLW	B'10001111'
		MOVLW	OPTION_REG
#else
		MOVLW	(0<<T0CS)+(0<<T0SE)+(1<<PSA)+(1<<PS0)+(1<<PS1)+(1<<PS2)
		OPTION
#endif
		CLRF	PORTA		; 
		CLRF	PORTB		; turn off everything
		CLRF	RAMportA
		CLRF	RAMportB
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
_Data01		EQU	D'500'
_Data02		EQU	D'47'
_Data03		EQU	D'150'
_Data04		EQU	D'35'
_Data05		EQU	D'77'
_Data06		EQU	D'13'
_Data07		EQU	D'64'
_Data08		EQU	D'29'
_Data09		EQU	D'163'
_Data10		EQU	D'18'

_Data11		EQU	D'54'
_Data12		EQU	D'40'
_Data13		EQU	D'163'
_Data14		EQU	D'18'
_Data15		EQU	D'151'
_Data16		EQU	D'34'
_Data17		EQU	D'226'
_Data18		EQU	D'47'
_Data19		EQU	D'54'
_Data20		EQU	D'40'

_Data21		EQU	D'66'
_Data22		EQU	D'24'
_Data23		EQU	D'65'
_Data24		EQU	D'29'
_Data25		EQU	D'317'
_Data26		EQU	D'47'
_Data27		EQU	D'53'
_Data28		EQU	D'40'
_Data29		EQU	D'226'

_Data30		EQU	D'47'
_Data31		EQU	D'545'
_Data32		EQU	D'6'
_Data33		EQU	D'163'
_Data34		EQU	D'18'
_Data35		EQU	D'54'
_Data36		EQU	D'40'
_Data37		EQU	D'65'
_Data38		EQU	D'24'
_Data39		EQU	D'150'

_Data40		EQU	D'35'
_Data41		EQU	D'77'
_Data42		EQU	D'13'
_Data43		EQU	D'150'
_Data44		EQU	D'35'
_Data45		EQU	D'163'
_Data46		EQU	D'18'
_Data47		EQU	D'270'
_Data48		EQU	D'6'
_Data49		EQU	D'77'
_Data50		EQU	D'13'

_Data51		EQU	D'65'
_Data52		EQU	D'29'
_Data53		EQU	D'66'
_Data54		EQU	D'24'
_Data55		EQU	D'362'
_Data56		EQU	D'6'
_Data57		EQU	D'76'
_Data58		EQU	D'13'
_Data59		EQU	D'271'
_Data60		EQU	D'6'

DataTable:
		RETLW	LOW	_Data01
		RETLW	HIGH	_Data01
		RETLW	LOW	_Data02
		RETLW	HIGH	_Data02
		RETLW	LOW	_Data03
		RETLW	HIGH	_Data03
		RETLW	LOW	_Data04
		RETLW	HIGH	_Data04
		RETLW	LOW	_Data05
		RETLW	HIGH	_Data05
		RETLW	LOW	_Data06
		RETLW	HIGH	_Data06
		RETLW	LOW	_Data07
		RETLW	HIGH	_Data07
		RETLW	LOW	_Data08
		RETLW	HIGH	_Data08
		RETLW	LOW	_Data09
		RETLW	HIGH	_Data09
		RETLW	LOW	_Data10
		RETLW	HIGH	_Data10

		RETLW	LOW	_Data11
		RETLW	HIGH	_Data11
		RETLW	LOW	_Data12
		RETLW	HIGH	_Data12
		RETLW	LOW	_Data13
		RETLW	HIGH	_Data13
		RETLW	LOW	_Data14
		RETLW	HIGH	_Data14
		RETLW	LOW	_Data15
		RETLW	HIGH	_Data15
		RETLW	LOW	_Data16
		RETLW	HIGH	_Data16
		RETLW	LOW	_Data17
		RETLW	HIGH	_Data17
		RETLW	LOW	_Data18
		RETLW	HIGH	_Data18
		RETLW	LOW	_Data19
		RETLW	HIGH	_Data19
		RETLW	LOW	_Data20
		RETLW	HIGH	_Data20

		RETLW	LOW	_Data21
		RETLW	HIGH	_Data21
		RETLW	LOW	_Data22
		RETLW	HIGH	_Data22
		RETLW	LOW	_Data23
		RETLW	HIGH	_Data23
		RETLW	LOW	_Data24
		RETLW	HIGH	_Data24
		RETLW	LOW	_Data25
		RETLW	HIGH	_Data25
		RETLW	LOW	_Data26
		RETLW	HIGH	_Data26
		RETLW	LOW	_Data27
		RETLW	HIGH	_Data27
		RETLW	LOW	_Data28
		RETLW	HIGH	_Data28
		RETLW	LOW	_Data29
		RETLW	HIGH	_Data29
		RETLW	LOW	_Data30
		RETLW	HIGH	_Data30

		RETLW	LOW	_Data31
		RETLW	HIGH	_Data31
		RETLW	LOW	_Data32
		RETLW	HIGH	_Data32
		RETLW	LOW	_Data33
		RETLW	HIGH	_Data33
		RETLW	LOW	_Data34
		RETLW	HIGH	_Data34
		RETLW	LOW	_Data35
		RETLW	HIGH	_Data35
		RETLW	LOW	_Data36
		RETLW	HIGH	_Data36
		RETLW	LOW	_Data37
		RETLW	HIGH	_Data37
		RETLW	LOW	_Data38
		RETLW	HIGH	_Data38
		RETLW	LOW	_Data39
		RETLW	HIGH	_Data39
		RETLW	LOW	_Data40
		RETLW	HIGH	_Data40

		RETLW	LOW	_Data41
		RETLW	HIGH	_Data41
		RETLW	LOW	_Data42
		RETLW	HIGH	_Data42
		RETLW	LOW	_Data43
		RETLW	HIGH	_Data43
		RETLW	LOW	_Data44
		RETLW	HIGH	_Data44
		RETLW	LOW	_Data45
		RETLW	HIGH	_Data45
		RETLW	LOW	_Data46
		RETLW	HIGH	_Data46
		RETLW	LOW	_Data47
		RETLW	HIGH	_Data47
		RETLW	LOW	_Data48
		RETLW	HIGH	_Data48
		RETLW	LOW	_Data49
		RETLW	HIGH	_Data49
		RETLW	LOW	_Data50
		RETLW	HIGH	_Data50

		RETLW	LOW	_Data51
		RETLW	HIGH	_Data51
		RETLW	LOW	_Data52
		RETLW	HIGH	_Data52
		RETLW	LOW	_Data53
		RETLW	HIGH	_Data53
		RETLW	LOW	_Data54
		RETLW	HIGH	_Data54
		RETLW	LOW	_Data55
		RETLW	HIGH	_Data55
		RETLW	LOW	_Data56
		RETLW	HIGH	_Data56
		RETLW	LOW	_Data57
		RETLW	HIGH	_Data57
		RETLW	LOW	_Data58
		RETLW	HIGH	_Data58
		RETLW	LOW	_Data59
		RETLW	HIGH	_Data59
		RETLW	LOW	_Data60
		RETLW	HIGH	_Data60
EndOfDataTable:

		END

