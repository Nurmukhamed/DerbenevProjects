; Date: 2005-0320
;--------------------------------------------------------------------
;----------------------- Project 'L\ASSY'----------------------------
; Status: initial

#define VERSION_STRING01	'2'
#define VERSION_STRING02	'0'
#define VERSION_STRING03	'0'
#define VERSION_STRING04	'5'
#define VERSION_STRING05	'-'
#define VERSION_STRING06	'0'
#define VERSION_STRING07	'3'
#define VERSION_STRING08	'2'
#define VERSION_STRING09	'0'
#define VERSION_STRING10	'a'

#define CLOCK	D'7372800'
#define	PIC18F452	1

#define HW_RX_INTERRUPT	0
#define HW_TX_INTERRUPT	0

#if PIC18F452
#define _NEXT_CMD	4	; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL	2	; length of BRA instruction for PIC18
#else
;#define _NEXT_CMD	1	; length of GOTO instruction for PIC16
#endif

#define DEBUG	0
#define DEBUG_NO_DS1820	0
#define	USE_SELF_DESTRUCT	0


			TITLE	"PROJECT"
			LIST P=18F452

#include <p18f452.inc>        ; processor specific variable definitions

;__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _RCIO_OSC_1H

	__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _HS_OSC_1H

;__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_20_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_27_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2H, _WDT_ON_2H & _WDTPS_128_2H
;	__CONFIG	_CONFIG2H, _WDT_OFF_2H & _WDTPS_128_2H
; enable PWM on RB3
	__CONFIG	_CONFIG3H, _CCP2MX_OFF_3H
	__CONFIG	_CONFIG4L, _STVR_ON_4L & _LVP_OFF_4L & _DEBUG_OFF_4L
	__CONFIG	_CONFIG5L, _CP0_ON_5L & _CP1_ON_5L & _CP2_ON_5L & _CP3_ON_5L
;	__CONFIG	_CONFIG5H, _CPB_OFF_5H & _CPD_OFF_5H
	__CONFIG	_CONFIG5H, _CPB_ON_5H & _CPD_ON_5H
	__CONFIG	_CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L 

	__CONFIG	_CONFIG6H, _WRTC_OFF_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
;	__CONFIG	_CONFIG6H, _WRTC_ON_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
; Configuration registers (300000-3000FFh) write protected
; This bit is read only, and cannot be changed in User mode.

	__CONFIG	_CONFIG7L, _EBTR0_ON_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L

;	__CONFIG	_CONFIG7H, _EBTRB_OFF_7H
	__CONFIG	_CONFIG7H, _EBTRB_ON_7H
; Boot Block (000000-0001FFh) protected from Table Reads executed in other blocks

;--------------------------------------------------------------------

			ORG	0000h

			GOTO	StartBoot

#INCLUDE		"ram.asm"
#INCLUDE		"pins.asm"
#INCLUDE		"const.asm"

;--------------------------------------------------------------------
; High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

			ORG	0x0008

			GOTO	Start_0x0500+_NEXT_CMD
;			bra	HighInt		; go to high priority interrupt routine

;--------------------------------------------------------------------
; Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

			ORG	0x0018
			GOTO	Start_0x0500+_NEXT_CMD*2
;--------------------------------------------------------------------
#if 0
IntHandleLow:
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
#endif

;--------------------------------------------------------------------
PowerOnInit:
				MOVLB	0x00
; reset control register
				BCF	RCON,IPEN	; Disable priority levels on interrupts (16CXXX Compatibility mode)
;				BSF	RCON,IPEN	; Enable priority levels on interrupts

				CLRF	LATA
				CLRF	LATB
				CLRF	LATC
				CLRF	LATD
; initialize PORTA
; set PORTA pins operationg mode as DIGITAL I/O
				MOVLW	(1<<PCFG2)|(1<<PCFG1)
				MOVWF	ADCON1

				MOVLW	_Init_A
				MOVWF	TRISA
; initialize PORTB
				MOVLW	_Init_B
				MOVWF	TRISB
; initialized in bootloader code
; initialize PORTC
;				MOVLW	_Init_C
;				MOVWF	TRISC

				MOVLW	_Init_D
				MOVWF	TRISD

				MOVLW	_Init_E
				MOVWF	TRISE
