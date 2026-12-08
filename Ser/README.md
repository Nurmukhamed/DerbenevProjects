# Ser

## Overview
Container for two related projects. `UPIC-12M/` is a 2015 PIC18F252 firmware (entry `UPIC-12M/current/upic12m.asm`, Date 2015-0126, status "Initial") that counts pulses on the TMR0 clock input with up/down direction selection, shows the value on a multiplexed 7-segment LED display and has four buttons; `rev.txt` notes "Brezenhem algorithm used, not fully implemented". `UPIC-12/` is the older ATmega8515 design: `8515.HEX`, `8515.bak`, and an HTML description (`UPIC12.htm`, Russian) of a device for rewinding and measuring edge length of a material (width 16-50, accuracy +0.5 %), with no source code.

## Interface
- Target `PIC18F252`, `#define CLOCK D'8000000'`, config `OSC=HSPLL`, `WDT=ON`, `WDTPS=128`, `LVP=OFF`, `BOR=ON`, `[UPIC-12M/current/upic12m.asm:CONFIG]`.
- Vectors: `GOTO Start` at 0x0000; high priority vector at 0x0008 branches to `HighInt`, `[UPIC-12M/current/upic12m.asm:HighInt]`, `[UPIC-12M/current/upic12m.asm:Start]`.
- Main loop `MainCycle`: `CLRWDT`, `ProcessActLED`, `LED_Refresh`, `MainProcess`, `[UPIC-12M/current/upic12m.asm:MainCycle]`.
- Pins: PORTA `_PA_PD1` out, `_PA_BTN` in, `_PA_STATUS_LED` out, `_PA_T0CKI` TMR0 input, `_PA_DIRECTION` in; PORTB buttons `_PB_MEM_BTN`, `_PB_MINUS_BTN`, `_PB_PLUS_BTN`, `_PB_MENU_BTN` (RB0..RB3); PORTC `_PC_SA0.._PC_SA2`, `_PC_MS_EN`, `_PC_LE` display control, `[UPIC-12M/current/pins.asm:_Init_A]`, `[UPIC-12M/current/pins.asm:_PB_MENU_BTN]`, `[UPIC-12M/current/pins.asm:_PC_LE]`.
- Main state machine states: `MainInitState`, `MainResetByButtonState`, `MainActiveState`, `[UPIC-12M/current/upic12m.asm:MainProcess]`.
- Helper routines: `Mul16x16`, `DisplayPulseCounterHex`, `InitTMR0`, `ClearPulseCounter`, `[UPIC-12M/current/upic12m.asm:Mul16x16]`, `[UPIC-12M/current/upic12m.asm:InitTMR0]`.
- Included modules `actled.asm`, `led7seg.asm`, `refresh.asm`, `but1p18.asm`, `bin2bcd1.asm`.
- Error codes 0xE0..0xE4 and `_TestError` 0xEA, `[UPIC-12M/current/const.asm:_TestError]`.
- Subfolders: `UPIC-12/` (ATmega8515 HEX and HTML description), `UPIC-12M/` (PIC18 rebuild).

## Invariants
- The Timer0 ISR reloads TMR0H/TMR0L with 0xFFFF so each external pulse overflows it, then increments or decrements the 16-bit `PulseCounterValueH/L` by the `_PA_DIRECTION` level, `[UPIC-12M/current/upic12m.asm:HighInt]`.
- TMR0 is configured with external clock (`T0CS`), prescaler bypassed (`PSA`) and high-to-low edge (`T0SE`), `[UPIC-12M/current/upic12m.asm:InitTMR0]`.
- ISR saves STATUS, WREG, BSR, PCLATU, PCLATH into `Int_Keep*` registers and selects bank 0, `[UPIC-12M/current/upic12m.asm:HighInt]`.
- Port A pins are forced digital via `ADCON1`, `[UPIC-12M/current/upic12m.asm:PowerOnInit]`.
- Button routines are described as "Optimized for constant execution time", `[UPIC-12M/current/but1p18.asm]`.

## Side Effects
- Drives the multiplexed 7-segment display through PORTC address/enable/latch lines, `[UPIC-12M/current/refresh.asm]`.
- Drives the status LED on RA2, `[UPIC-12M/current/pins.asm:_PA_STATUS_LED]`.
- Configures TRIS, TMR0 and interrupts, `[UPIC-12M/current/upic12m.asm:PowerOnInit]`.
- On critical error stores an error code and reboots, `[UPIC-12M/current/upic12m.asm:CriticalErrorReboot]`.
- No EEPROM or serial output found in the entry source.

## Verification
- Run: `none` (no automated tests; assemble `UPIC-12M/current/upic12m.asm` with MPASM/MPLAB for PIC18F252; project `UPIC-12M/current/UPIC12M.mcp`)
