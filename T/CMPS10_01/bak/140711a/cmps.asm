; Date: 2014-0711a
;------- Project 'T\CMPS10_01 based on VPR sch' -------
; Status: in progress

#define CLOCK   D'4000000'
#define PIC16F684       0
#define LED_COMMON_ANODE        1
#define DEBUG   0

; to display on LED
#define _VersionDigitH	0x0
#define _VersionDigitL	0x2


                                TITLE   "PROJECT"               
                                LIST P=16F688

#include <p16f688.inc>        ; processor specific variable definitions
;       __CONFIG _CP & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF
        __CONFIG _CP_ON & _WDT_OFF & _BOD_ON & _PWRTE_ON & _INTRC_OSC_NOCLKOUT & _MCLRE_OFF & _IESO_OFF & _FCMEN_OFF

                                INCLUDE "ram.asm"
                                INCLUDE "pins.asm"
                                INCLUDE "const.asm"

                                ORG     0000h
        
                                 GOTO    Start           ; 0000
                                NOP                     ; 0001
                                NOP                     ; 0002
                                NOP                     ; 0003
                                GOTO    IntHandle       ; 0004

;--------------------------------------------------------------------
Start:
                                CALL    PowerOnInit
;
                                CALL    LED_RefreshInit
; clear display
                                CALL    SetScreenToSpace

                                BCF     LED_Flags,_FlashDigit0
                                BCF     LED_Flags,_FlashDigit1
                                BCF     LED_Flags,_FlashDigit2

#if 0
; TEST
Loop:
				CALL	ReadCMPS_Reg0x02
;	CALL	EE_Start
;	CALL	EE_Stop
	CLRWDT
	GOTO	Loop
#endif
                                CALL    MainProcessInit

;--------------------------------------------------------------------
MainCycle:
                                CLRWDT
                                CALL    LED_Refresh
                                CALL    MainProcess
                                GOTO    MainCycle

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
                                GOTO    MainPowerupDelayState                   ; 
_MainReadCMPS		        EQU     ($-MainProcessTable)    ; 
                                GOTO    MainReadCMPS
_MainShowCMPS_Data	        EQU     ($-MainProcessTable)    ; 
                                GOTO    MainShowCMPS_Data
_MainWaitState		        EQU     ($-MainProcessTable)    ; 
                                GOTO    MainWaitState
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
                                CALL    SetPowerupTimeout
                                CALL    ClearElapsedTime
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

                                CALL    MainReadCMPS_Init
                                MOVLW   _MainReadCMPS
                                CALL    SetMainProcessState
				GOTO	MainPowerupDelayStateRet
MainPowerupDelayStateRet:
                                RETURN

;--------------------------------------------------------------------
MainReadCMPS_Init:
				RETURN
;--------------------------------------------------------------------
MainReadCMPS:
				CALL	SelectNone			; turn off LEDs to avoid blinking
				CALL	ReadCMPS_Reg0x02
				CALL	ReadCMPS_Reg0x03

                                MOVLW   _MainShowCMPS_Data
                                CALL    SetMainProcessState

				RETURN
;--------------------------------------------------------------------
MainShowCMPS_Data:
				CALL	CheckCMPS_DataValidity
;				CALL	CopyReg3ToLED
;				CALL	CopyReg2ToLED
;				CALL	CopyRegs2_3_ToLED
				CALL	CopyDataToLED

				CALL	Set1secTimeout
				CALL	ClearElapsedTime

                                MOVLW   _MainWaitState
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainWaitState:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BTFSS	STATUS,Z
				GOTO	MainWaitStateRet

                                CALL    MainReadCMPS_Init
                                MOVLW   _MainReadCMPS
                                CALL    SetMainProcessState
MainWaitStateRet:
				RETURN
;--------------------------------------------------------------------
CheckCMPS_DataValidity:
				SWAPF	Reg02,w
				ANDLW	0x0F
				BTFSS	STATUS,Z
				GOTO	DataOutOfRangeError
				RETURN
DataOutOfRangeError:
				MOVLW	_CMPS_DataOutOfRange
				GOTO	CriticalError

#if 0
;--------------------------------------------------------------------
SetCountdownTimer:
                                MOVLW   EE_TimeToOffH
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   OffTimeCountdownH
                                MOVLW   EE_TimeToOffL
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   OffTimeCountdownL
                                RETURN

;--------------------------------------------------------------------
; out: zero flag is set if finished (0x0000)
DecCountdownTimer:
                                DECF    OffTimeCountdownL,f
                                INCF    OffTimeCountdownL,w
                                BTFSS   STATUS,Z
                                GOTO    DecCountdownTimerFinNZ
                                DECF    OffTimeCountdownH,f
                                INCF    OffTimeCountdownH,w
                                BTFSC   STATUS,Z
                                GOTO    DecCountdownTimerFinZ
