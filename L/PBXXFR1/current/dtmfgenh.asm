;--------------------------------------------------------------------
; in: W=digit code (0x1..0xA)
TestDTMF_Gen:
                BCF     INTCON,GIE
                        MOVWF   DTMF_Code
                        CALL    GetDTMF_Mask
                        MOVWF   BitMask         ; row - act LOW
                        MOVF    DTMF_Code,w
                        CALL    GetScanMask
                        MOVWF   ScanMask        ; col - act HIGH
; reprogram PORTC to out according to the mask
; reset column bit
                         MOVLW   0xFF
                         XORWF   ScanMask,w
; now bit ACT LOW
                         MOVWF   temp
; rows

; set both ports to OUTPUT
                        MOVLW   ((1<<_R1)|(1<<_R2)|(1<<_R3)|(1<<_R4))^0xFF
                        ANDWF   TRISB,f ;         ; Set data direction for PORTB

                MOVLW   ((1<<_C1)|(1<<_C2)|(1<<_C3))^0xFF
                ANDWF   TRISC,f ;        ; Set data direction for PORTC

; update ports
                        MOVF    BitMask,W
                        ANDWF   LATB,f
                        MOVF    temp,w
                        ANDWF   LATC,f
; now DTMF tone should be produced by hardware
        call    ActLED_On
                CALL    Delay50ms
        call    ActLED_Off
                        MOVF    DTMF_Code,w
                        CALL    TestDTMF_GenInit
                BSF     INTCON,GIE
                RETURN
;--------------------------------------------------------------------
; Set DTMF Keyboard emulation port bits to HIGH-Z
TestDTMF_GenInit:
; keep W
                        MOVWF   DTMF_Code
; restore port states (HIGH level)
                        MOVLW   (1<<_R1)|(1<<_R2)|(1<<_R3)|(1<<_R4)
                        IORWF   LATB,f
                        MOVLW   (1<<_C1)|(1<<_C2)|(1<<_C3)
                        IORWF   LATC,f
;                        CALL    UpdatePortB
;                        CALL    UpdatePortC
; set HIGH-Z
                        MOVLW   (1<<_R1)|(1<<_R2)|(1<<_R3)|(1<<_R4)
                        IORWF   TRISB,f
                        MOVLW   (1<<_C1)|(1<<_C2)|(1<<_C3)
                        IORWF   TRISC,f

; restore W
                        MOVF    DTMF_Code,w
                        RETURN

;--------------------------------------------------------------------
; in: W: DTMF digit code 0x01..0x0B ?
; out: W: Row Mask (corresponding row bit=1)
GetDTMF_Mask:
                        MOVWF   temp
                        MOVF    temp,f
                        BTFSC   STATUS,Z
                        GOTO    BranchErrorMsk
                        MOVLW   D'12'+1 ;number of digits in DTMF
                        SUBWF   temp,w                  ;W:=temp-nn
                        BTFSC   STATUS,C
                        GOTO    BranchErrorMsk          ;C=0 if (-)
                        MOVF    temp,w
                        MOVWF   OffsetL
                        CLRF    OffsetH
; *2
                                BCF     STATUS,C
                                RLCF    OffsetL,f
                                RLCF    OffsetH,f

                        MOVLW   LOW DTMF_MaskTable1     ;
                        ADDWF   OffsetL,f               ; Offset is [00..10h]
                        MOVLW   HIGH DTMF_MaskTable1
                        ADDWFC  OffsetH,w
                        MOVWF   PCLATH
                        MOVF    OffsetL,w               
                        MOVWF   PCL                     ; load computed offset in PCL
DTMF_MaskTable1:
                        RETLW   0x00            ; not used
                        RETLW   (1<<_R1)^0xFF
                        RETLW   (1<<_R1)^0xFF
                        RETLW   (1<<_R1)^0xFF
                        RETLW   (1<<_R2)^0xFF
                        RETLW   (1<<_R2)^0xFF
                        RETLW   (1<<_R2)^0xFF
                        RETLW   (1<<_R3)^0xFF
                        RETLW   (1<<_R3)^0xFF
                        RETLW   (1<<_R3)^0xFF
                        RETLW   (1<<_R4)^0xFF
                        RETLW   (1<<_R4)^0xFF
                        RETLW   (1<<_R4)^0xFF
