; Date: 23-Mar-2001 Rev. A
;--------- Project 'GI SSAVI Code reader' ---------
; Status: 
; Schematics
; F=9.216MHz 
; 1 command=.434027778 mks
#define CLOCK 9216000

; PIC16F877 (test version) of PIC16C622A (final version)
#define PIC16F877	1
#define DEBUG	0
#define LOG	0

; settings only for PC terminal
#define PARITY	0

			TITLE	"Project"
#if PIC16F877
			LIST P=16F877
#include <p16F877.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _HS_OSC & _WRT_ENABLE_ON & _LVP_OFF & _DEBUG_OFF & _CPD_OFF
#else
			LIST P=16C622A
#include <p16c622a.inc>        ; processor specific variable definitions
	__CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _HS_OSC & _BODEN_OFF
#endif

			INCLUDE	"Ram.asm"
			INCLUDE	"Pins.asm"

CR			EQU	0x0D
LF			EQU	0x0A

			ORG	0x0000

			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0000
;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	StartupLED_Flash
			CALL	RedLEDoff

			CALL	Init
			CALL	InitSerial
;--------------------------------------------------------------------
TerminalMenu:
			CALL	RedLEDon
			MOVLW	'T'
			CALL	T_SendChar
			MOVLW	'e'
			CALL	T_SendChar
			MOVLW	's'
			CALL	T_SendChar
			MOVLW	't'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			CALL	T_SendChar
			CALL	RedLEDoff

TestCC:
		CALL	RedLEDoff
		CALL	T_GetChar
		MOVWF	temp
		CALL	RedLEDon

		SUBLW	CR
		BTFSC	STATUS,Z
		GOTO	TestCC

		MOVF	temp,w
		SUBLW	'r'
		BTFSC	STATUS,Z
		GOTO	Test01
		GOTO	TestCC
Test01:
		GOTO	MainProcessStart
;		GOTO	TestCC

;--------------------------------------------------------------------
StartupLED_Flash:
			CALL	RedLEDon
			CALL	DelayLED
			CALL	DelayLED
			CALL	RedLEDoff
			RETURN

#if 0
;--------------------------------------------------------------------
; Flash LED depending on code
; in: code in W
LED_CodeFlash:
			MOVWF	LED_Code
			MOVLW	0x8
			MOVWF	LED_Count
LED_CodeFlash01:
			MOVLW	0x01
			ANDWF	LED_Code,w
			BTFSS	STATUS,Z
			GOTO	LED_CodeFlashNz
; current bit is 0
			CALL	RedLEDon
			CALL	DelayLED
			CALL	RedLEDoff
			CALL	DelayRest
			GOTO	LED_CodeFlash02
LED_CodeFlashNz:
			CALL	RedLEDon
			CALL	DelayLED
			CALL	DelayLED
			CALL	RedLEDoff
			CALL	DelayLED
;			GOTO	LED_CodeFlash02
LED_CodeFlash02:
			RRF	LED_Code,f
			DECFSZ	LED_Count,f
			GOTO	LED_CodeFlash01
			RETURN
#endif

;--------------------------------------------------------------------
Init:
			CLRF	RAMportA
			CLRF	RAMportB
			RETURN

;--------------------------------------------------------------------
MainProcessStart:

; Main Cycle
MainProcess:
			CLRWDT

			GOTO	MainProcess
;--------------------------------------------------------------------
InitSerial:
			RETURN
		
#if CLOCK==9216000
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_Delay:	; 114 commands here (incl. CALL)
;#if !DEBUG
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
;#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2:
; delay half pariod of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==9216000
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 240 commands ; 230 here (including CALL)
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
;#endif
			RETURN

;--------------------------------------------------------------------
; Controller to ME communications
; send char to serial port
SendChar:
; software implemented serial communications
			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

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

; Send 'Start' bit
			ANDLW	0x00
			CALL	TX_Out_

			MOVLW	0x01
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			CALL	TX_Out_

; send PARITY bit
			MOVLW	(1<<_Parity)	; just test bit
			ANDWF	Flag,w
			CALL	TX_Out_

; Send 'Stop' bit
			CLRW
			ADDLW	0x01
			CALL	TX_Out_
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
TX_Out_:
			BTFSC	STATUS,Z	;^
			GOTO	TX_OUT01_
			NOP
			BCF	RAMportB,_TX1
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	RS232_Delay2
TX_OUT01_:		
			BSF	RAMportB,_TX1
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	RS232_Delay2

#if PIC16F877
; Controller to PC terminal communications
; _TTX pin on PORTC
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
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
T_TX_Out_:
			BTFSS	STATUS,Z
			GOTO	T_TX_OUT01_
			NOP
			BCF	RAMportC,_TTX
			MOVF	RAMportC,w
			MOVWF	PORTC
			GOTO	RS232_Delay2
T_TX_OUT01_:		
			BSF	RAMportC,_TTX
			MOVF	RAMportC,w
			MOVWF	PORTC
			GOTO	RS232_Delay2
#endif

;--------------------------------------------------------------------
DelayLED:
; 250ms
			MOVLW	D'250'
			MOVWF	DelayTemp2
			GOTO	Delay100ms01
