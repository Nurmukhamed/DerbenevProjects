; Date: 2017-0605a
;------- Project 'T\LED_BAR120' -------
; Status: in progress

#define CLOCK   D'4000000'
#define DEBUG   0

; to display on LED
#define _VersionDigitH	0x0
#define _VersionDigitL	0x3


                                TITLE   "PROJECT"               
                                LIST P=16F688

#include <p16f688.inc>        ; processor specific variable definitions
;       __CONFIG _CP & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF
        __CONFIG _CP_ON & _WDT_OFF & _BOD_ON & _PWRTE_ON & _INTRC_OSC_NOCLKOUT & _MCLRE_OFF & _IESO_OFF & _FCMEN_OFF

                                INCLUDE "ram.asm"
                                INCLUDE "pins.asm"
                                INCLUDE "const.asm"

                                ORG     0000h
        
                                 GOTO    Start           ; 0000
                                NOP                     ; 0001
                                NOP                     ; 0002
                                NOP                     ; 0003
                                GOTO    IntHandle       ; 0004

;--------------------------------------------------------------------
Start:
                                CALL    PowerOnInit

                                CALL    ADC_Init

;--------------------------------------------------------------------
MainCycle:
                                CLRWDT
                                CALL    ADC_Process
                                GOTO    MainCycle

;--------------------------------------------------------------------
IntHandle:
                                CLRF    INTCON
                                RETFIE

;--------------------------------------------------------------------
#include                        "adc688.asm"
#include                        "adc_t11.asm"
#include                        "delays.asm"

;--------------------------------------------------------------------
UpdateBar:
			MOVF	LED_DataBuffer+0x0F,w
			CALL	UpdateLatch

			MOVF	LED_DataBuffer+0x0E,w
			CALL	UpdateLatch

			MOVF	LED_DataBuffer+0x0D,w
			CALL	UpdateLatch

			MOVF	LED_DataBuffer+0x0C,w
			CALL	UpdateLatch

			MOVF	LED_DataBuffer+0x0B,w
			CALL	UpdateLatch

			MOVF	LED_DataBuffer+0x0A,w
			CALL	UpdateLatch

			MOVF	LED_DataBuffer+0x09,w
			CALL	UpdateLatch

			MOVF	LED_DataBuffer+0x08,w
			CALL	UpdateLatch

			MOVF	LED_DataBuffer+0x07,w
			CALL	UpdateLatch

			MOVF	LED_DataBuffer+0x06,w
			CALL	UpdateLatch

			MOVF	LED_DataBuffer+0x05,w
			CALL	UpdateLatch

			MOVF	LED_DataBuffer+0x04,w
			CALL	UpdateLatch

			MOVF	LED_DataBuffer+0x03,w
			CALL	UpdateLatch

			MOVF	LED_DataBuffer+0x02,w
			CALL	UpdateLatch

				MOVF	LED_DataBuffer+0x01,w
				CALL	UpdateLatch

				MOVF	LED_DataBuffer+0x00,w
				CALL	UpdateLatch

; latch final value
                                BSF     RAMportC,_PC_LE
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_PC_LE
                                MOVF    RAMportC,w
                                MOVWF   PORTC

; enable output
				BCF	RAMportA,_PA_OE
				MOVF    RAMportA,w
                                MOVWF   PORTA

				RETURN

;--------------------------------------------------------------------
UpdateLatch:
; initial state
                                MOVWF   temp
                                MOVF    RAMportC,w
                                BCF     RAMportC,_PC_LE
                                BCF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 7
                                BCF     RAMportC,_PC_SDI
                                BTFSC   temp,7
                                BSF     RAMportC,_PC_SDI
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 7
                                BSF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 6
                                BCF     RAMportC,_PC_SDI
                                BTFSC   temp,6
                                BSF     RAMportC,_PC_SDI
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 6
                                BSF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 5
                                BCF     RAMportC,_PC_SDI
                                BTFSC   temp,5
                                BSF     RAMportC,_PC_SDI
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 5
                                BSF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 4
                                BCF     RAMportC,_PC_SDI
                                BTFSC   temp,4
                                BSF     RAMportC,_PC_SDI
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 4
                                BSF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 3
                                BCF     RAMportC,_PC_SDI
                                BTFSC   temp,3
                                BSF     RAMportC,_PC_SDI
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 3
                                BSF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 2
                                BCF     RAMportC,_PC_SDI
                                BTFSC   temp,2
                                BSF     RAMportC,_PC_SDI
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 2
                                BSF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 1
                                BCF     RAMportC,_PC_SDI
                                BTFSC   temp,1
                                BSF     RAMportC,_PC_SDI
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 1
                                BSF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 0
                                BCF     RAMportC,_PC_SDI
                                BTFSC   temp,0
                                BSF     RAMportC,_PC_SDI
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 0
                                BSF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_PC_CLK
                                MOVF    RAMportC,w
                                MOVWF   PORTC

                                RETURN

