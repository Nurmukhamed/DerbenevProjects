;--------------------------------------------------------------------
; Project: X\MD2
; Date: 2005-0831
;--------------------------------------------------------------------
#define CLOCK D'11059200'
#define PIC18F6722 0xA5	; just a number
#define PIC_TYPE PIC18F6722

; For PIC18 family
#define _NEXT_CMD	4	; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL	2	; length of BRA instruction for PIC18

;******************************************************************************
;                                                                             *
;    Files required:         P18F6722.INC                                     *
;                                                                             *
;******************************************************************************

	LIST P=18F6722, F=INHX32 ;directive to define processor and file format
#include <P18F6722.INC>	 ;processor specific variable definitions

;******************************************************************************
;Configuration bits
; The __CONFIG directive defines configuration data within the .ASM file.
; The labels following the directive are defined in the P18F6722.INC file.
; The PIC18FX627/X722 Data Sheet explains the functions of the
; configuration bits.

;	__CONFIG _CONFIG1H, _OSC_HS_1H & _FCMEN_OFF_1H & _IESO_OFF_1H 
	CONFIG	OSC=HS
	CONFIG	FCMEN=OFF
	CONFIG	IESO=OFF
;	__CONFIG _CONFIG2L, _PWRT_OFF_2L & _BOREN_OFF_2L & _BORV_46_2L
	CONFIG	PWRT=OFF
	CONFIG	BOREN=OFF
	CONFIG  BORV=46
;	__CONFIG _CONFIG2H, _WDT_OFF_2H & _WDTPS_1_2H 
	CONFIG	WDT=OFF
	CONFIG	WDTPS=32768
#if PIC_TYPE==PIC18F6722
; _CONFIG3L is not implemented on PIC18F6722
;	__CONFIG _CONFIG3L, _MODE_MC_3L & _ADDRBW_ADDR8BIT_3L & _DATABW_DATA8BIT_3L & _WAIT_OFF_3L
#else
	__CONFIG _CONFIG3L, _MODE_MC_3L & _ADDRBW_ADDR8BIT_3L & _DATABW_DATA8BIT_3L & _WAIT_OFF_3L
#endif
#if PIC_TYPE==PIC18F6722
;	__CONFIG _CONFIG3H, _MCLRE_ON_3H & _LPT1OSC_OFF_3H
	CONFIG	MCLRE=ON
	CONFIG	LPT1OSC=OFF
; not implemented on PIC18F6722 & _ECCPMX_PORTH_3H & _CCP2MX_PORTBE_3H
#else
	__CONFIG _CONFIG3H, _MCLRE_ON_3H & _LPT1OSC_OFF_3H & _ECCPMX_PORTH_3H & _CCP2MX_PORTBE_3H
#endif
;	__CONFIG _CONFIG4L, _DEBUG_OFF_4L & _LVP_OFF_4L & _STVREN_OFF_4L & _BBSIZ_BB2K_4L & _XINST_OFF_4L
	CONFIG	DEBUG=OFF
	CONFIG	LVP=OFF
	CONFIG	STVREN=OFF
	CONFIG	BBSIZ=BB2K
	CONFIG	XINST=OFF
;	__CONFIG _CONFIG5L, _CP0_OFF_5L & _CP1_OFF_5L & _CP2_OFF_5L & _CP3_OFF_5L & _CP4_OFF_5L & _CP5_OFF_5L & _CP6_OFF_5L & _CP7_OFF_5L
	CONFIG	CP0=OFF, CP1=OFF, CP2=OFF, CP3=OFF, CP4=OFF, CP5=OFF, CP6=OFF, CP7=OFF
;	__CONFIG _CONFIG5H, _CPB_OFF_5H & _CPD_OFF_5H
	CONFIG	CPB=OFF, CPD=OFF
;	__CONFIG _CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L & _WRT4_OFF_6L & _WRT5_OFF_6L & _WRT6_OFF_6L & _WRT7_OFF_6L
	CONFIG	WRT0=OFF, WRT1=OFF, WRT2=OFF, WRT3=OFF, WRT4=OFF, WRT5=OFF, WRT6=OFF, WRT7=OFF
;	__CONFIG _CONFIG6H, _WRTB_OFF_6H & _WRTC_OFF_6H & _WRTD_OFF_6H
	CONFIG	WRTB=OFF, WRTC=OFF, WRTD=OFF
;	__CONFIG _CONFIG7L, _EBTR0_OFF_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L & _EBTR4_OFF_7L & _EBTR5_OFF_7L & _EBTR6_OFF_7L & _EBTR7_OFF_7L
	CONFIG	EBTR0=OFF, EBTR1=OFF, EBTR2=OFF, EBTR3=OFF, EBTR4=OFF, EBTR5=OFF, EBTR6=OFF, EBTR7=OFF
;	__CONFIG _CONFIG7H, _EBTRB_OFF_7H & _DEVID1 & _IDLOC0
	CONFIG	EBTRB=OFF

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
; Reset vector
; This code will start executing when a reset occurs.

		ORG	0x0000

		goto	MainStart		;go to start of main code

;--------------------------------------------------------------------
;High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

		ORG	0x0008

		GOTO	IntHandle	;HighInt		;go to high priority interrupt routine

;--------------------------------------------------------------------
;Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

		ORG	0x0018
			GOTO	IntHandleLow	; not used - should never occur
		
#if 0
;--------------------------------------------------------------------
StartBoot:
#include		"bootldr.asm"
			GOTO	Start_0x0500
			FILL	(RESET), (Start_0x0500-$)
;--------------------------------------------------------------------
; Bootloader:
			ORG	0x0500
Start_0x0500:
			GOTO	Start		; start
			GOTO	IntHandle	; IntHandleHigh
			GOTO	IntHandleLow	; not used - should never occur
#endif

;--------------------------------------------------------------------
;Start of main program
; The main program code is placed here.
MainStart:
		CLRWDT
		CLRF	INTCON

		CALL	DisableInterrupts
		CALL	ResetRelays
		CALL	PoweronInit

		CALL	PoweronLED_Test

		CALL	AllLightsOn
		CALL	InitSerial1
		CALL	PoweronRAM_Test
		CALL	AllLightsOff

		CALL	InitSerial1
