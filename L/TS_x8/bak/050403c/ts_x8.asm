; Date: 2005-0402
;--------- Project 'L\TS_x8 - 8-channel temperature sensor' ---------
;--------------------------------------------------------------------
; Status: initial

#define CLOCK	D'7372800'
#define	PIC16F628A	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F628A
#include <p16f628a.inc>        ; processor specific variable definitions
	__CONFIG _CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
		  	CALL	InitSerialHW
		CALL	ActLEDon
		CALL	Delay1s
		CALL	ActLEDoff
#if 0
; DEBUG
Loop:
	MOVLW	0x00
	MOVWF	DSSIGN
	MOVLW	0x2D
	MOVWF	DSMAG
			MOVLW	EnvTemperatureText
			MOVWF	FSR
	CALL	ConvertTemperatureToText

	CLRWDT
	CALL	MeasureTemperatureT0	
		GOTO	Loop
#endif

;--------------------------------------------------------------------
MainLoop:
			CLRWDT
TerminalActivityDetected00:
; Display prompt
			CALL	T_DisplayCRLF
			MOVLW	'>'
			CALL	T_SendChar
			MOVLW	' '
			CALL	T_SendChar
; enter user text to buffer
			MOVLW	TerminalTextBuffer
			MOVWF	FSR
TerminalActivityDetected01:
			CALL	T_GetChar
;			CALL	GetByteFromTerm
;			BTFSS	STATUS,Z
;			GOTO	TerminalActivityDetected00	; Error
; received OK
			MOVWF	TempChar
			SUBLW	ESC
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetected00 ; TerminalActivityDetectedFinESC
			MOVF	TempChar,w
			SUBLW	CR
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedFinCR
			MOVF	TempChar,w
			SUBLW	BS
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedBS
			MOVF	TempChar,w
			CALL	VerifyChar
			BTFSS	STATUS,Z
			GOTO	TerminalActivityDetected01

		CALL	ActLEDon
			MOVF	TempChar,w
			CALL	T_SendChar
		CALL	ActLEDoff
; place current char to buffer
			MOVF	TempChar,w
			MOVWF	INDF
			INCF	FSR,f
; verify range
		MOVLW	TerminalTextBuffer+_TerminalTextBufferLength
		SUBWF	FSR,w
		BTFSS	STATUS,C
		GOTO	TerminalActivityDetected02a
; buffer overflow (>=max)
		DECF	FSR,f
		MOVF	INDF,w
		CLRF	INDF
		INCF	FSR,f

		MOVLW	0x08
		CALL	T_SendChar
		MOVLW	' '
		CALL	T_SendChar
		MOVLW	0x08
		CALL	T_SendChar
TerminalActivityDetected02a:
		
			GOTO	TerminalActivityDetected01
TerminalActivityDetectedBS:
; verify range
		MOVLW	TerminalTextBuffer+0x00
		SUBWF	FSR,w
		BTFSC	STATUS,Z
		GOTO	TerminalActivityDetectedBS2		; first position - do nothing
TerminalActivityDetectedBS1:
		MOVF	INDF,w
		DECF	FSR,f

		MOVLW	0x08
		CALL	T_SendChar
		MOVLW	' '
		CALL	T_SendChar
		MOVLW	0x08
		CALL	T_SendChar
TerminalActivityDetectedBS2:
			GOTO	TerminalActivityDetected01
			
TerminalActivityDetectedFinCR:
			CLRF	INDF
			INCF	FSR,f
; display string number
;$$$$$$
		CALL	T_DisplayCRLF

			MOVLW	TerminalTextBuffer
			MOVWF	FSR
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

			GOTO	MainLoop
;			GOTO	MainCycle

;--------------------------------------------------------------------
ActLEDon:
			BSF	RAMportA,_ActLED
			GOTO	UpdatePortA
;--------------------------------------------------------------------
ActLEDoff:
			BCF	RAMportA,_ActLED
			GOTO	UpdatePortA
;--------------------------------------------------------------------
UpdatePortA:
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
#include	"ser16hw.asm"

