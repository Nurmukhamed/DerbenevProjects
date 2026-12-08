; Date: 2004-0707
;------- Project 'LNCHK02' -------
; Status: initial

#define CLOCK	D'11059200'	; 11.0592MHz
#define	PIC18F252	1
#define VERSION_STRING01	'2'
#define VERSION_STRING02	'0'
#define VERSION_STRING03	'0'
#define VERSION_STRING04	'4'
#define VERSION_STRING05	'-'
#define VERSION_STRING06	'0'
#define VERSION_STRING07	'7'
#define VERSION_STRING08	'0'
#define VERSION_STRING09	'7'
#define VERSION_STRING10	'a'

#define HW_RX_INTERRUPT	1
#define HW_TX_INTERRUPT	0
#define	CD_TEST	0	; 1 in ONLY FOR TESTING

#if PIC18F252
#define _NEXT_CMD	4	; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL	2	; length of BRA instruction for PIC18
#else
;#define _NEXT_CMD	1	; length of GOTO instruction for PIC16
#endif

#define DEBUG	0

			TITLE	"PROJECT"

			LIST P=18F252

#include <p18f252.inc>        ; processor specific variable definitions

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
	__CONFIG	_CONFIG5H, _CPB_OFF_5H & _CPD_OFF_5H
;	__CONFIG	_CONFIG5H, _CPB_ON_5H & _CPD_OFF_5H
	__CONFIG	_CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L 

	__CONFIG	_CONFIG6H, _WRTC_OFF_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
;	__CONFIG	_CONFIG6H, _WRTC_ON_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
; Configuration registers (300000-3000FFh) write protected
; This bit is read only, and cannot be changed in User mode.

	__CONFIG	_CONFIG7L, _EBTR0_ON_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L

;	__CONFIG	_CONFIG7H, _EBTRB_OFF_7H
	__CONFIG	_CONFIG7H, _EBTRB_ON_7H
; Boot Block (000000-0001FFh) protected from Table Reads executed in other blocks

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

			GOTO	IntHandle	; IntHandleHigh
;			bra	HighInt		; go to high priority interrupt routine

;--------------------------------------------------------------------
; Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

			ORG	0x0018
		RESET
;			GOTO	Start_0x0500+_NEXT_CMD*2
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

IntHandle01:
; check if we have RX interrupts enabled
			BTFSC	PIE1,RCIE
			GOTO	RX_IntHandle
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
#include	"ser_hw02.asm"
;--------------------------------------------------------------------
#include	"ee_param.asm"
;--------------------------------------------------------------------
#include	"eeprom.asm"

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
; Reboot
;			RESET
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
Start:
#if 0
	CALL	SensorProcessInit
a0:
	CALL	SensorProcess
	goto	a0
	MOVLW	0xF0
	MOVWF	SensorProcessFlags
aa: clrwdt
	CALL	DecSP_Counter
	goto	aa
#endif
			MOVLB	0x00
			CLRWDT
			CALL	PowerOnInit

			CALL	RelayOff
			CALL	InitHW_SerialTX_RX
	CALL	DetectTerminalActivity
	BTFSC	STATUS,Z
	CALL	TerminalMenu

			CALL	StartupLED_Flash
; initialize
			MOVLW	_USER_LED_Ready
			MOVWF	USER_LED_State
			ADDLW	0x01
			MOVWF	USER_LED_StatePrev
			CALL	SensorProcessInit
			CALL	ModemProcessInit
			CALL	ResetSensorChangesFlags
#if 0
; TEST
		MOVLW	'1'
		CALL	PutByteToRX_Queue	;
		MOVLW	'2'
		CALL	PutByteToRX_Queue	;
		MOVLW	'3'
		CALL	PutByteToRX_Queue	;
		MOVLW	'4'
		CALL	PutByteToRX_Queue	;
		MOVLW	'5'
		CALL	PutByteToRX_Queue	;
		MOVLW	'6'
		CALL	PutByteToRX_Queue	;
		MOVLW	'7'
		CALL	PutByteToRX_Queue	;
		MOVLW	'8'
		CALL	PutByteToRX_Queue	;
		MOVLW	'9'
		CALL	PutByteToRX_Queue	;
		MOVLW	'A'
		CALL	PutByteToRX_Queue	;
		MOVLW	'B'
		CALL	PutByteToRX_Queue	;
		MOVLW	'C'
		CALL	PutByteToRX_Queue	;
		MOVLW	'D'
		CALL	PutByteToRX_Queue	;
		MOVLW	'E'
		CALL	PutByteToRX_Queue	;
		MOVLW	'F'
		CALL	PutByteToRX_Queue	;
		MOVLW	'0'
		CALL	PutByteToRX_Queue	;
		MOVLW	'+'
		CALL	PutByteToRX_Queue	;
		MOVLW	'-'
		CALL	PutByteToRX_Queue	;
		MOVLW	'a'
		CALL	PutByteToRX_Queue	;
		MOVLW	's'
		CALL	PutByteToRX_Queue	;
		MOVLW	'd'
		CALL	PutByteToRX_Queue	;
		MOVLW	'f'
		CALL	PutByteToRX_Queue	;
		GOTO	$
#endif

		CLRF	SensorNumber
			CALL	EnableInterrupts
			CALL	ProcessUserLED_Init
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	ProcessUserLED
#if 1
			INCF	SensorNumber,f
			MOVLW	D'64'
			SUBWF	SensorNumber,w
			BTFSC	STATUS,Z
			CLRF	SensorNumber

			MOVF	SensorNumber,f
			BTFSC	STATUS,Z
			CALL	SensorProcess

			CALL	ModemProcess
#endif
;		CALL	SerialTest
#if 0
	CALL	ReadSensorState
	BTFSS	STATUS,Z
	CALL	RelayOn
	CALL	ReadSensorState
	BTFSC	STATUS,Z
	CALL	RelayOff
#endif
			GOTO	MainCycle
;--------------------------------------------------------------------
ProcessUserLED_Init:
			CALL	UpdateUSER_LED_Init
			RETURN
;--------------------------------------------------------------------
UpdateUSER_LED_Init:
			MOVLW	_USER_LED_Ready
			MOVWF	USER_LED_State
			RCALL	SetUSER_LED_OnTimeout
			RCALL	ClearUSER_LED_ElapsedTime
			RETURN
;--------------------------------------------------------------------
ProcessUserLED:
			GOTO	UpdateUSER_LED
;			RETURN

;--------------------------------------------------------------------
; Sets timing value depending on USER_LED_State
SetUSER_LED_OffTimeout:
; check USER_LED_State range
			MOVLW	_MaxUSER_LED_State
			SUBWF	USER_LED_State,w
			BTFSC	STATUS,C
			GOTO	SetUSER_LED_OnTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	USER_LED_OFF_Table
			MOVWF	TBLPTRH
			MOVLW	LOW	USER_LED_OFF_Table
			MOVWF	TBLPTRL
			BRA	SetUSER_LED_OnTimeout01
;--------------------------------------------------------------------
; Sets timing value depending on ME_LED_State
SetUSER_LED_OnTimeout:
; check ME_LED_State range
			MOVLW	_MaxUSER_LED_State
			SUBWF	USER_LED_State,w
			BTFSC	STATUS,C
			GOTO	SetUSER_LED_OnTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	USER_LED_ON_Table
			MOVWF	TBLPTRH
			MOVLW	LOW	USER_LED_ON_Table
			MOVWF	TBLPTRL
SetUSER_LED_OnTimeout01:
; *4 (ME_LED_ON_TableSize)
			MOVF	USER_LED_State,w
		ADDWF	USER_LED_State,w
		ADDWF	USER_LED_State,w
		ADDWF	USER_LED_State,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f

; test - get table data
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	USER_LED_TimeoutL

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	USER_LED_TimeoutH

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	USER_LED_TimeoutG
			RETURN
SetUSER_LED_OnTimeout_Err:
		MOVLW	_USER_LED_StateOutOfRangeError
		CALL	CriticalErrorReboot
			RETURN
;--------------------------------------------------------------------
_UserLED_Unit100ms	EQU	0x00E8*4
USER_LED_ON_Table:
; 0
			DB	0x01,0x00
			DB	0x00,0x00
; 1
			DW	D'1'*_UserLED_Unit100ms
			DB	0x00,0x00
; 2
			DW	D'10'*_UserLED_Unit100ms
			DB	0x00,0x00
; 3
			DW	D'25'*_UserLED_Unit100ms
			DB	0x00,0x00
; 4
			DW	D'5'*_UserLED_Unit100ms
			DB	0x00,0x00
; 5
			DW	D'2'*_UserLED_Unit100ms
			DB	0x00,0x00
; 6
			DW	D'1'*_UserLED_Unit100ms
			DB	0x00,0x00
;--------------------------------------------------------------------
USER_LED_OFF_Table:
; 0
			DB	0xFF,0xFF
			DB	0xFF,0x00
; 1
			DW	D'50'*_UserLED_Unit100ms
			DB	0x00,0x00
; 2
			DW	D'1'*_UserLED_Unit100ms
			DB	0x00,0x00
; 3
			DW	D'25'*_UserLED_Unit100ms
			DB	0x00,0x00
; 4
			DW	D'5'*_UserLED_Unit100ms
			DB	0x00,0x00
; 5
			DW	D'2'*_UserLED_Unit100ms
			DB	0x00,0x00
; 6
			DW	D'1'*_UserLED_Unit100ms
			DB	0x00,0x00
			
;--------------------------------------------------------------------
UpdateUSER_LED:
			MOVF	USER_LED_StatePrev,w
			SUBWF	USER_LED_State,w
			BTFSS	STATUS,Z
			GOTO	UpdateUSER_LED_01

			CALL	IncUSER_LED_ElapsedTime
			CALL	USER_LED_TimeoutCheck
			BTFSC	STATUS,Z
			BRA	ToggleUSER_LED_T
			RETURN