;--------------------------------------------------------------------
Delay100ms:
			MOVLW	D'1'
			MOVWF	DelayTemp2
			GOTO	Delay100ms01
;--------------------------------------------------------------------
DelayRest1:
			MOVLW	D'200'
			MOVWF	DelayTemp2
			GOTO	Delay100ms01
DelayRest:
; 255ms
			MOVLW	D'255'
			MOVWF	DelayTemp2
Delay100ms01:
			GOTO	$+1
			GOTO	$+1
; Delay1ms
#if CLOCK==9216000
; =1000mks=2304 commands
; 2(call)+4+17+23*99+2(return)
			MOVLW	D'100'
			MOVWF	DelayTemp1
			GOTO	Delay100mks02
Delay100mks01:
			GOTO	$+1
			GOTO	$+1
Delay100mks02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayTemp1,f
			GOTO	Delay100mks01	; 23 commands this cycle
#else
		ERROR
#endif
			DECFSZ	DelayTemp2,f
			GOTO	Delay100ms01
			RETURN

#if PIC16F877
;--------------------------------------------------------------------
CheckT_RX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x01
			BTFSC	PORTC,_TRX
			MOVLW	0x00
			IORLW	0x00		; check for zero
			SWAPF	temp,w		; no flags affected
			RETURN

;--------------------------------------------------------------------
; Controller to PC terminal communications
; get character from serial port
; TRX pin on PORTC
T_GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
T_SW_GetCharW_:
			BTFSC	PORTC,_TRX
			GOTO	T_SW_GetCharW_
T_GetChar_:
#if PARITY
			BSF	Flag,_Parity
#endif
			CLRF	RX_TempChar
			CALL	RS232_Delay
; check RX line
			BTFSC	PORTC,_TRX
			GOTO	T_RX_Error_
			CALL	RS232_Delay2
; Get 8 bits
; 0
			BTFSC	PORTC,_TRX
			BSF	RX_TempChar,0
			CALL	RS232_Delay2
; 1
			BTFSC	PORTC,_TRX
			BSF	RX_TempChar,1
			CALL	RS232_Delay2
; 2
			BTFSC	PORTC,_TRX
			BSF	RX_TempChar,2
			CALL	RS232_Delay2
; 3
			BTFSC	PORTC,_TRX
			BSF	RX_TempChar,3
			CALL	RS232_Delay2
; 4
			BTFSC	PORTC,_TRX
			BSF	RX_TempChar,4
			CALL	RS232_Delay2
; 5
			BTFSC	PORTC,_TRX
			BSF	RX_TempChar,5
			CALL	RS232_Delay2
; 6
			BTFSC	PORTC,_TRX
			BSF	RX_TempChar,6
			CALL	RS232_Delay2
; 7
			BTFSC	PORTC,_TRX
			BSF	RX_TempChar,7
			CALL	RS232_Delay2

#if PARITY
			BTFSC	PORTC,_TRX
			BCF	Flag,_Parity
			CALL	RS232_Delay2
#endif
; Check Stop bit - should be always 1
			BTFSS	PORTC,_TRX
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
#endif

;--------------------------------------------------------------------
CriticalError:
CriticalError01:
			CALL	RedLEDon
			CALL	DelayRest
			CALL	RedLEDoff
			CALL	DelayRest
			GOTO	CriticalError01

;--------------------------------------------------------------------
; Timing: 20 commands
RedLEDon:
			BCF	RAMportA,_RedLED		; 1
			GOTO	UpdatePortA		; 19

;--------------------------------------------------------------------
; Timing: 20 commands
RedLEDoff:
			BSF	RAMportA,_RedLED		; 1
			GOTO	UpdatePortA		; 19

;--------------------------------------------------------------------
;----------- Update PORTA based on memory mirror cell ---------------
UpdatePortA:
			MOVWF	temp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTB based on memory mirror cell ---------------
UpdatePortB:
			MOVWF	temp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	temp,w
			RETURN


;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON

			BSF	STATUS,RP0	; select bank 1
#if PIC16F877
; configure AN0..AN7 for digital operation
			MOVLW	B'10000110'
			MOVWF	ADCON0	; select ADCON1
#endif
			MOVLW	_Init_A
			MOVWF	PORTA		; TRISA
			MOVLW	_Init_B
			MOVWF	PORTB		; TRISB
#if PIC16F877
			MOVLW	_Init_C
			MOVWF	PORTC		; TRISC
#endif
			BCF	STATUS,RP0	; select bank 0

#if !PIC16F877
			MOVLW	0x00	;(1<<_TX1)|(1<<_TX2)	;^
#else
			MOVLW	0x00	; (1<<_TX1)	;^
#endif
			MOVWF	RAMportB
			MOVWF	PORTB

#if !PIC16F877
			MOVLW	0x00	;(1<<_TX3)	;^
#else
			MOVLW	0x00
#endif
			MOVWF	RAMportA
			MOVWF	PORTA

#if PIC16F877
			MOVLW	(1<<_TTX)
			MOVWF	PORTC
#endif
			RETURN


	END

