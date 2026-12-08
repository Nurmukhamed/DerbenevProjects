;### Date: Jul-24-1998 Rev.B1 19:00 <status: seems to be OK> ###
;PIC 17c44, F=20MHz

        TITLE   "VOTING SYSTEM"
        LIST    P=17C44
;------------- Project Description -------------------
; Purpose: collect evaluation values from adjudicators
; Devices used: Standard phones PANASONIC KX-T2365
;  with batteries installed (please note that fact)
;  and they should be set to operate in PULSE mode
; Procedure:
; 1) Reset procedure to the microcontroller device
; 2) Every member lifts up the receiver, waits for dialtone
;    and 'dials' his/her evaluation value (range from 0 to 15)
;    If dialing successful then a confirmation tone is heard.
;    Result is transferred to a PC via serial port (one byte).
;    Higher four bits define channel number, lower four bits - value.
;    If hung up occured after that condition it is assumed that
;    there'll be no more enters and that channel is disabled.
; 3) All further processind is done on the PC.
;
; LCD is used to check results visually.

ALUSTA                  EQU     04h     ;
;Definitions of ALUSTA flags            ;
C                       EQU     00h     ; carry bit
Z                       EQU     02h     ; zero bit
WREG                    EQU     0Ah     ; Working register
;Bank select register
BSR                     EQU     0fh     ;
PCL                     EQU     02h     ;
PCLATH                  EQU     03h     ;

;in bank 0
Port_B                  EQU     12h     ;
DDRB                    EQU     11h     ; Data direction register for Port_B
;in bank 1
Port_C                  EQU     11h     ;
DDRC                    EQU     10h     ;
;Port D and its bits
DDRD                    EQU     12h     ;
Port_D                  EQU     13h     ;

;in bank 1
;Port E and its bits
DDRE                    EQU     14h     ; ---- -xxx
Port_E                  EQU     15h     ; only three bits available

;ToneBit0               EQU     1       ;for tone generation [out]
;LineState0             EQU     0       ;Line state (voltage) [in]

;Do not change these two lines
w                       EQU     0       ; Accumulator
f                       EQU     1       ; File register

;Indirect data memory address pointer 0
FSR0                    EQU     01h     ;
INDF0                   EQU     00h     ; Indirect memory access register (not a physical register)

;Indirect data memory address pointer 1
FSR1                    EQU     09h     ;
INDF1                   EQU     08h     ; Indirect memory access register (not a physical register)

_Bank0                  EQU     0
_Bank1                  EQU     1