; force immediate update on status change
UpdateUSER_LED_01:
			MOVFF	USER_LED_State,USER_LED_StatePrev
;--------------------------------------------------------------------
ToggleUSER_LED_T:
			CALL	ClearUSER_LED_ElapsedTime
			BTG	LATA,_ActLED

			BTFSS	LATA,_ActLED
			CALL	SetUSER_LED_OffTimeout
			BTFSC	LATA,_ActLED
			CALL	SetUSER_LED_OnTimeout
			RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearUSER_LED_ElapsedTime:
			CLRF	USER_LED_ElapsedTimeG
			CLRF	USER_LED_ElapsedTimeH
			CLRF	USER_LED_ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncUSER_LED_ElapsedTime:
			INCFSZ	USER_LED_ElapsedTimeL,f
			GOTO	UserLED_IE0
			INCFSZ	USER_LED_ElapsedTimeH,f
			GOTO	IncUserLED_ElapsedTimeRet
			INCF	USER_LED_ElapsedTimeG,f
			RETURN
UserLED_IE0:
			GOTO	IncUserLED_ElapsedTimeRet
IncUserLED_ElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
USER_LED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	USER_LED_TimeoutG,w		;
			SUBWF	USER_LED_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BNZ	UserLED_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	USER_LED_TimeoutH,w		;
			SUBWF	USER_LED_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BNZ	UserLED_TE_TimeoutL
; Compare lower bytes
			MOVF	USER_LED_TimeoutL,W		;
			SUBWF	USER_LED_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BNC	UserLED_TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
UserLED_Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
UserLED_TE_TimeoutG:
			BRA	UserLED_TE_TimeoutG1
UserLED_TE_TimeoutG1:
			NOP
UserLED_TE_TimeoutL:
			NOP
			BNC	UserLED_TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
UserLED_TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0x01
;--------------------------------------------------------------------
EnableInterrupts:
			BSF	INTCON,PEIE	; enable peripheral interrupts
			BSF	INTCON,GIEH
			RETURN

;--------------------------------------------------------------------
SendOk:
		MOVLW	CR
		CALL	PutByteToTX_Queue	;
		MOVLW	LF
		CALL	PutByteToTX_Queue	;
		MOVLW	'O'
		CALL	PutByteToTX_Queue	;
		MOVLW	'K'
		CALL	PutByteToTX_Queue	;
		MOVLW	CR
		CALL	PutByteToTX_Queue	;
		MOVLW	LF
		CALL	PutByteToTX_Queue	;
			RETURN
;--------------------------------------------------------------------
ModemProcess:
			MOVLW	_NumberOfModemProcessStates
			SUBWF	ModemProcessState,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	ModemProcessBranchError		; C=0 if (-)
			MOVF	ModemProcessState,w
			MOVWF	OffsetL
			CLRF	OffsetH
#if _NEXT_CMD==4
; multiply by 4
				BCF	STATUS,C
				RLCF	OffsetL,f
				RLCF	OffsetH,f
				RLCF	OffsetL,f
				RLCF	OffsetH,f
#else
		ERROR
#endif
				MOVLW	LOW ModemProcessBranchTable	;
				ADDWF	OffsetL,f		;
				MOVLW	HIGH ModemProcessBranchTable
				ADDWFC	OffsetH,w
				MOVWF	PCLATH
				MOVF	OffsetL,w		
				MOVWF	PCL			; load computed offset in PCL
ModemProcessBranchTable:
_MP_Init		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	ModemProcessInit
_MP_ModemInit01		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ModemInit01
_MP_ModemInit02		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ModemInit02
_MP_WaitCD		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_WaitCD
_MP_CD_Active		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_CD_Active
_MP_VerifyPassword01	EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_VerifyPassword01
_MP_VerifyPassword02	EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_VerifyPassword02
_MP_ModemCheck01	EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ModemCheck01
_MP_ModemCheck02	EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ModemCheck02
_MP_ModemDial01		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ModemDial01
_MP_ModemDial02		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ModemDial02
_MP_ExpectConnect01	EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ExpectConnect01
_MP_ExpectConnect02	EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ExpectConnect02
_MP_SendSensorStatus	EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_SendSensorStatus
_MP_ResetDTR_01		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ResetDTR_01
_MP_ResetDTR_02		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ResetDTR_02
_ME_PauseState01		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
				GOTO	ME_PauseState01				; 
_ME_PauseState02		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
				GOTO	ME_PauseState02				; 
ModemProcessBranchTableEnd	EQU	$
_NumberOfModemProcessStates	EQU	(ModemProcessBranchTableEnd-ModemProcessBranchTable)/_NEXT_CMD
;--------------------------------------------------------------------
ModemProcessBranchError:
			MOVLW	_MP_BranchError
			GOTO	CriticalError
;--------------------------------------------------------------------
; in: W: ME_State to go after "pause" (idle loops)
ME_PauseStateInit:
			MOVFF	WREG,ME_PauseStateToKeep
			MOVLW	_ME_PauseState01
			CALL	SetME_ProcessState
; do not log process change
;			MOVFF	ME_ProcessState,ME_ProcessStatePrev
			RETURN
;--------------------------------------------------------------------
ME_PauseState01:
			CALL	ME_SetME_IntercommandTimeout
			CALL	ME_ClearElapsedTime

			MOVLW	_ME_PauseState02
			CALL	SetME_ProcessState
; do not log process change
;			MOVFF	MP_ProcessState,MP_ProcessStatePrev
			RETURN
;--------------------------------------------------------------------
ME_PauseState02:
			CALL	RX_TX
			CALL	RX_QueueStatus
			BZ	ME_PauseState02t		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
;		CALL	QT_SendCharME_Resp
ME_PauseState02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_PauseState02_Ret	; continue to wait
; timeout
; change to the next state
			MOVFF	ME_PauseStateToKeep,WREG
			CALL	SetME_ProcessState
; do not log process change
;			MOVFF	ME_ProcessState,ME_ProcessStatePrev
ME_PauseState02_Ret:
			RETURN
;--------------------------------------------------------------------
SetME_ProcessState:
			MOVWF	ModemProcessState
			RETURN
;--------------------------------------------------------------------
ModemProcessInit:
			CALL	ActivateDTR
			MOVLW	_MP_ModemInit01
			MOVWF	ModemProcessState
			CALL	ParseModemAnswerInit
			RETURN
;--------------------------------------------------------------------
MP_ModemInit01:
; read dial attempts
		MOVLW	HIGH	_EEi_Retries
		MOVWF	EE_AddressH
		MOVLW	LOW	_EEi_Retries
		MOVWF	EE_AddressL
			CALL	IntEE_Read
			MOVWF	DialoutRetryCounter

; Check if ME is available
; send "ATS0=1" command
		MOVLW	CR
		CALL	PutByteToTX_Queue	;
		MOVLW	'a'
		CALL	PutByteToTX_Queue	;
		MOVLW	't'
		CALL	PutByteToTX_Queue	;
		MOVLW	's'
		CALL	PutByteToTX_Queue	;
		MOVLW	'0'
		CALL	PutByteToTX_Queue	;
		MOVLW	'='
		CALL	PutByteToTX_Queue	;
		MOVLW	'1'
		CALL	PutByteToTX_Queue	;
		MOVLW	CR
		CALL	PutByteToTX_Queue	;

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime

			CALL	ExpectOK_Init
			BCF	Flag,_ResponseReceived
			BCF	Flag,_Passed
; change state
			MOVLW	_MP_ModemInit02
			MOVWF	ModemProcessState
			RETURN
;--------------------------------------------------------------------
MP_ModemInit02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX
			CALL	RX_QueueStatus
			BZ	MP_ModemInit02t		; empty queue
; we have data received
			BSF	Flag,_ResponseReceived
			CALL	GetByteFromRX_Queue
;		CALL	QT_SendCharME_Resp
			CALL	ExpectOK
			BZ	MP_ModemInit02_OK
MP_ModemInit02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	MP_ModemInit02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	Flag,_ResponseReceived
			BRA	MP_ModemInit02_Nothing
;			BTFSS	Flag,_Passed
;			BRA	MP_ModemInit02_Err
MP_ModemInit02_OK:
; OK received
			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
		MOVLW	_USER_LED_Ready
		MOVWF	USER_LED_State
; change state
			MOVLW	_MP_WaitCD
			GOTO	ME_PauseStateInit	; pause (idle loops), then specified state
;			GOTO	SetME_ProcessState
MP_ModemInit02_Err:
; ME Response is not 'OK'
MP_ModemInit02_Nothing:
; go there anyway
		GOTO	MP_ModemInit02_OK
;			GOTO	NoME_Response
MP_ModemInit02_Ret:
			RETURN
;--------------------------------------------------------------------
MP_WaitCD:
		CALL	ActivateDTR

			CALL	RX_TX
			CALL	RX_QueueStatus
			BTFSC	STATUS,Z
			GOTO	MP_WaitCD_02t		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
;			CALL	PutByteToTX_Queue
MP_WaitCD_02t:

			CALL	ReadCD_State
			BTFSS	STATUS,Z
			GOTO	MP_WaitCD_01
; CD is not active, wait for line sensor changes
#if 1
		CALL	CheckSensorStateChanges
		BTFSC	STATUS,Z
		GOTO	MP_WaitCD_03
; sensor changes detected, initialize dialup process
; if we have retries
		MOVF	DialoutRetryCounter,f
		BZ	MP_WaitCD_02f

		MOVLW	_MP_ModemCheck01
			MOVWF	ModemProcessState

		MOVLW	_USER_LED_Activated
		MOVWF	USER_LED_State

			GOTO	MP_WaitCD_Ret
MP_WaitCD_02f:
			GOTO	MP_WaitCD_Ret

MP_WaitCD_03:
#endif
			GOTO	MP_WaitCD_Ret
