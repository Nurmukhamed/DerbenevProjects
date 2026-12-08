;--------------------------------------------------------------------
; Project: X\Lnchk03
; Date: 2005-0524
;--------------------------------------------------------------------
#define CLOCK D'7372800'

; For PIC18 family
#define _NEXT_CMD	4	; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL	2	; length of BRA instruction for PIC18

;******************************************************************************
;   This file is a basic template for assembly code for a PIC18F6720. Copy    *
;   this file into your project directory and modify or add to it as needed.  *
;                                                                             *
;   The PIC18FXXXX architecture allows two interrupt configurations. This     *
;   template code is written for priority interrupt levels and the IPEN bit   *
;   in the RCON register must be set to enable priority levels. If IPEN is    *
;   left in its default zero state, only the interrupt vector at 0x008 will   *
;   be used and the WREG_TEMP, BSR_TEMP and STATUS_TEMP variables will not    *
;   be needed.                                                                *
;                                                                             *
;   Refer to the MPASM User's Guide for additional information on the         *
;   features of the assembler.                                                *
;                                                                             *
;   Refer to the PIC18FXX20 Data Sheet for additional information on the      *
;   architecture and instruction set.                                         *
;                                                                             *
;******************************************************************************
;                                                                             *
;    Filename:                                                                *
;    Date:                                                                    *
;    File Version:                                                            *
;                                                                             *
;    Author:                                                                  *
;    Company:                                                                 *
;                                                                             * 
;******************************************************************************
;                                                                             *
;    Files required:         P18F6720.INC                                     *
;                                                                             *
;******************************************************************************

	LIST P=18F6720, F=INHX32 ;directive to define processor and file format
#include <P18F6720.INC>	 ;processor specific variable definitions

;******************************************************************************
;Configuration bits
; The __CONFIG directive defines configuration data within the .ASM file.
; The labels following the directive are defined in the P18F6720.INC file.
; The PIC18FXX20 Data Sheet explains the functions of the configuration bits.
; Change the following lines to suit your application.

	__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _HS_OSC_1H
	__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_20_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2H, _WDT_ON_2H & _WDTPS_128_2H
	__CONFIG	_CONFIG3L, _MC_MODE_3L
	__CONFIG	_CONFIG3H, _CCP2MX_ON_3H
	__CONFIG	_CONFIG4L, _STVR_ON_4L & _LVP_OFF_4L & _DEBUG_OFF_4L
	__CONFIG	_CONFIG5L, _CP0_OFF_5L & _CP1_OFF_5L & _CP2_OFF_5L & _CP3_OFF_5L & _CP4_OFF_5L & _CP5_OFF_5L & _CP6_OFF_5L & _CP7_OFF_5L 
	__CONFIG	_CONFIG5H, _CPB_ON_5H & _CPD_OFF_5H
	__CONFIG	_CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L & _WRT4_OFF_6L & _WRT5_OFF_6L & _WRT6_OFF_6L & _WRT7_OFF_6L 
	__CONFIG	_CONFIG6H, _WRTC_OFF_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
	__CONFIG	_CONFIG7L, _EBTR0_OFF_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L &  _EBTR4_OFF_7L & _EBTR5_OFF_7L & _EBTR6_OFF_7L & _EBTR7_OFF_7L 
	__CONFIG	_CONFIG7H, _EBTRB_OFF_7H

;--------------------------------------------------------------------
;Variable definitions
; These variables are only needed if low priority interrupts are used. 
; More variables may be needed to store other special function registers used
; in the interrupt routines.

#if 0
		CBLOCK	0x060
		WREG_TEMP	;variable used for context saving 
		STATUS_TEMP	;variable used for context saving
		BSR_TEMP	;variable used for context saving
		ENDC

		CBLOCK	0x000
		EXAMPLE		;example of a variable in access RAM
		ENDC
#endif
;--------------------------------------------------------------------
;Reset vector
; This code will start executing when a reset occurs.

		ORG	0x0000

		goto	MainStart		;go to start of main code

;--------------------------------------------------------------------
#include		"const.asm"
#INCLUDE		"ram.asm"
#INCLUDE		"pins.asm"

;--------------------------------------------------------------------
;High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

		ORG	0x0008

		bra	IntHandle	;HighInt		;go to high priority interrupt routine

;--------------------------------------------------------------------
;Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

		ORG	0x0018
			GOTO	IntHandleLow	; not used - should never occur
		
;--------------------------------------------------------------------
#include "dly_p18.asm"

;	*** low priority interrupt code goes here ***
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

