; Date: 2011-0301
;--------- Project 'H_Bee - Bee heater' ---------
;--------------------------------------------------------------------
; Status:

#define CLOCK	D'7372800'
#define	PIC16F628A	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F628A
#include <p16f628a.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF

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
			CLRF	LED_Flags

;			CALL	DS1820_Init
;			BSF	INTCON,GIE
#if 0
; TEST
	MOVLW	0x01
	CALL	GetLED_Digit
	MOVWF	LED_Digit0
	MOVLW	0x02
	CALL	GetLED_Digit
	MOVWF	LED_Digit1
	MOVLW	0x03
	CALL	GetLED_Digit
	MOVWF	LED_Digit2

	CALL	LED_RefreshInit
Loop:
	CLRWDT
	CALL	LED_Refresh
	GOTO	Loop
	
#endif
;		CALL	ActLEDon
;		CALL	Delay1s
;		CALL	ActLEDoff
#if 0
	MOVLW	0x02
	MOVWF	DSMAG
			MOVLW	HIGH	DS1820_TablePlus
			MOVWF	DataSetAddrH
			MOVLW	LOW	DS1820_TablePlus
			MOVWF	DataSetAddrL
; *2 (element size)
			MOVF	DSMAG,w
			ADDWF	DataSetAddrL,f
			BTFSC	STATUS,C
			INCF	DataSetAddrH,f

			MOVF	DSMAG,w
			ADDWF	DataSetAddrL,f
			BTFSC	STATUS,C
			INCF	DataSetAddrH,f
	CALL	GetDataByte
	GOTO	$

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

			CALL	LED_RefreshInit
			CALL	MainProcessInit
;--------------------------------------------------------------------
MainLoop:
			CLRWDT
			CALL	MainProcess
			CALL	LED_Refresh
			GOTO	MainLoop

#if 0
;--------------------------------------------------------------------
ActLEDon:
			BSF	RAMportA,_ActLED
			GOTO	UpdatePortA
;--------------------------------------------------------------------
ActLEDoff:
			BCF	RAMportA,_ActLED
			GOTO	UpdatePortA
#endif
;--------------------------------------------------------------------
UpdatePortA:
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN

;--------------------------------------------------------------------
MainProcess:
                                MOVLW   _NumberOfMainProcessStates
                                SUBWF   MainProcessState,w                      ; W:=State-nn
                                BTFSC   STATUS,C
                                GOTO    MainProcError           ; C=0 if (-)
                                MOVF    MainProcessState,w
                                MOVWF   Offset

                                MOVLW   LOW MainProcessTable            ;
                                ADDWF   Offset,f                ; Offset is [00..10h]
                                MOVLW   HIGH MainProcessTable
                                BTFSC   STATUS,C
                                ADDLW   1
                                MOVWF   PCLATH
                                MOVF    Offset,w                
                                MOVWF   PCL                     ; load computed offset in PCL
MainProcessTable:
_MainInitState                  EQU     ($-MainProcessTable)    ; 0x00
                                GOTO    MainInitState           ; 0
_MainPowerupDelayState          EQU     ($-MainProcessTable)    ; 
                                GOTO    MainPowerupDelayState
_MainGetTemperatureState        EQU     ($-MainProcessTable)    ; 
                                GOTO    MainGetTemperatureState
_MainShowTemperatureState       EQU     ($-MainProcessTable)    ; 
                                GOTO    MainShowTemperatureState
MainProcessTableEnd             EQU     $
_NumberOfMainProcessStates      EQU     MainProcessTableEnd-MainProcessTable
MainProcError:          
; System error
                                MOVLW   _MainProcError  ; error code
                                GOTO    CriticalError

;--------------------------------------------------------------------
MainProcessInit:
                                MOVLW   _MainInitState
                                GOTO    SetMainProcessState
;--------------------------------------------------------------------
SetMainProcessState:
                                MOVWF   MainProcessState
                                RETURN

;--------------------------------------------------------------------
MainInitState:
                                CALL    ClearElapsedTime
                                CALL    SetPowerupTimeout
                                CALL    SetScreenToDash
; change state
                                MOVLW   _MainPowerupDelayState
                                CALL    SetMainProcessState
                                RETURN

;--------------------------------------------------------------------
MainPowerupDelayState:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainPowerupDelayStateRet

	MOVLW	0x01
	CALL	GetLED_Digit
	MOVWF	LED_Digit0
				CALL	ClearElapsedTime
				CALL	SetWaitTemperatureTimeout

; set DS1820 busy flag and initialize DS1820 process
                        CALL    DS1820_Init

				MOVLW	_MainGetTemperatureState
				CALL	SetMainProcessState
MainPowerupDelayStateRet:
				RETURN
;--------------------------------------------------------------------
MainGetTemperatureState:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainGetTemperatureState01
;	MOVLW	0x02
;	CALL	GetLED_Digit
;	MOVWF	LED_Digit0