; 
				CLRF	INTCON
; Disable Timer0 interrupt
;				BCF	INTCON,TMR0IE	; disabled by CLRF INTCON
; stop timer0
				BCF	T0CON,TMR0ON

; set low priority for INT1, INT2
				BCF	INTCON3,INT1IP
				BCF	INTCON3,INT2IP

				RETURN

;--------------------------------------------------------------------
StartBoot:
			CALL	PowerOnInit
; Reset all output registers
			CLRF	PORTD	; reset data bits
; Register 00
			MOVLW	0x00
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
			BCF	PORTB,_DC_ENABLE
; Register 01
			MOVLW	0x01
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
			BCF	PORTB,_DC_ENABLE
; Register 02
			MOVLW	0x02
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
			BCF	PORTB,_DC_ENABLE
; Register 03
			MOVLW	0x03
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
			BCF	PORTB,_DC_ENABLE
; Register 04
			MOVLW	0x04
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
			BCF	PORTB,_DC_ENABLE

#include		"bootldr.asm"
			GOTO	Start_0x0500
#if $>=0x500
	Error	"Range error"
#endif
			FILL	(RESET), (Start_0x0500-$)
;--------------------------------------------------------------------
; Bootloader:
			ORG	0x0500
Start_0x0500:
			GOTO	Start		; start
			GOTO	IntHandle	; IntHandleHigh
			GOTO	IntHandleLow	; not used - should never occur
;--------------------------------------------------------------------
IntHandle:
; the following three lines needed when used priority interrupts
			MOVFF	STATUS,Int_KeepSTATUS	; save STATUS register
			MOVFF	WREG,Int_KeepWREG	; save working register
			MOVFF	BSR,Int_KeepBSR		; save BSR register

			MOVFF	PCLATU,Int_KeepPCLATU
			MOVFF	PCLATH,Int_KeepPCLATH

			MOVFF	FSR2H,Int_KeepFSR2H	; save FSR2
			MOVFF	FSR2L,Int_KeepFSR2L	;

			CLRF	PCLATU

; select RAM bank 0 for handling routines
			MOVLB	0x00

; check if have TMR0 overflow interrupt enabled
			BTFSS	INTCON,TMR0IE
			BRA	IntHandle01
; check if have TMR0 overflow interrupt
			BTFSS	INTCON,TMR0IF
			BRA	IntHandle01
; TMR0 overflow
; disable TMR0 and clear event
#if DEBUG_NO_DS1820
		MOVLW	_Trap01
		GOTO	CriticalErrorReboot
#else
;		RCALL	DS1820_ProcessHandler
		BCF	INTCON,TMR0IF
#endif
IntHandle01:
; check if we have RX interrupts enabled
;;			BTFSC	PIE1,RCIE
;;			GOTO	RX_IntHandle
IntHandle01C:
;IntHandle02:
;			GOTO	TX_IntHandle
;IntHandle02C:
; Restore registers
			MOVFF	Int_KeepFSR2L,FSR2L	; restore FSR
			MOVFF	Int_KeepFSR2H,FSR2H

			MOVFF	Int_KeepPCLATH,PCLATH
			MOVFF	Int_KeepPCLATU,PCLATU

			MOVFF	Int_KeepBSR,BSR		; restore BSR register
			MOVFF	Int_KeepWREG,WREG	; restore working register
			MOVFF	Int_KeepSTATUS,STATUS	; restore STATUS register
			RETFIE

;--------------------------------------------------------------------
IntHandleLow:
			MOVLW	_UnexpectedInt0x18
			GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
; High priority interrupt routine
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.

HighInt:

;	*** high priority interrupt code goes here ***

		RESET	;		GOTO	Start
;		RETFIE	FAST

;--------------------------------------------------------------------
; Main program
Start:
			MOVLB	0x00
;			CLRWDT
#if !DEBUG
			CALL	PowerupDelay
			CALL	InitHW_SerialTX_RX
			CALL	T_ShowVersion
; check start type (power-on, stack error etc)
; and show result by flashing LED
			CALL	CheckStartupType
#endif
WarmStart:

;--------------------------------------------------------------------

;			CALL	ProcessME_Init
;			CALL	ProcessME_LED_Init
;			CALL	DetectTerminalActivityInit

;			CALL	EnableInterrupts