; check if we have RX interrupts enabled
			BTFSC	PIE1,RC1IE
			GOTO	RX1_IntHandle
IntHandle01C:
#if 0
; check if we have TX interrupts enabled
			BTFSC	PIE1,TX1IE
			GOTO	TX1_IntHandle
IntHandle01D:
#endif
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
;High priority interrupt routine
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.

HighInt:

;	*** high priority interrupt code goes here ***


		retfie	FAST

;--------------------------------------------------------------------
;Start of main program
; The main program code is placed here.
MainStart:
		CLRWDT
		CLRF	INTCON

		CALL	PoweronInit
		CALL	DisableInterrupts

		CALL	InitSerial1

	CALL	DetectTerminalActivity
;	BTFSC	STATUS,Z
;	CALL	TerminalMenu

; Flash LED
		CALL	ModemStatusLED_On
		CALL	Delay500ms
		CALL	ModemStatusLED_Off
		CALL	Delay500ms
		CALL	ModemStatusLED_On
		CALL	Delay500ms
		CALL	ModemStatusLED_Off
		CALL	Delay500ms
		CALL	ModemStatusLED_On
		CALL	Delay500ms
		CALL	ModemStatusLED_Off


	MOVLW	CR
	CALL	HW_SerialSendByteW1
	MOVLW	LF
	CALL	HW_SerialSendByteW1

		CALL	EnableInterrupts
	GOTO	TEST1
Main:
;	*** main code goes here ***
MainLoop:
		CLRWDT
		GOTO	MainLoop

;--------------------------------------------------------------------
; used only temporary for testing purpose
TEST:
		CLRWDT
		CALL	ModemStatusLED_On
		CALL	Relay0_LED_On
		CALL	Relay1_LED_On
		CALL	Delay1s
		CALL	ModemStatusLED_Off
		CALL	Relay0_LED_Off
		CALL	Relay1_LED_Off
		CALL	Delay1s
		GOTO   TEST
;--------------------------------------------------------------------
TEST1:
		CLRWDT
			CALL	RX_TX1
			CALL	RX1_QueueStatus
			BZ	Test1_01t		; empty queue
; we have data received
			CALL	GetByteFromRX1_Queue
		CALL	PutByteToTX1_Queue
Test1_01t:
		CALL	TX1_QueueStatus
		BNZ	Test1_01c
; empty queue
;		MOVLW	'U'
;		CALL	 PutByteToTX1_Queue
Test1_01c:
		GOTO   TEST1

;--------------------------------------------------------------------
#include "serial18.asm"
;--------------------------------------------------------------------
DisableInterrupts:
			BCF	INTCON,PEIE	; disable peripheral interrupts
			BCF	INTCON,GIEH
			BTFSC	INTCON,GIEH
			BRA	DisableInterrupts
; clear flag
			BCF	Flag,_InterruptsEnabled
			RETURN
;--------------------------------------------------------------------
EnableInterrupts:
			BSF	INTCON,PEIE	; enable peripheral interrupts
			BSF	INTCON,GIEH
; set flag
			BSF	Flag,_InterruptsEnabled
			RETURN
;--------------------------------------------------------------------
PoweronInit:
; disable CCP
		CLRF	CCP1CON
		CLRF	CCP2CON
; initialize PORTG
		CLRF	PORTG
		MOVLW	_Init_G
		MOVWF	TRISG
;
		BCF	TRISG,_TX1
; initialize PORTD
		CLRF	PORTD
		MOVLW	_Init_D
		MOVWF	TRISD

		RETURN

;--------------------------------------------------------------------
ModemStatusLED_On:
		BSF	LATG,_ModemStatusLED
		RETURN
;--------------------------------------------------------------------
ModemStatusLED_Off:
		BCF	LATG,_ModemStatusLED
		RETURN
;--------------------------------------------------------------------
Relay0_LED_On:
		BSF	RELAY0_PORT,_Relay0_Bit
		RETURN
;--------------------------------------------------------------------
Relay0_LED_Off:
		BCF	RELAY0_PORT,_Relay0_Bit
		RETURN
;--------------------------------------------------------------------
Relay1_LED_On:
		BSF	RELAY1_PORT,_Relay1_Bit
		RETURN
;--------------------------------------------------------------------
Relay1_LED_Off:
		BCF	RELAY1_PORT,_Relay1_Bit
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
CriticalErrorReboot:
; $$$
; to do
		RESET
