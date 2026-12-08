;--------------------------------------------------------------------
    ORG 0x0000

#define PIC16F1613 1


#include <p16f1613.inc>        ; processor specific variable definitions

	__CONFIG  _CONFIG1, _CP_OFF & _FOSC_INTOSC & _MCLRE_OFF & _PWRTE_ON & _BOREN_ON & _CLKOUTEN_ON
	__CONFIG  _CONFIG2, _WRT_ALL & _ZCD_OFF & _PLLEN_OFF & _STVREN_ON & _BORV_LO & _LPBOR_OFF & _LVP_OFF
	__CONFIG  _CONFIG3, _WDTCPS_WDTCPSA & _WDTE_ON & _WDTCWS_WDTCWSSW & _WDTCCS_SWC 

;--------------------------------------------------------------------
#include    	"ram.asm"
#include    	"pins.asm"
#include    	"const.asm"

;--------------------------------------------------------------------
			GOTO	Start

#include    	"actl_16c.asm"

Start:
			CALL	PowerOnInit
			CALL	InitADC

			CALL	ProcessActLED_Init
			CALL	SetActLED_Ready

; turn off Green LED
                        BSF     _ACT_LED_MEM,_PC5_ActLedG
			BANKSEL	LATC
			BSF	LATC &0x7F,_PC5_ActLedG	; turn OFF green LED
			BANKSEL	PORTA

			CALL	InitDAC
			CLRF	DAC_Value
MainLoop:
			MOVF	DAC_Value,w
			CALL	UpdateDAC
			INCF	DAC_Value,f
			
			CLRWDT
			CALL	ProcessActLED
			NOP
			GOTO    MainLoop

;--------------------------------------------------------------------
InitADC:
; right-justify (ADFM=1)
; ADCS[2:0]=001=FRC clock
;
;			MOVLW	(1<<ADFM)|(1<<ADCS0)	; right-justify
			MOVLW	(1<<ADCS0)	; left-justify
			BANKSEL	ADCON1
			MOVWF	ADCON1

			BANKSEL	TRISA
			BSF	TRISA,_PA2_ADC_In

			BANKSEL	ANSELA
			BSF	ANSELA,_PA2_ADC_In
			BANKSEL	PORTA
			RETURN

;--------------------------------------------------------------------
ADC_Read:
; select AN2 channel
; CHS[4:0]=00010=AN2
			BANKSEL	ADCON0
			MOVLW	(1<<CHS1)|(1<<ADON)
			MOVWF	ADCON0

			BSF	ADCON0,ADGO	; Start ADC
ADC_Loop:
			BTFSC	ADCON0,ADGO
			GOTO	ADC_Loop
; read ADC result
			BANKSEL	ADRESH
			MOVF	ADRESH,w
			MOVWF	ADC_ResultH
			BANKSEL	ADRESL
			MOVF	ADRESL,w
			MOVWF	ADC_ResultL

			BANKSEL	PORTA
			RETURN

;--------------------------------------------------------------------
InitDAC:
; configure voltage reference FVR2
			MOVLW	(1<<FVREN)|(1<<CDAFVR1)|(1<<CDAFVR0)
			BANKSEL	FVRCON
			MOVWF	FVRCON
			BANKSEL	PORTA

			MOVLW	(1<<DAC1EN)|(1<<D1PSS1)|(1<<DAC1OE)	; enable DAC, FVR_Buf2 voltage ref
			BANKSEL	DAC1CON0
			MOVWF	DAC1CON0
			BANKSEL	PORTA
			RETURN
;--------------------------------------------------------------------
; in: W
UpdateDAC:
			BANKSEL	DAC1CON1
			MOVWF	DAC1CON1
			BANKSEL	PORTA
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
			CLRF	INTCON
; select internal clock frequency
; IRCF[3:0]=1111=16 MHZ HF

; IRCF[3:0]=1011=1 MHZ HF
			MOVLW	(1<<IRCF3)|(1<<IRCF1)|(1<<IRCF0)|(1<<SCS1)	; (1<<PLLEN)
			BANKSEL	OSCCON
			MOVWF	OSCCON
			BANKSEL	PORTA


			CLRF	PORTA

            MOVLW   0x00
            BANKSEL LATA
			MOVWF	LATA &0x7F

			BANKSEL	ANSELA
            MOVLW   0x00
			CLRF	ANSELA &0x7F


			MOVLW	0x00
			BANKSEL	TRISA
			MOVWF	TRISA &0x7F
;			TRIS	5	; 5: W>TRISA

            MOVLW   0x00
            BANKSEL LATC
			CLRF	LATC &0x7F

            MOVLW	0x00
			BANKSEL	TRISC
			MOVWF	TRISC &0x7F
;			TRIS	7	; 7: W>TRISC

            BANKSEL PORTA

			RETURN


;--------------------------------------------------------------------
CriticalErrorReboot:

			RESET

;--------------------------------------------------------------------

    	END



