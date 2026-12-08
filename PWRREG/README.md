# PWRREG

## Overview
"220VAC Power Regulator (50Hz only)" firmware for a PIC16F84 at 4 MHz (header: Rev. A, 26-Aug-2000, "Status: seems OK"). The main version is `_OLD/CURRENT/pwrreg.asm`: an RB0 interrupt on the AC zero crossing switches the load off, waits a calibrated delay selected from a lookup table by `PowerLevel`, then switches it on again (phase control), while two buttons change the level and a two-digit multiplexed LED display shows it. `_OLD/BAK/` holds dated snapshots (990724, 000616, 000826) and `LED3X/sch/` holds a 2005 schematic (`PWRREG_LED3X_2005_1001a.SCH`) only. `_OLD/pwm.txt` is a formula note for the PWM-to-power relation, plus `pwm_data.xls`, board photos and `PICPROG` programmer files. The more recent single-button 12F675 version lives in the separate `pwrreg_s` project.

## Interface
- Target `PIC16F84`, `[_OLD/CURRENT/pwrreg.asm:LIST P=16F84]`; config `_CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC`, `[_OLD/CURRENT/pwrreg.asm:__CONFIG]`.
- Reset: `GOTO Start`; interrupt vector at 0x0004 goes to `IntHandle`, `[_OLD/CURRENT/pwrreg.asm:Start]`, `[_OLD/CURRENT/pwrreg.asm:IntHandle]`.
- Main loop is an idle `CLRWDT` loop (all work is interrupt driven), `[_OLD/CURRENT/pwrreg.asm:MainCycle]`.
- Pins: PORTA `_PowerOn` RA0 (triac drive), `_SegA`, `_SelectSegH`, `_SelectSegL`, `_RedLED` RA4; PORTB `_AC` RB0 (zero detect input), `_GetMinusButton` RB6, `_GetPlusButton` RB7, `[_OLD/CURRENT/PINS.ASM:_PowerOn]`, `[_OLD/CURRENT/PINS.ASM:_AC]`, `[_OLD/CURRENT/PINS.ASM:_GetPlusButton]`.
- Routines: `SetPowerLevel`, `IncPowerLevel`, `DecPowerLevel`, `CheckButtons`, `UpdateScreen`, `Bin2BCD`, `GetLedDigit`, `CalibratedDelay`, `[_OLD/CURRENT/pwrreg.asm:SetPowerLevel]`, `[_OLD/CURRENT/pwrreg.asm:CalibratedDelay]`.
- `TimingTable` of `RETLW` delay values indexed by power level via computed jump, `[_OLD/CURRENT/pwrreg.asm:TimingTable]`.
- Notable subfolders: `_OLD/BAK/` (older versions), `_OLD/CURRENT/` (latest F84 source and builds), `LED3X/sch/` (schematic of a 3-digit LED variant).

## Invariants
- Timing assumes a 4.00 MHz crystal and 50 Hz mains (`; F=4.00MHz`), `[_OLD/CURRENT/pwrreg.asm:CalibratedDelay]`; the delay unit is a 36 us `Delay36mks` loop (comment "in 40-mks intervals"), `[_OLD/CURRENT/pwrreg.asm:Delay36mks]`.
- `Delay36mks` aborts early and sets `_AbnormalFinish` if the next RB0 interrupt flag is already set (frequency higher than expected), `[_OLD/CURRENT/pwrreg.asm:Delay36mksFinishRet]`.
- ISR context save in `KeepW`/`KeepSTATUS` (RAM 0x14, 0x15), `[_OLD/CURRENT/ram.asm:KeepW]`; ISR disables GIE on entry, `[_OLD/CURRENT/pwrreg.asm:IntHandle]`.
- Computed jump into `TimingTable` requires the table not to cross a 256-byte page (index range checked against `TimingTableEnd-TimingTable-1`), `[_OLD/CURRENT/pwrreg.asm:GetTimingValue]`.
- Digit select is active-high for common-anode LEDs, `[_OLD/CURRENT/PINS.ASM:_SelectSegH]`.
- Port shadow registers `RAMportA`/`RAMportB` hold output state, `[_OLD/CURRENT/ram.asm:RAMportA]`.

## Side Effects
- Switches the power output on RA0 on each mains half-cycle, `[_OLD/CURRENT/pwrreg.asm:PowerOn]`, `[_OLD/CURRENT/pwrreg.asm:PowerOff]`.
- Multiplexes LED segments/digits on PORTA/PORTB, `[_OLD/CURRENT/pwrreg.asm:UpdateScreen]`.
- Flashes the red LED, `[_OLD/CURRENT/pwrreg.asm:FlashRedLED]`.
- Configures OPTION register (TMR0 prescaler) and interrupts, `[_OLD/CURRENT/pwrreg.asm:SetInterruptValues]`.
- Device does not store settings in EEPROM in this version (no EEPROM write routine found).

## Verification
- Run: `none` (no automated tests; assemble `_OLD/CURRENT/pwrreg.asm` with MPASM/MPLAB for PIC16F84; project `_OLD/CURRENT/PWRREG.PJT`)
