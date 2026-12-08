; Date: 2005-0227
;------- Project 'PBX2N5PE' -------
; Status: initial

#define CLOCK    D'7372800'
#define    PIC16F648A    1
#define DEBUG    0
#define VERSION_STRING01 'v'
#define VERSION_STRING02 '2'
#define VERSION_STRING03 '0'
#define VERSION_STRING04 '0'
#define VERSION_STRING05 '5'
#define VERSION_STRING06 '-'
#define VERSION_STRING07 '0'
#define VERSION_STRING08 '2'
#define VERSION_STRING09 '2'
#define VERSION_STRING10 '7'
#define VERSION_STRING11 'a'


                        TITLE   "PROJECT"
                        LIST    P=16F648A
#include <p16f648a.inc>        ; processor specific variable definitions
    __CONFIG _CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF

                        INCLUDE    "ram.asm"
                        INCLUDE    "pins.asm"
                        INCLUDE "const.asm"

;--------------------------------------------------------------------
                       ORG    0000h
; Reset vector
ResetVector:
                       CLRF    INTCON
                       GOTO    Start        ; 0001
                       NOP            ; 0002
                       NOP            ; 0003
                       GOTO    IntHandle    ; 0004

;--------------------------------------------------------------------
;#include        "ser_hw628.asm"
#include        "rs232sw.asm"
#include        "terminal.asm"
#include        "timeout.asm"
#include        "delays.asm"

;--------------------------------------------------------------------
Start:
                CALL    PowerOnInit
                CALL    InitSerial      ; SW
                CALL    StartupLED_Flash
                GOTO    MainCycleInit
MainCycleInit:
                CALL    ProcessActLED_Init
; 
                MOVLW   _ActLED_Ready
                MOVWF   ActLED_State
                CALL    ProcessME_Init
MainCycle:
                CLRWDT
; 
                CALL    DetectTerminalActivity ; 16
                BTFSC   STATUS,Z
                CALL    TestMenu  ; TerminalMenu
; main routines
                CALL    ProcessME
                CALL    ProcessActLED
                GOTO    MainCycle

;--------------------------------------------------------------------
; Fixed Timing: 14 cycles (Not incl. CALL)
ProcessME:
                MOVLW   _NumberOfME_ProcessStates
                SUBWF   ME_ProcessState,w      ; W:=State-nn
                BTFSC   STATUS,C
                GOTO    ProcessME_Error  ; C=0 if (-)
                MOVF    ME_ProcessState,w
                MOVWF   Offset

                MOVLW   LOW ME_BranchTable     ;
                ADDWF   Offset,f              ; Offset is [00..10h]
                MOVLW   HIGH ME_BranchTable
                BTFSC   STATUS,C
                ADDLW   1
                MOVWF   PCLATH
                MOVF    Offset,w		
                MOVWF   PCL      ; load computed offset in PCL
ME_BranchTable:
_ME_InitState                   EQU     ($-ME_BranchTable) ; 0x00
                                GOTO    ME_InitState
_ME_CheckConnectionState        EQU     ($-ME_BranchTable) ; 0x01
                                GOTO    ME_CheckConnectionState  ; 1
ME_BranchTableEnd               EQU     $
_NumberOfME_ProcessStates       EQU    ME_BranchTableEnd-ME_BranchTable
ProcessME_Error:		
; System error
                MOVLW  _ME_StateOutOfRangeError ; error code
                GOTO   CriticalErrorReboot

;--------------------------------------------------------------------
ProcessME_Init:
                MOVLW   _ME_InitState
                GOTO    SetME_ProcessState
;--------------------------------------------------------------------
SetME_ProcessState:
                MOVWF   ME_ProcessState
                RETURN
;--------------------------------------------------------------------
ME_InitState:
                RETURN
;--------------------------------------------------------------------
ME_CheckConnectionState:
                RETURN

;--------------------------------------------------------------------
TestMenu:
; activate LED
                CALL    ActLEDon
; show welcome message
                MOVLW   HIGH    WelcomeMessageString
                MOVWF   DataSetAddrH
                MOVLW   LOW WelcomeMessageString
                MOVWF   DataSetAddrL
                MOVLW   _WelcomeMessageStringLength
                MOVWF   DataSetLength

                CALL    DisplayMessage