;--------------------------------------------------------------------
; Main loop is here:
MainLoop:
			CLRWDT
;			CALL	ProcessME
;			CALL	ProcessUserLED

TerminalActivityDetected00:
; Display prompt
			CALL	T_DisplayCRLF
			MOVLW	'>'
			CALL	T_SendChar
			MOVLW	' '
			CALL	T_SendChar
; enter user text to buffer
			LFSR	FSR2,TerminalTextBuffer
TerminalActivityDetected01:
;			CALL	T_GetChar
			CALL	GetByteFromTerm
			BTFSS	STATUS,Z
			GOTO	TerminalActivityDetected00	; Error
; received OK
			MOVWF	TempChar
			SUBLW	ESC
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetected00 ; TerminalActivityDetectedFinESC
			MOVF	TempChar,w
			SUBLW	CR
			BZ	TerminalActivityDetectedFinCR
			MOVF	TempChar,w
			SUBLW	BS
			BZ	TerminalActivityDetectedBS
			MOVF	TempChar,w
			RCALL	VerifyChar
			BNZ	TerminalActivityDetected01

			CALL	T_SendChar
; place current char to buffer
			MOVF	TempChar,w
			MOVWF	POSTINC2
; verify range
		MOVLW	HIGH	(TerminalTextBuffer+_TerminalTextBufferLength)
		SUBWF	FSR2H,w
		BNZ	TerminalActivityDetected02
		MOVLW	LOW	(TerminalTextBuffer+_TerminalTextBufferLength)
		SUBWF	FSR2L,w
TerminalActivityDetected02:
		BNC	TerminalActivityDetected02a
; buffer overflow (>=max)
		MOVF	POSTDEC2,w
		CLRF	POSTINC2
		MOVF	POSTDEC2,w

		MOVLW	0x08
		CALL	T_SendChar
		MOVLW	' '
		CALL	T_SendChar
		MOVLW	0x08
		CALL	T_SendChar
TerminalActivityDetected02a:
		
			BRA	TerminalActivityDetected01
TerminalActivityDetectedBS:
; verify range
		MOVLW	HIGH	(TerminalTextBuffer+0x00)
		SUBWF	FSR2H,w
		BNZ	TerminalActivityDetectedBS1
		MOVLW	LOW	(TerminalTextBuffer+0x00)
		SUBWF	FSR2L,w
		BZ	TerminalActivityDetectedBS2		; first position - do nothing
TerminalActivityDetectedBS1:
		MOVF	POSTDEC2,w

		MOVLW	0x08
		CALL	T_SendChar
		MOVLW	' '
		CALL	T_SendChar
		MOVLW	0x08
		CALL	T_SendChar
TerminalActivityDetectedBS2:
			BRA	TerminalActivityDetected01
			
TerminalActivityDetectedFinCR:
			CLRF	POSTINC2
; display string number
;$$$$$$
		CALL	T_DisplayCRLF

			LFSR	FSR2,TerminalTextBuffer
			CALL	ParseCommand
#if 0
		MOVLW	'U'
 		CALL	HW_SerialSendByteW
Loop01:
	CLRWDT
		CALL	CheckTX_Status
		BTFSS	STATUS,Z
		GOTO	Loop01

LoopRX:	CALL	CheckRX_Status
	 	MOVWF	temp
		SUBLW	0xFF
		BTFSC	STATUS,Z
		GOTO	LoopRX		; data not ready
		CALL	ReceiveByte
#endif

			BRA	MainLoop

;--------------------------------------------------------------------
; in: FSR2-command buffer (zero-terminated)
ParseCommand:
; verify "AT" prefix
			MOVF	INDF2,w
			CALL	ToUpper
			SUBLW	'A'
			BNZ	ParseCommandError
			MOVF	PREINC2,w
			CALL	ToUpper
			SUBLW	'T'
			BNZ	ParseCommandError

			MOVF	POSTINC2,w

			MOVF	INDF2,w
			CALL	ToUpper
			SUBLW	'R'
			BZ	ParseCommandATR


			BRA	ParseCommandRet
ParseCommandError:
; unrecognized command
			MOVLW	HIGH	UnrecognizedCommandMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	UnrecognizedCommandMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
ParseCommandRet:
			RETURN
