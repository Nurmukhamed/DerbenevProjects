;### Date: Mar-26-1998 01:17 ###
	TITLE	"Phone pulses number analyzer	25-Mar-1998 by Evgeny Derbenyov"
	LIST 	P=16F84
;
STATUS			EQU	03h
;Definitions of STATUS flags
C			EQU	00h	;carry bit
Z			EQU	02h	;zero bit

PCL			EQU	02h
PCLAH			EQU	0Ah

Port_A			EQU	05h
ToneBit0		EQU	1	;for tone generation [out]
LineState0		EQU	0	;Line state (voltage) [in]

Port_B			EQU	06h
TRISA			EQU	85h
TRISB			EQU	86h

;Do not change these two lines
w			EQU	0	;Accumulator
f			EQU	1	;File register

;Indirect data memory address pointer 0
FSR			EQU	04h
INDF			EQU	00h	; Indirect memory access register (not a physical register)

;Definitions Of Constants (Do not change numbers because they're used in table addressing)
_Init			EQU	00h
_WaitingForReceiverUp	EQU	01h
_WaitingForPulse	EQU	02h
_GotUpperLevel		EQU	03h
_GotLowerLevel		EQU	04h
_DigitOutOfRange	EQU	05h
_TooManyDigitsError	EQU	06h
_NumberIsDialed		EQU	07h
_Confirmation		EQU	08h
_NumberOutOfRange	EQU	09h

_DialToneCountCN	EQU	40h	; Number of program cycles for dialtone generating
_ConfirmToneCountCN	EQU	18h	;
_MaxNumberOfDigits	EQU	02h	; Maximum number of digits allowed in number

;Definitions of variables
State			EQU	10h
NumberOfDigitsEntered	EQU	11h
Digit			EQU	12h

ElapsedTimeL		EQU	13h	; Low byte of ElapsedTime Count
ElapsedTimeH		EQU	14h	; High byte of ElapsedTime Count
ElapsedTimeG		EQU	15h	; Third byte of ElapsedTime Count
TimeoutL		EQU	16h	; Low byte of Timeout value
TimeoutH		EQU	17h	; High byte of timeout value
TimeoutG		EQU	18h	; Third byte of timeout value

TonePulseTime		EQU	19h	; Number of program cycles for dialtone generating 
ToneCountCN		EQU	1Ah
Disp			EQU	1Bh	; LED display digit [0..9,A,b,E(0Ch)]
BitCounter		EQU	1Ch	; For LCD display procedure

Flag			EQU	1Dh	; Flag variable and its bits
_TonePresent		EQU	0	; bit 0
_CheckDigitTimeout	EQU	1	; bit 1
_FirstDigitIsOne	EQU	2	; bit 2
Number			EQU	1Eh	;buffer 1Dh..1Eh for 16 digits of number

LCD_tmp			EQU	1Fh	;
LCD_DataBuf		EQU	20h	; LCD Data Buffer for 16 symbols
LCD_TimerL		EQU	30h	; Low byte of Timer value
LCD_TimerH		EQU	31h	; High byte of timer value
LCD_TimerG		EQU	32h	; Third byte of timer value
LCD_DigitsCounter	EQU	33h	;
Offset			EQU	34h	; offset for table lookups

;Definitions of port bits
RA0		EQU	0
RA1		EQU	1
RA2		EQU	2
RA3		EQU	3

RB0		EQU	0
RB1		EQU	1
LCD_Dat		EQU	0
LCD_Clk		EQU	1

;Bank select bits of STATUS register
PR0		EQU	5h
PR1		EQU	6h

		ORG	0000h
START:
;Set Bank 0 (00h-7fh)
		BCF	STATUS,PR1		;Clear bit 6 of STATUS Register
		BCF	STATUS,PR0		;Clear bit 5 of STATUS Register


;Set Bank 1 (80h -ffh)
		BSF	STATUS,PR0		;Set bit 5 of STATUS Register
		MOVLW	B'00000001'
		MOVWF	TRISA		;Program all bits of Port_A to output except bit 0 [in]

;Program RB0..RB7 to output (for LED)
		CLRF	TRISB		;
;Go back to Bank 0
		BCF	STATUS,PR0		;Clear bit 5 of STATUS Register

		CALL	Init

;########### Main loop ###############

	MOVLW	0
	MOVWF	LCD_DataBuf+0
	MOVLW	1
	MOVWF	LCD_DataBuf+1
	MOVLW	2
	MOVWF	LCD_DataBuf+2
	MOVLW	3
	MOVWF	LCD_DataBuf+3
	MOVLW	4
	MOVWF	LCD_DataBuf+4
	MOVLW	5
	MOVWF	LCD_DataBuf+5
	MOVLW	6
	MOVWF	LCD_DataBuf+6
	MOVLW	7
	MOVWF	LCD_DataBuf+7
	MOVLW	8
	MOVWF	LCD_DataBuf+8
	MOVLW	9
	MOVWF	LCD_DataBuf+9
	MOVLW	.10
	MOVWF	LCD_DataBuf+.10
	MOVLW	.11
	MOVWF	LCD_DataBuf+.11
	MOVLW	.12
	MOVWF	LCD_DataBuf+.12
	MOVLW	.13
	MOVWF	LCD_DataBuf+.13
	MOVLW	.14
	MOVWF	LCD_DataBuf+.14
	MOVLW	.15
	MOVWF	LCD_DataBuf+.15

Begin:	
	CALL	LCD_DisplayBuff
	
Self:	GOTO	Begin


Delay:
	MOVLW	80h
	MOVWF	TimeoutL
DL:
	DECFSZ	TimeoutL,1
	GOTO	DL
	RETURN

	CALL	Branch
	GOTO	Begin

;################# Branch - go to specified state ##############
Branch:
		MOVLW	09h+1
		SUBWF	State,w			;W:=State-nn
		BTFSC	STATUS,C
		GOTO	BranchError		;C=0 if (-)
		MOVF	State,w
		ADDWF	PCL,f
		GOTO	Init			;0
		GOTO	WaitingForReceiverUp	;1
		GOTO	WaitingForPulse		;2
		GOTO	GotUpperLevel		;3
		GOTO	GotLowerLevel		;4
		GOTO	DigitOutOfRange		;5
		GOTO	TooManyDigitsError	;6
		GOTO	NumberIsDialed		;7
		GOTO	Confirmation		;8
		GOTO	NumberOutOfRange	;9
BranchError:		
		MOVLW	B'00010100'
		MOVWF	Port_B
		GOTO	BranchError

;###########################################################
Init:
;Initialization

		CLRF	Port_A
		CLRF	Port_B
		CLRF	LCD_TimerG
		CLRF	LCD_TimerH
		CLRF	LCD_TimerL
		CLRF	NumberOfDigitsEntered
		MOVLW	_WaitingForReceiverUp
		MOVWF	State
		BSF	Flag,_TonePresent
		MOVLW	_DialToneCountCN
		MOVWF	ToneCountCN

		CALL	ClearElapsedTime
;Set Timeout value
		CLRF	TimeoutG
		MOVLW	20h
		MOVWF	TimeoutH
		MOVLW	00h
		MOVWF	TimeoutL
		RETURN

;################# Get Line Status ##########################
;# On exit
;# 		Z flag =0 - Receiver Is Down (High voltage)
;# 		Z flag =1 - Receiver Is Up (Low voltage)
GetLineStatus:
	MOVLW	B'00000001'
	ANDWF	Port_A,w
	RETURN

;		BTFSS	Port_A,LineState0
;		GOTO	ReceiverIsUp
;		BCF	STATUS,Z
;		RETURN
;ReceiverIsUp:	BSF	STATUS,Z
		RETURN
;############################################################

;############################################################
LED:
		MOVF	Disp,w
		SUBLW	0Bh			;W:=0Ah-nn
		BTFSS	STATUS,C
		GOTO	LEDerror		;C=0 if (-)
		MOVF	Disp,w
LEDok1:
		CALL	LED1
		MOVWF	Port_B
		RETURN	
LEDerror:	MOVLW	0Ch
		GOTO	LEDok1
LED1:		
		ADDWF	PCL,f
		RETLW	B'00111111'		;0
		RETLW	B'00000110'		;1
		RETLW	B'01011011'		;2
		RETLW	B'01001111'		;3
		RETLW	B'01100110'		;4
		RETLW	B'01101101'		;5
		RETLW	B'01111101'		;6
		RETLW	B'00000111'		;7
		RETLW	B'01111111'		;8
		RETLW	B'01101111'		;9
		RETLW	B'01110111'		;A
		RETLW	B'01111100'		;B
		RETLW	B'01111001'		;C ('E')
;#####################################################	

ToneGen:
		 BTFSS	Flag,_TonePresent
		 GOTO	SkipTone
;Generating Tone 
		 INCF	TonePulseTime,f
		 MOVF	TonePulseTime,w
		 SUBWF	ToneCountCN,w	;CN-W=>W
		 BTFSC	STATUS,C
		 GOTO	SkipTone
;In ToneCount>TonePulseTime then we're here
		 CLRF	TonePulseTime
;generate dialtone
		BTFSS	Port_A,ToneBit0
		GOTO	SetToneBit
		BCF	Port_A,ToneBit0
		GOTO	TG1
SetToneBit:	BSF	Port_A,ToneBit0
SkipTone:
TG1:
		RETURN

WaitingForReceiverUp:
 MOVLW	B'01011100'	;$$
 MOVWF	Port_B		;$$

 		CALL	GetLineStatus
		BTFSS	STATUS,Z
		GOTO	WaitingForReceiverUp1
;Receiver is Up if CPU goes here
		MOVLW	_WaitingForPulse
		MOVWF	State
		CLRF	TonePulseTime
WaitingForReceiverUp1:
		RETURN

WaitingForPulse:
 MOVLW	B'00001000'	;$$
 MOVWF	Port_B		;$$
		CALL	ToneGen
		CALL 	GetLineStatus
		BTFSC	STATUS,Z
		GOTO	WaitingForPulse1
;if high voltage (got a pulse)
; clear dialtone low output level
		BCF	Port_A,ToneBit0

		MOVLW	_GotUpperLevel
		MOVWF	State
		BCF	Flag,_TonePresent
		CLRF	Digit
		CALL	ClearElapsedTime
		
WaitingForPulse1:
		RETURN

GotUpperLevel:
 MOVLW	B'00000001'	;$$
 MOVWF	Port_B		;$$
;Increment ElapsedTime
		CALL	IncElapsedTime
		CALL 	GetLineStatus
		BTFSS	STATUS,Z
		GOTO	GotUpperLevel1
;if low voltage
		MOVLW	_GotLowerLevel
		MOVWF	State
		CALL	ClearElapsedTime
		BSF	Flag,_CheckDigitTimeout

		INCF	Digit,f
		MOVF	Digit,w
		SUBLW	0Ah		;W:=0Ah-W ;C=0 if (-)

		BTFSC	STATUS,C
		GOTO	GotUpperLevel1
;If > 10 pulses then error (too many pulses counted)
		MOVLW	_DigitOutOfRange
		MOVWF	State
		GOTO	GUL
GotUpperLevel1:
		CALL	TimeoutCheck
		IORLW	0
		BTFSS	STATUS,Z
		GOTO	GUL
;In ElapsedTime>Timeout then we're here
;Hang up
		MOVLW	_Init		;Go to the beginning
		MOVWF	State
GUL:
		RETURN

GotLowerLevel:
 MOVLW	B'01000000'	;$$
 MOVWF	Port_B		;$$
;Increment ElapsedTime
		CALL	IncElapsedTime

		MOVLW	3		;Set timeout for about 5 sec.
		MOVWF	TimeoutG
		CALL	TimeoutCheck
		IORLW	0
		BTFSS	STATUS,Z
		GOTO	GL1

;In ElapsedTime>Number Timeout then we're here
		CLRF	TimeoutG
		MOVF	NumberOfDigitsEntered,w
		SUBLW	1
		BTFSS	STATUS,Z
		GOTO	Conti1
		BTFSS	Flag,_FirstDigitIsOne
		GOTO	Conti1
;Dialed is '1' and number timeout expired

Conti1:
		MOVLW	1
		MOVWF	Digit
		MOVLW	_NumberIsDialed
		MOVWF	State

		MOVLW	1			;#
		MOVWF	TimeoutG		;#
		CLRF	TimeoutH		;#
		CLRF	TimeoutL		;#
		GOTO	GLR		

GL1:
		CLRF	TimeoutG
		BTFSS	Flag,_CheckDigitTimeout
		GOTO	GL2
		CALL	TimeoutCheck
		IORLW	0
		BTFSS	STATUS,Z
		GOTO	GL2

;If ElapsedTime>Digit Timeout Value then we're here (Current digit is dialed)
		MOVF	NumberOfDigitsEntered,w	;0 if first
		BTFSS	STATUS,Z
		GOTO	Second1
;If first digit
; if first digit=1 then wait for second digit (0)
		MOVF	Digit,w
		SUBLW	1
		BTFSC	STATUS,Z
		GOTO	Second	;if first digit=1, wait for second one
;Finish dialing (0,2..9) of first (and the only) digit
		MOVLW	Number
		MOVWF	FSR
		MOVF	Digit,w
		MOVWF	INDF		;(FSR):=Digit
		INCF	NumberOfDigitsEntered,f
		MOVLW	_NumberIsDialed
		MOVWF	State
		GOTO	GLR

NumOutOfRange:
		MOVLW	_NumberOutOfRange
		MOVWF	State
		GOTO	GLR

Second:
;first digit is '1'
		BSF	Flag,_FirstDigitIsOne
Second1:
		MOVF	NumberOfDigitsEntered,w	;1 if second digit
		SUBLW	1
		BTFSS	STATUS,Z
		GOTO	Continue1

		MOVF	Digit,w
		SUBLW	0Ah
		BTFSS	STATUS,Z
		GOTO	NumOutOfRange
;Second digit dialed is '0'		
		MOVLW	0bh	;number '10'
		MOVWF	Digit
		MOVLW	_NumberIsDialed
		MOVWF	State
		GOTO	GLR

Continue1:
		BCF	Flag,_CheckDigitTimeout
		MOVLW	Number
		MOVWF	FSR
		MOVF	NumberOfDigitsEntered,w
		ADDWF	FSR,f
		MOVF	Digit,w
		MOVWF	INDF		;(FSR):=Digit
		CLRF	Digit		;Clear Counter for new digit
;for debugging
;Increment NumberOfDigitsEntered
		INCF	NumberOfDigitsEntered,f
		MOVF	NumberOfDigitsEntered,w
		SUBLW	_MaxNumberOfDigits	;MaxNumberOfDigits-NumberOfDigitsEntered
		BTFSC	STATUS,C
		GOTO	GL2
;In NumberOfDigitsEntered>_MaxNumberOfDigits then we're here
		MOVLW	_TooManyDigitsError
		MOVWF	State
		CALL	ClearElapsedTime	;#
		MOVLW	1			;#
		MOVWF	TimeoutG		;#
		CLRF	TimeoutH		;#
		CLRF	TimeoutL		;#
		GOTO	GLR
GL2:
 		CALL	GetLineStatus
		BTFSC	STATUS,Z
		GOTO	GL3
;if high voltage

		MOVLW	_GotUpperLevel
		MOVWF	State
		CALL	ClearElapsedTime
GL3:
GLR:
		RETURN

DigitOutOfRange:
 MOVLW	B'01011110'	;$$
 MOVWF	Port_B		;$$
		CALL 	GetLineStatus
		BTFSC	STATUS,Z
		RETURN
;if hang up then change state here
		MOVLW	_Init		;Go to the beginning
		MOVWF	State
		RETURN

Confirmation:
 MOVLW	B'10000000'	;$$
 IORWF	Port_B,f	;$$
		CALL	ToneGen
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		IORLW	0
		BTFSC	STATUS,Z
		BCF	Flag,_TonePresent
		CALL 	GetLineStatus
		BTFSC	STATUS,Z
		RETURN
;if hang up then change state here
		MOVLW	_Init		;Go to the beginning
		MOVWF	State
		RETURN

NumberOutOfRange:
 MOVLW	B'01010100'	;$$
 MOVWF	Port_B		;$$
		CALL 	GetLineStatus
		BTFSC	STATUS,Z
		RETURN
;if hang up
;Change state here
		MOVLW	_Init		;Go to the beginning
		MOVWF	State
		RETURN

TooManyDigitsError:
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		IORLW	0
		BTFSS	STATUS,Z
		RETURN
		CALL	ClearElapsedTime
		CALL 	GetLineStatus
		BTFSC	STATUS,Z
		RETURN
;if hang up then change state here
		MOVLW	_Init		;Go to the beginning
		MOVWF	State
		RETURN


;################# NumberIsDialed ##########################
NumberIsDialed:
		MOVF	Digit,w
		MOVWF	Disp
		CALL	LED 

		MOVLW	_Confirmation
		MOVWF	State
		BSF	Flag,_TonePresent
		MOVLW	_ConfirmToneCountCN
		MOVWF	ToneCountCN
		MOVLW	1
		MOVWF	TimeoutG
		CLRF	TimeoutH
		CLRF	TimeoutL
		CALL	ClearElapsedTime
		RETURN
;if hang up then change state here
		MOVLW	_Init		;Go to the beginning
		MOVWF	State
		RETURN

;############## Clear Elapsed Time ###########################
ClearElapsedTime:
		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG
		RETURN

;############## Increment Elapsed Time ###########################
IncElapsedTime:
		INCFSZ	ElapsedTimeL,f
		GOTO	IE0
		INCFSZ	ElapsedTimeH,f
		GOTO	IE0
		INCF	ElapsedTimeG,f
IE0:
		RETURN

;############## Timeout Check ###########################
TimeoutCheck:
;Compare ElapsedTime And specified Time
;Compare highest bytes
		MOVF	TimeoutG,w		;
		SUBWF	ElapsedTimeG,w		;W:=ElapsedTimeG-nn
		BTFSS	STATUS,C
		GOTO	TE_Exit			;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
		BTFSS	STATUS,Z
		GOTO	Timeout			;ElapsedTimeH>SpecifiedTimeH
;Compare higher bytes
		MOVF	TimeoutH,w		;
		SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
		BTFSS	STATUS,C
		GOTO	TE_Exit			;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
		BTFSS	STATUS,Z
		GOTO	Timeout			;ElapsedTimeH>SpecifiedTimeH
CompareL:
;Compare lower bytes
		MOVF	TimeoutL,w		;
		SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
		BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
		GOTO	TE_Exit
;If ElapsedTime>Timeout Value then we're here
Timeout:
		RETLW	0			; Timeout has been reached
TE_Exit:
		RETLW	1			; Timeout hasn't been reached
		RETURN

;################## LCD ######################
; 5-bit mode for HT1616 LCD

LCD_DisplayBuff:	
;Check for timeout (Display is updated only when timeout expired)		
		INCF	LCD_TimerL,1
		BTFSS	STATUS,Z
		GOTO	Ret_LCD_Disp
		INCF	LCD_TimerH,1
		BTFSS	STATUS,Z
		GOTO	Ret_LCD_Disp
		INCF	LCD_TimerG,1
		MOVLW	.5		;Number of seconds (appx)
		SUBWF	LCD_TimerG,w	;C=0 if (-)
		BTFSS	STATUS,Z
		GOTO	Ret_LCD_Disp
	
;Clear LCD timer
		CLRF	LCD_TimerL
		CLRF	LCD_TimerH
		CLRF	LCD_TimerG
	MOVLW	3
	MOVWF	LCD_tmp
	CALL	LCD_DisplayDigit
	RETURN		
		CLRF	LCD_DigitsCounter
		MOVLW	LCD_DataBuf
		MOVWF	FSR
		MOVF	LCD_DigitsCounter,w
		ADDWF	FSR,f

LCD_NextDigit:
		MOVF	INDF,w		;W:=[FSR]
		MOVWF	LCD_tmp
		CALL	LCD_DisplayDigit
		INCF	FSR,f
		INCF	LCD_DigitsCounter,1
		SUBLW	.12
		BTFSC	STATUS,C	;C=0 if (-)
		GOTO	LCD_NextDigit		

Ret_LCD_Disp:		
		RETURN

;Display current digit (displayed on the left; all other are shifted to the right)
LCD_DisplayDigit:
		MOVF	LCD_tmp,w
		SUBLW	0Fh			;W:=0Fh-nn
		BTFSS	STATUS,C
		GOTO	LCDerror		;C=0 if (-)
		MOVF	LCD_tmp,w
LCDok1:
		MOVWF	Offset
		CALL	LCD1
		MOVWF	LCD_tmp
		CALL	LCD_OutDigit
		RETURN	
LCDerror:	MOVLW	.10
		GOTO	LCDok1
LCD1:
		MOVLW	LOW LCD_Table1		;
		ADDWF	Offset,1		; Offset is [00..10h]
		MOVLW	HIGH LCD_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLAH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
LCD_Table1:
		RETLW	B'00001010'		;0	00
		RETLW	B'00000001'		;1	01
		RETLW	B'00000010'		;2	02
		RETLW	B'00000011'		;3	03
		RETLW	B'00000100'		;4	04
		RETLW	B'00000101'		;5	05
		RETLW	B'00000110'		;6	06
		RETLW	B'00000111'		;7	07
		RETLW	B'00001000'		;8	08
		RETLW	B'00001001'		;9	09
		RETLW	B'00010000'		;A	0A
		RETLW	B'00010001'		;b	0B
		RETLW	B'00010100'		;E	0C
		RETLW	B'00000000'		;' '	0D
		RETLW	B'00001111'		;'-'	0E
		RETLW	B'00001111'		;'-'	0F
		RETLW	B'00011100'		;'U'	10
;#####################################################	
		

LCD_OutDigit:
		RLF	LCD_tmp,f
		RLF	LCD_tmp,f
		RLF	LCD_tmp,f
OutDigit_:
		CALL	RiseDat
		CALL	RiseClk
		RLF	LCD_tmp,1
		BTFSS	STATUS,C
		 CALL	DownDat
		CALL	DownClk
		CALL	RiseDat
		CALL	RiseClk
		RLF	LCD_tmp,1
		BTFSS	STATUS,C
		 CALL	DownDat
		CALL	DownClk
		CALL	RiseDat
		CALL	RiseClk
		RLF	LCD_tmp,1
		BTFSS	STATUS,C
		 CALL	DownDat
		CALL	DownClk
		CALL	RiseDat
		CALL	RiseClk
		RLF	LCD_tmp,1
		BTFSS	STATUS,C
		 CALL	DownDat
		CALL	DownClk
		CALL	RiseDat
		CALL	RiseClk
		RLF	LCD_tmp,1
		BTFSS	STATUS,C
		 CALL	DownDat
		CALL	DownClk

		CALL	DownDat
		RETURN

RiseDat:	BSF	Port_B, LCD_Dat
		CALL	LCD_SyncDelay
		RETURN

RiseClk:	BSF	Port_B, LCD_Clk
		CALL	LCD_SyncDelay
		RETURN

DownDat		BCF	Port_B, LCD_Dat
		CALL	LCD_SyncDelay
		RETURN

DownClk		BCF	Port_B, LCD_Clk
		CALL	LCD_SyncDelay
		RETURN
LCD_SyncDelay:
		MOVLW	5		;Minimum allowed in 4 (for 8MHz resonator)
		MOVWF	Offset
LCD_Dly:	
		DECFSZ	Offset,1
		GOTO	LCD_Dly
		RETURN

		END
