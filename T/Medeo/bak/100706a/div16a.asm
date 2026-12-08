;--------------------------------------------------------------------
; in: (from LOW to HIGH) TempArg1+0, TempArg1+1, TempArg0+0, TempArg0+1
; in: (from LOW to HIGH) TempResult0+0, TempResult0+1, TempResult1+0, TempResult1+1
; out: (from LOW to HIGH) TempArg1+0, TempArg1+1, TempArg0+0, TempArg0+1
Divide:
L0x034E:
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
                BRA     L0x0363
L0x035D:
                bcf    STATUS,C
                rlcf    TempResult0+0,f
                rlcf    TempResult0+1,f
                rlcf    TempResult1+0,f
                rlcf    TempResult1+1,f
                incf   TempByte4,f
L0x0363:
                btfss  TempResult1+1,0x7
                BRA     L0x035D
                incf   TempByte4,f
L0x0366:
                bcf    STATUS,C
                rlcf    TempByte0,f
                rlcf    TempByte1,f
                rlcf    TempByte2,f
                rlcf    TempByte3,f
                movf   TempResult1+1,W
                subwf  TempArg0+1,W
                btfss  STATUS,Z
                BRA     L0x0379
                movf   TempResult1+0,W
                subwf  TempArg0+0,W
                btfss  STATUS,Z
                BRA     L0x0379
                movf   TempResult0+1,W
                subwf  TempArg1+1,W
                btfss  STATUS,Z
                BRA     L0x0379
                movf   TempResult0+0,W
                subwf  TempArg1+0,W
L0x0379:
                btfss  STATUS,C
                BRA    L0x038A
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
                rrcf    TempResult1+1,f
                rrcf    TempResult1+0,f
                rrcf    TempResult0+1,f
                rrcf    TempResult0+0,f
                decf   TempByte4,f
                movf   TempByte4,W
                andlw  0x3F
                btfss  STATUS,Z
                BRA     L0x0366
                btfss  TempByte4,0x6
                BRA     L0x03A3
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
                BRA     L0x03F1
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
                BRA     L0x03F1
L0x03F1:
                retlw  0x00

;--------------------------------------------------------------------
; 16 Bit Division

; The division routine provided here first finds how far the divisor can be shifted up before comparing to the quotient. 
;The "Count" variable in this routine is a 16 Bit variable that is used to both count the bits as well as add to the quotient. 
;"Temp" is an 8 Bit temporary Storage Variable. At the end of the division routine, 
;"Dividend" will contain the remainder of the operation.
; by Myke Predko
;--------------------------------------------------------------------
; memory used:
; Dividend+0 - low byte
; Dividend+1 - high byte
; Divisor+0  - low byte
; Divisor+1  - high byte
; Quotient+0 - low byte (result)
; Quotient+1 - high byte (result)

Div16:
  clrf   Quotient
  clrf   Quotient+1
  movlw  1                      ;  Initialize Count
  movwf  Count
  clrf   Count+1
StartLoop:                       ;  Find How Large "Divisor" can be
  btfsc  Divisor+1,7         ;  If at the "top", then do 
   goto  Loop                   ;   the Division
  bcf    STATUS,C              ;  Shift Count and Divisor Up
  rlcf    Count,f
  rlcf    Count+1,f
  rlcf    Divisor,f
  rlcf    Divisor+1,f
  goto   StartLoop

Loop:                            ;  Now, Take Away "Divisor" from "Dividend"
  movf   Divisor+1,w         ;  If Divisor < Dividend then
  subwf  Dividend+1,w        ;   Don't Take Away
  movwf  Temp
  movf   Divisor,w
  subwf  Dividend,w
  btfss  STATUS,C
   decf  Temp,f
  btfsc  Temp,7                ;  If "Temp" Negative then
   goto  Skip                   ;   Divisor < Dividend
  movwf  Dividend               ;  Save the New Dividend

  movf   Temp,w
  movwf  Dividend+1
  movf   Count+1,w           ;  Add Count to the Quotient
  addwf  Quotient+1,f
  movf   Count,w
  addwf  Quotient,f               ;  No Opportunity for Carry
Skip:                            ;  Shift Divisor/Count Down
  bcf    STATUS,C
  rrcf    Divisor+1,f
  rrcf    Divisor,f
  rrcf    Count+1,f              ;  If Carry Set after Count
  rrcf    Count,f                  ;   Shift, Finished
  btfss  STATUS,C              ;  If Carry NOT Set, then 
   goto  Loop                   ;   Process next Bit

   RETURN