;--------------------------------------------------------------------
ParseCommandATR:
			MOVF	POSTINC2,w

			MOVF	INDF2,w
			CALL	ToUpper
			SUBLW	'A'
			BZ	ParseCommandATRA
			MOVF	INDF2,w
			CALL	ToUpper
			SUBLW	'R'
			BZ	ParseCommandATRT
; check for digits
; $$$
			RETURN
;--------------------------------------------------------------------
ParseCommandATRA:
			MOVF	POSTINC2,w

			MOVF	INDF2,w
			CALL	ToUpper
			SUBLW	0x00
			BZ	ParseCommandATRA_Fin
			RETURN
ParseCommandATRA_Fin:
; Read input registers
; Register 05
			MOVLW	0x05
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
; read data
			MOVF	PORTC,w
			ANDLW	0x3F
			BTFSC	PORTB,7
			BSF	WREG,7
			BTFSC	PORTB,6
			BSF	WREG,6
; deselect register
			BCF	PORTB,_DC_ENABLE
; Keep Result L
			MOVWF	InputDataL
; Register 06
			MOVLW	0x06
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
; read data
			MOVF	PORTC,w
			ANDLW	0x3F
			BTFSC	PORTB,7
			BSF	WREG,7
			BTFSC	PORTB,6
			BSF	WREG,6
; deselect register
			BCF	PORTB,_DC_ENABLE
; Keep Result H
			MOVWF	InputDataH
; Display Result
			MOVLW	'0'
			CALL	T_SendChar
			MOVLW	'x'
			CALL	T_SendChar
			MOVF	InputDataH,w
			CALL	T_DisplayHexValue
			MOVF	InputDataL,w
			CALL	T_DisplayHexValue

			BCF	PORTB,_DC_ENABLE
			
			RETURN
;--------------------------------------------------------------------
ParseCommandATRT:
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if char is valid
; mod: temp
VerifyChar:
			MOVWF	temp
			MOVLW	' '
			SUBWF	temp,w
			BNC	VerifyCharErr
			MOVLW	0x7F
			SUBWF	temp,w
			BC	VerifyCharErr
VerifyCharOk:
			MOVF	temp,w
			BSF	STATUS,Z
			RETURN
VerifyCharErr:
			MOVF	temp,w
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
; change register of English letters to uppercase
; in: W
; out:W
ToUpper:
			MOVWF	temp
			MOVLW	'a'
			SUBWF	temp,w
			BNC	ToUpperErr
			MOVLW	'z'+1
			SUBWF	temp,w
			BC	ToUpperErr
			MOVLW	'a'-'A'
			SUBWF	temp,w
			RETURN
; no change otherwise
ToUpperErr:
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
ActLEDon:
			BSF	LATB,_ActLED
			RETURN
;--------------------------------------------------------------------
ActLEDoff:
			BCF	LATB,_ActLED
			RETURN

;--------------------------------------------------------------------
; Check if it is powerup or 'warm' reset condition
; Flash the LED accordingly:
; cold: (..), warm: (-...)
CheckStartupType:
; check RCON register

; check stack overflow
	BTFSC	STKPTR,STKFUL
	CALL	DisplayStackFullMsg

			MOVLW	HIGH	_RAM_Checksum
			SUBWF	RAM_ChecksumH,w
			BNZ	CheckStartupTypeCold
			MOVLW	LOW	_RAM_Checksum
			SUBWF	RAM_ChecksumL,w
			BNZ	CheckStartupTypeCold
; RAM checksum OK - it it warm reset (WDT or BOR etc).
#if 1
; display RAM dump on soft reset
; set error code
			MOVLW	_UnexpectedReset
			MOVWF	ErrorCode
;;			CALL	RAM_Dump
; clear RAM
			LFSR	FSR1,0x0000
ClearRAM_01:
			CLRF	POSTINC1
			MOVLW	0x06		; 0x0000..0x05FF
			SUBWF	FSR1H,w
			BNZ	ClearRAM_01

			RCALL	InitRAM_Checksum
#endif
; set flag to disable notification on warm poweron
		BSF	Flag,_DoNotNotifyOnStartup
; display warm start message
			MOVLW	HIGH	WarmPowerupMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	WarmPowerupMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
			BRA	StartupErrorFlashLED
