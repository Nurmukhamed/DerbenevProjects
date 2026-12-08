;--------------------------------------------------------------------
; Project: X\MD2
; Date: 2007-1010A
; compiled by MPLAB IDE v7.50
;--------------------------------------------------------------------
#define CLOCK D'11059200'*d'4'          ; HSPLL
;#define CLOCK D'11059200'

#define PIC18F6722 0xA5 ; just a number
#define PIC_TYPE PIC18F6722
#define BOOTLOADER_SIZE 0x2000
#define MDM_TRACE_TO_SERIAL2        0   ; only for testing
#define SELFTEST_MODE   0

; For PIC18 family
#define _NEXT_CMD       4       ; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL   2       ; length of BRA instruction for PIC18

#define VERSION_STRING01        '2'
#define VERSION_STRING02        '0'
#define VERSION_STRING03        '0'
#define VERSION_STRING04        '7'
#define VERSION_STRING05        '-'
#define VERSION_STRING06        '1'
#define VERSION_STRING07        '0'
#define VERSION_STRING08        '1'
#define VERSION_STRING09        '0'
#define VERSION_STRING10        'a'

;******************************************************************************
;                                                                             *
;    Files required:         P18F6722.INC                                     *
;                                                                             *
;******************************************************************************

        LIST P=18F6722, F=INHX32 ;directive to define processor and file format
#include <P18F6722.INC>  ;processor specific variable definitions

;******************************************************************************
;Configuration bits
; The __CONFIG directive defines configuration data within the .ASM file.
; The labels following the directive are defined in the P18F6722.INC file.
; The PIC18FX627/X722 Data Sheet explains the functions of the
; configuration bits.

;       __CONFIG _CONFIG1H, _OSC_HS_1H & _FCMEN_OFF_1H & _IESO_OFF_1H 
#if CLOCK ==D'11059200'
        CONFIG  OSC=HS
#else
#if CLOCK ==D'11059200'*D'4'
        CONFIG  OSC=HSPLL
#else
        ERROR   "Unsupported clock value"
#endif
#endif
        CONFIG  FCMEN=OFF
        CONFIG  IESO=OFF
;       __CONFIG _CONFIG2L, _PWRT_OFF_2L & _BOREN_OFF_2L & _BORV_46_2L
        CONFIG  PWRT=OFF
        CONFIG  BOREN=OFF

; 0=max, 3=min
        CONFIG  BORV=0
;       __CONFIG _CONFIG2H, _WDT_OFF_2H & _WDTPS_1_2H 
        CONFIG  WDT=OFF
        CONFIG  WDTPS=32768
#if PIC_TYPE==PIC18F6722
; _CONFIG3L is not implemented on PIC18F6722
;       __CONFIG _CONFIG3L, _MODE_MC_3L & _ADDRBW_ADDR8BIT_3L & _DATABW_DATA8BIT_3L & _WAIT_OFF_3L
#else
        __CONFIG _CONFIG3L, _MODE_MC_3L & _ADDRBW_ADDR8BIT_3L & _DATABW_DATA8BIT_3L & _WAIT_OFF_3L
#endif
#if PIC_TYPE==PIC18F6722
;       __CONFIG _CONFIG3H, _MCLRE_ON_3H & _LPT1OSC_OFF_3H
        CONFIG  MCLRE=ON
        CONFIG  LPT1OSC=OFF
; not implemented on PIC18F6722 & _ECCPMX_PORTH_3H & _CCP2MX_PORTBE_3H
#else
        __CONFIG _CONFIG3H, _MCLRE_ON_3H & _LPT1OSC_OFF_3H & _ECCPMX_PORTH_3H & _CCP2MX_PORTBE_3H
#endif
;       __CONFIG _CONFIG4L, _DEBUG_OFF_4L & _LVP_OFF_4L & _STVREN_OFF_4L & _BBSIZ_BB2K_4L & _XINST_OFF_4L
        CONFIG  DEBUG=OFF
        CONFIG  LVP=OFF
        CONFIG  STVREN=OFF
        CONFIG  BBSIZ=BB2K
        CONFIG  XINST=OFF
;       __CONFIG _CONFIG5L, _CP0_OFF_5L & _CP1_OFF_5L & _CP2_OFF_5L & _CP3_OFF_5L & _CP4_OFF_5L & _CP5_OFF_5L & _CP6_OFF_5L & _CP7_OFF_5L
        CONFIG  CP0=OFF, CP1=OFF, CP2=OFF, CP3=OFF, CP4=OFF, CP5=OFF, CP6=OFF, CP7=OFF
;       __CONFIG _CONFIG5H, _CPB_OFF_5H & _CPD_OFF_5H
        CONFIG  CPB=ON, CPD=OFF
;       __CONFIG _CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L & _WRT4_OFF_6L & _WRT5_OFF_6L & _WRT6_OFF_6L & _WRT7_OFF_6L
        CONFIG  WRT0=OFF, WRT1=OFF, WRT2=OFF, WRT3=OFF, WRT4=OFF, WRT5=OFF, WRT6=OFF, WRT7=OFF
;       __CONFIG _CONFIG6H, _WRTB_OFF_6H & _WRTC_OFF_6H & _WRTD_OFF_6H
        CONFIG  WRTB=OFF, WRTC=OFF, WRTD=OFF
;       __CONFIG _CONFIG7L, _EBTR0_OFF_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L & _EBTR4_OFF_7L & _EBTR5_OFF_7L & _EBTR6_OFF_7L & _EBTR7_OFF_7L
        CONFIG  EBTR0=OFF, EBTR1=OFF, EBTR2=OFF, EBTR3=OFF, EBTR4=OFF, EBTR5=OFF, EBTR6=OFF, EBTR7=OFF
;       __CONFIG _CONFIG7H, _EBTRB_OFF_7H & _DEVID1 & _IDLOC0
        CONFIG  EBTRB=ON

;--------------------------------------------------------------------
;Variable definitions
; These variables are only needed if low priority interrupts are used. 
; More variables may be needed to store other special function registers used
; in the interrupt routines.

#if 0
                CBLOCK  0x060
                WREG_TEMP       ;variable used for context saving 
                STATUS_TEMP     ;variable used for context saving
                BSR_TEMP        ;variable used for context saving
                ENDC

                CBLOCK  0x000
                EXAMPLE         ;example of a variable in access RAM
                ENDC
#endif
;--------------------------------------------------------------------
; Reset vector
; This code will start executing when a reset occurs.

                ORG     0x0000

                goto    StartBoot       ;MainStart               ;go to start of main code

;--------------------------------------------------------------------
#include                "const.asm"
#include                "ram.asm"
#include                "pins.asm"

;--------------------------------------------------------------------
;High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

                ORG     0x0008

                GOTO    Start_0x2000+_NEXT_CMD
;                GOTO    IntHandle       ; HighInt               ;go to high priority interrupt routine

;--------------------------------------------------------------------
;Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

                        ORG     0x0018
                        GOTO    Start_0x2000+_NEXT_CMD*2
;                        GOTO    IntHandleLow    ; not used - should never occur
                
;--------------------------------------------------------------------
                        ORG     0x0100
L0x0100:
                        GOTO    UpdateX_Entry           ; External entry - DO NOT modify this address location

;--------------------------------------------------------------------
PoweronInit:
; disable CCP
                CLRF    CCP1CON
                CLRF    CCP2CON
; initialize PORTG
                CLRF    LATG
                MOVLW   _Init_G
                MOVWF   TRISG
;
                BCF     TRISG,_TX1
; initialize PORTD
                CLRF    LATD
                MOVLW   _Init_D
                MOVWF   TRISD

                CLRF    LATE
                MOVLW   _Init_E
                MOVWF   TRISE
; 
                RETURN

#if 1
;--------------------------------------------------------------------
StartBoot:
;#include                "bootldr.asm"
#include                "bldr.asm"
#include                "bldr_mdm.asm"
#include                "b_st_led.asm"
                        GOTO    Start_0x2000
; check bootloader size
#if $>=BOOTLOADER_SIZE
    ERROR   "Bootloader is too big"
#endif
                        FILL    (RESET), (Start_0x2000-$)
;--------------------------------------------------------------------
; Bootloader:
#endif
                        ORG     BOOTLOADER_SIZE
Start_0x2000:
                        GOTO    MainStart           ; start
                        GOTO    IntHandle       ; IntHandleHigh
                        GOTO    IntHandleLow    ; not used - should never occur

;--------------------------------------------------------------------
;Start of main program
; The main program code is placed here.
MainStart:
                CLRWDT
                CLRF    INTCON
                MOVLW   0x5A
                MOVFF   WREG,NotUsed1
#if 0
                GOTO    JustTest
#endif

#if SELFTEST_MODE
                CALL    DisableInterrupts
                CALL    ResetRelays
                CALL    PoweronInit

                CALL    PoweronLED_Test

        CALL    ClearErrors
        CALL    SetDefaultsCommand

                CALL    AllLightsOn
                CALL    PoweronRAM_Test
                CALL    AllLightsOff

                CALL    InitSerial1
                CALL    InitSerial2

                        MOVLW   (TestVersionMessage>>D'16')&0xFF
                        MOVWF   TBLPTRU
                        MOVLW   HIGH    TestVersionMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     TestVersionMessage
                        MOVWF   TBLPTRL
                        CALL    T_DisplayMessage


; Display SRAM Test OK
                        MOVLW   (SRAM_TestFinishedMessage>>D'16')&0xFF
                        MOVWF   TBLPTRU
                        MOVLW   HIGH    SRAM_TestFinishedMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SRAM_TestFinishedMessage
                        MOVWF   TBLPTRL
                        CALL    T_DisplayMessage

                        CALL    T_DisplayCRLF

                        CALL    IO_LoopbackTest
                        CALL    EnableInterrupts

                CALL    DisableInterrupts
SelftestHalt:
;                BRA     SelftestHalt
                RESET

#endif  ; SELFTEST_MODE
;--------------------------------------------------------------------

                CALL    DisableInterrupts
                CALL    ResetRelays
                CALL    PoweronInit

                CALL    PoweronLED_Test

                CALL    AllLightsOn

                CALL    DisableInterrupts

                CALL    PoweronRAM_Test
                CALL    AllLightsOff

                CALL    EnableInterrupts

                CALL    InitSerial1_9600
                CALL    InitSerial2

#if 0
; DELETEME
        LFSR    FSR1,CommandStringBuffer
;SET MODEM_INIT_STRING=AT+MS=V22B,1,2400,2400,2400,2400
        MOVLW   'S'
        MOVWF   POSTINC1
        MOVLW   'E'
        MOVWF   POSTINC1
        MOVLW   'T'
        MOVWF   POSTINC1
        MOVLW   ' '
        MOVWF   POSTINC1
        MOVLW   'M'
        MOVWF   POSTINC1
        MOVLW   'O'
        MOVWF   POSTINC1
        MOVLW   'D'
        MOVWF   POSTINC1
        MOVLW   'E'
        MOVWF   POSTINC1
        MOVLW   'M'
        MOVWF   POSTINC1
        MOVLW   '_'
        MOVWF   POSTINC1
        MOVLW   'I'
        MOVWF   POSTINC1
        MOVLW   'N'
        MOVWF   POSTINC1
        MOVLW   'I'
        MOVWF   POSTINC1
        MOVLW   'T'
        MOVWF   POSTINC1
        MOVLW   '_'
        MOVWF   POSTINC1
        MOVLW   'S'
        MOVWF   POSTINC1
        MOVLW   'T'
        MOVWF   POSTINC1
        MOVLW   'R'
        MOVWF   POSTINC1
        MOVLW   'I'
        MOVWF   POSTINC1
        MOVLW   'N'
        MOVWF   POSTINC1
        MOVLW   'G'
        MOVWF   POSTINC1
        MOVLW   '='
        MOVWF   POSTINC1
        MOVLW   'A'
        MOVWF   POSTINC1
        MOVLW   'T'
        MOVWF   POSTINC1
        MOVLW   '+'
        MOVWF   POSTINC1
        MOVLW   'M'
        MOVWF   POSTINC1
        MOVLW   'S'
        MOVWF   POSTINC1
        MOVLW   '='
        MOVWF   POSTINC1
        MOVLW   'V'
        MOVWF   POSTINC1
        MOVLW   '2'
        MOVWF   POSTINC1
        MOVLW   '2'
        MOVWF   POSTINC1
        MOVLW   'B'
        MOVWF   POSTINC1
        MOVLW   ','
        MOVWF   POSTINC1
        MOVLW   '1'
        MOVWF   POSTINC1
        MOVLW   ','
        MOVWF   POSTINC1
        MOVLW   '2'
        MOVWF   POSTINC1
        MOVLW   '4'
        MOVWF   POSTINC1
        MOVLW   '0'
        MOVWF   POSTINC1
        MOVLW   '0'
        MOVWF   POSTINC1
        MOVLW   ','
        MOVWF   POSTINC1
        MOVLW   '2'
        MOVWF   POSTINC1
        MOVLW   '4'
        MOVWF   POSTINC1
        MOVLW   '0'
        MOVWF   POSTINC1
        MOVLW   '0'
        MOVWF   POSTINC1
        MOVLW   ','
        MOVWF   POSTINC1
        MOVLW   '2'
        MOVWF   POSTINC1
        MOVLW   '4'
        MOVWF   POSTINC1
        MOVLW   '0'
        MOVWF   POSTINC1
        MOVLW   '0'
        MOVWF   POSTINC1
        MOVLW   ','
        MOVWF   POSTINC1
        MOVLW   '2'
        MOVWF   POSTINC1
        MOVLW   '4'
        MOVWF   POSTINC1
        MOVLW   '0'
        MOVWF   POSTINC1
        MOVLW   '0'
        MOVWF   POSTINC1

        MOVLW   0x00
        MOVWF   POSTINC1
        
        CALL    CMD_POUT
        HALT
#endif

; check EEPROM signature
        CALL    VerifyIntEE_Checksum
        BZ      PFC01
        CALL    SetDefaultsHard
        CALL    SetDefaultsSoft
PFC01:
        CALL    DetectTerminalActivity
        BTFSC   STATUS,Z
EnterConfigMode:
        CALL    TerminalMenu
                CALL    PoweronLED_Test

Main:
;       *** main code goes here ***
                CALL    ProcessStatusLED_Init
                CALL    ReadSensorsInit

;                CALL    DEBUG_SerialTestInit

                CALL    CheckHostMode
                BZ      MainLoopLocalMode
;                BRA     MainLoopModemMode
;--------------------------------------------------------------------
; Modem (Remote) mode
;MainLoopModemMode:
                        CALL    InitSerial1
                        CALL    InitSerial2
                        CALL    ModemProcessInit
                        CALL    ReadSensorActionDataBuffer

                        MOVLW   _REMOTE_MODE
                        MOVFF   WREG,CurrentOperationMode
                        CALL    SetCMD_OutputDeviceToModem
MainLoopModemModeLoop:
                        CLRWDT
;                        CALL    MainLoopDelay
                        CALL    ProcessStatusLED
                        CALL    SensorTestModemMode

                        CALL    ModemProcess
                        BTFSC   ModemFlags,_EnterConfigMode
                        GOTO    EnterConfigMode

;                       CALL    DEBUG_SerialTest
                        GOTO    MainLoopModemModeLoop
;--------------------------------------------------------------------
MainLoopLocalMode:
                        CALL    InitSerial1
                        CALL    InitSerial2
                        CALL    ReadSensorActionDataBuffer

                        MOVLW   _LOCAL_MODE
                        MOVFF   WREG,CurrentOperationMode
                CALL    SetCMD_OutputDeviceToSerial1
                CALL    LocalProcessInit
MainLoopLocalModeLoop:
                CLRWDT
                CALL    MainLoopDelay
                CALL    ProcessStatusLED
                CALL    SensorTestLocalMode
;                CALL    FlushBuffersLocalMode
                CALL    LocalProcess
;                CALL    ModemProcess
;                CALL    DEBUG_SerialTest
                GOTO    MainLoopLocalModeLoop

#if 0
;--------------------------------------------------------------------
; Flush SERIAL1 and Serial2 buffers
FlushBuffersLocalMode:
                        CALL    RX_TX1
                        CALL    RX_TX2
;                        CALL    MRX_TX
                CALL    RX1_QueueStatusEmpty
                BZ      FlushBuffersLocalMode01 ; still no data from SERIAL1
                CALL    GetByteFromRX1_Queue
FlushBuffersLocalMode01:
                CALL    RX2_QueueStatusEmpty
                BZ      FlushBuffersLocalMode02 ; still no data from SERIAL2
                CALL    GetByteFromRX2_Queue
FlushBuffersLocalMode02:
                CALL    TX1_QueueStatusEmpty
                BNZ     FlushBuffersLocalMode             ; still data to be sent
                CALL    TX2_QueueStatusEmpty
                BNZ     FlushBuffersLocalMode             ; still data to be sent
                RETURN
#endif

;--------------------------------------------------------------------
#include        "cmd_rdr.asm"
;--------------------------------------------------------------------
#include        "ram_log.asm"
;--------------------------------------------------------------------
#include        "loc_proc.asm"
;--------------------------------------------------------------------
#include        "ext_ram.asm"
;--------------------------------------------------------------------
#include        "er_ser1.asm"
;--------------------------------------------------------------------
#include        "er_ser2.asm"

#include        "justtest.asm"
;--------------------------------------------------------------------
; const
_TildaNumber            EQU     D'5'
ExpectTildaInit:
                        MOVLW   0x00
                        MOVFF   WREG,ExpectTildaPointer
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if "~...~" detected
ExpectTilda:
; keep WREG
                        MOVFF   WREG,KeepW_01
                        SUBLW   '~'
                        BTFSS   STATUS,Z
                        BRA     ExpectTilda01
; tilda detected
                        MOVFF   ExpectTildaPointer,WREG
                        INCF    WREG,f
                        MOVFF   WREG,ExpectTildaPointer
                        SUBLW   _TildaNumber
                        BTFSC   STATUS,C
                        BRA     ExpectTildaRetNZ
; success
                        MOVFF   ExpectTildaPointer,WREG
                        DECF    WREG,f
                        MOVFF   WREG,ExpectTildaPointer
                        BRA     ExpectTildaRetZ
ExpectTilda01:
; another char
                        RCALL   ExpectTildaInit
ExpectTildaRetNZ:
                        BCF     STATUS,Z
                        BRA     ExpectTildaRet
ExpectTildaRetZ:
                        BSF     STATUS,Z
ExpectTildaRet:
                        MOVFF   KeepW_01,WREG   ; restore WREG
                        RETURN

#if 0
;--------------------------------------------------------------------
DEBUG_SerialTestInit:
                RETURN
;--------------------------------------------------------------------
DEBUG_SerialTest:
                CALL    RX_TX1
                CALL    RX_TX2

                CALL    RX1_QueueStatusEmpty
                BZ      DEBUG_SerialTest01  ; empty queue
                CALL    GetByteFromRX1_Queue
                CALL    PutByteToTX2_Queue
DEBUG_SerialTest01:

                CALL    RX2_QueueStatusEmpty
                BZ      DEBUG_SerialTest02  ; empty queue
                CALL    GetByteFromRX2_Queue
                CALL    PutByteToTX1_Queue
DEBUG_SerialTest02:

                RETURN
#endif

;--------------------------------------------------------------------
#include        "mdm_proc.asm"

;--------------------------------------------------------------------
SensorTestModemMode:
                        CALL    ReadSensors
#if 1
; scan SensorResultFlags for "activated" ports
                        MOVLW   D'1'
                        MOVWF   SensorNumber
SensorTestModemMode01:
                                MOVLW   HIGH    SensorResultFlags
                                MOVWF   FSR0H
                                DECF    SensorNumber,w
                                ADDLW   LOW     SensorResultFlags
                                MOVWF   FSR0L
                                BTFSC   STATUS,C
                                INCF    FSR0H,f

                        MOVF    INDF0,w
                        BTFSC   STATUS,Z
                        GOTO    SensorTestModemMode02
; set flag for ModemProcess
                        BSF     ModemProcessFlags,_InitiateOutgoingCall
; flag is set, log this event
                        CALL    LogSensorEventModem
                        CALL    ClearSensorResponse
SensorTestModemMode02:
                        INCF    SensorNumber,f
                        MOVLW   D'32'+1
                        SUBWF   SensorNumber,w
                        BTFSS   STATUS,Z
                        GOTO    SensorTestModemMode01
#endif
                        RETURN

;--------------------------------------------------------------------
SensorTestLocalMode:
                        CALL    ReadSensors
                        
; scan SensorResultFlags for "activated" ports
                        MOVLW   D'1'
                        MOVWF   SensorNumber
SensorTestLocalMode01:
                                MOVLW   HIGH    SensorResultFlags
                                MOVWF   FSR0H
                                DECF    SensorNumber,w
                                ADDLW   LOW     SensorResultFlags
                                MOVWF   FSR0L
                                BTFSC   STATUS,C
                                INCF    FSR0H,f

                        MOVF    INDF0,w
                        BTFSC   STATUS,Z
                        GOTO    SensorTestLocalMode02
; set flag for ModemProcess
                        BSF     ModemProcessFlags,_InitiateOutgoingCall
