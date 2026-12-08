# PWRREG01

## Overview
220 VAC power regulator (50 Hz only), rev. F, 04-Jan-2001: phase-control firmware written without interrupts that waits for the AC zero-crossing and times a power-on pulse, with +/- buttons, a two-digit multiplexed LED display and a red LED. Test version is PIC16F84 at 4 MHz, production version PIC16C54B-04 (default in source). Entry source is `Current/pwrreg01.asm` (includes `Ram.asm`, `Pins.asm`, `Const.asm`; project `Current/pwrreg01.pjt`); `Bak/` holds snapshots 010101a-g (010101d also holds `LDCCD.ASM`/`ldccad.asm`). A JPG of the board is present; no schematic files.

## Interface
- Target: `#define PIC16F84 0` => `LIST P=16C54B`, `#include <p16c5x.inc>`; set to 1 for `LIST P=16F84` [Current/pwrreg01.asm:PIC16F84] [Current/pwrreg01.asm:LIST]
- Config: 16C54B `_CP_OFF & _WDT_ON & _XT_OSC`; 16F84 `_CP_OFF & _WDT_ON & _PWRTE_ON & _XT_OSC` [Current/pwrreg01.asm:__CONFIG]
- Reset `GOTO Start` at 0000h; on 16F84 also `GOTO IntHandle` at 0004h (handler unused) [Current/pwrreg01.asm:Start] [Current/pwrreg01.asm:IntHandle]
- Routines: `MainCycle`, `GetTimingValue` (lookup `TimingTable`), `GetLedDigit` (`LED_Table1`), `UpdateScreen`, `CheckButtons`, `IncPowerLevel`, `DecPowerLevel`, `Bin2BCD`, `FlashRedLED` [Current/pwrreg01.asm:MainCycle] [Current/pwrreg01.asm:GetTimingValue] [Current/pwrreg01.asm:CheckButtons]
- PORTA: `_PowerOn` bit 0 (output to power switch), `_SegA`, `_SelectSegH`, `_SelectSegL` (digit selects, active 1), `_RedLED` [Current/pins.asm:_PowerOn] [Current/pins.asm:_SelectSegH]
- PORTB: `_AC` bit 0 (zero-cross input), `_MinusButton` bit 6, `_PlusButton` bit 7; PORTB is also the LED data bus `_LED_Data` [Current/pins.asm:_AC] [Current/pins.asm:_MinusButton] [Current/pins.asm:_PlusButton] [Current/pins.asm:_LED_Data]

## Invariants
- Clock 4.00 MHz (`F=4.00MHz` header; software timing, no interrupts) [Current/pwrreg01.asm:GetTimingValue]
- `TimingTable` and the PCL jump must be in one 256-word segment; build errors with "Segment Error" otherwise (`TimingTableSeg`/`TimingTableEnd`) [Current/pwrreg01.asm:TimingTableSeg] [Current/pwrreg01.asm:TimingTableEnd]
- `GetTimingValue` computes `100 - level` as table index and rejects out-of-range values [Current/pwrreg01.asm:GetTimingValue]
- Watchdog enabled and cleared in `MainCycle` and wait loops [Current/pwrreg01.asm:MainCycle]
- `Delay36mks` polls `_AC` repeatedly so zero-crossing is tracked while delaying [Current/pwrreg01.asm:Delay36mks]
- `_Init_B1` (0xC1) is used for key reading, `_Init_B` (0x01) for LED output [Current/pins.asm:_Init_B1] [Current/pins.asm:_Init_B]

## Side Effects
- Switches the AC load via `_PowerOn` according to the computed delay after zero-crossing [Current/pwrreg01.asm:MainCycle]
- Multiplexes a two-digit LED display on PORTA/PORTB [Current/pwrreg01.asm:UpdateScreen]
- Flashes the red LED [Current/pwrreg01.asm:FlashRedLED]
- Sets port directions in `PowerOnInit` [Current/pwrreg01.asm:PowerOnInit]

## Verification
- Run: `mpasmx /p16C54B Current/pwrreg01.asm` (no automated tests; assemble `Current/pwrreg01.asm` with MPASM/MPLAB for PIC16C54B, or PIC16F84 with `PIC16F84` = 1)