MainGetTemperatureStateExit:
				CALL	ClearElapsedTime
				CALL	SetShowTemperatureTimeout
				MOVLW	_MainShowTemperatureState
				CALL	SetMainProcessState
				GOTO	MainGetTemperatureStateRet
MainGetTemperatureState01:
; check if DS1820 process finished before timeout
                        CALL    DS1820_StatusCheck
			BTFSC	STATUS,Z
                        GOTO    GetTemperature02fin       ; temperature conversion finished

				GOTO	MainGetTemperatureStateRet
MainGetTemperatureStateRet:
				RETURN
GetTemperature02fin:
                        CALL    DS1820_Stop
; check DS1820 result
                        BTFSS   Flag,_DS1820_TemperatureValid
                        GOTO    GetEnvTemperature02a
; Store temperature value (in Degrees)
; check sign
;;                        MOVF    DSSIGN,f
;;                        BCF     STATUS,C
;;                        BTFSS   STATUS,Z
;;                        BSF     STATUS,C
;;                        RRCF    DSMAG,w
;;                MOVFF   WREG,EnvTemperature

; Display temperature on terminal and place to [FSR1]
;;                        LFSR    FSR1,EnvTemperatureText
;;                        CALL    ConvertTemperatureToText
			
			RRF	DSMAG,w
			MOVF	DSSIGN,F
			BCF	DSMAG,7
			BTFSS	STATUS,Z
			BSF	DSMAG,7
			
			MOVF	DSMAG,w
			CALL	DisplayHexValue
			GOTO	MainGetTemperatureStateExit
GetEnvTemperature02a:
			MOVLW	0x00
			CALL	DisplayHexValue
			GOTO	MainGetTemperatureStateExit
			
;--------------------------------------------------------------------
MainShowTemperatureState:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainGetTemperatureStateRet
;	MOVLW	0x03
;	CALL	GetLED_Digit
;	MOVWF	LED_Digit0
				CALL	ClearElapsedTime
				CALL	SetWaitTemperatureTimeout
				MOVLW	_MainGetTemperatureState
				CALL	SetMainProcessState
MainShowTemperatureStateRet:
				RETURN

;--------------------------------------------------------------------
IntHandle:
; keep W
			MOVWF	W_Temp
			SWAPF 	STATUS,W
			BCF 	STATUS,RP0
; keep STATUS reg
			MOVWF 	STATUS_TEMP
; ISR is here
; check if have TMR1 overflow interrupt enabled
			BSF	STATUS,RP0
			BSF	STATUS,Z
                        BTFSS   PIE1,TMR1IE
			BCF	STATUS,Z
			BCF	STATUS,RP0

                        BTFSS   STATUS,Z	;PIE1,TMR1IE
                        GOTO    IntHandle01
; check if have TMR1 overflow interrupt
                        BTFSS   PIR1,TMR1IF
                        GOTO    IntHandle01
; TMR0 overflow
; disable TMR1 and clear event
#if 0	;DEBUG_NO_DS1820
                MOVLW   _Trap01
                GOTO    CriticalErrorReboot
#else
		BSF	PORTB,_PB_Test
                CALL   DS1820_ProcessHandler
                BCF     PIR1,TMR1IF
		BCF	PORTB,_PB_Test
#endif
IntHandle01:

; restore STATUS
			SWAPF STATUS_TEMP,W
			MOVWF	STATUS
; restore W
			SWAPF	W_Temp,f
			SWAPF	W_Temp,w
			RETFIE

;--------------------------------------------------------------------
#include	"led7seg.asm"
#include	"refresh.asm"
;#include	"delays.asm"
#include	"buttons.asm"
#include	"timeout.asm"

;--------------------------------------------------------------------
DisplayNA:
			RETURN

;--------------------------------------------------------------------
DS1820_ProcessHandler:
			MOVLW	_NumberOfDS1820_ProcStates
			SUBWF	DS1820_ProcessState,w                   ; W:=State-nn
			BTFSC	STATUS,C
			GOTO	DS1820_BranchError              ; C=0 if (-)
                                MOVF    DS1820_ProcessState,w
			MOVWF	Offset

			MOVLW	LOW DS1820_Branch_Table
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH DS1820_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL

_NEXT_CMD_REL		EQU	0x02