; CD is active, change state
MP_WaitCD_01:
		MOVLW	_USER_LED_Alarm
		MOVWF	USER_LED_State
			MOVLW	_MP_CD_Active
			MOVWF	ModemProcessState
;			GOTO	MP_WaitCD_Ret
MP_WaitCD_Ret:
			RETURN
;--------------------------------------------------------------------
MP_CD_Active:
			CALL	ReadCD_State
			BTFSS	STATUS,Z
			GOTO	MP_CD_Active01
; CD is not active, wait for line sensor changes
		MOVLW	_USER_LED_Ready
		MOVWF	USER_LED_State
			MOVLW	_MP_WaitCD
			MOVWF	ModemProcessState
			GOTO	MP_CD_ActiveRet
MP_CD_Active01:
			CALL	RX_TX
			CALL	RX_QueueStatus
			BTFSC	STATUS,Z
			GOTO	MP_CD_Active02t		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
;			CALL	PutByteToTX_Queue
			CALL	ParseModemAnswerOn
			CALL	ParseModemAnswerOff
			CALL	ParseModemAnswerSh
MP_CD_Active02t:
#if 1
		CALL	CheckSensorStateChanges
		BTFSC	STATUS,Z
		GOTO	MP_CD_Active03
		CALL	SendChangeMessage
		CALL	ResetSensorChangesFlags
MP_CD_Active03:
#endif
MP_CD_ActiveRet:
			RETURN
;--------------------------------------------------------------------
MP_VerifyPassword01:
		MOVLW	CR
		CALL	PutByteToTX_Queue	;
		MOVLW	LF
		CALL	PutByteToTX_Queue	;
		MOVLW	'P'
		CALL	PutByteToTX_Queue	;
		MOVLW	'a'
		CALL	PutByteToTX_Queue	;
		MOVLW	's'
		CALL	PutByteToTX_Queue	;
		MOVLW	's'
		CALL	PutByteToTX_Queue	;
		MOVLW	'w'
		CALL	PutByteToTX_Queue	;
		MOVLW	'o'
		CALL	PutByteToTX_Queue	;
		MOVLW	'r'
		CALL	PutByteToTX_Queue	;
		MOVLW	'd'
		CALL	PutByteToTX_Queue	;
		MOVLW	':'
		CALL	PutByteToTX_Queue	;

			MOVLW	_MP_VerifyPassword02
			MOVWF	ModemProcessState
			RETURN
;--------------------------------------------------------------------
MP_VerifyPassword02:
			RETURN
;--------------------------------------------------------------------
MP_ModemCheck01:

			CALL	ReadCD_State
			BTFSC	STATUS,Z
			GOTO	MP_ModemCheck00
; CD is active
		MOVLW	_USER_LED_Alarm
		MOVWF	USER_LED_State
			MOVLW	_MP_CD_Active
			MOVWF	ModemProcessState
			RETURN
MP_ModemCheck00:
; Check if ME is available
; send "ATZ" command
		MOVLW	CR
		CALL	PutByteToTX_Queue	;
		MOVLW	'a'
		CALL	PutByteToTX_Queue	;
		MOVLW	't'
		CALL	PutByteToTX_Queue	;
		MOVLW	'z'
		CALL	PutByteToTX_Queue	;
		MOVLW	CR
		CALL	PutByteToTX_Queue	;

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime

			CALL	ExpectOK_Init
			BCF	Flag,_ResponseReceived
			BCF	Flag,_Passed
; change state
			MOVLW	_MP_ModemCheck02
			MOVWF	ModemProcessState
			RETURN
ME_CheckIfAvail01_Err:
;			MOVLW	_Me_Error02A
;			CALL	CriticalError
;			MOVLW	_ME_CheckIfAvail01
;			GOTO	SetME_ProcessState
			RETURN

		CALL	ClearElapsedTime
		CALL	SetNumberTimeout
		CALL	ParseModemAnswerOkInit
	BCF	Flag,_OK
			MOVLW	_MP_ModemCheck02
			MOVWF	ModemProcessState
			RETURN
;--------------------------------------------------------------------
MP_ModemCheck02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX
			CALL	RX_QueueStatus
			BZ	ME_CheckIfAvail02t		; empty queue
; we have data received
			BSF	Flag,_ResponseReceived
			CALL	GetByteFromRX_Queue
;		CALL	QT_SendCharME_Resp
			CALL	ExpectOK
			BZ	ME_CheckIfAvail02_OK
ME_CheckIfAvail02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_CheckIfAvail02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	Flag,_ResponseReceived
			BRA	ME_CheckIfAvail02_Nothing
;			BTFSS	Flag,_Passed
;			BRA	ME_CheckIfAvail02_Err
ME_CheckIfAvail02_OK:
; OK received
			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
		MOVLW	_USER_LED_Armed
		MOVWF	USER_LED_State
; change state
			MOVLW	_MP_ModemDial01
			GOTO	ME_PauseStateInit	; pause (idle loops), then specified state
;			GOTO	SetME_ProcessState
ME_CheckIfAvail02_Err:
; ME Response is not 'OK'
ME_CheckIfAvail02_Nothing:
;			GOTO	NoME_Response
ME_CheckIfAvail02_Ret:
			RETURN

;--------------------------------------------------------------------
MP_ModemDial01:

		CALL	ClearElapsedTime
		CALL	SetNumberTimeout

; send required string to dial
			MOVLW	HIGH	_EEi_DialString
			MOVWF	EE_AddressH
			MOVLW	LOW	_EEi_DialString
			MOVWF	EE_AddressL
MP_ModemDial01a:
			CALL	IntEE_Read			; 
			BZ	MP_ModemDial01b
			CALL	PutByteToTX_Queue	;
			CALL	IncEE_Address
			BRA	MP_ModemDial01a
MP_ModemDial01b:
		MOVLW	CR
		CALL	PutByteToTX_Queue	;
#if 0

		MOVLW	'a'
		CALL	PutByteToTX_Queue	;
		MOVLW	't'
		CALL	PutByteToTX_Queue	;
		MOVLW	'd'
		CALL	PutByteToTX_Queue	;
		MOVLW	't'
		CALL	PutByteToTX_Queue	;
		MOVLW	'2'
		CALL	PutByteToTX_Queue	;
		MOVLW	'0'
		CALL	PutByteToTX_Queue	;
		MOVLW	'4'
		CALL	PutByteToTX_Queue	;
		MOVLW	CR
		CALL	PutByteToTX_Queue	;
#endif
;		CALL	ParseModemAnswerOkInit
; $$$
			MOVLW	_MP_ModemDial02
			GOTO	SetME_ProcessState
;--------------------------------------------------------------------
_ME_IntercommandTimeout		EQU	D'4000'		;
_ME_IntercommandTimeoutG	EQU	D'0'
ME_SetME_IntercommandTimeout:
			MOVLW	_ME_IntercommandTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_IntercommandTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_IntercommandTimeout
			MOVWF	ME_TimeoutL
			RETURN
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
_ME_ExpectConnectTimeout	EQU	D'4000'		;
_ME_ExpectConnectTimeoutG	EQU	D'10'
SetExpectConnectTimeout:
			MOVLW	_ME_ExpectConnectTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_ExpectConnectTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_ExpectConnectTimeout
			MOVWF	ME_TimeoutL
			RETURN
;--------------------------------------------------------------------
_ME_DTR_ResetTimeout	EQU	D'64000'		;
_ME_DTR_ResetTimeoutG	EQU	D'2'
ME_DTR_ResetTimeout:
			MOVLW	_ME_DTR_ResetTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_DTR_ResetTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_DTR_ResetTimeout
			MOVWF	ME_TimeoutL
			RETURN
;--------------------------------------------------------------------
MP_ModemDial02:
			CALL	RX_TX
			CALL	RX_QueueStatus
			BTFSC	STATUS,Z
			GOTO	MP_ModemDial02t		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
;			CALL	PutByteToTX_Queue
			CALL	ParseModemAnswerOk
	BTFSS	Flag,_OK
	GOTO	MP_ModemDial02t
; 'OK' response detected
;		MOVLW	_MP_ModemDial01
;		MOVWF	ModemProcessState
		GOTO	MP_ModemDial02_Ret
MP_ModemDial02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MP_ModemDial02_Ret
; timeout
		MOVLW	_USER_LED_PreAlarm
		MOVWF	USER_LED_State
; change state
		MOVLW	_MP_ExpectConnect01
		MOVWF	ModemProcessState
MP_ModemDial02_Ret:
			RETURN
;--------------------------------------------------------------------
MP_ExpectConnect01:
		CALL	ME_ClearElapsedTime
		CALL	SetExpectConnectTimeout
		CALL	ExpectConnectInit

			MOVLW	_MP_ExpectConnect02
			GOTO	SetME_ProcessState
;--------------------------------------------------------------------
MP_ExpectConnect02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX
			CALL	RX_QueueStatus
			BZ	MP_ExpectConnect02t		; empty queue
; we have data received
			BSF	Flag,_ResponseReceived
			CALL	GetByteFromRX_Queue
;		CALL	QT_SendCharME_Resp
			CALL	ExpectConnect
			BZ	MP_ExpectConnect02_OK
MP_ExpectConnect02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	MP_ExpectConnect02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	Flag,_ResponseReceived
			BRA	MP_ExpectConnect02_Nothing
			BTFSS	Flag,_Passed
			BRA	MP_ExpectConnect02_Err
MP_ExpectConnect02_OK:
; CONNECT received
			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
		MOVLW	_USER_LED_Alarm
		MOVWF	USER_LED_State
; reset counter (to disable dialout)
			CLRF	DialoutRetryCounter
; change state
			MOVLW	_MP_SendSensorStatus
			GOTO	ME_PauseStateInit	; pause (idle loops), then specified state
