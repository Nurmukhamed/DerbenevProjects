; Date: 30-June-1998 Rev. A
;------------------- Project 'EYE' --------------------
; F=floating
; RC=On, WDT=OFF

		TITLE	"Project 'EYE'"
		LIST P=16F84

		INCLUDE	"PicReg.equ"
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
		GOTO	IntHandle	; 0004

;----------------- Initialization on power-on -------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	Port_B		;turn off LEDs
		CLRF	PrescalerValue
		RETURN

Start:
		CALL	PowerOnInit
;	CALL	DisableInterrupts
;	MOVLW	0
;	MOVWF	EEADR
;	MOVLW	3dh
;	MOVWF	EEDATA
;	CALL	EEPROMwrite
;	MOVLW	1
;	MOVWF	EEADR
;	MOVLW	0CBh
;	MOVWF	EEDATA
;	CALL	EEPROMwrite

		CALL	InitResultsOnReset
		CALL	SelfTest
		CALL	GetInitialValue

		MOVLW	_Init
		CALL	SetState
;		CALL	InitRange		; initialize range values
;		CALL	CalculateRange
Begin:
	 	CALL	Branch
		GOTO	Begin

;-------------- Interrupts Handle -------------------
IntHandle:
; Disable Interrupts
		BCF	INTCON,GIE	; Disable all interrupts

; Keep WREG and STATUS register
		MOVWF	KeepW
		MOVF	STATUS,w
		MOVWF	KeepSTATUS

		BTFSC	INTCON,RTI_Flag	;	1 if timer overflow
		CALL	HandleIntTimerOverflow

; Check if finished
		BTFSC	INTCON,INT_Flag	;	1 if interrupt on RB0
		CALL	HandleIntFinished

; Check if key pressed
		BTFSC	INTCON,RBI_Flag	;	1 if interrupt on RB7
		CALL	HandleIntKey
IntRet:
		MOVF	KeepSTATUS,w
		MOVWF	STATUS
		SWAPF	KeepW,f		; restore WREG
		SWAPF	KeepW,w
		RETFIE
HandleIntFinished:
; Prepare Results
		MOVF	TMR0,w		; keep timer value in WREG
		CLRF	TMR0
; Set Finish Flag
		BSF	MeasureFlag,_Finished		
		MOVWF	ChargeCounterL	; Get timer value
; Discharge capacitor right here right now
		BCF	RAMportA,_SetVoltage	; set low voltage (discharge)
		CALL	UpdatePortA
LH2L:
		CLRF	TMR0
		BTFSC	Port6,_GetVoltage
		GOTO	LH2L			; if not discharged yet (this should be much faster than charge process)

; Check for Measure Stop Flag
		BTFSS	MeasureFlag,_HaltRequest
		GOTO	HIntF1
; Set Confirmation flag
		BSF	MeasureFlag,_HaltConfirm
		GOTO	WRM1	; exit

HIntF1:
;------------ Adjust final results ------------------
; if Measure<ChargeCounter Value then Measure++
; Compare higher bytes
		MOVF	ChargeCounterH,W		;
		SUBWF	MeasureH,w		;W:=MeasureH-nn
		BTFSS	STATUS,Z
		GOTO	MCmpr_notz
; Compare lower bytes if zero
		MOVF	ChargeCounterL,W		;
		SUBWF	MeasureL,w		;W:=ChargeCounterL-nn
		BTFSC	STATUS,Z
		GOTO	EndOfCompare	; nothing to do if values are equal
MCmpr_notz:
		BTFSS	STATUS,C		;C=0 of (-) Measure<ChargeCounter
		GOTO	ResultIsLess
;If Measure>ChargeCounter Value then we're here (Measure--)
		MOVLW	1
		SUBWF	MeasureL,w
		MOVWF	MeasureL
		BTFSS	STATUS,C	; C=0 if (-)
		DECF	MeasureH,f
		GOTO	EndOfCompare
ResultIsLess:
		INCF	MeasureL,f
		BTFSC	STATUS,Z
		INCF	MeasureH,f
EndOfCompare:

		BTFSS	MeasureFlag,_GetRawValues
		GOTO	WRM1
; Get Raw Measured Values
		MOVF	ChargeCounterL,w
		MOVWF	MeasureL
		MOVF	ChargeCounterH,w
		MOVWF	MeasureH

WRM1:
; Clear interrupt flag
		BCF	INTCON,INT_Flag	;	for RB0
; Clear variables and timer
		CLRF	ChargeCounterH
		CLRF	TMR0
		BSF	RAMportA,_SetVoltage	; set high voltage
		CALL	UpdatePortA
		RETURN
HandleIntTimerOverflow:
; LevelLow2High
		MOVF	ChargeCounterH,w
		ADDLW	1
		BTFSC	STATUS,C
		GOTO	IntResultOverflowError
		MOVWF	ChargeCounterH
; Clear timer interrupt flag
		BCF	INTCON,RTI_Flag
		BSF	RAMportA,_SetVoltage	; set high voltage
		CALL	UpdatePortA
		RETURN
IntResultOverflowError:
; Set Error Flag
		BSF	MeasureFlag,_CriticalError
		MOVLW	_MeasureError
		GOTO	CriticalError
HandleIntKey:
; Clear keyb interrupt flag
		BCF	INTCON,RBI_Flag
		RETURN
		
DisableInterrupts:
		CLRF	INTCON
		MOVF	INTCON,f		; check for zero
		BTFSS	STATUS,Z
		GOTO	DisableInterrupts
		RETURN

SetInterruptValues:
		BCF	INTCON,GIE	;Disable interrupts
		CLRWDT
		BSF	STATUS,RP0	; Bank 1
; OPTION reg:
; bit 7 - PORTB Pull-up Enable bit (1 - pull-ups are disabled)
; bit 6 - INTEDG - Interrrupt Edge Select Bit
;  1 = Interrupt on rising edge of RB0/INT
;  0 = Interrupt on falling edge of RB0/INT
; bit 5 T0CS: TMR0 Clock Source Select bit
;  1 = Transition on RA4/T0CKI pin
;  0 = Internal Instruction cycle clock (CLKOUT)
; bits 0,1,2 - Set prescaler 1:2 for TMR0

		MOVLW	B'11000000'
		IORWF	PrescalerValue,w
		MOVWF	OPTIONREG
		BCF	STATUS,RP0	; Bank 0
		BCF	INTCON,INT_Flag	; Clear int flag
		BCF	INTCON,RTI_Flag	; Clear timer interrupt flag
		RETURN

