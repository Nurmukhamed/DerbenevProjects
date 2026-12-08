;------------------------- Pins descriptions ------------------------

; PORTA
_AN0                    EQU     0x0
_RingDet                EQU     0x1     ; Active LOW
_VrefMinus              EQU     0x2
_VrefPlus               EQU     0x3
_DTMF_Est               EQU     0x4     ; in (DTMF presense)
_EOM                    EQU     0x5     ; in

_Init_A                 EQU     (1<<_AN0)|(1<<_RingDet)|(1<<_VrefMinus)|(1<<_VrefPlus)|(1<<_DTMF_Est)|(1<<_EOM)              ; for input

; PORTB
_DTMF_SD                EQU     0x0     ; DTMF data
_BUSY_Det               EQU     0x1
_OH_Out                 EQU     0x2
_ActLED                 EQU     0x3     ; 
_R1                     EQU     0x4
_R2                     EQU     0x5
_R3                     EQU     0x6
_R4                     EQU     0x7

_Init_B                 EQU     (1<<_DTMF_SD)|(1<<_BUSY_Det)

; PORTC
_DTMF_ACK               EQU     0x0     ; DTMF ack
_C1                     EQU     0x1
_C2                     EQU     0x2
_C3                     EQU     0x3
_A8                     EQU     0x4
_A9                     EQU     0x5
_TERM_TX                EQU     0x6     ; HW TX port
_TERM_RX                EQU     0x7     ; HW RX port

_Init_C                 EQU     (1<<_TERM_RX)   ;

;--------------------------------------------------------------------
; PORTD
; Addresses for ISD1420 voice chip
;_A0                    EQU     0x0
;_A1                    EQU     0x1
;_A2                    EQU     0x2
;_A3                    EQU     0x3
;_A4                    EQU     0x4
;_A5                    EQU     0x5
;_A6                    EQU     0x6
;_A7                    EQU     0x7

_Init_D                 EQU     0x00    ; out

; PORTE
_POWER_DOWN             EQU     0x0     ; 
_PLAY_REC               EQU     0x1     ; 
_NOT_CHIP_ENABLE        EQU     0x2     ; 

_Init_E                 EQU     0x00    ; out