;			GOTO	SetME_ProcessState
MP_ExpectConnect02_Err:
; ME Response is not 'CONNECT'
MP_ExpectConnect02_Nothing:
; decrement dialout attempts
			MOVF	DialoutRetryCounter,f
			BTFSS	STATUS,Z
			DECF	DialoutRetryCounter,f

		MOVLW	_USER_LED_Off
		MOVWF	USER_LED_State
			MOVLW	_MP_ResetDTR_01
			GOTO	ME_PauseStateInit	; pause (idle loops), then specified state
MP_ExpectConnect02_Ret:
			RETURN
;--------------------------------------------------------------------
MP_SendSensorStatus:
#if 1
		CALL	CheckSensorStateChanges
		BTFSC	STATUS,Z
		GOTO	MP_SendSensorStatus01
		CALL	SendChangeMessage
		CALL	ResetSensorChangesFlags
MP_SendSensorStatus01:
#endif
		MOVLW	_USER_LED_Off
		MOVWF	USER_LED_State
			MOVLW	_MP_ResetDTR_01
			GOTO	ME_PauseStateInit	; pause (idle loops), then specified state
			RETURN
;--------------------------------------------------------------------
MP_ResetDTR_01:
		CALL	DeactivateDTR
			CALL	ME_DTR_ResetTimeout
			CALL	ME_ClearElapsedTime

			MOVLW	_MP_ResetDTR_02
			GOTO	ME_PauseStateInit	; pause (idle loops), then specified state
			RETURN
;--------------------------------------------------------------------
MP_ResetDTR_02:
; send/receive
			CALL	RX_TX
			CALL	RX_QueueStatus
			BZ	MP_ResetDTR_02t		; empty queue
; we have data received
			BSF	Flag,_ResponseReceived
			CALL	GetByteFromRX_Queue
;		CALL	QT_SendCharME_Resp
MP_ResetDTR_02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	MP_ResetDTR_02_Ret	; continue to wait
; timeout
; check if we have received something
;			BTFSS	Flag,_ResponseReceived
;			BRA	MP_ResetDTR_02_Nothing
;			BTFSS	Flag,_Passed
;			BRA	MP_ResetDTR_02_Err
;MP_ResetDTR_02_OK:
; CONNECT received
;			CALL	ME_SetWaitDataTimeout
;			CALL	ME_ClearElapsedTime

		CALL	ActivateDTR

		MOVLW	_USER_LED_Ready
		MOVWF	USER_LED_State
; check dialout counter. It is zero if out of attempts of successful dialout
		MOVF	DialoutRetryCounter,f
; change state
			MOVLW	_MP_ModemDial01
			BTFSC	STATUS,Z
			MOVLW	_MP_WaitCD
			GOTO	ME_PauseStateInit	; pause (idle loops), then specified state
;MP_ResetDTR_02_Err:
; ME Response is not 'OK'
;MP_ResetDTR_02_Nothing:
;			GOTO	NoME_Response
MP_ResetDTR_02_Ret:
			RETURN
;--------------------------------------------------------------------
ParseModemAnswerInit:
			CLRF	ParseAnswerOnCounter
			CLRF	ParseAnswerOffCounter
			CLRF	ParseAnswerShCounter
			RETURN
;--------------------------------------------------------------------
ParseModemAnswerOkInit:
			CLRF	ParseAnswerOkCounter
			RETURN
;--------------------------------------------------------------------
; out: Flag,_OK (set only)
ParseModemAnswerOk:
		MOVWF	KeepW
		MOVLW	0x00
		SUBWF	ParseAnswerOkCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOk_01
; 0
		MOVLW	'O'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOkReset
		INCF	ParseAnswerOkCounter,f
		GOTO	ParseModemAnswerOkRet
ParseModemAnswerOk_01:
		MOVLW	0x01
		SUBWF	ParseAnswerOkCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOk_02
; 1
		MOVLW	'K'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOkReset
		INCF	ParseAnswerOkCounter,f
		GOTO	ParseModemAnswerOkRet
ParseModemAnswerOk_02:
		MOVLW	0x02
		SUBWF	ParseAnswerOkCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOk_03
; 2
		MOVLW	CR
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOkReset
; successfully parsed
		BSF	Flag,_OK
		CALL	ParseModemAnswerOkReset
		GOTO	ParseModemAnswerOkRet
ParseModemAnswerOk_03:
ParseModemAnswerOkReset:
			CLRF	ParseAnswerOkCounter
ParseModemAnswerOkRet:
			MOVF	KeepW,w
			RETURN
;--------------------------------------------------------------------
ParseModemAnswerOn:
		MOVWF	KeepW
		MOVLW	0x00
		SUBWF	ParseAnswerOnCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOn_01
; 0
		MOVLW	'o'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOnReset
		INCF	ParseAnswerOnCounter,f
		GOTO	ParseModemAnswerOnRet
ParseModemAnswerOn_01:
		MOVLW	0x01
		SUBWF	ParseAnswerOnCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOn_02
; 1
		MOVLW	'n'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOnReset
		INCF	ParseAnswerOnCounter,f
		GOTO	ParseModemAnswerOnRet
ParseModemAnswerOn_02:
		MOVLW	0x02
		SUBWF	ParseAnswerOnCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOn_03
; 2
		MOVLW	CR
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOnReset
; successfully parsed
		CALL	RelayOn
		CALL	SendOk
		CALL	ParseModemAnswerOnReset
		GOTO	ParseModemAnswerOnRet
ParseModemAnswerOn_03:
ParseModemAnswerOnReset:
			CLRF	ParseAnswerOnCounter
ParseModemAnswerOnRet:
			MOVF	KeepW,w
			RETURN
;--------------------------------------------------------------------
ParseModemAnswerOff:
		MOVWF	KeepW
		MOVLW	0x00
		SUBWF	ParseAnswerOffCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOff_01
; 0
		MOVLW	'o'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOffReset
		INCF	ParseAnswerOffCounter,f
		GOTO	ParseModemAnswerOffRet
ParseModemAnswerOff_01:
		MOVLW	0x01
		SUBWF	ParseAnswerOffCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOff_02
; 1
		MOVLW	'f'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOffReset
		INCF	ParseAnswerOffCounter,f
		GOTO	ParseModemAnswerOffRet
ParseModemAnswerOff_02:
		MOVLW	0x02
		SUBWF	ParseAnswerOffCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOff_03
; 1
		MOVLW	'f'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOffReset
		INCF	ParseAnswerOffCounter,f
		GOTO	ParseModemAnswerOffRet
ParseModemAnswerOff_03:
		MOVLW	0x03
		SUBWF	ParseAnswerOffCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOff_04
; 2
		MOVLW	CR
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOffReset
; successfully parsed
		CALL	RelayOff
		CALL	SendOk
		CALL	ParseModemAnswerOffReset
		GOTO	ParseModemAnswerOffRet
ParseModemAnswerOff_04:
ParseModemAnswerOffReset:
			CLRF	ParseAnswerOffCounter
ParseModemAnswerOffRet:
			MOVF	KeepW,w
			RETURN
;--------------------------------------------------------------------
ParseModemAnswerSh:
		MOVWF	KeepW
		MOVLW	0x00
		SUBWF	ParseAnswerShCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerSh_01
; 0
		MOVLW	's'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerShReset
		INCF	ParseAnswerShCounter,f
		GOTO	ParseModemAnswerShRet
ParseModemAnswerSh_01:
		MOVLW	0x01
		SUBWF	ParseAnswerShCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerSh_02
; 1
		MOVLW	'h'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerShReset
		INCF	ParseAnswerShCounter,f
		GOTO	ParseModemAnswerShRet
ParseModemAnswerSh_02:
		MOVLW	0x02
		SUBWF	ParseAnswerShCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerSh_03
; 2
		MOVLW	CR
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerShReset
; successfully parsed
; $$$ Send sensor flags

		MOVLW	CR
		CALL	PutByteToTX_Queue	;
		MOVLW	LF
		CALL	PutByteToTX_Queue	;
		MOVLW	'S'
		CALL	PutByteToTX_Queue	;
		MOVLW	'T'
		CALL	PutByteToTX_Queue	;
		MOVLW	'A'
		CALL	PutByteToTX_Queue	;
		MOVLW	'T'
		CALL	PutByteToTX_Queue	;
		MOVLW	'U'
		CALL	PutByteToTX_Queue	;
		MOVLW	'S'
		CALL	PutByteToTX_Queue	;
		MOVLW	':'
		CALL	PutByteToTX_Queue	;

		MOVLW	'-'
		BTFSC	PORTC,_SensorIn
		MOVLW	'+'
		CALL	PutByteToTX_Queue	;


		MOVLW	' '
		CALL	PutByteToTX_Queue	;
		MOVLW	'R'
		CALL	PutByteToTX_Queue	;
		MOVLW	':'
		CALL	PutByteToTX_Queue	;

		MOVLW	'-'
		BTFSC	RAMportC,_Relay
		MOVLW	'+'
		CALL	PutByteToTX_Queue	;

		CALL	SendOk
		CALL	ParseModemAnswerShReset
		GOTO	ParseModemAnswerShRet
ParseModemAnswerSh_03:
ParseModemAnswerShReset:
			CLRF	ParseAnswerShCounter
ParseModemAnswerShRet:
			MOVF	KeepW,w
			RETURN
;--------------------------------------------------------------------
_NumberTimeout	EQU	0xFFFF
SetNumberTimeout:
			CALL	ClearElapsedTime
			MOVLW	0x02
			MOVWF	TimeoutG
			MOVLW	HIGH	_NumberTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_NumberTimeout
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
			GOTO	IncElapsedTime01
			INCFSZ	ElapsedTimeH,f
			GOTO	IncElapsedTimeRet
			INCF	ElapsedTimeG,f
			RETURN
IncElapsedTime01:
			GOTO	IncElapsedTimeRet
IncElapsedTimeRet:
			RETURN

