; Date: 2003-0628
;------- Project 'CAR_AL01 main part' -------
; Status: initial

#define CLOCK	D'7372800'
#define	PIC18F252	1
#define _NEXT_CMD	4	; length of GOTO instruction
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=18F252

#include <p18f252.inc>        ; processor specific variable definitions

;__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _RCIO_OSC_1H
	__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _HS_OSC_1H
	__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_20_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2H, _WDT_ON_2H & _WDTPS_128_2H
	__CONFIG	_CONFIG3H, _CCP2MX_ON_3H
	__CONFIG	_CONFIG4L, _STVR_ON_4L & _LVP_OFF_4L & _DEBUG_OFF_4L
	__CONFIG	_CONFIG5L, _CP0_OFF_5L & _CP1_OFF_5L & _CP2_OFF_5L & _CP3_OFF_5L 
	__CONFIG	_CONFIG5H, _CPB_OFF_5H & _CPD_OFF_5H
	__CONFIG	_CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L 
	__CONFIG	_CONFIG6H, _WRTC_OFF_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
	__CONFIG	_CONFIG7L, _EBTR0_OFF_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L
	__CONFIG	_CONFIG7H, _EBTRB_OFF_7H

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

			GOTO	Start		; 0000

#INCLUDE		"ram.asm"
#INCLUDE		"pins.asm"
#INCLUDE		"const.asm"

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
; Main program
Start:
#if 0
; test
ABC:
		GOTO	$+_NEXT_CMD
		GOTO	$+_NEXT_CMD
		MOVLW	0x55
		GOTO	$+2
		MOVLW	0x55
		GOTO	DEF
DEF:
		GOTO	ABC
#endif
			CALL	PowerOnInit

	MOVLW	0x5A
	MOVWF	PORTB
			CALL	UpdateBlueLED_Init
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	UpdateBlueLED
		MOVLW	0x01
		XORWF	RAMportB,f
		CALL	UpdatePortB
			GOTO	MainCycle

;--------------------------------------------------------------------
UpdateBlueLED_Init:
			CALL	SetLED_OnTimeout
			CALL	ClearElapsedTime
			RETURN

;--------------------------------------------------------------------
UpdateBlueLED:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSC	STATUS,Z
			GOTO	ChangeBlueLED
			RETURN
;--------------------------------------------------------------------
ChangeBlueLED:
			CALL	ClearElapsedTime
			MOVLW	(1<<_BlueLED)
			XORWF	RAMportA,f
			BTFSC	RAMportA,_BlueLED
			CALL	SetLED_OffTimeout
			BTFSS	RAMportA,_BlueLED
			CALL	SetLED_OnTimeout
			GOTO	UpdatePortA
;--------------------------------------------------------------------
BlueLEDon:
			BSF	RAMportA,_BlueLED
			GOTO	UpdatePortA
;--------------------------------------------------------------------
BlueLEDoff:
			BCF	RAMportA,_BlueLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
;#include		"timeout.asm"
;--------------------------------------------------------------------
_LED_OffTimeout		EQU	D'1000'		;
_LED_OffTimeoutG		EQU	D'2'
SetLED_OffTimeout:
			MOVLW	_LED_OffTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_OffTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_OffTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_LED_OnTimeout		EQU	D'1000'		;
_LED_OnTimeoutG		EQU	D'0'
SetLED_OnTimeout:
			MOVLW	_LED_OnTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_OnTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_OnTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearElapsedTime:
			CLRF	ElapsedTimeG
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCFSZ	ElapsedTimeH,f
			GOTO	IncElapsedTimeRet
			INCF	ElapsedTimeG,f
			RETURN
IE0:
			GOTO	IncElapsedTimeRet
IncElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
; Fixed timing: 25 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	TimeoutG,w		;
			SUBWF	ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,C
			GOTO	TE_ExitG		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSS	STATUS,Z
			GOTO	TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
			NOP
; Compare higher bytes
; 18 cycles (incl. CALL)
;TimeoutCheck:
			MOVF	TimeoutH,w		;
			SUBWF	ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,C
			GOTO	TE_Exit01		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSC	STATUS,Z
			GOTO	CompareL
			GOTO	Timeout01		; ElapsedTimeH>SpecifiedTimeH
Timeout01:
			GOTO	$+_NEXT_CMD
			GOTO	Timeout
TE_TimeoutG:
			GOTO	$+_NEXT_CMD
TE_ExitG:
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			NOP
TE_Exit01:
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			NOP
			GOTO	TE_Exit
CompareL:
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
Timeout:
			NOP
			ANDLW	0x00
			RETURN			; Timeout has been reached
TE_Exit:
			MOVLW	0x01
			IORLW	0x00		; Timeout hasn't been reached
			RETURN