;--------------------------------------------------------------------
#include	"delays.asm"

;--------------------------------------------------------------------
T_DisplayCRLF:
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			GOTO	T_SendChar

;--------------------------------------------------------------------
; out: zero flag is set if char is valid
; mod: temp
VerifyChar:
			MOVWF	temp
			MOVLW	' '
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	VerifyCharErr
			MOVLW	0x7F
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	VerifyCharErr
VerifyCharOk:
			MOVF	temp,w
			BSF	STATUS,Z
			RETURN
VerifyCharErr:
			MOVF	temp,w
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
; in: FSR-command buffer (zero-terminated)
ParseCommand:
; verify "AT" prefix
			MOVF	INDF,w
			CALL	ToUpper
			SUBLW	'A'
			BTFSS	STATUS,Z
			GOTO	ParseCommandError

			INCF	FSR,f
			MOVF	INDF,w
			CALL	ToUpper
			SUBLW	'T'
			BTFSS	STATUS,Z
			GOTO	ParseCommandError

			INCF	FSR,f
			MOVF	INDF,w
			CALL	ToUpper
			SUBLW	'R'
			BTFSS	STATUS,Z
			GOTO	ParseCommandError

			INCF	FSR,f
			MOVF	INDF,w
			CALL	ToUpper
			SUBLW	'T'
			BTFSC	STATUS,Z
			GOTO	ParseCommandATRT

			GOTO	ParseCommandError
ParseCommandError:
; unrecognized command
			MOVLW	'?'
			CALL	T_SendChar
			CALL	T_DisplayCRLF
#if 0
			MOVLW	HIGH	UnrecognizedCommandMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	UnrecognizedCommandMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
#endif
ParseCommandRet:
			RETURN

;--------------------------------------------------------------------
ParseCommandATRT:
			INCF	FSR,f
			MOVF	INDF,w
			CALL	ToUpper
			SUBLW	'A'
			BTFSC	STATUS,Z
			GOTO	ParseCommandATRTA

			MOVF	INDF,w
			CALL	ToUpper
			SUBLW	'L'
			BTFSC	STATUS,Z
			GOTO	ParseCommandATRTL
;$$$
			RETURN
;--------------------------------------------------------------------
ParseCommandATRTA:
			CALL	CheckDS1820_0
			BCF	SensorPresenseFlag,0
			BTFSC	STATUS,Z
			BSF	SensorPresenseFlag,0

			CALL	ReadDS1820_0_FirstCmd
; Delay 
			CALL	Delay1000ms

			BTFSC	SensorPresenseFlag,0
			CALL	MeasureTemperatureT0
			BTFSS	SensorPresenseFlag,0
			CALL	DisplayNA

			CALL	T_DisplayCRLF
			RETURN

;--------------------------------------------------------------------
DisplayNA:
			RETURN
;--------------------------------------------------------------------
ParseCommandATRTL:
;0
			CALL	CheckDS1820_0
			BCF	SensorPresenseFlag,0
			BTFSC	STATUS,Z
			BSF	SensorPresenseFlag,0
;1
			CALL	CheckDS1820_1
			BCF	SensorPresenseFlag,1
			BTFSC	STATUS,Z
			BSF	SensorPresenseFlag,1

			CALL	ReadDS1820_0_FirstCmd
			CALL	ReadDS1820_1_FirstCmd
; Delay 
			CALL	Delay1000ms

;0
			BTFSC	SensorPresenseFlag,0
			CALL	MeasureTemperatureT0
			BTFSS	SensorPresenseFlag,0
			CALL	DisplayNA
#if 1
			MOVLW	','
			CALL	T_SendChar
;1
			BTFSC	SensorPresenseFlag,1
			CALL	MeasureTemperatureT1
			BTFSS	SensorPresenseFlag,1
			CALL	DisplayNA
#endif
			CALL	T_DisplayCRLF

		CALL	CheckRX_Status
	 	MOVWF	temp
		SUBLW	0xFF
		BTFSC	STATUS,Z
		GOTO	ParseCommandATRTL	; data not ready

			RETURN
