; For PIC18 family

;--------------------------------------------------------------------
; Used RAM here:

#if 0
ADC_DataS               EQU     BASERAM+0x00    ; word (2 bytes)
ResultS                 EQU     BASERAM+0x02    ; word (2 bytes)
ADC_DataL               EQU     BASERAM+0x04    ; long (4 bytes)
TempArg0                EQU     BASERAM+0x06    ; word (2 bytes)
TempArg1                EQU     BASERAM+0x08    ; word (2 bytes)
TempResult0             EQU     BASERAM+0x0C    ; word (2 bytes)
TempByte0               EQU     BASERAM+0x10    ;
TempByte1               EQU     BASERAM+0x11    ;
TempByte2               EQU     BASERAM+0x12    ;
TempByte3               EQU     BASERAM+0x13    ;
TempByte4               EQU     BASERAM+0x14    ;
ResultL                 EQU     BASERAM+0x15    ; long (4 bytes)
TempResult1             EQU     BASERAM+0x19    ; word
ResultD                 EQU     BASERAM+0x1D    ; word
#endif

;--------------------------------------------------------------------
; in: ADC_DataS+0(LSB), ADC_DataS+1(MSB)
; out: ResultS.ResultD - nn.dd (decimal)
; out: ResultS+0(LSB),ResultS+1(MSB) - voltage (integer)
; out: ResultD+0(LSB), ResultD+1(MSB) - voltage (below dot)
; mod: FSR1
CalculateVoltage:
_MaxVal         EQU     _MaxVoltage             ; word
L0x02A1:
; 522 = 0x020A
;               movlw  0x0A
;               movwf  ADC_DataS+0
;               movlw  0x02
;               movwf  ADC_DataS+1
                movlw  LOW      _MaxVal         ; D'25'
                movwf  TempArg0+0
                movlw  HIGH     _MaxVal         ; 0x00
                movwf  TempArg0+1
                movf   ADC_DataS+1,W
                movwf  TempArg1+1
                movf   ADC_DataS+0,W
                movwf  TempArg1+0
                call   L0x028C          ; multiply by _MaxVal
                movf   TempResult0+0,W
                movwf  TempArg1+0
                movf   TempResult0+1,W
                movwf  TempArg1+1
                movlw  0xFF             ; 0x03FF=1023 - for 10-bit ADC
                movwf  TempArg0+0
                movlw  0x03             ; 
                movwf  TempArg0+1
                call   L0x0317          ; divide by 1023
                movf   TempResult0+0,W
                movwf  ResultS+0
                movf   TempResult0+1,W
                movwf  ResultS+1
; got integer result

; ADC_DataL(longint)=ADC_DataS(int)
                movf    ADC_DataS+0,w
                movwf  ADC_DataL+0
                movf    ADC_DataS+1,w
                movwf  ADC_DataL+1
                movlw  0x00
                movwf  ADC_DataL+2
                movlw  0x00
                movwf  ADC_DataL+3
#if 0
; ADC_DataL=522 (0x020A)
                movlw  0x0A
                movwf  ADC_DataL+0
                movlw  0x02
                movwf  ADC_DataL+1
                movlw  0x00
                movwf  ADC_DataL+2
                movlw  0x00
                movwf  ADC_DataL+3
; ResultL=0x12345678
                movlw  0x78
                movwf  ResultL+0
                movlw  0x56
                movwf  ResultL+1
                movlw  0x34
                movwf  ResultL+2
                movlw  0x12
                movwf  ResultL+3
#endif
; _MaxVal*100=2500 = 0x09C4
                movlw  LOW  (_MaxVal*D'100')
                movwf  TempResult0+0
                movlw  HIGH  (_MaxVal*D'100')
                movwf  TempResult0+1
                movlw  0x00
                movwf  TempResult1+0
                movlw  0x00
                movwf  TempResult1+1

                movf   ADC_DataL+0,W
                movwf  TempArg1+0
                movf   ADC_DataL+1,W
                movwf  TempArg1+1
                movf   ADC_DataL+2,W
                movwf  TempArg0+0
                movf   ADC_DataL+3,W
                movwf  TempArg0+1
                call   L0x03C3          ; multiply (long) ?

; 1023=0x03FF
                movlw  0xFF
                movwf  TempResult0+0
                movlw  0x03
                movwf  TempResult0+1
                movlw  0x00
                movwf  TempResult1+0
                movlw  0x00
                movwf  TempResult1+1
                call   L0x034E          ; divide ?

                movf   TempArg1+0,W
                movwf  ResultL+0
                movf   TempArg1+1,W
                movwf  ResultL+1
                movf   TempArg0+0,W
                movwf  ResultL+2
                movf   TempArg0+1,W
                movwf  ResultL+3

                movlw  0x64             ; D'100'
                movwf  TempArg0+0
                movlw  0x00
                movwf  TempArg0+1
                movf   ResultS+1,W
                movwf  TempArg1+1
                movf   ResultS+0,W
                movwf  TempArg1+0
                call   L0x028C          ; multiply