TestMenu01:
                CALL    GetByteFromTerm
                MOVWF   TempChar
                BTFSC   STATUS,Z
                GOTO    TerminalActivityDetectedFinESC ; exit on timeout /TestMenu01  ; timeout - ignore it
; check ESC - exit
                MOVLW   ESC
                SUBWF   TempChar,w
                BTFSC   STATUS,Z
                GOTO    TerminalActivityDetectedFinESC
; check for '1'
                MOVLW   '1'
                SUBWF   TempChar,w
                BTFSC   STATUS,Z
                CALL    DialtoneGenTest

; check for '2'
                MOVLW   '2'
                SUBWF   TempChar,w
                BTFSC   STATUS,Z
                CALL    DTMF_DetTest

                CALL    T_SendChar
		GOTO	TestMenu01
TerminalActivityDetectedFinESC:
                RETURN
;--------------------------------------------------------------------
DialtoneGenTest:
; 425Hz, T/2~=2168cmd
                CALL   DetectTerminalActivityInit
DialtoneGenTestLoop01:
                MOVLW  D'102'
                MOVWF  DelayVal01
DialtoneGenTestLoop02:
                CALL   DetectTerminalActivity ; 16
                BTFSC  STATUS,Z
                GOTO   DialtoneGenTestFin
                DECFSZ DelayVal01,f
                GOTO   DialtoneGenTestLoop02
                CLRWDT
; toggle sound bit
                MOVLW  (1<<_ToneGen)
                XORWF  RAMportB,f
                CALL   UpdatePortB ; 8
                CLRWDT
                NOP
                GOTO   $+1
                GOTO   $+1
                GOTO   $+1
                GOTO   $+1
                GOTO   $+1
                GOTO   $+1
                GOTO   DialtoneGenTestLoop01
DialtoneGenTestFin:
                RETURN
;--------------------------------------------------------------------
; update flag according to current port state
DetectTerminalActivityInit:
                        BCF     Flag,_TRX_PortStatePrev
                        BTFSC   PORTB,_TRX
                        BSF     Flag,_TRX_PortStatePrev
                        RETURN
;--------------------------------------------------------------------
; out: zero flag is set if data on serial port detected
; Timing: 16
DetectTerminalActivity:
; get current port state
                        BCF     Flag,_TRX_PortState
                        BTFSC   PORTB,_TRX
                        BSF     Flag,_TRX_PortState
; compare with previous state
                        MOVLW   0x00
                        BTFSC   Flag,_TRX_PortState
                        XORLW   0xFF
                        BTFSC   Flag,_TRX_PortStatePrev
                        XORLW   0xFF
                        BTFSS   STATUS,Z
                        GOTO    TerminalActivityDetected
                        NOP
                        BCF     STATUS,Z
                        RETLW   0xFF
TerminalActivityDetected:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
DTMF_DetTest:
                        CALL    DetectTerminalActivityInit
DTMF_DetTestLoop:
                        CLRWDT
; exit on any key pressed
                        CALL    DetectTerminalActivity
                        BTFSC   STATUS,Z
                        GOTO    DTMF_DetTestFin
                        CALL    CheckDTMF_PresenseL
                        BTFSS   STATUS,Z
                        GOTO    DTMF_DetTestLoop
                        CALL    GetDTMF_w
                        CALL    ConvertDialDigitToChar
                        CALL    T_SendChar
                        GOTO    DTMF_DetTestLoop
DTMF_DetTestFin:
; read "pressed button"
                        CALL   GetByteFromTerm
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if DTMF tone detected (for minimum required duration)
_DTMF_MinimumTimeout    EQU     D'2000'*D'7'/D'11'
CheckDTMF_PresenseL:
                        MOVLW   HIGH    _DTMF_MinimumTimeout
                        MOVWF   DropoutTimeH
                        MOVLW   LOW     _DTMF_MinimumTimeout
                        MOVWF   DropoutTimeL
