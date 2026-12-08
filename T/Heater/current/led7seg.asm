;--------------------------------------------------------------------
; 7-segment LED routines:
; GetLED_Digit
; for PIC18

;--------------------------------------------------------------------
;Memory used:
;LED_Digit              EQU     BASERAM+0x00

;--------------------------------------------------------------------
ActivateSegmentH:
; for common Cathode
			BSF	WREG,_PD_LED_SEG_H	;7
			RETURN
;--------------------------------------------------------------------
DeactivateSegmentH:
; for common Cathode
			BCF	WREG,_PD_LED_SEG_H	;7
			RETURN

;--------------------------------------------------------------------
; in: W: char code
; out: W: 7-segment code (for common Cathode)
GetLED_Digit:
                        MOVWF   LED_Digit
;                       MOVF    LED_Digit,w             ; check for range
                        SUBLW   LED_Table1_end-LED_Table1-1
                        BTFSS   STATUS,C
                        GOTO    LEDerror                ;C=0 if (-)
                        MOVF    LED_Digit,w
#if PIC18F452
                        ADDWF   LED_Digit,w
#else
         	ERROR "Unsupported PIC"
#endif

LEDok1:
                        MOVWF   Offset
                        CALL    LED1
;                       XORLW   0xFF            ; for common Cathode
                        RETURN  

LEDerror:               MOVLW   LED_Table1_end-LED_Table1-1 ;last value from table
                        GOTO    LEDok1

LED1:
                        MOVLW   LOW LED_Table1          ;
                        ADDWF   Offset,f                ; Offset is [00..10h]
                        MOVLW   HIGH LED_Table1
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    Offset,w                
                        MOVWF   PCL                     ; load computed offset in PCL
LED_Table1:
                        RETLW   B'00111111'             ; 0     00
                        RETLW   B'00000110'             ; 1     01
                        RETLW   B'01011011'             ; 2     02
                        RETLW   B'01001111'             ; 3     03
                        RETLW   B'01100110'             ; 4     04
                        RETLW   B'01101101'             ; 5     05
                        RETLW   B'01111101'             ; 6     06
                        RETLW   B'00100111'             ; 7     07
                        RETLW   B'01111111'             ; 8     08
                        RETLW   B'01101111'             ; 9     09
GetSym_A:               RETLW   B'01110111'             ; A     0A
                        RETLW   B'01111100'             ; b     0B
GetSym_C:               RETLW   B'00111001'             ; C     0C
GetSym_d:               RETLW   B'01011110'             ; d     0D
                        RETLW   B'01111001'             ; e     0E
                        RETLW   B'01110001'             ; f     0F
GetSym_Space:           RETLW   B'00000000'             ; ' '   10
GetSym_Minus:           RETLW   B'01000000'             ; '-'   11
GetSym_o:               RETLW   B'01100011'             ; 'o' (upper)   12
                        RETLW   B'00111000'             ; 'L'
GetSym_r:               RETLW   B'01010000'             ; 'r'
                        RETLW   B'00111110'             ; 'U'    Out of Range
LED_Table1_end:
_SpaceSign              EQU     10h                     ; ' '
_MinusSign              EQU     11h                     ; '-'
_O_Sign                 EQU     12h                     ; 'o'
_L_Sign                 EQU     13h                     ; 'L'
_U_Sign                 EQU     14h                     ; 'U'
_U_Sign                 EQU     14h                     ; 'U'

GetSym_n:               RETLW   B'01010100'             ; n
GetSym_c:               RETLW   B'01011000'             ; c
GetSym_P:               RETLW   B'01110011'             ; 'P'
GetSym_y:               RETLW   B'01101110'             ; '“'
GetSym_G_Rus:           RETLW   B'00110001'             ; 'ƒ'