; flag is set, log this event
                        CALL    LogSensorEventLocal
                        CALL    ClearSensorResponse
SensorTestLocalMode02:
                        INCF    SensorNumber,f
                        MOVLW   D'32'+1
                        SUBWF   SensorNumber,w
                        BTFSS   STATUS,Z
                        GOTO    SensorTestLocalMode01

                        RETURN
;--------------------------------------------------------------------
; in: SensorNumber
LogSensorEventModem:
; check allowed modem process states
                        MOVLW   _ModemInConnected02
                        SUBWF   ModemProcessState,w
                        BZ      LogSensorEventModemDo
                        MOVLW   _ModemOutConnected02
                        SUBWF   ModemProcessState,w
                        BZ      LogSensorEventModemDo
                        BRA     LogSensorEventModemRet
LogSensorEventModemDo:
                        CALL    LogSensorEventLocal
LogSensorEventModemRet:
                        RETURN

;--------------------------------------------------------------------
LogSerialNumber:
; add serial number
                        MOVLW   HIGH    _EEi_SERIAL_NUMBER
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL_NUMBER
                        MOVWF   iEE_AddressL
                        CALL    IntEE_Read
                        MOVF    WREG,w          ; check for empty serial number
                        BZ      LogSerialNumberRet
                        MOVLW   '#'
                        CALL    CMD_SendChar
LogSensorEventLocal01a:
                        CALL    IntEE_Read
                        MOVF    WREG,w
                        BZ      LogSensorEventLocal01f
                        CALL    CMD_SendChar
                        CALL    IncIntEE_Address
                        BRA     LogSensorEventLocal01a
LogSensorEventLocal01f:
                        MOVLW   ':'
                        CALL    CMD_SendChar
LogSerialNumberRet:
                        RETURN
;--------------------------------------------------------------------
LogSiteID:
; check if SITE_ID is set
                        MOVLW   HIGH    _EEi_SITE_ID
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SITE_ID
                        MOVWF   iEE_AddressL
                        CALL    IntEE_Read
                        MOVF    WREG,w          ; check for end-of-string
                        BZ      LogSiteID_Ret

                        MOVLW   HIGH    _EEi_SITE_ID
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SITE_ID
                        MOVWF   iEE_AddressL
LogSensorEventLocal02a:
                        CALL    IntEE_Read
                        MOVF    WREG,w
                        BZ      LogSensorEventLocal02f
                        CALL    CMD_SendChar
                        CALL    IncIntEE_Address
                        BRA     LogSensorEventLocal02a
LogSensorEventLocal02f:
LogSiteID_Ret:
                        RETURN
;--------------------------------------------------------------------
; in: SensorNumber
LogSensorEventLocal:
                        CALL    LogSerialNumber
                        CALL    LogSiteID
                        MOVLW   '@'
                        CALL    CMD_SendChar
; add sensor name
                MOVF    SensorNumber,w
                CALL    CMD_DisplaySensorName
#if 0
;                MOVLW   ' '
;                CALL    CMD_SendChar
        MOVF    SensorNumber,w
        CALL    CMD_DisplayHexValue
#endif
                MOVLW   ':'
                CALL    CMD_SendChar
; add current (last) sensor status
        MOVF    SensorNumber,w
                CALL    ReadLastSensorState
                MOVLW   '0'
                BTFSS   STATUS,Z
                MOVLW   '1'
                CALL    CMD_SendChar

                MOVLW   CR
                CALL    CMD_SendChar
                MOVLW   LF
                CALL    CMD_SendChar

                CALL    CMD_FlushOut
                        RETURN
;--------------------------------------------------------------------
MainLoopDelay:
                        MOVLW   0xFF
                        MOVWF   DelayVal01
MainLoopDelay01:
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        DECFSZ  DelayVal01,f
                        BRA     MainLoopDelay01
                        RETURN

;--------------------------------------------------------------------
; in: WREG: sensor number
CMD_DisplaySensorName:
                        CALL    ReadSensorName
                        MOVLW   D'16'   ; length of name
                        MOVWF   ByteCounter
CMD_DisplaySensorName01:
                        CALL    IntEE_Read
                        MOVF    WREG,w
                        BZ      CMD_DisplaySensorName01f
                        CALL    CMD_SendChar
                        CALL    IncIntEE_Address
                        DECFSZ  ByteCounter,f
                        BNZ     CMD_DisplaySensorName01
; no end-of-string detected                        
                        MOVLW   _TooLongSensorName
                        GOTO    CriticalErrorAA
CMD_DisplaySensorName01f:
                        RETURN

;--------------------------------------------------------------------
; in: W:SensorNumber=01..32
; out: W=Action code
ReadSensorName:
                        MOVWF   temp
;       MOVF    SensorNumber,w
;       CALL    CMD_DisplayHexValue
;       MOVLW   ' '
;       CALL    CMD_SendChar
; range check
                        DECF    temp,w
                        SUBLW   D'32'-1
                        BC      ReadSensorName01
; range error
                        MOVLW   _SensorNumberIsOutOfRange01
                        GOTO    CriticalErrorAA ;Halt
;                        MOVLW   0x00    ; return code
;                        BRA     ReadSensorNameRet
ReadSensorName01:
                        DECF    temp,f  ; valid range is: 00..D'31'

                        MOVLW   (SensorNameTable>>D'16')&0xFF
                        MOVWF   TBLPTRU
                        MOVLW   HIGH    SensorNameTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SensorNameTable
                        MOVWF   TBLPTRL

                        MOVF    temp,w
                        ADDWF   TBLPTRL,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRH,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRU,f

                        MOVF    temp,w
                        ADDWF   TBLPTRL,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRH,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRU,f

                        TBLRD   *+
                        MOVF    TABLAT,w
                        MOVWF   iEE_AddressL

                        TBLRD   *+
                        MOVF    TABLAT,w
                        MOVWF   iEE_AddressH

                        CALL    IntEE_Read
;       MOVLW   0x00
ReadSensorNameRet:
                        RETURN

;--------------------------------------------------------------------
SensorNameTable:
                                DW      _EEi_SENSOR_ID01  ; 00
                                DW      _EEi_SENSOR_ID02
                                DW      _EEi_SENSOR_ID03
                                DW      _EEi_SENSOR_ID04
                                DW      _EEi_SENSOR_ID05
                                DW      _EEi_SENSOR_ID06
                                DW      _EEi_SENSOR_ID07
                                DW      _EEi_SENSOR_ID08
                                DW      _EEi_SENSOR_ID09
                                DW      _EEi_SENSOR_ID10
                                DW      _EEi_SENSOR_ID11
                                DW      _EEi_SENSOR_ID12
                                DW      _EEi_SENSOR_ID13
                                DW      _EEi_SENSOR_ID14
                                DW      _EEi_SENSOR_ID15
                                DW      _EEi_SENSOR_ID16
                                DW      _EEi_SENSOR_ID17
                                DW      _EEi_SENSOR_ID18
                                DW      _EEi_SENSOR_ID19
                                DW      _EEi_SENSOR_ID20
                                DW      _EEi_SENSOR_ID21
                                DW      _EEi_SENSOR_ID22
                                DW      _EEi_SENSOR_ID23
                                DW      _EEi_SENSOR_ID24
                                DW      _EEi_SENSOR_ID25
                                DW      _EEi_SENSOR_ID26
                                DW      _EEi_SENSOR_ID27
                                DW      _EEi_SENSOR_ID28
                                DW      _EEi_SENSOR_ID29
                                DW      _EEi_SENSOR_ID30
                                DW      _EEi_SENSOR_ID31
                                DW      _EEi_SENSOR_ID32

;--------------------------------------------------------------------
ReadSensorsInit:
; clear flag for ModemProcess
                        BCF     ModemProcessFlags,_InitiateOutgoingCall
; clear flags area
                                MOVLW   HIGH    SensorResultFlags
                                MOVWF   FSR0H
                                MOVLW   LOW     SensorResultFlags
                                MOVWF   FSR0L

                                MOVLW   D'32'
                                MOVWF   temp
ReadSensorsInit01:
                                CLRF    POSTINC0
                                DECFSZ  temp,f
                                BRA     ReadSensorsInit01

; first read - "previous"
                                CALL    ReadInputs
; copy InputPortsArea to PrevSensorStateBuffer
                                MOVLW   HIGH    InputPortsArea
                                MOVWF   FSR0H
                                MOVLW   LOW     InputPortsArea
                                MOVWF   FSR0L

                                MOVLW   HIGH    PrevSensorStateBuffer
                                MOVWF   FSR1H
                                MOVLW   LOW     PrevSensorStateBuffer
                                MOVWF   FSR1L
; 32 channels = 4 bytes
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1
; first read - "current"
                                CALL    ReadInputs
; copy InputPortsArea to CurrentSensorStateBuffer
                                MOVLW   HIGH    InputPortsArea
                                MOVWF   FSR0H
                                MOVLW   LOW     InputPortsArea
                                MOVWF   FSR0L

                                MOVLW   HIGH    CurrentSensorStateBuffer
                                MOVWF   FSR1H
                                MOVLW   LOW     CurrentSensorStateBuffer
                                MOVWF   FSR1L
; 32 channels = 4 bytes
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1
;
                                CALL    ResetSensorCounters
                                RETURN

;--------------------------------------------------------------------
; Reads data from EEPROM to PIC Memory for faster access
ReadSensorActionDataBuffer:

                                MOVLW   HIGH    SensorActionDataBuffer
                                MOVWF   FSR1H
                                MOVLW   LOW     SensorActionDataBuffer
                                MOVWF   FSR1L
                                MOVLW   0x01
                                MOVWF   SensorNumber
ReadSensorActionDataBuffer01:
                                MOVF    SensorNumber,w
                                CALL    ReadSensorActionFromEE
                                MOVWF   POSTINC1
                                INCF    SensorNumber,f
                                MOVLW   D'32'+1
                                SUBWF   SensorNumber,w
                                BNZ     ReadSensorActionDataBuffer01
                                RETURN

;--------------------------------------------------------------------
; in: W:SensorNumber=01..32
; out: W=Action code
ReadSensorAction:
                                MOVWF   temp
; range check
                        SUBLW   D'32'
                        BC      ReadSensorAction01
; range error
                        MOVLW   _SensorNumberIsOutOfRange02
                        GOTO    CriticalErrorAA ;Halt
ReadSensorAction01:
                        DECF    temp,f  ; valid range is: 00..D'31'
                                MOVLW   LOW     SensorActionDataBuffer
                                ADDWF   temp,w
                                MOVWF   FSR1L
                                MOVLW   HIGH    SensorActionDataBuffer
                                MOVWF   FSR1H
                                MOVLW   0x00
                                ADDWFC  FSR1H,f
; get result
                                MOVF    INDF1,w

                                RETURN
;--------------------------------------------------------------------
; in: W:SensorNumber=01..32
; out: W=Action code
ReadSensorActionFromEE:
                        MOVWF   temp
; range check
                        DECF    temp,w
                        SUBLW   D'32'-1
                        BC      ReadSensorActionFromEE_01
; range error
                        MOVLW   _SensorNumberIsOutOfRange03
                        GOTO    CriticalErrorAA ;Halt
ReadSensorActionFromEE_01:
                        DECF    temp,f  ; valid range is: 00..D'31'

                        MOVLW   (SensorActionTable>>D'16')&0xFF
                        MOVWF   TBLPTRU
                        MOVLW   HIGH    SensorActionTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SensorActionTable
                        MOVWF   TBLPTRL

                        MOVF    temp,w
                        ADDWF   TBLPTRL,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRH,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRU,f

                        MOVF    temp,w
                        ADDWF   TBLPTRL,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRH,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRU,f

                        TBLRD   *+
                        MOVF    TABLAT,w
                        MOVWF   iEE_AddressL

                        TBLRD   *+
                        MOVF    TABLAT,w
                        MOVWF   iEE_AddressH

                        GOTO    IntEE_Read

;--------------------------------------------------------------------
SensorActionTable:
                        DW      _EEi_SENSOR_RESPONSE01  ; 00
                        DW      _EEi_SENSOR_RESPONSE02
                        DW      _EEi_SENSOR_RESPONSE03
                        DW      _EEi_SENSOR_RESPONSE04
                        DW      _EEi_SENSOR_RESPONSE05
                        DW      _EEi_SENSOR_RESPONSE06
                        DW      _EEi_SENSOR_RESPONSE07
                        DW      _EEi_SENSOR_RESPONSE08
                        DW      _EEi_SENSOR_RESPONSE09
                        DW      _EEi_SENSOR_RESPONSE10
                        DW      _EEi_SENSOR_RESPONSE11
                        DW      _EEi_SENSOR_RESPONSE12
                        DW      _EEi_SENSOR_RESPONSE13
                        DW      _EEi_SENSOR_RESPONSE14
                        DW      _EEi_SENSOR_RESPONSE15
                        DW      _EEi_SENSOR_RESPONSE16
                        DW      _EEi_SENSOR_RESPONSE17
                        DW      _EEi_SENSOR_RESPONSE18
                        DW      _EEi_SENSOR_RESPONSE19
                        DW      _EEi_SENSOR_RESPONSE20
                        DW      _EEi_SENSOR_RESPONSE21
                        DW      _EEi_SENSOR_RESPONSE22
                        DW      _EEi_SENSOR_RESPONSE23
                        DW      _EEi_SENSOR_RESPONSE24
                        DW      _EEi_SENSOR_RESPONSE25
                        DW      _EEi_SENSOR_RESPONSE26
                        DW      _EEi_SENSOR_RESPONSE27
                        DW      _EEi_SENSOR_RESPONSE28
                        DW      _EEi_SENSOR_RESPONSE29
                        DW      _EEi_SENSOR_RESPONSE30
                        DW      _EEi_SENSOR_RESPONSE31
                        DW      _EEi_SENSOR_RESPONSE32
#if 1
;--------------------------------------------------------------------
ResetSensorCounters:
                        LFSR    FSR0,SensorCounters
                        MOVLW   D'32'   ; number of Input ports
                        MOVWF   temp
ResetSensorCounters01:
                        CLRF    POSTINC0
                        DECFSZ  temp,f
                        BRA     ResetSensorCounters01
#if 1
; clear flag
                        BCF     ModemProcessFlags,_InitiateOutgoingCall
#endif

                        RETURN
;--------------------------------------------------------------------
; in: CurrentSensorStateBuffer, PrevSensorStateBuffer - bits
; out: SensorCounters - counters
UpdateSensorCounters:
                        MOVLW   HIGH    CurrentSensorStateBuffer
                        MOVWF   FSR0H
                        MOVLW   LOW     CurrentSensorStateBuffer
                        MOVWF   FSR0L

                        MOVLW   HIGH    PrevSensorStateBuffer
                        MOVWF   FSR1H
                        MOVLW   LOW     PrevSensorStateBuffer
                        MOVWF   FSR1L
; channels 1-8
                        MOVF    POSTINC0,w
                        XORWF   POSTINC1,w
                        MOVFF   WREG,SensorDiffFlags+0
; channels 9-16
                        MOVF    POSTINC0,w
                        XORWF   POSTINC1,w
                        MOVFF   WREG,SensorDiffFlags+1
; channels 17-24
                        MOVF    POSTINC0,w
                        XORWF   POSTINC1,w
                        MOVFF   WREG,SensorDiffFlags+2
; channels 25-32
                        MOVF    POSTINC0,w
                        XORWF   POSTINC1,w
                        MOVFF   WREG,SensorDiffFlags+3
; 
                        MOVLW   HIGH    SensorDiffFlags
                        MOVWF   FSR0H
                        MOVLW   LOW     SensorDiffFlags
                        MOVWF   FSR0L

                        MOVLW   HIGH    SensorCounters
                        MOVWF   FSR1H
                        MOVLW   LOW     SensorCounters
                        MOVWF   FSR1L
; 
                        MOVLW   D'32'
                        MOVWF   TempCounter
UpdateSensorCounters01:
                        MOVLW   0x01
                        MOVWF   BitMask
UpdateSensorCounters02:
                        MOVF    BitMask,w
                        ANDWF   INDF0,w
                        BZ      UpdateSensorCounters03  ; skip
; increment counter, prevent oveflow to from 0xFF to 0x00
                        INCF    INDF1,f
                        BTFSC   STATUS,Z
                        DECF    INDF1,f
UpdateSensorCounters03:
; next channel
                        MOVF    POSTINC1,w      ; dummy read
                        BCF     STATUS,C
                        RLCF    BitMask,f
                        BNC     UpdateSensorCounters02
                        MOVF    POSTINC0,w      ; dummy read
                        DECFSZ  TempCounter,f
                        BRA     UpdateSensorCounters01
                        RETURN
;--------------------------------------------------------------------
; out: SensorResultFlags
; mod: SensorNumberTemp
ReadSensors:
; copy "current" to "previous"
                                MOVLW   HIGH    CurrentSensorStateBuffer
                                MOVWF   FSR0H
                                MOVLW   LOW     CurrentSensorStateBuffer
                                MOVWF   FSR0L

                                MOVLW   HIGH    PrevSensorStateBuffer
                                MOVWF   FSR1H
                                MOVLW   LOW     PrevSensorStateBuffer
                                MOVWF   FSR1L
; 32 channels = 4 bytes
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1

; current read
                                CALL    ReadInputs
; copy InputPortsArea to CurrentSensorStateBuffer
                                MOVLW   HIGH    InputPortsArea
                                MOVWF   FSR0H
                                MOVLW   LOW     InputPortsArea
                                MOVWF   FSR0L

                                MOVLW   HIGH    CurrentSensorStateBuffer
                                MOVWF   FSR1H
                                MOVLW   LOW     CurrentSensorStateBuffer
                                MOVWF   FSR1L
; 32 channels = 4 bytes
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1
                                MOVF    POSTINC0,w
                                MOVWF   POSTINC1
; Update SensorCounters == count ANY transitions
                CALL    UpdateSensorCounters

; check REQUIRED sensor transition
                        MOVLW   D'1'
                        MOVWF   SensorNumberTemp
ReadSensorsLoop:
                        MOVF    SensorNumberTemp,w
                        CALL    ReadSensorAction
;        MOVLW   0x01    ; $$$ ANY CHANGE -just for testing
                        MOVWF   SensorAction

                        MOVF    SensorNumberTemp,w
                        CALL    SensorResponse

                        INCF    SensorNumberTemp,f
                        MOVLW   D'32'+1
                        SUBWF   SensorNumberTemp,w
                        BNC     ReadSensorsLoop

;       CALL    DisplayInputsHex
;       CALL    T_DisplayCRLF
                        RETURN
#endif
;--------------------------------------------------------------------
; increment result, prevent rollover to 0x00 (keep maximum 0xFF)
SetResultFlag:
                        INCF    INDF0,f
                        BTFSC   STATUS,Z
                        DECF    INDF0,f
                        RETURN

;--------------------------------------------------------------------
; in: SensorNumber = D'01'..D'32'
; out: SensorResultFlags area cleared (according to SensorNumber)
ClearSensorResponse:
                                MOVLW   HIGH    SensorResultFlags
                                MOVWF   FSR0H
                                DECF    SensorNumber,w
                                ADDLW   LOW     SensorResultFlags
                                MOVWF   FSR0L
                                BTFSC   STATUS,C
                                INCF    FSR0H
                        CLRF    INDF0
                        RETURN

;--------------------------------------------------------------------
; in: W:SensorNumber = D'01'..D'32'
;     SensorAction = 0x00 - none, 0x01 - any (LOW-to-HIGH or HIGH-to-LOW),
;                    0x02 - HIGH-to-LOW, 0x03 - LOW-to-HIGH
; in: PrevSensorStateBuffer
; in: CurrentSensorStateBuffer
; out: zero flag is set is response is ACTIVE (selected action detected)
; out: SensorResultFlags area updated on success
SensorResponse:
                MOVWF   SensorNumberTemp2
                MOVWF   temp
; range check
                        DECF    temp,w
                        SUBLW   D'32'-1
                        BC      SensorResponse01
; error
                        MOVLW   _SensorNumberIsOutOfRange04
                        GOTO    CriticalErrorAA ;Halt
SensorResponse01:                       
                        DECF    temp,w
                        RRCF    WREG,f
                        RRCF    WREG,f
                        RRCF    WREG,f
                        ANDLW   0x03
                        MOVWF   temp

                        MOVLW   HIGH    PrevSensorStateBuffer
                        MOVWF   FSR0H
                        MOVLW   LOW     PrevSensorStateBuffer
                        ADDWF   temp,w
                        MOVWF   FSR0L
                        BTFSC   STATUS,C
                        INCF    FSR0H,f

                        MOVLW   HIGH    CurrentSensorStateBuffer
                        MOVWF   FSR1H
                        MOVLW   LOW     CurrentSensorStateBuffer
                        ADDWF   temp,w
                        MOVWF   FSR1L
                        BTFSC   STATUS,C
                        INCF    FSR1H,f

                        DECF    SensorNumberTemp2,w
                        ANDLW   0x07
                        CALL    GetBitMask
                        MOVWF   BitMask

                        MOVLW   0x00
                        SUBWF   SensorAction,w
                        BTFSC   STATUS,Z
                        GOTO    SensorResponseNoAction
                        MOVLW   0x01
                        SUBWF   SensorAction,w
                        BTFSC   STATUS,Z
                        GOTO    SensorResponseAnyAction
                        MOVLW   0x02
                        SUBWF   SensorAction,w
                        BTFSC   STATUS,Z
                        GOTO    SensorResponseH2L_Action
                        MOVLW   0x03
                        SUBWF   SensorAction,w
                        BTFSC   STATUS,Z
                        GOTO    SensorResponseL2H_Action