DS1820_Branch_Table:
_DS1820_Init                    EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_Init
_DS1820_StartReset              EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_StartReset
_DS1820_StopReset               EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_StopReset
_DS1820_ReadPresense01          EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_ReadPresense01
_DS1820_ReadPresense02          EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_ReadPresense02
_DS1820_StartCmd01              EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_StartCmd01
_DS1820_StartCmd02              EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_StartCmd02
_DS1820_StartCmd02_A            EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_StartCmd02_A
_DS1820_StartCmd02_B            EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_StartCmd02_B
_DS1820_StartCmd02_C            EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_StartCmd02_C
_DS1820_Wait                    EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_Wait
_DS1820_StartCmdRead00          EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_StartCmdRead00
_DS1820_StartCmdRead01          EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_StartCmdRead01
_DS1820_StartCmdRead02          EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_StartCmdRead02
_DS1820_StartReset02            EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_StartReset02
_DS1820_StopReset02             EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_StopReset02
_DS1820_StartCmd03              EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_StartCmd03
_DS1820_StartCmd04              EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_StartCmd04
_DS1820_FinishedOk              EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_FinishedOk
_DS1820_FinishedError           EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_FinishedError
_DS1820_Completed               EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                GOTO    DS1820_Completed
DS1820_BranchTable_End          EQU     $
_NumberOfDS1820_ProcStates      EQU     (DS1820_BranchTable_End-DS1820_Branch_Table)/_NEXT_CMD_REL
DS1820_BranchError:             
                                RETURN
;--------------------------------------------------------------------
DS1820_Init:
; enable peripheral interrupts (including TMR1 interrupt)
				BSF	INTCON,PEIE
                                BCF     Flag,_DS1820_TemperatureValid

                                BSF     AlarmFlags,_BusyOnDS1820        ;
; set clock source to internal
				MOVLW	0x00	; (1<<_TMR1ON)
				MOVWF	T1CON
; Enable Timer0 interrupt
                                BSF     PIR1,TMR1IF

				CALL 	EnableTMR1_IE
; enable interrupts
				BSF	INTCON,GIE
                                CALL   	DS1820_StartReset
                                RETURN
;--------------------------------------------------------------------
EnableTMR1_IE:
				BSF	STATUS,RP0
                                BSF     PIE1,TMR1IE
				BCF	STATUS,RP0
				RETURN
;--------------------------------------------------------------------
DisableTMR1_IE:
				BSF	STATUS,RP0
                                BCF     PIE1,TMR1IE
				BCF	STATUS,RP0
				RETURN

;--------------------------------------------------------------------
; check DS1820 conversion status:
; out: zero flag is set if conversion is finished (with success or failure)
; out: zero flag is clear if conversion is in progress
DS1820_StatusCheck:
                                BCF     STATUS,Z
                                BTFSS   AlarmFlags,_BusyOnDS1820
                                BSF     STATUS,Z
                                RETURN

;--------------------------------------------------------------------
DS1820_StartReset:
                                CLRF    DSMAG
                                CLRF    DSSIGN
; set MASTER LOW
				BSF	STATUS,RP0
                                BCF     DSTRIS,_DS1820
				BCF	STATUS,RP0
                                BCF     DSPORT_OUT,_DS1820
; change state
                                MOVLW   _DS1820_StopReset
                                MOVWF   DS1820_ProcessState
                                CALL    PreloadTMR1_500us
                                RETURN
;--------------------------------------------------------------------
DS1820_StopReset:
; set MASTER HIZ
				BSF	STATUS,RP0
                                BSF     DSTRIS,_DS1820
				BCF	STATUS,RP0
; change state
                                MOVLW   _DS1820_ReadPresense01
                                MOVWF   DS1820_ProcessState
                                GOTO    PreloadTMR1_60us
;                               RETURN
;--------------------------------------------------------------------
DS1820_ReadPresense01:
; read data (should be LOW)
                                BTFSC   DSPORT_IN,_DS1820
                                GOTO    DS1820_ReadPresense01_Err
; change state
                                MOVLW   _DS1820_ReadPresense02
                                MOVWF   DS1820_ProcessState
;                               CALL    PreloadTMR1_500us
                                CALL    PreloadTMR1_720us
                                GOTO     DS1820_ReadPresense01_Ret
; no presense pulse detected
DS1820_ReadPresense01_Err:
;               CALL    BatteryLEDoff
#if 0
                                CALL    PreloadTMR1_NextTry
; start over
                                MOVLW   _DS1820_StartReset
                                MOVWF   DS1820_ProcessState
#else
; set MASTER HIZ
				BSF	STATUS,RP0
                                BSF     DSTRIS,_DS1820
				BCF	STATUS,RP0
; change state
                                MOVLW   _DS1820_FinishedError
                                MOVWF   DS1820_ProcessState
#endif
                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_ReadPresense01_Ret
DS1820_ReadPresense01_Ret:
                                RETURN
;--------------------------------------------------------------------
DS1820_ReadPresense02:
; read data (should be HIGH)
                                BTFSS   DSPORT_IN,_DS1820
                                GOTO    DS1820_ReadPresense02_Err
;
; change state
;               CALL    BatteryLEDon
                                MOVLW   _DS1820_StartCmd01
                                MOVWF   DS1820_ProcessState
; init parameters
                                MOVLW   0xCC                    ; Skip PROM command
                                MOVWF   DS1820_Command
                                MOVLW   0x08
                                MOVWF   DS1820_BitCounter
                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_ReadPresense02_Ret