EnableInterrupts:
; Set GIE - Global interrupt Enable bit
; Set T0IE - TMR0 overflow Interrupt Enable bit
; Set INTE - RB0/INT Interrupt Enable bit
		MOVLW	B'10110000'
		MOVWF	INTCON
		RETURN

EnableKeyboardInterrupt:
; Set GIE - Global interrupt Enable bit
; Set T0IE - TMR0 overflow Interrupt Enable bit
; Set INTE - RB0/INT Interrupt Enable bit
		MOVLW	B'10001000'
		MOVWF	INTCON
		RETURN

;----------- Set device to enable interrupts to be done automatically -----------
PrepareForInterrupts:
		CALL	DisableInterrupts	; for the case
		BCF	MeasureFlag,_HaltRequest	;
		BCF	MeasureFlag,_HaltConfirm	;
		BCF	MeasureFlag,_EdgeSelect	; int. on rising edge
;Clear Finish Flag
		BCF	MeasureFlag,_Finished		
; Make first measure cycle (charge/discharge) manually
		BSF	RAMportA,_SetVoltage	; set high voltage (let it charge)
		CALL	UpdatePortA
PI1:
		BTFSS	Port6,_GetVoltage
		GOTO	PI1			; if not charged yet

		BCF	RAMportA,_SetVoltage	; set low voltage (discharge)
		CALL	UpdatePortA
PI2:
		BTFSC	Port6,_GetVoltage
		GOTO	PI2			; if not discharged yet (this should be much faster than charge process)

		CLRF	ChargeCounterH
		CLRF	ChargeCounterL
; Prepare to go
		BCF	INTCON,INT_Flag	; Clear int flag
		BCF	INTCON,RTI_Flag	; Clear timer interrupt flag
		CALL	EnableInterrupts
		BSF	RAMportA,_SetVoltage	; set high voltage
		CALL	UpdatePortA
		CLRF	TMR0
		RETURN
		
InitResultsOnReset:
		CALL	DisableInterrupts
		CLRF	ResultH
		CLRF	ResultL
		CLRF	MeasureH
		CLRF	MeasureL
		BCF	MeasureFlag,_GetRawValues
		RETURN
InitResults:
		CLRF	MeasureH
		CLRF	MeasureL
		RETURN

;------- Calibrate (get initial measured value) Result: MeasureH, MeasureL ----------
GetInitialValue:
		MOVLW	B'00000100'	; Set prescaler to 1:32
		MOVWF	PrescalerValue
		CALL	SetInterruptValues
		CLRF	MeasureCounter	; Clear measure  counter
CalibrateCycle:
		BSF	MeasureFlag,_GetRawValues
		CALL	PrepareForInterrupts
CalibWait:
		BTFSS	MeasureFlag,_Finished
		GOTO	CalibWait
		BCF	MeasureFlag,_Finished
; One measure is finished, remember results in ACCaLO, ACCaHI
MCycle:
		MOVF	MeasureL,w
		MOVWF	ACCaLO
		MOVF	MeasureH,w
		MOVWF	ACCaHI
; Doing second measure (with big prescaler, too)
CalibWait1:
		BTFSS	MeasureFlag,_Finished
		GOTO	CalibWait1
		BCF	MeasureFlag,_Finished
; Compare Results
; compare higher bytes
		MOVF	ACCaHI,w
		SUBWF	MeasureH,w
		BTFSS	STATUS,Z
		GOTO	ResultsNotEqual
; compare lower bytes
		MOVF	ACCaLO,w
		SUBWF	MeasureL,w
		BTFSS	STATUS,Z
		GOTO	ResultsNotEqual
; Results are equal - multiply them to .16 (1:32 divide by 2 - minimal prescaler value for timer)
		MOVF	MeasureH,w
;Check for range
		ANDLW	B'11110000'
		BTFSS	STATUS,Z
		GOTO	TooBigInitialResults	; Results are too big
		MOVF	MeasureL,w
		ANDLW	B'11110000'
		IORWF	MeasureH,f
		SWAPF	MeasureH,f

		MOVF	MeasureL,w
		ANDLW	B'00001111'
		MOVWF	MeasureL
		SWAPF	MeasureL,f
; now we've got initial results in MeasureH, MeasureL
		BCF	MeasureFlag,_GetRawValues
		MOVLW	B'00000000'	; Set prescaler to 1:2
		MOVWF	PrescalerValue
		CALL	SetInterruptValues
		CALL	PrepareForInterrupts
		GOTO	GoOn
ResultsNotEqual:
; current measure is finished, remember results in ACCaLO, ACCaHI
		MOVF	MeasureL,w
		MOVWF	ACCaLO
		MOVF	MeasureH,w
		MOVWF	ACCaHI
; check for timeout (if during specific time period 2 measures differ, then error)
		INCF	MeasureCounter,w
		SUBLW	.100		; Max value (number of tries)	
		BTFSS	STATUS,C	; 
		GOTO	ResultsDifferError	; Results are too differ to measure
		INCF	MeasureCounter,f
		GOTO	MCycle
TooBigInitialResults:
		MOVLW	_TooBigInitialResults
		GOTO	CriticalError
ResultsDifferError:
		MOVLW	_ResultsDifferError
		GOTO	CriticalError
GoOn:
		RETURN
;-- End of GetInitialValue --------------------------------------

;--------------------- Measure charge time ----------------------
Measure:
;		CALL	CR_GetChargeValue

		MOVLW	_CalculateResults
		CALL	SetState
		RETURN
MeasureError:
		MOVLW	_MeasureErrorOnRise
		GOTO	CriticalError

;-------------- Branch - go to specified state ---------------------
Branch:
		MOVLW	_MaxNumberOfStates+1	;number of states
		SUBWF	State,w			;W:=State-nn
		BTFSC	STATUS,C
		GOTO	BranchError		;C=0 if (-)
		MOVF	State,w
		MOVWF	Offset

		MOVLW	LOW Branch_Table1	;
		ADDWF	Offset,1		; Offset is [00..10h]
		MOVLW	HIGH Branch_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