DecCountdownTimerFinNZ:
                                BCF     STATUS,Z
                                RETLW   0xFF
DecCountdownTimerFinZ:
; set to 0x0000
                                CLRF    OffTimeCountdownL
                                CLRF    OffTimeCountdownH
                                BSF     STATUS,Z
                                RETLW   0x00
#endif

;--------------------------------------------------------------------
DisableFlash:
                                BCF     LED_Flags,_FlashDigit0
                                BCF     LED_Flags,_FlashDigit1
                                BCF     LED_Flags,_FlashDigit2
                                RETURN

;--------------------------------------------------------------------
EnableFlash:
                                BSF     LED_Flags,_FlashDigit0
                                BSF     LED_Flags,_FlashDigit1
                                BSF     LED_Flags,_FlashDigit2
                                RETURN

;--------------------------------------------------------------------
; out: WREG
ReadCMPS_Reg0x02:
		
			CALL	EE_Start	; start bit
		MOVLW	0xC0	;_EE_READ
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send register number
			MOVLW	0x02
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	EE_Start	; start bit

		MOVLW	0xC1
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	GetEE_Data8
			CALL	CheckEE_Ack	; there's no ACK this time
			CALL	EE_Stop		; stop bit
			MOVF	EE_DataL,w
			MOVWF	Reg02

			RETURN
;--------------------------------------------------------------------
; out: WREG
ReadCMPS_Reg0x03:
		
			CALL	EE_Start	; start bit
		MOVLW	0xC0	;_EE_READ
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send register number
			MOVLW	0x03
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	EE_Start	; start bit

		MOVLW	0xC1
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	GetEE_Data8
			CALL	CheckEE_Ack	; there's no ACK this time
			CALL	EE_Stop		; stop bit
			MOVF	EE_DataL,w
			MOVWF	Reg03

			RETURN


;--------------------------------------------------------------------
CopyDataToLED:
				MOVF	Reg02,w
				MOVWF	BinH
				MOVF	Reg03,w
				MOVWF	BinL
				CALL	BIN2BCD
;result is bcd1, bcd2, bcd3 (from High to Low)
				SWAPF	bcd2,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit2
				MOVF	bcd2,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit1

				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit0
				RETURN

;--------------------------------------------------------------------
CopyRegs2_3_ToLED:
				MOVF	Reg02,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit2

				SWAPF	Reg03,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit1
				MOVF	Reg03,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit0
				RETURN
				

;--------------------------------------------------------------------
; in: Reg02
CopyReg2ToLED:
				MOVF	Reg02,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit0
				SWAPF	Reg02,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit1
				CALL	GetSym_Minus
				MOVWF	Digit2
				RETURN

;--------------------------------------------------------------------
; in: Reg03
CopyReg3ToLED:
				MOVF	Reg03,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit0
				SWAPF	Reg03,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit1
				CALL	GetSym_Minus
				MOVWF	Digit2
				RETURN

#if 0
;--------------------------------------------------------------------
; write ActualVoltage value (ActualVoltageH, ActualVoltageL to LED area in decimal)
CopyActVoltage_ToLED:
                                MOVF    ActualVoltageH,w
                                MOVWF   BinH
                                MOVF    ActualVoltageL,w
                                MOVWF   BinL
                                GOTO    CopyBinToLED
#endif

#if 0
;--------------------------------------------------------------------
; write ADC value (VoltageH, VoltageL to LED area in decimal)
CopyVoltageToLED:
                                MOVF    VoltageH,w
                                MOVWF   BinH
                                MOVF    VoltageL,w
                                MOVWF   BinL
                                CALL    BIN2BCD
                                MOVF    bcd1,f
                                BTFSS   STATUS,Z
                                GOTO    ResultRangeError
                                SWAPF   bcd2,w
                                ANDLW   0x0F
                                BTFSS   STATUS,Z
                                GOTO    ResultRangeError
                                MOVF    bcd3,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   Digit0
                                SWAPF   bcd3,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   Digit1
                                MOVF    bcd2,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   Digit2
                                RETURN                  
#endif
;--------------------------------------------------------------------
SetDecimalPoint:
#if LED_COMMON_ANODE
                                BCF     Digit0,7
#else
                                BSF     Digit0,7
#endif
                                RETURN

;--------------------------------------------------------------------
SetScreenToDash:
                                CALL    GetSym_Minus
                                MOVWF   Digit2
                                MOVWF   Digit1
                                MOVWF   Digit0
                                RETURN