; unexpected value
                        MOVLW   _ResponseTypeIsUnsupported
                        GOTO    CriticalErrorHalt
SensorResponseNoAction:
                        GOTO    SensorResponseRetNone
SensorResponseAnyAction:
                        MOVF    INDF0,w
                        XORWF   INDF1,w
                        ANDWF   BitMask,w
                        BNZ     SensorResponseActive
                        GOTO    SensorResponseRetNone
SensorResponseH2L_Action:
                        MOVLW   0xFF
                        XORWF   INDF1,w
                        ANDWF   INDF0,w
                        ANDWF   BitMask,w
                        BNZ     SensorResponseActive
                        GOTO    SensorResponseRetNone
SensorResponseL2H_Action:
                        MOVLW   0xFF
                        XORWF   INDF0,w
                        ANDWF   INDF1,w
                        ANDWF   BitMask,w
                        BNZ     SensorResponseActive
                        GOTO    SensorResponseRetNone
SensorResponseActive:
                        MOVLW   HIGH    SensorResultFlags
                        MOVWF   FSR0H
                        DECF    SensorNumberTemp2,w
                        ADDLW   LOW     SensorResultFlags
                        MOVWF   FSR0L
                        BTFSC   STATUS,C
                        INCF    FSR0H,f
                        CALL    SetResultFlag
SensorResponseRetActive:
                        BSF     STATUS,Z
                        RETLW   0x00
SensorResponseRetNone:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
; in: SensorNumber = D'1'..D'32'
; out: zero flag
ReadLastSensorState:
; $$$ range check
;                       MOVWF   SensorNumber
                                DECF    SensorNumber,w
                                RRCF    WREG,w
                                RRCF    WREG,w
                                RRCF    WREG,w
                                ANDLW   0x03
                                MOVWF   temp

                                MOVLW   HIGH    CurrentSensorStateBuffer
                                MOVWF   FSR1H
                                MOVLW   LOW     CurrentSensorStateBuffer
                                ADDWF   temp,w
                                MOVWF   FSR1L
                                BTFSC   STATUS,C
                                INCF    FSR1H,f

                                DECF    SensorNumber,w
                                ANDLW   0x07
                                CALL    GetBitMask
;                               MOVWF   BitMask

;                               MOVF    INDF1,w
                                ANDWF   INDF1,w

                        RETURN

;--------------------------------------------------------------------
#include        "st_led.asm"
;--------------------------------------------------------------------
ProcessStatusLED_Init:
                        MOVLW   _StatusLED_Ready
ProcessStatusLED01:
                        MOVWF   StatusLED_State
                        INCF    WREG,w                  ; just to force reload
                        MOVWF   StatusLED_StatePrev
; 
                        CALL    UpdateStatusLED
                        RETURN
;--------------------------------------------------------------------
SetStatusLED_Off:
                        MOVLW   _StatusLED_Off
                        GOTO    ProcessStatusLED01
;--------------------------------------------------------------------
SetStatusLED_Ready:
                        MOVLW   _StatusLED_Ready
                        GOTO    ProcessStatusLED01

;--------------------------------------------------------------------
; out: zero flag is set if OK
VerifyIntEE_Checksum:
                        CALL    IntEE_Init
                        MOVLW   HIGH    _EEi_Checksum
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_Checksum
                        MOVWF   iEE_AddressL

                        CALL    IntEE_Read
                        SUBLW   HIGH    _EEi_ChecksumValue
                        BNZ     VerifyIntEE_ChecksumErr

                        CALL    IncIntEE_Address

                        CALL    IntEE_Read
                        SUBLW   LOW     _EEi_ChecksumValue
                        BNZ     VerifyIntEE_ChecksumErr
;VerifyEE_ChecksumOk:
                        BSF     STATUS,Z
                        RETLW   0x00
VerifyIntEE_ChecksumErr:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
; Clear last error code in EEPROM
ClearErrors:
                        CALL    IntEE_Init
                        MOVLW   HIGH    _EEi_LastError
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_LastError
                        MOVWF   iEE_AddressL

                        MOVLW   0x00
                        CALL    IntEE_Write
                        RETURN

;--------------------------------------------------------------------
SetDefaultsCommand:
; if EEPROM signature is incorrect then "hard" initialization.
                        CALL    VerifyIntEE_Checksum
                        BTFSS   STATUS,Z
                        CALL    SetDefaultsHard
; "soft" initialization anyway
                        CALL    SetDefaultsSoft
                        RETURN

;--------------------------------------------------------------------
; Set hardware configuration parameters to their defaults, 
;  update intEEPROM signature
SetDefaultsHard:
; set default serial number to ""
                        MOVLW   _EEi_SERIAL_NUMBER_Length
                        MOVWF   ByteCounter

                        MOVLW   HIGH    _EEi_SERIAL_NUMBER
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL_NUMBER
                        MOVWF   iEE_AddressL
SetDefaultsHard01:
                        CALL    IntEE_WriteZeroInc
                        DECFSZ  ByteCounter,f
                        BRA     SetDefaultsHard01
; set SYSTEM_PASSWORD to ""
                        MOVLW   _PasswordLength
                        MOVWF   ByteCounter

                        MOVLW   HIGH    _EEi_SYSTEM_PASSWORD
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SYSTEM_PASSWORD
                        MOVWF   iEE_AddressL
SetDefaultsHard02:
                        CALL    IntEE_WriteZeroInc
                        DECFSZ  ByteCounter,f
                        BRA     SetDefaultsHard02
; set default HOST_MODE to 0x01 (REMOTE)
                        MOVLW   HIGH    _EEi_HOST_MODE
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_HOST_MODE
                        MOVWF   iEE_AddressL
                        MOVLW   0x01
                        CALL    IntEE_Write
; set default modem init string
                        MOVLW   HIGH    _EEi_MODEM_INIT_STRING
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_MODEM_INIT_STRING
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; clear flag to allow normal operations
                        MOVLW   HIGH    _EEi_UpdateX_Flag
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_UpdateX_Flag
                        MOVWF   iEE_AddressL
                        MOVLW   0xFF            ; Active is LOW
                        CALL    IntEE_Write
; $$$ to do many things


; write valid EEPROM signature
                        CALL    IntEE_Init

                        MOVLW   HIGH    _EEi_Checksum
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_Checksum
                        MOVWF   iEE_AddressL

                        MOVLW   HIGH    _EEi_ChecksumValue
                        CALL    IntEE_Write
                        CALL    IncIntEE_Address
                        MOVLW   LOW     _EEi_ChecksumValue
                        CALL    IntEE_Write
;                       CALL    IncIntEE_Address
                        RETURN
;--------------------------------------------------------------------
; Set hardware configuration parameters to their defaults
SetDefaultsSoft:
#if 0
; ONLY FOR TESTING - Delete later!!!
; set default DIALOUT_STRING to "ATDT22"
                        MOVLW   HIGH    _EEi_DIALOUT_STRING
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_DIALOUT_STRING
                        MOVWF   iEE_AddressL
                        MOVLW   'A'
                        CALL    IntEE_WriteInc
                        MOVLW   'T'
                        CALL    IntEE_WriteInc
                        MOVLW   'D'
                        CALL    IntEE_WriteInc
                        MOVLW   'T'
                        CALL    IntEE_WriteInc
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc

; set default EEi_PASSWORD_TO_SEB to "PaSsWoRd"
                        MOVLW   HIGH    _EEi_PASSWORD_TO_SEB
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_PASSWORD_TO_SEB
                        MOVWF   iEE_AddressL
                        MOVLW   'P'
                        CALL    IntEE_WriteInc
                        MOVLW   'a'
                        CALL    IntEE_WriteInc
                        MOVLW   'S'
                        CALL    IntEE_WriteInc
                        MOVLW   's'
                        CALL    IntEE_WriteInc
                        MOVLW   'W'
                        CALL    IntEE_WriteInc
                        MOVLW   'o'
                        CALL    IntEE_WriteInc
                        MOVLW   'R'
                        CALL    IntEE_WriteInc
                        MOVLW   'd'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc

; set default EEi_PASSWORD_FROM_SEB to "123"
                        MOVLW   HIGH    _EEi_PASSWORD_FROM_SEB
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_PASSWORD_FROM_SEB
                        MOVWF   iEE_AddressL
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        MOVLW   '3'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc

; set initial SITE_ID
                        MOVLW   HIGH    _EEi_SITE_ID
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SITE_ID
                        MOVWF   iEE_AddressL
                        MOVLW   'T'
                        CALL    IntEE_WriteInc
                        MOVLW   'E'
                        CALL    IntEE_WriteInc
                        MOVLW   'S'
                        CALL    IntEE_WriteInc
                        MOVLW   'T'
                        CALL    IntEE_WriteInc
                        MOVLW   '_'
                        CALL    IntEE_WriteInc
                        MOVLW   'S'
                        CALL    IntEE_WriteInc
                        MOVLW   'I'
                        CALL    IntEE_WriteInc
                        MOVLW   'T'
                        CALL    IntEE_WriteInc
                        MOVLW   'E'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
#endif
#if 1
; set initial SITE_ID
                        MOVLW   HIGH    _EEi_SITE_ID
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SITE_ID
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set default DIALOUT_STRING to "AT"
                        MOVLW   HIGH    _EEi_DIALOUT_STRING
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_DIALOUT_STRING
                        MOVWF   iEE_AddressL
                        MOVLW   'A'
                        CALL    IntEE_WriteInc
                        MOVLW   'T'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc

; set default EEi_PASSWORD_TO_SEB to ""
                        MOVLW   HIGH    _EEi_PASSWORD_TO_SEB
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_PASSWORD_TO_SEB
                        MOVWF   iEE_AddressL
                        CALL    IntEE_WriteZeroInc

; set default EEi_PASSWORD_FROM_SEB to ""
                        MOVLW   HIGH    _EEi_PASSWORD_FROM_SEB
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_PASSWORD_FROM_SEB
                        MOVWF   iEE_AddressL
                        CALL    IntEE_WriteZeroInc
#endif
; set default EEi_SERIAL1_BAUDRATE to "9600"
                        MOVLW   HIGH    _EEi_SERIAL1_BAUDRATE
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL1_BAUDRATE
                        MOVWF   iEE_AddressL
                        MOVLW   '9'
                        CALL    IntEE_WriteInc
                        MOVLW   '6'
                        CALL    IntEE_WriteInc
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set default EEi_SERIAL1_SPBRG to "9600"
                        MOVLW   HIGH    _EEi_SERIAL1_SPBRG_H
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL1_SPBRG_H
                        MOVWF   iEE_AddressL
                        MOVLW   HIGH (CLOCK/D'9600'/D'16'-1)
                        CALL    IntEE_Write

                        MOVLW   HIGH    _EEi_SERIAL1_SPBRG_L
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL1_SPBRG_L
                        MOVWF   iEE_AddressL
                        MOVLW   LOW (CLOCK/D'9600'/D'16'-1)
                        CALL    IntEE_Write
; set default EEi_SERIAL2_BAUDRATE to "9600"
                        MOVLW   HIGH    _EEi_SERIAL2_BAUDRATE
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL2_BAUDRATE
                        MOVWF   iEE_AddressL
                        MOVLW   '9'
                        CALL    IntEE_WriteInc
                        MOVLW   '6'
                        CALL    IntEE_WriteInc
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set default EEi_SERIAL2_SPBRG to "9600"
                        MOVLW   HIGH    _EEi_SERIAL2_SPBRG_H
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL2_SPBRG_H
                        MOVWF   iEE_AddressL
                        MOVLW   HIGH (CLOCK/D'9600'/D'16'-1)
                        CALL    IntEE_Write

                        MOVLW   HIGH    _EEi_SERIAL2_SPBRG_L
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL2_SPBRG_L
                        MOVWF   iEE_AddressL
                        MOVLW   LOW (CLOCK/D'9600'/D'16'-1)
                        CALL    IntEE_Write
; set initial _EEi_SENSOR_ID01
                        MOVLW   HIGH    _EEi_SENSOR_ID01
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID01
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID02
                        MOVLW   HIGH    _EEi_SENSOR_ID02
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID02
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID03
                        MOVLW   HIGH    _EEi_SENSOR_ID03
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID03
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        MOVLW   '3'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID04
                        MOVLW   HIGH    _EEi_SENSOR_ID04
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID04
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        MOVLW   '4'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID05
                        MOVLW   HIGH    _EEi_SENSOR_ID05
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID05
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        MOVLW   '5'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID06
                        MOVLW   HIGH    _EEi_SENSOR_ID06
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID06
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        MOVLW   '6'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID07
                        MOVLW   HIGH    _EEi_SENSOR_ID07
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID07
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        MOVLW   '7'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID01
                        MOVLW   HIGH    _EEi_SENSOR_ID08
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID08
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        MOVLW   '8'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID09
                        MOVLW   HIGH    _EEi_SENSOR_ID09
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID09
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        MOVLW   '9'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID10
                        MOVLW   HIGH    _EEi_SENSOR_ID10
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID10
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID11
                        MOVLW   HIGH    _EEi_SENSOR_ID11
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID11
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID12
                        MOVLW   HIGH    _EEi_SENSOR_ID12
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID12
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID13
                        MOVLW   HIGH    _EEi_SENSOR_ID13
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID13
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        MOVLW   '3'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID14
                        MOVLW   HIGH    _EEi_SENSOR_ID14
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID14
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        MOVLW   '4'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID15
                        MOVLW   HIGH    _EEi_SENSOR_ID15
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID15
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        MOVLW   '5'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID16
                        MOVLW   HIGH    _EEi_SENSOR_ID16
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID16
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        MOVLW   '6'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID17
                        MOVLW   HIGH    _EEi_SENSOR_ID17
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID17
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        MOVLW   '7'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID18
                        MOVLW   HIGH    _EEi_SENSOR_ID18
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID18
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        MOVLW   '8'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID19
                        MOVLW   HIGH    _EEi_SENSOR_ID19
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID19
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        MOVLW   '9'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID20
                        MOVLW   HIGH    _EEi_SENSOR_ID20
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID20
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID21
                        MOVLW   HIGH    _EEi_SENSOR_ID21
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID21
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID22
                        MOVLW   HIGH    _EEi_SENSOR_ID22
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID22
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID23
                        MOVLW   HIGH    _EEi_SENSOR_ID23
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID23
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        MOVLW   '3'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID24
                        MOVLW   HIGH    _EEi_SENSOR_ID24
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID24
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        MOVLW   '4'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID25
                        MOVLW   HIGH    _EEi_SENSOR_ID25
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID25
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        MOVLW   '5'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID26
                        MOVLW   HIGH    _EEi_SENSOR_ID26
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID26
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        MOVLW   '6'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID27
                        MOVLW   HIGH    _EEi_SENSOR_ID27
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID27
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        MOVLW   '7'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID28
                        MOVLW   HIGH    _EEi_SENSOR_ID28
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID28
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        MOVLW   '8'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID29
                        MOVLW   HIGH    _EEi_SENSOR_ID29
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID29
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        MOVLW   '9'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID30
                        MOVLW   HIGH    _EEi_SENSOR_ID30
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID30
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '3'
                        CALL    IntEE_WriteInc
                        MOVLW   '0'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID31
                        MOVLW   HIGH    _EEi_SENSOR_ID31
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID31
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '3'
                        CALL    IntEE_WriteInc
                        MOVLW   '1'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc
; set initial _EEi_SENSOR_ID32
                        MOVLW   HIGH    _EEi_SENSOR_ID32
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_ID32
                        MOVWF   iEE_AddressL
                        CALL    SetSensorName
                        MOVLW   '3'
                        CALL    IntEE_WriteInc
                        MOVLW   '2'
                        CALL    IntEE_WriteInc
                        CALL    IntEE_WriteZeroInc

; set initial DIALOUT_RETRIES
                        MOVLW   HIGH    _EEi_DIALOUT_RETRIES
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_DIALOUT_RETRIES
                        MOVWF   iEE_AddressL
                        MOVLW   0x03
                        CALL    IntEE_Write

; set initial CONFIG_PASSWORD=""
                        MOVLW   _PasswordLength
                        MOVWF   ByteCounter

                        MOVLW   HIGH    _EEi_CONFIG_PASSWORD
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_CONFIG_PASSWORD
                        MOVWF   iEE_AddressL
SetDefaultsSoft01:
                        CALL    IntEE_WriteZeroInc
                        DECFSZ  ByteCounter,f
                        BRA             SetDefaultsSoft01

; set initial SENSOR_RESPONSE01 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE01
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE01
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE02 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE02
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE02
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE03 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE03
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE03
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE04 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE04
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE04
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE05 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE05
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE05
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE06 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE06
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE06
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE07 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE07
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE07
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE08 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE08
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE08
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE09 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE09
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE09
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE10 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE10
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE10
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE11 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE11
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE11
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE12 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE12
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE12
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE13 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE13
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE13
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE14 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE14
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE14
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE15 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE15
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE15
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE16 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE16
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE16
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE17 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE17
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE17
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE18 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE18
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE18
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE19 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE19
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE19
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE20 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE20
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE20
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE21 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE21
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE21
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE22 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE22
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE22
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE23 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE23
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE23
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE24 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE24
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE24
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE25 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE25
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE25
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE26 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE26
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE26
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE27 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE27
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE27
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE28 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE28
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE28
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE29 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE29
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE29
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE30 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE30
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE30
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE31 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE31
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE31
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set initial SENSOR_RESPONSE32 to none (0x00)
                        MOVLW   HIGH    _EEi_SENSOR_RESPONSE32
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SENSOR_RESPONSE32
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write

                        RETURN

;--------------------------------------------------------------------
IntEE_WriteZeroInc:
                        MOVLW   0x00
                        CALL    IntEE_Write
                        CALL    IncIntEE_Address
                        RETURN
;--------------------------------------------------------------------
IntEE_WriteInc:
                        CALL    IntEE_Write
                        CALL    IncIntEE_Address
                        RETURN

;--------------------------------------------------------------------
; Set "SENSOR_" name
SetSensorName:
                        MOVLW   "S"
                        CALL    IntEE_WriteInc
                        MOVLW   "E"
                        CALL    IntEE_WriteInc
                        MOVLW   "N"
                        CALL    IntEE_WriteInc
                        MOVLW   "S"
                        CALL    IntEE_WriteInc
                        MOVLW   "O"
                        CALL    IntEE_WriteInc
                        MOVLW   "R"
                        CALL    IntEE_WriteInc
                        MOVLW   "_"
                        CALL    IntEE_WriteInc
                        RETURN

;--------------------------------------------------------------------
ShowRelaysCommand:
                        CALL    CMD_DisplayCRLF
                        MOVLW   HIGH    RelayRegisterArea
                        MOVWF   FSR0H
                        MOVLW   LOW     RelayRegisterArea
                        MOVWF   FSR0L

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue
                        RETURN

;--------------------------------------------------------------------
EEPROM_Test:
                        CALL    DisableInterrupts
#if 1
; only for testing
                        CALL    IntEE_Init
                        CLRF    iEE_AddressH
                        CLRF    iEE_AddressL
                MOVLW   0x55
                        CALL    IntEE_Write
                        CALL    IncIntEE_Address
                MOVLW   0xAA
                        CALL    IntEE_Write
                        CALL    IncIntEE_Address
                MOVLW   0x01
                        CALL    IntEE_Write
                        CALL    IncIntEE_Address
                MOVLW   0x02
                        CALL    IntEE_Write
                        CALL    IncIntEE_Address
                MOVLW   0x03
                        CALL    IntEE_Write
                        CALL    IncIntEE_Address

;                       CALL    IntEE_Read
#endif
                        HALT
;--------------------------------------------------------------------
; I/O ports loopback test
IO_LoopbackTest:
                        CALL    ResetRelays
; Display starting message
;                       CALL    InitSerial1
;                       CALL    EnableInterrupts
IO_LoopbackTestContinue:
; Display welcome message
                        MOVLW   HIGH    IO_LoopbackMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     IO_LoopbackMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage

                        CALL    CMD_DisplayCRLF
                        CALL    CMD_FlushOut
; Initialize variables
                        CLRF    FailuresCounter
                        CLRF    SuccessesCounter

                        MOVLW   D'1'
                        MOVWF   RelayNumberTest

IO_LoopbackTestLoop:
                        MOVF    RelayNumberTest,w
                        CALL    ActivateRelay
; Delay
                        CALL    Delay100ms