BranchError:
		MOVLW	_StateError
		GOTO	CriticalError
Branch_Table1:

_Init			EQU	0
			GOTO	Init			;0
_Measure		EQU	1
			GOTO	Measure			;1
_CalculateResults	EQU	2
			GOTO	CalculateResults	;2
_DisplayResults		EQU	3
			GOTO	DisplayResults		;3
_DisplayResults1	EQU	4
			GOTO	DisplayResults1		;4
_DisplayResults2	EQU	5
			GOTO	DisplayResults2		;5
_DisplayResults3	EQU	6
			GOTO	DisplayResults3		;6
_DisplaySign		EQU	7
			GOTO	DisplaySign		;7
_ShowLastValue		EQU	8
			GOTO	ShowLastValue		;8
_Standby		EQU	9
			GOTO	Standby			;9
_MaxNumberOfStates	EQU	9
;Set the state specified in W register
SetState:
		MOVWF	State
		RETURN

;------------------ Hardware self-test ----------------------
SelfTest:
		CALL	SetTestTimeout
;discharge test
		CALL	ClearElapsedTime
		CALL	ClearTimeToDischarge
		BCF	RAMportA,_SetVoltage
		CALL	UpdatePortA
SelfTest1:	BTFSS	Port6,_GetVoltage
		GOTO	SelfTest2	;Ok, continue
		CALL	IncDischargeCounter
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	SelfTest1
;DischargeCounter overflow - error
		MOVLW	_DischargeCounterOverflow
		GOTO	CriticalError
SelfTest2:
;charge test
		CALL	ClearElapsedTime
		BSF	RAMportA,_SetVoltage
		CALL	UpdatePortA
SelfTest3:	BTFSC	Port6,_GetVoltage
		GOTO	SelfTest4	;Ok, continue
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	SelfTest3
;ChargeCounter overflow - error
		MOVLW	_ChargeCounterOverflow
		GOTO	CriticalError
SelfTest4:
;--------- Get delay value based on clock frequency ------------
;Discharge Capacitor
		BCF	RAMportA,_SetVoltage	;set low voltage
		CALL	UpdatePortA
SelfTest5:
		BTFSC	Port6,_GetVoltage
		GOTO	SelfTest5
;if discharge completed
;Set Charge Voltage
		CALL	ClearTimeToCharge
		BSF	RAMportA,_SetVoltage
		CALL	UpdatePortA
ST_WaitForCharge:
		BTFSS	Port6,_GetVoltage
		GOTO	ST_NotChargedYet
;Charged
		RETURN		
ST_NotChargedYet:
		INCFSZ	TimeToChargeL,f
		GOTO	ST_WaitForCharge
		INCFSZ	TimeToChargeH,f
		GOTO	ST_WaitForCharge
		GOTO	ChargeError
ChargeError:
		MOVLW	_ChargeCounterOverflow
		GOTO	CriticalError
ClearTimeToCharge:
		CLRF	TimeToChargeL
		CLRF	TimeToChargeH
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
		CALL	DisableInterrupts
		GOTO	DisplayError
DisplayError:
		MOVWF	ErrorCode
		BSF	RAMportA,_SelectHighSeg	; Deselect higher digit
		CALL	UpdatePortA
DisplayError1:
		MOVLW	0Eh			;'E' symbol
		MOVWF	Offset
		CALL	LED1
		MOVWF	LED_Digit
		BSF	RAMportA,_SelectLowSeg	; Deselect lower digit
		CALL	UpdatePortA
		CALL	LED_OutDigit
		BCF	RAMportA,_SelectHighSeg	; Select higher digit
		CALL	UpdatePortA

		MOVF	ErrorCode,w
		MOVWF	Offset
		CALL	LED1
		MOVWF	LED_Digit
		BSF	RAMportA,_SelectHighSeg	; Deselect higher digit
		CALL	UpdatePortA
		CALL	LED_OutDigit
		BCF	RAMportA,_SelectLowSeg	; Select lower digit
		CALL	UpdatePortA
 		GOTO	DisplayError1

;------------------- Calculate Range -----------------------
;CalculateRange:
;		MOVLW	.2			; how many cycles to do
;		MOVWF	Offset
;CR_Cycle:
;		CALL	CR_GetChargeValue	; Result: ChargeCounterH,L
;
;		MOVF	LowBorderH,w
;		SUBWF	ChargeCounterH,w	; check if LowBorder>ChargeCount
;		BTFSS	STATUS,Z
;		GOTO	CR1_notz
;		MOVF	LowBorderL,w
;		SUBWF	ChargeCounterL,w	; if msb equal then check lsb
;CR1_notz:
;		BTFSC	STATUS,C	; carry set if ChargeCount>LowBorder
;		GOTO	CR1
;; if ChargeCount<LowBorder
;; update low border
;		MOVF	ChargeCounterH,w
;		MOVWF	LowBorderH
;		MOVF	ChargeCounterL,w
;		MOVWF	LowBorderL
;CR1:	
;		MOVF	HighBorderH,w
;		SUBWF	ChargeCounterH,w	; check if HighBorder<ChargeCount
;		BTFSS	STATUS,Z
;		GOTO	CR2_notz
;		MOVF	HighBorderL,w
;		SUBWF	ChargeCounterL,w	; if msb equal then check lsb
;CR2_notz:
;		BTFSS	STATUS,C	; carry set if ChargeCount<HighBorder
;		GOTO	CR2
;; if ChargeCount>HighBorder
;; update low border
;		MOVF	ChargeCounterH,w
;		MOVWF	HighBorderH
;		MOVF	ChargeCounterL,w
;		MOVWF	HighBorderL
;CR2:	
;		DECFSZ	Offset,f
;		GOTO	CR_Cycle
;		RETURN
;InitRange:
;		MOVLW	0ffh		; initialize range values
;		MOVWF	LowBorderH
;		MOVWF	LowBorderL
;		MOVLW	00h
;		MOVWF	HighBorderH
;		MOVWF	HighBorderL
;		RETURN

