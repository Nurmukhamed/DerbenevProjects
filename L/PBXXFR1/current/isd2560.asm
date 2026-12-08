; Voice chip ISD2560 routines

;--------------------------------------------------------------------
InitISD2560:
; A0..A9 set to OUT
                CLRF    LATD
                BCF     LATC,_A8
                BCF     LATC,_A9

                CLRF    TRISD      ; A0..A7
                BCF     TRISC,_A8
                BCF     TRISC,_A9

; CHIP_ENABLE set to OUT
                BSF     LATE,_NOT_CHIP_ENABLE
                BCF     TRISE,_NOT_CHIP_ENABLE
; POWER_DOWN set to OUT
                BCF     LATE,_POWER_DOWN        ; enable device
                BCF     TRISE,_POWER_DOWN
; EOM to IN
                BCF     LATA,_EOM
                BSF     TRISA,_EOM
; PLAY_REC to OUT
                BSF     LATE,_PLAY_REC
                BCF     TRISE,_EOM
; 
                CALL    SetModeM6
                RETURN

;--------------------------------------------------------------------
SetModeM6:
                MOVLW   (1<<0x6)
                MOVWF   PORTD
                BSF     LATC,_A8
                BSF     LATC,_A9
                RETURN

;--------------------------------------------------------------------
PlayRecHigh:
                BSF     LATE,_PLAY_REC  ; Play
                RETURN
;--------------------------------------------------------------------
PlayRecLow:
                BCF     LATE,_PLAY_REC  ; Record
                RETURN
;--------------------------------------------------------------------
PowerDownHigh:
                BSF     LATE,_POWER_DOWN  ; Power-down
                RETURN
;--------------------------------------------------------------------
PowerDownLow:
                BCF     LATE,_POWER_DOWN  ; Power-down
                RETURN
;--------------------------------------------------------------------
;EnableChip:
;                BCF     LATE,_NOT_CHIP_ENABLE
;                RETURN
;--------------------------------------------------------------------
;DisableChip:
;                BSF     LATE,_NOT_CHIP_ENABLE
;                RETURN

;--------------------------------------------------------------------
DeselectISD2560:
                BSF     LATE,_NOT_CHIP_ENABLE
                RETURN
;--------------------------------------------------------------------
SelectISD2560:
                BCF     LATE,_NOT_CHIP_ENABLE
                RETURN

;--------------------------------------------------------------------
; out: zero flag is set if EOM active (LOW)
CheckEOM:
                BCF     STATUS,Z
                BTFSS   PORTA,_EOM
                BSF     STATUS,Z
                RETURN

;--------------------------------------------------------------------
StartRecord:
                CALL    PlayRecLow
StartRecord1:
                CALL    PowerDownLow
                CALL    ISD_PowerupDelay
                CALL    SelectISD2560
                CALL    Delay10ms
                CALL    DeselectISD2560
                RETURN
;--------------------------------------------------------------------
StopRecord:
                CALL    PowerDownHigh
                CALL    DeselectISD2560
                CALL    PlayRecHigh
                RETURN
;--------------------------------------------------------------------
StartPlay:
                CALL    PlayRecHigh
                BRA     StartRecord1
;--------------------------------------------------------------------
StopPlay:
                GOTO    StopRecord
;                CALL    DeselectISD2560
;                RETURN

;--------------------------------------------------------------------
ISD_PowerupDelay:
                CALL    Delay10ms
                CALL    Delay10ms
                CALL    Delay10ms
                CALL    Delay10ms
                GOTO    Delay10ms
