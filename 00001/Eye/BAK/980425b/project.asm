;Date: 25-Apr-1998 Rev. A
;------------------- Project 'EYE' --------------------
;F=floating
	TITLE	"Project 'EYE'"
	LIST P=16F84

	INCLUDE	"PicReg.equ"
	INCLUDE	"Ram.asm"
	INCLUDE	"Pins.asm"
	INCLUDE "Const.asm"

	ORG	0
	GOTO	Start

Start:
	CALL	PowerOnInit
	CALL	SelfTest
	MOVLW	_Init
	CALL	SetState
Begin:
 	CALL	Branch
	GOTO	Begin

;################# Branch - go to specified state ##############
Branch:
		MOVLW	.8+1	;number of states
		SUBWF	State,w			;W:=State-nn
		BTFSC	STATUS,C
		GOTO	BranchError		;C=0 if (-)
		MOVF	State,w
		MOVWF	Offset

		MOVLW	LOW Branch_Table1		;
		ADDWF	Offset,1		; Offset is [00..10h]
		MOVLW	HIGH Branch_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
BranchError:
		GOTO	CriticalError
Branch_Table1:

_Init			EQU	0
			GOTO	Init			;0
_DischargeCapacitor	EQU	1
			GOTO	DischargeCapacitor	;1
_SetChargeVoltage	EQU	2
			GOTO	SetChargeVoltage	;2
_WaitForCharge		EQU	3
			GOTO	WaitForCharge		;3
_SetDischargeVoltage	EQU	4
			GOTO	SetDischargeVoltage	;4
_WaitForDischarge	EQU	5
			GOTO	WaitForDischarge	;5
_CalculateResults	EQU	6
			GOTO	CalculateResults	;6
_DisplayResults		EQU	7
			GOTO	DisplayResults		;7
_DisplayResults1	EQU	8
			GOTO	DisplayResults1		;8

;Set the state specified in W register
SetState:
		MOVWF	State
		RETURN

;----------------- Initialization on power-on -------------------
PowerOnInit:
;Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

;Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	Port_B		;turn off LEDs
		RETURN

;------------------ Hardware self-test ----------------------
SelfTest:
		CALL	SetTestTimeout
;discharge test
		CALL	ClearElapsedTime
		CALL	ClearTimeToDischarge
		BCF	Port1,_SetVoltage
SelfTest1:	BTFSS	Port1,_GetVoltage
		GOTO	SelfTest2	;Ok, continue
		CALL	IncDischargeCounter
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	SelfTest1
;DischargeCounter overflow - error
		MOVLW	B'00111111'	;'0'
		GOTO	CriticalError
SelfTest2:
;charge test
		CALL	ClearElapsedTime
		CALL	ClearTimeToCharge
		BSF	Port1,_SetVoltage
SelfTest3:	BTFSC	Port1,_GetVoltage
		GOTO	SelfTest4	;Ok, continue
		CALL	IncChargeCounter
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	SelfTest3
;ChargeCounter overflow - error
		MOVLW	B'00000110'	;'1'
		GOTO	CriticalError
SelfTest4:
;--------- Get delay value based on clock frequency ------------

		RETURN
ClearTimeToCharge:
		CLRF	TimeToChargeL
		CLRF	TimeToChargeH
		RETURN
IncChargeCounter:
		INCFSZ	TimeToChargeL,f
		GOTO	IncChargeCounter0
		INCFSZ	TimeToChargeH,f
		GOTO	IncChargeCounter0
		RETURN		
IncChargeCounter0:
		RETURN
ClearTimeToDischarge:
		CLRF	TimeToDischargeL
		CLRF	TimeToDischargeH
		RETURN
IncDischargeCounter:
		INCFSZ	TimeToDischargeL,f
		GOTO	IncDischargeCounter0
		INCFSZ	TimeToDischargeH,f
		GOTO	IncDischargeCounter0
		RETURN		
IncDischargeCounter0:
		RETURN

CriticalError:
		GOTO	DisplayError
DisplayError:
		MOVWF	ErrorCode
		BSF	Port1,_SelectHighSeg	; Deselect higher digit
DisplayError1:
		MOVLW	B'01111001'		;'E'
		BSF	Port1,_SelectLowSeg	; Deselect lower digit
		CALL	LED_OutDigit1
		BCF	Port1,_SelectHighSeg	; Select higher digit

		MOVF	ErrorCode,w
		BSF	Port1,_SelectHighSeg	; Deselect higher digit
		CALL	LED_OutDigit1
		BCF	Port1,_SelectLowSeg	; Select lower digit
		GOTO	DisplayError1