; no presense pulse detected
DS1820_ReadPresense02_Err:
#if 0
;               CALL    BatteryLEDoff
                                CALL    PreloadTMR1_NextTry
; start over
                                MOVLW   _DS1820_StartReset
                                MOVWF   DS1820_ProcessState
#else
; set MASTER HIZ
				BSF	STATUS,RP0
                                BSF     DSTRIS,_DS1820
				BCF	STATUS,RP0
; change state
                                MOVLW   _DS1820_FinishedError
                                MOVWF   DS1820_ProcessState
#endif
                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_ReadPresense02_Ret
DS1820_ReadPresense02_Ret:
                                RETURN
;--------------------------------------------------------------------
DS1820_StartCmd01:
; set data LOW
                                BCF     DSPORT_OUT,_DS1820
				BSF	STATUS,RP0
                                BCF     DSTRIS,_DS1820
				BCF	STATUS,RP0
                                CALL    DS_SendCurrentBit
				BTFSC	STATUS,Z
                                GOTO    DS1820_StartCmd01_Fin
; continue to process next bits
                                MOVWF   DS1820_BitCounter
;
                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_StartCmd01_Ret
DS1820_StartCmd01_Fin:
; change state
                                MOVLW   _DS1820_StartCmd02
                                MOVWF   DS1820_ProcessState
; init parameters
                                MOVLW   0x44                    ; START CONVERT command
                                MOVWF   DS1820_Command
                                MOVLW   0x08
                                MOVWF   DS1820_BitCounter

                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_StartCmd01_Ret
DS1820_StartCmd01_Ret:
                                RETURN

;--------------------------------------------------------------------
DS1820_StartCmd02:
; set data LOW
                                BCF     DSPORT_OUT,_DS1820
				BSF	STATUS,RP0
                                BCF     DSTRIS,_DS1820
				BCF	STATUS,RP0
                                CALL    DS_SendCurrentBit
				BTFSC	STATUS,Z
                                GOTO    DS1820_StartCmd02_Fin
; continue to process next bits
                                MOVWF   DS1820_BitCounter
;
                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_StartCmd02_Ret
DS1820_StartCmd02_Fin:
; change state
                                MOVLW   _DS1820_StartCmd02_A
                                MOVWF   DS1820_ProcessState
; init parameters
                                CALL    PreloadTMR1_1s_A
                                GOTO    DS1820_StartCmd02_Ret
DS1820_StartCmd02_Ret:
                                RETURN

;--------------------------------------------------------------------
DS1820_StartCmd02_A:
; change state
                                MOVLW   _DS1820_StartCmd02_B
                                MOVWF   DS1820_ProcessState
; init parameters
                                CALL    PreloadTMR1_1s_B
                                GOTO    DS1820_StartCmd02_A_Ret
DS1820_StartCmd02_A_Ret:
                                RETURN
;--------------------------------------------------------------------
DS1820_StartCmd02_B:
; change state
                                MOVLW   _DS1820_StartCmd02_C
                                MOVWF   DS1820_ProcessState
; init parameters
                                CALL    PreloadTMR1_1s_C
                                GOTO    DS1820_StartCmd02_B_Ret
DS1820_StartCmd02_B_Ret:
                                RETURN
;--------------------------------------------------------------------
DS1820_StartCmd02_C:
; change state
                                MOVLW   _DS1820_Wait
                                MOVWF   DS1820_ProcessState
; init parameters
                                CALL    PreloadTMR1_1s_D
                                GOTO    DS1820_StartCmd02_C_Ret
DS1820_StartCmd02_C_Ret:
                                RETURN
;--------------------------------------------------------------------
DS1820_Wait:
; change state
                                MOVLW   _DS1820_StartCmdRead00
                                MOVWF   DS1820_ProcessState
; init parameters
                                MOVLW   0x00
                                MOVWF   DS1820_ReadData
                                MOVLW   0x08
                                MOVWF   DS1820_BitCounter

                                CALL    PreloadTMR1_1000us
                                RETURN
;--------------------------------------------------------------------
DS1820_StartCmdRead00:
; set data LOW
                                BCF     DSPORT_OUT,_DS1820
				BSF	STATUS,RP0
                                BCF     DSTRIS,_DS1820
				BCF	STATUS,RP0
                                CALL    DS_ReadCurrentBit
				BTFSC	STATUS,Z
                                GOTO    DS1820_StartCmdRead00_Fin
; continue to process next bits
                                MOVWF   DS1820_BitCounter
;
                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_StartCmdRead00_Ret
DS1820_StartCmdRead00_Fin:
; got STATUS result
                                MOVF    DS1820_ReadData,w
                                SUBLW   0xFF
				BTFSS	STATUS,Z
                                GOTO    DS1820_StartCmdRead00_NotReady
; DS1820 is READY
; change state
                                MOVLW   _DS1820_StartReset02
                                MOVWF   DS1820_ProcessState

                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_StartCmdRead00_Ret