;--------------------------------------------------------------------
#define	INTE_SER1_PORT	PIR1,RC1IF
#define	INTE_SER2_PORT	PIR3,RC2IF
; out: zero flag is set if terminal activity detected
DetectTerminalActivity:
			CALL	ME_ClearElapsedTime
			CALL	ME_SetTerminalTimeout
DetectTerminalActivity01:
		CLRWDT
		BTFSC	INTE_SER1_PORT	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		BRA	DetectTerminalActivityOk

		CALL	ME_IncTime_TimeoutCheck
		BZ	DetectTerminalActivityNone

		GOTO	DetectTerminalActivity01
DetectTerminalActivityOk:
		MOVF	RCREG1,W	; $$$ change to RCREG2 later
; terminal activity detected
			BSF	STATUS,Z
			RETLW	0x00
DetectTerminalActivityNone:
; terminal activity is not detected
			BCF	STATUS,Z
			RETLW	0xFF

#if 0
;--------------------------------------------------------------------
_ME_WaitDataTimeout		EQU	D'40000'		;
_ME_WaitDataTimeoutG		EQU	D'0'
ME_SetWaitDataTimeout:
			MOVLW	_ME_WaitDataTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_WaitDataTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_WaitDataTimeout
			MOVWF	ME_TimeoutL
			RETURN
#endif
;--------------------------------------------------------------------
_TerminalTimeout		EQU	D'15000'		;
_TerminalTimeoutG		EQU	D'10'
ME_SetTerminalTimeout:
			MOVLW	_TerminalTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_TerminalTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_TerminalTimeout
			MOVWF	ME_TimeoutL
			RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ME_ClearElapsedTime:
			CLRF	ME_ElapsedTimeG
			CLRF	ME_ElapsedTimeH
			CLRF	ME_ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
ME_IncElapsedTime:
			INCFSZ	ME_ElapsedTimeL,f
			BRA	ME_IE0
			INCFSZ	ME_ElapsedTimeH,f
			BRA	ME_IncElapsedTimeRet
			INCF	ME_ElapsedTimeG,f
			RETURN
ME_IE0:
			BRA	ME_IncElapsedTimeRet
ME_IncElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
ME_IncTime_TimeoutCheck:
			RCALL	ME_IncElapsedTime
;			BRA	ME_TimeoutCheck
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
ME_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	ME_TimeoutG,w		;
			SUBWF	ME_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BNZ	ME_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	ME_TimeoutH,w		;
			SUBWF	ME_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BNZ	ME_TE_TimeoutL
; Compare lower bytes
			MOVF	ME_TimeoutL,W		;
			SUBWF	ME_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BNC	ME_TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
ME_Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ME_TE_TimeoutG:
			BRA	ME_TE_TimeoutG1
ME_TE_TimeoutG1:
			NOP
ME_TE_TimeoutL:
			NOP
			BNC	ME_TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ME_TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0x01

;--------------------------------------------------------------------
T_DisplayCRLF:
			MOVLW	CR
			RCALL	T_SendChar
			MOVLW	LF
			BRA	T_SendChar
;--------------------------------------------------------------------
; activity on PC terminal detected
TerminalMenu:
;			RCALL	DisableInterrupts
; disable all tasks
; Display welcome message
			MOVLW	HIGH	TerminalStartMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	TerminalStartMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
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
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedFinT
			MOVWF	TempChar
			SUBLW	ESC
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedFinESC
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
			CALL	GetCommandNumber
			MOVWF	temp
			MOVLW	0xFF
			SUBWF	temp,w
			BNZ	TAD_001
; unrecognized command
			MOVLW	HIGH	UnrecognizedCommandMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	UnrecognizedCommandMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
			BRA	TerminalActivityDetectedFin
; valid command detected
TAD_001:
;			MOVLW	_HelpNum
;			SUBWF	temp,w
;			BNZ	TAD_002
; show help
;			BRA	TAD_003a
;TAD_002:
;			MOVLW	_QuestionNum
;			SUBWF	temp,w
;			BNZ	TAD_003
; show help
;TAD_003a:
;			MOVLW	HIGH	HelpCommandMessage
;			MOVWF	TBLPTRH
;			MOVLW	LOW	HelpCommandMessage
;			MOVWF	TBLPTRL
;			CALL	T_DisplayMessage
;			BRA	TerminalActivityDetectedFin
TAD_003:
			MOVLW	_VerNum
			SUBWF	temp,w
			BNZ	TAD_004
; show version
			CALL	T_ShowVersion
			BRA	TerminalActivityDetectedFin
