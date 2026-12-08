# Thrmmtr

## Overview
Digital thermometer firmware ("Project 'Thermometer'", Rev. A dated 16-Feb-2000) for a PIC16F84 reading a Dallas DS1820 one-wire sensor and showing the temperature on a multiplexed 7-segment LED display. The entry point is `Current/thrmmtr.asm`, which includes `PicReg.equ`, `Ram.asm`, `Pins.asm` and `Const.asm`. `Bak/000113a/`, `Bak/000115a/`, `Bak/000216a/` and `Bak/000217a/` are dated earlier snapshots of the same file set. `Current/` also holds PICPROG programmer files and `_prog.bat`. No schematic is present.

## Interface
- Target `LIST P=16F84`; config `_CP_ON & _WDT_OFF & _PWRTE_ON & _XT_OSC` [Current/thrmmtr.asm:__CONFIG]
- Vectors: `GOTO Start` at both 0x0000 and 0x0004 (no real ISR) [Current/thrmmtr.asm:Start]
- State machine: `Branch` dispatches `State` through `Branch_Table1` to `Init` (`_Init`=0), `ShowTemperature` (`_ShowTemperature`=1), `Pause1` (`_Pause1`=2); `_MaxNumberOfStates`=3 [Current/thrmmtr.asm:Branch] [Current/thrmmtr.asm:Branch_Table1]
- Flow comment: Init -> Pause1 -> ShowTemperature -> Pause1 [Current/thrmmtr.asm:Start]
- Sensor routines: `MeasureTemperature`, `GetTemperature`, and the DS1820 driver `NEWTEMP`, `GETEMP`, `DSRESET`, `DSTX8`, `DSRX8` [Current/thrmmtr.asm:GETEMP] [Current/thrmmtr.asm:DSRESET]
- Sensor result registers `DSMAG` (0.5 degC LSB) and `DSSIGN` (0 positive, FF negative), per the driver header comment [Current/thrmmtr.asm:GETEMP]
- Display routines: `SelectNone`, `Select0`..`Select4`, `Bin2BCD`, `LED_DisplayDigit`, table `LED_Table1` [Current/thrmmtr.asm:LED_Table1] [Current/thrmmtr.asm:Bin2BCD]
- Pins: PORTA bit 0 `_Button0` (set hour), bit 1 `_Button1` (set minute); PORTB `_LED_Data` (segments A-H); DS1820 DQ on PORTB bit 7 `DSBIT` [Current/Pins.ASM:_Button0] [Current/Pins.ASM:DSBIT]
- Direction masks `_Init_A1`/`_Init_A2` and `_Init_B1`/`_Init_B2` [Current/Pins.ASM:_Init_B2]
- Timeouts `_TemperatureTimeoutH`=2, `_PauseTimeoutL`=1 [Current/const.asm:_TemperatureTimeoutH] [Current/const.asm:_PauseTimeoutL]
- DS1820 commands used: `H'CC'` (skip ROM), `H'BE'` (read scratchpad), `H'44'` (start convert) [Current/thrmmtr.asm:GETEMP]

## Invariants
- Header comment states `F=4MHz`, but the MPLAB project file has `Frequency=32768.000000` (conflicting) [Current/thrmmtr.asm:F=4MHz] [Current/THRMMTR.PJT:Frequency]
- `Branch` uses a computed jump (`MOVWF PCL` after setting `PCLATH`), so `Branch_Table1` must stay within one page-aligned range [Current/thrmmtr.asm:Branch]
- An out-of-range `State` enters `CriticalError`, which increments `Port_B` forever [Current/thrmmtr.asm:CriticalError]
- DS1820 driver is timing critical and "must be run with INTERRUPTS turned OFF" per its header [Current/thrmmtr.asm:GETEMP]
- Negative temperatures are converted with `RRF DSMAG` / `XORLW 0xFF` / `ANDLW 0x7F` / `ADDLW 1` before BCD, so the displayed range is 00..99 [Current/thrmmtr.asm:MeasureTemperature]
- `Bin2BCD` result is held in `BCD_Result` [Current/thrmmtr.asm:Bin2BCD]
- `LED_DisplayDigit` clamps out-of-range values to the last `LED_Table1` entry [Current/thrmmtr.asm:LEDerror]
- RAM starts at 0x12 (`Offset`); `KeepW`/`KeepSTATUS` reserved at 0x23/0x24 for interrupt context [Current/RAM.ASM:Offset] [Current/RAM.ASM:KeepW]

## Side Effects
- Sets TRISA/TRISB at power-on and clears `Port_A`/`Port_B` [Current/thrmmtr.asm:PowerOnInit]
- Bit-bangs the DS1820 on PORTB bit `DSBIT` by toggling `TRISB` (`DQLOW`/`DQHIZ` macros) [Current/thrmmtr.asm:DQLOW] [Current/thrmmtr.asm:DQHIZ]
- Drives display segments on PORTB and digit selects on PORTA via `UpdatePortA`/`UpdatePortB` [Current/thrmmtr.asm:UpdatePortA] [Current/thrmmtr.asm:UpdatePortB]

## Verification
- Run: `mpasm Current/thrmmtr.asm` (no automated tests; assemble `Current/thrmmtr.asm` with MPASM/MPLAB for PIC16F84; project file `Current/THRMMTR.PJT`)
