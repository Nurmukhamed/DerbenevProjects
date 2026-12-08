;----------------- Pins descriptions -----------------

; PORTA
_PA0                    EQU     0x0     ; not used = OUT
_PA1                    EQU     0x1     ; not used = OUT
_PA2                    EQU     0x2     ; not used = OUT
_PA3                    EQU     0x3     ; not used = OUT
_PA4                    EQU     0x4     ; not used = OUT
_PA5                    EQU     0x5     ; not used = OUT

_Init_A                 EQU     0x00    ; for OUT

; PORTB
_NotFreqButtonM         EQU     0x4
_NotFreqButtonP         EQU     0x5
_NotW1_ButtonM          EQU     0x2
_NotW1_ButtonP          EQU     0x3
_NotW2_ButtonM          EQU     0x0
_NotW2_ButtonP          EQU     0x1
_ICSP_CLK               EQU     0x6     ; ICSP -not used for I/O
_ICSP_DAT               EQU     0x7     ; ICSP -not used for I/O

_Init_B                 EQU     (1<<_ICSP_CLK)|(1<<_ICSP_DAT)|(1<<_NotFreqButtonM)|(1<<_NotFreqButtonP)|(1<<_NotW1_ButtonM)|(1<<_NotW1_ButtonP)|(1<<_NotW2_ButtonM)|(1<<_NotW2_ButtonP)   ; IN

; PORTC
_OUT1                   EQU     0x0     ; OUT
_OUT2                   EQU     0x1     ; OUT
_FreqOut                EQU     0x2     ; freq OUT
_FREQ_LED               EQU     0x3     ; OUT
_W1_LED                 EQU     0x4     ; OUT
_W2_LED                 EQU     0x5     ; OUT
_PC6                    EQU     0x6     ; not used = OUT
_PC7                    EQU     0x7     ; not used = OUT

_Init_C                 EQU     0x00    ; for OUT

;--------------------------------------------------------------------
