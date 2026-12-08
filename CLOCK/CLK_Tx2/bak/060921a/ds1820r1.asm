;--------------------------------------------------------------------
; DS1820 temperature sensor routines (for PIC18)
; Modified: 2006-0128
;--------------------------------------------------------------------
; Modified: FSR1

; RAM used:
; SensorPresenseFlag
; DS1820_Command
; DS1820_BitCounter
; DelayValueH
; DelayValueL

; Ports used
DSPORT0_RD      EQU PORTA
DSPORT0_TRIS    EQU TRISA
DSPORT0_WR      EQU LATA
DSPORT0_BIT     EQU _T_SENSOR_IO_0

DSPORT1_RD      EQU PORTA
DSPORT1_TRIS    EQU TRISA
DSPORT1_WR      EQU LATA
DSPORT1_BIT     EQU _T_SENSOR_IO_1

;--------------------------------------------------------------------
; external routines used:
; PutByteToTX_Queue

;--------------------------------------------------------------------
DisplayTemperature:
; sensor #0
            CALL    CheckDS1820_0
            BCF     SensorPresenseFlag,0
            BTFSC   STATUS,Z
            BSF     SensorPresenseFlag,0
; sensor #1
            CALL    CheckDS1820_1
            BCF     SensorPresenseFlag,1
            BTFSC   STATUS,Z
            BSF     SensorPresenseFlag,1

            CALL    ReadDS1820_0_FirstCmd
            CALL    ReadDS1820_1_FirstCmd

; Delay 
            CALL    Delay1000ms

#if 0
; #0
            BTFSC   SensorPresenseFlag,0
            CALL    MeasureTemperatureT0
            BTFSS   SensorPresenseFlag,0
            CALL    DisplayNA

            MOVLW   ','
            CALL    T_SendChar
; #1
            BTFSC   SensorPresenseFlag,1
            CALL    MeasureTemperatureT1
            BTFSS   SensorPresenseFlag,1
            CALL    DisplayNA

            CALL    T_DisplayCRLF
#endif
            RETURN

#if 0
;--------------------------------------------------------------------
ReadSensors:
; sensor #0
            CALL    CheckDS1820_0
            BCF     SensorPresenseFlag,0
            BTFSC   STATUS,Z
            BSF     SensorPresenseFlag,0
; sensor #1
            CALL    CheckDS1820_1
            BCF     SensorPresenseFlag,1
            BTFSC   STATUS,Z
            BSF     SensorPresenseFlag,1

            CALL    ReadDS1820_0_FirstCmd
            CALL    ReadDS1820_1_FirstCmd

; Delay 
            CALL    Delay1000ms

; #0
                BTFSS   SensorPresenseFlag,0
                BRA     ReadSensors0_NA

                CALL    ReadDS1820_0
                BNZ     ReadSensors0_NA ; error
                BRA     ReadSensors0_Nxt
ReadSensors0_NA:
                CLRF    DSSIGN
                CLRF    DSMAG
ReadSensors0_Nxt:
                MOVF    DSSIGN,w
                MOVWF   S0_DSSIGN
                MOVF    DSMAG,w
                MOVWF   S0_DSMAG
; #0
                BTFSS   SensorPresenseFlag,1
                BRA     ReadSensors1_NA
                CALL    ReadDS1820_1
                BNZ     ReadSensors0_NA ; error

                BRA     ReadSensors1_Nxt
ReadSensors1_NA:
                CLRF    DSSIGN
                CLRF    DSMAG
ReadSensors1_Nxt:
                MOVF    DSSIGN,w
                MOVWF   S1_DSSIGN
                MOVF    DSMAG,w
                MOVWF   S1_DSMAG
                RETURN
#endif
;--------------------------------------------------------------------
DisplayNA:
#if 0
            MOVLW   'N'
            CALL    T_SendChar
            MOVLW   'A'
            CALL    T_SendChar
#endif
            RETURN

;--------------------------------------------------------------------
MeasureTemperatureT0:
            CALL    ReadDS1820_0
            BTFSS   STATUS,Z
            GOTO    MeasureTemperatureT0_Error