;--------------- Software pulse count procedure (not using interrupts) ----------
;CR_GetChargeValue:
;Charge and then discharge to low trigger level
;charge
;		CALL	SetTestTimeout
;		CALL	ClearElapsedTime
;		BSF	RAMportA,_SetVoltage
;		CALL	UpdatePortA
;CR_Charge1:	BTFSC	Port6,_GetVoltage
;		GOTO	CR_SetVoltage1		;Ok, continue
;		CALL	IncElapsedTime
;		CALL	TimeoutCheck
;		BTFSS	STATUS,Z
;		GOTO	CR_Charge1
;ChargeCounter overflow - error
;		MOVLW	_ChargeCounterOverflow
;		GOTO	CriticalError
;CR_SetVoltage1:
;		CALL	ClearElapsedTime
;		BCF	RAMportA,_SetVoltage
;		CALL	UpdatePortA
;CR_SetVoltage2:	BTFSS	Port6,_GetVoltage
;		GOTO	CR_D1			;Ok, continue
;		CALL	IncElapsedTime
;		CALL	TimeoutCheck
;		BTFSS	STATUS,Z
;		GOTO	CR_SetVoltage2
;DischargeCounter overflow - error
;		MOVLW	_DischargeCounterOverflow
;		GOTO	CriticalError

;CR_D1:
;if discharge completed
;Measure on charge
;		CALL	ClearChargeCounter
;		BSF	RAMportA,_SetVoltage	; set high voltage (charge)
;		CALL	UpdatePortA
;CR_WaitForCharge:
;		BTFSS	Port6,_GetVoltage
;		GOTO	CR_NotChargedYet
;Charged
;		BCF	RAMportA,_SetVoltage	; set low voltage
;		CALL	UpdatePortA
;Measure on discharge
;		CALL	ClearDischargeCounter
;		BCF	RAMportA,_SetVoltage	; set low voltage (discharge)
;		CALL	UpdatePortA
;CR_WaitForDischarge:
;		BTFSC	Port6,_GetVoltage
;		GOTO	CR_NotDischargedYet
;;Discharged
;;		BCF	RAMportA,_SetVoltage	; set low voltage
;;		CALL	UpdatePortA
;		RETURN
;CR_NotChargedYet:
;		INCFSZ	ChargeCounterL,f
;		GOTO	CR_WaitForCharge
;		INCFSZ	ChargeCounterH,f
;		GOTO	CR_WaitForCharge
;		GOTO	ChargeError
;CR_NotDischargedYet:
;		INCFSZ	DischargeCounterL,f
;		GOTO	CR_WaitForDischarge
;		INCFSZ	DischargeCounterH,f
;		GOTO	CR_WaitForDischarge
;		GOTO	DischargeError
;ClearDischargeCounter:
;		CLRF	DischargeCounterL
;		CLRF	DischargeCounterH
;		RETURN
;ClearChargeCounter:
;		CLRF	ChargeCounterH
;		CLRF	ChargeCounterL
;		RETURN

;------------------ Init -------------------------
;Clear/set variables
Init:
		CALL	ClearElapsedTime
		CALL	LED_Init
		MOVLW	_Measure
		CALL	SetState
;		CALL	ClearChargeCounter
;		CALL	ClearDischargeCounter
		RETURN

;DischargeCounter overflow - error
DischargeError:
		MOVLW	_DischargeCounterOverflow
		GOTO	CriticalError

;------------------ Calculate Results --------------------
CalculateResults:
;		CALL	CR_GetChargeValue	; Result: ChargeCounterH,L

 goto aa ;zzz
		CALL	BorderCheck	;Check for BorderLow<=ChargeCounter<=BorderHigh

;ACCa:=_DisplayRange
		MOVLW	_DisplayRangeHigh-_DisplayRangeLow
		MOVWF	ACCaLO
		CLRF	ACCaHI
;ACCb:=ChargeCounter-LowBorder
		MOVF	LowBorderL,w	;
		SUBWF	ChargeCounterL,w
		MOVWF	ACCbLO
	MOVF	LowBorderH,w
	BTFSS	STATUS,C
	ADDLW	1
		SUBWF	ChargeCounterH,w	;
		MOVWF	ACCbHI

;x		CALL	D_Mpy		; B(16)*A(16)->D,C(32)
;ACCb:=ACCc
		MOVF	ACCcHI,w
		MOVWF	ACCbHI
		MOVF	ACCcLO,w
		MOVWF	ACCbLO
;ACCe:=ACCd
		MOVF	ACCdHI,w
		MOVWF	ACCeHI
		MOVF	ACCdLO,w
		MOVWF	ACCeLO

;ACCa:=HighBorder-LowBorder
		MOVF	LowBorderL,w	;
		SUBWF	HighBorderL,w
		MOVWF	ACCaLO
	MOVF	LowBorderH,w
	BTFSS	STATUS,C
	ADDLW	1
		SUBWF	HighBorderH,w	;
		MOVWF	ACCaHI

;Divide E_B/A ->D
;x		CALL	D_Div

;++++++++++++

aa:
		MOVF	MeasureH,w
		MOVWF	ResultH
		MOVF	MeasureL,w
		MOVWF	ResultL
;	incf ResultL,f
;	BTFSC	STATUS,Z
;	incf	ResultH,f

;		MOVF	ACCdLO,W
;		ADDLW	_DisplayRangeLow
;		CALL	Bin2BCD
;		MOVWF	ResultL
 ;		CLRF	ResultH
;		MOVF	ACCdHI,W
;		MOVWF	ResultH
;		BTFSC	STATUS,C
;		INCF	ResultH,f

;Convert Result (Low byte) to BCD [00.99]

		CALL	SetLEDTimeoutCH
		CALL	ClearElapsedTime
		MOVLW	_DisplayResults
		CALL	SetState
		BCF	MeasureFlag,_ButtonPressed	; Reset button pressed flag
		BCF	ButtonFlag,_ButtonDefinetlyPressed
		RETURN

;----------------- Bin to BCD Conversion ------------------
Bin2BCD:
		clrf	BCD_temp	;
		call	Display_100
		return
Display_100
		incf	BCD_temp,f
		addlw	.156		; == -100
		BTFSC	STATUS,C
		GOTO	Display_100	
		decf	BCD_temp,f
		addlw	.100
; error if WREG is not zero (overflow condition)

		clrf	BCD_temp
Display_10
		incf	BCD_temp,f
		addlw	.246		; == -10
		BTFSC	STATUS,C
		GOTO	Display_10
		decf	BCD_temp,f
		addlw	.10
		call	OutHighNibble		
		MOVWF	BCD_temp
		call	OutLowNibble		
		MOVF	BCD_Result,w
		return