;--------------------------------------------------------------------
MeasureTemperatureT0:
			CALL	ReadDS1820_0
			BTFSS	STATUS,Z
			GOTO	MeasureTemperatureT0_Error
; Results 
#if 0
			MOVLW	'T'
			CALL	T_SendChar
			MOVLW	'0'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	DSSIGN,w
			CALL	T_DisplayHexValue
			MOVF	DSMAG,W
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
#endif
#if 1
; check sign
			MOVF	DSSIGN,f
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRF	DSMAG,w

; Display temperature on terminal and place to [FSR]
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	ConvertTemperatureToText
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	T_DisplayMessageFSR

#endif
			GOTO	MeasureTemperatureT0_Ret
MeasureTemperatureT0_Error:
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			GOTO	MeasureTemperatureT0_Ret
MeasureTemperatureT0_Ret:
			RETURN

;--------------------------------------------------------------------
; Check Sensor presense
CheckDS1820_0:
; initialize ports (High-Z)
		BSF	DSPORT0_RAM,DSBIT0
		MOVF	DSPORT0_RAM,w
		MOVWF	DSPORT0_OUT
			BSF	STATUS,RP0
			BSF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
			CALL	Delay720us
; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
		BCF	DSPORT0_RAM,DSBIT0
		MOVF	DSPORT0_RAM,w
		MOVWF	DSPORT0_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
		BSF	DSPORT0_RAM,DSBIT0
		MOVF	DSPORT0_RAM,w
		MOVWF	DSPORT0_OUT
; Wait
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT0_IN,DSBIT0
			GOTO	ReadDS1820_0_NA

			CALL	Delay720us
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT0_IN,DSBIT0
			GOTO	ReadDS1820_0_NA
; DS1820 PRESENSE verified OK
; 
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
ReadDS1820_0_FirstCmd:
			CALL	DisableInterrupts
			CALL	Delay1000us
; init parameters
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_0

			CALL	Delay1000ms
				MOVLW	0x44			; StartConvertion
			CALL	SendCmdToDS1820_0
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_0:
;			CALL	Delay1000ms

			CALL	ReadDataFromDS1820_0
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	ReadDS1820_0_NR
; Device is READY

; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
		BCF	DSPORT0_RAM,DSBIT0
		MOVF	DSPORT0_RAM,w
		MOVWF	DSPORT0_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
		BSF	DSPORT0_RAM,DSBIT0
		MOVF	DSPORT0_RAM,w
		MOVWF	DSPORT0_OUT
; Wait
#if 0
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT0_IN,DSBIT0
			GOTO	ReadDS1820_0_NA
#endif
			CALL	Delay720us
#if 0
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT0_IN,DSBIT0
			GOTO	ReadDS1820_0_NA
; DS1820 PRESENSE verified OK
#endif
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_0

				MOVLW	0xBE			; Read SCRATCHPAD
			CALL	SendCmdToDS1820_0

			CALL	ReadDataFromDS1820_0
			MOVWF	DSMAG

			CALL	ReadDataFromDS1820_0
			MOVWF	DSSIGN

; Set HIGH-Z
			BSF	STATUS,RP0
			BSF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0

			GOTO	ReadDS1820_0_OK
; Sensor not present
ReadDS1820_0_NA:
			BCF	STATUS,Z
			RETLW	0xFF
ReadDS1820_0_NR:
			MOVF	DS1820_ReadData,w
			CALL	T_DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BCF	STATUS,Z
			RETLW	0xFE
ReadDS1820_0_OK:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_0:
			MOVLW	0x00
			MOVWF	DS1820_ReadData
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
ReadDataFromDS1820_0a:
; Set LOW level
		BCF	DSPORT0_RAM,DSBIT0
		MOVF	DSPORT0_RAM,w
		MOVWF	DSPORT0_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
; delay 1us min
			GOTO	$+1
			GOTO	$+1
; set HighZ
			BSF	STATUS,RP0
			BSF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0

				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