;Definitions Of Constants (Do not change numbers because they're used in table addressing)
_Init                   EQU     00h     ;
_WaitingForReceiverUp   EQU     01h     ;
_WaitingForPulse        EQU     02h     ;
_GotUpperLevel          EQU     03h     ;
_GotLowerLevel          EQU     04h     ;
_DigitOutOfRange        EQU     05h     ;
_TooManyDigitsError     EQU     06h     ;
_NumberIsDialed         EQU     07h     ;
_Confirmation           EQU     08h     ;
_WaitForEnableButton    EQU     09h     ;
_NumberOutOfRange       EQU     0Ah     ;
_Lockup                 EQU     0Bh     ;

_SpaceSign              EQU     10h     ; for LCD
_MinusSign              EQU     11h     ; for LCD

_MaxNumberOfDigits      EQU     02h     ; Maximum number of digits allowed in number
_NumberOfChannels       EQU     .12     ; Range allowed: 1..12

TL                      EQU     1Ch     ; Temporary storage for timeout
TH                      EQU     1Dh     ;
TG                      EQU     1Eh     ;

;Definitions of variables for each phone

;### Variables for one phone. Variables for other phones see below
BeginBufAddr            EQU     30h     ;equals to the address of first variable

State                   EQU     30h     ;
NumberOfDigitsEntered   EQU     31h     ;
Digit                   EQU     32h     ;

ElapsedTimeL            EQU     33h     ; Low byte of ElapsedTime Count
ElapsedTimeH            EQU     34h     ; High byte of ElapsedTime Count
ElapsedTimeG            EQU     35h     ; Third byte of ElapsedTime Count
TimeoutL                EQU     36h     ; Low byte of Timeout value
TimeoutH                EQU     37h     ; High byte of timeout value
TimeoutG                EQU     38h     ; Third byte of timeout value

TonePulseTime           EQU     39h     ; Number of program cycles for dialtone generating 
ToneCountCN             EQU     3Ah

Flag                    EQU     3Ch     ; Flag variable and its bits
_TonePresent            EQU     0       ; bit 0
_CheckDigitTimeout      EQU     1       ; bit 1
_FirstDigitIsOne        EQU     2       ; bit 2
Number                  EQU     3Dh     ;buffer 3Dh..3Fh for 2 digits of number
EndBufAddr              EQU     3Fh     ;equals to the address of last variable

;## Total occupied RAM space is 20h .. DFh for variables of 12 phones
; In Bank_1
_WorkRAM_BeginAddr      EQU     20h

Channel                 EQU     20h     ; select phone 00..09
LCD_tmp                 EQU     21h     ;
LCD_TimerL              EQU     22h     ; Low byte of Timer value
LCD_TimerH              EQU     23h     ; High byte of timer value
LCD_TimerG              EQU     24h     ; Third byte of timer value
LCD_DigitsCounter       EQU     25h     ;

LCD_Flag                EQU     26h     ;
_LCD_HeartBeat          EQU     0       ; bit 0
_LCDisBeingUpdated      EQU     1       ; bit 1

Offset                  EQU     27h     ; offset for table lookups
Counter                 EQU     28h     ; used by MemCopy
FromAddr                EQU     29h     ; used by MemCopy
ToAddr                  EQU     2Ah     ; used by MemCopy
Mask                    EQU     2Bh     ; used by ToneGen
LCD_DataBuf             EQU     0E0h    ; LCD Data Buffer for 16 symbols [E0..EF]

;Definitions of port bits (for input)
;Line State signals: 0-low voltage, 1-high voltage
;Port_C
LS0             EQU     0       ;in
LS1             EQU     1       ;in
LS2             EQU     2       ;in
LS3             EQU     3       ;in
LS4             EQU     4       ;in
LS5             EQU     5       ;in
LS6             EQU     6       ;in
LS7             EQU     7       ;in
_Init_C         EQU     B'11111111'     ; Data direction for Port C

;Port_D
Tone8           EQU     0       ;out
Tone9           EQU     1       ;out
Tone10          EQU     2       ;out
Tone11          EQU     3       ;out
LS8             EQU     4       ;in
LS9             EQU     5       ;in
LS10            EQU     6       ;in
LS11            EQU     7       ;in
_Init_D         EQU     B'11110000'     ; Data direction for Port D

;Definitions of port bits (for output)
;Tone generation
;Port_B
;Tone0                  EQU     0
;Tone1                  EQU     1
;Tone2                  EQU     2
;Tone3                  EQU     3
;Tone4                  EQU     4
;Tone5                  EQU     5
;Tone6                  EQU     6
;Tone7                  EQU     7
_Init_B                 EQU     B'00000000'     ;Data direction for Port B

;Port_E
LCD_Dat                 EQU     0       ;
LCD_Clk                 EQU     1       ;
_Init_E                 EQU     B'00000000'

;----------- Timing definitions: -----------------------------------------------
;Ready Timeout (for single device if number of devices=10)
_ReadyTimeoutG          EQU     0
_ReadyTimeoutH          EQU     .5 ;.7  ;.9     ;.10
_ReadyTimeoutL          EQU     0A0     ;.200   ;0
;Digit Timeout (for single device if number of devices=10)
_DigitTimeoutG          EQU     0
_DigitTimeoutH          EQU     02h     ;.3     ;.3     ;.4     ;was 6
_DigitTimeoutL          EQU     6Bh     ;.6     ;.200   ;0
;Number Timeout (for single device if number of devices=10)
_NumberTimeoutG         EQU     0
_NumberTimeoutH         EQU     0D;     16h     ;.28    ; 000E00 is appx. 5 seconds
_NumberTimeoutL         EQU     50h     ;66h    ;0
;LCD Timeout (time between LCD screen updates) for 10 devices
_LCD_TimeoutG           EQU     0
_LCD_TimeoutH           EQU     .4      ; appx. 1 sec.
_LCD_TimeoutL           EQU     0
_LCD_dly                EQU     .30     ;Minimum allowed is 9 (for 8MHz resonator)

_DialToneCountCN        EQU     .3      ; Number of program cycles for dialtone generating
_ConfirmToneCountCN     EQU     .0      ; Number of program cycles for confirmation tone generating

;#### Definitions for Serial Communications ################
_Baud           EQU     .129
_TXSTA_INIT     EQU     0B0h
_RCSTA_INIT     EQU     090h
TXSTA           EQU     15h
RCSTA           EQU     13h
TXREG           EQU     16h
SPBRG           EQU     17h

                ORG     0000h
                GOTO    START
                
                ORG     0008h   ;Pin interrupt vector
                GOTO    PinInt

                ORG     0010h   ;Tmr0 Int
                GOTO    Tmr0Int

                ORG     0018h   ;Tocki Int
                GOTO    TockiInt

                ORG     0020h   ;Tocki Int
                GOTO    TockiInt

                ORG     0021h
PinInt:
Tmr0Int:
TockiInt:
ReriphInt:
                MOVLB   _Bank1          ; Select bank 1
                MOVLW   _Init_C         ;
                MOVPF   WREG,DDRC       ; Program Port_C
                MOVLW   _Init_D
                MOVPF   WREG,DDRD       ; Program Port_D
                MOVLB   _Bank0          ; Select bank 0

                GOTO    START
START:
                MOVLB   _Bank0          ; Select bank 0
                MOVLW   _Init_B
                MOVPF   WREG,DDRB               ; Program Port_B

                MOVLB   _Bank1          ; Select bank 1
                MOVLW   _Init_C
                MOVPF   WREG,DDRC       ; Program Port_C for input
                MOVLW   _Init_D
                MOVPF   WREG,DDRD       ; Program Port_D
                MOVLW   _Init_E
                MOVPF   WREG,DDRE       ; Program Port_E
                MOVLB   _Bank0          ; Select bank 0

                CALL    GlobalInit
 CLRF Channel,f
 CALL Init

;########### Main loop ###############
Begin:  
        CLRF    Channel,f                       ;Select first channel
MainLoop:
        CLRWDT
        CALL    MemCopyToDo             ;Copy current channel memory contents to work buffer
        CALL    Branch
        CALL    MemCopyDone             ;Copy current channel memory contents from work buffer to corresponding memory locations
        INCF    Channel,f
        MOVFP   Channel,WREG
        SUBLW   _NumberOfChannels-1             ;C=0 if (-)
        BTFSC   ALUSTA,C
        GOTO    MainLoop
        CALL    LCD_DisplayBuff

        GOTO    Begin

;################# Copy memory of Channel to processing memory area ###################
MemCopyToDo:
                MOVFP   Channel,WREG
                ADDWF   WREG,f
                ADDWF   WREG,f
                ADDWF   WREG,f
                ADDWF   WREG,f
                ADDLW   _WorkRAM_BeginAddr      ;20h in Bank_1
                MOVPF   WREG,FSR1       ;From
                                
                MOVLW   BeginBufAddr    ;30h
                MOVPF   WREG,FSR0       ;To
                MOVLW   EndBufAddr-BeginBufAddr+1
                MOVPF   WREG,Counter
ToDoCopyNext:
                MOVLR   _Bank1
                MOVPF   INDF1,WREG
                MOVLR   _Bank0
                MOVPF   WREG,INDF0
                INCF    FSR1,f
                INCF    FSR0,f
                DECFSZ  Counter,f
                GOTO    ToDoCopyNext

        RETURN

;################# Copy memory of Channel back from processing memory area ###################
MemCopyDone:
                MOVFP   Channel,WREG
                ADDWF   WREG,f
                ADDWF   WREG,f
                ADDWF   WREG,f
                ADDWF   WREG,f
                ADDLW   _WorkRAM_BeginAddr      ;20h in Bank_1
                MOVPF   WREG,FSR1       ;To
                MOVLW   BeginBufAddr    ;30h
                MOVPF   WREG,FSR0       ;From
                MOVLW   EndBufAddr-BeginBufAddr+1
                MOVPF   WREG,Counter
DoneCopyNext:
                MOVLR   _Bank0
                MOVPF   INDF0,WREG
                MOVLR   _Bank1
                MOVPF   WREG,INDF1
                MOVLR   _Bank0
                INCF    FSR1,f
                INCF    FSR0,f
                DECFSZ  Counter,f
                GOTO    DoneCopyNext

                RETURN

;################# Branch - go to specified state ##############
Branch:
                MOVLW   0Bh+1
                SUBWF   State,w                 ;W:=State-nn
                BTFSC   ALUSTA,C
                GOTO    BranchError             ;C=0 if (-)
                MOVFP   State,WREG
                MOVPF   WREG,Offset

                MOVLW   LOW Branch_Table1               ;
                ADDWF   Offset,f                ; Offset is [00..10h]
                MOVLW   HIGH Branch_Table1
                BTFSC   ALUSTA,C
                ADDLW   1
                MOVPF   WREG,PCLATH
                MOVFP   Offset,WREG
                MOVPF   WREG,PCL                        ; load computed offset in PCL
Branch_Table1:

                GOTO    Init                    ;0
                GOTO    WaitingForReceiverUp    ;1
                GOTO    WaitingForPulse         ;2
                GOTO    GotUpperLevel           ;3
                GOTO    GotLowerLevel           ;4
                GOTO    DigitOutOfRange         ;5
                GOTO    TooManyDigitsError      ;6
                GOTO    NumberIsDialed          ;7
                GOTO    Confirmation            ;8
                GOTO    WaitForEnableButton     ;9
                GOTO    NumberOutOfRange        ;0Ah
                GOTO    Lockup                  ;0Bh
BranchError:            
;System error
;$$$ to be completed
 MOVLB  _Bank1          ; Select bank 1
 BTG    Port_E,2
 MOVLB  _Bank0          ; Select bank 0
                GOTO    BranchError

GlobalInit:
                CALL    InitAsync       ; initialize Async communications
                CLRF    Port_B,f
                MOVLB   _Bank1          ; Select bank 1
                CLRF    Port_D,f
                MOVLB   _Bank0          ; Select bank 0
                CALL    LCD_DisplayBuffInit


;Fill LCD buffer with '-'
                MOVLW   LCD_DataBuf
                MOVPF   WREG,FSR0
                CLRF    LCD_DigitsCounter,f
FillNext:
                MOVLW   _MinusSign              ;'-'
                MOVPF   WREG,INDF0      ;W:=[FSR0]
                INCF    FSR0,f
                INCF    LCD_DigitsCounter,f
                MOVFP   LCD_DigitsCounter,WREG
                SUBLW   .16-1           ; for 16 digits
                BTFSC   ALUSTA,C        ;C=0 if (-)
                GOTO    FillNext
;Do Init procedure for each channel

                CLRF    Channel,f                       ;Select first channel
GInit1:
                CALL    MemCopyToDo             ;Copy current channel memory contents to work buffer
                CALL    Init
                CALL    MemCopyDone             ;Copy current channel memory contents from work buffer to corresponding memory locations
                INCF    Channel,f
                MOVFP   Channel,WREG
                SUBLW   _NumberOfChannels-1     ;C=0 if (-)
                BTFSC   ALUSTA,C
                GOTO    GInit1

                RETURN

;###########################################################
Init:
;Initialization

                CLRF    Number+0,f
;;
        MOVLW   Number+0
        MOVPF   WREG,FSR0
        MOVLW   _MaxNumberOfDigits
InitNumb:
        CLRF    INDF0,f
        DECFSZ  WREG,f
        GOTO    InitNumb
                CLRF    NumberOfDigitsEntered,f
                MOVLW   _WaitingForReceiverUp
                MOVPF   WREG,State
                BSF     Flag,_TonePresent
                MOVLW   _DialToneCountCN
                MOVPF   WREG,ToneCountCN

                CALL    ClearElapsedTime
;Set Timeout value
                CALL    SetReadyTimeout
                RETURN
SetReadyTimeout:
                MOVLW   _ReadyTimeoutG
                MOVPF   WREG,TimeoutG
                MOVLW   _ReadyTimeoutH
                MOVPF   WREG,TimeoutH
                MOVLW   _ReadyTimeoutL
                MOVPF   WREG,TimeoutL
                RETURN
SetDigitTimeout:
                MOVLW   _DigitTimeoutG
                MOVPF   WREG,TimeoutG
                MOVLW   _DigitTimeoutH
                MOVPF   WREG,TimeoutH
                MOVLW   _DigitTimeoutL
                MOVPF   WREG,TimeoutL
                RETURN
SetNumberTimeout:
                MOVLW   _NumberTimeoutG
                MOVPF   WREG,TimeoutG
                MOVLW   _NumberTimeoutH
                MOVPF   WREG,TimeoutH
                MOVLW   _NumberTimeoutL
                MOVPF   WREG,TimeoutL
                RETURN

InitAsync:
                MOVLB   _Bank0  ;Set page 0
                MOVLW   _Baud
                MOVWF   SPBRG
                MOVWF   _TXSTA_INIT
                MOVWF   TXSTA
                MOVLW   _RCSTA_INIT
                MOVWF   RCSTA
                RETURN

;########################################
;Send Data (Channel, Number)

AsyncSend:
                MOVFP   Channel,WREG
                MOVPF   WREG,Offset     ;Temp area
                SWAPF   Offset,f
                MOVLW   0F0h
                ANDWF   Offset,f
                MOVFP   Number+0,WREG
                ANDLW   0Fh
                ADDWF   Offset,f
                MOVFP   Offset,TXREG
                BSF     TXSTA,5         ;Transmit
                RETURN

;################# Get Line Status ##########################
;# On exit
;#              Z flag =0 - Receiver Is Down (High voltage)
;#              Z flag =1 - Receiver Is Up (Low voltage)
GetLineStatus:
;Find out which port
                MOVFP   Channel,WREG
                ANDLW   B'11111000'
                BTFSS   ALUSTA,Z        ; check for Port_C
                GOTO    NextPort
;This is Port_C
                MOVFP   Channel,WREG
                ANDLW   B'00000111'
                CALL    GetBitMask      ; '0' selects bit
                XORLW   0FFh
                 MOVLB  _Bank1          ; Select bank 1
                ANDWF   Port_C,w
                 MOVLB  _Bank0          ; Select bank 0

GLS_Fin:        BTFSC   ALUSTA,Z
                GOTO    ReceiverIsUp
                MOVLW   1
                IORLW   0
                GOTO    GetLineStatusRet
ReceiverIsUp:
                ANDLW   0
GetLineStatusRet:
                RETURN

NextPort:
                MOVFP   Channel,WREG
                ANDLW   B'11111000'
                SUBLW   B'00001000'
                BTFSS   ALUSTA,Z        ; check for Port_D
                GOTO    SelectPortError
;This is Port_D
                MOVFP   Channel,WREG
                ANDLW   B'00000111'
                SUBLW   _NumberOfChannels-8-1   ; =.4-1
                BTFSS   ALUSTA,C        ; C=0 if (-) - Range Error
                GOTO    SelectPortError
; Bit4 if channel=.8
; Bit5 if channel=.9
; Bit6 if channel=.10
; Bit7 if channel=.11
                MOVFP   Channel,WREG
                ANDLW   B'00000111'
                ADDLW   .4
                CALL    GetBitMask
                XORLW   0FFh
                 MOVLB  _Bank1          ; Select bank 1
                ANDWF   Port_D,w
                 MOVLB  _Bank0          ; Select bank 0
                GOTO    GLS_Fin

SelectPortError:
                ANDLW   0
                RETURN

;## C:13 ####################################################################
GetBitMask:     ;Get single bit mask according to bit number
                MOVPF   WREG,Offset

                MOVLW   07h+1
                SUBWF   Offset,w                        ;W:=State-nn
                BTFSC   ALUSTA,C
                GOTO    BitError                ;C=0 if (-)

                MOVLW   LOW Bit_Table1          ;
                ADDWF   Offset,f                ; Offset is [00..07h]
                MOVLW   HIGH Bit_Table1
                BTFSC   ALUSTA,C
                ADDLW   1
                MOVPF   WREG,PCLATH
                MOVFP   Offset,WREG
                MOVPF   WREG,PCL                ; load computed offset in PCL
Bit_Table1:

                RETLW   B'11111110'             ;0
                RETLW   B'11111101'             ;1
                RETLW   B'11111011'             ;2
                RETLW   B'11110111'             ;3
                RETLW   B'11101111'             ;4
                RETLW   B'11011111'             ;5
                RETLW   B'10111111'             ;6
                RETLW   B'01111111'             ;7
BitError:       RETLW   B'11111111'             ;Error

;############################################################

ToneGen:
                 BTFSS  Flag,_TonePresent
                 GOTO   SkipTone1
;Generating Tone 
                 INCF   TonePulseTime,f
                 MOVFP  TonePulseTime,WREG
                 SUBWF  ToneCountCN,w   ;CN-W=>W
                 BTFSC  ALUSTA,C
                 GOTO   SkipTone1
;In ToneCount>TonePulseTime then we're here
                 CLRF   TonePulseTime,f
;generate dialtone
;Find out which port
                MOVFP   Channel,WREG
                ANDLW   B'11111000'
                BTFSS   ALUSTA,Z        ; check for Port_B
                GOTO    GDT_NextPort
;This is Port_B
                MOVFP   Channel,WREG
                ANDLW   B'00000111'
                CALL    GetBitMask
                MOVPF   WREG,Mask
                XORLW   0FFh
                ANDWF   Port_B,w
                BTFSC   ALUSTA,Z
                GOTO    SetToneBitB
;Reset tone bit on port B
                MOVFP   Mask,WREG
                ANDWF   Port_B,f
                GOTO    TG1             ;Return
SetToneBitB:
                MOVFP   Mask,WREG
                XORLW   0FFh
                IORWF   Port_B,f
                GOTO    TG1             ;Return
GDT_NextPort:
                MOVFP   Channel,WREG
                ANDLW   B'11111000'
                SUBLW   B'00001000'
                BTFSS   ALUSTA,Z        ; check for Port_D
                GOTO    SelectPortError
;This is Port_D
                MOVFP   Channel,WREG
                ANDLW   B'00000111'
                SUBLW   _NumberOfChannels-8-1   ; =.4-1
                BTFSS   ALUSTA,C        ; C=0 if (-) - Range Error
                GOTO    SelectPortError
                MOVFP   Channel,WREG
                ANDLW   B'00000111'
                CALL    GetBitMask
                MOVPF   WREG,Mask
                XORLW   0FFh
                 MOVLB  _Bank1          ; Select bank 1
                ANDWF   Port_D,w
                 MOVLB  _Bank0          ; Select bank 0
                BTFSC   ALUSTA,Z
                GOTO    SetToneBitD
;Reset tone bit on port D
                MOVFP   Mask,WREG
                 MOVLB  _Bank1          ; Select bank 1
                ANDWF   Port_D,f
                 MOVLB  _Bank0          ; Select bank 0
                GOTO    TG1             ;Return
SetToneBitD:
                MOVFP   Mask,WREG
                XORLW   0FFh
                 MOVLB  _Bank1          ; Select bank 1
                IORWF   Port_D,f
                 MOVLB  _Bank0          ; Select bank 0
                GOTO    TG1             ;Return
SkipTone1:
                MOVLW   .16
                CALL    Delay
                GOTO    TG1
TG1:
                RETURN

WaitingForReceiverUp:
                CALL    GetLineStatus
                BTFSS   ALUSTA,Z
                GOTO    WaitingForReceiverUp2
;Receiver is Up if CPU goes here
                CALL    IncElapsedTime
                CALL    TimeoutCheck
                IORLW   0
                BTFSS   ALUSTA,Z
                GOTO    WaitingForReceiverUp1
;In ElapsedTime>Ready Timeout then we're here
                MOVLW   _WaitingForPulse
                MOVPF   WREG,State
                BSF     Flag,_TonePresent
                MOVLW   _DialToneCountCN
                MOVPF   WREG,ToneCountCN
                CALL    SetDigitTimeout
                CLRF    TonePulseTime,f
                GOTO    WaitingForReceiverUp1
WaitingForReceiverUp2:
                CALL    ClearElapsedTime
WaitingForReceiverUp1:
                MOVLW   .20
                CALL    Delay
                RETURN

WaitingForPulse:
                CALL    ToneGen
                CALL    GetLineStatus
                BTFSC   ALUSTA,Z
                GOTO    WaitingForPulse1
;if high voltage (got a pulse)
; clear dialtone low output level
                CALL    ClearDialTone
                
                MOVLW   _GotUpperLevel
                MOVPF   WREG,State
                BCF     Flag,_TonePresent
                CLRF    Digit,f
                CALL    ClearElapsedTime
                
WaitingForPulse1:
                RETURN

ClearDialTone:
;Find out which port
                MOVFP   Channel,WREG
                ANDLW   B'11111000'
                BTFSS   ALUSTA,Z        ; check for Port_B
                GOTO    CDT_NextPort
;This is Port_B
                MOVFP   Channel,WREG
                ANDLW   B'00000111'
                CALL    GetBitMask
                ANDWF   Port_B,f
                GOTO    CDT1            ;Return
CDT_NextPort:
                MOVFP   Channel,WREG
                ANDLW   B'11111000'
                SUBLW   B'00001000'
                BTFSS   ALUSTA,Z        ; check for Port_D
                GOTO    SelectPortError
;This is Port_D
                MOVFP   Channel,WREG
                ANDLW   B'00000001'
                CALL    GetBitMask
                 MOVLB  _Bank1          ; Select bank 1
                ANDWF   Port_D,f
                 MOVLB  _Bank0          ; Select bank 0
                GOTO    CDT1            ;Return
CDT1:
                RETURN

GotUpperLevel:
;Increment ElapsedTime
                CALL    IncElapsedTime
                CALL    GetLineStatus
                BTFSS   ALUSTA,Z
                GOTO    GotUpperLevel1
;if low voltage
                MOVLW   _GotLowerLevel
                MOVPF   WREG,State
                CALL    ClearElapsedTime
                BSF     Flag,_CheckDigitTimeout

                INCF    Digit,f
                MOVFP   Digit,WREG
                SUBLW   0Ah             ;W:=0Ah-W ;C=0 if (-)

                BTFSC   ALUSTA,C
                GOTO    GotUpperLevel1
;If > 10 pulses then error (too many pulses counted)
                MOVLW   _DigitOutOfRange
                MOVPF   WREG,State
                GOTO    GUL
GotUpperLevel1:
                CALL    TimeoutCheck
                IORLW   0
                BTFSS   ALUSTA,Z
                GOTO    GUL
;In ElapsedTime>Timeout then we're here
;Hang up
;if buffer not empty then halt (dialing finished)
                MOVLW   LCD_DataBuf+0
                ADDWF   Channel,w
                MOVPF   WREG,FSR0
                MOVPF   INDF0,WREG
                SUBLW   _MinusSign      ;'-'
                BTFSC   ALUSTA,Z
                GOTO    GUL0
                MOVLW   _Lockup
                MOVPF   WREG,State
                RETURN
GUL0:
                BCF     Flag,_TonePresent
                MOVLW   _Init           ;Go to the beginning
                MOVPF   WREG,State
GUL:
                RETURN

GotLowerLevel:
;Increment ElapsedTime
                CALL    IncElapsedTime
                CALL    SetNumberTimeout
                CALL    TimeoutCheck
                IORLW   0
                BTFSS   ALUSTA,Z
                GOTO    GL1

;In ElapsedTime>Number Timeout then we're here
                CALL    SetDigitTimeout
                MOVFP   NumberOfDigitsEntered,WREG
                SUBLW   1
                BTFSS   ALUSTA,Z
                GOTO    Conti1
                BTFSS   Flag,_FirstDigitIsOne
                GOTO    Conti1
;Dialed is '1' and number timeout expired
;????????
Conti1:
                MOVLW   1
                MOVPF   WREG,Digit
                MOVLW   _NumberIsDialed
                MOVPF   WREG,State

                GOTO    GLR             

GL1:
                CALL    SetDigitTimeout
                BTFSS   Flag,_CheckDigitTimeout
                GOTO    GL2
                CALL    TimeoutCheck
                IORLW   0
                BTFSS   ALUSTA,Z
                GOTO    GL2

;If ElapsedTime>Digit Timeout Value then we're here (Current digit is dialed)
                MOVFP   NumberOfDigitsEntered,WREG      ;0 if first
                IORLW   0
                BTFSS   ALUSTA,Z
                GOTO    Second1
;If first digit
; if first digit=1 then wait for second digit (0)
                MOVFP   Digit,WREG
                SUBLW   1
                BTFSC   ALUSTA,Z
                GOTO    Second  ;if first digit=1, wait for second one
;Finish dialing (0,2..9) of first (and the only) digit
                MOVFP   Digit,WREG
                SUBLW   .10     ;Check for '0'
                BTFSS   ALUSTA,Z
                GOTO    Findl1
                CLRF    Digit,f         
Findl1:
                MOVLW   Number
                MOVPF   WREG,FSR0
                MOVFP   Digit,WREG
                MOVWF   INDF0           ;(FSR0):=Digit
                INCF    NumberOfDigitsEntered,f
                MOVLW   _NumberIsDialed
                MOVPF   WREG,State
                GOTO    GLR

NumOutOfRange:
                MOVLW   _NumberOutOfRange
                MOVPF   WREG,State
                GOTO    GLR

Second:
;first digit is '1'
                BSF     Flag,_FirstDigitIsOne
Second1:
                MOVFP   NumberOfDigitsEntered,WREG      ;1 if second digit
                SUBLW   1
                BTFSS   ALUSTA,Z
                GOTO    Continue1

                MOVFP   Digit,WREG
                SUBLW   .10             ; check if '0' dialed - ten pulses
                BTFSC   ALUSTA,Z
                CLRF    Digit,f         ; Set digit to 'zero'

                MOVFP   Digit,WREG
                SUBLW   .5              ;if second digit is less or equal 5
                BTFSS   ALUSTA,C
                GOTO    NumOutOfRange   ;second digit is more than 5
;Second digit dialed is '0..5'          
                MOVLW   0Ah     ;number '10'
                ADDWF   Digit,w
                MOVPF   WREG,Digit

                MOVLW   Number
                MOVPF   WREG,FSR0
                MOVFP   Digit,WREG
                MOVPF   WREG,INDF0              ;(FSR0):=Digit
                MOVLW   _NumberIsDialed
                MOVWF   State
                GOTO    GLR

Continue1:
                BCF     Flag,_CheckDigitTimeout
                MOVLW   Number
                MOVPF   WREG,FSR0
                MOVFP   NumberOfDigitsEntered,WREG
                ADDWF   FSR0,f
                MOVFP   Digit,WREG
                MOVWF   INDF0           ;(FSR0):=Digit
                CLRF    Digit,f         ;Clear Counter for new digit
;for debugging
;Increment NumberOfDigitsEntered
                INCF    NumberOfDigitsEntered,f
                MOVFP   NumberOfDigitsEntered,WREG
                SUBLW   _MaxNumberOfDigits      ;MaxNumberOfDigits-NumberOfDigitsEntered
                BTFSC   ALUSTA,C
                GOTO    GL2
;In NumberOfDigitsEntered>_MaxNumberOfDigits then we're here
                MOVLW   _TooManyDigitsError
                MOVPF   WREG,State
                CALL    ClearElapsedTime        ;#
                GOTO    GLR
GL2:
                CALL    GetLineStatus
                BTFSC   ALUSTA,Z
                GOTO    GL3
;if high voltage

                MOVLW   _GotUpperLevel
                MOVPF   WREG,State
                CALL    ClearElapsedTime
GL3:
GLR:
                RETURN

DigitOutOfRange:
                CALL    GetLineStatus
                BTFSC   ALUSTA,Z
                RETURN
;if hang up then change state here
                MOVLW   _Init           ;Go to the beginning
                MOVPF   WREG,State
                RETURN

Confirmation:
                CALL    ToneGen
                CALL    GetLineStatus
                BTFSC   ALUSTA,Z
                GOTO    Confirmation1
;if high voltage (hung up or dial)
                GOTO    Confirmation2
Confirmation1:
                CALL    IncElapsedTime
                CALL    TimeoutCheck
                IORLW   0
                BTFSS   ALUSTA,Z
                RETURN
; if timeout of confirmation signal expired then disable signal
Confirmation2:
                BCF     Flag,_TonePresent
                MOVLW   _WaitForEnableButton
                MOVPF   WREG,State
                RETURN
Lockup:
;Do nothing - waiting for reset
                RETURN

WaitForEnableButton:
; Wait for enable signal by operator
;$$$ to be completed
;               CALL    GetLineStatus
;               BTFSC   ALUSTA,Z
;               GOTO    WFE1
;if hang up then change state to Lockup
;               MOVLW   _Lockup
;               MOVPF   WREG,State
;               RETURN
;WFE1:          
                CLRF    NumberOfDigitsEntered,f
                MOVLW   _WaitingForReceiverUp   ;_WaitingForPulse
                MOVPF   WREG,State
                CALL    ClearElapsedTime
                CALL    SetReadyTimeout
;               CALL    SetDigitTimeout
                RETURN
                        
NumberOutOfRange:
                CALL    GetLineStatus
                BTFSC   ALUSTA,Z
                RETURN
;if hang up
;Change state here
                MOVLW   _Init           ;Go to the beginning
                MOVPF   WREG,State
                RETURN

TooManyDigitsError:
                CALL    IncElapsedTime
                CALL    TimeoutCheck
                IORLW   0
                BTFSS   ALUSTA,Z
                RETURN
                CALL    ClearElapsedTime
                CALL    GetLineStatus
                BTFSC   ALUSTA,Z
                RETURN
;if hang up then change state here
                MOVLW   _Init           ;Go to the beginning
                MOVPF   WREG,State
                RETURN


;################# NumberIsDialed ##########################
NumberIsDialed:
                MOVLW   _Confirmation
                MOVPF   WREG,State
                BSF     Flag,_TonePresent
                MOVLW   _ConfirmToneCountCN
                MOVPF   WREG,ToneCountCN
                CALL    ClearElapsedTime
;Put number to LCD buffer
                MOVLW   LCD_DataBuf+0
                ADDWF   Channel,w
                MOVPF   WREG,FSR0
                MOVFP   Number+0,INDF0
                CALL    AsyncSend       ;Send Data to PC
                RETURN

;############## Clear Elapsed Time ###########################
ClearElapsedTime:
                CLRF    ElapsedTimeL,f
                CLRF    ElapsedTimeH,f
                CLRF    ElapsedTimeG,f
                RETURN

;############## Increment Elapsed Time ###########################
IncElapsedTime:
                INCFSZ  ElapsedTimeL,f
                GOTO    IE0
                INCFSZ  ElapsedTimeH,f
                GOTO    IE0
                INCF    ElapsedTimeG,f
IE0:
                RETURN

;############## Timeout Check ###########################
TimeoutCheck:
;Compare ElapsedTime And specified Time
;Compare highest bytes
                MOVFP   TimeoutG,WREG           ;
                SUBWF   ElapsedTimeG,w          ;W:=ElapsedTimeG-nn
                BTFSS   ALUSTA,C
                GOTO    TE_Exit                 ;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
                BTFSS   ALUSTA,Z
                GOTO    Timeout                 ;ElapsedTimeH>SpecifiedTimeH
;Compare higher bytes
                MOVFP   TimeoutH,WREG           ;
                SUBWF   ElapsedTimeH,w          ;W:=ElapsedTimeH-nn
                BTFSS   ALUSTA,C
                GOTO    TE_Exit                 ;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
                BTFSS   ALUSTA,Z
                GOTO    Timeout                 ;ElapsedTimeH>SpecifiedTimeH
CompareL:
;Compare lower bytes
                MOVFP   TimeoutL,WREG           ;
                SUBWF   ElapsedTimeL,w          ;W:=ElapsedTimeL-nn
                BTFSS   ALUSTA,C                ;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
                GOTO    TE_Exit
;If ElapsedTime>Timeout Value then we're here
Timeout:
                RETLW   0                       ; Timeout has been reached
TE_Exit:
                RETLW   1                       ; Timeout hasn't been reached
                RETURN

;################## LCD ######################
; 5-bit mode for HT1616 LCD

LCD_DisplayBuff:        
                BTFSC   LCD_Flag,_LCDisBeingUpdated
                GOTO    LCD_Process

;Check for timeout (Display is updated only when timeout expired)               
                CALL    IncLCD_Timeout
                CALL    LCD_TimeoutCheck
                IORLW   0
                BTFSS   ALUSTA,Z
                GOTO    Ret_LCD_Disp
;In ElapsedTime>Timeout then we're here

;Check for Heartbeat flag '-'
                BTFSS   LCD_Flag,_LCD_HeartBeat
                GOTO    ResetHeartBeat
;if HeartBeat flag is set
                BCF     LCD_Flag,_LCD_HeartBeat
                MOVLW   _MinusSign      ;'-'
                GOTO    HBContinue
ResetHeartBeat:
                BSF     LCD_Flag,_LCD_HeartBeat
                MOVLW   _SpaceSign      ;' '
HBContinue:
                MOVWF   LCD_DataBuf+.15         
;Clear LCD timer
                CLRF    LCD_TimerL,f
                CLRF    LCD_TimerH,f
                CLRF    LCD_TimerG,f
                CLRF    LCD_DigitsCounter,f

                BSF     LCD_Flag,_LCDisBeingUpdated             ;For LCD
;               RETURN
LCD_Process:
                MOVLW   LCD_DataBuf
                ADDWF   LCD_DigitsCounter,w
                MOVPF   WREG,FSR0
LCD_NextDigit:
                MOVFP   INDF0,WREG              ;W:=[FSR0]
                MOVPF   WREG,LCD_tmp
                CALL    LCD_DisplayDigit
                INCF    LCD_DigitsCounter,f
                MOVFP   LCD_DigitsCounter,WREG
                SUBLW   .16-1           ; for 16 digits
                BTFSC   ALUSTA,C        ;C=0 if (-)
                GOTO    Ret_LCD_Disp

                BCF     LCD_Flag,_LCDisBeingUpdated             ;For LCD
                CLRF    LCD_DigitsCounter,f

Ret_LCD_Disp:           
                RETURN

LCD_DisplayBuffInit:
                CLRF    LCD_TimerG,f
                CLRF    LCD_TimerH,f
                CLRF    LCD_TimerL,f
                BCF     LCD_Flag,_LCD_HeartBeat

                BCF     LCD_Flag,_LCDisBeingUpdated             ;For LCD
                CLRF    LCD_DigitsCounter,f
                RETURN


;Display current digit (displayed on the left; all other are shifted to the right)
LCD_DisplayDigit:
                MOVFP   LCD_tmp,WREG
                SUBLW   10h                     ;Max. allowed value
                BTFSS   ALUSTA,C
                GOTO    LCDerror                ;C=0 if (-)
                MOVFP   LCD_tmp,WREG
LCDok1:
                MOVPF   WREG,Offset
                CALL    LCD1
                MOVPF   WREG,LCD_tmp
                CALL    LCD_OutDigit
                RETURN  
LCDerror:       MOVLW   11h     ;'U'
                GOTO    LCDok1
LCD1:
                MOVLW   LOW LCD_Table1          ;
                ADDWF   Offset,f                ; Offset is [00..10h]
                MOVLW   HIGH LCD_Table1
                BTFSC   ALUSTA,C
                ADDLW   1
                MOVWF   PCLATH
                MOVFP   Offset,WREG
                MOVFP   WREG,PCL                        ; load computed offset in PCL
LCD_Table1:
                RETLW   B'00001010'             ;0      00
                RETLW   B'00000001'             ;1      01
                RETLW   B'00000010'             ;2      02
                RETLW   B'00000011'             ;3      03
                RETLW   B'00000100'             ;4      04
                RETLW   B'00000101'             ;5      05
                RETLW   B'00000110'             ;6      06
                RETLW   B'00000111'             ;7      07
                RETLW   B'00001000'             ;8      08
                RETLW   B'00001001'             ;9      09
                RETLW   B'00010000'             ;A      0A
                RETLW   B'00010001'             ;b      0B
                RETLW   B'00010010'             ;C      0C
                RETLW   B'00010011'             ;d      0D
                RETLW   B'00010100'             ;E      0E
                RETLW   B'00001011'             ;F      0F
                RETLW   B'00000000'             ;' '    10      ;_SpaceSign
                RETLW   B'00001111'             ;'-'    11      ;_MinusSign
                RETLW   B'00011100'             ;'U'    12
;#####################################################  
                
LCD_OutDigit:
                CALL    RiseDat
                CALL    RiseClk         
                BTFSS   LCD_tmp,4
                 CALL   DownDat
                CALL    DownClk         ;bit 4
                CALL    RiseDat
                CALL    RiseClk         
                BTFSS   LCD_tmp,3
                 CALL   DownDat
                CALL    DownClk         ;bit 3
                CALL    RiseDat
                CALL    RiseClk
                BTFSS   LCD_tmp,2
                 CALL   DownDat
                CALL    DownClk         ;bit 2
                CALL    RiseDat
                CALL    RiseClk
                BTFSS   LCD_tmp,1
                 CALL   DownDat
                CALL    DownClk         ;bit 1
                CALL    RiseDat
                CALL    RiseClk
                BTFSS   LCD_tmp,0
                 CALL   DownDat
                CALL    DownClk         ;bit 0

                CALL    DownDat
                RETURN

RiseDat:
                MOVLB   _Bank1          ; Select bank 1
                BSF     Port_E, LCD_Dat
                MOVLB   _Bank0          ; Select bank 0
                GOTO    LCD_SyncDelay

RiseClk:
                MOVLB   _Bank1          ; Select bank 1
                BSF     Port_E, LCD_Clk
                MOVLB   _Bank0          ; Select bank 0
                GOTO    LCD_SyncDelay

DownDat:
                MOVLB   _Bank1          ; Select bank 1
                BCF     Port_E, LCD_Dat
                MOVLB   _Bank0          ; Select bank 0
                GOTO    LCD_SyncDelay

DownClk:
                MOVLB   _Bank1          ; Select bank 1
                BCF     Port_E, LCD_Clk
                MOVLB   _Bank0          ; Select bank 0
                GOTO    LCD_SyncDelay
LCD_SyncDelay:
                MOVLW   _LCD_dly
                MOVPF   WREG,Offset
LCD_Dly:        
                DECFSZ  Offset,f
                GOTO    LCD_Dly
                RETURN

;###################################################################################
;Delay (in: WREG - delay value)
Delay:
                DECFSZ  WREG,f
                GOTO    Delay
                RETURN

;############## Increment Elapsed Time for LCD ###########################
IncLCD_Timeout:
                INCFSZ  LCD_TimerL,f
                GOTO    IE00
                INCFSZ  LCD_TimerH,f
                GOTO    IE00
                INCF    LCD_TimerG,f
IE00:
                RETURN
;############## Timeout Check for LCD ###########################
LCD_TimeoutCheck:
;Compare ElapsedTime And specified Time
;Compare highest bytes
                MOVLW   _LCD_TimeoutG
                SUBWF   LCD_TimerG,w            ;W:=LCDTimerG-nn
                BTFSS   ALUSTA,C
                GOTO    LCD_TE_Exit                     ;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
                BTFSS   ALUSTA,Z
                GOTO    LCD_Timeout                     ;ElapsedTimeH>SpecifiedTimeH
;Compare higher bytes
                MOVLW   _LCD_TimeoutH
                SUBWF   LCD_TimerH,w            ;W:=LCDTimerH-nn
                BTFSS   ALUSTA,C
                GOTO    LCD_TE_Exit                     ;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
                BTFSS   ALUSTA,Z
                GOTO    LCD_Timeout                     ;ElapsedTimeH>SpecifiedTimeH
LCD_CompareL:
;Compare lower bytes
                MOVLW   _LCD_TimeoutL
                SUBWF   LCD_TimerL,w            ;W:=LCD_TimerL-nn
                BTFSS   ALUSTA,C                ;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
                GOTO    LCD_TE_Exit
;If ElapsedTime>Timeout Value then we're here
LCD_Timeout:
                RETLW   0                       ; Timeout has been reached
LCD_TE_Exit:
                RETLW   1                       ; Timeout hasn't been reached
                RETURN

;#############################################################################
                END

