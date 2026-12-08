;#define CLOCK D'9216000'
#define CLOCK D'4000000'
#define PIC16F628	1
; Date: 2003-0226

;------- Project '' -------
; Status: 

		TITLE	"PROJECT"
		LIST P=16F628
#include <p16f628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF & _LVP_OFF

		INCLUDE	"ram.asm"
		INCLUDE	"pins.asm"
		INCLUDE "const.asm"


;--------------------------------------------------------------------
; For communication routines

; settings only for PC terminal
#define 	PARITY	0
#define		RX_PORT		PORTA,_TRX
#define		TX_PORT		PORTA,_TTX

; 0 is for ADM202JN
#define T_TX_INVERTED	0
#define T_RX_INVERTED	0

		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
		GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit

;--------------------------------------------------------------------
MainCycle:
		CLRWDT
;	CALL	T_GetChar
	CALL	GetByteFromTerm
	BTFSC	STATUS,Z
	MOVLW	'*'		; timeout
	CALL	T_SendChar
		GOTO	MainCycle

;--------------------------------------------------------------------
IntHandle:
		CLRF	INTCON
		RETFIE

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F628
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
#endif
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	PORTA	; TRISA		; Set data direction for PORTA
		MOVLW	_Init_B
		MOVWF	PORTB	; TRISB		; Set data direction for PORTB
		BCF	STATUS,RP0

		CLRF	RAMportA
		CLRF	RAMportB
		RETURN

;--------------------------------------------------------------------
; Get current byte from terminal
; Z=1 if timeout
_Timeout		EQU	0xCC80	; about 20sec @ 4MHz resonator
_TimeoutG		EQU	0x12	;
GetByteFromTerm:
; Set timeout value
			MOVLW	_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout
			MOVWF	TimeoutL
GetByteFromME01:
			CALL	CheckRX_Status
			BTFSC	STATUS,Z
			GOTO	GetByteFromME02	; still no data from the phone
			GOTO	GetByteFromME03
GetByteFromME02:
; Check timeout
			DECF	TimeoutL,f
			MOVLW	0xFF
			SUBWF	TimeoutL,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
			DECF	TimeoutH,f
			MOVLW	0xFF
			SUBWF	TimeoutH,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
			DECF	TimeoutG,f
			MOVLW	0xFF
			SUBWF	TimeoutG,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
; timeout expired
			MOVLW	0x00
			BSF	STATUS,Z
			GOTO	GetByteFromMEFin
GetByteFromME03:
; get phone data
			GOTO	T_GetChar_
GetChar_Ret:
			BCF	STATUS,Z
;			GOTO	GetByteFromMEFin
GetByteFromMEFin:
			RETURN

;--------------------------------------------------------------------
CheckRX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			BSF	STATUS,Z
			BTFSS	RX_PORT
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
; Controller to PC terminal communications
; get character from serial port
; 
T_GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
T_SW_GetCharW_:
#if T_RX_INVERTED
			BTFSS	RX_PORT
#else
			BTFSC	RX_PORT
#endif
			GOTO	T_SW_GetCharW_
T_GetChar_:
#if PARITY
			BSF	Flag,_Parity
#endif
			CLRF	RX_TempChar
			CALL	RS232_Delay
; check RX line
#if T_RX_INVERTED
			BTFSS	RX_PORT
#else
			BTFSC	RX_PORT
#endif
			GOTO	T_RX_Error_
			CALL	RS232_Delay2R
; Get 8 bits
; 0
#if T_RX_INVERTED
			BTFSS	RX_PORT
#else
			BTFSC	RX_PORT
#endif
			BSF	RX_TempChar,0
			CALL	RS232_Delay2R
; 1
#if T_RX_INVERTED
			BTFSS	RX_PORT
#else
			BTFSC	RX_PORT
#endif
			BSF	RX_TempChar,1
			CALL	RS232_Delay2R
; 2
#if T_RX_INVERTED
			BTFSS	RX_PORT
#else
			BTFSC	RX_PORT
#endif
			BSF	RX_TempChar,2
			CALL	RS232_Delay2R
; 3
#if T_RX_INVERTED
			BTFSS	RX_PORT
#else
			BTFSC	RX_PORT
#endif
			BSF	RX_TempChar,3
			CALL	RS232_Delay2R
; 4
#if T_RX_INVERTED
			BTFSS	RX_PORT
#else
			BTFSC	RX_PORT