; $$$
aa0:
	CALL	IO_LoopbackTest
	bra	aa0
;	GOTO	InputsTest
;;	GOTO	RelayTest
;;	GOTO	EEPROM_Test
;;	GOTO	ModemTest

	CALL	DetectTerminalActivity
	BTFSC	STATUS,Z
	CALL	TerminalMenu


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
EEPROM_Test:

			CALL	DisableInterrupts
			HALT
;--------------------------------------------------------------------
IO_LoopbackTest:
			CALL	ResetRelays
; Display starting message
			CALL	InitSerial1
			CALL	EnableInterrupts
IO_LoopbackTestContinue:
; Display welcome message
			MOVLW	HIGH	IO_LoopbackMessage
			MOVWF	TBLPTRH
			MOVLW	LOW		IO_LoopbackMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage

			CALL	T_DisplayCRLF
; Initialize variables
			CLRF	FailuresCounter
			CLRF	SuccessesCounter

			MOVLW	D'1'
			MOVWF	RelayNumberTest

IO_LoopbackTestLoop:
			MOVF	RelayNumberTest,w
			CALL	ActivateRelay
; Delay
			CALL	Delay100ms
; Display "Expected:"
			MOVLW	'E'
			CALL	T_SendChar
			MOVLW	'x'
			CALL	T_SendChar
			MOVLW	'p'
			CALL	T_SendChar
			MOVLW	'e'
			CALL	T_SendChar
			MOVLW	'c'
			CALL	T_SendChar
			MOVLW	't'
			CALL	T_SendChar
			MOVLW	'e'
			CALL	T_SendChar
			MOVLW	'd'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar

			MOVLW	HIGH	RelayRegisterArea
			MOVWF	FSR0H
			MOVLW	LOW		RelayRegisterArea
			MOVWF	FSR0L

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue

			CALL	ExtensionBoardPresenseCheck
			BTFSS	STATUS,Z
			BRA		IO_LoopbackTestRetC1

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue
IO_LoopbackTestRetC1:
; Display ' '
			MOVLW	' '
			CALL	T_SendChar

; Display "Actual:"
			MOVLW	'A'
			CALL	T_SendChar
			MOVLW	'c'
			CALL	T_SendChar
			MOVLW	't'
			CALL	T_SendChar
			MOVLW	'u'
			CALL	T_SendChar
			MOVLW	'a'
			CALL	T_SendChar
			MOVLW	'l'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar

			CALL	DisplayInputsHex
; Display ' '
			MOVLW	' '
			CALL	T_SendChar
; Display "Result:"
			MOVLW	'R'
			CALL	T_SendChar
			MOVLW	'e'
			CALL	T_SendChar
			MOVLW	's'
			CALL	T_SendChar
			MOVLW	'u'
			CALL	T_SendChar
			MOVLW	'l'
			CALL	T_SendChar
			MOVLW	't'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
; verify
			CALL	VerifyIO_Test
			BZ		IO_LoopbackTestRetPass
;IO_LoopbackTestRetFail:
			INCF	FailuresCounter,f
			MOVLW	'F'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
			MOVLW	'I'
			CALL	T_SendChar
			MOVLW	'L'
			CALL	T_SendChar
			BRA		IO_LoopbackTestRetC2
IO_LoopbackTestRetPass:
			INCF	SuccessesCounter,f
			MOVLW	'P'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
			MOVLW	'S'
			CALL	T_SendChar
			MOVLW	'S'
			CALL	T_SendChar
			BRA		IO_LoopbackTestRetC2
IO_LoopbackTestRetC2:
; next line
			CALL	T_DisplayCRLF

			MOVF	RelayNumberTest,w
			CALL	DeactivateRelay
			CALL	Delay100ms

				INCF	RelayNumberTest,f
				MOVLW	D'64'+1
				BTFSS	STATUS,Z
				MOVLW	D'32'+1
				SUBWF	RelayNumberTest,w
				BTFSS	STATUS,C
				BRA		IO_LoopbackTestLoop		; BNC
; all done
			CALL	ResetRelays
; Display Results
			MOVLW	'O'
			CALL	T_SendChar
			MOVLW	'K'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	SuccessesCounter,w
			CALL	DisplayDecimal

			MOVLW	' '
			CALL	T_SendChar
			MOVLW	'F'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
			MOVLW	'I'
			CALL	T_SendChar
			MOVLW	'L'
			CALL	T_SendChar
			MOVLW	'E'
			CALL	T_SendChar
			MOVLW	'D'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
; next line
			MOVF	FailuresCounter,w
			CALL	DisplayDecimal
			CALL	T_DisplayCRLF

			BRA		IO_LoopbackTestContinue

IO_LoopbackTestRet:
			RETURN
;--------------------------------------------------------------------
; in: WREG - data to display
DisplayDecimal:
			MOVWF	BinL
			CLRF	BinH
			CALL	Bin2BCD	; result is: bcd1, bcd2, bcd3 (MSB to LSB)
; skip leading '0'
			BCF		Flag,_Success
			MOVF	bcd1,w
			BZ		DisplayDecimal01
			BSF		Flag,_Success
			CALL	S1_DisplayHexValue
DisplayDecimal01:
			BTFSC	Flag,_Success
			BRA		DisplayDecimal01a
			MOVF	bcd2,w
			BZ		DisplayDecimal02
			BSF		Flag,_Success
DisplayDecimal01a:
			CALL	S1_DisplayHexValue
DisplayDecimal02:
; last byte
			BTFSC	Flag,_Success
			BRA		DisplayDecimal02a
			MOVLW	0xF0
			ANDWF	bcd3,w
			BZ		DisplayDecimal03
			BSF		Flag,_Success
DisplayDecimal02a:
			SWAPF	bcd3,w
			ANDLW	0x0F
			CALL	S1_DisplayHex01T		; 4 bits as hex char
DisplayDecimal03:
			MOVF	bcd3,w
			ANDLW	0x0F
			CALL	S1_DisplayHex01T		; 4 bits as hex char

			RETURN