; Display "Expected:"
                        MOVLW   'E'
                        CALL    CMD_SendChar
                        MOVLW   'x'
                        CALL    CMD_SendChar
                        MOVLW   'p'
                        CALL    CMD_SendChar
                        MOVLW   'e'
                        CALL    CMD_SendChar
                        MOVLW   'c'
                        CALL    CMD_SendChar
                        MOVLW   't'
                        CALL    CMD_SendChar
                        MOVLW   'e'
                        CALL    CMD_SendChar
                        MOVLW   'd'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar

                        MOVLW   HIGH    RelayRegisterArea
                        MOVWF   FSR0H
                        MOVLW   LOW     RelayRegisterArea
                        MOVWF   FSR0L

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        CALL    ExtensionBoardPresenseCheck
                        BTFSS   STATUS,Z
                        BRA     IO_LoopbackTestRetC1

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue
IO_LoopbackTestRetC1:
; Display ' '
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        CALL    CMD_FlushOut

; Display "Actual:"
                        MOVLW   'A'
                        CALL    CMD_SendChar
                        MOVLW   'c'
                        CALL    CMD_SendChar
                        MOVLW   't'
                        CALL    CMD_SendChar
                        MOVLW   'u'
                        CALL    CMD_SendChar
                        MOVLW   'a'
                        CALL    CMD_SendChar
                        MOVLW   'l'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar

                        CALL    DisplayInputsHex
; Display ' '
                        MOVLW   ' '
                        CALL    CMD_SendChar
; Display "Result:"
                        MOVLW   'R'
                        CALL    CMD_SendChar
                        MOVLW   'e'
                        CALL    CMD_SendChar
                        MOVLW   's'
                        CALL    CMD_SendChar
                        MOVLW   'u'
                        CALL    CMD_SendChar
                        MOVLW   'l'
                        CALL    CMD_SendChar
                        MOVLW   't'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
; verify
                        CALL    VerifyIO_Test
                        BZ      IO_LoopbackTestRetPass
;IO_LoopbackTestRetFail:
                        INCF    FailuresCounter,f
                        MOVLW   'F'
                        CALL    CMD_SendChar
                        MOVLW   'A'
                        CALL    CMD_SendChar
                        MOVLW   'I'
                        CALL    CMD_SendChar
                        MOVLW   'L'
                        CALL    CMD_SendChar
                        BRA     IO_LoopbackTestRetC2
IO_LoopbackTestRetPass:
                        INCF    SuccessesCounter,f
                        MOVLW   'P'
                        CALL    CMD_SendChar
                        MOVLW   'A'
                        CALL    CMD_SendChar
                        MOVLW   'S'
                        CALL    CMD_SendChar
                        MOVLW   'S'
                        CALL    CMD_SendChar
                        BRA     IO_LoopbackTestRetC2
IO_LoopbackTestRetC2:
; next line
                        CALL    CMD_DisplayCRLF
                        CALL    CMD_FlushOut

                        MOVF    RelayNumberTest,w
                        CALL    DeactivateRelay
                        CALL    Delay100ms

                                INCF    RelayNumberTest,f
                                MOVLW   D'64'+1
                                BTFSS   STATUS,Z
                                MOVLW   D'32'+1
                                SUBWF   RelayNumberTest,w
                                BTFSS   STATUS,C
                                BRA     IO_LoopbackTestLoop             ; BNC
; all done
                        CALL    ResetRelays
; Display Results
                        MOVLW   'O'
                        CALL    CMD_SendChar
                        MOVLW   'K'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVF    SuccessesCounter,w
                        CALL    DisplayDecimal

                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'F'
                        CALL    CMD_SendChar
                        MOVLW   'A'
                        CALL    CMD_SendChar
                        MOVLW   'I'
                        CALL    CMD_SendChar
                        MOVLW   'L'
                        CALL    CMD_SendChar
                        MOVLW   'E'
                        CALL    CMD_SendChar
                        MOVLW   'D'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
; next line
                        MOVF    FailuresCounter,w
                        CALL    DisplayDecimal
                        CALL    CMD_DisplayCRLF
                        CALL    CMD_FlushOut
IO_LoopbackTestRet:
                        RETURN
;--------------------------------------------------------------------
; in: WREG - data to display
DisplayDecimal:
                        MOVWF   BinL
                        CLRF    BinH
                        CALL    Bin2BCD ; result is: bcd1, bcd2, bcd3 (MSB to LSB)
; skip leading '0'
                        BCF     Flag,_Success
                        MOVF    bcd1,w
                        BZ      DisplayDecimal01
                        BSF     Flag,_Success
                        CALL    CMD_DisplayHexValue
DisplayDecimal01:
                        BTFSC   Flag,_Success
                        BRA     DisplayDecimal01a
                        MOVF    bcd2,w
                        BZ      DisplayDecimal02
                        BSF     Flag,_Success
DisplayDecimal01a:
                        CALL    CMD_DisplayHexValue
DisplayDecimal02:
; last byte
                        BTFSC   Flag,_Success
                        BRA     DisplayDecimal02a
                        MOVLW   0xF0
                        ANDWF   bcd3,w
                        BZ      DisplayDecimal03
                        BSF     Flag,_Success
DisplayDecimal02a:
                        SWAPF   bcd3,w
                        ANDLW   0x0F
                        CALL    CMD_DisplayHex01T                ; 4 bits as hex char
DisplayDecimal03:
                        MOVF    bcd3,w
                        ANDLW   0x0F
                        CALL    CMD_DisplayHex01T                ; 4 bits as hex char

                        RETURN

;--------------------------------------------------------------------
; Binary to BCD converter
; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (MSB to LSB)
; used RAM locations: bin1, bin2, bcd1, bcd2, bcd3, temp
Bin2BCD:
                        movlw .16 
                        movwf temp
                        clrf bcd1
                        clrf bcd2
                        clrf bcd3
                        BRA     BIN2BCD_Start
adjdec:
                        movlw 0x33
                        addwf bcd1,f
                        addwf bcd2,f
                        addwf bcd3,f

                        movlw 0x03
                        btfss bcd1,3
                        subwf bcd1,f
                        btfss bcd2,3
                        subwf bcd2,f
                        btfss bcd3,3
                        subwf bcd3,f

                        movlw 0x30
                        btfss bcd1,7
                        subwf bcd1,f
                        btfss bcd2,7
                        subwf bcd2,f
                        btfss bcd3,7
                        subwf bcd3,f

BIN2BCD_Start:
                        rlcf BinL,f
                        rlcf BinH,f
                        rlcf bcd3,f
                        rlcf bcd2,f
                        rlcf bcd1,f
                        decfsz temp,f
                        BRA     adjdec

; we have BCD result in bcd1,bcd2,bcd3 (MSB to LSB)
                        RETURN

;--------------------------------------------------------------------
; Compare InputPortsArea and RelayRegisterArea
; out: zero flag is set if success
; mod: FSR0, FSR1
VerifyIO_Test:
                                MOVLW   HIGH    InputPortsArea
                                MOVWF   FSR0H
                                MOVLW   LOW             InputPortsArea
                                MOVWF   FSR0L

                                MOVLW   HIGH    RelayRegisterArea
                                MOVWF   FSR1H
                                MOVLW   LOW             RelayRegisterArea
                                MOVWF   FSR1L

                        MOVF    POSTINC0,w
                        SUBWF   POSTINC1,w
                        BNZ             VerifyIO_TestFail

                        MOVF    POSTINC0,w
                        SUBWF   POSTINC1,w
                        BNZ             VerifyIO_TestFail

                        MOVF    POSTINC0,w
                        SUBWF   POSTINC1,w
                        BNZ             VerifyIO_TestFail

                        MOVF    POSTINC0,w
                        SUBWF   POSTINC1,w
                        BNZ             VerifyIO_TestFail

                        CALL    ExtensionBoardPresenseCheck
                        BTFSS   STATUS,Z
                        BRA             VerifyIO_TestPass

                        MOVF    POSTINC0,w
                        SUBWF   POSTINC1,w
                        BNZ             VerifyIO_TestFail

                        MOVF    POSTINC0,w
                        SUBWF   POSTINC1,w
                        BNZ             VerifyIO_TestFail

                        MOVF    POSTINC0,w
                        SUBWF   POSTINC1,w
                        BNZ             VerifyIO_TestFail

                        MOVF    POSTINC0,w
                        SUBWF   POSTINC1,w
                        BNZ             VerifyIO_TestFail

                        BRA             VerifyIO_TestPass
VerifyIO_TestFail:
                                BCF             STATUS,Z
                                RETLW   0xFF
VerifyIO_TestPass:
                                BSF             STATUS,Z
                                RETLW   0x00
;--------------------------------------------------------------------
DisplayInputsHex:
                                CALL    ReadInputs

                                MOVLW   HIGH    InputPortsArea
                                MOVWF   FSR0H
                                MOVLW   LOW     InputPortsArea
                                MOVWF   FSR0L

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        CALL    ExtensionBoardPresenseCheck
                        BTFSS   STATUS,Z
                        BRA     DisplayInputsHexRet

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue
DisplayInputsHexRet:
                        CALL    CMD_FlushOut
                        RETURN

;--------------------------------------------------------------------
ER_Test:
                CALL    InitSerial2
#if 1
TTT_Loop:
                CALL    RX_TX1
                CALL    RX1_QueueStatusEmpty
                BZ      TTT01
                CALL    GetByteFromRX1_Queue
                CALL    PutByteToTX1_Queue
                SUBLW   ESC
                BTFSC   STATUS,Z
                RETURN
TTT01:
                CALL    RX_TX2
                CALL    RX2_QueueStatusEmpty
                BZ      TTT02
                CALL    GetByteFromRX2_Queue
                CALL    PutByteToTX2_Queue
                SUBLW   ESC
                BTFSC   STATUS,Z
                RETURN
TTT02:
                BRA     TTT_Loop

#endif
                        MOVLW   HIGH    ER_TestWelcomeMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ER_TestWelcomeMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage

                 CALL    ER_Serial1_Init
;                        CALL    ER_Init
;                        CALL    ER_CheckStatusEmpty
;                        BNZ     ER_TestError01

ER_TestLoop:
                        CALL    GetByteFromCMD
                        BTFSC   STATUS,Z
                        GOTO    ER_TestLoop     ; ER_TestLoopRet        ; timeout
                        MOVFF   WREG,ER_TestTempWrite   ; keep value
                        MOVWF   TempChar
                        SUBLW   ESC
                        BTFSC   STATUS,Z
                        GOTO    ER_TestLoopRet
; check for BS
                        MOVLW   BS
                        SUBWF   TempChar,w
                        BZ      ER_TestLoopBS
; write data
                        MOVLW   'W'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_TestTempWrite,WREG
                        CALL    CMD_DisplayHexValue             ; show W
                        MOVFF   ER_TestTempWrite,WREG
                CALL    iER_PutByteToRX1_Queue
                CALL    ShowData
;                        CALL    ER_PutByte                      ; WRITE
                        BZ      ER_TestLoopWriteOverflow
; display written data

                        BRA     ER_TestLoopNext
ER_TestLoopWriteOverflow:
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'O'
                        CALL    CMD_SendChar
                        MOVLW   'V'
                        CALL    CMD_SendChar
                        MOVLW   'F'
                        CALL    CMD_SendChar
                        BRA     ER_TestLoopNext
ER_TestError01:
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'E'
                        CALL    CMD_SendChar
                        MOVLW   '0'
                        CALL    CMD_SendChar
                        MOVLW   '1'
                        CALL    CMD_SendChar
                        BRA     ER_TestLoopNext
ER_TestLoopBS:
                        MOVLW   'R'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                CALL    ER_GetByteFromRX1_Queue
                        BZ      ER_TestLoopReadZ
                CALL    ShowData
;                        CALL    CMD_DisplayHexValue
                        CALL    CMD_FlushOut
                        BRA     ER_TestLoopNext
ER_TestLoopReadZ:
                        MOVLW   '-'
                        CALL    CMD_SendChar
                        MOVLW   '-'
                        CALL    CMD_SendChar
ER_TestLoopNext:
                        MOVLW   CR
                        CALL    CMD_SendChar
                        MOVLW   LF
                        CALL    CMD_SendChar
                        CALL    CMD_FlushOut
                        BRA     ER_TestLoop
ER_TestLoopRead01a:
                        MOVLW   HIGH    ER_TestError01_Message
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ER_TestError01_Message
                        MOVWF   TBLPTRL
                        BRA     ER_TestErrorNxt
ER_TestErrorNxt:
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut
                        BRA     ER_TestErrorRet
ER_TestErrorRet:
ER_TestLoopRet:
                        RETURN

;--------------------------------------------------------------------
ShowData:
; keep WREG
                        MOVFF   WREG,ER_TempData
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'R'
                        CALL    CMD_SendChar
                        MOVLW   'd'
                        CALL    CMD_SendChar
                        MOVLW   '.'
                        CALL    CMD_SendChar
                        MOVLW   'P'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   Data00,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   Data01,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   Data02,WREG
                        CALL    CMD_DisplayHexValue
                        MOVLW   '_'
                        CALL    CMD_SendChar
                        MOVFF   ER_TempData,WREG
                        CALL    CMD_DisplayHexValue
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   CR
                        CALL    CMD_SendChar
                        MOVLW   LF
                        CALL    CMD_SendChar
                        CALL    CMD_FlushOut
; restore WREG
                        MOVFF   ER_TempData,WREG
                        RETURN

;--------------------------------------------------------------------
ShowParamsRd:
; keep WREG
                        MOVFF   WREG,ER_TempData
;                       MOVLW   CR
;                        CALL    CMD_SendChar
;                       MOVLW   LF
;                        CALL    CMD_SendChar
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'R'
                        CALL    CMD_SendChar
                        MOVLW   'd'
                        CALL    CMD_SendChar
                        MOVLW   '.'
                        CALL    CMD_SendChar
                        MOVLW   'P'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_DataPointerG,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_DataPointerH,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_DataPointerL,WREG
                        CALL    CMD_DisplayHexValue
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'C'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_DataCounterG,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_DataCounterH,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_DataCounterL,WREG
                        CALL    CMD_DisplayHexValue

#if 1
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'A'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                MOVFF   SRAM_AddressG,WREG
                        CALL    CMD_DisplayHexValue
                MOVFF   SRAM_AddressH,WREG
                        CALL    CMD_DisplayHexValue
                MOVFF   SRAM_AddressL,WREG
                        CALL    CMD_DisplayHexValue
#endif

                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'D'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_TempData,WREG
                        CALL    CMD_DisplayHexValue
                        MOVLW   CR
                        CALL    CMD_SendChar
                        MOVLW   LF
                        CALL    CMD_SendChar
                        CALL    CMD_FlushOut
; restore WREG
                        MOVFF   ER_TempData,WREG
                        RETURN

;--------------------------------------------------------------------
ShowParamsRX1i:
; keep WREG
                        MOVFF   WREG,ER_TempData
;                       MOVLW   CR
;                        CALL    CMD_SendChar
;                       MOVLW   LF
;                        CALL    CMD_SendChar
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'R'
                        CALL    CMD_SendChar
                        MOVLW   'd'
                        CALL    CMD_SendChar
                        MOVLW   '.'
                        CALL    CMD_SendChar
                        MOVLW   'P'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_Serial1_RX_DataPointerG,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_Serial1_RX_DataPointerH,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_Serial1_RX_DataPointerL,WREG
                        CALL    CMD_DisplayHexValue
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'C'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_Serial1_RX_DataCounterG,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_Serial1_RX_DataCounterH,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_Serial1_RX_DataCounterL,WREG
                        CALL    CMD_DisplayHexValue

#if 1
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'A'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                MOVFF   iSRAM_AddressG,WREG
                        CALL    CMD_DisplayHexValue
                MOVFF   iSRAM_AddressH,WREG
                        CALL    CMD_DisplayHexValue
                MOVFF   iSRAM_AddressL,WREG
                        CALL    CMD_DisplayHexValue
#endif

                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'D'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_TempData,WREG
                        CALL    CMD_DisplayHexValue
                        MOVLW   CR
                        CALL    CMD_SendChar
                        MOVLW   LF
                        CALL    CMD_SendChar
                        CALL    CMD_FlushOut
; restore WREG
                        MOVFF   ER_TempData,WREG
                        RETURN
;--------------------------------------------------------------------
ShowParamsRX1:
; keep WREG
                        MOVFF   WREG,ER_TempData
;                       MOVLW   CR
;                        CALL    CMD_SendChar
;                       MOVLW   LF
;                        CALL    CMD_SendChar
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'R'
                        CALL    CMD_SendChar
                        MOVLW   'd'
                        CALL    CMD_SendChar
                        MOVLW   '.'
                        CALL    CMD_SendChar
                        MOVLW   'P'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_Serial1_RX_DataPointerG,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_Serial1_RX_DataPointerH,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_Serial1_RX_DataPointerL,WREG
                        CALL    CMD_DisplayHexValue
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'C'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_Serial1_RX_DataCounterG,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_Serial1_RX_DataCounterH,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_Serial1_RX_DataCounterL,WREG
                        CALL    CMD_DisplayHexValue

#if 1
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'A'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                MOVFF   SRAM_AddressG,WREG
                        CALL    CMD_DisplayHexValue
                MOVFF   SRAM_AddressH,WREG
                        CALL    CMD_DisplayHexValue
                MOVFF   SRAM_AddressL,WREG
                        CALL    CMD_DisplayHexValue
#endif

                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'D'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_TempData,WREG
                        CALL    CMD_DisplayHexValue
                        MOVLW   CR
                        CALL    CMD_SendChar
                        MOVLW   LF
                        CALL    CMD_SendChar
                        CALL    CMD_FlushOut
; restore WREG
                        MOVFF   ER_TempData,WREG
                        RETURN
;--------------------------------------------------------------------
;ShowParamsTX1:
; keep WREG
                        MOVFF   WREG,ER_TempData
;                       MOVLW   CR
;                        CALL    CMD_SendChar
;                       MOVLW   LF
;                        CALL    CMD_SendChar
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'R'
                        CALL    CMD_SendChar
                        MOVLW   'd'
                        CALL    CMD_SendChar
                        MOVLW   '.'
                        CALL    CMD_SendChar
                        MOVLW   'P'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_Serial1_TX_DataPointerG,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_Serial1_TX_DataPointerH,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_Serial1_TX_DataPointerL,WREG
                        CALL    CMD_DisplayHexValue
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'C'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_Serial1_TX_DataCounterG,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_Serial1_TX_DataCounterH,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_Serial1_TX_DataCounterL,WREG
                        CALL    CMD_DisplayHexValue

#if 1
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'A'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                MOVFF   SRAM_AddressG,WREG
                        CALL    CMD_DisplayHexValue
                MOVFF   SRAM_AddressH,WREG
                        CALL    CMD_DisplayHexValue
                MOVFF   SRAM_AddressL,WREG
                        CALL    CMD_DisplayHexValue
#endif

                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'D'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_TempData,WREG
                        CALL    CMD_DisplayHexValue
                        MOVLW   CR
                        CALL    CMD_SendChar
                        MOVLW   LF
                        CALL    CMD_SendChar
                        CALL    CMD_FlushOut
; restore WREG
                        MOVFF   ER_TempData,WREG
                        RETURN
;--------------------------------------------------------------------
ShowParamsWr:
; keep WREG
                        MOVFF   WREG,ER_TempData
;                       MOVLW   CR
;                        CALL    CMD_SendChar
;                       MOVLW   LF
;                        CALL    CMD_SendChar
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'W'
                        CALL    CMD_SendChar
                        MOVLW   'r'
                        CALL    CMD_SendChar
                        MOVLW   '.'
                        CALL    CMD_SendChar
                        MOVLW   'P'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_DataPointerG,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_DataPointerH,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_DataPointerL,WREG
                        CALL    CMD_DisplayHexValue
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'C'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_DataCounterG,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_DataCounterH,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   ER_DataCounterL,WREG
                        CALL    CMD_DisplayHexValue

#if 1
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'A'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                MOVFF   SRAM_AddressG,WREG
                        CALL    CMD_DisplayHexValue
                MOVFF   SRAM_AddressH,WREG
                        CALL    CMD_DisplayHexValue
                MOVFF   SRAM_AddressL,WREG
                        CALL    CMD_DisplayHexValue
#endif

                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'D'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVFF   ER_TempData,WREG
                        CALL    CMD_DisplayHexValue
                        MOVLW   CR
                        CALL    CMD_SendChar
                        MOVLW   LF
                        CALL    CMD_SendChar
                        CALL    CMD_FlushOut
; restore WREG
                        MOVFF   ER_TempData,WREG
                        RETURN
;--------------------------------------------------------------------
; in: ER_KeepData in page >0, Digit8
ER_ShowError:
;                        MOVF    temp,w
                        MOVFF   ER_KeepData,WREG
                        CALL    CMD_DisplayHexValue
                        MOVLW   ' '
                        CALL    CMD_SendChar
;                        MOVFF   ER_TestVal01,WREG
                        MOVF    Digit8,w
                        CALL    CMD_DisplayHexValue
