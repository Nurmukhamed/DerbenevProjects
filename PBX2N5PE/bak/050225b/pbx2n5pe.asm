; Date: 2005-0225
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
#define VERSION_STRING10 '5'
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
; $$$
                GOTO    TestMenu
MainCycle:
                CLRWDT
                GOTO    MainCycle

;--------------------------------------------------------------------
TestMenu:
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
                BTFSC   STATUS,Z
                GOTO    TestMenu01  ; timeout - ignore it
                CALL    T_SendChar
		GOTO	TestMenu01

                RETURN
;--------------------------------------------------------------------
ReturnOne:
		BCF	STATUS,Z
		RETLW	0xFF
;--------------------------------------------------------------------
ReturnZero:
		BSF	STATUS,Z
		RETLW	0x00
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