;--------------------------------------------------------------------
SetScreenToSpace:
                                CALL    GetSym_Space
                                MOVWF   Digit2
                                MOVWF   Digit1
                                MOVWF   Digit0
                                RETURN

;--------------------------------------------------------------------
IntHandle:
                                CLRF    INTCON
                                RETFIE

;--------------------------------------------------------------------
#include                        "led7seg.asm"
#include                        "refresh.asm"
#include                        "cmps10.asm"
;#include                        "buttons.asm"
#include                        "bin2bcd1.asm"
;#include                        "adc688.asm"
;#include                        "ee688.asm"
;#include                        "eeprom.asm"
#include                        "timeout.asm"

;--------------------------------------------------------------------
UpdateLatch:
; initial state
                                MOVWF   temp
                                MOVF    RAMportC,w
                                BCF     RAMportC,_SH_CP
                                BCF     RAMportC,_ST_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 7
                                BCF     RAMportC,_DATA
                                BTFSC   temp,7
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 7
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 6
                                BCF     RAMportC,_DATA
                                BTFSC   temp,6
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 6
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 5
                                BCF     RAMportC,_DATA
                                BTFSC   temp,5
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 5
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 4
                                BCF     RAMportC,_DATA
                                BTFSC   temp,4
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 4                   
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 3
                                BCF     RAMportC,_DATA
                                BTFSC   temp,3
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 3
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 2
                                BCF     RAMportC,_DATA
                                BTFSC   temp,2
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 2
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC

; 1
                                BCF     RAMportC,_DATA
                                BTFSC   temp,1
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 1
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 0                             
                                BCF     RAMportC,_DATA
                                BTFSC   temp,0
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 0                   
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch final value
                                BSF     RAMportC,_ST_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_ST_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC

                                RETURN

;--------------------------------------------------------------------
CriticalError:
                                MOVWF   ErrorCode
; disconnect output
;                                CALL    RelayOff
;
                                MOVLW   0x0E
                                CALL    GetLED_Digit
                                CALL    SetSegH
                                MOVWF   Digit2
; show error code
                                MOVF    ErrorCode,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   Digit0
                                SWAPF   ErrorCode,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   Digit1
; flashing mode
                                BSF     LED_Flags,_FlashDigit0
                                BSF     LED_Flags,_FlashDigit1
                                BSF     LED_Flags,_FlashDigit2

CriticalErrorLoop:
                                CLRWDT
                                CALL    LED_Refresh
                                GOTO    $+1
                                GOTO    $+1
                                GOTO    $+1
                                GOTO    $+1
                                GOTO    $+1
                                GOTO    CriticalErrorLoop
                                                

;--------------------------------------------------------------------
UpdatePortA:
				MOVF	RAMportA,w
				MOVWF	PORTA
				RETURN

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
                                BCF     STATUS,RP1
                                BCF     STATUS,RP0

                                CLRF    INTCON

; turn off comparators
                                CLRF    PORTA
                                MOVLW   (1<<CM0)|(1<<CM1)|(1<<CM2)
                                MOVWF   CMCON0

                                CLRF    PIR1
; calibration
;                               MOVLW   0xFF    ; Maximum frequency
                                MOVLW   0x80    ; center frequency

;                               BSF     STATUS,RP0
;                               MOVWF   OSCCAL & 0x7F

;                               MOVLW   (1<<NOT_GPPU)|(1<<INTEDG)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
;                               MOVWF   OPTION_REG & 0x7F
;                               BCF     STATUS,RP0


; select internal 8MHz frequency
                                BSF     STATUS,RP0
                                MOVLW   (1<<IRCF2)|(1<<IRCF1)|(1<<IRCF0)|(1<<SCS)
                                MOVWF   OSCCON
                                BCF     STATUS,RP0

; initialize PORTC
                                BCF     STATUS,RP0
                                CLRF    PORTC
                                BSF     STATUS,RP0
;                               MOVLW   0x01                            ; set only one ANALOG input (RA0)
                                MOVLW   0x00
                                MOVWF   ANSEL                           ; set PORTC as DIGITAL I/O
                                MOVLW   _Init_C
                                MOVWF   PORTC   ; TRISC         ; Set data direction for PORTC
                                BCF     STATUS,RP0                      

; Set Bank 1 (80h -ffh)
                                BSF     STATUS,RP0
                                MOVLW   _Init_A
                                MOVWF   PORTA   ; TRISA         ; Set data direction for PORTA
                                BCF     STATUS,RP0

                                RETURN

;--------------------------------------------------------------------
                                END