;--------------------------------------------------------------------
; Binary to BCD converter
; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (MSB to LSB)
; used RAM locations: bin1, bin2, bcd1, bcd2, bcd3, temp
Bin2BCD:
			movlw .16 
			movwf temp
			clrf bcd1
			clrf bcd2
			clrf bcd3
			BRA	BIN2BCD_Start
adjdec:
			movlw 0x33
			addwf bcd1,f
			addwf bcd2,f
			addwf bcd3,f

			movlw 0x03
			btfss bcd1,3
			subwf bcd1,f
			btfss bcd2,3
			subwf bcd2,f
			btfss bcd3,3
			subwf bcd3,f

			movlw 0x30
			btfss bcd1,7
			subwf bcd1,f
			btfss bcd2,7
			subwf bcd2,f
			btfss bcd3,7
			subwf bcd3,f

BIN2BCD_Start:
			rlcf BinL,f
			rlcf BinH,f
			rlcf bcd3,f
			rlcf bcd2,f
			rlcf bcd1,f
			decfsz temp,f
			BRA	adjdec

; we have BCD result in bcd1,bcd2,bcd3 (MSB to LSB)
			RETURN

;--------------------------------------------------------------------
; Compare InputPortsArea and RelayRegisterArea
; out: zero flag is set if success
; mod: FSR0, FSR1
VerifyIO_Test:
				MOVLW	HIGH	InputPortsArea
				MOVWF	FSR0H
				MOVLW	LOW		InputPortsArea
				MOVWF	FSR0L

				MOVLW	HIGH	RelayRegisterArea
				MOVWF	FSR1H
				MOVLW	LOW		RelayRegisterArea
				MOVWF	FSR1L

			MOVF	POSTINC0,w
			SUBWF	POSTINC1,w
			BNZ		VerifyIO_TestFail

			MOVF	POSTINC0,w
			SUBWF	POSTINC1,w
			BNZ		VerifyIO_TestFail

			MOVF	POSTINC0,w
			SUBWF	POSTINC1,w
			BNZ		VerifyIO_TestFail

			MOVF	POSTINC0,w
			SUBWF	POSTINC1,w
			BNZ		VerifyIO_TestFail

			CALL	ExtensionBoardPresenseCheck
			BTFSS	STATUS,Z
			BRA		VerifyIO_TestPass

			MOVF	POSTINC0,w
			SUBWF	POSTINC1,w
			BNZ		VerifyIO_TestFail

			MOVF	POSTINC0,w
			SUBWF	POSTINC1,w
			BNZ		VerifyIO_TestFail

			MOVF	POSTINC0,w
			SUBWF	POSTINC1,w
			BNZ		VerifyIO_TestFail

			MOVF	POSTINC0,w
			SUBWF	POSTINC1,w
			BNZ		VerifyIO_TestFail

			BRA		VerifyIO_TestPass
VerifyIO_TestFail:
				BCF		STATUS,Z
				RETLW	0xFF
VerifyIO_TestPass:
				BSF		STATUS,Z
				RETLW	0x00
;--------------------------------------------------------------------
DisplayInputsHex:
				CALL	ReadInputs

				MOVLW	HIGH	InputPortsArea
				MOVWF	FSR0H
				MOVLW	LOW		InputPortsArea
				MOVWF	FSR0L

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue

			CALL	ExtensionBoardPresenseCheck
			BTFSS	STATUS,Z
			BRA		DisplayInputsHexRet

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue
DisplayInputsHexRet:
			RETURN
;--------------------------------------------------------------------
InputsTest:
			RCALL	InitSerial1
			CALL	EnableInterrupts
InputsTestLoop:
			CLRWDT

				CALL	ReadInputs

				MOVLW	HIGH	InputPortsArea
				MOVWF	FSR0H
				MOVLW	LOW		InputPortsArea
				MOVWF	FSR0L

			MOVLW	'>'
			CALL	HW_SerialSendByteW1
			MOVLW	' '
			CALL	HW_SerialSendByteW1

			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue
			MOVLW	':'
			CALL	HW_SerialSendByteW1
			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue
			MOVLW	':'
			CALL	HW_SerialSendByteW1
			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue
			MOVLW	':'
			CALL	HW_SerialSendByteW1
			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue
			MOVLW	':'
			CALL	HW_SerialSendByteW1
			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue
			MOVLW	':'
			CALL	HW_SerialSendByteW1
			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue
			MOVLW	':'
			CALL	HW_SerialSendByteW1
			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue
			MOVLW	':'
			CALL	HW_SerialSendByteW1
			MOVF	POSTINC0,w
			CALL	S1_DisplayHexValue
			MOVLW	CR
			CALL	HW_SerialSendByteW1
			MOVLW	LF
			CALL	HW_SerialSendByteW1


				GOTO	InputsTestLoop
;--------------------------------------------------------------------
; out: InputPortsArea (4 bytes or 8 bytes if ext. board present)
; bit=1 if sensor loop is closed
; note: reads 8 bytes anyway (in current version)
; mod: FSR1
ReadInputs:
;				CALL	ExtensionBoardPresenseCheck
;				MOVLW	D'64'+1
;				BTFSS	STATUS,Z
;				MOVLW	D'32'+1
; initialize ports
				MOVLW	0xFF
				MOVWF	TRISE		; INPUT
; to prevent output latches status change
				BCF		LATD,_OUT_RG_EN
				BCF		TRISD,_OUT_RG_EN	; OUT

				BCF		LATD,_IN_RG_EN
				BCF		TRISD,_IN_RG_EN	; OUT
; Address bits
				BCF		LATD,_IN_RG_A0
				BCF		TRISD,_IN_RG_A0	; OUT
				BCF		LATD,_IN_RG_A1
				BCF		TRISD,_IN_RG_A1	; OUT
				BCF		LATD,_IN_RG_A2
				BCF		TRISD,_IN_RG_A2	; OUT
;
				MOVLW	HIGH	InputPortsArea
				MOVWF	FSR1H
				MOVLW	LOW		InputPortsArea
				MOVWF	FSR1L

				CLRF	TempCounter