; Read Data bit
				BCF	STATUS,C
				BTFSC	DSPORT0_IN,DSBIT0
				BSF	STATUS,C

				RRF	DS1820_ReadData,f
; wait between bits
			CALL	Delay1000us

; check if all bits processed
				DECFSZ	DS1820_BitCounter,f
				GOTO	ReadDataFromDS1820_0a
; Place result to WREG
			MOVF	DS1820_ReadData,w
			RETURN
;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_0:
			MOVWF	DS1820_Command
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
SendCmdToDS1820_0a:
; Set LOW level
		BCF	DSPORT0_RAM,DSBIT0
		MOVF	DSPORT0_RAM,w
		MOVWF	DSPORT0_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
; Delay 1us min (7us here)
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
; check if data=1 then set HIGH-Z
				BCF	STATUS,C
				RRF	DS1820_Command,f
				MOVF	DS1820_Command,w
				BTFSS	STATUS,C
				GOTO	SendCmdToDS1820_0b
			BSF	STATUS,RP0
				BSF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
SendCmdToDS1820_0b:
; Delay 60us min (111 cmd @ 7.3728MHz)
				CALL	Delay60us
; set data HIGH-Z anyway
			BSF	STATUS,RP0
				BSF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
; wait between bits
			CALL	Delay1000us
; check if all bits processed
				DECF	DS1820_BitCounter,f
				MOVF	DS1820_BitCounter,w
				BTFSS	STATUS,Z
				GOTO	SendCmdToDS1820_0a
;
			RETURN

;--------------------------------------------------------------------
MeasureTemperatureT1:
			CALL	ReadDS1820_1
			BTFSS	STATUS,Z
			GOTO	MeasureTemperatureT1_Error
; Results 
#if 0
			MOVLW	'T'
			CALL	T_SendChar
			MOVLW	'1'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	DSSIGN,w
			CALL	T_DisplayHexValue
			MOVF	DSMAG,W
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
#endif
#if 1
; check sign
			MOVF	DSSIGN,f
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRF	DSMAG,w

; Display temperature on terminal and place to [FSR]
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	ConvertTemperatureToText
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	T_DisplayMessageFSR

#endif
			GOTO	MeasureTemperatureT1_Ret
MeasureTemperatureT1_Error:
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			GOTO	MeasureTemperatureT1_Ret
MeasureTemperatureT1_Ret:
			RETURN

;--------------------------------------------------------------------
; Check Sensor presense
CheckDS1820_1:
; initialize ports (High-Z)
		BSF	DSPORT1_RAM,DSBIT1
		MOVF	DSPORT1_RAM,w
		MOVWF	DSPORT1_OUT
			BSF	STATUS,RP0
			BSF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
			CALL	Delay720us
; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
		BCF	DSPORT1_RAM,DSBIT1
		MOVF	DSPORT1_RAM,w
		MOVWF	DSPORT1_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
		BSF	DSPORT1_RAM,DSBIT1
		MOVF	DSPORT1_RAM,w
		MOVWF	DSPORT1_OUT
; Wait
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT1_IN,DSBIT1
			GOTO	ReadDS1820_1_NA

			CALL	Delay720us
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT1_IN,DSBIT1
			GOTO	ReadDS1820_1_NA
; DS1820 PRESENSE verified OK
; 
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
ReadDS1820_1_FirstCmd:
			CALL	DisableInterrupts
			CALL	Delay1000us
; init parameters
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_1

			CALL	Delay1000ms
				MOVLW	0x44			; StartConvertion
			CALL	SendCmdToDS1820_1
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_1:
;			CALL	Delay1000ms

			CALL	ReadDataFromDS1820_1
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	ReadDS1820_1_NR
; Device is READY

; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
		BCF	DSPORT1_RAM,DSBIT1
		MOVF	DSPORT1_RAM,w
		MOVWF	DSPORT1_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
		BSF	DSPORT1_RAM,DSBIT1
		MOVF	DSPORT1_RAM,w
		MOVWF	DSPORT1_OUT
; Wait
#if 0
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT1_IN,DSBIT1
			GOTO	ReadDS1820_1_NA