DS1820_StartCmdRead00_NotReady:
; set MASTER HIZ
				BSF	STATUS,RP0
                                BSF     DSTRIS,_DS1820
				BCF	STATUS,RP0
; change state
                                MOVLW   _DS1820_FinishedError
                                MOVWF   DS1820_ProcessState

                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_StartCmdRead00_Ret
DS1820_StartCmdRead00_Ret:
                                RETURN

;--------------------------------------------------------------------
DS1820_StartReset02:
; set MASTER LOW
				BSF	STATUS,RP0
                                BCF     DSTRIS,_DS1820
				BCF	STATUS,RP0
                                BCF     DSPORT_OUT,_DS1820
; change state
                                MOVLW   _DS1820_StopReset02
                                MOVWF   DS1820_ProcessState
                                CALL    PreloadTMR1_500us
                                RETURN
;--------------------------------------------------------------------
DS1820_StopReset02:
; set MASTER HIZ
				BSF	STATUS,RP0
                                BSF     DSTRIS,_DS1820
				BCF	STATUS,RP0
; change state
                                MOVLW   _DS1820_StartCmd03
                                MOVWF   DS1820_ProcessState
; init parameters
                                MOVLW   0xCC                    ; Skip PROM command
                                MOVWF   DS1820_Command
                                MOVLW   0x08
                                MOVWF   DS1820_BitCounter
;                               CALL    PreloadTMR1_500us
                                CALL    PreloadTMR1_720us
                                RETURN
;--------------------------------------------------------------------
DS1820_StartCmd03:
; set data LOW
                                BCF     DSPORT_OUT,_DS1820
				BSF	STATUS,RP0
                                BCF     DSTRIS,_DS1820
				BCF	STATUS,RP0
                                CALL    DS_SendCurrentBit
				BTFSC	STATUS,Z
                                GOTO    DS1820_StartCmd03_Fin
; continue to process next bits
                                MOVWF   DS1820_BitCounter
;
                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_StartCmd03_Ret
DS1820_StartCmd03_Fin:
; change state
                                MOVLW   _DS1820_StartCmd04
                                MOVWF   DS1820_ProcessState
; init parameters
                                MOVLW   0xBE                    ; READ SCRATCHPAD command
                                MOVWF   DS1820_Command
                                MOVLW   0x08
                                MOVWF   DS1820_BitCounter

                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_StartCmd03_Ret
DS1820_StartCmd03_Ret:
                                RETURN

;--------------------------------------------------------------------
DS1820_StartCmd04:
; set data LOW
                                BCF     DSPORT_OUT,_DS1820
				BSF	STATUS,RP0
                                BCF     DSTRIS,_DS1820
				BCF	STATUS,RP0
                                CALL    DS_SendCurrentBit
				BTFSC	STATUS,Z
                                GOTO    DS1820_StartCmd04_Fin
; continue to process next bits
                                MOVWF   DS1820_BitCounter
;
                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_StartCmd04_Ret
DS1820_StartCmd04_Fin:
; change state
                                MOVLW   _DS1820_StartCmdRead01
                                MOVWF   DS1820_ProcessState
; init parameters
                                MOVLW   0x00
                                MOVWF   DS1820_ReadData
                                MOVLW   0x08
                                MOVWF   DS1820_BitCounter

                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_StartCmd04_Ret
DS1820_StartCmd04_Ret:
                                RETURN

;--------------------------------------------------------------------
DS1820_StartCmdRead01:
; set data LOW
                                BCF     DSPORT_OUT,_DS1820
				BSF	STATUS,RP0
                                BCF     DSTRIS,_DS1820
				BCF	STATUS,RP0
	                CALL    DS_ReadCurrentBit
				BTFSC	STATUS,Z
                                GOTO    DS1820_StartCmdRead01_Fin
; continue to process next bits
                                MOVWF   DS1820_BitCounter
;
                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_StartCmd01_Ret
DS1820_StartCmdRead01_Fin:
; got MAGNITUDE result
                                MOVF    DS1820_ReadData,w
                                MOVWF   DSMAG
; change state
                                MOVLW   _DS1820_StartCmdRead02
                                MOVWF   DS1820_ProcessState
; init parameters
                                MOVLW   0x00
                                MOVWF   DS1820_ReadData
                                MOVLW   0x08
                                MOVWF   DS1820_BitCounter

                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_StartCmdRead01_Ret
DS1820_StartCmdRead01_Ret:
                                RETURN
;--------------------------------------------------------------------
DS1820_StartCmdRead02:
; set data LOW
                                BCF     DSPORT_OUT,_DS1820
				BSF	STATUS,RP0
                                BCF     DSTRIS,_DS1820
				BCF	STATUS,RP0
                                CALL    DS_ReadCurrentBit
				BTFSC	STATUS,Z
                                GOTO    DS1820_StartCmdRead02_Fin
