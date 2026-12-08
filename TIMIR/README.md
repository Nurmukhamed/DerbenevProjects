# TIMIR

## Overview
TIMIR holds one sub-project, `Gen1x/`, a PIC12F629 pulse generator. The firmware waits for the GPIO input to go high and then low, then emits two output pulses (200 ms, a 50 ms gap, 200 ms) before returning to the wait loop. The entry source is `Gen1x/current/gen1x.asm`, which includes `ram.asm`, `pins.asm`, `const.asm` and `timeout.asm`. MPLAB project files (`Gen1x.mcp`, `.mcw`), build outputs (`gen1x.lst`, `.COD`, `.HEX`) and a schematic/netlist (`Gen1x/sch/Gen1x_2007_1023a.SCH`, `.net`) are present.

## Interface
- Target MCU: PIC12F629, 4 MHz internal RC [Gen1x/current/gen1x.asm:LIST P=12F629] [Gen1x/current/gen1x.asm:CLOCK]
- Config word: `_CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _INTRC_OSC_NOCLKOUT & _MCLRE_OFF` [Gen1x/current/gen1x.asm:__CONFIG]
- Reset vector `GOTO Start` at 0000h; interrupt vector at 0004h goes to `IntHandle`, which only clears INTCON and returns [Gen1x/current/gen1x.asm:Start] [Gen1x/current/gen1x.asm:IntHandle]
- Main loop labels: `WaitHighLevel`, `WaitLowLevel`, `GenPulse` [Gen1x/current/gen1x.asm:GenPulse]
- Pins: GP0 activity LED, GP1 output, GP2 input; GP3 unused (input only) [Gen1x/current/pins.asm:_ActLED] [Gen1x/current/pins.asm:_OUTPUT] [Gen1x/current/pins.asm:_INPUT]
- Timing routines: `Delay200ms`, `Delay50ms`, `Set200msTimeout`, `Set50msTimeout`, `TimeoutCheck` [Gen1x/current/timeout.asm:TimeoutCheck]
- `InputCheck` returns with Z set when the input pin is low [Gen1x/current/gen1x.asm:InputCheck]

## Invariants
- Timing is software counted: `_TimingUnit10ms` is D'38' and the 200 ms and 50 ms timeouts are derived from it [Gen1x/current/timeout.asm:_TimingUnit10ms]
- `TimeoutCheck` has fixed timing of 18 cycles and `IncElapsedTime` 9 commands, so the loop period is intended to be constant [Gen1x/current/timeout.asm:TimeoutCheck]
- GPIO output state is kept in the shadow register `RAM_GPIO` and written whole to GPIO [Gen1x/current/gen1x.asm:EnableOut] [Gen1x/current/ram.asm:RAM_GPIO]
- Every wait or delay loop executes CLRWDT, because the watchdog is enabled in `__CONFIG` [Gen1x/current/gen1x.asm:WaitHighLevel] [Gen1x/current/gen1x.asm:Delay200ms]
- RAM variables start at 0x20 [Gen1x/current/ram.asm:BASERAM]

## Side Effects
- Drives GP1 low to start a pulse and high to end it [Gen1x/current/gen1x.asm:EnableOut] [Gen1x/current/gen1x.asm:DisableOut]
- Drives the activity LED on GP0 together with each pulse [Gen1x/current/gen1x.asm:ActLEDon]
- Configures the GPIO direction via TRISIO in `PowerOnInit` [Gen1x/current/gen1x.asm:PowerOnInit]
- Clears the watchdog [Gen1x/current/gen1x.asm:GenPulse]

## Verification
- Run: `(no automated tests)` assemble `Gen1x/current/gen1x.asm` with MPASM/MPLAB for PIC12F629
