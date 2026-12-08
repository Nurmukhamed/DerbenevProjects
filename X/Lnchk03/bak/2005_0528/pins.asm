;--------------------------------------------------------------------
;------------------------- Pins descriptions ------------------------

; PORTA
_RA0                    EQU     0x0
_RA1                    EQU     0x1
_RA2                    EQU     0x2
_RA3			EQU     0x3
_RA4                    EQU     0x4
_RA5                    EQU     0x5

_Init_A			EQU	(1<<_RA0)|(1<<_RA1)|(1<<_RA2)|(1<<_RA3)|(1<<_RA4)|(1<<_RA5)		; for input

; PORTB
_RB0			EQU	0x0
_RB1			EQU	0x1
_RB2			EQU	0x2
_RB3			EQU	0x3
_RB4			EQU	0x4
_RB5			EQU	0x5	; ICSP_PGM
_RB6			EQU	0x6	; ICSP_CLK
_RB7			EQU	0x7	; ICSP_DAT

_Init_B			EQU	(1<<_RB0)|(1<<_RB1)|(1<<_RB2)|(1<<_RB3)|(1<<_RB4)|(1<<_RB5)|(1<<_RB6)|(1<<_RB7)

; PORTC
_RC0			EQU	0x0
_RC1			EQU	0x1
_RC2			EQU	0x2
_RC3			EQU	0x3
_RC4			EQU	0x4
_RC5			EQU	0x5
_TX1			EQU	0x6	; out
_RX1			EQU	0x7

_Init_C			EQU	(1<<_RC0)|(1<<_RC1)|(1<<_RC2)|(1<<_RC3)|(1<<_RC4)|(1<<_RC5)|(1<<_RX2)

; PORTD
_Relay0_Bit		EQU	0x0
_Relay1_Bit		EQU	0x1
_NotButton0		EQU	0x2
_NotButton1		EQU	0x3
_RD4			EQU	0x4
_RD5			EQU	0x5
_RD6			EQU	0x6
_RD7			EQU	0x7

_Init_D			EQU	(1<<_NotButton0)|(1<<_NotButton1)|(1<<_RD4)|(1<<_RD5)|(1<<_RD6)|(1<<_RD7)

#define RELAY0_PORT     LATD
#define RELAY1_PORT     LATD
#define BUTTON0_PORT    LATD
#define BUTTON1_PORT    LATD

; PORTE
_RE0			EQU	0x0
_RE1			EQU	0x1
_RE2			EQU	0x2
_RE3			EQU	0x3
_RE4			EQU	0x4
_RE5			EQU	0x5
_RE6			EQU	0x6
_RE7			EQU	0x7

_Init_E			EQU	(1<<_RE0)|(1<<_RE1)|(1<<_RE2)|(1<<_RE3)|(1<<_RE4)|(1<<_RE5)|(1<<_RE6)|(1<<_RE7)

; PORTF
_RF0			EQU	0x0
_RF1			EQU	0x1
_RF2			EQU	0x2
_RF3			EQU	0x3
_RF4			EQU	0x4
_RF5			EQU	0x5
_RF6			EQU	0x6
_RF7			EQU	0x7

_Init_F			EQU	(1<<_RF0)|(1<<_RF1)|(1<<_RF2)|(1<<_RF3)|(1<<_RF4)|(1<<_RF5)|(1<<_RF6)|(1<<_RF7)

; PORTG
_DTR1			EQU	0x0	; out
_TX2			EQU	0x1	; out
_RX2			EQU	0x2
_CD1			EQU	0x3
_ModemStatusLED		EQU	0x4

_Init_G			EQU	(1<<_RX1)|(1<<_CD1)
;--------------------------------------------------------------------
