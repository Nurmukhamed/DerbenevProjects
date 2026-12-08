; IR_Grab
;Date: 07-Oct-1998 00:00 Rev. A
;----- Project 'Infrared remote control devices pulses grabber' -----
; F=8MHz
; Notes:
; serial communications (transfers to/from PC) work fine.

	TITLE	"Project 'INFRARED Remote Control Grabber'"
	LIST P=16F84

	INCLUDE	"PicReg.equ"
 	INCLUDE	"Ram.asm"
	INCLUDE	"Pins.asm"
	INCLUDE "Const.asm"

_ResetVector	set	00h
_IntVector	set	04h
TRUE	equ	1
FALSE	equ	0

DEBUG_MODE	set	TRUE
	ORG	_ResetVector

	GOTO	Start

	ORG	_IntVector
	goto    Interrupt


;--------------------- Main program ---------------------------------
Start:
;--------- Debug -------------------
 if (DEBUG_MODE)
Test:
	CALL	PowerOnInit
MainCycle:

	CALL	ClearBuffer

	CALL	InitSerialPort
	CALL	GetCommand		; get command from PC

	CALL	GreenLEDon
	CALL	GetSignal
	CALL	GreenLEDoff

	GOTO	MainCycle


;----------- Read incoming Infrared signal and place results into memory --------
GetSignal:
	MOVF	Mode,w
	SUBLW	_DoNothing
	BTFSC	STATUS,Z
	GOTO	ShowData	; transfer 'clean' data

	MOVLW	DataBuf+3+1	; reserve space for reply parameters
	MOVWF	FSR

WaitForData:
	BTFSC	Port_B,_InfraRedData
	GOTO	WaitForData

CollectionNotFinished:
	BCF	Flag,_Overflow
	CALL	CountZeroState
	MOVF	TimeCounterL,w

	BTFSS	Flag,_Overflow
	GOTO	C1
; if overflow
	BTFSS	Flag,_DoEverything
	GOTO	ShowData
	MOVLW	0FFh
	MOVWF	TimeCounterL

C1:
	MOVF	Mode,w
	SUBLW	_RawCodeLow
	BTFSC	STATUS,Z
	CALL	StoreData

	BCF	Flag,_Overflow
	CALL	CountHighState
	MOVF	TimeCounterL,w

	BTFSS	Flag,_Overflow
	GOTO	C2
; if overflow
	BTFSS	Flag,_DoEverything
	GOTO	ShowData
	MOVLW	0FFh
	MOVWF	TimeCounterL

C2:
	MOVF	Mode,w
	SUBLW	_RawCodeHigh
	BTFSC	STATUS,Z
	CALL	StoreData
	GOTO	Continue

Continue:
	MOVF	FSR,w
	SUBLW	DataBufEnd+1
	BTFSC	STATUS,C
	GOTO	CollectionNotFinished

ShowData:
	MOVLW	DataBuf
	MOVWF	FSR
NotFinished:
	MOVF	INDF0,w
	CALL	RS232_PutChar1
	INCF	FSR,f
	MOVF	FSR,w
	SUBLW	DataBufEnd+1
	BTFSS	STATUS,Z
	GOTO	NotFinished
	RETURN

;-------------- Get a command from PC ---------------
GetCommand:
WaitForFirstByte:
	btfsc   _txmtProgress		;
	GOTO	$-1
	btfsc   _rcvOver                ; _rcvOver Gets Cleared when a Byte Is Received (in RxReg)
	GOTO	$-1
	call    GetChar                 ; wait for a byte reception
	btfsc   _rcvOver                ; _rcvOver Gets Cleared when a Byte Is Received (in RxReg)
	GOTO	$-1
	BTFSC	_FrameErr
	GOTO	RxError
	MOVF	RxReg,w
	MOVWF	DataBuf+0	; First received byte