; Results 
#if 0
; only for testing
            MOVLW   'T'
            CALL    T_SendChar
            MOVLW   '0'
            CALL    T_SendChar
            MOVLW   ':'
            CALL    T_SendChar
            MOVF    DSSIGN,w
            CALL    T_DisplayHexValue
            MOVF    DSMAG,W
            CALL    T_DisplayHexValue
            CALL    T_DisplayCRLF
#endif
#if 1
; check sign
            MOVF    DSSIGN,f
            BCF     STATUS,C
            BTFSS   STATUS,Z
            BSF     STATUS,C
            RRCF    DSMAG,w

; Display temperature on terminal and place to [FSR1]
;;            LFSR    FSR1,EnvTemperatureText
;;            CALL    ConvertTemperatureToText
;;            LFSR    FSR1,EnvTemperatureText
;;            CALL    T_DisplayMessageFSR1

#endif
            GOTO    MeasureTemperatureT0_Ret
MeasureTemperatureT0_Error:
;;            MOVLW   'N'
;;            CALL    T_SendChar
;;            MOVLW   'A'
;;            CALL    T_SendChar
;           CALL    T_DisplayCRLF
            GOTO    MeasureTemperatureT0_Ret
MeasureTemperatureT0_Ret:
            RETURN

;--------------------------------------------------------------------
; Check Sensor #0 presense
CheckDS1820_0:
; initialize ports (High-Z)
            BSF     DSPORT0_WR,DSPORT0_BIT
            BSF     DSPORT0_TRIS,DSPORT0_BIT
            CALL    Delay720us
; Generate "START"
            BCF     DSPORT0_TRIS,DSPORT0_BIT  ; to OUT
            BCF     DSPORT0_WR,DSPORT0_BIT   ; LOW
            CALL    Delay720us
; Deactivate RESET
            BSF     DSPORT0_TRIS,DSPORT0_BIT  ; to IN
            BSF     DSPORT0_WR,DSPORT0_BIT   ; prepare for future
; Wait
            CALL    Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
            BTFSC   DSPORT0_RD,DSPORT0_BIT
            BRA     ReadDS1820_0_NA

            CALL    Delay720us
; Check presense (Should be HIGH if Present)
            BTFSS   DSPORT0_RD,DSPORT0_BIT
            BRA     ReadDS1820_0_NA
; DS1820 PRESENSE verified OK
; 
            BSF STATUS,Z
            RETLW   0x00


;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_0:
;           CALL    Delay1000ms

            CALL    ReadDataFromDS1820_0
            SUBLW   0xFF
            BTFSS   STATUS,Z
            GOTO    ReadDS1820_0_NR
; Device is READY

; Generate "START"
            BCF     DSPORT0_TRIS,DSPORT0_BIT  ; to OUT
        BCF     DSPORT0_WR,DSPORT0_BIT   ; Low
            CALL    Delay720us
; Deactivate RESET
            BSF     DSPORT0_TRIS,DSPORT0_BIT  ; to IN
        BSF DSPORT0_WR,DSPORT0_BIT  ; High
; Wait
#if 0
            CALL    Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
            BTFSC   DSPORT0_RD,DSPORT0_BIT
            GOTO    ReadDS1820_0_NA
#endif
            CALL    Delay720us
#if 0
; Check presense (Should be HIGH if Present)
            BTFSS   DSPORT0_RD,DSPORT0_BIT
            GOTO    ReadDS1820_0_NA
; DS1820 PRESENSE verified OK
#endif
                MOVLW   0xCC            ; Skip PROM command
            CALL    SendCmdToDS1820_0

                MOVLW   0xBE            ; Read SCRATCHPAD
            CALL    SendCmdToDS1820_0

            CALL    ReadDataFromDS1820_0
            MOVWF   DSMAG

            CALL    ReadDataFromDS1820_0
            MOVWF   DSSIGN

; Set HIGH-Z
            BSF DSPORT0_TRIS,DSPORT0_BIT

            GOTO    ReadDS1820_0_OK
