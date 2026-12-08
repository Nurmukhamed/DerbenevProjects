 ; Date: 2010-0823
 ;------- Project 'Sleep001' -------
 ; Status:




                       TITLE   "PROJECT"
                       LIST P=10F200
 #include <p10f200.inc>        ; processor specific variable definitions

       __CONFIG  _CP_OFF & _WDT_OFF & _MCLRE_OFF

 #include               "ram.asm"

                       ORG     0000h

                       GOTO    Start           ; 0000

 ;--------------------------------------------------------------------
 ;PORTS are all inputs on power-up - no  TRIS init
 ;GP0 and GP2 as OUTs
 ;GP3 as IN


Start:  NOP
               NOP
               NOP
               BTFSS   STATUS,7 ; test for reset by pin change, 1=pin change (GPWUF bit)
               GOTO    power_on
               BTFSS   TRISCopy, 2 ;if GP2=0, switch to ZZ
               GOTO    ZZ
               BTFSS   TRISCopy, 0 ;if GP2=1,GP0=0, switch to 00
               GOTO    LowState

Z0:             movlw   B'11111110' ;Z0 state
               movwf   TRISCopy
               TRIS    GPIO
               MOVF    GPIO,w  ;reading GPIO before sleep
               SLEEP

ZZ:             movlw   B'11111111' ;ZZ state
               movwf   TRISCopy
               TRIS    GPIO
               MOVF    GPIO,w  ;reading GPIO before sleep
               SLEEP
LowState:       movlw   B'11111010' ;00 state
               movwf   TRISCopy
               TRIS    GPIO
               MOVF    GPIO,w  ;reading GPIO before sleep
               SLEEP


power_on:       MOVLW   0x00
                       MOVWF   GPIO

Delay40ms:      MOVLW   0x9C
                       movwf   CounterHigh

                       CLRF    CounterLow
Loop:           DECFSZ  CounterLow,1
                       GOTO    Loop

                       DECFSZ  CounterHigh,1
                       GOTO    Loop
                       MOVLW   0x40    ;(wake up on pin change, no pull-up)
                       OPTION
                       MOVLW   B'11111111'
                       MOVWF   TRISCopy
                       MOVF    GPIO,w  ;reading GPIO before sleep
                       SLEEP

                       END