OutHighNibble:	
		MOVWF	temp
		MOVF	BCD_temp,w
		MOVWF	BCD_Result
		ADDLW	0	; clear carry
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		MOVF	temp,w
		RETURN
OutLowNibble:	
		MOVWF	temp
		MOVF	BCD_temp,w
		IORWF	BCD_Result,f
		MOVF	temp,w
		RETURN
		

;Check for BorderLow<=ChargeCounter<=BorderHigh
BorderCheck:
		MOVF	LowBorderH,w
		SUBWF	ChargeCounterH,w	; check if LowBorder>ChargeCount
		BTFSS	STATUS,Z
		GOTO	BR1_notz
		MOVF	LowBorderL,w
		SUBWF	ChargeCounterL,w	; if msb equal then check lsb
BR1_notz:
		BTFSC	STATUS,C	; carry set if ChargeCount>LowBorder
		GOTO	BrdChk1
; if ChargeCount<LowBorder
		MOVLW	_OutOfRange
		GOTO	CriticalError
BrdChk1:
		MOVF	HighBorderH,w
		SUBWF	ChargeCounterH,w	; check if HighBorder<ChargeCount
		BTFSS	STATUS,Z
		GOTO	BR2_notz
		MOVF	HighBorderL,w
		SUBWF	ChargeCounterL,w	; if msb equal then check lsb
BR2_notz:
		BTFSS	STATUS,C	; carry set if ChargeCount>HighBorder
		GOTO	BrdChk2
; if ChargeCount>LowBorder
		MOVLW	_OutOfRange
		GOTO	CriticalError
BrdChk2:
		RETURN

;-------------------- Display Results ---------------------------
DisplayResults:
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSC	STATUS,Z
		GOTO	FinishDisp

;	MOVLW	0
;	MOVWF	EEADR
;	CALL	EEPROMread	
;	MOVWF	ResultH
;	MOVLW	1
;	MOVWF	EEADR
;	CALL	EEPROMread	
;	MOVWF	ResultL

		MOVF	ResultH,w

		MOVWF	LED_Byte
		CALL	LED_DisplayByte
		RETURN
FinishDisp:
		CALL	LED_Init
		CALL	ClearElapsedTime
		MOVLW	_DisplayResults1
		CALL	SetState

;		CALL	SetMinusTimeout
;		MOVLW	_DisplaySign
;		CALL	SetState
		RETURN

DisplayResults1:
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSC	STATUS,Z
		GOTO	FinishDisp1

		MOVF	ResultL,w

		MOVWF	LED_Byte
		CALL	LED_DisplayByte
		RETURN
FinishDisp1:
		CALL	ClearElapsedTime
		CALL	LED_Init
;		CALL	SetMinusTimeout
		MOVLW	_DisplaySign
;		MOVLW	_CalculateResults		;zzz
		CALL	SetState
		RETURN

DisplayResults2:
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSC	STATUS,Z
		GOTO	FinishDisp2

		MOVF	ResultL,w

		MOVWF	LED_Byte
		CALL	LED_DisplayByte
		RETURN
FinishDisp2:
		CALL	ClearElapsedTime
		CALL	LED_Init
;		CALL	SetMinusTimeout
;		MOVLW	_DisplaySign
		MOVLW	_DisplayResults3
		CALL	SetState
		RETURN
DisplayResults3:
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSC	STATUS,Z
		GOTO	FinishDisp3

		MOVF	ResultL,w      ;

		MOVWF	LED_Byte
		CALL	LED_DisplayByte
		RETURN
FinishDisp3:
		CALL	ClearElapsedTime
		CALL	LED_Init
		CALL	SetMinusTimeout
		MOVLW	_DisplaySign
		CALL	SetState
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
;d		RRF	LED_Digit,f
;d		RRF	LED_Digit,f
;d		RRF	LED_Digit,f
;d		RRF	LED_Digit,f
		SWAPF	LED_Digit,f
		MOVLW	0Fh
		ANDWF	LED_Digit,f

		BSF	RAMportA,_SelectHighSeg	; Deselect higher digit
		CALL	UpdatePortA
		BSF	RAMportA,_SelectLowSeg	; Deselect lower digit
		CALL	UpdatePortA
		BCF	LED_Flag,_LowerDigit
		CALL	LED_DisplayDigit
		BCF	RAMportA,_SelectHighSeg	; Select higher digit
		CALL	UpdatePortA
		BSF	RAMportA,_SelectLowSeg	;
		CALL	UpdatePortA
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
		BSF	RAMportA,_SelectHighSeg	; Deselect higher digit
		CALL	UpdatePortA
		BSF	RAMportA,_SelectLowSeg	; Deselect lower digit
		CALL	UpdatePortA
		BSF	LED_Flag,_LowerDigit
		CALL	LED_DisplayDigit
		BSF	RAMportA,_SelectHighSeg	; Select lower digit
		CALL	UpdatePortA
		BCF	RAMportA,_SelectLowSeg	;
		CALL	UpdatePortA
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
		BSF	RAMportA,_SelectHighSeg	; Deselect higher digit
		CALL	UpdatePortA
		BSF	RAMportA,_SelectLowSeg	; Deselect lower digit
		CALL	UpdatePortA
		CLRW
		CALL	LED_OutDigit1
		RETURN

LED_DisplayDigit:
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
		RETLW	B'00111111'		; 0	00
		RETLW	B'00000110'		; 1	01
		RETLW	B'01011011'		; 2	02
		RETLW	B'01001111'		; 3	03
		RETLW	B'01100110'		; 4	04
		RETLW	B'01101101'		; 5	05
		RETLW	B'01111101'		; 6	06
		RETLW	B'00100111'		; 7	07
		RETLW	B'01111111'		; 8	08
		RETLW	B'01101111'		; 9	09
		RETLW	B'01110111'		; A	0A
		RETLW	B'01111100'		; b	0B
		RETLW	B'00111001'		; c	0C
		RETLW	B'01011110'		; d	0D
		RETLW	B'01111001'		; e	0E
		RETLW	B'01110001'		; f	0F
		RETLW	B'00000000'		; ' '	10
		RETLW	B'01000000'		; '-'	11
		RETLW	B'01011100'		; 'o'	12
		RETLW	B'00111110'		; 'U'	13 Out of Range