#if 1
; display G,H,L
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'A'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVF    SRAM_AddressG,w
                        CALL    CMD_DisplayHexValue
                        MOVF    SRAM_AddressH,w
                        CALL    CMD_DisplayHexValue
                        MOVF    SRAM_AddressL,w
                        CALL    CMD_DisplayHexValue
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   'L'
                        CALL    CMD_SendChar
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVF    ER_DataCounterG,w
                        CALL    CMD_DisplayHexValue
                        MOVF    ER_DataCounterH,w
                        CALL    CMD_DisplayHexValue
                        MOVF    ER_DataCounterL,w
                        CALL    CMD_DisplayHexValue
#endif
                        CALL    CMD_SendCRLF
                        CALL    CMD_FlushOut
; restore WREG
                        MOVFF   ER_TempData,WREG
                        RETURN

;--------------------------------------------------------------------
; RAM test (invoked from configuration mode)
RAM_Test:
; Display welcome message
                        MOVLW   HIGH    RAM_TestWelcomeMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     RAM_TestWelcomeMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut
                                CALL    SRAM_Init
; Initialize addresses
                                CLRF    SRAM_AddressG
                                CLRF    SRAM_AddressH
                                CLRF    SRAM_AddressL
#if 0
; TEST SIGNALS
RAM_TestAL00:
; Initialize addresses
                        CLRWDT
                                CLRF    SRAM_AddressG
                                CLRF    SRAM_AddressH
                                CLRF    SRAM_AddressL
RAM_TestAL01:
                                MOVLW   0x55
                                CALL    SRAM_Write
                                MOVLW   0xAA
                                CALL    SRAM_Write
                                CALL    IncSRAM_Address
                        MOVLW   0xFE
                        ANDWF   SRAM_AddressG,w
                        BTFSC   STATUS,Z
                        BRA     RAM_TestAL01
                        GOTO    RAM_TestAL00
; $$$ DELETEME
; check Address overflow Error condition
RAM_TestAA01:
                                CLRWDT
                                MOVLW   0x55
                                CALL    SRAM_Write
                                MOVLW   0xAA
                                CALL    SRAM_Write
                                CALL    IncSRAM_Address
                                GOTO    RAM_TestAA01
#endif
; Prepare Data pattern 1 (FILL)
                                MOVLW   0xFE
                                MOVWF   SRAM_Data
                                MOVLW   0x00
                                MOVWF   SRAM_TestCounter
RAM_TestL01:
                                MOVF    SRAM_Data,w
                                CALL    SRAM_Write
                                DECF    SRAM_Data,f             ; next data to write
                                CALL    IncSRAM_Address
#if 1
; full size test
                        MOVLW   0xFE
                        ANDWF   SRAM_AddressG,w
                        BTFSC   STATUS,Z
#else
                                DECFSZ  SRAM_TestCounter,f
#endif
                                BRA     RAM_TestL01

; Check Data pattern 1 (VERIFY)
; Initialize addresses
                                CLRF    SRAM_AddressG
                                CLRF    SRAM_AddressH
                                CLRF    SRAM_AddressL

                                MOVLW   0xFE
                                MOVWF   SRAM_DataV
                                MOVLW   0x00
                                MOVWF   SRAM_TestCounter
RAM_TestV01:
                                CALL    SRAM_Read
; verify data
;                               MOVF    SRAM_Data,w
                                SUBWF   SRAM_DataV,w
                                BZ      RAM_TestV01_OK
; SRAM TEST ERROR
                        MOVLW   HIGH    SRAM_TestFailureMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SRAM_TestFailureMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut
RAM_TestV01_OK:                          
                                DECF    SRAM_DataV,f            ; next data expected
                                CALL    IncSRAM_Address
#if 1
; full size test
                        MOVLW   0xFE
                        ANDWF   SRAM_AddressG,w
                        BTFSC   STATUS,Z
#else
                                DECFSZ  SRAM_TestCounter,f
#endif
                                BRA     RAM_TestV01


                        RETURN

;--------------------------------------------------------------------
InputsTest:
; Display welcome message
                        MOVLW   HIGH    InputsTestWelcomeMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     InputsTestWelcomeMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut

;                       RCALL   InitSerial1
;                       CALL    EnableInterrupts

InputsTestLoop:
                        CLRWDT

                                CALL    ReadInputs

                                MOVLW   HIGH    InputPortsArea
                                MOVWF   FSR0H
                                MOVLW   LOW     InputPortsArea
                                MOVWF   FSR0L

                        MOVLW   '>'
                        CALL    CMD_SendChar    ;HW_SerialSendByteW1
                        MOVLW   ' '
                        CALL    CMD_SendChar    ;HW_SerialSendByteW1

                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue
                        MOVLW   ':'
                        CALL    CMD_SendChar    ;HW_SerialSendByteW1
                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue
                        MOVLW   ':'
                        CALL    CMD_SendChar    ;HW_SerialSendByteW1
                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue
                        MOVLW   ':'
                        CALL    CMD_SendChar    ;HW_SerialSendByteW1
                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue

                                CALL    ExtensionBoardPresenseCheck
                                BTFSS   STATUS,Z
                                GOTO    InputsTestL01           ; skip
                        MOVLW   ':'
                        CALL    CMD_SendChar    ;HW_SerialSendByteW1
                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue
                        MOVLW   ':'
                        CALL    CMD_SendChar    ;HW_SerialSendByteW1
                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue
                        MOVLW   ':'
                        CALL    CMD_SendChar    ;HW_SerialSendByteW1
                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue
                        MOVLW   ':'
                        CALL    CMD_SendChar    ;HW_SerialSendByteW1
                        MOVF    POSTINC0,w
                        CALL    CMD_DisplayHexValue
InputsTestL01:
                        MOVLW   CR
                        CALL    CMD_SendChar    ;HW_SerialSendByteW1
                        MOVLW   LF
                        CALL    CMD_SendChar    ;HW_SerialSendByteW1

                        CALL    CMD_FlushOut
; check any key pressed
                        CALL    CheckCMD_RX_Status
; CALL    RX1_QueueStatusEmpty
                        BZ      InputsTestLoop
; 
                        RETURN
;--------------------------------------------------------------------
; out: InputPortsArea (4 bytes or 8 bytes if ext. board present)
; bit=1 if sensor loop is closed
; note: reads 8 bytes anyway (in current version)
; mod: FSR1
ReadInputs:
; initialize ports
                                MOVLW   0xFF
                                MOVWF   TRISE           ; INPUT
; to prevent output latches status change
                                BCF     LATD,_OUT_RG_EN
                                BCF     TRISD,_OUT_RG_EN        ; OUT

                                BCF     LATD,_IN_RG_EN
                                BCF     TRISD,_IN_RG_EN ; OUT
; Address bits
                                BCF     LATD,_IN_RG_A0
                                BCF     TRISD,_IN_RG_A0 ; OUT
                                BCF     LATD,_IN_RG_A1
                                BCF     TRISD,_IN_RG_A1 ; OUT
                                BCF     LATD,_IN_RG_A2
                                BCF     TRISD,_IN_RG_A2 ; OUT
;
                                MOVLW   HIGH    InputPortsArea
                                MOVWF   FSR1H
                                MOVLW   LOW     InputPortsArea
                                MOVWF   FSR1L

                                CALL    ExtensionBoardPresenseCheck
                                MOVLW   D'8'
                                BTFSS   STATUS,Z
                                MOVLW   D'4'
                                MOVWF   TempCounter

                                CLRF    temp    ; address bits
ReadInputs01:
; select current register
                                MOVF    LATD,w
                                ANDLW   0xF8
                                IORWF   temp,w
                        BCF     INTCON,GIE
                                MOVWF   LATD
; wait for data to stabilize
                                NOP
; enable data
                                BSF     LATD,_IN_RG_EN
                                NOP
                                NOP
; read data
                                MOVF    PORTE,w
                        BSF     INTCON,GIE
                                XORLW   0xFF
                                MOVWF   POSTINC1

                                BCF     LATD,_IN_RG_EN

                                INCF    temp,f
                                DECFSZ  TempCounter,f
                                BNC     ReadInputs01

                                RETURN

#if 0
;--------------------------------------------------------------------
LoopbackTest:
                                MOVLW   0x01
                                MOVWF   SelectedRelay
LoopbackTestLoop:
                                MOVF    SelectedRelay,w
                                CALL    ActivateRelay

                CALL    AllLightsOn
                CALL    Delay100ms
                CALL    AllLightsOff
                CALL    Delay100ms

                                INCF    SelectedRelay,f

                                CALL    ExtensionBoardPresenseCheck
                                MOVLW   D'64'+1
                                BTFSS   STATUS,Z
                                MOVLW   D'32'+1
                                SUBWF   SelectedRelay,w
                                BNC     LoopbackTestLoopCn
; all done
                CALL    ResetRelays
                                GOTO    LoopbackTest
LoopbackTestLoopCn:
                                GOTO    RelayTestLoop
#endif
;--------------------------------------------------------------------
; invoked form configuration menu
RelayTest:
                                MOVLW   HIGH    RelayTestMessage
                                MOVWF   TBLPTRH
                                MOVLW   LOW     RelayTestMessage
                                MOVWF   TBLPTRL
                                CALL    CMD_DisplayMessage
                                CALL    CMD_FlushOut

                                MOVLW   0x01
                                MOVWF   SelectedRelay
RelayTestLoopSh:
                        MOVLW   CR
                        CALL    CMD_SendChar    ; HW_SerialSendByteW1
                        MOVLW   'R'
                        CALL    CMD_SendChar    ; HW_SerialSendByteW1
                        MOVLW   ':'
                        CALL    CMD_SendChar    ; HW_SerialSendByteW1
                        MOVF    SelectedRelay,w
                        CALL    CMD_DisplayHexValue     ; S1_DisplayHexValue
                        CALL    CMD_FlushOut
RelayTestLoop:
                        CALL    GetByteFromCMD
                        BTFSC   STATUS,Z
                        GOTO    RelayTestLoopRet
                        MOVWF   TempChar
                        SUBLW   ESC
                        BTFSC   STATUS,Z
                        GOTO    RelayTestLoopRet
; check for '+'
                        MOVLW   '+'
                        SUBWF   TempChar,w
                        BZ      RelayTestLoopPlus
                        MOVLW   '-'
                        SUBWF   TempChar,w
                        BZ      RelayTestLoopMinus
                        MOVLW   ' '
                        SUBWF   TempChar,w
                        BZ      RelayTestLoopToggle

                                BRA     RelayTestLoop

                                BRA     RelayTestLoop
RelayTestLoopPlus:
                                INCF    SelectedRelay,f
                                CALL    ExtensionBoardPresenseCheck
                                MOVLW   D'64'+1
                                BTFSS   STATUS,Z
                                MOVLW   D'32'+1
                                MOVWF   temp

                                SUBWF   SelectedRelay,w
                                BNZ     RelayTestLoopPlus01
; Keep maximum
                                DECF    SelectedRelay,f
RelayTestLoopPlus01:
                                BRA     RelayTestLoopSh
RelayTestLoopMinus:
                                DECF    SelectedRelay,f
                                BTFSC   STATUS,Z
                                INCF    SelectedRelay,f
; Keep minimum
                                BRA     RelayTestLoopSh
RelayTestLoopToggle:
                                MOVF    SelectedRelay,w
                                CALL    GetRelayStatus
                                BTFSS   STATUS,Z
                                BRA     RelayTestLoopToggle01
                                MOVF    SelectedRelay,w
                                CALL    ActivateRelay
                                BRA     RelayTestLoop
RelayTestLoopToggle01:
                                MOVF    SelectedRelay,w
                                CALL    DeactivateRelay
                                BRA     RelayTestLoop
RelayTestLoopRet:
                                RETURN


;--------------------------------------------------------------------
ResetRelays:
; initialize ports
; disable DC
                                BCF             LATD,_OUT_RG_EN
                                BCF             TRISD,_OUT_RG_EN        ; OUT
; disable INPUT registers to enable DATA from PIC
                                BCF             LATD,_IN_RG_EN
                                BCF             TRISD,_IN_RG_EN ; OUT
; Address bits
                                BCF             LATD,_IN_RG_A0
                                BCF             TRISD,_IN_RG_A0 ; OUT
                                BCF             LATD,_IN_RG_A1
                                BCF             TRISD,_IN_RG_A1 ; OUT
                                BCF             LATD,_IN_RG_A2
                                BCF             TRISD,_IN_RG_A2 ; OUT
; clear DATA port
                                CLRF    LATE
                                CLRF    TRISE           ; OUT

                                CLRF    TempCounter
ResetRelays01:
; select current register
                                MOVF    LATD,w
                                ANDLW   0xF8
                                IORWF   TempCounter,w
                                MOVWF   LATD
; wait for data to stabilize
                                NOP
; latch data
                                BSF             LATD,_OUT_RG_EN
                                NOP
                                NOP
                                BCF             LATD,_OUT_RG_EN

                                INCF    TempCounter,f
                                MOVLW   D'8'
                                SUBWF   TempCounter,w
                                BNC             ResetRelays01
;
; initialize variables
                                MOVLW   HIGH    RelayRegisterArea
                                MOVWF   FSR1H
                                MOVLW   LOW     RelayRegisterArea
                                MOVWF   FSR1L
; main board
                                CLRF    POSTINC1
                                CLRF    POSTINC1
                                CLRF    POSTINC1
                                CLRF    POSTINC1
; ext. board
                                CLRF    POSTINC1
                                CLRF    POSTINC1
                                CLRF    POSTINC1
                                CLRF    POSTINC1

                                RETURN

;--------------------------------------------------------------------
; in: WREG = Relay number (01..D'32', or 01..D'64' if Extension Board present)
; out: zero flag is set if Relay is OFF
GetRelayStatus:
                        CALL    RelayCommonBegin
; set current bit to '1'
                                ANDWF   INDF1,w
                                RETURN
;--------------------------------------------------------------------
; in: WREG = Relay number (01..D'32', or 01..D'64' if Extension Board present)
ActivateRelay:
                        CALL    RelayCommonBegin
; set current bit to '1'
                                IORWF   INDF1,f
                                MOVF    INDF1,w
; update Resister
                                MOVWF   LATE
; Enable LATCH operation
                                BSF             LATD,_OUT_RG_EN
                                NOP
; Deactivate LATCH (data latched already)
                                BCF             LATD,_OUT_RG_EN
                                RETURN

;--------------------------------------------------------------------
; in: WREG = Relay number (01..D'32', or 01..D'64' if Extension Board present)
DeactivateRelay:
                        CALL    RelayCommonBegin
; set current bit to '0'
                                XORLW   0xFF
                                ANDWF   INDF1,f
                                MOVF    INDF1,w
; update Resister
                                MOVWF   LATE
; Enable LATCH operation
                                BSF             LATD,_OUT_RG_EN
                                NOP
; Deactivate LATCH (data latched already)
                                BCF             LATD,_OUT_RG_EN
                                RETURN
;--------------------------------------------------------------------
; for Activate/Deactivate
RelayCommonBegin:
                                MOVWF   RelayNumber
                                MOVF    RelayNumber,f
                                BZ              ActivateRelayErr
                                DECF    RelayNumber,f
; initialize ports
; disable DC
                                BCF             LATD,_OUT_RG_EN
                                BCF             TRISD,_OUT_RG_EN        ; OUT
; disable INPUT registers to enable DATA from PIC
                                BCF             LATD,_IN_RG_EN
                                BCF             TRISD,_IN_RG_EN ; OUT
; DATA port
                                CLRF    LATE
                                CLRF    TRISE           ; OUT
; Address bits
                                BCF             LATD,_IN_RG_A0
                                BCF             TRISD,_IN_RG_A0 ; OUT
                                BCF             LATD,_IN_RG_A1
                                BCF             TRISD,_IN_RG_A1 ; OUT
                                BCF             LATD,_IN_RG_A2
                                BCF             TRISD,_IN_RG_A2 ; OUT
#if 1
; RelayNumber range check
                                CALL    ExtensionBoardPresenseCheck
                                MOVLW   D'64'+1
                                BTFSS   STATUS,Z
                                MOVLW   D'32'+1
                                SUBWF   RelayNumber,w
                                BNC             ActivateRelayCn
; out of range
ActivateRelayErr:
                                MOVLW   _RelayNumberOutOfRange
                                GOTO    CriticalErrorHalt
; continue
#endif
ActivateRelayCn:
; update Redister number
                        MOVF    LATD,w
                        ANDLW   0xF8
                        MOVWF   temp
                                RRNCF   RelayNumber,w
                                RRNCF   WREG,W
                                RRNCF   WREG,W
                                ANDLW   0x07
                                MOVWF   ByteNumber
                        IORWF   temp,w
                        MOVWF   LATD
; prepare register data
; Select required Data Area for the corresponding register
                                MOVLW   HIGH    RelayRegisterArea
                                MOVWF   FSR1H
                                MOVLW   LOW     RelayRegisterArea
                                ADDWF   ByteNumber,w
                                MOVWF   FSR1L
                                BTFSC   STATUS,C
                                INCF    FSR1H,f

                                MOVF    RelayNumber,w
                                ANDLW   0x07
                                CALL    GetBitMask
                                RETURN
;--------------------------------------------------------------------
; out: zero flag is set if Extension Board present
ExtensionBoardPresenseCheck:
; reprogram port for input
                                BSF     TRISC,_NOT_EXT_BOARD_PRESENSE
                                BSF     STATUS,Z                ; expect positive result
                                BTFSC   PORTC,_NOT_EXT_BOARD_PRESENSE
                                BCF     STATUS,Z
                                RETURN

;--------------------------------------------------------------------
; in: WREG = bit number (0x0..0x07)
; out: WREG = bit mask (0x01..0x80)
; out: zero flag is set if OK
GetBitMask:
                                MOVWF   temp
                                ANDLW   0xF8
                                BZ      GetBitMaskCn
; out of range error
                                BCF             STATUS,Z        ; Result is Error
                                RETLW   0x00
GetBitMaskCn:

                        MOVF    temp,w
#if _NEXT_CMD_REL==2
                        ADDWF   temp,w
#else
        ERROR
#endif
                        MOVWF   Offset

                        MOVLW   LOW     BitMaskBranch_Table     ;
                        ADDWF   Offset,f                ;
                        MOVLW   HIGH    BitMaskBranch_Table
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    Offset,w                
; Result is OK
                                BSF     STATUS,Z                ; Result is OK
                        MOVWF   PCL                     ; load computed offset in PCL
BitMaskBranch_Table:
                        RETLW   0x01
                        RETLW   0x02
                        RETLW   0x04
                        RETLW   0x08
                        RETLW   0x10
                        RETLW   0x20
                        RETLW   0x40
                        RETLW   0x80

;--------------------------------------------------------------------
#include        "SLM24_P.asm"
;--------------------------------------------------------------------
; invoked from configuration mode
ModemTest:
                GOTO    XmodemTest
; Display welcome message
                        MOVLW   HIGH    ModemTestWelcomeMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ModemTestWelcomeMessage
                        MOVWF   TBLPTRL
                        CALL    T_DisplayMessage

                        CALL    ResetModem
;                       RCALL   InitSerial1
;                       CALL    EnableInterrupts
        CALL    ModemProcessInit
ModemTestLoop:
                        CALL    RX_TX1
                        CLRWDT
; check data from the modem
                        CALL    MRX_TX

        CALL    MRX_QueueStatusEmpty
        BZ      ModemTestLoop01         ; no data from the modem
; we have data from the modem - send them to COM1
        CALL    GetByteFromMRX_Queue
                        CALL    PutByteToTX1_Queue
ModemTestLoop01:
; get data from COM1
                CALL    RX1_QueueStatusEmpty
                BZ      ModemTestLoop02 ; still no data from SERIAL1

                        CALL    GetByteFromRX1_Queue
                        BZ      RX_COM1_Error01
                        MOVWF   temp
; check for _ESC
                        MOVLW   ESC
                        SUBWF   temp,w
                        BZ      ModemTestExit
; send char from SERIAL1 to modem
        MOVF    temp,w
        CALL    PutByteToMTX_Queue
ModemTestLoop02:
                        GOTO    ModemTestLoop
ModemTestExit:
                        CALL    ResetModem
                        RETURN
;--------------------------------------------------------------------
RX_COM1_Error01:
                        MOVLW   _MDM_TestRX_COM1_Error01
                        GOTO    CriticalError
;--------------------------------------------------------------------
AllLightsOn:
                        BSF     LATA,_MODEM_STATUS_LED
                        BSF     LATD,_MODEM_RX_LED
                        BSF     LATD,_MODEM_TX_LED
                        BSF     LATA,_MODEM_CD_LED
; Serial (turn off LEDs)
                        BSF     LATC,_TX1
                        BSF     LATG,_TX2
                        RETURN
;--------------------------------------------------------------------
AllLightsOff:
                        BCF     LATA,_MODEM_STATUS_LED
                        BCF     LATD,_MODEM_RX_LED
                        BCF     LATD,_MODEM_TX_LED
                        BCF     LATA,_MODEM_CD_LED
; Serial (turn off LEDs)
                        BSF     LATC,_TX1
                        BSF     LATG,_TX2
                        RETURN

;--------------------------------------------------------------------
PoweronLED_Test:
; reset all ports and LEDs
; set PORTA to Digital output mode
                                CLRF    LATA
                                MOVLW   (1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)
                                MOVWF   ADCON1
