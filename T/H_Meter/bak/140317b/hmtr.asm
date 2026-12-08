; Date: 2014-0311a
;------- Project 'T\HMTR' -------
; Status: in progress

#define CLOCK   D'4000000'
#define PIC16F684       0
#define LED_COMMON_ANODE        1
#define DEBUG   0

; to display on LED
#define _VersionDigitH	0x0
#define _VersionDigitL	0x3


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
        
                                CALL    LED_RefreshInit

                                CALL    ADC_Init

; clear display
                                CALL    SetScreenToSpace

                                BCF     LED_Flags,_FlashDigit0
                                BCF     LED_Flags,_FlashDigit1
                                BCF     LED_Flags,_FlashDigit2

                                CALL    MainProcessInit
#if 0
; TEST
AAA	EQU	D'1002'
				MOVLW	HIGH	AAA
				MOVWF	ADC_ResultH
				MOVLW	LOW	AAA
				MOVWF	ADC_ResultL

				CALL	GetADC_Value
Loop:				CLRWDT
				GOTO	Loop

#endif


;--------------------------------------------------------------------
MainCycle:
                                CLRWDT
                                CALL    ADC_Process
                                CALL    LED_Refresh
                                CALL    MainProcess
				CALL	MainloppDelay
                                GOTO    MainCycle

;--------------------------------------------------------------------
MainloppDelay:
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
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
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
                                GOTO    MainPowerupDelayState                   ; 
_MainShowADC_Value              EQU     ($-MainProcessTable)    ; 
                                GOTO    MainShowADC_Value       ; 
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

                                MOVLW   _MainShowADC_Value
                                CALL    SetMainProcessState
;				GOTO	MainPowerupDelayStateRet
MainPowerupDelayStateRet:
                                RETURN

;--------------------------------------------------------------------
MainShowADC_Value:
                                BTFSS   LED_Flags,_ADC_ResultUpdated
                                GOTO    MainShowADC_ValueRet
                                BCF     LED_Flags,_ADC_ResultUpdated

				CALL	DisplayTableData

MainShowADC_ValueRet:
				RETURN

;--------------------------------------------------------------------
DisplayTableData:
				CALL	CheckADC_TableLow
				BTFSS	STATUS,Z
				GOTO	DisplayTableData01
; display "-L-"	
                                CALL    GetSym_Minus
                                MOVWF   Digit2
                                MOVWF   Digit0
				CALL	GetSym_L
                                MOVWF   Digit1
				GOTO	DisplayTableDataRet
DisplayTableData01:
				CALL	CheckADC_TableHigh
				BTFSS	STATUS,Z
				GOTO	DisplayTableData02
; display "-H-"	
                                CALL    GetSym_Minus
                                MOVWF   Digit2
                                MOVWF   Digit0
				CALL	GetSym_H
                                MOVWF   Digit1
				GOTO	DisplayTableDataRet
DisplayTableData02:
#if 1
				CALL	GetADC_Value
				MOVWF	BinL
				CLRF	BinH
				CALL	CopyBinToLED
#else
; display RAW data
				MOVF	ADC_ResultH,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit2
				SWAPF	ADC_ResultL,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit1

				MOVF	ADC_ResultL,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit0
#endif
				GOTO	DisplayTableDataRet
DisplayTableDataRet:
				RETURN


;--------------------------------------------------------------------
; in: ADC_ResultH, ADC_ResultL
; out: Z=1 if >D'1002'
CheckADC_TableHigh:
; compare
                                MOVF    ADC_ResultH,w
                                SUBLW   HIGH    D'1002'
                                BTFSS   STATUS,Z
                                GOTO    CheckADC_TableHigh_CDZ
                                MOVF    ADC_ResultL,w
                                SUBLW   LOW     D'1002'
CheckADC_TableHigh_CDZ:
                                BTFSC   STATUS,C
                                GOTO    CheckADC_TableHighRetNZ
; ADC>D'1002'
				BSF	STATUS,Z
				RETURN
CheckADC_TableHighRetNZ:
				BCF	STATUS,Z
				RETURN

;--------------------------------------------------------------------
; in: ADC_ResultH, ADC_ResultL
; out: Z=1 if ADC<D'195'
CheckADC_TableLow:
; compare
                                MOVLW   HIGH    D'195'
                                SUBWF   ADC_ResultH,w
                                BTFSS   STATUS,Z
                                GOTO    CheckADC_TableLow_CDZ
                                MOVLW   LOW     D'195'
                                SUBWF    ADC_ResultL,w
CheckADC_TableLow_CDZ:
                                BTFSC   STATUS,C
                                GOTO    CheckADC_TableLowRetNZ
; ADC<D'195'
				BSF	STATUS,Z
				RETURN
CheckADC_TableLowRetNZ:
				BCF	STATUS,Z
				RETURN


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
CopyVersionToLED:
				MOVLW	_VersionDigitL
				CALL	GetLED_Digit
				MOVWF	Digit0
				MOVLW	_VersionDigitH
				CALL	GetLED_Digit
				MOVWF	Digit1
				CALL	GetSym_r
				MOVWF	Digit2
				RETURN

;--------------------------------------------------------------------
CopyBinToLED:
;                                MOVF    VoltageH,w
;                                MOVWF   BinH
;                                MOVF    VoltageL,w
;                                MOVWF   BinL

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

; remove leading zeroes
			MOVLW	0x00
			CALL	GetLED_Digit
			MOVWF	temp
; 2
			MOVF	temp,w
			SUBWF	Digit2,w
			BTFSS	STATUS,Z
			GOTO	rmz_Fin
;
			CALL	GetSym_Space
			MOVWF	Digit2
; 1
			MOVF	temp,w
			SUBWF	Digit1,w
			BTFSS	STATUS,Z
			GOTO	rmz_Fin
;
			CALL	GetSym_Space
			MOVWF	Digit1
rmz_Fin:

; set decimal point
				MOVF	Digit0,w
				CALL	SetSegH
				MOVWF	Digit0
                                RETURN                  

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
;#include                        "buttons.asm"
#include                        "bin2bcd1.asm"
#include                        "adc688.asm"
;#include                        "ee688.asm"
;#include                        "eeprom.asm"
#include                        "timeout.asm"

;--------------------------------------------------------------------
UpdateLatch:
#if 0
; 74HC595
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
#else
; TPICB595
; initial state
                                MOVWF   temp
                                MOVF    RAMportC,w
                                BSF     RAMportC,_SH_CP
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
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 6
                                BCF     RAMportC,_DATA
                                BTFSC   temp,6
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 6
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 5
                                BCF     RAMportC,_DATA
                                BTFSC   temp,5
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 5
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 4
                                BCF     RAMportC,_DATA
                                BTFSC   temp,4
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 4                   
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 3
                                BCF     RAMportC,_DATA
                                BTFSC   temp,3
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 3
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 2
                                BCF     RAMportC,_DATA
                                BTFSC   temp,2
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 2
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC

; 1
                                BCF     RAMportC,_DATA
                                BTFSC   temp,1
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 1
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 0                             
                                BCF     RAMportC,_DATA
                                BTFSC   temp,0
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 0                   
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch final value
                                BSF     RAMportC,_ST_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_ST_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
#endif
                                RETURN

;--------------------------------------------------------------------
CriticalError:
                                MOVWF   ErrorCode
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

#include "adc_table.asm"
;--------------------------------------------------------------------
                                END