#endif
			CALL	Delay720us
#if 0
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT1_IN,DSBIT1
			GOTO	ReadDS1820_1_NA
; DS1820 PRESENSE verified OK
#endif
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_1

				MOVLW	0xBE			; Read SCRATCHPAD
			CALL	SendCmdToDS1820_1

			CALL	ReadDataFromDS1820_1
			MOVWF	DSMAG

			CALL	ReadDataFromDS1820_1
			MOVWF	DSSIGN

; Set HIGH-Z
			BSF	STATUS,RP0
			BSF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0

			GOTO	ReadDS1820_1_OK
; Sensor not present
ReadDS1820_1_NA:
			BCF	STATUS,Z
			RETLW	0xFF
ReadDS1820_1_NR:
			MOVF	DS1820_ReadData,w
			CALL	T_DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BCF	STATUS,Z
			RETLW	0xFE
ReadDS1820_1_OK:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_1:
			MOVLW	0x00
			MOVWF	DS1820_ReadData
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
ReadDataFromDS1820_1a:
; Set LOW level
		BCF	DSPORT1_RAM,DSBIT1
		MOVF	DSPORT1_RAM,w
		MOVWF	DSPORT1_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
; delay 1us min
			GOTO	$+1
			GOTO	$+1
; set HighZ
			BSF	STATUS,RP0
			BSF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0

				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
; Read Data bit
				BCF	STATUS,C
				BTFSC	DSPORT1_IN,DSBIT1
				BSF	STATUS,C

				RRF	DS1820_ReadData,f
; wait between bits
			CALL	Delay1000us

; check if all bits processed
				DECFSZ	DS1820_BitCounter,f
				GOTO	ReadDataFromDS1820_1a
; Place result to WREG
			MOVF	DS1820_ReadData,w
			RETURN
;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_1:
			MOVWF	DS1820_Command
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
SendCmdToDS1820_1a:
; Set LOW level
		BCF	DSPORT1_RAM,DSBIT1
		MOVF	DSPORT1_RAM,w
		MOVWF	DSPORT1_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
; Delay 1us min (7us here)
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
; check if data=1 then set HIGH-Z
				BCF	STATUS,C
				RRF	DS1820_Command,f
				MOVF	DS1820_Command,w
				BTFSS	STATUS,C
				GOTO	SendCmdToDS1820_1b
			BSF	STATUS,RP0
				BSF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
SendCmdToDS1820_1b:
; Delay 60us min (111 cmd @ 7.3728MHz)
				CALL	Delay60us
; set data HIGH-Z anyway
			BSF	STATUS,RP0
				BSF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
; wait between bits
			CALL	Delay1000us
; check if all bits processed
				DECF	DS1820_BitCounter,f
				MOVF	DS1820_BitCounter,w
				BTFSS	STATUS,Z
				GOTO	SendCmdToDS1820_1a
;
			RETURN

;--------------------------------------------------------------------
Delay60us:
#if CLOCK==D'7372800'
; 111cmd
			MOVLW	D'10'
			MOVWF	DelayValueL
Delay60us01:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay60us01	; *10
			NOP

			GOTO	$+1
			GOTO	$+1
			NOP
#else
	Error "Unsupported CLOCK Value"
#endif
			RETURN

;--------------------------------------------------------------------
Delay150us:
#if CLOCK==D'7372800'
; about 276 cmd
			MOVLW	D'1'
			MOVWF	DelayValueH
Delay150us01:
			MOVLW	D'26'
			MOVWF	DelayValueL
Delay150us02:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay150us02	; *10
			NOP
			DECFSZ	DelayValueH,f
			GOTO	Delay150us01	; *10
			NOP
; 5x cmd
			GOTO	$+1
			GOTO	$+1
			NOP
#else
	Error "Unsupported CLOCK Value"
#endif
			RETURN
;--------------------------------------------------------------------
Delay720us:
#if CLOCK==D'7372800'
; about 1327 cmd
			MOVLW	D'2'
			MOVWF	DelayValueH
