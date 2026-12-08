# PWRREG_L

## Overview
220 VAC 50 Hz triac power regulator (PWM phase control) with a 10-LED bar indicator, for resistive loads such as incandescent lamps, on a PIC16F630 (`file_id.diz`: "1 button, 10-LED bar display, EEPROM memory"). One button switches on/off (short press) and adjusts power (long hold); the level and on/off state are stored in the PIC data EEPROM and restored with a soft ramp at power-up (`doc/readme_r.txt`, in Russian). The entry source is `current/pwrreg_l.asm` (dated 2004-0511, "looks OK"), which includes `ram.asm`, `pins.asm`, `const.asm` and `led4to12.asm`; `current/butt_one.asm` is a button-handling module. `bak/040507a/` ... `bak/040511a/` are earlier snapshots. Design files: `sch/pwrreg_l.jpg`, `TEST_2004-0427.pcb`, `pwm_data.xls`. The readme warns that the device has no galvanic isolation from the mains.

## Interface
- Target `LIST P=16F630`; active config `_CP & _WDT_ON & _BODEN & _PWRTE_ON & _XT_OSC & _MCLRE_OFF` (an earlier line with `_WDT_OFF` is commented out) [current/pwrreg_l.asm:__CONFIG]
- Reset: `CLRF PCLATH` then `GOTO Start` at 0x0000; interrupt vector `GOTO IntHandle` at 0x0004 [current/pwrreg_l.asm:Start] [current/pwrreg_l.asm:IntHandle]
- Mode routines: `StartingMode`, `StoppingMode`, `RegulatingMode`, `MainMode`, with exits via `StartingModeFin`, `RegulatingModeFin`, `MainModeFin` [current/pwrreg_l.asm:StartingMode] [current/pwrreg_l.asm:RegulatingMode] [current/pwrreg_l.asm:MainMode]
- Power-to-delay lookup: `GetTimingValue` reads `TimingTable` (input W = power level 0..100) [current/pwrreg_l.asm:GetTimingValue] [current/pwrreg_l.asm:TimingTable]
- Display: `UpdateLED_Bar`, `UpdateGreenLED`; LED bar driver in `led4to12.asm` (`_NumberOfLEDs` = 10 max; based on Microchip AN234) [current/pwrreg_l.asm:UpdateLED_Bar] [current/led4to12.asm:_NumberOfLEDs]
- EEPROM API: `SetEE_PowerData`, `GetEE_PowerData`, `EE_Init`, `EE_Write`, `EE_Read`, `SetStatusToOn`, `SetStatusToOff`, `GetOnOffStatus` [current/pwrreg_l.asm:SetEE_PowerData] [current/pwrreg_l.asm:EE_Write]
- EEPROM layout: checksum at `EE_ChecksumH/L` (0x00/0x01), pointer `EE_Ptr` (0x02), power data area at `EE_PowerDataArea`=0x10 (write counter + `EE_PowerData`), `EE_PowerArea`=0x30 length 16; checksum constant `_EE_Checksum`=0x5AA5 [current/ram.asm:EE_PowerDataArea] [current/ram.asm:EE_PowerArea] [current/const.asm:_EE_Checksum]
- Pins: RA0 `_Out` (triac drive), RA1 `_GreenLED`, RA2 `_NotZeroDet` (input, mains zero-cross), RA3 `_NotButton` (input); RC0-RC3 `_LED_SEL0..3` (LED bar select) [current/pins.asm:_Out] [current/pins.asm:_NotZeroDet] [current/pins.asm:_LED_SEL0]
- Tuning constants: `_ButtonInactiveTimeout` (10 s in 10 ms units), `_StartingModeTimeout`, `_MinimumPowerLevel`=5, `_PowerCounterDelay`=5 [current/const.asm:_ButtonInactiveTimeout] [current/const.asm:_MinimumPowerLevel]

## Invariants
- `CLOCK` is defined as 4000000 Hz and `LOOP_TIME` as 80 us for the PWM table; the project file `pwrreg_l.pjt` lists `Frequency=7372800` (conflicts) [current/pwrreg_l.asm:CLOCK] [current/pwrreg_l.asm:LOOP_TIME] [current/pwrreg_l.pjt:Frequency]
- Port writes go through shadow `RAMportA` (e.g. `GreenLEDon`, `DisableOut`) [current/pwrreg_l.asm:GreenLEDon] [current/pwrreg_l.asm:DisableOut]
- Triac output is forced off at start-up and on any critical error: `DisableOut` is called by `Start` and `CriticalError` [current/pwrreg_l.asm:Start] [current/pwrreg_l.asm:CriticalError]
- Out-of-range EEPROM or table access is routed to `EE_RangeError`, `EE_WriteError`, `GetTimingValueError`, `PtrRangeError` [current/pwrreg_l.asm:EE_RangeError] [current/pwrreg_l.asm:GetTimingValueError]
- EEPROM write follows the 0x55/0xAA `EECON2` unlock sequence, waits for `EECON1,WR` to clear and verifies by read-back [current/pwrreg_l.asm:EE_WriteW]
- Watchdog is on, so wait loops call `CLRWDT` [current/pwrreg_l.asm:WaitForButtonOffLoop]
- The button is active low: `HW_ButtonCheck` returns Z set when pressed [current/pwrreg_l.asm:HW_ButtonCheck]
- Button debounce constant `_JitterSuppressCount`=8 and `_LongPressCount`=2000 [current/butt_one.asm:_JitterSuppressCount] [current/butt_one.asm:_LongPressCount]
- Oscillator calibration is written as `OSCCAL`=0x80 (centre), and `OPTION_REG` is set with prescaler assigned to WDT 1:128 [current/pwrreg_l.asm:PowerOnInit]

## Side Effects
- Drives the triac gate on RA0 and the green LED on RA1 [current/pwrreg_l.asm:DisableOut] [current/pwrreg_l.asm:GreenLEDon]
- Multiplexes the 10-LED bar through PORTC [current/led4to12.asm:LED_PORT]
- Writes data EEPROM (`EEADR`, `EEDATA`, `EECON1`, `EECON2`) to persist power level and on/off state [current/pwrreg_l.asm:EE_WriteW]
- Turns off comparators (`CMCON`), clears `INTCON`, sets `OSCCAL`/`OPTION_REG`, sets TRISA/TRISC [current/pwrreg_l.asm:PowerOnInit]

## Verification
- Run: `mpasm current/pwrreg_l.asm` (no automated tests; assemble `current/pwrreg_l.asm` with MPASM/MPLAB for PIC16F630; project file `current/pwrreg_l.pjt`)