TAD_004:
;			MOVLW	_DumpNum
;			SUBWF	temp,w
;			BNZ	TAD_004a
; Memory (RAM) dump
;			CALL	DisableInterrupts
;			CALL	RAM_Dump
;			BRA	TerminalActivityDetectedFin
TAD_004a:
			MOVLW	_SetNum
			SUBWF	temp,w
			BNZ	TAD_005
; 'set' command
;	update pointer to beginning address of the parameter
		MOVFF	StringAddressH,FSR2H
		MOVFF	StringAddressL,FSR2L
; check if we have valid delimeter (' ')
		MOVF	POSTDEC2,w
		MOVF	POSTINC2,w
		SUBLW	' '
		BNZ	TAD004a
			CALL	GetParameterProperties
			MOVWF	temp
			MOVLW	0xFF
			SUBWF	temp,w
			BZ	TAD004b
; parameter name successfully recognized
; 'set' command
#if 1
;	update pointer to beginning address of the parameter
		MOVFF	StringAddressH,FSR2H
		MOVFF	StringAddressL,FSR2L
; check if we have valid delimeter ('=')
		MOVF	POSTDEC2,w
		MOVF	POSTINC2,w
		SUBLW	'='
		BNZ	TAD004c
; parse parameter value and write to EEPROM if success
;	MOVF	temp,w
;	CALL	T_DisplayHexValue
		CALL	ParseTermParam
		BZ	TAD004d
#endif
	MOVFF	EE_AddressH,WREG
	CALL	T_DisplayHexValue
	MOVFF	EE_AddressL,WREG
	CALL	T_DisplayHexValue
	MOVFF	ParameterType,WREG
	CALL	T_DisplayHexValue
			CALL	PrintOkMessage
			BRA	TerminalActivityDetectedFin
TAD004d:	; error parsing command parameter name
TAD004c:	; '=' symbol expected
TAD004a:	; space symbol expected
TAD004b:	; unrecognized parameter
			CALL	PrintErrorMessage
			GOTO	TerminalActivityDetectedFin
TAD_005:
			MOVLW	_ShowNum
			SUBWF	temp,w
			BNZ	TAD_006
; 'show' command
;	update pointer to beginning address of the parameter
		MOVFF	StringAddressH,FSR2H
		MOVFF	StringAddressL,FSR2L
; check if we have valid delimeter (' ')
		MOVF	POSTDEC2,w
		MOVF	POSTINC2,w
		SUBLW	' '
		BNZ	TAD005a
			CALL	GetParameterProperties
			MOVWF	temp
			MOVLW	0xFF
			SUBWF	temp,w
			BZ	TAD005b
; parameter name successfully recognized
			MOVF	temp,w
			CALL	PrintParameterProperties

			BRA	TerminalActivityDetectedFin
TAD005a:	; ' ' expected
TAD005b:	; error parsing command parameter name
			CALL	PrintErrorMessage
			BRA	TerminalActivityDetectedFin
TAD_006:
;			MOVLW	_ClearEEPROM
;			SUBWF	temp,w
;			BNZ	TAD_007
;
;			RCALL	EraseExtEEPROM
;			BRA	TerminalActivityDetectedFin
;TAD_007:
;			MOVLW	_NotifyNum
;			SUBWF	temp,w
;			BNZ	TAD_008
; 'Notify' command
;			CALL	ProcessNotifyConfig
;			GOTO	TerminalActivityDetectedFin
;TAD_008:
;	MOVLW	'U'
TerminalActivityDetectedFin:
;			CALL	T_DisplayHexValue
			BRA	TerminalActivityDetected00
TerminalActivityDetectedFinT:
; Display timeout message
			MOVLW	HIGH	TerminalTimeoutMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	TerminalTimeoutMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
TerminalActivityDetectedFinESC:
TerminalMenuExit:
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
; Get current byte from terminal
; Z=1 if timeout
_Timeout		EQU	0xFFFF	; 0xFFFFFF is about 2min 34sec @ 7.3728MHz resonator
_TimeoutG		EQU	0xFF	; 
GetByteFromTerm:
; Set timeout value
			MOVLW	_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout
			MOVWF	TimeoutL
GetByteFromTerm01:
			GOTO	GetByteFromTerm01a
GetByteFromTerm01a:
			GOTO	GetByteFromTerm01b
GetByteFromTerm01b:
			CLRWDT
		BTFSC	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
			BRA	GetByteFromTerm03