Delay720us01:
			MOVLW	D'65'
			MOVWF	DelayValueL
Delay720us02:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay720us02	; *10
			NOP

			DECFSZ	DelayValueH,f
			GOTO	Delay720us01	; *10
			NOP
; 11x cmd
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
#else
	Error "Unsupported CLOCK Value"
#endif
			RETURN
;--------------------------------------------------------------------
Delay1000us:
#if CLOCK==D'7372800'
; about 1843 cmd
			MOVLW	D'2'
			MOVWF	DelayValueH
Delay1000us01:
			MOVLW	D'91'
			MOVWF	DelayValueL
Delay1000us02:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay1000us02	; *10
			NOP
			DECFSZ	DelayValueH,f
			GOTO	Delay1000us01	; *10
			NOP
; 7x cmd
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
#else
	Error "Unsupported CLOCK Value"
#endif
			RETURN
;--------------------------------------------------------------------
Delay1000ms:
#if CLOCK==D'7372800'
; about 1843200 cmd
			MOVLW	D'245'
			MOVWF	DelayValueH
Delay1000ms01:
			MOVLW	D'245'
			MOVWF	DelayValueL
Delay1000ms02:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay1000ms02	; *10
			NOP
			DECFSZ	DelayValueH,f
			GOTO	Delay1000ms01	; *10
; $$$ 41219 cmd here to do
#else
	Error "Unsupported CLOCK Value"
#endif
			RETURN
;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
T_DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			CALL	DisplayHex01T
; Process lower 4 Bits
			MOVF	HexValue,w
			CALL	DisplayHex01T
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01T:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	NumberLT
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	NumberL1T
NumberLT:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1T:
			GOTO	T_SendChar

;--------------------------------------------------------------------
; change register of English letters to uppercase
; in: W
; out:W
ToUpper:
			MOVWF	temp
			MOVLW	'a'
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	ToUpperErr
			MOVLW	'z'+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	ToUpperErr
			MOVLW	'a'-'A'
			SUBWF	temp,w
			RETURN
; no change otherwise
ToUpperErr:
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
DisableInterrupts:
			BCF	INTCON,GIE
			BTFSC	INTCON,GIE
			GOTO	DisableInterrupts
			RETURN

;--------------------------------------------------------------------
; also adds result text to display on terminal (if needed)
; in: DSSIGN, DSMAG
; in: FSR-string address
; out: [FSR] - zero-terminated string
;  or 'NA' if error
ConvertTemperatureToText:
; verify tempareture data range
			MOVLW	0xFF
			SUBWF	DSSIGN,w
			BTFSS	STATUS,Z
			GOTO	ConvertTemperatureToTextVP
; '-' sign
; verify [0x92..0xFF]
			MOVLW	0x92
			SUBWF	DSMAG,w
			BTFSS	STATUS,C
			GOTO	ConvertTemperatureToTextError
; valid '-' range
			MOVLW	'-'
			MOVWF	INDF
			INCF	FSR,f
; get result from table
			MOVLW	HIGH	DS1820_TableMinus
			MOVWF	DataSetAddrH
			MOVLW	LOW	DS1820_TableMinus
			MOVWF	DataSetAddrL

			GOTO	ConvertTemperatureNxt
ConvertTemperatureToTextVP:
; verify valid '+' range [0x00..0xFA]
			MOVLW	0xFA+1
			SUBWF	DSMAG,w
			BTFSC	STATUS,C
			GOTO	ConvertTemperatureToTextError
; valid '+' range
			MOVLW	'+'
			MOVWF	INDF
			INCF	FSR,f
; get result from table
			MOVLW	HIGH	DS1820_TablePlus
			MOVWF	DataSetAddrH
			MOVLW	LOW	DS1820_TablePlus
			MOVWF	DataSetAddrL