LED_Table1_end:
_SpaceSign	EQU	10h			; ' '
_MinusSign	EQU	11h			; '-'
_O_Sign		EQU	12h			; 'o'

;--------------------------------------------------------------------------

;Standard Procedure
LED_OutDigit:
		MOVF	LED_Digit,w
LED_OutDigit1:
		MOVWF	LED_Data
		BTFSS	LED_Data,0	; segment A
		GOTO	ResetA
		GOTO	SetA
ResetA:		BCF	RAMportA,_LED_SegA
		CALL	UpdatePortA
		GOTO	LED_OutDigit2
SetA:		BSF	RAMportA,_LED_SegA
		CALL	UpdatePortA
LED_OutDigit2:

		BTFSS	LED_Data,7	; segment H
		GOTO	ResetSegH
		GOTO	SetSegH
ResetSegH:	BCF	RAMportA,_LED_SegH
		CALL	UpdatePortA
		GOTO	LED_OutDigit21
SetSegH:	BSF	RAMportA,_LED_SegH
		CALL	UpdatePortA
LED_OutDigit21:

; if button is pressed then light segment H in lower digit
		BTFSS	LED_Flag,_LowerDigit	; 
		GOTO	SkipSegH
;		BTFSS	MeasureFlag,_ButtonCurrentlyPressed
		BTFSS	ButtonFlag,_ButtonDefinetlyPressed
		GOTO	ResetH
		BSF	RAMportA,_LED_SegH
		GOTO	LED_OutDigit2a
ResetH:
		BCF	RAMportA,_LED_SegH
LED_OutDigit2a:
		CALL	UpdatePortA
SkipSegH:
		MOVF	LED_Data,w
		MOVWF	_LED_Data
		CALL	ButtonCheck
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

;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
		MOVWF	RAMportAtemp
		MOVF	RAMportA,w
		MOVWF	Port_A
		MOVF	RAMportAtemp,w
		RETURN

;----------------------------------------------------------------
; Display '--'
DisplaySign:
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSC	STATUS,Z
		GOTO	FinishDispSign

		CALL	LED_DisplaySign
		RETURN
FinishDispSign:
		CALL	ClearElapsedTime

; Check if button is not pressed then go to ShowLastValue procedure
		BTFSC	MeasureFlag,_ButtonPressed
 		GOTO	SkipShowLastValue
		CALL	ClearElapsedTime
		CALL	SetShowLastValueTimeout
		MOVLW	_ShowLastValue
		CALL	SetState
		GOTO	SHLV_Ret
SkipShowLastValue:
		CALL	SetLEDTimeoutCH
		CALL	ClearElapsedTime
		MOVLW	_CalculateResults
		CALL	SetState
SHLV_Ret:
		RETURN
LED_DisplaySign:
					;MOVF	LED_DigitsCounter,w
		SWAPF	LED_Flag,w	;SUBLW	0
		ANDLW	03h		;
		BTFSS	STATUS,Z
		GOTO	LED_DisplaySign1

		MOVLW	_MinusSign	;Display '-'
		MOVWF	LED_Digit
		BSF	RAMportA,_SelectHighSeg	; Deselect higher digit
		CALL	UpdatePortA
		BSF	RAMportA,_SelectLowSeg	; Deselect lower digit
		CALL	UpdatePortA
		BCF	LED_Flag,_LowerDigit
		CALL	LED_DisplayDigit
		BCF	RAMportA,_SelectHighSeg	; Select higher digit
		CALL	UpdatePortA
		BSF	RAMportA,_SelectLowSeg	;
		CALL	UpdatePortA
		GOTO	LED_DisplaySignRet
LED_DisplaySign1:
					;MOVF	LED_DigitsCounter,w
		SWAPF	LED_Flag,w	;SUBLW	0
		ANDLW	03h		;
		SUBLW	1
		BTFSS	STATUS,Z
		GOTO	LED_DisplaySignRet
;Display lower sign
		MOVLW	_MinusSign	;Display '-'
		MOVWF	LED_Digit
		BSF	RAMportA,_SelectHighSeg	; Deselect higher digit
		CALL	UpdatePortA
		BSF	RAMportA,_SelectLowSeg	; Deselect lower digit
		CALL	UpdatePortA
		BSF	LED_Flag,_LowerDigit
		CALL	LED_DisplayDigit
		BSF	RAMportA,_SelectHighSeg	; Select lower digit
		CALL	UpdatePortA
		BCF	RAMportA,_SelectLowSeg	;
		CALL	UpdatePortA
;
LED_DisplaySignRet:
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

		SUBLW	1		;Max. number of digits
		BTFSC	STATUS,C
		GOTO	LED_DspSignRet
		MOVLW	B'11001111'	; clear LED digits counter
		ANDWF	LED_Flag,f
LED_DspSignRet:
		RETURN

;------------------ Show last Measured Value Procedure -------------------
ShowLastValue:
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSC	STATUS,Z
		GOTO	FinishShowLastValue

		MOVF	ResultL,w

		MOVWF	LED_Byte
		CALL	LED_DisplayByte
; Check if button is currently pressed then continue measuring
		BTFSS	MeasureFlag,_ButtonCurrentlyPressed
 		GOTO	FSLV0ret
		MOVLW	_CalculateResults
		CALL	SetState
FSLV0ret:
		RETURN
FinishShowLastValue:
; Check if button is pressed then continue measuring
		BTFSS	MeasureFlag,_ButtonPressed
 		GOTO	FSLV
		MOVLW	_CalculateResults
		CALL	SetState
		GOTO	FSLVret
FSLV:
		CALL	ClearElapsedTime
		CALL	SetStandbyTimeout
		MOVLW	_Standby
		CALL	SetState
		CALL	InitButtonPressCount
FSLVret:
		RETURN

;---------------- Standby ------------------------------------
; if button is psessed three times during this mode then goto to Calibration mode
; if not, then Sleep
; Display 'oo'
Standby:
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSC	STATUS,Z
		GOTO	FinishStandby

		CALL	LED_DisplayStandbySign
		CALL	ButtonPressCount
		RETURN
FinishStandby:
	MOVF	ButtonPressCountN,w
	MOVWF	ResultL
