;----------------- Pins descriptions --------------

; PORTA

_DTMF_ACK       EQU     0x0     ; out
_DTMF_SD        EQU     0x1     ; in
_RA2            EQU     0x2     ; not used
_RA3            EQU     0x3     ; not used

_OH_DET         EQU     0x4     ; in

_Init_A         EQU     (1<<_OH_DET)|(1<<_DTMF_SD)

; PORTB

_RB0            EQU     0x0     ; not used

_TRX            EQU     0x1     ; in
_TTX            EQU     0x2     ; out
_DTMF_EST       EQU     0x3     ; in 	= DTMF presense signal
_ActLED         EQU     0x4     ; out
_ToneGen        EQU	0x5	; out
_MBUS_TX        EQU     0x6     ; out
_MBUS_RX        EQU     0x7     ; in

_Init_B         EQU     (1<<_TRX)|(1<<_DTMF_EST)|(1<<_MBUS_RX)