BranchErrorMsk:
; System error
                        MOVLW   _BranchErrorMsk ; error code
                        GOTO    CriticalError

;--------------------------------------------------------------------
; in: W: DTMF digit code 0x01..0x0B ?
; out: W: Column Mask (corresponding column bit=1)
GetScanMask:
                        MOVWF   temp
                        MOVF    temp,f
                        BTFSC   STATUS,Z
                        GOTO    BranchErrorMsk1
                        MOVLW   D'12'+1 ;number of digits in DTMF
                        SUBWF   temp,w                  ;W:=temp-nn
                        BTFSC   STATUS,C
                        GOTO    BranchErrorMsk1         ;C=0 if (-)
                        MOVF    temp,w
                        MOVWF   OffsetL
                        CLRF    OffsetH

; *2
                                BCF     STATUS,C
                                RLCF    OffsetL,f
                                RLCF    OffsetH,f

                        MOVLW   LOW DTMF_ScanTable1     ;
                        ADDWF   OffsetL,f               ; Offset is [00..10h]
                        MOVLW   HIGH DTMF_ScanTable1
                        ADDWFC  OffsetH,w
                        MOVWF   PCLATH
                        MOVF    OffsetL,w               
                        MOVWF   PCL                     ; load computed offset in PCL
DTMF_ScanTable1:
                        RETLW   0x00            ; not used
                        RETLW   (1<<_C1)
                        RETLW   (1<<_C2)
                        RETLW   (1<<_C3)
                        RETLW   (1<<_C1)
                        RETLW   (1<<_C2)
                        RETLW   (1<<_C3)
                        RETLW   (1<<_C1)
                        RETLW   (1<<_C2)
                        RETLW   (1<<_C3)
                        RETLW   (1<<_C2)
                        RETLW   (1<<_C1)
                        RETLW   (1<<_C3)
BranchErrorMsk1:
; System error
                        MOVLW   _BranchErrorMsk1        ; error code
                        GOTO    CriticalError

;--------------------------------------------------------------------
; in:   W=0x01..0x09, 0x0A (for'0'), 0x0B (for '*'), 0x0C (for ('#')
; out:  w='1'..'9','0'
;       w=0x00 (zero flag is set if out of range error)
; used RAM: temp
; Status: OK
ConvertDialDigitToChar:
                        MOVWF   temp
; check for * and #
                        MOVLW   0x0B
                        SUBWF   temp,w
                        BTFSC   STATUS,Z
                        BRA     ConvertDialDigitToCharOkB
                        MOVLW   0x0C
                        SUBWF   temp,w
                        BTFSC   STATUS,Z
                        BRA     ConvertDialDigitToCharOkC
; range check
                        SUBLW   0x01-1
                        BTFSC   STATUS,C
                        BRA     ConvertDialDigitToCharErr

                        MOVF    temp,w
                        SUBLW   0x0A
                        BTFSS   STATUS,C
                        BRA     ConvertDialDigitToCharErr
; range check completed OK
                        MOVLW   0x0A            ; replace zero (0xA) with 0x0
                        SUBWF   temp,w
                        BTFSC   STATUS,Z
                        CLRF    temp            ;
; convert digits of the number to chars
                        MOVLW   '0'
                        ADDWF   temp,w
                        BRA     ConvertDialDigitToCharRet
ConvertDialDigitToCharOkB:
                        MOVLW   '*'
                        BRA     ConvertDialDigitToCharRet
ConvertDialDigitToCharOkC:
                        MOVLW   '#'
                        BRA     ConvertDialDigitToCharRet
ConvertDialDigitToCharErr:
                        BSF     STATUS,Z
                        RETLW   0x00            ; return 0x00
ConvertDialDigitToCharRet:
                        BCF     STATUS,Z
                        RETURN

