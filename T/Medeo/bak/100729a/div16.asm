; 16-Bit Divide.  Written by Andy Warren.
;
; Copyright (C) 1996 Fast Forward Engineering.  All rights reserved.
; Permission is hereby granted for any non-commercial use,
; so long as this copyright notice remains intact.
;
; Enter with Dividend in DIVIDENDHI:DIVIDENDLO, divisor in
; DIVISORHI:DIVISORLO.
;
; Exits with quotient in QUOTIENTHI:QUOTIENTLO, remainder in
; REMAINDERHI:REMAINDERLO.

REMAINDERHI	EQU	Remainder+1
REMAINDERLO	EQU	Remainder+0
DIVIDENDHI	EQU	Dividend+1
DIVIDENDLO	EQU	Dividend+0
DIVISORHI	EQU	Divisor+1
DIVISORLO	EQU	Divisor+0
QUOTIENTHI	EQU	Quotient+1
QUOTIENTLO	EQU	Quotient+0

DIVIDE16:
            CLRF    REMAINDERHI     ;CLEAR THE REMAINDER.
            CLRF    REMAINDERLO     ;
            MOVLW   D'16'              ;WE'RE DIVIDING BY A 16-BIT DIVISOR.
            MOVWF   LOOPCOUNT           ;
		bcf	STATUS,C	
DIVLOOP:
            RLCF     DIVIDENDLO      ;SHIFT DIVIDEND LEFT 1 BIT INTO
            RLCF     DIVIDENDHI      ;REMAINDERHI:REMAINDERLO.
            RLCF     REMAINDERLO     ;
            RLCF     REMAINDERHI     ;
            MOVF    DIVISORHI,W     ;COMPARE THE DIVISOR TO THE PORTION OF THE
            SUBWF   REMAINDERHI,W   ;DIVIDEND THAT'S BEEN SHIFTED INTO REMHI.
            BNZ     CHECKLESS       ;IF THE TWO HI-BYTES AREN'T THE SAME, JUMP
                                    ;AHEAD.
            MOVF    DIVISORLO,W     ;OTHERWISE, WE HAVE TO COMPARE THE
            SUBWF   REMAINDERLO,W   ;LO-BYTES.
CHECKLESS:
            BNC     NOSUB           ;IF THE SHIFTED PORTION OF THE DIVIDEND WAS
                                    ;LESS THAN THE DIVISOR, JUMP AHEAD.
            MOVF    DIVISORLO,W     ;OTHERWISE, REMAINDER = REMAINDER - DIVISOR.
            SUBWF   REMAINDERLO     ;
            MOVF    DIVISORHI,W     ;
            BTFSS	STATUS,C	;SKPC                    ;
            INCFSZ  DIVISORHI       ;
            SUBWF   REMAINDERHI     ; (CARRY'S ALWAYS SET AT THIS POINT.)
NOSUB:
            RLCF     QUOTIENTLO      ;IF WE JUST SUBTRACTED, SHIFT A "1" INTO
            RLCF     QUOTIENTHI      ;THE QUOTIENT.  OTHERWISE, SHIFT A "0".
            DECFSZ  LOOPCOUNT           ;HAVE WE SHIFTED ENOUGH BITS?
            GOTO    DIVLOOP         ;IF NOT, LOOP BACK.
; AT THIS POINT, THE QUOTIENT IS IN QUOTIENTHI:LO AND THE REMAINDER IS
; IN REMAINDERHI:LO.
		RETURN