;--------------------------------------------------------------------
; Fixed timing: 18 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	TimeoutG,w		;
			SUBWF	ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,Z
			GOTO	TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	TimeoutH,w		;
			SUBWF	ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	TE_TimeoutL
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C
			GOTO	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
;Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
TE_TimeoutG:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
TE_TimeoutL:
			NOP
			BTFSS	STATUS,C
			GOTO	TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0xFF

;--------------------------------------------------------------------
_ME_WaitDataTimeout		EQU	D'15000'		;
_ME_WaitDataTimeoutG		EQU	D'0'
ME_SetWaitDataTimeout:
			MOVLW	_ME_WaitDataTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_WaitDataTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_WaitDataTimeout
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
SerialTest:
		CALL	RX_TX

			CALL	HW_SerialCheckTX_Status
			BTFSS	STATUS,Z
			GOTO	SerialTestRet	; still transmitting

			CALL	RX_QueueStatus
			BTFSC	STATUS,Z
			GOTO	SerialTest_Empty		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
		 	MOVWF	temp

		CALL	PutByteToTX_Queue
		BTFSC	STATUS,Z
		GOTO	SerialTest_Error
SerialTest_Empty:
			GOTO	SerialTestRet
SerialTest_Error:
		MOVLW	'E'
		CALL	PutByteToTX_Queue
SerialTestRet:
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if no sensor level changes
CheckSensorStateChanges:
		BTFSC	Flag,_LowToHigh
		GOTO	CheckSensorStateChangesYes
		BTFSC	Flag,_HighToLow
		GOTO	CheckSensorStateChangesYes
; no changes
			BSF	STATUS,Z
			RETLW	0x00
CheckSensorStateChangesYes:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
ResetSensorChangesFlags:
; reset flags
		BCF	Flag,_LowToHigh
		BCF	Flag,_HighToLow
			RETURN
;--------------------------------------------------------------------
SendChangeMessage:
; reset flags
		BTFSS	Flag,_LowToHigh
		GOTO	SendChangeMessage01
		BTFSS	Flag,_HighToLow
		GOTO	SendChangeMessage01
; both flags are set
		MOVLW	CR
		CALL	PutByteToTX_Queue
		MOVLW	LF
		CALL	PutByteToTX_Queue
		MOVLW	'L'
		CALL	PutByteToTX_Queue
		MOVLW	'o'
		CALL	PutByteToTX_Queue
		MOVLW	'o'
		CALL	PutByteToTX_Queue
		MOVLW	'p'
		CALL	PutByteToTX_Queue
		MOVLW	'1'
		CALL	PutByteToTX_Queue
		MOVLW	' '
		CALL	PutByteToTX_Queue
		MOVLW	'C'
		CALL	PutByteToTX_Queue
		MOVLW	'h'
		CALL	PutByteToTX_Queue
		MOVLW	'a'
		CALL	PutByteToTX_Queue
		MOVLW	'n'
		CALL	PutByteToTX_Queue
		MOVLW	'g'
		CALL	PutByteToTX_Queue
		MOVLW	'e'
		CALL	PutByteToTX_Queue
		MOVLW	CR
		CALL	PutByteToTX_Queue
		MOVLW	LF
		CALL	PutByteToTX_Queue

			GOTO	SendChangeMessageRet
SendChangeMessage01:
		BTFSS	Flag,_HighToLow
		GOTO	SendChangeMessage02
		BTFSC	Flag,_LowToHigh
		GOTO	SendChangeMessage02
; High to Low
		MOVLW	CR
		CALL	PutByteToTX_Queue
		MOVLW	LF
		CALL	PutByteToTX_Queue
		MOVLW	'L'
		CALL	PutByteToTX_Queue
		MOVLW	'o'
		CALL	PutByteToTX_Queue
		MOVLW	'o'
		CALL	PutByteToTX_Queue
		MOVLW	'p'
		CALL	PutByteToTX_Queue
		MOVLW	'1'
		CALL	PutByteToTX_Queue
		MOVLW	' '
		CALL	PutByteToTX_Queue
		MOVLW	'H'
		CALL	PutByteToTX_Queue
		MOVLW	'>'
		CALL	PutByteToTX_Queue
		MOVLW	'L'
		CALL	PutByteToTX_Queue
		MOVLW	CR
		CALL	PutByteToTX_Queue
		MOVLW	LF
		CALL	PutByteToTX_Queue
		GOTO	SendChangeMessageRet
SendChangeMessage02:
		BTFSC	Flag,_HighToLow
		GOTO	SendChangeMessageRet
		BTFSS	Flag,_LowToHigh
		GOTO	SendChangeMessageRet
; Low to High
		MOVLW	CR
		CALL	PutByteToTX_Queue
		MOVLW	LF
		CALL	PutByteToTX_Queue
		MOVLW	'L'
		CALL	PutByteToTX_Queue
		MOVLW	'o'
		CALL	PutByteToTX_Queue
		MOVLW	'o'
		CALL	PutByteToTX_Queue
		MOVLW	'p'
		CALL	PutByteToTX_Queue
		MOVLW	'1'
		CALL	PutByteToTX_Queue
		MOVLW	' '
		CALL	PutByteToTX_Queue
		MOVLW	'L'
		CALL	PutByteToTX_Queue
		MOVLW	'>'
		CALL	PutByteToTX_Queue
		MOVLW	'H'
		CALL	PutByteToTX_Queue
		MOVLW	CR
		CALL	PutByteToTX_Queue
		MOVLW	LF
		CALL	PutByteToTX_Queue
		GOTO	SendChangeMessageRet
SendChangeMessageRet:
			RETURN

;--------------------------------------------------------------------
; initialize sensor data:
SensorProcessInit:
; reset sensor state and flags
			CLRF	SensorData
			GOTO	ResetSensorChangesFlags

;--------------------------------------------------------------------
; mod: FSR
SensorProcess:
		MOVF	SensorState0,w

		MOVWF	SensorProcessState
		ANDLW	0x0F
		MOVWF	temp
			MOVLW	_NumberOfSensorProcessStates
			SUBWF	temp,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	SensorProcessBranchError		; C=0 if (-)
			MOVF	temp,w
			MOVWF	OffsetL
#if _NEXT_CMD==4
; multiply by 4
				BCF	STATUS,C
				RLCF	OffsetL,f
				RLCF	OffsetH,f
				RLCF	OffsetL,f
				RLCF	OffsetH,f
#else
		ERROR
#endif
			MOVLW	LOW	SensorProcessBranchTable		;
			ADDWF	OffsetL,f
			MOVLW	HIGH	SensorProcessBranchTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w		
			MOVWF	PCL			; load computed offset in PCL
SensorProcessBranchTable:
_SP_Init		EQU	($-SensorProcessBranchTable)/_NEXT_CMD
			GOTO	SP_Init
_SP_LowToHigh		EQU	($-SensorProcessBranchTable)/_NEXT_CMD
			GOTO	SP_LowToHigh
_SP_HighToLow		EQU	($-SensorProcessBranchTable)/_NEXT_CMD
			GOTO	SP_HighToLow
_SP_High		EQU	($-SensorProcessBranchTable)/_NEXT_CMD
			GOTO	SP_High
_SP_Low			EQU	($-SensorProcessBranchTable)/_NEXT_CMD
			GOTO	SP_Low
SensorProcessBranchTableEnd	EQU	$
_NumberOfSensorProcessStates	EQU	(SensorProcessBranchTableEnd-SensorProcessBranchTable)/_NEXT_CMD
SensorProcessBranchError:		
; System error
			MOVLW	_SP_BranchError	; error code
			GOTO	CriticalError
;--------------------------------------------------------------------
; updates SP state and flags
UpdateSP_State:
			MOVF	SensorProcessState,w
	MOVWF	SensorState0
			RETURN
;--------------------------------------------------------------------
SetSP_Counter:
			MOVLW	(0x0F << 4)
			IORWF	SensorProcessFlags,f
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if 0x00
DecSP_Counter:
; check for zero, if = 0, do nothing
			MOVF	SensorProcessFlags,w
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x0F
			ANDWF	temp,w
			BTFSS	STATUS,Z
			GOTO	DecSP_Counter01
; do nothing
			BSF	STATUS,Z
			RETURN
DecSP_Counter01:
			ADDLW	0xFF	; +(-1)
		ANDLW	0x0F
			MOVWF	temp
			BCF	STATUS,C
			SWAPF	temp,f
			MOVLW	0x0F
			ANDWF	SensorProcessFlags,f
			MOVF	temp,w
			IORWF	SensorProcessFlags,f
			RETURN

;--------------------------------------------------------------------
SP_Init:
			CALL	ReadSensorState
			MOVLW	_SP_High
			BTFSC	STATUS,Z
			MOVLW	_SP_Low
			MOVWF	SensorProcessState
			CALL	SetSP_Counter
			GOTO	UpdateSP_State

;--------------------------------------------------------------------
SP_LowToHigh:
			CALL	ReadSensorState
			BTFSC	STATUS,Z
			GOTO	SP_LowToHigh02
; Sensor is HIGH
			CALL	DecSP_Counter
			BTFSS	STATUS,Z
			GOTO	SP_LowToHigh01
; transition to HIGH is successful
; set flag
			BSF	Flag,_LowToHigh
; change state
			MOVLW	_SP_High
			MOVWF	SensorProcessState
			CALL	SetSP_Counter
			GOTO	UpdateSP_State
SP_LowToHigh01:
; change state
			MOVLW	_SP_LowToHigh
			MOVWF	SensorProcessState
			GOTO	UpdateSP_State
; Sensor is LOW
SP_LowToHigh02:
; return back to Low state
			MOVLW	_SP_Low
			MOVWF	SensorProcessState
			GOTO	UpdateSP_State

;--------------------------------------------------------------------
SP_HighToLow:
			CALL	ReadSensorState
			BTFSS	STATUS,Z
			GOTO	SP_HighToLow02