; Sensor not present
ReadDS1820_0_NA:
            BCF STATUS,Z
            RETLW   0xFF
ReadDS1820_0_NR:
            MOVF    DS1820_ReadData,w
            CALL    T_DisplayHexValue
            MOVLW   ' '
            CALL    T_SendChar
            MOVLW   'N'
            CALL    T_SendChar
            MOVLW   'R'
            CALL    T_SendChar
;           CALL    T_DisplayCRLF
            BCF STATUS,Z
            RETLW   0xFE
ReadDS1820_0_OK:
            BSF STATUS,Z
            RETLW   0x00

;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_0:
            MOVLW   0x00
            MOVWF   DS1820_ReadData
                MOVLW   0x08
                MOVWF   DS1820_BitCounter
ReadDataFromDS1820_0a:
; Set LOW level
            BCF     DSPORT0_WR,DSPORT0_BIT
            BCF     DSPORT0_TRIS,DSPORT0_BIT  ; to OUT
; delay 1us min
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
; set HighZ
            BSF     DSPORT0_TRIS,DSPORT0_BIT

            CALL    DelayN16
; Read Data bit
                BCF     STATUS,C
                BTFSC   DSPORT0_RD,DSPORT0_BIT
                BSF     STATUS,C

                RRCF DS1820_ReadData,f
; wait between bits
            CALL    Delay1000us

; check if all bits processed
                DECFSZ  DS1820_BitCounter,f
                GOTO    ReadDataFromDS1820_0a
; Place result to WREG
            MOVF    DS1820_ReadData,w
            RETURN

;--------------------------------------------------------------------
ReadDS1820_0_FirstCmd:
            CALL    DisableInterrupts
            CALL    Delay1000us
; init parameters
                MOVLW   0xCC            ; Skip PROM command
            CALL    SendCmdToDS1820_0

            CALL    Delay1000ms
                MOVLW   0x44            ; StartConvertion
            CALL    SendCmdToDS1820_0
            RETURN

;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_0:
            MOVWF   DS1820_Command
                MOVLW   0x08
                MOVWF   DS1820_BitCounter
SendCmdToDS1820_0a:
; Set LOW level
                BCF     DSPORT0_WR,DSPORT0_BIT
                BCF     DSPORT0_TRIS,DSPORT0_BIT      ; to OUT
; Delay 1us min (7us here)
            CALL    DelayN13
; check if data=1 then set HIGH-Z
                BCF     STATUS,C
                RRCF    DS1820_Command,f
                MOVF    DS1820_Command,w
                BTFSS   STATUS,C
                GOTO    SendCmdToDS1820_0b
                BSF     DSPORT0_TRIS,DSPORT0_BIT
SendCmdToDS1820_0b:
; Delay 60us min (111 cmd @ 7.3728MHz)
                CALL    Delay60us
; set data HIGH-Z anyway
                BSF     DSPORT0_TRIS,DSPORT0_BIT
; wait between bits
            CALL    Delay1000us
; check if all bits processed
                DECF    DS1820_BitCounter,f
                MOVF    DS1820_BitCounter,w
                BTFSS   STATUS,Z
                GOTO    SendCmdToDS1820_0a
;
            RETURN

;--------------------------------------------------------------------
MeasureTemperatureT1:
            CALL    ReadDS1820_1
            BTFSS   STATUS,Z
            GOTO    MeasureTemperatureT1_Error
; Results 
#if 0
; only for testing
            MOVLW   'T'
            CALL    T_SendChar
            MOVLW   '0'
            CALL    T_SendChar
            MOVLW   ':'
            CALL    T_SendChar
            MOVF    DSSIGN,w
            CALL    T_DisplayHexValue
            MOVF    DSMAG,W
            CALL    T_DisplayHexValue
            CALL    T_DisplayCRLF
#endif
#if 1
; check sign
            MOVF    DSSIGN,f
            BCF     STATUS,C
            BTFSS   STATUS,Z
            BSF     STATUS,C
            RRCF    DSMAG,w

