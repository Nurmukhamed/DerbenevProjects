# PWRREG_3

## Overview
PWRREG_3 is a 3-phase 220 VAC power regulator (50 Hz only) on a PIC16F84A at 16 MHz, per `file_id.diz`. It is a software-timed implementation with no interrupts: phase-angle control with zero-crossing detection per phase, a two-digit LED display and plus/minus buttons. `revision.txt` records an alpha version of 2001-0312, with timing and button scanning still to be improved. The entry source is `Current/pwrreg_3.asm` (Rev. B, 12-Mar-2001). `SIM_3/sim_3.asm` is a zero-detector simulator on a 4 MHz PIC16F84. `Bak/` holds dated versions (010218a to 010313a). `Current/` also has MPLAB include copies (`P16F84A.INC` etc.).

## Interface
- Target MCU: PIC16F84A at 16 MHz [Current/pwrreg_3.asm:LIST P=16F84]
- Config: `_CP_OFF & _WDT_OFF & _PWRTE_ON & _HS_OSC` [Current/pwrreg_3.asm:__CONFIG]
- Reset vector 0000h `GOTO Start`; interrupt vector 0004h goes to `IntHandle`, which only clears INTCON [Current/pwrreg_3.asm:Start] [Current/pwrreg_3.asm:IntHandle]
- Main loop `MainCycle` handles Phase0, Phase1 and Phase2 in turn, then `CheckButtons`, `SetScreen`, `GetTimingValue` and `UpdateScreen` [Current/pwrreg_3.asm:MainCycle]
- `GetTimingValue` maps a power level (0..100) to a delay count in 50 us units via `TimingTable` [Current/pwrreg_3.asm:GetTimingValue] [Current/pwrreg_3.asm:TimingTable]
- Pins: PORTA bits 0-2 are the phase outputs `_Phase0`..`_Phase2`, bits 3-4 are digit selects; PORTB bits 0-2 are the AC zero inputs `_AC0`..`_AC2`, bit 6 is the minus button, bit 7 the plus button [Current/pins.asm:_Phase0] [Current/pins.asm:_SelectSegL] [Current/pins.asm:_AC0] [Current/pins.asm:_MinusButton]
- Display: `GetLedDigit` with `LED_Table1`, `Bin2BCD`, special symbols `_SpaceSign`, `_MinusSign`, `_O_Sign`, `_U_Sign` [Current/pwrreg_3.asm:GetLedDigit] [Current/pwrreg_3.asm:_MinusSign]
- Level control: `IncPowerLevel`, `DecPowerLevel` [Current/pwrreg_3.asm:IncPowerLevel] [Current/pwrreg_3.asm:DecPowerLevel]

## Invariants
- `GetTimingValue` and `GetLedDigit` use a computed jump to PCL and assert that the table does not cross a 256-word page (`Error "Segment Error"`) [Current/pwrreg_3.asm:TimingTableSeg] [Current/pwrreg_3.asm:LedTable1Seg]
- `GetTimingValue` inverts the level with `SUBLW .100` and range-checks it, then hangs at `GOTO $` on error [Current/pwrreg_3.asm:GetTimingValueError]
- The zero-voltage inputs on PORTB are polled between each processing step, so a fixed cycle count per section is relied on (comments "13*3 cycles", "Timing: 50") [Current/pwrreg_3.asm:M03_Ret] [Current/pwrreg_3.asm:CheckButtons]
- Buttons are sampled once per 16 main-loop passes (`ButtonScanCount` masked with 0x0F) [Current/pwrreg_3.asm:CheckButtons]
- Port state is mirrored in `RAMportA` and `RAMportB`; RAM starts at 0x0C [Current/ram.asm:RAMportA] [Current/ram.asm:LEDdataH]
- The watchdog is disabled in `__CONFIG`, yet `CLRWDT` is executed in `MainCycle` and `Delay` [Current/pwrreg_3.asm:Delay01]

## Side Effects
- Switches the phase outputs on PORTA bits 0-2 on and off per phase at the computed delay after each zero crossing [Current/pwrreg_3.asm:Ph01_Proc] [Current/pwrreg_3.asm:NonZeroVoltageState0]
- Drives LED segment data on PORTB and digit selects on PORTA in `UpdateScreen` [Current/pwrreg_3.asm:UpdateScreen]
- Configures TRIS registers in `PowerOnInit` [Current/pwrreg_3.asm:PowerOnInit]

## Verification
- Run: `(no automated tests)` assemble `Current/pwrreg_3.asm` with MPASM/MPLAB for PIC16F84A (project file `Current/pwrreg_3.pjt`)
