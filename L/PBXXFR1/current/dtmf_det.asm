;--------------------------------------------------------------------
; out: W=gigit ('1'=0x01,.. '9'=0x09,'0'=0x0A,'*'=0x0B, '#'=0x0C)
; wait until any key pressed
GetDTMF_w:
                        BTFSS   PORTA,_DTMF_Est
                        BRA     GetDTMF_w               ; nothing detected - wait
; current digit detected - remember it
; tone detected
                        BCF     LATC,_DTMF_ACK

                        MOVLW   0x04
                        MOVWF   TempCount       ; counter for 4 bits
                        CLRF    CurrentDigit
                        GOTO    GetDTMF_w00a
GetDTMF_w00:
                        BCF     STATUS,C
                        RRCF    CurrentDigit,f
GetDTMF_w00a:
                        BSF     LATC,_DTMF_ACK
                        BTFSC   PORTB,_DTMF_SD
                        BSF     CurrentDigit,7
                        BCF     LATC,_DTMF_ACK
                        DECFSZ  TempCount,f
                        GOTO    GetDTMF_w00
                        SWAPF   CurrentDigit,f
; now we've got DTMF digit in CurrentDigit

; wait till current digit finished
; Loss of _StD should not be less than 40ms for proper interdigits interval
_DTMF_DropoutTimeout    EQU     D'3636'*2
GetDTMF_w01a:
                        MOVLW   HIGH    _DTMF_DropoutTimeout
                        MOVWF   DropoutTimeH
                        MOVLW   LOW     _DTMF_DropoutTimeout
                        MOVWF   DropoutTimeL
GetDTMF_w01:
                        CLRWDT
                        BTFSC   PORTA,_DTMF_Est
                        GOTO    GetDTMF_w01a

                        DECF    DropoutTimeL,f
                        INCF    DropoutTimeL,w
                        BTFSC   STATUS,Z
                        DECF    DropoutTimeH,f
; check for 0xFFFF
                        INCF    DropoutTimeL,w
                        BTFSS   STATUS,Z
                        GOTO    GetDTMF_w01
                        INCF    DropoutTimeH,w
                        BTFSS   STATUS,Z
                        GOTO    GetDTMF_w01
; timeout
GetDTMF_w02:
; got required interval
                        MOVF    CurrentDigit,w
; prepare for the next digit
; return current
                        BCF     STATUS,Z
                        RETURN