;------------------ Init -------------------------
;Clear/set variables
Init:
		CALL	ClearElapsedTime
;		CALL	SetLEDTimeout
		CALL	LED_Init
		MOVLW	_DischargeCapacitor
		CALL	SetState
		CALL	ClearChargeCounter
		CALL	ClearDischargeCounter
		RETURN

;---------------- Discharge ---------------------
DischargeCapacitor:
		BCF	Port1,_SetVoltage	;set low voltage
		BTFSC	Port1,_GetVoltage
		GOTO	DischRet
;if discharge completed
		MOVLW	_SetChargeVoltage
		GOTO	SetState
DischRet:
		RETURN

SetChargeVoltage:
		BSF	Port1,_SetVoltage
		MOVLW	_WaitForCharge
		GOTO	SetState
		CALL	ClearChargeCounter
		RETURN

WaitForCharge:
		BTFSS	Port1,_GetVoltage
		GOTO	NotChargedYet
;Charged
		MOVLW	_SetDischargeVoltage
		GOTO	SetState
		CALL	ClearDischargeCounter
		RETURN		
NotChargedYet:
		INCFSZ	ChargeCounterL,f
		GOTO	WaitForCharge
		INCF	ChargeCounterH,f
		GOTO	WaitForCharge
;		RETURN
ClearChargeCounter:
		CLRF	ChargeCounterH
		CLRF	ChargeCounterL
		RETURN

SetDischargeVoltage:
		BCF	Port1,_SetVoltage
		MOVLW	_WaitForDischarge
		GOTO	SetState
		CALL	ClearDischargeCounter
		RETURN

WaitForDischarge:
		BTFSC	Port1,_GetVoltage
		GOTO	NotDischargedYet
;Discharged
		CALL	SetLEDTimeoutCH
		MOVLW	_CalculateResults
		GOTO	SetState
		RETURN		
NotDischargedYet:
		INCF	DischargeCounterL,f
		GOTO	WaitForDischarge
;		RETURN
ClearDischargeCounter:
		CLRF	DischargeCounterL
		RETURN

CalculateResults:
		MOVLW	_DisplayResults
		GOTO	SetState
		RETURN

DisplayResults:
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSC	STATUS,Z
		GOTO	FinishDisp

		MOVF	ChargeCounterH,w
		MOVWF	LED_Byte
		CALL	LED_DisplayByte
		RETURN
FinishDisp:
		CALL	ClearElapsedTime
		MOVLW	_DisplayResults1
		GOTO	SetState
		RETURN

DisplayResults1:
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSC	STATUS,Z
		GOTO	FinishDisp1

		MOVF	ChargeCounterL,w

		MOVWF	LED_Byte
		CALL	LED_DisplayByte
		RETURN
FinishDisp1:
		CLRF	Port_B
		MOVLW	_Init
		GOTO	SetState
		RETURN
;--------------------------------------------------------------------
LED_DisplayByte:
					;MOVF	LED_DigitsCounter,w
		SWAPF	LED_Flag,w	;SUBLW	0
		ANDLW	03h		;
		BTFSS	STATUS,Z
		GOTO	LED_DisplayByte1
;Light first (higher) digit
		ADDLW	0		;clear carry
		MOVF	LED_Byte,w
		MOVWF	LED_Digit
		RRF	LED_Digit,f
		RRF	LED_Digit,f
		RRF	LED_Digit,f
		RRF	LED_Digit,f
		MOVLW	0Fh
		ANDWF	LED_Digit,f

		BSF	Port1,_SelectHighSeg	; Deselect higher digit
		BSF	Port1,_SelectLowSeg	; Deselect lower digit
		CALL	LED_DisplayDigit
		BCF	Port1,_SelectHighSeg	; Select higher digit
		BSF	Port1,_SelectLowSeg	;
		GOTO	LED_DisplayByteRet
LED_DisplayByte1:
					;MOVF	LED_DigitsCounter,w
		SWAPF	LED_Flag,w	;SUBLW	0
		ANDLW	03h		;
		SUBLW	1
		BTFSS	STATUS,Z
		GOTO	LED_DisplayByteRet
;Display lower digit
		MOVF	LED_Byte,w
		ANDLW	0Fh
		MOVWF	LED_Digit
		BSF	Port1,_SelectHighSeg	; Deselect higher digit
		BSF	Port1,_SelectLowSeg	; Deselect lower digit
		CALL	LED_DisplayDigit
		BSF	Port1,_SelectHighSeg	; Select lower digit
		BCF	Port1,_SelectLowSeg	;