#endif
			BSF	RX_TempChar,4
			CALL	RS232_Delay2R
; 5
#if T_RX_INVERTED
			BTFSS	RX_PORT
#else
			BTFSC	RX_PORT
#endif
			BSF	RX_TempChar,5
			CALL	RS232_Delay2R
; 6
#if T_RX_INVERTED
			BTFSS	RX_PORT
#else
			BTFSC	RX_PORT
#endif
			BSF	RX_TempChar,6
			CALL	RS232_Delay2R
; 7
#if T_RX_INVERTED
			BTFSS	RX_PORT
#else
			BTFSC	RX_PORT
#endif
			BSF	RX_TempChar,7
			CALL	RS232_Delay2R

#if PARITY
#if T_RX_INVERTED
			BTFSS	RX_PORT
#else
			BTFSC	RX_PORT
#endif
			BCF	Flag,_Parity
			CALL	RS232_Delay2R
#endif
; Check Stop bit - should be always 1
#if T_RX_INVERTED
			BTFSC	RX_PORT
#else
			BTFSS	RX_PORT
#endif
			GOTO	T_RX_Error_

#if PARITY
; calculate parity bit
			MOVF	RX_TempChar,w
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f

; check parity validity
			MOVF	temp,w
			XORWF	Flag,w
			ANDLW	0x01
			BTFSS	STATUS,Z
			GOTO	T_RX_Error_
; do nothing
#endif
T_RX_Error_:
			MOVF	RX_TempChar,w
			RETURN

;--------------------------------------------------------------------
RS232_Delay:	; h-6 commands here (incl. CALL)
#if CLOCK==D'9216000'
; half period == 120 commands
			MOVLW	.10
			MOVWF	temp
RS232_Delay01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
#else
#if CLOCK==D'4000000'
; half period ~= 52 commands
			MOVLW	.4
			MOVWF	temp
RS232_Delay01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01	;
			NOP		;
#else
	Error "Different Clock Speed"
#endif
#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2R:
			CALL	DelayN06
			GOTO	RS232_Delay2
;--------------------------------------------------------------------
RS232_Delay2T:
RS232_Delay2:		; p-10 commands here
; delay full period of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==D'9216000'
; period == 240 commands
			MOVLW	.22
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
#else
#if CLOCK==D'4000000'
; period == 102 commands
			MOVLW	.8
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
#else
	Error "Different Clock Speed"
#endif
#endif
			RETURN


; Controller to PC terminal communications
; _TTX pin on PORTB
;--------------------------------------------------------------------
; send char to serial port
T_SendChar:
; software implemented serial communications

			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

#if PARITY
; Calculate parity bit (if needed)
			BCF	Flag,_Parity
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f
			BTFSS	temp,0
			BSF	Flag,_Parity	; set parity bit
#endif
; Send 'Start' bit
			ANDLW	0x00
			CALL	T_TX_Out_

			MOVLW	0x01
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			CALL	T_TX_Out_
#if PARITY
; send PARITY bit
			MOVLW	(1<<_Parity)	; just test bit
			ANDWF	Flag,w
			CALL	T_TX_Out_
#endif
; Send 'Stop' bit
			MOVLW	0x01
			BCF	STATUS,Z
			CALL	T_TX_Out_
; to avoid false alarms when send several chars in sequence
			MOVLW	0x01
			BCF	STATUS,Z
			CALL	T_TX_Out_
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
T_TX_Out_:
			BCF	RAMportA,_TTX
#if T_TX_INVERTED
			BTFSC	STATUS,Z		; *
#else
			BTFSS	STATUS,Z		; *
#endif
			BSF	RAMportA,_TTX
			MOVF	RAMportA,w
			MOVWF	PORTA
			NOP
			GOTO	RS232_Delay2T

;--------------------------------------------------------------------
DelayN20:		GOTO	$+1
DelayN18:		GOTO	$+1
			GOTO	$+1
			GOTO	$+1
DelayN12:		GOTO	$+1
DelayN10:		GOTO	$+1
DelayN08:		GOTO	$+1
DelayN06:		GOTO	$+1
			RETURN


;--------------------------------------------------------------------
Init:
#if T_TX_INVERTED
			MOVLW	0x00	; (1<<_TX1)	;^
#else
			MOVLW	1<<_TTX
#endif
			MOVWF	RAMportA

			CLRF	RAMportB

			RETURN

			END