; Sensor is LOW
			CALL	DecSP_Counter
			BTFSS	STATUS,Z
			GOTO	SP_HighToLow01
; transition to LOW is successful
; set flag
			BSF	Flag,_HighToLow
; change state
			MOVLW	_SP_Low
			MOVWF	SensorProcessState
			CALL	SetSP_Counter
			GOTO	UpdateSP_State
SP_HighToLow01:
; change state
			MOVLW	_SP_HighToLow
			MOVWF	SensorProcessState
			GOTO	UpdateSP_State
; Sensor is HIGH
SP_HighToLow02:
; return back to High state
			MOVLW	_SP_High
			MOVWF	SensorProcessState
			GOTO	UpdateSP_State

;--------------------------------------------------------------------
SP_Low:
;	CALL	RelayOff
			CALL	ReadSensorState
			BTFSC	STATUS,Z
			GOTO	SP_Low01
; Sensor is HIGH
; change state
			MOVLW	_SP_LowToHigh
			MOVWF	SensorProcessState
			GOTO	UpdateSP_State
SP_Low01:
			GOTO	UpdateSP_State

;--------------------------------------------------------------------
SP_High:
;	CALL	RelayOn
			CALL	ReadSensorState
			BTFSS	STATUS,Z
			GOTO	SP_High01
; Sensor is LOW
; change state
			MOVLW	_SP_HighToLow
			MOVWF	SensorProcessState
			GOTO	UpdateSP_State
SP_High01:
			GOTO	UpdateSP_State

;--------------------------------------------------------------------
ExpectOK_Init:
			CLRF	ExpectOK_Pointer
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if '<CR><LF>OK<CR><LF>' detected
ExpectOK:
; keep WREG
			MOVFF	WREG,KeepW_01
		RCALL	ExpectOK_Sub
			MOVF	WREG,w	; update zero flag
			BZ	ExpectOK_RetZ	; success, already finished
; compare chars
			SUBWF	KeepW_01,w
			BZ	ExpectOK_CheckLastZ
; miscompare, try to verify as the first char
			CLRF	ExpectOK_Pointer
		RCALL	ExpectOK_Sub
			MOVF	WREG,w	; update zero flag
			BZ	ExpectOK_RetZ	; success, this was the last one == the first (empty table)
; compare first chars
			SUBWF	KeepW_01,w
			BZ	ExpectOK_CheckLastZ
			BRA	ExpectOK_RetNone
ExpectOK_CheckLastZ:
; check if this is the last character
			INCF	ExpectOK_Pointer,f
		RCALL	ExpectOK_Sub
			MOVF	WREG,w	; update zero flag
			BZ	ExpectOK_RetZ	; success, this was the last one
; continue with next
;			BRA	ExpectOK_RetNone
ExpectOK_RetNone:
			BCF	STATUS,Z
			BRA	ExpectOK_Ret
ExpectOK_RetZ:
			BSF	STATUS,Z
ExpectOK_Ret:
			MOVFF	KeepW_01,WREG
			RETURN
;--------------------------------------------------------------------
ExpectOK_Sub:
			MOVF	ExpectOK_Pointer,w
			MOVWF	OffsetL
			ADDWF	OffsetL,f
; check pointer range
			SUBLW	(ExpectOK_Branch_TableEnd-ExpectOK_Branch_Table)/_NEXT_CMD_REL
			BNC	ExpectOK_Error
			MOVLW	LOW	ExpectOK_Branch_Table	;
			ADDWF	OffsetL,f		;
			MOVLW	HIGH	ExpectOK_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w
			MOVWF	PCL			; load computed offset in PCL
ExpectOK_Branch_Table:
			RETLW	CR
			RETLW	LF
			RETLW	'O'
			RETLW	'K'
			RETLW	CR
			RETLW	LF
			RETLW	0x00
ExpectOK_Branch_TableEnd:
ExpectOK_Error:
			MOVLW	_ExpectOK_Error
			GOTO	CriticalErrorReboot
;--------------------------------------------------------------------
ExpectConnectInit:
			CLRF	ExpectConnectPointer
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if 'CONNECT' detected
ExpectConnect:
; keep WREG
			MOVFF	WREG,KeepW_01
		RCALL	ExpectConnect_Sub
			MOVF	WREG,w	; update zero flag
			BZ	ExpectConnect_RetZ	; success, already finished
; compare chars
			SUBWF	KeepW_01,w
			BZ	ExpectConnect_CheckLastZ
; miscompare, try to verify as the first char
			CLRF	ExpectConnectPointer
		RCALL	ExpectConnect_Sub
			MOVF	WREG,w	; update zero flag
			BZ	ExpectConnect_RetZ	; success, this was the last one == the first (empty table)
; compare first chars
			SUBWF	KeepW_01,w
			BZ	ExpectConnect_CheckLastZ
			BRA	ExpectConnect_RetNone
ExpectConnect_CheckLastZ:
; check if this is the last character
			INCF	ExpectConnectPointer,f
		RCALL	ExpectConnect_Sub
			MOVF	WREG,w	; update zero flag
			BZ	ExpectConnect_RetZ	; success, this was the last one
; continue with next
;			BRA	ExpectConnect_RetNone
ExpectConnect_RetNone:
			BCF	STATUS,Z
			BRA	ExpectConnect_Ret
ExpectConnect_RetZ:
			BSF	STATUS,Z
ExpectConnect_Ret:
			MOVFF	KeepW_01,WREG
			RETURN
;--------------------------------------------------------------------
ExpectConnect_Sub:
			MOVF	ExpectConnectPointer,w
			MOVWF	OffsetL
			ADDWF	OffsetL,f
; check pointer range
			SUBLW	(ExpectConnBranch_TableEnd-ExpectConnBranch_Table)/_NEXT_CMD_REL
			BNC	ExpectOK_Error
			MOVLW	LOW	ExpectConnBranch_Table	;
			ADDWF	OffsetL,f		;
			MOVLW	HIGH	ExpectConnBranch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w
			MOVWF	PCL			; load computed offset in PCL
ExpectConnBranch_Table:
			RETLW	'C'
			RETLW	'O'
			RETLW	'N'
			RETLW	'N'
			RETLW	'E'
			RETLW	'C'
			RETLW	'T'
			RETLW	0x00
ExpectConnBranch_TableEnd:
ExpectConnect_Error:
			MOVLW	_ExpectConnect_Error
			GOTO	CriticalErrorReboot
;--------------------------------------------------------------------
CriticalError:
		MOVWF	ErrorCode
		MOVLW	'E'
		CALL	HW_SerialSendByteW
		MOVLW	'R'
		CALL	HW_SerialSendByteW
		MOVLW	'R'
		CALL	HW_SerialSendByteW
		MOVLW	'O'
		CALL	HW_SerialSendByteW
		MOVLW	'R'
		CALL	HW_SerialSendByteW
		MOVLW	':'
		CALL	HW_SerialSendByteW

		MOVF	ErrorCode,w
		CALL	DisplayHexValue
		MOVLW	CR
		CALL	HW_SerialSendByteW
		MOVLW	LF
		CALL	HW_SerialSendByteW

			CALL	ActLED_On
			CALL	Delay200ms
			CALL	ActLED_Off
			CALL	Delay200ms
			GOTO	CriticalError
CriticalErrorReboot:
		MOVWF	ErrorCode
		MOVLW	'E'
		CALL	HW_SerialSendByteW
		MOVLW	'R'
		CALL	HW_SerialSendByteW
		MOVLW	'R'
		CALL	HW_SerialSendByteW
		MOVLW	'O'
		CALL	HW_SerialSendByteW
		MOVLW	'R'
		CALL	HW_SerialSendByteW
		MOVLW	':'
		CALL	HW_SerialSendByteW

		MOVF	ErrorCode,w
		CALL	DisplayHexValue
		MOVLW	CR
		CALL	HW_SerialSendByteW
		MOVLW	LF
		CALL	HW_SerialSendByteW

			CALL	ActLED_On
			CALL	Delay200ms
			CALL	ActLED_Off
			CALL	Delay200ms
		RESET

;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			CALL	DisplayHex01
; Process lower 4 Bits
			MOVF	HexValue,w
			CALL	DisplayHex01
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	NumberL
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	NumberL1
NumberL:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1:
			GOTO	HW_SerialSendByteW

;--------------------------------------------------------------------
StartupLED_Flash:
			CALL	ActLED_On
			CALL	Delay200ms
			CALL	Delay200ms
			CALL	Delay200ms
			CALL	ActLED_Off
			CALL	Delay200ms
			RETURN

;--------------------------------------------------------------------
Delay200ms:
#if DEBUG
	RETURN
#endif
			MOVLW	D'40'
			MOVWF	DelayValueH
DelayLoop:
			CALL	Delay5ms
			DECFSZ	DelayValueH,f
			GOTO	DelayLoop
			RETURN
;--------------------------------------------------------------------
; Delay 50 ms
Delay50ms:
			MOVLW	D'10'
			MOVWF	DelayValueH
Delay50msLoop:
			CALL	Delay5ms
			DECFSZ	DelayValueH,f
			GOTO	Delay50msLoop
			RETURN
;--------------------------------------------------------------------
Delay5ms:
#if DEBUG
	RETURN
#endif
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
;			GOTO	Delay1ms
Delay1ms:
Delay1ms_01:
#if CLOCK==D'11059200'
; 2764.8 commands
; 138*20=2760
			MOVLW	D'138'
			MOVWF	DelayValueL
			CLRWDT
Delay5msLoop:
			NOP
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			DECFSZ	DelayValueL,f
			GOTO	Delay5msLoop		; *20
#else
	ERROR "Unsupportrd clock"
#endif
			RETURN

;--------------------------------------------------------------------
ActLED_On:
			BSF	RAMportA,_ActLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
ActLED_Off:
			BCF	RAMportA,_ActLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