; continue to process next bits
                                MOVWF   DS1820_BitCounter
;
                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_StartCmd02_Ret
DS1820_StartCmdRead02_Fin:
; got DSSIGN result
                                MOVF    DS1820_ReadData,w
                                MOVWF   DSSIGN
; set MASTER HIZ
				BSF	STATUS,RP0
                                BSF     DSTRIS,_DS1820
				BCF	STATUS,RP0
; change state
                                MOVLW   _DS1820_FinishedOk
                                MOVWF   DS1820_ProcessState

                                CALL    PreloadTMR1_1000us
                                GOTO    DS1820_StartCmdRead02_Ret
DS1820_StartCmdRead02_Ret:
                                RETURN

;--------------------------------------------------------------------
DS1820_FinishedOk:
                                BSF     Flag,_DS1820_TemperatureValid
; change state
                                MOVLW   _DS1820_Completed
                                MOVWF   DS1820_ProcessState

                                CALL    PreloadTMR1_1000us
                                RETURN
;--------------------------------------------------------------------
DS1820_FinishedError:
                                BCF     Flag,_DS1820_TemperatureValid
; change state
                                MOVLW   _DS1820_Completed
                                MOVWF   DS1820_ProcessState

                                CALL    PreloadTMR1_1000us
                                RETURN
;--------------------------------------------------------------------
DS1820_Completed:
; set MASTER HIGH
                                BSF     DSPORT_OUT,_DS1820
				BSF	STATUS,RP0
                                BCF     DSTRIS,_DS1820
				BCF	STATUS,RP0
; stop timer0
                                BCF     T1CON,TMR1ON
; Disable Timer0 interrupt
				CALL	DisableTMR1_IE
; set free flag
                                BCF     AlarmFlags,_BusyOnDS1820
; do nothing
                                RETURN
;--------------------------------------------------------------------
DS1820_Stop:
                                CLRF    TMR1L
; stop timer 1
                                BCF     T1CON,TMR1ON
; clear timer
                                CLRF    TMR1L
                                CLRF    TMR1H
; reset timer interrupt flag
                                BCF     PIR1,TMR1IF
; Disable Timer0 interrupt
				CALL	DisableTMR1_IE
; set free flag
                                BCF     AlarmFlags,_BusyOnDS1820
                                RETURN
;--------------------------------------------------------------------
PreloadTMR1_NextTry:
; set TIMER1 to 16-bit mode (int. clock)
				CLRF	T1CON
; Preload Timer1 to 5000us  @ 7.3728MHz 
_TMR1_5000us            EQU     (D'65536'-D'5000'*D'1000'/D'543')
                        MOVLW   HIGH    _TMR1_5000us
                        MOVWF   TMR1H
                        MOVLW   LOW     _TMR1_5000us
                        MOVWF   TMR1L
; start timer 1
                        BSF     T1CON,TMR1ON
                        RETURN

;--------------------------------------------------------------------
PreloadTMR1_60us:
; set TIMER1 to 16-bit mode (int. clock)
			CLRF	T1CON
; Preload Timer1 to 60us @ 7.3728MHz
_TMR1_60us      EQU     (D'65536'-D'60'*D'1000'/D'543')
                MOVLW   HIGH    _TMR1_60us
                MOVWF   TMR1H
                MOVLW   LOW     _TMR1_60us
                MOVWF   TMR1L
; start timer0
                BSF     T1CON,TMR1ON
                RETURN

;--------------------------------------------------------------------
PreloadTMR1_500us:
; set TIMER1 to 16-bit mode (int. clock)
                CLRF   T1CON
; Preload Timer1 to 500us @ 7.3728MHz
_TMR1_500us     EQU     (D'65536'-D'500'*D'1000'/D'543')
                MOVLW   HIGH    _TMR1_500us
                MOVWF   TMR1H
                MOVLW   LOW     _TMR1_500us
                MOVWF   TMR1L
; Start timer0
                BSF     T1CON,TMR1ON
                RETURN
;--------------------------------------------------------------------
PreloadTMR1_720us:
; set TIMER1 to 16-bit mode (int. clock)
                CLRF    T1CON
; Preload Timer0 to 720us @ 7.3728MHz
_TMR1_720us     EQU     (D'65536'-D'720'*D'1000'/D'543')
                MOVLW   HIGH    _TMR1_720us
                MOVWF   TMR1H
                MOVLW   LOW     _TMR1_720us
                MOVWF   TMR1L
; start timer 1
                BSF     T1CON,TMR1ON
                RETURN
;--------------------------------------------------------------------
PreloadTMR1_1000us:
; set TIMER1 to 16-bit mode (int. clock)
                MOVWF   T1CON
; Preload Timer1 to 100us @ 7.3728MHz
_TMR1_1000us    EQU     (D'65536'-D'1000'*D'1000'/D'543')
                MOVLW   HIGH    _TMR1_1000us
                MOVWF   TMR1H
                MOVLW   LOW     _TMR1_1000us
                MOVWF   TMR1L
