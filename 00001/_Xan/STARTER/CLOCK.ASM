; --------------------------------- Clock ------------------------------------

if_1Hz_then	macro
		btfsc	ClockCnt, Tick0_5
		endm

if_not_1Hz_then	macro
		btfss	ClockCnt, Tick0_5
		endm

if_4Hz_then	macro
		btfsc	ClockCnt, Tick0_125
		endm

if_not_4Hz_then	macro
		btfss	ClockCnt, Tick0_125
		endm

if_Pulse16_then	macro
		btfsc	ClockTicks, Pulse_16
		endm

if_not_Pulse16_then	macro
		btfss	ClockTicks, Pulse_16
		endm

if_Tick0_5_then		macro
		btfsc	ClockTicks, Tick0_5
		endm

if_not_Tick0_5_then	macro
		btfss	ClockTicks, Tick0_5
		endm

if_Tick0_25_then	macro
		btfsc	ClockTicks, Tick0_25
		endm

if_not_Tick0_25_then	macro
		btfss	ClockTicks, Tick0_25
		endm

if_Tick0_125_then		macro
		btfsc	ClockTicks, Tick0_125
		endm

if_not_Tick0_125_then	macro
		btfss	ClockTicks, Tick0_125
		endm


; --------------------------------- Clock ------------------------------------

;	Внешние переменные:
;	ClockCnt	-- Счётчик долей секунды.
;	ClockTicks	-- Флаги разных тиков (старший -- 2 Гц):
;
;	Tick0_5		;  2 Hz
;	Tick0_25	;  4
;	Pulse_16	; 1 Гц @ 1/16 секунды
;
;	Внутренние:
;	ClockPre	-- PreScaler

Clock
		clrf	ClockTicks
		decfsz	ClockPre
			goto	Clock_1

		mvi	ClockPre, CLOCK_PRE	; Подгонка частоты
		movf	ClockCnt, W
		incf	ClockCnt	; Продвинули счётчик на единицу
		xorwf	ClockCnt, W	; Изменившиеся биты счётчика
		movwf	ClockTicks

Clock_1
		bcf	ClockTicks, Pulse_16
		movlw	0xf0
		andwf	ClockCnt, W
		if_zero_then
			bsf	ClockTicks, Pulse_16

		return