ReadInputs01:
; select current register
				MOVF	LATD,w
				ANDLW	0xF8
				IORWF	TempCounter,w
				MOVWF	LATD
; wait for data to stabilize
				NOP
; enable data
				BSF		LATD,_IN_RG_EN
				NOP
				NOP
; read data
				MOVF	PORTE,w
				XORLW	0xFF
				MOVWF	POSTINC1

				BCF		LATD,_IN_RG_EN

				INCF	TempCounter,f
				MOVLW	D'8'
				SUBWF	TempCounter,w
				BNC		ReadInputs01

				RETURN

;--------------------------------------------------------------------
RelayTest:
				MOVLW	0x01
				MOVWF	SelectedRelay
RelayTestLoop:
				MOVF	SelectedRelay,w
				CALL	ActivateRelay
		CALL	AllLightsOn
		CALL	Delay100ms
		CALL	AllLightsOff
		CALL	Delay100ms
				INCF	SelectedRelay,f

				CALL	ExtensionBoardPresenseCheck
				MOVLW	D'64'+1
				BTFSS	STATUS,Z
				MOVLW	D'32'+1
				SUBWF	SelectedRelay,w
				BNC		RelayTestLoopCn
; all done
		CALL	ResetRelays
				GOTO	RelayTest
RelayTestLoopCn:
				GOTO	RelayTestLoop

;--------------------------------------------------------------------
ResetRelays:
; initialize ports
; disable DC
				BCF		LATD,_OUT_RG_EN
				BCF		TRISD,_OUT_RG_EN	; OUT
; disable INPUT registers to enable DATA from PIC
				BCF		LATD,_IN_RG_EN
				BCF		TRISD,_IN_RG_EN	; OUT
; Address bits
				BCF		LATD,_IN_RG_A0
				BCF		TRISD,_IN_RG_A0	; OUT
				BCF		LATD,_IN_RG_A1
				BCF		TRISD,_IN_RG_A1	; OUT
				BCF		LATD,_IN_RG_A2
				BCF		TRISD,_IN_RG_A2	; OUT
; clear DATA port
				CLRF	LATE
				CLRF	TRISE		; OUT

				CLRF	TempCounter
ResetRelays01:
; select current register
				MOVF	LATD,w
				ANDLW	0xF8
				IORWF	TempCounter,w
				MOVWF	LATD
; wait for data to stabilize
				NOP
; latch data
				BSF		LATD,_OUT_RG_EN
				NOP
				NOP
				BCF		LATD,_OUT_RG_EN

				INCF	TempCounter,f
				MOVLW	D'8'
				SUBWF	TempCounter,w
				BNC		ResetRelays01
;
; initialize variables
				MOVLW	HIGH	RelayRegisterArea
				MOVWF	FSR1H
				MOVLW	LOW	RelayRegisterArea
				MOVWF	FSR1L
; main board
				CLRF	POSTINC1
				CLRF	POSTINC1
				CLRF	POSTINC1
				CLRF	POSTINC1
; ext. board
				CLRF	POSTINC1
				CLRF	POSTINC1
				CLRF	POSTINC1
				CLRF	POSTINC1

				RETURN

;--------------------------------------------------------------------
; in: WREG = Relay number (01..D'32', or 01..D'64' if Extension Board present)
ActivateRelay:
			CALL	RelayCommonBegin
; set current bit to '1'
				IORWF	INDF1,f
				MOVF	INDF1,w
; update Resister
				MOVWF	LATE
; Enable LATCH operation
				BSF		LATD,_OUT_RG_EN
				NOP
; Deactivate LATCH (data latched already)
				BCF		LATD,_OUT_RG_EN
				RETURN

;--------------------------------------------------------------------
; in: WREG = Relay number (01..D'32', or 01..D'64' if Extension Board present)
DeactivateRelay:
			CALL	RelayCommonBegin
; set current bit to '0'
				XORLW	0xFF
				ANDWF	INDF1,f
				MOVF	INDF1,w
; update Resister
				MOVWF	LATE
; Enable LATCH operation
				BSF		LATD,_OUT_RG_EN
				NOP
; Deactivate LATCH (data latched already)
				BCF		LATD,_OUT_RG_EN
				RETURN
;--------------------------------------------------------------------
; for Activate/Deactivate
RelayCommonBegin:
				MOVWF	RelayNumber
				MOVF	RelayNumber,f
				BZ		ActivateRelayErr
				DECF	RelayNumber,f
; initialize ports
; disable DC
				BCF		LATD,_OUT_RG_EN
				BCF		TRISD,_OUT_RG_EN	; OUT
; disable INPUT registers to enable DATA from PIC
				BCF		LATD,_IN_RG_EN
				BCF		TRISD,_IN_RG_EN	; OUT
; DATA port
				CLRF	LATE
				CLRF	TRISE		; OUT
; Address bits
				BCF		LATD,_IN_RG_A0
				BCF		TRISD,_IN_RG_A0	; OUT
				BCF		LATD,_IN_RG_A1
				BCF		TRISD,_IN_RG_A1	; OUT
				BCF		LATD,_IN_RG_A2
				BCF		TRISD,_IN_RG_A2	; OUT
#if 1
; RelayNumber range check
				CALL	ExtensionBoardPresenseCheck
				MOVLW	D'64'+1
				BTFSS	STATUS,Z
				MOVLW	D'32'+1
				SUBWF	RelayNumber,w
				BNC		ActivateRelayCn
; out of range
ActivateRelayErr:
				MOVLW	_RelayNumberOutOfRange
				CALL	CriticalError
; continue
#endif
ActivateRelayCn:
; update Redister number
			MOVF	LATD,w
			ANDLW	0xF8
			MOVWF	temp
				RRNCF	RelayNumber,w
				RRNCF	WREG,W
				RRNCF	WREG,W
				ANDLW	0x07
				MOVWF	ByteNumber
			IORWF	temp,w
			MOVWF	LATD
; prepare register data
; Select required Data Area for the corresponding register
				MOVLW	HIGH	RelayRegisterArea
				MOVWF	FSR1H
				MOVLW	LOW	RelayRegisterArea
				ADDWF	ByteNumber,w
				MOVWF	FSR1L
				BTFSC	STATUS,C
				INCF	FSR1H,f

				MOVF	RelayNumber,w
				ANDLW	0x07
				CALL	GetBitMask
				RETURN
