;--------------------------------------------------------------------
; Delay Routines (PIC18 family)
; Rev: 2012-0703
; Supported CLOCK values are: 
; D'11059200', D'9216000', D'8000000', D'7372800', D'4000000'

; used memory:
#if 0
DelayVal01              EQU     BASERAM+0x00
DelayVal02              EQU     BASERAM+0x01
DelayKeepWreg		EQU     BASERAM+0x02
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
#if CLOCK==58982400	; 4*D'14745600'
; 14745600=126*117*10+36
Delay10ms:
		MOVWF	DelayKeepWreg
                        MOVLW   D'126'
                        MOVWF   DelayVal01
Delay10ms01:
                        MOVLW   D'117'
                        MOVWF   DelayVal02
Delay10ms02:
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay10ms02
                        NOP
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        DECFSZ  DelayVal01,f
                        BRA     Delay10ms01
; +36 cmd to add
                        MOVLW   D'8'
                        MOVWF   DelayVal02
Delay10ms03:
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay10ms03     ; *4
			NOP

			GOTO	$+_NEXT_CMD_REL
#else
#if CLOCK==29491200	; 4*D'7372800'
; 73728 ~=254*290+68
Delay10ms:
		MOVWF	DelayKeepWreg
                        MOVLW   D'254'
                        MOVWF   DelayVal01
Delay10ms01:
                        MOVLW   D'29'
                        MOVWF   DelayVal02
Delay10ms02:
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay10ms02
                        NOP
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        DECFSZ  DelayVal01,f
                        BRA     Delay10ms01
; +68 cmd to add
                        MOVLW   D'17'
                        MOVWF   DelayVal02
Delay10ms03:
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay10ms03     ; *4
#else
#if CLOCK==D'11059200'
; 27648 ~=230*120+48
Delay10ms:
		MOVWF	DelayKeepWreg
                        MOVLW   D'230'
                        MOVWF   DelayVal01
Delay10ms01:
                        MOVLW   D'12'
                        MOVWF   DelayVal02
Delay10ms02:
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay10ms02
                        NOP
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        DECFSZ  DelayVal01,f
                        BRA     Delay10ms01
; +48 cmd to add
                        MOVLW   D'12'
                        MOVWF   DelayVal02
Delay10ms03:
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay10ms03     ; *4
#else
#if CLOCK==D'9216000'
; 23040 ~=105*220+60
Delay10ms:
                        MOVLW   D'105'
                        MOVWF   DelayVal01
Delay10ms01:
                        MOVLW   D'22'
                        MOVWF   DelayVal02
Delay10ms02:
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay10ms02
                        NOP
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        DECFSZ  DelayVal01,f
                        BRA     Delay10ms01
; +80 cmd to add
                        MOVLW   D'20'
                        MOVWF   DelayVal02
Delay10ms03:
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay10ms03     ; *4
; 
#else
#if CLOCK==D'8000000'
; 20000 ~=166*120+80
Delay10ms:
                        MOVLW   D'166'
                        MOVWF   DelayVal01
Delay10ms01:
                        MOVLW   D'12'
                        MOVWF   DelayVal02
Delay10ms02:
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay10ms02
                        NOP
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        DECFSZ  DelayVal01,f
                        BRA     Delay10ms01
; +60 cmd to add
                        MOVLW   D'15'
                        MOVWF   DelayVal02
Delay10ms03:
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay10ms03     ; *4
#else
#if CLOCK==D'7372800'
; 18432 ~=153*120=18360+72
Delay10ms:
                        MOVLW   D'153'
                        MOVWF   DelayVal01
Delay10ms01:
                        MOVLW   D'12'
                        MOVWF   DelayVal02
Delay10ms02:
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay10ms02
                        NOP
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        DECFSZ  DelayVal01,f
                        BRA     Delay10ms01
; +72 cmd to add
                        MOVLW   D'18'
                        MOVWF   DelayVal02
Delay10ms03:
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay10ms03     ; *4
#else
#if CLOCK==D'4000000'
; 10000 =83*120+40
Delay10ms:
                        MOVLW   D'83'
                        MOVWF   DelayVal01
Delay10ms01:
                        MOVLW   D'12'
                        MOVWF   DelayVal02
Delay10ms02:
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay10ms02
                        NOP
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        DECFSZ  DelayVal01,f
                        BRA     Delay10ms01
; 36
                        MOVLW   D'9'
                        MOVWF   DelayVal02
Delay10ms03:
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay10ms03
                        NOP

#else
        ERROR "Unsupported clock speed"
#endif
#endif
#endif
#endif
#endif
#endif
#endif
			MOVF	DelayKeepWreg,w
                        RETURN


;--------------------------------------------------------------------
Delay50mks
#if CLOCK==58982400 ;4*D'14745600'
; 50mks= 737 CMDs
                        MOVLW   D'73'
                        MOVWF   DelayVal02
Delay05ms02:
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay05ms02

                        BRA     $+_NEXT_CMD_REL
                        NOP
#else
        ERROR "Unsupported clock speed"
#endif

			RETURN

#if 0

;--------------------------------------------------------------------

#if CLOCK==29491200	;4*D'7372800'
; 36864 ~=230*160+64
Delay05ms:
                        MOVLW   D'230'
                        MOVWF   DelayVal01
Delay05ms01:
                        MOVLW   D'16'
                        MOVWF   DelayVal02
Delay05ms02:
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay05ms02
                        NOP
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        DECFSZ  DelayVal01,f
                        BRA     Delay05ms01
; 64
                        MOVLW   D'16'
                        MOVWF   DelayVal02
Delay05ms03:
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay05ms03
			NOP
#else
#if CLOCK==D'7372800'
; 9216 ~=76*120+96
Delay05ms:
                        MOVLW   D'76'
                        MOVWF   DelayVal01
Delay05ms01:
                        MOVLW   D'12'
                        MOVWF   DelayVal02
Delay05ms02:
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay05ms02
                        NOP
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        DECFSZ  DelayVal01,f
                        BRA     Delay05ms01
; 96
                        MOVLW   D'24'
                        MOVWF   DelayVal02
Delay05ms03:
                        CLRWDT
                        DECFSZ  DelayVal02,f
                        BRA     Delay05ms03
			NOP
#else
        ERROR "Unsupported clock speed"
#endif
#endif
			MOVF	DelayKeepWreg,w
                        RETURN
#endif	; 0

