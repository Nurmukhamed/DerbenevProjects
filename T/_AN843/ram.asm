#define BASERAM 0x20

PWM3_DUTYCYCLE          EQU     BASERAM+0x00    ;Duty cycle setting of software PWM
TABLE_OFFSET1           EQU     BASERAM+0x01    ;Phase1 offset to the Sine table(0)
TABLE_OFFSET2           EQU     BASERAM+0x02    ;Phase2 offset to the Sine table(120)
TABLE_OFFSET3           EQU     BASERAM+0x03    ;Phase3 offset to the Sine table(240)
COUNTER                 EQU     BASERAM+0x04    ;General counters
COUNTER1                EQU     BASERAM+0x05
FLAGS                   EQU     BASERAM+0x06    ;Flags registers used to indicate different status
FLAGS1                  EQU     BASERAM+0x07
FREQ_REF_H              EQU     BASERAM+0x08    ;Referance Frequency input in counts
FREQ_REF_L              EQU     BASERAM+0x09
FREQUENCY               EQU     BASERAM+0x0A
CCPR1L_TEMP             EQU     BASERAM+0x0B   ;Temporary locations
CCPR2L_TEMP             EQU     BASERAM+0x0C
TEMP                    EQU     BASERAM+0x0D
TEMP1                   EQU     BASERAM+0x0E
TEMP_LOCATION           EQU     BASERAM+0x0F    ; 2 bytes
SINE_TABLE              EQU     BASERAM+0x11                    ;Sine table