;--------------------------------------------------------------------
; out: zero flag is set if Extension Board present
ExtensionBoardPresenseCheck:
; reprogram port for input
				BSF		TRISC,_NOT_EXT_BOARD_PRESENSE
				BSF	STATUS,Z		; expect positive result
				BTFSC	PORTC,_NOT_EXT_BOARD_PRESENSE
				BCF	STATUS,Z
				RETURN

;--------------------------------------------------------------------
; in: WREG = bit number (0x0..0x07)
; out: WREG = bit mask (0x01..0x80)
; out: zero flag is set if OK
GetBitMask:
				MOVWF	temp
				ANDLW	0xF8
				BZ		GetBitMaskCn
; out of range error
				BCF		STATUS,Z	; Result is Error
				RETLW	0x00
GetBitMaskCn:

			MOVF	temp,w
#if _NEXT_CMD_REL==2
			ADDWF	temp,w
#else
	ERROR
#endif
			MOVWF	Offset

			MOVLW	LOW		BitMaskBranch_Table	;
			ADDWF	Offset,f		;
			MOVLW	HIGH	BitMaskBranch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
; Result is OK
				BSF	STATUS,Z		; Result is OK
			MOVWF	PCL			; load computed offset in PCL
BitMaskBranch_Table:
			RETLW	0x01
			RETLW	0x02
			RETLW	0x04
			RETLW	0x08
			RETLW	0x10
			RETLW	0x20
			RETLW	0x40
			RETLW	0x80

;--------------------------------------------------------------------
#include	"SLM24_P.asm"
;--------------------------------------------------------------------
ModemTest:
		MOVLW	CR
		CALL	HW_SerialSendByteW1
		MOVLW	LF
		CALL	HW_SerialSendByteW1
		MOVLW	'T'
		CALL	HW_SerialSendByteW1
		MOVLW	'E'
		CALL	HW_SerialSendByteW1
		MOVLW	'S'
		CALL	HW_SerialSendByteW1
		MOVLW	'T'
		CALL	HW_SerialSendByteW1
		MOVLW	CR
		CALL	HW_SerialSendByteW1
		MOVLW	LF
		CALL	HW_SerialSendByteW1

			CALL	ResetModem
			RCALL	InitSerial1
			CALL	EnableInterrupts
ModemTestLoop:
			CLRWDT
#if 0
A000:
			CLRWDT
			CALL	CheckModemFIFO
		GOTO	A000

			CALL	GetByteFromTerm1
			BTFSC	STATUS,Z
			GOTO	A001
			MOVWF	TempChar
			CALL	WriteModemData
A001:
			BRA		A000
#endif
; check data from the modem
			CALL	CheckModemRX
			BZ	ModemTestLoop02		; no data from the modem
; we have data from the modem - send them to COM1
			CALL	ReadModemData
			CALL	PutByteToTX1_Queue
			BTFSC	STATUS,Z
			CALL	TX_COM1_Error01
			CALL	RX_TX1
			BRA		ModemTestLoop02

ModemTestLoop02:
			CALL	CheckT_RX1_Status
			BNZ	ModemTestLoop01
; still no data from COM1
			BRA	ModemTestLoop03
ModemTestLoop01:			
; get data from COM1
			CALL	GetByteFromRX1_Queue
			BZ		RX_COM1_Error01
; send data to the modem
;;			MOVWF	temp
;;			CALL	CheckModemTX
;;			BNZ		ModemTestLoop03
; modem is ready to receive data
;;			MOVF	temp,w
			CALL	WriteModemData
; data not ready
ModemTestLoop03:
			CALL	RX_TX1
			GOTO	ModemTestLoop
;--------------------------------------------------------------------
Trap_Error01:
			MOVLW	0x1A
			GOTO	CriticalError
;--------------------------------------------------------------------
Trap_Error02:
			MOVLW	0x1B
			GOTO	CriticalError
;--------------------------------------------------------------------
RX_COM1_Error01:
			MOVLW	0x10
			GOTO	CriticalError
;--------------------------------------------------------------------
TX_COM1_Error01:
			MOVLW	0x11
			GOTO	CriticalError

;--------------------------------------------------------------------
AllLightsOn:
			BSF	LATA,_MODEM_STATUS_LED
			BSF	LATD,_MODEM_RX_LED
			BSF	LATD,_MODEM_TX_LED
			BSF	LATA,_MODEM_CD_LED
; Serial (turn off LEDs)
			BSF	LATC,_TX1
			BSF	LATG,_TX2
			RETURN
;--------------------------------------------------------------------
AllLightsOff:
			BCF	LATA,_MODEM_STATUS_LED
			BCF	LATD,_MODEM_RX_LED
			BCF	LATD,_MODEM_TX_LED
			BCF	LATA,_MODEM_CD_LED
; Serial (turn off LEDs)
			BSF	LATC,_TX1
			BSF	LATG,_TX2
			RETURN

;--------------------------------------------------------------------
PoweronLED_Test:
; reset all ports and LEDs
; set PORTA to Digital output mode
				CLRF	LATA
				MOVLW	(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)
				MOVWF	ADCON1
; set all bits to output
				CLRF	TRISA

; disable SERIAL1
				BCF	RCSTA1,SPEN

				CLRF	LATC
				MOVLW	0x00
				MOVWF	TRISC

				CLRF	LATD
				MOVLW	0x00
				MOVWF	TRISD

; disable SERIAL2
				BCF	RCSTA2,SPEN

				CLRF	LATG
				MOVLW	0x00
				MOVWF	TRISG

; deactivate TX1 LED
				BSF	LATC,_TX1
; deactivate TX2 LED
				BSF	LATG,_TX2

; activate LEDs one by one from left to right

; 1: activate modem status LED
;				BCF	TRISA,_MODEM_STATUS_LED
; activate LED
				BSF	LATA,_MODEM_STATUS_LED
				CALL	Delay100ms
; deactivate LED
				BCF	LATA,_MODEM_STATUS_LED
				CALL	Delay100ms