;--------------------------------------------------------------------
; incorrect checksum - update it
CheckStartupTypeCold:
; set flag to disable notification on cold poweron
		BSF	Flag,_DoNotNotifyOnStartup
; display cold start message
			MOVLW	HIGH	ColdPowerupMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	ColdPowerupMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
			RCALL	StartupOkFlashLED
; initialize RAM checksum
InitRAM_Checksum:
			MOVLW	HIGH	_RAM_Checksum
			MOVWF	RAM_ChecksumH
			MOVLW	LOW	_RAM_Checksum
			MOVWF	RAM_ChecksumL
			RETURN
;--------------------------------------------------------------------
DisplayStackFullMsg:
; display Stack Overflow message
			MOVLW	HIGH	StackOverflowMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	StackOverflowMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
			RETURN

;--------------------------------------------------------------------
StartupOkFlashLED:
			RCALL	ShortFlash
			RCALL	ShortFlash
			RETURN
;--------------------------------------------------------------------
StartupErrorFlashLED:
			RCALL	LongFlash
			RCALL	ShortFlash
			RCALL	ShortFlash
			RCALL	ShortFlash
			RETURN

;--------------------------------------------------------------------
ShortFlash:
			RCALL	ActLEDoff
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	ActLEDon
			RCALL	Delay200ms
			RCALL	ActLEDoff
			RCALL	Delay200ms
			RETURN
;--------------------------------------------------------------------
LongFlash:
			RCALL	ActLEDon
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	ActLEDoff
			RCALL	Delay200ms
			RETURN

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
			BRA	Delay5ms_01
Delay5ms_01:
#if CLOCK==D'7372800'
; 9216 commands
			MOVLW	D'230'
			MOVWF	DelayValueL
			CLRWDT
Delay5msLoop:
			NOP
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
			CLRWDT
#else
	ERROR
#endif
			RETURN
;--------------------------------------------------------------------
; in: TBLPTRH, TBLPTRL: Message address in program memory (zero-terminated string)
; mod: ByteCounter
T_DisplayMessage:
			MOVLW	0xFF
			MOVWF	ByteCounter
T_DisplayMessage01:
			TBLRD	*+
			MOVF	TABLAT,w
			BZ	T_DisplayMessageRet
			CLRWDT
			RCALL	T_SendChar
			DECF	ByteCounter,f
			BZ	T_DisplayMessageRetErr
			BRA	T_DisplayMessage01
T_DisplayMessageRet:
			RETURN
T_DisplayMessageRetErr:
			MOVLW	_NoEndOfDataDetected
			CALL	CriticalErrorReboot
			BRA	T_DisplayMessageRet
;--------------------------------------------------------------------
T_DisplayCRLF:
			MOVLW	CR
			RCALL	T_SendChar
			MOVLW	LF
			BRA	T_SendChar
;--------------------------------------------------------------------
; Communication routines
#define HW_BAUD_RATE	D'9600'

; calculate SPBRG value = ((CLOCK/HW_BAUD_RATE)/D'16')-1
; considering BRGH=1

#define SPBRG_VALUE	((CLOCK/HW_BAUD_RATE)/D'16')-1
;--------------------------------------------------------------------
InitHW_SerialTX_RX:
; initialize SPBRG
		BSF	TXSTA,BRGH
		MOVLW	SPBRG_VALUE
		MOVWF	SPBRG
; enable async. serial port:
; RC7 as RX and RC6 as TX
		BCF	TXSTA,SYNC	; async. mode
		BCF	TRISC,6		; TRISCC6 must be cleared
		BSF	TRISC,7		; TRISC7 must be set
; disable address detection
		BCF	RCSTA,ADDEN
		BCF	RCSTA,RX9	; select 8-bit reception
; select 8-bit reception
		BCF	RCSTA,RX9
; set serial port enable bit (configures port bits as serial RX/TX)
		BSF	RCSTA,SPEN	

; if interrupts used
; set RCIE
#if 0	;HW_RX_INTERRUPT
; hardware interrupts
		BSF	PIE1,RCIE
		BSF	INTCON,PEIE
; set high priority
;		BSF	IPR1,RCIP
#else
		BCF	PIE1,RCIE
		BCF	INTCON,PEIE
#endif

; enable reception (Continuous Receive Enable bit)
		BSF	RCSTA,CREN	;