; start timer 1
                BSF     T1CON,TMR1ON
                RETURN
;--------------------------------------------------------------------
PreloadTMR1_1s_A:
PreloadTMR1_1s_B:
PreloadTMR1_1s_C:
; set TIMER1 to 16-bit mode (int. clock)
                MOVLW   (1<<T1CKPS1)|(1<<T1CKPS0)
                MOVWF   T1CON
; Preload Timer1 to 1s @ 7.3728MHz (in 3 parts)
_TMR1_1s_A_X8   EQU     (D'65536'-D'846354'/D'8'/D'3'*D'1000'/D'543')	; 
                MOVLW   HIGH    _TMR1_1s_A_X8
                MOVWF   TMR1H
                MOVLW   LOW     _TMR1_1s_A_X8
                MOVWF   TMR1L
; start timer 1
                BSF     T1CON,TMR1ON
                RETURN
;--------------------------------------------------------------------
PreloadTMR1_1s_D:
; set TIMER1 to 16-bit mode (int. clock)
                MOVLW   (1<<T1CKPS1)|(1<<T1CKPS0)
                MOVWF   T1CON
; Preload Timer1 to 1s @ 7.3728MHz (in 3 parts)
_TMR1_1s_D_X8   EQU     (D'65536'-D'153646'/D'8'*D'1000'/D'543')	; 
                MOVLW   HIGH    _TMR1_1s_D_X8
                MOVWF   TMR1H
                MOVLW   LOW     _TMR1_1s_D_X8
                MOVWF   TMR1L
; start timer 1
                BSF     T1CON,TMR1ON
                RETURN

;--------------------------------------------------------------------
; in/out: DS1820_Command
; mod: DS1820_DelayValue
DS_SendCurrentBit:
; delay 1us min
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    $+_NEXT_CMD_REL
; check if data=1 then set HIGH
                                RRF     DS1820_Command,f
                                BTFSC   STATUS,C
                                BSF     DSPORT_OUT,_DS1820
; Delay 60us min (111 cmd @ 7.3728MHz)
                                MOVLW   D'22'
                                MOVWF   DS1820_DelayValue
                                CALL    DS1820_DalayRoutine     ;
; set data HIGHZ
				BSF	STATUS,RP0
                                BSF     DSTRIS,_DS1820
				BCF	STATUS,RP0
; check if all bits processed
                                MOVF    DS1820_BitCounter,w
                                ADDLW	0xFF	; ==DECF wreg,f
                                RETURN
;--------------------------------------------------------------------
; Delay n*5+4
; in: DS1820_DelayValue
DS1820_DalayRoutine:
                                CLRWDT
DS1820_DalayRoutine01:
                                NOP
                                NOP
                                DECFSZ  DS1820_DelayValue,f
                                GOTO    DS1820_DalayRoutine01   ; *5
                                RETURN
;--------------------------------------------------------------------
; in/out: DS1820_ReadData
; mod: DS1820_BitCounter
; mod: DS1820_DelayValue
DS_ReadCurrentBit:
; delay 1us min
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    $+_NEXT_CMD_REL
; set HighZ
				BSF	STATUS,RP0
                                BSF     DSTRIS,_DS1820
				BCF	STATUS,RP0
; delay 1us min
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    $+_NEXT_CMD_REL
; Read data
                                BCF     STATUS,C
                                BTFSC   DSPORT_IN,_DS1820
                                BSF     STATUS,C

                                RRF     DS1820_ReadData,f

; Delay 60us min (111 cmd @ 7.3728MHz)
                                MOVLW   D'22'
                                MOVWF   DS1820_DelayValue
                                CALL    DS1820_DalayRoutine
; check if all bits processed
                                MOVF    DS1820_BitCounter,w
                                ADDLW	0xFF	; ==decf wreg,f
                                RETURN

;--------------------------------------------------------------------
DisplayHexValue:
				MOVWF	HexValue
				CALL	GetSym_H
				MOVWF	LED_Digit2
				SWAPF	HexValue,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit1
				MOVF	HexValue,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit0
				RETURN

;--------------------------------------------------------------------
DisableInterrupts:
			BCF	INTCON,GIE
			BTFSC	INTCON,GIE
			GOTO	DisableInterrupts
			RETURN

#if 0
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
			MOVF	Offset,w
			MOVWF	EnvTemperatureI
			
			MOVLW	0x01	; offset
			CALL	GetDataByte
			MOVF	Offset,w
			MOVWF	EnvTemperatureD

; we have valid result

; show temperature (exclude leading zeroes)
			BCF	Flag,_FirstEntry
			SWAPF	EnvTemperatureI,w
			ANDLW	0x0F
			BTFSS	STATUS,Z
			BSF	Flag,_FirstEntry	; not "0"
			
			BTFSS	Flag,_FirstEntry
			GOTO	ConvertTemperatureToTextVP1	; "0"
			CALL	ConvertHexToChar
			MOVWF	INDF
			INCF	FSR,f