; 2: activate modem RX LED
				BSF	LATD,_MODEM_RX_LED
				CALL	Delay100ms
; deactivate modem RX LED
				BCF	LATD,_MODEM_RX_LED
				CALL	Delay100ms
; 3: activate modem TX LED
				BSF	LATD,_MODEM_TX_LED
				CALL	Delay100ms
; deactivate modem TX LED
				BCF	LATD,_MODEM_TX_LED
				CALL	Delay100ms
; 4: activate modem CD LED
				BSF	LATA,_MODEM_CD_LED
				CALL	Delay100ms
; deactivate modem CD LED
				BCF	LATA,_MODEM_CD_LED
				CALL	Delay100ms
#if 0
; cannot control this LED - it depends on hardware signal
; 5: activate RX1 LED
				BSF	LATC,_RX1
				CALL	Delay100ms
#endif
; 6: activate TX1 LED
;;				BCF	LATC,_TX1
				CALL	Delay100ms
; deactivate TX1 LED
				BSF	LATC,_TX1
				CALL	Delay100ms
#if 0
; cannot control this LED - it depends on hardware signal
; 7: activate RX2 LED
				BSF	LATC,_RX1
				CALL	Delay100ms
#endif
; 8: activate TX2 LED
;;				BCF	LATG,_TX2
				CALL	Delay100ms
; deactivate TX2 LED
				BSF	LATG,_TX2
				CALL	Delay100ms
				RETURN
;--------------------------------------------------------------------
#include "dly_p18.asm"
;--------------------------------------------------------------------
#include		"const.asm"
#include		"ram.asm"
#include		"pins.asm"
#include		"eei_p18.asm"
#include		"eei_map.asm"

#include "sram.asm"
;	*** low priority interrupt code goes here ***
;--------------------------------------------------------------------
PoweronRAM_Test:
				CALL	SRAM_Init
; Initialize addresses
				CLRF	SRAM_AddressG
				CLRF	SRAM_AddressH
				CLRF	SRAM_AddressL
#if 0
; TEST SIGNALS
AL00:
; Initialize addresses
			CLRWDT
				CLRF	SRAM_AddressG
				CLRF	SRAM_AddressH
				CLRF	SRAM_AddressL
AL01:
				MOVLW	0x55
				CALL	SRAM_Write
				MOVLW	0xAA
				CALL	SRAM_Write
				CALL	IncSRAM_Address
			MOVLW	0xFE
			ANDWF	SRAM_AddressG,w
			BTFSC	STATUS,Z
			BRA	AL01
			GOTO	AL00
; $$$ DELETEME
; check Address overflow Error condition
AA01:
				CLRWDT
				MOVLW	0x55
				CALL	SRAM_Write
				MOVLW	0xAA
				CALL	SRAM_Write
				CALL	IncSRAM_Address
				GOTO	AA01
#endif
; Prepare Data pattern 1 (FILL)
				MOVLW	0xFE
				MOVWF	SRAM_Data
				MOVLW	0x00
				MOVWF	SRAM_TestCounter
PoweronRAM_TestL01:
				MOVF	SRAM_Data,w
				CALL	SRAM_Write
				DECF	SRAM_Data,f		; next data to write
				CALL	IncSRAM_Address
#if 1
; full size test
			MOVLW	0xFE
			ANDWF	SRAM_AddressG,w
			BTFSC	STATUS,Z
#else
				DECFSZ	SRAM_TestCounter,f
#endif
				BRA		PoweronRAM_TestL01

; Check Data pattern 1 (VERIFY)
; Initialize addresses
				CLRF	SRAM_AddressG
				CLRF	SRAM_AddressH
				CLRF	SRAM_AddressL

				MOVLW	0xFE
				MOVWF	SRAM_DataV
				MOVLW	0x00
				MOVWF	SRAM_TestCounter
PoweronRAM_TestV01:
				CALL	SRAM_Read
; verify data
;				MOVF	SRAM_Data,w
				SUBWF	SRAM_DataV,w
				BZ		PoweronRAM_TestV01_OK
; SRAM TEST ERROR
				CALL	SRAM_TestDisplayError
PoweronRAM_TestV01_OK:				
				DECF	SRAM_DataV,f		; next data expected
				CALL	IncSRAM_Address
#if 1
; full size test
			MOVLW	0xFE
			ANDWF	SRAM_AddressG,w
			BTFSC	STATUS,Z
#else
				DECFSZ	SRAM_TestCounter,f
#endif
				BRA		PoweronRAM_TestV01

				RETURN
;--------------------------------------------------------------------
; Display Address, expected data, actual data on SERIAL1
SRAM_TestDisplayError:
		MOVLW	CR
		CALL	HW_SerialSendByteW1
		MOVLW	LF
		CALL	HW_SerialSendByteW1
		MOVLW	'S'
		CALL	HW_SerialSendByteW1
		MOVLW	'R'
		CALL	HW_SerialSendByteW1
		MOVLW	'A'
		CALL	HW_SerialSendByteW1
		MOVLW	'M'
		CALL	HW_SerialSendByteW1
		MOVLW	' '
		CALL	HW_SerialSendByteW1
		MOVLW	'T'
		CALL	HW_SerialSendByteW1
		MOVLW	'e'
		CALL	HW_SerialSendByteW1
		MOVLW	's'
		CALL	HW_SerialSendByteW1
		MOVLW	't'
		CALL	HW_SerialSendByteW1
		MOVLW	' '
		CALL	HW_SerialSendByteW1
		MOVLW	'E'
		CALL	HW_SerialSendByteW1
		MOVLW	'r'
		CALL	HW_SerialSendByteW1
		MOVLW	'r'
		CALL	HW_SerialSendByteW1
		MOVLW	'o'
		CALL	HW_SerialSendByteW1
		MOVLW	'r'
		CALL	HW_SerialSendByteW1
		MOVLW	':'
		CALL	HW_SerialSendByteW1
		MOVLW	' '
		CALL	HW_SerialSendByteW1
		MOVLW	'A'
		CALL	HW_SerialSendByteW1
		MOVLW	':'
		CALL	HW_SerialSendByteW1

			MOVF	SRAM_AddressG,w
			CALL	S1_DisplayHexValue
			MOVF	SRAM_AddressH,w
			CALL	S1_DisplayHexValue
			MOVF	SRAM_AddressL,w
			CALL	S1_DisplayHexValue

		MOVLW	' '
		CALL	HW_SerialSendByteW1
		MOVLW	'D'
		CALL	HW_SerialSendByteW1
		MOVLW	':'
		CALL	HW_SerialSendByteW1

		MOVF	SRAM_Data,w
		CALL	S1_DisplayHexValue
		MOVLW	'-'
		CALL	HW_SerialSendByteW1
		MOVF	SRAM_DataV,w
		CALL	S1_DisplayHexValue

		MOVLW	' '
		CALL	HW_SerialSendByteW1
				RETURN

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
; used only temporary for testing purpose
TEST:
		CLRWDT
		CALL	ModemCD_LED_On
		CALL	Delay1s
		CALL	ModemCD_LED_Off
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
		CLRF	LATG
		MOVLW	_Init_G
		MOVWF	TRISG