ActivateDTR:
			BCF	RAMportC,_DTR_Out
			GOTO	UpdatePortC
;--------------------------------------------------------------------
DeactivateDTR:
			BSF	RAMportC,_DTR_Out
			GOTO	UpdatePortC
;--------------------------------------------------------------------
RelayOn:
			BSF	RAMportC,_Relay
			GOTO	UpdatePortC
;--------------------------------------------------------------------
RelayOff:
			BCF	RAMportC,_Relay
			GOTO	UpdatePortC

;--------------------------------------------------------------------
UpdatePortA:
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN
;--------------------------------------------------------------------
UpdatePortC:
			MOVF	RAMportC,w
			MOVWF	PORTC
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if sensor=0
ReadSensorState:
			BSF	STATUS,Z
			BTFSC	PORTC,_SensorIn
			BCF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if CD is not active
ReadCD_State:
			BSF	STATUS,Z
#if CD_TEST
; for testing only
			BTFSC	PORTC,_CD_In
#else
			BTFSS	PORTC,_CD_In
#endif
			BCF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON

; Set Bank 0 (00h-7fh)
;			BCF	STATUS,RP1
;			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
;			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1	;	& 0x7F

; initialize ports
			MOVLW	_Init_A
			MOVWF	TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	TRISC		; Set data direction for PORTC
;			BCF	STATUS,RP0

			MOVLW	0x00
			MOVWF	RAMportA
			MOVWF	PORTA

			MOVLW	0x00
			MOVWF	RAMportB
			MOVWF	PORTB

			MOVLW	0x00
			MOVWF	RAMportC
			MOVWF	PORTC
; initialize variables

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
			CALL	T_SendChar
			DECF	ByteCounter,f
			BZ	T_DisplayMessageRetErr
			BRA	T_DisplayMessage01
T_DisplayMessageRet:
			RETURN
T_DisplayMessageRetErr:
			MOVLW	_NoEndOfDataDetected
			CALL	CriticalError
			BRA	T_DisplayMessageRet

;--------------------------------------------------------------------
T_ShowVersion:
			MOVLW	HIGH	VersionMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	VersionMessage
			MOVWF	TBLPTRL
			GOTO	T_DisplayMessage

;--------------------------------------------------------------------
; in: FSR2: string address
; out: W: string number (position number from program memory table)
; or 0xFF if not found
; out: StringAddressH, StringAddressL
; out: EE_AddressH, EE_AddressL, ParameterType, ParameterLength (if string found)
; mod: StringNumber
GetParameterProperties:
; Keep FSR2
			MOVFF	FSR2H,GPN_KeepFSR2H
			MOVFF	FSR2L,GPN_KeepFSR2L

			CLRF	StringNumber
GetParameterNumberNext00:
			MOVLW	HIGH	DeviceConfigParamTable
			MOVWF	TBLPTRH
			MOVLW	LOW	DeviceConfigParamTable
			MOVWF	TBLPTRL
; +2 (ME_CMD_TableSize)
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
; +2 (ME_CMD_TableSize)
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
; +2 (ME_CMD_TableSize)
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

; get EEPROM address
		TBLRD	*+		; get low byte of address from program memory
		MOVFF	TABLAT,EE_AddressL	; EE_AddressL
		TBLRD	*+		; get low byte of address from program memory
		MOVFF	TABLAT,EE_AddressH	; EE_AddressH

; get parameter type
		TBLRD	*+		; get low byte of address from program memory
		MOVFF	TABLAT,ParameterLength
		TBLRD	*+		; get low byte of address from program memory
		MOVFF	TABLAT,ParameterType
;
; set pointer to desired data
			MOVF	StringAddressH,w
			MOVWF	TBLPTRH
			MOVF	StringAddressL,w
			MOVWF	TBLPTRL
; verify if end of table
			MOVF	StringAddressL,w
			IORWF	StringAddressH,w
			BZ	GetParameterNumberRetNone
; test - get table data
GetParameterNumberNext00a:
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			CALL	ToUpper
			MOVWF	TempChar	; char from table
			MOVF	POSTINC2,w
			CALL	ToUpper
; @@@
			MOVWF	temp
			MOVF	temp,w
			BZ	GetParameterNumberRetOkP	; end of typed string
			MOVLW	'='
			SUBWF	temp,w
			BZ	GetParameterNumberRetOkP	; end of typed string
			MOVLW	' '
			SUBWF	temp,w
			BZ	GetParameterNumberRetOkP	; end of typed string
			MOVLW	CR
			SUBWF	temp,w
			BZ	GetParameterNumberRetOkP	; end of typed string
			MOVF	temp,w
			BRA	GetParameterNumberNext00b
GetParameterNumberRetOkP:
; end of typed string should correspond to termination (0x00) of string in program memory
			MOVF	TempChar,f
			BZ	GetParameterNumberRetOk
			GOTO	GetParameterNumberRetNone
GetParameterNumberNext00b:
; @@@
			CPFSEQ	TempChar
			BRA	GetParameterNumberNext01
; current char verified ok
			MOVF	TempChar,f
			BZ	GetParameterNumberRetOk
; continue to verify next char
			BRA	GetParameterNumberNext00a
; current string not verified, try next
GetParameterNumberNext01:
			INCF	StringNumber,f
			BZ	GetParameterNumberRetNone	; overflow
; Restore FSR2
			MOVFF	GPN_KeepFSR2H,FSR2H
			MOVFF	GPN_KeepFSR2L,FSR2L

			BRA	GetParameterNumberNext00	; next string
GetParameterNumberRetNone:
			MOVLW	0xFF
			MOVWF	StringNumber
			BRA	GetParameterNumberRetOk
GetParameterNumberRetOk:
; set current pointer position
			MOVFF	FSR2H,StringAddressH
			MOVFF	FSR2L,StringAddressL
; Restore FSR2
			MOVFF	GPN_KeepFSR2H,FSR2H
			MOVFF	GPN_KeepFSR2L,FSR2L

			MOVF	StringNumber,w
			RETURN
#if 0
; get next string number (if wildcards used)
GetParameterNumberNext:
			RETURN
#endif

;--------------------------------------------------------------------
; in: FSR2 - string address
; in: EE_AddressH, EE_AddressL
; in: ParameterType
; result: writes parsed value to EEPROM (if success)
; out: zero flag is set if error
ParseTermParam:
; check parameter type (bits 6..4)
			MOVFF	ParameterType,temp
			SWAPF	temp,f
			MOVLW	0x07
			ANDWF	temp,f

			MOVLW	TYPE_BOOLEAN
			SUBWF	temp,w
			BZ	ParseTermParamBoolean
			MOVLW	TYPE_BYTE
			SUBWF	temp,w
			BZ	ParseTermParamByte
			MOVLW	TYPE_WORD
			SUBWF	temp,w
			BZ	ParseTermParamWord
			MOVLW	TYPE_STRING
			SUBWF	temp,w
			BZ	ParseTermParamString
			BRA	ParseTermParamRetErr
; not currently implemented
ParseTermParamBoolean:
; init
			CLRF	Digit8
ParseTermParamBooleanLoop:
			MOVF	POSTINC2,w
			BZ	ParseTermParamBooleanOk
			CALL	ParseParamDecimal8
			BZ	ParseTermParamRetErr
			BRA	ParseTermParamBooleanLoop
ParseTermParamBooleanOk:
			MOVLW	0xFF
			MOVF	Digit8,f
			BTFSS	STATUS,Z
			MOVWF	Digit8		; set to 0xFF if (0x01..0xFE)
			MOVF	Digit8,w
			CALL	SelectedEE_Write	; ExtEE_Write

			BRA	ParseTermParamRetOk
ParseTermParamByte:
; init
			CLRF	Digit8
ParseTermParamByteLoop:
			MOVF	POSTINC2,w
			BZ	ParseTermParamByteOk
			CALL	ParseParamDecimal8
			BZ	ParseTermParamRetErr
			BRA	ParseTermParamByteLoop
ParseTermParamByteOk:
			MOVFF	Digit8,WREG
			CALL	SelectedEE_Write	; ExtEE_Write
			BRA	ParseTermParamRetOk
; not currently implemented
ParseTermParamWord:
			BRA	ParseTermParamRetOk
ParseTermParamString:
; verify string length
			MOVFF	ParameterLength,WREG
			MOVWF	StringLength
; Keep FSR2
			MOVFF	FSR2H,GPN_KeepFSR2H
			MOVFF	FSR2L,GPN_KeepFSR2L
ParseTermParamString01:
			MOVF	POSTINC2,W
			BZ	ParseTermParamString02
			DECF	StringLength,f
			BZ	ParseTermParamRetErr	; too long string
			BRA	ParseTermParamString01
; string length verified
ParseTermParamString02:
; Restore FSR2
			MOVFF	GPN_KeepFSR2H,FSR2H
			MOVFF	GPN_KeepFSR2L,FSR2L
; write string to EEPROM
ParseTermParamString03:	
			MOVF	POSTINC2,W
			CALL	SelectedEE_Write	; ExtEE_Write
			IORLW	0x00
			BZ	ParseTermParamString04
; inc EE_Address
			CALL	IncEE_Address
			BRA	ParseTermParamString03
ParseTermParamString04:
			BRA	ParseTermParamRetOk
ParseTermParamRetErr:
			BSF	STATUS,Z
			RETLW	0x00
ParseTermParamRetOk:
			BCF	STATUS,Z
			RETLW	0xFF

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
; out: zero flag is set if terminal activity detected
DetectTerminalActivity:
			CALL	ME_ClearElapsedTime
			CALL	ME_SetTerminalTimeout
DetectTerminalActivity01:
		CLRWDT
		BTFSC	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		BRA	DetectTerminalActivityOk

		CALL	ME_IncTime_TimeoutCheck
		BZ	DetectTerminalActivityNone

		GOTO	DetectTerminalActivity01