; Check if button is pressed then skip SLEEP procedure
		BTFSC	MeasureFlag,_ButtonPressed
		GOTO	SkipSleep
;--------- Prepare for SLEEP Mode and wake-up on key pressed ------------

		BSF	MeasureFlag,_HaltRequest
WaitForHaltConfirm:
		BTFSS	MeasureFlag,_HaltConfirm
		GOTO	WaitForHaltConfirm
	CLRF	Port_A	; turn off all segments
	CLRF	Port_B
		CALL	EnableKeyboardInterrupt
		SLEEP
; Wake up here
		BCF	MeasureFlag,_HaltRequest
		CALL	SetInterruptValues
		CALL	PrepareForInterrupts
;----- Continue process --------------------------------------------------
SkipSleep:	
		CALL	ClearElapsedTime
; Insert keyboard presses count check here

;	CALL	SetStandbyTimeout
;		MOVLW	_Init
;		CALL	SetState
	CALL	ClearElapsedTime
	CALL	SetShowLastValueTimeout
	MOVLW	_ShowLastValue
	CALL	SetState
		RETURN

;------------- Count number of button presses during Standby mode ------------
ButtonPressCount:
		CALL	ButtonChecked
		BTFSS	ButtonFlag,_ButtonDefinetlyPressed
		GOTO	ButtonPressCount1
; if pressed
		MOVLW	B'01110000'
		ANDWF	ButtonFlag,w	; check if  Pulse Count State EQ 0
		BTFSS	STATUS,Z
		GOTO	ButtonPressCount0

		MOVLW	B'10001111'
		ANDWF	ButtonFlag,f
		MOVLW	B'00010000'
		IORWF	ButtonFlag,f	; set  Pulse Count State EQ 1
		CLRF	ButtonPressCountN
		GOTO	ButtonPressCountRet
ButtonPressCount0:
		MOVLW	B'01110000'
		ANDWF	ButtonFlag,w	; check if  Pulse Count State EQ 2
		SUBLW	B'00100000'
		BTFSS	STATUS,Z

		MOVLW	B'10001111'
		ANDWF	ButtonFlag,f
		MOVLW	B'00010000'
		IORWF	ButtonFlag,f	; set  Pulse Count State EQ 1
		GOTO	ButtonPressCountRet
; if not pressed
ButtonPressCount1:
		MOVLW	B'01110000'
		ANDWF	ButtonFlag,w	; check if  Pulse Count State EQ 1
		SUBLW	B'00010000'
		BTFSS	STATUS,Z
		GOTO	ButtonPressCountRet
		INCF	ButtonPressCountN,f

		MOVLW	B'10001111'
		ANDWF	ButtonFlag,f
		MOVLW	B'00100000'
		IORWF	ButtonFlag,f	; set  Pulse Count State EQ 2
;		GOTO	ButtonPressCountRet
ButtonPressCountRet:
		RETURN

InitButtonPressCount:
		CLRF	ButtonFlag
		CLRF	PressedTimeCount
		MOVLW	B'10001111'
		ANDWF	ButtonFlag,f	; clear Pulse Count State
		RETURN

;----------------- Button State with flatter suppressed ----------------------
ButtonChecked:
; do flatter suppress 
		CALL	ButtonCheck
		BTFSC	MeasureFlag,_ButtonCurrentlyPressed
		GOTO	BCP_Yes
; ClrPressedTimeCount
		CLRF	PressedTimeCount
		GOTO	BCP1_NotPressed
BCP_Yes:
; inc PressedTimeCount
		MOVF	PressedTimeCount,w
		ADDLW	1
		SUBLW	_MinButtonPressedTime
		BTFSC	STATUS,C
		GOTO	ButtonStateNotClear
;C=0 if (-) Button is definetly PRESSED (flatter suppressed)
		BSF	ButtonFlag,_ButtonDefinetlyPressed
		GOTO	BPCret
ButtonStateNotClear:
		INCF	PressedTimeCount,f
BCP1_NotPressed:
		BCF	ButtonFlag,_ButtonDefinetlyPressed
		GOTO	BPCret
BPCret:
		RETURN


LED_DisplayStandbySign:
					;MOVF	LED_DigitsCounter,w
		SWAPF	LED_Flag,w	;SUBLW	0
		ANDLW	03h		;
		BTFSS	STATUS,Z
		GOTO	LED_DisplayStbSign1

		MOVLW	_O_Sign		; Display 'o'
		MOVWF	LED_Digit
		BSF	RAMportA,_SelectHighSeg	; Deselect higher digit
		CALL	UpdatePortA
		BSF	RAMportA,_SelectLowSeg	; Deselect lower digit
		CALL	UpdatePortA
		BCF	LED_Flag,_LowerDigit
		CALL	LED_DisplayDigit
		BCF	RAMportA,_SelectHighSeg	; Select higher digit
		CALL	UpdatePortA
		BSF	RAMportA,_SelectLowSeg	;
		CALL	UpdatePortA
		GOTO	LED_StbSignRet
LED_DisplayStbSign1:
					;MOVF	LED_DigitsCounter,w
		SWAPF	LED_Flag,w	;SUBLW	0
		ANDLW	03h		;
		SUBLW	1
		BTFSS	STATUS,Z
		GOTO	LED_StbSignRet
;Display lower sign
		MOVLW	_O_Sign	; Display 'o'
		MOVWF	LED_Digit
		BSF	RAMportA,_SelectHighSeg	; Deselect higher digit
		CALL	UpdatePortA
		BSF	RAMportA,_SelectLowSeg	; Deselect lower digit
		CALL	UpdatePortA
		BSF	LED_Flag,_LowerDigit
		CALL	LED_DisplayDigit
		BSF	RAMportA,_SelectHighSeg	; Select lower digit
		CALL	UpdatePortA
		BCF	RAMportA,_SelectLowSeg	;
		CALL	UpdatePortA
;
LED_StbSignRet:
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

		SUBLW	1		;Max. number of digits
		BTFSC	STATUS,C
		GOTO	LED_StandbySignRet
		MOVLW	B'11001111'	; clear LED digits counter
		ANDWF	LED_Flag,f
LED_StandbySignRet:
		RETURN



;-------------------------- Set timeout --------------------------