WaitForSecondByte:
	btfsc   _txmtProgress		;
	GOTO	$-1
	btfsc   _rcvOver                ; _rcvOver Gets Cleared when a Byte Is Received (in RxReg)
	GOTO	$-1
	call    GetChar                 ; wait for a byte reception
	btfsc   _rcvOver                ; _rcvOver Gets Cleared when a Byte Is Received (in RxReg)
	GOTO	$-1
	BTFSC	_FrameErr
	GOTO	RxError
	MOVF	RxReg,w
	MOVWF	DataBuf+1	; Second received byte

	btfsc   _txmtProgress		;
	GOTO	$-1
	btfsc   _rcvOver                ; _rcvOver Gets Cleared when a Byte Is Received (in RxReg)
	GOTO	$-1
	call    GetChar                 ; wait for a byte reception
	btfsc   _rcvOver                ; _rcvOver Gets Cleared when a Byte Is Received (in RxReg)
	GOTO	$-1
	BTFSC	_FrameErr
	GOTO	RxError

	MOVF	RxReg,w
	MOVWF	DelayValue	
	MOVWF	DataBuf+2	; Third received byte

	btfsc   _txmtProgress		;
	GOTO	$-1
	btfsc   _rcvOver                ; _rcvOver Gets Cleared when a Byte Is Received (in RxReg)
	GOTO	$-1
	call    GetChar                 ; wait for a byte reception
	btfsc   _rcvOver                ; _rcvOver Gets Cleared when a Byte Is Received (in RxReg)
	GOTO	$-1
	BTFSC	_FrameErr
	GOTO	RxError

	MOVF	RxReg,w
	MOVWF	SkipValue	; Fourth received byte
	MOVWF	DataBuf+3	; Third received byte

; check for command
	MOVF	DataBuf+0,w
	SUBLW	'U'
	BTFSC	STATUS,Z
	GOTO	Check1Passed
	MOVF	DataBuf+0,w
	SUBLW	'E'
	BTFSC	STATUS,Z
	GOTO	Check1APassed
	MOVLW	_DoNothing
	MOVWF	Mode
	GOTO	GetCommandRet
Check1APassed:
	BSF	Flag,_DoEverything
	GOTO	CHK1
RxError:
	CALL	GreenLEDon
	MOVLW	.255
	MOVWF	DelayValue
	CALL	Dly
	CALL	GreenLEDoff
	GOTO	WaitForFirstByte
Check1Passed:
	BCF	Flag,_DoEverything
CHK1:
	MOVF	DataBuf+1,w
	SUBLW	'L'
	BTFSS	STATUS,Z
	GOTO	NotD
	MOVLW	_RawCodeLow
	MOVWF	Mode
	GOTO	Check2Passed
NotD:
	MOVF	DataBuf+1,w
	SUBLW	'H'
	BTFSS	STATUS,Z
	GOTO	NotU
	MOVLW	_RawCodeHigh
	MOVWF	Mode
	GOTO	Check2Passed
NotU:
	MOVLW	_DoNothing
	MOVWF	Mode
	GOTO	GetCommandRet
Check2Passed:

GetCommandRet:
	RETURN

CountZeroState:
	CALL	ResetCounter
WaitForData0:
	BTFSC	Port_B,_InfraRedData
	GOTO	WaitForData1x
	CALL	IncCounter
	GOTO	WaitForData0
WaitForData1x:
	RETURN

CountHighState:
	CALL	ResetCounter
WaitForData0H:
	BTFSS	Port_B,_InfraRedData
	GOTO	WaitForData1Hx
	CALL	IncCounter
	GOTO	WaitForData0H
WaitForData1Hx:
	RETURN

ResetCounter:
	CLRF	TimeCounterH
	CLRF	TimeCounterL
	RETURN

IncCounter:
	CALL	Dly
	INCF	TimeCounterL,f
	BTFSS	STATUS,Z
	RETURN
;	INCF	TimeCounterH,f
;	BTFSS	STATUS,Z
;	RETURN
	BSF	Flag,_Overflow
	RETURN	

Dly:
	MOVF	DelayValue,w	;	MOVLW	.8
	MOVWF	Dly_temp
Dl:
	DECF	Dly_temp,f
	BTFSS	STATUS,Z
	GOTO	Dl
	RETURN

;--------------------- Clear Data Area ---------------------
ClearBuffer:
	MOVLW	DataBuf
	MOVWF	FSR
Clrb0:
	MOVLW	0feh
	MOVWF	INDF0
	INCF	FSR,f
	MOVF	FSR,w
	SUBLW	DataBufEnd+1
	BTFSS	STATUS,Z
	GOTO	Clrb0
	RETURN

StoreData:
;	MOVF	TimeCounterH,w
;	MOVWF	INDF0
;	INCF	FSR,f
	MOVF	SkipValue,w
	BTFSC	STATUS,Z
	GOTO	DoStoreData
	DECF	SkipValue,f
	RETURN