ConvertTemperatureNxt:
; *2 (element size)
			MOVF	DSMAG,w
			ADDWF	DataSetAddrL,f
			BTFSC	STATUS,C
			INCF	DataSetAddrH,f

			MOVF	DSMAG,w
			ADDWF	DataSetAddrL,f
			BTFSC	STATUS,C
			INCF	DataSetAddrH,f

			MOVLW	0x00	; offset
			CALL	GetDataByte
			MOVWF	EnvTemperatureI
			
			MOVLW	0x01	; offset
			CALL	GetDataByte
			MOVWF	EnvTemperatureD

; we have valid result

; show temperature (exlude leading zeroes)
			SWAPF	EnvTemperatureI,w
			ANDLW	0x0F
			BTFSC	STATUS,Z
			GOTO	ConvertTemperatureToTextVP1
			CALL	ConvertHexToChar
			MOVWF	INDF
			INCF	FSR,f
ConvertTemperatureToTextVP1:
			MOVF	EnvTemperatureI,w
			ANDLW	0x0F
			BTFSC	STATUS,Z
			GOTO	ConvertTemperatureToTextVP2
			CALL	ConvertHexToChar
			MOVWF	INDF
			INCF	FSR,f
ConvertTemperatureToTextVP2:
			SWAPF	EnvTemperatureD,w
			ANDLW	0x0F
			CALL	ConvertHexToChar
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	'.'
			MOVWF	INDF
			INCF	FSR,f
			MOVF	EnvTemperatureD,w
			ANDLW	0x0F
			CALL	ConvertHexToChar
			MOVWF	INDF
			INCF	FSR,f
			GOTO	ConvertTemperatureToTextTZ
ConvertTemperatureToTextError:
			MOVLW	'N'
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	'A'
			MOVWF	INDF
			INCF	FSR,f
ConvertTemperatureToTextTZ:
			MOVLW	0x00
			MOVWF	INDF
			INCF	FSR,f
			GOTO	ConvertTemperatureToTextRet
ConvertTemperatureToTextRet:
ConvertTemperatureToTextSk:
			RETURN

;--------------------------------------------------------------------
#include	"1820tp.asm"
;--------------------------------------------------------------------
#include	"1820tm.asm"

;--------------------------------------------------------------------
; in: w=0x00..0x0F (valid range)
; out:	w='0'..'9','A'..'F'
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertHexToChar:
			MOVWF	temp
			SUBLW	0x0F
			BTFSS	STATUS,C
			GOTO	ConvertHexToCharErr

			MOVF	temp,w
			SUBLW	0x09
			BTFSS	STATUS,C
			GOTO	ConvertHexToChar1
			MOVLW	'0'
ConvertHexToChar0:
			ADDWF	temp,w
ConvertHexToCharRet:
			BCF	STATUS,Z
			RETURN
ConvertHexToChar1:
			MOVLW	'A'-0x0A
			GOTO	ConvertHexToChar0			
ConvertHexToCharErr:
			MOVF	temp,w
			BSF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
; displays massage on the terminal
; in: [FSR] - zero-terminated message
T_DisplayMessageFSR:

T_DisplayMessageFSR_01:
				MOVF	INDF,w
				BTFSC	STATUS,Z
				GOTO	T_DisplayMessageFSR_Ret
				CALL	T_SendChar
				INCF	FSR,f
				GOTO	T_DisplayMessageFSR_01
T_DisplayMessageFSR_Ret:
				RETURN
;--------------------------------------------------------------------
; get current character from table in program memory
; in: DataSetAddrH, DataSetAddrL
; in: W=offset
GetDataByte:
			MOVWF	Offset
			MOVF	DataSetAddrL,w
			ADDWF	Offset,f	
			MOVF	DataSetAddrH,w
			BTFSC	STATUS,C
			ADDLW	1
;			CALL	GetDataByte01
;			RETURN
GetDataByte01:
			MOVWF	PCLATH
			MOVF	Offset,w
			MOVWF	PCL
;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F628A
; turn off comparators
			CLRF	PORTA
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

			CLRF	PORTA		;
			CLRF	RAMportA

			MOVLW	(1<<_TERM_TX)|(1<<_TERM_RX)
			MOVWF	RAMportB
			MOVWF	PORTB		;
			RETURN

;--------------------------------------------------------------------
			END