SetTestTimeout:
		MOVLW	_TestTimeoutG
		MOVWF	TimeoutG
		MOVLW	_TestTimeoutH
		MOVWF	TimeoutH
		MOVLW	_TestTimeoutL
		MOVWF	TimeoutL
		RETURN

SetShowLastValueTimeout:
		MOVLW	_ShowTimeoutG
		MOVWF	TimeoutG
		MOVLW	_ShowTimeoutH
		MOVWF	TimeoutH
		MOVLW	_ShowTimeoutL
		MOVWF	TimeoutL
		RETURN

; timeout for charge result
SetLEDTimeoutCH:
		MOVLW	_LEDTimeoutG_CH
		MOVWF	TimeoutG
		MOVLW	_LEDTimeoutH_CH
		MOVWF	TimeoutH
		MOVLW	_LEDTimeoutL_CH
		MOVWF	TimeoutL
		RETURN

;timeout for displaying '--' sign
SetMinusTimeout:
		MOVLW	_MinusTimeoutG
		MOVWF	TimeoutG
		MOVLW	_MinusTimeoutH
		MOVWF	TimeoutH
		MOVLW	_MinusTimeoutL
		MOVWF	TimeoutL
		RETURN

SetStandbyTimeout:
		MOVLW	_StandbyTimeoutG
		MOVWF	TimeoutG
		MOVLW	_StandbyTimeoutH
		MOVWF	TimeoutH
		MOVLW	_StandbyTimeoutL
		MOVWF	TimeoutL
		RETURN

;------------------ Clear Elapsed Time --------------------------
ClearElapsedTime:
		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG
		RETURN

;------------------ Increment Elapsed Time ---------------------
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
		BTFSS	STATUS,Z
		GOTO	Cmpr_notz
;Compare higher bytes
		MOVF	TimeoutH,W		;
		SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	Cmpr_notz
;Compare lower bytes
		MOVF	TimeoutL,W		;
		SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
Cmpr_notz:
		BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
		GOTO	TE_Exit
;If ElapsedTime>Timeout Value then we're here
Timeout:
		RETLW	0			; Timeout has been reached
TE_Exit:
		RETLW	1			; Timeout hasn't been reached
		RETURN


;---------------- Keyboard routine ---------------------
ButtonCheck:
		BTFSS	_KeyPort,_GetKey
		GOTO	Key1
;Key0
		MOVLW	0
		BCF	MeasureFlag,_ButtonCurrentlyPressed
		GOTO	Key2
Key1:
		MOVLW	1
		BSF	MeasureFlag,_ButtonCurrentlyPressed
		BSF	MeasureFlag,_ButtonPressed		; should be reset manually
Key2:
		RETURN

;---------- EEPROM Data Read -----------------
; in:	EEADR=address
EEPROMread:
		BCF	STATUS,RP0
;		MOVLW	0		; Addr
;		MOVWF	EEADR
		BSF	STATUS,RP0	; bank 1
		BSF	EECON1,RD	; EE Read
		BCF	STATUS,RP0	; Bank 0
		MOVF	EEDATA,w	;
		RETURN

;---------- EEPROM Data Write ----------------
; in:	EEADR=address
;	EEDATA=data to be written
EEPROMwrite:
;		MOVLW	0		; Set Addr
;		MOVWF	EEADR
;		MOVLW	20h		; Set Data
;		MOVWF	EEDATA		;

		BSF	STATUS,RP0	; bank 1
		BCF	INTCON,GIE	; Disable interrupts
		BSF	EECON1,WREN	; enable write
		MOVLW	55h
		MOVWF	EECON2
		MOVLW	0AAh
		MOVWF	EECON2
		BSF	EECON1,WR
		BSF	INTCON,GIE	; Enable Interrupts
;- Write Verify -
		BCF	STATUS,RP0
		MOVF	EEDATA,w
		BSF	STATUS,RP0	; bank 1
		BSF	EECON1,RD	; Read the value written
		BCF	STATUS,RP0	; bank 0
; compare values in WREG and in EEDATA
		SUBWF	EEDATA,w
		BTFSS	STATUS,Z
		GOTO	WriteError
		RETURN

WriteError:
		MOVLW	_EEPROMwriteError
		GOTO	CriticalError


;---------- Test Procedure ----------------------------
;++++++++++++++++++++++++++++++++++++++++++++++++++++++
;TEST:

;HaltCycle:
;		GOTO	HaltCycle
;++++++++++++++++++++++++++++++++++++++++++++++++++++++



		END
;-------------------------------------------------------------------------------------------
;-------------------------------------------------------------------------------------------

;------- Software Math Routines --------------
; Double Precision Multiplication (Looped) for unsigned
; Multiplication: ACCb (16 bits) * ACCa (16 bits) -> ACCd, ACCc (32 bits)
; (a) Load the 1st operand in location ACCaLO & ACCaHI (16 bits)
; (b) Load the 2nd operand in location ACCbLO & ACCbHI (16 bits)
; (c) CALL D_Mpy
; (d) The 32 bit result is in location  (ACCdHI, ACCdLO, ACCcHI, ACCcLO)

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
; 32/16->16,16
; [ACCe_ACCb]/ACCa->ACCd with remainder in ACCc
; Note: Check for ZERO Denominator or Numerator is not performed

D_Div:
;check ACCa for ZERO
		MOVF	ACCaHI,w
		IORWF	ACCaLO,w
		BTFSC	STATUS,Z
		GOTO	DivideByZeroError

		CLRF	temp
	BSF	temp,5		; set count =32
		CLRF	ACCcHI
		CLRF	ACCcLO
		CLRF	ACCdHI
		CLRF	ACCdLO
DivLoop:
		ADDLW	0	; clear carry
		RLF	ACCbLO,f
		RLF	ACCbHI,f
	RLF	ACCeLO,f
	RLF	ACCeHI,f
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
	BTFSS	STATUS,C
	DECF	ACCcHI,f
		MOVF	ACCaHI,w
		SUBWF	ACCcHI,f	; SUBWFB
		MOVLW	0ffh		; set carry
		ADDLW	1		;
nosub:
		RLF	ACCdLO,f
		RLF	ACCdHI,f
		DECFSZ	temp,f
		goto	DivLoop

		RETURN
DivideByZeroError:
		MOVLW	_DivideByZero
		GOTO	CriticalError