; if interrupts used
; set TXIE
#if 0	;HW_TX_INTERRUPT
; hardware interrupts
		BSF	PIE1,TXIE
		BSF	INTCON,PEIE
; set high priority
		BSF	IPR1,TXIP
#else
		BCF	PIE1,TXIE
#endif
; enable transmission
; set TXEN
		BSF	TXSTA,TXEN
		RETURN

;--------------------------------------------------------------------
; send data (waits until send operation finishes)
; in: data to send
HW_SerialSendByteW:
			MOVWF	KeepW_Send
			RCALL	HW_SerialSendByte
HW_SerialSendByteW_01:
			CLRWDT
			RCALL	HW_SerialCheckTX_Status
			BNZ	HW_SerialSendByteW_01
; data sent
			MOVF	KeepW_Send,w
			RETURN
;--------------------------------------------------------------------
; in: W: byte to send
HW_SerialSendByte:
; load data to the TXREG to start transmission
			MOVWF	TXREG
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if data sent
; out: W: {0,1}
HW_SerialCheckTX_Status:
; check if TX register is empty (data sent)
			ANDLW	0x00
; check Transmit Shift Register Status Bit (1 is TSR empty)
;			BTFSS	TXSTA,TRMT

			BTFSS	PIR1,TXIF	; 1 = The USART transmit buffer, TXREG, is empty (cleared when TXREG is written)
			ADDLW	0x01
			RETURN
;--------------------------------------------------------------------
GetByteFromTerm:
GetByteFromTermWait:
		CLRWDT
		RCALL	HW_SerialCheckRX_Status
		BNZ	GetByteFromTermWait
		BRA	HW_SerialReceiveByte

;--------------------------------------------------------------------
; should be called when data available (call HW_SerialCheckRX_Status)
; out: W: serial data
; out: zero flag is set if no errors
HW_SerialReceiveByte:
		MOVF	RCSTA,w
		MOVWF	RX_ErrorCode
; read USART receive buffer
			MOVF	RCREG,w
		MOVWF	ReceivedByte
; check for errors and clear them
	BCF	Flag,_RX_Error
		MOVLW	(1<<FERR)|(1<<OERR)
		ANDWF	RX_ErrorCode,w
; reset error condition using these instructions
		BTFSS	STATUS,Z
		BCF	RCSTA,CREN
		BTFSS	STATUS,Z
		BSF	RCSTA,CREN

		BTFSS	STATUS,Z
		BSF	Flag,_RX_Error
; load received byte to WREG
			MOVF	ReceivedByte,w
	BTFSS	Flag,_RX_Error
	BSF	STATUS,Z	; OK
	BTFSC	Flag,_RX_Error
	BCF	STATUS,Z	; Error
	RETURN

;--------------------------------------------------------------------
; out: Zero flag is set if Serial data received
HW_SerialCheckRX_Status:
		BSF	STATUS,Z	; assume that data received
		BTFSS	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		BCF	STATUS,Z	; not received
		RETURN
; data received

;--------------------------------------------------------------------
; critical error that makes no sense to continue operations
CriticalErrorReboot:
; set RAM bank0
			MOVLB	0x00
			MOVWF	ErrorCode
			CALL	DisableInterrupts
; log error number to terminal
			RCALL	DisplayCriticalError

; flash all LEDs
			MOVLW	D'50'
			MOVWF	ByteCounter
CriticalErrorReboot01:
			RCALL	ActLEDoff
			RCALL	Delay200ms
			RCALL	ActLEDon
			RCALL	Delay200ms
			DECFSZ	ByteCounter,f
			BRA	CriticalErrorReboot01

			CALL	PowerOnInit
			GOTO	WarmStart
;			RESET
;			GOTO	0x0000	; StartBoot

;--------------------------------------------------------------------
DisplayCriticalError:
			MOVWF	ErrorCode
			RCALL	CheckDuplicateErrors
			BZ	CriticalErrorRet
	CALL	DisableInterrupts	; 
		CALL	T_DisplayCRLF
		MOVLW	HIGH	ErrorMessage
		MOVWF	TBLPTRH
		MOVLW	LOW	ErrorMessage
		MOVWF	TBLPTRL
		CALL	T_DisplayMessage
			MOVF	ErrorCode,w
			CALL	T_DisplayHexValue
		CALL	T_DisplayCRLF