; Display temperature on terminal and place to [FSR1]
;;            LFSR    FSR1,EnvTemperatureText
;;            CALL    ConvertTemperatureToText
;;            LFSR    FSR1,EnvTemperatureText
;;            CALL    T_DisplayMessageFSR1

#endif
            GOTO    MeasureTemperatureT1_Ret
MeasureTemperatureT1_Error:
;;            MOVLW   'N'
;;            CALL    T_SendChar
;;            MOVLW   'A'
;;            CALL    T_SendChar
;           CALL    T_DisplayCRLF
            GOTO    MeasureTemperatureT1_Ret
MeasureTemperatureT1_Ret:
            RETURN

;--------------------------------------------------------------------
; Check Sensor #1 presense
CheckDS1820_1:
; initialize ports (High-Z)
            BSF     DSPORT1_WR,DSPORT1_BIT
            BSF     DSPORT1_TRIS,DSPORT1_BIT
            CALL    Delay720us
; Generate "START"
            BCF     DSPORT1_TRIS,DSPORT1_BIT  ; to OUT
            BCF     DSPORT1_WR,DSPORT1_BIT   ; LOW
            CALL    Delay720us
; Deactivate RESET
            BSF     DSPORT1_TRIS,DSPORT1_BIT  ; to IN
            BSF     DSPORT1_WR,DSPORT1_BIT   ; prepare for future
; Wait
            CALL    Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
            BTFSC   DSPORT0_RD,DSPORT1_BIT
            BRA     ReadDS1820_1_NA

            CALL    Delay720us
; Check presense (Should be HIGH if Present)
            BTFSS   DSPORT1_RD,DSPORT1_BIT
            BRA     ReadDS1820_1_NA
; DS1820 PRESENSE verified OK
; 
            BSF STATUS,Z
            RETLW   0x00


;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_1:
;           CALL    Delay1000ms

            CALL    ReadDataFromDS1820_1
            SUBLW   0xFF
            BTFSS   STATUS,Z
            GOTO    ReadDS1820_1_NR
; Device is READY

; Generate "START"
            BCF     DSPORT1_TRIS,DSPORT1_BIT  ; to OUT
        BCF     DSPORT1_WR,DSPORT1_BIT   ; Low
            CALL    Delay720us
; Deactivate RESET
            BSF     DSPORT1_TRIS,DSPORT1_BIT  ; to IN
        BSF DSPORT1_WR,DSPORT1_BIT  ; High
; Wait
#if 0
            CALL    Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
            BTFSC   DSPORT1_RD,DSPORT1_BIT
            GOTO    ReadDS1820_1_NA
#endif
            CALL    Delay720us
#if 0
; Check presense (Should be HIGH if Present)
            BTFSS   DSPORT1_RD,DSPORT1_BIT
            GOTO    ReadDS1820_1_NA
; DS1820 PRESENSE verified OK
#endif
                MOVLW   0xCC            ; Skip PROM command
            CALL    SendCmdToDS1820_1

                MOVLW   0xBE            ; Read SCRATCHPAD
            CALL    SendCmdToDS1820_1

            CALL    ReadDataFromDS1820_1
            MOVWF   DSMAG

            CALL    ReadDataFromDS1820_1
            MOVWF   DSSIGN

; Set HIGH-Z
            BSF DSPORT1_TRIS,DSPORT1_BIT

            GOTO    ReadDS1820_1_OK
; Sensor not present
ReadDS1820_1_NA:
            BCF STATUS,Z
            RETLW   0xFF
ReadDS1820_1_NR:
            MOVF    DS1820_ReadData,w
            CALL    T_DisplayHexValue
            MOVLW   ' '
            CALL    T_SendChar
            MOVLW   'N'
            CALL    T_SendChar
            MOVLW   'R'
            CALL    T_SendChar
;           CALL    T_DisplayCRLF
            BCF STATUS,Z
            RETLW   0xFE
ReadDS1820_1_OK:
            BSF STATUS,Z
            RETLW   0x00

;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_1:
            MOVLW   0x00
            MOVWF   DS1820_ReadData
                MOVLW   0x08
                MOVWF   DS1820_BitCounter
