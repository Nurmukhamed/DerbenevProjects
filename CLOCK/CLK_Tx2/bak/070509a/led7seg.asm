;--------------------------------------------------------------------
; 7-segment LED routines:
; GetLED_Digit
; for PIC18

;--------------------------------------------------------------------
;Memory used:
;LED_Digit              EQU     BASERAM+0x00

;--------------------------------------------------------------------
; in: W: char code
; out: W: 7-segment code (for common Anode)
GetLED_Digit:
                        MOVWF   LED_Digit
;                       MOVF    LED_Digit,w             ; check for range
                        SUBLW   LED_Table1_end-LED_Table1-1
                        BTFSS   STATUS,C
                        GOTO    LEDerror                ;C=0 if (-)
                        MOVF    LED_Digit,w
#if PIC18F252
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
                        RETLW   B'00111111'^0xFF                ; 0     00
                        RETLW   B'00000110'^0xFF                ; 1     01
                        RETLW   B'01011011'^0xFF                ; 2     02
                        RETLW   B'01001111'^0xFF                ; 3     03
                        RETLW   B'01100110'^0xFF                ; 4     04
                        RETLW   B'01101101'^0xFF                ; 5     05
                        RETLW   B'01111101'^0xFF                ; 6     06
                        RETLW   B'00100111'^0xFF                ; 7     07
                        RETLW   B'01111111'^0xFF                ; 8     08
                        RETLW   B'01101111'^0xFF                ; 9     09
GetSym_A:               RETLW   B'01110111'^0xFF                ; A     0A
                        RETLW   B'01111100'^0xFF                ; b     0B
GetSym_C:               RETLW   B'00111001'^0xFF                ; C     0C
GetSym_d:               RETLW   B'01011110'^0xFF                ; d     0D
                        RETLW   B'01111001'^0xFF                ; e     0E
                        RETLW   B'01110001'^0xFF                ; f     0F
GetSym_Space:           RETLW   B'00000000'^0xFF                ; ' '   10
GetSym_Minus:           RETLW   B'01000000'^0xFF                ; '-'   11
GetSym_o:               RETLW   B'01100011'^0xFF                ; 'o' (upper)   12
                        RETLW   B'00111000'^0xFF                ; 'L'
GetSym_r:               RETLW   B'01010000'^0xFF                ; 'r'
                        RETLW   B'00111110'^0xFF                ; 'U'    Out of Range
LED_Table1_end:
_SpaceSign              EQU     10h                     ; ' '
_MinusSign              EQU     11h                     ; '-'
_O_Sign                 EQU     12h                     ; 'o'
_L_Sign                 EQU     13h                     ; 'L'
_U_Sign                 EQU     14h                     ; 'U'
_U_Sign                 EQU     14h                     ; 'U'

GetSym_n:               RETLW   B'01010100'^0xFF                ; n
GetSym_c:               RETLW   B'01011000'^0xFF                ; c
GetSym_P:               RETLW   B'01110011'^0xFF                ; 'P'

