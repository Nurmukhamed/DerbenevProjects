# H_Bee

## Overview
"Bee heater" controller (2011-03-01..10): 220VAC>12VDC supply with a temperature-regulated heater of about 18 W for a beehive, holding a settable 10-40 C temperature and switching the heater off on sensor failure (from `file_id.diz`, Russian CP866). The hardware was changed to PIC16F819 with a KTY81-220 sensor on 2011-03-10 (`rev.txt`). Entry source is `current/h_bee.asm` (includes `ram.asm`, `pins.asm`, `const.asm`, and also `buttons.asm`, `led7seg.asm`, `refresh.asm`, `delays.asm`, `timeout.asm`; `batt_tk1.asm` is a battery-charger module reused for the ADC/PWM state machine). `bak/` holds snapshots 110301a/b, 110304a, 110306a, 110310 (earlier ones with `1820tm`/`1820tp` DS1820 and `adc688`/`ee688` modules). `Untitled 1.ods` is a scratch spreadsheet. No schematic files.

## Interface
- Target: `LIST P=16F819`, `#define PIC16F819 1` [current/h_bee.asm:LIST] [current/h_bee.asm:PIC16F819]
- Config: `_CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _INTRC_IO & _MCLR_OFF & _LVP_OFF & _CCP1_RB3` (an 8 MHz HS variant is commented out) [current/h_bee.asm:__CONFIG]
- Vectors: `GOTO Start` at 0000h, `GOTO IntHandle` at 0004h [current/h_bee.asm:Start] [current/h_bee.asm:IntHandle]
- Main states (`MainProcessTable`): `_MainInitState`, `_MainPowerupDelayState`, `_MainGetTemperatureState`, `_MainShowTemperatureState`; heater states (`HEATER_Branch_Table`): `_HEATER_InitState`, `_HEATER_ConnectAN0`, `_HEATER_StartAN0`, `_HEATER_GetAN0`, `_BATTERY_CalculateData` [current/h_bee.asm:MainProcessTable] [current/h_bee.asm:HEATER_Branch_Table]
- Pins PORTA: `_RA0` AN0 (sensor), `_VREF` bit 3, `_NotPowerButton` bit 7, `_NotSelectButton` bit 6 [current/pins.asm:_Init_A]
- Pins PORTB: `_LED_DS`, `_LED_SH`, `_LED_ST` (shift-register LED data/clock/latch), `_PWM` (RB3/CCP1), `_LED_SEL0..2`, `_PB_Test` [current/pins.asm:_LED_DS] [current/pins.asm:_PWM] [current/pins.asm:_LED_SEL0]
- Display/temperature routines: `LED_Refresh` (refresh.asm), `ConvertTemperatureToText`, `GetLED_Digit`, `DisplayHexValue`, `SetPWM_Pulse` [current/h_bee.asm:ConvertTemperatureToText] [current/h_bee.asm:SetPWM_Pulse] [current/led7seg.asm:GetLED_Digit]
- Error codes `_ButtonProcError` 1, `_MainProcError` 2, `_TrapError01..04` 0x51..0x54 [current/const.asm:_ButtonProcError] [current/const.asm:_TrapError01]
- Temperature table `ADC_BattTempBCD_DataTable` [current/h_bee.asm:ADC_BattTempBCD_DataTable]

## Invariants
- `CLOCK = D'4000000'` (internal oscillator); `PowerOnInit` supports only 8 MHz or 4 MHz and raises an assembly ERROR otherwise [current/h_bee.asm:CLOCK] [current/h_bee.asm:PowerOnInit]
- As saved, `Start` contains an `#if 1` test loop that displays digits 0,1,2 forever, so `MainLoop` is unreachable [current/h_bee.asm:Start]
- Watchdog enabled and cleared every loop pass [current/h_bee.asm:MainLoop]
- The interrupt handler only clears INTCON and returns (full ISR is under `#if 0`) [current/h_bee.asm:IntHandle]
- Both jump tables (`MainProcessTable`, `HEATER_Branch_Table`) use PCLATH/PCL and must stay within one page; out-of-range states go to the error handlers [current/h_bee.asm:MainProcess] [current/h_bee.asm:ProcessHeater]
- Port writes through RAM shadows `RAMportA`/`RAMportB` [current/ram.asm:RAMportA] [current/h_bee.asm:UpdatePortA]

## Side Effects
- Sets OSCCON/OSCTUNE, ADCON1 and TRISA/TRISB [current/h_bee.asm:PowerOnInit]
- Outputs heater PWM via CCP1 (`CCPR1L`, PR2, T2CON) [current/h_bee.asm:SetPWM_Pulse] [current/h_bee.asm:HEATER_InitState]
- Shifts display data to the 7-segment LED shift register and selects digits [current/h_bee.asm:UpdateLatch] [current/led7seg.asm:GetLED_Digit]
- Samples temperature on AN0 (A/D) [current/h_bee.asm:BATTERY_StartAN0]
- On fatal error `CriticalError` is entered [current/h_bee.asm:CriticalError]

## Verification
- Run: `mpasmx /p16F819 current/h_bee.asm` (no automated tests; assemble `current/h_bee.asm` with MPASM/MPLAB for PIC16F819)