ReadDataFromDS1820_1a:
; Set LOW level
            BCF     DSPORT1_WR,DSPORT1_BIT
            BCF     DSPORT1_TRIS,DSPORT1_BIT  ; to OUT
; delay 1us min
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
; set HighZ
            BSF     DSPORT1_TRIS,DSPORT1_BIT

            CALL    DelayN16
; Read Data bit
                BCF     STATUS,C
                BTFSC   DSPORT1_RD,DSPORT1_BIT
                BSF     STATUS,C

                RRCF DS1820_ReadData,f
; wait between bits
            CALL    Delay1000us

; check if all bits processed
                DECFSZ  DS1820_BitCounter,f
                GOTO    ReadDataFromDS1820_1a
; Place result to WREG
            MOVF    DS1820_ReadData,w
            RETURN

;--------------------------------------------------------------------
ReadDS1820_1_FirstCmd:
            CALL    DisableInterrupts
            CALL    Delay1000us
; init parameters
                MOVLW   0xCC            ; Skip PROM command
            CALL    SendCmdToDS1820_1

            CALL    Delay1000ms
                MOVLW   0x44            ; StartConvertion
            CALL    SendCmdToDS1820_1
            RETURN

;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_1:
            MOVWF   DS1820_Command
                MOVLW   0x08
                MOVWF   DS1820_BitCounter
SendCmdToDS1820_1a:
; Set LOW level
                BCF     DSPORT1_WR,DSPORT1_BIT
                BCF     DSPORT1_TRIS,DSPORT1_BIT      ; to OUT
; Delay 1us min (7us here)
            CALL    DelayN13
; check if data=1 then set HIGH-Z
                BCF     STATUS,C
                RRCF    DS1820_Command,f
                MOVF    DS1820_Command,w
                BTFSS   STATUS,C
                GOTO    SendCmdToDS1820_1b
                BSF     DSPORT1_TRIS,DSPORT1_BIT
SendCmdToDS1820_1b:
; Delay 60us min (111 cmd @ 7.3728MHz)
                CALL    Delay60us
; set data HIGH-Z anyway
                BSF     DSPORT1_TRIS,DSPORT1_BIT
; wait between bits
            CALL    Delay1000us
; check if all bits processed
                DECF    DS1820_BitCounter,f
                MOVF    DS1820_BitCounter,w
                BTFSS   STATUS,Z
                GOTO    SendCmdToDS1820_1a
;
            RETURN

;--------------------------------------------------------------------
DelayN16:
                BRA $+_NEXT_CMD_REL
                NOP
;--------------------------------------------------------------------
; 13x cmd
DelayN13:
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
            NOP
            RETURN
;--------------------------------------------------------------------
Delay60us:
#if CLOCK==D'7372800'
; 111cmd
            MOVLW   D'10'
            MOVWF   DelayValueL
Delay60us01:
            CLRWDT
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
            DECFSZ  DelayValueL,f
            GOTO    Delay60us01 ; *10
            NOP

                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
            NOP
#else
    Error "Unsupported CLOCK Value"
#endif
            RETURN

;--------------------------------------------------------------------
Delay720us:
#if CLOCK==D'7372800'
; about 1327 cmd
            MOVLW   D'2'
            MOVWF   DelayValueH
Delay720us01:
            MOVLW   D'65'
            MOVWF   DelayValueL
Delay720us02:
            CLRWDT
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
            DECFSZ  DelayValueL,f
            GOTO    Delay720us02    ; *10
            NOP

            DECFSZ  DelayValueH,f
            GOTO    Delay720us01    ; *10
            NOP
; 11x cmd
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
            NOP
#else
    Error "Unsupported CLOCK Value"
#endif
            RETURN

;--------------------------------------------------------------------
Delay1000us:
#if CLOCK==D'7372800'
; about 1843 cmd
            MOVLW   D'2'
            MOVWF   DelayValueH
Delay1000us01:
            MOVLW   D'91'
            MOVWF   DelayValueL