CheckDTMF_Presense01:
                        CLRWDT
                        BTFSS   PORTB,_DTMF_EST
                        GOTO    CheckDTMF_PresenseRetNone

                        DECF    DropoutTimeL,f
                        INCF    DropoutTimeL,w
                        BTFSC   STATUS,Z
                        DECF    DropoutTimeH,f
; check for 0xFFFF
                        INCF    DropoutTimeL,w
                        BTFSS   STATUS,Z
                        GOTO    CheckDTMF_Presense01
                        INCF    DropoutTimeH,w
                        BTFSS   STATUS,Z
                        GOTO    CheckDTMF_Presense01
; timeout
CheckDTMF_PresenseRetOk:
                        BSF     STATUS,Z
                        RETLW   0x00    ; success
CheckDTMF_PresenseRetNone:
                        BCF     STATUS,Z
                        RETLW   0xFF   ; not detected

;--------------------------------------------------------------------
; in:  W=0x01..0x09, 0x0A (for'0'), 0x0B (for '*'), 0x0C (for ('#')
; out: W='1'..'9','0'
;      W=0x00 (zero flag is set if out of range error)
; used RAM: temp
; Status: OK
ConvertDialDigitToChar:
                        MOVWF   temp
; check for * and #
                        MOVLW   0x0B
                        SUBWF   temp,w
                        BTFSC   STATUS,Z
                        GOTO    ConvertDialDigitToCharOkB
                        MOVLW   0x0C
                        SUBWF   temp,w
                        BTFSC   STATUS,Z
                        GOTO    ConvertDialDigitToCharOkC
; range check
                        SUBLW   0x01-1
                        BTFSC   STATUS,C
                        GOTO    ConvertDialDigitToCharErr

                        MOVF    temp,w
                        SUBLW   0x0A
                        BTFSS   STATUS,C
                        GOTO    ConvertDialDigitToCharErr
; range check completed OK
                        MOVLW   0x0A            ; replace zero (0xA) with 0x0
                        SUBWF   temp,w
                        BTFSC   STATUS,Z
                        CLRF    temp            ;
; convert digits of the number to chars
                        MOVLW   '0'
                        ADDWF   temp,w
                        GOTO    ConvertDialDigitToCharRet
ConvertDialDigitToCharOkB:
                        MOVLW   '*'
                        GOTO    ConvertDialDigitToCharRet
ConvertDialDigitToCharOkC:
                        MOVLW   '#'
                        GOTO    ConvertDialDigitToCharRet
ConvertDialDigitToCharErr:
                        BSF     STATUS,Z
                        RETLW   0x00           ; return 0x00
ConvertDialDigitToCharRet:
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; out: W=gigit ('1'=0x01,.. '9'=0x09,'0'=0x0A,'*'=0x0B, '#'=0x0C)
; wait until any key pressed
GetDTMF_w:
                        CLRWDT
                        BTFSS   PORTB,_DTMF_EST
                        GOTO    GetDTMF_w           ; nothing detected - wait
; current digit detected - remember it
; tone detected
                        BCF     RAMportA,_DTMF_ACK
                        CALL    UpdatePortA

			MOVLW	0x04
			MOVWF	TempCount	; counter for 4 bits
			CLRF	CurrentDigit
			GOTO	GetDTMF_w00a
GetDTMF_w00:
			BCF	STATUS,C
			RRF	CurrentDigit,f
GetDTMF_w00a:
			BSF	RAMportA,_DTMF_ACK
			CALL	UpdatePortA
			BTFSC	PORTA,_DTMF_SD
			BSF	CurrentDigit,7
			BCF	RAMportA,_DTMF_ACK
			CALL	UpdatePortA
			DECFSZ	TempCount,f
			GOTO	GetDTMF_w00
			SWAPF	CurrentDigit,f
; now we've got DTMF digit in CurrentDigit

; wait till current digit finished
; Loss of _StD should not be less than 40ms for proper interdigits interval
_DTMF_DropoutTimeout	EQU	D'3636'*2*D'7'/D'11'
GetDTMF_w01a:
			MOVLW	HIGH	_DTMF_DropoutTimeout
			MOVWF	DropoutTimeH
			MOVLW	LOW	_DTMF_DropoutTimeout
			MOVWF	DropoutTimeL
GetDTMF_w01:
			CLRWDT
			BTFSC	PORTB,_DTMF_EST
			GOTO	GetDTMF_w01a

			DECF	DropoutTimeL,f
			INCF	DropoutTimeL,w
			BTFSC	STATUS,Z
			DECF	DropoutTimeH,f
; check for 0xFFFF
			INCF	DropoutTimeL,w
			BTFSS	STATUS,Z
			GOTO	GetDTMF_w01
			INCF	DropoutTimeH,w
			BTFSS	STATUS,Z
			GOTO	GetDTMF_w01
; timeout
GetDTMF_w02:
; got required interval
			MOVF	CurrentDigit,w
; prepare for the next digit
; return current
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
ReturnOne:
                BCF     STATUS,Z
                RETLW   0xFF
;--------------------------------------------------------------------
ReturnZero:
                BSF     STATUS,Z
                RETLW   0x00
;--------------------------------------------------------------------
IntHandle:
                CLRF    INTCON
                RETFIE

;--------------------------------------------------------------------
; Timing: 11 commands
ActLEDon:
                BSF    RAMportB,_ActLED	; 1
                GOTO    UpdatePortB     ; 8

;--------------------------------------------------------------------
; Timing: 11 commands
ActLEDoff:
                BCF     RAMportB,_ActLED        ; 1
                GOTO    UpdatePortB             ; 8

;--------------------------------------------------------------------
;----------- Update PORTA based on memory mirror cell ---------------
; Timing: 8
UpdatePortA:
                MOVWF   KeepW
                MOVF    RAMportA,w
                MOVWF   PORTA
                MOVF    KeepW,w
                RETURN

;--------------------------------------------------------------------
;----------- Update PORTB based on memory mirror cell ---------------
UpdatePortB:
                MOVWF   KeepW
                MOVF    RAMportB,w
                MOVWF   PORTB
                MOVF    KeepW,w
                RETURN

;--------------------------------------------------------------------
StartupLED_Flash:
                MOVLW   D'5'
                MOVWF   ByteCounter
StartupLED_Flash01:
                CALL    ActLEDon
                CALL    Delay100ms
                CALL    ActLEDoff
                CALL    Delay100ms
                DECFSZ  ByteCounter,f
                GOTO    StartupLED_Flash01
                RETURN

;--------------------------------------------------------------------
ProcessActLED_Init:
			CALL	ActLEDoff
			MOVLW	_ActLED_Off
			MOVWF	ActLED_State
			ADDLW	0xFF
			MOVWF	ActLED_StatePrev
			CALL	SetActLED_OnTimeout
			GOTO	ClearActLED_ElapsedTime
;			RETURN
;--------------------------------------------------------------------
ProcessActLED:
			MOVF	ActLED_StatePrev,w
			SUBWF	ActLED_State,w
			BTFSS	STATUS,Z
			GOTO	UpdateActLED_01

			CALL	IncActLED_ElapsedTime
			CALL	ActLED_TimeoutCheck
			BTFSC	STATUS,Z
			GOTO	ToggleActLED_T
			RETURN
; force immediate update on status change
UpdateActLED_01:
			MOVF	ActLED_State,w
			MOVWF	ActLED_StatePrev
; reset LED on state change
			CALL	ActLEDoff
;--------------------------------------------------------------------
ToggleActLED_T:
			CALL	ClearActLED_ElapsedTime

			BTFSS	RAMportB,_ActLED
			GOTO	ToggleActLED_T1
			CALL	SetActLED_OffTimeout
		CALL	ActLEDoff
			RETURN
ToggleActLED_T1:
			CALL	SetActLED_OnTimeout
		CALL	ActLEDon
			RETURN
;--------------------------------------------------------------------
SetActLED_OffTimeout:
; Sets timing value depending on ActLED_State
; check ActLED_State range
			MOVLW	_MaxActLED_State
			SUBWF	ActLED_State,w
			BTFSC	STATUS,C
			GOTO	SetActLED_OffTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	ActLED_OFF_Table
			MOVWF	MyPCLATH
; *3
		MOVF	ActLED_State,w
		ADDWF	ActLED_State,w
		ADDWF   ActLED_State,w
		MOVWF	temp1
; calculate jump location
			MOVLW	LOW	ActLED_OFF_Table
			GOTO	SetActLED_OnTimeoutA
SetBATTERY_LED_OffTimeout_Err:
			MOVLW	_ActLED_StateOutOfRangeErr
			GOTO	CriticalErrorReboot
;--------------------------------------------------------------------
; Sets timing value depending on ActLED_State
SetActLED_OnTimeout:
; check BATTERY_LED_State range
			MOVLW	_MaxActLED_State
			SUBWF	ActLED_State,w
			BTFSC	STATUS,C
			GOTO	SetActLED_OnTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	ActLED_ON_Table
			MOVWF	MyPCLATH
; *3
		MOVF	ActLED_State,w
		ADDWF	ActLED_State,w
		ADDWF	ActLED_State,w
		MOVWF	temp1
; calculate jump location
			MOVLW	LOW	ActLED_ON_Table
SetActLED_OnTimeoutA:
			ADDWF	temp1,w
			MOVWF	temp		; PCL
			BTFSC	STATUS,C
			INCF	MyPCLATH,f

			CALL	SetActLED_OnTimeout01
			MOVWF	ActLED_TimeoutL

			INCF	temp,f
			MOVF	temp,w
			BTFSC	STATUS,Z
			INCF	PCLATH,f
			CALL	SetActLED_OnTimeout01
			MOVWF	ActLED_TimeoutH

			INCF	temp,f
			MOVF	temp,w
			BTFSC	STATUS,Z
			INCF	PCLATH,f
			CALL	SetActLED_OnTimeout01
			MOVWF	ActLED_TimeoutG
			RETURN
SetActLED_OffTimeout01:
SetActLED_OnTimeout01:
			MOVF	MyPCLATH,w
			MOVWF	PCLATH
			MOVF	temp,w
			MOVWF	PCL
SetActLED_OnTimeout_Err:
SetActLED_OffTimeout_Err:
			MOVLW	_ActLED_StateOutOfRangeErr
			GOTO	CriticalErrorReboot
			
;--------------------------------------------------------------------
#if DEBUG
_ActLED_Unit100ms	EQU	0x00001
#else
_ActLED_Unit100ms	EQU	0x0100
#endif
; align to the nearest xnn00 address
;			ORG	(($>>8)+1)*D'256'
ActLED_ON_Table:
; 0 = _ActLED_Off
			RETLW	0x01
			RETLW	0x00
			RETLW	0x00
; 1 = _ActLED_ME_NotConnected
			RETLW	LOW	(D'29'*_ActLED_Unit100ms)
			RETLW	HIGH	(D'29'*_ActLED_Unit100ms)
			RETLW	0x00
; 2 = _ActLED_Ready
			RETLW	LOW	(D'01'*_ActLED_Unit100ms)
			RETLW	HIGH	(D'01'*_ActLED_Unit100ms)
			RETLW	0x00
; 3 = _ActLED_WaitForNumber
			RETLW	LOW	(D'05'*_ActLED_Unit100ms)
			RETLW	HIGH	(D'05'*_ActLED_Unit100ms)
			RETLW	0x00
; 4 = _ActLED_Talk
			RETLW	LOW	(D'20'*_ActLED_Unit100ms)
			RETLW	HIGH	(D'20'*_ActLED_Unit100ms)
			RETLW	0x00
; 5 = _ActLED_Busy
			RETLW	LOW	(D'5'*_ActLED_Unit100ms)
			RETLW	HIGH	(D'5'*_ActLED_Unit100ms)
			RETLW	0x00
; 6 = _ActLED_Error
			RETLW	LOW	(D'1'*_ActLED_Unit100ms)
			RETLW	HIGH	(D'1'*_ActLED_Unit100ms)
			RETLW	0x00

;--------------------------------------------------------------------
ActLED_OFF_Table:
; 0
			RETLW	0xFF
			RETLW	0xFF
			RETLW	0xFF
; 1
			RETLW	LOW	(D'01'*_ActLED_Unit100ms)
			RETLW	HIGH	(D'01'*_ActLED_Unit100ms)
			RETLW	0x00
; 2
			RETLW	LOW	(D'29'*_ActLED_Unit100ms)
			RETLW	HIGH	(D'29'*_ActLED_Unit100ms)
			RETLW	0x00
; 3
			RETLW	LOW	(D'15'*_ActLED_Unit100ms)
			RETLW	HIGH	(D'15'*_ActLED_Unit100ms)
			RETLW	0x00
; 4
			RETLW	LOW	(D'20'*_ActLED_Unit100ms)
			RETLW	HIGH	(D'20'*_ActLED_Unit100ms)
			RETLW	0x00
; 5
			RETLW	LOW	(D'05'*_ActLED_Unit100ms)
			RETLW	HIGH	(D'05'*_ActLED_Unit100ms)
			RETLW	0x00
; 6
			RETLW	LOW	(D'01'*_ActLED_Unit100ms)
			RETLW	HIGH	(D'01'*_ActLED_Unit100ms)
			RETLW	0x00

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearActLED_ElapsedTime:
			CLRF	ActLED_ElapsedTimeG
			CLRF	ActLED_ElapsedTimeH
			CLRF	ActLED_ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncActLED_ElapsedTime:
			INCFSZ	ActLED_ElapsedTimeL,f
			GOTO	ActLED_IE0
			INCFSZ	ActLED_ElapsedTimeH,f
			GOTO	IncActLED_ElapsedTimeRet
			INCF	ActLED_ElapsedTimeG,f
			RETURN
ActLED_IE0:
			GOTO	IncActLED_ElapsedTimeRet
IncActLED_ElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
ActLED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	ActLED_TimeoutG,w		;
			SUBWF	ActLED_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,Z
			GOTO	ActLED_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	ActLED_TimeoutH,w		;
			SUBWF	ActLED_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	ActLED_TE_TimeoutL
; Compare lower bytes
			MOVF	ActLED_TimeoutL,W		;
			SUBWF	ActLED_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C
			GOTO	ActLED_TE_Exit
;			NOP
; If ElapsedTime>Timeout Value then we're here
ActLED_Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ActLED_TE_TimeoutG:
			GOTO	ActLED_TE_TimeoutG1
ActLED_TE_TimeoutG1:
			NOP
ActLED_TE_TimeoutL:
			BTFSS	STATUS,C
			GOTO	ActLED_TE_Exit
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ActLED_TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0xFF
;--------------------------------------------------------------------
CriticalErrorReboot:
; show error message
                MOVLW   HIGH CriticalErrorString
                MOVWF   DataSetAddrH
                MOVLW   LOW CriticalErrorString
                MOVWF   DataSetAddrL
                MOVLW   _CriticalErrorStringLength
                MOVWF   DataSetLength

                CALL    DisplayMessage

                GOTO   ResetVector

;--------------------------------------------------------------------
CriticalErrorString:
                        RETLW   CR
                        RETLW   LF
                        RETLW   'C'
                        RETLW   'r'
                        RETLW   'i'
                        RETLW   't'
                        RETLW   'i'
                        RETLW   'c'
                        RETLW   'a'
                        RETLW   'l'
                        RETLW   ' '
                        RETLW   'e'
                        RETLW   'r'
                        RETLW   'r'
                        RETLW   'o'
                        RETLW   'r'
                        RETLW   ':'
                        RETLW   CR
                        RETLW   LF
_CriticalErrorStringLength   EQU     $-CriticalErrorString

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
                BCF    STATUS,RP1
                BCF    STATUS,RP0
#if PIC16F648A
; turn off comparators
                MOVLW    (1<<CM0)|(1<<CM1)|(1<<CM2)
                MOVWF    CMCON
#endif
                CLRF    PORTA        ;
                CLRF    PORTB        ;
; Set Bank 1 (80h -ffh)
                BSF    STATUS,RP0
                MOVLW    _Init_A
                MOVWF    PORTA    ; TRISA        ; Set data direction for PORTA
                MOVLW    _Init_B
                MOVWF    PORTB    ; TRISB        ; Set data direction for PORTB
                BCF    STATUS,RP0

                CLRF    RAMportA
                CLRF    RAMportB
                RETURN
;--------------------------------------------------------------------

                END
