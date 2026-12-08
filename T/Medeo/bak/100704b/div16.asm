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

  clrf   Quotient + 1



  movlw  1                      ;  Initialize Count

  movwf  Count

  clrf   Count + 1



StartLoop                       ;  Find How Large "Divisor" can 

                                ;   be

  btfsc  Divisor + 1, 7         ;  If at the "top", then do 

   goto  Loop                   ;   the Division



  bcf    STATUS, C              ;  Shift Count and Divisor Up

  rlcf    Count

  rlcf    Count + 1

  

  rlcf    Divisor

  rlcf    Divisor + 1



  goto   StartLoop



Loop                            ;  Now, Take Away "Divisor" 

                                ;   from "Dividend"

  movf   Divisor + 1, w         ;  If Divisor < Dividend then

  subwf  Dividend + 1, w        ;   Don't Take Away

  movwf  Temp

  movf   Divisor, w

  subwf  Dividend, w

  btfss  STATUS, C

   decf  Temp

  btfsc  Temp, 7                ;  If "Temp" Negative then

   goto  Skip                   ;   Divisor < Dividend



  movwf  Dividend               ;  Save the New Dividend

  movf   Temp, w

  movwf  Dividend + 1



  movf   Count + 1, w           ;  Add Count to the Quotient

  addwf  Quotient + 1

  movf   Count, w

  addwf  Quotient               ;  No Opportunity for Carry



Skip                            ;  Shift Divisor/Count Down



  bcf    STATUS, C

  rrcf    Divisor + 1

  rrcf    Divisor



  rrcf    Count + 1              ;  If Carry Set after Count

  rrcf    Count                  ;   Shift, Finished



  btfss  STATUS, C              ;  If Carry NOT Set, then 

   goto  Loop                   ;   Process next Bit

   RETURN