DoStoreData:
	MOVF	TimeCounterL,w
	MOVWF	INDF0
	INCF	FSR,f
	RETURN

;-------- End of debug section -------
 endif
	CALL	PowerOnInit
;	CALL	SelfTest

Begin:
	CALL	GreenLEDtoggle

	GOTO	Begin



;----------------- Initialization on power-on -------------------
PowerOnInit:
;Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

;Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B0
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	RAMportA
		CLRF	RAMportB
		BSF	RAMportB,_TX	; init TX
		CALL	UpdatePortA
		CALL	UpdatePortB
		RETURN

;--------------------------------------------------------------------		
RedLEDon:
		BSF	RAMportB,_RedLEDon	; light red LED on
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------------
RedLEDoff:
		BCF	RAMportB,_RedLEDon	; light red LED off
		CALL	UpdatePortB
		RETURN

;--------------------------------------------------------------------		
GreenLEDon:
		BSF	RAMportB,_GreenLEDon	; green LED on
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------------
GreenLEDoff:
		BCF	RAMportB,_GreenLEDon	; green LED off
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------------
GreenLEDtoggle:
		BTFSS	RAMportB,_GreenLEDon
		GOTO	GreenLEDset
		CALL	GreenLEDoff
		GOTO	GLT1
GreenLEDset:
		CALL	GreenLEDon
GLT1:
		RETURN


;-------------- Update port A using memory mirror copy ------------
UpdatePortA:
		MOVWF	RAMportTemp
		MOVF	RAMportA,w
		MOVWF	Port_A
		MOVF	RAMportTemp,w
		RETURN

;-------------- Update port B using memory mirror copy ------------
UpdatePortB:
		MOVWF	RAMportTemp
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVF	RAMportTemp,w
		RETURN

;-----------------------------------------------------------------------------
; Serial data format:
;  01234567
; 0xxxxxxxx1
; 0-Start bit (log 0=+12V)
; 1-Stop bit (log 1=-12V)

