; Date: 2003-1130
;------- Project 'PIC18F252 fuses burner for SMGUARD' -------
; Status: initial

#define PIC18F252	1
#define CLOCK	D'7372800'
#define DEBUG	0
#define USE_PLL	0


			TITLE	"PROJECT"
			LIST P=18F252

#include <p18f252.inc>        ; processor specific variable definitions

	__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _RCIO_OSC_1H
	__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_20_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2H, _WDT_ON_2H & _WDTPS_128_2H
	__CONFIG	_CONFIG3H, _CCP2MX_ON_3H
	__CONFIG	_CONFIG4L, _STVR_ON_4L & _LVP_OFF_4L & _DEBUG_OFF_4L
	__CONFIG	_CONFIG5L, _CP0_OFF_5L & _CP1_OFF_5L & _CP2_OFF_5L & _CP3_OFF_5L 
	__CONFIG	_CONFIG5H, _CPB_ON_5H & _CPD_OFF_5H
	__CONFIG	_CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L 
	__CONFIG	_CONFIG6H, _WRTC_OFF_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
	__CONFIG	_CONFIG7L, _EBTR0_OFF_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L
	__CONFIG	_CONFIG7H, _EBTRB_OFF_7H

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
;			INCLUDE "const.asm"

#if PIC18F252
#define _NEXT_CMD	4	; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL	2	; length of BRA instruction for PIC18
#else
#define _NEXT_CMD	1	; length of GOTO instruction for PIC16
#endif

; Variable definitions
; These variables are only needed if low priority interrupts are used. 
; More variables may be needed to store other special function registers used
; in the interrupt routines.

		CBLOCK	0x080
		WREG_TEMP	;variable used for context saving 
		STATUS_TEMP	;variable used for context saving
		BSR_TEMP	;variable used for context saving
		ENDC

		CBLOCK	0x000
		EXAMPLE		;example of a variable in access RAM
		ENDC
;--------------------------------------------------------------------

			ORG	0000h

			GOTO	Start0x500	; 0000

;--------------------------------------------------------------------
; High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

		ORG	0x0008

		bra	HighInt		;go to high priority interrupt routine

;--------------------------------------------------------------------
; Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

		ORG	0x0018

		movff	STATUS,STATUS_TEMP	;save STATUS register
		movff	WREG,WREG_TEMP		;save working register
		movff	BSR,BSR_TEMP		;save BSR register

;	*** low priority interrupt code goes here ***


		movff	BSR_TEMP,BSR		;restore BSR register
		movff	WREG_TEMP,WREG		;restore working register
		movff	STATUS_TEMP,STATUS	;restore STATUS register
		retfie

;--------------------------------------------------------------------
; High priority interrupt routine
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.

HighInt:

;	*** high priority interrupt code goes here ***


		retfie	FAST

;--------------------------------------------------------------------
; as required by SMGUARD
			ORG	0x500
Start0x500:
			GOTO	Start		; start
			GOTO	IntHandle	; IntHandleHigh
			GOTO	Start		; IntHandleLow
;--------------------------------------------------------------------
; Main program
Start:
;--------------------------------------------------------------------
; init hardware
				MOVLB	0x00
; initialize PORTB
				BCF	LATB,_PWM_OUT
				MOVLW	_Init_B
				MOVWF	TRISB
; initialize PORTC
				MOVLW	_Init_C
				MOVWF	TRISC
				CLRF	INTCON
;	GOTO	BootloaderExit

; turn leds off
		BSF	LATB,_NotBlueLED
		BCF	LATB,_BatteryLED
		BCF	LATB,_WhiteLED


; Write buffer to program memory
; $$$
		MOVLW	0x30
		MOVWF	AddressU
		MOVLW	0x00
		MOVWF	AddressH
; CONFIG7L
; EBTR0 _EBTR0_ON_7L
		MOVLW	0x0C
		MOVWF	AddressL
				MOVLW	_WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L
			ANDLW	_EBTR0_ON_7L
			MOVWF	DataToWrite
			RCALL	WriteToProgramMemory
; CONFIG5L
; CP3,CP2,CP1,CP0=0
		MOVLW	0x08
		MOVWF	AddressL
;	movlw	0xFF
			MOVLW	_CP0_OFF_5L & _CP1_OFF_5L & _CP2_OFF_5L & _CP3_OFF_5L 
			ANDLW	_CP0_ON_5L & _CP1_ON_5L & _CP2_ON_5L & _CP3_ON_5L
			
			MOVWF	DataToWrite
			RCALL	WriteToProgramMemory
#if 0
; CONFIG6H
; WRTB
		MOVLW	0x0B
		MOVWF	AddressL
			MOVLW	_WRTC_OFF_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
			ANDLW	_WRTB_ON_6H
			MOVWF	DataToWrite
			RCALL	WriteToProgramMemory