; subtract
                movf   ResultL+1,W
                movwf  TempArg1+1
                movf   ResultL+0,W
                movwf  TempArg1+0
                movf   TempResult0+0,W
                subwf  TempArg1+0,f
                btfss  STATUS,C
                decf   TempArg1+1,f
                movf   TempResult0+1,W
                subwf  TempArg1+1,f
                movf   TempArg1+0,W
                movwf  ResultD+0
                movf   TempArg1+1,W
                movwf  ResultD+1
; got ResultD
                goto   L0x0315
;--------------------------------------------------------------------
L0x0305:
; got results here
#if 0
                movf   ResultL+0,W
                movwf  ResultL+0
                movf   ResultL+1,W
                movwf  ResultL+1
                movf   ResultL+2,W
                movwf  ResultL+2
                movf   ResultL+3,W
                movwf  ResultL+3
                movf   ResultS+0,W
                movwf  ResultS+0
                movf   ResultS+1,W
                movwf  ResultS+1
                movf   ResultD+0,W
                movwf  ResultD+0
                movf   ResultD+1,W
                movwf  ResultD+1
#endif
        RETURN
L0x0315:
; finished here
                goto   L0x0305
;--------------------------------------------------------------------
L0x028C:
                clrf   TempResult0+0
                clrf   TempResult0+1
L0x028E:
                bcf    STATUS,C
                rrcf   TempArg0+1,f
                rrcf   TempArg0+0,f
                btfss  STATUS,C
                goto   L0x0299
                movf   TempArg1+0,W
                addwf  TempResult0+0,f
                movf   TempArg1+1,W
                btfsc  STATUS,C
                incf   TempArg1+1,W
                addwf  TempResult0+1,f
L0x0299:
                bcf    STATUS,C
                rlcf   TempArg1+0,f
                rlcf   TempArg1+1,f
                movf   TempArg0+0,W
                iorwf  TempArg0+1,W
                btfss  STATUS,Z
                goto   L0x028E
                retlw  0x00
;--------------------------------------------------------------------
L0x0317:
                clrf   TempResult1+0
                clrf   TempResult0+0
                clrf   TempResult0+1
                movf   TempArg0+0,W
                iorwf  TempArg0+1,W
                btfsc  STATUS,Z
                retlw  0x00
                movlw  0x1F     ; D'31'
                iorwf  TempResult1+0,f
                bcf    STATUS,C
L0x0321:
                incf   TempResult1+0,f
                rlcf   TempArg0+0,f
                rlcf   TempArg0+1,f
                btfss  STATUS,C
                goto   L0x0321
L0x0326:
                rrcf   TempArg0+1,f
                rrcf   TempArg0+0,f
                movf   TempArg0+1,W
                subwf  TempArg1+1,W
                btfss  STATUS,Z
                goto   L0x032E
                movf   TempArg0+0,W
                subwf  TempArg1+0,W
L0x032E:
                btfss  STATUS,C
                goto   L0x0336
                movf   TempArg0+0,W
                subwf  TempArg1+0,f
                movf   TempArg0+1,W
                btfss  STATUS,C
                incf   TempArg0+1,W
                subwf  TempArg1+1,f
L0x0336:
                rlcf   TempResult0+0,f
                rlcf   TempResult0+1,f
                decfsz TempResult1+0,f
                btfsc  TempResult1+0,0x5
                goto   L0x0326
                btfss  TempResult1+0,0x7
                goto   L0x0342
                comf   TempResult0+0,f
                incf   TempResult0+0,f
                btfsc  STATUS,Z
                decf   TempResult0+1,f
                comf   TempResult0+1,f
L0x0342:
                movf   TempResult0+0,W
                movwf  TempArg0+0
                movf   TempResult0+1,W
                movwf  TempArg0+1
                btfss  TempResult1+0,0x6
                retlw  0x00
                comf   TempArg1+0,f
                incf   TempArg1+0,f
                btfsc  STATUS,Z
                decf   TempArg1+1,f
                comf   TempArg1+1,f
                retlw  0x00
L0x034E:
                clrf   FSR1
                clrf   TempByte4
                clrf   TempByte0
                clrf   TempByte1
                clrf   TempByte2
                clrf   TempByte3
                movf   TempResult0+0,W
                iorwf  TempResult0+1,W
                iorwf  TempResult1+0,W
                iorwf  TempResult1+1,W
                btfsc  STATUS,Z
                retlw  0x00
                movlw  0xC0
                andwf  TempByte4,f
                goto   L0x0363
L0x035D:
                bcf    STATUS,C
                rlcf   TempResult0+0,f
                rlcf   TempResult0+1,f
                rlcf   TempResult1+0,f
                rlcf   TempResult1+1,f
                incf   TempByte4,f
L0x0363:
                btfss  TempResult1+1,0x7
                goto   L0x035D
                incf   TempByte4,f