CriticalErrorRet:
			RETURN
;--------------------------------------------------------------------
; in: W: Error Code
; out: zero flag is set if current Error code is equal one of the two previous
; mod: ErrorCodePrev, ErrorCodePrev0
CheckDuplicateErrors:
#if 1
; this is to avoid many duplicate error messages
; compare with previous value
			MOVLB	(ErrorCodePrev>>8)
			SUBWF	ErrorCodePrev,w,BANKED
			MOVLB	0x00
			BZ	CriticalErrorRetZ
; compare with another previous value
			MOVF	ErrorCode,w
			MOVLB	(ErrorCodePrev0>>8)
			SUBWF	ErrorCodePrev0,w,BANKED
			MOVLB	0x00
			BZ	CriticalErrorRetZ
; copy 
			MOVFF	ErrorCodePrev,ErrorCodePrev0
			MOVFF	ErrorCode,ErrorCodePrev
#endif
			BCF	STATUS,Z
			RETLW	0xFF
CriticalErrorRetZ:
;			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
DisableInterrupts:
			BCF	INTCON,PEIE	; disable peripheral interrupts
			BCF	INTCON,GIEH
			BTFSC	INTCON,GIEH
			BRA	DisableInterrupts
			RETURN

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
T_DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			RCALL	DisplayHex01T
; Process lower 4 Bits
			MOVF	HexValue,w
			RCALL	DisplayHex01T
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01T:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			BRA	NumberLT
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			BRA	NumberL1T
NumberLT:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1T:
			GOTO	T_SendChar

;--------------------------------------------------------------------
T_SendChar:
			GOTO	HW_SerialSendByteW
;--------------------------------------------------------------------
T_ShowVersion:
			MOVLW	HIGH	VersionMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	VersionMessage
			MOVWF	TBLPTRL
			GOTO	T_DisplayMessage

;--------------------------------------------------------------------
VersionMessage:
			DB	'A','S'
			DB	'S','Y'
			DB	' ','C'
			DB	'o','n'
			DB	't','r'
			DB	'o','l'
			DB	'l','e'
			DB	'r',' '
			DB	VERSION_STRING01,VERSION_STRING02
			DB	VERSION_STRING03,VERSION_STRING04
			DB	VERSION_STRING05,VERSION_STRING06
			DB	VERSION_STRING07,VERSION_STRING08
			DB	VERSION_STRING09,VERSION_STRING10
			DB	CR,LF
			DB	0x00,0x00

;--------------------------------------------------------------------
WarmPowerupMessage:
			DB	CR,LF
			DB	'P','o'
			DB	'w','e'
			DB	'r',' '
			DB	'o','n'
			DB	' ','('
			DB	'w','a'
			DB	'r','m'
			DB	' ','r'
			DB	'e','s'
			DB	'e','t'
			DB	')',CR
			DB	LF,0x00
;--------------------------------------------------------------------
ColdPowerupMessage:
			DB	CR,LF
			DB	'P','o'
			DB	'w','e'
			DB	'r',' '
			DB	'o','n'
			DB	' ','('
			DB	'c','o'
			DB	'l','d'
			DB	' ','r'
			DB	'e','s'
			DB	'e','t'
			DB	')',CR
			DB	LF,0x00

;--------------------------------------------------------------------
StackOverflowMessage:
			DB	CR,LF
			DB	'S','T'
			DB	'A','C'
			DB	'K',' '
			DB	'O','V'
			DB	'E','R'
			DB	'F','L'
			DB	'O','W'
			DB	'!',CR
			DB	LF,0x00

;--------------------------------------------------------------------
ErrorMessage:
			DB	'E','r'
			DB	'r','o'
			DB	'r',':'
			DB	0x00,0x00

;--------------------------------------------------------------------
UnrecognizedCommandMessage:
			DB	CR,LF
			DB	'U','n'
			DB	'r','e'
			DB	'c','o'
			DB	'g','n'
			DB	'i','z'
			DB	'e','d'
			DB	' ','c'
			DB	'o','m'
			DB	'm','a'
			DB	'n','d'
			DB	CR,LF
			DB	0x00,0x00

;--------------------------------------------------------------------
			END