; set all bits to output
                                CLRF    TRISA

; disable SERIAL1
                                BCF     RCSTA1,SPEN

                                CLRF    LATC
                                MOVLW   0x00
                                MOVWF   TRISC

                                CLRF    LATD
                                MOVLW   0x00
                                MOVWF   TRISD

; disable SERIAL2
                                BCF     RCSTA2,SPEN

                                CLRF    LATG
                                MOVLW   0x00
                                MOVWF   TRISG

; deactivate TX1 LED
                                BSF     LATC,_TX1
; deactivate TX2 LED
                                BSF     LATG,_TX2

; activate LEDs one by one from left to right

; 1: activate modem status LED
;                               BCF     TRISA,_MODEM_STATUS_LED
; activate LED
                                BSF     LATA,_MODEM_STATUS_LED
                                CALL    Delay100ms
; deactivate LED
                                BCF     LATA,_MODEM_STATUS_LED
                                CALL    Delay100ms
; 2: activate modem RX LED
                                BSF     LATD,_MODEM_RX_LED
                                CALL    Delay100ms
; deactivate modem RX LED
                                BCF     LATD,_MODEM_RX_LED
                                CALL    Delay100ms
; 3: activate modem TX LED
                                BSF     LATD,_MODEM_TX_LED
                                CALL    Delay100ms
; deactivate modem TX LED
                                BCF     LATD,_MODEM_TX_LED
                                CALL    Delay100ms
; 4: activate modem CD LED
                                BSF     LATA,_MODEM_CD_LED
                                CALL    Delay100ms
; deactivate modem CD LED
                                BCF     LATA,_MODEM_CD_LED
                                CALL    Delay100ms
#if 0
; cannot control this LED - it depends on hardware signal
; 5: activate RX1 LED
                                BSF     LATC,_RX1
                                CALL    Delay100ms
#endif
; 6: activate TX1 LED
;;                              BCF     LATC,_TX1
                                CALL    Delay100ms
; deactivate TX1 LED
;                               BSF     LATC,_TX1
;                               CALL    Delay100ms
#if 0
; cannot control this LED - it depends on hardware signal
; 7: activate RX2 LED
                                BSF     LATC,_RX1
                                CALL    Delay100ms
#endif
; 8: activate TX2 LED
;;                              BCF     LATG,_TX2
                                CALL    Delay100ms
; deactivate TX2 LED
;                               BSF     LATG,_TX2
;                               CALL    Delay100ms
                                RETURN
;--------------------------------------------------------------------
#include "xmodem.asm"
#include "dly_p18.asm"
;--------------------------------------------------------------------
#include                "eei_p18.asm"
#include                "eei_map.asm"

#include "sram.asm"
;       *** low priority interrupt code goes here ***
;--------------------------------------------------------------------
PoweronRAM_Test:
                                CALL    SRAM_Init
; Initialize addresses
                                CLRF    SRAM_AddressG
                                CLRF    SRAM_AddressH
                                CLRF    SRAM_AddressL
#if 0
; TEST SIGNALS
AL00:
; Initialize addresses
                        CLRWDT
                                CLRF    SRAM_AddressG
                                CLRF    SRAM_AddressH
                                CLRF    SRAM_AddressL
AL01:
                                MOVLW   0x55
                                CALL    SRAM_Write
                                MOVLW   0xAA
                                CALL    SRAM_Write
                                CALL    IncSRAM_Address
                        MOVLW   0xFE
                        ANDWF   SRAM_AddressG,w
                        BTFSC   STATUS,Z
                        BRA     AL01
                        GOTO    AL00
; $$$ DELETEME
; check Address overflow Error condition
AA01:
                                CLRWDT
                                MOVLW   0x55
                                CALL    SRAM_Write
                                MOVLW   0xAA
                                CALL    SRAM_Write
                                CALL    IncSRAM_Address
                                GOTO    AA01
#endif
; Prepare Data pattern 1 (FILL)
                                MOVLW   0xFE
                                MOVWF   SRAM_Data
                                MOVLW   0x00
                                MOVWF   SRAM_TestCounter
PoweronRAM_TestL01:
                                MOVF    SRAM_Data,w
                                CALL    SRAM_Write
                                DECF    SRAM_Data,f             ; next data to write
                                CALL    IncSRAM_Address
#if 1
; full size test
                        MOVLW   0xFE
                        ANDWF   SRAM_AddressG,w
                        BTFSC   STATUS,Z
#else
                                DECFSZ  SRAM_TestCounter,f
#endif
                                BRA     PoweronRAM_TestL01

; Check Data pattern 1 (VERIFY)
; Initialize addresses
                                CLRF    SRAM_AddressG
                                CLRF    SRAM_AddressH
                                CLRF    SRAM_AddressL

                                MOVLW   0xFE
                                MOVWF   SRAM_DataV
                                MOVLW   0x00
                                MOVWF   SRAM_TestCounter
PoweronRAM_TestV01:
                                CALL    SRAM_Read
; verify data
;                               MOVF    SRAM_Data,w
                                SUBWF   SRAM_DataV,w
                                BZ      PoweronRAM_TestV01_OK
; SRAM TEST ERROR
                                CALL    SRAM_TestDisplayError
PoweronRAM_TestV01_OK:                          
                                DECF    SRAM_DataV,f            ; next data expected
                                CALL    IncSRAM_Address
#if 1
; full size test
                        MOVLW   0xFE
                        ANDWF   SRAM_AddressG,w
                        BTFSC   STATUS,Z
#else
                                DECFSZ  SRAM_TestCounter,f
#endif
                                BRA     PoweronRAM_TestV01

                                RETURN
;--------------------------------------------------------------------
PoweronRAM_TestError:
                                MOVLW   _SRAM_PoweronTestError
                                GOTO    CriticalErrorHalt
;--------------------------------------------------------------------
; Display Address, expected data, actual data on SERIAL1
SRAM_TestDisplayError:
                MOVLW   CR
                CALL    HW_SerialSendByteW1
                MOVLW   LF
                CALL    HW_SerialSendByteW1
                MOVLW   'S'
                CALL    HW_SerialSendByteW1
                MOVLW   'R'
                CALL    HW_SerialSendByteW1
                MOVLW   'A'
                CALL    HW_SerialSendByteW1
                MOVLW   'M'
                CALL    HW_SerialSendByteW1
                MOVLW   ' '
                CALL    HW_SerialSendByteW1
                MOVLW   'T'
                CALL    HW_SerialSendByteW1
                MOVLW   'e'
                CALL    HW_SerialSendByteW1
                MOVLW   's'
                CALL    HW_SerialSendByteW1
                MOVLW   't'
                CALL    HW_SerialSendByteW1
                MOVLW   ' '
                CALL    HW_SerialSendByteW1
                MOVLW   'E'
                CALL    HW_SerialSendByteW1
                MOVLW   'r'
                CALL    HW_SerialSendByteW1
                MOVLW   'r'
                CALL    HW_SerialSendByteW1
                MOVLW   'o'
                CALL    HW_SerialSendByteW1
                MOVLW   'r'
                CALL    HW_SerialSendByteW1
                MOVLW   ':'
                CALL    HW_SerialSendByteW1
                MOVLW   ' '
                CALL    HW_SerialSendByteW1
                MOVLW   'A'
                CALL    HW_SerialSendByteW1
                MOVLW   ':'
                CALL    HW_SerialSendByteW1

                        MOVF    SRAM_AddressG,w
                        CALL    S1_DisplayHexValue
                        MOVF    SRAM_AddressH,w
                        CALL    S1_DisplayHexValue
                        MOVF    SRAM_AddressL,w
                        CALL    S1_DisplayHexValue

                MOVLW   ' '
                CALL    HW_SerialSendByteW1
                MOVLW   'W'
                CALL    HW_SerialSendByteW1
                MOVLW   ':'
                CALL    HW_SerialSendByteW1
                MOVF    SRAM_Data,w
                CALL    S1_DisplayHexValue

                MOVLW   ' '
                CALL    HW_SerialSendByteW1
                MOVLW   'R'
                CALL    HW_SerialSendByteW1
                MOVLW   ':'
                CALL    HW_SerialSendByteW1
                MOVF    SRAM_DataV,w
                CALL    S1_DisplayHexValue

                MOVLW   ' '
                CALL    HW_SerialSendByteW1
                                RETURN

;--------------------------------------------------------------------
IntHandle:
; the following three lines needed when used priority interrupts
                        MOVFF   STATUS,Int_KeepSTATUS   ; save STATUS register
                        MOVFF   WREG,Int_KeepWREG       ; save working register
                        MOVFF   BSR,Int_KeepBSR         ; save BSR register

                        MOVFF   PCLATU,Int_KeepPCLATU
                        MOVFF   PCLATH,Int_KeepPCLATH

                        MOVFF   FSR2H,Int_KeepFSR2H     ; save FSR2
                        MOVFF   FSR2L,Int_KeepFSR2L     ;

                        MOVFF   LATC,Int_KeepLATC
                        MOVFF   LATE,Int_KeepLATE
                        MOVFF   LATB,Int_KeepLATB
                        MOVFF   TRISB,Int_KeepTRISB
                        MOVFF   TRISC,Int_KeepTRISC
                        MOVFF   TRISE,Int_KeepTRISE
                        MOVFF   TBLPTRH,Int_KeepTBLPTRH
                        MOVFF   TBLPTRL,Int_KeepTBLPTRL
                        MOVFF   TABLAT,Int_KeepTABLAT

                        CLRF    PCLATU

; select RAM bank 0 for handling routines
                        MOVLB   0x00

; check if we have RX2 interrupts enabled
                        BTFSC   PIE3,RC2IE
                        GOTO    RX2_IntHandle
IntHandle02C:

; check if we have RX1 interrupts enabled
                        BTFSC   PIE1,RC1IE
                        GOTO    RX1_IntHandle
IntHandle01C:
#if 0
; check if we have TX interrupts enabled
                        BTFSC   PIE1,TX1IE
                        GOTO    TX1_IntHandle
IntHandle01D:
#endif
;IntHandle02:

;                       GOTO    TX2_IntHandle
;IntHandle02C:
; Restore registers
                        MOVFF   Int_KeepTABLAT,TABLAT
                        MOVFF   Int_KeepTBLPTRL,TBLPTRL
                        MOVFF   Int_KeepTBLPTRH,TBLPTRH

                        MOVFF   Int_KeepTRISE,TRISE
                        MOVFF   Int_KeepTRISC,TRISC
                        MOVFF   Int_KeepTRISB,TRISB
                        MOVFF   Int_KeepLATB,LATB
                        MOVFF   Int_KeepLATE,LATE
                        MOVFF   Int_KeepLATC,LATC

                        MOVFF   Int_KeepFSR2L,FSR2L     ; restore FSR
                        MOVFF   Int_KeepFSR2H,FSR2H

                        MOVFF   Int_KeepPCLATH,PCLATH
                        MOVFF   Int_KeepPCLATU,PCLATU

                        MOVFF   Int_KeepBSR,BSR         ; restore BSR register
                        MOVFF   Int_KeepWREG,WREG       ; restore working register
                        MOVFF   Int_KeepSTATUS,STATUS   ; restore STATUS register
                        RETFIE

;--------------------------------------------------------------------
IntHandleLow:
                        MOVLW   _UnexpectedInt0x18
                        GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
;High priority interrupt routine
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.

HighInt:

;       *** high priority interrupt code goes here ***


                retfie  FAST

;--------------------------------------------------------------------
; used only temporary for testing purpose
TEST:
                CLRWDT
                CALL    ModemCD_LED_On
                CALL    Delay1s
                CALL    ModemCD_LED_Off
                CALL    Delay1s
                GOTO   TEST
;--------------------------------------------------------------------
TEST1:
                CLRWDT
                        CALL    RX_TX1
                        CALL    RX1_QueueStatusEmpty
                        BZ      Test1_01t               ; empty queue
; we have data received
                        CALL    GetByteFromRX1_Queue
                CALL    PutByteToTX1_Queue
Test1_01t:
                CALL    TX1_QueueStatusEmpty
                BNZ     Test1_01c
; empty queue
;               MOVLW   'U'
;               CALL     PutByteToTX1_Queue
Test1_01c:
                GOTO   TEST1

;--------------------------------------------------------------------
#include "serial_1.asm"
#include "serial_2.asm"
;--------------------------------------------------------------------
DisableInterrupts:
                        BCF     INTCON,PEIE     ; disable peripheral interrupts
                        BCF     INTCON,GIEH
                        BTFSC   INTCON,GIEH
                        BRA     DisableInterrupts
; clear flag
                        BCF     Flag,_InterruptsEnabled
                        RETURN
;--------------------------------------------------------------------
; disable interrupts if Flag,_InterruptsEnabled is cleared
TDisableInterrupts:
                        BTFSS   Flag,_InterruptsEnabled
                        BCF     INTCON,GIEH
                        RETURN

;--------------------------------------------------------------------
EnableInterrupts:
                        BSF     INTCON,PEIE     ; enable peripheral interrupts
                        BSF     INTCON,GIEH
; set flag
                        BSF     Flag,_InterruptsEnabled
                        RETURN
;--------------------------------------------------------------------
ModemStatusLED_On:
                BSF     LATA,_MODEM_STATUS_LED
                RETURN
;--------------------------------------------------------------------
ModemStatusLED_Off:
                BCF     LATA,_MODEM_STATUS_LED
                RETURN
;--------------------------------------------------------------------
ModemCD_LED_On:
                BSF     LATA,_MODEM_CD_LED
                RETURN
;--------------------------------------------------------------------
ModemCD_LED_Off:
                BCF     LATA,_MODEM_CD_LED
                RETURN

;--------------------------------------------------------------------
; change register of English letters to uppercase
; in: W
; out:W
ToUpper:
                        MOVWF   temp
                        MOVLW   'a'
                        SUBWF   temp,w
                        BNC     ToUpperErr
                        MOVLW   'z'+1
                        SUBWF   temp,w
                        BC      ToUpperErr
                        MOVLW   'a'-'A'
                        SUBWF   temp,w
                        RETURN
; no change otherwise
ToUpperErr:
                        MOVF    temp,w
                        RETURN
;--------------------------------------------------------------------
#define INTE_SER1_PORT  PIR1,RC1IF
;#define INTE_SER2_PORT  PIR3,RC2IF
; out: zero flag is set if terminal activity detected
DetectTerminalActivity:
#if 0
                        CALL    ME_ClearElapsedTime
                        CALL    ME_SetTerminalTimeout
DetectTerminalActivity01:
                CLRWDT
                BTFSC   INTE_SER1_PORT  ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                BRA     DetectTerminalActivityOk

                CALL    ME_IncTime_TimeoutCheck
                BZ      DetectTerminalActivityNone

                GOTO    DetectTerminalActivity01
DetectTerminalActivityOk:
                MOVF    RCREG1,W        ; $$$ change to RCREG2 later
; terminal activity detected
                        BSF     STATUS,Z
                        RETLW   0x00
DetectTerminalActivityNone:
; terminal activity is not detected
                        BCF     STATUS,Z
                        RETLW   0xFF
#endif
#if 1
                        CALL    ME_ClearElapsedTime
                        CALL    ME_SetTerminalTimeout
DetectTerminalActivity00:
                        MOVLW   D'50'   ; number of tildas
                        MOVWF   ByteCounter
DetectTerminalActivity01:
                CALL    RX_TX1
                CALL    RX1_QueueStatusEmpty
                BNZ     DetectTerminalActivityOk

                CALL    ME_IncTime_TimeoutCheck
                BZ      DetectTerminalActivityNone
                BRA    DetectTerminalActivity01
DetectTerminalActivityOk:
; read current byte from the port
                CALL    GetByteFromRX1_Queue
;                                        CALL    PutByteToTX1_Queue       ; $$$ delete later
#if 1
; check for '~'
                SUBLW   '~'
                BNZ     DetectTerminalActivity00        ; not this symbol
                DECFSZ  ByteCounter,f
                BRA     DetectTerminalActivity01        ;
#endif
; terminal activity detected
                        BSF     STATUS,Z
                        RETLW   0x00
DetectTerminalActivityNone:
; terminal activity is not detected
                        BCF     STATUS,Z
                        RETLW   0xFF
#endif

;--------------------------------------------------------------------
_ME_TerminalTimeout             EQU     0x7530                ; about 20 sec?
_ME_TerminalTimeoutG            EQU     0x0E
ME_SetTerminalTimeout:
                        MOVLW   _ME_TerminalTimeoutG
                        MOVWF   ME_TimeoutG
                        MOVLW   HIGH    _ME_TerminalTimeout
                        MOVWF   ME_TimeoutH
                        MOVLW   LOW     _ME_TerminalTimeout
                        MOVWF   ME_TimeoutL
                        RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ME_ClearElapsedTime:
                        CLRF    ME_ElapsedTimeG
                        CLRF    ME_ElapsedTimeH
                        CLRF    ME_ElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
ME_IncElapsedTime:
                        INCFSZ  ME_ElapsedTimeL,f
                        BRA     ME_IE0
                        INCFSZ  ME_ElapsedTimeH,f
                        BRA     ME_IncElapsedTimeRet
                        INCF    ME_ElapsedTimeG,f
                        RETURN
ME_IE0:
                        BRA     ME_IncElapsedTimeRet
ME_IncElapsedTimeRet:
                        RETURN
;--------------------------------------------------------------------
ME_IncTime_TimeoutCheck:
                        RCALL   ME_IncElapsedTime
;                       BRA     ME_TimeoutCheck
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
ME_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    ME_TimeoutG,w           ;
                        SUBWF   ME_ElapsedTimeG,w               ; W:=ElapsedTimeG-nn
                        BNZ     ME_TE_TimeoutG          ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    ME_TimeoutH,w           ;
                        SUBWF   ME_ElapsedTimeH,w               ; W:=ElapsedTimeH-nn
                        BNZ     ME_TE_TimeoutL
; Compare lower bytes
                        MOVF    ME_TimeoutL,W           ;
                        SUBWF   ME_ElapsedTimeL,w               ;W:=ElapsedTimeL-nn
                        BNC     ME_TE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
ME_Timeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
ME_TE_TimeoutG:
                        BRA     ME_TE_TimeoutG1
ME_TE_TimeoutG1:
                        NOP
ME_TE_TimeoutL:
                        NOP
                        BNC     ME_TE_Exit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
ME_TE_Exit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0x01

;--------------------------------------------------------------------
T_DisplayCRLF:
                        MOVLW   CR
                        RCALL   T_SendChar
                        MOVLW   LF
                        BRA     T_SendChar
;--------------------------------------------------------------------
; sends data to PC/Modem port
T_SendChar:
                        GOTO    HW_SerialSendByteW1     ; $$$

;--------------------------------------------------------------------
SetConfigPassword:
; check if it is not set initially
                        MOVLW   HIGH    PasswordBuffer
                        MOVWF   FSR0H
                        MOVLW   LOW     PasswordBuffer
                        MOVWF   FSR0L
                        MOVLW   0x00
                        MOVWF   INDF0   ; ""
                        CALL    VerifyConfigPassword
                        BZ      SetConfigPassword00
; system password is set, verify it
; Display prompt
                        MOVLW   HIGH    EnterCurrentPasswordMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     EnterCurrentPasswordMessage
                        MOVWF   TBLPTRL
;                        CALL    T_DisplayMessage
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut
; enter password
                        CALL    EnterPassword
                        BNZ     SetConfigPasswordErr

;                        CALL    DEBUG_DisplayPassword
; verify passwords
                        CALL    VerifyConfigPassword
                        BZ      SetConfigPassword00

                        GOTO    SetConfigPasswordErr
SetConfigPassword00:
; Display prompt
                        MOVLW   HIGH    ConfigPasswordPromptMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ConfigPasswordPromptMessage
                        MOVWF   TBLPTRL
;                        CALL    T_DisplayMessage
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut

                        CALL    EnterPassword
                        CALL    DEBUG_DisplayPassword
; Copy PasswordBuffer to ReenterPassswordBuffer
                        CALL    CopyPassword
; Display second prompt
                        MOVLW   HIGH    ReenterPasswordPromptMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ReenterPasswordPromptMessage
                        MOVWF   TBLPTRL
;                        CALL    T_DisplayMessage
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut

                        CALL    EnterPassword
                        CALL    ComparePasswords
                        BTFSS   STATUS,Z
                        GOTO    SetConfigPasswordErr

                        CALL    DEBUG_DisplayPassword
; passwords are equal
; update CONFIG_PASSWORD
                        MOVLW   HIGH    _EEi_CONFIG_PASSWORD
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_CONFIG_PASSWORD
                        MOVWF   iEE_AddressL

                        MOVLW   HIGH    PasswordBuffer
                        MOVWF   FSR0H
                        MOVLW   LOW     PasswordBuffer
                        MOVWF   FSR0L
SetConfigPassword01:
                        MOVF    INDF0,w
                        CALL    IntEE_Write
                        MOVF    INDF0,w
                        BZ      SetConfigPassword01f
                        MOVF    POSTINC0,w              ; next position
                        CALL    IncIntEE_Address
                        BRA     SetConfigPassword01

