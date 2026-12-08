# pwrreg_s

## Overview
Single-button 220 V / 50 Hz PWM (phase-control) power regulator firmware, "Date: 2004-0511 Rev. A", status "somewhat functional" (derived from PWRREG_L per `rev.txt`). Target is a PIC12F675 (PIC12F629 selectable) at 4 MHz XT. The entry point is `current/pwrreg_s.asm`, which includes `ram.asm`, `pins.asm`, `const.asm`. `instr_r1.txt` (CP866 Russian) is the user instruction: one button turns the load on/off; holding it more than 3 seconds enters regulation mode, and 10 seconds after release the brightness level is saved to EEPROM and the device returns to normal mode. `bak/` holds dated snapshots (2003-03 to 2004-05), `sch/001`, `sch/002` hold JPEG schematics, plus `pwm_data.xls` and the device `.INC` files.

## Interface
- Target `PIC12F675`, `[current/pwrreg_s.asm:LIST P=12F675]`; config `_CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _XT_OSC & _MCLRE_OFF`, `[current/pwrreg_s.asm:__CONFIG]`.
- Reset: `CLRF PCLATH; GOTO Start`; interrupt vector `GOTO IntHandle` (just `CLRF INTCON; RETFIE`), `[current/pwrreg_s.asm:Start]`, `[current/pwrreg_s.asm:IntHandle]`.
- Modes (state routines): `StartingMode`, `RegulatingMode`, `MainMode`, `StoppingMode`, `[current/pwrreg_s.asm:StartingMode]`, `[current/pwrreg_s.asm:RegulatingMode]`, `[current/pwrreg_s.asm:MainMode]`, `[current/pwrreg_s.asm:StoppingMode]`.
- Pins on GPIO: `_Out` GP0 (PWM output), `_GreenLED` GP1, `_NotZeroDet` GP2 (AC zero detector), `_NotButton` GP3 (active-low button), GP4/GP5 crystal, `[current/pins.asm:_Out]`, `[current/pins.asm:_NotZeroDet]`, `[current/pins.asm:_NotButton]`.
- EEPROM layout: checksum at `EE_ChecksumH/L` (0x00-0x01), pointer `EE_Ptr` 0x02, power-data area `EE_PowerDataArea` 0x10 (16 two-byte words, wear-leveled with a write counter), on/off status bits at `EE_PowerArea` 0x30 (16 bytes), `[current/ram.asm:EE_PowerDataArea]`, `[current/ram.asm:EE_PowerArea]`; `_EE_Checksum` is 0x5AA5, `[current/const.asm:_EE_Checksum]`.
- EEPROM API: `EE_Init`, `EE_Write`, `EE_Read`, `SetEE_PowerData`, `GetEE_PowerData`, `ChangeOnOffStatus`, `GetOnOffStatus`, `[current/pwrreg_s.asm:EE_Write]`, `[current/pwrreg_s.asm:GetOnOffStatus]`.
- `TimingTable` (RETLW values) maps power level (1..100) to a delay, `[current/pwrreg_s.asm:TimingTable]`.

## Invariants
- Clock is `#define CLOCK D'4000000'`, `[current/pwrreg_s.asm:CLOCK]`.
- `TimingTable` must sit in a single 256-byte page; it is aligned by `org (($>>8)+1)*D'256'` and checked by `Error "Segment Error"`, `[current/pwrreg_s.asm:GetTimingValue]`.
- EEPROM writes are range-checked against capacity 0x80 and use the 0x55/0xAA unlock sequence, `[current/pwrreg_s.asm:EE_Write]`.
- Timeouts: `_StartingModeTimeout` is 3 s and `_ButtonInactiveTimeout` is 10 s (in 10 ms units), `_MinimumPowerLevel` is 5, `[current/const.asm:_StartingModeTimeout]`, `[current/const.asm:_ButtonInactiveTimeout]`, `[current/const.asm:_MinimumPowerLevel]`.
- GPIO output state is shadowed in `RAM_GPIO`; `EnableOut`/`DisableOut` preserve W in `RAM_GPIOtemp`, `[current/pwrreg_s.asm:EnableOut]`.
- Watchdog is enabled and cleared in the wait loops, `[current/pwrreg_s.asm:WaitForButtonOffLoop]`.
- Known gap: `MeasureFrequency` references `_AC_In`, which is not defined in `pins.asm` (only `_NotZeroDet` is), `[current/pwrreg_s.asm:MeasureFrequency]`.

## Side Effects
- Drives the load PWM output on GP0 each AC half-cycle, `[current/pwrreg_s.asm:EnableOut]`, `[current/pwrreg_s.asm:DisableOut]`.
- Drives the green LED on GP1, `[current/pwrreg_s.asm:GreenLEDon]`.
- Writes EEPROM (power level, write counter, on/off status), `[current/pwrreg_s.asm:EE_Write]`, `[current/pwrreg_s.asm:SetEE_PowerData]`.
- Disables comparator and analog inputs (CMCON, ANSEL) and configures OPTION_REG, `[current/pwrreg_s.asm:PowerOnInit]`.

## Verification
- Run: `none` (no automated tests; assemble `current/pwrreg_s.asm` with MPASM/MPLAB for PIC12F675; project `current/pwrreg_s.mcp`)
