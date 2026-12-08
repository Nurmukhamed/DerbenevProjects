# Zapper

## Overview
Tiny PIC12F629 firmware (dated 2013-02-22) that toggles one GPIO pin (GP0, `_Output`) in a tight loop with short high/low phases; `file_id.diz` notes "Frequency~=30KHz". Entry point is `current/zapper.asm`, which includes `current/ram.asm`, `current/pins.asm` and `current/const.asm`. The folder holds MPLAB project files and build outputs (`.mcp`, `.mcw`, `.mcs`, `.lst`, `.map`, `.cof`, `.HEX`, `.err`) but no schematic.

## Interface
- Target MCU: `LIST P=12F629`, `#include <p12f629.inc>` [current/zapper.asm:LIST]
- Config word: `_CP_OFF & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _INTRC_OSC_CLKOUT & _MCLRE_OFF` [current/zapper.asm:__CONFIG]
- Reset vector `GOTO Start` at 0000h; interrupt vector `GOTO IntHandle` at 0004h [current/zapper.asm:Start] [current/zapper.asm:IntHandle]
- Main loop label `MainCycle`; init routine `PowerOnInit` [current/zapper.asm:MainCycle] [current/zapper.asm:PowerOnInit]
- Pin map: GP0 is the output, `_Init_GPIO EQU 0x00` makes all GPIO outputs [current/pins.asm:_Output] [current/pins.asm:_Init_GPIO]
- RAM shadow of GPIO at `BASERAM+0x00` with `BASERAM EQU 0x20` [current/ram.asm:RAM_GPIO]

## Invariants
- Nominal clock constant `CLOCK = D'4000000'` (4 MHz), used by the timing of the loop [current/zapper.asm:CLOCK]
- Watchdog is enabled (`_WDT_ON`) and cleared once per loop with `CLRWDT` [current/zapper.asm:__CONFIG] [current/zapper.asm:MainCycle]
- GPIO is written via the RAM shadow `RAM_GPIO` (read-modify-write avoided) [current/zapper.asm:MainCycle] [current/ram.asm:RAM_GPIO]
- Comparators are disabled by writing CMCON with CM0|CM1|CM2 so GP pins act as digital I/O [current/zapper.asm:PowerOnInit]
- The interrupt handler only clears INTCON and returns (GIE is cleared in init) [current/zapper.asm:IntHandle]

## Side Effects
- Drives GP0 high/low alternately, with four `GOTO $+1` delays per phase [current/zapper.asm:MainCycle]
- Writes TRISIO, CMCON and OPTION_REG (prescaler assigned to WDT, PS2:PS0 = 7) [current/zapper.asm:PowerOnInit]
- Clears the watchdog each cycle [current/zapper.asm:MainCycle]

## Verification
- Run: `mpasmx /p12F629 current/zapper.asm` (no automated tests; assemble `current/zapper.asm` with MPASM/MPLAB for PIC12F629)