;
		BCF	TRISG,_TX1
; initialize PORTD
		CLRF	LATD
		MOVLW	_Init_D
		MOVWF	TRISD

		CLRF	LATE
		MOVLW	_Init_E
		MOVWF	TRISE
; 
		RETURN

;--------------------------------------------------------------------
ModemStatusLED_On:
		BSF	LATA,_MODEM_STATUS_LED
		RETURN
;--------------------------------------------------------------------
ModemStatusLED_Off:
		BCF	LATA,_MODEM_STATUS_LED
		RETURN
;--------------------------------------------------------------------
ModemCD_LED_On:
		BSF	LATA,_MODEM_CD_LED
		RETURN
;--------------------------------------------------------------------
ModemCD_LED_Off:
		BCF	LATA,_MODEM_CD_LED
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
			BRA		T_SendChar
;--------------------------------------------------------------------
; sends data to PC/Modem port
T_SendChar:
			GOTO	HW_SerialSendByteW1	; $$$

;--------------------------------------------------------------------
; activity on PC terminal detected
TerminalMenu:
			RCALL	InitSerial1
			CALL	EnableInterrupts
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
			LFSR	FSR1,TerminalTextBuffer
TerminalActivityDetected01:
;			CALL	T_GetChar
			CALL	GetByteFromTerm1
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
			MOVWF	POSTINC1
; verify range
		MOVLW	HIGH	(TerminalTextBuffer+_TerminalTextBufferLength)
		SUBWF	FSR1H,w
		BNZ	TerminalActivityDetected02
		MOVLW	LOW	(TerminalTextBuffer+_TerminalTextBufferLength)
		SUBWF	FSR1L,w
TerminalActivityDetected02:
		BNC	TerminalActivityDetected02a
; buffer overflow (>=max)
		MOVF	POSTDEC1,w
		CLRF	POSTINC1
		MOVF	POSTDEC1,w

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
		SUBWF	FSR1H,w
		BNZ	TerminalActivityDetectedBS1
		MOVLW	LOW	(TerminalTextBuffer+0x00)
		SUBWF	FSR1L,w
		BZ	TerminalActivityDetectedBS2		; first position - do nothing
TerminalActivityDetectedBS1:
		MOVF	POSTDEC1,w

		MOVLW	0x08
		CALL	T_SendChar
		MOVLW	' '
		CALL	T_SendChar
		MOVLW	0x08
		CALL	T_SendChar
TerminalActivityDetectedBS2:
			BRA	TerminalActivityDetected01
			
TerminalActivityDetectedFinCR:
			CLRF	POSTINC1
; display string number
#if 1
; remove later !!!
			CALL	T_DisplayCRLF
; Display string
			LFSR	FSR1,TerminalTextBuffer
TAD_Test01_Start:
			MOVF	POSTINC1,w
			BZ	TAD_Test01_Fin
			CALL	T_SendChar
			BRA	TAD_Test01_Start
TAD_Test01_Fin:	
#endif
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
			MOVLW	_HelpNum
			SUBWF	temp,w
			BNZ	TAD_002
; show help
			BRA	TAD_003a
TAD_002:
			MOVLW	_QuestionNum
			SUBWF	temp,w
			BNZ	TAD_003
; show help
TAD_003a:
			MOVLW	HIGH	HelpCommandMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	HelpCommandMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
			BRA	TerminalActivityDetectedFin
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
;	CALL	S1_DisplayHexValue
		CALL	ParseTermParam
		BZ	TAD004d
#endif
	MOVFF	EE_AddressH,WREG
	CALL	S1_DisplayHexValue
	MOVFF	EE_AddressL,WREG
	CALL	S1_DisplayHexValue
	MOVFF	ParameterType,WREG
	CALL	S1_DisplayHexValue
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
;			CALL	S1_DisplayHexValue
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
; out: EE_AddressH, EE_AddressL, ParameterType (if string found)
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
		MOVFF	TABLAT,ParameterType
;		TBLRD	*+		; get low byte of address from program memory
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
			MOVFF	ParameterType,WREG
			ANDLW	0x0F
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
;----------------- Display Hexadecimal Value (Byte) -----------------
S1_DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			RCALL	S1_DisplayHex01T
; Process lower 4 Bits
			MOVF	HexValue,w
			RCALL	S1_DisplayHex01T
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
S1_DisplayHex01T:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			BRA     S1_NumberLT
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			BRA     S1_NumberL1T
S1_NumberLT:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
S1_NumberL1T:
			BRA		S1_SendChar
S1_SendChar:
			GOTO	HW_SerialSendByteW1
;--------------------------------------------------------------------
; in: EE_AddressH, EE_AddressL
; in: ParameterType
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
			CALL	S1_DisplayHexValue
			BRA	PrintTermParamRet
PrintTermParamByte:
			CALL	SelectedEE_Read			; ExtEE_Read
			CALL	S1_DisplayHexValue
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
			CALL	CriticalErrorReboot
; clear result on error
			CLRF	Digit8
			BRA	PNR_ParseParamDecimal8_Err