SetConfigPassword01f:
; Display success message
                        MOVLW   HIGH    PasswordModifiedMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     PasswordModifiedMessage
                        MOVWF   TBLPTRL
;                        CALL    T_DisplayMessage
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut

                        GOTO    SetConfigPasswordRet
SetConfigPasswordErr:
; Display failure message
                        MOVLW   HIGH    PasswordNotSetMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     PasswordNotSetMessage
                        MOVWF   TBLPTRL
;                        CALL    T_DisplayMessage
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut

                        GOTO    SetConfigPasswordRet
SetConfigPasswordRet:
                        RETURN
;--------------------------------------------------------------------
SetSystemPassword:
; check if it is not set initially
                        MOVLW   HIGH    PasswordBuffer
                        MOVWF   FSR0H
                        MOVLW   LOW     PasswordBuffer
                        MOVWF   FSR0L
                        MOVLW   0x00
                        MOVWF   INDF0   ; ""
                        CALL    VerifySystemPassword
                        BZ      SetSystemPassword00
; system password is set, do not allow to set new value
                        GOTO    SetSystemPasswordRet
SetSystemPassword00:
; Display prompt
                        MOVLW   HIGH    SystemPasswordPromptMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SystemPasswordPromptMessage
                        MOVWF   TBLPTRL
;                        CALL    T_DisplayMessage
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut

                        CALL    EnterPassword
                        CALL    DEBUG_DisplayPassword
; Copy PasswordBuffer to ReenterPassswordBuffer
                        CALL    CopyPassword
; Display second prompt
                        MOVLW   HIGH    ReenterPasswordPromptMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ReenterPasswordPromptMessage
                        MOVWF   TBLPTRL
;                        CALL    T_DisplayMessage
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut

                        CALL    EnterPassword
                        CALL    ComparePasswords
                        BTFSS   STATUS,Z
                        GOTO    SetSystemPasswordErr

                        CALL    DEBUG_DisplayPassword
; passwords are equal
; update SYSTEM_PASSWORD
                        MOVLW   HIGH    _EEi_SYSTEM_PASSWORD
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SYSTEM_PASSWORD
                        MOVWF   iEE_AddressL

                        MOVLW   HIGH    PasswordBuffer
                        MOVWF   FSR0H
                        MOVLW   LOW     PasswordBuffer
                        MOVWF   FSR0L
SetSystemPassword01:
                        MOVF    INDF0,w
                        CALL    IntEE_Write
                        MOVF    INDF0,w
                        BZ      SetSystemPassword01f
                        MOVF    POSTINC0,w              ; next position
                        CALL    IncIntEE_Address
                        BRA     SetSystemPassword01

SetSystemPassword01f:
; Display success message
                        MOVLW   HIGH    PasswordModifiedMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     PasswordModifiedMessage
                        MOVWF   TBLPTRL
;                        CALL    T_DisplayMessage
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut

                        GOTO    SetSystemPasswordRet
SetSystemPasswordErr:
; Display failure message
                        MOVLW   HIGH    PasswordNotSetMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     PasswordNotSetMessage
                        MOVWF   TBLPTRL
;                        CALL    T_DisplayMessage
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut

                        GOTO    SetSystemPasswordRet
SetSystemPasswordRet:
                        RETURN

;--------------------------------------------------------------------
; Compare PasswordBuffer to ReenterPassswordBuffer
; out: zero flag is set if equal
ComparePasswords:
                        MOVLW   HIGH    PasswordBuffer
                        MOVWF   FSR0H
                        MOVLW   LOW     PasswordBuffer
                        MOVWF   FSR0L

                        MOVLW   HIGH    ReenterPasswordBuffer
                        MOVWF   FSR1H
                        MOVLW   LOW     ReenterPasswordBuffer
                        MOVWF   FSR1L

                        MOVLW   _PasswordLength
                        MOVWF   StringLength
ComparePasswordLoop:
                        MOVF    INDF0,w
                        SUBWF   INDF1,w
                        BZ      ComparePasswordLoopOK
                        BRA     ComparePasswordNE
ComparePasswordLoopOK:
                        MOVF    INDF0,w
                        BZ      ComparePasswordOk       ; success
; verify next char
                        MOVF    POSTINC0,w      ; next position
                        MOVF    POSTINC1,w      ; next position
; check if too long string
                        DECF    StringLength,f
                        BZ      ComparePasswordErr
                        BRA     ComparePasswordLoop
ComparePasswordErr:
                        MOVLW   _TooLongParameterError01
                        GOTO    CriticalError
; failure
ComparePasswordNE:
                        BCF     STATUS,Z
                        RETLW   0xFF
ComparePasswordOk:
                        BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
; Copy PasswordBuffer to ReenterPassswordBuffer
CopyPassword:
                        MOVLW   HIGH    PasswordBuffer
                        MOVWF   FSR0H
                        MOVLW   LOW     PasswordBuffer
                        MOVWF   FSR0L

                        MOVLW   HIGH    ReenterPasswordBuffer
                        MOVWF   FSR1H
                        MOVLW   LOW     ReenterPasswordBuffer
                        MOVWF   FSR1L

                        MOVLW   _PasswordLength
                        MOVWF   StringLength
CopyPasswordLoop:
                        MOVF    POSTINC0,w
                        MOVWF   POSTINC1
                        BZ      CopyPasswordRet
                        DECF    StringLength,f
                        BZ      CopyPasswordErr
                        BRA     CopyPasswordLoop
CopyPasswordErr:
                        MOVLW   _TooLongParameterError01
                        GOTO    CriticalError
CopyPasswordRet:
                        RETURN

;--------------------------------------------------------------------
DEBUG_DisplayPassword:
                        CALL    CMD_DisplayCRLF

                        MOVLW   HIGH    PasswordBuffer
                        MOVWF   FSR0H
                        MOVLW   LOW     PasswordBuffer
                        MOVWF   FSR0L
DEBUG_DisplayPasswordLoop:
                        MOVF    POSTINC0,w
                        BZ      DEBUG_DisplayPasswordRet
                        CALL    CMD_SendChar
                        BRA     DEBUG_DisplayPasswordLoop
DEBUG_DisplayPasswordRet:
                        CALL    CMD_DisplayCRLF
                        CALL    CMD_FlushOut
                        RETURN

;--------------------------------------------------------------------
; out: PasswordBuffer - password string
; out zero flag is set if OK (password entered with CR)
EnterPassword:
                        MOVLW   _PasswordLength-1
                        MOVWF   StringLength

                        MOVLW   HIGH    PasswordBuffer
                        MOVWF   FSR0H
                        MOVLW   LOW     PasswordBuffer
                        MOVWF   FSR0L
EnterPassword01:
                        CALL    GetByteFromCMD        ; T_GetChar
                        MOVWF   TempChar

;                        MOVF   TempChar,w
; backspace
                        MOVLW   BS
                        SUBWF   TempChar,w
                        BTFSC   STATUS,Z
                        GOTO    EnterPasswordBS
; ESC
                        MOVLW   ESC
                        SUBWF   TempChar,w
                        BTFSC   STATUS,Z
                        GOTO    EnterPasswordErrESC     ; return
; ENTER
                        MOVLW   CR
                        SUBWF   TempChar,w
                        BTFSC   STATUS,Z
                        GOTO    EnterPasswordCR
; remember current password character
                        MOVF    StringLength,w
                        BZ      EnterPasswordErrC
                        DECF    StringLength,f
                        MOVF    TempChar,w
                        MOVWF   POSTINC0
; display '*' instead of a real character
                        MOVLW   '*'
                        CALL    CMD_SendChar
                        CALL    CMD_FlushOut
                        GOTO    EnterPassword01
EnterPasswordErrC:
; ignore extra characters
                        GOTO    EnterPassword01
EnterPasswordCR:
; terminate string
                        CLRF    POSTINC0
                        GOTO    EnterPasswordOk
EnterPasswordBS:
; check if it is the initial position
                        MOVLW   HIGH    PasswordBuffer
                        SUBWF   FSR0H,w
                        BTFSS   STATUS,Z
                        BRA     EnterPasswordBS_C
                        MOVLW   LOW     PasswordBuffer
                        SUBWF   FSR0L,w
                        BTFSS   STATUS,Z
                        BRA     EnterPasswordBS_C
; initial position, do nothing
                        MOVLW   _PasswordLength
                        MOVWF   StringLength
                        BRA     EnterPasswordBS_C1
; not initial position, return back to single char
EnterPasswordBS_C:
                        INCF    StringLength,f

                        MOVLW   BS
                        CALL    CMD_SendChar
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        MOVLW   BS
                        CALL    CMD_SendChar
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        CALL    CMD_FlushOut

                        MOVF    POSTDEC0,w              ; dummy read - move to previous position
EnterPasswordBS_C1:
                        GOTO    EnterPassword01
EnterPasswordOk:
                        BSF     STATUS,Z
                        RETLW   0x00
EnterPasswordErrESC:
                        CLRF    POSTINC0
EnterPasswordErr:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
; Verifies SYSTEM_PASSWORD and CONFIG_PASSWORD
; If one of these is empty, access granted
; If both are set, a user is prompted to enter one.
; out: zero flag is set if success
VerifyPassword:
; check if SYSTEM_PASSWORD is not set
                        MOVLW   HIGH    _EEi_SYSTEM_PASSWORD
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SYSTEM_PASSWORD
                        MOVWF   iEE_AddressL
                        CALL    IntEE_Read
                        MOVWF   temp
                        SUBLW   0x00
                        BTFSC   STATUS,Z
                        GOTO    VerifyPasswordOk
; if EEPROM value is 0xFF (initial value), allow a user to enter.
                        MOVLW   0xFF
                        SUBWF   temp,w
                        BTFSC   STATUS,Z
                        GOTO    VerifyPasswordOk

; check if CONFIG_PASSWORD is not set
                        MOVLW   HIGH    _EEi_CONFIG_PASSWORD
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_CONFIG_PASSWORD
                        MOVWF   iEE_AddressL
                        CALL    IntEE_Read
                        SUBLW   0x00
                        BTFSC   STATUS,Z
                        GOTO    VerifyPasswordOk

                        MOVLW   D'5'    ; 
                        MOVWF   PasswordAttemptRetries

VerifyPassword00:
; both passwords set, prompt a user to enter one
                        MOVLW   HIGH    PasswordPromptMessage1
                        MOVWF   TBLPTRH
                        MOVLW   LOW     PasswordPromptMessage1
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut

                CALL    EnterPassword
                BNZ     VerifyPasswordErrC

;                        CALL    DEBUG_DisplayPassword
; verify passwords
                        CALL    VerifySystemPassword
                        BZ      VerifyPasswordOk
                        CALL    VerifyConfigPassword
                        BZ      VerifyPasswordOk
                        GOTO    VerifyPasswordErrC
VerifyPasswordErrC:
; Check remaining password attempts
                        DECF    PasswordAttemptRetries,f
                        BZ      VerifyPasswordErr
                        GOTO    VerifyPassword00
; success
VerifyPasswordOk:
                        BSF     STATUS,Z
                        RETLW   0x00
VerifyPasswordErr:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
; Compare PasswordBuffer and CONFIG_PASSWORD
VerifyConfigPassword:
                        MOVLW   HIGH    _EEi_CONFIG_PASSWORD
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_CONFIG_PASSWORD
                        MOVWF   iEE_AddressL
                        GOTO    VerifyPasswordRoutine
;--------------------------------------------------------------------
; Compare PasswordBuffer and SYSTEM_PASSWORD
VerifySystemPassword:
                        MOVLW   HIGH    _EEi_SYSTEM_PASSWORD
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SYSTEM_PASSWORD
                        MOVWF   iEE_AddressL
                        GOTO    VerifyPasswordRoutine
VerifyPasswordRoutine:
                        MOVLW   HIGH    PasswordBuffer
                        MOVWF   FSR0H
                        MOVLW   LOW     PasswordBuffer
                        MOVWF   FSR0L

                        MOVLW   _PasswordLength
                        MOVWF   StringLength
VerifyPasswordRoutineLoop:
                        CALL    IntEE_Read
                        SUBWF   INDF0,w
                        BTFSS   STATUS,Z
                        GOTO    VerifyPasswordRoutineErr
                        MOVF    INDF0,w         ; 0x00 = end of string - finished
                        BZ      VerifyPasswordRoutineOk
; compare next char
                        DECF    StringLength,f
                        BZ      VerifyPasswordRoutineErr        ; too long string = Error
                        MOVF    POSTINC0,w      ; dummy read
                        CALL    IncIntEE_Address
                        BRA     VerifyPasswordRoutineLoop
VerifyPasswordRoutineErr:
                        BCF     STATUS,Z
                        RETLW   0xFF
VerifyPasswordRoutineOk:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
#include "cmd_parser.asm"
;--------------------------------------------------------------------
; activity on PC terminal detected
TerminalMenu:
                        CALL    SetCMD_OutputDeviceToSerial1
;                        CALL    InitSerial1
                        CALL    EnableInterrupts

                        CALL    VerifyPassword
                        BTFSS   STATUS,Z
                        GOTO    TerminalMenuExit
#include "term1.asm"
TerminalMenuExit:
                        RETURN
;--------------------------------------------------------------------
; in: TBLPTRH, TBLPTRL: Message address in program memory (zero-terminated string)
; mod: ByteCounter
T_DisplayMessage:
                        MOVLW   0xFF
                        MOVWF   ByteCounter
T_DisplayMessage01:
                        TBLRD   *+
                        MOVF    TABLAT,w
                        BZ      T_DisplayMessageRet
                        CLRWDT
                        CALL    T_SendChar
                        DECF    ByteCounter,f
                        BZ      T_DisplayMessageRetErr
                        BRA     T_DisplayMessage01
T_DisplayMessageRet:
                        RETURN
T_DisplayMessageRetErr:
                        MOVLW   _NoEndOfDataDetected
                        GOTO    CriticalErrorReboot
;                        BRA     T_DisplayMessageRet

#if 0
;--------------------------------------------------------------------
; out: zero flag is set if char is valid
; mod: temp
VerifyChar:
                        MOVWF   temp
                        MOVLW   ' '
                        SUBWF   temp,w
                        BNC     VerifyCharErr
                        MOVLW   0x7F
                        SUBWF   temp,w
                        BC      VerifyCharErr
VerifyCharOk:
                        MOVF    temp,w
                        BSF     STATUS,Z
                        RETURN
VerifyCharErr:
                        MOVF    temp,w
                        BCF     STATUS,Z
                        RETURN
#endif

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
S1_DisplayHexValue:
                        MOVWF   HexValue
                        SWAPF   HexValue,w
; process higher 4 bits
                        RCALL   S1_DisplayHex01T
; Process lower 4 Bits
                        MOVF    HexValue,w
                        RCALL   S1_DisplayHex01T
                        MOVF    HexValue,w
                        RETURN

;--------------------------------------------------------------------
S1_DisplayHex01T:
                        ANDLW   0Fh
                        SUBLW   .10-1
                        BTFSC   STATUS,C
                        BRA     S1_NumberLT
; Letter (A..F)
                        XORLW   0FFh
                        ADDLW   'A'
                        BRA     S1_NumberL1T
S1_NumberLT:
                        ADDLW   0F6h    ; =-10
                        XORLW   0FFh
                        ADDLW   '0'
S1_NumberL1T:
                        BRA     S1_SendChar
S1_SendChar:
                        GOTO    HW_SerialSendByteW1

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
QS2_DisplayHexValue:
                        MOVWF   HexValue
                        SWAPF   HexValue,w
; process higher 4 bits
                        RCALL   QS2_DisplayHex01T
; Process lower 4 Bits
                        MOVF    HexValue,w
                        RCALL   QS2_DisplayHex01T
                        MOVF    HexValue,w
                        RETURN

;--------------------------------------------------------------------
QS2_DisplayHex01T:
                        ANDLW   0Fh
                        SUBLW   .10-1
                        BTFSC   STATUS,C
                        BRA     QS2_NumberLT
; Letter (A..F)
                        XORLW   0FFh
                        ADDLW   'A'
                        BRA     QS2_NumberL1T
QS2_NumberLT:
                        ADDLW   0F6h    ; =-10
                        XORLW   0FFh
                        ADDLW   '0'
QS2_NumberL1T:
                        BRA     QS2_SendChar
QS2_SendChar:
                        GOTO    PutByteToTX2_Queue

;--------------------------------------------------------------------
; in: current char ('0'..'9' expected)
; out: zero flag is set if error
; in/out: Digit8
ParseParamDecimal8:
                        CALL    ConvertCharToDigit
                        BZ      PNR_ParseParamDecimal8_Err
                        MOVWF   temp
; check range
                        MOVLW   D'9'+1
                        SUBWF   temp,w
                        BNC     PNR_ParseParamDecimal8_Nxt      ; temp<10 (0..9)
; range error
                        BRA     PNR_ParseParamDecimal8_Err
PNR_ParseParamDecimal8_Nxt:
; Param*=D'10'
                        MOVF    Digit8,w
                        ADDWF   Digit8,w
                        ADDWF   Digit8,w
                        ADDWF   Digit8,w
                        ADDWF   Digit8,w
                        MOVWF   Digit8
; + detected digit
                        ADDWF   temp,w
                        ADDWF   Digit8,f
; overflow check
                        BC      PNR_ParseParamDecimal8_Overflow
; OK
                        BCF     STATUS,Z
                        RETLW   0x00
PNR_ParseParamDecimal8_Overflow:
                        MOVLW   _PNR_ParseParamDecimal8_Overflow
                        GOTO    CriticalErrorReboot
; clear result on error
                        CLRF    Digit8
                        BRA     PNR_ParseParamDecimal8_Err
; incorrect parameter value (not decimal digit)
PNR_ParseParamDecimal8_Err:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
; out: 0x00 - LOCAL mode, 0x01 - REMOTE mode
CheckHostMode:
                        MOVLW   HIGH    _EEi_HOST_MODE
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_HOST_MODE
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Read
                        IORLW   0x00
                        RETURN

;--------------------------------------------------------------------
; in: w='0'..'9' (valid range)
; out:  w=0x00.. 0x09
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertCharToDigit:
                        MOVWF   temp
                        SUBLW   '0'-1
                        BTFSS   STATUS,C
                        SUBLW   ('0'-1-('9'+1))
; C=0 if W='0'..'9'
                        BC      ConvertCharToDigitErr
                        MOVLW   '0'
                        SUBWF   temp,w
; result is SUCCESS
                        BCF     STATUS,Z
                        RETURN
ConvertCharToDigitErr:
; result is FAILURE
                        BSF     STATUS,Z
                        RETLW   0x00    ; return 0x00

;--------------------------------------------------------------------
; in: WREG=Error code (to be written to EEi_LastError)
; Critical (unexpected) condition)
CriticalErrorReboot:
CriticalErrorHalt:
; disable interrupts
                        CLRF    INTCON

                        MOVWF   ErrorCode
#if 1
; send Error code to SERIAL1
                CALL    InitSerial1
		CALL	DisableSerial1_RX
;  send "ERROR:"
                MOVLW   CR
                CALL    HW_SerialSendByteW1
                MOVLW   LF
                CALL    HW_SerialSendByteW1
                MOVLW   'C'
                CALL    HW_SerialSendByteW1
                MOVLW   'r'
                CALL    HW_SerialSendByteW1
                MOVLW   'i'
                CALL    HW_SerialSendByteW1
                MOVLW   't'
                CALL    HW_SerialSendByteW1
                MOVLW   'i'
                CALL    HW_SerialSendByteW1
                MOVLW   'c'
                CALL    HW_SerialSendByteW1
                MOVLW   'a'
                CALL    HW_SerialSendByteW1
                MOVLW   'l'
                CALL    HW_SerialSendByteW1
                MOVLW   ' '
                CALL    HW_SerialSendByteW1
                MOVLW   'E'
                CALL    HW_SerialSendByteW1
                MOVLW   'r'
                CALL    HW_SerialSendByteW1
                MOVLW   'r'
                CALL    HW_SerialSendByteW1
                MOVLW   'o'
                CALL    HW_SerialSendByteW1
                MOVLW   'r'
                CALL    HW_SerialSendByteW1
                MOVLW   '.'
                CALL    HW_SerialSendByteW1
                MOVLW   ' '
                CALL    HW_SerialSendByteW1
                MOVLW   'C'
                CALL    HW_SerialSendByteW1
                MOVLW   'o'
                CALL    HW_SerialSendByteW1
                MOVLW   'd'
                CALL    HW_SerialSendByteW1
                MOVLW   'e'
                CALL    HW_SerialSendByteW1
                MOVLW   ':'
                CALL    HW_SerialSendByteW1
                MOVLW   ' '
                CALL    HW_SerialSendByteW1
                        MOVF    ErrorCode,w
                        CALL    S1_DisplayHexValue
                MOVLW   CR
                CALL    HW_SerialSendByteW1
                MOVLW   LF
                CALL    HW_SerialSendByteW1
#endif
                CALL    RAM_Dump

; read current error code
                        CALL    IntEE_Init
                        MOVLW   HIGH    _EEi_LastError
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_LastError
                        MOVWF   iEE_AddressL
                        CALL    IntEE_Read
                        SUBWF   ErrorCode,w
                        BZ      CriticalErrorHalt01     ; do not write if that error code is already written