Delay1000us02:
            CLRWDT
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
            DECFSZ  DelayValueL,f
            GOTO    Delay1000us02   ; *10
            NOP
            DECFSZ  DelayValueH,f
            GOTO    Delay1000us01   ; *10
            NOP
; 7x cmd
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
            NOP
#else
    Error "Unsupported CLOCK Value"
#endif
            RETURN
;--------------------------------------------------------------------
Delay1000ms:
#if CLOCK==D'7372800'
; about 1843200 cmd
            MOVLW   D'245'
            MOVWF   DelayValueH
Delay1000ms01:
            MOVLW   D'245'
            MOVWF   DelayValueL
Delay1000ms02:
            CLRWDT
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
                BRA $+_NEXT_CMD_REL
            DECFSZ  DelayValueL,f
            GOTO    Delay1000ms02   ; *10
            NOP
            DECFSZ  DelayValueH,f
            GOTO    Delay1000ms01   ; *10
; $$$ 41219 cmd here to do
#else
    Error "Unsupported CLOCK Value"
#endif
            RETURN

;--------------------------------------------------------------------
; displays massage on the terminal
; in: [FSR1] - zero-terminated message
T_DisplayMessageFSR1:

T_DisplayMessageFSR1_01:
                MOVF    INDF1,w
                BTFSC   STATUS,Z
                GOTO    T_DisplayMessageFSR1_Ret
                CALL    T_SendChar
                MOVF    POSTINC1,w      ; dummy read
                GOTO    T_DisplayMessageFSR1_01
T_DisplayMessageFSR1_Ret:
                RETURN

;--------------------------------------------------------------------
; also adds result text to display on terminal (if needed)
; in: DSSIGN, DSMAG
; in: FSR1-string address
; out: [FSR1] - zero-terminated string
;  or "ERR" if error
ConvertTemperatureToText:
; keep FSR1
            MOVFF   FSR1H,EnvKeepFSR1H
            MOVFF   FSR1L,EnvKeepFSR1L
; verify tempareture data range
            MOVLW   0xFF
            SUBWF   DSSIGN,w
            BNZ ConvertTemperatureToTextVP
; '-' sign
; verify [0x92..0xFF]
            MOVLW   0x92
            SUBWF   DSMAG,w
            BNC ConvertTemperatureToTextError
; valid '-' range
            MOVLW   '-'
            MOVWF   POSTINC1
; get result from table
            MOVLW   HIGH    DS1820_TableMinus
            MOVWF   TBLPTRH
            MOVLW   LOW     DS1820_TableMinus
            MOVWF   TBLPTRL
            BRA ConvertTemperatureNxt
ConvertTemperatureToTextVP:
; verify valid '+' range [0x00..0xFA]
            MOVLW   0xFA+1
            SUBWF   DSMAG,w
            BC  ConvertTemperatureToTextError
; valid '+' range
            MOVLW   '+'
            MOVWF   POSTINC1
; get result from table
            MOVLW   HIGH    DS1820_TablePlus
            MOVWF   TBLPTRH
            MOVLW   LOW     DS1820_TablePlus
            MOVWF   TBLPTRL
ConvertTemperatureNxt:
; *2 (element size)
            MOVF    DSMAG,w
            ADDWF   TBLPTRL,f
            MOVLW   0x00
            ADDWFC  TBLPTRH,f

            MOVF    DSMAG,w
            ADDWF   TBLPTRL,f
            MOVLW   0x00
            ADDWFC  TBLPTRH,f

; test - get table data
            TBLRD   *+      ; get low byte of address from program memory
            MOVF    TABLAT,w
            MOVFF   WREG,EnvTemperatureD

            TBLRD   *+      ; get low byte of address from program memory
            MOVF    TABLAT,w
            MOVFF   WREG,EnvTemperatureI
; we have valid result

; show temperature (exclude leading zeroes)
        BCF Flag,_Success
            MOVFF   EnvTemperatureI,WREG
            SWAPF   WREG,w
            ANDLW   0x0F
        BTFSS   STATUS,Z
        BSF Flag,_Success
            BTFSS   Flag,_Success
            BRA ConvertTemperatureToTextVP1 ;"0"
            CALL    ConvertHexToChar
            MOVWF   POSTINC1
