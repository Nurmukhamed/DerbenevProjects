;--------------------------------------------------------------------
; Delay Routines (PIC18 family)
; Rev: 2005-0820
; Supported CLOCK values are: 
; D'11059200', D'9216000', D'8000000', D'7372800', D'4000000'

; used memory:
#if 0
DelayVal01              EQU     BASERAM+0x00
DelayVal02              EQU     BASERAM+0x00
#endif

;--------------------------------------------------------------------
Delay1s:
                        RCALL   Delay100ms
                        RCALL   Delay100ms
                        RCALL   Delay100ms
                        RCALL   Delay100ms
                        RCALL   Delay100ms
Delay500ms:
                        RCALL   Delay100ms
                        RCALL   Delay100ms
                        RCALL   Delay100ms
                        RCALL   Delay100ms
                        RCALL   Delay100ms
                        RETURN

;--------------------------------------------------------------------
Delay100ms:
                        RCALL   Delay10ms
                        RCALL   Delay10ms
                        RCALL   Delay10ms
                        RCALL   Delay10ms
                        RCALL   Delay10ms
                        RCALL   Delay10ms
                        RCALL   Delay10ms
                        RCALL   Delay10ms
                        RCALL   Delay10ms
                        RCALL   Delay10ms
                        RETURN

;--------------------------------------------------------------------
#if CLOCK==D'11059200'*D'4'
; $$$ need corrections
Delay10ms:
                        MOVLW   D'230'
                        MOVWF   DelayVal01
Delay10ms01:
                        MOVLW   D'48'
                        MOVWF   DelayVal02
Delay10ms02:
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        GOTO    Delay10ms02
                        NOP
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        DECFSZ  DelayVal01,f
                        GOTO    Delay10ms01
                        NOP
; 48
                        MOVLW   D'15'
                        MOVWF   DelayVal02
Delay10ms02t:
                        DECFSZ  DelayVal02,f
                        BRA             Delay10ms02t
                        NOP
                        NOP
#else
#if CLOCK==D'11059200'
; 27648 ~=230*12*10+48
Delay10ms:
                        MOVLW   D'230'
                        MOVWF   DelayVal01
Delay10ms01:
                        MOVLW   D'12'
                        MOVWF   DelayVal02
Delay10ms02:
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        GOTO    Delay10ms02
                        NOP
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        DECFSZ  DelayVal01,f
                        GOTO    Delay10ms01
                        NOP
; 48
                        MOVLW   D'15'
                        MOVWF   DelayVal02
Delay10ms02t:
                        DECFSZ  DelayVal02,f
                        BRA             Delay10ms02t
                        NOP
                        NOP
#else
#if CLOCK==D'9216000'
; 23040 ~=230*120+48
Delay10ms:
                        MOVLW   D'230'
                        MOVWF   DelayVal01
Delay10ms01:
                        MOVLW   D'12'
                        MOVWF   DelayVal02
Delay10ms02:
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        GOTO    Delay10ms02
                        NOP
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        DECFSZ  DelayVal01,f
                        GOTO    Delay10ms01
; +54 cmd to add
                        MOVLW   D'13'
                        MOVWF   DelayVal02
Delay10ms03:
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        GOTO    Delay10ms03     ; *4
                        NOP
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
; 
#else
#if CLOCK==D'8000000'
; 20000 ~=167*120
Delay10ms:
                        MOVLW   D'167'
                        MOVWF   DelayVal01
Delay10ms01:
                        MOVLW   D'12'
                        MOVWF   DelayVal02
Delay10ms02:
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        GOTO    Delay10ms02
                        NOP
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        DECFSZ  DelayVal01,f
                        GOTO    Delay10ms01
#else
#if CLOCK==D'7372800'
; 18432 ~=153*120=18360
Delay10ms:
                        MOVLW   D'153'
                        MOVWF   DelayVal01
Delay10ms01:
                        MOVLW   D'12'
                        MOVWF   DelayVal02
Delay10ms02:
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        GOTO    Delay10ms02
                        NOP
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        DECFSZ  DelayVal01,f
                        GOTO    Delay10ms01
#else
#if CLOCK==D'4000000'
; 10000 =83*120+36+2+2
Delay10ms:
                        MOVLW   D'83'
                        MOVWF   DelayVal01
Delay10ms01:
                        MOVLW   D'12'
                        MOVWF   DelayVal02
Delay10ms02:
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        GOTO    Delay10ms02
                        NOP         2
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
                        DECFSZ  DelayVal01,f
                        GOTO    Delay10ms01
; 36
                        MOVLW   D'8'
                        MOVWF   DelayVal02
Delay10ms03:
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        GOTO    Delay10ms03
                        NOP
                        GOTO    $+_NEXT_CMD_REL
#else
        ERROR "Unsupported clock speed"
#endif
#endif
#endif
#endif
#endif
#endif
                        RETURN