; write ErrorCode to EEPROM
                        CALL    IntEE_Init
                        MOVLW   HIGH    _EEi_LastError
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_LastError
                        MOVWF   iEE_AddressL

                        MOVF    ErrorCode,w
                        CALL    IntEE_Write
CriticalErrorHalt01:

; Reset devices
                                CALL    ResetModem
                                CALL    ResetRelays

; reset all ports and LEDs
; set PORTA to Digital output mode
                                CLRF    LATA
                                MOVLW   (1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)
                                MOVWF   ADCON1
; set all bits to output
                                CLRF    TRISA

; disable SERIAL1
                                BCF     RCSTA1,SPEN

                                CLRF    LATC
                                MOVLW   0x00
                                MOVWF   TRISC

                                CLRF    LATD
                                MOVLW   0x00
                                MOVWF   TRISD

; disable SERIAL2
                                BCF     RCSTA2,SPEN

                                CLRF    LATG
                                MOVLW   0x00
                                MOVWF   TRISG

; deactivate TX1 LED
                                BSF     LATC,_TX1
; deactivate TX2 LED
                                BSF     LATG,_TX2

; Flash LEDs
                                MOVLW   0xFF
                                MOVWF   HexValue
CriticalErrorHaltLoop:
                        CLRF    INTCON
; 1: activate modem status LED
;                               BCF     TRISA,_MODEM_STATUS_LED
; activate LED
                                BSF     LATA,_MODEM_STATUS_LED
; 2: activate modem RX LED
                                BSF     LATD,_MODEM_RX_LED
; 3: activate modem TX LED
                                BSF     LATD,_MODEM_TX_LED
; activate modem CD LED
                                BSF     LATA,_MODEM_CD_LED
                                CALL    Delay100ms
; 1: deactivate LED
                                BCF     LATA,_MODEM_STATUS_LED
; 2: deactivate modem RX LED
                                BCF     LATD,_MODEM_RX_LED
; 3: deactivate modem TX LED
                                BCF     LATD,_MODEM_TX_LED
; deactivate modem CD LED
                                BCF     LATA,_MODEM_CD_LED
                                CALL    Delay100ms

                                DECFSZ  HexValue,f
                                BRA     CriticalErrorHaltLoop
                                RESET

;--------------------------------------------------------------------
CriticalErrorAA:
CriticalError:
                        CLRF    INTCON
; keep error code
                        MOVWF   ErrorCode
; KeepTOS
                MOVFF   TOSU,Data00
                MOVFF   TOSH,Data01
                MOVFF   TOSL,Data02
                POP
                MOVFF   TOSU,Data03
                MOVFF   TOSH,Data04
                MOVFF   TOSL,Data05
                BTFSS   STKPTR,STKFUL
                BRA     SkipStk
                MOVLW   0xFF
                MOVFF   WREG,Data03
                MOVFF   WREG,Data04
                MOVFF   WREG,Data05
SkipStk:

                CALL    DisableInterrupts

#if 0
; send Error code to SERIAL1
                CALL    InitSerial1
		CALL	DisableSerial1_RX
;  send "ERROR:"
                MOVLW   CR
                CALL    HW_SerialSendByteW1
                MOVLW   LF
                CALL    HW_SerialSendByteW1
                MOVLW   'C'
                CALL    HW_SerialSendByteW1
                MOVLW   'r'
                CALL    HW_SerialSendByteW1
                MOVLW   'i'
                CALL    HW_SerialSendByteW1
                MOVLW   't'
                CALL    HW_SerialSendByteW1
                MOVLW   'i'
                CALL    HW_SerialSendByteW1
                MOVLW   'c'
                CALL    HW_SerialSendByteW1
                MOVLW   'a'
                CALL    HW_SerialSendByteW1
                MOVLW   'l'
                CALL    HW_SerialSendByteW1
                MOVLW   ' '
                CALL    HW_SerialSendByteW1
                MOVLW   'E'
                CALL    HW_SerialSendByteW1
                MOVLW   'r'
                CALL    HW_SerialSendByteW1
                MOVLW   'r'
                CALL    HW_SerialSendByteW1
                MOVLW   'o'
                CALL    HW_SerialSendByteW1
                MOVLW   'r'
                CALL    HW_SerialSendByteW1
                MOVLW   '.'
                CALL    HW_SerialSendByteW1
                MOVLW   ' '
                CALL    HW_SerialSendByteW1
                MOVLW   'C'
                CALL    HW_SerialSendByteW1
                MOVLW   'o'
                CALL    HW_SerialSendByteW1
                MOVLW   'd'
                CALL    HW_SerialSendByteW1
                MOVLW   'e'
                CALL    HW_SerialSendByteW1
                MOVLW   ':'
                CALL    HW_SerialSendByteW1
                MOVLW   ' '
                CALL    HW_SerialSendByteW1
                        MOVF    ErrorCode,w
                        CALL    S1_DisplayHexValue
#endif
#if 0
                        MOVF    ErrorCode,w
                        CALL    S1_DisplayHexValue
                MOVLW   ' '
                CALL    HW_SerialSendByteW1
                MOVLW   CR
                        MOVFF   SensorNumber,WREG
                        CALL    S1_DisplayHexValue
                MOVLW   ' '
                CALL    HW_SerialSendByteW1
                        MOVFF   iEE_AddressH,WREG
                        CALL    S1_DisplayHexValue
                        MOVFF   iEE_AddressL,WREG
                        CALL    S1_DisplayHexValue
                MOVLW   ' '
                CALL    HW_SerialSendByteW1

;               CALL    HW_SerialSendByteW1
;               MOVLW   LF
;               CALL    HW_SerialSendByteW1

#endif
               CALL    DisableInterrupts
               MOVF    ErrorCode,w
               GOTO    CriticalErrorHalt
;        RESET
;        HALT
;                        RETURN

;--------------------------------------------------------------------
#include        "cmd_pout.asm"

;--------------------------------------------------------------------
RAM_Dump:
;                RETURN
#if 1
; Display TOS value
                CALL    T_DisplayCRLF
                MOVLW   'T'
                CALL    T_SendChar
                MOVLW   'O'
                CALL    T_SendChar
                MOVLW   'S'
                CALL    T_SendChar
                MOVLW   ':'
                CALL    T_SendChar
; show data            
                MOVFF   Data00,WREG
                CALL    S1_DisplayHexValue
                MOVFF   Data01,WREG
                CALL    S1_DisplayHexValue
                MOVFF   Data02,WREG
                CALL    S1_DisplayHexValue
                MOVLW   ','
                CALL    T_SendChar
                MOVFF   Data03,WREG
                CALL    S1_DisplayHexValue
                MOVFF   Data04,WREG
                CALL    S1_DisplayHexValue
                MOVFF   Data05,WREG
                CALL    S1_DisplayHexValue
                CALL    T_DisplayCRLF
#endif
#if 0
                CALL    T_DisplayCRLF
                MOVFF   PCLATU,WREG
                CALL    S1_DisplayHexValue
                MOVFF   PCLATH,WREG
                CALL    S1_DisplayHexValue
#endif
                        LFSR    FSR1,0x0000
RAM_Dump01:
; print address
                        CLRWDT
                        MOVF    FSR1H,w
                        CALL    S1_DisplayHexValue
                        MOVF    FSR1L,w
                        CALL    S1_DisplayHexValue
                        MOVLW   ' '
                        CALL    T_SendChar
; print 16 bytes
RAM_Dump02:
                        CLRWDT
                        MOVF    POSTINC1,w
                        CALL    S1_DisplayHexValue
                        MOVLW   ' '
                        CALL    T_SendChar
                        MOVLW   0x03
                        ANDWF   FSR1L,w
                        BNZ     RAM_Dump03
                        MOVLW   ' '
                        CALL    T_SendChar
RAM_Dump03:
                        MOVLW   0x0F
                        ANDWF   FSR1L,w
                        BNZ     RAM_Dump02
                        CALL    T_DisplayCRLF

                        MOVLW   0x0D            ; 0x0000..0x0CFF
                        SUBWF   FSR1H,w
                        BNZ     RAM_Dump01
                        RETURN

#if 0
;--------------------------------------------------------------------
; DeviceID: {String}
_DeviceID:
                        DB      'D','e'
                        DB      'v','i'
                        DB      'c','e'
                        DB      'I','D'
                        DB      0x00,0x00
#endif

;--------------------------------------------------------------------
TerminalStartMessage:
                        DB      CR,LF
                        DB      '>',' '
                        DB      'M','D'
                        DB      '2',' '
                        DB      'C','o'
                        DB      'n','f'
                        DB      'i','g'
                        DB      'u','r'
                        DB      'a','t'
                        DB      'i','o'
                        DB      'n',' '
                        DB      'm','e'
                        DB      'n','u'
                        DB      ' ','<'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
UnrecognizedCommandMessage:
                        DB      CR,LF
                        DB      'U','n'
                        DB      'r','e'
                        DB      'c','o'
                        DB      'g','n'
                        DB      'i','z'
                        DB      'e','d'
                        DB      ' ','c'
                        DB      'o','m'
                        DB      'm','a'
                        DB      'n','d'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
VersionMessage:
                        DB      CR,LF
                        DB      'M','D'
                        DB      '2',' '
                        DB      'V','e'
                        DB      'r','.'
                        DB      VERSION_STRING01,VERSION_STRING02
                        DB      VERSION_STRING03,VERSION_STRING04
                        DB      VERSION_STRING05,VERSION_STRING06
                        DB      VERSION_STRING07,VERSION_STRING08
                        DB      VERSION_STRING09,VERSION_STRING10
                        DB      CR,LF
                        DB      0x00,0x00
;--------------------------------------------------------------------
TerminalTimeoutMessage:
                        DB      CR,LF
                        DB      LF,'I'
                        DB      'n','a'
                        DB      'c','t'
                        DB      'i','v'
                        DB      'i','t'
                        DB      'y',' '
                        DB      't','i'
                        DB      'm','e'
                        DB      'o','u'
                        DB      't',' '
                        DB      '-',' '
                        DB      'r','e'
                        DB      'b','o'
                        DB      'o','t'
                        DB      ' ',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
TerminalOkMessage:
                        DB      CR,LF
                        DB      'O','k'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
TerminalErrorMessage:
                        DB      CR,LF
                        DB      'E','r'
                        DB      'r','o'
                        DB      'r',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
IntEE_BadChecksumMessage:
                        DB      CR,LF
                        DB      'W','A'
                        DB      'R','N'
                        DB      'I','N'
                        DB      'G',':'
                        DB      ' ','I'
                        DB      'n','c'
                        DB      'o','r'
                        DB      'r','e'
                        DB      'c','t'
                        DB      ' ','E'
                        DB      'E','P'
                        DB      'R','O'
                        DB      'M',' '
                        DB      's','i'
                        DB      'g','n'
                        DB      'a','t'
                        DB      'u','r'
                        DB      'e',CR
                        DB      LF,0x00
;--------------------------------------------------------------------
IO_LoopbackMessage:
                        DB      CR,LF
                        DB      'I','n'
                        DB      'p','u'
                        DB      't',' '
                        DB      'a','n'
                        DB      'd',' '
                        DB      'o','u'
                        DB      't','p'
                        DB      'u','t'
                        DB      ' ','p'
                        DB      'o','r'
                        DB      't','s'
                        DB      ' ','l'
                        DB      'o','o'
                        DB      'p','b'
                        DB      'a','c'
                        DB      'k',' '
                        DB      't','e'
                        DB      's','t'
                        DB      ' ','-'
                        DB      ' ','p'
                        DB      'l','e'
                        DB      'a','s'
                        DB      'e',' '
                        DB      'c','o'
                        DB      'n','n'
                        DB      'e','c'
                        DB      't',' '
                        DB      's','p'
                        DB      'e','c'
                        DB      'i','a'
                        DB      'l',' '
                        DB      'c','a'
                        DB      'b','l'
                        DB      'e','s'
                        DB      '.',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
ModemTestWelcomeMessage:
                        DB      CR,LF
                        DB      'M','o'
                        DB      'd','e'
                        DB      'm',' '
                        DB      't','e'
                        DB      's','t'
                        DB      ' ','m'
                        DB      'e','n'
                        DB      'u','.'
                        DB      ' ','P'
                        DB      'l','e'
                        DB      'a','s'
                        DB      'e',' '
                        DB      'u','s'
                        DB      'e',' '
                        DB      'A','T'
                        DB      ' ','c'
                        DB      'o','m'
                        DB      'm','a'
                        DB      'n','d'
                        DB      's',' '
                        DB      't','o'
                        DB      ' ','c'
                        DB      'h','e'
                        DB      'c','k'
                        DB      ' ','t'
                        DB      'h','e'
                        DB      ' ','m'
                        DB      'o','d'
                        DB      'e','m'
                        DB      '.',' '
                        DB      'P','r'
                        DB      'e','s'
                        DB      's',' '
                        DB      'E','S'
                        DB      'C',' '
                        DB      't','o'
                        DB      ' ','e'
                        DB      'x','i'
                        DB      't','.'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
InputsTestWelcomeMessage:
                        DB      CR,LF
                        DB      'I','n'
                        DB      'p','u'
                        DB      't',' '
                        DB      'p','o'
                        DB      'r','t'
                        DB      's',' '
                        DB      't','e'
                        DB      's','t'
                        DB      '.',' '
                        DB      'P','r'
                        DB      'e','s'
                        DB      's',' '
                        DB      'a','n'
                        DB      'y',' '
                        DB      'k','e'
                        DB      'y',' '
                        DB      't','o'
                        DB      ' ','c'
                        DB      'a','n'
                        DB      'c','e'
                        DB      'l',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
RAM_TestWelcomeMessage:
                        DB      CR,LF
                        DB      'S','R'
                        DB      'A','M'
                        DB      ' ','('
                        DB      '1','2'
                        DB      '8','K'
                        DB      'B',')'
                        DB      ' ','t'
                        DB      'e','s'
                        DB      't','.'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
SRAM_TestFailureMessage:
                        DB      CR,LF
                        DB      'S','R'
                        DB      'A','M'
                        DB      ' ','t'
                        DB      'e','s'
                        DB      't',' '
                        DB      'f','a'
                        DB      'i','l'
                        DB      'e','d'
                        DB      '.',' '
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
ER_TestWelcomeMessage:
                        DB      CR,LF
                        DB      'R','A'
                        DB      'M',' '
                        DB      'c','h'
                        DB      'i','p'
                        DB      ' ','t'
                        DB      'e','s'
                        DB      't',' '
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
ER_TestError01_Message:
                        DB      CR,LF
                        DB      'E','r'
                        DB      'r','o'
                        DB      'r',':'
                        DB      ' ','0'
                        DB      '1',' '
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
ER_TestError02_Message:
                        DB      CR,LF
                        DB      'E','r'
                        DB      'r','o'
                        DB      'r',':'
                        DB      ' ','0'
                        DB      '2',' '
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
ER_TestError03_Message:
                        DB      CR,LF
                        DB      'E','r'
                        DB      'r','o'
                        DB      'r',':'
                        DB      ' ','0'
                        DB      '3',' '
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
LastErrorCodeMessage01:
                        DB      'L','a'
                        DB      's','t'
                        DB      ' ','E'
                        DB      'r','r'
                        DB      'o','r'
                        DB      ' ','c'
                        DB      'o','d'
                        DB      'e',' '
                        DB      'i','s'
                        DB      ':',' '
                        DB      '0','x'
                        DB      0x00,0x00
;--------------------------------------------------------------------
LastErrorCodeMessage02:
                        DB      '.',' '
                        DB      'U','s'
                        DB      'e',' '
                        DB      '"','C'
                        DB      'L','E'
                        DB      'A','R'
                        DB      '_','E'
                        DB      'R','R'
                        DB      'O','R'
                        DB      'S','"'
                        DB      ' ','c'
                        DB      'o','m'
                        DB      'm','a'
                        DB      'n','d'
                        DB      '.',CR
                        DB      LF,0x00


;--------------------------------------------------------------------
RebootingMessage:
                        DB      CR,LF
                        DB      'R','e'
                        DB      's','t'
                        DB      'a','r'
                        DB      't','i'
                        DB      'n','g'
                        DB      '.','.'
                        DB      '.',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
PasswordPromptMessage1:
                        DB      CR,LF
                        DB      'P','a'
                        DB      's','s'
                        DB      'w','o'
                        DB      'r','d'
                        DB      ':',0x00

;--------------------------------------------------------------------
SystemPasswordPromptMessage:
                        DB      CR,LF
                        DB      'E','n'
                        DB      't','e'
                        DB      'r',' '
                        DB      'S','Y'
                        DB      'S','T'
                        DB      'E','M'
                        DB      ' ','P'
                        DB      'A','S'
                        DB      'S','W'
                        DB      'O','R'
                        DB      'D',':'
                        DB      0x00,0x00

;--------------------------------------------------------------------
ConfigPasswordPromptMessage:
                        DB      CR,LF
                        DB      'E','n'
                        DB      't','e'
                        DB      'r',' '
                        DB      'c','o'
                        DB      'n','f'
                        DB      'i','g'
                        DB      ' ','p'
                        DB      'a','s'
                        DB      's','w'
                        DB      'o','r'
                        DB      'd',':'
                        DB      0x00,0x00

;--------------------------------------------------------------------
EnterCurrentPasswordMessage:
                        DB      CR,LF
                        DB      'E','n'
                        DB      't','e'
                        DB      'r',' '
                        DB      'c','u'
                        DB      'r','r'
                        DB      'e','n'
                        DB      't',' '
                        DB      'p','a'
                        DB      's','s'
                        DB      'w','o'
                        DB      'r','d'
                        DB      ':',0x00

;--------------------------------------------------------------------
ReenterPasswordPromptMessage:
                        DB      CR,LF
                        DB      'R','e'
                        DB      '-','e'
                        DB      'n','t'
                        DB      'e','r'
                        DB      ' ','p'
                        DB      'a','s'
                        DB      's','w'
                        DB      'o','r'
                        DB      'd',':'
                        DB      0x00,0x00

;--------------------------------------------------------------------
PasswordNotSetMessage:
                        DB      CR,LF
                        DB      'P','a'
                        DB      's','s'
                        DB      'w','o'
                        DB      'r','d'
                        DB      ' ','n'
                        DB      'o','t'
                        DB      ' ','s'
                        DB      'e','t'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
PasswordModifiedMessage:
                        DB      CR,LF
                        DB      'P','a'
                        DB      's','s'
                        DB      'w','o'
                        DB      'r','d'
                        DB      ' ','m'
                        DB      'o','d'
                        DB      'i','f'
                        DB      'i','e'
                        DB      'd',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
RelayTestMessage:
                        DB      CR,LF
                        DB      'R','e'
                        DB      'l','a'
                        DB      'y',' '
                        DB      't','e'
                        DB      's','t'
                        DB      '.',' '
                        DB      'P','r'
                        DB      'e','s'
                        DB      's',' ' ;CR
                        DB      0x27,'+'
                        DB      0x27,' '
                        DB      't','o'
                        DB      ' ','s'
                        DB      'e','l'
                        DB      'e','c'
                        DB      't',' '
                        DB      'n','e'
                        DB      'x','t'
                        DB      ' ','r'
                        DB      'e','l'
                        DB      'a','y'
                        DB      ',',' ' ;CR
                        DB      0x27,'-'
                        DB      0x27,' '
                        DB      't','o'
                        DB      ' ','s'
                        DB      'e','l'
                        DB      'e','c'
                        DB      't',' '
                        DB      'p','r'
                        DB      'e','v'
                        DB      'i','o'
                        DB      'u','s'
                        DB      ' ','r'
                        DB      'e','l'
                        DB      'a','y'
                        DB      ',',' ' ;CR
                        DB      CR,LF
                        DB      0x27,'S'
                        DB      'P','A'
                        DB      'C','E'
                        DB      0x27,'-'
                        DB      't','o'
                        DB      'g','g'
                        DB      'l','e'
                        DB      '.',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
T_InactivityTimeoutMessage
                        DB      CR,LF
                        DB      'I','n'
                        DB      'a','c'
                        DB      't','i'
                        DB      'v','i'
                        DB      't','y'
                        DB      ' ','t'
                        DB      'i','m'
                        DB      'e','o'
                        DB      'u','t'
                        DB      '.',CR
                        DB      LF,0x00

#if SELFTEST_MODE
;--------------------------------------------------------------------
TestVersionMessage:
                        DATA    CR,LF,"MD2 Ver."
                        DATA    VERSION_STRING01,VERSION_STRING02
                        DATA    VERSION_STRING03,VERSION_STRING04
                        DATA    VERSION_STRING05,VERSION_STRING06
                        DATA    VERSION_STRING07,VERSION_STRING08
                        DATA    VERSION_STRING09,VERSION_STRING10
                        DATA    CR,LF,0x00
SRAM_TestFinishedMessage:
                        DATA    CR,LF,"SRAM test finished.",CR,LF,0x00
#endif


#include "messages.asm"
;--------------------------------------------------------------------
;End of program

                END