; end of timeout.asm

;--------------------------------------------------------------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortC:
			MOVWF	RAMportCtemp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	RAMportCtemp,w
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
PowerOnInit:
; initialize PORTA
				CLRF	PORTA
; select AN0 as analogue input
; CHS2=0, CHS1=0, CHS0=0
; Fosc/8
; ADCS2=0,ADCS1=0,ADCS0=1
; Enable ADC
; ADON=1
				MOVLW	(1<<ADON)|(1<<ADCS0)
				MOVWF	ADCON0
; right justified result
; ADFM=1
; AN0, AN1 - analogue inputs, AN3=Vref+, AN2=Vref-
; PCFG3=1,PCFG2=1,PCFG1=0,PCFG0=1
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG0)
				MOVWF	ADCON1
				MOVLW	_Init_A
				MOVWF	TRISA
; initialize PORTB
				MOVLW	_Init_B
				MOVWF	TRISB
				RETURN

#if 0
;--------------------------------------------------------------------
; Program memory write routine
			MOVLW D'64 ; number of bytes in erase block
			MOVWF COUNTER
			MOVLW BUFFER_ADDR_HIGH ; point to buffer
			MOVWF FSR0H
			MOVLW BUFFER_ADDR_LOW
			MOVWF FSR0L
			MOVLW CODE_ADDR_UPPER ; Load TBLPTR with the base
			MOVWF TBLPTRU ; address of the memory block
			MOVLW CODE_ADDR_HIGH
			MOVWF TBLPTRH
			MOVLW CODE_ADDR_LOW
			MOVWF TBLPTRL
READ_BLOCK:
			TBLRD*+ ; read into TABLAT, and inc
			MOVF TABLAT, W ; get data
			MOVWF POSTINC0 ; store data
			DECFSZ COUNTER ; done?
			BRA READ_BLOCK ; repeat
			MODIFY_WORD
			MOVLW DATA_ADDR_HIGH ; point to buffer
			MOVWF FSR0H
			MOVLW DATA_ADDR_LOW
			MOVWF FSR0L
			MOVLW NEW_DATA_LOW ; update buffer word
			MOVWF POSTINC0
			MOVLW NEW_DATA_HIGH
			MOVWF INDF0
ERASE_BLOCK:
			MOVLW CODE_ADDR_UPPER ; load TBLPTR with the base
			MOVWF TBLPTRU ; address of the memory block
			MOVLW CODE_ADDR_HIGH
			MOVWF TBLPTRH
			MOVLW CODE_ADDR_LOW
			MOVWF TBLPTRL
			BSF EECON1,EEPGD ; point to FLASH program memory
			BCF EECON1,CFGS ; access FLASH program memory
			BSF EECON1,WREN ; enable write to memory
			BSF EECON1,FREE ; enable Row Erase operation
			BCF INTCON,GIE ; disable interrupts
			MOVLW 55h
			MOVWF EECON2 ; write 55h
			MOVLW AAh
			MOVWF EECON2 ; write AAh
			BSF EECON1,WR ; start erase (CPU stall)
			BSF INTCON,GIE ; re-enable interrupts
			TBLRD*- ; dummy read decrement
WRITE_BUFFER_BACK:
			MOVLW 8 ; number of write buffer groups of 8 bytes
			MOVWF COUNTER_HI
			MOVLW BUFFER_ADDR_HIGH ; point to buffer
			MOVWF FSR0H
			MOVLW BUFFER_ADDR_LOW
			MOVWF FSR0L
PROGRAM_LOOP:
			MOVLW 8 ; number of bytes in holding register
			MOVWF COUNTER
WRITE_WORD_TO_HREGS:
			MOVF POSTINC0, W ; get low byte of buffer data
			MOVWF TABLAT ; present data to table latch
			TBLWT+* ; write data, perform a short write
			; to internal TBLWT holding register.
			DECFSZ COUNTER ; loop until buffers are full
			BRA WRITE_WORD_TO_HREGS
PROGRAM_MEMORY
			BSF EECON1,EEPGD ; point to FLASH program memory
			BCF EECON1,CFGS ; access FLASH program memory
			BSF EECON1,WREN ; enable write to memory
			BCF INTCON,GIE ; disable interrupts
			MOVLW 55h
			MOVWF EECON2 ; write 55h
			MOVLW AAh
			MOVWF EECON2 ; write AAh
			BSF EECON1,WR ; start program (CPU stall)
			BSF INTCON,GIE ; re-enable interrupts
			DECFSZ COUNTER_HI ; loop until done
			BRA PROGRAM_LOOP
			BCF EECON1,WREN ; disable write to memory
#endif
;--------------------------------------------------------------------
				END