L0x0366:
                bcf    STATUS,C
                rlcf   TempByte0,f
                rlcf   TempByte1,f
                rlcf   TempByte2,f
                rlcf   TempByte3,f
                movf   TempResult1+1,W
                subwf  TempArg0+1,W
                btfss  STATUS,Z
                goto   L0x0379
                movf   TempResult1+0,W
                subwf  TempArg0+0,W
                btfss  STATUS,Z
                goto   L0x0379
                movf   TempResult0+1,W
                subwf  TempArg1+1,W
                btfss  STATUS,Z
                goto   L0x0379
                movf   TempResult0+0,W
                subwf  TempArg1+0,W
L0x0379:
                btfss  STATUS,C
                goto   L0x038A
                bsf    TempByte0,0x0
                movf   TempResult0+0,W
                subwf  TempArg1+0,f
                movf   TempResult0+1,W
                btfss  STATUS,C
                incfsz TempResult0+1,W
                subwf  TempArg1+1,f
                movf   TempResult1+0,W
                btfss  STATUS,C
                incfsz TempResult1+0,W
                subwf  TempArg0+0,f
                movf   TempResult1+1,W
                btfss  STATUS,C
                incfsz TempResult1+1,W
                subwf  TempArg0+1,f
L0x038A:
                bcf    STATUS,C
                rrcf   TempResult1+1,f
                rrcf   TempResult1+0,f
                rrcf   TempResult0+1,f
                rrcf   TempResult0+0,f
                decf   TempByte4,f
                movf   TempByte4,W
                andlw  0x3F
                btfss  STATUS,Z
                goto   L0x0366
                btfss  TempByte4,0x6
                goto   L0x03A3
                bcf    STATUS,C
                movlw  0xFF
                addwf  TempArg1+0,f
                comf   TempArg1+0,f
                btfss  STATUS,C
                addwf  TempArg1+1,f
                comf   TempArg1+1,f
                btfss  STATUS,C
                addwf  TempArg0+0,f
                comf   TempArg0+0,f
                btfss  STATUS,C
                addwf  TempArg0+1,f
                comf   TempArg0+1,f
L0x03A3:
                movf   TempArg1+0,W
                movwf  TempResult0+0
                movf   TempArg1+1,W
                movwf  TempResult0+1
                movf   TempArg0+0,W
                movwf  TempResult1+0
                movf   TempArg0+1,W
                movwf  TempResult1+1
                movf   TempByte0,W
                movwf  TempArg1+0
                movf   TempByte1,W
                movwf  TempArg1+1
                movf   TempByte2,W
                movwf  TempArg0+0
                movf   TempByte3,W
                movwf  TempArg0+1
                btfss  TempByte4,0x7
                goto   L0x03F1
                bcf    STATUS,C
                movlw  0xFF
                addwf  TempArg1+0,f
                comf   TempArg1+0,f
                btfss  STATUS,C
                addwf  TempArg1+1,f
                comf   TempArg1+1,f
                btfss  STATUS,C
                addwf  TempArg0+0,f
                comf   TempArg0+0,f
                btfss  STATUS,C
                addwf  TempArg0+1,f
                comf   TempArg0+1,f
                goto   L0x03F1
L0x03C3:
                clrf   FSR1
                movf   TempArg1+0,W
                movwf  TempByte0
                movf   TempArg1+1,W
                movwf  TempByte1
                movf   TempArg0+0,W
                movwf  TempByte2
                movf   TempArg0+1,W
                movwf  TempByte3
                clrf   TempArg0+0
                clrf   TempArg0+1
                clrf   TempArg1+0
                clrf   TempArg1+1
L0x03D0:
                bcf    STATUS,C
                rrcf   TempByte3,f
                rrcf   TempByte2,f
                rrcf   TempByte1,f
                rrcf   TempByte0,f
                btfss  STATUS,C
                goto   L0x03E5
                movf   TempResult0+0,W
                addwf  TempArg1+0,f
                movf   TempResult0+1,W
                btfsc  STATUS,C
                incfsz TempResult0+1,W
                addwf  TempArg1+1,f
                movf   TempResult1+0,W
                btfsc  STATUS,C
                incfsz TempResult1+0,W
                addwf  TempArg0+0,f
                movf   TempResult1+1,W
                btfsc  STATUS,C
                incfsz TempResult1+1,W
                addwf  TempArg0+1,f
L0x03E5:
                movf   TempByte0,W
                iorwf  TempByte1,W
                iorwf  TempByte2,W
                iorwf  TempByte3,W
                btfsc  STATUS,Z
                goto   L0x03F1
                bcf    STATUS,C
                rlcf   TempResult0+0,f
                rlcf   TempResult0+1,f
                rlcf   TempResult1+0,f
                rlcf   TempResult1+1,f
                goto   L0x03D0
L0x03F1:
                movf   FSR1,f
                btfsc  STATUS,Z
                retlw  0x00
                movf   TempArg0+1,W
                movwf  INDF1
                decf   FSR1,f
                movf   TempArg0+0,W
                movwf  INDF1
                decf   FSR1,f
                movf   TempArg1+1,W
                movwf  INDF1
                decf   FSR1,f
                movf   TempArg1+0,W
                movwf  INDF1
                retlw  0x00
;--------------------------------------------------------------------