DetectTerminalActivityOk:
		MOVF	RCREG,W
; terminal activity detected
			BSF	STATUS,Z
			RETLW	0x00
DetectTerminalActivityNone:
; terminal activity is not detected
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; in: EE_AddressH, EE_AddressL
; in: ParameterType, ParameterLength
; prints parameter value (from EEPROM) on terminal
PrintParameterProperties:
			MOVFF	ParameterType,temp
			SWAPF	temp,f
			MOVLW	0x07
			ANDWF	temp,f

			MOVLW	TYPE_BOOLEAN
			SUBWF	temp,w
			BZ	PrintTermParamBoolean
			MOVLW	TYPE_BYTE
			SUBWF	temp,w
			BZ	PrintTermParamByte
			MOVLW	TYPE_WORD
			SUBWF	temp,w
			BZ	PrintTermParamWord
			MOVLW	TYPE_STRING
			SUBWF	temp,w
			BZ	PrintTermParamString
			BRA	PrintTermParamRetErr
; not currently implemented
PrintTermParamBoolean:
			CALL	SelectedEE_Read			; ExtEE_Read
			CALL	T_DisplayHexValue
			BRA	PrintTermParamRet
PrintTermParamByte:
			CALL	SelectedEE_Read			; ExtEE_Read
			CALL	T_DisplayHexValue
			BRA	PrintTermParamRet
; not currently implemented
PrintTermParamWord:
			BRA	PrintTermParamRet
PrintTermParamString:
PrintTermParamString01:
			CALL	SelectedEE_Read			; ExtEE_Read
			BZ	PrintTermParamString02
			CALL	T_SendChar
			CALL	IncEE_Address
			
			BRA	PrintTermParamString01
PrintTermParamString02:
			BRA	PrintTermParamRet
PrintTermParamRetErr:
PrintTermParamRet:
			RETURN
;--------------------------------------------------------------------
IncEE_Address:
			INCF	EE_AddressL,f
			BNZ	IncEE_AddressRet
			INCF	EE_AddressH,f
IncEE_AddressRet:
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
; write to internal or external EEPROM depending on
; in: ParameterType (bit 7: 0=int, 1=ext)
; in: EE_AddressH, EE_AddressL
; in: W: data to write
SelectedEE_Write:
; keep W
			MOVFF	WREG,EE_Data
; check internal or external eeprom
			MOVFF	ParameterType,WREG
			BTFSS	WREG,7
			BRA	SelectedEE_WriteInt
SelectedEE_WriteExt:
			MOVFF	EE_Data,WREG
			CALL	ExtEE_Write
			BRA	SelectedEE_WriteRet
SelectedEE_WriteInt:
; check address validity
		MOVF	EE_AddressH,f
		BNZ	SelectedEE_WriteIntErr
			MOVFF	EE_Data,WREG
			CALL	IntEE_Write
;			BRA	SelectedEE_WriteRet
SelectedEE_WriteRet:
			RETURN
SelectedEE_WriteIntErr:
			MOVLW	_iEE_AddressOutOfRange
			GOTO	CriticalErrorReboot
;--------------------------------------------------------------------
; in: w='0'..'9' (valid range)
; out:	w=0x00.. 0x09
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertCharToDigit:
			MOVWF	temp
			SUBLW	'0'-1
			BTFSS	STATUS,C
			SUBLW	('0'-1-('9'+1))
; C=0 if W='0'..'9'
			BC	ConvertCharToDigitErr
			MOVLW	'0'
			SUBWF	temp,w
; result is SUCCESS
			BCF	STATUS,Z
			RETURN
ConvertCharToDigitErr:
; result is FAILURE
			BSF	STATUS,Z
			RETLW	0x00	; return 0x00
;--------------------------------------------------------------------
ExtEE_Read:
ExtEE_Write:
			MOVLW	_EE_NotSupportedType
			GOTO	CriticalErrorReboot
;--------------------------------------------------------------------
; read from internal or external EEPROM depending on
; ParameterType (bit 7: 0=int, 1=ext)
; out: W
SelectedEE_Read:
; check internal or external eeprom
			MOVFF	ParameterType,WREG
			BTFSS	WREG,7
			BRA	SelectedEE_ReadInt
SelectedEE_ReadExt:
			CALL	ExtEE_Read
			BRA	SelectedEE_ReadRet
SelectedEE_ReadInt:
; check address validity
		MOVF	EE_AddressH,f
		BNZ	SelectedEE_ReadIntErr
			CALL	IntEE_Read
;			BRA	SelectedEE_ReadRet
SelectedEE_ReadRet:
			RETURN
SelectedEE_ReadIntErr:
			MOVLW	_iEE_AddressOutOfRange
			GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
; in: current char ('0'..'9' expected)
; out: zero flag is set if error
; in/out: Digit8
ParseParamDecimal8:
			CALL	ConvertCharToDigit
			BZ	PNR_ParseParamDecimal8_Err
			MOVWF	temp
; check range
			MOVLW	D'9'+1
			SUBWF	temp,w
			BNC	PNR_ParseParamDecimal8_Nxt	; temp<10 (0..9)
; range error
			BRA	PNR_ParseParamDecimal8_Err
PNR_ParseParamDecimal8_Nxt:
; Param*=D'10'
			MOVF	Digit8,w
			ADDWF	Digit8,w
			ADDWF	Digit8,w
			ADDWF	Digit8,w
			ADDWF	Digit8,w
			MOVWF	Digit8
; + detected digit
			ADDWF	temp,w
			ADDWF	Digit8,f
; overflow check
			BC	PNR_ParseParamDecimal8_Overflow
; OK
			BCF	STATUS,Z
			RETLW	0x00
PNR_ParseParamDecimal8_Overflow:
			MOVLW	_PNR_ParseParamDecimal8_Overflow
			CALL	CriticalError
; clear result on error
			CLRF	Digit8
			BRA	PNR_ParseParamDecimal8_Err
; incorrect parameter value (not decimal digit)
PNR_ParseParamDecimal8_Err:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
; Print 'OK' message on terminal
PrintOkMessage:
			MOVLW	HIGH	TerminalOkMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	TerminalOkMessage
			MOVWF	TBLPTRL
			BRA	T_DisplayMessage
;--------------------------------------------------------------------
; Print 'Error' message on terminal
PrintErrorMessage:
			MOVLW	HIGH	TerminalErrorMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	TerminalErrorMessage
			MOVWF	TBLPTRL
			BRA	T_DisplayMessage

;--------------------------------------------------------------------
TerminalOkMessage:
			DB	CR,LF
			DB	'O','k'
			DB	CR,LF
			DB	0x00,0x00

;--------------------------------------------------------------------
TerminalErrorMessage:
			DB	CR,LF
			DB	'E','r'
			DB	'r','o'
			DB	'r',CR
			DB	LF,0x00

;--------------------------------------------------------------------
ErrorMessage:
			DB	'E','r'
			DB	'r','o'
			DB	'r',':'
			DB	0x00,0x00


;--------------------------------------------------------------------
TerminalStartMessage:
			DB	CR,LF
			DB	'>',' '
			DB	'C','O'
			DB	'N','F'
			DB	'I','G'
			DB	'U','R'
			DB	'A','T'
			DB	'I','O'
			DB	'N',' '
			DB	'M','O'
			DB	'D','E'
			DB	' ','<'
			DB	CR,LF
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
VersionMessage:
			DB	'B','O'
			DB	'X',' '
			DB	'r','e'
			DB	'v','.'
			DB	VERSION_STRING01,VERSION_STRING02
			DB	VERSION_STRING03,VERSION_STRING04
			DB	VERSION_STRING05,VERSION_STRING06
			DB	VERSION_STRING07,VERSION_STRING08
			DB	VERSION_STRING09,VERSION_STRING10
			DB	0x00,0x00
;--------------------------------------------------------------------
TerminalTimeoutMessage:
			DB	CR,LF
			DB	' ','I'
			DB	'n','a'
			DB	'c','t'
			DB	'i','v'
			DB	'i','t'
			DB	'y',' '
			DB	't','i'
			DB	'm','e'
			DB	'o','u'
			DB	't',' '
			DB	'-',' '
			DB	'r','e'
			DB	'b','o'
			DB	'o','t'
			DB	' ',CR
			DB	LF,0x00

;--------------------------------------------------------------------
;--------------------------------------------------------------------
; Device configuration parameters
; Table format:
;  String address
;  EEPROM location (int/ext): bit 7, TypeOfParam (bits 6..4), Length of param (bits 3..0)
;  EEPROM address
; (!) if EEPROM address changed - update it in init (set defaults) and pre-flight check procedures
DeviceConfigParamTable:
			DW	_Password			; S
		DW	_EEi_Password
		DW	(((EE_INT<<7)|(TYPE_STRING<<4))<<8)|D'10'

			DW	_DialString			; S
		DW	_EEi_DialString
		DW	(((EE_INT<<7)|(TYPE_STRING<<4))<<8)|D'31'

			DW	_Retries		; Byte
		DW	_EEi_Retries
		DW	(((EE_INT<<7)|(TYPE_BYTE<<4))<<8)|D'1'

; end of parameters
			DW	0x0000
		DW	0x0000
		DW	0x0000

;--------------------------------------------------------------------
; zero-terminated string
; Password: {String}
_Password:
			DB	'P','a'
			DB	's','s'
			DB	'w','o'
			DB	'r','d'
			DB	0x00,0x00
; DialString: {String}
_DialString:
			DB	'D','i'
			DB	'a','l'
			DB	'S','t'
			DB	'r','i'
			DB	'n','g'
			DB	0x00,0x00
; Retries: {Byte}
_Retries:
			DB	'R','e'
			DB	't','r'
			DB	'i','e'
			DB	's',0x00
			DB	0x00,0x00
;--------------------------------------------------------------------


			END