#endif
; CONFIG7H
; EBTRB
		MOVLW	0x0D
		MOVWF	AddressL
			MOVLW	_EBTRB_ON_7H
			MOVWF	DataToWrite
			RCALL	WriteToProgramMemory
; CONFIG5H
; CPD
; CPB
		MOVLW	0x09
		MOVWF	AddressL
			MOVLW	_CPB_ON_5H & _CPD_ON_5H
			MOVWF	DataToWrite
			RCALL	WriteToProgramMemory
#if 0
; CONFIG6H
; WRTB,WTRC
		MOVLW	0x0B
		MOVWF	AddressL
; WRTB only
			MOVLW	_WRTC_OFF_6H & _WRTB_ON_6H & _WRTD_OFF_6H
			MOVWF	DataToWrite
			RCALL	WriteToProgramMemory
; +WRTC
; writind WRTC is NOT supported in USER mode
			MOVLW	_WRTC_ON_6H ;& _WRTB_ON_6H & _WRTD_OFF_6H
			MOVWF	DataToWrite
			RCALL	WriteToProgramMemory
#endif
; turn LEDs off
		BSF	LATB,_NotBlueLED
		BCF	LATB,_BatteryLED
		BCF	LATB,_WhiteLED

			BRA	BootloaderExit

;--------------------------------------------------------------------
; in: AddressU, AddressH, AddressL - where to write to
; DataToWrite - byte to be written
; in: FSR2 - data to write (block of 32 words)
WriteToProgramMemory:
; Program memory write routine
			MOVF	AddressU,w		; CODE_ADDR_UPPER ; Load TBLPTR with the base
			MOVWF	TBLPTRU 		; address of the memory block
			MOVF	AddressH,w	; MOVLW	CODE_ADDR_HIGH
			MOVWF	TBLPTRH
			MOVF	AddressL,w	; MOVLW CODE_ADDR_LOW
			MOVWF	TBLPTRL

	MOVF	DataToWrite,w
	MOVWF	TABLAT		; present data to table latch
	TBLWT*			; write data, perform a short write
			BSF	EECON1,EEPGD ; point to FLASH program memory
;			BCF	EECON1,CFGS ; access FLASH program memory
	BSF	EECON1,CFGS ; access CONFIG program memory
			BSF	EECON1,WREN ; enable write to memory
		BCF	EECON1,FREE ; disable Row Erase operation
;			BCF	INTCON,GIE ; disable interrupts
			MOVLW	0x55
			MOVWF	EECON2 ; write 55h
			MOVLW	0xAA
			MOVWF	EECON2 ; write AAh
			BSF	EECON1,WR ; start erase (CPU stall)
		NOP
;			BSF	INTCON,GIE ; re-enable interrupts
			BCF	EECON1,WREN ; disable write to memory
			RETURN

;--------------------------------------------------------------------
BootloaderExit:
		BSF	LATB,_NotBlueLED
		BCF	LATB,_WhiteLED
		BCF	LATB,_BatteryLED
		RCALL	PowerupDelay
		BCF	LATB,_NotBlueLED
		BSF	LATB,_WhiteLED
		BSF	LATB,_BatteryLED
		RCALL	PowerupDelay
		BRA	BootloaderExit
; HALT here
BootloaderExit01:
			CLRWDT
; on
		BCF	LATB,_NotBlueLED
			RCALL	Delay200ms
		BSF	LATB,_WhiteLED
			RCALL	Delay200ms
		BSF	LATB,_BatteryLED
			RCALL	Delay200ms
; off
		BSF	LATB,_NotBlueLED
			RCALL	Delay200ms
		BCF	LATB,_WhiteLED
			RCALL	Delay200ms
		BCF	LATB,_BatteryLED
			RCALL	Delay200ms
			BRA	BootloaderExit01

;--------------------------------------------------------------------
Delay200ms:
			MOVLW	D'40'
			MOVWF	DelayValueH
			BRA	PowerupDelayLoop
;--------------------------------------------------------------------
; Delay 1 sec
PowerupDelay:
			MOVLW	D'200'
			MOVWF	DelayValueH
PowerupDelayLoop:
			RCALL	Delay5ms
			DECFSZ	DelayValueH,f
			BRA	PowerupDelayLoop
			RETURN
;--------------------------------------------------------------------
Delay5ms:
;#if USE_PLL
;			RCALL	Delay5ms_01
;			RCALL	Delay5ms_01
;			RCALL	Delay5ms_01
;#endif
			BRA	Delay5ms_01
Delay5ms_01:
#if CLOCK==D'7372800'
; 9216 commands
			MOVLW	D'230'
			MOVWF	DelayValueL
			NOP
Delay5msLoop:
			CLRWDT
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			DECFSZ	DelayValueL,f
			BRA	Delay5msLoop		; *40

			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
#else
	ERROR
#endif
			RETURN
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
				END