;
LED_DisplayByteRet:
 ;inc LED digits counter
		SWAPF	LED_Flag,w
		ANDLW	03h
		ADDLW	1
		ANDLW	03h
		MOVWF	temp
		SWAPF	LED_Flag,w
		ANDLW	B'11111100'
		IORWF	temp,w
		MOVWF	LED_Flag
		SWAPF	LED_Flag,f
	
;LED digits counter
		SWAPF	LED_Flag,w	;SUBLW	0
		ANDLW	03h		;

		SUBLW	1	;Max. number of digits
		BTFSC	STATUS,C
		GOTO	LED_Dsp_Ret
		MOVLW	B'11001111'	; clear LED digits counter
		ANDWF	LED_Flag,f
LED_Dsp_Ret:
		RETURN

LED_Init:
		MOVLW	B'11001111'
		ANDWF	LED_Flag,f		;clear LED digits counter
		BSF	Port1,_SelectHighSeg	; Deselect higher digit
		BSF	Port1,_SelectLowSeg	; Deselect lower digit
		CLRW
		CALL	LED_OutDigit1
		RETURN

LED_DisplayDigit:
 MOVF LED_Digit,w
 MOVWF temp
 CALL ReadKey
 IORLW	0
 BTFSC	STATUS,Z
 GOTO Show
 MOVF temp,w
Show1:
	MOVWF LED_Digit	
		GOTO	LD
Show:
 MOVLW _MinusSign
 GOTO	Show1		
LD:
		MOVF	LED_Digit,w		; check for range
		SUBLW	LED_Table1_end-LED_Table1-1
		BTFSS	STATUS,C
		GOTO	LEDerror		;C=0 if (-)
		MOVF	LED_Digit,w
LEDok1:
		MOVWF	Offset
		CALL	LED1
		MOVWF	LED_Digit
		CALL	LED_OutDigit
		RETURN	

LEDerror:	MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
		GOTO	LEDok1

LED1:
		MOVLW	LOW LED_Table1		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH LED_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
LED_Table1:
		RETLW	B'00111111'		;0	00
		RETLW	B'00000110'		;1	01
		RETLW	B'01011011'		;2	02
		RETLW	B'01001111'		;3	03
		RETLW	B'01100110'		;4	04
		RETLW	B'01101101'		;5	05
		RETLW	B'01111101'		;6	06
		RETLW	B'00100111'		;7	07
		RETLW	B'01111111'		;8	08
		RETLW	B'01101111'		;9	09
		RETLW	B'01110111'		;A	0A
		RETLW	B'01111100'		;b	0B
		RETLW	B'00111001'		;c	0C
		RETLW	B'01011110'		;d	0D
		RETLW	B'01111001'		;e	0E
		RETLW	B'01110001'		;f	0F
		RETLW	B'00000000'		;' '	10
		RETLW	B'01000000'		;'-'	11
		RETLW	B'00111110'		;'U'	12 Out of Range
LED_Table1_end:
_SpaceSign	EQU	10h			;' '
_MinusSign	EQU	11h			;' '
;#####################################################	

;Standard Procedure
LED_OutDigit:
		MOVF	LED_Digit,w
LED_OutDigit1:
		MOVWF	_LED_Data
		RETURN

;Light one single segment at a time
;LED_OutDigit:
;		MOVLW	1
;		MOVWF	BitMask
;LED_Cycle:	
;		MOVF	LED_Digit,w
;		ANDWF	BitMask,w		
;		MOVWF	_LED_Data	;Light LED single segment
;		NOP
;		NOP
;		NOP
;		NOP
;		RLF	BitMask,f
;		BTFSS	STATUS,C
;		GOTO	LED_Cycle
;		CLRF	_LED_Data
;		RETURN		

;################# Set timeout ####################
SetLEDTimeout:
		MOVLW	_LEDTimeoutG
		MOVWF	TimeoutG
		MOVLW	_LEDTimeoutH
		MOVWF	TimeoutH
		MOVLW	_LEDTimeoutL
		MOVWF	TimeoutL
		RETURN

;timeout for charge result
SetLEDTimeoutCH:
		MOVLW	_LEDTimeoutG_CH
		MOVWF	TimeoutG
		MOVLW	_LEDTimeoutH_CH
		MOVWF	TimeoutH
		MOVLW	_LEDTimeoutL_CH
		MOVWF	TimeoutL
		RETURN

;timeout for self test charge/discharge operations
SetTestTimeout:
		MOVLW	_TestTimeoutG
		MOVWF	TimeoutG
		MOVLW	_TestTimeoutH
		MOVWF	TimeoutH
		MOVLW	_TestTimeoutL
		MOVWF	TimeoutL
		RETURN