;--------------------------------------------------------------------
CriticalError:
                                MOVWF   ErrorCode
CriticalErrorLoop:
			MOVLW	0x00
			CALL	PrepareBar
			CALL	UpdateBar
			CALL	Delay1s

			MOVLW	0x01
			CALL	PrepareBar
			CALL	UpdateBar
			CALL	Delay1s

                                GOTO    CriticalErrorLoop
                                                
;--------------------------------------------------------------------
; in: WREG [0..127]
; in: PORTC,_PC_BarMode
; out: LED_DataBuffer[16 bytes (128bits)]
; single bit is set
PrepareBar:
; convert ADC data according to conversion table
				CALL	ConvertADC

				MOVWF	BarValue
; clear buffer
				CLRF	LED_DataBuffer+0x00
				CLRF	LED_DataBuffer+0x01
				CLRF	LED_DataBuffer+0x02
				CLRF	LED_DataBuffer+0x03
				CLRF	LED_DataBuffer+0x04
				CLRF	LED_DataBuffer+0x05
				CLRF	LED_DataBuffer+0x06
				CLRF	LED_DataBuffer+0x07
				CLRF	LED_DataBuffer+0x08
				CLRF	LED_DataBuffer+0x09
				CLRF	LED_DataBuffer+0x0A
				CLRF	LED_DataBuffer+0x0B
				CLRF	LED_DataBuffer+0x0C
				CLRF	LED_DataBuffer+0x0D
				CLRF	LED_DataBuffer+0x0E
				CLRF	LED_DataBuffer+0x0F
#if 0
; black screen if 0x00				                                                                                                  
				MOVF	BarValue,f
				BTFSC	STATUS,Z
				GOTO	PrepareBarRet
#endif
; non-zero, check for maximum

				BTFSC	BarValue,7
				GOTO	CriticalError	; out of range

				BTFSC	PORTC,_PC_BarMode
				GOTO	PrepareBarFilled
; calculate address
				MOVLW	LED_DataBuffer
				MOVWF	FSR

				MOVF	BarValue,w
				MOVWF	temp
				RRF	temp,f
				RRF	temp,f
				RRF	temp,f
				MOVF	temp,w
				ANDLW	0x0F
				ADDWF	FSR,f
; Calculate BitMask
				MOVF	BarValue,w
				ANDLW	0x07
				MOVWF	temp

				MOVLW	0x0		; bit 0
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBar01
				MOVLW	0x01
				MOVWF	INDF
				GOTO	PrepareBarRet
PrepareBar01:
				MOVLW	0x1		; bit 1
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBar02
				MOVLW	0x02
				MOVWF	INDF
				GOTO	PrepareBarRet
PrepareBar02:
				MOVLW	0x2		; bit 2
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBar03
				MOVLW	0x04
				MOVWF	INDF
				GOTO	PrepareBarRet
PrepareBar03:
				MOVLW	0x3		; bit 3
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBar04
				MOVLW	0x08
				MOVWF	INDF
				GOTO	PrepareBarRet
PrepareBar04:
				MOVLW	0x4		; bit 4
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBar05
				MOVLW	0x10
				MOVWF	INDF
				GOTO	PrepareBarRet
PrepareBar05:
				MOVLW	0x5		; bit 5
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBar06
				MOVLW	0x20
				MOVWF	INDF
				GOTO	PrepareBarRet
PrepareBar06:
				MOVLW	0x6		; bit 6
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBar07
				MOVLW	0x40
				MOVWF	INDF
				GOTO	PrepareBarRet
PrepareBar07:
				MOVLW	0x7		; bit 7
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBar08
				MOVLW	0x80
				MOVWF	INDF
				GOTO	PrepareBarRet
PrepareBar08:
;$$$
; error: unexpected condition
				GOTO	CriticalError
PrepareBarFilled:
; calculate address
				MOVLW	LED_DataBuffer
				MOVWF	FSR

; fill bar
				MOVF	BarValue,w
				MOVWF	temp
				RRF	temp,f
				RRF	temp,f
				RRF	temp,f
				MOVF	temp,w
				ANDLW	0x0F
				MOVWF	temp
				MOVF	temp,f
				BTFSC	STATUS,Z
				GOTO	PF_Skip