;----------------------------- Serial port routines --------------------------
;- Derived from AN555 
;	TITLE           "RS232 Communications : Half Duplex : PIC16C8x"
;	SUBTITLE        "Software Implementation : Interrupt Driven"
;  Description :
;               Half Duplex RS-232 Mode Is implemented in Software.
;               Both Reception & Transmission are Interrupt driven
;               Only 1 peripheral (RTCC) used for both transmission & reception
;               RTCC is used for both timing generation (for bit transmission & bit polling)
;               and Start Bit Detection in reception mode.
;               This is explained in more detail in the Interrupt Subroutine.
;               Programmable Baud Rate (speed depnding on Input Clock Freq.), programmable
;               #of bits, Parity enable/disable, odd/even parity is implemented.
;                       Parity & Framing errors are detected on Reception
;
;                               RS-232 Parameters
;
;The RS-232 Parameters are defined as shown below:
;
;               _ClkIn          :       Input Clock Frequency of the processor
;                                       (NOTE : RC Clock Mode Is Not Suggested due to wide variations)
;               _BaudRate       :       Desired Baud Rate. Any valid value can be used.
;                                       The highest Baud Rate achievable depends on Input Clock Freq.
;                                       300 to 4800 Baud was tested using 4 Mhz Input Clock
;                                       300 to 19200 Baud was tested using 10 Mhz Input Clock
;                                       Higher rates can be obtained using higher Input Clock Frequencies.
;                                       Once the _BaudRate & _ClkIn are specified the program
;                                       automatically selectes all the appropiate timings
;               _DataBits       :       Can specify 1 to 8 Bits.
;               _StopBits       :       Limited to 1 Stop Bit. Must set it to 1.
;               _PARITY_ENABLE  :       Parity Enable Flag. Set it to TRUE or FALSE. If PARITY
;                                       is used, then set it to TRUE, else FALSE. See "_ODD_PARITY" flag
;                                       description below
;               _ODD_PARITY     :       Set it to TRUE or FALSE. If TRUE, then ODD PARITY is used, else
;                                       EVEN Parity Scheme is used.
;                                       This Flag is ignored if _PARITY_ENABLE is set to FALSE.
;                
;
;  Usage :
;               An example is given in the main program on how to Receive & Transmit Data
;               In the example, the processor waits until a command is received. The command is interpreted
;               as the A/D Channel Number of PIC16C71. Upon reception of a command, the desired A/D channel
;               is selected and after A/D conversion, the 8 Bit A/D data is transmitted back to the Host.
;
;                       The RS-232 Control/Status Reg's bits are explained below :
;
;       "SerialStatus"          : RS-232 Status/Control Register
;
;       Bit 0   :       _txmtProgress   (1 if transmission in progress, 0 if transmission is complete)
;                                       After a byte is transmitted by calling "PutChar" function, the
;                                       user's code can poll this bit to check if transmission is complete.
;                                       This bit is reset after the STOP bit has been transmitted
;       Bit 1   :       _txmtEnable     Set this bit to 1 on initialization to enable transmission.
;                                       This bit can be used to Abort a transmission while the transmitter
;                                       is in progress (i.e when _txmtProgress = 1)
;       Bit 2   :       _rcvProgress    Indicates that the receiver is in middle of reception.It is reset when
;                                       a byte is received.
;       Bit 3   :       _rcvOver        This bit indicates the completion of Reception of a Byte. The user's
;                                       code can poll this bit after calling "GetChar" function. Once "GetChar"
;                                       function is called, this bit is 1 and is set to 0 after reception of
;                                       a complete byte (parity bit if enabled & stop bit)
;       Bit 4   :       _ParityErr      A 1 indicates Parity Error on Reception (for both even & odd parity) 
;       Bit 5   :       _FrameErr       A 1 indicates Framing Error On Reception
;
;       Bit 6   :       _unused_        Unimplemented Bit
;
;       Bit 7   :       _parityBit      The 9 th bit of transmission or reception (status of PARITY bit
;                                       if parity is enabled)
;
;       To Transmit A Byte Of Data :
;                       1) Make sure _txmtProgress & _rcvOver bits are cleared
;                       2) Load TxReg with data to be transmitted
;                       3) CALL  PutChar function                   
;
;       To Receive A Byte Of Data :
;                       1) Make sure _txmtProgress & _rcvOver bits are cleared
;                       2) CALL GetChar function
;                       3) The received Byte is in TxReg after _rcvOver bit is cleared
;
;
;
;       Program:          RS232.ASM 
;       Revision Date:   
;	                  May 17,1994 Scott Fink    (Rev 2)
;	                        	Corrected 7 bit and parity operation, corrected stop bit generation, corrected
;                       		receive prescaler settings.  Protected against inadvertant WDT reset.
;                         1-16-97      Compatibility with MPASMWIN 1.40

;			July-26-1998	Deleted RTS/CTS functionality

;*********************************************************************************************************
;                               Setup RS-232 Parameters
;*********************************************************************************************************

_ClkIn          equ     .8000000         ; Input Clock Frequency is 4 Mhz
_BaudRate       set     .2400            ; Baud Rate (bits per second) is
; .2400 is maximum for .3580000Hz resonator

_DataBits       set     .8               ; 8 bit data, can be 1 to 8
_StopBits       set     .1               ; 1 Stop Bit, 2 Stop Bits is not implemented

#define _PARITY_ENABLE  FALSE           ; NO Parity
#define _ODD_PARITY     FALSE           ; EVEN Parity, if Parity enabled

;*****************************************************************************************
;				RS-232 Header File
;   PIC16C6X/7X/8X
;*****************************************************************************************

_ClkOut		equ	(_ClkIn >> 2)		; Instruction Cycle Freq = CLKIN/4 
;

_CyclesPerBit	set	(_ClkOut/_BaudRate)
_tempCompute	set	(_CyclesPerBit >> 8)
;
;*****************************************************************************************
;		Auto Generation Of Prescaler & Rtcc Values
;   Computed during Assembly Time
;*****************************************************************************************

;  At first set Default values for RtccPrescale & RtccPreLoad
;
RtccPrescale	set	0
RtccPreLoad	set	_CyclesPerBit
UsePrescale	set	FALSE

 if (_tempCompute >= 1)
RtccPrescale	set	0
RtccPreLoad	set	(_CyclesPerBit >> 1)

UsePrescale	set	TRUE
 endif

 if (_tempCompute >= .2)
RtccPrescale	set	1
RtccPreLoad	set	(_CyclesPerBit >> 2)
 endif

 if (_tempCompute >= .4)