ConvertTemperatureToTextVP1:
            MOVFF   EnvTemperatureI,WREG
            ANDLW   0x0F
        BTFSS   STATUS,Z
        BRA ConvertTemperatureToTextVP1a
; "00"
        BTFSS   Flag,_Success
            GOTO    ConvertTemperatureToTextVP2
ConvertTemperatureToTextVP1a:
            CALL    ConvertHexToChar
            MOVWF   POSTINC1
ConvertTemperatureToTextVP2:
            MOVFF   EnvTemperatureD,WREG
            SWAPF   WREG,w
            ANDLW   0x0F
            CALL    ConvertHexToChar
            MOVWF   POSTINC1
            MOVLW   '.'
            MOVWF   POSTINC1
            MOVFF   EnvTemperatureD,WREG
            ANDLW   0x0F
            CALL    ConvertHexToChar
            MOVWF   POSTINC1
            BRA ConvertTemperatureToTextTZ
ConvertTemperatureToTextError:
            MOVLW   'E'
            MOVWF   POSTINC1
            MOVLW   'R'
            MOVWF   POSTINC1
            MOVLW   'R'
            MOVWF   POSTINC1
ConvertTemperatureToTextTZ:
            MOVLW   0x00
            MOVWF   POSTINC1
            BRA ConvertTemperatureToTextRet
ConvertTemperatureToTextRet:
; restore FSR1
;            MOVFF   EnvKeepFSR1L,FSR1L
;            MOVFF   EnvKeepFSR1H,FSR1H
;        BTFSS   TraceToTerminalFlag,_TraceDebugMessagesFlag
        BRA ConvertTemperatureToTextSk
;        CALL    QT_DisplayMessage
;        CALL    QT_DisplayCRLF
ConvertTemperatureToTextSk:
; restore FSR1 again
            MOVFF   EnvKeepFSR1L,FSR1L
            MOVFF   EnvKeepFSR1H,FSR1H
            RETURN


;--------------------------------------------------------------------
; in: w=0x00..0x0F (valid range)
; out:  w='0'..'9','A'..'F'
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertHexToChar:
            MOVWF   temp
            SUBLW   0x0F
            BNC ConvertHexToCharErr

            MOVF    temp,w
            SUBLW   0x09
            BNC ConvertHexToChar1
            MOVLW   '0'
ConvertHexToChar0:
            ADDWF   temp,w
ConvertHexToCharRet:
            BCF STATUS,Z
            RETURN
ConvertHexToChar1:
            MOVLW   'A'-0x0A
            BRA ConvertHexToChar0           
ConvertHexToCharErr:
            MOVF    temp,w
            BSF STATUS,Z
            RETURN

;--------------------------------------------------------------------
DisableInterrupts:
            BCF     INTCON,GIE
            BTFSC   INTCON,GIE
            BRA     DisableInterrupts
            RETURN

;--------------------------------------------------------------------
T_SendChar:
                CALL    PutByteToTX_Queue
; $$$ check result
                RETURN
;--------------------------------------------------------------------
T_DisplayCRLF:
                MOVLW   CR
                CALL    PutByteToTX_Queue
                MOVLW   LF
                GOTO    PutByteToTX_Queue

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
T_DisplayHexValue:
                        MOVWF   HexValue
                        SWAPF   HexValue,w
; process higher 4 bits
                        RCALL   DisplayHex01T
; Process lower 4 Bits
                        MOVF    HexValue,w
                        RCALL   DisplayHex01T
                        MOVF    HexValue,w
                        RETURN

;--------------------------------------------------------------------
DisplayHex01T:
                        ANDLW   0Fh
                        SUBLW   .10-1
                        BTFSC   STATUS,C
                        BRA     NumberLT
; Letter (A..F)
                        XORLW   0FFh
                        ADDLW   'A'
                        BRA     NumberL1T
NumberLT:
                        ADDLW   0F6h    ; =-10
                        XORLW   0FFh
                        ADDLW   '0'
NumberL1T:
                        GOTO    T_SendChar