;------------------ Clear Elapsed Time --------------------------
ClearElapsedTime:
		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG
		RETURN

;------------------ Increment+ Elapsed Time ---------------------
IncElapsedTime:
		INCFSZ	ElapsedTimeL,f
		GOTO	IE0
		INCFSZ	ElapsedTimeH,f
		GOTO	IE0
		INCF	ElapsedTimeG,f
IE0:
		RETURN

;--------------------- Timeout Check --------------------------
TimeoutCheck:
;Compare ElapsedTime And specified Time
;Compare highest bytes
		MOVF	TimeoutG,W		;
		SUBWF	ElapsedTimeG,w		;W:=ElapsedTimeG-nn
		BTFSS	STATUS,C
		GOTO	TE_Exit			;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
		BTFSS	STATUS,Z
		GOTO	Timeout			;ElapsedTimeH>SpecifiedTimeH
;Compare higher bytes
		MOVF	TimeoutH,W		;
		SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
		BTFSS	STATUS,C
		GOTO	TE_Exit			;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
		BTFSS	STATUS,Z
		GOTO	Timeout			;ElapsedTimeH>SpecifiedTimeH
CompareL:
;Compare lower bytes
		MOVF	TimeoutL,W		;
		SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
		BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
		GOTO	TE_Exit
;If ElapsedTime>Timeout Value then we're here
Timeout:
		RETLW	0			; Timeout has been reached
TE_Exit:
		RETLW	1			; Timeout hasn't been reached
		RETURN



;------- Software Math Routines --------------
; Double Precision Multiplication (Looped) for unsigned
; Multiplication: ACCb (16 bits) * ACCa (16 bits) -> ACCb, ACCc (32 bits)
; (a) Load the 1st operand in location ACCaLO & ACCaHI (16 bits)
; (b) Load the 2nd operand in location ACCbLO & ACCbHI (16 bits)
; (c) CALL D_Mpy
; (d) The 32 bit result is in location  (ACCbHI, ACCbLO, ACCcHI, ACCcLO)

D_Mpy:
		CALL	setup
mloop:		RRF	ACCdHI,f
		RRF	ACCdLO,f
		BTFSC	STATUS,C
		CALL	D_Add
		RRF	ACCbHI,f
		RRF	ACCbLO,f
		RRF	ACCcHI,f
		RRF	ACCcLO,f
		DECFSZ	temp,f
		GOTO	mloop

setup:
		MOVLW	.16		;for 16 shifts
		MOVWF	temp
		MOVF	ACCbHI,W
		MOVWF	ACCdHI
		MOVF	ACCbLO,W
		MOVWF	ACCdLO
		CLRF	ACCbHI
		CLRF	ACCbLO
		RETLW	0

D_Add:
		MOVF	ACCaLO,W
		ADDWF	ACCbLO,f
		BTFSC	STATUS,C
		INCF	ACCbHI,f
		MOVF	ACCaHI,W
		ADDWF	ACCbHI,f
		RETLW	0

;-------------- Double Precision Division -----------------
; 16/16->16
; ACCb/ACCa->ACCb with remainder in ACCc
; Note: Check for ZERO Denominator or Numerator is not performed

D_div:
		CLRF	temp
		BSF	temp,4		; set count =16
		CLRF	ACCcHI
		CLRF	ACCcLO
		CLRF	ACCdHI
		CLRF	ACCdLO
DivLoop:
		ADDLW	0	; clear carry
		RLF	ACCbLO,f
		RLF	ACCbHI,f
		RLF	ACCcLO,f
		RLF	ACCcHI,f
		MOVF	ACCaHI,w
		SUBWF	ACCcHI,w	; check if a>c
		BTFSS	STATUS,Z
		GOTO	notz
		MOVF	ACCaLO,w
		SUBWF	ACCcLO,w	; if msb equal then check lsb
notz:
		BTFSS	STATUS,C	; carry set if c>a
		GOTO	nosub		; if c<a
subca:
		MOVF	ACCaLO,w	; c-a into c
		SUBWF	ACCcLO,f
		MOVF	ACCaHI,w
		SUBWF	ACCcHI,f
		MOVLW	0ffh		; set carry
		ADDLW	1		;
nosub:
		RLF	ACCdLO,f
		RLF	ACCdHI,f
		DECFSZ	temp,f
		goto	DivLoop

		RETURN

;---------------- Keyboard routine ---------------------
ReadKey:
		BTFSS	_KeyPort,_GetKey
		RETLW	0	; Key pressed
		RETLW	1	; Key is not pressed

		END