RtccPrescale	set	2
RtccPreLoad	set	(_CyclesPerBit >> 3)
 endif

 if (_tempCompute >= .8)
RtccPrescale	set	3
RtccPreLoad	set	(_CyclesPerBit >> 4)
 endif


 if (_tempCompute >= .16)
RtccPrescale	set	4
RtccPreLoad	set	(_CyclesPerBit >> 5)
 endif


 if (_tempCompute >= .32)
RtccPrescale	set	5
RtccPreLoad	set	(_CyclesPerBit >> 6)
 endif

 
 if (_tempCompute >= .64)
RtccPrescale	set	6
RtccPreLoad	set	(_CyclesPerBit >> 7)
 endif


 if   (_tempCompute >= .128)
RtccPrescale	set	7
RtccPreLoad	set	(_CyclesPerBit >> 8)
 endif

;
     if( (RtccPrescale == 0) && (RtccPreLoad < .60))
		messg	"Warning : Baud Rate May Be Too High For This Input Clock"
     endif
;
; Compute RTCC & Presclaer Values For 1.5 Times the Baud Rate for Start Bit Detection
;

_SBitCycles	set	(_ClkOut/_BaudRate) + ((_ClkOut/2)/_BaudRate)
_tempCompute	set	(_SBitCycles >> 8)

_BIT1_INIT	set	08
SBitPrescale	set	0
SBitRtccLoad	set	_SBitCycles


 if (_tempCompute >= 1)
SBitPrescale	set	0
SBitRtccLoad	set	(_SBitCycles >> 1)
_BIT1_INIT	set	0
 endif

 if (_tempCompute >= 2)
SBitPrescale	set	1
SBitRtccLoad	set	(_SBitCycles >> 2)
 endif

 if (_tempCompute >= 4)
SBitPrescale	set	2
SBitRtccLoad	set	(_SBitCycles >> 3)
 endif

 if (_tempCompute >= 8)
SBitPrescale	set	3
SBitRtccLoad	set	(_SBitCycles >> 4)
 endif


 if (_tempCompute >= .16)
SBitPrescale	set	4
SBitRtccLoad	set	(_SBitCycles >> 5)
 endif


 if (_tempCompute >= .32)
SBitPrescale	set	5
SBitRtccLoad	set	(_SBitCycles >> 6)
 endif


 if (_tempCompute >= .64)
SBitPrescale	set	6
SBitRtccLoad	set	(_SBitCycles >> 7)
 endif


 if   (_tempCompute >= .128)
SBitPrescale	set	7
SBitRtccLoad	set	(_SBitCycles >> 8)
 endif

    

;
;*****************************************************************************************
;
#define	_Cycle_Offset1	.24			;account for interrupt latency, call time

LOAD_RTCC	MACRO	Mode, K, Prescale

    if(UsePrescale == 0 && Mode == 0)
	movlw	-K + _Cycle_Offset1
    else
	movlw	-K + (_Cycle_Offset1 >> (Prescale+1))  ; Re Load RTCC init value + INT Latency Offset
    endif
	movwf	TMR0		; Note that Prescaler is cleared when RTCC is written

		ENDM
;*****************************************************************************************

;***************************************************************************************************

_OPTION_SBIT	set	0x38		; Increment on Ext Clock (falling edge), for START Bit Detect

  if UsePrescale
_OPTION_INIT	set	0x00		; Prescaler is used depending on Input Clock & Baud Rate
  else
_OPTION_INIT	set	0x0F
  endif

;*********************************************************************************************************
;                               RS-232 Routines
;;*********************************************************************************************************
;                               Interrupt Service Routine
;
; Only RTCC Inturrupt Is used. RTCC Inturrupt is used as timing for Serial Port Receive & Transmit
; Since RS-232 is implemented only as a Half Duplex System, The RTCC is shared by both Receive &
; Transmit Modules.
;       Transmission :
;                       RTCC is setup for Internal Clock increments and interrupt is generated when
;                       RTCC overflows. Prescaler is assigned, depending on The INPUT CLOCK & the
;                       desired BAUD RATE.
;       Reception :
;                       When put in receive mode, RTCC is setup for external clock mode (FALLING EDGE)
;                       and preloaded with 0xFF. When a Falling Edge is detected on RTCC Pin, RTCC 
;                       rolls over and an Interrupt is generated (thus Start Bit Detect). Once the start
;                       bit is detected, RTCC is changed to INTERNAL CLOCK mode and RTCC is preloaded
;                       with a certain value for regular timing interrupts to Poll RTCC Pin (i.e RX pin). 
;
;*********************************************************************************************************

