# IR_Sony

## Overview
Sony VCR/TV infrared remote decoder (`rev.txt`: "REI project, SONY VCR/TV infrared remote decoder") for a PIC12F629 at 4 MHz. The entry point is `current/ir_sony.asm`. It measures the length of each high and low IR pulse on GP3, stores the counts in a RAM buffer, and when the buffer is full dumps it over a bit-banged software RS-232 link (`current/rs232sw.asm`). Support files `ram.asm`, `pins.asm`, `const.asm` are in `current/`. `sony01.JPG` is a picture; build outputs (`.hex`, `.lst`, `.cod`, `.err`, `.pjt`) are present. There is no schematic file.

## Interface
- Target `PIC12F629`, `#define CLOCK D'4000000'`, `[current/ir_sony.asm:LIST P=12F629]`.
- Config: `_CP_OFF & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF`, `[current/ir_sony.asm:__CONFIG]`.
- Reset vector `GOTO Start`; interrupt vector `GOTO IntHandle` at 0x0004, `[current/ir_sony.asm:Start]`; `[current/ir_sony.asm:IntHandle]` just clears INTCON and returns.
- Main loop: `[current/ir_sony.asm:MainCycle]` calls `SaveIR_DataToBufferInit` then `GetRawIR_Data`.
- Pins on GPIO: `_TTX` GP0 (serial TX), `_AmberLED` GP1 (debug LED), `_TRX` GP2 (serial RX), `_IR_Data` GP3 (IR input), `[current/pins.asm:_IR_Data]`; inputs set by `[current/pins.asm:_Init_GPIO]`.
- Serial routines: `InitSerial`, `T_SendChar`, `T_GetChar`, `GetByteFromTerm`, `[current/rs232sw.asm:InitSerial]`, `[current/rs232sw.asm:T_SendChar]`.
- Output protocol: a `0xFF` marker byte then `_IR_DataBufferLength` (0x30) bytes of pulse-length high bytes, `[current/ir_sony.asm:SaveIR_DataToBufferFin]`.
- RAM map starts at 0x20 (`IR_DataBuffer` at 0x30), `[current/ram.asm:BASERAM]`.

## Invariants
- Timing assumes a 4 MHz resonator; the comment in the UART code notes the timeout is "about 20sec @ 4MHz", `[current/rs232sw.asm:_Timeout]`.
- Pulse-width loop is cycle-counted ("CALL CounterCheck ; 14 CLK"), so edits to the measurement loops change the timing scale, `[current/ir_sony.asm:CountHighLevel1]`.
- Watchdog is enabled and `CLRWDT` is executed in `MainCycle` and in every wait loop, `[current/ir_sony.asm:WaitFirstPulse]`, `[current/ir_sony.asm:MainCycle]`.
- TX/RX are non-inverted (MAX232 style), `[current/rs232sw.asm:T_TX_INVERTED]`, `[current/rs232sw.asm:T_RX_INVERTED]`; no parity, `[current/rs232sw.asm:PARITY]`.
- GPIO output state is shadowed in `RAM_GPIO` and written to GPIO, `[current/ram.asm:RAM_GPIO]`.

## Side Effects
- Writes GPIO (TX line and debug amber LED when `LED_DEBUG` is 1), `[current/ir_sony.asm:LED_DEBUG]`.
- Sends serial bytes via bit-banged TX, `[current/ir_sony.asm:SaveIR_DataToBufferFin]`.
- Configures OPTION_REG (pull-ups off, prescaler on WDT 1:128), `[current/ir_sony.asm:PowerOnInit]`.
- No EEPROM access found.

## Verification
- Run: `none` (no automated tests; assemble `current/ir_sony.asm` with MPASM/MPLAB for PIC12F629)