PF_Loop:
				MOVLW	0xFF
				MOVWF	INDF
				INCF	FSR,f
				DECFSZ	temp,f
				GOTO	PF_Loop
PF_Skip:
; Calculate BitMask
				MOVF	BarValue,w
				ANDLW	0x07
				MOVWF	temp

				MOVLW	0x0		; bit 0
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBarF01
				MOVLW	0x01
				MOVWF	INDF
				GOTO	PrepareBarF_Ret
PrepareBarF01:
				MOVLW	0x1		; bit 1
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBarF02
				MOVLW	0x03
				MOVWF	INDF
				GOTO	PrepareBarF_Ret
PrepareBarF02:
				MOVLW	0x2		; bit 2
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBarF03
				MOVLW	0x07
				MOVWF	INDF
				GOTO	PrepareBarF_Ret
PrepareBarF03:
				MOVLW	0x3		; bit 3
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBarF04
				MOVLW	0x0F
				MOVWF	INDF
				GOTO	PrepareBarF_Ret
PrepareBarF04:
				MOVLW	0x4		; bit 4
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBarF05
				MOVLW	0x1F
				MOVWF	INDF
				GOTO	PrepareBarF_Ret
PrepareBarF05:
				MOVLW	0x5		; bit 5
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBarF06
				MOVLW	0x3F
				MOVWF	INDF
				GOTO	PrepareBarF_Ret
PrepareBarF06:
				MOVLW	0x6		; bit 6
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBarF07
				MOVLW	0x7F
				MOVWF	INDF
				GOTO	PrepareBarF_Ret
PrepareBarF07:
				MOVLW	0x7		; bit 7
				SUBWF	temp,w
				BTFSS	STATUS,Z
				GOTO	PrepareBarF08
				MOVLW	0xFF
				MOVWF	INDF
				GOTO	PrepareBarF_Ret
PrepareBarF08:
				GOTO	PrepareBarRet
PrepareBarF_Ret:
PrepareBarRet:
				RETURN

;
;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
                                BCF     STATUS,RP1
                                BCF     STATUS,RP0

                                CLRF    INTCON

; turn off comparators                                                             O
                                CLRF    PORTA
                                MOVLW   (1<<CM0)|(1<<CM1)|(1<<CM2)
                                MOVWF   CMCON0

                                CLRF    PIR1
; calibration
;                               MOVLW   0xFF    ; Maximum frequency
                                MOVLW   0x80    ; center frequency

;                               BSF     STATUS,RP0
;                               MOVWF   OSCCAL & 0x7F

;                               MOVLW   (1<<NOT_GPPU)|(1<<INTEDG)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
;                               MOVWF   OPTION_REG & 0x7F
;                               BCF     STATUS,RP0


; select internal 8MHz frequency
                                BSF     STATUS,RP0
                                MOVLW   (1<<IRCF2)|(1<<IRCF1)|(1<<IRCF0)|(1<<SCS)
                                MOVWF   OSCCON
                                BCF     STATUS,RP0

; initialize PORTC
                                BCF     STATUS,RP0
                                CLRF    PORTC
                                BSF     STATUS,RP0
                                MOVLW   0x01                            ; set only one ANALOG input (RA0)
                                MOVWF   ANSEL                           ; set PORTC as DIGITAL I/O
                                MOVLW   _Init_C
                                MOVWF   PORTC   ; TRISC         ; Set data direction for PORTC
                                BCF     STATUS,RP0                      

; Set Bank 1 (80h -ffh)
                                BSF     STATUS,RP0
                                MOVLW   _Init_A
                                MOVWF   PORTA   ; TRISA         ; Set data direction for PORTA
                                BCF     STATUS,RP0

                                RETURN

;--------------------------------------------------------------------
ConvertADC:
			MOVWF	Offset

			MOVLW	LOW ADC_Table		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH ADC_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL

;--------------------------------------------------------------------
Test:

	MOVLW	0x00
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s
	MOVLW	0x01
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s
	MOVLW	0x02
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s
	MOVLW	0x03
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s
	MOVLW	0x04
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s
	MOVLW	0x05
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s
	MOVLW	0x06
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s
	MOVLW	0x07
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s
	MOVLW	0x08
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s

	MOVLW	0x09
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s
	MOVLW	0x0A
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s
	MOVLW	0x0B
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s
	MOVLW	0x0C
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s
	MOVLW	0x0D
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s
	MOVLW	0x0E
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s
	MOVLW	0x0F
	CALL	PrepareBar
	CALL	UpdateBar
			CALL	Delay1s

			RETURN

                                END