Interrupt:
	btfss   INTCON,RTI_Flag
	retfie                          ; other interrupt, simply return & enable GIE
;
; Save Status On INT : WREG & STATUS Regs
;
	movwf   SaveWReg
	swapf   STATUS,W               ; affects no STATUS bits : Only way OUT to save STATUS Reg ?????
	movwf   SaveStatus
;
	btfsc   _txmtProgress
	goto    _TxmtNextBit            ; Txmt Next Bit
	btfsc   _rcvProgress
	goto    _RcvNextBit             ; Receive Next Bit
	goto    _SBitDetected           ; Must be start Bit     
;
RestoreIntStatus:
	swapf   SaveStatus,W
	movwf   STATUS                 ; restore STATUS Reg
	swapf   SaveWReg, F             ; save WREG
	swapf   SaveWReg,W              ; restore WREG
	bcf     INTCON,RTI_Flag
	retfie
;
;*********************************************************************************************************
;  
;  
;
; Configure TX Pin as output, make sure TX Pin Comes up in high state on Reset
; Configure, RX_Pin (RTCC pin) as Input, which is used to poll data on reception
;
;  Program Memory :     9 locations
;  Cycles         :     10
;*********************************************************************************************************
						
InitSerialPort:
	clrf    SerialStatus
	return
;
;*********************************************************************************************************

;*********************************************************************************************************
;				PutChar Function
;
;	Function to transmit A Byte Of Data
;	Before calling this routine, load the Byte to be transmitted into TxReg
;	Make sure _txmtProgress & _rcvOver bits (in Status Reg) are cleared before
;	calling this routine
;
;  Program Memory :	6 locations (10 locations if PARITY is Used)
;  Cycles	  :	8 (13 if PARITY is Used)
;
;*********************************************************************************************************
RS232_PutChar:
	bsf	_txmtEnable			; enable transmission
	bsf	_txmtProgress

	movlw	_DataBits+1
	movwf	BitCount
	movlw	1
	movwf	ExtraBitCount	

	decf	BitCount,f

	call	_TxmtStartBit
	bsf	INTCON,RTI_En				; Enable RTCC Overflow INT
	retfie					; return with _GIE Bit Set

RS232_PutChar1:
	MOVWF	temp12
	movwf   TxReg
	call    RS232_PutChar
	btfsc   _txmtProgress
	goto    $-1                     ; Loop Until Transmission Over, User Can Perform Other Jobs
	MOVF	temp12,w
	RETURN
;
;*********************************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :   30 locations  (38 locations if PARITY is used)
;  Cycles	  :   15 Worst Case
;
;*********************************************************************************************************

_TxmtNextBit:
	bcf	STATUS,RP0
	LOAD_RTCC  0,RtccPreLoad, RtccPrescale	; Macro to reload RTCC

	movf	BitCount, F			;done with data xmission?
	btfsc	STATUS,Z
	goto	_ParityOrStop			;yes, do parity or stop bit

	decf	BitCount, F
	goto	_NextTxmtBit			;no, send another

_ParityOrStop:
	movf	ExtraBitCount,f			;check if sending stop bit
	btfsc	STATUS,Z
	goto	DoneTxmt
	decf 	ExtraBitCount,f

_StopBit:
	bsf	RAMportB,_TX				; STOP Bit is High
	CALL	UpdatePortB
	goto	RestoreIntStatus
;	goto	DoneTxmt

_NextTxmtBit:
	bsf	STATUS,C
	rrf	TxReg, F
	btfss	STATUS,C
        bcf	RAMportB,_TX
	CALL	UpdatePortB
	btfsc	STATUS,C
	bsf	RAMportB,_TX
	CALL	UpdatePortB

	btfss	_txmtEnable
	bsf	INTCON,RTI_En				; disable further interrupts, Transmission Aborted

	goto	RestoreIntStatus

DoneTxmt
	bsf	RAMportB,_TX				;STOP Bit is High
	CALL	UpdatePortB
	bcf	INTCON,RTI_En				;disable further interrupts
	bcf	_txmtProgress			;indicates end of xmission
	goto	RestoreIntStatus