ConvertTemperatureToTextVP1:
			MOVF	EnvTemperatureI,w
			ANDLW	0x0F
			BTFSS	STATUS,Z
			GOTO	ConvertTemperatureToTextVP1a
; "00"
			BTFSS	Flag,_FirstEntry
			GOTO	ConvertTemperatureToTextVP2
ConvertTemperatureToTextVP1a:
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
#endif
#if 0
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
#endif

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

			MOVLW	0x00
			MOVWF	RAMportB
			MOVWF	PORTB		;
			RETURN

;--------------------------------------------------------------------
UpdateLatch:
; initial state
                                MOVWF   temp
                                MOVF    RAMportA,w
                                BCF     RAMportA,_LED_SH
				MOVF	RAMportB,w
                                BCF     RAMportB,_LED_ST
                                MOVF    RAMportA,w
                                MOVWF   PORTA
                                MOVF    RAMportB,w
                                MOVWF   PORTB
; 7
                                BCF     RAMportA,_LED_PS
                                BTFSC   temp,7
                                BSF     RAMportA,_LED_PS
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; latch bit 7
                                BSF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
                                BCF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; 6
                                BCF     RAMportA,_LED_PS
                                BTFSC   temp,6
                                BSF     RAMportA,_LED_PS
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; latch bit 6
                                BSF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
                                BCF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; 5
                                BCF     RAMportA,_LED_PS
                                BTFSC   temp,5
                                BSF     RAMportA,_LED_PS
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; latch bit 5
                                BSF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
                                BCF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; 4
                                BCF     RAMportA,_LED_PS
                                BTFSC   temp,4
                                BSF     RAMportA,_LED_PS
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; latch bit 4                   
                                BSF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
                                BCF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; 3
                                BCF     RAMportA,_LED_PS
                                BTFSC   temp,3
                                BSF     RAMportA,_LED_PS
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; latch bit 3
                                BSF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
                                BCF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; 2
                                BCF     RAMportA,_LED_PS
                                BTFSC   temp,2
                                BSF     RAMportA,_LED_PS
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; latch bit 2
                                BSF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
                                BCF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; 1
                                BCF     RAMportA,_LED_PS
                                BTFSC   temp,1
                                BSF     RAMportA,_LED_PS
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; latch bit 1
                                BSF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
                                BCF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; 0                             
                                BCF     RAMportA,_LED_PS
                                BTFSC   temp,0
                                BSF     RAMportA,_LED_PS
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; latch bit 0                   
                                BSF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
                                BCF     RAMportA,_LED_SH
                                MOVF    RAMportA,w
                                MOVWF   PORTA
; latch final value
                                BSF     RAMportB,_LED_ST
                                MOVF    RAMportB,w
                                MOVWF   PORTB
                                BCF     RAMportB,_LED_ST
                                MOVF    RAMportB,w
                                MOVWF   PORTB

                                RETURN

;--------------------------------------------------------------------
SetScreenToDash:
				CALL	GetSym_Minus
				MOVWF	LED_Digit2
				MOVWF	LED_Digit1
				MOVWF	LED_Digit0
				RETURN

;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
			MOVLW	0x0E
			CALL	GetLED_Digit
			MOVWF	LED_Digit2
			SWAPF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_Digit1
			MOVF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_Digit0

; $$$			CALL	PWM_Off
CriticalErrorLoop:
			CLRWDT
			CALL	LED_Refresh
			GOTO	CriticalErrorLoop

;--------------------------------------------------------------------
; get current character from table in program memory
; in: DataSetAddrH, DataSetAddrL
; in: W=Offset
; out: Offset
GetDataByte:
; keep WREG
			MOVWF	Offset

			MOVLW	(GetDataByteP1>>8)
			MOVWF	PCLATH
			CALL	GetDataByteP1
; keep result
			MOVWF	Offset
			MOVLW	($+1)>>8
			MOVWF	PCLATH
			RETURN
#if $>=0x800
	ERROR	"Source has to be modified"
#endif

; PIC16F648A
			ORG	0x500
;--------------------------------------------------------------------
; get current character from table in program memory
; in: DataSetAddrH, DataSetAddrL
; in: W=offset
GetDataByteP1:
			MOVF	Offset,w
			MOVF	DataSetAddrL,w
			ADDWF	Offset,f	
			MOVF	DataSetAddrH,w
			BTFSC	STATUS,C
			ADDLW	1
;			CALL	GetDataByteP101
;			RETURN
GetDataByteP1_01:
			MOVWF	PCLATH
			MOVF	Offset,w
			MOVWF	PCL

;--------------------------------------------------------------------
#include	"1820tp.asm"
;--------------------------------------------------------------------
#include	"1820tm.asm"

;--------------------------------------------------------------------
			END