; still no data
; Check timeout
			DECF	TimeoutL,f
			MOVLW	0xFF
			SUBWF	TimeoutL,w
			BTFSS	STATUS,Z
			BRA	GetByteFromTerm01	; continue waiting
			DECF	TimeoutH,f
			MOVLW	0xFF
			SUBWF	TimeoutH,w
			BTFSS	STATUS,Z
			BRA	GetByteFromTerm01	; continue waiting
			DECF	TimeoutG,f
			MOVLW	0xFF
			SUBWF	TimeoutG,w
			BTFSS	STATUS,Z
			BRA	GetByteFromTerm01	; continue waiting
; timeout expired
			BSF	STATUS,Z
			BRA	GetByteFromTermFin
GetByteFromTerm03:
; get data
			MOVF	RCREG,w
GetChar_Ret:
			BCF	STATUS,Z
;			BRA	GetByteFromTermFin
GetByteFromTermFin:
			RETURN

;--------------------------------------------------------------------
; in: FSR2: string address (delimeter is ' ' or CR, or 0x00)
; out: W: string number (position number from program memory table DeviceCommandsTable)
; or 0xFF if not found
; out: StringAddressH, StringAddressL
; mod: StringNumber
GetCommandNumber:
; Keep FSR2
			MOVFF	FSR2H,GPN_KeepFSR2H
			MOVFF	FSR2L,GPN_KeepFSR2L

			CLRF	StringNumber
GetCommandNumberNext00:
			MOVLW	HIGH	DeviceCommandsTable
			MOVWF	TBLPTRH
			MOVLW	LOW	DeviceCommandsTable
			MOVWF	TBLPTRL
; *2 (ME_CMD_TableSize)
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	StringAddressL
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	StringAddressH
; set pointer to desired data
			MOVF	StringAddressH,w
			MOVWF	TBLPTRH
			MOVF	StringAddressL,w
			MOVWF	TBLPTRL
; verify if end of table
			MOVF	StringAddressL,w
			IORWF	StringAddressH,w
			BZ	GetCommandNumberRetNone
; test - get table data
GetCommandNumberNext00a:
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			CALL	ToUpper
			MOVWF	TempChar	; char from table
			MOVF	POSTINC2,w
			CALL	ToUpper
;@@@
			MOVWF	temp
			MOVF	temp,w
			BZ	GetCommandNumberRetOkP	; end of typed string
			MOVLW	' '
			SUBWF	temp,w
			BZ	GetCommandNumberRetOkP	; end of typed string
			MOVLW	CR
			SUBWF	temp,w
			BZ	GetCommandNumberRetOkP	; end of typed string
			MOVF	temp,w
			BRA	GetCommandNumberNext00b
GetCommandNumberRetOkP:
; end of typed string should correspond to termination (0x00) of string in program memory
			MOVF	TempChar,f
			BZ	GetCommandNumberRetOk
			GOTO	GetCommandNumberRetNone
GetCommandNumberNext00b:
;@@@
			CPFSEQ	TempChar
			BRA	GetCommandNumberNext01
; current char verified ok
; continue to verify next char
			BRA	GetCommandNumberNext00a
; current string not verified, try next
GetCommandNumberNext01:
			INCF	StringNumber,f
			BZ	GetCommandNumberRetNone	; overflow
; Restore FSR2
			MOVFF	GPN_KeepFSR2H,FSR2H
			MOVFF	GPN_KeepFSR2L,FSR2L
			BRA	GetCommandNumberNext00	; next string
GetCommandNumberRetNone:
; set current pointer position
			MOVLW	0xFF
			MOVWF	StringNumber
			BRA	GetCommandNumberRetOk
GetCommandNumberRetOk:
; set current pointer position
			MOVFF	FSR2H,StringAddressH
			MOVFF	FSR2L,StringAddressL
; Restore FSR2
			MOVFF	GPN_KeepFSR2H,FSR2H
			MOVFF	GPN_KeepFSR2L,FSR2L

			MOVF	StringNumber,w
			RETURN
;--------------------------------------------------------------------
; Device terminal commands
#define SIZEOF_WORD	2
DeviceCommandsTable:
_ShowNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			DW	_Show
_SetNum			EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			DW	_Set
_VerNum			EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			DW	_Ver
; End of table
			DW	0x0000

;--------------------------------------------------------------------
_Show:
			DB	's','h'
			DB	'o','w'
			DB	0x00,0x00
;--------------------------------------------------------------------
_Set:
			DB	's','e'
			DB	't',0x00
;--------------------------------------------------------------------
_Ver:
			DB	'v','e'
			DB	'r',0x00

;--------------------------------------------------------------------
;End of program

		END