;
;*********************************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :	9 locations
;  Cycles	  :	10
;
;*********************************************************************************************************
_TxmtStartBit:
	bcf	STATUS,RP0
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
	movlw	(_OPTION_INIT | RtccPrescale)
	movwf	OPTIONREG				; Set Option Reg Located In Page 1
	bcf	STATUS,RP0				; make sure to select Page 0
	bcf	RAMportB,_TX				; Send Start Bit
	CALL	UpdatePortB
	movlw	-RtccPreLoad			; Prepare for Timing Interrupt
	movwf	TMR0
	bcf	INTCON,RTI_Flag
	return

;*****************************************************************************************
;			GetChar Function
;  Receives a Byte Of Data
;		When reception is complete, _rcvOver Bit is cleared
;		The received data is in RxReg
;
;  Program Memory :	15 locations (17 locations if PARITY is used)
;  Cycles	  :	16 (18 if PARITY is USED)
;
;*****************************************************************************************
GetChar:
	bcf	STATUS,RP0
	bsf	_rcvOver		; Enable Reception, this bit gets reset on Byte Rcv Complete

	movlw	_DataBits+1
	movwf	BitCount
	movlw	1
	movwf	ExtraBitCount	

        clrf	RxReg
	bcf	_FrameErr
        bcf	_ParityErr	     ; Init Parity & Framing Errors
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
        movlw	_OPTION_SBIT	     ; Inc On Ext Clk Falling Edge
	movwf	OPTIONREG		     ; Set Option Reg Located In Page 1
	bcf	STATUS,RP0		     ; make sure to select Page 0
	movlw	0xFF
	movwf	TMR0		     ; A Start Bit will roll over RTCC & Gen INT
	bcf	INTCON,RTI_Flag
	bsf	INTCON,RTI_En		     ; Enable RTCC Interrupt
	retfie			     ; Enable Global Interrupt

;*****************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :	14 locations
;  Cycles	  :	12 (worst case)
;
;*****************************************************************************************
_SBitDetected:
	bcf	STATUS,RP0
	btfsc	RX_Pin				; Make sure Start Bit Interrupt is not a Glitch
	goto	_FalseStartBit			; False Start Bit	
	bsf	_rcvProgress
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
	movlw	(_BIT1_INIT | SBitPrescale)	; Switch Back to INT Clock
	movwf	OPTIONREG				; Set Option Reg Located In Page 1
	bcf	STATUS,RP0				; make sure to select Page 0
	LOAD_RTCC  1,(SBitRtccLoad), SBitPrescale
	goto	RestoreIntStatus

_FalseStartBit:
	movlw	0xFF
        movwf	TMR0				; reload RTCC with 0xFF for start bit detection
	goto	RestoreIntStatus

;*****************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :	28 locations ( 43 locations with PARITY enabled)
;  Cycles	  :     24 Worst Case 
;
;*****************************************************************************************
_RcvNextBit:
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
	movlw	(_OPTION_INIT | RtccPrescale)	; Switch Back to INT Clock
	movwf	OPTIONREG				; Set Option Reg Located In Page 1

	bcf	STATUS,RP0
	movf	Port_A,W	; read RX pin immediately into WREG
	movwf	RxTemp
	LOAD_RTCC  0,RtccPreLoad, RtccPrescale	; Macro to reload RTCC
	movf	Port_A,W
	xorwf	RxTemp,W
	andlw	RX_MASK		; mask for only RX PIN (RA4)
	btfsc	STATUS,Z
	goto	_PinSampled	; both samples are same state
_SampleAgain:
	movf	Port_A,W
	movwf	RxTemp		; 2 out of 3 majority sampling done
_PinSampled:
	movf	BitCount,f
	btfsc	STATUS,Z
	goto	_RcvP_Or_S

	decfsz	BitCount, F
	goto	_NextRcvBit

_RcvP_Or_S:
_RcvStopBit:
	btfss	RX
	bsf	_FrameErr		; may be framing Error or Glitch        
	bcf	INTCON,RTI_En			; disable further interrupts
	bcf	_rcvProgress
	bcf	_rcvOver		; Byte Received, Can RCV/TXMT an other Byte

	goto	RestoreIntStatus

_NextRcvBit:
	bcf	STATUS,C
	btfsc	RX			; prepare bit for shift
	bsf	STATUS,C	
	rrf	RxReg, F		; shift in received data	
	goto	RestoreIntStatus

		END