; incorrect parameter value (not decimal digit)
PNR_ParseParamDecimal8_Err:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
; write to internal EEPROM depending on
; in: ParameterType (bit 7: 0=int, 1=ext)
; in: EE_AddressH, EE_AddressL
; in: W: data to write
SelectedEE_Write:
; keep W
			MOVFF	WREG,EE_Data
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
; read from internal or external EEPROM depending on
; ParameterType (bit 7: 0=int, 1=ext)
; out: W
SelectedEE_Read:
; check internal or external eeprom
;SelectedEE_ReadInt:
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
IncEE_Address:
			INCF	EE_AddressL,f
			BNZ	IncEE_AddressRet
			INCF	EE_AddressH,f
IncEE_AddressRet:
			RETURN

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
; Device terminal commands
#define SIZEOF_WORD	2
DeviceCommandsTable:
_ShowNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			DW	_Show
_SetNum			EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			DW	_Set
_VerNum			EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			DW	_Ver
_HelpNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			DW	_Help
_QuestionNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			DW	_QuestionData
; End of table
			DW	0x0000

;--------------------------------------------------------------------
CriticalError:
; keep error code
			MOVWF	ErrorCode
#if 1
; send Error code to SERIAL1
		CALL	InitSerial1
;  send "ERROR:"
		MOVLW	CR
		CALL	HW_SerialSendByteW1
		MOVLW	LF
		CALL	HW_SerialSendByteW1
		MOVLW	'C'
		CALL	HW_SerialSendByteW1
		MOVLW	'r'
		CALL	HW_SerialSendByteW1
		MOVLW	'i'
		CALL	HW_SerialSendByteW1
		MOVLW	't'
		CALL	HW_SerialSendByteW1
		MOVLW	'i'
		CALL	HW_SerialSendByteW1
		MOVLW	'c'
		CALL	HW_SerialSendByteW1
		MOVLW	'a'
		CALL	HW_SerialSendByteW1
		MOVLW	'l'
		CALL	HW_SerialSendByteW1
		MOVLW	' '
		CALL	HW_SerialSendByteW1
		MOVLW	'E'
		CALL	HW_SerialSendByteW1
		MOVLW	'r'
		CALL	HW_SerialSendByteW1
		MOVLW	'r'
		CALL	HW_SerialSendByteW1
		MOVLW	'o'
		CALL	HW_SerialSendByteW1
		MOVLW	'r'
		CALL	HW_SerialSendByteW1
		MOVLW	'.'
		CALL	HW_SerialSendByteW1
		MOVLW	' '
		CALL	HW_SerialSendByteW1
		MOVLW	'C'
		CALL	HW_SerialSendByteW1
		MOVLW	'o'
		CALL	HW_SerialSendByteW1
		MOVLW	'd'
		CALL	HW_SerialSendByteW1
		MOVLW	'e'
		CALL	HW_SerialSendByteW1
		MOVLW	':'
		CALL	HW_SerialSendByteW1
		MOVLW	' '
		CALL	HW_SerialSendByteW1
#endif
			MOVF	ErrorCode,w
			CALL	S1_DisplayHexValue
		MOVLW	' '
		CALL	HW_SerialSendByteW1
;		MOVLW	CR
;		CALL	HW_SerialSendByteW1
;		MOVLW	LF
;		CALL	HW_SerialSendByteW1
			RETURN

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
_Help:
			DB	'h','e'
			DB	'l','p'
			DB	0x00,0x00

;--------------------------------------------------------------------
_QuestionData		DB	'?',0x00

;--------------------------------------------------------------------
; Device configuration parameters
; Table format:
;  String address
;  TypeOfParam (bits 6..4), Length of param (bits 3..0)
;  EEPROM address
; (!) if EEPROM address changed - update it in init (set defaults) and pre-flight check procedures
DeviceConfigParamTable:
		DW	_EEi_DeviceID	; S
		DW	((TYPE_STRING<<4)|D'15')

; end of parameters
			DW	0x0000
		DW	0x0000
		DW	0x0000
;--------------------------------------------------------------------
; DeviceID: {String}
_DeviceID:
			DB	'D','e'
			DB	'v','i'
			DB	'c','e'
			DB	'I','D'
			DB	0x00,0x00

;--------------------------------------------------------------------
TerminalStartMessage:
			DB	CR,LF
			DB	'>',' '
			DB	'M','D'
			DB	'2',' '
			DB	'C','o'
			DB	'n','f'
			DB	'i','g'
			DB	'u','r'
			DB	'a','t'
			DB	'i','o'
			DB	'n',' '
			DB	'm','e'
			DB	'n','u'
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
HelpCommandMessage:
			DB	CR,LF
			DB	'C','o'
			DB	'm','m'
			DB	'a','n'
			DB	'd',' '
			DB	'l','i'
			DB	's','t'
			DB	':',CR
			DB	LF,' '
			DB	0x00,0x00
;--------------------------------------------------------------------
VersionMessage:
			DB	'R','e'
			DB	'v','.'
;			DB	VERSION_STRING01,VERSION_STRING02
;			DB	VERSION_STRING03,VERSION_STRING04
;			DB	VERSION_STRING05,VERSION_STRING06
;			DB	VERSION_STRING07,VERSION_STRING08
;			DB	VERSION_STRING09,VERSION_STRING10
			DB	CR,LF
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
IO_LoopbackMessage:
			DB	CR,LF
			DB	'I','n'
			DB	'p','u'
			DB	't',' '
			DB	'a','n'
			DB	'd',' '
			DB	'o','u'
			DB	't','p'
			DB	'u','t'
			DB	' ','p'
			DB	'o','r'
			DB	't','s'
			DB	' ','t'
			DB	'e','s'
			DB	't',' '
			DB	'(','p'
			DB	'l','e'
			DB	'a','s'
			DB	'e',' '
			DB	'c','o'
			DB	'n','n'
			DB	'e','c'
			DB	't',' '
			DB	't','e'
			DB	's','t'
			DB	' ','c'
			DB	'a','b'
			DB	'l','e'
			DB	's',')'
			DB	' ',CR
			DB	LF,0x00

;--------------------------------------------------------------------
;End of program

		END
